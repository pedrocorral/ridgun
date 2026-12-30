---
id: FR-COMP-047
title: The speed and the memory of compiled programs come from general rules, with no shape, name or size at which they stop
type: functional
status: approved
priority: must
created: 2026-12-13
updated: 2026-12-30
depends_on:
  - FR-COMP-011
  - FR-COMP-002
related:
  - ADR-0047
  - ADR-0048
  - FR-COMP-004
tests: [TS-COMP-047]
---
# FR-COMP-047 — Speed and memory come from general rules

FR-COMP-011 states what compiled programs keep today. Several of its guarantees hold only for the
shape that was reported slow: a text grown in a tail call, a list field of a record, `map` and `fold`
by name, functions of at most 8 parameters. This requirement states each guarantee as the rule it is
an instance of. The compiler that follows ADR-0047 SHALL obtain FR-COMP-011 from these rules and from
nothing else (the design: `docs/compiler/design/16-optimizations.md`).

## Statement
1. **Tail calls, everywhere.** A call in tail position runs in constant stack and memory on every
   target and with any number of arguments. A target that cannot do it does not build the program
   and says so. The form of the program that the optimizer works on cannot hold work after such a
   call, so no pass can lose one.
2. **Growth in place, at every position.** A text or a list grown at the last use of its only
   holder (`+`, `::`, prepend, append) grows in place, wherever the expression stands: in a tail
   call, as an argument, inside a constructor, bound to a name. The total cost of `n` such steps is
   linear in the final size.
3. **Parts taken, for every part.** When a value is at its last use and has one holder, reading its
   parts takes them out with no count, whatever the type of the part and whatever built the value (a
   record, a constructor, a tuple, a list). The memory of the value may be used again for a value of
   the same size. A value that has another holder keeps all its parts.
4. **A rebuilt value is the value.** A value built from all the parts of another, in order, by the
   same constructor, is that other value, for every constructor, record, tuple and list. Not a
   record with a `mut` field: a write tells it from the other, so it is a new one (FR-COMP-037).
5. **A value only taken apart is never built.** A tuple, a record or a constructor value that is
   built and only taken apart where the compiler sees both allocates nothing, also across a call
   that was inlined.
6. **A function given a known function calls it directly.** This holds for every function with a
   function parameter, the user's own as well as `map`, `filter` and `fold`, and for a lambda that
   captures values: what it captured is passed beside the other arguments.
   - Each function gets one copy for each different known function that reaches it, at any
     depth. Functions that each hand the next new lambdas holding what they got ask for twice as
     many copies at each level. The copies are made up to the limit of the memory of the machine;
     each is counted before it is made. Past that limit no more copies are made and the build
     goes on: the calls left take the function as a value and call it through it, the only way
     left. The build never stops for this, and never ends by the limit of memory or of time of
     the machine. `ridgunc steps` says which functions were left without their copies (point 9:
     never in silence). Below that limit, every copy is made: no other size bounds them.
7. **Every parameter that the callee does not keep is borrowed.** Not only parameters that every
   clause matches with a pattern. No list of functions is excluded by hand; point 1 and the rule
   that finds who keeps what are enough.
8. **No name.** The compiler tests the name of no function to obtain speed. What a built-in does
   with each parameter (keeps it, only reads it, gives it back changed) is a
   fact of its declaration, and a function written in Ridgun with the same facts gets the same code.
9. **No size at which a guarantee stops.** No guarantee ends silently at a number of parameters, of
   locals or of arguments. A size may change how many registers are used; it does not change whether
   a call is a jump, whether a value is copied, or whether a count is touched.
   - **The build stops only for a fault of the program against the language.** A limit of the
     compiler, of an optimization or of the machine never stops it: what does not fit is left
     out, `ridgunc steps` says so, and the build goes on with the general code (point 6 is one
     case). A fault of the compiler itself (an internal error) is a fault to repair, never a
     rule that stops a program. No requirement refuses a right program because the compiler has
     no code for it: the compiler writes that code, written as well as the rest.
   - A program that does not fit its target (data past what the target can address) is a fault
     of the program: no code can build it. The build stops and says what does not fit.
10. **One way.** Each guarantee is obtained in one place. There is no second copy of a rule for
    tail position, for borrowed parameters or for one back end; a back end that lacks a guarantee is
    not a target (point 1).
11. **The compiler itself.** Each stage of the compiler takes time and memory that grow by at most
    `n log n` with the size of what it reads and of what it must give. What a stage must give is
    fixed by the program and by the points of this requirement, never by how the stage works. The
    copies of point 6 are as many as the different known functions that reach each function along
    the calls of the program, to any depth (point 9): a program that names many functions in a
    short text is compiled into that many. A function of 8 000 statements, and a list literal of
    32 000 elements, compile in time proportional to their size. The compiler building itself
    takes no more time and no more peak memory than the installed one.
    - **A fixed point reads again only what a change reaches.** A computation that repeats until
      nothing changes (the marks of the functions, the modes of the parameters, the opening of
      calls) reads again, after a fact of a function changes, only the functions that read that
      fact, never the whole group at each round. One way does it for every such computation of
      the compiler (point 10). Its cost is written beside it: each function is read again at most
      as many times as a fact it reads can change.
    - **The names of a program are held once.** No file holds a copy of the names of the modules
      it sees: one index of the names of the program is built once, and each file holds only
      which modules it sees and at which tier (its own, imported, exported to it, built-in). A
      name is found by one search of that index, keeping the declarations the file sees and not
      hidden. What a nearer tier hides is by name: a declaration is hidden when a nearer tier
      declares the same name, whatever its template. Of those left the longest reading is taken,
      from whatever tier (ADR-0031 rules 1 and 4): with `f _` of the file's module and
      `f _ to _` imported, `f a to b` is the imported one. Building costs in proportion to the
      program; a search in proportion to the name and its candidates, never to the number of
      modules seen. What is hidden is worked out once for each file, over the names that more
      than one of the modules it sees declares.
    **One exception, the time of an outside tool.** Where the code is made by LLVM, this point
    holds for the stages of the compiler up to what it hands to LLVM, and what it hands is
    proportional to the program. The time LLVM then takes on one function is LLVM's: it grows
    faster than the function (FINDINGS E846), and the compiler does not cut or reshape a
    function to suit it. That is said here so that it is no silent limit.
12. **Measured as growth, in time and in memory.** Each guarantee has a case that runs at two sizes
    and bounds the ratio of the times and the peak memory, on every back end, in the gate. A bound on
    one time alone does not show a cost that grows with the square of the input until the input is
    large.
13. **Memory is kept like time.** The bytes that a value takes (a text, a list, a tuple, a record,
    for each size) and the peak memory of every measured program are not above what the installed
    compiler gives. A program that ends leaves no block.
    - **Opening a function never makes the stack deeper.** A function opened in the one place that
      calls it (16 R23) is opened when that worsens neither the time, nor the code, nor the stack:
      where the room of the function opened would grow the room that each level takes of a
      function that calls itself and goes on after the call, the call stays. What decides it is
      the one measure the compiler has before the code is made: the most words alive at one point
      of each function, the least its room must hold. The room itself is made later, for each
      target, and by LLVM or the wasm tools out of the compiler's sight; so the proof is the case:
      a deep recursion that ran runs in the same stack, on every target. This holds for every
      opening, the small ones too: a bound on what one level grows is no bound on the stack,
      which is that times the depth.
14. **Work on tensors repeated by a function costs one loop, however it is written.** A function
    that calls itself after work on the elements of tensors pays, each round, the work on the
    elements and nothing else: no call, no tuple of results, no tensor opened again, no block
    reserved.
    - The cost of a round does not depend on the way of writing: where the counter stands, how the
      stop is written (a guard, an earlier clause, an alternative), new names or writes in place.
    - No number ends it silently: not a count of tensors in one expression, not a count of
      statements, not a count of element types.
    - **A function is made fast when what it holds is final.** Its rounds are bounded and turned
      only once every call it makes has been opened into it, as far as any call will be; a call
      opened afterwards never finds a round already closed. The work goes from the inside out:
      the function called first, then the one that calls it. No round stays slow for the place
      its function holds in the order of the steps.
    - When a round pays more, the reason is one the program has: its own call is not its last
      act; it calls a function that cannot be opened or is not known; it reads at other places
      the tensor it replaces. `ridgunc steps` says it for every function that calls itself, with
      what to change. A function that gets no line does not exist.
    - FR-COMP-031 and FR-COMP-036 state which functions the installed compiler takes. Their lists
      of forms taken and not taken are the floor; this point is the rule.
15. **Parallel work runs in parallel, at every size.** `||` lines, `||map` and `||filter` put
    their pieces on the processors that are free.
    - Pieces that cost: `n` independent pieces of equal cost on `n` or more free processors take
      about the time of one piece, for every `n` from 2 up. No length of a list is too short.
    - Pieces that cost little: the parallel form takes at most 1.1 times the sequential form
      plus a small fixed cost. The fixed cost is of two kinds and no other. The workers are
      started once in a run. And a parallel call whose work the compiler cannot weigh, or
      weighs as more than an offer is worth, makes its work visible to the other processors
      once; a call the compiler weighs as less pays nothing. Where a piece may wait, or the
      compiler did not follow its function, each piece pays a small fixed cost too, so that
      nothing is hidden behind a piece that waits. `||` never costs more than that.
    - Pieces that wait: on a target that has threads their waits overlap, on any number of
      processors, and a piece may wait for what another piece of the same parallel form does:
      the form ends. On a target of one thread (wasm32) a parallel form is its sequential form:
      nothing overlaps, and a piece that waits for what a later piece does waits as it would in
      the sequential form. That is a limit of the target and of no rule here.
    - The order of the results, and the result, are those of the sequential form (FR-COMP-001).
    - Memory: the peak memory grows with the number of processors in use, not with the number
      of pieces.
16. **Every write to a tensor writes the tensor.** A write of one element, of a row, of a column
    and of every element (`a_i = e`, `w_ij = e`, any number of indexes) changes the tensor
    itself, for every holder and for the caller (FR-COMP-002 point 7). It reserves no block when
    each element written needs only the elements of its own place; when the right side reads
    the tensor at other places, the value is made once, then written (FR-COMP-031 point 16).
    The number of indexes changes neither who sees the write nor what it costs.
17. **The way of writing costs nothing: a pipe is the call, and `||` lines that need each other
    are the sequence** (from 1.1.70.0). The pipe is the standard way of writing a value that goes
    from step to step, and `||` lines the way of writing several values (FR-COMP-003, conditional
    parallelism; FR-COMP-051). A program written so runs as fast as the same steps written any
    other way, and uses the threads it needs and no more.
    - A pipe builds the code of the nested call it stands for. A name that a pipe ends in costs
      what a name bound with `=` costs.
    - `||` lines are put in groups by what each needs. **A group of one line is that line**:
      nothing is offered to another processor, no thread is asked for, and nothing is built to
      carry the line. So lines where each needs the one before cost what the same steps cost
      written one after the other, in time and in memory.
    - A group of two or more lines is parallel work, under point 15. It uses at most as many
      threads as it has lines, and only threads that are free.
    - **A `||` value that not every path needs is computed only on the paths that use it**, and
      once at most. Its code stands at the last place that every one of its uses passes through;
      where its uses are in separate alternatives, its code is in each of them. Several ways
      can meet at one place. If all of them computed the value, or none did, the code knows it
      and asks nothing. If they differ, the general code keeps one mark per value, computed or
      not, and asks it at the use (2026-12-30, the owner).
    - **Code written once for each way is an optimization.** It is a copy for each set of values
      computed, with no mark. It is written only when these rules hold:
      1. The marks cost more than 5 % of the cheapest path that asks them.
      2. All the copies together, with the code that repeats around them, fit in the
         instruction cache of the target, so the processor does not undo the gain. On a target
         whose cache is not known, a prudent size is used.
      3. A function that calls itself, directly or through others, gets the copies even under
         5 %, always under rule 2. So does any code that runs inside such a repetition.

      The compiler counts the copies before it writes any. A cost it cannot know (a call of
      variable work) counts as large, so it asks for no copy. A better estimate comes after
      1.2.0.
    - So a function with its values below as `||` lines and its alternatives at the end costs
      what the same function costs with each value written by hand inside the alternative that
      uses it. After those alternatives there is no place where ways meet, so there is no mark.
    - This comes from the grouping and from where each value is used, which are one rule for
      every `||` form. No test on the shape of the lines gives it (point 8, point 10).

## Rationale
The catalog records how each guarantee was first obtained and what went wrong (ADR-0048 lists the
lessons). An optimization written for one shape leaves the next shape slow, and the next report
adds another clause. Two of them met and one removed the other: memory grew with the square of the
input and the compiler itself passed 7 GB. A general rule has no neighbour shape, and a rule held by
the data cannot be broken by a later pass.

## Acceptance Criteria
1. **AC-1 (tail calls)**: given two functions that call each other in tail position with 40
   arguments, when the program runs 3 000 000 rounds on each target of the table, then it ends
   within the memory bound of `mutual_tail_calls_3m`.
2. **AC-2 (growth at every position)**: given a text grown by `+` and a list grown by `::` as an
   argument of a call that is not last, inside a constructor argument, and bound to a name, when
   the step runs 20 000 and 200 000 times, then the cost per step differs by less than a factor of
   two.
3. **AC-3 (parts and rebuilt values)**: given a record with an `Int`, a tuple and a record field,
   each read once at the last use of the record and the record built again, when it runs 200 000
   steps, then no block is allocated per step after the first; and given a record, a tuple and a
   constructor value rebuilt from all their parts, then the result is the same block.
4. **AC-4 (known function)**: given a function of the user with a function parameter, called with a
   lambda that captures two locals, when it runs 10 000 000 rounds, then it takes no longer than
   the same loop written by hand plus 10%.
5. **AC-5 (borrowed)**: given a function that reads a list parameter through a name and gives its
   length, when it is called 10 000 000 times on a live local, then no count of the list changes.
6. **AC-6 (no name)**: given `ridgunc lint`, when it reads the stages after the checker, then it
   finds no condition on the text of a function's name.
7. **AC-7 (no size)**: given the cases of FR-COMP-011 AC-4 and AC-7 rewritten with 12 parameters and
   40 locals, when they run, then they pass the same bounds.
8. **AC-8 (the compiler)**: given sources of 2 000 and 8 000 statements in one function, and list
   literals of 8 000 and 32 000 elements, when they are compiled, then the time grows by less than a
   factor of five for four times the size; and the self-build's time and peak memory are not above
   the installed compiler's. Where LLVM makes the code, the time read is the compiler's own, up
   to what it hands to LLVM (point 11, the exception); the time of LLVM is written by the case
   and held to what it is today, so that a change of the compiler that makes it worse is seen. Given two programs of which the second asks four times the copies of
   the first (point 6), when they are compiled, then the time and the peak memory grow by less
   than a factor of five.
9. **AC-9 (growth)**: given the gate, when it runs, then each of points 1 to 7 and 14 to 16 has a
   case at two sizes that names this requirement.
10. **AC-10 (memory)**: given the cases that keep a million texts, lists, tuples and records
    (`tests/cases/perf/a_million_*`, `tests/runtime/run-memory-of-texts.sh`), when they run, then
    each stays inside its bound of bytes, and the cases that make and drop values leave nothing.
11. **AC-11 (work on tensors, any way of writing)**: given one step on two tensors written in six
    ways (the counter first, in the middle and last; the stop as a guard, as an earlier clause and
    as an alternative; with new names and with writes in place), when each runs 1 000 and
    100 000 rounds, then the time of a round of every way is within 1.3 times that of the fastest
    way, the peak memory is the same at both sizes, and `ridgunc steps` has a line for each. Given
    an expression that reads 40 tensors of two element types and a step of 300 statements, when
    they are built, then each is one loop, or `ridgunc steps` says why not.
12. **AC-12 (parallel work)**: given a function that computes for 100 ms or more, on a machine
    with at least 4 free processors, then two `||` lines of it take at most 1.5 times one call,
    and `||map` over 2, 4 and 64 elements takes at most 1.5 times one call for 2 and 4, and at
    most 1.5 times (64 divided by the processors, rounded up) calls for 64. Given a function
    that takes under a microsecond, then `||map` over 4 and over 100 000 elements takes at most
    1.1 times `map` plus 1 ms, which is for the run and not for each call. Given a function under
    a microsecond that the compiler knows and cannot weigh (a recursion of a depth it does not
    know), then 200 000 calls of `||map` over 8 elements take at most 1.1 times those of `map`
    plus 100 ns a call, and 2 000 calls over 1 000 elements the same, on 1, 2, 4 and 8
    processors; given a function value held in a record, the same plus 10 ns a place; where
    the compiler can weigh the function, 200 000 calls over 8 elements take at most 1.1 times
    those of `map` with nothing added. Given four pieces of 27 ms after 200 000 such light
    calls, then they take at most 1.5 times one piece. Given a piece that sleeps 20 ms, then
    `||map` over 8 elements held to one processor takes at most 1.5 times one piece; and two,
    three and five `||` lines of which one waits for what a later one sends, held to one
    processor, end. The results are those of `map`. The
    peak memory of the run over
    100 000 elements is at most that of `map` plus a fixed amount for each processor.
13. **AC-13 (every write is seen)**: given a tensor of one, two and three dimensions with a
    second name and given to a function, when the function writes one element, a row, a column
    and every element (with one, two and three indexes), then the second name and the caller
    read the new values, and no block is reserved by a write whose elements need only their
    own place.
14. **AC-14 (the parts of a list)**: given a list of 1 000 000 records with one holder, at its
    last use, when `map`, `filter`, `fold`, `||map` and `||filter` go over it, and a function of
    the user that goes over it by a round of its own, then no count of an item changes that the
    work itself does not ask for, the memory of the list serves the result of `map` and
    `||map`, and with `filter` and `fold` it is given back when the round ends and not when the
    caller does; and given the same list read again after, then each of them takes, for an
    item, the instructions it takes today.
15. **AC-15 (the way of writing)**: given one computation of four steps on a value, written as
    nested calls, as one pipe, as four lines that each end in a name, and as `||` lines under the
    last call where each line needs the one before, in the order of the steps and in the reverse
    order, then the five programs give the same result, and run a million times each takes at
    most 1.05 times the nested form, with the same peak memory; and the forms with `||` lines
    start no thread and offer no work, on 1 and on 8 processors. Given the same with two steps
    that need nothing of each other and cost 100 ms each, then the form with `||` lines takes at
    most 1.5 times one step on a machine with 2 free processors (point 15).
16. **AC-16 (values not every path needs)**: given a function of twelve alternatives and six
    `||` lines below them, where each alternative uses some of the six values and the last uses
    none, and the same function with each value written inside the alternatives that use it,
    then both give the same results, and run a million times each alternative of the first takes
    at most 1.05 times that of the second, with the same peak memory and no thread started.
    Given one of the six values replaced by one that stops the program (a division by zero),
    then the alternatives that do not use it give their result.

## Out of scope
How each rule is obtained (the design), and the form of a word in memory, which this requirement
does not change.

**A loop inside a function of M is an optimization, not a need of the design.** M has the model
of Ridgun: it goes forward only. A repetition is a function that calls itself, and a call of
itself in tail position is a jump (point 1). So a loop written that way costs the same as a loop.
Parting a function into an entry and a round (design 16, R12) is the ordinary way to do once what
does not change between rounds. It does not repair a missing loop. A loop in M would be a join
that jumps to itself (GHC's `joinrec`), and the one gain it could bring is point 5 for a function
that calls itself: a recursive search that gives a pair or a `Maybe` to a caller that only takes
it apart still builds that value, once for each call, not once for each round (design 17, row
L10). That gain is judged like any other optimization, by its measure. Its two ways, a recursive
join or a result of several values, are the design's choice (design 07 and 16, "Not chosen"). A
review does not report the absence of a loop in M as a fault of the design.

## History
- 2026-12-30, points 11 and 13, said as the code is and as it can be built (the executor's reading
  of the tree of 1.1.70.3, relayed by the design session, commit 7bbdeba6). Point 11: the code
  already holds the templates once for the program and no file holds a copy; what was wrong was
  the text of the design, and only the case that measures it is to write. The point said "the
  nearest tier first", which reads as: the nearest tier with a reading hides the farther ones.
  That is not the rule of the language and would change which reading a program gets; the
  point now says the rule of ADR-0031 with an example. The one part not in proportion to the
  program alone is said: what is hidden, once for each file, over the names that more than one
  module it sees declares. Point 13: it said that the size of the room decides. Stage 8 cannot
  know it: the room is made later, for each target, and LLVM and the wasm tools never show it to
  the compiler. The point now names the measure that can be had, the most words alive at one
  point, and makes the case on every target the proof. Not chosen: the room asked of a later
  stage (stage 8 cannot have it); no measure, and no body with places of its own opened into
  such a function (simpler, and it keeps more calls than it must).
- 2026-12-30, point 13, every opening. The design (16 R23, commit acfb33cb) left the openings
  under the size number of 06 unasked, as bounded by that number, with the most a level grew
  printed "so that a program it breaks is seen". A bound on one level is no bound on the stack:
  it is that times the depth, and a recursion that ran at its depth goes out of stack. The title
  of the point said it of every opening; its text now says so. Decided by the requirements
  session from the point. Cost: where a small opening grows the room of a level, the call stays,
  one call more for each level of a function that already pays one call for each level itself;
  and the measure is asked only in a function that calls itself and goes on after the call, as
  for R23. Not chosen: the small openings unasked and their growth printed (a program that ran
  fails, and a printed line does not make it run).
- 2026-12-30, point 14, a function made fast when what it holds is final. The fixed line of
  stage 8 (16 §2) bounded and turned the rounds of a function, and opened calls into it later: a
  round that the second opening made was not bounded and took no turn, and the design wrote it
  as one of its limits. The owner asked: "porque se escribe codigo optimizado si no se sabe que
  va haber dentro?", and said: "Esto SI es un tema de diseño de algoritmo." The rule is the
  owner's; the owner approved it ("he aprobado la D") and the design carries it out (16 §2,
  commit f218b523: its four limits go, and row L6 of 17 with them). Why: code made fast before
  its content is known is either thrown away or kept slow; built on the final content it is
  built once. Not chosen: the limits as written (a function stayed slow for the order of the
  passes, a limit no program has: against "no number ends it silently" and point 9); one more
  round of bounds and turns after the second opening (the first proposal of the requirements
  session: it mends the rounds one opening makes and leaves the same limit for the next one,
  and does the work twice; a patch).
- 2026-12-30, point 13, opening and the stack. 16 R23 opened a function called from one place
  "whatever its size". In a function that calls itself and goes on after the call, each level then
  took the room of the function opened, even on the levels where it does not run: a deep
  recursion that ran ran out of stack. The design already asks it elsewhere (07: "the stack is
  never deeper than it was"). Chosen: the opening is decided by its measure, the stack in it, as
  any opening should be: an optimization never makes a program that runs fail. Not chosen:
  - R23 as it was: it breaks programs that run.
  - Room for a part of a function taken only while that part runs, in the three back ends. It is
    more general (it also spares the stack of code written by hand), but it is not taken for its
    design and its risk: new machinery in three back ends, two instructions at each entry of a
    branch, and LLVM optimises worse a function whose room changes inside it. Against the
    choice taken it would save only the call to the function opened, less than 1 % of its time,
    and no memory. Whoever reopens it must answer the design and the risk, not the 1 %.
  The owner: "Escojo la 1".
- 2026-12-30, point 11, the names held once. The design said two things: each file builds its
  own tries of the templates of every module it sees (04, 3c), and the templates are one value
  beside the scopes, not a copy in each (the next sentence). Read the first way, a module seen by
  200 files is copied 200 times: the time and memory of stage 3 grow as files times names. Not
  chosen: one index for each module and a list of them for each file, which copies nothing but
  makes each search walk every module a file sees, long along chains of `export`. The owner:
  "Ok, acepto tu solución".
- 2026-12-30, point 11, fixed points. The design gave every pass a cost in proportion to the
  program except its fixed points, which had none; the marks of stage 6 were written as "repeat
  until nothing changes" over a whole group of functions that call each other. On a ring of n
  functions where a fact moves one function per round, that reads n functions n times: n².
  The opening of calls already reads again only what a change reaches. Chosen: that way for every
  fixed point, one shared, with its cost written. The owner: "ok, go".
- 2026-12-30, point 9, refusals for want of code. The executor listed, by reading, where the
  compiler refused a right program because it had no code for it, some of them written in
  requirements as rules of the language: `||` lines that write a GenTensor (FR-COMP-020 point 11);
  the diagonal and another order of the axes of a tensor of values; a tensor literal of values; a
  group literal with an element that is not a number written in the source; `arch ::` past 64
  lanes or the listed widths and processors; `net …` on `wasm32` (FR-COMP-026 point 7); `arch ::`
  where LLVM is missing (FR-COMP-043 AC-3). Each has general code. Two more were on the list and
  are no such refusal (corrected the same day, on the design session's reading): the product `@`
  over a tensor of values, since the language gives no `+` nor `*` to a value that is not a
  number, so the program is against the language; and a `Tensor_GPU` of values, which FR-COMP-018
  point 2 refuses and which waits for the tensors of the graphics card (1.3.0), where no
  requirement says yet what a value with its references is in the memory of the card. the owner: "Pues que lo escriba y BIEN escrito";
  of the one with none, data past what `wasm32` can address: "De acuerdo con la solución 2".
- 2026-12-30, point 9, when the build stops. The owner: "el compilador solo se para si encuentra
  una incongruencia del lenguaje". So no limit of the compiler, of an optimization or of the
  machine is a diagnostic that stops a build; it leaves the optimization out and says so. Why: a
  program that keeps the rules of the language is right, and a limit of the compiler is the
  compiler's to bear, never the programmer's; there is always the general code to fall back on.
  Not chosen: a limit that stops with a diagnostic naming it (01 A5 as it was, and C++, Rust and
  Haskell for their own limits), which refuses right programs.
- 2026-12-30, point 6, copies up to the limit, then calls. The design said that a program asking
  for more copies than the machine holds ends by the limit of memory or of time of the machine,
  with no diagnostic of its own (measured: a row of 12 functions, each handing the next two
  lambdas that hold what it got, asked for 1 170 copies; a row of 16 did not end in 60 s). No
  program met so far asks for it. The owner: "intenta duplicar hasta el límite, y a partir de ahí
  no se para y da un error, detiene las copias y sigue compilando sin copias, llamando a funciones
  porque es la única vía". Earlier the same day this point said that the build stops there with a
  diagnostic (commit f4ebf10a). That was the requirements session's proposal, written as the
  owner's by mistake; the owner did not decide it. Each copy is counted before it is made, round
  by round: a function value handed back by a call, or held in a pair or a record, comes into
  view only when that call is opened (a fact of the code from the design session). Not chosen: a
  stop with a diagnostic (above); a bound by the cache of instructions (proposed by the
  requirements session and withdrawn the same day: the copies of one function for different
  functions run at different places, so they do not compete for that cache); a fixed number of
  levels (point 9, as the design says).
- 2026-12-30, point 17, a mark where ways meet. The old rule (no test, nothing kept) wrote the
  code after a place where ways meet once for each set of values the ways computed. Each value
  computed on one way and read again later doubled that code: 3 such values gave 8 copies, 20
  gave a million. The compiler grew with no warning, and its time and the size of the program
  grew with it.

  A mark costs about one cycle where it is asked. On a path that computes nothing, that is up to
  20 % of the path. Where the values cost 100 cycles or more, it is under 2 %.

  The owner decided: "escribir codigo optimizado por trayectoria de ejecucion (aka hardcodear),
  debe utilizarse bajo las siguientes reglas: 1. El coste es mayor del 5% (lentitud sin
  optimización) 2. El tamaño de la función y la cache de la arquitectura donde se ejecutará no
  contrarrestan el efecto. [...] 3. En funciones recursivas donde es probable que se llamen a si
  mismas (directa o indirectamente) muchas veces, es altamente recomendable independientemente
  de la regla 1, y respetando siempre la regla 2". The owner accepted the details: no mark where
  the answer is known, rule 1 against the cheapest path, all copies counted together before any
  is written, and rule 3 for code inside a repetition. The owner: "Coste desconocido, por ahora
  vale, lo pondremos como mejora tras las 1.2.0."

  Not chosen:
  - Copies always: they grow ×2 per value.
  - Marks always: up to 20 % on short paths.
  - Computing the value on every way: a value that stops the program would stop paths that do
    not use it (AC-16).
- 2026-12-30, Out of scope, a loop in M. A review counted the absence of a loop in M as a fault of
  the design, and it was not one. The owner: "documenta bien que es una OPTIMIZACIÓN, no una
  necesidad de diseño". GHC gives three reasons for its recursive join points (Maurer, Downen,
  Ariola, Peyton Jones, "Compiling without Continuations", PLDI 2017, §5):
  - a local recursive function would be allocated as a closure;
  - the result of a loop that its consumer only takes apart is built;
  - `filter` in stream fusion needs an extra constructor everywhere.

  Only the second holds for Ridgun. Ridgun has no local recursive function (a cycle among `||`
  lines is refused, design 05), and it does not fuse by streams of steps.
- 2026-12-29, point 17 (values not every path needs) and AC-16. The owner made `||` conditional
  reactive parallelism for 1.1.70.0 (FR-COMP-003) and, on a function with six values at its head
  of which each alternative uses some: "permitiría cierta optimización al pasar los términos
  iniciales a `||`". The rule of the point (code at the last place the uses pass through, no test
  when the program runs, nothing kept) and the bound of AC-16 are the requirements session's.
  Not chosen: a value kept with a mark "computed or not" and tested at each use, which costs a
  test and memory on every path and is what the point forbids.
- 2026-12-29, point 17 and AC-15. The owner, after the pipe was named the standard way of writing
  and `||` conditional parallelism: "Pipes sencillos para un valor que se va pasando de uno en uno
  y paralelismo condicionado cuando hay varios. El compilador debería transformar esto en un
  muy-eficiente código usando los hilos necesarios para ello." The rules under the point (a pipe
  is the call; a group of one line is that line; the bound of 1.05) are the requirements
  session's (the owner's rule of 2026-12-20). Why a point of its own: point 15 speaks of pieces
  that need nothing of each other; lines that need each other were valid and had no cost said.
  Not chosen: a rule that sees "these lines form a chain" and writes them as a sequence, which is
  a test on a shape (point 8); the grouping already gives groups of one. Goes into 1.1.70.0, with
  FR-COMP-050 and FR-COMP-051, after 1.1.69.0 works.
- 2026-12-24, point 11 and AC-8. Decided by the requirements and design session, not by the owner
  (the owner's rule of 2026-12-20: the inner rules of speed are decided by that session). Point 11
  said "grow with the size of its input by at most `n log n`". Points 6 and 9 ask a direct call
  for every known function at any depth, and a short text can name a number of different
  functions that doubles with each function of a row (the executor's FINDINGS E772: 1 170 copies
  from 2 118 bytes). Both could not hold. Point 11 now measures a stage against what it reads and
  what it must give, and says that the copies are a fact of the program. Not chosen, and why: a
  number of levels after which a function is called as a value (point 9); a function held by a
  lambda always called as a value (points 6 and 14 would end at the size under which a function
  is opened at its call); a choice at each call among the functions that can reach it (a second
  way, point 10). The whole reasoning: `docs/compiler/design/16-optimizations.md`, R7.
- 2026-12-25, point 11 and AC-8, the exception for the time of an outside tool. The owner's
  decision. LLVM takes more than proportional time on one very large function (FINDINGS E846).
  The executor's measure on the build of 1.1.68.180, not run by this session: `llc` takes
  1 489 817 n + 118.9 n² instructions for a function of n sums, within 0.6 % from 2 000 to
  32 000, so its time grows with the square and is twice the proportional one at about 12 500
  statements. (The first text of this line said "about n^(4/3)": that was the reckoning for a
  form that shared the rare way in groups, deleted the same day because it did operations
  again on that way and was one pass more.) The
  requirements session had taken a form that kept point 11 whole: no function given to LLVM
  over a fixed size, the rest cut into functions of its own and called. Not chosen, by the
  owner: it is an artifice built for a tool that is not ours, and it destroys what the tool is
  for, since LLVM optimises inside a function and the pieces would pass their values through
  memory with a call between them. What it costs: a function of thousands of statements made
  by LLVM compiles slower than its size alone asks; nothing changes in the code that runs.

- 2026-12-25, AC-14, the parts of a list. The requirements session. Point 3 says "a list" since
  it was written, and AC-3 asked it only of a record, a tuple and a constructor value; so a
  `map` of a list at its last use made a second list and kept the first until it ended (the
  executor's measure on the build of 1.1.68.184, not run by this session: 111 880 KB where
  103 688 hold the result, for 1 000 000 records; FINDINGS E920). The criterion names the
  functions of the library and a round of the user, since the rule is of a round over a list and
  not of `map`; and it holds the list that is kept to what it costs today, since that is the
  common line of every program. Not chosen: a criterion for `map` alone (the rule would be
  built for the case that was measured); a new block with the items counted when the list is
  kept (one pass more for the common line).

- 2026-12-26, point 15 and AC-12, the fixed cost of a parallel call. The requirements session.
  The point said "plus a small fixed cost (the workers are started once)" and AC-12 gave 1 ms,
  with no word on whether that was for a run or for each call. It is for the run. For each call
  the point now names the one cost that cannot be taken away: a parallel form whose pieces the
  compiler cannot weigh must make its work visible before it begins a piece that may be long,
  or two long pieces run one after the other; that costs once a call, and a call the compiler
  weighs as light pays nothing. The bar of 100 ns a call is under what one offer costs in
  1.1.68.186 (the executor's measures of that day, not run by this session: 80 to 95 ns an
  offer taken back; `||map` over 8 light elements with such a function 4.4 times `map` on one
  processor and 6.3 to 6.9 on 2, 4 and 8, some 245 ns a call; four pieces of 27 ms after light
  calls 51 to 54 ms; FINDINGS E951, E952). The design that meets it is 16 R15 of the same day.
  Not chosen: the 1 ms read as for each call (200 000 calls would be allowed 200 s); no fixed
  cost for a call (not possible for work nobody can weigh: either the short call pays or the
  long pieces wait); a length under which a list runs on one processor (point 15: no length
  is too short). The same day, pieces that wait: the installed runtime let the waits of
  parallel pieces overlap and let one of two lines wait for the other, on purpose and with no
  word of it here, and not on a target of one thread (wasm32), where such a program stopped
  (the executor's reading); the point now says it, for any number of pieces on a target that
  has threads, says what a target of one thread does, and says its price (a
  piece that may wait pays a fixed cost of its own). Not chosen: leaving it unsaid (the new
  design of R15 would have lost it with no requirement broken); promising it for two lines
  only, as built; the same on a target of one thread, by running the later pieces inside the
  wait (no wait on a queue could be ended so, and a sleep that did it would lay the pieces
  one on top of the other on the stack: a program that ends today would not).
