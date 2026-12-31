# middle/lower: function reference

Stage 7 (design 06, 13): T to M. Every expression to atoms and `Let`s, every choice to a decision tree (Maranget 2008) over the parts of its values, every value with its holder kind (`MType`), the verifier of M and its printer. `compose` is the wiring.

## `lib/middle/lower/compose.ridgun` (86 lines)

| Function or type | Line | What it does |
|---|---|---|
| `lower program` | 33 | — |
| `lowered fn` | 47 | Every function of M one function of T gives: its units, the wrapper of an `idem` function, and the function values its nodes make. `told`: what its calls of the runtime library are told besides their operands. |
| `idem wrappers` | 58 | An `idem` function has its wrapper beside its code (FR-COMP-035). |
| `lower unit` | 64 | A function, a lambda or a line of a group as a function of M (13). |
| `unit code` | 71 | The code of a unit, its result given back; a pattern among its parameters is taken apart before it. |
| `lower node` | 80 | The code of a step holds that of what follows it, so each is given the rest: where its value goes, as code or as a place. |
| `line given back` | 89 | The line whose value node e only names, in the place of the node: where some way to it may have computed the line, what it holds is given where it did, and where it did not the line is computed, there the last thing the function does. |
| `node lowered` | 93 | A node, the names it reads itself known. |
| `node formed` | 96 | — |
| `value lowered` | 115 | A value of parts: they run in order, then what the value asks of its atoms, each step given what the one before it left: a tuple of leaves opened, the rest of a variadic call made a list, a default put in front, what goes to another agent copied, whether a call may wait, the rest of a library call made a tuple, the parts of a record that stay read before any is let go. `packed` counts what `opened` left, `defaulted` puts in front of what `packed` left, and `library tupled` takes in the word `waits given` added; the others ask nothing of the one before. |
| `parts in order` | 123 | The parts in the order they run, each handed the rest; then the rest of all. |
| `bound by` | 128 | Where the value of node n goes that pattern p takes before the code `rest`. |
| `pattern bound` | 132 | A name is the local from here on, `_` is nothing, and any other pattern takes the value apart. |
| `taken apart` | 141 | Values taken apart by one pattern each: one arm, so the code after it is written once, in the join the tree jumps to with the locals the patterns bind. |
| `lines computed` | 151 | The lines bs before node n, and then the code after them, which knows them computed. They go in layers, in order: a layer of one line is that line; the lines of a larger one are lambdas given to one call of the runtime, whose tuple of results their patterns take. |
| `group lowered` | 157 | A group and then what follows it: one line, bound by its pattern, or several, handed to the library together. |
| `quota code` | 164 | A quota: entered with its setting, its body bound, left with the setting and the body's value; the call that leaves gives the quota's value (06, `Scope`). |
| `lower match` | 169 | The arms of a choice go with their result and the `mut` locals any arm sets to one way out. |
| `decided code` | 174 | The left operand v of an operation it may decide alone, `z` the value that decides: v is the value when it is z, else the right operand b is. |
| `decided arms` | 178 | The two ways: the value that decides goes on as it is, any other gives way to the right operand. |
| `with values` | 182 | The arms, and before them the values as one tuple where a pattern names them all. |
| `arm joins` | 187 | Each arm's code is a join whose parameters are the locals its patterns bind; the decision tree jumps to it, from each way to take the arm, with the atoms that hold them there. |
| `arm join` | 194 | Arm j as a join on the way to `inner`, the code that jumps to it. |
| `tree code` | 203 | The label each row jumps to is given (`labels`): the join of its arm in a choice, or the one join after a pattern. The tree writes the guard of an arm on every path that reaches it (Maranget 2008), so the code of a guard is lowered once for each path, and each case of a test adds its number to the path (`branched`): the joins of that code take the path in their labels (`pathed`), and a label is defined once in its function, as the verifier asks. The path comes from above, so the tree is no fold of its parts: the second knot. |
| `other emitted` | 215 | The rest of a choice, where the tree has one. |
| `case of` | 220 | Case i of a test: the parts its head has are read, then its own tree, on a path of its own. |
| `guarded` | 230 | A row of an arm with a condition: the condition, read with the locals bound, decides between the arm and the rows below. The condition of an arm with several ways may be asked again below, for another of them: the rows below are then a join before the condition, on a path of their own, and the places the condition binds are those of its way (`places of way`), so each is bound once on every path. |
| `condition asked` | 242 | The condition of row j: when it holds the arm is taken, else `other` goes on. |

## `lib/middle/lower/lowering.ridgun` (3152 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `Goes` | 50 | Where the value of a node goes: returned, given to a join with the `mut` locals it carries, or handed to the code that follows, with the locals as they stand there. |
| `JoinAt` | 53 | A join of node n, as the code that goes to it is told: its label on the path that leads to the node, and that path; the locals it takes besides a value (those the patterns of an arm bind, the `mut` ones some way sets); and the `\|\|` lines its code may read that are not computed before the node. A way to the join computes those it needs: the join is written once for each set of them the ways come with (`joins written`), so its code reads the ones computed and computes any other where it needs it. |
| `JoinDue` | 56 | A join to be written: its parameters, and its code, given what is known on every way to it. |
| type `NodeForm` | 59 | What a node is, for its lowering (13 §2). |
| `LineOwn` | 73 | A `\|\|` line that is a function of its own, with the lines it reads. |
| type `CodeUnit` | 78 | A function, a lambda or a `//` line to lower: its name, its node, its parameters, the patterns its parameters are taken apart by (a lambda's), its code and the type of its result. |
| `sources told` | 83 | The files that hold a call told its place, each as a diagnostic names it. Only those are read for where their lines start: a program that waits for no reply reads none. |
| `told here` | 90 | The file of a node that names a row whose function of the library is told the place of the call. |
| `file asked` | 97 | The file of node e, a call of row s, when the library function that carries the row is told its place. |
| `variant places` | 105 | The variants of an `arch` function, in the order written: the place of its clauses, its processor and the number of groups it takes at once. A variant whose word names no processor is refused by the check (front/check/processors), and no program the check refuses is lowered. |
| `variant placed` | 110 | — |
| `is idem` | 115 | — |
| `units of` | 123 | A function, each variant of it for a processor, each lambda inside it, and each `//` line that runs with others. The clauses of a variant are those written inside its clause's place; the portable function is the clauses inside none (FR-COMP-034). |
| `variant span` | 134 | — |
| `variant unit` | 137 | The unit of one variant of a function, made of the clauses written inside the place of that variant. |
| `clauses kept` | 143 | The body of a function with only the clauses kept; a body that is no choice of clauses is itself. |
| `local typed` | 152 | A place of a function with how it is held. | 1.1.68.167 |
| `captured local` | 157 | A value a function value takes from around it: it lies in the function value, which holds every value of a type of its own way or of a variable as a value (03 §7). | 1.1.68.167 |
| `lines beside others` | 162 | The lines with a place they share with others. Which of them run together there is known where they are lowered, since some may be computed by then; the function of one that runs with none is reached by nobody, and is not built. |
| `as lambda` | 168 | The units a node makes when it is a lambda or a parallel group: the lambda itself, or each line of every layer that has more than one line. |
| `function name` | 180 | The code of a function is under its own name, or under the name of its code when it is `idem` and its wrapper takes the name. |
| `idem wrapper` | 187 | The wrapper of an `idem` function (FR-COMP-035): the result these arguments had, or the code run and its result kept. The runtime keeps the results of a function under its code, which the function value given last names: two copies of one function for two kinds of elements keep theirs apart (16 R17). |
| `line unit` | 204 | The unit of one line of a parallel group, a lambda with no parameters that takes the locals it reads from around. |
| `line gave` | 213 | What a line gave, as one value, and how that is held. |
| `line held as` | 216 | — |
| `line takes` | 220 | What the value of a line takes from around it: the locals no line of its own code gives, and the lines that give the others. |
| `is among locals` | 227 | — |
| `LentTo` | 233 | What a group is lent: a local its lines take from around them, or the value of a line computed before that one of them reads. |
| `GroupPlan` | 237 | A group as its room holds it: its lines, in an order in which each comes after those it reads, with the number of each; what they are lent, with the place of each among it; the numbers of the lines each reads; and the lines another one reads. |
| `GivenFrom` | 247 | Where a line finds a value it is given: among those lent, or what a line of the group gave. |
| `group plan` | 249 | — |
| `lent placed` | 260 | — |
| `line numbered` | 266 | The line of a number. |
| `line finds` | 270 | Where each parameter of a line lies, in their order (`line unit`). |
| `line found` | 276 | — |
| `lent held as` | 281 | — |
| `group room` | 287 | The place of the room of a group whose first line this is. |
| `room deed` | 291 | A deed done with a room, and one that gives nothing. |
| `room told` | 294 | — |
| `group name` | 297 | — |
| `groups named` | 301 | The groups the functions made of one name, each once. |
| `group given` | 305 | — |
| `group function` | 312 | The function another thread does one line of a group by: given the word of the room and the number of the line, it reads out of the room what the line is given, calls it by its name and puts there what it gave. The first line is never another's. |
| `line by number` | 324 | — |
| `given read` | 336 | What a line is given, read out of the room. |
| `statements put` | 343 | — |
| `LineGroup` | 350 | The lines of a point are computed by their data and not by the order written: a line waits for those whose locals it reads and for no other (FR-COMP-003 point 3; 06, *A line waits for the lines it reads*). What each reads is what stage 6 found (`lpl_reads`). One line, which runs where it is; or several, which one call of the library runs, each as soon as those it reads have ended. |
| `LineGraph` | 353 | The lines of a point that a line of it reads, and those that read it, by their numbers. |
| `LineStretch` | 356 | A line beside which no other of its point can run, or lines some of which can run beside others, the last first. |
| `line graph` | 358 | — |
| `lines grouped` | 370 | The lines in the order they are computed, in groups. Those whose work is known are the light ones, and the others lie in stretches, one after another (`line stretches`). A light line is computed where it stands, in the gap between two stretches that what it reads and who reads it leave it, the first there is (16 R15, R18; middle/lower/weighing); with no gap, it goes in the stretch with the rest. When those of a gap are together worth an offer they go with the stretch after it, or before it when it is the last; with no stretch they are the group. Each line has its seat found once. |
| `seat grouped` | 385 | The lines of one seat, in groups: of a gap whose work is worth no offer, each where it stands; else what of them can run beside others is one group. |
| `stretch group` | 392 | — |
| `lines ordered` | 398 | The lines of a point, each after those it reads: by depth, and those of one depth in the order given. |
| `is gap` | 406 | The stretches have the even numbers from 2 on, in their order, and the gap before each the odd one before it; the last gap is the one after the last stretch. |
| `line seats` | 411 | The seat of each line: a line of a stretch has that of the stretch. A light one comes after the last stretch with a line it reads, itself or through others, and before the first with one that reads it: where a gap lies between, it is there; where the two are one stretch, in that. |
| `stretch seated` | 418 | — |
| `seat found` | 424 | The seat of line k in the table: its own, or the one `pick` takes among those of the lines it waits for, from `none` on. |
| `seat between` | 431 | — |
| `gap worked` | 437 | The work of the light lines of each gap, with that of line k, when it is in one. |
| `gap offered` | 442 | — |
| `line seated` | 446 | The table of the lines of each seat with line b, those of a gap worth an offer with a stretch beside it. |
| `seat taken` | 449 | — |
| `line stretches` | 460 | The lines of a set, among lines each after those it reads, cut at each that no other of the set can run beside. The depth of a line is that of the deepest it reads, and one more for each of the set; its height, the same among those that read it. One of the set at a depth above that of the only one there reads it, through others or not; so with the heights. So a line alone at its depth and at its height has beside it those that are neither deeper nor higher, and stands alone when there is none; it lies then after all it reads and before all that read it, in any such order. |
| `level noted` | 471 | — |
| `level of` | 475 | How many lines are at the level of line k and past it. |
| `stands alone` | 479 | Whether a line has none beside it, by how many are at its depth and past it, and the same of its height. |
| `stretch grown` | 483 | — |
| `levels in` | 489 | The level of each line in a table of what it waits for, the lines given each after those: that of the highest it waits for, and one more when that one is of the set. |
| `level put` | 492 | — |
| `level over` | 497 | — |
| `levels past` | 504 | How many of some lines each level has, and how many are at the levels past it. |
| `level counted` | 510 | — |
| `line asked` | 515 | A line whose pattern takes nothing gives `()`: its value is asked by nobody, so it is lowered as one left where it is made (`KLeft`), whether the line runs alone or in a group, whose list then holds nothing of it. | 1.1.68.173 |
| `depth of` | 523 | The depth of line j, and of every line it reads, put in the table once each; `path` holds the lines whose depth is being found. |
| `depth under` | 533 | One more than the depth of line i; a line still on the path, whose depth is being found, adds nothing. |
| `deeper of` | 538 | The depths table with the depth of a line found, unless that line is being found already, which is a cycle and counts as no deeper. |
| `local as place` | 543 | The place of a local, the one named by its number. |
| `params of lambda` | 547 | The parameter j of a lambda: the local its pattern names, or a place of its own taken apart. |
| `param place` | 551 | The place of a parameter of a lambda: the local its pattern names, or a step of the node when the pattern takes the value apart. |
| `taken from around` | 558 | The locals a lambda reads that it does not bind: read in its body, bound outside it, in the order of their numbers. |
| `pair key` | 564 | The key of a pair of key and flag. |
| `read local` | 568 | The local a node reads or sets, as a list of zero or one number. |
| `bound inside` | 576 | The locals a node binds: those of its patterns and the one of a mutable let. |
| `unit operation` | 582 | Whether a unit is an operation: the portable definition or a variant of an `arch` function (FR-COMP-034 point 11). A lambda, a step or a copy made of one is not. |
| `is arch` | 610 | — |
| `taken as` | 617 | How a parameter of type t crosses: a group as its lanes, any other as it is held. |
| `given as` | 623 | How a result of type t crosses: a group as its lanes, a tuple of groups of one kind joined. |
| `parts crossing` | 629 | — |
| `lanes of kind` | 634 | — |
| `lanes counted` | 639 | — |
| `lanes sum` | 645 | — |
| `operation sig` | 650 | The signature of an `arch` function written in the source, which its operations and the calls of it cross by. |
| `unit back` | 656 | What a unit gives back: an operation by the result of its signature, any other as it is held. |
| `back held` | 661 | The type of what a unit gives back: lanes, joined lanes, or the value as it is held. |
| `param taken` | 668 | How parameter j of a unit crosses: of an operation by its signature, of any other as it is held. |
| `unit param` | 675 | Parameter j of a unit: a group an operation takes is given as its lanes (`LanesIn`). |
| `lanes taken` | 684 | The body of an operation with each group it is given made a tensor of its lanes first, at the place the body reads; the optimiser reads the lanes in place of the tensor read back as lanes and drops a tensor nothing reads, so a group stays a tensor only where it is stored, written or handed to a function that is no operation. |
| `param tensor` | 687 | — |
| `returns as lanes` | 695 | The returns of a unit that gives back groups: what it returns read as lanes, the parts of a tuple joined; a call in the last place stays one when its callee gives back the same, else its value is returned so. |
| `callee back` | 704 | What a callee gives back: an operation by the result of its signature, any other as it is held. |
| `sym back` | 710 | — |  |
| `returned lanes` | 715 | — |
| `tuple lanes read` | 722 | Part j and those after it of the tuple a of k parts, each read as its lanes. |
| `lanes joined` | 730 | The lanes of the parts at place q joined into one group, those of each part after those before. |
| `joins of` | 735 | — |
| `all parts place` | 742 | The place of the lanes of all the parts joined. |
| `operation of` | 746 | The signature of the operation s called with every parameter it takes. |
| `operation delivered` | 754 | A call of an operation: in the last place, one that gives back as its caller does is a tail call with its groups handed as lanes; any other is called so and what it gives back is the value of the node. |
| `fitted call` | 766 | A call of an operation of signature g whose value is at place q: each group it takes handed as its lanes; `rest` given the right side of the value: what the call gives back, its groups each made a tensor of its lanes, those of several picked from the lanes joined. |
| `back made` | 769 | — |
| `handed before` | 779 | The groups a call of signature g takes, each read as its lanes at place `Handed q j` before the call; `call` is given the atoms the call hands. |
| `handed let` | 785 | — |
| `handed atom` | 790 | — |
| `parts picked` | 797 | Part j and those after it of the lanes joined at w, from lane `off`: its lanes picked, then the tensor made of them. |
| `name for types` | 808 | The name of function m of the source where the types `is` stand for the variables of its signature (05, the instance of a call): for each whose values a tensor holds as numbers, that kind; for a variable of the function that calls it, that variable (16 R17); for any other, the way its values lie; and whether they are free of reals. |  |
| `kind for type` | 813 | — |  |
| `kind of values` | 818 | What a type stands for in a copy: the kind of an element of a tensor when it is one, else the way its values lie. |
| `valued name` | 826 | The name a function value of s calls: of an operation that crosses a call as lanes, its code for a function value (`ValueOf`, 16 R8), which takes and gives blocks; else the function. |
| `crosses lanes` | 831 | — |
| `value units` | 837 | The code of an operation reached as a function value (16 R8): its parameters and its result held as a function value holds them, blocks, and the call of the operation with their lanes, whose value it gives back. |
| `value param` | 848 | — |
| `held params` | 851 | The table that gives each local parameter its own place as the atom that holds it. |
| `held param` | 855 | Adds a parameter to the table of held atoms; only a parameter that is a local has an atom of its own. |
| `binds no code` | 876 | A pattern that is a name, or takes anything: the parameter of a lambda it stands for is the local it names already, so nothing is taken apart. |
| `takes nothing` | 882 | — | 1.1.68.167 |
| `opened` | 889 | A tuple opened into arguments (`Spread`) gives its parts in its place. `acc` holds the atoms the last first. |
| `packed` | 901 | The operands a call gives the last parameter of a function of the source that takes any number of them (`Int...`) are one list, made before the call; a row of the registry takes them each. |
| `defaulted` | 913 | A tensor of counted elements made with no value given: its elements start with the default value of their type (docs/lang/spec.md "Initial values"), made first and given as the value of a tensor filled; a type with no default value is the internal error of the lowering at that step. |
| `waits given` | 926 | An agent made: one more operand, last, says whether its step may wait (stage 6, `step waits`), which decides whether the step may run on the thread that sends to it. |
| `library chosen` | 934 | The call of the library that fits a call of a row: as many operands as it takes (more with `lc_rest`), a first operand of its kind. One fits, or none and the row's entry carries the call. |
| `library fits` | 939 | Whether a library call fits a call of a row of these operand types. |
| `operands suit` | 942 | — | 1.1.68.167 |
| `named type` | 948 | Whether a type is the type of the prelude of the given name. |
| `fun type` | 955 | Whether a type is a function type. |
| `library rhs` | 961 | The call of the function of the prelude the library call names. |
| `library made` | 968 | The one way the lowering reads the function of the prelude a library call names: what `made` makes of it, or, when the prelude has none, the internal error of the lowering that names the function and its operands, its text made from the `LibraryCall` itself. Why one function: the name of a library function was written again in the text of each place that read it (law 3). |
| `operands together` | 975 | The types of the operands as the function of a library call takes them: those from its last on are one tuple when it takes any number (`library tupled`). | 1.1.68.167 |
| `name for operands` | 982 | The name of a function of the prelude called on operands of the types ts: the kind of each variable of its signature is that of the type that stands in its place in an operand. | 1.1.68.167 |
| `variables standing` | 991 | The type that stands for each variable of a signature called on operands of the types ts, in the order of the variables. |
| `driver types` | 999 | The types of the operands of the driver of a walk: those the signature of the walk writes for its last parameter, with the types its other operands, of the types ts, give the variables. None when the prelude has no such walk, which the call of the walk says (`library made`). |
| `standing at` | 1010 | — |
| `stood for` | 1018 | The type that stands for each variable of a type of a signature in a type written for it. An agent is a value of a type of the library, which names what the agent takes, gives and keeps in an order of its own (`agent types`). | 1.1.68.167 |
| `library args` | 1030 | The arguments of the type of the library whose values type b of arguments ys has; none for a type that is no agent. | 1.1.68.167 |
| `agent part` | 1035 | — | 1.1.68.167 |
| `all standing` | 1041 | — | 1.1.68.167 |
| `first standing` | 1044 | — | 1.1.68.167 |
| `unlowered at` | 1052 | An internal error of the lowering at a node, its node in the text, then the rest as it is; the verifier of M says it at the build. It binds `Unread`, a place no statement reads. Why not a step of the node: `-1` was a sentinel in a field (01 §9), and the statement binds nothing that could be read. |
| `library tupled` | 1057 | A call of a row the library carries with `lc_rest`: the operands from the last its function takes on are one value, the tuple of several (the one operand stays as it is). |
| `row of call` | 1071 | The registry row a symbol is the body of, if any. |
| `crossed` | 1083 | The operands a row sends to another agent by value are copied before the call of the program, in their mutable parts as their type says (`crossing way`), by one call of the runtime (`value_copied`); none in the runtime library (`lowers library`). |
| `copied in` | 1095 | Each operand that crosses, copied by its type before the call; the others as they are. |
| `crossing way` | 1106 | What the copy of a value that crosses copies, by its type (ADR-0041 point 3): its tensors, when it may hold one; else nothing. A list is made again only where an item of it is (`value_copied`). |
| `lowers library` | 1118 | Whether the function lowered is of the runtime library (`of library`, by the section it is declared in). The protocol of agents moves the state, the mail and the reply through its own queues (06, Agents): those are moves, not crossings. What enters an agent is copied at the call of the program, by its type there, and what leaves one where the library says (`pra crossed`). |
| `row does` | 1122 | What a call of a row does; a call of a function of the program is no row. |
| `fills copies` | 1132 | A tensor whose elements are each a copy of one value: filled with a value of a mutable type (FR-COMP-037, "A tensor filled from a mutable value"). |
| `zeros held` | 1143 | The type of a tensor of zeros whose elements are values with holders. |
| `default of` | 1152 | The default value of a type: of its row, or an empty list. |
| `default type` | 1159 | — |
| `kept read` | 1163 | A record made again with some fields given reads the parts it keeps first. |
| `kept part` | 1174 | Part j of the record kept, read before it is made again, into a place of the update at node n. |
| `field type` | 1180 | The type a field holds, as its signature says. |
| `line place` | 1187 | The place of the value of a line, computed where it stands. |
| `quota left` | 1194 | The value of a quota left: the value of its body; for a kind whose value is made of two constructors (`scope wraps`), the first around the value of the body when the runtime finds the quota kept, else the second. The runtime says whether it was kept, and the program makes the value, of its own type. |
| `quota choice` | 1204 | — |
| `goes with` | 1211 | An atom given where a node goes that is no code to make once: back, or to a join. |
| `ctor named` | 1220 | The constructor of a type of that name. |
| `decl named` | 1227 | — |
| `deliver` | 1234 | The node's value made by its right-hand side, then given where it goes. In the last position a call is a tail call. |
| `delivered` | 1253 | A node's value from its atoms. A function value is given as many arguments as its type has parameters, so its code takes them all (07, layout): fewer make the function value of the node (`partial unit`), which takes the function and what was given and applies them with the rest; more apply the function to as many as its type takes, then its result to the rest. A type with no parameter is applied to the one value of unit: it is given none. |
| `left on` | 1259 | The code that follows a node whose value nothing takes; none for a value something takes. | 1.1.68.167 |
| `left call` | 1267 | The call of the runtime library that does what node e does and gives nothing, for a row that has one (`lc_left`). | 1.1.68.167 |
| `left of row` | 1274 | — | 1.1.68.167 |
| `own value` | 1283 | A reply read in its place, which keeps it: a value of its own in its mutable parts, by its type (ADR-0041 point 3). The runtime library moves what it reads (`lowers library`). | 1.1.68.167 |
| `reads reply place` | 1291 | — | 1.1.68.167 |
| `reads place row` | 1297 | — | 1.1.68.167 |
| `value delivered` | 1302 | — | 1.1.68.167 |
| type `NodeMade` | 1314 | What a node makes: what is asked of the shapes of its tensors before it, each a place, its type and its right side (the sizes of a loop the build does not know, and the checks of tensors whose sizes it does not know), then its own right side. |
| `bare` | 1316 | — |
| `made delivered` | 1319 | — |
| `group delivered` | 1324 | A row on groups: on their lanes when the group it gives and those it takes are held as lanes; else on the tensors they are (06, *No size of a group and no element of it is refused*). |
| `is lanes` | 1332 | — |
| `group in memory` | 1341 | A row on groups past what the registers hold. A group written is the tensor of its items, each cut to the element. A pick is the tensor of the elements it picks, each read at its position. A group read at another width is a tensor of that element on a copy of its bytes: a group is a value, held as lanes or not, so a write into the one read back is not seen in the one given. An instruction has its groups at its own lanes, which are held as lanes. |
| `step atom` | 1361 | The value of a statement put before others. |
| `group count` | 1365 | The size of the one axis of a group, by its type. |
| `picked at` | 1369 | The positions a pick writes, its last operand. |
| `element picked` | 1375 | The element at position p of the groups a pick picks from, their elements one group after the other. Stage 5 refused a position outside them. |
| `lanes delivered` | 1387 | A row on lanes (ASSUMPTIONS A186): each group it takes read as its lanes at a step of the node, the row one operation on them, and the value of the node the tensor made of the lanes it gives; the optimiser reads the lanes in place of a tensor read back as lanes, and drops a tensor that nothing reads. |
| `group read` | 1398 | Group j read as its lanes, at step j + 1 of node n: row 0 of a tensor of one row. |
| `lanes read at` | 1404 | Whether operand j of the m a row on lanes takes is a group: each of a pick but its list of positions, the one of a conversion, none of a group written with its numbers, those an instruction reads as groups (the others are its immediates). |
| `lane atoms` | 1413 | The atoms operand j gives the operation: a group its lanes; an immediate itself; the numbers of a group written with its numbers, each cut to the kind of its lanes (FR-COMP-034 point 12); the list of a pick none, its positions are in the operation. |
| `item cut` | 1421 | — |
| `lanes op of` | 1427 | The operation of a row on lanes; a pick holds the positions its last operand writes. |
| `written items` | 1434 | The items of a group written, which are the operands of the call that makes it; of any other row its operands. |
| `literal numbers` | 1441 | The numbers a list written in the source holds (stage 5 refused any other list where these are read: the positions of a pick, the numbers of a group). |
| `int literal` | 1446 | — |
| `word cut` | 1452 | A number cut to the width of a kind of whole number (FR-COMP-034 point 12). |
| `group lanes` | 1459 | The lanes a group of type t is held as: as many as its elements, of the kind of its elements (stage 5 refused a group whose size the build does not know; the verifier of M says one met here). |
| `row read` | 1466 | A row of a table read as a group (the row of a table as a place, A186): of a table of two axes whose rows are as many elements as the group the read gives, read at one index and kept along the other, that row is read as lanes, checked below the count of rows (written by its type, else read once), and the value of the node is the tensor made of them. |
| `group row write` | 1475 | A row of a table written with a group, the mirror of `row read`: of a table of two axes whose rows are as many elements as the group, written at one index and kept along the other, the lanes of the group are stored as that row, checked below the count of rows (written by its type, else read once). |
| `table row stored` | 1480 | — |
| `one index then kept` | 1490 | — |
| `table row read` | 1495 | — |
| `count asked` | 1507 | The count of the elements of tensor x of type t, for the loop at place q that goes over them: the product of its sizes when its type writes them all, else read once before the loop. |
| `row on lanes` | 1513 | The row of the registry a call names and what it is on lanes, when it is carried so. |
| `applied in parts` | 1520 | Delivers an application: all arguments at once when they match the parameters, a closure of the function and its arguments when fewer, else the call with as many as the type takes and its result applied to the rest. |
| `operands of part` | 1531 | How many operands an application writes for one call of a function value: its parameters, or the `()` of one that has none. |
| `sig asked` | 1537 | What a call through a function value of parameters ps and result r knows of how each is held: a type the program does not say is asked of the function value (03 §7). | 1.1.68.167 |
| `type place` | 1540 | — | 1.1.68.167 |
| `fun parts` | 1545 | The parameters and the result of a function type; any other type has none. |
| `partial unit` | 1553 | The function value a node that gives a function fewer arguments than its type has makes: its parameters are the function, the arguments given and the ones it waits for, at the steps of the node; it applies the function to all of them. |
| `pack unit` | 1575 | The function value a step of several parameters makes where one message is given (`TEPack`): it takes the step, its first parameters as they are and the message, opens the message into the rest and calls the step on all of them (FR-COMP-009 point 1). |
| `message opened` | 1592 | The operands of the step: its first `lead` parameters, then the message, opened into the rest of the parameters when they are more than one. |
| `step called` | 1602 | The step called on its operands: its result given, or given twice in a pair. |
| `value of own` | 1616 | Whether the function value of s given values of the types ts is s itself with them: s is a function of the source, and none of those values may be a real, which s takes in its 64 bits and a function value holds as a value (03 §7). | 1.1.68.167 |
| `held whole` | 1619 | — | 1.1.68.167 |
| `reference unit` | 1624 | The function value of a name that is no function of the source, at the node that names it or gives it fewer operands than it takes (a function of the source is its own function value). |
| `named unit` | 1639 | The function value of a name at node e, given first the values of the types `given`: it takes those and the parameters of the type of the node, and calls the name on all of them as a call of it would (`call rhs`), so a field reads its part, a constructor makes its value, a row runs. |
| `given types` | 1652 | The types of the operands of a call, a tuple opened into operands giving those of its parts. |
| `operand types` | 1655 | The type each operand is wanted as by a candidate: its parameters, then the rest; one tuple of the parameters when one operand stands for several (`Spread`). Nothing when the count does not fit. |
| `step param` | 1664 | Parameter j of the function value of node n, at its step after the function. |
| `last chunk` | 1671 | The types of the arguments of the last part of an application that gives fewer than its type has, the types of those it waits for, and its result; none when no part gives fewer. |
| `node place` | 1679 | The place of a node's value: its own, or, for a conversion, its level among the conversions written around the node it converts, which carry that node's number. |
| `conversion depth` | 1685 | How many conversions (inject, spread, drop) are written around a node. |
| `held atom` | 1697 | The atom that holds a local where the code stands, the local's own place when none is recorded. |
| `node bound` | 1705 | A value bound by p before the rest. One bound to a name that is then the whole rest is the value of the node, and goes where the node goes: `f x -> r`, then `r`, is `f x` (06, a tail position is known by the continuation). |
| `names whole` | 1711 | Whether a pattern is a name and an expression is that name alone. |
| `node class` | 1716 | What a node is for its lowering: an atom, a value made of parts, a sequence, a bind, an assignment, a choice, a parallel group, a scope or unread. |
| `call class` | 1756 | A call of an operation on two truths whose left operand may decide it alone (`left decides`) evaluates its right operand only when the left does not; any other call is the value of its parts. |
| `axes parts` | 1764 | The values an axis of a tensor read or written is written with: its index, or its range. |
| `axis parts` | 1767 | The values one axis of a tensor access is written with: its index, or the start and end of its range, none for a kept axis without range. |
| `then class` | 1774 | A `mut` local set and then the rest: the rest reads the local's new atom. |
| `literal atom` | 1782 | The atom of a literal. |
| `rhs of` | 1790 | — |
| type `LoopForm` | 1860 | What a node of the body of an element-wise expression is: a read at letters (each axis at a letter, at a letter over a range, or at an index the same at every element), a read at the place a value gives, a row of the table of scalar operations, a width, a write at letters or at a place, or a leaf, one value for all the elements. |
| type `ReadAxis` | 1865 | How a read at letters takes an axis of its tensor: at a letter, the whole of its index of the space; at a letter over a range, a part of it from the first place of the range; at an index, the same at every element. The ends of a range and an index are leaves, one value for every element. |
| type `ReadAt` | 1869 | An axis of a read once its leaves are atoms: at a letter, at a letter from place b to place c, or at index b. |
| `loop form` | 1872 | What an expression is in the body of a loop over elements. |
| `loop leaves` | 1887 | The nodes lowered before the loop, in the order it takes their atoms. |
| `read axes` | 1894 | The axes of a read at letters: some axis at a letter, each at a letter, a letter over a range, or an index that is a leaf, written alone or with its letter (`k=e`); and, when one is not at a single letter, as many as the type of the tensor writes axes (the place is then on each, 06 loops). Else none, and the read is no read at letters. |
| `axis read` | 1903 | One axis of a read as a `ReadAxis`, when it is one. A value given at its letter (`k=e`) is the place of its axis, as the value alone. |
| `letter read` | 1913 | An axis at a letter, over a range whose ends are leaves or over none. |
| `leaf form` | 1919 | Whether a node is a leaf of a loop. |
| `single letter` | 1924 | Whether an axis of a read is at a plain letter. |
| `lettered axis` | 1929 | Whether an axis of a read goes over a letter (plainly or over a range). |
| `rank written` | 1935 | The number of axes a type of a tensor writes, when it writes them. |
| `leaf in loop` | 1941 | The leaf a node of a loop is itself: the tensor read or written, or the node. |
| `parts in loop` | 1951 | The nodes of a loop under a node: the index of a gather, the operands of an operation, what a width cuts, the places and the value of a write. |
| `read leaves` | 1961 | The ends of a range of a read and its index, lowered before the loop. |
| `call parts` | 1968 | The operands of a call: a fold that is a loop takes the leaves of its body, or its tensor. |
| `loop fold` | 1978 | A call of a fold of the registry on an element-wise expression, or on a whole tensor of numbers. |
| `loops over` | 1983 | — |
| type `LoopMade` | 1991 | The steps of a loop made so far, in order, the atoms of the leaves not yet taken, each tensor read or written at letters with its letters and its type, what went wrong, the place of the loop and the counts of the tensors read or written at a place a value gives that are read before the loop. |
| `loop started` | 1999 | — |
| `bound asked` | 2005 | The count of the elements of tensor x of type t, which bounds a place a value of the next step of the loop gives (or of its write, after the last step): read before the loop when the type does not write it. |
| `each loop` | 2010 | An element-wise expression: a write, or a new tensor of its elements. |
| `made loop` | 2016 | — |
| `write loop` | 2021 | A write at the letters of the space (point 16; some axes at an index when a letter stands twice, point 17) or at the place a value gives (point 14). |
| `fold loop` | 2037 | A fold: of the body of an element-wise expression, or of every element of a tensor. Its number is an Int at 64 bits, or a Real (point 11). |
| `row place` | 2051 | Where a tensor of type t is read by a loop over the count of its elements: along its one axis, when its type says it has one; else as one row of them. |
| `accumulated` | 2056 | — |
| `loop closed` | 2071 | The loop at place q, once its steps are read: over its letters, in the order written until stage 8 orders them. The size of a letter is the count of a range it is read over (the end less the start, made before the loop), else the one a type of a tensor read at it writes (stage 5 found every one written there the same), else that of the first tensor read at it, read once before the loop. A letter read over two ranges that are not the same atoms is refused: their counts would have to be compared, which no check of a shape says. A tensor read or written at letters whose type does not write each of its sizes is checked before the loop to have the sizes of the space, once; a read with a range or an index has each range and index checked inside its axis, and each axis at a single letter checked to be of the size of the letter. |
| `letter sized` | 2090 | The size of letter l, at place a of the letters: the count of a range it is read over, a number a type writes, or the size of the axis of the first tensor read at it, read before the loop into the place of the loop's axis a. |
| `ranges of` | 2098 | The ranges letter l is read over, each once. |
| `range read` | 2101 | The ranges of one read at letter l. |
| `range at` | 2104 | The range of one axis at letter l. |
| `letter unread` | 2110 | A letter no tensor is read at has no size. |
| `letter axis` | 2115 | The axis of a read at letter l plainly, the whole of its index. |
| `written at` | 2122 | The size a read's type writes at letter l. |
| `first at` | 2131 | The first tensor read at letter l plainly, with the axis it is read at there. |
| `reads once` | 2138 | Each tensor read at its numbers once. |
| `letters alone` | 2142 | The letters of a read each of whose axes is at a single letter. |
| `alone kept` | 2145 | — |
| `read checked` | 2156 | The checks of read j of r, at place n + j of the loop's asks, and n + j + r (1 + k) for axis k. A read at letters alone: none when its type writes as many axes as its letters and each axis holds by the build (its type writes the number of its letter in the space, or the space took the size of its letter from this axis of this tensor); else the tensor has as many axes as its letters, each of the size of its letter in the space. A read with a range or an index, whose type writes its axes: each axis at a single letter that does not hold by the build of the size of its letter, each range of the size of its letter from its start inside its axis, each index inside its axis. |
| `letters checked` | 2169 | The check that tensor a has the sizes of the letters it is read at; a letter the space has not is a fault of this stage, said where the check stands. | 1.1.68.176 |
| `letter lost` | 2173 | — | 1.1.68.176 |
| `letter extent` | 2177 | The size of letter r in the space of the loop, when it is a letter of it. | 1.1.68.176 |
| `axis checked` | 2183 | Axis k of a read with a range or an index: at a plain letter, of the size of the letter unless it holds by the build (`AxisIs`); over a range, its count of places from its start inside the axis (`RangeWithin`); at an index, that place inside the axis. |
| `letter asked` | 2193 | What is asked of an axis of tensor a with the size of its letter. | 1.1.68.176 |
| `axis given` | 2199 | Axis k of tensor a, read at letter r: its type writes the number the space has there, or the space took that size from this axis. |
| `loop made` | 2207 | The value a node of a body gives at each element: a step, or the atom of a leaf. |
| `read made` | 2217 | A read at letters: its axes with the atoms of their leaves, read at the place each gives (`read place`). |
| `axis taken` | 2225 | An axis of a read with the atoms of its leaves, which are one value for every element. |
| `read place` | 2239 | The place of a read on one axis: the whole of the index of its letter, a part of it from the start of its range, or its index (06, loops). |
| `letter gone` | 2246 | The axis that goes along the index of a letter, when the space has the letter. | 1.1.68.176 |
| `gather made` | 2250 | — |
| `op made` | 2257 | A row at the kind of its operands that go over the elements (all have one, point 13). |
| `arg made` | 2263 | — |
| `operand kind` | 2267 | — |
| `cut made` | 2272 | — |
| `atom taken` | 2276 | — |
| `step pushed` | 2281 | 622 |
| `loop fault` | 2284 | — |
| `reads noted` | 2288 | A tensor read at axes, with its axes and its type. |
| `letters placed` | 2294 | The place of a tensor read or written at its letters: each axis gone along the axis of the space of its letter, from its first place (06, loops: the place of a region whose firsts are 0). |
| `at letters` | 2298 | A node made with the place at the letters rs of a loop over the letters ls. | 1.1.68.176 |
| `MapOver` | 2308 | A call of a map of a tensor (a row carried out as `BodyMap`): its `Mapping`, the tensor and the axes, its collection read at the place its mapping gives. The map goes over a region of the tensor where it lies (`tensor mapped`): a read at axes is not made, and a whole tensor is the region of no axis written, each element. A map whose collection is no tensor (`xs map f` of a list) is a call of its row. | 1.1.68.176 |
| `mapped region` | 2310 | A call of a map of a tensor (a row carried out as `BodyMap`): its `Mapping`, the tensor and the axes, its collection read at the place its mapping gives. The map is made at the axes where the tensor lies (`TensorMap`): a read at axes is not made, and a whole tensor is the region of no axis written, each element. A map whose collection is no tensor (`xs map f` of a list) is a call of its row. |
| `region of` | 2317 | — |
| `firsts taken` | 2325 | The first values of a map of a tensor and the atoms of its axes: a fold takes the atom of its first value, lowered after the tensor; none when it has none. |
| `tensor mapped` | 2342 | A map of a tensor is a call of a walk of the library over a region of the tensor, made here and nowhere else (`region laid`), with the function of the map and the driver of the walk: place after place, or the places as parallel pieces (16 R15). A new tensor of the results is made of the axes the region goes along and then the sizes the type of a result writes (`MadeAlong`), and a region of every axis of it is given to the walk, which writes each result at its place. The results of a function that gives a tensor whose sizes its type does not write are known one by one, and are stacked when all are there; a map that writes where its values lie, or gives its function each value, gives the tensor; a fold, in order, gives its value. A function that takes a tensor is given at each place the tensor of the axes the region does not go along (`of parts`). The statements of node n: the region at step 1, the driver at 2, the new tensor at 3 and its region at 4, the count and the check of axis j places of their own (`AxisCount`, `AxisWithin`). |
| `driven` | 2371 | The call of a walk with its driver, a function value at step 2 of node n: the walk of the places one after the other, or the parallel pieces. |
| `region type` | 2382 | The type of the region of a tensor of type t, for the kind of its elements; none when the runtime library declares no regions, where no map is lowered. | 1.1.68.167 |
| `new use` | 2388 | The walk that writes in a new tensor: the element a function gives, or the tensor it gives, at its place. |
| `written use` | 2394 | A map that writes where its values lie: the results, or, when its function gives unit, the value it was given (which the function changes where it lies). | 1.1.68.168 |
| `takes parts` | 2401 | Whether the function of a map takes a tensor at each place: its value (after the value so far, for a fold) is a tensor. |
| `axes widened` | 2412 | The axes of a region of a tensor of rank n: with none written, each axis gone along whole; else those written, then each axis after them given whole, as the runtime reads a tensor at fewer axes than it has. |
| type `RegionLaid` | 2421 | The region of tensor t a map of node n goes over (16 R16): for each axis written, fixed at its index, or gone along or given whole from its first place for its count, the count of a range its end less its first (`AxisCount`), of a whole axis its size; each index and range checked inside the size of its axis where the region is made (`AxisWithin`, one stop: `RangeWithin`). |
| `region laid` | 2423 | — |
| `axis laid` | 2427 | One axis of a region: the way it runs, where it starts, how many it has, and the bindings that make these. |
| `way of axis` | 2442 | The way of an axis kept whole, gone along (True) or given; and of a range of one, a part. |
| `way of range` | 2447 | — |
| `region rowed` | 2454 | A region of tensor t, made at place q, whose last axis is given whole, of a size its type writes: with where its rows lie, when they are groups (`rows or part`); any other as it is. |
| `rows or part` | 2462 | The region of tensor t made of the axes laid and then one of z elements given whole: its rows, when z whole numbers are a group (FR-COMP-034 point 10) and the function is given that axis alone; else that axis as any other. |
| `RowsLaid` | 2472 | Where the rows of a region lie, axis by axis from the last one gone along or fixed: the first row; how many rows the region goes along of the axes read so far and how many the tensor has of them; the jumps, the last axis first; and the statements that work them out, before the walk. An axis whose places do not follow one another in the tensor (a part of it, or one index), with another gone along before it, makes a jump: each time the region has gone along what it has of this axis, it passes the rows it has not. |
| `rows laid` | 2475 | The region of the axes laid and then one of z elements given whole, with where its rows lie. |
| `axis of rows` | 2484 | What axis j adds to where the rows lie: one gone along whole makes the rows so far that many times as many; a part of one, or one index, `part of rows`. |
| `part of rows` | 2496 | Axis j, of which the region has c places from lo: the first row is `lo` of its steps further, and the jump, when an axis before it is gone along, is at every c steps of it, past the steps the region has not. |
| `size of axis` | 2511 | The size of axis j of tensor t: the one its type writes, else read of it. |
| `number made` | 2517 | The number an operation gives of two atoms, with its statement when the build does not know it: the other of a sum with 0 or of a product with 1; 0 of a product with 0; of two numbers small enough that the result is a word, that result. |
| `number let` | 2523 | A right side bound to the next number of the region made at q. |
| `gone ways` | 2532 | The ways and the parts of the region of every axis of a new tensor made of the axes a region goes along: each gone along whole (the new tensor has its counts), when the region is of every axis of its tensor; else none written, and the region goes along every axis of the new tensor. |
| `gone parts` | 2537 | — |
| `result sizes` | 2544 | The sizes of what the function of a map gives, when its type says them all: those of a tensor; a value that is no tensor has none. |
| `axes written` | 2551 | The size of each axis of the tensor the function of a map gives, as its type writes it: 0 for one it does not write; none when the type does not say how many axes there are. |
| `axis written` | 2556 | — |
| `call operands` | 2564 | The operands of a call lowered: a map of a tensor read takes its function, the tensor and the parts of its axes where the read was. |
| `first parts` | 2574 | The first value of a fold, among the operands of its call. |
| `contraction of` | 2589 | The letters of each operand of the chain of `@` a call is, when every operand is read at letters. |
| `ranked contraction` | 2598 | The letters of `a @ b` written without letters, when the types of both write their ranks (FR-COMP-010 point 2): the last axis of a with the first of b, every other axis a letter of its own, so it is the product at letters; none when a type writes no rank, as the type of an `@` does (ASSUMPTIONS A192), which the operator of the runtime reads on the values. |
| `rank known` | 2604 | The number of axes the type of a tensor writes, 0 when it writes none or a run of any number. |
| `contracted` | 2610 | The operands of a chain of `@`: the operands of each `@` in it, from the left. |
| `chained` | 2613 | The value of a segment as the first part of the rest, read again while a name takes it: a name of the scope (`subject in scope`), or a name written with the words of its module after the value (`module path of parts`, `subject in module`). |
| `read tensor` | 2620 | An operand read at a letter of its own for each of its axes is the tensor it reads; one read along a diagonal, or also at values (`a_(i, j=j)`) or ranges is the tensor that read gives, of the axes it keeps. |
| `read letters` | 2627 | The letters of an operand: those of the axes its read keeps, each with one; an axis at a value gives none, and a read that keeps an axis with no letter is no operand at letters. |
| `product looped` | 2641 | A product at letters (FR-COMP-010 point 2) as one loop (06, an index the result lacks is folded): its space the letters in the order they first come, those of the result after; each operand read at its letters; the body their product (`product so far`); its output a new tensor at the letters of the result (written, else those of one operand only), folding by a sum the letters it lacks (`folding`), in the order of each, so every target gives the same bits (16 R10); a result of no letter a tensor of one element (`axis of one`). For any number of operands and letters; the runtime has no routine for it. |
| `product shaped` | 2664 | A product that keeps no letter is a tensor of one element. | 1.1.68.176 |
| `product read` | 2669 | An operand of a product, read at its letters. | 1.1.68.176 |
| `product types` | 2673 | The types of the tensors a product reads, in the order of its operands. |
| `product so far` | 2677 | Step m + j of the body of a product of m operands: the product so far by operand j + 1. |
| `folding` | 2683 | A sum folds the letters of the space the result lacks; none when it lacks none. |
| `axis of one` | 2690 | A result of no letter is a tensor of one element: the loop has one more index, of count 1, that only its output has, and the output folds every other. |
| `out at one` | 2697 | The output of a product at the one more index. |
| `indexed parts` | 2705 | A product whose result is written with letters is one product with those letters; any other value with letters whose result has them in another order is that value with its axes in the order of the result: one loop that reads it at each element and writes a new tensor whose axes are those of the letters of the result (stage 8 joins it to the loop that made the value). |
| `indexed rhs` | 2710 | — |
| `sized rhs` | 2728 | A tensor checked to have the sizes its type writes (`TESized`, FR-COMP-031 point 15): its value after the check, which stops the program when they differ. A size the type does not write is the tensor's own, read for the check. |
| `size asked` | 2738 | The size a type writes with a number, asked of the run; nothing for one it does not write. |
| `transposed` | 2744 | The tensor v read at each element, written into a new tensor whose axes are the axes of v at the letters rs. A tensor of values is no loop's (FR-COMP-031: a loop goes over numbers). |
| `axes padded` | 2751 | The axes of a tensor read, written or mapped, each kept one with the size its type declares for it (0 when it declares none), so that the runtime reads a tensor of one dimension as the table of rows its type declares (FR-COMP-034 point 13). |
| `axes told` | 2755 | The axes of a read or a write of x as M says them, with what x is, a list or a tensor and the rank its type writes. | 1.1.68.172 |
| `part read` | 2759 | What x, held in t, is read at places: an item of a list, the one type of the language read so that is no tensor, or a part of a tensor. |
| `part stored` | 2769 | The value v written at places of x, held in t: a tensor, for no item of a list is written. |
| `axis sized` | 2774 | — |
| `declared size` | 2779 | — |
| `dims of type` | 2784 | — |
| `map axes` | 2791 | The axes of the collection of a map: of a subscript, its axes, all given; of a collection with no subscript, every axis its type gives, each gone along whole (`whole axes`). |
| `whole axes` | 2803 | The axes of a collection with no subscript, each gone along whole with the size its type declares (`axis sized`), when its type gives their number (stage 8 makes a map over them a loop when its function is scalar steps); none when the type gives no dimensions (`Tensor[Int]`), and the runtime goes along every axis. |
| `axes in m` | 2809 | The axes of M, each with the atoms of its index or its range, read in order from the atoms. |
| `goes along` | 2818 | Whether a map goes along an axis kept: gone along or running with a letter. |
| `made of form` | 2824 | How a tensor of a form is made: from a literal with its dimensions, from zeros or filled. |
| `element of type` | 2830 | How an element of a tensor of this type is held: the element type of a tensor, or the type itself. |
| `place atom` | 2835 | The atom of a place: the held atom of a local, the place itself for any other. |
| `call rhs` | 2844 | A call by the body of its symbol: a constructor makes its value; a field reads its part; a row of the registry is the operation of its row, which takes each operand as its row says (16 R3), or a tensor made of the items of a list at the element kind of the type it gives (`MakesTensor`); a function of the program is called; fewer arguments than the signature wants make a function value of the ones given. `at` is the place of the call. |
| `copied rhs` | 2862 | The one operand of a row that copies (`ByCopy`, the row `pra crossed` of the runtime library), copied in its mutable parts by the type the call gives (ADR-0041 point 3) through the call of the runtime the compiler makes (`value_copied`); the operand itself when the type holds nothing to copy. |
| `row compared` | 2870 | Row k on operands of the types ts. A comparison of two values that hold no real is the row of the same value; of two that may, row k itself; where that hangs on variables of the signature, it is left to the copy that knows them (`RowCompared`, 16 R17). |
| `free of reals` | 2877 | The variables on which it hangs whether a value of one of the types holds a real: none when none does; nothing when one may, whatever they are. |
| `variables held` | 2883 | The variables whose values a value of a type holds: a function holds what it captured, and is the same as itself alone. |
| `row carried` | 2893 | Row k: the call of the runtime library that carries it and fits the operands (`||map`, `||filter` and their spellings `par map`, `par filter` on a list, 16 R15), else the row as an operation (`row rhs`). |
| `place told` | 2899 | The place of a call, as the last operand of a function of the library that is told it. | 1.1.68.172 |
| `gives fewer` | 2907 | Whether a call gives a declaration fewer operands than its signature takes, so that its value is a function of the rest (FR-COMP-014); a signature whose last parameter takes any number of operands takes fewer as a call. |
| `declared sigs` | 2914 | The signatures of a declaration: its one, or each of the types a row of the registry is written for. |
| `record of type` | 2920 | The constructor of a record type and its fields in order (`record layouts`, 3d). |
| `record fields of ctor` | 2924 | The fields of the record a constructor makes, in order. |
| `atom for field` | 2934 | The atom given for a field among the given fields, which the atoms follow one for one. |
| `position of` | 2940 | The position of a symbol in a list from a starting number, if it is there. |
| `field read` | 2948 | Field fd of a record of type t read from a value: its part in the block of the record's constructor, with that block's number of parts; an `Unlowered` fault for a type that is no record or a field it does not hold. |
| `field place` | 2955 | The place of a field written in a record of type t: its position among the fields of t's constructor (a record that extends another holds the fields of both), if t holds it; a field t does not hold is `Unlowered` at the write, an internal error at its place. |
| `update rhs` | 2965 | A record with some fields given: the record made again of the fields given and the parts kept. |
| `kept or given` | 2973 | Field j of the record made again at node n: the value given for it, or the part j it kept. |
| `WayCode` | 2981 | A way to take an arm of a choice, with the atoms of the locals its patterns bind; and those of a choice by the number of their rows (`arm rows`). | 1.1.68.169 |
| `way codes` | 2983 | — | 1.1.68.169 |
| `branched` | 2990 | The code of case i of a test of the decision tree: its path with i added. |
| `told test` | 2993 | — |
| `made of` | 3003 | A value of a member is a value of the union as it is: the constructor of a member makes no block, and the one part of a member is the value itself. |
| `truth of ctor` | 3011 | The truth value a constructor of `Bool` is; none for any other. | 1.1.68.176 |
| `is member` | 3016 | — |
| `parts read` | 3021 | The parts of a value with a head read in order, each lying where it is told: in every value (a head read with no test, a record kept, a tuple) or where the test of its head holds; which can change, by `head changes`. |
| `part let` | 3028 | Part j: `cs` names whether each of the first parts can change; a part after them cannot. |
| `change at` | 3034 | The change flag of part j in a list, cannot change when the list is shorter. |
| `head shape matrix.Head` | 3043 | What the parts of a value with a head are read from: the block of its constructor or its tuple, of as many parts as the head has, a list that is not empty, a tensor of its rank; an empty list, a literal and a value told only among several constructors have no part, a tuple of none. |
| `head shape` | 3106 | What the parts of a value with a head are read from: the block of its constructor or its tuple, of as many parts as the head has, a list that is not empty, a tensor of its rank; an empty list and a literal have no part, a block of none. |
| `head changes` | 3054 | Which parts of a value with a head can change: those of a record are its fields, a `mut` field can (FR-COMP-037); a part of any other value cannot. A head read with no test reads it as a case does. |
| `field change` | 3059 | Whether a field may change, as its declaration marks it mutable. |
| `cells told` | 3065 | What the lowering of a function is told, with the locals of it that have a cell. |
| `arm jump` | 3069 | An arm reached: the jump to its join, with the atoms of the locals its patterns bind. A number the choice has no arm for has no join either: the verifier of M refuses the jump, an internal error with its stage and place. |
| `arm at` | 3078 | The join of arm j of the choice at node n. |
| `lines placed` | 3083 | The lines whose place is node n, those not computed on every way to it; one place says each line once. |
| `LinesDue` | 3087 | The lines computed before a node, and the line whose value the node is, where the last of them only names it. |
| `lines due` | 3091 | The lines whose place is node n, those not computed on the way to it; one place says each line once. |
| `last line` | 3099 | The line that runs last, alone, before a value given back. |
| `lines unknown` | 3107 | Those of some lines not computed on the way to where the code stands. |
| `line groups` | 3111 | The lines computed where the code stands, in groups. |
| `before node` | 3115 | What the code of the lines before node n knows, and what the code after them does: they are computed, and it goes on where it was. |
| `after lines` | 3118 | — |
| `lines locals` | 3121 | — |
| `cell place` | 3127 | A local the ways of some choice leave different lies in a cell of the function: it is written where it is computed or changed and read where it is used, and no join takes it. So a join is written once whatever its ways computed. Stage 8 makes of the cells the parameters the joins need. |
| `has cell` | 3130 | — |
| `cells opened` | 3135 | A cell opened for each local of these lines that has one, before the code that serves them, made for a value or none. Whether a line is computed is one fact, so one cell of it is asked, that of the first; the others are opened beside it. |
| `line opened` | 3142 | — |
| `name opened` | 3150 | A `mut` local that has a cell, from its first value on. |
| `name given` | 3156 | A local set, and then the code that knows what it holds; its cell, where it has one, is written. |
| `line kept` | 3163 | A line just computed, kept in the cells of its locals: that of the first, which says that the line is computed, last. |
| `names read` | 3169 | The locals of these whose cells were not read since the last join, read for node n, before the code that reads them. |
| `own names` | 3176 | The locals a node reads itself, and not by its parts: the name it is, or those a lambda takes from around it. |
| `locals among` | 3182 | — |
| `local put` | 3185 | — |
| `join at` | 3191 | The join of node n where the code stands. Its label is made here, once, and every jump to it holds the same one. |
| `jump to` | 3194 | From where the code stands to a join: the atoms given, those of the locals it takes, and those of its lines computed by now. |
| `joins written` | 3198 | A join on the way to `inside`, the code that jumps to it: its parameters, and its code given what it knows, once for each set of lines. |
| `join put` | 3201 | — |
| `line held` | 3207 | What the code knows once a line is computed and its locals hold these. |
| `value type` | 3211 | What the locals of a line hold, as one value: that of its one local, else their tuple. |
| `locals as one` | 3217 | What the locals of a line hold, as one value, with what is made for it. |
| `line tried` | 3226 | Whether a line some way may have computed is held, asked: the way where it is, and the one where it is not. A line with no cell no way has computed. |
| `line begins` | 3235 | A line of its own and then what follows it: `run` computes it and goes on to what it is given. One some way may have computed is asked first and computed where it is not held, both ways going on in one join. |
| `locals read` | 3244 | The locals of a line read out of the value that holds them all, and then the code that knows them. |
| `bound local` | 3255 | The environment with a local held by the atom a decision tree gives it. |
| `UnitAt` | 3261 | What a unit is lowered with, and what its function needs once its code is made. |
| `unit begun` | 3264 | A unit before its code: whether it is an operation, its signature, and its parameters held by their places. |
| `unit made` | 3272 | The function of a unit whose code is made: its parameters as the machine takes them, tensors read into lanes first and a result in lanes given as such, its tail calls written. |
| `UnitForm` | 3283 | A unit whose parameters are names, or one that takes some apart by patterns before its body: the atoms and the patterns that name more than the parameter itself. One that is a name is that local from the start: taken apart with the others it would be defined twice on the way to the body. |
| `unit form` | 3286 | Which of the two a unit is. |
| `handed on` | 3297 | Things in order, each given what follows it as code; `rest` is what follows the last. |
| `atoms handed on` | 3302 | The same of things that give an atom each: `rest` is given them all, in order. |
| `left or bound` | 3307 | A value a pattern takes nothing of is left where it is made; any other goes to what binds it. |
| `with exit` | 3314 | One way out of the code at node n, of type ty: where the value goes on to code, that code is a join, written once, and `inside` is told to jump there with the value and the `mut` locals set in `parts`, the nodes written inside. Where it goes to a place, or back, `inside` goes there itself. |
| `node unread` | 3325 | A node stage 5 gave no type. |
| `patterns arm` | 3329 | The one arm of patterns that take values apart: its code is written by who takes them, so it has none. |
| `ChoiceRead` | 3333 | The arms of a choice as they are asked: the ways to take each by the number of their rows, and the decision between them. |
| `choice read` | 3336 | The arms of the choice at node n over these atoms. |
| `locals bound` | 3342 | The locals of a way held by the atoms its patterns read. |
| `values kept` | 3346 | When one pattern over several values names what it matches, the values are made that tuple first. |
| `first branched` | 3353 | The path of what stands below a guard. |
| `last branched` | 3357 | The path of the rest of a choice: the number after those of its cases. |
| `stop unmatched` | 3361 | No arm is left for the value: the program stops and says it. |
| `stop unread` | 3365 | A test with no value: an internal error with its place. |
| `Guarding` | 3369 | What is asked before arm row j is taken: nothing; its condition, with the locals its way binds, for the last way of its arm; or for one of several. |
| `guarding` | 3372 | What row j asks; a row with no way asks nothing, and the verifier of M refuses its jump. |
| `lines handed` | 3382 | The lines of layer i are the pieces of a range of their number (16 R15): a function of no parameter for each, given as a list to `prp lines` of the runtime library, whose list of results becomes the tuple their patterns take (`list_parts`). `inner` is the code that reads the results. The three steps of the layer: the list of its lines, the list of their results, their tuple. |
| `names around` | 3388 | The locals what a group is lent is read from. |
| `GroupLent` | 3395 | What a group is lent, as atoms, with what is made for them and how each is held. |
| `group lent` | 3397 | — |
| `lent atom` | 3403 | — |
| `room made` | 3408 | — |
| `line shown` | 3426 | Whether another line of the group reads this one, and whether some way to here may have computed it. |
| `line perhaps` | 3429 | — |
| `line there` | 3433 | Line q of a group some way to here may have computed, asked before the lines are offered: what it holds is given to the room, where it does, and nobody does it again. |
| `line turn` | 3445 | The turn of line q of a group: the first one is its thread's, unless some way to here may have computed it; of any other the room is asked. Its locals are read out of what it gave, and kept where they have cells. |
| `line done` | 3464 | Line q done by its name, its value at p, and shown in the room when another line reads it. |
| `given atom` | 3475 | What a line is given, where its thread does it. |
| `line ended` | 3481 | A line given back by its function: what its locals hold, as one value. |
| `quota entered` | 3487 | A quota entered with its setting, before the code inside. |
| `way bindings` | 3492 | — |
| `whole binds` | 3501 | The name a pattern over several values gives to all of them. |
| `binds of` | 3509 | The locals the patterns of a list bind, each pattern matched to its atom, each part of a pattern handed the part of its atom. |
| `bound atom` | 3513 | The local a pattern binds itself, to its atom. |
| `parts handed` | 3522 | The parts of a pattern, each with the part of the atom it binds: the pattern under a name and the one of a member that takes every value of its type read the value itself (ADR-0039), the parts of a pattern with a head the parts of the value with that head. |
| `places of way` | 3533 | A code whose own places are those of the way at label l (`WayPlace`): a code written once for each of several ways that one path may take in turn binds, in each, places that no other binds. The places it reads and does not bind are left as they are. |

**A row the runtime library carries.** A row of the registry carried `ByLibrary` names the functions of the prelude that carry it (the agents, 06: the protocol is Ridgun of the runtime library). `call rhs` lowers a call of such a row to a call of the one function that fits: as many operands as it takes, and a first operand of its kind (any value, a value of the named type of the library, a function value). `ask` takes its message as the rest of the operands, one value: the tuple of several (`library tupled`). The checker gave the row its types, so exactly one fits; none or two is an `Unlowered` fault at the call (law 5). Not chosen: a twin row for each function of the library (the name a source writes is one row, law 3); the choice made by the checker (the checker reads types and decides no carrying, 05).

## `lib/middle/lower/matching.ridgun` (217 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `Decision` | 31 | ── The decision tree (Maranget 2008) ── The column tested is one the first row tests: the leftmost that every row tests, else the leftmost. A head that is every value of the column's type (a tuple, the one constructor of its type, the rank a tensor's type fixes) has its parts read with no test; any other heads are one case each, those no row tells apart one case for all (`heads alike`), with the rows that do not test the column for the values no head names. `NoColumn`: a row tests a column the values matched do not have, which is a fault of this stage. |
| `decision of` | 38 | The decision tree for the rows of a matrix over the atoms of the values matched: tests on the heads of the column chosen, then the rows that remain. |
| `chosen column` | 47 | The column the first row tests that every row tests, else the leftmost the first row tests. |
| `tests at` | 52 | Whether a row tests its column c, that is whether the pattern there has a head. |
| `column first` | 56 | A row with its column c first: the matrix functions test the first column. |
| `moved first` | 59 | The list with element c put first and the others after it in their order. |
| `column left` | 63 | The columns but column c, in their order. |
| `row reached` | 68 | A row of names only is reached: its arm, or, when the arm has a condition, the arm when it holds and the rows below when it does not. |
| `column test` | 74 | The decision for a column: a head that is every value of the column's type (a tuple, the one constructor of its type, the rank a tensor type fixes) is opened with no test (`untested`); any other heads are one case each, with the rows that do not test the column for the values no head names. The rows are held by the head of their column once (`by head`, check.md), so each head and the default read only their own rows: n heads and n rows cost n log n, where a walk of every row for each head cost n times n (FINDINGS E476). |
| `untested` | 108 | Heads one of which the value surely has: one M has no test for, or every head of the values of its type. |
| `head test` | 117 | What M tests for a head of a value of type t; a tuple is tested by nothing. A value of a union is told by its constructor among those of every member, a member that stands for its type and several heads by what tells their values (`kind of heads`). |
| `head tested` | 201 | Whether M tests for a head at all. |
| `head tested matrix.Head` | 130 | Whether M tests for a head at all. |
| `head case` | 85 | Adds to the cases of a test the case of one head, with the types of its parts and the decision of the rows of that head and of names (`specialise` of the grouped rows); a head with no test adds nothing. |
| `decision under` | 91 | What goes on once the value is told to have one of the heads x stands for. |
| `head told` | 96 | The head a case tells: the one a row writes, with its parts, or all those the same rows take among others, of which no part is read. |
| `parts told` | 101 | — |
| `literal test` | 139 | The test of M that compares a value with a literal. |
| `default of` | 148 | The rows of names of the grouped rows (`default rows`), for the values no head names; none when the heads are every value of the column's type. |
| `tested type` | 153 | The type of the pattern in the first column of the first row, an error type when there are no rows. |

## `lib/middle/lower/mir.ridgun` (1768 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `MPlace` | 55 | Where a value lives: the node of T that makes it, a local of the function, part k of the value at another place as the head it was found to have (read where a choice takes that value apart: two arms that take two constructors apart read two values, each with its own place), or what the code after the choice of node n gets for local l (`OfJoin n l`, a `mut` local an arm set), or the values the choice of node n matches made one tuple, for an arm whose one pattern names them all (`OfValues n`), or value j that node n makes on its way to its own (`OfStep n j`: a parameter taken apart, the results of a group of `//` lines, the entering of a quota), or conversion k around node n (`OfConversion n k`: T writes a conversion with the number of the node it converts, 03 §6), or place p of a function copied into another at its copy k (`Inlined k p`, written by stage 8), or no place: an operation whose value nobody reads (`Unread`: a count changed, a value given back), or the value of the last call of a path when values are let go after it (`EndValue`: one path has one end, so one such value), or the block a value gave up with its parts (`BlockOf p`: stage 8, for the value made next of its size), or the tuple of the outputs of loops joined into one, by the place of the first (`LoopsOf p`: stage 8), or the record a record made again at node n reads the parts it keeps from (`UpdatedAt n`: each such read is of its own place, whatever else reads that record on the path), or place p after an `Unpack` gave it a holder of its own (`Unpacked p`: stage 8; its own name, as p may be a part read on another path), or what the way at label l of a join written as its ways takes for the place q (`WayPlace l q`: stage 8, `joins parted`; a way may stand inside a way of another join that takes the same q; the block that waits at the jumps to the join l is parameter j of its code, `BlockOf (WayPlace l j)`), or part k of the value at p that a join is given taken apart, its constructor at 0 (`TakenBy p k`, when every value has it; `SlotOf p k`, when only some constructors fill it), or part k of it read at a jump to that join (`TakenAt p k`, `join tagged`). |
| `Whole` | 88 | Why a place is made from another place p, where the reason makes one of each: the block the value at p gave up with its parts (`BlockOf`: stage 8, for the value made next of its size); the tuple of the outputs of loops joined into one, p being the place of the first (`LoopsOf`: stage 8); p after an `Unpack` gave it a holder of its own (`Unpacked`: stage 8; a name of its own, as p may be a part read on another path); the part at p read again from a value that has taken a holder of its own since p was read (`Reread`: stage 8); the lanes parameter p of an operation is given as, where a group crosses a call of it (`LanesIn`, ASSUMPTIONS A189); what an operation gives in the one way before p holds it in the other (`GivenAs`, 03 section 7); what the read at p asks, asked earlier (`EarlyRead`: stage 8, `reads first`). Where the items of the list at p are taken (stage 8, 16 R21): they (`ItemsIn`), how many they are (`ItemCount`), whether they are the function's (`HolderAsk`), what the call that goes over them gave (`TakenBack`) and the end of the range (`RangeEnded`). |
| `Numbered` | 127 | Why places are made from another place p, where the reason makes several, each with its number k: what the loop at p asks of the shapes of the tensors it goes over before it (`ShapeOf`: the size of its axis k, or a check of a tensor's sizes after them); step k of the loop at p made of operations on lanes (`LanesOf`: stage 8); the count of the elements of the tensor step k of the loop at p reads at a place a value gives, or that the loop writes so when k is the number of its steps, read before it (`CountOf`). Where a group crosses a call whose value is at p (ASSUMPTIONS A189): the lanes argument k is handed as (`Handed`), the lanes of part k of what the call gives back (`BackLanes`), parts 0 to k of them joined, which is what it gives back when it gives several groups (`BackJoined`), and the tensor part k is made into (`BackPart`). Part k of the region at parameter p of a copy made for its form, a parameter of the copy (`RegionPart`: part 0 the tensor, then the parts of the axes in order, 16 R16). A join given the value at p taken apart (stage 8, `join tagged`) takes the number of its constructor at `TakenBy` 0, and its parts at `TakenBy` k when every value has them, else at `SlotOf` k: a slot only some constructors fill, whose value is read where the number says it is there. Part k read at a jump to that join, before it (`TakenAt`). What the rows of a region are read or written with (`RowTaken`): of a region made at p, the numbers that say where its rows lie, from 1 (the lowering, `rows laid`); of a row read or written at p (stage 8, `row of region`), 0 its lanes, and from 1 where it lies. Of the region a map of the node at p goes over, the count of axis k where it is worked out (`AxisCount`), and the check of axis k inside its size (`AxisWithin`): the lowering, `axis laid`. |
| type `MName` | 185 | The name of a function of M: a declared function, the lambda at node n of function s (or the function value node n makes when it gives a function fewer arguments than its type has), the code of an `idem` function, which its wrapper calls when the arguments are new (FR-COMP-035), or the variant k of an `arch` function, which the processor's features choose at start (FR-COMP-034). A copy of a function for a function value given to its parameter, with how many values that value took from around it (`ForFunction`: stage 8, 16 R7), the round of a function that calls itself last (`RoundOf`: stage 8, 16 R12), the copy of that round for tensors its entry found apart (`ApartOf`: stage 8, 16 R12), and the copy of a round for one set of features, or of an operation a version reaches, one for each function and set (`VersionOf m fs`: stage 8, 16 R18), which holds its set: the calls of operations opened into it later are sent by it, and the back end writes it for the widest level the set holds; the round of one row a turn of a version's round written to take several rows a turn (`RowOf m`: stage 8, 16 R18, `wide turns`), the body of m as it was, written for the set of m; and the copy of a function written for every element type with the kinds a call fixes put for its variables (`ForKinds m ks`: stage 8, 16 R17), one for each callee and kinds. The copy of an operation for g rows (`RowsOf m fs g`, 16 R18): the code a version for set fs runs for a call of m, written for the g rows of a turn, one for each operation, set and g; and the places of the round m between two askings of its ways out, a counted round with none, given of the parameters of m those its work reads and, last, where it stops (`StretchOf m`: stage 8, 16 R18). |
| `MKind` | 214 | What a variable of a signature stands for in a copy (16 R17): a type whose values are of a kind an element of a tensor has, a real among them, or one that is no such kind, by the way its values lie (`KindLies`). | 1.1.68.169 |
| `SaidOf` | 219 | What a call says of a variable of its callee's signature: what it stands for; and that no value of that type holds a real, where none of the listed variables of the function that calls does (none listed: it is known). Of a type that may hold one nothing is said, so a variable nobody speaks of is taken for one that may. |
| `ValueWay` | 225 | The ways a value that is no element of a tensor of numbers lies: always a block (a text, a list, a record, a function value, a tensor); always a word that is never counted (a truth value, a character, unit); a word or a block, told by its tag (a union with a member held as a word); or as a type the caller itself does not know lies (one taken out of a declared type written without its argument), which may be a real. |
| `ReadAs` | 230 | How a function reads what a variable of its signature stands for: as the kind of the elements of a tensor; as a value held; or in a call through a function value, which asks the function value how it takes a real where the caller does not know (03 §7); or in a comparison of values that hold it, which reads every part where a real may be. |
| `WayRow` | 235 | What a copy knows of a variable whose values lie in one way: their type in M; how a place takes one that may be a real; the read that a copy for this way serves, or none when the code of the function as written is that copy; and its number and its word in the name of a copy. |
| `way row` | 238 | The row of a way: the one place that says what a copy does with it. |
| `lies as` | 246 | The way the values of a type of M lie. |
| `kind said` | 253 | What the kinds ks of a copy say of variable v: one they do not name is told by its tag, as the function is written. |
| `kind told` | 259 | The kind a line of the kinds of a copy says of variable v: none when it is of another, or says whether a type holds a real. |
| `no real said` | 265 | Whether the kinds of a copy say that no value of variable v holds a real. |
| `CodePath` | 270 | The path that leads to a code written more than once, its last step first, each step with the path before it, so what is written under one step shares it: case i of a test of a decision tree; the `\|\|` lines computed before node n; or the code of the join of node n for the ways that reach it with these lines computed. |
| type `Label` | 279 | A point control can go to: the code of arm k of a choice (`ArmOf node k`), the code after a choice (`ExitOf node`), the code after a pattern that takes apart the value of node n (`BindOf n`), the label l of a function copied into another at its copy k, or the end of copy k, where its value goes (`InlinedLabel k l`, `CopyEnd k`: stage 8), or way i of the join at l, written as its ways (`WayOf l i`: stage 8, `joins parted`). |
| type `MType` | 311 | How a value is held (07, `repr`): a word that is never counted, or a value on the heap, or the block of a value that gave its parts up, or none (`BlockWord`: stage 8, read once by a `Reuse`), lanes, or a tensor with the kind of its elements (`TensorOf`: 03 §7, 16 R17), the one fact of a type M keeps, since a call that gives a tensor of a known kind where its callee has a variable calls the copy made for it. |
| type `MAtom` | 332 | An atom of M: a variable, a whole number, a real number written as text, a text, raw bytes, or no value. |
| `PlaceKind` | 338 | How a place takes or gives a real (03 §7): in its 64 bits (`IsReal`); as every value lies, a real in a number block (`IsValue`); as the type variable k of the signature stands for says (`IsKindOf k`); or as the function value called says when it runs (`IsAsked`), where the caller does not know the type: the code holds the value as `IsValue` and the call asks. | 1.1.68.169 |
| `MSig` | 341 | What a call through a function value knows of it: how each argument is taken and the result given. | 1.1.68.169 |
| `place kind` | 344 | How a place of a type holds a real. | 1.1.68.169 |
| `data held` | 354 | How a value of a place lies in data whose form does not depend on what it holds (03 §7): a real, and what may be one, as a value; any other as it is. | 1.1.68.168 |
| `kind held` | 364 | The type of a place that holds a real as said: 64 bits, as variable k says, or a value, of which the way says no more: what a list of any type gives, and what a function value called gives, is a word as often as a block. | 1.1.68.168 |
| `place kind rank` | 371 | The number of a way a real is held, one for each: which it is, and for a variable which. |
| `element place` | 380 | How an element of a tensor holds a real: one of a tensor of reals its 64 bits; one of a tensor of variable k as k says; any other is no real. | 1.1.68.168 |
| `holds count` | 389 | Whether a value of the type may be a block, and so has holders: every counted value, and an Int, which is a word until it leaves 63 bits and a number block after (ASSUMPTIONS A146). A truth value, unit and the block of a reuse are words of their own. |
| `loop values place` | 397 | A place that holds the values of a loop that gives several (`loop bound`), in its own function or opened into another. |
| `may stand for` | 406 | Whether a value held as u may be read where one held as t is asked: when both have holders, or neither has; or when u is a word that is never counted, which a place that may hold either takes as it is. The other way round a holder would be lost. |
| `type filled` | 415 | What a place holds when it holds something: a slot, what it is a slot of. |
| `is slot` | 420 | — |
| `is block` | 424 | Whether every value of the type is a block, so a holder of one is counted with no question of what it is. |
| `always parts` | 431 | Whether every value of the type has parts the build knows of, so that it is no text, no number and no other value written whole. A counted value may be a text: it is one of any type that has a value of no parts, and of any type at all in a copy made for blocks (`way row`). |
| `on heap` | 438 | 117 | Whether a value of a type is on the heap: a counted value, a tensor, a region. |
| type `MCallee` | 448 | What a call reaches: a function of the program, a call of the runtime the compiler makes itself, or the code of a function value (`Through g`), which takes the value itself first (16 R8). A row of the registry is an operation (`Prim`), never a callee. A call through a value is a `Call` like any other, so a call through a value whose value is given back at once is a tail call by the one rule (`last call`). | Up to the repairs of step 5 ordered by the review the application was a right side of its own (`ApplyTo`) beside `Call`, and could never be the last act. |
| `CallAsked` | 452 | Whether what the function called knows of what it is given (`mfn_known`) was asked before this call, by the entry that chooses between the copies of a round (16 R19). It is a fact of the one call and goes with it wherever the entry is opened; only the verifier reads it. |
| `MCall` | 455 | A call, in the last place or not: what it reaches, what it is given, and what was asked before it. |
| `newly called` | 458 | A call a stage makes with nothing asked before it. |
| type `MElem` | 465 | How an element of a tensor is held: a word of n bytes, signed or not; a real; a counted value, which keeps variable k of the signature when the kind is not known in the function (`ElemCounted (Some k)`, 16 R17): held as a counted value is, the runtime reading each element by what the tensor is, until a copy made for the kind puts the kind in its place. |
| type `MAxis` | 470 | An axis of a tensor read or written: one index, or kept, whether a map goes along it (True) or gives it whole to its function (`arg`), its range if any; and the size its type writes for it, if it writes one. |
| `MAxes` | 474 | The axes of a list or a tensor read or written, from its first. | 1.1.68.172 |
| `AxisAsked` | 478 | An axis by itself: the items of a list, or axis k of a tensor. Whoever asks the size of an axis, or knows a place inside it, names it so, as each lies in memory its own way. |
| `axes asked` | 481 | The axes said of a tensor, each with its number. |
| `said axis text` | 485 | An axis as the printer says it. |
| `axis rank` | 490 | The number of an axis, one for each: the items of a list below every axis of a tensor. |
| type `MMake` | 503 | How a tensor is made: its elements with its sizes, zeros of the sizes given, the value given at the sizes given, the elements of a list, the lanes of a group, zeros of the axes a region goes along and then of the sizes written (`MadeAlong`), or the tensor given with the axes a type writes. |
| `make with kinds` | 506 | How a tensor is made with the kinds of elements it is told put as `f` says. |
| `makes new` | 515 | Whether the value of a right side is made there, so that its place is the one that names it: what is built, a block written again for a new value (`Reuse`), a tensor made, and what a loop gives, a tensor it made or renewed, which the one renewed names no more, or a fold. A tensor given the axes a type writes is no new block (`MadeShaped`). Of a call, a part and the others nothing is said here: they may give what has another name. The holders of a value (16 R6) and the places that cannot name one block (`known apart`) both rest on it, so it is said once. |
| type `LaneOp` | 544 | An operation on lanes (FR-COMP-034 point 11, ASSUMPTIONS A186); the `Let` that holds it says the lanes it gives. Its operands, in order: - `LanesRead`: a tensor, where rows of it lie, the number of one, their count: the elements of that row, its number checked below the count (a group: row 0 of 1, from 0); the rows are rows of the tensor, each number another one; - `LanesPicked ps`: one group or two; lane k is the lane at position k of the list, the lanes of the second after those of the first; - `LanesAs`: a group, its bytes read as the lanes given; - `LanesEach o`: the operands of row o of the table of scalar operations, at each lane; a word is the same in every lane; - `LanesCut`: a group, each lane cut or widened to the kind given, by its sign (`as U8`); - `LanesLooked`: a tensor, the count of its elements, a group; lane k is the element of the tensor at the place lane k gives, checked below the count; - `LanesGiven`: the words of the lanes, one each; - `LanesCpu k`: the operands of row k of the registry, an instruction of the processor; a group, or a word written in the instruction (an immediate); - `LanesWritten`: a tensor, where rows of it lie, the number of one, their count, a group: the lanes stored as that row, the row checked below the count; it gives no lanes (unit), the mirror of `LanesRead`. |
| `lanes whole` | 547 | The lanes of a whole group: row 0 of the one row it is, from its start (a read of lanes is given the tensor, where its rows lie, the row and how many there are). |
| type `PrimOp` | 564 | An operation written in place: row k of the registry the back end writes inline, with how the call takes each operand (16 R3); or whether the processor has every feature of a mask (`FeaturesHeld`), read from the words the start kept in the record of the thread, which never change (16 R18, R9): one load, a mask and a compare, the choice of a version; or whether two tensors are apart, not one block (`Apart`: the two values compared once before a loop joined from loops that read and write them, 06 Joining; known at build time of a block the body made, 16 R13); or items put on a list at its front or its back (`ListGrown`, 16 R6). |
| type `ListEnd` | 574 | — |
| `RoomDeed` | 582 | What is done with the room of a group of `\|\|` lines (16 R15), the places of the frame its lines are offered in, each deed but the first given the word that names it first. The room made, for lines each of which reads those of the numbers listed, and for so many values lent to them, which gives that word (`RoomMade`); so many lines offered, with the function that does one by its number and the values lent (`RoomOpened`); whether line q is for the thread that offered it to do, else its value is there (`RoomMine`); the value of line q put there, lent by who did it to those that read it (`RoomShown`) or given with its holder (`RoomGiven`); that of line q taken with its holder (`RoomTaken`); word k of the room read, with one holder more (`RoomWord`: `line word`, `lent word`); and the room left, with what it was lent, which lives until then (`RoomEnded`). A real lies there in its 64 bits: each deed says how it holds what it puts or gives. |
| `line word` | 592 | The words of a room of n lines after its head: where the value of line q lies, and value i of those lent. |
| `lent word` | 595 | — |
| `room kinds` | 599 | How a deed holds each of the values it is given, after those of the runtime's own. |
| `room gives` | 608 | How it holds the value it gives. |
| `room kinds put` | 614 | A deed with each of those put as `f` says. |
| `room words` | 625 | The words a room takes in the frame: its head, two for each line, those lent, and for each line that reads others how many and which. |
| type `CallTake` | 636 | How a call of a row takes an operand: it reads it (`OperandRead`), its entry takes the holder the code gives it (`OperandGiven`), its entry takes a holder made where the entry is called while the code keeps its own (`OperandLent`, stage 8), or what it writes holds it from then on and changes nothing in it (`OperandStored`, E824). |
| `call take` | 639 | How a call takes an operand its row reads or takes, before stage 8. |
| `element take` | 647 | How a tensor takes a value written into it or made with it: a tensor of counted values holds the value; any other reads the number. |
| `carried row` | 654 | A row the lowering writes itself, carried out by scalar operation o on words, with how it takes each operand, as its row says (16 R3). |
| `atom worked` | 663 | What an operation on words gives of two atoms, when it is an atom and needs no statement: of two numbers, the number the program would work out; else the one of its operands that is the answer whatever the other is (16 R6). The one place where this is said, for the lowering and for the passes. The number is asked on its side: after the operand always, and before it only where the operands may change places, so `0 - x`, `1 / x` and a shift of 0 are carried out. A number stands only beside a whole number: a Real is written `Fraction`. |
| `either way` | 673 | Whether the operands of an operation may change places. |
| `operand left` | 679 | An operation on atom a and the number n after it: a where n changes nothing, n where n decides the answer. |
| `number of nothing` | 686 | The number that, after an operand of the operation, leaves that operand as it is. |
| `number of all` | 695 | The number that, after any operand of the operation, is itself the answer. A division or a remainder by 0 has none here: what it gives is said where it is carried out. |
| `word folded` | 702 | An operation on two numbers that are known; none when the result is no word. |
| `word known` | 713 | A number worked out here, when a word holds it. It is what the program computes too, in 64 bits. |
| `row called` | 720 | The call of row k. Every pass that writes one writes it here: how it takes its operands is the row's to say, and no pass has it from another operation (a sum takes its first number, a difference reads it). |
| `row takes` | 726 | How a row takes its operands before stage 8, as its template says. |
| type `PartShape` | 735 | What a part is read from: a value of a constructor of n parts (a record too) with where the part lies, a tuple of n parts, a list (part 0 its first element, part 1 the list after it, a new value), or a tensor taken apart by its rank. |
| type `Lying` | 741 | Where a part of a constructor lies: in every value its value can be (`EveryValue`: the only constructor of its type, read with no test), so it may be read wherever that value lives; or only where a test chose its constructor (`AfterTest`) (FINDINGS E315). |
| type `Change` | 747 | Whether a part read can change while the value it is read from lives: a `mut` field can (FR-COMP-037), any other part cannot. A part that cannot change is read from its value, with no count (FR-COMP-002 point 2); one that can is a holder of its own. So it is of an element read: one of a tensor, which a write may change, is a holder of its own, and so is an item of a list until stage 8 finds that the function is only lent the list (`items lent`). |
| `RangeEnds` | 751 | How a range of items ends (16 R21): each was taken (`Emptied`), or each was taken and a value put at its number in the block given, which may be the one the items lie in (`Filled`). |
| `ListAsk` | 755 | What is asked of a list before its items are given up (16 R21): that it and its vector have one holder each and the places are the vector's own (`HeldOnce`); and, for a range that ends filled, that it is also its vector from the first item on (`HeldWhole`). |
| type `Holders` | 758 | Whether the build knows a value has one holder (`Sole`), or the run must ask (`Asked`) (16, R13). |
| `MadeAs` | 762 | What a block of fixed parts is made as: a value of a constructor, or a tuple. It is said here once: a value made, one made in the block of another, and one rebuilt from all its parts are each read by it. |
| `MadeParts` | 765 | What such a value is made as, and the numbers of its parts that a copy takes in its place, in their order. |
| `shape built` | 769 | What the value is made as that a part is read of by this shape, and of how many parts; none where the shape is of no block of fixed parts, or of one the build makes for itself (a loop's values). |
| `rest read` | 776 | The list a right side reads the rest of: part 1 of a list, which is a new value and no part that lies in it. |
| `shape as made` | 782 | The shape by which a part of a value made so, of n parts, is read where it is known to be one. |
| `size as made` | 787 | The words of the block of a value made so of n parts: a block is written again for any value of its words, whatever either is made as. |
| type `AxisWay` | 815 | The right side of a `Let`. The memory operations are written by stage 8 alone (06, `own`): one more holder (`Inc`), one less (`Dec`), the block of a value at its last use given to a value made of the same size (`Reuse`), the parts of a value at its last use taken by their places (`Unpack`, 16 R4, with the shape of the block). An `Unpack` whose value nobody reads frees the block when it had the one holder; one bound to a place gives that block, or none, to the `Reuse` that reads the place: the block is written with the new value, and a new block is taken when there is none. A `Reuse` of a value lets it go and writes its block when it had the one holder. A `Dec` of a block frees it. The items of a list are one part of it (`EveryItem`, 16 R21): where they lie, with no holder. While a range of them is gone over, the list is held by the function that opened it, and a truth value w goes along: whether the list was held once when it was asked. `ItemTaken xs a w` gives item a with a holder of its own: the one the list had of it when w, one more when not. `BlockFor x w k n` is the block the values made of the items of list x go into: that of the list when w, the new one row k of the registry gives for n places when not. `ItemsEnd x w e` lets the list go: when w its items are not there any more, or, of a range that ends filled, its block is the one with the values, whose holder it is. How a region takes an axis of its tensor (16 R16): gone along, a place of the walk on each of its places in a range (a part, even one from 0 to the size: no rule makes a part whole) or on each of them (whole: written only where the axis has no range); given whole to the function at each place, in a range (`arg`); or fixed at one index. The runtime walks a part and a whole alike. Where the axis given whole is the last, of n whole numbers as a group has (FR-COMP-034 point 10), each value the function takes is one stretch of memory, a row (`GivenRows n k`, 16 R16): its atoms say where the rows lie, the first row, how many the region goes along, and k jumps, each two numbers: at every so many places, so many rows more. So row c of the region is at `first + c + (every place c passed a jump, its rows)`; a region whose rows are one stretch has no jump. Any other axis given is a `GivenPart`, or a `GivenWhole` where it has no range: a loop reads the one from its first place on, and the other at an index of its own. |
| type `MRhs` | 825 | The right side of a `Let`. The memory operations are written by stage 8 alone (06, `own`): one more holder (`Inc`), one less (`Dec`), the block of a value at its last use given to a value made of the same size (`Reuse`), the parts of a value at its last use taken by their places (`Unpack`, 16 R4). An `Unpack` whose value nobody reads frees the block when it had the one holder; one bound to a place gives that block, or none, to the `Reuse` that reads the place: the block is written with the new value, and a new block is taken when there is none. A `Reuse` of a value lets it go and writes its block when it had the one holder. A `Dec` of a block frees it. |
| `CellDeed` | 860 | What is done to a cell (06, *Cells*), each but the first given the cell first: it is opened, which binds its place, with nothing in it; a value is put in it, where nothing is that is read after; what it holds is read, and stays there; it is asked whether it holds something, 1 or 0; and what it holds is taken out of it, by stage 8, where nothing reads the cell after: as a value, or as a slot, which is empty where no way there wrote the cell. A `\|\|` line of several names has a cell for each: that of the first is asked for all of them, and each other is opened beside it (`CellBeside`), given that first cell. |
| `NoteDeed` | 865 | What is done to the notes of a function (06, *A run of cells is let go by one statement*): the places of its frame, by their numbers, where it writes down values that many ways let go. The holder of a value is noted at a place, so what lets go of the place lets go of it; it is taken off again, before it goes elsewhere; and all that places a to b hold still is let go, in order, which leaves them empty. |
| type `ShapeAsk` | 876 | What is asked of the shape of a numeric tensor, read where it lies (14 §4, R14): the size of its axis k, the count of its elements (each an `Int`), or that it has as many axes as the sizes given and of those sizes, the run stopping with the message of tensors of other axes when it has not (unit); or that its axis j has the size given, with the same message (unit: an axis of a read at letters beside a range or a fixed index); or that the c places of axis j from place a lie inside its size, the run stopping with the message of an index outside the tensor when they do not (unit: the check of a region where it is made, and of a range or an index of a read at letters, 16 R16). Stage 5 knows a size the type writes; a shape is asked only of what it does not know. |
| type `LoopPlace` | 892 | Where a step reads a tensor, or an output writes one: at one place on each axis of the tensor, in its order (`AtAxes`): the whole of an index of the space (`WholeOf k`: the axis has the size of index k, from 0), a part of one (`PartFrom k first`: the index k plus the atom first, FR-COMP-031 point 2, a range of a region, 16 R16, even one from 0), or one index the same at every element (`FixedAt`); no axis carries a count, the counts are the space's. Whole is written only where it is known: by the lowering of a lettered statement for a tensor read at its letters (stage 5 or a `Shape` proved the sizes) and by a round made a loop for an axis of a region gone along whole. At the element the loop is at, the tensor having the axes of the space; at the place a value of the loop gives, the tensor taken as one row of its elements (point 10), with the count of its elements, which bounds the place: a number where its type writes its sizes, else read once before the loop (an `Int`). The places of `AtAxes` are inside the sizes of the tensor: the region they come from checked its ranges where it was made, and a lettered statement reads at the indices of its space, whose sizes are those of the tensor. |
| type `PlaceAxis` | 894 | — |
| type `LoopArg` | 898 | A value a step reads: that of an earlier step, by its place in the steps, or a number of the function, the same for every element. |
| `ReadHow` | 902 | How a loop has the elements it reads of a tensor: lent by it; or, of values with holders, taken from a tensor at its last use, each read once, with the holder the tensor had of it when that has one holder itself, as is known or asked (16 R28). |
| type `LoopStep` | 907 | A step, its value an element of its kind: an element of a tensor read; a row of the table of scalar operations (common/builtins `ScalarOp`) at a kind; a value cut or widened to another kind (`as U8`, point 13). |
| type `MOut` | 913 | What an output is (06): where its result goes, the indices of the space its place uses, and the operation that folds the indices of the space the place lacks, there exactly when it lacks one: the element starts at the value that leaves the operation as it is, and each place of a lacked index adds to it, in the order of that index. |
| type `OutTo` | 922 | Where the result of an output goes: a new tensor with the axes of its place (at the element those of the space; at axes some of them in another order: the value of a left side with letters, or the letters of the result of a product, FR-COMP-010 point 2); the block of a tensor read for the last time, which the results are written into at the element when it had one holder (`Renew`, stage 8, FR-COMP-031 point 7); the elements of a tensor written where they lie, made apart first when the tensor may be one of the tensors named (`Into`: the guard of stage 8, points 14 and 16); one number from all the elements (`Number`, point 11), its place of no index. |
| type `LoopOut` | 925 | An output: what it is, the kind of its elements, the value it takes at each element. |
| type `MLoop` | 933 | A loop (16 R10): its space, the size of each of its axes, an `Int` (06: a number where stage 5 knows it, else the place a `Shape` read it into, once, before the loop); the order its axes are gone over in from the outermost (stage 8 puts innermost the one most reads step by one along); its steps; its outputs. Its value is that of its one output (a tensor, unit for a write, the number of a fold), or the tuple of them. Every tensor read or written at the axes of the space, or at the element, has the sizes of the space: stage 5 proved it, or a `Shape` checked it before the loop. |
| `CtorOf` | 938 | Where the value a constructor is tested on comes from: of the type that declares the constructor, every value of which is a block of a constructor or a word of one, or of a union (ADR-0039), any value of which may be a word that is no constructor, so nothing of it is read before it is told. | 1.1.68.176 |
| type `MTest` | 943 | What a `Switch` compares: the constructor of a value, a whole number, a truth value, a text, whether a list is empty, the rank of a tensor, or what tells some values of a union from its others (`MemberKind`, common/repr): those of a member with no constructor of the program, or of any of several constructors. |
| type `MCase` | 945 | A case of a `Switch`: its test and its body. |
| type `MBody` | 947 | The body of M: a `Let`, a join point and the jumps to it, a `Switch`, a return, a call in the last place, a stop with its message. |
| type `MFn` | 960 | A function of M: its name, its parameters, its result, its body, and whether it is an operation (`mfn_operation`: the portable definition or a variant of an `arch` function, FR-COMP-034 point 11, whose code is group code; a lambda inside one is not), and what its entry asked of its parameters (`mfn_known`, 16 R19: empty but in the bounded copy of a round). |
| type `Known` | 979 | What the entry of a bounded round asked of a parameter that moves by a number written, true in every round of it (16 R19; 03 §7): the parameter is a word, and so is every number beside it (`word margin`); the parameter moved by a number, 0 or another, is a place inside a size (`SizeAsked`); its sum or its difference with the word that stays is a word. Or of two tensors that stay: their elements lie in two blocks, so what is written in one is read in the other by no row. Or, of the items of a list (16 R21), what no entry asked and every caller gives: the function owns them from the number at one place up to a number that stays: each is there, nobody else takes it, and where the truth value at a place says so the list has no holder but the one that opened the range; and how the range ends. Or, of a range on offer (16 R15) and the items it is of, with their truth value and how they end, what a function given its handle does: one that holds no part of it leaves none of its places to begin when it returns (`SharesItems`); one that holds a part, the range it owns of the same items (`OwnsItems`), leaves that part done or given back (`HoldsPart`). |
| `SizeAsked` | 989 | A size a place is asked inside, the same in every round: that of an axis of a list or a tensor that stays, or a count that stays, a number written or a parameter. |
| `sizes read` | 992 | The sizes a body reads into places: which axis of what each is the size of. |
| `size let` | 996 | The size a statement reads, with its place. |
| `size of count` | 1002 | The size a count is: the axis it was read of, else itself. |
| `number beside` | 1010 | The number a right side gives when it is a place moved by a number written: the place, and by how much. | 1.1.68.172 |
| `operands beside` | 1017 | The same of an operation and its operands: a place and a number added, in either order, or a number taken from a place. |
| `numbers beside` | 1026 | The numbers beside the places qs in a body: each place bound to one of them moved by a number written, at once or in steps, with that one and by how much in all, at most `word margin`; each of qs is beside itself, by 0, also where the body binds it. The statements are read in the order they run. | 1.1.68.172 |
| `beside noted` | 1029 | — | 1.1.68.172 |
| `place order` | 1043 | A table by place is a map under this order, and so is a set of places, and a table by label or by atom: two places are one key exactly when they are equal, and the walk of a table gives them in an order that nothing but the places decides. What is found first tells two apart: the kind, then the numbers of the kind, and last the place or the label it is made from. Each kind has its line, and its number in `place rank` for two of different kinds. Which of two places is first (common/map, `number order`); 0 where they are one place. It ends, for each call of itself asks the places the two are made from. |
| `place rank` | 1080 | The kind of a place as a number, the first part of the order of places. |
| `places order` | 1101 | The order of some places told together, for a table by what several say. |
| `label order` | 1105 | The order of two labels: by their kind, then by the numbers in them. |
| `path order` | 1129 | The order of two paths: by their last steps, then by what leads to them. |
| `path rank` | 1138 | — |
| `label rank` | 1144 | — |
| `atom order` | 1157 | — |
| `atom rank` | 1168 | — |
| `known order` | 1181 | The facts a round knows, in their order: by the kind of a fact, then by every part of it, the places, the numbers, the axes and the atoms; 0 where they are one fact. So the facts of one index at many offsets are told apart by the descent of a table and never by a walk. |
| `known rank` | 1191 | — |
| `size order` | 1201 | — |
| `ends order` | 1207 | — |
| type `Places` | 1319 | A place is a tree of numbers, so a set of places is a table by a number each place gives, `mplace key`, whose rows hold the places of that number (a label, `label key`, the same); two places are one when they are equal. A key is a sum of the numbers of the place mixed by a prime under 2^30, so the product of a key and the prime stays inside a word: places of one key are rare, and every look is the log of the size of the set. |
| `knowns found` | 1214 | What a round knows, to be found. | 1.1.68.175 |
| `knows so` | 1217 | Whether a round knows a thing | 1.1.68.175 |
| `whole rank` | 1221 | What tells the places made from one place apart, in their order and in their text: a reason is a row of each. |
| `numbered rank` | 1248 | The number of a reason that makes several places from one. |
| `whole word` | 1266 | The word of a reason in the text of its place. |
| `numbered word` | 1293 | The word of a reason that makes several, before the number. |
| `head mark` | 1311 | The mark of the head a part place names in its printed form. |
| `places none` | 1321 | The empty set of places. |
| `out lasts` | 1327 | An output that writes a tensor that was there before the loop: its writes are the effect of the loop, kept whether or not the code after reads its value, and its value is unit, so the value of the loop holds the other outputs only (stage 8 `loop bound`, stage 9 `loop result`). |
| `out held` | 1334 | How the value of an output is held: a number made of all the elements as an element is, a tensor as a value. | 1.1.68.168 |
| `places has` | 1339 | Whether a place is in a set, looked for in the row of its key. |
| `places add` | 1342 | The set with a place put in, unchanged when it is there already. |
| `places added` | 1345 | The set with every place of a list put in. |
| `places removed` | 1348 | The set without a place: its row keeps the others and a row that holds none is gone, so a walk of the set costs what it holds. |
| `places members` | 1352 | The places of a set, in no set order. |
| `found at place` | 1363 | A table by place: the value of a place, and the table with a place given a value. |
| `put at place` | 1366 | The table with a place given a value: the new one takes the room of the one before, so a place has one entry however many times it is given a value (E618). |
| `gone at place` | 1369 | The table without a place. | 1.1.68.175 |
| `listed put` | 1373 | One more item put first in the list of p, and that list. | 1.1.68.175 |
| `listed at` | 1376 | The list of a place in a table of lists; empty for one that has none | 1.1.68.175 |
| `found at label` | 1380 | The same by label. |
| `gone at label` | 1383 | — |
| `put at label` | 1386 | — |
| `put by label` | 1389 | — |
| `group at label` | 1392 | — |
| `has label` | 1395 | — |
| `tally at label` | 1399 | A table of counts with label l counted once more. |
| `places joined` | 1356 | The union of two sets. |
| `places less` | 1360 | The places of the first set that the second has not. | 1.1.68.176 |
| `m kids` | 1405 | The bodies directly inside a body: the rest of a `Let`, the two bodies of a `Join`, every case and the default of a `Switch`. |
| `m map kids` | 1415 | The body with each body directly inside it given to `f`: what a pass that rewrites some forms ends with. |
| `other kid` | 1422 | The default body of a switch given to a function, when there is one. |
| `m kids carried` | 1428 | The same with a state that goes from each body inside to the next, in the order they are written: what a pass ends with that gives new names, as no two paths may take one. |
| `case carried` | 1443 | — |
| `other carried` | 1448 | — |
| `Instead` | 1458 | What a body reads in place of its atoms: a table by the place read, of atoms or of places; one by the atom, where a constant has another in its place as well; or every place, or those of a set, under a name of their own: that of a copy at a site, that of the way at a label. It is a value and not a function: who puts it in a body is written once and not once for each table (16 R7). |
| `atom instead` | 1466 | The atom read in place of an atom: itself where nothing is said of it. |
| `place instead` | 1472 | What is read in place of a place. |
| `constant instead` | 1485 | What is read in place of a constant: only a table by the atom has another. |
| `atoms instead` | 1491 | The atoms read in place of a list of atoms. |
| `atom beside` | 1495 | The atom beside a in the table; a itself where it has none. |
| `place named` | 1501 | The place that stands for a place: itself where the table names none. |
| `place under` | 1507 | A place of a copy is under its site; a value nobody reads stays so. |
| `atoms mapped` | 1513 | The body with each atom it reads put by `f`: a value put in place of a variable. |
| `site mapped` | 1519 | One statement with each atom it reads itself put by `f`, the bodies inside it as they are: a walk that learns values as it goes down puts them into each statement as it comes to it, and never into the rest of the body once for each value learned. | 1.1.68.175 |
| `placed on way` | 1529 | — | 1.1.68.169 |
| `place on way` | 1537 | — | 1.1.68.169 |
| `callee mapped` | 1543 | The callee with the atom it reads put by `f`. |
| `callee atoms` | 1549 | The atom a callee reads: the function value a call goes through. |
| `loop mapped` | 1555 | A loop with each atom put by `f`. |
| `step mapped` | 1560 | — |
| `loop place mapped` | 1566 | — |
| `place axis mapped` | 1572 | — |
| `axes from zero` | 1580 | The place of each index of a space of n axes, from 0, in order: the place that reads the tensor of the sizes of the space at each element. |
| `at every axis` | 1585 | Whether a place is every index of a space of n axes whole, in order: the tensor has the sizes of the space (the one test of it; a part from 0 is not one). |
| `arg mapped` | 1588 | — |
| `out mapped` | 1593 | — |
| `mout mapped` | 1596 | — |
| `out to mapped` | 1599 | Where an output goes with each atom given to `f`. |
| `loop atoms` | 1607 | The atoms a loop reads: the sizes of its space, the tensors its steps read, the numbers they read, the tensors its outputs write or renew, those a guard compares. |
| `step atoms` | 1613 | — |
| `loop place atoms` | 1619 | — |
| `place axis atoms` | 1625 | — |
| `arg atoms` | 1631 | — |
| `out atoms` | 1636 | — |
| `mout atoms` | 1639 | — |
| `rhs mapped` | 1646 | The right side with each atom put by `f`; a place an `Unpack` gives up is an atom too. |
| `note instead` | 1679 | — |
| `axes each` | 1685 | — | 1.1.68.172 |
| `axis mapped` | 1688 | An axis of a tensor with each atom it holds given to a function. |
| `place mapped` | 1693 | The places an atom turns into when given to a function: the place when it stays a variable, none otherwise. |
| `cell instead` | 1699 | A deed done to the cell that stands for c. A cell is a place, whatever is read in place of it. |
| `deed instead` | 1704 | — |
| `last call` | 1711 | A call whose value is given back at once is the last act (16 R1): the one home of the rule, read by the lowering and by `simplify`, and checked by the verifier. |
| `tails written` | 1716 | The body with each call whose value is given back at once written as a tail call. |
| `free site` | 1724 | The first number of a site that no place or label of a function is under, its parameters as well as its body (a copy of `specialise` has parameters under a site): a copy put in the body takes it, so its places are new. |
| `body site` | 1730 | The first number no place of a body is written with. |
| `sites of form` | 1733 | The numbers of the copies that the places and labels a form of a body defines come from. |
| `places made` | 1737 | The places a form binds itself: a variable, the parameters of a join. Those the parts of a value given up go to are variables bound before it. |
| `labels named` | 1744 | The label a form itself names: that of the join it is, or of the one it goes to. |
| `place site` | 1751 | The number of the copy a place comes from, when it is a place of a copy. |
| `label site` | 1762 | The number of the copy a label comes from, when it is a label of a copy. |
| `Naming` | 1782 | A place is bound once in its function, so what is known of a value is kept by its name: what it was read from and how it is held (`var facts`, middle/opt/handling), the slot it lies in (back/lir/layout). What writes code writes the same place on two paths: the condition of an arm is asked on each path that reaches it, each return of a group is read as lanes, a `\|\|` line read in two arms is written in each. Those are two values, never there at once: the first keeps the name, and each after it takes one of its own on its path. One name for both, because their right sides are equal, would say of each what is true of the other alone, and would have one slot stay taken from the first path to the last. Done where a function is written (stage 7). What writes a place on two paths after that names the second itself (`name bound`): a value given up on both gives the same parts on each (`part placed`), and the tensor of a group is made on each path that reads it (`tensor put`, rounds). A label is bound once in its function too, so that a jump says one join: the join that a jump makes for a value nobody knows built stands at each of the jumps that need one (stage 8, `jump tagged`), and each but the first is named here. |
| `fresh naming` | 1785 | A naming that has met no name, whose new names are of the site given and those after it. |
| `places apart` | 1788 | — |
| `named apart` | 1794 | A body in which each name says one value, and each label one join (`Naming`): the names are what those bound above it are called in it. |
| `param apart` | 1810 | A parameter of a join more, the last first, with what the code of the join calls it. |
| `name bound` | 1816 | The name place p takes where it is bound: its own the first time, else a new one. `Unread` binds nothing. |
| `join bound` | 1823 | The label a join takes where it is bound: its own the first time, else a new one. |
| `name noted` | 1828 | — |
| `label noted` | 1833 | — |
| `NumberedNames` | 1840 | What the places and the labels of a function are called: when only where each stands counts, and where each has a name of its own (`named apart`). |
| `numbered fn` | 1844 | The function with each place named by where it is bound, the parameters first, and each label by where it is met: two functions that differ in the names of their places and labels alone are the same function so written. |
| `label numbered` | 1853 | — |
| `body numbered` | 1858 | — |
| `label met` | 1870 | — |
| `known mapped` | 1876 | What an entry asked, with each place it names called as the table says. |
| `RoomsLaid` | 1893 | Where the room of each group lies among the words of the frame a function keeps for them, by the place that names it, and how many those are. Rooms open at once lie one after another; one that is left leaves its words to the next. |
| `RoomOpen` | 1896 | A room open where the code stands, and the word after its last. |
| `rooms laid` | 1898 | — |
| `room added` | 1903 | — |
| `room laid` | 1907 | The room a statement makes: its place, its first word and the one after its last, with those rooms open. |
| `rooms after` | 1915 | The rooms open after a statement, for the code under it. |
| `notes room` | 1921 | The places of the frame a body writes notes at: one more than the greatest it names; 0 for one that notes nothing. |
| `places noted` | 1924 | — |
| `m size` | 1931 | The number of forms of a body: what `simplify` makes smaller each round. |
| `m sites` | 1934 | What a function picks from each body of a tree of bodies, all of them gathered; linear in the size of the body. |
| `m any` | 1938 | Whether a form of a body is one asked for: the walk ends at the first that is. |
| `places read` | 1942 | The places a body reads, in it and in every body inside it. |
| `site atoms` | 1946 | The atoms one statement reads, without the bodies inside it. |
| `atom place added` | 1955 | — |
| `printed m` | 1962 | One function on one line: its symbol, its parameters with how each is held, and its body. |
| `printed versions` | 1970 | How often the code of each join of a function is written: once for each set of `\|\|` lines its ways come with (06, `JoinAt`). A line for each join written more than once, so that a function whose joins grow is seen here and not found by the time of its build. |
| `join written` | 1977 | The label of a join without the lines it is written for. |
| `let made` | 1984 | The value each statement of a body makes, with its place. |
| `lets by place` | 1989 | The value each place of a body is bound to, found by the place. | 1.1.68.175 |
| `made place` | 1992 | — |
| `made rhs` | 1995 | — |
| `self calls` | 1999 | The arguments of every call a function makes of itself. |
| `self call at` | 2006 | — |
| `known place` | 2013 | The parameter a fact a bounded round knows is of (16 R19). |
| `known places` | 2024 | Every place a fact names: the parameter it is of, and the tensor, the count or the word it is read beside. |
| `size places` | 2037 | The places a size is read from. |
| `ends atoms` | 2042 | The block a range that ends filled puts its values in. |
| `ends mapped` | 2047 | How a range ends, its block as `f` says. |
| `known kept` | 2053 | The facts that stay true of a copy whose parameters are given: those whose places are all its parameters; a fact of a parameter the copy took apart or replaced says nothing of it (16 R19). A copy for forms or for a function value keeps these. |
| `entry facts` | 2060 | What a function knows because its entry asked it. That it owns the items of a list, or is given a range of them on offer, is no such fact: whoever calls it gives them, and the walk of a held range asks that of every call (middle/opt/owning). |
| `knows asked` | 2064 | Whether a function knows what its entry asked: only such a function is called under conditions. |
| `is said` | 2068 | Whether a condition holds where these facts do: it is one of them, or one of them says it. No entry asks it then (16 R19). |
| `range says` | 2073 | Whether a range of items a function owns says a condition. Its first number and its last lie between 0 and the count of the list, as the walk of ranges asks of every call (middle/opt/owning), so each of them is a word. |
| `condition handed` | 2078 | A condition a function knows of its parameters, said of what a call gives for them; none where it gives a number written, or nothing. |
| `place handed` | 2103 | The place a call gives for a parameter. |
| `owns items` | 2109 | Whether a fact says that the function owns the items of a list, or shares them. |
| `known faults` | 2123 | A function that knows what its entry asked (16 R19) calls itself only with each parameter it knows itself, or moved by a number from itself: what the entry asked at the first and the last value of the parameter then holds in every round (a turn moves it by its rows). Who calls it is a fact of the program, read from its calls (`known callers`, optimiser.md), given as `told`: the callers of every such function that say less (`callers otherwise`). |
| `moved fault` | 2130 | — |
| `moved by number` | 2138 | — |
| `known text` | 2144 | What a bounded round knows, as its printer writes it after its result; nothing when it knows nothing. |
| `known fact text` | 2149 | — |
| `moved text` | 2172 | By how much a place is moved, as the printer writes it after the place: nothing for 0. | 1.1.68.172 |
| `mname text` | 2179 | The printed name of a function of M. |
| `made parts text` | 2208 | — |
| `made as text` | 2211 | — |
| `set named` | 2217 | 801 | A set of features in a name: each mask as its word and its bits, joined by `+`; the set of none as `none`. |
| `kind fixed text` | 2222 | 806 | — |
| `form fixed text` | 2225 | — |
| `ways text` | 2229 | The form of a region: the code of each axis (`way letter`). |
| `way letter` | 2235 | An axis gone along in part is `a`, whole `e`; one given in part `w`, whole `g`, or with its n numbers and the k its rows start at `r{n}x{k}`; a fixed one `f`. No two ways have one code. It is a part of the symbol of a copy made for forms (`mname code`), so it holds letters and numbers alone. |
| `parts apart` | 2244 | Each way of a region with the parts of it, those after its tensor. |
| `gone counts` | 2249 | The counts of the axes of a region gone along, in their order: the space of a walk over it. The parts of such an axis are its first place and its count. |
| `given counts` | 2253 | The counts of the axes of a region given to the function at each place, in their order: the sizes of the tensor it is given. |
| `axis given` | 2257 | The size a region gives for one axis of the tensor: none for an axis that is gone. |
| `way parts` | 2265 | The number of atoms a region of these ways is made of after its tensor: two for an axis with a range, one for a fixed axis. |
| `gone way` | 2269 | Whether a region goes along an axis taken so, a part of it or the whole. |
| `given way` | 2275 | Whether a region gives an axis taken so to the function, a part of it or the whole. |
| `way key` | 2279 | The part of the key of a copy made for forms that a way of an axis makes: which it is, then what it holds. |
| `way code` | 2288 | The number the runtime reads the way of an axis by (core/entries.ll): gone along, given or fixed. |
| `parts of way` | 2296 | — |
| `whole text` | 2305 | A region made of every axis of its tensor is printed with `!`: its form is known. |
| `held text` | 2309 | The printed form of a place with how it is held. |
| `mplace text` | 2313 | The printed form of a place. |
| `label text` | 2333 | The printed form of a label. |
| `path steps` | 2347 | The steps of a path, the first first, before those given. |
| `mark text` | 2353 | What the ways a join is written for bring of a mark: its number, or that it is asked. |
| `reused text` | 2358 | The operands a row reuses, is lent or stores, by their places. |
| `shape text` | 2367 | A part of a constructor is printed bare; of a tuple, a list or a tensor with its kind. |
| `mtype text` | 2377 | The printed form of how a value is held. |
| `cell deed text` | 2396 | — |
| `lane op text` | 2404 | — |
| `atom text` | 2416 | The printed form of an atom. |
| `atoms text` | 2427 | The printed forms of atoms, separated by a space. |
| `mcall text` | 2431 | What a call reaches, what it is given, and that it was asked before when it was. |
| `mcallee text` | 2435 | The printed form of what a call reaches. |
| `sig text` | 2441 | What a call through a function value knows of the reals, when it says any. | 1.1.68.168 |
| `place kind text` | 2446 | — | 1.1.68.168 |
| `operation name` | 2454 | A row of the registry as it is printed: by its name, which stays when rows are added before it. | 1.1.68.169 |
| `variables text` | 2460 | The variables a comparison hangs on, as they are printed. |
| `room text` | 2463 | — |
| `rhs text` | 2475 | The printed form of the right side of a let. |
| `crossed text` | 2529 | The variable a crossing is of, when it is of one. | 1.1.68.168 |
| `ask mapped` | 2534 | What is asked of a shape, each atom put by `f`. |
| `size mapped` | 2542 | A size asked given to a function; none stays none. |  |
| `asked size text` | 2547 | A size asked of an axis; `*` where none is. |  |
| `ask atoms` | 2551 | — |
| `ask text` | 2558 | — |
| `loop text` | 2567 | — |
| `loop step text` | 2574 | — |
| `loop place text` | 2581 | — |
| `place axis text` | 2588 | The whole of an index of the space; a part of one, plus its first place; a fixed index after `@`. |
| `arg text` | 2594 | A type standing as an argument: in parentheses when it has arguments of its own and is not written between brackets. |
| `loop out text` | 2599 | — |
| `number text` | 2609 | One number of all the elements is spelled by its fold; any other place of it as a place. |
| `folded text` | 2613 | The fold of an output in the printer, after its place. |
| `fold word` | 2618 | — |
| `scalar word` | 2625 | The spelling of a row of the table of scalar operations in the printer. |
| `holders text` | 2650 | The printed form of whether the build knows one holder or the run asks. |
| `elem text` | 2654 | The printed form of how an element of a tensor is held. |
| `element number` | 2663 | The number of a kind of element, as the runtime numbers them (core/entries.ll): a whole number of 2^w bytes is 2w, one more when it has a sign; then `Real`, then a counted value. |
| `element bytes` | 2670 | The bytes of an element of a kind: a whole number its own, a `Real` or a counted value a word. |
| `lanes bytes` | 2676 | The bytes of a value of lanes: its lanes times the bytes of their kind; none for any other type. |
| `kind code` | 2685 | The part of a key a kind of element makes: which kind it is, then what it holds. The number the runtime knows a kind by (`element number`) is another fact, and no key is made of it. |
| `fixed code` | 2693 | The part of a key that what a copy is made for at a variable makes, in the same way. | 1.1.68.168 |
| `made for` | 2700 | What a copy is made for at a variable, as a word of letters and digits, one for each: a part of the symbol of the copy and of its printed name. |
| `rhs kinds` | 2706 | The kinds of the elements an operation reads, writes, makes or is asked the shape of. |  |
| `step kind` | 2719 | — |  |
| `out kind` | 2724 | — |  |
| `kinds of fn` | 2728 | The kinds on the types of a function and on the elements it works on. |  |
| `body kinds` | 2733 | — |  |
| `type kinds` | 2739 | The words of `project kind` (FR-COMP-006 point 2); `bin` says what `app` does. |  |
| `elem counted` | 2748 | Whether an element is held as a counted value: one of a counted kind, or of a kind not known. |
| `elem known` | 2755 | Whether a function knows how the elements of a kind lie: any but those of a kind a variable of its signature stands for, which the runtime reads at the kind the tensor keeps. |
| `elem lent` | 2762 | Whether an item of a list of this kind can be read with no holder: one that lies there as the value it is. A number of a kind is made a value by the read, and one of a kind a variable of the signature stands for is given by the runtime, with its holder. |
| `elem signed` | 2767 | Whether an element of a kind is read widened by its sign: a whole number of a kind with sign; the bits of a Real and a counted value are read as they lie. |
| `made text` | 2772 | The printed form of how a tensor is made. |
| `size written text` | 2782 | — |  |
| `axes text` | 2786 | The printed forms of the axes of a tensor access, separated by commas. |
| `rank text` | 2790 | That a list is read; what the axes said of a tensor leave out: nothing when they are all; else how many the type writes, or that it writes none. | 1.1.68.172 |
| `axis text` | 2796 | The printed form of one axis of a tensor access. |
| `size text` | 2801 | — |
| `ends text` | 2167 | How a printer writes what a range leaves of its block. |
| `going text` | 2805 | How a kept axis goes, in the print of M: `along` or `whole`. |
| `test text` | 2809 | — |
| `kind text` | 2823 | The word of a kind as the dump writes it, nothing for a signature written without one. |
| `body written` | 2835 | What a form of a body is written as, with the forms inside it in their places (`text of tree`). | 1.1.68.176 |
| `case written` | 2849 | What a case of a choice is written as, its body in its place. | 1.1.68.176 |
| `other written` | 2852 | The same of the body taken by any other value; nothing when there is none. | 1.1.68.176 |
| type `MSeen` | 2860 | Each variable is defined before its uses on its path and once on it; each `Jump` goes to a `Join` that encloses it, with as many atoms as the join has parameters. What the walk sees on a path: the places defined, and the joins in reach with their number of parameters. |
| `verify m` | 2862 | The faults of a function of M: places defined twice or used before they are defined, jumps outside their join or with the wrong number of values, bad field places and tail calls not written. A place defined with two types in one function is a fault too (`typed faults`). |
| `comparisons left` | 2870 | The comparisons whose row hangs still on a variable: the first pass of stage 8 decides each (16 R17), so one after it is a fault. |
| `comparison left` | 2874 | What is said of one statement: of a comparison still undecided, its row and its variables. |
| `labels twice` | 2880 | A label defined twice in a function is a fault: the passes after the lowering find a join by its label. |
| `join defined` | 2886 | The label a statement defines: a join's, else none. |
| `Defined` | 2892 | The places a function defines, each with its type, and those it defines again after the first time. |
| `defined once` | 2894 | — |
| `typed faults` | 2900 | The places of a function defined with two types: each definition is compared with the first one (`Unread` holds no value); the passes after keep their facts by place. With the same table it says a tensor read as a number (`tensors as numbers`). |
| `SlotsSeen` | 2914 | Three things are done to a slot: it is taken, given to another slot, or let go, for which its holders are counted by its type; and of the slots that may hold a block, one is given to the value that would be made in it, which asks whether there is one (`Reuse Asked`). A slot is taken only in an arm of a choice on a number that is a parameter of the join it is one of: that number says which slots the way to the join filled. What the walk sees on a path: the numbers beside each slot, those a choice around asked, and for each join around which of its parameters are slots. |
| `slots kids` | 2916 | — |
| `slot faults` | 2925 | — |
| `slot read` | 2939 | — |
| `CellRow` | 2947 | A cell: its place, what it holds, whether it may hold nothing, and how many times it is written in the text; the number of the cell that is asked whether it holds something, itself or the first of its line; and, of that first, the numbers of those opened beside it. |
| `CellFault` | 2951 | What cannot be of the cells of a function: a read of one that not every way to it has written; a deed done to what the function opens as no cell; a number with no cell; a join whose needs were not found; the first cell of a line written where one beside it is not. Each is said as an internal error, and no code is made of such a function. |
| `CellTable` | 2954 | The cells of a function by their numbers, which follow the order they are opened in; the number of each; for each answer to whether one holds something, that of the cell; and what is wrong of them. |
| `CellSought` | 2957 | What a place is to a table: a cell of it, a cell of the function that the table leaves out, or no cell. |
| `cells of` | 2959 | — |
| `let of cell` | 2962 | — |
| `cell noted` | 2967 | — |
| `fault of cell` | 2983 | — |
| `cell opening noted` | 2986 | — |
| `cell row` | 2989 | — |
| `deed noted` | 2995 | What a deed done to cell k adds to the table, where its value goes to place q. |
| `cell sought` | 3001 | — |
| `WrittenOn` | 3009 | The cells written on every way to a point, those written on some, and those that some way emptied by a deed of their own: what the answer of the first cell of a line says is not true of these. |
| `CellsWritten` | 3012 | What a walk forward finds: the number of the next part of a set; what the ways to each join wrote; and what is wrong. |
| `cells written` | 3015 | One walk, a join after the code that jumps to it: then every way to it is known. A join no way goes to has no line. |
| `written after` | 3018 | — |
| `answer of cell` | 3037 | The cell whose answer a choice asks; none when it asks something else. |
| `test answer of` | 3043 | What such a choice says of the cell on the way of a test: that it holds something, that it does not, or nothing. |
| `rest answer` | 3050 | The same on the way of what no test names. |
| `arm walked` | 3056 | — |
| `empty cell` | 3064 | The cell a choice asks (`asked`), on a way where the answer is that it holds nothing. |
| `cell asked for` | 3070 | The cell that is asked whether cell k holds something. |
| `cell taken as` | 3074 | The type of what is taken out of a cell: a slot, where it may hold nothing. |
| `no cells` | 3080 | A function with no cell. |
| `line known` | 3084 | What the answer of cell k says: of the cell, and of those beside it, as each is written before it; but not that one holds something which some way emptied apart from it. |
| `cells beside` | 3089 | — |
| `cell known` | 3094 | — |
| `cell emptied` | 3102 | Cell k emptied by a deed of its own. |
| `key known` | 3108 | — |
| `written by` | 3113 | — |
| `deed written` | 3122 | What a deed done to cell k leaves written. One taken out as a slot may be empty, so it asks nothing of the ways before. |
| `put alone` | 3131 | The first cell of a line answers for those beside it, so it is written last. |
| `cell read` | 3136 | — |
| `way written` | 3142 | A way to a join: what every way wrote is less what this one did not, and what some way wrote or emptied is more. |
| `cell faults` | 3153 | What is wrong of the cells of a function, in the order of its text. A read is right where every way to it wrote the cell, or where a choice asked that it holds something. |
| `cell fault text` | 3160 | — |
| `cell strays` | 3169 | A cell is no value: nothing is given one, and none is put in another. So code that runs beside its function never sees it. A note of one is of what it holds. |
| `deed gives` | 3176 | The value a deed gives a cell. |
| `cells given` | 3181 | — |
| `is cell` | 3184 | — |
| `said both ways` | 3191 | The places a function says to be a list and a tensor. The two lie in memory each its own way, so a size asked of one as if it were the other reads another word of its block (`AxisAsked`). |
| `listed places` | 3197 | A place read as a list, put with those met. |
| `said wrongly` | 3201 | The fault of a place asked for an axis of a tensor when it is a list; faults before it are kept. |
| `typed axis` | 3209 | What the type of a place says it is: a tensor of numbers has a type of its own; a list and a tensor of values are counted blocks both. |
| `axis known of` | 3214 | What a fact the entry of a bounded round asked says of a place. |
| `axes said of` | 3223 | What a form of a body says of the places it makes, reads, writes and asks. |
| `tensors as numbers` | 3233 | A tensor where a number is read: an operand of a step of a loop, a place a value gives, a place of an axis. Its word is the address of its block, so a gap of the lowering is an internal error and no program (law 5; FINDINGS E582). |
| `step numbers` | 3241 | The atoms a step of a loop reads as numbers. |
| `arg number` | 3248 | The atom of an operand of a step, none for the value of a step before. |
| `tensor as number` | 3252 | The fault of one atom. |
| `defined held` | 3258 | The place and type a site of M defines. |
| `place of held` | 3264 | The place of a parameter, with how it is held dropped. |
| `body faults` | 3267 | The faults of a body: `hand down` hands each body what is seen on its path, the places defined and the joins in reach (`seen kids`), and each form is checked against it (`seen faults`). |
| `seen faults` | 3271 | The faults of one form of a body, by what was seen above it. |
| `seen kids` | 3283 | The bodies directly inside a form, each with what is seen there: a place after the form that defines it, the parameters of a join in its code, the join in what follows it. |
| `rhs atoms` | 3293 | The atoms a right side reads. |
| `note atoms` | 3327 | The value whose holder is noted or taken off. |
| `axes atoms` | 3332 | The atoms the axes of a tensor access hold. |
| `axis atoms` | 3335 | The atoms one axis of a tensor access holds: its index, or the start and end of its range. |
| `row fault` | 3346 | A row operation whose number names no row of the registry: every stage after the lowering reads the row (how it takes and hands its operands, whether it acts, what it stops), so none of them can be right; stage 5 makes none such (`carried row`), so one is an internal error of the stage that made it, said at its place. Or one that takes an operand another way than its row: the holder it gives would be let go by nobody, or by both. Or one of fewer operands than the row has, or more: its entry would read what nobody gave it. |
| `take before` | 3354 | How the row of a call takes an operand: one stage 8 lends is one the row takes. |
| `part fault` | 3360 | A part of a record read or written at a place no type gives; a list read at other than one index, or written, which no list is. |
| `lanes fault` | 3382 | Lanes held by what makes them (A186): an operation on lanes gives lanes of a kind of whole number, 1 to 64 of them (FR-COMP-034 point 10); lanes are made by an operation on lanes or are the value of another place; a pick writes its positions, lanes given are one word each, a read of a tensor has its four operands. |
| `loop faults` | 3401 | A loop that reads what it cannot: a step that reads a step not before it, an output of a step the loop has not, an axis the space has not; a loop with no output; one that takes the block of a tensor it reads past the element. |
| `renewed faults` | 3413 | An output that takes the block of a tensor writes over its elements while the loop runs: each read of that tensor is of the element the loop is at and of the kind written, and no other output names it (16 R9). Stage 9 reads it through the output. |
| `taken faults` | 3422 | A tensor whose elements a loop takes is read by one read and named nowhere else, at a place that is every index of the space once and each alone, and its elements have holders (16 R28). |
| `take faults` | 3425 | — |
| `stores step` | 3434 | Whether an output stores the value of step k. |
| `each index once` | 3438 | Whether a place is every index of a space of n axes once, and each alone. |
| `index whole` | 3445 | — |
| `read past element` | 3450 | — |
| `step faults` | 3456 | — |
| `number faults` | 3463 | What a loop works out is a number (06, elements of any kind): it reads and writes elements of any other kind, and does no operation on them. |
| `place faults` | 3468 | — |
| `index sized` | 3477 | Index k of the space has a size, an atom of its own (`MLoop`), never no value. |
| `index of place` | 3482 | — |
| `twice placed` | 3490 | A new tensor a loop makes has an axis for each index its place takes: at one index for two axes, nothing would write the other elements. A tensor read or written where it lies is gone along its diagonal there (FR-COMP-031 point 17). |
| `twice met` | 3496 | The first of some indices that stands again after it, said. |
| `indices of place` | 3503 | The indices of the space a place on the axes takes, axis by axis. |
| `every element` | 3507 | Whether a place on the axes is every element of its tensor once the loop has ended: each axis the whole of an index, and no index at two of them. |
| `whole axis` | 3511 | Whether an axis is taken whole, along an index. |
| `arg faults` | 3516 | Every `arg` of a read is said at it, but those of the read that is the collection of a map; the kids of that read are read as any other (FR-COMP-010 point 3). |
| `out faults` | 3521 | — |
| `folded faults` | 3525 | A fold is an operation too. |
| `mout faults` | 3530 | The faults of the place of an output and of its fold (`fold faults`). |
| `fold faults` | 3538 | An output folds exactly when its place lacks an index of the space (06), and one number has the place of no index. |
| `indices lacked` | 3546 | The indices of a space of `rank` indices that a place does not use: those an output folds (06). |
| `last fault` | 3555 | A call whose value is given back at once is the last act, a tail call (16 R1): nothing may be written after it. |
| `given back` | 3563 | Whether a body only gives back the value at place p, itself or by jumps to joins that do. |
| `atoms faults` | 3571 | The faults of the atoms a form reads, that is those used before they are defined or read from the place nobody reads. |
| `atom fault` | 3575 | The fault of one atom: a variable that is the place nobody reads, or one not defined yet on the path. |
| `jump fault` | 3583 | The fault of a jump to a label with no enclosing join, or with a number of values that is not the join's parameters. |
| `MRules` | 3590 | The rules a function of M is read against: those of its form, and those of who holds each value (stage 8, `own`). |
| `rules word` | 3593 | The word of the internal error a broken rule is said with. |
| `m faults` | 3599 | The faults a verifier finds in a function, each said as an internal error of the rules it breaks, at the place of the declaration its function comes from. |
| `unit of sym` | 3607 | The function of the source a name is a unit of: a lambda inside it, or the code of an `idem` one. A unit is written in the variables of that function, so where the function names a unit of its own, a variable of either is the same variable (16 R17); any other name says its kinds (`ForKinds`). | 1.1.68.173 |
| `name sym` | 3620 | The symbol a function is written under: a lambda, a variant, the code of an `idem` function and a copy are of the symbol of the function they come from. |
| `mname code` | 3651 | A name of M as a code, one for each name: a letter for its constructor, its numbers each closed by a dot, then the codes of the names it holds. |
| `added params` | 3684 | The parameters a copy that takes the items of a list has before those of the function it is written from: the count of the list and the truth value that goes with its items. They come first, as what a function value holds comes before what it is called with (16 R21). |
| `callees` | 3689 | The names a body calls, makes a function value of, or gives back as its code: every function of the program it can reach in one step. |
| `rhs names` | 3693 | The functions of the program an operation names. |
| `named here` | 3702 | The names the first form of a body calls or makes a function value of. |
| `calls here` | 3709 | The functions a body calls by name. |
| `calls mapped` | 3717 | A body with the name of each call of a function of the program as `f` says, given what it is given. |
| `call named` | 3720 | — |
| `calls written` | 3725 | A body with `f` on each call it makes, in the last place or not. |
| `closures here` | 3731 | — |
| `code named` | 3738 | The function whose code a name runs: that of a call that keeps its values is the code of the function itself, with those values lent. |
| `copied from` | 3744 | The functions a copy was made from: its name with each one of its layers taken off. |
| `layers off` | 3767 | The function a layer was put on, and that layer on each function it was itself made from. |
| `forms made from` | 3772 | The function a copy for the forms of its regions was made from: of a copy for forms, its function; of a copy of one for the kinds of its elements, made after it (16 R17), the same. |
| `forms removed` | 3780 | The function a copy for forms was made from, with the kinds of a copy for kinds made of it kept, and the forms: each parameter of that function, by its number, with the ways of the axes of its region. |
| `forms widened` | 3792 | The sets of the wider forms of the instructions a variant of one group names (16 R18, the sets): for each number of groups a form of one of them has, widest first, the needs of the variant with each instruction in its form for that many groups where it has one, as it is where it has none (that one is done for each row). A variant `by g` names its form already: none. |
| `form taken` | 3802 | Instruction i with the needs of its form for k groups, when it has one. |
| `variant row` | 3809 | The row of the registry an instruction of processor c in a statement of a variant is, with its forms; none for any other statement. |
| `writes taking` | 3815 | Whether a name is one the taking of lists writes a function under. |
| `is unmet` | 3823 | Whether m is the round a loop goes on in when its tests do not hold (`UnmetOf`), or a copy of it: the function under each of its layers is the first it was copied from. |
| `functions renamed` | 3829 | A body with `f` on each name `callees` finds in it. |
| `rhs named` | 3835 | A right side with a function on the name it calls or holds. |
| `params before` | 3842 | How many such parameters a function has before those of the code under its layers. |
| `closed name` | 3855 | Whether a name is of what the steps that close a function make (16 §2): its closed form, the bounded and the checked copy of its round, and the round of one row its turns leave; and the round left beside such a one, or cut from it. The code of such a function is final but for what it calls: it is opened into none, copied for none and closed no more. |
| `variant groups` | 3864 | The groups a variant takes at once (its `by`); one for any other function. |
| `variant needs` | 3873 | What a variant needs of the processor: the instructions of its processor it names, each as it runs, on as many groups at once as the variant takes (a variant `by g` keeps the body written for one group, and a turn of g rows opens it for g, FR-COMP-034 point 6); a function that is no variant has no needs to give. |
| `lane instruction` | 3878 | The instruction of a processor a statement of M names, if it names one. |
| `lent params` | 3884 | The parameters a function reads for every call of it, by its name: those its callers keep. The items it takes are its own, whoever holds the list. |
| `params past` | 3895 | The parameters of g that are not j, where a copy of g that takes the items of j has them. |
| `loop renewed` | 3900 | The variables whose blocks the outputs of a loop renew: all of them, or those the build knows have one holder. |
| `sole renewed` | 3903 | Those of them the build knows have one holder (`Renew Sole`): the ones the verifier of the holders checks (E422). |
| `variables ended` | 3906 | — |
| `taken place` | 3911 | — |
| `said sole` | 3917 | The variables an operation takes the block of with no question, as it says each has one holder (`Sole`). |
| `renewed place` | 3927 | The variable an output renews, when its holders pass the test given. |
| `valued names` | 3933 | The functions a body makes a function value of, and every lambda: each is reached as a value. |
| `value names` | 3936 | The name a form makes a function value of, if it does. |
| `asks nothing of the run` | 3941 | A shape read is a value; a check of sizes may stop the run. |
| `atom held` | 3948 | How an atom is held, by how each variable is: a variable as it was bound; a number a word; a real its bits; unit; any other constant a counted value. |
| `cannot act` | 3960 | An operation that makes a value and does nothing else: no call, no row of the registry that acts or may stop the run (its row says it, 16 R6), no write, no read that can stop the run. |
| `row cannot act` | 3980 | Whether row k neither acts nor stops. A row the registry lacks is refused by the verifier of M after this stage (`row fault`); until then it is taken as one that may act, the reading that folds nothing. |
| `numbers scalar` | 3987 | A row of the registry that neither acts nor may stop the run. A row of the table of scalar operations on numbers each in a word gives a word and never stops (a division by zero gives 0, back/lir/expansion), whatever the row does on other operands. |
| `number held` | 3992 | — |
| `lanes cannot act` | 3999 | A shape read is a value; a check of sizes may stop the run. An operation on lanes acts on nothing; one that reads a tensor may stop the run at a place outside it; a write of lanes acts on its tensor. |
| `site changed` | 4006 | — |
| `rhs changed` | 4014 | — |
| `makes block` | 4022 | Whether a statement gives a block that no other place names: a value made there (`makes new`), or a part of the tuple of outputs of a loop, each of which is such a value. |
| `rhs handed` | 4029 | The atoms of a statement whose block its value, or what it acts on, may hold after it. An element that is a number gives no block on; one that is a value is held by the tensor it is written in. |
| `element handed` | 4039 | — |
| `out handed` | 4044 | — |
| `param standing` | 4050 | The place among the parameters of the one an operand is; none for any other. |
| `atom place` | 4055 | The place an atom is, if it is one. |
| `counter param` | 4061 | Whether n is a parameter of f that holds an `Int`. |
| `words given` | 4066 | The words f takes, by place, but its counter: each round has them as the first (ranges, `moves by one`), so a step of the loop reads them as they are. The value a function given to a map takes from around it is one of these. |
| `word held` | 4072 | Whether a value of the type is a number or a truth held as a machine word, with no tag. |
| `param at` | 4079 | The number of the parameter a place is. |
| `param said` | 4085 | The number of the parameter an atom is. |
| `row stops` | 4092 | A row stops when the registry says it may, but for an operation of the table of scalars giving a word, which never stops (a division by zero gives 0, back/lir/expansion), whatever the row does on other operands (a text, a tensor). |
| `word given` | 4098 | — |
| `merely gives` | 4106 | Whether a statement that gives a value of type t does nothing else: it cannot act, whatever it reads (`cannot act`), or it is an operation of the table of scalars giving a word. |
| `arm going` | 4112 | The one arm that calls the round; none when no arm, or more than one, does. |
| `calls round` | 4118 | Whether a body calls the round, at its end. |
| `atom varies` | 4122 | Whether an atom is one of some places. |
| `calls sent` | 4128 | Every self call of n sent to `to`, with the parts read once after its arguments. |
| `is constant` | 4133 | Whether an atom is a constant of the program, not a variable. |
| `lanes shape` | 4139 | The kind and the number of the lanes of a type of lanes. |
| `one for places` | 4148 | Whether one reading of a right side stands for many places when its operands are the same at all of them (16 R18): it works out a number, or reads a size. So does a row that reads a word of the runtime that other threads write at any moment (`ToldAt`): no program can rest on the moment such a word is read, and no statement of a stretch writes it, as each is of a kind whose work is known (stretches, `rhs work`). |
| `only tail` | 4157 | Whether every self call is the last act, and no value of the function itself is made in it. |
| `not last self` | 4160 | The mark of a form that calls the function itself not in the last place or makes a function value of it. |
| `round named` | 4167 | The round f under name m, its calls of itself calls of that name. |
| `self called` | 4171 | Whether an operation is a call of the function n. |
| `is self` | 4178 | A name of the function or of its round. |
| `truth arms` | 4182 | The two arms of a choice by a truth value, each with the truth it is taken on. |
| `regions remade` | 4188 | The regions of the parameters ps that the forms fs take apart, made again from their parts before a body. |
| `forms by number` | 4194 | The forms of a copy by the number of the parameter each is of. |
| `region remade` | 4197 | — |
| `atoms of parts` | 4204 | The atoms of the parts of the value in an atom with head h, as many as h has. |
| `part atom` | 4208 | The part j of the value in an atom with head h, as the place it is read into. |
| `part kind` | 4213 | How part k of a constructor holds a real: in its 64 bits where its type is written `Real`. |
| `first node` | 4220 | The first node of the function a name calls: a name of `LentOf` whose code is not made yet (`calls lent` names each call before it makes the versions) is that of the function it lends to. |
| `made numbers` | 4226 | What a copy is given for one parameter, as numbers. |
| `made key` | 4230 | What a value is made as, as a number: a tuple, or one more than the symbol of its constructor. |
| `mname key` | 4236 | A name of a function of M as a number, by its kind and its parts. |
| `named as` | 4265 | — |
| `place set` | 4269 | The place a statement gives a value. |
| `statement put` | 4275 | One statement before a body. |
| `lies plain` | 4279 | Whether an element of this kind is written with no holder to count. |
| `kind bits` | 4285 | The bits of an element of this kind where it lies. |
| `place guards` | 4290 | The tensors a write at a place must be made apart from: every tensor the loop reads at another place. A write by a value is made apart from none. |
| `read guard` | 4295 | 881 |
| `block known` | 4302 | The tensor whose block an output is known to write: one taken from its one holder, or one written where it lies that is never made apart. Where the run counts the holders, or asks whether two tensors have the same data, the block written may be a new one. |
| `one place` | 4310 | Two places of a loop of n axes that name one element: equal, or both the element the loop is at. |
| `at element of` | 4313 | 892 |
| `whole kind` | 4322 | The kind every scalar step of a body is written at: a whole number of 64 bits. An `Int` is one outside a loop too (FR-COMP-031 point 3: the same rows, the same wrapping, `/` and `%` by 0 give 0), and a truth value is 0 or 1, which `and`, `or`, `xor` and an order give alike at this width. |
| `tensor of write` | 4325 | The tensor a write of an element or of lanes writes. |
| `word number` | 4331 | Whether a type is a word of an `Int`. |
| `pathed` | 4338 | A label of a join the lowering makes, on a path of a decision tree: the same label on another path is another join. |
| `rhs given` | 4344 | The right side with the atoms given for its own, in the order of `rhs atoms`. The atoms of a form that takes each at one kind only are put by what they were. |
| `put beside` | 4363 | The table with an atom given in the place of another. An atom read n times is one row, not n. |
| `set of names` | 4367 | A set of names, by their keys: whether a name is in it is one search, however many it holds. |
| `name put among` | 4371 | The set with one name more. |
| `name among` | 4375 | Whether a set holds a name. |
| `number under` | 4379 | The number a table by names holds under one of them. |
| `self tail at` | 4385 | Whether a statement is a last call of function n, asked of its own body. |
| `applied widths` | 4391 | The number of arguments each application of a value of a piece gives. |

When you change a function, change its row.

**Why a label carries the path of the decision tree (FINDINGS E441).** The tree writes the guard of an arm on every path that reaches it, so the code of a guard is lowered once for each path, and a join it makes (a choice, `and`, `or`) is written as many times. The passes after the lowering find a join by its label, so a label names one join in its function: each case of a test adds its number to the path (`branched`), a join the lowering makes takes that path in its label (`pathed`), and the verifier says a label defined twice (`labels twice`). A place may be defined on two paths (the layout gives it one slot); a label may not, since a jump must find one join. Not chosen: a guard lowered once as a join of its own, which cannot go on to the code that follows it on each path; passes that find joins by scope, four passes made to know what one label can say.

**Why `and` and `or` on truths are a choice (FR-COMP-013 point 2, FINDINGS E435).** The right operand is not evaluated when the left decides the result. Which value of the left decides is data of the operation, `left decides` in the table of scalar operations (its absorbing value: false for `and`, true for `or`); `call class` reads it for a call of two truths and the node is a choice on the left operand (`decided code`), with a join when the value goes on to code, as a match. Not chosen: a condition on the names `and` and `or` (law 4: the cases differ in data); a function of the prelude that takes the right side as a function value (a closure made at every `and`); the same on whole numbers and tensors, where the operations work on bits and every bit is one result, so both sides run.

**Why an agent is made with the mark `waits` of its step.** 06 says the mark `waits` of the step decides whether a step may run on the caller's thread. Stage 6 has the marks (`front/check/marks.ridgun`), so the rule of what a value does where it runs stays there: `step waits` joins the marks of the nodes of the step of each node that makes an agent, by `node marks`, and the lowering adds the answer as the last operand of the call (`waits given`). The runtime keeps it in the agent and reads it where a drain starts. Not chosen: the lowering computing marks of its own, a second home for the rule; and a guess by the size of the step, which the stone forbids.

**Why the key of a constant is made of all of it (FINDINGS E724).** `atom key` is a number and not the atom: two atoms may share one, so whoever asks a table by it compares the atoms after. That is right with any key and quick only with one that tells most atoms apart. The length of a text does not: codes, dates and names are of one length by the hundred. So a text is found by a hash of all its bytes (`text hashed`), a literal by its kind and its value. Not chosen: the number of the constant in the pool, which is made at stage 9, after the passes that ask; a map ordered by the text, a second kind of table beside that of every other atom.

## The order of places
A set or a table by places, labels or atoms is kept in the order they have themselves: by kind, in the order the type names them, then by the numbers inside. Until 1.1.68.193 they were found by a number mixed from those parts, so a constructor added in one file moved the order in which another function let go of its values, and with it the text of that function and its part of the cache (FINDINGS E1032). The order is written by every constructor, so a new kind of place is refused until it has its place in it. Two things rest on it: the same function gives the same text whatever stands elsewhere, and two places are one key only when they are equal, so no row holds a list to be searched. Not chosen: a hash that takes only the parts that do not move (two places that differ in the others would then meet in one row); a table of numbers for the places of each function (one more thing each pass would carry and renew).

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
| `step atoms` | mir.ridgun | 592 | — |
| `loop place atoms` | mir.ridgun | 598 | — |
| `arg atoms` | mir.ridgun | 610 | — |
| `out atoms` | mir.ridgun | 615 | — |
| `mout atoms` | mir.ridgun | 618 | — |
| `loop text` | mir.ridgun | 1095 | — |
| `loop step text` | mir.ridgun | 1098 | — |
| `loop place text` | mir.ridgun | 1104 | — |
| `arg text` | mir.ridgun | 1117 | A type standing as an argument: in parentheses when it has arguments of its own and is not written between brackets. |
| `loop out text` | mir.ridgun | 1122 | — |
| `number text` | mir.ridgun | 1130 | One number of all the elements spelled by its fold; any other place of it as a place. |
| `folded text` | mir.ridgun | 1134 | The fold of an output in the printer, after its place. |
| `fold word` | mir.ridgun | 1139 | — |
| `scalar word` | mir.ridgun | 1146 | The spelling of a row of the table of scalar operations in the printer. |
| `loop faults` | mir.ridgun | 1566 | A loop that reads what it cannot: a step that reads a step not before it, an output of a step the loop has not, an axis the space has not; a loop with no output; one that takes the block of a tensor it reads past the element. |
| `step faults` | mir.ridgun | 1586 | — |
| `place faults` | mir.ridgun | 1592 | — |
| `index sized` | mir.ridgun | 1601 | Index k of the space has a size, an atom of its own (`MLoop`), never no value. |
| `arg faults` | mir.ridgun | 1638 | Every `arg` of a read is said at it, but those of the read that is the collection of a map; the kids of that read are read as any other (FR-COMP-010 point 3). |
| `out faults` | mir.ridgun | 1644 | — |
| `mout faults` | mir.ridgun | 1647 | The faults of the place of an output and of its fold (`fold faults`). |
| `fold faults` | mir.ridgun | 1655 | An output folds exactly when its place lacks an index of the space, and one number has the place of no index (06). |
| `indices lacked` | mir.ridgun | 1663 | The indices of a space that a place does not use: those an output folds (06). |
| `element number` | mir.ridgun | 1184 | The number of a kind of element as the runtime numbers them (core/entries.ll): 2w for a whole number of 2^w bytes, one more with a sign, 8 for `Real`, 9 for a counted value. Here, beside `MElem`, since the key of a copy made for kinds reads it as well as the layout (law 3: one numbering of kinds; it was in back/runtime/entries). |
| `width rank` | mir.ridgun | 1210 | w for 2^w bytes. |
| `kind code` | mir.ridgun | 1218 | A number of its own for each kind: the runtime's number, and 10 + k for variable k of a kind not known (16 R17). The key of a copy made for kinds and its name in the code. |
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
| `loop form` | lowering.ridgun | 1777 | What an expression is in the body of a loop over elements. |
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
| `reads once` | lowering.ridgun | 2062 | Each tensor read at its numbers once. |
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
| `step pushed` | lowering.ridgun | 2181 | 622 |
| `loop fault` | lowering.ridgun | 2184 | — |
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
| `crossed program` | 37 | — |
| `crossed fn` | 40 | — |
| `view of fn` | 43 | — |
| `types bound` | 46 | — |
| `way held` | 52 | How a place of a type takes a real, when a value of it can be one: 64 bits, a value of the heap, or a value of a variable. A word, a truth value, a tensor are never crossed. |
| `atom way` | 60 | — |
| `call sig` | 72 | How a call takes its n arguments and gives its result: a function of the program as its parameters and its result are held, with the kinds of its name put in; a function value as the call says; a call of the runtime takes and gives values. |
| `values sig` | 78 | — |
| `held for ask` | 82 | The caller holds a value where the function value called says how it takes it. |
| `declared sig` | 92 | How the function a name says takes and gives its values: a unit of the function that calls it, in the variables they share; any other, with the kinds its name says. |
| `sig held` | 101 | — |
| `kinds in sig` | 104 | — |
| `kind given` | 109 | How a place of the callee's variable v holds a real, for the kinds a call names: as the variable of the caller that stands for it, a real when the type is, else a value. |
| `registry ways` | 120 | How a row of the registry takes and gives reals: in 64 bits where every type the row has says `Real`; a row for several types takes values. |
| `row ways` | 130 | How a row takes and gives reals given its operands: one that reads or writes an element of a region as the elements of the region are held (16 R16), any other as its types say. |
| `region elem` | 139 | The kind of the elements of the region given first; a value when no region is. |
| `where real` | 146 | — |
| `fun gives` | 151 | — |
| `rhs wants` | 156 | What a right side asks of each of its atoms, in the order of `rhs atoms`. |
| `values wanted` | 178 | Each operand wanted as a value. |
| `written place` | 183 | What is written in a tensor: an element, held as its kind says, or a tensor of them, given to the places the axes leave whole, which is a value. |
| `is tensor place` | 188 | — |
| `width taken` | 194 | What is read at the width of a real is a real, or a whole number, which is made one. |
| `made kinds` | 200 | How each part of a block is held: a constructor says it of each of its parts, and a tuple holds values. |
| `part kinds` | 204 | — |
| `loop wants` | 209 | A loop reads the numbers of its steps and its outputs at the kind of each; its sizes, tensors and places are none. |
| `step wants` | 214 | — |
| `loop kind` | 220 | How a loop holds the value it gives at place k; one it does not give is refused by the verifier of M. |
| `out wants` | 225 | — |
| `cell kind` | 229 | How a cell or a slot holds a real, by the type of what it holds. |
| `rhs gives` | 237 | How a right side gives its value, when it can be a real: what is read at a place of a list, a tuple or a part of a variable's type is a value; a number made of all the elements of a tensor is a real when they are. |
| `is crossed` | 259 | Whether what is held one way and asked another is crossed. Two ways neither of which is a value have no crossing: the types of the two sides do not agree, and the verifier says it. |
| `atom crossed` | 263 | An atom held one way given where the other is asked: a real of the source as its bits or its block, a place as the place it is crossed to. Two ways neither of which is a value have no crossing: the types of the two sides do not agree, and the verifier says it. |
| `crossing place` | 273 | The place that holds q as `want` says: the one seen from here, or the one it is bound at here. |
| `crossing made` | 279 | The statement that crosses q: held in a block, or read out of one. |
| `place way` | 284 | — |
| `crossed place` | 289 | — |
| `with crossings` | 295 | The body `after` with each place its atoms cross to bound before it, unless it is seen from here. |
| `new crossing` | 303 | Whether a value of another way of holding is not made yet from here |
| `atoms crossed` | 310 | The atoms given to places held as the kinds ks say, each as its place asks it. Those past the last place stay as they are, for the verifier to say that more is given than is taken. |
| `crossed body` | 315 | A body with a real held as one wherever its place asks it, and as a value of any type elsewhere. |
| `differs` | 341 | — |
| `bound here` | 344 | Whether a local was bound since the block being read began. |
| `join types` | 347 | — |
| `given crossed` | 354 | The value of a right side at place q of type t: what is given the other way is bound first at a place of its own, and crossed. |
| `tail crossed` | 367 | A call in the last place gives what its caller gives. The runtime gives a value: where the caller gives a real, the real is read after the call, which calls nothing of the program again. |
| `real faults` | 379 | What a function holds one way and gives the other: an atom, the value of a statement, the arguments of a jump, the value given back. |
| `body ways` | 382 | — |
| `param asked` | 401 | How a parameter of a join asks what a jump gives it. A slot is given nothing by a jump whose constructor does not fill it, and nothing is no real. |
| `atoms told` | 406 | Each atom against the way it is asked; and that as many are given as are asked, for the crossings are written pair by pair. |
| `atom told` | 413 | — |
| `value told` | 419 | — |

## `lib/middle/lower/mprogram.ridgun` (91 lines)

A program of M (06, 13 §4): its functions by number and the number of each name. The names are looked up by a key each gives, so a look costs the log of the size of the program. Stage 7 makes it, and each pass of stage 8 reads one and gives one. The functions in their order, by number; the numbers of each key of a name (`mname key`); the names a run starts from: `main` for a program, the exports for a library; and, for each constructor with a part whose type is written `Real`, by its symbol, whether each of its parts is one (03 §7). The program p with the functions given for its own: its roots and its constructors stay. How part k of a constructor holds a real: in its 64 bits where its type is written `Real`.

| Function or type | Line | What it does |
|---|---|---|
| `MProgram` | 24 | The functions in their order, by number; the numbers of each key of a name (`mname key`); of each function with variants for processors, by the number of its symbol, the number of each by its place among them; the names a run starts from: `main` for a program, the exports for a library; and, for each constructor with a part whose type is written `Real`, by its symbol, whether each of its parts is one (03 §7). And how each function takes what it is given, by its number (`mp_modes`). `own` decides it and writes the holders by it (middle/opt/counts, `modes of`); before that it is empty. |
| `GivenFns` | 40 | The function values the copies of 16 R7 are made for (`mp_given`). Each has a number, and the name of a copy holds that number: so a name is as long as the parameters given a value, however deep the values lie one in another, and two names are compared at the cost of that. The functions that lie above a parameter of a copy (`HeldIn`) have their number too. |
| `GivenFn` | 44 | A function value given, and the functions of its tree: itself as it was written, and those of each value it was given in its turn. |
| `WrittenFns` | 47 | Some functions as they were written, by the key of their names, with how many they are. |
| `WalkRefuses` | 51 | What the walk of the ranges of a function refuses, by what the rule is about (`range faults`, 16 R15 and R21): the items of a list, ways that meet and do not hold the same, a part of a range given on, a function made to go over items, a range on offer, and where the handle of one goes. |
| `CallStaying` | 55 | A call that may be opened and stays a call, as a level of the recursion it is in would take more room (16 R23): the place of its value, when the function goes on after it; the function it is in; the one it calls; the most words the first has alive at one point; and how many it would have with the call opened. |
| `BuildRoom` | 59 | The memory of a build for the copies of its program: with no bound; so many bytes, which held every copy asked so far; or so many, which did not hold the copies of these names. Those were not made, and none is made after them. |
| `CopiesMade` | 78 | How many copies each rule made: for a function value given (16 R7), for the form of a region (R16), for the kinds a call fixes (R17), for a call that keeps what it gives (R20); and the rounds `open all` took the functions it walked and those it asked the graph for in them, one as many times as it was, and the most found on one cycle. Of the first two, those made of a body whose rows had been read as groups (`groups read`): a round of such a body is no loop, so each may be a loop lost. How many questions whether a function may wait had yes for an answer because the function was not known (`waits answered`): a range of such a function has parts of one place, as a value held in a record or a list asks. For each copy that would have taken the items of a list and that the walk of ranges refused, what it was refused for: the function reads its items as before, which is right, so this alone says it. And the lists the modes give a function to own because it goes over them (R21), each by the name of the function and the number of its parameter; those whose items are taken are said by the names of the copies. |
| `ParamWhole` | 104 | A parameter only taken apart that stays a whole value (16 R6): the function, the place of the parameter, and what its copies are past: with their statements together and the most they may have, or with the words one has alive at one point and those of the function, which goes on after a call that comes back. |
| `PastCopies` | 105 | — |
| `RowsFewer` | 108 | A variant that rounds run for fewer rows at once than its `by` says, as the registers of the level hold no more: its name, the rows it says and those it is run for. |
| `ValuesNoted` | 111 | A function that notes in its frame values that many ways let go: its name, and the most it notes at once. |
| `CellsFramed` | 114 | A function some cells of which lie in its frame: its name, and how many (`cells given on`). |
| `CallsClosed` | 117 | A function whose calls stay for its size: its name, its statements, and the most one has that is opened. |
| `all staying` | 120 | The calls that stay, all of them. |
| `staying told` | 124 | Those of a program with the ones of function m told anew: `now` are all it has. |
| `copies unmade` | 132 | The names of the copies the memory of the build did not hold. |
| `FnModes` | 139 | How a function takes its parameters: whether each of its own is owned, by position, as a call gives them; and whether each of those of its joins is, by its place, which it keeps whatever parameters a later step gives a join. |
| `mode at` | 145 | The one reading of the mode of a parameter of a function: place j of its modes (`modes of` gives every function of the program a mode for each of its parameters). A place past them is a call with more arguments than the function takes: `mode faults` says it, an internal error of the stage, so what is read here then builds nothing. |
| `program of` | 150 | — |
| `program again` | 159 | The program p with the functions given for its own: its roots and its constructors stay, the numbers of the function values given, and how many copies were made. How they take their parameters is not known: they are other functions. |
| `each fn` | 164 | The program with each function as `f` leaves it, under the name it has: for a pass that reads one function at a time and nothing of the others. Each is given up as the new one takes its place. |
| `with fn` | 169 | — |
| `copy once` | 178 | The program with the copy of a name: the program itself when it has the copy, else what `made` gives of it, which is none for what cannot be copied. Nothing else asks whether a copy was made: the name says all a copy depends on, so which call asks first changes no code. |
| `variant put` | 184 | The table of variants with function k of name m, when it is one. |
| `function left out` | 190 | The program without function k, which is f. |
| `variant gone` | 196 | — |
| `fns of` | 202 | The functions in their order. |
| `fn at` | 205 | — |
| `number of` | 209 | The number of the function of a name, if the program has it. |
| `fn named` | 213 | The function of a name, if the program has it. |
| `body replaced` | 219 | The program with the body of function k replaced. |
| `processor variants` | 225 | The variants for processors of a function: the run chooses among them at start (FR-COMP-034). |
| `keeps calls` | 233 | Whether calls of a function are its own: the run chooses its code, or it knows what its entry asked (16 R19). |
| `chosen by run` | 237 | Whether the run, and not a call by name, may come to a function: a variant of an operation. |
| `program by names` | 244 | The functions a run reaches from the roots, each with the code `code` gives for its name: those of the program in the order they were written, then the copies `code` made, as they are met. A name it gives no code for is left to the verifier. It ends when the names `code` writes are finite. |
| `names walked` | 251 | — |
| `root numbers` | 259 | The roots of the program, by their numbers. |
| `variant fns` | 263 | The variants of m, in their order. |
| `variant taken` | 268 | The function a call of m runs in code written for the set of features fs (FR-COMP-034 point 4, 16 R18): the first variant of m it may call that the set holds, else m itself. |
| `fitting variants` | 276 | The variants of the operation a call of m runs that a processor with set fs has. |
| `operation named` | 280 | The operation a call runs one of: the portable definition a variant, or a copy for a set, is of. |
| `variants called` | 289 | The variants a call of m may run, in their order: those for one group, among which the start chooses (FR-COMP-034 point 4). A variant of several groups is opened by a turn of that many rows (`wide turns`), never called. |
| `is operation` | 293 | Whether a name is an operation: the portable definition or a variant of an `arch` function. |
| `named fn` | 297 | The function of a name, when the program has it. |
| `reached as values` | 304 | The functions something else than a call of the program reaches: the roots, and those a body makes a value of. |
| `operations reached` | 310 | The operations calls of `ms` reach (16 R18): each operation among them, and each operation called in an operation so reached, in its portable definition or in any of its variants; each once, in the order they are reached. |
| `OpsReached` | 314 | The operations met so far, the last first, with the set of them, and those the last ones met call. |
| `operations walked` | 317 | Wave by wave: those called in the operations a wave meets are the next. It ends, for a wave with none not met before is the last. |
| `operation met` | 323 | — |
| `operations sent` | 331 | Each call of an operation a call of what the set fs runs for it (`operation for`). |
| `operation for` | 347 | What set fs runs for a call of m: a call of a copy for a set, that copy (its calls are sent by its set, and there is one copy for each pair of operation and set, never a copy of a copy); else the first variant of m it holds (`variant taken`). The run chooses nothing in code written for a set, so the call names the definition that runs: when that is an operation the run chooses among (the set holds no variant of m, so its portable definition runs, which the writer of LLVM reaches only through the choice made at start) or one that reaches such an operation, the copy of it for fs, under its own name, in which those are known in turn (16 R18: an operation called inside one is found from the set it stands in). |
| `run may choose` | 356 | Whether a call of m may run code the run chooses: m has variants a call may run, or it reaches an operation that has. |
| `copy for set` | 359 | Whether a name is that of a copy for a set (`VersionOf`). |
| `choices reached` | 367 | The operations that reach one the run chooses among variants, by number: those that call one with variants, those that call these, and so on, in one walk of the calls between operations from the one called to those that call it. A pass that sends calls works it out once, for the program it reads. |
| `operations called` | 376 | — |
| `given row` | 379 | The row of the function value of a number. |

**Why a place made from another place is one form** (`MadeOf`, `MadeAt`; design 03 section 7, FINDINGS E816). A pass that makes a value from the value at p needs a place nobody else has. It is p and the reason. What a pass does with such a place is the same for every reason: its key and its text are made of the reason and of p, in a copy of its function it is under the site of the copy, and it is no parameter. So the reason is a name with no arguments, and those functions have a clause for the form. A new reason is a name, with its number and its word. Two forms and not one: where a reason makes several values from p, each has a number, and a number 0 for the others would be a value that says nothing. Not chosen: a fresh number for each value made. It needs a counter through every pass, and the dump would not say where a value comes from.

**Why M says whether a read by index is of a list or of a tensor** (`AxesOf`, `AxisAsked`; FINDINGS E821). The two are read by one form, at a place on each axis, and most passes treat them alike. But the size of an axis is not in the same place of memory, nor is the first element. While M gave only a number of axes, whoever needed one of the two had to find out what the value was, and the pass that asks the size before a round did not. Now the read carries it, from the one place that knows the type (`form of axes`), and an axis is named by itself: the items of a list, or axis k of a tensor. A fact of a round, the question of a size and the address of an element take that name. Not chosen: a list as a tensor of one axis with the same header. A list starts anywhere in its block and shares it with others, and a tensor does neither. Not chosen: a form of read of its own for lists. Every pass that knows places inside axes would have it twice.

## `lib/middle/lower/holding.ridgun` (121 lines)

How M holds the values of each type of a program (07, `repr`; 03 §7): as a word, a real, a tensor of elements of a kind, a region, a value counted; the element a tensor of a type has; which parts of a constructor are reals. Read once from the rows and the signatures, and asked by every unit lowered. How the values of each type are held (07, `repr`): the types whose values are words, with how; the types an element of a tensor may have, with how the element is held; the type of the regions of tensors, whose values carry the kind of their elements (`RegionOf`, 16 R16). Any other value is counted. The constructors of `Bool` are the truth values of M (`Truth`), made and tested as such. How M holds the values of each type (07, `repr`): the types whose values are one word; the numeric types, the elements of a tensor of numbers, each with its width and sign (a tensor of any other element holds counted values, docs/lang/spec.md "Tensors"); the default value of an element of a tensor made with none given ("Initial values"); the declared types that are mutable, and that hold what a value that crosses does not share (the copies of ADR-0041 and FR-COMP-037); the type of the regions of tensors.

| Function or type | Line | What it does |
|---|---|---|
| `WordsHeld` | 28 | How the values of each type are held (07, `repr`): the types whose values are words, with how; the types an element of a tensor may have, with how the element is held; the type of the regions of tensors, whose values carry the kind of their elements (`RegionOf`, 16 R16); and the type of lists. Any other value is counted. The constructors of `Bool` are the truth values of M (`Truth`), made and tested as such. |
| `element of kind` | 42 | An element of a tensor of numbers of a kind. |
| `words of` | 53 | How M holds the values of each type (07, `repr`): the types whose values are one word; the numeric types, the elements of a tensor of numbers, each with its width and sign (a tensor of any other element holds counted values, docs/lang/spec.md "Tensors"); the default value of an element of a tensor made with none given ("Initial values"); the declared types that are mutable, and that hold what a value that crosses does not share (the copies of ADR-0041 and FR-COMP-037); the type of the regions of tensors. Every other value is counted. |
| `ctor belongs` | 70 | Whether a constructor is one of the type given. |
| `word row` | 75 | 1351 |
| `held as` | 84 | How a value of type t is held: a word or a real, as the registry says; a tensor, with the kind of its elements (03 §7, 16 R17); a value of variable k of the signature, a real or a counted value as the call says (`Standing k`); a union with a member held as a word, a word or a block (`AnyValue`); one of a type none of whose values is without parts, a block of its own (`OwnBlock`); else a counted value, which may be the one block a value of no parts is. |
| `tuple held` | 95 | How a tuple made of these parts is held: by the type of such a tuple, its parts left out, for `held as` asks how many they are and not what. |
| `list held` | 100 | How a list made here is held: by the type of lists, its item left out for the same reason. In a program with no such type nothing more is known of it than of any value on the heap. |
| `word type` | 105 | — |
| `element held` | 110 | How an element of type t is held: its kind, when it is one of the registry; a counted value, which keeps variable k when t is variable k of the signature (16 R17). |
| `element key` | 116 | — |
| `real parts` | 121 | For each constructor with a part whose type is written `Real`, by its number, whether each of its parts is one (03 §7): a part of a variable's type is a value. |
| `parts real` | 125 | Whether each part of constructor k is written `Real`. |
| `parts noted` | 130 | — |
| `local held` | 138 | How a place is held, as far as the place says it: a local by its type, a part made by what it is made of, the values of a node made one as the tuple they are, of two parts or more. The value of a node, of a step or of a part of one is told by its `Let`; the place alone does not say its type (`AnyValue`). |
| `group held` | 180 | The lanes a group is held as, a tensor of one axis of 1 to `group most` whole numbers (FR-COMP-034 point 10); any other type, a value on the heap. |
| `taken type` | 188 | The type of the value at a place a unit takes: of a local its type; of any other place, none known. |

## `lib/middle/lower/environs.ridgun` (62 lines)

What the code of a function is lowered in (13 §2): the rows, how each word is held, what each local is now, and the path of the code in a tree of decisions. What a call of the runtime library is told besides its operands: for each node that makes an agent, whether its step may wait (stage 6), and the files whose places a call may have to say, each as a diagnostic names it (`sources told`). What the lowering of a function reads: the rows, the signatures, the constructors of each type (the catalog cover reads), the constructor and the fields in order of each record type, how values are held, the function, the name of the unit being lowered, the atom that holds each local where the code stands, and the path of the decision tree the code is on (`pathed`).

| Function or type | Line | What it does |
|---|---|---|
| `FnTold` | 24 | What the lowering of a function is told besides its tree: for each node that makes an agent, whether its step may wait (stage 6); the files whose places a call may have to say, each as a diagnostic names it (`sources told`); the place of each `\|\|` line (stage 6); and the steps of each line whose work is known (`line steps`). |
| `LEnv` | 31 | What the lowering of a function reads: the rows, the signatures, the constructors of each type (the catalog cover reads), the constructor and the fields in order of each record type, how values are held, the function, the name of the unit being lowered, the atom that holds each local where the code stands, and the path of the decision tree the code is on (`pathed`). |
| `Crossing` | 52 | How a value crosses a call of an operation (the portable definition and every variant of an `arch` function, one calling rule for one symbol): a group as its lanes; the groups an operation gives back, two or more of one kind of lane, as one group of their lanes joined in order; any other value as it is held (a tensor that is no group, a tuple, a record: a block). Read from the signature of the function, so its operations and every call of it read one fact. |
| `set held` | 55 | The environment with a local held by the atom of its new value. |
| `place held as` | 60 | How the value of a place is held in the unit being lowered. |
| `arm params` | 64 | The locals the patterns of an arm bind: as the parameters of its join, and as its code holds them. |
| `arm entered` | 68 | What the code of an arm knows: each local its patterns bind is the parameter of its join. |

## `lib/middle/lower/weighing.ridgun` (159 lines)

How much work a `||` line is, where the form of the program says it (06, `Par`; 16 R15 and R18). A group is offered to the other processors because its work may be long; one whose work is known, and is less than the least an offer is worth, is computed where it stands, as the same lines written one after the other are (FR-COMP-047 points 15 and 17). The work is known of a node that does a number of steps no value changes: a row on words, a constructor, a part read, a choice, a call of a function whose own is known. It is not known of a round, of a function given, of what goes through a text, a list or a tensor, nor of what may wait. What the steps of an expression are read with: the functions of the program, how values are held, and the steps of each function known so far, by its symbol. The steps of every function whose work is known among those the `||` lines of the program reach, callees first: one that comes back to itself has none. Of the others nobody asks, so a program with no line weighs nothing.

| Function or type | Line | What it does |
|---|---|---|
| `StepsKnown` | 27 | What the steps of an expression are read with: the functions of the program, how values are held, and the steps of each function known so far, by its symbol. |
| `known steps` | 31 | The steps of every function whose work is known among those the `\|\|` lines of the program reach, callees first: one that comes back to itself has none. Of the others nobody asks, so a program with no line weighs nothing. |
| `lines call` | 38 | The places in the graph of the functions the `\|\|` lines of a function call. |
| `part weighed` | 41 | — |
| `function weighed` | 49 | A function whose result is kept for the same arguments has none: it asks for them first (FR-COMP-035). |
| `steps of` | 57 | The steps of an expression; none when its work is not known, or is over a stretch. |
| `steps with` | 62 | — |
| `node steps` | 71 | The steps of one node beside those of its parts. |
| `call steps` | 87 | The steps of what is called: a function of the program has its own, a constructor one for each part, and a row that takes words, gives a word, does nothing else and never waits has one. |
| `row weighed` | 99 | — |
| `is word` | 106 | Whether a value of the type is one word that holds it whole. |
| `line steps` | 112 | The steps of each `\|\|` line of a function whose work is known, by its number. |
| `lines written` | 116 | The `\|\|` lines of a function. |
| `lines under` | 119 | — |
| `line weighed` | 124 | — |

## `lib/middle/lower/differing.ridgun` (78 lines)

Which locals of a function the ways of some choice leave different, so that each lies in a cell (06, *Cells*): a `mut` local set on a way its own first value is not on, and a local of a `||` line computed on a way the code its group serves does not begin on. What a node does to a local: it is there from this node on, or is given a value; with the way the node is on, by the node that way begins at. The nodes under one, each with the way it is on. An arm and its condition, and a right operand the left may decide without, are ways of their own; so is the one arm of a choice, for the code after a choice is told nothing of what an arm did.

| Function or type | Line | What it does |
|---|---|---|
| `NameDeed` | 19 | What a node does to a local: it is there from this node on, or is given a value; with the way the node is on, by the node that way begins at. |
| `names differing` | 21 | — |
| `ways under` | 30 | The nodes under one, each with the way it is on. An arm and its condition, and a right operand the left may decide without, are ways of their own; so is the one arm of a choice, for the code after a choice is told nothing of what an arm did. |
| `arm nodes` | 39 | — |
| `name deeds` | 42 | — |
| `way begun` | 50 | — |
| `given apart` | 56 | The local, where it is given a value on a way it does not begin on. One that begins nowhere in the code is a name given to it. |
| `mut bound` | 62 | The local an expression binds with `mut`. |
| `set local` | 71 | The local an expression sets. |
