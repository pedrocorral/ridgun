# src/main/ridgun/lib/back/runtime/rtentries.ridgun: function reference

Written with the source on 2026-12-11 (ridgunc 1.1.37). One row for each function, in source order.

Source: `src/main/ridgun/lib/back/runtime/rtentries.ridgun`. It imports `names` and `elf64`. `x86_64`, `arm64` and `wasm` import it.

## (top of file)
The numbers of the entries of the runtime (ADR-0032, FINDINGS E12). The back ends call an entry of the runtime by number: x86-64 and ARM64 through the slot of the jump table at the start of the text (slot n at 0x401000 + 8n), WebAssembly through a table of its exports. The entries are listed here in the order of their numbers; every back end keeps its code or its address of an entry under the entry's name, and calls it by the name.

Why: up to 1.1.36 the order was written four times (`wasm rt name`, the list of the generator of `x86flat.ridgun`, the comments of the ARM64 stubs, and the blob's addresses by number), and 166 calls wrote the number (55 `x86 call rt`, 47 `arm64 bl rt`, 65 `wasm rt`). Not chosen: a number for each back end (the slot of a call must be the same in the table the image holds and at the call), or names alone (the slots of the jump table are positions in the image).

The first 56 entries (`rt slot entries`) are the slots of the jump table; the other ten only the WebAssembly back end calls by number, since the native back ends have code of their own for them. An entry is the function `__rg_rt_<name>` of the runtime of IR (src/main/runtime/core). The eight slots of `context ::` and `shared ::` (43 to 46, 49 to 52) are routines of the old blob alone: the runtime of IR does not define them and no instruction calls them.

| Function | Line | What it does | Cost and notes |
|---|---|---|---|
| `rt frame entries`, `rt match entries`, `rt value entries`, `rt wasm entries` | 21 | The names of the entries in the order of their numbers, in four lists (a list literal is one line). | |
| `rt slot entries` | 35 | The entries of the jump table: the first three lists. | Made once (`idem ::`). |
| `rt entry names` | 38 | Every entry, in the order of the numbers. | Made once. |
| `rt slot count` | 42 | The slots of the jump table: 56. | The generator of x86flat.ridgun links the runtime after them; `x86 flat placed` stops a build whose table has another size. |
| `rt entry count` | 45 | The entries: 66. | |
| `rt entry map of`, `rt entry map` | 48 | The number of each name. | Made once. |
| `rt slot` | 35 | The number of an entry, -1 for a name that is none. | One search of the map. |
| `rt entry name`, `rt entry at` | 60 | The name of entry k; "" out of range. | |
| `rt table vaddr` | 70 | The address of the jump table: `image text vaddr`. | |
| `rt index vaddr` | 73 | The address of slot k. | |
| `rt slot vaddr` | 77 | The address of the slot of an entry, by its name: what `x86 call rt` and `arm64 bl rt` call. | |

Functions documented: 17
