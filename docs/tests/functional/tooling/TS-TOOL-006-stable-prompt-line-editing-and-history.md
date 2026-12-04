---
id: TS-TOOL-006
title: The stable prompt on a terminal edits the line, walks the history and gives the terminal back
level: functional
covers: [FR-TOOL-006]
status: automated
automated_in:
  - tests/runtime/run-stable-history.sh
---
# TS-TOOL-006 — Line editing and history at the `stable>` prompt

## Preconditions / fixtures
- `bin/stable` (or `STABLE`), `bin/ridgunc` (or `RIDGUNC`), and `script` of util-linux, which
  gives the program a terminal.
- `sh tests/runtime/run-stable-history.sh` from the repository root. It works in a temporary
  folder under `~/.cache/ridgun-tests`.
- Each line read is seen through the message `Unknown command: '<line>'`, which shows the exact
  line. The keys go into the terminal with pauses of 0.3 s between lines.

## Steps / inputs
| Aspect | Input | What it checks |
|---|---|---|
| result | `abd` Left `c` Right `e`; `xyzz` Backspace Home `w` End `!`; `pqrs` Ctrl-H Home Delete Ctrl-D; `mn` Ctrl-A `k` Ctrl-E `o`; `zzz` Up×6 Down×5 `1`; Up×3; `ñé` Backspace `a` Left Left `x`; `exit` | The lines `abcde`, `wxyz!`, `r` (twice), `kmno`, `zzz1`, `xña`; status 0; `stty -g` the same before and after; `ESC [ K` drawn and no `^[[A` shown |
| errors | `a` F5 `b` Ctrl-Right Tab `c`; then `half` Ctrl-C. Another session: Ctrl-D alone | The line `abc`; status 130, `^C` shown, the terminal as before; Ctrl-D: status 0, the terminal as before |
| context | From a pipe: `ab ESC [ A cd`, `exit`; `ab` without a newline. On a terminal with the output to a file: `q1`, `exit` | The line with its escape bytes, nothing drawn; `ab` read; in the file the line `q1` and no `ESC [ K` |
| targets | `stable` built from the sources with `--target x86_64-linux` (LLVM) and `--target x86_64-elf` (pure encoder) | The whole session of `result` on each |
| speed | A line of 1000 characters in one write | Read whole, the session in less than 10 s |
| memory | `c1` to `c520`, then Up×530 and Enter | `c21` read a second time: the history keeps 500 lines, Up stops at the oldest |
| neighbours | `build.ridgun` with a task `ttycheck` that appends `stty -g` to a file; `ttycheck`, then Up Enter | The task runs twice and writes the state of the terminal as it was before `stable` started |

## Expected results (map to acceptance criteria)
- AC1 → result. AC2 → result (`exit`) and errors (Ctrl-C, Ctrl-D). AC3 → errors.
- AC4 → context. AC5 → memory. AC6 → neighbours.

## Not covered here
- Arm64 (system call 29): built by the same code, not run here (no Arm64 machine).
- A line longer than the width of the terminal, and wide characters: known limits of FR-TOOL-006.
- Ctrl-C during a command (the terminal is then in its own mode, the kernel sends `SIGINT`).
- macOS and Windows: the line is read as from a pipe; no test runs there.
- The session of `test lib and plugins.ridgun` section 6f (TS-TOOL-003) still covers the prompt
  fed from a file.
