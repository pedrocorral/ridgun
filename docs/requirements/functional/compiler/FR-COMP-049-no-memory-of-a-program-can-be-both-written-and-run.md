---
id: FR-COMP-049
title: No memory of a built program can be both written and run
type: functional
status: approved
priority: must
created: 2026-12-21
updated: 2026-12-21
depends_on: []
related:
  - ADR-0013
  - ADR-0015
  - FR-VM-005
tests: [TS-COMP-049]
---
# FR-COMP-049 — No memory of a built program can be both written and run

An executable Ridgun builds for Linux is loaded as one piece of memory that can be read, written
and run (`src/main/ridgun/lib/back/out/elf.ridgun`: one segment, flags 7; the script given to the
system linker in `driver/jobs.ridgun`: `FLAGS(7)`, with `--no-warn-rwx-segments`). So the code of
every program can be written while it runs, and its constants too. A write that goes astray in the
runtime or in code the compiler made wrongly then changes code or a constant and the program goes
on; and a tool that checks executables marks every Ridgun program.

The owner decided it on 2026-12-21 ("soluciona ambos problemas"; the other is FR-VM-005).

Terms. The *code* of a program is its instructions. Its *constants* are what the build wrote and
no run changes (texts, tables, the values the runtime marks as never freed). Its *data* is what a
run writes: the words that change, the heap, the stacks.

## Statement
1. **Three kinds of memory, each with what it needs.** Code can be read and run, never written.
   Constants can be read, never written, never run. Data can be read and written, never run. No
   page of a running program is both writable and runnable, at any moment of its run.
2. **Every way an executable is made.** The writer of the compiler and the script it gives the
   system linker give the same three parts. No option of the linker hides a warning about this.
3. **Stacks and heap.** The executable says that its stack is not run. The memory the runtime asks
   of the system (heap, stacks of threads, the stack for faults) is asked without the right to
   run.
4. **A write to code or to a constant stops the program at that write.** It is a fault of the
   compiler or of the runtime, never something a program may do. It is not caught and passed
   over.
5. **What the runtime assumed becomes true.** The runtime treats a value of the constants as never
   counted and never freed. Any code of the runtime that writes to such a value (a count, a mark)
   is a fault that this requirement brings out; it is repaired where it is, and the constants stay
   read only.
6. **Cost.** The executable grows by at most the padding that sets each part on its own pages
   (two pages). No program runs slower.
7. **Targets.** Every target that loads an executable in parts (Linux on x86-64, Linux on arm64).
   A WebAssembly module already keeps code apart from data; nothing changes there.
8. **One home.** How an executable is cut into parts is said once (the kinds of section the back
   end already has: code, read only, data, zeros) and both ways of point 2 read it.

## Acceptance criteria
- **AC-1 (no part written and run).** Given any program built for Linux by either back end, when
  the parts its file declares are read, then none is both writable and runnable; code is not
  writable; constants are neither writable nor runnable; the stack is declared not runnable.
- **AC-2 (in the gate).** The check of AC-1 runs in the gate on the compiler itself, on `stable`
  and on one program of each group of cases.
- **AC-3 (a write to a constant stops).** Given a test that makes the runtime write a byte into a
  constant text, when it runs, then the program stops at that write with the message of a fault
  and a status that is not 0.
- **AC-4 (a write to code stops).** The same for a byte of the code.
- **AC-5 (memory asked of the system).** Given a running program with threads, when its memory map
  is read, then no line of it is both writable and runnable.
- **AC-6 (same results).** Every group of the gate gives the outputs it gave, on both back ends.
- **AC-7 (size and time).** The file of the compiler grows by at most 8 192 bytes; the group
  `tests/cases/perf` holds its bounds.
- **AC-8 (the linker says nothing).** The build passes with no option that silences a warning of
  the linker about parts written and run.

## Constraints
- The address a program is loaded at, and the way an address of a constant is read, stay as they
  are unless a part must start on its own page.
- No part is made writable "for the start" and closed later: the three parts are right from the
  first instruction.

## Out of scope
- Loading the program at an address chosen at each run.
- Checks of the flow of control and other hardening beyond the rights of the memory.

## Rationale
- A program of Ridgun checks its indexes and has no pointers, so an astray write comes from the
  runtime (22 000 lines written by hand) or from a fault of the compiler. Today such a write is
  silent. With this it stops the program where it happens, which is how the fault is found.
- It costs nothing at run time: the rights of a page are kept by the processor in tables it reads
  at every access already.
- Not chosen: keeping one part and saying so in the documents. Every tool that checks executables
  marks it, and systems set up to refuse memory that is written and run may refuse the program.
