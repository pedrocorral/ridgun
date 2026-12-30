# wasm32.ridgun: function reference

Stage 10 for wasm32 (FR-COMP-026): each function of L becomes one function code whose parameters and slots are its locals, every word an i64. The control of L is structured and so is wasm's: a `Block` is a `block`, a `Repeat` a `loop`, an `If` an `if`, `Leave` and `Again` a `br` to the depth of their label. A call in the last place is `return_call`, so calls in the last place run in constant stack; a call through a function value is `call_indirect` by its place in the table. Numbers in LEB128. Linear in the statements.

## `lib/back/gen/wasm32.ridgun` (328 lines)

| Function or type | Line | What it does |
|---|---|---|
| `op local get` | 34 | `local.get`, 0x20. |
| `op local set` | 37 | `local.set`, 0x21. |
| `op i64 const` | 40 | `i64.const`, 0x42. |
| `op global get` | 43 | — |
| `op global set` | 46 | — |
| `op wrap` | 49 | `i32.wrap_i64`, 0xA7. |
| `op extend unsigned` | 52 | `i64.extend_i32_u`, 0xAD. |
| `word op code` | 56 | The instruction of an operation of L on two words. |
| `cond op code` | 70 | The instruction of a comparison of L on two words, giving an i32. |
| type `WasmCode` | 81 | Code, and what it reaches that the module does not have. |
| `code of` | 83 | Bytes that reach no missing name. |
| `code joined` | 87 | Pieces of code in order, with every name they miss. Linear in the bytes. |
| `operand code` | 90 | An operand of L on the stack: a local, a number, the value of a symbol (its place in the table or its address). |
| `addr code` | 97 | The value of a symbol and a number added, or the symbol missing. |
| `address code` | 104 | The address of a word in memory as wasm takes it: an i32, the bytes after it as the offset of the instruction; a negative number of bytes is added to the address first. |
| `element code` | 111 | The address of the element at index i past an address: the address itself at index 0, else `element at code`. |
| `element at code` | 116 | The index times the bytes of an element added to the base first, the bytes after it as the offset of the instruction (a negative number added first). |
| `load code` | 123 | A word read from memory. |
| `memory op` | 126 | An instruction of memory after its address, with the alignment of a word and its offset. |
| `expr code` | 129 | What a `Set` of L puts in its local. |
| `elem memory op` | 151 | An element in memory: the alignment the instruction is told is that of one byte, which every element has. |
| `load elem code` | 155 | The load of an element of a kind into an i64, extended with its sign or with zeros. |
| `store elem code` | 167 | — |
| `real code` | 179 | The operations on Reals: each operand read as an f64, the result given back as its bits, a comparison as 1 or 0. |
| `args code` | 193 | The arguments of a call, in order. |
| `result put` | 197 | What a call gives: into its slot, or dropped. |
| `pointer call` | 204 | A call through the code word g of the table (`call_indirect`, or `return_call_indirect` in the last place), of the type of functions of as many operands as given. |
| `type missing` | 209 | What is said of a type the module does not have, by the words its functions take. |
| `named call` | 213 | A call of a function by its name: `call`, or `return_call` in the last place. |
| `OpenBlocks` | 220 | The blocks open around a statement: how many, and how many there were when each label opened its own; an `If` opens a block with no label. |
| `opened label` | 222 | The open blocks inside one more, which a label opens. |
| `opened choice` | 225 | The open blocks inside one more, which an `If` opens: no label names it. |
| `leave code` | 230 | A jump out of the block of a label, or back to its start: it names the block by how many are open inside it. A label no block around it opened is said as a name not found. |
| `frame room` | 237 | The bytes the block of a frame of n words takes of the stack in memory, whose end stays a multiple of 16. |
| `stack moved` | 241 | The end of the stack in memory moved by a number of bytes. |
| `frame left` | 247 | The room of the frame given back, at each way out of a function; no word for one that took none. |
| `code added` | 255 | The code of a function so far with that of what comes next. A function is written in order into one list, which grows at its end: code made for a block and then put into the block around it would be copied once for each block it stands in, and a match of n clauses puts n blocks one in another. |
| `stmts code` | 260 | The statements of a list in order, inside the open blocks given. |
| `stmt code` | 264 | The labels of L are numbers from 0; an arm of an `If` is -1, which no label is. |
| `misfit code` | 298 | Whether the result of an operation does not fit 64 bits, 1 or 0, from its operands: WebAssembly has no flag for it. A sum does not when both operands have the sign its 64 bits have not; a difference when the first has not the sign of the second nor that of its 64 bits. A product has no high half here either: it is said not to fit when an operand is out of 32 bits with its sign, which sends some that would fit to the entry, with the same value. |
| `block closed` | 310 | The code so far with the end of a block. |
| `elem stored` | 313 | — |
| `store code` | 316 | A word written to memory. |
| `places given` | 321 | The places of the functions, of the table and of the data of a program after those of the runtime. The words of marks of its functions stand after its pool, a row for each place of the table. |
| `name offered` | 341 | The names of the functions with one of the runtime added; a name the program has stays its own. |
| `web function` | 349 | The body of a function whose slots have homes: its slots after its parameters as i64 locals, its statements, and a stop at its end, which no path reaches (every path of L ends with a return, a call in the last place or a stop). |
| `function lost` | 359 | A function that could not be written, with all it reaches and the module does not have. |
| `data places` | 363 | The data of the program from an address: each entry at a multiple of 8, by its symbol. |
| `data placed from` | 366 | The address of one more entry of the pool. |
| `data end` | 373 | Where a run of data placed from an address ends. |
| `marks rows` | 378 | The words of marks of the functions of the program, a row for each in the order of their places in the table, each of as many words as the longest (common/repr, `kinds row word`). |
| `arities of` | 386 | How many words a function takes, and how many each of its calls through a function value gives: a type of the module for each number met, and none for the numbers between them. |
| `ptr call words` | 390 | How many operands a call through a pointer gives, of a statement that is one. |
| `wasm locals` | 412 | The declaration of the locals after the parameters: one run of i64. |
| `start function` | 418 | The start the runtime calls (C, no operand): it calls `main` and gives its word. |
| `body in hex` | 428 | A function: its name, then its body, each byte as two hex digits; one that could not be written, by what it lacks. |

When you change a function, change its row.

## Elements, division and the rows of Reals (FR-COMP-031)

**Why.** An element is read with the narrow load of its kind (`i64.load8_u` … `i64.load32_s`, `i64.load`) and written with the narrow store (`i64.store8` … `i64.store`), alignment 0 since a packed tensor gives no more; `Quot` and `Rem` are `i64.div_s`, `i64.rem_s`; the rows of Reals reinterpret the words as f64 (`f64.reinterpret_i64`), do `f64.add` … `f64.div` or a comparison, and reinterpret back (a comparison widens its i32 with `i64.extend_i32_u`). Every other row comes expanded into words.

| Function or type | File | Line | What it does |
|---|---|---|---|
| `elem memory op` | wasm32.ridgun | 147 | An element in memory: the alignment the instruction is told is that of one byte, which every element has. |
| `load elem code` | wasm32.ridgun | 151 | The load of an element of a kind into an i64, extended with its sign or with zeros. |
| `store elem code` | wasm32.ridgun | 163 | — |
| `elem stored` | wasm32.ridgun | 261 | — |

## `lib/back/gen/webcode.ridgun` (55 lines)

The code of a program for WebAssembly as stage 10 hands it to stage 11 (07): its functions, and their places in the module of the runtime. It is to wasm what `object` is to a processor. What the code of a function reads from the module it goes into: the index of each function by its symbol, the place in the table of each function by its symbol, the address of each datum by its symbol, the index of the type of a function of n words, the index of the global that holds the end of the stack in memory, which the runtime and the program share; the address of the record of the one thread, which is a datum of the runtime (pal/wasm32.ll); the table of the entries, which gives a name its text; and the rows of the words of marks of its functions (common/repr, `kinds row word`): the address place 0 of the table would have its row at, and the words of a row.

| Function or type | Line | What it does |
|---|---|---|
| `WasmNames` | 22 | What the code of a function reads from the module it goes into: the index of each function by its symbol, its place in the table, the address of each datum, the index of the type of a function of n words, the global that holds the end of the stack, which the runtime and the program share; the address of the record of the one thread, a datum of the runtime; the table of the entries, which gives a name its text; and the rows of the words of marks of its functions. |
| `WebOffer` | 36 | What the module of the runtime offers to the code of a program, whose places come after its own: how many types and how many functions it has, the index of each function it exports by a name, the first place of its table that is free, where its heap starts, the address of the record of the one thread, and the index of the global that holds the end of the stack. |
| `WebPlaces` | 40 | The places of a program in that module: what its code reads by name, how many words each type it adds takes, and its data with the address of the first. |
| `StartPlace` | 43 | Where the start of a program stands in the module: its number among the functions, and its place in the table. |
| `WebCode` | 46 | What stage 10 gives of a program: its functions in their order, the start last, and the places they were written for. |
| `WasmFn` | 50 | A function written: its name, the index of its type, its body; or the names it reaches that the module does not have. |
| `symbol value` | 53 | The value of a symbol as a word: the place in the table of a function, the address of a datum. |
