# back/runtime/entries.ridgun: function reference

Source: `src/main/ridgun/lib/back/runtime/entries.ridgun` (module `entries`), stage 9 of 08 step 4, written on os2/warp (ASSUMPTIONS A123). The table of the entries of the runtime of 07: for each entry its name, the kinds of its operands, whether it takes the rest of its operands as one tuple, the kind of its result, and whether it may wait, may take memory, and gives memory nobody else holds (16 R9). Every operand is given by value (16 R8); one entry does one operation (ADR-0032 rule 3). L names an entry by its number here.

## Why
Law 3: layout, the verifier of L and, from step 5, the runtime read one table. Three parts, in this order: the entries layout calls itself (blocks, holders, lists, comparisons, tensors for each kind of element); the calls the compiler makes itself (`runtime call rows` of `common/builtins`, from `own base`); one for each row of the registry, built from its declaration and signature (from `registry base`), so a new row of the registry is an entry with no list beside it. Not replaced yet: `rtentries.ridgun`, the numbers the back ends of the line in use call; it goes with them at step 6. The table is written by hand until the runtime of step 5 exports the entries by value (ASSUMPTIONS A141).

| Function | File | Line | What it does |
|---|---|---|---|
| `EntryKind` | entries.ridgun | 31 | What an operand or a result of an entry is: a word (any value of the language), or the address of a block the entry made or takes. |
| `EntryRow` | entries.ridgun | 33 | — |
| `Entries` | entries.ridgun | 37 | The table: the runtime entries layout, the calls of the compiler from `own base`, the rows of the registry from `registry base`. |
| `layout entries` | entries.ridgun | 46 | ── The entries layout calls itself ── A block of n words with one holder; one more holder; one less, and at none the block is freed and its parts let go; a block freed whose parts were taken; the block of a value given up keeping its parts (at one holder the block is freed, else each part gets a holder and the value loses one); the same, giving the block (or 0) to the value made next; a list of n elements, to be written; a list without its first element; two values compared (a truth value); the rank of a tensor and its part k; the run stopped with a text. |
| `element kinds` | entries.ridgun | 50 | The kinds of the elements of a tensor (M's `MElem`), each with its word in the names of entries. |
| `element word` | entries.ridgun | 53 | — |
| `tensor entries` | entries.ridgun | 63 | For each kind of element: a read and a write at the axes given (one tuple: an index for each axis read at one place, for each axis kept its letter and its range), a tensor made of its elements, of zeros, of one value, and a value at the width of the element. |
| `entry numbered` | entries.ridgun | 68 | The number of an entry of layout by its name; one the table does not have is an internal error of the build of the compiler, said where the table is read. |
| `first named` | entries.ridgun | 71 | — |
| `own call arities` | entries.ridgun | 80 | ── The calls the compiler makes itself ── How many operands each takes; a call whose number of operands is not fixed takes them as one tuple. Only the calls M writes have a row. |
| `own base` | entries.ridgun | 83 | — |
| `registry base` | entries.ridgun | 87 | The number after the last call of the compiler: the registry starts there. |
| `max of` | entries.ridgun | 90 | — |
| `call id of` | entries.ridgun | 95 | — |
| `own rows` | entries.ridgun | 98 | — |
| `own row` | entries.ridgun | 101 | — |
| `arity name` | entries.ridgun | 106 | — |
| `kinds of` | entries.ridgun | 110 | k words, or one tuple when k is not fixed. |
| `runtime entries` | entries.ridgun | 116 | ── The table ── |
| `registry row` | entries.ridgun | 123 | A declaration whose body is a row of the registry gives that row its entry: its name, a word for each parameter and one for the rest. |
| `row entry` | entries.ridgun | 130 | — |
| `row sig` | entries.ridgun | 140 | The signature of a row: its own, or the first of its choices (an operator has one for each kind of operands; all take as many). |
| `operands of` | entries.ridgun | 148 | The number of operands entry e takes; -1 for none the table has. |
| `entry name of` | entries.ridgun | 153 | — |
| `takes rest` | entries.ridgun | 159 | Whether entry e takes the rest of its operands as one tuple, after the others. |
