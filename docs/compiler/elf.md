# elf.ridgun: function reference

Stage 11, the executable of the encoder: the ELF64 header of an executable of x86-64, one header for each part of the image (code, constants, data: `load parts` of common/target) and the one that says its stack is not run, then the image (FR-COMP-049).

## `lib/back/out/elf.ridgun` (41 lines)

| Function or type | Line | What it does |
|---|---|---|
| `file head bytes` | 23 | The bytes the headers take: the header of the file, one header for each part an executable may have, and the one that says the rights of its stack. |
| `executable loading` | 28 | How Linux loads an executable on a processor, whichever generator made its code: from one address, at `_start`, where the runtime starts. |
| `FileAround` | 32 | What stands around the image in its file: the bytes of the whole, the numbers written at a place of it, and the sections after the image. |
| `file around` | 38 | Around an image: in its head the headers, each part loaded at its address with its rights; after it the sections that name what is in it and the headers of all its sections, which nothing loads. The bytes of a part stand in the file as far from its start as in memory from the first address, so a page of the file is a page of memory. |
| `around put` | 49 | What stands around an image written into the block that holds it. |
| `file header` | 56 | The header of the file: what it is, for which processor, where it starts, and where the headers of its parts and of its sections are. |
| `part header` | 64 | The header of a part that is loaded (1). |
| `stack header` | 69 | The header that says the rights of the stack (PT_GNU_STACK); without it the system may make a stack that is run. |
| `FileSection` | 76 | A section as its header says it: its type, what it says of itself, its address, where it is in the file, its bytes, the section it goes with, a number of its own, the multiple its start is of, the bytes of each of its rows. |
| `FileHolds` | 80 | What a section of the file holds: nothing, as the format asks of the first; the code that is run, the data only read, the data written, the zeros after them; the names, their texts, the titles of the sections. |
| `file sections` | 83 | The sections of the file, in the order of their headers. |
| `section number` | 87 | The number of a section: how many stand before it. |
| `kinds before` | 90 | — |
| `section titles` | 96 | — |
| `section title` | 99 | — |
| `section row` | 111 | The bytes of the header of a section. |
| `section header` | 115 | The header of a section whose title is at a place of the titles. |
| `loaded sections` | 122 | The sections of the parts of an image, the first the one of none: the code after the headers of the file, what is only read, the data the file holds, the zeros after them. One the image has none of takes no bytes. |
| `part held` | 132 | A part a function value took, read into its slot and given a holder when its type holds a count, by `kind count words` (slot n its scratch). |
| `part section` | 138 | The bytes the file holds of a part, as a section. |
| `section of kind` | 142 | The section a name of a kind stands in. |
| `naming sections` | 151 | The sections that name what an image holds, with their bytes: the table of names, those only their own object refers to first, as the format asks; the texts of the names; the titles of the sections. |
| `name row` | 161 | The bytes of a row of the table of names. |
| `name rows` | 165 | The table of names, the first row of none: each with the place of its text among the texts, that of the first the text of none. |
| `rows put` | 171 | — |
| `name mark` | 178 | What a row says of a name: a function (2) or data (1), and in the high half whether every object may refer to it (1). |
| `kind mark` | 181 | — |
| `reach mark` | 188 | — |
| `TextsHeld` | 194 | Texts one after another, each ended by a zero byte, and the place each starts at. |
| `texts held` | 196 | The texts written, put in a table. |
| `text places` | 203 | — |
| `texts put` | 207 | — |
| `sections from` | 214 | Sections the image does not hold, each after the one before it, from a place of the file. |
| `section end` | 220 | — |
| `sections written` | 223 | — |

When you change a function, change its row.
