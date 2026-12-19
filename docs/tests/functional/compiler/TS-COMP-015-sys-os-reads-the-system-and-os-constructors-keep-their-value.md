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
- FR-COMP-015 AC-1 → not covered: the Mach-O and PE32+ writers and `test cross platform targets.ridgun` were deleted on os2/warp (step 5 of 08); the targets of the new line are x86_64-linux, x86_64-elf and wasm32 (common/target).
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
