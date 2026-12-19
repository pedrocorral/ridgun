# object.ridgun: function reference

Stage 11, the objects the link takes (07): a section (kind, alignment, bytes), a symbol (name, section, offset), a relocation (section, offset, kind, target, number to add), and the reader of an ELF64 relocatable object of x86-64, the object of the runtime: the sections loaded with the program are kept, the unwind tables and notes left, a symbol of a kind it does not read and a relocation of a kind the link does not write are refused with their fault. The kinds of relocation read: 1 (64 bits), 2 and 4 (32 bits from the place after them), 9, 41 and 42 (32 bits from the place after them to a word that holds the address), 10 and 11 (32 bits without and with sign).

## `lib/back/out/object.ridgun` (270 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `SecKind` | 17 | What a section holds: code, data that is only read, data that is written, or n bytes of zeros that the file does not hold. |
| type `ObjSection` | 20 | A section: its kind, the power of two its start is a multiple of, its bytes (none for zeros). |
| type `ObjSymbol` | 24 | A name the object defines: its text, its section (by place in the object) and the bytes after the start of the section. |
| type `RelTarget` | 28 | What an address in a section refers to: a name some object defines, or a place in a section of the same object (a name the object keeps to itself). |
| type `RelKind` | 33 | How the address is written: 32 bits, from the place after it (`Pc32`); 64 bits; 32 bits that read as a number without sign; 32 bits that read as a signed number; 32 bits from the place after it to a word that holds the address (`GotPc32`: the link makes the word, one for each target). |
| type `ObjReloc` | 36 | A place in a section where an address goes, and the number added to it. |
| type `Object` | 39 | An object: its sections, the names it defines, the addresses the link writes into it. |
| type `ObjectRead` | 42 | An object read, or what its file holds that the link cannot take, each said. |
| `little at` | 48 | The number of the n bytes at a place, least significant first; eight bytes wrap as a word does. Every read is inside a range the reader checked against the length of the file first. |
| `little bytes` | 52 | The bytes of a number, least significant first. |
| `aligned up` | 56 | A number up to the next multiple of a power of two. |
| `name at` | 65 | The name that starts at a place of a table of names and ends at the first zero byte after it, or Nothing when the table ends first. |
| `text to zero` | 68 | — |
| `list concat` | 60 | The bytes of chunks, one after another. |
| type `ElfShdr` | 77 | A header of a section of the file: its name, type, flags, place and size in the file, the sections it names (`link`, `info`), its alignment. |
| type `Kept` | 80 | What a section of the file becomes: kept as the section at a place of the object, or not kept. |
| `elf shdr` | 84 | The header of a section at a place of the file, named from the table of the names of sections; a name past that table gives Nothing. |
| `elf shdrs` | 95 | The headers of the sections of the file, each read where the file holds it: a file that is not an ELF64 relocatable file for x86-64 written least significant byte first, or that ends before what its header names, is said. |
| `elf table of` | 101 | — |
| `names held` | 109 | The bytes of the table of names whose header is at a place, or Nothing when the file ends before them. |
| `elf named` | 116 | — |
| `shdr added` | 121 | — |
| `elf header holds` | 129 | The magic number, 64 bits, least significant byte first, relocatable, x86-64. |
| `progbits type` | 133 | The types and flags of sections the reader knows (the ELF specification). |
| `symtab type` | 136 | The type of the table of symbols, 2. |
| `rela type` | 139 | The type of a table of relocations with addends, 4. |
| `nobits type` | 142 | The type of a section of zeros, 8. |
| `unwind type` | 147 | The type of the tables of unwinding of x86-64 (`.eh_frame`): no code reads them, as no code of the runtime or of the program unwinds its stack. |
| `alloc flag` | 150 | The flag of a section loaded with the program, 2. |
| `write flag` | 153 | The flag of a section the program writes, 1. |
| `exec flag` | 156 | The flag of a section of code, 4. |
| `parsed elf object` | 163 | The object of a relocatable file: every section the program holds when it runs, the names the file offers, and every address of a kept section. A section of a type the link does not know, a name in a section of zeros the file shares (`COMMON`), and a kind of address the link does not write are said, never left out. |
| `elf object of` | 176 | The object of an ELF file whose header holds: its kept sections, symbols and relocations, or the faults that stop it. |
| `kept sections` | 188 | The sections the program holds when it runs, numbered in the order of the file. |
| `kept fold` | 191 | The sections an object keeps, numbered in their order, with the faults of a kind not read. |
| `is kept` | 197 | Whether a section is kept: loaded with the program, and not unwind tables. |
| `kind fault` | 201 | A section the program would hold that is not code, data or zeros. |
| `section kept` | 204 | The number a section of the file has among the kept ones, or none. |
| `section kind` | 209 | The kind of a kept section from its flags and type: code, data read only, data, zeros. |
| `section bytes` | 216 | The bytes of a section of the file, none for zeros. |
| `align at least` | 221 | The alignment of a section, at least 1. |
| type `ElfSym` | 228 | An entry of the table of symbols: its name, its binding (0 its file's own), its type (3 a section), the section it is in (0 none: defined elsewhere; 0xfff2 the shared zeros), its value. |
| `elf sym` | 232 | Entry k of a table of symbols, named from its table of names; a name past that table gives Nothing. |
| `sym kept` | 240 | — |
| `symbols named` | 250 | — |
| `symbols and relocs` | 245 | The symbols an object defines that other objects may use and the relocations of its kept sections; a common symbol is refused. |
| `kept at` | 266 | Where a section of the file lies in the object: at its place there, or not kept (`Kept`: a section the table does not name is not kept). |
| `kept somewhere` | 269 | Whether a section of the file is kept. |
| `symbol defined` | 276 | A name the file offers: bound outside its file (global or weak) and in a kept section. |
| type `RelaRead` | 283 | An address read: the reloc, or what it holds that the link cannot write. |
| `reloc got` | 285 | A relocation read, or its fault. |
| `reloc fault` | 290 | The fault of a relocation of a kind the link does not write. |
| `elf rela` | 295 | Relocation k of a table of relocations. |
| `rel kind of` | 307 | The kinds of address of x86-64 the link writes: 1 (64 bits), 2 and 4 (32 bits from the place after it, to data and to code), 9, 41 and 42 (32 bits from the place after it to the word that holds the address, as code made to be loaded anywhere reads a name), 10 (32 bits without sign), 11 (32 bits signed). |
| type `TargetAt` | 320 | What an address refers to: a name of the file's own, or a section, is a place in a section of the object (its value added); a name bound outside is a name. |
| `TargetAt` | 320 | What an address refers to: a name of the file's own, or a section, is a place in a section of the object (its value added); a name bound outside is a name. |
| `rela target` | 323 | What an address refers to, or nothing for a section of the file the object does not keep. |
| `rela of` | 330 | A relocation of the file as the link takes it, by a clause for each case: a kind the link does not write, an address in a section not kept, an address of a section not kept (each a fault with its byte), or the relocation. |

When you change a function, change its row.

**Why every read is inside a range.** The reader of the object of the runtime reads a number only inside a range it checked against the length of the file first (the header, the table of sections, each section, `range fault`), so `little at` reads the bytes there and needs no number for a byte past the end; a name is read inside its table of names, up to its zero byte, and a name past its table, or with no zero in it, refuses the object with what could not be read (law 5). Not chosen: a byte past the end read as 0 and a name read to the first zero anywhere after its place (a file cut short read as numbers and names nobody wrote).
