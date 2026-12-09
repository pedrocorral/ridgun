---
id: TS-COMP-015
title: "`sys os` reads the system; the constructors `Linux`, `MacOS` and `Windows` keep their own value"
level: functional
covers: [FR-COMP-015]
status: automated
automated_in:
  - src/test/ridgun/test cross platform targets.ridgun
  - tests/cases/adts/sys_os_and_os_constructors_are_different_values.ridgun
---
# TS-COMP-015 — `sys os` reads the system; the OS constructors keep their own value

## Preconditions / fixtures
- The compiler `bin/ridgunc` (or the one named by `RIDGUNC`).
- A Linux x86-64 host. The case expects `sys os` to give `Linux`.
- The LLVM tools for the LLVM path. The runner builds each case two times: for LLVM and for the pure x86-64 encoder (`--target x86_64-elf`).
- Run: `sh tests/run-groups.sh adts`. The same group runs for WebAssembly with `FLAGS=--wasm sh tests/run-groups.sh adts`.

## Steps / inputs
| Test file | What it checks |
|---|---|
| `tests/cases/adts/sys_os_and_os_constructors_are_different_values.ridgun` | A program writes `Linux`, `MacOS` and `Windows` as values and also reads `sys os`. Each constructor keeps its own value. Only `sys os` gives the system of the image. |
| `src/test/ridgun/test cross platform targets.ridgun` | Unit suite (run by `bin/stable test`) on the emitters of the compiler, taken as modules. Mach-O: the magic `CF FA ED FE`, the CPU type of x86-64 and of arm64, the file type of a program (2) and of a `.dylib` (6), the layout of the code signature. PE32+: `MZ`, `PE\0\0` at `e_lfanew`, the machine field for x86-64 and arm64, the Optional Header magic `0x020B` for `.exe` and `.dll`; the `syscall` sites of the runtime become `ud2` and two `0F 05` pairs are left. An `arm64-macos` and an `x86_64-windows` file are written to disk and start with their magic. The `sys os` marker is the one of the target, and a constructor of the program is not changed. ARM64 64-bit immediates, instruction sizes and jump table slots. |

## Expected results (map to acceptance criteria)
- FR-COMP-015 AC-1 → partly: `test cross platform targets.ridgun` asserts the Mach-O magic number, the CPU type of both processors, the file type, the layout of the code signature and the `sys os` marker for macOS, on the bytes the emitter gives. No test runs `ridgunc build --target …` from the command line for macOS, and no Mach-O tool or macOS system reads the file.
- FR-COMP-015 AC-2 → partly: the same suite asserts `MZ`, `PE\0\0`, the machine field, the Optional Header magic `0x020B`, that every `syscall` site becomes `ud2` and two `0F 05` pairs stay, and the `sys os` marker for Windows. It does not check the import table for `KERNEL32.dll` by name.
- FR-COMP-015 AC-3 → partly: the same suite writes an `arm64-windows` and an `x86_64-windows` file to disk with the built-in emitters (status 0, the right first bytes; up to 1.1.30 the ARM64 file was `arm64-macos`, which since 1.1.31 stops, FINDINGS A78). No test checks the search in `~/.omni/lib/` or `~/.local/lib/ridgun/`, and no test runs without `/usr/bin/llc`.
- FR-COMP-015 AC-4 → not proven by an automated test of this TS. No automated test found.
- FR-COMP-015 AC-5 → not proven by an automated test of this TS. No automated test found. The requirement says that the check was made by hand under Wine.
- beyond the criteria → `sys_os_and_os_constructors_are_different_values.ridgun` proves a rule that the Statement implies (the host is read with `sys os`; a target image sets `sys os` to its own system): a constructor written in the program is not rewritten. On Linux, `sys os` is `Linux` and `Linux == sys os` is `True`. The case runs only the Linux image. `test cross platform targets.ridgun` checks the same rule for Windows and macOS images at the level of one instruction.

## Not covered here (to avoid duplication)
- Programs for macOS and Windows that run, and the distribution binaries: no test. AC-4 and AC-5 need new tests; AC-1 to AC-3 are proven on bytes only, by the unit suite.
- See TS-COMP-016 for 64-bit `Int` values on every backend.
- See TS-COMP-023 for the clocks on Linux.

## Tests that got the marker on 2026-11-25
- `src/test/ridgun/test cross platform targets.ridgun` → FR-COMP-015 AC-1 and AC-2 (headers only, partly), AC-3 (partly: emission on disk without external tools). It is a unit test; with this file the TS has one functional test and one unit test. It carried `@implements FR-COMP-015` and no `@tests` line; it carries `@tests TS-COMP-015` now.
