# src/main/ridgun/lib/front/meaning/scope.ridgun: function reference

Stage 3c of 04, the scopes (1.1.68.67, 08 step 2d, TASK-0189): the tiers of ADR-0031 rule 1 for each section of each file (A56), the words that name a module (ADR-0028, A61), and `declarations of`, the one function that takes a name to its declaration (A57). The modules imports and exports name are A60.

| Function or type | Line | What it does | Notes |
|---|---|---|---|
| `Tier` | 32 | The tiers of ADR-0031 rule 1, the first first. |  |
| `Scope` | 38 | The scope of a section: the tier of each module it sees, by the number of the module; the module each word in front of a name names, several when two of its imports have one word (E1027); how many modules it sees; what each of them reaches, itself and what it offers with `export` to the end. The templates of the program are one value beside the scopes (`trie for`, A63). | 1.1.68.68: no templates in it; 1.1.68.69: the count (E101).; 1.1.68.148 |
| `Known` | 43 | What 3c knows of the program while it makes the scopes: the imports by their place, the number of each file by its path, the module of each file, the imports of each module, the modules each module offers with `export`, and the outlook of each module that offers one. |  |
| `Outlook` | 53 | The modules a section or a module sees: the tier of each, the set of them, and how many. | A persistent map: a section shares the outlook of an import. |
| `Numbered` | 57 | The modules of the graph of exports numbered from 0, both ways, and how many. |   |
| `scopes of` | 62 | The scope of every section, by its number, and what was said of the imports and the exports. |  |
| `scopes offered` | 68 | The scopes, when the modules each module offers are known. | — |
| `scopes named` | 74 | The scope of each section, once what each module offers is known. | — |
| `put` | 77 | One scope into the map by its section. |  |
| `sections in order` | 81 | The sections, each with its number, in the order they were made. |  |
| `sections from` | 84 | The sections from n on. |  |
| `place word` | 92 | An import by the place of its item: its file and its first byte. |  |
| `imports by place` | 95 | The imports of every file as 3a found them, by the place of their item. |  |
| `numbers by path` | 98 | The number of each file by its path. |  |
| `file modules` | 103 | The module of each file: that of its first `module ::` line, else the module it starts in (ADR-0036 point 3). |  |
| `file module put` | 107 | The module a file has so far, and whether a `module ::` line gave it. |  |
| `Named` | 117 | The module an import names: the module of the file it was found in, else the module of that name the project declares; none for the prelude, which is in the last tier of every scope. |  |
| `import names` | 119 |  |  |
| `found module` | 126 | The module of the file an import was found in. |  |
| `declared module` | 132 | The module of a name the project declares. |  |
| `import at` | 138 | The import a section writes at a place, as stage 3a found it. |  |
| `offers of` | 145 | The modules each module offers with `export`: an export names a module as an import of its module writes it (FR-COMP-032 point 2); one that names no import of its module is said. |  |
| `section offers` | 148 | The exports of one section. |  |
| `offer one` | 151 | One export: its module joined to the offers of its module, or said. |  |
| `offer put` | 157 | One more module offered by a module. |  |
| `no offer` | 160 | The diagnostic of an export that names no import of its module. |  |
| `outlooks of` | 168 | The outlook of each module that offers one: the components of the graph of exports, those they reach first (common/graph), each made from the outlooks of the modules it offers outside it. | Each module and each offer once, and the outlooks the unions copy. |
| `number offers` | 173 | Numbers a module and the modules it offers. |   |
| `number module` | 176 | Numbers a module not numbered yet. | One lookup. |
| `node edges` | 182 | The nodes the module of a node offers. |   |
| `node put` | 185 | The node of a module offered. | One lookup. |
| `node modules` | 191 | The module of a node put in a list: every node `components` gives was numbered. | One lookup. |
| `outlook component` | 198 | The outlook of the modules of one component: the union of the outlooks of what they offer outside it, with the modules of the component; shared by all of them. |   |
| `offered outlooks` | 205 | The outlooks of the modules a module offers that have one already: those outside its component. |   |
| `outlook found` | 208 | The outlook of one module offered, when made. | One lookup. |
| `outlook of` | 215 | What a section that imports a module sees through it: its outlook, or the module alone when it offers none. | One lookup. |
| `outlook union` | 222 | Outlooks as one, two at a time (`outlook join`). | A module is put again only into an outlook at least twice the size of the one it leaves (FR-COMP-047 point 11). |
| `outlook join` | 225 | Two outlooks as one: the smaller put in the larger. | The size of the smaller. |
| `outlook into` | 231 | The modules of one outlook put in another. |   |
| `outlook put` | 235 | A module put in an outlook with a tier: it keeps the nearer of the tier it has and this one; a module new to it counts one more. | Two lookups and two inserts. |
| `tier rank` | 241 | The place of a tier in the order of ADR-0031 rule 1, the nearest 0. |   |
| `offered module` | 248 | The module an export names: the first import of its module with the same words. |  |
| `brought as` | 253 | The module of an import of the module with the words of the export. |  |
| `brought by module` | 260 | The imports of each module, from all its sections, the last written first. |  |
| `section brought` | 265 | The imports that hold in a section: its own, and those of the head of its file when a `module ::` line opened it (ADR-0036 point 5). |  |
| `head brought` | 270 | The imports of the head of a file, by the number of its section. |  |
| `section imports put` | 275 | The imports of one section joined to those of its module. |  |
| `brought put` | 278 | One more import of a module. |  |
| `section scope` | 285 | The scope of a section: the outlooks of its imports as one (`outlook union`), the largest shared, then its own module, its imports and the built-ins put in it, each module keeping its nearest tier (`outlook put`); the words of its modules and of its aliases. | The size of the outlooks other than the largest, and a logarithm for each module put.; 1.1.68.148 |
| `BroughtModule` | 302 | An import of a section with the module it names. |  |
| `brought module` | 304 | An import line with the module it names: the prelude, the module of 3a, or none. |  |
| `direct of` | 311 | The modules the imports of a section name. |  |
| `brought said` | 315 | The diagnostic of an import that names no module (ADR-0036 point 5). |  |
| `unnamed text` | 319 | What an import that names no module says: where stage 3a found the module when the project cannot see it (a package build.ridgun does not list, with the `stable add` that adds it), else that no file and no module has that name. |  |
| `offers by` | 323 | The modules a module offers. |  |
| `word put` | 329 | The word of an import: its alias, else the name of the module it names. |  |
| `import word` | 333 | — | — |
| `own words` | 338 | The words of a module as they are written before a name; the module of the built-ins has none. | — |
| `word leading` | 344 | One more module a word names: once, however many imports name it. | — |
| `own word put` | 351 | The words of the section's own module, which name it where none of its imports has them: its names need no word. | — |
| `names led by modules` | 359 | The functions and operators whose name starts with the word of a module seen where they are declared (ADR-0028 rule 2): one pass over the rows, each read in the scope of its section. | One lookup a row: n log n. |
| `row led` | 364 | One row: a function or an operator read in the scope of its section; no other kind has a name a module word could lead; an internal error for a section with no scope. |   |
| `led by seen` | 380 | Said when the first word is that of a module the scope sees and a word follows it: a name of that word alone is the module's own name (`main`), of which the rule does not speak. |   |
| `name lead` | 387 | The first word of a template, after the holes an operator starts with. |   |
| `lead dropped` | 395 | A template without its first word: the name inside the module, for the diagnostic. |   |
| `led said` | 402 | The diagnostic of ADR-0028 rule 2, at the declaration, in the words of the ADR. |   |
| `trie for` | 451 | The trie a walk reads: the templates of the program as the scope sees them, every module it sees, or the module a word in front of a name names. | 1.1.68.68: takes the templates (A63).; 1.1.68.148 |
| `section trie` | 413 | The trie of the names a section reads: the templates as its scope sees them, but the names a nearer tier hides (`farther put`), given those several modules declare (`shared by module`): only those of the modules it sees are read, so the time of all sections grows with what each sees (FINDINGS E593). | 1.1.68.148 |
| type `RankedName` | 425 | A shared name of a module the section sees, with the rank of the module's tier. | next |
| `ranked names` | 427 | The shared names of a module seen, each with its rank. | next |
| `nearest put` | 431 | The nearest rank a group has among the modules seen. | next |
| `farther put` | 437 | A symbol of a tier farther than the nearest of its group put among the hidden. | next |
| `reach put` | 297 | What the module a word names reaches: itself and what it offers with `export` to the end (ADR-0031 rule 6). | 1.1.68.148 |
| `own kind first` | 578 | Fields are names of their own kind (ADR-0031 rule 5): where a function or a constructor has the words, a field of them is not the name (ASSUMPTIONS A114). | 1.1.68.148 |
| `alias target` | 458 | The row a local alias stands for in the scope of its section: the type its words name (FR-COMP-012 point 2). Nothing when there is none. |  |
| `type templates` | 478 | The templates of the types, in the order of the rows, then those of their local aliases: the template of a type is its name, whole at 3b, and stage 3d reads the names of types by them. Every other row but the modules is entered at 3d, when its holes are known (front/meaning/sigs, `signed names`). | 1.1.68.169 |
| `type name` | 481 | — | 1.1.68.169 |
| `alias names` | 494 | The word of each local alias of the kind given, by the symbol it stands for in the scope of its section and in its own module, as a declaration of the section is: the type, or the constructor of the type's name, as `meant` gives it of the type. An alias takes the holes of the template of the symbol it stands for after its own words, so a constructor named by an alias takes its fields as the constructor does (FR-COMP-012 point 2): `slots` gives that template, the signed one once the signatures are made. | 1.1.68.169 |
| `alias name` | 498 | The row an alias adds to the names of its kind: its own words, with the holes of the name it stands for. | 1.1.68.169 |
| `Led` | 510 | What the words before a name lead to: one thing; several modules that have those words, given; or nothing. | — |
| `module of word` | 513 | The module the words in front of a name name: an alias or a module of the section, else a module of the program by those words (FR-COMP-012 point 3, A73). | 1.1.68.68: the modules of the program (E99). |
| `module in sight` | 519 | The module of those the section sees that its words name. | — |
| `module led` | 525 | — | — |
| `Misled` | 535 | Why the words before a name lead to nothing.   SeveralModules ws      they name two modules: no order of the imports chooses   NoModuleBefore ws      a path with dots, `ws` its pieces, that names no module, constructor or function   SeveralTypes w         a word before a constructor names two types of one tier   NoConstructorOf w q cs `w.q`, where w is no module seen here and no constructor of a type w reads from q; `cs`: those the types w seen here have   NoNameAfter ws hint    the words of a module with no name of it after them, and what more is known | — |
| `misled said` | 538 | That, said where the words are written. | — |
| `told apart by` | 550 | What tells apart two imports of one word (ADR-0028 rule 6). | — |
| `looked up` | 556 | The declarations a reading ends on: of the kinds asked, by the tiers of the scope; or, after a type written with a dot, the constructors of that type, of every tier: a constructor written with its type is that one, wherever a nearer tier has a name of the same words (FR-COMP-045 point 7); none is said at its place. | — |
| `declarations of` | 567 | The declarations of a name: of the kinds the reader takes, in the first tier that has one. Several there are one name shared when the language lets their kind share it (constructors of several types, fields of several records), else two declarations of one name in one tier: said at the name (ADR-0031 rule 4). |; 1.1.68.148 |
| `nearest declared` | 570 | — | — |
| `tiered or named` | 586 | The declarations of the first tier that has the name; with the word of a module in front of it, those of that module, which may be out of the tiers of the section (A73). | 1.1.68.68 |
| `dotted said` | 591 | What a name written with dots is, said after each fault of one (FR-COMP-032 point 1). |  |
| `type led` | 596 | The type a word written before a dot names, among the templates `types` of the types: in the module given, or by the tiers of the scope, as the word of any type is read. It is not said here, for the words may name no type at all. | — |
| `lookup of type` | 607 | Where a constructor written with its type is read: among the constructors `owned` of the type the word w names and no other, of every tier; its operands are written by the scope, as they are everywhere. So where the name ends and how many of its holes are open is said by that type, whatever other type has the word (FR-COMP-045 point 7). | — |
| `ctors led` | 612 | — | — |
| `none so named` | 619 | Why a word after a type reads nothing: the constructors that type has, of the modules the trie sees, in the order they are declared; or that its own word names several types, or none. | — |
| `wanted kind` | 625 | Whether a kind is one the reader takes. |  |
| `tier order` | 628 | The tiers, the first first. |  |
| `first tier` | 631 | The declarations of the first tier that has one. |  |
| `tier of` | 635 | The tier of a module in a scope. |  |
| `chosen` | 640 | One declaration; several of kinds that share a name (`Among`); else two declarations of one name in one tier (ADR-0031 rule 4), said in the words of FR-COMP-032 point 4 with the name (`placed words`, E411). |  |
| `alike said` | 648 | Modules of one word are not told apart by it: then the message goes on with what does. | — |
| `word shared` | 653 | — | — |
| `shared kind` | 657 | Constructors and fields may share a name; functions and types may not. |  |
| `Owned` | 662 | Where the head of a segment is read: a trie, and what is written before a constructor with a dot (`Result.Ok`), when something is: the constructors of the type it names, the last first, with that word and the one after it. | — |
| `Lookup` | 664 | Where the head of a segment is read: a trie, and the type written before a constructor with a dot, when one is. | — |
