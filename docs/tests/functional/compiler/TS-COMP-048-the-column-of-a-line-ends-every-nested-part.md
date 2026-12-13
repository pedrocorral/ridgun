---
id: TS-COMP-048
title: The column of a line says where a declaration, a clause and a line of a block end
level: functional
covers: [FR-COMP-048]
status: planned
automated_in: []
---
# TS-COMP-048 — The column of a line ends every nested part

The cases are written with the layout pass of the new reader (step 1 of
`docs/compiler/design/08-migration.md`). What the installed compiler (1.1.68) does with each was
checked on 2026-12-13 and is given, so the change is known.

## Preconditions / fixtures
- `bin/ridgunc`; run with `./bin/ridgunc run tests/run.ridgun layout`; a case of a build error
  checks the message and its place.

## Steps / inputs
One small program for each row.

## Expected results (map to acceptance criteria)
| AC | Case to write (`tests/cases/layout/…`) | Expected | 1.1.68 today |
|---|---|---|---|
| AC-1 | `a_declaration_not_at_column_0_does_not_build` | a syntax error at the line | the same |
| AC-2 | `a_clause_at_another_column_does_not_build` (further right; further left) | an error at the line, with the column of the clauses | builds |
| AC-3 | `a_line_further_right_that_goes_on_with_nothing_does_not_build` (`a = 1` then `b = 2`; `total = add 1` then `2`) | a syntax error at the second line, with the column of the block | the first builds; the second gives an error about a function that has no text |
| AC-4 | `a_line_that_goes_on_stands_further_right` (after `1 +`; a line that starts with `->`) | further right: prints 3 and `[3, 4]`; at the column of the block or further left: an error at the line | builds at every column, also left of the block |
| AC-5 | `a_line_at_a_column_no_part_has_does_not_build` | an error with the columns it could stand at | builds |
| AC-6 | the comparison run of step 1 over `src/` and `tests/cases/` | every file builds as before, or is listed and corrected | — |
| AC-7 | `stable format` twice on each source of the compiler | no change in the second run | — |
