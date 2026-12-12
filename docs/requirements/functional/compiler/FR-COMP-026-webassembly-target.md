---
id: FR-COMP-026
title: WebAssembly Target (wasm32)
type: functional
domain: compiler
status: approved
priority: should
created: 2026-11-14
updated: 2026-11-16
depends_on: [FR-COMP-004, FR-COMP-015]
related: [ADR-0008, ADR-0011, ADR-0013]
verified_by: [src/test/ridgun/test wasm.ridgun, src/test/ridgun/test wasm backend.ridgun]
---
# FR-COMP-026 — WebAssembly Target (`wasm32`)

## Statement
`ridgunc build --target wasm32 <entry.ridgun> -o <out.wasm>` SHALL write a WebAssembly module that runs the
program, with no external tool. The module is written by `ridgunc` itself, runtime included, as for the other
native targets (ADR-0011).

## Terms
- **Module writer:** `src/main/ridgun/lib/back/gen/wasm32.ridgun`. It encodes a module description into the binary format
  of WebAssembly (magic `\0asm`, version 1). The instructions are those of WebAssembly 1.0, plus `return_call`
  (tail calls, WebAssembly 3.0).
- **Backend:** `src/main/ridgun/lib/back/gen/wasm.ridgun`. It translates the NIR and the runtime into that description.
- **Host:** the code that runs the module and implements its imports: a WASI engine, or JavaScript in a browser.
  The test host is `tests/wasm/wasi-host.c` (wasm2c and cc; `tests/wasm/run-wasm.sh`).
- **Frame:** the slots of one NIR function call, 8 bytes each, on a shadow stack in linear memory.

## Requirements
1. **Module writer.** It SHALL encode, from a module description, the sections type (1), import (2), function (3),
   memory (5), global (6), export (7), code (10) and data (11), in that order, leaving out empty sections.
   Integers SHALL use LEB128 (unsigned for counts, sizes and indexes; signed for `i32.const` and `i64.const`).
   A function's locals SHALL be grouped into runs of the same type.
2. **Values and addresses.** Ridgun values SHALL be `i64`. Memory addresses SHALL be `i32` (one linear memory).
3. **Control flow.** Every NIR function SHALL become one wasm function. Jumps to NIR labels SHALL go through a
   `loop` and a `br_table` over the function's blocks. A NIR function takes the address of its arguments (`i32`)
   and returns the value (`i64`). Its frame comes from a shadow stack of 8 MiB at the start of linear memory
   (before the runtime's data and the rodata), which grows down; a call that would pass the stack's bottom SHALL
   stop the program (the address wraps below 0 and the access traps). A tail call to another
  function (`NTailCallFn`) SHALL be a `return_call`: the arguments move to the base of a frame of the callee's
  size whose top is the caller's top (runtime entry `tail_frame`), so mutual tail recursion runs in constant stack.
4. **Runtime.** The runtime SHALL be wasm functions in the same module, one per runtime slot of the native targets,
   compiled by `llc` from the target-neutral LLVM IR runtime (ADR-0013) and embedded in `ridgunc`, so a build needs no LLVM,
   with the same arguments and result; the result of every runtime call is the new accumulator, as on x86-64. The allocator SHALL grow the memory with
   `memory.grow`. RMM rules SHALL not change.
5. **System.** The module SHALL import its system operations from WASI preview 1 (module
   `wasi_snapshot_preview1`: streams, clocks, `poll_oneoff`, arguments, environment, preopened directories, paths
   and directories). The runtime's PAL for wasm32 (`src/main/runtime/pal/wasm32.ll`) is one more PAL implementation
   (ADR-0008); it resolves paths against the preopened directories `/` and `.`. A WASI host and a browser host
   SHALL implement these imports.
6. **Agents.** Agents SHALL run on one thread: an agent's step runs when its message arrives.
7. **Not available.** `net …` SHALL be rejected by the build for `wasm32`, naming the builtin, the function that
   calls it and the target. WASI preview 1 has no processes, raw system calls, signals, users or file modes: the
   builtins of `src/main/runtime/posix/posix.ll` that the wasm32 runtime does not link (`sys call`, `sys exec`,
   `sys execve`, `sys pipe`, `sys waitpid`, `sys kill`, `sys terminate`, `sys getpid`, `sys chmod`, `sys getuid`,
   `sys getgid`, `sys username`, `sys lookup uid gid`, `sys user groups`, `sys setresuid`, `sys setresgid`,
   `sys setgroups`, `sys read pass`, `shell exec`) SHALL stop the program with
   `runtime error: builtin N not available on this target` (exit status 1). A case of `tests/cases` that needs
   them carries `-- needs-processes` (or `-- needs-network` for sockets), and the runner does not run it on
   `wasm32` (2026-12-01).
   `sys os` and `sys arch` SHALL answer `Wasi` and `Wasm32` (ADR-0032 rule 4); a case whose output names the
   system of the machine carries `-- needs-host-system` and is not run on `wasm32` either (2026-12-09).
8. **Self-build.** `ridgunc` SHALL compile itself with `--target wasm32`. The resulting `ridgunc.wasm`, run by a
   host, SHALL compile a program to the same module bytes as the Linux `ridgunc`.

## Acceptance criteria
- **AC1.** The module writer encodes a module with one function `() -> i64` that returns 42, exported as
  `answer`, to the exact expected bytes. Unsigned and signed LEB128 encode known values to known bytes.
- **AC2.** The module writer encodes imports, a memory, a global, exports and a data segment to the exact
  expected bytes, and runs of locals are grouped.
- **AC3.** A program with arithmetic, guards and recursion, built with `--target wasm32`, runs under a WASI host
  and prints the same output as on Linux.
- **AC4.** The promised behaviours of `tests/run.ridgun` pass on `wasm32` (`tests/run.ridgun --wasm`), except
  network, true parallelism and the builtins of point 7: the cases marked `-- needs-network`, `-- needs-threads`,
  `-- needs-processes` and `-- needs-host-system`, which the runner does not run there.
- **AC5.** A program that uses `net …` is rejected for `wasm32` with the builtin and the target named.
- **AC6.** `ridgunc.wasm` builds a program to the same bytes as the Linux `ridgunc` with `--target wasm32`.
- **AC7.** The module exports `ridgun_main`, which runs `main` and returns its value. A program with Int arithmetic,
  guards, recursion, a self tail call of 100 000 rounds, Bool patterns and signed division, built with
  `--target wasm32`, validates, and `ridgun_main` returns the value the Linux build computes.

## Known limitations
- **Recursion depth.** A call that is not a tail call keeps its frame on the 8 MiB shadow stack, so wasm32
  reaches fewer nested calls than the native targets. Example: `ordered (a:b:rest) = (a <= b) and (ordered (b:rest))`
  (not a tail call, because of `and`) runs on 100 000 elements on every target, but on 200 000 it stops on wasm32
  ("Out-of-bounds access in linear memory") while the native targets reach 1 000 000. Tail calls (self and to
  other functions) run in constant stack on every target and are not limited.
- A larger shadow stack would close the gap but reserve more memory when the module starts, also in the browser.
  The size stays 8 MiB (decision of 2026-11-16). Programs that recurse deeply on wasm32 should use tail calls.
- The size is set by `-z stack-size` in `src/main/runtime/build-wasm32.sh`; `wasm.ridgun` takes the stack top
  from the runtime module's `__stack_pointer`.
