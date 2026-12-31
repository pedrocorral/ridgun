# src/main/ridgun/lib/front/meaning/sigs.ridgun: function reference

Stage 3d of 04, the signatures (1.1.68.68, 08 step 2e, TASK-0190): each written type read once, in the scope of the section that writes it, into a `Type` (03 §3), and the `Sig` of every row that has one. A name of a type is found by the tiers of the scope (`declarations of`, front/meaning/scope); a letter is a variable: a new one in the signature of a function, and in a part of a type only a parameter the type declares (FR-COMP-008 point 1; FINDINGS E123); the constructor of a record takes the types of its fields from their signatures (E124); a type with parameters written alone stands for any value of it, and followed by types takes its arguments from them, the inputs of a function grouped by the patterns of its first clause (FR-COMP-013 point 1, A64); a built-in type may leave out its last parameters (`types left out`, A75). A built-in has the type its row of the registry writes (A65, A66). The trie gets every row but the types here, with its template as cut (`signed templates`, A62, A63). `ridgunc dump --stage 3d` prints it (sigsdump); `tests/runtime/run-sigs.sh` reads every source of the repository through it.

| Function or type | Line | What it does | Notes |
|---|---|---|---|
| `Sight` | 42 | What a written type is read with: the rows, the templates of the types, the scope of its section, the type of lists. The types of a row of the registry are in its row. |
| `Vars` | 48 | The variables of the signature being read, by their spelling; the number the next one gets; whether only the parameters of a type are variables (`vars_closed`: its constructors and fields) or a letter makes a new one (a function, a built-in). What was said stands in the outcome of the reading, not here (E990). |  |
| `Head` | 52 | What a name of a type is: variable k; a type symbol with the number of its parameters; nothing (said where it was read). |  |
| `Piece` | 56 | A type of a row as cut, whether it was written as a name with its arguments, and the place of its first type (`piece_at`). |  1.1.68.111: `piece_at` |
| `SigPart` | 60 | A part of the row of a signature before `=>`: a word of the name, or the types side by side between two words. |  |
| `signatures of` | 67 | The signatures of every row, from the rows, the scope of each section and the templates of the types; the constructors of the records `expand type` adds fields to (`records expanded`); then the templates of the program, the types first. | 1.1.68.75: the names in a trie of their own (ASSUMPTIONS A85).; 1.1.68.114: `records expanded` |
| `program names` | 75 | The names of the program, from the rows as they stand once each declaration is of its function. | |
| `declaration met` | 96 | — | |
| `by types` | 107 | — | |
| `declaration given` | 111 | Row k is of the function of row e, declared before: its lines are lines of that one after its own, and the row goes, with its signature. | |
| `records expanded` | 76 | `expand type` adds fields to a record (FR-COMP-005 point 2): its constructor takes a value for each field of the record, those of its declaration, then those each expansion adds, in the order of the rows; signed after the walk, as the owner of an added field is found by its name at 3d. | 1.1.68.114 |
| `added fields` | 80 | The fields `expand type` declared, by the number of the type that owns them, the last first. | 1.1.68.114 |
| `added field` | 85 | One row into those: a field whose owner is named, under the type 3d found. | 1.1.68.114 |
| `is named owner` | 91 | True for an owner written by name (`expand type`). | 1.1.68.114 |
| `record expanded` | 97 | The constructor of a record signed again with the fields added to it after its own; a type of variants has no constructor of a record, and its added fields change none. | 1.1.68.114 |
| `fields in order` | 105 | The fields of a record in order: those of its declaration, then those each expansion added, in the order of the rows (`added` holds them the last first). The one home of that order: 3d signs the constructor by it, and `record layouts` gives it to the stages after. |  |
| `record layouts` | 109 | Each record type, by its number, with its constructor and its fields in order. |  |
| `record layout` | 114 | — |  |
| `record ctor of` | 122 | The row of the constructor of a record, after the rows of its fields, with the fields it writes. | 1.1.68.114 |
| `signed with list` | 141 | The rows signed with the row of the type of lists, found once where every `Sight` is made; an internal error when the built-ins have none, so a `Sight` holds a row of the type of lists and never `Sym 0`. | One lookup for the whole stage, not one for each row (law 3). |
| `nothing signed` | 145 | — | 1.1.68.169 |
| `signed names` | 157 | The templates of the names, every row but the types and the modules: the template of its signature, or of its row when it has none (a built-in the registry writes no type for, whose row has a hole for each operand). The types are in a trie of their own (`type templates`), read where a type is written: a reading of a row ends on a name, never on a type (04, the trie of templates), and a type and a constructor of one spelling are not one name read twice. A member of a union is written as a constructor of one part, a value of its type (`Int n`, FR-COMP-005 point 4), unless its type has a constructor of its words: then that constructor reads them (`Cfg h p` of a record, `Timeout` of the registry, `NotFound p`), its value is a value of the member, and stage 5 gives it to the union by its symbol; read as both, the words would have two readings. | 1.1.68.169 |
| `ctor keys` | 164 | Every constructor by the number of its type and its words (`ctor keyed`), for `member owned`. | 1.1.68.124 |
| `ctor keyed` | 171 | The key of a constructor: the number of its type and its words. | 1.1.68.124 |
| `member owned` | 175 | Whether the type a member of a union holds has a constructor of the member's words: then the member is no name of the trie. | 1.1.68.124 |
| `signed name` | 183 | — | 1.1.68.169 |
| `signed slots` | 191 | The template of a symbol as signed: its signature's, or its row's when it has none; what a local alias of a constructor takes after its word (`aliases entered`). | the repairs of step 5 ordered by the review |
| `slots of row` | 197 | The template of a row: that of its signature, else the words of its declaration. |  |
| `sign rows from` | 201 | The signatures of the rows from k to the last, the types read from the trie of the types, with the row of the type of lists found once. | 1.1.68.75: the trie of the types given apart (A85). |
| `sign row` | 206 | The signature of one row in the scope of its section, by its kind. |  |
| `sign decl` | 214 | One row, by its kind and what is written of it. |  |
| `alias signed` | 227 | A local alias writes no signature: its word reads the type it stands for. When the scope of its section has no such type, it is said at the alias. Its constructor is the type's of the same name, when the type has one. |  |
| `signature put` | 233 | One signature into the map, by the number of its row. |  |
| `owner put` | 236 | The type a constructor or a field belongs to, by the number of its row. |  |
| `ctor put` | 240 | Constructor k among those of its type, whether the declaration of the type writes it or an `expand type`. | — |
| `type signed` | 247 | A type: no parameter, the type applied to the variables its row writes; an internal error for a row of a type that writes none. |   |
| `vars list` | 254 | The variables k to n − 1, as types. |  |
| `type most` | 261 | The most arguments a type takes: its parameters, and those of a built-in type that a written type may leave out (`types left out`, builtins). |  |
| `spelled left out` | 264 | The parameters a built-in type may leave out (`types left out`); none for a type of a source. |   |
| `Belongs` | 269 | The type a constructor or a field belongs to, with what its row writes, read once for the part. |   |
| `fn signed` | 277 | A function of a source: the signature first written is the row's; one written again for it joins its clauses (FR-COMP-005 point 3) and writes the same template and types, else it is said. A built-in: the type its row of the registry writes, with the template of its row; none when the registry writes it no type, or several. |  |
| `signed lines` | 338 | The signatures of a function in the order written, each with its clauses, from its lines, the last written first: a clause under a signature and one at the level of the file after it are clauses of it alike. | |
| `line signed` | 342 | The signatures read so far, and the clauses after the line in hand that wait for theirs. | |
| `written fn` | 291 | The first signature of a function, with the places of its parameters, and what each signature written again says. |  |
| `signed again` | 296 | The first signature of a row, when each written again for it has been compared with it. | — |
| `cut put` | 300 | A signature and the places of its parameters, put at its row. | — |
| `written otherwise` | 309 | What is said when the template or the types of a signature written again are others than the first's. | — |
| `no signature` | 331 | An item asked for its signature that writes none. | |
| `Cut` | 316 | A signature read from its row, and the place (`place key`) of each of its parameters: that of the first type of its piece (FR-COMP-013 point 1), where stage 4 binds the parameter. | 1.1.68.111 |
| `item signature` | 319 | The signature of a `fn ::`, `op ::`, `idem ::` or `arch ::` item, with the places of its parameters (`Cut`). |  1.1.68.111: gives `Cut` |
| `open vars` | 329 | No variable yet; a letter makes a new one. |  |
| `first clause` | 333 | The items left of `=` in the first clause of a signature; none when it has no clause. |  |
| `patterns put` | 372 | Each run of types with the number of patterns the first clause writes for it: the items of the clause between the words of the template (FR-COMP-013 point 1). From a word the clause does not write, the runs keep no number. |  |
| `run end` | 383 | The slot of the template that ends a run of types; none at the end. |  |
| `patterns before` | 388 | The items of a clause before the next word of the template. |  |
| `slot written` | 397 | Whether an item of a clause writes a slot of the template: its word, its number, its mark. Each question asks one kind of node; the slot chooses which. |  |
| `word written` | 403 | Whether an item is the word of a slot. |  |
| `number written` | 407 | Whether an item is the number of a slot. |  |
| `mark written` | 411 | Whether an item is the mark of a slot. |  |
| `sig parts` | 419 | The row before `=>` as words of the name, each with its slot, and the types between them; a mark by its spelling in the table of marks, and an internal error for a mark the table does not have. The run of types being read is its own list (`run closed`). |  |
| `run closed` | 428 | The run of types being read closed into the parts, in its order, when it has a type: the run is its own list, held only by `sig parts`, each type put in front of it in place, reversed once here, so a row of n types costs n (a run kept inside the parts is shared and copied at each type). | 1.1.68.102 |
| `slots signature` | 434 | The template and the `Sig`: each run of types cut into parameters, a hole for each; a last parameter written `T...` takes the rest (a hole too, read at stage 4); the types after `=>`; the place of each parameter. |  |
| `result signed` | 441 | The last parameter `T...`, then the types after `=>`, read with the variables of the parameters. | — |
| `cut signed` | 446 | The signature of what was read: its template, its types, its variables, and the place of each parameter. | — |
| `Shaped` | 452 | What the walk over the parts of a signature has made: the template, the parameters, the place of each, the variables. |  |
| `part signed` | 454 | One part of a signature: a word of the template, or a run of types cut into parameters, a hole for each. |  |
| `shape grown` | 459 | The pieces of a run of types put after what the walk has: a hole, a parameter and a place for each. | — |
| `final rest` | 464 | The type written `T...` at the end of the row, if any. |  |
| `cut final` | 471 | The parts without the last type when it is `T...`. |  |
| `before final` | 477 | A run of types without its last one, `T...`, and the patterns of the run without its own. |  |
| `one less` | 482 | The patterns of a run without the one of its last parameter `T...`. |  |
| `final type` | 486 | The type of the last parameter `T...`, if any. |  |
| `final hole` | 490 | The hole of kind `Rest` of the last parameter `T...`, if any. | 1.1.68.79: `Rest` |
| `rest place` | 494 | The place of the last parameter written `T...`, if any. | 1.1.68.111 |
| `place of types` | 498 | The span from the first type of a run to its last. |  |
| `registry fn` | 504 | A built-in function: the one type its row of the registry writes; its template stays the template of its row, which has a hole for each parameter. |  |
| `choices put` | 512 | The types a row of the registry may have, when it writes several or one of several: stage 5 chooses among them, and a place one of several types is a variable with its set. |  |
| `registry sig` | 516 | A type of the registry as a signature: a function its parameters and result, any other a value. |  |
| `every sayable` | 521 | Whether a `Type` says each of these types of the registry. |  |
| `sayable` | 526 | A type of the registry a `Type` says: one of several types (`WOneOf`) is a constraint the checker keeps (05), not a type; every form of `RowType` named. |  |
| `registry params` | 544 | The parameters of a built-in function by the registry; a last one `TyVariadic` takes the rest. |  |
| `ctor signed` | 555 | A constructor: a parameter for each type written after it, cut as a row is; the result is its type applied to the type's variables. A variant that writes only the name of another type in scope is a member of the union: a constructor of one parameter, that type (FR-COMP-005 point 4). A constructor of the registry: the fields its declaration in the registry writes. |  |
| `owned ctor` | 559 | A constructor with its owner; one whose owner no type names gets no signature (said where the name is read). |   |
| `ctor typed` | 564 | The signature of a constructor by what its row writes: a variant with no parts (a member or a constructor of none), a variant with parts, the constructor of a record (`record typed`), a constructor of the registry; an internal error for anything else. |  |
| `ctor fields` | 577 | A constructor of a source: a parameter for each piece of its parts, its type applied to the type's variables. |  |
| `ctor signature` | 581 | The signature of a constructor: a hole and a parameter for each piece, and its type applied to the variables of the type. | — |
| `record typed` | 588 | The constructor of a record: an operand for each field, the type of its field from the signature made before it, so each type written is read and said once; an internal error when a field has no signature. |   |
| `field result` | 595 | The type a field gives, added to the list; `Nothing` once one has no signature. |   |
| `member type` | 603 | The type a variant with no parts names, when it names a type in scope other than its own. It is a reading tried: a name that reads as no type is a constructor of its own. |  |
| `named member` | 611 | Real`) is a member too: the value of that type goes where the union is expected (TS-COMP-042). It is a reading tried: when anything is said of the part, the constructor is read with it, and says it. |  |
| `member alone` | 622 | Whether a part is one type, and it is type m. | — |
| `member or ctor` | 626 | A variant with no parts: a member of the union when its word names another type in scope, else a constructor with no field. |  |
| `member signed` | 640 | A member of a union signed: a constructor of one part, the type it holds. | — |
| `member held` | 648 | The type a member holds: the type its name means (`applied`), the type with its variables when it has parameters. |  |
| `registry ctor` | 654 | A constructor of a built-in type: its fields as the registry writes them. |  |
| `registry signature` | 662 | The signature of a constructor of the registry, from the types of its fields. | — |
| `registry list` | 684 | Types of the registry read one after another, with their variables. |  |
| `field signed` | 688 | A field: one parameter, its record; its type is the types written after it, as one type. |  |
| `owned field` | 691 | A field with its owner, as `owned ctor`. |   |
| `field typed` | 696 | A field: one parameter, its record, and the type its parts write. |  |
| `field signature` | 709 | The signature of a field: its record to its type, read with the variables of the record. | — |
| `owner of` | 717 | The type a constructor or a field belongs to, with its row (`Belongs`): the type of its declaration, or the type `expand type` names; none when that name names no type, said there; an internal error for a part with no owner. |  |
| `headed owner` | 723 | The owner a name read as a type gives: its row; none when the name was said; an internal error when it is read as a variable. |  |
| `belongs at` | 728 | The owner of a part with what its row writes; an internal error when the row is no type. |   |
| `named vars` | 736 | The variables named by the parameters of a type, in their order, and no other (`vars_closed`). |  |
| `numbered names` | 739 | Each spelling with its number from k on. |  |
| `one type` | 746 | A type that stands alone: an argument, an element, a part of a tuple, a parameter of a function. |  |
| `listed` | 758 | A list: the list symbol applied to the type its brackets hold. |  |
| `tupled` | 761 | A tuple written with commas: one type for each part. |  |
| `function type` | 764 | A function type: its parameters cut as a row, and its result. |  |
| `run type` | 770 | The types side by side that make one type: one, or the tuple of several (FR-COMP-008); a type with its arguments beside another is in parentheses (FR-COMP-008 point 1). |  |
| `row typed` | 774 | A row cut into pieces, as one type. | — |
| `row cut` | 781 | A row of types with the brackets of its shapes looked at, cut by the parameters of its names. | — |
| `beside said` | 784 | Said when a piece with its arguments stands beside another in one type. |  |
| `run pieces` | 793 | A run of the inputs of a function, by the patterns of its first clause: as many types as patterns, or more patterns, is each type alone; else the row cut by `pieces`, not as all of one type. | 1.1.68.122 |
| `run cut` | 797 | The types of a run, each alone when there are as many patterns, else cut by the parameters of their names. | — |
| `bracketed` | 806 | The types of a run where each type written with a shape has its element and its sizes in brackets: one that a group in parentheses touches, `Tensor(Int, 2)`, is said once, and it and its group are one type in error, so nothing that follows from the group is said of the run (FR-COMP-020 point 1). It is the row that has the shape (`shaped row`), so another type keeps its argument there: `Box(Int)` is `Box (Int)` (FR-COMP-008). | — |
| `next bracketed` | 810 | The first type of those left, and the ones after it: without the group, when it stands for the brackets. | — |
| `unread types` | 817 | What is left of a row, as the one item to go on from: none when nothing is left, so nothing is asked of an empty rest. | — |
| `brackets wanted` | 824 | What is said of a type written with a shape that a group in parentheses touches. The type is the one the scope gives the name, so a type of the program called `Tensor` keeps its argument there; a letter of the signature is no such type. The name is a reading tried: one that reads as no type is said where the type is read. | — |
| `told once` | 832 | It is not said again of a group in which the parser said what starts no type. | — |
| `group written` | 838 | Whether a type is written as a group in parentheses, of one type or of several. | — |
| `reads as error` | 851 | Whether the parser said, somewhere in a type, what starts no type: that is told once. | — |
| `pieces` | 865 | A row of types cut by the parameters of their names (FR-COMP-008, FR-COMP-013), told whether the row is all of one type (inside parentheses or brackets, or a result). | 1.1.68.122 |
| `next piece` | 869 | The first piece of the types left, the types after it, and the variables; `single` when it is the first of a row all of one type. | — |
| `piece alone` | 876 | A type written with none of its arguments beside it, as a piece. | — |
| `piece of` | 880 | A piece with the place of the type it was written at. | — |
| `headed piece` | 884 | A name with the types it takes from those after it; a name that wants more than there are ends the row. | — |
| `args taken` | 897 | How many of the r types after a name it takes: its parameters; those it may leave out too (FR-COMP-009 point 5, `(Agent In Out S)`) only when the name and its types are all of one type and they are written. | 1.1.68.122 |
| `alone types` | 902 | Each type alone, in order. |  |
| `too few args` | 905 | The diagnostic of a type followed by fewer types than its parameters. |  |
| `named alone` | 910 | A name standing alone: a variable, or a type, any value of it when it has parameters (FR-COMP-013 point 1). |  |
| `head alone` | 914 | The type of a name that stands alone. | — |
| `alone applied` | 920 | A type written alone: a new variable for each of its parameters. |  |
| `fresh vars` | 925 | n new variables. |  |
| `fresh put` | 921 | — | |
| `named head` | 934 | A name: a variable when it is a parameter of the type being declared, one already seen, or one capital letter (spec, type variables); else the type the scope gives it. |  |
| `word head` | 941 | A name of one word that is no variable yet: a letter (`word class` of the lexer: a variable letter) is a new variable in the signature of a function, and is said in a part of a type, whose only variables are its parameters (`vars_closed`); any other word the type the scope gives it. |  |
| `no parameter` | 947 | The diagnostic of a letter in a constructor or a field that the type does not declare. |   |
| `found head` | 950 | The type the scope gives a name, with what finding it says. |  |
| `new var` | 953 | A new variable for a letter. |  |
| `type named` | 960 | The type symbol of a name, by the tiers of the scope; with the word of a module in front of it, of that module (ADR-0028). |  |
| `type named in` | 967 | The type symbol of the word w, in the module the words before it name, or by the tiers when there is none before it. | 1.1.68.174 |
| `type in trie` | 975 | A type by its word in the trie a walk reads: the edge of the word, then `declarations of` among the types. |  |
| `no type here` | 981 | The fault of a word that names no type of the scope, with what is written now when a version removed the type (`removed names`, surface). | 1.1.68.171 |
| `callee head` | 985 | A reading among types ends on a type row: its parameters and the most arguments it takes; an internal error at the place read when the row is no type, never a type of no parameter. |  |
| `type applied` | 995 | A type symbol with its arguments, as a source writes it. A built-in type whose word means another type in the registry (`decl type word`: `Byte` and the other integer words are `Int`, `Float` is `Real`, `Unit` is `()`, `Actor` an agent) is that type; a shaped type alone (the form of its row) is a tensor of any element. A word that means itself is its row. | — |
| `any element` | 1003 | A shaped type written alone: a tensor of any element and any shape. | 1.1.68.102 |
| `meaning of` | 1008 | The type a built-in word of a plain row means by `decl type word`: itself, or another type of the registry. |  |
| `means itself` | 1015 | Whether a built-in word means its own row: a word the registry gives no meaning (`TyVar` of itself), or the first word of a primitive type (`Int` of the integer words). |  |
| `tensor type` | 1023 | A shape form in a signature, a line of two leaves (ASSUMPTIONS A103): its head (`tensor head`, the tensor and its element; FR-COMP-022: `U8`, `Byte`, `U16` and `U32` are their own widths as an element), and its sizes (`type sizes`). |  |
| `type sizes` | 1028 | The sizes of a shape form in a signature (FR-COMP-010 point 1): each size by `type size`; a rank `k` is k free sizes (`free dims`); a rank that is no number above 0 is said. | 1.1.68.101, ASSUMPTIONS A104 |
| `tensor head` | 1037 | The head of a shape form: its name must name a shaped row of the registry (`shaped row`; `Box[..]` and a plain type of the program are said here), and the type of its element is read; the tensor and its element. Stage 4 reads the head of a shape form written in a body with it, the one reader of written types. | 1.1.68.101, ASSUMPTIONS A103 |
| `head shaped` | 1041 | The type of the name of a shape form, with the type of its element. | — |
| `no shape here` | 1048 | What is said of an element and sizes written after a name that is no tensor type. | — |
| `element allowed` | 1053 | The head of a tensor whose elements it may hold: the tensor of a graphics processor holds numbers only, known where its type is written; any other holds any type. | — |
| `may be number` | 1059 | Whether a type is a number, or may yet be one: a variable of the signature, a type said in error. | — |
| `tensor of` | 1066 | The tensor type of a head and its sizes; none for a head that was said. |   |
| `element type` | 1070 | The element of a tensor: a packed word is its own row; any other type is read as one type. |  |
| `packed meant` | 1076 | A packed element is the row of its width, not `Int` (FR-COMP-022). | 1.1.68.175 |
| `type size` | 1081 | A size of a type: a number by `number dim`, a word by `word dim`; any other atom is said at it, "a size of a type is a number, `_` or a name". | 1.1.68.101, ASSUMPTIONS A104 |
| `number dim` | 1088 | A size of a type by its number: `0` a free size, any other that size. |   |
| `word dim` | 1094 | A size of a type by its word: `_` a free size, any other the variable of that name. |   |
| `free dim` | 1102 | A free size: a variable of its own, which no other size names. | 1.1.68.101, ASSUMPTIONS A104 |
| `free dims` | 1106 | A rank: as many free sizes, in order (`Tensor[Byte^4]`, FR-COMP-010 point 1). | 1.1.68.101, ASSUMPTIONS A104 |
| `registry type` | 1119 | A type of the registry: each word of a type the type of that row of the built-ins (the words of the registry are meanings already: `U8` in a tensor is the packed byte), a word of one capital letter a variable; an unknown (`TyUnknown`) any type, a new variable; a name of a type with parameters written alone takes new variables. |  |
| `registry tensor` | 1139 | A tensor of the registry: its element, then its sizes. | — |
| `prim registry type` | 1147 | A primitive type of the registry (`WInt`, `WReal`, `WChar`, `WString`, `WBool`): the row of its word; an internal error when no primitive word means it. |  |
| `registry dims` | 1153 | The sizes the registry writes, in order, by `registry dim`. |   |
| `registry dim` | 1159 | A size the registry writes: its digits a number, any other a word, read as those of a type (`number dim`, `word dim`). |   |
| `fresh var` | 1164 | A new variable. |  |
| `registry word` | 1168 | A word of a type of the registry, with its arguments. |  |
| `registry var` | 1177 | The variable a letter of the registry has. |  |
| `registry applied` | 1182 | A type of the registry by its row with its arguments; with none written and parameters, a new variable for each. |  |
| `var number` | 1196 | A variable by its spelling: the number it has, or a new one. |  |

**Why a kind of part goes from the types that hold it to those that name it (`kinds held`; FR-COMP-047 point 11; FINDINGS E715).** Whether a declared type holds a
`mut` field, a function or a part with no text was asked of every type again until no type joined, so a chain of n types written from the
outside in took n rounds of n types; the functions held in tensors repeated that whole search inside another. It is one question of a
graph: what a row rests on is a value (`KindRests`), read once, and the walk of `common/graph` goes each type once and each name once. What a
kind says of a leaf (a function, a tensor, a parameter) is all that differs from one kind to another.

## `lib/front/meaning/signing.ridgun` (177 lines)

What stage 3d gives, the signature of each row (03 §4), and what is asked of it: the signatures of a symbol, the constructors of a name, and the declared types that hold a kind of part. `sigs` makes it; every stage to its right reads it here. The signature of a row: its template, a hole for each parameter, its `Sig`, and the number of each variable by the name it is written with (`T`, `n`): a type written in a clause is read with the variables of its signature (ASSUMPTIONS A103). Stage 3d: the signature of each row that writes one, by the number of the row; the owner of each constructor and field; the constructors of each type, by its number, the last first; the constructors that are members of a union (FR-COMP-005 point 4); the templates of the names of the program, every row but the types and the modules; the place of each parameter written; the types of a row of the registry that writes several (`choices put`); the templates of the types.

| Function or type | Line | What it does |
|---|---|---|
| `Signature` | 24 | The signature of a row: its template, a hole for each parameter, its `Sig`, and the number of each variable by the name it is written with (`T`, `n`): a type written in a clause is read with the variables of its signature (ASSUMPTIONS A103). |
| `Signed` | 29 | Stage 3d: the signature of each row that writes one, by the number of the row; the owner of each constructor and field; the constructors of each type, by its number, the last first; the constructors that are members of a union (FR-COMP-005 point 4); the templates of the names of the program, every row but the types and the modules; the place of each parameter written; the types of a row of the registry that writes several (`choices put`); the templates of the types. |
| `NamesSigned` | 40 | What stage 4 reads the functions with: the scope of each section, the signatures, and the names a program may write, as templates: every row but the types and the modules, and the types. No stage after it meets a name, so the templates go with this value when the last function is read, and only the signatures go on. |
| `RowsSigned` | 43 | What stage 3d gives: the rows and the lines of the functions, each declaration of a function under its one row, and what stage 4 reads them with. |
| `KindRests` | 47 | What says whether a type holds a kind of part: whether it holds one as it is written, and the types it names, by number, any of which may hold one. |
| `kind here` | 49 | A part that is of the kind, or is not, and rests on nothing. |
| `function leaf` | 53 | A type is one of a function, or is not; a type inside it is asked for itself. |
| `kinds held` | 63 | A declared type holds a kind of part when a row of it is marked (`seed`: a `mut` field) or when a part one of its rows puts in it holds that kind. What each row rests on is read once, and the kind goes from each type that holds it to those that name it (`own`: the built-in types that are of the kind), each type once: a chain of types costs its length, in whatever order they are written. A parameter of a declared type holds nothing there; the arguments a use gives it are read at the use. |
| `row rests` | 71 | What the row k of type t puts in it, and what that rests on. |
| `naming noted` | 76 | The types a row names, each with the type that names it. |
| `rests joined` | 79 | What two parts rest on, together. |
| `declared leaf` | 83 | A leaf inside a declared type: a parameter of the type is none. |
| `loose types` | 90 | The types a value of which may be a word: those given, and each union with a member that is one of them, as a value of a member is a value of the union as it is (ADR-0039). |
| `kinds with parts` | 98 | The types none of whose values is without parts, by their numbers: those given, and each that has constructors, all with parts. A union has such a value when a member is of a type that is not among them, as a value of a member is a value of the union as it is. A text has no parts, so its type is not among them, nor is a union a text is a value of. |
| `bare constructor` | 107 | Whether a value of constructor k may be a block of no parts: it takes none; or it is a member whose type may have such a value, or is not known. |
| `union noted` | 114 | The union member k is of, put with each type the member names. |
| `member named` | 120 | The type a member holds, with the union it is a member of; one with no name of its own holds no word a program names. |
| `owner parts` | 127 | The types a row puts in its owner: the type of a field (what reading it gives), the parts of a constructor. |
| `holds part` | 133 | Whether a type holds a part of the kind, `known` the types that do. |
| `kind rests` | 140 | What a type rests on for a kind of part: the type it names, a list, a tuple and the arguments of a type what those inside do, and any other (a function, a tensor, a parameter) what the kind says of it. |
| `mutable types` | 149 | The declared types a `mut` field or a part of a mutable type makes mutable (FR-COMP-037). A function holds what it captured, which its type does not say; a tensor keeps its own rule (point 6). |
| `row sigs` | 153 | The signatures of a symbol: of its row, or each type the registry writes for it. |
| `ctors named` | 158 | — |
| `ctor if named` | 161 | — |
| `real leaf` | 167 | What of a type may be a real, its variables apart (`variables held`): an element of a tensor, and a type the source left out. |
| `signature in error` | 175 | A signature that holds the type of an error: it was said where it was written, and the function rests on it. |
| `said elsewhere` | 181 | Whether what a function lacks is said elsewhere: where its signature is, or, when a call of it waits (`untold`), in its copies. |
