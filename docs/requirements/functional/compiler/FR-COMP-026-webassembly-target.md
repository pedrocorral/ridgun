---
id: FR-COMP-026
title: WebAssembly Target (wasm32)
type: functional
domain: compiler
status: approved
priority: should
created: 2026-11-14
updated: 2026-12-13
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
- **Frame:** the slots of one call of a lowered function, 8 bytes each, on a shadow stack in
  linear memory.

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
3. **Control flow.**
   - Every lowered function becomes one wasm function. Jumps to its labels go through a `loop`
     and a `br_table` over the blocks of the function.
   - A lowered function takes the address of its arguments (`i32`) and returns the value (`i64`).
   - Its frame comes from a shadow stack of 8 MiB at the start of linear memory (before the data
     of the runtime and the constant data). The stack grows down. A call that would pass the
     bottom of the stack stops the program (the address wraps below 0 and the access traps).
   - A tail call to another function is a `return_call`. The arguments move to the base of a
     frame of the size the callee needs, whose top is the top of the caller's frame; the runtime
     does this move. So tail calls between two or more functions run in constant stack.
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
   - The build for `wasm32` rejects `net …`. The message names the built-in, the function that
     calls it and the target.
   - WASI preview 1 has no processes, raw system calls, signals, users or file modes. The wasm32
     runtime does not hold the built-ins for them: `sys call`, `sys exec`, `sys execve`,
     `sys pipe`, `sys waitpid`, `sys kill`, `sys terminate`, `sys getpid`, `sys chmod`,
     `sys getuid`, `sys getgid`, `sys username`, `sys lookup uid gid`, `sys user groups`,
     `sys setresuid`, `sys setresgid`, `sys setgroups`, `sys read pass`, `shell exec`. Each of
     them stops the program with `runtime error: builtin N not available on this target` (exit
     status 1).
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
- **Recursion depth.** A call that is not a tail call keeps its frame on the 8 MiB shadow stack,
  so wasm32 reaches fewer nested calls than the native targets. Example:
  `ordered (a:b:rest) = (a <= b) and (ordered (b:rest))` (not a tail call, because of `and`) runs
  on 100 000 elements on every target. On 200 000 it stops on wasm32 ("Out-of-bounds access in
  linear memory"), while the native targets reach 1 000 000. Tail calls (to the same function and
  to other functions) run in constant stack on every target and are not limited.
- A larger shadow stack would close the gap. It would also reserve more memory when the module
  starts, in the browser too. So the size stays 8 MiB. Programs that recurse deeply on wasm32
  should use tail calls.
- The size is fixed when the wasm32 runtime is built (the option `-z stack-size` of its link).
  The module takes the top of the stack from the global `__stack_pointer` of the runtime.

## History
- 2026-11-16: the shadow stack stays 8 MiB (decided; the reason is in "Known limitations").
- 2026-12-01: a case that needs processes or sockets carries `-- needs-processes` or
  `-- needs-network`, and the runner does not run it on `wasm32` (point 7).
- 2026-12-09: `sys os` and `sys arch` answer `Wasi` and `Wasm32`; a case whose output names the
  system of the machine carries `-- needs-host-system` (point 7).
