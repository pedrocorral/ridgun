# src/main/ridgun/lib/common/diag.ridgun: function reference

Source: `src/main/ridgun/lib/common/diag.ridgun` (module `diag`, 1.1.68.24, 08 step 0.4). It imports `common.ast` (for `RErrKind`), `common.map`, `common.id` and `common.span`. In 1.1.68.24 only the unit tests use it; at step 0.2b every stage gives `Diag` values and the driver prints them (TASK-0169).

## Why
02 "Diagnostics": one type for every stage. An error of the program is a `Diag` at the span of its cause; a state the compiler should never reach is `ice stage span text`, which stops the build and names the stage and the place. No fallback value.

02 writes `Diag = { severity, code, span, text, notes }`. ADR-0035, whose rule 02 keeps, gives every error its kind and what holds it: `type error at FILE:LINE:COLUMN in function 'f': text`. Neither fits in those five fields, so the type has them (FINDINGS E58, law 1: the type says what the output needs):
- the kind is in the severity: `Error RErrKind` (syntax, visibility, type), the same `RErrKind` the errors of 1.1.68 carry, so there is one list of kinds;
- `diag_holder` is what holds the error as the program writes it (`function 'f'`, `type 'T'`), "" when nothing holds it. It is text because it is said only in the text of a diagnostic, one of the three edges where text is used (02 "Identity").

| Type | Parts |
|---|---|
| `Severity` | `Error RErrKind`, `Warning`, `Internal String` (the stage). |
| `Note` | `Note Span String`: a place and what it adds. |
| `Diag` | `diag_severity`, `diag_code` ("" while the spec gives the error no code, TASK-0133), `diag_span`, `diag_holder`, `diag_text`, `diag_notes`. |
| `SourceText` | `source_path`, `source_starts`: a file as a diagnostic names it. |

| Function | What it does | Cost and notes |
|---|---|---|
| `error at` | An error of the program: kind, span, holder, text. | |
| `warning at` | A warning at a span. | |
| `ice` | An internal error of a stage at a span. | |
| `with note` | The diagnostic with one more note at its end. | Copies the list of notes. |
| `stops build` | True for an error and an internal error; False for a warning. | |
| `diag lines` | The diagnostic as the build prints it: one line, then one line `  note at …` for each note. | Given the table of the files by number (`KeyMap Int SourceText`). |
| `note line` | The line of one note. | |
| `severity words` | `syntax error`, `visibility error`, `type error`, `warning`, `internal error of the compiler in <stage>`. | The words of the kinds are the words of `kind word` in `typecheck` (1.1.68); that one goes at step 0.2b, when the errors are `Diag`. |
| `holder words` | ` in <holder>`, or nothing. | |
| `span place` | `FILE:LINE:COLUMN` of the first byte of a span. A span whose file is not in the table is said as an internal error of `diag` in the place of the place: never a guessed file. | One `key map find` of the table (`Nothing`: the internal error above), one walk of the line starts. |
