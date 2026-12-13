---
id: FR-COMP-047
title: The speed and the memory of compiled programs come from general rules, with no shape, name or size at which they stop
type: functional
status: approved
priority: must
created: 2026-12-13
updated: 2026-12-13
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
   same constructor, is that other value, for every constructor, record, tuple and list.
5. **A value only taken apart is never built.** A tuple, a record or a constructor value that is
   built and only taken apart where the compiler sees both allocates nothing, also across a call
   that was inlined.
6. **A function given a known function calls it directly.** This holds for every function with a
   function parameter, the user's own as well as `map`, `filter` and `fold`, and for a lambda that
   captures values: what it captured is passed beside the other arguments.
7. **Every parameter that the callee does not keep is borrowed.** Not only parameters that every
   clause matches with a pattern. No list of functions is excluded by hand; point 1 and the rule
   that finds who keeps what are enough.
8. **No name.** The compiler tests the name of no function to obtain speed. What a built-in does
   with each parameter (keeps it, only reads it, gives it back changed, reads it in pieces) is a
   fact of its declaration, and a function written in Ridgun with the same facts gets the same code.
9. **No size at which a guarantee stops.** No guarantee ends silently at a number of parameters, of
   locals or of arguments. A size may change how many registers are used; it does not change whether
   a call is a jump, whether a value is copied, or whether a count is touched.
10. **One way.** Each guarantee is obtained in one place. There is no second copy of a rule for
    tail position, for borrowed parameters or for one back end; a back end that lacks a guarantee is
    not a target (point 1).
11. **The compiler itself.** Each stage of the compiler takes time and memory that grow with the size
    of its input by at most `n log n`. A function of 8 000 statements, and a list literal of 32 000
    elements, compile in time proportional to their size. The compiler building itself takes no
    more time and no more peak memory than the installed one.
12. **Measured as growth, in time and in memory.** Each guarantee has a case that runs at two sizes
    and bounds the ratio of the times and the peak memory, on every back end, in the gate. A bound on
    one time alone does not show a cost that grows with the square of the input until the input is
    large.
13. **Memory is kept like time.** The bytes that a value takes (a text, a list, a tuple, a record,
    for each size) and the peak memory of every measured program are not above what the installed
    compiler gives. A program that ends leaves no block.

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
   the installed compiler's.
9. **AC-9 (growth)**: given the gate, when it runs, then each point 1 to 7 has a case at two sizes
   that names this requirement.
10. **AC-10 (memory)**: given the cases that keep a million texts, lists, tuples and records
    (`tests/cases/perf/a_million_*`, `tests/runtime/run-memory-of-texts.sh`), when they run, then
    each stays inside its bound of bytes, and the cases that make and drop values leave nothing.

## Out of scope
How each rule is obtained (the design), and the form of a word in memory, which this requirement
does not change.
