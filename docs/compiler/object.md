# object.ridgun and relocatable.ridgun: function reference

The object (07): a section (kind, alignment, bytes), a symbol (name, section, offset), a relocation (section, offset, kind, target, number to add). Stage 10 gives it (`generate : L, Target => Object`, 02), so its model is in `back/gen/object`: stage 11 reads it from there and no stage imports a folder to its right (STONE law 2; E417). `back/out/relocatable` is the reader of an ELF64 relocatable object of x86-64, the object of the runtime: the sections loaded with the program are kept, the unwind tables and notes left, a symbol of a kind it does not read and a relocation of a kind the link does not write are refused with their fault. The kinds of relocation read: 1 (64 bits), 2 and 4 (32 bits from the place after them), 9, 41 and 42 (32 bits from the place after them to a word that holds the address), 10 and 11 (32 bits without and with sign).

## `lib/back/gen/object.ridgun` (71 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `SecKind` | 20 | What a section holds: code, data that is only read, data that is written, or n bytes of zeros that the file does not hold. |
| `part of kind` | 23 | The part of an executable (`load parts`) each kind of section lies in. |
| type `ObjSection` | 30 | A section: its kind, the power of two its start is a multiple of, its bytes (none for zeros). |
| `NameReach` | 33 | Who may refer to a name: every object of a program, or its own object alone, which refers to it by its place. |
| type `ObjSymbol` | 37 | A name the object defines: its text, its section (by place in the object), the bytes after the start of the section, how many bytes it names, and who may refer to it. |
| type `RelTarget` | 41 | What an address in a section refers to: a name some object defines, by its number among those the object asks (`obj_asked`), or a place in a section of the same object, the section and the bytes after its start (a name the object keeps to itself). |
| `AimWay` | 46 | What is written of an address, S the address with the number added to it and P the place it is written at: S; how far S is from P; how far the page of S is from the page of P; where in its page S lies. The pages are those the instructions of ARM64 count in, 4096 bytes whatever the pages of the system are. |
| `AimBy` | 50 | What S is the address of: what the reference names, or the word that holds that address, as code made to be loaded anywhere reads a name (the link makes the word, one for each target). |
| `Holds` | 54 | What the bits of a field are read as: a number with its sign, one without, or a word whole. |
| `BitRun` | 57 | Bits of a place that stand one after another: the first, and how many. |
| `Field` | 62 | Where a value is written: how many bytes are read and written again, the bits of them it goes into, its low bits first, how many low bits of it are not written, which must be 0, and what the bits hold. Some whole bytes, or bits of an instruction whose others stay as they are. |
| type `RelKind` | 65 | How an address is written. A new kind is a row of the three; no function asks which kind it is. |
| `whole field` | 68 | A field of whole bytes. |
| `address whole` | 72 | An address of eight bytes. |
| `four away` | 77 | The four bytes an instruction of x86-64 reaches code or data by: they count from the place after them, which the number added says. |
| `jump field` | 81 | The field of ARM64 of the bits from `at`, `n` of them, that counts words of four bytes, with its sign: a jump. |
| `jump away` | 85 | A jump or a call of ARM64 to code anywhere in a program. |
| `branch away` | 89 | A jump of ARM64 taken on a condition. |
| `page away` | 93 | The page of an address, by an instruction that adds pages to its own (`adrp`). |
| `place in page` | 97 | Where an address lies in its page, in an instruction that counts in units of 2 to the `rank` bytes. |
| `short of address` | 101 | Sixteen bits of an address, from bit k on, in an instruction of ARM64 that puts them in a register. |
| `held near` | 105 | An object whose references by distance reach so many bytes at the most, as the row it was made for says. |
| `kind near` | 108 | — |
| `field within` | 113 | — |
| `aim value` | 117 | The value a way writes of the address s at the place p. |
| `field fault` | 126 | Why a field cannot hold a value, or Nothing when it does. |
| `FieldFault` | 135 | Why a field cannot hold a value: it is no multiple of what the field counts in, or it needs more bits than the field has. |
| `fault wording` | 137 | — |
| `run bits` | 142 | How many bits a run holds. |
| `is held by` | 146 | Whether n bits hold a number. |
| `field written` | 154 | A value the field holds written into it at a place of some bytes; the bits beside it stay. |
| `runs put` | 160 | The word `held` with the low bits of v in its runs, the first run first. |
| type `ObjReloc` | 167 | A place in a section where an address goes, and the number added to it. |
| type `Object` | 171 | An object: its sections, the names it defines, the text of each name its addresses refer to, by its number, and the addresses the link writes into it. |

## `lib/back/out/relocatable.ridgun` (286 lines)

| Function or type | Line | What it does |
|---|---|---|
| `name at` | 23 | The name that starts at a place of a table of names and ends at the first zero byte after it, or Nothing when the table ends first. |
| `text to zero` | 26 | — |
| type `ElfShdr` | 36 | A header of a section of the file: its name, type, flags, place and size in the file, the sections it names (`link`, `info`), its alignment. |
| `elf shdr` | 40 | The header of a section at a place of the file, named from the table of the names of sections; a name past that table gives Nothing. |
| `is held in` | 49 | Whether a file holds the n bytes from a place. Both are read from the file, so either may be any word: neither is added to the other. |
| `elf shdrs` | 55 | The headers of the sections of the file, each read where the file holds it: a file that is not an ELF64 relocatable file for the processor written least significant byte first, or that ends before what its header names, is said. |
| `elf table of` | 61 | — |
| `names held` | 69 | The bytes of the table of names whose header is at a place, or Nothing when the file ends before them. |
| `elf named` | 76 | — |
| `shdr added` | 81 | — |
| `unread object` | 86 | An object that cannot be read, and the first reason: nothing of it is given. |
| `elf header holds` | 91 | The magic number, 64 bits, least significant byte first, relocatable, x86-64. |
| `parsed elf object` | 100 | The object of a relocatable file: every section the program holds when it runs, the names the file offers, and every address of a kept section. A section of a type the link does not know, a name in a section of zeros the file shares (`COMMON`), and a kind of address the link does not write are said, never left out. |
| `sections kept of` | 103 | — |
| `range fault` | 109 | A section whose bytes the file does not hold: said, so no byte is read past the end of the file. |
| `elf object of` | 115 | The object of an ELF file whose header holds: its kept sections, symbols and relocations, or the faults that stop it. |
| `kept sections` | 130 | The sections of the file the program holds when it runs, each by its place in the file with its place in the object: in the order of the file. A section with none is not kept. |
| `kept fold` | 133 | The sections an object keeps, numbered in their order, with the faults of a kind not read. |
| `flags known` | 142 | The flags of a section the link has a rule for: written, held by the program, run, and those that say something of its bytes and change none: equal items may be one (16, 32), it names another section (64), it is one of a group (512). |
| `is kept` | 145 | Whether a section is kept: loaded with the program, and not unwind tables. |
| `kind fault` | 152 | A section the program would hold that is not code, data or zeros, or that has a flag the link has no rule for, as one each thread has for itself. |
| `section kept` | 155 | The number a section of the file has among the kept ones, or none. |
| `section kind` | 158 | The kind of a kept section from its flags and type: code, data read only, data, zeros. |
| `section bytes` | 165 | The bytes of a section of the file, none for zeros. |
| type `ElfSym` | 173 | An entry of the table of symbols: its name, its binding (0 its file's own), its type (3 a section), the section it is in (0 none: defined elsewhere; 0xfff2 the shared zeros), its value, how many bytes it names. |
| `elf sym` | 177 | Entry k of a table of symbols, named from its table of names; a name past that table gives Nothing. |
| `sym kept` | 185 | — |
| `symbols and relocs` | 190 | The symbols an object defines that other objects may use and the relocations of its kept sections; a common symbol is refused. |
| `symbols named` | 196 | The object read from the table of its names: the names kept, the places the link fills, and a fault for what the link has no rule for. |
| `symbol asked` | 221 | The names the addresses refer to, each with its text, by its number in the table of symbols. |
| `name fault` | 230 | A name of a type past those of a value, a function, a section and a file (0 to 4), as one each thread has for itself or one whose address is asked as the program starts; or bound otherwise than to its file, to all, or weakly to all (0 to 2). |
| `symbol defined` | 234 | A name the file gives to something of a kept section: no section or file name. One bound outside its file is for all. |
| `reach bound` | 240 | — |
| type `RelaRead` | 246 | An address read: the reloc, that of a load that becomes the address itself, or what it holds that the link cannot write. |
| `reloc got` | 248 | A relocation read, or its fault. |
| `loads by section` | 255 | The loads that become an address, by the section they are in: the bytes written in each, with their place. |
| `load listed` | 258 | — |
| `reloc fault` | 263 | The fault of a relocation of a kind the link does not write. |
| `relas of table` | 269 | The addresses of a table, each beside the bytes of the section it is written in. |
| `elf rela` | 274 | Relocation k of a table of relocations. |
| `loads by section` | 255 | The loads that become an address, by the section they are in: the place of each in it. |
| `load listed` | 258 | That table with one address more, when it is such a load. |
| `relas of table` | 269 | The addresses of a table, each beside the bytes of the section it is written in. |
| `loads straight` | 311 | A section with its loads of an address made the address (`lea`), in bytes of its own. |
| `flags known` | 142 | The flags of a section the link has a rule for. |
| `name fault` | 230 | Whether a name is of a type or bound in a way the link has no rule for. |
| `KindRead` | 287 | A kind of address as the specification of ELF for a processor numbers them: what the link writes, and how a load through a word of the table is written as the address itself. `kr_load` is `Nothing` for a kind whose address no word stands before, so there is no load to write. |
| `LoadWritten` | 292 | Such a load: how each byte before the address reads, from the first (the bits asked, and what they are), and the number the address has added; then the bytes put in their place, from the first, and what is written of the address. Every address of an image is within the four bytes from every other, so the address itself is had with no read of memory. An operation other than a load works on the word, and reads it. |
| `only read` | 294 | — |
| `load written` | 298 | The load written as the address, when the bytes of the section before the address at `pos` are those of one. |
| `bits read` | 307 | — |
| `loads straight` | 311 | A section with its loads of an address made the address, in bytes of its own. |
| `rel kind of` | 319 | The kinds of address the link writes, by the number the specification of ELF for the processor gives each. |
| `x64 kind` | 325 | Of x86-64: 1 (64 bits), 2 and 4 (32 bits from the place after it, to data and to code), 9, 41 and 42 (the same to the word that holds the address), 10 (32 bits without sign), 11 (32 bits signed). |
| `address loaded` | 338 | On x86-64 the load is a `mov` (0x8b) whose word is named by its distance, which is written `lea` (0x8d). |
| `word away` | 342 | The four bytes that hold how far a place is. |
| `arm64 kind` | 350 | Of ARM64: 257 (64 bits), 261 (32 bits from its place), 273 and 280 (a load and a jump within a megabyte), 274 (an address within a megabyte), 279 (a jump on one bit), 282 and 283 (a jump and a call), 275 (a page), 277 to 299 (a place in a page, in the units of the access: one byte in an addition and in a load of a byte, then 2, 4, 8 and 16), 311 and 312 (the page of the word that holds the address, and its place there). A load of an address takes two instructions, and stays as it is. |
| `rela target` | 377 | What an address of symbol k refers to: one of the file's own, or a section, is a place in a section of the object, one bound outside is a name; nothing for a section of the file the object does not keep. |
| `rela of` | 384 | A relocation of the file as the link takes it, by a clause for each case: a kind the link does not write, an address in a section not kept, an address of a section not kept (each a fault with its byte), or the relocation. |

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
| `numbers spread` | 60 | Lists of bytes put into others, each at its place. |
| `numbers run` | 66 | — |
| `bytes counted` | 73 | How many bytes some hold together. |
| `bytes gathered` | 73 | Bytes one after another, as one. |
| `gathered put` | 79 | — |
| `bytes alone` | 87 | The bytes as a tensor that holds them and no other, for a file: the one they lie in when they are all of it. |
| `held alone` | 90 | — |
| `bytes listed` | 96 | The bytes as numbers, in their order. |
| `listed from` | 99 | — |
| `bytes unpacked` | 110 | The first n bytes the lines hold; the last four may hold one or two more, which are no byte. |
| `lines unpacked` | 116 | — |
| `fours unpacked` | 122 | — |
