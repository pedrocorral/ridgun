---
id: FR-COMP-040
title: A line whose value nothing uses must do something
status: implemented
priority: should
created: 2026-12-05
updated: 2026-12-05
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
   - prints (`echo`, `out`), or calls a builtin that reads or writes outside the program: files, processes, the network, the clock, the environment, agents and messages;
   - writes a mut field (`s.f = e`) or a tensor in place (`a_i = e`);
   - calls a function it was given (a parameter, a captured name), whose body the compiler cannot see;
   - is an `idem ::` function: its first call keeps a value for the others (FR-COMP-035);
   - uses a function that acts, called or given as a value.
   Every other function only computes its result. A builtin is pure only when it is in the list of pure builtins (`pure builtin names`, `typecheck.ridgun`); any other counts as acting, so a missing name misses a case and never refuses a line that acts.
2. **A dropped line that does nothing does not build.** A line of a block that is not the last one gives a value that nothing uses. When nothing in it acts, the line does nothing at all, and the build stops: `the line that calls 'report' gives a value that nothing uses, and does nothing else ...: use the value ('echo', a name), or delete the line`. This holds with `-> ()` too: `report 5 -> ()` drops the value on purpose, and still does nothing.
3. **`--strict`: a dropped value is said.** A line that is not the last one and calls a function declared to give a value other than `()` drops it. With `--strict` (and `stable check`) the build asks for `-> ()` after the call. `save 3` writes a file and gives a text; `save 3 -> ()` says that the text is not wanted. Only a call that acts is asked for the mark (from 1.1.3): a call that does nothing gets the message of point 2, in strict mode too, since `-> ()` would not mend it.
4. **A line with a syntax error gets one message.** The parser puts a syntax error in place of the line; that line is not also reported as a dropped value.

## Rationale
- `report 3` alone on a line made a text and threw it away, with no message (black-box evaluation of 1.1.0, 2026-12-05, F4). The author meant `echo (report 3)`.
- A call that writes to a database and gives a text that is not needed is a valid line (the owner, 2026-12-05): the rule of point 2 must tell it from `report 3`. The compiler knows which functions act, as it knows which types hold a mut field (FR-COMP-037); it marks them itself, and no source changes.
- Point 2 finds what `-> ()` would hide: with point 3 alone, `report 5 -> ()` passes, and the line is dead.
- Not chosen: labels written by the programmer (`pure`, `impure`). They are work for every author and every library, and a wrong label gives a wrong answer.
- Not chosen: point 3 for every build. A plain build keeps programs that drop a text after a write; `stable check` asks for the mark before a library is published.
- `idem ::` is not a case of its own: whether a call can be repeated is the author's word (FR-COMP-035), and the compiler cannot tell a write that may run twice from one that may not.

## Acceptance Criteria
1. **AC-1**: `report 3` and `report 5 -> ()` on lines of `main`, with `report` a function that gives a text and calls nothing that acts, stop the build; the messages name `report` and say to use the value or delete the line.
2. **AC-2**: `save 3` (a function that writes a file and gives a text), `helper 4` (a function that calls `save`), `save 6 -> ()`, a call of a function given as a parameter, a write of a mut field and an `idem ::` function on a line of their own build.
3. **AC-3**: with `--strict`, `save 3` and `helper 4` stop the build with a message that asks for `-> ()`; `save 6 -> ()` and `echo` lines do not; `report 3` (it does nothing) gets the message of AC-1, not the one that asks for `-> ()`.
4. **AC-4**: the compiler, `stable`, libs and Solstice build with the rule (no line of theirs does nothing). A case that ran a loop only to measure memory (`tensors/real_tensor_contraction`) now uses the value of the loop.
