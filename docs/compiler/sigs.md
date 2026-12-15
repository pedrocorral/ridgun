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
| `signed with list` | 75 | The rows signed with the row of the type of lists, found once where every `Sight` is made; an internal error when the built-ins have none, so a `Sight` holds a row of the type of lists and never `Sym 0`. | One lookup for the whole stage, not one for each row (law 3). |
| `signed templates` | 84 | The templates of the names, every row but the types and the modules: the template of its signature, or of its row when it has none (a built-in the registry writes no type for, whose row has a hole for each operand). A reading of a row ends on a name, never on a type. | 1.1.68.75: starts from no template (A85). |
| `signed row template` | 89 | The template of one row put in the trie, under its own module and subject form. |  |
| `template of row` | 95 | The template of a row: that of its signature, else the words of its declaration. |  |
| `registry types of` | 100 | The types of the registry by the name of their row, each name with every type written for it. |  |
| `sign rows from` | 106 | The signatures of the rows from k to the last, the types read from the trie of the types, with the row of the type of lists found once. | 1.1.68.75: the trie of the types given apart (A85). |
| `sign row` | 111 | The signature of one row in the scope of its section, by its kind. |  |
| `list type of` | 119 | The type of lists: the row of the built-ins that spells it; nothing when the built-ins have none. |  |
| `sign decl` | 123 | One row, by its kind and what is written of it. |  |
| `signature put` | 131 | One signature into the map, by the number of its row. |  |
| `owner put` | 134 | The type a constructor or a field belongs to, by the number of its row. |  |
| `type signed` | 141 | A type: no parameter, the type applied to the variables its row writes; an internal error for a row of a type that writes none. |   |
| `vars list` | 148 | The variables k to n − 1, as types. |  |
| `Typed` | 156 | A type as its row writes it (3b): its parameters and, for a built-in type, the spelling of its row in the registry. | One home: 3b reads the parameters of a built-in type in the registry once; 3d never looks a type up by its text. |
| `type of row` | 158 | The type a row writes; nothing for a row that is no type or no row, which each reader says as an internal error at its place. | One lookup. |
| `typed of` | 163 | What a row writes, as a type; each kind of `Written` named. |   |
| `type most` | 173 | The most arguments a type takes: its parameters, and those of a built-in type that a written type may leave out (`types left out`, builtins). |  |
| `spelled left out` | 176 | The parameters a built-in type may leave out (`types left out`); none for a type of a source. |   |
| `Belongs` | 181 | The type a constructor or a field belongs to, with what its row writes, read once for the part. |   |
| `fn signed` | 189 | A function of a source: the signature first written is the row's; one written again for it joins its clauses (FR-COMP-005 point 3) and writes the same template and types, else it is said. A built-in: the type its row of the registry writes, with the template of its row; none when the registry writes it no type, or several. |  |
| `is signature item` | 197 | Whether an item of a function is a signature (`fn ::`, `op ::`, `idem ::`, `arch ::`). |  |
| `written fn` | 202 | The first signature of a function and what each signature written again says. |  |
| `other signature` | 211 | A signature written again for one row: what reading it says, and whether its template or types are others than the first's. |  |
| `item signature` | 218 | The signature of a `fn ::`, `op ::`, `idem ::` or `arch ::` item. |  |
| `open vars` | 223 | No variable yet; a letter makes a new one. |  |
| `first clause` | 227 | The items left of `=` in the first clause of a signature; none when it has no clause. |  |
| `patterns put` | 238 | Each run of types with the number of patterns the first clause writes for it: the items of the clause between the words of the template (FR-COMP-013 point 1). From a word the clause does not write, the runs keep no number. |  |
| `run end` | 249 | The slot of the template that ends a run of types; none at the end. |  |
| `patterns before` | 254 | The items of a clause before the next word of the template. |  |
| `slot written` | 263 | Whether an item of a clause writes a slot of the template: its word, its number, its mark. Each question asks one kind of node; the slot chooses which. |  |
| `word written` | 269 | Whether an item is the word of a slot. |  |
| `number written` | 273 | Whether an item is the number of a slot. |  |
| `mark written` | 277 | Whether an item is the mark of a slot. |  |
| `sig parts` | 283 | The row before `=>` as words of the name, each with its slot, and the types between them; a mark by its spelling in the table of marks, and an internal error for a mark the table does not have. |  |
| `slots signature` | 296 | The template and the `Sig`: each run of types cut into parameters, a hole for each; a last parameter written `T...` takes the rest (a hole too, read at stage 4); the types after `=>`. |  |
| `Shaped` | 306 | What the walk over the parts of a signature has made: the template, the parameters, the variables. |  |
| `part signed` | 308 | One part of a signature: a word of the template, or a run of types cut into parameters, a hole for each. |  |
| `final rest` | 315 | The type written `T...` at the end of the row, if any. |  |
| `cut final` | 322 | The parts without the last type when it is `T...`. |  |
| `types before final` | 328 | A run of types without its last one, `T...`, and the patterns of the run without its own. |  |
| `one less` | 333 | The patterns of a run without the one of its last parameter `T...`. |  |
| `final type` | 337 | The type of the last parameter `T...`, if any. |  |
| `final hole` | 343 | The hole of kind `Rest` of the last parameter `T...`, if any. | 1.1.68.79: `Rest` |
| `types span` | 347 | The span from the first type of a run to its last. |  |
| `registry fn` | 353 | A built-in function: the one type its row of the registry writes; its template stays the template of its row, which has a hole for each parameter. |  |
| `every sayable` | 367 | Whether a `Type` says each of these types of the registry. |  |
| `sayable` | 372 | A type of the registry a `Type` says: one of several types (`TyOneOf`) is a constraint the checker keeps (05), not a type. |  |
| `registry params` | 383 | The parameters of a built-in function by the registry; a last one `TyVariadic` takes the rest. |  |
| `ctor signed` | 398 | A constructor: a parameter for each type written after it, cut as a row is; the result is its type applied to the type's variables. A variant that writes only the name of another type in scope is a member of the union: a constructor of one parameter, that type (FR-COMP-005 point 4). A constructor of the registry: the fields its declaration in the registry writes. |  |
| `owned ctor` | 402 | A constructor with its owner; one whose owner no type names gets no signature (said where the name is read). |   |
| `ctor typed` | 406 | The signature of a constructor by what its row writes: a variant with no parts (a member or a constructor of none), a variant with parts, the constructor of a record (`record typed`), a constructor of the registry; an internal error for anything else. |  |
| `ctor fields` | 414 | A constructor of a source: a parameter for each piece of its parts, its type applied to the type's variables. |  |
| `record typed` | 424 | The constructor of a record: an operand for each field, the type of its field from the signature made before it, so each type written is read and said once; an internal error when a field has no signature. |   |
| `field result` | 431 | The type a field gives, added to the list; `Nothing` once one has no signature. |   |
| `member type` | 438 | The type a variant with no parts names, when it names a type in scope other than its own. |  |
| `member or ctor` | 444 | A variant with no parts: a member of the union when its word names another type in scope, else a constructor with no field. |  |
| `member held` | 454 | The type a member holds: the type its name means (`applied`), the type with its variables when it has parameters. |  |
| `registry ctor` | 460 | A constructor of a built-in type: its fields as the registry writes them. |  |
| `variant fields` | 471 | The fields of variant c of the built-in type named w; none for a variant the registry declares with none, or for `True` and `False`, the variants of the primitive type `Bool` (`prim ctor rows`). |  |
| `fields of variant` | 477 | The fields of the variant c. |  |
| `registry list` | 484 | Types of the registry read one after another, with their variables. |  |
| `field signed` | 491 | A field: one parameter, its record; its type is the types written after it, as one type. |  |
| `owned field` | 494 | A field with its owner, as `owned ctor`. |   |
| `field typed` | 498 | A field: one parameter, its record, and the type its parts write. |  |
| `owner of` | 510 | The type a constructor or a field belongs to, with its row (`Belongs`): the type of its declaration, or the type `expand type` names; none when that name names no type, said there; an internal error for a part with no owner. |  |
| `headed owner` | 516 | The owner a name read as a type gives: its row; none when the name was said; an internal error when it is read as a variable. |  |
| `belongs at` | 521 | The owner of a part with what its row writes; an internal error when the row is no type. |   |
| `named vars` | 529 | The variables named by the parameters of a type, in their order, and no other (`vars_closed`). |  |
| `numbered names` | 532 | Each spelling with its number from k on. |  |
| `one type` | 539 | A type that stands alone: an argument, an element, a part of a tuple, a parameter of a function. |  |
| `listed` | 550 | A list: the list symbol applied to the type its brackets hold. |  |
| `tupled` | 555 | A tuple written with commas: one type for each part. |  |
| `function type` | 561 | A function type: its parameters cut as a row, and its result. |  |
| `run type` | 569 | The types side by side that make one type: one, or the tuple of several (FR-COMP-008); a type with its arguments beside another is in parentheses (FR-COMP-008 point 1). |  |
| `beside said` | 577 | Said when a piece with its arguments stands beside another in one type. |  |
| `run pieces` | 586 | A run of the inputs of a function, by the patterns of its first clause (FR-COMP-013 point 1): as many types as patterns, or more patterns, is each type alone; with more types, a type with parameters takes its arguments from the types after it. A pattern may bind a sequence of inputs (FR-COMP-008: the inputs are a sequence), so more types than patterns is no fault here. |  |
| `pieces` | 596 | A row of types cut by the parameters of their names (FR-COMP-008, FR-COMP-013), with the number of pieces the patterns still want, if any. |  |
| `headed pieces` | 606 | The piece a name starts: alone with a new variable for each parameter when no type follows it; with the arguments it takes from the types after it; a variable; the error. |  |
| `args taken` | 622 | How many of the r types after a name it takes: its parameters, and those it may leave out (FR-COMP-009 point 5) as long as a type is left for each piece the patterns want after it. |  |
| `at least` | 626 | The greater of two numbers. |  |
| `at most` | 631 | The smaller of two numbers. |  |
| `alone types` | 636 | Each type alone, in order. |  |
| `too few args` | 642 | The diagnostic of a type followed by fewer types than its parameters. |  |
| `named alone` | 647 | A name standing alone: a variable, or a type, any value of it when it has parameters (FR-COMP-013 point 1). |  |
| `alone applied` | 656 | A type written alone: a new variable for each of its parameters. |  |
| `fresh vars` | 661 | n new variables. |  |
| `named head` | 670 | A name: a variable when it is a parameter of the type being declared, one already seen, or one capital letter (spec, type variables); else the type the scope gives it. |  |
| `word head` | 677 | A name of one word that is no variable yet: a letter (`type letter`) is a new variable in the signature of a function, and is said in a part of a type, whose only variables are its parameters (`vars_closed`); any other word the type the scope gives it. |  |
| `no parameter` | 683 | The diagnostic of a letter in a constructor or a field that the type does not declare. |   |
| `found head` | 686 | The type the scope gives a name, with what finding it says. |  |
| `new var` | 691 | A new variable for a letter. |  |
| `said` | 696 | One diagnostic more. |  |
| `said all` | 699 | The diagnostics of a lookup. |  |
| `type named` | 704 | The type symbol of a name, by the tiers of the scope; with the word of a module in front of it, of that module (ADR-0028). |  |
| `type in trie` | 713 | A type by its word in the trie a walk reads: the edge of the word, then `declarations of` among the types. |  |
| `callee head` | 720 | A reading among types ends on a type row: its parameters and the most arguments it takes; an internal error at the place read when the row is no type, never a type of no parameter. |  |
| `applied` | 730 | A type symbol with its arguments: a built-in type by the spelling its row writes (`decl type word`), a type of a source as itself; an internal error for a row that is no type. |  |
| `meaning of` | 736 | The type a built-in word means by `decl type word`: a tensor, itself, or another type of the registry. |  |
| `means itself` | 746 | Whether a built-in word means its own row: a word the registry gives no meaning (`TyVar` of itself), or the first word of a primitive type (`Int` of the integer words). |  |
| `prim word` | 752 | The word of the row of a primitive type of the registry: the first of the primitive types whose meaning it is (`prim type names`, `decl type word`). |  |
| `prim word in` | 755 | The first word of a list whose meaning is a type. |  |
| `tensor type` | 763 | A tensor: its element, each dimension a size or a variable (FR-COMP-022: `U8`, `Byte`, `U16` and `U32` are their own widths as an element). |  |
| `element type` | 773 | The element of a tensor: a packed word is its own row; any other type is read as one type. |  |
| `packed type` | 779 | A packed element is the row of its width, not `Int` (FR-COMP-022); the registry gives it as the word of that row. |  |
| `dims of` | 785 | The dimensions of a tensor: a number a size, a word a variable of the signature. |  |
| `registry named` | 795 | A built-in type by the name of its row. |  |
| `registry type` | 802 | A type of the registry: each word of a type the type of that row of the built-ins (the words of the registry are meanings already: `U8` in a tensor is the packed byte), a word of one capital letter a variable; an unknown (`TyUnknown`) any type, a new variable; a name of a type with parameters written alone takes new variables. |  |
| `tensor dim` | 833 | A dimension the registry writes: a number written as its digits is a size, a word a variable. |  |
| `fresh var` | 838 | A new variable. |  |
| `registry word` | 842 | A word of a type of the registry, with its arguments. |  |
| `registry var` | 851 | The variable a letter of the registry has. |  |
| `registry applied` | 856 | A type of the registry by its row with its arguments; with none written and parameters, a new variable for each. |  |
| `fresh applied` | 862 | A type with a new variable for each of its n parameters. |  |
| `var number` | 870 | A variable by its spelling: the number it has, or a new one. |  |
