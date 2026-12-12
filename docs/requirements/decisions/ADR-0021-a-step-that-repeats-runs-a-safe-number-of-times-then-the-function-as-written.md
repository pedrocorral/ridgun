---
id: ADR-0021
title: A step that repeats runs its loop a safe number of times, then the function goes on as written
status: accepted
date: 2026-11-25
supersedes: []
affects:
  - FR-COMP-036
  - FR-COMP-031
  - docs/etc/fused_elementwise.md
  - src/main/ridgun/lib/front/read/parser.ridgun
  - tests/runtime/run-repeated-steps.sh
---
# ADR-0021 — A step that repeats runs its loop a safe number of times, then the function goes on as written

## Context
A function that does one loop on tensors and calls itself is that loop done n times (FR-COMP-031 point 6, since 1.0.39; in place since 1.0.87). The rule was a pattern of the text: two branches, the first exactly `k <= 0`, the counter last, `k - 1` in the call, the first branch giving back the state in the order of the parameters (or `()`). The compiler replaced the second branch by one loop run `k` times, whose value was the value of the function. So the compiler had to know everything about the function: when it stops, and what it gives then. Each thing it had to know was a limit on how the function may be written. A function outside the pattern ran one loop for each call, and nothing said so (the form in place was outside it until a team measured it, ADR-0020).

Ridgun has no loop statement. Every iteration is such a function. The owner asked for the rule as wide as it can be made (2026-11-25).

## Options considered
1. **More patterns.** One more clause of `fuse repeat case` for each way of writing met (the counter first, `k == 0`, a counter that goes up, a first branch that gives one tensor ...). Lost: the number of ways is the product of the choices (place of the counter, stop, direction, step, first branch, form), each clause has to prove equal meaning again, and the next way of writing is outside again. It is the design that made the fault of 1.0.86.
2. **Make every loop cheap to enter, and take nothing.** If a loop cost nothing to open, a function that calls itself would need no rule: the tail call is already a jump. Lost as the only answer: a loop run n times inside one loop also keeps a piece of the elements in the first cache for all its times, and keeps the values in registers from one time to the next; no cheap opening gives that. It stays worth doing for the steps this rule cannot take (FR-COMP-036, "Not in scope").
3. **Run the loop a safe number of times, then go on with the function as written (taken).** The compiler needs to know one thing only: a number `n >= 1` of times that the step will certainly be done from here. It runs the loop `n` times and then calls the function, as written, with the values each parameter has after `n` times. What the function gives when it stops, and exactly when it stops, are then the function's own business: its branches run as written.

## Decision
Option 3.

- **Why it is right for any function it takes.** Call `S` the step and `f(p)` the function with parameters `p`. In the branch of the step, `f(p) = f(S(p))` by the text of the function. If the step is certainly done `n` times from `p`, then `f(p) = f(S^n(p))`. The compiler computes `S^n(p)` with the loop run `n` times (the state), `m + c * n` for a number that moves by `c`, and the fixed parameters as they are; and it calls `f` on them. Nothing is assumed about the stop but "not in the next `n` times".
- **Why a number that is too small is still right.** With `n` smaller than the times that are left, `f(S^n(p))` enters the step again and takes another number. So a count that is hard to know exactly may be rounded down. With `n = 1` it is the function as written.
- **The number of times.** From a stop that compares a moving number `m` (it moves by `c`) with a fixed `b`, in the branch where the stop is false:
  | Stop | `c` | Times |
  |---|---|---|
  | `m <= b` | `< 0` | `(m - b - 1) / (-c) + 1` |
  | `m < b` | `< 0` | `(m - b) / (-c) + 1` |
  | `m >= b` | `> 0` | `(b - m - 1) / c + 1` |
  | `m > b` | `> 0` | `(b - m) / c + 1` |
  | `m == b` | `-1` or `1` | `(m - b) * (-c)`, taken only while it is `>= 1` |
  Each is at least 1 where the stop is false (for `==`: a branch is added in front of the step, `(m - b) * (-c) >= 1`; when it is false the function never stops as written, and the branch of the step runs as written). With several stops the number is the smallest. A stop that reads only fixed things is false in the step and stays false. The other directions (`m <= b` with `c > 0`) never stop or stop at once: not taken.
- **What a parameter is** is read from the call, not from its place: a result of the loop (state), itself (fixed, or state when the loop writes it), itself plus or minus a constant (moving).
- **A number in the loop** that is made of moving and fixed numbers with `+`, `-` and `*` by a constant moves by a constant: the sum of the amounts of its parts. The loop reads it as a number that moves (`v<c>`). The counter is one of them.
- **The first case stays as it is.** When the stop is exact and gives back the state in the order of the call, the value of the loop is the value of the function, and the call at the end is left out (what 1.0.87 does). It saves taking a tuple apart and making it again.

## As built (1.0.88)
- parser.ridgun, `fuse rep cases` and the functions `fuse rep ...`, after `fuse repeat case` (the first way of writing, kept as it is).
- The call at the end is left out when the stop that counts gives back the state in the order of the parameters and every result of the loop is a tensor of the state (`fuse rep direct`): the tables of the number of times round up, so the number is exact and the stop is true after it. Measured: 143 ns against 182 ns with the call, 128 ns for the first way of writing.
- One stop that counts. With two, the number of times is the smaller of two numbers, which needs a choice between two expressions in the branch; not built, the function runs as written (`x5` of the test).
- The step is the last branch and its condition is `otherwise`.
- Found while it was built, and closed: `(tensor sum a) + k` was one program with the `+ k` after the total (FR-COMP-031 AC-35).

## As built (1.0.89): what 1.0.88 took and must not
A reading of the code of 1.0.88 against the proof found that "a parameter the call gives as it is does not change" and "a stop that reads only fixed things stays false" were decided by names, and names do not say all that changes. Two programs gave other values than the function as written (1.0.88 was installed for one evening, not pushed).

- **A clause before that stops for some values only.** `run a 1 k | k <= 2 = a` followed by the clause of the step: the literal `1` is on a fixed parameter, so the clause was read as a stop that stays false; but its branch reads `k`, and when it is false the function goes on to the next clause. Now a clause before counts as a stop only when it has no branches or its branches end in `otherwise`; any other clause before means the function is not taken.
- **Something that is no parameter.** A stop `(clock ms) > deadline`, or `(tensor sum b) > 10` where `b` holds the tensor the step writes under another name (ADR-0020: a write is seen by every holder). Both mention no name that changes, and both change. Now a stop is read only when it is plain: names, whole numbers and operators. A stop with a call or a read of a tensor means the function is not taken. The same for the bound of the stop that counts.
- **A step that writes in place reads no tensor apart from its elements**: not by index and not inside a number, whatever its name, for the same reason (the name may hold the written tensor). Element by element two names of one tensor read the same place at the same time, as in the function as written. A step with new names writes no tensor that has another holder (a result takes a tensor only when nothing else holds it), so there the limit is on the state only, as before.
- **Only a whole number moves** (`Int` in the header of the function): the number of times is made with whole division.
- **A result of the loop that has the name of a parameter** is the state, not a fixed parameter (the name of the result is looked at first).

Closed in 1.0.94 (it was "only of theory" with one stop, and a fault with two): with a bound at the end of the whole numbers the difference overflows; a number of times below 1 now means the function runs as written.

What it costs in reach: a stop like `i >= list len xs` or `at >= tensor len a` is not taken. A call with no effect that reads only fixed things would be right; the compiler does not know which calls those are. It is the same missing knowledge as for statements before the loop (FR-COMP-036, "Not in scope").

## As built (1.0.90): two more of the same kind
A second reading, against the rule of 1.0.89, found two more places where a name was taken to say what does not change.

- **A plain stop on tensors.** `| b == c = ()` before a step that writes `a` in place, called with the written tensor as `b`: `==` reads every element of two tensors (1.0.89: 100 steps for 3). A stop, and the bound of the stop that counts, now name only parameters that are whole numbers (`Int`), besides literals and operators. A whole number has no other holder.
- **A number of the loop that is a call.** `b = a_i + (sys time ns)`: the loop reads a number once for all its times, the function as written reads it each time. This one is as old as the rule (1.0.39): the first way of writing took it too. A number of the loop is now plain in every form: names, whole numbers and operators. Not taken any more, and right before: a number such as `key_(0)` or `(le32 at key 0)` in a step. To take it again the compiler must know that the call has no effect and reads only what does not change: the same missing knowledge as above.

The rule that came out of the three readings, in one sentence: **what the compiler moves out of the times (a stop it asks once, a number it reads once) must be made only of whole-number parameters, literals and operators.** Everything else is asked each time by the function as written, so the function is not taken.

## As built (1.0.91): one rule
A third reading, by two readers who built and ran programs (one against the rule, one against the two runners), confirmed five faults. Three were in the first way of writing, `fuse repeat case`, which is from 1.0.39 and was kept beside the new rule "as it is":
- it looked at its own clause alone: a clause before it that stops for some values, or with a literal of its own, was not seen (9 steps for 7; 5 for 2);
- a result of the loop with the name of a fixed parameter was taken as that parameter, which does not change;
- a run with two new names and a write in place did not build (the write was counted as a result of the function).
Two were in the new rule:
- one statement alone that reads its state at two places (`a1 = (a_i * a_i) + a_i`) has one leaf for each place, and only the first got the result of the time before;
- a tensor read under the name of a function with no parameters was asked once.

Decision: **one rule**. `fuse repeat case` is not called any more; `fuse rep cases` takes every way of writing, the first one too. Options:
- *Close each of the three in the first way.* Lost: it is the rule of ADR-0021 written a second time, by hand, for one shape; the three faults are three checks the one rule already makes, and the next check would have to be made twice again.
- *One rule (taken).* The first way of writing goes through the same reading of the clauses before, of the names and of the leaves. What it had more, the value of the loop given as the value of the function, the one rule has since 1.0.88 (`fuse rep direct`). Measured after: 133 ns for the first way of writing, 136 ns with the counter first and `k == 0`; the rounds of libs 418 ns in place and 1 180 ns with new names for ten double rounds (on a loaded machine; 335 and 1 129 before).
And in the one rule: a tensor of the state that gets a new tensor is read through one leaf; every tensor the loop reads is a parameter of the function.

The runners (LLVM at three levels, the runtime, WebAssembly) agreed with a function run one call for each time on every program the second reader ran: sizes 0 to 1 000, counts 0 to 1 000, `U8` to `U64` and `Real`, rank 2, writes in place with and without new names, numbers that move by any constant, two names for one tensor.

Found by the readers and not of this rule (the same with and without it), closed in 1.0.92: a loop that reads the tensor of a function with no parameters (`a_i + seed_i`) took its elements for whole numbers of 64 bits; with LLVM the program did not build, on the other back ends it gave wrong elements (docs/compiler/FINDINGS.md A48, A49). In 1.0.92 the functions that only the first rule used are deleted (C9).

## As built (1.0.94): telling, and three more ways to know the number of times
- **Telling.** Each function of the rule gives the clause and a note ("taken", or "not taken: " and the first reason). The clauses are what the compiler builds; the notes are what `ridgunc steps` prints. Options: a second pass that reads the functions again and explains (lost: two readings can disagree, and the fault of this rule has been a reading that said less than the code did); a note from the code that decides (taken). The decision itself is "the reason is empty" (`fuse rep why`), so there is no check without a reason.
- **Several stops that count.** The function stops at the first that becomes true. Each gives a number of times that is exact for itself; the smallest is never more than the times that are left, which is all the proof asks. The value of the loop is given as the value of the function only with one stop that counts: with two, which one ends the function is not known when the loop is built, so the function as written is called and says.
- **The step under its own condition.** `| k > 0 = step` with no `otherwise`: where the step runs the condition is true, so its turned form is a stop that is false there, like any other. The branch keeps its condition; when it is false the function goes on to what follows, as written.
- **`==` with any step.** The number of times is `(m - b) / |c|`, right only when the bound is ahead and `(m - b)` is a multiple of the step: both are asked when the step is entered, and when they do not hold the function runs as written (it does not stop by that branch).

- **The step in any branch.** The branches before the step are its stops; the branches after it are reached only when the condition of the step is false, so they stay as written. A clause with two branches that are steps is not taken.

Read against this section by a reader who did not write it, on the built candidate, before it was installed. The reading said "do not install", for two things, both closed before it was installed:
- **A number of times that wraps.** With a bound that has no limit (the largest or the smallest whole number) the difference to it is 2^63 or more, wraps, and the number of times comes out 0 or below. With one stop this was "only of theory" (the function as written needs 2^63 times); with two stops the wrapped number was the smaller one and won: 1 time done where 3 were. Now every number from the table holds only while it is at least 1; when it is not, the function runs as written. This closes the case of one stop too.
- **Silence.** `ridgunc steps` said nothing for `| k > 0 = step | otherwise = a`: only the last branch was looked at. The step may now be any branch, and a clause with a loop and a call of itself that is no step is told how to write it.

## Holders: a step in place that reads a table by index (design, before the code)
Since 1.0.89 a step that writes in place reads no tensor by index: the tensor read may be the tensor written, under another name, and then each time of the function as written sees the elements the time before wrote at other places, which the loop run n times (a piece of elements all its times, then the next piece) does not. The limit costs every step in place that uses a table (a substitution box, a permutation).

Options:
1. **Know when the program is built** that the two are apart (the memory rules know a value with one holder). Lost for now: a parameter says nothing of who else holds what it was given; it would need the callers, every one of them.
2. **Let the runner find out** and do one time for each call when they are not apart. Lost: the runner cannot go back to the function as written; the values after n times are already promised to the call at the end.
3. **Ask when the step is entered (taken).** A branch in front of the step, as for `==` and for a number of times below 1: "the elements of every tensor read by index are apart from the elements of every tensor written". True: the loop runs n times. False: the function as written.

What "apart" is: two tensors are apart when they do not share their block of elements. A view of a tensor (a row, a part) is another tensor on the same block; so the question is about the block, not about the tensor. Two tensors on one block are taken as not apart even when their parts do not meet: it is the safe side, and one comparison.

How it is asked: a new operation of the runtime, `tensors apart a b` (builtin 166), that gives true when the two values are tensors on two blocks, and true when one of them is no tensor.

As built (1.0.95): the question is not the rule's. A loop that writes in place asks for itself whenever it runs (ADR-0020, "As built (1.0.95)": without it the loop was wrong with one tensor under two names, step or no step): one question for a loop of several statements (builtin 167), one for a statement alone with tables (builtin 166). The rule takes the loop of such a statement as the loop of a step and its question as what must hold; when it does not, the function runs as written, which does the statements one after the other. So the meaning of the fallback is the meaning of the statements, on every back end. A step whose loop also gives new names beside its writes is not taken (the names come out of the two ways of the question; the rule does not read that shape yet).

What it does not open: a number that reads a tensor (`t_(0)`) in a step in place. The number is read once for all the times; apart or not, it must be shown not to change, and apart says exactly that: a later step (it needs the question for every tensor written, and the read itself to have no effect).

## Effects: what may be asked once (design, before the code)
Since 1.0.90 what the compiler asks once (a stop, a bound, a number the loop reads) is made only of whole-number parameters, literals and operators. It keeps out `key_(0)`, `(le32 at key 0)`, `i >= list len xs`: right programs that run as written.

What must be shown for an expression `e` asked once in the place of each time:
1. **It does nothing.** No printing, no message, no file, no write to a tensor.
2. **It reads nothing but its names.** No clock, no random number, no message, no file.
3. **Its names do not change.** They are parameters the call gives as they are, and no tensor among them shares elements with a tensor the step writes.

Options for 1 and 2:
- *Trust the programmer* (a mark on the function, as `idem ::`). Lost: a wrong mark is a wrong program with no message, and the mark would be asked of every helper.
- *A closed reading of the program (taken).* A function is **quiet** when every clause of it is made of: literals, names, operators, tuples and lists, reads of elements (`t_(i)`), `if`-like branches, and calls of quiet things. A built-in operation is quiet only when it is in a short list written in the compiler (lengths, reads, conversions); anything not in the list is not quiet. A function that calls itself or others is read until nothing changes, starting from "not quiet". A call through a value (a function given as a parameter), an agent, a statement that writes (`t_(i) = v`, `a_i = e`, `mut`) are not quiet.
For 3: the names of `e` are checked as before (fixed parameters only); for each name of `e` that is not an `Int` parameter and each tensor the step writes, the question of "Holders" (`tensors apart`) is added in front of the step. A step with new names writes no tensor another name holds, so it adds none.

What is not opened by this: a statement before the loop (it also needs to be moved out of the step: another change of the block).

## What stays a limit, and why
- **The step is one loop.** The thing that repeats inside one loop is one program of the runners. Two loops in a step would need the runners to go from one to the other for each piece of elements: another runner, not this rule.
- **The state is read element by element only.** The loop does each piece of 256 elements all its times before the next piece (that is what keeps them in the first cache). Element i at time t then exists together with element j at another time; a read of the state at another place would read the wrong time.
- **A number moves by a constant of the text.** The amount is written in the program the runner reads (`v<c>`). A fixed parameter as the amount needs a new token and its code in both runners: next step.
- **Nothing before the loop in the step.** It would run once for `n` times. Right only when it has no effect and reads fixed things; the compiler does not know which functions have no effect.

## The other reading of the same question
The loops over rows of `arch ::` operations (FR-COMP-034 point 6, compiler.ridgun `cpu loop can widen`) also read a function that calls itself and decide what stays, what goes up by one, and how many rows are left. It works after the names are resolved, on rows and not on elements, and its end is a number of rows a turn, not a number of times. The reading of the call (state, fixed, moving) is the same question. Not joined here: the two work on different forms of the program. Noted so that a change of one is checked against the other.

## Consequences
- FR-COMP-036 (new); FR-COMP-031 point 6 points at it.
- parser.ridgun: `fuse repeat case` is written again on the three readings (the parameters, the stops, the loop); the clauses of 1.0.87 become its first case.
- `tests/runtime/run-repeated-steps.sh` has one program for each form taken and each form not taken.
- A function taken through the call at the end makes one more jump and, with new names, one more tuple than the first case: measured in AC-13.
