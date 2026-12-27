# object.ridgun and relocatable.ridgun: function reference

The object (07): a section (kind, alignment, bytes), a symbol (name, section, offset), a relocation (section, offset, kind, target, number to add). Stage 10 gives it (`generate : L, Target => Object`, 02), so its model is in `back/gen/object`: stage 11 reads it from there and no stage imports a folder to its right (STONE law 2; E417). `back/out/relocatable` is the reader of an ELF64 relocatable object of x86-64, the object of the runtime: the sections loaded with the program are kept, the unwind tables and notes left, a symbol of a kind it does not read and a relocation of a kind the link does not write are refused with their fault. The kinds of relocation read: 1 (64 bits), 2 and 4 (32 bits from the place after them), 9, 41 and 42 (32 bits from the place after them to a word that holds the address), 10 and 11 (32 bits without and with sign).

## `lib/back/gen/object.ridgun` (71 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `SecKind` | 20 | What a section holds: code, data that is only read, data that is written, or n bytes of zeros that the file does not hold. |
| `part of kind` | 23 | The part of an executable (`load parts`) each kind of section lies in. |
| type `ObjSection` | 31 | A section: its kind, the power of two its start is a multiple of, its bytes (none for zeros). |
| type `ObjSymbol` | 35 | A name the object defines: its text, its section (by place in the object) and the bytes after the start of the section. |
| type `RelTarget` | 39 | What an address in a section refers to: a name some object defines, or a place in a section of the same object (a name the object keeps to itself). |
| `AimWay` | 44 | What is written of an address, S the address with the number added to it and P the place it is written at: S; how far S is from P; how far the page of S is from the page of P; where in its page S lies. The pages are those the instructions of ARM64 count in, 4096 bytes whatever the pages of the system are. |
| `AimBy` | 48 | What S is the address of: what the reference names, or the word that holds that address, as code made to be loaded anywhere reads a name (the link makes the word, one for each target). |
| `Holds` | 51 | What the bits of a field are read as: a number with its sign, one without, or a word whole. |
| `BitRun` | 54 | Bits of a place that stand one after another: the first, and how many. |
| `Field` | 59 | Where a value is written: how many bytes are read and written again, the bits of them it goes into, its low bits first, how many low bits of it are not written, which must be 0, and what the bits hold. Some whole bytes, or bits of an instruction whose others stay as they are. |
| type `RelKind` | 62 | How an address is written. A new kind is a row of the three; no function asks which kind it is. |
| `whole field` | 65 | A field of whole bytes. |
| `address whole` | 69 | An address of eight bytes. |
| `four away` | 74 | The four bytes an instruction of x86-64 reaches code or data by: they count from the place after them, which the number added says. |
| `jump field` | 78 | The field of ARM64 of the bits from `at`, `n` of them, that counts words of four bytes, with its sign: a jump. |
| `jump away` | 82 | A jump or a call of ARM64 to code anywhere in a program. |
| `branch away` | 86 | A jump of ARM64 taken on a condition. |
| `page away` | 90 | The page of an address, by an instruction that adds pages to its own (`adrp`). |
| `place in page` | 94 | Where an address lies in its page, in an instruction that counts in units of 2 to the `rank` bytes. |
| `aim value` | 98 | The value a way writes of the address s at the place p. |
| `field fault` | 106 | Why a field cannot hold a value, or Nothing when it does. |
| `run bits` | 115 | How many bits a run holds. |
| `is held by` | 119 | Whether n bits hold a number. |
| `field written` | 126 | A value the field holds written into it at a place of some bytes; the bits beside it stay. |
| `runs put` | 130 | The word `held` with the low bits of v in its runs, the first run first. |
| `low ones` | 137 | A word whose low n bits are 1, n from 1 to 64. |
| `machine number` | 143 | The number of a processor in the header of an ELF file. |
| type `ObjReloc` | 149 | A place in a section where an address goes, and the number added to it. |
| type `Object` | 152 | An object: its sections, the names it defines, the addresses the link writes into it. |
| type `ObjectRead` | 156 | An object made or read, or what could not be made or what its file holds that the link cannot take, each said. |
| `little bytes` | 161 | The bytes of a number, least significant first. |
| `aligned up` | 165 | A number up to the next multiple of a power of two. |
| `list concat` | 169 | The bytes of chunks, one after another. |

## `lib/back/out/relocatable.ridgun` (286 lines)

| Function or type | Line | What it does |
|---|---|---|
| `name at` | 20 | The name that starts at a place of a table of names and ends at the first zero byte after it, or Nothing when the table ends first. |
| `text to zero` | 23 | — |
| type `ElfShdr` | 33 | A header of a section of the file: its name, type, flags, place and size in the file, the sections it names (`link`, `info`), its alignment. |
| `elf shdr` | 37 | The header of a section at a place of the file, named from the table of the names of sections; a name past that table gives Nothing. |
| `elf shdrs` | 48 | The headers of the sections of the file, each read where the file holds it: a file that is not an ELF64 relocatable file for the processor written least significant byte first, or that ends before what its header names, is said. |
| type `ShdrsRead` | 43 | The headers of the sections of a file, or why they cannot be read. |
| `elf table of` | 54 | — |
| `names held` | 62 | The bytes of the table of names whose header is at a place, or Nothing when the file ends before them. |
| `elf named` | 69 | — |
| `shdr added` | 74 | — |
| `elf header holds` | 82 | The magic number, 64 bits, least significant byte first, relocatable, x86-64. |
| `progbits type` | 86 | The types and flags of sections the reader knows (the ELF specification). |
| `symtab type` | 89 | The type of the table of symbols, 2. |
| `rela type` | 92 | The type of a table of relocations with addends, 4. |
| `nobits type` | 95 | The type of a section of zeros, 8. |
| `alloc flag` | 98 | The flag of a section loaded with the program, 2. |
| `write flag` | 101 | The flag of a section the program writes, 1. |
| `exec flag` | 104 | The flag of a section of code, 4. |
| `parsed elf object` | 111 | The object of a relocatable file: every section the program holds when it runs, the names the file offers, and every address of a kept section. A section of a type the link does not know, a name in a section of zeros the file shares (`COMMON`), and a kind of address the link does not write are said, never left out. |
| `range fault` | 119 | A section whose bytes the file does not hold: said, so no byte is read past the end of the file. |
| `elf object of` | 124 | The object of an ELF file whose header holds: its kept sections, symbols and relocations, or the faults that stop it. |
| `kept sections` | 137 | The sections of the file the program holds when it runs, each by its place in the file with its place in the object: in the order of the file. A section with none is not kept. |
| `kept fold` | 140 | The sections an object keeps, numbered in their order, with the faults of a kind not read. |
| `is kept` | 146 | Whether a section is kept: loaded with the program, and not unwind tables. |
| `kind fault` | 150 | A section the program would hold that is not code, data or zeros. |
| `section kept` | 153 | The number a section of the file has among the kept ones, or none. |
| `section kind` | 156 | The kind of a kept section from its flags and type: code, data read only, data, zeros. |
| `section bytes` | 163 | The bytes of a section of the file, none for zeros. |
| type `ElfSym` | 170 | An entry of the table of symbols: its name, its binding (0 its file's own), its type (3 a section), the section it is in (0 none: defined elsewhere; 0xfff2 the shared zeros), its value. |
| `elf sym` | 174 | Entry k of a table of symbols, named from its table of names; a name past that table gives Nothing. |
| `sym kept` | 182 | — |
| `symbols and relocs` | 187 | The symbols an object defines that other objects may use and the relocations of its kept sections; a common symbol is refused. |
| `symbols named` | 192 | — |
| `symbol defined` | 208 | A name the file offers: bound outside its file (global or weak) and in a kept section. |
| type `RelaRead` | 215 | An address read: the reloc, or what it holds that the link cannot write. |
| `reloc got` | 217 | A relocation read, or its fault. |
| `reloc fault` | 222 | The fault of a relocation of a kind the link does not write. |
| `elf rela` | 227 | Relocation k of a table of relocations. |
| `rel kind of` | 236 | The kinds of address the link writes, by the number the specification of ELF for the processor gives each. |
| `x64 kind` | 242 | Of x86-64: 1 (64 bits), 2 and 4 (32 bits from the place after it, to data and to code), 9, 41 and 42 (the same to the word that holds the address), 10 (32 bits without sign), 11 (32 bits signed). |
| `word away` | 255 | The four bytes that hold how far a place is. |
| `arm64 kind` | 262 | Of ARM64: 257 (64 bits), 261 (32 bits from its place), 273 and 280 (a load and a jump within a megabyte), 274 (an address within a megabyte), 279 (a jump on one bit), 282 and 283 (a jump and a call), 275 (a page), 277 to 299 (a place in a page, in the units of the access: one byte in an addition and in a load of a byte, then 2, 4, 8 and 16), 311 and 312 (the page of the word that holds the address, and its place there). |
| type `TargetAt` | 285 | What an address refers to: a name of the file's own, or a section, is a place in a section of the object (its value added); a name bound outside is a name. |
| `rela target` | 288 | What an address refers to, or nothing for a section of the file the object does not keep. |
| `rela of` | 295 | A relocation of the file as the link takes it, by a clause for each case: a kind the link does not write, an address in a section not kept, an address of a section not kept (each a fault with its byte), or the relocation. |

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
