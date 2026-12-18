# back/lir/layout.ridgun: function reference

Source: `src/main/ridgun/lib/back/lir/layout.ridgun` (module `layout`), stage 9 of 08 step 4, written on os2/warp (ASSUMPTIONS A123). Not the layout of stage 1b (`layout.md`, `front/read/layout.ridgun`): this one lays out values in words. M becomes L by the kind of each piece alone: a variable is a slot (the parameters first, then each value a `Let` or a `Join` defines, in the order of the body); a `Join` is a `Block` its jumps leave, its code after it; a call of the function itself in the last place sets the parameters it changes and starts the `Repeat` the function is again; a function reached as a value gets its second entry (16 R8).

## Why
07 (stage 9) and 14 §4 to §6. Each piece of M asks how a value lies in memory of one description, `common/repr` (`Blocks`, ASSUMPTIONS A139), and what an entry takes of one table, `back/runtime/entries` (A141); no clause names a type or a built-in. A value of a constructor is a block of its header, the address of its name and its parts; one with no part is a block of the pool; `True` and `False` are the words the rows of the registry stand for. A choice on the constructor of a block reads its header once into a slot of its own and compares the place (bits 32 to 63). An operator on words writes the form its row gives (`op_fast`, A142): a sum and a difference test the signs for a fault of 63 bits, a product tests that both halves fit 31 bits; anything else calls the entry of its row, which makes a number block. A row that takes the rest of its operands takes one tuple, freed after the call. `Reuse` takes the block a value gave, or the block of a value with one holder after its parts are let go, asked at run time when the build does not know it; `Unpack` frees the block, gives it on, or asks the runtime (16 R4, R13). The pool holds each text, real, big `Int`, block of a constructor with no part and name of a constructor once, in the order first read. Then `read once` (16 R14): a `Fixed` load from a slot that holds an address and that the `Repeat` does not set stands before the `Repeat`, when it is in the straight start of the `Repeat` (A140; FINDINGS E315 says when it may move from under a test). Last, the slots are shared by their live ranges (07): the live slots flow backward (a `Leave` takes what is live after its block, an `Again` what is live at the start of its `Repeat`, found by rounds that only add slots), a slot set while another is live clashes with it, and each slot takes the least number its clashes do not have, of its kind; the parameters keep their places. On the test program of `run-lir.sh` the frame of `total` falls from 24 slots to 9.

Not chosen: a description of values in each back end (the fault of ADR-0032); a frame of slots passed to every call (16 R8: arguments by value); a closure that holds its arity in the code (the header has it, so `apply` needs no table).

## Measured
`tests/runtime/run-lir.sh` (TS-COMP-071). On the case of tensors of every rank stage 9 adds 0.8 s to the 4.1 s of stage 8 (FINDINGS E317).

| Function | File | Line | What it does |
|---|---|---|---|
| `CtorFact` | layout.ridgun | 28 | What layout reads of a constructor: the text of its name, its place among those of its type, its number of parts, and the word it is when its type is held as a word (`True`, `False`). |
| `PoolNeed` | layout.ridgun | 32 | What the pool needs: a text, a real, an `Int` outside a word, the block of a constructor with no part, the name of a constructor. |
| `PoolIndex` | layout.ridgun | 35 | The pool as it is made: its entries (last first) and the number of each by what it holds. |
| `LayEnv` | layout.ridgun | 39 | What layout reads beside the function: the constructors, the table of entries, the program, the pool. |
| `FnSlots` | layout.ridgun | 43 | What the words of one function read: its name, the slot of each variable, the label and the parameter slots of each join, the slots of its parameters, the type of each variable. |
| `to words` | layout.ridgun | 46 | ── The combiner (14 §5) ── |
| `laid function` | layout.ridgun | 53 | — |
| `slot row of` | layout.ridgun | 62 | — |
| `counted slot` | layout.ridgun | 67 | A variable of a counted type always holds the address of a block (`common/repr`: a counted value is a block; a value of the pool is one too). |
| `read once` | layout.ridgun | 78 | ── What cannot change is read once (16 R14) ── In each `Repeat`, a `Fixed` load from a slot that holds an address and that the `Repeat` does not set stands before the `Repeat`, when the slot it sets is set nowhere else in it. Only the loads of the straight start of the `Repeat` move, before its first statement that tests or leaves: those the first round surely does. A load under a test may read a part a value of another constructor does not have (ASSUMPTIONS A140). A load moved frees the loads from the slot it sets. |
| `once in` | layout.ridgun | 81 | — |
| `loads lifted` | layout.ridgun | 92 | — |
| `loads left` | layout.ridgun | 95 | — |
| `straight moved` | layout.ridgun | 99 | The loads moved out of the straight start, in order, and the statements left. |
| `straight kept` | layout.ridgun | 117 | — |
| `slots set` | layout.ridgun | 123 | Every slot a statement sets, each time it sets it. |
| `slot set at` | layout.ridgun | 126 | — |
| `first of words` | layout.ridgun | 134 | — |
| `second of words` | layout.ridgun | 137 | — |
| `again wrapped` | layout.ridgun | 141 | A function that calls itself in the last place is a `Repeat`: the call starts it again. |
| `self tail at` | layout.ridgun | 146 | — |
| `slots of` | layout.ridgun | 154 | ── The slots and the labels ── The parameters take the first slots; each variable a `Let` or a `Join` defines takes the next, in the order of the body; each join a label from 1 (0 is the `Repeat` of the function). |
| `slots count` | layout.ridgun | 163 | — |
| `slot row` | layout.ridgun | 166 | — |
| `defined at` | layout.ridgun | 170 | The variables a piece defines: the value of a `Let` that is read, the parameters of a `Join`. |
| `join at` | layout.ridgun | 177 | — |
| `join placed` | layout.ridgun | 182 | — |
| `slot at` | layout.ridgun | 185 | — |
| `join of` | layout.ridgun | 190 | — |
| `join label` | layout.ridgun | 195 | — |
| `node words` | layout.ridgun | 201 | ── The pieces (14 §4) ── The words of a piece of M, and the next slot no word of the function has taken: a step that needs a slot of its own for a word between two operations takes the next. |
| `first of join` | layout.ridgun | 217 | — |
| `second of join` | layout.ridgun | 220 | — |
| `target slot` | layout.ridgun | 224 | The slot of the value of a `Let`; none for a value nobody reads. |
| `jump words` | layout.ridgun | 229 | — |
| `tail words` | layout.ridgun | 237 | The last act: a call of the function itself sets the parameters it changes through slots of their own (an argument may read a parameter set before it) and starts again; an argument that is the parameter of its place is left as it is. Another call is the last. |
| `switch words` | layout.ridgun | 257 | ── A choice ── The cases tested in order, each an `If`; when none holds, the case for the rest, or a trap (M says the cases cover every value). A choice on the constructor of a block reads its header once, first, into a slot of its own, so `read once` can move that read. |
| `reads place` | layout.ridgun | 266 | Whether a case tests the constructor of a block: a constructor of a type not held as a word. |
| `block test` | layout.ridgun | 269 | — |
| `cased` | layout.ridgun | 274 | — |
| `case test` | layout.ridgun | 286 | The words a test needs before its `If`: a text, a real or a rank asked of the runtime, the length of a list read. |
| `case cond` | layout.ridgun | 299 | The condition of a case, on what its test read from slot `asked` on (`case test`); the place of a constructor of a block is in slot `place`. |
| `ctor cond` | layout.ridgun | 312 | A constructor held as a word is that word; one of a block is its place. |
| `rhs words` | layout.ridgun | 319 | ── A right side ── |
| `set to` | layout.ridgun | 342 | — |
| `entry words` | layout.ridgun | 349 | A call of an entry with the atoms given: when the entry takes the rest of its operands as one tuple, those after its others are made one, which is freed after the call (the entry only reads its operands); an operand not given is the `Int` 0. |
| `block words` | layout.ridgun | 361 | A block of the words given: taken, its header and the words at fixed places written, then each atom at its offset. |
| `fixed store` | layout.ridgun | 367 | — |
| `held slot` | layout.ridgun | 371 | The slot a value is made in: its own, or one of its own when nobody reads it. |
| `after held` | layout.ridgun | 375 | — |
| `make words` | layout.ridgun | 381 | A value of a constructor: the word of a type held as a word, the block of the pool for one with no part, else a block of its header, its name and its parts. |
| `ctor header` | layout.ridgun | 387 | — |
| `list words` | layout.ridgun | 391 | A list of the atoms: made with its length, then each element written at its place in the vector. |
| `part words` | layout.ridgun | 402 | Part k of a value: a word at its offset in the block of a constructor or a tuple; the first element of a list at the place its vector starts; the list after it, and a part of a tensor, asked of the runtime. |
| `hold of` | layout.ridgun | 410 | — |
| `axes words` | layout.ridgun | 416 | The axes of a tensor read or written, as one tuple: an index for an axis read at one place, for an axis kept its letter and its range, each `Int` -1 or unit when not written. |
| `max slot` | layout.ridgun | 423 | — |
| `first of axes` | layout.ridgun | 428 | — |
| `second of axes` | layout.ridgun | 431 | — |
| `third of axes` | layout.ridgun | 434 | — |
| `axes made` | layout.ridgun | 439 | Each axis as one word: an index as it is; a kept axis as a tuple of three made in a slot of its own. The words come last first. |
| `letter word` | layout.ridgun | 447 | — |
| `range words` | layout.ridgun | 451 | — |
| `words of atoms` | layout.ridgun | 455 | — |
| `arity of` | layout.ridgun | 459 | The number of parameters of function m. |
| `made words` | layout.ridgun | 467 | A tensor made: of its elements and its sizes, of zeros, or of one value, at the sizes given. |
| `dec words` | layout.ridgun | 481 | One holder less: of a value, or the block a value gave up (none when it had more holders). |
| `reuse words` | layout.ridgun | 490 | The block of a value at its last use written with a value of its size (16 R4, R13): the block a value gave up, or a new one when it gave none; the block of a value with one holder, its parts let go first, asked at run time when the build does not know it; then the header, the name and the parts. |
| `block taken` | layout.ridgun | 499 | — |
| `parts let go` | layout.ridgun | 509 | Each of the k parts of the block of a value loses its holder. The constructor of that value is not known (only its size, 16 R4), so a part that is a word is left by the entry, which counts blocks alone. |
| `unpack words` | layout.ridgun | 514 | A value at its last use gives up its block, its parts kept: freed; or given to the value made next; asked at run time when the build does not know it has one holder. |
| `prim words` | layout.ridgun | 524 | ── An operator on words ── The form its row gives, when every operand is an `Int` or every one a truth value; else the entry of its row. On `Int`s a fault of 63 bits, or a number block, takes the entry. |
| `target of` | layout.ridgun | 536 | — |
| `atom held` | layout.ridgun | 540 | — |
| `place type` | layout.ridgun | 547 | — |
| `variable types` | layout.ridgun | 554 | The type of each variable of a function: its parameters, the values of its `Let`s, the parameters of its joins. |
| `typed at` | layout.ridgun | 557 | — |
| `type of held` | layout.ridgun | 563 | — |
| `int words` | layout.ridgun | 568 | On two `Int`s both tagged: a sum, a difference, a product of halves of 31 bits, a comparison, `and`, `or`, `xor`; on one, `not`. Anything else takes the entry. |
| `halves fit` | layout.ridgun | 589 | Both halves within 31 bits: their product is within the 63 bits of a word. |
| `bool words` | layout.ridgun | 593 | On truth values (2 and 6): a comparison, `and`, `or`, `xor`, `not` of the words. |
| `order cond` | layout.ridgun | 608 | — |
| `operand of` | layout.ridgun | 620 | ── Atoms ── An `Int` within 63 bits is its tagged word; one outside, a text, a real and a value of a constructor with no part are runtime entries the pool; no value is unit. |
| `in a word` | layout.ridgun | 630 | — |
| `ctor entry` | layout.ridgun | 633 | — |
| `name entry` | layout.ridgun | 636 | — |
| `own entry` | layout.ridgun | 639 | — |
| `pool of` | layout.ridgun | 643 | ── The pool ── |
| `pool needs` | layout.ridgun | 646 | — |
| `rhs needs` | layout.ridgun | 656 | — |
| `atom needs` | layout.ridgun | 663 | — |
| `test needs` | layout.ridgun | 671 | — |
| `pool added` | layout.ridgun | 678 | — |
| `pool item` | layout.ridgun | 695 | — |
| `value entry` | layout.ridgun | 703 | ── The second entry of a function reached as a value (16 R8) ── A function value is called with itself, then the arguments its code still waits for. The second entry reads what the value took from around it, gives each counted part a holder of its own (every parameter of a function reached as a value is owned, 06 own step 2), and calls the function in the last place with those parts first. |
| `part held` | layout.ridgun | 711 | — |
| `valued fns` | layout.ridgun | 719 | The functions a function value is made of, each once with the number of values it takes from around it, in the order first made. |
| `fn named` | layout.ridgun | 725 | — |
| `closure made` | layout.ridgun | 730 | — |
| `name once` | layout.ridgun | 735 | — |
| `names kept` | layout.ridgun | 740 | — |
| `LiveAt` | layout.ridgun | 753 | What is live after the end of each block and at the start of each repeat, by label. |
| `Liveness` | layout.ridgun | 757 | The slots live at a point (those with True), the clashes found, and whether clashes are kept (not in the rounds that find what an `Again` takes). |
| `Paint` | layout.ridgun | 760 | The number each slot takes, and the kind of each number (True: an address). |
| `slots shared` | layout.ridgun | 762 | — |
| `slot count of` | layout.ridgun | 773 | — |
| `live slots` | layout.ridgun | 778 | — |
| `live slot` | layout.ridgun | 781 | — |
| `painted` | layout.ridgun | 786 | Slot k takes the least number no slot it clashes with has, of its own kind. |
| `taken by` | layout.ridgun | 792 | — |
| `least free` | layout.ridgun | 797 | — |
| `stmts back` | layout.ridgun | 804 | What is live before each statement, from what is live after it. |
| `stmt back` | layout.ridgun | 807 | — |
| `repeat back` | layout.ridgun | 828 | A repeat: what is live at its start, found by rounds from nothing until it stays the same; then one more walk keeps the clashes. |
| `live key` | layout.ridgun | 834 | The rounds only add slots, so the count of the live slots says when they stay the same. |
| `set back` | layout.ridgun | 837 | — |
| `result back` | layout.ridgun | 842 | — |
| `read back` | layout.ridgun | 846 | — |
| `slot read` | layout.ridgun | 849 | — |
| `live union` | layout.ridgun | 855 | — |
| `clashes of` | layout.ridgun | 859 | Slot k clashes with each of others but itself, when clashes are kept. |
| `clash both` | layout.ridgun | 864 | — |
