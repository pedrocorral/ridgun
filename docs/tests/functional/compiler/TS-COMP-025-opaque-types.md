---
id: TS-COMP-025
title: Other modules hold and compare values of an opaque type but cannot build, match, read, update or expand it
level: functional
covers: [FR-COMP-025]
status: automated
automated_in:
  - tests/cases/opaque/opaque_constructor_call_is_private.ridgun
  - tests/cases/opaque/opaque_constructor_pattern_is_private.ridgun
  - tests/cases/opaque/opaque_expand_is_private.ridgun
  - tests/cases/opaque/opaque_field_accessor_is_private.ridgun
  - tests/cases/opaque/opaque_record_by_position_is_private.ridgun
  - tests/cases/opaque/opaque_record_with_is_private.ridgun
  - tests/cases/opaque/opaque_values_pass_through_other_modules.ridgun
  - tests/cases/types/an_opaque_record_is_given_no_field_by_another_module.ridgun
---
# TS-COMP-025 — Opaque types

## Preconditions / fixtures
- The compiler under test: `bin/ridgunc` (or `RIDGUNC=<path>`).
- Run the cases with `sh tests/run-groups.sh opaque`. Each case is built with the LLVM back end and with the pure x86-64 encoder. `FLAGS=--wasm` builds them for WebAssembly.
- Every case is one file with two modules: `module :: store` declares `opaque type TenantScope` and `opaque type Session`; `module :: main` imports `store`.
- Six cases expect a build error and compare the text of the message (`expect-build-error`).

## Steps / inputs
| Test file | What it checks |
|---|---|
| `tests/cases/opaque/opaque_values_pass_through_other_modules.ridgun` | The main module holds, passes, stores in a list and compares opaque values. The defining module builds, matches, reads, updates and expands them. The program builds and prints the expected lines. |
| `tests/cases/opaque/opaque_constructor_call_is_private.ridgun` | The main module calls the constructor `UnsafeTenantScope`. The build stops. The message names the constructor, the type, the module `store` and the function `peek`. |
| `tests/cases/opaque/opaque_record_by_position_is_private.ridgun` | The main module builds a `Session` by position. The build stops. |
| `tests/cases/opaque/opaque_constructor_pattern_is_private.ridgun` | The main module matches the constructor in a function clause. The build stops. |
| `tests/cases/opaque/opaque_field_accessor_is_private.ridgun` | The main module reads a field of an opaque record with its accessor. The build stops. |
| `tests/cases/opaque/opaque_record_with_is_private.ridgun` | The main module updates an opaque record with `with`. The build stops. The message names the type and the module. |
| `tests/cases/opaque/opaque_expand_is_private.ridgun` | The main module writes `expand type` on the opaque type. The build stops. The message names the type and the module. |

## Expected results (map to acceptance criteria)
- FR-COMP-025 AC1 → `opaque_values_pass_through_other_modules.ridgun`.
- FR-COMP-025 AC2 → `opaque_constructor_call_is_private.ridgun` (the message names the type and the module).
- FR-COMP-025 AC3 → `opaque_constructor_pattern_is_private.ridgun`.
- FR-COMP-025 AC4 → `opaque_field_accessor_is_private.ridgun`.
- FR-COMP-025 AC5 → `opaque_record_with_is_private.ridgun` (`with`), `opaque_expand_is_private.ridgun` (`expand type`).
- FR-COMP-025 AC6 → `opaque_values_pass_through_other_modules.ridgun`; the module `store` of every other case also holds the same code and must be accepted before the error of `main` is reported.
- beyond the criteria → `opaque_record_by_position_is_private.ridgun` proves requirement 2.2 (an opaque record built by position), which no acceptance criterion states. `opaque_constructor_call_is_private.ridgun` proves the full form of the message of requirement 6 for a constructor.

Not proven by an automated test of this TS (points of "Requirements" that have no acceptance criterion):
- A constructor or an accessor named as a value (`map UnsafeTenantScope xs`), points 2.1 and 2.4.
- A constructor pattern at a depth below the top of a clause, point 2.3.
- Opaque values in agent messages, point 1.
- A `.ridgunlib` that holds an opaque type, point 8.

## Not covered here (to avoid duplication)
- see TS-COMP-005 for `expand type` and shared constructors of types that are not opaque (FR-COMP-005).
- Module visibility of names (`export`, a name in two modules) is FR-COMP-032, proven by `tests/runtime/run-modules.sh`.
- The known limit of FR-COMP-025 (`echo` shows the content of an opaque value) is not tested.

## Tests without a marker that belong here
none
