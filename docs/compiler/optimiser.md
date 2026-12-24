# middle/opt: function reference

Stage 8 (design 06, 13, 16): M to M, for a target. The graph of calls, the opening of calls under a bound of size, the copies of a function for the functions it is given, the versions of a round that calls an operation (16 R18), the identities, the rounds that read a part once, and the counts of holders (16 R1 to R14): every holder added and let go is written in M, once. `compose` is the wiring.

## `lib/middle/opt/callgraph.ridgun` (450 lines)

| Function or type | Line | What it does |
|---|---|---|
| `callees` | 22 | The names a body calls, makes a function value of, or gives back as its code: every function of the program it can reach in one step. |
| `named here` | 25 | The names the first form of a body calls or makes a function value of. |
| `rhs names` | 37 | The name a right side calls or makes a closure of, when it does. |
| `call edges` | 83 | The numbers each function reaches in one step, for the graph of calls: the functions it calls; its variants for one group, since the run may choose any of them in its place (a variant of several groups is opened by a turn and reached by nothing: `variants called`); and, for each application of a value it makes, every function whose value the program makes and that the application gives all its arguments, since the value applied may be any of them. A recursion that goes through a value held in data is so a cycle of the graph like any other. |
| `values made` | 93 | The functions whose values the program makes, by the number of arguments an application of the value gives: the parameters of the function less the values the function value took. |
| `closures here` | 96 | — |
| `value width` | 107 | — |
| `applied widths` | 115 | The number of arguments each application of a value of a piece gives. |
| `processor variants` | 128 | The variants for processors of a function: the run chooses among them at start (FR-COMP-034). |
| `variants from` | 148 | The numbers of the variants for processors of a symbol, in the order written, found by one key, whatever their place, processor and width. Up to R18 they were counted from variant 0 up to the first the program lacked; once stage 8 leaves out the variants a target does not run (`variants run`), a variant for another processor written first left that count empty, and the operation was opened as a plain function. |
| `variant of sym` | 154 | A function of the program, with its place in the order written, when it is a variant of s. |
| `variant groups` | 160 | The groups a variant takes at once, its `by`; one for any other function. |
| `variants called` | 168 | The variants a call of m may run, in their order: those for one group, among which the start chooses (FR-COMP-034 point 4). A variant of several groups is opened by a turn of that many rows (`wide turns`), never called. One home for the rule, read by the edges of the graph of calls and by the choice of a version: up to commit 43 the edges took every variant, so the choice at start listed the variant `by 4` among those a plain call may run (FINDINGS E500). |
| `variant taken` | 173 | The function a call of m runs in code written for a set of features (FR-COMP-034 point 4, 16 R18): the first variant of m a call may run (`variants called`) that the set holds, else m. |
| `variant fns` | 179 | The variants of a function, in their order. |
| `variant needs` | 186 | What a variant needs of the processor: `instruction needs` of the instructions of its processor it names, each as it runs, on as many groups at once as the variant takes (`lane instruction`, `instruction at`: a variant `by g` keeps its body for one group, and the turn of g rows opens it for g, so it needs the form of each instruction for g groups); a function that is no variant gives none. |
| `lane instruction` | 217 | The instruction of a processor a statement of M names, if it names one. |
| `forms widened` | 195 | The sets of the wider forms of the instructions a variant of one group names: for each number of groups a form has, widest first, the needs of the variant with each instruction in that form where it has one (16 R18, the sets; FINDINGS E500). |
| `variant row` | 206 | The row of the registry, with its forms, of an instruction a statement of a variant names. |
| `form taken` | 212 | An instruction with the needs of its form for k groups, when it has one. |
| `body replaced` | 223 | The program with the body of function k replaced. |
| `call parts` | 229 | The components of the graph of calls, callees first (common/graph); `Nothing` only when the walk of the graph broke its own rule. |
| `reached program` | 242 | The program with only the functions its roots reach (06, `reach`), for who reads it (`ReadBy`): the order of the rest is kept. |
| type `ReadBy` | 238 | Who reads the functions kept: the run, which goes where a call goes; or the passes still to come, which also read by name every variant of an operation and the function a copy was made from. |
| `pass edges` | 250 | What a pass reads of function k and no call names: the variants of the operation, and the functions the copy was made from. |
| `copied from` | 256 | The functions a copy was made from: its name with each one of its layers taken off. |
| `layers off` | 276 | The function a layer was put on, and that layer on each function it was itself made from. |
| `names given` | 65 | A body with a function on each name `callees` finds in it. |
| `rhs named` | 71 | A right side with a function on the name it calls or holds. |
| `is reached` | 279 | Whether the function is in the set of numbers kept. |
| `code named` | 286 | The function whose code a name runs: that of a call that keeps its values is the code of the function itself, with those values lent. |
| `program by names` | 294 | The functions a run reaches from the roots, each with the code `code` gives for its name: those of the program in the order they were written, then the copies `code` made, as they are met. A name it gives no code for is left to the verifier. It ends when the names `code` writes are finite. |
| `names walked` | 301 | — |
| `program key` | 313 | A number that changes when a function the roots reach changes: a round of `open all` that leaves it as it was changed nothing. Two programs of one key are taken as one; the cost of a wrong match is a round not made, never a program that runs wrong. |
| `body key` | 316 | The number a body gives, mixed from the keys of each of its forms. |
| `form key` | 319 | The number the first form of a body gives. |
| `rhs key` | 329 | The number a right side gives; the memory operations are told by their atoms alone. |
| `shape key` | 369 | The number of a shape of a part, with the number of parts of its block. |
| `takes key`, `take key` | 175 | The number of how a row takes its operands. |
| `callee key` | 377 | The number what a call reaches gives. |
| `atoms key` | 383 | The number a list of atoms gives, in their order. |
| `known callers` | 390 | A function that knows what its entry asked (16 R19) is called only by functions that know the same (itself, its one-row copy) and by one other, its entry: a fact of the program, read from its calls, so that a pass calling a bounded round from a place that asked nothing is refused. `told`: the callers of every such function that know something else (`callers otherwise`). `told`: the callers of every such function that know something else (`callers otherwise`). `told`: the callers of every such function that know something else (`callers otherwise`). `told`: the callers of every such function that know something else (`callers otherwise`). `told`: the callers of every such function that know something else (`callers otherwise`). `told`: the callers of every such function that know something else (`callers otherwise`). `told`: the callers of every such function that know something else (`callers otherwise`). `told`: the callers of every such function that know something else (`callers otherwise`). `told`: the callers of every such function that know something else (`callers otherwise`). `told`: the callers of every such function that know something else (`callers otherwise`). `told`: the callers of every such function that know something else (`callers otherwise`). `told`: the callers of every such function that know something else (`callers otherwise`). `told`: the callers of every such function that know something else (`callers otherwise`). Run beside the verifier of M on the program stage 8 gives (`optimised faults`). |
| `callers otherwise` | 397 | Each function that knows what its entry asked with each function that calls it and knows something else, read once from the calls of the program and found by the name of the one called. |
| `caller otherwise` | 400 | One call more, noted when the function called knows what its entry asked and the one that calls it knows something else. |
| `callers asked otherwise` | 405 | The fault when more than one function that knows otherwise calls it. |
| `calls known` | 412 | Whether a function calls one that knows what its entry asked: it is then that entry, and `inline` does not open it at its calls. |
| `named knows` | 415 | Whether the function of a name knows something. |

## `lib/middle/opt/compose.ridgun` (143 lines)

| Function or type | Line | What it does |
|---|---|---|
| `optimise` | 58 | The optimiser of M for a target: the variants the target never runs left out first (`variants run`, 16 R18), so no rewrite reads them; the loops made, joined and laned (`group code laned`), calls opened, identities applied, copies made and the versions of the rounds that call an operation until stable, the loops made, joined and laned again, writes in place guarded, rounds made, the unreached functions dropped, then every value given its holders. |
| `group code laned` | 65 | The maps of scalar steps made loops (the closure it no longer reads would stand between two loops and keep them apart), the loops of one space joined, those of an operation laned, with the identities after each; before calls are opened and again after. |
| `open calls` | 78 | All calls opened (`open all`), then `versions given`, `bounded rounds` and `wide turns` once each, then all calls opened again (16 §2: `open all -> versions -> bounded rounds -> wide turns -> open all`). The first `open all` makes every `Loop` it can, and the calls of operations stay (the run chooses their code), so no round is bounded that a later pass would make a `Loop`, and a turn reads the calls of its operations before anything opens them; the second opens what the versions and turns left as calls. Two limits, declared: a round the second `open all` makes is not bounded and takes no turn (it keeps its tests); a round that could be a `Loop` only once its operations are opened is never one: its versions stay rounds, bounded and turned where they can be. |
| `open all` | 94 | Calls opened, the identities applied, the joins that take apart a value built before them written as their ways (`joins parted`), copies made for known functions and for the forms of regions, and the round of a copy for forms made a `Loop`, until a round changes no function the roots reach (`program key`: the calls left counted only the calls of a known function, and a copy that opens one call and asks for another leaves that count as it was). It ends: a call is opened once, a copy is made once for each pair, a round is made a loop once, and the identities make a function smaller. |
| `owned program` | 102 | Every function with its holders: the parts of each value read first, so that the last use of a value is where it can give them up; each call that keeps a value lending it; then the modes of the parameters read from the whole program, the holders by them, and the values the build knows to have one holder (16 R13). The modes stay with the program: the code is written by them, and the verifier reads it by them. The modes stay with the program: the code is written by them, and the verifier reads it by them. |
| `entry roots` | 110 | The names a run of the entry starts from: its `main`, or, for a library, every exported function. |
| `main of` | 116 | The `main` of the file the build starts at, when it has one. |
| `file roots` | 123 | Every function the root module of the file declares, as roots: `ridgunc steps` tells each one (E409). |
| `written in` | 128 | A row of a function of the root module, as a root. |
| `exported roots` | 133 | The names of the exported functions of a library, the roots of its run. |
| `export of row` | 136 | The name of a row's function when it is a function marked as exported, else none. |
| `optimised faults` | 147 | What the verifiers of M find in the program stage 8 gives: the form of every function, how it holds each real, who calls a function that knows what its entry asked, and the holders of every value on every path, by the modes `own` decided (`mp_modes`). They are not worked out again from the code: why a parameter is owned (a part kept, a block a later value could hold) is no longer in it once its parts are given up, so a second reading could only guess; and one table read for the function that calls and the one called finds each place where the code of either does not do what was decided. |

## `lib/middle/opt/counts.ridgun` (1855 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `Holding` | 30 | How a variable holds its value: it is one holder of a counted value (`Owning`: it gives the value away or lets it go), it reads a value something else holds (`Lent`: a parameter the caller keeps, a parameter of a join every jump gives such a value, a part that cannot change read from its value), or the value has no count (a word, a value written in the program). |
| type `VarFacts` | 38 | What is known of the variables of a function before any count: the type of each, the value each is read from (a part that cannot change, the same value under another name), the position of each parameter (those of the function from 0, `vf_count` of them, then those of its joins, `vf_ways` of them, in the order of its text), the variables whose value is written in the program, the block each part read from a block lies in, the parts an `Unpack` gives (each borrows from its value until the `Unpack`, and holds its own after), and the position of the first parameter of each join. |
| type `VarEntry` | 43 | — |
| type `BlockPart` | 41 | A part read from a block: the value it was read from, the shape of that block, and its number. |
| type `Origin` | 48 | Where the value of a right side comes from: read from a variable with no count of its own, an atom of the program, or a value the operation makes, with one holder. A part that can change is read with a holder of its own (FR-COMP-037). |
| `part origin` | 52 | A part of a constructor or a tuple lies in the block of its value, with that block's shape (`BlockPart`), which may give it up (`Unpack`); the first element of a list lies in its vector, read through it. |
| `part of value` | 63 | The part a right side reads that its value may give up at its last use: one in the block of a constructor or a tuple; of a list, its first item and its rest. |
| `origin of` | 70 | Where the value of a right side comes from: read from a variable, an atom of the program, a part that can change, or a new value with one holder. |
| `var facts` | 100 | What is known of the variables of a function before any count: their types, what each is read from, the position of each parameter and the variables written in the program. |
| `params known` | 105 | The facts with the type and the position of each parameter entered. |
| `site entries` | 109 | The facts the first form of a body gives: the type of a variable it defines and where its value is read from. |
| `place entries` | 122 | The type and the origin of the place a statement binds. `Unread` binds no variable: a statement done for what it does (a count, an `Unpack`) has no fact, so the facts hold one entry for each variable, not one for each such statement. |
| `origin entries` | 128 | A counted value read from another is held through it; a word read is a copy, tied to nothing. |
| `given entries` | 141 | The parts an `Unpack` gives are values of their own after it, each with its holder: `source of` and `part block of` no longer find the value they were read from; the verifier still finds it, as they borrow from it before the `Unpack`. |
| `typed entry` | 166 | The entry that gives a place its type. |
| `entry known` | 169 | The facts with one entry added to them. |
| `join position` | 181 | The position of parameter j of a join. |
| `is counted` | 187 | Whether a variable holds a counted value that is not written in the program. |
| `source of` | 207 | The value a variable is read from, and the block a part lies in: none for a part an `Unpack` gives, which holds its own value after it. |
| `part block of` | 212 | — |
| `counted type` | 190 | Whether a type that may be unknown is one whose values have holders. |
| `holding of` | 195 | How a variable holds its value, given how the function takes its parameters. |
| `root place` | 218 | The variable a variable is read from at the end of its chain: itself when it is read from none. |
| `with sources` | 224 | A variable and every variable it is read from: a value read from another keeps that one alive. |
| `uses of` | 231 | The places a list of atoms keeps alive: each variable and everything it is read from, added to a set. |
| `atom uses` | 234 | The places one atom keeps alive, added to a set. |
| type `Position` | 248 | ── What each place of an operation does with its value ── It keeps the value (`Kept`: a value made of it, a function value, the result), an entry of the runtime takes it and may change it in place (`EntryTakes`), it gives it to parameter j of a function of the program, which keeps it or reads it as its mode says (`ByMode`), or to parameter j of a join, the same (`ToJoin`), the runtime keeps a holder of its own while the code keeps the one it has (`RuntimeKeeps`: an operand a row hands to another thread, `handed by`; the queue holds it until the other side takes it), it reads the rest of the list, which the list becomes when nothing reads it after (`GivesRest`), it is read before the operation runs, where the holder its entry takes is made (`LentFirst`), or it only reads it (a row of the registry, a part read, a test). |
| `rhs positions` | 250 | What a right side does with each atom it is given: keeps it, gives it to a parameter of a function of the program, or only reads it. |
| `stored position` | 286 | What a tensor keeps of a value written into it or made with it: a tensor of counted values the value itself (the entry stores the holder it is given), any other the number it reads. |
| `made positions` | 295 | The places of a tensor made: its items, the value it is filled with and the list it is made of are stored (`stored position`); the sizes are read; a tensor given other axes is taken, whatever it holds. |
| `loop renewed` | 314 | The variables whose blocks the outputs of a loop renew. |
| `sole renewed` | 317 | Those of them the build knows have one holder (`Renew Sole`): the ones the verifier of the holders checks (E422). |
| `renewed place` | 320 | The variable an output renews, when its holders pass the test given. |
| `end positions` | 326 | What the last operation of a path does with each atom it is given. |
| `numbered positions` | 338 | The atoms of a call to a function of the program, each paired with its parameter number. |
| `row positions` | 346 | An operand a row reuses is taken by its entry; one it hands to another thread is kept by the runtime with a holder of its own (`operand position`); the others, and the operands of the rest after its parameters, are read (16 R3). A lent operand is read by the code: the call makes the holder its entry takes. |
| `operand position` | 354 | An operand the entry takes; else one the row hands to another thread, of which the runtime keeps a holder of its own (16 R13: the build knows it has more than one holder after the call); else one the row reads. |
| `row handed` | 364 | The places of the operands registry row k hands to another thread, read from the row (`handed by`). A row the registry lacks is refused by the verifier of M after this stage (`row unknown`), so no code is made of it; until then every operand is taken as handed, the reading that lets no holder go (never none, which would let a value another thread holds be reused). |
| `lent row` | 1035 | One more holder for each place that keeps a value, but the one each moved value moves at. A row call given a value the code keeps lends it to its entry: the holder the entry takes is made where the entry is called, so a row done on the words gives nothing (`OperandLent`); the other holders added are made before the operation. |
| `lent take` | 1071 | How one operand is taken, and the holders still to add: one given that the code keeps is lent. |
| `lent takes` | 1077 | How the operands of a row are taken, in order, and the holders still to add. |
| `read only` | 369 | The atoms marked as only read. |
| `kept all` | 372 | The atoms marked as kept. |
| `position atom` | 375 | The atom of a pair of atom and position. |
| type `Modes` | 381 | By the number of each function, for each of its parameters, then of those of its joins: whether it is owned. |
| `modes table` | 383 | — |
| `lent params` | 387 | The parameters a function reads for every call of it, by its name: those its callers keep. |
| type `ModeFlow` | 413 | The parameters of the program are the nodes of a graph; an edge says "when the first is owned, so is the second", and the owned parameters are those its seeds reach. Seeds: a parameter the body gives away itself (returns it, puts it in a value or a function value, gives it to a function value); one whose block a value made after its last use could hold (`rooms of`), so that a function that builds a tree from a tree uses its blocks again; every parameter of a function reached as a value, of a root, of a lambda; the parameter of a callee that a call in the last place gives a value the caller owns (R2). Edges: from a callee's parameter to the caller's parameter given to it itself (the caller then moves it), and from a caller's parameter to the callee's parameter a call in the last place gives it or a part of it (R2: nothing can let it go after that call). So the modes are one walk of the graph, each node and each edge once, whatever the order of the calls. A parameter its name says is lent (`lent params`) is no node of it: no call gives it a value to keep. A parameter of a join is two nodes. One is held (`held node`): the join lets its value go, so every jump gives it a holder. It is so when some jump gives it a value the function owns, or one read from it (`way flow`): a parameter owned, a parameter of a join held, a value made. When every jump gives a value something outlives the join for, the join only reads it, and gives a holder to what it keeps (16 R20). The other is asked for (`wanted node`): the code of the join keeps it, a part of it, or could use its block, which it can do only when the parameters its value is read from are owned, so they are. For a parameter of the function the two are one node. With the seeds and the edges, the next free node and, by the number of each function with joins, its first node of their parameters and how many they are. |
| `Nodes` | 416 | The nodes of a function: the first of its parameters, and the first of those of its joins. |
| `held node` | 418 | — |
| `wanted node` | 423 | — |
| `nodes begun` | 429 | The nodes of a function, those of its joins the next free ones. |
| `flow begun` | 435 | — |
| `FnNodes` | 440 | A function of the program, its number and the first node of its parameters. A walk of the functions is given these, so no function is asked for by a number that may have no node. |
| type `Started` | 444 | The functions with their nodes, in the order of their numbers; the first node of each by the key of its name, for a call, which has only the name (`param node`); and the next free node. |
| `modes of` | 446 | For each function of the program, whether each parameter is owned, found by one walk of a graph of parameters from the seeds that keep them. |
| `first nodes` | 455 | The first node of each function, by its number and name. |
| `nodes met` | 461 | What the seeds reach, but the nodes left out and what is reached through them alone. |
| `lent nodes` | 466 | — |
| `KeptWhole` | 474 | Those it gives itself to a place that keeps them (a value, its result, an entry that takes them), or to a parameter kept whole of a function it calls or of a join of it: on such a path it needs a holder of its own, whoever calls it. Every other owned parameter is owned for its parts or its block, which only a value of one holder can give up. |
| `wholly kept` | 476 | — |
| `whole flow` | 482 | — |
| `is kept whole` | 488 | — |
| `started` | 493 | The numbering of the parameters with function k added: its first node and the next free one. |
| `modes at` | 497 | The modes of a function: those of its parameters, then those of the parameters of its joins. |
| `reached as values` | 507 | The functions something else than a call of the program reaches: the roots, and those a body makes a value of. |
| `valued names` | 511 | The functions a body makes a function value of, and every lambda: each is reached as a value. |
| `value names` | 514 | The name a form makes a function value of, if it does. |
| `name key added` | 525 | The names table with a name put in the row of its key. |
| `name key has` | 528 | Whether a name is in the table of names. |
| `mode flow` | 531 | Adds to the flow the seeds and the edges that one function gives, every parameter being a seed when the function is reached as a value. |
| `site flow` | 541 | Adds to the flow what one form of a body does with its atoms: seeds for parameters it keeps, edges for those it gives to a function of the program. |
| `way flow` | 548 | A value given to a join: its parameter is held when the function owns the value, or the one it is read from. |
| `ways held` | 558 | The modes of the parameters of a function and of its joins, given which of its own it owns. |
| `site positions` | 566 | What one statement does with each atom it is given. |
| `given flow` | 573 | A parameter given itself to a place that keeps it is a seed; given to a parameter of a function of the program or of a join, an edge from that parameter to it. |
| `asked flow` | 587 | What the code of a join asks of its parameter j, it asks of the parameter i its value is or is read from. |
| `part flow` | 598 | A counted part of a parameter that the body keeps (a value made of it, a function value, the result, a value the runtime keeps a holder of) seeds the parameter, of the function or of a join (FR-COMP-047 point 7: a parameter the callee keeps a part of is not borrowed). Owned, the parameter gives its parts up (`Unpack`, 16 R4) and the part moves with its one holder, so a list in a field of a value rebuilt from it still has one holder when it grows (FR-COMP-047 points 2 and 3); lent, the part would get one more holder and the next change of it would copy it. |
| `Roomy` | 612 | The parameters a body takes apart by a constructor of n parts (a case on it, a part read of it) and does not read again when, in the same run, it makes a constructor of n parts: owned, the parameter gives that value its block (step 5); lent, the value is a new block at every call while the caller lets the old one go. The parts read of it later in the run do not count as reads: they are read first (`reads first`). The places a body reads are given with it, from the end of each path, those of a join it jumps to among them, so no body is read again for each body around it. |
| `rooms of` | 614 | The numbers of the parameters of a function whose block a later value of it could hold. |
| `roomy of` | 619 | What a body reads, and the parameters it takes apart whose block a value it makes later could hold: its run gone over from its end. |
| `size read` | 626 | The parameters taken apart so far, by the number of their parts. |
| `param sized` | 631 | A parameter taken apart as n parts, among those of n parts; a place that is no parameter is none. |
| `case sized` | 636 | What a case on a constructor says of the place it asks, by the number of its parts. |
| `room made` | 640 | The same with one value of the run more: a constructor made of n parts could hold the block of a parameter taken apart by n parts that nothing reads after. |
| `roomy kids` | 650 | The same for what ends a run: a join, the branches of a case, a jump, a value given back. |
| `holder kept` | 667 | Whether a place keeps a holder of the value apart from the code's: a value made of it, or a holder the runtime keeps. |
| `last flow` | 681 | A call in the last place: its callee's parameter is owned when it is given a value the caller owns (R2), so an edge from the caller's parameter it is read from; and, given the parameter itself, the edge back as for any call. |
| `direct param` | 690 | The position of a counted parameter, of the function or of a join, given as it is, not a part of it. |
| `param node` | 698 | The node of parameter j of the function of a name, if the program has it. |
| `first node` | 705 | The first node of the function a name calls: a name of `LentOf` whose code is not made yet (`calls lent` names each call before it makes the versions) is that of the function it lends to. |
| `node named` | 710 | The node of the function of a name, when the walk made one. |
| `seed added` | 715 | — |
| `edge added` | 718 | The flow with an edge added. |
| `param owned` | 723 | Whether parameter j of a function is owned. A name the program does not have is reached as a value: it keeps everything. |
| `mode at` | 732 | The one reading of a mode: place j of the modes of a function (`modes of` gives every function of the program a mode for each of its parameters and of those of its joins). A place past them is a call with more arguments than the function takes: `mode faults` says it, an internal error of the stage, so what is read here then builds nothing. |
| `mode faults` | 738 | Every place of a call of a function of the program for which the function has no mode. |
| `mode missing` | 741 | The fault of a call that gives a parameter the function called does not have. |
| `mode places` | 747 | The pairs of function name and parameter number that the calls of a body give a value to. |
| `modes here` | 752 | The places of one form whose mode it reads: the operands of its right side, those of a call that ends the body. |
| `by modes` | 762 | The pairs of function name and parameter number among a list of positions. |
| `mode of place` | 765 | The pair of function name and parameter number of a position, when it is one given to a function of the program. |
| `fn modes` | 775 | The modes of the parameters of the function of a name, none if there is none. |
| type `CountEnv` | 788 | ── Where a value gets a holder and where it loses one (06 own steps 3 and 4) ── One walk from the end of each path to its start gives the variables used after each point. A variable that is a holder and is not used after a point is let go there, unless the point gave it to a place that keeps it: that is its move. A value given to a place that keeps it while it is used after, or read from another, gets one more holder first. A `Jump` is followed by the code of its join, so the variables its join uses are used after it; `Join` code holds no loop, so one walk is exact. The walk keeps the variables that are holders and no other (`owned uses`): nothing is let go for the rest, and at each choice what one way uses and another does not is asked. |
| `counted function` | 790 | — |
| `places apart` | 811 | The body with each place bound by one right side: a second right side takes a new name on its path (FINDINGS E589). |
| `named apart` | 816 | The walk of it: the names taken above on the path, the names made so far in the function. |
| `case apart` | 833 | One case of a choice in that walk. |
| `other apart` | 838 | The other case of a choice in that walk. |
| `name bound` | 846 | The name a place takes where a right side binds it: its own the first time, the one an equal right side took, else a new one. |
| `name noted` | 857 | A place with another name, noted for the code below it. |
| `holder kind` | 862 | How a variable holds its value, in the environment of the function being counted. |
| `keeps value` | 865 | Whether a position keeps the value it is given, as a parameter of a function of the program does by its mode. |
| `counted body` | 892 | The body with its holders counted, with the set of places used from its start. |
| `counted let` | 902 | — |
| `owned uses` | 914 | The holders an operation uses: the values it is given, and those they are read from. |
| `ahead of` | 917 | What reads these places and goes to no join. |
| `counted end` | 926 | The last operation of a path: what it is given gets its holders first, then what dies here is let go, then it runs. A call of the runtime in the last place only reads what it is given, so a value it reads that dies there is let go after it: the call is made, its value bound, the value let go, and its result returned. (A function of the program called in the last place keeps what the caller owns, R2, and stays the last act.) |
| `end let go` | 935 | The last operation of a path with the values that die there let go; a call of the runtime has its value bound, the values let go, and the value returned. |
| `counted switch` | 942 | A choice: a holder it or another arm uses and an arm does not is let go first in that arm. |
| `counted case` | 953 | A case of a choice with its holders counted, and the places used from its start. |
| `other counted` | 958 | The default of a choice with its holders counted, with the places it uses, as a list of zero or one result. |
| `case live` | 964 | The places used by a counted case. |
| `body live` | 967 | The places used by a counted body. |
| `case dying` | 970 | A case with the values used before the choice but not in it let go at its start. |
| `other dying` | 975 | The default of a choice with the values used before the choice but not in it let go at its start, when there is a default. |
| `counted join` | 983 | A join: its parameters held are holders; one its code does not use is let go first there. What its code uses, but its parameters, is used after every jump to it. |
| `kept vars` | 993 | The counted variables given to places that keep them, once for each place. |
| `kept var` | 996 | The variable given to a place that keeps it, when it is a holder or a borrower of a counted value. |
| `given moved` | 1006 | The holders given to a place that keeps them and not used after: each moves at one of its places.; a set of places. Why a set: an operation of n places (a list of n values written out) asked each place in a list of the others, n squared for one statement (FINDINGS E475, the wide tree: the counts of a list of 2 000 and 4 000 pairs 210 and 785 ms). |
| `moved once` | 1009 | Adds a holder to the moved ones when it is owned, not used after and not clashing; the set keeps each once. |
| `holders added` | 1085 | One more holder for each place that keeps a value, but the one each moved value moves at. One walk of the places kept with the set of the moved ones still to meet: the first place of each moved value is passed over. |
| `holder once` | 1089 | A place kept is one more holder, but the first time a value that moves is kept: it moves there, and leaves the set. |
| `without once` | 1094 | The list without its first occurrence of a place. |
| `dies here` | 1100 | Whether an owned value is not used after a point and is not moved there (a set). |
| `decs before` | 1103 | The body with a count taken off each of the places before it. |
| `incs before` | 1106 | The body with a count added to each of the places before it. |
| `parts taken` | 1115 | Parts read from a value that cannot change, each given one more holder just before an operation, and the value let go just after it: when the operation reads nothing else of that value, the value gives its parts up before the operation in one step (`Unpack`). With one holder its block is free and the parts move out; with more, the parts get one more holder each and the value one less. |
| `inc run` | 1123 | The variables given one more holder in a row, and what follows them. |
| `taken next` | 1134 | Turns the holders added before an operation and the values let go after it into one step that unpacks a value, when the operation reads nothing else of it. |
| `taken where it ends` | 1148 | The parts taken by the end of a body, a statement that is no `Let`: the values let go before it, given up as one step when nothing else reads them. |
| `dec run` | 1154 | The values let go in a row at the start of a body, and what follows them. |
| `unpacked` | 1169 | For each value let go after the operation whose parts got a holder before it, and that the operation reads nothing else of: one `Unpack`. What is left of the holders given and of the values let go stays as it was. The parts given a holder stand by the block each is of, so a value let go reads its own parts and not every place given one. The parts given a holder stand by the block each is of, so a value let go reads its own parts and not every place given one. The parts given a holder stand by the block each is of, so a value let go reads its own parts and not every place given one. The parts given a holder stand by the block each is of, so a value let go reads its own parts and not every place given one. The parts given a holder stand by the block each is of, so a value let go reads its own parts and not every place given one. The parts given a holder stand by the block each is of, so a value let go reads its own parts and not every place given one. The parts given a holder stand by the block each is of, so a value let go reads its own parts and not every place given one. The parts given a holder stand by the block each is of, so a value let go reads its own parts and not every place given one. The parts given a holder stand by the block each is of, so a value let go reads its own parts and not every place given one. The parts given a holder stand by the block each is of, so a value let go reads its own parts and not every place given one. The parts given a holder stand by the block each is of, so a value let go reads its own parts and not every place given one. |
| `UnpacksMade` | 1178 | The holders given that an `Unpack` stands for, by their number among those given: each part it takes stands for one, and a place given two keeps the other. Then the operations made and the values let go as they were, the last first. |
| `PartUpped` | 1181 | A part of a block given a holder: its number among those given, its place, and what it is of the block. |
| `part upped put` | 1183 | A place given a holder put under the block it is a part of; one that is no part of a block is left out. |
| `unpack one` | 1189 | For one value let go, the unpack of its parts when some got one more holder and the operation reads nothing else of it, with the shape of its block and the numbers of the parts it takes; otherwise it stays let go. |
| `in block of` | 1215 | Whether a place is a part of the block of x. |
| `read apart` | 1201 | An atom the operation reads is apart from the value: not read from it, or read from one of the parts it gives up. |
| `chain apart` | 1205 | — |
| `run reused` | 1226 | A value let go whose constructor is known (made here, a case of a choice on it, or taken apart as one) is taken apart, its parts let go by the shape of the constructor, and keeps its block when the operations that follow it, up to the next choice, join or end, make a constructor of that many parts: that value is made in it (`Reuse`). Else it is let go where it was, at its last use (FR-COMP-002 point 2): no block is kept past a point where no value can take it. |
| `BlocksGiven` | 1234 | What is known in a run of statements up to the next choice, join or end: the constructor and the parts of each value; how many values of each number of parts the run still makes; the blocks that wait for one of them, by the order they were given, and the orders by the number of parts, the last first; the next order. The values a run makes are counted once and each is taken off as it is passed, so a value let go asks one search and no walk of what follows it. |
| `block wanted` | 1237 | Whether a block of n parts is wanted: the run makes more values of n parts than blocks wait for. |
| `block waiting` | 1240 | A block given waits for a value of its size: kept by its order, its order the last of its size |
| `block handed` | 1244 | The last block given of n parts, and what waits without it. |
| `value made` | 1252 | A value of constructor s with n parts made at q. |
| `reused` | 1255 | A value let go whose number of parts is known (made here, a case of a choice on it, or taken apart as a constructor, whose shape says its parts) keeps its block when the operations that follow it, up to the next choice, join or end, make a constructor of that many parts: that value is made in it (`Reuse`). Else it is let go where it was, at its last use (FR-COMP-002 point 2): no block is kept past a point where no value can take it. The parts of a constructor are in the test that found it (`OnCtor`). |
| `size unpacked` | 1284 | The number of parts of a value taken apart: known before, or the parts of the constructor its shape names (a value of a type of one constructor is taken apart with no choice before it). |
| `case known` | 1293 | The sizes with the number of parts of a value, when a case tests its constructor. |
| `makes ahead` | 1350 | How many values of each number of parts the operations make up to the next choice, join or end. |
| `waiting let go` | 1357 | The blocks no value took are let go, the last given first. |
| type `RunLet` | 1371 | A part of a constructor or a tuple that cannot change is read right after the `Let` that binds its value, or at the start of its run of `Let` when the value comes from before the run. A read changes nothing, so the body computes the same; and the last use of the value then comes before the operations that take its parts, so `parts taken` finds each part given a holder and the value let go around one operation, and the value gives its parts up (`Unpack`): a list held in a field of a value of one holder grows in place. The count of a list or a text is read there too: read after the list grew, it would keep it held while it grows. A run ends at the first statement that is no `Let`, and a part read in an arm stays in it, where the shape of the value is known; but what always holds of a value (`fact read`) is read in the run already where the run gives that value, or a part of it, to a place that may change it, and only such reads of it follow (`raised early`). |
| `AlwaysHeld` | 1376 | What always holds of a value while it lives, and costs the same to read whatever its size: the count of a list or a text, or part k where every value of its type has it. It is read with no test, so it may be read wherever the value lives. |
| `FactRead` | 1377 | A fact read: the value, and which of its facts. |
| `fact key` | 1380 | The key of a fact in a table of the facts of one value: one for each, whoever keeps the table. |
| `fact read` | 1384 | The fact a right side reads: a count, or a part every value of the type has. |
| `ReadBelow` | 1393 | What the bodies below a point read of the values bound above it: the facts of each value, one read for each, and the places read in any other way. |
| `reads first` | 1398 | — |
| `takes to change` | 1401 | Whether an operation of the runtime may change the value at a place: what is known before the modes are. |
| `reads raised` | 1413 | `within` holds the value each part read above lies in. |
| `end raised` | 1428 | The end of a run, each body inside it with its reads raised, and what those bodies read. |
| `case raised` | 1444 | One case of a choice. |
| `other raised` | 1449 | The way of every other value. |
| `nothing below` | 1455 | A path that ends reads nothing after. |
| `below reading` | 1458 | Places read in another way than by a fact. |
| `below joined` | 1461 | What two ways read. |
| `facts united` | 1465 | The facts of one value read in two ways: of a fact both read, the read of the first. |
| `facts at` | 1471 | The facts of one value; none when it has no entry. |
| `unbound below` | 1477 | Above the statement that binds q nothing reads it. |
| `read below` | 1481 | What is read from a statement on: a fact is told by its value. |
| `raised early` | 1492 | The reads below that a run makes already, before it gives a value to a place that may change it: the count of that value, and every fact of the values it lies in, which can then give their parts up. Not those of a value something reads whole: it stays held in any case. Each is bound at a place of its own (`EarlyRead`), which the reads below take (`facts again`). |
| `given to change` | 1500 | The places an operation may change. |
| `values around` | 1505 | The values a value lies in, from the nearest out. |
| `early reads` | 1511 | The facts of the value at x that the bodies below read and the run does not. |
| `early read` | 1514 | A read below at the place of its own the run gives it. |
| `reads count` | 1517 | Whether a read asks for a count. |
| `facts again` | 1526 | A fact read above is not read again below: its place is the one that holds it. A count is a number no block holds. Of the parts a holder is counted for, only those a run read early serve below: another is read again where it is needed, and takes a holder there or none (`parts given`). |
| `fact met` | 1535 | The place that holds a fact read above on this path. |
| `fact noted` | 1540 | A fact read here, kept for the paths below when it may be used again. |
| `used again` | 1545 | Whether a part read above serves below: no holder is counted for it, or the run read it early. |
| `rests last` | 1552 | The reads of a tier with those of the rest of a list after the others, so the read of the rest is the last read of its list. |
| `reads rest` | 1555 | Whether a statement reads the rest of a list. |
| `let run` | 1561 | The `Let` that open a body, and the statement that ends them. |
| `read source` | 1572 | The value a `Let` reads a part of, when it reads one that value may give up (`part of value`). |
| `is part read` | 1577 | — |
| `read unbound` | 1583 | A read whose value is bound before the run. |
| `read placed` | 1587 | — |
| `reads of` | 1595 | The reads of parts of the value bound at q, in tiers: its own parts in their order, then the parts of those parts; each value is read for the last time before any of its parts is read. |
| `reads in tiers` | 1598 | — |
| `reads on` | 1603 | The reads of the parts of the value bound at q, in their order. |
| `run let of` | 1606 | The `Let` of a pair of a value and a read of its part. |
| `cancelled` | 1610 | — |
| `own function` | 1619 | The function with its parts read first, its holders counted, parts taken, blocks reused, the holders added and taken back at once removed, and a call after which nothing is let go written as the last act (`tails written`; FINDINGS E588). |
| type `Giving` | 1645 | A value with a holder of its own whose parts the run reads gives every counted part up in one `Unpack`, right after the last statement of the run that reads it or a value made holding it (a function value, a value made of it): each part takes there a place of its own (`Unpacked`) that holds the word of its first read, not read again (a part of a value that lives cannot change, 16 R9; reading it again wrote the same load twice), and every later read of a part reads that place. The parts are then values like any other, and the one rule of this stage (`counted body`) places their holders: a part taken once is moved, a part taken twice gets one more, a part read after it was taken keeps its holder to its last read, a part read by nothing is let go at once. Before the `Unpack` the parts are borrowed from the value, which is alive. Not given up: a value read after the run, one its last read gives away, one whose holding value is read after the run. A list in a field of a value of one holder then has one holder when it grows. One walk finds the last reads, one walk writes the run. `outside`: what the code after the body reads (the code of the joins it jumps to). The places given up take the same names on every path, since the facts of a place hold on every path. |
| type `PartRead` | 1649 | A read of a part in the run: its place, the number of the part, whether it holds a count, and the statement that reads it. |
| `GivenAt` | 1653 | The values that give parts up, by the statement after which they do, with the numbers of those parts; and the place of each part given up, with that statement. |
| type `LastRead` | 1656 | The last read of a place in the run: its statement, and whether that read gives the value away. |
| `ToldBody` | 1662 | A body as the walk from the end of its paths finds it: its run, its end, what it reads of what is bound above it, from its start and from its end on, and the parts that outlast their value in it (`parts lasting`). They are found at once, from the end of each path: no body is read again for each body around it, so a run of n joins, each in the code of the one before, costs n. |
| `ToldEnd` | 1666 | The end of a run, the bodies inside it told: a join with what its code reads from above, a choice with its ways, or the end of a path. |
| `ToldWay` | 1670 | A way of a choice: its test (none for the way of every other value), its body, and what the choice reads in all but that way. |
| `Borne` | 1674 | What comes to a body from those around it: the places of the parts given up there, the parts read there of each value, the last first, and the values made there that hold a value. |
| `parts given` | 1783 | A body with its parts given up, from what comes to it from above and the values read above that it reads no more while another way does (`dropped`): those give up here the parts read above, then each value of the run gives up its own (`value point`). |
| `end given` | 1798 | The end of a run with the bodies inside it given their parts: a join, each way of a choice, or a path, whose places take the names given above. |
| `way given` | 1810 | One way of a choice: the values the other ways read and it does not are told to it, and may give their parts up at its start. |
| `tested way` | 1816 | The case of a way that has a test. |
| `other way` | 1820 | The body of the way of every other value. |
| `parts let go` | 1827 | The reads above a body of the parts value x gives up in it, in the order they were made: x has a holder of its own, nothing after the run of the body reads it, and no part of it is read by the code of a join around the body, which every way to that join must leave as it was. |
| `parts wanted` | 1833 | The parts of x read above that the body reads, each before the parts of its own that are. |
| `part wanted` | 1836 | A part of a value read above a body, with the parts of that part, when the body reads any of them. |
| `read by joins` | 1843 | Whether the code of a join around a body reads a part of x read above the body, or a part of that part. |
| `held above` | 1847 | A value has a holder of its own from above: it is owned, or it was given up there. |
| `part borne` | 1854 | A part read in a run, for the bodies inside it: not one that was read above the run, nor the rest of a list, which is a list of its own, nor a part read while the value it lies in was still held by another. |
| type `ReadOnce` | 1680 | The parts read so far on a path: the place of the first read for each read left out, and the parts of each value by their numbers. |
| `body told` | 1682 | What a body is, from the end of its paths: each statement of its run, its end, and the places read from above. A second read of a part takes the place of the first on the way down (FINDINGS E591). |
| `let told` | 1696 | A statement put before a body told: what is read from it on. |
| `join told` | 1699 | A join, its code told first: its rest reads what that code reads by the jumps to it. |
| `choice told` | 1706 | A choice with its ways: it reads the atom chosen on and what its ways read. |
| `way told` | 1711 | A way of a choice with what the others read. |
| `path told` | 1715 | The end of a path: what it reads itself, and after it what the code of the join it jumps to reads. |
| `end told` | 1720 | A body of no statement but its end. |
| `parts lasting` | 1728 | The parts that outlast their value, by what a statement takes and what is read after it: the value, or another part of it, goes to a place that takes it, and the code of a join around, which every way to it must leave as it was, reads the part later on that path. A number taken is copied, and nothing writes in the value it was read from: only a value on the heap (`on heap`) is taken from it. A part read later on the path before any join is none of them: the value gives it up in the way, before it goes. |
| `value leaves` | 1733 | Whether a place takes a value from the one that reads it: it keeps it, or takes its rest. |
| `lasting beside` | 1736 | The parts that outlast a value taken: its own, and the other parts of the values it lies in. |
| `lasting under` | 1742 | The parts of v read so far on the path that the code of a join reads later, itself or by a part of it. |
| `lasting part` | 1745 | One part with those of its own parts, when the code of a join reads any of them. |
| `lasting around` | 1752 | The same of the values v lies in: their other parts. |
| `joins read` | 1758 | Whether the code of a join a path goes to reads a place. |
| `part met` | 1763 | The first read of the part a statement reads, when the path has one: of the same constructor, since the same number under another is another part. |
| `one head` | 1770 | Whether two reads are of one constructor, or of one kind of block. |
| `part remembered` | 1774 | The first read of a part on a path, noted by its value and number. |
| `parts seen` | 1861 | The reads of parts of a value met so far, by the number of the part; none for a value of which none was. |
| `reads above` | 1867 | The places read from a statement on, by those read after it: its own place is bound there, so it is none of them. |
| `held apart` | 1874 | A counted part that outlasts its value (`parts lasting`) takes a holder of its own at the read (`MayChange`), so the value goes whole, or changes in place, while the part is read later. Any other part borrows. |
| `root owned` | 1881 | Whether the value a place lies in, at the last, has a holder of its own: a part of it is then given up in turn, and what lies in that part may outlast it. |
| `holders noted` | 1888 | The values made in the run holding a value whose parts it reads, by that value: a statement that keeps the value at a place that does not give it away (a function value, a value made of it). |
| `holder noted` | 1891 | — |
| `last noted` | 1904 | The last statement of the run that reads each place, and whether a read there gives it away. |
| `last put` | 1907 | — |
| `value order` | 1923 | Each value whose parts the run reads, with those reads, in the order of its first read: the value a part lies in comes before the part. |
| `value first` | 1928 | — |
| `value point` | 1942 | A value whose last read in the run keeps it gives every counted part up after that read. A value whose last read gives it away gives up, just before that read, the counted parts read there or later: each takes a holder of its own, so the value goes whole to the place that takes it, and no part read keeps it alive past it. A value has a holder of its own when it is owned, or when it is a part that the value it lies in gave up: it gives its own parts up no earlier than the point where it took its holder (`holder point`), and a read of its parts before that point reads a value still held by the value it lies in, borrowed. A part given up whose parts were read before gives them up like one given up before their first read: the place given is what decides, not the order of the reads. |
| `parts to give` | 1961 | The numbers of the counted parts a value gives up after a statement: of a constructor or a tuple, each one read; of a list, its first item and its rest, only where the rest is read once, by that statement. |
| `gives some` | 1969 | Whether a table of parts given up names any part. |
| `in list` | 1973 | Whether a part read is a part of a list. |
| `gives rest` | 1976 | Whether a part read is the rest of a list. |
| `holds own` | 1979 | Whether a value has a holder of its own where the run reads its parts: owned, or a part its value gave up, wherever its own parts were read. Why: a read of its parts before the point where it was given up reads a value still held by the value it lies in, borrowed; what decides is the place given, not the order of the reads (law 4: no order that decides). Why not "given up before the first read of its own parts", the rule before: `reads first` puts the reads in tiers for each value read from before the run, so the second part of a value is read after the parts of its first part, and that first part, given up after them, never gave its own parts up: the list in a record in the value of a combinator was copied at every round, the square (FINDINGS E483). |
| `holder point` | 1988 | The statement after which a value has a holder of its own: the point where the value it lies in gave it up, or 0 for a value owned from the start of the run. A part gives its own parts up no earlier than that point. |
| `given at` | 1995 | The value gives the parts held up after a statement: the point, and the place of each part given up there: that of the first read of each part. Why: the other reads of a part are renamed to the place of the first (`value given`); were they values of their own, a part read twice would be unpacked twice at the same place given, which the verifier of M refuses ("defined twice on one path", the first build of the rule of FINDINGS E483). |
| `outliving point` | 2002 | A value given away at a statement gives its parts up just before it, when that is no earlier than the point where it took its holder. |
| `parts outliving` | 2008 | The parts held a place of which is read at statement `at` of the run or later, or after the run. |
| `read from` | 2011 | — |
| `later at` | 2016 | — |
| `last of` | 2021 | — |
| `given let` | 2031 | One statement of the run, its reads of parts given up before it renamed; then, for each value that gives parts up after it, each of those parts in a place of its own holding the word of its first read (`Use`), and the `Unpack`. The values of one point give up in the order of their first read, so a value comes before the parts it gives, and a part given up at the point where its value gives it unpacks the place it was given. |
| `part again` | 2064 | The place a part given up takes at the `Unpack`: the word of its first read when the value is owned or the read came after the value took its holder; else the part read again from the place given. Why: a first read made before borrowed through the value it lay in, which the counts may let go between its `Unpack` and that of the part (a fold over pairs read from a list: the pair is let go there, and the word of the list was read after it, FINDINGS E483); a part of a value that lives cannot change (16 R9), so the word read again is the same. Why not always read again: a read after the holder already holds the word, and a second load is work the program does not need. |
| `value given` | 2037 | — |
| `given lets` | 2053 | The `Unpack` of a value: what a list leaves is its rest, bound at the place given to it; any other value leaves nothing the program reads. |
| `place named` | 2070 | A place, or the name it took. |
| `atom named` | 2075 | — |
| `read table` | 2088 | Every read of a part in the run, by the value it reads from, in their order: one walk of the run, so a value asks only the reads of its own parts. |
| `read noted` | 2091 | — |
| `reads at` | 2096 | — |
| `block read` | 2100 | The value a part read reads from, and the shape of its block. |
| `HeldHere` | 2117 | On every path each holder is given away or let go exactly once, and no value is read after its last holder let it go: a leak or a double free is found at build time, at the function that has it. What a path holds is a number of holders for each variable, and whether it got one more on the path; a jump gives its join the holders it has, and every jump to one join must give the same. A value marked `Sole` is no part of another value, no borrowed one, and got no holder on any path to it (16 R13). A value whose last holder went is not in the table: two jumps are compared by what is alive there, not by all the function held before. Every jump to a join starts from the holders held where the join begins, so two of them differ only in what one of the paths moved since: the places moved are kept with the join, and only those are compared. To compare all that is held would cost n at each choice of a chain of n (FR-COMP-047 point 11). |
| `JoinHeld` | 2121 | The holders where a join begins with the places moved since on the path, or those of the jumps to it with the places that differ there from where it began. |
| type `HeldState` | 2125 | What a path holds; the faults found; the joins around the code, the innermost first; and the jumps met to each join. |
| `owned faults` | 2127 | The faults of the holders of a function: values leaked or let go twice, read after let go, or marked sole when they are not. |
| `holders at` | 2133 | — |
| `holder born` | 2166 | The counts with one holder for a variable that is an owner. |
| `holder made` | 2173 | A `Let` gives its place a holder when its right side makes a value: a part read borrows from its block, and a part an `Unpack` gives gets its holder there. |
| `held count` | 2138 | How many holders of a place the path holds, zero if none. |
| `holders put` | 2142 | The holders of a place on the path from here on: the one function that changes them. |
| `holders moved` | 2152 | A place noted with the innermost join: moved when its holders are not those where that join began. |
| `since moved` | 2159 | The places whose holders are not those where the join at l began: some join between moved them. |
| `held walk` | 2180 | Walks a body counting the holders on each path and gathering the faults found. |
| `held arm` | 2199 | An arm of a choice starts from what the path held before it; what it finds is kept. |
| `sole checked` | 2204 | A `Reuse` or an `Unpack` marked `Sole` of a part, of a borrowed value, or of a value given one more holder on this path is a fault. |
| `sole fault` | 2231 | The state with the fault of a place marked sole that is a part of another value, borrowed, or given one more holder. |
| `holder upped` | 2239 | An `Inc` gives its value one more holder on this path. |
| `held given` | 2247 | The holders an operation gives away, the values it reads, then the holders it adds. |
| `held spot` | 2255 | The state after an operation takes one atom: a holder is given away when the position keeps it, else the value must be alive; faults are added otherwise. |
| `holder gained` | 2265 | A value with n more holders on the path (one less when one is given away or let go). |
| `is alive` | 2273 | A value is alive when a holder of it is held, when the caller holds it (a borrowed parameter), or when the value it is read from is alive; a value read from a place that holds no count is a word, which no holder lets go (a truth value held as a counted member, ADR-0039). |
| `rhs gains` | 2282 | The holders an operation adds: one more for `Inc`, and the parts `Unpack` gives. |
| `held ended` | 2308 | The state with a fault for every value still held at the end of a path. |
| `held jumped` | 2313 | A jump: the first jump to a join tells what its code starts with; another must give the same, and a value one of them gave one more holder has it there. |
| `jump upped` | 2323 | — |
| `jumps met` | 2328 | — |
| `jumps put` | 2333 | — |
| `consumes` | 881 | Whether a place may let its value go or change it while the operation runs: an entry that takes it, a function that owns its parameter. (A value made, a function value, a join held keep theirs whole; `Unpack` reads the parts it names, then lets the value go.) |
| `clashing` | 1015 | The values a place of the operation consumes (`consumes`) and another place reads. A set, as are the values read. Why a set: an operation of n places (a list of n values written out) asked each place in a list of the others, n squared for one statement (FINDINGS E475, the wide tree: the counts of a list of 2 000 and 4 000 pairs 210 and 785 ms). |
| `clash of` | 1020 | A place consumed that another place reads joins the set. |
| `vars read` | 1028 | The values an operation reads at the places that do not keep them, with the values a part read there is taken from: a part lives as long as its value. (a set) |

**Parts read first.** `reads first` puts each read of a part of a constructor or a tuple that cannot change right after the `Let` that binds its value, before `counted function` gives the holders. A read changes nothing. The last use of the value then comes before the operations that take its parts, so `parts taken` finds the part given one more holder and the value let go around one operation, and gives the parts up (`Unpack`): a list in a field of a value of one holder, or the first of a pair given back by a call, grows in place instead of being copied at each step. The lexer, the layout of the reader, the slots of stage 9 and the encoder each grew such a list once per token, statement or instruction; each step copied it, so the build was quadratic in the length of a function. Not chosen: a pass that moves the `Dec` of a value earlier (the part read after the operation still keeps the value alive); a rewrite of each such function to carry its list apart from the record (the same fault would come back in the next function written this way, law 4). A read inside an arm stays there: the run ends at a `Switch`, so a part is read only where the shape of its value is known. When the parts of one value go to several operations, or a part is read after another is taken, the value is let go only after the last of them, and a part it still holds has two holders when it grows. So `parts given` opens, before the holders are placed, a value of one holder whose parts the run reads, right after the last statement that reads it or a value made holding it (a function value that reads a field, say): the parts are read again there into places of their own, and one `Unpack` gives each counted part its own holder, and the parts are values like any other, so `counted body`, the one rule that places holders, moves a part taken once, gives one more to a part taken twice, keeps a part read after its taking to its last read, and lets a part read by nothing go at once. Two reads of one part are one value, the later reading the first. Not chosen: a second walk over the code already counted that moves the holders of the parts by hand (it was written, and each new shape of code broke it: two names of a part, a part read after it was taken, a part taken twice; law 3, one rule for holders).

**What always holds of a value is read before it changes hands** (FR-COMP-047 points 2, 10 and 13; FINDINGS
E770). Two things of a value can be read wherever it lives, with no test and at one cost whatever its size:
the count of a list or a text, and a part that every value of its type has (`fact read`). Written after the
list was made longer, such a read keeps the old value held, so the list has two holders and is copied: n
times in a loop of n. So the run reads them first (`reads first`), and a fact that only a way of a later
choice reads is read in the run already when the run gives that value, or a part of it, to a place that may
change it (`raised early`). A fact read above is not read again below (`facts again`).
- **Why only before such a place.** Else nothing is won, and a way that does not need the fact would pay for
  the read.
- **Why not when something reads the value whole.** It is then held in any case.
- **Why not a part read after a test** (`AfterTest`). It lies only in the values the test chose: read before
  it, it would be a word of another value.
- **Why twice**: before the modes of the parameters are known, for what the runtime may change, since a value
  that gives its parts up decides those modes; and once more with them (`counted function`), for a function
  that owns its parameter. One rule, told which places take a value to change it.
- **Why told from the end of the paths** (`ReadBelow`), by value and number: each body is walked once, and n
  ways that read one fact ask for one read.
- **Why not each program written with its reads first.** `if selected` of the encoder was (E769), and ten more
  functions of the compiler asked a list for its count after they had made it longer. Any program may be
  written so, and the next one would copy again (law 4).


**Parts given up in one way of a choice** (FR-COMP-047 points 10 and 13; FINDINGS E768). The parts of
a value are read above a choice; one way gives the value back whole, another reads only its parts. In
the second the value is read for the last time at the choice itself, so that way gives the parts up at
its start (`parts let go`), as if it read them there: a pair whose list it makes longer grows that list
in place. A value does this in a way when it has a holder of its own, the way reads nothing of it but
its parts, and the code of no join around the way reads one of those parts: every way to a join must
leave them as they were (`read by joins`). A part of a part goes with it: the value gives its part up
first, and what that part holds is read again from its new place, as the word read above the choice was
borrowed through the value (`part again`).
- **When a part takes a holder of its own at its read** (`parts lasting`, `held apart`). The one part that
  cannot be given up in a way is the one the code of a join reads. If a way to that join takes the value,
  or another part of it, the read above would keep the value held and a list in it would be copied: so
  that part holds itself from the start. A number taken asks
  nothing: it is copied, and nothing writes in the value it lay in (asked of it too, the turns of a map lost
  the blocks of their nodes). It is asked along each path. Not chosen: a holder of its own for
  every part read somewhere after the choice, with its value read somewhere after it (it was so). With
  parts given up in the ways, a field asked for its length above a choice and made longer in one way then
  had two holders, and its list was copied at each step.
- **Why two walks.** What a way reads no more is what the other ways read and it does not, so it is
  known from the end of the paths; the parts read above are known from the start. One walk from the end
  says what each body reads (`body told`), one from the start gives the parts up. One walk alone would
  read each body again for each choice around it, the square of the depth.
- **Why not the parts read in each way instead of above.** The choice may need them, and one read above
  is one read in the code, not one for each way.
- **Why not in `once by` alone, with its pair taken apart by hand.** Any program may be written in this
  shape, and the next one would copy again (law 4).

**A list at its last use becomes its rest** (16 R4, FR-COMP-047 point 3; FINDINGS E585). `x:xs`
reads two parts of a list: its first item, and the list after it. The first lies in the vector; the
second is a list of its own on the same vector, which the runtime made at each read, with a holder
more of the vector, and the list matched was then let go. When nothing reads the list after the
read of its rest, `Unpack` gives both: the first item takes its holder at a place of its own, and
the value of the `Unpack` is the rest. The runtime (`list_rest_taken`) finds one holder of the list
and moves its start one item on: no list is made and nothing is counted. With other holders it gives
a list of its own, as before, and the list matched keeps its items.
- **Why the rest is the value of the `Unpack`, not one of its parts.** A part is a word that lies in
  the block and is read before it is given up. The rest is no word of the list: it is the list, once
  the first item is gone. So the `Let` of its read goes, and the `Unpack` binds its place.
- **Why only at the read of the rest** (`parts to give`). Read earlier, the rest is a list beside the
  one matched, and both hold the vector: nothing is left to save. `rests last` puts the read of the
  rest after the other reads of the list, so it is the last one whenever no operation takes the list.
- **Why a parameter whose rest is read is owned** (`GivesRest`, `given flow`). Lent, the list stays
  the caller's and each rest is a list made. Owned, a list the caller holds too pays that once, at
  the first item: from there on the walk has a list of its own.
- **Why the item nobody takes is let go at once** (`given` 0). It would else lie before the start of
  the list, held, until the whole vector goes.
- **Why a list left with no item is a new one.** An empty list holds no vector (FR-COMP-024 point 4),
  so a tail kept after a walk keeps no memory of it.

**Parts of parts.** A part given up by its value has one holder from the `Unpack` on, so it is a value like the one it lay in: when the run reads its parts after that point, it gives them up in turn after its own last read (`holds own`: owned, or given up, wherever its own parts were read; `holder point`: no earlier than the point where it was given up; `GivenAt` keeps the place of each part given up with its statement). A read of its parts before that point reads a value still held, borrowed, so the order of the reads never decides (FINDINGS E483). For that point to come before its parts are read, `reads first` puts the reads in tiers (`reads in tiers`): the parts of a value, then the parts of those parts, so each value is read for the last time before any of its parts. A list in a record in a record then grows in place: the state of a fold of the reader (`Bounds` in the result `Out` of a combiner), or of a user program that writes the same shape (FINDINGS E469). Not chosen: the reads depth first with a second walk that opens a part after its own reads (its parts would already have been read, borrowed, from the value still alive, and a copy made at the growth, the fault itself); a rule for one depth (a record in a record in a record would copy again, law 4). Values are taken in the order of their first part read (`value order`), so the value a part lies in is decided before the part.

**Why a walk carries what is alive and no more (FR-COMP-047 point 11; FINDINGS E578).** A function whose body has n calls opened into it is n joins, each in the code of the one before. A set that keeps every place the walk has met has then n members at each join, and n joins cost n squared; so did a body read again for each body around it. The rule is one for every walk of M that carries a set: a place leaves the set where it is bound (`reads below`, `reads above`, `given kids`), a value whose last holder went leaves the tables of the verifier (`holder gone`), a row of a set that holds nothing is no row (`key map row put`), and what a body reads is given by the walk that writes it (`GivenBody`), not asked by a second walk. What is carried is then what is alive at the point. Not chosen: a limit on the calls opened into one function (a silent limit, and the code would be worse for no cause of its own); a table of what each body reads kept beside the tree (a second home for a fact the walk has in its hand).

**Why a place that a join reads is said by the join alone (`Ahead`; FR-COMP-047 point 11; FINDINGS E765).** At each choice the walk asks, for each way, what another way uses and this one does not: that is let go there. Two ways of a chain of choices end at the same join as a rule, and what the code of that join reads was both in the table of the join and, when the other way reads it too, among the places read before a jump. The two ways then differed on paper in all that is alive, and n choices with n values alive cost n times n to find that nothing is let go. A place the join reads is now taken out of the other set where the two ways meet, once, so what is left in each set is what tells the ways apart; a way is compared with the others (`ahead beside`), not with the whole choice, whose largest part is the way itself; and the difference of two sets parts one tree by the other, so it costs the smaller. The walk also keeps the holders and no other place, since only a holder is ever let go. Two joins of which neither goes to the other are told apart by all they read, and n conditions that choose between them ask it n times: the answer is kept by the labels of the joins (`JoinsApart`; FINDINGS E766) and handed on by the walk, so it is worked out once in a function. Not chosen: a number for each set, equal sets the same number. It says at once that two sets are equal, and what is asked is what one has and the other has not.

## `lib/middle/opt/holders.ridgun` (346 lines)

| Function or type | Line | What it does |
|---|---|---|
| `OneHolder` | 26 | Why a variable has one holder: its value was made in the body, or whoever gave it says so, by its node of the program: a parameter of the function, or the result of a function it calls. |
| type `SoleEnv` | 30 | The nodes of the program: for each function, by its number, the node of its first parameter; the node of the result of function 0, the others after it; and the nodes given a value that may have more holders. |
| type `SoleSeen` | 35 | What one walk of a function finds: the body with each block reuse and each unpacking of a value of one holder marked `Sole`, and what it gives to each node, its own result and the parameters it calls that keep their value: why that value has one holder, or none when it may have more. |
| `known owners` | 42 | The program with each reuse and unpacking of a value of one holder marked sole, found by two fixed points over the components of the graph of calls: functions whose results are new, and parameters every call gives a value of one holder. |
| `values given` | 52 | The parameters of a function reached as a value are given values nobody here knows. |
| `node given` | 59 | What one place given a value says of its node: lost, resting on another, or nothing when the value was made here. |
| `sole walked` | 66 | The walk of a function that marks sole reuses and unpackings, with whether every path gives a new value and the calls it makes. |
| `sole param` | 74 | Adds a parameter to the places of one holder when every call gives it such a value and the function owns it. |
| `alone noted` | 81 | A variable of one holder, unless what it rests on is lost. |
| `has one` | 88 | Whether a variable has one holder at a point. |
| `sole walk` | 93 | One walk from the start of each path, with the variables of one holder on it. The code of a join starts with none: its jumps may hold different ones. |
| `result alone` | 116 | A result is new when its value was made in the body or by a function whose results are: one that gives back what it was given gives no new value. |
| `call alone` | 122 | What a call of a function of the program gives; nothing is known of one the program does not have. |
| `sole cases` | 127 | The cases of a choice with their bodies replaced by the walked ones. |
| `sole other` | 132 | The walked default of a choice, if it has one. |
| `sole kept` | 140 | A holder added takes the variable out of those of one holder. |
| `sole before take` | 146 | The variables of one holder an operation finds when it takes a block: the block taken is the last use of its variable, so only the other places that take a holder count (E422). |
| `blocks taken` | 151 | The atoms whose blocks an operation takes: the value a reuse or an unpacking gives up, the tensors a loop renews. |
| `less once` | 177 | The atoms of a list, each atom of a second list taken out once. |
| `without first` | 180 | A list without the first atom equal to the one given. |
| `atom unheld` | 186 | The variables of one holder, less the variable of an atom. |
| `holder takers` | 197 | The atoms an operation gives a holder of: the places that take one (`rhs positions`) and those given one more (`added holders`). |
| `takes holder` | 200 | Whether a place takes a holder: a value kept, an entry that takes it, a holder the runtime keeps (the value has more than one holder after the call), a parameter that owns it. |
| `added holders` | 214 | The atoms an operation gives one holder more: that of an `Inc`, and those given to an entry of the runtime, which may give back what it is given with one holder more (`value copied`, E422). |
| `out marked` | 292 | An output of a loop the build knows the holders of: a block renewed of one holder needs no test; a write in place into a tensor of one holder is apart from every tensor but itself. |
| `sole born` | 245 | A variable bound to a value made here, or to the new result of a function, has one holder; so has the block a value of one holder gave up. Each place the values of a loop of one holder hand their parts to has one holder: every value a loop gives is new, a tensor it made or renewed or a fold, so a round that joins loops of several outputs asks no holder (FR-COMP-047 point 14). Why not every part of a tuple of one holder: a tuple made of a shared value holds it with more holders; only a loop's values are new by what a loop is. |
| `alone from` | 276 | Places that have one holder for the reason given, if there is one. |
| `loop values place` | 283 | A place that holds the values of a loop that gives several (`loop bound`), in its own function or opened into another (`Inlined`). |
| `sole marked` | 298 | The right side with a reuse or unpacking of a value of one holder marked sole. |
| `sole calls` | 326 | What a call gives the parameters that keep their value. |
| `sole call fact` | 329 | The fact of one call position: its function, parameter and whether the atom given has one holder, when the function keeps that parameter. |
| `called first` | 335 | The node of the first parameter of the function a name calls. |
| `atom alone` | 340 | Why the value an operand holds has one holder, or none. |

**Why a value of one holder is found by one walk (`known owners`; 16 R13; FINDINGS E752).** A parameter has one holder when every call gives it a value of one holder, and such a value may itself be a parameter or the result of a function. That is a graph: each function is walked once, and says for each parameter and result it gives whether the value was made there or on which other it rests (`OneHolder`). The ones given a value that may have more holders are lost, and so is all that rests on them, each edge followed once. A table cleared by rounds until it stands still walked the whole program once for each step of a chain of parameters.

## `lib/middle/opt/identities.ridgun` (726 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `InView` | 40 | What is known on a path: the value each variable was made by, the atom read in place of a variable, the constructor a choice found a variable to have, the value and position each part that cannot change was read from, the joins one jump reaches, with their parameters and code, the number of jumps to each label (counted once for each round, in one walk), and how each variable bound so far is held; and the lists one statement alone reads, to join them to another. |
| `ItemsSeen` | 45 | The items of a list in view, in order: those written, or those of one list and then those of another. A list joined to another holds the two as they stand, so a chain of n joins is n nodes; its items are written in a row once, where the list made is read by something else than a join. | 1.1.68.175 |
| `ListWritten` | 48 | What lists put together are: a list whose items are all in view, or a right side of M. | 1.1.68.175 |
| `simplified program` | 50 | The program with every function simplified. |
| `simplify function` | 53 | The identities applied to a function until it does not get smaller. |
| `param let` | 57 | A parameter of a join or a copy bound to the atom given for it. |
| `held given` | 61 | The view with how each of the variables is held. |
| `type of held` | 64 | — |
| `atom held` | 69 | How an atom is held, by how each variable is (`iv_held` of the view, or the types of a function): a variable as it was bound; a number a word; unit; any other constant a counted value. |
| `atom placed` | 81 | The rest with atom a read in place of q when the two are held alike; else q bound to it. |
| `atom known` | 87 | The atom read in place of an atom on this path. |
| `known values` | 94 | One walk from the start of each path: every identity that holds on the path is applied. |
| `known let` | 112 | — Two tensors asked whether they are apart (`Apart`, 06 Joining) that are one atom are not: the arm that runs the joined loop is then reached by no path (a function given one tensor twice, opened at its call). |
| `real let` | 169 | A real put in a block or read out of one, on a path where the other side of the crossing is in view: the atom that is it already; else the crossing, in view for those after it. | 1.1.68.176 |
| `real of block` | 175 | The real a block holds, when it is known: one written in the source, or put in it in view. | 1.1.68.176 |
| `block of real` | 185 | The block that holds a real, when there is one: of one written in the source, or the one it was read out of in view. | 1.1.68.176 |
| `row over words` | 197 | An operation whose row asks its operands at run time what they are, on operands the build knows all to be whole numbers, or all truth values: the row of that operation for them (03, M). A function written for any type leaves such a row where it is opened for a type. |  |
| `words held` | 207 | — |  |
| `compared` | 217 | The truth value of row k on xs when the build knows it: a comparison of two whole numbers, or of one whole number held in a word with itself (a Real is never compared with itself here: a Real that is no number is not equal to itself). Else none. |  |
| `order judged` | 224 | — |  |
| `region known` | 236 | A row on a region made in view (16 R16): the tensor it is a region of; the count of its places, when it is of every axis of its tensor and the count of each axis gone along is a number small enough that the product is a word (no fold can overflow). Else none. |  |
| `places counted` | 246 | — |  |
| `atoms given` | 318 | Each place read as the atom given for it from here on. |
| `part in view` | 333 | Part k of a value built in view by a constructor or as a tuple: the atom it was built with. |
| `part noted` | 324 | A part of a constructor read is in view by the value and the number it was read from. |
| `closure called` | 375 | A function value built in view and given every argument its function takes: a call of it, with what it took from around it first. |
| `takes as asked` | 380 | — | 1.1.68.168 |
| `answered` | 385 | — | 1.1.68.168 |
| `takes all` | 388 | Whether the function of a name has exactly the given number of parameters. |
| `rebuilt from` | 398 | A value built by constructor s from parts 0 to n - 1 of one value, in order, all of them, that is known on this path to be built by s: that value. A part that can change was read with a holder of its own, so it is not a part in view and the value is a new one (FR-COMP-037). |
| `all parts of` | 406 | Whether the atoms are the parts 0, 1 and on of one value, in order. |
| `is part` | 414 | Whether a place was read as part j of a value. |
| `tuple rebuilt` | 421 | A tuple of all the parts of one tuple, in order: that tuple. The shape a part was read from says of how many parts it is. |
| `lists written` | 432 | A row on lists written with no list made only to be taken apart: two lists in view are one, the items of one in view are put on the other, a list joined to one with no item is itself. |
| `items in view` | 444 | The items of a list made in view that nothing but this join reads, as a sequence (`iv_items`). |
| `items told` | 450 | The items of a list in view, in a row. | 1.1.68.175 |
| `items under` | 453 | The parts of a sequence of items: the two of a join, none of the items written. | 1.1.68.175 |
| `items here` | 458 | The items a part of the sequence writes itself. | 1.1.68.175 |
| `lists joined once` | 466 | The places read once in a body, as a list joined to another. |
| `joined once added` | 476 | One such place added. |
| `list reads` | 482 | The places a statement reads: 1 for a list it joins or puts items on, 2 for any other read. |
| `weighed read` | 491 | One place read, with that number. |
| `read weighed` | 471 | The number of a place added to what it had. |
| `list put` | 498 | Items put on a list: one list of all of them when those of the list are in view. |
| `put again` | 509 | Items put before a list, the last one first: the first item of the list this one is the rest of gives that list back, for any number of items. |
| `rest of list` | 518 | The list a place is the rest of, when it was read so on this path. |
| `list let` | 526 | The `Let` of an operation on lists, with what it puts in view. A list a join alone reads stays as it is written and gives its items to the view; the join takes them, and `unused values` drops it. |
| `known switch` | 543 | A choice on a value whose constructor is known on this path, among cases that each answer for it, is its arm; so is a choice on a truth value the build knows among cases that each test a truth value; a case of another test says nothing the known fact answers, so the choice stays. The cases of M cover every value, so the last case of a choice with nothing for the rest is that rest: it needs no test, and a choice left with one way out is that way, as is one whose ways are all the same code (`one way`): what it asked is then read by nothing. Each arm knows the constructor or the truth value it tests, and the rest of a choice on one truth value knows the other. |
| `truth chosen` | 555 | The arm of a choice on truth value b, when every case tests a truth value: the case of b, else the rest. |  |
| `ctor answer` | 564 | What a test answers for a value of constructor s; none for a test that says nothing of it. | 1.1.68.176 |
| `kind answer` | 577 | Whether a value of constructor s is of a kind: only of one that names it. | 1.1.68.176 |
| `ways out` | 590 | A choice whose cases cover every value reduced: its last case is the rest when no default is given, and a choice with one way out is that way. |
| `one way` | 599 | A choice whose every way out is the same code is that code; any other body as it is. Two ways that bind a variable are never the same, as a variable is bound once in a function. | 1.1.68.176 |
| `rest noted` | 605 | The view in the rest of a choice on a: after one test of a truth value, a is the other. | 1.1.68.176 |
| `truth noted` | 610 | The view with b read in place of x, when x is held as a truth value. | 1.1.68.176 |
| `ctor in view` | 615 | The constructor a variable is known to have on this path, if the atom is a variable with one. |
| `case chosen` | 619 | The body of the case that tests a given constructor, else the default. |
| `known case` | 625 | A case with its body simplified, knowing that the value tested has the constructor the case tests. |
| `opened code` | 631 | — |
| `once label` | 636 | — |
| `jump counts` | 640 | The number of jumps to each label of a body, in one walk. |
| `jump at` | 643 | The label a form jumps to, when it is a jump. |
| `jump counted` | 647 | The table of jump counts with one more jump to a label. |
| `jumps to` | 654 | How many jumps there are to a label. |
| `label of count` | 657 | The label of a pair of label and count. |
| `count of label` | 660 | The count of a pair of label and count. |
| `unused values` | 667 | One walk from the end of each path: a `Let` whose variable is read nowhere after it, and whose operation cannot act, is not made. |
| `reads below` | 672 | The body with each value nobody reads, made by an operation that cannot act, removed, and the places read from its start. A place leaves the places read where it is bound. |
| `read case` | 691 | A case with the values nobody reads removed, and the places it reads. |
| `other read` | 696 | The default of a choice with the values nobody reads removed, and the places it reads, when there is one. |
| `case of read` | 702 | The case of a pair of case and places. |
| `case reads` | 705 | The places of a pair of case and places. |
| `other of read` | 708 | The body of the first of the default results, if there is one. |
| `body reads` | 712 | The places of a pair of body and places. |
| `atoms read` | 715 | The places with the variables among the atoms added. |
| `atom read` | 718 | The places with the variable of an atom added, if it is one. |
| `cannot act`, `row cannot act` | 256 | An operation that makes a value and does nothing else: no call, no row of the registry that acts or may stop the run (its row says it, 16 R6), no write, no read that can stop the run. |
| `folded` | 258 | Row k given two whole numbers: when its row is carried out by an operation of words, the number that operation gives, as the program would compute it (16 R6). Only operands small enough that the result is a word, whatever they are, are folded: no fold can overflow, here or there. |
| `word folded` | 277 | — |
| `summable` | 301 | Two numbers whose sum and difference are words: each of at most 61 bits and a sign. |
| `multipliable` | 305 | Two numbers whose product is a word: each of at most 31 bits and a sign. |
| `within` | 308 | — |
| `half word` | 311 | — |
| `half product` | 314 | — |
| `cannot act` | 724 | An operation that makes a value and does nothing else: no call, no row of the registry that acts or may stop the run (its row says it, 16 R6), no write, no read that can stop the run. |
| `lanes cannot act` | 758 | A shape read is a value; a check of sizes may stop the run. An operation on lanes acts on nothing; one that reads a tensor may stop the run at a place outside it. |
| `changed places`, `site changed`, `rhs changed` | identities.ridgun | The variables a statement of the body may change or share: each it names otherwise than to read the elements, the lanes or the shape of a tensor, or to count it (`iv_changed`, computed once for each function a round of the identities walks). |
| `lanes made` | 774 | The lanes a group was made of, read back as the same lanes: row 0 of a tensor of one row that a `MadeLanes` made here of lanes held as those read., which no statement of the function changes or shares (`iv_changed`). |
| `changed places` | 784 | The variables a statement of the body may change or share: each it names otherwise than to read the elements, the lanes or the shape of a tensor, or to count it. |  |
| `site changed` | 787 | — |  |
| `rhs changed` | 797 | — |  |
| `asks nothing of the run` | 807 | A shape read is a value; a check of sizes may stop the run. |
| `row cannot act` | 831 | A row of the registry that neither acts nor may stop the run. A row the registry lacks is refused by the verifier of M after this stage (`row unknown`); until then it is taken as one that may act, which folds nothing. |
| `numbers scalar` | 818 | A row of the registry that neither acts nor may stop the run. A row of the table of scalar operations on numbers each in a word gives a word and never stops (a division by zero gives 0, back/lir/expansion), whatever the row does on other operands. |
| `number held` | 823 | — |

**Each part once** (FINDINGS E591). A value gives its parts up at its last read in the run, and reads are
counted by name: read twice, a part has two names, and is given up at the last read of one while the
other still reads it. `body told` first makes a second read the place of the first.
- **Why not in the identities**, which already make one of two equal reads: a read moved to the start
  of its run (`reads first`) may come to lie beside its equal after they ran, and what `parts given`
  needs must not hang on the order of the passes.
- **Why along a path and not only within a run.** A way of a choice may give up the parts read above it
  (E768): read again in that way, a part would have two names there. Two ways of one choice are two paths,
  and each keeps its own reads.

**One place, one statement** (FINDINGS E589). A part of a value has its name by where it lies in the value,
so two arms that match one list bind the same names, and before the parts are given up they bind them
by the same right sides. When one path gives them up and another reads them from the value, a name
would say two things, and the facts of a place (what it borrows from, how it is held) are kept by
name. `places apart` gives the second right side a name of its own, and what is read from it in turn.
- **Why not a table of facts for each path.** Every reader of a fact would carry the path it is on.
- **Why only the second right side.** The first keeps its name, so the text of M stays that of the
  program where one statement binds a place, which is nearly everywhere.
- **Why equal right sides share a name.** They are the same read; a new name would make new places
  of what is one, and the tables larger for nothing.

**Lists put together** (16 R6, FR-COMP-047 points 4 and 5; FINDINGS E587). `[a, b] :: xs` made a list
of a and b that the join took apart at once. Its items are put on `xs` instead (`ListGrown AtFront`),
each by an entry of the runtime that writes it before the first item, in place when the list is held
alone; `xs :: [a, b]` the same after the last (`AtBack`), and `a : xs` is the first with one item. Two
lists in view are one list. `[x] :: rest`, with x and rest the parts of one list, is that list.
- **Why an operation of M, not a row of the registry.** A row has a number of operands its type
  says; one with any number of them (`WRest`) is given them in a tuple, a block made for the call.
  `ListGrown` has the list and its items, any number, and layout writes one call for each.
- **Why one call for each item.** The entry finds room or makes it once in a while (half as much
  room again, or more, each time), so n items cost n, and no array of them is laid anywhere.
- **Why only the items of a list nothing else reads** (`items in view`). `b = a :: a; c = b :: b`
  written with items would double them at each line, and a list of a thousand joined in a thousand
  places write a million. Read once, the items move: the program has as many as before.
- **Why the reads are weighed before names are replaced** (`lists joined once`). A place may stand for
  another, or be a part given back, and be read many times. The one read of the list is then no
  join, so the list is left; when the other names are gone, the next round reads it as it is.

## `lib/middle/opt/parted.ridgun` (457 lines)

FR-COMP-047 point 5 asks that a value only taken apart is never made, also across a call that was
inlined. An inlined call has one join for its ways out, and the identities (16 R6) see a value built
in view only along one path: with one way out the join is opened at its jump and the value goes, with
two or more the value was made in each way and taken apart after the join (FINDINGS E60).

- **The rule.** The code after such a join is written as its ways, each given the parts it reads.
  A jump that builds the value goes to its way with the atoms; a jump that gives another value goes
  to the join, which keeps the choice alone.
- **Why not copy the code after the join into each jump.** The code grows with the ways, and with
  each join nested in it by their product; the ways are the arms already written, each once.
- **Why not leave it to LLVM.** The value is a block of the runtime with a count: LLVM sees calls
  that act, and the encoder of x86_64-elf has no such pass, so the two would differ.
- **Why in the round of `open all` and not in `simplify`.** `simplify` ends because each round makes
  a function smaller (`m size`); this rule adds a join, and ends because a jump sent to a way no
  longer gives the value.
- **A slot only some constructors fill is a place of its own kind** (`SlotOf p k`). A join given its
  value taken apart takes the parts of every constructor, and a jump whose value has no such part
  gives none there. Only the number of the constructor says whether the slot holds a value, so a read
  of it stays under that test. Taken as any other parameter, it was taken apart in its turn: its parts
  were read at the start of the join or at a jump that only hands it on, where there may be none, and
  the program stopped. Why not a value made up for the absent part: it would be a value no program
  wrote, and each reader would have to know it (law 5).
- **A place of its own for what a way takes** (`WayPlace l q`: what way l takes for place q). The
  holders are counted by place (`own`), and the join reads the same parts from the value beside the
  way: under one place the parameter was taken for a part that lives in the value, and the verifiers
  refused the program. The way is named by its label, which no other way of the function has. Why not
  by its number in its join (as it was, FINDINGS E627): the code of a way is the code of the join, so
  a join inside it that reads the same part gets ways of its own with the same numbers, and one place
  was defined twice on one path. Why not number the inner ways on from the outer ones: a number that
  is right only when every stage before has counted is a fact kept in two places (law 3).
- **Measured** (2026-12-21, a million rounds): a `Maybe` 113.0 M instructions before and 44.0 M after,
  a record of two numbers 179.5 M and 65.5 M, a type of three constructors 137.5 M and 46.8 M.
- **A join whose code does something first** (FINDINGS E590). The ways need the choice at the start; one
  statement before it and the value was made again. Such a join is given the value taken apart: the
  number of its constructor, and a parameter for each part its code reads (`TaggedJoin`). The choice is
  then one on the number, wherever in the code it is, and however many there are. Parts of one number
  and type share a parameter; a jump gives 0 for one its constructor has not, which no arm reads.
- **Why both forms.** With the choice first a jump goes straight to its arm; through the number it
  would test again what it knows.
- **Why not move the choice up.** What comes before it may act, and it may be read by every arm.
- **A part read in the arm of every other constructor** is of a value of any but those tested
  (`CtorsHere`): a choice on all the constructors of a type has such an arm for the last of them. A jump
  gives the parts of every place its constructor reaches, whichever choice they are read under.
- **When the value stays whole.** It is read in another way than by its parts, or a part is read where
  any constructor may be while some are tested.
- **Measured** (2026-12-21, a million rounds with a call before the choice): 132.0 M instructions before
  and 64.5 M after.
- **What it leaves.** A list, whose first part and rest are no atoms of one build; a function that calls itself and gives the value (`key map find`), since
  M has one value for a result and the requirement asks for calls that are inlined.

| Function or type | Line | What it does |
|---|---|---|
| `Told` | 34 | What tells a value from the others of its type in a choice: its constructor, or the truth value it is. |
| type `BuiltValue` | 37 | A value built in view: what tells it (nothing for a tuple) and the atoms it was built with. |
| type `PartGiven` | 40 | A part a way is given: the place and the type it is read at, its shape and its number. |
| `PartsGiven` | 43 | The parts a way is given, by their numbers: a part is given once, and found by the number a read names. |
| type `WayTaken` | 48 | A way of a join: what its arm tests (none for the arm of every other value, and for the code of a join with no choice), the label its code is at, the atoms a jump there gives, over the parameters of the join and the parts, and those parts. |
| type `WayJoin` | 52 | A join made for a way: its label, its parameters, its code; and the place it takes apart with the parts it is given of it, which stand for the reads of them in that code. |
| type `PartedJoin` | 56 | A join written as its ways: the number of the parameter taken apart, the parameters, the ways by what their arms test (`told key`), and the way of every other value. |
| type `PartedView` | 62 | What is known in a function: the atoms each jump gives its label, the places a value is built at, the type of each place (one in the whole function, as the verifier of M holds), what the code of each join does with its parameters; and on the path: the values built, the joins written as their ways, the joins given a value taken apart, what stands for the reads of a place taken apart. |
| `StandsFor` | 66 | What the code reads in place of a value taken apart: the parts a way is given, or the number of the constructor and the slots of a join given the value taken apart. |
| `joins parted` | 68 | — |
| `function parted` | 72 | A function none of whose jumps gives a value built, or a truth value, has nothing to take apart. |
| `view of jumps` | 80 | — |
| `jump given` | 87 | — |
| `built value` | 91 | — |
| `ParamRead` | 102 | A read of parameter `rdp_number` of a join: where it is, the parameter, and what is done with it. |
| `CodeSpan` | 105 | The numbers of a code, from its first to before `spn_to`, and the reads between them, in order. |
| `CodeReads` | 110 | The next number; the reads of the parameters of each join, the last first; where each place is bound; where the code of each join begins and ends; and, by the number of each choice, where its arms begin, the last first. |
| `ParamHere` | 114 | A parameter in scope: the join it is of, its number there, how it is bound, and the constructors it may have here. |
| `reads walked` | 116 | — |
| `param scoped` | 130 | — |
| `arm walked` | 134 | An arm of the choice numbered `at`, with what is in scope there. |
| `arms scoped` | 139 | The arms of a choice, the one for every other value last: in each the value chosen on, when it is a parameter in scope, has the constructor of the arm, or none of those tested. |
| `ctors narrowed` | 144 | — |
| `site noted` | 151 | One statement, without the bodies inside it: its number, what it reads and what it binds. |
| `site reads` | 158 | — |
| `read here` | 166 | The read of an atom, when it is a parameter in scope, by what is done with it given the constructors it may have there. |
| `join span` | 171 | The code of the join at l, with the reads of its parameters. |
| `arms cut` | 178 | A code whose first statement is a choice, cut at its arms, whose first numbers are given: one pass over the reads, which are in order. |
| `reads parted at` | 188 | The reads before a number, and the others. |
| `body parted` | 196 | ── The walk that rewrites ── One walk from the start of each path. |
| `read given` | 215 | What a right side is with the places taken apart above it: a part of one is what stands for it. None for the read of a part a way is given at the very place: the parameter is that place. |
| `part given` | 225 | — |
| `parts listed` | 232 | The parts given, in the order of their numbers. |
| `slots given` | 235 | — |
| `value noted` | 241 | — |
| `way joined` | 246 | — |
| `JoinTaken` | 251 | A join whose parameter is taken apart: written as its ways, with the joins of the ways and the code it keeps for the values not built in view; or given the value taken apart. |
| `join taken` | 255 | The join at l by its first parameter that a jump gives built and that its code takes apart: as its ways when some parameter lets it, else given the value taken apart. |
| `first join taken` | 264 | — |
| `made ways` | 270 | — |
| `ways by test` | 276 | The ways of a join found by what they test; of two of one test the first is the one a value reaches. |
| `way noted` | 279 | A way of a join put under what it tests, once: the first given stands, as a case met twice takes the first. |
| `told key` | 285 | The number a value is told by among those of its type. |
| `given built` | 292 | Whether a jump to l gives, as its atom j, a place a value is built at, or a truth value. |
| `built at` | 295 | — |
| `may be absent` | 303 | Whether a place may hold no value: a slot only some constructors fill (`SlotOf`), and what is made of one. It is read only where the number of the constructor was tested, so no read of it is moved before that test: neither to the start of its join nor to a jump. |
| `given absent` | 310 | Whether an atom is read from such a place. |
| `ways of code` | 317 | The ways of a code that takes its parameter j, p, apart: the arms of its choice on p, or the whole code when it reads parts of p and p itself nowhere, and p always holds a value. None for any other code. The reads of p in it are given. |
| `told tested` | 330 | — |
| `ctor tested` | 335 | — |
| `ctor asked` | 340 | The test of a constructor, with that constructor; none for a test of anything else. |
| `ways built` | 345 | — |
| `way built` | 354 | Way i of the join at l: arm b with the parts of p, parameter j, it reads as parameters. An arm that only goes on to a join with them is that jump, and makes no join; any other becomes a join, given the parameters it reads and the parts. None when a part's place is bound to something else in the arm. |
| `bound besides` | 368 | Whether the place of a part is bound in the code by more than the reads of that part there, `places` those it is read into. |
| `way jump` | 375 | The jump an arm is when it only reads the parts given, each at its own place, before it. |
| `given into` | 382 | Whether part k is given at place q. |
| `params left` | 386 | The parameters of the join a code reads with the parts of parameter j given, in their order. |
| `way made` | 395 | The join of a way, at label l, whose code b takes p apart into the parts given: each parameter at a place of the way (`WayPlace`), given in its code to the place the code reads. The holders are counted by place, and the join reads the same places from the value: as one place, a parameter would be taken for a part that lives in the value. |
| `parts met` | 402 | The parts an arm reads of a value, each number once, at the first place it is read; none where the arm chooses on the value again, as each of its parts is then of the constructor that choice finds. |
| `chooses again` | 407 | — |
| `taken by jump` | 413 | The shapes a value built in view has: the parts of a constructor, of a tuple. |
| `choice left` | 421 | The choice a join keeps: each arm reads its parts of p and goes to its way. |
| `way for rest` | 427 | — |
| `way gone` | 431 | — |
| `jump sent` | 436 | A jump, sent to the way of the value it gives when that value is built in view; the way may be a join written as its ways too. |
| `joins at` | 445 | — |
| `way of value` | 451 | Where a jump with atoms xs goes, and with what: the way whose arm tests the constructor of the value built, else the way of every other value. None when the value is not built in view, or a part is held otherwise than it was built (`holds count`, as `atom placed`). |
| `built in jump` | 463 | The value built that a jump gives at a place, when it gives one built in view. |
| `atoms alike` | 469 | The atoms of the parts read of a value built with these, when it has every one, held as it is read. |
| `value built at` | 472 | — |
| `way tested` | 478 | — |
| `part alike` | 483 | — |
| `atom sent` | 490 | — |
| type `TaggedJoin` | 504 | ── A join given a value taken apart ── The parameter p of a join, taken apart anywhere in its code: its number and its place; the constructors its choices test, each with the test that tells it, in the order met, whose place in it is the number that stands for them (none for a tuple or a record, read with no test); whether a choice has an arm for every other one; the parts read, by the constructor whose values alone reach them (`ctor key`); and the parameters that carry them, each the number and the type of its parts. Two constructors are never there at once, so parts of one number and one type share a parameter, and a type of many constructors takes as many as its widest. |
| type `CtorsHere` | 509 | The constructors p may have at a place of the code: any; the one of the arm around it; in an arm for every other, any but those tested, by their numbers. A choice on all the constructors of a type has such an arm for the last of them, so the arm does not say which one it is. |
| type `PartTaken` | 512 | A part of p read, with the constructors that reach it. |
| type `Taking` | 517 | What a code does with a parameter: a choice on it, by the constructors its arms test with those tests (nothing when one tests something else), with an arm for every other one or not; a part read; any other read. |
| `join tagged` | 521 | The join at l given parameter j taken apart, when its code only takes it apart. A parameter that may hold no value is one only when each jump says whether it gives one: a jump that hands on a slot does not. |
| `hands slot` | 526 | Whether a jump to l hands on, as its atom j, a slot that may hold no value. |
| `tagged by` | 531 | None when p is read in any other way, or when a part is read where any constructor may be while some are tested: what is read there is not known to be of a value that has it. |
| `takes whole` | 539 | — |
| `reached by` | 546 | What reaches the arm of a constructor, and the arm of every constructor but those of a choice. |
| `reached besides` | 550 | What reaches the arm of every constructor but those of a choice. |
| `besides put` | 555 | — |
| `ctor key` | 559 | The number of the constructor whose values alone reach a place; one number for every other place. |
| `reaches` | 566 | Whether a value of the constructor given reaches a place; Nothing stands for one no choice tests. |
| `part taking` | 572 | A read of a part, as one. |
| `choice taking` | 577 | A choice on the parameter, as those of its cases. |
| `takes others` | 582 | Whether a choice has an arm for every other constructor. |
| `slot put` | 588 | The slot of a part: its number and its type. |
| `part slot` | 592 | The slot of part k of type t: the slots are counted from 1, for 0 is the number of the constructor. |
| `tagged params` | 599 | The parameters of the join: those it had but p; the number of the constructor, when one is tested; one for each slot. Each is a place of p's own (`TakenBy p 0`, `slot named`). |
| `slot named` | 603 | Slot k of the join: every value has it when no constructor is tested, else only some may. |
| `tag given` | 609 | What stands for the constructor, among the parameters or the atoms: nothing where none is tested. |
| `test tagged` | 615 | The test of an arm of a choice on p, on the number that stands for its constructor. |
| `ctor place` | 621 | The number that stands for a constructor; one past the last for every one no choice tests. |
| `other place` | 626 | The number of a constructor no choice tests: one past the last of those tested |
| `jump tagged` | 633 | A jump to it: of a value built in view, its constructor's number and its atoms; of no value (a slot the constructor of a value taken apart before has no part for, which no code reads there), none of its parts; of any other, the value taken apart there, by a choice on its constructor when one is tested. |
| `value sent` | 639 | The jump with x taken apart and the other atoms before it. |
| `built apart` | 649 | The constructor of a value built in view and the parts of it the code reads, each with its atom, when it has every one held as it is read. |
| `ctor of told` | 660 | The constructor that tells a value; none for a tuple, and for a truth value, which is a word already and in no join given a value taken apart (`tagged by` reads constructors and parts). |
| `when others` | 665 | The arm for the constructors no choice tests, where a choice of the join has one. |
| `taken at jump` | 672 | The value x, of the constructor given (Nothing: of one no choice tests), taken apart: each part read into a place of its slot's own. |
| `read before` | 679 | The read of a part of a value taken apart, before the jump that gives it |
| `read at jump` | 684 | The reads have places of their own (`TakenAt`): a parameter taken apart in its turn has a number at its `TakenBy p 0`, and a place has one type. |
| `parts under` | 689 | The parts the code reads of a value of the constructor given, one for each slot: those its values alone reach, then those of the places more than one constructor reaches. |
| `atoms tagged` | 697 | The atoms that stand for the value: the number of its constructor, and for each slot the part of it given, or no value where its constructor has none: no arm reads that slot there. |
| `slot atom` | 703 | The atom of one slot. |

## `lib/middle/opt/opening.ridgun` (181 lines)

| Function or type | Line | What it does |
|---|---|---|
| `open bound` | 27 | The forms a body may have and still be opened at its calls (16 OPT-001: a leaf, a tuple given back, the step of a list): the one number this pass reads. |
| type `Copy` | 32 | What a copy reads: the number of its site, the join its result goes to (none at a call in the last place), and the type of that result. |
| type `OpenEnv` | 39 | What the walk of one function reads: the program with the callees opened so far, the functions that are in a cycle, those gone through whose calls may be opened (`open noted`: worked out once for each function, when its body is what a call would copy), and the set of features the function is written for when it is a version of a round (16 R18: `run chooses`). |
| `calls opened` | 41 | The program with each call of a small function in no cycle replaced by a copy of its body, callees first; the entry of a bounded round is not opened (`calls known`, 16 R19). |
| `cyclic parts` | 47 | A function is in a cycle when its component has more than one function or it calls itself. |
| `cyclic mark` | 52 | — |
| `opened in` | 57 | The walk of one function: each call that may be opened is replaced by a copy of its callee, and the program takes the new body. |
| `open noted` | 66 | The functions whose calls may be opened, with function k when it may: it is in no cycle, its body is small, and it is not the entry of a round that knows what was asked (16 R19). |
| `copies made` | 72 | One walk of a body: each call that may be opened becomes its copy; `n` numbers the sites. |
| `copies of cases` | 100 | The cases of a choice with the calls opened in each, with the numbering of sites carried through. |
| `copies of other` | 107 | The default of a choice with the calls opened in it, when there is one, with the numbering of sites carried through. |
| `may open` | 114 | The function of a name, when a call of it may be opened: it was gone through and may be (`open noted`), and the run does not choose its code. |
| `run chooses` | 121 | Whether the run chooses the code of a call: the callee has variants and, in a version of a round, its set holds one of them (the call then goes to it). In a version whose set holds none, the portable definition is the code, and it is opened as any function (16 R18). |
| `site copied` | 128 | The body of a function as a copy at a site, each parameter bound to the atom of the call as the function holds it (the identities read the atom in its place when the two are held alike). |
| `copy bound` | 133 | — |
| `copied` | 137 | The body of a function as a copy at a site. |
| `copy place` | 152 | A place of the copy is under its site; a value nobody reads stays so. |
| `copy param` | 186 | A parameter of a function copied at a site: its place in the copy, with the same type. |
| `copy atom` | 190 | A variable reads its place in the copy. |

**Why a function for every element type gets a copy for each kind, and why so (16 R17; 03 §7; 06).** The kind of the elements of a tensor decides the code of every read and write, and 06 says no kind is tested at run time; but in a function written for every element type (`Tensor[V * n]`) the lowering knew no kind, and each read, write and tensor made took the entry of the runtime that reads the element by what the tensor is (`ElemCounted`, a tensor of such a function made as a list of lists). R17 keeps the one fact of a type M needs for this: the type of a tensor in M holds its kind (`TensorOf`), and a kind not known keeps the variable of the signature that stands for it (`ElemCounted (Some k)`). What a variable stands for is said by the call: stage 5 gave each call the types it puts for the variables of its function (05, `Inst`), so stage 7 writes the kinds of those types in the name the call or the function value holds (`ForKinds m ks`; a variable of the caller stays that variable), and the first pass of stage 8 (`kinds written`, instancing) goes from the roots over the names, makes the copy of each function for each set of kinds it is named with, and names in it what it calls for the kinds the copy fixes. A lambda, a packed message and the code of an `idem` function have the variables of the function they are written in, so they take its kinds. A variable no type, element or call of the function reads makes no copy (`kind reads`). The kinds are a table of fixed rows, so the copies are finite. A function that still holds a variable is not opened (`kinds left`): the function it would be opened into may number its own variables alike, and a copy of that function for its kinds would then put a kind on a tensor that is not its own; its copies, which hold none, are opened. A variable whose type is held as a counted value has no kind to put: the function for every type is the code for it, and a tensor of such values is its rows. The walks of a tensor in the runtime library are called with regions and drivers, which carry no type of the program: their kinds are fixed in the rounds of `open calls` from the types of M (`known kinds`). Until 1.1.68.159 that was the rule for every call, and a kind was fixed only by a tensor given or taken back bare: a tensor made for any type inside a list or a record was made as rows of values and read as numbers (FINDINGS E625). Not chosen: reading the type inside the list or the record at the call in M (a field of a record, a parameter of a function value, a message of an agent would each want its clause, and the type of M says none of them); a reader that asks the tensor what it is (06: no kind is tested at run). Not chosen: the kind as a number given beside the type (one fact in two homes, law 3; a copy for each constant has no bound of its own); a field of a function with the kind it gives (an element reads as an `Int`, so the function given to a map says nothing of the kind); the kind read from the tensor at run time in a loop (against 06 and FR-COMP-047 point 14). A value of type `V` alone stays a counted value in the copy, as 03 says nothing else of a type variable is kept: the runtime leaves a word that is no block alone when it counts holders.

## `lib/middle/opt/chosen.ridgun` (187 lines)

`versions` (16 R18; FR-COMP-034 point 4, FR-COMP-031 point 8): the variants a target runs, and the copies of a round that calls an operation, one for each set of features the target chooses among.

| Function or type | Line | What it does |
|---|---|---|
| `variants run` | 30 | The program with only the variants its target may run: those of its processor (FR-COMP-034 points 4, 6 and 8). A variant of several groups is called by no function: a turn of that many rows opens it (`wide turns`, 16 R18). A target with no processor keeps none, so each operation is its portable definition, opened as any function. |
| `known answers` | 36 | The program with each question the known answers for every run answered: on a target of one thread nothing takes work on offer, so whether to offer some (a row read from the record of the thread, 16 R15) is false, and what is done only then is no code of the program. |
| `offers answered` | 41 | — |
| `run here` | 46 | Whether the run of the target may take a function: a variant only on its processor, of any width; any other function, yes. |
| `versions given` | 54 | Each function of the program as `versions at` gives it, then each copy of an operation for a set that a version calls and the program has not (`copies wanted`); the copies are added after the rest. `turns`, given by the composition (`turn possible`), says whether a round takes a turn with a set. |
| `versions at` | 64 | A round that calls an operation gets its copies, its sets read from the program before the pass, so no order of the functions decides what a round gets (law 4; FINDINGS E523). The pass runs once (16 §2), on a program with no copy for a set, so no copy is visited to send its calls again: each sends them when it is made. |
| `sets reached` | 76 | The sets a round chooses among, in the order its choice tries them: the needs of each variant of each operation it reaches (`operations reached`, in the order reached and of the variants, FR-COMP-034 point 4), each after the sets of its wider forms a turn of the round takes (`variant sets`, `turns`), then those of each level of the target, widest first, then none; a set kept only when none before it is within it (`sets chosen`). A function that is no round, or reaches no operation with variants, has none. |
| `operations reached` | 85 | The operations a loop reaches (16 R18): each operation it calls, and each operation called in an operation so reached, in its portable definition or in any variant; each once, in the order reached. Through operations only: a function that is no operation is not looked into, as R18 says. |
| `is operation` | 92 | Whether a name is the portable definition or a variant of an `arch` function (`mfn_operation`). |
| `named fn` | 96 | The function of a name, when the program has it. |
| `reaches choice` | 102 | Whether an operation reaches one the run chooses among variants. |
| `variant sets` | 107 | The sets of the variants of an operation, in their order: of each, the sets of its wider forms a turn of the round takes (`forms widened`, `turns`), widest first, then its own needs (16 R18, the sets; FINDINGS E500). |
| `sets chosen` | 110 | Each set kept once, and only when no set kept before it is within it: the choice takes the first set held, so a set that holds an earlier one is never taken and no copy is made for it (law 7). |
| `round versions` | 118 | A round with its sets: as it is with one set or none; else a copy for each set added to the program, and the round the choice of them. |
| `version copy` | 125 | The copy of a round for set fs: named `VersionOf` the round and the set; its calls of itself calls of the copy; each call of an operation sent by the set (`operation for`). |
| `operations sent` | 131 | Each call of an operation a call of what the set runs for it (`operation for`). |
| `operation for` | 145 | What a set runs for a call of an operation: a call of a copy for a set, that copy (one copy for each pair of operation and set: a copy whose set holds no variant of an operation it calls still reaches that operation's choice, and was copied again each round of `open calls`, FINDINGS E516); else its first variant the set holds; and when that operation reaches one the run chooses among, the copy of it for the set, in which those are known in turn (16 R18). |
| `run may choose` | 154 | Whether the start chooses for operation m reached from p: a variant of it is called there, or a choice of the start reaches it (a portable definition in a version is the copy for the set of that version, `VersionOf`). |
| `copy for set` | 157 | Whether a name is that of a copy for a set (`VersionOf`). |
| `copies wanted` | 164 | The copies of operations for a set the program calls and does not have, each made with its calls sent by its set; a copy may call others, made in turn. One copy for each pair (operation, set), so a copy is named by its set, never by its place in one round's choice. |
| `wanted in` | 175 | The copies a body calls that the program does not have. |
| `version missing` | 178 | — |
| `sets tried` | 187 | The choice of the copies: set j and those after it, each but the last tried on the words of features, the copy of the first held called with the round's parameters; the last set, of none, taken with no test. A set not held goes on at the label of the next (`ArmOf 0 (j + 1)`: the arms of this choice). |
| `masks tried` | 193 | Each mask of set j tried in turn by `FeaturesHeld` (whether the word of the mask the start found has all its bits, read in the record of the thread: one load, a mask, a compare, no call; R9: a word that never changes), the copy called when all hold, the next set tried when one does not. |
| `version called` | 200 | The tail call of the copy of a set with the parameters of the round. |

**Why `open calls` opens all, then makes versions, bounded rounds and turns once, then opens all again (16 §2).** Run inside one loop until nothing changed, `bounded rounds` could bound a copy for the forms of a region in the pass where its callee was not yet opened, so `round as loop` could not yet make it a `Loop`; in the next pass the callee was opened, but the function was then an entry that calls itself no more and its bounded copy no copy for forms, so the round stayed two rounds where it could be one loop. With every call opened first, a round that can be a `Loop` is one before anything is bounded. `wide turns` stays right after `bounded rounds` (the turn of a bounded copy asks the count alone) and before the calls are opened again, as a turn reads the calls of the operations it opens; `versions` before both. The second `open all` opens what the versions and turns left as calls. Why not `rounds as loops` before `bounded rounds` alone: they were already in that order inside one pass; the loss came from the pass after. Two limits, declared: a round the second `open all` makes is not bounded and takes no turn; a round that could be a `Loop` only once its operations are opened is never one, its versions stay rounds. Why `versions at` no longer sends the calls of a copy: the pass runs once, on a program with no copy for a set, and each copy sends its calls when it is made (FINDINGS E516's repetition has no pass to repeat in; law 7).

**Why a round that calls an operation is copied for each set of features, and why so (16 R18; FR-COMP-034 point 4, FR-COMP-031 point 8, FR-COMP-047 point 6).** A call of an operation through the choice the start made is one load and a jump the processor cannot see through: in a round it stays a call each turn, its group goes through memory, and nothing of the variant joins the code around it. The design puts the choice before the round instead, once for each run of it: the round is copied for each set of features its target can run it with, and in each copy every operation is its variant for that set, a direct call that `inline` opens. The sets are those of the variants the round reaches and of the levels, never their product, so the copies grow with the variants, not with their combinations; two operations whose sets do not hold one another are not given (16 R18 says so): the copy for the set of a variant of one runs the other by the first of its variants that set holds, else by its definition. A copy keeps its set in its name (`VersionOf m j fs`), so a call of an operation that an opening brings into it later is sent by the same set (`versions at`), and the back end writes the copy for the widest level the set holds, with the features of the instructions opened in it (llvm `version features`), and no versions of its own. The variants a target never runs are left out at the start of stage 8 (`variants run`): no rewrite reads them, a target with no processor has only portable definitions, and the writer of LLVM no longer chooses them out (law 3: one home for which variants run). The choice reads the words of features the start found through the entry `cpu_holds`, one test for each word of a set; M has no atom for those words, and a call of an entry is the form M has for asking the runtime. The tests of one set go on to the next at a label, so the choice is as long as the sets and their words, never their product. Not chosen: a choice in each turn (the call through the start's choice, which this replaces); one copy for each level times each variant (a product, which 16 R18 refuses); the levels left to the writer of LLVM for these rounds (a version written for a set needs the level its variant needs, which only the set says). A call of an operation whose set holds none of its variants is the portable definition: `run chooses` lets `inline` open it in the copy; when it is larger than the bound of opening it stays a call through the start's choice, which then takes the portable definition, since every set of a variant is tried before (with one operation in the round; with two, see above).

**Why the sets of a round are read from the program before `versions given` (law 4; FINDINGS E523).** The pass walks the functions in their order and replaces each round by its choice of versions. Read from the program it is building, a round that reaches an operation only through another round reached that operation through a choice already written, and got no versions; which rounds got them hung on the order of the functions. Read from the program before the pass, every round sees what it reaches.

**Why reaching goes through operations, and a copy is named by its set (16 R18; FINDINGS E516).** R18 says a loop reaches an operation when its call stands in what the loop repeats, "or in an operation so reached", and that an operation called inside one is the variant "from the F of the version it stands in". So the sets of a round are found through every operation it reaches, in its portable definition and in each variant (`operations reached`), and in the version for F a call of an operation that reaches a choice is the copy of its variant for F (`operation for`, `copies wanted`), in which the operations it calls are known in turn. The copy is that of R7 and R17, one for each pair (function, F): two rounds that reach one operation under one set share its copy, so the key of a copy is its set (`VersionOf m fs`), not its place in the choice of one round, which would make two copies for one pair (the never of `versions`). Not chosen: a copy only of the operations `inline` may open (the page of AES reaches `aes round` through two operations too large to open, so its versions chose at each block, measured: 5 044 ns a page); following ordinary functions too (R18 names operations only, and a function that is no operation is the `Call` of 06 through the choice). A set that holds a set before it is never taken, since the choice takes the first set held, so no copy is made for it (law 7, `sets chosen`); where the sets as data do not show it, the copy stays. The choice reads each word in the record of the thread, where the start keeps the three words of features (common/repr `record features offset`): a word that never changes (R9), so the layout writes a `Fixed` load, a mask and a compare that `read once` (R14) may move, and no entry is called (the entry `cpu_holds` is gone).

## `lib/middle/opt/turns.ridgun` (1238 lines)

`wide turns` (16 R18; FR-COMP-034 point 6, AC-12): a round of a version over rows takes g rows a turn while g or more are left, then one row a turn.

| Function or type | Line | What it does |
|---|---|---|
| `RowValue` | 42 | A value of a turn for its rows: one atom, the same in every row (with the lanes it holds, if any); one word for each row; or one value of lanes holding the lanes of every row side by side, n lanes of the element each (the vector values of M, 06). |
| `RowStep` | 46 | What a parameter of a round is from one row to the next: the same, or a number that row k (an add or a take away) moves by a number written, above 0, k taking its operands as the list says. |
| `LineKind` | 51 | How a statement is written in a turn: for each row, or once when its operands are the same in every row; as the call of an operation; or not at all, so the round keeps one row a turn. |
| `TurnLine` | 54 | A statement: its place, type and right side. |
| `RoundParts` | 58 | A round as a turn reads it: the statements before its test, the test and its cases, the statements of the arm that goes on before its call of the round. |
| `Widening` | 63 | What a turn is written from (the program, the target, the set of the version, the rows of a turn: before the width is worked out, the largest `by`) and what it has written (the next free site, the value of each place for the rows, the parts of lanes cut out for one row, the statements). |
| `TurnMade` | 69 | A round written as turns, and the numbers that move, each of which its entry must have asked a word (16 R19). The turn is written with sums of 64 bits, the way left and the places of its last row, and only of words are they what they stand for: of a number near the end of 64 bits the place of the last row comes out below 0, and below every size. | 1.1.68.173 |
| `wide turns` | 74 | Each round of a version written as a turn of several rows when it is one (`turn of`), then the copies for g rows its turns call (`rows copies wanted`). |
| `turn of` | 81 | A function whose name holds a set, that is no round of one row and has none yet, as a turn of g rows (`rows of turn`) when it is one; any other function as it is. |
| `row round name` | 86 | Whether a name is that of a round of one row (`RowOf`). |
| `turn kept` | 95 | The round written as a turn in place of the version, and its round of one row added, when the entry of the round asked what the turn needs (`TurnMade`). Each round a turn can be made of has a bounded copy, whose entry did, and which takes the turns; the round as it is, run when the entry refuses, goes one row a turn. |
| `one row round` | 108 | The round of one row a turn: the body of the version as it was, its calls of itself calls of it (`calls sent`). |
| `widest within` | 236 | The largest `by` of the variants of one operation within a set. |
| `widest by` | 113 | The largest `by` among the variants within a set of the operations a body reaches (`operations reached`); one where none says `by`. |
| `turn width` | 119 | The rows of a turn (16 R18): the largest `by`; where none says `by`, `width fitted` for the rows the target keeps in flight (`tg_turn_rows`) and the widest level of the set; one with no such level. |
| `width fitted` | 127 | The widest form for several groups (8, 4, 2) not above n rows in flight whose rows keep no more vector registers of a level than it has (`registers asked`); one row at least. |
| `group forms` | 133 | The forms the processors have for several groups, widest first: 8, 4, 2, 1 (16 R18). |
| `registers asked` | 138 | The registers h rows keep: the groups the same in every row once, those of a row h times, side by side in registers of the level's width. |
| `groups alive` | 153 | The bytes of groups alive at once in a row of the code the turn runs: of those the same in every row (with the most of those of an operation called), and the most of those of a row alive at once along the statements. A call of an operation counts with the operation's own most added to what is alive across it (`called alive`), the same whether the code stands in the round or behind a call; a row of a tensor that stays is in memory, no register (`row in memory`) (16 R18; FINDINGS E542). |
| `places moving` | 165 | The parameters of a round that change from row to row. |
| `row in memory` | 170 | With the statements that are a row of a tensor the same in every row, a statement that reads one at a place the same in every row, or reads such a row as other lanes. |
| `called alive` | 179 | The two counts of the operation a statement calls, as its copy for g rows runs its body; none for another statement or an operation being counted. |
| `operation alive` | 186 | The two counts of an operation's body: its lanes and words one for each row, its tensors the same in every row. |
| `tensor typed` | 189 | Whether a type is a tensor. |
| `line varies` | 195 | The places that change from row to row, with the place of a statement that reads one. |
| `atom varies` | 200 | Whether an atom is a place that changes from row to row. |
| `RowAlive` | 207 | The groups of a row alive at a point, each with its bytes, and their sum, kept as they come and go: a statement costs the values it reads, however many are alive. | 1.1.68.175 |
| `group alive` | 209 | A group of a row alive from here, its bytes added; one alive already stays as it is | 1.1.68.175 |
| `group gone` | 214 | A group no longer alive, its bytes taken away | 1.1.68.175 |
| `alive before` | 223 | Walking back over a statement: the groups of a row alive before it (`RowAlive`), and the most bytes alive at once so far, a call counting those alive across it with the most of a row of the operation it calls. Only what the statement makes and reads changes. |
| `group asked` | 229 | A place read as a group of a row, alive before the statement; any other atom changes nothing | 1.1.68.175 |
| `wide variant` | 240 | The variant `by g` of the operation a call runs, within the set, when it has one. |
| `operation named` | 246 | The operation a call runs one of: the portable definition a variant, or a copy for a set, is of. |
| `round widened` | 256 | The turn, when the body is statements, then a switch of which one arm is statements ending in the call of the round and no other arm calls it. |
| `lines before` | 266 | The statements a body starts with, in order, and the rest. |
| `arm going` | 272 | The one arm that calls the round; none when no arm, or more than one, does. |
| `calls round` | 277 | Whether a body calls the round. |
| `turn tried` | 283 | The turn, when each parameter is the same or a number moved by a number written in the call of the round (FR-COMP-034 point 6: no group goes round), the rows left are a count (`count left`), the tensors written are written apart, and `turn width` gives more than one row; with the numbers that move. |
| `numbers known words` | 101 | Whether the entry of the round asked each number that moves a word. | 1.1.68.173 |
| `RowsLeft` | 354 | What the rows left are (16 R18, "while g or more are left"): the test of the round compares a number that moves with a value that stays, and the arm that calls round is taken while the comparison holds. The way left is then `left_from` take away `left_less`, and one more (`left_slack`) for a comparison that holds at the value itself; the number goes it by `left_step` a row, so g or more rows are left when the way is above g - 1 steps. The place of the test names the statements the turn asks with; `left_takes` is how the number's own row takes its operands, `left_order` how the comparison takes them. |
| `count left` | 356 | The rows left, when the test of the round compares a number that moves by one with a value that stays and the arm that calls round is taken while it holds. |
| `arm taken when` | 369 | The truth the arm that calls round is taken on: the test of its case, or the other truth when it is the arm no case names. |
| `case truth` | 375 | — |
| `truth turned` | 380 | — |
| `order held` | 386 | The comparison that holds while the arm that calls round is taken: the one tested, or its denial. |
| `order denied` | 391 | — |
| `order swapped` | 401 | The comparison with its operands the other way round. |
| `left of order` | 410 | The rows left of a comparison of a number that moves and a value that stays, on either side. |
| `number moved` | 418 | Whether an atom is a parameter that moves: up when its row adds; how that row takes its operands; and by how much. |
| `step of param` | 423 | — |
| `stays at entry` | 429 | A value the round has when it starts and never changes: a constant, or a parameter that stays. |
| `left by order` | 437 | The rows left for a number q going by s up while below n (n − q), or down while above it (q − n); one more when the comparison holds at n itself, and as many when it holds until q is n: a number that goes by more than one may pass n and go on, so of that one the rows are not known. |
| `RowKnown` | 451 | What the build knows of a value in a turn, as a value the round has when it starts: an atom (a constant, a parameter that stays); an ask of the shape of such a tensor (R6, R14); or a number q that moves by d a row, up or down, plus a constant, so that row j has q + o + d * j. |
| `Guard` | 455 | A condition the test of a turn asks: the places of its rows inside a size, a count at or above a number. |
| `TurnKnown` | 460 | What is known along the statements of a turn: the value and type of each place, the conditions asked, the operations walked through. |
| `known started` | 462 | What is known when the round starts: each parameter that stays an atom, each number its own count. |
| `param known` | 465 | — |
| `step sign` | 473 | — |
| `fact of` | 478 | What is known of an atom: its place's, or a constant. |
| `constant known` | 485 | — |
| `known at start` | 491 | Whether a known value can be had when the round starts: an atom or an ask of a shape. |
| `index known` | 498 | — |
| `lines known` | 505 | The statements of a turn in order, each with whether it can stop given what is known; the conditions of the test of the turn gathered. |
| `line known` | 509 | — |
| `place learned` | 513 | — |
| `value learned` | 516 | What a statement gives that is known: an atom used, an ask of a shape, a number moved by a constant. |
| `shape known` | 523 | — |
| `moved known` | 529 | — |
| `stop known` | 538 | Whether a step can stop given what is known: a row that stops, a read or write at places not known, a look up in a table of no known count, a check of sizes, an operation whose body has such a step. A step whose places are known adds its conditions to the test of the turn instead. |
| `row stops` | 555 | A row stops when the registry says it may, but for an operation of the table of scalars giving a word, which never stops. |
| `word given` | 561 | — |
| `axes known` | 568 | A read or write at places: each place at an axis known, asked inside the size of that axis. |
| `axis known` | 573 | — |
| `axis size known` | 582 | The size of axis j of tensor a: the one its type writes, else asked of the tensor. | 1.1.68.172 |
| `place asked` | 588 | Whether the entry of a bounded round asked place x on axis j of tensor t inside it (16 R19): the turn then asks nothing of it. The place is a number that moves, or one beside it. The place is a number that moves, or one beside it. |  |
| `size known` | 594 | — |
| `table known` | 599 | A look up of a group of whole numbers with no sign: the count of the table asked to hold every value of a lane. |
| `values held` | 606 | How many values a lane of such a group holds (256 for a byte). |
| `byte values` | 613 | — |
| `call known` | 621 | An operation: the body the turn runs for it (its variant `by g`, else its first definition), walked with each parameter known as its argument. |
| `body known` | 627 | — The body is read after the identities (`simplify function`) and with a call in the last place given back (`lines given back`), the code its copy for g rows is written from: a step that can stop is judged on the code that runs, not on what the identities take away (FINDINGS E531). |
| `argument known` | 636 | — |
| `turn written` | 648 | The round of turns: a turn of g rows while g are left, then of half that, down to two; else the round of one row; each written by `turn of rows` from the site the wider left. In a round that knows what its entry asked, the round of turns knows it too of the number of each row (`rows known`). |
| `rows known` | 659 | What the entry of a bounded round asked of a number that moves, said of the number of each row of a turn after the first (16 R19 with R18): the number of row j is the number moved j times, and the turn runs only when its rows are left, so it is a value the number takes in a round. The places of the rows are made in the turn alone, so the facts hold wherever they are read. |
| `row facts` | 662 | The facts of one parameter that moves by one, said of the numbers of the rows of a turn. |
| `fact at row` | 671 | The fact k of parameter q said of the number y of a row, a place; nothing when k is of another parameter. |
| `widths halved` | 679 | The widths of the turns of a round of turns of g rows: g, then each half down to two. |
| `turn of rows` | 690 | A turn of h rows before the narrower turns: the statements of the rows, each number moved by h, the round called again, the test before it leading to the narrower turns, which are the code of a join of their own so each test jumps to one copy. |
| `turn rows` | 706 | The statements up to the last that can stop row after row, the rest for the g rows at once; none when a statement acts. |
| `lines to last stop` | 713 | The number of statements up to the last that can stop, that one with them; none when none can. |
| `stop index` | 716 | — |
| `rows kept` | 723 | Statements row after row: row j's in their order, then row j + 1's; then the value of each for the rows. |
| `row kept` | 728 | — |
| `rows so far` | 733 | — |
| `rows valued` | 740 | — |
| `TurnAsk` | 748 | A test of the turn: the statements it needs and the truth it asks. |
| `TurnRows` | 752 | The rows of the registry the test is written with (`row carrying`), and how they take their operands. |
| `turn asked` | 759 | The turn: g or more left, then each condition in the order the statements asked them, each leading on when it holds and to the narrower turns (at last the round of one row) when it does not. |
| `count ask` | 767 | — |
| `guard asks` | 773 | — |
| `index lines` | 784 | The lowest and the highest place of the rows of the turn: a number's first row and its row g − 1, the lower first. |
| `least end` | 793 | — |
| `most end` | 798 | — |
| `index low` | 803 | — |
| `index high` | 808 | — |
| `count lines` | 814 | — |
| `count atom` | 819 | — |
| `param by row` | 295 | What a parameter is from one row to the next, by what the call of the round gives it: itself, or an add or a take away of it and a number written, above 0 and at most `word margin`. |
| `lines by place` | 306 | The right side that makes each place. | 1.1.68.175 |
| `word number` | 309 | Whether a type is a word of an `Int`. |
| `counter moves` | 314 | A number moved by one: an add or a take away (`row moves`) of the parameter and one. |
| `row moves` | 320 | Whether row k adds or takes away (`row scalar`), so that it moves a number by any other as it moves it by one. |
| `writes apart` | 328 | Whether each tensor written in the turn is written by one statement and read by no other but for its shape, so the statements may run row after row each, one after the other. |
| `line reads` | 334 | The atoms statement l names other than for a shape, each once more in its row of the table. | 1.1.68.175 |
| `tensor of write` | 339 | The tensor a write of an element or of lanes writes. |
| `lines body` | 825 | Statements in order before a body. |
| `rows started` | 830 | The value of each parameter for the rows: itself when it stays; the number of row j, the parameter moved j times, when it moves. Parameter i takes the sites from s + i * g. |
| `counter rows` | 836 | The numbers of one parameter for the rows. |
| `counters advanced` | 846 | Each number moved by the g rows of the turn, parameter i at site s + i. |
| `counter advanced` | 851 | One number moved by g. |
| `turn arguments` | 858 | The arguments of the call of the round after a turn: a parameter that stays, itself; a number, itself moved by g. |
| `argument moved` | 861 | One argument of that call. |
| `line widened` | 868 | A statement written for the rows, while the turn holds. |
| `line in turn` | 876 | A statement whose operands are the same in every row written once; the call of an operation opened (`call in turn`); any other one statement on the lanes of the rows side by side when it has a form for them (`many rows`), else one for each row. |
| `line kind` | 885 | How a statement is written in a turn: one that changes nothing, for each row (or once). |
| `acting kind` | 892 | A statement that may act: the call of an operation; one that may only stop the run (a row that does not act, a read, a check of sizes) or writes a tensor, for each row; any other keeps one row a turn. |
| `row acts` | 906 | Whether a row of the registry acts. A row the registry lacks is refused by the verifier of M after this stage (`row unknown`); until then it is taken as acting, which makes no turn. |
| `in every row` | 911 | Whether a value is one atom for every row. |
| `value of` | 917 | The value of an atom for the rows: of its place, as the turn wrote it; a constant, the same in every row. |
| `lanes shape` | 924 | The element and the lanes of a type of lanes. |
| `line put` | 930 | The turn with a statement written last at a new place, under the next site. |
| `line at` | 933 | The turn with a statement written last at the place given. |
| `newest place` | 937 | The place of the statement `line put` wrote last. |
| `once written` | 941 | A statement once, its operands the same in every row. |
| `atom at row` | 948 | The atom of a value at row j: the atom of every row, the word of the row, or the lanes of the row cut out (`slice cut`). |
| `rhs at row` | 956 | A right side with its operands at row j; one that reads a value of fewer rows is a fault of this stage, said where the statement stands. | 1.1.68.176 |
| `slice cut` | 962 | The lanes of row j of a value of the rows side by side, picked out once (`LanesOf` the value and j). |
| `each row written` | 969 | A statement for each row, its operands at that row; then the value of the rows (`row value`). |
| `one row written` | 975 | The statement for row j. |
| `row value` | 982 | The value of the rows a statement wrote one each: their lanes joined side by side (`rows joined`); for a statement that gives nothing, the first; else their words. |
| `rows joined` | 991 | Values of lanes joined two by two, each pair one pick of two groups, until one value holds them all; one left over goes on to the next pairs. |
| `two by two` | 1001 | The items of a list two by two, and the one left over. | 1.1.68.176 |
| `pair joined` | 1005 | One pick of two groups. |
| `pair lanes` | 1008 | The lanes of a pair. |
| `many rows` | 1020 | A lane operation with a form for the rows side by side as one operation (`wide written`); a tensor, a counted value or a block for each row: none; anything else for each row. |
| `wide form` | 1028 | Whether a lane operation on the rows side by side is one operation on all their lanes: done at each lane alone (the table of scalars, a cut, a look up in a tensor the same in every row), the bytes of a group read as other lanes, or an instruction with a form for g groups at once (`cpu form`) whose words are the same in every row; or a pick whose operands are lanes of each row and whose positions lie within them (one pick on all the rows, `rows picked`). A read, a write and lanes given are done for each row. |
| `words alike` | 1040 | Whether a value is no word of each row. |
| `cpu form` | 1051 | Whether an instruction is one on the lanes of the g rows: the processor has its form for the groups one register of the version's level holds of them (`bytes held`) and the set of the version holds every need of that form; the writer holds the lanes as those registers and writes the form once for each (16 R18; ASSUMPTIONS A193). |
| `bytes held` | 1059 | Of n bytes of lanes, those one register of the level of the version holds; all of them in a version with no level. |
| `turn possible` | 1068 | Whether a round takes a turn of several rows with a set, as `turn of` writes it for a version of that set (16 R18, the sets of the wider forms). Asked before the rounds have their bounded copies, of the shape alone: what a turn needs of its entry is asked where one is kept (`turn kept`). |
| `wide written` | 1075 | A lane operation once on the lanes of every row (a pick with its positions moved to their rows, `op widened`): lanes the same in every row repeated, a word of each row spread over the lanes of its row (`operand widened`). |
| `op widened` | 1088 | The operation on the lanes of every row: a pick with its positions moved to their rows; any other wide operation as it is. |
| `lanes a row` | 1097 | The lanes a row has of an operand of a lane operation: those of its rows side by side, or those of the group the same in every row; a word has none. |
| `lanes of rows` | 1104 | The lanes a row has of each operand; none when one of them has no lanes. |  |
| `picks inside` | 1108 | Whether every position of a pick is a lane of its operands, which have ns lanes a row. |  |
| `rows picked` | 1115 | The positions of a pick on g rows side by side: for row j, position q of the row's operands is q's place in its operand, in row j of that operand's rows, which stand after the rows of the operands before it. |
| `row place` | 1120 | Position q of row j; past the operands no lane, which the verifier of M refuses (`wide form` asks first). |
| `operand widened` | 1126 | An operand made lanes of the rows: lanes repeated, or words spread. |
| `operand atom` | 1132 | The atom of an operand of the wide operation. |
| `lanes repeated` | 1139 | The lanes of a group, g times. |
| `atom copies` | 1144 | An atom n times. |
| `call in turn` | 1154 | The call of an operation: its variant `by g` opened for the rows (`body opened`) when the set holds one; else one call of the copy for g rows of the code the call runs (`rows copy called`); none when that code has no copy, so the turn is not made at g (16 R18). |
| `rows copy` | 1170 | The copy for g rows of the code a version for set fs runs for a call of m: m's body after the identities, written for the g rows by the four lines from parameters that hold the rows side by side, its value the lanes of the rows; one for each (operation, set, g), named `RowsOf m fs g`. None when m is no operation, or a parameter, its value or a statement has no form for the rows. |
| `lines given back` | 1177 | The statements of an operation's body and what it ends with: a call in the last place is a statement whose value is given back (the same code), at a place above the sites of the operation; so the judgement of a call and its copy for g rows read a body that ends in a value. |
| type `RowsParam` | 1185 | A parameter of a copy for g rows: its parameters, the place the body reads, and its value there. |
| `rows copy of` | 1187 | The copy, when every parameter has a form for the rows, its value is lanes, and its body is statements that give a value and write no tensor. |
| `rows param` | 1196 | Parameter i held for g rows: lanes as the lanes of the rows side by side, a word as g words (at the sites below the first site of the body), a tensor as itself, the same in every row. |
| `rows body` | 1207 | The statements of the operation written for the rows, and its value. |
| `rows value` | 1218 | The value of the copy: the lanes of its rows side by side; lanes the same in every row, repeated for each row. |
| `rows copy called` | 1229 | The one call of the copy in a turn, the place of the call the lanes of the rows side by side; none when an argument has no form for it (a tensor not the same in every row). |
| `argument rows` | 1246 | An argument of the copy: lanes of the rows side by side; lanes the same in every row, repeated; a tensor the same in every row; a word of each row, or the same word g times. |
| `rows wanted in` | 1260 | The copies for g rows a body calls that the program does not have. |
| `rows missing` | 1263 | Whether a name is a copy for g rows the program does not have. |
| `rows copies wanted` | 1269 | The program with each copy for g rows that is called and missing, and those its copies call. |
| `body opened` | 1282 | An operation opened for the rows: its body, its calls sent by the set (`operations sent`), written with each parameter the value of its argument; the place of the call the value it gives. None when the body is not statements that give a value, writes a tensor, or has a statement with no form for the rows. |

**Why a turn is written so, and why not otherwise (16 R18; FR-COMP-034 point 6, AC-12; FINDINGS E500).** The design says what a turn is: g rows a turn while g or more are left, then one row a turn; g the largest `by` among the variants the version takes; only when no group goes round and each number stays or goes up by one; its body by four lines (a group that stays is that group for every row, a number that goes up is the g numbers, a table row read or written at the row is the g rows side by side, an operation with no `by g` variant is one call of its copy for g rows, commit 11fc1a16 of the design). How it is built, each where the design leaves it to the build:

**Why a pick in a turn is one pick on all the rows (16 R18; FINDINGS E548).** R18 says a step of a turn of g rows is one instruction for each register of its level. A pick was made once for each row: each operand cut into its rows, the row picked, the rows joined again. At eight rows of 16 bytes on 512 bits that is, for each register, three cuts, four picks and three joins, all on the path before the first round of AES; AES-256 in counter mode at level 4 took 629 ns a page against 484 at level 3 in the same build, with fewer instructions (10 397 a page against 11 185) and 41 % more cycles. A pick moves positions inside a row, so the same pick on the rows side by side is one pick: position q of row j, in an operand of n lanes a row, is at its place in row j of that operand's rows, after the rows of the operands before it (`rows picked`). The writer holds those lanes as the registers of the level, and LLVM writes the pick once for each, inside its lanes. Not chosen: the pick for each row with the joins left to LLVM (it does not see through them: the build of R18 shows it); a pick only where every operand is the same in every row (the counter of AES is a row of its own in each row).
- **Where.** After `versions` in `open calls`: the version knows its set, and the calls of operations are still calls, so the turn sees which operation each one is. After the calls are opened it could not tell an opened variant from any other code. A round is written once: it then has its round of one row, and `turn of` passes it by.
- **The test of a turn.** One test before each turn (the design session's ruling, 2026-12-20): g or more rows left, and each condition the build does not know inside the round. The rows left are a count because a turn is made only where the test of the round compares a number that moves by one with a value that stays (`count left`): going up while below n the rows left are n − q, one more when the comparison holds at n, as many for `!=`; going down, q − n. A round whose test is no such comparison keeps one row a turn. The difference is taken away, so a difference past the largest Int gives a negative count and the round takes one row (slower, never wrong). The conditions: a read or a write at places the build knows as values the round has when it starts (a number of the rows plus a constant, a constant, a parameter that stays) asks the lowest and the highest place of the rows of the turn at or above 0 and below the size of its axis (`Shape`, read once before the round by R14); a look up of bytes asks the count of its table to hold every byte (256 for a byte). When a condition fails, the round of one row from the row it is at runs, and stops where one row a turn stops, with the same line. In the turn those steps are known to pass; they stay the checked steps of M (the back end folds a check that holds). Not taken: g tests chained in each turn, the statements before the test written for every row (the count makes both unnecessary); a form of M that asks a condition apart from its step, or does a step without its check (seven places where a wrong order reads past a block with no stop, law 5).
- **Statement after statement, and row after row.** A step that can stop given what is known (a row that stops; a read or a write at a place the data of the row gives; a look up in a table of no known count; an operation whose body has such a step) is done row after row: every statement up to the last such step runs for row j, in order, then for row j + 1 (`rows kept`), so the run stops at the step and row one row a turn stops at, with what it wrote before. The statements after it cannot stop and run each for all rows at once, then the next (`line widened`). That is what one row a turn would leave when the rows touch nothing in common: a tensor written is written by one statement and read by no other but for its shape (`writes apart`), so a statement of row j done after one of row j + 1 reads and writes what it would have. A word operation never stops (a division by zero gives 0, back/lir/expansion), whatever its row of the registry says for texts and tensors (`row stops`). Not taken: the statements of every row before any stop (a later row's stop reported before an earlier row's, FR-COMP-034 point 7: a program may not report two different faults on two processors).
- **The values of the rows.** A value the same in every row is one value, written once (a statement whose operands are all such, read or computed, is written once: the group of the key read at row 0 of a table that stays). A number of each row is g words, not one vector value: each use of it (the test, a row read or written, the one-row variant) takes a word, and M has no operation that takes a word out of lanes. Lanes of each row are one value of g times the lanes, the lanes of row j at lanes j·n to (j + 1)·n: the vector values of M (06).
- **Lane operations.** An operation done at each lane alone (the scalar table, a cut, a look up with a tensor the same in every row) and a read of the bytes of a group as other lanes are one operation on all the lanes: a group the same in every row is repeated, a word of each row spread over the lanes of its row. An instruction is one when the processor has a form for g groups at once (`instruction at`: VAES does four AES blocks in one instruction of 512 bits); else it is done for each row, on the lanes of the row picked out, and the results joined. A read and a write of a row are done for each row: a read of lanes reads a row of as many elements as its lanes, so four rows are four reads, joined two by two by picks.
- **Operations.** A call of an operation opens its variant `by g` within the set for the rows: the variant keeps the body written for one group (its needs are those of its instructions on g groups), and opening it for g rows is R18's second line. When the set holds no such variant, the call is one call of the copy for g rows of the code the version runs for it (`RowsOf m fs g`): its body after the identities, written for the g rows by the same lines, so the operations it calls are their copies for g rows in turn, down to the instructions (one instruction where the processor has a form for g groups, else g side by side, each step for every row before the next). A body that cannot be so written has no copy, and the call is a step that cannot be written for g rows: the turn is not made at g. Why a copy and not the operation opened into the turn, nor a call for each row (FINDINGS E500, measured): a call for each row ran the eight rows of a turn one after another, the rows in flight changing nothing (1 806 ns at one row, 1 941 at eight, AES-256 over 4 096 bytes); opened into every round, the code would be written once for each width in each round and `open bound` would mean nothing inside a version; a copy is written once for each (operation, set, g), shared by every round that calls it, and only it makes the rows go step by step together. Why the body after the identities: a version's copy of an operation still holds what the identities take away once the calls it makes are known (a group made of lanes and read back as them), which has no form for the rows.
- **Not taken.** Four rows where no variant says `by` (the line before R18): g comes from the variants alone. A start and a step for the row (a loop of indices): the row is a parameter of the round, and the numbers are moved by g as they were moved by one.

## `lib/middle/opt/bounding.ridgun` (243 lines)

`bounded rounds` (16 R19; FR-COMP-047 points 1 and 2): what the count of a round bounds is asked once, before the round; the round becomes an entry that runs its bounded copy, which knows what the entry asked, when every condition holds, and else the round as it is.

| Function or type | Line | What it does |
|---|---|---|
| `Fact` | 42 | A fact the entry asks, and whether a step of it runs in the last round too (before the test, or in an arm that does not call the round), so that it is asked up to the count of rounds; else up to one less. |
| `Bounds` | 46 | What a round is bounded by: what each parameter is from one round to the next, the rounds left, and the facts its entry asks. |
| `bounded rounds` | 48 | — |
| `round bounded` | 54 | A round its count bounds, written as its entry beside its bounded and its checked copies; any other function as it is. A copy (bounded, checked, or of one row a turn), a function that knows what an entry asked, and a round already bounded are not bounded again. |
| `copy for round` | 61 | — |
| `round copy` | 69 | A copy of the round under name m, its calls of itself calls of the copy, knowing what the facts say. |
| `bounds found` | 79 | The round as a turn reads it (statements, a test, one arm that calls the round), the rounds left a count, and a fact to ask. The arm may choose again, and call the round at the end of each choice: the counter is a number every one of those calls moves by the same. Each parameter is the same, a number that moves, or a state the body replaces (06, `recursion shape`): a state has no step and no fact, as R19 bounds a round by its counter whatever else goes round in it. |
| `steps by place` | 93 | The steps of a round by the place of their parameter. |
| `line at` | 96 | — |
| `round called` | 102 | The arguments of a call of the round at the end of a path. |
| `steps sent` | 108 | What one call of the round gives each parameter, put with what the others give it, by its number. |
| `steps given` | 113 | The parameters that are the same or a number moved by one, with their step; a state is left out. |
| `step of all` | 117 | The step every call gives. |
| `step within` | 124 | The step of the calls that move it, the others giving it back the same: it then takes values between its first and that moved by the step in every round, which is what a fact asks of it. |
| `every round` | 132 | The statements every round runs, each with whether the last one, which does not call the round, runs it too: those before the test, and those the arm that calls the round starts with. |
| `facts of` | 142 | The facts of a round: each number that moves stays a word; then, for each statement of the body, a place at such a number on an axis of a tensor that stays, and its sum or difference with a word that stays; then the places beside such a number that every round reads or writes. A place beside it that only some rounds reach has as a rule a test of its own before it (the next item, if there is one): asked at the last value it fails, and the round would keep every test for one that never stops it. A fact asked by several steps is asked once, up to the count when one of them runs in the last round. |
| `is moved` | 153 | — |
| `at the number` | 159 | Whether a fact is of the number itself, not of one beside it. |
| `step facts` | 167 | The facts one statement asks, each marked as running in the last round unless the arm that calls the round has it. |
| `rhs facts` | 173 | The facts a right side asks, by the numbers beside those that move (`numbers beside`). |
| `number itself` | 183 | Whether a place is one of the numbers that move, itself. |
| `is staying` | 186 | — |
| `word staying` | 189 | — |
| `axis fact` | 193 | A place at a number that moves, or beside one, on axis j of tensor t. |
| `place fact` | 198 | — |
| `sum facts` | 205 | A sum of a number that moves and a word that stays, either way round; its difference, the number first (the word less the number may be one past the words). |
| `facts once` | 214 | Each fact once, in the order they are met; one of several statements is asked up to the count when it is for any of them. |
| `entry asked` | 225 | The entry: the rounds left, asked not below 0 (else the first and the last value of a number would change places) and few enough that no number passes 64 bits on its way (`few rounds asked`), then each fact at the first and the last value of its number, in order; each test leads on when it holds, and to the checked copy when it does not; past them all, the bounded copy. Places from the free site of the round: five for the count, then sixteen for each fact. |
| `few rounds asked` | 242 | The rounds asked few enough that the last value of each number is the one its steps give. A number goes its pace in each round, and a product of the two past 64 bits may give a last value inside every size the entry asks while the values between are outside. For a pace up to the step of the counter the count itself says it: the rounds times that step are the way of the counter, a number. A last value past 64 bits by its sum alone is no word, so the ask of the word refuses it. |
| `pace of` | 248 | How far a number goes in each round; 0 for one that stays. |
| `rows counted` | 256 | The rounds left into place n (d and e its own): the way from the number to the value it goes to, with the slack of the comparison (one when it holds at the value itself), in steps of the number, a part of a step being one. |
| `fact asks` | 268 | The asks of one fact, from site s: the last value of its number (`number ends`, sites s and s + 1), then its condition at both values, from site s + 2. |
| `condition asks` | 276 | The condition of a fact at the lowest and the highest value of its number: both words as far from the ends of the words as a number beside one may be (`word margin`); both, moved as the place is, inside the size of the axis; the sum and the difference of each with the word, words. Sites from s: four, four, twelve. |
| `number changed` | 287 | Operation o of a number and one written, at place q, and the atom that has it: the number itself, with no statement, where the one written changes nothing (`none`: 0 of a sum, 1 of a product). |
| `lines first` | 293 | Statements before the first ask; none when there is no ask, as nothing then reads them. |
| `number ends` | 301 | The statements of the last value of number q, and its lowest and its highest value, with how its row takes its operands: q moved by its step times the rounds left (one less when no step of the fact runs in the last round), at sites s, s + 1 and s + 14. |
| `word asks` | 317 | A number a word at least d away from each end of the words (sites s and s + 1). |
| `order asked` | 322 | A comparison of a and b as a truth value at site s, its operands taken as the test of the round takes its own. |
| `summed asks` | 330 | The sum (or difference) of each end of a number with word w, both words (sites s to s + 5). |

## `lib/middle/opt/rounds.ridgun` (635 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `ParamRole` | 28 | What each self call gives a parameter: the parameter itself, a value of it and constants alone, or a value the body makes. |
| `fused program` | 30 | The program with each function that calls itself only in the last place split into an entry and a round when that gains, the others unchanged. |
| `recursion shape` | 34 | For each parameter, its role in the self calls of the function. |
| `role at` | 40 | What every self call gives parameter i of a function: itself, a value of it and constants, or a value the body makes. |
| `counted from` | 50 | A value of q and constants alone: q, a part of it, or, for a word, an operation whose operands are such values or constants. An operation on a counted value gives a new value (every result of the runtime is new): a state. |
| `is constant` | 66 | Whether an atom is a constant of the program, not a variable. |
| `only tail` | 78 | Whether every self call is the last act, and no value of the function itself is made in it. |
| `not last self` | 81 | The mark of a form that calls the function itself not in the last place or makes a function value of it. |
| `entry and round` | 97 | The function, or its entry and its round when every self call is last and a state is counted, a part can be read once, or whether two tensors are apart can be asked once (`guards kept`); the round carries as lanes the groups it reads so (`lanes carried`). |
| `lanes carried`, `hand env`, `group param`, `carried if`, `group kind`, `whole read kind`, `going read`, `tensor read`, `param laned`, `whole reads laned`, `lanes named`, `tensor where read`, `code reads` | rounds.ridgun | A parameter of a round that the round reads as the whole lanes of one group crosses the round as those lanes (`LanesIn`) when every call of the round hands it a tensor the body made of lanes of that group and shares with nothing else, and no path that goes on to a call of the round reads it as a tensor; its reads of whole lanes are the lanes; a path that leaves the round makes the tensor where it first reads it, before a join whose code reads it. |
| `handed to round`, `calls handed`, `group let`, `lanes read before`, `group atom`, `lanes at hand`, `made lanes`, `changed besides round`, `statement changed besides`, `unread made dropped` | rounds.ridgun | The calls of the round in the entry and in the round hand each group carried as the lanes its tensor was made of (else read from it, at `Handed Returned j`), when no statement other than a call of the round changes or shares that tensor; a tensor made of lanes that nothing reads then is not made. |
| `HandLet` | rounds.ridgun | 417 | A read of lanes before a call of the round: its place, its lanes, the read. |
| `let typed` | rounds.ridgun | 392 | The place and the type a `Let` sets. |
| `held type of` | rounds.ridgun | 396 | The type of a place held with its type. |
| `paired roles` | 105 | The roles of the parameters of a function, each with its parameter. |
| `state counted` | 109 | Whether a parameter is a state each round makes anew and is held as a counted value. |
| `same places` | 113 | The places of the parameters that every self call gives back unchanged. |
| `same place` | 116 | The place of a parameter whose role is the same, as a list of zero or one place. |
| `read once` | 122 | The parts read at the start of the body, before any choice, from parameters that stay the same or from parts read so: each round reads the same word, which cannot change. |
| `entry of` | 134 | The entry: the body, whose self calls go to the round with the parts read once. |
| `round of` | 140 | The round: the parts read once are parameters, and its self calls go to itself; it keeps what the function it is written from knows, for the parameters still its own (16 R19; FINDINGS E541). |
| `without reads` | 145 | The body without the lets at its start that read the parts moved to the entry. |
| `guards kept` | 170 | The pairs of parameters a round is guarded for and gives back the same, each once: the tensor a loop writes in place and one it must be apart from. |
| `guards let`, `guards out`, `param holding`, `pair once` | rounds.ridgun | The pairs of one statement, of one output of a loop; the place of a parameter among the parameters; a pair put once, in either order. |
| `apart entered` | 195 | An entry and its round, with the copy of the round that has no guard for the pairs (`ApartOf`): the entry asks each pair at its start and each of its calls of the round goes to the copy when every pair is apart, else to the round as it is. |
| `guard named` | 224 | A guard given its place among those of a round, once. |
| `carried by` | 333 | The groups a round carries by the number of the parameter each is. |
| `tensor put` | 352 | The tensor of a group laid before each statement that reads it whole; a join whose code reads it has it laid before the join. |
| `CodesReading` | 364 | Whether a body reads a place anywhere, and the joins met so far whose code does: found in one walk, so no code is read again for each join around it. |
| `codes reading` | 366 | Whether a body reads a place anywhere, with the joins whose code does: one walk, the joins of the inside put in as it goes. |
| `kid reading` | 374 | The walk of `codes reading` over one body under a statement, joined to what was found. |
| `join noted` | 379 | A join put among those whose code reads the place, when its inside does. |
| `pair asked`, `param atom`, `calls parted` | rounds.ridgun | The question of one pair at the start of the entry; the atom of a parameter by its place; every call of the round in the entry behind the answers. |
| `guards named`, `guards left`, `out parted` | rounds.ridgun | The pairs as the round names its tensors; the body, and one output of a loop, without the guards the pairs answer. |
| `CarriedGroup` | rounds.ridgun | 249 | Parameter `cr_index` of the round, at place `cr_place`, carried as `cr_lanes` lanes of `cr_elem`. |
| `TensorUse` | rounds.ridgun | 253 | Whether a path goes on to a call of the round, and whether such a path reads the parameter as a tensor. |
| `HandEnv` | rounds.ridgun | 258 | What handing the groups to a call of the round reads: the round, the groups carried, the value and the type of each variable of the body, and the variables a statement other than a call of the round may change or share. |
| `calls sent` | 157 | Every self call of n sent to `to`, with the parts read once after its arguments. |
| type `RoundCost` | 468 | For a function that calls itself, what a round pays beyond its own work, each with its place: the self call is not the last act; a call of a function that was not opened; an application of a function not known; a block reserved (a value made that took no block); a holder asked at run time. An empty list is "one loop". The driver prints it; no stage does. |
| `round costs` | 474 | For each function that calls itself, what a round pays beyond its own work. |
| `told costs` | 481 | What `ridgunc steps` tells: each function of the file that calls itself, with what a round pays in the program of the build when the build reaches it, else in the program of every function of the file (E427). One line for each function written in the file (`one line each`). |
| `one line each` | 490 | One line for each function of the file: the names stage 8 makes of one function (a copy for each kind of elements, a version for a set of features) are that function. Of those that call themselves, the function as written when it is one of them, else the first in the program: the copies differ in the kinds and the sets they run on, not in the calls they make (E551). Why not a line for each copy: the line names the function as written, so two lines of one name say nothing more and the check of the command line asks one. |
| `first told` | 495 | The walk of `one line each`: a name is told when no name of its function was, and it is the function itself or the function has no line of its own. |
| `is own name` | 504 | Whether a name is the function as it is written, not a copy stage 8 made of it. |
| `built costs` | 507 | The costs of a function in the program of the build, or those given when the build does not reach it. |
| `first costs` | 510 | The costs of the first line found, or those given. |
| `costs of a round` | 514 | What a round of a function pays, gathered from every form of its body. |
| type `RoundPaid` | 472 | What the paths of a body pay: whether one reaches a call of the function itself, and what the statements on such paths pay. |
| `round paid` | 518 | The walk of a body: a statement pays when its path goes on to a call of the function itself; an arm that ends otherwise is the last round and pays once; a jump reaches the call when the code of its join does (E423). |
| `join reaching` | 532 | The joins whose code reaches the call, with one more when its code does. |
| `let paid` | 539 | A statement with the path after it: paid when it is the self call or the path reaches one. |
| `paid arms` | 544 | The arms of a choice: reached when one of them is, with the costs of those that are. |
| `is self` | 547 | A name of the function or of its round. |
| `self called` | 550 | Whether a right side calls the function itself. |
| `rhs paid` | 591 | What one statement pays, by its right side: a self call not last, a call of another function, an application, a block made, a holder asked. |
| `round line` | 633 | One line for a function that calls itself: "one loop", or what each round pays and what to change. |
| `step line` | 640 | One line of `ridgunc steps`: `name: taken`, or `name: not taken: ` and the first reason, the name as written (FR-COMP-036 point 8, E409). |
| `name as written` | 645 | The name of a function of M as the program writes it: a row by its words, a round by its function. |
| `cost text` | 665 | The sentence that says one cost of a round and what to change. |
| `applied value` | 577 | A function value applied: the place that holds it. |

## `lib/middle/opt/instancing.ridgun` (185 lines)

| Name | Line | What it does |
|---|---|---|
| type `NamedBy` | 28 | How a function is named by another: with the kinds written for its variables; or as a unit of the same function of the source (a lambda, a message packed, the code of an `idem` function), whose variables are those of the function that names it. |
| type `KindReads` | 32 | The variables of an element kind each function reads, by its number: on its own types and elements, or handed on to a function that reads them. No other variable makes a copy. |
| `VarRead` | 38 | Variable v of a function, and how its code reads what v stands for: as the kind of the elements of a tensor, which every kind but values has a copy for; as a value held, which has one where v is a real; or in a call through a function value, which has one too where the caller does not know v: that call asks the function value (03 §7). |
| `ReadAs` | 40 | — |
| `kinds written` | 45 | The program with a copy of each function for each set of kinds it is called with, and nothing its roots do not reach: the functions in the order they were written, then the copies as they are met. It ends: the kinds are a table of fixed rows and the variables of a function are finite. |
| `code for kinds` | 52 | The code of the function a name says: that of the program, or its copy for the kinds of the name; each function it names then named for the kinds this copy fixes. |
| `names for kinds` | 61 | — |
| `name for kinds` | 66 | A name in a function of symbol s written for the kinds ks: a function called with kinds, those kinds, each variable of s as ks says; a unit of s, for ks themselves; any other name as it is. |
| `kinds of name` | 73 | A name with the kinds that are known and that its function reads; the plain name when none is. |
| `copies for` | 81 | Whether a function that reads a variable so has a copy for the kind a call says of it. |
| `kind reads` | 91 | The least set that holds the variables on the types and the elements of each function, and each variable a function hands on to one in the set: one walk of the names backwards, each variable of a function once. |
| `read key` | 99 | — |
| `way read` | 103 | A number of its own, 0 to 2, for each way a variable is read. |
| `keys before` | 109 | — |
| `namings` | 113 | The functions function k names, each by its number, with how. |
| `naming` | 116 | — |
| `hands variable` | 124 | The variable of the function that names another which stands for variable v of the other, if any. |
| `variable handed` | 128 | — |
| `variables read` | 136 | The variables the code of a function reads: on the elements it works on and on the types of its tensors, on the types of its other places and in the crossings of its reals, and in what its calls through function values say. |
| `variable read` | 145 | — |
| `held reads` | 150 | — |
| `held read` | 153 | — |
| `body places` | 158 | — |
| `sigs asked` | 165 | — |
| `kinds put` | 175 | The copy of a function with each variable of ks the kind ks gives it, on the type of every parameter, place and tensor and on every element read, written or made (16 R17). |
| `kind said` | 179 | What ks says of variable v: values, where it says nothing. |
| `fixed put` | 185 | The kind a call hands on, a variable of the caller as the copy of the caller knows it. |
| `kind put` | 190 | — |
| `held put` | 195 | — |
| `type put` | 202 | — |
| `body put` | 210 | — |
| `fallback put` | 218 | — |
| `callee put` | 222 | — |
| `rhs put` | 227 | — |
| `crossing put` | 243 | A crossing of a real is work where the value is one; where it is a value on both sides, none. |
| `step put` | 249 | — |
| `out put` | 255 | — |

## `lib/middle/opt/specialising.ridgun` (519 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `ParamUse` | 32 | How a variable is read: as the function of an application, as the argument of a slot (a parameter of a function, called or built as a value), or otherwise. |
| type `Slots` | 35 | For each function, by its number, whether each parameter is a slot that may be copied for. |
| type `CopyAsk` | 38 | A copy asked for: the function, and what the call fixes of it (`CopyFixes`): a function value a slot is given (16 R7), or the kinds of its variables of element kinds (16 R17). |
| type `CopyFixes` | 42 | What a call fixes of its callee: the function value a slot is given, with how many values it took (16 R7); the kind each variable of an element kind stands for (16 R17). |
| type `Sent` | 46 | What the walk of a function finds: its body with each known site sent to its copy, and the copies those sites ask for. |
| `specialised program` | 48 | The program with each call that gives a slot a function value built in view sent to a copy of the callee for that value, and the copies made; unchanged when the walk of the graph of calls broke its rule. |
| `part numbered` | 54 | Each function of one part of the graph of calls, under the first of the part. |
| `specialised in` | 60 | The same, given the part of the graph of calls of each function. |
| `sent at` | 68 | The function of number k with its known sites sent to their copies, and the copies they ask for. |
| `body sent` | 73 | The program with a function's body replaced by the one whose known sites are sent to their copies. |
| `asks of sent` | 77 | The copies a walked function asks for. |
| `applied slots` | 82 | For each function, which parameters are slots to copy for: the greatest set that is only applied or handed on to a slot of the same symbol, found from the slots of the start by one walk (`slots held`). |
| `first slots` | 89 | The slots of a function to start from: those not fed a value made again (`fed slots`). |
| `uses key` | 92 | The number of a function in a row of the table of uses. |
| `uses row` | 95 | The uses of the parameters of a function in a row of the table of uses. |
| `first slot` | 99 | A slot to start from: read at least once, and only applied or handed on. |
| `slots held` | 109 | The slots that stay: the greatest set inside the slots of the start where each slot a slot is handed to is of a function whose code the run does not choose, and stays. A slot closes when one it is handed to is closed, so the slots that close are those that reach a slot closed at the start along the edges `handed to`, found by one walk of those edges backwards, each slot closed once: each slot and each use once. Why: a round over every slot until none closed took one round for each function of a chain of calls that hands a value along, a square in the length of the chain (a chain of 750 and 1 500 functions: the first round of `specialise` 170 and 617 ms, FINDINGS E480). Why not the rounds with a list of the slots that changed: the walk is that list, written once. |
| type `SlotWalk` | 118 | The slots of every function as numbers: each slot open at the start, the slots handed to each, by the slot handed to (the edges backwards), and the slots the walk starts from. |
| `base put` | 121 | The number of the first slot of each function, in the order of the rows. |
| `row edges` | 125 | The slots of a function, each with the uses of its parameter. |
| `slot edges` | 131 | A slot open at the start is open, with its uses; one closed at the start starts the walk. |
| `use edge` | 139 | A use of a slot: applied, nothing; handed to a slot of a function whose code the run does not choose (16 R7: `pieces` hands the piece back to `halves`), an edge back from that slot; anything else starts the walk from it. |
| `handed target` | 149 | The number of the slot handed to, when its function is of the program, has no variant for a processor and has that parameter. |
| `closing` | 159 | The walk: each slot taken from the list is closed, and each open slot handed to it closes and joins the list. |
| `row walked` | 166 | The row of a function after the walk: each slot open when its number is. |
| `fed slots` | 175 | The slots of functions of its own part of the graph of calls that a function gives a value that is none of its parameters: such a slot changes from call to call, and a copy would ask for a copy for each value made again, so it is no slot to copy for. |
| `fed from outside` | 182 | Whether a use hands a place that is none of the parameters to a slot of a function of the part of the function. |
| `one part` | 189 | Whether two functions lie in one part of the graph of calls (`call parts`). |
| `handed slot` | 196 | The function and slot a use hands a place to, as a list of zero or one pair. |
| `slot fed` | 201 | The slots fed so, by the number of their function and their place in its row. |
| `slot open` | 206 | Whether parameter j of function k is a slot still. |
| `param uses of` | 210 | For each parameter of function k, how it is read. |
| `used place` | 217 | The place of a pair of place and use. |
| `use of pair` | 220 | The use of a pair of place and use. |
| `form uses` | 223 | How the first form of a body reads the variables it is given. |
| `rhs uses` | 235 | How a right side reads its variables: applied, handed to a function of the program or read otherwise. |
| `handed uses` | 262 | The variables of a list of arguments, each handed to its parameter of a function. |
| `read else` | 267 | The variables of a list of atoms, each read otherwise. |
| `read place` | 270 | The variable of an atom as read otherwise, none for an atom that is no variable. |
| `sites sent` | 277 | One walk of a function with the function values built and the types of the places in view: a call, or a value built, that gives a slot one of them goes to its copy; a call that fixes kinds goes to the copy for them. |
| type `SiteView` | 282 | What a walk has in view: the function values built, the types of the places bound, the type of what the function gives (what a call in the last place takes back). |
| `sent walk` | 284 | The walk of a body with what is in view (`SiteView`), sending each known site to its copy and gathering the copies asked for. |
| type `SentRhs` | 306 | A right side sent to the copies: the form and the copies it asks for. |
| `rhs sent` | 308 | A right side, whose value has type t, with its call or function value sent to a copy, and the copy asked for. |
| `region seen` | 338 | — |
| `closure seen` | 343 | The table of function values built in view with the place of a closure added, unchanged for any other right side. |
| `sent cases` | 347 | The cases of a choice with their bodies replaced by the walked ones. |
| `sent other` | 352 | The walked default of a choice, if it has one. |
| `call sent` | 358 | The copy a call that takes back a value of type t goes to: for a function value a slot is given, else for the kinds it fixes. |
| `known forms` | 368 | The regions made in view a call of m gives to a parameter of m of a region type: by the place of the parameter, the form and the atoms of each. None when m is not a function of the program. |
| `region given` | 375 | — |
| `form of given` | 382 | — |
| `argument given` | 386 | Argument j of a call sent to a copy for forms: the atoms of the region given there, else itself. |
| `known slot` | 395 | The first argument that gives a slot of m a function value built in view: the copy asked for, and the arguments of the copy (what the value took from around it, in the place of the value). |
| `asked name` | 404 | The name of the copy an ask names: `ForFunction` for a function value, `ForKinds` for kinds. |
| `copies settled` | 412 | Each copy asked for and not yet made is made; the sites in it may ask for others (a lambda it builds, a call that hands a variable on and gives a known kind in the copy), which are made in turn. |
| `copy for` | 426 | The copy of g an ask names, made by one function for both (16 R17: the copy of R7): for a function value, when the value is a function of the program (`value copy`); for kinds, always (`kinds put`). |
| `forms copy` | 439 | The copy of g for the forms fs: each parameter j of a region of form w becomes its parts, parameters of their own (`RegionPart`: the tensor, then the first place and the count of each axis with a range, or its index), and the region is made again from them at the start of the body, at the place of the parameter, so the body reads it as before (16 R16). |
| `form params` | 448 | — |
| `region remade` | 453 | — |
| `value copy` | 461 | The copy for a function value: the slot is replaced by the values the value took (parameters of their own, under a site no place of g uses), and the slot is that value built again. |
| `type of held` | 470 | The type of a pair of place and type. |

When you change a function, change its row.

## `lib/middle/opt/loops.ridgun` (1490 lines)

**Why an operand a row hands to another thread is a place that keeps it (16 R13; ADR-0041; FINDINGS E549).** The entry of a send copies the value it is given into the queue (`rg_pra_queue_put`: `rg_clone`, one holder more for a value of no mutable part), and the code keeps its own holder: after the call the value has two. The table of positions read that operand as only read, so the walk of one holder (`known owners`) kept the variable of one holder through the call, and the block of the first message of `send 3 to sq` was reused in place for the second while the first waited in the mailbox: the agent answered 9 25 25 for 9 16 25. The fact is the registry's: `handed by` gives the operands a row hands to another thread, which stage 6 reads for what crosses (`row marks`); stage 8 reads the same fact (one home, law 3), as a position of its own. It takes a holder for the walk of one holder (`takes holder`) and makes a parameter given to it owned (`given flow`, `part flow`): a function that sends its parameter lets the value get a holder the caller cannot see, so the caller must not read it as lent and keep it as of one holder. It does not keep the value for the counts (`keeps value`, `consumes`): the code still holds its own holder and lets it go at its last use. Why not `EntryTakes`: the entry does not take the code's holder, it adds its own, so the code would hand on a holder no one lets go. Why not a call that adds a holder in the walk of one holder only (`added holders`): the caller of a function that sends its parameter would still read the parameter as lent; the mode is the one place a caller reads what its callee does with a value.

**Why the parts outliving a value given away take their holders before it.** A part read keeps its value alive as long as the part is read (`with sources`). When the value is given away (to a function that owns it, an entry that takes it) and a part read before is read after, the value had one more holder at that place, and the function that took it, finding two holders, copied it to change it: a loop of n steps that reads a number of its state before handing the state on (`until stable`, the lexer, the parser) copied the whole state at each step, n² in all. Now the parts read at that place or later are given up just before it (`value point`, `outliving point`): the value gets one more holder for the `Unpack`, which, finding two, gives each part its own holder and the value one less, so the value reaches the place with the one holder it had. One rule for every value and every part, by the one pass that places the parts. Not chosen: a holder for every part read (Perceus; an `Inc` and a `Dec` for every read of a field of a lent value), a second walk of liveness to find the parts (a second home for liveness), a rule for the measure of `until stable` (a case).

**Why.** `fuse loops` is a line of four: `joined program` (first `sizes carried`: the size of an axis of a tensor a loop made is the atom of that axis of its space, so a `Shape` that reads it is that atom and a check that it has those sizes is dropped, E502; then two loops in a row whose spaces are the same atoms become one, the shapes asked between them of tensors the run does not make asked before the run, `shapes ahead`, since a shape does not change while loops run and a check that stops the run stops it before the loops, when every read or write, in either, of a tensor the other writes is at the element the loop is at and neither takes it whole; a tensor one writes at other places or by index the other does not touch: FR-COMP-031 points 6 and 16. A loop that makes a new tensor, writes one where it lies or folds joins by that one rule; element i of each runs in the order written, which is the result of the statements one after the other; a later loop reads the element an earlier one wrote from the step that wrote it; the writes in place are always kept, the other outputs when the code after reads them), `once program` (each value of a loop is made once: at an element every step runs before any output writes and a step is a function of its operands, so a step that reads the tensor a step before reads at the same place, or applies the same row or cut to the same operands, is that step, and what reads it reads the one before; a sum of one element read n times reads it once, FR-COMP-047; the steps kept are found by a key made of their kind and the steps they read, so a chain of n steps costs n lookups, not n² comparisons), `guarded program` (a write at the elements of a tensor, `a_i = e`, is made apart and copied when the loop reads, at another place, the tensor itself, always, or another tensor, when the run finds it is its block; the holders pass takes the test away where the tensor written has one holder, `out marked`, 16 R6 and R13; a write at the place a value gives writes in the order of the elements, which its reads see, point 14; and the axes are ordered so that the innermost is the one most reads and writes step by one along, R10, except where the order is the meaning: a write by a value, a fold of Reals), then `entry and round` (rounds.ridgun). The block of a tensor read for the last time by a loop that makes a tensor of its kind at the element is renewed by the holders pass (`reused` in counts.ridgun, `Renew`; `known owners` marks it `Sole` when the build knows its one holder). Not chosen: joining in the lowering (it sees one expression, not the statements after it), steps made once in the layout (L sees slots, not the values of steps), a search through every step before for one that is the same (n² comparisons for a sum of n terms), a loop for each statement that writes in place (point 6 is one loop), knowing one holder in stage 8 before the holders are written (a second home for that fact).

**A map of scalar steps.** Before the loops are joined, `mapped program` makes a loop of a map of every axis of a tensor of whole numbers into a new tensor, when its function is a closure of nothing whose body is scalar steps (`scalar body`, ASSUMPTIONS A160): the element read, then the steps of the body. One function says it for every map, and the loop then joins with the loops beside it by the one rule above. A choice in the body computes every arm and takes one value with three rows of the table (`chosen`), since no scalar step can stop the program. Not chosen: a row of three operands for the choice (L takes two operands, and every generator writes the three rows already); a map with threads made a loop (the threads asked for would be lost); a fold made a loop (a loop carries no value from one element to the next).

A step of a loop names the steps before it by their numbers; joined, each is renumbered after the steps of the loops before (`arg renumbered`). A number with no step before it cannot be renumbered: the run is then an internal error of stage 8 at the places of its loops (`run lost`, an `Unlowered` the verifier of M says with the stage and the place), never a step that keeps its old number and reads the value of another (law 5). Not chosen: `list nth or` with the number kept (the program would compute with a wrong value and say nothing).

**Why the value of a loop joined holds only the outputs that give one (FR-COMP-047 points 1 and 14; FINDINGS E558).** A write into a tensor that was there is kept for its effect, and its value is unit. The loop joined of two writes bound its outputs as a tuple anyway; the code after read none of its parts, so the parts went and the tuple stayed, and every round built a block of three words and let go of it. Point 14 says a round taken reserves no block on the way round. So a write gives no value (`out lasts`, one function in M that stage 8 and stage 9 both read): the loop is bound to the one output that gives a value, to the tuple of those that give one, or, when none does, at the place of its first write as unit (`loop bound`); stage 9 builds the same value (`loop result`). Not chosen: to remove the tuple when nothing reads its parts. That would leave a block made for writes in every program where one part is read, and a second rule to say when a tuple may go.

| Function or type | File | Line | What it does |
|---|---|---|---|
| `joined program` | 38 | 37 | Two loops in a row over one space are one loop when every read or write, in either of them, of a tensor the other writes is at the element the loop is at, and neither takes such a tensor whole as a number; a tensor one of them writes at other places, or at the place a value gives, the other does not touch. A loop that makes a new tensor, writes a tensor where it lies or folds joins by that one rule. Element i of each loop then runs in the order the loops are written, which is the result of the loops one after the other. The steps of the loop joined are those of each loop in order, a read of an element written before taken from the step that wrote it; its outputs are the writes into tensors that were there and those the code after the run reads (the last one when it reads none: the loop still stops on tensors of other axes); one output is the value, several a tuple whose parts take the places of the outputs. |
| `runs joined` | 41 | A function with the runs of its body joined. | 1.1.68.175 |
| `blocks made` | 48 | 49 | The tensors a body makes anew, each a block no other tensor of the body can be: a tensor made, what a loop gives (a new tensor, or a block renewed, which the tensor it renews no longer names), at its place or at a part of its tuple of outputs. |
| `block made here` | 51 | 52 | — |
| `sizes carried` | 69 | 69 | The sizes of a tensor are a fact of it that no write changes, so what the body learns of them holds in the rest of it: after a loop, every tensor the loop made, read or wrote at the element has the sizes of its space; after a check that a tensor has some sizes, it has them. A `Shape` that reads the size of an axis of a tensor whose sizes are known is that atom, and a check that it has the sizes it is known to have is gone. What is learned first stays. |
| `sizes told` | 74 | Statement b, the sizes known already put in it, and what it tells the rest. `known`: the atom each `Shape` that is gone gave, which every statement after it reads in its place. | 1.1.68.175 |
| `pair learned` | 92 | 87 | The sizes of a tensor learned, unless the body knew them already. |
| `axis learned` | 96 | 93 | What the body knows of the size of axis j of tensor g; nothing when no loop and no check said it. |
| `sizes of` | 102 | What the body knows of the sizes of tensor g, none when it knows nothing of it. |  |
| `size of number` | 107 | — |  |
| `sizes held` | 112 | 105 | Whether the body knows that a tensor has as many axes as a check asks, each of the size asked of it. |
| `size answered` | 117 | 110 | A size asked is the one known; one not asked is answered. |
| `sizes learned` | 122 | 115 | The sizes of tensor g learned axis by axis, but those the body knew already; what no check asks and no loop proves stays not known. |
| `first size` | 128 | 121 | Of two that may be known of one axis, the one known first. |
| `lanes sized` | 133 | 126 | A value of n lanes has the space [n] (ASSUMPTIONS A186), unless the body knew its sizes. |
| `sized by space` | 141 | 134 | The tensors whose sizes a loop proves once it has run, each with them: the one new tensor it makes, each tensor a step reads, each tensor an output writes, at the element or at axes of the space. |
| `step sized` | 150 | 143 | The tensor a step reads, with the sizes the loop proves of it. |
| `out sized` | 155 | 148 | The tensor an output writes where it lies (`Into`), with the sizes the loop proves of it. |
| `placed sizes` | 163 | 156 | The sizes a tensor has when a loop reads or writes it at a place: at the element, those of the space; at axes ks of the space, its axis j has the size of axis ks_j of the space, as the layout steps through it (`horner words`); at a value, none. |
| `space sized` | 172 | 165 | The size of the index of the space each axis is the whole of, when every axis is one. |
| `size of place` | 175 | 168 | — |
| `whole filled` | 1238 | 204 | Whether the one output of a loop is the whole of tensor t, of kind el, at the axes of its space in their order and made apart from nothing, no step reads t, and its space is the counts of the axes region r goes along: the walk of a map writes the new tensor its caller made for it, and once the walk is opened at its call and made a loop, the two are in one body. |
| `step reads` | 1243 | 209 | — |
| `region counts` | 1249 | 215 | The counts of the axes the region made at place r goes along, in their order. |
| `made of space` | 180 | 221 | A loop whose value is one new tensor of the axes of its space: at the element, or at every axis whole in order. |
| `size given` | 185 | 226 | An atom, or the size known that the place it names gave. |
| `Walked` | 196 | What the walk holds of the code it has passed, which it goes through from its end: the next site no place or label is under (a run that asks its tensors apart takes three, for the places and labels of its two arms and its tests), and the places that code reads. A place is bound once, so what is read of it in the code passed is what is read of it after it is bound, and no run reads the code after it again to know. | 1.1.68.175 |
| `walked reads` | 198 | What is passed, with the places some atoms read. | 1.1.68.175 |
| `joined walk` | 202 | 233 | The body with its runs joined, and the next site no place or label of it is under; a run that asks its tensors apart takes three sites. |
| `case joined` | 217 | 251 | One case of a choice with its runs joined, the sites threaded. |
| `RunSoFar` | 229 | A run of loops as it grows: its loops, the last first, and the first of them, whose space and order it has. What the next loop is asked is held as sets, each a union over the loops so far: the tensors the run writes at the element, those it writes elsewhere or folds, those it touches elsewhere than at the element or takes whole, and those it names at all; and of the tensors that may be one block with another (those the body did not make), those written where they lie and those read, each with its place. Then the values the run makes and every place its loops name; the shapes asked before it; the statements left until after it, the last first, with the places they make, those they read and those they count; and the pairs of tensors it asks apart. A loop that joins costs what it names itself, however long the run is. | 1.1.68.175 |
| `run started` | 231 | A run with no loop yet, of the space and order of its first. | 1.1.68.175 |
| `run grown` | 235 | The run with one loop more, bound at its place. | 1.1.68.175 |
| `line left` | 242 | The run with a statement left until after it. | 1.1.68.175 |
| `atom places` | 246 | The places among atoms. | 1.1.68.175 |
| `atom place` | 249 | The place an atom is; none for a number. | 1.1.68.175 |
| `run gathered` | 259 | 260 | The loops of a run, the shapes asked between them and the statements left until after them: a `Shape` of a tensor the run does not make, before a loop that joins the run, is asked before the run (a shape does not change while loops run, and a check that stops the run stops it before the loops instead of after them); a statement that cannot act, or a count, is left until after the run when the loop past it joins (`left past`). The pairs of tensors the run asks apart gathered too. |
| `pair to ask` | 266 | A pair of tensors to ask apart, once. | 1.1.68.175 |
| `lines passed` | 271 | The run past the statements at the head of b before the next loop: a shape asked of a tensor neither the run nor a statement left makes, and the statements the run can leave until after it; and what follows them. | 1.1.68.175 |
| `can wait` | 279 | 278 | A statement the loops of a run can leave until after them: one that cannot act, or a count, which only moves when a holder lets go. |
| `left past` | 288 | Whether a loop joins past the statements the run leaves until after it: it reads nothing they make; they read nothing it writes in place; and a count among them is of a value the run makes, or of one no loop of the run reads or writes (moved later, it cannot change how a loop holds its value). | 1.1.68.175 |
| `places to count` | 292 | The value a count is of. | 1.1.68.175 |
| `written in place` | 299 | 301 | The tensors a loop writes where they lie, or whose block it renews. |
| `out in place` | 302 | 304 | — |
| `first of run` | 308 | 316 | — |
| `run joined` | 311 | 319 | — |
| `line made` | 326 | The right side of a statement held apart. | 1.1.68.175 |
| `line loop` | 329 | The loop of a line of a run. | 1.1.68.175 |
| `asked around` | 332 | 329 | The shapes a run asks, put before its code. |
| `apart chosen` | 340 | 337 | A run whose tensors may be one block where the rule asks them apart (06 Joining; FR-COMP-031 point 16): each pair asked once before the loop (`Apart`); when every pair is apart the loop joined, else the loops one after the other as written; both go on to the code after, a join whose parameters are the places of the run it reads; each arm has places of its own under a site. |
| `run renamed` | 357 | 353 | One loop of a run with its place, and every place of the run it reads, under a site. |
| `atom of run` | 360 | 356 | — |
| `joined param` | 365 | 361 | — |
| `loop let` | 368 | 364 | — |
| `apart asked` | 373 | 369 | One pair asked apart at a place of its own: when they are, the code inside, else the loops as written. |
| `shape let` | 378 | 374 | — |
| `joins run` | 388 | 384 | Whether a loop can join the run before it, and the pairs of tensors it then asks apart: of the same space; it reads at the element only what the run writes at the element, and nothing the run writes elsewhere or folds; what it writes the run touches only at the element. A tensor that may be the block of one written where it lies (`may be one`) is a pair asked apart before the loop: the loop reading such a tensor of one the run writes so, the run reading such a tensor of one the loop writes so but at the element. A block the body made asks nothing (16 R13). |
| `none among` | 395 | Whether none of some places is in a set. | 1.1.68.175 |
| `pairs unsure` | 400 | The tensors that may be one block, a write of the run with a read of the loop and a read of the run with a write of the loop; two places at the element are right though they are one, for every step runs before any write. | 1.1.68.175 |
| `names beside` | 408 | The tensors a loop names elsewhere than at the element it is at, or takes whole as a number: an operand of a step, the value of a place, or the value an output writes. | 1.1.68.175 |
| `names touched` | 411 | Every tensor a loop reads, writes or takes whole. | 1.1.68.175 |
| `places touched` | 415 | Every place a loop reads or writes a tensor at. | 1.1.68.175 |
| `tensor touched` | 418 | The tensor of a read or a write. | 1.1.68.175 |
| `place touched` | 421 | Where a read or a write is. | 1.1.68.175 |
| `names taken` | 424 | The places a loop takes whole, as numbers. | 1.1.68.175 |
| `step taken` | 427 | What a step takes whole. | 1.1.68.175 |
| `out taken` | 433 | What an output takes whole. | 1.1.68.175 |
| `into taken` | 436 | What the place of a write takes whole. | 1.1.68.175 |
| `in place writes` | 442 | 401 | The tensors a loop writes where they lie, with the kind of their elements and the place written. |
| `in place write` | 445 | 404 | — |
| `tensor reads` | 451 | 410 | The tensors a loop reads, with the kind of their elements and the place read. |
| `step tensor read` | 454 | 413 | — |
| `Touch` | 463 | A tensor a run writes where it lies, or reads: the kind of its elements, and whether that is at the element the loop is at. However often the loops of a run read one tensor, it is asked about once. | 1.1.68.175 |
| `touches told` | 467 | The tensors met with those of some writes or reads, but for the blocks the body made anew (`blocks made`), which are apart from every other. | 1.1.68.175 |
| `touch of` | 470 | A write or a read as what the run asks of it. | 1.1.68.175 |
| `may be one` | 477 | Whether a tensor written where it lies and a tensor read, neither of them a block the body made anew (`blocks made`), may be one block and are not known to be: they are not one tensor (the rules of one place hold for it), and their elements are of one kind. Two parameters, or a parameter and a part of a value, may be one block (a tensor given twice, FR-COMP-031 point 16). | 1.1.68.175 |
| `totals at` | 481 | 434 | The place of a loop that folds: its value, or the tuple of its values, is there only when it ends. |
| `out folds` | 486 | 439 | An output that folds: the value of its loop is there only when it ends. |
| `written here` | 493 | 449 | The tensors a loop writes at the element it is at: a new tensor at its place, a block renewed, a tensor written at the element. |
| `out here` | 496 | 452 | — |
| `into here` | 504 | 460 | The tensor an output writes at the element the loop is at, where it lies. |
| `fresh away` | 511 | 467 | A new tensor a loop writes in another order of its axes than the space's (the value of a left side with letters, FR-COMP-010 point 2): written away from the element, so no loop that reads it joins. |
| `fresh place away` | 514 | 470 | — |
| `written away` | 520 | 476 | The tensors a loop writes at other places than the element it is at, or at the place a value gives. |
| `out away` | 523 | 479 | — |
| type `Joining` | 531 | 539 | The steps of the loop joined so far, the value each place the run made has at an element, and the outputs in their order, each with its place and type, and where those of a place are; and the places of the writes that became the value of an output (`output joined`). |
| `run made` | 536 | 544 | `first`, `lead`: the place and the loop of the first of the run, whose space and order the loop joined takes; `read`: the places the code after reads. A step that names a step past those before it cannot be renumbered: the run is an internal error of stage 8 at its places, said by the verifier of M (`Unlowered`). |
| `run lost` | 549 | 557 | — |
| `loop bound` | 556 | 564 | The loop joined, bound to its value: the value of the one output that gives one, or the tuple of the outputs that give one, each output bound to its part. A write gives none (`out lasts`, M): its place, when the code after reads it, is bound to unit. With no output that gives a value the loop is bound at the place of its first write, whose value, unit, is the value of the loop. |
| `writes bound` | 566 | 574 | The places of writes the code after reads, each bound to unit. |
| `units bound` | 569 | — | 1.1.68.164 |
| `first of out` | 572 | 577 | — |
| `third of out` | 575 | 580 | — |
| `part bound` | 579 | 584 | Output j of the loop joined, at its place, a part of the tuple of them. |
| type `Stepped` | 584 | 548 | The steps of one loop as they join: the value of each in the loop joined, the steps joined so far, and what could not be renumbered. |
| `loop joined` | 588 | 593 | One loop of the run joined: each of its steps renumbered after those before, a read of what the run made taken from the step that made it; its output kept with its place. |
| `output joined` | 600 | One output more. A write at the element of a tensor the run makes there gives that element its last value: it is the value of the output that makes the tensor, so the element is written once. Any other output is one of the loop joined. | 1.1.68.164 |
| `outputs at` | 606 | The outputs so far at place g, by their order. | 1.1.68.175 |
| `output given last` | 610 | Output i with x for its value. | 1.1.68.175 |
| `out kept` | 615 | 602 | — |
| `outs lost` | 620 | 607 | — |
| `step joined` | 626 | 613 | The value of each step of the loop in the loop joined, and the steps joined so far. |
| `step pushed` | 635 | 622 | — |
| `step renumbered` | 640 | 627 | — |
| `read renumbered` | 646 | 633 | — |
| `op renumbered` | 651 | 638 | — |
| `cut renumbered` | 656 | 643 | — |
| `place renumbered` | 661 | 648 | — |
| `value renumbered` | 667 | 654 | — |
| `args renumbered` | 672 | 659 | — |
| `args added` | 675 | 662 | — |
| `arg renumbered` | 682 | 669 | The value step k of a loop has in the loop joined, when the loop has a step k. |
| `out renumbered` | 690 | 677 | — |
| `made value` | 697 | 684 | A tensor written at every element, new or where it lies: the loops after read its element as the value last written there. |
| `once program` | 711 | 698 | At an element every step runs before any output writes, and a step is a function of its operands: a step that reads the tensor a step before it reads, at the same place, or applies the same row or the same cut to the same operands, has the value of that step. It is not made again, and what reads it reads the step before (a sum of one element read n times reads it once). The steps keep their order; each names only steps before it, so a step of a loop the verifier of M takes is always renumbered, and a loop that is not keeps its steps as they are. |
| `once body` | 714 | 701 | — |
| type `Valued` | 721 | 670 | The value each step has in the loop made once, the steps kept, and each step kept with its value, found by its key. |
| `loop once` | 723 | 710 | — |
| `out listed` | 730 | 717 | — |
| `step valued` | 735 | 722 | A step renumbered: the value of a step kept before it that is the same, else a step kept. |
| `step known` | 742 | 729 | — |
| `step kept` | 747 | 734 | — |
| `step key` | 754 | The number a step of a loop is found by: all it is made of but the operation, which is one of a few. | The number a step is found by, made of all that two steps must have the same but the row of the table of scalar operations, which is one of a few: what it reads, at what place, at what kind. |
| `loop place key` | 760 | The number of the place a step of a loop reads at. | 1.1.68.175 |
| `axis key` | 766 | The number of one axis of such a place. | 1.1.68.175 |
| `arg key` | 772 | 753 | — |
| `laned program` | 786 | 767 | A loop over one axis of a size the build knows, 1 to 64 elements, whose steps are of kinds of whole numbers and whose outputs are new tensors of steps, is the same steps on lanes (FR-COMP-034 points 10 and 11: the element-wise operators of group code): a read at the element is the lanes of row 0 of its tensor, which has the size of the space; a read at the place a value gives is the elements at the places its lanes give; a row of the table of scalar operations and a cut are each on lanes. Each output is the tensor made of its lanes, the value of the loop that tensor or the tuple of them; the identities read the lanes in place of a tensor read back as lanes, and drop a tensor nothing reads. Any other loop stays as it is. |
| `laned fn` | 791 | 772 | The loops of an operation are group code (FR-COMP-034 point 11), laned; those of any other function stay loops, whose outputs may take the block of a tensor read for the last time. |
| `laned body` | 796 | 777 | — |
| `loop lanes` | 805 | 786 | The steps of a loop as operations on lanes, each its place, type and right side, and each output by its kind and the step it takes, when the loop goes so. |
| `lanes outs` | 812 | 793 | The outputs of a loop on lanes: new tensors at the element, each of a kind of whole number and the value of a step. |
| `lane out` | 815 | 796 | — |
| `step on lanes` | 823 | 804 | A step of a kind of whole number that reads at the element, at the place a value gives, or is a row or a cut. |
| `wide statement` | 834 | 815 | Step j of the loop at q as an operation on n lanes, at its own place; a read at the place a value gives is bounded by the count of the elements of its tensor, as in the loop. |
| `lane arg` | 843 | 824 | What a step reads: the lanes of a step before it, or a number of the function, the same in every lane. |
| `lanes bound` | 850 | 830 | The steps on lanes, then each output the tensor made of its lanes after them, and the value of the loop: that tensor, or the tuple of them. |
| `loop values read` | 860 | A body where each value read of the loop at q is the atom of its place: a loop that gives several is read by its values alone (`InLoop`). | 1.1.68.176 |
| `loop value` | 866 | Value j of a loop; one it does not give is a fault of this stage, said where it is read. | 1.1.68.176 |
| `lanes block` | 871 | 838 | — |
| `step let` | 874 | 841 | — |
| `guarded program` | 887 | 854 | A write at the elements of a tensor (`a_i = e`) gives each element the value the right side had before any was written, so it is made apart, then copied, when the loop reads, at a place other than the one written, the tensor itself (always: the same variable is known by identity) or another tensor, which may be its block: then the run compares their addresses once before the loop. The holders pass takes that test away where the tensor written has one holder (`known owners`: no other variable can hold its block). A write at the place a value gives writes in the order of the elements, which its reads see (point 14): nothing is made apart. The innermost axis is the one most reads and writes step by one along (the last axis of each tensor); a loop that writes by a value, or folds Reals, keeps the order of the elements. |
| `guarded body` | 890 | 857 | — |
| `loop guarded` | 895 | 862 | — |
| `space axes` | 898 | 865 | — |
| `out guarded` | 901 | 868 | — |
| `place guards` | 908 | 875 | The tensors a write at a place must be made apart from: every tensor the loop reads at another place. A write by a value is made apart from none. |
| `read guard` | 914 | 881 | — |
| `one place` | 922 | 889 | Two places of a loop of n axes that name one element: equal, or both the element the loop is at. |
| `at element of` | 925 | 892 | — |
| `loop ordered` | 933 | 905 | The axes in the order the loop goes over them: the one most reads and writes step by one along is the innermost, the others in their order; a tie keeps the last. |
| `most along` | 942 | 914 | — |
| `times along` | 947 | 919 | — |
| `keeps order` | 953 | 925 | A loop whose order is that of its meaning: it writes by a value (point 14), or folds Reals over two or more indices, whose order is the order of the sum; one index folded keeps its own order wherever it stands (16 R10). |
| `order kept` | 956 | 928 | Whether an output keeps the order of its loop (`keeps order`). |
| `step along` | 963 | 935 | The axis a read steps by one along: the last it takes; at the element, the last of the space. |
| `place along` | 969 | 941 | — |
| `last index` | 976 | 948 | The index of the space the place on the last axis of a tensor steps along; none when it is fixed. |
| `out along` | 983 | 955 | An output written at the element steps by one along the last axis of the space. |
| `rounds as loops` | 1003 | 975 | — |
| `round as loop` | 1006 | 978 | — |
| `forms made from` | 1017 | 989 | The function a copy for the forms of its regions was made from: of a copy for forms, its function; of a copy of one for the kinds of its elements, made after it (16 R17), the same. |
| type `RoundShape` | 1027 | The start of a round: the statements before its stop (regions made, counts of places, function values), the regions made, the counter, the region whose places stop it, the place of the test, the place of that count, how the row of the test takes its operands (as a test of the loop takes its own), the value the last round gives, the other rounds. |
| `round shape` | 1029 | 1007 | — |
| `shape walked` | 1032 | 1010 | — |
| `ends of round` | 1045 | 1023 | The two ends of the test of a round: the value of the last round, and the other rounds. |
| `counter param` | 1051 | 1029 | Whether n is a parameter of f that holds an `Int`. |
| `round made` | 1056 | 1034 | The body of a round made a loop, when the other rounds are scalar steps on the elements read at the counter, end with the round called again, and write at least once. |
| `round again` | 1069 | 1047 | The atoms of a call of the round itself: the counter plus one for the counter, every other parameter as it is. |
| `param again` | 1072 | 1050 | — |
| `loop of round` | 1079 | 1057 | The loop of a round, and each pair of counts the run must find equal: the space is the counts of the axes gone along of the region that stops it; each region read or written has as many. |
| `region used` | 1090 | 1068 | — |
| `counts asked` | 1096 | 1074 | The pairs of counts of region u and of the space that are not one atom. |
| `out of round` | 1101 | 1079 | A write of a round: into the tensor of its region at the place of the region, made apart from the tensors the loop reads at other places. |
| `loop body` | 1112 | 1090 | The body of a round made a loop: the statements before its stop but the count of its places, and the regions the rounds made of what every round has, then each test the build does not know (the counter at 0, each pair of counts equal), the loop and the value of the last round when they hold, else the call of the function the copy was made from. |
| `test asked` | 1125 | 1103 | One test of a round made a loop, at a place of its own: when a equals b the code inside runs, else the round as it was. |
| `let placed at` | 1128 | 1106 | — |
| `let put back` | 1131 | 1109 | — |
| `forms sent back` | 1141 | 1119 | A copy made for forms whose round is still a round when the copies are all made: its body becomes the regions made again and the call of the function it was made from, so no region is made each round. The regions made again are those the body makes of its parameters alone, wherever it makes them (a copy made after for the kinds of its elements may make them in an arm). The function called is the one the copy was made from with its kinds kept (`forms removed`): no copy for kinds is made after this pass, so a copy for kinds whose function of the same kinds is not in the program stays as it is. |
| `form sent back` | 1144 | 1122 | — |
| `forms removed` | 1155 | 1133 | The function a copy for forms was made from, with the kinds of a copy for kinds made of it kept. |
| `region of params` | 1164 | 1142 | A region a body makes of parameters alone. |
| `atom given` | 1169 | 1147 | — |
| `self called` | 1175 | 1162 | — |
| `made fresh` | 1185 | 1173 | — |
| `LoopsView` | 1189 | What the walk asks of the whole function: every place it reads, and the value each place is bound to. | 1.1.68.175 |
| `fresh body` | 1193 | 1176 | — |
| `fresh walk` | 1196 | The body with the zeros a loop writes whole made by it, and the places of those zeros. | 1.1.68.175 |
| `fresh past` | 1209 | The same past a statement, which ends the zeros it reads. | 1.1.68.175 |
| `made to fill` | 1215 | Whether a tensor is made to be written: of zeros, or along a region, which leaves its elements unwritten. | 1.1.68.175 |
| `news unread` | 1222 | The new tensors a right side does not read. | 1.1.68.175 |
| `filled whole` | 1226 | The new tensor the one output of a loop is the whole of, with its type. | 1.1.68.175 |
| `writes made` | 1256 | 1193 | Whether the one output of loop lp writes z at every axis of its space from 0, its space the sizes xs, no step reads z, and a step reads a tensor of the sizes of the space. |
| `out made new` | 1261 | 1198 | — |
| `whole kind` | 1267 | 1204 | The kind every scalar step of a body is written at: a whole number of 64 bits. An `Int` is one outside a loop too (FR-COMP-031 point 3: the same rows, the same wrapping, `/` and `%` by 0 give 0), and a truth value is 0 or 1, which `and`, `or`, `xor` and an order give alike at this width. |
| type `Ending` | 1272 | 1172 | The steps of a body made of scalar steps, after the steps given, and the value it gives: when its one param and its result are whole numbers held in words (the param the value of the last step given) and every part of it is a scalar step (`scalar part`); else Nothing. No scalar step can stop the program, so every arm of a choice is computed and one value taken (`switch chosen`). |
| type `Scalars` | 1278 | 1178 | — |
| type `RoundView` | 1283 | What a round has in view: the regions made in its body from what every round has, by place; its counter; its name, by which it calls itself; its parameters but the counter, which every round has as the first (`round again`). |
| type `RegionSeen` | 1286 | A region made in view: the kind of its elements, the way of each axis, its tensor and its parts. |
| `scalar part` | 1290 | 1227 | A part of a body: a row of the table of scalar operations on words, a value passed on, a choice of a whole number or a truth value, a join of the arms of one, the value given; a region made in the round of atoms the same in every round (`same atom`: where a function given to the walk was opened) is in view. |
| `same atom` | 1323 | 1260 | Whether an atom of a region is the same in every round: a number, or a parameter but the counter. |
| `round row` | 1334 | 1271 | A row of a round on its regions or its counter: the element of a region read at the counter, a step (its place the one of the region, by its ways; a word, as an element of a whole number kind is, whatever the type of a variable of the signature held it as); a value written at the counter into a region, an output; the counter plus one, the counter of the next round. A region with an axis given whole gives a tensor at a place, no element: none. |
| `word kind` | 1350 | 1287 | Whether an element kind is a whole number held in a word. |
| `region place` | 1359 | 1296 | The place of a loop that reads region rs at the place the counter names: on each axis gone along the next index of the space, the whole of it when the region goes along the whole axis, else a part from its first place; on each fixed axis its index; none when an axis is given whole. |
| `ways placed` | 1362 | 1299 | — |
| `scalar arg` | 1376 | 1313 | — |
| `scalar args` | 1387 | 1322 | — |
| `arg joined` | 1390 | 1325 | — |
| `arg of` | 1397 | 1332 | — |
| `arg type` | 1400 | 1335 | — |
| `stepped` | 1405 | 1340 | Row k on the atoms xs, bound to q: a step, when the row is one of the table of scalar operations and reads its operands as words of 64 bits (`word row`). |
| `word row` | 1416 | 1351 | Whether row o on operands held as t is the same row at the kind of the steps: every row on whole numbers; on truth values, the rows that keep 0 and 1 (`not` of 1 is no truth value at 64 bits). |
| `truth row` | 1430 | 1362 | — |
| `word held` | 1450 | 1382 | — |
| `value bound` | 1464 | 1393 | — |
| `step added` | 1467 | 1396 | — |
| `params bound` | 1470 | 1399 | — |
| `param bound` | 1479 | 1408 | A parameter of a join bound to the value an arm gives it. Every value a part binds is a word, so a parameter held as a counted value (an element of the kind a copy for kinds put in place, still counted in the types it copies, 16 R17) is that word, an Int. |
| `switch chosen` | 1489 | 1418 | A choice of a whole number or a truth value: the steps of every arm, then the value of the first arm whose test holds; the arms end alike (all give the value of the function, or all go on to one join with as many values). |
| `arms kept` | 1499 | 1428 | The arms of a choice computed, when none of them writes or steps the counter: every arm is computed, so a write in one would be done whichever arm the test takes. |
| `armed` | 1506 | 1435 | The arm of the default, or of the last case when there is none, and every other case with the number its test reads; Nothing when a test reads no whole number or truth value. |
| `tested arms` | 1516 | 1445 | — |
| `arm tested` | 1519 | 1448 | — |
| `test number` | 1526 | 1455 | — |
| `truth word` | 1538 | 1467 | — |
| `arm chosen` | 1545 | 1474 | Case (k, body) before the value chosen so far: its steps after those so far, then each of its values when the value tested is k, else the value so far. |
| `values chosen` | 1553 | 1482 | — |
| `value chosen` | 1556 | 1485 | — |
| `chosen` | 1562 | 1491 | a when the truth value c is 1, b when it is 0, with no jump: b xor ((a xor b) * c), three rows of the table every generator writes (ASSUMPTIONS A160). |

## Why a round its count bounds asks its conditions once, before it (16 R19)

A round with a counter that goes by one to a stop it tests has its count at the entry, so a number that moves by one has its first and its last value there, and they are its extremes. A step that can stop, or leave the word, only by such a number (the number moved by one, a place at it on an axis of a tensor that stays, its sum or difference with a word that stays) then passes in every round when its condition holds at both. `bounded rounds` asks those conditions once, as truth values that never stop, and writes the round as that entry: the bounded copy when they all hold, the round as it is (the checked copy) when one does not, so the stops and big numbers of every input are those of today (law 5). The bounded copy carries what was asked in `known` (03 §7), its one home; no step of M changes form, and the layout writes no test the facts answer. The counter is asked one away from each end of the words, so that the number moved by one either way, in any round, is a word too, with no further fact. A turn of the bounded copy (R18) asks nothing of a place its entry asked (`place asked`).
Why not the tests in every round: measured (E520), the round of the rows of AES-256 made five of them for each row beside its work. Why not a rule that a number moving by one stays a word with no ask: untrue of a number that moves toward no stop the round tests. Why two copies and not one with tests before each step: a copy with no tests is the work alone, and the copy as it is keeps every stop where it is; the cost, a second copy of such a round and of each of its versions, is said in 16 R19. Why two checks: the verifier of a function (`known faults`, lowering.md) checks that each call it makes of itself moves each known parameter by a number; who calls it is a fact of the program, so it is checked on the graph of calls (`known callers`), beside the verifier, on the program stage 8 gives: nothing else then catches a pass that calls a bounded round from a place that asked nothing. Why the entry is not opened at its calls (`calls known`): opened at two calls, its asks would be copied into each and the round would have two callers that know nothing, which the check cannot tell from a call that asked nothing; opening it saves one call for each run of the round, and costs the check. Why not a mark that says "do not open": the fact is in the data, the `known` of the function it calls.

## Why the new tensor of a map is made by its loop, and statements wait until after a run (FINDINGS E527)

The walk of a map writes the new tensor its caller made for it (`ptm new`, 16 R16). The walk is made a loop in its copy for forms, where that tensor is a parameter, so the loop writes `Into` it; once the walk is opened at its call, the new tensor, made along the region of the loop's own space, and the loop that fills it whole are in one body. 16 R16 says what that loop is: `Fresh` when the tensor written was made for the walk and nothing read it before the first round. `fresh walk` writes it so, before the runs are joined: a loop that makes its tensor joins the loops beside it. Why there and not in `round as loop`: the copy the round is made a loop in does not see its caller; the rule is the same, read where both are seen.
The walk also leaves statements between the loop that makes a tensor and the loop of its map: a count of the tensor, the region of it, and the end of that region's hold. A run of loops stopped at any statement that was not a shape asked. A statement that cannot act, or a count, now waits until after the run (`lines passed`, `can wait`) when the loop past it reads nothing it makes, writes in place nothing it reads, and a count among them is of a value the run makes or of one no loop of the run touches (`left past`): moved later, such a statement changes no value a loop reads and no hold a loop's write in place depends on. A statement that can act or stop stays, and the run ends there, as before. A row of the table of scalar operations on two numbers in words cannot act (`numbers scalar`): it gives a word and never stops, so the tests the round left on numbers it knows are not made.
Why not a rule that removes the region and its counts: it would be a rule of holders written for this shape; waiting until after the run is the general rule, and the statements stay correct where they are.

## Loops in the holders, the rounds and the identities

**Why a run whose tensors may be one block is joined and asks them apart once (06 Joining; FR-COMP-031 points 6 and 16; FINDINGS E526).** Two statements over one space are one loop. Where a tensor written in place may be the block of one the other statement reads, the loop joined would read an element before the other write lands, which the statements one after the other read after; that holds only when the two are apart. Two tensors given to a function may be one block, and the build does not know. So the run is joined and each such pair asked apart once, before the loop (`Prim Apart`: one compare of the two values, not one for each element); when one pair is one block, the loops run one after the other, as written. Both go on to one join. A block the body made is apart from every other at build time (16 R13) and asks nothing. Not taken: refusing the join, which leaves a loop for each statement in every function given two tensors; a copy of the tensor written, which costs a block and a pass where the loops as written cost nothing.

**Why a region made in a round of what every round has stands before the loop (16 R16; FINDINGS E525).** Where the function a library walk is given is opened into the round of its copy for forms, the regions that function makes of what it took around it are made in the body of the round, under its stop, not at its start. Those regions are made of parameters the round passes on as they are, and of numbers: every round makes the same region. So the walk of the round (`scalar part`) takes such a region in view, as one made at the start, and the loop makes it once, before the tests, with the regions of the start (`sc_made`). An element read at the counter is a word when its kind is a whole number, whatever type the variable of the signature held it as (`counted` for a type that is a variable). A copy for forms copied again for the kinds of its elements (16 R17) is still a copy for forms, made from the same function (`forms made from`), and both `round as loop` and `forms sent back` take it so. Not taken: opening the function before the copy is made, which the order of `open calls` does not decide (law 4); a region made of a value a round computes, which is no longer the same region, stays a round.

**Why.** A loop reads every tensor and number it is given, also a tensor it writes in place (lent to it), and keeps the tensor whose block it renews, as `Reuse` keeps its block (`loop positions`); a `Renew` marked `Sole` of a value given a holder on its path is a fault (`sole checked`). A round pays for a loop's new tensor and for a block made apart (`out cost`). A loop may stop the run (tensors of other axes, an index outside), so the identities never drop one (`cannot act`).

| Function or type | File | Line | What it does |
|---|---|---|---|
| `loop positions` | counts.ridgun | 291 | A loop reads every tensor and number it is given, also a tensor it writes in place (lent to it, FR-COMP-031 AC-31), and keeps the tensor whose block it renews (as `Reuse`). |
| `loop renewed` | counts.ridgun | 298 | The variables whose blocks the outputs of a loop renew and the build knows have one holder. |
| `renewed place` | counts.ridgun | 304 | — |
| `blocks renewed` | counts.ridgun | 1130 | The blocks a loop renews: each tensor let go just after it gives its block to the first new output of the kind it is read at that no tensor gave one yet. A loop that makes two tensors, each of the kind and sizes of one let go after it, renews both blocks, so a step that gives new names to what it computes (`a1 = a_i + b_i`, `b1 = …`) is taken as the one written in place is; one block per loop would leave the second output a new block each round. |
| `block renewed` | counts.ridgun | 1133 | One tensor let go after the loop: its block to the first output it renews, and it among the tensors that gave one; else nothing changes. |
| `renew kind` | counts.ridgun | 1109 | A tensor let go just after a loop that reads it only at the element it is at, and makes a new tensor of the kind of its elements, gives that output its block (`Renew`): the loop writes each element after it read it. The kind it is read at, when it is read so. |
| `element read` | counts.ridgun | 1119 | The kind of a read of x at the element the loop is at. |
| `renew outs` | counts.ridgun | 1140 | The first new tensor of that kind renews the block of x. |
| `renews` | counts.ridgun | 1148 | A new tensor of the sizes of the space of n axes, at the element or the whole of each index in order, of the kind of the reads of x. |
| `renewed out` | counts.ridgun | 1154 | — |
| `out marked` | holders.ridgun | 295 | An output the build knows the holders of needs no test (16 R6, R13): a block renewed that has one holder; a write in place of a tensor that has one holder is apart from every other tensor (no other variable can hold its block), so only a read of the tensor itself still makes it apart. |
| `out cost` | rounds.ridgun | 588 | What an output of a loop pays each round: a new tensor reserves a block, a block renewed when the run says it has one holder asks, a write made apart first reserves one. |

## Why a round carries its groups as lanes, why group code is laned before calls are opened, and why lanes are read back only from a tensor nothing changes (FR-COMP-047 points 5, 14; ASSUMPTIONS A186, A189; FINDINGS E501, E507)

**A round carries its groups as lanes.** The loop over the blocks of SHA-256 (`sha absorb`) handed itself the two groups `sha block` gives back: each round made them two tensors for its own call and read them back as lanes, so its line said "it makes part0(n15) in a new block each round" (FR-COMP-047 point 14: a round pays its work and no block reserved). The round is the one place where the call and the parameters are both seen, so `entry and round` decides it there (`lanes carried`): a parameter the round reads as the whole lanes of one group crosses as those lanes when every call of the round hands it a tensor the body made of lanes of that group and shares with nothing else, and no path that goes on reads it as a tensor. Each condition keeps a meaning of the program: the tensor handed was new and held by nothing else, so a tensor of the same lanes stands for it when a path that leaves the round needs one; a parameter passed on unchanged, or made otherwise, may be a tensor of the caller, whose writes the caller sees (FR-COMP-011 point 3), so it stays a tensor; a path that goes on and reads it as a tensor would make one each round. The tensor is made on each path where it is first read, or before a join whose code reads it, so the code and what jumps to it read one tensor. Not chosen: a parameter of lanes for every group (a tensor of the caller would become a copy); the tensor at the start of each round (a block each round); a pass of its own after the rounds (the rounds are where both ends are seen; a later pass would find them again).

**Why the entry asks whether two tensors are apart (16 R12, R6; FINDINGS E429).** A loop that writes a tensor in place while it reads another at places a value gives asks whether the two are one block, and makes its value first when they are. When every self call gives both back the same, the answer is the same each round: a round that asks again pays, each time, for what the entry knows (FR-COMP-047 point 14). So the entry asks once and calls the copy of the round with no guard (`ApartOf`), or the round as it is. Not chosen: the answer carried by the round as a value (a test each round, and the code that makes the value first stays in the loop); a copy also for the pairs that are one block (that program makes its value first in any case, so the copy would gain nothing).

**Group code is laned before calls are opened.** Only the loops of an operation are laned (A186: group code; the loops of other functions may take the block of a tensor read for the last time), and calls were opened first: an operation opened into a function that is none (`ctr block` into the loop of AES rows) brought its loops into a function whose loops are not laned, so `z_i + n` stayed a loop over a tensor made of lanes. Opening a call must not change the code its body gets (FR-COMP-047 point 14: the cost of a round does not depend on the way of writing), so the loops are made, joined and laned before calls are opened (`group code laned`) and again after, for the maps the opened calls and the copies bring. Not chosen: laning the loops of every function (A186 keeps them loops); a mark on each loop of where it came from (a field the line before opening already answers); never opening an operation (a call each round where the body is small).

**Lanes are read back only from a tensor nothing changes (FINDINGS E507).** The identity that reads the lanes a group was made of in place of the read of its tensor (`lanes made`) did not see a write between them: `g = group pick a [...]; g_(0) = 99; g_i + b_i` gave the lanes of the pick in an operation whose loop was laned (commit 28 on). A tensor is a value others may write through (FR-COMP-011 point 3), and a write, a call, a loop that renews it or a copy kept elsewhere may give it other elements on any path to the read, a join's code included. So each function's walk knows the variables some statement may change or share (`changed places`: each named otherwise than to read elements, lanes or the shape, or to count), and the identity holds only for a tensor none of them names; the round's handing uses the same test (`changed besides round`). Not chosen: forgetting the tensor at a write on the path (a join's code is walked apart from what jumps to it, and a call or a copy changes it too); no identity (a tensor made and read back each time a group crosses a call of an operation).

## A loop over a group made one operation on lanes (ASSUMPTIONS A186; FINDINGS E501)

**Why.** An element-wise expression whose space is the lanes of one group, `x_i = (r_i xor b_i) rotl 7`, is a loop of M over a few elements. `laned program` (middle/opt/loops) makes it one value of type `Lanes`: each step of the loop an operation on lanes (`wide statement`: a read of a tensor at the element `LanesRead`, a read by a value `LanesLooked` with its count, a row of the table `LanesEach`, a word given to every lane), the output the lanes of its last step, a tensor made of them only where the value leaves (`MadeLanes`). It runs after `once` and before the second simplification, so the identities then see the lanes read back from a tensor just made of lanes and use the lanes (`lanes made`, middle/opt/identities): no tensor between two operations on lanes. A loop longer than 64 elements, or of an element that is not a whole number, stays a loop. Not chosen: the lanes made in the lowering for each expression (the lowering would need to know which loops fuse, which the optimiser decides); a new pass of its own after the fusion of loops (the fused loop over a page is not a group, and laning it first would hide the lanes from the identities).


**Why what a walk holds is a state, not a list asked again (FR-COMP-047 point 11; FINDINGS E715).** Two walks of this stage carry things
that come and go: the groups of a row alive at each statement of a turn, and the blocks let go that wait for a value of their size. Each
was a list, and each statement went over it: to add its bytes, or to ask whether a value of the same size was still to come, which read the
rest of the run too. What a statement changes is one item, so the state holds the sum with the items (`RowAlive`), and the count of the
values still to be made with the blocks that wait (`BlocksGiven`): a statement costs the values it reads. Not chosen: a bound on how many
are looked at. It would be a limit nobody is told of, and the program past it would be built worse with no word said.

**Why a run of loops is a state and not a list of loops (06 Joining; FR-COMP-047 point 11; FINDINGS E715).** Whether a loop joins was asked
of every loop of the run before it, tensor by tensor, and the statements left until after the run were asked again for each loop: n loops
one after the other cost n times n. Each of the questions is of all the loops together (none writes this tensor elsewhere, none names it),
so the run holds the answers as sets, unions over its loops (`RunSoFar`), and a loop is asked only of the tensors it names. The rule is
the one it was. Two things came right with it: a shape is asked before the run only when no statement left until after it makes the
tensor, those left before an earlier loop too; and the pairs asked apart are each asked once.

**Why the walk that joins loops carries what the code passed reads (FINDINGS E715).** An output nothing reads after the run is left out of the loop
joined, and each run read the whole code after it to know. The walk goes from the end of the body, so it has passed that code already: it
carries the places read there (`Walked`), and each statement adds its own. A place is bound once, so a branch passed before adds no read
of a place it cannot see. A tensor is held once in a run however many loops read it (`Touch`): what is asked of it, its elements and
whether it is touched at the element, does not grow with the loops.

**Why whether a call may be opened is a fact of the function called (`open noted`; FINDINGS E715).** Each call asked again whether what it calls is
small, reading the whole of it, so n calls of a function of n statements read n times n. The functions are gone through callees
first, and a body does not change once its own calls are opened: the answer is worked out then, once, and a call finds it.

**Why one walk finds the tensors a loop makes itself (`fresh walk`, 16 R16; FINDINGS E715).** Two passes said one rule: a tensor made for a
loop that writes the whole of it, and that nothing reads before, is made by the loop. One found the zeros, the other the new tensors of a
map, and each read the code after every tensor up to its loop, one of them the rest of the function too. The rule is one, and how the
tensor was made is data (`made to fill`): the walk carries the tensors nothing has read yet, and each loop finds its own among them. A loop
whose own value is read gives the tensor as well: a write has no value but unit, which is bound after it.

**Why the size a tensor is known to have is put into each statement as the walk comes to it (`sizes carried`; FINDINGS E715).** Each `Shape`
that was gone had the whole rest of the body written again with its atom in its place, so a body of n shapes was written n times. The walk
goes down that body anyway: it carries the atoms found, and each statement is written once (`site mapped`).

**Why what is learned of a tensor is known axis by axis (FINDINGS E623).** A check asks the sizes the type writes and leaves the others (`SizesAre [Maybe MAtom]`, FR-COMP-031 point 15): `t : * n` given a tensor of a size known at run asks the number of axes only. The size not asked was written with the atom of the value `()`; the pass that learns what a check proves took it for the size of the axis, and the loop of a function opened at its call had the space `[()]`: it ran no element and the program gave a wrong value. The type now says it: a size asked or nothing, and of a tensor each axis known or not. Why not leave out of what is learned every check with a size not asked: the sizes it does ask are proved, and the axis it does not is learned later by the first loop that goes over it. Why not give the check the size it reads itself: it would be read where no loop needs it. The verifier of M refuses a loop with an index of no size, whatever its places are.

**Why a tensor keeps the sizes a loop or a check learned (FINDINGS E508).** A write in place, `a_i = e`, is a loop into `a` whose space is the sizes of `a`, read before it; the loop proves that every tensor it reads or writes at the element has those sizes (the invariant of `MLoop`), and no write changes the sizes of a tensor. `sizes carried` knew this only of the tensor a loop made, so sixteen tensors written in place 64 times read the size of their destination before every write (65 reads and 48 more tests of the form of a tensor in a round of ChaCha20, against 17 with new names) and the round in place was slower than the one that moves new names, on the encoder (377 against 343 ms on commit 33). Now the destination of a write and every tensor a loop reads take the space's atoms: at the element all of them, at axes `ks` of the space (as a write `a_i = e` and its reads are) the size of axis `ks_j` for its axis j, the order the layout steps through it in; and so does a tensor a check of sizes has passed; a later read of a size of it is that atom and a later check that it has them is gone, so the writes read each size once, as the round with new names does. The atoms are bound before the loop or the check, so they hold in all the rest of the body; a join's code gets only what was known at the join. M binds each place once, so a fact of a place cannot go stale. Not chosen: a pass after the loops that merges equal `Shape` reads (a second walk for one fact, and it would not drop the checks, which need what a loop proved); the sizes read in each back end (the layout would repeat for each target what M can say once).

## `lib/middle/opt/lending.ridgun` (153 lines)

A call that keeps its value lends it (FR-COMP-047 point 7; ASSUMPTIONS A203). A function owns a parameter when it keeps a part of it or could use its block again (middle/opt/counts, `modes of`), so that a value of one holder gives them up. What a call can give up is a fact of the call: a value its caller reads after, or itself only reads, has another holder, so nothing can be taken from it, and a function that owned it would count each of its parts at each level for nothing. Such a call runs the code of the function written with that parameter lent (`LentOf m js`), which gives a holder to what it keeps and to nothing else; a call that gives the last use of a value runs the function as it is. The calls inside a lent code are of the same rule: a part of a lent value is lent in turn, so a search that calls itself on a part moves no count. What is asked of a call: the program with the calls that read a value after them named, how its functions take their parameters, and those they keep whole. What is read after a point: the variables read there by their own name, and those with every value

| Function or type | Line | What it does |
|---|---|---|
| `LendEnv` | 32 | What is asked of a call: the program with the calls that read a value after them named, how its functions take their parameters and those they keep whole; its loops, the functions that reach each other by calls, callers of others before them, with the loop of each function; and the nodes of its parameters with, as edges, what the calls inside each loop give of one to another, and the ones a loop does not keep lent, whoever enters it. |
| `Lending` | 38 | What a loop keeps lent on every turn is a set: by the number of each function of it, the name of its code with those places lent; none for a function given nothing lent. The codes made so far, and what they ask for: the sets of each loop, the last found first; each set by the key of its places, and by the call that asks for it; the names given; the codes. |
| `LendCode` | 42 | One code being made: its function; the set it is written for, and the one a call inside its loop that keeps a value goes to; how it holds its values. |
| `Alive` | 46 | What is read after a point: the variables read there by their own name, and those with every value they are read from, which they keep alive. |
| `calls lent` | 54 | The program with each call that keeps a value lending it: first each call of a value its body reads after is named so, which no mode changes; then, loop by loop, callers first, the codes of its functions, one for each set of places it is asked to keep lent. A loop keeps a place lent when every call inside it gives that place a value lent, so the calls inside a code stay in it, and a loop has no more codes than its callers ask for, and one its own calls ask for. (A code for what each call gives, turn after turn, is one for each step a parameter takes from place to place.) |
| `program of codes` | 62 | The program of the codes a run reaches, once every loop has made its own. |
| `called numbers` | 68 | The functions a function calls, by their numbers. |
| `calls made` | 71 | The call a statement makes, with what it gives. |
| `lend env` | 77 | The loops of the program, its nodes, and what the calls inside each loop do to them. |
| `lend flow` | 89 | What the body of a function gives the places of its own loop: a value it holds makes the place lost to lending, and one read from a parameter, of the function or of a join, is as that parameter is. |
| `own places` | 97 | The parameters a function owns when nothing is lent to it. |
| `turn flow` | 100 | What a place given a value inside its loop, or a parameter of a join, rests on. |
| `turn given` | 107 | The edge or the seed a value given to a place of the loop makes. |
| `turn node` | 115 | The node of the place a call inside the loop of function k gives a value, unless the caller keeps that value or the function called only reads it. |
| `same loop` | 122 | Whether two functions reach each other by calls. |
| `loop lent` | 128 | The codes of the functions of loop c: as they are, then for each set asked for by the loops before it, whose codes are all made, and by its own calls. |
| `set made` | 133 | The codes of the functions of a loop for one set. |
| `set of turns` | 141 | The set the calls of a loop that keep a value ask for: what each of them finds lent. |
| `turns asked` | 147 | The calls of a function inside its loop that keep a value. |
| `ask found` | 150 | One such call: the function and the places kept. |
| `places left` | 156 | The nodes of the places function h owns that a call does not lend it. |
| `set asked` | 162 | The set a call of function h with places js lent asks for, asked once. |
| `set told` | 169 | The set a call asked for, when it was asked before. |
| `ask key` | 174 | The key of a function and the places asked of it. |
| `set without` | 178 | The greatest set loop c keeps lent when the nodes `left` are not: those these reach are not either. |
| `row lent` | 190 | The places a set lends of one function. |
| `lent name given` | 198 | The name of the code of function k with places js lent: the sets of a loop that lend it the same places are told apart by how many came before. |
| `set within` | 207 | Whether every place a set lends is lent by the other. |
| `row within` | 210 | Whether a code lends every place another does. |
| `code made` | 218 | A function a set lends nothing runs as it is. |
| `code written` | 226 | The code under its name, each call in it named for what it is given; the calls of the loops after this one ask for their sets. |
| `call asked` | 237 | The set a call of another loop asks for, noted. |
| `calls mapped` | 245 | A body with the name of each call of a function of the program as `f` says, given what it is given. |
| `called by` | 253 | The name a call has: inside its loop, that of the set the code is written for, or of the one the calls that keep a value ask for when it lends no less; of another loop, that of the set it asks for. |
| `name from set` | 260 | The name of a function in a set, or its own when the set lends it nothing. |
| `places given` | 268 | The places a call gives a value lent to the function it is in, or that its body keeps, where the function called would own it. |
| `lent by` | 335 | — |
| `is lent` | 274 | A counted value the function only reads: a parameter of it that is lent, or a value read from one. |
| `may lend` | 281 | Whether a call may lend at place j of a function: one that keeps it whole needs a holder of it whoever calls, and an operation with variants is one table of codes the run chooses from, all taking their parameters one way. |
| `AliveEnv` | 287 | ── The values read after a call ── One walk from the end of each path, as that of the holders (middle/opt/counts, `counted body`): a `Jump` is followed by the code of its join. |
| `alive named` | 289 | — |
| `alive body` | 292 | — |
| `alive case` | 310 | — |
| `first given` | 315 | — |
| `none alive` | 319 | — |
| `both alive` | 322 | — |
| `alive without` | 326 | Before a statement that binds q. |
| `joined alive` | 329 | — |
| `atoms alive` | 332 | — |
| `kept named` | 340 | A call with the places whose value the body keeps past it. |
| `read around` | 350 | What is read around each place of a call: at the places before it, and at those behind it with what is read after the call. One walk from each end, so a call of n places costs n: to gather the others for each place would cost n for each. |
| `atom passed` | 357 | What is read before an atom noted, then the atom read. |
| `is alive` | 362 | A value that is read after the call or at another place of it, itself or through a value read from it; or a part of a value that is itself read there, which then cannot give the part up. |
| `alive at` | 366 | Whether what is read there keeps a value, or reads the value it is a part of. |
| `whole alive` | 369 | — |

## Why a call that keeps its value lends it (FR-COMP-047 point 7; ASSUMPTIONS A203; FINDINGS E643)

A function owns a parameter so that a value of one holder can give up its parts and its block. Only the caller knows whether the value it gives has one holder left: it reads the value after the call, or it does not. So the way a parameter is taken is a fact of the call, held in the name the call has. `LentOf m js` is the code of m with the parameters js lent.

The line is: `wholly kept` finds the parameters a function keeps whole, for which a second code would save nothing; `alive named` walks each body from the end of its paths and names each call given a value read after it; `modes of` reads the modes of that program, where a parameter its name says is lent is no node of the graph; `program of codes` makes, loop by loop and callers first, each code a run reaches, and in each the calls name the code of the set they ask for. The modes are then read once more, from the program made, and stay with it (`mp_modes`): the verifier reads them there. It read them again from the code up to 1.1.68.171, and that cannot be right for every place: a parameter is owned because a part of it is kept, and once the part has been given up the code no longer says so.

A parameter of a join is lent or owned as a parameter of a function is, and is found by the same walk (E649). Each has two questions of its own: whether a way in gives it a value the function holds, and whether a place after it wants the value whole. It is owned when both are so. A way that gives a value lent to a parameter that is owned gives it a holder; when no way gives one held, the parameter is lent, and the choice of one of two lent values costs no count. Not chosen: every parameter of a join owned, as it was, which counts at each step of a walk that picks its next part by a function; nor lent when one way is, which would lose the holder of the other.

**Why what is lent is a fact of a loop of calls (`loop lent`; ASSUMPTIONS A216; FINDINGS E753).** Functions that reach each other by calls are one loop. Where a loop moves its parameters from place to place, the places given a lent value change at each turn. A code for the places of each turn is one code for each step a parameter takes: n parameters made n codes of n places, all but the last run once. A loop keeps a place lent when every call inside it gives that place a value lent, so the calls inside a code stay in that code. A loop then has one code for each set its callers ask for, and one for the calls of its own that keep a value. Not chosen: a bound on the number of codes, which is a silent limit; one code for all the callers, because the caller that gives the last use of a value would lose its blocks.

A code with a parameter lent does the work of the owned one less the counts: the value it is lent has another holder while it runs, so the owned code could not take a part or the block of it either.

**Why what is given up, taken or carried stands by its number (FR-COMP-047 points 1 and 6; FINDINGS E715, E719).** Five questions of stage 8 were asked by walking a list for each item of another: which of the places given a holder is a part of the value let go (`unpacked`), which parts of a value a run outlives (`parts outliving`), which way of a join tests a constructor (`way tested`), which group of lanes a parameter of a round carries (`carried by`) and which form a copy fixes for a parameter (`form params`). Each cost the product of the two. The number is there in every one of them: the block a part is of, the place of a part in its block, the constructor a way tests, the place of a parameter. So each is a table made once by one walk, and the question is one search. A set that is kept in order and searched by halves was not chosen, because the maps of `common/map` are that already.

**Why the joins whose code reads a tensor are found by one walk (`codes reading`; FINDINGS E719).** A tensor carried as lanes is laid again before a join whose code reads it. The question was put to the code of each join apart, so joins one inside the other read the innermost code once for each join around it. The walk now answers for a body and for every join in it at once.
