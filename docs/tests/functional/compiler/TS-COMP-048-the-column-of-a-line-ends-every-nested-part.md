---
id: TS-COMP-048
title: The column of a line says where a declaration, a clause and a line of a block end
level: functional
covers: [FR-COMP-048]
status: automated
automated_in:
  - src/test/ridgun/test layout.ridgun
  - tests/runtime/run-layout.sh
  - tests/runtime/run-print.sh
  - tests/cases/layout/a_line_after_an_operator_or_before_a_pipe_stands_further_right.ridgun
  - tests/cases/layout/a_line_after_an_operator_at_the_column_of_its_block_does_not_build.ridgun
  - tests/cases/layout/a_pipe_at_the_column_of_its_block_does_not_build.ridgun
---
# TS-COMP-048 — The column of a line ends every nested part

The layout of the reader (`docs/compiler/design/04-front.md`, stage 1b) has one off-side rule. Its unit checks give a text in and the tokens or the fault out; two cases show what a program sees.

## Expected results (map to acceptance criteria)
| AC | Where | What holds |
|---|---|---|
| AC-1 | `test layout`, e17 | A declaration at column 2: a fault at the line, with the column. |
| AC-2 | `test layout`, e18 and e19 | A second clause further left or further right: a fault at that line, with the columns it could stand at. |
| AC-3 | `test layout`, e15 | A line further right that goes on with nothing: a fault at it, with the column of its part. |
| AC-4 | `test layout`, e6; the two cases of `tests/cases/layout` | A line after an operator, or that starts with `->`, goes on when it stands further right; at the column of the block the build stops at that line. |
| AC-5 | `test layout`, e16 | A line at a column no part has: a fault that gives the columns it can stand at. |
| AC-6 | `run-print.sh`; the gate, which builds every source and every case | Every source and every case that builds is read by this reader. |
| AC-7 | `run-print.sh` | Each source is printed, read back to the same tree, and printed again gives the same text. |
