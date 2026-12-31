# back/lir/layout.ridgun: function reference

Source: `src/main/ridgun/lib/back/lir/layout.ridgun` (module `layout`), stage 9 of 08 step 4, written on os2/warp (ASSUMPTIONS A123). Not the layout of stage 1b (`layout.md`, `front/read/layout.ridgun`): this one lays out values in words. M becomes L by the kind of each piece alone: a variable is a slot (the parameters first, then each value a `Let` or a `Join` defines, in the order of the body); a `Join` is a `Block` its jumps leave, its code after it; a call of the function itself in the last place sets the parameters it changes and starts the `Repeat` the function is again; a function reached as a value gets its second entry (16 R8).

## Why
07 (stage 9) and 14 §4 to §6. Each piece of M asks how a value lies in memory of one description, `common/repr` (`Blocks`, ASSUMPTIONS A139), and what an entry takes of one table, `back/runtime/entries` (A141); no clause names a type or a built-in. A value of a constructor is a block of its header, the address of its name and its parts; one with no part is a block of the pool; `True` and `False` are the words the rows of the registry stand for. A choice on the constructor of a block reads its header once into a slot of its own and compares the place (bits 32 to 63). An operator on words writes the form its row gives (`op_fast`, A142): a sum and a difference test the signs for a fault of 63 bits, a product tests that both halves fit 31 bits; anything else calls the entry of its row, which makes a number block. A row that takes the rest of its operands takes one tuple, freed after the call. `Reuse` takes the block a value gave, or the block of a value with one holder after its parts are let go, asked at run time when the build does not know it; `Unpack` frees the block, gives it on, or asks the runtime (16 R4, R13). The pool holds each text, real, big `Int`, block of a constructor with no part and name of a constructor once, in the order first read. Then `read once` (16 R14): a `Fixed` load from a slot that holds an address and that the `Repeat` does not set stands before the `Repeat`, when it is in the straight start of the `Repeat` (A140; FINDINGS E315 says when it may move from under a test). Last, the slots are shared by their live ranges (07): the live slots flow backward (a `Leave` takes what is live after its block, an `Again` what is live at the start of its `Repeat`, found by rounds that only add slots), a slot set while another is live clashes with it, and each slot takes the least number its clashes do not have, of its kind; the parameters keep their places. On the test program of `run-lir.sh` the frame of `total` falls from 24 slots to 9.

Not chosen: a description of values in each back end (the fault of ADR-0032); a frame of slots passed to every call (16 R8: arguments by value); a closure that holds its arity in the code (the header has it, so `apply` needs no table).

**Why the two ends of a part are read where the range lies (16 R15).** The thread of a range asks for a part and is told whether it has one; the first place of the part and its end are then two words of the range that only this thread writes. As entries they were two calls for each part, four parts for a range of eight pieces. `part first` and `part end` are rows that say at which word their number lies (`row number at`), and the layout reads it there and makes it an `Int`. The two places are said once, in common/repr, and the runtime writes the words by the same numbers (core/repr.ll). Not chosen: the two ends given back by `part taken`, a tuple for each part.

**Why `told` is a word the code reads (16 R15).** Before each piece a thread asks whether somebody would take some: whether a processor is free, or, in a part of a range on offer, whether a worker asks. As an entry of the runtime the question cost a call, two stores of the frame and a return at every piece, as much as a cheap piece itself. The row is carried as `ToldAt`: its operand is where the word lies, given once by the runtime (`free word`, `asked word`) as an Int whose bits are the address and 1, and the layout writes the word and its test (`word told`), one load and one comparison in the code of every generator. The word is written by other threads at any moment, so it is read as `Shared` (E956): in its place, as many times as the program asks. One question for both words is one round for both passes over a range (`places`, the prelude). Not chosen: a row for each word, with the place of the word in its data (two rounds, or a choice inside one, for the same places); the entry kept beside the word (two homes for one rule, law 7). The address of the record of the calling thread (`RecordHere`: `mov rax, fs:[336]` by the encoder, a load from `addrspace(257)` by LLVM, `rg_wasm_record` on wasm32) stays, for the word of the features of the processor. The case `cheap_parallel_pieces_cost_what_map_costs_at_two_sizes` bounds `||map` of one addition by `map` and by four times its size.

**Why a place is laid by the levels of its loop, and a read stands where nothing moves it (16 R14, the design session's order of 2026-12-21).** The place of an element at axes is its first element plus each index times the step of its axis. The place of a level is set before the loop of that level to the place the level before leaves, and moved by its step at the end of each turn (`level laid`), so no turn multiplies (FINDINGS E1085); the step of the last axis of a tensor is the number 1, and that level adds its index at the start of the turn (`level words`, `level place`, `goes by one`); the other steps are sizes, laid once before the nest (`place laid`). A read whose place uses no index of the inner levels stands at the deepest level it uses (`read level`), when no output of the loop can write its block (`write misses`: a new tensor, one number, the block of another tensor taken at its last use, a tensor made apart from it). Each element is a step of elements from the address of the data of its tensor (`LoadElem`/`StoreElem` take the index), and the reads say they are not the block the loop makes (`Reach`). A tensor read by rows has the address of its data laid once where it is given, never at each row (`tensors by rows`). Not chosen: every place summed whole at the innermost level, a product for each index of each read (FINDINGS E529: the step of j a word set to 0, added 1 and read back, a_ik read again at each j); a read moved before a loop whose output may be its block (a wrong value, law 5); the address of each row computed from the header at each read behind a test of its form (FINDINGS E502: 97 instructions in the block of SHA-256); a pass after layout that finds the same facts again in L (the facts are those of M, where the loop says them).

## Measured
`tests/runtime/run-lir.sh` (TS-COMP-071). On the case of tensors of every rank stage 9 adds 0.8 s to the 4.1 s of stage 8 (FINDINGS E317).

| Function | File | Line | What it does |
|---|---|---|---|
| `PoolNeed` | layout.ridgun | 35 | What the pool needs: a text, a real, an `Int` outside a word, the block of a constructor with no part, the form of a constructor (its name, and which of its parts are reals), the block of a function that takes nothing from around it. |
| `tensors by rows` | layout.ridgun | 317 | The tensors a function reads or writes by rows, or looks up, that are its parameters or the values of its `Let`s: each holds one value for all the function sees of it, so the address of its data is laid once, where it is given, and every row is a step from it (16 R14). A parameter of a join takes a value on each way in and is laid at each read. Not chosen: the address laid at each read behind a test of the form of the header (the 97 instructions of FINDINGS E502 in the block of SHA-256). |
| `row tensor` | layout.ridgun | 322 | The tensor a read, a write or a look-up by rows is of. |
| `data given` | layout.ridgun | 331 | The address of the data of tensor v, at place q, into the slot `tensors by rows` gave q; nothing for a place read by no row. |
| `data of` | layout.ridgun | 338 | The address of the data of tensor x into slot n: a copy of the slot it was laid in once (`data given`), else laid here. |
| `data at` | layout.ridgun | 345 | The address of the data of x where it is read: the slot of its rows, when a round holds one; else the address into slot n, as `data of` sets it. |
| `rows slot` | layout.ridgun | 350 | The slot the address of the data of an atom was laid in once, if it was. |
| `lanes slot` | layout.ridgun | 39 | A variable that holds a group as lanes (ASSUMPTIONS A186) is a slot of its lanes. |
| `kind of carry slot` | layout.ridgun | 45 | The slot a call of the function itself puts the new lanes of parameter j in holds its lanes. |
| `counted slot` | layout.ridgun | 53 | A variable of a value on the heap (`on heap`): a counted value, a tensor, a region; an address of a block or, for a counted value, a word its tag tells apart. Each slot of a place of the values of a loop is one. |
| `read once` | layout.ridgun | 80 | What cannot change is read once (16 R14): in each `Repeat`, a `Fixed` load from a slot the `Repeat` does not set is read before it where it is valid there (`valid at`); the load itself when the slot it sets is set nowhere else in it, else into a slot of its own, its place a copy of that slot; a load from a slot a load so set holds, from the straight start. A `Changing` load the same, in a `Repeat` that writes nothing (`writes nothing`). |
| `once in` | layout.ridgun | 85 | A statement with the loads of each `Repeat` in it read before it, and the next slot of none, from which the slots of their own are numbered |
| type `Lift` | layout.ridgun | 107 | The loads read before the `Repeat` so far, last first; how many times the `Repeat` sets each slot; the next slot of none; each slot of the `Repeat` that holds the word a slot before it holds, at this point of a round (`Nothing` once set again); the addresses read before, each with the slot that holds its word; and whether the `Repeat` writes nothing, so that a word that may change stays the same too. |
| `stays read` | layout.ridgun | 118 | Whether a load gives one word in every round. |
| `lying of` | layout.ridgun | 124 | Where the word a load reads lies: in every value the address can hold, or only where a test chose it. |
| `writes nothing` | layout.ridgun | 132 | Whether statements write no memory on a path after which something is read: no store and no call, but where the program then stops with no way out before (`ends stopped`). |
| `Writing` | layout.ridgun | 137 | What statements do on some path after which something is read: whether they write memory, and whether one goes to another place of its function, at any depth. Both are met in one walk, so no list is read again for each one around it. |
| `writing of` | layout.ridgun | 140 | What a list of statements does: what each does, but that a list that stops the program with no way out before writes nothing read after. |
| `writing joined` | layout.ridgun | 147 | What two of them do. |
| `ends stopped` | layout.ridgun | 151 | Whether the last of the statements stops the program. |
| `writing in` | layout.ridgun | 158 | What one statement does. |
| `lifted of`, `left of` | layout.ridgun | 138 | — |
| `loads moved` | layout.ridgun | 179 | The statements of a `Repeat` walked in order, straight while no statement before tested or left: each `Fixed` load moved before the `Repeat`, or read there into a slot of its own and copied, or left; the slots set dropped from those that hold a word read before. A word is read before once: a load of an address read before already is a copy of the slot that holds it (`word read before`). |
| `same held` | layout.ridgun | 226 | Slot k holds from here on the word that slot j, set before the `Repeat`, holds. |
| `nested in` | layout.ridgun | 230 | At the start of statements nested in a `Block`, a `Repeat` or an arm of an `If`: none of them has set a slot. |
| `movable` | layout.ridgun | 245 | Whether a load into k from slot b may stand before the `Repeat`: the `Repeat` does not set b, the load is valid there (`valid at`), and k is set by this load alone. |
| `nested left` | layout.ridgun | 237 | After statements nested in a `Block`, a `Repeat` or the arms of an `If`: the loads as the walk inside left them, the slots that held a word read before as before them but those they set. |
| `same dropped` | layout.ridgun | 240 | The slots given no longer hold a word read before the `Repeat`. |
| `copy base` | layout.ridgun | 258 | The slot before the `Repeat` a load from slot b reads from: b, when the `Repeat` does not set it and the load is valid there; else the slot whose word b holds at this point, from the straight start or by a load valid for every value b may hold; none otherwise. |
| `valid at` | layout.ridgun | 250 | Whether a load is valid before the `Repeat`: from its straight start, any; under a test, one marked valid for every value its slot may hold (`EveryValue`), never one marked valid after a test (`AfterTest`). |
| `slots set` | layout.ridgun | 265 | Every slot a statement sets, each time it sets it. |
| `slot set at` | layout.ridgun | 269 | The slot a statement itself writes; those inside a statement that holds others are not of it. |
| `again wrapped` | layout.ridgun | 280 | A function that calls itself in the last place is a `Repeat`: the call starts it again. |
| `slots of` | layout.ridgun | 288 | ── The slots and the labels ── The parameters take the first slots; each variable a `Let` or a `Join` defines takes the next, in the order of the body; each join a number from 1 (0 is the `Repeat` of the function) with the slots of its parameters, in one walk (`site numbered`). |
| `room at slot` | layout.ridgun | 307 | The first word of a room by the slot of its place. |
| `param numbered` | layout.ridgun | 310 | — |
| `Numbering` | layout.ridgun | 361 | The slots given so far, the next, the joins numbered by their labels with the slots of their parameters, and the number of the next join. |
| `site numbered` | layout.ridgun | 367 | A piece numbered in order: the value of a `Let` that is read takes the next slot; the parameters of a `Join` take the next ones, and the join its number with those slots, from the one walk, so every join finds the slots of its parameters. A place has one slot in its function: a place defined again on another path (a piece of M the matching wrote on two paths, a call opened on one of them and not on the other) keeps the slot it has, which the writes and the reads of every path then share. |
| `cell width` | layout.ridgun | 385 | The words of a cell that lies in the frame (06, *Cells*): what it holds, and, where it is asked whether it holds something, the answer after it. One opened beside another has no answer of its own. |
| `cell words` | layout.ridgun | 391 | A deed done to such a cell. A value read out of it that stays there has a holder more; one taken out has the cell's. |
| `cell answered` | layout.ridgun | 405 | The answer to whether a cell holds something, where it is asked. |
| `cell opened` | layout.ridgun | 411 | A cell as it is opened: one that is asked is empty, nothing in it and the answer no. |
| `var numbered` | layout.ridgun | 417 | A place of w words takes the next slot, the w - 1 after it its own too; and the slots of the places numbered so far. |
| `loop width` | layout.ridgun | 425 | The words the value of a loop takes: one for each output that gives a value (a write gives none, `out lasts`), and one for a loop that gives one value or none. |
| `loop kinds` | layout.ridgun | 432 | How each value a loop gives is held. |
| `loop group` | layout.ridgun | 438 | A place that holds the values of a loop that gives several, with their number. Its words lie in slots one after the other, never in a block: FR-COMP-047 point 5 says a value only taken apart is never built, and stage 8 reads this one only by its parts (`loop bound`), so a round taken that joins loops of several outputs reserves no block (point 14). Why not a tuple taken apart by a later rule: the tuple would be built in L and found again by a rule that undoes it; the slots are the value as stage 8 binds it, so nothing is built to be undone. Why not a value for each output in M: a `Let` binds one place, and the joined loop is one statement of M. |
| `group kinds` | layout.ridgun | 446 | How each word of a value read at atom a is held: those of the values of a loop, else the one word of any other value. |
| `holds group` | layout.ridgun | 454 | Whether an atom is the values of a loop that gives several. |
| `numbering of` | layout.ridgun | 457 | — |
| `slots numbered` | layout.ridgun | 460 | — |
| `join of` | layout.ridgun | 463 | The number of a join and the slots of its parameters, if the function numbered it; a jump to a join it did not number is a fault at the jump. |
| `first of join` | layout.ridgun | 467 | — |
| `second of join` | layout.ridgun | 470 | — |
| `slot aimed` | layout.ridgun | 474 | The slot of the value of a `Let`; none for a value nobody reads. |
| `jump words` | layout.ridgun | 479 | — |
| `tail words` | layout.ridgun | 492 | The last act: a call of the function itself sets the parameters it changes and starts again. An argument that reads a parameter is first put in a slot of its own, of the kind of the parameter (a word in a new slot, lanes in the slot of the same lanes `slots of` keeps for it), as a parameter set before may be the one it reads; an argument that reads none is set straight; one that is the parameter of its place is left as it is. Another call is the last. |
| `HeldApart` | layout.ridgun | 523 | An argument of a call of the function itself kept apart before the parameters are set: the parameter, the slot that holds it meanwhile, the value. |
| `kept apart` | layout.ridgun | 527 | The k-th argument that reads a parameter, for parameter j: in the slot of lanes kept for j, or in the new word slot n + k. |
| `reads param` | layout.ridgun | 532 | — |
| `tail words`, `kept apart`, `reads param` | layout.ridgun | 462 | The last act: a call of the function itself sets the parameters it changes and starts again. An argument that reads a parameter is first put in a slot of its own of the kind of the parameter (a word in a new slot, lanes in the slot of the same lanes `slots of` keeps for each parameter held as lanes, `fs_carried`), as a parameter set before may be the one it reads; one that reads none is set straight; one that is the parameter of its place is left as it is. Another call is the last. |
| `reads place` | layout.ridgun | 538 | Whether a case tests the constructor of a value that is a block whatever it is. |
| `block test` | layout.ridgun | 541 | — |
| `case test` | layout.ridgun | 550 | The words a test needs before its `If`: a text or a real asked of the runtime, the rank of a tensor read in place, the length of a list read, the kind of a member told; a constructor of a union with members is told as a member is. |
| `number told` | layout.ridgun | 567 | Whether the `Int` in v is k, a number past a word, into slot n: a number that is a word is another, and one past a word has the bits of its block, which two blocks of one number share and their addresses do not. |
| `text differs` | layout.ridgun | 577 | What text v differs in from text s, which the program writes, into slot n: 0 when they are the same. The build knows the length of s and its last word. The length of v is asked; where it is that of s, the words before the last are compared until one differs, and then the last. Each word read holds a byte of v, and every block of a text is of whole words (`rg_str_alloc`; of one written, common/repr `whole words`). Slots n + 1 to n + 3 are its own, and n + 1 numbers its label after the joins. |
| `texts differ` | layout.ridgun | 589 | Whether two texts are other than each other, into slot n: 0 when they are the same, by the row of `==`, which gives a truth value. |
| `words differ` | layout.ridgun | 559 | What the first k words of texts v and w differ in, into slot n, read until two differ; k is 1 or more. |
| `last differs` | layout.ridgun | 596 | What the last word of text v, at a place, differs in from the bytes bs, 1 to 8 of them, into slot n. What a word holds after the last byte of a text is of no text: it is moved out. A text of no byte has no word. |
| `text beside` | layout.ridgun | 608 | The text written as its comparison names it: the words before the last are read where its block lies, so one of a word or less has none. |
| `told words` | layout.ridgun | 619 | The words that set slot t to whether the value v is of kind k, slot w holding what they read. A word is an `Int` when its tag is set, and a truth value when it is one of the two; a block is read only when v is one (its low bits clear, and not unit), and told by its header: a text by its kind, a number by its mark, a constructor by its kind and its number. |
| `ctors told` | layout.ridgun | 635 | A constructor held as a word is that word; one of a block is a block of a constructor of that number. |
| `numbers told` | layout.ridgun | 644 | — |
| `kinds told` | layout.ridgun | 648 | Of any of the kinds: each told in turn until one holds. |
| `bytes words` | layout.ridgun | 2522 | The words of a row of `InBytes` between the bytes of a `Tensor[U8]` and a tensor of words: a check, then the loop; the entry where the words do not decide. |
| `range kept` | layout.ridgun | 2546 | Whether the words lie inside the bytes and their numbers were `Int`s held in words, with no product that can wrap. |
| `bytes read` | layout.ridgun | 2565 | One word read from its bytes at their places and stored as an element. |
| `bytes written` | layout.ridgun | 2576 | One element written as its bytes at their places. |
| `byte places` | layout.ridgun | 2585 | The places of the bytes of a word, the high byte first. |
| `first byte placed` | layout.ridgun | 2592 | The address of the first byte the words are copied at, read before the tensor a read makes is written (it may lie in the slot of the bytes). |
| `words copied` | layout.ridgun | 2598 | The loop over the words, the element and the bytes stepping. |
| `count read` | layout.ridgun | 2610 | The count of text or list v, as an `Int`: the length a text holds after its header, the items of a list from the place its vector starts. |
| `width words` | layout.ridgun | 1159 | An `Int` at the width of element kind e, in place: an `Int` held in a word cut to the width of the kind and made an `Int` again; a boxed `Int`, and a value at the width of a Real or of a value, take the entry of the kind. |
| `int untagged` | layout.ridgun | 1173 | The number of `Int` v into slot w, and into slot f its tag: not 0 when v is held in a word, 0 when it is boxed. |
| `read by entry` | layout.ridgun | 1181 | A read and a write by the entry of the kind: the axes made one tuple (`axes words`). |
| `entry read` | layout.ridgun | 1184 | — |
| `write by entry` | layout.ridgun | 1191 | — |
| `entry write` | layout.ridgun | 1194 | — |
| `tag told` | layout.ridgun | 655 | Whether v is a block whose header holds heap tag g, into slot t (true or false). |
| `list length` | layout.ridgun | 662 | The number of items of list v, into slot n; its words of v lie as given: valid for every value where v is surely a list (an empty test, a count), after a test where a test of kind told it one. |
| `first item placed` | layout.ridgun | 672 | The address of the first item of list v, its words of v lying as given, as in `list length`. |
| `items laid` | layout.ridgun | 681 | The items of list v, given up, into dst (common/repr, `items word`). |
| `item laid` | layout.ridgun | 686 | The place of item a among the items `xs`: of a number not written, held in a word as every index of a block is, the word moved up by what its tag leaves of three places. Slot n is its own. |
| `list asked` | layout.ridgun | 698 | Whether the items of list v may be given up (16 R21), into slot d; and, where a value is put in the place of each, that it is the whole of its vector. The runtime has the one form of the question: it is asked once a list, and not an item. |
| `item taken` | layout.ridgun | 703 | Item a of the items `xs` with a holder of its own, as its type t counts it: the one the list had of it when w, one more when not (16 R21). |
| `block found` | layout.ridgun | 714 | The block the values made of the items of list x go into, into dst: that of the list when w, else the new one row k gives for n places. |
| `items ended` | layout.ridgun | 722 | The end of the range of items of list x, taken when w (16 R21): of a range that was emptied the runtime lets the list go; of one that was filled, the list is the block with the values when w, and one holder of it goes when not. |
| `part found` | layout.ridgun | 731 | The size of axis j of value v, as an Int: of a numeric tensor the size of that axis; of a list the length of the list j levels down its first items. The run stops when v has no axis j. |
| `on block` | layout.ridgun | 735 | The words of a block read when v is a block, else slot t is false. |
| `yes at` | layout.ridgun | 740 | — |
| `no at` | layout.ridgun | 743 | — |
| `case cond` | layout.ridgun | 748 | The condition of a case, on what its test read from slot `asked` on (`case test`); the place of a constructor of a block is in slot `place`. |
| `ctor cond` | layout.ridgun | 763 | A constructor held as a word is that word; one of a block is its place. |
| `real held words` | layout.ridgun | 772 | Its 64 bits in a number block made for them, and read out of one. A variable of a signature is no way of holding a real past the first pass of stage 8, and says so here. |
| `real read words` | layout.ridgun | 779 | — |
| `block of real` | layout.ridgun | 787 | A number block of the real whose bits are a; none when nobody reads it. |
| `bits of real` | layout.ridgun | 792 | The bits of the real in the number block at a. |
| `through words` | layout.ridgun | 800 | The code of the value, called with the value itself first. An argument or a result the caller cannot know the type of is asked of the code, whose data says for each parameter and the result whether it is a real (`KindsOf`): the block of an argument taken as a real is read and let go, a result given as a real is held in a block. A place whose type is written is asked nothing. |
| `called through` | layout.ridgun | 808 | The code in slot n, the arguments made ready, the call. |
| `code read` | layout.ridgun | 811 | — |
| `AskedArgs` | layout.ridgun | 816 | The arguments of a call through a function value: the statements that make ready those it asks of the code in slot n, each argument as it is given, and the next slot. |
| `asked next` | layout.ridgun | 818 | — |
| `asked atoms` | layout.ridgun | 821 | — |
| `asked atom` | layout.ridgun | 824 | — |
| `if real` | layout.ridgun | 839 | Statements done only when place b of the code in slot n (0 its result, j + 1 its parameter j) is a real; slot t is their own. |
| `result held` | layout.ridgun | 845 | What the code in slot n gave into slot d, held as a value. |
| `set to` | layout.ridgun | 848 | — |
| `entry words` | layout.ridgun | 855 | A call of an entry with the atoms given: when the entry takes the rest of its operands as one tuple, those after its others are made one, which is freed after the call (the entry only reads its operands); an operand not given is the `Int` 0. |
| `rest words` | layout.ridgun | 862 | The call of an entry that takes its operands after the first k as one tuple in the frame (`words handed`). A call of an entry the table lacks is a fault at the call. |
| `words handed` | layout.ridgun | 872 | An entry that takes a number of words the call says (the places of an element, the sizes of a tensor, the rest of its operands) reads them from one tuple and keeps nothing of it. The tuple lies in the block of the frame, at its start; its address goes to slot b: no block of the heap is made and freed for the call. |
| `tuple laid` | layout.ridgun | 876 | The tuple of xs, `from` bytes after the address in slot b: its header, then each word at its place. |
| `BlockHead` | layout.ridgun | 883 | What a block of fixed parts begins with: its header, the words at fixed places after it, its words in all, and where its part 0 lies. |
| `block head` | layout.ridgun | 886 | That of a value made so, of n parts: the block of a constructor names its form. |
| `block words` | layout.ridgun | 891 | A new block that begins so, with its parts. |
| `block written` | layout.ridgun | 897 | The block in slot b written: its header and the words at fixed places, then each atom at its place from that of the first. |
| `part placed` | layout.ridgun | 904 | Where part k of a block lies, from the offset of its part 0: the parts are words side by side. |
| `fixed store` | layout.ridgun | 907 | — |
| `after held` | layout.ridgun | 910 | — |
| `make words` | layout.ridgun | 916 | A value of a constructor: the word of a type held as a word, the block of the pool for one with no part, else a block of its header, its name and its parts. |
| `single word` | layout.ridgun | 923 | The word of a constructor held as a word; none for one of a block, and for one the program does not number. |
| `ctor number` | layout.ridgun | 930 | The number of a constructor; one the program does not number is a name nothing lays, which the verifier of L refuses. |
| `list words` | layout.ridgun | 936 | A list of the atoms: made with its length, then each element written at its place in the vector. |
| `part words` | layout.ridgun | 948 | Part k of a value: a word at its offset in the block of a constructor or a tuple; the first element of a list at the place its vector starts; the list after it, and a part of a tensor, asked of the runtime. |
| `held words` | layout.ridgun | 962 | A part that may change is a holder of its own (M's `Change`, FR-COMP-037): what was read takes one more holder, which stage 8 lets go; a part that cannot change is read with no count. |
| `hold of` | layout.ridgun | 967 | The hold of a part read: `Fixed` when it cannot change, `Changing` when it can (`mut`), each with where it lies. |
| `axes words` | layout.ridgun | 974 | The axes of a tensor read or written, as one tuple: an index for an axis read at one place, for an axis kept its letter and its range, each `Int` -1 or unit when not written. |
| `axis handed` | layout.ridgun | 985 | An axis more: the statements that lay it, its word (the last first), the bytes of the block used and the next free slot. |
| `element read words` | layout.ridgun | 998 | An element read at one index on each axis: each index checked below the size of its axis, the place the sum of each index times the sizes after it, the element loaded at its kind (widened by its sign) and made a value. A read of fewer axes than the tensor has takes the entry, which gives a part of it or stops (`rank asked`). One of a kind this function does not know (`elem known`), which the runtime reads at the kind the tensor keeps, and a kept axis take the entry. An item of a list is read the same way: it has one axis, as long as the list, and a value at each place. The value takes a holder when the read says so. |
| `item read words` | layout.ridgun | 1006 | Item i of list t, read as an element is: the list has one axis, as long as its items, and a value at each place. It takes a holder when the read says so. |
| `rank asked` | layout.ridgun | 1015 | The code for a tensor of as many axes as are said, or the entry: the type of the tensor says which, or, when it writes no rank, the run, by the count of its axes read into slot n + 2. |
| `element loaded` | layout.ridgun | 1026 | The value of the element whose address is in slot n + 3, into dst. |
| `element written words` | layout.ridgun | 1037 | An element written at one index on each axis, in place: an `Int` held in a word that the kind holds (its word cut to the width of the kind is the same word) is stored at the place the read finds; the bits of a real are stored there in a tensor of reals, a value with its holder in a tensor of values. Any other value (an `Int` outside a word or outside the range of the kind), and a tensor of other axes than those said, takes the entry, which writes it or stops with the range of the kind: the text of each range has one home, the runtime. What the build knows is not asked: how many axes a tensor has whose type writes them, and whether the kind holds a value whose extent it holds. |
| `value written at` | layout.ridgun | 1052 | A value v held as h, stored with the holder it comes with; the one that was there is let go after. Slots n + 6 and n + 7 are its own. |
| `value swapped` | layout.ridgun | 1061 | A value with its holder stored where another lay, which is read before into slot w: it is let go after the store, since the one stored may be a part of it, or itself. |
| `real written at` | layout.ridgun | 1064 | — |
| `element written at` | layout.ridgun | 1070 | The number to store in slot n + 7; whether the kind holds it, when the run must ask, in slot n + 8. |
| `word held asked` | layout.ridgun | 1083 | The number of `Int` v cut to kind e into slot n + 7, and into slot n + 8 whether v is held in a word the kind holds and `counted` is true, not 0 when so. Slots n + 6 and n + 9 are its own. |
| `element at` | layout.ridgun | 1096 | The address of the element at indices xs of list or tensor t, each with the size its type writes for its axis, into slot n + 3: the first element, then each index checked below the size of its axis and added to the place times that size, the place times the bytes of an element. Slots n to n + 5 are its own. |
| `address reached` | layout.ridgun | 1104 | The place in slot n + 3 made the address of its element of kind e, the first of which lies where slot n says. |
| `axis placed` | layout.ridgun | 1113 | The index on axis k put in the place: the index itself on the first axis, else added to the place times the size of the axis. A size the type writes is a number of the code; another is read once, where the check or the place asks for it. An index is not checked where a bounded round knows it inside (16 R19), nor where every number it can be is below the size its type writes. |
| `index atoms` | layout.ridgun | 1133 | The indices of axes each read at one index, in their order, each with the size its type writes; none when an axis is kept. |
| `index added` | layout.ridgun | 1138 | — |
| `element at`, `axis placed` | layout.ridgun | 846 | The address of the element at the indices: each index checked below the size of its axis (read in place) and added to the place times that size; the place times the bytes of an element, after the first element. |
| `index atoms`, `index added` | layout.ridgun | 860 | The indices of axes each read at one index; none when an axis is kept. |
| `element valued` | layout.ridgun | 1146 | The word of an element as a value: tagged when fewer bytes than a word; tagged or a number block for a word; a block for a Real. |
| `read by entry`, `write by entry` | layout.ridgun | 901 | A read and a write by the entry of the kind, the axes made one tuple. |
| `mark word` | layout.ridgun | 1203 | The mark of a kept axis as the runtime reads it: 1 gone along by a map, 0 whole in each step. |
| `range words` | layout.ridgun | 1207 | — |
| `words of atoms` | layout.ridgun | 1211 | — |
| `params told` | layout.ridgun | 1215 | The number of parameters of each function, by its name; a function the program does not have has none to say. |
| `shaped words` | layout.ridgun | 1220 | The tensor given, whose holder it takes, with the axes a type writes: itself when it has them, read in place, else what the entry gives (a new tensor on the same data, or the run stopped). |
| `number handed` | layout.ridgun | 1235 | A size a type writes, as it is handed to the runtime: an Int, or unit where it writes none. |
| `axis same` | layout.ridgun | 1241 | Whether axis j of tensor v has the size asked, one more in the answer in slot n + 2; slots n and n + 1 are its own but for the value. |
| `made words` | layout.ridgun | 1248 | A tensor made: of its elements and its sizes, of zeros, or of one value, at the sizes given. |
| `tensor of items` | layout.ridgun | 1277 | The tensor of the items of a list: values taken with it, or numbers read at the kind of element. |
| `HolderChange` | layout.ridgun | 1285 | A value given one more holder, or one less; or its only one let go, as the build knows (`Sole`). |
| `value counted by` | layout.ridgun | 1288 | The entry that changes the holders of any value. |
| `holder counted by` | layout.ridgun | 1295 | The one for a value whose type has no value without parts: let go by its one owner, no word of it is read before. |
| `number counted by` | layout.ridgun | 1302 | The one for an `Int` that its word does not hold, which stands beside the test that found it so. |
| `region made words` | layout.ridgun | 1449 | A region of tensor t made (16 R16): a tuple of the way of each axis written and its parts, in the frame, given to the entry `region_new` with the kind of the elements. |
| `way items` | layout.ridgun | 1453 | The items of that tuple: the code of each way, then its parts (a first and a count for a range, an index for a fixed axis). |
| `way parts laid` | layout.ridgun | 1463 | The parts the runtime is given of an axis: those of the region; of one whose atoms say where the rows lie, that it is given from its first element, whole. |
| `region row words` | layout.ridgun | 1470 | A row on a region: its places, its tensor (one more holder), the tensor of results stacked at its places (`region_stacked`), an element read, an element written. |
| `region kind` | layout.ridgun | 1486 | The kind of the elements of the region a row is given first, as its type says (`RegionOf`); a value when it says none, which the entry reads where the tensor lies. |
| `kind read in place` | layout.ridgun | 1495 | The kind a read of a region of kind el takes, the row giving t: el when t is its element; a value (the entry) when t is a tensor of the axes left whole. |
| `kind written` | layout.ridgun | 1501 | The kind of the elements of a tensor of results, as its type says. |
| `region read words` | layout.ridgun | 1509 | An element of a region read: in place for a number (its address, a load of its width, the word as a value); else the entry `region_read`. |
| `region written words` | layout.ridgun | 1521 | The element at place c of region r written where it lies, as an element written by index: an `Int` held in a word that the kind holds (its word cut to the width of the kind is the same word) is stored at the address the read finds; any other value takes the entry, which writes it or stops with the range of the kind, so the text of each range has one home, the runtime. Slots n + 9 to n + 12 are those of `word held asked`. |
| `region address` | layout.ridgun | 1542 | The address of place c of region r: c checked an `Int` below the count of the places, then the place on each axis from the last, by the way, first, count and stride the region holds. |
| `count words` | layout.ridgun | 1311 | One holder less: of a value, or the block a value gave up (none when it had more holders). A holder added or let go, by the kind of the value (`kind count words`): an Int is a block only past 63 bits (a word has its low bit set), so the entry is called only when its low bit is clear; any other counted value calls it. |
| `kind count words` | layout.ridgun | 1317 | A holder added or let go of the value in a word, of a kind given: an Int calls the entry only when its tag says it is a block; a value of no block calls none. |
| `asked filled` | layout.ridgun | 1334 | What is done with the value of a slot, where the slot holds one: the word of no value is 0, which no value has. |
| `block let go` | layout.ridgun | 1340 | The block a value gave up is let go; nothing gives it a holder more, as one value alone is made in it. |
| `block counted` | layout.ridgun | 1346 | The statements given, run where the value v is a block: the low bit of its word, read into slot n, is clear. |
| `holders called` | layout.ridgun | 1352 | The holders of the atoms lent to a row over `Int`s, whose entry stands aside: each asked of the entry, which tells a word from a block, with no test of its tag here. A test there reads the same operand as the test before it, and a chain of operations on one value would be a chain of tests one decides for the next. |
| `holder called` | layout.ridgun | 1355 | — |
| `written words` | layout.ridgun | 1363 | A field of a constructor written in place (`set part`): the value there read, the new one stored in its place, the one read let go. The place is known here, so no index is read or checked, and no entry of the runtime is called: the write costs what a part written into a block made again costs (FR-COMP-037 point 2). The runtime had an entry for it, which read the index and checked it against the parts of the block; with it a `mut` field written in place cost more than the record made anew with `with` once that reused its block (E449), so it is gone. |
| `reuse words` | layout.ridgun | 1372 | The block of a value at its last use written with a value of its size (16 R4, R13): the block a value gave up, or a new one when it gave none; the block of a value with one holder, its parts let go first, asked at run time when the build does not know it; then the header, the name and the parts. |
| `block taken` | layout.ridgun | 1378 | — |
| `unpack words` | layout.ridgun | 1391 | A value at its last use gives up its block, the parts it names taken by their places (16 R4): the shape of the block gives its parts by number; a list gives up its first item and becomes its rest (`RestTaken`); a tensor gives up no parts (a fault the verifier stops at). |
| `first given` | layout.ridgun | 1404 | What `RestTaken` is told of the first item of the list: 1 when a place took it, 0 when the entry lets it go. |
| `given up words` | layout.ridgun | 1411 | The counts of an `Unpack` written out: one holder, each other part let go and the block freed or given to `Reuse`; asked, one test of the count, then that, or a holder more for each part taken and one less for the value, and no block (0). No text, no loop at run time. |
| `parts untaken` | layout.ridgun | 1421 | The parts counted that no place takes. |
| `parts counted` | layout.ridgun | 1427 | Each part of a block, by number, read into a slot and given to an entry that adds or takes one holder. |
| `block given` | layout.ridgun | 1433 | The block of a value of one holder: freed, or given to the place that waits for it. |
| `no block given` | layout.ridgun | 1437 | No block for the place that waits for one: 0, and `Reuse` takes a new block. |
| `atom held` | layout.ridgun | 2799 | How an atom is held, by how each variable is (`iv_held` of the view, or the types of a function): a variable as it was bound; a number a word; unit; any other constant a counted value. |
| `place type` | layout.ridgun | 2811 | The type of a variable. A place the function does not define has no slot either, and the word that reads it is said not to be laid (`operand of`): nothing is made of it, and it is read here as any value. |
| `ctor entry` | layout.ridgun | 3028 | The entry of the pool that holds the value of a constructor of no part, or the constant the pool lacks (`pool link`). |
| `form entry` | layout.ridgun | 3031 | — |
| `value block` | layout.ridgun | 3036 | The value of a function that takes nothing from around it: one block for the program, as every value of a constructor with no part is. |
| `value pooled` | layout.ridgun | 3041 | The block of the value of a function that takes nothing from around it, with its number of parameters; none for a function the program does not have. |
| `pool of` | layout.ridgun | 3047 | ── The pool ── |
| `pool needs` | layout.ridgun | 3053 | The constants a binding, an end or a test asks of the pool; those of the code under it are asked by the walk. |
| `atoms named` | layout.ridgun | 3065 | The operands of a right side that its words name: of a comparison with a text the program writes, the other, and that text when its block is read (`text beside`). |
| `rhs needs` | layout.ridgun | 3081 | What the pool must hold for an operation of M: closures that catch nothing, and constructors with no parts. |
| `ctor needs` | layout.ridgun | 3074 | What a value of a constructor needs of the pool: nothing when it is a word; with no part its block, which asks for its name; else its name; nothing for one the program does not number, so its name is laid by nothing and refused. |
| `atom needs` | layout.ridgun | 3090 | — |
| `test needs` | layout.ridgun | 3098 | — |
| `pool added` | layout.ridgun | 3105 | The pool with what a need asks for (`pooled`). |
| `pooled` | layout.ridgun | 3110 | The pool with what a need asks for, and the entry that holds it: the one it has, or a new one (a name holds the text of its constructor; a constructor of no part, its name). The entry comes from the step that adds it, so no lookup after it can miss. |
| `block pooled` | layout.ridgun | 3137 | The pool with a form or a block of a constructor, or a block of a function, and its entry. Constructors of one name, place and marks have one: an entry is what it holds, whatever asks for it. |
| `first of pooled` | layout.ridgun | 3144 | — |
| `pool item` | layout.ridgun | 3147 | — |
| `value entry` | layout.ridgun | 3155 | The second entry of a function reached as a value (16 R8): it reads what the value took from around it, gives each counted part a holder by the rule of every holder added (`kind count words`: an `Int` only when it is a block), and calls the function in the last place with those parts first. |
| `kinds of code` | layout.ridgun | 3169 | What the code of a function value says of the places a call fills (03 §7): whether its result is a real, then each parameter it waits for, packed (common/repr). |
| `part held` | layout.ridgun | 3173 | A part a function value took, read into its slot and given a holder when its type holds a count, by `kind count words` (slot n its scratch). |
| `part counting` | layout.ridgun | 3179 | The number of a part that may have holders. |
| `value given up` | layout.ridgun | 3185 | A function value of k parts given up, those that may have holders kept by the places they were read into. |
| `valued fns` | layout.ridgun | 3191 | The functions a function value is made of, each once with each number of values one takes (a name given whole, and the same name given its first operand, are two), in the order first made. |
| `fn named` | layout.ridgun | 3197 | The function of a name, if the program has it. |
| `name once` | layout.ridgun | 3202 | — |
| `entry use` | layout.ridgun | 3208 | How entry e is called, by its row. |
| `lay env` | layout.ridgun | 3216 | What every function of the program is laid with. |
| `value entries` | layout.ridgun | 3223 | The second entry of each function reached as a value. |
| `program words` | layout.ridgun | 3227 | The words of the program: its functions, the entries of those reached as values, and the pool. |
| `function laid` | layout.ridgun | 3236 | The function of the words of its body: before them the addresses of the data of its parameters, around them the round of a call of itself; and which of its slots are counted and which hold lanes. |
| `row given` | layout.ridgun | 3248 | The words of the value of a `Let`, and after them the address of its data, where the tensor at place q is read by rows. |
| `join words` | layout.ridgun | 3254 | The code of a join after the `Block` its jumps leave, which holds what stands before it. |
| `stop words` | layout.ridgun | 3260 | The end of the program with a text, kept away from the way it mostly runs. |
| `ChoiceAt` | layout.ridgun | 3264 | A choice as its cases read it: the value, its type, the slot the place of its constructor was read into, the words that read it, and the first slot left. |
| `WayTested` | layout.ridgun | 3267 | A case with the words before its test, the test, and the first slot left for its body. |
| `WayLaid` | layout.ridgun | 3270 | A case with its body laid. |
| `choice begun` | layout.ridgun | 3274 | A choice on the constructor of a block reads its header once, first, into a slot of its own, so `read once` can move that read. A value of a union may be a word, and the test of its constructor says so (`OfUnion`): no header is read first, and each case tells the value by its kind. |
| `case tested` | layout.ridgun | 3283 | The test of a case, its words from slot n on. |
| `way ended` | layout.ridgun | 3289 | A case whose body is laid. |
| `choice closed` | layout.ridgun | 3293 | The ways as one `If` in the other, the last around the words of the rest. |
| `no way words` | layout.ridgun | 3299 | No case for the rest: M says the cases cover every value. |
| `call words` | layout.ridgun | 3303 | A call by what is called: a function by its name, an entry of the runtime, the code of a value. |
| `operation words` | layout.ridgun | 3310 | An operation of M that is no call: a row of the table, on a region or not, or a question and an answer of the machine. |
| `room words laid` | layout.ridgun | 3330 | A deed done with the room of a group, whose word is the first of those given. |
| `room at` | layout.ridgun | 3347 | Word k of a room after its head. |
| `room written` | layout.ridgun | 3351 | A room written, with nobody that waits, as a line may be given before the room is offered: of each line where the numbers of those it reads lie, how many first; for one that reads none that is a word of the head that is 0. |
| `line listed` | layout.ridgun | 3366 | The state of line q of the room written, with the numbers of the lines it reads from word k on; what was written before, the last first, and the next word. |
| `value words` | layout.ridgun | 3375 | A new value of a constructor or a tuple. |
| `part read words` | layout.ridgun | 3380 | Part k of a value: of a block, or of the values of a loop, which lie in slots. |
| `function words` | layout.ridgun | 3386 | A function as a value: the block of the pool for one that takes nothing from around it, else a block of its code and what it takes. |
| `nest written` | layout.ridgun | 3397 | The nest of a loop as it is planned: what is read once before it, a `Repeat` for each axis around what an element takes, and its outputs closed after it. |
| `loop ended` | layout.ridgun | 3407 | The words of a loop with its value after them, and the first slot after those of its plan and of the values of its outputs. |
| `holder words` | layout.ridgun | 3413 | A holder more or less of a value, or of each value of a loop that gives several. |
| `notes words` | layout.ridgun | 3420 | A deed done to the notes of the function (06, *A run of cells is let go by one statement*): the word of a value written at its place, that place left empty, or a run of places let go in order by the runtime, which leaves each empty. |
| `let go words` | layout.ridgun | 3428 | A value let go; or the block one gave up, which may be none. |
| `holder gone` | layout.ridgun | 3432 | What letting go of a value is, by what the build knows of its owner. |
| `Laid` | layout.ridgun | 3439 | How many slots a piece of M takes is known when its words are written, and some take several in a row; so each piece is given the first slot no word has taken and says which is the first after its own. `words then` carries it from one piece to the next and `handed along` through a list, and no join counts. The words of a piece, and the first slot that no word up to there has taken. |
| `words then` | layout.ridgun | 3442 | The words of one piece, then those of the next, written from the slot the first left. |
| `lifted of` | layout.ridgun | 170 | — |
| `left of` | layout.ridgun | 173 | — |

**Why a call of the function itself keeps lanes apart in lanes (A189).** An operation takes its groups as lanes, so a loop made of an operation that calls itself last sets parameters of lanes. Its arguments were kept apart in new word slots, and a word slot cannot hold lanes: `spin b (a_i + b_i) (n - 1)` was refused by the verifier of L (found before the change was committed, the case `arch_an_operation_that_calls_itself_sets_its_new_groups_and_words`). So each parameter held as lanes has a slot of the same lanes after the others (`fs_carried`, `kind of carry slot` gives it its lanes), and only an argument that reads a parameter is kept apart: one that reads none cannot be changed by the parameters set before it, so it is set straight, which also spares a word slot and a move for every such argument. Not chosen: a slot of lanes made at each call (the lanes of a function are known before its statements are laid, from its variables), or a block of words for the lanes (memory in every round, against FR-COMP-047 point 14).

## A loop over elements (06, loops; 14 §4; FR-COMP-031)

**Why.** `loop nest` is the one way a loop is laid out: no interpreter of loops at run time and no column of "compiled loops" (ASSUMPTIONS A154). Before the loop, once: the sizes of the space and the count of its elements; for each tensor read or written the address of its first element and its axes compared with those its place gives it (point 15: "element-wise expression: the shapes differ"); the word of each number at the kind it is read at; each output made (a new tensor, the block renewed or a new one when the run finds more holders, the tensor written or a block apart, the start of a fold). Then one `Repeat` per axis in the order of the loop; at each element its index in the space by Horner, each step on the words of the elements (an index by value checked against the count of its tensor: "index out of bounds", point 10), each output written or folded. After: a block made apart copied back and let go, a fold made a value (0 for the smallest or largest of no element). The slots of a loop are planned from the next free one (`Nest`), and its labels are numbered after those of the joins by slots of their own, so the slots shared by live ranges and the labels stay unique. Not chosen: an entry of the runtime per element (a call where an instruction does), a nest per kind of output (one nest; the outputs differ only in data).

| Function or type | File | Line | What it does |
|---|---|---|---|
| `Nest` | layout.ridgun | 1583 | The plan of the slots of a loop, from the first it may take: the sizes of the axes, their indices, the index of the element in the space, the count of the elements, four for words between two operations, for each step its value, the address of its tensor and its count, six for each output, one for each number, for each step and output its place before the nest (`place slot`) and at each level (`level slot`), the slots its labels are numbered by; then the order of its axes from the outermost and where each output writes (`level words`, `read reach`). |
| `nest planned` | layout.ridgun | 1594 | — |
| `steps taking` | layout.ridgun | 1602 | The steps of a loop that take the elements they read. |
| `loop axes order` | layout.ridgun | 1605 | The order the axes of a loop are gone over in from the outermost: the one stage 8 wrote, else the order of the space. |
| `out to of` | layout.ridgun | 1610 | Where an output writes. |
| `block of out` | layout.ridgun | 1614 | What an output writes: a new tensor, a block taken, a tensor where it lies, or a number. |
| `size slot` | layout.ridgun | 1617 | — |
| `index slot` | layout.ridgun | 1620 | — |
| `flat slot` | layout.ridgun | 1623 | — |
| `total slot` | layout.ridgun | 1626 | — |
| `scratch slot` | layout.ridgun | 1629 | — |
| `value slot` | layout.ridgun | 1632 | A slot of a template that takes a value: a hole, or the rest. |
| `data slot` | layout.ridgun | 1635 | — |
| `count slot` | layout.ridgun | 1638 | — |
| `out slot` | layout.ridgun | 1660 | — |
| type `OutRole` | layout.ridgun | 1645 | What a slot of output j of a loop holds: the value it gives (the tensor made or renewed, or the value of a fold so far); the address its elements are written at; the offset of its place; the tensor made apart, to be copied back; the elements of the tensor asked; whether a copy was made. |
| `out roles` | layout.ridgun | 1647 | — |
| `role number` | layout.ridgun | 1650 | — |
| `atom slot` | layout.ridgun | 1663 | — |
| `labels start` | layout.ridgun | 1677 | — |
| `level slot` | layout.ridgun | 1674 | The place of the tensor of user u at level p of the nest (16 R14): the place before the nest plus, for each level up to p whose index the place goes along, that index times its step. |
| `loop label` | layout.ridgun | 1680 | — |
| `nest next` | layout.ridgun | 1683 | — |
| `place slot` | layout.ridgun | 1669 | Slot e of the place of user u of a loop (a step or an output): its base, then a stride for each index of the space. |
| `loop atom kinds` | layout.ridgun | 1688 | The numbers a loop reads, each with the kind it is read at: an operand of a row at the kind of the row, a place or a width from an `Int`, the value of an output at the kind of its elements. |
| `step kinds` | layout.ridgun | 1694 | — |
| `out kinds` | layout.ridgun | 1700 | — |
| `mout kinds` | layout.ridgun | 1703 | — |
| `place kinds` | layout.ridgun | 1708 | — |
| `arg kinds` | layout.ridgun | 1713 | — |
| `index kind` | layout.ridgun | 1719 | A place given by a value, and a width taken of a number, read an `Int`. |
| `bytes of element` | layout.ridgun | 1722 | — |
| `space words` | layout.ridgun | 1729 | The sizes of the axes of the space and the count of its elements; a tensor whose axes go over the space has as many as the letters. |
| `shape words` | layout.ridgun | 1740 | What a `Shape` asks, read where the tensor lies (R14): the size of an axis, or the count of the elements, as an `Int`; or the sizes it is given checked, the run stopped unless the tensor has as many axes and of those sizes, or has one axis that is whole rows of them (`sizes checked`). |
| `range within` | layout.ridgun | 1754 | The c places from place a, in slots n + 2 and n + 3, inside the size in slot n + 1 (slot n + 4 their end): the run stops with the message of an index outside the tensor when a or c is below 0 or their end is past the size. Each is an `Int` of 62 bits, so the end does not wrap. |
| `axes held` | layout.ridgun | 1763 | As many axes as sizes, each of the size asked of it. |
| `axis held` | layout.ridgun | 1768 | The size asked of one axis checked; nothing for an axis of which none is asked. |
| `size held` | layout.ridgun | 1773 | Axis j of tensor v has the size the `Int` x holds; slots n to n + 2 are its own. |
| `int tagged` | layout.ridgun | 1777 | The number in slot s as an `Int`, into the slot of the value when one reads it. |
| `data address` | layout.ridgun | 1782 | The address of the first element of numeric tensor v, into slot d; s is a slot of its own. |
| `elements counted` | layout.ridgun | 1787 | The number of elements of numeric tensor v, into slot c, read in place: the length of the data of a tensor of words, the product of the sizes of the axes of a packed one. |
| `axes count` | layout.ridgun | 1803 | The number of axes of numeric tensor v, into slot r; s is a slot of its own. |
| `axis length` | layout.ridgun | 1810 | The size of an axis of v into slot z: the count of the items of a list, or the size the tensor keeps. Slot z + 1 is its own. |
| `axis size` | layout.ridgun | 1815 | The size of axis a of numeric tensor v, into slot z; s is a slot of its own. |
| `differ unless` | layout.ridgun | 1819 | The run stops with the message of tensors of other axes when the condition does not hold. |
| `steps before` | layout.ridgun | 1822 | — |
| `elements asked` | layout.ridgun | 1827 | Whether a tensor whose elements a loop takes is the one holder of them, asked before the loop, where the count of the elements of one read at a value would lie: it has one holder itself, as is known or asked, and so has its data. |
| `element taken` | layout.ridgun | 1838 | An element the loop takes has the holder its tensor had of it, or one more where others hold them too. |
| `tensors let go` | layout.ridgun | 1846 | After the loop, a tensor whose elements it took let go: when they were its own it is one of plain numbers from then on, so nothing of them is let go with it. |
| `tensor let go` | layout.ridgun | 1849 | — |
| `step before` | layout.ridgun | 1861 | Before the loop, for each tensor a step reads: the address of its first element, its place when it is read at axes (`place laid`), and the count of its elements when a value gives the place. |
| `place laid` | layout.ridgun | 1880 | The place of a tensor read or written at axes, before the loop: its base and the stride of each index of the space, from the last axis, by its own strides. |
| `distance laid` | layout.ridgun | 1887 | One axis of such a place: the whole of an index adds the distance of the axis to that index; a part from a first adds the first times the distance to the base and the distance to the index; a fixed index adds the index times the distance to the base; then the distance grows by the size of the axis. |
| `place counted` | layout.ridgun | 1870 | The count of the elements of tensor v into slot c, which bounds a place a value gives. |
| `atoms before` | layout.ridgun | 1903 | The word of each number at the kind it is read at, asked of the runtime once. |
| `number read` | layout.ridgun | 1910 | The word of number a at element kind el into slot d: a real held in its bits is its word at the kind of the reals; any other is asked of the entry of the kind. |
| `outs before` | layout.ridgun | 1915 | — |
| `out before` | layout.ridgun | 1923 | An output made: a new tensor at the element, of the axes of the tensor of the sizes of the space the loop reads (`shape source`), or at axes, each the size of the index of the space it is the whole of (`sized words`), its elements the zeros the runtime makes it of, the start of a sum it folds; the block of a tensor read for the last time, when it has one holder, else a new tensor and that one holder less; the tensor written, or one made apart (`Into`); the start of one number. A new tensor that folds by an operation that does not start at zero is refused (`zero start`). |
| `elements begun` | layout.ridgun | 1948 | What makes a new tensor of a loop: zeros where the loop folds into them; where it does not, every element is written once and none is set before. |
| `zero start` | layout.ridgun | 1954 | Whether the elements of a new tensor, zeros, are the start of what it folds. |
| `sized words` | layout.ridgun | 1962 | A new tensor of a loop at axes, each the whole of an index of the space: the sizes of those indices, as `Int`s, a tuple in the frame given to the entry `tensor_sized`; the slots of its place hold the sizes until the place is laid. |
| `size tagged` | layout.ridgun | 1971 | The size of the index an axis of a new tensor is the whole of, as an `Int`; an axis that is a part or fixed is a fault. |
| `into before` | layout.ridgun | 1981 | A tensor written where its elements lie: its axes checked, its first element; made apart, and copied back after the loop, when it is one of the tensors the loop reads at other places (its guards): always when it is itself one, else when the run finds it is the same block as one. The slot of the copy is set on every path (unit when no copy is made), as L wants of every slot read. |
| `tensor apart` | layout.ridgun | 2002 | Another tensor of the form of v, into slot r (06, elements of any kind). Of values it is the whole of v, as the runtime reads it at no axis: each of its places holds a value, with a holder of its own. Of numbers none of its elements is set. |
| `kept unless written` | layout.ridgun | 2012 | The elements of the tensor written that the loop does not write, copied into the tensor made apart before the loop: none when its place writes every element (at the element, or each axis the whole of an index), else all (`copy apart`). |
| `writes all` | layout.ridgun | 2018 | Whether a loop that writes at this place writes every element of the tensor. |
| `fold start` | layout.ridgun | 2026 | The start of a fold: 0 for a sum; for the smallest the largest number of its kind, for the largest the smallest, so the first element takes its place. Elements that have holders fold to none. Elements that have holders fold to none. Elements that have holders fold to none. Elements that have holders fold to none. Elements that have holders fold to none. Elements that have holders fold to none. Elements that have holders fold to none. Elements that have holders fold to none. Elements that have holders fold to none. Elements that have holders fold to none. Elements that have holders fold to none. Elements that have holders fold to none. Elements that have holders fold to none. Elements that have holders fold to none. Elements that have holders fold to none. Elements that have holders fold to none. Elements that have holders fold to none. Elements that have holders fold to none. Elements that have holders fold to none. Elements that have holders fold to none. |
| `flat words` | layout.ridgun | 2039 | The index of the element in the space: the indices of its axes in order, by Horner. |
| `axis loop` | layout.ridgun | 2047 | One axis gone over: its index from 0 to its size, the inner words at each. |
| `step within` | layout.ridgun | 2180 | A step at one element: an element read at its place, a step from the address of the data of its tensor by the index of the element (`element place`), saying it is not the block the loop makes (`read reach`); a row of the table at its kind; a width taken. |
| `steps at level` | layout.ridgun | 2058 | The steps that stand at level p of the nest: a read at the level of the deepest index its place goes along, where no write of the loop can reach its block (`read level`); every other step innermost. |
| `step at level` | layout.ridgun | 2061 | One step, when it stands at level p. |
| `read level` | layout.ridgun | 2069 | The level a step stands at (16 R14): the deepest level whose index the place of a read at axes goes along (the outermost when none does), when every output writes a block the read is known not to be (`write misses`); the innermost for every other step, and for a read at the element or at a value. Not chosen: every read innermost (a_ik read again at each j, FINDINGS E529); a read moved before a loop whose output may be its block (a wrong value). |
| `write misses` | layout.ridgun | 2080 | Whether no write of an output reaches the block of tensor s: a new tensor (nobody else holds it), one number (no block), the block of another tensor taken at its last use (it has one holder or a new block is made), a tensor written where it lies and made apart from s first (the guard of stage 8). |
| `deepest level` | layout.ridgun | 2087 | The deepest level of the nest whose index is one of ks, when one is. |
| `level deeper` | layout.ridgun | 2090 | One level of the fold of `deepest level`. |
| `level or first` | layout.ridgun | 2096 | A level found, else the outermost. |
| `level laid` | layout.ridgun | 2103 | Level p of the nest, that of index a, around the words inside it: the places it steps are set before its loop and moved at the end of each turn (`place stepped`), so a turn computes none of them again. |
| `step added` | layout.ridgun | 2111 | Slot q goes on by what slot s holds. |
| `place stepped` | layout.ridgun | 2115 | Whether the place of a user goes along index a by a step that is not the number 1. |
| `level words` | layout.ridgun | 2120 | The words at the start of a turn of level p of the nest, that of index a: the place of every tensor whose last axis goes along the index of p (`level place`), then the reads that stand there. |
| `step before inner` | layout.ridgun | 2126 | A step that stands at level p, for a level before the innermost (the innermost has its steps in the words inside). |
| `place users` | layout.ridgun | 2134 | Each user of a place at axes: the steps that read at axes, and the new tensors and the tensors written where they lie (a block taken at its last use is written at the element). |
| `step axes` | layout.ridgun | 2140 | The place at axes of a step that reads at axes. |
| `out axes` | layout.ridgun | 2145 | The place at axes of a new tensor or of a tensor written where it lies. |
| `level place` | layout.ridgun | 2153 | The place of user u at level p, that of index a, when the place goes along the index of p: the place at the level before that it goes along (its first element when none), plus the index, times its step unless the step is the number 1 (`goes by one`). Not chosen: the whole place summed again at every element (one product for each index of each read, at the innermost level); a step carried as a word in the state of the loop (FINDINGS E529). |
| `level from` | layout.ridgun | 2160 | The place of user u as the levels before p leave it. |
| `index before` | layout.ridgun | 2163 | The indices of the place at levels before p. |
| `goes by one` | layout.ridgun | 2170 | Whether index a moves a place by one element: the last axis of the tensor is the whole or a part of a, and no other axis goes along a (16 R14: the step of the last axis is the number 1, a constant, for every tensor). |
| `step operand` | layout.ridgun | 2197 | The value a width is taken of: a step, or a number read as an `Int`. |
| `arg operand` | layout.ridgun | 2200 | — |
| `indices taken` | layout.ridgun | 2275 | The indices of the space a place reads, one for each axis that is the whole or a part of one. |
| `element place` | layout.ridgun | 2213 | The place of an element in the tensor of user u, in elements from the first of its data: at axes the place at the deepest level whose index it goes along, its first element when it goes along none; at the element the index in the space; or the value given. |
| `level operand` | layout.ridgun | 2220 | The place of user u at a level of the nest; before every level, its first element. |
| `value place checked` | layout.ridgun | 2227 | A place a value gives is below the count of the tensor in slot c (point 10); every other place is inside the sizes of its tensor. |
| `output over` | layout.ridgun | 2235 | The output that writes the element of tensor s read at a place, and where it writes: the build knows the block it writes to be that of s (`block known`), and it writes it at that very element (`one place`). Read at the address and the place of the output, the two are one address to every generator, and nobody asks at run time whether they overlap (R9). |
| `over at` | layout.ridgun | 2238 | — |
| `read reach` | layout.ridgun | 2244 | The blocks the reads of a loop may be (16 R9): none of the blocks the loop makes, when it makes one. |
| `out reach` | layout.ridgun | 2248 | The block output j writes: the one the loop makes, which nobody else holds, for a new tensor; any for every other output. |
| `outs missed` | layout.ridgun | 2255 | The outputs of a loop that write a block, each with its place in the loop, that the function given keeps: by the slots of their addresses. |
| `blocks apart` | layout.ridgun | 2262 | Whether two outputs of one loop write two blocks: a new tensor is no other's; of two tensors, where they are two and one of the outputs misses the tensor of the other. |
| `tensor written` | layout.ridgun | 2268 | The tensor whose block an output writes, when it is not a new one. |
| `width cut` | layout.ridgun | 2279 | A word cut to the width of a kind of integer, and widened again by its sign (point 13). |
| `outs within` | layout.ridgun | 2289 | The outputs at one element. A step lends a value of a tensor, and another output may write where it lies: so each output gains the holder of what it stores before any of them stores, and what the places held is let go once every one has. |
| `out gained` | layout.ridgun | 2297 | The holder an output takes of the value it stores; of a number, none, and none of a value the loop took from its tensor when no output before it stores that one. |
| `out let go` | layout.ridgun | 2304 | The value that lay where an output stored one; none where the place was not set. |
| `place held` | layout.ridgun | 2311 | Whether each place of an output holds an element before the loop stores there: in the block of another tensor, or in a tensor written where it lies. A new tensor has none set. |
| `out within` | layout.ridgun | 2318 | An output at one element: written at the element or where its place says, the element there folded with the value when the place lacks an index (`out folded`), or one number folded. |
| `out folded` | layout.ridgun | 2341 | The element of an output at its place read, folded with the value, and written back, both in the block the loop makes for a new tensor (scratch 3 holds it; `fold words` compares in scratch 2). |
| `out stored` | layout.ridgun | 2330 | The value of output j written at its place, a step of elements from the address of the block written, in the block the loop makes for a new tensor (`out reach`). |
| `fold words` | layout.ridgun | 2351 | A sum at the kind of the fold; the smallest and the largest compared at it, signed (point 11). |
| `out closed` | layout.ridgun | 2362 | After the loop: a tensor made apart copied where it was asked and let go; one number a value, 0 when the smallest or the largest of no element. |
| `copy back` | layout.ridgun | 2377 | The elements of the tensor made apart written into the tensor asked, in order (`elements moved`, copy j); then the tensor made apart let go |
| `copy apart` | layout.ridgun | 2384 | The elements of the tensor asked written into the tensor made apart, before the loop (`elements moved`, copy `ns_outs` + j). |
| `elements moved` | layout.ridgun | 2391 | Each element of a tensor copied from the block of one slot to that of another, in order; copy m reads the count in its own slots after the nest and numbers its two labels from them. |
| `element moved` | layout.ridgun | 2408 | An element x stored at an address where another lies: a value with a holder more, and the one that lay there, read into slot w, let go. |
| `copy slots` | layout.ridgun | 2416 | The slots of the copy back of one output: the form of the tensor asked and the four of its count. |
| `loop result` | layout.ridgun | 2423 | The value of the loop: that of the one output that gives a value, or the values of the outputs that give one, each in its slot of the place of the loop (`loop group`); a write gives none (`out lasts`, M), and a loop of writes only is unit. Stage 8 binds the parts in the same order (`loop bound`). |
| `outputs set` | layout.ridgun | 2433 | The values of a loop set in the slots of its place, one after the other; none for a place nobody reads. |
| `group part words` | layout.ridgun | 2439 | Part k of the values of a loop: the word in slot k of its place, read as a part of a tuple is (one holder more when the part may change). Anything else read there is a fault of stage 9. |
| `group given up` | layout.ridgun | 2446 | The values of a loop give up their holders: the parts taken keep theirs, each other part loses one. The place has one holder (stage 8 reads it only by its parts) and no block, so none is given to the value made next. |
| `counted places` | layout.ridgun | 2452 | The values of a loop that may have holders: those that are no real. |
| `group counted` | layout.ridgun | 2456 | A holder added or let go of each value of a loop, as of each part of a tuple. |

## An operator on words by the table of scalar operations

**Why.** A row of the registry carried out by words names its row of the table of scalar operations; layout writes it in words when every operand is an `Int` held as a word (a sum, a difference and a product keep their tagged forms with the tests of 63 bits; `and`, `or`, `xor`, a comparison are the words; every other row works on the numbers untagged at 64 bits and tags the result when it fits in 63 bits, else makes a number block, `word boxed`), every one a truth value, or every one a counted value the run finds a Real (the bits read in place, the row at `ElemReal`, a new Real or a truth value); else the entry of its row. The table `WordFast` it read before is gone: one table of operators. Not chosen: an entry call for the rows without a fast form (`/`, `%`, the shifts, the rotations, `mulhi`, `clmul` each took a call for two words).

| Function or type | File | Line | What it does |
|---|---|---|---|
| `prim words` | layout.ridgun | 2475 | A row read from the record of the calling thread is that word, with no entry; every other row by `row words`. |
| `text written` | layout.ridgun | 2489 | What row k asks of a text the program does not write and one it writes, when that is whether they are the same or whether they are not: which of the two is asked, the text written and the other. |
| `beside written` | layout.ridgun | 2496 | Of the two operands of a comparison, the text written, on either side, and the other. |
| `piece placed` | layout.ridgun | 2504 | The result v of a piece put at place i of the block b of the results, a list made whole (16 R15): the address of the first place, then i, which is held in a word as every index of a block is. The place keeps the holder that comes with the value (`OperandStored`). |
| `lanes words` | layout.ridgun | 2621 | Into the slot of the value, which holds the lanes of type t. A read of a tensor is the address of its data with the number of the first element of its row (`data at`, `row stride` in elements), the row checked below the count of rows unless both are numbers that hold the check, so the generator reads the row as a step of elements from one pointer (16 R14); a write (`LanesWritten`) stores the lanes of its group at the address of the first element of its row, its value unit; a look-up is at the address of the first element, with the count of the elements, which the generator checks each place against. An operand that holds lanes is its slot; an `Int` is the word of the kind of the lanes, the same in every lane (`lane word`). |
| `row offset` | layout.ridgun | 2643 | The address of the first element of row r, from the first element of the tensor in slot a: the step of row r (`row stride`) in bytes past it. Slots s and z are its own. |
| `row stride` | layout.ridgun | 2653 | The step from the first element of a tensor to row r of those that lie from row lo on, in units of `unit` a row: the rows before it times the units of a row, r checked below the count c of rows. All numbers: the check is known, and the step a number. A row a bounded round knows below its count is not checked (16 R19). A read steps by elements, so the address of the data stays one pointer of LLVM (16 R14); a write steps by bytes. Slots s and z are its own. |
| `row below` | layout.ridgun | 2670 | Whether two numbers written say that a row is below its count. |
| `advanced` | layout.ridgun | 2674 | — |
| `places into` | layout.ridgun | 2682 | An `Int` as a number of places into slot d, the one reader of every index, size and count a value of the program gives: a number itself; one known a word (`known word`) untagged; any other tested first, for one past a word is the address of a block. There is no such place and no such size, and `past` ends the run in the words of who asked. |
| `places untagged` | layout.ridgun | 2689 | The same of an `Int` in v. |
| `index word` | layout.ridgun | 2695 | An index as a word: a number itself; an `Int` untagged into slot s, one past 63 bits outside every row (the run stops); one known a word untagged with no test (`known word`). |
| `lanes param` | layout.ridgun | 355 | — |
| `word step known` | layout.ridgun | 2819 | Whether an operation on two `Int`s gives a word of words on every run: a comparison of two known words; any other whose result has an extent (`extent given`). It is written on the tagged words with no test and no path to a big number. |
| `word step words` | layout.ridgun | 2827 | The step on tagged words a and b into d (slot m its own): a sum is a + b - 1, a difference a - b + 1 (the tags cancel), a comparison compares the words, the bits of two are those of the words with the tag kept, and any other is of the numbers untagged. |
| `word worked` | layout.ridgun | 2840 | Operation o on the numbers of words a and b, at 64 bits, whose result is a word: that word into d. |
| `words asked` | layout.ridgun | 2850 | The operands that may be no word: those of the atoms whose extent is not known. |
| `lane word` | layout.ridgun | 2705 | An operand of an operation on lanes of kind el: a slot that holds lanes, itself; a number, its word (stage 5 cut a number written in a group to the kind, and the generator keeps the bits of the kind); an `Int` in slot s untagged, or past 63 bits the word its number block holds (`number bits offset`), read after the test that told it a block: a call there would empty every register of lanes the function holds around it. |
| `feature words` | layout.ridgun | 2722 | Whether the processor has every feature of mask m: the address of the record, the word of the mask the start kept there (`record features offset`; `Fixed`, a word that never changes), its bits of the mask, their test, the truth word. |
| `apart words` | layout.ridgun | 2731 | Whether the values a and b are two blocks, as a truth word: one compare before the loop (06 Joining). |
| `truth words` | layout.ridgun | 2735 | A bit in slot d made the word of a truth value there. |
| `word told` | layout.ridgun | 2739 | The truth that a word of the runtime is above zero, into d: a word other threads write. Its place w is an address, which is even, as an `Int`: the bits of the number are one past it. |
| `row words` | layout.ridgun | 2743 | A row call: on the words when the row has a scalar form and its operands are words of one kind, its entry otherwise. |
| `taken atoms` | layout.ridgun | 2781 | The atoms a call takes as `c` says. |
| `lent incs` | layout.ridgun | 2788 | The holders of the atoms lent to an entry, made one after another from slot n. |
| `lent inc` | layout.ridgun | 2791 | — |
| `lent before` | layout.ridgun | 2796 | — |
| `grown words` | layout.ridgun | 2762 | Items put on a list, one entry for each: before it, the last first; after it, in their order. The list given to the first call is lent when the code keeps its holder; each call after takes the list the one before gave. |
| `grown from` | layout.ridgun | 2775 | The list the j-th item is put on. |
| `int words` | layout.ridgun | 2858 | On two `Int`s both words: a sum, a difference, a product by one operation that says when the result does not fit (`SetOr`); a comparison, `and`, `or`, `xor` of the words; any other row on the numbers untagged, at 64 bits as the table says, its result tagged when it fits in 63 bits and a number block when it does not. On one, `not`. Anything else takes the entry (`slow`), as do operands that are no words: `asked` are those the build does not know to be words. Label `base` and the next are its own. |
| `int one` | layout.ridgun | 2865 | `not` of one `Int`; any other row of one operand takes the entry. |
| `on words` | layout.ridgun | 2873 | The statements `fast` when every operand asked is a word, else `slow`, which stands aside; nothing is asked when none is in doubt. |
| `marks read` | layout.ridgun | 2880 | Into slot t: not 0 when every operand has the mark of a word. The operands are joined first and the mark is asked of what they give, so the test names a value of its own and not each operand. |
| `int pair` | layout.ridgun | 2890 | An operation on two numbers of which `asked` may be no word: `slow`, the entry, is for one that is a block and for a result that does not fit. |
| `number second` | layout.ridgun | 2906 | Two operands whose order says nothing, a number written second: its mark comes off as the code is built. |
| `unmarked` | layout.ridgun | 2912 | A word without its mark, u the slot it takes: twice its number. |
| `sum words` | layout.ridgun | 2921 | A sum or a difference of the words of two numbers: with the mark off the second the result has the mark of the first, and it fits 64 bits just when the number fits the 63 of a word. Of two known words it is that operation alone, with the entry for a result that does not fit. Of operands in doubt the operation runs first and the marks are read from its result (`sum marks`): on what is no word it gives a word nobody reads. |
| `sum marks` | layout.ridgun | 2932 | The values whose marks tell that the operands in doubt of the sum in slot d were words. The lowest bit of a sum of a and b - 1 is set when both have a mark or neither has: beside an operand known to be a word the sum alone tells, and of two in doubt the sum and one of them. That one is the later made: a value made early may be an operand of every sum of a function, and what reads the conditions a value is under (LLVM does, for each value) would read them all at each. |
| `later slot` | layout.ridgun | 2939 | Of two operands the one whose slot was given later; a place takes the next slot as it is made (`site numbered`). |
| `product words` | layout.ridgun | 2948 | A product: the number of the first by twice the number of the second is twice the number of the result, so it fits 64 bits just when that one fits a word; the mark is put on it. Its lowest bit says nothing of the marks: they are read from the operands, before. |
| `left unless words` | layout.ridgun | 2957 | The way out to where label `base` ends unless all the values have the mark of a word, through slot t; nothing for no value. |
| `or apart` | layout.ridgun | 2964 | The statements `made` with the entry once beside them, where label `base` ends: both ways to it leave that block, an operand that is no word and a result that does not fit. |
| `untagged words` | layout.ridgun | 2971 | A row on two tagged `Int`s untagged, at 64 bits: its result tagged when shifting it out and back gives it again, else the number block of it. |
| `word boxed` | layout.ridgun | 2980 | The raw `Int` of slot r as a value into d: tagged when it fits in 63 bits, else a number block. |
| `real words` | layout.ridgun | 2990 | On two counted values that are both Reals: the row on their bits, a new Real, or a truth value for a comparison; anything else takes the entry. A counted value may be a word (an `Int`, a truth value, unit), so each is first found a block (its low bits clear, and not unit, `repr`), and only then is its first word read and found `real mark`. Once their bits are read, the operands given to the row are let go (`freed`): the new Real is made, not written in place. |
| `reals ordered` | layout.ridgun | 2996 | Whether two Reals stand in an order, a truth value into slot d. |
| `words ordered` | layout.ridgun | 3000 | Whether two words stand in an order, a truth value into slot d. |
| `char words` | layout.ridgun | 3005 | On two characters: a comparison of their words, which stand in the order of their numbers (common/repr). The table has no other row for them. |
| `bool words` | layout.ridgun | 3010 | On truth values (2 and 6): a comparison, `and`, `or`, `xor`, `not` of the words. |
| `bool pair` | layout.ridgun | 3017 | The words of a scalar row between two truth values, its result put in slot d. |

**Why a sum, a difference and a product are one operation of L** (`SetOr`, 03 section 8; FINDINGS E777, E799). The operation gives the word, and
what runs when the result does not fit stands with it: LLVM has it as one operation, x86-64 as the flag its addition sets, wasm32 asks
the signs. Layout asks the operands that may be no word (`words asked`), and an operand the build knows to be one is not asked; the two ways
to the entry leave one block, so the entry stands once. Up to 1.1.68.177 the fit was asked by operations on words written out beside the sum: about 45
lines of LLVM for one sum, most of the time of `opt` in a long function; and for a product by a test that both numbers fit 31 bits, which let the
one product of two such numbers that does not fit a word go through: -2147483648 by itself gave -4611686018427387904. An operation that says
whether it fits has no such border to be written by hand. What the slot held before is lost on both ways, so a generator may write
the result before it asks; the verifier says so of a slot that held a value, and of a way that ends without setting it. Not chosen: an operation of L that gives two results, the word and the truth, since no other statement sets two
slots and every walk would have to know it.

**Why a sum asks its own mark, after it** (FINDINGS E804). The sum of two words runs on `a` and `b - 1`, so its lowest bit is set when both have a
mark or neither has. Beside an operand the build knows to be a word, the sum alone tells of the other; of two in doubt, the sum and one of them
(`sum marks`). On what is no word the operation gives a word nobody reads: the entry is called with the operands. So the test names a value of its own
and not the operands, and that matters to a reader of the code that keeps, for each value, the conditions it is under, as LLVM does: with the
operands asked before the sum, one value added n times in a function stood in n conditions, each read again wherever that value was asked about,
and `opt` took time as n squared: with 60 guards nested the program took 82 s to
build in place of 20. As it is now, `opt` takes 11.2, 26.3 and 68.8 thousand million instructions at 30, 60 and 120 guards (31.4, 90.6 and 303.0 in
1.1.68.177). `llc` takes more than it did, 35.4, 72.8 and 220.1 (19.8, 41.6 and 112.6), as each operation that may not fit ends in a branch of its
own. The two together take less at each size: 4.8, 13.5 and 43.4 s, and 6.9, 15.1 and 44.3 before. Of two in doubt the later made is asked with the sum: a value made early, a parameter above all, may be an operand of
all the sums after it. The word without its mark is also made once for all of them, since nothing decides whether it is needed. A product has no such bit, its
lowest is that of the product of the two numbers; its operands are asked before, joined into one word (`marks read`). Not chosen: the flag and the marks
joined into one condition (LLVM takes such a condition apart again); a test of the shared value once for the function, which needs the
code written twice, for a value that is a word and for one that is not.

**Why a lent operand gets its holder where the entry is called.** A value a row call takes (`OperandGiven`) and the code reads again after it is lent (`OperandLent`, stage 8): the holder its entry takes is made just before the entry is called (`lent incs`), on the slow path only. On the words, two tagged `Int`s, nothing is taken, so the sum of a number read again makes no holder and tests nothing more. Before, the holder was made before the operation, with a test of the tag of the value (a holder of a tagged `Int` is nothing): one more test of the same value per operation. A Real made on its bits takes nothing either: the operands given are let go once their bits are read (`freed`); before, they were kept, and a sum of Reals in a loop kept every Real it was given (3 million steps did not run in 100 MB).

## Groups held as lanes (ASSUMPTIONS A186, A188; FINDINGS E501)

**Why.** A group of M is a value of type `Lanes`, not a block; L keeps it as a slot of lanes (`lfn_lanes`, `lanes slot`: the kind of element and the number of lanes of each place of that type), and an operation on lanes stays one statement, `Set k (OnLanes o operands)` (`lanes words`). Layout gives the operation what only layout knows: for a row read, the address of the first element of the tensor (`data address`) and the offset of the row (`row offset`: a constant when the index and the count of rows are numbers and the index is below the count; else the index untagged, checked below the count once, `IndexOutside` where it is not, times the bytes of a row); for a look-up, the address and the count of elements of the table (`count word`: a number when the type writes every size, `place counted`); every other operand as the word or the slot of lanes it is (`lane word`: an Int untagged, a number an immediate). A group stored, returned or handed to a call becomes a tensor made where it leaves (`MadeLanes` in `made words`: a tensor of its size, then one `StoreLanes` at its first element). Slots of lanes share a number only with slots of the same lanes (`slot kind`: a word, an address, or a kind of lanes; the painter frees and takes numbers by kind), so no word is ever put in a slot of lanes. How a target holds lanes is not decided here: one form of L for every target, and each generator says how it writes it (`written for`, back/lir/expansion). Not chosen: the address of each group given to a definition of the instruction (A184, the line before: every group in memory, a tensor for each conversion of widths and each row read, FINDINGS E501); the row of a table copied into a new tensor (a copy where the row is a place inside the table: FR-COMP-047 point 3); the count of a table always asked of the runtime (`rg_tensor_count` where the type writes the count).

**Why a function of L says the lanes it gives back (ASSUMPTIONS A189).** An operation gives back a group as lanes; the result type of M (`mfn_result`, `Lanes el n`) is read once by layout into `lfn_gives` (`lanes given back`), so a target knows the type of what the function gives back without reading its returns. Its parameters of lanes need no field of their own: a parameter of type lanes has a slot of lanes like any other place (`lfn_lanes`, its number below `lfn_params`). A closure entry and a loop taken out give back a word (`Nothing`).

## The shape of a numeric tensor, read in place (FINDINGS E389; FR-COMP-047)

**Why an element is read and written where it lies (FR-COMP-047 point 1; FINDINGS E389).** An element read or written at one index on each axis was a tuple of its indices made, an entry of the runtime called and the tuple freed, for the place, a load or a store and a check of each index: work whose offsets the layout of a tensor fixes (common/repr), as the reads of its shape. So the layout writes it (`element read words`, `element written words`): the number of axes compared with the number of indices, each index checked below the size of its axis as `row offset` checks a row, the place each index times the sizes after it, the element loaded at its kind (widened by its sign, as in a loop) or stored (narrowed). The entry stays for what the words do not decide, in the branch that does not hold: a tensor of other axes than indices (the entry gives a part of it, or stops), a kept axis, a tensor whose kind the function does not know (`elem known`), and a write whose value is not an `Int` in a word of the kind's range (an `Int` past 63 bits, a Real, a value out of range, for which the entry stops with the range of the kind: the text of each range keeps one home, the runtime). Not chosen: the texts of the ranges written in the compiler too (two homes for one fact); the element read at the kind M gives without the count of axes (a tensor whose type writes no axes may have more, and the entry gives a part of it); a write that always takes the entry (the common write of a small number pays a call and a block).

**Why.** The number of axes of a tensor, the size of each and the address of its first element are words at offsets the layout of a tensor fixes (common/repr): the build knows the work, so it writes the reads and calls nothing (`axes count`, `axis size`, `data address`). A tensor of 1, 2 or 4 bytes an element keeps its axes in the first words of its data; any other in a vector of its own. Which form a tensor has is read from the kind in its header (`packed into`) once for each access, into a slot that each reader of the access takes (`axes count`, `axis size`, `data address`, `elements counted`): the read costs a load, a shift and a comparison, where the call cost a call and the same reads inside it. Not chosen: each reader telling the form itself (the header read and shifted again by each, four times for an element of a tensor of two axes). The rank a tensor pattern asks and the sizes it binds are read in place too (`axes count`, `part found`), the same words for a tensor of numbers and one of values (E813: one of values was lists of lists, and each reader had a second way for it). Not chosen: the entries `tensor_rank` and `tensor_part` (a call for a few loads); the runtime keeps those functions for its own entries of each kind. An `Int` at the width of a kind (`e as U8`) is cut where it is held when it is held in a word (`width words`): its tag tested, its number cut by the rule of the kind (`width cut`, the same words a loop cuts with) and made an `Int` again (`element valued`); only a boxed `Int`, a Real and a value take the entry `at_width_*`. Not chosen: the entry for every width (a call where three or four words do the work); a cut of a boxed `Int` in L (a load and a test more for a value a program seldom holds, whose cut the runtime already writes). Not chosen: the form told by the element kind M gives (`MElem`), which would make the shape of a tensor depend on the type the lowering saw and not on the block; a table of offsets for each kind in the runtime (the layout in two homes). A `Shape` of M is laid out by the same words (`shape words`): the size of an axis is the word, tagged as an Int (`int tagged`); the count of the elements is read in place too (`elements counted`): of a tensor of words the length of the vector of its data, one load after the load of the vector; of a packed tensor the product of the sizes of its axes, the words after the first of its data, in a small loop of L as long as its number of axes; the copy back after a loop reads its count in the four slots after the nest (`nest next`), which the loop counts in the slots it gives, so the code after it numbers its own past them. Not chosen: the entry that counted them (`tensor_count`, gone: a call for two loads, or a short product); the product of the sizes kept in the header of a packed tensor (a second home for a fact the sizes already hold, written by every function of the runtime that makes a tensor); a check of sizes compares the number of axes and each size with its atom in place and calls `shapes_differ` only when one differs (`size held`, `axes held`); a tensor of one axis checked against more sizes, those after the first numbers, is read as rows of them, as a part of it is read (FR-COMP-034 point 13): its size a multiple of their product, and that product times the first when it is a number, else `rows_not_whole` (`sizes checked`, `rows held`, `first rows`); not chosen: refusing a tensor of one axis there (a program that reads a flat tensor by rows, which the language allows, would stop where it used to run), or no check of a value whose type writes no sizes (a loop would then read past its end, FINDINGS E503); so a loop whose sizes the types write checks nothing and one that does not checks once, before it (E502). The space of a loop is its atoms, untagged once before it (`space words`, `size word`), and an output made new takes the shape of the first tensor its loop reads at the element or at all its axes (`shape source`, `outs before`); a loop that makes a tensor and reads none of the sizes of its space is refused by the verifier of M (`loop faults`). Not chosen: the space as the axes of a tensor read at run time (`space checked`, `place checked`, `size checked`, gone), which compared two tensors whose sizes the build had stated.

**Why a function value that took nothing is an entry of the pool (FINDINGS E679).** Its block is its header and the address of its code, the same words each time, as the block of a constructor with no part is. The rule is of what a value holds, not of what it is: one that holds no part is one value, never made and never let go. The entry says the function (`PoolValue`), so two mentions of one function are one entry, and its number in the link is of the name of the function, not of its place. Not chosen: lifting the block out of the loop that makes it, which leaves one block for each call of the function around it and a holder to count.

**Why the second entry gives a holder by the rule of every holder added (FINDINGS E509).** A part of a function value of type `Int` is a block only past 63 bits; every other holder added in L tests the low bit first and calls the entry only for a block (`kind count words`). The second entry called `value_inc` for every `Int` part at every application of the value, a call the build knew it did not need (FR-COMP-047), which the function it calls then let go by the test. One rule, one leaf: `part held` uses `kind count words`. Not chosen: a test written in the second entry for `Int`s alone (a twin of the rule); leaving the call (a call of the runtime at every application of a function value that took an `Int`).

**Why each output of a loop has slots of its own for its copy back (FINDINGS E510).** A loop that writes several tensors each read at other places copies each back after it; the count of the elements of each is read by `elements counted`, whose two labels are numbered from its slots. With the slots after the nest shared by every output, two copies bound one label twice (commit 32). Output j now takes the five slots from `nest next` + 5 j, and the loop reserves five for each output. Not chosen: labels numbered from a counter of the function (layout numbers labels by slots of their own, so no two leaves need to agree on a counter).

**Why a place is one of three, on each axis (the design session's ruling of 2026-12-20, E472).** A tensor read or written by a loop is at a place: for each of its axes, the whole of an index of the space, a part of one from a first place, or fixed at an index. The fact is in the place, axis by axis, and nowhere else (law 3): "this tensor has the sizes of the space" is every axis whole, one to one with the indices, and the size of a new tensor comes, index by index, from the size of the index it is the whole of. So a new tensor at axes is made from the sizes of the space (`sized words`, the entry `tensor_sized`), not from a tensor of those sizes the loop happens to read: a loop over a range of rows reads no tensor of its own sizes. The entry `tensor_axis_set` that set one size at a time on a copy is replaced (law 7). Each tensor is addressed by its own strides (`place laid`), so a part and a fixed index cost a sum before the loop, nothing inside.

**Why a tensor made apart takes the elements its loop does not write (E472).** A tensor written in place and read at other places by the same loop is written into a tensor made apart, then copied back whole. When the place writes only some elements (a part, a fixed index, a place a value gives), the copy back would write zeros over the others; so the tensor made apart starts as a copy of the tensor (`copy apart`), and only a place that writes every element skips it. Each copy has its own slots and labels (`nest next` counts two copies for each output).

**Why a fixed load in a shared slot is read before its `Repeat` (16 R14, FINDINGS E520).** Layout writes the words of a tensor it reads (its header, its data address) into the slots a round shares with its other words, so the slot a load sets is set many times in the `Repeat`, and the load could not stand before it. The word is the same every round: the address it is read from is not set in the `Repeat`, and the word cannot change while the value lives. So the load is read once before the `Repeat` into a slot of its own, and its place in the `Repeat` is a copy, which LLVM and `slots shared` make nothing. A slot so copied holds that word until the `Repeat` sets it again, so the data address read from it is read once the same way. Moving the loads only (the rule before) leaves every such word inside; renaming the slots in layout would need a slot for each word of each tensor, which `slots shared` already gives for free.

**Why a load under a test moves only when its mark says it is valid for every value (16 R14, FINDINGS E522).** A load under a test is valid before the `Repeat` only when its address is valid wherever the value lives. The layout knows which loads are so where it writes them: a load it writes with no test before it (the header a choice on the constructors of a type held only as blocks reads first, a part of a tuple, the code of a function value, a field of a tensor or a region) is valid for every value its slot may hold (`EveryValue`); a load it writes after its own test (the header read once `on block` told a counted value a block, the headers the equality of two Reals reads once both are found blocks, a list read once a test told an item a list, a part only the constructor a test chose has, a part of a tuple, which a member test of a union may have chosen) is valid there only (`AfterTest`). A counted value may be a word (an Int given where the type is a variable, unit, a constructor held as a word), so the header read after `on block` was marked wrong: moved before that test, it read the word as an address (`list contains xs 64`, and the compiler built by itself, stopped there). The mark is the one home of the fact, written where the test is. Not taken: the slots of kind `Ptr` (`lfn_ptrs`), which say a value on the heap, not a block; a map of the slots whose type is always a block (a tensor, a region), which the type of M cannot say of a counted value that is surely a block (a value of a type of constructors held as blocks) and which would keep that header in each round.

**Why a word that may change is read once where no round writes (16 R14, FINDINGS E688).** The address of the elements of a list may change, because the vector grows, so each round read it again, also in a round that writes nothing. What can change such a word is a store or a call, and both are statements of L. So a `Repeat` with none on a path that goes on (`writes nothing`) reads the word once, by the same rules as one that never changes: the mark says where it lies (`Changing EveryValue`, `Changing AfterTest`). A path that stops the program may call the runtime, for nothing is read after it. Not chosen: to ask only for stores that may reach that address, which L does not say of a call; to leave it to the tools, which cannot tell that the word may be read before the test of the round, and x86_64-elf has none.

**Why a word is read before a `Repeat` once (16 R14).** Each use of a tensor in a round writes its own loads of the header (its axes, its form, its data), so a round of three uses of one tensor held six loads of the same word, and each went before the `Repeat` into a slot of its own: six slots alive across the loop for one word, and a load each. The rule of R14 is that what cannot change is read once; the same address from the same slot before the `Repeat` is the same word. So the first load of an address before the `Repeat` takes a slot, and every later load of it is a copy of that slot (`word read before`), which the packing of slots takes away. Not taken: merging the loads in M, which does not see the header words the layout writes.

**Why the number of an operation on lanes is read from its block, not given by the runtime (FINDINGS E547).** An `Int` past the 63 bits of a word is a number block whose second word holds it (`number bits offset`, the fact the runtime reads in `rg_int_of`). `lane word` read it by a call of `element_word`, which did that read and nothing more for a kind of words (the cut to the kind is the generator's, as on the other arm). A call empties every register of lanes: in the turn of eight rows of AES the copy of the round calls it for the number of each row, so LLVM kept the eight groups of the rows in memory across the calls on every path, and the turn ran 1031 ns a page of 4 096 bytes in place of 637 measured with no call. The read after the test that told the value a block (`Fixed AfterTest`) gives the same word with no call. Not chosen: the entry declared `cold` (684 ns, and false where `atoms before` calls it before every loop) or read-only (755 ns: the calls stay).

## Why a step a bounded round knows is written with no test (16 R19)

The layout writes the test of a step and its other path (the check of a place, the test that an `Int` is a word, the path to a big number, the count of a holder of such a number) where the step can stop or leave the word. It asks first whether that is known when the program is built (`fs_numbers`, back/lir/extents): an index or a count with an extent is untagged with no test (`known word`, `index word`, `count words`); an operation whose result has an extent is written on the words, a sum as `a + b - 1`, a difference as `a - b + 1`, any other on the numbers untagged, and a comparison of known words compares the words (`word step words`); a number is cut to the kind of an element with no question when the kind holds its whole extent (`element holds`); a place inside the axis of its tensor is not checked against its size (`place inside`, `axis placed`, `row offset`: the count of a row read or written is the rows of its tensor, axis 0). The entry of a bounded round is one source of an extent; an element of a tensor of bytes, a size and a number written are others, so a function that is no round gains the same (E648). Every step with no answer is written with its test: one path, one question.

## `lib/back/lir/extents.ridgun` (208 lines)

What the whole numbers of a function can be: for a place that holds an `Int`, the lowest and the highest number it has on any run, when the build can tell. An `Int` is a word, or a block of a number of any size; a place with an extent is a word on every run, so the layout asks nothing of it: no test of its tag, no path to a big number, no holder. An extent comes from where the number does: a number written, a parameter the entry of a bounded round asked (16 R19), an element of a tensor of bytes, a size; and it goes through each operation by what the operation does to the ends. A result that could pass the ends of a word has none. Not chosen: a set of places known words, each operation with a rule of its own for when it stays one (up to 1.1.68.171). A set says that a byte is a word and not that it is below 256, so nothing could be said of a byte times four, and each step of a walk over bytes kept its test (FINDINGS E648).

| Function or type | Line | What it does |
|---|---|---|
| `Extent` | 28 | The lowest and the highest number a place has. |
| `NumberFacts` | 32 | What the layout knows of the numbers of a function: what the entry of a bounded round asked, the numbers beside those it asked (`numbers beside`), the sizes the body reads (`sizes read`), and the extent of each place that has one. |
| `facts told` | 40 | The facts of a function, its statements read in the order they run: a place is bound before it is read, so one walk is enough. A parameter of a join takes a value on each way in and has none. |
| `word asked` | 49 | A parameter asked a word is `word margin` from both ends of the words. The ends of a range of items are places of a list, or its count. |
| `place counted` | 1870 | A place that holds how many items a list has: a number no address reaches. |
| `extent noted` | 60 | — |
| `extent of` | 67 | — |
| `known word` | 74 | Whether an atom is a word on every run. |
| `place inside` | 78 | Whether place a on axis j of list or tensor x is inside its size in every round (16 R19, `PlaceInside`). |
| `row inside` | 83 | Whether row a is below the count c in every round. |
| `asked inside` | 87 | Whether the entry asked a place inside a size: a number that moves, or one beside it. |
| `within size` | 95 | Whether every number place a can be is a place of an axis of the size a type writes: an element of a tensor of bytes on an axis of 256, a number written. |
| `extent given` | 102 | The extent of the `Int` a right side gives. |
| `element extent` | 114 | The numbers of an element of fewer bytes than a word; one of eight bytes may be past the words. |
| `element holds` | 121 | Whether an element of kind el holds every number of an extent, as it is. |
| `pair extent` | 130 | The extent of an operation on two whole numbers: of a sum or a difference the entry asked, the words; of any other, what the ends of the two give. |
| `sum asked` | 137 | Whether the entry asked the sum or the difference of a number and a word (`SumStaysWord`). |
| `ends worked` | 145 | What an operation makes of the ends of its operands, by the table of scalar operations: each is as the operation of 64 bits gives it, so one that wraps, or reads the bits of a number below 0 as a number, has no extent. A count of a shift is a number written, below the bits of a word. |
| `is fixed` | 158 | — |
| `is shift` | 161 | — |
| `in words` | 165 | An extent, when both its ends are words. |
| `products between` | 171 | What the products of two extents go between: their corners, when each is a number of its own. |
| `times in words` | 182 | The product of two words, when its size is at most 2 to the 62; it is asked by a division, as a product past 64 bits gives another number, which may be a word: 255 times 2 to the 56 gives one. The sum and the difference of two words are below 2 to the 63 and need no question. |
| `corners` | 189 | The extent from the least to the greatest of some numbers. |
| `size without sign` | 195 | — |
| `rest extent` | 202 | What is left of a division by a number of size n: it has the sign of the number divided, and is nearer to 0 than n and than that number. |
| `bits both` | 206 | The bits two numbers share: none above those of one that is not below 0. |
| `bits either` | 215 | The bits of either of two numbers: every number of as many bits as the longest end has, and those below 0 when an operand may be. |
| `power above` | 224 | The least power of two above n, from p up. |

**What layout writes aside** (FINDINGS E815, ASSUMPTIONS A220). The entry beside a form on words (`or apart`, `on words`, `int words`, a number brought to a width, an element of a region written), a holder of an `Int` that is a block (`kind count words`), the block of an `Int` its word does not hold (`word boxed`), and every stop (`run ended`, `Stop`). Not aside: an entry some type of value always takes, as the element of a tensor whose kind no type tells, or a new block when none can be taken again. Those are ways of their own, taken by every run of a program that has them, and counted as such. `HolderChange` says what a count does, one holder more or one less. The entry that does it to a value and the one that does it to a number are two answers to that (`value counted by`, `number counted by`), and no caller names an entry.

**Why a result of parallel pieces is stored by the code of the program** (`piece placed`, `PutAtPlace`; design 16 R15, FINDINGS E721). Each piece owns the places it writes, so nothing has to be asked: the address of the first place, the index, one store. The address is read from two words of the block that never change, so a loop reads them once. The place takes the holder that comes with the value, and one is made only when the code reads the value again. Not chosen: the entry of the runtime that did it until this version. It read the header of the block at each result, and that line of memory is the one all the pieces write when they take and let go of the block, so the processors sent it to each other for each element.

## `lib/back/lir/together.ridgun` (103 lines)

Two functions with one call between them are one (07, stage 9). The passes of M make a function that asks a fact, and another that knows it (16 R19, R21); most often the first is the only one that comes to the second and does nothing else. Apart they are two frames, two names and a call. M cannot say them as one, as a `Join` there is not recursive and the second is a round; L can, as a round is a statement. Which functions these are is read of the graph of calls (middle/opt/callgraph, `asked alone`). Here the statements of the second stand where it was called: its slots and its labels go after those of the first, the words entered are set first, and a return sets the slot of the result and leaves. A function it calls last is then called with its frame there: the frame of the first was there before. The functions, each of those named laid where it is called and not on its own. The name in M of a function of L.

| Function or type | Line | What it does |
|---|---|---|
| `functions joined` | 21 | The functions, each of those named laid where it is called and not on its own. |
| `called link` | 30 | The name in M of a function of L. |
| `stands inside` | 35 | — |
| `call joined` | 39 | A function with the one it calls laid in it, when that is one of the table: a function that calls one of them calls nothing else. |
| `laid inside` | 45 | The function of the table a statement calls. |
| `named inside` | 51 | — |
| `fn holding` | 57 | Function f with the statements of g where it calls it. |
| `call opened` | 69 | A statement with the call of function g replaced by its statements, whose slots begin at n. A call in the last place stays there: what they return is what the function returns. |
| `words entered` | 76 | The words of a call in the slots of the parameters, from slot n. |
| `return sent` | 80 | A statement that gives a result to slot d and leaves block `end` where it returned; what it called last it calls, then leaves. |
| `numbers raised` | 88 | A statement with every label raised by `labels`, and by `slots` the number of a block a loop of the function made, which is that of a slot. |
| `reach raised` | 98 | — |

## `lib/back/lir/described.ridgun` (73 lines)

What layout reads of each constructor of a program: the text of its name, its number, its parts, the word of one of a primitive type, whether its type is mutable, which of its parts are reals. What layout reads of each constructor: the text of its name, its number in the program, its parts, the word of a constructor of a primitive type, whether its type is mutable, and which of its parts are reals; nothing for a symbol that is no constructor of a type of the program. The constructors are numbered in the order of their types, by the number of each type, and in each type in the order they are declared: a value of a constructor is told from the values of every other type (a value of a member of a union is the value itself, ADR-0039), the constructors of one type keep their order, and the types every program has, numbered first, number theirs alike in every program, as the runtime reads them (`values ir`).

| Function or type | Line | What it does |
|---|---|---|
| `ctor facts` | 29 | What layout reads of each constructor: the text of its name, its number in the program, its parts, the word of a constructor of a primitive type, whether its type is mutable, and which of its parts are reals; nothing for a symbol that is no constructor of a type of the program. The constructors are numbered in the order of their types, by the number of each type, and in each type in the order they are declared: a value of a constructor is told from the values of every other type (a value of a member of a union is the value itself, ADR-0039), the constructors of one type keep their order, and the types every program has, numbered first, number theirs alike in every program, as the runtime reads them (`values ir`). |
| `owned in` | 36 | Whether the type a constructor is of is in the table; False for a symbol of no type. |
| `ctors numbered` | 41 | — |
| `ctor numbered` | 44 | — |
| `numbers of` | 47 | — |
| `ctor fact` | 50 | — |
| `truth word` | 56 | 1467 |

## `lib/back/lir/linked.ridgun` (159 lines)

The numbers of the names that do not move from one build to the next (ADR-0015 rule 2; `names linked`, back/lir/compose): of a symbol, the hash of its module and its words; of an entry of the pool, the hash of its content; and two that meet. The key of each module of the rows, by its number: the one home of what makes a module one.

| Function or type | Line | What it does |
|---|---|---|
| `module keys` | 25 | The key of each module of the rows, by its number: the one home of what makes a module one. |
| `module key put` | 28 | — |
| `Linking` | 35 | What a symbol is named by in the link: the rows, the signatures, the key of each module; and the number of each symbol in its link name, found once for a row, however many names of L hold it. |
| `linking of` | 37 | — |
| `link sym` | 44 | The number of a symbol in its link name: the hash of what makes its module one module, of its own words, and of the name of its row of the registry. |
| `link number` | 49 | — |
| `sym link text` | 58 | A module is one by its key in the rows (stage 3b, `module key`), not by its words: two files of one stem in two folders are two modules of the same words (A45), told apart by their keys. A symbol with no declaration is said by its number behind `?`, a text no key spells: no function has that name, and the link refuses the call of it by it (`names missing`). |
| `signature key` | 64 | The types of a function, each of its types by the text of its own symbol; nothing for a row of another kind. |
| `type link text` | 72 | A type by the texts of its symbols, whose numbers move from one build to the next; each part between brackets, so no two types write one text. |
| `head link text` | 77 | — |
| `key text of` | 91 | The key of a module in a link text. Stage 3b gives every module its key (`module key`); a module with none is said by its number behind `?`, as a symbol with no declaration is, a text no key spells, so two such symbols of one word meet and `link faults` refuses them (law 5). |
| `written key` | 98 | What tells apart two declarations of one module and words: the name of a row of the registry (the rows of no words, each an entry of its own); nothing for any other. |
| `pool numbers` | 104 | Each entry of the pool, by its place, with its link number. |
| `pool linked` | 110 | The pool with each entry under its link number, and what it points at by theirs. |
| `pool number` | 115 | The number of an entry of the pool in its link name: the hash of its content. |
| `pool content` | 120 | What an entry of the pool holds, whole, the entries it points at by their link numbers, which the pool holds before it (`pooled`). |
| `hash kept` | 124 | A hash kept to the words a tagged Int holds and to no sign, so a symbol holds digits alone. |
| `link renamed` | 127 | — |
| `parts renamed` | 135 | — |
| `made renamed` | 138 | — |
| `mname renamed` | 144 | A name of a function of M with each symbol in it as the link knows it, by its text and not by its number. |
| `pool renamed` | 175 | A form points at the entry of the text of its name, a block of a constructor at that of its form, a block of a function at the function. |
| `renumbered entry` | 185 | The link number of entry k of the pool. Stage 9 pools every entry a name of L or a block of a constructor reads before it (`pooled`); an entry it did not pool keeps its place for a number, which names no symbol of the object, so the link refuses the program (law 5). |
| `functions met` | 191 | Two functions of the program whose link numbers meet: an internal error at the declaration of the second. |
| `pool met` | 199 | Two entries of the pool whose link numbers meet: an internal error at the first declaration, as an entry has no place. |
| `met` | 209 | What a link number names, kept the first time; a second thing of the same number is a fault at each of the places given. |

## `lib/back/lir/numbered.ridgun` (76 lines)

The values file of the runtime (07: the runtime reads the numbers of `repr` from a file made from it), as text of LLVM. LLVM IR, one function for each number the runtime reads, and for each constructor of the program its header, the text of its name, a block of the pool, and its form. The runtime's `core/repr.ll` is this text for a program with no declaration of its own: the constructors of the types every program has. A member of a union is no constructor of a block: its value is the value it holds (ADR-0039).

| Function or type | Line | What it does |
|---|---|---|
| `values text` | 21 | LLVM IR, one function for each number the runtime reads, and for each constructor of the program its header, the text of its name, a block of the pool, and its form. The runtime's `core/repr.ll` is this text for a program with no declaration of its own: the constructors of the types every program has. A member of a union is no constructor of a block: its value is the value it holds (ADR-0039). |
| `numbers of values` | 33 | The numbers of the words of a value the runtime reads by a name: each from the function of the compiler that says it. |
| `number line` | 74 | — |
| `ctor lines` | 79 | A constructor of a primitive type is a word, and has no block. Any other has the text of its name and its form (common/repr), whose address the blocks the runtime makes of it hold. |
| `in blocks` | 100 | Whether the values of a constructor are blocks. |
| `init lines` | 107 | The address of its name in the form of each constructor, and of its form in the block of each with no part, written when the runtime starts (`rg_repr_init`, called by `rg_runtime_init`): an address in a word of data is no constant every target can write (an address of wasm32 has 32 bits), and a store of it is. |
| `address stores` | 112 | — |
| `alone lines` | 123 | A constructor with no part is one block of the pool, the same for every value of it. |

## `lib/back/lir/tracing.ridgun` (274 lines)

The walk of the ways of a function of L: the slots set on each, the labels it binds, and what it breaks of the rules of L (07 stage 9). Every label is bound by one statement of its function; every `Leave` names a `Block`, and every `Again` a `Repeat`, around it; every slot is below the size of the frame and is set before it is read on every path; every call of the runtime has the operands its row takes; a call that stands aside, in an `Aside` or in the `rest` of a `SetOr`, is of an entry of the runtime that keeps the registers of who calls it or ends the run (`eu_aside`); the slot of a `SetOr` held nothing before it, and its `rest` sets the slot on every way to its end. What a path holds is the set of slots set on it; an `If` goes on with the slots both arms set, a `Block` with those of every way out of it, a `Repeat` with those its body sets when it ends. A path that ends (`Return`, `TailTo`, `TailPtr`, `Trap`, `Leave`, `Again`) holds every slot. A path keeps the slots it set in their order (`SetPath`), so where paths meet only what they set since they parted is compared, and it costs that, not every slot of the path. Every label is bound by one statement of its function (`ls_labels`, the labels bound so far on the walk, both arms of each `If` included): a back end names a block by its label. `ls_unset`: every slot read on a path that has not set it, the slots a statement needs from what runs before it (`slots handed`). `ls_before`: the slots set before each statement that holds others, by its number in the order the walk meets all of them (`ls_count` the next), which is the order `loops apart` meets them in. Only such a statement can hold a loop, so a run of n statements keeps no set for each of them. `ls_links`: the number of the next link of a trail.

| Function or type | Line | What it does |
|---|---|---|
| `LSeen` | 30 | Every label is bound by one statement of its function; every `Leave` names a `Block`, and every `Again` a `Repeat`, around it; every slot is below the size of the frame and is set before it is read on every path; every call of the runtime has the operands its row takes; a call that stands aside, in an `Aside` or in the `rest` of a `SetOr`, is of an entry of the runtime that keeps the registers of who calls it or ends the run (`eu_aside`); the slot of a `SetOr` held nothing before it, and its `rest` sets the slot on every way to its end. What a path holds is the set of slots set on it; an `If` goes on with the slots both arms set, a `Block` with those of every way out of it, a `Repeat` with those its body sets when it ends. A path that ends (`Return`, `TailTo`, `TailPtr`, `Trap`, `Leave`, `Again`) holds every slot. A path keeps the slots it set in their order (`SetPath`), so where paths meet only what they set since they parted is compared, and it costs that, not every slot of the path. Every label is bound by one statement of its function (`ls_labels`, the labels bound so far on the walk, both arms of each `If` included): a back end names a block by its label. `ls_unset`: every slot read on a path that has not set it, the slots a statement needs from what runs before it (`slots handed`). `ls_before`: the slots set before each statement that holds others, by its number in the order the walk meets all of them (`ls_count` the next), which is the order `loops apart` meets them in. Only such a statement can hold a loop, so a run of n statements keeps no set for each of them. `ls_links`: the number of the next link of a trail. |
| `SetPath` | 41 | A path of a function: the slots set on it, the same in the order it set them, the last first, and how many. |
| `SetTrail` | 46 | The slots a path set, the last first, as a chain of links, each with a number no other link of the function has: the paths that part at a statement go on from one trail, so what a path holds is shared, and a list shared is copied when it grows; a chain shares what is before and grows in one step. Two trails are one from the first link of one number on. |
| `LScope` | 50 | What is around a statement: its function, how each entry of the runtime is called, whether the statement stands aside, and the labels of the `Block`s and of the `Repeat`s it is in. |
| `seen from` | 53 | A walk that starts with the slots of `start` set. |
| `stmts seen` | 56 | — |
| `slots noted` | 60 | The slots set before each statement that holds others, with those before s when it is one. |
| `stmt walked` | 66 | What the verifier of L has seen after a statement: the slots given a value on the path, and the faults. |
| `fault met` | 101 | A fault met on the way, the last first. |
| `held before` | 106 | The slot of a `SetOr` that held a value: a way out of its `rest` would leave that value to be read, which the operation may have written over. |
| `rest seen` | 112 | The walk at the end of the `rest` of a `SetOr`, which has set its slot when a path comes here. |
| `block seen` | 117 | — |
| `falls out` | 125 | A path that reaches the end of a block goes on after it. |
| `leave noted` | 130 | — |
| `named in` | 135 | — |
| `path ended` | 140 | — |
| `label bound` | 144 | Label l bound by a statement: a fault when another statement of the function bound it before. |
| `arms met` | 151 | What goes on after an `If`: the slots both arms set; an arm that ended adds nothing. The second arm started from what the first found, so it holds the faults and the ways out of both. |
| `WayOn` | 160 | The path a walk is on, and whether it ended: all that is asked of the walk before a statement that holds others once they are walked. It is taken out before, and the walk goes on whole with nobody else on it: its lists and maps grow in place, where a walk kept for after would have each copied inside. |
| `way of` | 162 | The path a walk is on and whether it ended, taken out before the statements inside are walked. |
| `paths met` | 168 | The walk that goes on where paths meet, the one that came last in front: with the slots every one of them set. With no path nothing goes on, and what follows is walked from `base`. The walk goes from the inside out and back, so a path that came before parted from what is met so far where that path went on alone: each link is left behind once, however many paths meet. |
| `path joined` | 175 | The path of the walk met by another: of the slots it set since the two parted, those the other set too. What stands before that point is of both. |
| `trail parted` | 186 | The slots of trail a, of n links, that stand after the last link it shares with trail b, of m, the first of them set first; and the trail the two share. |
| `trail grown` | 194 | One link more on the trail of the walk, for slot k, which its set holds from here on. |
| `operands read` | 199 | — |
| `operand read` | 202 | — |
| `slot given` | 212 | — |
| `result given` | 219 | — |
| `straight call` | 224 | A call of a function of the program where the statement stands aside: such a call keeps no register of its caller's. |
| `rt count` | 231 | A call of entry e given n operands: the number its row takes, and where it stands aside an entry that keeps the registers. |
| `lanes set` | 244 | The form of lanes (ASSUMPTIONS A186): an operation on lanes sets a slot that holds lanes; any other value sets a slot that holds none, but a slot of lanes copied into one of the same lanes; the operands an operation reads as groups are slots that hold lanes, the lanes stored are a slot that holds them. |
| `return checked` | 260 | What a function gives back (A189): the lanes it says, from a slot of those lanes; a word when it says none. |
| `lanes form read` | 268 | — |
| `lane operand read` | 271 | — |

## `lib/back/lir/hoisting.ridgun` (250 lines)

The loops over elements of a function taken out, each a function of its own, and the one block of its frame for the words of its calls (07 stage 9). A function of L with each statement that holds a loop over elements and can run alone taken out (the smallest such statement around each loop), and the functions of those statements. A statement taken out becomes a call of loop k of the function: the slots it reads before it sets them go to a block of words, the function of the loop reads them into its own slots (each one higher: its slot 0 holds the block), runs the statement, and writes back those it sets on every way out, which the caller reads again (`slots handed`). The statement runs on the same values in the same order as in place. The block lies in the frame of the function (`FrameBlock`, set at its start, `frame set`), as large as its largest call: a call of a loop reserves nothing, also in a round (16 R12) that calls a loop each time. What the walk knows of the statements of a list once it has met them, so that a statement asks

| Function or type | Line | What it does |
|---|---|---|
| `LoopsTaken` | 28 | A function of L with each statement that holds a loop over elements and can run alone taken out (the smallest such statement around each loop), and the functions of those statements. A statement taken out becomes a call of loop k of the function: the slots it reads before it sets them go to a block of words, the function of the loop reads them into its own slots (each one higher: its slot 0 holds the block), runs the statement, and writes back those it sets on every way out, which the caller reads again (`slots handed`). The statement runs on the same values in the same order as in place. The block lies in the frame of the function (`FrameBlock`, set at its start, `frame set`), as large as its largest call: a call of a loop reserves nothing, also in a round (16 R12) that calls a loop each time. |
| `LoopFacts` | 36 | What the walk knows of the statements of a list once it has met them, so that a statement asks nothing again of the statements inside it and each statement is met once (FR-COMP-047 point 11): as made, whether they write an element (`lf_elems`) and hold a loop that writes elements (`lf_loop`); as written, the least depth of a statement that binds a label one of them leaves or goes back to (`lf_reach`), whether one returns (`lf_returns`) and whether one touches a slot of lanes (`lf_lanes`). |
| `Taking` | 42 | The walk that takes loops out: the functions of the loops, the words of the widest call, the number of the next statement met (as the verifier numbers them), the slots set before each that holds others (`ls_before`), the depth of the list it is in, the depth of the statement that binds each label around it, and what it knows of the statements met so far in that list. The statements made are not in it: they go with it, apart, so that each is put after those before it in place. |
| `loops apart` | 50 | A function of L with each statement that holds a loop over elements and can run alone taken out (the smallest such statement around each loop), and the functions of those statements. One walk of the verifier gives the slots set before each statement (`ls_before`), and one walk of the statements takes the loops out. |
| `frame set` | 60 | The block of words the calls of the loops taken out hand their slots through, in the slot after those of the function, set at its start: one block for every call, as wide as the widest. |
| `stmts apart` | 67 | The statements of a list with the loops taken out of them, in their order, and the walk after them, which knows of this list alone. |
| `stmt apart` | 72 | A statement met: one that holds no statements is put after those made, with what it is; one that holds them has its insides walked one level deeper, then is settled (`statement settled`). |
| `statement settled` | 106 | A statement whose insides are done (`tk` the walk before it, `after` the walk after its insides, with the loops taken out of them, `made` the statement with them, `own` what the walk knows of it): when `made` still holds a loop and the statement as written can run alone (`loop stands alone`), the statement as written is taken out whole, the loops inside it with it, and is a call that writes no element. The function of a loop has a version for each level, so a loop inside it has them too: taken out again it would be a call at each turn, and a call it holds would hand over the block of words of the caller, a slot the function of the loop does not have. Both walks number the statements in one order, so one with no number of the verifier is a fault of stage 9, said by the verifier of L. |
| `loop stands alone` | 122 | Whether a statement of depth d can run as a function of its own, by what the walk knows of it: it returns from nothing, every label it leaves or goes back to is bound by it or by a statement inside it, and it touches no slot of lanes (the block it is handed holds words). |
| `loop reach within` | 125 | Whether the least depth of a binder of the labels a statement leaves is d or more; true for a statement that leaves none. |
| `loop facts none` | 129 | What the walk knows of no statement. |
| `loop facts of` | 136 | What one statement is by itself, not the statements inside it: whether it writes an element, the depth of the statement that binds the label it leaves or goes back to, whether it leaves the function (a return, or a label no statement around it binds, which leaves every statement as a return does), and whether a slot it reads or sets holds lanes. |
| `loop label reach` | 144 | The depth of the statement that binds the label a statement leaves or goes back to; none for any other statement and for a label nothing binds. |
| `loop label unbound` | 150 | Whether a statement leaves or goes back to a label no statement around it binds: it leaves every statement, as a return does. |
| `loop facts joined` | 157 | What the walk knows of two lists met one after the other, or of the two arms of an `If`. |
| `loop reach least` | 162 | The lesser of two depths of binders, either of them none. |
| `loop facts repeated` | 170 | A loop: what its body is, and a loop that writes elements when its body writes one. |
| `return site` | 174 | One mark for a statement that gives the result of the function, itself or by its last call. |
| `LoopWays` | 187 | What the call of a loop hands over (`slots handed`), given the slots set before the statement: in, the slots it reads on a path that has not set them (walked from nothing set by the rules of the verifier), and those set before it that it sets, which keep their value on a way that does not set them; out, of the slots it sets, those set on every way out when it starts with the slots in. The caller hands in no slot it has not set, the function of the loop writes back none it has not; a slot the statement sets on some ways only and nothing set before it, no statement after it reads (the verifier holds the function to that). |
| `slots handed` | 189 | Given the slots set before the statement. In: the slots it reads on a path that has not set them (walked from nothing set, `ls_unset`), and those set before it that it sets, which keep their value on a way that does not set them. Out: of the slots it sets, those set on every way out when it starts with the slots in. A slot set on some ways only and nothing set before it, nothing after reads. |
| `block places` | 199 | The places of the block of words of a call of a loop: every slot handed in or out, in order. |
| `loop call` | 204 | In the caller: the slots handed in written into the block of words (its address in the slot after the others), the call of the loop, the slots handed out read back. |
| `loop fn` | 216 | The function of loop k: the block in its slot 0, each slot of the caller one higher; it reads the slots handed in and writes back those handed out. |
| `laid parts` | 230 | A function of L and, when it holds a loop over elements, the functions a back end makes of it by taking its loops apart (`loops apart`): the verifier reads each, so a function of a loop that reads or sets a slot it does not have is refused here, whatever the back end. |
| `frame shared` | 240 | One block of the frame for every call of the function that hands words to an entry of the runtime, as large as the largest asks, set once at its start (03 §8): the words of a call are read before the next is laid, so no two calls hold it at once. |
| `frame named` | 248 | A statement, and those inside it, with the block of the frame read from slot b. |

## `lib/back/lir/laying.ridgun` (87 lines)

Where what a function names lies (14 §2): the slots of its places, the facts of the constructors, the numbers of the pool, and an atom of M as an operand of L. What layout reads of a constructor: the text of its name, its number in the program (`ctor facts`), its number of parts, the word it is when its type is held as a word (`True`, `False`), whether its type is mutable (FR-COMP-037: its header says so, `ctor header word`), and, for each of its parts, whether it is a real (03 §7), none when no part is. The pool as it is made: its entries (last first) and the number of each by what it holds.

| Function or type | Line | What it does |
|---|---|---|
| `CtorFact` | 23 | What layout reads of a constructor: the text of its name, its number in the program (`ctor facts`), its number of parts, the word it is when its type is held as a word (`True`, `False`), whether its type is mutable (FR-COMP-037: its header says so, `ctor header word`), and, for each of its parts, whether it is a real (03 §7), none when no part is. |
| `PoolIndex` | 26 | The pool as it is made: its entries (last first) and the number of each by what it holds. |
| `LayEnv` | 39 | What layout reads beside the function: the constructors, the table of entries, the number of parameters of each function by its name, which parts of each constructor are reals (`mp_parts`), and the pool. Not the program: its functions are let go one at a time, each when it is laid. |
| `VarSlot` | 42 | The slot of a variable and its type, one fact of one place: a place has both or neither. |
| `FnSlots` | 52 | What the words of one function read: its name, the slot of each variable, the label and the parameter slots of each join, the slots of its parameters, the type of each variable, and for each parameter held as lanes the slot of the same lanes a call of the function itself puts its new lanes in while the others are read (`tail words`); and for each tensor read by rows the slot of the address of its data, laid once where it is given (16 R14, `tensors by rows`); and the first label after those of its joins, from which the labels of a loop are numbered by slots of their own, so no two are one. |
| `slot of var` | 67 | The slot of a variable of the function; none for a place it does not define. |
| `ctor header` | 72 | — |
| `operand of` | 80 | An `Int` within 63 bits is its tagged word; a real its 64 bits; a character its word; an `Int` outside a word, a text, a real held as a value and a value of a constructor with no part are entries of the pool; no value is unit. |
| `form marks` | 95 | The words of marks of the form of a constructor: none when no part of it is a real. |
