# wasm.ridgun: function reference

Stage 11 for wasm32 (FR-COMP-026): the module of the program is the module of the runtime with the program put into it. Nothing of the runtime is numbered again: the functions of the program come after the runtime's, their types after its types, their places in the table after its places, their data where its heap started, and the heap then starts after them. The runtime reads two words the compiler writes (pal/wasm32.ll): where the heap starts, and the place in the table of the start of the program. A section the program adds to and the runtime lacks is made empty at its place; a runtime without one table or one memory, a symbol the module does not have, a table or a memory too small, and a part of the runtime that cannot be read are said.

**Why the reads refuse.** Every read of the module of the runtime is of bytes that are there: a number that runs past the end of its section or past five bytes, a name longer than its section, an import of a kind not known, a constant expression of more than one instruction, give nothing, and the module is refused with the part that could not be read (`runtime short`). Each section is read with the number it starts with (`WasmSection`: the count of a vector, the length of the name of a custom section, the index of the start, the count of the data), so the writer adds to that number and never reads a section twice. Not chosen: a byte past the end read as 0 (a module that is cut short would give a program that runs wrong, law 5), a check of the whole module before reading it (a second reader of the same bytes).

## `lib/back/out/wasm.ridgun` (520 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `WasmSection` | 25 | A section of a module: its id, the number every section starts with (the count of a vector, the length of the name of a custom section, the index of the start, the count of the data), and the bytes after that number. |
| type `WasmModule` | 28 | What the writer gives: the bytes of the module, or every fault that stops it. |
| type `Leb` | 36 | A number read: its value and the place after it. |
| type `NameAt` | 39 | A name read: its text and the place after it. |
| `byte at` | 42 | The byte at a place, when the bytes reach it. |
| `read uleb` | 48 | An unsigned LEB128 number of 32 bits at a place: at most five bytes. |
| `uleb from` | 51 | The bytes of an unsigned number from a place, seven bits each. |
| `read sleb` | 59 | A signed LEB128 number of 32 bits at a place: at most five bytes. |
| `sleb from` | 62 | The bytes of a signed number from a place, the sign from bit 6 of the last. |
| `leb skipped` | 71 | The place after a LEB128 number of at most `left` bytes whose value is not needed. |
| `end of leb` | 79 | The place after a number, when it was read. |
| `ended at` | 85 | The place after the `end` of a constant expression, when the byte at a place is `end`. |
| `ended after` | 91 | — |
| `end inside` | 97 | A place, when the bytes reach up to it. |
| type `SectionsRead` | 105 | The sections of a module, or why they cannot be read: a module whose first bytes are not those of WebAssembly 1, that ends before the bytes a section names, or whose section does not start with its number, is said; every later read is inside the bytes of one section. |
| `module sections` | 107 | The sections of a module, or none when its first bytes are not those of WebAssembly 1. |
| `sections read from` | 113 | Every section of a module from a place, in order. Linear in the bytes. |
| `section sized` | 119 | — |
| `section headed` | 125 | — |
| `section of id` | 130 | The section of an id, or none. |
| `vector count` | 137 | The count of a section that is a vector, and its items as bytes; a module without the section has none of its items. |
| `vector items` | 142 | The items of a section that is a vector, after its count. |
| `read name` | 148 | A name: its length, then its bytes. |
| type `Limits` | 155 | Limits: their flag, the least, the most when bit 0 of the flag is set, and the place after them. |
| `limits at` | 157 | — |
| `limits topped` | 164 | — |
| `limits ended` | 169 | — |
| `limits bytes` | 175 | The bytes of limits. |
| `imported of` | 182 | How many imports of a kind (0 function, 1 table, 2 memory, 3 global) a module has: these come first in the indexes of that kind. |
| `same kind` | 189 | 1 when two kinds are the same, else 0. |
| `import read` | 196 | An import: the name of its module, its own name, its kind, its description; its kind and the place after it. |
| `field read` | 201 | — |
| `kind read` | 206 | — |
| `paired with` | 211 | — |
| `import end` | 218 | The place after the description of an import: a function (its type), a table (its kind and limits), a memory (limits), a global (its type and whether it changes), a tag (a flag and type). |
| type `Export` | 228 | The exports: each name, with its kind and its index. |
| `exports of` | 230 | The exports of a module, each name with its kind and index. |
| `export read` | 237 | — |
| `globals of` | 245 | The value of each global the module defines whose start is `i32.const` and `end`, by its index after the imported globals; every other global is passed over by its constant expression. |
| `global read` | 253 | — |
| `global passed` | 258 | — |
| `const end` | 265 | The place after a constant expression of one instruction and `end`: `f32.const`, `f64.const`, `ref.null`, and `i64.const`, `global.get`, `ref.func` with their number. Any other is not read. |
| type `WasmRuntime` | 278 | What the module of the runtime offers: how many types and functions it has, the kind and the limits of its table (its least is the places it has), the limits of its memory, its exports, and the value of each global that starts as `i32.const`. |
| type `RuntimeRead` | 282 | What the module of the runtime offers, or why it cannot take a program: it must define one table of functions and one memory, and every part read must be there. |
| `runtime of` | 284 | What the module of the runtime offers: how many types, functions and places of the table it has, its memory, its exports and the values of its globals. |
| `runtime limited` | 293 | — |
| `runtime listed` | 302 | — |
| `runtime short` | 308 | — |
| `exported global` | 312 | The value of a global the runtime exports by a name: the address of its datum. |
| `data places` | 321 | The data of the program from an address: each entry at a multiple of 8, by its symbol. |
| `data place step` | 324 | The address of one more entry of the pool. |
| `data size` | 330 | The bytes of an entry of the pool. |
| `data bytes` | 334 | The bytes of the data from an address, each word given its value. |
| `word value` | 343 | The value of a word of the pool: a number, or the value of a symbol and a number added. |
| `data missing` | 349 | Every symbol a word of the data names that the module does not have. |
| `word missing` | 352 | The fault of a word of the pool that names a symbol the module does not have. |
| `fn type` | 359 | The type of a function of n words: n i64, one i64. |
| `data segment` | 363 | An active segment of data at an address. |
| `export entry` | 366 | One export of a function. |
| `module of program` | 370 | The module of the program: the runtime, its functions, the start, the data, and the two words. |
| `module read` | 375 | — |
| `module made` | 380 | The module of the program when the runtime exports the three words it needs, else the fault. |
| `unexported` | 387 | — |
| `module laid` | 390 | The module of the program: the functions after the runtime's, the types, the places of the table, the data at the start of the heap and the two words; every fault said. Linear in the program and the runtime. |
| `runtime fn added` | 413 | A function the runtime exports added to the functions by symbol. |
| `widest arity` | 419 | The most words a function takes or a call through a function value gives. |
| `ptr call words` | 422 | The words a call through a function value takes. |
| `wider of` | 441 | The larger of two numbers. |
| `fn fault` | 446 | The fault of a function written, or none. |
| `table fault` | 451 | The fault of a table that cannot hold the functions of the program. |
| `memory fault` | 457 | — |
| `pages for` | 464 | The pages of 64 KiB the memory starts with: enough for the data of the program. |
| type `Additions` | 469 | What the program adds: the widest arity of its types, its functions, the words of each, how many it has, the first place of its table, the index of its start, its segments of data, the pages. |
| `bytes of module` | 475 | The sections of the runtime in their order, each with what the program adds. A section the program adds to and the runtime has none of is made empty first, at its place in the order. |
| `section encoded` | 480 | A section as bytes: its id, its size, its bytes. |
| `section rank` | 487 | The order of the sections: type, import, function, table, memory, global, export, start, element, data count, code, data; a section of names (0) stays where it is. |
| `section ensured` | 494 | The sections with one of an id, made empty at its place in the order when the runtime has none. |
| `section put` | 499 | A section put before the first of a later rank. |
| `element segment` | 506 | The places in the table of the functions of the program, after the runtime's. |
| `vector added` | 510 | A vector of the runtime with items added after its own. |
| `section added` | 513 | A section of the runtime with what the program adds to it. |
| `code entry` | 527 | The body of a function as an entry of the code section: its size, then its bytes. |
| `limits least` | 533 | Limits with their least set: the pages or places a program needs, never fewer than the runtime's. |

When you change a function, change its row.
