# src/main/ridgun/lib/front/meaning/scope.ridgun: function reference

Stage 3c of 04, the scopes (1.1.68.67, 08 step 2d, TASK-0189): the tiers of ADR-0031 rule 1 for each section of each file (A56), the words that name a module (ADR-0028, A61), and `declarations of`, the one function that takes a name to its declaration (A57). The modules imports and exports name are A60.

| Function or type | Line | What it does | Notes |
|---|---|---|---|
| `Tier` | 32 | The tiers of ADR-0031 rule 1, the first first. |  |
| `Scope` | 38 | The scope of a section: the tier of each module it sees, by the number of the module; the module each word in front of a name names; how many modules it sees. The templates of the program are one value beside the scopes (`trie for`, A63). | 1.1.68.68: no templates in it; 1.1.68.69: the count (E101).; 1.1.68.148 |
| `Known` | 43 | What 3c knows of the program while it makes the scopes: the imports by their place, the number of each file by its path, the module of each file, the imports of each module, the modules each module offers with `export`, and the outlook of each module that offers one. |  |
| `Outlook` | 47 | The modules a section or a module sees: the tier of each, the set of them, and how many. | A persistent map: a section shares the outlook of an import. |
| `Numbered` | 51 | The modules of the graph of exports numbered from 0, both ways, and how many. |   |
| `scopes of` | 56 | The scope of every section, by its number, and what was said of the imports and the exports. |  |
| `put` | 66 | One scope into the map by its section. |  |
| `sections in order` | 70 | The sections, each with its number, in the order they were made. |  |
| `sections from` | 73 | The sections from n on. |  |
| `place word` | 81 | An import by the place of its item: its file and its first byte. |  |
| `imports by place` | 84 | The imports of every file as 3a found them, by the place of their item. |  |
| `numbers by path` | 87 | The number of each file by its path. |  |
| `file modules` | 92 | The module of each file: that of its first `module ::` line, else the module it starts in (ADR-0036 point 3). |  |
| `file module put` | 96 | The module a file has so far, and whether a `module ::` line gave it. |  |
| `Named` | 106 | The module an import names: the module of the file it was found in, else the module of that name the project declares; none for the prelude, which is in the last tier of every scope. |  |
| `import names` | 108 |  |  |
| `found module` | 115 | The module of the file an import was found in. |  |
| `declared module` | 121 | The module of a name the project declares. |  |
| `import at` | 127 | The import a section writes at a place, as stage 3a found it. |  |
| `offers of` | 134 | The modules each module offers with `export`: an export names a module as an import of its module writes it (FR-COMP-032 point 2); one that names no import of its module is said. |  |
| `section offers` | 137 | The exports of one section. |  |
| `offer one` | 140 | One export: its module joined to the offers of its module, or said. |  |
| `offer put` | 146 | One more module offered by a module. |  |
| `no offer` | 149 | The diagnostic of an export that names no import of its module. |  |
| `outlooks of` | 157 | The outlook of each module that offers one: the components of the graph of exports, those they reach first (common/graph), each made from the outlooks of the modules it offers outside it. | Each module and each offer once, and the outlooks the unions copy. |
| `number offers` | 162 | Numbers a module and the modules it offers. |   |
| `number module` | 165 | Numbers a module not numbered yet. | One lookup. |
| `node edges` | 171 | The nodes the module of a node offers. |   |
| `node put` | 174 | The node of a module offered. | One lookup. |
| `node modules` | 180 | The module of a node put in a list: every node `components` gives was numbered. | One lookup. |
| `outlook component` | 187 | The outlook of the modules of one component: the union of the outlooks of what they offer outside it, with the modules of the component; shared by all of them. |   |
| `offered outlooks` | 194 | The outlooks of the modules a module offers that have one already: those outside its component. |   |
| `outlook found` | 197 | The outlook of one module offered, when made. | One lookup. |
| `outlook of` | 204 | What a section that imports a module sees through it: its outlook, or the module alone when it offers none. | One lookup. |
| `outlook union` | 211 | Outlooks as one, two at a time (`outlook join`). | A module is put again only into an outlook at least twice the size of the one it leaves (FR-COMP-047 point 11). |
| `outlook join` | 214 | Two outlooks as one: the smaller put in the larger. | The size of the smaller. |
| `outlook into` | 220 | The modules of one outlook put in another. |   |
| `outlook put` | 224 | A module put in an outlook with a tier: it keeps the nearer of the tier it has and this one; a module new to it counts one more. | Two lookups and two inserts. |
| `tier rank` | 230 | The place of a tier in the order of ADR-0031 rule 1, the nearest 0. |   |
| `offered module` | 237 | The module an export names: the first import of its module with the same words. |  |
| `brought as` | 242 | The module of an import of the module with the words of the export. |  |
| `brought by module` | 249 | The imports of each module, from all its sections, the last written first. |  |
| `section brought` | 254 | The imports that hold in a section: its own, and those of the head of its file when a `module ::` line opened it (ADR-0036 point 5). |  |
| `head brought` | 259 | The imports of the head of a file, by the number of its section. |  |
| `section imports put` | 264 | The imports of one section joined to those of its module. |  |
| `brought put` | 267 | One more import of a module. |  |
| `section scope` | 274 | The scope of a section: the outlooks of its imports as one (`outlook union`), the largest shared, then its own module, its imports and the built-ins put in it, each module keeping its nearest tier (`outlook put`); the words of its modules and of its aliases. | The size of the outlooks other than the largest, and a logarithm for each module put.; 1.1.68.148 |
| `BroughtModule` | 291 | An import of a section with the module it names. |  |
| `brought module` | 293 | An import line with the module it names: the prelude, the module of 3a, or none. |  |
| `direct of` | 300 | The modules the imports of a section name. |  |
| `brought said` | 304 | The diagnostic of an import that names no module (ADR-0036 point 5). |  |
| `unnamed text` | 308 | What an import that names no module says: where stage 3a found the module when the project cannot see it (a package build.ridgun does not list, with the `stable add` that adds it), else that no file and no module has that name. |  |
| `offers by` | 312 | The modules a module offers. |  |
| `builtin modules` | 319 | The modules every scope ends with: the built-ins of every program and the prelude; for a section of the runtime library also the built-ins and the modules only the library may name (E822). |  |
| `word put` | 324 | The word of an import: its alias, else the name of the module it names. |  |
| `module word put` | 328 | The word of a module, or an alias. |  |
| `named word` | 335 | The words of a module name it; the module of the built-ins has none. |  |
| `names led by modules` | 344 | The functions and operators whose name starts with the word of a module seen where they are declared (ADR-0028 rule 2): one pass over the rows, each read in the scope of its section. | One lookup a row: n log n. |
| `row led` | 349 | One row: a function or an operator read in the scope of its section; no other kind has a name a module word could lead; an internal error for a section with no scope. |   |
| `led by seen` | 365 | Said when the first word is that of a module the scope sees and a word follows it: a name of that word alone is the module's own name (`main`), of which the rule does not speak. |   |
| `name lead` | 372 | The first word of a template, after the holes an operator starts with. |   |
| `lead dropped` | 380 | A template without its first word: the name inside the module, for the diagnostic. |   |
| `led said` | 387 | The diagnostic of ADR-0028 rule 2, at the declaration, in the words of the ADR. |   |
| `trie for` | 436 | The trie a walk reads: the templates of the program as the scope sees them, every module it sees, or the module a word in front of a name names. | 1.1.68.68: takes the templates (A63).; 1.1.68.148 |
| `section trie` | 398 | The trie of the names a section reads: the templates as its scope sees them, but the names a nearer tier hides (`farther put`), given those several modules declare (`shared by module`): only those of the modules it sees are read, so the time of all sections grows with what each sees (FINDINGS E593). | 1.1.68.148 |
| type `RankedName` | 410 | A shared name of a module the section sees, with the rank of the module's tier. | next |
| `ranked names` | 412 | The shared names of a module seen, each with its rank. | next |
| `nearest put` | 416 | The nearest rank a group has among the modules seen. | next |
| `farther put` | 422 | A symbol of a tier farther than the nearest of its group put among the hidden. | next |
| `reach put` | 286 | What the module a word names reaches: itself and what it offers with `export` to the end (ADR-0031 rule 6). | 1.1.68.148 |
| `own kind first` | 533 | Fields are names of their own kind (ADR-0031 rule 5): where a function or a constructor has the words, a field of them is not the name (ASSUMPTIONS A114). | 1.1.68.148 |
| `alias target` | 443 | The row a local alias stands for in the scope of its section: the type its words name (FR-COMP-012 point 2). Nothing when there is none. |  |
| `ctors of own name` | 459 | The constructor of each type that has the name of the type, the first of its rows, by the number of the type. | 1.1.68.165 |
| `own name noted` | 463 | The table with row k, when it is such a constructor and its type has none yet. | 1.1.68.165 |
| `type templates` | 472 | The templates of the types, in the order of the rows, then those of their local aliases: the template of a type is its name, whole at 3b, and stage 3d reads the names of types by them. Every other row but the modules is entered at 3d, when its holes are known (front/meaning/sigs, `signed names`). | 1.1.68.169 |
| `type name` | 475 | — | 1.1.68.169 |
| `alias names` | 488 | The word of each local alias of the kind given, by the symbol it stands for in the scope of its section and in its own module, as a declaration of the section is: the type, or the constructor of the type's name, as `meant` gives it of the type. An alias takes the holes of the template of the symbol it stands for after its own words, so a constructor named by an alias takes its fields as the constructor does (FR-COMP-012 point 2): `slots` gives that template, the signed one once the signatures are made. | 1.1.68.169 |
| `alias name` | 491 | — | 1.1.68.169 |
| `row slots` | 502 | The template a symbol's row writes. |  |
| `module of word` | 508 | The module the words in front of a name name: an alias or a module of the section, else a module of the program by those words (FR-COMP-012 point 3, A73). | 1.1.68.68: the modules of the program (E99). |
| `program module` | 515 | A module of the program by its words, by the key of its row: from another module its names are written with its word in front where no import of the section brings it (FR-COMP-012 point 3). | 1.1.68.68 |
| `declarations of` | 525 | The declarations of a name: of the kinds the reader takes, in the first tier that has one. Several there are one name shared when the language lets their kind share it (constructors of several types, fields of several records), else two declarations of one name in one tier: said at the name (ADR-0031 rule 4). |; 1.1.68.148 |
| `tiered or named` | 541 | The declarations of the first tier that has the name; with the word of a module in front of it, those of that module, which may be out of the tiers of the section (A73). | 1.1.68.68 |
| `constructors of type` | 548 | The constructors a reading ends on whose type is named as written, of every tier: a constructor written with its type is that one, wherever a nearer tier has a name of the same words (FR-COMP-045 point 7); none said. | 1.1.68.82 |
| `no constructor of type` | 553 | A dotted name of no module and no constructor: said as written, `'w.q': no module 'w' is seen here and no constructor of a type 'w' reads from 'q'` (E415). | 1.1.68.82 |
| `dotted said` | 557 | What a name written with dots is, said after each fault of one (FR-COMP-032 point 1). |  |
| `owned by type` | 561 | Whether a row is a constructor of a type of that name. | 1.1.68.82 |
| `type of owner` | 566 | Whether an owner is a type of that name. | 1.1.68.82 |
| `wanted kind` | 572 | Whether a kind is one the reader takes. |  |
| `tier order` | 575 | The tiers, the first first. |  |
| `first tier` | 578 | The declarations of the first tier that has one. |  |
| `tier of` | 582 | The tier of a module in a scope. |  |
| `chosen` | 587 | One declaration; several of kinds that share a name (`Among`); else two declarations of one name in one tier (ADR-0031 rule 4), said in the words of FR-COMP-032 point 4 with the name (`placed words`, E411). |  |
| `placed words` | 595 | The words of the name a declaration has, as a program writes them. |  |
| `program trie` | 604 | Every module of the program seen, none hidden: where no name of the scope reads, the names of the modules a section does not see (FR-COMP-032 point 5, E411). Not `scope_reach`, which holds only the modules that offer. |  |
| `module seen` | 609 | A row of a module a file could import put in the set of `program trie`; a module of the runtime library is none. |  |
| `shared kind` | 599 | Constructors and fields may share a name; functions and types may not. |  |
