---
id: TS-COMP-015
title: "`sys os` reads the system; the constructors `Linux`, `MacOS` and `Windows` keep their own value"
level: functional
covers: [FR-COMP-015]
status: automated
automated_in:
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

## Expected results (map to acceptance criteria)
- FR-COMP-015 AC-1 → not proven by an automated test of this TS. The unit test `src/test/ridgun/test cross platform targets.ridgun` (no marker) checks the Mach-O magic number, the CPU type, the file type, the code signature layout and the `sys os` marker for macOS.
- FR-COMP-015 AC-2 → not proven by an automated test of this TS. The same unit test (no marker) checks `MZ`, `PE\0\0`, the machine field, the Optional Header magic `0x020B`, the `syscall` sites that become `ud2`, and the `sys os` marker for Windows. It does not check the import table for `KERNEL32.dll` by name.
- FR-COMP-015 AC-3 → not proven by an automated test of this TS. The same unit test (no marker) builds an `arm64-macos` and an `x86_64-windows` file on disk with the built-in emitters. No test checks the search in `~/.omni/lib/` or `~/.local/lib/ridgun/`.
- FR-COMP-015 AC-4 → not proven by an automated test of this TS. No automated test found.
- FR-COMP-015 AC-5 → not proven by an automated test of this TS. No automated test found. The requirement says that the check was made by hand under Wine.
- beyond the criteria → `sys_os_and_os_constructors_are_different_values.ridgun` proves a rule that the Statement implies (the host is read with `sys os`; a target image sets `sys os` to its own system): a constructor written in the program is not rewritten. On Linux, `sys os` is `Linux` and `Linux == sys os` is `True`. The case runs only the Linux image. The unit test above checks the same rule for Windows and macOS images at the level of one instruction.

## Not covered here (to avoid duplication)
- The emission of Mach-O and PE32+ files, the Windows system layer and the distribution binaries: no TS proves them today. They need the marker on the unit test below, and new tests for AC-3, AC-4 and AC-5.
- See TS-COMP-016 for 64-bit `Int` values on every backend.
- See TS-COMP-023 for the clocks on Linux.

## Tests without a marker that belong here
- `src/test/ridgun/test cross platform targets.ridgun` → FR-COMP-015 AC-1 and AC-2 (headers only, partly), AC-3 (partly: emission on disk without external tools). It is a unit test; with this file the TS has one functional test and one unit test.
