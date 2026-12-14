---
id: TS-COMP-055
title: The lexer of stage 1a reads the bytes of a file to its tokens, each with its span, in one pass
level: functional
covers: [FR-COMP-047, FR-COMP-041, FR-COMP-039, FR-COMP-007]
status: automated
automated_in:
  - src/test/ridgun/test lexer.ridgun
  - tests/runtime/run-lexer.sh
---
# TS-COMP-055 — The lexer reads a file to its tokens in one pass

Step 1a of `docs/compiler/design/08-migration.md` (TASK-0178) and 04 stage 1a: the bytes of one file
to tokens (`front/read/token`, `front/read/lexer`). A token is a kind and a span. The longest token
that can start at a byte is taken, and the class of that byte chooses one function. Operators come
from the table of marks. No keyword is decided. A fault is a diagnostic at its bytes, never a made-up
value.

## Preconditions / fixtures
- `bin/ridgunc`; run `sh tests/runtime/run-lexer.sh` from the repository root (the gate runs it as
  the group `lexer`).

## Steps / inputs
The unit checks are sources written by hand, each with the kinds and texts of its tokens. The speed
run takes a number n and lexes n lines of 17 tokens each (a function line with a text that holds
code, a unit, a comment).

## Expected results (map to acceptance criteria)
| AC | Aspect | Check | Expected |
|---|---|---|---|
| AC-1 | result | words, names, marks and brackets | each its kind: `m.name` is one word, `Some` a name |
| AC-2 | result | `->`, `==`, `\|\|`, `...`, `\|.` and `\|\|map` beside each other | the longest mark at each byte |
| AC-3 | neighbours | `\|\|mapper`, `3_sx` | `\|\|` and a word; a number and a word |
| AC-4 | result | `1_000`, `0xFF`, `64_KB`, `2_s`, reals, 2^63 - 1 and 2^63 | their values, the unit applied; 2^63 is `TNumMin` |
| AC-5 | errors | 2^63 + 1, `0x` with no digit, `#`, `.`, a hex number of 17 digits | a bad token at the bytes of each and the diagnostic the language gives (`integer literal ... is out of range for Int`, `unknown character '#' (code 35): ...`) |
| AC-6 | result | a text with code, a text inside the code of a text | open, pieces, code open, the tokens of the code, code close, close |
| AC-7 | neighbours | `{{`, `}}`, `\{`, `\"` in a text | read once, in the text (FR-COMP-039 as decided on 2026-12-13: `{{` and `\{` are the only braces of a text) |
| AC-8 | errors | a text, its code, or a text in single quotes left open | a diagnostic for each at the byte that opened it, the outer first |
| AC-9 | neighbours | a `}}` outside a text; a character of several bytes in code and in a text | a bad token; one bad token in code, a piece of the text in a text |
| AC-10 | result | comments, new lines, a text in single quotes; an empty file | tokens of their own, as written; no token |
| AC-11 | result | the span of every token of a line | the bytes it was written in |
| AC-12 | targets | the unit checks | pass on x86_64-linux (LLVM) and x86_64-elf (the pure encoder) |
| AC-13 | speed | 10 000 and 20 000 lines | 170 000 and 340 000 tokens; the instructions at n, 2n and 3n grow by two steps, the second under 1.2 times the first and the first at least 500 000 000 (tests/runtime/growth.sh, ASSUMPTIONS A35), n = 5 000 |
| AC-14 | memory | peak resident memory at n, 2n and 3n | the peak at n, 2n and 3n grows by two steps, the second under 1.2 times the first and the first at least 4 096 KB (growth.sh), n = 20 000 |

The comparison of the plan of TASK-0178 is not in the suite: it lexed every source of the suites
and of the compiler on 2026-12-13 (964 files, 1 060 033 tokens). The only diagnostics were those
of the four cases written to fail, each with the words its case expects (`docs/compiler/lex.md`).

Not covered here: the parser that reads these tokens (step 2, TASK-0172); the layout of the lines
(step 1b, TASK-0179); the old reader (`front/read/rtree`), which the suites cover as before.
