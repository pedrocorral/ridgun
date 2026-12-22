# link.ridgun: function reference

Stage 11, the link of the encoder (07): objects into one image at one address. The sections are laid by kind (code, data read only, data, zeros), each aligned, in the order of the objects; every name gets its address; a name defined twice, a name no object defines and a start no object defines are said; every relocation writes its address, and one that does not fit is said. A relocation that reads an address from a word (`GotPc32`) gets the word from a section of data the link makes after the objects, one word for each target. Linear in the bytes and the relocations.

## `lib/back/out/link.ridgun` (282 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `Image` | 23 | The image of a program: the address its first byte is loaded at, the bytes left at its head for the headers of the file, the bytes after them, the bytes it takes in memory (its zeros after its bytes), and the address it starts at. |
| type `ImagePart` | 27 | A part of the image: what its pages allow, the address it starts at, the bytes the file holds of it, and the bytes it takes in memory (its zeros after its bytes). |
| type `Linked` | 30 | What the link gives: the image, or every fault that stops it. |
| type `Placed` | 33 | A section laid out: the object and the place of the section in it, its address. |
| `kind rank` | 36 | The order of the kinds in the image. |
| `section size` | 43 | The bytes a section takes in memory, zeros included. |
| `section key` | 51 | The key of a section of an object in the tables of the link. |
| `image linked` | 56 | The objects linked at `load`, with `head` bytes for the headers of the file, starting at the name `start`. |
| `sections of rank` | 72 | The sections of one kind, each as (object, place), in the order of the objects. |
| `ranked places` | 75 | — |
| `sections laid` | 79 | The address of every section in order, each aligned. Linear in the sections. |
| `part start` | 86 | — |
| type `Names` | 93 | The address of every name the objects define, and the names defined more than once. |
| `names of` | 95 | The address of every name the objects define, and how many define each. |
| `name added` | 98 | One name defined added to the table. |
| `names given twice` | 105 | The faults of the names more than one object defines. |
| `twice said` | 110 | The fault of one name defined twice. |
| `names missing` | 116 | Every name an address refers to that no object defines, each said once. |
| `absent said` | 121 | The fault of a name no object defines. |
| `name wanted` | 124 | A name a relocation needs and the table does not have, kept once. |
| `image of` | 132 | The bytes of the image: each section at its address, the gaps between them zeros, every address written into its place; then what does not fit, said. |
| `image part` | 144 | A part of the image, when a section is in it: from its first section to the end of its last, the part of the code from the headers of the file, which stand before it. |
| `part spanned` | 153 | — |
| `placed end` | 158 | — |
| `max end` | 161 | The larger of an end so far and the end of a section. |
| `is zeros` | 166 | Whether a section holds zeros only, which the file does not write. |
| type `Patch` | 174 | An address written: the bytes it puts at an address of the image, or why it does not fit. |
| `patch fault` | 176 | The fault of an address that does not fit, or none. |
| `patch map` | 182 | Every byte the addresses put, by its address in the image. |
| `patch bytes` | 185 | The bytes of one address put in the map of the bytes of the image. |
| `objs written` | 190 | The address every relocation of every object writes. |
| `reloc written` | 195 | An address: where it goes (P), what it refers to (S), the number added (A); for `GotPc32`, S is the word that holds the address. |
| `address patch` | 202 | An address written at p: its value v, or for `GotPc32` the word that holds it. |
| `fitted patch` | 211 | The 32 bits of an address that fits between two bounds, or the fault that it does not. |
| `reached address` | 216 | — |
| `image bytes` | 222 | The bytes from `next` on: zeros up to each section, then its bytes with the addresses written. |
| `zero bytes` | 229 | n zero bytes. |
| type `GotWords` | 236 | Code made to be loaded anywhere reads the address of a name from a word (`GotPc32`). The link makes one word for each target, in a section of data of its own after the objects, and writes the target's address into it. |
| `got key` | 239 | The key of a target: a name is one target for every object; a place in a section, one of its own. |
| type `GotTable` | 246 | Every target read through a word, numbered in the order first met; the table carries how many it has, so a target is numbered in the time of one look. |
| `words of names` | 248 | — |
| `got target added` | 251 | — |
| `got word place` | 261 | The address of the word of a target. |
| `got written` | 267 | Each word given the address of its target. |
| `got patch` | 270 | — |
| `is got reloc` | 275 | Whether a relocation reads an address from a word of the link. |

When you change a function, change its row.
