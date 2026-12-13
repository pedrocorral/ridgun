---
id: FR-COMP-035
title: An `idem ::` function runs its body once for each different arguments
status: implemented
priority: should
created: 2026-11-21
updated: 2026-12-13
depends_on: []
related:
  - FR-COMP-009
  - FR-COMP-034
verified_by: [TS-COMP-035]
---
# FR-COMP-035 — An `idem ::` function runs its body once for each different arguments

## Statement
1. **The declaration.** `idem ::` declares a function as `fn ::` does, with the same types and
   clauses. The body of an `idem ::` function runs once for each different arguments. Every other
   call with those arguments gives the result that run had.
   ```ridgun
   idem :: binomial Int Int => Int
           binomial n k =
             | k == 0 => 1
             | k == n => 1
             | otherwise => (binomial (n - 1) (k - 1)) + (binomial (n - 1) k)
   ```
2. **Without arguments: one value for the whole program.** The body runs at the first call. A table
   made once, a configuration read once, and the one agent every part of the program sends to, are
   written this way:
   ```ridgun
   idem :: audit => SinkAgent Int [Int]
           audit =  agent sink (log step) [], mailbox 10_000 drop
   ```
   When `main` ends, the messages of each sink agent given by such a function are handled before
   the program ends. The agent declared last is handled first.
3. **Arguments are compared by value**: numbers, texts, lists, tuples and values of a type, as
   `==` compares them. A parameter that is a function, an agent or a channel stops the build.
4. **Threads.** Calls with the same arguments from several threads run the body once. The other
   calls wait for the result.
5. **A call of itself with the arguments it is computing** would never end, so the program stops
   with `an idem function calls itself with the same arguments: it never ends`. A call of itself
   with other arguments is an ordinary call of the function, so each step is kept too.
6. **`agent ::` and `with agent x = y do` are not part of the language.**
   - `agent :: name = sink ...` is written as point 2.
   - A test that wants another agent gives the agent to the function it tests.
   - Each of the two stops the build with a message that names what to write.
7. **Every target.** Native, the pure encoder and WebAssembly give the same results.

## Rationale
- The program had two ways to hold one thing for its whole life: `agent ::`, and a function
  called again and again that rebuilt its table. One word says it for every type of value.
- The word before ` :: ` says what is asked of the function (`fn`, `op`, `arch`, `idem`). `idem`
  is short for idempotent: a call again changes nothing. It has an even number of letters, so the
  clauses stay on an even column.
- The compiler does not check that the body is pure. A body that prints, or reads the time, does
  it once for each arguments. This is what the word asks for, and what makes it useful for the
  agent of point 2.

## Acceptance Criteria
1. **AC-1 (once)**: a function without arguments that prints and gives a list prints once in a
   program that calls it twice. One that gives a sink agent gives the same agent to every caller,
   and its messages are handled when `main` ends.
2. **AC-2 (each arguments)**: a function of a text prints once for `"ana"` called twice and once
   more for `"luis"`. A function of a record, a list and a tuple runs again only when one of them
   differs.
3. **AC-3 (steps kept)**: `binomial 60 30`, written as in point 1, ends and gives
   `118264581564861424`.
4. **AC-4 (threads)**: six calls from parallel workers with two different arguments run the body
   twice.
5. **AC-5 (never ends)**: `loop n = 1 + (loop n)` stops with the message of point 5 and exit
   status 1.
6. **AC-6 (errors)**: a parameter of a function type, `agent ::` and `with agent` each stop the
   build with their message.

## Limits (ridgunc 1.0.54)
**Limits of the installed compiler** (written for 1.0.54, checked on 1.1.68):
- The results are kept until the program ends. There is no bound on their number. A function
  called with many different arguments in a server that runs for days grows without end. It is
  for arguments of a known, small range.
- A tensor as an argument is compared by value. The result is correct. The call is slow when the
  function has been called with many different tensors: the time of a call grows with their
  number.
- A result is not copied when it is given. A caller that writes in place into a tensor it got
  from an `idem ::` function changes the result every later call gets. The compiler does not
  check it.

## Design
- An `idem ::` function is the function as written, and a way to call it that the compiler adds.
  A call first asks for the result of its arguments. It takes the result when there is one.
  When there is none, it runs the body and gives the result to keep.
- The program has one table of results for all its `idem ::` functions. The key is the function
  and its arguments. One lock guards the table.
- Which part of the compiler and of the runtime does each of these is the design's matter
  (ADR-0048).

## History
- 1.0.54: `idem ::` added. `agent ::` and `with agent x = y do` removed (point 6): `idem ::`
  holds one value for the whole program for every type, an agent included.
- 2026-12-13: restated as behaviour (ADR-0048). The Design section no longer names the functions,
  the builtin numbers and the files of the compiler and the runtime. The limits were checked
  again on 1.1.68.
