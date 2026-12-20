# middle/opt: function reference

Stage 8 (design 06, 13, 16): M to M. The graph of calls, the opening of calls under a bound of size, the copies of a function for the functions it is given, the identities, the rounds that read a part once, and the counts of holders (16 R1 to R14): every holder added and let go is written in M, once. `compose` is the wiring.

## `lib/middle/opt/callgraph.ridgun` (274 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `MProgram` | 21 | The functions in their order, by number; the numbers of each key of a name (`mname key`); the names a run starts from: `main` for a program, the exports for a library. |
| `program of` | 23 | The program of M made of a list of functions, numbered in order, with the names its run starts from. |
| `with fn` | 26 | The program with one more function, numbered after the last and entered in the table of names. |
| `mname key` | 31 | The number a function name gives, from its kind and the numbers inside it. |
| `fns of` | 42 | The functions in their order. |
| `fn at` | 45 | The function of a number, if the program has it. |
| `number of` | 49 | The number of the function of a name, if the program has it. |
| `named as` | 54 | Whether the name in a pair of name and number is the given name. |
| `callees` | 59 | The names a body calls, makes a function value of, or gives back as its code: every function of the program it can reach in one step. |
| `named here` | 62 | The names the first form of a body calls or makes a function value of. |
| `rhs names` | 74 | The name a right side calls or makes a closure of, when it does. |
| `call edges` | 104 | The numbers each function reaches in one step, for the graph of calls: the functions it calls; its variants for processors, since the run may choose any of them in its place; and, for each application of a value it makes, every function whose value the program makes and that the application gives all its arguments, since the value applied may be any of them. A recursion that goes through a value held in data is so a cycle of the graph like any other. |
| `values made` | 114 | The functions whose values the program makes, by the number of arguments an application of the value gives: the parameters of the function less the values the function value took. |
| `closures here` | 117 | — |
| `value width` | 128 | — |
| `applied widths` | 136 | The number of arguments each application of a value of a piece gives. |
| `processor variants` | 149 | The variants for processors of a function: the run chooses among them at start (FR-COMP-034). |
| `variants from` | 159 | The numbers of the variants for processors of a symbol from variant k on, up to the first the program lacks, found by their key and their place, whatever their processor and width. |
| `variant key` | 165 | The key of the name of variant k of the function of symbol s, whatever its processor and width. |
| `variant numbered` | 168 | Whether a name is variant k of the function of symbol s. |
| `body replaced` | 174 | The program with the body of function k replaced. |
| `call parts` | 180 | The components of the graph of calls, callees first (common/graph); `Nothing` only when the walk of the graph broke its own rule. |
| `reached program` | 186 | The program with only the functions its roots reach (06, `reach`): the order of the rest is kept. |
| `is reached` | 194 | Whether the function is in the set of numbers kept. |
| `program key` | 203 | A number that changes when a function the roots reach changes: a round of `open calls` that leaves it as it was changed nothing. Two programs of one key are taken as one; the cost of a wrong match is a round not made, never a program that runs wrong. |
| `body key` | 206 | The number a body gives, mixed from the keys of each of its forms. |
| `form key` | 209 | The number the first form of a body gives. |
| `rhs key` | 219 | The number a right side gives; the memory operations are told by their atoms alone. |
| `shape key` | 251 | The number of a shape of a part, with the number of parts of its block. |
| `takes key`, `take key` | 175 | The number of how a row takes its operands. |
| `callee key` | 258 | The number what a call reaches gives. |
| `atoms key` | 264 | The number a list of atoms gives, in their order. |
| `atom key` | 267 | The number an atom gives; a text is told by its length. |

## `lib/middle/opt/compose.ridgun` (94 lines)

| Function or type | Line | What it does |
|---|---|---|
| `optimise` | 34 | The optimiser of M: calls opened and identities applied until stable, a map of scalar steps made a loop and the identities applied again (the closure it no longer reads would stand between two loops and keep them apart), rounds made, the unreached functions dropped, then every value given its holders. |
| `open calls` | 43 | Calls opened, the identities applied and copies made for known functions, until a round changes no function the roots reach (16 §2: the calls left counted only the calls of a known function, and a copy that opens one call and asks for another leaves that count as it was). It ends: a call is opened once (the functions opened are in no cycle), a copy is made once for each slot and value of a symbol, and the identities make a function smaller. The identities are applied after the copies too: a function value a copy no longer reads is not made, whether or not another round follows. |
| `owned program` | 48 | Every function with its holders, the modes of the parameters read from the whole program; then the values the build knows to have one holder (16 R13). |
| `entry roots` | 54 | The names a run of the entry starts from: its `main`, or, for a library, every exported function. |
| `main of` | 60 | The `main` of the file the build starts at, when it has one. |
| `file roots` | 67 | Every function the root module of the file declares, as roots: `ridgunc steps` tells each one (E409). |
| `written in` | 72 | A row of a function of the root module, as a root. |
| `exported roots` | 77 | The names of the exported functions of a library, the roots of its run. |
| `export of row` | 80 | The name of a row's function when it is a function marked as exported, else none. |
| `ctor parts` | 86 | The number of parts of each constructor, as the matrix of patterns knows it. |
| `optimised faults` | 91 | What the verifiers of M find in the program stage 8 gives: the form of every function, and the holders of every value on every path. |

## `lib/middle/opt/counts.ridgun` (1601 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `Holding` | 29 | How a variable holds its value: it is one holder of a counted value (`Owning`: it gives the value away or lets it go), it reads a value something else holds (`Lent`: a parameter the caller keeps, a part that cannot change read from its value), or the value has no count (a word, a value written in the program). |
| type `VarFacts` | 36 | What is known of the variables of a function before any count: the type of each, the value each is read from (a part that cannot change, the same value under another name), the position of each parameter, the variables whose value is written in the program, the block each part read from a block lies in, and the parts an `Unpack` gives (each borrows from its value until the `Unpack`, and holds its own after). |
| type `VarEntry` | 41 | — |
| type `BlockPart` | 39 | A part read from a block: the value it was read from, the shape of that block, and its number. |
| type `Origin` | 46 | Where the value of a right side comes from: read from a variable with no count of its own, an atom of the program, or a value the operation makes, with one holder. A part that can change is read with a holder of its own (FR-COMP-037). |
| `part origin` | 50 | A part of a constructor or a tuple lies in the block of its value, with that block's shape (`BlockPart`), which may give it up (`Unpack`); the first element of a list lies in its vector, read through it. |
| `origin of` | 57 | Where the value of a right side comes from: read from a variable, an atom of the program, a part that can change, or a new value with one holder. |
| `var facts` | 85 | What is known of the variables of a function before any count: their types, what each is read from, the position of each parameter and the variables written in the program. |
| `params known` | 90 | The facts with the type and the position of each parameter entered. |
| `site entries` | 94 | The facts the first form of a body gives: the type of a variable it defines and where its value is read from. |
| `place entries` | 107 | The type and the origin of the place a statement binds. `Unread` binds no variable: a statement done for what it does (a count, an `Unpack`) has no fact, so the facts hold one entry for each variable, not one for each such statement. |
| `origin entries` | 113 | A counted value read from another is held through it; a word read is a copy, tied to nothing. |
| `given entries` | 126 | The parts an `Unpack` gives are values of their own after it, each with its holder: `source of` and `part block of` no longer find the value they were read from; the verifier still finds it, as they borrow from it before the `Unpack`. |
| `typed entry` | 149 | The entry that gives a place its type. |
| `entry known` | 152 | The facts with one entry added to them. |
| `is counted` | 160 | Whether a variable holds a counted value that is not written in the program. |
| `source of` | 180 | The value a variable is read from, and the block a part lies in: none for a part an `Unpack` gives, which holds its own value after it. |
| `part block of` | 185 | — |
| `counted type` | 163 | Whether a type that may be unknown is one whose values have holders. |
| `holding of` | 168 | How a variable holds its value, given how the function takes its parameters. |
| `root place` | 191 | The variable a variable is read from at the end of its chain: itself when it is read from none. |
| `with sources` | 197 | A variable and every variable it is read from: a value read from another keeps that one alive. |
| `uses of` | 204 | The places a list of atoms keeps alive: each variable and everything it is read from, added to a set. |
| `atom uses` | 207 | The places one atom keeps alive, added to a set. |
| type `Position` | 216 | It keeps the value (`Kept`: a value made of it, a function value, a join, the result), it gives it to parameter j of a function of the program, which keeps it or reads it as its mode says (`ByMode`), or it only reads it (a row of the registry, a part read, a test). |
| `rhs positions` | 218 | What a right side does with each atom it is given: keeps it, gives it to a parameter of a function of the program, or only reads it. |
| `loop renewed` | 269 | The variables whose blocks the outputs of a loop renew. |
| `sole renewed` | 272 | Those of them the build knows have one holder (`Renew Sole`): the ones the verifier of the holders checks (E422). |
| `renewed place` | 275 | The variable an output renews, when its holders pass the test given. |
| `end positions` | 284 | What the last operation of a path does with each atom it is given. |
| `numbered positions` | 296 | The atoms of a call to a function of the program, each paired with its parameter number. |
| `row positions` | 303 | An operand a row reuses is taken by its entry; the others, and the operands of the rest after its parameters, are read (16 R3). A lent operand is read by the code: the call makes the holder its entry takes. |
| `lent row` | 688 | One more holder for each place that keeps a value, but the one each moved value moves at. A row call given a value the code keeps lends it to its entry: the holder the entry takes is made where the entry is called, so a row done on the words gives nothing (`OperandLent`); the other holders added are made before the operation. |
| `lent takes` | 713 | — |
| `read only` | 310 | The atoms marked as only read. |
| `kept all` | 313 | The atoms marked as kept. |
| `position atom` | 316 | The atom of a pair of atom and position. |
| type `Modes` | 321 | By the number of each function, for each parameter: whether it is owned. |
| type `ModeFlow` | 332 | The parameters of the program are the nodes of a graph; an edge says "when the first is owned, so is the second", and the owned parameters are those its seeds reach. Seeds: a parameter the body gives away itself (returns it, puts it in a value, a function value or a join, gives it to a function value); every parameter of a function reached as a value, of a root, of a lambda; the parameter of a callee that a call in the last place gives a value the caller owns (R2). Edges: from a callee's parameter to the caller's parameter given to it itself (the caller then moves it), and from a caller's parameter to the callee's parameter a call in the last place gives it or a part of it (R2: nothing can let it go after that call). So the modes are one walk of the graph, each node and each edge once, whatever the order of the calls. |
| type `Started` | 335 | The first node of each function's parameters, and the next free node. |
| `modes of` | 337 | For each function of the program, whether each parameter is owned, found by one walk of a graph of parameters from the seeds that keep them. |
| `started` | 345 | The numbering of the parameters with function k added: its first node and the next free one. |
| `params count` | 348 | How many parameters the function of a number has, zero if there is none. |
| `modes at` | 353 | The modes of the parameters of a function, read from the set of owned parameter nodes. |
| `valued names` | 357 | The functions a body makes a function value of, and every lambda: each is reached as a value. |
| `value names` | 360 | The name a form makes a function value of, if it does. |
| `name key added` | 371 | The names table with a name put in the row of its key. |
| `name key has` | 374 | Whether a name is in the table of names. |
| `mode flow` | 377 | Adds to the flow the seeds and the edges that one function gives, every parameter being a seed when the function is reached as a value. |
| `site flow` | 388 | Adds to the flow what one form of a body does with its atoms: seeds for parameters it keeps, edges for those it gives to a function of the program. |
| `given flow` | 402 | A parameter given itself to a place that keeps it is a seed; given to a parameter of a function of the program, an edge from that parameter to it. |
| `part flow` | 419 | A counted part of a parameter that the body keeps (a made value, a function value, a join, the result) seeds the parameter (FR-COMP-047 point 7, E416): owned, it gives its parts up and the part moves with its one holder. A keeping place is the same before and after the holders are placed, so the verifier finds the same modes. |
| `last flow` | 428 | A call in the last place: its callee's parameter is owned when it is given a value the caller owns (R2), so an edge from the caller's parameter it is read from; and, given the parameter itself, the edge back as for any call. |
| `last edges` | 435 | Adds the edge from the caller's parameter that a value read from a parameter comes from, or a seed when there is none. |
| `direct param` | 440 | The position of a counted parameter given as it is, not a part of it. |
| `param node` | 446 | The node of parameter j of the function of a name, if the program has it. |
| `edge added` | 451 | The flow with an edge added. |
| `param owned` | 456 | Whether parameter j of a function is owned. A name the program does not have is reached as a value: it keeps everything. |
| `mode at` | 465 | The one reading of a mode: place j of the modes of a function (`modes of` gives every function of the program a mode for each of its parameters). A place past them is a call with more arguments than the function takes: `mode faults` says it, an internal error of the stage, so what is read here then builds nothing. |
| `mode faults` | 472 | Every place of a call of a function of the program for which the function has no mode. |
| `mode missing` | 475 | The fault of a call that gives a parameter the function called does not have. |
| `mode places` | 481 | The pairs of function name and parameter number that the calls of a body give a value to. |
| `modes here` | 486 | The places of one form whose mode it reads: the operands of its right side, those of a call that ends the body. |
| `by modes` | 496 | The pairs of function name and parameter number among a list of positions. |
| `mode of place` | 499 | The pair of function name and parameter number of a position, when it is one given to a function of the program. |
| `fn modes` | 505 | The modes of the parameters of the function of a name, none if there is none. |
| type `CountEnv` | 517 | One walk from the end of each path to its start gives the variables used after each point. A variable that is a holder and is not used after a point is let go there, unless the point gave it to a place that keeps it: that is its move. A value given to a place that keeps it while it is used after, or read from another, gets one more holder first. A `Jump` is followed by the code of its join, so the variables its join uses are used after it; `Join` code holds no loop, so one walk is exact. |
| `counted function` | 519 | — |
| `holder kind` | 528 | How a variable holds its value, in the environment of the function being counted. |
| `keeps value` | 531 | Whether a position keeps the value it is given, as a parameter of a function of the program does by its mode. |
| `counted body` | 548 | The body with its holders counted, with the set of places used from its start. |
| `counted let` | 558 | — |
| `counted end` | 575 | The last operation of a path: what it is given gets its holders first, then what dies here is let go, then it runs. A call of the runtime in the last place only reads what it is given, so a value it reads that dies there is let go after it: the call is made, its value bound, the value let go, and its result returned. (A function of the program called in the last place keeps what the caller owns, R2, and stays the last act.) |
| `end let go` | 584 | The last operation of a path with the values that die there let go; a call of the runtime has its value bound, the values let go, and the value returned. |
| `counted switch` | 591 | A choice: a holder used before it and not in an arm is let go first in that arm. |
| `counted case` | 599 | A case of a choice with its holders counted, and the places used from its start. |
| `other counted` | 604 | The default of a choice with its holders counted, with the places it uses, as a list of zero or one result. |
| `case live` | 610 | The places used by a counted case. |
| `body live` | 613 | The places used by a counted body. |
| `case dying` | 616 | A case with the values used before the choice but not in it let go at its start. |
| `other dying` | 619 | The default of a choice with the values used before the choice but not in it let go at its start, when there is a default. |
| `dying in` | 623 | The holders used before a choice that the arm does not use. |
| `counted join` | 628 | A join: its parameters are holders; one its code does not use is let go first there. What its code uses, but its parameters, is used after every jump to it. |
| `joined live` | 637 | The places used by the code of a join, taken for a jump to it. |
| `join label of` | 642 | The label of a row of the table of joins. |
| `kept vars` | 646 | The counted variables given to places that keep them, once for each place. |
| `kept var` | 649 | The variable given to a place that keeps it, when it is a holder or a borrower of a counted value. |
| `given moved` | 659 | The holders given to a place that keeps them and not used after: each moves at one of its places.; a set of places. Why a set: an operation of n places (a list of n values written out) asked each place in a list of the others, n squared for one statement (FINDINGS E475, the wide tree: the counts of a list of 2 000 and 4 000 pairs 210 and 785 ms). |
| `moved once` | 662 | Adds a holder to the moved ones when it is owned, not used after and not clashing; the set keeps each once. |
| `holders added` | 720 | One more holder for each place that keeps a value, but the one each moved value moves at. One walk of the places kept with the set of the moved ones still to meet: the first place of each moved value is passed over. |
| `holder once` | 724 | A place kept is one more holder, but the first time a value that moves is kept: it moves there, and leaves the set. |
| `without once` | 729 | The list without its first occurrence of a place. |
| `dies here` | 735 | Whether an owned value is not used after a point and is not moved there (a set). |
| `decs before` | 738 | The body with a count taken off each of the places before it. |
| `incs before` | 741 | The body with a count added to each of the places before it. |
| `parts taken` | 750 | Parts read from a value that cannot change, each given one more holder just before an operation, and the value let go just after it: when the operation reads nothing else of that value, the value gives its parts up before the operation in one step (`Unpack`). With one holder its block is free and the parts move out; with more, the parts get one more holder each and the value one less. |
| `inc run` | 758 | The variables given one more holder in a row, and what follows them. |
| `taken next` | 769 | Turns the holders added before an operation and the values let go after it into one step that unpacks a value, when the operation reads nothing else of it. |
| `taken where it ends` | 783 | The parts taken by the end of a body, a statement that is no `Let`: the values let go before it, given up as one step when nothing else reads them. |
| `dec run` | 789 | The values let go in a row at the start of a body, and what follows them. |
| `unpacked` | 803 | For each value let go after the operation whose parts got a holder before it, and that the operation reads nothing else of: one `Unpack`. What is left of the holders given and of the values let go stays as it was. |
| `unpack one` | 806 | For one value let go, the unpack of its parts when some got one more holder and the operation reads nothing else of it, with the shape of its block and the numbers of the parts it takes; otherwise it stays let go. |
| `one per part` | 835 | One place for each part: an `Unpack` gives a part one holder, so a second place of the same part keeps the holder it was given (an `Inc`). |
| `holders left` | 843 | The holders given that an `Unpack` does not stand for: each part it takes stands for one, and a place given two holders keeps the other. |
| `first removed` | 847 | A list with the first place equal to the one given left out. |
| `in block of` | 816 | Whether a place given a holder is a part of the block of the value let go. |
| `number of part` | 823 | The number of a part among the parts of its block: one, or none for a place that is no part of a block. |
| `shape of part` | 828 | The shape of the block a part lies in: one, or none for a place that is no part of a block. |
| `read apart` | 855 | An atom the operation reads is apart from the value: not read from it, or read from one of the parts it gives up. |
| `chain apart` | 859 | — |
| `reused` | 875 | A value let go whose number of parts is known (made here, a case of a choice on it, or taken apart as a constructor, whose shape says its parts) keeps its block when the operations that follow it, up to the next choice, join or end, make a constructor of that many parts: that value is made in it (`Reuse`). Else it is let go where it was, at its last use (FR-COMP-002 point 2): no block is kept past a point where no value can take it. The parts of a constructor are told by `arity`. |
| `size unpacked` | 903 | The number of parts of a value taken apart: known before, or the parts of the constructor its shape names (a value of a type of one constructor is taken apart with no choice before it). |
| `case known` | 911 | The sizes with the number of parts of a value, when a case tests its constructor. |
| `makes ahead` | 959 | The constructors of n parts the operations make up to the next choice, join or end. |
| `size of pair` | 970 | The size of a pair of place and size. |
| `pending of size` | 973 | The place waiting with the given size of block, if any. |
| `pending without` | 979 | The waiting places without one place. |
| `pending let go` | 982 | The body with the waiting values let go before it. |
| type `RunLet` | 993 | A part of a constructor or a tuple that cannot change is read right after the `Let` that binds its value, or at the start of its run of `Let` when the value comes from before the run. A read changes nothing, so the body computes the same; and the last use of the value then comes before the operations that take its parts, so `parts taken` finds each part given a holder and the value let go around one operation, and the value gives its parts up (`Unpack`): a list held in a field of a value of one holder grows in place. A run ends at the first statement that is no `Let`: a part read in an arm stays in it, where the shape of the value is known. |
| `reads first` | 995 | — |
| `let run` | 1007 | The `Let` that open a body, and the statement that ends them. |
| `read source` | 1018 | The value a `Let` reads a part of that lies in its block, when it reads one. |
| `is part read` | 1025 | — |
| `read unbound` | 1031 | A read whose value is bound before the run. |
| `read placed` | 1034 | — |
| `reads of` | 1042 | The reads of parts of the value bound at q, in tiers: its own parts in their order, then the parts of those parts; each value is read for the last time before any of its parts is read. |
| `reads in tiers` | 1045 | — |
| `reads on` | 1050 | The reads of the parts of the value bound at q, in their order. |
| `run let of` | 1053 | The `Let` of a pair of a value and a read of its part. |
| `cancelled` | 1057 | — |
| `own function` | 1063 | The function with its parts read first, its holders counted, parts taken, blocks reused and the holders added and taken back at once removed. |
| type `Giving` | 1086 | A value with a holder of its own whose parts the run reads gives every counted part up in one `Unpack`, right after the last statement of the run that reads it or a value made holding it (a function value, a value made of it): each part takes there a place of its own (`Unpacked`) that holds the word of its first read, not read again (a part of a value that lives cannot change, 16 R9; reading it again wrote the same load twice), and every later read of a part reads that place. The parts are then values like any other, and the one rule of this stage (`counted body`) places their holders: a part taken once is moved, a part taken twice gets one more, a part read after it was taken keeps its holder to its last read, a part read by nothing is let go at once. Before the `Unpack` the parts are borrowed from the value, which is alive. Not given up: a value read after the run, one its last read gives away, one whose holding value is read after the run. A list in a field of a value of one holder then has one holder when it grows. One walk finds the last reads, one walk writes the run. `outside`: what the code after the body reads (the code of the joins it jumps to). The places given up take the same names on every path, since the facts of a place hold on every path. |
| type `PartRead` | 1090 | A read of a part in the run: its place, the number of the part, whether it holds a count, and the statement that reads it. |
| type `LastRead` | 1097 | The last read of a place in the run: its statement, and whether that read gives the value away. |
| `parts given` | 1099 | The body with the parts each statement gives up placed after it; `joins` holds, for each join around, the places its code reaches. What the code after the run reads (`reads past`) is read once for the run, not once for each of its lets (FINDINGS E476: the same error as `mark function`, a value of the run read again in the function given to `map`). |
| `held apart` | 1122 | A counted part of a value with a holder of its own, read into a place, where the code after the run reads both past its first step: the place takes a holder of its own at the read (`MayChange`), so the value may be given away whole by one step while the place is read by a later one; an end that reads both at once (a call in the last place) needs none. |
| `outlived` | 1127 | Whether such a read outlives its run: the place counted, the value owned, and both read after the run. |
| `reads past` | 1135 | What the code after a run reads past its first step: what follows a statement, the body of a join past its first step and the code of the join, each case of a choice; what the join reaches for a jump; nothing for a return, a call in the last place or a stop. |
| `given kids` | 1145 | The statements inside one: a join walks its code with the joins around, and the rest with the places its code reaches added (E419). |
| `places reached` | 1158 | The places a body reaches: those after its runs, and those of the joins it jumps to. |
| `label jumped` | 1161 | The labels a body jumps to. |
| `join reads` | 1173 | The places reached by the joins a body jumps to. |
| `named body` | 1178 | — |
| `holders noted` | 1185 | The values made in the run holding a value whose parts it reads, by that value: a statement that keeps the value at a place that does not give it away (a function value, a value made of it). |
| `holder noted` | 1188 | — |
| `last noted` | 1199 | The last statement of the run that reads each place, and whether a read there gives it away. |
| `last put` | 1202 | — |
| `place put` | 1215 | A place given a value, in place of the one it had. |
| `value order` | 1220 | Each value whose parts the run reads, with those reads, in the order of its first read: the value a part lies in comes before the part. |
| `value first` | 1225 | — |
| `value point` | 1239 | A value whose last read in the run keeps it gives every counted part up after that read. A value whose last read gives it away gives up, just before that read, the counted parts read there or later: each takes a holder of its own, so the value goes whole to the place that takes it, and no part read keeps it alive past it. |
| `holds own` | 1253 | Whether a value has a holder of its own where the run reads its parts: owned, or a part its value gave up, wherever its own parts were read. Why: a read of its parts before the point where it was given up reads a value still held by the value it lies in, borrowed; what decides is the place given, not the order of the reads (law 4: no order that decides). Why not "given up before the first read of its own parts", the rule before: `reads first` puts the reads in tiers for each value read from before the run, so the second part of a value is read after the parts of its first part, and that first part, given up after them, never gave its own parts up: the list in a record in the value of a combinator was copied at every round, the square (FINDINGS E483). |
| `holder point` | 1262 | The statement after which a value has a holder of its own: the point where the value it lies in gave it up, or 0 for a value owned from the start of the run. A part gives its own parts up no earlier than that point. |
| `given at` | 1271 | The value gives the parts held up after a statement: the point, and the place of each part given up there: that of the first read of each part. Why: the other reads of a part are renamed to the place of the first (`value given`); were they values of their own, a part read twice would be unpacked twice at the same place given, which the verifier of M refuses ("defined twice on one path", the first build of the rule of FINDINGS E483). |
| `outliving point` | 1278 | A value given away at a statement gives its parts up just before it, when that is no earlier than the point where it took its holder. |
| `part outlives` | 1284 | Whether a place of part j is read at statement `at` of the run or later, or after the run. |
| `read from` | 1287 | — |
| `later at` | 1292 | — |
| `last of` | 1297 | — |
| `given let` | 1306 | One statement of the run, its reads of parts given up before it renamed; then, for each value that gives parts up after it, each of those parts in a place of its own holding the word of its first read (`Use`), and the `Unpack`. The values of one point give up in the order of their first read, so a value comes before the parts it gives, and a part given up at the point where its value gives it unpacks the place it was given. |
| `part again` | 1330 | The place a part given up takes at the `Unpack`: the word of its first read when the value is owned or the read came after the value took its holder; else the part read again from the place given. Why: a first read made before borrowed through the value it lay in, which the counts may let go between its `Unpack` and that of the part (a fold over pairs read from a list: the pair is let go there, and the word of the list was read after it, FINDINGS E483); a part of a value that lives cannot change (16 R9), so the word read again is the same. Why not always read again: a read after the holder already holds the word, and a second load is work the program does not need. |
| `value given` | 1311 | — |
| `first of part` | 1336 | The place of the first read of the part a read reads. |
| `place named` | 1342 | A place, or the name it took. |
| `atom named` | 1347 | — |
| `read table` | 1358 | Every read of a part in the run, by the value it reads from, in their order: one walk of the run, so a value asks only the reads of its own parts. |
| `read noted` | 1361 | — |
| `listed put` | 1369 | A bucket of a table of lists by place with one more item put first in the list of x. |
| `listed at` | 1374 | — |
| `reads at` | 1379 | — |
| `first reads` | 1383 | The first read of each part of x, in their order. |
| `first kept` | 1386 | — |
| `block read` | 1392 | The value a part read reads from, and the shape of its block. |
| type `HeldState` | 1406 | On every path each holder is given away or let go exactly once, and no value is read after its last holder let it go: a leak or a double free is found at build time, at the function that has it. What a path holds is a number of holders for each variable; a jump gives its join the holders it has, and every jump to one join must give the same. A value marked `Sole` is no part of another value, no borrowed one, and got no holder on any path to it (16 R13): the variables given one more holder are kept for each path, and a join starts with those of all its jumps. |
| `owned faults` | 1408 | The faults of the holders of a function: values leaked or let go twice, read after let go, or marked sole when they are not. |
| `holder born` | 1414 | The counts with one holder for a variable that is an owner. |
| `holder made` | 1421 | A `Let` gives its place a holder when its right side makes a value: a part read borrows from its block, and a part an `Unpack` gives gets its holder there. |
| `held count` | 1428 | How many holders of a place the path holds, zero if none. |
| `holders set` | 1433 | The counts with a place given a number of holders. |
| `held walk` | 1438 | Walks a body counting the holders on each path and gathering the faults found. |
| `held arm` | 1457 | An arm of a choice starts from what the path held before it; what it finds is kept. |
| `sole checked` | 1462 | A `Reuse` or an `Unpack` marked `Sole` of a part, of a borrowed value, or of a value given one more holder on this path is a fault. |
| `sole fault` | 1487 | The state with the fault of a place marked sole that is a part of another value, borrowed, or given one more holder. |
| `upped by` | 1494 | The places given one more holder, with the place an increment is of added. |
| `joined upped` | 1498 | The places given one more holder on the jumps to a join, as they have been joined. |
| `upped label` | 1503 | The label of a row of the table of upped places. |
| `held given` | 1509 | The holders an operation gives away, the values it reads, then the holders it adds. |
| `held spot` | 1516 | The state after an operation takes one atom: a holder is given away when the position keeps it, else the value must be alive; faults are added otherwise. |
| `is alive` | 1528 | A value is alive when a holder of it is held, when the caller holds it (a borrowed parameter), or when the value it is read from is alive; a value read from a place that holds no count is a word, which no holder lets go (a truth value held as a counted member, ADR-0039). |
| `rhs gains` | 1537 | The holders an operation adds: one more for `Inc`, and the parts `Unpack` gives. |
| `held ended` | 1561 | The state with a fault for every value still held at the end of a path. |
| `held kept` | 1564 | The places that still have holders in the counts. |
| `row of counts` | 1567 | The counts of a row of the table. |
| `kept pair` | 1570 | The place of a pair of place and count when the count is not zero. |
| `held jumped` | 1576 | A jump: the first jump to a join tells what its code starts with; another must give the same. |
| `upped joined` | 1583 | The variables given one more holder on the paths of all the jumps to a join so far. |
| `join state of` | 1589 | The counts a join starts with, from the first jump to it, if there has been one. |
| `joined at` | 1594 | The label of a row of the table of join counts. |
| `same holders` | 1597 | Whether two counts hold the same number of holders for every place. |
| `holders apart` | 1600 | The places whose number of holders differs in two counts. |
| `consumes` | 541 | Whether a place may let its value go or change it while the operation runs: an entry that takes it, a function that owns its parameter. (A value made, a function value, a join keep theirs whole; `Unpack` reads the parts it names, then lets the value go.) |
| `clashing` | 668 | The values a place of the operation consumes (`consumes`) and another place reads. A set, as are the values read. Why a set: an operation of n places (a list of n values written out) asked each place in a list of the others, n squared for one statement (FINDINGS E475, the wide tree: the counts of a list of 2 000 and 4 000 pairs 210 and 785 ms). |
| `clash of` | 673 | A place consumed that another place reads joins the set. |
| `vars read` | 681 | The values an operation reads at the places that do not keep them, with the values a part read there is taken from: a part lives as long as its value. (a set) |

**Parts read first.** `reads first` puts each read of a part of a constructor or a tuple that cannot change right after the `Let` that binds its value, before `counted function` gives the holders. A read changes nothing. The last use of the value then comes before the operations that take its parts, so `parts taken` finds the part given one more holder and the value let go around one operation, and gives the parts up (`Unpack`): a list in a field of a value of one holder, or the first of a pair given back by a call, grows in place instead of being copied at each step. The lexer, the layout of the reader, the slots of stage 9 and the encoder each grew such a list once per token, statement or instruction; each step copied it, so the build was quadratic in the length of a function. Not chosen: a pass that moves the `Dec` of a value earlier (the part read after the operation still keeps the value alive); a rewrite of each such function to carry its list apart from the record (the same fault would come back in the next function written this way, law 4). A read inside an arm stays there: the run ends at a `Switch`, so a part is read only where the shape of its value is known. When the parts of one value go to several operations, or a part is read after another is taken, the value is let go only after the last of them, and a part it still holds has two holders when it grows. So `parts given` opens, before the holders are placed, a value of one holder whose parts the run reads, right after the last statement that reads it or a value made holding it (a function value that reads a field, say): the parts are read again there into places of their own, and one `Unpack` gives each counted part its own holder, and the parts are values like any other, so `counted body`, the one rule that places holders, moves a part taken once, gives one more to a part taken twice, keeps a part read after its taking to its last read, and lets a part read by nothing go at once. Two reads of one part are one value, the later reading the first. Not chosen: a second walk over the code already counted that moves the holders of the parts by hand (it was written, and each new shape of code broke it: two names of a part, a part read after it was taken, a part taken twice; law 3, one rule for holders).

**Parts of parts.** A part given up by its value has one holder from the `Unpack` on, so it is a value like the one it lay in: when the run reads its parts after that point, it gives them up in turn after its own last read (`holds own`: owned, or given up, wherever its own parts were read; `holder point`: no earlier than the point where it was given up; `GivenAt` keeps the place of each part given up with its statement). A read of its parts before that point reads a value still held, borrowed, so the order of the reads never decides (FINDINGS E483). For that point to come before its parts are read, `reads first` puts the reads in tiers (`reads in tiers`): the parts of a value, then the parts of those parts, so each value is read for the last time before any of its parts. A list in a record in a record then grows in place: the state of a fold of the reader (`Bounds` in the result `Out` of a combiner), or of a user program that writes the same shape (FINDINGS E469). Not chosen: the reads depth first with a second walk that opens a part after its own reads (its parts would already have been read, borrowed, from the value still alive, and a copy made at the growth, the fault itself); a rule for one depth (a record in a record in a record would copy again, law 4). Values are taken in the order of their first part read (`value order`), so the value a part lies in is decided before the part.

## `lib/middle/opt/holders.ridgun` (322 lines)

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
| `less once` | 183 | The atoms of a list, each atom of a second list taken out once. |
| `without first` | 186 | A list without the first atom equal to the one given. |
| `atom unheld` | 192 | The variables of one holder, less the variable of an atom. |
| `holder takers` | 201 | The atoms an operation gives a holder of: the places that take one (`rhs positions`) and those given one more (`added holders`). |
| `takes holder` | 204 | Whether a place takes a holder: a value kept, an entry that takes it, a parameter that owns it. |
| `added holders` | 214 | The atoms an operation gives one holder more: that of an `Inc`, and those given to an entry of the runtime, which may give back what it is given with one holder more (`value copied`, E422). |
| `out marked` | 273 | An output of a loop the build knows the holders of: a block renewed of one holder needs no test; a write in place into a tensor of one holder is apart from every tensor but itself. |
| `sole born` | 240 | A variable bound to a value made here, or to the new result of a function, has one holder; so has the block a value of one holder gave up. |
| `fresh name` | 265 | Whether the function of a name has new results. |
| `sole marked` | 282 | The right side with a reuse or unpacking of a value of one holder marked sole. |
| `sole calls` | 309 | For each parameter of a function of the program that keeps its value: whether it is given a variable of one holder. |
| `sole call fact` | 312 | The fact of one call position: its function, parameter and whether the atom given has one holder, when the function keeps that parameter. |
| `sole atom` | 320 | Whether an atom is a variable of one holder. |

## `lib/middle/opt/identities.ridgun` (436 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `InView` | 31 | What is known on a path: the value each variable was made by, the atom read in place of a variable, the constructor a choice found a variable to have, the value and position each part that cannot change was read from, the joins one jump reaches, with their parameters and code, the number of jumps to each label (counted once for each round, in one walk), and how each variable bound so far is held. |
| `simplified program` | 33 | The program with every function simplified. |
| `simplify function` | 36 | — |
| `param let` | 40 | A parameter of a join or a copy bound to the atom given for it. |
| `held given` | 44 | The view with how each of the variables is held. |
| `type of held` | 47 | — |
| `atom held` | 52 | How an atom is held: a variable as it was bound; a number a word; unit; any other constant a counted value. |
| `atom placed` | 62 | The rest with atom a read in place of q when the two are held alike; else q bound to it. |
| `atom known` | 68 | The atom read in place of an atom on this path. |
| `known values` | 75 | One walk from the start of each path: every identity that holds on the path is applied. |
| `known let` | 94 | — |
| `atoms given` | 187 | Each place read as the atom given for it from here on. |
| `part in view` | 201 | Part k of a value built in view by a constructor or as a tuple: the atom it was built with. |
| `part noted` | 193 | A part of a constructor read is in view by the value and the number it was read from. |
| `closure called` | 238 | A function value built in view and given every argument its function takes: a call of it, with what it took from around it first. |
| `takes all` | 244 | Whether the function of a name has exactly the given number of parameters. |
| `rebuilt from` | 254 | A value built by constructor s from parts 0 to n - 1 of one value, in order, all of them, that is known on this path to be built by s: that value. A part that can change was read with a holder of its own, so it is not a part in view and the value is a new one (FR-COMP-037). |
| `all parts of` | 262 | Whether the atoms are the parts 0, 1 and on of one value, in order. |
| `known switch` | 274 | A choice on a value whose constructor is known on this path, among cases that each test a constructor, is its arm; a case of another test (a truth value, a number) says nothing a constructor answers, so the choice stays. The cases of M cover every value, so the last case of a choice with nothing for the rest is that rest: it needs no test, and a choice left with one way out is that way. Each arm knows the constructor it tests. |
| `tests ctor` | 282 | — |
| `ways out` | 294 | A choice whose cases cover every value reduced: its last case is the rest when no default is given, and a choice with one way out is that way. |
| `ctor in view` | 301 | The constructor a variable is known to have on this path, if the atom is a variable with one. |
| `case chosen` | 305 | The body of the case that tests a given constructor, else the default. |
| `known case` | 312 | A case with its body simplified, knowing that the value tested has the constructor the case tests. |
| `opened code` | 317 | — |
| `once label` | 322 | — |
| `jump counts` | 326 | The number of jumps to each label of a body, in one walk. |
| `jump at` | 329 | The label a form jumps to, when it is a jump. |
| `jump counted` | 333 | The table of jump counts with one more jump to a label. |
| `jumps to` | 340 | How many jumps there are to a label. |
| `label of count` | 343 | The label of a pair of label and count. |
| `count of label` | 346 | The count of a pair of label and count. |
| `unused values` | 352 | One walk from the end of each path: a `Let` whose variable is read nowhere after it, and whose operation cannot act, is not made. |
| `reads below` | 357 | The body with each value nobody reads, made by an operation that cannot act, removed, and the places read from its start. |
| `read case` | 376 | A case with the values nobody reads removed, and the places it reads. |
| `other read` | 381 | The default of a choice with the values nobody reads removed, and the places it reads, when there is one. |
| `case of read` | 387 | The case of a pair of case and places. |
| `case reads` | 390 | The places of a pair of case and places. |
| `other of read` | 393 | The body of the first of the default results, if there is one. |
| `body reads` | 397 | The places of a pair of body and places. |
| `atoms read` | 400 | The places with the variables among the atoms added. |
| `atom read` | 403 | The places with the variable of an atom added, if it is one. |
| `cannot act`, `row cannot act` | 256 | An operation that makes a value and does nothing else: no call, no row of the registry that acts or may stop the run (its row says it, 16 R6), no write, no read that can stop the run. |
| `folded` | 131 | Row k given two whole numbers: when its row is carried out by an operation of words, the number that operation gives, as the program would compute it (16 R6). Only operands small enough that the result is a word, whatever they are, are folded: no fold can overflow, here or there. |
| `word folded` | 146 | — |
| `summable` | 170 | Two numbers whose sum and difference are words: each of at most 61 bits and a sign. |
| `multipliable` | 174 | Two numbers whose product is a word: each of at most 31 bits and a sign. |
| `within` | 177 | — |
| `half word` | 180 | — |
| `half product` | 183 | — |
| `cannot act` | 409 | An operation that makes a value and does nothing else: no call, no row of the registry that acts or may stop the run (its row says it, 16 R6), no write, no read that can stop the run. |
| `row cannot act` | 433 | A row of the registry that neither acts nor may stop the run. |

## `lib/middle/opt/opening.ridgun` (156 lines)

| Function or type | Line | What it does |
|---|---|---|
| `open bound` | 22 | The forms a body may have and still be opened at its calls (16 OPT-001: a leaf, a tuple given back, the step of a list): the one number this pass reads. |
| type `Copy` | 27 | What a copy reads: the number of its site, the join its result goes to (none at a call in the last place), and the type of that result. |
| `site copied` | 109 | The body of a function as a copy at a site, each parameter bound to the atom of the call as the function holds it (the identities read the atom in its place when the two are held alike). |
| `copy bound` | 114 | — |
| type `OpenEnv` | 31 | What the walk of one function reads: the program with the callees opened so far and the functions that are in a cycle. |
| `calls opened` | 33 | The program with each call of a small function in no cycle replaced by a copy of its body, callees first. |
| `cyclic parts` | 39 | A function is in a cycle when its component has more than one function or it calls itself. |
| `cyclic mark` | 44 | — |
| `opened in` | 49 | The walk of one function: each call that may be opened is replaced by a copy of its callee, and the program takes the new body. |
| `copies made` | 57 | One walk of a body: each call that may be opened becomes its copy; `n` numbers the sites. |
| `copies of cases` | 85 | The cases of a choice with the calls opened in each, with the numbering of sites carried through. |
| `copies of other` | 92 | The default of a choice with the calls opened in it, when there is one, with the numbering of sites carried through. |
| `may open` | 99 | The function of a name, when a call of it may be opened. |
| `copied` | 118 | The body of a function as a copy at a site. |
| `copy place` | 133 | A place of the copy is under its site; a value nobody reads stays so. |
| `copy param` | 150 | A parameter of a function copied at a site: its place in the copy, with the same type. |
| `copy atom` | 154 | A variable reads its place in the copy. |

## `lib/middle/opt/rounds.ridgun` (349 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `ParamRole` | 26 | What each self call gives a parameter: the parameter itself, a value of it and constants alone, or a value the body makes. |
| `fused program` | 28 | The program with each function that calls itself only in the last place split into an entry and a round when that gains, the others unchanged. |
| `recursion shape` | 32 | For each parameter, its role in the self calls of the function. |
| `role at` | 38 | What every self call gives parameter i of a function: itself, a value of it and constants, or a value the body makes. |
| `let made` | 46 | The variable a let defines with its right side, as a list of zero or one pair. |
| `made place` | 50 | The place of a pair of place and right side. |
| `made rhs` | 53 | The right side of a pair of place and right side. |
| `counted from` | 59 | A value of q and constants alone: q, a part of it, or, for a word, an operation whose operands are such values or constants. An operation on a counted value gives a new value (every result of the runtime is new): a state. |
| `is constant` | 73 | Whether an atom is a constant of the program, not a variable. |
| `self calls` | 83 | The arguments of every call a function makes of itself. |
| `self call at` | 86 | The arguments of a call a form makes of the function itself, in the last place or not. |
| `only tail` | 99 | Whether every self call is the last act, and no value of the function itself is made in it. |
| `not last self` | 102 | The mark of a form that calls the function itself not in the last place or makes a function value of it. |
| `entry and round` | 116 | The function, or its entry and its round when every self call is last and a state is counted or a part can be read once. |
| `paired roles` | 123 | The roles of the parameters of a function, each with its parameter. |
| `state counted` | 127 | Whether a parameter is a state each round makes anew and is held as a counted value. |
| `same places` | 131 | The places of the parameters that every self call gives back unchanged. |
| `same place` | 134 | The place of a parameter whose role is the same, as a list of zero or one place. |
| `read once` | 140 | The parts read at the start of the body, before any choice, from parameters that stay the same or from parts read so: each round reads the same word, which cannot change. |
| `entry of` | 152 | The entry: the body, whose self calls go to the round with the parts read once. |
| `round of` | 156 | The round: the parts read once are parameters, and its self calls go to itself. |
| `without reads` | 159 | The body without the lets at its start that read the parts moved to the entry. |
| `calls sent` | 171 | Every self call of n sent to `to`, with the parts read once after its arguments. |
| type `RoundCost` | 183 | For a function that calls itself, what a round pays beyond its own work, each with its place: the self call is not the last act; a call of a function that was not opened; an application of a function not known; a block reserved (a value made that took no block); a holder asked at run time. An empty list is "one loop". The driver prints it; no stage does. |
| `round costs` | 189 | For each function that calls itself, what a round pays beyond its own work. |
| `told costs` | 196 | What `ridgunc steps` tells: each function of the file that calls itself, with what a round pays in the program of the build when the build reaches it, else in the program of every function of the file (E427). |
| `built costs` | 201 | The costs of a function in the program of the build, or those given when the build does not reach it. |
| `first costs` | 204 | The costs of the first line found, or those given. |
| `costs of a round` | 208 | What a round of a function pays, gathered from every form of its body. |
| type `RoundPaid` | 187 | What the paths of a body pay: whether one reaches a call of the function itself, and what the statements on such paths pay. |
| `round paid` | 212 | The walk of a body: a statement pays when its path goes on to a call of the function itself; an arm that ends otherwise is the last round and pays once; a jump reaches the call when the code of its join does (E423). |
| `join reaching` | 226 | The joins whose code reaches the call, with one more when its code does. |
| `let paid` | 233 | A statement with the path after it: paid when it is the self call or the path reaches one. |
| `paid arms` | 238 | The arms of a choice: reached when one of them is, with the costs of those that are. |
| `is self` | 241 | A name of the function or of its round. |
| `self called` | 244 | Whether a right side calls the function itself. |
| `rhs paid` | 280 | What one statement pays, by its right side: a self call not last, a call of another function, an application, a block made, a holder asked. |
| `round line` | 320 | One line for a function that calls itself: "one loop", or what each round pays and what to change. |
| `step line` | 327 | One line of `ridgunc steps`: `name: taken`, or `name: not taken: ` and the first reason, the name as written (FR-COMP-036 point 8, E409). |
| `name as written` | 332 | The name of a function of M as the program writes it: a row by its words, a round by its function. |
| `cost text` | 342 | The sentence that says one cost of a round and what to change. |
| `applied value` | 269 | A function value applied: the place that holds it. |

## `lib/middle/opt/specialising.ridgun` (374 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `ParamUse` | 26 | How a variable is read: as the function of an application, as the argument of a slot (a parameter of a function, called or built as a value), or otherwise. |
| type `Slots` | 29 | For each function, by its number, whether each parameter is a slot that may be copied for. |
| type `CopyAsk` | 32 | A copy asked for: the function, the slot, the function value given and how many values it took. |
| type `Sent` | 36 | What the walk of a function finds: its body with each known site sent to its copy, and the copies those sites ask for. |
| `specialised program` | 38 | The program with each call that gives a slot a function value built in view sent to a copy of the callee for that value, and the copies made; unchanged when the walk of the graph of calls broke its rule. |
| `specialised in` | 45 | The same, given the part of the graph of calls of each function. |
| `sent at` | 53 | The function of number k with its known sites sent to their copies, and the copies they ask for. |
| `body sent` | 58 | The program with a function's body replaced by the one whose known sites are sent to their copies. |
| `asks of sent` | 62 | The copies a walked function asks for. |
| `applied slots` | 67 | For each function, which parameters are slots to copy for: the greatest set that is only applied or handed on to a slot of the same symbol, found from the slots of the start by one walk (`slots held`). |
| `uses key` | 74 | The number of a function in a row of the table of uses. |
| `uses row` | 77 | The uses of the parameters of a function in a row of the table of uses. |
| `first slot` | 81 | A slot to start from: read at least once, and only applied or handed on. |
| `slots held` | 91 | The slots that stay: the greatest set inside the slots of the start where each slot a slot is handed to is of a function whose code the run does not choose, and stays. A slot closes when one it is handed to is closed, so the slots that close are those that reach a slot closed at the start along the edges `handed to`, found by one walk of those edges backwards, each slot closed once: each slot and each use once. Why: a round over every slot until none closed took one round for each function of a chain of calls that hands a value along, a square in the length of the chain (a chain of 750 and 1 500 functions: the first round of `specialise` 170 and 617 ms, FINDINGS E480). Why not the rounds with a list of the slots that changed: the walk is that list, written once. |
| type `SlotWalk` | 100 | The slots of every function as numbers: each slot open at the start, the slots handed to each, by the slot handed to (the edges backwards), and the slots the walk starts from. |
| `base put` | 103 | The number of the first slot of each function, in the order of the rows. |
| `row edges` | 107 | The slots of a function, each with the uses of its parameter. |
| `slot edges` | 113 | A slot open at the start is open, with its uses; one closed at the start starts the walk. |
| `use edge` | 121 | A use of a slot: applied, nothing; handed to a slot of a function whose code the run does not choose (16 R7: `pieces` hands the piece back to `halves`), an edge back from that slot; anything else starts the walk from it. |
| `handed target` | 131 | The number of the slot handed to, when its function is of the program, has no variant for a processor and has that parameter. |
| `closing` | 141 | The walk: each slot taken from the list is closed, and each open slot handed to it closes and joins the list. |
| `row walked` | 148 | The row of a function after the walk: each slot open when its number is. |
| `fed slots` | 157 | The slots of functions of its own part of the graph of calls that a function gives a value that is none of its parameters: such a slot changes from call to call, and a copy would ask for a copy for each value made again, so it is no slot to copy for. |
| `fed from outside` | 164 | Whether a use hands a place that is none of the parameters to a slot of a function of the part of the function. |
| `one part` | 171 | Whether two functions lie in one part of the graph of calls (`call parts`). |
| `handed slot` | 178 | The function and slot a use hands a place to, as a list of zero or one pair. |
| `slot closed` | 182 | The slots with parameter j of a function no longer a slot. |
| `row cleared at` | 187 | The list of flags with the one at position j set to false. |
| `slot open` | 193 | Whether parameter j of function k is a slot still. |
| `param uses of` | 197 | For each parameter of function k, how it is read. |
| `uses at place` | 204 | How a parameter is read, each use of its place in the function. |
| `used place` | 207 | The place of a pair of place and use. |
| `use of pair` | 210 | The use of a pair of place and use. |
| `form uses` | 213 | How the first form of a body reads the variables it is given. |
| `rhs uses` | 225 | How a right side reads its variables: applied, handed to a function of the program or read otherwise. |
| `handed uses` | 250 | The variables of a list of arguments, each handed to its parameter of a function. |
| `read else` | 255 | The variables of a list of atoms, each read otherwise. |
| `read place` | 258 | The variable of an atom as read otherwise, none for an atom that is no variable. |
| `sites sent` | 265 | One walk of a function with the function values built in view: a call or a value built that gives a slot one of them goes to its copy. |
| `sent walk` | 268 | The walk of a body with the function values built in view, sending each known site to its copy and gathering the copies asked for. |
| type `SentRhs` | 290 | A right side sent to the copies: the form and the copies it asks for. |
| `rhs sent` | 292 | A right side with its call or function value sent to a copy when it gives a slot a function value built in view, and the copy asked for. |
| `closure seen` | 320 | The table of function values built in view with the place of a closure added, unchanged for any other right side. |
| `sent cases` | 324 | The cases of a choice with their bodies replaced by the walked ones. |
| `sent other` | 329 | The walked default of a choice, if it has one. |
| `known slot` | 337 | The first argument that gives a slot of m a function value built in view: the copy asked for, and the arguments of the copy (what the value took from around it, in the place of the value). |
| `asked name` | 346 | The name of the copy a request asks for. |
| `copies settled` | 352 | Each copy asked for and not yet made is made; the sites in it may ask for others (a lambda it builds), which are made in turn. |
| `copy for` | 364 | The copy of g for a function value of f: the slot is replaced by the values the function value took (parameters of their own, under a site no place of g uses), and the slot is that value built again. |
| `type of held` | 373 | The type of a pair of place and type. |

When you change a function, change its row.

## `lib/middle/opt/loops.ridgun`: the loops fused (06, loops; 16 R10; FR-COMP-031 points 7, 14, 16)

**Why the parts outliving a value given away take their holders before it.** A part read keeps its value alive as long as the part is read (`with sources`). When the value is given away (to a function that owns it, an entry that takes it) and a part read before is read after, the value had one more holder at that place, and the function that took it, finding two holders, copied it to change it: a loop of n steps that reads a number of its state before handing the state on (`until stable`, the lexer, the parser) copied the whole state at each step, n² in all. Now the parts read at that place or later are given up just before it (`value point`, `outliving point`): the value gets one more holder for the `Unpack`, which, finding two, gives each part its own holder and the value one less, so the value reaches the place with the one holder it had. One rule for every value and every part, by the one pass that places the parts. Not chosen: a holder for every part read (Perceus; an `Inc` and a `Dec` for every read of a field of a lent value), a second walk of liveness to find the parts (a second home for liveness), a rule for the measure of `until stable` (a case).

**Why.** `fuse loops` is a line of four: `joined program` (two loops in a row over one space become one when every read or write, in either, of a tensor the other writes is at the element the loop is at and neither takes it whole; a tensor one writes at other places or by index the other does not touch: FR-COMP-031 points 6 and 16. A loop that makes a new tensor, writes one where it lies or folds joins by that one rule; element i of each runs in the order written, which is the result of the statements one after the other; a later loop reads the element an earlier one wrote from the step that wrote it; the writes in place are always kept, the other outputs when the code after reads them), `once program` (each value of a loop is made once: at an element every step runs before any output writes and a step is a function of its operands, so a step that reads the tensor a step before reads at the same place, or applies the same row or cut to the same operands, is that step, and what reads it reads the one before; a sum of one element read n times reads it once, FR-COMP-047; the steps kept are found by a key made of their kind and the steps they read, so a chain of n steps costs n lookups, not n² comparisons), `guarded program` (a write at the elements of a tensor, `a_i = e`, is made apart and copied when the loop reads, at another place, the tensor itself, always, or another tensor, when the run finds it is its block; the holders pass takes the test away where the tensor written has one holder, `out marked`, 16 R6 and R13; a write at the place a value gives writes in the order of the elements, which its reads see, point 14; and the axes are ordered so that the innermost is the one most reads and writes step by one along, R10, except where the order is the meaning: a write by a value, a fold of Reals), then `entry and round` (rounds.ridgun). The block of a tensor read for the last time by a loop that makes a tensor of its kind at the element is renewed by the holders pass (`reused` in counts.ridgun, `Renew`; `known owners` marks it `Sole` when the build knows its one holder). Not chosen: joining in the lowering (it sees one expression, not the statements after it), steps made once in the layout (L sees slots, not the values of steps), a search through every step before for one that is the same (n² comparisons for a sum of n terms), a loop for each statement that writes in place (point 6 is one loop), knowing one holder in stage 8 before the holders are written (a second home for that fact).

**A map of scalar steps.** Before the loops are joined, `mapped program` makes a loop of a map of every axis of a tensor of whole numbers into a new tensor, when its function is a closure of nothing whose body is scalar steps (`scalar body`, ASSUMPTIONS A160): the element read, then the steps of the body. One function says it for every map, and the loop then joins with the loops beside it by the one rule above. A choice in the body computes every arm and takes one value with three rows of the table (`chosen`), since no scalar step can stop the program. Not chosen: a row of three operands for the choice (L takes two operands, and every generator writes the three rows already); a map with threads made a loop (the threads asked for would be lost); a fold made a loop (a loop carries no value from one element to the next).

A step of a loop names the steps before it by their numbers; joined, each is renumbered after the steps of the loops before (`arg renumbered`). A number with no step before it cannot be renumbered: the run is then an internal error of stage 8 at the places of its loops (`run lost`, an `Unlowered` the verifier of M says with the stage and the place), never a step that keeps its old number and reads the value of another (law 5). Not chosen: `list nth or` with the number kept (the program would compute with a wrong value and say nothing).

| Function or type | File | Line | What it does |
|---|---|---|---|
| `joined program` | loops.ridgun | 33 | Two loops in a row over one space are one loop when every read or write, in either of them, of a tensor the other writes is at the element the loop is at, and neither takes such a tensor whole as a number; a tensor one of them writes at other places, or at the place a value gives, the other does not touch. A loop that makes a new tensor, writes a tensor where it lies or folds joins by that one rule. Element i of each loop then runs in the order the loops are written, which is the result of the loops one after the other. The steps of the loop joined are those of each loop in order, a read of an element written before taken from the step that wrote it; its outputs are the writes into tensors that were there and those the code after the run reads (the last one when it reads none: the loop still stops on tensors of other axes); one output is the value, several a tuple whose parts take the places of the outputs. |
| `joined body` | loops.ridgun | 36 | — |
| `run gathered` | loops.ridgun | 41 | — |
| `run joined` | loops.ridgun | 46 | — |
| `joins run` | loops.ridgun | 55 | Whether a loop can join the run before it. |
| `third of run` | loops.ridgun | 66 | — |
| `written here` | loops.ridgun | 71 | The tensors a loop writes at the element it is at: a new tensor at its place, a block renewed, a tensor written at the element. |
| `out here` | loops.ridgun | 74 | — |
| `into here` | loops.ridgun | 83 | The tensor an output writes at the element the loop is at, where it lies. |
| `written away` | loops.ridgun | 105 | The tensors a loop writes at other places than the element it is at, or at the place a value gives. |
| `out away` | loops.ridgun | 108 | — |
| `fresh away` | loops.ridgun | 93 | A new tensor a loop writes in another order of its axes than the space's (the value of a left side with letters, FR-COMP-010 point 2): written away from the element, so no loop that reads it joins. |
| `fresh place away` | loops.ridgun | 96 | — |
| `touches fit` | loops.ridgun | 117 | A loop touches a tensor only at the element it is at, and never takes it whole. |
| `untouched` | loops.ridgun | 120 | — |
| `touched at` | loops.ridgun | 124 | Every place a loop reads or writes a tensor at. |
| `step touch` | loops.ridgun | 127 | — |
| `out touch` | loops.ridgun | 134 | — |
| `taken whole` | loops.ridgun | 144 | Whether a loop takes a tensor whole as a number: an operand of a step, the value of a place, or the value an output writes. |
| `step takes` | loops.ridgun | 147 | — |
| `place takes` | loops.ridgun | 153 | — |
| `arg takes` | loops.ridgun | 159 | — |
| `out takes` | loops.ridgun | 164 | — |
| `into takes` | loops.ridgun | 167 | — |
| `same space` | loops.ridgun | 175 | The space of the run, or that of a tensor the run writes at every element, which has its axes. |
| `Joining` | loops.ridgun | 183 | The steps of the loop joined so far, the value each place the run made has at an element, and the outputs, each with its place and type. |
| `run made` | loops.ridgun | 188 | `first`, `lead`: the place and the loop of the first of the run, whose space and order the loop joined takes. A step that names a step past those before it cannot be renumbered: the run is an internal error of stage 8 at its places, said by the verifier of M (`Unlowered`). |
| `run lost` | loops.ridgun | 203 | — |
| `out lasts` | loops.ridgun | 208 | An output that writes a tensor that was there before the loop: its writes are the effect of the loop, kept whether or not the code after reads its value. |
| `first of out` | loops.ridgun | 215 | — |
| `third of out` | loops.ridgun | 218 | — |
| `part bound` | loops.ridgun | 222 | Output j of the loop joined, at its place, a part of the tuple of them. |
| `loop joined` | loops.ridgun | 231 | One loop of the run joined: each of its steps renumbered after those before, a read of what the run made taken from the step that made it; its output kept with its place. |
| type `Stepped` | loops.ridgun | 227 | The steps of one loop as they join: the value of each in the loop joined, the steps joined so far, and what could not be renumbered. |
| `out kept` | loops.ridgun | 240 | — |
| `outs lost` | loops.ridgun | 245 | — |
| `step joined` | loops.ridgun | 251 | The value of each step of the loop in the loop joined, and the steps joined so far. |
| `step pushed` | loops.ridgun | 260 | — |
| `step renumbered` | loops.ridgun | 265 | — |
| `read renumbered` | loops.ridgun | 271 | — |
| `op renumbered` | loops.ridgun | 276 | — |
| `cut renumbered` | loops.ridgun | 281 | — |
| `place renumbered` | loops.ridgun | 286 | — |
| `value renumbered` | loops.ridgun | 292 | — |
| `args renumbered` | loops.ridgun | 297 | — |
| `args added` | loops.ridgun | 300 | — |
| `arg renumbered` | loops.ridgun | 307 | The value step k of a loop has in the loop joined, when the loop has a step k. |
| `out renumbered` | loops.ridgun | 315 | — |
| `made value` | loops.ridgun | 322 | A tensor written at every element, new or where it lies: the loops after read its element as the value last written there. |
| `value put` | loops.ridgun | 330 | — |
| `once program` | loops.ridgun | 340 | At an element every step runs before any output writes, and a step is a function of its operands: a step that reads the tensor a step before it reads, at the same place, or applies the same row or the same cut to the same operands, has the value of that step. It is not made again, and what reads it reads the step before (a sum of one element read n times reads it once). The steps keep their order; each names only steps before it, so a step of a loop the verifier of M takes is always renumbered, and a loop that is not keeps its steps as they are. |
| `once body` | loops.ridgun | 343 | — |
| type `Valued` | loops.ridgun | 350 | The value each step has in the loop made once, the steps kept, and each step kept with its value, found by its key. |
| `loop once` | loops.ridgun | 352 | — |
| `out listed` | loops.ridgun | 359 | — |
| `step valued` | loops.ridgun | 364 | A step renumbered: the value of a step kept before it that is the same, else a step kept. |
| `step known` | loops.ridgun | 371 | — |
| `step kept` | loops.ridgun | 376 | — |
| `step key` | loops.ridgun | 383 | The key a step is found by: its kind and the steps it reads, so two steps that may be the same have one key, and a chain of steps that each read the one before has a key for each. |
| `place key` | loops.ridgun | 389 | — |
| `arg key` | loops.ridgun | 395 | — |
| `guarded program` | loops.ridgun | 410 | A write at the elements of a tensor (`a_i = e`) gives each element the value the right side had before any was written, so it is made apart, then copied, when the loop reads, at a place other than the one written, the tensor itself (always: the same variable is known by identity) or another tensor, which may be its block: then the run compares their addresses once before the loop. The holders pass takes that test away where the tensor written has one holder (`known owners`: no other variable can hold its block). A write at the place a value gives writes in the order of the elements, which its reads see (point 14): nothing is made apart. The innermost axis is the one most reads and writes step by one along (the last axis of each tensor); a loop that writes by a value, or folds Reals, keeps the order of the elements. |
| `guarded body` | loops.ridgun | 413 | — |
| `loop guarded` | loops.ridgun | 418 | — |
| `space axes` | loops.ridgun | 421 | — |
| `out guarded` | loops.ridgun | 426 | — |
| `place guards` | loops.ridgun | 435 | The tensors a write at a place must be made apart from: every tensor the loop reads at another place. A write by a value is made apart from none. |
| `read guard` | loops.ridgun | 441 | — |
| `one place` | loops.ridgun | 449 | Two places of a loop of n axes that name one element: equal, or both the element the loop is at. |
| `at element of` | loops.ridgun | 452 | — |
| `atom kept` | loops.ridgun | 458 | — |
| `loop ordered` | loops.ridgun | 465 | The axes in the order the loop goes over them: the one most reads and writes step by one along is the innermost, the others in their order; a tie keeps the last. |
| `most along` | loops.ridgun | 474 | — |
| `times along` | loops.ridgun | 479 | — |
| `keeps order` | loops.ridgun | 483 | A loop whose order is that of its meaning: it writes by a value (point 14), or folds Reals. |
| `order kept` | loops.ridgun | 486 | — |
| `step along` | loops.ridgun | 495 | The axis a read steps by one along: the last it takes; at the element, the last of the space. |
| `place along` | loops.ridgun | 501 | — |
| `out along` | loops.ridgun | 508 | An output written at the element steps by one along the last axis of the space. |
| `mapped program` | loops.ridgun | 523 | A map of every axis of a tensor of whole numbers into a new tensor of whole numbers, whose function is a closure of nothing (no value taken from around it) and whose body is scalar steps (`scalar body`), is a loop over the axes of the tensor: the element read, then the steps of the body; stage 8 joins it with the loops beside it as any other. Every other map stays the call of its function by the runtime at each element: a map with threads (`//map`), one that writes back or folds, one of a subscript, a function that takes values from around it, a body that is not scalar steps. |
| `mapped body` | loops.ridgun | 527 | The walk: each closure of nothing bound is noted, and each map read where its closure is noted. |
| `map loop` | loops.ridgun | 533 | — |
| `mapped loop` | loops.ridgun | 538 | — |
| `goes whole` | loops.ridgun | 551 | An axis the map goes along whole. |
| `held in words` | loops.ridgun | 558 | An element held as a whole number in a word. |
| `new words` | loops.ridgun | 565 | The element kind of a new tensor of one value at each element held in a word. |
| `seen closure` | loops.ridgun | 574 | The function of a closure of nothing the walk noted at the atom. |
| `whole kind` | loops.ridgun | 590 | The kind every scalar step of a body is written at: a whole number of 64 bits. An `Int` is one outside a loop too (FR-COMP-031 point 3: the same rows, the same wrapping, `/` and `%` by 0 give 0), and a truth value is 0 or 1, which `and`, `or`, `xor` and an order give alike at this width. |
| type `Ending` | loops.ridgun | 597 | The steps of a body made of scalar steps, after the steps given, and the value it gives: when its one param and its result are whole numbers held in words (the param the value of the last step given) and every part of it is a scalar step (`scalar part`); else Nothing. No scalar step can stop the program, so every arm of a choice is computed and one value taken (`switch chosen`). |
| type `Scalars` | loops.ridgun | 599 | — |
| `scalar body` | loops.ridgun | 601 | — |
| `word param` | loops.ridgun | 611 | — |
| `scalar part` | loops.ridgun | 620 | A part of a body: a row of the table of scalar operations on words, a value passed on, a choice of a whole number or a truth value, a join of the arms of one, the value given. |
| `scalar arg` | loops.ridgun | 646 | — |
| `scalar args` | loops.ridgun | 655 | — |
| `arg joined` | loops.ridgun | 658 | — |
| `arg of` | loops.ridgun | 665 | — |
| `arg type` | loops.ridgun | 668 | — |
| `stepped` | loops.ridgun | 673 | Row k on the atoms xs, bound to q: a step, when the row is one of the table of scalar operations and reads its operands as words of 64 bits (`word row`). |
| `word row` | loops.ridgun | 684 | Whether row o on operands held as t is the same row at the kind of the steps: every row on whole numbers; on truth values, the rows that keep 0 and 1 (`not` of 1 is no truth value at 64 bits). |
| `truth row` | loops.ridgun | 692 | — |
| `word held` | loops.ridgun | 712 | — |
| `value bound` | loops.ridgun | 720 | — |
| `step added` | loops.ridgun | 723 | — |
| `params bound` | loops.ridgun | 726 | — |
| `param bound` | loops.ridgun | 731 | — |
| `switch chosen` | loops.ridgun | 740 | A choice of a whole number or a truth value: the steps of every arm, then the value of the first arm whose test holds; the arms end alike (all give the value of the function, or all go on to one join with as many values). |
| `armed` | loops.ridgun | 750 | The arm of the default, or of the last case when there is none, and every other case with the number its test reads; Nothing when a test reads no whole number or truth value. |
| `tested arms` | loops.ridgun | 760 | — |
| `arm tested` | loops.ridgun | 763 | — |
| `test number` | loops.ridgun | 770 | — |
| `truth word` | loops.ridgun | 782 | — |
| `arm chosen` | loops.ridgun | 789 | Case (k, body) before the value chosen so far: its steps after those so far, then each of its values when the value tested is k, else the value so far. |
| `values chosen` | loops.ridgun | 797 | — |
| `value chosen` | loops.ridgun | 800 | — |
| `chosen` | loops.ridgun | 806 | a when the truth value c is 1, b when it is 0, with no jump: b xor ((a xor b) * c), three rows of the table every generator writes (ASSUMPTIONS A160). |

## Loops in the holders, the rounds and the identities

**Why.** A loop reads every tensor and number it is given, also a tensor it writes in place (lent to it), and keeps the tensor whose block it renews, as `Reuse` keeps its block (`loop positions`); a `Renew` marked `Sole` of a value given a holder on its path is a fault (`sole checked`). A round pays for a loop's new tensor and for a block made apart (`out cost`). A loop may stop the run (tensors of other axes, an index outside), so the identities never drop one (`cannot act`).

| Function or type | File | Line | What it does |
|---|---|---|---|
| `loop positions` | counts.ridgun | 262 | A loop reads every tensor and number it is given, also a tensor it writes in place (lent to it, FR-COMP-031 AC-31), and keeps the tensor whose block it renews (as `Reuse`). |
| `loop renewed` | counts.ridgun | 269 | The variables whose blocks the outputs of a loop renew and the build knows have one holder. |
| `renewed place` | counts.ridgun | 275 | — |
| `renew kind` | counts.ridgun | 919 | A tensor let go just after a loop that reads it only at the element it is at, and makes a new tensor of the kind of its elements, gives that output its block (`Renew`): the loop writes each element after it read it. The kind it is read at, when it is read so. |
| `element read` | counts.ridgun | 932 | The kind of a read of x at the element the loop is at. |
| `renew outs` | counts.ridgun | 941 | The first new tensor of that kind renews the block of x. |
| `renews` | counts.ridgun | 947 | — |
| `renewed out` | counts.ridgun | 955 | — |
| `out marked` | holders.ridgun | 273 | An output the build knows the holders of needs no test (16 R6, R13): a block renewed that has one holder; a write in place of a tensor that has one holder is apart from every other tensor (no other variable can hold its block), so only a read of the tensor itself still makes it apart. |
| `out cost` | rounds.ridgun | 310 | What an output of a loop pays each round: a new tensor reserves a block, a block renewed when the run says it has one holder asks, a write made apart first reserves one. |
