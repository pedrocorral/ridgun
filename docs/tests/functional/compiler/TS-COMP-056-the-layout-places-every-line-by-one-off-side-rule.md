---
id: TS-COMP-056
title: The layout of stage 1b places every line of a file by one off-side rule, in one pass, with made tokens for the nested parts
level: functional
covers: [FR-COMP-047, FR-COMP-048, FR-COMP-041, FR-COMP-007]
status: automated
automated_in:
  - src/test/ridgun/test layout.ridgun
  - tests/runtime/run-layout.sh
  - tests/runtime/reading-stage.sh
  - tests/runtime/reading-decided.txt
---
# TS-COMP-056 — The layout places every line by one off-side rule

Step 1b of `docs/compiler/design/08-migration.md` (TASK-0179) and 04 stage 1b: the tokens of one
file (`front/read/layout`) with `TOpen` where a nested part starts, `TNext` where its next element
starts and `TClose` where it ends. The items of the file, the clauses of a declaration, the lines
of a block and the lists of options are levels of one stack, and a line is placed by its column
against the level in hand. After this pass no stage reads a column.

## Preconditions / fixtures
- `bin/ridgunc`; run `sh tests/runtime/run-layout.sh` from the repository root (the gate runs it as
  the group `layout`).

## Steps / inputs
The unit checks are sources written by hand, each with its tokens as the layout gives them: a word
or a mark as written, `{` for `TOpen`, `;` for `TNext`, `}` for `TClose`, `/` for a line break, `#`
for a comment. The fault checks give the words of the diagnostic. The comparison run gives the
layout each source of the compiler and of the suites (`files` mode). The speed run takes a number n
and lays out n lines nested four deep.

## Expected results (map to acceptance criteria)
| AC | Aspect | Check | Expected |
|---|---|---|---|
| AC-1 | result | e1, e2: clauses of a declaration; a block in a clause; two declarations | the items, the clauses and the block each open a level; the next clause and the next item are a `TNext` |
| AC-2 | result | e3, e7: a list of `\|` options alone, and after a line of a block | the list is a level of its own, each option a `TNext`, closed by the column of the line after it |
| AC-3 | result | e4: `\|\| e -> name` lines, then the line that reads the name | the `\|\|` list is closed by the next line at the column of the block |
| AC-4 | result | e5, e11: a list of options inside a line, and inside a group over several lines | the list is a level of its own; inside the group it is the body of `(x =>`, a block, and the closer of the group closes both |
| AC-5 | result | e6: a line after an operator, a line that starts with `->` | they go on with the line before: no made token |
| AC-6 | neighbours | e8: breaks and a comment line between two items | written after the `TClose`s the next line makes (FINDINGS B27) |
| AC-7 | neighbours | e9: a tab and eight spaces | one column (FR-COMP-041) |
| AC-8 | neighbours | e10: a list over two lines, the second further left | inside a group a line that follows no asking line goes on: the columns open nothing |
| AC-8b | result | e22: the body of a lambda on the lines after `(x =>`, then `)` on a line of its own | a block with a `TNext` between its lines, closed by the closer of the group (FR-COMP-048 point 6) |
| AC-8c | errors | e23: the body of `(x =>` at the column of its line | the diagnostic of FR-COMP-041 point 7, as outside a group |
| AC-9 | result | e21: `with timeout 100 do` and its body | `do` asks for a body: a block (ASSUMPTIONS A12) |
| AC-10 | errors | e12, e20: a right layout; an empty file | no diagnostic; no token |
| AC-11 | errors | e13: `\|.` written | the token is bad, and the diagnostic says it is not part of the language (FR-COMP-041 point 9) |
| AC-12 | errors | e14: a body at the column of the line that asked for it | the diagnostic names both columns (FR-COMP-041 point 7) |
| AC-13 | errors | e15, e19: a line further right that goes on with nothing; a second clause further right | the diagnostic names the column of its part (FR-COMP-048 point 5) |
| AC-14 | errors | e16, e18: a line at a column where no open part stands | the diagnostic names the columns it can stand at, the innermost first (FR-COMP-048 points 2 and 4) |
| AC-15 | errors | e17: a declaration at column 2 | the diagnostic names its column (FR-COMP-048 point 1) |
| AC-16 | targets | the unit checks | pass on x86_64-linux (LLVM) and x86_64-elf (the pure encoder) |
| AC-17 | result | the comparison run: every source of the compiler and of the suites but the cases written not to build (`expect-build-error`), in groups of 100 paths | no diagnostic, and every group read (FR-COMP-048 AC-6) |
| AC-17b | context | the comparison run reads the libraries of `.stable/deps`, as other projects get them; e24: a program with agents | no diagnostic; the block of `main` with its statements and its options |
| AC-18 | speed | 10 000, 20 000 and 30 000 lines nested four deep | 10 000 lines more give as many tokens more at each size; the instructions at n, 2n and 3n grow by two steps, the second under 1.2 times the first and the first at least 500 000 000 (tests/runtime/growth.sh, ASSUMPTIONS A35), n = 5 000 |
| AC-19 | memory | peak resident memory at n, 2n and 3n | the peak at n, 2n and 3n grows by two steps, the second under 1.2 times the first and the first at least 4 096 KB (growth.sh), n = 20 000 |

Not covered here: the parser that reads these tokens (TS-COMP-057; the reader in use reads them from step 2, TASK-0172); the reader in use, which
reads the columns itself and which the suites cover as before; the lexer (TS-COMP-055).
