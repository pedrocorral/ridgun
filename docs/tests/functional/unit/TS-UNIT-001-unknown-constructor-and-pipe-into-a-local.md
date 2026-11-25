---
id: TS-UNIT-001
title: An unknown constructor in a pattern is a build error; a pipe into a name that a record field also has binds a local
level: functional
covers: [FR-COMP-005, FR-COMP-014]
status: automated
automated_in:
  - src/test/ridgun/test core language.ridgun
  - tests/cases/adts/rg106_unknown_constructor_in_pattern.ridgun
  - tests/cases/functions/auto_unit_return_discard.ridgun
  - tests/cases/names/pipe_into_local_vs_record_field_and_unary_fn.ridgun
  - tests/cases/records/pipe_into_local_named_like_field.ridgun
  - tests/cases/tuples/mask_length_long_fails.ridgun
  - tests/cases/tuples/mask_length_short_fails.ridgun
  - tests/cases/tuples/mask_out_of_range_fails.ridgun
  - tests/cases/tuples/mask_type_mismatch_fails.ridgun
---
# TS-UNIT-001 — An unknown constructor in a pattern, and a pipe into a local named like a field

## Preconditions / fixtures
- The compiler under test: `bin/ridgunc` (or `RIDGUNC=<path>`).
- Run the cases with `sh tests/run-groups.sh adts records`. Each case is built with the LLVM back end and with the pure x86-64 encoder. `FLAGS=--wasm` builds them for WebAssembly.
- Level: the id says `UNIT`, but both tests are acceptance cases run through the compiler (`tests/cases/`). No unit test of a compiler function carries this marker. The level is `functional`.
- The two tests are regression cases of two defects. They have no common subject.

## Steps / inputs
| Test file | What it checks |
|---|---|
| `tests/cases/adts/rg106_unknown_constructor_in_pattern.ridgun` | A clause matches a constructor `Nope` that no type declares. The build stops with `unknown constructor 'Nope' in pattern` (defect RG-106: the compiler guessed `Int` for the payload). |
| `tests/cases/records/pipe_into_local_named_like_field.ridgun` | A record has a field `target`. In a block, `look s -> target` followed by `target + 1` binds a local `target` and reads it; it does not call the accessor of the field. The program prints `4`. |
| `src/test/ridgun/test core language.ridgun` | Unit suite (run by `bin/stable test`), section "FR-COMP-014": a pipeline written in four ways gives `[8, 10, 12, 14]`; a pipeline of several lines with `fold`; a sequence mask and an agent as stages; `-> ()`; a pipe into a local named like a record field. |

## Expected results (map to acceptance criteria)
- FR-COMP-005 AC-1 → not proven by an automated test of this TS; see TS-COMP-005 (`tests/cases/adts/shared_constructors.ridgun`).
- FR-COMP-005 AC-2 → not proven by an automated test of this TS; see TS-COMP-005 (`tests/cases/adts/expand_and_merge.ridgun` and `tests/cases/adts/expand_record.ridgun`).
- FR-COMP-005 AC-3 → not proven by an automated test of this TS; see TS-COMP-005 (`tests/cases/adts/expand_and_merge.ridgun`).
- FR-COMP-005 AC-4 → not proven by an automated test of this TS; see TS-COMP-005 (`tests/cases/adts/type_name_variants.ridgun`).
- FR-COMP-005 AC-5 → not proven by an automated test of this TS; see TS-COMP-005 and TS-COMP-007 for words in function names.
- FR-COMP-014 AC-1 → partly: `test core language.ridgun` (section "FR-COMP-014") asserts that the pipeline written in four ways (`xs map f -> filter g -> … -> r`, `xs -> map f -> …`, the chain without `->` between stages, `map f xs -> …`) gives the same list `[8, 10, 12, 14]`. "The same AST" is not checked. `pipe_into_local_named_like_field.ridgun` and `pipe_into_local_vs_record_field_and_unary_fn.ridgun` prove that a statement that ends with `-> name` binds a local (point 3 of the Statement) when a record field or a unary function has the same name.
- FR-COMP-014 AC-2 → `test core language.ridgun`: a pipeline of several lines that start with `->` (with `fold`, `147`), a sequence mask as a stage (`-> (+ _ _ +) ->`, `200:OK`), an agent as a stage (`-> send to`, `-> ask to`), and `-> ()`. The four `mask_…_fails.ridgun` cases prove the errors of a mask (length, range, types).
- FR-COMP-014 AC-3 → partly: `test core language.ridgun` runs statements with no `_ =` (`discard int side effect 21`, `shell exec … -> ()`) and `auto_unit_return_discard.ridgun` proves that a `=> ()` function discards its last value. "Without memory leaks" is not checked.
- beyond the criteria → `rg106_unknown_constructor_in_pattern.ridgun` proves that a constructor no type declares, used in a pattern, is a build error with a message that names it. FR-COMP-005 states no such rule: its points are about constructors that exist in several types.

## Not covered here (to avoid duplication)
- see TS-COMP-005 for the other marked tests that name FR-COMP-005 (words of function names, a user function that shadows a builtin) and TS-COMP-007 for a parameter that does not hide a function with an underscore.
- see TS-COMP-017 for constructor patterns inside tuple and cons patterns and the run-time error when no clause matches (FR-COMP-017).
- No TS has the number of FR-COMP-014; its tests are in this TS (the cases below and the section "FR-COMP-014" of `test core language.ridgun`).
- The other tests that name FR-COMP-005 (`tests/cases/adts/shared_constructors.ridgun`, `expand_and_merge.ridgun`, `expand_record.ridgun`, `type_name_variants.ridgun`, the `names/` and `strict/` cases of point 5, and the section "FR-COMP-005" of `src/test/ridgun/test core language.ridgun`) prove criteria of FR-COMP-005 as a whole. They carry the marker of TS-COMP-005, the TS with the number of the requirement.

## Tests that got the marker on 2026-11-25
These files proved a criterion of this TS, or a point of its requirement, and carried no marker. They carry `@tests TS-UNIT-001` now and are in `automated_in`. What each one proves, as it was written when the list was made:

- `tests/cases/names/pipe_into_local_vs_record_field_and_unary_fn.ridgun` → FR-COMP-014 AC-1, partly (point 3: a non-terminal `expr -> name` binds a local when a record field or a unary function has the name; the terminal form calls it). The same promise as `pipe_into_local_named_like_field.ridgun`.
- `tests/cases/functions/auto_unit_return_discard.ridgun` → FR-COMP-014 AC-3, partly (point 4: a `=> ()` function discards its last value).
- `tests/cases/tuples/mask_length_long_fails.ridgun` → FR-COMP-014 AC-2, partly (point 2: the mask length must match the tuple). Its source line also names FR-COMP-008.
- `tests/cases/tuples/mask_length_short_fails.ridgun` → FR-COMP-014 AC-2, partly (the same). Also FR-COMP-008.
- `tests/cases/tuples/mask_out_of_range_fails.ridgun` → FR-COMP-014 AC-2, partly (the same). Also FR-COMP-008.
- `tests/cases/tuples/mask_type_mismatch_fails.ridgun` → FR-COMP-014 AC-2, partly (a mask keeps the types of the elements it selects). Also FR-COMP-008.
