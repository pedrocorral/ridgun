# src/main/ridgun/lib/driver/adapters/a2.ridgun and oldtree.ridgun: function reference

Source: `driver/adapters/a2.ridgun` (adapter A2, N to the old tree), `driver/adapters/oldtree.ridgun` (the print of the old tree), 1.1.68.106 and 1.1.68.107, 08 step 2 (TASK-0193). Both are deleted at 08 step 3, with the old checker.

## Why
08 step 2 hands N to the old checker and lowering through one adapter, the one function that still knows the spellings they read. A2 reads N, the rows, the signatures of 3d and the text of the files, and writes `RProgram` as the old reader makes it (`graph program placed`): the functions of the program files and the functions of the libraries they reach by symbol, in the order of the rows; then the functions made of lambdas and of matches of a value, in the order they were made; the types of the program files.

The old reader keeps the spelling of every local; N keeps a number. Stage 4 keeps, for each number, the place where the local was bound (`nfn_places`, front/meaning/core), and A2 names it by the word written there: the text is read at an edge, by the adapter, and nowhere in a stage. Why not names in N: N has no name as text (03 §5), and the place is the fact the source holds.

What the old reader made of a form, A2 makes of its node, the shapes read from the old tree of the same source: guards are the guards of a case with the body `()`, `otherwise` a guard of `true`; a lambda and a match of a value are functions `__rg_lambda_N`, the locals taken from around first, numbered in the order they are made; a block is `EBlock`, a setting a let; a tuple taken apart is held by `:tup-` and its first name; `||` lines are `EWhere`; a text with code is `EStrInterp`. Each difference the comparison run finds is classified (an error of the old reader, of the new, or a decided one) before it is repaired.

The print of the old tree writes every node whole and its places apart, so the two trees of one source print the same text when they are the same tree. Pieces are put in front of a list and joined once: the print is linear in the tree.

The old reader spelled a name that two modules declare with its module before it, and A2 gives the same (`old names`): the checker keys every name by its spelling, so two rows of one spelling would be one function to it. A constructor of `Bool` is a value of the old tree, `()` the unit, `-> ()` the value then `()`; a type applied to types is the tuple of its name and them (the checker makes it `TyCon`); a function type of no parameters takes `()`; a lambda of no parameters takes `_`; a tuple parameter of a lifted function has a tuple of type variables; the files come in the order of the graph of imports (`ordered files`), which numbers the lifted functions as the old reader did.

A clause whose whole body is alternatives on its own parameters is the clauses those alternatives are (FR-COMP-038 Alternatives 12): A2 makes the alternatives in their order and gives them to `param clauses` of front/meaning/alternatives, the rule desugar reads, so the two paths take one decision. A constructor given no value is its name (`old ctor value`), as the old tree writes it; a member of a union is the member's type (`old variant`, from `signed_members`); `Maybe T` of the registry is the option type; a type written without its parameters is its word alone (sigs gives a variable with no written name for each, `invented var`); a packed word (`U8`, `Byte`, `U16`, `U32`) keeps its word as the element of a tensor (`old elem`). A mask (`s(+ _)`) is a match stage 4 makes of the one value, a tuple of `_` and of locals no source writes giving those locals; A2 gives it as the old tree's `select` (`old mask`), and one pattern where the function takes several values as the old tree's `seq` (`seq bound`). Two differences are decided, and the comparison (tests/runtime/compare-trees.py) takes them out: `Maybe T` written without parentheses is a group in the old tree and the option type from A2, one type to the checker, the parentheses not a fact of N; and the old reader kept the library functions a word of the program names, A2 those a symbol reaches (the comparison leaves out of the old tree a function A2 does not give that no function both trees give reaches; the lowering drops them by name either way).

Tests: `src/test/ridgun/test compare.ridgun` (golden checks: each form read both ways prints one tree) and the comparison run over the sources of the suites (tests/runtime/run-compare.sh, in the gate).

| Function | File | Line | What it does | Since |
|---|---|---|---|---|
| `Old` | a2.ridgun | 37 | What A2 reads: the rows, the signatures of 3d and the type each part belongs to, the text of each file by its number, the files of the libraries, the rows a text with code is built of. | 1.1.68.106; 1.1.68.107 |
| `Here` | a2.ridgun | 41 | The function in hand: the name of each of its locals by number, the place it is bound at, and the name of each variable of its signature by number (a type written in its body reads them). | 1.1.68.106; 1.1.68.107; 1.1.68.127 |
| `Lifted` | a2.ridgun | 45 | The functions made of lambdas and of matches of a value, the last first, and the number of the next. | 1.1.68.106 |
| `old program of` | a2.ridgun | 57 | The functions of the program's own files and the functions of the libraries they reach, the files in the order the old reader put them (`ordered files`), the functions of a file in the order of the rows; then those made of their lambdas in the order they were made; the types of its own files. After A2, the two passes the old reader runs after its reading of names: the reading by arities (`norm fndef list`: a function of no parameters given as a value is its call) and the fusion that makes the loops of the element-wise expressions (`fuse late fns`; 08 deletes it with A2 at step 3). A2 lifts the lambdas itself, so the lifting of the old normalization is not run; the templates of the names are not given, since they only say a spine A2 never writes. | 1.1.68.106; 1.1.68.107; 1.1.68.127 |
| `ordered files` | a2.ridgun | 78 | The files, each after the files it imports, the imports of a file in the order written, from the prelude and the file of the program (as the old reader ordered them: its lambdas are numbered in that order). The components of the graph of imports, closed in order (common/graph). | 1.1.68.107 |
| `imports of file` | a2.ridgun | 87 | The files a file imports; a file not in the map imports none. | 1.1.68.107 |
| `import targets` | a2.ridgun | 94 | The files the imports name, in the order written; an import of a module of no file (the prelude) names none. | 1.1.68.107 |
| `fns by file` | a2.ridgun | 104 | The functions of each file, the last file first, each file's the last first: in front of `acc` each in order. | 1.1.68.107 |
| `fns of file` | a2.ridgun | 109 | The functions of a file gathered so far, the last first; none for a file not met. | 1.1.68.107 |
| `fn file` | a2.ridgun | 114 | The number of the file of a function. | 1.1.68.107 |
| `file texts` | a2.ridgun | 117 | The text of each file by its number. | 1.1.68.106 |
| `lib files` | a2.ridgun | 121 | Whether each file, by its number, is of a library. | 1.1.68.106 |
| `file number` | a2.ridgun | 125 | The number of a file. | 1.1.68.106 |
| `own fn` | a2.ridgun | 129 | A function of a file of the program, not of a library. | 1.1.68.106 |
| `reached fns` | a2.ridgun | 133 | The functions reached from `todo` by the symbols their bodies call or name, each once. | 1.1.68.106 |
| `callee syms` | a2.ridgun | 142 | The symbols the nodes call or name, onto `acc`. | 1.1.68.106 |
| `callee nums` | a2.ridgun | 149 | The symbols of a callee, onto a list. | 1.1.68.106 |
| `old fns` | a2.ridgun | 153 | The old function of each N function, in order, the lifted ones gathered. | 1.1.68.106; 1.1.68.149: each with its idem marker; 1.1.68.150: each with what is written beside it (`old parts`) |
| `old parts` | a2.ridgun | 163 | A function and what the old tree writes beside it, the last first: an `idem ::` function with its marker, an `arch ::` function as its parts, any other alone. | 1.1.68.150 |
| `idem parts` | a2.ridgun | 170 | An `idem ::` function followed by its marker `f_idemmark_v0 => Int` of value 0 (FR-COMP-035). | 1.1.68.150 |
| `one part` | a2.ridgun | 175 | A function alone. | 1.1.68.150 |
| `arch parts` | a2.ridgun | 184 | An `arch ::` function as the old parser expands it (FR-COMP-034): the portable clauses under its name, the k-th variant under `f_cpuvariant_vk`, then `f_cpuvariant_v0 => Int`, the number of variants; a clause is of the variant whose clause holds its result. | 1.1.68.150 |
| `variant parts` | a2.ridgun | 190 | The functions of the variants, numbered from 1, onto those already made. | 1.1.68.150 |
| `variant def` | a2.ridgun | 197 | The function of the k-th variant: its name, and each body led by the form of its processor (`FCpuVariant on "" by`). | 1.1.68.150 |
| `led case` | a2.ridgun | 200 | A clause whose body is led by a statement. | 1.1.68.150 |
| `arms kept` | a2.ridgun | 205 | The match of the parameters with the arms a test takes. | 1.1.68.150 |
| `clause in` | a2.ridgun | 210 | Whether the clause written at a span holds the result of an arm. | 1.1.68.150 |
| `old fn` | a2.ridgun | 161 | A function: its name, the types of its signature, a case for each arm of the match of its parameters. | 1.1.68.106 |
| `old body cases` | a2.ridgun | 222 | The cases of a function body: an arm each of its match; a body that is no match is one case of no pattern. | 1.1.68.106 |
| `param arm cases` | a2.ridgun | 233 | The clauses of a function: a clause whose whole body is alternatives on its own parameters is the clauses those alternatives are (FR-COMP-038 Alternatives 12, read by `param clauses`, the rule desugar reads); any other, one clause. | 1.1.68.107 |
| `param alternatives of` | a2.ridgun | 244 | The alternatives of the clause, made in their order, given to the rule; nothing when the clause is not of that shape (alternatives on a tuple: two values or more, as stage 4 spreads them) or the rule keeps the alternatives (the work made is then left: it is pure). | 1.1.68.107 |
| `param word` | a2.ridgun | 255 | A parameter as the rule reads it: its name, `_`, or "" for any other pattern. | 1.1.68.107 |
| `elem of` | a2.ridgun | 261 | An element of the tuple as the rule reads it: a local by its name; any other, no name. | 1.1.68.107 |
| `old alts` | a2.ridgun | 267 | The alternatives as the old tree holds them: a tuple pattern each, the condition (`True` when none), the result. | 1.1.68.107 |
| `seq bound` | a2.ridgun | 278 | One pattern where the function takes several values binds them all as one sequence (docs/lang/spec.md, seq binding): the old tree's `seq`. | 1.1.68.107 |
| `local names` | a2.ridgun | 289 | The name of each local: the word written at the place it is bound, spelled as every name of the old tree (`key of written`: a `_` of a word is `__U__`); a local stage 4 made where no name is written (a place of a mask) takes a name no source can write. | 1.1.68.106; 1.1.68.107 |
| `written local` | a2.ridgun | 297 | The word written at the place of a local into the map, when it is a name. | 1.1.68.126 |
| `kept spelling` | a2.ridgun | 308 | A name `<a>_<subs>` that a binding of one name gives (`a_i = 5`, `mut a_i = 5`, `5 -> a_i`) keeps its spelling when `<a>` is a function or a local bound before it, as the old reader keeps it (`bind spelling`), so that its checker says that the binding gives a name where the elements of a tensor `a` look written (FR-COMP-031 point 16: such a name is a name of its own only when no tensor `a` is in scope); a parameter and any other name is spelled `key of written`. | 1.1.68.126 |
| `let bound` | a2.ridgun | 314 | The locals a binding of one name gives, onto `acc`. | 1.1.68.126 |
| `let named` | a2.ridgun | 318 | A node that binds one name: `let` of a name, `mut`. | 1.1.68.126 |
| `bound before` | a2.ridgun | 324 | Whether a local of the word `b` is bound at a place before the local `k`. | 1.1.68.126 |
| `placed before` | a2.ridgun | 328 | Whether the place of the local `j` is before the place of the local `k`. | 1.1.68.126 |
| `fn words` | a2.ridgun | 335 | The words of the functions, each as the old reader spells it before its module (`old decl name`). | 1.1.68.126 |
| `fn word` | a2.ridgun | 339 | The word of a row into the set when the row is a function. | 1.1.68.126 |
| `has letter` | a2.ridgun | 346 | A word is a name when it has a letter: `_` alone is the wildcard, and the places of a mask hold `_`, `+` or nothing. | 1.1.68.107 |
| `word end` | a2.ridgun | 352 | Where the word that starts at a place ends. | 1.1.68.106 |
| `is word char` | a2.ridgun | 358 | A letter, a digit or `_`. | 1.1.68.106 |
| `local name` | a2.ridgun | 361 | The name of a local by its number. | 1.1.68.106 |
| `old fn name` | a2.ridgun | 370 | A function of a source by the words of its template joined with `_`, a `_` of a word written `__U__` (`key of written`); a row of the registry by its spelling; a constructor or a field by its word. The name of a row in the old tree (`old names`). | 1.1.68.106; 1.1.68.107 |
| `Owners` | a2.ridgun | 378 | Who declares a name of one kind: one module, by its key, or several. | 1.1.68.107 |
| `old names` | a2.ridgun | 385 | The name the old reader gave each row (resolve, `canon scoped name`): its words; a function, a type or a field that two modules declare, its module before it (`__app__` for the root); a constructor that two modules declare, its type before it; a function of the prelude that a function of another module shadows, `prelude.` before it; the constructor of a record, the name of its type. The kinds are counted apart; `main`, the prelude and the registry share no name. | 1.1.68.107 |
| `fold rows` | a2.ridgun | 394 | `f` given each row number from `k` to `n` - 1, in order. | 1.1.68.107 |
| `name class` | a2.ridgun | 401 | The class of a row in the count of shared names, and its module; nothing for a row no module of the program writes. | 1.1.68.107 |
| `module key of` | a2.ridgun | 414 | The key of a module in the old tree: "" for the root, else its words. | 1.1.68.107 |
| `name owner` | a2.ridgun | 423 | A constructor that is a member of a union (FR-COMP-005 point 4) names that member's type and declares no word of its own: it is not counted. | 1.1.68.107 |
| `owned by` | a2.ridgun | 430 | One more module declaring a name: the same module leaves it; another makes it shared. | 1.1.68.107 |
| `plain name` | a2.ridgun | 437 | The name of every row but a constructor shared by two modules. | 1.1.68.107 |
| `ctor name` | a2.ridgun | 452 | A constructor two declare, two modules or the registry and a module: the name of its type before it, for the one of the registry only that one (FR-COMP-045 point 7: `Result.Ok` beside a module's own `Ok`); the constructor of a record: the name of its type. | 1.1.68.107 |
| `ctor shared` | a2.ridgun | 464 | Whether another declares the word of a constructor: a second module, or a module when the constructor is the registry's. | 1.1.68.124 |
| `old decl name` | a2.ridgun | 470 | A row by its spelling: the registry its own, a source the words of its template joined by `key of written`. | 1.1.68.106 |
| `old signature` | a2.ridgun | 478 | The types of a signature, the rest a variadic last; none when 3d gave the row none. | 1.1.68.106 |
| `signature vars` | a2.ridgun | 488 | The names of the variables of a signature by number; none for a row 3d gave no signature. | 1.1.68.127 |
| `rest types` | a2.ridgun | 493 | The type of the parameter that takes the rest, as the variadic last parameter of the old tree. | 1.1.68.106 |
| `var names` | a2.ridgun | 497 | The names of the variables of a signature, by number. | 1.1.68.106 |
| `vars by number` | a2.ridgun | 500 | One variable into the map by its number. | 1.1.68.106 |
| `old type` | a2.ridgun | 505 | A type as the old reading gives it: a word of a type by `decl type word` (a built-in its meaning, any other a word), applied to its parameters; a variable by the name the signature gives it. | 1.1.68.106 |
| `old applied` | a2.ridgun | 523 | A type applied to its types: a type of the registry by its word, as the old reader reads a written type; a type of the program by its name (the old reader reads every name a program declares as its own, `Bool` of a program too: ADR-0033 rule 2, the built-ins are the last tier). | 1.1.68.106; 1.1.68.107 |
| `old dim` | a2.ridgun | 534 | A size of a tensor type as the old tree writes it: a number or a name. | 1.1.68.106 |
| `invented var` | a2.ridgun | 541 | A variable the signature does not write: sigs gives one for each parameter of a type written without them, which the old reading leaves as the word of the type alone, and for the element of `Tensor` written alone, an element the old reading does not know (`?`). | 1.1.68.107; 1.1.68.127 |
| `old elem` | a2.ridgun | 547 | The element of a tensor: a packed word (`U8`, `Byte`, `U16`, `U32`) keeps its own word there (`decl elem word`), as the old reading gives it; any other type as everywhere. | 1.1.68.107 |
| `var name` | a2.ridgun | 555 | The name of a variable; one the signature does not name gets `__rg_var_k`. | 1.1.68.106 |
| `old types` | a2.ridgun | 566 | The types of the program's own files, in the order of their rows: the constructors of each, a record its fields. | 1.1.68.106; 1.1.68.149: the files in the order of their functions (`ordered files`) |
| `pair file` | a2.ridgun | 572 | The file of a type. | 1.1.68.149 |
| `pair def` | a2.ridgun | 575 | The type of a pair of its file and its definition. | 1.1.68.149 |
| `owned parts` | a2.ridgun | 580 | The parts of each type, its constructors and fields, by the number of the type, the last first: each part where 3d found its owner (the type of its declaration, or the type `expand type` names). | 1.1.68.106; 1.1.68.107 |
| `parts so far` | a2.ridgun | 588 | The parts of a type gathered so far; none for a type that has none. | 1.1.68.107 |
| `own types` | a2.ridgun | 594 | The types of the program's files, each with its parts in the order of the rows. | 1.1.68.106; 1.1.68.107; 1.1.68.149: each with its file |
| `own decl` | a2.ridgun | 601 | A row of a file of the program, not of a library. | 1.1.68.106 |
| `old typedef` | a2.ridgun | 606 | A type of the program as the old tree declares it, its parameters as the old reading letters them (`params lettered`). | 1.1.68.106; 1.1.68.107 |
| `type params` | a2.ridgun | 609 | The parameters a type writes. | 1.1.68.106 |
| `old variants` | a2.ridgun | 616 | The variants of a type: each constructor that is not the one of a record, with the types of its parts. | 1.1.68.106; 1.1.68.107 |
| `old variant` | a2.ridgun | 628 | A constructor that is a member of the union (FR-COMP-005 point 4) is that member's type, but a member that is a primitive type is the constructor of that name with one value of the type, the form the old tree holds (`norm variant args` of the old parser); any other, its name and the types it holds. | 1.1.68.107; 1.1.68.138 |
| `old fields` | a2.ridgun | 635 | The fields of a type: each field part, of the type its signature gives. | 1.1.68.106; 1.1.68.107 |
| `old field part` | a2.ridgun | 638 | A field of a type, onto the fields gathered: its name and the type its signature gives. | 1.1.68.107 |
| `is record ctor` | a2.ridgun | 645 | A constructor of a record. | 1.1.68.106 |
| `old cases` | a2.ridgun | 654 | A case for each arm, the locals taken from around first (`caps`): a condition is the one guard of the case, an arm whose result is guards (a match of nothing) gives them as the guards of the case. | 1.1.68.106 |
| `old case` | a2.ridgun | 660 | One case: the locals taken from around as names, the patterns of the arm; a condition one guard and the body `()`; an arm whose result is guards those guards and `()`. | 1.1.68.106 |
| `old cond` | a2.ridgun | 668 | The condition of an option, `true` when it has none. | 1.1.68.107 |
| `old guards` | a2.ridgun | 672 | The guards of a match of nothing. | 1.1.68.106 |
| `old guard` | a2.ridgun | 679 | A guard: its condition, `true` for an arm with none, and its result. | 1.1.68.106 |
| `old pat` | a2.ridgun | 690 | A pattern of N as a pattern of the old tree, a local by its name. | 1.1.68.106 |
| `shape pat` | a2.ridgun | 710 | A shape pattern as the old reading gives it: the tensor always named, by the name written for it or by a name of its element type no source can write (`name tensor pat binder`), its rank the number of dimensions written, then a pattern for each. | 1.1.68.107 |
| `elem spelling` | a2.ridgun | 714 | The word of the row of the type of the elements of a shape pattern. | 1.1.68.107 |
| `old ctor pat` | a2.ridgun | 721 | A constructor in a pattern: one of `Bool` a value, as the old tree writes it. | 1.1.68.107 |
| `callee name` | a2.ridgun | 725 | The name of a callee; of several, the first (stage 5 chooses, the old reader chose by its own rule: the comparison says where they differ). | 1.1.68.106 |
| `old expr` | a2.ridgun | 732 | A node of N as an expression of the old tree. | 1.1.68.106 |
| `old literal` | a2.ridgun | 777 | A literal. | 1.1.68.106 |
| `old exprs` | a2.ridgun | 783 | Several nodes, in order. | 1.1.68.106 |
| `items made` | a2.ridgun | 790 | What `old exprs` gives, its list made a node. | 1.1.68.106 |
| `old apply` | a2.ridgun | 796 | A value applied to operands, as the old reading gives it (`norm pipe step`): a function, declared or a lambda made a function, is called, a lambda with captures by `lifted call`; a local, and any other value, is applied (`FChain`, ADR-0031 rule 1). | 1.1.68.107 |
| `applied head` | a2.ridgun | 803 | The node applied: a symbol by its name, which `applied value` calls; any other node as a value. | 1.1.68.127 |
| `ctor given` | a2.ridgun | 811 | A symbol given as a value: a constructor with fields is the function of its fields, a lambda the old reading makes (`ctor lambda`) and lifts as any other, numbered in its turn; any other symbol by its name. | 1.1.68.127 |
| `ctor field total` | a2.ridgun | 817 | The number of fields of a constructor, by its signature; none for any other symbol. | 1.1.68.127 |
| `ctor lifted` | a2.ridgun | 824 | The lambda of a constructor of `n` fields, lifted: its fields as parameters, its call as value. | 1.1.68.127 |
| `applied value` | a2.ridgun | 834 | The old form of an application, by the kind of the node applied and its old form. | 1.1.68.107 |
| `form made` | a2.ridgun | 840 | What `old exprs` gives, made a form of the old tree. | 1.1.68.106 |
| `field name` | a2.ridgun | 843 | The name of a field. | 1.1.68.106 |
| `old call` | a2.ridgun | 850 | A call by the row it calls: an operator of the registry its node of the old tree, the text of a value its value, the join of a text `EStrInterp`, `echo` `EEcho`; any other a call by its name. | 1.1.68.106 |
| `old ctor value` | a2.ridgun | 869 | A constructor given no value is its name, as the old reading writes it; given values, a call. | 1.1.68.107 |
| `old not` | a2.ridgun | 878 | `not` of one operand. | 1.1.68.106 |
| `old out` | a2.ridgun | 874 | `"text" out` of one operand: the old tree's `EOut`. | 1.1.68.147 |
| `old binop` | a2.ridgun | 813 | An operator between two values as the old reading of names joined them (`rd combine`): `@` by `make matmul or einsum`, any other by `make add or hadamard` (reads of elements fused). | 1.1.68.106; 1.1.68.107 |
| `old cons` | a2.ridgun | 890 | `a : xs`, a list of the head `a` and the rest `xs`, as the old reading writes it (`head joined`). | 1.1.68.107 |
| `text value` | a2.ridgun | 895 | A part of a text: the text of a value is that value, as `EStrInterp` takes it. | 1.1.68.106 |
| `RowForm` | a2.ridgun | 902 | What a call is in the old tree: `true` and `false` are values there; `a : xs` a join of lists; a form written with the agent first (`ask ag m`, `AsPrefix`) the operation of its word, the message first. | 1.1.68.106; 1.1.68.107; 1.1.68.143 |
| `row form` | a2.ridgun | 904 | What a call is in the old tree, by the row it calls: the join of a text by its row (`FormSyms`), any other by its declaration. | 1.1.68.106 |
| `decl form` | a2.ridgun | 917 | A row by its spelling, as the old reader reads a call (`mark binop`): a row of the registry by the spelling of the registry; a row of a source by its name, an operator only where its template is one (`op :: Complex + Complex`), so that a function a program names like an operator or a form of the grammar (`fn :: shr Int Int`) is called. The rows a name reads among (`CallAmong`) share its spelling: the first gives the form. | 1.1.68.106; 1.1.68.107; 1.1.68.148 |
| `ctor form` | a2.ridgun | 926 | A constructor is called as a constructor (`old ctor value`), by the name the old tree gives it: one of the registry beside one of the program of its word with its type (`Timeout.Timeout`). | 1.1.68.107; 1.1.68.148 |
| `spelled form` | a2.ridgun | 932 | A row of the registry by its spelling: an operator of the old reader its operator. | 1.1.68.106 |
| `spelled call` | a2.ridgun | 937 | `echo`, `out` and `not` by their spelling; any other a call by it. | 1.1.68.106; 1.1.68.147; 1.1.68.151: the row of an instruction of the processor is the form of that instruction (`AsInstruction`, FR-COMP-034 point 11) |
| `old prefix call` | a2.ridgun | 953 | `ask <agent> <msg...>` (FR-COMP-009 point 2) as the old reading gives it: the operation of the word with the message, one value or the tuple of several, then the agent; with no message a call of the word. | 1.1.68.143 |
| `old binop of` | a2.ridgun | 958 | The operators of the old reader by spelling (as `mark binop` of the old parser, which step 2 deletes). | 1.1.68.106 |
| `old record` | a2.ridgun | 986 | A record built by its fields: a call of its constructor with the values in the order of its fields as written. | 1.1.68.106 |
| `old update` | a2.ridgun | 990 | `r with f = v`: the record, then each field as a text and its value. | 1.1.68.106 |
| `update parts` | a2.ridgun | 996 | The fields of an update, each its name as a text and its value. | 1.1.68.106 |
| `old width` | a2.ridgun | 1005 | A value at a width, as the old reader joins `as` and the word after it at the level of the products (`fuse as node`). It reads `as` so only before a word `fuse width digit` knows: any other type is not given to the old tree. | 1.1.68.128 |
| `width word` | a2.ridgun | 1011 | The word of a type of the registry that the old reader takes after `as`. | 1.1.68.128 |
| `widened` | a2.ridgun | 1020 | The old form of a value at a width, or what is not given to the old tree. | 1.1.68.128 |
| `old scope` | a2.ridgun | 1024 | `with timeout` and `with region`; the size of a region is a number written, else an error node. | 1.1.68.106 |
| `old par` | a2.ridgun | 1037 | `//` lines: the tuple of their values when the rest is that tuple, the lines in their order (the old tree's `//` lines without names); else the rest, a block, with the value of each line given to its name, the lines in the order of their data (`wheres by dependencies`). | 1.1.68.106; 1.1.68.107 |
| `lines given` | a2.ridgun | 1048 | Whether a value is the tuple of the locals the lines bind, in their order. | 1.1.68.107 |
| `bound in order` | a2.ridgun | 1053 | Whether each value is the local its line binds, line by line. | 1.1.68.107 |
| `old binds` | a2.ridgun | 1058 | The lines of `//`, each its value and the name it binds. | 1.1.68.106 |
| `bind name` | a2.ridgun | 1064 | The name a pattern of a line binds. | 1.1.68.106 |
| `old tensor` | a2.ridgun | 1070 | A tensor made: of a written type, the type of its elements and its sizes, as the old reading makes it (`typed tensor made`); a literal, its parts. | 1.1.68.106; 1.1.68.107 |
| `rows nested` | a2.ridgun | 1078 | The values of a literal as the old reader kept them, as written: for a literal of several axes a list for each item of the first axis, nested as the axes after it (`[[1, 2], [3, 4]]`); stage 4 gives them in one row with the size of each axis. | 1.1.68.107 |
| `chunked` | a2.ridgun | 1083 | The items in lists of `d`, in their order. | 1.1.68.107 |
| `old read` | a2.ridgun | 1090 | A tensor read along its axes as the old reader wrote it, before its loops were made (`fuse late fns` makes them, `old program of`): an index on each axis, `EIndex`; a letter on each axis, the name the old reader gave the read (`subscript name`); a row or a column at an index, its form. | 1.1.68.106; 1.1.68.107 |
| `read shaped` | a2.ridgun | 1098 | A read by the way its axes are taken: indices, letters, or a row or a column. With letters, a local or a function of no parameters (`seed_i`) is spelled by its name, as the old reading spells both (`one letter read at`). | 1.1.68.125; 1.1.68.127 |
| `old write` | a2.ridgun | 1107 | A tensor written along its axes, a local by its name: at an index on each axis, `EIndexAssign`; with a letter on each axis, the write of every element (`FInto`); a row or a column, its form. | 1.1.68.106; 1.1.68.107 |
| `write shaped` | a2.ridgun | 1114 | A write by the way its axes are taken: indices, letters, or a row or a column. | 1.1.68.125 |
| `axes lettered` | a2.ridgun | 1122 | The letters of a read or a write with a letter on each axis (`a_ij`), in their order; nothing when an axis is taken another way. | 1.1.68.107; 1.1.68.150: the letter of an axis is the letter of its code |
| `subscript name` | a2.ridgun | 1132 | The name the old reader gave a read of elements: for one letter the spelling of the reading of names (`one letter spelled`), for more the name written (`a_ij`), as the old fusion reads them (`one letter sub`, `is subscript ident`). | 1.1.68.107; 1.1.68.126; 1.1.68.152: the name written whenever the old reader keeps it (`is subscript ident`: `V_p`), the spelling of one letter only else |
| `TensorLine` | a2.ridgun | 1139 | A row or a column of a matrix at an index (`m_(r,)`, `m_(,c)`). | 1.1.68.107 |
| `line at` | a2.ridgun | 1142 | The row or the column a read or a write takes, when it takes one. | 1.1.68.125 |
| `line index` | a2.ridgun | 1148 | The index of the row or of the column. | 1.1.68.125 |
| `line read` | a2.ridgun | 1153 | The form that reads a row or a column. | 1.1.68.125 |
| `line write` | a2.ridgun | 1158 | The form that writes a row or a column. | 1.1.68.125 |
| `axis values` | a2.ridgun | 1163 | The index of each axis, when every axis is taken at one. | 1.1.68.106 |
| `old block` | a2.ridgun | 1171 | Lets, settings and values not used, one statement each, then the last value. | 1.1.68.106 |
| `rest of block` | a2.ridgun | 1217 | The statements after a write at `wat`: a write that ends its block ends it in the old tree, which holds the write as the last value of the block, a value of type `()`. Stage 4 gives that `()` at the place of the block, which starts before the write ends; a `()` the source writes after the write stands after it, and stays. | 1.1.68.126 |
| `unit node` | a2.ridgun | 1223 | The value `()`, a tuple of no items. | 1.1.68.126 |
| `tuple name` | a2.ridgun | 1231 | The value given to the names of a tuple is held by `:tup-` and the first name; each name its item, the last first; `_` takes none. | 1.1.68.106; 1.1.68.107; 1.1.68.149: the first name as written (`:tup-next_ty`) |
| `tuple items` | a2.ridgun | 1238 | A statement `mut` for each name of a tuple taken apart: its item. | 1.1.68.106 |
| `places only` | a2.ridgun | 1246 | Whether every name of a tuple is a place of a tensor (`t_(2), u_(0) = two 4`): stage 4 binds a local at the place and writes it there after the binding, the items in order. A name the source writes is bound at its own place, never at the place of a write. | 1.1.68.124 |
| `first tensor` | a2.ridgun | 1254 | The tensor of the first write after a binding: the old reader names the value held by it. | 1.1.68.124 |
| `old places` | a2.ridgun | 1260 | The writes of the places of a tuple, the last first: each place takes its item of the value held by `t`; then what follows them. | 1.1.68.124 |
| `write stmt` | a2.ridgun | 1268 | A tensor written as a statement of a block. | 1.1.68.106 |
| `old lambda` | a2.ridgun | 1277 | A lambda made a function of its own: the locals it takes from around it, then its parameters (a lambda of none takes one value it does not read); the value is the function given those locals, or its name when it takes none. | 1.1.68.106; 1.1.68.107 |
| `param letters` | a2.ridgun | 1292 | The type of each parameter of a lifted lambda: a variable, a tuple of one for each element for a tuple pattern; and the number of the next variable. | 1.1.68.107 |
| `old mask` | a2.ridgun | 1301 | A mask (`s(+ _)`, `-> (+ _ _ +)`): stage 4 makes it a match of the one value, whose one arm takes a tuple of `_` and of locals no source writes and gives those locals in order; the old tree's `select`, a `+` for each place kept and a `_` for each left. | 1.1.68.107; 1.1.68.150: a selector out of order by the numbers of its places |
| `place of local` | a2.ridgun | 1309 | The place of the part of a tuple pattern that binds a local; -1 when none does. | 1.1.68.150 |
| `made locals` | a2.ridgun | 1318 | The locals of a tuple pattern in order, when each part is `_` or a local stage 4 made where no word is written. | 1.1.68.107 |
| `given locals` | a2.ridgun | 1327 | The locals a result gives: one local, or a tuple of locals. | 1.1.68.107 |
| `values given` | a2.ridgun | 1333 | The locals values are, in order; a value that is not a local ends them. | 1.1.68.107 |
| `alternatives taken` | a2.ridgun | 1341 | Alternatives in parentheses (`(/ p => r ...)`): stage 4 makes them a lambda of locals no source writes whose body is the match of those locals in order; the old tree holds them as one function, the alternatives its clauses. A lambda whose parameters are written is a lambda. | 1.1.68.107 |
| `local of var` | a2.ridgun | 1348 | One more local onto those a tuple gives so far; a part that is not a local ends them. | 1.1.68.107 |
| `mask mark` | a2.ridgun | 1353 | The mark of a place of a mask: `_` left, `+` kept. | 1.1.68.107 |
| `old match` | a2.ridgun | 1360 | A match of values made a function of its own, called with the locals it takes and the values. | 1.1.68.106; 1.1.68.148: the values first, so their lambdas are numbered before the function of the match |
| `old alternatives` | a2.ridgun | 1369 | Alternatives in parentheses made a function of its own: its value is the function given the locals it takes, or its name when it takes none. | 1.1.68.107 |
| `match lifted` | a2.ridgun | 1376 | The function of the arms of a match: the locals it takes, then k values, a clause for each arm. | 1.1.68.107 |
| `values named` | a2.ridgun | 1385 | The call of a match made a function: the values are made first, in their order, then the locals taken are read; with locals taken, the values go through names of their own. | 1.1.68.107 |
| `value lets` | a2.ridgun | 1392 | A let of each value to `:val:` the function and its position, and a reference to each. | 1.1.68.107 |
| `taken` | a2.ridgun | 1398 | A lifted function as a value: its name, or given the locals it takes. | 1.1.68.106 |
| `var letters` | a2.ridgun | 1402 | The type variables `A`, `B`, … of a lifted function. | 1.1.68.106 |
| `letter of` | a2.ridgun | 1407 | The letter of a type variable, by its number. | 1.1.68.106 |
| `free names` | a2.ridgun | 1411 | The locals a node uses that it does not bind, by name, in the order of their first use. | 1.1.68.106 |
| `used in` | a2.ridgun | 1417 | The locals a node uses, in the order of first use. | 1.1.68.106 |
| `used walk` | a2.ridgun | 1420 | The walk of `used in`. | 1.1.68.106 |
| `bound in` | a2.ridgun | 1335 | The locals bound inside a node: by its patterns and by `mut`. | 1.1.68.106 |
| `arm binds` | a2.ridgun | 1437 | The locals an arm binds. | 1.1.68.106 |
| `pat binds` | a2.ridgun | 1441 | The locals a pattern binds. | 1.1.68.106 |
| `tree text` | oldtree.ridgun | 17 | The text of a program: its functions in their order, its types, then its faults; one line each. The pieces are put in front of a list and joined once, so the print is linear in the tree. | 1.1.68.106 |
| `tree fn` | oldtree.ridgun | 24 | A function: its name, the types of its parameters and result, then its cases. | 1.1.68.106 |
| `tree case` | oldtree.ridgun | 29 | A case: its patterns, its guards, its body. | 1.1.68.106 |
| `tree guard` | oldtree.ridgun | 35 | A guard: its condition and its result. | 1.1.68.106 |
| `tree typedef` | oldtree.ridgun | 38 | A type: its parameters, its variants, its fields. | 1.1.68.106 |
| `tree variant` | oldtree.ridgun | 43 | A variant: its constructor and the types of its parts, or a member type. | 1.1.68.106 |
| `tree field` | oldtree.ridgun | 47 | A field and its type, `mut` when it is. | 1.1.68.106 |
| `tree error` | oldtree.ridgun | 51 | A fault of the program. | 1.1.68.106 |
| `tree err kind` | oldtree.ridgun | 54 | The kind of a fault. | 1.1.68.106 |
| `tree type` | oldtree.ridgun | 61 | A type, whole: a fault with its text, `one of` with every type. | 1.1.68.106 |
| `tree pat` | oldtree.ridgun | 81 | A pattern, whole, the tokens of its place left out. | 1.1.68.106 |
| `tree pats` | oldtree.ridgun | 99 | Patterns told apart by spaces. | 1.1.68.106 |
| `tree expr` | oldtree.ridgun | 107 | An expression in front of `acc`: a leaf its text, a node `(head kid kid …)`. A block of one value is that value: the old reader keeps a body written on a line of its own as a block of one statement, N keeps the value, and the checker and the lowering read the two alike. | 1.1.68.106; 1.1.68.107 |
| `tree node` | oldtree.ridgun | 145 | `(head kid kid …)`. | 1.1.68.106 |
| `tree stmt` | oldtree.ridgun | 148 | A statement of a block. | 1.1.68.106 |
| `tree where` | oldtree.ridgun | 154 | A binding of `//` lines: its name, its indices, its value. | 1.1.68.106 |
| `tree alt` | oldtree.ridgun | 157 | An alternative: its pattern, condition and result. | 1.1.68.106 |
| `tree binop` | oldtree.ridgun | 160 | The spelling of an operator. | 1.1.68.106 |
| `tree form` | oldtree.ridgun | 187 | The kind of a form and what it holds. | 1.1.68.106 |
| `tree flag` | oldtree.ridgun | 229 | Whether a map is made in place. | 1.1.68.106 |
| `text as written` | oldtree.ridgun | 236 | A text as its literal writes it: a line break, a carriage return, a tab, a double quote and a backslash each a backslash and a letter, so a row of the tree stays one line. The runs between them are copied whole and joined once. | 1.1.68.138 |
| `written pieces` | oldtree.ridgun | 239 | The runs of a text and the escapes between them, in their order. | 1.1.68.138 |
| `written escape` | oldtree.ridgun | 246 | The escape of one byte, or nothing for a byte written as it is. | 1.1.68.138 |
