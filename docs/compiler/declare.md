# src/main/ridgun/lib/front/meaning/declare.ridgun: function reference

Stage 3b of 04, the symbols (08 step 2c, TASK-0188, 1.1.68.65): one walk over the items of every file, in the order of the graph of files (`files`), from the rows of the built-ins (ADR-0033). Its output is `Rows`: each declaration a `Decl` by its number, without its `Sig`, which 3d makes from what is written (`Written`). The decisions it rests on are ASSUMPTIONS A48 to A53; what it does not do yet is named in TASK-0188 and in the tasks of 3c and 3d.

| Function or type | Line | What it does | Notes |
|---|---|---|---|
| `Written` | 30 | What is written of a declaration for 3d and stage 4: the signature items of a function; the parameters of a type, with the spelling of its row in the registry for a built-in; the types of a constructor or a field; the fields of a record for its constructor; the spelling of a row of the registry; nothing for a module. |  |
| `Owner` | 34 | The owner of a constructor or a field: a type of the table; the type `expand type` names, found by 3d in the scope of its file (it may be of another module, FR-COMP-005 point 2); none. |  |
| `Decl` | 38 | A row of stage 3b: the symbol without its `Sig`, which 3d makes from what is written. |  |
| `Last` | 55 | The signature the clauses after it join: none at the start of a file; one; or one that could not be read, whose clauses are skipped (its fault is said once, by the parser). |  |
| `Brought` | 41 | An import line of a section: its place, the words of its path, its alias. | 1.1.68.67 |
| `Offered` | 44 | An export line of a section: its place and the words of the path it names. | 1.1.68.67 |
| `Section` | 51 | A section of a file (ADR-0036 point 3): its file, its module, whether a `module ::` line opened it, its imports and exports, and its head, the first section of its file, whose imports hold in the whole file (ADR-0036 point 5); section 0 is that of the built-ins. A row knows its section (`decl_section`, A56). | 1.1.68.67 |
| `open section` | 92 | A new section of a file, in the module in hand: at the start of each file, its head, and at each `module ::` line. | 1.1.68.67 |
| `section with` | 99 | The rows with the section in hand changed: an import or an export joined to it. | 1.1.68.67 |
| `Rows` | 61 | The table being made: the rows by number, the number of the next; each declaration by its key (its kind, its module and its template, `declared key`); the module in hand and the signature in hand; the diagnostics; the spellings of the marks, by which an operator is a template; the sections by number, the section in hand and the head of the file in hand. |  |
| `rows of files` | 66 | The rows of the built-ins, then the declarations of every file, in the order of the graph. |  |
| `file` | 69 | The items of one file into the rows, from the module the file starts in (`start file`). |  |
| `item` | 73 | An item into the rows: its symbols, or the clause it is, joined to the signature before it. |  |
| `empty rows` | 85 | The table with no row, the module of the built-ins in hand, and the spellings of the marks by number. |  |
| `marks by number` | 104 | The spellings of the marks by their number in the table of marks (`mark spellings`). |  |
| `add decl` | 109 | The rows with one more row; the number it got is `rows_next` before. |  |
| `decl at` | 112 | The row of a symbol, nothing for a number with none. |  |
| `replace decl` | 115 | The table with the row of a symbol replaced (a signature joined, a clause joined). |  |
| `rows said` | 118 | The table with one more diagnostic. |  |
| `declared key` | 123 | The key of a declaration that a second one of its kind, module and template would meet: `f` for a function, `t` for a type, `m` for a module (by its name, the module has none yet). |  |
| `decl keyed` | 126 | The symbol of a key, nothing when no declaration has it. |  |
| `keep key` | 131 | The table with a key for the row `add decl` gives next. |  |
| `start file` | 139 | A file starts in the module it is without a module line: the prelude for file 0, the root for the entry, file 1 (the order of `files`), else its stem (A45); its `module ::` lines move the walk to theirs. |  |
| `file module of` | 142 | The module a file is without a module line, by its number in the graph: 0 the prelude (`prelude module`), 1 the root, else its stem (A45). |  |
| `enter module` | 147 | A `module ::` line: the walk goes on in its module; a line that names no module by words is said. |  |
| `start module` | 152 | The module a file starts in, at the start of the file. |  |
| `module at` | 157 | The module of a line: its row when the walk met it before, else a new row. |  |
| `module key` | 164 | The key of a module, by its name (the root has the empty name). |  |
| `module words` | 171 | The words of a module: those written on its line, else its name (the stem of its file, A45); the root is `main`. |  |
| `slots of words` | 177 | Each word a `Word` slot. |  |
| `signature` | 185 | A signature: a new row, or the row of its template in this module, which it joins (FR-COMP-005 point 3; whether the clauses may be joined is told where their patterns are read, stage 4). |; 1.1.68.150: a template of a sign and words declares nothing (ASSUMPTIONS A116) |
| `written words` | 194 | The marks of a template and all its words, marks counted. | 1.1.68.150 |
| `marks among` | 200 | Whether a mark stands in a template beside other words. | 1.1.68.150 |
| `signature row` | 203 | A new row for a signature, or the row of its template in the module, which it joins. |  |
| `join signature` | 208 | A second signature of one template in one module: its item joins the row, and its processors the variants. |  |
| `join clause` | 214 | A clause at the level of the file joins the signature before it. |  |
| `written with` | 222 | What is written of a function with one more item, put first (the last written first). |  |
| `slots template` | 229 | The template of a signature: its words, a number of the name as a word, a mark by its spelling, a hole for each type, of kind `Rest` for a type written `T...`; nothing when a mark is not in the table. | 1.1.68.79: `Rest` (the key and the template of 3d agree) |
| `kind attrs` | 240 | The facts of a signature by its kind: `idem`; `arch` with the processors its clauses name. |  |
| `arch variants` | 247 | The clauses written for one processor: `twice a on x64 = …` is the variant `x64`. |; 1.1.68.150: with the number of elements a step takes (`by n`, 1 when not written) |
| `processor of` | 254 | The processor a variant of `arch` names, read by `variant split`. | 1.1.68.81: `by n` too, one rule with stage 4; 1.1.68.150: with the number of elements a step takes (`by n`, 1 when not written) |
| `row parts` | 259 | The items of a clause's row, side by side. | 1.1.68.81 |
| `items of decl` | 265 | The items of a clause's row that the template of its symbol reads: all of them, but the head of the variant at the end of a clause of `arch`. | 1.1.68.81 |
| `without variant` | 270 | The items of a row without the head of a variant at its end. | 1.1.68.81 |
| `variant split` | 276 | The items of a row without the head of a variant at its end (`on x64`, `on x64 by 2`), and the processor it names (ASSUMPTIONS A96). | 1.1.68.81; 1.1.68.150: with the number of elements a step takes (`by n`, 1 when not written) |
| `variant at end` | 279 | The head of a variant read from the end of the row: the number of groups, then the processor. | 1.1.68.81; 1.1.68.150: with the number of elements a step takes (`by n`, 1 when not written) |
| `processor named` | 287 | The processor and the word before it, at the end of a row read from its end. | 1.1.68.81; 1.1.68.150: with the number of elements a step takes (`by n`, 1 when not written) |
| `type declared` | 297 | A type: `expand type` declares its parts for the type it names; a name of one capital letter is said (`word class` of the lexer: a variable letter) and makes no row; else `new type`. |  |
| `letter named` | 305 | The diagnostic of a type or constructor named with one capital letter. |   |
| `new type` | 308 | A type that is not `expand`: a diagnostic when its module has one of its name (ADR-0031 rule 6), else its row and those of its parts. |  |
| `record ctor` | 324 | The constructor of a record: one row of kind constructor with the word of its type, writing the rows of its fields (`WrittenRecord`), which the declaration made just before it; none for a type of variants. |  |
| `syms from` | 329 | The rows from k to n - 1: the fields a type declaration made. |   |
| `second type` | 335 | ADR-0031 rule 6: a second declaration of one type in one module, said at it, naming the first. |  |
| `is expand` | 340 | Whether the words before `type` hold `expand`. |  |
| `is opaque` | 345 | Whether the words before `type` hold `opaque`. |  |
| `PartKind` | 337 | One declaration writes variants or fields; its first part says which. |  |
| `part kind of` | 353 | Variants or fields, as the first part says. |  |
| `parts of owner` | 359 | The parts of a type: a constructor or a field each, with the owner; a part of the other kind than the first is said, and makes no row. |  |
| `part of owner` | 362 | A part of a type: a variant, a constructor row; a field, a field row with `mut` when written; a field spelled with a word that names nothing is said (`unbindable`); a part of the other kind than the first is said and makes no row. | 1.1.68.116: keyword fields said |
| `mixed parts` | 372 | The diagnostic of a part of the other kind than the first. |  |
| `part row` | 376 | A variant that could not be read has no name: the parser said it. |  |
| `writes mut` | 380 | Whether the words before a field hold `mut`. |  |
| `builtin rows` | 391 | Row 0 is the module of the built-ins (no words: no file names it); then the primitive types, the declared and the undeclared built-in types with their constructors, the type of lists (`list type word`, 1.1.68.68, A67), the constructors of `Bool`, the built-in functions, each a row of the registry (common/builtins), then the operators of the grammar that act on the world (`world op rows`), and last the rows of the forms of the grammar (`forms of rows`). | 1.1.68.79: the functions whose last parameter takes the rest, after the operators; 1.1.68.105: the rows of a text with code, last; 1.1.68.147: `out`, after the rests; 1.1.68.151: then the instructions of the processors (`cpu instruction rows`) |
| `forms of rows` | 410 | The rows a form of the grammar is built of (`form rows`), numbered after the functions that take the rest: `IsFn` rows with no words, so no template enters the trie and no name reaches them; stage 4 finds each by its key, once. | 1.1.68.105; renamed 1.1.68.142 |
| `form row key` | 415 | The key of such a row: of the kind `r`, which no declaration of a source has, so no program name meets it. | 1.1.68.105; renamed 1.1.68.142 |
| `TypeForm` | 400 | Whether a type is written with a shape (`Tensor[U8 * 4]`, FR-COMP-010): `FormShaped` or `FormPlain`, a fact of the row of the type (`WrittenType`), the one home that 3d and stage 4 read. | 1.1.68.102 |
| `registry form` | 425 | The form of a type of the registry, read once where its row is made from the meaning the registry gives its word: a tensor is shaped, any other type plain. A type of a source is plain whatever its name (ASSUMPTIONS A106). | 1.1.68.102 |
| `registry rests` | 472 | The functions of the registry whose last parameter takes the rest, numbered after the operators: their words, a hole for each operand before it, a hole of kind `Rest`. | 1.1.68.79 |
| `nowhere` | 431 | The place of a row of the registry: no file holds it. |  |
| `builtin type row` | 435 | A type of the registry: its parameters as the registry writes them (`TypeDef`), read there once, and the spelling of its row and its form (`WrittenType params (Some name) (registry form name)`); a primitive type, a type the registry declares with no definition and the type of lists write none. |  |
| `builtin typedef` | 438 | A declared built-in type (`builtin typedefs`): its row, then one for each constructor, owned by it. |  |
| `builtin variant` | 443 | A constructor of a declared built-in type; a member of a union makes no row. |  |
| `undeclared ctor` | 448 | The constructors of an undeclared built-in type (`undeclared ctors`), owned by its row: `Tensor _` of the type `Tensor`. | 1.1.68.102, ASSUMPTIONS A106 |
| `builtin prim ctor` | 454 | `True` and `False`: constructors of the primitive type `Bool`. |  |
| `registry fns` | 462 | A built-in function: its words, then a hole for each operand (`BuiltinFn`); or its template, a hole for each True (`BuiltinOp`). The functions of the registry, each with its row number. |  |
| `registry operators` | 479 | The operators of the table (common/builtins, `operators`), each a row of the registry by its template, numbered after the functions; the pipe has none. | 1.1.68.71 |
| `operator slots` | 487 | The template of an operator: its word between two holes, or before its one hole when it stands before its operand (`not _`); none for the pipe, a form of the language. The pipe and `as` are forms and have none (1.1.68.128). | 1.1.68.71 |
| `is operator template` | 498 | Whether a template is an operator's: one word, the spelling of an operator, placed as that operator's template places it (the built-in `_ + _`, an overload `op :: Vec + Vec`); `mask xor _ _` is a name. | 1.1.68.71 |
| `operator placed` | 503 | Whether a template is the one of an operator found by its word. | 1.1.68.71 |
| `slot words` | 507 | The words of a template, in order. | 1.1.68.71 |
| `builtin fn decl` | 466 | A function of the registry: its template from its spelling (`BuiltinFn`: the words, then a hole for each operand; `BuiltinOp`: a hole for each True). |  |
| `operand holes` | 513 | n holes. |  |
| `op template` | 517 | The template of a `BuiltinOp`: a hole for True, the next word of the spelling for False. |  |
| `registry fn row` | 525 | A built-in function is row k of the registry. A template the registry gives twice is a fault of the registry. |  |
| `builtin body` | 533 | Called in the runtime or written inline, as the owner of its call says; a row with no call is lowered by its name (E96). |  |
