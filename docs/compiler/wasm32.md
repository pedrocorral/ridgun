# wasm32.ridgun: function reference

Stage 10 for wasm32 (FR-COMP-026): each function of L becomes one function code whose parameters and slots are its locals, every word an i64. The control of L is structured and so is wasm's: a `Block` is a `block`, a `Repeat` a `loop`, an `If` an `if`, `Leave` and `Again` a `br` to the depth of their label. A call in the last place is `return_call`, so calls in the last place run in constant stack; a call through a function value is `call_indirect` by its place in the table. Numbers in LEB128. Linear in the statements.

## `lib/back/gen/wasm32.ridgun` (328 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `WasmNames` | 32 | What the code of a function reads from the module it goes into: the index of each function by its symbol, the place in the table of each function by its symbol, the address of each datum by its symbol, the index of the type of a function of n words. |
| type `WasmFn` | 36 | A function written: its symbol, the index of its type, its body; or the names it reaches that the module does not have. |
| `uleb` | 41 | An unsigned number in LEB128. |
| `sleb` | 48 | A signed number in LEB128: seven bits at a time, until what is left is all sign. The low seven bits are taken away before the division, so it is exact for a negative number too. |
| `op local get` | 57 | `local.get`, 0x20. |
| `op local set` | 60 | `local.set`, 0x21. |
| `op i64 const` | 63 | `i64.const`, 0x42. |
| `op global get` | 66 | — |
| `op global set` | 69 | — |
| `op wrap` | 72 | `i32.wrap_i64`, 0xA7. |
| `op extend unsigned` | 75 | `i64.extend_i32_u`, 0xAD. |
| `word op code` | 78 | The instruction of an operation of L on two words. |
| `cond op code` | 92 | The instruction of a comparison of L on two words, giving an i32. |
| `sole record` | 104 | The record of the one thread of a module: a datum of the runtime, which exports its address. |
| `symbol value` | 108 | The value of a symbol as a word: the place in the table of a function, the address of a datum. |
| type `WasmCode` | 114 | Code, and what it reaches that the module does not have. |
| `code of` | 116 | Bytes that reach no missing name. |
| `code joined` | 120 | Pieces of code in order, with every name they miss. Linear in the bytes. |
| `operand code` | 123 | An operand of L on the stack: a local, a number, the value of a symbol (its place in the table or its address). |
| `addr code` | 129 | The value of a symbol and a number added, or the symbol missing. |
| `address code` | 136 | The address of a word in memory as wasm takes it: an i32, the bytes after it as the offset of the instruction; a negative number of bytes is added to the address first. |
| `element code` | 143 | The address of the element at index i past an address: the address itself at index 0, else `element at code`. |
| `element at code` | 148 | The index times the bytes of an element added to the base first, the bytes after it as the offset of the instruction (a negative number added first). |
| `load code` | 154 | A word read from memory. |
| `memory op` | 157 | An instruction of memory after its address, with the alignment of a word and its offset. |
| `expr code` | 160 | What a `Set` of L puts in its local. |
| `elem memory op` | 176 | An element in memory: the alignment the instruction is told is that of one byte, which every element has. |
| `load elem code` | 180 | The load of an element of a kind into an i64, extended with its sign or with zeros. |
| `store elem code` | 192 | — |
| `real code` | 204 | The operations on Reals: each operand read as an f64, the result given back as its bits, a comparison as 1 or 0. |
| `args code` | 218 | The arguments of a call, in order. |
| `result put` | 222 | What a call gives: into its slot, or dropped. |
| `pointer call` | 229 | A call through the code word g of the table (`call_indirect`, or `return_call_indirect` in the last place), of the type of functions of as many operands as given. |
| `type missing` | 234 | What is said of a type the module does not have, by the words its functions take. |
| `named call` | 238 | A call of a function by its symbol: `call`, or `return_call` in the last place. |
| `OpenBlocks` | 245 | The blocks open around a statement: how many, and how many there were when each label opened its own; an `If` opens a block with no label. |
| `opened label` | 247 | The open blocks inside one more, which a label opens. |
| `opened choice` | 250 | The open blocks inside one more, which an `If` opens: no label names it. |
| `leave code` | 255 | A jump out of the block of a label, or back to its start: it names the block by how many are open inside it. A label no block around it opened is said as a name not found. |
| `frame room` | 262 | The bytes the block of a frame of n words takes of the stack in memory, whose end stays a multiple of 16. |
| `stack moved` | 266 | The end of the stack in memory moved by a number of bytes. |
| `frame left` | 272 | The room of the frame given back, at each way out of a function; no word for one that took none. |
| `code added` | 280 | The code of a function so far with that of what comes next. A function is written in order into one list, which grows at its end: code made for a block and then put into the block around it would be copied once for each block it stands in, and a match of n clauses puts n blocks one in another. |
| `stmts code` | 284 | The statements of a list in order, inside the open blocks given. |
| `stmt code` | 287 | The labels of L are numbers from 0; an arm of an `If` is -1, which no label is. |
| `misfit code` | 318 | Whether the result of an operation does not fit 64 bits, 1 or 0, from its operands: WebAssembly has no flag for it. A sum does not when both operands have the sign its 64 bits have not; a difference when the first has not the sign of the second nor that of its 64 bits. A product has no high half here either: it is said not to fit when an operand is out of 32 bits with its sign, which sends some that would fit to the entry, with the same value. |
| `block closed` | 330 | The code so far with the end of a block. |
| `elem stored` | 333 | — |
| `store code` | 336 | A word written to memory. |
| `function code` | 342 | The body of a function: its slots after its parameters as i64 locals, its statements, and a stop at its end, which no path reaches (every path of L ends with a return, a call in the last place or a stop). |
| `function lost` | 353 | A function that could not be written, with all it reaches and the module does not have. |
| `wasm locals` | 356 | The declaration of the locals after the parameters: one run of i64. |
| `start function` | 362 | The start the runtime calls (C, no operand): it calls `main` and gives its word. |
| `body in hex` | 372 | A function: its symbol, then its body, each byte as two hex digits; one that could not be written, by what it lacks. |

When you change a function, change its row.

## Elements, division and the rows of Reals (FR-COMP-031)

**Why.** An element is read with the narrow load of its kind (`i64.load8_u` … `i64.load32_s`, `i64.load`) and written with the narrow store (`i64.store8` … `i64.store`), alignment 0 since a packed tensor gives no more; `Quot` and `Rem` are `i64.div_s`, `i64.rem_s`; the rows of Reals reinterpret the words as f64 (`f64.reinterpret_i64`), do `f64.add` … `f64.div` or a comparison, and reinterpret back (a comparison widens its i32 with `i64.extend_i32_u`). Every other row comes expanded into words.

| Function or type | File | Line | What it does |
|---|---|---|---|
| `elem memory op` | wasm32.ridgun | 147 | An element in memory: the alignment the instruction is told is that of one byte, which every element has. |
| `load elem code` | wasm32.ridgun | 151 | The load of an element of a kind into an i64, extended with its sign or with zeros. |
| `store elem code` | wasm32.ridgun | 163 | — |
| `elem stored` | wasm32.ridgun | 261 | — |
