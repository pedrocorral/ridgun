# src/main/ridgun/lib/front/read/print.ridgun and dump.ridgun: function reference

Source: `front/read/print.ridgun` (the printer of S), `front/read/dump.ridgun` (S without its spans), 1.1.68.39, 08 step 1 (TASK-0182). The printer of 04 stage 2 and the base of the formatter (`stable format` moves onto it in TASK-0184); the dump is the form of the comparison run, and `ridgunc dump --stage 2` (TASK-0183) prints it.

## Why
The print changes spaces and line breaks and nothing else (04, what the tools read). Every word, name, mark, literal and text is written with the bytes of its span: the printer never spells a token again, so an escape, a raw text or a number comes out as the source writes it, and the bytes have one home (the source, read through the lexer's `source between`).

The structure of S places the lines: an item at column 0; the clauses of a signature under its name (`fn :: ` 6, `arch :: ` 8, a signature with no kind word 0); a block two columns right of its line; one statement, option or `||` line a line. Inside a line, two atoms that touch in the source touch (`a[i]`, `-x`, `x+1`), any other two have one space. A row that the source broke over lines is one line: S keeps no break inside a row, and the layout reads both the same. The printer breaks no long line and aligns no column; those are conventions of the formatter, which TASK-0184 lays on this base.

Two choices S does not hold are read from the source, since both forms read the same tree and the author chose one: a type declaration is written on one line when the source writes its last part on the line of the item, else a part a line (`on one line`); and the blank lines between two lines of the print are those of the source, at most two (ASSUMPTIONS A23).

Options and `||` lines are written where the layout reads them, by the layout's own rule (`opens body`, one home): on the line when they start the row or follow a mark that asks for a body (`=`, `=>`, `->`); after any other atom they are the guards of the row (FR-COMP-048), on the lines after it, two columns right of its line. Neither single form is right: options written on the lines after `=` read as a block that holds them, another tree than `t = | a => 1 | b => 2`; and guards written on the line of `limit = 10` do not parse.

The comments come back by span: after the code of their line with one space, or on a line of their own before what follows them, at column 0 when the source has them there; inside a row the source broke, the rest of the row goes on four columns right. The spaces that end a text of the print are held until code follows on the line, so no line ends with a space.

Two passes, each linear, with wiring apart from work (law 6): the walk of S gives the pieces (bytes of a span, a text of the print, a new line at a column before a source place); the writer places the comments among them and writes the text, joined once. Every node is taken apart by its patterns and every list walked by a function of its own, with no lambda: a field read beside a node that is used again copies what the field holds, a record given to a call before a field of it is read is copied, and a lambda that holds a local copies what it is given (FINDINGS E63, measured here); each of the three made the first form of the printer grow as the square of its input.

The round trip is the golden test of 04 (`print (parse x)`) and the closing rule of 08 step 1, read as: the print parses with no diagnostic, reads the same S places apart (the dump), keeps its comments in their order, and printed again gives the same text (ASSUMPTIONS A22).

## Measured
`tests/runtime/run-print.sh` (TS-COMP-058), 1.1.68.39: a file of n lines of items, each with a comment line, a comment after code and a blank line, read (lexer, layout, parser) and printed, grows as n in time and memory (10 000 lines in 243 ms and 51 332 KB, 20 000 in 481 ms and 96 388 KB); a call nested n deep too (10 000 in 175 ms, 20 000 in 302 ms), with no limit of depth; the 686 sources of the compiler, of the suites and of the 38 libraries of `.stable/deps` that must build print back to the same tree. The first form of the printer took 4 065 and 23 414 ms at the same sizes: the three copies named above. The compiler that builds itself does not import these modules yet (step 2), so its time and memory do not change: 1.1.68.39 is the same 24 605 336 bytes as 1.1.68.38.

## print.ridgun (405 lines)
S back to text (04 stage 2, `print`): the base of the formatter. The walk of S gives the pieces of the print in their order (bytes of the source, texts of the print, new lines at a column); the writer places the comments among them by span and writes the text, joined once.

| Function | File | Line | What it does | Cost and notes |
|---|---|---|---|---|
| `Piece` | print.ridgun | 25 | A piece of the print: bytes of the source as written; a text of the print (`=`, `(`, a space); a new line at a column, before the source byte its first token stands at. |  |
| `Pen` | print.ridgun | 32 | The writer: the text written, the last piece first; the comments not yet placed, in their order; the source byte after the last thing written; the column of the line in hand; True while nothing is written on it; True when a comment ended the line in hand and its code goes on; the spaces that end the last text, written only when more code follows on the line (a comment after code takes one space, a line break none). |  |
| `print file` | print.ridgun | 35 | The text of a file from its S and its source. |  |
| `put` | print.ridgun | 49 | One piece more. |  |
| `mark` | print.ridgun | 53 | An empty text is no piece. |  |
| `p items` | print.ridgun | 58 | Items, each on a line of its own at `col`. |  |
| `p item` | print.ridgun | 64 | An item on a line of its own at `col`. The clauses of a signature stand under its name: the width of what is written before it (`fn :: ` 6, `arch :: ` 8, nothing 0). |  |
| `kind prefix` | print.ridgun | 76 | What is written before the name of a signature: its kind word and ` :: `, or nothing. |  |
| `p slots` | print.ridgun | 80 | The slots of a signature, told apart by a space. |  |
| `p slot` | print.ridgun | 84 | A word or a mark of the name as written; a type by its form. |  |
| `p type decl` | print.ridgun | 92 | `type Name params = parts`: on one line when the source wrote them on the line of the item; else a variant a line, its `\|` under the `=`, or a field a line, two columns in. |  |
| `p parts` | print.ridgun | 101 | The parts of a type on the line of the item, told apart by `part sep`. |  |
| `p variant lines` | print.ridgun | 106 | The first variant after `= `, each other on a line of its own at `bar`, after `\| `. |  |
| `p field lines` | print.ridgun | 113 | Each field on a line of its own, two columns in. |  |
| `on one line` | print.ridgun | 119 | True when the source writes the last part of a type on the line of the item. |  |
| `part at` | print.ridgun | 122 | The span of a part of a type. |  |
| `part sep` | print.ridgun | 127 | ` \| ` between variants, `, ` between fields. |  |
| `p part` | print.ridgun | 132 | A variant, its name and types; a field, its words, its name, `:` when written, its types. |  |
| `colon text` | print.ridgun | 137 | `:` when the field writes it. |  |
| `p types` | print.ridgun | 142 | Types told apart by a space; `before`, the text before the first. |  |
| `p type groups` | print.ridgun | 146 | The parts of a tuple type, told apart by `, `. |  |
| `p dims` | print.ridgun | 150 | The dimensions of a shape, each after ` * `. |  |
| `p type` | print.ridgun | 154 | A type by its form: a name, `[ ]`, `( )`, a tuple, `(=> R)`, `(A => R)`, a shape, a rest; an error as written. |  |
| `dim text` | print.ridgun | 166 | A dimension as written. |  |
| `p clause body` | print.ridgun | 173 | The body of a clause: a block on the lines after `=`; else on its line. The layout makes a block of what the source writes on the lines after a mark. |  |
| `p body after` | print.ridgun | 179 | A body after a mark (`=`, `=>`, `do`): on the lines after it when a block, else after a space. |  |
| `p block` | print.ridgun | 186 | The statements of a block, each on a line of its own at `col`. A statement that is only options or `\|\|` lines is those, one a line at the column of the block. |  |
| `p block line` | print.ridgun | 190 | A statement on a line of its own; a statement that is only options or `\|\|` lines is those, at the column of the block. |  |
| `p arm lines` | print.ridgun | 196 | Each option on a line of its own at the column given. |  |
| `p par lines` | print.ridgun | 202 | Each `\|\|` line on a line of its own at the column given. |  |
| `p arms` | print.ridgun | 209 | Options and `\|\|` lines on the line of their mark. |  |
| `p pars` | print.ridgun | 213 | `\|\|` lines on the line of their mark. |  |
| `p arm` | print.ridgun | 217 | `\| head => body`. |  |
| `p statement` | print.ridgun | 220 | A bind `lhs = value` (its value on the lines after `=` when a block), or an expression. |  |
| `p exprs` | print.ridgun | 226 | Expressions told apart by `, `. |  |
| `p field sets` | print.ridgun | 230 | The fields of an update, `name = value`, told apart by `, `. |  |
| `p expression` | print.ridgun | 236 | An expression where the parser reads one: a tuple of rows written with commas, a row, or one node. A tuple inside a row is an atom, written with its `( )`. |  |
| `p atoms` | print.ridgun | 247 | The atoms of a row: one space between two atoms that do not touch in the source. Options and `\|\|` lines are where the layout reads them (front/read/layout, `option mark`): on the line when they start the row or follow a mark that asks for a body (`opens body`); after any other atom they are the guards of the row (FR-COMP-048), on the lines after it, two columns right of its line. |  |
| `p atoms after` | print.ridgun | 254 | The atoms after the first of a row, with the rule of `p atoms` for options. |  |
| `atom opens` | print.ridgun | 264 | True for a mark that asks for a body, by the table of the layout. |  |
| `gap` | print.ridgun | 269 | One space between two atoms that do not touch in the source. |  |
| `p atom` | print.ridgun | 274 | One atom by its form: a group, a tuple, a list, a lambda, an index, a block, options, `\|\|` lines, an update, a quota; a word, name, mark, literal or text as its bytes. |  |
| `p params` | print.ridgun | 291 | The parameters of a lambda: the atoms of its row, or its parts written with commas. |  |
| `write all` | print.ridgun | 302 | Each piece in its order. The writer takes the Pen apart in its patterns, and reads a field before the last use of the Pen, so that every list in it has one holder and each new piece is put in place (OPT-022): a record used again after it is given to a call is copied whole. |  |
| `write` | print.ridgun | 307 | One piece: the comments before it placed, then the piece. |  |
| `text` | print.ridgun | 321 | A text on the line in hand: its indent first when nothing is written on it; a line that goes on (four columns right) when a comment ended the line before the code of it that is left; else the spaces held before it. The spaces that end it are held. |  |
| `spaces at end` | print.ridgun | 333 | The place in `s` where the spaces that end it start. |  |
| `new line` | print.ridgun | 341 | A new line at `c`, after the blank lines the source has before `at`. A line with nothing written on it is moved to `c`, not ended. |  |
| `line breaks` | print.ridgun | 347 | One line break, and one more for each blank line of the source between two places, two at most. |  |
| `inside dropped` | print.ridgun | 355 | The comments inside bytes written as they are (the code of a text) are written with them. |  |
| `notes from` | print.ridgun | 358 | The comments that start at or after a place. |  |
| `notes before` | print.ridgun | 367 | The comments that start before `at`, each after the code of its line when it shares a line with the last thing written, else on a line of its own at column 0 when the source has it there, or at `c`. |  |
| `due note` | print.ridgun | 374 | The first comment when it starts before `at`. The list is read, not taken apart: a list taken apart in a guard that fails and then used whole is copied. |  |
| `after first` | print.ridgun | 380 | The comments after the first. |  |
| `note` | print.ridgun | 384 | One comment: after the code of its line, or on a line of its own (at column 0 when the source has it there), after the blank lines the source has before it. |  |
| `note column` | print.ridgun | 391 | 0 for a comment that starts its line in the source; else the column given. |  |
| `nothing written` | print.ridgun | 396 | True when the writer has written nothing yet. |  |
| `indent` | print.ridgun | 400 | `n` spaces. |  |

## dump.ridgun (164 lines)
S in a short form without its spans (T1 of 01 §7 for stage 2): the form in which two trees are compared places apart. The round trip of the printer compares the dump of a source with the dump of its print; the parser's checks read S through it.

| Function | File | Line | What it does | Cost and notes |
|---|---|---|---|---|
| `dump file` | dump.ridgun | 22 | The items of a file, separated by a space; `marks` are the spellings of the table of marks. |  |
| `dump item` | dump.ridgun | 26 | One item alone. |  |
| `dump expr` | dump.ridgun | 30 | One expression alone. |  |
| `put` | dump.ridgun | 37 | An empty text is no piece. |  |
| `d items` | dump.ridgun | 41 | The items, told apart by a space. |  |
| `d item` | dump.ridgun | 45 | An item in `{ }`. |  |
| `d slots` | dump.ridgun | 60 | The slots of a signature. |  |
| `d slot` | dump.ridgun | 64 | A word, a mark by its spelling, or a type. |  |
| `d parts` | dump.ridgun | 70 | The parts of a type, told apart by ` \| `. |  |
| `d part` | dump.ridgun | 74 | A variant or a field. |  |
| `colon mark` | dump.ridgun | 79 | `:` when the field writes it. |  |
| `d types` | dump.ridgun | 83 | Types told apart by a space. |  |
| `d type groups` | dump.ridgun | 87 | The parts of a tuple type, told apart by `, `. |  |
| `d dims` | dump.ridgun | 91 | The dimensions of a shape. |  |
| `dim text` | dump.ridgun | 95 | A dimension as written. |  |
| `d type` | dump.ridgun | 100 | A type in `< >` by its form. |  |
| `d exprs` | dump.ridgun | 111 | Expressions told apart by the text given. |  |
| `d expr` | dump.ridgun | 115 | An expression by its form (the header gives each). |  |
| `d arms` | dump.ridgun | 137 | Options, `\| head => body`. |  |
| `d fields` | dump.ridgun | 141 | The fields of an update, `name := value`. |  |
| `d text parts` | dump.ridgun | 145 | The pieces and the code of a text. |  |
| `mask text` | dump.ridgun | 151 | A mask, `+` for a place taken, `_` for one left. |  |
| `mask char` | dump.ridgun | 154 | One place of a mask. |  |
| `literal text` | dump.ridgun | 158 | A literal after `#`. |  |
