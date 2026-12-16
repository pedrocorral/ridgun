# src/main/ridgun/lib/driver/adapters/a2.ridgun and oldtree.ridgun: function reference

Source: `driver/adapters/a2.ridgun` (adapter A2, N to the old tree), `driver/adapters/oldtree.ridgun` (the print of the old tree), 1.1.68.106, 08 step 2 (TASK-0193). Both are deleted at 08 step 3, with the old checker.

## Why
08 step 2 hands N to the old checker and lowering through one adapter, the one function that still knows the spellings they read. A2 reads N, the rows, the signatures of 3d and the text of the files, and writes `RProgram` as the old reader makes it (`graph program placed`): the functions of the program files and the functions of the libraries they reach by symbol, in the order of the rows; then the functions made of lambdas and of matches of a value, in the order they were made; the types of the program files.

The old reader keeps the spelling of every local; N keeps a number. Stage 4 keeps, for each number, the place where the local was bound (`nfn_places`, front/meaning/core), and A2 names it by the word written there: the text is read at an edge, by the adapter, and nowhere in a stage. Why not names in N: N has no name as text (03 §5), and the place is the fact the source holds.

What the old reader made of a form, A2 makes of its node, the shapes read from the old tree of the same source: guards are the guards of a case with the body `()`, `otherwise` a guard of `true`; a lambda and a match of a value are functions `__rg_lambda_N`, the locals taken from around first, numbered in the order they are made; a block is `EBlock`, a setting a let; a tuple taken apart is held by `:tup-` and its first name; `||` lines are `EWhere`; a text with code is `EStrInterp`. Each difference the comparison run finds is classified (an error of the old reader, of the new, or a decided one) before it is repaired.

The print of the old tree writes every node whole and its places apart, so the two trees of one source print the same text when they are the same tree. Pieces are put in front of a list and joined once: the print is linear in the tree.

Tests: `src/test/ridgun/test compare.ridgun` (golden checks: each form read both ways prints one tree) and the comparison run over the sources of the suites.

| Function | File | Line | What it does | Since |
|---|---|---|---|---|
| `Old` | a2.ridgun | 31 | What A2 reads: the rows, the signatures of 3d, the text of each file by its number, the files of the libraries, the rows a text with code is built of. | 1.1.68.106 |
| `Here` | a2.ridgun | 34 | The function in hand: the name of each of its locals by number. | 1.1.68.106 |
| `Lifted` | a2.ridgun | 38 | The functions made of lambdas and of matches of a value, the last first, and the number of the next. | 1.1.68.106 |
| `old program of` | a2.ridgun | 45 | The functions of the program's own files and the functions of the libraries they reach, in the order of the rows, then those made of their lambdas in the order they were made; the types of its own files. | 1.1.68.106 |
| `file texts` | a2.ridgun | 55 | The text of each file by its number. | 1.1.68.106 |
| `lib files` | a2.ridgun | 59 | Whether each file, by its number, is of a library. | 1.1.68.106 |
| `file number` | a2.ridgun | 63 | The number of a file. | 1.1.68.106 |
| `own fn` | a2.ridgun | 67 | A function of a file of the program, not of a library. | 1.1.68.106 |
| `reached fns` | a2.ridgun | 71 | The functions reached from `todo` by the symbols their bodies call or name, each once. | 1.1.68.106 |
| `callee syms` | a2.ridgun | 80 | The symbols the nodes call or name, onto `acc`. | 1.1.68.106 |
| `callee nums` | a2.ridgun | 87 | The symbols of a callee, onto a list. | 1.1.68.106 |
| `old fns` | a2.ridgun | 91 | The old function of each N function, in order, the lifted ones gathered. | 1.1.68.106 |
| `old fn` | a2.ridgun | 99 | A function: its name, the types of its signature, a case for each arm of the match of its parameters. | 1.1.68.106 |
| `old body cases` | a2.ridgun | 106 | The cases of a function body: an arm each of its match; a body that is no match is one case of no pattern. | 1.1.68.106 |
| `local names` | a2.ridgun | 116 | The name of each local: the word written at the place it is bound; a local stage 4 made where no word is written takes a name no source can write. | 1.1.68.106 |
| `names of places` | a2.ridgun | 121 | The name of one local into the map, from its place. | 1.1.68.106 |
| `local word` | a2.ridgun | 124 | The word written at the place of a local; a local stage 4 made where no word is written gets `__rg_local_k`, which no source can write. | 1.1.68.106 |
| `word end` | a2.ridgun | 130 | Where the word that starts at a place ends. | 1.1.68.106 |
| `is word char` | a2.ridgun | 136 | A letter, a digit or `_`. | 1.1.68.106 |
| `local name` | a2.ridgun | 139 | The name of a local by its number. | 1.1.68.106 |
| `old fn name` | a2.ridgun | 147 | A function of a source by the words of its template joined with `_`, a `_` of a word written `__U__` (`key of written`); a row of the registry by its spelling; a constructor or a field by its word. | 1.1.68.106 |
| `old decl name` | a2.ridgun | 152 | A row by its spelling: the registry its own, a source the words of its template joined by `key of written`. | 1.1.68.106 |
| `template words` | a2.ridgun | 157 | The words of a template, the holes and the rest left out. | 1.1.68.106 |
| `sym number` | a2.ridgun | 163 | The number of a symbol. | 1.1.68.106 |
| `old signature` | a2.ridgun | 169 | The types of a signature, the rest a variadic last; none when 3d gave the row none. | 1.1.68.106 |
| `rest types` | a2.ridgun | 178 | The type of the parameter that takes the rest, as the variadic last parameter of the old tree. | 1.1.68.106 |
| `var names` | a2.ridgun | 182 | The names of the variables of a signature, by number. | 1.1.68.106 |
| `vars by number` | a2.ridgun | 185 | One variable into the map by its number. | 1.1.68.106 |
| `old type` | a2.ridgun | 190 | A type as the old reading gives it: a word of a type by `decl type word` (a built-in its meaning, any other a word), applied to its parameters; a variable by the name the signature gives it. | 1.1.68.106 |
| `old applied` | a2.ridgun | 200 | A type row applied to its parameters: a list `TyList`, a word alone by `decl type word`, applied `TyCon`. | 1.1.68.106 |
| `old dim` | a2.ridgun | 209 | A size of a tensor type as the old tree writes it: a number or a name. | 1.1.68.106 |
| `var name` | a2.ridgun | 213 | The name of a variable; one the signature does not name gets `__rg_var_k`. | 1.1.68.106 |
| `old types` | a2.ridgun | 222 | The types of the program's own files, in the order of their rows: the constructors of each, a record its fields. | 1.1.68.106 |
| `owned parts` | a2.ridgun | 228 | The constructors of each type, by the number of the type, in the order of the rows. | 1.1.68.106 |
| `owned part` | a2.ridgun | 233 | A constructor into the list of its type. | 1.1.68.106 |
| `own types` | a2.ridgun | 239 | The types of the program files, each with its constructors, in the order of the rows. | 1.1.68.106 |
| `own decl` | a2.ridgun | 246 | A row of a file of the program, not of a library. | 1.1.68.106 |
| `old typedef` | a2.ridgun | 249 | A type: its name, its parameters, its variants, its fields. | 1.1.68.106 |
| `type params` | a2.ridgun | 252 | The parameters a type writes. | 1.1.68.106 |
| `old variants` | a2.ridgun | 257 | The variants of a type: each constructor that is not of a record, with the types of its parts. | 1.1.68.106 |
| `old fields` | a2.ridgun | 265 | The fields of a record type, from its constructor. | 1.1.68.106 |
| `is record ctor` | a2.ridgun | 273 | A constructor of a record. | 1.1.68.106 |
| `record fields` | a2.ridgun | 278 | Each field of a record with its type, from the signature of the constructor. | 1.1.68.106 |
| `old field` | a2.ridgun | 282 | A field with its type and whether it is `mut`. | 1.1.68.106 |
| `old cases` | a2.ridgun | 291 | A case for each arm, the locals taken from around first (`caps`): a condition is the one guard of the case, an arm whose result is guards (a match of nothing) gives them as the guards of the case. | 1.1.68.106 |
| `old case` | a2.ridgun | 297 | One case: the locals taken from around as names, the patterns of the arm; a condition one guard and the body `()`; an arm whose result is guards those guards and `()`. | 1.1.68.106 |
| `old guards` | a2.ridgun | 311 | The guards of a match of nothing. | 1.1.68.106 |
| `old guard` | a2.ridgun | 318 | A guard: its condition, `true` for an arm with none, and its result. | 1.1.68.106 |
| `old pat` | a2.ridgun | 329 | A pattern of N as a pattern of the old tree, a local by its name. | 1.1.68.106 |
| `callee name` | a2.ridgun | 345 | The name of a callee; of several, the first (stage 5 chooses, the old reader chose by its own rule: the comparison says where they differ). | 1.1.68.106 |
| `old expr` | a2.ridgun | 352 | A node of N as an expression of the old tree. | 1.1.68.106 |
| `old literal` | a2.ridgun | 387 | A literal. | 1.1.68.106 |
| `old exprs` | a2.ridgun | 393 | Several nodes, in order. | 1.1.68.106 |
| `items made` | a2.ridgun | 400 | What `old exprs` gives, its list made a node. | 1.1.68.106 |
| `form made` | a2.ridgun | 403 | What `old exprs` gives, made a form of the old tree. | 1.1.68.106 |
| `field name` | a2.ridgun | 406 | The name of a field. | 1.1.68.106 |
| `old call` | a2.ridgun | 413 | A call by the row it calls: an operator of the registry its node of the old tree, the text of a value its value, the join of a text `EStrInterp`, `echo` `EEcho`; any other a call by its name. | 1.1.68.106 |
| `old not` | a2.ridgun | 425 | `not` of one operand. | 1.1.68.106 |
| `old binop` | a2.ridgun | 429 | An operator of two operands; another count is an error node. | 1.1.68.106 |
| `text value` | a2.ridgun | 434 | A part of a text: the text of a value is that value, as `EStrInterp` takes it. | 1.1.68.106 |
| `RowForm` | a2.ridgun | 440 | What a call is in the old tree. | 1.1.68.106 |
| `row form` | a2.ridgun | 442 | What a call is in the old tree, by the row it calls: the join of a text by its row (`TextSyms`), any other by its declaration. | 1.1.68.106 |
| `decl form` | a2.ridgun | 451 | A row of the registry by its spelling (the spellings of the old reader, `mark binop`); a row of a source by its name. | 1.1.68.106 |
| `spelled form` | a2.ridgun | 456 | A row of the registry by its spelling: an operator of the old reader its operator. | 1.1.68.106 |
| `spelled call` | a2.ridgun | 461 | `echo` and `not` by their spelling; any other a call by it. | 1.1.68.106 |
| `old binop of` | a2.ridgun | 466 | The operators of the old reader by spelling (as `mark binop` of the old parser, which step 2 deletes). | 1.1.68.106 |
| `old record` | a2.ridgun | 493 | A record built by its fields: a call of its constructor with the values in the order of its fields as written. | 1.1.68.106 |
| `old update` | a2.ridgun | 497 | `r with f = v`: the record, then each field as a text and its value. | 1.1.68.106 |
| `update parts` | a2.ridgun | 503 | The fields of an update, each its name as a text and its value. | 1.1.68.106 |
| `old scope` | a2.ridgun | 509 | `with timeout` and `with region`; the size of a region is a number written, else an error node. | 1.1.68.106 |
| `old par` | a2.ridgun | 520 | `//` lines: the rest, a block, with the value of each line given to its name. | 1.1.68.106 |
| `old binds` | a2.ridgun | 526 | The lines of `//`, each its value and the name it binds. | 1.1.68.106 |
| `bind name` | a2.ridgun | 532 | The name a pattern of a line binds. | 1.1.68.106 |
| `old tensor` | a2.ridgun | 538 | A tensor made: zeros of a written type, the type of its elements and its sizes; a literal, its parts. | 1.1.68.106 |
| `old read` | a2.ridgun | 545 | A tensor read at an index on each axis. | 1.1.68.106 |
| `old write` | a2.ridgun | 555 | A tensor written at an index on each axis, a local by its name. | 1.1.68.106 |
| `axis values` | a2.ridgun | 565 | The index of each axis, when every axis is taken at one. | 1.1.68.106 |
| `old block` | a2.ridgun | 573 | Lets, settings and values not used, one statement each, then the last value. | 1.1.68.106 |
| `tuple name` | a2.ridgun | 606 | The value given to the names of a tuple is held by `:tup-` and the first name; each name its item, the last first. | 1.1.68.106 |
| `tuple items` | a2.ridgun | 610 | A statement `mut` for each name of a tuple taken apart: its item. | 1.1.68.106 |
| `write stmt` | a2.ridgun | 614 | A tensor written as a statement of a block. | 1.1.68.106 |
| `old lambda` | a2.ridgun | 622 | A lambda made a function of its own: the locals it takes from around it, then its parameters; the value is the function given those locals, or its name when it takes none. | 1.1.68.106 |
| `old match` | a2.ridgun | 632 | A match of values made a function of its own, called with the locals it takes and the values. | 1.1.68.106 |
| `taken` | a2.ridgun | 642 | A lifted function as a value: its name, or given the locals it takes. | 1.1.68.106 |
| `var letters` | a2.ridgun | 646 | The type variables `A`, `B`, … of a lifted function. | 1.1.68.106 |
| `letter of` | a2.ridgun | 651 | The letter of a type variable, by its number. | 1.1.68.106 |
| `free names` | a2.ridgun | 657 | The locals a node uses that it does not bind, by name, in the order of their first use. | 1.1.68.106 |
| `used in` | a2.ridgun | 663 | The locals a node uses, in the order of first use. | 1.1.68.106 |
| `used walk` | a2.ridgun | 666 | The walk of `used in`. | 1.1.68.106 |
| `bound in` | a2.ridgun | 674 | The locals bound inside a node: by its patterns and by `mut`. | 1.1.68.106 |
| `arm binds` | a2.ridgun | 683 | The locals an arm binds. | 1.1.68.106 |
| `pat binds` | a2.ridgun | 687 | The locals a pattern binds. | 1.1.68.106 |
| `tree text` | oldtree.ridgun | 16 | The text of a program: its functions in their order, its types, then its faults; one line each. The pieces are put in front of a list and joined once, so the print is linear in the tree. | 1.1.68.106 |
| `tree fn` | oldtree.ridgun | 23 | A function: its name, the types of its parameters and result, then its cases. | 1.1.68.106 |
| `tree case` | oldtree.ridgun | 28 | A case: its patterns, its guards, its body. | 1.1.68.106 |
| `tree guard` | oldtree.ridgun | 34 | A guard: its condition and its result. | 1.1.68.106 |
| `tree typedef` | oldtree.ridgun | 37 | A type: its parameters, its variants, its fields. | 1.1.68.106 |
| `tree variant` | oldtree.ridgun | 42 | A variant: its constructor and the types of its parts, or a member type. | 1.1.68.106 |
| `tree field` | oldtree.ridgun | 46 | A field and its type, `mut` when it is. | 1.1.68.106 |
| `tree error` | oldtree.ridgun | 50 | A fault of the program. | 1.1.68.106 |
| `tree err kind` | oldtree.ridgun | 53 | The kind of a fault. | 1.1.68.106 |
| `tree type` | oldtree.ridgun | 60 | A type, whole: a fault with its text, `one of` with every type. | 1.1.68.106 |
| `tree pat` | oldtree.ridgun | 80 | A pattern, whole, the tokens of its place left out. | 1.1.68.106 |
| `tree pats` | oldtree.ridgun | 98 | Patterns told apart by spaces. | 1.1.68.106 |
| `tree expr` | oldtree.ridgun | 104 | An expression in front of `acc`: a leaf its text, a node `(head kid kid …)`. | 1.1.68.106 |
| `tree node` | oldtree.ridgun | 141 | `(head kid kid …)`. | 1.1.68.106 |
| `tree stmt` | oldtree.ridgun | 144 | A statement of a block. | 1.1.68.106 |
| `tree where` | oldtree.ridgun | 150 | A binding of `//` lines: its name, its indices, its value. | 1.1.68.106 |
| `tree alt` | oldtree.ridgun | 153 | An alternative: its pattern, condition and result. | 1.1.68.106 |
| `tree binop` | oldtree.ridgun | 156 | The spelling of an operator. | 1.1.68.106 |
| `tree form` | oldtree.ridgun | 183 | The kind of a form and what it holds. | 1.1.68.106 |
| `tree flag` | oldtree.ridgun | 225 | Whether a map is made in place. | 1.1.68.106 |
