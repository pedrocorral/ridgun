# src/main/ridgun/lib/front/read/print.ridgun and dump.ridgun: function reference

Source: `front/read/print.ridgun` (the printer of S), `front/read/dump.ridgun` (S in a short form), 1.1.68.43, 08 step 1 (TASK-0182). The printer of 04 stage 2 and the base of the formatter (`stable format` moves onto it in TASK-0184); the dump, places apart, is the form of the comparison run; with the place of each node (`@from-to`) and of each comment it is what `ridgunc dump --stage 2` prints (TASK-0183, TS-COMP-059), complete as 01 §7 T1 asks. The two differ in the function the dump is given for a span (`no place`, `place text`), not in a mode (F2).

## Why
The print changes spaces and line breaks and nothing else (04, what the tools read). Every word, name, mark, literal and text is written with the bytes of its span: the printer never spells a token again, so an escape, a raw text or a number comes out as the source writes it, and the bytes have one home (the source, read through the lexer's `source between`).

The columns of FR-TOOL-001 §2 and §3 are widths of the cells of a signature and of the clause heads that match it, read from the pieces the walk makes for them, so the width of a cell is that of what is written, never a count of the text (`group columns`, ASSUMPTIONS A38 undone, FINDINGS E126): a slot at the column of the widest of it and its cells, an outlier past 18 widening nothing, `=>` and `=` at one column; one space everywhere past four holes or column 80. A head that does not match (a variant `on x64`, another count of cells) keeps one space.

The structure of S places the lines: an item at column 0; the clauses of a signature under its name (`fn :: ` 6, `arch :: ` 8, a signature with no kind word 0); a block two columns right of its line; one statement, option or `||` line a line. Inside a line, two atoms that touch in the source touch (`a[i]`, `-x`, `x+1`), any other two have one space. A row that the source broke over lines is one line: S keeps no break inside a row, and the layout reads both the same. The printer breaks no long line and aligns no column; those are conventions of the formatter, which TASK-0184 lays on this base.

Two choices S does not hold are read from the source, since both forms read the same tree and the author chose one: a type declaration is written on one line when the source writes its last part on the line of the item, else a part a line (`on one line`); and the blank lines between two lines of the print are those of the source, at most two (ASSUMPTIONS A23).

Options and `||` lines are written where the layout reads them, by the layout's own rule (`after an opener`, `options at line`): on the line after a piece that opens (a mark that asks for a body, `(`, `[`; for a mark of the source, the table of the layout says it: `opens body`, one home); one a line at the column of the line when they start it (a statement that is only options); after other code, the guards of the row (FR-COMP-048), one a line two columns right of its line. Each piece of the print says whether it opens, and a space between atoms is a piece of its own, so the rule reads the last piece (`before of`), as the layout reads the last token. Neither single form is right: options written on the lines after `=` read as a block that holds them, another tree than `t = | a => 1 | b => 2`; and guards written on the line of `limit = 10` do not parse.

The comments come back by span: after the code of their line with one space, or on a line of their own before what follows them, at column 0 when the source has them there; inside a row the source broke, the rest of the row goes on four columns right. The spaces that end a text of the print are held until code follows on the line, so no line ends with a space.

Two passes, each linear, with wiring apart from work (law 6): the walk of S gives the pieces (bytes of a span, a text of the print, a space between atoms, a new line at a column before a source place); the writer places the comments among them and writes the text, joined once. Every match on a type of S names each of its constructors (03 §9): one function, `p atom`, takes each kind of node, and the marks around a tuple (`( )` inside a row, none where an expression is read) are what it is given, not a match of their own. Every node is taken apart by its patterns and every list walked by a function of its own, with no lambda: a field read beside a node that is used again copies what the field holds, a record given to a call before a field of it is read is copied, and a lambda that holds a local copies what it is given (FINDINGS E63, measured here); each of the three made the first form of the printer grow as the square of its input.

The round trip is the golden test of 04 (`print (parse x)`) and the closing rule of 08 step 1, read as: the print parses with no diagnostic, reads the same S places apart (the dump), keeps its comments in their order, and printed again gives the same text (ASSUMPTIONS A22).

## Measured
`tests/runtime/run-print.sh` (TS-COMP-058), 1.1.68.39: a file of n lines of items, each with a comment line, a comment after code and a blank line, read (lexer, layout, parser) and printed, grows as n in time and memory (10 000 lines in 243 ms and 51 332 KB, 20 000 in 481 ms and 96 388 KB); a call nested n deep too (10 000 in 175 ms, 20 000 in 302 ms), with no limit of depth; the 686 sources of the compiler, of the suites and of the 38 libraries of `.stable/deps` that must build print back to the same tree. The first form of the printer took 4 065 and 23 414 ms at the same sizes: the three copies named above. The compiler that builds itself does not import these modules yet (step 2), so its time and memory do not change: 1.1.68.39 is the same 24 605 336 bytes as 1.1.68.38.

## print.ridgun (650 lines)
S back to text (04 stage 2, `print`): the base of the formatter. The walk of S gives the pieces of the print in their order (bytes of the source, texts of the print, new lines at a column); the writer places the comments among them by span and writes the text, joined once.

| Function | File | Line | What it does | Cost and notes |
|---|---|---|---|---|
| `Piece` | print.ridgun | 31 | A piece of the print: the bytes of a span of the source; a text of the print (`=`, `(`); one space between two atoms; a new line at a column, before the source byte its first token stands at. A piece of bytes or of text is True when it opens: a mark that asks for a body, `(` or `[`, after which the layout reads `\|` and `\|\|` as a list inside the line. |  |
| `Columns` | print.ridgun | 36 | The columns of a signature and its clauses (FR-TOOL-001 §2 and §3): the slots with the pieces each prints and their width, the column of each slot, the column of `=>` and of the `=` of the clauses that match. |  |
| `Before` | print.ridgun | 39 | What the last piece written is, the spaces between atoms passed over. |  |
| `Pen` | print.ridgun | 46 | The writer: the text written, the last piece first; the comments not yet placed, in their order; the source byte after the last thing written; the column of the line in hand; True while nothing is written on it; True when a comment ended the line in hand and its code goes on; the spaces that end the last text, written only when more code follows on the line (a comment after code takes one space, a line break none). |  |
| `file` | print.ridgun | 49 | The text of a file from its S and its source. |  |
| `put` | print.ridgun | 63 | One piece more. |  |
| `mark` | print.ridgun | 67 | A text of the print that does not open, and one that opens. An empty text is no piece. |  |
| `without pairs` | print.ridgun | 65 | ── A text without some pairs of parentheses (FR-TOOL-001) ── Each byte of a pair is left out, and what stands for it moves nothing that comes after it. | |
| `lines without` | print.ridgun | 69 | The lines of an item without the pairs, from the first byte of its first line, so it stands at its column. | |
| `excerpt written` | print.ridgun | 73 | An excerpt of a function without the pairs: whole lines, each at its column. | |
| `margin of` | print.ridgun | 81 | What the line of a place has before it. | |
| `part without` | print.ridgun | 72 | — | |
| `pair stands` | print.ridgun | 79 | What stands for each byte of a pair, by its place. | |
| `byte passed` | print.ridgun | 86 | The parts so far, the last first, and the place after them, once a byte left out is passed. | |
| `first of its line` | print.ridgun | 97 | Whether a line has nothing before a byte but blanks and what is left out. | |
| `begin of line` | print.ridgun | 101 | The first byte of the line a byte is in. | |
| `opener` | print.ridgun | 71 | A text of the print that opens (`=`, `=>`, `do`, `(`, `[`). |  |
| `before of` | print.ridgun | 75 | What the last piece is: a new line, a piece that opens, or other code; a space between atoms is passed over. |  |
| `p items` | print.ridgun | 85 | Items, each on a line of its own at `col`. |  |
| `p item` | print.ridgun | 92 | An item on a line of its own at `col`. The clauses of a signature stand under its name: the width of what is written before it (`fn :: ` 6, `arch :: ` 8, nothing 0); a signature and the clauses that match it are written in their columns (`group columns`, FR-TOOL-001 §2 and §3), else with one space. An import, an export and a module line are written as their bytes. |  |
| `outlier width` | print.ridgun | 118 | 18: a cell of a clause wider than this widens no column (FR-TOOL-001 §2). |  |
| `most holes` | print.ridgun | 121 | 4: past this many holes nothing is lined up (FR-TOOL-001 §3). |  |
| `widest line` | print.ridgun | 124 | 80: a signature whose columns would end past it is written with one space (FR-TOOL-001 §3). |  |
| `group columns` | print.ridgun | 127 | The columns of a signature: the widths of its slots widened by the clauses that match, the column of each, of `=>`; none past `most holes` or `widest line`, or when a slot breaks a line. |  |
| `fitted` | print.ridgun | 137 | The columns when they fit, else none. |  |
| `paired slots` | print.ridgun | 142 | Each slot with the pieces it prints and their width, read from the same walk that writes them (law 3). |  |
| `widths of` | print.ridgun | 150 | The widths of cells. |  |
| `pieces width` | print.ridgun | 155 | The columns pieces take on one line: bytes by their span, a text by its length, a gap 1; none for a new line or bytes that break one. |  |
| `holes of` | print.ridgun | 164 | The holes of a signature, its types. |  |
| `clause widths` | print.ridgun | 172 | The widths of the slots widened by each clause head that matches. |  |
| `item widths` | print.ridgun | 176 | One item: a clause that matches widens; any other item leaves the widths. |  |
| `widest` | print.ridgun | 188 | Slot by slot the wider of the two; a cell past `outlier width` widens nothing. |  |
| `column starts` | print.ridgun | 196 | The column of each slot: the first, then the widths before it, one space after each. |  |
| `column end` | print.ridgun | 200 | The column after the last slot and its space: that of `=>` and `=`. |  |
| `later starts` | print.ridgun | 204 | The columns after the first: the first cell is where the line has it. |  |
| `aligned cells` | print.ridgun | 210 | The cells of a clause head with their widths, when it matches the signature: as many cells as slots, each word, number and mark of the name written as in the signature. |  |
| `paired cells` | print.ridgun | 216 | Each cell with its pieces and their width. |  |
| `cell pieces` | print.ridgun | 224 | The pieces of the atoms of a cell, which touch. |  |
| `head atoms` | print.ridgun | 229 | The atoms of a clause head: those of its row, or the head alone; each kind of S named (03 §9). |  |
| `touching cells` | print.ridgun | 259 | The atoms in cells: those that touch in the source in one, as the print keeps them touching. |  |
| `cell closed` | print.ridgun | 266 | A cell put in the list, in its order. |  |
| `head matches` | print.ridgun | 270 | As many cells as slots, each fitting its slot. |  |
| `slot fits` | print.ridgun | 278 | A word, a number or a mark of the name is written in its cell as in the signature; a type takes any cell. |  |
| `cell source` | print.ridgun | 285 | The source of a cell, from its first atom to its last. |  |
| `p celled` | print.ridgun | 292 | Cells at their columns: the first where the line has it, each other at its column or one space after the cell before when that one is wider; then `=>` or `=` at its column, the same way. |  |
| `p padded cells` | print.ridgun | 296 | The cells after the first, each padded to its column; a cell past the columns after one space. |  |
| `column at` | print.ridgun | 303 | The column a cell is written at: its own, or one past the end of the one before. |  |
| `pad to` | print.ridgun | 308 | The spaces up to a column, one at least. |  |
| `p clauses` | print.ridgun | 315 | The clauses of a signature with its columns. |  |
| `p clause at` | print.ridgun | 319 | A clause whose head matches, at the columns, `=` under `=>`; any other item as `p item` writes it. |  |
| `kind prefix` | print.ridgun | 331 | What is written before the name of a signature: the word of its kind (`sig kind word`) and ` :: `, or nothing for `KindNone`. |  |
| `p slots` | print.ridgun | 336 | The slots of a signature, told apart by a space. |  |
| `p slot` | print.ridgun | 340 | A word or a mark of the name as written; a type by its form. |  |
| `p type decl` | print.ridgun | 350 | `type Name params = parts`: on one line when the source writes its last part on the line of the item; else a variant a line, its `\|` under the `=`, or a field a line, two columns in. A type with no part is its head alone. |  |
| `p parts` | print.ridgun | 361 | The parts of a type on the line of the item, told apart by `part sep`. |  |
| `p variant lines` | print.ridgun | 366 | The first variant after `= `, each other on a line of its own at `bar`, after `\| `. |  |
| `p barred variants` | print.ridgun | 370 | Each variant after the first on a line of its own at `bar`, after `\| `. |  |
| `p field lines` | print.ridgun | 376 | Each field on a line of its own, two columns in. |  |
| `on one line` | print.ridgun | 382 | True when the source writes the last part of a type on the line of the item. |  |
| `last part at` | print.ridgun | 386 | The span of the last part; `at` for none. |  |
| `part at` | print.ridgun | 391 | The span of a part of a type. |  |
| `p part` | print.ridgun | 396 | A variant, its name and types; a field, its words, its name, `:` when written, its types. |  |
| `p types` | print.ridgun | 402 | Types told apart by a space; `before`, the text before the first. |  |
| `p type groups` | print.ridgun | 406 | The parts of a tuple type, told apart by `, `. |  |
| `p type` | print.ridgun | 410 | A type by its form: a name, `[ ]`, `( )`, a tuple, `(=> R)`, `(A => R)`, a shape, a rest; an error as written. |  |
| `p shape` | print.ridgun | 424 | A shape form: its name, `[`, its element, its sizes (`p sizes`), `]`; in a type and where an expression or a pattern stands. | ASSUMPTIONS A103, A104 |
| `p sizes` | print.ridgun | 428 | The sizes of a shape form by the printer of expressions: each after ` * `, a rank after `^`. The printers of types take the source for them. | 1.1.68.101, ASSUMPTIONS A104 |
| `p mark body` | print.ridgun | 434 | A body after a mark that asks for one (`=`, `=>`, `do`): a block goes on the lines after it, and the space after the mark is then never written; anything else after the space. |  |
| `p block` | print.ridgun | 438 | The statements of a block, each on a line of its own at `col`. |  |
| `set apart` | print.ridgun | 502 | A statement, those after it, and the pieces up to its end: an empty line where options end and `\|\|` lines begin, or the other way round (FR-TOOL-001). Both stand at the column of the block, where the eye does not tell `\|` from `\|\|`. | |
| `p options` | print.ridgun | 448 | Options and `\|\|` lines where the layout reads them (front/read/layout, `option mark` and `options at line`): on the line after a piece that opens; one a line at the column of the line when they start it (a statement that is only options); after other code, the guards of the row (FR-COMP-048), one a line two columns right of its line. |  |
| `p par options` | print.ridgun | 454 | `\|\|` lines by the rule of `p options`. |  |
| `p arm lines` | print.ridgun | 460 | Each option on a line of its own at the column given. |  |
| `p par lines` | print.ridgun | 466 | Each `\|\|` line on a line of its own at the column given. |  |
| `p arms` | print.ridgun | 472 | Options on the line of their mark. |  |
| `p pars` | print.ridgun | 476 | `\|\|` lines on the line of their mark. |  |
| `p arm` | print.ridgun | 480 | `\| head => body`. |  |
| `p exprs` | print.ridgun | 494 | Expressions told apart by `, `. |  |
| `p settings` | print.ridgun | 486 | The settings of a quota, told apart by `, `. | 1.1.68.103 |
| `p setting` | print.ridgun | 490 | A setting: the word of its kind from the table and its value; one that could not be read, its bytes. | 1.1.68.103 |
| `p field sets` | print.ridgun | 517 | The fields of an update, `name = value`, told apart by `, `. |  |
| `p expression` | print.ridgun | 522 | An expression where the parser reads one: a tuple there is written without its `( )`. |  |
| `p atoms` | print.ridgun | 526 | The atoms of a row: one space between two atoms that do not touch in the source. |  |
| `p spaced atoms` | print.ridgun | 532 | The atoms of a row after the first, each after its space when it does not touch the one before. |  |
| `gap` | print.ridgun | 538 | One space between two atoms that do not touch in the source. |  |
| `p atom` | print.ridgun | 546 | One node by its form; `open` and `close` stand around a tuple (`( )` inside a row, nothing where an expression is read). A word, a name, a literal, a text, a mask and an error are their bytes; a mark is its bytes, and opens when the table of the layout says it asks for a body. |  |
| `p places` | print.ridgun | 501 | The places of a subscript: `, ` between two written places, `,` beside an empty one, which prints nothing (`m_(r,)`, `m_(,c)`, `t_(i, j)`). | 1.1.68.98, ASSUMPTIONS A100 |
| `place mark` | print.ridgun | 507 | The mark before a place, by what stood before it. |  |
| `place left` | print.ridgun | 513 | Whether a place of a subscript is empty. |  |
| `p agent options` | print.ridgun | 576 | The options of a sink, each after `, `: in their canonical words, or the bytes of one not read. | 1.1.68.142 |
| `mark opens` | print.ridgun | 582 | True for a mark that asks for a body, by the table of the layout. |  |
| `write all` | print.ridgun | 590 | Each piece in its order. The writer takes the Pen apart in its patterns, and reads a field before the last use of the Pen, so that every list in it has one holder and each new piece is put in place (OPT-022): a record used again after it is given to a call is copied whole. |  |
| `write` | print.ridgun | 595 | One piece: the comments before it placed, then the piece. |  |
| `text` | print.ridgun | 610 | A text on the line in hand: its indent first when nothing is written on it; a line that goes on (four columns right) when a comment ended the line before the code of it that is left; else the spaces held before it. The spaces that end it are held. |  |
| `spaces at end` | print.ridgun | 622 | The place in `s` where the spaces that end it start. |  |
| `new line` | print.ridgun | 630 | A new line at `c`, after the blank lines the source has before `at`. A line with nothing written on it is moved to `c`, not ended. |  |
| `next break` | print.ridgun | 707 | — | |
| `line breaks` | print.ridgun | 636 | One line break, and one more for each blank line of the source between two places, two at most. |  |
| `inside dropped` | print.ridgun | 644 | The comments inside bytes written as they are (the code of a text) are written with them. |  |
| `notes from` | print.ridgun | 647 | The comments that start at or after a place. |  |
| `notes before` | print.ridgun | 656 | The comments that start before `at`, each after the code of its line when it shares a line with the last thing written, else on a line of its own at column 0 when the source has it there, or at `c`. |  |
| `due note` | print.ridgun | 663 | The first comment when it starts before `at`. The list is read, not taken apart: a list taken apart in a guard that fails and then used whole is copied. |  |
| `after first` | print.ridgun | 669 | The comments after the first. |  |
| `note` | print.ridgun | 673 | One comment: after the code of its line, or on a line of its own (at column 0 when the source has it there), after the blank lines the source has before it. |  |
| `note column` | print.ridgun | 680 | 0 for a comment that starts its line in the source; else the column given. |  |
| `nothing written` | print.ridgun | 685 | True when the writer has written nothing yet. |  |
| `indent` | print.ridgun | 689 | `n` spaces. |  |

## dump.ridgun (192 lines)
S in a short form without its spans (T1 of 01 §7 for stage 2): the form in which two trees are compared places apart. The round trip of the printer compares the dump of a source with the dump of its print; the parser's checks read S through it.

| Function | File | Line | What it does | Cost and notes |
|---|---|---|---|---|
| `file` | dump.ridgun | 27 | The items of a file, separated by a space, places apart; `marks` are the spellings of the table of marks. |  |
| `file placed` | dump.ridgun | 32 | The items of a file with the place of each node, then the places of its comments: the dump of `ridgunc dump --stage 2`, complete (01 §7, T1). |  |
| `item` | dump.ridgun | 38 | One item alone, places apart. |  |
| `expr` | dump.ridgun | 42 | One expression alone, places apart. |  |
| `place text` | dump.ridgun | 45 | The place of a node in the dump of stage 2: `@from-to`, the bytes of its span. |  |
| `d notes` | dump.ridgun | 48 | The places of the comments, in order. |  |
| `put` | dump.ridgun | 56 | An empty text is no piece. |  |
| `d items` | dump.ridgun | 60 | The items, told apart by a space. |  |
| `d item` | dump.ridgun | 64 | An item in `{ }`. |  |
| `d item kind` | dump.ridgun | 73 | An item by its kind: names every kind (03 §9). |  |
| `kind text` | dump.ridgun | 68 | The word of a kind as the dump writes it, nothing for a signature written without one. |  |
| `d slots` | dump.ridgun | 88 | The slots of a signature. |  |
| `d slot` | dump.ridgun | 92 | A word, a mark by its spelling, or a type. |  |
| `d mark` | dump.ridgun | 101 | A mark by its spelling; by its number where the file gives none. | |
| `d parts` | dump.ridgun | 99 | The parts of a type, told apart by ` \| `. |  |
| `d part` | dump.ridgun | 103 | A variant or a field. |  |
| `d types` | dump.ridgun | 112 | Types told apart by a space. |  |
| `d type groups` | dump.ridgun | 116 | The parts of a tuple type, told apart by `, `. |  |
| `d shape` | dump.ridgun | 121 | A shape form: `<` its name, `[`, its element, its sizes (`d sizes`), `]>`; `W( )` around it where an expression or a pattern stands. | ASSUMPTIONS A103, A104 |
| `d sizes` | dump.ridgun | 126 | The sizes of a shape form by the dump of expressions, each at its place: after ` * `, a rank after `^`. The dumps of types take the table of marks for them. | 1.1.68.101, ASSUMPTIONS A104 |
| `d type` | dump.ridgun | 130 | A type in `< >` by its form. |  |
| `d type kind` | dump.ridgun | 133 | A type by its kind: names every kind. |  |
| `d exprs` | dump.ridgun | 144 | Expressions told apart by the text given. |  |
| `d settings` | dump.ridgun | 150 | The settings of a quota, told apart by `, `. | 1.1.68.103 |
| `d setting` | dump.ridgun | 154 | A setting: the word of its kind, its value and its place; `!` for one that could not be read. | 1.1.68.103 |
| `d lines` | dump.ridgun | 152 | The lines of `\|\|`, each after the place of its `\|\|`. | |
| `d expr` | dump.ridgun | 158 | An expression by its form (the header gives each). |  |
| `agent option text` | dump.ridgun | 190 | An option of a sink after its `,`; one not read, `!`. | 1.1.68.142 |
| `d kind` | dump.ridgun | 161 | A node by its kind: names every kind. |  |
| `d arms` | dump.ridgun | 194 | Options, `\| head => body`. |  |
| `d fields` | dump.ridgun | 198 | The fields of an update, `name := value`. |  |
| `d text parts` | dump.ridgun | 202 | The pieces and the code of a text. |  |
| `mask text` | dump.ridgun | 208 | A mask, `+` for a place taken, `_` for one left. |  |
| `mask char` | dump.ridgun | 211 | One place of a mask. |  |
| `literal text` | dump.ridgun | 215 | A literal after `#`. |  |
