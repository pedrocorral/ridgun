# src/main/ridgun/lib/front/meaning/declare.ridgun: function reference

Stage 3b of 04, the symbols (08 step 2c, TASK-0188, 1.1.68.65): one walk over the items of every file, in the order of the graph of files (`files`), from the rows of the built-ins (ADR-0033). Its output is `Rows`: each declaration a `Decl` by its number, without its `Sig`, which 3d makes from what is written (`Written`). The decisions it rests on are ASSUMPTIONS A48 to A53; what it does not do yet is named in TASK-0188 and in the tasks of 3c and 3d.

| Function or type | Line | What it does | Notes |
|---|---|---|---|
| `Written` | 25 | What is written of a declaration, for stage 3d and stage 4 to read: the signature items of a function with their clauses, the last written first; the parameters of a type; the types written in a constructor or a field (whether `Out A` is one type or two is told at 3d, A16); the spelling of a row of the registry, by which 3d reads its signature; nothing for a module. |  |
| `Owner` | 29 | The owner of a constructor or a field: a type of the table; the type `expand type` names, found by 3d in the scope of its file (it may be of another module, FR-COMP-005 point 2); none. |  |
| `Decl` | 32 | A row of stage 3b: the symbol without its `Sig`, which 3d makes from what is written. |  |
| `Last` | 36 | The signature the clauses after it join: none at the start of a file; one; or one that could not be read, whose clauses are skipped (its fault is said once, by the parser). |  |
| `Rows` | 41 | The table being made: the rows by number, the number of the next; each declaration by its key (its kind, its module and its template, `declared key`); the module in hand and the signature in hand; the diagnostics; the spellings of the marks, by which an operator is a template. |  |
| `declare files` | 46 | The rows of the built-ins, then the declarations of every file, in the order of the graph. |  |
| `declare file` | 49 | The items of one file into the rows, from the module the file starts in (`start file`). |  |
| `declare item` | 53 | An item into the rows: its symbols, or the clause it is, joined to the signature before it. |  |
| `empty rows` | 65 | The table with no row, the module of the built-ins in hand, and the spellings of the marks by number. |  |
| `marks by number` | 68 | The spellings of the marks by their number in the table of marks (`mark spellings`). |  |
| `add decl` | 73 | The rows with one more row; the number it got is `rows_next` before. |  |
| `decl at` | 76 | The row of a symbol, nothing for a number with none. |  |
| `replace decl` | 79 | The table with the row of a symbol replaced (a signature joined, a clause joined). |  |
| `rows said` | 82 | The table with one more diagnostic. |  |
| `declared key` | 87 | The key of a declaration that a second one of its kind, module and template would meet: `f` for a function, `t` for a type, `m` for a module (by its name, the module has none yet). |  |
| `decl keyed` | 90 | The symbol of a key, nothing when no declaration has it. |  |
| `keep key` | 95 | The table with a key for the row `add decl` gives next. |  |
| `start file` | 103 | A file starts in the module it is without a module line: the prelude for file 0, the root for the entry, file 1 (the order of `files`), else its stem (A45); its `module ::` lines move the walk to theirs. |  |
| `file module of` | 106 | The module a file is without a module line, by its number in the graph: 0 the prelude (`prelude module`), 1 the root, else its stem (A45). |  |
| `enter module` | 111 | A `module ::` line: the walk goes on in its module; a line that names no module by words is said. |  |
| `start module` | 116 | The module a file starts in, at the start of the file. |  |
| `module at` | 120 | The module of a line: its row when the walk met it before, else a new row. |  |
| `module key` | 127 | The key of a module, by its name (the root has the empty name). |  |
| `module words` | 134 | The words of a module: those written on its line, else its name (the stem of its file, A45); the root is `main`. |  |
| `slots of words` | 140 | Each word a `Word` slot. |  |
| `declare signature` | 148 | A signature: a new row, or the row of its template in this module, which it joins (FR-COMP-005 point 3; whether the clauses may be joined is told where their patterns are read, stage 4). |  |
| `signature row` | 154 | A new row for a signature, or the row of its template in the module, which it joins. |  |
| `join signature` | 159 | A second signature of one template in one module: its item joins the row, and its processors the variants. |  |
| `join clause` | 165 | A clause at the level of the file joins the signature before it. |  |
| `written with` | 173 | What is written of a function with one more item, put first (the last written first). |  |
| `slots template` | 179 | The template of a signature: its words, a number of the name as a word, a mark by its spelling, a hole for each type; nothing when a mark is not in the table the parser read it from. |  |
| `kind attrs` | 189 | The facts of a signature by its kind: `idem`; `arch` with the processors its clauses name. |  |
| `arch variants` | 195 | The clauses written for one processor: `twice a on x64 = …` is the variant `x64`. |  |
| `processor of` | 202 | The processor a clause names after `on`, at the end of its row. |  |
| `processor at end` | 206 | `on` and a word at the end of a row, read from the last item. |  |
| `declare type` | 214 | A type: one row, and one for each part with the type as its owner; `expand type` adds parts to the type it names, found at 3d. |  |
| `new type` | 219 | A type that is not `expand`: a diagnostic when its module has one of its name (ADR-0031 rule 6), else its row and those of its parts. |  |
| `second type` | 230 | ADR-0031 rule 6: a second declaration of one type in one module, said at it, naming the first. |  |
| `is expand` | 235 | Whether the words before `type` hold `expand`. |  |
| `is opaque` | 240 | Whether the words before `type` hold `opaque`. |  |
| `PartKind` | 246 | One declaration writes variants or fields; its first part says which. |  |
| `part kind of` | 248 | Variants or fields, as the first part says. |  |
| `declare parts` | 254 | The parts of a type: a constructor or a field each, with the owner; a part of the other kind than the first is said, and makes no row. |  |
| `declare part` | 257 | One part: a constructor or a field with its owner; a part of the other kind is said and makes no row. |  |
| `mixed parts` | 263 | The diagnostic of a part of the other kind than the first. |  |
| `part row` | 267 | A variant that could not be read has no name: the parser said it. |  |
| `writes mut` | 271 | Whether the words before a field hold `mut`. |  |
| `builtin rows` | 281 | Row 0 is the module of the built-ins (no words: no file names it); then the primitive types, the declared and the undeclared built-in types with their constructors, the constructors of `Bool`, and the built-in functions, each a row of the registry (common/builtins). |  |
| `nowhere` | 291 | The place of a row of the registry: no file holds it. |  |
| `builtin type row` | 294 | A built-in type: a row of the module of the built-ins, with its key. |  |
| `builtin typedef` | 297 | A declared built-in type (`builtin typedefs`): its row, then one for each constructor, owned by it. |  |
| `builtin variant` | 302 | A constructor of a declared built-in type; a member of a union makes no row. |  |
| `builtin prim ctor` | 307 | `True` and `False`: constructors of the primitive type `Bool`. |  |
| `registry fns` | 315 | A built-in function: its words, then a hole for each operand (`BuiltinFn`); or its template, a hole for each True (`BuiltinOp`). The functions of the registry, each with its row number. |  |
| `builtin fn decl` | 319 | A function of the registry: its template from its spelling (`BuiltinFn`: the words, then a hole for each operand; `BuiltinOp`: a hole for each True). |  |
| `operand holes` | 323 | n holes. |  |
| `op template` | 327 | The template of a `BuiltinOp`: a hole for True, the next word of the spelling for False. |  |
| `registry fn row` | 335 | A built-in function is row k of the registry. A template the registry gives twice is a fault of the registry. |  |
| `builtin body` | 343 | Called in the runtime or written inline, as the owner of its call says; a row with no call is lowered by its name (E96). |  |
