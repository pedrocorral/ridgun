---
id: FR-TOOL-006
title: On a terminal, the prompt of stable edits the line and the arrows up and down walk the history of the lines entered
type: functional
status: implemented
priority: should
domain: TOOL
depends_on: [FR-COMP-007, FR-COMP-022]
related: [FR-TOOL-003]
tests: [TS-TOOL-006]
---
# FR-TOOL-006 — Line editing and history at the `stable>` prompt

## Statement
When `stable` runs without arguments it shows the prompt `stable>` and reads commands, one per
line. When standard input **and** standard output are terminals of Linux, `stable` SHALL read
each line itself, key by key, and SHALL give these keys their usual meaning in a shell:

| Key | Effect |
|---|---|
| Up | the line entered before the one shown; at the oldest line nothing changes |
| Down | the line entered after the one shown; after the newest, the line that was being written before Up |
| Left, Right | the cursor moves one character |
| Home, End, Ctrl-A, Ctrl-E | the cursor goes to the start or the end of the line |
| Backspace (127 or Ctrl-H) | the character before the cursor is deleted |
| Delete (`ESC [ 3 ~`), Ctrl-D on a line with text | the character under the cursor is deleted |
| Enter | the line is run as a command |
| Ctrl-D on an empty line | the input ends, as at the end of a file: `stable` ends with status 0 |
| Ctrl-C | `^C` is shown and `stable` ends with status 130 |

1. **History.** Every line entered goes to the front of the history, except an empty line and a
   line equal to the newest one. The history keeps the last 500 lines. It lives as long as the
   session; it is not written to a file.
2. **Characters.** The cursor moves by characters of UTF-8, not by bytes. Other control
   characters (Tab, for example) and escape sequences that `stable` does not know (F5,
   Ctrl-Right) are read to their end and ignored: they change nothing and show nothing.
3. **Drawing.** After each key `stable` writes, from the first column, the prompt, the whole line
   and `ESC [ K`, then moves the cursor back over the text right of it. The escape signs of a key
   (`^[[A`) are never shown.
4. **The terminal comes back.** The terminal is put in non-canonical mode without echo and
   without signals (`ICANON`, `ECHO` and `ISIG` off, `VMIN` 1, `VTIME` 0) only while a line is
   read. Its state is put back, byte for byte, before the line is returned: so a command, a
   task of `build.ridgun` and Ctrl-C during a command see the terminal as it was, and so does
   the shell after `exit`, after Ctrl-D and after Ctrl-C at the prompt.
5. **Not a terminal.** When standard input or standard output is not a terminal (a pipe, a
   file), or the system is not Linux, the line is read as before this requirement: byte by byte
   up to the newline, without drawing; a last line without a newline is still read.

## Rationale
Before this requirement the prompt read standard input in the canonical mode of the terminal:
the kernel echoed and edited the line, and an arrow reached `stable` as the three bytes
`ESC [ A`, shown as `^[[A` and kept in the command. A user who runs the same commands again
(`built`, `test`, `run`) expects Up to bring them back, as in a shell.

## Choices, and why not the others
- **The editor is written in Ridgun** (`src/main/ridgun/stable/lineedit.ridgun`), with the
  terminal set through `sys call` (ioctl `TCGETS` 0x5401 and `TCSETS` 0x5402; system call 16 on
  x86-64, 29 on Arm64). Not a new builtin of the compiler: the runtime already has the raw
  system call, and a builtin would have to be added on every back end for one program.
  Not GNU readline or libedit: `stable` is a static program without a C library.
- **Signals off while a line is read, and Ctrl-C read as a byte.** With `ISIG` on, Ctrl-C at the
  prompt would kill `stable` while the terminal is without echo. Ctrl-C ends `stable` (status
  130, as a program killed by `SIGINT`), which is what it did before this requirement.
- **Raw mode only during the read.** A command runs with the terminal as the user had it, so
  Ctrl-C during a long build still stops it and its children with `SIGINT`.
- **A history in memory only.** Writing it to a file was not asked; a file would need a place,
  a size and rules for several sessions at once.
- **The whole line is drawn again after each key.** It is simple and correct for a line shorter
  than the width of the terminal; a line that wraps is drawn on a new row each time (known
  limit). Wide characters (East Asian) count as one column (known limit).

## Acceptance criteria
- AC1: on a terminal, Up, Down, Left, Right, Home, End, Ctrl-A, Ctrl-E, Backspace, Delete and
  Ctrl-D give the lines of the table, also with characters of two bytes.
- AC2: Ctrl-C at the prompt ends with 130; Ctrl-D on an empty line ends with 0; `exit` ends
  with 0. In the three cases `stty -g` gives the same text before and after.
- AC3: unknown sequences and Tab leave the line as it was.
- AC4: from a pipe, `ab ESC [ A cd` is read as that line; with output to a file nothing is drawn.
- AC5: after 520 lines the history gives back the last 500.
- AC6: a task of `build.ridgun` run from the prompt sees the state of the terminal as before.
