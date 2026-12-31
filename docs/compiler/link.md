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
| `MadeWhen` | 62 | When an object was made: in this build, so its references are as the row of the build says, or before it, as the runtime is. |
| `made here` | 64 | — |
| `near kept` | 70 | An object with its references by distance as far as those of its build reach. |
| `LoadedAs` | 77 | How the system loads the image: the size of the pages its parts stand on, the bytes left at its head for the headers of the file, the address of its first byte, and the name the program starts at. |
| `Standing` | 81 | How the sections stand in the image: by their kinds, those of an object after those of the one before; or so that the object at a place, made before the build with references that reach a distance, is in one piece whatever the size of the others. |
| `standing of` | 85 | How the objects given stand. Within the reach, by kind. A build past it names all by whole addresses, and what was made before it is in one piece: so its own references reach whatever the size of the program, and it is written once. |
| `made when` | 90 | — |
| `WordsAdded` | 96 | The objects of a program with the words that hold addresses beside them, in a section of data of one object more. |
| `in one piece` | 99 | An object in one piece: what it only reads lies with its code, and its zeros are bytes of its data, so its code and its data are all it has. |
| `section joined` | 102 | — |
| `objects standing` | 109 | The objects as they stand. |
| `piece at` | 114 | — |
| `turn of section` | 121 | The turn of a section in the image, by its object and its kind: that of the kinds, the zeros last; or the code of the others, that of the object in one piece, its data and the words its code reads addresses from, and after them what the others write and what they only read, of which none stands inside that piece. |
| `SectionsPlaced` | 135 | Those with every section at its address, and the table of these by object and place. |
| `words added` | 138 | The objects with a word for each address read through one (`AimByWord`), all in one object after them. |
| `sections placed` | 145 | Each section at its address: by its kind, in the order of the objects, after the headers of the file, each part of the image from a page of its own. |
| `names placed` | 153 | Each name at its address; none when two objects define a name, when one is defined by nobody, or in a section its object does not have. |
| `section size` | 161 | The bytes a section takes in memory, zeros included. |
| `section at` | 167 | Section k of object o as it is laid, if the object has it. |
| `sections of turn` | 171 | The sections of one turn, each with its object and its place, in the order of the objects. |
| `places of turn` | 174 | — |
| `sections laid` | 178 | The address of every section in order, each aligned. Linear in the sections. |
| `part start` | 185 | — |
| type `Names` | 192 | The address of every name the objects define, and the names defined more than once. |
| `names of` | 194 | The address of every name the objects define, and how many define each. |
| `name added` | 199 | One name defined for all added to the table; one its object keeps to itself defines nothing. |
| `names given twice` | 209 | The faults of the names more than one object defines. |
| `twice said` | 212 | The fault of one name defined twice. |
| `names missing` | 218 | Every name an address refers to that no object defines, each said once. |
| `absent said` | 223 | The fault of a name no object defines. |
| `name wanted` | 226 | A name a relocation needs and the table does not have, kept once. |
| `image of` | 232 | The bytes of the image: each section at its address, the gaps between them zeros, every address written into its place; then what does not fit, said. |
| `image filled` | 238 | The image, when every address fits its place; else those that do not, said. |
| `names laid` | 253 | Every name of the objects with the place and the kind of what it names, in their order; one put in a section its object does not have is said by `names placed`. |
| `name laid` | 258 | — |
| `parts in order` | 264 | The parts in the order of their addresses, that of the code first, which has the headers of the file. |
| `part met` | 269 | — |
| `image part` | 276 | A part of the image, when a section is in it: from its first section to the end of its last, the part of the code from the headers of the file, which stand before it. |
| `part spanned` | 284 | — |
| `placed end` | 289 | — |
| `max end` | 292 | The larger of an end so far and the end of a section. |
| `is zeros` | 297 | Whether a section holds zeros only, which the file does not write. |
| type `Patch` | 304 | An address written: a value put into a field at an address of the image, or why it does not fit. |
| `Linked` | 307 | What is linked, or that some references do not reach what they name, which is no fault yet: the program is written again with references that do. |
| `patch fault` | 309 | The fault of an address that does not fit, or none. |
| `patch past` | 314 | — |
| `ObjectAims` | 320 | The addresses of an object, by its place among the objects, with the text of each name they refer to and where it is, by its number. |
| `aims of` | 323 | Each name an object asks is looked for once, however many of its addresses refer to it. |
| `asked at` | 326 | A test at this point, which jumps to label l on one of its ways. |
| `objs written` | 331 | The address every relocation of every object writes. |
| `reloc written` | 335 | An address: where it goes (P), what it refers to, itself or by the word that holds its address (S), the number added. |
| `is place held` | 343 | Whether a section has the bytes an address is written in. One of zeros has none in the file. |
| `aimed address` | 347 | The address a reference is written of. |
| `address patch` | 353 | What the kind of a reference writes at p of the address s. |
| `reached address` | 361 | — |
| `image bytes` | 370 | The bytes from `next` on: zeros up to each section, then its bytes with the addresses written. |
| `sections put` | 377 | — |
| `patches put` | 383 | — |
| `WordAim` | 396 | Code made to be loaded anywhere reads the address of a name from a word (`AimByWord`). The link makes one word for each target, in a section of data of its own after the objects, and writes the target's address into it. What a word holds the address of: a name, one for every object, or a place in a section of an object, its bytes after the start. |
| type `GotWords` | 399 | The words, in the order their targets were first met: the object their section is in, the number of each by its target, and how many. |
| `word order` | 401 | — |
| `word aim` | 408 | What a reference of an object is to; none for a number that is of no name the object asks. |
| `words of targets` | 415 | — |
| `word added` | 420 | — |
| `word numbered` | 425 | — |
| `got word place` | 431 | The address of the word of a target. |
| `got written` | 438 | Each word given the address of its target. |
| `got patch` | 441 | — |
| `is got reloc` | 446 | Whether a relocation reads an address from a word of the link. |

When you change a function, change its row.

## `lib/back/out/compose.ridgun` (44 lines)

Stage 11 (02, 07, 14 §4): the file of a program from what stage 10 gives, by one of two ways, each asked by the build of its generator: put together by addresses (`linked file`) or by numbers (`web module`). The executable of some objects for a processor, in the order given. The file of an image, one block: the image in its place and what stands around it. The objects, with what is said of every one that cannot be read.

| Function or type | Line | What it does |
|---|---|---|
| `as far as asked` | 23 | What is made by near references and linked, and made again by far ones where the link finds one that does not reach: the last two stages run a second time. A far reference holds any address, so what does not reach then is of an object made before, and is said. |
| `farther` | 26 | — |
| `reached at last` | 31 | — |
| `linked file` | 37 | The executable of some objects for a processor, in the order given. |
| `image written` | 43 | — |
| `file as elf` | 49 | The file of an image, one block: the image in its place and what stands around it. |
| `objects read` | 53 | The objects, with what is said of every one that cannot be read. |
| `given read` | 57 | An object as the link takes it: one made here, or the bytes of one, read; a fault says whose it is. |
| `image linked` | 63 | The objects as one program in memory, loaded as `w` says. |
| `web module` | 67 | The module of a program: that of the runtime, with the program put into it. |
