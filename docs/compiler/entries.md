# back/runtime/entries.ridgun: function reference

Source: `src/main/ridgun/lib/back/runtime/entries.ridgun` (module `entries`), stage 9 of 08 step 4, written on os2/warp (ASSUMPTIONS A123). The table of the entries of the runtime of 07: for each entry its name, the kinds of its operands, whether it takes the rest of its operands as one tuple, and the kind of its result. What a row of the registry does (waits, acts, stops) is read from its row (`RowDoes`), its one home (law 3); the table copies none of it. Not kept: the three fields of each row that said whether the entry waits, takes memory and gives memory nobody else holds. No stage read them, every registry row set them to the same values whatever its entry did, and what a row waits for was already its `does_waits` (16 R9). Every operand is given by value (16 R8); one entry does one operation (ADR-0032 rule 3). L names an entry by its number here.

## Why
Law 3: layout, the verifier of L and, from step 5, the runtime read one table. Three parts, in this order: the entries layout calls itself (blocks, holders, lists, comparisons, tensors for each kind of element); the calls the compiler makes itself (`own calls` of `common/builtins`, from `own base`); one for each row of the registry, built from its declaration and signature (from `registry base`), so a new row of the registry is an entry with no list beside it. Not replaced yet: `rtentries.ridgun`, the numbers the back ends of the line in use call; it goes with them at step 6. The table is written by hand until the runtime of step 5 exports the entries by value (ASSUMPTIONS A141).

| Function | File | Line | What it does |
|---|---|---|---|
| `EntryKind` | entries.ridgun | 31 | What an operand or a result of an entry is: a word (any value of the language), or the address of a block the entry made or takes. |
| `EntryRow` | entries.ridgun | 36 | An entry: its name, the kinds of its operands (the last one the rest of them as one tuple when `entry_rest`), the kind of its result. What a row of the registry does (waits, acts, stops) is its row's (`RowDoes`), read there, never copied here. |
| `Entries` | entries.ridgun | 40 | The table: the runtime entries layout, the calls of the compiler from `own base`, the rows of the registry from `registry base`. |
| type `LayoutCall` | entries.ridgun | 58 | A block of n words with one holder; one more holder; one less, and at none the block is freed and its parts let go; a block freed whose parts were taken or let go one by one; a map of a function over the elements of a tensor, written back where they lie; a map into a new tensor of the results, of the element kind given; a list of n elements, to be written; a list without its first element; two values compared (a truth value); the run stopped with a text. For each kind of element of a tensor: a read and a write at the axes given (one tuple: an index for each axis read at one place, for each axis kept its letter and its range), a tensor made of its elements, of zeros, of one value, and a value at the width of the element. For the loops over elements (06, loops), each number a word of the machine: the version of the code the processor runs, the number of axes of a tensor, the size of one, the address of its first element, its number of elements, whether two have the same axes, a new tensor of zeros of an element kind with the axes of another, the word of a value as an element and the value of an element, and the two stops of a loop. |
| `entry number` | entries.ridgun | 62 | The number of an entry in the table, by a match that names every constructor: the eleven of every program first, then six for each kind of element. |
| `elem entry` | entries.ridgun | 93 | The number of entry j of the six of a kind of element. |
| `entry row` | entries.ridgun | 98 | The row of an entry: its name, as stage 10 writes the symbol, the kinds of its operands and of its result. |
| `plain layout calls` | entries.ridgun | 130 | The entries of the table that are not one for each kind of element, in the order of their numbers. |
| `layout calls` | entries.ridgun | 134 | Every entry layout calls; the table puts each at its `entry number`, so the order of this list decides nothing. |
| `element kinds` | entries.ridgun | 138 | The kinds of the elements of a tensor (M's `MElem`). |
| `element number` | entries.ridgun | 143 | The number of a kind of element as the runtime numbers them (core/entries.ll): 2w for a whole number of 2^w bytes, one more with a sign, 8 for `Real`, 9 for a counted value; computed from the kind, not found in a list. |
| `width rank`, `sign bit` | entries.ridgun | 114 | w for 2^w bytes; 1 for a sign. |
| `element word` | entries.ridgun | 159 | The word of an element type in the name of an entry: `u8`, `i32`, and so on. |
| `own base` | entries.ridgun | 168 | The number after the last entry of layout: the calls of the compiler start there. |
| `registry base` | entries.ridgun | 172 | The number after the last call of the compiler: the registry starts there. |
| `max of` | entries.ridgun | 175 | The larger of two numbers. |
| `own rows` | entries.ridgun | 180 | The entries of the calls the compiler makes itself, by number, from their rows (`own call row`). |
| `own row` | entries.ridgun | 183 | One call the compiler makes itself added to the entries: its spelling, and k words or one tuple by the operands of its row. |
| `kinds of` | entries.ridgun | 187 | k words, or one tuple when k is not fixed (`Nothing`). |
| `runtime entries` | entries.ridgun | 193 | ── The table ── |
| `entry put` | entries.ridgun | 200 | A declaration whose body is a row of the registry gives that row its entry: its name, a word for each parameter and one for the rest. |
| `row entry` | entries.ridgun | 206 | The entry of a row of the registry: its operands and result from its signature. |
| `written row name` | front/meaning/dump.ridgun | 162 | The name a row is written with in the registry (`written name`), else its spelling; read here from its one home, which the lack check reads too (E407). |
| `row sig` | entries.ridgun | 217 | The signature of a row: its own, or the first of its choices (an operator has one for each kind of operands; all take as many). |
| `operands of` | entries.ridgun | 225 | The number of operands entry e takes, if the table has it; layout says a call of an entry the table lacks as a fault at the call. |
| `entry name of` | entries.ridgun | 230 | The name of an entry by its number. |
| `takes rest` | entries.ridgun | 236 | Whether entry e takes the rest of its operands as one tuple, after the others. |
| `entry symbol` | entries.ridgun | 243 | The symbol of an entry in the runtime: `rg_` and its name, each character that is not a letter, a digit or `_` written `x` and its two hex digits (`_ + _` is `rg_x2b`, `//map` is `rg_x7cx7cmap`). |
| `symbol part` | entries.ridgun | 246 | One character of a name in a symbol: a letter, digit or underscore as it is, any other `x` and its two hex digits. |
| `hex digit text` | entries.ridgun | 251 | The text of one hex digit. |
| `table text` | entries.ridgun | 256 | One line for each entry by its number: the number, the symbol, the operands (`...` when the last takes the rest), the operand taken, and whether it gives a value. |
| `entry line` | entries.ridgun | 259 | One line of the table of entries: number, symbol, operands, result. |
| `width rank` | entries.ridgun | 150 | w for 2^w bytes. |
| `sign bit` | entries.ridgun | 155 | — |

## The entries of the loops over elements (06, loops; FR-COMP-031)

**Why.** A loop asks the runtime only before it starts and after it ends, never at an element; the words of the features of the processor (`cpu_word`: word 0 holds a bit for each level the code may run and one for the variants of `arch` functions; common/target, `FeatureMask`) are asked only by the choices the start makes before `main` (llvm.md, FINDINGS E504) and, through `cpu_holds` (whether a word has every bit of a mask, one of the calls the compiler makes itself), by the choice of the version of a round, once before the round (16 R18, optimiser.md); the count of the elements of a tensor, its axes, their sizes and its first element are read in place by layout (back/lir/layout `elements counted`, `axes count`, `axis size`, `data address`, FINDINGS E389); a loop asks a new tensor of a kind with the axes of another (`tensor_like`), the word of a number at a kind and the value of a word (`element_word`, `element_value`), and the ways a loop or a check of sizes stops the run (`shapes_differ`, with the message of point 15; `index_outside`; `rows_not_whole`, when a tensor of one axis read as rows of the sizes its type writes is not whole rows of them, FR-COMP-034 point 13). Whether two tensors have one shape is no entry: stage 5 compares the sizes the types write, and a size it does not know is read in place before the loop and compared there (middle/lower/mir `Shape`, FINDINGS E502). Their numbers are words of the machine, not `Int`s. The entries match by symbol (`rg_` and the name), so their numbers here are free.

| Function or type | File | Line | What it does |
|---|---|---|---|
