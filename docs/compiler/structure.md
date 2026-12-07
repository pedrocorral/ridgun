# src/main/ridgun/lib/structure.ridgun: function reference

Written with the source on 2026-11-30 (ridgunc 1.0.100). One row for each function, in source order, with the line of its `fn ::` line.

The file is `ridgunc struct <file>` (FR-TOOL-005): the text of the file with its functions in an order of definition, a function before every function that calls it. It reads and prints; it writes no file. It is in the list `is core compiler mod` (parser.md): it shares the namespace of `ast`, `lexer` and `parser`. `run cli struct` of `ridgunc/main.ridgun` calls `struct module in`, `struct proposal` and `struct print blocks`.

Types: `StructRaw` (`StructRaw text starts-inside-a-text`); `StructLine` (`StructLine text kind`: 0 blank, 1 comment at column 0, 2 start of a function, 3 start of another declaration, 4 `module ::`, 5 any other line); `StructPlaced` (`StructPlaced text kind place`: 0 in the block above, 1 with the next declaration, 2 in the tail); `StructBlock` (`StructBlock kind name lines`); `StructState` (`StructState placed order-last-first`); `StructOwners` (`StructOwners first-branch shared`).

How it works: the text is cut into lines, each marked when it starts inside `"…"` or `'…'`; the lines get a kind and a place, and are grouped into blocks. The program (the file, its imports, the prelude) is parsed as `ridgunc check` parses it; for each function of the program, the names its body uses, in the order of the parser. The functions of the file and their uses make the graph; the roots are those no other function of the file uses. The order is built in depth from the roots: before each branch, the functions shared with a later branch; then the branch; then the function. Character codes: 9 tab, 10 newline, 13 carriage return, 32 space, 33 `!`, 34 `"`, 39 `'`, 45 `-`, 60 `<`, 61 `=`, 62 `>`, 65 to 90 capitals, 92 `\`.

## 1. Lines (lines 34-70)

| Function | Line | What it does | Notes |
|---|---|---|---|
| `struct split lines` | 171 | Cuts the text into lines, each with whether it starts inside a text. | |
| `struct scan` | 164 | Loop over the characters, with the state: 0 code, 1 in `"…"`, 2 in `'…'`, 3 in a comment. | Tail calls only. |
| `struct last line` | 136 | Adds the last line when the text does not end with a newline, and gives the lines in order. | |
| `struct step char` | 149 | One character: a newline ends a line; `"`, `'` and `--` change the state; `\` in `"…"` skips the next character unless it is a newline. | Like the lexer, `{…}` inside `"…"` is not read: a `"` inside it ends the text. |
| `struct new line` | 141 | Starts the next line with the state after the newline. | |
| `struct state after line` | 145 | A comment ends with its line; a text goes on. | |

## 2. Kinds (lines 72-149)

| Function | Line | What it does | Notes |
|---|---|---|---|
| `struct classify` | 133 | Gives each line its kind. | |
| `struct line of raw` | 127 | A line that starts inside a text is kind 5. | |
| `struct text kind` | 116 | The kind of a line from its text: blank, indented, comment at column 0, `module `, start of a function, start of another declaration, signature without `fn ::`, other. | |
| `struct is blank` | 57 | True when the line has only spaces, tabs and carriage returns. | |
| `struct is indented` | 63 | True when the line starts with a space or a tab. | |
| `struct starts` | 66 | True when a text starts with a prefix. | |
| `struct is fn start` | 71 | `fn ::`, `op ::`, `arch ::`, `idem ::`. | |
| `struct is other start` | 94 | `@`, `import `, `type` before a capital, `opaque type `, `expand type `, and `agent`, `global`, `hardware`, `context`, `shared` before `::`. | A clause at column 0 such as `type err count [] = 0` (typecheck.ridgun) is not a start: up to the first test it was, and the compiler reordered from its sources did not build. |
| `struct is capital` | 74 | True when a word starts with A to Z. | |
| `struct is bare signature` | 113 | A line with `=>` and no `=` of its own. | |
| `struct has lone equals` | 106 | True when the line has a `=` that is not part of `=>`, `==`, `!=`, `<=`, `>=`. | |
| `struct is lone equals` | 103 | The test of one `=`. | |
| `struct first word` | 88 | The text up to the first space. | |
| `struct second word` | 83 | The text between the first and the second space. | |
| `struct word end` | 77 | The place of the next space, or the end. | |

## 3. Blocks (lines 151-232)

| Function | Line | What it does | Notes |
|---|---|---|---|
| `struct places` | 54 | Gives each line its place. | |
| `struct place lines` | 43 | From the last line to the first: a blank line or a comment at column 0 goes with what follows it (a declaration: 1; the end: 2; an indented line: 0). | |
| `struct place of next` | 37 | The place from what follows. | |
| `struct group` | 194 | Groups the lines into blocks: a start closes the open block and opens one with the lines waiting for it; the tail is kept apart. Gives the blocks and the tail. | |
| `struct close` | 186 | Closes the open block, without blank lines at its ends. Lines that wait for a declaration when none comes make a block that does not move. | |
| `struct trim` | 181 | A list of lines without the blank lines at both ends. | |
| `struct drop blank` | 174 | Drops the blank lines at the start. | |
| `struct head split` | 261 | Splits the first block when the comments are followed by a blank line. | |
| `struct comment run` | 267 | The number of comment lines at the start. | |
| `struct next is blank` | 257 | True when the first line is blank. | |
| `struct blocks only` | 492 | The blocks of the pair blocks and tail. | |
| `struct has module` | 486 | True when a block is `module ::`. | |

## 4. Names (lines 230-268)

| Function | Line | What it does | Notes |
|---|---|---|---|
| `struct name blocks` | 305 | Gives each block of a function its name. | |
| `struct known name` | 273 | The name when the program has it; else `?block <n>`, so the block moves alone. | |
| `struct header line` | 294 | The first line of a block that is not a comment and not blank. | |
| `struct header name` | 288 | The name the parser gives to that line. | |
| `struct decl name` | 281 | `fn ::` with `parse fn decl`, `op ::` with `parse op decl`, `arch ::` and `idem ::` as `fn ::`, a signature without `fn ::` with `parse bare decl`. | |
| `struct def name` | 278 | The name of a `FnDef`. | |

## 5. Uses (lines 268-340)

| Function | Line | What it does | Notes |
|---|---|---|---|
| `struct refs map` | 253 | For each function of the program, the names its body uses, in the order of the parser. | A name declared twice keeps the last; the file comes after its imports and the prelude. |
| `struct cases refs` | 246 | The names of the guards and bodies of the clauses. | |
| `struct guards refs` | 214 | The names of the conditions and bodies of the guards. | |
| `struct stmts refs` | 207 | The names of the statements of a block. | |
| `struct binds refs` | 218 | The names of `|| … -> x` bindings. | |
| `struct exprs refs` | 203 | The names of a list of expressions. | |
| `struct expr refs` | 222 | A call gives its name, a variable its name; every other expression the names of its parts. | A local variable named like a function of the file counts as a use. |
| `struct is lambda` | 325 | True for a function made from `(x => …)` (`__rg_lambda_…`). | |
| `struct uses` | 331 | The functions of the file a function uses, each once, in order; the uses of a `(x => …)` count as uses of the function that holds it; a call of itself is not a use. | |
| `struct edges` | 339 | The uses of each function of the file. | |

## 6. Order (lines 340-432)

| Function | Line | What it does | Notes |
|---|---|---|---|
| `struct order one` | 401 | Places a function not placed yet, marking it as being placed. | |
| `struct order new` | 392 | Orders its branches, then places it. | |
| `struct put in order` | 387 | Adds a function to the order. | |
| `struct free` | 381 | The uses not placed and not being placed (a use of one being placed is a cycle). | |
| `struct order kids` | 421 | The branches in turn; before branch i the shared functions branch i meets first. | |
| `struct walks` | 366 | The walk of each branch. | |
| `struct walk` | 360 | The functions a branch reaches, not placed and not being placed, in the order of a walk in depth that takes the uses in order. | An explicit stack: no deep recursion. |
| `struct owners` | 377 | For each function met: the first branch that meets it, and whether another branch meets it. | |
| `struct mark owners` | 370 | The same for one walk. | |
| `struct branches` | 412 | For each branch: its shared functions, then the branch. | |
| `struct order common` | 406 | Places the shared functions whose first branch is this one, in the order of its walk. | |
| `struct order rest` | 431 | Places, in the order of the file, the functions no root reached (they are only in cycles). | |
| `struct used` | 354 | The functions that another function of the file uses. | |
| `struct mark all` | 350 | Adds names to a set. | |
| `struct unused` | 344 | The roots: the functions no other function of the file uses, in the order of the file. | |
| `struct state order` | 427 | The order, first placed first. | |

## 7. Output (lines 432-end)

| Function | Line | What it does | Notes |
|---|---|---|---|
| `struct fn names` | 314 | The names of the functions of the file, each once, in the order of the file. | |
| `struct fn blocks` | 440 | The blocks of each function, in the order of the file. | |
| `struct fixed blocks` | 451 | The blocks that do not move. | |
| `struct ordered blocks` | 435 | The blocks of the functions in the order. | |
| `struct own set` | 321 | The set of the functions of the file. | |
| `struct proposal` | 481 | The blocks of the output for a text and its program: head, blocks that do not move, functions, tail. | |
| `struct proposal of` | 468 | Builds the map of uses of the program and takes the head of the file from the first block (a paragraph of comments followed by a blank line, `struct head split`). | |
| `struct proposal split` | 456 | Names, graph, roots, order, blocks. | |
| `struct non empty` | 445 | Drops empty blocks. | |
| `struct module in` | 495 | True when the text has `module ::` at column 0 outside a text. | |
| `struct print blocks` | 511 | Prints the blocks, one blank line between two. | One `echo` for each line: joining 10 000 lines with `str join` copies the text each time. |
| `struct print gap` | 500 | The blank line between two blocks. | |
| `struct print lines` | 504 | Prints lines. | |

79 functions.
