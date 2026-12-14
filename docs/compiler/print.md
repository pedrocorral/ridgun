# src/main/ridgun/lib/front/read/print.ridgun and dump.ridgun: function reference

Source: `front/read/print.ridgun` (the printer of S), `front/read/dump.ridgun` (S in a short form), 1.1.68.43, 08 step 1 (TASK-0182). The printer of 04 stage 2 and the base of the formatter (`stable format` moves onto it in TASK-0184); the dump, places apart, is the form of the comparison run; with the place of each node (`@from-to`) and of each comment it is what `ridgunc dump --stage 2` prints (TASK-0183, TS-COMP-059), complete as 01 §7 T1 asks. The two differ in the function the dump is given for a span (`no place`, `place text`), not in a mode (F2).

## Why
The print changes spaces and line breaks and nothing else (04, what the tools read). Every word, name, mark, literal and text is written with the bytes of its span: the printer never spells a token again, so an escape, a raw text or a number comes out as the source writes it, and the bytes have one home (the source, read through the lexer's `source between`).

The structure of S places the lines: an item at column 0; the clauses of a signature under its name (`fn :: ` 6, `arch :: ` 8, a signature with no kind word 0); a block two columns right of its line; one statement, option or `||` line a line. Inside a line, two atoms that touch in the source touch (`a[i]`, `-x`, `x+1`), any other two have one space. A row that the source broke over lines is one line: S keeps no break inside a row, and the layout reads both the same. The printer breaks no long line and aligns no column; those are conventions of the formatter, which TASK-0184 lays on this base.

Two choices S does not hold are read from the source, since both forms read the same tree and the author chose one: a type declaration is written on one line when the source writes its last part on the line of the item, else a part a line (`on one line`); and the blank lines between two lines of the print are those of the source, at most two (ASSUMPTIONS A23).

Options and `||` lines are written where the layout reads them, by the layout's own rule (`after an opener`, `options at line`): on the line after a piece that opens (a mark that asks for a body, `(`, `[`; for a mark of the source, the table of the layout says it: `opens body`, one home); one a line at the column of the line when they start it (a statement that is only options); after other code, the guards of the row (FR-COMP-048), one a line two columns right of its line. Each piece of the print says whether it opens, and a space between atoms is a piece of its own, so the rule reads the last piece (`before of`), as the layout reads the last token. Neither single form is right: options written on the lines after `=` read as a block that holds them, another tree than `t = | a => 1 | b => 2`; and guards written on the line of `limit = 10` do not parse.

The comments come back by span: after the code of their line with one space, or on a line of their own before what follows them, at column 0 when the source has them there; inside a row the source broke, the rest of the row goes on four columns right. The spaces that end a text of the print are held until code follows on the line, so no line ends with a space.

Two passes, each linear, with wiring apart from work (law 6): the walk of S gives the pieces (bytes of a span, a text of the print, a space between atoms, a new line at a column before a source place); the writer places the comments among them and writes the text, joined once. Every match on a type of S names each of its constructors (03 §9): one function, `p atom`, takes each kind of node, and the marks around a tuple (`( )` inside a row, none where an expression is read) are what it is given, not a match of their own. Every node is taken apart by its patterns and every list walked by a function of its own, with no lambda: a field read beside a node that is used again copies what the field holds, a record given to a call before a field of it is read is copied, and a lambda that holds a local copies what it is given (FINDINGS E63, measured here); each of the three made the first form of the printer grow as the square of its input.

The round trip is the golden test of 04 (`print (parse x)`) and the closing rule of 08 step 1, read as: the print parses with no diagnostic, reads the same S places apart (the dump), keeps its comments in their order, and printed again gives the same text (ASSUMPTIONS A22).

## Measured
`tests/runtime/run-print.sh` (TS-COMP-058), 1.1.68.39: a file of n lines of items, each with a comment line, a comment after code and a blank line, read (lexer, layout, parser) and printed, grows as n in time and memory (10 000 lines in 243 ms and 51 332 KB, 20 000 in 481 ms and 96 388 KB); a call nested n deep too (10 000 in 175 ms, 20 000 in 302 ms), with no limit of depth; the 686 sources of the compiler, of the suites and of the 38 libraries of `.stable/deps` that must build print back to the same tree. The first form of the printer took 4 065 and 23 414 ms at the same sizes: the three copies named above. The compiler that builds itself does not import these modules yet (step 2), so its time and memory do not change: 1.1.68.39 is the same 24 605 336 bytes as 1.1.68.38.

## print.ridgun (421 lines)
S back to text (04 stage 2, `print`): the base of the formatter. The walk of S gives the pieces of the print in their order (bytes of the source, texts of the print, new lines at a column); the writer places the comments among them by span and writes the text, joined once.

| Function | File | Line | What it does | Cost and notes |
|---|---|---|---|---|
| `Piece` | print.ridgun | 27 | A piece of the print: the bytes of a span of the source; a text of the print (`=`, `(`); one space between two atoms; a new line at a column, before the source byte its first token stands at. A piece of bytes or of text is True when it opens: a mark that asks for a body, `(` or `[`, after which the layout reads `\|` and `\|\|` as a list inside the line. |  |
| `Before` | print.ridgun | 30 | What the last piece written is, the spaces between atoms passed over. |  |
| `Pen` | print.ridgun | 37 | The writer: the text written, the last piece first; the comments not yet placed, in their order; the source byte after the last thing written; the column of the line in hand; True while nothing is written on it; True when a comment ended the line in hand and its code goes on; the spaces that end the last text, written only when more code follows on the line (a comment after code takes one space, a line break none). |  |
| `print file` | print.ridgun | 40 | The text of a file from its S and its source. |  |
| `put` | print.ridgun | 54 | One piece more. |  |
| `mark` | print.ridgun | 58 | A text of the print that does not open, and one that opens. An empty text is no piece. |  |
| `opener` | print.ridgun | 62 | A text of the print that opens (`=`, `=>`, `do`, `(`, `[`). |  |
| `before of` | print.ridgun | 66 | What the last piece is: a new line, a piece that opens, or other code; a space between atoms is passed over. |  |
| `p items` | print.ridgun | 76 | Items, each on a line of its own at `col`. |  |
| `p item` | print.ridgun | 83 | An item on a line of its own at `col`. The clauses of a signature stand under its name: the width of what is written before it (`fn :: ` 6, `arch :: ` 8, nothing 0). An import, an export and a module line are written as their bytes. |  |
| `kind prefix` | print.ridgun | 98 | What is written before the name of a signature: the word of its kind (`sig kind word`) and ` :: `, or nothing for `KindNone`. |  |
| `p slots` | print.ridgun | 103 | The slots of a signature, told apart by a space. |  |
| `p slot` | print.ridgun | 107 | A word or a mark of the name as written; a type by its form. |  |
| `p type decl` | print.ridgun | 117 | `type Name params = parts`: on one line when the source writes its last part on the line of the item; else a variant a line, its `\|` under the `=`, or a field a line, two columns in. A type with no part is its head alone. |  |
| `p parts` | print.ridgun | 128 | The parts of a type on the line of the item, told apart by `part sep`. |  |
| `p variant lines` | print.ridgun | 133 | The first variant after `= `, each other on a line of its own at `bar`, after `\| `. |  |
| `p barred variants` | print.ridgun | 137 | Each variant after the first on a line of its own at `bar`, after `\| `. |  |
| `p field lines` | print.ridgun | 143 | Each field on a line of its own, two columns in. |  |
| `on one line` | print.ridgun | 149 | True when the source writes the last part of a type on the line of the item. |  |
| `last part at` | print.ridgun | 153 | The span of the last part; `at` for none. |  |
| `part at` | print.ridgun | 158 | The span of a part of a type. |  |
| `p part` | print.ridgun | 163 | A variant, its name and types; a field, its words, its name, `:` when written, its types. |  |
| `colon text` | print.ridgun | 168 | `:` when the field writes it. |  |
| `p types` | print.ridgun | 173 | Types told apart by a space; `before`, the text before the first. |  |
| `p type groups` | print.ridgun | 177 | The parts of a tuple type, told apart by `, `. |  |
| `p dims` | print.ridgun | 181 | The dimensions of a shape, each after ` * `. |  |
| `p type` | print.ridgun | 117 | A type by its form: a name, `[ ]`, `( )`, a tuple, `(=> R)`, `(A => R)`, a shape, a rest; an error as written. |  |
| `dim text` | print.ridgun | 197 | A dimension as written. |  |
| `p mark body` | print.ridgun | 204 | A body after a mark that asks for one (`=`, `=>`, `do`): a block goes on the lines after it, and the space after the mark is then never written; anything else after the space. |  |
| `p block` | print.ridgun | 208 | The statements of a block, each on a line of its own at `col`. |  |
| `p options` | print.ridgun | 218 | Options and `\|\|` lines where the layout reads them (front/read/layout, `option mark` and `options at line`): on the line after a piece that opens; one a line at the column of the line when they start it (a statement that is only options); after other code, the guards of the row (FR-COMP-048), one a line two columns right of its line. |  |
| `p par options` | print.ridgun | 224 | `\|\|` lines by the rule of `p options`. |  |
| `p arm lines` | print.ridgun | 230 | Each option on a line of its own at the column given. |  |
| `p par lines` | print.ridgun | 236 | Each `\|\|` line on a line of its own at the column given. |  |
| `p arms` | print.ridgun | 242 | Options on the line of their mark. |  |
| `p pars` | print.ridgun | 246 | `\|\|` lines on the line of their mark. |  |
| `p arm` | print.ridgun | 230 | `\| head => body`. |  |
| `p exprs` | print.ridgun | 254 | Expressions told apart by `, `. |  |
| `p field sets` | print.ridgun | 258 | The fields of an update, `name = value`, told apart by `, `. |  |
| `p expression` | print.ridgun | 263 | An expression where the parser reads one: a tuple there is written without its `( )`. |  |
| `p atoms` | print.ridgun | 267 | The atoms of a row: one space between two atoms that do not touch in the source. |  |
| `p spaced atoms` | print.ridgun | 273 | The atoms of a row after the first, each after its space when it does not touch the one before. |  |
| `gap` | print.ridgun | 279 | One space between two atoms that do not touch in the source. |  |
| `p atom` | print.ridgun | 287 | One node by its form; `open` and `close` stand around a tuple (`( )` inside a row, nothing where an expression is read). A word, a name, a literal, a text, a mask and an error are their bytes; a mark is its bytes, and opens when the table of the layout says it asks for a body. |  |
| `mark opens` | print.ridgun | 310 | True for a mark that asks for a body, by the table of the layout. |  |
| `write all` | print.ridgun | 318 | Each piece in its order. The writer takes the Pen apart in its patterns, and reads a field before the last use of the Pen, so that every list in it has one holder and each new piece is put in place (OPT-022): a record used again after it is given to a call is copied whole. |  |
| `write` | print.ridgun | 318 | One piece: the comments before it placed, then the piece. |  |
| `text` | print.ridgun | 338 | A text on the line in hand: its indent first when nothing is written on it; a line that goes on (four columns right) when a comment ended the line before the code of it that is left; else the spaces held before it. The spaces that end it are held. |  |
| `spaces at end` | print.ridgun | 350 | The place in `s` where the spaces that end it start. |  |
| `new line` | print.ridgun | 358 | A new line at `c`, after the blank lines the source has before `at`. A line with nothing written on it is moved to `c`, not ended. |  |
| `line breaks` | print.ridgun | 364 | One line break, and one more for each blank line of the source between two places, two at most. |  |
| `inside dropped` | print.ridgun | 372 | The comments inside bytes written as they are (the code of a text) are written with them. |  |
| `notes from` | print.ridgun | 375 | The comments that start at or after a place. |  |
| `notes before` | print.ridgun | 384 | The comments that start before `at`, each after the code of its line when it shares a line with the last thing written, else on a line of its own at column 0 when the source has it there, or at `c`. |  |
| `due note` | print.ridgun | 391 | The first comment when it starts before `at`. The list is read, not taken apart: a list taken apart in a guard that fails and then used whole is copied. |  |
| `after first` | print.ridgun | 397 | The comments after the first. |  |
| `note` | print.ridgun | 401 | One comment: after the code of its line, or on a line of its own (at column 0 when the source has it there), after the blank lines the source has before it. |  |
| `note column` | print.ridgun | 408 | 0 for a comment that starts its line in the source; else the column given. |  |
| `nothing written` | print.ridgun | 413 | True when the writer has written nothing yet. |  |
| `indent` | print.ridgun | 417 | `n` spaces. |  |

## dump.ridgun (192 lines)
S in a short form without its spans (T1 of 01 §7 for stage 2): the form in which two trees are compared places apart. The round trip of the printer compares the dump of a source with the dump of its print; the parser's checks read S through it.

| Function | File | Line | What it does | Cost and notes |
|---|---|---|---|---|
| `dump file` | dump.ridgun | 26 | The items of a file, separated by a space, places apart; `marks` are the spellings of the table of marks. |  |
| `dump file placed` | dump.ridgun | 31 | The items of a file with the place of each node, then the places of its comments: the dump of `ridgunc dump --stage 2`, complete (01 §7, T1). |  |
| `dump item` | dump.ridgun | 37 | One item alone, places apart. |  |
| `dump expr` | dump.ridgun | 41 | One expression alone, places apart. |  |
| `place text` | dump.ridgun | 44 | The place of a node in the dump of stage 2: `@from-to`, the bytes of its span. |  |
| `d notes` | dump.ridgun | 47 | The places of the comments, in order. |  |
| `put` | dump.ridgun | 55 | An empty text is no piece. |  |
| `d items` | dump.ridgun | 59 | The items, told apart by a space. |  |
| `d item` | dump.ridgun | 63 | An item in `{ }`. |  |
| `d item kind` | dump.ridgun | 72 | An item by its kind: names every kind (03 §9). |  |
| `kind text` | dump.ridgun | 67 | The word of a kind as the dump writes it, nothing for a signature written without one. |  |
| `d slots` | dump.ridgun | 87 | The slots of a signature. |  |
| `d slot` | dump.ridgun | 91 | A word, a mark by its spelling, or a type. |  |
| `d parts` | dump.ridgun | 98 | The parts of a type, told apart by ` \| `. |  |
| `d part` | dump.ridgun | 102 | A variant or a field. |  |
| `colon mark` | dump.ridgun | 107 | `:` when the field writes it. |  |
| `d types` | dump.ridgun | 111 | Types told apart by a space. |  |
| `d type groups` | dump.ridgun | 115 | The parts of a tuple type, told apart by `, `. |  |
| `d dims` | dump.ridgun | 119 | The dimensions of a shape. |  |
| `dim text` | dump.ridgun | 123 | A dimension as written. |  |
| `d type` | dump.ridgun | 115 | A type in `< >` by its form. |  |
| `d type kind` | dump.ridgun | 131 | A type by its kind: names every kind. |  |
| `d exprs` | dump.ridgun | 142 | Expressions told apart by the text given. |  |
| `d expr` | dump.ridgun | 146 | An expression by its form (the header gives each). |  |
| `d kind` | dump.ridgun | 149 | A node by its kind: names every kind. |  |
| `d arms` | dump.ridgun | 171 | Options, `\| head => body`. |  |
| `d fields` | dump.ridgun | 175 | The fields of an update, `name := value`. |  |
| `d text parts` | dump.ridgun | 179 | The pieces and the code of a text. |  |
| `mask text` | dump.ridgun | 185 | A mask, `+` for a place taken, `_` for one left. |  |
| `mask char` | dump.ridgun | 188 | One place of a mask. |  |
| `literal text` | dump.ridgun | 192 | A literal after `#`. |  |
