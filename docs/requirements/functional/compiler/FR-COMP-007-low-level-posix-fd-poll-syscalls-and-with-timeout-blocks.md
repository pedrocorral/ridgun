---
id: FR-COMP-007
title: Cross-platform PAL I/O, polling, process & syscall primitives and declarative `with timeout` blocks
type: functional
domain: compiler
status: implemented
priority: must
created: 2026-10-21
updated: 2026-12-13
related: [ADR-0008]
depends_on:
  - FR-COMP-004
  - FR-COMP-006
verified_by: [TS-COMP-005, TS-VM-002]
---
# FR-COMP-007 — Cross-platform PAL I/O, polling, process & syscall primitives, `with timeout`

## Statement
A program has an **OS-agnostic Platform Abstraction Layer (PAL)** and declarative timeout quotas.
The Ridgun compiler (`ridgunc`) MUST provide them in what it builds for x86-64 and for ARM64
(and for the macOS `Mach-O` and Windows `PE64` targets to come):
1. **Layer 1 (Cross-Platform PAL Primitives & Target Platform ADTs for `.ridgunlib` System
   Libraries)**:
   - Pre-declared target platform Sum ADTs:
     - `type SysOs = Linux | MacOS | Windows` (`sys os => SysOs`, open to extension via
       `expand type SysOs = ...`).
     - `type SysArch = X86_64 | Arm64` (`sys arch => SysArch`, open to extension via
       `expand type SysArch = ...`).
   - `sys open mode String String => Int` takes `path` and `mode_str`, one of
     `{"r", "w", "a", "rw", "w+", "a+"}`. It gives a portable handle/descriptor `>= 0`, or a
     negative error code. Each OS target translates the mode.
   - `sys open String Int Int => Int` takes `path`, `flags` and `mode`. The flags are
     normalized by the Ridgun PAL: `0` = read-only, `1` = write-only, `2` = read-write,
     `64` = create, `512` = truncate, `1024` = append, `2048` = non-blocking. It gives a
     descriptor/handle `>= 0`, or `-errno`. Each OS target translates the flags.
   - `sys close Int => Int` (`fd` -> `0` or `-errno` / `CloseHandle` status).
   - `sys read fd Int Int => String` (`fd`, `max_bytes` -> string read from `fd`/handle, or `""`
     on EOF/error).
   - `sys write fd Int String => Int` (`fd`, `data` -> bytes written or `-errno`).
   - `sys poll Int Int Int => Int` takes `fd`, `events` and `timeout_ms`. The events are
     normalized by the Ridgun PAL: `1` = readable/`POLLIN`, `4` = writable/`POLLOUT`,
     `8` = error/`POLLERR`, `16` = hangup/`POLLHUP`. It gives the mask of the ready events
     (`> 0`), `0` on timeout, and `< 0` on error.
     **Deviation of the installed compiler** (checked on 1.1.68): the result holds only the
     events asked for. After the writer closes a pipe, asking for `16` gives 1, not 16; a
     descriptor that is not open gives the events asked, not a negative number. When `timeout_ms < 0` inside an active
     `with timeout` block, it waits for `sys remaining ms`.
   - `sys terminate Int Bool => Int` (`pid`, `force`) ends a process on every platform,
     gracefully or by force: `SIGTERM`/`SIGKILL` on POSIX, `TerminateProcess` on Windows.
     `sys kill Int Int => Int` (`pid`, normalized signal `0`/`2`/`9`/`15`) gives `0` or
     `-errno`.
   - `sys pipe => Int Int` (`=> (Int, Int)`) gives `(read_fd, write_fd)` through `__NR_pipe`, or
     `(-1, -1)` on error.
   - `sys waitpid Int Int => Int Int` takes `pid` and `options` (`0` = blocking wait,
     `1` = `WNOHANG`) and gives `(ret_pid, exit_status)` through `__NR_wait4`. `exit_status` is
     decoded with `WIFEXITED`/`WEXITSTATUS` (`0..255`) or `WIFSIGNALED` (`128 + WTERMSIG`). It
     is `0` when `WNOHANG` returns `0`. On error `ret_pid` is `-1`: a second wait on a child
     already waited for gives `(-1, 0)`.
   - `sys call Int Int Int Int Int Int Int => Int` (`nr`, `a1..a6`) is the low-level syscall of
     the target-OS ABI, the escape hatch for platform-specific drivers; e.g., `fork` = `57` and
     `dup2` = `33` on Linux `x86_64`.
   - **Names (ADR-0008):** a function the program defines with the name of a builtin is the one
     that runs, wherever the name is used: called, passed as a value, or called from another
     module. Builtins with other names keep working. So adding a builtin never changes a
     program that already defines that name.
2. **Layer 2 (Declarative `with timeout <duration> do` Execution Quota)**:
   - Duration literals (`_ms`, `_s`, `_min`, e.g. `500_ms` -> `500`, `5_s` -> `5000`,
     `2_min` -> `120000`).
   - The syntax `with timeout <ms_expr> do <body>` (and the combined
     `with region <bytes>, timeout <ms> do <body>`) is accepted by the check, by the build and
     by the formatter.
   - The deadline is tracked at run time (`sys deadline ms => Int` and
     `sys remaining ms => Int`). So code and blocking PAL primitives inside a `with timeout`
     block see and respect the active deadline, on all target operating systems.

## Rationale
- Raw Linux syscall numbers or Linux-specific `O_*` bitflags alone would break portability
  across `x86_64` vs `ARM64` Linux: `openat` is `257` on `x86_64` vs `56` on `ARM64`, and
  `poll` is `7` vs `ppoll` `73`.
- They would break it across macOS (`Mach-O`, where `O_CREAT` is `0x0200` instead of `0x40`)
  and Windows (`PE64`, which uses `HANDLE`s, `CreateFileW`, and
  `WaitForSingleObject`/`WSAPoll`).
- With normalized PAL semantics in Layer 1 and declarative `with timeout ... do` quotas in
  Layer 2, `.ridgunlib` libraries (`posix.ridgunlib`, `io.ridgunlib`, `unix-tools`) stay 100%
  source-compatible across Linux (`x86_64`/`ARM64`), macOS, and Windows.

## Acceptance criteria
- **AC-1 (Duration Literals)**: `<N>_ms` (`N`), `<N>_s` (`N * 1000`), and `<N>_min`
  (`N * 60000`) are read as integer millisecond literals.
- **AC-2 (Cross-Platform PAL Primitives & Target Platform ADTs)**: Built-in `SysOs`
  (`Linux | MacOS | Windows`) and `SysArch` (`X86_64 | Arm64`), `sys os`, `sys arch`,
  `sys open mode`, `sys open`, `sys close`, `sys read fd`, `sys write fd`, `sys poll`,
  `sys terminate`, `sys kill`, `sys call`, `sys deadline ms`, and `sys remaining ms` are read,
  type-checked and compiled for x86-64 and for ARM64. They are written with spaces
  (FR-COMP-005 point 5).
  **Limit of the installed compiler** (checked on 1.1.68): the ARM64 build stops for a program
  that uses texts, tuples or `echo`, so those that give or take one do not build there yet.
- **AC-3 (`with timeout` Block)**: `with timeout <expr> do <body>` (and
  `with region <bytes>, timeout <ms> do <body>`) sets the active deadline for the lexical scope,
  clamps to any stricter outer deadline, restores the outer deadline upon exit, and integrates
  with `sys remaining ms` and `sys poll`.
  **Deviation of the installed compiler** (checked on 1.1.68): when lines follow the block in
  the same function, the deadline of the block stays: after `with timeout 500_ms do` and a
  sleep of 700 ms, `sys remaining ms` is 0, and outside any block it is -1.
- **AC-4 (Tests & Documentation)**: Automated tests verify `sys os` / `sys arch`, duration
  literals, `sys open mode` / `sys open` / `sys write fd` / `sys read fd` / `sys close`,
  `sys poll` (ready and timeout `0`), `sys terminate` / `sys kill`, `sys call`, and
  `with timeout ... do` (`sys remaining ms`), and `docs/lang/pal-and-system-libraries.md` +
  `tools/harness/` are updated.
- **AC-5 (A user definition shadows a builtin)**: A program that defines `rename path`
  (returning `Bool`) and `remove file`, calls them and passes `remove file` to `map`, gets its
  own results on the LLVM and x86-64 backends
  (`tests/cases/names/user_function_shadows_builtin_of_same_name.ridgun`).

## Traceability
- Implemented by: not named here. Which source file does each part is the design's matter
  (ADR-0048).
- Tested by: `src/test/ridgun/test lib and plugins.ridgun`

## History
- 2026-12-13: the Statement and AC-2 named a stack VM and names written with `_`. The VM left in
  1.0.10, and a built-in is written with spaces (FR-COMP-005 point 5).
- 2026-12-13: restated as behaviour (ADR-0048). The names of the source files of the compiler
  left the Statement, AC-1, AC-2 and Traceability.
