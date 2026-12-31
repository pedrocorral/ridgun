# wasm.ridgun: function reference

Stage 11 for wasm32 (FR-COMP-026): the module of the program is the module of the runtime with the program put into it. Nothing of the runtime is numbered again: the functions of the program come after the runtime's, their types after its types, their places in the table after its places, their data where its heap started, and the heap then starts after them. The runtime reads two words the compiler writes (pal/wasm32.ll): where the heap starts, and the place in the table of the start of the program. A section the program adds to and the runtime lacks is made empty at its place; a runtime without one table or one memory, a symbol the module does not have, a table or a memory too small, and a part of the runtime that cannot be read are said.

**Why the reads refuse.** Every read of the module of the runtime is of bytes that are there: a number that runs past the end of its section or past five bytes, a name longer than its section, an import of a kind not known, a constant expression of more than one instruction, give nothing, and the module is refused with the part that could not be read (`runtime short`). Each section is read with the number it starts with (`WasmSection`: the count of a vector, the length of the name of a custom section, the index of the start, the count of the data), so the writer adds to that number and never reads a section twice. Not chosen: a byte past the end read as 0 (a module that is cut short would give a program that runs wrong, law 5), a check of the whole module before reading it (a second reader of the same bytes).

## `lib/back/out/wasm.ridgun` (551 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `WasmSection` | 30 | A section of a module: its id, the number every section starts with (the count of a vector, the length of the name of a custom section, the index of the start, the count of the data), and the bytes after that number. |
| type `Leb` | 38 | A number read: its value and the place after it. |
| type `NameAt` | 41 | A name read: its text and the place after it. |
| `byte at` | 44 | The byte at a place, when the bytes reach it. |
| `read uleb` | 50 | An unsigned LEB128 number of 32 bits at a place: at most five bytes. |
| `uleb from` | 53 | The bytes of an unsigned number from a place, seven bits each. |
| `read sleb` | 61 | A signed LEB128 number of 32 bits at a place: at most five bytes. |
| `sleb from` | 64 | The bytes of a signed number from a place, the sign from bit 6 of the last. |
| `leb skipped` | 73 | The place after a LEB128 number of at most `left` bytes whose value is not needed. |
| `end of leb` | 81 | The place after a number, when it was read. |
| `ended at` | 87 | The place after the `end` of a constant expression, when the byte at a place is `end`. |
| `ended past` | 92 | — |
| `end inside` | 98 | A place, when the bytes reach up to it. |
| `unfit runtime` | 104 | Bytes that are no module this writer can put a program into, and why: nothing is written. |
| `module sections` | 110 | The sections of a module, or none when its first bytes are not those of WebAssembly 1. |
| `sections read from` | 116 | Every section of a module from a place, in order. Linear in the bytes. |
| `section sized` | 122 | — |
| `section headed` | 128 | — |
| `section of id` | 133 | The section of an id, or none. |
| `vector count` | 140 | The count of a section that is a vector, and its items as bytes; a module without the section has none of its items. |
| `vector items` | 145 | The items of a section that is a vector, after its count. |
| `read name` | 151 | A name: its length, then its bytes. |
| type `Limits` | 159 | Limits: their flag, the least, the most when bit 0 of the flag is set, and the place after them. |
| `limits at` | 161 | — |
| `limits topped` | 167 | — |
| `limits ended` | 172 | — |
| `limits bytes` | 178 | The bytes of limits. |
| `imported of` | 185 | How many imports of a kind (0 function, 1 table, 2 memory, 3 global) a module has: these come first in the indexes of that kind. |
| `same kind` | 192 | 1 when two kinds are the same, else 0. |
| `import read` | 199 | An import: the name of its module, its own name, its kind, its description; its kind and the place after it. |
| `field read` | 204 | Field fd of a record of type t read from a value: its part in the block of the record's constructor, with that block's number of parts; an `Unlowered` fault for a type that is no record or a field it does not hold. |
| `kind read` | 209 | — |
| `paired with` | 214 | — |
| `import end` | 221 | The place after the description of an import: a function (its type), a table (its kind and limits), a memory (limits), a global (its type and whether it changes), a tag (a flag and type). |
| type `Export` | 231 | The exports: each name, with its kind and its index. |
| `exports of` | 233 | The exports of a module, each name with its kind and index. |
| `export read` | 240 | — |
| `globals of` | 247 | The value of each global the module defines whose start is `i32.const` and `end`, by its index after the imported globals; every other global is passed over by its constant expression. |
| `global read` | 255 | — |
| `global passed` | 260 | — |
| `const end` | 267 | The place after a constant expression of one instruction and `end`: `f32.const`, `f64.const`, `ref.null`, and `i64.const`, `global.get`, `ref.func` with their number. Any other is not read. |
| type `WasmRuntime` | 303 | What the module of the runtime offers: how many types and functions it has, the kind and the limits of its table (its least is the places it has), the limits of its memory, its exports, and the value of each global that starts as `i32.const`. |
| type `RuntimeRead` | 280 | The module of the runtime read, before stage 10 writes a body: its sections, what was read of them, what it offers the code of a program, the addresses of the two words the program fills (where the heap starts, and the place in the table of its start), and the index of the function the module is entered by. |
| `runtime read` | 283 | The runtime from its bytes; none, with why, when they do not read or it does not export what a program needs. |
| `offer read` | 286 | — |
| `functions exported` | 297 | The functions the runtime exports, each with its index. |
| `runtime of` | 314 | What the module of the runtime offers: how many types, functions and places of the table it has, its memory, its exports and the values of its globals. |
| `runtime limited` | 325 | — |
| `runtime listed` | 337 | — |
| `runtime short` | 343 | — |
| `exported fn` | 349 | The index of a function the runtime exports, by its name: the runtime gives `rg_wasm_run`, which sets it up, runs the program and waits for the work offered; the module exports it as `ridgun_main`. |
| `exported global index` | 355 | The index of a global the runtime exports. |
| `exported global` | 361 | The value of a global the runtime exports by a name: the address of its datum. |
| `data bytes` | 370 | The bytes of the data from an address, each word given its value, and every symbol a word names that the module does not have. |
| `words put` | 381 | The words of a datum put into bytes from a place, and the symbols they name that the module does not have, the last first. A word that names a symbol of the module is the number of its value. |
| `fn type` | 391 | The type of a function of n words: n i64, one i64. |
| `signed half` | 396 | An active segment of data at an address. A word of 32 bits as the number its bits give with their sign: how a constant of 32 bits is written. |
| `data segment` | 399 | An active segment of data at an address. |
| `word segment` | 403 | A segment of one word at an address. |
| `export entry` | 406 | One export of a function. |
| `fn fault` | 409 | The fault of a function written, or none. |
| `pages most` | 416 | What a module may ask of a memory, in pages of 64 KiB, and of a table, in places (WebAssembly core specification, *Validation*, *Types*: *Memory Types* and *Table Types*): an address is a word of 32 bits, and a module that asks for more is not loaded. The runtime may say less of its own. |
| `places most` | 419 | — |
| `limit held` | 423 | The most of a limit: what the module of the runtime says, and never more than a module may ask. |
| `table fault` | 426 | The fault of a table that cannot hold the functions of the program. |
| `memory fault` | 434 | The data known when the program is built, whose end is at address top. |
| `memory page` | 441 | The bytes of a page of memory. |
| `pages for` | 445 | The pages of 64 KiB the memory starts with: enough for the data of the program. |
| type `Additions` | 452 | What the program adds: the words each of its types takes, its functions, how many it has, the first place of its table, the index of its start, its segments of data, the pages. |
| `additions held` | 456 | What a program adds to the module of the runtime: its functions, its data at their addresses, the two words, and how large the table and the memory are to be; none when they have no room for it, or when it names what the module does not have. |
| `module bytes` | 477 | The sections of the runtime in their order, each with what the program adds. A section the program adds to and the runtime has none of is made empty first, at its place in the order. |
| `section encoded` | 484 | A section as bytes: its id, its size, its bytes. |
| `section rank` | 492 | The order of the sections: type, import, function, table, memory, global, export, start, element, data count, code, data; a section of names (0) stays where it is. |
| `section ensured` | 499 | The sections with one of an id, made empty at its place in the order when the runtime has none. |
| `section put` | 504 | A section put before the first of a later rank. |
| `element segment` | 511 | The places in the table of the functions of the program, after the runtime's. |
| `Added` | 518 | A section of the runtime with its count set, and the bytes the program adds after its own. |
| `vector added` | 521 | A vector of the runtime with items added after its own. |
| `numbers added` | 525 | The same with items of a few numbers each. |
| `section written` | 529 | A section written whole by the program, of its count and its bytes. |
| `section added` | 533 | A section of the runtime with what the program adds to it. |
| `code entry` | 550 | The body of a function as an entry of the code section: its size, then its bytes. |
| `type entry` | 555 | The index of the type of a function, as the section of functions holds it. |
| `limits least` | 561 | Limits with their least set: the pages or places a program needs, never fewer than the runtime's. |

When you change a function, change its row.
