---
id: TS-COMP-036
title: A function that calls itself after one loop on tensors is taken as that loop done n times, in any way of writing, and gives what the function as written gives
level: functional
covers: [FR-COMP-036]
status: automated
automated_in:
  - tests/cases/parallel/lines_that_need_each_other_and_lines_below_alternatives_start_no_thread.ridgun
  - tests/cases/perf/one_computation_written_as_calls_a_pipe_names_and_lines_costs_the_same.ridgun
  - tests/cases/perf/values_below_the_alternatives_cost_what_they_cost_written_inside_them.ridgun
  - tests/cases/tensors/steps_that_repeat_by_what_they_are.ridgun
  - tests/cases/tensors/steps_with_stops_written_other_ways.ridgun
  - tests/cases/tensors/steps_with_several_stops_or_their_own_condition.ridgun
  - tests/cases/tensors/step_in_place_reads_a_table_by_index.ridgun
  - tests/cases/tensors/real_literal_in_a_loop_that_writes_in_place.ridgun
  - tests/cases/tensors/step_after_clauses_that_stop_for_some_values.ridgun
  - tests/cases/tensors/step_of_one_statement_that_reads_its_state_twice.ridgun
  - tests/cases/tensors/step_that_reads_a_function_with_no_parameters.ridgun
  - tests/cases/tensors/step_with_a_result_named_as_a_parameter.ridgun
  - tests/cases/tensors/step_with_new_names_and_a_write.ridgun
  - tests/cases/perf/a_step_written_another_way_costs_the_same.ridgun
  - tests/cases/perf/steps_with_two_stops_cost_the_same_and_leave_nothing.ridgun
  - tests/runtime/run-repeated-steps.sh
---
# TS-COMP-036 — Steps that repeat

## What is tested
| Test | What it holds |
|---|---|
| `tensors/steps_that_repeat_by_what_they_are.ridgun` | Eleven functions that must be taken (`n1` to `n7` with new names, `p1` to `p4` with writes in place) and twelve that must not (`x1` to `x12`), each called for 0, 1, 2 and 9 times; every element read is printed. The expected output is what 1.0.87 printed, which took none of them, with two values corrected by hand (a fault of 1.0.87 in `(tensor sum a) + k`, FR-COMP-031 AC-35). |
| `perf/a_step_written_another_way_costs_the_same.ridgun` | The same step with the counter first and `k == 0` takes no more than 1.3 times the step written as 1.0.87 took it, the best of five runs of each (tests/README.md); same words; at most 40 MB. |
| `runtime/run-repeated-steps.sh` | Each of the twenty-three functions alone in a program: the IR of the LLVM back end has a loop that runs several times for `n1` to `n7` and `p1` to `p4`, and none for `x1` to `x12`, nor for a step in the first way of writing that reads a clock as a number of its loop. Also the checks of FR-COMP-031 AC-32. A step of `tests/gate.sh` and of the policy. |

The ways of writing, by function: `n1` the counter first; `n2` the stop `k == 0`; `n3` a counter that goes up to a fixed parameter, the stop gives one tensor; `n4` a step of 2 with a bound that is not a multiple, the stop gives a number made from the state and the counter; `n5` the stop is an earlier clause with a literal and gives the state in another order; `n6` the loop reads its counter, `ctr + at` and `at * 3`; `n7` a branch that reads only fixed things before the step; `p1` in place, the counter first; `p2` in place, `k == 0`, the loop reads its counter; `p3` in place, a counter that goes up by 3 (`top < i`), the stop gives a number; `p4` in place, the stop is an earlier clause. Not taken: `x1` the tensors change places; `x2` the state read by index; `x3` a number times itself; `x4` a stop that reads the state; `x5` two stops that count; `x6` a step of two loops; `x7` a number that moves away from its bound; `x8` a clause before that stops for some values only; `x9` a stop that reads a tensor, called with the written tensor under both names (1.0.88 took `x8` and `x9` and gave other values); `x10` a plain stop that compares two tensors, one of them the written one (1.0.89 took it); `x11` a number of the loop that is a call.

The five `step_...` cases are the programs of the third reading (2026-11-26), one for each fault it confirmed. Each prints what the same program prints with a statement between the loop and the call, which no rule takes. `x12` of the main case: one statement that reads its state at three places.

## Trace
- FR-COMP-036 AC-1 → the cases of TS-COMP-031 (AC-17, AC-20, AC-32), unchanged, and the first checks of `run-repeated-steps.sh`.
- AC-2 → `n1`, `p1`. Only the first place of the counter; a middle place is in `n3` and `n6` (the counter is not last).
- AC-3 → `n2`, `n3`, `n4`, `p2`, `p3`. `k < 1`, `0 >= k`, `i == top`, `top <= i`: `steps_with_stops_written_other_ways.ridgun` (the values for 0, 1 and 5 times; that the four are taken was checked by hand on 1.0.93, 6 loops that run several times in its IR, and is not held by a script).
- AC-4 → `n5`, `p4`.
- AC-5 → `n3` (one tensor), `n4` (a number), `n5` (another order). Not covered: the state with a fixed parameter.
- AC-6 → `n6`, `p2`.
- AC-7 → `n7`, with the flag under and over its bound.
- AC-8 → `x1` to `x11`. Not covered by values: a call with an effect as a number of the loop (only that it is not taken, in `run-repeated-steps.sh`). Not covered: a function with two calls of itself.
- AC-9 → `x5` (a stop `==` with a step of 2 is not taken; the second stop ends it) and the calls with 0 times. Not covered: a taken `==` given a counter below its bound (the function as written does not stop).
- AC-10 → `p1` to `p4` against `n1` to `n5`.
- AC-11 → `run-repeated-steps.sh`.
- AC-12 → the runner (LLVM and the pure x86-64 encoder; WebAssembly with `--wasm`); `tests/runtime/run-fuse-levels.sh` takes the `tensors` case at levels 2, 3 and 4.
- AC-14, AC-15, AC-16 → `steps_with_several_stops_or_their_own_condition.ridgun`: `t1`, `t5`, `t6` (several stops), `t2`, `t3` (its own condition), `t4` (`==` with a step of 2), `t7` (AC-19: the step in a middle branch), `t8` (AC-18: a bound that is the largest and the smallest whole number), for 80 pairs of a counter and a bound each, against the output of the same program made so that no rule takes it; all eight taken, each alone, in `run-repeated-steps.sh`. `x5` of the main case is taken since 1.0.94.
- AC-14, AC-15, AC-19 (cost and memory) → `perf/steps_with_two_stops_cost_the_same_and_leave_nothing.ridgun`: the words of the step with one stop, no block left, each no more than 1.8 times its time (measured 1.5).
- AC-20 → `step_in_place_reads_a_table_by_index.ridgun`: `h1` for 0, 1, 2 and 7 times with the table apart, the tensor written itself and another name of it; `h2` (two statements with a table each: one loop that asks, taken) with its tables apart and not. Taken or not, each alone: `run-repeated-steps.sh`.
- Point 5 (a number written in the text) → `real_literal_in_a_loop_that_writes_in_place.ridgun`: a step that halves a `Real` tensor, 0, 1, 3 and 5 times, and two statements with `0.5` that share a loop, apart and with one tensor under two names.
- AC-17 → `run-repeated-steps.sh`, last check: `ridgunc steps` on the two cases against the builds, 29 functions.
- AC-13 → the `perf` case. Measured on 2026-11-25: 128 ns for the way 1.0.87 took, 143 ns for the other, 747 ns for the other on 1.0.87.
