# src/main/ridgun/stable/lineedit.ridgun: function reference

The line editor of the `stable>` prompt (FR-TOOL-006), written on 2026-12-04. One row for each group of functions, in source order. It imports `borrowed` (ASSUMPTIONS A120). Types: `LineRead` (`LineOk line | LineEnd | LineBreak`) and `LineEd` (`LineEd left right history place draft prompt`: the text left and right of the cursor, the history newest first, the place in the history, 0 for the line being written, the line being written when Up was first pressed, the prompt).

| Function | What it does | Notes |
|---|---|---|
| `history limit` | 500, the most lines the history keeps. | |
| `ioctl nr`, `ioctl nr on _` | The number of the `ioctl` system call: 29 on Arm64, 16 otherwise. | |
| `terminal state`, `terminal state on _`, `both terminals _ _ _` | On Linux: `TCGETS` (0x5401) on fd 0 and fd 1 through `sys call`; the termios bytes of fd 0 when both are terminals, else `[]`. Not Linux: `[]`. | Two system calls for each line read. |
| `set terminal _` | `TCSETS` (0x5402) on fd 0 with the given bytes. | |
| `raw terminal _`, `raw bytes _ from _`, `raw value _ at _` | The termios with `ISIG`, `ICANON` and `ECHO` off (byte 12 `and` 244), `VTIME` 0 (byte 22) and `VMIN` 1 (byte 23). | |
| `read line after _ history _`, `read line on _ after _ history _` | Writes the prompt and reads a line. Not a terminal: `plain line`. A terminal: raw mode, `edit`, then the saved state back before the result is returned. | Entry point, called by `repl loop for _ history _` of `stable/main.ridgun`. |
| `plain line _`, `plain byte _ after _`, `ended with _` | One byte at a time up to `\n`; at the end of the input a text read so far is still a line, an empty one is `LineEnd`. | The behaviour of `stable` before FR-TOOL-006. One system call for each byte. |
| `edit _`, `edit _ key _`, `edit _ code _ text _` | Reads one byte and acts on it: Enter, Ctrl-C (`^C`, `LineBreak`), Ctrl-D, Backspace/Ctrl-H, Ctrl-A, Ctrl-E, ESC; other control bytes are ignored; any other byte is put at the cursor. | One system call for each byte. |
| `accept _`, `ctrl d _ on _` | Enter: a newline and `LineOk` of the trimmed line. Ctrl-D: `LineEnd` on an empty line, else Delete. | |
| `escape _ after _`, `escape _ final _`, `delete key _ _`, `skip sequence _ _` | `ESC [` or `ESC O` then A, B, C, D, H, F, or `3 ~` (Delete). Other sequences are read up to their final byte (parameters 48..63) and ignored. | |
| `whole _`, `put _ in _`, `drop before _`, `drop under _`, `move left _`, `move right _`, `move to start _`, `move to end _` | Edits of the `LineEd` by UTF-8 characters. | |
| `history older _`, `history newer _`, `history entry _ of _` | Up and Down. Up at place 0 keeps the line being written as the draft; Down to place 0 gives the draft back. | |
| `remember _ in _`, `first lines _ of _` | Puts a line at the front of the history unless it is empty or equal to the newest; keeps `history limit` lines. | Called by `stable/main.ridgun`. |
| `redraw _`, `draw _`, `back over _` | Writes `\r`, the prompt, the line, `ESC [ K`, and `ESC [ n D` to put the cursor back over the text right of it; then `edit`. | The whole line is written for each key. |
| `is continuation _`, `last char start _`, `char start of _ at _`, `first char end _`, `char end of _ at _`, `char count _`, `count chars of _ from _ seen _` | UTF-8: a byte 128..191 continues the character before it. | |

Functions documented: 47
