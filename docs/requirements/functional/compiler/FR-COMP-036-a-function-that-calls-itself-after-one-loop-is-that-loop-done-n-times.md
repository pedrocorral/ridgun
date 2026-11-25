---
id: FR-COMP-036
title: A function that calls itself after one loop on tensors is that loop done n times
status: approved
priority: should
created: 2026-11-25
updated: 2026-11-25
depends_on:
  - FR-COMP-031
related:
  - FR-COMP-034
  - ADR-0020
  - ADR-0021
verified_by: [TS-COMP-036]
---
# FR-COMP-036 — A function that calls itself after one loop on tensors is that loop done n times

## State
| Criterion | State |
|---|---|
| AC-1 | Done in 1.0.87 and before. |
| AC-2 to AC-8, AC-10 to AC-13 | Done in 1.0.88: `tests/cases/tensors/steps_that_repeat_by_what_they_are.ridgun`, `tests/runtime/run-repeated-steps.sh`, `tests/cases/perf/a_step_written_another_way_costs_the_same.ridgun`. What each does not cover: TS-COMP-036, "Trace". |
| AC-9 | Done in 1.0.88 for what is not taken. A taken `==` below its bound is not tested (the function as written does not stop). |

Measured on 2026-11-25 (ten times a step of two statements on two tensors of 16 words): written as 1.0.87 took it 128 ns; with the counter first and `k == 0`, 143 ns on 1.0.88 and 747 ns on 1.0.87.
