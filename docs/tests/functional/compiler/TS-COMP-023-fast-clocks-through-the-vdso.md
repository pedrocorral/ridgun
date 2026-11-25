---
id: TS-COMP-023
title: "`sys time ns`, `sys time ms` and `sys wall time ms` give correct values and 1 000 000 reads of each stay under the limit"
level: functional
covers: [FR-COMP-023]
status: automated
automated_in:
  - tests/cases/runtime/clocks_through_the_vdso.ridgun
---
# TS-COMP-023 — Fast clocks through the vDSO

FR-COMP-023 has no section "Acceptance Criteria". This TS maps the test to the numbered items of its section "Requirements" (§1 to §4).

The one test checks values and has a time limit (`max-ms: 600`), so it is functional and performance at once.

## Preconditions / fixtures
- The compiler `bin/ridgunc` (or the one named by `RIDGUNC`).
- A Linux host whose kernel gives a vDSO.
- The LLVM tools for the LLVM path. The runner builds the case for LLVM and for the pure x86-64 encoder.
- A machine that is not loaded, for the time limit. Do not run the group under `nice`.
- Run: `sh tests/run-groups.sh runtime`.

## Steps / inputs
| Test file | What it checks |
|---|---|
| `tests/cases/runtime/clocks_through_the_vdso.ridgun` | 1 000 000 reads of `sys time ns` never go backwards. `sys time ms` is above 0. `sys wall time ms` is above 1 700 000 000 000 (a date after 2023). 1 000 000 reads of `sys time ms` and of `sys wall time ms` end. The whole run stays under 600 ms. |

## Expected results (map to acceptance criteria)
- FR-COMP-023 §1 (values) → partly, `clocks_through_the_vdso.ridgun`. It proves that `sys time ns` never goes backwards and that the wall clock is a plausible number of milliseconds since 1970. It does not compare `sys time ms` with `sys time ns`, and it does not compare the wall clock with another source.
- FR-COMP-023 §2 (vDSO, with the system call as fallback) → not proven by an automated test of this TS. The time limit fails if every read is a system call of about 320 ns (3 000 000 reads would take about 960 ms), so the case shows the fast path only by its speed. No test runs without a vDSO.
- FR-COMP-023 §3 (one implementation) → not proven by an automated test of this TS. It is a property of the sources, not of a run.
- FR-COMP-023 §4 (speed) → partly, `clocks_through_the_vdso.ridgun`. The limit is 600 ms for the whole run (three loops of 1 000 000 reads). The requirement is 200 ms for each clock. The case does not time each clock alone.

## Not covered here (to avoid duplication)
- `sys call` with a buffer, which also reads a clock (`clock_gettime`): see TS-COMP-022.
- Clocks on Windows through the system layer (FR-COMP-015): no TS proves them.
- Other clocks and time zones: out of scope of FR-COMP-023.

## Tests without a marker that belong here
none
