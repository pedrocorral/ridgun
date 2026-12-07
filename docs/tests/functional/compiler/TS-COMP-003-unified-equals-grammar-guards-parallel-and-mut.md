---
id: TS-COMP-003
title: "`=` comes before every guard block, `||` bindings replace `where`, and only a `mut` variable is assigned again"
level: functional
covers: [FR-COMP-003]
status: automated
automated_in:
  - src/test/ridgun/test core language.ridgun
  - src/test/ridgun/test lib and plugins.ridgun
  - tests/cases/guards/closer_after_parallel.ridgun
  - tests/cases/guards/conditional_binding.ridgun
  - tests/cases/guards/mixfix_clamp.ridgun
  - tests/cases/guards/nested_decision_tree.ridgun
  - tests/cases/logic/bool_operators.ridgun
  - tests/cases/logic/uppercase_and_fails.ridgun
  - tests/cases/parallel/dag_values.ridgun
  - tests/cases/variables/immutable_reassign_fails.ridgun
  - tests/cases/variables/mut_reassign.ridgun
---
# TS-COMP-003 — The `=` block grammar (`|`, `||`, closers) and `mut` variables

## Preconditions / fixtures
- The compiler `bin/ridgunc` (or the one named by `RIDGUNC`).
- Run the cases with `sh tests/run-groups.sh guards logic parallel variables`. The runner builds each case with `--strict`, for LLVM and for the pure x86-64 encoder. For WebAssembly: `FLAGS=--wasm sh tests/run-groups.sh guards logic parallel variables`.
- The two unit suites are programs of `src/test/ridgun/`; `bin/stable test` builds and runs them from the repository root. `test lib and plugins.ridgun` needs `bin/stable`, the libraries (`str`, `io.ridgunlib`) and a shell.

## Steps / inputs
| Test file | What it checks |
|---|---|
| `tests/cases/guards/mixfix_clamp.ridgun` | An `op ::` clause with `=` before its guards (Case 1 of the requirement, `clamp x between lo and hi =`) gives `0`, `10`, `5`. |
| `tests/cases/guards/conditional_binding.ridgun` | A local binding whose value is a guard block (`discount =` then `\|` lines), followed by a last expression (Case 2), gives `80`, `90`, `40`. |
| `tests/cases/guards/nested_decision_tree.ridgun` | The decision tree of four levels of Case 3, each level ended by the column of the next line (FR-COMP-041). Every leaf is reached once. |
| `tests/cases/guards/closer_after_parallel.ridgun` | A `\|\|` block ended by the next statement, then a guarded binding ended by its `otherwise`, then a last expression (`charge order` of Case 3) gives `150` and `50`. |
| `tests/cases/parallel/dag_values.ridgun` | `\|\| expr -> var` bindings under a header expression give `775`; `\|\| expr` lines without a name give a tuple in the order they are written (Case 4). |
| `tests/cases/variables/mut_reassign.ridgun` | `mut x = 1`, then `x = x + 2` and `x = x * 2` in the same block, give `1`, `3`, `done 6`. |
| `tests/cases/variables/immutable_reassign_fails.ridgun` | `x = 1` then `x = 2` without `mut` does not build. The case expects a build error and no text of the message. |
| `tests/cases/logic/bool_operators.ridgun` | `and`, `or`, `xor`, `not` on `Bool` give their truth tables. |
| `tests/cases/logic/uppercase_and_fails.ridgun` | `True AND False` does not build; the error has the word `undefined`. |
| `src/test/ridgun/test core language.ridgun` | Section "FR-COMP-003": `route request` (a tree of four levels ended by columns, 11 inputs), `compute shipping` (two guarded bindings), `parallel dag calc` (three `\|\|` bindings where the third reads the first two, closed with `\|\|.`), `parallel dag bottom`, `accum and rebind` (a `mut` list assigned again: one live block before and one after), `eval logic ops`. |
| `src/test/ridgun/test lib and plugins.ridgun` | In its `--strict` checks: a program with a parameter named `where` (`op where = (where, where + 1)`) passes `ridgunc check --strict`. |

## Expected results (map to acceptance criteria)
- FR-COMP-003 AC1 → `mixfix_clamp.ridgun` (operator clause), `conditional_binding.ridgun` (local binding), `nested_decision_tree.ridgun` (nested tree), `test core language.ridgun` (`route request`, `compute shipping`). A function clause (`fn ::`) with `=` before `|` is in `dag_values.ridgun` (`fib`, `fact`) and in `nested_decision_tree.ridgun`. No test checks that a guarded clause without `=` is refused: see "Not covered here".
- FR-COMP-003 AC2 → `dag_values.ridgun` and `closer_after_parallel.ridgun` (`|| expr -> var`); `test core language.ridgun` (`parallel dag calc`, `parallel dag bottom`). "`where` is no longer a reserved keyword": `test lib and plugins.ridgun` (a parameter named `where` passes `--strict`). The form `|| expr -> target[i, j]` of Case 4 is not proven by a test of this TS.
- FR-COMP-003 AC3 → `mut_reassign.ridgun` (a `mut` variable takes new values), `immutable_reassign_fails.ridgun` (the build stops; the name `ErrImmutableReassign` of the requirement is not checked), `test core language.ridgun` (`accum and rebind`: after `items = [10, 20, 30, 40]` the count of live blocks is the same as before, so the old list was freed). The order "+1 on the new value before -1 on the old one" for a variable that is assigned from itself (`x = x[0]`) is not proven.
- beyond the criteria → `bool_operators.ridgun`, `uppercase_and_fails.ridgun` and `eval logic ops` prove point 4 of the Statement (lowercase `and`, `or`, `xor`, `not`). `closer_after_parallel.ridgun` and `nested_decision_tree.ridgun` prove the closers `|.` and `||.` at the end of a line (point 2); a closer alone on the next line is not proven.

## Not covered here (to avoid duplication)
- The requirement says every guarded clause "SHALL require `=`". Since 1.0.99 the compiler refuses a clause without it and `tests/cases/syntax/guard_without_equals_fails.ridgun` checks that (see "Added with 1.0.99" below); before, the unit suites had such clauses and the compiler accepted them.
- see TS-COMP-017 for guards with no `otherwise` that match nothing.
- see TS-COMP-008 for the tuple result written `=> Int Int` (the second marker of `dag_values.ridgun`).
- `tests/cases/parallel/dag_cycle_fails.ridgun` (no marker) checks that `||` bindings that depend on each other in a circle do not build. No point of FR-COMP-003 states this.
- Short-circuit `and` / `or`: see TS-COMP-013.

## Added with 1.0.99 (2026-11-29): `=` before `|` is required
- `tests/cases/syntax/guard_without_equals_fails.ridgun`: a function clause whose guards come on the next line with no `=` after its patterns stops the build with `a guard must come after '=': write `name patterns =` and then the guards on the lines below (FR-COMP-003) (in the function 'sign')`. Up to 1.0.98 the compiler accepted that form (the form of Haskell) although FR-COMP-003 AC1 says `=` precedes `|`; the 1 916 clauses of this repository, of its tests and of its documents were written with `=`.
- Every other case of `tests/cases` is the proof that the form with `=` is the one that builds.
