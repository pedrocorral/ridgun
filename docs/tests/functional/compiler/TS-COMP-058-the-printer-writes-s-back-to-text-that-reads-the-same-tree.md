---
id: TS-COMP-058
title: The printer of stage 2 writes S back to text that reads the same tree, changing spaces and line breaks only, its comments put back by span, in time and memory that grow as its input
level: functional
covers: [FR-COMP-047, FR-COMP-041, FR-COMP-048, FR-COMP-008]
status: automated
automated_in:
  - src/test/ridgun/test print.ridgun
  - tests/runtime/run-print.sh
  - tests/runtime/reading-stage.sh
  - src/test/ridgun/test formatter.ridgun
  - tests/runtime/run-formatter.sh
  - tests/runtime/run-stable.sh
---
# TS-COMP-058 — The printer writes S back to text that reads the same tree

Step 1 of `docs/compiler/design/08-migration.md` (TASK-0182) and 04 stage 2, `print`: S back to
text (`front/read/print`), the base of the formatter; the round trip `print (parse x)` is its golden
test (ASSUMPTIONS A22). Trees are compared in the dump of `front/read/dump`, places apart.

## Preconditions / fixtures
- `bin/ridgunc`; run `sh tests/runtime/run-print.sh` from the repository root (the gate runs it as
  the group `print`).

## Steps / inputs
The unit checks are sources written by hand, each with the text its print must be, or with the
round trip that must hold. The comparison run prints each source of the compiler, of the suites and
of the libraries of `.stable/deps` (`files` mode). The speed run takes a number n and prints a file
of n lines with comments and blank lines; `deep` and n print a call nested n deep.

## Expected results (map to acceptance criteria)
| AC | Aspect | Check | Expected |
|---|---|---|---|
| AC-1 | result | e1, e2, e23: a signature and its clauses; odd spaces; no kind word and `arch ::` | the clauses under the name (6, 0, 8); one space between words; `=  ` before a body on its line |
| AC-2 | result | e3, e4, e12, e13: a block, options, `\|\|` lines, a quota | each statement, option or line on a line of its own, two columns right of its line |
| AC-3 | result | e6, e7: a type on one line, its fields on the lines after it, its variants a line | as the source places them, the `\|` of a variant under the `=` |
| AC-4 | result | e8, e26: the body of a lambda on the lines after `=>` inside a group; its parameters as one row, or rows told apart by `,` | the block two columns right of its line, the group closed after it; the parameters as written |
| AC-5 | result | e9: a row the source broke over lines | one line |
| AC-6 | neighbours | e11: `xs[0]`, `-x`, a mask, a raw text, a text with code, a list, a tuple, an update | touching atoms touch; each written as its bytes |
| AC-7 | neighbours | e5, e15, e10: a header, a comment after code, a comment line in a block, a comment after `=`, a comment inside a broken row | each put back by its span; the rest of the row four columns right; no line ends with a space |
| AC-8 | neighbours | e5: three blank lines | two (ASSUMPTIONS A23) |
| AC-9 | result | e19, e20, e24, e25: options on the line of `=` and of `->`; options on the lines after `->` | on the line where the layout reads them so (`opens body`); on the lines after when the source puts them there |
| AC-10 | result | e21, e22: `\|\|` lines and guards after the atoms of a row | on the lines after the row, two columns right of its line (FR-COMP-048) |
| AC-11 | errors | e16, e17: the round trip of a source with odd spaces and comments, and of a right one | it holds: no diagnostic, the same dump, the same comments, the same text printed again |
| AC-12 | result | e18: an empty file | one line break |
| AC-13 | context | e14: a program with agents | as written |
| AC-14 | targets | the unit checks | pass on x86_64-linux (LLVM) and x86_64-elf (the pure encoder) |
| AC-15 | errors, context | the comparison run: every source of the compiler, of the suites and of the libraries of `.stable/deps` that parses with no diagnostic, in groups of 100 paths | the round trip holds for each; a fault names the file and the first difference; every group read |
| AC-16 | speed, memory | 10 000, 20 000 and 30 000 lines with comments and blank lines (lexer, layout, parser, printer) | 10 000 lines more give as many lines more; the instructions at n, 2n and 3n grow by two steps, the second under 1.2 times the first and the first at least 500 000 000 (tests/runtime/growth.sh, ASSUMPTIONS A35), n = 5 000; the peak at n, 2n and 3n grows by two steps, the second under 1.2 times the first and the first at least 4 096 KB (growth.sh), n = 20 000 |
| AC-17 | speed, memory | a call nested n deep, n = 10 000, 20 000, 30 000 (`deep`) | the print grows by one step; the same lines of time and peak |
| AC-18 | result, neighbours, errors, targets | test formatter: `stable format` (`format ridgun source`) on odd spaces, on its own output, on comments and three blank lines, on a `(` not closed; both targets (run-formatter.sh) | the print of S; the same text again; the comments kept, two blank lines; diagnostics and no text written (08 step 1g, ASSUMPTIONS A38) |
| AC-19 | result, neighbours, errors | run-stable.sh: `stable format` on `arch ::`, `idem ::` and `fn ::` with lined-up columns, on files in the layout of the print, on files with `|.` and alternatives left of their block beside one that reads | the print of S and no change the second time; the files as they are; those that do not read left as they are, said, the other written, status 1. Runs when the gate builds `stable` (ASSUMPTIONS A6) |
| AC-20 | context | run-formatter.sh: every source of the compiler, of the suites and of the libraries of `.stable/deps` that must build, formatted (`test formatter files`) | no diagnostic but the decided ones (tests/runtime/reading-decided.txt); a second format changes nothing |
| AC-21 | speed, memory | run-formatter.sh: n lines with comments, blank lines and odd spaces formatted, n = 10 000, 20 000, 30 000 | the lines grow by one step; the instructions and the peak grow as n or n log n (growth.sh; FR-COMP-047 points 10 to 13) |

Not covered here: `stable format` through the `stable` program while it cannot be built (AC-19,
ASSUMPTIONS A6); long lines (the print does not break a row); `ridgunc dump --stage 2` (TS-COMP-059); the parser (TS-COMP-057).
