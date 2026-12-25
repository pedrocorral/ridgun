# src/main/ridgun/lib/front/meaning/declare.ridgun: function reference

Stage 3b of 04, the symbols (08 step 2c, TASK-0188, 1.1.68.65): one walk over the items of every file, in the order of the graph of files (`files`), from the rows of the built-ins (ADR-0033). Its output is `Rows`: each declaration a `Decl` by its number, without its `Sig`, which 3d makes from what is written (`Written`). The decisions it rests on are ASSUMPTIONS A48 to A53; what it does not do yet is named in TASK-0188 and in the tasks of 3c and 3d.

| Function or type | Line | What it does | Notes |
|---|---|---|---|
| `Written` | 30 | What is written of a declaration for 3d and stage 4: for a function of the source, that it is one (its lines are in `rows_lines`, which a build lets go after stage 7, E795); the parameters of a type, with the spelling of its row in the registry for a built-in; the types of a constructor or a field; the fields of a record for its constructor; the spelling of a row of the registry; nothing for a module. |  |
| `Owner` | 71 | The owner of a constructor or a field: a type of the table; the type `expand type` names, found by 3d in the scope of its file (it may be of another module, FR-COMP-005 point 2); none. |  |
| `Decl` | 75 | A row of stage 3b: the symbol without its `Sig`, which 3d makes from what is written. |  |
| `Last` | 93 | The signature the clauses after it join: none at the start of a file; one; or one that could not be read, whose clauses are skipped (its fault is said once, by the parser). |  |
| `Brought` | 78 | An import line of a section: its place, the words of its path, its alias, when it has one. | 1.1.68.67 |
| `Offered` | 81 | An export line of a section: its place and the words of the path it names. | 1.1.68.67 |
| `Section` | 89 | A section of a file (ADR-0036 point 3): its file, its module, whether a `module ::` line opened it, its imports and exports, and its head, the first section of its file, whose imports hold in the whole file (ADR-0036 point 5); section 0 is that of the built-ins. A row knows its section (`decl_section`, A56). | 1.1.68.67 |
| `open section` | 151 | A new section of a file, in the module in hand, with the names its file sees: at the start of each file, its head, and at each `module ::` line. | 1.1.68.67 |
| `section sees` | declare.ridgun | 158 | The names a section sees, by its number: a section with no row sees those of every program. |
| `of library` | declare.ridgun | 164 | Whether a symbol is declared by the runtime library. |
| `holder sees` | declare.ridgun | 170 | The names a file sees, by where it was read: the library is the file the compiler holds. |
| `section with` | 176 | The rows with the section in hand changed: an import or an export joined to it. | 1.1.68.67 |
| `Rows` | 104 | The table being made: the rows by number, the number of the next; each declaration by its key (its kind, its module and its template, `declared key`); the types of the registry, by their word; the module in hand and the signature in hand; the diagnostics; the spellings of the marks, by which an operator is a template; the sections by number, the section in hand, the last made, and the head of the file in hand; the bundle of each file held by one that records no project for it, by the number of the file; the lines each function is written by, its signatures with their clauses and the clauses at the level of the file, the last written first, by the number of its row. Why the lines are not in the row: they are the trees of the source, and the last to read them is stage 7 at the latest, where the rows are read until the back end is done (`line kept`). And the modules the runtime library keeps for itself, the last met first. |  |
| `SourceLines` | declare.ridgun | 107 | The lines of the functions, by the number of the row; or that the stages that read them are done with them. |
| `rows of files` | 112 | The rows of the built-ins, then the declarations of every file, in the order of the graph. |  |
| `file` | 115 | The items of one file into the rows, from the module the file starts in (`start file`). |  |
| `bundle noted` | declare.ridgun | 118 | — |
| `bundle notes` | declare.ridgun | 126 | What is known of the file of a declaration written again: that a bundle holds it and records no project for it, so it is known by its place alone, and a second bundle that holds it holds another file (ADR-0030 point 7). |
| `item` | 132 | An item into the rows: its symbols, or the clause it is, joined to the signature before it. |  |
| `empty rows` | 144 | The table with no row, the module of the built-ins in hand, and the spellings of the marks by number. |  |
| `marks by number` | 181 | The spellings of the marks by their number in the table of marks (`mark spellings`). |  |
| `add decl` | 186 | The rows with one more row; the number it got is `rows_next` before. |  |
| `decl at` | 189 | The row of a symbol, nothing for a number with none. |  |
| `words of sym` | 193 | The words of a symbol, for a text: those of its row, or that it has none. |  |
| `module of sym` | 199 | The module a symbol is declared in; none for one with no row, which is in the module of no other. |  |
| `mapping of` | 217 | How a symbol maps a tensor (`BodyMap`), when it does: its `Mapping`. |  |
| `mappings of` | 226 | Every symbol that maps a tensor, with its `Mapping`. |  |
| `mapping put` | 229 | The map with the `Mapping` of one row added, when the row maps a tensor. |  |
| `replace decl` | 244 | The table with the row of a symbol replaced (a signature joined, a clause joined). |  |
| `rows said` | 247 | The table with one more diagnostic. |  |
| `declared key` | 253 | The key of a declaration that a second one of its kind, module and template would meet: `f` for a function, `t` for a type, `m` for a module (by its name, the module has none yet), `l` for one of the runtime library (`ModLibrary`, made only for a line of the file the compiler holds, so no line of a program has that key). |  |
| `decl keyed` | 256 | The symbol of a key, nothing when no declaration has it. |  |
| `type of word` | declare.ridgun | 262 | A type of the registry by its word. |
| `keep key` | 265 | The table with a key for the row `add decl` gives next. |  |
| `library fn` | declare.ridgun | 270 | The function of the runtime library a library call names, looked for in each module of the library (`library modules`): the words of its name, then a hole for each operand and one for the place of the call when it is told it, as its signature declares it. |
| `library found` | declare.ridgun | 275 | The function of the modules before, when one has it; else the one this module of the library writes with that template, if it does. |
| `library modules` | declare.ridgun | 280 | The modules of the runtime library: those it keeps for itself, then the prelude, which every program sees. |
| `start file` | 291 | A file starts in the module it is without a module line; a file whose first declaration stands under a module line starts in that line's module, so its stem names no module (`lined start`, ADR-0030 point 2, E412). |  |
| `file module of` | 297 | The module a file is without a module line, by its number in the graph: 0 the prelude (`prelude module`), 1 the root, else the module of its stem (`free stem`, A45), or of its first module line. |  |
| `free stem` | 319 | The first module of a stem no file has taken: the k-th file of a stem is `ModStem n k`, keyed `m n__k` from the second on (A45, E412). |  |
| `lined start` | 307 | The words of the module line before the first declaration of a file; none when a declaration comes first. |  |
| `enter module` | 324 | A `module ::` line: the walk goes on in its module; in the file of the runtime library the module is one the library keeps for itself (`library module`); a line that names no module by words is said. |  |
| `library module` | declare.ridgun | 331 | The rows with the module in hand among those the library keeps for itself. |
| `start module` | 334 | The module a file starts in, at the start of the file. |  |
| `module at` | 339 | The module of a line: its row when the walk met it before, else a new row. |  |
| `module key` | 346 | The key of a module, by its name (the root has the empty name). |  |
| `module words` | 356 | The words of a module: those written on its line, else its name (the stem of its file, A45); the root is `main`. |  |
| `slots of words` | 364 | Each word a `Word` slot. |  |
| `signature` | 372 | A signature: a new row, or the row of its template in this module, which it joins (FR-COMP-005 point 3; whether the clauses may be joined is told where their patterns are read, stage 4). |; 1.1.68.150: a template of a sign and words declares nothing (ASSUMPTIONS A116) |
| `written words` | 381 | The marks of a template and all its words, marks counted. | 1.1.68.150 |
| `marks among` | 387 | Whether a mark stands in a template beside other words. | 1.1.68.150 |
| `signature row` | 390 | A new row for a signature, or the row of its template in the module, which it joins. |  |
| `join signature` | 398 | A second signature of one template in one module: its item joins the row, and its processors the variants. |  |
| `join clause` | 404 | A clause at the level of the file joins the signature before it. |  |
| `written put` | declare.ridgun | 413 | A line more of the function s. |
| `written lines` | declare.ridgun | 419 | The lines function k is written by, the last written first; none for a declaration of another kind. |
| `slots template` | 427 | The template of a signature: its words, a number of the name as a word, a mark by its spelling, a hole for each type, of kind `Rest` for a type written `T...`; nothing when a mark is not in the table. | 1.1.68.79: `Rest` (the key and the template of 3d agree) |
| `kind attrs` | 438 | The facts of a signature by its kind: `idem`; `arch` with the processors its clauses name. |  |
| `attrs joined` | declare.ridgun | 445 | The facts of a function with the clauses of a signature written again for it: a processor is named by a clause of an `arch` function alone; in any other, `on` is a word of its template. |
| `arch variants` | 452 | The clauses written for one processor: `twice a on x64 = …` is the variant `x64`. |; 1.1.68.150: with the number of elements a step takes (`by n`, 1 when not written) |
| `processor of` | 459 | The processor a variant of `arch` names, read by `variant split`. | 1.1.68.81: `by n` too, one rule with stage 4; 1.1.68.150: with the number of elements a step takes (`by n`, 1 when not written) |
| `row parts` | 464 | The items of a clause's row, side by side. | 1.1.68.81 |
| `items of decl` | 470 | The items of a clause's row that the template of its symbol reads: all of them, but the head of the variant at the end of a clause of `arch`. | 1.1.68.81 |
| `without variant` | 475 | The items of a row without the head of a variant at its end. | 1.1.68.81 |
| `variant split` | 481 | The items of a row without the head of a variant at its end (`on x64`, `on x64 by 2`), and the processor it names (ASSUMPTIONS A96). | 1.1.68.81; 1.1.68.150: with the number of elements a step takes (`by n`, 1 when not written) |
| `variant at end` | 484 | The head of a variant read from the end of the row: the number of groups, then the processor. | 1.1.68.81; 1.1.68.150: with the number of elements a step takes (`by n`, 1 when not written) |
| `processor named` | 492 | The processor and the word before it, at the end of a row read from its end. | 1.1.68.81; 1.1.68.150: with the number of elements a step takes (`by n`, 1 when not written) |
| `type declared` | 502 | A type: `expand type` declares its parts for the type it names; a name of one capital letter is said (`word class` of the lexer: a variable letter) and makes no row; else `new type`. |  |
| `letter named` | 534 | The diagnostic of a type or constructor named with one capital letter. |   |
| `new type` | 537 | A type that is not `expand`: a diagnostic when its module has one of its name (ADR-0031 rule 6), else its row and those of its parts. |  |
| `record ctor` | 553 | The constructor of a record: one row of kind constructor with the word of its type, writing the rows of its fields (`WrittenRecord`), which the declaration made just before it; none for a type of variants. |  |
| `syms from` | 558 | The rows from k to n - 1: the fields a type declaration made. |   |
| `second type` | 564 | ADR-0031 rule 6: a second declaration of one type in one module, said at it, naming the first. |  |
| `is expand` | 569 | Whether the words before `type` hold `expand`. |  |
| `is opaque` | 574 | Whether the words before `type` hold `opaque`. |  |
| `PartKind` | 580 | One declaration writes variants or fields; its first part says which. |  |
| `part kind of` | 582 | Variants or fields, as the first part says. |  |
| `parts of owner` | 588 | The parts of a type: a constructor or a field each, with the owner; a part of the other kind than the first is said, and makes no row. |  |
| `part of owner` | 591 | A part of a type: a variant, a constructor row; a field, a field row with `mut` when written; a field spelled with a word that names nothing is said (`unbindable`); a part of the other kind than the first is said and makes no row. | 1.1.68.116: keyword fields said |
| `mixed parts` | 601 | The diagnostic of a part of the other kind than the first. |  |
| `part row` | 605 | A variant that could not be read has no name: the parser said it. |  |
| `writes mut` | 609 | Whether the words before a field hold `mut`. |  |
| `builtin rows` | 620 | Row 0 is the module of the built-ins (no words: no file names it); then the primitive types, the declared and the undeclared built-in types with their constructors, the type of lists (`list type word`, 1.1.68.68, A67), the constructors of `Bool`, the built-in functions, each a row of the registry (common/builtins), then the operators of the grammar that act on the world (`world op rows`), and last the rows of the forms of the grammar (`forms of rows`). | 1.1.68.79: the functions whose last parameter takes the rest, after the operators; 1.1.68.105: the rows of a text with code, last; 1.1.68.147: `out`, after the rests; 1.1.68.151: then the instructions of the processors (`cpu instruction rows`) |
| `registry module` | declare.ridgun | 631 | The module of the rows seen by all, or by the runtime library alone: its row is made first. |
| `registry part` | declare.ridgun | 636 | Each row of a part of the registry in the module of who sees it, numbered on from k (common/builtins, `registry rows`). |
| `written builtin`, `written name` | 31 | The row of the registry a declaration is written by (`WrittenRow`), and its name, when it is one; every constructor of `Written` named. | The one place a stage asks whether a declaration is a row. |
| `registry part`, `registry decl` | 430 | Each row of the registry (common/builtins, `registry rows`), numbered in its order: a name by its template, the words of its name then a hole for each operand, or a slot for each piece; a form of the grammar has no words, so no template enters the trie and no name reaches it, and stage 4 finds it by its key (`form key`). |
| `form row key` | 650 | The key of such a row: of the kind `r`, which no declaration of a source has, so no program name meets it. | 1.1.68.105; renamed 1.1.68.142 |
| `form key` | 653 | — |  |
| `TypeForm` | 658 | Whether a type is written with a shape (`Tensor[U8 * 4]`, FR-COMP-010): `FormShaped` or `FormPlain`, a fact of the row of the type (`WrittenType`), the one home that 3d and stage 4 read. | 1.1.68.102 |
| `registry form` | 663 | The form of a type of the registry, read once where its row is made from the meaning the registry gives its word: a tensor is shaped, any other type plain. A type of a source is plain whatever its name (ASSUMPTIONS A106). | 1.1.68.102 |
| `nowhere` | 682 | The place of a row of the registry: no file holds it. |  |
| `builtin type row` | 686 | A type of the registry, in the module of who may name it (`registry module`): its parameters as the registry writes them (`TypeRow`), read there once, and the spelling of its row and its form (`WrittenType params (Some name) (registry form name)`). |  |
| `builtin typedef` | 689 | A declared built-in type (`builtin typedefs`, `library typedefs`): its row, in the module of who may name it, then one for each constructor, owned by it. |  |
| `builtin variant` | 696 | A constructor of a declared built-in type (`CtorRow`), or a member (`MemberRow`), which makes a constructor of its word owned by the union, as a source writes a member (FR-COMP-005 point 4). |  |
| `builtin field` | declare.ridgun | 704 | A field of a built-in record: its word, and the type its row writes. |
| `undeclared ctor` | 708 | The constructors of an undeclared built-in type (`undeclared ctors`), owned by its row: `Tensor _` of the type `Tensor`. | 1.1.68.102, ASSUMPTIONS A106 |
| `builtin prim ctor` | 714 | `True` and `False`: constructors of the primitive type `Bool`. |  |
| `operator slots` | 721 | The template of an operator: its word between two holes, or before its one hole when it stands before its operand (`not _`); none for the pipe, a form of the language. The pipe and `as` are forms and have none (1.1.68.128). | 1.1.68.71 |
| `rows of operator` | 728 | The symbol an operator is read by, and the symbol of each of its rows (`rows over`, common/builtins). |  |
| `is operator template` | 738 | Whether a template is an operator's: one word, the spelling of an operator, placed as that operator's template places it (the built-in `_ + _`, an overload `op :: Vec + Vec`); `mask xor _ _` is a name. | 1.1.68.71 |
| `operator placed` | 743 | Whether a template is the one of an operator found by its word. | 1.1.68.71 |
| `slot words` | 747 | The words of a template, in order. | 1.1.68.71 |
| `operand holes` | 754 | n holes. |  |
| `piece slot` | 760 | The slot of a piece of a template: a word; a hole for an operand; a `Pack` for the hole that takes several operands; the hole of kind `Rest`. |
| `registry fn row` | 769 | A built-in function is row k of the registry, its declaration keeping how it takes each operand (`WrittenRow`). A template the registry gives twice is a fault of the registry. |  |
| `row body` | 777 | The body of row k: the operation of its row (`BodyRow`), or a map of a tensor (`BodyMap`, with where it writes and whether on several threads), as its row says how it is carried out. |  |

## The row a symbol is carried out by

**Why.** The row of the table of scalar operations and the fold of a symbol are read where the row of its declaration is, once (`row of decl`), by the writer of T and by the lowering.

| Function or type | File | Line | What it does |
|---|---|---|---|
| `scalar of` | declare.ridgun | 206 | The row of the table of scalar operations a symbol is carried out by, and the fold it is, when it is one (06, loops). |
| `reduce of` | declare.ridgun | 211 | — |
| `row of decl` | declare.ridgun | 236 | The registry row a symbol is carried out as, when it is one. |
| `written builtin` | declare.ridgun | 33 | The row of the registry a declaration is written by, when it is one. |
| `written name` | declare.ridgun | 46 | The name of the row a declaration is written by, when it is one. |
| `row word` | declare.ridgun | 62 | The name of the row a symbol is declared by, when it is one. |
| `decl attrs` | declare.ridgun | 51 | — |
| `decl kind is` | declare.ridgun | 56 | — |
| `alias parts` | declare.ridgun | 512 | `type L = m.T`, one member written with its module and nothing more, is a local name of the type `m.T` and of its constructor (FR-COMP-012 point 2): the words of that member, when it is one. |
| `alias declared` | declare.ridgun | 523 | A local alias makes two rows of its module, a type and a constructor, each with the words of what it names: stage 3c finds that type and its constructor of the same name in the scope of the section, and the templates give the word of the alias their symbols (`alias target`), so a name read there reads them. Its key is the key of a type, so a type of that name declared beside it is said (ADR-0031 rule 6). |
| `registry decl` | declare.ridgun | 642 | Row k, in the module of who may name it: a name by its template, the words of its name then a hole for each operand, or a slot for each piece; a form of the grammar has no words, so no template enters the trie and no name reaches it; stage 4 finds it by its key, once. |

**Who may name what the runtime library works with (`section sees`, `registry module`; FINDINGS E822).** The library keeps blocks, regions, queues and the state of agents, and its operations ask nothing: a place of a block is written wherever it is, and the state of an agent is read by whoever asks. That is right only in the order the library uses them, so a program that could name them could write outside its memory. The registry therefore has two parts, the rows of every program and those of the library alone (`registry parts`), each in a module of its own; and the functions of the prelude written over the second part stand under a `module ::` line, in a module the library keeps for itself. A section sees them when its file is the one the compiler holds. The fact comes from where the file was read (`Holder`), so a file of a program named `prelude`, or one that writes the same `module ::` line, sees no more than any other: the module it names is another one.

Not chosen: a list of forbidden names in the checker, which is a second home of the fact and forbids them to a program that declares them with a meaning of its own; to see them from the module named `prelude`, which any file may name itself; a test of the place at each write, which every map would pay for a program that does not exist.
