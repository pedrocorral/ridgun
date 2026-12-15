# src/main/ridgun/lib/front/meaning/declare.ridgun: function reference

Stage 3b of 04, the symbols (08 step 2c, TASK-0188, 1.1.68.65): one walk over the items of every file, in the order of the graph of files (`files`), from the rows of the built-ins (ADR-0033). Its output is `Rows`: each declaration a `Decl` by its number, without its `Sig`, which 3d makes from what is written (`Written`). The decisions it rests on are ASSUMPTIONS A48 to A53; what it does not do yet is named in TASK-0188 and in the tasks of 3c and 3d.

| Function or type | Line | What it does | Notes |
|---|---|---|---|
| `Written` | 26 | What is written of a declaration, for stage 3d and stage 4 to read: the signature items of a function with their clauses, the last written first; the parameters of a type; the types written in a constructor or a field (whether `Out A` is one type or two is told at 3d, A16); the spelling of a row of the registry, by which 3d reads its signature; nothing for a module. |  |
| `Owner` | 30 | The owner of a constructor or a field: a type of the table; the type `expand type` names, found by 3d in the scope of its file (it may be of another module, FR-COMP-005 point 2); none. |  |
| `Decl` | 34 | A row of stage 3b: the symbol without its `Sig`, which 3d makes from what is written. |  |
| `Last` | 51 | The signature the clauses after it join: none at the start of a file; one; or one that could not be read, whose clauses are skipped (its fault is said once, by the parser). |  |
| `Brought` | 37 | An import line of a section: its place, the words of its path, its alias. | 1.1.68.67 |
| `Offered` | 40 | An export line of a section: its place and the words of the path it names. | 1.1.68.67 |
| `Section` | 47 | A section of a file (ADR-0036 point 3): its file, its module, whether a `module ::` line opened it, its imports and exports, and its head, the first section of its file, whose imports hold in the whole file (ADR-0036 point 5); section 0 is that of the built-ins. A row knows its section (`decl_section`, A56). | 1.1.68.67 |
| `open section` | 88 | A new section of a file, in the module in hand: at the start of each file, its head, and at each `module ::` line. | 1.1.68.67 |
| `section with` | 95 | The rows with the section in hand changed: an import or an export joined to it. | 1.1.68.67 |
| `Rows` | 57 | The table being made: the rows by number, the number of the next; each declaration by its key (its kind, its module and its template, `declared key`); the module in hand and the signature in hand; the diagnostics; the spellings of the marks, by which an operator is a template; the sections by number, the section in hand and the head of the file in hand. |  |
| `declare files` | 62 | The rows of the built-ins, then the declarations of every file, in the order of the graph. |  |
| `declare file` | 65 | The items of one file into the rows, from the module the file starts in (`start file`). |  |
| `declare item` | 69 | An item into the rows: its symbols, or the clause it is, joined to the signature before it. |  |
| `empty rows` | 81 | The table with no row, the module of the built-ins in hand, and the spellings of the marks by number. |  |
| `marks by number` | 100 | The spellings of the marks by their number in the table of marks (`mark spellings`). |  |
| `add decl` | 105 | The rows with one more row; the number it got is `rows_next` before. |  |
| `decl at` | 108 | The row of a symbol, nothing for a number with none. |  |
| `replace decl` | 111 | The table with the row of a symbol replaced (a signature joined, a clause joined). |  |
| `rows said` | 114 | The table with one more diagnostic. |  |
| `declared key` | 119 | The key of a declaration that a second one of its kind, module and template would meet: `f` for a function, `t` for a type, `m` for a module (by its name, the module has none yet). |  |
| `decl keyed` | 122 | The symbol of a key, nothing when no declaration has it. |  |
| `keep key` | 127 | The table with a key for the row `add decl` gives next. |  |
| `start file` | 135 | A file starts in the module it is without a module line: the prelude for file 0, the root for the entry, file 1 (the order of `files`), else its stem (A45); its `module ::` lines move the walk to theirs. |  |
| `file module of` | 138 | The module a file is without a module line, by its number in the graph: 0 the prelude (`prelude module`), 1 the root, else its stem (A45). |  |
| `enter module` | 143 | A `module ::` line: the walk goes on in its module; a line that names no module by words is said. |  |
| `start module` | 148 | The module a file starts in, at the start of the file. |  |
| `module at` | 153 | The module of a line: its row when the walk met it before, else a new row. |  |
| `module key` | 160 | The key of a module, by its name (the root has the empty name). |  |
| `module words` | 167 | The words of a module: those written on its line, else its name (the stem of its file, A45); the root is `main`. |  |
| `slots of words` | 173 | Each word a `Word` slot. |  |
| `declare signature` | 181 | A signature: a new row, or the row of its template in this module, which it joins (FR-COMP-005 point 3; whether the clauses may be joined is told where their patterns are read, stage 4). |  |
| `signature row` | 187 | A new row for a signature, or the row of its template in the module, which it joins. |  |
| `join signature` | 192 | A second signature of one template in one module: its item joins the row, and its processors the variants. |  |
| `join clause` | 198 | A clause at the level of the file joins the signature before it. |  |
| `written with` | 206 | What is written of a function with one more item, put first (the last written first). |  |
| `slots template` | 213 | The template of a signature: its words, a number of the name as a word, a mark by its spelling, a hole for each type, of kind `Rest` for a type written `T...`; nothing when a mark is not in the table. | 1.1.68.79: `Rest` (the key and the template of 3d agree) |
| `kind attrs` | 224 | The facts of a signature by its kind: `idem`; `arch` with the processors its clauses name. |  |
| `arch variants` | 230 | The clauses written for one processor: `twice a on x64 = …` is the variant `x64`. |  |
| `processor of` | 237 | The processor a variant of `arch` names, read by `variant split`. | 1.1.68.81: `by n` too, one rule with stage 4 |
| `row parts` | 242 | The items of a clause's row, side by side. | 1.1.68.81 |
| `template items` | 248 | The items of a clause's row that the template of its symbol reads: all of them, but the head of the variant at the end of a clause of `arch`. | 1.1.68.81 |
| `without variant` | 253 | The items of a row without the head of a variant at its end. | 1.1.68.81 |
| `variant split` | 259 | The items of a row without the head of a variant at its end (`on x64`, `on x64 by 2`), and the processor it names (ASSUMPTIONS A96). | 1.1.68.81 |
| `variant at end` | 262 | The head of a variant read from the end of the row: the number of groups, then the processor. | 1.1.68.81 |
| `processor named` | 269 | The processor and the word before it, at the end of a row read from its end. | 1.1.68.81 |
| `declare type` | 279 | A type: `expand type` declares its parts for the type it names; a name of one capital letter is said (`type letter`) and makes no row; else `new type`. |  |
| `type letter` | 289 | True for a word of one capital letter: a variable of types (FR-COMP-008 point 1), never the name of a type or a constructor; read by 3b, 3d and the patterns of stage 4. | One rule, one place. |
| `letter named` | 292 | The diagnostic of a type or constructor named with one capital letter. |   |
| `new type` | 295 | A type that is not `expand`: a diagnostic when its module has one of its name (ADR-0031 rule 6), else its row and those of its parts. |  |
| `record ctor` | 311 | The constructor of a record: one row of kind constructor with the word of its type, writing the rows of its fields (`WrittenRecord`), which the declaration made just before it; none for a type of variants. |  |
| `syms from` | 316 | The rows from k to n - 1: the fields a type declaration made. |   |
| `second type` | 322 | ADR-0031 rule 6: a second declaration of one type in one module, said at it, naming the first. |  |
| `is expand` | 327 | Whether the words before `type` hold `expand`. |  |
| `is opaque` | 332 | Whether the words before `type` hold `opaque`. |  |
| `PartKind` | 338 | One declaration writes variants or fields; its first part says which. |  |
| `part kind of` | 340 | Variants or fields, as the first part says. |  |
| `declare parts` | 346 | The parts of a type: a constructor or a field each, with the owner; a part of the other kind than the first is said, and makes no row. |  |
| `declare part` | 349 | One part: a variant is a constructor, refused when its name is one capital letter (`type letter`); a field a field; a part of the other kind than the first is said. |  |
| `mixed parts` | 357 | The diagnostic of a part of the other kind than the first. |  |
| `part row` | 361 | A variant that could not be read has no name: the parser said it. |  |
| `writes mut` | 365 | Whether the words before a field hold `mut`. |  |
| `builtin rows` | 376 | Row 0 is the module of the built-ins (no words: no file names it); then the primitive types, the declared and the undeclared built-in types with their constructors, the type of lists (`list type word`, 1.1.68.68, A67), the constructors of `Bool`, and the built-in functions, each a row of the registry (common/builtins). | 1.1.68.79: the functions whose last parameter takes the rest, after the operators |
| `registry rests` | 422 | The functions of the registry whose last parameter takes the rest, numbered after the operators: their words, a hole for each operand before it, a hole of kind `Rest`. | 1.1.68.79 |
| `nowhere` | 388 | The place of a row of the registry: no file holds it. |  |
| `builtin type row` | 391 | A built-in type: a row of the module of the built-ins, with its key. |  |
| `builtin typedef` | 394 | A declared built-in type (`builtin typedefs`): its row, then one for each constructor, owned by it. |  |
| `builtin variant` | 399 | A constructor of a declared built-in type; a member of a union makes no row. |  |
| `builtin prim ctor` | 404 | `True` and `False`: constructors of the primitive type `Bool`. |  |
| `registry fns` | 412 | A built-in function: its words, then a hole for each operand (`BuiltinFn`); or its template, a hole for each True (`BuiltinOp`). The functions of the registry, each with its row number. |  |
| `registry operators` | 429 | The operators of the table (common/builtins, `operators`), each a row of the registry by its template, numbered after the functions; the pipe has none. | 1.1.68.71 |
| `operator slots` | 437 | The template of an operator: its word between two holes, or before its one hole when it stands before its operand (`not _`); none for the pipe, a form of the language. | 1.1.68.71 |
| `is operator template` | 447 | Whether a template is an operator's: one word, the spelling of an operator, placed as that operator's template places it (the built-in `_ + _`, an overload `op :: Vec + Vec`); `mask xor _ _` is a name. | 1.1.68.71 |
| `operator placed` | 452 | Whether a template is the one of an operator found by its word. | 1.1.68.71 |
| `slot words` | 456 | The words of a template, in order. | 1.1.68.71 |
| `builtin fn decl` | 416 | A function of the registry: its template from its spelling (`BuiltinFn`: the words, then a hole for each operand; `BuiltinOp`: a hole for each True). |  |
| `operand holes` | 462 | n holes. |  |
| `op template` | 466 | The template of a `BuiltinOp`: a hole for True, the next word of the spelling for False. |  |
| `registry fn row` | 474 | A built-in function is row k of the registry. A template the registry gives twice is a fault of the registry. |  |
| `builtin body` | 482 | Called in the runtime or written inline, as the owner of its call says; a row with no call is lowered by its name (E96). |  |
