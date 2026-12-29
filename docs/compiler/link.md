# link.ridgun: function reference

Stage 11, the link of the encoder (07): objects into one image at one address. The sections are laid by kind (code, data read only, data, zeros), each aligned, in the order of the objects; every name gets its address; a name defined twice, a name no object defines and a start no object defines are said; every relocation writes its address, and one that does not fit is said. A relocation that reads an address from a word (`GotPc32`) gets the word from a section of data the link makes after the objects, one word for each target. Linear in the bytes and the relocations.

## `lib/back/out/link.ridgun` (282 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `Image` | 28 | The image of a program: the address its first byte is loaded at, the bytes left at its head for the headers of the file, the bytes after them, the bytes it takes in memory (its zeros after its bytes), and the address it starts at. |
| type `ImagePart` | 32 | A part of the image: which, the address it starts at, the bytes the file holds of it, and the bytes it takes in memory (its zeros after its bytes). |
| `ImageName` | 36 | A name of the image: its text, its address, how many bytes it names, what they are, and who referred to it. Nothing of a program reads one: a tool that measures it or shows its state does. |
| type `Placed` | 39 | A section laid out: the object and the place of the section in it, its address. |
| `ObjectGiven` | 42 | An object the link is given: as stage 10 made it, or as the bytes of a file for a processor and whose they are. |
| `Whose` | 45 | Whose the bytes of an object are: the compiler's, which holds the runtime, or those of a tool, by its name, in a file it wrote. |
| `whose fault` | 48 | What is said of an object that does not read, told of whose it is. |
| `LoadedAs` | 55 | How the system loads the image: the size of the pages its parts stand on, the bytes left at its head for the headers of the file, the address of its first byte, and the name the program starts at. |
| `WordsAdded` | 58 | The objects of a program with the words that hold addresses beside them, in a section of data of one object more. |
| `SectionsPlaced` | 61 | Those with every section at its address, and the table of these by object and place. |
| `words added` | 64 | The objects with a word for each address read through one (`AimByWord`), all in one object after them. |
| `sections placed` | 70 | Each section at its address: by its kind, in the order of the objects, after the headers of the file, each part of the image from a page of its own. |
| `names placed` | 77 | Each name at its address; none when two objects define a name, when one is defined by nobody, or in a section its object does not have. |
| `kind rank` | 86 | The order of the kinds in the image. |
| `section size` | 93 | The bytes a section takes in memory, zeros included. |
| `section at` | 101 | Section k of object o as it is laid, if the object has it. |
| `sections of rank` | 105 | The sections of one kind, each as (object, place), in the order of the objects. |
| `ranked places` | 108 | — |
| `sections laid` | 112 | The address of every section in order, each aligned. Linear in the sections. |
| `part start` | 119 | — |
| type `Names` | 126 | The address of every name the objects define, and the names defined more than once. |
| `names of` | 128 | The address of every name the objects define, and how many define each. |
| `name added` | 131 | One name defined for all added to the table; one its object keeps to itself defines nothing. |
| `names given twice` | 139 | The faults of the names more than one object defines. |
| `twice said` | 142 | The fault of one name defined twice. |
| `names missing` | 148 | Every name an address refers to that no object defines, each said once. |
| `absent said` | 153 | The fault of a name no object defines. |
| `name wanted` | 156 | A name a relocation needs and the table does not have, kept once. |
| `image of` | 162 | The bytes of the image: each section at its address, the gaps between them zeros, every address written into its place; then what does not fit, said. |
| `image filled` | 168 | The image, when every address fits its place; else those that do not, said. |
| `names laid` | 181 | Every name of the objects with the place and the kind of what it names, in their order; one put in a section its object does not have is said by `names placed`. |
| `name laid` | 184 | — |
| `image part` | 191 | A part of the image, when a section is in it: from its first section to the end of its last, the part of the code from the headers of the file, which stand before it. |
| `part spanned` | 200 | — |
| `placed end` | 205 | — |
| `max end` | 208 | The larger of an end so far and the end of a section. |
| `is zeros` | 213 | Whether a section holds zeros only, which the file does not write. |
| type `Patch` | 221 | An address written: a value put into a field at an address of the image, or why it does not fit. |
| `patch fault` | 223 | The fault of an address that does not fit, or none. |
| `ObjectAims` | 229 | The addresses of an object, by its place among the objects, with the text of each name they refer to and where it is, by its number. |
| `aims of` | 232 | Each name an object asks is looked for once, however many of its addresses refer to it. |
| `asked at` | 235 | A test at this point, which jumps to label l on one of its ways. |
| `objs written` | 240 | The address every relocation of every object writes. |
| `reloc written` | 244 | An address: where it goes (P), what it refers to, itself or by the word that holds its address (S), the number added. |
| `aimed address` | 251 | The address a reference is written of. |
| `address patch` | 257 | What the kind of a reference writes at p of the address s. |
| `reached address` | 265 | — |
| `image bytes` | 274 | The bytes from `next` on: zeros up to each section, then its bytes with the addresses written. |
| `sections put` | 281 | — |
| `patches put` | 287 | — |
| `WordAim` | 299 | Code made to be loaded anywhere reads the address of a name from a word (`AimByWord`). The link makes one word for each target, in a section of data of its own after the objects, and writes the target's address into it. What a word holds the address of: a name, one for every object, or a place in a section of an object, its bytes after the start. |
| type `GotWords` | 302 | The words, in the order their targets were first met: the object their section is in, the number of each by its target, and how many. |
| `word order` | 304 | — |
| `word aim` | 311 | What a reference of an object is to; none for a number that is of no name the object asks. |
| `words of targets` | 318 | — |
| `word added` | 321 | — |
| `word numbered` | 326 | — |
| `got word place` | 332 | The address of the word of a target. |
| `got written` | 339 | Each word given the address of its target. |
| `got patch` | 342 | — |
| `is got reloc` | 347 | Whether a relocation reads an address from a word of the link. |

When you change a function, change its row.

## `lib/back/out/compose.ridgun` (44 lines)

Stage 11 (02, 07, 14 §4): the file of a program from what stage 10 gives, by one of two ways, each asked by the build of its generator: put together by addresses (`linked file`) or by numbers (`web module`). The executable of some objects for a processor, in the order given. The file of an image, one block: the image in its place and what stands around it. The objects, with what is said of every one that cannot be read.

| Function or type | Line | What it does |
|---|---|---|
| `linked file` | 20 | The executable of some objects for a processor, in the order given. |
| `file as elf` | 24 | The file of an image, one block: the image in its place and what stands around it. |
| `objects read` | 28 | The objects, with what is said of every one that cannot be read. |
| `given read` | 32 | An object as the link takes it: one made here, or the bytes of one, read; a fault says whose it is. |
| `image linked` | 38 | The objects as one program in memory, loaded as `w` says. |
| `web module` | 42 | The module of a program: that of the runtime, with the program put into it. |
