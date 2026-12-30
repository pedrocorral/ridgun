---
id: FR-COMP-026
title: WebAssembly Target (wasm32)
type: functional
domain: compiler
status: approved
priority: should
created: 2026-11-14
updated: 2026-12-30
depends_on: [FR-COMP-004, FR-COMP-015]
related: [ADR-0008, ADR-0011, ADR-0013]
verified_by: [src/test/ridgun/test wasm.ridgun, src/test/ridgun/test wasm backend.ridgun]
---
# FR-COMP-026 — WebAssembly Target (`wasm32`)

Restated on 2026-12-13 as behaviour (ADR-0048): what the module holds and what a program does on
this target. Which source of the compiler does it is the matter of the design.

## Statement
`ridgunc build --target wasm32 <entry.ridgun> -o <out.wasm>` writes a WebAssembly module that runs
the program, with no compiler, linker or wasm tool. `ridgunc` itself writes the module, runtime
included, as for the other native targets (ADR-0011). The build runs commands of the system only
to keep its cache (FR-COMP-004 point 2).

## Terms
- **Module writer:** the part of `ridgunc` that encodes a description of a module into the binary
  format of WebAssembly (magic `\0asm`, version 1). The instructions are those of WebAssembly 1.0,
  plus `return_call` (tail calls, WebAssembly 3.0).
- **Backend:** the part of `ridgunc` that translates the program and the runtime into that
  description.
- **Lowered function:** a function of the program in the intermediate form that the backend
  translates. A **label** is a place inside it that a jump can reach.
- **Host:** the code that runs the module and implements its imports: a WASI engine, or JavaScript
  in a browser. The test host is `tests/wasm/wasi-host.c` (wasm2c and cc;
  `tests/wasm/run-wasm.sh`).
- **Frame:** the slots of one call of a lowered function, 8 bytes each. They are locals of its
  wasm function, kept by the engine that runs the module.

## Requirements
1. **Module writer.**
   - From a description of a module it encodes the sections type (1), import (2), function (3),
     memory (5), global (6), export (7), code (10) and data (11), in that order. It leaves out
     the empty sections. The installed compiler (checked on 1.1.68) also writes a table (4) and
     an element section (9), which this list did not name.
   - Integers use LEB128: unsigned for counts, sizes and indexes; signed for `i32.const` and
     `i64.const`.
   - The locals of a function are grouped into runs of the same type.
2. **Values and addresses.** Ridgun values are `i64`. Memory addresses are `i32` (one linear
   memory).
   - A program whose data known when it is built does not fit the memory `wasm32` can address
     (4 GiB) does not build: the message names what does not fit, its size and the target. The
     build never writes a module the target will not load.
3. **Control flow.**
   - Every lowered function becomes one wasm function. Its control is the structured control of
     wasm (`block`, `loop`, `if`), as the compiler holds it; nothing is rebuilt from jumps.
   - A lowered function takes its arguments by value (`i64` each) and returns the value (`i64`).
     A call through a function value goes by the place of the function in the table of the
     module.
   - A call that is not a tail call uses the stack of the engine. A recursion too deep for it
     stops the program: the engine traps.
   - A tail call, to the same function or to another, is a `return_call`. So tail calls between
     two or more functions run in constant stack.
   How this is built is the design's to say (`docs/compiler/design/07-back.md`), not this
   requirement's. Until 2026-12-22 this point described the back end before: jumps through a
   `loop` and a `br_table`, arguments by address, frames on a stack of 8 MiB in linear memory.
4. **Runtime.**
   - The runtime is wasm functions in the same module, one for each entry that the runtime of
     the native targets has, with the same arguments and result.
   - These functions come from the LLVM IR runtime, which is the same for every target
     (ADR-0013). `llc` compiles them when `ridgunc` is made, and they are inside `ridgunc`. So a
     build of a program needs no LLVM.
   - The result of every call of the runtime is the new accumulator, as on x86-64.
   - The allocator grows the memory with `memory.grow`.
   - The rules of RMM do not change.
5. **System.**
   - The module imports its system operations from WASI preview 1 (module
     `wasi_snapshot_preview1`: streams, clocks, `poll_oneoff`, arguments, environment, preopened
     directories, paths and directories).
   - The runtime reaches the system through one layer (the PAL), and wasm32 is one more
     implementation of that layer (ADR-0008). It resolves paths against the preopened directories
     `/` and `.`.
   - A WASI host and a browser host implement these imports.
6. **Agents.** Agents run on one thread: the step of an agent runs when its message arrives.
7. **Not available.**
   - The `net …` built-ins are not in the wasm32 runtime either: a call stops the program as the
     built-ins below do.
   - WASI preview 1 has no processes, raw system calls, signals, users or file modes. The wasm32
     runtime does not hold the built-ins for them: `sys call`, `sys exec`, `sys execve`,
     `sys pipe`, `sys waitpid`, `sys kill`, `sys terminate`, `sys getpid`, `sys chmod`,
     `sys getuid`, `sys getgid`, `sys username`, `sys lookup uid gid`, `sys user groups`,
     `sys setresuid`, `sys setresgid`, `sys setgroups`, `sys read pass`, `shell exec`. Each of
     them stops the program with `runtime error: builtin N not available on this target` (exit
     status 1), where N is the name of the built-in as a program writes it (`sys exec`), never a
     number.
   - A case of `tests/cases` that needs them carries `-- needs-processes` (or `-- needs-network`
     for sockets), and the runner does not run it on `wasm32`.
   - `sys os` and `sys arch` answer `Wasi` and `Wasm32` (ADR-0032 rule 4). A case whose output
     names the system of the machine carries `-- needs-host-system` and is not run on `wasm32`
     either.
8. **Self-build.** `ridgunc` compiles itself with `--target wasm32`. The `ridgunc.wasm` that
   results, run by a host, compiles a program to the same bytes of module as the Linux `ridgunc`.

## Acceptance criteria
- **AC1.** The module writer encodes a module with one function `() -> i64` that returns 42,
  exported as `answer`, to the exact expected bytes. Unsigned and signed LEB128 encode known
  values to known bytes.
- **AC2.** The module writer encodes imports, a memory, a global, exports and a data segment to
  the exact expected bytes, and runs of locals are grouped.
- **AC3.** A program with arithmetic, guards and recursion, built with `--target wasm32`, runs
  under a WASI host and prints the same output as on Linux.
- **AC4.** The promised behaviours of `tests/run.ridgun` pass on `wasm32`
  (`tests/run.ridgun --wasm`), except network, true parallelism and the built-ins of point 7: the
  cases marked `-- needs-network`, `-- needs-threads`, `-- needs-processes` and
  `-- needs-host-system`, which the runner does not run there.
- **AC5.** A program that uses `net …` is rejected for `wasm32` with the built-in and the target
  named.
- **AC6.** `ridgunc.wasm` builds a program to the same bytes as the Linux `ridgunc` with
  `--target wasm32`.
- **AC7.** The module exports `ridgun_main`, which runs `main` and returns its value. A program
  with Int arithmetic, guards, recursion, a self tail call of 100 000 rounds, Bool patterns and
  signed division, built with `--target wasm32`, validates, and `ridgun_main` returns the value
  the Linux build computes.

## Known limitations
- **Recursion depth.** A call that is not a tail call uses the stack of the engine, so the number
  of nested calls wasm32 reaches is the engine's, and may be fewer than on the native targets.
  Example: `ordered (a:b:rest) = (a <= b) and (ordered (b:rest))` (not a tail call, because of
  `and`). With the back end before, whose frames were on a stack of 8 MiB, it ran on 100 000
  elements and stopped on 200 000, while the native targets reach 1 000 000; the depth with the
  stack of the engine is not measured here. Tail calls (to the same function and to other
  functions) run in constant stack on every target and are not limited. Programs that recurse
  deeply on wasm32 should use tail calls.
- Where the functions of the runtime keep a stack of their own in linear memory, its size is
  fixed when the wasm32 runtime is built (the option `-z stack-size` of its link). No frame of a
  lowered function is on it.

## History
- 2026-12-30, points 2 and 7. Point 7: `net …` no longer stops the build; a call stops the
  program, as every built-in the target lacks (FR-COMP-047 point 9). Point 2: data past what
  `wasm32` can address was written as a module that is not valid, with no word. No code can make it
  fit, so it is a fault of the program against its target and the build says so. The owner, on the
  two: "Pues que lo escriba y BIEN escrito"; "De acuerdo con la solución 2".
- 2026-11-16: the shadow stack stays 8 MiB (decided; the reason is in "Known limitations").
- 2026-12-22: point 3 and "Known limitations" say what the program does, not how the back end
  before did it (FINDINGS E318, ASSUMPTIONS A147; the owner's yes). The frames of lowered
  functions are no longer in linear memory, so the decision of 2026-11-16 has nothing left to
  size.
- 2026-12-01: a case that needs processes or sockets carries `-- needs-processes` or
  `-- needs-network`, and the runner does not run it on `wasm32` (point 7).
- 2026-12-09: `sys os` and `sys arch` answer `Wasi` and `Wasm32`; a case whose output names the
  system of the machine carries `-- needs-host-system` (point 7).
- 2026-12-28: the N of `builtin N not available on this target` is the name of the built-in as a
  program writes it (point 7). Why: a person reads the message and looks for the word in their
  source; a number of the compiler's own table tells them nothing. Not chosen: the number of the
  row of the built-in. It was kept by hand in the runtime beside the table that gives it, and a
  row put into the table moves every number after it: the thirty numbers said were all wrong.
