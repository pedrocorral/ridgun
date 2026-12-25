# wasm.ridgun: function reference

Stage 11 for wasm32 (FR-COMP-026): the module of the program is the module of the runtime with the program put into it. Nothing of the runtime is numbered again: the functions of the program come after the runtime's, their types after its types, their places in the table after its places, their data where its heap started, and the heap then starts after them. The runtime reads two words the compiler writes (pal/wasm32.ll): where the heap starts, and the place in the table of the start of the program. A section the program adds to and the runtime lacks is made empty at its place; a runtime without one table or one memory, a symbol the module does not have, a table or a memory too small, and a part of the runtime that cannot be read are said.

**Why the reads refuse.** Every read of the module of the runtime is of bytes that are there: a number that runs past the end of its section or past five bytes, a name longer than its section, an import of a kind not known, a constant expression of more than one instruction, give nothing, and the module is refused with the part that could not be read (`runtime short`). Each section is read with the number it starts with (`WasmSection`: the count of a vector, the length of the name of a custom section, the index of the start, the count of the data), so the writer adds to that number and never reads a section twice. Not chosen: a byte past the end read as 0 (a module that is cut short would give a program that runs wrong, law 5), a check of the whole module before reading it (a second reader of the same bytes).

## `lib/back/out/wasm.ridgun` (551 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `WasmSection` | 30 | A section of a module: its id, the number every section starts with (the count of a vector, the length of the name of a custom section, the index of the start, the count of the data), and the bytes after that number. |
| type `WasmModule` | 33 | What the writer gives: the bytes of the module, or every fault that stops it. |
| type `Leb` | 41 | A number read: its value and the place after it. |
| type `NameAt` | 44 | A name read: its text and the place after it. |
| `byte at` | 47 | The byte at a place, when the bytes reach it. |
| `read uleb` | 53 | An unsigned LEB128 number of 32 bits at a place: at most five bytes. |
| `uleb from` | 56 | The bytes of an unsigned number from a place, seven bits each. |
| `read sleb` | 64 | A signed LEB128 number of 32 bits at a place: at most five bytes. |
| `sleb from` | 67 | The bytes of a signed number from a place, the sign from bit 6 of the last. |
| `leb skipped` | 76 | The place after a LEB128 number of at most `left` bytes whose value is not needed. |
| `end of leb` | 84 | The place after a number, when it was read. |
| `ended at` | 90 | The place after the `end` of a constant expression, when the byte at a place is `end`. |
| `ended past` | 96 | — |
| `end inside` | 102 | A place, when the bytes reach up to it. |
| type `SectionsRead` | 110 | The sections of a module, or why they cannot be read: a module whose first bytes are not those of WebAssembly 1, that ends before the bytes a section names, or whose section does not start with its number, is said; every later read is inside the bytes of one section. |
| `module sections` | 112 | The sections of a module, or none when its first bytes are not those of WebAssembly 1. |
| `sections read from` | 118 | Every section of a module from a place, in order. Linear in the bytes. |
| `section sized` | 124 | — |
| `section headed` | 130 | — |
| `section of id` | 135 | The section of an id, or none. |
| `vector count` | 142 | The count of a section that is a vector, and its items as bytes; a module without the section has none of its items. |
| `vector items` | 147 | The items of a section that is a vector, after its count. |
| `read name` | 153 | A name: its length, then its bytes. |
| type `Limits` | 160 | Limits: their flag, the least, the most when bit 0 of the flag is set, and the place after them. |
| `limits at` | 162 | — |
| `limits topped` | 169 | — |
| `limits ended` | 174 | — |
| `limits bytes` | 180 | The bytes of limits. |
| `imported of` | 187 | How many imports of a kind (0 function, 1 table, 2 memory, 3 global) a module has: these come first in the indexes of that kind. |
| `same kind` | 194 | 1 when two kinds are the same, else 0. |
| `import read` | 201 | An import: the name of its module, its own name, its kind, its description; its kind and the place after it. |
| `field read` | 206 | — |
| `kind read` | 211 | — |
| `paired with` | 216 | — |
| `import end` | 223 | The place after the description of an import: a function (its type), a table (its kind and limits), a memory (limits), a global (its type and whether it changes), a tag (a flag and type). |
| type `Export` | 233 | The exports: each name, with its kind and its index. |
| `exports of` | 235 | The exports of a module, each name with its kind and index. |
| `export read` | 242 | — |
| `globals of` | 250 | The value of each global the module defines whose start is `i32.const` and `end`, by its index after the imported globals; every other global is passed over by its constant expression. |
| `global read` | 258 | — |
| `global passed` | 263 | — |
| `const end` | 270 | The place after a constant expression of one instruction and `end`: `f32.const`, `f64.const`, `ref.null`, and `i64.const`, `global.get`, `ref.func` with their number. Any other is not read. |
| type `WasmRuntime` | 283 | What the module of the runtime offers: how many types and functions it has, the kind and the limits of its table (its least is the places it has), the limits of its memory, its exports, and the value of each global that starts as `i32.const`. |
| type `RuntimeRead` | 287 | What the module of the runtime offers, or why it cannot take a program: it must define one table of functions and one memory, and every part read must be there. |
| `runtime of` | 289 | What the module of the runtime offers: how many types, functions and places of the table it has, its memory, its exports and the values of its globals. |
| `runtime limited` | 298 | — |
| `runtime listed` | 307 | — |
| `runtime short` | 313 | — |
| `exported fn` | 318 | The index of a function the runtime exports, by its name: the runtime gives `rg_wasm_run`, which sets it up, runs the program and waits for the work offered; the module exports it as `ridgun_main`. |
| `exported global index` | 325 | The index of a global the runtime exports. |
| `exported global` | 332 | The value of a global the runtime exports by a name: the address of its datum. |
| `data places` | 341 | The data of the program from an address: each entry at a multiple of 8, by its symbol. |
| `data placed from` | 344 | The address of one more entry of the pool. |
| `data size` | 350 | The bytes of an entry of the pool. |
| `data end` | 354 | Where a run of data placed from an address ends. |
| `data bytes` | 359 | The bytes of the data from an address, each word given its value, and every symbol a word names that the module does not have. |
| `word resolved` | 368 | The eight bytes of a word of the data put after those before it, or, for a symbol the module does not have, the sentence that says so. |
| `fn type` | 376 | The type of a function of n words: n i64, one i64. |
| `data segment` | 380 | An active segment of data at an address. |
| `export entry` | 383 | One export of a function. |
| `module of program` | 387 | The module of the program: the runtime, its functions, the start, the data, and the two words. |
| `placed text` | 393 | What stage 10 writes of a program for this target, as text: each function, or what is wrong. |
| `ProgramPlaced` | 400 | A program given its places in the runtime: the sections of the runtime, what was read of them, what the program adds; or what is wrong with either. |
| `program placed` | 402 | The program given its places in the runtime, read section by section, or what is wrong with either. |
| `module read` | 407 | — |
| `module made` | 412 | The module of the program when the runtime exports the three words it needs, else the fault. |
| `unexported` | 417 | — |
| `module laid` | 420 | The module of the program: the functions after the runtime's, the types, the places of the table, the data at the start of the heap and the two words; every fault said. Linear in the program and the runtime. |
| `marks rows` | 448 | The words of marks of the functions of the program, a row for each in the order of their places in the table, each of as many words as the longest (common/repr, `kinds row word`). |
| `marks name` | 451 | — |
| `runtime fn added` | 454 | A function the runtime exports added to the functions by symbol. |
| `arities of` | 461 | How many words a function takes, and how many each of its calls through a function value gives: a type of the module for each number met, and none for the numbers between them. |
| `ptr call words` | 464 | The words a call through a function value takes. |
| `fn fault` | 486 | The fault of a function written, or none. |
| `table fault` | 491 | The fault of a table that cannot hold the functions of the program. |
| `memory fault` | 497 | — |
| `pages for` | 504 | The pages of 64 KiB the memory starts with: enough for the data of the program. |
| type `Additions` | 511 | What the program adds: the words each of its types takes, its functions, how many it has, the first place of its table, the index of its start, its segments of data, the pages. |
| `bytes of module` | 517 | The sections of the runtime in their order, each with what the program adds. A section the program adds to and the runtime has none of is made empty first, at its place in the order. |
| `section encoded` | 523 | A section as bytes: its id, its size, its bytes. |
| `section rank` | 531 | The order of the sections: type, import, function, table, memory, global, export, start, element, data count, code, data; a section of names (0) stays where it is. |
| `section ensured` | 538 | The sections with one of an id, made empty at its place in the order when the runtime has none. |
| `section put` | 543 | A section put before the first of a later rank. |
| `element segment` | 550 | The places in the table of the functions of the program, after the runtime's. |
| `Added` | 554 | A section of the runtime with its count set, and the bytes the program adds after its own. |
| `vector added` | 557 | A vector of the runtime with items added after its own. |
| `section written` | 561 | A section written whole by the program, of its count and its bytes. |
| `section added` | 564 | A section of the runtime with what the program adds to it. |
| `code entry` | 578 | The body of a function as an entry of the code section: its size, then its bytes. |
| `type entry` | 583 | The index of the type of a function, as the section of functions holds it. |
| `limits least` | 589 | Limits with their least set: the pages or places a program needs, never fewer than the runtime's. |

When you change a function, change its row.
