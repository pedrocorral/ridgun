# link.ridgun: function reference

Stage 11, the link of the encoder (07): objects into one image at one address. The sections are laid by kind (code, data read only, data, zeros), each aligned, in the order of the objects; every name gets its address; a name defined twice, a name no object defines and a start no object defines are said; every relocation writes its address, and one that does not fit is said. A relocation that reads an address from a word (`GotPc32`) gets the word from a section of data the link makes after the objects, one word for each target. Linear in the bytes and the relocations.

## `lib/back/out/link.ridgun` (282 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `Image` | 28 | The image of a program: the address its first byte is loaded at, the bytes left at its head for the headers of the file, the bytes after them, the bytes it takes in memory (its zeros after its bytes), and the address it starts at. |
| type `ImagePart` | 40 | A part of the image: which, the address it starts at, the bytes the file holds of it, and the bytes it takes in memory (its zeros after its bytes). |
| `ImageName` | 44 | A name of the image: its text, its address, how many bytes it names, what they are, and who referred to it. Nothing of a program reads one: a tool that measures it or shows its state does. |
| type `Placed` | 47 | A section laid out: the object and the place of the section in it, its address. |
| `ObjectGiven` | 50 | An object the link is given: as stage 10 made it, or as the bytes of a file for a processor and whose they are. |
| `Whose` | 53 | Whose the bytes of an object are: the compiler's, which holds the runtime, or those of a tool, by its name, in a file it wrote. |
| `whose fault` | 56 | What is said of an object that does not read, told of whose it is. |
| `LoadedAs` | 63 | How the system loads the image: the size of the pages its parts stand on, the bytes left at its head for the headers of the file, the address of its first byte, and the name the program starts at. |
| `WordsAdded` | 66 | The objects of a program with the words that hold addresses beside them, in a section of data of one object more. |
| `SectionsPlaced` | 69 | Those with every section at its address, and the table of these by object and place. |
| `words added` | 72 | The objects with a word for each address read through one (`AimByWord`), all in one object after them. |
| `sections placed` | 79 | Each section at its address: by its kind, in the order of the objects, after the headers of the file, each part of the image from a page of its own. |
| `names placed` | 86 | Each name at its address; none when two objects define a name, when one is defined by nobody, or in a section its object does not have. |
| `kind rank` | 95 | The order of the kinds in the image. |
| `section size` | 102 | The bytes a section takes in memory, zeros included. |
| `section at` | 110 | Section k of object o as it is laid, if the object has it. |
| `sections of rank` | 114 | The sections of one kind, each as (object, place), in the order of the objects. |
| `ranked places` | 117 | — |
| `sections laid` | 121 | The address of every section in order, each aligned. Linear in the sections. |
| `part start` | 128 | — |
| type `Names` | 135 | The address of every name the objects define, and the names defined more than once. |
| `names of` | 137 | The address of every name the objects define, and how many define each. |
| `name added` | 142 | One name defined for all added to the table; one its object keeps to itself defines nothing. |
| `names given twice` | 152 | The faults of the names more than one object defines. |
| `twice said` | 155 | The fault of one name defined twice. |
| `names missing` | 161 | Every name an address refers to that no object defines, each said once. |
| `absent said` | 166 | The fault of a name no object defines. |
| `name wanted` | 169 | A name a relocation needs and the table does not have, kept once. |
| `image of` | 175 | The bytes of the image: each section at its address, the gaps between them zeros, every address written into its place; then what does not fit, said. |
| `image filled` | 181 | The image, when every address fits its place; else those that do not, said. |
| `names laid` | 194 | Every name of the objects with the place and the kind of what it names, in their order; one put in a section its object does not have is said by `names placed`. |
| `name laid` | 199 | — |
| `image part` | 206 | A part of the image, when a section is in it: from its first section to the end of its last, the part of the code from the headers of the file, which stand before it. |
| `part spanned` | 215 | — |
| `placed end` | 220 | — |
| `max end` | 223 | The larger of an end so far and the end of a section. |
| `is zeros` | 228 | Whether a section holds zeros only, which the file does not write. |
| type `Patch` | 236 | An address written: a value put into a field at an address of the image, or why it does not fit. |
| `patch fault` | 238 | The fault of an address that does not fit, or none. |
| `ObjectAims` | 244 | The addresses of an object, by its place among the objects, with the text of each name they refer to and where it is, by its number. |
| `aims of` | 247 | Each name an object asks is looked for once, however many of its addresses refer to it. |
| `asked at` | 250 | A test at this point, which jumps to label l on one of its ways. |
| `objs written` | 255 | The address every relocation of every object writes. |
| `reloc written` | 259 | An address: where it goes (P), what it refers to, itself or by the word that holds its address (S), the number added. |
| `aimed address` | 266 | The address a reference is written of. |
| `address patch` | 272 | What the kind of a reference writes at p of the address s. |
| `reached address` | 280 | — |
| `image bytes` | 289 | The bytes from `next` on: zeros up to each section, then its bytes with the addresses written. |
| `sections put` | 296 | — |
| `patches put` | 302 | — |
| `WordAim` | 314 | Code made to be loaded anywhere reads the address of a name from a word (`AimByWord`). The link makes one word for each target, in a section of data of its own after the objects, and writes the target's address into it. What a word holds the address of: a name, one for every object, or a place in a section of an object, its bytes after the start. |
| type `GotWords` | 317 | The words, in the order their targets were first met: the object their section is in, the number of each by its target, and how many. |
| `word order` | 319 | — |
| `word aim` | 326 | What a reference of an object is to; none for a number that is of no name the object asks. |
| `words of targets` | 333 | — |
| `word added` | 338 | — |
| `word numbered` | 343 | — |
| `got word place` | 349 | The address of the word of a target. |
| `got written` | 356 | Each word given the address of its target. |
| `got patch` | 359 | — |
| `is got reloc` | 364 | Whether a relocation reads an address from a word of the link. |

When you change a function, change its row.

## `lib/back/out/compose.ridgun` (44 lines)

Stage 11 (02, 07, 14 §4): the file of a program from what stage 10 gives, by one of two ways, each asked by the build of its generator: put together by addresses (`linked file`) or by numbers (`web module`). The executable of some objects for a processor, in the order given. The file of an image, one block: the image in its place and what stands around it. The objects, with what is said of every one that cannot be read.

| Function or type | Line | What it does |
|---|---|---|
| `linked file` | 21 | The executable of some objects for a processor, in the order given. |
| `file as elf` | 28 | The file of an image, one block: the image in its place and what stands around it. |
| `objects read` | 32 | The objects, with what is said of every one that cannot be read. |
| `given read` | 36 | An object as the link takes it: one made here, or the bytes of one, read; a fault says whose it is. |
| `image linked` | 42 | The objects as one program in memory, loaded as `w` says. |
| `web module` | 46 | The module of a program: that of the runtime, with the program put into it. |
