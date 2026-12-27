# middle/lower: function reference

Stage 7 (design 06, 13): T to M. Every expression to atoms and `Let`s, every choice to a decision tree (Maranget 2008) over the parts of its values, every value with its holder kind (`MType`), the verifier of M and its printer. `compose` is the wiring.

## `lib/middle/lower/compose.ridgun` (86 lines)

| Function or type | Line | What it does |
|---|---|---|
| `lower program` | 28 | — |
| `lowered fn` | 41 | Every function of M one function of T gives: its units, the wrapper of an `idem` function, and the function values its nodes make. `told`: what its calls of the runtime library are told besides their operands. |
| `idem wrappers` | 45 | An `idem` function has its wrapper beside its code (FR-COMP-035). |

## `lib/middle/lower/lowering.ridgun` (3152 lines)

| Function or type | Line | What it does |
|---|---|---|
| `CallsTold` | 44 | What a call of the runtime library is told besides its operands: for each node that makes an agent, whether its step may wait (stage 6), and the files whose places a call may have to say, each as a diagnostic names it (`sources told`). | 1.1.68.172 |
| type `LEnv` | 50 | What the lowering of a function reads: the rows, the signatures, the constructors of each type (the catalog cover reads), the constructor and the fields in order of each record type, how values are held, the function, the name of the unit being lowered, and the atom that holds each local where the code stands. |
| type `Goes` | 56 | Where the value of a node goes: returned, given to a join with the `mut` locals it carries, or handed to the code that follows, with the locals as they stand there. |
| type `NodeForm` | 59 | What a node is, for its lowering (13 §2). |
| type `CodeUnit` | 63 | A function, a lambda or a `//` line to lower: its name, its node, its parameters, the patterns its parameters are taken apart by (a lambda's), its code and the type of its result. |
| `sources told` | 68 | The files that hold a call told its place, each as a diagnostic names it. Only those are read for where their lines start: a program that waits for no reply reads none. | 1.1.68.165 |
| `told here` | 74 | The file of a node that names a row whose function of the library is told the place of the call. | 1.1.68.165 |
| `file asked` | 81 | The file of node e, a call of row s, when the library function that carries the row is told its place. | 1.1.68.165 |
| `variant places` | 89 | The variants of an `arch` function, in the order written: the place of its clauses, its processor and the number of groups it takes at once. A variant whose word names no processor is refused by the check (front/check/processors), and no program the check refuses is lowered. | 1.1.68.165 |
| `variant placed` | 94 | — | 1.1.68.165 |
| `is idem` | 99 | — | 1.1.68.165 |
| `units of` | 107 | A function, each variant of it for a processor, each lambda inside it, and each `//` line that runs with others. The clauses of a variant are those written inside its clause's place; the portable function is the clauses inside none (FR-COMP-034). |
| `variant span` | 117 | — |
| `variant unit` | 120 | The unit of one variant of a function, made of the clauses written inside the place of that variant. |
| `clauses kept` | 124 | The body of a function with only the clauses kept; a body that is no choice of clauses is itself. |
| `local typed` | 159 | A place of a function with how it is held. | 1.1.68.167 |
| `captured local` | 164 | A value a function value takes from around it: it lies in the function value, which holds every value of a type of its own way or of a variable as a value (03 §7). | 1.1.68.167 |
| `as lambda` | 167 | The units a node makes when it is a lambda or a parallel group: the lambda itself, or each line of every layer that has more than one line. |
| `function name` | 203 | The code of a function is under its own name, or under the name of its code when it is `idem` and its wrapper takes the name. |
| `idem wrapper` | 210 | The wrapper of an `idem` function (FR-COMP-035): the result these arguments had, or the code run and its result kept. The runtime keeps the results of a function under its code, which the function value given last names: two copies of one function for two kinds of elements keep theirs apart (16 R17). |
| `local held` | 223 | How a place of a function is held: a local by its type, a place of the unit itself as unit or block word, any other place as counted. |
| `line unit` | 261 | The unit of one line of a parallel group, a lambda with no parameters that takes the locals it reads from around. |
| `par layers` | 272 | The `//` lines in groups, by their data and not by the order written: a line is in the group after the deepest line whose locals it reads, so the lines of one group read nothing another of them binds (FR-COMP-001, FR-COMP-003). One pass finds the line that binds each local, one the lines each line reads, one the depth of each (each line once, by a table, which then has every line in its order), one puts each line in the group of its depth: the work is the lines and what they read (FR-COMP-047 p11). Every depth from 0 to the deepest has a line, since a line at depth d reads one at d - 1. A line that reads itself through others (a cycle) counts the line it meets again as no deeper. |
| `line asked` | 284 | A line whose pattern takes nothing gives `()`: its value is asked by nobody, so it is lowered as one left where it is made (`KLeft`), whether the line runs alone or in a group, whose list then holds nothing of it. | 1.1.68.173 |
| `line owns` | 291 | The line that binds each local. |
| `line needs` | 295 | The lines each line reads a local of. |
| `owned line` | 298 | Adds to the lines read so far the line that binds a local, when another line than the reader binds it. |
| `depth of` | 306 | The depth of line j, and of every line it reads, put in the table once each; `path` holds the lines whose depth is being found. |
| `depth under` | 316 | One more than the depth of line i; a line still on the path, whose depth is being found, adds nothing. |
| `deeper of` | 321 | The depths table with the depth of a line found, unless that line is being found already, which is a cycle and counts as no deeper. |
| `local as place` | 326 | The place of a local, the one named by its number. |
| `params of lambda` | 330 | The parameter j of a lambda: the local its pattern names, or a place of its own taken apart. |
| `param place` | 333 | The place of a parameter of a lambda: the local its pattern names, or a step of the node when the pattern takes the value apart. |
| `taken from around` | 349 | The locals a lambda reads that it does not bind: read in its body, bound outside it, in the order of their numbers. |
| `pair key` | 355 | The key of a pair of key and flag. |
| `read local` | 358 | The local a node reads or sets, as a list of zero or one number. |
| `bound inside` | 392 | The locals a node binds: those of its patterns and the one of a mutable let. |
| `mut bound` | 395 | The local a mutable let binds, as a list of zero or one number. |
| `lower unit` | 430 | Lowers one unit to a function of M: its parameters with how they are held, its result and its code with the tails written. |
| `unit operation` | 445 | Whether a unit is an operation: the portable definition or a variant of an `arch` function (FR-COMP-034 point 11). A lambda, a step or a copy made of one is not. |
| `is arch` | 469 | — |
| type `Crossing` | 480 | How a value crosses a call of an operation (the portable definition and every variant of an `arch` function, one calling rule for one symbol): a group as its lanes; the groups an operation gives back, two or more of one kind of lane, as one group of their lanes joined in order; any other value as it is held (a tensor that is no group, a tuple, a record: a block). Read from the signature of the function, so its operations and every call of it read one fact. |
| `taken as` | 483 | How a parameter of type t crosses: a group as its lanes, any other as it is held. |
| `given as` | 489 | How a result of type t crosses: a group as its lanes, a tuple of groups of one kind joined. |
| `parts crossing` | 495 | — |
| `lanes of kind` | 500 | — |
| `lanes counted` | 506 | — |
| `lanes sum` | 512 | — |
| `operation sig` | 517 | The signature of an `arch` function written in the source, which its operations and the calls of it cross by. |
| `unit back` | 523 | What a unit gives back: an operation by the result of its signature, any other as it is held. |
| `back held` | 528 | The type of what a unit gives back: lanes, joined lanes, or the value as it is held. |
| `param taken` | 535 | How parameter j of a unit crosses: of an operation by its signature, of any other as it is held. |
| `unit param` | 542 | Parameter j of a unit: a group an operation takes is given as its lanes (`LanesIn`). |
| `lanes taken` | 551 | The body of an operation with each group it is given made a tensor of its lanes first, at the place the body reads; the optimiser reads the lanes in place of the tensor read back as lanes and drops a tensor nothing reads, so a group stays a tensor only where it is stored, written or handed to a function that is no operation. |
| `param tensor` | 554 | — |
| `returns as lanes` | 562 | The returns of a unit that gives back groups: what it returns read as lanes, the parts of a tuple joined; a call in the last place stays one when its callee gives back the same, else its value is returned so. |
| `callee back` | 571 | What a callee gives back: an operation by the result of its signature, any other as it is held. |
| `sym back` | 577 | — |  |
| `returned lanes` | 582 | — |
| `tuple lanes read` | 589 | Part j and those after it of the tuple a of k parts, each read as its lanes. |
| `lanes joined` | 594 | The lanes of the parts at place q joined into one group, those of each part after those before. |
| `joins of` | 599 | — |
| `all parts place` | 604 | The place of the lanes of all the parts joined. |
| `operation of` | 608 | The signature of the operation s called with every parameter it takes. |
| `operation delivered` | 616 | A call of an operation: in the last place, one that gives back as its caller does is a tail call with its groups handed as lanes; any other is called so and what it gives back is the value of the node. |
| `fitted call` | 628 | A call of an operation of signature g whose value is at place q: each group it takes handed as its lanes; `rest` given the right side of the value: what the call gives back, its groups each made a tensor of its lanes, those of several picked from the lanes joined. |
| `back made` | 631 | — |
| `handed before` | 639 | The groups a call of signature g takes, each read as its lanes at place `Handed q j` before the call; `call` is given the atoms the call hands. |
| `handed let` | 645 | — |
| `handed atom` | 650 | — |
| `parts picked` | 657 | Part j and those after it of the lanes joined at w, from lane `off`: its lanes picked, then the tensor made of them. |
| `name for types` | 664 | The name of function m of the source where the types `is` stand for the variables of its signature (05, the instance of a call): for each whose values a tensor holds as numbers, that kind; for a variable of the function that calls it, that variable (16 R17); for any other, the way its values lie; and whether they are free of reals. |  |
| `kind for type` | 669 | — |  |
| `kind of values` | 674 | What a type stands for in a copy: the kind of an element of a tensor when it is one, else the way its values lie. | 1.1.68.165 |
| `valued name` | 682 | The name a function value of s calls: of an operation that crosses a call as lanes, its code for a function value (`ValueOf`, 16 R8), which takes and gives blocks; else the function. |
| `crosses lanes` | 687 | — |
| `value units` | 693 | The code of an operation reached as a function value (16 R8): its parameters and its result held as a function value holds them, blocks, and the call of the operation with their lanes, whose value it gives back. |
| `value param` | 702 | — |
| `taken type` | 706 | The type of the value at a place a unit takes: of a local its type; of any other place, none known. |
| `held params` | 711 | The table that gives each local parameter its own place as the atom that holds it. |
| `held param` | 714 | Adds a parameter to the table of held atoms; only a parameter that is a local has an atom of its own. |
| `binds no code` | 735 | A pattern that is a name, or takes anything: the parameter of a lambda it stands for is the local it names already, so nothing is taken apart. |
| `lambda parts` | 752 | The parameters of a lambda written as patterns, taken apart before its body: those whose pattern names more than the parameter itself (E741). |
| `lower node` | 760 | A node of T lowered by its form, its value given on as `k` says; a node stage 5 could not type is the internal error of the lowering (`Unlowered`). An internal fault of the lowering is an `Unlowered` value, which the verifier of M says at the build as an internal error of stage `mir` at the place of the function (law 5); `Stop` is only the program's own stop when no clause matches. Why not `Stop` with a text: the program would build and stop when it runs, a target that builds and may run wrong. |
| `bound by` | 775 | Where the value of node n goes that pattern p takes before the code `rest`: nowhere, when the pattern is `_`. | 1.1.68.167 |
| `takes nothing` | 780 | — | 1.1.68.167 |
| `parts in order` | 795 | The parts in the order they run, each handed the rest; then the rest of all. |
| `set held` | 799 | The environment with a local held by the atom of its new value. |
| `opened` | 804 | A tuple opened into arguments (`Spread`) gives its parts in its place. `acc` holds the atoms the last first. |
| `packed` | 814 | The operands a call gives the last parameter of a function of the source that takes any number of them (`Int...`) are one list, made before the call; a row of the registry takes them each. |
| `defaulted` | 826 | A tensor of counted elements made with no value given: its elements start with the default value of their type (docs/lang/spec.md "Initial values"), made first and given as the value of a tensor filled; a type with no default value is the internal error of the lowering at that step. |
| `waits given` | 836 | An agent made: one more operand, last, says whether its step may wait (stage 6, `step waits`), which decides whether the step may run on the thread that sends to it. |
| `waits word` | 841 | — |
| `library chosen` | 848 | The call of the library that fits a call of a row: as many operands as it takes (more with `lc_rest`), a first operand of its kind. One fits, or none and the row's entry carries the call. |
| `library fits` | 853 | Whether a library call fits a call of a row of these operand types. |
| `operands suit` | 856 | — | 1.1.68.167 |
| `named type` | 862 | Whether a type is the type of the prelude of the given name. |
| `fun type` | 873 | Whether a type is a function type. |
| `library rhs` | 885 | The call of the function of the prelude the library call names. |
| `library made` | 892 | The one way the lowering reads the function of the prelude a library call names: what `made` makes of it, or, when the prelude has none, the internal error of the lowering that names the function and its operands, its text made from the `LibraryCall` itself. Why one function: the name of a library function was written again in the text of each place that read it (law 3). |
| `operands together` | 899 | The types of the operands as the function of a library call takes them: those from its last on are one tuple when it takes any number (`library tupled`). | 1.1.68.167 |
| `name for operands` | 906 | The name of a function of the prelude called on operands of the types ts: the kind of each variable of its signature is that of the type that stands in its place in an operand. | 1.1.68.167 |
| `variables standing` | 915 | The type that stands for each variable of a signature called on operands of the types ts, in the order of the variables. | 1.1.68.165 |
| `driver types` | 923 | The types of the operands of the driver of a walk: those the signature of the walk writes for its last parameter, with the types its other operands, of the types ts, give the variables. None when the prelude has no such walk, which the call of the walk says (`library made`). | 1.1.68.165 |
| `standing at` | 934 | — | 1.1.68.165 |
| `stood for` | 942 | The type that stands for each variable of a type of a signature in a type written for it. An agent is a value of a type of the library, which names what the agent takes, gives and keeps in an order of its own (`agent types`). | 1.1.68.167 |
| `library args` | 954 | The arguments of the type of the library whose values type b of arguments ys has; none for a type that is no agent. | 1.1.68.167 |
| `agent part` | 957 | — | 1.1.68.167 |
| `all standing` | 963 | — | 1.1.68.167 |
| `first standing` | 966 | — | 1.1.68.167 |
| `unlowered at` | 974 | An internal error of the lowering at a node, its node in the text, then the rest as it is; the verifier of M says it at the build. It binds `Unread`, a place no statement reads. Why not a step of the node: `-1` was a sentinel in a field (01 §9), and the statement binds nothing that could be read. |
| `library tupled` | 979 | A call of a row the library carries with `lc_rest`: the operands from the last its function takes on are one value, the tuple of several (the one operand stays as it is). |
| `row of call` | 992 | The registry row a symbol is the body of, if any. |
| `crossed` | 1005 | The operands a row sends to another agent by value are copied before the call of the program, in their mutable parts as their type says (`crossing way`), by one call of the runtime (`value_copied`); none in the runtime library (`lowers library`). |
| `copied in` | 1015 | Each operand that crosses, copied by its type before the call; the others as they are. |
| `crossing way` | 1023 | What the copy of a value that crosses copies, by its type (ADR-0041 point 3): its tensors, when it may hold one; else nothing. A list is made again only where an item of it is (`value_copied`). |
| `lowers library` | 1035 | Whether the function lowered is of the runtime library (`of library`, by the section it is declared in). The protocol of agents moves the state, the mail and the reply through its own queues (06, Agents): those are moves, not crossings. What enters an agent is copied at the call of the program, by its type there, and what leaves one where the library says (`pra crossed`). |
| `row does` | 1039 | What a call of a row does; a call of a function of the program is no row. |
| `fills copies` | 1048 | A tensor whose elements are each a copy of one value: filled with a value of a mutable type (FR-COMP-037, "A tensor filled from a mutable value"). |
| `zeros held` | 1091 | — |
| `default of` | 1127 | The default value of a type: of its row, or an empty list. |
| `default type` | 1141 | — |
| `kept read` | 1145 | A record made again with some fields given reads the parts it keeps first. |
| `kept part` | 1155 | Part j of the record kept, read before it is made again, into a place of the update at node n. |
| `field type` | 1159 | The type a field holds, as its signature says. |
| `pattern bound` | 1166 | A pattern that binds a name gives the name the atom; any other takes the value apart, and the code after it is the join `BindOf` the node of the value. |
| `taken apart` | 1182 | Values taken apart by one pattern each: one arm, so the code after it is written once, in the join the tree jumps to with the locals the patterns bind. |
| `par groups` | 1195 | The groups in order: a group of one line is that line; the lines of a larger group are lambdas given to one call of the runtime, whose tuple of results their patterns take. |
| `line result` | 1202 | Line q of a group run together: the part q of the tuple of the results. |
| `run together` | 1208 | Lowers a group of parallel lines: each line is made a closure, and the closures go to `group given`. |
| `group given` | 1212 | The three steps of group i (16 R15): the list of its closures, the call of `prp lines` of the runtime library on it (`library rhs`: the internal error of the build when the library has none; the lines are the pieces of a range of their number), and the tuple of their results (`list_parts`), whose parts are bound to the patterns of the lines. |
| `lines bound` | 1221 | Binds the pattern of each line of a group to its part of the result, in order, then goes on with the rest. |
| `quota code` | 1227 | A quota: entered with its setting, its body bound, left with the setting and the body's value; the call that leaves gives the quota's value (06, `Scope`); a type of the quota's value with no constructors of the names its kind gives is the internal error of the lowering. |
| `quota left` | 1235 | The value of a quota left: the value of its body; for a kind whose value is made of two constructors (`scope wraps`), the first around the value of the body when the runtime finds the quota kept, else the second. The runtime says whether it was kept, and the program makes the value, of its own type. |
| `quota choice` | 1246 | — |
| `goes with` | 1250 | An atom given where a node goes that is no code to make once: back, or to a join. |
| `left at` | 1259 | A join whose code takes no value of the node that ends there: it is given the `mut` locals alone. | 1.1.68.167 |
| `ctor named` | 1263 | The constructor of a type of that name. |
| `decl named` | 1276 | — |
| `deliver` | 1283 | The node's value made by its right-hand side, then given where it goes. In the last position a call is a tail call. |
| `delivered` | 1302 | A node's value from its atoms. A function value is given as many arguments as its type has parameters, so its code takes them all (07, layout): fewer make the function value of the node (`partial unit`), which takes the function and what was given and applies them with the rest; more apply the function to as many as its type takes, then its result to the rest. A type with no parameter is applied to the one value of unit: it is given none. |
| `left on` | 1308 | The code that follows a node whose value nothing takes; none for a value something takes. | 1.1.68.167 |
| `left call` | 1318 | The call of the runtime library that does what node e does and gives nothing, for a row that has one (`lc_left`). | 1.1.68.167 |
| `left of row` | 1325 | — | 1.1.68.167 |
| `own value` | 1334 | A reply read in its place, which keeps it: a value of its own in its mutable parts, by its type (ADR-0041 point 3). The runtime library moves what it reads (`lowers library`). | 1.1.68.167 |
| `reads reply place` | 1341 | — | 1.1.68.167 |
| `reads place row` | 1347 | — | 1.1.68.167 |
| `value delivered` | 1352 | — | 1.1.68.167 |
| type `NodeMade` | 1364 | What a node makes: what is asked of the shapes of its tensors before it, each a place, its type and its right side (the sizes of a loop the build does not know, and the checks of tensors whose sizes it does not know), then its own right side. |
| `bare` | 1366 | — |
| `made delivered` | 1369 | — |
| `asked before` | 1372 | — |
| `lanes delivered` | 1379 | A row on lanes (ASSUMPTIONS A186): each group it takes read as its lanes at a step of the node, the row one operation on them, and the value of the node the tensor made of the lanes it gives; the optimiser reads the lanes in place of a tensor read back as lanes, and drops a tensor that nothing reads. |
| `group read` | 1390 | Group j read as its lanes, at step j + 1 of node n: row 0 of a tensor of one row. |
| `lanes read at` | 1396 | Whether operand j of the m a row on lanes takes is a group: each of a pick but its list of positions, the one of a conversion, none of a group written with its numbers, those an instruction reads as groups (the others are its immediates). |
| `lane atoms` | 1405 | The atoms operand j gives the operation: a group its lanes; an immediate itself; the numbers of a group written with its numbers, each cut to the kind of its lanes (FR-COMP-034 point 12); the list of a pick none, its positions are in the operation. |
| `lanes op of` | 1415 | The operation of a row on lanes; a pick holds the positions its last operand writes. |
| `literal numbers` | 1425 | The numbers a list written in the source holds (stage 5 refused any other list where these are read: the positions of a pick, the numbers of a group). |
| `int literal` | 1430 | — |
| `word cut` | 1436 | A number cut to the width of a kind of whole number (FR-COMP-034 point 12). |
| `group lanes` | 1445 | The lanes a group of type t is held as: as many as its elements, of the kind of its elements (stage 5 refused a group whose size the build does not know; the verifier of M says one met here). |
| `group held` | 1450 | The lanes a group is held as, a tensor of one axis of 1 to `group most` whole numbers (FR-COMP-034 point 10); any other type, a value on the heap. |
| `row read` | 1461 | A row of a table read as a group (the row of a table as a place, A186): of a table of two axes whose rows are as many elements as the group the read gives, read at one index and kept along the other, that row is read as lanes, checked below the count of rows (written by its type, else read once), and the value of the node is the tensor made of them. |
| `group row write` | 1470 | A row of a table written with a group, the mirror of `row read`: of a table of two axes whose rows are as many elements as the group, written at one index and kept along the other, the lanes of the group are stored as that row, checked below the count of rows (written by its type, else read once). |
| `table row stored` | 1475 | — |
| `one index then kept` | 1482 | — |
| `table row read` | 1488 | — |
| `count asked` | 1497 | The count of the elements of tensor x of type t, for the loop at place q that goes over them: the product of its sizes when its type writes them all, else read once before the loop. |
| `written sizes` | 1503 | The sizes a tensor type writes, when it writes them all. |
| `dim written` | 1508 | — |
| `row on lanes` | 1513 | The row of the registry a call names and what it is on lanes, when it is carried so. |
| `applied in parts` | 1520 | Delivers an application: all arguments at once when they match the parameters, a closure of the function and its arguments when fewer, else the call with as many as the type takes and its result applied to the rest. |
| `sig asked` | 1528 | What a call through a function value of parameters ps and result r knows of how each is held: a type the program does not say is asked of the function value (03 §7). | 1.1.68.167 |
| `type place` | 1531 | — | 1.1.68.167 |
| `fun parts` | 1536 | The parameters and the result of a function type; any other type has none. |
| `partial unit` | 1550 | The function value a node that gives a function fewer arguments than its type has makes: its parameters are the function, the arguments given and the ones it waits for, at the steps of the node; it applies the function to all of them. |
| `pack unit` | 1596 | The function value a step of several parameters makes where one message is given (`TEPack`): it takes the step, its first parameters as they are and the message, opens the message into the rest and calls the step on all of them (FR-COMP-009 point 1). |
| `message opened` | 1638 | The operands of the step: its first `lead` parameters, then the message, opened into the rest of the parameters when they are more than one. |
| `step called` | 1648 | The step called on its operands: its result given, or given twice in a pair. |
| `value of own` | 1660 | Whether the function value of s given values of the types ts is s itself with them: s is a function of the source, and none of those values may be a real, which s takes in its 64 bits and a function value holds as a value (03 §7). | 1.1.68.167 |
| `held whole` | 1663 | — | 1.1.68.167 |
| `reference unit` | 1668 | The function value of a name that is no function of the source, at the node that names it or gives it fewer operands than it takes (a function of the source is its own function value). |
| `named unit` | 1709 | The function value of a name at node e, given first the values of the types `given`: it takes those and the parameters of the type of the node, and calls the name on all of them as a call of it would (`call rhs`), so a field reads its part, a constructor makes its value, a row runs. |
| `given types` | 1720 | The types of the operands of a call, a tuple opened into operands giving those of its parts. |
| `operand types` | 1723 | — |
| `step param` | 1732 | Parameter j of the function value of node n, at its step after the function. |
| `last chunk` | 1739 | The types of the arguments of the last part of an application that gives fewer than its type has, the types of those it waits for, and its result; none when no part gives fewer. |
| `node place` | 1748 | The place of a node's value: its own, or, for a conversion, its level among the conversions written around the node it converts, which carry that node's number. |
| `conversion depth` | 1753 | How many conversions (inject, spread, drop) are written around a node. |
| `held atom` | 1788 | The atom that holds a local where the code stands, the local's own place when none is recorded. |
| `node class` | 1794 | What a node is for its lowering: an atom, a value made of parts, a sequence, a bind, an assignment, a choice, a parallel group, a scope or unread. |
| `call class` | 1833 | A call of an operation on two truths whose left operand may decide it alone (`left decides`) evaluates its right operand only when the left does not; any other call is the value of its parts. |
| `axes parts` | 1841 | The values an axis of a tensor read or written is written with: its index, or its range. |
| `axis parts` | 1844 | The values one axis of a tensor access is written with: its index, or the start and end of its range, none for a kept axis without range. |
| `then class` | 1851 | A `mut` local set and then the rest: the rest reads the local's new atom. |
| `literal atom` | 1885 | The atom of a literal. |
| `rhs of` | 1893 | — |
| type `LoopForm` | 1971 | What a node of the body of an element-wise expression is: a read at letters (each axis at a letter, at a letter over a range, or at an index the same at every element), a read at the place a value gives, a row of the table of scalar operations, a width, a write at letters or at a place, or a leaf, one value for all the elements. |
| type `ReadAxis` | 1976 | How a read at letters takes an axis of its tensor: at a letter, the whole of its index of the space; at a letter over a range, a part of it from the first place of the range; at an index, the same at every element. The ends of a range and an index are leaves, one value for every element. |
| type `ReadAt` | 1980 | An axis of a read once its leaves are atoms: at a letter, at a letter from place b to place c, or at index b. |
| `loop form` | 1982 | — |
| `loop leaves` | 2022 | The nodes lowered before the loop, in the order it takes their atoms. |
| `read axes` | 2028 | The axes of a read at letters: some axis at a letter, each at a letter, a letter over a range, or an index that is a leaf, written alone or with its letter (`k=e`); and, when one is not at a single letter, as many as the type of the tensor writes axes (the place is then on each, 06 loops). Else none, and the read is no read at letters. |
| `axis read` | 2037 | — |
| `letter read` | 2047 | — |
| `leaf form` | 2053 | — |
| `single letter` | 2058 | — |
| `lettered axis` | 2063 | — |
| `rank written` | 2070 | The number of axes a type of a tensor writes, when it writes them. |
| `leaf in loop` | 2076 | The leaf a node of a loop is itself: the tensor read or written, or the node. |
| `parts in loop` | 2087 | The nodes of a loop under a node: the index of a gather, the operands of an operation, what a width cuts, the places and the value of a write. |
| `read leaves` | 2097 | The ends of a range of a read and its index, lowered before the loop. |
| `call parts` | 2104 | The operands of a call: a fold that is a loop takes the leaves of its body, or its tensor. |
| `loop fold` | 2112 | A call of a fold of the registry on an element-wise expression, or on a whole tensor of numbers. |
| `loops over` | 2118 | — |
| `raw element` | 2124 | Whether an element is a number the loop reads as it lies: a word of its width, or a Real. |
| type `LoopMade` | 2133 | The steps of a loop made so far, in order, the atoms of the leaves not yet taken, each tensor read or written at letters with its letters and its type, what went wrong, the place of the loop and the counts of the tensors read or written at a place a value gives that are read before the loop. |
| `loop started` | 2135 | — |
| `bound asked` | 2141 | The count of the elements of tensor x of type t, which bounds a place a value of the next step of the loop gives (or of its write, after the last step): read before the loop when the type does not write it. |
| `each loop` | 2146 | An element-wise expression: a write, or a new tensor of its elements. |
| `made loop` | 2155 | — |
| `write loop` | 2160 | A write at the letters of the space (point 16; some axes at an index when a letter stands twice, point 17) or at the place a value gives (point 14). |
| `fold loop` | 2176 | A fold: of the body of an element-wise expression, or of every element of a tensor. Its number is an Int at 64 bits, or a Real (point 11). |
| `accumulated` | 2184 | — |
| `loop closed` | 2199 | The loop at place q, once its steps are read: over its letters, in the order written until stage 8 orders them. The size of a letter is the count of a range it is read over (the end less the start, made before the loop), else the one a type of a tensor read at it writes (stage 5 found every one written there the same), else that of the first tensor read at it, read once before the loop. A letter read over two ranges that are not the same atoms is refused: their counts would have to be compared, which no check of a shape says. A tensor read or written at letters whose type does not write each of its sizes is checked before the loop to have the sizes of the space, once; a read with a range or an index has each range and index checked inside its axis, and each axis at a single letter checked to be of the size of the letter. |
| `letter sized` | 2216 | The size of letter l, at place a of the letters: the count of a range it is read over, a number a type writes, or the size of the axis of the first tensor read at it, read before the loop into the place of the loop's axis a. |
| `ranges of` | 2224 | The ranges letter l is read over, each once. |
| `range read` | 2227 | — |
| `range at` | 2230 | — |
| `letter unread` | 2236 | A letter no tensor is read at has no size. |
| `letter axis` | 2241 | The axis of a read at letter l plainly, the whole of its index. |
| `written at` | 2248 | The size a read's type writes at letter l. |
| `first at` | 2257 | The first tensor read at letter l plainly, with the axis it is read at there. |
| `reads once` | 2264 | Each tensor read at its letters once. |
| `letters alone` | 2268 | The letters of a read each of whose axes is at a single letter. |
| `alone kept` | 2271 | — |
| `read checked` | 2282 | The checks of read j of r, at place n + j of the loop's asks, and n + j + r (1 + k) for axis k. A read at letters alone: none when its type writes as many axes as its letters and each axis holds by the build (its type writes the number of its letter in the space, or the space took the size of its letter from this axis of this tensor); else the tensor has as many axes as its letters, each of the size of its letter in the space. A read with a range or an index, whose type writes its axes: each axis at a single letter that does not hold by the build of the size of its letter, each range of the size of its letter from its start inside its axis, each index inside its axis. |
| `letters checked` | 2291 | The check that tensor a has the sizes of the letters it is read at; a letter the space has not is a fault of this stage, said where the check stands. | 1.1.68.176 |
| `letter lost` | 2295 | — | 1.1.68.176 |
| `letter extent` | 2299 | The size of letter r in the space of the loop, when it is a letter of it. | 1.1.68.176 |
| `axis checked` | 2304 | — |
| `letter asked` | 2314 | What is asked of an axis of tensor a with the size of its letter. | 1.1.68.176 |
| `axis given` | 2320 | Axis k of tensor a, read at letter r: its type writes the number the space has there, or the space took that size from this axis. |
| `loop made` | 2328 | The value a node of a body gives at each element: a step, or the atom of a leaf. |
| `read made` | 2338 | — |
| `axis taken` | 2346 | An axis of a read with the atoms of its leaves, which are one value for every element. |
| `read place` | 2360 | The place of a read on one axis: the whole of the index of its letter, a part of it from the start of its range, or its index (06, loops). |
| `letter gone` | 2367 | The axis that goes along the index of a letter, when the space has the letter. | 1.1.68.176 |
| `gather made` | 2371 | — |
| `op made` | 2378 | A row at the kind of its operands that go over the elements (all have one, point 13). |
| `arg made` | 2384 | — |
| `operand kind` | 2388 | — |
| `cut made` | 2393 | — |
| `atom taken` | 2397 | — |
| `step pushed` | 2402 | — |
| `loop fault` | 2405 | — |
| `reads noted` | 2409 | — |
| `letters placed` | 2415 | The place of a tensor read or written at its letters: each axis gone along the axis of the space of its letter, from its first place (06, loops: the place of a region whose firsts are 0). |
| `at letters` | 2419 | A node made with the place at the letters rs of a loop over the letters ls. | 1.1.68.176 |
| `MapOver` | 2429 | A call of a map of a tensor (a row carried out as `BodyMap`): its `Mapping`, the tensor and the axes, its collection read at the place its mapping gives. The map goes over a region of the tensor where it lies (`tensor mapped`): a read at axes is not made, and a whole tensor is the region of no axis written, each element. A map whose collection is no tensor (`xs map f` of a list) is a call of its row. | 1.1.68.176 |
| `mapped region` | 2431 | A call of a map of a tensor (a row carried out as `BodyMap`): its `Mapping`, the tensor and the axes, its collection read at the place its mapping gives. The map is made at the axes where the tensor lies (`TensorMap`): a read at axes is not made, and a whole tensor is the region of no axis written, each element. A map whose collection is no tensor (`xs map f` of a list) is a call of its row. |
| `region of` | 2438 | — |
| `firsts taken` | 2452 | The first values of a map of a tensor and the atoms of its axes: a fold takes the atom of its first value, lowered after the tensor; none when it has none. |
| `tensor mapped` | 2470 | A map of a tensor is a call of a walk of the library over a region of the tensor, made here and nowhere else (`region laid`), with the function of the map and the driver of the walk: place after place, or the places as parallel pieces (16 R15). A new tensor of the results is made of the axes the region goes along and then the sizes the type of a result writes (`MadeAlong`), and a region of every axis of it is given to the walk, which writes each result at its place. The results of a function that gives a tensor whose sizes its type does not write are known one by one, and are stacked when all are there; a map that writes where its values lie, or gives its function each value, gives the tensor; a fold, in order, gives its value. A function that takes a tensor is given at each place the tensor of the axes the region does not go along (`of parts`). The statements of node n: the region at step 1, the driver at 2, the new tensor at 3 and its region at 4, the count and the check of axis j places of their own (`AxisCount`, `AxisWithin`). |
| `driven` | 2496 | The call of a walk with its driver, a function value at step 2 of node n: the walk of the places one after the other, or the parallel pieces. |
| `region type` | 2506 | The type of the region of a tensor of type t, for the kind of its elements; none when the runtime library declares no regions, where no map is lowered. | 1.1.68.167 |
| `new use` | 2512 | The walk that writes in a new tensor: the element a function gives, or the tensor it gives, at its place. | 1.1.68.165 |
| `written use` | 2518 | A map that writes where its values lie: the results, or, when its function gives unit, the value it was given (which the function changes where it lies). | 1.1.68.168 |
| `takes parts` | 2525 | Whether the function of a map takes a tensor at each place: its value (after the value so far, for a fold) is a tensor. |
| `axes widened` | 2536 | The axes of a region of a tensor of rank n: with none written, each axis gone along whole; else those written, then each axis after them given whole, as the runtime reads a tensor at fewer axes than it has. |
| type `RegionLaid` | 2545 | The region of tensor t a map of node n goes over (16 R16): for each axis written, fixed at its index, or gone along or given whole from its first place for its count, the count of a range its end less its first (`AxisCount`), of a whole axis its size; each index and range checked inside the size of its axis where the region is made (`AxisWithin`, one stop: `RangeWithin`). |
| `region laid` | 2547 | — |
| `axis laid` | 2550 | — |
| `way of axis` | 2561 | The way of an axis kept whole, gone along (True) or given; and of a range of one, a part. |
| `way of range` | 2566 | — |
| `region rowed` | 2573 | A region of tensor t, made at place q, whose last axis is given whole, of a size its type writes: with where its rows lie, when they are groups (`rows or part`); any other as it is. | 1.1.68.165 |
| `rows or part` | 2580 | The region of tensor t made of the axes laid and then one of z elements given whole: its rows, when z whole numbers are a group (FR-COMP-034 point 10) and the function is given that axis alone; else that axis as any other. | 1.1.68.165 |
| `RowsLaid` | 2589 | Where the rows of a region lie, axis by axis from the last one gone along or fixed: the first row; how many rows the region goes along of the axes read so far and how many the tensor has of them; the jumps, the last axis first; and the statements that work them out, before the walk. An axis whose places do not follow one another in the tensor (a part of it, or one index), with another gone along before it, makes a jump: each time the region has gone along what it has of this axis, it passes the rows it has not. | 1.1.68.165 |
| `rows laid` | 2592 | The region of the axes laid and then one of z elements given whole, with where its rows lie. | 1.1.68.165 |
| `axes of region` | 2599 | Each axis of a region with its own parts. | 1.1.68.165 |
| `axis of rows` | 2605 | What axis j adds to where the rows lie: one gone along whole makes the rows so far that many times as many; a part of one, or one index, `part of rows`. | 1.1.68.165 |
| `part of rows` | 2617 | Axis j, of which the region has c places from lo: the first row is `lo` of its steps further, and the jump, when an axis before it is gone along, is at every c steps of it, past the steps the region has not. | 1.1.68.165 |
| `size of axis` | 2632 | The size of axis j of tensor t: the one its type writes, else read of it. | 1.1.68.165 |
| `number made` | 2639 | The number an operation gives of two atoms, with its statement when the build does not know it: the other of a sum with 0 or of a product with 1; 0 of a product with 0; of two numbers small enough that the result is a word, that result. | 1.1.68.165 |
| `small number` | 2653 | Whether the sum and the product of a number and another such are words. | 1.1.68.165 |
| `number let` | 2657 | A right side bound to the next number of the region made at q. | 1.1.68.165 |
| `gone ways` | 2666 | The ways and the parts of the region of every axis of a new tensor made of the axes a region goes along: each gone along whole (the new tensor has its counts), when the region is of every axis of its tensor; else none written, and the region goes along every axis of the new tensor. |
| `gone parts` | 2671 | — |
| `result sizes` | 2678 | The sizes of what the function of a map gives, when its type says them all: those of a tensor; a value that is no tensor has none. | 1.1.68.165 |
| `call operands` | 2692 | The operands of a call lowered: a map of a tensor read takes its function, the tensor and the parts of its axes where the read was. |
| `first parts` | 2702 | The first value of a fold, among the operands of its call. |
| `contraction of` | 2718 | The letters of each operand of the chain of `@` a call is, when every operand is read at letters. |
| `ranked contraction` | 2727 | The letters of `a @ b` written without letters, when the types of both write their ranks (FR-COMP-010 point 2): the last axis of a with the first of b, every other axis a letter of its own, so it is the product at letters; none when a type writes no rank, as the type of an `@` does (ASSUMPTIONS A192), which the operator of the runtime reads on the values. |
| `rank known` | 2733 | The number of axes the type of a tensor writes, 0 when it writes none or a run of any number. |
| `contracted` | 2739 | The operands of a chain of `@`: the operands of each `@` in it, from the left. |
| `chained` | 2742 | — |
| `read tensor` | 2749 | An operand read at a letter of its own for each of its axes is the tensor it reads; one read along a diagonal, or also at values (`a_(i, j=j)`) or ranges is the tensor that read gives, of the axes it keeps. |
| `read letters` | 2756 | The letters of an operand: those of the axes its read keeps, each with one; an axis at a value gives none, and a read that keeps an axis with no letter is no operand at letters. |
| `product looped` | 2796 | A product at letters (FR-COMP-010 point 2) as one loop (06, an index the result lacks is folded): its space the letters in the order they first come, those of the result after; each operand read at its letters; the body their product (`product so far`); its output a new tensor at the letters of the result (written, else those of one operand only), folding by a sum the letters it lacks (`folding`), in the order of each, so every target gives the same bits (16 R10); a result of no letter a tensor of one element (`axis of one`). For any number of operands and letters; the runtime has no routine for it. |
| `product shaped` | 2818 | A product that keeps no letter is a tensor of one element. | 1.1.68.176 |
| `product read` | 2823 | An operand of a product, read at its letters. | 1.1.68.176 |
| `product types` | 2827 | The types of the tensors a product reads, in the order of its operands. |
| `product so far` | 2831 | Step m + j of the body of a product of m operands: the product so far by operand j + 1. |
| `folding` | 2837 | A sum folds the letters of the space the result lacks; none when it lacks none. |
| `axis of one` | 2844 | A result of no letter is a tensor of one element: the loop has one more index, of count 1, that only its output has, and the output folds every other. |
| `out at one` | 2851 | The output of a product at the one more index. |
| `indexed parts` | 2859 | A product whose result is written with letters is one product with those letters; any other value with letters whose result has them in another order is that value with its axes in the order of the result: one loop that reads it at each element and writes a new tensor whose axes are those of the letters of the result (stage 8 joins it to the loop that made the value). |
| `indexed rhs` | 2864 | — |
| `sized rhs` | 2881 | A tensor checked to have the sizes its type writes (`TESized`, FR-COMP-031 point 15): its value after the check, which stops the program when they differ. A size the type does not write is the tensor's own, read for the check. |
| `size asked` | 2888 | The size a type writes with a number, asked of the run; nothing for one it does not write. |
| `transposed` | 2895 | The tensor v read at each element, written into a new tensor whose axes are the axes of v at the letters rs. A tensor of values is no loop's (FR-COMP-031: a loop goes over numbers). |
| `axes padded` | 2902 | The axes of a tensor read, written or mapped, each kept one with the size its type declares for it (0 when it declares none), so that the runtime reads a tensor of one dimension as the table of rows its type declares (FR-COMP-034 point 13). |
| `axes told` | 2907 | The axes of a read or a write of x as M says them, with what x is, a list or a tensor and the rank its type writes. | 1.1.68.172 |
| `form of axes` | 2912 | What a value of type t read at places is: a list, the one type of the language read so that is no tensor, or a tensor. | 1.1.68.165 |
| `axis sized` | 2917 | — |
| `declared size` | 2922 | — |
| `dims of type` | 2929 | — |
| `map axes` | 2942 | The axes of the collection of a map: of a subscript, its axes, all given; of a collection with no subscript, every axis its type gives, each gone along whole (`whole axes`). |
| `whole axes` | 2980 | The axes of a collection with no subscript, each gone along whole with the size its type declares (`axis sized`), when its type gives their number (stage 8 makes a map over them a loop when its function is scalar steps); none when the type gives no dimensions (`Tensor[Int]`), and the runtime goes along every axis. |
| `axes in m` | 2986 | The axes of M, each with the atoms of its index or its range, read in order from the atoms. |
| `goes along` | 2995 | Whether a map goes along an axis kept: gone along or running with a letter. |
| `made of form` | 3001 | How a tensor of a form is made: from a literal with its dimensions, from zeros or filled. |
| `element of type` | 3007 | How an element of a tensor of this type is held: the element type of a tensor, or the type itself. |
| `place atom` | 3018 | The atom of a place: the held atom of a local, the place itself for any other. |
| `call rhs` | 3027 | A call by the body of its symbol: a constructor makes its value; a field reads its part; a row of the registry is the operation of its row, which takes each operand as its row says (16 R3), or a tensor made of the items of a list at the element kind of the type it gives (`MakesTensor`); a function of the program is called; fewer arguments than the signature wants make a function value of the ones given. `at` is the place of the call. |
| `copied rhs` | 3045 | The one operand of a row that copies (`ByCopy`, the row `pra crossed` of the runtime library), copied in its mutable parts by the type the call gives (ADR-0041 point 3) through the call of the runtime the compiler makes (`value_copied`); the operand itself when the type holds nothing to copy. |
| `row compared` | 3053 | Row k on operands of the types ts. A comparison of two values that hold no real is the row of the same value; of two that may, row k itself; where that hangs on variables of the signature, it is left to the copy that knows them (`RowCompared`, 16 R17). | 1.1.68.165 |
| `free of reals` | 3060 | The variables on which it hangs whether a value of one of the types holds a real: none when none does; nothing when one may, whatever they are. | 1.1.68.165 |
| `variables held` | 3066 | The variables whose values a value of a type holds: a function holds what it captured, and is the same as itself alone. | 1.1.68.165 |
| `row carried` | 3079 | Row k: the call of the runtime library that carries it and fits the operands (`||map`, `||filter` and their spellings `par map`, `par filter` on a list, 16 R15), else the row as an operation (`row rhs`). |
| `place told` | 3085 | The place of a call, as the last operand of a function of the library that is told it. | 1.1.68.172 |
| `gives fewer` | 3093 | Whether a call gives a declaration fewer operands than its signature takes, so that its value is a function of the rest (FR-COMP-014); a signature whose last parameter takes any number of operands takes fewer as a call. |
| `declared sigs` | 3100 | The signatures of a declaration: its one, or each of the types a row of the registry is written for. |
| `record of type` | 3106 | The constructor of a record type and its fields in order (`record layouts`, 3d). |
| `record fields of ctor` | 3110 | The fields of the record a constructor makes, in order. |
| `atom for field` | 3121 | The atom given for a field among the given fields, which the atoms follow one for one. |
| `position of` | 3127 | The position of a symbol in a list from a starting number, if it is there. |
| `field read` | 3135 | Field fd of a record of type t read from a value: its part in the block of the record's constructor, with that block's number of parts; an `Unlowered` fault for a type that is no record or a field it does not hold. |
| `field place` | 3142 | The place of a field written in a record of type t: its position among the fields of t's constructor (a record that extends another holds the fields of both), if t holds it; a field t does not hold is `Unlowered` at the write, an internal error at its place. |
| `update rhs` | 3158 | A record with some fields given: the record made again of the fields given and the parts kept. |
| `kept or given` | 3166 | Field j of the record made again at node n: the value given for it, or the part j it kept. |
| `place held as` | 3172 | How the value of a place is held in the unit being lowered. |
| `lower match` | 3178 | The code after the choice is made once, as a join, when the value goes on to code; the arms jump there with their result and the `mut` locals any arm sets. |
| `choice code` | 3181 | Lowers a choice by where its value goes: when the code after it follows, that code is a join the arms jump to with their result and the mutable locals they set. |
| `joined muts` | 3199 | The `mut` locals set in the arms of a choice at node n, as the parameters of the join after it, and as what its code holds them as. | 1.1.68.167 |
| `joined held` | 3202 | — | 1.1.68.167 |
| `decided code` | 3208 | The left operand of an operation it may decide alone: it is the value when it is the deciding value, else the right operand is; the code after is a join when the value goes on to code, as for a choice. |
| `decided arms` | 3226 | The choice on the left operand: its value when it decides, the right operand lowered otherwise. |
| `set in arms` | 3230 | The `mut` locals the arms of a choice set. |
| `set local` | 3233 | The local a set node assigns, as a list of zero or one number. |
| `with values` | 3268 | When one pattern over several values names what it matches, the values are made that tuple first. |
| `arm joins` | 3275 | Each arm's code is a join whose parameters are the locals its patterns bind; the decision tree jumps to it with the atoms that hold them. |
| `WayCode` | 3284 | A way to take an arm of a choice, with the atoms of the locals its patterns bind; and those of a choice by the number of their rows (`arm rows`). | 1.1.68.169 |
| `way codes` | 3286 | — | 1.1.68.169 |
| `arm taken` | 3291 | The arm row r takes. A number with no row has no arm either: its join is not defined, and the verifier of M refuses the jump, an internal error with its stage and place. | 1.1.68.169 |
| `arm join` | 3296 | Wraps code in the join of one arm, whose parameters are the locals its patterns bind and whose code is the arm's result. |
| `tree code` | 3308 | The label of each arm is given (`labels`): the join of arm j of a choice, or the one join after a pattern. |
| `branched` | 3318 | The code of case i of a test of the decision tree: its path with i added. |
| `pathed` | 3323 | A label of a join the lowering makes, with the path of the decision tree it is written on: the tree writes the guard of an arm on every path that reaches it, and the same join on another path is another label. |
| `other emitted` | 3327 | The code of the default branch of a test, when there is one. |
| `case of` | 3332 | A case reads the parts of the value its head has. A constructor of `Bool` is a truth value of M. |
| `told test` | 3335 | — |
| `made of` | 3345 | — |
| `truth of ctor` | 3353 | The truth value a constructor of `Bool` is; none for any other. | 1.1.68.176 |
| `is member` | 3358 | — |
| `parts read` | 3363 | The parts of a value with a head read in order, each lying where it is told: in every value (a head read with no test, a record kept, a tuple) or where the test of its head holds; which can change, by `head changes`. |
| `part let` | 3370 | Part j: `cs` names whether each of the first parts can change; a part after them cannot. |
| `change at` | 3375 | The change flag of part j in a list, cannot change when the list is shorter. |
| `head shape matrix.Head` | 3384 | What the parts of a value with a head are read from: the block of its constructor or its tuple, of as many parts as the head has, a list that is not empty, a tensor of its rank; an empty list, a literal and a value told only among several constructors have no part, a tuple of none. |
| `head shape` | 3106 | What the parts of a value with a head are read from: the block of its constructor or its tuple, of as many parts as the head has, a list that is not empty, a tensor of its rank; an empty list and a literal have no part, a block of none. |
| `head changes` | 3396 | Which parts of a value with a head can change: those of a record are its fields, a `mut` field can (FR-COMP-037); a part of any other value cannot. A head read with no test reads it as a case does. |
| `field change` | 3406 | Whether a field may change, as its declaration marks it mutable. |
| `arm jump` | 3413 | An arm reached: the jump to its join, with the atoms of the locals its patterns bind. A number the choice has no arm for has no join either: the verifier of M refuses the jump, an internal error with its stage and place. |
| `guarded` | 3424 | An arm with a condition: the condition, read with the locals bound, decides between the arm and the rows below. |
| `condition asked` | 3434 | — | 1.1.68.169 |
| `bound local` | 3437 | The environment with a local held by the atom a decision tree gives it. |

**A row the runtime library carries.** A row of the registry carried `ByLibrary` names the functions of the prelude that carry it (the agents, 06: the protocol is Ridgun of the runtime library). `call rhs` lowers a call of such a row to a call of the one function that fits: as many operands as it takes, and a first operand of its kind (any value, a value of the named type of the library, a function value). `ask` takes its message as the rest of the operands, one value: the tuple of several (`library tupled`). The checker gave the row its types, so exactly one fits; none or two is an `Unlowered` fault at the call (law 5). Not chosen: a twin row for each function of the library (the name a source writes is one row, law 3); the choice made by the checker (the checker reads types and decides no carrying, 05).

## `lib/middle/lower/matching.ridgun` (217 lines)

| Function or type | Line | What it does |
|---|---|---|
| `names the values` | 25 | One pattern over several values is the pattern of the tuple of those values (as cover reads it). |
| `whole pattern` | 30 | Whether a pattern is a name, or a name for a pattern, over the whole value. |
| `way bindings` | 45 | — |
| `whole binds` | 55 | The name a pattern over several values gives to all of them. |
| `binds of` | 71 | The locals the patterns of a list bind, each pattern matched to its atom, each part of a pattern handed the part of its atom. |
| `bound atom` | 75 | The local a pattern binds itself, to its atom. |
| `parts handed` | 84 | The parts of a pattern, each with the part of the atom it binds: the pattern under a name and the one of a member that takes every value of its type read the value itself (ADR-0039), the parts of a pattern with a head the parts of the value with that head. |
| `part atom` | 93 | The part j of the value in an atom with head h, as the place it is read into. |
| type `Decision` | 104 | ── The decision tree (Maranget 2008) ── The column tested is one the first row tests: the leftmost that every row tests, else the leftmost. A head that is every value of the column's type (a tuple, the one constructor of its type, the rank a tensor's type fixes) has its parts read with no test; any other heads are one case each, those no row tells apart one case for all (`heads alike`), with the rows that do not test the column for the values no head names. `NoColumn`: a row tests a column the values matched do not have, which is a fault of this stage. |
| `decision of` | 106 | The decision tree for the rows of a matrix over the atoms of the values matched: tests on the heads of the column chosen, then the rows that remain. |
| `chosen column` | 115 | The column the first row tests that every row tests, else the leftmost the first row tests. |
| `tests at` | 120 | Whether a row tests its column c, that is whether the pattern there has a head. |
| `column first` | 124 | A row with its column c first: the matrix functions test the first column. |
| `moved first` | 127 | The list with element c put first and the others after it in their order. |
| `column left` | 131 | The columns but column c, in their order. |
| `row reached` | 136 | A row of names only is reached: its arm, or, when the arm has a condition, the arm when it holds and the rows below when it does not. |
| `column test` | 141 | The decision for a column: a head that is every value of the column's type (a tuple, the one constructor of its type, the rank a tensor type fixes) is opened with no test (`untested`); any other heads are one case each, with the rows that do not test the column for the values no head names. The rows are held by the head of their column once (`by head`, check.md), so each head and the default read only their own rows: n heads and n rows cost n log n, where a walk of every row for each head cost n times n (FINDINGS E476). |
| `untested` | 178 | Heads one of which the value surely has: one M has no test for, or every head of the values of its type. |
| `head test` | 188 | What M tests for a head of a value of type t; a tuple is tested by nothing. A value of a union is told by its constructor among those of every member, a member that stands for its type and several heads by what tells their values (`kind of heads`). |
| `head tested` | 201 | Whether M tests for a head at all. |
| `head tested matrix.Head` | 201 | Whether M tests for a head at all. |
| `head case` | 152 | Adds to the cases of a test the case of one head, with the types of its parts and the decision of the rows of that head and of names (`specialise` of the grouped rows); a head with no test adds nothing. |
| `decision under` | 158 | What goes on once the value is told to have one of the heads x stands for. |
| `head told` | 163 | The head a case tells: the one a row writes, with its parts, or all those the same rows take among others, of which no part is read. |
| `parts told` | 168 | — |
| `atoms of parts` | 173 | The atoms of the parts of the value in an atom with head h, as many as h has. |
| `literal test` | 210 | The test of M that compares a value with a literal. |
| `default of` | 219 | The rows of names of the grouped rows (`default rows`), for the values no head names; none when the heads are every value of the column's type. |
| `tested type` | 225 | The type of the pattern in the first column of the first row, an error type when there are no rows. |

## `lib/middle/lower/mir.ridgun` (1768 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `MPlace` | 53 | Where a value lives: the node of T that makes it, a local of the function, part k of the value at another place as the head it was found to have (read where a choice takes that value apart: two arms that take two constructors apart read two values, each with its own place), or what the code after the choice of node n gets for local l (`OfJoin n l`, a `mut` local an arm set), or the values the choice of node n matches made one tuple, for an arm whose one pattern names them all (`OfValues n`), or value j that node n makes on its way to its own (`OfStep n j`: a parameter taken apart, the results of a group of `//` lines, the entering of a quota), or conversion k around node n (`OfConversion n k`: T writes a conversion with the number of the node it converts, 03 §6), or place p of a function copied into another at its copy k (`Inlined k p`, written by stage 8), or no place: an operation whose value nobody reads (`Unread`: a count changed, a value given back), or the value of the last call of a path when values are let go after it (`EndValue`: one path has one end, so one such value), or the block a value gave up with its parts (`BlockOf p`: stage 8, for the value made next of its size), or the tuple of the outputs of loops joined into one, by the place of the first (`LoopsOf p`: stage 8), or the record a record made again at node n reads the parts it keeps from (`UpdatedAt n`: each such read is of its own place, whatever else reads that record on the path), or place p after an `Unpack` gave it a holder of its own (`Unpacked p`: stage 8; its own name, as p may be a part read on another path), or what the way at label l of a join written as its ways takes for the place q (`WayPlace l q`: stage 8, `joins parted`; a way may stand inside a way of another join that takes the same q; the block that waits at the jumps to the join l is parameter j of its code, `BlockOf (WayPlace l j)`), or part k of the value at p that a join is given taken apart, its constructor at 0 (`TakenBy p k`, when every value has it; `SlotOf p k`, when only some constructors fill it), or part k of it read at a jump to that join (`TakenAt p k`, `join tagged`). |
| `Whole` | 64 | Why a place is made from another place p, where the reason makes one of each: the block the value at p gave up with its parts (`BlockOf`: stage 8, for the value made next of its size); the tuple of the outputs of loops joined into one, p being the place of the first (`LoopsOf`: stage 8); p after an `Unpack` gave it a holder of its own (`Unpacked`: stage 8; a name of its own, as p may be a part read on another path); the part at p read again from a value that has taken a holder of its own since p was read (`Reread`: stage 8); the lanes parameter p of an operation is given as, where a group crosses a call of it (`LanesIn`, ASSUMPTIONS A189); what an operation gives in the one way before p holds it in the other (`GivenAs`, 03 section 7); what the read at p asks, asked earlier (`EarlyRead`: stage 8, `reads first`). Where the items of the list at p are taken (stage 8, 16 R21): they (`ItemsIn`), how many they are (`ItemCount`), whether they are the function's (`HolderAsk`), what the call that goes over them gave (`TakenBack`) and the end of the range (`RangeEnded`). | 1.1.68.165 |
| `Numbered` | 81 | Why places are made from another place p, where the reason makes several, each with its number k: what the loop at p asks of the shapes of the tensors it goes over before it (`ShapeOf`: the size of its axis k, or a check of a tensor's sizes after them); step k of the loop at p made of operations on lanes (`LanesOf`: stage 8); the count of the elements of the tensor step k of the loop at p reads at a place a value gives, or that the loop writes so when k is the number of its steps, read before it (`CountOf`). Where a group crosses a call whose value is at p (ASSUMPTIONS A189): the lanes argument k is handed as (`Handed`), the lanes of part k of what the call gives back (`BackLanes`), parts 0 to k of them joined, which is what it gives back when it gives several groups (`BackJoined`), and the tensor part k is made into (`BackPart`). Part k of the region at parameter p of a copy made for its form, a parameter of the copy (`RegionPart`: part 0 the tensor, then the parts of the axes in order, 16 R16). A join given the value at p taken apart (stage 8, `join tagged`) takes the number of its constructor at `TakenBy` 0, and its parts at `TakenBy` k when every value has them, else at `SlotOf` k: a slot only some constructors fill, whose value is read where the number says it is there. Part k read at a jump to that join, before it (`TakenAt`). What the rows of a region are read or written with (`RowTaken`): of a region made at p, the numbers that say where its rows lie, from 1 (the lowering, `rows laid`); of a row read or written at p (stage 8, `row of region`), 0 its lanes, and from 1 where it lies. Of the region a map of the node at p goes over, the count of axis k where it is worked out (`AxisCount`), and the check of axis k inside its size (`AxisWithin`): the lowering, `axis laid`. | 1.1.68.165 |
| type `MName` | 122 | The name of a function of M: a declared function, the lambda at node n of function s (or the function value node n makes when it gives a function fewer arguments than its type has), the code of an `idem` function, which its wrapper calls when the arguments are new (FR-COMP-035), or the variant k of an `arch` function, which the processor's features choose at start (FR-COMP-034). A copy of a function for a function value given to its parameter, with how many values that value took from around it (`ForFunction`: stage 8, 16 R7), the round of a function that calls itself last (`RoundOf`: stage 8, 16 R12), the copy of that round for tensors its entry found apart (`ApartOf`: stage 8, 16 R12), and the copy of a round for one set of features, or of an operation a version reaches, one for each function and set (`VersionOf m fs`: stage 8, 16 R18), which holds its set: the calls of operations opened into it later are sent by it, and the back end writes it for the widest level the set holds; the round of one row a turn of a version's round written to take several rows a turn (`RowOf m`: stage 8, 16 R18, `wide turns`), the body of m as it was, written for the set of m; and the copy of a function written for every element type with the kinds a call fixes put for its variables (`ForKinds m ks`: stage 8, 16 R17), one for each callee and kinds. The copy of an operation for g rows (`RowsOf m fs g`, 16 R18): the code a version for set fs runs for a call of m, written for the g rows of a turn, one for each operation, set and g; and the places of the round m between two askings of its ways out, a counted round with none, given of the parameters of m those its work reads and, last, where it stops (`StretchOf m`: stage 8, 16 R18). |
| `MKind` | 126 | What a variable of a signature stands for in a copy (16 R17): a type whose values are of a kind an element of a tensor has, a real among them, or one that is no such kind, by the way its values lie (`KindLies`). | 1.1.68.169 |
| `SaidOf` | 131 | What a call says of a variable of its callee's signature: what it stands for; and that no value of that type holds a real, where none of the listed variables of the function that calls does (none listed: it is known). Of a type that may hold one nothing is said, so a variable nobody speaks of is taken for one that may. | 1.1.68.165 |
| `ValueWay` | 137 | The ways a value that is no element of a tensor of numbers lies: always a block (a text, a list, a record, a function value, a tensor); always a word that is never counted (a truth value, a character, unit); a word or a block, told by its tag (a union with a member held as a word); or as a type the caller itself does not know lies (one taken out of a declared type written without its argument), which may be a real. | 1.1.68.165 |
| `ReadAs` | 142 | How a function reads what a variable of its signature stands for: as the kind of the elements of a tensor; as a value held; or in a call through a function value, which asks the function value how it takes a real where the caller does not know (03 §7); or in a comparison of values that hold it, which reads every part where a real may be. | 1.1.68.165 |
| `WayRow` | 147 | What a copy knows of a variable whose values lie in one way: their type in M; how a place takes one that may be a real; the read that a copy for this way serves, or none when the code of the function as written is that copy; and its number and its word in the name of a copy. | 1.1.68.165 |
| `way row` | 150 | The row of a way: the one place that says what a copy does with it. | 1.1.68.165 |
| `lies as` | 158 | The way the values of a type of M lie. | 1.1.68.165 |
| `kind said` | 165 | What the kinds ks of a copy say of variable v: one they do not name is told by its tag, as the function is written. | 1.1.68.165 |
| `kind told` | 171 | The kind a line of the kinds of a copy says of variable v: none when it is of another, or says whether a type holds a real. | 1.1.68.165 |
| `no real said` | 177 | Whether the kinds of a copy say that no value of variable v holds a real. | 1.1.68.165 |
| type `Label` | 186 | A point control can go to: the code of arm k of a choice (`ArmOf node k`), the code after a choice (`ExitOf node`), the code after a pattern that takes apart the value of node n (`BindOf n`), the label l of a function copied into another at its copy k, or the end of copy k, where its value goes (`InlinedLabel k l`, `CopyEnd k`: stage 8), or way i of the join at l, written as its ways (`WayOf l i`: stage 8, `joins parted`). |
| type `MType` | 203 | How a value is held (07, `repr`): a word that is never counted, or a value on the heap, or the block of a value that gave its parts up, or none (`BlockWord`: stage 8, read once by a `Reuse`), lanes, or a tensor with the kind of its elements (`TensorOf`: 03 §7, 16 R17), the one fact of a type M keeps, since a call that gives a tensor of a known kind where its callee has a variable calls the copy made for it. |
| type `MAtom` | 208 | An atom of M: a variable, a whole number, a real number written as text, a text, raw bytes, or no value. |
| `PlaceKind` | 214 | How a place takes or gives a real (03 §7): in its 64 bits (`IsReal`); as every value lies, a real in a number block (`IsValue`); as the type variable k of the signature stands for says (`IsKindOf k`); or as the function value called says when it runs (`IsAsked`), where the caller does not know the type: the code holds the value as `IsValue` and the call asks. | 1.1.68.169 |
| `MSig` | 217 | What a call through a function value knows of it: how each argument is taken and the result given. | 1.1.68.169 |
| `place kind` | 220 | How a place of a type holds a real. | 1.1.68.169 |
| `data held` | 239 | How a value of a place lies in data whose form does not depend on what it holds (03 §7): a real, and what may be one, as a value; any other as it is. | 1.1.68.168 |
| `kind held` | 247 | The type of a place that holds a real as said: 64 bits, as variable k says, or a value, of which the way says no more: what a list of any type gives, and what a function value called gives, is a word as often as a block. | 1.1.68.168 |
| `place kind key` | 255 | The part of a key a way a real is held makes: which it is, then what it holds. | 1.1.68.165 |
| `element place` | 264 | How an element of a tensor holds a real: one of a tensor of reals its 64 bits; one of a tensor of variable k as k says; any other is no real. | 1.1.68.168 |
| `holds count` | 274 | Whether a value of the type may be a block, and so has holders: every counted value, and an Int, which is a word until it leaves 63 bits and a number block after (ASSUMPTIONS A146). A truth value, unit and the block of a reuse are words of their own. |
| `loop values place` | 293 | A place that holds the values of a loop that gives several (`loop bound`), in its own function or opened into another. | 1.1.68.165 |
| `may stand for` | 301 | Whether a value held as u may be read where one held as t is asked: when both have holders, or neither has; or when u is a word that is never counted, which a place that may hold either takes as it is. The other way round a holder would be lost. | 1.1.68.165 |
| `is block` | 307 | Whether every value of the type is a block, so a holder of one is counted with no question of what it is. | 1.1.68.165 |
| `on heap` | 325 | 117 | Whether a value of a type is on the heap: a counted value, a tensor, a region. |
| type `MCallee` | 346 | What a call reaches: a function of the program, a call of the runtime the compiler makes itself, or the code of a function value (`Through g`), which takes the value itself first (16 R8). A row of the registry is an operation (`Prim`), never a callee. A call through a value is a `Call` like any other, so a call through a value whose value is given back at once is a tail call by the one rule (`last call`). | Up to the repairs of step 5 ordered by the review the application was a right side of its own (`ApplyTo`) beside `Call`, and could never be the last act. |
| type `MElem` | 352 | How an element of a tensor is held: a word of n bytes, signed or not; a real; a counted value, which keeps variable k of the signature when the kind is not known in the function (`ElemCounted (Some k)`, 16 R17): held as a counted value is, the runtime reading each element by what the tensor is, until a copy made for the kind puts the kind in its place. |
| type `MAxis` | 357 | An axis of a tensor read or written: one index, or kept, whether a map goes along it (True) or gives it whole to its function (`arg`), its range if any; and the size its type writes for it, if it writes one. |
| `AxesOf` | 362 | What is read or written at places: a list, which has one axis, as long as its items; or a tensor, with how many axes its type writes, if it writes them, which is true of every value of the type (05, Shapes): with as many said, they are all it has; of one whose type writes no rank the run must ask. | 1.1.68.165 |
| `MAxes` | 365 | The axes of a list or a tensor read or written, from its first. | 1.1.68.172 |
| `AxisAsked` | 369 | An axis by itself: the items of a list, or axis k of a tensor. Whoever asks the size of an axis, or knows a place inside it, names it so, as each lies in memory its own way. | 1.1.68.165 |
| `asked axis` | 372 | Axis k of what the axes are of. | 1.1.68.165 |
| `axes rank` | 378 | How many axes what is read has, when its type says it. | 1.1.68.165 |
| `said axis text` | 384 | An axis as the printer says it. | 1.1.68.165 |
| `axis hashed` | 389 | An axis as a part of the key of what a round knows: the items of a list below every axis of a tensor. | 1.1.68.165 |
| type `MMake` | 400 | How a tensor is made: its elements with its sizes, zeros of the sizes given, the value given at the sizes given, the elements of a list, the lanes of a group, zeros of the axes a region goes along and then of the sizes written (`MadeAlong`), or the tensor given with the axes a type writes. |
| `makes new` | 406 | Whether the value of a right side is made there, so that its place is the one that names it: what is built, a block written again for a new value (`Reuse`), a tensor made, and what a loop gives, a tensor it made or renewed, which the one renewed names no more, or a fold. A tensor given the axes a type writes is no new block (`MadeShaped`). Of a call, a part and the others nothing is said here: they may give what has another name. The holders of a value (16 R6) and the places that cannot name one block (`known apart`) both rest on it, so it is said once. | 1.1.68.165 |
| type `LaneOp` | 455 | An operation on lanes (FR-COMP-034 point 11, ASSUMPTIONS A186); the `Let` that holds it says the lanes it gives. Its operands, in order: - `LanesRead`: a tensor, where rows of it lie, the number of one, their count: the elements of that row, its number checked below the count (a group: row 0 of 1, from 0); the rows are rows of the tensor, each number another one; - `LanesPicked ps`: one group or two; lane k is the lane at position k of the list, the lanes of the second after those of the first; - `LanesAs`: a group, its bytes read as the lanes given; - `LanesEach o`: the operands of row o of the table of scalar operations, at each lane; a word is the same in every lane; - `LanesCut`: a group, each lane cut or widened to the kind given, by its sign (`as U8`); - `LanesLooked`: a tensor, the count of its elements, a group; lane k is the element of the tensor at the place lane k gives, checked below the count; - `LanesGiven`: the words of the lanes, one each; - `LanesCpu k`: the operands of row k of the registry, an instruction of the processor; a group, or a word written in the instruction (an immediate); - `LanesWritten`: a tensor, where rows of it lie, the number of one, their count, a group: the lanes stored as that row, the row checked below the count; it gives no lanes (unit), the mirror of `LanesRead`. |
| type `PrimOp` | 471 | An operation written in place: row k of the registry the back end writes inline, with how the call takes each operand (16 R3); or whether the processor has every feature of a mask (`FeaturesHeld`), read from the words the start kept in the record of the thread, which never change (16 R18, R9): one load, a mask and a compare, the choice of a version; or whether two tensors are apart, not one block (`Apart`: the two values compared once before a loop joined from loops that read and write them, 06 Joining; known at build time of a block the body made, 16 R13); or items put on a list at its front or its back (`ListGrown`, 16 R6). |
| type `ListEnd` | 473 | — |
| type `CallTake` | 481 | How a call of a row takes an operand: it reads it (`OperandRead`), its entry takes the holder the code gives it (`OperandGiven`), its entry takes a holder made where the entry is called while the code keeps its own (`OperandLent`, stage 8), or what it writes holds it from then on and changes nothing in it (`OperandStored`, E824). |
| `call take` | 484 | How a call takes an operand its row reads or takes, before stage 8. |
| `part take` | 493 | How a value made of others takes them: it holds them as they are. A constructor, a tuple, a list and an item put in one, the region of a tensor (16 R16), a tensor given other axes. Stage 8 gives the holder by it (`rhs positions`) and the row of the entry that makes the value says it (`entry row`), so the two are one rule. | 1.1.68.165 |
| `element take` | 498 | How a tensor takes a value written into it or made with it: a tensor of counted values holds the value; any other reads the number. | 1.1.68.165 |
| `carried row` | 506 | A row the lowering writes itself, carried out by scalar operation o on words, with how it takes each operand, as its row says (16 R3). | 1.1.68.165 |
| `row called` | 513 | The call of row k. Every pass that writes one writes it here: how it takes its operands is the row's to say, and no pass has it from another operation (a sum takes its first number, a difference reads it). | 1.1.68.165 |
| `row takes` | 519 | How a row takes its operands before stage 8, as its template says. | 1.1.68.165 |
| type `PartShape` | 528 | What a part is read from: a value of a constructor of n parts (a record too) with where the part lies, a tuple of n parts, a list (part 0 its first element, part 1 the list after it, a new value), or a tensor taken apart by its rank. |
| type `Lying` | 534 | Where a part of a constructor lies: in every value its value can be (`EveryValue`: the only constructor of its type, read with no test), so it may be read wherever that value lives; or only where a test chose its constructor (`AfterTest`) (FINDINGS E315). |
| type `Change` | 539 | Whether a part read can change while the value it is read from lives: a `mut` field can (FR-COMP-037), any other part cannot. A part that cannot change is read from its value, with no count (FR-COMP-002 point 2); one that can is a holder of its own. |
| `RangeEnds` | 543 | How a range of items ends (16 R21): each was taken (`Emptied`), or each was taken and a value put at its number in the block given, which may be the one the items lie in (`Filled`). | 1.1.68.165 |
| `ListAsk` | 547 | What is asked of a list before its items are given up (16 R21): that it and its vector have one holder each and the places are the vector's own (`HeldOnce`); and, for a range that ends filled, that it is also its vector from the first item on (`HeldWhole`). | 1.1.68.165 |
| type `Holders` | 550 | Whether the build knows a value has one holder (`Sole`), or the run must ask (`Asked`) (16, R13). |
| `MadeAs` | 554 | What a block of fixed parts is made as: a value of a constructor, or a tuple. It is said here once: a value made, one made in the block of another, and one rebuilt from all its parts are each read by it. | 1.1.68.165 |
| `shape built` | 558 | What the value is made as that a part is read of by this shape, and of how many parts; none where the shape is of no block of fixed parts, or of one the build makes for itself (a loop's values). | 1.1.68.165 |
| `shape as made` | 568 | The shape by which a part of a value made so, of n parts, is read where it is known to be one. | 1.1.68.165 |
| `size as made` | 573 | The words of the block of a value made so of n parts: a block is written again for any value of its words, whatever either is made as. | 1.1.68.165 |
| type `AxisWay` | 601 | The right side of a `Let`. The memory operations are written by stage 8 alone (06, `own`): one more holder (`Inc`), one less (`Dec`), the block of a value at its last use given to a value made of the same size (`Reuse`), the parts of a value at its last use taken by their places (`Unpack`, 16 R4, with the shape of the block). An `Unpack` whose value nobody reads frees the block when it had the one holder; one bound to a place gives that block, or none, to the `Reuse` that reads the place: the block is written with the new value, and a new block is taken when there is none. A `Reuse` of a value lets it go and writes its block when it had the one holder. A `Dec` of a block frees it. The items of a list are one part of it (`EveryItem`, 16 R21): where they lie, with no holder. While a range of them is gone over, the list is held by the function that opened it, and a truth value w goes along: whether the list was held once when it was asked. `ItemTaken xs a w` gives item a with a holder of its own: the one the list had of it when w, one more when not. `BlockFor x w k n` is the block the values made of the items of list x go into: that of the list when w, the new one row k of the registry gives for n places when not. `ItemsEnd x w e` lets the list go: when w its items are not there any more, or, of a range that ends filled, its block is the one with the values, whose holder it is. How a region takes an axis of its tensor (16 R16): gone along, a place of the walk on each of its places in a range (a part, even one from 0 to the size: no rule makes a part whole) or on each of them (whole: written only where the axis has no range); given whole to the function at each place, in a range (`arg`); or fixed at one index. The runtime walks a part and a whole alike. Where the axis given whole is the last, of n whole numbers as a group has (FR-COMP-034 point 10), each value the function takes is one stretch of memory, a row (`GivenRows n k`, 16 R16): its atoms say where the rows lie, the first row, how many the region goes along, and k jumps, each two numbers: at every so many places, so many rows more. So row c of the region is at `first + c + (every place c passed a jump, its rows)`; a region whose rows are one stretch has no jump. Any other axis given is a `GivenPart`, or a `GivenWhole` where it has no range: a loop reads the one from its first place on, and the other at an index of its own. |
| type `MRhs` | 611 | The right side of a `Let`. The memory operations are written by stage 8 alone (06, `own`): one more holder (`Inc`), one less (`Dec`), the block of a value at its last use given to a value made of the same size (`Reuse`), the parts of a value at its last use taken by their places (`Unpack`, 16 R4). An `Unpack` whose value nobody reads frees the block when it had the one holder; one bound to a place gives that block, or none, to the `Reuse` that reads the place: the block is written with the new value, and a new block is taken when there is none. A `Reuse` of a value lets it go and writes its block when it had the one holder. A `Dec` of a block frees it. |
| type `ShapeAsk` | 622 | What is asked of the shape of a numeric tensor, read where it lies (14 §4, R14): the size of its axis k, the count of its elements (each an `Int`), or that it has as many axes as the sizes given and of those sizes, the run stopping with the message of tensors of other axes when it has not (unit); or that its axis j has the size given, with the same message (unit: an axis of a read at letters beside a range or a fixed index); or that the c places of axis j from place a lie inside its size, the run stopping with the message of an index outside the tensor when they do not (unit: the check of a region where it is made, and of a range or an index of a read at letters, 16 R16). Stage 5 knows a size the type writes; a shape is asked only of what it does not know. |
| type `LoopPlace` | 637 | Where a step reads a tensor, or an output writes one: at one place on each axis of the tensor, in its order (`AtAxes`): the whole of an index of the space (`WholeOf k`: the axis has the size of index k, from 0), a part of one (`PartFrom k first`: the index k plus the atom first, FR-COMP-031 point 2, a range of a region, 16 R16, even one from 0), or one index the same at every element (`FixedAt`); no axis carries a count, the counts are the space's. Whole is written only where it is known: by the lowering of a lettered statement for a tensor read at its letters (stage 5 or a `Shape` proved the sizes) and by a round made a loop for an axis of a region gone along whole. At the element the loop is at, the tensor having the axes of the space; at the place a value of the loop gives, the tensor taken as one row of its elements (point 10), with the count of its elements, which bounds the place: a number where its type writes its sizes, else read once before the loop (an `Int`). The places of `AtAxes` are inside the sizes of the tensor: the region they come from checked its ranges where it was made, and a lettered statement reads at the indices of its space, whose sizes are those of the tensor. |
| type `PlaceAxis` | 639 | — |
| type `LoopArg` | 643 | A value a step reads: that of an earlier step, by its place in the steps, or a number of the function, the same for every element. |
| type `LoopStep` | 648 | A step, its value an element of its kind: an element of a tensor read; a row of the table of scalar operations (common/builtins `ScalarOp`) at a kind; a value cut or widened to another kind (`as U8`, point 13). |
| type `MOut` | 654 | What an output is (06): where its result goes, the indices of the space its place uses, and the operation that folds the indices of the space the place lacks, there exactly when it lacks one: the element starts at the value that leaves the operation as it is, and each place of a lacked index adds to it, in the order of that index. |
| type `OutTo` | 663 | Where the result of an output goes: a new tensor with the axes of its place (at the element those of the space; at axes some of them in another order: the value of a left side with letters, or the letters of the result of a product, FR-COMP-010 point 2); the block of a tensor read for the last time, which the results are written into at the element when it had one holder (`Renew`, stage 8, FR-COMP-031 point 7); the elements of a tensor written where they lie, made apart first when the tensor may be one of the tensors named (`Into`: the guard of stage 8, points 14 and 16); one number from all the elements (`Number`, point 11), its place of no index. |
| type `LoopOut` | 666 | An output: what it is, the kind of its elements, the value it takes at each element. |
| type `MLoop` | 674 | A loop (16 R10): its space, the size of each of its axes, an `Int` (06: a number where stage 5 knows it, else the place a `Shape` read it into, once, before the loop); the order its axes are gone over in from the outermost (stage 8 puts innermost the one most reads step by one along); its steps; its outputs. Its value is that of its one output (a tensor, unit for a write, the number of a fold), or the tuple of them. Every tensor read or written at the axes of the space, or at the element, has the sizes of the space: stage 5 proved it, or a `Shape` checked it before the loop. |
| `CtorOf` | 679 | Where the value a constructor is tested on comes from: of the type that declares the constructor, every value of which is a block of a constructor or a word of one, or of a union (ADR-0039), any value of which may be a word that is no constructor, so nothing of it is read before it is told. | 1.1.68.176 |
| type `MTest` | 684 | What a `Switch` compares: the constructor of a value, a whole number, a truth value, a text, whether a list is empty, the rank of a tensor, or what tells some values of a union from its others (`MemberKind`, common/repr): those of a member with no constructor of the program, or of any of several constructors. |
| type `MCase` | 686 | A case of a `Switch`: its test and its body. |
| type `MBody` | 688 | The body of M: a `Let`, a join point and the jumps to it, a `Switch`, a return, a call in the last place, a stop with its message. |
| type `MFn` | 694 | A function of M: its name, its parameters, its result, its body, and whether it is an operation (`mfn_operation`: the portable definition or a variant of an `arch` function, FR-COMP-034 point 11, whose code is group code; a lambda inside one is not), and what its entry asked of its parameters (`mfn_known`, 16 R19: empty but in the bounded copy of a round). |
| type `Known` | 706 | What the entry of a bounded round asked of a parameter that moves by a number written, true in every round of it (16 R19; 03 §7): the parameter is a word, and so is every number beside it (`word margin`); the parameter moved by a number, 0 or another, is a place inside a size (`SizeAsked`); its sum or its difference with the word that stays is a word. Or of two tensors that stay: their elements lie in two blocks, so what is written in one is read in the other by no row. Or, of the items of a list (16 R21), what no entry asked and every caller gives: the function owns them from the number at one place up to a number that stays: each is there, nobody else takes it, and where the truth value at a place says so the list has no holder but the one that opened the range; and how the range ends. Or, of a range on offer (16 R15) and the items it is of, with their truth value and how they end, what a function given its handle does: one that holds no part of it leaves none of its places to begin when it returns (`SharesItems`); one that holds a part, the range it owns of the same items (`OwnsItems`), leaves that part done or given back (`HoldsPart`). |
| `SizeAsked` | 710 | A size a place is asked inside, the same in every round: that of an axis of a list or a tensor that stays, or a count that stays, a number written or a parameter. | 1.1.68.165 |
| `sizes read` | 713 | The sizes a body reads into places: which axis of what each is the size of. | 1.1.68.165 |
| `size let` | 717 | The size a statement reads, with its place. | 1.1.68.165 |
| `size of count` | 723 | The size a count is: the axis it was read of, else itself. | 1.1.68.165 |
| `word margin` | 732 | How far a number beside another may be from it: a parameter known a word is this far from both ends of the words, so each number at most this far from it is a word with no question of its own. | 1.1.68.172 |
| `number beside` | 736 | The number a right side gives when it is a place moved by a number written: the place, and by how much. | 1.1.68.172 |
| `moved beside` | 743 | — | 1.1.68.172 |
| `numbers beside` | 751 | The numbers beside the places qs in a body: each place bound to one of them moved by a number written, at once or in steps, with that one and by how much in all, at most `word margin`; each of qs is beside itself, by 0, also where the body binds it. The statements are read in the order they run. | 1.1.68.172 |
| `beside noted` | 754 | — | 1.1.68.172 |
| type `Places` | 767 | A place is a tree of numbers, so a set of places is a table by a number each place gives, `mplace key`, whose rows hold the places of that number (a label, `label key`, the same); two places are one when they are equal. A key is a sum of the numbers of the place mixed by a prime under 2^30, so the product of a key and the prime stays inside a word: places of one key are rare, and every look is the log of the size of the set. |
| `key of known` | 770 | The number a thing a round knows is found by. | 1.1.68.175 |
| `knowns found` | 782 | What a round knows, to be found. | 1.1.68.175 |
| `knows so` | 785 | Whether a round knows a thing | 1.1.68.175 |
| `mplace key` | 788 | The number a place gives, from its kind and the numbers inside it. |
| `whole key` | 809 | What tells the places made from one place apart, in its key and in its text: a reason is a row of each. | 1.1.68.165 |
| `numbered key` | 825 | The number of a reason that makes several places from one. | 1.1.68.165 |
| `whole word` | 843 | The word of a reason in the text of its place. | 1.1.68.165 |
| `numbered word` | 859 | The word of a reason that makes several, before the number. | 1.1.68.165 |
| `atom key` | 877 | The number an atom is found by in a table. | 1.1.68.175 |
| `head key` | 890 | The number of the head a part place names. |
| `head mark` | 900 | The mark of the head a part place names in its printed form. |
| `hashed` | 910 | A number mixed from a list of numbers by a prime, kept under 2^30 so the product stays in a word. |
| `text hashed` | 915 | The number a text is found by: a hash of every byte of it. | 1.1.68.175 |
| `literal key` | 918 | The number a literal is found by: its kind and its value, a text by `text hashed`. | 1.1.68.175 |
| `join key` | 927 | The key of the join whose code a place is bound in, or of none. | 1.1.68.168 |
| `label key` | 932 | The number a label gives, from its kind and the numbers inside it. |
| `places none` | 943 | The empty set of places. |
| `out lasts` | 949 | An output that writes a tensor that was there before the loop: its writes are the effect of the loop, kept whether or not the code after reads its value, and its value is unit, so the value of the loop holds the other outputs only (stage 8 `loop bound`, stage 9 `loop result`). |
| `out held` | 956 | How the value of an output is held: a number made of all the elements as an element is, a tensor as a value. | 1.1.68.168 |
| `places has` | 961 | Whether a place is in a set, looked for in the row of its key. |
| `places add` | 964 | The set with a place put in, unchanged when it is there already. |
| `places added` | 971 | The set with every place of a list put in. |
| `places removed` | 975 | The set without a place: its row keeps the others and a row that holds none is gone, so a walk of the set costs what it holds. |
| `places members` | 980 | The places of a set, in no set order. |
| `row of key` | 983 | The places of a row of the table of a set. |
| `found at place` | 989 | A table by place: the value of a place, and the table with a place given a value. |
| `put at place` | 994 | The table with a place given a value: the new one takes the room of the one before, so a place has one entry however many times it is given a value (E618). |
| `gone at place` | 1000 | The table without a place. | 1.1.68.175 |
| `listed put` | 1005 | A table of lists by place with one more item put first in the list of x, where the list stands: a value read n times is n items, and none is copied for the next (`key map grown`). | 1.1.68.175 |
| `in bucket` | 1009 | The lists of the places of one key, few: two places seldom share one. | 1.1.68.175 |
| `listed at` | 1015 | The list of a place in a table of lists; empty for one that has none | 1.1.68.175 |
| `place of pair` | 1020 | The place of a pair of place and value. |
| `places joined` | 1024 | The union of two sets. |
| `key joined` | 1027 | — | 1.1.68.172 |
| `places less` | 1031 | The places of the first set that the second has not. | 1.1.68.176 |
| `key less` | 1034 | The places of one key the second set has not; nothing when none is left. | 1.1.68.176 |
| `Ahead` | 1049 | What the code from a point on reads of what is bound above it: the places it reads before a jump, and the joins it jumps to, itself or through the code of another, whose code reads the rest. What the code of a join reads is in a table by its label, once. A set of all of it at each point would hold in each way of a choice what is read after the join of that choice, the same in each: to put the ways together, or to ask what one reads and another does not, would cost n for each choice of a chain of n, and a list written with n sums is such a chain (FR-COMP-047 point 11). A place the code of one of those joins reads is not among those read before the jump: it is read by the join, said once. Two ways that go to one join then differ in what each reads of its own, and to tell them apart costs that and not all that is alive. A place the code of one of those joins reads is not among those read before the jump: it is read by the join, said once. Two ways that go to one join then differ in what each reads of its own, and to tell them apart costs that and not all that is alive. A place the code of one of those joins reads is not among those read before the jump: it is read by the join, said once. Two ways that go to one join then differ in what each reads of its own, and to tell them apart costs that and not all that is alive. A place the code of one of those joins reads is not among those read before the jump: it is read by the join, said once. Two ways that go to one join then differ in what each reads of its own, and to tell them apart costs that and not all that is alive. A place the code of one of those joins reads is not among those read before the jump: it is read by the join, said once. Two ways that go to one join then differ in what each reads of its own, and to tell them apart costs that and not all that is alive. | 1.1.68.172 |
| `ahead none` | 1051 | — | 1.1.68.172 |
| `join ahead` | 1056 | What the code of the join at l reads, and the joins it goes to: nothing for a join that is not around the code read, whose code is read with it. | 1.1.68.172 |
| `jump ahead` | 1062 | A jump reads what the code of its join reads. | 1.1.68.172 |
| `ahead has` | 1065 | — | 1.1.68.172 |
| `ahead without` | 1069 | Before a statement: without the place it binds, with the atoms it reads. | 1.1.68.172 |
| `ahead reading` | 1072 | — | 1.1.68.172 |
| `read around` | 1078 | What is read around each place of a statement, by what each place reads: at the places before it, and at those behind it with what is read after the statement. One walk from each end, so a statement of n places costs n: to gather the others for each place would cost n for each. | 1.1.68.165 |
| `atoms passed` | 1085 | What is read before the atoms of a place noted, then those atoms read. | 1.1.68.165 |
| `ahead joined` | 1089 | Before a choice: what any of its ways reads. | 1.1.68.172 |
| `jumps besides` | 1095 | The joins the first goes to and the second does not. | 1.1.68.176 |
| `own reads` | 1099 | The places of a set that the code of none of these joins reads. | 1.1.68.176 |
| `ahead past` | 1104 | Before the join at l, by what is read ahead of its rest and by its code (less its parameters): the code is read when a jump of the rest goes to it. | 1.1.68.172 |
| `JoinsApart` | 1115 | What the code of some joins reads and that of others does not, for the joins told apart so far in a function, by both lists. A label is one join of the function, and what its code reads does not change from one jump to the next: a choice of n conditions between two joins asks the same at each, and the answer is worked out once (FR-COMP-047 point 11). | 1.1.68.176 |
| `ahead apart` | 1120 | The places read ahead of one point and not of the other, in the order of their keys. What the first reads of its own is in no join both go to, so only the joins of the second alone are taken from it; the code of a join the first alone goes to may read what any of the second reads. What the first reads of its own is in no join both go to, so only the joins of the second alone are taken from it; the code of a join the first alone goes to may read what any of the second reads. What the first reads of its own is in no join both go to, so only the joins of the second alone are taken from it; the code of a join the first alone goes to may read what any of the second reads. What the first reads of its own is in no join both go to, so only the joins of the second alone are taken from it; the code of a join the first alone goes to may read what any of the second reads. What the first reads of its own is in no join both go to, so only the joins of the second alone are taken from it; the code of a join the first alone goes to may read what any of the second reads. | 1.1.68.172 |
| `jumps apart` | 1129 | What the first joins read and the second do not. Of the second, the first of the list is taken from the answer for the rest of them: a jump into a join lists the joins its code goes to after it, so the joins around are told apart once for all those inside. | 1.1.68.176 |
| `apart noted` | 1142 | An answer kept by both lists of joins, and given. | 1.1.68.176 |
| `ahead beside` | 1147 | What is read ahead of each way of a choice but that way, the choice reading `start` itself, and what is read before the choice: one walk from each end of its ways. | 1.1.68.176 |
| `way passed` | 1153 | What is read before a way noted, then the way read. | 1.1.68.176 |
| `m kids` | 1159 | The bodies directly inside a body: the rest of a `Let`, the two bodies of a `Join`, every case and the default of a `Switch`. |
| `m map kids` | 1171 | The body with each body directly inside it given to `f`: what a pass that rewrites some forms ends with. |
| `other kid` | 1181 | The default body of a switch given to a function, when there is one. |
| `Instead` | 1189 | What a body reads in place of its atoms: a table by the place read, of atoms or of places; one by the atom, where a constant has another in its place as well; or every place, or those of a set, under a name of their own: that of a copy at a site, that of the way at a label. It is a value and not a function: who puts it in a body is written once and not once for each table (16 R7). | 1.1.68.165 |
| `atom instead` | 1192 | The atom read in place of an atom: itself where nothing is said of it. | 1.1.68.165 |
| `place instead` | 1198 | What is read in place of a place. | 1.1.68.165 |
| `constant instead` | 1211 | What is read in place of a constant: only a table by the atom has another. | 1.1.68.165 |
| `atoms instead` | 1221 | The atoms read in place of a list of atoms. | 1.1.68.165 |
| `atom beside` | 1225 | The atom beside a in the table; a itself where it has none. A key may be that of several atoms, so each is compared. | 1.1.68.165 |
| `place named` | 1231 | The place that stands for a place: itself where the table names none. | 1.1.68.165 |
| `place under` | 1237 | A place of a copy is under its site; a value nobody reads stays so. | 1.1.68.165 |
| `atoms mapped` | 1243 | The body with each atom it reads put by `f`: a value put in place of a variable. |
| `site mapped` | 1249 | One statement with each atom it reads itself put by `f`, the bodies inside it as they are: a walk that learns values as it goes down puts them into each statement as it comes to it, and never into the rest of the body once for each value learned. | 1.1.68.175 |
| `places of way` | 1262 | A code whose own places are those of the way at label l (`WayPlace`): a code written once for each of several ways that one path may take in turn binds, in each, places that no other binds. The places it reads and does not bind are left as they are. | 1.1.68.169 |
| `places bound` | 1268 | The places a form binds itself. | 1.1.68.169 |
| `placed on way` | 1278 | — | 1.1.68.169 |
| `place on way` | 1284 | — | 1.1.68.169 |
| `callee mapped` | 1290 | The callee with the atom it reads put by `f`. |
| `callee atoms` | 1297 | The atom a callee reads: the function value a call goes through. |
| `loop mapped` | 1304 | A loop with each atom put by `f`. |
| `step mapped` | 1307 | — |
| `loop place mapped` | 1313 | — |
| `place axis mapped` | 1319 | — |
| `axes from zero` | 1327 | The place of each index of a space of n axes, from 0, in order: the place that reads the tensor of the sizes of the space at each element. |
| `at every axis` | 1332 | Whether a place is every index of a space of n axes whole, in order: the tensor has the sizes of the space (the one test of it; a part from 0 is not one). |
| `arg mapped` | 1335 | — |
| `out mapped` | 1340 | — |
| `mout mapped` | 1343 | — |
| `out to mapped` | 1346 | — |
| `loop atoms` | 1354 | The atoms a loop reads: the sizes of its space, the tensors its steps read, the numbers they read, the tensors its outputs write or renew, those a guard compares. |
| `shape source` | 1359 | The tensor a new tensor of a loop takes its axes from: the first read at the element, or at every axis of the space in its order, which has the sizes of the space. |
| `source kept` | 1362 | — |
| `step atoms` | 1371 | — |
| `loop place atoms` | 1377 | — |
| `place axis atoms` | 1383 | — |
| `arg atoms` | 1389 | — |
| `out atoms` | 1394 | — |
| `mout atoms` | 1397 | — |
| `rhs mapped` | 1404 | The right side with each atom put by `f`; a place an `Unpack` gives up is an atom too. |
| `axes each` | 1431 | — | 1.1.68.172 |
| `axis mapped` | 1434 | An axis of a tensor with each atom it holds given to a function. |
| `place mapped` | 1439 | The places an atom turns into when given to a function: the place when it stays a variable, none otherwise. |
| `last call` | 1452 | A call whose value is given back at once is the last act (16 R1): the one home of the rule, read by the lowering and by `simplify`, and checked by the verifier. |
| `tails written` | 1463 | The body with each call whose value is given back at once written as a tail call. |
| `free site` | 1471 | The first number of a site that no place or label of a function is under, its parameters as well as its body (a copy of `specialise` has parameters under a site): a copy put in the body takes it, so its places are new. |
| `sites of form` | 1474 | The numbers of the copies that the places and labels a form of a body defines come from. |
| `place site` | 1485 | The number of the copy a place comes from, when it is a place of a copy. |
| `label site` | 1490 | The number of the copy a label comes from, when it is a label of a copy. |
| `m size` | 1497 | The number of forms of a body: what `simplify` makes smaller each round. |
| `m sites` | 1500 | What a function picks from each body of a tree of bodies, all of them gathered; linear in the size of the body. |
| `places read` | 1504 | The places a body reads, in it and in every body inside it. |
| `site atoms` | 1508 | The atoms one statement reads, without the bodies inside it. |
| `atom place added` | 1518 | — |
| `printed m` | 1531 | One function on one line: its symbol, its parameters with how each is held, and its body. |
| `let made` | 1537 | The value each statement of a body makes, with its place. |
| `lets by place` | 1542 | The value each place of a body is bound to, found by the place. | 1.1.68.175 |
| `made place` | 1545 | — |
| `made rhs` | 1548 | — |
| `self calls` | 1552 | The arguments of every call a function makes of itself. |
| `self call at` | 1555 | — |
| `known place` | 1568 | The parameter a fact a bounded round knows is of (16 R19). |
| `known places` | 1579 | Every place a fact names: the parameter it is of, and the tensor, the count or the word it is read beside. |
| `atom places` | 1592 | The place an atom is, if it is one. | 1.1.68.165 |
| `size places` | 1598 | The places a size is read from. | 1.1.68.165 |
| `ends atoms` | 1603 | The block a range that ends filled puts its values in. | 1.1.68.165 |
| `ends mapped` | 1608 | How a range ends, its block as `f` says. | 1.1.68.165 |
| `known kept` | 1614 | The facts that stay true of a copy whose parameters are given: those whose places are all its parameters; a fact of a parameter the copy took apart or replaced says nothing of it (16 R19). A copy for forms or for a function value keeps these. |
| `entry facts` | 1621 | What a function knows because its entry asked it. That it owns the items of a list, or is given a range of them on offer, is no such fact: whoever calls it gives them, and the walk of a held range asks that of every call (middle/opt/owning). | 1.1.68.165 |
| `knows asked` | 1625 | Whether a function knows what its entry asked: only such a function is called under conditions. | 1.1.68.165 |
| `is said` | 1629 | Whether a condition holds where these facts do: it is one of them, or one of them says it. No entry asks it then (16 R19). | 1.1.68.165 |
| `range says` | 1634 | Whether a range of items a function owns says a condition. Its first number and its last lie between 0 and the count of the list, as the walk of ranges asks of every call (middle/opt/owning), so each of them is a word. | 1.1.68.165 |
| `condition handed` | 1639 | A condition a function knows of its parameters, said of what a call gives for them; none where it gives a number written, or nothing. | 1.1.68.165 |
| `place handed` | 1666 | The place a call gives for a parameter. | 1.1.68.165 |
| `owns items` | 1672 | Whether a fact says that the function owns the items of a list, or shares them. | 1.1.68.165 |
| `known faults` | 1685 | A function that knows what its entry asked (16 R19) calls itself only with each parameter it knows itself, or moved by a number from itself: what the entry asked at the first and the last value of the parameter then holds in every round (a turn moves it by its rows). Who calls it is a fact of the program, read from its calls (`known callers`, optimiser.md), given as `told`: the callers of every such function that say less (`callers otherwise`). |
| `moved fault` | 1691 | — |
| `moved by number` | 1699 | — |
| `known text` | 1705 | What a bounded round knows, as its printer writes it after its result; nothing when it knows nothing. |
| `known fact text` | 1710 | — |
| `moved text` | 1731 | By how much a place is moved, as the printer writes it after the place: nothing for 0. | 1.1.68.172 |
| `mname text` | 1737 | The printed name of a function of M. |
| `set named` | 1763 | 801 | A set of features in a name: each mask as its word and its bits, joined by `+`; the set of none as `none`. |
| `kind fixed text` | 1768 | 806 | — |
| `form fixed text` | 1771 | — |
| `ways text` | 1775 | The form of a region: the code of each axis (`way letter`). |
| `way letter` | 1781 | — |
| `parts apart` | 1790 | Each way of a region with the parts of it, those after its tensor. | 1.1.68.165 |
| `gone counts` | 1795 | The counts of the axes of a region gone along, in their order: the space of a walk over it. The parts of such an axis are its first place and its count. |
| `given counts` | 1799 | The counts of the axes of a region given to the function at each place, in their order: the sizes of the tensor it is given. | 1.1.68.165 |
| `axis given` | 1803 | The size a region gives for one axis of the tensor: none for an axis that is gone. | 1.1.68.165 |
| `way parts` | 1814 | — |
| `gone way` | 1818 | Whether a region goes along an axis taken so, a part of it or the whole. |
| `given way` | 1828 | Whether a region gives an axis taken so to the function, a part of it or the whole. | 1.1.68.165 |
| `way key` | 1832 | The part of the key of a copy made for forms that a way of an axis makes: which it is, then what it holds. | 1.1.68.165 |
| `way code` | 1841 | — |
| `parts of way` | 1849 | — |
| `set written for` | 1859 | 859 | The set of features a function is written for: that of the version of a round it is or is made from (a round, a copy for a function value); none for the rest (16 R18). |
| `whole text` | 1885 | A region made of every axis of its tensor is printed with `!`: its form is known. |
| `held text` | 1889 | The printed form of a place with how it is held. |
| `mplace text` | 1892 | The printed form of a place. |
| `label text` | 1912 | The printed form of a label. |
| `reused text` | 1923 | The operands a row reuses, is lent or stores, by their places. |
| `shape text` | 1932 | A part of a constructor is printed bare; of a tuple, a list or a tensor with its kind. |
| `mtype text` | 1941 | The printed form of how a value is held. |
| `lane op text` | 1957 | — |
| `atom text` | 1969 | The printed form of an atom. |
| `atoms text` | 1980 | The printed forms of atoms, separated by a space. |
| `mcallee text` | 1983 | The printed form of what a call reaches. |
| `sig text` | 1989 | What a call through a function value knows of the reals, when it says any. | 1.1.68.168 |
| `place kind text` | 1994 | — | 1.1.68.168 |
| `operation name` | 2002 | A row of the registry as it is printed: by its name, which stays when rows are added before it. | 1.1.68.169 |
| `variables text` | 2008 | The variables a comparison hangs on, as they are printed. | 1.1.68.165 |
| `rhs text` | 2011 | The printed form of the right side of a let. |
| `crossed text` | 2051 | The variable a crossing is of, when it is of one. | 1.1.68.168 |
| `ask mapped` | 2056 | What is asked of a shape, each atom put by `f`. |
| `size mapped` | 2064 | A size asked given to a function; none stays none. |  |
| `asked size text` | 2069 | A size asked of an axis; `*` where none is. |  |
| `ask atoms` | 2073 | — |
| `ask text` | 2081 | — |
| `loop text` | 2090 | — |
| `loop step text` | 2093 | — |
| `loop place text` | 2099 | — |
| `place axis text` | 2106 | The whole of an index of the space; a part of one, plus its first place; a fixed index after `@`. |
| `arg text` | 2112 | — |
| `loop out text` | 2117 | — |
| `number text` | 2125 | One number of all the elements is spelled by its fold; any other place of it as a place. |
| `folded text` | 2129 | — |
| `fold word` | 2134 | — |
| `scalar word` | 2141 | The spelling of a row of the table of scalar operations in the printer. |
| `holders text` | 2166 | The printed form of whether the build knows one holder or the run asks. |
| `elem text` | 2170 | The printed form of how an element of a tensor is held. |
| `element number` | 2179 | The number of a kind of element, as the runtime numbers them (core/entries.ll): a whole number of 2^w bytes is 2w, one more when it has a sign; then `Real`, then a counted value. |
| `element bytes` | 2186 | The bytes of an element of a kind: a whole number its own, a `Real` or a counted value a word. |
| `lanes bytes` | 2193 | The bytes of a value of lanes: its lanes times the bytes of their kind; none for any other type. |
| `width rank` | 2211 | w for 2^w bytes. |
| `kind code` | 2218 | The part of a key a kind of element makes: which kind it is, then what it holds. The number the runtime knows a kind by (`element number`) is another fact, and no key is made of it. |
| `fixed code` | 2226 | The part of a key that what a copy is made for at a variable makes, in the same way. | 1.1.68.168 |
| `made for` | 2233 | What a copy is made for at a variable, as a word of letters and digits, one for each: a part of the symbol of the copy and of its printed name. | 1.1.68.165 |
| `sign bit` | 2239 | One for a kind with a sign, else none: the bit a number of a kind holds for its sign. |
| `rhs kinds` | 2244 | The kinds of the elements an operation reads, writes, makes or is asked the shape of. |  |
| `step kind` | 2254 | — |  |
| `out kind` | 2259 | — |  |
| `kinds of fn` | 2263 | The kinds on the types of a function and on the elements it works on. |  |
| `body kinds` | 2266 | — |  |
| `type kinds` | 2272 | — |  |
| `elem counted` | 2280 | Whether an element is held as a counted value: one of a counted kind, or of a kind not known. |
| `elem known` | 2288 | Whether a function knows how the elements of a kind lie: any but those of a kind a variable of its signature stands for, which the runtime reads at the kind the tensor keeps. | 1.1.68.165 |
| `elem signed` | 2296 | Whether an element of a kind is read widened by its sign: a whole number of a kind with sign; the bits of a Real and a counted value are read as they lie. |
| `made text` | 2302 | The printed form of how a tensor is made. |
| `size written text` | 2311 | — |  |
| `axes text` | 2315 | The printed forms of the axes of a tensor access, separated by commas. |
| `rank text` | 2320 | That a list is read; what the axes said of a tensor leave out: nothing when they are all; else how many the type writes, or that it writes none. | 1.1.68.172 |
| `axis text` | 2327 | The printed form of one axis of a tensor access. |
| `size text` | 2332 | — |
| `ends text` | 1726 | How a printer writes what a range leaves of its block. | 1.1.68.165 |
| `going text` | 2336 | How a kept axis goes, in the print of M: `along` or `whole`. |
| `test text` | 2340 | — |
| `kind text` | 2354 | — |
| `body written` | 2366 | What a form of a body is written as, with the forms inside it in their places (`text of tree`). | 1.1.68.176 |
| `case written` | 2376 | What a case of a choice is written as, its body in its place. | 1.1.68.176 |
| `other written` | 2379 | The same of the body taken by any other value; nothing when there is none. | 1.1.68.176 |
| type `MSeen` | 2388 | Each variable is defined before its uses on its path and once on it; each `Jump` goes to a `Join` that encloses it, with as many atoms as the join has parameters. What the walk sees on a path: the places defined, and the joins in reach with their number of parameters. |
| `verify m` | 2390 | The faults of a function of M: places defined twice or used before they are defined, jumps outside their join or with the wrong number of values, bad field places and tail calls not written. A place defined with two types in one function is a fault too (`typed faults`). |
| `comparisons left` | 2394 | The comparisons whose row hangs still on a variable: the first pass of stage 8 decides each (16 R17), so one after it is a fault. | 1.1.68.165 |
| `comparison left` | 2398 | What is said of one statement: of a comparison still undecided, its row and its variables. | 1.1.68.165 |
| `labels twice` | 2404 | A label defined twice in a function is a fault: the passes after the lowering find a join by its label. |
| `join defined` | 2410 | The label a statement defines: a join's, else none. |
| `typed faults` | 2422 | The places of a function defined with two types: each definition is compared with the first one (`Unread` holds no value); the passes after keep their facts by place. With the same table it says a tensor read as a number (`tensors as numbers`). |
| `said both ways` | 2430 | The places a function says to be a list and a tensor. The two lie in memory each its own way, so a size asked of one as if it were the other reads another word of its block (`AxisAsked`). | 1.1.68.165 |
| `listed places` | 2436 | A place read as a list, put with those met. | 1.1.68.165 |
| `said wrongly` | 2440 | The fault of a place asked for an axis of a tensor when it is a list; faults before it are kept. | 1.1.68.165 |
| `typed axis` | 2448 | What the type of a place says it is: a tensor of numbers has a type of its own; a list and a tensor of values are counted blocks both. | 1.1.68.165 |
| `axis known of` | 2453 | What a fact the entry of a bounded round asked says of a place. | 1.1.68.165 |
| `axes said of` | 2465 | What a form of a body says of the places it makes, reads, writes and asks. | 1.1.68.165 |
| `tensors as numbers` | 2475 | A tensor where a number is read: an operand of a step of a loop, a place a value gives, a place of an axis. Its word is the address of its block, so a gap of the lowering is an internal error and no program (law 5; FINDINGS E582). |
| `step numbers` | 2482 | The atoms a step of a loop reads as numbers. |
| `arg number` | 2489 | The atom of an operand of a step, none for the value of a step before. |
| `tensor as number` | 2493 | The fault of one atom. |
| `defined held` | 2500 | The place and type a site of M defines. |
| `first type kept` | 2510 | The first type seen of each place. |
| `place of held` | 2515 | The place of a parameter, with how it is held dropped. |
| `body faults` | 2518 | The faults of a body: `hand down` hands each body what is seen on its path, the places defined and the joins in reach (`seen kids`), and each form is checked against it (`seen faults`). |
| `seen faults` | 2522 | The faults of one form of a body, by what was seen above it. |
| `seen kids` | 2534 | The bodies directly inside a form, each with what is seen there: a place after the form that defines it, the parameters of a join in its code, the join in what follows it. |
| `rhs atoms` | 2544 | The atoms a right side reads. |
| `axes atoms` | 2571 | The atoms the axes of a tensor access hold. |
| `axis atoms` | 2574 | The atoms one axis of a tensor access holds: its index, or the start and end of its range. |
| `row fault` | 2585 | A row operation whose number names no row of the registry: every stage after the lowering reads the row (how it takes and hands its operands, whether it acts, what it stops), so none of them can be right; stage 5 makes none such (`carried row`), so one is an internal error of the stage that made it, said at its place. Or one that takes an operand another way than its row: the holder it gives would be let go by nobody, or by both. Or one of fewer operands than the row has, or more: its entry would read what nobody gave it. | 1.1.68.165 |
| `take before` | 2593 | How the row of a call takes an operand: one stage 8 lends is one the row takes. | 1.1.68.165 |
| `part fault` | 2600 | A part of a record read or written at a place no type gives; a list read at other than one index, or written, which no list is. |
| `lanes fault` | 2641 | Lanes held by what makes them (A186): an operation on lanes gives lanes of a kind of whole number, 1 to 64 of them (FR-COMP-034 point 10); lanes are made by an operation on lanes or are the value of another place; a pick writes its positions, lanes given are one word each, a read of a tensor has its four operands. |
| `loop faults` | 2659 | A loop that reads what it cannot: a step that reads a step not before it, an output of a step the loop has not, an axis the space has not; a loop with no output. |
| `out like` | 2674 | A new tensor at the element takes the axes of a tensor the loop reads of the sizes of its space; one at axes takes each size from the space. |
| `step faults` | 2679 | — |
| `place faults` | 2685 | — |
| `index sized` | 2694 | Index k of the space has a size, an atom of its own (`MLoop`), never no value. |
| `index of place` | 2699 | — |
| `twice placed` | 2707 | A new tensor a loop makes has an axis for each index its place takes: at one index for two axes, nothing would write the other elements. A tensor read or written where it lies is gone along its diagonal there (FR-COMP-031 point 17). | 1.1.68.165 |
| `twice met` | 2714 | The first of some indices that stands again after it, said. | 1.1.68.165 |
| `indices of place` | 2721 | The indices of the space a place on the axes takes, axis by axis. | 1.1.68.165 |
| `every element` | 2725 | Whether a place on the axes is every element of its tensor once the loop has ended: each axis the whole of an index, and no index at two of them. | 1.1.68.165 |
| `whole axis` | 2729 | Whether an axis is taken whole, along an index. | 1.1.68.165 |
| `arg faults` | 2735 | — |
| `out faults` | 2741 | — |
| `mout faults` | 2744 | — |
| `fold faults` | 2752 | An output folds exactly when its place lacks an index of the space (06), and one number has the place of no index. |
| `indices lacked` | 2760 | The indices of a space of `rank` indices that a place does not use: those an output folds (06). |
| `last fault` | 2770 | A call whose value is given back at once is the last act, a tail call (16 R1): nothing may be written after it. |
| `bound faults` | 2807 | Places bound together (the parameters of a function or of a join): each is defined once, against the path before them and against the others. |
| `defined fault` | 2811 | The fault of a place defined when it is already defined on the path; the place nobody reads is exempt. |
| `atoms faults` | 2817 | The faults of the atoms a form reads, that is those used before they are defined or read from the place nobody reads. |
| `atom fault` | 2820 | The fault of one atom: a variable that is the place nobody reads, or one not defined yet on the path. |
| `jump fault` | 2834 | The fault of a jump to a label with no enclosing join, or with a number of values that is not the join's parameters. |
| `joined label` | 2841 | The label of a join in the table of joins in reach. |
| `MRules` | 2845 | The rules a function of M is read against: those of its form, and those of who holds each value (stage 8, `own`). | 1.1.68.165 |
| `rules word` | 2848 | The word of the internal error a broken rule is said with. | 1.1.68.165 |
| `m faults` | 2854 | The faults a verifier finds in a function, each said as an internal error of the rules it breaks, at the place of the declaration its function comes from. |
| `unit of sym` | 2860 | The function of the source a name is a unit of: a lambda inside it, or the code of an `idem` one. A unit is written in the variables of that function, so where the function names a unit of its own, a variable of either is the same variable (16 R17); any other name says its kinds (`ForKinds`). | 1.1.68.173 |
| `name sym` | 2869 | The symbol a function is written under: a lambda, a variant, the code of an `idem` function and a copy are of the symbol of the function they come from. |

When you change a function, change its row.

**Why a label carries the path of the decision tree (FINDINGS E441).** The tree writes the guard of an arm on every path that reaches it, so the code of a guard is lowered once for each path, and a join it makes (a choice, `and`, `or`) is written as many times. The passes after the lowering find a join by its label, so a label names one join in its function: each case of a test adds its number to the path (`branched`), a join the lowering makes takes that path in its label (`pathed`), and the verifier says a label defined twice (`labels twice`). A place may be defined on two paths (the layout gives it one slot); a label may not, since a jump must find one join. Not chosen: a guard lowered once as a join of its own, which cannot go on to the code that follows it on each path; passes that find joins by scope, four passes made to know what one label can say.

**Why `and` and `or` on truths are a choice (FR-COMP-013 point 2, FINDINGS E435).** The right operand is not evaluated when the left decides the result. Which value of the left decides is data of the operation, `left decides` in the table of scalar operations (its absorbing value: false for `and`, true for `or`); `call class` reads it for a call of two truths and the node is a choice on the left operand (`decided code`), with a join when the value goes on to code, as a match. Not chosen: a condition on the names `and` and `or` (law 4: the cases differ in data); a function of the prelude that takes the right side as a function value (a closure made at every `and`); the same on whole numbers and tensors, where the operations work on bits and every bit is one result, so both sides run.

**Why an agent is made with the mark `waits` of its step.** 06 says the mark `waits` of the step decides whether a step may run on the caller's thread. Stage 6 has the marks (`front/check/marks.ridgun`), so the rule of what a value does where it runs stays there: `step waits` joins the marks of the nodes of the step of each node that makes an agent, by `node marks`, and the lowering adds the answer as the last operand of the call (`waits given`). The runtime keeps it in the agent and reads it where a drain starts. Not chosen: the lowering computing marks of its own, a second home for the rule; and a guess by the size of the step, which the stone forbids.

**Why the key of a constant is made of all of it (FINDINGS E724).** `atom key` is a number and not the atom: two atoms may share one, so whoever asks a table by it compares the atoms after. That is right with any key and quick only with one that tells most atoms apart. The length of a text does not: codes, dates and names are of one length by the hundred. So a text is found by a hash of all its bytes (`text hashed`), a literal by its kind and its value. Not chosen: the number of the constant in the pool, which is made at stage 9, after the passes that ask; a map ordered by the text, a second kind of table beside that of every other atom.

## The loops over elements in M (06, loops; FR-COMP-031)

**Why.** A loop is one right side of M, `Loop MLoop`: its space, the size of each of its axes as an atom (06), the order of its axes, its steps (an element read at the axes of the space it takes, at the element, or at the place a value gives; a row of the table of scalar operations at a kind; a width taken), and its outputs, each of four forms: `Fresh` (a new tensor, written by the lowering), `Renew` (the block of a tensor read for the last time, written by stage 8; `Sole` when the build knows it has one holder), `Into` (the elements of a tensor written where they lie, with the tensors it must be made apart from, filled by stage 8), `Fold` (a number from all the elements). Every pass of M reads a loop through `loop atoms` and `loop mapped`, so none needs to know its inside; the verifier checks that each step reads only the steps before it and that a place of axes names axes of the space. `LoopsOf p` is the place of the tuple of the outputs of loops stage 8 joins. A size a type writes is a number (stage 5 has compared every size written at one letter, and checked a size known only at run where a type writes it: `Sized`, ASSUMPTIONS A187); a size no type writes is read once from the first tensor read at its letter, before the loop, into `ShapeOf q a` (`Shape (AxisSize a)`, R14); a tensor read or written at letters whose type does not write the loop's numbers is checked once before the loop (`Shape (SizesAre …)`, the one place `shapes differ` stands), and a whole tensor, read at its element, takes its count. `loop closed` makes these from the reads it noted (`lm_reads`), and each maker of a node gives them with its right side (`NodeMade`), so no size is asked inside a loop and none at all when the types say them (E502). Not chosen: three kinds of space (the axes of a tensor, every element, a region), which made two operands of sizes the types state compared at run time, and a whole tensor a second form beside a size; an entry of the runtime that compared two tensors (`tensors_alike`), which a check of each size in place replaces. Not chosen either: a loop as a function of its own (a call per element, or an inliner that must undo it), a tree of expressions in M (M is atoms and `Let`s; the steps are that, inside one element).

| Function or type | File | Line | What it does |
|---|---|---|---|
| `LoopPlace` | mir.ridgun | 276 | Where a step reads a tensor, or an output writes one: at the indices of some axes of the space, one for each axis of the tensor in its order (the first or the last axes of the space, FR-COMP-031 point 2); at the element the loop is at, the tensor having the axes of the space; at the place a value of the loop gives, the tensor taken as one row of its elements (point 10). |
| `LoopArg` | mir.ridgun | 282 | A value a step reads: that of an earlier step, by its place in the steps, or a number of the function, the same for every element. |
| `LoopStep` | mir.ridgun | 287 | A step, its value an element of its kind: an element of a tensor read; a row of the table of scalar operations (common/builtins `ScalarOp`) at a kind; a value cut or widened to another kind (`as U8`, point 13). |
| `MOut` | mir.ridgun | 293 | What an output is (06): where its result goes (`OutTo`), the indices of the space its place uses, and the operation that folds the indices of the space the place lacks, there exactly when it lacks one: the element starts at the value that leaves the operation as it is, and each place of a lacked index adds to it in the order of that index (the design session, 2026-12-20, 06 "An index the result lacks is folded"). |
| `OutTo` | mir.ridgun | 302 | Where the result of an output goes: a new tensor with the axes of its place; the block of a tensor read for the last time, written into at the element when it had one holder (`Renew`); the elements of a tensor written where they lie, made apart first when it may be one of the tensors named (`Into`); one number from all the elements (`Number`), its place of no index. |
| `LoopOut` | mir.ridgun | 305 | An output: what it is, the kind of its elements, the value it takes at each element. |
| `MLoop` | mir.ridgun | 313 | A loop (16 R10): its space, the order its axes are gone over in from the outermost (stage 8 puts innermost the one most reads step by one along), its steps, its outputs. Its value is that of its one output (a tensor, unit for a write, the number of a fold), or the tuple of them. |
| `ShapeAsk` | mir.ridgun | 261 | What a `Shape` asks of a tensor: the size of its axis a; the count of its elements; that it has the sizes given (the run stops with the message of tensors of other axes); that its axis j has the size given (`AxisIs`, the same message); that c places of axis j from place a lie inside it (`RangeWithin`, the message of an index outside). |
| `loop mapped` | mir.ridgun | 525 | A loop with each atom put by `f`. |
| `step mapped` | mir.ridgun | 528 | — |
| `loop place mapped` | mir.ridgun | 534 | — |
| `arg mapped` | mir.ridgun | 556 | — |
| `out mapped` | mir.ridgun | 561 | — |
| `mout mapped` | mir.ridgun | 564 | — |
| `out to mapped` | mir.ridgun | 567 | Where an output goes with each atom given to `f`. |
| `loop atoms` | mir.ridgun | 575 | The atoms a loop reads: the tensor of its space, the tensors its steps read, the numbers they read, the tensors its outputs write or renew, those a guard compares. |
| `shape source` | mir.ridgun | 580 | The tensor a new tensor of a loop takes its axes from: the first read at the element, or at every axis of the space in its order, which has the sizes of the space. |
| `source kept` | mir.ridgun | 583 | — |
| `step atoms` | mir.ridgun | 592 | — |
| `loop place atoms` | mir.ridgun | 598 | — |
| `arg atoms` | mir.ridgun | 610 | — |
| `out atoms` | mir.ridgun | 615 | — |
| `mout atoms` | mir.ridgun | 618 | — |
| `loop text` | mir.ridgun | 1095 | — |
| `loop step text` | mir.ridgun | 1098 | — |
| `loop place text` | mir.ridgun | 1104 | — |
| `arg text` | mir.ridgun | 1117 | — |
| `loop out text` | mir.ridgun | 1122 | — |
| `number text` | mir.ridgun | 1130 | One number of all the elements spelled by its fold; any other place of it as a place. |
| `folded text` | mir.ridgun | 1134 | The fold of an output in the printer, after its place. |
| `fold word` | mir.ridgun | 1139 | — |
| `scalar word` | mir.ridgun | 1146 | The spelling of a row of the table of scalar operations in the printer. |
| `loop faults` | mir.ridgun | 1566 | A loop that reads what it cannot: a step that reads a step not before it, an output of a step the loop has not, an axis the space has not; a loop with no output. |
| `out like` | mir.ridgun | 1581 | A new tensor at the element takes the axes of a tensor the loop reads of the sizes of its space; one at axes takes each size from the space. |
| `step faults` | mir.ridgun | 1586 | — |
| `place faults` | mir.ridgun | 1592 | — |
| `index sized` | mir.ridgun | 1601 | Index k of the space has a size, an atom of its own (`MLoop`), never no value. |
| `arg faults` | mir.ridgun | 1638 | — |
| `out faults` | mir.ridgun | 1644 | — |
| `mout faults` | mir.ridgun | 1647 | The faults of the place of an output and of its fold (`fold faults`). |
| `fold faults` | mir.ridgun | 1655 | An output folds exactly when its place lacks an index of the space, and one number has the place of no index (06). |
| `indices lacked` | mir.ridgun | 1663 | The indices of a space that a place does not use: those an output folds (06). |
| `element number` | mir.ridgun | 1184 | The number of a kind of element as the runtime numbers them (core/entries.ll): 2w for a whole number of 2^w bytes, one more with a sign, 8 for `Real`, 9 for a counted value. Here, beside `MElem`, since the key of a copy made for kinds reads it as well as the layout (law 3: one numbering of kinds; it was in back/runtime/entries). |
| `width rank` | mir.ridgun | 1210 | w for 2^w bytes. |
| `kind code` | mir.ridgun | 1218 | A number of its own for each kind: the runtime's number, and 10 + k for variable k of a kind not known (16 R17). The key of a copy made for kinds and its name in the code. |
| `sign bit` | mir.ridgun | 1226 | One for a kind with a sign, else none. |
| `elem counted` | mir.ridgun | 1282 | Whether an element is held as a counted value: of a counted kind, or of a kind not known. |

**Why a product at letters is a loop, and why not otherwise (the design session's ruling of 2026-12-20, 06 "An index the result lacks is folded"; 16 R10; FINDINGS E529).** The product was one call of `tensor_contract`, which read every element through its letters at run time: 20 to 33 times the time of the compiler before for two matrices of 400 and of 800. An output now names the indices of the space its place uses, and folds by a `ReduceOp` those it lacks (`MOut OutTo LoopPlace (Maybe ReduceOp)`); so a product is a `Loop` like any element-wise expression: stage 8 joins it, gives it versions by level, and puts innermost the index most of its reads and its output step along by one (R10, the output counted as a read: `a_ik @ b_kj` goes i, k, j, its inner index the one both `b` and the result step along). The sum of each element is in the order of its folded index wherever that index stands, so the bits are the same on every target; where a loop folds Reals over two or more indices, their order is the order of the sum and the loop keeps its order (`order kept`). The new tensor starts as the zeros the runtime makes it of, the start of a sum; a fold that does not start at zero on a new tensor is refused by the layout (no lowering writes one). Not taken: a form of M for a product read by its own pass (a second kind of loop: no versions, no joining, nothing R10 orders); a quick path for two axes beside the routine (law 4). `a @ b` without letters is the same product where the types of both write their ranks: the last axis of the first with the first of the second (`ranked contraction`), one meaning and one path. The operator `@` of the runtime (`rg_x40`), which reads the ranks at run time, stays only for an operand whose type writes no rank, as the type of an `@` does (ASSUMPTIONS A192; E505/E513).

## The lowering of an element-wise expression (FR-COMP-031)

**Why.** An element-wise expression of T (`TEEach`) is one loop: its leaves (each tensor read, and each operand that is one number for all the elements) are lowered first, in the order the loop takes their atoms (`loop leaves`), then its body is read from its leaves up into steps (`loop made`): a read at letters takes the axes of the space its letters name, a read at a place takes the value of the step that gives it, a row takes the kind of its operands that go over the elements (all have one; `as` lets two kinds meet), a width is a cut. Its output is a new tensor of the kind of its value, a write at its letters or at the place a value gives (`Into`), or, given to a fold of the registry, the fold, at 64 bits for integers (point 11); a fold of a whole tensor of numbers is a loop over its elements. The space is the axes of the first read of all the letters. Not chosen: a call of the runtime per operation of the expression (a tensor made for every operation), an interpreter of the expression at run time (07 and 14 describe one; we build none, ASSUMPTIONS A154). A read whose type writes as many axes as its letters is not checked when each axis holds by the build: its type writes the number of its letter, or the space took that size from this very axis (`axis given`); before, the tensor the size was read from was checked against itself, a read of its axes and a comparison that always holds.

| Function or type | File | Line | What it does |
|---|---|---|---|
| `LoopForm` | lowering.ridgun | 1766 | What a node of the body of an element-wise expression is: a read at letters (each axis at a letter, at a letter over a range, or at an index the same at every element), a read at the place a value gives, a row of the table of scalar operations, a width, a write at letters or at a place, or a leaf, one value for all the elements. |
| `ReadAxis` | lowering.ridgun | 1771 | How a read at letters takes an axis of its tensor: at a letter, the whole of its index of the space; at a letter over a range, a part of it from the first place of the range; at an index, the same at every element. |
| `ReadAt` | lowering.ridgun | 1775 | An axis of a read once its leaves are atoms: at a letter, at a letter from place b to place c, at index b. |
| `NodeMade` | lowering.ridgun | 1180 | The right side of a node with what is asked before it: the sizes of the tensors its loop goes over and the checks of their shapes, each a `Let` of a `Shape`. |
| `LoopMade` | lowering.ridgun | 1929 | The steps of a loop made so far, in order, the atoms of the leaves not yet taken, each tensor read or written at letters with its letters and its type, and what went wrong. |
| `loop form` | lowering.ridgun | 1777 | — |
| `read axes` | lowering.ridgun | 1824 | The axes of a read at letters: some axis at a letter, each at a letter, a letter over a range, or an index that is a leaf; when one is not at a plain letter, as many as the type writes axes. Else none. |
| `axis read` | lowering.ridgun | 1833 | One axis of a read as a `ReadAxis`, when it is one. A value given at its letter (`k=e`) is the place of its axis, as the value alone. |
| `letter read` | lowering.ridgun | 1843 | An axis at a letter, over a range whose ends are leaves or over none. |
| `leaf form` | lowering.ridgun | 1849 | Whether a node is a leaf of a loop. |
| `single letter` | lowering.ridgun | 1854 | Whether an axis of a read is at a plain letter. |
| `lettered axis` | lowering.ridgun | 1859 | Whether an axis of a read goes over a letter (plainly or over a range). |
| `rank written` | lowering.ridgun | 1866 | The number of axes a type of a tensor writes, when it writes them. |
| `loop leaves` | lowering.ridgun | 1818 | The nodes lowered before the loop, in the order it takes their atoms. |
| `leaf in loop` | lowering.ridgun | 1872 | The leaf a node of a loop is itself: the tensor read or written, or the node. |
| `parts in loop` | lowering.ridgun | 1883 | The nodes of a loop under a node: the index of a gather, the ends of the ranges and the indices of a read, the operands of an operation, what a width cuts, the places and the value of a write. |
| `read leaves` | lowering.ridgun | 1893 | The ends of a range of a read and its index, lowered before the loop. |
| `call parts` | lowering.ridgun | 1900 | The operands of a call: a fold that is a loop takes the leaves of its body, or its tensor. |
| `loop fold` | lowering.ridgun | 1908 | A call of a fold of the registry on an element-wise expression, or on a whole tensor of numbers. |
| `loops over` | lowering.ridgun | 1914 | — |
| `raw element` | lowering.ridgun | 1920 | Whether an element is a number the loop reads as it lies: a word of its width, or a Real. |
| `loop started` | lowering.ridgun | 1931 | — |
| `bound asked` | lowering.ridgun | 1937 | The count of the elements of tensor x of type t, which bounds a place a value of the next step of the loop gives (or of its write, after the last step): read before the loop when the type does not write it. |
| `each loop` | lowering.ridgun | 1942 | An element-wise expression: a write, or a new tensor of its elements. |
| `made loop` | lowering.ridgun | 1951 | — |
| `write loop` | lowering.ridgun | 1956 | A write at the letters of the space (point 16; some axes at an index when a letter stands twice, point 17) or at the place a value gives (point 14). |
| `fold loop` | lowering.ridgun | 1969 | A fold: of the body of an element-wise expression, or of every element of a tensor. Its number is an Int at 64 bits, or a Real (point 11). |
| `accumulated` | lowering.ridgun | 1977 | — |
| `loop closed` | lowering.ridgun | 1992 | The loop at place q, once its steps are read: over its letters, in the order written until stage 8 orders them. The size of a letter is the count of a range it is read over, else the size a type writes, else that of the first tensor read at it. A letter read over two ranges of other atoms is refused. A read at plain letters whose type does not write each size is checked to have the sizes of the space; a read with a range or an index has each range and index checked inside its axis and each plain axis checked of the size of its letter. |
| `letter sized` | lowering.ridgun | 2009 | The size of letter l, at place a of the letters: the count of a range it is read over (its end less its start), a number a type writes, or the size of the axis of the first tensor read at it plainly, read before the loop. |
| `ranges of` | lowering.ridgun | 2017 | The ranges letter l is read over, each once. |
| `range read` | lowering.ridgun | 2020 | The ranges of one read at letter l. |
| `range at` | lowering.ridgun | 2023 | The range of one axis at letter l. |
| `letter unread` | lowering.ridgun | 2034 | A letter no tensor is read at has no size. |
| `letter axis` | lowering.ridgun | 2039 | The axis of a read at letter l plainly, the whole of its index. |
| `written at` | lowering.ridgun | 2046 | The size a read's type writes at letter l. |
| `first at` | lowering.ridgun | 2055 | The first tensor read at letter l, with the axis it is read at there. |
| `reads once` | lowering.ridgun | 2062 | Each tensor read at its letters once. |
| `read checked` | lowering.ridgun | 2088 | The checks of read j: at plain letters, none when its type writes the sizes and each holds by the build, else the sizes of the space; with a range or an index, each axis (`axis checked`). |
| `letters alone` | lowering.ridgun | 2074 | The letters of a read each of whose axes is at a plain letter. |
| `alone kept` | lowering.ridgun | 2077 | — |
| `axis checked` | lowering.ridgun | 2095 | Axis k of a read with a range or an index: at a plain letter, of the size of the letter unless it holds by the build (`AxisIs`); over a range, its count of places from its start inside the axis (`RangeWithin`); at an index, that place inside the axis. |
| `axis given` | lowering.ridgun | 2106 | Axis k of tensor a, read at letter r: its type writes the number the space has there, or the space took that size from this axis. |
| `loop made` | lowering.ridgun | 2114 | The value a node of a body gives at each element: a step, or the atom of a leaf. |
| `read made` | lowering.ridgun | 2124 | A read at letters: its axes with the atoms of their leaves, read at the place each gives (`read place`). |
| `axis taken` | lowering.ridgun | 2130 | An axis of a read with the atoms of its leaves, one value for every element. |
| `read place` | lowering.ridgun | 2144 | The place of a read on one axis: the whole of the index of its letter, a part of it from the start of its range, or its index. |
| `gather made` | lowering.ridgun | 2150 | — |
| `op made` | lowering.ridgun | 2157 | A row at the kind of its operands that go over the elements (all have one, point 13). |
| `arg made` | lowering.ridgun | 2163 | — |
| `operand kind` | lowering.ridgun | 2167 | — |
| `cut made` | lowering.ridgun | 2172 | — |
| `atom taken` | lowering.ridgun | 2176 | — |
| `step pushed` | lowering.ridgun | 2181 | — |
| `loop fault` | lowering.ridgun | 2184 | — |
| `letters noted` | lowering.ridgun | 2188 | A tensor read or written at letters, with its letters and its type. |
| `reads noted` | lowering.ridgun | 2191 | A tensor read at axes, with its axes and its type. |
| `letters placed` | lowering.ridgun | 2196 | The place of a tensor read or written at its letters: each axis the whole of the index of its letter. |

**Why a read over a range or at an index is a read of the loop (the design session's ruling of 2026-12-20, E472).** `m_(0..2, j) * 2` and `m_(i, 2) + 1` read m at a part of an axis and at one index: the place of the read says it, axis by axis (`ReadAxis`, then `PartFrom` and `FixedAt`), and the loop is one loop, as a read at plain letters is. Before, such a read was a leaf: a value made before the loop. The letter of a range takes the count of the range as its size (a range is a part even when it starts at 0; no rule makes it whole), and the checks before the loop are the region's (16 R16): the range and the index inside their axes, a plain axis of the size of its letter. A new tensor of such a loop is at every axis whole, its sizes those of the space, so it needs no tensor of its sizes (`out like`, layout `sized words`). The verifier asks each index of the space to have a size: an axis that is its whole, or its count (`index sized`), never a size made up.

**Why one rule for every map of a tensor.** `m_ij map f` (a new tensor) and `map f in m_ij` (the tensor itself) are one map: the row of each says, in its `Mapping` (common/builtins), whether it runs on threads, whether its results go into a new tensor, and the place of its function and of its collection among its operands; `mapped region` reads the collection at that place, `written back` gives where the results go (`NewBack` of the element kind of the value of the call, or the tensor itself, by the type of the function), and both are one `TensorMap` of M and one entry of the runtime (`tensor_map`, whose sixth word says where the results go). The rows `_ map _` take a list or a tensor by their types, so `xs map f` of a list is the call of its row as before (FR-COMP-010 point 3, the owner's decision of 2026-12-18; FR-COMP-014 point 1). A map of a tensor calls its function, a value, at each element, so it is a call of the runtime and not a loop; the block of a tensor read for the last time is renewed only by the rule of loops (16 R13), which a map does not reach: it makes its new tensor. Not chosen: a row `map _ _` with the function first (two readings of the same words, FINDINGS E331), a walk of its own for the new tensor (two rules for one map), a rule of reuse of its own for the map.

**Why the value of a left side with letters is a product or one loop (FR-COMP-010 point 2, FINDINGS E373, E374).** `TEIndexed rs x` gives x with its axes in the order of the letters rs. When x is a product with letters, the runtime makes it in that order at once: the letters of the result follow `>` in the text it reads. When x is read at letters in another order, one loop reads it at each element and writes a new tensor whose axes are those of rs (`Fresh (AtAxes …)`, each size set from the space); stage 8 joins that loop to the loop that made x, and keeps the loops that read the new tensor apart (`fresh away`). Same order: x as it is. Not chosen: a runtime entry that transposes (a second path beside the loop, law 7); an order kept in the tensor and read later (every reader would have to know it).

**Why fold is a map of a tensor (FR-COMP-010 point 3, FINDINGS E376).** The owner's rule reads the collection of map, `||map` and fold by one rule with the operator as data: `Mapping` says what is made of the results (`IntoNew`, `WhereRead`, `FoldedFrom k`). A fold of a tensor is `TensorMap` with `FoldBack`, its first value an atom, and the runtime reads the steps as the map does (`rg_along_steps`), then folds them in order. Not chosen: a fold row of its own beside the map (a twin of the reading of the collection).

## Groups lowered as lanes (FR-COMP-034 points 2, 10, 11; ASSUMPTIONS A186, A188; FINDINGS E501)

**Why.** A row of groups (`ByLanes`, common/builtins: a pick, a conversion of widths, a group written with its numbers, an instruction) gives a value of M of type `Lanes`, the element and the number of lanes its type writes (`group lanes`); each operand that is a group is read as lanes once (`lanes read at`: a tensor read whole into lanes, `LanesRead` at row 0; lanes already made are used as they are), and the row is one right side `OnLanes` (`lanes op of`, `lane atoms`). A row of a table, `keys_(r,)`, is the same read at row `r` (`row read`, `table row read`), not a copy. A small loop over one group (an element-wise expression whose space is the lanes of a group) is made into one operation on lanes by the optimiser (middle/opt/loops, `laned fn`), so `a_i xor b_i` on two groups is one `LanesEach SXor`. A look-up `t_(s_i)` is bounded by the count of the table (`bound asked`: `AtValue x c`, `c` a number when the type writes every size, else the count read once before the loop into a place `CountOf`, so the loop asks nothing of the runtime at an element). A group becomes a tensor only where it is stored, returned or handed to a call (`lanes delivered`, `MadeLanes`). Stage 5 refuses a group whose size the type does not write (A188), so every group has its number of lanes at the build. Not chosen: the tensor an instruction writes made at step 1 of the node and renewed (`into first`, A184: a block for each instruction, a copy for each conversion; E501 measured 89 ns of conversions and 265 ns of row copies in a round of 10 ns); groups as lanes only inside variants (the design session widened A186: the portable definition holds its groups as lanes too, so it is not a second, slower form of the same code).

**Why a row written with a group stores its lanes (ASSUMPTIONS A186; FINDINGS E501).** A row of a table read as a group is read as lanes at its offset (`row read`); a row written with one, `out_(at,) = ctr block ...` in the loop of AES, was the tensor made of the lanes handed to the runtime with a block of its places each row. The place of a row is the same fact both ways, so `group row write` is the mirror of `row read`: of a table of two axes whose rows are as many elements as the group, written at one index and kept along the other, the lanes of the group are read (`LanesRead` of the value, which the identities take from the lanes the value was made of) and stored as that row (`LanesWritten`: a tensor, the row, the count of rows written by the type or read once, the group; it gives unit and acts on its tensor), the row checked below the count. Not chosen: an identity of stage 8 on `TensorWrite` (it would read the count of rows again, which the type gives here); a row written element by element (four stores where one holds).

**Why an operation takes and gives its groups as lanes (ASSUMPTIONS A189; FINDINGS E501).** The groups handed between `arch` functions as blocks were most of the time left in SHA-256 and AES after groups became lanes inside a function. How a value crosses a call of an operation is `Crossing`, read from the signature of the `arch` function (`operation sig`), so its portable definition, every variant and every call of it read one fact: `taken as` gives a parameter that is a group (`group held`: one written size, 1 to `group most`, whole numbers) `AsLanes`, any other `AsHeld`; `given as` gives a result that is a group `AsLanes`, a tuple of two or more groups of one kind of lane `AsJoined` (their lanes joined in order, one result of lanes), any other `AsHeld`. A tuple of groups of different kinds stays a block: one result has one kind of lane, and a second form for it would be a second path (law 7). The callee (`lower unit`, operations only): a group it takes is the parameter `LanesIn p` of type lanes, and the body starts with the tensor made of those lanes at the place the body reads (`lanes taken`); what it gives back is read as lanes at each return (`returns as lanes`, before `tails written`): a tuple taken apart into parts, each read as lanes, then joined (`tuple lanes read`, `lanes joined`); a call in the last place stays one when its callee gives back the same crossing, else its value is returned so. The caller (`delivered`, a call of an operation with every parameter): each group handed is read as lanes first (`handed before`), and what comes back is made a tensor of the lanes, the parts of a joined result picked from them (`fitted call`, `back made`, `parts picked`); in the last place of an operation that gives back the same crossing it is a tail call (`operation delivered`). Inside both a group is a tensor made of lanes, which the optimiser reads back as the lanes (`lanes made`) and drops where nothing else reads it: a group stays a block only where it is stored in another value, where a place of it is written, or where it is handed to a function that is no operation. Not widened to every function: a tensor handed to a function that is no operation is written through (FR-COMP-011 point 3, R5). An operation given as a function value has the second entry of 16 R8: `valued name` names `ValueOf`, whose code (`value units`, middle/lower/compose `lowered fn`) takes blocks, calls the operation by `fitted call` and gives back a block; `is reached` drops it where no value names it. Not chosen: blocks across every call (the time measured), lanes for every function (R5 breaks), a name or a list of operations (law 4: the fact is that the symbol is an `arch` function).

## `lib/middle/lower/reals.ridgun` (382 lines)

The two ways a real is held, and where a program goes from one to the other (03 §7). A real is its 64 bits in a variable, a parameter, a result, a part whose type is written `Real` and an element of a tensor; inside data whose form does not depend on what it holds it is a value as any other, a number block. The lowering writes each place with the type of what it holds; this pass, the last of stage 7, reads what each statement asks of its atoms (`rhs wants`) and what it gives (`rhs gives`), and writes `RealHeld` or `RealRead` where the two differ, and nowhere else. A choice reads its value as it is held, so it crosses nothing. A place is crossed once where the code that follows sees it: what is bound before a join is seen by its code, what the path to the join binds is not. The verifier reads the same two functions (`real faults`), so a crossing left out is an internal error with its place, never a number read as an address. What is known where the walk of a function stands: the type of each place bound; the place that holds each crossing seen from here, by the place it would have in the code of no join; the join whose code it is; the types of the parameters of each join; and the type of the result.

| Function or type | Line | What it does |
|---|---|---|
| `CrossView` | 29 | What is known where the walk of a function stands: the symbol it is written under; the type of each place bound; the place that holds each crossing seen from here, by the place it would have in the code of no join; the join whose code it is; the types of the parameters of each join; and the type of the result. |
| `crossed program` | 31 | — |
| `crossed fn` | 34 | — |
| `view of fn` | 37 | — |
| `types bound` | 40 | — |
| `way held` | 46 | How a place of a type takes a real, when a value of it can be one: 64 bits, a value of the heap, or a value of a variable. A word, a truth value, a tensor are never crossed. |
| `atom way` | 54 | — |
| `call sig` | 70 | How a call takes its n arguments and gives its result: a function of the program as its parameters and its result are held, with the kinds of its name put in; a function value as the call says; a call of the runtime takes and gives values. |
| `values sig` | 76 | — |
| `held for ask` | 80 | The caller holds a value where the function value called says how it takes it. |
| `declared sig` | 90 | How the function a name says takes and gives its values: a unit of the function that calls it, in the variables they share; any other, with the kinds its name says. |
| `sig held` | 99 | — |
| `kinds in sig` | 102 | — |
| `kind given` | 107 | How a place of the callee's variable v holds a real, for the kinds a call names: as the variable of the caller that stands for it, a real when the type is, else a value. |
| `registry ways` | 118 | How a row of the registry takes and gives reals: in 64 bits where every type the row has says `Real`; a row for several types takes values. |
| `row ways` | 125 | How a row takes and gives reals given its operands: one that reads or writes an element of a region as the elements of the region are held (16 R16), any other as its types say. |
| `region elem` | 134 | The kind of the elements of the region given first; a value when no region is. |
| `where real` | 141 | — |
| `fun words` | 146 | — |
| `fun gives` | 150 | — |
| `rhs wants` | 155 | What a right side asks of each of its atoms, in the order of `rhs atoms`. |
| `written place` | 173 | What is written in a tensor: an element, held as its kind says, or a tensor of them, given to the places the axes leave whole, which is a value. |
| `is tensor place` | 178 | — |
| `width taken` | 185 | What is read at the width of a real is a real, or a whole number, which is made one. |
| `made kinds` | 191 | How each part of a block is held: a constructor says it of each of its parts, and a tuple holds values. |
| `part kinds` | 195 | — |
| `loop wants` | 200 | A loop reads the numbers of its steps and its outputs at the kind of each; its sizes, tensors and places are none. |
| `step wants` | 203 | — |
| `loop kind` | 210 | How a loop holds the value it gives at place k; one it does not give is refused by the verifier of M. |
| `out wants` | 215 | — |
| `rhs gives` | 221 | How a right side gives its value, when it can be a real: what is read at a place of a list, a tuple or a part of a variable's type is a value; a number made of all the elements of a tensor is a real when they are. |
| `atom crossed` | 240 | An atom held one way given where the other is asked: a real of the source as its bits or its block, a place as the place it is crossed to. Two ways neither of which is a value have no crossing: the types of the two sides do not agree, and the verifier says it. |
| `crossing place` | 250 | The place that holds q as `want` says: the one seen from here, or the one it is bound at here. |
| `crossing made` | 256 | The statement that crosses q: held in a block, or read out of one. |
| `place way` | 261 | — |
| `crossed place` | 266 | — |
| `with crossings` | 272 | The body `after` with each place its atoms cross to bound before it, unless it is seen from here. |
| `new crossing` | 278 | Whether a value of another way of holding is not made yet from here |
| `atoms crossed` | 283 | — |
| `crossed body` | 286 | — |
| `differs` | 308 | — |
| `bound here` | 311 | — |
| `join types` | 314 | — |
| `given crossed` | 321 | The value of a right side at place q of type t: what is given the other way is bound first at a place of its own, and crossed. |
| `tail crossed` | 330 | A call in the last place gives what its caller gives. The runtime gives a value: where the caller gives a real, the real is read after the call, which calls nothing of the program again. |
| `given last` | 336 | — |
| `rhs given` | 344 | The right side with the atoms given for its own, in the order of `rhs atoms`. The atoms of a form that takes each at one kind only are put by what they were. |
| `put beside` | 364 | The table with an atom given in the place of another. An atom read n times is one row, not n: the row of a key is as long as the atoms that share the key. |
| `real faults` | 372 | What a function holds one way and gives the other: an atom, the value of a statement, the arguments of a jump, the value given back. |
| `body ways` | 375 | — |
| `places unpacked` | 389 | The places an `Unpack` binds: each part as its constructor holds it. |
| `atoms told` | 395 | — |
| `atom told` | 398 | — |
| `value told` | 404 | — |

## `lib/middle/lower/mprogram.ridgun` (91 lines)

A program of M (06, 13 §4): its functions by number and the number of each name. The names are looked up by a key each gives, so a look costs the log of the size of the program. Stage 7 makes it, and each pass of stage 8 reads one and gives one. The functions in their order, by number; the numbers of each key of a name (`mname key`); the names a run starts from: `main` for a program, the exports for a library; and, for each constructor with a part whose type is written `Real`, by its symbol, whether each of its parts is one (03 §7). The program p with the functions given for its own: its roots and its constructors stay. How part k of a constructor holds a real: in its 64 bits where its type is written `Real`.

| Function or type | Line | What it does |
|---|---|---|
| `MProgram` | 22 | The functions in their order, by number; the numbers of each key of a name (`mname key`); the names a run starts from: `main` for a program, the exports for a library; and, for each constructor with a part whose type is written `Real`, by its symbol, whether each of its parts is one (03 §7). And how each function takes what it is given, by its number (`mp_modes`). `own` decides it and writes the holders by it (middle/opt/counts, `modes of`); before that it is empty. |
| `GivenFns` | 28 | The function values the copies of 16 R7 are made for (`mp_given`). Each has a number, and the name of a copy holds that number: so a name is as long as the parameters given a value, however deep the values lie one in another, and two names are compared at the cost of that. The functions that lie above a parameter of a copy (`HeldIn`) have their number too. |
| `GivenFn` | 32 | A function value given, and the functions of its tree: itself as it was written, and those of each value it was given in its turn. |
| `WrittenFns` | 35 | Some functions as they were written, by the key of their names, with how many they are. |
| `WalkRefuses` | 39 | What the walk of the ranges of a function refuses, by what the rule is about (`range faults`, 16 R15 and R21): the items of a list, ways that meet and do not hold the same, a part of a range given on, a function made to go over items, a range on offer, and where the handle of one goes. |
| `CopiesMade` | 51 | How many copies each rule made: for a function value given (16 R7), for the form of a region (R16), for the kinds a call fixes (R17), for a call that keeps what it gives (R20); and the rounds `open all` took the functions it walked and those it asked the graph for in them, one as many times as it was, and the most found on one cycle. Of the first two, those made of a body whose rows had been read as groups (`groups read`): a round of such a body is no loop, so each may be a loop lost. How many questions whether a function may wait had yes for an answer because the function was not known (`waits answered`): a range of such a function has parts of one place, as a value held in a record or a list asks. For each copy that would have taken the items of a list and that the walk of ranges refused, what it was refused for: the function reads its items as before, which is right, so this alone says it. And the lists the modes give a function to own because it goes over them (R21), each by the name of the function and the number of its parameter; those whose items are taken are said by the names of the copies. |
| `names together` | 54 | A set of names, by their keys: whether a name is in it is one search, however many it holds. |
| `name put among` | 58 | The set with one name more. |
| `name among` | 62 | Whether a set holds a name. |
| `FnModes` | 67 | How a function takes its parameters: whether each of its own is owned, by position, as a call gives them; and whether each of those of its joins is, by its place, which it keeps whatever parameters a later step gives a join. |
| `program of` | 69 | — |
| `program again` | 75 | The program p with the functions given for its own: its roots and its constructors stay, the numbers of the function values given, and how many copies were made. How they take their parameters is not known: they are other functions. |
| `each fn` | 80 | The program with each function as `f` leaves it, under the name it has: for a pass that reads one function at a time and nothing of the others. Each is given up as the new one takes its place. |
| `part kind` | 84 | How part k of a constructor holds a real: in its 64 bits where its type is written `Real`. |
| `real marks` | 90 | Whether each part of a constructor is a real; a constructor `mp_parts` does not hold has none. |
| `with fn` | 95 | — |
| `mname key` | 100 | — |
| `fns of` | 126 | The functions in their order. |
| `fn at` | 129 | — |
| `number of` | 133 | The number of the function of a name, if the program has it. |
| `number under` | 137 | The number a table by names holds under one of them. |
| `fn named` | 143 | The function of a name, if the program has it. |
| `named as` | 148 | — |
| `variant key` | 153 | The key of the name of every variant of the function of symbol s, whatever its place, processor and width: one lookup finds them all, whichever the target left out (`variants run`, 16 R18). |

**Why a place made from another place is one form** (`MadeOf`, `MadeAt`; design 03 section 7, FINDINGS E816). A pass that makes a value from the value at p needs a place nobody else has. It is p and the reason. What a pass does with such a place is the same for every reason: its key and its text are made of the reason and of p, in a copy of its function it is under the site of the copy, and it is no parameter. So the reason is a name with no arguments, and those functions have a clause for the form. A new reason is a name, with its number and its word. Two forms and not one: where a reason makes several values from p, each has a number, and a number 0 for the others would be a value that says nothing. Not chosen: a fresh number for each value made. It needs a counter through every pass, and the dump would not say where a value comes from.

**Why M says whether a read by index is of a list or of a tensor** (`AxesOf`, `AxisAsked`; FINDINGS E821). The two are read by one form, at a place on each axis, and most passes treat them alike. But the size of an axis is not in the same place of memory, nor is the first element. While M gave only a number of axes, whoever needed one of the two had to find out what the value was, and the pass that asks the size before a round did not. Now the read carries it, from the one place that knows the type (`form of axes`), and an axis is named by itself: the items of a list, or axis k of a tensor. A fact of a round, the question of a size and the address of an element take that name. Not chosen: a list as a tensor of one axis with the same header. A list starts anywhere in its block and shares it with others, and a tensor does neither. Not chosen: a form of read of its own for lists. Every pass that knows places inside axes would have it twice.

## `lib/middle/lower/holding.ridgun` (121 lines)

How M holds the values of each type of a program (07, `repr`; 03 §7): as a word, a real, a tensor of elements of a kind, a region, a value counted; the element a tensor of a type has; which parts of a constructor are reals. Read once from the rows and the signatures, and asked by every unit lowered. How the values of each type are held (07, `repr`): the types whose values are words, with how; the types an element of a tensor may have, with how the element is held; the type of the regions of tensors, whose values carry the kind of their elements (`RegionOf`, 16 R16). Any other value is counted. The constructors of `Bool` are the truth values of M (`Truth`), made and tested as such. How M holds the values of each type (07, `repr`): the types whose values are one word; the numeric types, the elements of a tensor of numbers, each with its width and sign (a tensor of any other element holds counted values, docs/lang/spec.md "Tensors"); the default value of an element of a tensor made with none given ("Initial values"); the declared types that are mutable, and that hold what a value that crosses does not share (the copies of ADR-0041 and FR-COMP-037); the type of the regions of tensors.

| Function or type | Line | What it does |
|---|---|---|
| `WordsHeld` | 24 | How the values of each type are held (07, `repr`): the types whose values are words, with how; the types an element of a tensor may have, with how the element is held; the type of the regions of tensors, whose values carry the kind of their elements (`RegionOf`, 16 R16). Any other value is counted. The constructors of `Bool` are the truth values of M (`Truth`), made and tested as such. |
| `words of` | 32 | How M holds the values of each type (07, `repr`): the types whose values are one word; the numeric types, the elements of a tensor of numbers, each with its width and sign (a tensor of any other element holds counted values, docs/lang/spec.md "Tensors"); the default value of an element of a tensor made with none given ("Initial values"); the declared types that are mutable, and that hold what a value that crosses does not share (the copies of ADR-0041 and FR-COMP-037); the type of the regions of tensors. Every other value is counted. |
| `ctor belongs` | 45 | Whether a constructor is one of the type given. |
| `word row` | 50 | — |
| `crossing part` | 57 | A part that a value that crosses does not share: a tensor; and one whose type does not say what it holds, a parameter or a function (what it captured). |
| `real leaf` | 69 | What of a type may be a real, its variables apart (`variables held`): an element of a tensor, and a type the source left out. |
| `held as` | 83 | How a value of type t is held: a word or a real, as the registry says; a tensor, with the kind of its elements (03 §7, 16 R17); a value of variable k of the signature, a real or a counted value as the call says (`Standing k`); a union with a member held as a word, a word or a block (`AnyValue`); else a counted value. |
| `word type` | 92 | — |
| `element held` | 97 | How an element of type t is held: its kind, when it is one of the registry; a counted value, which keeps variable k when t is variable k of the signature (16 R17). |
| `element key` | 103 | — |
| `real parts` | 108 | For each constructor with a part whose type is written `Real`, by its number, whether each of its parts is one (03 §7): a part of a variable's type is a value. |
| `parts real` | 112 | Whether each part of constructor k is written `Real`. |
| `parts noted` | 117 | — |
