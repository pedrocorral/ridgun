# src/main/ridgun/lib/front/meaning/sigs.ridgun: function reference

Stage 3d of 04, the signatures (1.1.68.68, 08 step 2e, TASK-0190): each written type read once, in the scope of the section that writes it, into a `Type` (03 §3), and the `Sig` of every row that has one. A name of a type is found by the tiers of the scope (`declarations of`, front/meaning/scope); a letter is a variable: a new one in the signature of a function, and in a part of a type only a parameter the type declares (FR-COMP-008 point 1; FINDINGS E123); the constructor of a record takes the types of its fields from their signatures (E124); a type with parameters written alone stands for any value of it, and followed by types takes its arguments from them, the inputs of a function grouped by the patterns of its first clause (FR-COMP-013 point 1, A64); a built-in type may leave out its last parameters (`types left out`, A75). A built-in has the type its row of the registry writes (A65, A66). The trie gets every row but the types here, with its template as cut (`signed templates`, A62, A63). `ridgunc dump --stage 3d` prints it (sigsdump); `tests/runtime/run-sigs.sh` reads every source of the repository through it.

| Function or type | Line | What it does | Notes |
|---|---|---|---|
| `Signature` | 43 | The signature of a row: its template, a hole for each parameter, its `Sig`, and the number of each variable by its written name (`sign_vars`, 1.1.68.101): a type written in a clause is read with the variables of its signature (ASSUMPTIONS A103). |  |
| `Signed` | 49 | Stage 3d: the signature of each row that writes one, by the number of the row; the owner of each constructor and field; the constructors that are members of a union (FR-COMP-005 point 4); the templates of the program, every row but the modules in them; the place in the text of each parameter of a function (`signed_places`), where stage 4 binds it. |  1.1.68.111: `signed_places` |
| `Sight` | 53 | What a written type is read with: the rows, the templates of the types, the scope of its section, the type of lists. The types of a row of the registry are in its row. |
| `Vars` | 58 | The variables of the signature being read, by their spelling; the number the next one gets; whether only the parameters of a type are variables (`vars_closed`: its constructors and fields) or a letter makes a new one (a function, a built-in); what was said. |  |
| `Head` | 62 | What a name of a type is: variable k; a type symbol with the number of its parameters; nothing (said where it was read). |  |
| `Piece` | 66 | A type of a row as cut, whether it was written as a name with its arguments, and the place of its first type (`piece_at`). |  1.1.68.111: `piece_at` |
| `SigPart` | 70 | A part of the row of a signature before `=>`: a word of the name, or the types side by side between two words. |  |
| `signatures of` | 77 | The signatures of every row, from the rows, the scope of each section and the templates of the types; the constructors of the records `expand type` adds fields to (`records expanded`); then the templates of the program, the types first. | 1.1.68.75: the names in a trie of their own (ASSUMPTIONS A85).; 1.1.68.114: `records expanded` |
| `records expanded` | 86 | `expand type` adds fields to a record (FR-COMP-005 point 2): its constructor takes a value for each field of the record, those of its declaration, then those each expansion adds, in the order of the rows; signed after the walk, as the owner of an added field is found by its name at 3d. | 1.1.68.114 |
| `added fields` | 90 | The fields `expand type` declared, by the number of the type that owns them, the last first. | 1.1.68.114 |
| `added field` | 95 | One row into those: a field whose owner is named, under the type 3d found. | 1.1.68.114 |
| `is named owner` | 101 | True for an owner written by name (`expand type`). | 1.1.68.114 |
| `record expanded` | 107 | The constructor of a record signed again with the fields added to it after its own; a type of variants has no constructor of a record, and its added fields change none. | 1.1.68.114 |
| `fields in order` | 115 | The fields of a record in order: those of its declaration, then those each expansion added, in the order of the rows (`added` holds them the last first). The one home of that order: 3d signs the constructor by it, and `record layouts` gives it to the stages after. |  |
| `record layouts` | 119 | Each record type, by its number, with its constructor and its fields in order. |  |
| `record layout` | 124 | — |  |
| `record ctor of` | 132 | The row of the constructor of a record, after the rows of its fields, with the fields it writes. | 1.1.68.114 |
| `signed with list` | 151 | The rows signed with the row of the type of lists, found once where every `Sight` is made; an internal error when the built-ins have none, so a `Sight` holds a row of the type of lists and never `Sym 0`. | One lookup for the whole stage, not one for each row (law 3). |
| `nothing signed` | 155 | — | 1.1.68.169 |
| `signed names` | 167 | The templates of the names, every row but the types and the modules: the template of its signature, or of its row when it has none (a built-in the registry writes no type for, whose row has a hole for each operand). The types are in a trie of their own (`type templates`), read where a type is written: a reading of a row ends on a name, never on a type (04, the trie of templates), and a type and a constructor of one spelling are not one name read twice. A member of a union is written as a constructor of one part, a value of its type (`Int n`, FR-COMP-005 point 4), unless its type has a constructor of its words: then that constructor reads them (`Cfg h p` of a record, `Timeout` of the registry, `NotFound p`), its value is a value of the member, and stage 5 gives it to the union by its symbol; read as both, the words would have two readings. | 1.1.68.169 |
| `ctor keys` | 174 | Every constructor by the number of its type and its words (`ctor keyed`), for `member owned`. | 1.1.68.124 |
| `ctor keyed` | 181 | The key of a constructor: the number of its type and its words. | 1.1.68.124 |
| `member owned` | 185 | Whether the type a member of a union holds has a constructor of the member's words: then the member is no name of the trie. | 1.1.68.124 |
| `signed name` | 193 | — | 1.1.68.169 |
| `signed slots` | 201 | The template of a symbol as signed: its signature's, or its row's when it has none; what a local alias of a constructor takes after its word (`aliases entered`). | the repairs of step 5 ordered by the review |
| `slots of row` | 206 | The template of a row: that of its signature, else the words of its declaration. |  |
| `sign rows from` | 210 | The signatures of the rows from k to the last, the types read from the trie of the types, with the row of the type of lists found once. | 1.1.68.75: the trie of the types given apart (A85). |
| `sign row` | 215 | The signature of one row in the scope of its section, by its kind. |  |
| `list type of` | 223 | The type of lists: the row of the built-ins that spells it; nothing when the built-ins have none. |  |
| `sign decl` | 227 | One row, by its kind and what is written of it. |  |
| `alias signed` | 240 | A local alias writes no signature: its word reads the type it stands for. When the scope of its section has no such type, it is said at the alias. Its constructor is the type's of the same name, when the type has one. |  |
| `signature put` | 245 | One signature into the map, by the number of its row. |  |
| `owner put` | 248 | The type a constructor or a field belongs to, by the number of its row. |  |
| `type signed` | 255 | A type: no parameter, the type applied to the variables its row writes; an internal error for a row of a type that writes none. |   |
| `vars list` | 262 | The variables k to n − 1, as types. |  |
| `Typed` | 270 | A type as its row writes it (3b): its parameters and, for a built-in type, the spelling of its row in the registry. | One home: 3b reads the parameters of a built-in type in the registry once; 3d never looks a type up by its text. |
| `type of row` | 272 | The type a row writes; nothing for a row that is no type or no row, which each reader says as an internal error at its place. | One lookup. |
| `typed of` | 277 | What a row writes, as a type; each kind of `Written` named. |   |
| `type most` | 290 | The most arguments a type takes: its parameters, and those of a built-in type that a written type may leave out (`types left out`, builtins). |  |
| `spelled left out` | 293 | The parameters a built-in type may leave out (`types left out`); none for a type of a source. |   |
| `Belongs` | 298 | The type a constructor or a field belongs to, with what its row writes, read once for the part. |   |
| `fn signed` | 306 | A function of a source: the signature first written is the row's; one written again for it joins its clauses (FR-COMP-005 point 3) and writes the same template and types, else it is said. A built-in: the type its row of the registry writes, with the template of its row; none when the registry writes it no type, or several. |  |
| `is signature item` | 320 | Whether an item of a function is a signature (`fn ::`, `op ::`, `idem ::`, `arch ::`). |  |
| `written fn` | 330 | The first signature of a function, with the places of its parameters, and what each signature written again says. |  |
| `other signature` | 339 | A signature written again for one row: what reading it says, and whether its template or types are others than the first's. |  |
| `Cut` | 347 | A signature read from its row, and the place (`place key`) of each of its parameters: that of the first type of its piece (FR-COMP-013 point 1), where stage 4 binds the parameter. | 1.1.68.111 |
| `item signature` | 350 | The signature of a `fn ::`, `op ::`, `idem ::` or `arch ::` item, with the places of its parameters (`Cut`). |  1.1.68.111: gives `Cut` |
| `open vars` | 360 | No variable yet; a letter makes a new one. |  |
| `first clause` | 364 | The items left of `=` in the first clause of a signature; none when it has no clause. |  |
| `patterns put` | 403 | Each run of types with the number of patterns the first clause writes for it: the items of the clause between the words of the template (FR-COMP-013 point 1). From a word the clause does not write, the runs keep no number. |  |
| `run end` | 414 | The slot of the template that ends a run of types; none at the end. |  |
| `patterns before` | 419 | The items of a clause before the next word of the template. |  |
| `slot written` | 428 | Whether an item of a clause writes a slot of the template: its word, its number, its mark. Each question asks one kind of node; the slot chooses which. |  |
| `word written` | 434 | Whether an item is the word of a slot. |  |
| `number written` | 438 | Whether an item is the number of a slot. |  |
| `mark written` | 442 | Whether an item is the mark of a slot. |  |
| `sig parts` | 450 | The row before `=>` as words of the name, each with its slot, and the types between them; a mark by its spelling in the table of marks, and an internal error for a mark the table does not have. The run of types being read is its own list (`run closed`). |  |
| `run closed` | 459 | The run of types being read closed into the parts, in its order, when it has a type: the run is its own list, held only by `sig parts`, each type put in front of it in place, reversed once here, so a row of n types costs n (a run kept inside the parts is shared and copied at each type). | 1.1.68.102 |
| `slots signature` | 465 | The template and the `Sig`: each run of types cut into parameters, a hole for each; a last parameter written `T...` takes the rest (a hole too, read at stage 4); the types after `=>`; the place of each parameter. |  |
| `Shaped` | 475 | What the walk over the parts of a signature has made: the template, the parameters, the place of each, the variables. |  |
| `part signed` | 477 | One part of a signature: a word of the template, or a run of types cut into parameters, a hole for each. |  |
| `final rest` | 484 | The type written `T...` at the end of the row, if any. |  |
| `cut final` | 491 | The parts without the last type when it is `T...`. |  |
| `before final` | 497 | A run of types without its last one, `T...`, and the patterns of the run without its own. |  |
| `one less` | 502 | The patterns of a run without the one of its last parameter `T...`. |  |
| `final type` | 506 | The type of the last parameter `T...`, if any. |  |
| `final hole` | 512 | The hole of kind `Rest` of the last parameter `T...`, if any. | 1.1.68.79: `Rest` |
| `rest place` | 516 | The place of the last parameter written `T...`, if any. | 1.1.68.111 |
| `place of types` | 520 | The span from the first type of a run to its last. |  |
| `registry fn` | 526 | A built-in function: the one type its row of the registry writes; its template stays the template of its row, which has a hole for each parameter. |  |
| `choices put` | 536 | The types a row of the registry may have, when it writes several or one of several: stage 5 chooses among them, and a place one of several types is a variable with its set. |  |
| `sig alone` | 539 | — |  |
| `registry sig` | 543 | A type of the registry as a signature: a function its parameters and result, any other a value. |  |
| `every sayable` | 552 | Whether a `Type` says each of these types of the registry. |  |
| `sayable` | 557 | A type of the registry a `Type` says: one of several types (`WOneOf`) is a constraint the checker keeps (05), not a type; every form of `RowType` named. |  |
| `registry params` | 574 | The parameters of a built-in function by the registry; a last one `TyVariadic` takes the rest. |  |
| `ctor signed` | 589 | A constructor: a parameter for each type written after it, cut as a row is; the result is its type applied to the type's variables. A variant that writes only the name of another type in scope is a member of the union: a constructor of one parameter, that type (FR-COMP-005 point 4). A constructor of the registry: the fields its declaration in the registry writes. |  |
| `owned ctor` | 593 | A constructor with its owner; one whose owner no type names gets no signature (said where the name is read). |   |
| `ctor typed` | 597 | The signature of a constructor by what its row writes: a variant with no parts (a member or a constructor of none), a variant with parts, the constructor of a record (`record typed`), a constructor of the registry; an internal error for anything else. |  |
| `ctor fields` | 610 | A constructor of a source: a parameter for each piece of its parts, its type applied to the type's variables. |  |
| `record typed` | 621 | The constructor of a record: an operand for each field, the type of its field from the signature made before it, so each type written is read and said once; an internal error when a field has no signature. |   |
| `field result` | 628 | The type a field gives, added to the list; `Nothing` once one has no signature. |   |
| `member type` | 635 | The type a variant with no parts names, when it names a type in scope other than its own. |  |
| `named member` | 645 | A variant with the name of another type that holds only a value of it (`type Num = Int Int \| Real Real`) is a member too: the value of that type goes where the union is expected (TS-COMP-042). |  |
| `member or ctor` | 657 | A variant with no parts: a member of the union when its word names another type in scope, else a constructor with no field. |  |
| `member held` | 676 | The type a member holds: the type its name means (`applied`), the type with its variables when it has parameters. |  |
| `registry ctor` | 682 | A constructor of a built-in type: its fields as the registry writes them. |  |
| `variants written` | 693 | What the registry writes of the built-in type named w; nothing for `Bool`, whose variants are rows of their own (`prim ctor rows`). | 1.1.68.165 |
| `fields of variant` | 700 | The fields of the variant c. |  |
| `registry list` | 708 | Types of the registry read one after another, with their variables. |  |
| `field signed` | 715 | A field: one parameter, its record; its type is the types written after it, as one type. |  |
| `owned field` | 718 | A field with its owner, as `owned ctor`. |   |
| `field typed` | 722 | A field: one parameter, its record, and the type its parts write. |  |
| `field signature` | 735 | The signature of a field: its record to its type, read with the variables of the record. | 1.1.68.165 |
| `owner of` | 744 | The type a constructor or a field belongs to, with its row (`Belongs`): the type of its declaration, or the type `expand type` names; none when that name names no type, said there; an internal error for a part with no owner. |  |
| `headed owner` | 750 | The owner a name read as a type gives: its row; none when the name was said; an internal error when it is read as a variable. |  |
| `belongs at` | 755 | The owner of a part with what its row writes; an internal error when the row is no type. |   |
| `named vars` | 763 | The variables named by the parameters of a type, in their order, and no other (`vars_closed`). |  |
| `numbered names` | 766 | Each spelling with its number from k on. |  |
| `one type` | 773 | A type that stands alone: an argument, an element, a part of a tuple, a parameter of a function. |  |
| `listed` | 785 | A list: the list symbol applied to the type its brackets hold. |  |
| `tupled` | 790 | A tuple written with commas: one type for each part. |  |
| `function type` | 796 | A function type: its parameters cut as a row, and its result. |  |
| `run type` | 805 | The types side by side that make one type: one, or the tuple of several (FR-COMP-008); a type with its arguments beside another is in parentheses (FR-COMP-008 point 1). |  |
| `beside said` | 814 | Said when a piece with its arguments stands beside another in one type. |  |
| `run pieces` | 823 | A run of the inputs of a function, by the patterns of its first clause: as many types as patterns, or more patterns, is each type alone; else the row cut by `pieces`, not as all of one type. | 1.1.68.122 |
| `bracketed` | 834 | The types of a run where each type written with a shape has its element and its sizes in brackets: one that a group in parentheses touches, `Tensor(Int, 2)`, is said once, and it and its group are one type in error, so nothing that follows from the group is said of the run (FR-COMP-020 point 1). It is the row that has the shape (`shaped row`), so another type keeps its argument there: `Box(Int)` is `Box (Int)` (FR-COMP-008). | 1.1.68.165 |
| `brackets wanted` | 842 | What is said of a type written with a shape that a group in parentheses touches. The type is the one the scope gives the name, so a type of the program called `Tensor` keeps its argument there; a letter of the signature is no such type. | 1.1.68.165 |
| `brackets text` | 850 | The one text of it, for a type and for an expression (`brackets asked` of stage 4). | 1.1.68.165 |
| `told once` | 854 | It is not said again of a group in which the parser said what starts no type. | 1.1.68.165 |
| `group written` | 860 | Whether a type is written as a group in parentheses, of one type or of several. | 1.1.68.165 |
| `reads as error` | 873 | Whether the parser said, somewhere in a type, what starts no type: that is told once. | 1.1.68.165 |
| `pieces` | 887 | A row of types cut by the parameters of their names (FR-COMP-008, FR-COMP-013), told whether the row is all of one type (inside parentheses or brackets, or a result). | 1.1.68.122 |
| `headed pieces` | 897 | The piece a name starts: alone with a new variable for each parameter when no type follows it; with the arguments it takes from the types after it; a variable; the error. |  |
| `args taken` | 914 | How many of the r types after a name it takes: its parameters; those it may leave out too (FR-COMP-009 point 5, `(Agent In Out S)`) only when the name and its types are all of one type and they are written. | 1.1.68.122 |
| `alone pieces` | 919 | Each type alone, in order, as a piece at the place of its type. | 1.1.68.111 |
| `alone types` | 925 | Each type alone, in order. |  |
| `too few args` | 931 | The diagnostic of a type followed by fewer types than its parameters. |  |
| `named alone` | 936 | A name standing alone: a variable, or a type, any value of it when it has parameters (FR-COMP-013 point 1). |  |
| `alone applied` | 945 | A type written alone: a new variable for each of its parameters. |  |
| `fresh vars` | 950 | n new variables. |  |
| `named head` | 959 | A name: a variable when it is a parameter of the type being declared, one already seen, or one capital letter (spec, type variables); else the type the scope gives it. |  |
| `word head` | 966 | A name of one word that is no variable yet: a letter (`word class` of the lexer: a variable letter) is a new variable in the signature of a function, and is said in a part of a type, whose only variables are its parameters (`vars_closed`); any other word the type the scope gives it. |  |
| `no parameter` | 972 | The diagnostic of a letter in a constructor or a field that the type does not declare. |   |
| `found head` | 975 | The type the scope gives a name, with what finding it says. |  |
| `new var` | 980 | A new variable for a letter. |  |
| `said` | 985 | One diagnostic more. |  |
| `said all` | 988 | The diagnostics of a lookup. |  |
| `type named` | 993 | The type symbol of a name, by the tiers of the scope; with the word of a module in front of it, of that module (ADR-0028). |  |
| `type named in` | 1000 | The type symbol of the word w, in the module the words before it name, or by the tiers when there is none before it. | 1.1.68.174 |
| `type in trie` | 1007 | A type by its word in the trie a walk reads: the edge of the word, then `declarations of` among the types. |  |
| `no type here` | 1014 | The fault of a word that names no type of the scope, with what is written now when a version removed the type (`removed names`, surface). | 1.1.68.171 |
| `callee head` | 1018 | A reading among types ends on a type row: its parameters and the most arguments it takes; an internal error at the place read when the row is no type, never a type of no parameter. |  |
| `applied` | 1028 | A type symbol with its arguments: a shaped row (its form) a tensor of any element (`any element`); another built-in type by the spelling its row writes (`decl type word`); a type of a source as itself; an internal error for a row that is no type. |  |
| `any element` | 1036 | A shaped type written alone: a tensor of any element and any shape. | 1.1.68.102 |
| `meaning of` | 1041 | The type a built-in word of a plain row means by `decl type word`: itself, or another type of the registry. |  |
| `means itself` | 1048 | Whether a built-in word means its own row: a word the registry gives no meaning (`TyVar` of itself), or the first word of a primitive type (`Int` of the integer words). |  |
| `prim word` | 1054 | The word of the row of a primitive type of the registry: the first of the primitive types whose meaning it is (`prim type names`, `decl type word`). |  |
| `prim word in` | 1057 | The first word of a list whose meaning is a type. |  |
| `tensor type` | 1067 | A shape form in a signature, a line of two leaves (ASSUMPTIONS A103): its head (`tensor head`, the tensor and its element; FR-COMP-022: `U8`, `Byte`, `U16` and `U32` are their own widths as an element), and its sizes (`type sizes`). |  |
| `type sizes` | 1075 | The sizes of a shape form in a signature (FR-COMP-010 point 1): each size by `type size`; a rank `k` is k free sizes (`free dims`); a rank that is no number above 0 is said. | 1.1.68.101, ASSUMPTIONS A104 |
| `rank wanted` | 1082 | The diagnostic of a rank that is no number above 0, at it; 3d and stage 4 say it. |   |
| `tensor head` | 1088 | The head of a shape form: its name must name a shaped row of the registry (`shaped row`; `Box[..]` and a plain type of the program are said here), and the type of its element is read; the tensor and its element. Stage 4 reads the head of a shape form written in a body with it, the one reader of written types. | 1.1.68.101, ASSUMPTIONS A103 |
| `no shape here` | 1099 | What is said of an element and sizes written after a name that is no tensor type. | 1.1.68.165 |
| `element allowed` | 1104 | The head of a tensor whose elements it may hold: the tensor of a graphics processor holds numbers only, known where its type is written; any other holds any type. | 1.1.68.165 |
| `may be number` | 1110 | Whether a type is a number, or may yet be one: a variable of the signature, a type said in error. | 1.1.68.165 |
| `shaped row` | 1119 | Whether a type row is written with a shape: the form its row holds (`registry form` of 3b). `tensor head` asks it, and stage 4 of the type of a constructor (ASSUMPTIONS A106); no spelling is compared. | 1.1.68.102 |
| `tensor of` | 1125 | The tensor type of a head and its sizes; none for a head that was said. |   |
| `element type` | 1129 | The element of a tensor: a packed word is its own row; any other type is read as one type. |  |
| `packed meant` | 1135 | A packed element is the row of its width, not `Int` (FR-COMP-022). | 1.1.68.175 |
| `dims of` | 1139 | The sizes of a tensor in a signature, each by `type size`, in order. | 1.1.68.101, ASSUMPTIONS A104 |
| `type size` | 1146 | A size of a type: a number by `number dim`, a word by `word dim`; any other atom is said at it, "a size of a type is a number, `_` or a name". | 1.1.68.101, ASSUMPTIONS A104 |
| `number dim` | 1153 | A size of a type by its number: `0` a free size, any other that size. |   |
| `word dim` | 1159 | A size of a type by its word: `_` a free size, any other the variable of that name. |   |
| `free dim` | 1167 | A free size: a variable of its own, which no other size names. | 1.1.68.101, ASSUMPTIONS A104 |
| `free dims` | 1171 | A rank: as many free sizes, in order (`Tensor[Byte^4]`, FR-COMP-010 point 1). | 1.1.68.101, ASSUMPTIONS A104 |
| `registry type` | 1184 | A type of the registry: each word of a type the type of that row of the built-ins (the words of the registry are meanings already: `U8` in a tensor is the packed byte), a word of one capital letter a variable; an unknown (`TyUnknown`) any type, a new variable; a name of a type with parameters written alone takes new variables. |  |
| `prim registry type` | 1219 | A primitive type of the registry (`WInt`, `WReal`, `WChar`, `WString`, `WBool`): the row of its word; an internal error when no primitive word means it. |  |
| `registry dims` | 1225 | The sizes the registry writes, in order, by `registry dim`. |   |
| `registry dim` | 1231 | A size the registry writes: its digits a number, any other a word, read as those of a type (`number dim`, `word dim`). |   |
| `fresh var` | 1236 | A new variable. |  |
| `registry word` | 1240 | A word of a type of the registry, with its arguments. |  |
| `registry var` | 1249 | The variable a letter of the registry has. |  |
| `registry applied` | 1254 | A type of the registry by its row with its arguments; with none written and parameters, a new variable for each. |  |
| `fresh applied` | 1260 | A type with a new variable for each of its n parameters. |  |
| `var number` | 1268 | A variable by its spelling: the number it has, or a new one. |  |
| `KindRests` | 1276 | What says whether a type holds a kind of part: whether it holds one as it is written, and the types it names, by number, any of which may hold one. | 1.1.68.175 |
| `kind here` | 1278 | A part that is of the kind, or is not, and rests on nothing. | 1.1.68.175 |
| `kinds held` | 1286 | A declared type holds a kind of part when a row of it is marked (`seed`: a `mut` field) or when a part one of its rows puts in it holds that kind: what each row rests on is read once, and the kind goes from each type that holds it to those that name it. A parameter of a declared type holds nothing there; the arguments a use gives it are read at the use. |  |
| `row rests` | 1294 | What the row k of type t puts in it, and what that rests on. | 1.1.68.175 |
| `naming noted` | 1299 | The types a row names, each with the type that names it. | 1.1.68.175 |
| `rests joined` | 1302 | What two parts rest on, together. | 1.1.68.175 |
| `declared leaf` | 1306 | A leaf inside a declared type: a parameter of the type is none. |  |
| `loose types` | 1313 | The types a value of which may be a word: those given, and each union with a member that is one of them, as a value of a member is a value of the union as it is (ADR-0039). | 1.1.68.165 |
| `union noted` | 1319 | The union member k is of, put with each type the member names. | 1.1.68.165 |
| `member named` | 1325 | The type a member holds, with the union it is a member of; one with no name of its own holds no word a program names. | 1.1.68.165 |
| `owner parts` | 1332 | The types a row puts in its owner: the type of a field (what reading it gives), the parts of a constructor. |  |
| `holds part` | 1338 | Whether a type holds a part of the kind, `known` the types that do. |  |
| `kind rests` | 1345 | What a type rests on for a kind of part: the type it names, a list, a tuple and the arguments of a type what those inside do, and any other (a function, a tensor, a parameter) what the kind says of it. | 1.1.68.175 |
| `mutable types` | 1358 | The declared types a `mut` field or a part of a mutable type makes mutable (FR-COMP-037). A function holds what it captured, which its type does not say; a tensor keeps its own rule (point 6). |  |
| `prim of` | 1361 | — | 1.1.68.165 |

**Why a kind of part goes from the types that hold it to those that name it (`kinds held`; FR-COMP-047 point 11; FINDINGS E715).** Whether a declared type holds a
`mut` field, a function or a part with no text was asked of every type again until no type joined, so a chain of n types written from the
outside in took n rounds of n types; the functions held in tensors repeated that whole search inside another. It is one question of a
graph: what a row rests on is a value (`KindRests`), read once, and the walk of `common/graph` goes each type once and each name once. What a
kind says of a leaf (a function, a tensor, a parameter) is all that differs from one kind to another.
