# src/main/ridgun/lib/front/meaning/sigs.ridgun: function reference

Stage 3d of 04, the signatures (1.1.68.68, 08 step 2e, TASK-0190): each written type read once, in the scope of the section that writes it, into a `Type` (03 §3), and the `Sig` of every row that has one. A name of a type is found by the tiers of the scope (`declarations of`, front/meaning/scope); a letter is a variable: a new one in the signature of a function, and in a part of a type only a parameter the type declares (FR-COMP-008 point 1; FINDINGS E123); the constructor of a record takes the types of its fields from their signatures (E124); a type with parameters written alone stands for any value of it, and followed by types takes its arguments from them, the inputs of a function grouped by the patterns of its first clause (FR-COMP-013 point 1, A64); a built-in type may leave out its last parameters (`types left out`, A75). A built-in has the type its row of the registry writes (A65, A66). The trie gets every row but the types here, with its template as cut (`signed templates`, A62, A63). `ridgunc dump --stage 3d` prints it (sigsdump); `tests/runtime/run-sigs.sh` reads every source of the repository through it.

| Function or type | Line | What it does | Notes |
|---|---|---|---|
| `Signature` | 39 | The signature of a row: its template, a hole for each parameter, and its `Sig`. |  |
| `Signed` | 44 | Stage 3d: the signature of each row that writes one, by the number of the row; the owner of each constructor and field; the constructors that are members of a union (FR-COMP-005 point 4); the templates of the program, every row but the modules in them. |  |
| `Sight` | 48 | What a written type is read with: the rows, the templates of the types, the scope of its section, the type of lists, the types of the registry by the name of their row. |  |
| `Vars` | 53 | The variables of the signature being read, by their spelling; the number the next one gets; whether only the parameters of a type are variables (`vars_closed`: its constructors and fields) or a letter makes a new one (a function, a built-in); what was said. |  |
| `Head` | 57 | What a name of a type is: variable k; a type symbol with the number of its parameters; nothing (said where it was read). |  |
| `Piece` | 60 | A type of a row as cut, and whether it was written as a name with its arguments. |  |
| `SigPart` | 64 | A part of the row of a signature before `=>`: a word of the name, or the types side by side between two words. |  |
| `signatures of` | 70 | The signatures of every row, from the rows, the scope of each section and the templates of the types; then the templates of the names of the program, apart from the types. | 1.1.68.75: the names in a trie of their own (ASSUMPTIONS A85). |
| `signed templates` | 80 | The templates of the names, every row but the types and the modules: the template of its signature, or of its row when it has none (a built-in the registry writes no type for, whose row has a hole for each operand). A reading of a row ends on a name, never on a type. | 1.1.68.75: starts from no template (A85). |
| `signed row template` | 85 | The template of one row put in the trie, under its own module and subject form. |  |
| `template of row` | 91 | The template of a row: that of its signature, else the words of its declaration. |  |
| `registry types of` | 96 | The types of the registry by the name of their row, each name with every type written for it. |  |
| `sign rows from` | 102 | The signatures of the rows from k to the last, the types read from the trie of the types. | 1.1.68.75: the trie of the types given apart (A85). |
| `sign row` | 107 | The signature of one row in the scope of its section, by its kind. |  |
| `list type of` | 115 | The type of lists: a row of the built-ins. |  |
| `sign decl` | 121 | One row, by its kind and what is written of it. |  |
| `signature put` | 129 | One signature into the map, by the number of its row. |  |
| `owner put` | 132 | The type a constructor or a field belongs to, by the number of its row. |  |
| `type signature` | 138 | A type: no parameter of a function, and the type itself applied to its variables. |  |
| `vars list` | 143 | The variables k to n − 1, as types. |  |
| `type arity` | 150 | The number of parameters of a type: those its declaration writes; those the registry gives a built-in type (`generic runtime types`), none when it gives it none. |  |
| `written arity` | 155 | The parameters a declaration writes; those of the registry for a built-in type. |  |
| `type most` | 162 | The most arguments a type takes: its parameters, and those of a built-in type that a written type may leave out (`types left out`, builtins). |  |
| `registry arity` | 165 | The parameters of a built-in type by its word, none when the registry gives it none. |  |
| `type params` | 172 | The parameters of a type as the variables of its parts, by their spelling. |  |
| `written params` | 177 | The spellings of the parameters a declaration writes; those of the registry for a built-in type. |  |
| `typedef params` | 182 | The spellings of the parameters of a built-in type by its word. |  |
| `fn signed` | 194 | A function of a source: the signature first written is the row's; one written again for it joins its clauses (FR-COMP-005 point 3) and writes the same template and types, else it is said. A built-in: the type its row of the registry writes, with the template of its row; none when the registry writes it no type, or several. |  |
| `is signature item` | 202 | Whether an item of a function is a signature (`fn ::`, `op ::`, `idem ::`, `arch ::`). |  |
| `written fn` | 207 | The first signature of a function and what each signature written again says. |  |
| `other signature` | 216 | A signature written again for one row: what reading it says, and whether its template or types are others than the first's. |  |
| `item signature` | 223 | The signature of a `fn ::`, `op ::`, `idem ::` or `arch ::` item. |  |
| `open vars` | 228 | No variable yet; a letter makes a new one. |  |
| `first clause` | 232 | The items left of `=` in the first clause of a signature; none when it has no clause. |  |
| `patterns put` | 243 | Each run of types with the number of patterns the first clause writes for it: the items of the clause between the words of the template (FR-COMP-013 point 1). From a word the clause does not write, the runs keep no number. |  |
| `run end` | 254 | The slot of the template that ends a run of types; none at the end. |  |
| `patterns before` | 259 | The items of a clause before the next word of the template. |  |
| `slot written` | 268 | Whether an item of a clause writes a slot of the template: its word, its number, its mark. Each question asks one kind of node; the slot chooses which. |  |
| `word written` | 274 | Whether an item is the word of a slot. |  |
| `number written` | 278 | Whether an item is the number of a slot. |  |
| `mark written` | 282 | Whether an item is the mark of a slot. |  |
| `sig parts` | 288 | The row before `=>` as words of the name, each with its slot, and the types between them; a mark by its spelling in the table of marks, and an internal error for a mark the table does not have. |  |
| `slots signature` | 301 | The template and the `Sig`: each run of types cut into parameters, a hole for each; a last parameter written `T...` takes the rest (a hole too, read at stage 4); the types after `=>`. |  |
| `Shaped` | 311 | What the walk over the parts of a signature has made: the template, the parameters, the variables. |  |
| `part signed` | 313 | One part of a signature: a word of the template, or a run of types cut into parameters, a hole for each. |  |
| `final rest` | 320 | The type written `T...` at the end of the row, if any. |  |
| `cut final` | 327 | The parts without the last type when it is `T...`. |  |
| `types before final` | 333 | A run of types without its last one, `T...`, and the patterns of the run without its own. |  |
| `one less` | 338 | The patterns of a run without the one of its last parameter `T...`. |  |
| `final type` | 342 | The type of the last parameter `T...`, if any. |  |
| `final hole` | 348 | The hole of kind `Rest` of the last parameter `T...`, if any. | 1.1.68.79: `Rest` |
| `types span` | 352 | The span from the first type of a run to its last. |  |
| `registry fn` | 358 | A built-in function: the one type its row of the registry writes; its template stays the template of its row, which has a hole for each parameter. |  |
| `every sayable` | 372 | Whether a `Type` says each of these types of the registry. |  |
| `sayable` | 377 | A type of the registry a `Type` says: one of several types (`TyOneOf`) is a constraint the checker keeps (05), not a type. |  |
| `registry params` | 388 | The parameters of a built-in function by the registry; a last one `TyVariadic` takes the rest. |  |
| `ctor signed` | 403 | A constructor: a parameter for each type written after it, cut as a row is; the result is its type applied to the type's variables. A variant that writes only the name of another type in scope is a member of the union: a constructor of one parameter, that type (FR-COMP-005 point 4). A constructor of the registry: the fields its declaration in the registry writes. |  |
| `ctor typed` | 406 | The signature of a constructor by what its row writes: a variant with no parts (a member or a constructor of none), a variant with parts, the constructor of a record (`record typed`), a constructor of the registry; an internal error for anything else. |  |
| `ctor fields` | 414 | A constructor of a source: a parameter for each piece of its parts, its type applied to the type's variables. |  |
| `record typed` | 423 | The constructor of a record: an operand for each field, the type of its field from the signature made before it, so each type written is read and said once; an internal error when a field has no signature. |   |
| `field result` | 430 | The type a field gives, added to the list; `Nothing` once one has no signature. |   |
| `member type` | 437 | The type a variant with no parts names, when it names a type in scope other than its own. |  |
| `member or ctor` | 443 | A variant with no parts: a member of the union when its word names another type in scope, else a constructor with no field. |  |
| `member held` | 453 | The type a member holds: the type its name means (`applied`), the type with its variables when it has parameters. |  |
| `registry ctor` | 460 | A constructor of a built-in type: its fields as the registry writes them. |  |
| `owner word` | 467 | The word of the registry of a built-in type; none for a type of a source. |  |
| `variant fields` | 476 | The fields of variant c of the built-in type named w; none for a variant the registry declares with none, or for `True` and `False`, the variants of the primitive type `Bool` (`prim ctor rows`). |  |
| `fields of variant` | 482 | The fields of the variant c. |  |
| `registry list` | 489 | Types of the registry read one after another, with their variables. |  |
| `field signed` | 496 | A field: one parameter, its record; its type is the types written after it, as one type. |  |
| `field typed` | 499 | A field: one parameter, its record, and the type its parts write. |  |
| `owner of` | 510 | The type a constructor or a field belongs to: the type of its declaration, or the type `expand type` names, found in the scope of its section. |  |
| `headed owner` | 516 | The type a head names; the built-ins' module when it names none. |  |
| `type vars` | 523 | The variables of the parts of type t: its parameters, and no other: a letter of a part that the type does not declare is said (`word head`). |  |
| `named vars` | 526 | The variables named by the parameters of a type, in their order, and no other (`vars_closed`). |  |
| `numbered names` | 529 | Each spelling with its number from k on. |  |
| `one type` | 536 | A type that stands alone: an argument, an element, a part of a tuple, a parameter of a function. |  |
| `listed` | 547 | A list: the list symbol applied to the type its brackets hold. |  |
| `tupled` | 552 | A tuple written with commas: one type for each part. |  |
| `function type` | 558 | A function type: its parameters cut as a row, and its result. |  |
| `run type` | 566 | The types side by side that make one type: one, or the tuple of several (FR-COMP-008); a type with its arguments beside another is in parentheses (FR-COMP-008 point 1). |  |
| `beside said` | 574 | Said when a piece with its arguments stands beside another in one type. |  |
| `run pieces` | 583 | A run of the inputs of a function, by the patterns of its first clause (FR-COMP-013 point 1): as many types as patterns, or more patterns, is each type alone; with more types, a type with parameters takes its arguments from the types after it. A pattern may bind a sequence of inputs (FR-COMP-008: the inputs are a sequence), so more types than patterns is no fault here. |  |
| `pieces` | 593 | A row of types cut by the parameters of their names (FR-COMP-008, FR-COMP-013), with the number of pieces the patterns still want, if any. |  |
| `headed pieces` | 603 | The piece a name starts: alone with a new variable for each parameter when no type follows it; with the arguments it takes from the types after it; a variable; the error. |  |
| `args taken` | 619 | How many of the r types after a name it takes: its parameters, and those it may leave out (FR-COMP-009 point 5) as long as a type is left for each piece the patterns want after it. |  |
| `at least` | 623 | The greater of two numbers. |  |
| `at most` | 628 | The smaller of two numbers. |  |
| `alone types` | 633 | Each type alone, in order. |  |
| `too few args` | 639 | The diagnostic of a type followed by fewer types than its parameters. |  |
| `named alone` | 644 | A name standing alone: a variable, or a type, any value of it when it has parameters (FR-COMP-013 point 1). |  |
| `alone applied` | 653 | A type written alone: a new variable for each of its parameters. |  |
| `fresh vars` | 658 | n new variables. |  |
| `named head` | 667 | A name: a variable when it is a parameter of the type being declared, one already seen, or one capital letter (spec, type variables); else the type the scope gives it. |  |
| `word head` | 674 | A name of one word that is no variable yet: a letter (`type letter`) is a new variable in the signature of a function, and is said in a part of a type, whose only variables are its parameters (`vars_closed`); any other word the type the scope gives it. |  |
| `no parameter` | 680 | The diagnostic of a letter in a constructor or a field that the type does not declare. |   |
| `found head` | 683 | The type the scope gives a name, with what finding it says. |  |
| `new var` | 688 | A new variable for a letter. |  |
| `said` | 693 | One diagnostic more. |  |
| `said all` | 696 | The diagnostics of a lookup. |  |
| `type named` | 701 | The type symbol of a name, by the tiers of the scope; with the word of a module in front of it, of that module (ADR-0028). |  |
| `type in trie` | 710 | A type by its word in the trie a walk reads: the edge of the word, then `declarations of` among the types. |  |
| `callee head` | 716 | The head of a type a lookup found: its parameters, and the most it takes; none for several. |  |
| `applied` | 724 | A type symbol with its arguments, as a source writes it. A built-in type whose word means another type in the registry (`decl type word`: `Byte` and the other integer words are `Int`, `Float` is `Real`, `Unit` is `()`, `Actor` an agent) is that type; `Tensor` alone is a tensor of any element. A word that means itself is its row. |  |
| `meaning of` | 729 | The type a built-in word means by `decl type word`: a tensor, itself, or another type of the registry. |  |
| `means itself` | 739 | Whether a built-in word means its own row: a word the registry gives no meaning (`TyVar` of itself), or the first word of a primitive type (`Int` of the integer words). |  |
| `prim word` | 745 | The word of the row of a primitive type of the registry: the first of the primitive types whose meaning it is (`prim type names`, `decl type word`). |  |
| `prim word in` | 748 | The first word of a list whose meaning is a type. |  |
| `tensor type` | 756 | A tensor: its element, each dimension a size or a variable (FR-COMP-022: `U8`, `Byte`, `U16` and `U32` are their own widths as an element). |  |
| `element type` | 766 | The element of a tensor: a packed word is its own row; any other type is read as one type. |  |
| `packed type` | 772 | A packed element is the row of its width, not `Int` (FR-COMP-022); the registry gives it as the word of that row. |  |
| `dims of` | 778 | The dimensions of a tensor: a number a size, a word a variable of the signature. |  |
| `registry named` | 788 | A built-in type by the name of its row. |  |
| `registry type` | 795 | A type of the registry: each word of a type the type of that row of the built-ins (the words of the registry are meanings already: `U8` in a tensor is the packed byte), a word of one capital letter a variable; an unknown (`TyUnknown`) any type, a new variable; a name of a type with parameters written alone takes new variables. |  |
| `tensor dim` | 826 | A dimension the registry writes: a number written as its digits is a size, a word a variable. |  |
| `fresh var` | 831 | A new variable. |  |
| `registry word` | 835 | A word of a type of the registry, with its arguments. |  |
| `registry var` | 842 | The variable a letter of the registry has. |  |
| `registry applied` | 847 | A type of the registry by its row with its arguments; with none written and parameters, a new variable for each. |  |
| `fresh applied` | 853 | A type with a new variable for each of its n parameters. |  |
| `var number` | 861 | A variable by its spelling: the number it has, or a new one. |  |
