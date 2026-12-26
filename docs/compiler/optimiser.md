# middle/opt: function reference

Stage 8 (design 06, 13, 16): M to M, for a target. The graph of calls, the opening of calls under a bound of size, the copies of a function for the functions it is given, the versions of a round that calls an operation (16 R18), the identities, the rounds that read a part once, and the counts of holders (16 R1 to R14): every holder added and let go is written in M, once. `compose` is the wiring.

## `lib/middle/opt/callgraph.ridgun` (450 lines)

| Function or type | Line | What it does |
|---|---|---|
| `callees` | 23 | The names a body calls, makes a function value of, or gives back as its code: every function of the program it can reach in one step. |
| `call numbers` | 28 | By the number of each function, those of the functions it names. It says who names a function, and nothing of what one can reach: a value applied and a variant the run chooses are named by nobody. That is asked of `call edges`. |
| `named here` | 31 | The names the first form of a body calls or makes a function value of. |
| `rhs names` | 43 | The name a right side calls or makes a closure of, when it does. |
| `call edges` | 155 | The numbers each function reaches in one step, for the graph of calls: the functions it calls; its variants for one group, since the run may choose any of them in its place (a variant of several groups is opened by a turn and reached by nothing: `variants called`); and, for each application of a value it makes, every function whose value the program makes and that the application gives all its arguments, since the value applied may be any of them. A recursion that goes through a value held in data is so a cycle of the graph like any other. |
| `applied of` | 160 | The numbers of arguments function k applies values of. |
| `CallNode` | 164 | A node of the graph of calls: a function by its number, or the values of so many arguments. |
| `node key` | 167 | The number of a node in a table of nodes: the one place that makes one. |
| `CallNodes` | 176 | What the edges are read from: the rows of the functions, and the values made. There is a node for each number of arguments, which stands for any value the program makes that takes so many and has an edge to each function whose value it is. So a applications of values and v values made are a + v edges, not a times v. |
| `values built` | 179 | The values some functions make, by their numbers of arguments. |
| `nodes among` | 183 | The nodes of the graph among the functions of some rows and the values built of them. |
| `named edges` | 187 | What function k names: the functions it calls, those whose values it makes, its variants for one group. |
| `names of row` | 192 | The functions a row names: those it calls and those whose values it makes. |
| `functions among` | 196 | The functions among some nodes. |
| `node function` | 199 | The function a node is; none for a node of values. |
| `closures here` | 204 | — |
| `applied widths` | 216 | The number of arguments each application of a value of a piece gives. |
| `processor variants` | 229 | The variants for processors of a function: the run chooses among them at start (FR-COMP-034). |
| `variants from` | 254 | The numbers of the variants for processors of a symbol, in the order written, found by one key, whatever their place, processor and width. Up to R18 they were counted from variant 0 up to the first the program lacked; once stage 8 leaves out the variants a target does not run (`variants run`), a variant for another processor written first left that count empty, and the operation was opened as a plain function. |
| `variant of sym` | 260 | A function of the program, with its place in the order written, when it is a variant of s. |
| `variant groups` | 266 | The groups a variant takes at once, its `by`; one for any other function. |
| `variants called` | 274 | The variants a call of m may run, in their order: those for one group, among which the start chooses (FR-COMP-034 point 4). A variant of several groups is opened by a turn of that many rows (`wide turns`), never called. One home for the rule, read by the edges of the graph of calls and by the choice of a version: up to commit 43 the edges took every variant, so the choice at start listed the variant `by 4` among those a plain call may run (FINDINGS E500). |
| `variant taken` | 279 | The function a call of m runs in code written for a set of features (FR-COMP-034 point 4, 16 R18): the first variant of m a call may run (`variants called`) that the set holds, else m. |
| `variant fns` | 285 | The variants of a function, in their order. |
| `variant needs` | 292 | What a variant needs of the processor: `instruction needs` of the instructions of its processor it names, each as it runs, on as many groups at once as the variant takes (`lane instruction`, `instruction at`: a variant `by g` keeps its body for one group, and the turn of g rows opens it for g, so it needs the form of each instruction for g groups); a function that is no variant gives none. |
| `lane instruction` | 323 | The instruction of a processor a statement of M names, if it names one. |
| `forms widened` | 301 | The sets of the wider forms of the instructions a variant of one group names: for each number of groups a form has, widest first, the needs of the variant with each instruction in that form where it has one (16 R18, the sets; FINDINGS E500). |
| `variant row` | 312 | The row of the registry, with its forms, of an instruction a statement of a variant names. |
| `form taken` | 318 | An instruction with the needs of its form for k groups, when it has one. |
| `body replaced` | 329 | The program with the body of function k replaced. |
| `call parts` | 335 | The components of the graph of calls among the functions of some rows, those called first, by the values built of them (`values built`). |
| `call nodes` | 341 | The nodes of the graph of calls of a program, with what their edges are read from. |
| `call rings` | 347 | The rings of the graph of calls, those called first: a node can reach itself and the others of its ring, and those of rings before it. |
| `CallPart` | 352 | A part of the graph of calls: its functions, and whether a run can come back to them: the part has more than one node, a function and the node of the values it applies among them, or its one node an edge to itself. |
| `call part` | 354 | One part of the graph, with whether a run can come back to it. |
| `turning roots` | 358 | The roots of a program that are among some names, or on a cycle of the graph of calls. |
| `reached program` | 374 | The program with only the functions its roots reach (06, `reach`), for who reads it (`ReadBy`): the order of the rest is kept. |
| `root numbers` | 379 | The roots of the program, by their numbers. |
| `reached numbers` | 383 | The functions the roots reach, by the rows of the graph. |
| `passes read` | 389 | What a pass still to come reads by name of the function a node is. |
| type `ReadBy` | 370 | Who reads the functions kept: the run, which goes where a call goes; or the passes still to come, which also read by name every variant of an operation and the function a copy was made from. |
| `pass edges` | 392 | What a pass reads of function k and no call names: the variants of the operation, and the functions the copy was made from. |
| `forms made from` | 399 | The function a copy for the forms of its regions was made from: of a copy for forms, its function; of a copy of one for the kinds of its elements, made after it (16 R17), the same. |
| `forms removed` | 407 | The function a copy for forms was made from, with the kinds of a copy for kinds made of it kept, and the forms: each parameter of that function, by its number, with the ways of the axes of its region. |
| `formers read` | 416 | The functions a copy named m was made from that a pass still to come reads. |
| `named parts` | 424 | The graph by which a function gets a copy for the function value it is given (16 R7): what each function names, and nothing for the values it applies. A parameter applied is the value a caller gave: in the copy for that value the application is a call by name, and the next round, whose graph is made again, has its edge. An edge from the place that applies it to every value of so many arguments joined functions that have nothing to do with each other. `calls opened` asks the whole graph (`call parts`): it opens what it finds, at once. |
| `copied from` | 428 | The functions a copy was made from: its name with each one of its layers taken off. |
| `layers off` | 453 | The function a layer was put on, and that layer on each function it was itself made from. |
| `is unmet` | 458 | Whether m is the round a loop goes on in when its tests do not hold (`UnmetOf`), or a copy of it: the function under each of its layers is the first it was copied from. |
| `names given` | 74 | A body with a function on each name `callees` finds in it. |
| `rhs named` | 80 | A right side with a function on the name it calls or holds. |
| `FnNames` | 90 | What the graph asks of the body of a function, read once for as long as the body stays as it is: the functions it calls by name; those whose values it makes, each with the number of arguments the value takes (the parameters of the function less the values it took); how many arguments each value it applies is given; the size of the body; and whether it calls a function that knows what its entry asked (16 R19). |
| `names in` | 92 | The row of a function: what its body names, applies and weighs. |
| `rows of names` | 99 | The rows of every function, by its number. |
| `calls here` | 103 | The functions a body calls by name. |
| `asked alone` | 119 | The functions that know what their entry asked (16 R19, R21) and that only one call comes to, by an entry that does nothing else in the program: it knows nothing itself, names no other function and calls no value. Such an entry has no call under which its frame would hold the slots of the other for nothing. A last call of itself is a round of it, and no other call that comes to it. No row of functions is made one: one that knows is no entry. |
| `named times` | 129 | How many times a table says a function is named. |
| `self tail at` | 133 | Whether a statement is a last call of function n, asked of its own body. |
| `made width` | 144 | The function whose value a body makes, with the number of arguments the value still takes. |
| `is reached` | 463 | Whether the function is in the set of numbers kept. |
| `code named` | 470 | The function whose code a name runs: that of a call that keeps its values is the code of the function itself, with those values lent. |
| `program by names` | 478 | The functions a run reaches from the roots, each with the code `code` gives for its name: those of the program in the order they were written, then the copies `code` made, as they are met. A name it gives no code for is left to the verifier. It ends when the names `code` writes are finite. |
| `names walked` | 485 | — |
| `calls mapped` | 494 | A body with the name of each call of a function of the program as `f` says, given what it is given. |
| `takes key`, `take key` | 175 | The number of how a row takes its operands. |
| `known callers` | 504 | A function that knows what its entry asked (16 R19) is called only by functions that know the same (itself, its one-row copy) and by one other, its entry: a fact of the program, read from its calls, so that a pass calling a bounded round from a place that asked nothing is refused. `told`: the callers of every such function that know something else (`callers otherwise`). `told`: the callers of every such function that know something else (`callers otherwise`). `told`: the callers of every such function that know something else (`callers otherwise`). `told`: the callers of every such function that know something else (`callers otherwise`). `told`: the callers of every such function that know something else (`callers otherwise`). `told`: the callers of every such function that know something else (`callers otherwise`). `told`: the callers of every such function that know something else (`callers otherwise`). `told`: the callers of every such function that know something else (`callers otherwise`). `told`: the callers of every such function that know something else (`callers otherwise`). `told`: the callers of every such function that know something else (`callers otherwise`). `told`: the callers of every such function that know something else (`callers otherwise`). `told`: the callers of every such function that know something else (`callers otherwise`). `told`: the callers of every such function that know something else (`callers otherwise`). `told`: the callers of every such function that know something else (`callers otherwise`). `told`: the callers of every such function that know something else (`callers otherwise`). `told`: the callers of every such function that know something else (`callers otherwise`). `told`: the callers of every such function that know something else (`callers otherwise`). Run beside the verifier of M on the program stage 8 gives (`optimised faults`). |
| `callers otherwise` | 511 | Each function that knows what its entry asked with each function that calls it and knows something else, read once from the calls of the program and found by the name of the one called. |
| `caller otherwise` | 514 | One call more, noted when the function called knows what its entry asked and the one that calls it knows something else. |
| `callers asked otherwise` | 519 | The fault when more than one function that knows otherwise calls it. |
| `calls known` | 526 | Whether a function calls one that knows what its entry asked: it is then that entry, and `inline` does not open it at its calls. |
| `named knows` | 529 | Whether the function of a name knows something. |

## `lib/middle/opt/compose.ridgun` (143 lines)

| Function or type | Line | What it does |
|---|---|---|
| `optimise` | 59 | The optimiser of M for a target: the variants the target never runs left out first (`variants run`, 16 R18), so no rewrite reads them; the loops made, joined and laned (`group code laned`), calls opened, identities applied, copies made and the versions of the rounds that call an operation until stable, the loops made, joined and laned again, writes in place guarded, rounds made, the unreached functions dropped, then every value given its holders. |
| `group code laned` | 65 | The maps of scalar steps made loops (the closure it no longer reads would stand between two loops and keep them apart), the loops of one space joined, those of an operation laned, then the identities, in each function that has a loop (`worked loops`); before calls are opened and again after. |
| `worked loops` | 71 | The tensors made for a loop made by it, the loops of one space joined, each value of a loop made once, those of an operation laned, and then the identities. All of these read a function its identities were applied to, which is what the passes before leave; so one with no loop is what it was. |
| `has loops` | 76 | — |
| `loop here` | 79 | — |
| `open calls` | 94 | All calls opened (`open all`), then `versions given`, `bounded rounds` and `wide turns` once each, then all calls opened again (16 §2: `open all -> versions -> bounded rounds -> wide turns -> open all`). The first `open all` makes every `Loop` it can, and the calls of operations stay (the run chooses their code), so no round is bounded that a later pass would make a `Loop`, and a turn reads the calls of its operations before anything opens them; the second opens what the versions and turns left as calls. Two limits, declared: a round the second `open all` makes is not bounded and takes no turn (it keeps its tests); a round that could be a `Loop` only once its operations are opened is never one: its versions stay rounds, bounded and turned where they can be. |
| `owned program` | 108 | Every function with its holders: the parts of each value read before one of them is given to a function that may change it, as the modes of the program say, so that the value can give them up there; each call that keeps a value lending it; the lists held once at their last use given up to the functions that go over them (`program taking`, 16 R21); then the modes of the parameters read from the whole program, the holders by them, and the values the build knows to have one holder (16 R13). The modes stay with the program: the code is written by them, and the verifier reads it by them. Which functions take the items of a list is answered twice: first for the modes (`lists owned`), as a call gives a list up only to one that owns it, then where the code is written (`program taking`), once the reads are settled and the calls that keep a value lend it. The second decides the code. A list only the first names is owned by a function that reads its items as before and lets it go; one only the second names is lent by its callers, and the copy finds that it has another holder and reads it. Both are right and take nothing, so the program keeps the first (`cpm_owned`), the names of its copies say the second, and the dump of stage 8 prints both. The modes stay with the program: the code is written by them, and the verifier reads it by them. |
| `rooms owned` | 121 | The parameters function f of p is to own though it keeps nothing of them: those whose block a value it makes could have, and the lists it goes over, by the numbers of the functions. |
| `entry roots` | 125 | The names a run of the entry starts from: its `main`, or, for a library, every exported function. |
| `main of` | 131 | The `main` of the file the build starts at, when it has one. |
| `file roots` | 138 | Every function the root module of the file declares, as roots: `ridgunc steps` tells each one (E409). |
| `written in` | 143 | A row of a function of the root module, as a root. |
| `exported roots` | 148 | The names of the exported functions of a library, the roots of its run. |
| `export of row` | 151 | The name of a row's function when it is a function marked as exported, else none. |
| `optimised faults` | 162 | What the verifiers of M find in the program stage 8 gives: the form of every function, a comparison left undecided, how it holds each real, who calls a function that knows what its entry asked, the items of each list a function owns, and the holders of every value on every path, by the modes `own` decided (`mp_modes`). They are not worked out again from the code: why a parameter is owned (a part kept, a block a later value could hold) is no longer in it once its parts are given up, so a second reading could only guess; and one table read for the function that calls and the one called finds each place where the code of either does not do what was decided. |

## `lib/middle/opt/counts.ridgun` (1855 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `Holding` | 33 | How a variable holds its value: it is one holder of a counted value (`Owning`: it gives the value away or lets it go), it reads a value something else holds (`Lent`: a parameter the caller keeps, a parameter of a join every jump gives such a value, a part that cannot change read from its value), or the value has no count (a word, a value written in the program). |
| type `VarFacts` | 41 | What is known of the variables of a function before any count: the type of each, the value each is read from (a part that cannot change, the same value under another name), the position of each parameter (those of the function from 0, `vf_count` of them, then those of its joins, `vf_ways` of them, in the order of its text), the variables whose value is written in the program, the block each part read from a block lies in, the parts an `Unpack` gives (each borrows from its value until the `Unpack`, and holds its own after), and the position of the first parameter of each join. |
| type `VarEntry` | 46 | — |
| type `BlockPart` | 44 | A part read from a block: the value it was read from, the shape of that block, and its number. |
| type `Origin` | 51 | Where the value of a right side comes from: read from a variable with no count of its own, an atom of the program, or a value the operation makes, with one holder. A part that can change is read with a holder of its own (FR-COMP-037). |
| `part origin` | 55 | A part of a constructor or a tuple lies in the block of its value, with that block's shape (`BlockPart`), which may give it up (`Unpack`); the first element of a list lies in its vector, read through it. |
| `part of value` | 67 | The part a right side reads that its value may give up at its last use: one in the block of a constructor or a tuple; of a list, its first item and its rest. |
| `origin of` | 74 | Where the value of a right side comes from: read from a variable, an atom of the program, a part that can change, or a new value with one holder. |
| `var facts` | 107 | What is known of the variables of a function before any count: their types, what each is read from, the position of each parameter and the variables written in the program. |
| `params known` | 112 | The facts with the type and the position of each parameter entered. |
| `site entries` | 116 | The facts the first form of a body gives: the type of a variable it defines and where its value is read from. |
| `place entries` | 129 | The type and the origin of the place a statement binds. `Unread` binds no variable: a statement done for what it does (a count, an `Unpack`) has no fact, so the facts hold one entry for each variable, not one for each such statement. |
| `origin entries` | 135 | A counted value read from another is held through it; a word read is a copy, tied to nothing. |
| `given entries` | 148 | The parts an `Unpack` gives are values of their own after it, each with its holder: `source of` and `part block of` no longer find the value they were read from; the verifier still finds it, as they borrow from it before the `Unpack`. |
| `typed entry` | 176 | The entry that gives a place its type. |
| `entry known` | 179 | The facts with one entry added to them. |
| `join position` | 191 | The position of parameter j of a join. |
| `is counted` | 197 | Whether a variable holds a counted value that is not written in the program. |
| `place holds` | 203 | The one reading of the type of a place: whether it is one that `asks` takes. A place no statement and no parameter binds has none: `verify m` says it where it is read, an internal error of the stage, so what is answered here then builds nothing. |
| `source of` | 221 | The value a variable is read from, and the block a part lies in: none for a part an `Unpack` gives, which holds its own value after it. |
| `part block of` | 226 | — |
| `holding of` | 209 | How a variable holds its value, given how the function takes its parameters. |
| `root place` | 232 | The variable a variable is read from at the end of its chain: itself when it is read from none. |
| `with sources` | 238 | A variable and every variable it is read from: a value read from another keeps that one alive. |
| `uses of` | 245 | The places a list of atoms keeps alive: each variable and everything it is read from, added to a set. |
| `atom uses` | 248 | The places one atom keeps alive, added to a set. |
| type `Position` | 262 | ── What each place of an operation does with its value ── It keeps the value (`Kept`: a value made of it, a function value, the result), an entry of the runtime takes it and may change it in place (`EntryTakes`), it gives it to parameter j of a function of the program, which keeps it or reads it as its mode says (`ByMode`), or to parameter j of a join, the same (`ToJoin`), the runtime keeps a holder of its own while the code keeps the one it has (`RuntimeKeeps`: an operand a row hands to another thread, `handed by`; the queue holds it until the other side takes it), it reads the rest of the list, which the list becomes when nothing reads it after (`GivesRest`), it is read before the operation runs, where the holder its entry takes is made (`LentFirst`), or it only reads it (a row of the registry, a part read, a test). |
| `rhs positions` | 264 | What a right side does with each atom it is given: keeps it, gives it to a parameter of a function of the program, or only reads it. |
| `position by` | 304 | What the code does with an operand taken in way t. |
| `stored position` | 308 | What a tensor keeps of a value written into it or made with it (`element take`). |
| `made positions` | 314 | The places of a tensor made: its items, the value it is filled with and the list it is made of are stored (`stored position`); the sizes are read; a tensor given other axes is taken, whatever it holds. |
| `loop renewed` | 333 | The variables whose blocks the outputs of a loop renew. |
| `sole renewed` | 336 | Those of them the build knows have one holder (`Renew Sole`): the ones the verifier of the holders checks (E422). |
| `renewed place` | 339 | The variable an output renews, when its holders pass the test given. |
| `end positions` | 345 | What the last operation of a path does with each atom it is given. |
| `numbered positions` | 357 | The atoms of a call to a function of the program, each paired with its parameter number. |
| `row positions` | 365 | An operand a row reuses is taken by its entry; one it hands to another thread is kept by the runtime with a holder of its own (`operand position`); the others, and the operands of the rest after its parameters, are read (16 R3). A lent operand is read by the code: the call makes the holder its entry takes. |
| `operand position` | 373 | An operand the entry takes; else one what it writes holds, as a value made holds its parts (`OperandStored`); else one the row hands to another thread, of which the runtime keeps a holder of its own (16 R13: the build knows it has more than one holder after the call); else one the row reads. |
| `row handed` | 384 | The places of the operands registry row k hands to another thread, read from the row (`handed by`). A row the registry lacks is refused by the verifier of M after this stage (`row unknown`), so no code is made of it; until then every operand is taken as handed, the reading that lets no holder go (never none, which would let a value another thread holds be reused). |
| `lent row` | 1046 | One more holder for each place that keeps a value, but the one each moved value moves at. A row call given a value the code keeps lends it to its entry: the holder the entry takes is made where the entry is called, so a row done on the words gives nothing (`OperandLent`); the other holders added are made before the operation. |
| `lent take` | 1087 | How one operand is taken, and the holders still to add: one given that the code keeps is lent. |
| `lent takes` | 1093 | How the operands of a row are taken, in order, and the holders still to add. |
| `read only` | 389 | The atoms marked as only read. |
| `kept all` | 392 | The atoms marked as kept. |
| `position atom` | 395 | The atom of a pair of atom and position. |
| `position taken` | 398 | — |
| type `Modes` | 404 | By the number of each function, for each of its parameters, then of those of its joins: whether it is owned. |
| `modes table` | 406 | — |
| `lent params` | 410 | The parameters a function reads for every call of it, by its name: those its callers keep. The items it takes are its own, whoever holds the list. |
| type `ModeFlow` | 439 | The parameters of the program are the nodes of a graph; an edge says "when the first is owned, so is the second", and the owned parameters are those its seeds reach. Seeds: a parameter the body gives away itself (returns it, puts it in a value or a function value, gives it to a function value); one whose block a value made after its last use could hold (`rooms of`), so that a function that builds a tree from a tree uses its blocks again; every parameter of a function reached as a value, of a root, of a lambda; the parameter of a callee that a call in the last place gives a value the caller owns (R2). Edges: from a callee's parameter to the caller's parameter given to it itself (the caller then moves it), and from a caller's parameter to the callee's parameter a call in the last place gives it or a part of it (R2: nothing can let it go after that call). So the modes are one walk of the graph, each node and each edge once, whatever the order of the calls. A parameter its name says is lent (`lent params`) is no node of it: no call gives it a value to keep. A parameter of a join is two nodes. One is held (`held node`): the join lets its value go, so every jump gives it a holder. It is so when some jump gives it a value the function owns, or one read from it (`way flow`): a parameter owned, a parameter of a join held, a value made. When every jump gives a value something outlives the join for, the join only reads it, and gives a holder to what it keeps (16 R20). The other is asked for (`wanted node`): the code of the join keeps it, a part of it, or could use its block, which it can do only when the parameters its value is read from are owned, so they are. For a parameter of the function the two are one node. With the seeds and the edges, the next free node and, by the number of each function with joins, its first node of their parameters and how many they are. |
| `Nodes` | 442 | The nodes of a function: the first of its parameters, and the first of those of its joins. |
| `held node` | 444 | — |
| `wanted node` | 449 | — |
| `nodes begun` | 455 | The nodes of a function, those of its joins the next free ones. |
| `flow begun` | 461 | — |
| `FnNodes` | 466 | A function of the program, its number and the first node of its parameters. A walk of the functions is given these, so no function is asked for by a number that may have no node. |
| type `Started` | 470 | The functions with their nodes, in the order of their numbers; the first node of each by the key of its name, for a call, which has only the name (`param node`); and the next free node. |
| `modes of` | 472 | For each function of the program, whether each parameter is owned, found by one walk of a graph of parameters from the seeds that keep them. |
| `first nodes` | 481 | The first node of each function, by its number and name. |
| `nodes met` | 487 | What the seeds reach, but the nodes left out and what is reached through them alone. |
| `lent nodes` | 492 | — |
| `KeptWhole` | 500 | Those it gives itself to a place that keeps them (a value, its result, an entry that takes them), or to a parameter kept whole of a function it calls or of a join of it: on such a path it needs a holder of its own, whoever calls it. Every other owned parameter is owned for its parts or its block, which only a value of one holder can give up. |
| `wholly kept` | 502 | — |
| `whole flow` | 508 | — |
| `is kept whole` | 514 | — |
| `started` | 519 | The numbering of the parameters with function k added: its first node and the next free one. |
| `modes at` | 523 | The modes of a function: those of its parameters, then those of the parameters of its joins. |
| `reached as values` | 533 | The functions something else than a call of the program reaches: the roots, and those a body makes a value of. |
| `valued names` | 537 | The functions a body makes a function value of, and every lambda: each is reached as a value. |
| `value names` | 540 | The name a form makes a function value of, if it does. |
| `mode flow` | 551 | Adds to the flow the seeds and the edges that one function gives, every parameter being a seed when the function is reached as a value. |
| `site flow` | 561 | Adds to the flow what one form of a body does with its atoms: seeds for parameters it keeps, edges for those it gives to a function of the program. |
| `way flow` | 568 | A value given to a join: its parameter is held when the function owns the value, or the one it is read from. |
| `ways held` | 578 | The modes of the parameters of a function and of its joins, given which of its own it owns. |
| `site positions` | 586 | What one statement does with each atom it is given. |
| `given flow` | 594 | What a place asks of the parameter it is given (`asked param`; none when it is given something else). A place that keeps it, or takes it to change it, is a seed; a parameter of a function of the program or of a join, an edge from that parameter to it. |
| `asked param` | 613 | The parameter, of the function or of a join, that a place given `a` asks something of: `a` itself, or the one the counted part `a` is read from (FR-COMP-047 point 7: a parameter the callee keeps a part of is not borrowed). Owned, the parameter gives its parts up (`Unpack`, 16 R4) and the part moves with its one holder, so a list in a field of a value has one holder when it grows, in the body or in a function it is given to (FR-COMP-047 points 2 and 3); lent, the part would get one more holder, or be copied at the change itself. |
| `asked flow` | 621 | What the code of a join asks of its parameter j, it asks of the parameter i its value is or is read from. |
| `Roomy` | 633 | The parameters a body takes apart by a constructor of n parts (a case on it, a part read of it) and does not read again when, in the same run, it makes a constructor of n parts: owned, the parameter gives that value its block (step 5); lent, the value is a new block at every call while the caller lets the old one go. The parts read of it later in the run do not count as reads: they are read first (`reads first`). The places a body reads are given with it, from the end of each path, those of a join it jumps to among them, so no body is read again for each body around it. |
| `rooms of` | 635 | The numbers of the parameters of a function whose block a later value of it could hold. |
| `roomy of` | 640 | What a body reads, and the parameters it takes apart whose block a value it makes later could hold: its run gone over from its end. |
| `size read` | 647 | The parameters taken apart so far, by the number of their parts. |
| `param sized` | 652 | A parameter taken apart as n parts, among those of n parts; a place that is no parameter is none. |
| `case sized` | 657 | What a case on a constructor says of the place it asks, by the number of its parts. |
| `room made` | 661 | The same with one value of the run more: a constructor made of n parts could hold the block of a parameter taken apart by n parts that nothing reads after. |
| `roomy kids` | 671 | The same for what ends a run: a join, the branches of a case, a jump, a value given back. |
| `last flow` | 689 | A call in the last place: its callee's parameter is owned when it is given a value the caller owns (R2), so an edge from the caller's parameter it is read from; and, given the parameter itself, the edge back as for any call. |
| `direct param` | 698 | The position of a counted parameter, of the function or of a join, given as it is, not a part of it. |
| `param node` | 706 | The node of parameter j of the function of a name, if the program has it. |
| `first node` | 713 | The first node of the function a name calls: a name of `LentOf` whose code is not made yet (`calls lent` names each call before it makes the versions) is that of the function it lends to. |
| `node named` | 718 | The node of the function of a name, when the walk made one. |
| `seed added` | 723 | — |
| `edge added` | 726 | The flow with an edge added. |
| `param owned` | 731 | Whether parameter j of a function is owned, by the numbers its functions have in the program. A name the program does not have is reached as a value: it keeps everything. |
| `mode at` | 740 | The one reading of a mode: place j of the modes of a function (`modes of` gives every function of the program a mode for each of its parameters and of those of its joins). A place past them is a call with more arguments than the function takes: `mode faults` says it, an internal error of the stage, so what is read here then builds nothing. |
| `mode faults` | 746 | Every place of a call of a function of the program for which the function has no mode. |
| `mode missing` | 749 | The fault of a call that gives a parameter the function called does not have. |
| `mode places` | 755 | The pairs of function name and parameter number that the calls of a body give a value to. |
| `modes here` | 760 | The places of one form whose mode it reads: the operands of its right side, those of a call that ends the body. |
| `by modes` | 770 | The pairs of function name and parameter number among a list of positions. |
| `mode of place` | 773 | The pair of function name and parameter number of a position, when it is one given to a function of the program. |
| `fn modes` | 783 | The modes of the parameters of the function of a name, none if there is none. |
| type `CountEnv` | 796 | ── Where a value gets a holder and where it loses one (06 own steps 3 and 4) ── One walk from the end of each path to its start gives the variables used after each point. A variable that is a holder and is not used after a point is let go there, unless the point gave it to a place that keeps it: that is its move. A value given to a place that keeps it while it is used after, or read from another, gets one more holder first. A `Jump` is followed by the code of its join, so the variables its join uses are used after it; `Join` code holds no loop, so one walk is exact. The walk keeps the variables that are holders and no other (`owned uses`): nothing is let go for the rest, and at each choice what one way uses and another does not is asked. The walk keeps the variables that are holders and no other (`owned uses`): nothing is let go for the rest, and at each choice what one way uses and another does not is asked. The walk keeps the variables that are holders and no other (`owned uses`): nothing is let go for the rest, and at each choice what one way uses and another does not is asked. The walk keeps the variables that are holders and no other (`owned uses`): nothing is let go for the rest, and at each choice what one way uses and another does not is asked. The walk keeps the variables that are holders and no other (`owned uses`): nothing is let go for the rest, and at each choice what one way uses and another does not is asked. |
| `counted function` | 798 | — |
| `places apart` | 819 | The body with each place bound by one right side: a second right side takes a new name on its path (FINDINGS E589). |
| `named apart` | 824 | The walk of it: the names taken above on the path, the names made so far in the function. |
| `case apart` | 841 | One case of a choice in that walk. |
| `other apart` | 846 | The other case of a choice in that walk. |
| `name bound` | 854 | The name a place takes where a right side binds it: its own the first time, the one an equal right side took, else a new one. |
| `name noted` | 865 | A place with another name, noted for the code below it. |
| `holder kind` | 870 | How a variable holds its value, in the environment of the function being counted. |
| `keeps value` | 873 | Whether a position keeps the value it is given, as a parameter of a function of the program does by its mode. |
| `counted body` | 903 | The body with its holders counted, with the set of places used from its start. |
| `counted let` | 913 | — |
| `owned uses` | 925 | The holders an operation uses: the values it is given, and those they are read from. |
| `ahead of` | 928 | What reads these places and goes to no join. |
| `counted end` | 937 | The last operation of a path: what it is given gets its holders first, then what dies here is let go, then it runs. A call of the runtime in the last place only reads what it is given, so a value it reads that dies there is let go after it: the call is made, its value bound, the value let go, and its result returned. (A function of the program called in the last place keeps what the caller owns, R2, and stays the last act.) |
| `end let go` | 946 | The last operation of a path with the values that die there let go; a call of the runtime has its value bound, the values let go, and the value returned. |
| `counted switch` | 953 | A choice: a holder it or another arm uses and an arm does not is let go first in that arm. |
| `counted case` | 964 | A case of a choice with its holders counted, and the places used from its start. |
| `other counted` | 969 | The default of a choice with its holders counted, with the places it uses, as a list of zero or one result. |
| `case live` | 975 | The places used by a counted case. |
| `body live` | 978 | The places used by a counted body. |
| `case dying` | 981 | A case with the values used before the choice but not in it let go at its start. |
| `other dying` | 986 | The default of a choice with the values used before the choice but not in it let go at its start, when there is a default. |
| `counted join` | 994 | A join: its parameters held are holders; one its code does not use is let go first there. What its code uses, but its parameters, is used after every jump to it. |
| `kept vars` | 1004 | The counted variables given to places that keep them, once for each place. |
| `kept var` | 1007 | The variable given to a place that keeps it, when it is a holder or a borrower of a counted value. |
| `given moved` | 1017 | The holders given to a place that keeps them and not used after: each moves at one of its places.; a set of places. Why a set: an operation of n places (a list of n values written out) asked each place in a list of the others, n squared for one statement (FINDINGS E475, the wide tree: the counts of a list of 2 000 and 4 000 pairs 210 and 785 ms). |
| `moved once` | 1020 | Adds a holder to the moved ones when it is owned, not used after and not clashing; the set keeps each once. |
| `holders added` | 1101 | One more holder for each place that keeps a value, but the one each moved value moves at. One walk of the places kept with the set of the moved ones still to meet: the first place of each moved value is passed over. |
| `holder once` | 1105 | A place kept is one more holder, but the first time a value that moves is kept: it moves there, and leaves the set. |
| `without once` | 1110 | The list without its first occurrence of a place. |
| `dies here` | 1116 | Whether an owned value is not used after a point and is not moved there (a set). |
| `decs before` | 1119 | The body with a count taken off each of the places before it. |
| `incs before` | 1122 | The body with a count added to each of the places before it. |
| `parts taken` | 1131 | Parts read from a value that cannot change, each given one more holder just before an operation, and the value let go just after it: when the operation reads nothing else of that value, the value gives its parts up before the operation in one step (`Unpack`). With one holder its block is free and the parts move out; with more, the parts get one more holder each and the value one less. |
| `inc run` | 1139 | The variables given one more holder in a row, and what follows them. |
| `taken next` | 1150 | Turns the holders added before an operation and the values let go after it into one step that unpacks a value, when the operation reads nothing else of it. |
| `taken where it ends` | 1164 | The parts taken by the end of a body, a statement that is no `Let`: the values let go before it, given up as one step when nothing else reads them. |
| `dec run` | 1170 | The values let go in a row at the start of a body, and what follows them. |
| `unpacked` | 1185 | For each value let go after the operation whose parts got a holder before it, and that the operation reads nothing else of: one `Unpack`. What is left of the holders given and of the values let go stays as it was. The parts given a holder stand by the block each is of, so a value let go reads its own parts and not every place given one. The parts given a holder stand by the block each is of, so a value let go reads its own parts and not every place given one. The parts given a holder stand by the block each is of, so a value let go reads its own parts and not every place given one. The parts given a holder stand by the block each is of, so a value let go reads its own parts and not every place given one. The parts given a holder stand by the block each is of, so a value let go reads its own parts and not every place given one. The parts given a holder stand by the block each is of, so a value let go reads its own parts and not every place given one. The parts given a holder stand by the block each is of, so a value let go reads its own parts and not every place given one. The parts given a holder stand by the block each is of, so a value let go reads its own parts and not every place given one. The parts given a holder stand by the block each is of, so a value let go reads its own parts and not every place given one. The parts given a holder stand by the block each is of, so a value let go reads its own parts and not every place given one. The parts given a holder stand by the block each is of, so a value let go reads its own parts and not every place given one. The parts given a holder stand by the block each is of, so a value let go reads its own parts and not every place given one. The parts given a holder stand by the block each is of, so a value let go reads its own parts and not every place given one. The parts given a holder stand by the block each is of, so a value let go reads its own parts and not every place given one. The parts given a holder stand by the block each is of, so a value let go reads its own parts and not every place given one. |
| `UnpacksMade` | 1194 | The holders given that an `Unpack` stands for, by their number among those given: each part it takes stands for one, and a place given two keeps the other. Then the operations made and the values let go as they were, the last first. |
| `PartUpped` | 1197 | A part of a block given a holder: its number among those given, its place, and what it is of the block. |
| `part upped put` | 1199 | A place given a holder put under the block it is a part of; one that is no part of a block is left out. |
| `unpack one` | 1205 | For one value let go, the unpack of its parts when some got one more holder and the operation reads nothing else of it, with the shape of its block and the numbers of the parts it takes; otherwise it stays let go. |
| `in block of` | 1231 | Whether a place is a part of the block of x. |
| `read apart` | 1217 | An atom the operation reads is apart from the value: not read from it, or read from one of the parts it gives up. |
| `chain apart` | 1221 | — |
| `run reused` | 1242 | A value let go whose constructor is known (made here, a case of a choice on it, or taken apart as one) is taken apart, its parts let go by the shape of the constructor, and keeps its block when the operations that follow it, up to the next choice, join or end, make a constructor of that many parts: that value is made in it (`Reuse`). Else it is let go where it was, at its last use (FR-COMP-002 point 2): no block is kept past a point where no value can take it. |
| `BlocksGiven` | 1250 | What is known in a run of statements up to the next choice, join or end: the constructor and the parts of each value; how many values of each number of parts the run still makes; the blocks that wait for one of them, by the order they were given, and the orders by the number of parts, the last first; the next order. The values a run makes are counted once and each is taken off as it is passed, so a value let go asks one search and no walk of what follows it. |
| `block wanted` | 1253 | Whether a block of n parts is wanted: the run makes more values of n parts than blocks wait for. |
| `block waiting` | 1256 | A block given waits for a value of its size: kept by its order, its order the last of its size |
| `block handed` | 1260 | The last block given of n parts, and what waits without it. |
| `value made` | 1268 | A value of constructor s with n parts made at q. |
| `reused` | 1271 | A value let go whose number of parts is known (made here, a case of a choice on it, or taken apart as a constructor, whose shape says its parts) keeps its block when the operations that follow it, up to the next choice, join or end, make a constructor of that many parts: that value is made in it (`Reuse`). Else it is let go where it was, at its last use (FR-COMP-002 point 2): no block is kept past a point where no value can take it. The parts of a constructor are in the test that found it (`OnCtor`). |
| `size unpacked` | 1300 | The number of parts of a value taken apart: known before, or the parts of the constructor its shape names (a value of a type of one constructor is taken apart with no choice before it). |
| `case known` | 1310 | The sizes with the number of parts of a value, when a case tests its constructor. |
| `makes ahead` | 1367 | How many values of each number of parts the operations make up to the next choice, join or end. |
| `waiting let go` | 1374 | The blocks no value took are let go, the last given first. |
| type `RunLet` | 1388 | A part of a constructor or a tuple that cannot change is read right after the `Let` that binds its value, or at the start of its run of `Let` when the value comes from before the run. A read changes nothing, so the body computes the same; and the last use of the value then comes before the operations that take its parts, so `parts taken` finds each part given a holder and the value let go around one operation, and the value gives its parts up (`Unpack`): a list held in a field of a value of one holder grows in place. The count of a list or a text is read there too: read after the list grew, it would keep it held while it grows. A run ends at the first statement that is no `Let`, and a part read in an arm stays in it, where the shape of the value is known; but what always holds of a value (`fact read`) is read in the run already where the run gives that value, or a part of it, to a place that may change it, and only such reads of it follow (`raised early`). |
| `AlwaysHeld` | 1393 | What always holds of a value while it lives, and costs the same to read whatever its size: the count of a list or a text, or part k where every value of its type has it. It is read with no test, so it may be read wherever the value lives. |
| `FactRead` | 1394 | A fact read: the value, and which of its facts. |
| `fact key` | 1397 | The key of a fact in a table of the facts of one value: one for each, whoever keeps the table. |
| `fact read` | 1401 | The fact a right side reads: a count, or a part every value of the type has. |
| `ReadBelow` | 1411 | What the bodies below a point do with the values bound above it: the facts they read of each value, the places they read in any other way, those they give to a place that may change them, and the values such a one lies in. |
| `FactBelow` | 1415 | A fact read below: the first read of it, whether what it gives is read there in any other way than its own facts, and those facts. Two reads of one part give one value, whatever their places. |
| `reads first` | 1421 | — |
| `takes to change` | 892 | Whether an operation of the runtime may change the value at a place: what is known before the modes are. |
| `reads raised` | 1425 | `within` holds the value each part read above lies in. |
| `end raised` | 1446 | The end of a run, each body inside it with its reads raised, and what those bodies read. |
| `case raised` | 1465 | One case of a choice. |
| `other raised` | 1470 | The way of every other value. |
| `nothing below` | 1476 | A path that ends reads nothing after. |
| `below reading` | 1479 | Places read in another way than by a fact. |
| `below joined` | 1482 | What two ways read. |
| `facts put` | 1486 | The facts of the values of one key, with those of one value more. |
| `facts united` | 1492 | The facts of one value read in two ways: of a fact both read, the read of the first. |
| `fact united` | 1496 | One fact read in two places: the read of the first, and what either reads of what it gives. |
| `facts at` | 1499 | The facts of one value; none when it has no entry. |
| `unbound below` | 1505 | Above the statement that binds q nothing reads it. |
| `read below` | 1509 | What is read from a statement on: a fact is told by its value, with what is read below of what it gives. |
| `raised early` | 1523 | The reads below that a run makes already, before a value is given to a place that may change it: the count of that value, and every fact of the values it lies in, which can then give their parts up. Not those of a value something reads whole: it stays held in any case. Each is bound at a place of its own (`EarlyRead`), which the reads below take (`facts again`). `asks` holds what is read and what is changed before it: in the run and below it; and, when the run ends in a join, in the body that jumps to it and in its code. |
| `early for ask` | 1528 | What is read early for one value a body asks about. |
| `read in run` | 1538 | A fact the run reads and the bodies below read again is one value: what they read of it, they read of the place the run binds. |
| `given to change` | 1549 | The places an operation may change. |
| `values around` | 1554 | The values a value lies in, from the nearest out. |
| `early reads` | 1560 | The facts of the value at x that the bodies below read and the run does not. |
| `early read` | 1564 | A read below at the place of its own the run gives it. |
| `reads count` | 1569 | Whether a read asks for a count. |
| `facts again` | 1579 | A fact read above is not read again below: its place is the one that holds it. A count is a number no block holds. Of the parts a holder is counted for, only those a run read early serve below: another is read again where it is needed, and takes a holder there or none (`parts given`); it is the same value (`same` holds the place it was first read at), so its own facts are kept with those of that place. |
| `fact put` | 1592 | A fact read below, put with those of its value. |
| `first read at` | 1595 | The place a part was first read at, when it was read before. |
| `used again` | 1600 | Whether a part read above serves below: no holder is counted for it, or the run read it early. |
| `rests last` | 1607 | The reads of a tier with those of the rest of a list after the others, so the read of the rest is the last read of its list. |
| `reads rest` | 1610 | Whether a statement reads the rest of a list. |
| `let run` | 1616 | The `Let` that open a body, and the statement that ends them. |
| `read source` | 1627 | The value a `Let` reads a part of, when it reads one that value may give up (`part of value`). |
| `is part read` | 1632 | — |
| `read unbound` | 1638 | A read whose value is bound before the run. |
| `read placed` | 1642 | — |
| `reads of` | 1650 | The reads of parts of the value bound at q, in tiers: its own parts in their order, then the parts of those parts; each value is read for the last time before any of its parts is read. |
| `reads in tiers` | 1653 | — |
| `reads on` | 1658 | The reads of the parts of the value bound at q, in their order. |
| `run let of` | 1661 | The `Let` of a pair of a value and a read of its part. |
| `cancelled` | 1665 | — |
| `own function` | 1674 | The function with its parts read first, its holders counted, parts taken, blocks reused, the holders added and taken back at once removed, and a call after which nothing is let go written as the last act (`tails written`; FINDINGS E588). |
| type `Giving` | 1700 | A value with a holder of its own whose parts the run reads gives every counted part up in one `Unpack`, right after the last statement of the run that reads it or a value made holding it (a function value, a value made of it): each part takes there a place of its own (`Unpacked`) that holds the word of its first read, not read again (a part of a value that lives cannot change, 16 R9; reading it again wrote the same load twice), and every later read of a part reads that place. The parts are then values like any other, and the one rule of this stage (`counted body`) places their holders: a part taken once is moved, a part taken twice gets one more, a part read after it was taken keeps its holder to its last read, a part read by nothing is let go at once. Before the `Unpack` the parts are borrowed from the value, which is alive. Not given up: a value read after the run, one its last read gives away, one whose holding value is read after the run. A list in a field of a value of one holder then has one holder when it grows. One walk finds the last reads, one walk writes the run. `outside`: what the code after the body reads (the code of the joins it jumps to). The places given up take the same names on every path, since the facts of a place hold on every path. |
| type `PartRead` | 1704 | A read of a part in the run: its place, the number of the part, whether it holds a count, and the statement that reads it. |
| `GivenAt` | 1708 | The values that give parts up, by the statement after which they do, with the numbers of those parts; and the place of each part given up, with that statement. |
| type `LastRead` | 1711 | The last read of a place in the run: its statement, and whether that read gives the value away. |
| `ToldBody` | 1717 | A body as the walk from the end of its paths finds it: its run, its end, what it reads of what is bound above it, from its start and from its end on, and the parts that outlast their value in it (`parts lasting`). They are found at once, from the end of each path: no body is read again for each body around it, so a run of n joins, each in the code of the one before, costs n. |
| `ToldEnd` | 1724 | The end of a run, the bodies inside it told: a join with what its code reads from above, a choice with its ways, or the end of a path. |
| `ToldWay` | 1728 | A way of a choice: its test (none for the way of every other value), its body, and what the choice reads in all but that way. |
| `Borne` | 1732 | What comes to a body from those around it: the places of the parts given up there, the parts read there of each value, the last first, and the values made there that hold a value. |
| `parts given` | 1854 | A body with its parts given up, from what comes to it from above and the values read above that it reads no more while another way does (`dropped`): those give up here the parts read above, then each value of the run gives up its own (`value point`). |
| `sources added` | 1873 | The values a place is held through, added to a set: a run that reads a part read above it reads those too, and lets them go when nothing after it does. A part with a holder of its own is held through no other value. |
| `end given` | 1880 | The end of a run with the bodies inside it given their parts: a join, each way of a choice, or a path, whose places take the names given above. |
| `way given` | 1892 | One way of a choice: the values the other ways read and it does not are told to it, and may give their parts up at its start. |
| `tested way` | 1898 | The case of a way that has a test. |
| `other way` | 1902 | The body of the way of every other value. |
| `parts let go` | 1909 | The reads above a body of the parts value x gives up in it, in the order they were made: x has a holder of its own, nothing after the run of the body reads it, and no part of it is read by the code of a join around the body, which every way to that join must leave as it was. |
| `parts wanted` | 1915 | The parts of x read above that the body reads, each before the parts of its own that are. |
| `part wanted` | 1918 | A part of a value read above a body, with the parts of that part, when the body reads any of them. |
| `read by joins` | 1926 | Whether the code of a join around a body reads a part of x read above the body, or a part of that part. A part that holds no count is a word of its own once read, whatever becomes of x. |
| `held above` | 1930 | A value has a holder of its own from above: it is owned, or it was given up there. |
| `part borne` | 1937 | A part read in a run, for the bodies inside it: not one that was read above the run, nor the rest of a list, which is a list of its own. |
| type `ReadOnce` | 1739 | The parts read so far on a path: the place of the first read for each read left out, and the parts of each value by their numbers. |
| `parts named once` | 1741 | — |
| `reads settled` | 1755 | A body with each part read before its value may change (`reads first`), and under one name. What asks for the last read of a value reads a body that is so: with two names of one part, neither read is known to come after the other. |
| `body told` | 1759 | What a body is, from the end of its paths: each statement of its run, its end, and the places read from above. A second read of a part takes the place of the first on the way down (FINDINGS E591). |
| `let told` | 1769 | A statement put before a body told: what is read from it on. |
| `join told` | 1772 | A join, its code told first: its rest reads what that code reads by the jumps to it. |
| `choice told` | 1779 | A choice with its ways: it reads the atom chosen on and what its ways read. |
| `way told` | 1784 | A way of a choice with what the others read. |
| `path told` | 1788 | The end of a path: what it reads itself, and after it what the code of the join it jumps to reads. |
| `end told` | 1791 | A body of no statement but its end. |
| `parts lasting` | 1799 | The parts that outlast their value, by what a statement takes and what is read after it: the value, or another part of it, goes to a place that takes it, and the code of a join around, which every way to it must leave as it was, reads the part later on that path. A number taken is copied, and nothing writes in the value it was read from: only a value on the heap (`on heap`) is taken from it. A part read later on the path before any join is none of them: the value gives it up in the way, before it goes. |
| `value leaves` | 1804 | Whether a place takes a value from the one that reads it: it keeps it, or takes its rest. |
| `lasting beside` | 1807 | The parts that outlast a value taken: its own, and the other parts of the values it lies in. |
| `lasting under` | 1813 | The parts of v read so far on the path that the code of a join reads later, itself or by a part of it. |
| `lasting part` | 1816 | One part with those of its own parts, when the code of a join reads any of them. |
| `lasting around` | 1823 | The same of the values v lies in: their other parts. |
| `joins read` | 1829 | Whether the code of a join a path goes to reads a place. |
| `part met` | 1834 | The first read of the part a statement reads, when the path has one: of the same constructor, since the same number under another is another part. |
| `one head` | 1841 | Whether two reads are of one constructor, or of one kind of block. |
| `part remembered` | 1845 | The first read of a part on a path, noted by its value and number. |
| `parts seen` | 1943 | The reads of parts of a value met so far, by the number of the part; none for a value of which none was. |
| `reads above` | 1949 | The places read from a statement on, by those read after it: its own place is bound there, so it is none of them. |
| `parts reading` | 1953 | What is read ahead, with those of some atoms that name a value that has parts or is one. |
| `part or whole` | 1957 | Whether an atom names a value read from another, or one that may be a block that holds others. |
| `held apart` | 1966 | A counted part that outlasts its value (`parts lasting`) takes a holder of its own at the read (`MayChange`), so the value goes whole, or changes in place, while the part is read later. Any other part borrows. |
| `apart known` | 1973 | A part read with a holder of its own is held through no other value, in the run and in the bodies below it: it gives its own parts up as any value owned does. |
| `root owned` | 1980 | Whether the value a place lies in, at the last, has a holder of its own: a part of it is then given up in turn, and what lies in that part may outlast it. |
| `holders noted` | 1987 | The values made in the run holding a value whose parts it reads, by that value: a statement that keeps the value at a place that does not give it away (a function value, a value made of it). |
| `holder noted` | 1990 | — |
| `last noted` | 2003 | The last statement of the run that reads each place, and whether a read there gives it away. |
| `last put` | 2006 | — |
| `value order` | 2022 | Each value whose parts the run reads, with those reads, in the order of its first read: the value a part lies in comes before the part. |
| `value first` | 2027 | — |
| `value point` | 2041 | A value whose last read in the run keeps it gives every counted part up after that read. A value whose last read gives it away gives up, just before that read, the counted parts read there or later: each takes a holder of its own, so the value goes whole to the place that takes it, and no part read keeps it alive past it. A value has a holder of its own when it is owned, or when it is a part that the value it lies in gave up: it gives its own parts up no earlier than the point where it took its holder (`holder point`), and a read of its parts before that point reads a value still held by the value it lies in, borrowed. A part given up whose parts were read before gives them up like one given up before their first read: what was read of it is read again from the place given (`reread under`). |
| `parts to give` | 2060 | The numbers of the counted parts a value gives up after a statement: of a constructor or a tuple, each one read; of a list, its first item and its rest, only where the rest is read once, by that statement. |
| `gives some` | 2068 | Whether a table of parts given up names any part. |
| `in list` | 2072 | Whether a part read is a part of a list. |
| `gives rest` | 2075 | Whether a part read is the rest of a list. |
| `holds own` | 2078 | Whether a value has a holder of its own where the run reads its parts: owned, or a part its value gave up, wherever its own parts were read. Why: a read of its parts before the point where it was given up reads a value still held by the value it lies in, borrowed; what decides is the place given, not the order of the reads (law 4: no order that decides). Why not "given up before the first read of its own parts", the rule before: `reads first` puts the reads in tiers for each value read from before the run, so the second part of a value is read after the parts of its first part, and that first part, given up after them, never gave its own parts up: the list in a record in the value of a combinator was copied at every round, the square (FINDINGS E483). |
| `holder point` | 2087 | The statement after which a value has a holder of its own: the point where the value it lies in gave it up, or 0 for a value owned from the start of the run. A part gives its own parts up no earlier than that point. |
| `given at` | 2094 | The value gives the parts held up after a statement: the point, and the place of each part given up there: that of the first read of each part. Why: the other reads of a part are renamed to the place of the first (`value given`); were they values of their own, a part read twice would be unpacked twice at the same place given, which the verifier of M refuses ("defined twice on one path", the first build of the rule of FINDINGS E483). |
| `outliving point` | 2101 | A value given away at a statement gives its parts up just before it, when that is no earlier than the point where it took its holder. |
| `parts outliving` | 2108 | The parts held of which a place is read at statement `at` of the run or later, or after the run: of the part itself, or of a part that lies in it. |
| `part read from` | 2112 | Whether a part, or a part of it, is read at statement `at` or later: a part borrows from all it lies in. |
| `read from` | 2115 | — |
| `later at` | 2120 | — |
| `last of` | 2125 | — |
| `given let` | 2135 | One statement of the run, its reads of parts given up before it renamed; then, for each value that gives parts up after it, each of those parts in a place of its own holding the word of its first read (`Use`), and the `Unpack`. The values of one point give up in the order of their first read, so a value comes before the parts it gives, and a part given up at the point where its value gives it unpacks the place it was given. |
| `value given` | 2141 | — |
| `given lets` | 2157 | The `Unpack` of a value: what a list leaves is its rest, bound at the place given to it; any other value leaves nothing the program reads. |
| `reread under` | 2166 | The parts of value x read before it took its holder, those that stand up to statement `last` of the run and above it, each read again from the place given, and then the parts of each: until then they were held through the value x lay in, which is let go from here on (a part of a value that lives cannot change, 16 R9, so the word is the same). What reads them after, in the run and below it, reads the new places. |
| `borrows part` | 2170 | Whether a part read is held by the value it lies in: not the rest of a list, nor a part with a holder of its own. |
| `part reread` | 2176 | One part read again: its place is of its own, the read as it was, of the value by the name it has now. |
| `read table` | 2184 | Every read of a part in the run, by the value it reads from, in their order: one walk of the run, so a value asks only the reads of its own parts. |
| `read noted` | 2187 | — |
| `reads at` | 2192 | — |
| `block read` | 2196 | The value a part read reads from, and the shape of its block. |
| `HeldHere` | 2213 | On every path each holder is given away or let go exactly once, and no value is read after its last holder let it go: a leak or a double free is found at build time, at the function that has it. What a path holds is a number of holders for each variable, and whether it got one more on the path; a jump gives its join the holders it has, and every jump to one join must give the same. A value marked `Sole` is no part of another value, no borrowed one, and got no holder on any path to it (16 R13). A value whose last holder went is not in the table: two jumps are compared by what is alive there, not by all the function held before. Every jump to a join starts from the holders held where the join begins, so two of them differ only in what one of the paths moved since: the places moved are kept with the join, and only those are compared. To compare all that is held would cost n at each choice of a chain of n (FR-COMP-047 point 11). |
| `JoinHeld` | 2217 | The holders where a join begins with the places moved since on the path, or those of the jumps to it with the places that differ there from where it began. |
| type `HeldState` | 2221 | What a path holds; the faults found; the joins around the code, the innermost first; and the jumps met to each join. |
| `owned faults` | 2223 | The faults of the holders of a function: values leaked or let go twice, read after let go, or marked sole when they are not. |
| `holders at` | 2229 | — |
| `holder born` | 2262 | The counts with one holder for a variable that is an owner. |
| `holder made` | 2269 | A `Let` gives its place a holder when its right side makes a value: a part read borrows from its block, and a part an `Unpack` gives gets its holder there. |
| `held count` | 2234 | How many holders of a place the path holds, zero if none. |
| `holders put` | 2238 | The holders of a place on the path from here on: the one function that changes them. |
| `holders moved` | 2248 | A place noted with the innermost join: moved when its holders are not those where that join began. |
| `since moved` | 2255 | The places whose holders are not those where the join at l began: some join between moved them. |
| `held walk` | 2276 | Walks a body counting the holders on each path and gathering the faults found. |
| `held arm` | 2295 | An arm of a choice starts from what the path held before it; what it finds is kept. |
| `sole checked` | 2300 | A `Reuse` or an `Unpack` marked `Sole` of a part, of a borrowed value, or of a value given one more holder on this path is a fault. |
| `sole fault` | 2330 | The state with the fault of a place marked sole that is a part of another value, borrowed, or given one more holder. |
| `holder upped` | 2338 | An `Inc` gives its value one more holder on this path. |
| `held given` | 2346 | The holders an operation gives away, the values it reads, then the holders it adds. |
| `held spot` | 2354 | The state after an operation takes one atom: a holder is given away when the position keeps it, else the value must be alive; faults are added otherwise. |
| `holder gained` | 2364 | A value with n more holders on the path (one less when one is given away or let go). |
| `is alive` | 2372 | A value is alive when a holder of it is held, when the caller holds it (a borrowed parameter), or when the value it is read from is alive; a value read from a place that holds no count is a word, which no holder lets go (a truth value held as a counted member, ADR-0039). |
| `rhs gains` | 2381 | The holders an operation adds: one more for `Inc`, and the parts `Unpack` gives. |
| `held ended` | 2410 | The state with a fault for every value still held at the end of a path. |
| `held jumped` | 2415 | A jump: the first jump to a join tells what its code starts with; another must give the same, and a value one of them gave one more holder has it there. |
| `jump upped` | 2425 | — |
| `jumps met` | 2430 | — |
| `jumps put` | 2435 | — |
| `consumes` | 889 | Whether a place may let its value go or change it while the operation runs: an entry that takes it, a function that owns its parameter. (A value made, a function value, a join held keep theirs whole; `Unpack` reads the parts it names, then lets the value go.) |
| `clashing` | 1026 | The values a place of the operation consumes (`consumes`) and another place reads. A set, as are the values read. Why a set: an operation of n places (a list of n values written out) asked each place in a list of the others, n squared for one statement (FINDINGS E475, the wide tree: the counts of a list of 2 000 and 4 000 pairs 210 and 785 ms). |
| `clash of` | 1031 | A place consumed that another place reads joins the set. |
| `vars read` | 1039 | The values an operation reads at the places that do not keep them, with the values a part read there is taken from: a part lives as long as its value. (a set) |

**Parts read first.** `reads first` puts each read of a part of a constructor or a tuple that cannot change right after the `Let` that binds its value, before `counted function` gives the holders. A read changes nothing. The last use of the value then comes before the operations that take its parts, so `parts taken` finds the part given one more holder and the value let go around one operation, and gives the parts up (`Unpack`): a list in a field of a value of one holder, or the first of a pair given back by a call, grows in place instead of being copied at each step. The lexer, the layout of the reader, the slots of stage 9 and the encoder each grew such a list once per token, statement or instruction; each step copied it, so the build was quadratic in the length of a function. Not chosen: a pass that moves the `Dec` of a value earlier (the part read after the operation still keeps the value alive); a rewrite of each such function to carry its list apart from the record (the same fault would come back in the next function written this way, law 4). A read inside an arm stays there: the run ends at a `Switch`, so a part is read only where the shape of its value is known. When the parts of one value go to several operations, or a part is read after another is taken, the value is let go only after the last of them, and a part it still holds has two holders when it grows. So `parts given` opens, before the holders are placed, a value of one holder whose parts the run reads, right after the last statement that reads it or a value made holding it (a function value that reads a field, say): the parts are read again there into places of their own, and one `Unpack` gives each counted part its own holder, and the parts are values like any other, so `counted body`, the one rule that places holders, moves a part taken once, gives one more to a part taken twice, keeps a part read after its taking to its last read, and lets a part read by nothing go at once. Two reads of one part are one value, the later reading the first. Not chosen: a second walk over the code already counted that moves the holders of the parts by hand (it was written, and each new shape of code broke it: two names of a part, a part read after it was taken, a part taken twice; law 3, one rule for holders).

**What is changed below a point, and what is read after it** (16 R4; FINDINGS E773). A record gives its parts up when
nothing reads it any more, so a word of it asked after its list grew has to be read before (`raised early`).
- **The growth may lie in one way of a choice, and the question after the ways meet.** `xs` made longer in one way of a
  function opened there is such. So a body says what it gives to change and which values those lie in (`rb_given`,
  `rb_around`), and a join asks what its code reads of them; the read is made in the run above the join.
- **Two reads of one part are one value.** A way below may read the inner record again, under another place. Each fact
  read below keeps what is read of what it gives (`FactBelow`), and a part read again has the place it was first read
  at (`first read at`), so its own facts are found there.
- **Why not read every part as soon as its record is known.** A part that only one constructor has cannot be read
  before the choice; and a value something reads whole stays held in any case, so its reads stay where they are.

**Functions of one code are one** (middle/opt/alike; FR-COMP-047 point 11, FINDINGS E787). The copies for what a call fixes are
made by what was fixed, never by what comes out; so two lambdas of one text give two copies of `map` with one code, and
a function that calls itself is an entry and a round that come out the same when the round is given nothing more.
- **Where.** At the start of stage 9, on the program stage 8 gave and its verifiers read. What is left to do with a
  function then depends on its code alone. Not before the holders are placed, though each would be placed once a code:
  how a value is held is read from who calls (16 R13), and a round whose value has one holder, joined with its entry,
  which may be given a shared one, asks at every turn. Nor before the verifiers: a name says what its entry asked (16
  R19), and a function that stands for two would be called by an entry that is not its own.
- **How it stays linear.** Those called first are looked at first, so a code names what it calls by the function that
  stands for it, and is found by a number of the whole of it. One that calls itself has two numbers: as itself, and as
  one that calls it, which is what its entry is.
- **What stays apart.** A root, which has a name to keep, may stand for others and is never left out; a variant, chosen
  by its name when the run starts; the code of an `idem` function, which its value is kept by: two agents made by two
  functions of one code are two. And cycles of several functions, which would have to be compared whole, pair by pair.
- **Why not the linker or LLVM.** Both can join functions of one code. Then everything between has been paid for each of
  them, and the pure generator and WebAssembly have neither.

**A stage lets go of what it has read as it makes what it gives** (`spent each`; FR-COMP-047 point 11, FINDINGS E789). The
layout, the linking of the names and the writer of the IR each make one thing of each function, and nothing of theirs
reads it again. Each takes the functions off the list one at a time, so the peak is the larger of the two programs
and not their sum. For that nobody else may hold the program: what the layout asks of it beside the function in hand
is two tables, and the verifiers read it before.
- **Why not `map`.** It reads its list, which the caller may still want, and holds it to the end. Making every `map`
  take its items off would ask at each item of every program whether somebody else holds the list.
- **The IR.** Each part goes to its file as soon as it is written, and its object is found or made from there
  (driver/pipeline, `program placed`). The part that starts the program needs the choices of all, so it is written last.
- **In stage 8.** A pass that reads one function at a time changes it where it lies (`each fn`). One that asks other
  functions of the program what they take, or whether they come back, needs the program it reads whole.

**Where a value is let go when only its parts are read** (16 R4, FR-COMP-002 point 2; FINDINGS E788). A part read above a
run is borrowed from the value it lies in, so whoever reads the part keeps the value. A run therefore asks, of
each place it reads, the values that place is held through (`sources added`; a part with a holder of its own is
held through none, and one read so is known as such below its read, `apart known`), and gives those up that nothing after it reads. Asking only the values it names left code that two ways lead to with a value nobody let go: its list had two
holders and was copied as it grew. To take a holder for each part at the read above instead would count a holder
on every path, those that need none too.

A part read twice on a path has one name, that of its first read, and it has it before the facts of the places are
gathered (`parts named once`). Named later, as the parts were given up, what had been read of the second name was
said to lie in a value already taken apart.

**Which functions may change what they are given** is one rule, `takes to change`: an entry that takes its operand, a
function that owns its parameter. It is asked twice. First of the program before its calls are told which of them
lend: a value whose other parts can be read before one of them is changed does not keep that part, so the call may
have it. Then of the program with those calls, when the holders are placed. Asked only the second time, a table in a record
was lent to the function that adds to it, and copied (FINDINGS E790).

**A part that holds no count is no part of this.** A truth, a character, a real is a word: the read copies it, and what
becomes of the value after is nothing to it. So a value gives its parts up in a way of a choice though the code after
the choice reads a truth of it (`read by joins`, FINDINGS E791). Of a part that holds a count, that code would read
something the value let go.

**What was read of a part before the part took its holder** (16 R4; FINDINGS E786). A part is borrowed from its value
until that value gives it up; then it is a value with a holder of its own, under a place of its own (`Unpacked`).
- **The parts of that part.** One read before was held through the outer value, and that one is let go. So it is read
  again from the place given, and so is what was read of it, each at a place of its own (`Reread`, `reread under`);
  what comes after, in the same run or in a body further in, reads the new places and nothing holds the outer value.
- **Why a place and not a rule at the reads.** The rule was at the point where the inner part was given up in turn, and
  knew only the reads of its own run of statements: with a choice between the two the inner part hung on the value let
  go. A name goes to every body below, so one rule serves them all.
- **The cost.** One read of a word for each such part, and one count less up and down on the outer value.

**What `open all` walks, and what it asks again** (middle/opt/walks; 16 R7, FR-COMP-047 points 11 to 13). Every round
read the whole program: the graph of calls, the slots, the identities and a key of every body to know whether anything
had changed. With k rounds that is k times the program, and a row of functions, each known only when the one before
is, asked for a round each.
- **What is known of each function** (`FnNames`, `FnUses`). What a pass asks of another function is what that one
  names, how large it is, how many values it applies and how it reads its parameters. Those change only with its body,
  so they are read from it once and kept until it does; and with them who names each function, which changes with them.
- **The graph is worked by its groups**, the functions that can reach each other, those called first. A group is settled
  (`group settled`: which of its functions may be opened, which parameters are slots), then those of its functions that
  wait are walked. When none waits and it has changed, the graph is asked again of that group alone (`group parted`).
  It may have come apart: a cycle that went, however many functions were on it, gives its parts, each with its own order.
- **Who waits.** What was made or changed; and those that name a function that may now be opened, or that has a slot it
  had not. A body that is none of these gives what it gave.
- **Why a cycle is always seen whole.** A function names functions of its own group and of groups left. A copy joins the
  group of the one that asked for it, and a group that names one still below it on the stack joins that one. So no group
  is asked for its parts while a way out of it may lead back. Not taken: a place for each function in an order
  found once, with a rule by which a function leaves its cycle when nothing there holds it. It says nothing of a function
  that only leads to a cycle that stays, and a row of those took a round each.
- **A function leaves its group at once** (`leaving tried`), when all it names lies in groups left: it is then on no
  cycle, and those that name it are told. Each function keeps the one that holds it and looks for the next only when
  that one leaves; what has left does not come back, so each name is looked at once however many leave, and one
  cycle that comes apart function by function costs what its names are. Not taken: to look at all the names of a
  function each time one of them leaves, which for a function that names d others of its cycle is d times d; nor to ask the
  graph for the whole group each time, which is the square of the group.
- **Two ways through the graph.** What may be opened goes from the functions called to those that call them; what is
  known of a parameter goes the other way. So calls are opened with the functions called first, and the known sites are
  sent to their copies (`copies given`) when no group stands, those that call first: the last walked is the next sent
  (`to send`). A function made for a value is then whole when its own sites are read, and the one written for any
  value is lost with its last caller, its sites never read. Not taken: to send the sites of a function as it is walked,
  which was so at first. A row of n functions that each give the next a function around their own (`wrapped`) had each
  copied for every part of the row known so far: 24, 80 and 288 copies at 8, 16 and 32, and each name as long as the
  row. The copies asked are counted at a size and at four times it (run-growth.sh).
- **A copy is made where its site is met** (`sent walk`), and has its number there. A body that builds a function value
  around another it has just built gives the next function the whole of it, in one walk. With the copies made at the end
  of the walk, the outer value was given with its inner one as it was written.
- **The sites of a cycle are sent together** (`sends begun`). Those that call are sent before those they call, but on one
  cycle each calls the others, so there is no such order to keep. When the turn of one comes, all of them are sent, then
  those of the copies they bring, and the graph is asked once after them all. Sent one at a time, each copy joined the
  cycle and had it asked again: the copies times the cycle, 2 347 times some 6 900 functions for the compiler itself
  (FINDINGS E785). A copy has its slots from the start (`slots born`): waiting for the graph to say them, a row that hands
  on two functions would ask once for each function of the row.
- **Two kinds of site, two ways** (`SiteKind`). A function value is sent from the callers down, before a call is opened, so
  that it arrives whole. The form of a region is sent from the functions called up, when those are whole (`forms given`):
  the copy is made of the body, and a counted round is a loop only when its calls are opened. Sent with the values, the
  copy called itself before its step was opened, no loop was made of it, and it was sent back to its function with the
  regions of its parameters gone: an internal error, which the unit tests of the maps found.
- **The way out of a loop has a name of its own** (`UnmetOf`). A round made a loop first asks what the build does not know,
  and goes on as it was when a test does not hold. That call gives the same regions in view, so a walk that sends the forms
  of regions sent it back to the copy, which is the loop: it called itself for ever, and a pass after took the loop for a
  round. A bounded round has its checked copy for the same reason (`CheckedOf`, 16 R19); so the loop has the round as it
  was, which takes no copy for forms (`is unmet`). Not a mark on the call: every walk would have to hand it on. Not an order
  of the walks that sends no call after the loop is made: that is what hid it.
- **What every round is given is an atom of the loop** (`words given`). A round reads its regions, its counter and what it
  computes; and the words it takes and hands on as they are, which is where a value the function of a map takes from
  around it lies once the function is opened. They are bound before the first step, by their type, not looked for at each read.
- **What nothing calls is lost** (`pass edges`). A copy keeps the function it was made from only when a pass still to come
  reads that one: the copy for the forms of its regions (`formers read`). Kept for every copy, each function written for
  any value stayed, sent its own sites, and a row of n had n times n copies.
- **Only a whole function is opened** (`wholes tried`): one whose known sites are sent and which calls only whole ones. A
  copy a site asks for may lead back to the function, which only its sites say: opened before, a function that calls
  itself with a known value was opened in its caller again and again. And one opened while those it calls still grow is
  measured half done: a row of functions that each give two was opened whole into the first, which was walked again for
  each of its ends. A function not whole is held by one it calls, and looks for the next only when that one is whole.
- **What it still costs.** A cycle that sheds smaller cycles, one after another, is asked of the graph once for each: what
  leaves is then a cycle and no function leaves alone. `ridgunc steps` says how many functions the graph was asked for and
  the most found on one cycle, so that it can be seen in a program.
- **What a round over the program is for.** Functions that only name each other are not lost by the count of who names
  them (`is named`); the reach from the roots, asked when the stack is empty, says it. A round is made again only when it
  lost some. run-growth.sh prints how many there are at a size and at four times it, for rows of copies, for a row
  of cycles that go (`cycles`), of functions that lead to cycles that stay (`leads`) and for one
  function that names all those of its cycle (`hub`) and for a cycle that comes apart one function at a time (`peels`), and fails when they grow.

**The graph of the copies says what a function names** (16 R7; FINDINGS E771). A parameter gets a copy for the
function it is given when no function that calls round to it gives it another. Who calls round is read from
what each function names: its calls, the values it makes, its variants (`named parts`). A value it applies is no
edge: a caller gave it, and the function that made it has the edge to it already.
- **Why not an edge to every function of so many arguments** (it was so, and is still for `inline`, which opens
  only what no run can come back to). The library's fold applies its parameter, so it was in one part with every
  function of two arguments that folds, and got no copy for any: 1 736 calls of the compiler itself had none.
- **Why no recursion is lost.** g gives its own value to f, and f applies its parameter: by names there is no way
  from f to g. In the copy of f for g the application is a call of g by name, and the graph is made again at each
  round, so the next has the cycle, and closes the parameters that change round it. The copies of one round
  follow calls by name alone, and those the graph has.
- **What a slot is.** A parameter the function only applies, hands on unchanged to a slot of a function it calls, or
  puts in a function value whose code does nothing else with it (16 R7, as the design session wrote it out on
  2026-12-24; FINDINGS E772).
- **Why the copies end** (`lies apart`). A copy is a tree: the function, and under each parameter given a value the
  function of that value with what it was given in turn. No function lies under itself in it, so a way down is no
  longer than the functions are many. The graph does not say it alone: a function that comes back only through a
  value held in data has no way to itself by name.
- **What a name holds** (`mp_given`). The number of the value given, never its name. With the name of the value in
  the name of the copy, two values given at each level doubled the name at each level, though the copies did not.
  Each value has a row with the functions of its tree, joined once when it gets its number; the smaller set is put
  into the larger, so the row costs at most the depth of the tree.
- **What lies above a parameter** (`HeldIn`). A value given to a copy may have taken parameters of its own, and
  these can be given a value later. Their place has the number of the functions above them, so the rule is asked
  without reading a name, and an inner place is not written inside an outer one.
- **How many copies there are** is a fact of the program: each known function that reaches a function needs a code of
  its own there for its calls to be direct. `ridgunc steps` says how many each rule made (`copies line`).
- **One node for each number of arguments** (`CallNodes`). `inline` and `reach` ask the whole graph, where a value
  applied may be any made. With an edge for each pair, a applications and v values were a times v edges; the node
  that stands for any value of so many arguments makes them a + v, and the parts are the same.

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
| `less once` | 180 | The atoms of a list, each atom of a second list taken out once. |
| `without first` | 183 | A list without the first atom equal to the one given. |
| `atom unheld` | 189 | The variables of one holder, less the variable of an atom. |
| `holder takers` | 200 | The atoms an operation gives a holder of: the places that take one (`rhs positions`) and those given one more (`added holders`). |
| `takes holder` | 203 | Whether a place takes a holder: a value kept, an entry that takes it, a holder the runtime keeps (the value has more than one holder after the call), a parameter that owns it. |
| `added holders` | 217 | The atoms an operation gives one holder more: that of an `Inc`, and those given to an entry of the runtime, which may give back what it is given with one holder more (`value copied`, E422). |
| `out marked` | 267 | An output of a loop the build knows the holders of: a block renewed of one holder needs no test; a write in place into a tensor of one holder is apart from every tensor but itself. |
| `sole born` | 250 | A variable bound to a value made here, or to the new result of a function, has one holder; so has the block a value of one holder gave up. Each place the values of a loop of one holder hand their parts to has one holder: every value a loop gives is new, a tensor it made or renewed or a fold, so a round that joins loops of several outputs asks no holder (FR-COMP-047 point 14). Why not every part of a tuple of one holder: a tuple made of a shared value holds it with more holders; only a loop's values are new by what a loop is. |
| `alone from` | 259 | Places that have one holder for the reason given, if there is one. |
| `sole marked` | 273 | The right side with a reuse or unpacking of a value of one holder marked sole. |
| `sole calls` | 304 | What a call gives the parameters that keep their value. |
| `sole call fact` | 307 | The fact of one call position: its function, parameter and whether the atom given has one holder, when the function keeps that parameter. |
| `called first` | 313 | The node of the first parameter of the function a name calls. |
| `atom alone` | 318 | Why the value an operand holds has one holder, or none. |

**Why a value of one holder is found by one walk (`known owners`; 16 R13; FINDINGS E752).** A parameter has one holder when every call gives it a value of one holder, and such a value may itself be a parameter or the result of a function. That is a graph: each function is walked once, and says for each parameter and result it gives whether the value was made there or on which other it rests (`OneHolder`). The ones given a value that may have more holders are lost, and so is all that rests on them, each edge followed once. A table cleared by rounds until it stands still walked the whole program once for each step of a chain of parameters.

## `lib/middle/opt/identities.ridgun` (726 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `InView` | 39 | What is known on a path: the value each variable was made by, the atom read in place of a variable, the constructor a choice found a variable to have, the value and position each part that cannot change was read from, the joins one jump reaches, with their parameters and code, the number of jumps to each label (counted once for each round, in one walk), and how each variable bound so far is held; and the lists one statement alone reads, to join them to another. |
| `ItemsSeen` | 44 | The items of a list in view, in order: those written, or those of one list and then those of another. A list joined to another holds the two as they stand, so a chain of n joins is n nodes; its items are written in a row once, where the list made is read by something else than a join. | 1.1.68.175 |
| `ListWritten` | 47 | What lists put together are: a list whose items are all in view, or a right side of M. | 1.1.68.175 |
| `simplified program` | 49 | The program with every function simplified. |
| `simplify function` | 52 | The identities applied to a function until it does not get smaller. |
| `param let` | 56 | A parameter of a join or a copy bound to the atom given for it. |
| `held given` | 60 | The view with how each of the variables is held. |
| `type of held` | 63 | — |
| `atom held` | 68 | How an atom is held, by how each variable is (`iv_held` of the view, or the types of a function): a variable as it was bound; a number a word; unit; any other constant a counted value. |
| `atom placed` | 80 | The rest with atom a read in place of q when it is held as q asks; else q bound to it. |
| `known values` | 86 | One walk from the start of each path: every identity that holds on the path is applied. |
| `known path` | 90 | The same, with what is read in place of the atoms on this path. | 1.1.68.165 |
| `given again` | 111 | The arguments of a call at the end of a path. Of one the function makes of itself, an argument that is what its parameter is known to be on this path is written as that parameter: in the arm where a truth value is false, false and the parameter are one value, and the parameter says what every reader of a round asks, that it is the same in the next one. | 1.1.68.165 |
| `parameter or given` | 117 | The parameter itself when what is given for it is what it is known to be on this path, else what is given. | 1.1.68.165 |
| `known let` | 122 | — Two tensors asked whether they are apart (`Apart`, 06 Joining) that are one atom are not: the arm that runs the joined loop is then reached by no path (a function given one tensor twice, opened at its call). |
| `real let` | 187 | A real put in a block or read out of one, on a path where the other side of the crossing is in view: the atom that is it already; else the crossing, in view for those after it. | 1.1.68.176 |
| `real of block` | 193 | The real a block holds, when it is known: one written in the source, or put in it in view. | 1.1.68.176 |
| `block of real` | 203 | The block that holds a real, when there is one: of one written in the source, or the one it was read out of in view. | 1.1.68.176 |
| `row over words` | 217 | An operation whose row asks its operands at run time what they are, on operands the build knows all to be whole numbers, or all truth values: the row of that operation for them (03, M). A function written for any type leaves such a row where it is opened for a type. |  |
| `row by words` | 228 | The row of the operation of row k over words, when the build knows all its operands to be words of one kind. | 1.1.68.165 |
| `words held` | 234 | — |  |
| `compared` | 244 | The truth value of row k on xs when the build knows it: a comparison of two whole numbers, or of one whole number held in a word with itself (a Real is never compared with itself here: a Real that is no number is not equal to itself). Else none. |  |
| `order judged` | 251 | — |  |
| `region known` | 264 | A row on a region made in view (16 R16): the tensor it is a region of; the count of its places, when its form says how many rows it goes along, or when it is of every axis of its tensor and the count of each axis gone along is a number small enough that the product is a word (no fold can overflow). Else none. |  |
| `RowsSaid` | 278 | Where the rows of a region lie (`GivenRows`): how many elements each has, the first row, how many the region goes along, and its jumps, two numbers each. | 1.1.68.165 |
| `rows of form` | 281 | What the form of a region says of its rows, and its atoms; none when it does not give rows. | 1.1.68.165 |
| `row of region` | 290 | A row of a region a map goes along, written at the place q by row k of the registry (16 R16): the lanes of that row, as the lowering writes a row by its index (`group row write`), where the lanes it is made of are in view; any other goes to the entry, which asks its size. | 1.1.68.165 |
| `rows taken` | 305 | A function that reads rows of a region a map goes along, each read as the lanes of that row, as the lowering reads a row by its index (`row read`); none when it reads none. So the walk of a map along rows is the round over them a program writes itself, and what holds for one holds for the other (16 R18). It is no identity: a round whose step is a loop on the row is one loop, which reads the table where it lies (`range as loop`), so it is asked for once the round is known to be none (`loop given`). | 1.1.68.165 |
| `row read there` | 312 | Whether a statement reads a row of a region of the table `made` that says where its rows lie. | 1.1.68.165 |
| `row taken` | 318 | A body with each such row read as lanes, and the tensor the statement gave made of them. | 1.1.68.165 |
| `rows in view` | 328 | The tensor a region made in view (`made`) is of, the kind of its elements and where its rows lie, when its form says it. | 1.1.68.165 |
| `row origin` | 339 | Where the rows lie that row c of a region is counted from, with the statements that work it out: the first row, and for each jump the rows it passes, as many times as c has reached it. | 1.1.68.165 |
| `jumps passed` | 343 | The rows of the jumps js that place c has passed, added to where the rows lie so far (`lo`), from number k of the row at q. | 1.1.68.165 |
| `run put` | 354 | Statements before a body, in their order. | 1.1.68.165 |
| `statement put` | 358 | One statement before a body. | 1.1.68.165 |
| `places counted` | 361 | — |  |
| `atoms given` | 436 | Each place read as the atom given for it from here on. |
| `part in view` | 452 | Part k of a value built in view by a constructor or as a tuple: the atom it was built with. |
| `part noted` | 442 | A part of a constructor read is in view by the value and the number it was read from. |
| `closure called` | 499 | A function value built in view and given every argument its function takes: a call of it, with what it took from around it first. |
| `takes as asked` | 504 | — | 1.1.68.168 |
| `answered` | 509 | — | 1.1.68.168 |
| `takes all` | 512 | Whether the function of a name has exactly the given number of parameters. |
| `rebuilt from` | 522 | A value built by constructor s from parts 0 to n - 1 of one value, in order, all of them, that is known on this path to be built by s: that value. A part that can change was read with a holder of its own, so it is not a part in view and the value is a new one (FR-COMP-037). |
| `all parts of` | 530 | Whether the atoms are the parts 0, 1 and on of one value, in order. |
| `is part` | 538 | Whether a place was read as part j of a value. |
| `tuple rebuilt` | 545 | A tuple of all the parts of one tuple, in order: that tuple. The shape a part was read from says of how many parts it is. |
| `lists written` | 556 | A row on lists written with no list made only to be taken apart: two lists in view are one, the items of one in view are put on the other, a list joined to one with no item is itself. |
| `items in view` | 568 | The items of a list made in view that nothing but this join reads, as a sequence (`iv_items`). |
| `items told` | 574 | The items of a list in view, in a row. | 1.1.68.175 |
| `items under` | 577 | The parts of a sequence of items: the two of a join, none of the items written. | 1.1.68.175 |
| `items here` | 582 | The items a part of the sequence writes itself. | 1.1.68.175 |
| `lists joined once` | 590 | The places read once in a body, as a list joined to another. |
| `joined once added` | 600 | One such place added. |
| `list reads` | 606 | The places a statement reads: 1 for a list it joins or puts items on, 2 for any other read. |
| `weighed read` | 615 | One place read, with that number. |
| `read weighed` | 595 | The number of a place added to what it had. |
| `list put` | 622 | Items put on a list: one list of all of them when those of the list are in view. |
| `put again` | 633 | Items put before a list, the last one first: the first item of the list this one is the rest of gives that list back, for any number of items. |
| `rest of list` | 642 | The list a place is the rest of, when it was read so on this path. |
| `list let` | 650 | The `Let` of an operation on lists, with what it puts in view. A list a join alone reads stays as it is written and gives its items to the view; the join takes them, and `unused values` drops it. |
| `known switch` | 667 | A choice on a value whose constructor is known on this path, among cases that each answer for it, is its arm; so is a choice on a truth value the build knows among cases that each test a truth value; a case of another test says nothing the known fact answers, so the choice stays. The cases of M cover every value, so the last case of a choice with nothing for the rest is that rest: it needs no test, and a choice left with one way out is that way, as is one whose ways are all the same code (`one way`): what it asked is then read by nothing. Each arm knows the constructor or the truth value it tests, and the rest of a choice on one truth value knows the other. |
| `ctor answer` | 719 | What a test answers for a value of constructor s; none for a test that says nothing of it. | 1.1.68.176 |
| `kind answer` | 732 | Whether a value of constructor s is of a kind: only of one that names it. | 1.1.68.176 |
| `ways out` | 745 | A choice whose cases cover every value reduced: its last case is the rest when no default is given, and a choice with one way out is that way. |
| `one way` | 754 | A choice whose every way out is the same code is that code; any other body as it is. Two ways that bind a variable are never the same, as a variable is bound once in a function. | 1.1.68.176 |
| `rest noted` | 760 | The view in the rest of a choice on a: after one test of a truth value, a is the other. | 1.1.68.176 |
| `truth noted` | 765 | The view with b read in place of x, when x is held as a truth value. | 1.1.68.176 |
| `ctor in view` | 770 | The constructor a variable is known to have on this path, if the atom is a variable with one. |
| `case chosen` | 673 | The body of the case that tests a given constructor, else the default. |
| `test answer` | 682 | What a test answers for an atom, by its constructor when it is in view, or by what it is when it is a literal. | 1.1.68.165 |
| `literal answer` | 689 | What a test answers for a literal; none for a test of what a literal is not. | 1.1.68.165 |
| `kind of literal` | 698 | The kind of member a literal is; none for one that is a member of no union. | 1.1.68.165 |
| `literal member` | 710 | Whether a literal of kind g is of a kind, or of one of several. | 1.1.68.165 |
| `known case` | 774 | A case with its body simplified, knowing that the value tested has the constructor the case tests. |
| `opened code` | 780 | — |
| `once label` | 785 | — |
| `jump counts` | 789 | The number of jumps to each label of a body, in one walk. |
| `jump at` | 792 | The label a form jumps to, when it is a jump. |
| `jump counted` | 796 | The table of jump counts with one more jump to a label. |
| `jumps to` | 803 | How many jumps there are to a label. |
| `label of count` | 806 | The label of a pair of label and count. |
| `count of label` | 809 | The count of a pair of label and count. |
| `unused values` | 816 | One walk from the end of each path: a `Let` whose variable is read nowhere after it, and whose operation cannot act, is not made. |
| `reads below` | 821 | The body with each value nobody reads, made by an operation that cannot act, removed, and the places read from its start. A place leaves the places read where it is bound. |
| `read case` | 840 | A case with the values nobody reads removed, and the places it reads. |
| `other read` | 845 | The default of a choice with the values nobody reads removed, and the places it reads, when there is one. |
| `case of read` | 851 | The case of a pair of case and places. |
| `case reads` | 854 | The places of a pair of case and places. |
| `other of read` | 857 | The body of the first of the default results, if there is one. |
| `body reads` | 861 | The places of a pair of body and places. |
| `atoms read` | 864 | The places with the variables among the atoms added. |
| `atom read` | 867 | The places with the variable of an atom added, if it is one. |
| `cannot act`, `row cannot act` | 256 | An operation that makes a value and does nothing else: no call, no row of the registry that acts or may stop the run (its row says it, 16 R6), no write, no read that can stop the run. |
| `folded` | 374 | Row k given two whole numbers: when its row is carried out by an operation of words, the number that operation gives, as the program would compute it (16 R6). Only operands small enough that the result is a word, whatever they are, are folded: no fold can overflow, here or there. |
| `word folded` | 395 | — |
| `summable` | 419 | Two numbers whose sum and difference are words: each of at most 61 bits and a sign. |
| `multipliable` | 423 | Two numbers whose product is a word: each of at most 31 bits and a sign. |
| `within` | 426 | — |
| `half word` | 429 | — |
| `half product` | 432 | — |
| `cannot act` | 873 | An operation that makes a value and does nothing else: no call, no row of the registry that acts or may stop the run (its row says it, 16 R6), no write, no read that can stop the run. |
| `lanes cannot act` | 912 | A shape read is a value; a check of sizes may stop the run. An operation on lanes acts on nothing; one that reads a tensor may stop the run at a place outside it. |
| `lanes made` | 928 | The lanes a group was made of, read back as the same lanes: row 0 of a tensor of one row that a `MadeLanes` made here of lanes held as those read., which no statement of the function changes or shares (`iv_changed`). |
| `changed places` | 939 | The variables a statement of the body may change or share: each it names otherwise than to read the elements, the lanes or the shape of a tensor, or to count it. The tensor a map writes as a part of a region is only read: its elements are, and no holder is left (`RegionPartWritten`). |  |
| `site changed` | 942 | — |  |
| `rhs changed` | 952 | — |  |
| `BlockFrom` | 968 | Where the value of a place came from, the statements of the function counted in the order they run (the code of a join after the code that jumps to it): a block made here that no statement gives on (`KeptHere`), one made here and first given on at statement n (`GivenOn n`), or a value of elsewhere that came at statement n (`CameFrom n`), which may be any block given on until then. | 1.1.68.165 |
| `BlocksSeen` | 971 | The places seen so far, and the number of the next statement. | 1.1.68.165 |
| `block origins` | 974 | Where each block a function names came from: its parameters before its first statement. | 1.1.68.165 |
| `blocks noted` | 978 | One walk of the statements, each with the number it runs at. | 1.1.68.165 |
| `block noted` | 989 | The value of the statement at hand put at its place. A word is no block, and is not noted. | 1.1.68.165 |
| `came noted` | 999 | Values that came from elsewhere, all at one statement: the parameters of a function or of a join. | 1.1.68.165 |
| `given noted` | 1005 | The blocks made here that the statement at hand gives on, but for those one before it gave. | 1.1.68.165 |
| `first given` | 1009 | The first statement that gives a block made here on: n, when none before it did. | 1.1.68.165 |
| `makes block` | 1016 | Whether a statement gives a block that no other place names: a value made there (`makes new`), or a part of the tuple of outputs of a loop, each of which is such a value. | 1.1.68.165 |
| `rhs handed` | 1023 | The atoms of a statement whose block its value, or what it acts on, may hold after it. The elements of a tensor are numbers: what reads or writes them gives no block on. | 1.1.68.165 |
| `known apart` | 1033 | Whether two places cannot name one block: one was made here, and the other was made here too, or came before anything was given the first. Of a place not noted nothing is known. | 1.1.68.165 |
| `asks nothing of the run` | 1044 | A shape read is a value; a check of sizes may stop the run. |
| `row cannot act` | 1068 | A row of the registry that neither acts nor may stop the run. A row the registry lacks is refused by the verifier of M after this stage (`row unknown`); until then it is taken as one that may act, which folds nothing. |
| `numbers scalar` | 1055 | A row of the registry that neither acts nor may stop the run. A row of the table of scalar operations on numbers each in a word gives a word and never stops (a division by zero gives 0, back/lir/expansion), whatever the row does on other operands. |
| `number held` | 1060 | — |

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
| `view of jumps` | 76 | — |
| `jump given` | 83 | — |
| `built value` | 87 | — |
| `ParamRead` | 98 | A read of parameter `rdp_number` of a join: where it is, the parameter, and what is done with it. |
| `CodeSpan` | 101 | The numbers of a code, from its first to before `spn_to`, and the reads between them, in order. |
| `CodeReads` | 106 | The next number; the reads of the parameters of each join, the last first; where each place is bound; where the code of each join begins and ends; and, by the number of each choice, where its arms begin, the last first. |
| `ParamHere` | 110 | A parameter in scope: the join it is of, its number there, how it is bound, and the constructors it may have here. |
| `reads walked` | 112 | — |
| `param scoped` | 126 | — |
| `arm walked` | 130 | An arm of the choice numbered `at`, with what is in scope there. |
| `arms scoped` | 135 | The arms of a choice, the one for every other value last: in each the value chosen on, when it is a parameter in scope, has the constructor of the arm, or none of those tested. |
| `ctors narrowed` | 140 | — |
| `site noted` | 147 | One statement, without the bodies inside it: its number, what it reads and what it binds. |
| `site reads` | 154 | — |
| `read here` | 162 | The read of an atom, when it is a parameter in scope, by what is done with it given the constructors it may have there. |
| `join span` | 167 | The code of the join at l, with the reads of its parameters. |
| `arms cut` | 174 | A code whose first statement is a choice, cut at its arms, whose first numbers are given: one pass over the reads, which are in order. |
| `reads parted at` | 184 | The reads before a number, and the others. |
| `body parted` | 192 | ── The walk that rewrites ── One walk from the start of each path. |
| `read given` | 211 | What a right side is with the places taken apart above it: a part of one is what stands for it. None for the read of a part a way is given at the very place: the parameter is that place. |
| `part given` | 221 | — |
| `parts listed` | 228 | The parts given, in the order of their numbers. |
| `slots given` | 231 | — |
| `value noted` | 237 | — |
| `way joined` | 242 | — |
| `JoinTaken` | 247 | A join whose parameter is taken apart: written as its ways, with the joins of the ways and the code it keeps for the values not built in view; or given the value taken apart. |
| `join taken` | 251 | The join at l by its first parameter that a jump gives built and that its code takes apart: as its ways when some parameter lets it, else given the value taken apart. |
| `first join taken` | 260 | — |
| `made ways` | 266 | — |
| `ways by test` | 272 | The ways of a join found by what they test; of two of one test the first is the one a value reaches. |
| `way noted` | 275 | A way of a join put under what it tests, once: the first given stands, as a case met twice takes the first. |
| `told key` | 281 | The number a value is told by among those of its type. |
| `given built` | 288 | Whether a jump to l gives, as its atom j, a place a value is built at, or a truth value. |
| `built at` | 291 | — |
| `may be absent` | 299 | Whether a place may hold no value: a slot only some constructors fill (`SlotOf`), and what is made of one. It is read only where the number of the constructor was tested, so no read of it is moved before that test: neither to the start of its join nor to a jump. |
| `given absent` | 306 | Whether an atom is read from such a place. |
| `ways of code` | 313 | The ways of a code that takes its parameter j, p, apart: the arms of its choice on p, or the whole code when it reads parts of p and p itself nowhere, and p always holds a value. None for any other code. The reads of p in it are given. |
| `told tested` | 326 | — |
| `ctor tested` | 331 | — |
| `ctor asked` | 336 | The test of a constructor, with that constructor; none for a test of anything else. |
| `ways built` | 341 | — |
| `way built` | 350 | Way i of the join at l: arm b with the parts of p, parameter j, it reads as parameters. An arm that only goes on to a join with them is that jump, and makes no join; any other becomes a join, given the parameters it reads and the parts. None when a part's place is bound to something else in the arm. |
| `bound besides` | 364 | Whether the place of a part is bound in the code by more than the reads of that part there, `places` those it is read into. |
| `way jump` | 371 | The jump an arm is when it only reads the parts given, each at its own place, before it. |
| `given into` | 378 | Whether part k is given at place q. |
| `params left` | 382 | The parameters of the join a code reads with the parts of parameter j given, in their order. |
| `way made` | 391 | The join of a way, at label l, whose code b takes p apart into the parts given: each parameter at a place of the way (`WayPlace`), given in its code to the place the code reads. The holders are counted by place, and the join reads the same places from the value: as one place, a parameter would be taken for a part that lives in the value. |
| `parts met` | 398 | The parts an arm reads of a value, each number once, at the first place it is read; none where the arm chooses on the value again, as each of its parts is then of the constructor that choice finds. |
| `chooses again` | 403 | — |
| `taken by jump` | 409 | The shapes a value built in view has: the parts of a constructor, of a tuple. |
| `choice left` | 418 | The choice a join keeps: each arm reads its parts of p and goes to its way. |
| `way for rest` | 424 | — |
| `way gone` | 428 | — |
| `jump sent` | 433 | A jump, sent to the way of the value it gives when that value is built in view; the way may be a join written as its ways too. |
| `joins at` | 442 | — |
| `way of value` | 448 | Where a jump with atoms xs goes, and with what: the way whose arm tests the constructor of the value built, else the way of every other value. None when the value is not built in view, or a part is not held as it is read (`may stand for`, as `atom placed`). |
| `built in jump` | 460 | The value built that a jump gives at a place, when it gives one built in view. |
| `atoms alike` | 466 | The atoms of the parts read of a value built with these, when it has every one, held as it is read. |
| `value built at` | 469 | — |
| `way tested` | 475 | — |
| `part alike` | 480 | — |
| type `TaggedJoin` | 494 | ── A join given a value taken apart ── The parameter p of a join, taken apart anywhere in its code: its number and its place; the constructors its choices test, each with the test that tells it, in the order met, whose place in it is the number that stands for them (none for a tuple or a record, read with no test); whether a choice has an arm for every other one; the parts read, by the constructor whose values alone reach them, and those more than one reaches; and the parameters that carry them, each the number and the type of its parts. Two constructors are never there at once, so parts of one number and one type share a parameter, and a type of many constructors takes as many as its widest. |
| type `CtorsHere` | 499 | The constructors p may have at a place of the code: any; the one of the arm around it; in an arm for every other, any but those tested, by their numbers. A choice on all the constructors of a type has such an arm for the last of them, so the arm does not say which one it is. |
| type `PartTaken` | 502 | A part of p read, with the constructors that reach it. |
| type `Taking` | 507 | What a code does with a parameter: a choice on it, by the constructors its arms test with those tests (nothing when one tests something else), with an arm for every other one or not; a part read; any other read. |
| `join tagged` | 511 | The join at l given parameter j taken apart, when its code only takes it apart. A parameter that may hold no value is one only when each jump says whether it gives one: a jump that hands on a slot does not. |
| `hands slot` | 516 | Whether a jump to l hands on, as its atom j, a slot that may hold no value. |
| `tagged by` | 521 | None when p is read in any other way, or when a part is read where any constructor may be while some are tested: what is read there is not known to be of a value that has it. |
| `takes whole` | 529 | — |
| `reached by` | 536 | What reaches the arm of a constructor, and the arm of every constructor but those of a choice. |
| `reached besides` | 540 | What reaches the arm of every constructor but those of a choice. |
| `besides put` | 545 | — |
| `alone put` | 549 | A part the values of one constructor alone reach, put under it. |
| `reached by several` | 556 | Whether the values of more than one constructor may reach a part. |
| `reaches` | 563 | Whether a value of the constructor given reaches a place; Nothing stands for one no choice tests. |
| `part taking` | 569 | A read of a part, as one. |
| `choice taking` | 574 | A choice on the parameter, as those of its cases. |
| `takes others` | 579 | Whether a choice has an arm for every other constructor. |
| `slot put` | 585 | The slot of a part: its number and its type. |
| `part slot` | 589 | The slot of part k of type t: the slots are counted from 1, for 0 is the number of the constructor. |
| `tagged params` | 596 | The parameters of the join: those it had but p; the number of the constructor, when one is tested; one for each slot. Each is a place of p's own (`TakenBy p 0`, `slot named`). |
| `slot named` | 600 | Slot k of the join: every value has it when no constructor is tested, else only some may. |
| `tag given` | 606 | What stands for the constructor, among the parameters or the atoms: nothing where none is tested. |
| `test tagged` | 612 | The test of an arm of a choice on p, on the number that stands for its constructor. |
| `ctor place` | 618 | The number that stands for a constructor; one past the last for every one no choice tests. |
| `other place` | 623 | The number of a constructor no choice tests: one past the last of those tested |
| `jump tagged` | 630 | A jump to it: of a value built in view, its constructor's number and its atoms; of no value (a slot the constructor of a value taken apart before has no part for, which no code reads there), none of its parts; of any other, the value taken apart there, by a choice on its constructor when one is tested. |
| `value sent` | 636 | The jump with x taken apart and the other atoms before it. |
| `built apart` | 646 | The constructor of a value built in view and the parts of it the code reads, each with its atom, when it has every one held as it is read. |
| `ctor of told` | 657 | The constructor that tells a value; none for a tuple, and for a truth value, which is a word already and in no join given a value taken apart (`tagged by` reads constructors and parts). |
| `when others` | 662 | The arm for the constructors no choice tests, where a choice of the join has one. |
| `taken at jump` | 669 | The value x, of the constructor given (Nothing: of one no choice tests), taken apart: each part read into a place of its slot's own. |
| `read before` | 676 | The read of a part of a value taken apart, before the jump that gives it |
| `read at jump` | 681 | The reads have places of their own (`TakenAt`): a parameter taken apart in its turn has a number at its `TakenBy p 0`, and a place has one type. |
| `parts under` | 686 | The parts the code reads of a value of the constructor given, one for each slot: those its values alone reach, then those of the places more than one constructor reaches. |
| `atoms tagged` | 694 | The atoms that stand for the value: the number of its constructor, and for each slot the part of it given, or no value where its constructor has none: no arm reads that slot there. |
| `slot atom` | 700 | The atom of one slot. |

## `lib/middle/opt/opening.ridgun` (181 lines)

| Function or type | Line | What it does |
|---|---|---|
| `open bound` | 27 | The forms a body may have and still be opened at its calls (16 OPT-001: a leaf, a tuple given back, the step of a list): the one number this pass reads. |
| type `Copy` | 32 | What a copy reads: the number of its site, the join its result goes to (none at a call in the last place), and the type of that result. |
| type `OpenEnv` | 37 | What the walk of one function reads: the program with the callees opened so far, the functions that are in a cycle, those gone through whose calls may be opened (`open noted`: worked out once for each function, when its body is what a call would copy), and the set of features the function is written for when it is a version of a round (16 R18: `run chooses`). |
| `calls opened` | 40 | The program with each call of a small function in no cycle replaced by a copy of its body, callees first; the entry of a bounded round is not opened (`calls known`, 16 R19). |
| `openable row` | 45 | Whether a call of a function may be opened, by its row: it is in no cycle, with others or alone, its body is small, and it is not the entry of a round that knows what was asked (16 R19). |
| `copies made` | 49 | One walk of a body: each call that may be opened becomes its copy; `n` numbers the sites. |
| `copies of cases` | 77 | The cases of a choice with the calls opened in each, with the numbering of sites carried through. |
| `copies of other` | 84 | The default of a choice with the calls opened in it, when there is one, with the numbering of sites carried through. |
| `may open` | 91 | The function of a name, when a call of it may be opened: it was gone through and may be (`open noted`), and the run does not choose its code. |
| `is noted open` | 96 | Whether a call of function k may be opened, as its group told. |
| `opens number` | 100 | Whether a call of function k may be opened, in the code of the function the walk is in. |
| `run chooses` | 105 | Whether the run chooses the code of a call: the callee has variants and, in a version of a round, its set holds one of them (the call then goes to it). In a version whose set holds none, the portable definition is the code, and it is opened as any function (16 R18). |
| `site copied` | 112 | The body of a function as a copy at a site, each parameter bound to the atom of the call as the function holds it (the identities read the atom in its place when the two are held alike). |
| `copy bound` | 117 | — |
| `copied` | 121 | The body of a function as a copy at a site. |
| `copied under` | 125 | The same, with what its atoms are in the copy. |
| `copy param` | 139 | A parameter of a function copied at a site: its place in the copy, with the same type. |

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

**Why a call says that a type holds no real (03 section 7; 16 R17; FR-COMP-030 point 1; FINDINGS E873, E940).** Two values are the same when they are one block or the same bits, and equal when
`==` says so, and one real is equal to nothing, itself neither. For a type with no real the two are one question, and the answer ends at a block both sides share; for one with a real every part is read.
A function of any type cannot know which, so its comparison is written with the variables it hangs on (`RowCompared`), and a call says of each variable whether its type is free of reals, where that is known, or
of which variables of its own that hangs (`RealFree`). The function as written reads every part: right for a root nobody speaks for. A copy asks only whether the values are the same, and there is one only where
the function compares, itself or in what it calls. Stage 8 gives an operation a more exact row where its operands are words of one kind, and no other row where it does not
know what they are (`row by words`): not knowing, read as a kind of operand, put every comparison of this rule back to the one that reads every part. Not chosen: a variable taken for a type with a real, as it was (a list is then read whole to be found equal to itself, in every function of any type); one taken for a type
with none (a wrong answer); the runtime asking the block (a list and a tuple do not say what they hold); the fact as a part of how a value lies (a copy for each pair of the two).

**Why reaching goes through operations, and a copy is named by its set (16 R18; FINDINGS E516).** R18 says a loop reaches an operation when its call stands in what the loop repeats, "or in an operation so reached", and that an operation called inside one is the variant "from the F of the version it stands in". So the sets of a round are found through every operation it reaches, in its portable definition and in each variant (`operations reached`), and in the version for F a call of an operation that reaches a choice is the copy of its variant for F (`operation for`, `copies wanted`), in which the operations it calls are known in turn. The copy is that of R7 and R17, one for each pair (function, F): two rounds that reach one operation under one set share its copy, so the key of a copy is its set (`VersionOf m fs`), not its place in the choice of one round, which would make two copies for one pair (the never of `versions`). Not chosen: a copy only of the operations `inline` may open (the page of AES reaches `aes round` through two operations too large to open, so its versions chose at each block, measured: 5 044 ns a page); following ordinary functions too (R18 names operations only, and a function that is no operation is the `Call` of 06 through the choice). A set that holds a set before it is never taken, since the choice takes the first set held, so no copy is made for it (law 7, `sets chosen`); where the sets as data do not show it, the copy stays. The choice reads each word in the record of the thread, where the start keeps the three words of features (common/repr `record features offset`): a word that never changes (R9), so the layout writes a `Fixed` load, a mask and a compare that `read once` (R14) may move, and no entry is called (the entry `cpu_holds` is gone).

## `lib/middle/opt/turns.ridgun` (1238 lines)

`wide turns` (16 R18; FR-COMP-034 point 6, AC-12): a round of a version over rows takes g rows a turn while g or more are left, then one row a turn.

| Function or type | Line | What it does |
|---|---|---|
| `RowValue` | 42 | A value of a turn for its rows: one atom, the same in every row (with the lanes it holds, if any); one word for each row; or one value of lanes holding the lanes of every row side by side, n lanes of the element each (the vector values of M, 06). |
| `RowStep` | 46 | What a parameter of a round is from one row to the next: the same, or a number that goes up or down by a number written, above 0. |
| `RowsWay` | 49 | Which way a number goes from row to row. | 1.1.68.165 |
| `way moved` | 52 | A number moved by another that way. | 1.1.68.165 |
| `LineKind` | 59 | How a statement is written in a turn: for each row, or once when its operands are the same in every row; as the call of an operation; or not at all, so the round keeps one row a turn. |
| `RoundParts` | 63 | A round as a turn reads it: the statements before its test, the test and its cases, the statements of the arm that goes on before its call of the round. |
| `Widening` | 68 | What a turn is written from (the program, the target, the set of the version, the rows of a turn: before the width is worked out, the largest `by`) and what it has written (the next free site, the value of each place for the rows, the parts of lanes cut out for one row, the statements). |
| `TurnMade` | 74 | A round written as turns, and what its entry must have asked for them (16 R19): that each number that moves is a word, and that a tensor written and another the round names are two blocks (`blocks asked`). The turn is written with sums of 64 bits, the way left and the places of its last row, and only of words are they what they stand for: of a number near the end of 64 bits the place of the last row comes out below 0, and below every size. | 1.1.68.173 |
| `wide turns` | 79 | Each round of a version written as a turn of several rows when it is one (`turn of`), then the copies for g rows its turns call (`rows copies wanted`). |
| `turn of` | 86 | A function whose name holds a set, that is no round of one row and has none yet, as a turn of g rows (`rows of turn`) when it is one; any other function as it is. |
| `row round name` | 91 | Whether a name is that of a round of one row (`RowOf`). |
| `turn kept` | 100 | The round written as a turn in place of the version, and its round of one row added, when the entry of the round asked what the turn needs (`TurnMade`). Each round a turn can be made of has a bounded copy, whose entry did, and which takes the turns; the round as it is, run when the entry refuses, goes one row a turn. |
| `entry asked all` | 106 | Whether the entry of the round asked each of these facts. | 1.1.68.165 |
| `one row round` | 113 | The round of one row a turn: the body of the version as it was, its calls of itself calls of it (`calls sent`). |
| `widest within` | 236 | The largest `by` of the variants of one operation within a set. |
| `widest by` | 118 | The largest `by` among the variants within a set of the operations a body reaches (`operations reached`); one where none says `by`. |
| `turn width` | 124 | The rows of a turn (16 R18): the largest `by`; where none says `by`, `width fitted` for the rows the target keeps in flight (`tg_turn_rows`) and the widest level of the set; one with no such level. |
| `width fitted` | 132 | The widest form for several groups (8, 4, 2) not above n rows in flight whose rows keep no more vector registers of a level than it has (`registers asked`); one row at least. |
| `group forms` | 138 | The forms the processors have for several groups, widest first: 8, 4, 2, 1 (16 R18). |
| `registers asked` | 143 | The registers h rows keep: the groups the same in every row once, those of a row h times, side by side in registers of the level's width. |
| `groups alive` | 158 | The bytes of groups alive at once in a row of the code the turn runs: of those the same in every row (with the most of those of an operation called), and the most of those of a row alive at once along the statements. A call of an operation counts with the operation's own most added to what is alive across it (`called alive`), the same whether the code stands in the round or behind a call; a row of a tensor that stays is in memory, no register (`row in memory`) (16 R18; FINDINGS E542). |
| `places moving` | 170 | The parameters of a round that change from row to row. |
| `row in memory` | 175 | With the statements that are a row of a tensor the same in every row, a statement that reads one at a place the same in every row, or reads such a row as other lanes. |
| `called alive` | 184 | The two counts of the operation a statement calls, as its copy for g rows runs its body; none for another statement or an operation being counted. |
| `operation alive` | 191 | The two counts of an operation's body: its lanes and words one for each row, its tensors the same in every row. |
| `tensor typed` | 194 | Whether a type is a tensor. |
| `line varies` | 200 | The places that change from row to row, with the place of a statement that reads one. |
| `RowAlive` | 207 | The groups of a row alive at a point, each with its bytes, and their sum, kept as they come and go: a statement costs the values it reads, however many are alive. | 1.1.68.175 |
| `group alive` | 209 | A group of a row alive from here, its bytes added; one alive already stays as it is | 1.1.68.175 |
| `group gone` | 214 | A group no longer alive, its bytes taken away | 1.1.68.175 |
| `alive before` | 223 | Walking back over a statement: the groups of a row alive before it (`RowAlive`), and the most bytes alive at once so far, a call counting those alive across it with the most of a row of the operation it calls. Only what the statement makes and reads changes. |
| `group asked` | 229 | A place read as a group of a row, alive before the statement; any other atom changes nothing | 1.1.68.175 |
| `wide variant` | 240 | The variant `by g` of the operation a call runs, within the set, when it has one. |
| `operation named` | 246 | The operation a call runs one of: the portable definition a variant, or a copy for a set, is of. |
| `round widened` | 256 | The turn, when the body is statements, then a switch of which one arm is statements ending in the call of the round and no other arm calls it. |
| `round parts` | 262 | The parts of a round of that shape, and what its call of itself gives. | 1.1.68.165 |
| `turn tried` | 274 | The turn, when each parameter is the same or a number moved by a number written in the call of the round (FR-COMP-034 point 6: no group goes round), the rows left are a count (`count left`), the tensors written are written apart (`blocks asked`), and `turn width` gives more than one row; with what its entry must have asked. |
| `tensors asked` | 285 | What the entry of a round of a version asks of its tensors, so that the round may go several rows a turn; nothing when it cannot. | 1.1.68.165 |
| `RowsLeft` | 523 | What the rows left are (16 R18, "while g or more are left"): the test of the round compares a number that moves with a value that stays, and the arm that calls round is taken while the comparison holds. The number (`left_moves`) goes to the value (`left_goal`) by `left_step` a row, up or down (`left_way`), and one more (`left_slack`) for a comparison that holds at the value itself; so g or more rows are left when the way between them is above g - 1 steps. The place of the test names the statements the turn asks with. |
| `count left` | 525 | The rows left, when the test of the round compares a number that moves by one with a value that stays and the arm that calls round is taken while it holds. |
| `arm taken when` | 538 | The truth the arm that calls round is taken on: the test of its case, or the other truth when it is the arm no case names. |
| `case truth` | 544 | — |
| `truth turned` | 549 | — |
| `order held` | 555 | The comparison that holds while the arm that calls round is taken: the one tested, or its denial. |
| `order denied` | 560 | — |
| `order swapped` | 570 | The comparison with its operands the other way round. |
| `left of order` | 579 | The rows left of a comparison of a number that moves and a value that stays, on either side. |
| `number moved` | 586 | The way an atom that is a parameter moves, up when its row adds, and by how much; nothing for one that does not. |
| `step of param` | 591 | — |
| `stays at entry` | 597 | A value the round has when it starts and never changes: a constant, or a parameter that stays. |
| `left by order` | 605 | The rows left for a number q going by s up while below n (n − q), or down while above it (q − n); one more when the comparison holds at n itself, and as many when it holds until q is n: a number that goes by more than one may pass n and go on, so of that one the rows are not known. |
| `RowKnown` | 618 | What the build knows of a value in a turn, as a value the round has when it starts: an atom (a constant, a parameter that stays); an ask of the shape of such a tensor (R6, R14); or a number q that moves by d a row, up or down, plus a constant, so that row j has q + o + d * j. |
| `Guard` | 622 | A condition the test of a turn asks: the places of its rows inside a size, a count at or above a number. |
| `TurnKnown` | 627 | What is known along the statements of a turn: the value and type of each place, the conditions asked, the operations walked through. |
| `known started` | 629 | What is known when the round starts: each parameter that stays an atom, each number its own count. |
| `param known` | 632 | — |
| `way sign` | 641 | What a count that goes up, or down, by one adds each round. | 1.1.68.165 |
| `fact of` | 645 | What is known of an atom: its place's, or a constant. |
| `constant known` | 652 | — |
| `known at start` | 658 | Whether a known value can be had when the round starts: an atom or an ask of a shape. |
| `index known` | 665 | — |
| `lines known` | 672 | The statements of a turn in order, each with whether it can stop given what is known; the conditions of the test of the turn gathered. |
| `line known` | 676 | — |
| `place learned` | 680 | — |
| `value learned` | 683 | What a statement gives that is known: an atom used, an ask of a shape, a number moved by a constant. |
| `shape known` | 690 | — |
| `moved known` | 696 | — |
| `stop known` | 705 | Whether a step can stop given what is known: a row that stops, a read or write at places not known, a look up in a table of no known count, a check of sizes, an operation whose body has such a step. A step whose places are known adds its conditions to the test of the turn instead. |
| `row known` | 718 | A row read or written below a count: nothing is asked of it when the entry of the round asked it (`place asked`). | 1.1.68.165 |
| `size of known` | 724 | The size a value known at the start is, as the entry of a round asks it. | 1.1.68.165 |
| `row stops` | 733 | A row stops when the registry says it may, but for an operation of the table of scalars giving a word, which never stops. |
| `word given` | 739 | — |
| `axes known` | 747 | A read or write at places: each place at an axis known, asked inside the size of that axis. |
| `axis known` | 752 | — |
| `axis size known` | 761 | The size of axis j of a: the one its type writes, else asked of the list or the tensor. | 1.1.68.172 |
| `place asked` | 767 | Whether the entry of a bounded round asked place x inside size s (16 R19): the turn then asks nothing of it. The place is a number that moves, or one beside it. The place is a number that moves, or one beside it. |  |
| `size known` | 772 | — |
| `table known` | 777 | A look up of a group of whole numbers with no sign: the count of the table asked to hold every value of a lane. |
| `values held` | 784 | How many values a lane of such a group holds (256 for a byte). |
| `byte values` | 791 | — |
| `call known` | 799 | An operation: the body the turn runs for it (its variant `by g`, else its first definition), walked with each parameter known as its argument. |
| `body known` | 805 | — The body is read after the identities (`simplify function`) and with a call in the last place given back (`lines given back`), the code its copy for g rows is written from: a step that can stop is judged on the code that runs, not on what the identities take away (FINDINGS E531). |
| `argument known` | 814 | — |
| `turn written` | 826 | The round of turns: a turn of g rows while g are left, then of half that, down to two; else the round of one row; each written by `turn of rows` from the site the wider left. In a round that knows what its entry asked, the round of turns knows it too of the number of each row (`rows known`). |
| `rows known` | 837 | What the entry of a bounded round asked of a number that moves, said of the number of each row of a turn after the first (16 R19 with R18): the number of row j is the number moved j times, and the turn runs only when its rows are left, so it is a value the number takes in a round. The places of the rows are made in the turn alone, so the facts hold wherever they are read. |
| `row facts` | 840 | The facts of one parameter that moves by one, said of the numbers of the rows of a turn. |
| `fact at row` | 849 | The fact k of parameter q said of the number y of a row, a place; nothing when k is of another parameter. |
| `widths halved` | 857 | The widths of the turns of a round of turns of g rows: g, then each half down to two. |
| `turn of rows` | 868 | A turn of h rows before the narrower turns: the statements of the rows, each number moved by h, the round called again, the test before it leading to the narrower turns, which are the code of a join of their own so each test jumps to one copy. |
| `turn rows` | 883 | The statements up to the last that can stop row after row, the rest for the g rows at once; none when a statement acts. |
| `lines to last stop` | 890 | The number of statements up to the last that can stop, that one with them; none when none can. |
| `stop index` | 893 | — |
| `rows kept` | 900 | Statements row after row: row j's in their order, then row j + 1's; then the value of each for the rows. |
| `row kept` | 905 | — |
| `rows so far` | 910 | — |
| `rows valued` | 917 | — |
| `TurnAsk` | 925 | A test of the turn: the statements it needs and the truth it asks. |
| `turn asked` | 932 | The turn: g or more left, then each condition in the order the statements asked them, each leading on when it holds and to the narrower turns (at last the round of one row) when it does not. |
| `count ask` | 940 | — |
| `guard asks` | 950 | — |
| `index lines` | 961 | The lowest and the highest place of the rows of the turn: a number's first row and its row g − 1, the lower first. |
| `least end` | 970 | — |
| `most end` | 975 | — |
| `index low` | 980 | — |
| `index high` | 985 | — |
| `count lines` | 991 | — |
| `count atom` | 996 | — |
| `param by row` | 297 | What a parameter is from one row to the next, by what the call of the round gives it: itself, or an add or a take away of it and a number written, above 0 and at most `word margin`. |
| `lines by place` | 308 | The right side that makes each place. | 1.1.68.175 |
| `word number` | 311 | Whether a type is a word of an `Int`. |
| `counter moves` | 316 | A number moved by one: an add or a take away (`row moves`) of the parameter and one. |
| `way of row` | 324 | The way a row moves a number by another: up when it adds, down when it takes away; any other row moves none. | 1.1.68.165 |
| `TurnNames` | 332 | What the statements of a turn name: the first place of each number made (`FirstMade`), the numbers beside those that move, the type of each place, the atoms named other than for a shape with their rows, where each block came from (`block origins`), and what makes each place. | 1.1.68.165 |
| `blocks asked` | 341 | What the entry of the round asks so that the statements of a turn may run for all its rows each, one statement after the other: a tensor of write is named by one statement alone but for its shape, or by each at the row of the counter (16 R18): one that moves, or beside one, the same in all of them. Then no row of the turn reads what another writes, as each number of a row is another row of the tensor (`LanesRead`), and in one row the statements keep their order. A row whose number stays is every row's, so what one row wrote the next reads: such a round goes one row a turn. The same holds of another tensor the statements name, which may be the same block under another name: it is known here to be another (`known apart`), or named at that same row, or asked at the entry to be another (`TwoBlocks`). None when a tensor can be neither. | 1.1.68.165 |
| `turn names` | 352 | What the statements ls of a round of f name: the row each place holds, the type of each, and the places that stay through the rounds. | 1.1.68.165 |
| `flat asked` | 364 | The facts of every pair, each once; none when a pair has none. | 1.1.68.165 |
| `rows of atom` | 370 | The rows of an atom the statements name. | 1.1.68.165 |
| `told apart` | 376 | What is asked of tensor x, written, and of tensor y, so that no row reads or writes in y what another row writes in x: nothing where they are known to be two blocks, where both are named at one row of the counter, or where y is what a statement gives of the tensors it names, each asked in its turn; else that they are two, when both are given to the round and stay. None when it cannot be asked. | 1.1.68.165 |
| `two blocks` | 385 | The fact of two tensors, one for both orders: each may be written, and asked beside the other. | 1.1.68.165 |
| `tensor staying` | 391 | Whether q holds one tensor through all the rounds, so that asking of it before the first is asking of it in each. | 1.1.68.165 |
| `gives operands` | 398 | Whether a place is what a statement of the turn gives of its operands alone: an operation on groups, a name for a value, or a tensor given other axes. | 1.1.68.165 |
| `rows beside` | 406 | Whether two tensors are both named at one row of the counter, of as many lanes. | 1.1.68.165 |
| `row like` | 412 | Whether a row lies where another does in a tensor on the same data: whatever count each is checked below. | 1.1.68.165 |
| `tensors touched` | 419 | The places whose blocks a statement reads or writes: every value on the heap it names, but for a shape, and for a list of which it reads an item that is no block. | 1.1.68.165 |
| `blocks among` | 426 | The places of some atoms that hold a value on the heap. | 1.1.68.165 |
| `block place` | 430 | The place of an atom that names a block; a number, and a place that holds none, give nothing. | 1.1.68.165 |
| `block held` | 436 | Whether what q holds lies on the heap. | 1.1.68.165 |
| `NumberMake` | 442 | What a number is worked out from: an operation of the table of scalars on atoms, or a size read. Two of one make are one number. | 1.1.68.165 |
| `FirstMade` | 445 | The makes met so far, each with the place first made so, and that place for each place made so again. | 1.1.68.165 |
| `number noted` | 449 | The makes with that of one statement more, its operands each by the first place made as it was: so a number is met once, however many are worked out from it. | 1.1.68.165 |
| `number make` | 457 | What a right side works out, when it is a number two places may have been worked out alike. | 1.1.68.165 |
| `make key` | 464 | The number a make is found by in the table. | 1.1.68.165 |
| `RowNamed` | 471 | A row of a tensor a statement reads or writes: where its rows lie, its number, their count, each by the first place made as it was; and the lanes of a row. | 1.1.68.165 |
| `line names` | 475 | The atoms statement l names other than for a shape, each once more in its row of the table, with the row of it the statement reads or writes when it is a tensor of rows. | 1.1.68.165 |
| `lanes of line` | 481 | The lanes of the row a statement reads, which are its value, or writes, which are its last operand; none of any other statement. | 1.1.68.165 |
| `row met` | 490 | The row of x a right side reads or writes; none when it takes x another way. | 1.1.68.165 |
| `one row named` | 497 | Whether the statements that name a tensor are one, or all name one row of it, the row of the counter. | 1.1.68.165 |
| `row of counter` | 504 | Whether a row is that of the counter: a number that moves, or one beside it. | 1.1.68.165 |
| `tensor of write` | 509 | The tensor a write of an element or of lanes writes. |
| `rows started` | 1003 | The value of each parameter for the rows: itself when it stays; the number of row j, the parameter moved j times, when it moves. Parameter i takes the sites from s + i * g. |
| `counter rows` | 1009 | The numbers of one parameter for the rows. |
| `counters advanced` | 1019 | Each number moved by the g rows of the turn, parameter i at site s + i. |
| `counter advanced` | 1024 | One number moved by g. |
| `turn arguments` | 1031 | The arguments of the call of the round after a turn: a parameter that stays, itself; a number, itself moved by g. |
| `argument moved` | 1034 | One argument of that call. |
| `line widened` | 1041 | A statement written for the rows, while the turn holds. |
| `line in turn` | 1049 | A statement whose operands are the same in every row written once; the call of an operation opened (`call in turn`); any other one statement on the lanes of the rows side by side when it has a form for them (`many rows`), else one for each row. |
| `line kind` | 1058 | How a statement is written in a turn: one that changes nothing, for each row (or once). |
| `acting kind` | 1065 | A statement that may act: the call of an operation; one that may only stop the run (a row that does not act, a read, a check of sizes) or writes a tensor, for each row; any other keeps one row a turn. |
| `row acts` | 1079 | Whether a row of the registry acts. A row the registry lacks is refused by the verifier of M after this stage (`row unknown`); until then it is taken as acting, which makes no turn. |
| `in every row` | 1084 | Whether a value is one atom for every row. |
| `value of` | 1090 | The value of an atom for the rows: of its place, as the turn wrote it; a constant, the same in every row. |
| `line put` | 1098 | The turn with a statement written last at a new place, under the next site. |
| `line at` | 1101 | The turn with a statement written last at the place given. |
| `newest place` | 1105 | The place of the statement `line put` wrote last. |
| `once written` | 1109 | A statement once, its operands the same in every row. |
| `atom at row` | 1116 | The atom of a value at row j: the atom of every row, the word of the row, or the lanes of the row cut out (`slice cut`). |
| `rhs at row` | 1124 | A right side with its operands at row j; one that reads a value of fewer rows is a fault of this stage, said where the statement stands. | 1.1.68.176 |
| `slice cut` | 1130 | The lanes of row j of a value of the rows side by side, picked out once (`LanesOf` the value and j). |
| `each row written` | 1137 | A statement for each row, its operands at that row; then the value of the rows (`row value`). |
| `one row written` | 1143 | The statement for row j. |
| `row value` | 1150 | The value of the rows a statement wrote one each: their lanes joined side by side (`rows joined`); for a statement that gives nothing, the first; else their words. |
| `rows joined` | 1159 | Values of lanes joined two by two, each pair one pick of two groups, until one value holds them all; one left over goes on to the next pairs. |
| `two by two` | 1169 | The items of a list two by two, and the one left over. | 1.1.68.176 |
| `pair joined` | 1173 | One pick of two groups. |
| `pair lanes` | 1176 | The lanes of a pair. |
| `many rows` | 1188 | A lane operation with a form for the rows side by side as one operation (`wide written`); a tensor, a counted value or a block for each row: none; anything else for each row. |
| `wide form` | 1198 | Whether a lane operation on the rows side by side is one operation on all their lanes: done at each lane alone (the table of scalars, a cut, a look up in a tensor the same in every row), the bytes of a group read as other lanes, or an instruction with a form for g groups at once (`cpu form`) whose words are the same in every row; or a pick whose operands are lanes of each row and whose positions lie within them (one pick on all the rows, `rows picked`). A read, a write and lanes given are done for each row. |
| `words alike` | 1210 | Whether a value is no word of each row. |
| `cpu form` | 1221 | Whether an instruction is one on the lanes of the g rows: the processor has its form for the groups one register of the version's level holds of them (`bytes held`) and the set of the version holds every need of that form; the writer holds the lanes as those registers and writes the form once for each (16 R18; ASSUMPTIONS A193). |
| `bytes held` | 1229 | Of n bytes of lanes, those one register of the level of the version holds; all of them in a version with no level. |
| `turn possible` | 1238 | Whether a round takes a turn of several rows with a set, as `turn of` writes it for a version of that set (16 R18, the sets of the wider forms). Asked before the rounds have their bounded copies, of the shape alone: what a turn needs of its entry is asked where one is kept (`turn kept`). |
| `wide written` | 1245 | A lane operation once on the lanes of every row (a pick with its positions moved to their rows, `op widened`): lanes the same in every row repeated, a word of each row spread over the lanes of its row (`operand widened`). |
| `op widened` | 1258 | The operation on the lanes of every row: a pick with its positions moved to their rows; any other wide operation as it is. |
| `lanes a row` | 1267 | The lanes a row has of an operand of a lane operation: those of its rows side by side, or those of the group the same in every row; a word has none. |
| `lanes of rows` | 1274 | The lanes a row has of each operand; none when one of them has no lanes. |  |
| `picks inside` | 1278 | Whether every position of a pick is a lane of its operands, which have ns lanes a row. |  |
| `rows picked` | 1285 | The positions of a pick on g rows side by side: for row j, position q of the row's operands is q's place in its operand, in row j of that operand's rows, which stand after the rows of the operands before it. |
| `row place` | 1290 | Position q of row j; past the operands no lane, which the verifier of M refuses (`wide form` asks first). |
| `operand widened` | 1296 | An operand made lanes of the rows: lanes repeated, or words spread. |
| `operand atom` | 1302 | The atom of an operand of the wide operation. |
| `lanes repeated` | 1309 | The lanes of a group, g times. |
| `atom copies` | 1314 | An atom n times. |
| `call in turn` | 1324 | The call of an operation: its variant `by g` opened for the rows (`body opened`) when the set holds one; else one call of the copy for g rows of the code the call runs (`rows copy called`); none when that code has no copy, so the turn is not made at g (16 R18). |
| `rows copy` | 1340 | The copy for g rows of the code a version for set fs runs for a call of m: m's body after the identities, written for the g rows by the four lines from parameters that hold the rows side by side, its value the lanes of the rows; one for each (operation, set, g), named `RowsOf m fs g`. None when m is no operation, or a parameter, its value or a statement has no form for the rows. |
| `lines given back` | 1347 | The statements of an operation's body and what it ends with: a call in the last place is a statement whose value is given back (the same code), at a place above the sites of the operation; so the judgement of a call and its copy for g rows read a body that ends in a value. |
| type `RowsParam` | 1355 | A parameter of a copy for g rows: its parameters, the place the body reads, and its value there. |
| `rows copy of` | 1357 | The copy, when every parameter has a form for the rows, its value is lanes, and its body is statements that give a value and write no tensor. |
| `rows param` | 1366 | Parameter i held for g rows: lanes as the lanes of the rows side by side, a word as g words (at the sites below the first site of the body), a tensor as itself, the same in every row. |
| `rows body` | 1377 | The statements of the operation written for the rows, and its value. |
| `rows value` | 1388 | The value of the copy: the lanes of its rows side by side; lanes the same in every row, repeated for each row. |
| `rows copy called` | 1399 | The one call of the copy in a turn, the place of the call the lanes of the rows side by side; none when an argument has no form for it (a tensor not the same in every row). |
| `argument rows` | 1416 | An argument of the copy: lanes of the rows side by side; lanes the same in every row, repeated; a tensor the same in every row; a word of each row, or the same word g times. |
| `rows wanted in` | 1430 | The copies for g rows a body calls that the program does not have. |
| `rows missing` | 1433 | Whether a name is a copy for g rows the program does not have. |
| `rows copies wanted` | 1439 | The program with each copy for g rows that is called and missing, and those its copies call. |
| `body opened` | 1452 | An operation opened for the rows: its body, its calls sent by the set (`operations sent`), written with each parameter the value of its argument; the place of the call the value it gives. None when the body is not statements that give a value, writes a tensor, or has a statement with no form for the rows. |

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
| `Fact` | 44 | A fact the entry asks, and whether a step of it runs in the last round too (before the test, or in an arm that does not call the round), so that it is asked up to the count of rounds; else up to one less. |
| `Bounds` | 48 | What a round is bounded by: what each parameter is from one round to the next, the rounds left, and the facts its entry asks. |
| `bounded rounds` | 50 | — |
| `round bounded` | 56 | A round its count bounds, written as its entry beside its bounded and its checked copies; any other function as it is. A copy (bounded, checked, or of one row a turn), a function that knows what an entry asked, and a round already bounded are not bounded again. |
| `copy for round` | 63 | — |
| `round copy` | 71 | A copy of the round under name m, its calls of itself calls of the copy, knowing what the facts say. |
| `bounds found` | 81 | The round as a turn reads it (statements, a test, one arm that calls the round), the rounds left a count, and a fact to ask. The arm may choose again, and call the round at the end of each choice: the counter is a number every one of those calls moves by the same. Each parameter is the same, a number that moves, or a state the body replaces (06, `recursion shape`): a state has no step and no fact, as R19 bounds a round by its counter whatever else goes round in it. |
| `steps by place` | 95 | The steps of a round by the place of their parameter. |
| `line at` | 98 | — |
| `round called` | 104 | The arguments of a call of the round at the end of a path. |
| `steps sent` | 110 | What one call of the round gives each parameter, put with what the others give it, by its number. |
| `steps given` | 115 | The parameters that are the same or a number moved by one, with their step; a state is left out. |
| `step of all` | 119 | The step every call gives. |
| `step within` | 126 | The step of the calls that move it, the others giving it back the same: it then takes values between its first and that moved by the step in every round, which is what a fact asks of it. |
| `every round` | 134 | The statements every round runs, each with whether the last one, which does not call the round, runs it too: those before the test, and those the arm that calls the round starts with. |
| `facts of` | 145 | The facts of a round: each number that moves stays a word, and each that stays and that every round reckons with is one (`words reckoned`); then, for each statement of the body, a place at such a number on an axis of a tensor that stays, and its sum or difference with a word that stays; then the places beside such a number that every round reads or writes. A place beside it that only some rounds reach has as a rule a test of its own before it (the next item, if there is one): asked at the last value it fails, and the round would keep every test for one that never stops it. A fact asked by several steps is asked once, up to the count when one of them runs in the last round. |
| `words reckoned` | 159 | The numbers that stay among the operands of an operation on whole numbers. Asked at the entry, none of them is tested in each round, in the test of the round above all; the regions of a map bring theirs (its count, where its rows lie). |
| `word stayed` | 165 | The place of an atom, when it is a whole number that stays. |
| `is moved` | 170 | — |
| `at the number` | 176 | Whether a fact is of the number itself, not of one beside it. |
| `step facts` | 186 | The facts one statement asks, each marked as running in the last round unless the arm that calls the round has it. |
| `rhs facts` | 193 | The facts a right side asks, by the numbers beside those that move (`numbers beside`) and the sizes the round reads. A row is asked inside the count it is checked below. |
| `number itself` | 203 | Whether a place is one of the numbers that move, itself. |
| `is staying` | 206 | — |
| `size staying` | 210 | Whether a size is the same in every round. |
| `word staying` | 216 | — |
| `axes facts` | 220 | The places at a number that moves, or beside one, on each axis of t. |
| `axis fact` | 223 | A place at a number that moves, or beside one, on axis j of tensor t. |
| `place fact` | 228 | — |
| `sum facts` | 235 | A sum of a number that moves and a word that stays, either way round; its difference, the number first (the word less the number may be one past the words). |
| `facts once` | 244 | Each fact once, in the order they are met; one of several statements is asked up to the count when it is for any of them. |
| `entry asked` | 255 | The entry: the rounds left, asked not below 0 (else the first and the last value of a number would change places) and few enough that no number passes 64 bits on its way (`few rounds asked`), then each fact at the first and the last value of its number, in order; each test leads on when it holds, and to the checked copy when it does not; past them all, the bounded copy. Places from the free site of the round: five for the count, then sixteen for each fact. |
| `few rounds asked` | 272 | The rounds asked few enough that the last value of each number is the one its steps give. A number goes its pace in each round, and a product of the two past 64 bits may give a last value inside every size the entry asks while the values between are outside. For a pace up to the step of the counter the count itself says it: the rounds times that step are the way of the counter, a number. A last value past 64 bits by its sum alone is no word, so the ask of the word refuses it. |
| `pace of` | 278 | How far a number goes in each round; 0 for one that stays. |
| `rows counted` | 286 | The rounds left into place n (d and e its own): the way from the number to the value it goes to, with the slack of the comparison (one when it holds at the value itself), in steps of the number, a part of a step being one. |
| `fact asks` | 299 | The asks of one fact, from site s: the last value of its number (`number ends`, sites s and s + 1), then its condition at both values, from site s + 2. |
| `condition asks` | 307 | The condition of a fact at the lowest and the highest value of its number: both words as far from the ends of the words as a number beside one may be (`word margin`), one of them when the number stays; both, moved as the place is, inside the size of the axis; the sum and the difference of each with the word, words. Sites from s: four, four, twelve; one for two tensors. |
| `size put` | 320 | The atom of a size, read into place q when it is that of an axis. |
| `number changed` | 327 | Operation o of a number and one written, at place q, and the atom that has it: the number itself, with no statement, where the one written changes nothing (`none`: 0 of a sum, 1 of a product). |
| `lines first` | 333 | Statements before the first ask; none when there is no ask, as nothing then reads them. |
| `number ends` | 340 | The statements of the last value of number q, and its lowest and its highest value: q moved by its step times the rounds left (one less when no step of the fact runs in the last round), at sites s, s + 1 and s + 14. |
| `word asks` | 356 | A number a word at least d away from each end of the words (sites s and s + 1). |
| `order asked` | 360 | A comparison of a and b as a truth value at site s. |
| `summed asks` | 366 | The sum (or difference) of each end of a number with word w, both words (sites s to s + 5). |

## `lib/middle/opt/rounds.ridgun` (635 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `ParamRole` | 30 | What each self call gives a parameter: the parameter itself, a value of it and constants alone, or a value the body makes. |
| `fused program` | 32 | The program with each function that calls itself only in the last place split into an entry and a round when that gains, the others unchanged. |
| `recursion shape` | 36 | For each parameter, its role in the self calls of the function. |
| `role at` | 42 | What every self call gives parameter i of a function: itself, a value of it and constants, or a value the body makes. |
| `counted from` | 52 | A value of q and constants alone: q, a part of it, or, for a word, an operation whose operands are such values or constants. An operation on a counted value gives a new value (every result of the runtime is new): a state. |
| `is constant` | 68 | Whether an atom is a constant of the program, not a variable. |
| `only tail` | 80 | Whether every self call is the last act, and no value of the function itself is made in it. |
| `not last self` | 83 | The mark of a form that calls the function itself not in the last place or makes a function value of it. |
| `entry and round` | 99 | The function, or its entry and its round when every self call is last and a state is counted, a part can be read once, or whether two tensors are apart can be asked once (`guards kept`); the round carries as lanes the groups it reads so (`lanes carried`). |
| `lanes carried`, `hand env`, `group param`, `carried if`, `group kind`, `whole read kind`, `going read`, `tensor read`, `param laned`, `whole reads laned`, `lanes named`, `tensor where read`, `code reads` | rounds.ridgun | A parameter of a round that the round reads as the whole lanes of one group crosses the round as those lanes (`LanesIn`) when every call of the round hands it a tensor the body made of lanes of that group and shares with nothing else, and no path that goes on to a call of the round reads it as a tensor; its reads of whole lanes are the lanes; a path that leaves the round makes the tensor where it first reads it, before a join whose code reads it. |
| `handed to round`, `calls handed`, `group let`, `lanes read before`, `group atom`, `lanes at hand`, `made lanes`, `changed besides round`, `statement changed besides`, `unread made dropped` | rounds.ridgun | The calls of the round in the entry and in the round hand each group carried as the lanes its tensor was made of (else read from it, at `Handed Returned j`), when no statement other than a call of the round changes or shares that tensor; a tensor made of lanes that nothing reads then is not made. |
| `HandLet` | rounds.ridgun | 418 | A read of lanes before a call of the round: its place, its lanes, the read. |
| `let typed` | rounds.ridgun | 393 | The place and the type a `Let` sets. |
| `held type of` | rounds.ridgun | 397 | The type of a place held with its type. |
| `paired roles` | 107 | The roles of the parameters of a function, each with its parameter. |
| `state counted` | 111 | Whether a parameter is a state each round makes anew and is held as a counted value. |
| `same places` | 115 | The places of the parameters that every self call gives back unchanged. |
| `same place` | 118 | The place of a parameter whose role is the same, as a list of zero or one place. |
| `read once` | 124 | The parts read at the start of the body, before any choice, from parameters that stay the same or from parts read so: each round reads the same word, which cannot change. |
| `entry of` | 136 | The entry: the body, whose self calls go to the round with the parts read once. |
| `round of` | 142 | The round: the parts read once are parameters, and its self calls go to itself; it keeps what the function it is written from knows, for the parameters still its own (16 R19; FINDINGS E541). |
| `without reads` | 147 | The body without the lets at its start that read the parts moved to the entry. |
| `round named` | rounds.ridgun | 159 | The round f under name m, its calls of itself calls of that name. |
| `guards kept` | 176 | The pairs of parameters a round is guarded for and gives back the same, each once: the tensor a loop writes in place and one it must be apart from. |
| `guards let`, `guards out`, `param holding`, `pair once` | rounds.ridgun | The pairs of one statement, of one output of a loop; the place of a parameter among the parameters; a pair put once, in either order. |
| `apart entered` | 201 | An entry and its round, with the copy of the round that has no guard for the pairs (`ApartOf`): the entry asks each pair at its start and each of its calls of the round goes to the copy when every pair is apart, else to the round as it is. |
| `guard named` | 230 | A guard given its place among those of a round, once. |
| `carried by` | 339 | The groups a round carries by the number of the parameter each is. |
| `tensor put` | 353 | The tensor of a group laid before each statement that reads it whole; a join whose code reads it has it laid before the join. |
| `CodesReading` | 365 | Whether a body reads a place anywhere, and the joins met so far whose code does: found in one walk, so no code is read again for each join around it. |
| `codes reading` | 367 | Whether a body reads a place anywhere, with the joins whose code does: one walk, the joins of the inside put in as it goes. |
| `kid reading` | 375 | The walk of `codes reading` over one body under a statement, joined to what was found. |
| `join noted` | 380 | A join put among those whose code reads the place, when its inside does. |
| `pair asked`, `param atom`, `calls parted` | rounds.ridgun | The question of one pair at the start of the entry; the atom of a parameter by its place; every call of the round in the entry behind the answers. |
| `guards named`, `guards left`, `out parted` | rounds.ridgun | The pairs as the round names its tensors; the body, and one output of a loop, without the guards the pairs answer. |
| `CarriedGroup` | rounds.ridgun | 255 | Parameter `cr_index` of the round, at place `cr_place`, carried as `cr_lanes` lanes of `cr_elem`. |
| `TensorUse` | rounds.ridgun | 259 | Whether a path goes on to a call of the round, and whether such a path reads the parameter as a tensor. |
| `HandEnv` | rounds.ridgun | 264 | What handing the groups to a call of the round reads: the round, the groups carried, the value and the type of each variable of the body, and the variables a statement other than a call of the round may change or share. |
| `calls sent` | 163 | Every self call of n sent to `to`, with the parts read once after its arguments. |
| type `RoundCost` | 469 | For a function that calls itself, what a round pays beyond its own work, each with its place: the self call is not the last act; a call of a function that was not opened; an application of a function not known; a block reserved (a value made that took no block); a holder asked at run time. An empty list is "one loop". The driver prints it; no stage does. |
| `round costs` | 475 | For each function that calls itself, what a round pays beyond its own work. |
| `told costs` | 482 | What `ridgunc steps` tells: each function of the file that calls itself, with what a round pays in the program of the build when the build reaches it, else in the program of every function of the file (E427). One line for each function written in the file (`one line each`). |
| `one line each` | 491 | One line for each function of the file: the names stage 8 makes of one function (a copy for each kind of elements, a version for a set of features) are that function. Of those that call themselves, the function as written when it is one of them, else the first in the program: the copies differ in the kinds and the sets they run on, not in the calls they make (E551). Why not a line for each copy: the line names the function as written, so two lines of one name say nothing more and the check of the command line asks one. |
| `first told` | 496 | The walk of `one line each`: a name is told when no name of its function was, and it is the function itself or the function has no line of its own. |
| `is own name` | 505 | Whether a name is the function as it is written, not a copy stage 8 made of it. |
| `built costs` | 510 | The costs of a function in the program of the build, or those given when the build does not reach it. |
| `first costs` | 513 | The costs of the first line found, or those given. |
| `costs of a round` | 517 | What a round of a function pays, gathered from every form of its body. |
| type `RoundPaid` | 473 | What the paths of a body pay: whether one reaches a call of the function itself, and what the statements on such paths pay. |
| `round paid` | 521 | The walk of a body: a statement pays when its path goes on to a call of the function itself; an arm that ends otherwise is the last round and pays once; a jump reaches the call when the code of its join does (E423). |
| `join reaching` | 535 | The joins whose code reaches the call, with one more when its code does. |
| `let paid` | 542 | A statement with the path after it: paid when it is the self call or the path reaches one. |
| `paid arms` | 547 | The arms of a choice: reached when one of them is, with the costs of those that are. |
| `is self` | 550 | A name of the function or of its round. |
| `self called` | 553 | Whether a right side calls the function itself. |
| `rhs paid` | 597 | What one statement pays, by its right side: a self call not last, a call of another function, an application, a block made, a holder asked. |
| `round line` | 642 | One line for a function that calls itself: "one loop", or what each round pays and what to change. |
| `step line` | 649 | One line of `ridgunc steps`: `name: taken`, or `name: not taken: ` and the first reason, the name as written (FR-COMP-036 point 8, E409). |
| `copies line` | rounds.ridgun | 655 | The line `ridgunc steps` prints of the copies the build made, by the rule that asked for them (16 R7): a build that is slow for its copies shows it here. |
| `lists lines` | rounds.ridgun | 663 | The line the dump of stage 8 prints of the lists a function goes over (16 R21): those the modes give a function to own, then those whose items a copy of it takes, in the same order, and after them any that was not owned. The two are answered on two programs, so each is said. No line where there is none. |
| `lists taken` | rounds.ridgun | 673 | The lists whose items the copies of a program take, each once, by the function under the copy. |
| `list noted` | rounds.ridgun | 679 | A list put before those found, when it is not among them. |
| `lists keyed` | rounds.ridgun | 685 | Some lists by the keys of their functions. |
| `list among` | rounds.ridgun | 689 | Whether a table of lists has this one. |
| `list taken` | rounds.ridgun | 693 | The list whose items a function takes, by its name, when it is a copy that does. |
| `code under` | rounds.ridgun | 700 | The function under each layer of a copy that takes lists, or lends them. |
| `lists text` | rounds.ridgun | 709 | Some lists, each by the function and the number of its parameter. |
| `name as written` | 714 | The name of a function of M as the program writes it: a row by its words, a round by its function. |
| `cost text` | 739 | The sentence that says one cost of a round and what to change. |
| `TurnLine` | rounds.ridgun | 750 | A statement: its place, its type, its right side. |
| `lines before` | rounds.ridgun | 753 | The statements a body starts with, in order, and the rest. |
| `lines body` | rounds.ridgun | 759 | Statements in order before a body. |
| `arm going` | rounds.ridgun | 763 | The one arm that calls the round; none when no arm, or more than one, does. |
| `calls round` | rounds.ridgun | 769 | Whether a body calls the round, at its end. |
| `atom varies` | rounds.ridgun | 773 | Whether an atom is one of some places. |
| `lanes shape` | rounds.ridgun | 779 | The kind and the number of the lanes of a type of lanes. |
| `WaysOut` | rounds.ridgun | 786 | The ways out of a round after its count, on the way to its call: a tree of choices by a truth value, each with the statements before it, its test, and what each truth of the test leads to. It leaves there, or stays in the round; a choice of which no arm leaves is one that stays. |
| `ArmRead` | rounds.ridgun | 790 | The arm that calls the round, read along the way to that call: the statements up to its last way out, its ways out, what it does after them, and the arm with another body in place of that. |
| `arm read` | rounds.ridgun | 796 | The arm b read, when it calls round me: statements, then a second choice by a truth value, of which one arm goes on to the call and the other leaves; or the code that goes on to it written as a join, and before it the choices that lead there or leave (`ways leaving`); and so on. From the first thing on that is neither, it is what the round does when it does not leave. Nothing when b never calls it. What calls the round is known from what is read inside, so each body is read once, however many ways out there are. |
| `calls itself` | rounds.ridgun | 826 | Whether a right side is a call of the round. |
| `arm whole` | rounds.ridgun | 832 | An arm with no way out. |
| `ways ahead` | rounds.ridgun | 836 | An arm read further on, with the statements and the ways out before it, and what `around` puts around its code. |
| `way kept` | rounds.ridgun | 842 | The ways out of an arm, as an item of those of the round: none when every path of it stays. |
| `ways leaving` | rounds.ridgun | 851 | The ways a body leaves by without going to join l: the body itself when nothing in it goes there; else, of a choice by a truth value, those of each arm. None when what it does with values chooses the way; and none when a statement on the way to l does more than work out a value: the round would go on without it. |
| `kids leaving` | rounds.ridgun | 869 | A body whose way is no choice by a truth value: it leaves when nothing inside it goes to l. |
| `choice leaving` | rounds.ridgun | 875 | A choice by t after some statements, with the ways of each arm: all one way when both arms are. |
| `truth arms` | rounds.ridgun | 885 | The two arms of a choice by a truth value, each with the truth it is taken on. |
| `WaysAsked` | rounds.ridgun | 892 | What a round asks before some of its places in the stead of its ways out: the statements the tests are worked out by, and the tests, each with the truth a way is taken on. |
| `ways asked` | rounds.ridgun | 897 | The first test on each way out that is the same at every place, the values of `staying` being so, `before` the statements of the round before its ways. None when a way has no such test: a round may then leave at a place where it did not at the one before. The ways are gone down once for the tests, and once for the statements, each of which reads only what lies before it. |
| `way asked` | rounds.ridgun | 907 | The tests asked so far, the last first, with those of one tree more. |
| `truth asked` | rounds.ridgun | 918 | The tests so far, and that of one arm of a choice: the round leaves when t is the truth value the arm is of, unless every path of the arm stays. |
| `way lines` | rounds.ridgun | 925 | The statements of a tree of ways after those so far, the last first. |
| `line alike` | rounds.ridgun | 932 | The values that are the same at every place, with that of a statement whose operands are. |
| `one for places` | rounds.ridgun | 941 | Whether one reading of a right side stands for many places when its operands are the same at all of them (16 R18): it works out a number, or reads a size. So does a row that reads a word of the record of the thread that other threads write at any moment (`NoneInRecord`): no program can rest on the moment such a word is read, and no statement of a stretch writes that record, as each is of a kind whose work is known (stretches, `rhs work`). |
| `line wanted` | rounds.ridgun | 949 | Walking back over statement l: the statements kept to work out some places, and those places, with l and what it reads when it makes one of them. |
| `applied value` | 583 | A function value applied: the place that holds it. |

## `lib/middle/opt/instancing.ridgun` (185 lines)

| Name | Line | What it does |
|---|---|---|
| type `NamedBy` | 29 | How a function is named by another: with the kinds written for its variables; or as a unit of the same function of the source (a lambda, a message packed, the code of an `idem` function), whose variables are those of the function that names it. |
| type `KindReads` | 33 | The variables of an element kind each function reads, by its number: on its own types and elements, or handed on to a function that reads them. No other variable makes a copy. |
| `VarRead` | 36 | Variable v of a function, and how its code reads what v stands for. |
| `kinds written` | 41 | The program with a copy of each function for each set of kinds it is called with, and nothing its roots do not reach: the functions in the order they were written, then the copies as they are met. It ends: the kinds are a table of fixed rows and the variables of a function are finite. |
| `is kinds copy` | 47 | Whether a name is that of a copy for kinds (R17). |
| `code for kinds` | 53 | The code of the function a name says: that of the program, or its copy for the kinds of the name; each function it names then named for the kinds this copy fixes. |
| `names for kinds` | 62 | — |
| `name for kinds` | 67 | A name in a function of symbol s written for the kinds ks: a function called with kinds, those kinds, each variable of s as ks says; a unit of s, for ks themselves; any other name as it is. |
| `kind handed` | 74 | What a call says of a variable of its callee, in the copy of the caller for the kinds ks. |
| `kinds of name` | 81 | A name with the kinds that are known and that its function reads; the plain name when none is. |
| `copies for` | 91 | Whether a function that reads a variable so has a copy for the kind a call says of it: for a real, however it is read; for a kind of whole number, where it is that of the elements of a tensor; for a way a value lies, where the table says so; for a type with no real, where values that hold it are compared: the function as written reads every part. |
| `kind reads` | 102 | The least set that holds the variables on the types and the elements of each function, and each variable a function hands on to one in the set: one walk of the names backwards, each variable of a function once. |
| `read key` | 111 | — |
| `way read` | 115 | A number of its own for each way a variable is read. |
| `keys before` | 122 | — |
| `namings` | 126 | The functions function k names, each by its number, with how. |
| `naming` | 129 | — |
| `hands variable` | 137 | The variable of the function that names another which stands for variable v of the other, if any. |
| `variable handed` | 141 | — |
| `variables read` | 150 | The variables the code of a function reads: on the elements it works on and on the types of its tensors, on the types of its other places and in the crossings of its reals, in what its calls through function values say, and in the values it compares. |
| `variables compared` | 161 | The variables the comparison of a statement hangs on, read as they are compared. |
| `variable read` | 166 | — |
| `held reads` | 171 | — |
| `held read` | 174 | — |
| `body places` | 179 | — |
| `sigs asked` | 186 | — |
| `kinds put` | 196 | The copy of a function with each variable of ks the kind ks gives it, on the type of every parameter, place and tensor and on every element read, written or made (16 R17). |
| `fixed put` | 200 | The kind a call hands on, a variable of the caller as the copy of the caller knows it. |
| `kind put` | 205 | — |
| `held put` | 210 | — |
| `type put` | 217 | — |
| `variable held` | 226 | The type of a value of a variable of the signature the copy is made for as k says. |
| `body put` | 231 | — |
| `fallback put` | 239 | — |
| `callee put` | 243 | — |
| `rhs put` | 248 | — |
| `row known` | 264 | The row a comparison goes by, where the kinds ks say of its variables whether one holds a real. |
| `crossing put` | 270 | A crossing of a real is work where the value is one; where it is a value on both sides, none. |
| `step put` | 276 | — |
| `out put` | 282 | — |

## `lib/middle/opt/specialising.ridgun` (519 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `ParamUse` | 46 | How a variable is read: as the function of an application, as the argument of a slot (a parameter of a function, called or built as a value), or otherwise. |
| type `Slots` | 49 | For each function, by its number, whether each parameter is a slot that may be copied for. |
| `FnUses` | 53 | What the slots ask of the body of a function, read once for as long as the body stays as it is: how each parameter is read, and the slots it gives a variable that is none of its parameters. |
| type `CopyAsk` | 56 | A copy asked for: the function, and what the call fixes of it (`CopyFixes`): a function value a slot is given (16 R7), or the kinds of its variables of element kinds (16 R17). |
| type `CopyFixes` | 60 | What a call fixes of its callee: the function value a slot is given, with how many values it took (16 R7); the kind each variable of an element kind stands for (16 R17). |
| type `Sent` | 65 | What the walk of a function gives: its body with each known site sent to its copy, and the program with those copies. A copy is made where its site is met, so that a function value built of others is given, further on in the same body, as the whole that it now is. |
| `slots found` | 69 | The slots of some functions, by their rows of the graph and of the uses, added to those of the functions they hand to, which are known (`was`). |
| `slots known` | 72 | The slots known before with those just found. |
| `slots born` | 77 | The slots with those of function k as it is made, when it is a copy for a value: those of the function it is a copy of, and in the place of the one given those of the function given, for the values that one took. |
| `born from` | 81 | The row of function k by its name m, when that is the name of a copy for a value. |
| `open row` | 90 | The slots known of the function named m; none when none are. |
| `part numbered` | 94 | Each function of one part of the graph of calls, under the first of the part. |
| `sites copied` | 100 | The program with the known sites of one kind of function k sent to their copies. A copy the program has is shared; one it has not is made. |
| `sites known` | 108 | Whether function k has a known site of a kind: its walk gives another body. |
| `copy put` | 112 | The program with the copy a site asks for. |
| `applied slots` | 122 | For each function, which parameters are slots to copy for: the greatest set that is only applied or handed on to a slot of the same symbol, found from the slots of the start by one walk (`slots held`). |
| `first slots` | 128 | The slots of a function to start from: those not fed a value made again (`fed slots`). |
| `first slot` | 132 | A slot to start from: read at least once, and only applied or handed on. |
| `slots held` | 142 | The slots that stay: the greatest set inside the slots of the start where each slot a slot is handed to is of a function whose code the run does not choose, and stays. A slot closes when one it is handed to is closed, so the slots that close are those that reach a slot closed at the start along the edges `handed to`, found by one walk of those edges backwards, each slot closed once: each slot and each use once. Why: a round over every slot until none closed took one round for each function of a chain of calls that hands a value along, a square in the length of the chain (a chain of 750 and 1 500 functions: the first round of `specialise` 170 and 617 ms, FINDINGS E480). Why not the rounds with a list of the slots that changed: the walk is that list, written once. |
| type `SlotWalk` | 151 | The slots of every function as numbers: each slot open at the start, the slots handed to each, by the slot handed to (the edges backwards), and the slots the walk starts from. |
| `base put` | 154 | The number of the first slot of each function, in the order of the rows. |
| `row edges` | 158 | The slots of a function, each with the uses of its parameter. |
| `params used` | 163 | How each parameter of function k is read. |
| `slot edges` | 167 | A slot open at the start is open, with its uses; one closed at the start starts the walk. |
| `use edge` | 176 | A use of a slot: applied, nothing; handed to a slot of a function whose code the run does not choose (16 R7: `pieces` hands the piece back to `halves`), an edge back from that slot; anything else starts the walk from it. |
| `handed target` | 187 | The number of the slot handed to, when its function is of the program, has no variant for a processor and has that parameter. |
| `handed known` | 195 | Whether slot j of the function named m, which is not among those asked, is open. |
| `closing` | 203 | The walk: each slot taken from the list is closed, and each open slot handed to it closes and joins the list. |
| `row walked` | 210 | The row of a function after the walk: each slot open when its number is. |
| `fed slots` | 219 | The slots of functions of its own part of the graph of calls that a function gives a value that is none of its parameters: such a slot changes from call to call, and a copy would ask for a copy for each value made again, so it is no slot to copy for. |
| `one part` | 223 | Whether two functions lie in one part of the graph of calls (`call parts`). |
| `given slot` | 231 | The slots a body gives a variable that is not among `own`, its parameters. |
| `slot fed` | 237 | The slots fed so, by the number of their function and their place in its row. |
| `slot open` | 242 | Whether parameter j of function k is a slot still. |
| `uses in` | 247 | What the slots ask of a body. A parameter read otherwise than a slot may be is no slot, whatever else reads it: one such use says it. |
| `uses kept` | 254 | The uses of one parameter; one that is no slot's use stands for all. |
| `slot gained` | 260 | Whether function k has a slot that it had not before. |
| `slot count` | 263 | How many parameters function k has slots told for. |
| `used place` | 266 | The place of a pair of place and use. |
| `use of pair` | 269 | The use of a pair of place and use. |
| `form uses` | 272 | How the first form of a body reads the variables it is given. |
| `rhs uses` | 284 | How a right side reads its variables: applied, handed to a function of the program or read otherwise. |
| `handed uses` | 314 | The variables of a list of arguments, each handed to its parameter of a function. |
| `read else` | 319 | The variables of a list of atoms, each read otherwise. |
| `read place` | 322 | The variable of an atom as read otherwise, none for an atom that is no variable. |
| `sites sent` | 329 | One walk of a function with the function values built and the types of the places in view: a call, or a value built, that gives a slot one of them goes to its copy; a call that fixes kinds goes to the copy for them. |
| `SiteKind` | 335 | Which known sites a walk sends: those that give a slot a function value, or those that give a region of a known form. What is known of a value goes from the callers down, before a call is opened; a copy for forms is made of a body whose calls are opened, so from the functions called up (walks). |
| type `SiteView` | 339 | What a walk has in view: the function values built, the types of the places bound, the type of what the function gives (what a call in the last place takes back). |
| `sent walk` | 341 | The walk of a body with what is in view (`SiteView`), sending each known site to its copy and gathering the copies asked for. |
| type `SentRhs` | 366 | A right side sent to the copies: the form and the copies it asks for. |
| `rhs sent` | 368 | A right side, whose value has type t, with its call or function value sent to a copy, and the copy asked for. |
| `region seen` | 401 | — |
| `closure seen` | 406 | The table of function values built in view with the place of a closure added, unchanged for any other right side. |
| `sent cases` | 410 | The cases of a choice with their bodies replaced by the walked ones. |
| `call sent` | 419 | The copy a call that takes back a value of type t goes to: for a function value a slot is given, else for the kinds it fixes. |
| `known forms` | 431 | The regions made in view a site of m gives to a parameter of m of a region type: by the place of the parameter, the form and the atoms of each. None when m is not a function of the program, or is the round a loop goes on in when its tests do not hold: they asked what a copy of it would ask. |
| `region given` | 438 | — |
| `form of given` | 445 | — |
| `argument given` | 449 | Argument j of a call sent to a copy for forms: the atoms of the region given there, else itself. |
| `known slot` | 458 | The first argument that gives a slot of m a function value built in view: the copy asked for, and the arguments of the copy (what the value took from around it, in the place of the value). |
| `values numbered` | 470 | The program with a number for each function of its own whose value a body makes. |
| `one numbered` | 473 | The program with a number for one function value, when it had none. |
| `number given` | 481 | The number of a function value, when it has one. |
| `given row` | 486 | The row of the function value of a number. |
| `number to give` | 490 | The number of the value v for parameter j of m, function k, when a copy can be made for it. |
| `lies apart` | 496 | Whether no function lies above parameter j of m, function k, and in the tree of the value of number v too. |
| `above place` | 504 | The functions a parameter of m at place q lies under in the tree of m: m as it was written; and, for one that a value given to m had taken, those above the slot of that value, and that value's own. |
| `way numbered` | 511 | The program with one more number for what lies above a parameter: both sets. Without one of them the number has no row, and nothing is given under that parameter. |
| `tree of` | 521 | The functions of the tree of a name, as they were written: each value given by the tree kept for its number. |
| `root function` | 529 | A function as it was written, whatever its name says was made of it. |
| `fn joined` | 534 | A set of functions with one more, once. |
| `fn within` | 539 | Whether a function is in a set. |
| `fns joined` | 543 | Both sets, the functions of the smaller put into the larger. |
| `fns apart` | 549 | Whether two sets share no function: the functions of the smaller are looked for in the larger. |
| `written members` | 554 | The functions of a set. |
| `given lines` | 559 | What the numbers in the names of the functions stand for: a line for each value given to a copy the program has, and for those given to that value. |
| `values under` | 564 | The numbers of the values given under a name. |
| `values in name` | 567 | The numbers of the values a name holds. |
| `asked name` | 574 | The name of the copy an ask names: `ForFunction` for a function value, `ForKinds` for kinds. |
| `copy counted` | 580 | The program with one more copy counted, by what it was made for. |
| `copy for` | 589 | The copy of g an ask names, made by one function for both (16 R17: the copy of R7): for a function value, when the value is a function of the program (`value copy`); for kinds, always (`kinds put`). |
| `forms copy` | 602 | The copy of g for the forms fs: each parameter j of a region of form w becomes its parts, parameters of their own (`RegionPart`: the tensor, then the first place and the count of each axis with a range, or its index), and the region is made again from them at the start of the body, at the place of the parameter, so the body reads it as before (16 R16). |
| `forms by number` | 609 | The forms of a copy by the number of the parameter each is of. |
| `regions remade` | 613 | The regions of the parameters ps that the forms fs take apart, made again from their parts before a body. |
| `form params` | 619 | — |
| `region remade` | 624 | — |
| `value copy` | 632 | The copy for a function value: the slot is replaced by the values the value took (parameters of their own, under a site no place of g uses), and the slot is that value built again. |
| `type of held` | 645 | The type of a pair of place and type. |

When you change a function, change its row.

## `lib/middle/opt/loops.ridgun` (1490 lines)

**Why an operand a row hands to another thread is a place that keeps it (16 R13; ADR-0041; FINDINGS E549).** The entry of a send copies the value it is given into the queue (`rg_pra_queue_put`: `rg_clone`, one holder more for a value of no mutable part), and the code keeps its own holder: after the call the value has two. The table of positions read that operand as only read, so the walk of one holder (`known owners`) kept the variable of one holder through the call, and the block of the first message of `send 3 to sq` was reused in place for the second while the first waited in the mailbox: the agent answered 9 25 25 for 9 16 25. The fact is the registry's: `handed by` gives the operands a row hands to another thread, which stage 6 reads for what crosses (`row marks`); stage 8 reads the same fact (one home, law 3), as a position of its own. It takes a holder for the walk of one holder (`takes holder`) and makes a parameter given to it, or one a part of which is, owned (`given flow`): a function that sends its parameter lets the value get a holder the caller cannot see, so the caller must not read it as lent and keep it as of one holder. It does not keep the value for the counts (`keeps value`, `consumes`): the code still holds its own holder and lets it go at its last use. Why not `EntryTakes`: the entry does not take the code's holder, it adds its own, so the code would hand on a holder no one lets go. Why not a call that adds a holder in the walk of one holder only (`added holders`): the caller of a function that sends its parameter would still read the parameter as lent; the mode is the one place a caller reads what its callee does with a value.

**Why the parts outliving a value given away take their holders before it.** A part read keeps its value alive as long as the part is read (`with sources`). When the value is given away (to a function that owns it, an entry that takes it) and a part read before is read after, the value had one more holder at that place, and the function that took it, finding two holders, copied it to change it: a loop of n steps that reads a number of its state before handing the state on (`until stable`, the lexer, the parser) copied the whole state at each step, n² in all. Now the parts read at that place or later are given up just before it (`value point`, `outliving point`): the value gets one more holder for the `Unpack`, which, finding two, gives each part its own holder and the value one less, so the value reaches the place with the one holder it had. One rule for every value and every part, by the one pass that places the parts. A part is read as long as a part of it is (`part read from`, FINDINGS E801): the line of a place, itself a part of a state, held the state past the call that takes it, as only the reads of the place by its own name were asked. Not chosen: a holder for every part read (Perceus; an `Inc` and a `Dec` for every read of a field of a lent value), a second walk of liveness to find the parts (a second home for liveness), a rule for the measure of `until stable` (a case).

**Why.** `fuse loops` is a line of four: `joined loops` (first `sizes carried`: the size of an axis of a tensor a loop made is the atom of that axis of its space, so a `Shape` that reads it is that atom and a check that it has those sizes is dropped, E502; then two loops in a row whose spaces are the same atoms become one, the shapes asked between them of tensors the run does not make asked before the run, `shapes ahead`, since a shape does not change while loops run and a check that stops the run stops it before the loops, when every read or write, in either, of a tensor the other writes is at the element the loop is at and neither takes it whole; a tensor one writes at other places or by index the other does not touch: FR-COMP-031 points 6 and 16. A loop that makes a new tensor, writes one where it lies or folds joins by that one rule; element i of each runs in the order written, which is the result of the statements one after the other; a later loop reads the element an earlier one wrote from the step that wrote it; the writes in place are always kept, the other outputs when the code after reads them), `once loops` (each value of a loop is made once: at an element every step runs before any output writes and a step is a function of its operands, so a step that reads the tensor a step before reads at the same place, or applies the same row or cut to the same operands, is that step, and what reads it reads the one before; a sum of one element read n times reads it once, FR-COMP-047; the steps kept are found by a key made of their kind and the steps they read, so a chain of n steps costs n lookups, not n² comparisons), `guarded program` (a write at the elements of a tensor, `a_i = e`, is made apart and copied when the loop reads, at another place, the tensor itself, always, or another tensor, when the run finds it is its block; the holders pass takes the test away where the tensor written has one holder, `out marked`, 16 R6 and R13; a write at the place a value gives writes in the order of the elements, which its reads see, point 14; and the axes are ordered so that the innermost is the one most reads and writes step by one along, R10, except where the order is the meaning: a write by a value, a fold of Reals), then `entry and round` (rounds.ridgun). The block of a tensor read for the last time by a loop that makes a tensor of its kind at the element is renewed by the holders pass (`reused` in counts.ridgun, `Renew`; `known owners` marks it `Sole` when the build knows its one holder). Not chosen: joining in the lowering (it sees one expression, not the statements after it), steps made once in the layout (L sees slots, not the values of steps), a search through every step before for one that is the same (n² comparisons for a sum of n terms), a loop for each statement that writes in place (point 6 is one loop), knowing one holder in stage 8 before the holders are written (a second home for that fact).

**A map of scalar steps.** Before the loops are joined, `mapped program` makes a loop of a map of every axis of a tensor of whole numbers into a new tensor, when its function is a closure of nothing whose body is scalar steps (`scalar body`, ASSUMPTIONS A160): the element read, then the steps of the body. One function says it for every map, and the loop then joins with the loops beside it by the one rule above. A choice in the body computes every arm and takes one value with three rows of the table (`chosen`), since no scalar step can stop the program. Not chosen: a row of three operands for the choice (L takes two operands, and every generator writes the three rows already); a map with threads made a loop (the threads asked for would be lost); a fold made a loop (a loop carries no value from one element to the next).

A step of a loop names the steps before it by their numbers; joined, each is renumbered after the steps of the loops before (`arg renumbered`). A number with no step before it cannot be renumbered: the run is then an internal error of stage 8 at the places of its loops (`run lost`, an `Unlowered` the verifier of M says with the stage and the place), never a step that keeps its old number and reads the value of another (law 5). Not chosen: `list nth or` with the number kept (the program would compute with a wrong value and say nothing).

**Why the value of a loop joined holds only the outputs that give one (FR-COMP-047 points 1 and 14; FINDINGS E558).** A write into a tensor that was there is kept for its effect, and its value is unit. The loop joined of two writes bound its outputs as a tuple anyway; the code after read none of its parts, so the parts went and the tuple stayed, and every round built a block of three words and let go of it. Point 14 says a round taken reserves no block on the way round. So a write gives no value (`out lasts`, one function in M that stage 8 and stage 9 both read): the loop is bound to the one output that gives a value, to the tuple of those that give one, or, when none does, at the place of its first write as unit (`loop bound`); stage 9 builds the same value (`loop result`). Not chosen: to remove the tuple when nothing reads its parts. That would leave a block made for writes in every program where one part is read, and a second rule to say when a tuple may go.

| Function or type | File | Line | What it does |
|---|---|---|---|
| `joined loops` | 40 | — | Two loops in a row over one space are one loop when every read or write, in either of them, of a tensor the other writes is at the element the loop is at, and neither takes such a tensor whole as a number; a tensor one of them writes at other places, or at the place a value gives, the other does not touch. A loop that makes a new tensor, writes a tensor where it lies or folds joins by that one rule. Element i of each loop then runs in the order the loops are written, which is the result of the loops one after the other. The steps of the loop joined are those of each loop in order, a read of an element written before taken from the step that wrote it; its outputs are the writes into tensors that were there and those the code after the run reads (the last one when it reads none: the loop still stops on tensors of other axes); one output is the value, several a tuple whose parts take the places of the outputs. Two tensors that may be one block, where the rule asks them apart, are asked so once before the loop joined (`Apart`, 06 Joining): when they are one, the loops run one after the other as written (`apart chosen`). A block the body made is apart from every other at build time (16 R13), and asks nothing. |
| `runs joined` | 43 | A function with the runs of its body joined. | 1.1.68.175 |
| `sizes carried` | 56 | 69 | The sizes of a tensor are a fact of it that no write changes, so what the body learns of them holds in the rest of it: after a loop, every tensor the loop made, read or wrote at the element has the sizes of its space; after a check that a tensor has some sizes, it has them. A `Shape` that reads the size of an axis of a tensor whose sizes are known is that atom, and a check that it has the sizes it is known to have is gone. What is learned first stays. |
| `sizes told` | 61 | Statement b, the sizes known already put in it, and what it tells the rest. `known`: the atom each `Shape` that is gone gave, which every statement after it reads in its place. | 1.1.68.175 |
| `pair learned` | 79 | 87 | The sizes of a tensor learned, unless the body knew them already. |
| `axis learned` | 83 | 93 | What the body knows of the size of axis j of tensor g; nothing when no loop and no check said it. |
| `sizes of` | 90 | What the body knows of the sizes of tensor g, none when it knows nothing of it. |  |
| `size of number` | 95 | — |  |
| `sizes held` | 100 | 105 | Whether the body knows that a tensor has as many axes as a check asks, each of the size asked of it. |
| `size answered` | 105 | 110 | A size asked is the one known; one not asked is answered. |
| `sizes learned` | 110 | 115 | The sizes of tensor g learned axis by axis, but those the body knew already; what no check asks and no loop proves stays not known. |
| `first size` | 116 | 121 | Of two that may be known of one axis, the one known first. |
| `lanes sized` | 121 | 126 | A value of n lanes has the space [n] (ASSUMPTIONS A186), unless the body knew its sizes. |
| `sized by space` | 129 | 134 | The tensors whose sizes a loop proves once it has run, each with them: the one new tensor it makes, each tensor a step reads, each tensor an output writes, at the element or at axes of the space. |
| `step sized` | 138 | 143 | The tensor a step reads, with the sizes the loop proves of it. |
| `out sized` | 143 | 148 | The tensor an output writes where it lies (`Into`), with the sizes the loop proves of it. |
| `placed sizes` | 151 | 156 | The sizes a tensor has when a loop reads or writes it at a place: at the element, those of the space; at axes ks of the space, its axis j has the size of axis ks_j of the space, as the layout steps through it (`horner words`); at a value, none. |
| `space sized` | 160 | 165 | The size of the index of the space each axis is the whole of, when every axis is one. |
| `size of place` | 163 | 168 | — |
| `whole filled` | 1209 | 204 | Whether the one output of a loop is the whole of tensor t, of kind el, at the axes of its space in their order, no step reads t, and its space is the counts of the axes region r goes along and then the sizes ns: the walk of a map writes the new tensor its caller made for it, and once the walk is opened at its call and made a loop, the two are in one body. |
| `step reads` | 1214 | 209 | — |
| `region counts` | 1220 | 215 | The counts of the axes the region made at place r goes along, in their order. |
| `made of space` | 168 | 221 | A loop whose value is one new tensor of the axes of its space: at the element, or at every axis whole in order. |
| `Walked` | 177 | What the walk holds of the code it has passed, which it goes through from its end: the next site no place or label is under (a run that asks its tensors apart takes three, for the places and labels of its two arms and its tests), and the places that code reads. A place is bound once, so what is read of it in the code passed is what is read of it after it is bound, and no run reads the code after it again to know. | 1.1.68.175 |
| `walked reads` | 179 | What is passed, with the places some atoms read. | 1.1.68.175 |
| `BlocksKnown` | 184 | What is known of the blocks of a function: where each came from (`block origins`); the pairs of tensors asked apart (`Apart`) of which one at least was found one block where a join is entered, by its label; and those of which that is known in the code at hand. | 1.1.68.165 |
| `blocks known` | 188 | What is known of the blocks of f before any way of it is taken. A join counts as the way of a question answered no only when every jump to it is one (`bkn_ways`): another path may come to it with nothing asked. | 1.1.68.165 |
| `question asked` | 199 | The place a statement gives the answer to, with the two tensors it asks apart. | 1.1.68.165 |
| `way refused` | 205 | The join a choice on a question goes to when its two tensors are one block, with them. | 1.1.68.165 |
| `arm refused` | 211 | The pair of a choice whose test is a question asked: one block, where the test does not hold. | 1.1.68.165 |
| `jump label` | 217 | The join a body ends by going to. | 1.1.68.165 |
| `known refused` | 223 | What is known where at least one of some pairs is one block; with none, what was known. | 1.1.68.165 |
| `known at join` | 229 | What is known in the code of join l, and in the last way of a choice on a. | 1.1.68.165 |
| `known in rest` | 233 | What is known in the way a choice takes when no case holds: of a question, that its two tensors are one block. | 1.1.68.165 |
| `joined walk` | 239 | 233 | The body with its runs joined, and the next site no place or label of it is under; a run that asks its tensors apart takes three sites. |
| `case joined` | 254 | 251 | One case of a choice with its runs joined, the sites threaded. |
| `RunSoFar` | 265 | A run of loops as it grows: its loops, the last first, and the first of them, whose space and order it has. What the next loop is asked is held as sets, each a union over the loops so far: the tensors the run writes at the element, those it writes elsewhere or folds, those it touches elsewhere than at the element or takes whole, and those it names at all; and of the tensors that may be one block with another (those the body did not make), those written where they lie and those read, each with its place. Then the values the run makes and every place its loops name; the shapes asked before it; the statements left until after it, the last first, with the places they make, those they read and those they count; and the pairs of tensors it asks apart. A loop that joins costs what it names itself, however long the run is. | 1.1.68.175 |
| `run started` | 267 | A run with no loop yet, of the space and order of its first. | 1.1.68.175 |
| `run grown` | 271 | The run with one loop more, bound at its place. | 1.1.68.175 |
| `line left` | 278 | The run with a statement left until after it. | 1.1.68.175 |
| `atom places` | 282 | The places among atoms. | 1.1.68.175 |
| `atom place` | 285 | The place an atom is; none for a number. | 1.1.68.175 |
| `run gathered` | 296 | 260 | The loops of a run, the shapes asked between them and the statements left until after them: a `Shape` of a tensor the run does not make, before a loop that joins the run, is asked before the run (a shape does not change while loops run, and a check that stops the run stops it before the loops instead of after them); a statement that cannot act, or a count, is left until after the run when the loop past it joins (`left past`). The pairs of tensors the run asks apart gathered too. |
| `answered no` | 308 | Whether some questions hold every pair of which one is known to be one block: the answer is then known, and is no. | 1.1.68.165 |
| `to be asked` | 312 | Whether the pair is one of the questions, as it is written. | 1.1.68.165 |
| `pair to ask` | 315 | A pair of tensors to ask apart, once. | 1.1.68.175 |
| `lines passed` | 320 | The run past the statements at the head of b before the next loop: a shape asked of a tensor neither the run nor a statement left makes, and the statements the run can leave until after it; and what follows them. | 1.1.68.175 |
| `can wait` | 328 | 278 | A statement the loops of a run can leave until after them: one that cannot act, or a count, which only moves when a holder lets go. |
| `left past` | 337 | Whether a loop joins past the statements the run leaves until after it: it reads nothing they make; they read nothing it writes in place; and a count among them is of a value the run makes, or of one no loop of the run reads or writes (moved later, it cannot change how a loop holds its value). | 1.1.68.175 |
| `places to count` | 341 | The value a count is of. | 1.1.68.175 |
| `written in place` | 348 | 301 | The tensors a loop writes where they lie, or whose block it renews. |
| `out in place` | 351 | 304 | — |
| `first of run` | 357 | 316 | — |
| `run joined` | 360 | 319 | — |
| `line made` | 375 | The right side of a statement held apart. | 1.1.68.175 |
| `line loop` | 378 | The loop of a line of a run. | 1.1.68.175 |
| `asked around` | 381 | 329 | The shapes a run asks, put before its code. |
| `apart chosen` | 389 | 337 | A run whose tensors may be one block where the rule asks them apart (06 Joining; FR-COMP-031 point 16): each pair asked once before the loop (`Apart`); when every pair is apart the loop joined, else the loops one after the other as written; both go on to the code after, a join whose parameters are the places of the run it reads; each arm has places of its own under a site. |
| `run renamed` | 406 | 353 | One loop of a run with its place, and every place of the run it reads, under a site. |
| `joined param` | 409 | 361 | — |
| `loop let` | 412 | 364 | — |
| `apart asked` | 1100 | 369 | One pair asked apart at a place of its own: when they are, the code inside, else the loops as written. |
| `shape let` | 422 | 374 | — |
| `joins run` | 432 | 384 | Whether a loop can join the run before it, and the pairs of tensors it then asks apart: of the same space; it reads at the element only what the run writes at the element, and nothing the run writes elsewhere or folds; what it writes the run touches only at the element. A tensor that may be the block of one written where it lies (`may be one`) is a pair asked apart before the loop: the loop reading such a tensor of one the run writes so, the run reading such a tensor of one the loop writes so but at the element. A block the body made asks nothing (16 R13). |
| `none among` | 439 | Whether none of some places is in a set. | 1.1.68.175 |
| `pairs unsure` | 444 | The tensors that may be one block, a write of the run with a read of the loop and a read of the run with a write of the loop; two places at the element are right though they are one, for every step runs before any write. | 1.1.68.175 |
| `names beside` | 452 | The tensors a loop names elsewhere than at the element it is at, or takes whole as a number: an operand of a step, the value of a place, or the value an output writes. | 1.1.68.175 |
| `names touched` | 455 | Every tensor a loop reads, writes or takes whole. | 1.1.68.175 |
| `places touched` | 459 | Every place a loop reads or writes a tensor at. | 1.1.68.175 |
| `tensor touched` | 462 | The tensor of a read or a write. | 1.1.68.175 |
| `place touched` | 465 | Where a read or a write is. | 1.1.68.175 |
| `names taken` | 468 | The places a loop takes whole, as numbers. | 1.1.68.175 |
| `step taken` | 471 | What a step takes whole. | 1.1.68.175 |
| `out taken` | 477 | What an output takes whole. | 1.1.68.175 |
| `into taken` | 480 | What the place of a write takes whole. | 1.1.68.175 |
| `in place writes` | 486 | 401 | The tensors a loop writes where they lie, with the kind of their elements and the place written. |
| `in place write` | 489 | 404 | — |
| `tensor reads` | 495 | 410 | The tensors a loop reads, with the kind of their elements and the place read. |
| `step tensor read` | 498 | 413 | — |
| `Touch` | 507 | A tensor a run writes where it lies, or reads: the kind of its elements, and whether that is at the element the loop is at. However often the loops of a run read one tensor, it is asked about once. | 1.1.68.175 |
| `touches told` | 511 | The tensors met with those of some writes or reads, but for the blocks made here that no statement gives on, which are apart from every other (`KeptHere`). | 1.1.68.175 |
| `touch of` | 514 | A write or a read as what the run asks of it. | 1.1.68.175 |
| `may be one` | 522 | Whether a tensor written where it lies and a tensor read, neither of them a block the body made anew (`blocks made`), may be one block and are not known to be: they are not one tensor (the rules of one place hold for it), and their elements are of one kind. Two parameters, or a parameter and a part of a value, may be one block (a tensor given twice, FR-COMP-031 point 16). | 1.1.68.175 |
| `totals at` | 526 | 434 | The place of a loop that folds: its value, or the tuple of its values, is there only when it ends. |
| `out folds` | 531 | 439 | An output that folds: the value of its loop is there only when it ends. |
| `written here` | 538 | 449 | The tensors a loop writes at the element it is at: a new tensor at its place, a block renewed, a tensor written at the element. |
| `out here` | 541 | 452 | — |
| `into here` | 549 | 460 | The tensor an output writes at the element the loop is at, where it lies. |
| `fresh away` | 556 | 467 | A new tensor a loop writes in another order of its axes than the space's (the value of a left side with letters, FR-COMP-010 point 2): written away from the element, so no loop that reads it joins. |
| `fresh place away` | 559 | 470 | — |
| `written away` | 565 | 476 | The tensors a loop writes at other places than the element it is at, or at the place a value gives. |
| `out away` | 568 | 479 | — |
| type `Joining` | 576 | 539 | The steps of the loop joined so far, the value each place the run made has at an element, and the outputs in their order, each with its place and type, and where those of a place are; and the places of the writes that became the value of an output (`output joined`). |
| `run made` | 581 | 544 | `first`, `lead`: the place and the loop of the first of the run, whose space and order the loop joined takes; `read`: the places the code after reads. A step that names a step past those before it cannot be renumbered: the run is an internal error of stage 8 at its places, said by the verifier of M (`Unlowered`). |
| `run lost` | 594 | 557 | — |
| `loop bound` | 601 | 564 | The loop joined, bound to its value: the value of the one output that gives one, or the tuple of the outputs that give one, each output bound to its part. A write gives none (`out lasts`, M): its place, when the code after reads it, is bound to unit. With no output that gives a value the loop is bound at the place of its first write, whose value, unit, is the value of the loop. |
| `writes bound` | 612 | 574 | The places of writes the code after reads, each bound to unit. |
| `units bound` | 615 | — | 1.1.68.164 |
| `first of out` | 618 | 577 | — |
| `third of out` | 621 | 580 | — |
| `part bound` | 625 | 584 | Output j of the loop joined, at its place, a part of the tuple of them. |
| type `Stepped` | 630 | 548 | The steps of one loop as they join: the value of each in the loop joined, the steps joined so far, and what could not be renumbered. |
| `loop joined` | 634 | 593 | One loop of the run joined: each of its steps renumbered after those before, a read of what the run made taken from the step that made it; its output kept with its place. |
| `output joined` | 646 | One output more. A write at the element of a tensor the run makes there gives that element its last value: it is the value of the output that makes the tensor, so the element is written once. Any other output is one of the loop joined. | 1.1.68.164 |
| `outputs at` | 652 | The outputs so far at place g, by their order. | 1.1.68.175 |
| `output given last` | 656 | Output i with x for its value. | 1.1.68.175 |
| `out kept` | 661 | 602 | — |
| `outs lost` | 666 | 607 | — |
| `step joined` | 672 | 613 | The value of each step of the loop in the loop joined, and the steps joined so far. |
| `step pushed` | 681 | 622 | — |
| `step renumbered` | 686 | 627 | — |
| `read renumbered` | 692 | 633 | — |
| `op renumbered` | 697 | 638 | — |
| `cut renumbered` | 702 | 643 | — |
| `place renumbered` | 707 | 648 | — |
| `value renumbered` | 713 | 654 | — |
| `args renumbered` | 718 | 659 | — |
| `args added` | 721 | 662 | — |
| `arg renumbered` | 728 | 669 | The value step k of a loop has in the loop joined, when the loop has a step k. |
| `out renumbered` | 736 | 677 | — |
| `made value` | 743 | 684 | A tensor written at every element, new or where it lies: the loops after read its element as the value last written there. |
| `once loops` | 757 | — | At an element every step runs before any output writes, and a step is a function of its operands: a step that reads the tensor a step before it reads, at the same place, or applies the same row or the same cut to the same operands, has the value of that step. It is not made again, and what reads it reads the step before (a sum of one element read n times reads it once). The steps keep their order; each names only steps before it, so a step of a loop the verifier of M takes is always renumbered, and a loop that is not keeps its steps as they are. |
| `once body` | 760 | 701 | — |
| type `Valued` | 767 | 670 | The value each step has in the loop made once, the steps kept, and each step kept with its value, found by its key. |
| `loop once` | 769 | 710 | — |
| `out listed` | 776 | 717 | — |
| `step valued` | 781 | 722 | A step renumbered: the value of a step kept before it that is the same, else a step kept. |
| `step known` | 788 | 729 | — |
| `step kept` | 793 | 734 | — |
| `step key` | 800 | The number a step of a loop is found by: all it is made of but the operation, which is one of a few. | The number a step is found by, made of all that two steps must have the same but the row of the table of scalar operations, which is one of a few: what it reads, at what place, at what kind. |
| `loop place key` | 806 | The number of the place a step of a loop reads at. | 1.1.68.175 |
| `axis key` | 812 | The number of one axis of such a place. | 1.1.68.175 |
| `arg key` | 818 | 753 | — |
| `laned fn` | 834 | 772 | A loop over one axis of a size the build knows, 1 to 64 elements, whose steps are of kinds of whole numbers and whose outputs are new tensors of steps, is the same steps on lanes (FR-COMP-034 points 10 and 11: the element-wise operators of group code): a read at the element is the lanes of row 0 of its tensor, which has the size of the space; a read at the place a value gives is the elements at the places its lanes give; a row of the table of scalar operations and a cut are each on lanes. Each output is the tensor made of its lanes, the value of the loop that tensor or the tuple of them; the identities read the lanes in place of a tensor read back as lanes, and drop a tensor nothing reads. Any other loop stays as it is. A loop over one axis of a size the build knows, 1 to 64 elements, whose steps are of kinds of whole numbers and whose outputs are new tensors of steps, is the same steps on lanes (FR-COMP-034 points 10 and 11: the element-wise operators of group code): a read at the element is the lanes of row 0 of its tensor, which has the size of the space; a read at the place a value gives is the elements at the places its lanes give; a row of the table of scalar operations and a cut are each on lanes. Each output is the tensor made of its lanes, the value of the loop that tensor or the tuple of them; the identities read the lanes in place of a tensor read back as lanes, and drop a tensor nothing reads. Any other loop stays as it is. A loop over one axis of a size the build knows, 1 to 64 elements, whose steps are of kinds of whole numbers and whose outputs are new tensors of steps, is the same steps on lanes (FR-COMP-034 points 10 and 11: the element-wise operators of group code): a read at the element is the lanes of row 0 of its tensor, which has the size of the space; a read at the place a value gives is the elements at the places its lanes give; a row of the table of scalar operations and a cut are each on lanes. Each output is the tensor made of its lanes, the value of the loop that tensor or the tuple of them; the identities read the lanes in place of a tensor read back as lanes, and drop a tensor nothing reads. Any other loop stays as it is. A loop over one axis of a size the build knows, 1 to 64 elements, whose steps are of kinds of whole numbers and whose outputs are new tensors of steps, is the same steps on lanes (FR-COMP-034 points 10 and 11: the element-wise operators of group code): a read at the element is the lanes of row 0 of its tensor, which has the size of the space; a read at the place a value gives is the elements at the places its lanes give; a row of the table of scalar operations and a cut are each on lanes. Each output is the tensor made of its lanes, the value of the loop that tensor or the tuple of them; the identities read the lanes in place of a tensor read back as lanes, and drop a tensor nothing reads. Any other loop stays as it is. A loop over one axis of a size the build knows, 1 to 64 elements, whose steps are of kinds of whole numbers and whose outputs are new tensors of steps, is the same steps on lanes (FR-COMP-034 points 10 and 11: the element-wise operators of group code): a read at the element is the lanes of row 0 of its tensor, which has the size of the space; a read at the place a value gives is the elements at the places its lanes give; a row of the table of scalar operations and a cut are each on lanes. Each output is the tensor made of its lanes, the value of the loop that tensor or the tuple of them; the identities read the lanes in place of a tensor read back as lanes, and drop a tensor nothing reads. Any other loop stays as it is. The loops of an operation are group code (FR-COMP-034 point 11), laned; those of any other function stay loops, whose outputs may take the block of a tensor read for the last time. |
| `laned body` | 839 | 777 | — |
| `loop lanes` | 848 | 786 | The steps of a loop as operations on lanes, each its place, type and right side, and each output by its kind and the step it takes, when the loop goes so. |
| `lanes outs` | 855 | 793 | The outputs of a loop on lanes: new tensors at the element, each of a kind of whole number and the value of a step. |
| `lane out` | 858 | 796 | — |
| `step on lanes` | 866 | 804 | A step of a kind of whole number that reads at the element, at the place a value gives, or is a row or a cut. |
| `wide statement` | 877 | 815 | Step j of the loop at q as an operation on n lanes, at its own place; a read at the place a value gives is bounded by the count of the elements of its tensor, as in the loop. |
| `lane arg` | 886 | 824 | What a step reads: the lanes of a step before it, or a number of the function, the same in every lane. |
| `lanes bound` | 893 | 830 | The steps on lanes, then each output the tensor made of its lanes after them, and the value of the loop: that tensor, or the tuple of them. |
| `loop values read` | 903 | A body where each value read of the loop at q is the atom of its place: a loop that gives several is read by its values alone (`InLoop`). | 1.1.68.176 |
| `loop value` | 909 | Value j of a loop; one it does not give is a fault of this stage, said where it is read. | 1.1.68.176 |
| `lanes block` | 914 | 838 | — |
| `step let` | 917 | 841 | — |
| `guarded program` | 930 | 854 | A write at the elements of a tensor (`a_i = e`) gives each element the value the right side had before any was written, so it is made apart, then copied, when the loop reads, at a place other than the one written, the tensor itself (always: the same variable is known by identity) or another tensor, which may be its block: then the run compares their addresses once before the loop. The holders pass takes that test away where the tensor written has one holder (`known owners`: no other variable can hold its block). A write at the place a value gives writes in the order of the elements, which its reads see (point 14): nothing is made apart. The innermost axis is the one most reads and writes step by one along (the last axis of each tensor); a loop that writes by a value, or folds Reals, keeps the order of the elements. |
| `guarded body` | 933 | 857 | — |
| `loop guarded` | 938 | 862 | — |
| `space axes` | 941 | 865 | — |
| `out guarded` | 944 | 868 | — |
| `place guards` | 951 | 875 | The tensors a write at a place must be made apart from: every tensor the loop reads at another place. A write by a value is made apart from none. |
| `read guard` | 957 | 881 | — |
| `one place` | 965 | 889 | Two places of a loop of n axes that name one element: equal, or both the element the loop is at. |
| `at element of` | 968 | 892 | — |
| `loop ordered` | 976 | 905 | The axes in the order the loop goes over them: the one most reads and writes step by one along is the innermost, the others in their order; a tie keeps the last. |
| `most along` | 985 | 914 | — |
| `times along` | 990 | 919 | — |
| `keeps order` | 996 | 925 | A loop whose order is that of its meaning: it writes by a value (point 14), or folds Reals over two or more indices, whose order is the order of the sum; one index folded keeps its own order wherever it stands (16 R10). |
| `order kept` | 999 | 928 | Whether an output keeps the order of its loop (`keeps order`). |
| `step along` | 1006 | 935 | The axis a read steps by one along: the last it takes; at the element, the last of the space. |
| `place along` | 1012 | 941 | — |
| `last index` | 1019 | 948 | The index of the space the place on the last axis of a tensor steps along; none when it is fixed. |
| `out along` | 1026 | 955 | An output written at the element steps by one along the last axis of the space. |
| `unmet put` | 1036 | — | The program with function g as it was under that name, when it has none yet. |
| `counter param` | 1042 | 1029 | Whether n is a parameter of f that holds an `Int`. |
| `words given` | 1047 | — | The words f takes, by place, but its counter: each round has them as the first (ranges, `moves by one`), so a step of the loop reads them as they are. The value a function given to a map takes from around it is one of these. |
| `RunAsk` | 1051 | What the run must find before a round goes as a loop: two numbers in an order, or that two tensors are not one block. | 1.1.68.165 |
| `loop of round` | 1056 | 1057 | The loop of a round, and what the run must find for it, the counts equal and the tensors apart: the space is `along`, the counts of the axes the round goes along, and after them the space of its step, when that is a loop; each region read or written goes along as many, and a row is written of the sizes the step makes it with. |
| `region used` | 1067 | 1068 | — |
| `counts asked` | 1073 | 1074 | The pairs of counts of region u and of the space that are not one atom. |
| `rows asked` | 1077 | The sizes a row is written with that are not one atom with those its region gives there. | 1.1.68.165 |
| `counts apart` | 1083 | The size of the space at the index an axis is written whole along and the count c of that axis, when they are not one atom. | 1.1.68.165 |
| `out of round` | 1090 | 1079 | A write of a round: into the tensor of its region at the place of the region. Which tensors it is made apart from is asked before the loop (`apart asked`). |
| `forms sent back` | 1114 | 1119 | A copy made for forms whose round is still a round when the copies are all made: its body becomes the regions made again and the call of the function it was made from, so no region is made each round. The regions made again are those its name says, as when it was made (`regions remade`): the body may no longer make one of them, whose rows it reads and writes as rows of a table. The function called is the one the copy was made from with its kinds kept (`forms removed`): no copy for kinds is made after this pass, so a copy for kinds whose function of the same kinds is not in the program stays as it is. So does a round that makes no region: the rows it goes along are read and written as rows of a table. |
| `form sent back` | 1117 | 1122 | — |
| `remakes region` | 1126 | Whether the body of a round still makes a region of its parameters alone, wherever it makes it (a copy made after for the kinds of its elements may make it in an arm). | 1.1.68.165 |
| `region of params` | 1132 | 1142 | For a region a body makes, whether it is of parameters alone. |
| `atom given` | 1137 | 1147 | — |
| `self called` | 1143 | 1162 | — |
| `fresh loops` | 1155 | — | A loop whose one output is the whole of a tensor made for it in the same body, which nothing reads before, makes that tensor itself: it gives it (`Fresh`) at the place of the tensor, and the tensor is not made. So it joins the loops beside it as a loop that makes its tensor. The making goes down to the loop, so what is asked is one of order: nothing names the tensor before the loop, not even a read of an element, which would read a tensor not made yet. From it no second name follows. It is no second reckoning of what may be one block (`BlockFrom` says which blocks were given on, and a read gives none on). |
| `LoopsView` | 1159 | What the walk asks of the whole function: every place it reads, and the value each place is bound to. | 1.1.68.175 |
| `fresh body` | 1163 | 1176 | — |
| `fresh walk` | 1166 | The body with the zeros a loop writes whole made by it, and the places of those zeros. | 1.1.68.175 |
| `fresh past` | 1179 | The same past a statement, which ends the zeros it reads. | 1.1.68.175 |
| `made to fill` | 1185 | Whether a tensor is made to be written: of zeros, or along a region, which leaves its elements unwritten. | 1.1.68.175 |
| `news unread` | 1192 | The new tensors a right side does not read. | 1.1.68.175 |
| `filled whole` | 1197 | The new tensor the one output of a loop is the whole of, with its type. A tensor a loop makes has the axes of one it reads (`shape source`), so a loop that reads none of the sizes of its space, as one along a part of a table, writes the one made before it. | 1.1.68.175 |
| `writes made` | 1227 | 1193 | Whether the one output of loop lp writes z at every axis of its space from 0, its space the sizes xs, and no step reads z. |
| `out made new` | 1232 | 1198 | — |
| `whole kind` | 1238 | 1204 | The kind every scalar step of a body is written at: a whole number of 64 bits. An `Int` is one outside a loop too (FR-COMP-031 point 3: the same rows, the same wrapping, `/` and `%` by 0 give 0), and a truth value is 0 or 1, which `and`, `or`, `xor` and an order give alike at this width. |
| type `Ending` | 1243 | 1172 | The steps of a body made of scalar steps, after the steps given, and the value it gives: when its one param and its result are whole numbers held in words (the param the value of the last step given) and every part of it is a scalar step (`scalar part`); else Nothing. No scalar step can stop the program, so every arm of a choice is computed and one value taken (`switch chosen`). |
| type `Scalars` | 1250 | 1178 | — |
| `RoundRow` | 1254 | A row a round holds, a tensor: the one a region gives at the counter; or the one its step makes, by the value and the kind of each element and the place of that element, on each axis of the row, in the space of the loop. | 1.1.68.165 |
| `RoundWrite` | 1257 | A write of a round at its counter: the region, the value, and its place on each axis the region gives (none for an element). | 1.1.68.165 |
| type `RoundView` | 1262 | What a round has in view: the regions made in its body from what every round has, by place; its counter; its name, by which it calls itself; its parameters but the counter, which every round has as the first (ranges, `moves by one`); and how many axes it goes along. |
| type `RegionSeen` | 1265 | A region made in view: the kind of its elements, the way of each axis, its tensor and its parts. |
| `scalar part` | 1269 | 1227 | A part of a body: a row of the table of scalar operations on words, a value passed on, a choice of a whole number or a truth value, a join of the arms of one, the value given; a region made in the round of atoms the same in every round (`same atom`: where a function given to the walk was opened) is in view. |
| `same atom` | 1308 | 1260 | Whether an atom of a region is the same in every round: a number, or a parameter but the counter. |
| `round row` | 1319 | 1271 | A row of a round on its regions or its counter: the element of a region read at the counter, a step (its place the one of the region, by its ways; a word, as an element of a whole number kind is, whatever the type of a variable of the signature held it as); a value written at the counter into a region, an output; the counter plus one, the counter of the next round. A region with an axis given gives a row at a place, no element, and is written with one. |
| `word kind` | 1339 | 1287 | Whether an element kind is a whole number held in a word. |
| `region place` | 1349 | 1296 | The place of a loop that reads region rs at the place the counter names: on each axis gone along the next index of the space, the whole of it when the region goes along the whole axis, else a part from its first place; on each fixed axis its index; on each axis it gives, the next of gs, from the first place of that axis. None when the region does not give as many axes as gs. |
| `ways placed` | 1352 | 1299 | — |
| `axis put` | 1363 | A place before the places of the axes after it, when each is known. | 1.1.68.165 |
| `axis from` | 1368 | A place on an axis counted from its place a on: the index itself from a, or the sum of the two when the build has it. | 1.1.68.165 |
| `sum known` | 1379 | The sum of two places of an axis, when one is the first or both are numbers small enough that it is a word. | 1.1.68.165 |
| `steps joined` | 1392 | The loop a round has for its step, its steps joined to those of the round: its space comes after the axes the round goes along, so each of its indices moves up by as many; a row a region gives is read in the table, at the place of the region and of the element; any other tensor is one every round has. Its one output, a new tensor, is a row the round holds. What it reads is what R16 says such a step reads: the element at the counter, by indices, and what every round has. A row read at the place a value gives is not the element at the counter, and a number worked out from the row is not one every round has: a round of such a step is no loop, nor is one of two steps. | 1.1.68.165 |
| `lies plain` | 1405 | Whether an element of this kind is written with no holder to count. | 1.1.68.165 |
| `axes of place` | 1412 | The axes of a place in a space of m: every index in its order at the element; a place at a value is on none. | 1.1.68.165 |
| `axes held` | 1419 | The same in the space of the loop of the round, whose first n indices are the round's own. | 1.1.68.165 |
| `step moved` | 1425 | A step of the loop of a round, m the axes of its space and off the steps of the round before it. | 1.1.68.165 |
| `place moved` | 1438 | The tensor the loop of a round reads as a at a place of its own space, and where: the table, for a row a region gives. | 1.1.68.165 |
| `row held` | 1456 | The row a round holds at an atom, if it is one. | 1.1.68.165 |
| `axes moved` | 1462 | Places on axes in the space of the step, in that of the loop, where n indices come before. | 1.1.68.165 |
| `axis moved` | 1466 | One place on an axis moved so: an index is n further on, and an atom the one that holds it before the loop. | 1.1.68.165 |
| `arg moved` | 1478 | A value a step of the loop of a round reads: an earlier step of that loop, moved past those of the round; or what every round has. A word the round works out for its row is none of these. | 1.1.68.165 |
| `number staying` | 1488 | A number the same in every round, by the atom that holds it before the loop. | 1.1.68.165 |
| `size said` | 1496 | The size of an axis of a row a region gives, the count of that axis of the region; and of a tensor every round has, read once before the loop. | 1.1.68.165 |
| `scalar arg` | 1508 | 1313 | — |
| `scalar args` | 1519 | 1322 | — |
| `arg joined` | 1522 | 1325 | — |
| `arg of` | 1529 | 1332 | — |
| `arg type` | 1532 | 1335 | — |
| `stepped` | 1537 | 1340 | Row k on the atoms xs, bound to q: a step, when the row is one of the table of scalar operations and reads its operands as words of 64 bits (`word row`). |
| `word row` | 1548 | 1351 | Whether row o on operands held as t is the same row at the kind of the steps: every row on whole numbers; on truth values, the rows that keep 0 and 1 (`not` of 1 is no truth value at 64 bits). |
| `truth row` | 1565 | 1362 | — |
| `word held` | 1585 | 1382 | — |
| `value bound` | 1602 | 1393 | — |
| `step added` | 1605 | 1396 | — |
| `params bound` | 1608 | 1399 | — |
| `param bound` | 1617 | 1408 | A parameter of a join bound to the value an arm gives it. Every value a part binds is a word, so a parameter held as a counted value (an element of the kind a copy for kinds put in place, still counted in the types it copies, 16 R17) is that word, an Int. |
| `switch chosen` | 1629 | 1418 | A choice of a whole number or a truth value: the steps of every arm, then the value of the first arm whose test holds; the arms end alike (all give the value of the function, or all go on to one join with as many values). |
| `arms kept` | 1639 | 1428 | The arms of a choice computed, when none of them writes or has a loop: every arm is computed, so a write in one would be done whichever arm the test takes. |
| `armed` | 1646 | 1435 | The arm of the default, or of the last case when there is none, and every other case with the number its test reads; Nothing when a test reads no whole number or truth value. |
| `tested arms` | 1656 | 1445 | — |
| `arm tested` | 1659 | 1448 | — |
| `test number` | 1666 | 1455 | — |
| `truth word` | 1678 | 1467 | — |
| `arm chosen` | 1685 | 1474 | Case (k, body) before the value chosen so far: its steps after those so far, then each of its values when the value tested is k, else the value so far. |
| `values chosen` | 1693 | 1482 | — |
| `value chosen` | 1696 | 1485 | — |
| `chosen` | 1702 | 1491 | a when the truth value c is 1, b when it is 0, with no jump: b xor ((a xor b) * c), three rows of the table every generator writes (ASSUMPTIONS A160). |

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

**Group code is laned before calls are opened.** Only the loops of an operation are laned (A186: group code; the loops of other functions may take the block of a tensor read for the last time), and calls were opened first: an operation opened into a function that is none (`ctr block` into the loop of AES rows) brought its loops into a function whose loops are not laned, so `z_i + n` stayed a loop over a tensor made of lanes. Opening a call must not change the code its body gets (FR-COMP-047 point 14: the cost of a round does not depend on the way of writing), so the loops are made, joined and laned before calls are opened (`group code laned`) and again after, for the maps the opened calls and the copies bring. A function with no loop is left as it is: these passes read loops alone, and its identities were applied before (`simplified program` once at the start, `open all` to each function it walks; FINDINGS E792). Not chosen: laning the loops of every function (A186 keeps them loops); a mark on each loop of where it came from (a field the line before opening already answers); never opening an operation (a call each round where the body is small).

**Lanes are read back only from a tensor nothing changes (FINDINGS E507).** The identity that reads the lanes a group was made of in place of the read of its tensor (`lanes made`) did not see a write between them: `g = group pick a [...]; g_(0) = 99; g_i + b_i` gave the lanes of the pick in an operation whose loop was laned (commit 28 on). A tensor is a value others may write through (FR-COMP-011 point 3), and a write, a call, a loop that renews it or a copy kept elsewhere may give it other elements on any path to the read, a join's code included. So each function's walk knows the variables some statement may change or share (`changed places`: each named otherwise than to read elements, lanes or the shape, or to count), and the identity holds only for a tensor none of them names; the round's handing uses the same test (`changed besides round`). Not chosen: forgetting the tensor at a write on the path (a join's code is walked apart from what jumps to it, and a call or a copy changes it too); no identity (a tensor made and read back each time a group crosses a call of an operation).

## A loop over a group made one operation on lanes (ASSUMPTIONS A186; FINDINGS E501)

**Why.** An element-wise expression whose space is the lanes of one group, `x_i = (r_i xor b_i) rotl 7`, is a loop of M over a few elements. `laned fn` (middle/opt/loops) makes it one value of type `Lanes`: each step of the loop an operation on lanes (`wide statement`: a read of a tensor at the element `LanesRead`, a read by a value `LanesLooked` with its count, a row of the table `LanesEach`, a word given to every lane), the output the lanes of its last step, a tensor made of them only where the value leaves (`MadeLanes`). It runs after `once` and before the second simplification, so the identities then see the lanes read back from a tensor just made of lanes and use the lanes (`lanes made`, middle/opt/identities): no tensor between two operations on lanes. A loop longer than 64 elements, or of an element that is not a whole number, stays a loop. Not chosen: the lanes made in the lowering for each expression (the lowering would need to know which loops fuse, which the optimiser decides); a new pass of its own after the fusion of loops (the fused loop over a page is not a group, and laning it first would hide the lanes from the identities).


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

**Why the graph of the lists grows and is not made again (FR-COMP-047 point 11; FINDINGS E920; middle/opt/taking).** Which functions take
the items of a list is read from every function of the program, and what is written for one list may give another whole, so the program is
asked until nothing is written. Made again each time, the graph was built six times for the compiler itself: 1.5 s for 27 235 nodes, of
which the second time added 213 functions and the third none, some 15 s in all with the copies it had to make and refuse once more. What
is known of a function or of a node does not change when others are written, so the graph keeps it, with the copies that stand, and each
turn works out only what the turn before it wrote. Three things more would go over the whole program at each turn. Which copy has a name: the
name says its function and its list, which is a node. Who calls a function that knows what its entry asked: a table that grows with the functions
read. And the rings of calls: they are worked out once, and a copy has the ring of the function it was copied from. A copy calls what that
function calls, or copies of it, so a ring among the copies is one among the functions they were copied from: this may refuse a copy that a new walk
would let stand, and never the other way. The turns end by themselves: a copy has one list fewer to take than its source, so they are at most the
most lists one function is given, and one. Not chosen: a bound on the turns, which would leave lists untaken with no word said.
Where a range ends is what the tests say on every way, and not which numbers its beginning is compared with (E947): where the first item is
read, one is left before the end; where the function returns with none read, none is. A round that treats the item at place k apart compares
its number with k as it does with the end, and only one of the two holds on every way. Not chosen: the comparison written first, and the count
before a parameter: each is an order that decides. Where a range begins is read so too: a round that gives on the last of its items goes on from the
end, so one of its calls names the end as the beginning of a part with nothing in it; of the parameters a part begins at, the beginning is the one from
which the tests say an end.

Whether a way out can come back to its round is asked of the graph that has the values applied (`call edges`, 06), where any value of so many
arguments may be the one called: a function that calls a value held in a record names nothing, and a round that such a value begins again was
taken as if it could not come back (E943). Not chosen: to refuse every last call of a value, which says nothing of the function between.
The functions that leave a block as it was are found over the same rings: a variant the run may choose in place of a function is one it reaches, and a
value it has a row run is one it made itself, or it is not one of them (E944).

**Why a range of places is asked for one axis after another (16 R16, R18; FINDINGS E935).** The places from one number to another of a table are not
known until the run: a piece of `||map` begins where another thread cut it. A loop goes through a box, and a range is one when it is part of one axis with every axis
after it whole. Which axis depends on the two numbers, so there is a loop for each axis gone along and the run asks for the first that serves; the loops are
the same steps over other counts. The questions all boxes share (the first place is no less than 0, the end no more than the places there are, the regions go along as
many) are asked once, before the first. What costs is the code: as many loops as axes gone along, each with what LLVM makes of it. Not chosen: one flat axis for the
places (a second kind of space in every pass that reads one); a cut of the pieces at the ends of rows (the library that cuts knows no axes); the first and the
last axis alone (silent at three). The first axis is not asked whether the part ends within it: the places of the region end where it does, and that is asked for all.

**What a stretch asks, and where (16 R18; middle/opt/stretches; FINDINGS E896, E898, E935).** The tests of the ways out of a round are of two kinds. One is about
what the program works with, and is asked before every stretch. The other asks a row of which no is always a right answer (`says when`; `NoneInRecord`, common/builtins): it says that
work may be shared, and a thread told no does its pieces itself. So it may go unasked: it is asked only where the range goes on after a stretch of the most places, and what is left within one is
done. That others write the word at any moment is not the reason: it lets one reading stand for a stretch, and not none. So a range as short as one stretch offers nothing, and the price of asking is paid by work that is longer than it. A stretch is cut where the form of each region is in
view: of a region only given the round cannot know where a row ends, and its stretches would end inside one. Of places with no axes, a list among them,
a stretch is a number of places added to the counter, or all that are left. The walk of a held range knows both: it keeps how many items are left at least
(`ItemLeft`, middle/opt/owning), from the test that a number so far past the first lies before the end. Not chosen: a least size of a range under which
nothing is offered, given by the runtime (it knows no work); an offer after some time, by a clock (a question at each place, dearer than a light one).
The steps of a stretch are 16 384 by a rule: ten offers that their thread takes back, 80 to 95 ns each, over the shortest step, 0.086 ns by group, are 11 000, and the
number is the next power of two. It was 4 096, a guess.

**Why which lists are taken is answered twice (FR-COMP-047 point 2; middle/opt/compose, `owned program`).** The modes are settled before the calls
that keep a value are written as lending it, and a call gives a list up only to a function that owns it, so the first answer is needed there; the
code is written after, over other bodies. One answer for both would need the modes of a program not yet written. When they differ nothing is wrong: a
list owned and not taken is let go by its function as before, and one taken and not owned is lent, so the copy finds another holder and reads
its items. Only speed is lost, with no word, so the dump of stage 8 prints both in one line.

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
| `calls lent` | 51 | The program with each call that keeps a value lending it: first each call of a value its body reads after is named so, which no mode changes; then, loop by loop, callers first, the codes of its functions, one for each set of places it is asked to keep lent. A loop keeps a place lent when every call inside it gives that place a value lent, so the calls inside a code stay in it, and a loop has no more codes than its callers ask for, and one its own calls ask for. (A code for what each call gives, turn after turn, is one for each step a parameter takes from place to place.) `rooms`: the parameters a function is to own though it keeps nothing of them. |
| `program of codes` | 57 | The program of the codes a run reaches, once every loop has made its own. |
| `called numbers` | 64 | The functions a function calls, by their numbers. |
| `calls made` | 67 | The call a statement makes, with what it gives. |
| `lend env` | 73 | The loops of the program, its nodes, and what the calls inside each loop do to them. |
| `lend flow` | 85 | What the body of a function gives the places of its own loop: a value it holds makes the place lost to lending, and one read from a parameter, of the function or of a join, is as that parameter is. |
| `own places` | 93 | The parameters a function owns when nothing is lent to it. |
| `turn flow` | 96 | What a place given a value inside its loop, or a parameter of a join, rests on. |
| `turn given` | 103 | The edge or the seed a value given to a place of the loop makes. |
| `turn node` | 111 | The node of the place a call inside the loop of function k gives a value, unless the caller keeps that value or the function called only reads it. |
| `same loop` | 118 | Whether two functions reach each other by calls. |
| `loop lent` | 124 | The codes of the functions of loop c: as they are, then for each set asked for by the loops before it, whose codes are all made, and by its own calls. |
| `set made` | 129 | The codes of the functions of a loop for one set. |
| `set of turns` | 137 | The set the calls of a loop that keep a value ask for: what each of them finds lent. |
| `turns asked` | 143 | The calls of a function inside its loop that keep a value. |
| `ask found` | 146 | One such call: the function and the places kept. |
| `places left` | 152 | The nodes of the places function h owns that a call does not lend it. |
| `set asked` | 158 | The set a call of function h with places js lent asks for, asked once. |
| `set told` | 165 | The set a call asked for, when it was asked before. |
| `ask key` | 170 | The key of a function and the places asked of it. |
| `set without` | 174 | The greatest set loop c keeps lent when the nodes `left` are not: those these reach are not either. |
| `row lent` | 186 | The places a set lends of one function. |
| `lent name given` | 194 | The name of the code of function k with places js lent: the sets of a loop that lend it the same places are told apart by how many came before. |
| `set within` | 203 | Whether every place a set lends is lent by the other. |
| `row within` | 206 | Whether a code lends every place another does. |
| `code made` | 214 | A function a set lends nothing runs as it is. |
| `code written` | 222 | The code under its name, each call in it named for what it is given; the calls of the loops after this one ask for their sets. |
| `call asked` | 233 | The set a call of another loop asks for, noted. |
| `called by` | 242 | The name a call has: inside its loop, that of the set the code is written for, or of the one the calls that keep a value ask for when it lends no less; of another loop, that of the set it asks for. |
| `name from set` | 249 | The name of a function in a set, or its own when the set lends it nothing. |
| `places given` | 257 | The places a call gives a value lent to the function it is in, or that its body keeps, where the function called would own it. |
| `lent by` | 308 | — |
| `is lent` | 263 | A counted value the function only reads: a parameter of it that is lent, or a value read from one. |
| `may lend` | 270 | Whether a call may lend at place j of a function: one that keeps it whole needs a holder of it whoever calls, and an operation with variants is one table of codes the run chooses from, all taking their parameters one way. |
| `AliveEnv` | 276 | ── The values read after a call ── One walk from the end of each path, as that of the holders (middle/opt/counts, `counted body`): a `Jump` is followed by the code of its join. |
| `alive named` | 278 | — |
| `alive body` | 281 | — |
| `alive case` | 299 | — |
| `first given` | 304 | — |
| `kept named` | 313 | A call with the places whose value the body keeps past it. |
| `is alive` | 323 | A value read after the call or at another place of it, by its name; or a part of a value read there, which then cannot give the part up. A part read from the value before the call is a value of its own: it takes a holder before the value goes (counts, `value point`), so it keeps nothing. |
| `alive at` | 327 | Whether what is read there keeps a value, or reads the value it is a part of. |

## Why a call that keeps its value lends it (FR-COMP-047 point 7; ASSUMPTIONS A203; FINDINGS E643)

A function owns a parameter so that a value of one holder can give up its parts and its block. Only the caller knows whether the value it gives has one holder left: it reads the value after the call, or it does not. A part read from the value before the call is no read of the value after it (`is alive`, FINDINGS E802): the part takes a holder of its own before the value goes (`value point`), so the value goes with its last one. Up to 1.1.68.177 such a part made the call lend the value, while the holders were placed as if it did not: two rules for one fact, and the parser, which keeps the line of a token past the function that reads on, had its state copied at each. So the way a parameter is taken is a fact of the call, held in the name the call has. `LentOf m js` is the code of m with the parameters js lent.

The line is: `wholly kept` finds the parameters a function keeps whole, for which a second code would save nothing; `alive named` walks each body from the end of its paths and names each call given a value read after it; `modes of` reads the modes of that program, where a parameter its name says is lent is no node of the graph; `program of codes` makes, loop by loop and callers first, each code a run reaches, and in each the calls name the code of the set they ask for. The modes are then read once more, from the program made, and stay with it (`mp_modes`): the verifier reads them there. It read them again from the code up to 1.1.68.171, and that cannot be right for every place: a parameter is owned because a part of it is kept, and once the part has been given up the code no longer says so.

A parameter of a join is lent or owned as a parameter of a function is, and is found by the same walk (E649). Each has two questions of its own: whether a way in gives it a value the function holds, and whether a place after it wants the value whole. It is owned when both are so. A way that gives a value lent to a parameter that is owned gives it a holder; when no way gives one held, the parameter is lent, and the choice of one of two lent values costs no count. Not chosen: every parameter of a join owned, as it was, which counts at each step of a walk that picks its next part by a function; nor lent when one way is, which would lose the holder of the other.

**Why what is lent is a fact of a loop of calls (`loop lent`; ASSUMPTIONS A216; FINDINGS E753).** Functions that reach each other by calls are one loop. Where a loop moves its parameters from place to place, the places given a lent value change at each turn. A code for the places of each turn is one code for each step a parameter takes: n parameters made n codes of n places, all but the last run once. A loop keeps a place lent when every call inside it gives that place a value lent, so the calls inside a code stay in that code. A loop then has one code for each set its callers ask for, and one for the calls of its own that keep a value. Not chosen: a bound on the number of codes, which is a silent limit; one code for all the callers, because the caller that gives the last use of a value would lose its blocks.

A code with a parameter lent does the work of the owned one less the counts: the value it is lent has another holder while it runs, so the owned code could not take a part or the block of it either.

**Why what is given up, taken or carried stands by its number (FR-COMP-047 points 1 and 6; FINDINGS E715, E719).** Five questions of stage 8 were asked by walking a list for each item of another: which of the places given a holder is a part of the value let go (`unpacked`), which parts of a value a run outlives (`parts outliving`), which way of a join tests a constructor (`way tested`), which group of lanes a parameter of a round carries (`carried by`) and which form a copy fixes for a parameter (`form params`). Each cost the product of the two. The number is there in every one of them: the block a part is of, the place of a part in its block, the constructor a way tests, the place of a parameter. So each is a table made once by one walk, and the question is one search. A set that is kept in order and searched by halves was not chosen, because the maps of `common/map` are that already.

**Why the joins whose code reads a tensor are found by one walk (`codes reading`; FINDINGS E719).** A tensor carried as lanes is laid again before a join whose code reads it. The question was put to the code of each join apart, so joins one inside the other read the innermost code once for each join around it. The walk now answers for a body and for every join in it at once.

## `lib/middle/opt/walks.ridgun` (570 lines)

`open all` (16 §2, R7): calls opened, the identities applied, copies made for known functions and for the forms of regions, and counted rounds made loops, until nothing changes. The graph of calls is worked by its groups: the functions that can reach each other, those called first. A group is settled (which of its functions may be opened, which parameters are slots), then each of its functions that waits is brought to its end: its calls opened, the identities applied, its body made a loop when it is one. A function leaves its group as soon as all it names lies in groups left: it is on no cycle, and those that name it are told what it now is. When none waits, what still holds together and has changed is asked of the graph again, itself alone: a cycle may have come apart. The groups not yet left stand on a stack. What may be opened goes from the functions called to those that call them; what is known of a parameter goes the other way. So the known sites of a function are sent to their copies when no group stands, the last function walked first: those that call before those they call. A function made for a value is then whole when its own sites are read, and the one written for any value is lost with its last caller, its sites never read. Sent with the functions called first, a row of n functions that each give the next a function around their own had a copy for each part of the row that was known: n times n. Between functions on one cycle there is no such order, as each calls the others. So their sites are sent together, with those of the copies they ask for, before the graph is asked again: once for all the copies of a cycle, not once for each. The form of a region goes the way of what is opened: a call that gives one is sent to its copy when the functions called are whole (`forms given`), as the copy is made of the body, and only a body with its calls opened is a loop. The one rule of the stack: a function names functions of its own group and of groups left. A function a body names for the first time, as a copy it asked for, joins the group of the one that names it. A group that names one still on the stack below it joins that one: they may lie on one cycle. So a cycle is always seen whole when it is asked for. What a function leaves by is found once for each function it names: it keeps the one that holds it, and looks for the next only when that one has left (`leaving tried`). So a row of functions or of cycles of any length, each known only when the one before is, and a cycle that comes apart one function at a time, are one way down the stack. A round over the whole program is for one thing: functions that only name each other, which no count of who names them says are lost.

| Function or type | Line | What it does |
|---|---|---|
| `Walks` | 58 | The program, and what is known of each function the roots reach, by its number: what it names, how it reads its parameters, which of them are slots, whether a call of it may be opened, and who names it, with the numbers of arguments of the values each makes of it. `wlk_kept`: those a pass still to come reads by name. `wlk_owed`: those that wait, made or changed or told something new since they were walked. Then how many the roots were found to have lost, how many walks of a function there were, and how many rounds; how many functions the graph was asked for, one as many times as it was, and the most there were on one cycle. |
| `GroupState` | 62 | Where a group stands: of functions not yet asked of the graph; of functions that reach each other; settled; settled and changed since; or left. |
| `CallGroup` | 68 | The functions of a group (some may have left it), those that wait, the next first, and those told something since, the last first, which wait behind them; the values made of its functions, by their numbers of arguments; for each node (`CallNode`) what it names from the one that holds it on; and by the one that holds them, the nodes it holds. Of a cycle, those walked since it was last asked which are whole (`group judged`). |
| `group of` | 70 | A group of some functions, with nothing yet known of what holds them. |
| `Walking` | 78 | A round: the groups by their numbers, the group of each function, and the groups not left, the next on top; then the functions walked that have known sites not yet sent to their copies, the last walked first, each once: those whose turn it is (`wkg_sending`), and those that wait for theirs, until every group was left once (`wkg_begun`). For what is whole: by a function that is not, the one it calls that holds it; by that one, those it holds, each with the functions it calls that were not looked at yet; and those held that call one that may be opened since. |
| `open all` | 80 | — |
| `all walked` | 90 | The rounds, until one loses no function. A round ends: a call is opened once (the functions opened are in no cycle), a copy is made once for each slot and value of a function and for each set of forms, a round is made a loop once (it is then no round), and the identities make a function smaller. |
| `first walks` | 93 | What is known at the start: every function the roots reach, each waiting. |
| `key map from list` | 98 | The set of some numbers. |
| `adopted` | 103 | Function k with its rows, and those a pass still to come reads by its name. |
| `rows told` | 110 | What the body of function k names and how it reads its parameters, in the place of what was known. |
| `names known` | 116 | What function k was last known to name. |
| `namer put` | 119 | Function k put among those that name j, with the numbers of arguments of the values it makes of it. |
| `named less` | 124 | Function k taken from those that name j. |
| `forgotten` | 128 | Function k is known no more: nothing the roots reach names it. |
| `is named` | 133 | Whether anything names function k, or a pass still to come reads it by name. |
| `any namer` | 136 | Whether some function is in the table. |
| `one round` | 141 | A round: the whole program as one group, then the stack until it is empty. |
| `round closed` | 150 | What only functions the roots do not reach name is lost. |
| `stack walked` | 156 | The groups on the stack, until none is left. |
| `nothing waits` | 166 | Whether group i is settled and none of its functions waits: what is to be sent goes before it is asked again or left. |
| `sends begun` | 170 | It is the turn of function k, when its sites were not sent before it, and of those on a cycle with it. |
| `cycle mates` | 176 | The functions on a cycle with function k; none when it is on none. |
| `group walked` | 180 | One thing done for the group on top. |
| `group put` | 190 | Group i as it now is. |
| `group left` | 193 | Group i left, and off the stack. |
| `group parted` | 198 | A group that names a function of a group below it on the stack joins that one; else it is asked for its parts. |
| `graph asked` | 209 | What was asked of the graph, counted. |
| `group below` | 215 | The group of function j when it stands below group i on the stack. |
| `rows among` | 220 | The rows of some functions. |
| `made among` | 224 | The values made of some functions, by whoever makes them. |
| `value stands` | 227 | Function k among those whose value takes n arguments, once. |
| `groups joined` | 232 | Group i put into group d, which stands below it. |
| `altered` | 238 | A group whose functions are no longer those it was asked with. |
| `parts sorted` | 247 | One part: the group is settled. Several: each is a group, those called first on top. |
| `part seated` | 254 | One part of a group, as a group of its own. |
| `group settled` | 262 | A group that is a cycle tells what it is, and each of its nodes is given the one that holds it; a function on no cycle leaves when it waits no more. |
| `group told` | 272 | What some functions tell: their slots, and which of them may be opened. |
| `leaving tried` | 284 | Each of some nodes of group i leaves it when nothing it names holds it: a function in no group left, or the values of a number of arguments some function of the group is made as. A node held keeps what it names from that one on, as what has left does not come back; so each name is looked at once. One that leaves has those it held tried. A function that waits is tried when it has been walked. |
| `stays in` | 293 | Whether a node is in group i and does not wait. |
| `names ahead` | 299 | What a node names, from the one that held it when it was last tried. |
| `held from` | 305 | Some names from the first that holds a node of group i on; none when none does. |
| `holds there` | 311 | Whether a node holds those of group i that name it. |
| `node left` | 318 | A node out of group i: the values of a number of arguments hold nothing more; a function has a group of its own, left, and tells what it is. |
| `function told` | 334 | A function is whole when it has been walked, its known sites are sent and those it calls are whole; those on a cycle with it are not waited for, and are never opened. Only a whole function is opened, or copied for the form of a region: one with sites to send may lead back to itself by a copy it asks for; and one that calls a function not yet whole would grow after it was opened, and all it was opened in would be walked again for each function under it. A function not whole is held by one it calls, and looks for the next only when that one is whole, so each call is looked at once. Function k out of its group, or on a cycle that stays: those that name it wait when it gained a slot. One of a cycle is judged when the cycle is left, with its functions walked. |
| `function judged` | 343 | Function k, walked: whole, or held, or with sites to send. |
| `group judged` | 349 | The functions of the cycle of group i that were walked since it was last left, but those that left it or wait again. |
| `judged there` | 353 | Function k judged, when it is still in group i and does not wait. |
| `wholes tried` | 360 | Each of some functions, with those it calls that are still to be looked at: it is held by the first that is not whole; or walked again, when one it calls may be opened since it was held; or whole, and those it held are tried. |
| `forms known` | 369 | Whether function k gives a function it calls a region of a form it knows. |
| `forms given` | 377 | Function k, whole but for the regions it gives, with those calls sent to the copies for their forms. The functions it calls are whole, so a copy is made of a body whose calls are opened, and one that is a counted round is made its loop as soon as it calls itself. It holds itself until it has been walked again. |
| `from unwhole` | 385 | Some functions from the first that is not whole on; none when each is. |
| `is unwhole` | 392 | Whether function j is not whole: it waits to be walked, it has sites to send, or one it calls holds it. |
| `hold placed` | 396 | Function k held by function j, with those it calls after j, and not to be opened. |
| `freed by` | 400 | The functions function j holds: one held by another since is that one's. |
| `whole made` | 404 | Function k is whole: it may be opened, or not, by its row. When it now may, those that name it are walked again. |
| `on cycle` | 413 | Whether function k is on a cycle, as its group was last settled. |
| `opens put` | 417 | Whether function k may be opened, kept. |
| `opens told` | 427 | Function j names one that may now be opened: it is walked again, but not before it is whole; one with sites to send is walked when they are sent. |
| `namers known` | 434 | The functions that name function k. |
| `callees known` | 438 | The functions function k calls, but those on a cycle with it. |
| `waiting` | 447 | Function k waits, before the others of its group (`ahead`: one made or changed) or behind them, so that one told of many things is walked once for all; a group left stands on the stack again. |
| `waits put` | 454 | Function k among those of its group that wait, before the others or behind them. |
| `group called` | 458 | Group i with a function that waits: on the stack again if it was left. |
| `walked at` | 463 | Function k walked, when it waits. |
| `walk done` | 471 | Function k has been walked: with what it names now, it may leave its group, and its known sites are to be sent. |
| `to send` | 475 | Function k among those whose sites are to be sent, when it has a known one; one that is there keeps its turn. |
| `calls settled` | 483 | Function k with its calls opened and its body settled: it waits no more. |
| `function settled` | 493 | A function with its calls opened and its body settled, until it calls none that may be opened: a function value given to a function opened is called by its name from then on, and that call may be opened too. It ends: a function that may be opened is on no cycle, with the values it applies. |
| `body settled` | 501 | A body with the identities applied and each join that takes apart a value a way to it builds written as its ways (`joins parted`: the calls opened bring them), until neither changes it. |
| `copies given` | 510 | The known sites of function k, when it is still known, sent to their copies: it waits again, behind the copies made for it, which its body now names, and is then whole. |
| `loop given` | 522 | Function k made its loop when its body is a counted round on one place of tensors (16 R16): a call of it may then be opened, as it no longer calls itself, and the loop joins those around it. One that is no loop reads the rows of the regions made in it as lanes (`rows taken`); while it still gives a region of a form it knows, it may become one. |
| `turned given` | 528 | Function k, of body f, made its loop (`range as loop`); else the next of the three ways that gives (`stretch given`). |
| `stretch given` | 537 | Function k, of body f, which is no loop, made to ask its ways out once a stretch; or its rows read as lanes; or as it is. |
| `made again` | 546 | Function k made g, in program p, which holds what g calls: it waits again. |
| `body renewed` | 552 | Function k with a new body. When it names or reads otherwise than before, its group has changed: what it names for the first time joins the group, and what nothing names any more is forgotten. |
| `group altered` | 561 | The group of function k, which has a new row, as changed. |
| `values added` | 565 | Group i with the values the body of function k makes of its functions: those of so many arguments name one more. |
| `value added` | 570 | One more function whose value takes n arguments: what those values name is looked at again. |
| `names joined` | 575 | Each of the functions js that is not known joins the group of function k, waits, and has those it names join too. |
| `copy slotted` | 586 | What is known with function j the slots of a copy from the start, so that a site of its own is known before the graph is asked with the copy in it. |
| `names dropped` | 590 | Each of the functions js that nothing names is forgotten, and then those only it named. |

## `lib/middle/opt/alike.ridgun` (189 lines)

One function for each code (FR-COMP-047 point 11): functions whose code is the same are one, and every call of the others is a call of that one. The copies made for what a call fixes come out the same when what was fixed does (two lambdas of one text given to `map`), and so do the entry and the round of a function that calls itself when the round is given nothing the entry has not (16 R12). It is the first thing done with a program stage 8 gave and its verifiers read (back/lir/compose, `laid out`). Before that a name says more than its code: a round knows what its entry asked, and that its value has one holder, by who calls it, and one function called by the callers of two would know only what both do. The functions are gone over with those called first, so that when one is looked at, what it calls is named by the function that stands for it: two codes are then compared as they are. One that calls itself calls the one it is compared with. Each function is found by a number of its whole code, so the pass costs the size of the program. Functions on a cycle of several stay as they are: whether two such cycles are one is asked of both whole, for each pair of them. The program; by the key of a name, the functions left out and the one that stands for each; and by the number of their code, those that may stand for another.

| Function or type | Line | What it does |
|---|---|---|
| `OneCode` | 31 | The program; by the key of a name, the functions left out and the one that stands for each; and by the number of their code, those that may stand for another; and the roots, which are kept under their own names. |
| `one for each code` | 34 | The program with one function for each code its functions have. |
| `part coded` | 38 | The functions of one part of the graph of calls, each with what it calls named by those that stand. |
| `function coded` | 44 | Function k, on a cycle with no other when it is `alone`: left out when one that is kept has its code; else kept. |
| `joined to` | 55 | Function k, which is f, left out: the one named m stands for it. |
| `reached by name` | 60 | Whether something other than a call asks which function it is: a variant is chosen by its name at start (16 R18), and the code of an `idem` function is what its value is kept by. |
| `code noted` | 68 | Function k by the number of its code: as it is compared, its own name told as such, and, when it calls itself, as one that calls it is, so that an entry finds its round. |
| `same code` | 77 | Whether function j has the code of function k, which is f: it takes and gives the same, the same way, and does the same, a call f makes of itself being one of j. |
| `taken alike` | 83 | Whether two functions have the same parameters and result, and know the same of what they are given. |
| `function left out` | 87 | The program without function k, which is f. |
| `callees named` | 93 | A function with each one it calls, or makes a value of, named by the one that stands for it. |
| `standing for` | 97 | The name of the function that stands for the one named m: its own, when that one was kept. |
| `callees renamed` | 103 | A body with the name of each function it calls, or makes a value of, changed for the one the table has for it. |
| `code number` | 113 | It is made of all a program can write many of: names, atoms, numbers of parts, operations and their kinds. The names in `own` are told as the function itself. That two codes of one number are the same `same code` says. |
| `site number` | 117 | A statement by what it says, without the bodies inside it, which `m sites` goes over. |
| `atoms numbered` | 128 | The numbers of some atoms, in their order. |
| `rhs number` | 132 | An operation by its kind, what it names and its atoms. |
| `step numbered` | 148 | A step of a loop by what it reads and where, and by the row of its operation. |
| `shape number` | 154 | What a part is read of: its constructor, when it has one. |
| `case number` | 160 | What a way of a choice is taken for. |
| `callee number` | 170 | What a call goes to: a function by its name, an entry of the runtime by its number, a value by its atom. |
| `name number` | 177 | The number of a name; none of its own for one of `own`. |

## `lib/middle/opt/growing.ridgun` (271 lines)

The one rule of what grows where it lies, read over the program stage 8 gives: an operation that changes a value on the heap has the one holder of it, unless what runs after reads that value again. Where a second holder stands and nothing reads the value again, the operation copies all of it at each turn, and a list, a text or a group of a table made of n items costs n times n (FR-COMP-047 points 2, 3 and 7). `ridgunc dump --stage copies` prints a line for each such place, and the gate holds their number for the compiler itself. The rule is asked of the program and of no shape of it: who changes a value is one walk of the graph of the parameters (counts, `given flow`), and what is read again is what the code after reads, of the value, of what it lies in, or of that part of it. Two things it does not say: a value whose second holder is made on another path or by a caller that keeps the value for good, which only a run can tell; and the emptiness of the value itself asked after the change, which counts as a read. What one function is read with: its facts, its nodes in the graph of the parameters, the first node of every function, the nodes an operation changes, and what the code of each join around reads, and holds. Of the code from a point on: what it reads; the values something in it holds, to read them or to let them go;

| Function or type | Line | What it does |
|---|---|---|
| `CopyEnv` | 29 | What one function is read with: its facts, its nodes in the graph of the parameters, the first node of every function, the nodes an operation changes, and what the code of each join around reads, and holds. |
| `CopiesBelow` | 34 | Of the code from a point on: what it reads; the values something in it holds, to read them or to let them go; the values it changes and does not read again, each with what is held after its change: those of the next operation, whose holders are made just before it, and all of them, for a part read with a holder of its own; and those copied. |
| `copied unread` | 37 | Each value copied where it is changed and not read again, with the function that changes it. |
| `copied lines` | 45 | The lines `ridgunc dump --stage copies` prints, a name of the program said by `name`. |
| `change flow` | 50 | The parameters an entry of the runtime is given to change, themselves or by a part, through every call: a place that only keeps a value changes nothing, and a number a parameter holds has one size, whatever is made of it. |
| `grown param` | 57 | The parameter an atom is, or is read from (`asked param`), when a copy of the atom is of the size of it (`may grow`). |
| `atom grows` | 62 | Whether a copy of an atom is of the size of it (`may grow`): a place that holds a block of the heap; a number is none. |
| `changing spot` | 68 | A place that may change what it is given: an entry that takes it, or that copies it because it is read again; a parameter of a function or of a join, as the graph says of it. |
| `copies within` | 80 | One function: its copies, and the graph past its nodes, whose numbers follow those of the functions before. |
| `copies below` | 90 | A body from its first statement, read from its end. |
| `copies above` | 98 | Above one statement. A holder made for a value the next operation changes is the second one; one made for an operation before that is kept by it, and the change has to copy. A part has a second holder while the value it is read from is held (`still held`): that value let go before the change, the part has the one made for it. |
| `let go before` | 110 | A holder of a value let go before the next operation changes it: one made above this point is the one let go. |
| `still held` | 115 | Whether what a value is read from is held; one read from none is held by its own name, which the holder made leaves. |
| `copy standing` | 120 | The value at v when one of these changes is of it, and a second holder stands there by what is held after it. |
| `copies reading` | 126 | A statement that reads: its operands are read before it, and what it changes is asked of what is read after it. |
| `copies told` | 136 | Where an operation is given `spots`, by what is read after it (in `below`) and before it (`reads`). |
| `changes put` | 145 | Values changed by an operation, each with what is held after it, put among the changes. |
| `changed unread` | 150 | The value at a place of an operation that changes it, when what is read around it, at the other places of the operation and after it, is not it; and whether the place copies it itself, since the call lends it. |
| `may grow` | 160 | A value whose copy is of the size of it: a block on the heap that the program has not written. An `Int` is a word or a block of one size, whatever is made of it. |
| `joined lent` | 165 | A parameter of a join, which is lent only when no way to the join has a holder to give it: a text the program has written, or a value something else keeps. An operation that changes such a value has to copy it. |
| `is changed` | 171 | Whether a place changes what it is given: an entry does; a parameter does when an operation below it does. |
| `is lent there` | 187 | Whether a place is given its value lent, so that what changes it copies it. |
| `read again` | 200 | Whether the code after reads the value at v again: by its name, as the same part read once more, or with a value it lies in read whole. A parameter its name says is lent is read again by the caller. |
| `reads with` | 212 | What is read before atoms are: each value; and a value read from another is that one, or one part of it. |
| `holds with` | 216 | What is held before atoms are given or let go: each value, and all it is read from. |
| `atoms meant` | 220 | The names the read of an atom counts under: its own, and the part or the whole value it was read from. |
| `part place` | 228 | The name of part j of the value at r, whatever place a statement reads it into. |
| `copies ending` | 239 | From the end of a run: what each way out of it reads and copies. A constructor or a truth asked of a value is no read of what it holds. |
| `without places` | 260 | Before the parameters of a join are bound. |
| `copies beside` | 264 | Two ways out of a choice: a change in one is met in it. |
| `copies leaving` | 268 | A way out of the body: what it gives, by what is read and held past it. |
| `asks whole` | 272 | Whether a test reads what the value holds: a constructor and a truth are told by the word alone. |

**Why one rule over the program, and not a test for each shape** (FR-COMP-047 points 2, 3 and 7; FINDINGS E800). Four faults of one day
(E788, E790, E791, E793) had four causes and one effect: a list, or a group of a table, with a second holder at the moment it is made
longer, though nothing reads it again. Each was found by a program that ran too long, and a program has to be of the shape for that. The effect
can be read in the code stage 8 gives: a holder made just before the operation, a call that lends, a part read with a holder of its
own while its record is held; and what the code after reads. A holder let go again before the operation is none at it: a value gives a part
a holder of its own by taking one more and letting one go. The rule asks nothing of how the code came to be so, so it finds
the next one before a program does. Not chosen: a rule of `ridgunc lint`, which reads the source, where no holder is written; a fault
of the verifier, since the code is right and only slow, and a value may have to be copied (`e312`); a count kept by the runtime, which
tells of the runs made and not of the program.

**Why a row of a map is a row of its tensor (16 R16, R18; FINDINGS E836).** `m_(, arg) map f` goes along the rows of `m` and gives `f` each one. The walk of the library reads the row with `region part at` and writes the result with `region part written at`. When the axis given whole is the last, of a size its type writes, of 1 to 64 whole numbers, each row is a group (A186) and one stretch of memory. The lowering then says in the form where the rows lie (`GivenRows n k`): the first row, how many the region goes along, and k jumps, each "at every so many places, so many rows more" (`rows laid`). Stage 8 writes the read as `LanesRead` and the write as `LanesWritten` (`row of region`). From there nothing knows that the round came from a map: the versions, the bounded round and the turns of several rows read it as the round over rows a program writes itself.

The number of axes gone along makes no difference, nor the part of each. Two axes gone along whole are one run of rows, with no jump. A part of an axis, or one index of it, makes a jump when another axis is gone along before it, and only moves the first row when none is. Row c of the region is `first + c`, and the rows of each jump as many times as c has reached it. The first row, the count and the jumps are worked out once, before the walk, and are parameters of the copy made for the form; so they stay the same in every round, and the entry of the round asks its conditions of them (R19).

A read or a write of lanes says where the rows lie apart from the number of the row (`LanesRead`: a tensor, where its rows lie, a row, their count). The number is then the counter of the walk whatever the region, and what is asked of it is that it is below the count. With one number for both, a part of the rows would have been a counter plus a parameter, which no fact of R19 is of, and such a map would have taken no turns. Not taken: a rule of stage 7 that makes a loop for an operation given to a map (one loop more over groups, law 7; and a lambda around the operation would lose it); a clause for tables of two axes; the row found by one division for each axis, which costs every region what only the jumps need.

A row that is no such stretch (the axis given is not the last, its size is only known by the run, its elements are no whole numbers, or two axes are given) is a tensor the entry makes, as before.

**Why a fact of a bounded round names a size (`SizeAsked`, 16 R19).** A row was asked inside axis 0 of its tensor, whatever count it was checked below. That is the count of the rows of a table of two axes and of nothing else. The fact now names the size the check has: the axis it was read of (`SizeOf`), or the count itself, a number or a parameter that stays (`SizeIs`).

**Why the statements of a turn may name one tensor twice (`writes apart`, 16 R18; FINDINGS E836).** A turn runs each statement for its g rows before the next statement. A map in place reads row k of a tensor and writes row k of it. No row of the turn reads what another writes, so the order of the rows does not matter, and within a row the statements keep theirs. All the statements must name the row of the counter: a number that moves, or one beside it. A row whose number stays is the same row in every round, and each round reads what the one before wrote, so such a round goes one row a turn. The two rows are one when where they lie, their number and their count are the same atoms, or are made by the same operations on the same atoms (`first number`).

**Why the entry of a round asks a word of the numbers that stay (`words reckoned`, 16 R19; FINDINGS E890).** The entry asked a word of each number that moves. The number a round goes to stays the same, and the test of every round reads it; so does a sum with a number the function was given. An `Int` may be a block, so each round asked which it is, and a turn of several rows took a difference of two words, which may be none. One question before the round answers for all of them. A number that is no word, or nearer than `word margin` to the end of the words, sends the round to its checked copy, which is the round as written. Only what every round reckons with is asked: a number one arm reads alone may be large with no harm to the rounds that never reach it.

**Why the test of a turn moves the number that moves (`count ask`, 16 R18).** "g or more rows are left" was written `stop - number >= way`. Both are words, and their difference may not be. `number + way <= stop` says the same, and the number was asked at its entry far enough from the ends of the words for it.

**Why a copy for forms goes back with the regions its name says (`regions remade`, 16 R16; FINDINGS E890).** The name holds the forms, as the copy was made. The body holds what the passes left of them.

## `lib/middle/opt/ranges.ridgun` (322 lines)

`range as loop` (16 R16): a counted round over a range of the places of its regions, from the number its counter starts at to one every round has, is one `Loop`, then the value its last round gives. The range is a box of the table in one of two ways, and its form says which (`range box`). A round that stops at the number of places of a region goes along all its axes, each whole: its space is the counts of those axes. Any other goes along part of the last axis gone along, at one index of each axis before it: its places lie side by side while they do not pass the end of that axis, and its space is how many they are. The whole of a region of one axis is both; the first is taken, whose space is the count of the axis itself, which the loops beside it have. The round: values and regions worked out before its stop; every other round reads elements of regions at the counter and steps on them (loops, `scalar part`), or has one `Loop` for its step (`steps joined`), writes at the counter into regions, and calls itself with the counter plus one and every other parameter as it was. Each region goes along as many axes as the space of the round; the loop reads at the place of the region and writes there (`Into`, made apart from the tensors read at other places). Before the loop the run asks what the build does not know (R14): that the range is the box it is taken for, and that each count of a region that is not the atom of the space is equal to it, as is each size a row is written with; and that a tensor written is apart from each one read elsewhere. When one does not hold, the round goes on as it was, under a name of its own (`UnmetOf`, `range left`). A round that calls, makes a value, reads at another place, has a step of two loops or one that folds, or folds itself stays a round.

| Function or type | Line | What it does |
|---|---|---|
| `PlaceNames` | 34 | What the places made of a round are named from: a site no place of it is under, and a place of it. |
| `new place` | 37 | Number j of the places so made. |
| `names free` | 41 | The names of the places made of a round, its counter their root. |
| `RangeBox` | 46 | A box of the table a range may go through: the counts of the axes the loop goes along; each region with the part of it the box has in its place; and what the run must find of numbers for the range to be that box, with the statements that work it out. |
| `RangeBoxes` | 50 | The boxes a range may go through, in the order the run tries them; what it must find for any of them, with the statements all of them read; and the next number of a place. |
| `RangeAxes` | 53 | What the boxes of a range are made of: its counter, the counts of the axes gone along, and each region with the first place of the range on each of those. |
| `BoxLoop` | 56 | The loop through one box: the statements before it and what the run must find for it; what each round makes of what every round has; and the loop. |
| `RangeShape` | 60 | The two arms of the choice a counted round starts with: the counter, the number it stops at, the region whose places that number counts, when it is one; the statements before the choice, the arm it stops by and the one that goes on, read; the test, and the truth it stops on. |
| `range as loop` | 64 | The round f as a loop, when it has no way out but its count, its other rounds are steps on the regions in view and write at least once, and its last gives a value every round has. The round a loop goes on in when what it asks does not hold is no loop again. |
| `range left` | 73 | The function whose round goes on when what the loop of f asks does not hold: the one f was copied from for the forms of its regions, one for all its copies, to which the call gives those regions whole; f itself when it is no such copy. |
| `range made` | 78 | — |
| `box looped` | 89 | The loop through a box, when the work at a place is one. What the run found for every box is not asked again. |
| `value left` | 97 | The value the last round gives, when it is one every round has. |
| `range shape` | 107 | The shape of a round that goes on while its counter is under a number every round has: a test of the two, and one arm that calls the round. What comes before the test is done once more than there are places, so it is nothing but values. |
| `arm staying` | 120 | Of two arms the one that calls the round, with its truth and read, and the other; nothing when both do, or none. |
| `region counted` | 128 | The region of those made before the test whose places the number `end` counts: the count read of it (`region places`), or the number of rows a region says it goes along. |
| `places asked` | 137 | The region a right side counts the places of. |
| `rows as many` | 143 | Whether a region says that the rows it goes along are as many as a. |
| `works out` | 147 | Whether a statement does nothing but work out a value, count the places of a region, or make a region or a function value. |
| `goes under` | 155 | Whether a comparison of this truth says that the first number is under the second. |
| `moves by one` | 161 | Whether each call the round makes of itself is last and gives the counter plus one, and every other parameter as it was. |
| `param by one` | 166 | — |
| `rhs held` | 171 | — |
| `one past` | 176 | — |
| `round viewed` | 182 | What a round has in view with counter c, along one axis, with no region yet. |
| `PlaceWork` | 189 | The statements of a round before its choice and on the way on, without those that only work out what nothing after reads; the regions among them made of what every round has; and how the round ends. |
| `work read` | 191 | — |
| `line worked` | 200 | Walking back over a statement of the round: kept when it does more than work out a value, or when what is kept after it reads its place. |
| `region staying` | 206 | The region a statement makes of what every round has, with its place. |
| `steps read` | 212 | The work at a place as scalar steps and one loop on regions, for a loop along so many axes, when it is that, writes and ends in the round again. |
| `axes alike` | 219 | The counts of the axes gone along of the first of some regions, and each pair of counts the run must find equal for the others to go along as many; none when there is no region, or one goes along none, or along more axes or fewer. |
| `range box` | 227 | The boxes a range may be: the whole of the region whose places it stops at, when the counter starts at the first; else one for each axis gone along. |
| `axis boxes` | 235 | A box for each axis gone along, the first axis first: part of that axis, at one index of each axis before it, with every axis after it whole. Asked for any of them: that the counter is no less than 0, that the range ends no later than the places do, and that the regions go along as many. |
| `axes indexed` | 246 | The index on each axis of place x of a walk over some axes, their counts from the last to the first: the statements, the last first, the next number of a place, and the indices from the first axis to the last. The last axis goes fastest, as the walk of a region does. |
| `region begun` | 255 | A region with the first place of the range on each axis it goes along, `indices` the index of that place on them, after those done: the statements, the last first, and the next number of a place. |
| `index begun` | 263 | The sum of the first place of an axis and an index on it, which is the index itself from 0. |
| `products inward` | 269 | For each count the product of those after it, the first first, and that of all: the statements and the next number of a place. |
| `count multiplied` | 273 | One count more, before those done: what they are multiplied to is the product after it. A product of one is no step. |
| `axis box` | 279 | The box of axis k gone along, after those before it: its count, the product of the counts after it, and the index of the first place on it. |
| `axes parted` | 288 | How many times the range goes over the axes after one, whose product is `inner`; and that it begins and ends where they do. With no axis after, that is the places it has. |
| `axis ended` | 298 | That `count` places from index `at` on end within axis k. The first axis ends where the places of the region do, which is asked for any box. |
| `region narrowed` | 303 | A region with the part of it the box of axis k has in its place, `count` places of that axis, after those done. |
| `axis narrowed` | 310 | One axis more of a region, j the axes gone along before it: of axis k, the places of the range from its first; of one before it, the index of that place; one after it, and one it gives, as it is. |
| `range looped` | 320 | The body of a round made a loop for each box it may go through: what it did before its stop, and what its rounds made of what every round has, the same for each box; the statements the boxes read and what the run must find for any; then the boxes, each with its loop and the value a of the last round; and where none holds the round of gf as it was. That round takes its regions whole: those of a copy for forms are the ones its name says (`regions remade`), made here where the body makes them no longer. |
| `box exit` | 332 | Where a range goes on that is not the box asked: 0 is the round as it was, i the box after i others. |
| `boxes tried` | 336 | The boxes from the i-th on, one asked where the one before it does not hold, their questions at the places from j on. |
| `box asked` | 342 | The loop of a box and the value a, when the run finds what it must, else label l. |
| `asks placed` | 348 | The tests of what is asked, each at a place of its own from j on. |
| `tests held` | 352 | Body b where every test holds, else label l. |
| `forms remade` | 356 | The statements that make the regions of gf from the parts f takes in their place, when f is a copy of it for their forms, each of the kind f holds. |
| `kind parted` | 362 | The type of a region parameter of gf in f, which takes its parts: a copy for kinds may hold its elements in another way. |
| `let as line` | 367 | — |
| `line asked at` | 370 | — |

## `lib/middle/opt/stretches.ridgun` (223 lines)

`stretched` (16 R18, *A stretch between two askings*): a round that may leave after its count, as the pieces of a range do to offer the half of it, asks its ways out once for a stretch of its places. The places of a stretch are a round of their own (`StretchOf`), counted and with no way out, so what is made of such a round is made of it by the functions that make it: a loop (`range as loop`), turns of several rows (`wide turns`), a bounded copy. Nothing else cuts a round for asking. The round itself keeps its ways out, and runs a stretch of one place where they are not all known not to be taken. It is so only where the work at a place is known from its form (`work known`) and each way out has a test that is the same at every place (`ways asked`); a round that calls a function of unknown work asks before each place. The scalar steps of a stretch, about (16 R18). A thread offers work at most one stretch later than with none, some microseconds, short beside the 50 a worker takes to wake (core/agents.ll, `rg_look_ns`); and the question is one word read against thousands of steps.

| Function or type | Line | What it does |
|---|---|---|
| `stretch steps` | 33 | The scalar steps of a stretch, about (16 R18). While processors are free a thread may make an offer a stretch, so a stretch is the work of ten offers that their thread takes back, at least: the power of two next above ten such offers over the shortest step, that of an operation on a group. It stays short beside the 50 microseconds a worker takes to wake (core/agents.ll, `rg_look_ns`), for a thread offers work at most one stretch later than with none. |
| `WorkAt` | 37 | The work at a place, as numbers to multiply, and the statements that read those of them that are sizes: each reads what every round has. |
| `stretched` | 40 | The round f, asking its ways out once a stretch, and the round of a stretch. A round has one: it is not cut again. |
| `round of stretch` | 53 | The round of a stretch: the work of f at each place from its counter to one more parameter, its last. It gives nothing: what f gives, its last round gives. |
| `region line` | 64 | The statement that makes a region. |
| `round asking` | 69 | The round that asks: no way out taken by the tests that are the same at every place, a stretch of many; else its ways as they were, and where it leaves by none of them, a stretch of one. |
| `says when` | 89 | Whether a test asks a row of which no is always a right answer (`NoneInRecord`, common/builtins): so it may go unasked, as if told no. |
| `moment read` | 93 | Whether a right side asks such a row. |
| `tests stayed` | 99 | Body b where each test has the truth value beside it, else label l. |
| `line copied` | 103 | A statement copied: at a place under the site, what it reads as `under` says. |
| `StretchPlace` | 109 | What the round that asks works out for its stretches, each at a place of its own: that its counter is 0 or more; the end of a stretch of one place and its run; the share of the steps one place takes, and the most places so; the end of so many, and whether the range goes on after it; the places left where it does not, the fewest of the two; how many places the stretch has, its end and its run; and the run of all that is left. The products and the axes tried take the places after them. |
| `stretch number` | 112 | One home for the numbers of those places. |
| `stretch place` | 128 | — |
| `StretchExit` | 133 | The joins of the round that asks: a stretch of one place; the fewest of the places left and the most of a stretch; the places it has; and, of axis i, the axis after it, and the fewest of its indices. |
| `stretch exit` | 135 | — |
| `stretch run` | 144 | The stretch up to `end`, its unit at place `at`, and the round again from there. |
| `counter moved` | 149 | — |
| `stretch most` | 156 | The most places of a stretch, those whose work is `stretch steps`, one at least, with the statements that work them out and the next number of a place: a number written where the work at a place is one. |
| `stretch counted` | 168 | A stretch of many places, `moments` around what is done where the range goes on after the most places of one. Of a range over places with no axes it is the most places there, and all that are left elsewhere: each end is one the walk of a held range knows (middle/opt/owning), so the items of a list are given on by stretches. Of one over axes it is the largest box from the counter on (`axis tried`) within the fewest of those two. |
| `BoxFrom` | 190 | Where the box of a stretch begins, and the places it has at most. |
| `axis tried` | 194 | The places of the largest box, tried from axis i on, each axis with its count and the product of the counts after it: where the first place begins the axes after i, and their product is no more than the places it may have, it is so many of them, up to the end of axis i; else the next axis is tried. The last has none after it, so it always serves. |
| `places within` | 210 | The fewest of `rows` and the indices left on axis i, of so many, from place `above` of a walk over it and the axes before it. The first axis ends where the range does or after it. |
| `lesser chosen` | 219 | The lesser of a and b at place q, then the rest, joined at l, the test at place `asked`. |
| `work known` | 227 | The scalar steps at a place, as numbers to multiply: those of the loop its step is, elements times steps; or, of a round of operations on rows, the sum of its statements. The steps are those the code does: one on a group is one step whatever its lanes, as one on a number is. None only when a statement calls a function, makes a value, or loops over a size the round alone knows: steps that are seen are always counted. |
| `statement work` | 236 | — |
| `work added` | 247 | — |
| `rhs work` | 253 | The steps of a right side: none of one that names, reads a size, a region or a word of the record of the thread, or writes the row it is given; one of a scalar operation, of an element read or written, of a value put at a place of a block, of a row read as a group, and of an operation on a group, called or opened here; one of a part of a value, a real, a feature or a block asked; and those of a loop of a written space. Not known of any other. |
| `row work` | 275 | — |
| `region in view` | 281 | Whether the form of the region a row is given is in view as far as the steps of the row hang on it: where its elements lie, or its rows. |
| `form in view` | 293 | Whether a region is made in view, so its form is known: a round over the places of one it is only given says nothing of where a row of them ends. It is cut once it is copied for the form (`forms given`). |
| `made region` | 299 | Whether a right side makes a region. |
| `size stated` | 304 | — |

## `lib/middle/opt/owning.ridgun` (631 lines)

The items of a list a function owns (16 R21): a range of places, from a number up to another, each of which holds an item nobody else takes. What may be done with a range is said here once, by the functions of a held range: it learns from a test whether an item is left, gives its first item, takes a value at the place it left, is cut at a number between its two, is given on, and is one where the arms of a choice meet. Whether the items are the function's to take or are held with the list is a truth value of the run that goes with the range from the question to its end. The walk over a body with the ranges it holds at each statement refuses all else. The pass that writes the forms (middle/opt/taking) asks this walk about what it would write, and the verifier asks it about what stands written, with the functions of the program and nothing else. ── A held range ── A number as a walk knows it: a place moved by a number written, or that number alone.

| Function or type | Line | What it does |
|---|---|---|
| `Spot` | 31 | A number as a walk knows it: a place moved by a number written, or that number alone. |
| `ItemLeft` | 34 | The items left in a range: nothing asked of them since the last was taken; so many at least, one or more; or none. |
| `HeldRange` | 40 | The items `hrg_items` from the number `hrg_from` up to `hrg_to`, which is never the lesser, both words of a list's places; the truth value that says whether the list has no other holder (`hrg_when`). How the range ends (`hrg_ends`; not said yet of one opened here, until a function that says it is given a part, or a block is made for its values), the place whose item was taken and which holds no new value yet (`hrg_open`: of a range that ends filled), and, of one opened here, its list and what that was asked. |
| `ListOpened` | 43 | The list whose items a function goes over from its first to its last, and what it was asked before. |
| `spots apart` | 46 | How far a number is past another, when the two are one place, or none, moved. |
| `spot moved` | 52 | A number n more. |
| `range learnt` | 57 | What a range learns of `a` and `b` being in the order `o`, when one is a place of the range beside its first and the other its end. |
| `range asked` | 65 | What the number `d` past the first of a range says of it, being in the order `o` with the end. The first is never past the end, so a first that is not the end is before it. |
| `left told` | 81 | What is known of the items left once n of them are told to be there: the most told so far. |
| `left beyond` | 87 | What is known of them once the first n are gone. |
| `some left` | 93 | Whether an item is there to be taken. |
| `items before` | 100 | How many items of a range lie before a number, when so many are told to be there. |
| `range taken` | 107 | The range without the item at `a`, which is its first and was asked: none for any other place, for one not asked, while a place taken before waits for its value, and where nothing says how the range ends. |
| `open left` | 113 | What waits for a value once the item at a place is taken: the place, where the range ends filled. |
| `range stored` | 118 | The range with a value at `a`, the place taken last. |
| `range given` | 125 | What is left of a range when its items from `a` to `b` are given on to what ends them as `ends` says: none when they are not one end of the range, or are cut from it at a number that is not told to lie in it (`between`), nor to have so many of its items before it. |
| `ends alike` | 138 | Whether a range may end so: it ends so already, or nothing says yet how it does and it is emptied. One is filled only into the block made for its values. |
| `range over` | 143 | Whether nothing is left to take of a range, nor to put in it. |
| `range met` | 148 | The range where two ways meet, when both leave it one: over on both, or with the same places left and the same place open. What only one of them asked is not known after. |
| `ends met` | 156 | How a range ends where two ways meet, when either says it. |
| `left met` | 161 | What is known of an item being left where two ways meet: what both say. |
| `OwnedParam` | 171 | By their places among its parameters: the items, the first number of the range and its end, the truth value that goes with it, and the block its values go into when it ends filled. |
| `owned params` | 174 | The ranges a function says it owns. |
| `owned param` | 178 | The range one fact says the function owns, when all it is said by are parameters. |
| `params at` | 186 | The numbers of the parameters some atoms are, when each is one. |
| `param said` | 190 | The number of the parameter an atom is. |
| `param at` | 195 | The number of the parameter a place is. |
| `InOrder` | 202 | Two numbers a truth value says are in an order. |
| `RangeFacts` | 207 | What the statements before say, on this way: what each function owns, and which leave the places of a block they are given as they were; the numbers beside others; the tests made; the numbers that lie between two; the first place that holds the count of a list; and the value each part was read from. |
| `range facts begun` | 210 | What is known where a function starts, given what is known of each function: nothing of its own numbers. |
| `spot of` | 214 | The number an atom is; none for one that is no number. |
| `facts learnt` | 223 | The facts learnt a statement that gives a value of type t. |
| `source noted` | 232 | The value a counted part is read from, which it lies in as long as the function holds no more of it; a word read is a copy. |
| `whole of` | 239 | The value a place is, or is read from at the end of its chain. |
| `count noted` | 245 | The first place a count of a list is read into is its count: any read after it is that place. |
| `spot noted` | 251 | A place known to be a number, when one is known. |
| `pair noted` | 256 | A row of two numbers: a test, a number between the two, or one moved by the other. |
| `spot beside` | 265 | The number c past another, when that one is known. |
| `arm learnt` | 270 | The ranges in the arm taken when a truth value is x. |
| `test of` | 276 | The test a truth value was made by, when a statement before made it. |
| `PieceStage` | 283 | A function value made with a range, which only the row that runs it once may take; or what that row gave, which only the row that ends it may. |
| `AskedNow` | 286 | What a list was asked, with the place of the answer. |
| `RangesNow` | 290 | What a way holds: its ranges; the pieces given to a function value that have not ended; and what a list was asked, as long as nothing after it read the list, which could give it one more holder. |
| `RangeFault` | 297 | What the walk refuses: an item taken, or a value put, that is not the next (`does`), with the range as it stands, if one is held; ways that meet and hold other ranges; a list whose items are gone over and which was not asked; a block for its values that is not made as the range asks; a list let go other than its items were gone over; a part given on that is no end of what is held or without its truth value or its block, with its two ends, or that is not held; a function that owns items given something else; a piece given to what may run it twice or never ends it; a place that a range holds read as a value; a way that ends and leaves a range, or a piece; items no fact says the function owns. |
| `ItemDone` | 300 | What a statement does with a place of a range. |
| `RangesOut` | 303 | What the walk found: the faults, the last first; and what the ways that jump to each label hold there, met. |
| `range faults` | 306 | The faults of a body whose function owns what its facts say: every item of a range taken once, none twice, and each range ended. |
| `range begun` | 315 | The range a fact says the function starts with. |
| `ranges walked` | 321 | One walk of a body, with what is known and what is held where it starts; the code of a join is walked once, with what the ways to it agree on. |
| `arm passed` | 342 | The walk of the arm taken when a truth value is x, with what that says. |
| `faults put` | 346 | Faults put with those found before, the last first. |
| `at label` | 351 | What the ways that jump to a label hold where its code begins; none when no way does. |
| `jump met` | 357 | A jump to a label: what this way holds has to be what the ways before it held. |
| `ways agreed` | 367 | What two ways hold where they meet, when they hold the same. |
| `after statement` | 375 | What a way holds after a statement, and the faults of it. What a list was asked holds up to the next statement that reads it. |
| `asked still` | 382 | What a way holds when a statement reads some atoms: an answer about a list read again is not kept. |
| `reads whole` | 388 | Whether an atom is value v or is read from it. |
| `after other` | 393 | The same of a statement that asks no list and opens none. A holder more or less of a block reads no place of it. |
| `item off` | 410 | Item i taken of the items at `xs`, with the truth value that goes with them, or that it is refused. |
| `value put` | 418 | Value v put at place i of the block b of a range, or that it is refused. |
| `ranges filling` | 427 | The ranges whose values go into block b. |
| `is filled` | 431 | Whether b is the block the values of a range go into. |
| `range of` | 435 | The range held at a place. |
| `range put` | 441 | What a way holds with one of its ranges as it is now. |
| `range instead` | 445 | A range, or the one that stands for it now when it is the same items. |
| `range opened` | 451 | The items p of a list, all of them up to its count: the list was asked just before, and nothing read it since. |
| `block opened` | 460 | A block for the values made of the items of a list: the list was asked whether its own may be it, none of its items is taken yet, the row gives a block that holds nothing, and it has as many places. |
| `range ended` | 466 | A list let go: its range is over, with the truth value and the end that go with it. |
| `opened here` | 472 | Whether a range was opened here on the items of list xs. |
| `after call` | 478 | What a way holds after a call: a function that owns items is given its ranges with their blocks, and what else is given is read as a value; but a block may be given to a function that leaves its places as they were. |
| `share given` | 493 | The part of a range one parameter of a call is given, with its truth value as it is and its block. |
| `ends into` | 504 | How a part ends that is given with some blocks: filled into the one, or emptied. |
| `cut between` | 509 | Whether one of the two ends of a part is a number told to lie between the ends of the range. |
| `cut from` | 513 | Whether a number was told to lie between the ends of the range as they are. |
| `is piece` | 519 | Whether a place is a function value that holds a range, or what one was offered as. |
| `piece moved` | 523 | A function value that holds a range, or what it was offered as, given to a row. |
| `kept back` | 533 | The faults of atoms read where only the forms of a range may: the items, the list they lie in and its parts, the block the values go into, a piece that has not ended. |
| `read guarded` | 537 | The fault of one atom read as a value, when it is one of those. |
| `range holds` | 545 | Whether a range holds value v: its items, its list or its block. |
| `range remains` | 549 | What a way that ends leaves: a range with items or with a block, a piece not ended. |
| `functions quiet` | 558 | The functions that do nothing a program can see, nor does any they reach, by the keys of their nodes: the most there are, in one walk of the graph of calls from those called up. A variant the run may choose in place of a function is one it reaches. Its time is that of the program and its calls. |
| `ring quiet` | 564 | The quiet functions known so far, with those of a ring of calls when each is quiet and calls only such. |
| `node quiet` | 572 | Whether a node of the graph of calls does nothing a program can see itself. The values of so many arguments never do: a function that applies one is not quiet, whatever values the program makes. |
| `body quiet` | 579 | Whether each statement of a body does nothing a program can see, what it names is in the program, and a function it has a row run is one it made itself, and so names: any other could do anything. |
| `value made here` | 585 | The place of a function value a statement makes. |
| `values run` | 591 | The function values a statement has a row run. |
| `spares places` | 598 | Whether a function leaves every place of a block it is given as it was and reads none, and gives nothing: it is quiet. Such a function readies the pages of a block before its values come. |
| `site quiet` | 602 | Whether a statement of a body does nothing a program can see. |
| `rhs quiet` | 616 | A statement that gives a value of type t, whose function, when it calls one, is asked of that function; the rows of a round cut in pieces; the arithmetic of its places, which gives a word and stops nothing; and a holder more or less of what it reads. |
| `row looks` | 625 | A row that reads one word of the record of the thread and does nothing. |
| `range fault text` | 634 | What a fault says, with the names of the program. |
| `done text` | 651 | What was wrong with a statement at a place of a range. |
| `ranged text` | 656 | A range as a text, or that there is none. |
| `ranges text` | 661 | The ranges of a way as a text. |
| `range text` | 665 | One range as a text: its ends, its items, whether one is left and the place that waits for a value. |
| `left text` | 673 | Whether an item is left, as a text; nothing when it was not asked. |
| `spot text` | 679 | A number as a text. |

## `lib/middle/opt/taking.ridgun` (792 lines)

A list at its last use gives its items up to the function that goes over it (16 R21; FR-COMP-047 points 2 and 3). Such a function reads the list at places that go up one by one, or hands parts of it on; it is written once more over the items (`TakenOf m j`), with a truth value that says whether the list has no other holder: then an item is taken, else it is read with one holder more, as before. A call that goes over the whole list calls a function that asks the list, runs that code and lets the list go (`OpenOf m j`). Where the items are read into a block made for as many, the block is that of the list when the truth value says so (`FilledOf m j b`). Which functions these are is no matter of shape: each is written as it would take, and the walk of a held range (middle/opt/owning) says whether it may; one refused refuses those that give it a range, so the greatest set is left. ── What a body does with its lists ──

| Function or type | Line | What it does |
|---|---|---|
| `GivesOn` | 32 | A function named with what it is given: called, or made a function value of. |
| `FnLists` | 36 | A function, its number, what is known of its numbers, and by the place of each list the items read of it and what it is given to; every function it names with what it gives it; and the pairs of numbers it tests. |
| `lists seen` | 39 | What a function does with its lists, by one walk of its statements in their order. |
| `list site` | 43 | What one statement adds to it. |
| `list read` | 50 | A right side that gives a value of type t: a function given lists, an item read, two numbers tested. |
| `order noted` | 61 | Two numbers a statement tests, when both are known. |
| `gives noted` | 66 | A function given values, noted once for the function and once for each place it is given. |
| `give noted` | 70 | A place a function is given. |
| `item asked` | 75 | The number of the item a read of a list asks. |
| `TakeNode` | 83 | Function `tn_fn` with the items of the list at its parameter `tn_list`; and, where they are read into a block it is given, the parameter of that block. |
| `RangeTop` | 86 | Where a range begins and ends, by the parameters of the function: the end is one of them, or the count of the list. |
| `TakeBounds` | 89 | The two, each none while nothing says it. |
| `TakeGraph` | 97 | The functions of a program with what they do with their lists; the nodes, each with its number, found by that of its function; what each gives its range to; where the range of each begins and ends; the copies that stand, and the functions that ask a list and run one, by the numbers of the nodes; and, of each function that knows what its entry asked, the calls of it, by the function that makes them. It grows: what is known of a function or a node is worked out once, and a function written later is one more. Two things are those of the program before. The functions that leave a block as it was: a copy takes items or fills a block, so it is none. And the ring of calls each node of the graph is on, by its key: a copy calls what the function it is written from calls, or copies of them, so it is on a ring only where that one is, and has the number of its ring. |
| `lists known` | 100 | What the functions of a program do with their lists, with no node yet. |
| `function read` | 104 | The graph once function k of its program, f, is read. |
| `calls numbered` | 112 | The calls of a function, each with the number of the function it is of. |
| `calls forgotten` | 116 | The table of calls without those function k made of function h, which is read again. |
| `call noted` | 123 | The table of calls with one more of function h, made by function k. |
| `fn asked before` | 127 | Whether function h knows what its entry asked (16 R19). |
| `functions written` | 131 | The graph with some functions written again, by their numbers, and with those made that the program does not have. |
| `ring joined` | 140 | The graph once function k, a copy, is on the ring of the function it is written from. |
| `function put` | 146 | A program whose function k is f, under the name it has. |
| `nodes grown` | 151 | The graph with the nodes `starts` and what each of them gives its range to, and with the copies of the new ones that stand. Where a range begins and ends is settled over the parts of the new nodes, those given to first; a node there before gives them nothing to settle. |
| `node unmade` | 160 | Whether the graph has no node like n. |
| `node added` | 164 | A node with its number. |
| `node before` | 168 | An order of the nodes, by the function, the list and the block. |
| `node at` | 178 | The number of a node. |
| `nodes alone` | 184 | A function with each list it reads an item of or gives on. |
| `touches list` | 192 | Whether a function reads an item of a list or gives it on. |
| `may take` | 199 | Whether the code of a function may be written with the items of its parameter j its own: a list the function is given. Not a parameter of an operation, whose variants all take theirs one way. One its name says is lent may be: a call that gives a part of a range on is not the last to read the list, so it was written as one that lends it, and the code that takes owns the part and nothing else of the list. No list begins there: where its caller has no range, a list lent is not opened (`node whole`), and a function that is lent one is no node by itself (`nodes alone`). |
| `nodes given` | 206 | The nodes a node gives its range to: a function given its list once, and its block once where it has one. |
| `lists of` | 210 | What the function of a node does with its lists. |
| `list place` | 214 | The place of the list of a node, and that of its block. |
| `param place` | 218 | The place of parameter j of a function. |
| `node called` | 224 | The node a call gives the range of node n to: its function is given the list at one place, and the block at one where n has one. |
| `node open` | 231 | The node of function h with the list at j, when it may take it. |
| `args at` | 237 | The places at which a function is given a value. |
| `bounds told` | 242 | How many ends are said in a part of the graph: what grows until the part is settled. |
| `bounds marked` | 246 | The ends of node i, with those of the others as they are so far. |
| `bounds of` | 254 | A range begins at a parameter its items are read beside, or that is given as the beginning of a part. Of more than one it is that whose range the tests say an end of: a round that gives on all that is left goes on from the end, and that part begins there with nothing in it. It ends at the number the beginning is compared with on each way (`ends fitting`), the count of the list or a parameter; else where the parts given on end. |
| `bounds at` | 266 | The ends of the range of a node. |
| `first known` | 272 | The first of some values that is there. |
| `param beside` | 278 | The parameter a number is, moved or not. |
| `low given` | 283 | The parameter that is given on as the beginning of a part. |
| `spot given` | 289 | The number a function is given at one of its parameters. |
| `top given` | 296 | Where a range of xs ends when a part of it is given on that ends as b says. |
| `top at` | 305 | What a number is as the end of a range of xs. |
| `tops compared` | 313 | What the numbers beside parameter l are compared with, that a range of xs may end at. |
| `side compared` | 317 | What a is compared with, when a is parameter l, moved or not, and b may end a range of xs. |
| `ends fitting` | 325 | Of the numbers a range of xs from parameter l may end at, those it ends at on every way: where the first item is read the tests say that one is left before the number, and where the function returns with none read and none given on, that none is. A number the function compares for another reason is no end, wherever that comparison is written. None where no way says it: the parts given on do. |
| `spot ended` | 335 | The number a range of xs ends at; none for the count of a list the function does not read. |
| `EndsSeen` | 341 | What the ways walked so far say of some ranges that differ in where they end: the ends that hold on each, none before the first that says one; and what the ways that jump to each label know of them. |
| `ends agreed` | 344 | The ends that hold on one way more. |
| `ways ended` | 353 | Where some ranges of xs may end, by each way of a body as far as the first item read, the first part given on, or the return. |
| `TakeCopy` | 376 | What a copy is written by: the function as it was, its list, the place of the count of its items, and that of the truth value that goes with them. |
| `taken copy` | 379 | The function of a node written over the items of its list; none where nothing says where its range begins or ends. |
| `node name` | 398 | The name of the function that takes the items of a node. |
| `param taken` | 404 | A parameter of the function that takes: the list is its items. |
| `known touches` | 410 | Whether what a round knows is of its list: where it goes over the items the count is a number, and nothing is asked of the list. |
| `items taken` | 416 | A body with each item of the list taken where it was read, and read where it was read again; with its count read as the place that has it; and each function given the range named as the one that takes it. `seen`: the items taken on the way here, each with the place that holds it. |
| `item taken` | 427 | A right side in the code that takes, and the item it takes when it takes one. |
| `seen as` | 447 | Whether an item taken before is the one read now, read as the same type. |
| `call taken` | 451 | A function given the range, by the name of the code that takes it, given the count and the truth value as well; any other as it is. |
| `copies stood` | 460 | The graph with the copies of its new nodes that the walk of a held range lets stand. One it refuses refuses each that gives it a range, and so does one refused before; and a function that knows what its entry asked (16 R19) takes only when each that calls it does, as it has no entry but that one. |
| `edge back` | 473 | When the code node i gives its range to is refused, so is i; and when i is, so is a code whose entry i is. |
| `knows entry` | 480 | Whether the function of a node knows what its entry asked. |
| `calls unmet` | 484 | The new nodes of functions that know what their entry asked, called where no node gives them the range. |
| `calls bare` | 490 | Whether one of the calls a function makes of that of a node does not give it the range. |
| `call met` | 494 | Whether a call gives the node a range its caller has as a node too. |
| `copy refused` | 505 | Whether a copy may not stand: none could be written; the walk refuses it; an item it would let go one by one is a word of a type never counted, which has nothing to give up, or a real, which a list holds in a block of its own; or it ends by a call that may come back to it: its entry has work after its call, so such calls would each keep a frame. |
| `named owned` | 512 | What the function of a name owns: one of the copies, or one the program has. |
| `copy named` | 518 | The copy of a name, when it is that of a node and stands. |
| `node copied` | 526 | The node a copy is of, by its name. |
| `node numbered` | 533 | The node of the function named g with its list and its block. |
| `item worth` | 539 | Whether an item is worth the taking: one that is counted, or any that makes room for a value put in its place. |
| `ends by` | 546 | What a body ends by a call of, in the graph of calls: a function, or any value of so many arguments. An entry of the runtime is none. |
| `comes back` | 554 | Whether what is called may come back to the function of a node: the two are on one ring of calls. The program makes no value of a number of arguments that is no node, so a call of one runs nothing; a function on no ring is not known, so it may. |
| `ring numbers` | 562 | For each node of the graph of calls, by its key, the number of the ring it is on. A value applied may be any the program makes of so many arguments, so a call that comes back only through a value held in data is on the ring too. |
| `entries stood` | 568 | The graph with the functions that ask a list (`fn opening`) for the nodes some call of the functions given gives a list from its first item to its last, where the walk lets them stand; and those of them it did not have, each with the number of its node. |
| `entry opened` | 576 | The function that asks the list of a node, with the number of the node, when the walk refuses nothing of it. |
| `node whole` | 583 | The first of the nodes a call gives a list whole that has a function among those given; none for a function that knows what its entry asked, which nobody calls so, nor for a list the call lends, which is read after it. |
| `range whole` | 589 | Whether a call gives a node the whole of its list: from number 0 up to the count. |
| `count given` | 599 | The count of the list a call gives a node, when it was read before. |
| `fn opening` | 606 | The function of a node for a list gone over from its first item to its last: the list is asked for its holders, once; its items are gone over with the answer; and the list goes. It reads no parameter that says where a range begins or ends: every call of it gives those of the whole list. |
| `whole given` | 621 | What the code over the items of list xs, parameter l, is given at parameter j, which is q: the items for the list, 0 and the count where its range begins and ends. |
| `FillFn` | 631 | A function where a block may be filled: its lists; the lists it holds itself, each a value it made or a parameter it owns, and no part of another; the places read from each value, which it keeps alive; and, by the place of each block it reads as a list, which places are read after that. |
| `fill fn` | 634 | None for a function that makes no block to be filled. |
| `block begun` | 646 | Whether a statement makes a block whose places hold nothing yet. |
| `holds itself` | 652 | Whether a place is a value the function holds: it is counted, was read from no other, and is no parameter the name of the function says is lent. |
| `lists later` | 656 | What is read ahead of a body, and with it what is read after each block of it read as a list. |
| `way later` | 671 | The same of one way of a choice, put with the ways before it. |
| `block listed` | 677 | The block a statement reads as a list. |
| `SiteLines` | 684 | The statements between a block made and the list read of it: those of the block, the call that puts the values among them; those that ask nothing of the block, before the call and after it; the call, with the node it is of; and the list whose items it reads. |
| `FillSite` | 688 | A block made for as many values as a list has items, on the way to where it is read as the list of them: the block with its type, the row that makes it and the number of its places; the statements up to the one that gives the list, that one, and the body after. |
| `fill site` | 692 | What a statement that makes a block begins, when the values are put in it by one call given a list of as many items at its last use: the call reads nothing else that lies in the list, and neither the list nor what was read from it is read after. |
| `lines to list` | 705 | The statements up to the one that reads block q as a list, with that one and the body after it; none when there is no such one before the next choice. |
| `site lines` | 712 | The statements between, when they are such: one call puts the values, and what else is done to block q only readies its pages. |
| `lines of block` | 731 | The statements that read block q or what one of them made, and the others. |
| `line of block` | 737 | One of those statements, among those of the block when it reads it or what one of them made. |
| `lines around` | 743 | The statements beside a call, those before it and those after it, in their order. |
| `lines until` | 749 | The statements before a call, the last first. |
| `put call` | 757 | The call that puts a value at each place of block q: it gives nothing back, and is given with the block one list that has as many items as the block has places, which nothing holds after it (a call that kept it would lend it). |
| `lists counted` | 767 | The lists a call may have the items of, with the place each is given at. |
| `list counted` | 771 | A list given at place j, when it has n items and the function keeps no other hold on it. |
| `readies pages` | 778 | Whether a statement leaves the places of block q as they were: a function that does, a row that says so, or a statement that does not read it. |
| `lists filled` | 785 | The graph once each such block is that of the list, where the code that fills it stands. |
| `fills asked` | 792 | The nodes a function asks for: the code that would fill each of its blocks. |
| `fills written` | 796 | A function with its blocks filled where the code that does it stands, with its number. |
| `fill written` | 802 | The body with each such block that of its list, when that is held once and is the whole of its vector. |
| `fill stands` | 808 | Whether the code that fills stands, and the call asks it for the whole of the list. |
| `fill lines` | 813 | The statements of a site: the list asked for its holders and whether it is whole, its items, the block found, what was done to it with the call given the items, the list let go once every value is put, and the block read as the list. |
| `line filled` | 825 | A statement done to the block of a site: the call that puts the values is given the items, their count and the answer of the list, and the list goes after it; any other is as it was. |
| `atom given` | 834 | What the code that goes over the items is given for x: the items for the list. |
| `lists owned` | 841 | The parameters each function is to own so that its callers give the list up: those whose items it takes, by the numbers of the functions. |
| `lists named` | 848 | Such lists by the names of the functions. |
| `program taking` | 853 | The program with the lists at their last use given up to the functions that go over them (16 R21): first into the blocks made for as many values, then those gone over whole by a call. Of its functions and of those written, the ones it reaches stay. |
| `functions many` | 860 | How many functions the program of a graph has. |
| `lists each` | 864 | What some functions do with their lists, by their numbers. |
| `nodes read` | 868 | The nodes of functions that may take a list alone. |
| `lists opened` | 876 | The graph once each call of functions `ks` that gives a list whole to one that may take its items is given to the function that asks the list; then the same of the functions written for those calls, until there is none: such a function may give another list whole. It ends: a copy has one list fewer to take than the function it is written from, so there are at most as many turns as the most lists one function is given, and one. A turn reads the functions the turn before wrote, with the callers of those that know what their entry asked, and no other. |
| `functions opened` | 886 | The functions that ask a list, those met this turn, with the copies each of them reaches that the program does not have. What a copy it has reaches was written with it. |
| `copy unwritten` | 893 | Whether the copy of a node stands and the program does not have it. |
| `calls opened` | 897 | A function with each such call given to the function that asks the list, with its number; none when it has no such call. |
| `name opened` | 904 | The name of the function a call is given to. |
