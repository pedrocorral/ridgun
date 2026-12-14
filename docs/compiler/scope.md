# src/main/ridgun/lib/front/meaning/scope.ridgun: function reference

Stage 3c of 04, the scopes (1.1.68.67, 08 step 2d, TASK-0189): the tiers of ADR-0031 rule 1 for each section of each file (A56), the words that name a module (ADR-0028, A61), and `declarations of`, the one function that takes a name to its declaration (A57). The modules imports and exports name are A60.

| Function or type | Line | What it does | Notes |
|---|---|---|---|
| `Tier` | 32 | The tiers of ADR-0031 rule 1, the first first. |  |
| `Scope` | 36 | The scope of a section: the tier of each module it sees, by the number of the module; the module each word in front of a name names; the templates of the program. |  |
| `Known` | 41 | What 3c knows of the program while it makes the scopes: the imports by their place, the number of each file by its path, the module of each file, the imports of each module, the modules each module offers with `export`. |  |
| `scopes of` | 46 | The scope of every section, by its number, and what was said of the imports and the exports. |  |
| `scope put` | 54 | One scope into the map by its section. |  |
| `sections in order` | 58 | The sections, each with its number, in the order they were made. |  |
| `sections from` | 61 | The sections from n on. |  |
| `place word` | 69 | An import by the place of its item: its file and its first byte. |  |
| `imports by place` | 72 | The imports of every file as 3a found them, by the place of their item. |  |
| `files by path` | 75 | The number of each file by its path. |  |
| `file modules` | 80 | The module of each file: that of its first `module ::` line, else the module it starts in (ADR-0036 point 3). |  |
| `file module put` | 84 | The module a file has so far, and whether a `module ::` line gave it. |  |
| `Named` | 94 | The module an import names: the module of the file it was found in, else the module of that name the project declares; none for the prelude, which is in the last tier of every scope. |  |
| `import names` | 96 |  |  |
| `found module` | 103 | The module of the file an import was found in. |  |
| `declared module` | 109 | The module of a name the project declares. |  |
| `import at` | 115 | The import a section writes at a place, as stage 3a found it. |  |
| `offers of` | 122 | The modules each module offers with `export`: an export names a module as an import of its module writes it (FR-COMP-032 point 2); one that names no import of its module is said. |  |
| `section offers` | 125 | The exports of one section. |  |
| `offer one` | 128 | One export: its module joined to the offers of its module, or said. |  |
| `offer put` | 134 | One more module offered by a module. |  |
| `no offer` | 139 | The diagnostic of an export that names no import of its module. |  |
| `offered module` | 143 | The module an export names: the first import of its module with the same words. |  |
| `brought as` | 148 | The module of an import of the module with the words of the export. |  |
| `brought by module` | 155 | The imports of each module, from all its sections, the last written first. |  |
| `section brought` | 160 | The imports that hold in a section: its own, and those of the head of its file when a `module ::` line opened it (ADR-0036 point 5). |  |
| `head brought` | 165 | The imports of the head of a file, by the number of its section. |  |
| `section imports put` | 170 | The imports of one section joined to those of its module. |  |
| `brought put` | 173 | One more import of a module. |  |
| `section scope` | 182 | The scope of a section: the tiers put from the last to the first, so the first tier of a module is the one it keeps; the words of its modules and of its aliases. |  |
| `BroughtModule` | 196 | An import of a section with the module it names. |  |
| `brought module` | 198 | An import line with the module it names: the prelude, the module of 3a, or none. |  |
| `direct of` | 205 | The modules the imports of a section name. |  |
| `brought said` | 209 | The diagnostic of an import that names no module (ADR-0036 point 5). |  |
| `sym number` | 213 | The number of a symbol. |  |
| `offers by` | 216 | The modules a module offers. |  |
| `seen put` | 221 | One more module seen. |  |
| `tier put` | 224 | The tier of a module. |  |
| `builtin modules` | 228 | The module of the built-ins (row 0) and the module of the prelude. |  |
| `word put` | 234 | The word of an import: its alias, else the name of the module it names. |  |
| `module word put` | 238 | The word of a module, or an alias. |  |
| `named word` | 245 | The words of a module name it; the module of the built-ins has none. |  |
| `trie for` | 252 | The trie a walk reads: every module the scope sees, or the module a word in front of a name names. |  |
| `module of word` | 257 | The module a word in front of a name names in the scope, if any. |  |
| `declarations of` | 266 | The declarations of a name: of the kinds the reader takes, in the first tier that has one. Several there are one name shared when the language lets their kind share it (constructors of several types, fields of several records), else two declarations of one name in one tier: said at the name (ADR-0031 rule 4). |  |
| `wanted kind` | 272 | Whether a kind is one the reader takes. |  |
| `tier order` | 275 | The tiers, the first first. |  |
| `first tier` | 278 | The declarations of the first tier that has one. |  |
| `tier of` | 282 | The tier of a module in a scope. |  |
| `chosen` | 285 | One declaration; several of kinds that share a name (`Among`); else the diagnostic of ADR-0031 rule 4. |  |
| `shared kind` | 293 | Constructors and fields may share a name; functions and types may not. |  |
