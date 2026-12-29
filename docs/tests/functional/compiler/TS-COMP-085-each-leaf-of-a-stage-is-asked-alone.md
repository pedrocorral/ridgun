---
id: TS-COMP-085
title: Each leaf of a stage is asked alone
level: functional
covers: [FR-COMP-047]
status: automated
automated_in:
  - src/test/ridgun/test matching.ridgun
  - src/test/ridgun/test laid leaves.ridgun
  - src/test/ridgun/test laid steps.ridgun
  - src/test/ridgun/test lowered leaves.ridgun
  - src/test/ridgun/test lowered steps.ridgun
  - src/test/ridgun/test checked leaves.ridgun
  - src/test/ridgun/test lexer.ridgun
  - src/test/ridgun/test layout.ridgun
  - src/test/ridgun/test print.ridgun
  - src/test/ridgun/test reader compose.ridgun
  - tests/runtime/run-design-names.sh
---
# TS-COMP-085 — Each leaf of a stage is asked alone

A leaf that has a row in a table of contracts takes values and gives values (09 K6, K7). A test of the
whole stage that passes does not say which leaf is right. So each is called by its name, with values
written in the test, and what it gives is compared.

## What is checked
| Aspect | Where | What it asks |
|---|---|---|
| result, neighbours | `test matching` | the decision tree of a choice reaches, on every value tried, the row that a reading of the rows one by one reaches: 5 832 lists of three rows on 15 values, the conditions held and not held |
| errors | `test matching` | a value no row takes ends where no arm is; a row that tests a column that does not exist is said |
| result, errors | `test laid leaves` | a statement of M to the words of L; a jump to no join, or with another number of values, is a fault |
| result, errors, neighbours | `test laid steps` | the steps the joins of stage 9 call: a value made, made in the block of another and taken apart; an element read and written; a loop from its plan to its value; a choice from what it reads to its last way; a function, its entry as a value and the words of a program |
| result, neighbours | `test lowered leaves` | a value delivered to each place it can go to; the way out of a node; a lambda and what it takes from around it |
| result, errors, neighbours | `test lowered steps` | the steps the joins of stage 7 call, on the nodes of a small program: the eight steps of a value, the units of a function, the function values its nodes make, the lines of `||`, the arms of a choice, a quota |
| result, errors | `test checked leaves` | what each part of a node is wanted as; a set of types made smaller; a constraint held and let go; the marks of a function; what strict mode, `idem` and `arch` refuse |
| result, errors | `test lexer` (e25 to e29), `test layout` (e31 to e36), `test print` (e92, e93), `test reader compose` (the last check) | the leaves of the reading of a text, of its lines, of its printing and of its names |
| context, errors | tests/runtime/run-design-names.sh | every leaf with a contract is called in a unit that imports its file; one that is not is refused by its name |
| targets | tests/runtime/run-units.sh | the same checks built by LLVM and by the x86-64 encoder |

## Not covered
- That the values of a check are the ones that matter: the script asks that a leaf is called, not how well.
- The leaves of `middle/opt`, whose rules have their own units and broken forms (`tests/runtime/run-rules.sh`).
- The leaves of a stage whose table of contracts is not written yet: the script cannot name them.
