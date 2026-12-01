---
id: TS-COMP-026
title: The WebAssembly module writer gives the exact bytes, and a program built for wasm32 validates and prints what the Linux build prints
level: functional
covers: [FR-COMP-026]
status: automated
automated_in:
  - src/test/ridgun/test wasm backend.ridgun
  - src/test/ridgun/test wasm.ridgun
---
# TS-COMP-026 — WebAssembly target (`wasm32`)

FR-COMP-026 writes its criteria as AC1 to AC7 under "Acceptance criteria".

## Preconditions / fixtures
- `bin/ridgunc`. The two suites are programs of `src/test/ridgun/`; `bin/stable test` builds and runs them from the repository root.
- `test wasm.ridgun` imports the module `wasm32` of the compiler and needs no tool.
- `test wasm backend.ridgun` imports the compiler as modules and needs wabt 1.0.36 (`wasm-validate`, `wasm2c`) and `cc`: each program runs through `tests/wasm/run-wasm.sh`, which builds the test host `tests/wasm/wasi-host.c`. It writes under `target/test_wasm/`.

## Steps / inputs
| Test file | What it checks |
|---|---|
| `src/test/ridgun/test wasm.ridgun` | `wasm uleb` of 0, 127, 128, 624485 and `wasm sleb` of 0, 42, 63, 64, -1, -64, -65, -123456, 1024 give the known bytes. A module with one function `() -> i64` that returns 42, exported as `answer`, is the 39 expected bytes. A module with two types, an import, a memory, a global, two exports, a data segment and locals `i64, i64, i32` is the expected bytes, section by section (the locals are written as two runs). `wasm limits` with and without a maximum. |
| `src/test/ridgun/test wasm backend.ridgun` | `ints`: a program with `fib 20`, a self tail call of 100 000 rounds, `collatz` with guards, `Bool` patterns and `(0 - 17) % 5` is built for `wasm32`, passes `wasm-validate --enable-tail-call`, runs on the test host and prints `6765000160998`. `values`: a program with a sum type, list patterns, lambdas in `map` / `filter` / `fold`, texts, Reals, tuples, interpolation and `echo` of each kind prints the eight expected lines. |

## Expected results (map to acceptance criteria)
- FR-COMP-026 AC1 → `test wasm.ridgun` (`test leb128`, `test answer module`).
- FR-COMP-026 AC2 → `test wasm.ridgun` (`test full module`).
- FR-COMP-026 AC3 → `test wasm backend.ridgun` (`test wasm runs ints`, `test wasm runs values`). The expected output is written in the suite as the output of the Linux build; the suite does not build the program for Linux to compare. The host is the wasm2c host of `tests/wasm/`, which implements the WASI imports.
- FR-COMP-026 AC4 → not proven by an automated test of this TS. It is a run of the whole case suite: `./bin/ridgunc run tests/run.ridgun --wasm` (or `FLAGS=--wasm sh tests/run-groups.sh <groups>`). The runner does not run there the cases marked `-- needs-threads`, `-- needs-processes` and `-- needs-network` (11 cases carry the last two since 2026-12-01; before, they ran and failed with `builtin N not available on this target`).
- FR-COMP-026 AC5 → `test wasm backend.ridgun` (`test wasm refuses net`): a program whose function `dial` calls `net connect` is refused for `wasm32` (status 1, no module written) and builds for `x86_64-elf`. The test does not read the message; it names the builtin, the function and the target (`compiler.ridgun`, `net on wasm message`). Up to 1.0.100 the program was built and stopped when it ran.
- FR-COMP-026 AC6 → not proven by an automated test of this TS. No test builds `ridgunc.wasm` and compares the modules it writes.
- FR-COMP-026 AC7 → partly: `test wasm backend.ridgun` proves that the `ints` program (Int arithmetic, guards, recursion, a self tail call of 100 000 rounds, Bool patterns, signed division) validates and gives the Linux value. The value is read from what the program prints, not from the result of `ridgun_main`, and no test looks for the export `ridgun_main`.

## Not covered here (to avoid duplication)
- Requirement 7: `test wasm backend.ridgun` (`test wasm stops at processes`) proves it for `sys pipe` (86) and `sys call` (116): the program prints what comes before the call, then the message, and ends with a status that is not 0. The other builtins of point 7 are not tested one by one; they share the stub `rg_no_builtin` of `core/builtins.ll`.
- Requirement 3, a deep recursion that passes the bottom of the shadow stack stops the program, and mutual tail calls in constant stack on wasm32: no test of this TS (see TS-COMP-011 for the cases on mutual tail calls; this TS did not check that they run with `--wasm`).
- `tests/runtime/run-cli.sh` and `tests/runtime/run-build-time.sh` (markers of other TS) check that `--target wasm32` writes a file that starts with `\0asm`.
- see TS-COMP-015 for the Mach-O and PE32+ targets.
