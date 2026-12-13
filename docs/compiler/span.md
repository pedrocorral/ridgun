# src/main/ridgun/lib/common/span.ridgun: function reference

Source: `src/main/ridgun/lib/common/span.ridgun` (module `span`, 1.1.68.24, 08 step 0.4). It imports `common.id`.

## Why
02 "Diagnostics": the place of a diagnostic is the span of the node it is about, and line and column are computed from the span when the diagnostic is printed, by the table of line starts of the file. A place is never found again by searching tokens or text. Today (1.1.68) a place is a text `FILE:LINE:COLUMN` made when the error is found; the stages move to spans at step 0.2b and step 1.

Type declared here: `Span = span_file: File, span_from: Int, span_to: Int`: the bytes from `span_from` to the byte before `span_to`.

| Function | What it does | Cost and notes |
|---|---|---|
| `line starts` | The byte where each line of a text starts: 0, and the byte after each newline (code 10). | One walk of the bytes (`tensor from str`, then a list). Done once for a file, when a diagnostic of it is printed. |
| `newline starts` | The walk of `line starts`. | Tail call. |
| `line and column` | The line and the column, both from 1, of a byte, given the starts of the lines. The column counts bytes. | Walks the starts up to the line: a diagnostic is printed once, so a walk is enough; a table that is searched many times would be a `KeyMap Int`. |
| `line in` | The walk of `line and column`. | Tail call. |
