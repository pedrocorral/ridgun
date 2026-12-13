# src/main/ridgun/lib/tools/structure.ridgun: function reference

Written with the source on 2026-11-30 (ridgunc 1.0.100); line numbers taken again and section 8 added with 1.1.16. One row for each function, in source order, with the line of its `fn ::` line in 1.1.51.

The file is `ridgunc struct <file>` (FR-TOOL-005): the text of the file with its functions in an order of definition, a function before every function that calls it. It reads and gives lines, which `ridgunc/main` prints (no stage prints, 02); it writes no file. It is the module `structure`; it imports `ast`, `lexer`, `parser` and `names`. Up to 1.1.22 it was in the fixed list `is core compiler mod` and shared the namespace of the root; ADR-0027 ended the list in 1.1.23. `run cli struct` of `ridgunc/main.ridgun` calls `struct bad module`, `struct proposal` and `struct block lines`; `run cli struct part` calls `struct part seeds` and `struct part report` (section 8).

Types: `StructRaw` (`StructRaw text starts-inside-a-text`); `StructLine` (`StructLine text kind`: 0 blank, 1 comment at column 0, 2 start of a function, 3 start of another declaration, 4 `module ::`, 5 any other line); `StructPlaced` (`StructPlaced text kind place`: 0 in the block above, 1 with the next declaration, 2 in the tail); `StructBlock` (`StructBlock kind name lines`); `StructState` (`StructState placed order-last-first`); `StructOwners` (`StructOwners first-branch shared`).

How it works: the text is cut into lines, each marked when it starts inside `"…"` or `'…'`; the lines get a kind and a place, and are grouped into blocks. The program (the file, its imports, the prelude) is parsed as `ridgunc check` parses it; for each function of the program, the names its body uses, in the order of the parser. The functions of the file and their uses make the graph; the roots are those no other function of the file uses. The order is built in depth from the roots: before each branch, the functions shared with a later branch; then the branch; then the function. Character codes: 9 tab, 10 newline, 13 carriage return, 32 space, 33 `!`, 34 `"`, 39 `'`, 45 `-`, 60 `<`, 61 `=`, 62 `>`, 65 to 90 capitals, 92 `\`.

## 1. Lines

| Function | Line | What it does | Notes |
|---|---|---|---|
| `struct split lines` | 131 | Cuts the text into lines, each with whether it starts inside a text. | |
| `struct scan` | 124 | Loop over the characters, with the state: code, or in a comment. | Tail calls only. |
| `struct last line` | 97 | Adds the last line when the text does not end with a newline, and gives the lines in order. | |
| `struct step char` | 115 | One character: a newline ends a line; a quote jumps to the end of its text (`text after`, lexer: escapes and `{code "with quotes"}` in `"…"`, none in `'…'`); `--` starts a comment. | Up to 1.1.37 a scan of its own read the texts, and a `"` in the code of a text ended it (FINDINGS E25). |
| `struct new line` | 103 | Starts the next line, in code: a comment ends with its line. | |
| `struct text lines` | 109 | The lines a text covers: each newline in it ends a line, and the next line starts inside the text (kind 5, `struct line of raw`). | Tail call. |

## 2. Kinds

| Function | Line | What it does | Notes |
|---|---|---|---|
| `struct classify` | 94 | Gives each line its kind. | |
| `struct line of raw` | 88 | A line that starts inside a text is kind 5. | |
| `struct text kind` | 71 | The kind of a line from its text: blank, indented, comment at column 0, `module `, start of a function, start of another declaration, signature without `fn ::`, other. | |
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

## 3. Blocks

| Function | Line | What it does | Notes |
|---|---|---|---|
| `struct places` | 54 | Gives each line its place. | |
| `struct place lines` | 43 | From the last line to the first: a blank line or a comment at column 0 goes with what follows it (a declaration: 1; the end: 2; an indented line: 0). | |
| `struct place of next` | 37 | The place from what follows. | |
| `struct group` | 256 | Groups the lines into blocks: a start closes the open block and opens one with the lines waiting for it; the tail is kept apart. Gives the blocks and the tail. | |
| `struct close` | 248 | Closes the open block, without blank lines at its ends. Lines that wait for a declaration when none comes make a block that does not move. | |
| `struct trim` | 178 | A list of lines without the blank lines at both ends. | |
| `struct drop blank` | 171 | Drops the blank lines at the start. | |
| `struct head split` | 269 | Splits the first block when the comments are followed by a blank line. | |
| `struct comment run` | 275 | The number of comment lines at the start. | |
| `struct next is blank` | 265 | True when the first line is blank. | |
| `struct blocks only` | 429 | The blocks of the pair blocks and tail. | |
| `struct module misplaced` | 435 | True when a block `module ::` comes after a function or after another `module ::` (1.1.16; before, any `module ::` was refused). | One `module ::` above every function stays among the fixed blocks, above them all. |

## 4. Names

| Function | Line | What it does | Notes |
|---|---|---|---|
| `struct name blocks` | 213 | Gives each block of a function its name. | |
| `struct known name` | 181 | The name when the program has it; else `?block <n>`, so the block moves alone. | |
| `struct header line` | 202 | The first line of a block that is not a comment and not blank. | |
| `struct header name` | 196 | The name the parser gives to that line. | |
| `struct decl name` | 189 | `fn ::` with `parse fn decl`, `op ::` with `parse op decl`, `arch ::` and `idem ::` as `fn ::`, a signature without `fn ::` with `parse bare decl`. | |
| `struct def name` | 186 | The name of a `FnDef`. | |

## 5. Uses

| Function | Line | What it does | Notes |
|---|---|---|---|
| `struct refs map` | 167 | For each function of the program, the names its body uses, in the order of the parser. | A name declared twice keeps the last; the file comes after its imports and the prelude. |
| `struct cases refs` | 140 | The names a function names in a call or as a value, in the order of its body: the references of the one walk of the program (`expr refs`, `guard refs list`, `pat refs list` of the parser, every node with its places and alternatives), less the names the function binds. Up to 1.1.36 a walk of its own missed `EAt`, `ESpine`, `EAlts`, and counted a local named like a function as a use (FINDINGS E27). | |
| `struct case refs list` | 146 | The references of the patterns, guards and body of each clause. | |
| `struct bound set` | 151 | The names the references bind (`b:`), as a set (`name set add` of names.ridgun). | |
| `struct ref names` | 158 | The names of the references of one kind, in their order. | |
| `struct is lambda` | 223 | True for a function made from `(x => …)` (`__rg_lambda_…`). | |
| `struct uses` | 229 | The functions of the file a function uses, each once, in order; the uses of a `(x => …)` count as uses of the function that holds it; a call of itself is not a use. | |
| `struct edges` | 237 | The uses of each function of the file. | |

## 6. Order

| Function | Line | What it does | Notes |
|---|---|---|---|
| `struct order one` | 344 | Places a function not placed yet, marking it as being placed. | |
| `struct order new` | 335 | Orders its branches, then places it. | |
| `struct put in order` | 330 | Adds a function to the order. | |
| `struct free` | 324 | The uses not placed and not being placed (a use of one being placed is a cycle). | |
| `struct order kids` | 364 | The branches in turn; before branch i the shared functions branch i meets first. | |
| `struct walks` | 309 | The walk of each branch. | |
| `struct walk` | 303 | The functions a branch reaches, not placed and not being placed, in the order of a walk in depth that takes the uses in order. | An explicit stack: no deep recursion. |
| `struct owners` | 320 | For each function met: the first branch that meets it, and whether another branch meets it. | |
| `struct mark owners` | 313 | The same for one walk. | |
| `struct branches` | 355 | For each branch: its shared functions, then the branch. | |
| `struct order common` | 349 | Places the shared functions whose first branch is this one, in the order of its walk. | |
| `struct order rest` | 374 | Places, in the order of the file, the functions no root reached (they are only in cycles). | |
| `struct used` | 297 | The functions that another function of the file uses. | |
| `struct mark all` | 242 | Adds names to a set. | |
| `struct unused` | 291 | The roots: the functions no other function of the file uses, in the order of the file. | |
| `struct state order` | 370 | The order, first placed first. | |

## 7. Output

| Function | Line | What it does | Notes |
|---|---|---|---|
| `struct fn names` | 284 | The names of the functions of the file, each once, in the order of the file. | |
| `struct fn blocks` | 383 | The blocks of each function, in the order of the file. | |
| `struct fixed blocks` | 394 | The blocks that do not move. | |
| `struct ordered blocks` | 378 | The blocks of the functions in the order. | |
| `struct own set` | 219 | The set of the functions of the file. | |
| `struct proposal` | 424 | The blocks of the output for a text and its program: head, blocks that do not move, functions, tail. | |
| `struct proposal of` | 411 | Builds the map of uses of the program and takes the head of the file from the first block (a paragraph of comments followed by a blank line, `struct head split`). | |
| `struct proposal split` | 399 | Names, graph, roots, order, blocks. | |
| `struct non empty` | 388 | Drops empty blocks. | |
| `struct bad module` | 441 | True when the text has a `module ::` (at column 0 outside a text) that a function could be moved across (`struct module misplaced`). | Called `struct module in` before 1.1.16. |
| `struct block lines` | 445 | The lines of the blocks, one blank line between two; `ridgunc/main` prints them, one `echo` for each line (joining 10 000 lines with `str join` copies the text each time). | |

## 8. Measures of a part (1.1.16, FR-TOOL-005 rule 6)

`ridgunc struct <file> --part <prefix>`. The graph is that of section 5, over every function of the program, not only those of the file. The lines come from the blocks of the whole text of the program (sections 1-4).

| Function | Line | What it does | Notes |
|---|---|---|---|
| `struct program names` | 468 | The functions of the program, each once, in its order, without the bodies of `(x => …)`. | |
| `struct swap from` | 491 | Loop of `struct swap`. | |
| `struct swap` | 499 | A text with one character written as another. | The parser joins the words of a name with `_`; the prefix is read and the names are printed with spaces. No function of the compiler has `_` inside a word. |
| `struct in part` | 481 | True when the name is the prefix, or the prefix and `_`. | `fuse` takes `fuse_loop`, not `fused`. |
| `struct seed` | 485 | The set of the functions named by the prefix. | |
| `struct pick` | 475 | The names of a list in a set (or not in it), in their order. | |
| `struct part seeds` | 502 | The functions named by the prefix, in the order of the program; empty: the command stops with status 1. | |
| `struct add caller` | 507 | Adds a caller to each function it calls. | |
| `struct callers` | 512 | The edges turned round: who calls each function. | The callers stand last first; `struct interface lines` turns them. |
| `struct joiners` | 518 | The functions out of the part that something calls and only the part calls. | A function nothing calls does not join. Whether every caller is in the part is `all names in` of names.ridgun; up to 1.1.50 the file had its own copy, `struct all in` (ADR-0018 note of 1.1.51). |
| `struct grow` | 526 | Adds the joiners again and again until none is left. | Two helpers that call each other and only the part calls do not join: each has a caller out of the part. |
| `struct line counts` | 532 | The lines of the blocks of each function. | |
| `struct sum lines` | 552 | The lines of a list of functions. | |
| `struct outside` | 538 | The names that are not in the part. | |
| `struct count outside` | 557 | The pairs (function, function out of the part) of a graph: the calls in or out. | |
| `struct mark outside` | 548 | The functions out of the part that the part calls. | |
| `struct with outside` | 542 | The interface: functions of the part that a function out of it calls. | |
| `struct interface lines` | 547 | One line for each function of the interface, with its callers. | |
| `struct indented lines` | 552 | One line for each name, indented. | |
| `struct part report` | 557 | Builds the graph, the part and the measures, and gives their lines (FR-TOOL-005 rule 6); `ridgunc/main` prints them. | |

99 functions.
