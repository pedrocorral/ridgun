# src/main/ridgun/lib/tools/structure.ridgun: function reference

Brought up to the source of ridgunc 1.1.68.59 on 2026-12-14 (08 step 1h, TASK-0185): the blocks are read from S. One row for each function, in source order, with the line of its `fn ::` line. The file is in the order `ridgunc struct` prints for it.

The file is `ridgunc struct <file>` (FR-TOOL-005): the text of the file with its functions in an order of definition, a function before every function that calls it. It reads and gives lines, which `ridgunc/main` prints (no stage prints, 02); it writes no file. It is the module `structure`; it imports common (`map`, `ast`, `id`, `span`, `diag`, `names`, `compose`, `builtins`) and front/read (`surface`, `compose`), as 02 lets a tool. `run cli struct` of `ridgunc/main.ridgun` calls `struct file blocks`, then, when the file reads, `struct proposal` with `program calls` (front/meaning/resolve) of the program `check` reads; `run cli struct part` calls `struct part seeds` and `struct part report` with `program fn order` and `program calls`.

Types: `StructBlock` (`Moves key lines`, `Stays lines`); `StructFile` (head, blocks, tail); `StructKind` (`UnitFn key`, `UnitClause`, `UnitOther`); `StructUnit` (kind, first and last byte, first line of the block, last line); `StructNote` (a comment: first byte, first and last line, column); `StructRange` (kind, first and last line); `StructCut` (the walk: the open block, the first line of the comments that wait, the ranges closed, the last line of the comments that wait); `StructState` (`StructState placed order-last-first`); `StructOwners` (`StructOwners first-branch shared`).

How it works: the file is read to S (`read surface`, front/read). Each item of S and each comment has a span; their lines cut the file into blocks: an item with the comments at the first column above it, an indented comment with the item above it, a clause at the first column with its signature, the paragraph of comments the file starts with as the head, the comments after the last item as the tail. No line is read for what it says: what a line holds is the item or the comment whose span takes it, and a line no span takes is blank. The calls come from the program `ridgunc check` reads (`program calls`, given by the driver); a signature meets its function by its key (`struct key`). The functions of the file and their uses make the graph; the roots are those no other function of the file uses. The order is built in depth from the roots: before each branch, the functions shared with a later branch; then the branch; then the function.

Up to 1.1.68.58 the file had a scanner of lines of its own (`struct split lines`, `struct scan`, `struct step char`, `struct text lines`, with `text after` of the old lexer to skip texts), a kind for each line (`struct text kind`, `line decl kind` of the old lexer), a grouping of lines (`struct place lines`, `struct group`, `struct head split`), a name for each block read by the old parser from its first line (`struct header name`, `parse fn decl`), its own copy of the calls of each function (`struct refs map`, now `program calls` of front/meaning, since a tool imports common and front/read only), and `struct swap` to print a key (now `written name of`, common/names, one home with what `ridgunc steps` printed with `steps spaced`). The decided differences of the output are in FR-TOOL-005, "Applied to the compiler (1.1.68.59)".

| Function | Line | What it does | Notes |
|---|---|---|---|
| `struct cut lines` | 66 | The walk of `struct lines of`. | |
| `struct lines of` | 75 | The lines of the text, without their breaks; a last line with no break is a line (`struct cut lines`, one walk over the bytes). | |
| `struct line at` | 79 | The line of a byte (`line and column`, common/span). | |
| `struct note of` | 84 | A comment of S on the lines: its first byte, its first and last line, its column. | |
| `struct key` | 94 | The key of a signature: its words, numbers and marks as written, made a key by `key of written` (common/names): the key the program the build reads gives the function. | The bridge between the blocks of S and the calls of the old tree, until 04 stage 3 gives each function its identity (ASSUMPTIONS A40). |
| `struct kind of` | 101 | What an item of S is to the blocks: a signature with its key, a clause, any other item (each kind of S listed). | |
| `struct unit of` | 110 | An item on the lines: its kind, its bytes, its first and its last line. | |
| `struct notes miss` | 113 | True when the next comment does not start on the line. | |
| `struct units miss` | 117 | True when the next item does not start on the line. | |
| `struct line free` | 122 | True when no comment and no item takes the line (`struct notes miss`, `struct units miss`): a line no span takes is blank. | |
| `struct head size` | 127 | The lines of the head: the run of comments the file starts with, when a free line follows it (FR-TOOL-005 rule 1). | |
| `struct head run` | 133 | The comments that start the lines 1, 2, … at the first column, one on each line. | |
| `struct range of` | 139 | The lines a block takes. | |
| `struct top of` | 142 | The first line of a block: the first comment waiting above its item, or the item. | |
| `struct opened` | 147 | An item opens its block; the comments waiting above it are its own. | |
| `struct is clause` | 150 | True for a clause written at the level of the file. | |
| `struct holds clauses` | 156 | True for the kinds a clause at the level of the file joins: a signature, a clause. | |
| `struct after open` | 161 | An item after an open block: a clause joins the block of its signature; any other item closes the block and opens its own. | |
| `struct take unit` | 166 | The next item, to the walk. | |
| `struct waiting` | 170 | The first line of the comments that wait for the next item. | |
| `struct note after` | 177 | A comment after an open block: inside its item it is the item's; at a column past the first it goes on the block above (layout: an indented line is part of the item above it), with the comments that wait; at the first column it waits for the next item. | |
| `struct take note` | 183 | The next comment, to the walk. | |
| `struct note from` | 187 | The first byte of a comment. | |
| `struct unit from` | 190 | The first byte of an item. | |
| `struct cut` | 194 | The walk over the items and the comments, in the order of their bytes. | One pass. |
| `struct block kind` | 202 | A range made a block: a function moves with its key; any other block stays. | |
| `struct take ranges` | 208 | The lines of each range, in one walk over the lines of the file. | Ranges in the order of the file, so the walk is linear. |
| `struct ranges` | 215 | The ranges of the blocks in the order of the file, the open one closed. | |
| `struct tail lines` | 220 | The comments that wait when no item follows: the tail. | |
| `struct cut file` | 225 | The file as its head, its blocks in the order of the file and its tail, from the items and comments of S. | |
| `struct is module` | 235 | True for `module ::` (each kind of S listed). | |
| `struct is signature` | 244 | True for a signature (each kind of S listed). | |
| `struct module faults` | 256 | A `module ::` after a function or after another `module ::`: a `Diag` at it (FR-TOOL-005 rule 2). One above every function is no fault. | |
| `struct file blocks` | 264 | The blocks of a file read to S as the file of number 1, with the diagnostics of the reading and of its modules: the first stage of `ridgunc struct`. A file that does not read is not ordered: `ridgunc/main` prints the diagnostics, status 1. | |
| `struct own set` | 267 | The set of the functions of the file. | |
| `struct is lambda` | 271 | True for a function made from `(x => …)` (`__rg_lambda_…`). | |
| `struct uses` | 277 | The functions of the file a function uses, each once, in order; the uses of a `(x => …)` count as uses of the function that holds it; a call of itself is not a use. | |
| `struct edges` | 285 | The uses of each function of the file. | |
| `struct mark all` | 290 | Adds names to a set. | |
| `struct known name` | 294 | The name when the program has it; else `?block <n>`, so the block moves alone. | |
| `struct name blocks` | 300 | A block whose key the program does not have gets a name of its own (`struct known name`), so it moves alone. | |
| `struct fn names` | 306 | The names of the functions of the file, each once, in the order of the file. | |
| `struct unused` | 313 | The roots: the functions no other function of the file uses, in the order of the file. | |
| `struct used` | 319 | The functions that another function of the file uses. | |
| `struct walk` | 325 | The functions a branch reaches, not placed and not being placed, in the order of a walk in depth that takes the uses in order. | An explicit stack: no deep recursion. |
| `struct walks` | 331 | The walk of each branch. | |
| `struct mark owners` | 335 | The same for one walk. | |
| `struct owners` | 342 | For each function met: the first branch that meets it, and whether another branch meets it. | |
| `struct free` | 346 | The uses not placed and not being placed (a use of one being placed is a cycle). | |
| `struct put in order` | 352 | Adds a function to the order. | |
| `struct order new` | 357 | Orders its branches, then places it. | |
| `struct order one` | 364 | Places a function not placed yet, marking it as being placed. | |
| `struct order common` | 369 | Places the shared functions whose first branch is this one, in the order of its walk. | |
| `struct branches` | 375 | For each branch: its shared functions, then the branch. | |
| `struct order kids` | 384 | The branches in turn; before branch i the shared functions branch i meets first. | |
| `struct state order` | 390 | The order, first placed first. | |
| `struct order rest` | 394 | Places, in the order of the file, the functions no root reached (they are only in cycles). | |
| `struct block lines` | 399 | The lines of the blocks, one blank line between two; `ridgunc/main` prints them, one `echo` for each line (joining 10 000 lines with `str join` copies the text each time). | |
| `struct non empty` | 404 | Drops empty blocks. | |
| `struct fixed blocks` | 410 | The blocks that do not move. | |
| `struct ordered blocks` | 415 | The blocks of the functions in the order. | |
| `struct fn blocks` | 420 | The blocks of each function, in the order of the file. | |
| `struct proposal` | 428 | The lines of the output: head, blocks that do not move, functions in the order of definition of the calls `program calls` gives, tail; one blank line between two blocks. | |
| `struct program names` | 441 | The functions of the program, each once, in its order, without the bodies of `(x => …)`. | |
| `struct in part` | 447 | True when the name is the prefix, or the prefix and `_`. | `fuse` takes `fuse_loop`, not `fused`. |
| `struct seed` | 451 | The set of the functions named by the prefix. | |
| `struct pick` | 458 | The names of a list in a set (or not in it), in their order. | |
| `struct texts blocks` | 465 | The blocks of each text of the program, read as the files of number 1, 2, … (`--part`). | |
| `struct add caller` | 469 | Adds a caller to each function it calls. | |
| `struct callers` | 474 | The edges turned round: who calls each function. | The callers stand last first; `struct interface lines` turns them. |
| `struct joiners` | 479 | The functions out of the part that something calls and only the part calls. | A function nothing calls does not join. Whether every caller is in the part is `all names in` of names.ridgun; up to 1.1.50 the file had its own copy, `struct all in` (ADR-0018 note of 1.1.51). |
| `struct grow` | 487 | Adds the joiners again and again until none is left. | Two helpers that call each other and only the part calls do not join: each has a caller out of the part. |
| `struct line counts` | 493 | The lines of the blocks of each function. | |
| `struct file counts` | 498 | The lines of the functions of each file, added. | |
| `struct outside` | 503 | The names that are not in the part. | |
| `struct with outside` | 507 | The interface: functions of the part that a function out of it calls. | |
| `struct mark outside` | 513 | The functions out of the part that the part calls. | |
| `struct sum lines` | 517 | The lines of a list of functions. | |
| `struct count outside` | 522 | The pairs (function, function out of the part) of a graph: the calls in or out. | |
| `struct interface lines` | 526 | One line for each function of the interface, with its callers. | |
| `struct indented lines` | 531 | One line for each name, indented. | |
| `struct part lines` | 538 | The lines of the measures of the part: the functions of the program and their calls, given by the driver; the lines of a function are those of its blocks in its file. | |
| `struct part report` | 554 | The measures of the part with the diagnostics of reading the files of the program; one that does not read stops the command (status 1). | |
| `struct part seeds` | 557 | The functions named by the prefix, in the order of the program; empty: the command stops with status 1. | |

Tests: tests/runtime/run-struct.sh (the fixture, the compiler, the errors, `--part`, the unit checks of the blocks on both targets and their growth); src/test/ridgun/test structure.ridgun (e1–e13).
