# src/main/ridgun/lib/front/meaning/rowsdump.ridgun: function reference

The printer of stage 3b (01 §7, T1; 1.1.68.66, TASK-0188): the rows of `rows of files` in a short form, complete, the rows of the built-ins included, for `ridgunc dump --stage 3b` (driver/dumps, `rows dump`). The form of a line is in the head of the file; `tests/runtime/run-dump.sh` checks it (TS-COMP-059 AC-10 to AC-14).

| Function | Line | What it does | Notes |
|---|---|---|---|
| `printed rows` | 28 | The rows, one a line, from row 0 to the last, joined once. |  |
| `printed from` | 31 | The lines of the rows from k on, gathered the last first. |  |
| `printed number` | 36 | The line of row k; `none` for a number with no row (a hole the table never has). |  |
| `printed decl` | 41 | One row: its number, kind, template, module, owner, facts, body, what is written and its place. |  |
| `printed kind` | 44 | The kind of a row as a word. |  |
| `printed sym` | 52 | A symbol by the template of its row and its number (`main#284`), so two rows of one template are told apart. |  |
| `printed owner` | 57 | The owner of a constructor or a field: a row, or the name `expand type` names (`of named`). |  |
| `printed facts` | 68 | The facts of `Attrs` that hold, each a word, then each variant with its processor. |  |
| `variant printed` | 63 | A variant: its processor, and the elements a step takes when more than one. | 1.1.68.150 |
| `printed flag` | 71 | The word when the fact holds. |  |
| `printed body` | 75 | — |
| `map result text` | 80 | — |
| `form text` | 85 | The form of a type row as the dump writes it: ` shaped`, or nothing for a plain type. | 1.1.68.102 |
| `printed written` | 89 | What is written: the number of signatures of a function, the parameters of a type and its form (`form text`), the number of types of a part, the spelling of a row of the registry. |  |
| `printed params` | 100 | The parameters a type writes, after ` params`; nothing for none. |   |
| `printed place` | 104 | The file and the bytes of the row. The rows of the built-ins (module #0) have no written place: their span is byte 0 of file 0 (A54), and their module tells them. |  |
| `printed sections` | 107 | The sections, one a line, after the rows. | 1.1.68.67 |
| `printed section` | 112 | One section: its number, file and module, ` lined` when a `module ::` line opened it, its imports and exports in the order written. | 1.1.68.67 |
| `printed brought` | 115 | An import: its words, its alias, the byte of its item. | 1.1.68.67 |
| `printed offered` | 119 | An export: its words and the byte of its item. | 1.1.68.67 |
