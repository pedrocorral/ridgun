# object.ridgun and relocatable.ridgun: function reference

The object (07): a section (kind, alignment, bytes), a symbol (name, section, offset), a relocation (section, offset, kind, target, number to add). Stage 10 gives it (`generate : L, Target => Object`, 02), so its model is in `back/gen/object`: stage 11 reads it from there and no stage imports a folder to its right (STONE law 2; E417). `back/out/relocatable` is the reader of an ELF64 relocatable object of x86-64, the object of the runtime: the sections loaded with the program are kept, the unwind tables and notes left, a symbol of a kind it does not read and a relocation of a kind the link does not write are refused with their fault. The kinds of relocation read: 1 (64 bits), 2 and 4 (32 bits from the place after them), 9, 41 and 42 (32 bits from the place after them to a word that holds the address), 10 and 11 (32 bits without and with sign).

## `lib/back/gen/object.ridgun` (71 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `SecKind` | 19 | What a section holds: code, data that is only read, data that is written, or n bytes of zeros that the file does not hold. |
| `part of kind` | 22 | The part of an executable (`load parts`) each kind of section lies in. |
| type `ObjSection` | 30 | A section: its kind, the power of two its start is a multiple of, its bytes (none for zeros). |
| type `ObjSymbol` | 34 | A name the object defines: its text, its section (by place in the object) and the bytes after the start of the section. |
| type `RelTarget` | 38 | What an address in a section refers to: a name some object defines, or a place in a section of the same object (a name the object keeps to itself). |
| type `RelKind` | 43 | How the address is written: 32 bits, from the place after it (`Pc32`); 64 bits; 32 bits that read as a number without sign; 32 bits that read as a signed number; 32 bits from the place after it to a word that holds the address (`GotPc32`: the link makes the word, one for each target). |
| type `ObjReloc` | 46 | A place in a section where an address goes, and the number added to it. |
| type `Object` | 49 | An object: its sections, the names it defines, the addresses the link writes into it. |
| type `ObjectRead` | 53 | An object made or read, or what could not be made or what its file holds that the link cannot take, each said. |
| `little bytes` | 58 | The bytes of a number, least significant first. |
| `aligned up` | 62 | A number up to the next multiple of a power of two. |
| `list concat` | 66 | The bytes of chunks, one after another. |

## `lib/back/out/relocatable.ridgun` (286 lines)

| Function or type | Line | What it does |
|---|---|---|
| `name at` | 18 | The name that starts at a place of a table of names and ends at the first zero byte after it, or Nothing when the table ends first. |
| `text to zero` | 21 | — |
| type `ElfShdr` | 31 | A header of a section of the file: its name, type, flags, place and size in the file, the sections it names (`link`, `info`), its alignment. |
| type `Kept` | 34 | What a section of the file becomes: kept as the section at a place of the object, or not kept. |
| `elf shdr` | 38 | The header of a section at a place of the file, named from the table of the names of sections; a name past that table gives Nothing. |
| `elf shdrs` | 49 | The headers of the sections of the file, each read where the file holds it: a file that is not an ELF64 relocatable file for x86-64 written least significant byte first, or that ends before what its header names, is said. |
| type `ShdrsRead` | 44 | The headers of the sections of a file, or why they cannot be read. |
| `elf table of` | 55 | — |
| `names held` | 63 | The bytes of the table of names whose header is at a place, or Nothing when the file ends before them. |
| `elf named` | 70 | — |
| `shdr added` | 75 | — |
| `elf header holds` | 83 | The magic number, 64 bits, least significant byte first, relocatable, x86-64. |
| `progbits type` | 87 | The types and flags of sections the reader knows (the ELF specification). |
| `symtab type` | 90 | The type of the table of symbols, 2. |
| `rela type` | 93 | The type of a table of relocations with addends, 4. |
| `nobits type` | 96 | The type of a section of zeros, 8. |
| `unwind type` | 101 | The type of the tables of unwinding of x86-64 (`.eh_frame`): no code reads them, as no code of the runtime or of the program unwinds its stack. |
| `alloc flag` | 104 | The flag of a section loaded with the program, 2. |
| `write flag` | 107 | The flag of a section the program writes, 1. |
| `exec flag` | 110 | The flag of a section of code, 4. |
| `parsed elf object` | 117 | The object of a relocatable file: every section the program holds when it runs, the names the file offers, and every address of a kept section. A section of a type the link does not know, a name in a section of zeros the file shares (`COMMON`), and a kind of address the link does not write are said, never left out. |
| `range fault` | 125 | A section whose bytes the file does not hold: said, so no byte is read past the end of the file. |
| `elf object of` | 130 | The object of an ELF file whose header holds: its kept sections, symbols and relocations, or the faults that stop it. |
| `kept sections` | 142 | The sections the program holds when it runs, numbered in the order of the file. |
| `kept fold` | 145 | The sections an object keeps, numbered in their order, with the faults of a kind not read. |
| `is kept` | 151 | Whether a section is kept: loaded with the program, and not unwind tables. |
| `kind fault` | 155 | A section the program would hold that is not code, data or zeros. |
| `section kept` | 158 | The number a section of the file has among the kept ones, or none. |
| `section kind` | 163 | The kind of a kept section from its flags and type: code, data read only, data, zeros. |
| `section bytes` | 170 | The bytes of a section of the file, none for zeros. |
| `align at least` | 175 | The alignment of a section, at least 1. |
| type `ElfSym` | 182 | An entry of the table of symbols: its name, its binding (0 its file's own), its type (3 a section), the section it is in (0 none: defined elsewhere; 0xfff2 the shared zeros), its value. |
| `elf sym` | 186 | Entry k of a table of symbols, named from its table of names; a name past that table gives Nothing. |
| `sym kept` | 194 | — |
| `symbols and relocs` | 199 | The symbols an object defines that other objects may use and the relocations of its kept sections; a common symbol is refused. |
| `symbols named` | 204 | — |
| `kept at` | 220 | Where a section of the file lies in the object: at its place there, or not kept (`Kept`: a section the table does not name is not kept). |
| `kept somewhere` | 223 | Whether a section of the file is kept. |
| `symbol defined` | 230 | A name the file offers: bound outside its file (global or weak) and in a kept section. |
| type `RelaRead` | 237 | An address read: the reloc, or what it holds that the link cannot write. |
| `reloc got` | 239 | A relocation read, or its fault. |
| `reloc fault` | 244 | The fault of a relocation of a kind the link does not write. |
| `elf rela` | 249 | Relocation k of a table of relocations. |
| `rel kind of` | 261 | The kinds of address of x86-64 the link writes: 1 (64 bits), 2 and 4 (32 bits from the place after it, to data and to code), 9, 41 and 42 (32 bits from the place after it to the word that holds the address, as code made to be loaded anywhere reads a name), 10 (32 bits without sign), 11 (32 bits signed). |
| type `TargetAt` | 274 | What an address refers to: a name of the file's own, or a section, is a place in a section of the object (its value added); a name bound outside is a name. |
| `rela target` | 277 | What an address refers to, or nothing for a section of the file the object does not keep. |
| `rela of` | 284 | A relocation of the file as the link takes it, by a clause for each case: a kind the link does not write, an address in a section not kept, an address of a section not kept (each a fault with its byte), or the relocation. |

## `lib/common/packed.ridgun` (127 lines)

Bytes held one after another (07: bytes are built in a tensor of bytes, not in a list with one `Int` for each): what an object file, a section of it, an image and a module are made of. A part of some bytes is the same tensor from another place, so none is copied to be read; bytes gathered are each copied once, into the tensor that holds the whole. `by_len` bytes of a tensor, from its place `by_from`. The bytes of a list, each 0 to 255. The n bytes from a place of others, which hold them. n bytes of zero, for what is written into them. The byte at a place the bytes reach.

| Function or type | Line | What it does |
|---|---|---|
| `Bytes` | 13 | `by_len` bytes of a tensor, from its place `by_from`. |
| `bytes of list` | 16 | The bytes of a list, each 0 to 255. |
| `bytes part` | 20 | The n bytes from a place of others, which hold them. |
| `bytes zero` | 24 | n bytes of zero, for what is written into them. |
| `byte of` | 28 | The byte at a place the bytes reach. |
| `byte held` | 31 | — |
| `little at` | 36 | The number of the n bytes at a place, least significant first; eight bytes wrap as a word does. Every read is inside a range the reader checked against the length of the bytes first. |
| `little held` | 39 | — |
| `bytes put` | 45 | Bytes put into others at a place, which holds them: those written into are changed. |
| `held copied` | 48 | — |
| `numbers put` | 56 | The bytes of a list put into others at a place. |
| `numbers run` | 59 | — |
| `bytes gathered` | 66 | Bytes one after another, as one. |
| `gathered put` | 72 | — |
| `bytes alone` | 80 | The bytes as a tensor that holds them and no other, for a file: the one they lie in when they are all of it. |
| `held alone` | 83 | — |
| `bytes listed` | 89 | The bytes as numbers, in their order. |
| `listed from` | 92 | — |
| `bytes unpacked` | 103 | The first n bytes the lines hold; the last four may hold one or two more, which are no byte. |
| `lines unpacked` | 109 | — |
| `fours unpacked` | 115 | — |
