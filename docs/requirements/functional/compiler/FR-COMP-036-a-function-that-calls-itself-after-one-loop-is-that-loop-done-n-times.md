---
id: FR-COMP-036
title: A function that calls itself after one loop on tensors is that loop done n times
status: approved
priority: should
created: 2026-11-25
updated: 2026-12-13
depends_on:
  - FR-COMP-031
related:
  - FR-COMP-034
  - ADR-0020
  - ADR-0021
verified_by: [TS-COMP-036]
---
# FR-COMP-036 — A function that calls itself after one loop on tensors is that loop done n times

## Statement
Ridgun has no loop statement: a program does a thing several times with a function that calls
itself. Sometimes what the function does each time is one loop over the elements of tensors
(FR-COMP-031 points 5 and 6). Then the program runs that loop the number of times inside one loop,
with no call, no tuple and no opening of the tensors in between. This requirement states which
functions are taken, by what they are and not by how they are written. It is the floor of the
installed compiler; the rule with no form and no limit is FR-COMP-047 point 14.

The form that the second half of FR-COMP-031 point 6 described has no rule of its own. It is one
of the ways of writing this rule takes.

1. **The step.** A branch of a function is a *step* when it is one loop on tensors followed, in
   last place, by a call of the function itself, and nothing else. One loop on tensors is one
   element-wise statement, or consecutive ones that run as one loop.
2. **What each parameter is, from what the call gives in its place.**
   - *state*: a tensor that gets a result of the loop (a new name bound by the loop), or a tensor
     the loop writes in place and that the call gives as it is;
   - *fixed*: a parameter the call gives as it is and the loop does not write;
   - *moving*: a whole number (`Int`) that gets itself with a constant added or taken away
     (`at + 4`, `k - 1`).

   A parameter that is none of these means the branch is not a step: two tensors that change
   places, a number multiplied, a tensor that gets a tensor the loop did not make.
3. **How many times.** The branches before the step say when the function stops. At least one of
   them counts. With several, the function stops at the first, so the number of times is the
   smallest of their numbers.
   - A stop that counts compares a moving number with something fixed (`k <= 0`, `k == 0`,
     `i >= n`, `0 < left`, a literal in the place of a parameter in an earlier clause). It gives a
     number of times that is known before the first time.
   - A stop that reads only fixed things never becomes true once the step runs, so it does not
     count.
   - Any other stop means the branch is not taken: one that reads the state, or a moving number
     not compared with something fixed.
   - A stop is read only when it is plain: whole-number parameters (`Int`), literals and
     operators. A stop with a call, or one that names a tensor (`b == c`), may read what is no
     parameter (a clock, a message), or a tensor that another name writes: the branch is not
     taken.
   - The branch of the step may have a condition of its own that is one comparison
     (`| k > 0 => ...`, `| i != top => ...`) in the place of `otherwise`: turned, it is one more
     stop.
   - `==` counts with any constant step while the bound is ahead and at a whole number of steps.
     When it is not, the function runs as written (it does not stop by that branch).
   - An earlier clause is a stop only when it stops for every value its literal takes: it has no
     branches, or its branches end in `otherwise`. Any other clause before the step means the
     function is not taken. (Since FR-COMP-038 the branches of a clause always end in
     `otherwise`, so no other clause builds.)
4. **What the compiler does.** For a step with a known number of times `n`, one or more: it runs
   the loop `n` times, then goes on with the function as written, called once with the values
   every parameter has after `n` times. The function as written then stops by its own branches
   and gives what it gives. So the first branches may give back anything: a tuple of the state,
   one tensor, a number made from the state, `()`.
5. **What the loop may read.**
   - The state, element by element. A tensor of the state that gets a new tensor is read at one
     place of the loop only, when the step is one statement. (Statements joined in one loop read
     each name once.)
   - A fixed tensor that is a parameter of the function, element by element or by index. A
     tensor under any other name, such as a function with no parameters, is asked each time by
     the function as written.
   - A fixed number that is plain: names, numbers written in the text, operators. The loop reads
     it once for all the times. So a call, which the function as written runs each time, is not
     taken.
   - A number made of moving and fixed numbers by `+`, `-` and `*` by a constant (`ctr + at`,
     `k * 4 + 1`): it moves by a constant each time. The counter is a moving number like any
     other.

   A step that writes in place may read a fixed tensor by index when that tensor shares no
   elements with any tensor the step writes.
   - Two parameters may hold one tensor, and a write is seen under both names (ADR-0020). A
     name does not say whether they do.
   - So the program asks when the step is entered, once for all the times: are the elements of
     the tensor read by index apart from the elements of every tensor written? When they are
     not, the function runs as written.
   - The question is the loop's own (FR-COMP-031 AC-37). Every loop that writes in place asks
     whether the tensors it writes share elements with the others it reads, step or no step.
   - A step that writes in place reads no tensor inside a number (`t_(0)`).

   Not read:
   - the state by index or inside a number. Each element is done all its times before the next
     piece of elements, so another place of the state is not at the same time;
   - a number that does not move by a constant (`at * at`).
6. **Meaning.** A function that is taken gives the same values, writes the same tensors and stops
   in the same cases as the function run as written. A function that never stops as written (a
   counter that moves away from its bound, `k == 0` reached from below) is not taken for those
   values: it runs as written.
7. **Where it is written does not matter.**
   - The step may be any branch of its clause: the branches before it are its stops, the branches
     after it stay as written.
   - The counter may be any parameter.
   - The stop may be a branch (`| k <= 0 => ...`) or an earlier clause with a literal
     (`rounds a b 0 = (a, b)`).
   - The function may have branches after the stops and before the step that read only fixed
     things.
8. **Telling.** (FR-COMP-047 point 14 asks a line for every function that calls itself.)
   `ridgunc steps <file>` prints one line for each function with a clause that ends
   in a loop on tensors and a call of itself: `name: taken`, or `name: not taken: ` and the first
   reason. The reason is said so that the programmer knows what to change ("the loop reads a
   tensor that is no parameter of the function: give it as a parameter").
   - A line says what the build does: the two never differ.
   - `tests/runtime/run-repeated-steps.sh` builds each form of this requirement. It fails when a
     step that must be taken is not, or when one that must not is. It holds that `ridgunc steps`
     says the same.

## Rationale
- Every iteration of a Ridgun program is a function that calls itself. So every function this
  rule takes stops paying, each time, the opening of its tensors, the making and taking apart of
  a tuple of results and a call.
- Measured on 2026-11-25 (1.0.87, one double round of ChaCha20 on sixteen tensors of one
  element): about 950 ns a round outside the rule, about 110 ns a round with new names inside it,
  about 36 ns in place inside it.
- Up to 1.0.87 the rule took one way of writing: the counter last, the first branch exactly
  `k <= 0`, the step counting down by one, the first branch giving back the state in the order of
  the parameters or `()`. A function written in any other way ran one loop for each call with no
  message.
- Owner, 2026-11-25: "ampliar/ensanchar todo lo humanamente posible. Dada la naturaleza de
  Ridgun, esta podría ser una gran inversión".
- The design and the options that lost: ADR-0021.

## Acceptance Criteria
1. **AC-1 (the first case holds)**: the functions of FR-COMP-031 AC-17, AC-20 and AC-32 are taken
   and give their values.
2. **AC-2 (any place of the counter)**: a step whose counter is the first or a middle parameter is
   taken and gives the values of the function run as written, for 0, 1, 2 and 9 times.
3. **AC-3 (other stops)**: `k == 0`, `k < 1`, `0 >= k`, a counter that goes up (`i >= n`,
   `i == n`, `n <= i`) with `n` a fixed parameter, and a step of 2 or 3 with a bound that is not
   a multiple, are taken. They give the values of the function as written, for bounds that are
   reached and bounds that are passed.
4. **AC-4 (a stop in an earlier clause)**: `rounds a b 0 = (a, b)` followed by the clause of the
   step is taken.
5. **AC-5 (any first branch)**: a function whose stop gives one tensor of the state, a number made
   from the state (`tensor sum a`), the state in another order, or the state with a fixed
   parameter, is taken and gives what the function as written gives.
6. **AC-6 (numbers that move)**: a loop that reads its counter, a sum of a moving and a fixed
   number (`ctr + at`), and a moving number times a constant, is taken. Each time reads the value
   of that time.
7. **AC-7 (stops that do not count)**: a plain branch before the step that reads only fixed
   parameters does not stop the function from being taken.
8. **AC-8 (not taken, and right)**: each of these runs as written and gives its values:
   - a function that stops for some values only before its step (an alternative
     `| 1 and k <= 2 => a` on `mode ->`);
   - one with a stop that reads a tensor which the call gives twice (`grow t t 100` with a stop
     on `tensor sum b`, or on `b == c`);
   - one whose loop reads a number that is a call;
   - one whose tensors change places in the call;
   - one that reads its state by index;
   - one whose number is multiplied by itself;
   - one whose stop reads the state;
   - (up to 1.0.93, one with two stops that count; it is taken since 1.0.94: AC-14);
   - one whose step is two loops;
   - one whose number moves away from its bound.
9. **AC-9 (a function that does not stop is not made to stop)**: a stop `==` is taken only while
   the bound is ahead and at a whole number of steps (`k == 0` with `k >= 1`; with a step of 2,
   `k` even: AC-16). When it is not, the function runs as written and gives its values. A
   counter of 0 or below given to a taken function gives what the first branch gives.
10. **AC-10 (both forms)**: AC-2 to AC-7 hold for a step with new names and for a step written
    with writes in place.
11. **AC-11 (told)**: `tests/runtime/run-repeated-steps.sh` counts, in the IR of the LLVM back
    end, the loops that run several times: some for each function of AC-2 to AC-7, none for AC-8.
12. **AC-12 (every back end)**: the cases print the same with the LLVM back end at levels 2, 3
    and 4, with the pure x86-64 encoder and with WebAssembly.
14. **AC-14 (several stops)**: a step with two stops that count (two numbers that move, or a
    literal clause and a branch) is taken. It gives the values of the function as written for
    every pair of a counter 0 to 7 and a bound 0 to 9, with new names and in place.
15. **AC-15 (its own condition)**: a step under `| k > 0` or `| i != top`, with the stop after
    it as `| otherwise =>`, is taken and gives the values of the function as written.
16. **AC-16 (`==` with any step)**: `k == 0` with a step of 2 is taken when `k` is even and above
    0, and runs as written when it is odd (a second stop ends it). It gives the values of the
    function as written in both.
18. **AC-18 (a bound with no limit)**: a step with two stops, one of them with the largest or the
    smallest whole number as its bound, gives the values of the function as written. (The number
    of times of that stop wraps; it must not be taken for the smaller.)
19. **AC-19 (the step in a middle branch)**: `| lim > 8 => b | k > 0 => step | otherwise => a` is
    taken and gives the values of the function as written. `ridgunc steps` has a line for it, and
    for a clause with a loop and a call of itself that is no step.
20. **AC-20 (a table read by index in a step in place)**: `a_i = a_i + tab_(p_i)` in a step that
    writes `a` is taken when `tab` and `p` share no elements with `a`, and gives the values of
    the function as written. Called with `a` itself as the table (`f a a p k`), it gives the
    values of the function as written too (it runs as written). `ridgunc steps`
    says it is taken.
    The three criteria that follow are the next step of this requirement and are not done
    (State). Until they are, points 3 and 5 and "Not in scope" say what holds: a number or a stop
    with a call is not taken. `tensor len` in AC-22 is no function of the language today.
21. **AC-21 (a number that is a quiet read)**: a step whose loop reads `key_(0)`, or
    `(first of key)` with `first of` a function that only reads, of a parameter the call gives as
    it is, is taken. It gives the values of the function as written, with new names and in
    place. In place, called with the written tensor as `key`, it runs as written and gives its
    values.
22. **AC-22 (a stop that is a quiet call)**: `| i >= list len xs => ...` and
    `| i >= tensor len a => ...` with `xs` and `a` given as they are count. The function is taken
    and gives its values.
23. **AC-23 (what is not quiet is not taken)**: a number or a stop that calls a function that
    prints, reads the clock, sends or receives a message, writes a tensor, or is a function given
    as a parameter, means the function runs as written. `ridgunc steps` says which call is not
    quiet.
17. **AC-17 (told)**: `ridgunc steps` says `taken` for each function the build takes and
    `not taken:` with a reason for each it does not, for the functions of the cases of this
    requirement.
13. **AC-13 (cost)**: a step taken in a way of writing that 1.0.87 did not take (the counter
    first, `k == 0`) takes no more than 1.3 times the time of the same step written in the way
    1.0.87 took.

## Not in scope
- A step that is more than one loop (statements that do not join: more than 150, two element
  types, a write and a read apart). There each time is several loops. What costs is the fixed
  cost of each loop, which is another work (docs/etc/fused_elementwise.md, "Not done").
- A number that moves by a fixed parameter and not by a constant (`at + stride`): the amount a
  number moves by is read from the text of the program. Next step of this requirement, with its
  own criteria.
- Statements of the step before the loop, and a stop that calls a function
  (`i >= list len xs`). Both are right only for a call with no effect that reads only fixed
  things, which the compiler has no way to know. Next step, with the rule for what has no effect.
- Functions that call each other, and a function that calls itself twice (a tree).
- The loops over rows of `arch ::` operations (FR-COMP-034 point 6) have their own rule for which
  parameters stay and which go up. The two rules answer the same question. Making them one is
  noted in ADR-0021 and not done here.

## State
The lines of the table are long.

| Criterion | State |
|---|---|
| AC-1 | Done in 1.0.87 and before. |
| AC-2 to AC-8, AC-10 to AC-13 | Done in 1.0.88, with the two functions of AC-8 that 1.0.88 took wrongly closed in 1.0.89 (`x8`, `x9`) and the two more of 1.0.90 (`x10`, `x11`; ADR-0021 "As built (1.0.89)" and "(1.0.90)"): `tests/cases/tensors/steps_that_repeat_by_what_they_are.ridgun`, `tests/runtime/run-repeated-steps.sh`, `tests/cases/perf/a_step_written_another_way_costs_the_same.ridgun`. What each does not cover: TS-COMP-036, "Trace". |
| 1.0.91 | One rule: the first way of writing goes through it. Five faults of the third reading closed, with a case each: `tests/cases/tensors/step_after_clauses_that_stop_for_some_values.ridgun`, `step_with_a_result_named_as_a_parameter`, `step_with_new_names_and_a_write`, `step_that_reads_a_function_with_no_parameters`, `step_of_one_statement_that_reads_its_state_twice`; `x12` of the main case. |
| AC-14 to AC-19 | Done in 1.0.94: `tests/cases/tensors/steps_with_several_stops_or_their_own_condition.ridgun` (`t1` to `t8`), `tests/runtime/run-repeated-steps.sh`. |
| AC-21 to AC-23 | Not done. Last step of TASK-0114 (ADR-0021, "Effects"). |
| AC-20 | Done in 1.0.95: `tests/cases/tensors/step_in_place_reads_a_table_by_index.ridgun` (`h1`, one statement, and `h2`, two statements with a table each: taken, with the tables apart, the tensor written, and another name of it), `tests/runtime/run-repeated-steps.sh`. |
| AC-9 | Done for what is not taken. A taken `==` below its bound is not tested (the function as written does not stop). |

Measured on 2026-11-25 (ten times a step of two statements on two tensors of 16 words): written
as 1.0.87 took it 128 ns; with the counter first and `k == 0`, 143 ns on 1.0.88 and 747 ns on
1.0.87.

## Deviations of the installed compiler
Checked on 1.1.68, 2026-12-13.
- Point 8: a function whose step stands under alternatives (`mode ->` with
  `| 1 and k <= 2 => a`, then `| otherwise =>` holding the guards and the step) gets no line from
  `ridgunc steps`. Its values are right. Written with a guard (`| mode == 1 and k <= 2 =>`) it
  gets its `not taken` line.

## History
- Up to 1.0.87: one way of writing was taken, the form of the second half of FR-COMP-031 point 6.
- 1.0.88: this requirement replaced that half: a function is taken by what it is.
- 1.0.91: the first form has no rule of its own; it goes through this rule.
- 1.0.94: several stops, a condition of the step's own, `==` with any step (AC-14 to AC-19).
- 1.0.95: a table read by index in a step that writes in place (AC-20).
- 1.1.1: the first function of AC-8 is written as an alternative. Up to 1.1.0 it was a clause
  `run a 1 k` whose guard `k <= 2` fell to the step (ADR-0025 "As built (1.1.1)").
- 2026-12-13: the guards of the examples give their result with `=>` (FR-COMP-038); they were
  written with `=`, which no longer builds. AC-8 and AC-9 still said that two stops that count,
  and `==` with a step of 2, are not taken; AC-14 and AC-16 (1.0.94) say they are, and the
  compiler follows those.
- 2026-12-13: restated as behaviour (ADR-0048). Point 8 said "the lines come from the code that
  decides, not from a second reading"; it now says that a line and the build never differ. "Not
  in scope" no longer names the parts of the compiler that read the function.
- 2026-12-13: compared with FR-COMP-010 and FR-COMP-038. Point 6 and AC-20 spoke of views of a
  tensor; a row, a column and a block read are copies, and the language has no view. AC-15 put
  the stop "in the next clause"; a guard block ends in `otherwise`, so that form does not build.
