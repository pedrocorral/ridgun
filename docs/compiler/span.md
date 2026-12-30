# src/main/ridgun/lib/common/span.ridgun: function reference

Source: `src/main/ridgun/lib/common/span.ridgun` (module `span`, 1.1.68.24, 08 step 0.4). It imports `common.id` and `common.map`.

## Why
02 "Diagnostics": the place of a diagnostic is the span of the node it is about, and line and column are computed from the span when the diagnostic is printed, by the table of line starts of the file. A place is never found again by searching tokens or text. Today (1.1.68) a place is a text `FILE:LINE:COLUMN` made when the error is found; the stages move to spans at step 0.2b and step 1.

Type declared here: `Span = span_file: File, span_from: Int, span_to: Int`: the bytes from `span_from` to the byte before `span_to`.

| Function | What it does | Cost and notes |
|---|---|---|
| `Span` | 16 | The bytes from `span_from` to the byte before `span_to` of the file `span_file`. |  |
| `nowhere` | 20 | The place of what no text wrote (a row of the registry, an error of the compiler about itself): the start of the file the compiler brings with it. | — |
| `place from` | From the start of one place to the end of another, in the file of the first. | 1.1.68.83: the one home of a place over several nodes, for the reader and its builders (it was in compose.ridgun, which reader.ridgun may not import; and a twin for patterns in reader.ridgun). |
| `source at` | 28 | What a file of text `text` writes at a place of it. |  |
| `lies inside` | 32 | Whether the first span lies inside the second, in one file. |  |
| `keyed place` | 41 | The place of a number `place key` gave: a point, with no end. | 1.1.68.172 |
| `opening` | 94 | The place of the first byte of a node: the opener of a group. | — |
| `one character` | 99 | The number in Unicode of the one character a text is, when its bytes are that character in UTF-8 (FR-COMP-020 point 6 writes `Tensor[Char * 8 * 8] with '.'`; spec: a `String` is a sequence of `Char`). | — |
| `is character number` | 108 | Whether a number is that of a character: Unicode has 1114112 numbers, and gives none to the halves of a pair (D800 to DFFF). | — |
| `lead bits` | 113 | The bits of the number in the first byte: all those of a byte alone, those after its marks in a byte others follow. Each of these has six bits more, and a character has four bytes at most. | — |
| `place key` | The file of a span above every place of a source, then the place: one number, the same for the same place. | 1.1.68.155: moved from driver/report, for the report sorts by it and `struct` meets a function by it (ASSUMPTIONS A40). A file is at most 4 GB. |
| `line starts` | The byte where each line of a text starts, with the number of its line from 1: byte 0 starts line 1, and the byte after each newline (code 10) the next. A map by the byte (`KeyMap Int Int`). | One walk of the bytes (`tensor from str`, then a list), one addition to the map at each newline: n log n for n lines. Done once for a file, when a diagnostic of it is printed. |
| `newline starts` | The walk of `line starts`, with the number of the next line. | Tail call. |
| `line and column` | The line and the column, both from 1, of a byte, given the starts of the lines. The column counts bytes. | One search of the map (`key map at most`): log n. Up to 1.1.68.47 it walked the starts from the first, on the ground that a diagnostic is printed once; a file with k diagnostics then cost k times its lines, and `ridgunc lint` over 60 000 lines with 12 000 findings spent 5.5 s on it (FINDINGS B42). |
| `line from` | The line and column from the start found: a table of `line starts` always holds byte 0, so no start is found only for a byte before the text, counted as line 1 is. | |
| `follow bytes` | The bytes of a text that continue a character of UTF-8 (128 to 191), each with the number of them up to it: made once for a file with its line starts (`driver/report`), empty for a text of one byte for each character. | One walk of the bytes. |
| `following` | The walk of `follow bytes`. | |
| `follows before` | The bytes that continue a character before a byte. | One search of the map. |
| `line and character` | The line of a byte and its column in characters, both from 1: the bytes of the line before it, less those that continue a character (TS-COMP-038, E415). Diagnostics use it: a column after an accented letter is the column a reader counts. Not a slice of the text counted for each diagnostic: that walks the text again for every diagnostic and cuts text outside the edges (01 §9). | Three searches of maps: log n. |
