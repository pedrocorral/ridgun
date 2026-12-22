# wasm32.ridgun: function reference

Stage 10 for wasm32 (FR-COMP-026): each function of L becomes one function code whose parameters and slots are its locals, every word an i64. The control of L is structured and so is wasm's: a `Block` is a `block`, a `Repeat` a `loop`, an `If` an `if`, `Leave` and `Again` a `br` to the depth of their label. A call in the last place is `return_call`, so calls in the last place run in constant stack; a call through a function value is `call_indirect` by its place in the table. Numbers in LEB128. Linear in the statements.

## `lib/back/gen/wasm32.ridgun` (328 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `WasmNames` | 31 | What the code of a function reads from the module it goes into: the index of each function by its symbol, the place in the table of each function by its symbol, the address of each datum by its symbol, the index of the type of a function of n words. |
| type `WasmFn` | 34 | A function written: its symbol, its body, or the names it reaches that the module does not have. |
| `uleb` | 39 | An unsigned number in LEB128. |
| `sleb` | 46 | A signed number in LEB128: seven bits at a time, until what is left is all sign. The low seven bits are taken away before the division, so it is exact for a negative number too. |
| `op local get` | 55 | `local.get`, 0x20. |
| `op local set` | 58 | `local.set`, 0x21. |
| `op i64 const` | 61 | `i64.const`, 0x42. |
| `op global get` | 64 | — |
| `op global set` | 67 | — |
| `op wrap` | 70 | `i32.wrap_i64`, 0xA7. |
| `op extend unsigned` | 73 | `i64.extend_i32_u`, 0xAD. |
| `word op code` | 76 | The instruction of an operation of L on two words. |
| `cond op code` | 90 | The instruction of a comparison of L on two words, giving an i32. |
| `sole record` | 102 | The record of the one thread of a module: a datum of the runtime, which exports its address. |
| `symbol value` | 106 | The value of a symbol as a word: the place in the table of a function, the address of a datum. |
| type `WasmCode` | 112 | The code of a function, and the symbols it reaches that the module does not have. |
| `code of` | 114 | Bytes that reach no missing name. |
| `code joined` | 117 | Pieces of code in order, with every name they miss. Linear in the bytes. |
| `operand code` | 120 | An operand of L on the stack: a local, a number, the value of a symbol (its place in the table or its address). |
| `addr code` | 126 | The value of a symbol and a number added, or the symbol missing. |
| `address code` | 133 | The address of a word in memory as wasm takes it: an i32, the bytes after it as the offset of the instruction; a negative number of bytes is added to the address first. |
| `element code` | 140 | The address of the element at index i past an address: the address itself at index 0, else `element at code`. |
| `element at code` | 145 | The index times the bytes of an element added to the base first, the bytes after it as the offset of the instruction (a negative number added first). |
| `load code` | 151 | A word read from memory. |
| `memory op` | 154 | An instruction of memory after its address, with the alignment of a word and its offset. |
| `expr code` | 157 | What a `Set` of L puts in its local. |
| `elem memory op` | 172 | An element in memory: the alignment the instruction is told is that of one byte, which every element has. |
| `load elem code` | 176 | The load of an element of a kind into an i64, extended with its sign or with zeros. |
| `store elem code` | 188 | — |
| `scalar code` | 200 | The rows of the table of scalar operations wasm has (common/target: those of Reals): each operand is read as an f64 (reinterpret, written after each operand), the result is given back as its bits, a comparison as 1 or 0. No other row reaches here: back/lir/expansion wrote them as words. |
| `real code` | 206 | — |
| `args code` | 232 | The arguments of a call, in order. |
| `result put` | 236 | What a call gives: into its slot, or dropped. |
| `pointer call` | 245 | A call of a function by its symbol: `call`, or `return_call` in the last place. A call through the code word g of the table (`call_indirect`, or `return_call_indirect` in the last place), of the type of functions of as many operands as given; a module with no such type is said, as what the function reaches and the module does not have. |
| `named call` | 250 | A call of a function by its symbol: `call`, or `return_call` in the last place. |
| `label depth` | 256 | The depth of a label among the open blocks, innermost first; a block or loop opens with its label (`Some l`), an `If` with none (`Nothing`). |
| `frame room` | 264 | The bytes the block of a frame of n words takes of the stack in memory, whose end stays a multiple of 16. |
| `stack moved` | 268 | The end of the stack in memory moved by a number of bytes. |
| `frame left` | 274 | The room of the frame given back, at each way out of a function; no word for one that took none. |
| `stmts code` | 280 | The statements of a list in order, inside the open blocks given. |
| `stmt code` | 284 | The labels of L are numbers from 0; an arm of an `If` is -1, which no label is. |
| `elem stored` | 304 | — |
| `store code` | 307 | A word written to memory. |
| `function code` | 313 | The body of a function: its slots after its parameters as i64 locals, its statements, and a stop at its end, which no path reaches (every path of L ends with a return, a call in the last place or a stop). |
| `wasm locals` | 322 | The declaration of the locals after the parameters: one run of i64. |
| `start function` | 328 | The start the runtime calls (C, no operand): it calls `main` and gives its word. |

When you change a function, change its row.

## Elements, division and the rows of Reals (FR-COMP-031)

**Why.** An element is read with the narrow load of its kind (`i64.load8_u` … `i64.load32_s`, `i64.load`) and written with the narrow store (`i64.store8` … `i64.store`), alignment 0 since a packed tensor gives no more; `Quot` and `Rem` are `i64.div_s`, `i64.rem_s`; the rows of Reals reinterpret the words as f64 (`f64.reinterpret_i64`), do `f64.add` … `f64.div` or a comparison, and reinterpret back (a comparison widens its i32 with `i64.extend_i32_u`). Every other row comes expanded into words.

| Function or type | File | Line | What it does |
|---|---|---|---|
| `elem memory op` | wasm32.ridgun | 147 | An element in memory: the alignment the instruction is told is that of one byte, which every element has. |
| `load elem code` | wasm32.ridgun | 151 | The load of an element of a kind into an i64, extended with its sign or with zeros. |
| `store elem code` | wasm32.ridgun | 163 | — |
| `elem stored` | wasm32.ridgun | 261 | — |
| `scalar code` | wasm32.ridgun | 175 | The rows of the table of scalar operations wasm has (common/target: those of Reals): each operand is read as an f64 (reinterpret, written after each operand), the result is given back as its bits, a comparison as 1 or 0. No other row reaches here: back/lir/expansion wrote them as words. |
| `real code` | wasm32.ridgun | 181 | — |
