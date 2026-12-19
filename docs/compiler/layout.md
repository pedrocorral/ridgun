# src/main/ridgun/lib/front/read/layout.ridgun: function reference

Source: `src/main/ridgun/lib/front/read/layout.ridgun` (module `layout`), 08 step 1b (TASK-0179). Stage 1b of 04: the tokens of one file, with three made tokens that say where each nested part starts (`TOpen`), where its next element starts (`TNext`) and where it ends (`TClose`). After this pass no stage looks at a column. The reader in use still reads the columns itself (`lexer.md`, `parser.md`); step 2 (TASK-0172) makes the parser read these tokens.

## Why
15 §1: one off-side rule for every nested part. The items of the file, the clauses of a declaration, the lines of a block and the lists of options are all levels on one stack, and a line is placed by its column against the level in hand: left of it, it ends it; at its column, it is its next element; further right, it goes on with it, or it opens what the line before asked for. FR-COMP-041 and FR-COMP-048 are the rules of the language; the head comment of the file lists them as the pass applies them.

What a mark does to the lines is data: a row of `structural marks` (or of `body words`) for each mark that asks for a body, pipes, starts a list of options, is removed, or stands alone. Every other mark of the table of the lexer waits for its right operand, so a line after it goes on. A new operator is a row of the table of marks; it needs no change here.

The breaks and the comment lines before a line are written after the `TClose`s the line makes, so a close stands at the end of the part it closes (FINDINGS B27).

Three questions the design does not answer were settled by the least work to undo (ASSUMPTIONS A10, A11, A12): the pass reads the source for the indent of a line (a tab moves to the next multiple of 8, and the token keeps no column); the first line further right than an item opens the level of its clauses; `do` at the end of a line asks for a body.

## Measured
`tests/runtime/run-layout.sh` (TS-COMP-056): the unit checks on both x86-64 targets; every source of the compiler and of the suites lays out with no diagnostic, but the cases written not to build; 10 000 and 20 000 lines nested four deep, time and peak memory within the linear bounds of the script.

| Function | File | Line | What it does | Cost and notes |
|---|---|---|---|---|
| `Role` | layout.ridgun | 48 | What a mark of the table, or a word of `body words`, does to the lines: asks for a body on the next line (`=`, `=>`, `do`); asks for a body and starts a line that goes on (`->`); starts an option of the list of `|` (1) or `||` (2); is no part of the language (`|.`, `||.`); stands alone (`,`, `...`, `@`); or waits for its right operand (every other mark). | Data: a new mark is a row of `structural marks`, not a clause. |
| `Level` | layout.ridgun | 55 | A level and its column: the items of the file; the clauses of an item (`LClauses`); the lines of a block of statements (`LBlock`), the one level that takes options after its lines (FR-COMP-041 point 8): a list of options deeper than a clause is inside that clause's line, never a new clause; a list of options, its mark and whether that mark starts its line; a group, whose closer ends it. A group keeps the kind of its opener, so that a closer ends the group of its kind (1.1.68.129). | A group has no column: inside it a line goes on, but a line after one that asks for a body opens a block, and a `|` line opens options (FR-COMP-048 point 6). |
| `Line` | layout.ridgun | 59 | A line of code: the breaks and comment lines before it, its column, its first token, the tokens after it on the line. |  |
| `Lines` | layout.ridgun | 62 | The lines of code of a file, and the breaks and comments after the last one. |  |
| `LineEnd` | layout.ridgun | 65 | How the line of code before the line in hand ends: nothing yet, a mark that asks for a body, an operator, or neither; each with its column. |  |
| `Levels` | layout.ridgun | 70 | The state: the levels (innermost first), the tokens written and the diagnostics (last first), how the line before ends, the column of the line in hand, the role of each row of the table of marks, the source. | The source is given to the lexer's questions for the indent of a line (tabs, `column of indent`) and the spelling of a word of `body words` (`bytes of`; ASSUMPTIONS A10, A12): the lexer is the home of the bytes (01 §9). |
| `lay out` | layout.ridgun | 75 | The tokens of a file with their made tokens: `lines of`, `lay lines` from `no levels`, `close all`. | The combiner of 15 §5. One pass over the lines, one over the tokens of each. |
| `line laid` | layout.ridgun | 82 | One line: `set column`, `place line`, `lay token` of its first token and `lay tokens` of the rest, `how it ends`, `set end`. |  |
| `lay lines` | layout.ridgun | 90 | Each line in its order (`line laid`). |  |
| `lay tokens` | layout.ridgun | 94 | Each token of a line in its order (`lay token`). |  |
| `lines of` | layout.ridgun | 102 | The lines of code of the tokens, each with its column. |  |
| `lines from` | layout.ridgun | 107 | The lines from a token on: a break starts a new line, a comment is held with the breaks, any other token starts a line of code with the rest of its line (`line rest`). | A line that holds only a comment places nothing. |
| `line rest` | layout.ridgun | 117 | The tokens up to the end of a line, and the tokens from its break on. |  |
| `no levels` | layout.ridgun | 124 | The state before the first line. |  |
| `mark roles` | layout.ridgun | 129 | The role of each row of the table of marks given (`role of spelling`). | Once per file: a map from row to role. |
| `structural marks` | layout.ridgun | 133 | The marks that do something to the lines, with their roles. | Data. |
| `body words` | layout.ridgun | 138 | The words that ask for a body at the end of a line: `do`. | Data (ASSUMPTIONS A12). |
| `role of spelling` | layout.ridgun | 141 | The role of a spelling in a list of rows, `Waits` for none. |  |
| `place line` | layout.ridgun | 149 | The place of a line: the first line (`first line`), a line after one that asks for a body (`asked`), any other by its column (`by column`). |  |
| `first line` | layout.ridgun | 157 | The first line opens the level of the items at column 0; at any other column, a diagnostic. | FR-COMP-048 point 1. |
| `asked` | layout.ridgun | 167 | The line after one that asks for a body opens a block at its own column when it stands further right than that line; else a diagnostic, and it is placed by its column. | FR-COMP-041 point 7; the same inside a group (FR-COMP-048 point 6): the body of `(x =>` on the lines after it is a block, which the closer of the group ends. |
| `by column` | layout.ridgun | 174 | A line placed by its column: the levels it ends (`close left`), its breaks, then its place against the level in hand (`meet`). |  |
| `close left` | layout.ridgun | 181 | A `TClose` for each level the line ends (`ends at`), at the first break before it. | FINDINGS B27: the breaks go after the closes. |
| `ends at` | layout.ridgun | 189 | True when the line ends a level: left of an item or a block; for a list whose mark starts its line, left of it, or at its column without its mark; for a list that starts inside a line, not further right than that line. A group only by its closer. |  |
| `meet` | layout.ridgun | 199 | The place of a line against the level in hand: in a group, only a list of options; at a list, `meet options`; at an item or a block, `at or right of`. In a group, before a line after a plain line of the group that does not go on (rule 3), a `TCut`, which the grammar says (FR-COMP-041 point 10); a line that closes a block of the group is placed as before (`group on top`, 1.1.68.129). |  |
| `group on top` | layout.ridgun | 235 | The group was the level in hand before the line: the line closed no level opened inside it. A line that closes a block of the group ends where the group can end, and its closer comes there (the old reader reads `xs map (x =>` and a block ended by `)` on its own line; `(n` and `)` on the next line it refuses). | 1.1.68.129 |
| `meet options` | layout.ridgun | 212 | At the column of a list, its next option; further right and starting with the mark of a list opened inside a line, its next option too; else `right of`. |  |
| `at or right of` | layout.ridgun | 218 | At the column of the level in hand, its next element (and a list of options if it starts one); further right, `right of`. |  |
| `right of` | layout.ridgun | 224 | A line further right than the level in hand: after levels it closed, a diagnostic that names the columns it could stand at; a line that goes on (`goes on`); a list of options; under an item, the level of its clauses; else a diagnostic. | FR-COMP-048 points 4 and 5. The level of the clauses: ASSUMPTIONS A11.; 1.1.68.148 |
| `options after line` | layout.ridgun | 262 | A `\|` line further right than a line of a block that ended plain starts a list inside that block, its next element (FR-COMP-041 point 8); anywhere else the list starts inside the line. | 1.1.68.148; 1.1.68.150: only a mark whose options may follow statements (`follows statements`), and the list is one whose mark starts its lines |
| `follows statements` | 270 | Whether the options of a mark may follow the statements of a block: `\|` (guards, FR-COMP-041 point 8), not `\|\|` (its lines bind for the line above), as the table of marks says. | 1.1.68.150 |
| `top is block` | layout.ridgun | 274 | Whether the level in hand is the lines of a block. | 1.1.68.148 |
| `ended plain` | layout.ridgun | 241 | The line before ends with neither an operator nor a mark that asks for a body; a line that asked for a body and has none was said where it was asked (`asked`). | 1.1.68.129 |
| `goes on` | layout.ridgun | 250 | A line goes on with the one before when that one ends with an operator, or when it starts with `->`. | FR-COMP-041 point 10. |
| `options at line` | layout.ridgun | 284 | A line that starts with `|` or `||` opens a list of options at its column. |  |
| `lay token` | layout.ridgun | 291 | One token: `(`, `[` and the code of a text open a group; their closers close it (`close group`); a mark by its role (`mark laid`); any other written as it is. |  |
| `mark laid` | layout.ridgun | 305 | A mark by its role: an option mark (`option mark`); a removed mark becomes `TBad` with its diagnostic; any other written. A row with no role is an internal error. | FR-COMP-041 point 9. |
| `option mark` | layout.ridgun | 317 | A `|` or `||` right after a mark that asks for a body, `(` or `[` opens a list of options at the column of its line (`inline options`); any other is written. | FR-COMP-041 points 1 and 5. |
| `inline options` | layout.ridgun | 322 | Opens a list of options that starts inside a line, at the column of the line. |  |
| `after an opener` | layout.ridgun | 325 | True when the last token written opens: `opener`. |  |
| `opener` | layout.ridgun | 331 | `(`, `[`, or a mark that asks for a body. |  |
| `close group` | layout.ridgun | 339 | A closer ends every level opened inside the nearest group of its kind, the groups left open there too, and that group (FR-COMP-041 points 6 and 10); a closer with no group of its kind open is written as it is, and the parser says it (1.1.68.129: up to then the nearest group of any kind). | 1.1.68.129 |
| `pop to group` | layout.ridgun | 344 | A `TClose` for each level above the group, then the group. A group of another kind inside it closes with it, with no `TClose` (1.1.68.129). |  |
| `has group` | layout.ridgun | 351 | A group of the kind of the closer is open. | 1.1.68.129 |
| `group of kind` | layout.ridgun | 356 | A group the closer `k` ends (`closes kind` of front/read/token). | 1.1.68.129 |
| `how it ends` | layout.ridgun | 371 | How a line ends, by the role of its last token of code: asks for a body, waits for an operand, or neither. |  |
| `last code token` | layout.ridgun | 385 | The last token of a line that is no comment. |  |
| `close all` | layout.ridgun | 394 | Every level still open closed at the end of the file (`close every`), then the breaks and comments after the last line; the tokens and diagnostics in their order (`laid out`). |  |
| `close every` | layout.ridgun | 399 | A `TClose` for each level still open; a group is closed with no token (the lexer said it is not closed). |  |
| `laid out` | layout.ridgun | 405 | The tokens and the diagnostics in their order. |  |
| `write` | layout.ridgun | 414 | A token written. | Each change of the state takes it apart once and makes it once. |
| `write all` | layout.ridgun | 417 | Each token written in its order. |  |
| `push` | layout.ridgun | 421 | A level opened, with no token. |  |
| `set stack` | layout.ridgun | 424 | The levels replaced. |  |
| `set column` | layout.ridgun | 427 | The column of the line in hand. |  |
| `set end` | layout.ridgun | 430 | How the line in hand ends. |  |
| `say` | layout.ridgun | 433 | A diagnostic added. |  |
| `made` | layout.ridgun | 437 | A made token of a kind, of no bytes, where a token starts. |  |
| `open level` | layout.ridgun | 440 | A level opened, and its `TOpen`. |  |
| `next of` | layout.ridgun | 443 | A `TNext` at the first token of a line. |  |
| `fault` | layout.ridgun | 446 | A syntax diagnostic at a token. |  |
| `flat token laid` | layout.ridgun | 300 | A token that neither opens nor closes: a mark by its role (`mark laid`), any other written as it is. |  |
| `is group` | layout.ridgun | 361 | True for a group, which its closer ends; every other level is ended by a `TClose` the layout makes. | Names each level (03 §9). |
| `line end of` | layout.ridgun | 376 | How a line ends, by the role of its last code token: asking for a body, waiting for an operand, or plain. | Names each role (03 §9). |
| `option of` | layout.ridgun | 466 | The mark of the list of options a role starts (1 for `|`, 2 for `||`); none for any other. | Names each role (03 §9); `starts option`, `starts any option` and `options at line` read it. |
| `opens body` | layout.ridgun | 486 | True for a role after which `|` and `||` open a list inside the line (`=`, `=>`, `do`, `->`). | Names each role (03 §9). The printer reads the same rule (front/read/print, `mark opens`). |
| `mark role` | layout.ridgun | 450 | The role of a token: of a mark, by its row; of a word, by `body words`; none for any other. |  |
| `word role` | layout.ridgun | 456 | The role of a word in a list of rows. |  |
| `starts option` | layout.ridgun | 462 | True when the token starts an option of the mark given. |  |
| `is pipes` | layout.ridgun | 476 | True when the token is `->`. |  |
| `asks body` | layout.ridgun | 479 | True when the token asks for a body (`=`, `=>`, `do`, `->`). |  |
| `starts any option` | layout.ridgun | 495 | True when the token starts an option of either mark. |  |
| `top is item` | layout.ridgun | 498 | True when the level in hand is the items. |  |
| `close place` | layout.ridgun | 508 | Where the `TClose`s of a line stand: at the first break before it, or at its first token. |  |
| `at start` | layout.ridgun | 513 | A span of no bytes where a token starts. |  |
| `end span` | layout.ridgun | 517 | The end of the file: where the breaks after the last line start, or after the last token written. |  |
| `columns text` | layout.ridgun | 522 | The columns of the levels a line could stand at, the innermost first. | For the diagnostic of `right of`. |
| `level columns` | layout.ridgun | 526 | The column of a level, none for a group. |  |
