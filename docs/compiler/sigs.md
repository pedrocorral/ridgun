# src/main/ridgun/lib/front/meaning/sigs.ridgun: function reference

Stage 3d of 04, the signatures (1.1.68.68, 08 step 2e, TASK-0190): each written type read once, in the scope of the section that writes it, into a `Type` (03 §3), and the `Sig` of every row that has one. A name of a type is found by the tiers of the scope (`declarations of`, front/meaning/scope); a letter is a variable: a new one in the signature of a function, and in a part of a type only a parameter the type declares (FR-COMP-008 point 1; FINDINGS E123); the constructor of a record takes the types of its fields from their signatures (E124); a type with parameters written alone stands for any value of it, and followed by types takes its arguments from them, the inputs of a function grouped by the patterns of its first clause (FR-COMP-013 point 1, A64); a built-in type may leave out its last parameters (`types left out`, A75). A built-in has the type its row of the registry writes (A65, A66). The trie gets every row but the types here, with its template as cut (`signed templates`, A62, A63). `ridgunc dump --stage 3d` prints it (sigsdump); `tests/runtime/run-sigs.sh` reads every source of the repository through it.

| Function or type | Line | What it does | Notes |
|---|---|---|---|
| `Signature` | 42 | The signature of a row: its template, a hole for each parameter, its `Sig`, and the number of each variable by its written name (`sign_vars`, 1.1.68.101): a type written in a clause is read with the variables of its signature (ASSUMPTIONS A103). |  |
| `Signed` | 47 | Stage 3d: the signature of each row that writes one, by the number of the row; the owner of each constructor and field; the constructors that are members of a union (FR-COMP-005 point 4); the templates of the program, every row but the modules in them. |  |
| `Sight` | 51 | What a written type is read with: the rows, the templates of the types, the scope of its section, the type of lists, the types of the registry by the name of their row. |  |
| `Vars` | 56 | The variables of the signature being read, by their spelling; the number the next one gets; whether only the parameters of a type are variables (`vars_closed`: its constructors and fields) or a letter makes a new one (a function, a built-in); what was said. |  |
| `Head` | 60 | What a name of a type is: variable k; a type symbol with the number of its parameters; nothing (said where it was read). |  |
| `Piece` | 63 | A type of a row as cut, and whether it was written as a name with its arguments. |  |
| `SigPart` | 67 | A part of the row of a signature before `=>`: a word of the name, or the types side by side between two words. |  |
| `signatures of` | 73 | The signatures of every row, from the rows, the scope of each section and the templates of the types; then the templates of the names of the program, apart from the types. | 1.1.68.75: the names in a trie of their own (ASSUMPTIONS A85). |
| `signed with list` | 78 | The rows signed with the row of the type of lists, found once where every `Sight` is made; an internal error when the built-ins have none, so a `Sight` holds a row of the type of lists and never `Sym 0`. | One lookup for the whole stage, not one for each row (law 3). |
| `signed templates` | 87 | The templates of the names, every row but the types and the modules: the template of its signature, or of its row when it has none (a built-in the registry writes no type for, whose row has a hole for each operand). A reading of a row ends on a name, never on a type. | 1.1.68.75: starts from no template (A85). |
| `signed row template` | 92 | The template of one row put in the trie, under its own module and subject form. |  |
| `template of row` | 98 | The template of a row: that of its signature, else the words of its declaration. |  |
| `type registry` | 103 | The types of the registry by the name of their row, made once, with the types of the rows a text with code is built of (`text row types`): 3d and stage 4 read every written type with them. | 1.1.68.101, ASSUMPTIONS A103; 1.1.68.105 |
| `registry types of` | 107 | The types of the registry by the name of their row, each name with every type written for it. |  |
| `sign rows from` | 113 | The signatures of the rows from k to the last, the types read from the trie of the types, with the row of the type of lists found once. | 1.1.68.75: the trie of the types given apart (A85). |
| `sign row` | 118 | The signature of one row in the scope of its section, by its kind. |  |
| `list type of` | 126 | The type of lists: the row of the built-ins that spells it; nothing when the built-ins have none. |  |
| `sign decl` | 130 | One row, by its kind and what is written of it. |  |
| `signature put` | 138 | One signature into the map, by the number of its row. |  |
| `owner put` | 141 | The type a constructor or a field belongs to, by the number of its row. |  |
| `type signed` | 148 | A type: no parameter, the type applied to the variables its row writes; an internal error for a row of a type that writes none. |   |
| `vars list` | 155 | The variables k to n − 1, as types. |  |
| `Typed` | 163 | A type as its row writes it (3b): its parameters and, for a built-in type, the spelling of its row in the registry. | One home: 3b reads the parameters of a built-in type in the registry once; 3d never looks a type up by its text. |
| `type of row` | 165 | The type a row writes; nothing for a row that is no type or no row, which each reader says as an internal error at its place. | One lookup. |
| `typed of` | 170 | What a row writes, as a type; each kind of `Written` named. |   |
| `type most` | 180 | The most arguments a type takes: its parameters, and those of a built-in type that a written type may leave out (`types left out`, builtins). |  |
| `spelled left out` | 183 | The parameters a built-in type may leave out (`types left out`); none for a type of a source. |   |
| `Belongs` | 188 | The type a constructor or a field belongs to, with what its row writes, read once for the part. |   |
| `fn signed` | 196 | A function of a source: the signature first written is the row's; one written again for it joins its clauses (FR-COMP-005 point 3) and writes the same template and types, else it is said. A built-in: the type its row of the registry writes, with the template of its row; none when the registry writes it no type, or several. |  |
| `is signature item` | 204 | Whether an item of a function is a signature (`fn ::`, `op ::`, `idem ::`, `arch ::`). |  |
| `written fn` | 209 | The first signature of a function and what each signature written again says. |  |
| `other signature` | 218 | A signature written again for one row: what reading it says, and whether its template or types are others than the first's. |  |
| `item signature` | 225 | The signature of a `fn ::`, `op ::`, `idem ::` or `arch ::` item. |  |
| `open vars` | 230 | No variable yet; a letter makes a new one. |  |
| `first clause` | 234 | The items left of `=` in the first clause of a signature; none when it has no clause. |  |
| `patterns put` | 245 | Each run of types with the number of patterns the first clause writes for it: the items of the clause between the words of the template (FR-COMP-013 point 1). From a word the clause does not write, the runs keep no number. |  |
| `run end` | 256 | The slot of the template that ends a run of types; none at the end. |  |
| `patterns before` | 261 | The items of a clause before the next word of the template. |  |
| `slot written` | 270 | Whether an item of a clause writes a slot of the template: its word, its number, its mark. Each question asks one kind of node; the slot chooses which. |  |
| `word written` | 276 | Whether an item is the word of a slot. |  |
| `number written` | 280 | Whether an item is the number of a slot. |  |
| `mark written` | 284 | Whether an item is the mark of a slot. |  |
| `sig parts` | 292 | The row before `=>` as words of the name, each with its slot, and the types between them; a mark by its spelling in the table of marks, and an internal error for a mark the table does not have. The run of types being read is its own list (`run closed`). |  |
| `run closed` | 301 | The run of types being read closed into the parts, in its order, when it has a type: the run is its own list, held only by `sig parts`, each type put in front of it in place, reversed once here, so a row of n types costs n (a run kept inside the parts is shared and copied at each type). | 1.1.68.102 |
| `slots signature` | 307 | The template and the `Sig`: each run of types cut into parameters, a hole for each; a last parameter written `T...` takes the rest (a hole too, read at stage 4); the types after `=>`. |  |
| `Shaped` | 317 | What the walk over the parts of a signature has made: the template, the parameters, the variables. |  |
| `part signed` | 319 | One part of a signature: a word of the template, or a run of types cut into parameters, a hole for each. |  |
| `final rest` | 326 | The type written `T...` at the end of the row, if any. |  |
| `cut final` | 333 | The parts without the last type when it is `T...`. |  |
| `types before final` | 339 | A run of types without its last one, `T...`, and the patterns of the run without its own. |  |
| `one less` | 344 | The patterns of a run without the one of its last parameter `T...`. |  |
| `final type` | 348 | The type of the last parameter `T...`, if any. |  |
| `final hole` | 354 | The hole of kind `Rest` of the last parameter `T...`, if any. | 1.1.68.79: `Rest` |
| `types span` | 358 | The span from the first type of a run to its last. |  |
| `registry fn` | 364 | A built-in function: the one type its row of the registry writes; its template stays the template of its row, which has a hole for each parameter. |  |
| `every sayable` | 378 | Whether a `Type` says each of these types of the registry. |  |
| `sayable` | 383 | A type of the registry a `Type` says: one of several types (`TyOneOf`) is a constraint the checker keeps (05), not a type. |  |
| `registry params` | 394 | The parameters of a built-in function by the registry; a last one `TyVariadic` takes the rest. |  |
| `ctor signed` | 409 | A constructor: a parameter for each type written after it, cut as a row is; the result is its type applied to the type's variables. A variant that writes only the name of another type in scope is a member of the union: a constructor of one parameter, that type (FR-COMP-005 point 4). A constructor of the registry: the fields its declaration in the registry writes. |  |
| `owned ctor` | 413 | A constructor with its owner; one whose owner no type names gets no signature (said where the name is read). |   |
| `ctor typed` | 417 | The signature of a constructor by what its row writes: a variant with no parts (a member or a constructor of none), a variant with parts, the constructor of a record (`record typed`), a constructor of the registry; an internal error for anything else. |  |
| `ctor fields` | 425 | A constructor of a source: a parameter for each piece of its parts, its type applied to the type's variables. |  |
| `record typed` | 435 | The constructor of a record: an operand for each field, the type of its field from the signature made before it, so each type written is read and said once; an internal error when a field has no signature. |   |
| `field result` | 442 | The type a field gives, added to the list; `Nothing` once one has no signature. |   |
| `member type` | 449 | The type a variant with no parts names, when it names a type in scope other than its own. |  |
| `member or ctor` | 455 | A variant with no parts: a member of the union when its word names another type in scope, else a constructor with no field. |  |
| `member held` | 465 | The type a member holds: the type its name means (`applied`), the type with its variables when it has parameters. |  |
| `registry ctor` | 471 | A constructor of a built-in type: its fields as the registry writes them. |  |
| `variant fields` | 482 | The fields of variant c of the built-in type named w; none for a variant the registry declares with none, or for `True` and `False`, the variants of the primitive type `Bool` (`prim ctor rows`). |  |
| `fields of variant` | 488 | The fields of the variant c. |  |
| `registry list` | 495 | Types of the registry read one after another, with their variables. |  |
| `field signed` | 502 | A field: one parameter, its record; its type is the types written after it, as one type. |  |
| `owned field` | 505 | A field with its owner, as `owned ctor`. |   |
| `field typed` | 509 | A field: one parameter, its record, and the type its parts write. |  |
| `owner of` | 521 | The type a constructor or a field belongs to, with its row (`Belongs`): the type of its declaration, or the type `expand type` names; none when that name names no type, said there; an internal error for a part with no owner. |  |
| `headed owner` | 527 | The owner a name read as a type gives: its row; none when the name was said; an internal error when it is read as a variable. |  |
| `belongs at` | 532 | The owner of a part with what its row writes; an internal error when the row is no type. |   |
| `named vars` | 540 | The variables named by the parameters of a type, in their order, and no other (`vars_closed`). |  |
| `numbered names` | 543 | Each spelling with its number from k on. |  |
| `one type` | 550 | A type that stands alone: an argument, an element, a part of a tuple, a parameter of a function. |  |
| `listed` | 561 | A list: the list symbol applied to the type its brackets hold. |  |
| `tupled` | 566 | A tuple written with commas: one type for each part. |  |
| `function type` | 572 | A function type: its parameters cut as a row, and its result. |  |
| `run type` | 580 | The types side by side that make one type: one, or the tuple of several (FR-COMP-008); a type with its arguments beside another is in parentheses (FR-COMP-008 point 1). |  |
| `beside said` | 588 | Said when a piece with its arguments stands beside another in one type. |  |
| `run pieces` | 597 | A run of the inputs of a function, by the patterns of its first clause (FR-COMP-013 point 1): as many types as patterns, or more patterns, is each type alone; with more types, a type with parameters takes its arguments from the types after it. A pattern may bind a sequence of inputs (FR-COMP-008: the inputs are a sequence), so more types than patterns is no fault here. |  |
| `pieces` | 607 | A row of types cut by the parameters of their names (FR-COMP-008, FR-COMP-013), with the number of pieces the patterns still want, if any. |  |
| `headed pieces` | 617 | The piece a name starts: alone with a new variable for each parameter when no type follows it; with the arguments it takes from the types after it; a variable; the error. |  |
| `args taken` | 633 | How many of the r types after a name it takes: its parameters, and those it may leave out (FR-COMP-009 point 5) as long as a type is left for each piece the patterns want after it. |  |
| `at least` | 637 | The greater of two numbers. |  |
| `at most` | 642 | The smaller of two numbers. |  |
| `alone types` | 647 | Each type alone, in order. |  |
| `too few args` | 653 | The diagnostic of a type followed by fewer types than its parameters. |  |
| `named alone` | 658 | A name standing alone: a variable, or a type, any value of it when it has parameters (FR-COMP-013 point 1). |  |
| `alone applied` | 667 | A type written alone: a new variable for each of its parameters. |  |
| `fresh vars` | 672 | n new variables. |  |
| `named head` | 681 | A name: a variable when it is a parameter of the type being declared, one already seen, or one capital letter (spec, type variables); else the type the scope gives it. |  |
| `word head` | 688 | A name of one word that is no variable yet: a letter (`word class` of the lexer: a variable letter) is a new variable in the signature of a function, and is said in a part of a type, whose only variables are its parameters (`vars_closed`); any other word the type the scope gives it. |  |
| `no parameter` | 694 | The diagnostic of a letter in a constructor or a field that the type does not declare. |   |
| `found head` | 697 | The type the scope gives a name, with what finding it says. |  |
| `new var` | 702 | A new variable for a letter. |  |
| `said` | 707 | One diagnostic more. |  |
| `said all` | 710 | The diagnostics of a lookup. |  |
| `type named` | 715 | The type symbol of a name, by the tiers of the scope; with the word of a module in front of it, of that module (ADR-0028). |  |
| `type in trie` | 724 | A type by its word in the trie a walk reads: the edge of the word, then `declarations of` among the types. |  |
| `callee head` | 731 | A reading among types ends on a type row: its parameters and the most arguments it takes; an internal error at the place read when the row is no type, never a type of no parameter. |  |
| `applied` | 741 | A type symbol with its arguments: a shaped row (its form) a tensor of any element (`any element`); another built-in type by the spelling its row writes (`decl type word`); a type of a source as itself; an internal error for a row that is no type. |  |
| `any element` | 749 | A shaped type written alone: a tensor of any element and any shape. | 1.1.68.102 |
| `meaning of` | 754 | The type a built-in word of a plain row means by `decl type word`: itself, or another type of the registry. |  |
| `means itself` | 761 | Whether a built-in word means its own row: a word the registry gives no meaning (`TyVar` of itself), or the first word of a primitive type (`Int` of the integer words). |  |
| `prim word` | 767 | The word of the row of a primitive type of the registry: the first of the primitive types whose meaning it is (`prim type names`, `decl type word`). |  |
| `prim word in` | 770 | The first word of a list whose meaning is a type. |  |
| `tensor type` | 780 | A shape form in a signature, a line of two leaves (ASSUMPTIONS A103): its head (`tensor head`, the tensor and its element; FR-COMP-022: `U8`, `Byte`, `U16` and `U32` are their own widths as an element), and its sizes (`type sizes`). |  |
| `type sizes` | 788 | The sizes of a shape form in a signature (FR-COMP-010 point 1): each size by `type size`; a rank `k` is k free sizes (`free dims`); a rank that is no number above 0 is said. | 1.1.68.101, ASSUMPTIONS A104 |
| `rank wanted` | 795 | The diagnostic of a rank that is no number above 0, at it; 3d and stage 4 say it. |   |
| `tensor head` | 800 | The head of a shape form: its name must name a shaped row of the registry (`shaped row`; `Box[..]` and a plain type of the program are said here), and the type of its element is read; the tensor and its element. Stage 4 reads the head of a shape form written in a body with it, the one reader of written types. | 1.1.68.101, ASSUMPTIONS A103 |
| `shaped row` | 809 | Whether a type row is written with a shape: the form its row holds (`registry form` of 3b). `tensor head` asks it, and stage 4 of the type of a constructor (ASSUMPTIONS A106); no spelling is compared. | 1.1.68.102 |
| `tensor of` | 814 | The tensor type of a head and its sizes; none for a head that was said. |   |
| `element type` | 818 | The element of a tensor: a packed word is its own row; any other type is read as one type. |  |
| `packed type` | 824 | A packed element is the row of its width, not `Int` (FR-COMP-022); the registry gives it as the word of that row. |  |
| `dims of` | 830 | The sizes of a tensor in a signature, each by `type size`, in order. | 1.1.68.101, ASSUMPTIONS A104 |
| `type size` | 837 | A size of a type: a number by `number dim`, a word by `word dim`; any other atom is said at it, "a size of a type is a number, `_` or a name". | 1.1.68.101, ASSUMPTIONS A104 |
| `number dim` | 844 | A size of a type by its number: `0` a free size, any other that size. |   |
| `word dim` | 850 | A size of a type by its word: `_` a free size, any other the variable of that name. |   |
| `free dim` | 858 | A free size: a variable of its own, which no other size names. | 1.1.68.101, ASSUMPTIONS A104 |
| `free dims` | 862 | A rank: as many free sizes, in order (`Tensor[Byte^4]`, FR-COMP-010 point 1). | 1.1.68.101, ASSUMPTIONS A104 |
| `registry named` | 872 | A built-in type by the name of its row. |  |
| `registry type` | 879 | A type of the registry: each word of a type the type of that row of the built-ins (the words of the registry are meanings already: `U8` in a tensor is the packed byte), a word of one capital letter a variable; an unknown (`TyUnknown`) any type, a new variable; a name of a type with parameters written alone takes new variables. |  |
| `registry dims` | 910 | The sizes the registry writes, in order, by `registry dim`. |   |
| `registry dim` | 916 | A size the registry writes: its digits a number, any other a word, read as those of a type (`number dim`, `word dim`). |   |
| `fresh var` | 921 | A new variable. |  |
| `registry word` | 925 | A word of a type of the registry, with its arguments. |  |
| `registry var` | 934 | The variable a letter of the registry has. |  |
| `registry applied` | 939 | A type of the registry by its row with its arguments; with none written and parameters, a new variable for each. |  |
| `fresh applied` | 945 | A type with a new variable for each of its n parameters. |  |
| `var number` | 953 | A variable by its spelling: the number it has, or a new one. |  |
