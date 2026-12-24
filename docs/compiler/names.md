# src/main/ridgun/lib/common/names.ridgun: function reference

Source: `src/main/ridgun/lib/common/names.ridgun`. It imports `common.map`: a set of names and a map of places are `KeyMap String V` (see `map.md`).

## Sets of names, places of names
Inside the compiler a name is a number (`Sym`, ADR-0047 decision 3). What is left here serves the texts at the edges: the words of a program before they have a number, the path of a module and of its file, the words of a row of the registry, the words of a line. One home for each of these (ADR-0018 note of 1.1.51).

A set of names is the map of each of its names to `True` (`KeyMap String Bool`): a set type of its own would be a second tree with a second search.

In 1.1.68.175 went what nothing called any more: the set with its count (`RNameSet`), the names in order with their set (`RNameSeq`), the meeting and the union of two sets, and the key of a name with `__U__` in it (`key of written`, `written name from`, `encode literal underscores`), all of the tree of before 1.1.68.156, where a name was a text (FINDINGS E729).

| Function | Line | What it does | Cost and notes |
|---|---|---|---|
| `name set has` | 16 | True when the set has the name. | `key map has`: one search. |
| `name set add` | 19 | Gives the set with the name in it. | `key map put first`: a name already there costs one search and builds no node. |
| `name set of` | 23 | Puts each name of a list into a set (the second argument; give `MapEmpty` for a new set). | One addition for each name. Tail call. |
| `any name in` | 28 | True when a name of the list is in the set. False for an empty list. | One search of the set for each name. Recursive call on the right side of `or`. |
| `name places` | 34 | Gives the place of each name of a list, counted from `i`, in a map (the third argument). A name written twice keeps its first place, the one a walk of the list finds. | `key map put first` for each name. Tail call. |

## A text taken apart
Every module of the library that is not the lexer, a printer or the driver takes a text apart by these words and by no other (run-ratchets.sh; ASSUMPTIONS A213). Before 1.1.68.175 each did it by hand, in 56 lines of eleven files: the first folder of an import was cut in four places, a byte was written in hex in three (FINDINGS E732). A word that may find nothing gives `Maybe`: what stands before a suffix the text has not is not the empty text, which is what stands before a suffix that is the whole text.

Decided against: a type for a path, with its folders as a list. Every path comes from the system or from a line of a program as a text and goes back to the system as one; the one operation on its folders is `normal path`, which has them as a list while it works.

| Function | Line | What it does | Cost and notes |
|---|---|---|---|
| `last place of` | 43 | The place of the last character of code c in s, if there is one. |  |
| `place from end` | 46 | The same from place i towards the start. |  |
| `first place of` | 53 | The place of the first character of code c in s, if there is one. |  |
| `place from start` | 56 | The same from place i towards the end. |  |
| `chars replaced` | 64 | A text with each character of one code written as another text (`.` as `/` in a spec, `/` as a space in a shown submodule). |  |
| `chars replaced loop` | 67 | The loop of `chars replaced`; one `acc + character` for each character. |  |
| `text bytes` | 74 | The bytes of a text, in order. | 1.1.68.175 |
| `text ends` | 78 | Whether a text is something followed by `tail`: a file with a suffix, and not the suffix alone. | 1.1.68.175 |
| `text without tail` | 84 | What stands before the end of a text, when it ends with `tail`. | 1.1.68.175 |
| `text after head` | 90 | What stands after the start of a text, when it starts with `head`. | 1.1.68.175 |
| `split at first` | 97 | A text parted at the first byte of code c, and at the last: what stands before it and what stands after it, when it has one. | 1.1.68.175 |
| `split at last` | 100 | A text parted at its last byte of code c, when it has one. | 1.1.68.175 |
| `split at place` | 103 | A text parted at a place: what stands before the byte there and after it; none for no place. | 1.1.68.175 |
| `path folder of` | 108 | The folder a path writes; none for a file of the working folder, "" for one of the root of the disk. | 1.1.68.176 |
| `file folder` | 115 | The folder a file is in, from which what it names is looked for (the imports of a module, ADR-0030 point 6; where a link leads): the one its path writes, else the working folder. | 1.1.68.176 |
| `text parts` | 121 | The parts of a text between its bytes of code c, the empty ones too. | 1.1.68.175 |
| `parts from` | 124 | The loop of `text parts`: the parts so far, the last first, the start of the part in hand and the place read. | 1.1.68.175 |
| `first byte` | 131 | The first byte of a text that has one. | 1.1.68.175 |
| `bytes taken` | 136 | The n bytes of a text from a place on, or those there are. | 1.1.68.175 |
| `byte in hex` | 140 | A byte as its two hex digits. | 1.1.68.175 |
| `hex digit text` | 143 | The digit of a number below 16. | 1.1.68.175 |
| `TextPart` | 147 | What a form of a tree is written as: a text, or a form inside it, in the place its own text stands. | 1.1.68.176 |
| `text of tree` | 152 | The text of a tree, by what each form is written as: gathered by the walk (`gathered`), so each text is taken once. A form that made its whole text of those of the forms inside would copy each once for every form around it. | 1.1.68.176 |
| `spelt inside` | 155 | What the form of a part is written as; a text has no parts. | 1.1.68.176 |
| `spelt here` | 159 | The text of a part; a form inside gives none itself. | 1.1.68.176 |
| `spelt between` | 164 | What some forms are written as, one after the other with a text between two. | 1.1.68.176 |
| `spelt next` | 167 | The parts of one form, after the text between when it is not the first. | 1.1.68.176 |
| `join str tree` | 171 | Texts joined two by two until one is left, so each byte is copied a number of times that grows with the logarithm of the count. | — |
| `join str pairs` | 176 | Each two texts of a list joined. | — |
| `ident words` | 182 | The words of a name written with `_` between them (`str_len`), in their order. | 1.1.68.175 |
| `line end at` | 186 | The end of the line that holds a byte: the byte of its newline, else the end of the text. | Moved here from front/read/rtree/lexer in 1.1.68.62: the reader of a bundle and the old reader use one copy. |
| `line written` | 193 | The line that holds byte `pos`, from that byte on, without its newline. | 1.1.68.175 |
| `blank trimmed` | 197 | A text without the spaces, tabs and carriage returns at its ends. | Was `rglib trim` of front/read/rtree/parser up to 1.1.68.61; one copy for the reader of a bundle and the old reader. |
| `blank trimmed lead` | 202 | The blanks at the start taken away. |  |
| `blank trimmed trail` | 208 | The blanks at the end taken away. |  |
| `is blank byte` | 214 | A space, a tab or a carriage return. |  |
