---
id: FR-COMP-040
title: A line whose value nothing uses must do something
status: implemented
priority: should
created: 2026-12-05
updated: 2026-12-13
depends_on: []
related:
  - FR-COMP-035
  - FR-COMP-037
  - ADR-0025
verified_by: [TS-COMP-040]
---
# FR-COMP-040 — A line whose value nothing uses must do something

## Statement
1. **The compiler marks each function; the programmer writes nothing.** A function *acts* when it:
   - prints (`echo`, `out`), or calls a builtin that reads or writes outside the program: files,
     processes, the network, the clock, the environment, agents and messages;
   - writes a mut field (`s.f = e`) or a tensor in place (`a_i = e`);
   - calls a function it was given (a parameter, a captured name), whose body the compiler cannot
     see;
   - is an `idem ::` function: its first call keeps a value for the others (FR-COMP-035);
   - uses a function that acts, called or given as a value.

   Every other function only computes its result. A builtin only computes when the compiler knows
   it as pure; any other builtin counts as acting. So a builtin that the compiler does not know as
   pure misses a case: a line that does nothing passes. It never refuses a line that acts.
2. **A dropped line that does nothing does not build.** A line of a block that is not the last one
   gives a value that nothing uses. When nothing in it acts, the line does nothing at all, and the
   build stops:
   ``the line that calls `report` gives a value that nothing uses, and does nothing else (it
   prints, writes, sends and changes nothing): use the value (`echo`, a name), or delete the
   line``.
   This holds with `-> ()` too: `report 5 -> ()` drops the value on purpose, and still does
   nothing.
3. **`--strict`: a dropped value is said.** A line that is not the last one and calls a function
   declared to give a value other than `()` drops it. With `--strict` (and `stable check`) the
   build asks for `-> ()` after the call. `save 3` writes a file and gives a text; `save 3 -> ()`
   says that the text is not wanted. Only a call that acts is asked for the mark. A call that does
   nothing gets the message of point 2, in strict mode too, since `-> ()` would not mend it.
   **Deviation of the installed compiler** (checked on 1.1.68): the mark is not asked when the
   function has a name of several words (`shout loud 3`) or no parameter (`stamp`).
4. **A line with a syntax error gets one message.** The syntax error stands in place of the line;
   that line is not also reported as a dropped value.
   **Deviation of the installed compiler** (checked on 1.1.68): `3 + * 4` gets both messages.

## Rationale
- `report 3` alone on a line makes a text and throws it away. Without the rule it builds with no
  message. The author meant `echo (report 3)`.
- A call that writes to a database and gives a text that is not needed is a valid line. So the
  rule of point 2 must tell it from `report 3`. The compiler knows which functions act, as it
  knows which types hold a mut field (FR-COMP-037). It marks them itself, and no source changes.
- Point 2 finds what `-> ()` would hide: with point 3 alone, `report 5 -> ()` passes, and the line
  is dead.
- Not chosen: labels written by the programmer (`pure`, `impure`). They are work for every author
  and every library, and a wrong label gives a wrong answer.
- Not chosen: point 3 for every build. A plain build keeps programs that drop a text after a
  write; `stable check` asks for the mark before a library is published.
- `idem ::` is not a case of its own. Whether a call can be repeated is the author's word
  (FR-COMP-035), and the compiler cannot tell a write that may run twice from one that may not.

## Acceptance Criteria
1. **AC-1**: `report 3` and `report 5 -> ()` on lines of `main`, with `report` a function that
   gives a text and calls nothing that acts, stop the build; the messages name `report` and say to
   use the value or delete the line.
2. **AC-2**: `save 3` (a function that writes a file and gives a text), `helper 4` (a function
   that calls `save`), `save 6 -> ()`, a call of a function given as a parameter, a write of a mut
   field and an `idem ::` function on a line of their own build.
3. **AC-3**: with `--strict`, `save 3` and `helper 4` stop the build with a message that asks for
   `-> ()`; `save 6 -> ()` and `echo` lines do not; `report 3` (it does nothing) gets the message
   of AC-1, not the one that asks for `-> ()`.
4. **AC-4**: the compiler, `stable` and every program the gate builds build with the rule (no
   line of theirs does nothing). The case `tensors/real_tensor_contraction`, which ran a loop only
   to measure memory, uses the value of the loop.

## History
- 2026-12-05: the black-box evaluation of 1.1.0 (F4) found that `report 3` alone on a line built
  with no message. The owner ruled the same day that a call that writes and gives a value that is
  not needed is a valid line; points 1 and 2 follow from that.
- 1.1.3: `--strict` asks for `-> ()` only after a call that acts.
- 2026-12-13: restated as behaviour (ADR-0048). Points 1 and 4 named the source file, the list and
  the pass that do the work; they now say only what a writer sees.
