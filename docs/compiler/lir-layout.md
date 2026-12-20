# back/lir/layout.ridgun: function reference

Source: `src/main/ridgun/lib/back/lir/layout.ridgun` (module `layout`), stage 9 of 08 step 4, written on os2/warp (ASSUMPTIONS A123). Not the layout of stage 1b (`layout.md`, `front/read/layout.ridgun`): this one lays out values in words. M becomes L by the kind of each piece alone: a variable is a slot (the parameters first, then each value a `Let` or a `Join` defines, in the order of the body); a `Join` is a `Block` its jumps leave, its code after it; a call of the function itself in the last place sets the parameters it changes and starts the `Repeat` the function is again; a function reached as a value gets its second entry (16 R8).

## Why
07 (stage 9) and 14 §4 to §6. Each piece of M asks how a value lies in memory of one description, `common/repr` (`Blocks`, ASSUMPTIONS A139), and what an entry takes of one table, `back/runtime/entries` (A141); no clause names a type or a built-in. A value of a constructor is a block of its header, the address of its name and its parts; one with no part is a block of the pool; `True` and `False` are the words the rows of the registry stand for. A choice on the constructor of a block reads its header once into a slot of its own and compares the place (bits 32 to 63). An operator on words writes the form its row gives (`op_fast`, A142): a sum and a difference test the signs for a fault of 63 bits, a product tests that both halves fit 31 bits; anything else calls the entry of its row, which makes a number block. A row that takes the rest of its operands takes one tuple, freed after the call. `Reuse` takes the block a value gave, or the block of a value with one holder after its parts are let go, asked at run time when the build does not know it; `Unpack` frees the block, gives it on, or asks the runtime (16 R4, R13). The pool holds each text, real, big `Int`, block of a constructor with no part and name of a constructor once, in the order first read. Then `read once` (16 R14): a `Fixed` load from a slot that holds an address and that the `Repeat` does not set stands before the `Repeat`, when it is in the straight start of the `Repeat` (A140; FINDINGS E315 says when it may move from under a test). Last, the slots are shared by their live ranges (07): the live slots flow backward (a `Leave` takes what is live after its block, an `Again` what is live at the start of its `Repeat`, found by rounds that only add slots), a slot set while another is live clashes with it, and each slot takes the least number its clashes do not have, of its kind; the parameters keep their places. On the test program of `run-lir.sh` the frame of `total` falls from 24 slots to 9.

Not chosen: a description of values in each back end (the fault of ADR-0032); a frame of slots passed to every call (16 R8: arguments by value); a closure that holds its arity in the code (the header has it, so `apply` needs no table).

**Why `nothing on offer` is a word the code reads (16 R15, the design session's order of 2026-12-19).** The halving of parallel pieces (`prl halves`, the prelude) asks at every step whether its thread has nothing on offer; the answer is one word of the record of the thread (`record offers count offset`, common/repr). As an entry of the runtime it cost a call, two stores of the frame and a return at every step, as much as a cheap piece itself. Now the row is carried as `NoneInRecord` with that offset in its data, and the layout writes it in L as the address of the record of the calling thread (`RecordHere`), the word, and its test (`record words`): one load through fs on x86-64 Linux (`mov rax, fs:[336]` by the encoder, a load from `addrspace(257)` by LLVM), the address of the runtime's `rg_wasm_record` on wasm32, whose one thread has that record. The offsets have one home, common/repr, which the runtime reads too (`rg_repr_record_offers_count_offset`, `rg_repr_record_self_offset`); the start of a thread in assembly writes 336 itself, and says so. Not chosen: an operand of L for the record (every generator would make it at every operand it stands in; an expression is made once, into its slot); a row of scalar words (the record is no operand of the program); the entry kept beside the word (two homes for one rule, law 7). The case `cheap_parallel_pieces_cost_what_map_costs_at_two_sizes` bounds `||map` of one addition by `map` and by four times its size.

## Measured
`tests/runtime/run-lir.sh` (TS-COMP-071). On the case of tensors of every rank stage 9 adds 0.8 s to the 4.1 s of stage 8 (FINDINGS E317).

| Function | File | Line | What it does |
|---|---|---|---|
| `CtorFact` | layout.ridgun | 29 | What layout reads of a constructor: the text of its name, its number in the program (`ctor facts`), its number of parts, and the word it is when its type is held as a word (`True`, `False`), and whether its type is mutable (FR-COMP-037: its header says so, `ctor header word`). |
| `PoolNeed` | layout.ridgun | 33 | What the pool needs: a text, a real, an `Int` outside a word, the block of a constructor with no part, the name of a constructor. |
| `PoolIndex` | layout.ridgun | 36 | The pool as it is made: its entries (last first) and the number of each by what it holds. |
| `LayEnv` | layout.ridgun | 40 | What layout reads beside the function: the constructors, the table of entries, the program, the pool. |
| `FnSlots` | layout.ridgun | 44 | What the words of one function read: its name, the slot of each variable, the label and the parameter slots of each join, the slots of its parameters, the type of each variable. |
| `to words` | layout.ridgun | 47 | ── The combiner (14 §5) ── |
| `laid function` | layout.ridgun | 54 | — |
| `slot row of` | layout.ridgun | 63 | — |
| `counted slot` | layout.ridgun | 68 | A variable of a counted type always holds the address of a block (`common/repr`: a counted value is a block; a value of the pool is one too). |
| `read once` | layout.ridgun | 84 | What cannot change is read once (16 R14): in each `Repeat`, a `Fixed` load from a slot that holds an address and that the `Repeat` does not set stands before the `Repeat`, when the slot it sets is set nowhere else in it. A load of a word every value of the address has (`EveryValue`) moves from anywhere in the `Repeat`; a load of a word only the constructor a test chose has (`AfterTest`) only from its straight start (A140). A load moved frees the loads from the slot it sets. |
| `once in` | layout.ridgun | 87 | A statement with the loads of each `Repeat` in it moved before it; names every statement. |
| type `Lift` | layout.ridgun | 112 | The loads moved so far, last first, and how many times the `Repeat` sets each slot (a slot a moved load sets counts none). |
| `lifted of`, `left of` | layout.ridgun | 109 | — |
| `loads moved` | layout.ridgun | 122 | The statements of a `Repeat` walked in order, straight while no statement before tested or left: the loads moved and the statements left, in order; it goes into blocks, inner repeats and both ways of a test, which end the straight start. |
| `movable` | layout.ridgun | 153 | Whether a load into k from the block at slot b may stand before the `Repeat`: b holds an address the `Repeat` does not set, k is set by this load alone, and the word lies in every value b can hold or the load is in the straight start. |
| `slots set` | layout.ridgun | 161 | Every slot a statement sets, each time it sets it. |
| `slot set at` | layout.ridgun | 164 | — |
| `first of words` | layout.ridgun | 186 | — |
| `second of words` | layout.ridgun | 189 | — |
| `again wrapped` | layout.ridgun | 193 | A function that calls itself in the last place is a `Repeat`: the call starts it again. |
| `self tail at` | layout.ridgun | 198 | — |
| `slots of` | layout.ridgun | 212 | ── The slots and the labels ── The parameters take the first slots; each variable a `Let` or a `Join` defines takes the next, in the order of the body; each join a number from 1 (0 is the `Repeat` of the function) with the slots of its parameters, in one walk (`site numbered`). |
| `Numbering` | layout.ridgun | 220 | The slots given so far, the next, the joins numbered by their labels with the slots of their parameters, and the number of the next join. |
| `site numbered` | layout.ridgun | 228 | A piece numbered in order: the value of a `Let` that is read takes the next slot; the parameters of a `Join` take the next ones, and the join its number with those slots, from the one walk, so every join finds the slots of its parameters. A place has one slot in its function: a place defined again on another path (a piece of M the matching wrote on two paths, a call opened on one of them and not on the other) keeps the slot it has, which the writes and the reads of every path then share. |
| `place numbered` | layout.ridgun | 243 | The slot of a place: the one it has, else the next; the slots of the places numbered so far. |
| `numbering of` | layout.ridgun | 248 | — |
| `slots numbered` | layout.ridgun | 251 | — |
| `slots count` | layout.ridgun | 254 | — |
| `slot row` | layout.ridgun | 257 | — |
| `slot at` | layout.ridgun | 261 | The slot of a place, if the function gave it one; a place with none is a word layout could not lay (`Unlaid`), which the verifier of L refuses. |
| `join of` | layout.ridgun | 264 | The number of a join and the slots of its parameters, if the function numbered it; a jump to a join it did not number is a fault at the jump. |
| `join label` | layout.ridgun | 269 | — |
| `node words` | layout.ridgun | 275 | ── The pieces (14 §4) ── The words of a piece of M, and the next slot no word of the function has taken: a step that needs a slot of its own for a word between two operations takes the next. |
| `first of join` | layout.ridgun | 293 | — |
| `second of join` | layout.ridgun | 296 | — |
| `target slot` | layout.ridgun | 300 | The slot of the value of a `Let`; none for a value nobody reads. |
| `jump words` | layout.ridgun | 318 | — |
| `tail words` | layout.ridgun | 327 | The last act: a call of the function itself sets the parameters it changes through slots of their own (an argument may read a parameter set before it) and starts again; an argument that is the parameter of its place is left as it is. Another call is the last. |
| `switch words` | layout.ridgun | 347 | ── A choice ── The cases tested in order, each an `If`; when none holds, the case for the rest, or a trap (M says the cases cover every value). A choice on the constructor of a block reads its header once, first, into a slot of its own, so `read once` can move that read. |
| `reads place` | layout.ridgun | 356 | Whether a case tests the constructor of a block: a constructor of a type not held as a word. |
| `member test` | layout.ridgun | 359 | — |
| `block test` | layout.ridgun | 371 | — |
| `cased` | layout.ridgun | 383 | — |
| `case test` | layout.ridgun | 396 | The words a test needs before its `If`: a text, a real or a rank asked of the runtime, the length of a list read, the kind of a member told; a constructor of a block where no header was read first is told as a member is. |
| `told words` | layout.ridgun | 413 | The words that set slot t to whether the value v is of kind k, slot w holding what they read. A word is an `Int` when its tag is set, and a truth value when it is one of the two; a block is read only when v is one (its low bits clear, and not unit), and told by its header: a text by its kind, a number by its mark, a constructor by its kind and its number. |
| `ctors told` | layout.ridgun | 425 | A constructor held as a word is that word; one of a block is a block of a constructor of that number. |
| `numbers told` | layout.ridgun | 432 | — |
| `kinds told` | layout.ridgun | 436 | Of any of the kinds: each told in turn until one holds. |
| `on block` | layout.ridgun | 442 | The words of a block read when v is a block, else slot t is false. |
| `yes at` | layout.ridgun | 445 | — |
| `no at` | layout.ridgun | 448 | — |
| `case cond` | layout.ridgun | 453 | The condition of a case, on what its test read from slot `asked` on (`case test`); the place of a constructor of a block is in slot `place`. |
| `ctor cond` | layout.ridgun | 467 | A constructor held as a word is that word; one of a block is its place. |
| `rhs words` | layout.ridgun | 474 | ── A right side ── |
| `set to` | layout.ridgun | 501 | — |
| `entry words` | layout.ridgun | 508 | A call of an entry with the atoms given: when the entry takes the rest of its operands as one tuple, those after its others are made one, which is freed after the call (the entry only reads its operands); an operand not given is the `Int` 0. |
| `rest words` | layout.ridgun | 515 | The call of an entry that takes its operands after the first k as one tuple: those are made one block, freed after the call. A call of an entry the table lacks is a fault at the call. |
| `block words` | layout.ridgun | 523 | A block of the words given: taken, its header and the words at fixed places written, then each atom at its offset. |
| `fixed store` | layout.ridgun | 529 | — |
| `held slot` | layout.ridgun | 533 | The slot a value is made in: its own, or one of its own when nobody reads it. |
| `after held` | layout.ridgun | 537 | — |
| `make words` | layout.ridgun | 543 | A value of a constructor: the word of a type held as a word, the block of the pool for one with no part, else a block of its header, its name and its parts. |
| `ctor header` | layout.ridgun | 549 | — |
| `list words` | layout.ridgun | 553 | A list of the atoms: made with its length, then each element written at its place in the vector. |
| `part words` | layout.ridgun | 564 | Part k of a value: a word at its offset in the block of a constructor or a tuple; the first element of a list at the place its vector starts; the list after it, and a part of a tensor, asked of the runtime. |
| `held words` | layout.ridgun | 575 | A part that may change is a holder of its own (M's `Change`, FR-COMP-037): what was read takes one more holder, which stage 8 lets go; a part that cannot change is read with no count. |
| `hold of` | layout.ridgun | 580 | The hold of a part read: `Fixed` where it lies when it cannot change, `Changing` when it can (`mut`). |
| `axes words` | layout.ridgun | 586 | The axes of a tensor read or written, as one tuple: an index for an axis read at one place, for an axis kept its letter and its range, each `Int` -1 or unit when not written. |
| `max slot` | layout.ridgun | 594 | — |
| `first of axes` | layout.ridgun | 599 | — |
| `second of axes` | layout.ridgun | 602 | — |
| `third of axes` | layout.ridgun | 605 | — |
| `kept of axes` | layout.ridgun | 608 | The slots of the tuples of the kept axes, freed with the block of the words after the call. |
| `axes made` | layout.ridgun | 614 | Each axis as one word: an index as it is; a kept axis as a tuple of three made in a slot of its own, its mark (1: gone along by a map, 0: whole in each step) and its range. The words come last first. |
| `mark word` | layout.ridgun | 622 | The mark of a kept axis as the runtime reads it: 1 gone along by a map, 0 whole in each step. |
| `range words` | layout.ridgun | 626 | — |
| `words of atoms` | layout.ridgun | 630 | — |
| `arity of` | layout.ridgun | 634 | The number of parameters of function m. |
| `made words` | layout.ridgun | 642 | A tensor made: of its elements and its sizes, of zeros, or of one value, at the sizes given. |
| `count words` | layout.ridgun | 659 | One holder less: of a value, or the block a value gave up (none when it had more holders). A holder added or let go, by the kind of the value (`kind count words`): an Int is a block only past 63 bits (a word has its low bit set), so the entry is called only when its low bit is clear; any other counted value calls it. |
| `kind count words` | layout.ridgun | 663 | A holder added or let go of the value in a word, of a kind given: an Int calls the entry only when its tag says it is a block; a value of no block calls none. |
| `written words` | layout.ridgun | 676 | A field of a constructor written in place (`set part`): the value there read, the new one stored in its place, the one read let go. The place is known here, so no index is read or checked, and no entry of the runtime is called: the write costs what a part written into a block made again costs (FR-COMP-037 point 2). The runtime had an entry for it, which read the index and checked it against the parts of the block; with it a `mut` field written in place cost more than the record made anew with `with` once that reused its block (E449), so it is gone. |
| `dec words` | layout.ridgun | 682 | One holder less: of a value, or the block a value gave up (none when it had more holders). |
| `reuse words` | layout.ridgun | 696 | The block of a value at its last use written with a value of its size (16 R4, R13): the block a value gave up, or a new one when it gave none; the block of a value with one holder, its parts let go first, asked at run time when the build does not know it; then the header, the name and the parts. |
| `block taken` | layout.ridgun | 705 | — |
| `parts let go` | layout.ridgun | 715 | Each of the k parts of the block of a value loses its holder. The constructor of that value is not known (only its size, 16 R4), so a part that is a word is left by the entry, which counts blocks alone. |
| `unpack words` | layout.ridgun | 723 | A value at its last use gives up its block, the parts it names taken by their places (16 R4): the shape of the block gives its parts by number; a list or a tensor gives up no block (a fault the verifier stops at). |
| `given up words` | layout.ridgun | 730 | The counts of an `Unpack` written out: one holder, each other part let go and the block freed or given to `Reuse`; asked, one test of the count, then that, or a holder more for each part taken and one less for the value, and no block (0). No text, no loop at run time. |
| `parts counted` | layout.ridgun | 738 | Each part of a block, by number, read into a slot and given to an entry that adds or takes one holder. |
| `block given` | layout.ridgun | 742 | The block of a value of one holder: freed, or given to the place that waits for it. |
| `no block given` | layout.ridgun | 746 | No block for the place that waits for one: 0, and `Reuse` takes a new block. |
| `threads operand` | layout.ridgun | 753 | What a map gives the runtime for its threads: the operand of the function `prp map` of the runtime library (16 R15), or 0 for a map on the calling thread. |
| `map call` | layout.ridgun | 762 | The call of a map of a tensor of element kind e: where its results go (to the runtime 0: its results where the elements lie, 1: the values given there, 2: a new tensor), the element kind of the tensor written, and the number of axes of each result put into a new tensor; a fold, its first value. |
| `back operands` | layout.ridgun | 769 | — |
| `target of` | layout.ridgun | 1302 | — |
| `atom held` | layout.ridgun | 1306 | — |
| `place type` | layout.ridgun | 1315 | — |
| `variable types` | layout.ridgun | 1322 | The type of each variable of a function: its parameters, the values of its `Let`s, the parameters of its joins. |
| `typed at` | layout.ridgun | 1325 | — |
| `type of held` | layout.ridgun | 1335 | — |
| `order cond` | layout.ridgun | 1488 | — |
| `operand of` | layout.ridgun | 1500 | ── Atoms ── An `Int` within 63 bits is its tagged word; one outside, a text, a real and a value of a constructor with no part are runtime entries the pool; no value is unit. |
| `in a word` | layout.ridgun | 1512 | — |
| `ctor entry` | layout.ridgun | 1521 | The entry of the pool that holds the value of a constructor of no part, or the constant the pool lacks (`pool link`). |
| `pool link` | layout.ridgun | 1516 | The entry of the pool found for a constant, or the constant it lacks (`Unlaid`, with what it is). |
| `name entry` | layout.ridgun | 1524 | The entry of the pool that holds the name of a constructor, or the constant the pool lacks. |
| `own entry` | layout.ridgun | 1527 | The number of a call the compiler makes itself (`OwnCall`), after the entries layout calls itself. |
| `pool of` | layout.ridgun | 1531 | ── The pool ── |
| `pool needs` | layout.ridgun | 1534 | — |
| `rhs needs` | layout.ridgun | 1544 | — |
| `atom needs` | layout.ridgun | 1570 | — |
| `test needs` | layout.ridgun | 1580 | — |
| `pool added` | layout.ridgun | 1592 | The pool with what a need asks for (`pooled`). |
| `pooled` | layout.ridgun | 1597 | The pool with what a need asks for, and the entry that holds it: the one it has, or a new one (a name holds the text of its constructor; a constructor of no part, its name). The entry comes from the step that adds it, so no lookup after it can miss. |
| `first of pooled` | layout.ridgun | 1620 | — |
| `second of pooled` | layout.ridgun | 1623 | — |
| `pool item` | layout.ridgun | 1626 | — |
| `value entry` | layout.ridgun | 1634 | ── The second entry of a function reached as a value (16 R8) ── A function value is called with itself, then the arguments its code still waits for. The second entry reads what the value took from around it, gives each counted part a holder of its own (every parameter of a function reached as a value is owned, 06 own step 2), and calls the function in the last place with those parts first. |
| `part held` | layout.ridgun | 1642 | — |
| `valued fns` | layout.ridgun | 1650 | The functions a function value is made of, each once with the number of values it takes from around it, in the order first made. |
| `fn named` | layout.ridgun | 1656 | — |
| `closure made` | layout.ridgun | 1661 | — |
| `name once` | layout.ridgun | 1672 | — |
| `names kept` | layout.ridgun | 1677 | — |
| type `Spans` | layout.ridgun | 1700 | The walk: the point it is at, the span of each slot so far (its first and last point), for each repeat open around the point (the innermost first) the slots met in it with whether each was read there first (True) or set, and the repeats closed. |
| type `Region` | layout.ridgun | 1710 | A repeat: its first and last points, and the slots met in it, each with whether it was read there before it was set. |
| type `Move` | layout.ridgun | 1703 | A move `k = j` of one slot into another, at its point of the walk. |
| type `Joined` | layout.ridgun | 1706 | The spans once the moves are joined, and the slot whose number each joined slot takes. |
| `Paint` | layout.ridgun | 1713 | The number each slot takes, and the kind of each number (True: an address). |
| `slots shared` | layout.ridgun | 1715 | — |
| `spanned slot` | layout.ridgun | 1777 | A slot of the body that is no parameter. |
| `span start` | layout.ridgun | 1782 | — |
| `span end` | layout.ridgun | 1786 | — |
| `ptr painted` | layout.ridgun | 1791 | A slot that holds an address marks the number it took; a slot no statement names took none. |
| `aliased slot` | layout.ridgun | 1733 | The slot a slot is joined to by the moves; a slot no move joined holds its own life. |
| `painted slot` | layout.ridgun | 1739 | The number a slot is painted with; a slot no span holds, which no statement reads, keeps its own. |
| `move joined` | layout.ridgun | 1750 | A move `k = j` at point p joins k to the slot j takes its number from, when the span of that slot ends at p and the span of k starts there, both of one kind and neither a parameter: the two lives meet at p only, so one number holds both, and the move is `s = s`, dropped. In the order of the points, so a chain of moves takes one number. Why: a value given at its last use (the given place of an Unpack, 16 R4) is a move of the place into the given name; painted apart, the two took two numbers and a move (FINDINGS E481, the laid words of `small fielded`). Why here and not in M: a move is a word of L, and any stage may write one; the rule of the spans covers every move. |
| `span unjoined` | layout.ridgun | 1759 | The span of a slot not joined to another. |
| `self moves dropped`, `self move kept` | layout.ridgun | 1703 | A move of a slot into itself, left by the moves joined, is no statement; the bodies of an `If`, a `Block` and a `Repeat` likewise. |
| type `Spare` | layout.ridgun | 1797 | The numbers given back, of each kind (words, addresses), and the next new number. |
| type `Sweep` | layout.ridgun | 1800 | The slots not yet past, in the order their spans end, and the numbers free. |
| type `Granted` | layout.ridgun | 1803 | A number taken and the numbers free after it. |
| `slot of span` | layout.ridgun | 1805 | — |
| `scan painted` | layout.ridgun | 1813 | The slots in the order their spans start. Before each, the slots whose spans ended before its start give their numbers back; it takes a number given back of its own kind, else a new one. Any number free there is right, and taken in this order the numbers are as many as the spans open at once (intervals coloured in the order they start): time n log n for the two sorts and the maps, memory one span and one number for each slot. |
| `given back` | layout.ridgun | 1824 | The slots whose spans end before point lo give their numbers back. Each began before lo, so it took its number already. |
| `number freed` | layout.ridgun | 1829 | — |
| `number taken` | layout.ridgun | 1835 | A number of the kind asked: one given back, else a new one. |
| `kind free` | layout.ridgun | 1840 | — |
| `kind left` | layout.ridgun | 1845 | — |
| `slot count of` | layout.ridgun | 1850 | — |
| `stmts met` | layout.ridgun | 1856 | The statements in their order, each one point further. |
| `move noted` | layout.ridgun | 1895 | A move, noted at its point for `move joined`. |
| `stmt met` | layout.ridgun | 1861 | One statement: the slots it reads, then the slot it sets; the branches of an `If` one after the other; the body of a `Repeat` as a region. |
| `repeat met` | layout.ridgun | 1883 | The body of a repeat, with a region of its own open around it, from the point of the repeat to the last point of its body. |
| `innermost met` | layout.ridgun | 1889 | The slots met in the innermost open region. |
| `result met` | layout.ridgun | 1898 | — |
| `slots read` | layout.ridgun | 1902 | — |
| `operand met` | layout.ridgun | 1905 | — |
| `slot met` | layout.ridgun | 1913 | Slot k met at the point of the walk, read (True) or set: its span takes the point, and each open region where it was not met yet marks how it was met first. |
| `first met` | layout.ridgun | 1916 | — |
| `region spanned` | layout.ridgun | 1923 | A region closed: each slot live at its start, met before it or read in it before it is set, lives through all of it. |
| `head live` | layout.ridgun | 1926 | — |
| `widened` | layout.ridgun | 1931 | — |
| `lifted of` | layout.ridgun | 114 | — |
| `left of` | layout.ridgun | 117 | — |

**Why the slots take numbers by spans.** Two slots may share a number when their values are never live at once. The walk meets the statements in their order and gives each slot one span: the first and the last point where it is set or read; the two branches of an `If` are numbered one after the other. Every jump but `Again` goes forward, so on any path a value lives between its set and its read, inside its span. A `Repeat` is a region: a slot live at its start (met before it, or read in it before it is set) lives through all of it, since `Again` takes the walk back to the start; each repeat marks how each slot met in it was met first, and the regions widen the spans once the walk ends. Two slots that may not share have spans that meet. The slots are then taken in the order their spans start; before each, the slots whose spans ended before its start give their numbers back (a second list, the slots in the order their spans end), and it takes a number given back of its kind, else a new one. Taken in this order, any free number is right and the numbers are as many as the spans open at once. Memory is one span and one number for each slot; time is n log n, the two sorts and the maps (FR-COMP-047 point 11). Not chosen: the least free number for each slot, from the numbers the open spans hold, which costs the slots times the spans open at once (25 million steps for 5 000 values all live together). Not chosen: the table of the pairs that clash (a map of maps), which was the square of the slots, 194 s and 2.2 GB for a function of 5 000 values read after a loop. Not chosen either: a number given where a slot becomes live in the walk, which needs the numbers of the slots live there at each point and gives the same result. Not chosen: the set of live slots carried backward through the statements, with what is live at each label found by rounds; the join of two branches and the spans taken at each end of a branch cost the live slots at every `If`, the square of the values (stages 7 to 9 took 2.8 s at 400 values, 12 s at 800), and a span from the first to the last event already covers what that set gave. A span covers the gaps between two lives of a slot, so the frame may be a little larger than with the pairs, and never wrong.

## A loop over elements (06, loops; 14 §4; FR-COMP-031)

**Why.** `loop nest` is the one way a loop is laid out: no interpreter of loops at run time and no column of "compiled loops" (ASSUMPTIONS A154). Before the loop, once: the sizes of the space and the count of its elements; for each tensor read or written the address of its first element and its axes compared with those its place gives it (point 15: "element-wise expression: the shapes differ"); the word of each number at the kind it is read at; each output made (a new tensor, the block renewed or a new one when the run finds more holders, the tensor written or a block apart, the start of a fold). Then one `Repeat` per axis in the order of the loop; at each element its index in the space by Horner, each step on the words of the elements (an index by value checked against the count of its tensor: "index out of bounds", point 10), each output written or folded. After: a block made apart copied back and let go, a fold made a value (0 for the smallest or largest of no element). The slots of a loop are planned from the next free one (`Nest`), and its labels are numbered after those of the joins by slots of their own, so the slots shared by live ranges and the labels stay unique. Not chosen: an entry of the runtime per element (a call where an instruction does), a nest per kind of output (one nest; the outputs differ only in data).

| Function or type | File | Line | What it does |
|---|---|---|---|
| `Nest` | layout.ridgun | 789 | The plan of the slots of a loop, from the first it may take: the sizes of the axes, their indices, the index of the element in the space, the count of the elements, four for words between two operations, then for each step its value, the address of its tensor and the count of that tensor, six for each output (its value, where it writes, the count of the tensor written, the tensor made apart, the first element of the tensor written, whether it is made apart), one for the word of each number, and the slots its labels are numbered by, after the labels of the joins. |
| `loop words` | layout.ridgun | 791 | — |
| `nest planned` | layout.ridgun | 801 | — |
| `loop axes order` | layout.ridgun | 804 | — |
| `size slot` | layout.ridgun | 809 | — |
| `index slot` | layout.ridgun | 812 | — |
| `flat slot` | layout.ridgun | 815 | — |
| `total slot` | layout.ridgun | 818 | — |
| `scratch slot` | layout.ridgun | 821 | — |
| `value slot` | layout.ridgun | 824 | — |
| `data slot` | layout.ridgun | 827 | — |
| `count slot` | layout.ridgun | 830 | — |
| `out slot` | layout.ridgun | 850 | — |
| type `OutRole` | layout.ridgun | 836 | What a slot of output j of a loop holds: the value it gives (the tensor made or renewed, or the value of a fold so far); the address its elements are written at; the offset of its place; the tensor made apart, to be copied back; the elements of the tensor asked; whether a copy was made. |
| `out roles` | layout.ridgun | 838 | — |
| `role number` | layout.ridgun | 841 | — |
| `atom slot` | layout.ridgun | 853 | — |
| `labels start` | layout.ridgun | 856 | — |
| `loop label` | layout.ridgun | 859 | — |
| `nest next` | layout.ridgun | 862 | — |
| `label base` | layout.ridgun | 867 | The labels of a loop are numbered after those of the joins of the function, by slots of their own, so no two are one. |
| `joins numbered` | layout.ridgun | 870 | — |
| `loop atom kinds` | layout.ridgun | 875 | The numbers a loop reads, each with the kind it is read at: an operand of a row at the kind of the row, a place or a width from an `Int`, the value of an output at the kind of its elements. |
| `once kept` | layout.ridgun | 878 | — |
| `step kinds` | layout.ridgun | 883 | — |
| `out kinds` | layout.ridgun | 889 | — |
| `mout kinds` | layout.ridgun | 892 | — |
| `place kinds` | layout.ridgun | 899 | — |
| `arg kinds` | layout.ridgun | 905 | — |
| `index kind` | layout.ridgun | 911 | A place given by a value, and a width taken of a number, read an `Int`. |
| `bytes of element` | layout.ridgun | 914 | — |
| `space words` | layout.ridgun | 922 | The sizes of the axes of the space and the count of its elements; a tensor whose axes go over the space has as many as the letters. |
| `size word` | layout.ridgun | 926 | The number an `Int` of the loop holds, into slot d. |
| `shape words` | layout.ridgun | 934 | What a `Shape` asks, read where the tensor lies (R14): the size of an axis, or the count of the elements, as an `Int`; or the sizes it is given checked, the run stopped unless the tensor has as many axes and of those sizes, or has one axis that is whole rows of them (`sizes checked`). |
| `sizes checked` | layout.ridgun | 943 | The sizes xs checked on tensor v, whose number of axes is in slot n + 1: as many axes, each of its size; or, when xs has more than one and those after the first are numbers, one axis read as rows of them (FR-COMP-034 point 13), as a part of the tensor is read. |
| `axes held` | layout.ridgun | 948 | — |
| `rows product` | layout.ridgun | 952 | The product of sizes that are all numbers. |
| `rows held` | layout.ridgun | 960 | One axis that is whole rows of p elements, and p times the first size when it is a number; slots n + 2 and n + 3 are its own. |
| `first rows` | layout.ridgun | 963 | — |
| `rows unless` | layout.ridgun | 970 | The run stops with the message of a tensor that is not whole rows when the condition does not hold. |
| `size held` | layout.ridgun | 974 | Axis j of tensor v has the size the `Int` x holds; slots n to n + 2 are its own. |
| `int tagged` | layout.ridgun | 978 | The number in slot s as an `Int`, into the slot of the value when one reads it. |
| `packed into` | layout.ridgun | 984 | Whether numeric tensor v packs its elements, into slot s: 1 or 0, by the kind in its header. |
| `packed cond` | layout.ridgun | 987 | The condition that slot s says a tensor is packed. |
| `data address` | layout.ridgun | 991 | The address of the first element of numeric tensor v, into slot d; s is a slot of its own. |
| `axes count` | layout.ridgun | 995 | The number of axes of numeric tensor v, into slot r; s is a slot of its own. |
| `axis size` | layout.ridgun | 999 | The size of axis a of numeric tensor v, into slot z; s is a slot of its own. |
| `differ unless` | layout.ridgun | 1003 | The run stops with the message of tensors of other axes when the condition does not hold. |
| `steps before` | layout.ridgun | 1006 | — |
| `step before` | layout.ridgun | 1012 | — |
| `place counted` | layout.ridgun | 1019 | The count of the elements of tensor v into slot c, which bounds a place a value gives. |
| `atoms before` | layout.ridgun | 1026 | The word of each number at the kind it is read at, asked of the runtime once. |
| `outs before` | layout.ridgun | 1029 | — |
| `out before` | layout.ridgun | 1037 | An output made: a new tensor of the axes of the space; the block of a tensor read for the last time, when it has one holder, else a new tensor and that one holder less; the tensor written, or one made apart (`Into`, below); the start of a fold. |
| `into before` | layout.ridgun | 1060 | A tensor written where its elements lie: its axes checked, its first element; made apart, and copied back after the loop, when it is one of the tensors the loop reads at other places (its guards): always when it is itself one, else when the run finds it is the same block as one. The slot of the copy is set on every path (unit when no copy is made), as L wants of every slot read. |
| `fold start` | layout.ridgun | 1073 | The start of a fold: 0 for a sum; for the smallest the largest number of its kind, for the largest the smallest, so the first element takes its place. |
| `flat words` | layout.ridgun | 1086 | The index of the element in the space: the indices of its axes in order, by Horner. |
| `axis loop` | layout.ridgun | 1090 | One axis gone over: its index from 0 to its size, the inner words at each. |
| `steps within` | layout.ridgun | 1097 | — |
| `step within` | layout.ridgun | 1102 | A step at one element: an element read where its place says, a row of the table at its kind, a width taken. |
| `step operand` | layout.ridgun | 1112 | The value a width is taken of: a step, or a number read as an `Int`. |
| `arg operand` | layout.ridgun | 1115 | — |
| `kind place` | layout.ridgun | 1120 | — |
| `place offset` | layout.ridgun | 1129 | The place of an element in its tensor, into the second word between operations: by Horner over the axes of the space it takes (the index in the space when it takes them all), the index in the space, or the value given, which the count of the tensor in slot c bounds (point 10). |
| `horner words` | layout.ridgun | 1138 | — |
| `elem address` | layout.ridgun | 1145 | The address of the element at the place in the second word between operations, from the first element of its tensor in slot b. |
| `width cut` | layout.ridgun | 1151 | A word cut to the width of a kind of integer, and widened again by its sign (point 13). |
| `outs within` | layout.ridgun | 1159 | — |
| `out within` | layout.ridgun | 1163 | An output at one element: written at the element, where its place says, or folded. |
| `out stored` | layout.ridgun | 1172 | — |
| `fold words` | layout.ridgun | 1176 | A sum at the kind of the fold; the smallest and the largest compared at it, signed (point 11). |
| `out after` | layout.ridgun | 1186 | After the loop: a tensor made apart copied where it was asked and let go; a fold a value, 0 when the smallest or the largest of no element. |
| `copy back` | layout.ridgun | 1200 | The elements of the tensor made apart written into the tensor asked, in order; then it is let go. |
| `loop result` | layout.ridgun | 1212 | The value of the loop: that of its one output (unit for a write), or the tuple of them. |
| `out value` | layout.ridgun | 1219 | — |

## An operator on words by the table of scalar operations

**Why.** A row of the registry carried out by words names its row of the table of scalar operations; layout writes it in words when every operand is an `Int` held as a word (a sum, a difference and a product keep their tagged forms with the tests of 63 bits; `and`, `or`, `xor`, a comparison are the words; every other row works on the numbers untagged at 64 bits and tags the result when it fits in 63 bits, else makes a number block, `word boxed`), every one a truth value, or every one a counted value the run finds a Real (the bits read in place, the row at `ElemReal`, a new Real or a truth value); else the entry of its row. The table `WordFast` it read before is gone: one table of operators. Not chosen: an entry call for the rows without a fast form (`/`, `%`, the shifts, the rotations, `mulhi`, `clmul` each took a call for two words).

| Function or type | File | Line | What it does |
|---|---|---|---|
| `prim words` | layout.ridgun | 1235 | A row read from the record of the calling thread is that word, with no entry; every other row by `row words`. |
| `instruction words` | layout.ridgun | 1244 | An instruction of a processor (`IntoFirst`): the address of the first element of each group, operand j into slot n + j, then its entry called with those addresses and the immediates as they are. The first group is the tensor M made for the instruction to write (ASSUMPTIONS A184). |
| `lane address` | layout.ridgun | 1251 | The address of the first element of operand j, into slot n + j, when it is a group; nothing for an immediate. |
| `lane operand` | layout.ridgun | 1256 | What the entry of an instruction is given for operand j: the slot of its address when it is a group, else its word. |
| `record words` | layout.ridgun | 1263 | The truth that the word at `off` of the record of the calling thread is zero: the address of the record (`RecordHere`, one instruction), the word, its test, the truth word. |
| `row words` | layout.ridgun | 1266 | A row call: on the words when the row has a scalar form and its operands are words of one kind, its entry otherwise. |
| `taken atoms` | layout.ridgun | 1284 | The atoms a call takes as `c` says. |
| `lent incs` | layout.ridgun | 1291 | The holders of the atoms lent to an entry, made one after another from slot n. |
| `lent inc` | layout.ridgun | 1294 | — |
| `lent before` | layout.ridgun | 1299 | — |
| `int words` | layout.ridgun | 1342 | On two `Int`s both tagged: a sum, a difference, a product of halves of 31 bits, with the tests of 63 bits; a comparison, `and`, `or`, `xor` of the words; any other row on the numbers untagged, at 64 bits as the table says, its result tagged when it fits in 63 bits and a number block when it does not. On one, `not`. Anything else takes the entry. |
| `int one` | layout.ridgun | 1349 | `not` of one `Int`; any other row of one operand takes the entry. |
| `int pair` | layout.ridgun | 1376 | A sum, a difference and a product are made on the words first, whatever the operands are, and one test then asks whether both were tagged and the result fits: the test reads the result of this operation, so no earlier test decides it (a chain of operations on one value is a chain of tests no test before decides, which a later optimiser does not copy along). Words that are not tagged give a word that is thrown away. |
| `untagged words` | layout.ridgun | 1406 | A row on two tagged `Int`s untagged, at 64 bits: its result tagged when shifting it out and back gives it again, else the number block of it. |
| `halves out` | layout.ridgun | 1418 | Into slot t, 0 when the half in slot x is within 31 bits, else not 0: two halves within 31 bits have their product within the 63 bits of a word. |
| `word boxed` | layout.ridgun | 1413 | The raw `Int` of slot r as a value into d: tagged when it fits in 63 bits, else a number block. |
| `real words` | layout.ridgun | 1426 | On two counted values that are both Reals: the row on their bits, a new Real, or a truth value for a comparison; anything else takes the entry. A counted value may be a word (an `Int`, a truth value, unit), so each is first found a block (its low bits clear, and not unit, `repr`), and only then is its first word read and found `real mark`. Once their bits are read, the operands given to the row are let go (`freed`): the new Real is made, not written in place. |
| `real made` | layout.ridgun | 1438 | — |
| `real boxed` | layout.ridgun | 1458 | — |
| `bool words` | layout.ridgun | 1462 | On truth values (2 and 6): a comparison, `and`, `or`, `xor`, `not` of the words. |
| `bool pair` | layout.ridgun | 1468 | — |

**Why a sum, a difference and a product test once.** They are made on the words first, whatever the operands are, and one test asks at once whether both were tagged and the result fits (`int pair`, `halves out`). Before, each tested the tags of its operands and then the fit, two branches; the test of the tags of a value read by many operations is the same test each time, and a chain of such tests, each after a join, is the shape that LLVM `opt -O2` threads one join after another (`JumpThreadingPass`): 92 % of `opt` and five times its time when the function doubles (20.6 s at 400 values read after a loop). The one test reads the result of its own operation, so no test before decides it and nothing is threaded: `opt` takes 3.3 s at 400 values, 1.9 s at 200. The code is also shorter: one branch for the sum. Words that are not tagged give a word that is thrown away. A comparison and `and`, `or`, `xor` keep the test of the tags alone: they have no result to test. Not chosen: choosing the passes of `opt` by the size of a function (FR-COMP-047: one path), a test of the tags made once per value and kept (the same test, decided by the one before).

**Why a lent operand gets its holder where the entry is called.** A value a row call takes (`OperandGiven`) and the code reads again after it is lent (`OperandLent`, stage 8): the holder its entry takes is made just before the entry is called (`lent incs`), on the slow path only. On the words, two tagged `Int`s, nothing is taken, so the sum of a number read again makes no holder and tests nothing more. Before, the holder was made before the operation, with a test of the tag of the value (a holder of a tagged `Int` is nothing): one more test of the same value per operation. A Real made on its bits takes nothing either: the operands given are let go once their bits are read (`freed`); before, they were kept, and a sum of Reals in a loop kept every Real it was given (3 million steps did not run in 100 MB).

## An instruction of a processor (ASSUMPTIONS A184)

**Why.** The definition of an instruction reads its groups as lanes in memory and stores its lanes at the first; it calls nothing of the runtime. So layout gives it the address of the first element of each group (`instruction words`: `data address`, read in place into a slot of its own for each group operand, `row operand grouped`), and each immediate as its word. The address is found as a loop finds the first element of a tensor, so the two follow the layout of a tensor from one place. Not chosen: the addresses read inside the definition (the layout of a tensor in a second home, the back end); the tensor itself given and read by the runtime there (a call of the runtime at each instruction).

## The shape of a numeric tensor, read in place (FINDINGS E389; FR-COMP-047)

**Why.** The number of axes of a tensor, the size of each and the address of its first element are words at offsets the layout of a tensor fixes (common/repr): the build knows the work, so it writes the reads and calls nothing (`axes count`, `axis size`, `data address`). A tensor of 1, 2 or 4 bytes an element keeps its axes in the first words of its data; any other in a vector of its own. Which form a tensor has is read from the kind in its header (`packed into`), once for each read of its shape, before a loop or an instruction: the read costs a load, a shift and a comparison, where the call cost a call and the same reads inside it. Not chosen: the form told by the element kind M gives (`MElem`), which would make the shape of a tensor depend on the type the lowering saw and not on the block; a table of offsets for each kind in the runtime (the layout in two homes). A `Shape` of M is laid out by the same words (`shape words`): the size of an axis is the word, tagged as an Int (`int tagged`); the count of the elements is the entry that counts them; a check of sizes compares the number of axes and each size with its atom in place and calls `shapes_differ` only when one differs (`size held`, `axes held`); a tensor of one axis checked against more sizes, those after the first numbers, is read as rows of them, as a part of it is read (FR-COMP-034 point 13): its size a multiple of their product, and that product times the first when it is a number, else `rows_not_whole` (`sizes checked`, `rows held`, `first rows`); not chosen: refusing a tensor of one axis there (a program that reads a flat tensor by rows, which the language allows, would stop where it used to run), or no check of a value whose type writes no sizes (a loop would then read past its end, FINDINGS E503); so a loop whose sizes the types write checks nothing and one that does not checks once, before it (E502). The space of a loop is its atoms, untagged once before it (`space words`, `size word`), and an output made new takes the shape of the first tensor its loop reads at the element or at all its axes (`shape source`, `outs before`); a loop that makes a tensor and reads none of the sizes of its space is refused by the verifier of M (`loop faults`). Not chosen: the space as the axes of a tensor read at run time (`space checked`, `place checked`, `size checked`, gone), which compared two tensors whose sizes the build had stated.
