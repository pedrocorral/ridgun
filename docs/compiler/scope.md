# src/main/ridgun/lib/front/meaning/scope.ridgun: function reference

Stage 3c of 04, the scopes (1.1.68.67, 08 step 2d, TASK-0189): the tiers of ADR-0031 rule 1 for each section of each file (A56), the words that name a module (ADR-0028, A61), and `declarations of`, the one function that takes a name to its declaration (A57). The modules imports and exports name are A60.

| Function or type | Line | What it does | Notes |
|---|---|---|---|
| `Tier` | 32 | The tiers of ADR-0031 rule 1, the first first. |  |
| `Scope` | 37 | The scope of a section: the tier of each module it sees, by the number of the module; the module each word in front of a name names; how many modules it sees. The templates of the program are one value beside the scopes (`trie for`, A63). | 1.1.68.68: no templates in it; 1.1.68.69: the count (E101). |
| `Known` | 42 | What 3c knows of the program while it makes the scopes: the imports by their place, the number of each file by its path, the module of each file, the imports of each module, the modules each module offers with `export`. |  |
| `scopes of` | 47 | The scope of every section, by its number, and what was said of the imports and the exports. |  |
| `scope put` | 55 | One scope into the map by its section. |  |
| `sections in order` | 59 | The sections, each with its number, in the order they were made. |  |
| `sections from` | 62 | The sections from n on. |  |
| `place word` | 70 | An import by the place of its item: its file and its first byte. |  |
| `imports by place` | 73 | The imports of every file as 3a found them, by the place of their item. |  |
| `files by path` | 76 | The number of each file by its path. |  |
| `file modules` | 81 | The module of each file: that of its first `module ::` line, else the module it starts in (ADR-0036 point 3). |  |
| `file module put` | 85 | The module a file has so far, and whether a `module ::` line gave it. |  |
| `Named` | 95 | The module an import names: the module of the file it was found in, else the module of that name the project declares; none for the prelude, which is in the last tier of every scope. |  |
| `import names` | 97 |  |  |
| `found module` | 104 | The module of the file an import was found in. |  |
| `declared module` | 110 | The module of a name the project declares. |  |
| `import at` | 116 | The import a section writes at a place, as stage 3a found it. |  |
| `offers of` | 123 | The modules each module offers with `export`: an export names a module as an import of its module writes it (FR-COMP-032 point 2); one that names no import of its module is said. |  |
| `section offers` | 126 | The exports of one section. |  |
| `offer one` | 129 | One export: its module joined to the offers of its module, or said. |  |
| `offer put` | 135 | One more module offered by a module. |  |
| `no offer` | 140 | The diagnostic of an export that names no import of its module. |  |
| `offered module` | 144 | The module an export names: the first import of its module with the same words. |  |
| `brought as` | 149 | The module of an import of the module with the words of the export. |  |
| `brought by module` | 156 | The imports of each module, from all its sections, the last written first. |  |
| `section brought` | 161 | The imports that hold in a section: its own, and those of the head of its file when a `module ::` line opened it (ADR-0036 point 5). |  |
| `head brought` | 166 | The imports of the head of a file, by the number of its section. |  |
| `section imports put` | 171 | The imports of one section joined to those of its module. |  |
| `brought put` | 174 | One more import of a module. |  |
| `section scope` | 183 | The scope of a section: the tiers put from the last to the first, so the first tier of a module is the one it keeps; the words of its modules and of its aliases. |  |
| `BroughtModule` | 197 | An import of a section with the module it names. |  |
| `brought module` | 199 | An import line with the module it names: the prelude, the module of 3a, or none. |  |
| `direct of` | 206 | The modules the imports of a section name. |  |
| `brought said` | 210 | The diagnostic of an import that names no module (ADR-0036 point 5). |  |
| `sym number` | 214 | The number of a symbol. |  |
| `offers by` | 217 | The modules a module offers. |  |
| `seen put` | 222 | One more module seen. |  |
| `tier put` | 225 | The tier of a module. |  |
| `builtin modules` | 229 | The module of the built-ins (row 0) and the module of the prelude. |  |
| `word put` | 235 | The word of an import: its alias, else the name of the module it names. |  |
| `module word put` | 239 | The word of a module, or an alias. |  |
| `named word` | 246 | The words of a module name it; the module of the built-ins has none. |  |
| `trie for` | 254 | The trie a walk reads: the templates of the program as the scope sees them, every module it sees, or the module a word in front of a name names. | 1.1.68.68: takes the templates (A63). |
| `module of word` | 259 | The module the words in front of a name name: an alias or a module of the section, else a module of the program by those words (FR-COMP-012 point 3, A73). | 1.1.68.68: the modules of the program (E99). |
| `program module` | 266 | A module of the program by its words, by the key of its row: from another module its names are written with its word in front where no import of the section brings it (FR-COMP-012 point 3). | 1.1.68.68 |
| `declarations of` | 276 | The declarations of a name: of the kinds the reader takes, in the first tier that has one. Several there are one name shared when the language lets their kind share it (constructors of several types, fields of several records), else two declarations of one name in one tier: said at the name (ADR-0031 rule 4). |  |
| `tiered or named` | 285 | The declarations of the first tier that has the name; with the word of a module in front of it, those of that module, which may be out of the tiers of the section (A73). | 1.1.68.68 |
| `constructors of type` | 292 | The constructors a reading ends on whose type is named as written, of every tier: a constructor written with its type is that one, wherever a nearer tier has a name of the same words (FR-COMP-045 point 7); none said. | 1.1.68.82 |
| `no constructor of type` | 297 | The diagnostic of a type written with a dot before no constructor of it; one home for the expressions and the patterns of stage 4. | 1.1.68.82 |
| `owned by type` | 301 | Whether a row is a constructor of a type of that name. | 1.1.68.82 |
| `type of owner` | 306 | Whether an owner is a type of that name. | 1.1.68.82 |
| `wanted kind` | 312 | Whether a kind is one the reader takes. |  |
| `tier order` | 315 | The tiers, the first first. |  |
| `first tier` | 318 | The declarations of the first tier that has one. |  |
| `tier of` | 322 | The tier of a module in a scope. |  |
| `chosen` | 325 | One declaration; several of kinds that share a name (`Among`); else the diagnostic of ADR-0031 rule 4. |  |
| `shared kind` | 333 | Constructors and fields may share a name; functions and types may not. |  |
