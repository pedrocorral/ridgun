# src/main/ridgun/lib/front/meaning/declare.ridgun: function reference

Stage 3b of 04, the symbols (08 step 2c, TASK-0188, 1.1.68.65): one walk over the items of every file, in the order of the graph of files (`files`), from the rows of the built-ins (ADR-0033). Its output is `Rows`: each declaration a `Decl` by its number, without its `Sig`, which 3d makes from what is written (`Written`). The decisions it rests on are ASSUMPTIONS A48 to A53; what it does not do yet is named in TASK-0188 and in the tasks of 3c and 3d.

| Function or type | Line | What it does | Notes |
|---|---|---|---|
| `Written` | 31 | What is written of a declaration for 3d and stage 4: for a function of the source, that it is one (its lines are in `rows_lines`, which a build lets go after stage 7, E795); the parameters of a type, with the spelling of its row in the registry for a built-in; the types of a constructor or a field; the fields of a record for its constructor; the spelling of a row of the registry; nothing for a module. |  |
| `Owner` | 99 | The owner of a constructor or a field: a type of the table; the type `expand type` names, found by 3d in the scope of its file (it may be of another module, FR-COMP-005 point 2); none. |  |
| `Decl` | 103 | A row of stage 3b: the symbol without its `Sig`, which 3d makes from what is written. |  |
| `Last` | 137 | The signature the clauses after it join: none at the start of a file; one; or one that could not be read, whose clauses are skipped (its fault is said once, by the parser). |  |
| `Brought` | 115 | An import line of a section: its place, the words of its path, its alias, when it has one. | 1.1.68.67 |
| `Offered` | 118 | An export line of a section: its place and the words of the path it names. | 1.1.68.67 |
| `Section` | 126 | A section of a file (ADR-0036 point 3): its file, its module, whether a `module ::` line opened it, its imports and exports, and its head, the first section of its file, whose imports hold in the whole file (ADR-0036 point 5); section 0 is that of the built-ins. A row knows its section (`decl_section`, A56). | 1.1.68.67 |
| `open section` | 235 | A new section of a file, in the module in hand, with the names its file sees: at the start of each file, its head, and at each `module ::` line. | 1.1.68.67 |
| `section sees` | declare.ridgun | 242 | The names a section sees, by its number: a section with no row sees those of every program. |
| `of library` | declare.ridgun | 248 | Whether a symbol is declared by the runtime library. |
| `holder sees` | declare.ridgun | 254 | The names a file sees, by where it was read: the library is the file the compiler holds. |
| `section with` | 260 | The rows with the section in hand changed: an import or an export joined to it. | 1.1.68.67 |
| `Rows` | 145 | The table being made: the rows by number, the number of the next; each declaration by its key (its kind, its module and its template, `declared key`); the types of the registry, by their word; the module in hand and the signature in hand; the spellings of the marks, by which an operator is a template; the sections by number, the section in hand, the last made, and the head of the file in hand; the bundle of each file held by one that records no project for it, by the number of the file; and the modules the runtime library keeps for itself, the last met first. |  |
| `RowsLined` | declare.ridgun | 162 | The rows, and the lines each function is written by, by the number of its row: its signatures with their clauses and the clauses at the level of the file, the last written first. The lines are parts of the trees of the files, read up to stage 4, and the rows are read until the back end is done, so the two go apart: what holds the rows holds no tree. |
| `rows of files` | 167 | The rows of the built-ins, then the declarations of every file, in the order of the graph, and what is said of them in that order. |  |
| `tree declared` | declare.ridgun | 171 | The items of a file put in the table, one after another, and their lines beside it. |
| `line joined` | declare.ridgun | 175 | An item into the rows, and among the lines of the function it is of. |
| `line owned` | declare.ridgun | 179 | The rows once an item is in them, with the item among the lines of its function. | — |
| `line owner` | declare.ridgun | 185 | The function an item just put in the rows is a line of: the one in hand, for a signature and for a clause; none for one that joined none. |
| `signature in hand` | declare.ridgun | 196 | The signature that the clauses after it join. | — |
| `bundle noted` | declare.ridgun | 202 | — |
| `bundle notes` | declare.ridgun | 210 | What is known of the file of a declaration written again: that a bundle holds it and records no project for it, so it is known by its place alone, and a second bundle that holds it holds another file (ADR-0030 point 7). |
| `item` | 216 | An item into the rows: its symbols, or the clause it is, joined to the signature before it. |  |
| `empty rows` | 228 | The table with no row, the module of the built-ins in hand, and the spellings of the marks by number. |  |
| `add decl` | 266 | The rows with one more row; the number it got is `rows_next` before. |  |
| `copy row` | 269 | The table with the row of a copy, that of its function again. | |
| `decl gone` | 281 | The table without a row: its number stays unused, so every other row keeps its own. | |
| `decl at` | 269 | The row of a symbol, nothing for a number with none. |  |
| `words of sym` | 273 | The words of a symbol, for a text: those of its row, or that it has none. |  |
| `module of sym` | 279 | The module a symbol is declared in; none for one with no row, which is in the module of no other. |  |
| `mapping of` | 297 | How a symbol maps a tensor (`BodyMap`), when it does: its `Mapping`. |  |
| `mappings of` | 306 | Every symbol that maps a tensor, with its `Mapping`. |  |
| `mapping put` | 309 | The map with the `Mapping` of one row added, when the row maps a tensor. |  |
| `replace decl` | 324 | The table with the row of a symbol replaced (a signature joined, a clause joined). |  |
| `KeyOf` | declare.ridgun | 328 | What a key is of: a function, a type, a row the compiler alone calls. The keys of modules are apart, each by its line (`module key`, files). | — |
| `declared key` | 331 | The key of a declaration that a second one of its kind, module and template would meet. |  |
| `key mark` | declare.ridgun | 334 | — | — |
| `decl worded` | declare.ridgun | 340 | The declaration of a kind that a module has of a template. | — |
| `main of` | declare.ridgun | 356 | The `main` of the file the build starts at, when it has one. |
| `form declared` | declare.ridgun | 344 | The row a form of the language is built of (common/builtins, `FormRow`). | — |
| `decl keyed` | 347 | The symbol of a key, nothing when no declaration has it. |  |
| `type of word` | declare.ridgun | 353 | A type of the registry by its word. |
| `keep key` | 356 | The table with a key for the row `add decl` gives next. |  |
| `library fn` | declare.ridgun | 361 | The function of the runtime library a library call names, looked for in each module of the library (`library modules`): the words of its name, then a hole for each operand and one for the place of the call when it is told it, as its signature declares it. |
| `library found` | declare.ridgun | 366 | The function of the modules before, when one has it; else the one this module of the library writes with that template, if it does. |
| `library modules` | declare.ridgun | 371 | The modules of the runtime library: those it keeps for itself, then the prelude, which every program sees. |
| `start file` | 382 | A file starts in the module it is without a module line; a file whose first declaration stands under a module line starts in that line's module, so its stem names no module (`lined start`, ADR-0030 point 2, E412). |  |
| `file module of` | 387 | The module a file is without a module line, by its number in the graph: 0 the prelude (`prelude module`), 1 the root, else the module of its stem (`free stem`, A45), or of its first module line. |  |
| `first module of` | declare.ridgun | 393 | — | — |
| `free stem` | 413 | The first module of a stem no file has taken: the k-th file of a stem is `ModStem n k`, keyed `m n__k` from the second on (A45, E412). |  |
| `lined start` | 401 | The words of the module line before the first declaration of a file; none when a declaration comes first. |  |
| `enter module` | 418 | A `module ::` line: the walk goes on in its module; in the file of the runtime library the module is one the library keeps for itself (`library module`); a line that names no module by words is said. |  |
| `library module` | declare.ridgun | 425 | The rows with the module in hand among those the library keeps for itself. |
| `start module` | 428 | The module a file starts in, at the start of the file. |  |
| `module at` | 433 | The module of a line: its row when the walk met it before, else a new row. |  |
| `ways put` | 455 | The ways to the modules: the first words of each, fewer than all, joined by a blank. What the words of a name lead to may be no module while more of them lead to one (`pub internals` where the program has no module `pub`). | |
| `module words` | 442 | The words of a module: those written on its line, else its name (the stem of its file, A45); the root is `main`. |  |
| `slots of words` | 450 | Each word a `Word` slot. |  |
| `signature` | 458 | A signature: a new row, or the row of its template in this module, which it joins (FR-COMP-005 point 3; whether the clauses may be joined is told where their patterns are read, stage 4). One that is refused is in hand for no line after it. |; 1.1.68.150: a template of a sign and words declares nothing (ASSUMPTIONS A116) |
| `marks among` | 465 | Whether a mark stands in a template beside other words. | 1.1.68.150 |
| `signature row` | 468 | A new row for a signature, or the row of its template in the module, which it joins. |  |
| `first worded` | 503 | The table with the row about to be put found by its words, unless one of its module has them already: the compiler finds by them the functions it calls itself (`library fn`, `main of`), and they tell nobody which declarations are one function. | |
| `join clause` | 482 | A clause at the level of the file joins the signature before it. |  |
| `kind attrs` | 491 | The facts of a signature by its kind: `idem`; `arch` with the processors its clauses name. |  |
| `row attrs` | 521 | The facts of a row of the registry: every template but a name with its operands after it is that of an operator or of a form. | |
| `clauses joined` | 533 | A function with the clauses of a signature written again for it: a processor is named by a clause of an `arch` function alone; in any other, `on` is a word of its template. | |
| `items of decl` | 505 | The items of a clause's row that the template of its symbol reads: all of them, but the head of the variant at the end of a clause of `arch`. | 1.1.68.81 |
| `type declared` | 514 | A type: `expand type` declares its parts for the type it names; a name of one capital letter is said (`word class` of the lexer: a variable letter) and makes no row; else `new type`. |  |
| `letter named` | 546 | The diagnostic of a type or constructor named with one capital letter. |   |
| `new type` | 549 | A type that is not `expand`: a diagnostic when its module has one of its name (ADR-0031 rule 6), else its row and those of its parts. |  |
| `record ctor` | 564 | The constructor of a record: one row of kind constructor with the word of its type, writing the rows of its fields (`WrittenRecord`), which the declaration made just before it; none for a type of variants. |  |
| `syms from` | 569 | The rows from k to n - 1: the fields a type declaration made. |   |
| `second type` | 575 | ADR-0031 rule 6: a second declaration of one type in one module, said at it, naming the first. |  |
| `PartKind` | 581 | One declaration writes variants or fields; its first part says which. |  |
| `part kind of` | 583 | Variants or fields, as the first part says. |  |
| `parts of owner` | 589 | The parts of a type: a constructor or a field each, with the owner; a part of the other kind than the first is said, and makes no row. |  |
| `part of owner` | 592 | A part of a type: a variant, a constructor row; a field, a field row with `mut` when written; a field spelled with a word that names nothing is said (`unbindable`); a part of the other kind than the first is said and makes no row. | 1.1.68.116: keyword fields said |
| `mixed parts` | 602 | The diagnostic of a part of the other kind than the first. |  |
| `part row` | 606 | A variant that could not be read has no name: the parser said it. |  |
| `builtin rows` | 616 | Row 0 is the module of the built-ins (no words: no file names it); then the primitive types, the declared and the undeclared built-in types with their constructors, the type of lists (`list type word`, 1.1.68.68, A67), the constructors of `Bool`, the built-in functions, each a row of the registry (common/builtins), then the operators of the grammar that act on the world (`world op rows`), and last the rows of the forms of the grammar (`forms of rows`). | 1.1.68.79: the functions whose last parameter takes the rest, after the operators; 1.1.68.105: the rows of a text with code, last; 1.1.68.147: `out`, after the rests; 1.1.68.151: then the instructions of the processors (`cpu instruction rows`) |
| `registry module` | declare.ridgun | 627 | The module of the rows seen by all, or by the runtime library alone: its row is made first. |
| `registry part` | declare.ridgun | 632 | Each row of a part of the registry in the module of who sees it, numbered on from k (common/builtins, `registry rows`). |
| `registry next` | declare.ridgun | 636 | One row more of the registry, and the number of the next. | — |
| `row unnamed` | declare.ridgun | 684 | A row of the registry that no template of words reads. |
| `written builtin`, `written name` | 31 | The row of the registry a declaration is written by (`WrittenRow`), and its name, when it is one; every constructor of `Written` named. | The one place a stage asks whether a declaration is a row. |
| `registry part`, `registry decl` | 430 | Each row of the registry (common/builtins, `registry rows`), numbered in its order: a name by its template, the words of its name then a hole for each operand, or a slot for each piece; a form of the grammar has no words, so no template enters the trie and no name reaches it, and stage 4 finds it by its key (`form key`). |
| `form key` | 649 | — |  |
| `TypeForm` | 654 | Whether a type is written with a shape (`Tensor[U8 * 4]`, FR-COMP-010): `FormShaped` or `FormPlain`, a fact of the row of the type (`WrittenType`), the one home that 3d and stage 4 read. | 1.1.68.102 |
| `registry form` | 659 | The form of a type of the registry, read once where its row is made from the meaning the registry gives its word: a tensor is shaped, any other type plain. A type of a source is plain whatever its name (ASSUMPTIONS A106). | 1.1.68.102 |
| `builtin type row` | 678 | A type of the registry, in the module of who may name it (`registry module`): its parameters as the registry writes them (`TypeRow`), read there once, and the spelling of its row and its form (`WrittenType params (Some name) (registry form name)`). |  |
| `builtin typedef` | 681 | A declared built-in type (`builtin typedefs`, `library typedefs`): its row, in the module of who may name it, then one for each constructor, owned by it. |  |
| `builtin part` | 740 | A row that belongs to a built-in type: a constructor or a field, with what its row of the registry writes. | |
| `builtin variant` | 688 | A constructor of a declared built-in type (`CtorRow`), or a member (`MemberRow`), which makes a constructor of its word owned by the union, as a source writes a member (FR-COMP-005 point 4). |  |
| `builtin field` | declare.ridgun | 696 | A field of a built-in record: its word, and the type its row writes. |
| `undeclared ctor` | 700 | The constructors of an undeclared built-in type (`undeclared ctors`), owned by its row: `Tensor _` of the type `Tensor`. | 1.1.68.102, ASSUMPTIONS A106 |
| `builtin prim ctor` | 706 | `True` and `False`: constructors of the primitive type `Bool`. |  |
| `rows of operator` | 712 | The symbol an operator is read by, and the symbol of each of its rows (`rows over`, common/builtins). |  |
| `operand holes` | 719 | n holes. |  |
| `piece slot` | 725 | The slot of a piece of a template: a word; a hole for an operand; a `Pack` for the hole that takes several operands; the hole of kind `Rest`. |
| `registry fn row` | 734 | A built-in function is row k of the registry, its declaration keeping how it takes each operand (`WrittenRow`). A template the registry gives twice is a fault of the registry. |  |
| `row body` | 742 | The body of row k: the operation of its row (`BodyRow`), or a map of a tensor (`BodyMap`, with where it writes and whether on several threads), as its row says how it is carried out. |  |
| `refused expansion` | declare.ridgun | 763 | A constructor or a field `k` that an `expand type` of another module adds to the opaque type `t`: refused (FR-COMP-025 point 3), so no other rule counts it among those of the type. | — |
| `opaque module` | declare.ridgun | 769 | The module of an opaque type, when the type is opaque. | — |
| `ctors of own name` | declare.ridgun | 776 | The constructor of each type that has the name of the type, the first of its rows, by the number of the type. | — |
| `own name noted` | declare.ridgun | 780 | The table with row k, when it is such a constructor and its type has none yet. | — |
| `row slots` | declare.ridgun | 787 | The template a symbol's row writes. | — |
| `program module` | declare.ridgun | 794 | A module of the program by its words: from another module its names are written with its word in front, where no import of the section brings it (FR-COMP-012 point 3). | — |
| `row spelling` | declare.ridgun | 801 | The spelling of a row: its template; a row no name reaches has none, and prints the spelling the registry writes for it (`text_join`). | — |
| `Typed` | declare.ridgun | 808 | A type as its row writes it (3b): its parameters, by their spelling, and for a built-in type the spelling of its row in the registry. Nothing for a row that is no type: each reader says that as an internal error at its place. | — |
| `type of row` | declare.ridgun | 810 | The type a row writes; nothing for a row that is no type or no row, which each reader says as an internal error at its place. | — |
| `typed of` | declare.ridgun | 815 | What a row writes, as a type; each kind of `Written` named. | — |
| `shaped row` | declare.ridgun | 828 | Whether a type row is written with a shape: the form its row holds (`registry form` of 3b). `tensor head` asks it, and so does stage 4 of the type of a constructor (ASSUMPTIONS A106). | — |
| `builtin modules` | declare.ridgun | 836 | The modules every scope ends with: the built-ins of every program and the prelude; in the file of the runtime library, also the built-ins and the modules only the library may name (`RowSeen`). | — |
| `list type of` | declare.ridgun | 841 | The type of lists: a row of the built-ins. | — |
| `option type of` | declare.ridgun | 879 | — |
| `prim of` | declare.ridgun | 844 | — | — |
| `written row name` | declare.ridgun | 851 | The name a row is written with in the registry, the name of its entry in the table of the entries of the runtime and in the lacks of a target: the name of its built-in, else its words. | — |
| `library of sym` | declare.ridgun | 858 | The calls of the library that carry a symbol: for one that is a row of the registry, those of its row, and with fewer operands used than it gives (`lc_left`), those of that name too. | — |
| `calls of body` | declare.ridgun | 863 | The calls of the row a symbol is, or none for a function written in a file. | — |
| `left form` | declare.ridgun | 869 | The call of a row whose value nothing takes, when it is another function. | — |

## What is said while the table is made
`Rows` holds the symbols; what is said of an item goes in the outcome of the function that reads it (`item`), and `rows of files` joins them in the order of the items (`folded along`, common/compose). Until 1.1.68.189 the table had a list of diagnostics, the last first, which the driver turned and joined: every stage that reads the table held it, and one that did not ask lost it. 09 §7: no type another stage reads holds a diagnostic, but for a node of a tree; `ridgunc lint` asks it (K9).

## The row a symbol is carried out by

**Why.** The row of the table of scalar operations and the fold of a symbol are read where the row of its declaration is, once (`row of decl`), by the writer of T and by the lowering.

| Function or type | File | Line | What it does |
|---|---|---|---|
| `scalar of` | declare.ridgun | 286 | The row of the table of scalar operations a symbol is carried out by, and the fold it is, when it is one (06, loops). |
| `reduce of` | declare.ridgun | 291 | — |
| `row of decl` | declare.ridgun | 316 | The registry row a symbol is carried out as, when it is one. |
| `written builtin` | declare.ridgun | 42 | The row of the registry a declaration is written by, when it is one. |
| `written name` | declare.ridgun | 55 | The name of the row a declaration is written by, when it is one. |
| `source function` | declare.ridgun | 62 | Whether a symbol is a function written in a file. A field, a constructor and a row of the registry are none; a symbol with no row is taken for one, so that what rests on the answer is asked of it and not passed over. |
| `row word` | declare.ridgun | 86 | The name of the row a symbol is declared by, when it is one. |
| `is contraction` | declare.ridgun | 94 | Whether a symbol is the product of the algebra of indices, `@`. | — |
| `decl attrs` | declare.ridgun | 75 | — |
| `decl kind is` | declare.ridgun | 80 | — |
| `alias parts` | declare.ridgun | 524 | `type L = m.T`, one member written with its module and nothing more, is a local name of the type `m.T` and of its constructor (FR-COMP-012 point 2): the words of that member, when it is one. |
| `alias declared` | declare.ridgun | 535 | A local alias makes two rows of its module, a type and a constructor, each with the words of what it names: stage 3c finds that type and its constructor of the same name in the scope of the section, and the templates give the word of the alias their symbols (`alias target`), so a name read there reads them. Its key is the key of a type, so a type of that name declared beside it is said (ADR-0031 rule 6). |
| `registry decl` | declare.ridgun | 642 | Row k, in the module of who may name it: a name by its template, the words of its name then a hole for each operand, or a slot for each piece; a form of the grammar has no words, so no template enters the trie and no name reaches it; stage 4 finds it by its key, once. |

**Who may name what the runtime library works with (`section sees`, `registry module`; FINDINGS E822).** The library keeps blocks, regions, queues and the state of agents, and its operations ask nothing: a place of a block is written wherever it is, and the state of an agent is read by whoever asks. That is right only in the order the library uses them, so a program that could name them could write outside its memory. The registry therefore has two parts, the rows of every program and those of the library alone (`registry parts`), each in a module of its own; and the functions of the prelude written over the second part stand under a `module ::` line, in a module the library keeps for itself. A section sees them when its file is the one the compiler holds. The fact comes from where the file was read (`Holder`), so a file of a program named `prelude`, or one that writes the same `module ::` line, sees no more than any other: the module it names is another one.

Not chosen: a list of forbidden names in the checker, which is a second home of the fact and forbids them to a program that declares them with a meaning of its own; to see them from the module named `prelude`, which any file may name itself; a test of the place at each write, which every map would pay for a program that does not exist.
