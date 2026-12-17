# src/main/ridgun/lib/tools/structure.ridgun: function reference

Brought up to the source of ridgunc 1.1.68.155 on 2026-12-17 (08 step 4, TASK-0194): the calls come from N by the place of the signature (ASSUMPTIONS A40). Up to 1.1.68.154 they came from `program calls` of the old reader, by a key of the words (`struct key`, `key of written`). One row for each function, in source order, with the line of its `fn ::` line. The file is in the order `ridgunc struct` prints for it.

The file is `ridgunc struct <file>` (FR-TOOL-005): the text of the file with its functions in an order of definition, a function before every function that calls it. It reads and gives lines, which `ridgunc/main` prints (no stage prints, 02); it writes no file. It is the module `structure`; it imports common (`map`, `ast`, `id`, `span`, `diag`, `names`, `compose`, `builtins`) and front/read (`surface`, `compose`), as 02 lets a tool. `run cli struct` of `ridgunc/main.ridgun` calls `struct file blocks`, then, when the file reads, `struct proposal` with the calls of the program read by stages 1 to 4 (`read by stages`, driver/pipeline; `struct calls of`, ridgunc/main); `run cli struct part` calls `struct part seeds` and `struct part report` with the same calls.

Types: `StructCalls` (the functions of the program in the order of N, the words of each, the places each names, all by the place of the first signature; and the function of each signature by its place, so that a function declared twice moves as one, FINDINGS E261); `StructBlock` (`Moves place lines`, `Stays lines`); `StructFile` (head, blocks, tail); `StructKind` (`UnitFn place`, `UnitClause`, `UnitOther`); `StructUnit` (kind, first and last byte, first line of the block, last line); `StructNote` (a comment: first byte, first and last line, column); `StructRange` (kind, first and last line); `StructCut` (the walk: the open block, the first line of the comments that wait, the ranges closed, the last line of the comments that wait); `StructState` (`StructState placed order-last-first`); `StructOwners` (`StructOwners first-branch shared`).

How it works: the file is read to S (`read surface`, front/read). Each item of S and each comment has a span; their lines cut the file into blocks: an item with the comments at the first column above it, an indented comment with the item above it, a clause at the first column with its signature, the paragraph of comments the file starts with as the head, the comments after the last item as the tail. No line is read for what it says: what a line holds is the item or the comment whose span takes it, and a line no span takes is blank. The calls come from N, the program of stage 4 (ASSUMPTIONS A40): each function of N by the place of its signature (`place key` of `decl_span`), with its words and the places of the functions its body names (`n named`, front/meaning/core); a signature of the file meets its function by that place, so two functions of the same words in two modules, or a word with `_` in it, are never mixed. The functions of the file and their uses make the graph; the roots are those no other function of the file uses. The order is built in depth from the roots: before each branch, the functions shared with a later branch; then the branch; then the function.

Up to 1.1.68.58 the file had a scanner of lines of its own (`struct split lines`, `struct scan`, `struct step char`, `struct text lines`, with `text after` of the old lexer to skip texts), a kind for each line (`struct text kind`, `line decl kind` of the old lexer), a grouping of lines (`struct place lines`, `struct group`, `struct head split`), a name for each block read by the old parser from its first line (`struct header name`, `parse fn decl`), its own copy of the calls of each function (`struct refs map`, then `program calls` of front/meaning up to 1.1.68.154, now the calls of N given by the driver), and `struct swap` to print a key (then `written name of`, common/names; now the words of the declaration, `slot words`). The decided differences of the output are in FR-TOOL-005, "Applied to the compiler (1.1.68.59)".

| Function | Line | What it does | Notes |
|---|---|---|---|
| `struct cut lines` | 71 | The walk of `struct lines of`. |  |
| `struct lines of` | 80 | The lines of the text, without their breaks; a last line with no break is a line (`struct cut lines`, one walk over the bytes). |  |
| `struct line at` | 84 | The line of a byte (`line and column`, common/span). |  |
| `struct note of` | 89 | A comment of S on the lines: its first byte, its first and last line, its column. |  |
| `struct kind of` | 94 | What an item of S is to the blocks: a signature with its place (`place key` of its span, common/span), a clause, any other item (each kind of S listed). |  |
| `struct unit of` | 103 | An item on the lines: its kind, its bytes, its first and its last line. |  |
| `struct notes miss` | 106 | True when the next comment does not start on the line. |  |
| `struct units miss` | 110 | True when the next item does not start on the line. |  |
| `struct line free` | 115 | True when no comment and no item takes the line (`struct notes miss`, `struct units miss`): a line no span takes is blank. |  |
| `struct head size` | 120 | The lines of the head: the run of comments the file starts with, when a free line follows it (FR-TOOL-005 rule 1). |  |
| `struct head run` | 126 | The comments that start the lines 1, 2, … at the first column, one on each line. |  |
| `struct range of` | 132 | The lines a block takes. |  |
| `struct top of` | 135 | The first line of a block: the first comment waiting above its item, or the item. |  |
| `struct opened` | 140 | An item opens its block; the comments waiting above it are its own. |  |
| `struct is clause` | 143 | True for a clause written at the level of the file. |  |
| `struct holds clauses` | 149 | True for the kinds a clause at the level of the file joins: a signature, a clause. |  |
| `struct after open` | 154 | An item after an open block: a clause joins the block of its signature; any other item closes the block and opens its own. |  |
| `struct take unit` | 159 | The next item, to the walk. |  |
| `struct waiting` | 163 | The first line of the comments that wait for the next item. |  |
| `struct note after` | 170 | A comment after an open block: inside its item it is the item's; at a column past the first it goes on the block above (layout: an indented line is part of the item above it), with the comments that wait; at the first column it waits for the next item. |  |
| `struct take note` | 176 | The next comment, to the walk. |  |
| `struct note from` | 180 | The first byte of a comment. |  |
| `struct unit from` | 183 | The first byte of an item. |  |
| `struct cut` | 187 | The walk over the items and the comments, in the order of their bytes. | One pass. |
| `struct block kind` | 195 | A range made a block: a function moves with the place of its signature; any other block stays. |  |
| `struct take ranges` | 201 | The lines of each range, in one walk over the lines of the file. | Ranges in the order of the file, so the walk is linear. |
| `struct ranges` | 208 | The ranges of the blocks in the order of the file, the open one closed. |  |
| `struct tail lines` | 213 | The comments that wait when no item follows: the tail. |  |
| `struct cut file` | 218 | The file as its head, its blocks in the order of the file and its tail, from the items and comments of S. |  |
| `struct is module` | 228 | True for `module ::` (each kind of S listed). |  |
| `struct is signature` | 237 | True for a signature (each kind of S listed). |  |
| `struct module faults` | 249 | A `module ::` after a function or after another `module ::`: a `Diag` at it (FR-TOOL-005 rule 2). One above every function is no fault. |  |
| `struct file blocks` | 257 | The blocks of a file read to S as the file of number 1, with the diagnostics of the reading and of its modules: the first stage of `ridgunc struct`. A file that does not read is not ordered: `ridgunc/main` prints the diagnostics, status 1. |  |
| `struct own set` | 260 | The set of the places of the functions of the file. |  |
| `struct named of` | 266 | The places a function names, in the order of its body (`calls_named`); none for a place the program does not have. |  |
| `struct uses` | 274 | The functions of the file a function uses, each once, in order; a call of itself is not a use. A `(x => …)` is no function in N: what it names, the function that holds it names. |  |
| `struct edges` | 281 | The uses of each function of the file. |  |
| `struct mark all` | 286 | Adds places to a set. |  |
| `struct fn names` | 291 | The places of the functions of the file, each once, in the order of the file. |  |
| `struct unused` | 298 | The roots: the functions no other function of the file uses, in the order of the file. |  |
| `struct out of` | 304 | The places a place points to in a graph; none when it has no row. |  |
| `struct used` | 309 | The functions that another function of the file uses. |  |
| `struct walk` | 315 | The functions a branch reaches, not placed and not being placed, in the order of a walk in depth that takes the uses in order. | An explicit stack: no deep recursion. |
| `struct walks` | 321 | The walk of each branch. |  |
| `struct mark owners` | 325 | The same for one walk. |  |
| `struct owners` | 330 | For each function met: the first branch that meets it, and whether another branch meets it. |  |
| `struct free` | 336 | The uses not placed and not being placed (a use of one being placed is a cycle). |  |
| `struct put in order` | 342 | Adds a function to the order. |  |
| `struct order new` | 347 | Orders its branches, then places it. |  |
| `struct order one` | 354 | Places a function not placed yet, marking it as being placed. |  |
| `struct first of common` | 360 | True when branch i is the first that meets a function another branch meets too. |  |
| `struct met first by` | 363 | True when the first branch that met the function is i. |  |
| `struct order common` | 368 | Places the shared functions whose first branch is this one, in the order of its walk. |  |
| `struct branches` | 372 | For each branch: its shared functions, then the branch. |  |
| `struct order kids` | 383 | The branches in turn; before branch i the shared functions branch i meets first. |  |
| `struct state order` | 389 | The order, first placed first. |  |
| `struct order rest` | 393 | Places, in the order of the file, the functions no root reached (they are only in cycles). |  |
| `struct block lines` | 396 | The lines of the blocks, one blank line between two; `ridgunc/main` prints them, one `echo` for each line (joining 10 000 lines with `str join` copies the text each time). |  |
| `struct non empty` | 401 | Drops empty blocks. |  |
| `struct fixed blocks` | 409 | The blocks that do not move. |  |
| `struct ordered blocks` | 414 | The blocks of the functions in the order. |  |
| `struct fn blocks` | 421 | The blocks of each function, in the order of the file. |  |
| `struct block at` | 427 | A block of a function, by the place of its function: the place of its first signature (`calls_at`). | 1.1.68.156, FINDINGS E261 |
| `struct proposal` | 435 | The lines of the output: head, blocks that do not move, functions in the order of definition of the calls N gives (`StructCalls`), tail; one blank line between two blocks. |  |
| `struct program names` | 448 | The functions of the program, each once, in its order. |  |
| `struct name of` | 455 | The words of the function at a place, as written, joined by spaces. |  |
| `struct in part` | 461 | True when the words are the prefix, or the prefix and a space. | `fuse` takes `fuse loop`, not `fused`. |
| `struct seed` | 464 | The set of the functions named by the prefix. |  |
| `struct pick` | 471 | The places of a list in a set (or not in it), in their order. |  |
| `struct texts blocks` | 478 | The blocks of each text of the program, each read as the file of its number, the numbers of the files N read (`--part`). |  |
| `struct add caller` | 482 | Adds a caller to each function it calls. |  |
| `struct callers` | 487 | The edges turned round: who calls each function. | The callers stand last first; `struct interface lines` turns them. |
| `struct joiners` | 492 | The functions out of the part that something calls and only the part calls. | A function nothing calls does not join. Whether every caller is in the part is `all names in` of names.ridgun; up to 1.1.50 the file had its own copy, `struct all in` (ADR-0018 note of 1.1.51). |
| `struct grow` | 500 | Adds the joiners again and again until none is left. | Two helpers that call each other and only the part calls do not join: each has a caller out of the part. |
| `struct line counts` | 506 | The lines of the blocks of each function. |  |
| `struct count at` | 512 | The lines counted for a function so far; none before its first block. |  |
| `struct file counts` | 517 | The lines of the functions of each file, added. |  |
| `struct outside` | 522 | The places that are not in the part. |  |
| `struct with outside` | 526 | The interface: functions of the part that a function out of it calls. |  |
| `struct mark outside` | 532 | The functions out of the part that the part calls. |  |
| `struct sum lines` | 536 | The lines of a list of functions. |  |
| `struct count outside` | 541 | The pairs (function, function out of the part) of a graph: the calls in or out. |  |
| `struct interface lines` | 545 | One line for each function of the interface, with its callers. |  |
| `struct indented lines` | 550 | One line for each function, indented, with its words. |  |
| `struct part lines` | 556 | The lines of the measures of the part: the functions of the program and their calls, from N (`StructCalls`); the lines of a function are those of its blocks in its file. |  |
| `struct part report` | 572 | The measures of the part with the diagnostics of reading the files of the program; one that does not read stops the command (status 1). |  |
| `struct part seeds` | 575 | The functions named by the prefix, in the order of the program; empty: the command stops with status 1. |  |

Tests: tests/runtime/run-struct.sh (the fixture, the compiler, the errors, `--part`, the unit checks of the blocks on both targets and their growth); src/test/ridgun/test structure.ridgun (e1–e13).
