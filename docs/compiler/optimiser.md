# middle/opt: function reference

Stage 8 (design 06, 13, 16): M to M, for a target. The graph of calls, the opening of calls under a bound of size, the copies of a function for the functions it is given, the versions of a round that calls an operation (16 R18), the identities, the rounds that read a part once, and the counts of holders (16 R1 to R14): every holder added and let go is written in M, once. `compose` is the wiring.

## `lib/middle/opt/callgraph.ridgun` (330 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `MProgram` | 22 | The functions in their order, by number; the numbers of each key of a name (`mname key`); the names a run starts from: `main` for a program, the exports for a library. |
| `program of` | 24 | The program of M made of a list of functions, numbered in order, with the names its run starts from. |
| `with fn` | 27 | The program with one more function, numbered after the last and entered in the table of names. |
| `mname key` | 32 | The number a function name gives, from its kind and the numbers inside it. |
| `fns of` | 48 | The functions in their order. |
| `fn at` | 51 | The function of a number, if the program has it. |
| `number of` | 55 | The number of the function of a name, if the program has it. |
| `named as` | 60 | Whether the name in a pair of name and number is the given name. |
| `callees` | 65 | The names a body calls, makes a function value of, or gives back as its code: every function of the program it can reach in one step. |
| `named here` | 68 | The names the first form of a body calls or makes a function value of. |
| `rhs names` | 80 | The name a right side calls or makes a closure of, when it does. |
| `call edges` | 113 | The numbers each function reaches in one step, for the graph of calls: the functions it calls; its variants for one group, since the run may choose any of them in its place (a variant of several groups is opened by a turn and reached by nothing: `variants called`); and, for each application of a value it makes, every function whose value the program makes and that the application gives all its arguments, since the value applied may be any of them. A recursion that goes through a value held in data is so a cycle of the graph like any other. |
| `values made` | 123 | The functions whose values the program makes, by the number of arguments an application of the value gives: the parameters of the function less the values the function value took. |
| `closures here` | 126 | — |
| `value width` | 137 | — |
| `applied widths` | 145 | The number of arguments each application of a value of a piece gives. |
| `processor variants` | 158 | The variants for processors of a function: the run chooses among them at start (FR-COMP-034). |
| `variants from` | 173 | The numbers of the variants for processors of a symbol, in the order written, found by one key, whatever their place, processor and width. Up to R18 they were counted from variant 0 up to the first the program lacked; once stage 8 leaves out the variants a target does not run (`variants run`), a variant for another processor written first left that count empty, and the operation was opened as a plain function. |
| `variant key` | 180 | The key of the name of every variant of the function of symbol s: one lookup finds them all. |
| `variant of sym` | 184 | A function of the program, with its place in the order written, when it is a variant of s. |
| `variant groups` | 190 | The groups a variant takes at once, its `by`; one for any other function. |
| `variants called` | 198 | The variants a call of m may run, in their order: those for one group, among which the start chooses (FR-COMP-034 point 4). A variant of several groups is opened by a turn of that many rows (`wide turns`), never called. One home for the rule, read by the edges of the graph of calls and by the choice of a version: up to commit 43 the edges took every variant, so the choice at start listed the variant `by 4` among those a plain call may run (FINDINGS E500). |
| `variant taken` | 203 | The function a call of m runs in code written for a set of features (FR-COMP-034 point 4, 16 R18): the first variant of m a call may run (`variants called`) that the set holds, else m. |
| `variant fns` | 209 | The variants of a function, in their order. |
| `variant needs` | 216 | What a variant needs of the processor: `instruction needs` of the instructions of its processor it names, each as it runs, on as many groups at once as the variant takes (`lane instruction`, `instruction at`: a variant `by g` keeps its body for one group, and the turn of g rows opens it for g, so it needs the form of each instruction for g groups); a function that is no variant gives none. |
| `lane instruction` | 221 | The instruction of a processor a statement of M names, if it names one. |
| `body replaced` | 227 | The program with the body of function k replaced. |
| `call parts` | 233 | The components of the graph of calls, callees first (common/graph); `Nothing` only when the walk of the graph broke its own rule. |
| `reached program` | 239 | The program with only the functions its roots reach (06, `reach`): the order of the rest is kept. |
| `is reached` | 247 | Whether the function is in the set of numbers kept. |
| `program key` | 256 | A number that changes when a function the roots reach changes: a round of `open calls` that leaves it as it was changed nothing. Two programs of one key are taken as one; the cost of a wrong match is a round not made, never a program that runs wrong. |
| `body key` | 259 | The number a body gives, mixed from the keys of each of its forms. |
| `form key` | 262 | The number the first form of a body gives. |
| `rhs key` | 272 | The number a right side gives; the memory operations are told by their atoms alone. |
| `shape key` | 307 | The number of a shape of a part, with the number of parts of its block. |
| `takes key`, `take key` | 175 | The number of how a row takes its operands. |
| `callee key` | 314 | The number what a call reaches gives. |
| `atoms key` | 320 | The number a list of atoms gives, in their order. |
| `atom key` | 323 | The number an atom gives; a text is told by its length. |

## `lib/middle/opt/compose.ridgun` (124 lines)

| Function or type | Line | What it does |
|---|---|---|
| `optimise` | 48 | The optimiser of M for a target: the variants the target never runs left out first (`variants run`, 16 R18), so no rewrite reads them; the loops made, joined and laned (`group code laned`), calls opened, identities applied, copies made and the versions of the rounds that call an operation until stable, the loops made, joined and laned again, writes in place guarded, rounds made, the unreached functions dropped, then every value given its holders. |
| `group code laned` | 55 | The maps of scalar steps made loops (the closure it no longer reads would stand between two loops and keep them apart), the loops of one space joined, those of an operation laned, with the identities after each; before calls are opened and again after. |
| `open calls` | 73 | Calls opened, the identities applied, copies made for known functions and the versions of the rounds that call an operation (`versions given`, 16 §2: `inline -> simplify -> specialise -> versions`), each version's round written as a turn of several rows where a variant `by g` within its set fits it (`wide turns`, 16 R18: after the versions and before the calls are opened again, so the turn still sees the calls of the operations it opens), until a round changes no function the roots reach (16 §2: the calls left counted only the calls of a known function, and a copy that opens one call and asks for another leaves that count as it was). It ends: a call is opened once (the functions opened are in no cycle), a copy is made once for each slot and value of a symbol, a round gets its versions once (it is then their choice, which calls no operation, and each version is named by its set), a version's round is written as a turn once (it then has its round of one row), and the identities make a function smaller. The identities are applied after the copies too: a function value a copy no longer reads is not made, whether or not another round follows. |
| `owned program` | 78 | Every function with its holders, the modes of the parameters read from the whole program; then the values the build knows to have one holder (16 R13). |
| `entry roots` | 84 | The names a run of the entry starts from: its `main`, or, for a library, every exported function. |
| `main of` | 90 | The `main` of the file the build starts at, when it has one. |
| `file roots` | 97 | Every function the root module of the file declares, as roots: `ridgunc steps` tells each one (E409). |
| `written in` | 102 | A row of a function of the root module, as a root. |
| `exported roots` | 107 | The names of the exported functions of a library, the roots of its run. |
| `export of row` | 110 | The name of a row's function when it is a function marked as exported, else none. |
| `ctor parts` | 116 | The number of parts of each constructor, as the matrix of patterns knows it. |
| `optimised faults` | 121 | What the verifiers of M find in the program stage 8 gives: the form of every function, and the holders of every value on every path. |

## `lib/middle/opt/counts.ridgun` (1618 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `Holding` | 29 | How a variable holds its value: it is one holder of a counted value (`Owning`: it gives the value away or lets it go), it reads a value something else holds (`Lent`: a parameter the caller keeps, a part that cannot change read from its value), or the value has no count (a word, a value written in the program). |
| type `VarFacts` | 36 | What is known of the variables of a function before any count: the type of each, the value each is read from (a part that cannot change, the same value under another name), the position of each parameter, the variables whose value is written in the program, the block each part read from a block lies in, and the parts an `Unpack` gives (each borrows from its value until the `Unpack`, and holds its own after). |
| type `VarEntry` | 41 | — |
| type `BlockPart` | 39 | A part read from a block: the value it was read from, the shape of that block, and its number. |
| type `Origin` | 46 | Where the value of a right side comes from: read from a variable with no count of its own, an atom of the program, or a value the operation makes, with one holder. A part that can change is read with a holder of its own (FR-COMP-037). |
| `part origin` | 50 | A part of a constructor or a tuple lies in the block of its value, with that block's shape (`BlockPart`), which may give it up (`Unpack`); the first element of a list lies in its vector, read through it. |
| `origin of` | 57 | Where the value of a right side comes from: read from a variable, an atom of the program, a part that can change, or a new value with one holder. |
| `var facts` | 87 | What is known of the variables of a function before any count: their types, what each is read from, the position of each parameter and the variables written in the program. |
| `params known` | 92 | The facts with the type and the position of each parameter entered. |
| `site entries` | 96 | The facts the first form of a body gives: the type of a variable it defines and where its value is read from. |
| `place entries` | 109 | The type and the origin of the place a statement binds. `Unread` binds no variable: a statement done for what it does (a count, an `Unpack`) has no fact, so the facts hold one entry for each variable, not one for each such statement. |
| `origin entries` | 115 | A counted value read from another is held through it; a word read is a copy, tied to nothing. |
| `given entries` | 128 | The parts an `Unpack` gives are values of their own after it, each with its holder: `source of` and `part block of` no longer find the value they were read from; the verifier still finds it, as they borrow from it before the `Unpack`. |
| `typed entry` | 153 | The entry that gives a place its type. |
| `entry known` | 156 | The facts with one entry added to them. |
| `is counted` | 164 | Whether a variable holds a counted value that is not written in the program. |
| `source of` | 184 | The value a variable is read from, and the block a part lies in: none for a part an `Unpack` gives, which holds its own value after it. |
| `part block of` | 189 | — |
| `counted type` | 167 | Whether a type that may be unknown is one whose values have holders. |
| `holding of` | 172 | How a variable holds its value, given how the function takes its parameters. |
| `root place` | 195 | The variable a variable is read from at the end of its chain: itself when it is read from none. |
| `with sources` | 201 | A variable and every variable it is read from: a value read from another keeps that one alive. |
| `uses of` | 208 | The places a list of atoms keeps alive: each variable and everything it is read from, added to a set. |
| `atom uses` | 211 | The places one atom keeps alive, added to a set. |
| type `Position` | 220 | It keeps the value (`Kept`: a value made of it, a function value, a join, the result), it gives it to parameter j of a function of the program, which keeps it or reads it as its mode says (`ByMode`), or it only reads it (a row of the registry, a part read, a test). |
| `rhs positions` | 222 | What a right side does with each atom it is given: keeps it, gives it to a parameter of a function of the program, or only reads it. |
| `loop renewed` | 278 | The variables whose blocks the outputs of a loop renew. |
| `sole renewed` | 281 | Those of them the build knows have one holder (`Renew Sole`): the ones the verifier of the holders checks (E422). |
| `renewed place` | 284 | The variable an output renews, when its holders pass the test given. |
| `end positions` | 293 | What the last operation of a path does with each atom it is given. |
| `numbered positions` | 305 | The atoms of a call to a function of the program, each paired with its parameter number. |
| `row positions` | 312 | An operand a row reuses is taken by its entry; the others, and the operands of the rest after its parameters, are read (16 R3). A lent operand is read by the code: the call makes the holder its entry takes. |
| `lent row` | 697 | One more holder for each place that keeps a value, but the one each moved value moves at. A row call given a value the code keeps lends it to its entry: the holder the entry takes is made where the entry is called, so a row done on the words gives nothing (`OperandLent`); the other holders added are made before the operation. |
| `lent takes` | 725 | — |
| `read only` | 319 | The atoms marked as only read. |
| `kept all` | 322 | The atoms marked as kept. |
| `position atom` | 325 | The atom of a pair of atom and position. |
| type `Modes` | 328 | By the number of each function, for each parameter: whether it is owned. |
| type `ModeFlow` | 339 | The parameters of the program are the nodes of a graph; an edge says "when the first is owned, so is the second", and the owned parameters are those its seeds reach. Seeds: a parameter the body gives away itself (returns it, puts it in a value, a function value or a join, gives it to a function value); every parameter of a function reached as a value, of a root, of a lambda; the parameter of a callee that a call in the last place gives a value the caller owns (R2). Edges: from a callee's parameter to the caller's parameter given to it itself (the caller then moves it), and from a caller's parameter to the callee's parameter a call in the last place gives it or a part of it (R2: nothing can let it go after that call). So the modes are one walk of the graph, each node and each edge once, whatever the order of the calls. |
| type `Started` | 342 | The first node of each function's parameters, and the next free node. |
| `modes of` | 346 | For each function of the program, whether each parameter is owned, found by one walk of a graph of parameters from the seeds that keep them. |
| `started` | 354 | The numbering of the parameters with function k added: its first node and the next free one. |
| `params count` | 357 | How many parameters the function of a number has, zero if there is none. |
| `modes at` | 362 | The modes of the parameters of a function, read from the set of owned parameter nodes. |
| `valued names` | 366 | The functions a body makes a function value of, and every lambda: each is reached as a value. |
| `value names` | 369 | The name a form makes a function value of, if it does. |
| `name key added` | 380 | The names table with a name put in the row of its key. |
| `name key has` | 383 | Whether a name is in the table of names. |
| `mode flow` | 386 | Adds to the flow the seeds and the edges that one function gives, every parameter being a seed when the function is reached as a value. |
| `site flow` | 397 | Adds to the flow what one form of a body does with its atoms: seeds for parameters it keeps, edges for those it gives to a function of the program. |
| `given flow` | 411 | A parameter given itself to a place that keeps it is a seed; given to a parameter of a function of the program, an edge from that parameter to it. |
| `part flow` | 428 | A counted part of a parameter that the body keeps (a made value, a function value, a join, the result) seeds the parameter (FR-COMP-047 point 7, E416): owned, it gives its parts up and the part moves with its one holder. A keeping place is the same before and after the holders are placed, so the verifier finds the same modes. |
| `last flow` | 437 | A call in the last place: its callee's parameter is owned when it is given a value the caller owns (R2), so an edge from the caller's parameter it is read from; and, given the parameter itself, the edge back as for any call. |
| `last edges` | 444 | Adds the edge from the caller's parameter that a value read from a parameter comes from, or a seed when there is none. |
| `direct param` | 449 | The position of a counted parameter given as it is, not a part of it. |
| `param node` | 455 | The node of parameter j of the function of a name, if the program has it. |
| `edge added` | 460 | The flow with an edge added. |
| `param owned` | 465 | Whether parameter j of a function is owned. A name the program does not have is reached as a value: it keeps everything. |
| `mode at` | 474 | The one reading of a mode: place j of the modes of a function (`modes of` gives every function of the program a mode for each of its parameters). A place past them is a call with more arguments than the function takes: `mode faults` says it, an internal error of the stage, so what is read here then builds nothing. |
| `mode faults` | 481 | Every place of a call of a function of the program for which the function has no mode. |
| `mode missing` | 484 | The fault of a call that gives a parameter the function called does not have. |
| `mode places` | 490 | The pairs of function name and parameter number that the calls of a body give a value to. |
| `modes here` | 495 | The places of one form whose mode it reads: the operands of its right side, those of a call that ends the body. |
| `by modes` | 505 | The pairs of function name and parameter number among a list of positions. |
| `mode of place` | 508 | The pair of function name and parameter number of a position, when it is one given to a function of the program. |
| `fn modes` | 514 | The modes of the parameters of the function of a name, none if there is none. |
| type `CountEnv` | 524 | One walk from the end of each path to its start gives the variables used after each point. A variable that is a holder and is not used after a point is let go there, unless the point gave it to a place that keeps it: that is its move. A value given to a place that keeps it while it is used after, or read from another, gets one more holder first. A `Jump` is followed by the code of its join, so the variables its join uses are used after it; `Join` code holds no loop, so one walk is exact. |
| `counted function` | 528 | — |
| `holder kind` | 537 | How a variable holds its value, in the environment of the function being counted. |
| `keeps value` | 540 | Whether a position keeps the value it is given, as a parameter of a function of the program does by its mode. |
| `counted body` | 557 | The body with its holders counted, with the set of places used from its start. |
| `counted let` | 567 | — |
| `counted end` | 584 | The last operation of a path: what it is given gets its holders first, then what dies here is let go, then it runs. A call of the runtime in the last place only reads what it is given, so a value it reads that dies there is let go after it: the call is made, its value bound, the value let go, and its result returned. (A function of the program called in the last place keeps what the caller owns, R2, and stays the last act.) |
| `end let go` | 593 | The last operation of a path with the values that die there let go; a call of the runtime has its value bound, the values let go, and the value returned. |
| `counted switch` | 600 | A choice: a holder used before it and not in an arm is let go first in that arm. |
| `counted case` | 608 | A case of a choice with its holders counted, and the places used from its start. |
| `other counted` | 613 | The default of a choice with its holders counted, with the places it uses, as a list of zero or one result. |
| `case live` | 619 | The places used by a counted case. |
| `body live` | 622 | The places used by a counted body. |
| `case dying` | 625 | A case with the values used before the choice but not in it let go at its start. |
| `other dying` | 628 | The default of a choice with the values used before the choice but not in it let go at its start, when there is a default. |
| `dying in` | 632 | The holders used before a choice that the arm does not use. |
| `counted join` | 637 | A join: its parameters are holders; one its code does not use is let go first there. What its code uses, but its parameters, is used after every jump to it. |
| `joined live` | 646 | The places used by the code of a join, taken for a jump to it. |
| `join label of` | 651 | The label of a row of the table of joins. |
| `kept vars` | 655 | The counted variables given to places that keep them, once for each place. |
| `kept var` | 658 | The variable given to a place that keeps it, when it is a holder or a borrower of a counted value. |
| `given moved` | 668 | The holders given to a place that keeps them and not used after: each moves at one of its places.; a set of places. Why a set: an operation of n places (a list of n values written out) asked each place in a list of the others, n squared for one statement (FINDINGS E475, the wide tree: the counts of a list of 2 000 and 4 000 pairs 210 and 785 ms). |
| `moved once` | 671 | Adds a holder to the moved ones when it is owned, not used after and not clashing; the set keeps each once. |
| `holders added` | 732 | One more holder for each place that keeps a value, but the one each moved value moves at. One walk of the places kept with the set of the moved ones still to meet: the first place of each moved value is passed over. |
| `holder once` | 736 | A place kept is one more holder, but the first time a value that moves is kept: it moves there, and leaves the set. |
| `without once` | 741 | The list without its first occurrence of a place. |
| `dies here` | 747 | Whether an owned value is not used after a point and is not moved there (a set). |
| `decs before` | 750 | The body with a count taken off each of the places before it. |
| `incs before` | 753 | The body with a count added to each of the places before it. |
| `parts taken` | 762 | Parts read from a value that cannot change, each given one more holder just before an operation, and the value let go just after it: when the operation reads nothing else of that value, the value gives its parts up before the operation in one step (`Unpack`). With one holder its block is free and the parts move out; with more, the parts get one more holder each and the value one less. |
| `inc run` | 770 | The variables given one more holder in a row, and what follows them. |
| `taken next` | 781 | Turns the holders added before an operation and the values let go after it into one step that unpacks a value, when the operation reads nothing else of it. |
| `taken where it ends` | 795 | The parts taken by the end of a body, a statement that is no `Let`: the values let go before it, given up as one step when nothing else reads them. |
| `dec run` | 801 | The values let go in a row at the start of a body, and what follows them. |
| `unpacked` | 815 | For each value let go after the operation whose parts got a holder before it, and that the operation reads nothing else of: one `Unpack`. What is left of the holders given and of the values let go stays as it was. |
| `unpack one` | 818 | For one value let go, the unpack of its parts when some got one more holder and the operation reads nothing else of it, with the shape of its block and the numbers of the parts it takes; otherwise it stays let go. |
| `one per part` | 847 | One place for each part: an `Unpack` gives a part one holder, so a second place of the same part keeps the holder it was given (an `Inc`). |
| `holders left` | 855 | The holders given that an `Unpack` does not stand for: each part it takes stands for one, and a place given two holders keeps the other. |
| `first removed` | 859 | A list with the first place equal to the one given left out. |
| `in block of` | 828 | Whether a place given a holder is a part of the block of the value let go. |
| `number of part` | 835 | The number of a part among the parts of its block: one, or none for a place that is no part of a block. |
| `shape of part` | 840 | The shape of the block a part lies in: one, or none for a place that is no part of a block. |
| `read apart` | 867 | An atom the operation reads is apart from the value: not read from it, or read from one of the parts it gives up. |
| `chain apart` | 871 | — |
| `reused` | 887 | A value let go whose number of parts is known (made here, a case of a choice on it, or taken apart as a constructor, whose shape says its parts) keeps its block when the operations that follow it, up to the next choice, join or end, make a constructor of that many parts: that value is made in it (`Reuse`). Else it is let go where it was, at its last use (FR-COMP-002 point 2): no block is kept past a point where no value can take it. The parts of a constructor are told by `arity`. |
| `size unpacked` | 916 | The number of parts of a value taken apart: known before, or the parts of the constructor its shape names (a value of a type of one constructor is taken apart with no choice before it). |
| `case known` | 924 | The sizes with the number of parts of a value, when a case tests its constructor. |
| `makes ahead` | 972 | The constructors of n parts the operations make up to the next choice, join or end. |
| `size of pair` | 983 | The size of a pair of place and size. |
| `pending of size` | 986 | The place waiting with the given size of block, if any. |
| `pending without` | 992 | The waiting places without one place. |
| `pending let go` | 995 | The body with the waiting values let go before it. |
| type `RunLet` | 999 | A part of a constructor or a tuple that cannot change is read right after the `Let` that binds its value, or at the start of its run of `Let` when the value comes from before the run. A read changes nothing, so the body computes the same; and the last use of the value then comes before the operations that take its parts, so `parts taken` finds each part given a holder and the value let go around one operation, and the value gives its parts up (`Unpack`): a list held in a field of a value of one holder grows in place. A run ends at the first statement that is no `Let`: a part read in an arm stays in it, where the shape of the value is known. |
| `reads first` | 1008 | — |
| `let run` | 1020 | The `Let` that open a body, and the statement that ends them. |
| `read source` | 1031 | The value a `Let` reads a part of that lies in its block, when it reads one. |
| `is part read` | 1038 | — |
| `read unbound` | 1044 | A read whose value is bound before the run. |
| `read placed` | 1047 | — |
| `reads of` | 1055 | The reads of parts of the value bound at q, in tiers: its own parts in their order, then the parts of those parts; each value is read for the last time before any of its parts is read. |
| `reads in tiers` | 1058 | — |
| `reads on` | 1063 | The reads of the parts of the value bound at q, in their order. |
| `run let of` | 1066 | The `Let` of a pair of a value and a read of its part. |
| `cancelled` | 1070 | — |
| `own function` | 1076 | The function with its parts read first, its holders counted, parts taken, blocks reused and the holders added and taken back at once removed. |
| type `Giving` | 1092 | A value with a holder of its own whose parts the run reads gives every counted part up in one `Unpack`, right after the last statement of the run that reads it or a value made holding it (a function value, a value made of it): each part takes there a place of its own (`Unpacked`) that holds the word of its first read, not read again (a part of a value that lives cannot change, 16 R9; reading it again wrote the same load twice), and every later read of a part reads that place. The parts are then values like any other, and the one rule of this stage (`counted body`) places their holders: a part taken once is moved, a part taken twice gets one more, a part read after it was taken keeps its holder to its last read, a part read by nothing is let go at once. Before the `Unpack` the parts are borrowed from the value, which is alive. Not given up: a value read after the run, one its last read gives away, one whose holding value is read after the run. A list in a field of a value of one holder then has one holder when it grows. One walk finds the last reads, one walk writes the run. `outside`: what the code after the body reads (the code of the joins it jumps to). The places given up take the same names on every path, since the facts of a place hold on every path. |
| type `PartRead` | 1096 | A read of a part in the run: its place, the number of the part, whether it holds a count, and the statement that reads it. |
| type `LastRead` | 1103 | The last read of a place in the run: its statement, and whether that read gives the value away. |
| `parts given` | 1112 | The body with the parts each statement gives up placed after it; `joins` holds, for each join around, the places its code reaches. What the code after the run reads (`reads past`) is read once for the run, not once for each of its lets (FINDINGS E476: the same error as `mark function`, a value of the run read again in the function given to `map`). |
| `held apart` | 1135 | A counted part of a value with a holder of its own, read into a place, where the code after the run reads both past its first step: the place takes a holder of its own at the read (`MayChange`), so the value may be given away whole by one step while the place is read by a later one; an end that reads both at once (a call in the last place) needs none. |
| `outlived` | 1140 | Whether such a read outlives its run: the place counted, the value owned, and both read after the run. |
| `reads past` | 1148 | What the code after a run reads past its first step: what follows a statement, the body of a join past its first step and the code of the join, each case of a choice; what the join reaches for a jump; nothing for a return, a call in the last place or a stop. |
| `given kids` | 1158 | The statements inside one: a join walks its code with the joins around, and the rest with the places its code reaches added (E419). |
| `places reached` | 1171 | The places a body reaches: those after its runs, and those of the joins it jumps to. |
| `label jumped` | 1174 | The labels a body jumps to. |
| `join reads` | 1186 | The places reached by the joins a body jumps to. |
| `named body` | 1191 | — |
| `holders noted` | 1198 | The values made in the run holding a value whose parts it reads, by that value: a statement that keeps the value at a place that does not give it away (a function value, a value made of it). |
| `holder noted` | 1201 | — |
| `last noted` | 1212 | The last statement of the run that reads each place, and whether a read there gives it away. |
| `last put` | 1215 | — |
| `place put` | 1228 | A place given a value, in place of the one it had. |
| `value order` | 1233 | Each value whose parts the run reads, with those reads, in the order of its first read: the value a part lies in comes before the part. |
| `value first` | 1238 | — |
| `value point` | 1252 | A value whose last read in the run keeps it gives every counted part up after that read. A value whose last read gives it away gives up, just before that read, the counted parts read there or later: each takes a holder of its own, so the value goes whole to the place that takes it, and no part read keeps it alive past it. |
| `holds own` | 1266 | Whether a value has a holder of its own where the run reads its parts: owned, or a part its value gave up, wherever its own parts were read. Why: a read of its parts before the point where it was given up reads a value still held by the value it lies in, borrowed; what decides is the place given, not the order of the reads (law 4: no order that decides). Why not "given up before the first read of its own parts", the rule before: `reads first` puts the reads in tiers for each value read from before the run, so the second part of a value is read after the parts of its first part, and that first part, given up after them, never gave its own parts up: the list in a record in the value of a combinator was copied at every round, the square (FINDINGS E483). |
| `holder point` | 1275 | The statement after which a value has a holder of its own: the point where the value it lies in gave it up, or 0 for a value owned from the start of the run. A part gives its own parts up no earlier than that point. |
| `given at` | 1284 | The value gives the parts held up after a statement: the point, and the place of each part given up there: that of the first read of each part. Why: the other reads of a part are renamed to the place of the first (`value given`); were they values of their own, a part read twice would be unpacked twice at the same place given, which the verifier of M refuses ("defined twice on one path", the first build of the rule of FINDINGS E483). |
| `outliving point` | 1291 | A value given away at a statement gives its parts up just before it, when that is no earlier than the point where it took its holder. |
| `part outlives` | 1297 | Whether a place of part j is read at statement `at` of the run or later, or after the run. |
| `read from` | 1300 | — |
| `later at` | 1305 | — |
| `last of` | 1310 | — |
| `given let` | 1319 | One statement of the run, its reads of parts given up before it renamed; then, for each value that gives parts up after it, each of those parts in a place of its own holding the word of its first read (`Use`), and the `Unpack`. The values of one point give up in the order of their first read, so a value comes before the parts it gives, and a part given up at the point where its value gives it unpacks the place it was given. |
| `part again` | 1343 | The place a part given up takes at the `Unpack`: the word of its first read when the value is owned or the read came after the value took its holder; else the part read again from the place given. Why: a first read made before borrowed through the value it lay in, which the counts may let go between its `Unpack` and that of the part (a fold over pairs read from a list: the pair is let go there, and the word of the list was read after it, FINDINGS E483); a part of a value that lives cannot change (16 R9), so the word read again is the same. Why not always read again: a read after the holder already holds the word, and a second load is work the program does not need. |
| `value given` | 1324 | — |
| `first of part` | 1349 | The place of the first read of the part a read reads. |
| `place named` | 1355 | A place, or the name it took. |
| `atom named` | 1360 | — |
| `read table` | 1371 | Every read of a part in the run, by the value it reads from, in their order: one walk of the run, so a value asks only the reads of its own parts. |
| `read noted` | 1374 | — |
| `listed put` | 1382 | A bucket of a table of lists by place with one more item put first in the list of x. |
| `listed at` | 1387 | — |
| `reads at` | 1392 | — |
| `first reads` | 1396 | The first read of each part of x, in their order. |
| `first kept` | 1399 | — |
| `block read` | 1405 | The value a part read reads from, and the shape of its block. |
| type `HeldState` | 1412 | On every path each holder is given away or let go exactly once, and no value is read after its last holder let it go: a leak or a double free is found at build time, at the function that has it. What a path holds is a number of holders for each variable; a jump gives its join the holders it has, and every jump to one join must give the same. A value marked `Sole` is no part of another value, no borrowed one, and got no holder on any path to it (16 R13): the variables given one more holder are kept for each path, and a join starts with those of all its jumps. |
| `owned faults` | 1421 | The faults of the holders of a function: values leaked or let go twice, read after let go, or marked sole when they are not. |
| `holder born` | 1427 | The counts with one holder for a variable that is an owner. |
| `holder made` | 1434 | A `Let` gives its place a holder when its right side makes a value: a part read borrows from its block, and a part an `Unpack` gives gets its holder there. |
| `held count` | 1441 | How many holders of a place the path holds, zero if none. |
| `holders set` | 1446 | The counts with a place given a number of holders. |
| `held walk` | 1451 | Walks a body counting the holders on each path and gathering the faults found. |
| `held arm` | 1470 | An arm of a choice starts from what the path held before it; what it finds is kept. |
| `sole checked` | 1475 | A `Reuse` or an `Unpack` marked `Sole` of a part, of a borrowed value, or of a value given one more holder on this path is a fault. |
| `sole fault` | 1502 | The state with the fault of a place marked sole that is a part of another value, borrowed, or given one more holder. |
| `upped by` | 1509 | The places given one more holder, with the place an increment is of added. |
| `joined upped` | 1513 | The places given one more holder on the jumps to a join, as they have been joined. |
| `upped label` | 1518 | The label of a row of the table of upped places. |
| `held given` | 1524 | The holders an operation gives away, the values it reads, then the holders it adds. |
| `held spot` | 1531 | The state after an operation takes one atom: a holder is given away when the position keeps it, else the value must be alive; faults are added otherwise. |
| `is alive` | 1543 | A value is alive when a holder of it is held, when the caller holds it (a borrowed parameter), or when the value it is read from is alive; a value read from a place that holds no count is a word, which no holder lets go (a truth value held as a counted member, ADR-0039). |
| `rhs gains` | 1552 | The holders an operation adds: one more for `Inc`, and the parts `Unpack` gives. |
| `held ended` | 1578 | The state with a fault for every value still held at the end of a path. |
| `held kept` | 1581 | The places that still have holders in the counts. |
| `row of counts` | 1584 | The counts of a row of the table. |
| `kept pair` | 1587 | The place of a pair of place and count when the count is not zero. |
| `held jumped` | 1593 | A jump: the first jump to a join tells what its code starts with; another must give the same. |
| `upped joined` | 1600 | The variables given one more holder on the paths of all the jumps to a join so far. |
| `join state of` | 1606 | The counts a join starts with, from the first jump to it, if there has been one. |
| `joined at` | 1611 | The label of a row of the table of join counts. |
| `same holders` | 1614 | Whether two counts hold the same number of holders for every place. |
| `holders apart` | 1617 | The places whose number of holders differs in two counts. |
| `consumes` | 550 | Whether a place may let its value go or change it while the operation runs: an entry that takes it, a function that owns its parameter. (A value made, a function value, a join keep theirs whole; `Unpack` reads the parts it names, then lets the value go.) |
| `clashing` | 677 | The values a place of the operation consumes (`consumes`) and another place reads. A set, as are the values read. Why a set: an operation of n places (a list of n values written out) asked each place in a list of the others, n squared for one statement (FINDINGS E475, the wide tree: the counts of a list of 2 000 and 4 000 pairs 210 and 785 ms). |
| `clash of` | 682 | A place consumed that another place reads joins the set. |
| `vars read` | 690 | The values an operation reads at the places that do not keep them, with the values a part read there is taken from: a part lives as long as its value. (a set) |

**Parts read first.** `reads first` puts each read of a part of a constructor or a tuple that cannot change right after the `Let` that binds its value, before `counted function` gives the holders. A read changes nothing. The last use of the value then comes before the operations that take its parts, so `parts taken` finds the part given one more holder and the value let go around one operation, and gives the parts up (`Unpack`): a list in a field of a value of one holder, or the first of a pair given back by a call, grows in place instead of being copied at each step. The lexer, the layout of the reader, the slots of stage 9 and the encoder each grew such a list once per token, statement or instruction; each step copied it, so the build was quadratic in the length of a function. Not chosen: a pass that moves the `Dec` of a value earlier (the part read after the operation still keeps the value alive); a rewrite of each such function to carry its list apart from the record (the same fault would come back in the next function written this way, law 4). A read inside an arm stays there: the run ends at a `Switch`, so a part is read only where the shape of its value is known. When the parts of one value go to several operations, or a part is read after another is taken, the value is let go only after the last of them, and a part it still holds has two holders when it grows. So `parts given` opens, before the holders are placed, a value of one holder whose parts the run reads, right after the last statement that reads it or a value made holding it (a function value that reads a field, say): the parts are read again there into places of their own, and one `Unpack` gives each counted part its own holder, and the parts are values like any other, so `counted body`, the one rule that places holders, moves a part taken once, gives one more to a part taken twice, keeps a part read after its taking to its last read, and lets a part read by nothing go at once. Two reads of one part are one value, the later reading the first. Not chosen: a second walk over the code already counted that moves the holders of the parts by hand (it was written, and each new shape of code broke it: two names of a part, a part read after it was taken, a part taken twice; law 3, one rule for holders).

**Parts of parts.** A part given up by its value has one holder from the `Unpack` on, so it is a value like the one it lay in: when the run reads its parts after that point, it gives them up in turn after its own last read (`holds own`: owned, or given up, wherever its own parts were read; `holder point`: no earlier than the point where it was given up; `GivenAt` keeps the place of each part given up with its statement). A read of its parts before that point reads a value still held, borrowed, so the order of the reads never decides (FINDINGS E483). For that point to come before its parts are read, `reads first` puts the reads in tiers (`reads in tiers`): the parts of a value, then the parts of those parts, so each value is read for the last time before any of its parts. A list in a record in a record then grows in place: the state of a fold of the reader (`Bounds` in the result `Out` of a combiner), or of a user program that writes the same shape (FINDINGS E469). Not chosen: the reads depth first with a second walk that opens a part after its own reads (its parts would already have been read, borrowed, from the value still alive, and a copy made at the growth, the fault itself); a rule for one depth (a record in a record in a record would copy again, law 4). Values are taken in the order of their first part read (`value order`), so the value a part lies in is decided before the part.

## `lib/middle/opt/holders.ridgun` (330 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `SoleEnv` | 27 | The two tables, by the number of each function: whether its results are new, and for each parameter whether every call gives it a value of one holder. |
| type `SoleSeen` | 32 | What one walk of a function finds: the body with each block reuse and each unpacking of a value of one holder marked `Sole`, whether every path gives a new value, and for each call of a function of the program, each parameter that keeps its value with whether that value has one holder. |
| `known owners` | 34 | The program with each reuse and unpacking of a value of one holder marked sole, found by two fixed points over the components of the graph of calls: functions whose results are new, and parameters every call gives a value of one holder. |
| `all fresh` | 43 | The table that starts every function with new results. |
| `all sole` | 47 | Every owned parameter, but those of a function reached as a value, a root or a lambda. |
| `sole row` | 52 | The modes of the parameters of a function, all cleared when the function is reached as a value, a root or a lambda. |
| `fresh count` | 58 | How many functions of a part of the graph still have new results. |
| `sole count` | 61 | How many parameters of a part of the graph are still given a value of one holder. |
| `fresh table of` | 67 | A function whose paths do not all give a new value leaves the table of new results. |
| `sole table of` | 74 | A call that gives a parameter a value of more than one holder takes it from the table. |
| `sole lost` | 79 | The table with a parameter cleared when a call gives it a value of more than one holder. |
| `row cleared` | 86 | The list of flags with the one at position j set to false. |
| `unasked` | 93 | The function with every reuse and unpacking of a value of one holder marked `Sole`. |
| `sole walked` | 98 | The walk of a function that marks sole reuses and unpackings, with whether every path gives a new value and the calls it makes. |
| `sole param` | 106 | Adds a parameter to the places of one holder when every call gives it such a value and the function owns it. |
| `sole walk` | 113 | One walk from the start of each path, with the variables of one holder on it. The code of a join starts with none: its jumps may hold different ones. |
| `sole cases` | 135 | The cases of a choice with their bodies replaced by the walked ones. |
| `sole other` | 140 | The walked default of a choice, if it has one. |
| `sole kept` | 148 | A holder added takes the variable out of those of one holder. |
| `sole before take` | 154 | The variables of one holder an operation finds when it takes a block: the block taken is the last use of its variable, so only the other places that take a holder count (E422). |
| `blocks taken` | 159 | The atoms whose blocks an operation takes: the value a reuse or an unpacking gives up, the tensors a loop renews. |
| `less once` | 185 | The atoms of a list, each atom of a second list taken out once. |
| `without first` | 188 | A list without the first atom equal to the one given. |
| `atom unheld` | 194 | The variables of one holder, less the variable of an atom. |
| `holder takers` | 203 | The atoms an operation gives a holder of: the places that take one (`rhs positions`) and those given one more (`added holders`). |
| `takes holder` | 206 | Whether a place takes a holder: a value kept, an entry that takes it, a parameter that owns it. |
| `added holders` | 216 | The atoms an operation gives one holder more: that of an `Inc`, and those given to an entry of the runtime, which may give back what it is given with one holder more (`value copied`, E422). |
| `out marked` | 279 | An output of a loop the build knows the holders of: a block renewed of one holder needs no test; a write in place into a tensor of one holder is apart from every tensor but itself. |
| `sole born` | 244 | A variable bound to a value made here, or to the new result of a function, has one holder; so has the block a value of one holder gave up. |
| `fresh name` | 271 | Whether the function of a name has new results. |
| `sole marked` | 288 | The right side with a reuse or unpacking of a value of one holder marked sole. |
| `sole calls` | 317 | For each parameter of a function of the program that keeps its value: whether it is given a variable of one holder. |
| `sole call fact` | 320 | The fact of one call position: its function, parameter and whether the atom given has one holder, when the function keeps that parameter. |
| `sole atom` | 328 | Whether an atom is a variable of one holder. |

## `lib/middle/opt/identities.ridgun` (587 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `InView` | 32 | What is known on a path: the value each variable was made by, the atom read in place of a variable, the constructor a choice found a variable to have, the value and position each part that cannot change was read from, the joins one jump reaches, with their parameters and code, the number of jumps to each label (counted once for each round, in one walk), and how each variable bound so far is held. |
| `simplified program` | 36 | The program with every function simplified. |
| `simplify function` | 39 | — |
| `param let` | 43 | A parameter of a join or a copy bound to the atom given for it. |
| `held given` | 47 | The view with how each of the variables is held. |
| `type of held` | 50 | — |
| `atom held` | 55 | How an atom is held: a variable as it was bound; a number a word; unit; any other constant a counted value. |
| `atom placed` | 65 | The rest with atom a read in place of q when the two are held alike; else q bound to it. |
| `atom known` | 71 | The atom read in place of an atom on this path. |
| `known values` | 78 | One walk from the start of each path: every identity that holds on the path is applied. |
| `known let` | 97 | — |
| `atoms given` | 242 | Each place read as the atom given for it from here on. |
| `part in view` | 256 | Part k of a value built in view by a constructor or as a tuple: the atom it was built with. |
| `part noted` | 248 | A part of a constructor read is in view by the value and the number it was read from. |
| `closure called` | 295 | A function value built in view and given every argument its function takes: a call of it, with what it took from around it first. |
| `takes all` | 301 | Whether the function of a name has exactly the given number of parameters. |
| `rebuilt from` | 311 | A value built by constructor s from parts 0 to n - 1 of one value, in order, all of them, that is known on this path to be built by s: that value. A part that can change was read with a holder of its own, so it is not a part in view and the value is a new one (FR-COMP-037). |
| `all parts of` | 319 | Whether the atoms are the parts 0, 1 and on of one value, in order. |
| `known switch` | 332 | A choice on a value whose constructor is known on this path, among cases that each test a constructor, is its arm; a case of another test (a truth value, a number) says nothing a constructor answers, so the choice stays. The cases of M cover every value, so the last case of a choice with nothing for the rest is that rest: it needs no test, and a choice left with one way out is that way. Each arm knows the constructor it tests. |
| `tests ctor` | 357 | — |
| `ways out` | 369 | A choice whose cases cover every value reduced: its last case is the rest when no default is given, and a choice with one way out is that way. |
| `ctor in view` | 376 | The constructor a variable is known to have on this path, if the atom is a variable with one. |
| `case chosen` | 380 | The body of the case that tests a given constructor, else the default. |
| `known case` | 387 | A case with its body simplified, knowing that the value tested has the constructor the case tests. |
| `opened code` | 392 | — |
| `once label` | 397 | — |
| `jump counts` | 401 | The number of jumps to each label of a body, in one walk. |
| `jump at` | 404 | The label a form jumps to, when it is a jump. |
| `jump counted` | 408 | The table of jump counts with one more jump to a label. |
| `jumps to` | 415 | How many jumps there are to a label. |
| `label of count` | 418 | The label of a pair of label and count. |
| `count of label` | 421 | The count of a pair of label and count. |
| `unused values` | 427 | One walk from the end of each path: a `Let` whose variable is read nowhere after it, and whose operation cannot act, is not made. |
| `reads below` | 432 | The body with each value nobody reads, made by an operation that cannot act, removed, and the places read from its start. |
| `read case` | 451 | A case with the values nobody reads removed, and the places it reads. |
| `other read` | 456 | The default of a choice with the values nobody reads removed, and the places it reads, when there is one. |
| `case of read` | 462 | The case of a pair of case and places. |
| `case reads` | 465 | The places of a pair of case and places. |
| `other of read` | 468 | The body of the first of the default results, if there is one. |
| `body reads` | 472 | The places of a pair of body and places. |
| `atoms read` | 475 | The places with the variables among the atoms added. |
| `atom read` | 478 | The places with the variable of an atom added, if it is one. |
| `cannot act`, `row cannot act` | 256 | An operation that makes a value and does nothing else: no call, no row of the registry that acts or may stop the run (its row says it, 16 R6), no write, no read that can stop the run. |
| `folded` | 183 | Row k given two whole numbers: when its row is carried out by an operation of words, the number that operation gives, as the program would compute it (16 R6). Only operands small enough that the result is a word, whatever they are, are folded: no fold can overflow, here or there. |
| `word folded` | 201 | — |
| `summable` | 225 | Two numbers whose sum and difference are words: each of at most 61 bits and a sign. |
| `multipliable` | 229 | Two numbers whose product is a word: each of at most 31 bits and a sign. |
| `within` | 232 | — |
| `half word` | 235 | — |
| `half product` | 238 | — |
| `cannot act` | 484 | An operation that makes a value and does nothing else: no call, no row of the registry that acts or may stop the run (its row says it, 16 R6), no write, no read that can stop the run. |
| `lanes cannot act` | 514 | A shape read is a value; a check of sizes may stop the run. An operation on lanes acts on nothing; one that reads a tensor may stop the run at a place outside it. |
| `changed places`, `site changed`, `rhs changed` | identities.ridgun | The variables a statement of the body may change or share: each it names otherwise than to read the elements, the lanes or the shape of a tensor, or to count it (`iv_changed`, computed once for each function a round of the identities walks). |
| `lanes made` | 530 | The lanes a group was made of, read back as the same lanes: row 0 of a tensor of one row that a `MadeLanes` made here of lanes held as those read., which no statement of the function changes or shares (`iv_changed`). |
| `asks nothing of the run` | 563 | A shape read is a value; a check of sizes may stop the run. |
| `row cannot act` | 584 | A row of the registry that neither acts nor may stop the run. |
| `numbers scalar` | 574 | A row of the registry that neither acts nor may stop the run. A row of the table of scalar operations on numbers each in a word gives a word and never stops (a division by zero gives 0, back/lir/expansion), whatever the row does on other operands. |
| `number held` | 579 | — |

## `lib/middle/opt/opening.ridgun` (176 lines)

| Function or type | Line | What it does |
|---|---|---|
| `open bound` | 25 | The forms a body may have and still be opened at its calls (16 OPT-001: a leaf, a tuple given back, the step of a list): the one number this pass reads. |
| type `Copy` | 30 | What a copy reads: the number of its site, the join its result goes to (none at a call in the last place), and the type of that result. |
| `site copied` | 119 | The body of a function as a copy at a site, each parameter bound to the atom of the call as the function holds it (the identities read the atom in its place when the two are held alike). |
| `copy bound` | 124 | — |
| type `OpenEnv` | 34 | What the walk of one function reads: the program with the callees opened so far, the functions that are in a cycle, and the set of features the function is written for when it is a version of a round (16 R18: `run chooses`). |
| `calls opened` | 36 | The program with each call of a small function in no cycle replaced by a copy of its body, callees first. |
| `cyclic parts` | 42 | A function is in a cycle when its component has more than one function or it calls itself. |
| `cyclic mark` | 47 | — |
| `opened in` | 52 | The walk of one function: each call that may be opened is replaced by a copy of its callee, and the program takes the new body. |
| `copies made` | 60 | One walk of a body: each call that may be opened becomes its copy; `n` numbers the sites. |
| `copies of cases` | 88 | The cases of a choice with the calls opened in each, with the numbering of sites carried through. |
| `copies of other` | 95 | The default of a choice with the calls opened in it, when there is one, with the numbering of sites carried through. |
| `may open` | 102 | The function of a name, when a call of it may be opened: in no cycle, not chosen by the run, small, and holding no variable of an element kind (`kinds left`, 16 R17). |
| `run chooses` | 112 | Whether the run chooses the code of a call: the callee has variants and, in a version of a round, its set holds one of them (the call then goes to it). In a version whose set holds none, the portable definition is the code, and it is opened as any function (16 R18). |
| `copied` | 128 | The body of a function as a copy at a site. |
| `copy place` | 143 | A place of the copy is under its site; a value nobody reads stays so. |
| `copy param` | 170 | A parameter of a function copied at a site: its place in the copy, with the same type. |
| `copy atom` | 174 | A variable reads its place in the copy. |

**Why a function for every element type gets a copy for each kind, and why so (16 R17; 03 §7; 06).** The kind of the elements of a tensor decides the code of every read and write, and 06 says no kind is tested at run time; but in a function written for every element type (`Tensor[V * n]`) the lowering knew no kind, and each read, write and tensor made took the entry of the runtime that reads the element by what the tensor is (`ElemCounted`, a tensor of such a function made as a list of lists). R17 keeps the one fact of a type M needs for this: the type of a tensor in M holds its kind (`TensorOf`), and a kind not known keeps the variable of the signature that stands for it (`ElemCounted (Some k)`). A call that gives a tensor of a known kind where the callee has a variable, or takes one back where the callee gives one, fixes that variable; it goes to the copy for (callee, kinds), made by the same `copy for` as the copies for function values (one for each pair, shared by every call), in which the kind is put on every type and element the variable stood for. The kinds are a table of fixed rows, so the copies are finite; a call inside the copy that handed the variable on now gives a known kind and is sent when the copy is walked, and `open calls` goes on until none is left. A function that still holds a variable is not opened (`kinds left`): the function it would be opened into may number its own variables alike, and a copy of that function for its kinds would then put a kind on a tensor that is not its own; its copies, which hold none, are opened. A function whose kind is still a variable at the end (reached only through a function value, or exported) keeps the forms for a kind not known, which are right. Not chosen: the kind as a number given beside the type (one fact in two homes, law 3; a copy for each constant has no bound of its own); a field of a function with the kind it gives (an element reads as an `Int`, so the function given to a map says nothing of the kind); the kind read from the tensor at run time in a loop (against 06 and FR-COMP-047 point 14). A value of type `V` alone stays a counted value in the copy, as 03 says nothing else of a type variable is kept: the runtime leaves a word that is no block alone when it counts holders.

## `lib/middle/opt/chosen.ridgun` (184 lines)

`versions` (16 R18; FR-COMP-034 point 4, FR-COMP-031 point 8): the variants a target runs, and the copies of a round that calls an operation, one for each set of features the target chooses among.

| Function or type | Line | What it does |
|---|---|---|
| `variants run` | 28 | The program with only the variants its target may run: those of its processor (FR-COMP-034 points 4, 6 and 8). A variant of several groups is called by no function: a turn of that many rows opens it (`wide turns`, 16 R18). A target with no processor keeps none, so each operation is its portable definition, opened as any function. |
| `run here` | 31 | Whether the run of the target may take a function: a variant only on its processor, of any width; any other function, yes. |
| `versions given` | 38 | Each function of the program as `versions at` gives it, then each copy of an operation for a set that a version calls and the program has not (`copies wanted`); the copies are added after the rest. |
| `versions at` | 44 | A version (its name holds its set) sends its calls of operations by its set; a round that calls an operation gets its copies, its sets read from the program before the pass, so no order of the functions decides what a round gets (law 4; FINDINGS E523). |
| `sets reached` | 57 | The sets a round chooses among, in the order its choice tries them: the needs of each variant of each operation it reaches (`operations reached`, in the order reached and of the variants, FR-COMP-034 point 4), then those of each level of the target, widest first, then none; a set kept only when none before it is within it (`sets chosen`). A function that is no round, or reaches no operation with variants, has none. |
| `operations reached` | 66 | The operations a loop reaches (16 R18): each operation it calls, and each operation called in an operation so reached, in its portable definition or in any variant; each once, in the order reached. Through operations only: a function that is no operation is not looked into, as R18 says. |
| `is operation` | 73 | Whether a name is the portable definition or a variant of an `arch` function (`mfn_operation`). |
| `named fn` | 77 | The function of a name, when the program has it. |
| `reaches choice` | 83 | Whether an operation reaches one the run chooses among variants. |
| `variant sets` | 86 | The needs of each variant of an operation, in their order. |
| `sets chosen` | 89 | Each set kept once, and only when no set kept before it is within it: the choice takes the first set held, so a set that holds an earlier one is never taken and no copy is made for it (law 7). |
| `masks within` | 96 | Whether every mask of one set is held by another. |
| `round versions` | 101 | A round with its sets: as it is with one set or none; else a copy for each set added to the program, and the round the choice of them. |
| `version copy` | 108 | The copy of a round for set fs: named `VersionOf` the round and the set; its calls of itself calls of the copy; each call of an operation sent by the set (`operation for`). |
| `operations sent` | 114 | Each call of an operation a call of what the set runs for it (`operation for`). |
| `operation for` | 128 | What a set runs for a call of an operation: a call of a copy for a set, that copy (one copy for each pair of operation and set: a copy whose set holds no variant of an operation it calls still reaches that operation's choice, and was copied again each round of `open calls`, FINDINGS E516); else its first variant the set holds; and when that operation reaches one the run chooses among, the copy of it for the set, in which those are known in turn (16 R18). |
| `run may choose` | 137 | Whether the start chooses for operation m reached from p: a variant of it is called there, or a choice of the start reaches it (a portable definition in a version is the copy for the set of that version, `VersionOf`). |
| `copy for set` | 140 | Whether a name is that of a copy for a set (`VersionOf`). |
| `copies wanted` | 147 | The copies of operations for a set the program calls and does not have, each made with its calls sent by its set; a copy may call others, made in turn. One copy for each pair (operation, set), so a copy is named by its set, never by its place in one round's choice. |
| `wanted in` | 158 | The copies a body calls that the program does not have. |
| `version missing` | 161 | — |
| `sets tried` | 170 | The choice of the copies: set j and those after it, each but the last tried on the words of features, the copy of the first held called with the round's parameters; the last set, of none, taken with no test. A set not held goes on at the label of the next (`ArmOf 0 (j + 1)`: the arms of this choice). |
| `masks tried` | 176 | Each mask of set j tried in turn by `FeaturesHeld` (whether the word of the mask the start found has all its bits, read in the record of the thread: one load, a mask, a compare, no call; R9: a word that never changes), the copy called when all hold, the next set tried when one does not. |
| `version called` | 183 | The tail call of the copy of a set with the parameters of the round. |

**Why a round that calls an operation is copied for each set of features, and why so (16 R18; FR-COMP-034 point 4, FR-COMP-031 point 8, FR-COMP-047 point 6).** A call of an operation through the choice the start made is one load and a jump the processor cannot see through: in a round it stays a call each turn, its group goes through memory, and nothing of the variant joins the code around it. The design puts the choice before the round instead, once for each run of it: the round is copied for each set of features its target can run it with, and in each copy every operation is its variant for that set, a direct call that `inline` opens. The sets are those of the variants the round reaches and of the levels, never their product, so the copies grow with the variants, not with their combinations; two operations whose sets do not hold one another are not given (16 R18 says so): the copy for the set of a variant of one runs the other by the first of its variants that set holds, else by its definition. A copy keeps its set in its name (`VersionOf m j fs`), so a call of an operation that an opening brings into it later is sent by the same set (`versions at`), and the back end writes the copy for the widest level the set holds, with the features of the instructions opened in it (llvm `version features`), and no versions of its own. The variants a target never runs are left out at the start of stage 8 (`variants run`): no rewrite reads them, a target with no processor has only portable definitions, and the writer of LLVM no longer chooses them out (law 3: one home for which variants run). The choice reads the words of features the start found through the entry `cpu_holds`, one test for each word of a set; M has no atom for those words, and a call of an entry is the form M has for asking the runtime. The tests of one set go on to the next at a label, so the choice is as long as the sets and their words, never their product. Not chosen: a choice in each turn (the call through the start's choice, which this replaces); one copy for each level times each variant (a product, which 16 R18 refuses); the levels left to the writer of LLVM for these rounds (a version written for a set needs the level its variant needs, which only the set says). A call of an operation whose set holds none of its variants is the portable definition: `run chooses` lets `inline` open it in the copy; when it is larger than the bound of opening it stays a call through the start's choice, which then takes the portable definition, since every set of a variant is tried before (with one operation in the round; with two, see above).

**Why the sets of a round are read from the program before `versions given` (law 4; FINDINGS E523).** The pass walks the functions in their order and replaces each round by its choice of versions. Read from the program it is building, a round that reaches an operation only through another round reached that operation through a choice already written, and got no versions; which rounds got them hung on the order of the functions. Read from the program before the pass, every round sees what it reaches.

**Why reaching goes through operations, and a copy is named by its set (16 R18; FINDINGS E516).** R18 says a loop reaches an operation when its call stands in what the loop repeats, "or in an operation so reached", and that an operation called inside one is the variant "from the F of the version it stands in". So the sets of a round are found through every operation it reaches, in its portable definition and in each variant (`operations reached`), and in the version for F a call of an operation that reaches a choice is the copy of its variant for F (`operation for`, `copies wanted`), in which the operations it calls are known in turn. The copy is that of R7 and R17, one for each pair (function, F): two rounds that reach one operation under one set share its copy, so the key of a copy is its set (`VersionOf m fs`), not its place in the choice of one round, which would make two copies for one pair (the never of `versions`). Not chosen: a copy only of the operations `inline` may open (the page of AES reaches `aes round` through two operations too large to open, so its versions chose at each block, measured: 5 044 ns a page); following ordinary functions too (R18 names operations only, and a function that is no operation is the `Call` of 06 through the choice). A set that holds a set before it is never taken, since the choice takes the first set held, so no copy is made for it (law 7, `sets chosen`); where the sets as data do not show it, the copy stays. The choice reads each word in the record of the thread, where the start keeps the three words of features (common/repr `record features offset`): a word that never changes (R9), so the layout writes a `Fixed` load, a mask and a compare that `read once` (R14) may move, and no entry is called (the entry `cpu_holds` is gone).

## `lib/middle/opt/turns.ridgun` (884 lines)

`wide turns` (16 R18; FR-COMP-034 point 6, AC-12): a round of a version over rows takes g rows a turn while g or more are left, then one row a turn.

| Function or type | Line | What it does |
|---|---|---|
| `RowValue` | 33 | A value of a turn for its rows: one atom, the same in every row (with the lanes it holds, if any); one word for each row; or one value of lanes holding the lanes of every row side by side, n lanes of the element each (the vector values of M, 06). |
| `RowStep` | 37 | What a parameter of a round is from one row to the next: the same, or a number an add or a take away moves by one. |
| `LineKind` | 42 | How a statement is written in a turn: for each row, or once when its operands are the same in every row; as the call of an operation; or not at all, so the round keeps one row a turn. |
| `TurnLine` | 45 | A statement: its place, type and right side. |
| `RoundParts` | 49 | A round as a turn reads it: the statements before its test, the test and its cases, the statements of the arm that goes on before its call of the round. |
| `Widening` | 54 | What a turn is written from (the program, the processor of the target, the set of the version, the rows of a turn) and what it has written (the next free site, the value of each place for the rows, the parts of lanes cut out for one row, the statements). |
| `wide turns` | 58 | Each round of a version written as a turn of several rows when it is one (`turn of`). |
| `turn of` | 63 | A function whose name holds a set, that is no round of one row and has none yet, as a turn of g rows (`rows of turn`) when it is one; any other function as it is. |
| `row round name` | 68 | Whether a name is that of a round of one row (`RowOf`). |
| `turn kept` | 74 | The round written as a turn in place of the version, and its round of one row added. |
| `one row round` | 80 | The round of one row a turn: the body of the version as it was, its calls of itself calls of it (`calls sent`). |
| `rows of turn` | 86 | The rows of a turn of a body written for a set: the largest `by` among the variants within the set of the operations it reaches (`operations reached`); one where none says `by`. |
| `widest within` | 89 | The largest `by` of the variants of one operation within a set. |
| `wide variant` | 93 | The variant `by g` of the operation a call runs, within the set, when it has one. |
| `operation named` | 99 | The operation a call runs one of: the portable definition a variant, or a copy for a set, is of. |
| `round widened` | 109 | The turn, when g is above one and the body is statements, then a switch of which one arm is statements ending in the call of the round and no other arm calls it. |
| `lines before` | 121 | The statements a body starts with, in order, and the rest. |
| `arm going` | 127 | The one arm that calls the round; none when no arm, or more than one, does. |
| `calls round` | 132 | Whether a body calls the round. |
| `turn tried` | 138 | The turn when each parameter is the same or a number moved by one (no group goes round, FR-COMP-034 point 6), the rows left are a count (`count left`) and the tensors written are written apart. |
| `RowsLeft` | 200 | What the rows left are: `left_from` take away `left_less`, g or more left when that is g less `left_slack` or more; the place of the test names the statements of the test of the turn; how the number's row and the comparison take their operands. |
| `count left` | 202 | The rows left, when the test of the round compares a number that moves by one with a value that stays and the arm that calls round is taken while it holds. |
| `arm taken when` | 215 | The truth the arm that calls round is taken on: the test of its case, or the other truth when it is the arm no case names. |
| `case truth` | 221 | — |
| `truth turned` | 226 | — |
| `order held` | 232 | The comparison that holds while the arm that calls round is taken: the one tested, or its denial. |
| `order denied` | 237 | — |
| `order swapped` | 247 | The comparison with its operands the other way round. |
| `left of order` | 256 | The rows left of a comparison of a number that moves and a value that stays, on either side. |
| `number moved` | 264 | Whether an atom is a parameter that moves by one: up when its row adds; how that row takes its operands. |
| `step of param` | 269 | — |
| `stays at entry` | 275 | A value the round has when it starts and never changes: a constant, or a parameter that stays. |
| `left by order` | 282 | n − q for a number going up while below n (one more at or below, as many for `!=`); q − n going down. |
| `RowKnown` | 297 | What the build knows of a value in a turn, as a value the round has when it starts: an atom, an ask of the shape of such a tensor, or a number of the rows plus a constant (row j has q + o + d j). |
| `Guard` | 301 | A condition the test of a turn asks: the places of its rows inside a size, a count at or above a number. |
| `TurnKnown` | 305 | What is known along the statements of a turn: the value and type of each place, the conditions asked, the operations walked through. |
| `known started` | 307 | What is known when the round starts: each parameter that stays an atom, each number its own count. |
| `param known` | 310 | — |
| `step sign` | 318 | — |
| `fact of` | 323 | What is known of an atom: its place's, or a constant. |
| `constant known` | 330 | — |
| `known at start` | 336 | Whether a known value can be had when the round starts: an atom or an ask of a shape. |
| `index known` | 343 | — |
| `lines known` | 350 | The statements of a turn in order, each with whether it can stop given what is known; the conditions of the test of the turn gathered. |
| `line known` | 354 | — |
| `place learned` | 358 | — |
| `value learned` | 361 | What a statement gives that is known: an atom used, an ask of a shape, a number moved by a constant. |
| `shape known` | 368 | — |
| `moved known` | 374 | — |
| `stop known` | 384 | Whether a step can stop given what is known: a row that stops, a read or write at places not known, a look up in a table of no known count, a check of sizes, an operation whose body has such a step. A step whose places are known adds its conditions to the test of the turn instead. |
| `row stops` | 399 | A row stops when the registry says it may, but for an operation of the table of scalars giving a word, which never stops. |
| `word given` | 405 | — |
| `axes known` | 411 | A read or write at places: each place at an axis known, asked inside the size of that axis. |
| `axis known` | 416 | — |
| `size known` | 423 | — |
| `table known` | 428 | A look up of a group of whole numbers with no sign: the count of the table asked to hold every value of a lane. |
| `values held` | 435 | How many values a lane of such a group holds (256 for a byte). |
| `byte values` | 442 | — |
| `call known` | 449 | An operation: the body the turn runs for it (its variant `by g`, else its first definition), walked with each parameter known as its argument. |
| `body known` | 455 | — |
| `argument known` | 464 | — |
| `turn written` | 474 | The turn: the statements of the rows, each number moved by g and the round called again, the test of the turn before it. |
| `turn rows` | 488 | The statements up to the last that can stop row after row, the rest for the g rows at once; none when a statement acts. |
| `last stop` | 494 | — |
| `stop index` | 497 | — |
| `rows kept` | 504 | Statements row after row: row j's in their order, then row j + 1's; then the value of each for the rows. |
| `row kept` | 509 | — |
| `rows so far` | 514 | — |
| `rows valued` | 521 | — |
| `TurnAsk` | 529 | A test of the turn: the statements it needs and the truth it asks. |
| `TurnRows` | 533 | The rows of the registry the test is written with (`row carrying`), and how they take their operands. |
| `turn asked` | 539 | The round: g or more left, then each condition in the order the statements asked them, each leading on when it holds and to the round of one row when it does not. |
| `count ask` | 548 | — |
| `guard asks` | 554 | — |
| `index lines` | 565 | The lowest and the highest place of the rows of the turn: a number's first row and its row g − 1, the lower first. |
| `least end` | 574 | — |
| `most end` | 579 | — |
| `index low` | 584 | — |
| `index high` | 589 | — |
| `count lines` | 595 | — |
| `count atom` | 600 | — |
| `row step` | 149 | What a parameter is from one row to the next, by what the call of the round gives it: itself, or an add or a take away of it and one. |
| `word number` | 159 | Whether a type is a word of an `Int`. |
| `counter step` | 164 | A number moved by one: an add or a take away (`row moves`) of the parameter and one. |
| `row moves` | 170 | Whether a row adds or takes away (`row scalar`), so that it moves a number by g as it moves it by one. |
| `writes apart` | 178 | Whether each tensor written in the turn is written by one statement and read by no other but for its shape, so the statements may run row after row each, one after the other. |
| `tensor of write` | 181 | The tensor a write of an element or of lanes writes. |
| `reads tensor` | 187 | Whether a statement reads a tensor, its shape aside. |
| `lines body` | 606 | Statements in order before a body. |
| `rows started` | 611 | The value of each parameter for the rows: itself when it stays; the number of row j, the parameter moved by j, when it moves. |
| `counter rows` | 617 | The numbers of one parameter for the rows. |
| `counters advanced` | 627 | Each number moved by g, after the statements of the rows. |
| `counter advanced` | 632 | One number moved by g. |
| `turn arguments` | 639 | The arguments of the call of the round after a turn: a parameter that stays, itself; a number, itself moved by g. |
| `argument moved` | 642 | One argument of that call. |
| `line widened` | 649 | A statement written for the rows, while the turn holds. |
| `line in turn` | 657 | A statement whose operands are the same in every row written once; the call of an operation opened (`call in turn`); any other one statement on the lanes of the rows side by side when it has a form for them (`many rows`), else one for each row. |
| `line kind` | 666 | How a statement is written in a turn: one that changes nothing, for each row (or once). |
| `acting kind` | 673 | A statement that may act: the call of an operation; one that may only stop the run (a row that does not act, a read, a check of sizes) or writes a tensor, for each row; any other keeps one row a turn. |
| `row acts` | 685 | Whether a row of the registry acts. |
| `in every row` | 690 | Whether a value is one atom for every row. |
| `value of` | 696 | The value of an atom for the rows: of its place, as the turn wrote it; a constant, the same in every row. |
| `lanes shape` | 703 | The element and the lanes of a type of lanes. |
| `line put` | 709 | The turn with a statement written last at a new place, under the next site. |
| `line at` | 712 | The turn with a statement written last at the place given. |
| `newest place` | 716 | The place of the statement `line put` wrote last. |
| `once written` | 720 | A statement once, its operands the same in every row. |
| `atom at row` | 727 | The atom of a value at row j: the atom of every row, the word of the row, or the lanes of the row cut out (`slice cut`). |
| `slice cut` | 734 | The lanes of row j of a value of the rows side by side, picked out once (`LanesOf` the value and j). |
| `each row written` | 741 | A statement for each row, its operands at that row; then the value of the rows (`row value`). |
| `one row written` | 747 | The statement for row j. |
| `row value` | 754 | The value of the rows a statement wrote one each: their lanes joined side by side (`rows joined`); for a statement that gives nothing, the first; else their words. |
| `rows joined` | 764 | Values of lanes joined two by two, each pair one pick of two groups, until one value holds them all; one left over goes on to the next pairs. |
| `pair joined` | 773 | One pick of two groups. |
| `pair lanes` | 776 | The lanes of a pair. |
| `many rows` | 786 | A lane operation with a form for the rows side by side as one operation (`wide written`); a tensor, a counted value or a block for each row: none; anything else for each row. |
| `wide form` | 794 | Whether a lane operation on the rows side by side is one operation on all their lanes: done at each lane alone (the table of scalars, a cut, a look up in a tensor the same in every row), the bytes of a group read as other lanes, or an instruction with a form for g groups at once (`cpu form`) whose words are the same in every row. A read, a write, a pick and lanes given are done for each row. |
| `words alike` | 806 | Whether a value is no word of each row. |
| `cpu form` | 812 | Whether the processor of the target has instruction k for g times the bytes of a row (`instruction at`). |
| `wide written` | 821 | A lane operation once on the lanes of every row: lanes the same in every row repeated, a word of each row spread over the lanes of its row (`operand widened`). |
| `operand widened` | 830 | An operand made lanes of the rows: lanes repeated, or words spread. |
| `operand atom` | 836 | The atom of an operand of the wide operation. |
| `lanes repeated` | 843 | The lanes of a group, g times. |
| `atom copies` | 848 | An atom n times. |
| `call in turn` | 859 | The call of an operation: its variant `by g` opened for the rows (`body opened`) when the set holds one, the round keeping one row when that cannot be; else the operation the call runs opened for the rows, so that the operations it calls are known in turn, or called for each row when its body cannot be. |
| `rows or opened` | 867 | The operation opened, or the call for each row. |
| `body opened` | 877 | An operation opened for the rows: its body, its calls sent by the set (`operations sent`), written with each parameter the value of its argument; the place of the call the value it gives. None when the body is not statements that give a value, writes a tensor, or has a statement with no form for the rows. |

**Why a turn is written so, and why not otherwise (16 R18; FR-COMP-034 point 6, AC-12; FINDINGS E500).** The design says what a turn is: g rows a turn while g or more are left, then one row a turn; g the largest `by` among the variants the version takes; only when no group goes round and each number stays or goes up by one; its body by four lines (a group that stays is that group for every row, a number that goes up is the g numbers, a table row read or written at the row is the g rows side by side, an operation with no `by g` variant is its one-row variant once per row). How it is built, each where the design leaves it to the build:
- **Where.** After `versions` in `open calls`: the version knows its set, and the calls of operations are still calls, so the turn sees which operation each one is. After the calls are opened it could not tell an opened variant from any other code. A round is written once: it then has its round of one row, and `turn of` passes it by.
- **The test of a turn.** One test before each turn (the design session's ruling, 2026-12-20): g or more rows left, and each condition the build does not know inside the round. The rows left are a count because a turn is made only where the test of the round compares a number that moves by one with a value that stays (`count left`): going up while below n the rows left are n − q, one more when the comparison holds at n, as many for `!=`; going down, q − n. A round whose test is no such comparison keeps one row a turn. The difference is taken away, so a difference past the largest Int gives a negative count and the round takes one row (slower, never wrong). The conditions: a read or a write at places the build knows as values the round has when it starts (a number of the rows plus a constant, a constant, a parameter that stays) asks the lowest and the highest place of the rows of the turn at or above 0 and below the size of its axis (`Shape`, read once before the round by R14); a look up of bytes asks the count of its table to hold every byte (256 for a byte). When a condition fails, the round of one row from the row it is at runs, and stops where one row a turn stops, with the same line. In the turn those steps are known to pass; they stay the checked steps of M (the back end folds a check that holds). Not taken: g tests chained in each turn, the statements before the test written for every row (the count makes both unnecessary); a form of M that asks a condition apart from its step, or does a step without its check (seven places where a wrong order reads past a block with no stop, law 5).
- **Statement after statement, and row after row.** A step that can stop given what is known (a row that stops; a read or a write at a place the data of the row gives; a look up in a table of no known count; an operation whose body has such a step) is done row after row: every statement up to the last such step runs for row j, in order, then for row j + 1 (`rows kept`), so the run stops at the step and row one row a turn stops at, with what it wrote before. The statements after it cannot stop and run each for all rows at once, then the next (`line widened`). That is what one row a turn would leave when the rows touch nothing in common: a tensor written is written by one statement and read by no other but for its shape (`writes apart`), so a statement of row j done after one of row j + 1 reads and writes what it would have. A word operation never stops (a division by zero gives 0, back/lir/expansion), whatever its row of the registry says for texts and tensors (`row stops`). Not taken: the statements of every row before any stop (a later row's stop reported before an earlier row's, FR-COMP-034 point 7: a program may not report two different faults on two processors).
- **The values of the rows.** A value the same in every row is one value, written once (a statement whose operands are all such, read or computed, is written once: the group of the key read at row 0 of a table that stays). A number of each row is g words, not one vector value: each use of it (the test, a row read or written, the one-row variant) takes a word, and M has no operation that takes a word out of lanes. Lanes of each row are one value of g times the lanes, the lanes of row j at lanes j·n to (j + 1)·n: the vector values of M (06).
- **Lane operations.** An operation done at each lane alone (the scalar table, a cut, a look up with a tensor the same in every row) and a read of the bytes of a group as other lanes are one operation on all the lanes: a group the same in every row is repeated, a word of each row spread over the lanes of its row. An instruction is one when the processor has a form for g groups at once (`instruction at`: VAES does four AES blocks in one instruction of 512 bits); else it is done for each row, on the lanes of the row picked out, and the results joined. A read and a write of a row are done for each row: a read of lanes reads a row of as many elements as its lanes, so four rows are four reads, joined two by two by picks.
- **Operations.** A call of an operation opens its variant `by g` within the set for the rows: the variant keeps the body written for one group (its needs are those of its instructions on g groups), and opening it for g rows is R18's second line. When the set holds no such variant, the operation the call runs is opened for the rows by the same lines, so the operations it calls are known in turn (an AES block calls its rounds, which have the `by 4` variant); when its body cannot be, it is called once for each row, the fourth line.
- **Not taken.** Four rows where no variant says `by` (the line before R18): g comes from the variants alone. A start and a step for the row (a loop of indices): the row is a parameter of the round, and the numbers are moved by g as they were moved by one.

## `lib/middle/opt/rounds.ridgun` (544 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `ParamRole` | 27 | What each self call gives a parameter: the parameter itself, a value of it and constants alone, or a value the body makes. |
| `fused program` | 29 | The program with each function that calls itself only in the last place split into an entry and a round when that gains, the others unchanged. |
| `recursion shape` | 33 | For each parameter, its role in the self calls of the function. |
| `role at` | 39 | What every self call gives parameter i of a function: itself, a value of it and constants, or a value the body makes. |
| `counted from` | 50 | A value of q and constants alone: q, a part of it, or, for a word, an operation whose operands are such values or constants. An operation on a counted value gives a new value (every result of the runtime is new): a state. |
| `is constant` | 64 | Whether an atom is a constant of the program, not a variable. |
| `self calls` | 74 | The arguments of every call a function makes of itself. |
| `self call at` | 77 | The arguments of a call a form makes of the function itself, in the last place or not. |
| `only tail` | 90 | Whether every self call is the last act, and no value of the function itself is made in it. |
| `not last self` | 93 | The mark of a form that calls the function itself not in the last place or makes a function value of it. |
| `entry and round` | 107 | The function, or its entry and its round when every self call is last and a state is counted or a part can be read once; the round carries as lanes the groups it reads so (`lanes carried`). |
| `lanes carried`, `hand env`, `group param`, `carried if`, `group kind`, `whole read kind`, `going read`, `tensor read`, `param laned`, `whole reads laned`, `lanes named`, `tensor where read`, `code reads` | rounds.ridgun | A parameter of a round that the round reads as the whole lanes of one group crosses the round as those lanes (`LanesIn`) when every call of the round hands it a tensor the body made of lanes of that group and shares with nothing else, and no path that goes on to a call of the round reads it as a tensor; its reads of whole lanes are the lanes; a path that leaves the round makes the tensor where it first reads it, before a join whose code reads it. |
| `handed to round`, `calls handed`, `group let`, `lanes read before`, `group atom`, `lanes at hand`, `made lanes`, `changed besides round`, `statement changed besides`, `unread made dropped` | rounds.ridgun | The calls of the round in the entry and in the round hand each group carried as the lanes its tensor was made of (else read from it, at `Handed Returned j`), when no statement other than a call of the round changes or shares that tensor; a tensor made of lanes that nothing reads then is not made. |
| `paired roles` | 114 | The roles of the parameters of a function, each with its parameter. |
| `state counted` | 118 | Whether a parameter is a state each round makes anew and is held as a counted value. |
| `same places` | 122 | The places of the parameters that every self call gives back unchanged. |
| `same place` | 125 | The place of a parameter whose role is the same, as a list of zero or one place. |
| `read once` | 131 | The parts read at the start of the body, before any choice, from parameters that stay the same or from parts read so: each round reads the same word, which cannot change. |
| `entry of` | 143 | The entry: the body, whose self calls go to the round with the parts read once. |
| `round of` | 147 | The round: the parts read once are parameters, and its self calls go to itself. |
| `without reads` | 150 | The body without the lets at its start that read the parts moved to the entry. |
| `calls sent` | 162 | Every self call of n sent to `to`, with the parts read once after its arguments. |
| type `RoundCost` | 378 | For a function that calls itself, what a round pays beyond its own work, each with its place: the self call is not the last act; a call of a function that was not opened; an application of a function not known; a block reserved (a value made that took no block); a holder asked at run time. An empty list is "one loop". The driver prints it; no stage does. |
| `round costs` | 374 | For each function that calls itself, what a round pays beyond its own work. |
| `told costs` | 381 | What `ridgunc steps` tells: each function of the file that calls itself, with what a round pays in the program of the build when the build reaches it, else in the program of every function of the file (E427). |
| `built costs` | 386 | The costs of a function in the program of the build, or those given when the build does not reach it. |
| `first costs` | 389 | The costs of the first line found, or those given. |
| `costs of a round` | 393 | What a round of a function pays, gathered from every form of its body. |
| type `RoundPaid` | 382 | What the paths of a body pay: whether one reaches a call of the function itself, and what the statements on such paths pay. |
| `round paid` | 397 | The walk of a body: a statement pays when its path goes on to a call of the function itself; an arm that ends otherwise is the last round and pays once; a jump reaches the call when the code of its join does (E423). |
| `join reaching` | 411 | The joins whose code reaches the call, with one more when its code does. |
| `let paid` | 418 | A statement with the path after it: paid when it is the self call or the path reaches one. |
| `paid arms` | 423 | The arms of a choice: reached when one of them is, with the costs of those that are. |
| `is self` | 426 | A name of the function or of its round. |
| `self called` | 429 | Whether a right side calls the function itself. |
| `rhs paid` | 468 | What one statement pays, by its right side: a self call not last, a call of another function, an application, a block made, a holder asked. |
| `round line` | 510 | One line for a function that calls itself: "one loop", or what each round pays and what to change. |
| `step line` | 517 | One line of `ridgunc steps`: `name: taken`, or `name: not taken: ` and the first reason, the name as written (FR-COMP-036 point 8, E409). |
| `name as written` | 522 | The name of a function of M as the program writes it: a row by its words, a round by its function. |
| `cost text` | 537 | The sentence that says one cost of a round and what to change. |
| `applied value` | 456 | A function value applied: the place that holds it. |

## `lib/middle/opt/specialising.ridgun` (567 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `ParamUse` | 32 | How a variable is read: as the function of an application, as the argument of a slot (a parameter of a function, called or built as a value), or otherwise. |
| type `Slots` | 35 | For each function, by its number, whether each parameter is a slot that may be copied for. |
| type `CopyAsk` | 38 | A copy asked for: the function, and what the call fixes of it (`CopyFixes`): a function value a slot is given (16 R7), or the kinds of its variables of element kinds (16 R17). |
| `CopyFixes` | 48 | What a call fixes of its callee: the function value a slot is given, with how many values it took (16 R7); the kind each variable of an element kind stands for (16 R17). |
| type `Sent` | 46 | What the walk of a function finds: its body with each known site sent to its copy, and the copies those sites ask for. |
| `specialised program` | 54 | The program with each call that gives a slot a function value built in view sent to a copy of the callee for that value, and the copies made; unchanged when the walk of the graph of calls broke its rule. |
| `specialised in` | 61 | The same, given the part of the graph of calls of each function. |
| `sent at` | 69 | The function of number k with its known sites sent to their copies, and the copies they ask for. |
| `body sent` | 74 | The program with a function's body replaced by the one whose known sites are sent to their copies. |
| `asks of sent` | 78 | The copies a walked function asks for. |
| `applied slots` | 83 | For each function, which parameters are slots to copy for: the greatest set that is only applied or handed on to a slot of the same symbol, found from the slots of the start by one walk (`slots held`). |
| `uses key` | 90 | The number of a function in a row of the table of uses. |
| `uses row` | 93 | The uses of the parameters of a function in a row of the table of uses. |
| `first slot` | 97 | A slot to start from: read at least once, and only applied or handed on. |
| `slots held` | 107 | The slots that stay: the greatest set inside the slots of the start where each slot a slot is handed to is of a function whose code the run does not choose, and stays. A slot closes when one it is handed to is closed, so the slots that close are those that reach a slot closed at the start along the edges `handed to`, found by one walk of those edges backwards, each slot closed once: each slot and each use once. Why: a round over every slot until none closed took one round for each function of a chain of calls that hands a value along, a square in the length of the chain (a chain of 750 and 1 500 functions: the first round of `specialise` 170 and 617 ms, FINDINGS E480). Why not the rounds with a list of the slots that changed: the walk is that list, written once. |
| type `SlotWalk` | 110 | The slots of every function as numbers: each slot open at the start, the slots handed to each, by the slot handed to (the edges backwards), and the slots the walk starts from. |
| `base put` | 119 | The number of the first slot of each function, in the order of the rows. |
| `row edges` | 123 | The slots of a function, each with the uses of its parameter. |
| `slot edges` | 129 | A slot open at the start is open, with its uses; one closed at the start starts the walk. |
| `use edge` | 137 | A use of a slot: applied, nothing; handed to a slot of a function whose code the run does not choose (16 R7: `pieces` hands the piece back to `halves`), an edge back from that slot; anything else starts the walk from it. |
| `handed target` | 147 | The number of the slot handed to, when its function is of the program, has no variant for a processor and has that parameter. |
| `closing` | 157 | The walk: each slot taken from the list is closed, and each open slot handed to it closes and joins the list. |
| `row walked` | 164 | The row of a function after the walk: each slot open when its number is. |
| `fed slots` | 173 | The slots of functions of its own part of the graph of calls that a function gives a value that is none of its parameters: such a slot changes from call to call, and a copy would ask for a copy for each value made again, so it is no slot to copy for. |
| `fed from outside` | 180 | Whether a use hands a place that is none of the parameters to a slot of a function of the part of the function. |
| `one part` | 187 | Whether two functions lie in one part of the graph of calls (`call parts`). |
| `handed slot` | 194 | The function and slot a use hands a place to, as a list of zero or one pair. |
| `slot closed` | 198 | The slots with parameter j of a function no longer a slot. |
| `row cleared at` | 203 | The list of flags with the one at position j set to false. |
| `slot open` | 209 | Whether parameter j of function k is a slot still. |
| `param uses of` | 213 | For each parameter of function k, how it is read. |
| `uses at place` | 220 | How a parameter is read, each use of its place in the function. |
| `used place` | 223 | The place of a pair of place and use. |
| `use of pair` | 226 | The use of a pair of place and use. |
| `form uses` | 229 | How the first form of a body reads the variables it is given. |
| `rhs uses` | 241 | How a right side reads its variables: applied, handed to a function of the program or read otherwise. |
| `handed uses` | 268 | The variables of a list of arguments, each handed to its parameter of a function. |
| `read else` | 273 | The variables of a list of atoms, each read otherwise. |
| `read place` | 276 | The variable of an atom as read otherwise, none for an atom that is no variable. |
| `sites sent` | 283 | One walk of a function with the function values built and the types of the places in view: a call, or a value built, that gives a slot one of them goes to its copy; a call that fixes kinds goes to the copy for them. |
| `SiteView` | 289 | What a walk has in view: the function values built, the types of the places bound, the type of what the function gives (what a call in the last place takes back). |
| `typed places` | 291 | — |
| `sent walk` | 294 | The walk of a body with what is in view (`SiteView`), sending each known site to its copy and gathering the copies asked for. |
| type `SentRhs` | 309 | A right side sent to the copies: the form and the copies it asks for. |
| `rhs sent` | 318 | A right side, whose value has type t, with its call or function value sent to a copy, and the copy asked for. |
| `call sent` | 369 | The copy a call that takes back a value of type t goes to: for a function value a slot is given, else for the kinds it fixes. |
| `known kinds` | 405 | The kinds a call fixes (16 R17): for each variable of an element kind on the type of a parameter, or of the result, the known kind on the type of the argument, or of what the call takes back; each variable once, in the order of their numbers. |
| `atom typed` | 415 | — |
| `kind given` | 421 | — |
| `kinds once` | 427 | — |
| `closure seen` | 353 | The table of function values built in view with the place of a closure added, unchanged for any other right side. |
| `sent cases` | 357 | The cases of a choice with their bodies replaced by the walked ones. |
| `sent other` | 362 | The walked default of a choice, if it has one. |
| `known slot` | 437 | The first argument that gives a slot of m a function value built in view: the copy asked for, and the arguments of the copy (what the value took from around it, in the place of the value). |
| `asked name` | 446 | The name of the copy an ask names: `ForFunction` for a function value, `ForKinds` for kinds. |
| `copies settled` | 455 | Each copy asked for and not yet made is made; the sites in it may ask for others (a lambda it builds, a call that hands a variable on and gives a known kind in the copy), which are made in turn. |
| `copy for` | 469 | The copy of g an ask names, made by one function for both (16 R17: the copy of R7): for a function value, when the value is a function of the program (`value copy`); for kinds, always (`kinds put`). |
| `value copy` | 509 | The copy for a function value: the slot is replaced by the values the value took (parameters of their own, under a site no place of g uses), and the slot is that value built again. |
| `kinds put` | 519 | The copy with each variable of the kinds the kind itself, on the type of every parameter, place and tensor and every element read, written or made (16 R17). |
| `kind put` | 522 | — |
| `type put` | 529 | — |
| `body put` | 536 | — |
| `fallback put` | 543 | — |
| `rhs put` | 547 | — |
| `step put` | 557 | — |
| `out put` | 563 | — |
| `type of held` | 566 | The type of a pair of place and type. |

When you change a function, change its row.

## `lib/middle/opt/loops.ridgun`: the loops fused (06, loops; 16 R10; FR-COMP-031 points 7, 14, 16)

**Why the parts outliving a value given away take their holders before it.** A part read keeps its value alive as long as the part is read (`with sources`). When the value is given away (to a function that owns it, an entry that takes it) and a part read before is read after, the value had one more holder at that place, and the function that took it, finding two holders, copied it to change it: a loop of n steps that reads a number of its state before handing the state on (`until stable`, the lexer, the parser) copied the whole state at each step, n² in all. Now the parts read at that place or later are given up just before it (`value point`, `outliving point`): the value gets one more holder for the `Unpack`, which, finding two, gives each part its own holder and the value one less, so the value reaches the place with the one holder it had. One rule for every value and every part, by the one pass that places the parts. Not chosen: a holder for every part read (Perceus; an `Inc` and a `Dec` for every read of a field of a lent value), a second walk of liveness to find the parts (a second home for liveness), a rule for the measure of `until stable` (a case).

**Why.** `fuse loops` is a line of four: `joined program` (first `sizes carried`: the size of an axis of a tensor a loop made is the atom of that axis of its space, so a `Shape` that reads it is that atom and a check that it has those sizes is dropped, E502; then two loops in a row whose spaces are the same atoms become one, the shapes asked between them of tensors the run does not make asked before the run, `shapes ahead`, since a shape does not change while loops run and a check that stops the run stops it before the loops, when every read or write, in either, of a tensor the other writes is at the element the loop is at and neither takes it whole; a tensor one writes at other places or by index the other does not touch: FR-COMP-031 points 6 and 16. A loop that makes a new tensor, writes one where it lies or folds joins by that one rule; element i of each runs in the order written, which is the result of the statements one after the other; a later loop reads the element an earlier one wrote from the step that wrote it; the writes in place are always kept, the other outputs when the code after reads them), `once program` (each value of a loop is made once: at an element every step runs before any output writes and a step is a function of its operands, so a step that reads the tensor a step before reads at the same place, or applies the same row or cut to the same operands, is that step, and what reads it reads the one before; a sum of one element read n times reads it once, FR-COMP-047; the steps kept are found by a key made of their kind and the steps they read, so a chain of n steps costs n lookups, not n² comparisons), `guarded program` (a write at the elements of a tensor, `a_i = e`, is made apart and copied when the loop reads, at another place, the tensor itself, always, or another tensor, when the run finds it is its block; the holders pass takes the test away where the tensor written has one holder, `out marked`, 16 R6 and R13; a write at the place a value gives writes in the order of the elements, which its reads see, point 14; and the axes are ordered so that the innermost is the one most reads and writes step by one along, R10, except where the order is the meaning: a write by a value, a fold of Reals), then `entry and round` (rounds.ridgun). The block of a tensor read for the last time by a loop that makes a tensor of its kind at the element is renewed by the holders pass (`reused` in counts.ridgun, `Renew`; `known owners` marks it `Sole` when the build knows its one holder). Not chosen: joining in the lowering (it sees one expression, not the statements after it), steps made once in the layout (L sees slots, not the values of steps), a search through every step before for one that is the same (n² comparisons for a sum of n terms), a loop for each statement that writes in place (point 6 is one loop), knowing one holder in stage 8 before the holders are written (a second home for that fact).

**A map of scalar steps.** Before the loops are joined, `mapped program` makes a loop of a map of every axis of a tensor of whole numbers into a new tensor, when its function is a closure of nothing whose body is scalar steps (`scalar body`, ASSUMPTIONS A160): the element read, then the steps of the body. One function says it for every map, and the loop then joins with the loops beside it by the one rule above. A choice in the body computes every arm and takes one value with three rows of the table (`chosen`), since no scalar step can stop the program. Not chosen: a row of three operands for the choice (L takes two operands, and every generator writes the three rows already); a map with threads made a loop (the threads asked for would be lost); a fold made a loop (a loop carries no value from one element to the next).

A step of a loop names the steps before it by their numbers; joined, each is renumbered after the steps of the loops before (`arg renumbered`). A number with no step before it cannot be renumbered: the run is then an internal error of stage 8 at the places of its loops (`run lost`, an `Unlowered` the verifier of M says with the stage and the place), never a step that keeps its old number and reads the value of another (law 5). Not chosen: `list nth or` with the number kept (the program would compute with a wrong value and say nothing).

| Function or type | File | Line | What it does |
|---|---|---|---|
| `joined program` | loops.ridgun | 34 | Two loops in a row over one space are one loop when every read or write, in either of them, of a tensor the other writes is at the element the loop is at, and neither takes such a tensor whole as a number; a tensor one of them writes at other places, or at the place a value gives, the other does not touch. A loop that makes a new tensor, writes a tensor where it lies or folds joins by that one rule. Element i of each loop then runs in the order the loops are written, which is the result of the loops one after the other. The steps of the loop joined are those of each loop in order, a read of an element written before taken from the step that wrote it; its outputs are the writes into tensors that were there and those the code after the run reads (the last one when it reads none: the loop still stops on tensors of other axes); one output is the value, several a tuple whose parts take the places of the outputs. |
| `blocks made` | loops.ridgun | 46 | The tensors a body makes anew, each a block no other tensor of the body can be: a tensor made, what a loop gives (a new tensor, or a block renewed, which the tensor it renews no longer names), at its place or at a part of its tuple of outputs. |
| `block made here` | loops.ridgun | 49 | — |
| `sizes carried` | loops.ridgun | 65 | The sizes of a tensor are a fact of it that no write changes, so what the body learns of them holds in the rest of it: after a loop, every tensor the loop made, read or wrote at the element has the sizes of its space; after a check that a tensor has some sizes, it has them. A `Shape` that reads the size of an axis of a tensor whose sizes are known is that atom, and a check that it has the sizes it is known to have is gone. What is learned first stays. |
| `pair learned` | loops.ridgun | 80 | The sizes of a tensor learned, unless the body knew them already. |
| `sizes learned` | loops.ridgun | 84 | The sizes of tensor g learned, unless the body knew them already. |
| `lanes sized` | loops.ridgun | 90 | A value of n lanes has the space [n] (ASSUMPTIONS A186), unless the body knew its sizes. |
| `sized by space` | loops.ridgun | 98 | The tensors whose sizes a loop proves once it has run, each with them: the one new tensor it makes, each tensor a step reads, each tensor an output writes, at the element or at axes of the space. |
| `step sized` | loops.ridgun | 107 | The tensor a step reads, with the sizes the loop proves of it. |
| `out sized` | loops.ridgun | 112 | The tensor an output writes where it lies (`Into`), with the sizes the loop proves of it. |
| `placed sizes` | loops.ridgun | 120 | The sizes a tensor has when a loop reads or writes it at a place: at the element, those of the space; at axes ks of the space, its axis j has the size of axis ks_j of the space, as the layout steps through it (`horner words`); at a value, none. |
| `made of space` | loops.ridgun | 185 | A loop whose value is one new tensor of the axes of its space: at the element, or at every axis whole in order. |
| `size given` | loops.ridgun | 190 | — |
| `joined body` | loops.ridgun | 195 | — |
| `run gathered` | loops.ridgun | 205 | The loops of a run, the shapes asked between them and the statements left until after them: a `Shape` of a tensor the run does not make, before a loop that joins the run, is asked before the run (a shape does not change while loops run, and a check that stops the run stops it before the loops instead of after them); a statement that cannot act, or a count, is left until after the run when the loop past it joins (`past waiting`). |
| `news made` | loops.ridgun | 141 | A loop that writes the whole of a new tensor made along the region of its own space, which nothing names before the loop, makes that tensor itself (16 R16, Out: `Fresh`). The walk of a map writes the new tensor its caller made for it; once the walk is opened at its call and made a loop, the two are in one body, and the loop then joins the loops beside it as a loop that makes its tensor. |
| `made new` | loops.ridgun | 151 | The statements after new tensor t, along region r, with t made by the loop that names it first, when that loop fills it whole (`whole filled`); none when another statement names t first, or the body branches before. |
| `whole filled` | loops.ridgun | 168 | The value a loop writes at each element when its one output is the whole of tensor t, of kind el, at the axes of its space in their order and made apart from nothing, no step reads t, and its space is the counts of the axes region r goes along. |
| `step reads` | loops.ridgun | 173 | — |
| `region counts` | loops.ridgun | 179 | The counts of the axes the region made at place r goes along, in their order. |
| `news joined` | loops.ridgun | 38 | A body with the new tensors its loops fill made by those loops (`news made`), then its runs joined. |
| `lines ahead` | loops.ridgun | 213 | The statements at the head of b before the next loop: the shapes asked of tensors the run does not make and no statement left makes (asked before the run), and the statements the run can leave until after it (`left after`), each in order; and what follows them. |
| `left after` | loops.ridgun | 221 | A statement the loops of a run can leave until after them: one that cannot act, or a count, which only moves when a holder lets go. |
| `past waiting` | loops.ridgun | 230 | Whether a loop joins past the statements the run leaves until after it: it reads nothing they make; they read nothing it writes in place; and a count among them is of a value the run makes, or of one no loop of the run reads or writes (moved later, it cannot change how a loop holds its value). |
| `count fits` | loops.ridgun | 237 | — |
| `written in place` | loops.ridgun | 244 | The tensors a loop writes where they lie, or whose block it renews. |
| `out in place` | loops.ridgun | 247 | — |
| `kept place` | loops.ridgun | 253 | — |
| `kept rhs` | loops.ridgun | 256 | — |
| `asked around` | loops.ridgun | 271 | — |
| `first of run` | loops.ridgun | 259 | — |
| `run joined` | loops.ridgun | 262 | — |
| `shape let` | loops.ridgun | 274 | — |
| `joins run` | loops.ridgun | 284 | Whether a loop can join the run before it: of the same space; it reads at the element only what the run writes at the element, and nothing the run writes elsewhere or folds; what it writes the run touches only at the element. A tensor that may be the block of one written where it lies counts as that one (`block apart`): the loop reads no such tensor of one the run writes so (it would read the element before the run's write lands, FINDINGS E517), and the run reads no such tensor of one the loop writes so but at the element, where every step runs before any write. |
| `in place writes` | loops.ridgun | 298 | The tensors a loop writes where they lie, with the kind of their elements and the place written. |
| `in place write` | loops.ridgun | 301 | — |
| `tensor reads` | loops.ridgun | 310 | The tensors a loop reads, with the kind of their elements and the place read. |
| `step tensor read` | loops.ridgun | 313 | — |
| `block apart` | loops.ridgun | 324 | Whether a tensor written where it lies and a tensor read are one tensor or known apart: elements of other kinds, or one of them a block the body made anew. Two parameters, or a parameter and a part of a value, may be one block (a tensor given twice, FR-COMP-031 point 16). |
| `both at element` | loops.ridgun | 327 | Whether a write and a read are both at the element the loop is at. |
| `totals at` | loops.ridgun | 331 | The place of a loop that folds: its value, or the tuple of its values, is there only when it ends. |
| `out folds` | loops.ridgun | 336 | — |
| `third of run` | loops.ridgun | 343 | — |
| `written here` | loops.ridgun | 348 | The tensors a loop writes at the element it is at: a new tensor at its place, a block renewed, a tensor written at the element. |
| `out here` | loops.ridgun | 351 | — |
| `into here` | loops.ridgun | 360 | The tensor an output writes at the element the loop is at, where it lies. |
| `written away` | loops.ridgun | 382 | The tensors a loop writes at other places than the element it is at, or at the place a value gives. |
| `out away` | loops.ridgun | 385 | — |
| `fresh away` | loops.ridgun | 370 | A new tensor a loop writes in another order of its axes than the space's (the value of a left side with letters, FR-COMP-010 point 2): written away from the element, so no loop that reads it joins. |
| `fresh place away` | loops.ridgun | 373 | — |
| `touches fit` | loops.ridgun | 394 | A loop touches a tensor only at the element it is at, and never takes it whole. |
| `untouched` | loops.ridgun | 397 | — |
| `touched at` | loops.ridgun | 401 | Every place a loop reads or writes a tensor at. |
| `step touch` | loops.ridgun | 404 | — |
| `out touch` | loops.ridgun | 411 | — |
| `taken whole` | loops.ridgun | 421 | Whether a loop takes a tensor whole as a number: an operand of a step, the value of a place, or the value an output writes. |
| `step takes` | loops.ridgun | 424 | — |
| `place takes` | loops.ridgun | 430 | — |
| `arg takes` | loops.ridgun | 436 | — |
| `out takes` | loops.ridgun | 441 | — |
| `into takes` | loops.ridgun | 444 | — |
| `Joining` | loops.ridgun | 453 | The steps of the loop joined so far, the value each place the run made has at an element, and the outputs, each with its place and type. |
| `run made` | loops.ridgun | 458 | `first`, `lead`: the place and the loop of the first of the run, whose space and order the loop joined takes. A step that names a step past those before it cannot be renumbered: the run is an internal error of stage 8 at its places, said by the verifier of M (`Unlowered`). |
| `run lost` | loops.ridgun | 473 | — |
| `out lasts` | loops.ridgun | 478 | An output that writes a tensor that was there before the loop: its writes are the effect of the loop, kept whether or not the code after reads its value. |
| `first of out` | loops.ridgun | 485 | — |
| `third of out` | loops.ridgun | 488 | — |
| `part bound` | loops.ridgun | 492 | Output j of the loop joined, at its place, a part of the tuple of them. |
| `loop joined` | loops.ridgun | 501 | One loop of the run joined: each of its steps renumbered after those before, a read of what the run made taken from the step that made it; its output kept with its place. |
| type `Stepped` | loops.ridgun | 497 | The steps of one loop as they join: the value of each in the loop joined, the steps joined so far, and what could not be renumbered. |
| `out kept` | loops.ridgun | 510 | — |
| `outs lost` | loops.ridgun | 515 | — |
| `step joined` | loops.ridgun | 521 | The value of each step of the loop in the loop joined, and the steps joined so far. |
| `step pushed` | loops.ridgun | 530 | — |
| `step renumbered` | loops.ridgun | 535 | — |
| `read renumbered` | loops.ridgun | 541 | — |
| `op renumbered` | loops.ridgun | 546 | — |
| `cut renumbered` | loops.ridgun | 551 | — |
| `place renumbered` | loops.ridgun | 556 | — |
| `value renumbered` | loops.ridgun | 562 | — |
| `args renumbered` | loops.ridgun | 567 | — |
| `args added` | loops.ridgun | 570 | — |
| `arg renumbered` | loops.ridgun | 577 | The value step k of a loop has in the loop joined, when the loop has a step k. |
| `out renumbered` | loops.ridgun | 585 | — |
| `made value` | loops.ridgun | 592 | A tensor written at every element, new or where it lies: the loops after read its element as the value last written there. |
| `value put` | loops.ridgun | 600 | — |
| `once program` | loops.ridgun | 610 | At an element every step runs before any output writes, and a step is a function of its operands: a step that reads the tensor a step before it reads, at the same place, or applies the same row or the same cut to the same operands, has the value of that step. It is not made again, and what reads it reads the step before (a sum of one element read n times reads it once). The steps keep their order; each names only steps before it, so a step of a loop the verifier of M takes is always renumbered, and a loop that is not keeps its steps as they are. |
| `once body` | loops.ridgun | 613 | — |
| type `Valued` | loops.ridgun | 620 | The value each step has in the loop made once, the steps kept, and each step kept with its value, found by its key. |
| `loop once` | loops.ridgun | 622 | — |
| `out listed` | loops.ridgun | 629 | — |
| `step valued` | loops.ridgun | 634 | A step renumbered: the value of a step kept before it that is the same, else a step kept. |
| `step known` | loops.ridgun | 641 | — |
| `step kept` | loops.ridgun | 646 | — |
| `step key` | loops.ridgun | 653 | The key a step is found by: its kind and the steps it reads, so two steps that may be the same have one key, and a chain of steps that each read the one before has a key for each. |
| `place key` | loops.ridgun | 659 | — |
| `arg key` | loops.ridgun | 665 | — |
| `laned program` | loops.ridgun | 679 | A loop over one axis of a size the build knows, 1 to 64 elements, whose steps are of kinds of whole numbers and whose outputs are new tensors of steps, is the same steps on lanes (FR-COMP-034 points 10 and 11: the element-wise operators of group code): a read at the element is the lanes of row 0 of its tensor, which has the size of the space; a read at the place a value gives is the elements at the places its lanes give; a row of the table of scalar operations and a cut are each on lanes. Each output is the tensor made of its lanes, the value of the loop that tensor or the tuple of them; the identities read the lanes in place of a tensor read back as lanes, and drop a tensor nothing reads. Any other loop stays as it is. |
| `laned body` | loops.ridgun | 689 | — |
| `loop lanes` | loops.ridgun | 698 | The steps of a loop as operations on lanes, each its place, type and right side, and each output by its kind and the step it takes, when the loop goes so. |
| `lanes outs` | loops.ridgun | 705 | The outputs of a loop on lanes: new tensors at the element, each of a kind of whole number and the value of a step. |
| `lane out` | loops.ridgun | 708 | — |
| `step on lanes` | loops.ridgun | 716 | A step of a kind of whole number that reads at the element, at the place a value gives, or is a row or a cut. |
| `lane step` | loops.ridgun | 727 | Step j of the loop at q as an operation on n lanes, at its own place; a read at the place a value gives is bounded by the count of the elements of its tensor, as in the loop. |
| `lane arg` | loops.ridgun | 736 | What a step reads: the lanes of a step before it, or a number of the function, the same in every lane. |
| `lanes bound` | loops.ridgun | 742 | The steps on lanes, then each output the tensor made of its lanes after them, and the value of the loop: that tensor, or the tuple of them. |
| `lanes block` | loops.ridgun | 750 | — |
| `step let` | loops.ridgun | 753 | — |
| `guarded program` | loops.ridgun | 766 | A write at the elements of a tensor (`a_i = e`) gives each element the value the right side had before any was written, so it is made apart, then copied, when the loop reads, at a place other than the one written, the tensor itself (always: the same variable is known by identity) or another tensor, which may be its block: then the run compares their addresses once before the loop. The holders pass takes that test away where the tensor written has one holder (`known owners`: no other variable can hold its block). A write at the place a value gives writes in the order of the elements, which its reads see (point 14): nothing is made apart. The innermost axis is the one most reads and writes step by one along (the last axis of each tensor); a loop that writes by a value, or folds Reals, keeps the order of the elements. |
| `guarded body` | loops.ridgun | 769 | — |
| `loop guarded` | loops.ridgun | 774 | — |
| `space axes` | loops.ridgun | 777 | — |
| `out guarded` | loops.ridgun | 780 | — |
| `place guards` | loops.ridgun | 789 | The tensors a write at a place must be made apart from: every tensor the loop reads at another place. A write by a value is made apart from none. |
| `read guard` | loops.ridgun | 795 | — |
| `one place` | loops.ridgun | 803 | Two places of a loop of n axes that name one element: equal, or both the element the loop is at. |
| `at element of` | loops.ridgun | 806 | — |
| `atom kept` | loops.ridgun | 812 | — |
| `loop ordered` | loops.ridgun | 819 | The axes in the order the loop goes over them: the one most reads and writes step by one along is the innermost, the others in their order; a tie keeps the last. |
| `most along` | loops.ridgun | 828 | — |
| `times along` | loops.ridgun | 833 | — |
| `keeps order` | loops.ridgun | 837 | A loop whose order is that of its meaning: it writes by a value (point 14), or folds Reals. |
| `order kept` | loops.ridgun | 840 | — |
| `step along` | loops.ridgun | 849 | The axis a read steps by one along: the last it takes; at the element, the last of the space. |
| `place along` | loops.ridgun | 855 | — |
| `out along` | loops.ridgun | 869 | An output written at the element steps by one along the last axis of the space. |
| `space sized` | loops.ridgun | 129 | The size of the index of the space each axis is the whole of, when every axis is one. |
| `size of place` | loops.ridgun | 132 | — |
| `laned fn` | loops.ridgun | 684 | The loops of an operation are group code (FR-COMP-034 point 11), laned; those of any other function stay loops, whose outputs may take the block of a tensor read for the last time. |
| `last index` | loops.ridgun | 862 | The index of the space the place on the last axis of a tensor steps along; none when it is fixed. |
| `rounds as loops` | loops.ridgun | 889 | — |
| `round as loop` | loops.ridgun | 892 | — |
| `forms made from` | loops.ridgun | 903 | The function a copy for the forms of its regions was made from: of a copy for forms, its function; of a copy of one for the kinds of its elements, made after it (16 R17), the same. |
| `fn named` | loops.ridgun | 910 | The function of a name, if the program has it. |
| `round shape` | loops.ridgun | 921 | — |
| `shape walked` | loops.ridgun | 924 | — |
| `ends of round` | loops.ridgun | 937 | The two ends of the test of a round: the value of the last round, and the other rounds. |
| `counter param` | loops.ridgun | 944 | Whether n is a parameter of f that holds an `Int`. |
| `round made` | loops.ridgun | 949 | The body of a round made a loop, when the other rounds are scalar steps on the elements read at the counter, end with the round called again, and write at least once. |
| `round again` | loops.ridgun | 962 | The atoms of a call of the round itself: the counter plus one for the counter, every other parameter as it is. |
| `param again` | loops.ridgun | 965 | — |
| `loop of round` | loops.ridgun | 972 | The loop of a round, and each pair of counts the run must find equal: the space is the counts of the axes gone along of the region that stops it; each region read or written has as many. |
| `region used` | loops.ridgun | 983 | — |
| `counts asked` | loops.ridgun | 989 | The pairs of counts of region u and of the space that are not one atom. |
| `out of round` | loops.ridgun | 994 | A write of a round: into the tensor of its region at the place of the region, made apart from the tensors the loop reads at other places. |
| `loop body` | loops.ridgun | 1005 | The body of a round made a loop: the statements before its stop but the count of its places, and the regions the rounds made of what every round has, then each test the build does not know (the counter at 0, each pair of counts equal), the loop and the value of the last round when they hold, else the call of the function the copy was made from. |
| `test asked` | loops.ridgun | 1018 | One test of a round made a loop, at a place of its own: when a equals b the code inside runs, else the round as it was. |
| `let placed at` | loops.ridgun | 1021 | — |
| `let put back` | loops.ridgun | 1024 | — |
| `forms sent back` | loops.ridgun | 1034 | A copy made for forms whose round is still a round when the copies are all made: its body becomes the regions made again and the call of the function it was made from, so no region is made each round. The regions made again are those the body makes of its parameters alone, wherever it makes them (a copy made after for the kinds of its elements may make them in an arm). The function called is the one the copy was made from with its kinds kept (`forms removed`): no copy for kinds is made after this pass, so a copy for kinds whose function of the same kinds is not in the program stays as it is. |
| `form sent back` | loops.ridgun | 1037 | — |
| `forms removed` | loops.ridgun | 1048 | The function a copy for forms was made from, with the kinds of a copy for kinds made of it kept. |
| `region of params` | loops.ridgun | 1057 | A region a body makes of parameters alone. |
| `atom given` | loops.ridgun | 1062 | — |
| `region kept` | loops.ridgun | 1069 | Each region once, the last first. |
| `same let` | loops.ridgun | 1074 | — |
| `self called` | loops.ridgun | 1077 | — |
| `made fresh` | loops.ridgun | 1088 | — |
| `fresh body` | loops.ridgun | 1091 | — |
| `fresh write` | loops.ridgun | 1098 | — |
| `writes made` | loops.ridgun | 1108 | Whether the one output of loop lp writes z at every axis of its space from 0, its space the sizes xs, no step reads z, and a step reads a tensor of the sizes of the space. |
| `out made new` | loops.ridgun | 1113 | — |
| `round row` | loops.ridgun | 1186 | A row of a round on its regions or its counter: the element of a region read at the counter, a step (its place the one of the region, by its ways; a word, as an element of a whole number kind is, whatever the type of a variable of the signature held it as); a value written at the counter into a region, an output; the counter plus one, the counter of the next round. A region with an axis given whole gives a tensor at a place, no element: none. |
| `word kind` | loops.ridgun | 1202 | Whether an element kind is a whole number held in a word. |
| `region place` | loops.ridgun | 1211 | The place of a loop that reads region rs at the place the counter names: on each axis gone along the next index of the space, the whole of it when the region goes along the whole axis, else a part from its first place; on each fixed axis its index; none when an axis is given whole. |
| `ways placed` | loops.ridgun | 1214 | — |
| `arms kept` | loops.ridgun | 1344 | The arms of a choice computed, when none of them writes or steps the counter: every arm is computed, so a write in one would be done whichever arm the test takes. |
| `whole kind` | loops.ridgun | 1119 | The kind every scalar step of a body is written at: a whole number of 64 bits. An `Int` is one outside a loop too (FR-COMP-031 point 3: the same rows, the same wrapping, `/` and `%` by 0 give 0), and a truth value is 0 or 1, which `and`, `or`, `xor` and an order give alike at this width. |
| type `Ending` | loops.ridgun | 1124 | The steps of a body made of scalar steps, after the steps given, and the value it gives: when its one param and its result are whole numbers held in words (the param the value of the last step given) and every part of it is a scalar step (`scalar part`); else Nothing. No scalar step can stop the program, so every arm of a choice is computed and one value taken (`switch chosen`). |
| type `Scalars` | loops.ridgun | 1130 | — |
| `scalar part` | loops.ridgun | 1142 | A part of a body: a row of the table of scalar operations on words, a value passed on, a choice of a whole number or a truth value, a join of the arms of one, the value given; a region made in the round of atoms the same in every round (`same atom`: where a function given to the walk was opened) is in view. |
| `same atom` | loops.ridgun | 1175 | Whether an atom of a region is the same in every round: a number, or a parameter but the counter. |
| `scalar arg` | loops.ridgun | 1229 | — |
| `scalar args` | loops.ridgun | 1238 | — |
| `arg joined` | loops.ridgun | 1241 | — |
| `arg of` | loops.ridgun | 1248 | — |
| `arg type` | loops.ridgun | 1251 | — |
| `stepped` | loops.ridgun | 1256 | Row k on the atoms xs, bound to q: a step, when the row is one of the table of scalar operations and reads its operands as words of 64 bits (`word row`). |
| `word row` | loops.ridgun | 1267 | Whether row o on operands held as t is the same row at the kind of the steps: every row on whole numbers; on truth values, the rows that keep 0 and 1 (`not` of 1 is no truth value at 64 bits). |
| `truth row` | loops.ridgun | 1278 | — |
| `word held` | loops.ridgun | 1298 | — |
| `value bound` | loops.ridgun | 1309 | — |
| `step added` | loops.ridgun | 1312 | — |
| `params bound` | loops.ridgun | 1315 | — |
| `param bound` | loops.ridgun | 1324 | A parameter of a join bound to the value an arm gives it. Every value a part binds is a word, so a parameter held as a counted value (an element of the kind a copy for kinds put in place, still counted in the types it copies, 16 R17) is that word, an Int. |
| `switch chosen` | loops.ridgun | 1334 | A choice of a whole number or a truth value: the steps of every arm, then the value of the first arm whose test holds; the arms end alike (all give the value of the function, or all go on to one join with as many values). |
| `armed` | loops.ridgun | 1351 | The arm of the default, or of the last case when there is none, and every other case with the number its test reads; Nothing when a test reads no whole number or truth value. |
| `tested arms` | loops.ridgun | 1361 | — |
| `arm tested` | loops.ridgun | 1364 | — |
| `test number` | loops.ridgun | 1371 | — |
| `truth word` | loops.ridgun | 1383 | — |
| `arm chosen` | loops.ridgun | 1390 | Case (k, body) before the value chosen so far: its steps after those so far, then each of its values when the value tested is k, else the value so far. |
| `values chosen` | loops.ridgun | 1398 | — |
| `value chosen` | loops.ridgun | 1401 | — |
| `chosen` | loops.ridgun | 1407 | a when the truth value c is 1, b when it is 0, with no jump: b xor ((a xor b) * c), three rows of the table every generator writes (ASSUMPTIONS A160). |

## Why the new tensor of a map is made by its loop, and statements wait until after a run (FINDINGS E527)

The walk of a map writes the new tensor its caller made for it (`ptm new`, 16 R16). The walk is made a loop in its copy for forms, where that tensor is a parameter, so the loop writes `Into` it; once the walk is opened at its call, the new tensor, made along the region of the loop's own space, and the loop that fills it whole are in one body. 16 R16 says what that loop is: `Fresh` when the tensor written was made for the walk and nothing read it before the first round. `news made` writes it so, before the runs are joined: a loop that makes its tensor joins the loops beside it. Why there and not in `round as loop`: the copy the round is made a loop in does not see its caller; the rule is the same, read where both are seen.
The walk also leaves statements between the loop that makes a tensor and the loop of its map: a count of the tensor, the region of it, and the end of that region's hold. A run of loops stopped at any statement that was not a shape asked. A statement that cannot act, or a count, now waits until after the run (`lines ahead`, `left after`) when the loop past it reads nothing it makes, writes in place nothing it reads, and a count among them is of a value the run makes or of one no loop of the run touches (`past waiting`): moved later, such a statement changes no value a loop reads and no hold a loop's write in place depends on. A statement that can act or stop stays, and the run ends there, as before. A row of the table of scalar operations on two numbers in words cannot act (`numbers scalar`): it gives a word and never stops, so the tests the round left on numbers it knows are not made.
Why not a rule that removes the region and its counts: it would be a rule of holders written for this shape; waiting until after the run is the general rule, and the statements stay correct where they are.

## Loops in the holders, the rounds and the identities

**Why a region made in a round of what every round has stands before the loop (16 R16; FINDINGS E525).** Where the function a library walk is given is opened into the round of its copy for forms, the regions that function makes of what it took around it are made in the body of the round, under its stop, not at its start. Those regions are made of parameters the round passes on as they are, and of numbers: every round makes the same region. So the walk of the round (`scalar part`) takes such a region in view, as one made at the start, and the loop makes it once, before the tests, with the regions of the start (`sc_made`). An element read at the counter is a word when its kind is a whole number, whatever type the variable of the signature held it as (`counted` for a type that is a variable). A copy for forms copied again for the kinds of its elements (16 R17) is still a copy for forms, made from the same function (`forms made from`), and both `round as loop` and `forms sent back` take it so. Not taken: opening the function before the copy is made, which the order of `open calls` does not decide (law 4); a region made of a value a round computes, which is no longer the same region, stays a round.

**Why.** A loop reads every tensor and number it is given, also a tensor it writes in place (lent to it), and keeps the tensor whose block it renews, as `Reuse` keeps its block (`loop positions`); a `Renew` marked `Sole` of a value given a holder on its path is a fault (`sole checked`). A round pays for a loop's new tensor and for a block made apart (`out cost`). A loop may stop the run (tensors of other axes, an index outside), so the identities never drop one (`cannot act`).

| Function or type | File | Line | What it does |
|---|---|---|---|
| `loop positions` | counts.ridgun | 271 | A loop reads every tensor and number it is given, also a tensor it writes in place (lent to it, FR-COMP-031 AC-31), and keeps the tensor whose block it renews (as `Reuse`). |
| `loop renewed` | counts.ridgun | 278 | The variables whose blocks the outputs of a loop renew and the build knows have one holder. |
| `renewed place` | counts.ridgun | 284 | — |
| `renew kind` | counts.ridgun | 932 | A tensor let go just after a loop that reads it only at the element it is at, and makes a new tensor of the kind of its elements, gives that output its block (`Renew`): the loop writes each element after it read it. The kind it is read at, when it is read so. |
| `element read` | counts.ridgun | 942 | The kind of a read of x at the element the loop is at. |
| `renew outs` | counts.ridgun | 951 | The first new tensor of that kind renews the block of x. |
| `renews` | counts.ridgun | 959 | A new tensor of the sizes of the space of n axes, at the element or the whole of each index in order, of the kind of the reads of x. |
| `renewed out` | counts.ridgun | 968 | — |
| `out marked` | holders.ridgun | 279 | An output the build knows the holders of needs no test (16 R6, R13): a block renewed that has one holder; a write in place of a tensor that has one holder is apart from every other tensor (no other variable can hold its block), so only a read of the tensor itself still makes it apart. |
| `out cost` | rounds.ridgun | 500 | What an output of a loop pays each round: a new tensor reserves a block, a block renewed when the run says it has one holder asks, a write made apart first reserves one. |

## Why a round carries its groups as lanes, why group code is laned before calls are opened, and why lanes are read back only from a tensor nothing changes (FR-COMP-047 points 5, 14; ASSUMPTIONS A186, A189; FINDINGS E501, E507)

**A round carries its groups as lanes.** The loop over the blocks of SHA-256 (`sha absorb`) handed itself the two groups `sha block` gives back: each round made them two tensors for its own call and read them back as lanes, so its line said "it makes part0(n15) in a new block each round" (FR-COMP-047 point 14: a round pays its work and no block reserved). The round is the one place where the call and the parameters are both seen, so `entry and round` decides it there (`lanes carried`): a parameter the round reads as the whole lanes of one group crosses as those lanes when every call of the round hands it a tensor the body made of lanes of that group and shares with nothing else, and no path that goes on reads it as a tensor. Each condition keeps a meaning of the program: the tensor handed was new and held by nothing else, so a tensor of the same lanes stands for it when a path that leaves the round needs one; a parameter passed on unchanged, or made otherwise, may be a tensor of the caller, whose writes the caller sees (FR-COMP-011 point 3), so it stays a tensor; a path that goes on and reads it as a tensor would make one each round. The tensor is made on each path where it is first read, or before a join whose code reads it, so the code and what jumps to it read one tensor. Not chosen: a parameter of lanes for every group (a tensor of the caller would become a copy); the tensor at the start of each round (a block each round); a pass of its own after the rounds (the rounds are where both ends are seen; a later pass would find them again).

**Group code is laned before calls are opened.** Only the loops of an operation are laned (A186: group code; the loops of other functions may take the block of a tensor read for the last time), and calls were opened first: an operation opened into a function that is none (`ctr block` into the loop of AES rows) brought its loops into a function whose loops are not laned, so `z_i + n` stayed a loop over a tensor made of lanes. Opening a call must not change the code its body gets (FR-COMP-047 point 14: the cost of a round does not depend on the way of writing), so the loops are made, joined and laned before calls are opened (`group code laned`) and again after, for the maps the opened calls and the copies bring. Not chosen: laning the loops of every function (A186 keeps them loops); a mark on each loop of where it came from (a field the line before opening already answers); never opening an operation (a call each round where the body is small).

**Lanes are read back only from a tensor nothing changes (FINDINGS E507).** The identity that reads the lanes a group was made of in place of the read of its tensor (`lanes made`) did not see a write between them: `g = group pick a [...]; g_(0) = 99; g_i + b_i` gave the lanes of the pick in an operation whose loop was laned (commit 28 on). A tensor is a value others may write through (FR-COMP-011 point 3), and a write, a call, a loop that renews it or a copy kept elsewhere may give it other elements on any path to the read, a join's code included. So each function's walk knows the variables some statement may change or share (`changed places`: each named otherwise than to read elements, lanes or the shape, or to count), and the identity holds only for a tensor none of them names; the round's handing uses the same test (`changed besides round`). Not chosen: forgetting the tensor at a write on the path (a join's code is walked apart from what jumps to it, and a call or a copy changes it too); no identity (a tensor made and read back each time a group crosses a call of an operation).

## A loop over a group made one operation on lanes (ASSUMPTIONS A186; FINDINGS E501)

**Why.** An element-wise expression whose space is the lanes of one group, `x_i = (r_i xor b_i) rotl 7`, is a loop of M over a few elements. `laned program` (middle/opt/loops) makes it one value of type `Lanes`: each step of the loop an operation on lanes (`lane step`: a read of a tensor at the element `LanesRead`, a read by a value `LanesLooked` with its count, a row of the table `LanesEach`, a word given to every lane), the output the lanes of its last step, a tensor made of them only where the value leaves (`MadeLanes`). It runs after `once` and before the second simplification, so the identities then see the lanes read back from a tensor just made of lanes and use the lanes (`lanes made`, middle/opt/identities): no tensor between two operations on lanes. A loop longer than 64 elements, or of an element that is not a whole number, stays a loop. Not chosen: the lanes made in the lowering for each expression (the lowering would need to know which loops fuse, which the optimiser decides); a new pass of its own after the fusion of loops (the fused loop over a page is not a group, and laning it first would hide the lanes from the identities).


**Why a tensor keeps the sizes a loop or a check learned (FINDINGS E508).** A write in place, `a_i = e`, is a loop into `a` whose space is the sizes of `a`, read before it; the loop proves that every tensor it reads or writes at the element has those sizes (the invariant of `MLoop`), and no write changes the sizes of a tensor. `sizes carried` knew this only of the tensor a loop made, so sixteen tensors written in place 64 times read the size of their destination before every write (65 reads and 48 more tests of the form of a tensor in a round of ChaCha20, against 17 with new names) and the round in place was slower than the one that moves new names, on the encoder (377 against 343 ms on commit 33). Now the destination of a write and every tensor a loop reads take the space's atoms: at the element all of them, at axes `ks` of the space (as a write `a_i = e` and its reads are) the size of axis `ks_j` for its axis j, the order the layout steps through it in; and so does a tensor a check of sizes has passed; a later read of a size of it is that atom and a later check that it has them is gone, so the writes read each size once, as the round with new names does. The atoms are bound before the loop or the check, so they hold in all the rest of the body; a join's code gets only what was known at the join. M binds each place once, so a fact of a place cannot go stale. Not chosen: a pass after the loops that merges equal `Shape` reads (a second walk for one fact, and it would not drop the checks, which need what a loop proved); the sizes read in each back end (the layout would repeat for each target what M can say once).
