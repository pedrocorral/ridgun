# back/runtime/entries.ridgun: function reference

Source: `src/main/ridgun/lib/back/runtime/entries.ridgun` (module `entries`), stage 9 of 08 step 4, written on os2/warp (ASSUMPTIONS A123). The table of the entries of the runtime of 07: for each entry its name, the kinds of its operands, whether it takes the rest of its operands as one tuple, and the kind of its result. What a row of the registry does (waits, acts, stops) is read from its row (`RowDoes`), its one home (law 3); the table copies none of it. Not kept: the three fields of each row that said whether the entry waits, takes memory and gives memory nobody else holds. No stage read them, every registry row set them to the same values whatever its entry did, and what a row waits for was already its `does_waits` (16 R9). Every operand is given by value (16 R8); one entry does one operation (ADR-0032 rule 3). L names an entry by its number here.

## Why
Law 3: layout, the verifier of L and, from step 5, the runtime read one table. Three parts, in this order: the entries layout calls itself (blocks, holders, lists, comparisons, tensors for each kind of element); the calls the compiler makes itself (`own calls` of `common/builtins`, from `own base`); one for each row of the registry, built from its declaration and signature (from `registry base`), so a new row of the registry is an entry with no list beside it. Not replaced yet: `rtentries.ridgun`, the numbers the back ends of the line in use call; it goes with them at step 6. The table is written by hand until the runtime of step 5 exports the entries by value (ASSUMPTIONS A141).


**Why `tensor_sized` replaces `tensor_axis_set` (E472).** A new tensor of a loop at axes takes, index by index, the size of the index of the space it is the whole of (the design session's ruling of 2026-12-20). `tensor_axis_set` set one size at a time on a tensor made like another, so a loop needed a tensor of its own sizes to start from, which a loop over a range of rows does not read. One entry given the sizes as a tuple makes the tensor whole, from the space alone; nothing else called the old one (law 7). The entries `tensor_map`, `tensor_fold`, `map_list`, `fold_list` and the `MapTensor`, `FoldTensor` rows are gone with 16 R16 (ASSUMPTIONS A160 closed): a map over a region is a loop, or a call of the library map, never an entry that calls a function per element; with them `rg_apply1` and `rg_apply2` of the runtime, which only they reached.

| Function | File | Line | What it does |
|---|---|---|---|
| `EntryKind` | entries.ridgun | 33 | What an operand or a result of an entry is: a word (any value of the language), or the address of a block the entry made or takes. |
| `EntryRow` | entries.ridgun | 38 | An entry: its name, the kinds of its operands (the last one the rest of them as one tuple when `entry_rest`), the kind of its result. What a row of the registry does (waits, acts, stops) is its row's (`RowDoes`), read there, never copied here. |
| `AfterCall` | entries.ridgun | 43 | What the registers of who calls an entry hold after the call: what the C rule keeps and no more; every word as it was, by the rule `KeepConv` (back/gen/symbols), which the entry pays for at each call, so only one that stands beside a form written inline has it (07: a side path costs the straight path nothing); or nothing anybody reads, for the run ends there. |
| `Entries` | entries.ridgun | 47 | The table: the runtime entries layout, the calls of the compiler from `own base`, the rows of the registry from `registry base`. |
| type `LayoutCall` | entries.ridgun | 75 | The entries layout calls itself: blocks and holders, lists, comparisons, the stop of a run, a new tensor of zeros of the sizes of a tuple of `Int`s (`tensor_sized`, the sizes of the space of a loop), the word of the features of the processor, a tensor of zeros with the axes of another, the word and the value of an element, the two stops of a loop and the stop of rows not whole, a tensor of a list, and the five entries of the regions of 16 R16 (a region made, a tensor of zeros of its axes gone along, the results stacked at its places, an element of a region of values read and written); for each kind of element, six. |
| `entry number` | entries.ridgun | 79 | The number of an entry in the table, by a match that names every constructor: the twenty-six of every program first, then six for each kind of element. |
| `elem entry` | entries.ridgun | 116 | The number of entry j of the six of a kind of element. |
| `entry row` | entries.ridgun | 121 | The row of an entry: its name, as stage 10 writes the symbol, the kinds of its operands and of its result. |
| `plain layout calls` | entries.ridgun | 159 | The entries of the table that are not one for each kind of element, in the order of their numbers. |
| `layout calls` | entries.ridgun | 163 | Every entry layout calls; the table puts each at its `entry number`, so the order of this list decides nothing. |
| `element kinds` | entries.ridgun | 167 | The kinds of the elements of a tensor (M's `MElem`). |
| `after width` | entries.ridgun | 171 | A value at its width is written inline for the kinds of whole numbers, where it is held in a word: the entry stands beside. |
| `element word` | entries.ridgun | 177 | The word of an element type in the name of an entry: `u8`, `i32`, and so on. |
| `own base` | entries.ridgun | 186 | The number after the last entry of layout: the calls of the compiler start there. |
| `registry base` | entries.ridgun | 190 | The number after the last call of the compiler: the registry starts there. |
| `own rows` | entries.ridgun | 193 | The entries of the calls the compiler makes itself, by number, from their rows (`own call row`). |
| `own row` | entries.ridgun | 196 | One call the compiler makes itself added to the entries: its spelling, and k words or one tuple by the operands of its row. |
| `kinds of` | entries.ridgun | 200 | k words, or one tuple when k is not fixed (`Nothing`). |
| `runtime entries` | entries.ridgun | 206 | ── The table ── |
| `entry put` | entries.ridgun | 213 | A declaration whose body is a row of the registry gives that row its entry: its name, a word for each parameter and one for the rest. |
| `beside words` | entries.ridgun | 220 | Row k stands beside the form layout writes on the words of its operands, when it writes one (`int words`). |
| `row entry` | entries.ridgun | 225 | The entry of a row of the registry: its operands and result from its signature. |
| `written row name` | front/meaning/dump.ridgun | 162 | The name a row is written with in the registry (`written name`), else its spelling; read here from its one home, which the lack check reads too (E407). |
| `row sig` | entries.ridgun | 236 | The signature of a row: its own, or the first of its choices (an operator has one for each kind of operands; all take as many). |
| `operands of` | entries.ridgun | 244 | The number of operands entry e takes, if the table has it; layout says a call of an entry the table lacks as a fault at the call. |
| `entry leaves` | entries.ridgun | 250 | What entry e leaves of the registers of who calls it; one the table has not may change them. |
| `entry name of` | entries.ridgun | 255 | The name of an entry by its number. |
| `takes rest` | entries.ridgun | 261 | Whether entry e takes the rest of its operands as one tuple, after the others. |
| `entry symbol` | entries.ridgun | 268 | The symbol of an entry in the runtime: `rg_` and its name, each character that is not a letter, a digit or `_` written `x` and its two hex digits (`_ + _` is `rg_x2b`, `//map` is `rg_x7cx7cmap`). |
| `symbol part` | entries.ridgun | 271 | One character of a name in a symbol: a letter, digit or underscore as it is, any other `x` and its two hex digits. |
| `table text` | entries.ridgun | 278 | One line for each entry by its number: the number, the symbol, the operands (`...` when the last takes the rest), the operand taken, and whether it gives a value. |
| `entry line` | entries.ridgun | 281 | One line of the table of entries: number, symbol, operands, result. |

## The entries of the loops over elements (06, loops; FR-COMP-031)

**Why.** A loop asks the runtime only before it starts and after it ends, never at an element; the words of the features of the processor (`cpu_word`: word 0 holds a bit for each level the code may run and one for the variants of `arch` functions; common/target, `FeatureMask`) are asked only by the choices the start makes before `main` (llvm.md, FINDINGS E504) and kept by the start in the record of each thread, where the choice of the version of a round reads its word with one load and no call, once before the round (16 R18, `FeaturesHeld`, optimiser.md); the count of the elements of a tensor, its axes, their sizes and its first element are read in place by layout (back/lir/layout `elements counted`, `axes count`, `axis size`, `data address`, FINDINGS E389); a loop asks a new tensor of a kind with the axes of another (`tensor_like`), the word of a number at a kind and the value of a word (`element_word`, `element_value`), and the ways a loop or a check of sizes stops the run (`shapes_differ`, with the message of point 15; `index_outside`; `rows_not_whole`, when a tensor of one axis read as rows of the sizes its type writes is not whole rows of them, FR-COMP-034 point 13). Whether two tensors have one shape is no entry: stage 5 compares the sizes the types write, and a size it does not know is read in place before the loop and compared there (middle/lower/mir `Shape`, FINDINGS E502). Their numbers are words of the machine, not `Int`s. The entries match by symbol (`rg_` and the name), so their numbers here are free.

| Function or type | File | Line | What it does |
|---|---|---|---|

**Why the row says whether an entry keeps the registers of who calls it** (`entry_keeps`; ASSUMPTIONS A220, FINDINGS E815). It is a fact of the entry: the runtime defines it by that rule, and to call it by another has no meaning. So one row says it, `row conv` (back/gen/symbols) makes the calling rule of it, and both generators and the choice of homes read that. The verifier of L refuses a call that stands aside of an entry that does not keep them. run-cli.sh compares the table with the definitions of the runtime, both ways. For a row of the registry nobody writes it by hand: an entry stands beside a form on words when its row is one over `Int`s that layout writes on words (`beside words`).

**Why what an entry leaves has three answers and not two** (`AfterCall`). It may change the registers a call may change. It may leave every word as it was. Or it does not come back, and then nobody reads a register after it. The third was said as the second, and an entry that ends the run saved registers for nobody. With its own answer the entry is an ordinary function, no slot counts as alive across it, and its call needs no frame.
