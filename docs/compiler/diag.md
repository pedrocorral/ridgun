# src/main/ridgun/lib/common/diag.ridgun: function reference

Source: `src/main/ridgun/lib/common/diag.ridgun` (module `diag`, 1.1.68.24, 08 step 0.4). It imports `common.ast` (for `RErrKind`), `common.map`, `common.id` and `common.span`. In 1.1.68.24 only the unit tests use it; at step 0.2b every stage gives `Diag` values and the driver prints them (TASK-0169).

## Why
02 "Diagnostics": one type for every stage. An error of the program is a `Diag` at the span of its cause; a state the compiler should never reach is `ice stage span text`, which stops the build and names the stage and the place. No fallback value.

02 writes `Diag = { severity, code, span, text, notes }`. ADR-0035, whose rule 02 keeps, gives every error its kind and what holds it: `type error at FILE:LINE:COLUMN in function 'f': text`. Neither fits in those five fields, so the type has them (FINDINGS E58, law 1: the type says what the output needs):
- the kind is in the severity: `Error RErrKind` (syntax, visibility, type), the same `RErrKind` the errors of 1.1.68 carry, so there is one list of kinds;
- `diag_holder` is what holds the error as the program writes it (`function 'f'`, `type 'T'`), "" when nothing holds it. It is text because it is said only in the text of a diagnostic, one of the three edges where text is used (02 "Identity").

| Type | Parts |
|---|---|
| `source text` | 39 | A file as a diagnostic names it, of its path and its text. |
| `said once` | 54 | What was said, each thing of one place and one text once, where it was first: what rests on no type is found again in each copy of a function. |
| `each once` | 57 | — |
| `spoken order` | 60 | — |
| `too large` | 75 | A program that asks more than its target has. The program as a whole is at fault, so it stands at no place of a source. |
| `tool fault` | 79 | What a tool outside the compiler did, or did not: its name, then what is wrong. |
| `most listed` | 85 | The most items of a list a diagnostic writes for a person. Each list of names or words a diagnostic writes is the first of them, in their order, up to this number, then how many more there are (02, "Diagnostics"): its line can be read, and does not grow with the program. |
| `some listed` | 89 | A list for a person: the text of each item, `sep` between two. |
| `first listed` | 93 | The same for `count` items of which `xs` holds the first, `most listed` of them when there are as many. |
| `more said` | 97 | How many items a list leaves out, when it leaves some. |
| `in quotes` | 103 | A name as a list writes it. |
| `spot words` | 117 | Where it stands; nothing of what stands at no place of a source. |
| `ErrKind` | `ErrSyntax`, `ErrVisibility`, `ErrType`: the kind of an error of the program (ADR-0035). It lived in the old tree of common/ast; it is a fact of a diagnostic, so it is here. |
| `Severity` | `Error ErrKind`, `Breaks` (the source breaks a rule the compiler keeps for its own code, 01 §9; `diag_code` names the rule; 1.1.68.44), `Internal String` (the stage). Each stops the build: no stage gives a warning, so nothing asks a diagnostic whether it does. A kind `Warning` and the functions that asked for it went in 1.1.68.175; the draft that wants warnings (FR-COMP-019) brings its own kind with what it asks of it. |
| `Note` | `Note Span String`: a place and what it adds. |
| `Diag` | `diag_severity`, `diag_code` ("" while the spec gives the error no code, TASK-0133), `diag_span`, `diag_holder`, `diag_text`, `diag_notes`. |
| `SourceText` | `source_path`, `source_starts`: a file as a diagnostic names it, the starts of its lines as `line starts` gives them (a map by the byte, 1.1.68.48). |

| Function | What it does | Cost and notes |
|---|---|---|
| `error at` | An error of the program: kind, span, holder, text. | |
| `held by` | A type error that names no holder takes the holder given; a syntax and a visibility error say only their place (ADR-0035 point 5, E415). | One comparison. |
| `ice` | An internal error of a stage at a span. | |
| `breaks at` | A rule of 01 §9 that the source breaks: the rule, the span, the text (`ridgunc lint`). | |
| `lines` | The diagnostic as the build prints it: one line, then one line `  note at …` for each note. | Given the table of the files by number (`KeyMap Int SourceText`). |
| `note line` | The line of one note. | |
| `severity words` | `syntax error`, `visibility error`, `type error`, `breaks rule`, `internal error of the compiler in <stage>`. | The words of the kinds are the words of `kind word` in `typecheck` (1.1.68); that one goes at step 0.2b, when the errors are `Diag`. |
| `code words` | ` <code>` after the severity when the spec gives the diagnostic a code (`breaks rule S1 at …`), or nothing. | A code is said by every diagnostic that has one, not by a kind. |
| `holder words` | ` in <holder>`, or nothing. | |
| `place said` | `FILE:LINE:COLUMN` of the first byte of a span, the column in characters (`line and character`, TS-COMP-038; `SourceText` holds the bytes of the file that continue a character, `follow bytes`). A span whose file is not in the table is said as an internal error of `diag` in the place of the place: never a guessed file. | One `key map find` of the table (`Nothing`: the internal error above), one walk of the line starts. |
