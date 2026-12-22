# middle/lower: function reference

Stage 7 (design 06, 13): T to M. Every expression to atoms and `Let`s, every choice to a decision tree (Maranget 2008) over the parts of its values, every value with its holder kind (`MType`), the verifier of M and its printer. `compose` is the wiring.

## `lib/middle/lower/compose.ridgun` (86 lines)

| Function or type | Line | What it does |
|---|---|---|
| `lower program` | 27 | — |
| `lowered fn` | 38 | Every function of M one function of T gives: its units, the wrapper of an `idem` function, and the function values its nodes make. `waits`: for each node that makes an agent, whether its step may wait (stage 6). |
| `idem wrappers` | 42 | An `idem` function has its wrapper beside its code (FR-COMP-035). |
| `variant places` | 49 | The variants of an `arch` function, in the order written: the place of its clauses, its processor and the number of groups it takes at once, which the name of its function carries (`VariantOf s k c n`) to the back end. A variant whose word names no processor is refused by the check, and no program the check refuses is lowered. |
| `variant placed` | 54 | One variant with its processor, or none when its word names no processor (refused by the check). |
| `is idem` | 59 | Whether the declaration of a function carries the idem attribute. |
| `words of` | 71 | How M holds the values of each type (07, `repr`): the types whose values are one word; the numeric types, the elements of a tensor of numbers, each with its width and sign (a tensor of any other element holds counted values, docs/lang/spec.md "Tensors"); the kinds that tell a member of a union; the default value of an element of a tensor made with none given ("Initial values"); the declared types that are mutable, that hold numeric tensors, and that hold what the runtime cannot tell from a list (the copies of ADR-0041 and FR-COMP-037). Every other value is counted. |
| `word row` | 83 | Adds to a table the type a primitive name stands for, paired with how it is held, when the program declares that primitive. |

## `lib/middle/lower/lowering.ridgun` (3157 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `WordsHeld` | 41 | How the values of each type are held (07, `repr`): the types whose values are words, with how; the types an element of a tensor may have, with how the element is held. Any other value is counted. |
| type `LEnv` | 47 | What the lowering of a function reads: the rows, the signatures, the constructors of each type (the catalog cover reads), the constructor and the fields in order of each record type, how values are held, the function, the name of the unit being lowered, and the atom that holds each local where the code stands. |
| type `Goes` | 51 | Where the value of a node goes: returned, given to a join with the `mut` locals it carries, or handed to the code that follows, with the locals as they stand there. |
| type `NodeForm` | 54 | What a node is, for its lowering (13 §2). |
| type `CodeUnit` | 58 | A function, a lambda or a `//` line to lower: its name, its node, its parameters, the patterns its parameters are taken apart by (a lambda's), its code and the type of its result. |
| `units of` | 64 | A function, each variant of it for a processor, each lambda inside it, and each `//` line that runs with others. The clauses of a variant are those written inside its clause's place; the portable function is the clauses inside none (FR-COMP-034). |
| `variant span` | 73 | — |
| `variant unit` | 76 | The unit of one variant of a function, made of the clauses written inside the place of that variant. |
| `clauses kept` | 80 | The body of a function with only the clauses kept; a body that is no choice of clauses is itself. |
| `as lambda` | 115 | The units a node makes when it is a lambda or a parallel group: the lambda itself, or each line of every layer that has more than one line. |
| `function name` | 152 | The code of a function is under its own name, or under the name of its code when it is `idem` and its wrapper takes the name. |
| `idem wrapper` | 159 | The wrapper of an `idem` function (FR-COMP-035): the result these arguments had, or the code run and its result kept. The runtime keeps the results of a function under its code, which the function value given last names: two copies of one function for two kinds of elements keep theirs apart (16 R17). |
| `local held` | 170 | How a place of a function is held: a local by its type, a place of the unit itself as unit or block word, any other place as counted. |
| `line unit` | 200 | The unit of one line of a parallel group, a lambda with no parameters that takes the locals it reads from around. |
| `par layers` | 210 | The `//` lines in groups, by their data and not by the order written: a line is in the group after the deepest line whose locals it reads, so the lines of one group read nothing another of them binds (FR-COMP-001, FR-COMP-003). One pass finds the line that binds each local, one the lines each line reads, one the depth of each (each line once, by a table), one puts each line in the group of its depth: the work is the lines and what they read (FR-COMP-047 p11). Every depth from 0 to the deepest has a line, since a line at depth d reads one at d - 1. A line that reads itself through others (a cycle) counts the line it meets again as no deeper. |
| `line owns` | 220 | The line that binds each local. |
| `line needs` | 224 | The lines each line reads a local of. |
| `owned line` | 227 | Adds to the lines read so far the line that binds a local, when another line than the reader binds it. |
| `depth of` | 235 | The depth of line j, and of every line it reads, put in the table once each; `path` holds the lines whose depth is being found. |
| `depth under` | 245 | One more than the depth of line i; a line still on the path, whose depth is being found, adds nothing. |
| `deeper of` | 250 | The depths table with the depth of a line found, unless that line is being found already, which is a cycle and counts as no deeper. |
| `higher` | 255 | The greater of two integers. |
| `local as place` | 260 | The place of a local, the one named by its number. |
| `params of lambda` | 264 | The parameter j of a lambda: the local its pattern names, or a place of its own taken apart. |
| `param place` | 267 | The place of a parameter of a lambda: the local its pattern names, or a step of the node when the pattern takes the value apart. |
| `taken from around` | 282 | The locals a lambda reads that it does not bind: read in its body, bound outside it, in the order of their numbers. |
| `pair key` | 288 | The key of a pair of key and flag. |
| `read local` | 291 | The local a node reads or sets, as a list of zero or one number. |
| `bound inside` | 326 | The locals a node binds: those of its patterns and the one of a mutable let. |
| `mut bound` | 329 | The local a mutable let binds, as a list of zero or one number. |
| `lower unit` | 365 | Lowers one unit to a function of M: its parameters with how they are held, its result and its code with the tails written. |
| `unit operation` | 380 | Whether a unit is an operation: the portable definition or a variant of an `arch` function (FR-COMP-034 point 11). A lambda, a step or a copy made of one is not. |
| `is arch` | 398 | — |
| type `Crossing` | 408 | How a value crosses a call of an operation (the portable definition and every variant of an `arch` function, one calling rule for one symbol): a group as its lanes; the groups an operation gives back, two or more of one kind of lane, as one group of their lanes joined in order; any other value as it is held (a tensor that is no group, a tuple, a record: a block). Read from the signature of the function, so its operations and every call of it read one fact. |
| `taken as` | 412 | How a parameter of type t crosses: a group as its lanes, any other as it is held. |
| `given as` | 418 | How a result of type t crosses: a group as its lanes, a tuple of groups of one kind joined. |
| `parts crossing` | 424 | — |
| `lanes of kind` | 429 | — |
| `lanes counted` | 435 | — |
| `lanes sum` | 441 | — |
| `operation sig` | 446 | The signature of an `arch` function written in the source, which its operations and the calls of it cross by. |
| `unit back` | 452 | What a unit gives back: an operation by the result of its signature, any other as it is held. |
| `back held` | 457 | The type of what a unit gives back: lanes, joined lanes, or the value as it is held. |
| `param taken` | 464 | How parameter j of a unit crosses: of an operation by its signature, of any other as it is held. |
| `unit param` | 471 | Parameter j of a unit: a group an operation takes is given as its lanes (`LanesIn`). |
| `lanes taken` | 480 | The body of an operation with each group it is given made a tensor of its lanes first, at the place the body reads; the optimiser reads the lanes in place of the tensor read back as lanes and drops a tensor nothing reads, so a group stays a tensor only where it is stored, written or handed to a function that is no operation. |
| `param tensor` | 483 | — |
| `returns as lanes` | 491 | The returns of a unit that gives back groups: what it returns read as lanes, the parts of a tuple joined; a call in the last place stays one when its callee gives back the same, else its value is returned so. |
| `callee back` | 500 | What a callee gives back: an operation by the result of its signature, any other as it is held. |
| `sym back` | 506 | — |  |
| `returned lanes` | 511 | — |
| `tuple lanes read` | 518 | Part j and those after it of the tuple a of k parts, each read as its lanes. |
| `lanes joined` | 523 | The lanes of the parts at place q joined into one group, those of each part after those before. |
| `joins of` | 528 | — |
| `all parts place` | 533 | The place of the lanes of all the parts joined. |
| `operation of` | 537 | The signature of the operation s called with every parameter it takes. |
| `operation delivered` | 545 | A call of an operation: in the last place, one that gives back as its caller does is a tail call with its groups handed as lanes; any other is called so and what it gives back is the value of the node. |
| `fitted call` | 557 | A call of an operation of signature g whose value is at place q: each group it takes handed as its lanes; `rest` given the right side of the value: what the call gives back, its groups each made a tensor of its lanes, those of several picked from the lanes joined. |
| `back made` | 560 | — |
| `handed before` | 568 | The groups a call of signature g takes, each read as its lanes at place `Handed q j` before the call; `call` is given the atoms the call hands. |
| `handed let` | 574 | — |
| `handed atom` | 579 | — |
| `parts picked` | 586 | Part j and those after it of the lanes joined at w, from lane `off`: its lanes picked, then the tensor made of them. |
| `name for types` | 594 | The name of function m of the source where the types `is` stand for the variables of its signature (05, the instance of a call): for each whose values a tensor holds as numbers, that kind; for a variable of the function that calls it, that variable (16 R17). A type whose values are counted says nothing: a tensor of them holds them as the code for every type does. |  |
| `kind for type` | 599 | — |  |
| `valued name` | 607 | The name a function value of s calls: of an operation that crosses a call as lanes, its code for a function value (`ValueOf`, 16 R8), which takes and gives blocks; else the function. |
| `crosses lanes` | 612 | — |
| `value units` | 618 | The code of an operation reached as a function value (16 R8): its parameters and its result held as a function value holds them, blocks, and the call of the operation with their lanes, whose value it gives back. |
| `value param` | 627 | — |
| `taken type` | 632 | The type of the value at a place a unit takes: of a local its type; of a local stage 5 gave no type, and of any other place, none known. |
| `held params` | 639 | The table that gives each local parameter its own place as the atom that holds it. |
| `held param` | 642 | Adds a parameter to the table of held atoms; only a parameter that is a local has an atom of its own. |
| `binds no code` | 673 | A pattern that is a name, or takes anything: the parameter of a lambda it stands for is the local it names already, so nothing is taken apart. |
| `lambda parts` | 687 | The parameters of a lambda written as patterns, taken apart before its body. |
| `lower node` | 694 | A node of T lowered by its form, its value given on as `k` says; a node stage 5 could not type is the internal error of the lowering (`Unlowered`). An internal fault of the lowering is an `Unlowered` value, which the verifier of M says at the build as an internal error of stage `mir` at the place of the function (law 5); `Stop` is only the program's own stop when no clause matches. Why not `Stop` with a text: the program would build and stop when it runs, a target that builds and may run wrong. |
| `parts in order` | 708 | The parts in the order they run, each handed the rest; then the rest of all. |
| `set held` | 712 | The environment with a local held by the atom of its new value. |
| `opened` | 717 | A tuple opened into arguments (`Spread`) gives its parts in its place. `acc` holds the atoms the last first. |
| `packed` | 727 | The operands a call gives the last parameter of a function of the source that takes any number of them (`Int...`) are one list, made before the call; a row of the registry takes them each. |
| `defaulted` | 739 | A tensor of counted elements made with no value given: its elements start with the default value of their type (docs/lang/spec.md "Initial values"), made first and given as the value of a tensor filled; a type with no default value is the internal error of the lowering at that step. |
| `waits given` | 749 | An agent made: one more operand, last, says whether its step may wait (stage 6, `step waits`), which decides whether the step may run on the thread that sends to it. |
| `waits word` | 754 | — |
| `library chosen` | 761 | The call of the library that fits a call of a row: as many operands as it takes (more with `lc_rest`), a first operand of its kind. One fits, or none and the row's entry carries the call. |
| `library fits` | 766 | Whether a library call fits a call of a row of these operand types. |
| `first fits` | 769 | Whether the first operand is of the kind the library call asks. |
| `operand fits` | 774 | Whether a type is of a kind of first operand: any, the named type of the library, a function. |
| `named type` | 779 | Whether a type is the type of the prelude of the given name. |
| `fun type` | 789 | Whether a type is a function type. |
| `library rhs` | 800 | The call of the function of the prelude the library call names. |
| `library made` | 806 | The one way the lowering reads the function of the prelude a library call names: what `made` makes of it, or, when the prelude has none, the internal error of the lowering that names the function and its operands, its text made from the `LibraryCall` itself. Why one function: the name of a library function was written again in the text of each place that read it (law 3). |
| `unlowered at` | 814 | An internal error of the lowering at a node, its node in the text, then the rest as it is; the verifier of M says it at the build. It binds `Unread`, a place no statement reads. Why not a step of the node: `-1` was a sentinel in a field (01 §9), and the statement binds nothing that could be read. |
| `library fn` | 819 | A function of the prelude by the words of its name. |
| `library tupled` | 826 | A call of a row the library carries with `lc_rest`: the operands from the last its function takes on are one value, the tuple of several (the one operand stays as it is). |
| `row of call` | 839 | The registry row a symbol is the body of, if any. |
| `crossed` | 853 | The operands a row sends to another agent by value are copied before the call of the program, in their mutable parts as their type says (`crossing way`), by one call of the runtime (`value_copied`); none in the runtime library (`lowers library`). |
| `copied in` | 863 | Each operand that crosses, copied by its type before the call; the others as they are. |
| `crossing way` | 872 | What the copy of a value that crosses copies, by its type (ADR-0041 point 3): its tensors and every list when it holds a tensor of other elements, a parameter or a function; its numeric tensors when it holds those only; else nothing. |
| `lowers library` | 886 | Whether the function lowered is of the runtime library (its module is the prelude). The protocol of agents moves the state, the mail and the reply through its own channels (06, Agents): those are moves, not crossings. What enters an agent is copied at the call of the program, by its type there (ADR-0041 decision 1; option 2 refuses a copy of the state at every step); what leaves one is copied where the library says, `pra crossed` (`copied rhs`, ADR-0041 decision 5). Why by the module of the caller and not by a fact of the channel rows: the program's `send … through` crosses and must copy (FR-COMP-020 point 7), the protocol's does not, and both are one row. Why not a second row of the channel for the library: two rows of one entry that differ in a copy, which a program could call to share a tensor between agents. With the copies in the library, by a type parameter, every list of a state was copied at every message, a square in the number of messages (FINDINGS E481). |
| `numbers tensor` | 892 | A tensor of numbers: its elements lie as words of the machine. |
| `wide part` | 904 | A part the runtime cannot tell from a list, or whose type does not say what it holds: a tensor of other elements, a parameter, a function (what it captured). |
| `row does` | 915 | What a call of a row does; a call of a function of the program is no row. |
| `fills copies` | 924 | A tensor whose elements are each a copy of one value: filled with a value of a mutable type (FR-COMP-037, "A tensor filled from a mutable value"). |
| `zeros held` | 967 | — |
| `default of` | 1004 | The default value of a type: of its row, or an empty list. |
| `default type` | 1017 | — |
| `kept read` | 1021 | A record made again with some fields given reads the parts it keeps first. |
| `kept part` | 1029 | Part j of the record kept, read before it is made again, into a place of the update at node n. |
| `given field` | 1032 | Whether a field is one of the fields given in a record update. |
| `field type` | 1036 | The type a field holds, as its signature says. |
| `pattern bound` | 1043 | A pattern that binds a name gives the name the atom; any other takes the value apart, and the code after it is the join `BindOf` the node of the value. |
| `taken apart` | 1058 | Values taken apart by one pattern each: one arm, so the code after it is written once, in the join the tree jumps to with the locals the patterns bind. |
| `par groups` | 1071 | The groups in order: a group of one line is that line; the lines of a larger group are lambdas given to one call of the runtime, whose tuple of results their patterns take. |
| `line result` | 1078 | Line q of a group run together: the part q of the tuple of the results. |
| `run together` | 1084 | Lowers a group of parallel lines: each line is made a closure, and the closures go to `group given`. |
| `group given` | 1088 | The three steps of group i (16 R15): the list of its closures, the call of `prp lines` of the runtime library on it (`library rhs`: the internal error of the build when the library has none; the lines are the pieces of a range of their number), and the tuple of their results (`list_parts`), whose parts are bound to the patterns of the lines. |
| `lines bound` | 1097 | Binds the pattern of each line of a group to its part of the result, in order, then goes on with the rest. |
| `quota code` | 1103 | A quota: entered with its setting, its body bound, left with the setting and the body's value; the call that leaves gives the quota's value (06, `Scope`); a type of the quota's value with no constructors of the names its kind gives is the internal error of the lowering. |
| `quota left` | 1111 | The value of a quota left: the value of its body; for a kind whose value is made of two constructors (`scope wraps`), the first around the value of the body when the runtime finds the quota kept, else the second. The runtime says whether it was kept, and the program makes the value, of its own type. |
| `quota choice` | 1121 | — |
| `goes with` | 1125 | An atom given where a node goes that is no code to make once: back, or to a join. |
| `ctor named` | 1132 | The constructor of a type of that name. |
| `decl named` | 1144 | — |
| `deliver` | 1151 | The node's value made by its right-hand side, then given where it goes. In the last position a call is a tail call. |
| `delivered` | 1166 | A node's value from its atoms. A function value is given as many arguments as its type has parameters, so its code takes them all (07, layout): fewer make the function value of the node (`partial unit`), which takes the function and what was given and applies them with the rest; more apply the function to as many as its type takes, then its result to the rest. A type with no parameter is applied to the one value of unit: it is given none. |
| type `NodeMade` | 1158 | What a node makes: what is asked of the shapes of its tensors before it, each a place, its type and its right side (the sizes of a loop the build does not know, and the checks of tensors whose sizes it does not know), then its own right side. |
| `bare` | 1180 | — |
| `made delivered` | 1183 | — |
| `asked before` | 1186 | — |
| `lanes delivered` | 1193 | A row on lanes (ASSUMPTIONS A186): each group it takes read as its lanes at a step of the node, the row one operation on them, and the value of the node the tensor made of the lanes it gives; the optimiser reads the lanes in place of a tensor read back as lanes, and drops a tensor that nothing reads. |
| `group read` | 1204 | Group j read as its lanes, at step j + 1 of node n: row 0 of a tensor of one row. |
| `lanes read at` | 1210 | Whether operand j of the m a row on lanes takes is a group: each of a pick but its list of positions, the one of a conversion, none of a group written with its numbers, those an instruction reads as groups (the others are its immediates). |
| `lane atoms` | 1219 | The atoms operand j gives the operation: a group its lanes; an immediate itself; the numbers of a group written with its numbers, each cut to the kind of its lanes (FR-COMP-034 point 12); the list of a pick none, its positions are in the operation. |
| `lanes op of` | 1229 | The operation of a row on lanes; a pick holds the positions its last operand writes. |
| `literal numbers` | 1239 | The numbers a list written in the source holds (stage 5 refused any other list where these are read: the positions of a pick, the numbers of a group). |
| `int literal` | 1244 | — |
| `word cut` | 1250 | A number cut to the width of a kind of whole number (FR-COMP-034 point 12). |
| `group lanes` | 1259 | The lanes a group of type t is held as: as many as its elements, of the kind of its elements (stage 5 refused a group whose size the build does not know; the verifier of M says one met here). |
| `group held` | 1264 | The lanes a group is held as, a tensor of one axis of 1 to `group most` whole numbers (FR-COMP-034 point 10); any other type, a value on the heap. |
| `row read` | 1275 | A row of a table read as a group (the row of a table as a place, A186): of a table of two axes whose rows are as many elements as the group the read gives, read at one index and kept along the other, that row is read as lanes, checked below the count of rows (written by its type, else read once), and the value of the node is the tensor made of them. |
| `group row write` | 1284 | A row of a table written with a group, the mirror of `row read`: of a table of two axes whose rows are as many elements as the group, written at one index and kept along the other, the lanes of the group are stored as that row, checked below the count of rows (written by its type, else read once). |
| `table row stored` | 1289 | — |
| `one index then kept` | 1296 | — |
| `table row read` | 1302 | — |
| `count asked` | 1311 | The count of the elements of tensor x of type t, for the loop at place q that goes over them: the product of its sizes when its type writes them all, else read once before the loop. |
| `written sizes` | 1317 | The sizes a tensor type writes, when it writes them all. |
| `dim written` | 1322 | — |
| `row on lanes` | 1327 | The row of the registry a call names and what it is on lanes, when it is carried so. |
| `applied in parts` | 1334 | Delivers an application: all arguments at once when they match the parameters, a closure of the function and its arguments when fewer, else the call with as many as the type takes and its result applied to the rest. |
| `fun parts` | 1342 | The parameters and the result of a function type; any other type has none. |
| `partial unit` | 1355 | The function value a node that gives a function fewer arguments than its type has makes: its parameters are the function, the arguments given and the ones it waits for, at the steps of the node; it applies the function to all of them. |
| `pack unit` | 1402 | The function value a step of several parameters makes where one message is given (`TEPack`): it takes the step, its first parameters as they are and the message, opens the message into the rest and calls the step on all of them (FR-COMP-009 point 1). |
| `message opened` | 1445 | The operands of the step: its first `lead` parameters, then the message, opened into the rest of the parameters when they are more than one. |
| `step called` | 1455 | The step called on its operands: its result given, or given twice in a pair. |
| `reference unit` | 1465 | The function value of a name that is no function of the source, at the node that names it or gives it fewer operands than it takes (a function of the source is its own function value). |
| `named unit` | 1507 | The function value of a name at node e, given first the values of the types `given`: it takes those and the parameters of the type of the node, and calls the name on all of them as a call of it would (`call rhs`), so a field reads its part, a constructor makes its value, a row runs. |
| `given types` | 1518 | The types of the operands of a call, a tuple opened into operands giving those of its parts. |
| `operand types` | 1521 | — |
| `step param` | 1529 | Parameter j of the function value of node n, at its step after the function. |
| `last chunk` | 1534 | The types of the arguments of the last part of an application that gives fewer than its type has, the types of those it waits for, and its result; none when no part gives fewer. |
| `node place` | 1543 | The place of a node's value: its own, or, for a conversion, its level among the conversions written around the node it converts, which carry that node's number. |
| `conversion depth` | 1548 | How many conversions (inject, spread, drop) are written around a node. |
| `held atom` | 1583 | The atom that holds a local where the code stands, the local's own place when none is recorded. |
| `node class` | 1587 | What a node is for its lowering: an atom, a value made of parts, a sequence, a bind, an assignment, a choice, a parallel group, a scope or unread. |
| `call class` | 1626 | A call of an operation on two truths whose left operand may decide it alone (`left decides`) evaluates its right operand only when the left does not; any other call is the value of its parts. |
| `axes parts` | 1634 | The values an axis of a tensor read or written is written with: its index, or its range. |
| `axis parts` | 1637 | The values one axis of a tensor access is written with: its index, or the start and end of its range, none for a kept axis without range. |
| `then class` | 1644 | A `mut` local set and then the rest: the rest reads the local's new atom. |
| `literal atom` | 1679 | The atom of a literal. |
| `rhs of` | 1686 | — |
| type `LoopForm` | 1744 | What a node of the body of an element-wise expression is: a read at letters (each axis at a letter, at a letter over a range, or at an index the same at every element), a read at the place a value gives, a row of the table of scalar operations, a width, a write at letters or at a place, or a leaf, one value for all the elements. |
| type `ReadAxis` | 1749 | How a read at letters takes an axis of its tensor: at a letter, the whole of its index of the space; at a letter over a range, a part of it from the first place of the range; at an index, the same at every element. The ends of a range and an index are leaves, one value for every element. |
| type `ReadAt` | 1753 | An axis of a read once its leaves are atoms: at a letter, at a letter from place b to place c, or at index b. |
| `loop form` | 1775 | — |
| `loop leaves` | 1816 | The nodes lowered before the loop, in the order it takes their atoms. |
| `read axes` | 1822 | The axes of a read at letters: some axis at a letter, each at a letter, a letter over a range, or an index that is a leaf, written alone or with its letter (`k=e`); and, when one is not at a single letter, as many as the type of the tensor writes axes (the place is then on each, 06 loops). Else none, and the read is no read at letters. |
| `axis read` | 1831 | — |
| `letter read` | 1841 | — |
| `leaf form` | 1847 | — |
| `single letter` | 1852 | — |
| `lettered axis` | 1857 | — |
| `rank written` | 1864 | The number of axes a type of a tensor writes, when it writes them. |
| `leaf in loop` | 1870 | The leaf a node of a loop is itself: the tensor read or written, or the node. |
| `parts in loop` | 1881 | The nodes of a loop under a node: the index of a gather, the operands of an operation, what a width cuts, the places and the value of a write. |
| `read leaves` | 1891 | The ends of a range of a read and its index, lowered before the loop. |
| `call parts` | 1898 | The operands of a call: a fold that is a loop takes the leaves of its body, or its tensor. |
| `loop fold` | 1906 | A call of a fold of the registry on an element-wise expression, or on a whole tensor of numbers. |
| `loops over` | 1912 | — |
| `raw element` | 1918 | Whether an element is a number the loop reads as it lies: a word of its width, or a Real. |
| type `LoopMade` | 1907 | The steps of a loop made so far, in order, the atoms of the leaves not yet taken, each tensor read or written at letters with its letters and its type, what went wrong, the place of the loop and the counts of the tensors read or written at a place a value gives that are read before the loop. |
| `loop started` | 1929 | — |
| `bound asked` | 1935 | The count of the elements of tensor x of type t, which bounds a place a value of the next step of the loop gives (or of its write, after the last step): read before the loop when the type does not write it. |
| `each loop` | 1940 | An element-wise expression: a write, or a new tensor of its elements. |
| `made loop` | 1949 | — |
| `write loop` | 1954 | A write at the letters of the space (point 16) or at the place a value gives (point 14). |
| `fold loop` | 1967 | A fold: of the body of an element-wise expression, or of every element of a tensor. Its number is an Int at 64 bits, or a Real (point 11). |
| `accumulated` | 1975 | — |
| `loop closed` | 1990 | The loop at place q, once its steps are read: over its letters, in the order written until stage 8 orders them. The size of a letter is the count of a range it is read over (the end less the start, made before the loop), else the one a type of a tensor read at it writes (stage 5 found every one written there the same), else that of the first tensor read at it, read once before the loop. A letter read over two ranges that are not the same atoms is refused: their counts would have to be compared, which no check of a shape says. A tensor read or written at letters whose type does not write each of its sizes is checked before the loop to have the sizes of the space, once; a read with a range or an index has each range and index checked inside its axis, and each axis at a single letter checked to be of the size of the letter. |
| `letter sized` | 2006 | The size of letter l, at place a of the letters: the count of a range it is read over, a number a type writes, or the size of the axis of the first tensor read at it, read before the loop into the place of the loop's axis a. |
| `ranges of` | 2014 | The ranges letter l is read over, each once. |
| `range read` | 2017 | — |
| `range at` | 2020 | — |
| `range kept` | 2025 | — |
| `letter unread` | 2031 | A letter no tensor is read at has no size. |
| `letter axis` | 2036 | The axis of a read at letter l plainly, the whole of its index. |
| `written at` | 2043 | The size a read's type writes at letter l. |
| `first at` | 2052 | The first tensor read at letter l plainly, with the axis it is read at there. |
| `axis size asked` | 2060 | What is asked for the size of an axis of a tensor: the count of its rows for the first axis when its type writes every other (FR-COMP-034 point 13), else the axis where it lies. |  |
| `reads once` | 2066 | Each tensor read at its letters once. |
| `read kept` | 2069 | — |
| `read same` | 2074 | — |
| `letters alone` | 2078 | The letters of a read each of whose axes is at a single letter. |
| `alone kept` | 2081 | — |
| `read checked` | 2092 | The checks of read j of r, at place n + j of the loop's asks, and n + j + r (1 + k) for axis k. A read at letters alone: none when its type writes as many axes as its letters and each axis holds by the build (its type writes the number of its letter in the space, or the space took the size of its letter from this axis of this tensor); else the tensor has as many axes as its letters, each of the size of its letter in the space. A read with a range or an index, whose type writes its axes: each axis at a single letter that does not hold by the build of the size of its letter, each range of the size of its letter from its start inside its axis, each index inside its axis. |
| `axis checked` | 2099 | — |
| `axis given` | 2110 | Axis k of tensor a, read at letter r: its type writes the number the space has there, or the space took that size from this axis. |
| `loop made` | 2118 | The value a node of a body gives at each element: a step, or the atom of a leaf. |
| `read made` | 2128 | — |
| `axis taken` | 2134 | An axis of a read with the atoms of its leaves, which are one value for every element. |
| `read place` | 2148 | The place of a read on one axis: the whole of the index of its letter, a part of it from the start of its range, or its index (06, loops). |
| `gather made` | 2154 | — |
| `op made` | 2161 | A row at the kind of its operands that go over the elements (all have one, point 13). |
| `arg made` | 2167 | — |
| `operand kind` | 2171 | — |
| `cut made` | 2176 | — |
| `atom taken` | 2180 | — |
| `step pushed` | 2185 | — |
| `loop fault` | 2188 | — |
| `letters noted` | 2192 | A tensor read or written at letters, with its letters and its type. |
| `reads noted` | 2195 | — |
| `letters placed` | 2200 | The place of a tensor read or written at its letters: each axis gone along the axis of the space of its letter, from its first place (06, loops: the place of a region whose firsts are 0). |
| `mapped region` | 2208 | A call of a map of a tensor (a row carried out as `BodyMap`): its `Mapping`, the tensor and the axes, its collection read at the place its mapping gives. The map is made at the axes where the tensor lies (`TensorMap`): a read at axes is not made, and a whole tensor is the region of no axis written, each element. A map whose collection is no tensor (`xs map f` of a list) is a call of its row. |
| `region of` | 2215 | — |
| `firsts taken` | 2228 | The first values of a map of a tensor and the atoms of its axes: a fold takes the atom of its first value, lowered after the tensor; none when it has none. |
| `tensor mapped` | 2245 | A map of a tensor is a call of a walk of the library over a region of the tensor, made here and nowhere else (`region laid`), with the function of the map and the driver of the walk: place after place, or the places as parallel pieces (16 R15). A new tensor of the results is made of the axes the region goes along (`MadeAlong`), and a region of every axis of it is given to the walk; a function that gives a tensor has its results stacked after those axes; a map that writes where its values lie, or gives its function each value, gives the tensor; a fold, in order, gives its value. A function that takes a tensor is given at each place the tensor of the axes the region does not go along (`of parts`). The statements of node n: the region at step 1, the driver at 2, the new tensor at 3 and its region at 4, the count and the check of axis j at 10 + 2j and 11 + 2j. |
| `driven` | 2266 | The call of a walk with its driver, a function value at step 2 of node n: the walk of the places one after the other, or the parallel pieces. |
| `map called` | 2275 | The walk of the library a map calls: `ptm` and its words, `of parts` when its function takes the tensor of the axes given whole. |
| `writing words` | 2282 | The words of the library map a map over a region calls: `given` when its function gives unit (it changes the value where it lies), `in place` else. |
| `takes parts` | 2289 | Whether the function of a map takes a tensor at each place: its value (after the value so far, for a fold) is a tensor. |
| `axes widened` | 2300 | The axes of a region of a tensor of rank n: with none written, each axis gone along whole; else those written, then each axis after them given whole, as the runtime reads a tensor at fewer axes than it has. |
| type `RegionLaid` | 2283 | The region of tensor t a map of node n goes over (16 R16): for each axis written, fixed at its index, or gone along or given whole from its first place for its count, the count of a range its end less its first (step 10 + 2j), of a whole axis its size; each index and range checked inside the size of its axis where the region is made (step 11 + 2j, one stop: `RangeWithin`). |
| `region laid` | 2312 | — |
| `axis laid` | 2315 | — |
| `way of axis` | 2326 | The way of an axis kept whole, gone along (True) or given; of a range of one, a part gone along. |
| `way of range` | 2331 | — |
| `gone ways` | 2340 | The ways and the parts of the region of every axis of a new tensor made of the axes a region goes along: each gone along whole (the new tensor has its counts), when the region is of every axis of its tensor; else none written, and the region goes along every axis of the new tensor. |
| `gone parts` | 2345 | — |
| `carried row` | 2352 | A row the lowering writes itself, carried out by a scalar operation on words, with how it takes each operand, as its row says (16 R3). |
| `result axes` | 2360 | The number of axes of what the function of a map gives: those of a tensor, else none. |
| `call operands` | 2373 | The operands of a call lowered: a map of a tensor read takes its function, the tensor and the parts of its axes where the read was. |
| `first parts` | 2383 | The first value of a fold, among the operands of its call. |
| `contraction of` | 2399 | The letters of each operand of the chain of `@` a call is, when every operand is read at letters. |
| `ranked contraction` | 2408 | The letters of `a @ b` written without letters, when the types of both write their ranks (FR-COMP-010 point 2): the last axis of a with the first of b, every other axis a letter of its own, so it is the product at letters; none when a type writes no rank, as the type of an `@` does (ASSUMPTIONS A192), which the operator of the runtime reads on the values. |
| `rank known` | 2414 | The number of axes the type of a tensor writes, 0 when it writes none or a run of any number. |
| `contracted` | 2420 | The operands of a chain of `@`: the operands of each `@` in it, from the left. |
| `chained` | 2423 | — |
| `read tensor` | 2430 | An operand read at a letter for each of its axes is the tensor it reads; one read also at values (`a_(i, j=j)`) or ranges is the tensor that read gives, of the axes it keeps. |
| `read letters` | 2437 | The letters of an operand: those of the axes its read keeps, each with one; an axis at a value gives none, and a read that keeps an axis with no letter is no operand at letters. |
| `product looped` | 2478 | A product at letters (FR-COMP-010 point 2) as one loop (06, an index the result lacks is folded): its space the letters in the order they first come, those of the result after; each operand read at its letters; the body their product (`product so far`); its output a new tensor at the letters of the result (written, else those of one operand only), folding by a sum the letters it lacks (`folding`), in the order of each, so every target gives the same bits (16 R10); a result of no letter a tensor of one element (`axis of one`). For any number of operands and letters; the runtime has no routine for it. |
| `product types` | 2497 | The types of the tensors a product reads, in the order of its operands. |
| `product so far` | 2501 | Step m + j of the body of a product of m operands: the product so far by operand j + 1. |
| `folding` | 2507 | A sum folds the letters of the space the result lacks; none when it lacks none. |
| `axis of one` | 2514 | A result of no letter is a tensor of one element: the loop has one more index, of count 1, that only its output has, and the output folds every other. |
| `out at one` | 2521 | The output of a product at the one more index. |
| `indexed parts` | 2529 | A product whose result is written with letters is one product with those letters; any other value with letters whose result has them in another order is that value with its axes in the order of the result: one loop that reads it at each element and writes a new tensor whose axes are those of the letters of the result (stage 8 joins it to the loop that made the value). |
| `indexed rhs` | 2534 | — |
| `sized rhs` | 2549 | A tensor checked to have the sizes its type writes (`TESized`, FR-COMP-031 point 15): its value after the check, which stops the program when they differ. A size the type does not write is the tensor's own, read for the check. |
| `size asked` | 2555 | The size a type writes with a number, asked of the run; nothing for one it does not write. |
| `transposed` | 2562 | The tensor v read at each element, written into a new tensor whose axes are the axes of v at the letters rs. A tensor of values is no loop's (FR-COMP-031: a loop goes over numbers). |
| `axes padded` | 2572 | The axes of a tensor read, written or mapped, each kept one with the size its type declares for it (0 when it declares none), so that the runtime reads a tensor of one dimension as the table of rows its type declares (FR-COMP-034 point 13). The axes of a tensor of values, which does not carry its rank, are all given: those after the ones written are kept whole, as the runtime keeps them for a numeric tensor. |
| `axis sized` | 2580 | — |
| `declared size` | 2585 | — |
| `dims of type` | 2592 | — |
| `map axes` | 2604 | The axes of the collection of a map: of a subscript, its axes, all given; of a collection with no subscript, every axis its type gives, each gone along whole (`whole axes`). |
| `whole axes` | 2643 | The axes of a collection with no subscript, each gone along whole with the size its type declares (`axis sized`), when its type gives their number (stage 8 makes a map over them a loop when its function is scalar steps); none when the type gives no dimensions (`Tensor[Int]`), and the runtime goes along every axis. |
| `axes in m` | 2649 | The axes of M, each with the atoms of its index or its range, read in order from the atoms. |
| `goes along` | 2658 | Whether a map goes along an axis kept: gone along or running with a letter. |
| `made of form` | 2664 | How a tensor of a form is made: from a literal with its dimensions, from zeros or filled. |
| `element of type` | 2670 | How an element of a tensor of this type is held: the element type of a tensor, or the type itself. |
| `element held` | 2682 | How an element of type t is held in a tensor: its kind when t has a row; else a counted value, which keeps variable k when t is variable k of the signature (16 R17). |
| `element key` | 2688 | The type of a row of the element table. |
| `place atom` | 2691 | The atom of a place: the held atom of a local, the place itself for any other. |
| `call rhs` | 2700 | A call by the body of its symbol: a constructor makes its value; a field reads its part; a row of the registry is the operation of its row, which takes each operand as its row says (16 R3), or a tensor made of the items of a list at the element kind of the type it gives (`MakesTensor`); a function of the program is called; fewer arguments than the signature wants make a function value of the ones given. |
| `copied rhs` | 2718 | The one operand of a row that copies (`ByCopy`, the row `pra crossed` of the runtime library), copied in its mutable parts by the type the call gives (ADR-0041 point 3) through the call of the runtime the compiler makes (`value_copied`); the operand itself when the type holds nothing to copy. |
| `row carried` | 2726 | Row k: the call of the runtime library that carries it and fits the operands (`||map`, `||filter` and their spellings `par map`, `par filter` on a list, 16 R15), else the row as an operation (`row rhs`). |
| `row rhs` | 2732 | Row k as an operation, with how it takes each operand, as its row says (16 R3); a declaration of a row with no row is an `Unlowered` fault. |
| `source function` | 2741 | A name whose value is a function of the source; a field, a constructor and a row of the registry are none, and the value of one is a function of its own (FINDINGS E327). |
| `gives fewer` | 2757 | Whether a call gives a declaration fewer operands than its signature takes, so that its value is a function of the rest (FR-COMP-014); a signature whose last parameter takes any number of operands takes fewer as a call. |
| `declared sigs` | 2764 | The signatures of a declaration: its one, or each of the types a row of the registry is written for. |
| `record of type` | 2770 | The constructor of a record type and its fields in order (`record layouts`, 3d). |
| `record order` | 2773 | The atoms of a record being made, one for each field of its constructor in the order of the type. |
| `record fields of ctor` | 2777 | The fields of the record a constructor makes, in order. |
| `field atom` | 2789 | The atom of field fd among the fields given, which the atoms follow one for one; a field not given is unit (stage 6 refuses a record made without one of its fields). |
| `atom for field` | 2794 | The atom given for a field among the given fields, which the atoms follow one for one. |
| `position of` | 2800 | The position of a symbol in a list from a starting number, if it is there. |
| `field read` | 2808 | Field fd of a record of type t read from a value: its part in the block of the record's constructor, with that block's number of parts; an `Unlowered` fault for a type that is no record or a field it does not hold. |
| `field place` | 2824 | The place of a field written in a record of type t: its position among the fields of t's constructor (a record that extends another holds the fields of both), if t holds it; a field t does not hold is `Unlowered` at the write, an internal error at its place. |
| `update rhs` | 2837 | A record with some fields given: the record made again of the fields given and the parts kept. |
| `kept or given` | 2845 | Field j of the record made again at node n: the value given for it, or the part j it kept. |
| `held as` | 2853 | How values of a type are held: a word, for the word types; a tensor with the kind of its elements (`TensorOf`, 16 R17); else a counted value. |
| `word type` | 2860 | The type of a row of the word table. |
| `place held as` | 2863 | How the value of a place is held in the unit being lowered. |
| `lower match` | 2869 | The code after the choice is made once, as a join, when the value goes on to code; the arms jump there with their result and the `mut` locals any arm sets. |
| `choice code` | 2872 | Lowers a choice by where its value goes: when the code after it follows, that code is a join the arms jump to with their result and the mutable locals they set. |
| `decided code` | 2886 | The left operand of an operation it may decide alone: it is the value when it is the deciding value, else the right operand is; the code after is a join when the value goes on to code, as for a choice. |
| `decided arms` | 2898 | The choice on the left operand: its value when it decides, the right operand lowered otherwise. |
| `set in arms` | 2902 | The `mut` locals the arms of a choice set. |
| `set local` | 2905 | The local a set node assigns, as a list of zero or one number. |
| `once` | 2940 | Adds a local to a list unless it is there already. |
| `with values` | 2946 | When one pattern over several values names what it matches, the values are made that tuple first. |
| `arm joins` | 2953 | Each arm's code is a join whose parameters are the locals its patterns bind; the decision tree jumps to it with the atoms that hold them. |
| type `ArmCode` | 2936 | An arm of a choice by its number, with the atoms of the locals its patterns bind. |
| `arm join` | 2965 | Wraps code in the join of one arm, whose parameters are the locals its patterns bind and whose code is the arm's result. |
| `tree code` | 2977 | The label of each arm is given (`labels`): the join of arm j of a choice, or the one join after a pattern. |
| `branched` | 2986 | The code of case i of a test of the decision tree: its path with i added. |
| `pathed` | 2991 | A label of a join the lowering makes, with the path of the decision tree it is written on: the tree writes the guard of an arm on every path that reaches it, and the same join on another path is another label. |
| `other emitted` | 2995 | The code of the default branch of a test, when there is one. |
| `case of` | 3000 | A case reads the parts of the value its head has; a member of a union is told by its kind. |
| `told test` | 3003 | — |
| `made of` | 2664 | — |
| `is member` | 3017 | — |
| `member kind` | 3022 | The kind that tells member m from the other members of its union: the kind of the type it holds, untold when a value of another member may be of that kind too. |
| `members beside` | 3030 | The other members of the union of member m. |
| `held kind` | 3036 | The kind of the type member m holds; a type met again on the way is untold. |
| `type kind` | 3045 | The kind of a type: an `Int`, a truth value, a text, a `Real` as the registry says; a type of constructors by its own constructors and the kinds of its members; any other is untold. |
| `told type` | 3051 | — |
| `ctors kind` | 3054 | — |
| `kinds meet` | 3065 | Whether a value may be of two kinds. |
| `told marks` | 3069 | The marks of what a kind takes: a constructor by its number, the others below 0. |
| `kind marks` | 3073 | The marks a kind is itself; a kind of several kinds is marked by the kinds inside it. |
| `kinds inside` | 3084 | The kinds a kind of several kinds is made of. |
| `parts read` | 3090 | The parts of a value with a head read in order, each lying where it is told: in every value (a head read with no test, a record kept, a tuple) or where the test of its head holds; which can change, by `head changes`. |
| `part let` | 3097 | Part j: `cs` names whether each of the first parts can change; a part after them cannot. |
| `change at` | 3102 | The change flag of part j in a list, cannot change when the list is shorter. |
| `head shape matrix.Head` | 3111 | What the parts of a value with a head are read from: the block of its constructor or its tuple, of as many parts as the head has, a list that is not empty, a tensor of its rank; an empty list and a literal have no part, a block of none. |  |
| `head shape` | 3111 | What the parts of a value with a head are read from: the block of its constructor or its tuple, of as many parts as the head has, a list that is not empty, a tensor of its rank; an empty list and a literal have no part, a block of none. |
| `head changes` | 3122 | Which parts of a value with a head can change: those of a record are its fields, a `mut` field can (FR-COMP-037); a part of any other value cannot. A head read with no test reads it as a case does. |
| `field change` | 3131 | Whether a field may change, as its declaration marks it mutable. |
| `arm jump` | 3140 | An arm reached: the jump to its join, with the atoms of the locals its patterns bind. A number the choice has no arm for has no join either: the verifier of M refuses the jump, an internal error with its stage and place. |
| `guarded` | 3149 | An arm with a condition: the condition, read with the locals bound, decides between the arm and the rows below. |
| `bound local` | 3156 | The environment with a local held by the atom a decision tree gives it. |

**A row the runtime library carries.** A row of the registry carried `ByLibrary` names the functions of the prelude that carry it (the agents, 06: the protocol is Ridgun of the runtime library). `call rhs` lowers a call of such a row to a call of the one function that fits: as many operands as it takes, and a first operand of its kind (any value, a value of the named type of the library, a function value). `ask` takes its message as the rest of the operands, one value: the tuple of several (`library tupled`). The checker gave the row its types, so exactly one fits; none or two is an `Unlowered` fault at the call (law 5). Not chosen: a twin row for each function of the library (the name a source writes is one row, law 3); the choice made by the checker (the checker reads types and decides no carrying, 05).

## `lib/middle/lower/matching.ridgun` (217 lines)

| Function or type | Line | What it does |
|---|---|---|
| `names the values` | 24 | One pattern over several values is the pattern of the tuple of those values (as cover reads it). |
| `whole pattern` | 29 | Whether a pattern is a name, or a name for a pattern, over the whole value. |
| `arm bindings` | 43 | The locals an arm binds, each with the atom that holds it: those its patterns bind from the values matched, or from their tuple when one pattern names them all. |
| `whole binds` | 53 | The name a pattern over several values gives to all of them. |
| `pattern binds` | 66 | The locals a pattern binds, each with the atom of the part of the value it names, `binds of` for the one pattern. |
| `binds of` | 71 | The locals the patterns of a list bind, each pattern matched to its atom, each part of a pattern handed the part of its atom. |
| `bound atom` | 75 | The local a pattern binds itself, to its atom. |
| `parts handed` | 83 | The parts of a pattern, each with the part of the atom it binds: the pattern under a name, the parts of a pattern with a head in the parts of the value with that head. |
| `part atom` | 91 | The part j of the value in an atom with head h, as the place it is read into. |
| type `Decision` | 100 | The column tested is one the first row tests: the leftmost that every row tests, else the leftmost. A tuple has its parts read with no test; any other heads are one case each, with the rows that do not test the column for the values no head names. A test and an expansion carry the head they take apart, so each part read has a place of its own. |
| `decision of` | 102 | The decision tree for the rows of a matrix over the atoms of the values matched: tests on the heads of the column chosen, then the rows that remain. |
| `chosen column` | 110 | The column the first row tests that every row tests, else the leftmost the first row tests. |
| `tests at` | 117 | Whether a row tests its column c, that is whether the pattern there has a head. |
| `column first` | 121 | A row with its column c first: the matrix functions test the first column. |
| `moved first` | 124 | The list with element c put first and the others after it in their order. |
| `row of names` | 127 | Whether a row has no pattern that tests anything, only names and wildcards. |
| `row reached` | 132 | A row of names only is reached: its arm, or, when the arm has a condition, the arm when it holds and the rows below when it does not. |
| `column test` | 137 | The decision for a column: a head that is every value of the column's type (a tuple, the one constructor of its type, the rank a tensor type fixes) is opened with no test (`untested`); any other heads are one case each, with the rows that do not test the column for the values no head names. The rows are held by the head of their column once (`by head`, check.md), so each head and the default read only their own rows: n heads and n rows cost n log n, where a walk of every row for each head cost n times n (FINDINGS E476). |
| `untested` | 159 | A head the value surely has: one M has no test for, or the only head of the values of its type. |
| `head case` | 150 | Adds to the cases of a test the case of one head, with the types of its parts and the decision of the rows of that head and of names (`specialise` of the grouped rows); a head with no test adds nothing. |
| `atoms of parts` | 155 | The atoms of the parts of the value in an atom with head h, as many as h has. |
| `literal test` | 200 | The test of M that compares a value with a literal. |
| `default of` | 208 | The rows of names of the grouped rows (`default rows`), for the values no head names; none when the heads are every value of the column's type. |
| `tested type` | 214 | The type of the pattern in the first column of the first row, an error type when there are no rows. |

## `lib/middle/lower/mir.ridgun` (1775 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `MPlace` | 57 | Where a value lives: the node of T that makes it, a local of the function, part k of the value at another place as the head it was found to have (read where a choice takes that value apart: two arms that take two constructors apart read two values, each with its own place), or what the code after the choice of node n gets for local l (`OfJoin n l`, a `mut` local an arm set), or the values the choice of node n matches made one tuple, for an arm whose one pattern names them all (`OfValues n`), or value j that node n makes on its way to its own (`OfStep n j`: a parameter taken apart, the results of a group of `//` lines, the entering of a quota), or conversion k around node n (`OfConversion n k`: T writes a conversion with the number of the node it converts, 03 §6), or place p of a function copied into another at its copy k (`Inlined k p`, written by stage 8), or no place: an operation whose value nobody reads (`Unread`: a count changed, a value given back), or the value of the last call of a path when values are let go after it (`EndValue`: one path has one end, so one such value), or the block a value gave up with its parts (`BlockOf p`: stage 8, for the value made next of its size), or the tuple of the outputs of loops joined into one, by the place of the first (`LoopsOf p`: stage 8), or the record a record made again at node n reads the parts it keeps from (`UpdatedAt n`: each such read is of its own place, whatever else reads that record on the path), or place p after an `Unpack` gave it a holder of its own (`Unpacked p`: stage 8; its own name, as p may be a part read on another path), or what way i of a join written as its ways takes for the place q (`TakenBy q i`: stage 8, `joins parted`), or slot k of the value at p that a join is given taken apart, when only some constructors fill it (`SlotOf p k`), or part k of it read at a jump to that join (`TakenAt p k`, `join tagged`). |
| type `MName` | 89 | The name of a function of M: a declared function, the lambda at node n of function s (or the function value node n makes when it gives a function fewer arguments than its type has), the code of an `idem` function, which its wrapper calls when the arguments are new (FR-COMP-035), or the variant k of an `arch` function, which the processor's features choose at start (FR-COMP-034). A copy of a function for a function value given to its parameter, with how many values that value took from around it (`ForFunction`: stage 8, 16 R7), the round of a function that calls itself last (`RoundOf`: stage 8, 16 R12), the copy of that round for tensors its entry found apart (`ApartOf`: stage 8, 16 R12), and the copy of a round for one set of features, or of an operation a version reaches, one for each function and set (`VersionOf m fs`: stage 8, 16 R18), which holds its set: the calls of operations opened into it later are sent by it, and the back end writes it for the widest level the set holds; the round of one row a turn of a version's round written to take several rows a turn (`RowOf m`: stage 8, 16 R18, `wide turns`), the body of m as it was, written for the set of m; and the copy of a function written for every element type with the kinds a call fixes put for its variables (`ForKinds m ks`: stage 8, 16 R17), one for each callee and kinds. The copy of an operation for g rows (`RowsOf m fs g`, 16 R18): the code a version for set fs runs for a call of m, written for the g rows of a turn, one for each operation, set and g. |
| type `Label` | 97 | A point control can go to: the code of arm k of a choice (`ArmOf node k`), the code after a choice (`ExitOf node`), the code after a pattern that takes apart the value of node n (`BindOf n`), the label l of a function copied into another at its copy k, or the end of copy k, where its value goes (`InlinedLabel k l`, `CopyEnd k`: stage 8), or way i of the join at l, written as its ways (`WayOf l i`: stage 8, `joins parted`). |
| type `MType` | 107 | How a value is held (07, `repr`): a word that is never counted, or a value on the heap, or the block of a value that gave its parts up, or none (`BlockWord`: stage 8, read once by a `Reuse`), lanes, or a tensor with the kind of its elements (`TensorOf`: 03 §7, 16 R17), the one fact of a type M keeps, since a call that gives a tensor of a known kind where its callee has a variable calls the copy made for it. |
| type `MAtom` | 109 | An atom of M: a variable, a whole number, a real number written as text, a text, raw bytes, or no value. |
| `holds count` | 114 | Whether a value of the type may be a block, and so has holders: every counted value, and an Int, which is a word until it leaves 63 bits and a number block after (ASSUMPTIONS A146). A truth value, unit and the block of a reuse are words of their own. |
| `on heap` | 126 | 117 | Whether a value of a type is on the heap: a counted value, a tensor, a region. |
| type `MCallee` | 140 | What a call reaches: a function of the program, a call of the runtime the compiler makes itself, or the code of a function value (`Through g`), which takes the value itself first (16 R8). A row of the registry is an operation (`Prim`), never a callee. A call through a value is a `Call` like any other, so a call through a value whose value is given back at once is a tail call by the one rule (`last call`). | Up to the repairs of step 5 ordered by the review the application was a right side of its own (`ApplyTo`) beside `Call`, and could never be the last act. |
| type `MElem` | 146 | How an element of a tensor is held: a word of n bytes, signed or not; a real; a counted value, which keeps variable k of the signature when the kind is not known in the function (`ElemCounted (Some k)`, 16 R17): held as a counted value is, the runtime reading each element by what the tensor is, until a copy made for the kind puts the kind in its place. |
| type `MAxis` | 151 | An axis of a tensor read or written: one index, or kept, whether a map goes along it (True) or it stays whole in each step, and its range if any. |
| type `MMake` | 158 | How a tensor is made: its elements with its sizes, zeros of the sizes given, or the value given at the sizes given. |
| type `LaneOp` | 177 | An operation on lanes (FR-COMP-034 point 11, ASSUMPTIONS A186); the `Let` that holds it says the lanes it gives. Its operands, in order: - `LanesRead`: a tensor, the number of a row, the count of rows: the elements of that row, a row being as many elements as the lanes, the row checked below the count (a group: row 0 of 1); - `LanesPicked ps`: one group or two; lane k is the lane at position k of the list, the lanes of the second after those of the first; - `LanesAs`: a group, its bytes read as the lanes given; - `LanesEach o`: the operands of row o of the table of scalar operations, at each lane; a word is the same in every lane; - `LanesCut`: a group, each lane cut or widened to the kind given, by its sign (`as U8`); - `LanesLooked`: a tensor, the count of its elements, a group; lane k is the element of the tensor at the place lane k gives, checked below the count; - `LanesGiven`: the words of the lanes, one each; - `LanesCpu k`: the operands of row k of the registry, an instruction of the processor; a group, or a word written in the instruction (an immediate); - `LanesWritten`: a tensor, the number of a row, the count of rows, a group: the lanes stored as that row, the row checked below the count; it gives no lanes (unit), the mirror of `LanesRead`. |
| type `PrimOp` | 187 | An operation written in place: row k of the registry the back end writes inline, with how the call takes each operand (16 R3); or whether the processor has every feature of a mask (`FeaturesHeld`), read from the words the start kept in the record of the thread, which never change (16 R18, R9): one load, a mask and a compare, the choice of a version; or whether two tensors are apart, not one block (`Apart`: the two values compared once before a loop joined from loops that read and write them, 06 Joining; known at build time of a block the body made, 16 R13); or items put on a list at its front or its back (`ListGrown`, 16 R6). |
| type `ListEnd` | 189 | — |
| type `CallTake` | 196 | How a call of a row takes an operand: it reads it (`OperandRead`), its entry takes the holder the code gives it (`OperandGiven`), or its entry takes a holder made where the entry is called while the code keeps its own (`OperandLent`, stage 8: a value read again after the call). A lent operand gets its holder only on the path that calls the entry: a row done on the words (two tagged `Int`s) takes nothing from a word. |
| `call take` | 199 | How a call takes an operand its row reads or takes, before stage 8. |
| type `PartShape` | 209 | What a part is read from: a value of a constructor of n parts (a record too) with where the part lies, a tuple of n parts, a list (part 0 its first element, part 1 the list after it, a new value), or a tensor taken apart by its rank. |
| type `Lying` | 215 | Where a part of a constructor lies: in every value its value can be (`EveryValue`: the only constructor of its type, read with no test), so it may be read wherever that value lives; or only where a test chose its constructor (`AfterTest`) (FINDINGS E315). |
| type `Change` | 220 | Whether a part read can change while the value it is read from lives: a `mut` field can (FR-COMP-037), any other part cannot. A part that cannot change is read from its value, with no count (FR-COMP-002 point 2); one that can is a holder of its own. |
| type `Holders` | 223 | Whether the build knows a value has one holder (`Sole`), or the run must ask (`Asked`) (16, R13). |
| type `AxisWay` | 237 | The right side of a `Let`. The memory operations are written by stage 8 alone (06, `own`): one more holder (`Inc`), one less (`Dec`), the block of a value at its last use given to a value made of the same size (`Reuse`), the parts of a value at its last use taken by their places (`Unpack`, 16 R4, with the shape of the block). An `Unpack` whose value nobody reads frees the block when it had the one holder; one bound to a place gives that block, or none, to the `Reuse` that reads the place: the block is written with the new value, and a new block is taken when there is none. A `Reuse` of a value lets it go and writes its block when it had the one holder. A `Dec` of a block frees it. How a region takes an axis of its tensor (16 R16): gone along, a place of the walk on each of its places in a range (a part, even one from 0 to the size: no rule makes a part whole) or on each of them (whole: written only where the axis has no range); given whole to the function at each place, in a range (`arg`); or fixed at one index. The runtime walks a part and a whole alike. |
| type `MRhs` | 247 | The right side of a `Let`. The memory operations are written by stage 8 alone (06, `own`): one more holder (`Inc`), one less (`Dec`), the block of a value at its last use given to a value made of the same size (`Reuse`), the parts of a value at its last use taken by their places (`Unpack`, 16 R4). An `Unpack` whose value nobody reads frees the block when it had the one holder; one bound to a place gives that block, or none, to the `Reuse` that reads the place: the block is written with the new value, and a new block is taken when there is none. A `Reuse` of a value lets it go and writes its block when it had the one holder. A `Dec` of a block frees it. |
| type `ShapeAsk` | 257 | What is asked of the shape of a numeric tensor, read where it lies (14 §4, R14): the size of its axis k, the count of its elements (each an `Int`), or that it has as many axes as the sizes given and of those sizes, the run stopping with the message of tensors of other axes when it has not (unit); or that its axis j has the size given, with the same message (unit: an axis of a read at letters beside a range or a fixed index); or that the c places of axis j from place a lie inside its size, the run stopping with the message of an index outside the tensor when they do not (unit: the check of a region where it is made, and of a range or an index of a read at letters, 16 R16). Stage 5 knows a size the type writes; a shape is asked only of what it does not know. |
| type `LoopPlace` | 272 | Where a step reads a tensor, or an output writes one: at one place on each axis of the tensor, in its order (`AtAxes`): the whole of an index of the space (`WholeOf k`: the axis has the size of index k, from 0), a part of one (`PartFrom k first`: the index k plus the atom first, FR-COMP-031 point 2, a range of a region, 16 R16, even one from 0), or one index the same at every element (`FixedAt`); no axis carries a count, the counts are the space's. Whole is written only where it is known: by the lowering of a lettered statement for a tensor read at its letters (stage 5 or a `Shape` proved the sizes) and by a round made a loop for an axis of a region gone along whole. At the element the loop is at, the tensor having the axes of the space; at the place a value of the loop gives, the tensor taken as one row of its elements (point 10), with the count of its elements, which bounds the place: a number where its type writes its sizes, else read once before the loop (an `Int`). The places of `AtAxes` are inside the sizes of the tensor: the region they come from checked its ranges where it was made, and a lettered statement reads at the indices of its space, whose sizes are those of the tensor. |
| type `PlaceAxis` | 274 | — |
| type `LoopArg` | 278 | A value a step reads: that of an earlier step, by its place in the steps, or a number of the function, the same for every element. |
| type `LoopStep` | 283 | A step, its value an element of its kind: an element of a tensor read; a row of the table of scalar operations (common/builtins `ScalarOp`) at a kind; a value cut or widened to another kind (`as U8`, point 13). |
| type `MOut` | 289 | What an output is (06): where its result goes, the indices of the space its place uses, and the operation that folds the indices of the space the place lacks, there exactly when it lacks one: the element starts at the value that leaves the operation as it is, and each place of a lacked index adds to it, in the order of that index. |
| type `OutTo` | 298 | Where the result of an output goes: a new tensor with the axes of its place (at the element those of the space; at axes some of them in another order: the value of a left side with letters, or the letters of the result of a product, FR-COMP-010 point 2); the block of a tensor read for the last time, which the results are written into at the element when it had one holder (`Renew`, stage 8, FR-COMP-031 point 7); the elements of a tensor written where they lie, made apart first when the tensor may be one of the tensors named (`Into`: the guard of stage 8, points 14 and 16); one number from all the elements (`Number`, point 11), its place of no index. |
| type `LoopOut` | 301 | An output: what it is, the kind of its elements, the value it takes at each element. |
| type `MLoop` | 309 | A loop (16 R10): its space, the size of each of its axes, an `Int` (06: a number where stage 5 knows it, else the place a `Shape` read it into, once, before the loop); the order its axes are gone over in from the outermost (stage 8 puts innermost the one most reads step by one along); its steps; its outputs. Its value is that of its one output (a tensor, unit for a write, the number of a fold), or the tuple of them. Every tensor read or written at the axes of the space, or at the element, has the sizes of the space: stage 5 proved it, or a `Shape` checked it before the loop. |
| type `MTest` | 315 | What a `Switch` compares: the constructor of a value, a whole number, a truth value, a text, whether a list is empty, the rank of a tensor, or which member of a union a value is of. |
| type `MemberKind` | 322 | What tells a value of a member of a union from the values of the other members (ADR-0039: a value of a member is a value of the union as it is, with no block around it): an `Int`, a truth value, a text, a `Real`, a value of one of the constructors named, or of one of the kinds of the members of a member that is itself a union. `KindUntold` is a member whose values the values of another member of its union may be, or that no test tells: layout refuses it. |
| type `MCase` | 324 | A case of a `Switch`: its test and its body. |
| type `MBody` | 326 | The body of M: a `Let`, a join point and the jumps to it, a `Switch`, a return, a call in the last place, a stop with its message. |
| type `MFn` | 332 | A function of M: its name, its parameters with their holder kinds, its result and its body. |
| type `Known` | 337 | What the entry of a bounded round asked of a parameter that moves by one, true in every round of it (16 R19; 03 §7): the parameter is a word, and so is its value moved by one; it is a place inside axis j of the tensor that stays; its sum or its difference with the word that stays is a word. |
| type `Places` | 345 | A place is a tree of numbers, so a set of places is a table by a number each place gives, `mplace key`, whose rows hold the places of that number (a label, `label key`, the same); two places are one when they are equal. A key is a sum of the numbers of the place mixed by a prime under 2^30, so the product of a key and the prime stays inside a word: places of one key are rare, and every look is the log of the size of the set. |
| `mplace key` | 349 | The number a place gives, from its kind and the numbers inside it. |
| `head key` | 380 | The number of the head a part place names. |
| `head mark` | 389 | The mark of the head a part place names in its printed form. |
| `hashed` | 398 | A number mixed from a list of numbers by a prime, kept under 2^30 so the product stays in a word. |
| `label key` | 401 | The number a label gives, from its kind and the numbers inside it. |
| `places none` | 411 | The empty set of places. |
| `out lasts` | 417 | An output that writes a tensor that was there before the loop: its writes are the effect of the loop, kept whether or not the code after reads its value, and its value is unit, so the value of the loop holds the other outputs only (stage 8 `loop bound`, stage 9 `loop result`). |
| `places has` | 422 | Whether a place is in a set, looked for in the row of its key. |
| `places add` | 425 | The set with a place put in, unchanged when it is there already. |
| `places added` | 432 | The set with every place of a list put in. |
| `places removed` | 436 | The set without a place: its row keeps the others and a row that holds none is gone, so a walk of the set costs what it holds. |
| `places members` | 441 | The places of a set, in no set order. |
| `row of key` | 444 | The places of a row of the table of a set. |
| `found at place` | 450 | A table by place: the value of a place, and the table with a place given a value. |
| `put at place` | 455 | The table with a place given a value: the new one takes the room of the one before, so a place has one entry however many times it is given a value (E618). |
| `place of pair` | 460 | The place of a pair of place and value. |
| `places joined` | 464 | The union of two sets: the members of the second put in the first. |
| `m kids` | 470 | The bodies directly inside a body: the rest of a `Let`, the two bodies of a `Join`, every case and the default of a `Switch`. |
| `m map kids` | 482 | The body with each body directly inside it given to `f`: what a pass that rewrites some forms ends with. |
| `other kid` | 492 | The default body of a switch given to a function, when there is one. |
| `atoms mapped` | 497 | The body with each atom it reads given to `f`: a value put in place of a variable. |
| `callee mapped` | 508 | The callee with the atom it reads given to `f`. |
| `callee atoms` | 515 | The atom a callee reads: the function value a call goes through. |
| `loop mapped` | 522 | A loop with each atom given to `f`. |
| `step mapped` | 525 | — |
| `loop place mapped` | 531 | — |
| `place axis mapped` | 537 | — |
| `axes from zero` | 545 | The place of each index of a space of n axes, from 0, in order: the place that reads the tensor of the sizes of the space at each element. |
| `at every axis` | 550 | Whether a place is every index of a space of n axes whole, in order: the tensor has the sizes of the space (the one test of it; a part from 0 is not one). |
| `arg mapped` | 553 | — |
| `out mapped` | 558 | — |
| `mout mapped` | 561 | — |
| `out to mapped` | 564 | — |
| `loop atoms` | 572 | The atoms a loop reads: the sizes of its space, the tensors its steps read, the numbers they read, the tensors its outputs write or renew, those a guard compares. |
| `shape source` | 577 | The tensor a new tensor of a loop takes its axes from: the first read at the element, or at every axis of the space in its order, which has the sizes of the space. |
| `source kept` | 580 | — |
| `step atoms` | 589 | — |
| `loop place atoms` | 595 | — |
| `place axis atoms` | 601 | — |
| `arg atoms` | 607 | — |
| `out atoms` | 612 | — |
| `mout atoms` | 615 | — |
| `rhs mapped` | 622 | The right side with each atom given to `f`; a place an `Unpack` gives up is an atom too. |
| `axis mapped` | 647 | An axis of a tensor with each atom it holds given to a function. |
| `place mapped` | 652 | The places an atom turns into when given to a function: the place when it stays a variable, none otherwise. |
| `last call` | 663 | A call whose value is given back at once is the last act (16 R1): the one home of the rule, read by the lowering and by `simplify`, and checked by the verifier. |
| `tails written` | 674 | The body with each call whose value is given back at once written as a tail call. |
| `free site` | 682 | The first number of a site that no place or label of a function is under, its parameters as well as its body (a copy of `specialise` has parameters under a site): a copy put in the body takes it, so its places are new. |
| `higher of` | 685 | The greater of two integers. |
| `sites of form` | 690 | The numbers of the copies that the places and labels a form of a body defines come from. |
| `place site` | 701 | The number of the copy a place comes from, when it is a place of a copy. |
| `label site` | 705 | The number of the copy a label comes from, when it is a label of a copy. |
| `m size` | 712 | The number of forms of a body: what `simplify` makes smaller each round. |
| `m sites` | 715 | What a function picks from each body of a tree of bodies, all of them gathered; linear in the size of the body. |
| `places read` | 719 | The places a body reads, in it and in every body inside it. |
| `site atoms` | 723 | The atoms one statement reads, without the bodies inside it. |
| `atom place added` | 733 | — |
| `printed m` | 744 | One function on one line: its symbol, its parameters with how each is held, and its body. |
| `let made` | 750 | The value each statement of a body makes, with its place. |
| `made place` | 754 | — |
| `made rhs` | 757 | — |
| `self calls` | 761 | The arguments of every call a function makes of itself. |
| `self call at` | 764 | — |
| `known place` | 777 | The parameter a fact a bounded round knows is of (16 R19). |
| `known places` | 784 | Every place a fact names: the parameter it is of, and the tensor or the word it is read beside. |
| `known kept` | 792 | The facts that stay true of a copy whose parameters are given: those whose places are all its parameters; a fact of a parameter the copy took apart or replaced says nothing of it (16 R19). A copy for forms or for a function value keeps these. |
| `known faults` | 801 | A function that knows what its entry asked (16 R19) calls itself only with each parameter it knows itself, or moved by a number from itself: what the entry asked at the first and the last value of the parameter then holds in every round (a turn moves it by its rows). Who calls it is a fact of the program, read from its calls (`known callers`, optimiser.md). |
| `moved fault` | 807 | — |
| `moved by number` | 815 | — |
| `known text` | 821 | What a bounded round knows, as its printer writes it after its result; nothing when it knows nothing. |
| `known fact text` | 826 | — |
| `mname text` | 832 | The printed name of a function of M. |
| `set named` | 851 | 801 | A set of features in a name: each mask as its word and its bits, joined by `+`; the set of none as `none`. |
| `kind fixed text` | 856 | 806 | — |
| `form fixed text` | 859 | — |
| `ways text` | 863 | The form of a region: a letter for each axis, `a` gone along, `w` given whole, `f` fixed. |
| `way letter` | 866 | — |
| `gone counts` | 875 | The number of atoms a region of these ways is made of after its tensor: two for an axis with a range, one for a fixed axis. The counts of the axes of a region gone along, in their order: the space of a walk over it. |
| `way parts` | 882 | — |
| `gone way` | 887 | A number of its own for each way of an axis: the key of a copy made for forms. Whether a region goes along an axis taken so, a part of it or the whole. |
| `way code` | 894 | — |
| `parts of way` | 900 | — |
| `set written for` | 908 | 859 | The set of features a function is written for: that of the version of a round it is or is made from (a round, a copy for a function value); none for the rest (16 R18). |
| `whole text` | 928 | A region made of every axis of its tensor is printed with `!`: its form is known. |
| `held text` | 932 | The printed form of a place with how it is held. |
| `mplace text` | 935 | The printed form of a place. |
| `label text` | 964 | The printed form of a label. |
| `reused text` | 974 | The operands a row reuses, by their places. |
| `shape text` | 982 | A part of a constructor is printed bare; of a tuple, a list or a tensor with its kind. |
| `mtype text` | 989 | The printed form of how a value is held. |
| `lane op text` | 999 | — |
| `atom text` | 1011 | The printed form of an atom. |
| `atoms text` | 1019 | The printed forms of atoms, separated by a space. |
| `mcallee text` | 1022 | The printed form of what a call reaches. |
| `rhs text` | 1027 | The printed form of the right side of a let. |
| `ask mapped` | 1071 | What is asked of a shape, each atom given to `f`. |
| `size mapped` | 1080 | A size asked given to a function; none stays none. |  |
| `asked size text` | 1085 | A size asked of an axis; `*` where none is. |  |
| `row elements` | 1059 | The elements of a row of a tensor of the sizes given: the product of those after the first, when each is a number and there is one; none for a row of no elements. |  |
| `row size` | 1066 | One size more of that product; none for a size the build does not know. |  |
| `ask atoms` | 1089 | — |
| `ask text` | 1098 | — |
| `loop text` | 1107 | — |
| `loop step text` | 1110 | — |
| `loop place text` | 1116 | — |
| `place axis text` | 1123 | The whole of an index of the space; a part of one, plus its first place; a fixed index after `@`. |
| `arg text` | 1129 | — |
| `loop out text` | 1134 | — |
| `number text` | 1142 | One number of all the elements is spelled by its fold; any other place of it as a place. |
| `folded text` | 1146 | — |
| `fold word` | 1151 | — |
| `scalar word` | 1158 | The spelling of a row of the table of scalar operations in the printer. |
| `holders text` | 1183 | The printed form of whether the build knows one holder or the run asks. |
| `elem text` | 1187 | The printed form of how an element of a tensor is held. |
| `element number` | 1196 | The number of a kind of element, as the runtime numbers them (core/entries.ll): a whole number of 2^w bytes is 2w, one more when it has a sign; then `Real`, then a counted value. |
| `element bytes` | 1203 | The bytes of an element of a kind: a whole number its own, a `Real` or a counted value a word. |
| `lanes bytes` | 1210 | The bytes of a value of lanes: its lanes times the bytes of their kind; none for any other type. |
| `width rank` | 1222 | w for 2^w bytes. |
| `kind code` | 1230 | A number of its own for each kind of element: the number the runtime gives a kind, and the variable k of a kind not known past every kind (16 R17). The key of a copy made for kinds and its name in the code. |
| `sign bit` | 1238 | One for a kind with a sign, else none: the bit a number of a kind holds for its sign. |
| `kind open` | 1243 | Whether an element kind is a variable of the function that holds it (16 R17). |
| `kinds left` | 1253 | Whether a function still holds a variable of an element kind, on a type or on an element it reads, writes or makes: it is not opened into another function, whose own variables may have the same numbers; the copies made for its kinds are (16 R17). |
| `rhs kinds` | 1257 | The kinds of the elements an operation reads, writes, makes or is asked the shape of. |  |
| `step kind` | 1268 | — |  |
| `out kind` | 1273 | — |  |
| `kinds of fn` | 1277 | The kinds on the types of a function and on the elements it works on. |  |
| `body kinds` | 1280 | — |  |
| `type kinds` | 1286 | — |  |
| `elem counted` | 1294 | Whether an element is held as a counted value: one of a counted kind, or of a kind not known. |
| `elem signed` | 1302 | Whether an element of a kind is read widened by its sign: a whole number of a kind with sign; the bits of a Real and a counted value are read as they lie. |
| `made text` | 1308 | The printed form of how a tensor is made. |
| `axes text` | 1316 | The printed forms of the axes of a tensor access, separated by commas. |
| `axis text` | 1319 | The printed form of one axis of a tensor access. |
| `size text` | 1324 | — |
| `going text` | 1328 | How a kept axis goes, in the print of M: `along` or `whole`. |
| `test text` | 1332 | — |
| `kind text` | 1345 | — |
| `body text` | 1355 | The printed form of a body of M, one form after another. |
| `case text` | 1365 | The printed form of a case of a switch. |
| `other text` | 1368 | The printed form of the default of a switch, empty when there is none. |
| type `MSeen` | 1328 | Each variable is defined before its uses on its path and once on it; each `Jump` goes to a `Join` that encloses it, with as many atoms as the join has parameters. What the walk sees on a path: the places defined, and the joins in reach with their number of parameters. |
| `verify m` | 1379 | The faults of a function of M: places defined twice or used before they are defined, jumps outside their join or with the wrong number of values, bad field places and tail calls not written. A place defined with two types in one function is a fault too (`typed faults`). |
| `labels twice` | 1383 | A label defined twice in a function is a fault: the passes after the lowering find a join by its label. |
| `join defined` | 1389 | The label a statement defines: a join's, else none. |
| `typed faults` | 1401 | The places of a function defined with two types: each definition is compared with the first one (`Unread` holds no value); the passes after keep their facts by place. With the same table it says a tensor read as a number (`tensors as numbers`). |
| `tensors as numbers` | 1409 | A tensor where a number is read: an operand of a step of a loop, a place a value gives, a place of an axis. Its word is the address of its block, so a gap of the lowering is an internal error and no program (law 5; FINDINGS E582). |
| `step numbers` | 1416 | The atoms a step of a loop reads as numbers. |
| `arg number` | 1423 | The atom of an operand of a step, none for the value of a step before. |
| `tensor as number` | 1427 | The fault of one atom. |
| `defined held` | 1434 | The place and type a site of M defines. |
| `first type kept` | 1444 | The first type seen of each place. |
| `place of held` | 1449 | The place of a parameter, with how it is held dropped. |
| `body faults` | 1452 | The faults of a body: `hand down` hands each body what is seen on its path, the places defined and the joins in reach (`seen kids`), and each form is checked against it (`seen faults`). |
| `seen faults` | 1456 | The faults of one form of a body, by what was seen above it. |
| `seen kids` | 1468 | The bodies directly inside a form, each with what is seen there: a place after the form that defines it, the parameters of a join in its code, the join in what follows it. |
| `rhs atoms` | 1478 | The atoms a right side reads. |
| `axes atoms` | 1503 | The atoms the axes of a tensor access hold. |
| `axis atoms` | 1506 | The atoms one axis of a tensor access holds: its index, or the start and end of its range. |
| `row unknown` | 1515 | A row operation whose number names no row of the registry: every stage after the lowering reads the row, so none of them can be right; stage 5 makes none such, so one is an internal error of the stage that made it, said at its place. |
| `part fault` | 1521 | A part of a record read or written at a place no type gives. |
| `lanes fault` | 1555 | Lanes held by what makes them (A186): an operation on lanes gives lanes of a kind of whole number, 1 to 64 of them (FR-COMP-034 point 10); lanes are made by an operation on lanes or are the value of another place; a pick writes its positions, lanes given are one word each, a read of a tensor has its three operands. |
| `loop faults` | 1573 | A loop that reads what it cannot: a step that reads a step not before it, an output of a step the loop has not, an axis the space has not; a loop with no output. |
| `out like` | 1588 | A new tensor at the element takes the axes of a tensor the loop reads of the sizes of its space; one at axes takes each size from the space. |
| `step faults` | 1593 | — |
| `place faults` | 1599 | — |
| `index sized` | 1608 | Index k of the space has a size, an atom of its own (`MLoop`), never no value. |
| `step place` | 1613 | — |
| `out place` | 1619 | — |
| `place wholly` | 1625 | — |
| `index of place` | 1631 | — |
| `twice read` | 1639 | An index of the space that a place uses for two axes of one tensor: the space says each index is the place on one axis. |
| `arg faults` | 1645 | — |
| `out faults` | 1651 | — |
| `mout faults` | 1654 | — |
| `fold faults` | 1662 | An output folds exactly when its place lacks an index of the space (06), and one number has the place of no index. |
| `indices lacked` | 1670 | The indices of a space of `rank` indices that a place does not use: those an output folds (06). |
| `last fault` | 1680 | A call whose value is given back at once is the last act, a tail call (16 R1): nothing may be written after it. |
| `bound faults` | 1715 | Places bound together (the parameters of a function or of a join): each is defined once, against the path before them and against the others. |
| `defined fault` | 1719 | The fault of a place defined when it is already defined on the path; the place nobody reads is exempt. |
| `atoms faults` | 1725 | The faults of the atoms a form reads, that is those used before they are defined or read from the place nobody reads. |
| `atom fault` | 1728 | The fault of one atom: a variable that is the place nobody reads, or one not defined yet on the path. |
| `jump fault` | 1740 | The fault of a jump to a label with no enclosing join, or with a number of values that is not the join's parameters. |
| `joined label` | 1747 | The label of a join in the table of joins in reach. |
| `m faults` | 1752 | The faults the verifier finds in a function, each said as an internal error of `stage` at the place of the declaration its function comes from. |
| `name sym` | 1757 | The symbol a function is written under: a lambda, a variant, the code of an `idem` function and a copy are of the symbol of the function they come from. |

When you change a function, change its row.

**Why a label carries the path of the decision tree (FINDINGS E441).** The tree writes the guard of an arm on every path that reaches it, so the code of a guard is lowered once for each path, and a join it makes (a choice, `and`, `or`) is written as many times. The passes after the lowering find a join by its label, so a label names one join in its function: each case of a test adds its number to the path (`branched`), a join the lowering makes takes that path in its label (`pathed`), and the verifier says a label defined twice (`labels twice`). A place may be defined on two paths (the layout gives it one slot); a label may not, since a jump must find one join. Not chosen: a guard lowered once as a join of its own, which cannot go on to the code that follows it on each path; passes that find joins by scope, four passes made to know what one label can say.

**Why `and` and `or` on truths are a choice (FR-COMP-013 point 2, FINDINGS E435).** The right operand is not evaluated when the left decides the result. Which value of the left decides is data of the operation, `left decides` in the table of scalar operations (its absorbing value: false for `and`, true for `or`); `call class` reads it for a call of two truths and the node is a choice on the left operand (`decided code`), with a join when the value goes on to code, as a match. Not chosen: a condition on the names `and` and `or` (law 4: the cases differ in data); a function of the prelude that takes the right side as a function value (a closure made at every `and`); the same on whole numbers and tensors, where the operations work on bits and every bit is one result, so both sides run.

**Why an agent is made with the mark `waits` of its step.** 06 says the mark `waits` of the step decides whether a step may run on the caller's thread. Stage 6 has the marks (`front/check/marks.ridgun`), so the rule of what a value does where it runs stays there: `step waits` joins the marks of the nodes of the step of each node that makes an agent, by `node marks`, and the lowering adds the answer as the last operand of the call (`waits given`). The runtime keeps it in the agent and reads it where a drain starts. Not chosen: the lowering computing marks of its own, a second home for the rule; and a guess by the size of the step, which the stone forbids.

## The loops over elements in M (06, loops; FR-COMP-031)

**Why.** A loop is one right side of M, `Loop MLoop`: its space, the size of each of its axes as an atom (06), the order of its axes, its steps (an element read at the axes of the space it takes, at the element, or at the place a value gives; a row of the table of scalar operations at a kind; a width taken), and its outputs, each of four forms: `Fresh` (a new tensor, written by the lowering), `Renew` (the block of a tensor read for the last time, written by stage 8; `Sole` when the build knows it has one holder), `Into` (the elements of a tensor written where they lie, with the tensors it must be made apart from, filled by stage 8), `Fold` (a number from all the elements). Every pass of M reads a loop through `loop atoms` and `loop mapped`, so none needs to know its inside; the verifier checks that each step reads only the steps before it and that a place of axes names axes of the space. `LoopsOf p` is the place of the tuple of the outputs of loops stage 8 joins. A size a type writes is a number (stage 5 has compared every size written at one letter, and checked a size known only at run where a type writes it: `Sized`, ASSUMPTIONS A187); a size no type writes is read once from the first tensor read at its letter, before the loop, into `ShapeOf q a` (`Shape (AxisSize a)`, R14); a tensor read or written at letters whose type does not write the loop's numbers is checked once before the loop (`Shape (SizesAre …)`, the one place `shapes differ` stands), and a whole tensor, read at its element, takes its count. `loop closed` makes these from the reads it noted (`lm_reads`), and each maker of a node gives them with its right side (`NodeMade`), so no size is asked inside a loop and none at all when the types say them (E502). Not chosen: three kinds of space (the axes of a tensor, every element, a region), which made two operands of sizes the types state compared at run time, and a whole tensor a second form beside a size; an entry of the runtime that compared two tensors (`tensors_alike`), which a check of each size in place replaces. Not chosen either: a loop as a function of its own (a call per element, or an inliner that must undo it), a tree of expressions in M (M is atoms and `Let`s; the steps are that, inside one element).

| Function or type | File | Line | What it does |
|---|---|---|---|
| `LoopPlace` | mir.ridgun | 274 | Where a step reads a tensor, or an output writes one: at the indices of some axes of the space, one for each axis of the tensor in its order (the first or the last axes of the space, FR-COMP-031 point 2); at the element the loop is at, the tensor having the axes of the space; at the place a value of the loop gives, the tensor taken as one row of its elements (point 10). |
| `LoopArg` | mir.ridgun | 280 | A value a step reads: that of an earlier step, by its place in the steps, or a number of the function, the same for every element. |
| `LoopStep` | mir.ridgun | 285 | A step, its value an element of its kind: an element of a tensor read; a row of the table of scalar operations (common/builtins `ScalarOp`) at a kind; a value cut or widened to another kind (`as U8`, point 13). |
| `MOut` | mir.ridgun | 291 | What an output is (06): where its result goes (`OutTo`), the indices of the space its place uses, and the operation that folds the indices of the space the place lacks, there exactly when it lacks one: the element starts at the value that leaves the operation as it is, and each place of a lacked index adds to it in the order of that index (the design session, 2026-12-20, 06 "An index the result lacks is folded"). |
| `OutTo` | mir.ridgun | 300 | Where the result of an output goes: a new tensor with the axes of its place; the block of a tensor read for the last time, written into at the element when it had one holder (`Renew`); the elements of a tensor written where they lie, made apart first when it may be one of the tensors named (`Into`); one number from all the elements (`Number`), its place of no index. |
| `LoopOut` | mir.ridgun | 303 | An output: what it is, the kind of its elements, the value it takes at each element. |
| `MLoop` | mir.ridgun | 311 | A loop (16 R10): its space, the order its axes are gone over in from the outermost (stage 8 puts innermost the one most reads step by one along), its steps, its outputs. Its value is that of its one output (a tensor, unit for a write, the number of a fold), or the tuple of them. |
| `ShapeAsk` | mir.ridgun | 259 | What a `Shape` asks of a tensor: the size of its axis a; the count of its elements; that it has the sizes given (the run stops with the message of tensors of other axes); that its axis j has the size given (`AxisIs`, the same message); that c places of axis j from place a lie inside it (`RangeWithin`, the message of an index outside). |
| `loop mapped` | mir.ridgun | 522 | A loop with each atom given to `f`. |
| `step mapped` | mir.ridgun | 525 | — |
| `loop place mapped` | mir.ridgun | 531 | — |
| `arg mapped` | mir.ridgun | 553 | — |
| `out mapped` | mir.ridgun | 558 | — |
| `mout mapped` | mir.ridgun | 561 | — |
| `out to mapped` | mir.ridgun | 564 | Where an output goes with each atom given to `f`. |
| `loop atoms` | mir.ridgun | 572 | The atoms a loop reads: the tensor of its space, the tensors its steps read, the numbers they read, the tensors its outputs write or renew, those a guard compares. |
| `shape source` | mir.ridgun | 577 | The tensor a new tensor of a loop takes its axes from: the first read at the element, or at every axis of the space in its order, which has the sizes of the space. |
| `source kept` | mir.ridgun | 580 | — |
| `step atoms` | mir.ridgun | 589 | — |
| `loop place atoms` | mir.ridgun | 595 | — |
| `arg atoms` | mir.ridgun | 607 | — |
| `out atoms` | mir.ridgun | 612 | — |
| `mout atoms` | mir.ridgun | 615 | — |
| `loop text` | mir.ridgun | 1107 | — |
| `loop step text` | mir.ridgun | 1110 | — |
| `loop place text` | mir.ridgun | 1116 | — |
| `arg text` | mir.ridgun | 1129 | — |
| `loop out text` | mir.ridgun | 1134 | — |
| `number text` | mir.ridgun | 1142 | One number of all the elements spelled by its fold; any other place of it as a place. |
| `folded text` | mir.ridgun | 1146 | The fold of an output in the printer, after its place. |
| `fold word` | mir.ridgun | 1151 | — |
| `scalar word` | mir.ridgun | 1158 | The spelling of a row of the table of scalar operations in the printer. |
| `loop faults` | mir.ridgun | 1558 | A loop that reads what it cannot: a step that reads a step not before it, an output of a step the loop has not, an axis the space has not; a loop with no output. |
| `out like` | mir.ridgun | 1573 | A new tensor at the element takes the axes of a tensor the loop reads of the sizes of its space; one at axes takes each size from the space. |
| `step faults` | mir.ridgun | 1578 | — |
| `place faults` | mir.ridgun | 1584 | — |
| `index sized` | mir.ridgun | 1593 | Index k of the space has a size, an atom of its own (`MLoop`), never no value. |
| `step place` | mir.ridgun | 1598 | The place of a step. |
| `out place` | mir.ridgun | 1604 | The place of an output. |
| `place wholly` | mir.ridgun | 1610 | Whether a place has an axis that is the whole of index k. |
| `arg faults` | mir.ridgun | 1630 | — |
| `out faults` | mir.ridgun | 1636 | — |
| `mout faults` | mir.ridgun | 1639 | The faults of the place of an output and of its fold (`fold faults`). |
| `fold faults` | mir.ridgun | 1647 | An output folds exactly when its place lacks an index of the space, and one number has the place of no index (06). |
| `indices lacked` | mir.ridgun | 1655 | The indices of a space that a place does not use: those an output folds (06). |
| `element number` | mir.ridgun | 1196 | The number of a kind of element as the runtime numbers them (core/entries.ll): 2w for a whole number of 2^w bytes, one more with a sign, 8 for `Real`, 9 for a counted value. Here, beside `MElem`, since the key of a copy made for kinds reads it as well as the layout (law 3: one numbering of kinds; it was in back/runtime/entries). |
| `width rank` | mir.ridgun | 1222 | w for 2^w bytes. |
| `kind code` | mir.ridgun | 1230 | A number of its own for each kind: the runtime's number, and 10 + k for variable k of a kind not known (16 R17). The key of a copy made for kinds and its name in the code. |
| `sign bit` | mir.ridgun | 1238 | One for a kind with a sign, else none. |
| `kind open` | mir.ridgun | 1243 | Whether an element kind is a variable of the function that holds it (16 R17). |
| `kinds left` | mir.ridgun | 1253 | Whether a function still holds a variable of an element kind, on a type or an element: `inline` does not open it, since the function it would be opened into may number its own variables alike; its copies for kinds are opened (16 R17). |
| `elem counted` | mir.ridgun | 1279 | Whether an element is held as a counted value: of a counted kind, or of a kind not known. |

**Why a product at letters is a loop, and why not otherwise (the design session's ruling of 2026-12-20, 06 "An index the result lacks is folded"; 16 R10; FINDINGS E529).** The product was one call of `tensor_contract`, which read every element through its letters at run time: 20 to 33 times the time of the compiler before for two matrices of 400 and of 800. An output now names the indices of the space its place uses, and folds by a `ReduceOp` those it lacks (`MOut OutTo LoopPlace (Maybe ReduceOp)`); so a product is a `Loop` like any element-wise expression: stage 8 joins it, gives it versions by level, and puts innermost the index most of its reads and its output step along by one (R10, the output counted as a read: `a_ik @ b_kj` goes i, k, j, its inner index the one both `b` and the result step along). The sum of each element is in the order of its folded index wherever that index stands, so the bits are the same on every target; where a loop folds Reals over two or more indices, their order is the order of the sum and the loop keeps its order (`order kept`). The new tensor starts as the zeros the runtime makes it of, the start of a sum; a fold that does not start at zero on a new tensor is refused by the layout (no lowering writes one). Not taken: a form of M for a product read by its own pass (a second kind of loop: no versions, no joining, nothing R10 orders); a quick path for two axes beside the routine (law 4). `a @ b` without letters is the same product where the types of both write their ranks: the last axis of the first with the first of the second (`ranked contraction`), one meaning and one path. The operator `@` of the runtime (`rg_x40`), which reads the ranks at run time, stays only for an operand whose type writes no rank, as the type of an `@` does (ASSUMPTIONS A192; E505/E513).

## The lowering of an element-wise expression (FR-COMP-031)

**Why.** An element-wise expression of T (`TEEach`) is one loop: its leaves (each tensor read, and each operand that is one number for all the elements) are lowered first, in the order the loop takes their atoms (`loop leaves`), then its body is read from its leaves up into steps (`loop made`): a read at letters takes the axes of the space its letters name, a read at a place takes the value of the step that gives it, a row takes the kind of its operands that go over the elements (all have one; `as` lets two kinds meet), a width is a cut. Its output is a new tensor of the kind of its value, a write at its letters or at the place a value gives (`Into`), or, given to a fold of the registry, the fold, at 64 bits for integers (point 11); a fold of a whole tensor of numbers is a loop over its elements. The space is the axes of the first read of all the letters. Not chosen: a call of the runtime per operation of the expression (a tensor made for every operation), an interpreter of the expression at run time (07 and 14 describe one; we build none, ASSUMPTIONS A154). A read whose type writes as many axes as its letters is not checked when each axis holds by the build: its type writes the number of its letter, or the space took that size from this very axis (`axis given`); before, the tensor the size was read from was checked against itself, a read of its axes and a comparison that always holds.

| Function or type | File | Line | What it does |
|---|---|---|---|
| `LoopForm` | lowering.ridgun | 1744 | What a node of the body of an element-wise expression is: a read at letters (each axis at a letter, at a letter over a range, or at an index the same at every element), a read at the place a value gives, a row of the table of scalar operations, a width, a write at letters or at a place, or a leaf, one value for all the elements. |
| `ReadAxis` | lowering.ridgun | 1749 | How a read at letters takes an axis of its tensor: at a letter, the whole of its index of the space; at a letter over a range, a part of it from the first place of the range; at an index, the same at every element. |
| `ReadAt` | lowering.ridgun | 1753 | An axis of a read once its leaves are atoms: at a letter, at a letter from place b to place c, at index b. |
| `NodeMade` | lowering.ridgun | 1158 | The right side of a node with what is asked before it: the sizes of the tensors its loop goes over and the checks of their shapes, each a `Let` of a `Shape`. |
| `LoopMade` | lowering.ridgun | 1907 | The steps of a loop made so far, in order, the atoms of the leaves not yet taken, each tensor read or written at letters with its letters and its type, and what went wrong. |
| `loop form` | lowering.ridgun | 1755 | — |
| `read axes` | lowering.ridgun | 1802 | The axes of a read at letters: some axis at a letter, each at a letter, a letter over a range, or an index that is a leaf; when one is not at a plain letter, as many as the type writes axes. Else none. |
| `axis read` | lowering.ridgun | 1811 | One axis of a read as a `ReadAxis`, when it is one. A value given at its letter (`k=e`) is the place of its axis, as the value alone. |
| `letter read` | lowering.ridgun | 1821 | An axis at a letter, over a range whose ends are leaves or over none. |
| `leaf form` | lowering.ridgun | 1827 | Whether a node is a leaf of a loop. |
| `single letter` | lowering.ridgun | 1832 | Whether an axis of a read is at a plain letter. |
| `lettered axis` | lowering.ridgun | 1837 | Whether an axis of a read goes over a letter (plainly or over a range). |
| `rank written` | lowering.ridgun | 1844 | The number of axes a type of a tensor writes, when it writes them. |
| `loop leaves` | lowering.ridgun | 1796 | The nodes lowered before the loop, in the order it takes their atoms. |
| `leaf in loop` | lowering.ridgun | 1850 | The leaf a node of a loop is itself: the tensor read or written, or the node. |
| `parts in loop` | lowering.ridgun | 1861 | The nodes of a loop under a node: the index of a gather, the ends of the ranges and the indices of a read, the operands of an operation, what a width cuts, the places and the value of a write. |
| `read leaves` | lowering.ridgun | 1871 | The ends of a range of a read and its index, lowered before the loop. |
| `call parts` | lowering.ridgun | 1878 | The operands of a call: a fold that is a loop takes the leaves of its body, or its tensor. |
| `loop fold` | lowering.ridgun | 1886 | A call of a fold of the registry on an element-wise expression, or on a whole tensor of numbers. |
| `loops over` | lowering.ridgun | 1892 | — |
| `raw element` | lowering.ridgun | 1898 | Whether an element is a number the loop reads as it lies: a word of its width, or a Real. |
| `loop started` | lowering.ridgun | 1909 | — |
| `bound asked` | lowering.ridgun | 1915 | The count of the elements of tensor x of type t, which bounds a place a value of the next step of the loop gives (or of its write, after the last step): read before the loop when the type does not write it. |
| `each loop` | lowering.ridgun | 1920 | An element-wise expression: a write, or a new tensor of its elements. |
| `made loop` | lowering.ridgun | 1929 | — |
| `write loop` | lowering.ridgun | 1934 | A write at the letters of the space (point 16) or at the place a value gives (point 14). |
| `fold loop` | lowering.ridgun | 1947 | A fold: of the body of an element-wise expression, or of every element of a tensor. Its number is an Int at 64 bits, or a Real (point 11). |
| `accumulated` | lowering.ridgun | 1955 | — |
| `loop closed` | lowering.ridgun | 1970 | The loop at place q, once its steps are read: over its letters, in the order written until stage 8 orders them. The size of a letter is the count of a range it is read over, else the size a type writes, else that of the first tensor read at it. A letter read over two ranges of other atoms is refused. A read at plain letters whose type does not write each size is checked to have the sizes of the space; a read with a range or an index has each range and index checked inside its axis and each plain axis checked of the size of its letter. |
| `letter sized` | lowering.ridgun | 1986 | The size of letter l, at place a of the letters: the count of a range it is read over (its end less its start), a number a type writes, or the size of the axis of the first tensor read at it plainly, read before the loop. |
| `ranges of` | lowering.ridgun | 1994 | The ranges letter l is read over, each once. |
| `range read` | lowering.ridgun | 1997 | The ranges of one read at letter l. |
| `range at` | lowering.ridgun | 2000 | The range of one axis at letter l. |
| `range kept` | lowering.ridgun | 2005 | A range added once. |
| `letter unread` | lowering.ridgun | 2011 | A letter no tensor is read at has no size. |
| `letter axis` | lowering.ridgun | 2016 | The axis of a read at letter l plainly, the whole of its index. |
| `written at` | lowering.ridgun | 2023 | The size a read's type writes at letter l. |
| `first at` | lowering.ridgun | 2032 | The first tensor read at letter l, with the axis it is read at there. |
| `reads once` | lowering.ridgun | 2046 | Each tensor read at its letters once. |
| `read kept` | lowering.ridgun | 2049 | — |
| `read same` | lowering.ridgun | 2054 | — |
| `read checked` | lowering.ridgun | 2072 | The checks of read j: at plain letters, none when its type writes the sizes and each holds by the build, else the sizes of the space; with a range or an index, each axis (`axis checked`). |
| `letters alone` | lowering.ridgun | 2058 | The letters of a read each of whose axes is at a plain letter. |
| `alone kept` | lowering.ridgun | 2061 | — |
| `axis checked` | lowering.ridgun | 2079 | Axis k of a read with a range or an index: at a plain letter, of the size of the letter unless it holds by the build (`AxisIs`); over a range, its count of places from its start inside the axis (`RangeWithin`); at an index, that place inside the axis. |
| `axis given` | lowering.ridgun | 2090 | Axis k of tensor a, read at letter r: its type writes the number the space has there, or the space took that size from this axis. |
| `loop made` | lowering.ridgun | 2098 | The value a node of a body gives at each element: a step, or the atom of a leaf. |
| `read made` | lowering.ridgun | 2108 | A read at letters: its axes with the atoms of their leaves, read at the place each gives (`read place`). |
| `axis taken` | lowering.ridgun | 2114 | An axis of a read with the atoms of its leaves, one value for every element. |
| `read place` | lowering.ridgun | 2128 | The place of a read on one axis: the whole of the index of its letter, a part of it from the start of its range, or its index. |
| `gather made` | lowering.ridgun | 2134 | — |
| `op made` | lowering.ridgun | 2141 | A row at the kind of its operands that go over the elements (all have one, point 13). |
| `arg made` | lowering.ridgun | 2147 | — |
| `operand kind` | lowering.ridgun | 2151 | — |
| `cut made` | lowering.ridgun | 2156 | — |
| `atom taken` | lowering.ridgun | 2160 | — |
| `step pushed` | lowering.ridgun | 2165 | — |
| `loop fault` | lowering.ridgun | 2168 | — |
| `letters noted` | lowering.ridgun | 2172 | A tensor read or written at letters, with its letters and its type. |
| `reads noted` | lowering.ridgun | 2175 | A tensor read at axes, with its axes and its type. |
| `letters placed` | lowering.ridgun | 2180 | The place of a tensor read or written at its letters: each axis the whole of the index of its letter. |

**Why a read over a range or at an index is a read of the loop (the design session's ruling of 2026-12-20, E472).** `m_(0..2, j) * 2` and `m_(i, 2) + 1` read m at a part of an axis and at one index: the place of the read says it, axis by axis (`ReadAxis`, then `PartFrom` and `FixedAt`), and the loop is one loop, as a read at plain letters is. Before, such a read was a leaf: a value made before the loop. The letter of a range takes the count of the range as its size (a range is a part even when it starts at 0; no rule makes it whole), and the checks before the loop are the region's (16 R16): the range and the index inside their axes, a plain axis of the size of its letter. A new tensor of such a loop is at every axis whole, its sizes those of the space, so it needs no tensor of its sizes (`out like`, layout `sized words`). The verifier asks each index of the space to have a size: an axis that is its whole, or its count (`index sized`), never a size made up.

**Why one rule for every map of a tensor.** `m_ij map f` (a new tensor) and `map f in m_ij` (the tensor itself) are one map: the row of each says, in its `Mapping` (common/builtins), whether it runs on threads, whether its results go into a new tensor, and the place of its function and of its collection among its operands; `mapped region` reads the collection at that place, `written back` gives where the results go (`NewBack` of the element kind of the value of the call, or the tensor itself, by the type of the function), and both are one `TensorMap` of M and one entry of the runtime (`tensor_map`, whose sixth word says where the results go). The rows `_ map _` take a list or a tensor by their types, so `xs map f` of a list is the call of its row as before (FR-COMP-010 point 3, the owner's decision of 2026-12-18; FR-COMP-014 point 1). A map of a tensor calls its function, a value, at each element, so it is a call of the runtime and not a loop; the block of a tensor read for the last time is renewed only by the rule of loops (16 R13), which a map does not reach: it makes its new tensor. Not chosen: a row `map _ _` with the function first (two readings of the same words, FINDINGS E331), a walk of its own for the new tensor (two rules for one map), a rule of reuse of its own for the map.

**Why the value of a left side with letters is a product or one loop (FR-COMP-010 point 2, FINDINGS E373, E374).** `TEIndexed rs x` gives x with its axes in the order of the letters rs. When x is a product with letters, the runtime makes it in that order at once: the letters of the result follow `>` in the text it reads. When x is read at letters in another order, one loop reads it at each element and writes a new tensor whose axes are those of rs (`Fresh (AtAxes …)`, each size set from the space); stage 8 joins that loop to the loop that made x, and keeps the loops that read the new tensor apart (`fresh away`). Same order: x as it is. Not chosen: a runtime entry that transposes (a second path beside the loop, law 7); an order kept in the tensor and read later (every reader would have to know it).

**Why fold is a map of a tensor (FR-COMP-010 point 3, FINDINGS E376).** The owner's rule reads the collection of map, `||map` and fold by one rule with the operator as data: `Mapping` says what is made of the results (`IntoNew`, `WhereRead`, `FoldedFrom k`). A fold of a tensor is `TensorMap` with `FoldBack`, its first value an atom, and the runtime reads the steps as the map does (`rg_along_steps`), then folds them in order. Not chosen: a fold row of its own beside the map (a twin of the reading of the collection).

## Groups lowered as lanes (FR-COMP-034 points 2, 10, 11; ASSUMPTIONS A186, A188; FINDINGS E501)

**Why.** A row of groups (`ByLanes`, common/builtins: a pick, a conversion of widths, a group written with its numbers, an instruction) gives a value of M of type `Lanes`, the element and the number of lanes its type writes (`group lanes`); each operand that is a group is read as lanes once (`lanes read at`: a tensor read whole into lanes, `LanesRead` at row 0; lanes already made are used as they are), and the row is one right side `OnLanes` (`lanes op of`, `lane atoms`). A row of a table, `keys_(r,)`, is the same read at row `r` (`row read`, `table row read`), not a copy. A small loop over one group (an element-wise expression whose space is the lanes of a group) is made into one operation on lanes by the optimiser (middle/opt/loops, `laned program`), so `a_i xor b_i` on two groups is one `LanesEach SXor`. A look-up `t_(s_i)` is bounded by the count of the table (`bound asked`: `AtValue x c`, `c` a number when the type writes every size, else the count read once before the loop into a place `CountOf`, so the loop asks nothing of the runtime at an element). A group becomes a tensor only where it is stored, returned or handed to a call (`lanes delivered`, `MadeLanes`). Stage 5 refuses a group whose size the type does not write (A188), so every group has its number of lanes at the build. Not chosen: the tensor an instruction writes made at step 1 of the node and renewed (`into first`, A184: a block for each instruction, a copy for each conversion; E501 measured 89 ns of conversions and 265 ns of row copies in a round of 10 ns); groups as lanes only inside variants (the design session widened A186: the portable definition holds its groups as lanes too, so it is not a second, slower form of the same code).

**Why a row written with a group stores its lanes (ASSUMPTIONS A186; FINDINGS E501).** A row of a table read as a group is read as lanes at its offset (`row read`); a row written with one, `out_(at,) = ctr block ...` in the loop of AES, was the tensor made of the lanes handed to the runtime with a block of its places each row. The place of a row is the same fact both ways, so `group row write` is the mirror of `row read`: of a table of two axes whose rows are as many elements as the group, written at one index and kept along the other, the lanes of the group are read (`LanesRead` of the value, which the identities take from the lanes the value was made of) and stored as that row (`LanesWritten`: a tensor, the row, the count of rows written by the type or read once, the group; it gives unit and acts on its tensor), the row checked below the count. Not chosen: an identity of stage 8 on `TensorWrite` (it would read the count of rows again, which the type gives here); a row written element by element (four stores where one holds).

**Why an operation takes and gives its groups as lanes (ASSUMPTIONS A189; FINDINGS E501).** The groups handed between `arch` functions as blocks were most of the time left in SHA-256 and AES after groups became lanes inside a function. How a value crosses a call of an operation is `Crossing`, read from the signature of the `arch` function (`operation sig`), so its portable definition, every variant and every call of it read one fact: `taken as` gives a parameter that is a group (`group held`: one written size, 1 to `group most`, whole numbers) `AsLanes`, any other `AsHeld`; `given as` gives a result that is a group `AsLanes`, a tuple of two or more groups of one kind of lane `AsJoined` (their lanes joined in order, one result of lanes), any other `AsHeld`. A tuple of groups of different kinds stays a block: one result has one kind of lane, and a second form for it would be a second path (law 7). The callee (`lower unit`, operations only): a group it takes is the parameter `LanesIn p` of type lanes, and the body starts with the tensor made of those lanes at the place the body reads (`lanes taken`); what it gives back is read as lanes at each return (`returns as lanes`, before `tails written`): a tuple taken apart into parts, each read as lanes, then joined (`tuple lanes read`, `lanes joined`); a call in the last place stays one when its callee gives back the same crossing, else its value is returned so. The caller (`delivered`, a call of an operation with every parameter): each group handed is read as lanes first (`handed before`), and what comes back is made a tensor of the lanes, the parts of a joined result picked from them (`fitted call`, `back made`, `parts picked`); in the last place of an operation that gives back the same crossing it is a tail call (`operation delivered`). Inside both a group is a tensor made of lanes, which the optimiser reads back as the lanes (`lanes made`) and drops where nothing else reads it: a group stays a block only where it is stored in another value, where a place of it is written, or where it is handed to a function that is no operation. Not widened to every function: a tensor handed to a function that is no operation is written through (FR-COMP-011 point 3, R5). An operation given as a function value has the second entry of 16 R8: `valued name` names `ValueOf`, whose code (`value units`, middle/lower/compose `lowered fn`) takes blocks, calls the operation by `fitted call` and gives back a block; `is reached` drops it where no value names it. Not chosen: blocks across every call (the time measured), lanes for every function (R5 breaks), a name or a list of operations (law 4: the fact is that the symbol is an `arch` function).


