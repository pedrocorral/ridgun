# src/main/ridgun/lib/front/meaning/rowsdump.ridgun: function reference

The printer of stage 3b (01 §7, T1; 1.1.68.66, TASK-0188): the rows of `rows of files` in a short form, complete, the rows of the built-ins included, for `ridgunc dump --stage 3b` (driver/dumps, `rows dump`). The form of a line is in the head of the file; `tests/runtime/run-dump.sh` checks it (TS-COMP-059 AC-10 to AC-14).

| Function | Line | What it does | Notes |
|---|---|---|---|
| `printed rows` | 27 | The rows, one a line, from row 0 to the last, joined once. |  |
| `printed from` | 30 | The lines of the rows from k on, gathered the last first. |  |
| `printed number` | 35 | The line of row k; `none` for a number with no row (a hole the table never has). |  |
| `printed decl` | 40 | One row: its number, kind, template, module, owner, facts, body, what is written and its place. |  |
| `printed kind` | 43 | The kind of a row as a word. |  |
| `printed sym` | 51 | A symbol by the template of its row and its number (`main#284`), so two rows of one template are told apart. |  |
| `printed owner` | 56 | The owner of a constructor or a field: a row, or the name `expand type` names (`of named`). |  |
| `printed facts` | 67 | The facts of `Attrs` that hold, each a word, then each variant with its processor. |  |
| `variant printed` | 62 | A variant: its processor, and the elements a step takes when more than one. | 1.1.68.150 |
| `printed flag` | 70 | The word when the fact holds. |  |
| `printed body` | 74 | The row of the registry of a built-in function and how it is lowered; nothing for the clauses of a source. |  |
| `form text` | 80 | The form of a type row as the dump writes it: ` shaped`, or nothing for a plain type. | 1.1.68.102 |
| `printed written` | 84 | What is written: the number of signatures of a function, the parameters of a type and its form (`form text`), the number of types of a part, the spelling of a row of the registry. |  |
| `printed params` | 93 | The parameters a type writes, after ` params`; nothing for none. |   |
| `printed place` | 97 | The file and the bytes of the row. The rows of the built-ins (module #0) have no written place: their span is byte 0 of file 0 (A54), and their module tells them. |  |
| `printed sections` | 100 | The sections, one a line, after the rows. | 1.1.68.67 |
| `printed section` | 105 | One section: its number, file and module, ` lined` when a `module ::` line opened it, its imports and exports in the order written. | 1.1.68.67 |
| `printed brought` | 108 | An import: its words, its alias, the byte of its item. | 1.1.68.67 |
| `printed offered` | 112 | An export: its words and the byte of its item. | 1.1.68.67 |
