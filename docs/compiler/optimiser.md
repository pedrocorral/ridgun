# middle/opt: function reference

Stage 8 (design 06, 13, 16): M to M, for a target. The graph of calls, the opening of calls under a bound of size, the copies of a function for the functions it is given, the versions of a round that calls an operation (16 R18), the identities, the rounds that read a part once, and the counts of holders (16 R1 to R14): every holder added and let go is written in M, once. `compose` is the wiring.

## `lib/middle/opt/callgraph.ridgun` (450 lines)

| Function or type | Line | What it does |
|---|---|---|
| `call edges` | 45 | The numbers each function reaches in one step, for the graph of calls: the functions it calls; its variants for one group, since the run may choose any of them in its place (a variant of several groups is opened by a turn and reached by nothing: `variants called`); and, for each application of a value it makes, every function whose value the program makes and that the application gives all its arguments, since the value applied may be any of them. A recursion that goes through a value held in data is so a cycle of the graph like any other. |
| `applied of` | 52 | The numbers of arguments function k applies values of. |
| `CallNode` | 56 | A node of the graph of calls: a function by its number, or the values of so many arguments. |
| `node key` | 59 | The number of a node in a table of nodes: the one place that makes one. |
| `CallNodes` | 68 | What the edges are read from: the rows of the functions, and the values made. There is a node for each number of arguments, which stands for any value the program makes that takes so many and has an edge to each function whose value it is. So a applications of values and v values made are a + v edges, not a times v. |
| `values built` | 71 | The values some functions make, by their numbers of arguments. |
| `nodes among` | 77 | The nodes of the graph among the functions of some rows and the values built of them. |
| `named edges` | 84 | What function k names: the functions it calls, those whose values it makes, its variants for one group. |
| `names of row` | 89 | The functions a row names: those it calls and those whose values it makes. |
| `functions among` | 93 | The functions among some nodes. |
| `node function` | 96 | The function a node is; none for a node of values. |
| `call parts` | 103 | The components of the graph of calls among the functions of some rows, those called first, by the values built of them (`values built`). |
| `call nodes` | 109 | The nodes of the graph of calls of a program, with what their edges are read from. |
| `call rings` | 115 | The rings of the graph of calls, those called first: a node can reach itself and the others of its ring, and those of rings before it. |
| `CallPart` | 120 | A part of the graph of calls: its functions, and whether a run can come back to them: the part has more than one node, a function and the node of the values it applies among them, or its one node an edge to itself. |
| `call part` | 122 | One part of the graph, with whether a run can come back to it. |
| `reached program` | 134 | The program with only the functions its roots reach (06, `reach`), for who reads it (`ReadBy`): the order of the rest is kept. |
| `reached numbers` | 140 | The functions the roots reach, by the rows of the graph. |
| `passes read` | 147 | What a pass still to come reads by name of the function a node is. |
| type `ReadBy` | 130 | Who reads the functions kept: the run, which goes where a call goes; or the passes still to come, which also read by name every variant of an operation and the function a copy was made from. |
| `pass edges` | 150 | What a pass reads of function k and no call names: the variants of the operation, and the functions the copy was made from. |
| `formers read` | 158 | The functions a copy named m was made from that a pass still to come reads. |
| `nodes gone on` | 162 | The nodes a function goes on after: those it calls or applies but in the last place, and those it makes a value of, as who applies that is not told by its body. |
| `calls gone on` | 169 | — |
| `widths gone on` | 174 | — |
| `named parts` | 184 | The graph by which a function gets a copy for the function value it is given (16 R7): what each function names, and nothing for the values it applies. A parameter applied is the value a caller gave: in the copy for that value the application is a call by name, and the next round, whose graph is made again, has its edge. An edge from the place that applies it to every value of so many arguments joined functions that have nothing to do with each other. `calls opened` asks the whole graph (`call parts`): it opens what it finds, at once. |
| `FnNames` | 21 | What the graph asks of the body of a function, read once for as long as the body stays as it is: the functions it calls by name; those whose values it makes, each with the number of arguments the value takes (the parameters of the function less the values it took); how many arguments each value it applies is given; the size of the body; and whether it calls a function that knows what its entry asked (16 R19). |
| `names in` | 23 | The row of a function: what its body names, applies and weighs. |
| `rows of names` | 31 | The rows of every function, by its number. |
| `made width` | 34 | The function whose value a body makes, with the number of arguments the value still takes. |
| `is reached` | 187 | Whether the function is in the set of numbers kept. |
| `Openness` | 195 | Whether the calls of a function are opened, or why they are not: it is in a cycle, with others or alone; it calls one that is not looked at to its end yet, or has sites to send; or its body is larger than the pass opens, with its size and that bound. The last is what the bound leaves out, which `ridgunc steps` says (01 A5). |
| `openness of` | 197 | — |
| `CalledOnce` | 204 | The functions one call reaches, each by its number with the one that calls it. |
| `called once` | 208 | The functions one call of the program reaches, by name, and nothing else does (16 R23): none a value is made of, none the run starts from or chooses, none a pass still to come reads, and none that calls itself; each with the function that calls it. |
| `reached apart` | 218 | The functions something else than a call by name reaches, or whose calls are not all alike: those the run starts from, those a value is made of, the operations the run chooses the code of, with their variants, those that know what their entry asked, and those `by` reads by their names. |
| `besides put` | 224 | — |
| `caller put` | 229 | — |
| `movers ordered` | 236 | The functions that hold a call of one that is called once, those lowest first: a function stands after each it brings in. |
| `RingsDeep` | 243 | The functions that call themselves, alone or through others, and go on after such a call, each with the number of its ring of the graph; and the ring of each function of a ring that has one. |
| `rings deep` | 245 | — |
| `ring noted` | 250 | — |
| `ring of` | 259 | The functions of the ring of function k that go on after a call that comes back. |
| `takes key`, `take key` | 175 | The number of how a row takes its operands. |
| `open bound` | 266 | The forms a body may have and still be opened at its calls (16 OPT-001: a leaf, a tuple given back, the step of a list): the one number this pass reads. |

## `lib/middle/opt/compose.ridgun` (143 lines)

| Function or type | Line | What it does |
|---|---|---|
| `optimise` | 69 | The optimiser of M for a target: the variants the target never runs left out first (`variants run`, 16 R18), so no rewrite reads them; the loops made, joined and laned (`group code laned`), calls opened, identities applied, copies made and the versions of the rounds that call an operation until stable, the loops made, joined and laned again, writes in place guarded, rounds made, the unreached functions dropped, then every value given its holders. |
| `MPassName` | 73 | The passes of stage 8 by name, for who tries them one by one; nothing decides by it. |
| `MPass` | 77 | A pass of the line of stage 8: its name, and what it makes of a program. |
| `m passes` | 80 | The passes of stage 8 for a target, in their order: what a program is called with, its cells made parameters of joins (06) and its loops; all calls opened; what the calls opened brought. |
| `passes begun` | 83 | — |
| `group code laned` | 96 | The maps of scalar steps made loops (the closure it no longer reads would stand between two loops and keep them apart), the loops of one space joined, those of an operation laned, then the identities, in each function that has a loop (`worked loops`); before calls are opened and again after. |
| `worked loops` | 102 | The tensors made for a loop made by it, the loops of one space joined, each value of a loop made once, those of an operation laned, and then the identities. All of these read a function its identities were applied to, which is what the passes before leave; so one with no loop is what it was. |
| `passes opening` | 109 | All calls opened (`open all`), with those of operations left, as the run chooses their code; then the versions of the rounds that call one, once, and every function closed, from the inside out (16 §2). |
| `cycles unmade` | 118 | The values the rounds of a function make only to take them apart no more made (16 R6): the copies that needs, with what is left to open in them opened. A function one call reaches is moved there first: a step then stands in the round it drives, which sees what the step made, and the copies of that round give the step no second call. |
| `cycles closed unmade` | 126 | The same once the calls of small functions in a cycle are opened, which brings a step into the round it drives: each copy is then closed as every other function was. |
| `cycles opened` | 137 | Each function one call reaches moved to that call, which copies nothing: first, since closing has left some with one call, and the opening of a small function that calls one gives that one a second. Then each call of a small function in a cycle, or of the entry closing wrote of a round, opened once, and the runs the numbers of a call make short written out; and what is left with one call by that moved in its turn. |
| `ones joined` | 141 | What the roots reach no more forgotten, with its calls; then each function one call reaches moved there. |
| `entries opened` | 145 | Each call of the entry of a round opened once, when the entry is small: it called itself while the walk went, so it was in a cycle. |
| `takers opened` | 150 | Each call of what the taking of lists wrote (an entry that asks who holds a list, a copy given its items) opened once, when it is small. A body was settled before it: what is opened in it may bring a second name for a part it has read, so the reads of such a body are settled again. |
| `reads again` | 159 | The functions numbered ks with their reads settled, by how each function of the program takes its operands now. |
| `parameters narrowed` | 166 | Each parameter of which a function reads one part given as that part (16 R25), and the bodies it changed settled: a part read of a value the caller has just made is the value it was made of. Before `own`, so that each count is placed on the program as it then is. |
| `passes ended` | 175 | What the calls opened brought: a copy for forms still a round sent back, the loops again, joins written for each way where that pays, writes in place guarded, entry and round; what the roots do not reach is dropped, and every value gets its holders. Between the two runs of `values unmade` no pass changes the parameters of a function that keeps its name: a call of the second may go to a copy the first made, whose name says them (16 R6). |
| `joins for ways` | 192 | The code of the joins that take the mark of a `\|\|` line written for each way where that pays and fits (16 R27), in the program as its calls stand opened; and each such function settled again, as the choices on a mark known in a copy are gone. |
| `copies settled` | 199 | — |
| `open all` | 208 | Calls opened, the identities applied, copies made for known functions and for the forms of regions, and counted rounds made loops, until nothing changes (16 §2, R7): the rounds, until one loses no function. They end, as only a round that loses a function has another after it, and a round that begins with none waiting asks nothing. |
| `round walked` | 218 | A round: what the walk asks next answered, until it asks nothing; then what the roots reach no more is forgotten. It ends, as a function waits again only when its body has changed, or one it names has gained a slot or may now be opened. A body changes a finite number of times: a call opened is gone, and what it brings calls only functions below the one opened, which is on no cycle; a site sent names its copy from then on, and there is one copy for each slot and value, none for a value it already stands in, and one for each set of forms; a round is made a loop once. While no body changes, what a function is told goes up from those it calls to it, and only grows: a slot it has and that it may be opened are found again when it is asked again. |
| `asks answered` | 224 | The pass that answers what the walk asks, and what came of it entered. |
| `body turned` | 236 | A function made its loop, in the program that keeps the round it goes on in when what the loop asks does not hold; or asked its ways out once a stretch, with the round of a stretch; none when it is neither. |
| `ClosingRound` | 251 | The functions of a program so far: those from number `clr_since` on, or every one, owe a walk, being new since the last `open all`. |
| `closed forms` | 254 | Every function closed, and each closed form in the place of its open one. |
| `closed round` | 262 | What is left to open is opened, the closed forms among it; then each function not closed yet is closed, once, as its content is final. The variants a turn names are opened into it the time after its closing, and what that brings is a function as any other, closed in its turn. It ends: a function is closed once, and each time but the last closes one, which is written behind those there are, or brings one by a call opened, of which `open all` has its bound. |
| `functions closed` | 271 | The functions numbered ks closed, one after another. What all of them read is found once: the operations that reach a choice, and the functions that may wait. |
| `function closed` | 279 | One function closed: its rows read as groups, since the steps after stand on the lanes each statement names; whether it may wait; its round bounded, and the bounded copy a turn of several rows where it can be. Each function so made is written behind the others. |
| `owned program` | 300 | Every function with its holders: the parts of each value read before one of them is given to a function that may change it, as the modes of the program say, so that the value can give them up there; each call that keeps a value lending it; the lists held once at their last use given up to the functions that go over them (`program taking`, 16 R21); then the modes of the parameters read from the whole program, the holders by them, and the values the build knows to have one holder (16 R13). The modes stay with the program: the code is written by them, and the verifier reads it by them. Which functions take the items of a list is answered twice: first for the modes (`lists owned`), as a call gives a list up only to one that owns it, then where the code is written (`program taking`), once the reads are settled and the calls that keep a value lend it. The second decides the code. A list only the first names is owned by a function that reads its items as before and lets it go; one only the second names is lent by its callers, and the copy finds that it has another holder and reads it. Both are right and take nothing, so the program keeps the first (`cpm_owned`), the names of its copies say the second, and the dump of stage 8 prints both. The modes stay with the program: the code is written by them, and the verifier reads it by them. |
| `known owners` | 309 | The second round of `own`: who has one owner is known, and then each function chooses the blocks its values are made in. |
| `blocks chosen` | 316 | A function with each value made in the best known of the blocks that wait: who has one owner marked where each value is let go, then the blocks of use, the choice, which reads the marks, and a call that is the last act again. |
| `rooms asked` | 320 | The parameters a function is to own though it keeps nothing of them: for the block of one, and for the items of one. |
| `optimised faults` | 331 | What the verifiers of M find in the program stage 8 gives: the form of every function, a comparison left undecided, how it holds each real, who calls a function that knows what its entry asked, the items of each list a function owns, and the holders of every value on every path, by the modes `own` decided (`mp_modes`). They are not worked out again from the code: why a parameter is owned (a part kept, a block a later value could hold) is no longer in it once its parts are given up, so a second reading could only guess; and one table read for the function that calls and the one called finds each place where the code of either does not do what was decided. Where the handle of a range may go is a rule of this M and of none before it: as the library writes it, the function that gives the rest of a part back holds the handle, until `open calls` has given each function handed a known function its own copy. |

## `lib/middle/opt/counts.ridgun` (1855 lines)

| Function or type | Line | What it does |
|---|---|---|
| `part of value` | 32 | The part a right side reads that its value may give up at its last use: one in the block of a constructor or a tuple; of a list, its first item and its rest. |
| `origin place` | 40 | The value a variable was read from, a part an `Unpack` gives after it among them. |
| `modes told` | 47 | ── How each parameter is taken (06 own step 2; 16 R2) ── The program with how each parameter is taken, which its code is written and verified by, and the lists its functions own, for the dump of stage 8. |
| `lent row` | 587 | One more holder for each place that keeps a value, but the one each moved value moves at. A row call given a value the code keeps lends it to its entry: the holder the entry takes is made where the entry is called, so a row done on the words gives nothing (`OperandLent`); the other holders added are made before the operation. |
| `lent take` | 602 | How one operand is taken, and the holders still to add: one given that the code keeps is lent. |
| `lent takes` | 608 | How the operands of a row are taken, in order, and the holders still to add. |
| `modes table` | 52 | — |
| `Roomy` | 61 | The parameters a body takes apart as a block of so many words (a case on it, a part read of it) and does not read again when, later on the path, it makes a value of a block of as many: owned, the parameter gives that value its block (step 5); lent, the value is a new block at every call while the caller lets the old one go. The parts read of it later in the run do not count as reads: they are read first (`reads first`). The places a body reads are given with it, from the end of each path, those of a join it jumps to among them, so no body is read again for each body around it. |
| `rooms of` | 64 | The numbers of the parameters of a function whose block a later value of it could hold. |
| `roomy of` | 69 | What a body reads, and the parameters it takes apart whose block a value it makes later could hold: its run gone over from its end. |
| `size read` | 80 | The parameters taken apart so far, by the words of their blocks. |
| `param sized` | 85 | A parameter taken apart as n parts, among those of n parts; a place that is no parameter is none. |
| `case sized` | 90 | What a case on a constructor says of the place it asks, by the number of its parts. |
| `room reads` | 95 | What a statement reads, but a part: it is read first. |
| `room made` | 101 | The same with one value of the run more: a constructor made of n parts could hold the block of a parameter taken apart by n parts that nothing reads after. |
| `params apart` | 110 | — |
| `sized at` | 113 | — |
| `mode faults` | 117 | Every place of a call of a function of the program for which the function has no mode. |
| `callees missing` | 121 | Every name a function calls, or makes a value of, that is no function of the program. |
| `mode missing` | 127 | The fault of a call that gives a parameter the function called does not have. |
| `mode places` | 133 | The pairs of function name and parameter number that the calls of a body give a value to. |
| `modes here` | 138 | The places of one form whose mode it reads: the operands of its right side, those of a call that ends the body. |
| `by modes` | 144 | The pairs of function name and parameter number among a list of positions. |
| `mode of place` | 147 | The pair of function name and parameter number of a position, when it is one given to a function of the program. |
| type `CountEnv` | 170 | ── Where a value gets a holder and where it loses one (06 own steps 3 and 4) ── One walk from the end of each path to its start gives the variables used after each point. A variable that is a holder and is not used after a point is let go there, unless the point gave it to a place that keeps it: that is its move. A value given to a place that keeps it while it is used after, or read from another, gets one more holder first. A `Jump` is followed by the code of its join, so the variables its join uses are used after it; `Join` code holds no loop, so one walk is exact. The walk keeps the variables that are holders and no other (`owned uses`): nothing is let go for the rest, and at each choice what one way uses and another does not is asked. The walk keeps the variables that are holders and no other (`owned uses`): nothing is let go for the rest, and at each choice what one way uses and another does not is asked. The walk keeps the variables that are holders and no other (`owned uses`): nothing is let go for the rest, and at each choice what one way uses and another does not is asked. The walk keeps the variables that are holders and no other (`owned uses`): nothing is let go for the rest, and at each choice what one way uses and another does not is asked. The walk keeps the variables that are holders and no other (`owned uses`): nothing is let go for the rest, and at each choice what one way uses and another does not is asked. |
| `uses counted` | 180 | A function with its counts placed: the last reads first, then the parts given on, then the blocks opened, then each count and each let go. |
| `item borrowed` | 196 | Whether an item of list v read under the name q is lent, as the list is: its elements can be, and nothing asks whether the item is held once. |
| `items lent` | 206 | A body whose reads of an item of a list it is only lent take no holder. Who called holds the list until the function ends, and a list lent is not changed, so no read of an item comes after it went: the item is lent, as the list is, and what is read of it is too. Where it is kept it takes its holder (`kept vars`), and a use of it past its list is refused as that of any value lent (`held spot`). An item of a list the function owns takes one at the read: the list may be given away, to be changed, or let go while the item is read. So does an item of which the code asks whether it is held once, to write in its block (`AskedAlone`): the answer counts the holder the function has, and with none it would be yes of an item its list still holds. `doubted`: the values so asked of; `lent`: the items found lent on the path. |
| `places questioned` | 221 | The values a body asks whether they are held once. |
| `place questioned` | 224 | — |
| `value lent` | 229 | Whether a value is one the function is lent, or lies in one: what it was read from at the last is a parameter lent, or an item found so. |
| `counted function` | 1459 | Before any block is chosen: who has one owner is read from this code, and a holder given and taken back at once would hide it (16 R13). |
| `holder kind` | 234 | How a variable holds its value, in the environment of the function being counted. |
| `keeps value` | 239 | Whether a position keeps the value it is given, as a parameter of a function of the program does by its mode. |
| `HolderOwed` | 245 | What a place asks of the holder the function has of a value: the place takes it, with the value; it counts it, so there must be one; or it asks for none, as it reads the value where it lies, or takes a holder made there for it. Every position is answered here by its name, for the code that gives the holders and for the verifier that judges them (`held spot`). |
| `holder owed` | 247 | — |
| `atom owned` | 261 | Whether an atom is a value the function has a holder of. |
| `counted body` | 425 | The body with its holders counted, with the set of places used from its start. |
| `holders read` | 436 | What a statement reads: the holders its operands lie in, and the cell of a value it reads or asks for. |
| `cells read` | 439 | — |
| `owners used` | 444 | — |
| `counted let` | 448 | One statement with its counts: a holder more before it for what is kept and not given up, and after it the values that die there let go. |
| `cells filled` | 461 | What nothing holds after a statement on a cell: not one it takes the value of, and one it writes that nothing reads after. |
| `notes left` | 468 | The notes of the values that move, taken off before they do. |
| `holders asked` | 472 | The values the places of an operation keep, and those that move there. |
| `dying` | 478 | What an operation uses that nothing reads after it, and that did not move. |
| `owned uses` | 482 | The holders an operation uses: the values it is given, and those they are read from. |
| `counted end` | 491 | The last operation of a path: what it is given gets its holders first, then what dies here is let go, then it runs. A call of the runtime in the last place only reads what it is given, so a value it reads that dies there is let go after it: the call is made, its value bound, the value let go, and its result returned. (A function of the program called in the last place keeps what the caller owns, R2, and stays the last act.) |
| `end let go` | 498 | The last operation of a path with the values that die there let go; a call of the runtime has its value bound, the values let go, and the value returned. |
| `counted choice` | 504 | A choice: a holder it or another arm uses and an arm does not is let go first in that arm. |
| `way answer` | 511 | What the test of a way says of the cell its choice asks; of the way with no test, what is left. |
| `counted way` | 516 | A way lets go what it does not read, but a cell it is told holds nothing (`hollow`), and those beside that one. |
| `asked with` | 523 | The cell that is asked whether the cell at a place holds something. |
| `counted join` | 530 | A join: its parameters held are holders; one its code does not use is let go first there. What its code uses, but its parameters, is used after every jump to it. |
| `ends apart` | 537 | The value of a call in the last place takes the name of the end of its path, and what a way lets go of a cell the name of the cell: on a second path, in the order of the text, it is another value, with a name of its own (`name bound`). |
| `kept vars` | 543 | The counted variables given to places that keep them, once for each place. |
| `kept var` | 546 | The variable given to a place that keeps it, when it is a holder or a borrower of a counted value. |
| `given moved` | 556 | The holders given to a place that keeps them and not used after: each moves at one of its places.; a set of places. Why a set: an operation of n places (a list of n values written out) asked each place in a list of the others, n squared for one statement (FINDINGS E475, the wide tree: the counts of a list of 2 000 and 4 000 pairs 210 and 785 ms). |
| `moved once` | 559 | Adds a holder to the moved ones when it is owned, not used after and not clashing; the set keeps each once. |
| `holders added` | 616 | One more holder for each place that keeps a value, but the one each moved value moves at. One walk of the places kept with the set of the moved ones still to meet: the first place of each moved value is passed over. |
| `holder once` | 620 | A place kept is one more holder, but the first time a value that moves is kept: it moves there, and leaves the set. |
| `decs before` | 625 | The body with a count taken off each of the places before it. |
| `marked before` | 629 | Values let go before a body, each with what is known of its owner. |
| `incs before` | 632 | The body with a count added to each of the places before it. |
| `parts taken` | 641 | Parts read from a value that cannot change, each given one more holder just before an operation, and the value let go just after it: when the operation reads nothing else of that value, the value gives its parts up before the operation in one step (`Unpack`). With one holder its block is free and the parts move out; with more, the parts get one more holder each and the value one less. |
| `inc run` | 649 | The variables given one more holder in a row, and what follows them. |
| `taken next` | 654 | Turns the holders added before an operation and the values let go after it into one step that unpacks a value, when the operation reads nothing else of it. |
| `taken where it ends` | 665 | The parts taken by the end of a body, a statement that is no `Let`: the values let go before it, given up as one step when nothing else reads them. |
| `dec run` | 674 | The values let go in a row at the start of a body, and what follows them. |
| `unpacked` | 683 | For each value let go after the operation whose parts got a holder before it, and that the operation reads nothing else of: one `Unpack`. What is left of the holders given and of the values let go stays as it was. The parts given a holder stand by the block each is of, so a value let go reads its own parts and not every place given one. The parts given a holder stand by the block each is of, so a value let go reads its own parts and not every place given one. The parts given a holder stand by the block each is of, so a value let go reads its own parts and not every place given one. The parts given a holder stand by the block each is of, so a value let go reads its own parts and not every place given one. The parts given a holder stand by the block each is of, so a value let go reads its own parts and not every place given one. The parts given a holder stand by the block each is of, so a value let go reads its own parts and not every place given one. The parts given a holder stand by the block each is of, so a value let go reads its own parts and not every place given one. The parts given a holder stand by the block each is of, so a value let go reads its own parts and not every place given one. The parts given a holder stand by the block each is of, so a value let go reads its own parts and not every place given one. The parts given a holder stand by the block each is of, so a value let go reads its own parts and not every place given one. The parts given a holder stand by the block each is of, so a value let go reads its own parts and not every place given one. The parts given a holder stand by the block each is of, so a value let go reads its own parts and not every place given one. The parts given a holder stand by the block each is of, so a value let go reads its own parts and not every place given one. The parts given a holder stand by the block each is of, so a value let go reads its own parts and not every place given one. The parts given a holder stand by the block each is of, so a value let go reads its own parts and not every place given one. |
| `UnpacksMade` | 692 | The holders given that an `Unpack` stands for, by their number among those given: each part it takes stands for one, and a place given two keeps the other. Then the operations made and the values let go as they were, the last first. |
| `PartUpped` | 695 | A part of a block given a holder: its number among those given, its place, and what it is of the block. |
| `part upped put` | 697 | A place given a holder put under the block it is a part of; one that is no part of a block is left out. |
| `unpack one` | 703 | For one value let go, the unpack of its parts when some got one more holder and the operation reads nothing else of it, with the shape of its block and the numbers of the parts it takes; otherwise it stays let go. |
| `in block of` | 732 | Whether a place is a part of the block of x. |
| `read apart` | 718 | An atom the operation reads is apart from the value: not read from it, or read from one of the parts it gives up. |
| `chain apart` | 722 | — |
| `run reused` | 752 | A value let go of which it is known what it is made as (made here, a case of a choice on it, or a part read of it) is taken apart, its parts let go by its shape, and keeps its block when some path from there makes a value whose block has as many words and that no block given later on the path serves: that value is made in it (`Reuse`), whatever either is made as. Else it is let go where it was, at its last use (FR-COMP-002 point 2). The block waits along the path. At a choice it goes on in each way that still wants it, and is let go at the start of the others; so no block is kept past a point where no value can take it, and where a value could be made in either of two blocks it is made in the last given, and the other is let go at its own last use. The code of a join gets as parameters the blocks that wait at the jumps to it, as many of each size as the jump with the most has, and a jump with fewer gives none (`NoValue`, whose word is 0, as that of a value with more holders that gave no block). Why not only up to the next choice: a value is mostly taken apart before the choice that says what is made of it, or in the ways of it with the new value made after them. How many blocks wait at a jump is known only when what stands before it is written, and its join is written with the most of all of them: so the body is gone over once to count them, and once more to write them where any waits. A block one way of a join gave none for may be none, and no value takes such a one while a sure one is let go: in the list of the blocks of a size that wait, the last given first, every sure one stands before every other. One given up on the path is sure, and comes to the front; a value made takes the front, and the back is let go. The code of a join begins with its parameters alone: a jump gives its list by columns from the front, so if the sure ones stand first in the list of each jump, the columns every jump fills with a sure one are the first; and the parameters wait in the order of their columns. |
| `BlocksWaiting` | 762 | The blocks of one size that wait for a value, by what the build knows of each: those of a value of one holder, which nobody asks; those whose holders the run asks; and those a join was given, where a jump may have had none to give. In each the last given stands first. |
| `BlockFrom` | 765 | Where a block that waits comes from: a value let go, whose holders its `Unpack` says, or the jumps to a join. |
| `BlocksMet` | 769 | What the walk met on the paths it has been on: the most blocks of each size that waited at the jumps to each join, and the values whose block has a name. A value let go on two paths gives a block on each, and they are two values (`name bound`). |
| `BlocksGiven` | 773 | What is known at a point of a path: the blocks that wait for a value, by their size; the blocks the code of each join gets, once they were counted; and the most that waited at the jumps to each, counted so far. |
| `SizeWanted` | 777 | How many values of a size a body makes that no block of a value of one holder given later on the way serves, and how many that no block given later serves: how many blocks given before the body are of use to it, of the first kind and of any. |
| `BlocksWanted` | 781 | What the neediest way of a body wants of each size, the joins it jumps to among it; and the same of the bodies inside it: of a block given, what follows it; of a join, its code and the rest; of a choice, its ways. |
| `blocks wanted` | 788 | What a body wants, read from its ends back: one more of a size at each value made; one less at each block given, a block of a value of one holder counted in both, as it goes before one the run asks; at a choice the most of its ways; at a jump what the code of its join wants, where a block given is one the run asks, whatever it was. And the body with each block that is of use bound to its place, where it is given; one that is of none stays as it was, a value let go. `joins`: what the code of each join around the body wants. `shapes`: what each value is made as, where it is known. A loop that renews the block of a tensor let go after it is written so here, where the values let go still stand as they were given. |
| `wanted over` | 827 | A statement that gives and makes no block, before what `blocks wanted` gave of the rest. |
| `one given` | 832 | Value x let go, whose block has k words where that is known, before what `blocks wanted` gave of the rest: its block is bound to a place where the rest wants one, and serves one of the values it wants; else the value is let go as it was. |
| `given type` | 840 | The type of a block given up: there is one when its value has one holder; where the run asks, there may be none, and it is a slot. |
| `rank wanted` | 846 | How many blocks known so well are of use. |
| `one served` | 852 | What is wanted before a block of use: one of a value of one holder serves one value of each count, where the second has one; one the run asks, of the second. |
| `size wanted` | 858 | What is wanted of a size; none where the table says nothing. |
| `value wanted` | 864 | The wants with one more value of a size. |
| `ranks lost` | 868 | What the code of a join wants of a jump to it: a block that crosses one is asked at the run, so both counts are the second. |
| `wants joined` | 874 | Of each size the more of two counts, each by itself. |
| `more wanted` | 879 | — |
| `way alone` | 883 | The way for every other value, when the choice has one. |
| `size asked` | 888 | The words of the block of a value made so; none of one with no parts, which has no block of its own. |
| `sizes joined` | 894 | Of each size the more of two counts. |
| `sizes at` | 898 | What a table by label says of the join at l; no block where it says nothing. |
| `wanted inside` | 904 | What is wanted in the body numbered k inside one: nothing in one that is not there. |
| `waiting at` | 910 | The blocks of a size that wait. |
| `waiting put` | 916 | The table of the blocks that wait with those of a size; a size none waits of has no row. |
| `block waiting` | 922 | A block given waits for a value of its size: kept by its order, its order the last of its size |
| `ranked in` | 925 | — |
| `way reused` | 1026 | A body that begins where w says what is wanted, with the blocks that wait it can use, and the others let go at its start. |
| `last given` | 1033 | Of the blocks of each size that wait, as many as are wanted, the best known; and the others, which nothing is made in. |
| `ranks cut` | 1041 | Of the blocks of one size that wait, those of use, and the others: of one holder, as many as there are values no such block given later serves; of the rest, the best known first, as many as the values these leave of those no later block serves. |
| `case reused` | 1050 | Way k of a choice, put before those done. |
| `other reused` | 1056 | The way for every other value, when the choice has one. |
| `join columns` | 1063 | The sizes of the blocks the join at l gets: as they were counted, or, while they are, as `met` says. |
| `size columns` | 1069 | The sizes of some blocks, one for each block, in the order of the sizes. |
| `column filled` | 1073 | What a jump gives for one block its join gets: one that waits, or none. |
| `blocks left` | 1079 | Every block that still waits, by size. |
| `ranks whole` | 1083 | The blocks of one size that wait, the best known first. |
| `waiting sizes` | 1087 | How many blocks of each size wait. |
| `sizes met` | 1093 | The table with the blocks that wait at one more jump to l: a jump where none waits leaves it as it is. |
| `loop uses` | 1104 | A tensor let go just after a loop that reads it only at the element it is at, and makes a new tensor of the kind of its elements, gives that output its block (`Renew`): the loop writes each element after it read it. How a loop uses each of its tensors: at each place that names it, the kind of the element read there when that is the one the loop is at, so that the tensor has the sizes of the space; nothing at any other, as one taken as a row of its elements (`AtElement`) may have others. |
| `step used` | 1111 | — |
| `tensor mentioned` | 1116 | — |
| `tensors ended` | 1142 | A loop with what it takes of the tensors let go just after it, and those it ends: the blocks its outputs renew first, then the elements of any other it may take. |
| `elements taken` | 1152 | A tensor of values let go just after a loop that reads each of its elements once and names it nowhere else gives the loop the holders it has of them: the first output that stores an element has that holder, and the tensor is let go with nothing in it. A read whose value no output stores stays as it is. |
| `is taken from` | 1160 | — |
| `step taking` | 1165 | — |
| `block handed` | 932 | The best known block of a size, with what its use asks, and what waits without it. |
| `waiting left` | 941 | — |
| `value made` | 945 | The block a value made so is written in, when one waits; and what waits after it. |
| `made known` | 952 | What each value is made as where it is known, with one more: it is made here, a part of it was read by its shape, or a way of a choice is taken for its constructor. A value is made once, so what is known of it stays. |
| `test built` | 959 | What a value is made as in the way a test of its constructor takes; any other test says nothing of it. |
| `reused` | 965 | A value let go whose number of parts is known (made here, a case of a choice on it, or taken apart as a constructor, whose shape says its parts) keeps its block when the operations that follow it, up to the next choice, join or end, make a constructor of that many parts: that value is made in it (`Reuse`). Else it is let go where it was, at its last use (FR-COMP-002 point 2): no block is kept past a point where no value can take it. The parts of a constructor are in the test that found it (`OnCtor`). |
| `block named` | 998 | The place of the block value x gives up here. |
| `of use` | 1006 | Whether a block given where g waits is of use to the rest, whose wants are w: one of a value of one holder is, or `blocks wanted` had left it with its value; one the run asks, when the rest wants more than the blocks of one holder that wait. |
| `gone whole` | 1012 | A value let go with its block, as it was before its block was bound: by its shape when parts of it are taken. |
| `bound over` | 1017 | A statement before what `reused` gave of the rest. |
| `made in` | 1021 | The value made in a block that waited, its holders as the `Unpack` that gave it says them, or in a new one. |
| `AlwaysHeld` | 1191 | What always holds of a value while it lives, and costs the same to read whatever its size: the count of a list or a text, or part k where every value of its type has it. It is read with no test, so it may be read wherever the value lives. |
| `FactRead` | 1192 | A fact read: the value, and which of its facts. |
| `fact key` | 1195 | The key of a fact in a table of the facts of one value: one for each, whoever keeps the table. |
| `fact read` | 1199 | The fact a right side reads: a count, or a part every value of the type has. |
| `ReadBelow` | 1209 | What the bodies below a point do with the values bound above it: the facts they read of each value, the places they read in any other way, those they give to a place that may change them, and the values such a one lies in. |
| `FactBelow` | 1213 | A fact read below: the first read of it, whether what it gives is read there in any other way than its own facts, and those facts. Two reads of one part give one value, whatever their places. |
| `reads first` | 1219 | `takes` says which places of an operation may change the value given to them: those of an entry that takes its operand, and those of a function that owns its parameter (`takes to change`). The modes are asked for twice: of the program as it is, before its calls are told which of them lend, for a value whose parts are all read before one is changed is not kept by the call; and of the program they leave, when each function is counted. |
| `takes to change` | 272 | Whether an operation of the runtime may change the value at a place: what is known before the modes are. |
| `holders entered` | 279 | What comes in at the start of a body, the parameters of its function or of its join: what the body does not use is let go, and what it is to note is noted. |
| `values to note` | 291 | A value read last inside one of d choices is let go on each way out of them: k values, d times k statements, and the text of the program has k + d. So a function whose ways would let go more than its statements times the times that number halves notes in its frame those of its values that more ways than that let go. The holder of a value is noted from where the function gets it to where it goes elsewhere, and a way lets go the run of places it reads no more by one statement (`NotesEnded`), cut only at one it still reads, which that read pays for. A place is given to a value where it is bound, the next after those bound around it: so of the places under it none was left unwritten on a way there, and the code of a join uses again those of the rest it is not in. Nothing is noted in any other function, which has the code it had. |
| `ways out` | 300 | The ways of a choice. |
| `is let go` | 306 | Whether the function lets go what a place holds, where nothing reads it: a value with a holder of its own, or what is in a cell. |
| `cell held` | 310 | Whether a place is a cell of values that have holders. |
| `LetGo` | 316 | What the ways of the choices of a body let go: the parts of the sets of names, in a tree, so that a body put in another copies none. |
| `ways ending` | 318 | — |
| `way ending` | 326 | — |
| `notes past` | 333 | The places of the values to note, from what the ways let go: of those that more than `most` ways do, when all of them together are more than `room`. What a loop gives in several words is not noted: it is taken apart where it is made, and no way lets it go. |
| `gone kids` | 346 | — |
| `gone parts` | 351 | — |
| `notes placed` | 357 | The places given in a body, where `next` is the first that no value bound around it has. |
| `note placed` | 366 | — |
| `values noted` | 372 | The most values a function notes at once, where it notes some. |
| `note of` | 378 | The deed `made` makes of a place of the function and that of its frame, where the function notes it. |
| `holders noting` | 382 | What some values the function got a holder of are noted by: those that something reads after. |
| `notes after` | 388 | The notes a statement leaves to be written after it: of what it gives a holder of, and of a cell it opens, writes or empties. |
| `cell notes` | 396 | — |
| `deeds before` | 403 | — |
| `let go before` | 407 | What a point lets go: the values nothing reads after it but those that moved there, the cells, and the runs of the places noted. |
| `runs ended` | 413 | The runs of places to let go, but one that is only the place of a value that moved, which its note left empty. |
| `cell let go` | 419 | What a cell holds, or may hold, let go: it is taken out, and nothing reads it. |
| `reads raised` | 1223 | `within` holds the value each part read above lies in. |
| `end raised` | 1244 | The end of a run, each body inside it with its reads raised, and what those bodies read. |
| `case raised` | 1261 | One case of a choice. |
| `other raised` | 1266 | The way of every other value. |
| `nothing below` | 1272 | A path that ends reads nothing after. |
| `below reading` | 1275 | Places read in another way than by a fact. |
| `below joined` | 1278 | What two ways read. |
| `facts united` | 1284 | The facts of one value read in two ways: of a fact both read, the read of the first. |
| `fact united` | 1288 | One fact read in two places: the read of the first, and what either reads of what it gives. |
| `facts at` | 1291 | The facts of one value; none when it has no entry. |
| `unbound below` | 1297 | Above the statement that binds q nothing reads it. |
| `read below` | 1303 | What is read from a statement on: a fact is told by its value, with what is read below of what it gives. |
| `raised early` | 1318 | The reads below that a run makes already, before a value is given to a place that may change it: the count of that value, and every fact of the values it lies in, which can then give their parts up. Not those of a value something reads whole: it stays held in any case. Each is bound at a place of its own (`EarlyRead`), which the reads below take (`facts again`). `asks` holds what is read and what is changed before it: in the run and below it; and, when the run ends in a join, in the body that jumps to it and in its code. |
| `early for ask` | 1323 | What is read early for one value a body asks about. |
| `read in run` | 1334 | A fact the run reads and the bodies below read again is one value: what they read of it, they read of the place the run binds. |
| `given to change` | 1345 | The places an operation may change. |
| `values around` | 1350 | The values a value lies in, from the nearest out. |
| `early reads` | 1356 | The facts of the value at x that the bodies below read and the run does not. |
| `early read` | 1362 | A read below at the place of its own the run gives it. |
| `reads count` | 1367 | Whether a read asks for a count. |
| `facts again` | 1376 | A fact read above is not read again below: its place is the one that holds it. A count is a number no block holds. Of the parts a holder is counted for, only those a run read early serve below: another is read again where it is needed, and takes a holder there or none (`parts given`); it is the same value (`same` holds the place it was first read at), so its own facts are kept with those of that place. |
| `fact put` | 1390 | A fact read below, put with those of its value. |
| `used again` | 1393 | Whether a part read above serves below: no holder is counted for it, or the run read it early. |
| `rests last` | 1400 | The reads of a tier with those of the rest of a list after the others, so the read of the rest is the last read of its list. |
| `reads rest` | 1403 | Whether a statement reads the rest of a list. |
| `read source` | 1409 | The value a `Let` reads a part of, when it reads one that value may give up (`part of value`). |
| `is part read` | 1414 | — |
| `read unbound` | 1420 | A read whose value is bound before the run. |
| `read placed` | 1424 | The reads by the value each reads a part of: a group for each value, not one entry. |
| `reads of` | 1432 | The reads of parts of the value bound at q, in tiers: its own parts in their order, then the parts of those parts; each value is read for the last time before any of its parts is read. |
| `reads in tiers` | 1435 | — |
| `cancelled` | 1443 | What follows a statement is settled first, so a pair with nothing left between it goes too. |
| `pair dropped` | 1446 | — |
| `pair followed` | 1452 | The value given a holder that is taken back at once, and what follows the two. |
| type `Giving` | 1487 | A value with a holder of its own whose parts the run reads gives every counted part up in one `Unpack`, right after the last statement of the run that reads it or a value made holding it (a function value, a value made of it): each part takes there a place of its own (`Unpacked`) that holds the word of its first read, not read again (a part of a value that lives cannot change, 16 R9; reading it again wrote the same load twice), and every later read of a part reads that place. The parts are then values like any other, and the one rule of this stage (`counted body`) places their holders: a part taken once is moved, a part taken twice gets one more, a part read after it was taken keeps its holder to its last read, a part read by nothing is let go at once. Before the `Unpack` the parts are borrowed from the value, which is alive. Not given up: a value read after the run, one its last read gives away, one whose holding value is read after the run. A list in a field of a value of one holder then has one holder when it grows. One walk finds the last reads, one walk writes the run. `outside`: what the code after the body reads (the code of the joins it jumps to). The places given up take the same names on every path, since the facts of a place hold on every path. |
| type `PartRead` | 1491 | A read of a part in the run: its place, the number of the part, whether it holds a count, and the statement that reads it. |
| `GivenAt` | 1495 | The values that give parts up, by the statement after which they do, with the numbers of those parts; and the place of each part given up, with that statement. |
| type `LastRead` | 1498 | The last read of a place in the run: its statement, and whether that read gives the value away. |
| `ToldBody` | 1504 | A body as the walk from the end of its paths finds it: its run, its end, what it reads of what is bound above it, from its start and from its end on, and the parts that outlast their value in it (`parts lasting`). They are found at once, from the end of each path: no body is read again for each body around it, so a run of n joins, each in the code of the one before, costs n. |
| `ToldEnd` | 1507 | The end of a run, the bodies inside it told: a join with what its code reads from above, a choice with its ways, or the end of a path. |
| `ToldWay` | 1511 | A way of a choice: its test (none for the way of every other value), its body, and what the choice reads in all but that way. |
| `Borne` | 1515 | What comes to a body from those around it: the places of the parts given up there, the parts read there of each value, the last first, and the values made there that hold a value. |
| `parts given` | 1647 | A body with its parts given up, from what comes to it from above and the values read above that it reads no more while another way does (`dropped`): those give up here the parts read above, then each value of the run gives up its own (`value point`). |
| `sources added` | 1666 | The values a place is held through, added to a set: a run that reads a part read above it reads those too, and lets them go when nothing after it does. A part with a holder of its own is held through no other value. |
| `end given` | 1674 | The end of a run with the bodies inside it given their parts: a join, each way of a choice, or a path, whose places take the names given above. |
| `way given` | 1685 | One way of a choice: the values the other ways read and it does not are told to it, and may give their parts up at its start. |
| `parts let go` | 1693 | The reads above a body of the parts value x gives up in it, in the order they were made: x has a holder of its own, nothing after the run of the body reads it, and no part of it is read by the code of a join around the body, which every way to that join must leave as it was. |
| `parts wanted` | 1699 | The parts of x read above that the body reads, each before the parts of its own that are. |
| `part wanted` | 1702 | A part of a value read above a body, with the parts of that part, when the body reads any of them. |
| `read by joins` | 1710 | Whether the code of a join around a body reads a part of x read above the body, or a part of that part. A part that holds no count is a word of its own once read, whatever becomes of x. |
| `read after body` | 1716 | Whether x is read after the run of a body, or a part of it by the code of a join around the body. |
| `read of made` | 1720 | The same of x or of a value made of it in the run. |
| `held above` | 1724 | A value has a holder of its own from above: it is owned, or it was given up there. |
| `part borne` | 1729 | A part read in a run, for the bodies inside it: not one that was read above the run, nor the rest of a list, which is a list of its own. |
| type `ReadOnce` | 1522 | The parts read so far on a path: the place of the first read for each read left out, and the parts of each value by their numbers. |
| `parts named once` | 1525 | A body in which a part read twice of the same value is read once, and the later names stand for the first. |
| `reads settled` | 1541 | A body with each part read before its value may change (`reads first`), and under one name. What asks for the last read of a value reads a body that is so: with two names of one part, neither read is known to come after the other. |
| `reads alone` | 1545 | One function of the program with its reads settled, where the modes say what takes a value to change it. |
| `body told` | 1549 | What a body is, from the end of its paths: each statement of its run, its end, and the places read from above. A second read of a part takes the place of the first on the way down (FINDINGS E591). |
| `let told` | 1559 | A statement put before a body told: what is read from it on. |
| `join told` | 1564 | A join, its code told first: its rest reads what that code reads by the jumps to it. |
| `choice told` | 1569 | A choice with its ways: it reads the atom chosen on and what its ways read. |
| `way dropped` | 1574 | — |
| `path told` | 1581 | The end of a path: what it reads itself, and after it what the code of the join it jumps to reads. |
| `end told` | 1586 | A body of no statement but its end. |
| `parts lasting` | 1594 | The parts that outlast their value, by what a statement takes and what is read after it: the value, or another part of it, goes to a place that takes it, and the code of a join around, which every way to it must leave as it was, reads the part later on that path. A number taken is copied, and nothing writes in the value it was read from: only a value on the heap (`on heap`) is taken from it. A part read later on the path before any join is none of them: the value gives it up in the way, before it goes. |
| `value leaves` | 1599 | Whether a place takes a value from the one that reads it: it keeps it, or takes its rest. |
| `lasting beside` | 1602 | The parts that outlast a value taken: its own, and the other parts of the values it lies in. |
| `lasting under` | 1608 | The parts of v read so far on the path that the code of a join reads later, itself or by a part of it. |
| `lasting part` | 1613 | One part with those of its own parts, when the code of a join reads any of them. |
| `lasting around` | 1620 | The same of the values v lies in: their other parts. |
| `part met` | 1627 | The first read of the part a statement reads, when the path has one: of the same constructor, since the same number under another is another part. |
| `one head` | 1634 | Whether two reads are of one constructor, or of one kind of block. |
| `part remembered` | 1638 | The first read of a part on a path, noted by its value and number. |
| `parts reading` | 1735 | What is read ahead, with those of some atoms that name a value that has parts or is one. |
| `part or whole` | 1739 | Whether an atom names a value read from another, or one that may be a block that holds others. |
| `held apart` | 1748 | A counted part that outlasts its value (`parts lasting`) takes a holder of its own at the read (`MayChange`), so the value goes whole, or changes in place, while the part is read later. Any other part borrows. |
| `apart known` | 1756 | A part read with a holder of its own is held through no other value, in the run and in the bodies below it: it gives its own parts up as any value owned does. |
| `root owned` | 1763 | Whether the value a place lies in, at the last, has a holder of its own: a part of it is then given up in turn, and what lies in that part may outlast it. |
| `holders noted` | 1770 | The values made in the run holding a value whose parts it reads, by that value: a statement that keeps the value at a place that does not give it away (a function value, a value made of it). |
| `holder noted` | 1773 | — |
| `last noted` | 1779 | The last statement of the run that reads each place, and whether a read there gives it away. |
| `last put` | 1783 | The last read of an operand noted at statement i; two reads in one statement give the value when one of them does. |
| `value order` | 1792 | Each value whose parts the run reads, with those reads, in the order of its first read: the value a part lies in comes before the part. |
| `value first` | 1797 | — |
| `value point` | 1811 | A value whose last read in the run keeps it gives every counted part up after that read. A value whose last read gives it away gives up, just before that read, the counted parts read there or later: each takes a holder of its own, so the value goes whole to the place that takes it, and no part read keeps it alive past it. A value has a holder of its own when it is owned, or when it is a part that the value it lies in gave up: it gives its own parts up no earlier than the point where it took its holder (`holder point`), and a read of its parts before that point reads a value still held by the value it lies in, borrowed. A part given up whose parts were read before gives them up like one given up before their first read: what was read of it is read again from the place given (`reread under`). |
| `parts to give` | 1829 | The numbers of the counted parts a value gives up after a statement: of a constructor or a tuple, each one read; of a list, its first item and its rest, only where the rest is read once, by that statement. |
| `gives some` | 1837 | Whether a table of parts given up names any part. |
| `in list` | 1841 | Whether a part read is a part of a list. |
| `gives rest` | 1844 | Whether a part read is the rest of a list. |
| `holds own` | 1847 | Whether a value has a holder of its own where the run reads its parts: owned, or a part its value gave up, wherever its own parts were read. Why: a read of its parts before the point where it was given up reads a value still held by the value it lies in, borrowed; what decides is the place given, not the order of the reads (law 4: no order that decides). Why not "given up before the first read of its own parts", the rule before: `reads first` puts the reads in tiers for each value read from before the run, so the second part of a value is read after the parts of its first part, and that first part, given up after them, never gave its own parts up: the list in a record in the value of a combinator was copied at every round, the square (FINDINGS E483). |
| `holder point` | 1856 | The statement after which a value has a holder of its own: the point where the value it lies in gave it up, or 0 for a value owned from the start of the run. A part gives its own parts up no earlier than that point. |
| `given at` | 1863 | The value gives the parts held up after a statement: the point, and the place of each part given up there: that of the first read of each part. Why: the other reads of a part are renamed to the place of the first (`value given`); were they values of their own, a part read twice would be unpacked twice at the same place given, which the verifier of M refuses ("defined twice on one path", the first build of the rule of FINDINGS E483). |
| `outliving point` | 1870 | A value given away at a statement gives its parts up just before it, when that is no earlier than the point where it took its holder. |
| `parts outliving` | 1877 | The parts held of which a place is read at statement `at` of the run or later, or after the run: of the part itself, or of a part that lies in it. |
| `part read from` | 1883 | Whether a part, or a part of it, is read at statement `at` or later: a part borrows from all it lies in. |
| `read from` | 1888 | — |
| `later at` | 1893 | — |
| `last of` | 1898 | — |
| `given let` | 1908 | One statement of the run, its reads of parts given up before it renamed; then, for each value that gives parts up after it, each of those parts in a place of its own holding the word of its first read (`Use`), and the `Unpack`. The values of one point give up in the order of their first read, so a value comes before the parts it gives, and a part given up at the point where its value gives it unpacks the place it was given. |
| `value given` | 1916 | The statements that give up the parts of a value: it is unpacked, and each part read of it takes a name of its own. |
| `part placed` | 1936 | The part at place p given up: it is called by a name of its own from here on, and has a holder of its own. |
| `given lets` | 1943 | The `Unpack` of a value: what a list leaves is its rest, bound at the place given to it; any other value leaves nothing the program reads. |
| `reread under` | 1952 | The parts of value x read before it took its holder, those that stand up to statement `last` of the run and above it, each read again from the place given, and then the parts of each: until then they were held through the value x lay in, which is let go from here on (a part of a value that lives cannot change, 16 R9, so the word is the same). What reads them after, in the run and below it, reads the new places. |
| `borrows part` | 1958 | Whether a part read is held by the value it lies in: not the rest of a list, nor a part with a holder of its own. |
| `part reread` | 1964 | One part read again: its place is of its own, the read as it was, of the value by the name it has now. |
| `read table` | 1972 | Every read of a part in the run, by the value it reads from, in their order: one walk of the run, so a value asks only the reads of its own parts. |
| `read noted` | 1975 | — |
| `reads at` | 1980 | — |
| `block read` | 1984 | The value a part read reads from, and the shape of its block. |
| `HeldHere` | 2002 | On every path each holder is given away or let go exactly once, and no value is read after its last holder let it go: a leak or a double free is found at build time, at the function that has it. What a path holds is a number of holders for each variable, and whether it got one more on the path; a jump gives its join the holders it has, and every jump to one join must give the same. A value marked `Sole` is no part of another value, no borrowed one, and got no holder on any path to it (16 R13). A value whose last holder went is not in the table: two jumps are compared by what is alive there, not by all the function held before. Every jump to a join starts from the holders held where the join begins, so two of them differ only in what one of the paths moved since: the places moved are kept with the join, and only those are compared. To compare all that is held would cost n at each choice of a chain of n (FR-COMP-047 point 11). And whether the value may have more holders than one: it got another on the path, or nothing says that it began with one. |
| `JoinHeld` | 2006 | The holders where a join begins with the places moved since on the path, or those of the jumps to it with the places that differ there from where it began; and the parameters, by their numbers, that a jump gave a value that may have more holders than one. |
| `NotesHere` | 2011 | The notes of the frame on a path. A holder noted stands at a place in the stead of the name: the places where one stands, a value there marked 1 where it is known to have one holder and 0 where it may have more, and a cell under a number of its own (`note key`), which may hold nothing; and how many places every way here has written, as a run of them is let go only where each was. |
| type `HeldState` | 2016 | What a path holds; the faults found; the joins around the code, the innermost first; the jumps met to each join; and the places a loop of several values was met at. |
| `nothing held` | 2027 | What a path holds where a function starts. |
| `HeldAsks` | 2032 | What a walk of the holders asks: the names, the program with how each function takes what it is given, what is said of the holders of its parameters and results, and whether the result of the function walked is said to have one. |
| `owned faults` | 2038 | The faults of the holders of a function: values leaked or let go twice, read after let go, or marked sole when they are not. |
| `param claimed` | 2049 | Whether parameter j of the function of a name is said to have one holder at every call: one the function owns, by what is said. |
| `result claimed` | 2055 | Whether the result of the function of a name is said to have one holder. |
| `reached checked` | 2061 | A function that something else than a call of the program reaches is given values nobody here knows. |
| `undecided joins` | 2070 | The counted parameters of the joins of a body that nobody decided how to take: a join written after the modes were decided says how it takes them. |
| `join places` | 2076 | The counted parameters a join has. |
| `BlocksHeld` | 2083 | The verifier of the blocks that wait: on every path each block a value gave up is written by one value or let go, once, and goes past a join only as what a jump gives it, so none is lost and none is given twice. It reads which places hold a block from their types, once, and nothing of how `run reused` chose. A block waits with what the `Unpack` that gave it asked: that mark is judged there (`sole checked`), and a value made in the block with no question rests on it. |
| `block faults` | 2086 | What is wrong with the blocks of a function, the first found first. |
| `blocks bound` | 2097 | The places a statement or a join binds to a block. |
| `block typed` | 2103 | Those of some parameters that hold a block. |
| `blocks walked` | 2107 | One path after another: a choice starts each way with the blocks that waited before it, and the code of a join with those it is given. |
| `block asked` | 2122 | What was asked of the holders of the value that gives its block: a block that no `Unpack` gives there comes past a join, where the run asks. |
| `block reused` | 2127 | A value made with no question in a block of one whose holders were asked may write what another still holds. |
| `block held` | 2134 | A place born: a block waits from then on when it holds one, with what was asked of its value. |
| `blocks spent` | 2140 | Who reads a block uses it: a value written in it, a block let go, a jump that gives it. |
| `block spent` | 2144 | A block read is used; one that does not wait there was used before, or came past a join that was not given it. |
| `blocks past` | 2152 | A path that ends here with a block that still waits loses it. |
| `holders at` | 2157 | — |
| `holder known` | 2163 | What is known of the holders of a place on a path: those of the place, or the one a note holds in its stead. |
| `holder born` | 2198 | The counts with one holder for a variable that is an owner. |
| `holder made` | 2205 | A `Let` gives its place a holder when its right side makes a value: a part read borrows from its block, and a part an `Unpack` gives gets its holder there. |
| `may run` | 2212 | The functions a call of one may run: itself, and of an operation the variants the program chooses among at its start (FR-COMP-034 point 4), so what is said of each is judged at the call. |
| `made alone` | 2218 | Whether the value an operation gives has one holder: it is made there; the function called is said to give one so; or it is what an unpacking leaves of a value of one holder, the rest of a list in the list's own block, where the mark on that value is asked at the same place (`sole checked`). |
| `held count` | 2170 | How many holders of a place the path holds, zero if none. |
| `holders put` | 2174 | The holders of a place on the path from here on: the one function that changes them. |
| `holders moved` | 2182 | A place noted with the innermost join: moved when its holders are not those where that join began. |
| `since moved` | 2190 | The places whose holders are not those where the join at l began: some join between moved them. |
| `held walk` | 2226 | Walks a body counting the holders on each path and gathering the faults found. |
| `shared among` | 2253 | The numbers of the atoms whose value may have more holders than one on the path. |
| `is shared` | 2257 | Whether the value of an atom may have more holders than one: a variable no holder of its own is known of may, and so may what is written in the program. |
| `calls checked` | 2263 | What a call gives a parameter said to have one holder has one. |
| `call checked` | 2266 | — |
| `last claimed` | 2276 | Whether the result of whatever a last call of m may run has one holder. |
| `result checked` | 2280 | What a function said to give a value of one holder gives on this way has one: a variable of one, or what a function said so gives. |
| `held arm` | 2290 | An arm of a choice starts from what the path held before it; what it finds is kept. |
| `sole checked` | 2295 | A `Reuse`, an `Unpack` or a `Dec` marked `Sole` of a part, of a borrowed value, or of a value that may have more holders than one on this path is a fault. |
| `sole fault` | 2298 | The state with the fault of a place marked sole that is a part of another value, borrowed, or given one more holder. |
| `apart checked` | 2308 | A name that is only lent a value never stands beside the variable that owns it (16 R13): a write in place of a value of one owner is taken as apart from every other tensor, and so is a write in the block of a tensor at its last use. Asked at each loop that writes a block that was there: a tensor it reads at another place, and is not made apart from, is no other name of the one written. |
| `out apart` | 2313 | — |
| `block written` | 2322 | The variable whose block an output writes, with the tensors the run tests it against: none for the block of a tensor at its last use. |
| `names value` | 2329 | Whether an atom is the variable v, or a name of the same value. |
| `value named` | 2335 | The variable whose value a place names: what it was read from whole, or itself, as a value or a part of one. A place is read from one bound before it, so the chain ends. |
| `lent checked` | 2341 | And at each jump: a parameter its join is lent gets no value the function owns, by itself or by what it is read from. |
| `lent fault` | 2344 | — |
| `pair checked` | 2351 | A holder given and taken back at once is work for nothing, and hides that its value has one owner (`cancelled` leaves none). |
| `holder upped` | 2357 | The values that may have more holders than one after an operation: those it gives one more (`more held`, which the marks read too), and the parts it takes out. |
| `loop noted` | 2361 | The place a loop that gives several values is bound to. |
| `parts shared` | 2368 | The parts an unpacking gives may lie in another value too. Those of the values of a loop do not: this walk met the loop, which made each of them, and they are taken out of what alone has them. |
| `atom upped` | 2375 | The value of a variable that may have more holders than one from here on; an atom written in the program has none. |
| `note upped` | 2382 | The same where a note has its holder: the place of the note is marked so. |
| `note judged` | 2391 | A note is one more place a holder may stand at: it is given the holder of a name, and gives it back or lets it go, once. What is asked: that the name has a holder when it is noted, at a place where nothing stands; that a note given back stands; that a run let go was written, every place of it, on every way there; and that the jumps to a join bring the same notes and no path ends with one. |
| `place written` | 2405 | A place written: the next after those written before it, or one of them again. |
| `holder noted at` | 2411 | — |
| `alone mark` | 2420 | The mark of a value noted: 0 where it may have more holders than one, which stays where two ways meet. |
| `holder given back` | 2425 | — |
| `note put` | 2432 | — |
| `notes cut` | 2437 | — |
| `held given` | 2446 | The holders an operation gives away, the values it reads, then the holders it adds. |
| `fault held` | 2455 | One more thing that breaks the balance, in words. |
| `held spot` | 2459 | The state after an operation takes one atom: a holder is given away when the position keeps it, else the value must be alive; faults are added otherwise. |
| `holder gained` | 2472 | A value with n more holders on the path (one less when one is given away or let go). |
| `is alive` | 2480 | A value is alive when a holder of it is held, when the caller holds it (a borrowed parameter), or when the value it is read from is alive; a value read from a place that holds no count is a word, which no holder lets go (a truth value held as a counted member, ADR-0039). |
| `rhs gains` | 2489 | The holders an operation adds: one more for `Inc`, and the parts `Unpack` gives. |
| `held ended` | 2498 | The state with a fault for every value still held at the end of a path. |
| `note number` | 2505 | The place of a note, of a value or of a cell. |
| `held jumped` | 2510 | A jump: the first jump to a join tells what its code starts with; another must give the same, and a value that may have more holders than one by one of them may there, by its own name or by that of the parameter it is given to (`ups`). |
| `notes met` | 2523 | The notes of one more jump to a join: a value is noted by each of them or by none, and a cell by some, as it may hold nothing. |
| `jump upped` | 2535 | — |
| `jumps met` | 2540 | — |
| `jumps put` | 2543 | — |
| `consumes` | 268 | Whether a place may let its value go or change it while the operation runs: an entry that takes it, a function that owns its parameter. (A value made, a function value, a join held keep theirs whole; `Unpack` reads the parts it names, then lets the value go.) |
| `clashing` | 565 | The values a place of the operation consumes (`consumes`) and another place reads. A set, as are the values read. Why a set: an operation of n places (a list of n values written out) asked each place in a list of the others, n squared for one statement (FINDINGS E475, the wide tree: the counts of a list of 2 000 and 4 000 pairs 210 and 785 ms). |
| `clash of` | 570 | A place consumed that another place reads joins the set. |
| `vars read` | 578 | The values an operation reads at the places that do not keep them, with the values a part read there is taken from: a part lives as long as its value. (a set) |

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
| `OneHolder` | 28 | Why a variable has one holder: its value was made in the body, or whoever gave it says so, by its node of the program: a parameter of the function or of a join of it, or the result of a function it calls. |
| `Owners` | 33 | Who has one owner in a program: its functions, each with its number and its nodes; for each function, by its number, the node of its first parameter; the node of the result of function 0, the others after it; for each function with joins, the parameters these hold, each with its node; and the nodes given a value that may have more holders. |
| `WithinFn` | 43 | What a walk asks of the function it is in: the node of its result, its facts, and the node of each parameter a join of it holds. |
| type `SoleSeen` | 50 | What one walk of a function finds: the body with each block reuse and each unpacking of a value of one holder marked `Sole`, and what it gives to each node, its own result and the parameters, of its joins and of what it calls, that keep their value: why that value has one holder, or none when it may have more. And, for the joins round it, what the ways to each gave one more holder. |
| `WaysGive` | 54 | What the ways of a code give to each node: what one place of it gives, or what several codes give. It has the shape of the code, and is read once when the function has been walked (`given on graph`): lists joined at each choice would be copied once for each choice round them. |
| `owners` | 61 | Every value taken to have one holder where it could, each function is walked once and says what it gives to each node and what that rests on. A node given a value of more holders is lost, and so is each node whose value rests on a lost one: what the lost ones reach along those edges, each followed once. (A table cleared one parameter at a time until a round clears none takes a round, and a walk of the functions, for each step of a chain of parameters given in the place of one another.) |
| `unasked` | 72 | A function with each value let go marked `Sole` where it has one owner: the run does not ask. |
| `sole found` | 76 | The walk of a function once each node is known. |
| `claims made` | 80 | What the marks rest on beyond their own function, as the graph found it: the parameters and the results whose nodes are not lost. |
| `claims found` | 88 | What is said of the holders of the parameters and the results of a program, for the verifier of the holders (`owned faults`), which believes none of it. |
| `values given` | 93 | What a function gives to each node, with a node of its own for each parameter a join of it holds: the next free ones. The parameters of a function reached as a value are given values nobody here knows. |
| `given on graph` | 107 | The graph with all that the ways of a code give. |
| `node given` | 111 | What one place given a value says of its node: lost, resting on another, or nothing when the value was made here. |
| `sole walked` | 118 | The walk of a function that marks sole reuses and unpackings, with whether every path gives a new value and the calls it makes. |
| `sole param` | 126 | Adds a parameter to the places of one holder when every call gives it such a value and the function owns it. |
| `alone noted` | 133 | A variable of one holder, unless what it rests on is lost. |
| `has one` | 139 | Whether a variable has one holder at a point. |
| `sole walk` | 145 | One walk from the start of each path, with the variables of one holder on it. At a join holds what holds at every jump to it: what comes before its code is walked first, so the code starts without the variables a way to it gave one more holder, and each parameter rests on what every jump gives it. No code jumps to its own join (`verify m`), so one walk is enough. |
| `shared here` | 176 | What the ways to each join give one more holder, with the variables of one holder given one more here. |
| `shared either` | 183 | What the ways of two codes to each join give one more holder. |
| `join given` | 187 | A parameter of a join in its code: of one holder when every jump gives it a value of one. One the join does not hold has no node. |
| `call alone` | 193 | What a call of a function of the program gives; nothing is known of one the program does not have. |
| `sole cases` | 198 | The cases of a choice with their bodies replaced by the walked ones. |
| `sole other` | 203 | The walked default of a choice, if it has one. |
| `sole kept` | 210 | A holder added takes the variable out of those of one holder. |
| `sole before take` | 216 | The variables of one holder an operation finds when it takes a block: the block taken is the last use of its variable, so only the other places that take a holder count (E422). |
| `blocks taken` | 221 | The atoms whose blocks an operation takes: the value a reuse or an unpacking gives up, the tensors a loop renews. |
| `less once` | 234 | The atoms of a list, each atom of a second list taken out once. |
| `atom unheld` | 238 | The variables of one holder, less the variable of an atom. |
| `holder givers` | 244 | The atoms whose holder an operation hands on: what it stands in has it from there, and the variable no more. |
| `gives holder` | 248 | Whether the operation hands on the holder of what stands at a position. Where it makes another beside it, `adds holder` says so (handling). |
| `out marked` | 284 | An output of a loop the build knows the holders of: a block renewed of one holder needs no test; a write in place into a tensor of one holder is apart from every tensor but itself. |
| `step marked` | 289 | — |
| `sole born` | 257 | A variable bound to a value made here, or to the new result of a function, has one holder; so has the block a value of one holder gave up. Each place the values of a loop of one holder hand their parts to has one holder: every value a loop gives is new, a tensor it made or renewed or a fold, so a round that joins loops of several outputs asks no holder (FR-COMP-047 point 14). Why not every part of a tuple of one holder: a tuple made of a shared value holds it with more holders; only a loop's values are new by what a loop is. |
| `born alone` | 266 | The places whose value an operation leaves with one holder, and why. A variable bound to a value made there (`makes new`), or to the new result of a function, has one; so has the block a value of one holder gave up, and each place the values of a loop of one holder hand their parts to: every value a loop gives is new, a tensor it made or renewed or a fold (FR-COMP-047 point 14: a round that joins loops of several outputs asks no holder). |
| `alone from` | 275 | Places that have one holder for the reason given, if there is one. |
| `sole marked` | 295 | The right side with a reuse or unpacking of a value of one holder marked sole. |
| `sole calls` | 306 | What a call, or a jump, gives the parameters that keep their value. |
| `sole call fact` | 309 | The fact of one call position: its function, parameter and whether the atom given has one holder, when the function keeps that parameter. |
| `called first` | 316 | The node of the first parameter of the function a name calls. |
| `atom alone` | 322 | Why the value an operand holds has one holder, or none. |

**Why a value of one holder is found by one walk (`known owners`; 16 R13; FINDINGS E752).** A parameter has one holder when every call gives it a value of one holder, and such a value may itself be a parameter or the result of a function. That is a graph: each function is walked once, and says for each parameter and result it gives whether the value was made there or on which other it rests (`OneHolder`). The ones given a value that may have more holders are lost, and so is all that rests on them, each edge followed once. A table cleared by rounds until it stands still walked the whole program once for each step of a chain of parameters.

## `lib/middle/opt/identities.ridgun` (726 lines)

| Function or type | Line | What it does |
|---|---|---|
| `Becomes` | 36 | What a binding is known to be: the value of an atom; what a right side gives; what the last of some statements gives; the items of a list. |
| `stmt settled` | 39 | Statement n by what is known of what it reads: the identity that holds for it applied, or as it was. |
| `truths at` | 53 | What is read in place of the atoms of statement n: a place a choice around it found a truth value is that value. |
| `truth put` | 56 | — |
| `bind settled` | 64 | Statement n, which binds q, as what it is known to be. An atom held as q asks is read in place of q; one held another way is read where q is bound. |
| `items put` | 76 | The items of list q, which one join alone reads: that join is due when they are others than before. |
| `rhs known` | 82 | What a right side that binds q at statement n is known to be. |
| `atom or` | 113 | — |
| `end settled` | 121 | A call whose value is given back at once is the last act. The parameters of the join a jump goes to are asked again whether they are taken apart, now that what it gives is known. |
| `call before` | 134 | The call right before statement n whose value is q. |
| `given again` | 144 | The arguments of a call at the end of a path. Of one the function makes of itself, an argument that is what its parameter is known to be on this path is written as that parameter: in the arm where a truth value is false, false and the parameter are one value, and the parameter says what every reader of a round asks, that it is the same in the next one. |
| `parameter or given` | 151 | The parameter itself when what is given for it is what it is known to be on this path, else what is given. |
| `join settled` | 159 | A join no jump reaches is not there; the code of one that one jump reaches stands at that jump; one whose code is a value given back, or a jump, is that at each jump to it. A parameter nobody reads leaves it, with what each jump gives for it. |
| `slots given` | 175 | The slots among the parameters of a join whose code begins at c, by their numbers, that are filled whichever jump comes: every one gives a value, or each gives something and the code takes it on every run. |
| `slot filled` | 180 | — |
| `taken straight` | 187 | Whether the code that begins at c takes slot q whichever way it goes: no choice still there stands between its start and the statement that does. |
| `slots filled` | 194 | Join n with the parameters numbered ks no slots any more: what every jump fills is a value like any other, and what was taken of it is that value. A jump that gives a slot there takes it first. |
| `param filled` | 204 | — |
| `filled due` | 210 | The readers of a parameter that is filled now, due. |
| `params given` | 216 | What one jump gives stands for the parameters of its join in the whole code; one not held as its parameter asks is bound to it before the jump. |
| `param given` | 219 | — |
| `params dropped` | 225 | Join n without the parameters at some places, and each jump to it without what it gives there. |
| `items besides` | 233 | — |
| `join asked` | 237 | The parameters of a join, asked whether one is taken apart, and its code, asked whether what a jump gives answers its choice. |
| `choice settled` | 247 | A choice on a value whose constructor is known on this path, among cases that each answer for it, is its arm; so is a choice on a truth value the build knows among cases that each test a truth value; a case of another test says nothing the known fact answers, so the choice stays. The cases of M cover every value, so the last case of a choice with nothing for the rest is that rest: it needs no test, and a choice left with one way out is that way. An arm the value cannot go to here, as a choice around told, is no way out. |
| `ways settled` | 253 | The same of a choice whose cases leave one way for the rest: a case the value is told not to pass is written no more. |
| `arm alone` | 263 | Statement n, a choice, is the arm that begins at b. |
| `arms tell` | 269 | The arms of a choice, each with what its test tells of the value now asked; the rest with what it told of the value that one took the place of. |
| `arm at tells` | 276 | — |
| `told again` | 279 | — |
| `real of block` | 288 | The real a block holds, when it is known: one written in the source, or put in it in view. | 1.1.68.176 |
| `block of real` | 298 | The block that holds a real, when there is one: of one written in the source, or the one it was read out of in view. | 1.1.68.176 |
| `row over words` | 312 | An operation whose row asks its operands at run time what they are, on operands the build knows all to be whole numbers, or all truth values: the row of that operation for them (03, M). A function written for any type leaves such a row where it is opened for a type. |  |
| `row by words` | 323 | The row of the operation of row k over words, when the build knows all its operands to be words of one kind. |
| `words held` | 329 | The one kind of word all the operands are held in; none when they are of several, or one is no word the build knows. |  |
| `compared` | 339 | The truth value of row k on xs when the build knows it: a comparison of two whole numbers, or of one whole number held in a word with itself (a Real is never compared with itself here: a Real that is no number is not equal to itself). Else none. |  |
| `order judged` | 347 | — |  |
| `region known` | 361 | A row on a region made in view (16 R16): the tensor it is a region of; the count of its places, when its form says how many rows it goes along, or when it is of every axis of its tensor and the count of each axis gone along is a number small enough that the product is a word (no fold can overflow). Else none. |  |
| `row of region` | 376 | A row of a region a map goes along, written at the place q by row k of the registry (16 R16): the lanes of that row, as the lowering writes a row by its index (`group row write`), where the lanes it is made of are in view; any other goes to the entry, which asks its size. |
| `places counted` | 387 | — |  |
| `part in view` | 409 | Part k of a value built in view by a constructor or as a tuple: the atom it was built with. |
| `closure called` | 427 | A function value built in view and given every argument its function takes: a call of it, with what it took from around it first. |
| `takes as asked` | 433 | — | 1.1.68.168 |
| `answered` | 442 | Whether a question of this kind has one answer for every value of the type. | 1.1.68.168 |
| `takes all` | 445 | Whether the function of a name has exactly the given number of parameters. |
| `rebuilt from` | 455 | A value made from parts 0 to n - 1 of one value, in order, all of them, as that value is made: that value (FR-COMP-047 point 4). What it is made as is said by the shape its parts were read by, which holds wherever they were read, so nothing else is asked. A part that can change was read with a holder of its own, so it is not a part in view and the value is a new one (FR-COMP-037). |
| `all parts of` | 462 | Whether the atoms are the parts 0, 1 and on of one value, in order. |
| `is part` | 470 | Whether a place was read as part j of a value. |
| `part seen` | 476 | The value a place is a part of, when the part cannot change: the value, its shape and the number of the part. |
| `lists written` | 487 | A row on lists written with no list made only to be taken apart: two lists in view are one, the items of one in view are put on the other, a list joined to one with no item is itself. |
| `items in view` | 499 | The items of a list made in view that nothing but this join reads, as a sequence (`iv_items`). |
| `items told` | 505 | The items of a list in view, in a row. | 1.1.68.175 |
| `items under` | 508 | The parts of a sequence of items: the two of a join, none of the items written. | 1.1.68.175 |
| `items here` | 513 | The items a part of the sequence writes itself. | 1.1.68.175 |
| `joined alone` | 519 | Whether a list is read once in the function, to join it to another or to put items on it. |
| `list reads` | 530 | The places a statement reads: 1 for a list it joins or puts items on, 2 for any other read. |
| `weighed read` | 539 | One place read, with that number. |
| `read weighed` | 524 | The number of a place added to what it had. |
| `list put` | 546 | Items put on a list: one list of all of them when those of the list are in view. |
| `put again` | 557 | Items put before a list, the last one first: the first item of the list this one is the rest of gives that list back, for any number of items. |
| `rest of list` | 566 | The list a place is the rest of, when it was read so on this path. |
| `cannot act`, `row cannot act` | 256 | An operation that makes a value and does nothing else: no call, no row of the registry that acts or may stop the run (its row says it, 16 R6), no write, no read that can stop the run. |
| `folded` | 399 | Row k given two whole numbers: when its row is carried out by an operation of words, the number that operation gives, as the program would compute it (16 R6). A result that is no word is not folded. |
| `lanes made` | 576 | The lanes a group was made of, read back as the same lanes: row 0 of a tensor of one row that a `MadeLanes` made here of lanes held as those read., which no statement of the function changes or shares (`iv_changed`). |
| `tensors apart` | 586 | Whether two places cannot name one block: one was made here and is given on by nobody, or both were made here, or one was made here and the other came before anything was given the first. A word is no block, and of one nothing is known. |
| `made here` | 595 | — |
| `came first` | 599 | Whether place b, made elsewhere, came before any statement gave on the block made here at a. |
| `ways alike` | 611 | Each choice whose every way is the same code as that code, asked once, when nothing else is due, from the innermost out: a choice inside that is one of its ways then makes the ways around alike. What a value and a label are called is no part of a code. Ways are compared only when they have as many statements: each then has no more than half of what the choice holds, so a statement is compared at no more choices than the logarithm of how many there are. |
| `ways joined` | 618 | Statement n with the number of statements from it on; those of what follows it and of its arms are told. |
| `CodeNames` | 628 | What the places and the labels one code binds are called in the other. |
| `code alike` | 631 | Whether the codes that begin at the numbers of each pair are the same, but for what they call what they bind. |
| `does alike` | 641 | The names with those two statements bind, when they do the same; what follows each and its arms are not looked at. |
| `label called` | 656 | — |

**Each part once** (FINDINGS E591). A value gives its parts up at its last read in the run, and reads are
counted by name: read twice, a part has two names, and is given up at the last read of one while the
other still reads it. `body told` first makes a second read the place of the first.
- **Why not in the identities**, which already make one of two equal reads: a read moved to the start
  of its run (`reads first`) may come to lie beside its equal after they ran, and what `parts given`
  needs must not hang on the order of the passes.
- **Why along a path and not only within a run.** A way of a choice may give up the parts read above it
  (E768): read again in that way, a part would have two names there. Two ways of one choice are two paths,
  and each keeps its own reads.

**One place, one value** (FINDINGS E589, E1142). A part of a value has its name by where it lies in the value,
so two arms that match one list bind the same names, and before the parts are given up they bind them
by the same right sides. When one path gives them up and another reads them from the value, a name
would say two things, and the facts of a place (what it borrows from, how it is held) are kept by
name. `places apart` gives a place bound a second time a name of its own, and what is read from it in turn;
a parameter of a join is bound as a statement is.
- **Why not a table of facts for each path.** Every reader of a fact would carry the path it is on.
- **Why only the second.** The first keeps its name, so the text of M stays that of the
  program where one statement binds a place, which is nearly everywhere.
- **Why equal right sides have two names.** They were one name up to 1.1.69.0. They are two values, never
  there at once: a place has one slot in its function (back/lir/layout), and one name for a `||` line written in
  each of six arms kept its slot from the first arm to the last, so that all that lives beside any of them had
  fewer registers: 8 to 10 % of the time of a program on x86_64-elf.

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
| `join parted` | 33 | The join at statement n asked: a parameter of it taken apart, else the jumps to it whose choice is known sent on. |
| `set added` | 41 | The sets of the parameters of the join at l, each parameter in one: what a set asks is of the values of that set alone, for two parameters may be of two types. |
| type `PartTaken` | 50 | A part of p read, with the constructors that reach it. |
| `ApartAs` | 56 | What stands for each value of a set of parameters taken apart together: the constructors a choice on one asks, each with its test, in the order met; whether a choice has a way for every other one; the parts read; and the slots that carry them, each the number and the type of its parts. Two constructors are never there at once, so parts of one number and one type share a slot, and a type of many constructors takes as many as its widest. A value taken from a slot of the set is of the set too, and what stands for the slot stands for it. |
| `set reached` | 59 | The parameters taken apart with parameter i of the join at l, q: none when something takes one of them whole, or when no jump gives q a value built in view. |
| `built in view` | 67 | — |
| `gives on` | 73 | The parameters a place is given to, and the places taken from it. |
| `slots giving` | 77 | The slots given to a parameter, or the one a place was taken from. |
| `set parted` | 81 | The parameters of a set taken apart, those the code comes to last first: so where a constructor is known on the path to a jump, what is given on says it. |
| `standing held` | 91 | What stands for parameter q as the table holds it. It is known of the whole set before a join of it is changed: a jump may give what stands for one whose join is changed after, and a slot given to a parameter that is none is taken there. |
| `apart as` | 94 | — |
| `taking noted` | 100 | What statement n takes of q, among what stands for the set. |
| `ctor of part` | 108 | — |
| `part noted` | 113 | — |
| `ctor noted` | 117 | — |
| `ctor put` | 121 | Each constructor once, with the first test met: two tests of one differ in where the value comes from, and either tells it. |
| `ctor numbered` | 128 | The number that stands for a constructor among the parameters: one more than that of its symbol, told by the constructor alone, so what stands for a value is the same in every join. A value whose constructor is in view gives its own number, asked or not; 0 stands for a value not in view that is of none of the constructors the choices ask. |
| `asks ctor` | 133 | — |
| `stands for` | 138 | What stands for parameter q: the number of its constructor, where one is asked, and its slots, counted from 1. Every value fills one when no constructor is asked, or when the parts it carries are in every value of their type; and none does for sure when q may be empty itself. |
| `slot standing` | 144 | — |
| `slots standing` | 152 | The slots of parameter q by their numbers. |
| `slot put` | 156 | The slot of a part: its number and its type. |
| `in every value` | 159 | — |
| `stood by` | 165 | The parameter that stands for a value of the set: itself, or the slot it was taken from. |
| `params parted` | 172 | The parameters qs of one join taken apart. Those no jump has to ask the constructor of go at once: the join is written again once, and each jump once, whatever their number. Those that a jump has to ask go one after another, for a jump that asked of two at one point would have an arm for each two of their constructors. |
| `params asked` | 185 | The parameters whose constructor jump j has to ask, by their numbers. |
| `join apart` | 191 | The join at l with what stands for some of its parameters, each by its number, then the jumps to it that ask nothing, then each read of those. |
| `param apart` | 199 | — |
| `param parted` | 205 | Parameter q taken apart, a jump at least having to ask what it gives: its join with what stands for it, then each jump, then each read of it. |
| `params changed` | 218 | — |
| `asked at jump` | 226 | Whether what jump j gives has to be asked its constructor there: not a value whose constructor is known, one that is taken apart too, or no value. |
| `taken once` | 233 | The jumps that have to ask, as one: several go to a new join that gives on what they give, and that one asks. The jumps left to ask. |
| `join within` | 245 | A new join whose code is one last statement, a jump to join n: the number of that statement. A join is gone to from what follows it alone, so the new one is the first of what follows n; and its code runs before that of n. |
| `jump parted` | 258 | Jump j to the join at l, which gave a value for q, its parameter i, giving what stands for it: one that has to ask chooses by the constructor, and gives on in each arm. One that gives nothing there stays as it was: `verify m` says that it gives fewer than its join takes. |
| `jump apart` | 270 | Jump j to the join at l giving what stands for the parameters `by` tells, none of which it has to ask. The parts it reads are read before it. |
| `atom apart` | 275 | — |
| `part apart` | 286 | A part of what jump j gives for q: the atom it was built with, or a place it is read into before the jump. |
| `part sent` | 294 | A part a jump gives: the atom it was built with, or the place it is read into there. |
| `part given to` | 298 | What a jump gives for the parts of one value, by the number of the part. |
| `when others` | 301 | The arm for the constructors no choice tests, where a choice of the join has one. |
| `stands given` | 307 | What stands for a value taken apart too, given on: its constructor by its number where the path tells it. |
| `taken at jump` | 316 | The value x, of the constructor given (Nothing: of one no choice tests), taken apart: each part read into a place of its slot's own. |
| `part read before` | 325 | — |
| `part got` | 329 | The right side that reads such a part of a value. |
| `part among` | 334 | — |
| `atom built` | 340 | The atom part g of a value was built with, when it is held as the part is read. |
| `parts under` | 351 | The parts the code reads of a value of the constructor given, one for each slot: those its values alone reach, then those of the places more than one constructor reaches. |
| `part held by` | 354 | — |
| `placed at number` | 360 | — |
| `atoms standing` | 365 | The atoms that stand for a value: the number of its constructor, where one is asked, and for each slot the part it has there, or no value: no code reads that slot of such a value. |
| `slot atom` | 373 | The atom of one slot. |
| `PartRead` | 379 | A read of a part of what parameter q holds: the statement, the place read, the slot the part is in, by its place among them, and the type it is read at. |
| `reads parted` | 383 | The reads of q, and of what was taken from it, as reads of what stands for it. Where each slot is taken is found before a choice is changed: it is the choices on the value that say it. |
| `taken from` | 393 | — |
| `part read at` | 396 | — |
| `taken where` | 404 | The statement a slot is taken before, for a part read of x: the first of the arm of the innermost choice on x around the read; with none, the one that takes x itself of its slot. |
| `inner of` | 416 | — |
| `part taken` | 422 | A part read as what stands for it. The slots taken so far are kept by the statement they were taken before: each is taken once there. |
| `part put` | 434 | — |
| `choice numbered` | 438 | A choice by the constructor of a value taken apart, as one by its number. |
| `test numbered` | 443 | — |
| `jumps sent` | 450 | The jumps to a join, each that answers the choice its code begins with gone on to the arm it goes to. |
| `choice first` | 459 | The choice the code of a join begins with, when it is on a parameter of the join, with the number of that parameter. |
| `arm answered` | 469 | The arm of choice k that what jump j gives as parameter i goes to. |
| `arm sent` | 475 | The jumps `known`, whose choice is the arm of k that begins at b, as the one last statement that arm is; one that is more is made a join first. |
| `arm joined` | 484 | The arm of choice k that begins at b made a join before join n, whose code the choice is in: given the parameters of n it reads, each under a name of its own; and the jump to it, which runs before that code. A slot the arm takes is filled at every jump to it, and its join finds that (`slots given`). |
| `arm reads` | 498 | The statements of the arm of choice k that begins at b that read q. |
| `arm called` | 502 | The reads of q in the arm of choice k that begins at b, of the place that has its value there. |
| `arm hung` | 507 | The code that begins at b as the code of the join at statement `at`, before join n, and `jump` as the arm of choice k it was. |
| `first or none` | 521 | — |
| `arm instead of` | 524 | — |
| `number instead` | 529 | — |

## `lib/middle/opt/opening.ridgun` (181 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `Copy` | 33 | What a copy reads: the number of its site, the join its result goes to (none at a call in the last place), and the type of that result. |
| `CallJudged` | 36 | What a statement is to this rule: a call of a function to be opened there; one that stays for the room; anything else. |
| `call opened` | 39 | Statement n with the call it is opened, when it is one that may be; none when it stays as it is, noted when that is for the room. |
| `call judged` | 45 | — |
| `callee judged` | 57 | Each call is judged by itself, by the room the function had when its table was made, and none that is opened makes that larger: so what is said of one does not depend on the others nor on the order. A level of the recursion holds the function where it goes on after the call that comes back. A call in the last place holds nothing while the one called runs: when that one goes on after a call that comes back, a level held its room alone, and would hold that of both. |
| `level held` | 72 | The rooms no level may pass: that of the function, where it goes on after a call that comes back; and that of the one called, where a level held it alone. |
| `last to ring` | 80 | Whether a call in the last place is of a function of the ring that goes on after a call that comes back. |
| `call here` | 85 | What is alive across the call at statement n. One that became the last act of its path has nothing after it. Of operands that are not those it was measured with, each is counted as a word of its own. |
| `body opened` | 95 | The call at statement n as a copy of the body of g. What followed a call that is not the last act is the code of a join from then on, given the result. |
| `rest joined` | 112 | Statement n as the join a copy ends in, which was put from statement `first` on: its code is what followed the call. |
| `room deeper` | 121 | The calls that came with a body opened at statement n, each with what is alive across that call too. |
| `may open` | 130 | The function of a name, when a call of it may be opened: it was gone through and may be (`open noted`), and the run does not choose its code. |
| `is noted open` | 135 | Whether a call of function k may be opened, as its group told. |
| `opens number` | 139 | Whether a call of function k may be opened, in the code of the function the walk is in. |
| `runs there` | 143 | Whether every processor that runs the function the walk is in runs the code of g: what the copy of g for a set needs is in the set of that function (16 R18). |
| `stays for turn` | 149 | Whether a call of m stays a call because a turn of several rows may still be made of the round it is in (16 §2): the set of the function holds a variant of the operation, for one group or for several, and the turn puts the variant for its rows in the place of the call. Were it only a variant for one group that stayed, an operation with none would be opened as its portable definition, and the turn would not find the one for several. |
| `run chooses` | 156 | Whether the run chooses the code of a call: the callee has variants and, in a version of a round, its set holds one of them (the call then goes to it). In a version whose set holds none, the portable definition is the code, and it is opened as any function (16 R18). |
| `site copied` | 163 | The body of a function as a copy at a site, each parameter bound to the atom of the call as the function holds it (the identities read the atom in its place when the two are held alike). |
| `copy bound` | 172 | A parameter where the copy begins. Of one the body asks whether it is held once, the copy has a holder of its own, as the function had: the answer counts it, and what the caller reads after the call is another. |
| `asked alone` | 178 | The places a function asks whether they are held once. |
| `alone among` | 181 | — |
| `calls vouched` | 185 | The body of a function to be copied: what it knew when it called one that knows what its entry asked was asked before the copy too, so such a call says it. |
| `call vouched` | 190 | — |
| `copied under` | 197 | The same, with what its atoms are in the copy. |
| `end copied` | 208 | What a copy does with the value the function gives back. |
| `form copied` | 214 | One form of the copy, the bodies inside it as they were. |
| `copy param` | 222 | A parameter of a function copied at a site: its place in the copy, with the same type. |
| `HandsOn` | 227 | What a call of such a function is: a call of another, whose operands are those of the call at these places. |
| `calls led on` | 231 | The program with each call of a function whose whole body is one last call of another, given its own parameters, made a call of that other. It is an identity, so no size is asked. It goes on while the one reached is such a function too, and stops at one it has passed. |
| `hands on` | 236 | — |
| `stays named` | 245 | — |
| `call handed` | 248 | — |
| `operands taken` | 257 | — |

**Why a function for every element type gets a copy for each kind, and why so (16 R17; 03 §7; 06).** The kind of the elements of a tensor decides the code of every read and write, and 06 says no kind is tested at run time; but in a function written for every element type (`Tensor[V * n]`) the lowering knew no kind, and each read, write and tensor made took the entry of the runtime that reads the element by what the tensor is (`ElemCounted`, a tensor of such a function made as a list of lists). R17 keeps the one fact of a type M needs for this: the type of a tensor in M holds its kind (`TensorOf`), and a kind not known keeps the variable of the signature that stands for it (`ElemCounted (Some k)`). What a variable stands for is said by the call: stage 5 gave each call the types it puts for the variables of its function (05, `Inst`), so stage 7 writes the kinds of those types in the name the call or the function value holds (`ForKinds m ks`; a variable of the caller stays that variable), and the first pass of stage 8 (`kinds written`, instancing) goes from the roots over the names, makes the copy of each function for each set of kinds it is named with, and names in it what it calls for the kinds the copy fixes. A lambda, a packed message and the code of an `idem` function have the variables of the function they are written in, so they take its kinds. A variable no type, element or call of the function reads makes no copy (`kind reads`). The kinds are a table of fixed rows, so the copies are finite. A function that still holds a variable is not opened (`kinds left`): the function it would be opened into may number its own variables alike, and a copy of that function for its kinds would then put a kind on a tensor that is not its own; its copies, which hold none, are opened. A variable whose type is held as a counted value has no kind to put: the function for every type is the code for it, and a tensor of such values is its rows. The walks of a tensor in the runtime library are called with regions and drivers, which carry no type of the program: their kinds are fixed in the rounds of `open calls` from the types of M (`known kinds`). Until 1.1.68.159 that was the rule for every call, and a kind was fixed only by a tensor given or taken back bare: a tensor made for any type inside a list or a record was made as rows of values and read as numbers (FINDINGS E625). Not chosen: reading the type inside the list or the record at the call in M (a field of a record, a parameter of a function value, a message of an agent would each want its clause, and the type of M says none of them); a reader that asks the tensor what it is (06: no kind is tested at run). Not chosen: the kind as a number given beside the type (one fact in two homes, law 3; a copy for each constant has no bound of its own); a field of a function with the kind it gives (an element reads as an `Int`, so the function given to a map says nothing of the kind); the kind read from the tensor at run time in a loop (against 06 and FR-COMP-047 point 14). A value of type `V` alone stays a counted value in the copy, as 03 says nothing else of a type variable is kept: the runtime leaves a word that is no block alone when it counts holders.

## `lib/middle/opt/chosen.ridgun` (187 lines)

`versions` (16 R18; FR-COMP-034 point 4, FR-COMP-031 point 8): the variants a target runs, and the copies of a round that calls an operation, one for each set of features the target chooses among.

| Function or type | Line | What it does |
|---|---|---|
| `variants run` | 33 | The program with only the variants its target may run: those of its processor (FR-COMP-034 points 4, 6 and 8). A variant of several groups is called by no function: a turn of that many rows opens it (`wide turns`, 16 R18). A target with no processor keeps none, so each operation is its portable definition, opened as any function. |
| `WaitsKnown` | 39 | What the answers to the questions whether a function may wait (`WaitsAsked`) are read from: nobody may, where there is one thread, for nobody could take a place, so no piece is told that somebody would and a parallel form is its sequential form; nothing, where no function asks; or the functions that may. |
| `waits known` | 42 | What the questions of the functions numbered ks are answered from: the functions that may wait are found once for all of them, and only when one asks. |
| `functions at` | 48 | — |
| `waits answered` | 53 | The program with the answer to each question whether a function may wait (`WaitsAsked`): one made in the function that asks may when it reaches a row that waits, and one that is not known there may. A target of one thread has nobody who could take a place, so there no piece is told that somebody would, whether it may wait or not, and a parallel form is its sequential form. |
| `unsaid counted` | 60 | The program told how many of the questions of the functions ks are answered yes for no other reason than that a function is not known. |
| `wait question` | 68 | The function value whose waiting a statement asks about. |
| `question answered` | 74 | A function with its questions answered. A function value asked about and read nowhere else is made no more. |
| `questions unsaid` | 80 | How many of the questions of a function are answered yes for no other reason than that a function is not known. |
| `known where made` | 86 | The functions of the values made in a function, by their places. |
| `names meant` | 90 | The function an atom is, when its value is made where it is asked about. |
| `value named` | 94 | The function a value made here is of, by its place. |
| `WhyWaits` | 100 | Why a function may wait: it reaches a row that waits, or nothing of the kind but a function nobody knows, which could. |
| `atom waits` | 103 | Why what an atom is may wait, when it may: a function made here that may, or one nobody knows here. |
| `name waits` | 109 | The same of the function of a name; one the program does not have is not known. |
| `waits written` | 115 | The body with the truth in the place of each question. |
| `functions waiting` | 124 | The functions that may wait, by the keys of their nodes, each with why: those with a row that waits, that apply a value or give a row one they did not make, and those that reach one of them. In one walk of the graph of calls from those called up. Its time is that of the program and its calls. |
| `ring waiting` | 130 | The waiting functions known so far, with those of a ring of calls when one of it may wait or calls one that may. |
| `why of` | 136 | The one reason of several: a row that waits says yes whatever the functions not known do. |
| `node waits` | 144 | Why a node of the graph of calls may wait, by its own code and by those it calls that are known already. The values of so many arguments may, whatever the program makes: which of them is applied is not known. |
| `body waits` | 152 | Why the statements of a body may wait, or run a function not made there: any could. |
| `site waits` | 158 | The same of one statement. No call of the runtime the compiler makes itself waits. |
| `told never` | 166 | A function where there is one thread: nobody would take a place (`ToldAt`), so whether a piece may wait (`WaitsAsked`) is no question. |
| `told question` | 172 | Whether a statement asks one of the two. |
| `never written` | 178 | A body with both questions answered no. |
| `run here` | 183 | Whether the run of the target may take a function: a variant only on its processor, of any width; any other function, yes. |
| `versions given` | 191 | Each function of the program as `versions at` gives it, then each copy of an operation for a set that a version calls and the program has not (`copies wanted`); the copies are added after the rest. `turns`, given by the composition (`turn possible`), says whether a round takes a turn with a set. |
| `versions at` | 202 | A round that calls an operation gets its copies, its sets read from the program before the pass, so no order of the functions decides what a round gets (law 4; FINDINGS E523). The pass runs once (16 §2), on a program with no copy for a set, so no copy is visited to send its calls again: each sends them when it is made. |
| `sets reached` | 214 | The sets a round chooses among, in the order its choice tries them: the needs of each variant of each operation it reaches (`operations reached`, in the order reached and of the variants, FR-COMP-034 point 4), each after the sets of its wider forms a turn of the round takes (`variant sets`, `turns`), then those of each level of the target, widest first, then none; a set kept only when none before it is within it (`sets chosen`). A function that is no round, or reaches no operation with variants, has none. |
| `variant sets` | 226 | The sets of the variants of an operation, in their order: of each, the sets of its wider forms a turn of the round takes (`forms widened`, `turns`), widest first, then its own needs (16 R18, the sets; FINDINGS E500). |
| `choices unset` | 231 | What the verifier of M says of a round that calls itself last, reaches an operation with a variant that needs something of the processor, and has no set: it was to be the choice of its versions. The versions are made once (16 §2), and a function made later has the set of the one it was made from; this says so. |
| `sets chosen` | 238 | Each set kept once, and only when no set kept before it is within it: the choice takes the first set held, so a set that holds an earlier one is never taken and no copy is made for it (law 7). |
| `round versions` | 246 | A round with its sets: as it is with one set or none; else a copy for each set added to the program, and the round the choice of them. |
| `version copy` | 255 | The copy of a round for set fs: named `VersionOf` the round and the set; its calls of itself calls of the copy; each call of an operation sent by the set (`operation for`). |
| `copies wanted` | 263 | The copies of operations for a set the program calls and does not have, each made with its calls sent by its set; a copy may call others, made in turn. One copy for each pair (operation, set), so a copy is named by its set, never by its place in one round's choice. |
| `wanted in` | 274 | The copies a body calls that the program does not have. |
| `version missing` | 277 | — |
| `sets tried` | 286 | The choice of the copies: set j and those after it, each but the last tried on the words of features, the copy of the first held called with the round's parameters; the last set, of none, taken with no test. A set not held goes on at the label of the next (`ArmOf 0 (j + 1)`: the arms of this choice). |
| `masks tried` | 292 | Each mask of set j tried in turn by `FeaturesHeld` (whether the word of the mask the start found has all its bits, read in the record of the thread: one load, a mask, a compare, no call; R9: a word that never changes), the copy called when all hold, the next set tried when one does not. |
| `version called` | 299 | The tail call of the copy of a set with the parameters of the round. |

**Why an entry asks only what no fact of its function says (16 R19; FINDINGS E952).** The entry of a bounded round asks each condition of its round at the first and the last value of a number, and a copy of that entry that owns the items of a list (16 R21) asked them all again, though the range it owns answers most: its two ends lie between 0 and the count of the
list, as the walk of ranges asks of every call, so they are words. One function says whether a condition holds where some facts do (`is said`, middle/lower/mir): it is one of them, or the range says it. The copy that takes is written with an entry that asks the others only (`entry again`, middle/opt/bounding): the way of the rounds is read again from the round as
it stands, each condition left is asked as before, and with none left the entry is the call of the round, so nobody calls the checked copy and it is not written. The verifier reads the same function: a round that knows conditions is called by itself, by any function whose facts say each of them of what the call gives, and by one other, its entry. A round that no longer reads as one with
a count keeps its entry whole. Not chosen: the entry left out where every condition is said and whole where one is not (a clause for the case where all are); to find the comparisons again among the statements of the entry and drop those that hold (what a comparison is for is said by the condition, and would be guessed from its numbers).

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
| `LineKind` | 44 | How a statement is written in a turn: for each row, or once when its operands are the same in every row; as the call of an operation; or not at all, so the round keeps one row a turn. |
| `TurnMade` | 50 | A round written as turns, and what its entry must have asked for them (16 R19): that each number that moves is a word, and that a tensor written and another the round names are two blocks (`blocks asked`). The turn is written with sums of 64 bits, the way left and the places of its last row, and only of words are they what they stand for: of a number near the end of 64 bits the place of the last row comes out below 0, and below every size. | 1.1.68.173 |
| `turn of` | 57 | A function whose name holds a set, that is no round of one row and has none yet, as a turn of g rows (`rows of turn`) when it is one; any other function as it is. |
| `turn kept` | 66 | The round written as a turn in place of the version, and its round of one row added, when the entry of the round asked what the turn needs (`TurnMade`). Each round a turn can be made of has a bounded copy, whose entry did, and which takes the turns; the round as it is, run when the entry refuses, goes one row a turn. |
| `rows fewer` | 74 | The variants of the operations round f reaches that are run for fewer rows at once than their `by` says. |
| `fewer said` | 82 | The program that says so, each once. |
| `entry asked all` | 88 | Whether the entry of the round asked each of these facts. |
| `one row round` | 95 | The round of one row a turn: the body of the version as it was, its calls of itself calls of it (`calls sent`). |
| `widest by` | 100 | The largest `by` among the variants within a set of the operations a body reaches (`operations reached`); one where none says `by`. |
| `widths written` | 104 | The rows each of those variants is run for at once. |
| `rows at once` | 111 | The rows a variant is run for at once: those its `by` says, or the most whose groups, side by side, the registers hold, `room` bytes of them: of its widest group, given or made. A row whose group alone is past them goes by itself. |
| `turn width` | 121 | The rows of a turn (16 R18): the largest `by`; where none says `by`, `width fitted` for the rows the target keeps in flight (`tg_turn_rows`) and the widest level of the set; one with no such level. |
| `width fitted` | 131 | The widest form for several groups (8, 4, 2) not above n rows in flight whose rows keep no more vector registers of a level than it has (`registers asked`); one row at least. |
| `halves of` | 137 | The forms for several groups up to n, widest first, each half of the one before (16 R18). Each turn halves n. |
| `registers asked` | 144 | The registers h rows keep: the groups the same in every row once, those of a row h times, side by side in registers of the level's width. |
| `groups alive` | 159 | The bytes of groups alive at once in a row of the code the turn runs: of those the same in every row (with the most of those of an operation called), and the most of those of a row alive at once along the statements. A call of an operation counts with the operation's own most added to what is alive across it (`called alive`), the same whether the code stands in the round or behind a call; a row of a tensor that stays is in memory, no register (`row in memory`) (16 R18; FINDINGS E542). |
| `row in memory` | 174 | With the statements that are a row of a tensor the same in every row, a statement that reads one at a place the same in every row, or reads such a row as other lanes. |
| `called alive` | 183 | The two counts of the operation a statement calls, as its copy for g rows runs its body; none for another statement or an operation being counted. |
| `called name` | 188 | — |
| `operations alive` | 195 | The two counts of each operation the statements of a round call, and of those these call, by the key of its name. Each is counted once, after those it calls, however many calls of it there are; one that is met again while it is counted, being on a cycle, counts none there. The last count noted of a name is the first. |
| `lines counted` | 198 | — |
| `operation counted` | 201 | — |
| `tensor typed` | 211 | Whether a type is a tensor. |
| `line varies` | 217 | The places that change from row to row, with the place of a statement that reads one. |
| `RowAlive` | 224 | The groups of a row alive at a point, each with its bytes, and their sum, kept as they come and go: a statement costs the values it reads, however many are alive. | 1.1.68.175 |
| `group alive` | 226 | A group of a row alive from here, its bytes added; one alive already stays as it is | 1.1.68.175 |
| `group gone` | 231 | A group no longer alive, its bytes taken away | 1.1.68.175 |
| `alive before` | 240 | Walking back over a statement: the groups of a row alive before it (`RowAlive`), and the most bytes alive at once so far, a call counting those alive across it with the most of a row of the operation it calls. Only what the statement makes and reads changes. |
| `group asked` | 246 | A place read as a group of a row, alive before the statement; any other atom changes nothing | 1.1.68.175 |
| `wide variant` | 254 | The variant `by g` of the operation a call runs, within the set, when it has one. |
| `fewer written` | 259 | — |
| `round widened` | 268 | The turn, when the body is statements, then a switch of which one arm is statements ending in the call of the round and no other arm calls it. |
| `turn tried` | 276 | The turn, when each parameter is the same or a number moved by a number written in the call of the round (FR-COMP-034 point 6: no group goes round), the rows left are a count (`count left`), the tensors written are written apart (`blocks asked`), and `turn width` gives more than one row; with what its entry must have asked. |
| `RowKnown` | 291 | What the build knows of a value in a turn, as a value the round has when it starts: an atom (a constant, a parameter that stays); an ask of the shape of such a tensor (R6, R14); or a number q that moves by d a row, up or down, plus a constant, so that row j has q + o + d * j. |
| `Guard` | 295 | A condition the test of a turn asks: the places of its rows inside a size, a count at or above a number. |
| `TurnKnown` | 300 | What is known along the statements of a turn: the value and type of each place, the conditions asked, the operations walked through. |
| `Judged` | 310 | An operation given values of which so much is known, and whether it can stop then. What its conditions are was put among those asked when it was judged, so a second call of it with the same known has nothing to add: an operation is judged once for each such call and not once for each way to it. |
| `known started` | 312 | What is known when the round starts: each parameter that stays an atom, each number its own count. |
| `param known` | 317 | A parameter, of the function or of a join, with its type. |
| `way sign` | 326 | What a count that goes up, or down, by one adds each round. |
| `fact of` | 330 | What is known of an atom: its place's, or a constant. |
| `constant known` | 337 | — |
| `known at start` | 343 | Whether a known value can be had when the round starts: an atom or an ask of a shape. |
| `index known` | 348 | — |
| `lines known` | 355 | The statements of a turn in order, each with whether it can stop given what is known; the conditions of the test of the turn gathered. |
| `line known` | 359 | — |
| `place learned` | 363 | — |
| `value learned` | 368 | What a statement gives that is known: an atom used, an ask of a shape, a number moved by a constant. |
| `shape known` | 376 | — |
| `moved known` | 382 | — |
| `stop known` | 390 | Whether a step can stop given what is known: a row that stops, a read or write at places not known, a look up in a table of no known count, a check of sizes, an operation whose body has such a step. A step whose places are known adds its conditions to the test of the turn instead. |
| `row known` | 404 | A row read or written below a count: nothing is asked of it when the entry of the round asked it (`place asked`). |
| `size of known` | 410 | The size a value known at the start is, as the entry of a round asks it. |
| `axes known` | 416 | A read or write at places: each place at an axis known, asked inside the size of that axis. |
| `axis known` | 421 | — |
| `axis size known` | 430 | The size of axis j of a: the one its type writes, else asked of the list or the tensor. | 1.1.68.172 |
| `place asked` | 436 | Whether the entry of a bounded round asked place x inside size s (16 R19): the turn then asks nothing of it. The place is a number that moves, or one beside it. The place is a number that moves, or one beside it. |  |
| `size known` | 441 | — |
| `table known` | 446 | A look up of a group of whole numbers with no sign: the count of the table asked to hold every value of a lane. |
| `values held` | 453 | How many values a lane of such a group holds (256 for a byte). |
| `byte values` | 460 | — |
| `call known` | 468 | An operation: the body the turn runs for it (its variant `by g`, else its first definition), walked with each parameter known as its argument. |
| `body judged` | 475 | The body judged, once for what is known of its arguments. |
| `body known` | 485 | — The body is read after the identities (`simplify function`) and with a call in the last place given back (`lines given back`), the code its copy for g rows is written from: a step that can stop is judged on the code that runs, not on what the identities take away (FINDINGS E531). |
| `argument known` | 495 | — |
| `TurnsBelow` | 505 | What the narrower turns of a round made: their code, the next site, whether one was made, the facts of their rows, and the program with the copies they call. |
| `turn written` | 512 | The round of turns: a turn of g rows while g are left, then of half that, down to two; else the round of one row; each written by `turn of rows` from the site the wider left. In a round that knows what its entry asked, the round of turns knows it too of the number of each row (`rows known`). |
| `rows known` | 526 | What the entry of a bounded round asked of a number that moves, said of the number of each row of a turn after the first (16 R19 with R18): the number of row j is the number moved j times, and the turn runs only when its rows are left, so it is a value the number takes in a round. The places of the rows are made in the turn alone, so the facts hold wherever they are read. |
| `row facts` | 529 | The facts of one parameter that moves by one, said of the numbers of the rows of a turn. |
| `fact at row` | 538 | The fact k of parameter q said of the number y of a row, a place; nothing when k is of another parameter. |
| `widths rising` | 547 | The widths of the turns of a round of turns of g rows, the narrowest first: g and each half of it down to two, and each `by` below g the program wrote, so every variant has a turn that runs it. |
| `turn of rows` | 558 | A turn of h rows before the narrower turns: the statements of the rows, each number moved by h, the round called again, the test before it leading to the narrower turns, which are the code of a join of their own so each test jumps to one copy. |
| `turn rows` | 574 | The statements up to the last that can stop row after row, the rest for the g rows at once; none when a statement acts. |
| `lines to last stop` | 581 | The number of statements up to the last that can stop, that one with them; none when none can. |
| `stop index` | 584 | — |
| `rows kept` | 591 | Statements row after row: row j's in their order, then row j + 1's; then the value of each for the rows. |
| `row kept` | 596 | — |
| `rows so far` | 601 | — |
| `rows valued` | 608 | — |
| `turn asked` | 619 | The turn: g or more left, then each condition in the order the statements asked them, each leading on when it holds and to the narrower turns (at last the round of one row) when it does not. |
| `count ask` | 629 | Whether g or more rows are left: the number that moves, taken as far as the last row of the turn, does not pass the one it goes to. It is the number that moves the way is added to: the entry asked it far enough from the ends of the words for that (`word margin`), where the difference of two words may be none. |
| `guard asks` | 640 | One condition of the turn: every place of its rows inside the size, the lowest and the highest asked; or a size of so many at least. What both questions read is made before the first, where `read once` finds it. |
| `row ends` | 652 | The lowest and the highest place of the rows of the turn: for a number, its first row and its row g − 1, the lower one first; for what stays, itself. |
| `least end` | 663 | — |
| `most end` | 668 | — |
| `size atom` | 674 | The atom of a number that stays: itself, or the size it is read from. `index known` and `at start` put no other in a guard. |
| `rows started` | 683 | The value of each parameter for the rows: itself when it stays; the number of row j, the parameter moved j times, when it moves. Parameter i takes the sites from s + i * g. |
| `counter rows` | 686 | The numbers of one parameter for the rows. |
| `row counted` | 696 | The number of one more row, before those already made. |
| `counters advanced` | 703 | Each number moved by the g rows of the turn, parameter i at site s + i. |
| `counter advanced` | 708 | One number moved by g. |
| `line widened` | 719 | A statement written for the rows, while the turn holds. |
| `line in turn` | 727 | A statement whose operands are the same in every row written once; the call of an operation opened (`call in turn`); any other one statement on the lanes of the rows side by side when it has a form for them (`many rows`), else one for each row. |
| `line kind` | 736 | How a statement is written in a turn: one that changes nothing, for each row (or once). |
| `acting kind` | 743 | A statement that may act: the call of an operation; one that may only stop the run (a row that does not act, a read, a check of sizes) or writes a tensor, for each row; any other keeps one row a turn. |
| `row acts` | 755 | Whether a row of the registry acts. A row the registry lacks is refused by the verifier of M after this stage (`row unknown`); until then it is taken as acting, which makes no turn. |
| `in every row` | 760 | Whether a value is one atom for every row. |
| `value of` | 766 | The value of an atom for the rows: of its place, as the turn wrote it; a constant, the same in every row. |
| `once written` | 774 | A statement once, its operands the same in every row. |
| `atom at row` | 781 | The atom of a value at row j: the atom of every row, the word of the row, or the lanes of the row cut out (`slice cut`). |
| `rhs at row` | 789 | A right side with its operands at row j; one that reads a value of fewer rows is a fault of this stage, said where the statement stands. | 1.1.68.176 |
| `slice cut` | 795 | The lanes of row j of a value of the rows side by side, picked out once (`LanesOf` the value and j). |
| `each row written` | 804 | A statement for each row, its operands at that row; then the value of the rows (`row value`). |
| `row added` | 809 | — |
| `one row written` | 814 | The statement for row j. |
| `row value` | 821 | The value of the rows a statement wrote one each: their lanes joined side by side (`rows joined`); for a statement that gives nothing, the first; else their words. |
| `rows joined` | 830 | Values of lanes joined two by two, each pair one pick of two groups, until one value holds them all; one left over goes on to the next pairs. |
| `pair added` | 839 | — |
| `two by two` | 845 | The items of a list two by two, and the one left over. | 1.1.68.176 |
| `pair joined` | 849 | One pick of two groups. |
| `pair lanes` | 854 | The lanes of a pair. |
| `many rows` | 866 | A lane operation with a form for the rows side by side as one operation (`wide written`); a tensor, a counted value or a block for each row: none; anything else for each row. |
| `wide op` | 875 | The operation that does on the lanes of every row at once what o does on those of one; none when it has no such form. |
| `pick of` | 887 | — |
| `words alike` | 891 | Whether a value is no word of each row. |
| `cpu form` | 901 | Whether an instruction is one on the lanes of the g rows: the processor has its form for the groups one register of the version's level holds of them (`bytes held`) and the set of the version holds every need of that form; the writer holds the lanes as those registers and writes the form once for each (16 R18; ASSUMPTIONS A193). |
| `bytes held` | 909 | Of n bytes of lanes, those one register of the level of the version holds; all of them in a version with no level. |
| `turn possible` | 917 | Whether a round takes a turn of several rows with a set, as `turn of` writes it for a version of that set (16 R18, the sets of the wider forms). Asked before the rounds have their bounded copies, of the shape alone: what a turn needs of its entry is asked where one is kept (`turn kept`). |
| `wide written` | 924 | A lane operation once on the lanes of every row (a pick with its positions moved to their rows, `op widened`): lanes the same in every row repeated, a word of each row spread over the lanes of its row (`operand widened`). |
| `operand added` | 931 | — |
| `lanes a row` | 938 | The lanes a row has of an operand of a lane operation: those of its rows side by side, or those of the group the same in every row; a word has none. |
| `lanes of rows` | 945 | The lanes a row has of each operand; none when one of them has no lanes. |  |
| `rows picked` | 951 | The positions of a pick on g rows side by side: for row j, position q of the row's operands is q's place in its operand, in row j of that operand's rows, which stand after the rows of the operands before it. |
| `row place` | 956 | Position q of row j; past the operands no lane, which the verifier of M refuses (`wide form` asks first). |
| `operand widened` | 963 | An operand made lanes of the rows: lanes repeated, or words spread. |
| `atom made` | 970 | — |
| `lanes repeated` | 975 | The lanes of a group, g times. |
| `atom copies` | 980 | An atom n times. |
| `call in turn` | 990 | The call of an operation: its variant `by g` opened for the rows (`body opened`) when the set holds one; else one call of the copy for g rows of the code the call runs (`rows copy called`); none when that code has no copy, so the turn is not made at g (16 R18). |
| `rows copy` | 1006 | The copy for g rows of the code a version for set fs runs for a call of m: m's body after the identities, written for the g rows by the four lines from parameters that hold the rows side by side, its value the lanes of the rows; one for each (operation, set, g), named `RowsOf m fs g`. None when m is no operation, or a parameter, its value or a statement has no form for the rows. |
| `rows copy written` | 1012 | The copy of the operation v, written with nothing of the turn that asks but its set and its rows, which the name says. |
| `lines given back` | 1022 | The statements of an operation's body and what it ends with: a call in the last place is a statement whose value is given back (the same code), at a place above the sites of the operation; so the judgement of a call and its copy for g rows read a body that ends in a value. |
| `back place` | 1028 | The place a body only read has for what a call in its last place gives: above the sites of v. |
| type `RowsParam` | 1032 | A parameter of a copy for g rows: its parameters, the place the body reads, and its value there. |
| `rows copy of` | 1035 | The copy, when every parameter has a form for the rows, its value is lanes, and its body is statements that give a value and write no tensor. |
| `rows param` | 1047 | Parameter i held for g rows: lanes as the lanes of the rows side by side, a word as g words (at the sites below the first site of the body), a tensor as itself, the same in every row. |
| `place added` | 1057 | — |
| `rows body` | 1064 | The statements of the operation written for the rows, and its value. |
| `rows value` | 1080 | The value of the copy: the lanes of its rows side by side; lanes the same in every row, repeated for each row. |
| `rows copy called` | 1088 | The one call of the copy in a turn, the place of the call the lanes of the rows side by side; none when an argument has no form for it (a tensor not the same in every row). |
| `argument rows` | 1104 | An argument of the copy: lanes of the rows side by side; lanes the same in every row, repeated; a tensor the same in every row; a word of each row, or the same word g times. |
| `body opened` | 1122 | An operation opened for the rows: its body, its calls sent by the set (`operations sent`), written with each parameter the value of its argument; the place of the call the value it gives. None when the body is not statements that give a value, writes a tensor, or has a statement with no form for the rows. |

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
| `RoundBounded` | 52 | A round its count bounds, in the three functions it is written as: its entry, under the name of the round; the bounded copy, which knows what the entry asked; and the checked one, the round as it is. |
| `bounded round` | 55 | The round so written; none of any other function. It is a step that closes a function (16 §2), so it is asked once of each, and never of what closing made. |
| `round copy` | 61 | A copy of the round under name m, its calls of itself calls of the copy, knowing what the facts say. |
| `bounds found` | 71 | The round as a turn reads it (statements, a test, one arm that calls the round), the rounds left a count, and a fact to ask. The arm may choose again, and call the round at the end of each choice: the counter is a number every one of those calls moves by the same. Each parameter is the same, a number that moves, or a state the body replaces (06, `recursion shape`): a state has no step and no fact, as R19 bounds a round by its counter whatever else goes round in it. |
| `steps by place` | 87 | The steps of a round by the place of their parameter. |
| `line at` | 90 | The turn with a statement written last at the place given. |
| `round called` | 96 | The arguments of a call of the round at the end of a path. |
| `steps sent` | 102 | What one call of the round gives each parameter, put with what the others give it, by its number. |
| `steps given` | 109 | The parameters that are the same or a number moved by one, with their step; a state is left out. |
| `step of all` | 113 | The step every call gives. |
| `step within` | 120 | The step of the calls that move it, the others giving it back the same: it then takes values between its first and that moved by the step in every round, which is what a fact asks of it. |
| `every round` | 128 | The statements every round runs, each with whether the last one, which does not call the round, runs it too: those before the test, and those the arm that calls the round starts with. |
| `facts of` | 139 | The facts of a round: each number that moves stays a word, and each that stays and that every round reckons with is one (`words reckoned`); then, for each statement of the body, a place at such a number on an axis of a tensor that stays, and its sum or difference with a word that stays; then the places beside such a number that every round reads or writes. A place beside it that only some rounds reach has as a rule a test of its own before it (the next item, if there is one): asked at the last value it fails, and the round would keep every test for one that never stops it. A fact asked by several steps is asked once, up to the count when one of them runs in the last round. |
| `words reckoned` | 155 | The numbers that stay among the operands of an operation on whole numbers. Asked at the entry, none of them is tested in each round, in the test of the round above all; the regions of a map bring theirs (its count, where its rows lie). |
| `word stayed` | 161 | The place of an atom, when it is a whole number that stays. |
| `is moved` | 166 | — |
| `at the number` | 172 | Whether a fact is of the number itself, not of one beside it. |
| `step facts` | 179 | The facts one statement asks, each marked as running in the last round unless the arm that calls the round has it. |
| `rhs facts` | 186 | The facts a right side asks, by the numbers beside those that move (`numbers beside`) and the sizes the round reads. A row is asked inside the count it is checked below. |
| `number itself` | 199 | Whether a place is one of the numbers that move, itself. |
| `is staying` | 202 | — |
| `size staying` | 206 | Whether a size is the same in every round. |
| `word staying` | 212 | — |
| `axes facts` | 216 | The places at a number that moves, or beside one, on each axis of t. |
| `axis fact` | 219 | A place at a number that moves, or beside one, on axis j of tensor t. |
| `place fact` | 224 | — |
| `sum facts` | 231 | A sum of a number that moves and a word that stays, either way round; its difference, the number first (the word less the number may be one past the words). |
| `facts once` | 240 | Each fact once, in the order they are met; one of several statements is asked up to the count when it is for any of them. |
| `entry asked` | 250 | The entry: the rounds left, asked not below 0 (else the first and the last value of a number would change places) and few enough that no number passes 64 bits on its way (`few rounds asked`), then each fact at the first and the last value of its number, in order; each test leads on when it holds, and to the checked copy when it does not; past them all, the bounded copy. Places from the free site of the round: five for the count, then sixteen for each fact. |
| `entry written` | 255 | The entry of a round whose bounded and checked copies have these names. |
| `entry again` | 270 | An entry written again for a copy that knows more than it: it asks the conditions of its round for which `asks` holds, those no fact of the copy says, and with none left it is the call of the round. Any other function, one that does more than choose between the two, and an entry whose round no longer reads as one with a count, is as it is. |
| `ends chosen` | 285 | What a function that knows nothing and only chooses may choose: the rounds that know what it asks, each with its code, and the functions besides. It only chooses when no line of it acts and each of its ends hands its own parameters on: what is written in the place of its body rests on that, so it is asked of the body, and not of who opens what before. |
| `own params` | 294 | The parameters of a function, as it would give them on unchanged. |
| `end chosen` | 298 | What a place of a body that only chooses ends in: a function given `own`; nothing where it does or ends otherwise; no answer where it goes on. |
| `few rounds asked` | 311 | The rounds asked few enough that the last value of each number is the one its steps give. A number goes its pace in each round, and a product of the two past 64 bits may give a last value inside every size the entry asks while the values between are outside. For a pace up to the step of the counter the count itself says it: the rounds times that step are the way of the counter, a number. A last value past 64 bits by its sum alone is no word, so the ask of the word refuses it. |
| `pace of` | 317 | How far a number goes in each round; 0 for one that stays. |
| `rows counted` | 325 | The rounds left into place n (d and e its own): the way from the number to the value it goes to, with the slack of the comparison (one when it holds at the value itself), in steps of the number, a part of a step being one. |
| `fact entered` | 339 | One fact put: the last value of its number (`number ends`), then its condition at both values. Where it has none to ask, the statements of its number go, as nothing reads them. |
| `condition entered` | 347 | The condition of a fact at the lowest and the highest value of its number: both words as far from the ends of the words as a number beside one may be (`word margin`), one of them when the number stays; both, moved as the place is, inside the size of the axis; the sum and the difference of each with the word, words; one question for two tensors. |
| `size entered` | 362 | The atom of a size, read when it is that of an axis. |
| `number changed` | 369 | Operation o of a number and one written, at place q, and the atom that has it: the number itself, with no statement, where the one written changes nothing (`none`: 0 of a sum, 1 of a product). |
| `number ends` | 376 | The statements of the last value of number q, and its lowest and its highest value: q moved by its step times the rounds left (one less when no step of the fact runs in the last round), at sites s, s + 1 and s + 14. |
| `word entered` | 391 | A number a word at least d away from each end of the words. |
| `summed entered` | 398 | The sum (or difference) of each end of a number with word w, both words. |
| `tensors asked` | 405 | What the entry of a round of a version asks of its tensors, so that the round may go several rows a turn; nothing when it cannot. |

## `lib/middle/opt/rounds.ridgun` (635 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `ParamRole` | 29 | What each self call gives a parameter: the parameter itself, a value of it and constants alone, or a value the body makes. |
| `fused program` | 32 | The program with each function that calls itself only in the last place split into an entry and a round when that gains, the others unchanged. |
| `recursion shape` | 36 | For each parameter, its role in the self calls of the function. |
| `role at` | 42 | What every self call gives parameter i of a function: itself, a value of it and constants, or a value the body makes. |
| `counted from` | 52 | A value of q and constants alone: q, a part of it, or, for a word, an operation whose operands are such values or constants. An operation on a counted value gives a new value (every result of the runtime is new): a state. |
| `entry and round` | 65 | The function, or its entry and its round when every self call is last and a state is counted, a part can be read once, or whether two tensors are apart can be asked once (`guards kept`); the round carries as lanes the groups it reads so (`lanes carried`). |
| `lanes carried`, `hand env`, `group param`, `carried if`, `group kind`, `whole read kind`, `going read`, `tensor read`, `param laned`, `whole reads laned`, `lanes named`, `tensor where read`, `code reads` | rounds.ridgun | A parameter of a round that the round reads as the whole lanes of one group crosses the round as those lanes (`LanesIn`) when every call of the round hands it a tensor the body made of lanes of that group and shares with nothing else, and no path that goes on to a call of the round reads it as a tensor; its reads of whole lanes are the lanes; a path that leaves the round makes the tensor where it first reads it, before a join whose code reads it. |
| `handed to round`, `calls handed`, `group let`, `lanes read before`, `group atom`, `lanes at hand`, `made lanes`, `changed besides round`, `statement changed besides`, `unread made dropped` | rounds.ridgun | The calls of the round in the entry and in the round hand each group carried as the lanes its tensor was made of (else read from it, at `Handed Returned j`), when no statement other than a call of the round changes or shares that tensor; a tensor made of lanes that nothing reads then is not made. |
| `HandLet` | rounds.ridgun | 388 | A read of lanes before a call of the round: its place, its lanes, the read. |
| `let typed` | rounds.ridgun | 362 | The place and the type a `Let` sets. |
| `held type of` | rounds.ridgun | 366 | The type of a place held with its type. |
| `state counted` | 73 | Whether a parameter is a state each round makes anew and is held as a counted value. |
| `same places` | 77 | The places of the parameters that every self call gives back unchanged. |
| `same place` | 80 | The place of a parameter whose role is the same, as a list of zero or one place. |
| `read once` | 86 | The parts read at the start of the body, before any choice, from parameters that stay the same or from parts read so: each round reads the same word, which cannot change. |
| `entry of` | 93 | The entry: the body, whose self calls go to the round with the parts read once. |
| `round of` | 99 | The round: the parts read once are parameters, and its self calls go to itself; it keeps what the function it is written from knows, for the parameters still its own (16 R19; FINDINGS E541). |
| `without reads` | 107 | The body without the lets at its start that read the parts moved to the entry. |
| `guards kept` | 121 | The pairs of parameters a round is guarded for and gives back the same, each once: the tensor a loop writes in place and one it must be apart from. |
| `guards let`, `guards out`, `param holding`, `pair once` | rounds.ridgun | The pairs of one statement, of one output of a loop; the place of a parameter among the parameters; a pair put once, in either order. |
| `apart entered` | 143 | An entry and its round, with the copy of the round that has no guard for the pairs (`ApartOf`): the entry asks each pair at its start and each of its calls of the round goes to the copy when every pair is apart, else to the round as it is. |
| `guard named` | 175 | A guard given its place among those of a round, once. |
| `carried by` | 293 | The groups a round carries by the number of the parameter each is. |
| `tensor put` | 313 | The tensor of a group laid before each statement that reads it whole; a join whose code reads it has it laid before the join. |
| `read as` | rounds.ridgun | 322 | A body that reads one place under another name. |
| `CodesReading` | 334 | Whether a body reads a place anywhere, and the joins met so far whose code does: found in one walk, so no code is read again for each join around it. |
| `codes reading` | 336 | Whether a body reads a place anywhere, with the joins whose code does: one walk, the joins of the inside put in as it goes. |
| `kid reading` | 344 | The walk of `codes reading` over one body under a statement, joined to what was found. |
| `join noted` | 349 | A join put among those whose code reads the place, when its inside does. |
| `pair asked`, `param atom`, `calls parted` | rounds.ridgun | The question of one pair at the start of the entry; the atom of a parameter by its place; every call of the round in the entry behind the answers. |
| `guards named`, `guards left`, `out parted` | rounds.ridgun | The pairs as the round names its tensors; the body, and one output of a loop, without the guards the pairs answer. |
| `CarriedGroup` | rounds.ridgun | 202 | Parameter `cr_index` of the round, at place `cr_place`, carried as `cr_lanes` lanes of `cr_elem`. |
| `TensorUse` | rounds.ridgun | 206 | Whether a path goes on to a call of the round, and whether such a path reads the parameter as a tensor. |
| `HandEnv` | rounds.ridgun | 211 | What handing the groups to a call of the round reads: the round, the groups carried, the value and the type of each variable of the body, and the variables a statement other than a call of the round may change or share. |
| `unread whole` | rounds.ridgun | 241 | Whether a round never reads the tensor of c but as its lanes. |
| type `RoundCost` | 437 | For a function that calls itself, what a round pays beyond its own work, each with its place: the self call is not the last act; a call of a function that was not opened; an application of a function not known; a block reserved (a value made that took no block); a holder asked at run time. An empty list is "one loop". The driver prints it; no stage does. |
| `round costs` | 443 | For each function that calls itself, what a round pays beyond its own work. |
| `told costs` | 450 | What `ridgunc steps` tells: each function of the file that calls itself, with what a round pays in the program of the build when the build reaches it, else in the program of every function of the file (E427). One line for each function written in the file (`one line each`). |
| `one line each` | 459 | One line for each function of the file: the names stage 8 makes of one function (a copy for each kind of elements, a version for a set of features) are that function. Of those that call themselves, the function as written when it is one of them, else the first in the program: the copies differ in the kinds and the sets they run on, not in the calls they make (E551). Why not a line for each copy: the line names the function as written, so two lines of one name say nothing more and the check of the command line asks one. |
| `first told` | 464 | The walk of `one line each`: a name is told when no name of its function was, and it is the function itself or the function has no line of its own. |
| `is own name` | 473 | Whether a name is the function as it is written, not a copy stage 8 made of it. |
| `built costs` | 478 | The costs of a function in the program of the build, or those given when the build does not reach it. |
| `first costs` | 483 | The costs of the first line found, or those given. |
| `costs of a round` | 487 | What a round of a function pays, gathered from every form of its body. |
| type `RoundPaid` | 441 | What the paths of a body pay: whether one reaches a call of the function itself, and what the statements on such paths pay. |
| `round paid` | 491 | The walk of a body: a statement pays when its path goes on to a call of the function itself; an arm that ends otherwise is the last round and pays once; a jump reaches the call when the code of its join does (E423). |
| `join reaching` | 503 | The joins whose code reaches the call, with one more when its code does. |
| `let paid` | 510 | A statement with the path after it: paid when it is the self call or the path reaches one. |
| `paid arms` | 515 | The arms of a choice: reached when one of them is, with the costs of those that are. |
| `rhs paid` | 527 | What one statement pays, by its right side: a self call not last, a call of another function, an application, a block made, a holder asked. |
| `round line` | 552 | One line for a function that calls itself: "one loop", or what each round pays and what to change. |
| `step line` | 559 | One line of `ridgunc steps`: `name: taken`, or `name: not taken: ` and the first reason, the name as written (FR-COMP-036 point 8, E409). |
| `copies line` | rounds.ridgun | 565 | The line `ridgunc steps` prints of the copies the build made, by the rule that asked for them (16 R7): a build that is slow for its copies shows it here. |
| `left lines` | rounds.ridgun | 573 | And a line for each copy the memory of the build did not hold (16 R7): the function that is called as it is written, the one it was to be copied for, and that memory. |
| `staying lines` | rounds.ridgun | 582 | And a line for each call that would be opened and stays, as with the body in its place a level of the recursion would take more of the stack (16 R23). |
| `kept lines` | rounds.ridgun | 590 | And a line for each function whose code after a choice is written once, though a copy for each way would pay, because the copies are past what the processor of the row keeps at hand (16 R27, 01 A5): how many such codes it has, and that size. |
| `far lines` | rounds.ridgun | 598 | And a line for a program so large that its near references would not reach: about how much code it comes to, by the bytes of a statement on that target, and how far one reaches (07, *A reference further than its field*; 01 A5). |
| `fewer lines` | rounds.ridgun | 605 | And a line for each variant a round runs for fewer rows at once than its `by` says (06, *A turn past the bound*; 01 A5): the rows it says, and those the registers hold. |
| `whole lines` | rounds.ridgun | 611 | And a line for each parameter a function only takes apart and is given whole values all the same, as the copies for what they are made as are past what they may be (16 R6; 01 A5). |
| `past text` | rounds.ridgun | 615 | — |
| `closed lines` | rounds.ridgun | 620 | And a line for each function called whose calls stay for its size (06, *Inlining*; 01 A5): that size, and the most one has that is opened. |
| `framed lines` | rounds.ridgun | 626 | And a line for each function that holds lines or `mut` names in its frame, as more joins need them than their writes pay for (06, *Cells*; 01 A5). |
| `noted lines` | rounds.ridgun | 632 | And a line for each function that notes values in its frame, as more ways let them go than the reads pay for (06, *A run of cells is let go by one statement*; 01 A5). |
| `copy as asked` | rounds.ridgun | 637 | — |
| `mb of` | rounds.ridgun | 644 | — |
| `unsaid line` | rounds.ridgun | 648 | The line the dump of stage 8 prints of the ranges whose pieces may wait because nobody knows their function (16 R15). |
| `unmade line` | rounds.ridgun | 653 | The line the dump of stage 8 prints of the copies the walk of ranges refused where one would have taken the items of a list (16 R15, R21), and how many of them were refused for each thing the walk is about; one may be refused for more than one. |
| `lists lines` | rounds.ridgun | 663 | The line the dump of stage 8 prints of the lists a function goes over (16 R21): those the modes give a function to own, then those whose items a copy of it takes, in the same order, and after them any that was not owned. The two are answered on two programs, so each is said. No line where there is none. |
| `lists taken` | rounds.ridgun | 673 | The lists whose items the copies of a program take, each once, by the function under the copy. |
| `list noted` | rounds.ridgun | 679 | A list put before those found, when it is not among them. |
| `lists keyed` | rounds.ridgun | 685 | Some lists by the keys of their functions. |
| `list among` | rounds.ridgun | 689 | Whether a table of lists has this one. |
| `list taken` | rounds.ridgun | 693 | The list whose items a function takes, by its name, when it is a copy that does: its place among the parameters of the code under the copies. |
| `code under` | rounds.ridgun | 700 | The function under each layer of a copy that takes lists, or lends them. |
| `lists text` | rounds.ridgun | 710 | Some lists, each by the function and the number of its parameter. |
| `name as written` | 715 | The name of a function of M as the program writes it: a row by its words, a round by its function. |
| `cost text` | 733 | The sentence that says one cost of a round and what to change. |
| `applied value` | 519 | A function value applied: the place that holds it. |

## `lib/middle/opt/instancing.ridgun` (185 lines)

| Name | Line | What it does |
|---|---|---|
| type `NamedBy` | 28 | How a function is named by another: with the kinds written for its variables; or as a unit of the same function of the source (a lambda, a message packed, the code of an `idem` function), whose variables are those of the function that names it. |
| type `KindReads` | 32 | The variables of an element kind each function reads, by its number: on its own types and elements, or handed on to a function that reads them. No other variable makes a copy. |
| `VarRead` | 35 | Variable v of a function, and how its code reads what v stands for. |
| `kinds written` | 40 | The program with a copy of each function for each set of kinds it is called with, and nothing its roots do not reach: the functions in the order they were written, then the copies as they are met. It ends: the kinds are a table of fixed rows and the variables of a function are finite. |
| `is kinds copy` | 46 | Whether a name is that of a copy for kinds (R17). |
| `code for kinds` | 52 | The code of the function a name says: that of the program, or its copy for the kinds of the name; each function it names then named for the kinds this copy fixes. |
| `names for kinds` | 61 | — |
| `name for kinds` | 66 | A name in a function of symbol s written for the kinds ks: a function called with kinds, those kinds, each variable of s as ks says; a unit of s, for ks themselves; any other name as it is. |
| `kind handed` | 73 | What a call says of a variable of its callee, in the copy of the caller for the kinds ks. |
| `kinds of name` | 80 | A name with the kinds that are known and that its function reads; the plain name when none is. |
| `copies for` | 90 | Whether a function that reads a variable so has a copy for the kind a call says of it: for a real, however it is read; for a kind of whole number, where it is that of the elements of a tensor; for a way a value lies, where the table says so; for a type with no real, where values that hold it are compared: the function as written reads every part. |
| `kind reads` | 101 | The least set that holds the variables on the types and the elements of each function, and each variable a function hands on to one in the set: one walk of the names backwards, each variable of a function once. |
| `read key` | 111 | What tells a read from another: the function, the variable, the way. |
| `way read` | 115 | A number of its own for each way a variable is read. |
| `keys order` | 122 | — |
| `namings` | 128 | The functions function k names, each by its number, with how. |
| `naming` | 131 | — |
| `hands variable` | 139 | The variable of the function that names another which stands for variable v of the other, if any. |
| `variable handed` | 143 | — |
| `variables read` | 152 | The variables the code of a function reads: on the elements it works on and on the types of its tensors, on the types of its other places and in the crossings of its reals, in what its calls through function values say, and in the values it compares. |
| `variables left` | 164 | What is said of a function that still names a variable of its signature: after the copies are made none does (16 R17), so a type goes from one function to another as it is. (A comparison that reads every part names the variables it hangs on, and no type.) |
| `variables compared` | 170 | The variables the comparison of a statement hangs on, read as they are compared. |
| `variable read` | 175 | — |
| `held reads` | 180 | — |
| `held read` | 183 | — |
| `body places` | 188 | — |
| `sigs asked` | 196 | — |
| `kinds put` | 206 | The copy of a function with each variable of ks the kind ks gives it, on the type of every parameter, place and tensor and on every element read, written or made (16 R17). |
| `names agreed` | 214 | The body b with one type for all the names of a value. A crossing that is no work in a copy (`crossing put`) is a move: what a step gave as any value, and the value of the variable, which the copy knows, are one value with two names, and the first is the one that stays (`simplify`). |
| `moves typed` | 222 | That body, and what its first straight run of lines says of the places its moves read: the type of the name each is moved to. Read from the last line up, so a move of a move says it too, and lines between the two change nothing. A run ends at a choice: there the values of one place may be told apart, and what a branch says of a place holds in that branch alone. It ends: each turn takes a part of the body. |
| `type of name` | 237 | The type of the name q, written t: where t says nothing of the value, what the moves of q say. |
| `move said` | 243 | What is said of the places moves read, with the line that gives r a name of type t. |
| `fixed put` | 249 | The kind a call hands on, a variable of the caller as the copy of the caller knows it. |
| `kind put` | 254 | — |
| `held put` | 259 | — |
| `type put` | 266 | — |
| `variable held` | 278 | The type of a value of a variable of the signature the copy is made for as k says. |
| `body put` | 284 | — |
| `names agreed` | 214 | A body with one type for all the names of a value: a crossing that is no work in a copy is a move. |
| `moves typed` | 222 | That body, and the type its first straight run of lines says of each place a move reads. |
| `type of name` | 237 | The type of a name: where its own line says nothing of the value, what its moves say. |
| `move said` | 243 | What is said of the places moves read, with one line more. |
| `fallback put` | 292 | — |
| `callee put` | 296 | — |
| `rhs put` | 302 | What a binding computes, with the types known for this copy put in the place of those it was given. |
| `row known` | 321 | The row a comparison goes by, where the kinds ks say of its variables whether one holds a real. |
| `crossing put` | 327 | A crossing of a real is work where the value is one; where it is a value on both sides, none. |
| `step put` | 333 | — |
| `out put` | 339 | — |

## `lib/middle/opt/specialising.ridgun` (519 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `CopyAsk` | 46 | A copy asked for: the function, and what the call fixes of it (`CopyFixes`): a function value a slot is given (16 R7), or the kinds of its variables of element kinds (16 R17). |
| type `CopyFixes` | 50 | What a call fixes of its callee: the function value a slot is given, with how many values it took (16 R7); the kind each variable of an element kind stands for (16 R17). |
| type `Sent` | 55 | What the walk of a function gives: its body with each known site sent to its copy, and the program with those copies. A copy is made where its site is met, so that a function value built of others is given, further on in the same body, as the whole that it now is. |
| `Sending` | 58 | What goes along such a walk: the program so far, and the copies that this walk was the first to leave. |
| `slots found` | 62 | The slots of some functions, by their rows of the graph and of the uses, added to those of the functions they hand to, which are known (`was`). |
| `slots known` | 65 | The slots known before with those just found. |
| `part numbered` | 69 | Each function of one part of the graph of calls, under the first of the part. |
| `sites copied` | 75 | The program with the known sites of one kind of function k sent to their copies. A copy the program has is shared; one it has not is made. |
| `sites known` | 83 | Whether function k has a known site of a kind: its walk gives another body. |
| `sites told` | 86 | — |
| `copy sent` | 90 | What a site goes to: the copy it asks for, which the program has or is given; or nothing, when the memory of the build does not hold it, and the site stays as it was. |
| `copy without room` | 99 | The memory that does not hold the copy a site asks for; none when there is room: the program has it already, or it is one for forms, or the memory holds it beside the others. |
| `room short of` | 108 | The memory of the build when it does not hold so many statements: those of the program as it stands, with the calls opened so far and the functions lost and not yet left out, and those of the copy asked. A copy counted as it was written, before its calls were opened, was a tenth of what it came to in a program of short functions. It holds no more from the first copy left on: one answer for the rest of the build (16 R7). |
| `bytes of build` | 118 | The memory of a build, in bytes: what one asks whatever its size, most of it the room of the threads that wait for the tools of LLVM, and what each statement of M adds, of the most the program had while its calls were opened. Both are of the address space of the process, the strictest of the bounds a build is given (driver/settings, `memory given`), as it holds what the process reserved and did not touch. Measured on 2026-12-31 on the dearest of three targets (x86-64 by LLVM and by the encoder, WebAssembly) over two programs: the compiler, 530 586 statements and 1 398 336 KB, and a row of functions whose copies double, 195 333 and 787 544 KB (tests/runtime/run-statement-size.sh). |
| `bytes of statement` | 121 | — |
| `copy left` | 125 | One more copy that a memory of so many bytes does not hold, told by the walk that is the first to leave it. |
| `room said` | 134 | The memory of a build as the driver says it: some bytes, or no bound. |
| `room given` | 139 | The program with the memory its build was given, in bytes. |
| `copy put` | 143 | The program with the copy a site asks for. |
| `copy written` | 149 | The program with the copy written: none when what is called is no function of the program, or the value given is none. |
| `applied slots` | 159 | For each function, which parameters are slots to copy for: the greatest set that is only applied or handed on to a slot of the same symbol, found from the slots of the start by one walk (`slots held`). |
| `first slots` | 167 | The slots of a function to start from: those not fed a value made again (`fed slots`). |
| `first slot` | 171 | A slot to start from: read at least once, and only applied or handed on. |
| `slots held` | 181 | The slots that stay: the greatest set inside the slots of the start where each slot a slot is handed to is of a function whose code the run does not choose, and stays. A slot closes when one it is handed to is closed, so the slots that close are those that reach a slot closed at the start along the edges `handed to`, found by one walk of those edges backwards, each slot closed once: each slot and each use once. Why: a round over every slot until none closed took one round for each function of a chain of calls that hands a value along, a square in the length of the chain (a chain of 750 and 1 500 functions: the first round of `specialise` 170 and 617 ms, FINDINGS E480). Why not the rounds with a list of the slots that changed: the walk is that list, written once. |
| type `SlotWalk` | 190 | The slots of every function as numbers: each slot open at the start, the slots handed to each, by the slot handed to (the edges backwards), and the slots the walk starts from. |
| `base put` | 193 | The number of the first slot of each function, in the order of the rows. |
| `row edges` | 197 | The slots of a function, each with the uses of its parameter. |
| `params used` | 202 | How each parameter of function k is read. |
| `slot edges` | 206 | A slot open at the start is open, with its uses; one closed at the start starts the walk. |
| `use edge` | 217 | A use of a slot: applied, nothing; handed to a slot of a function whose code the run does not choose (16 R7: `parts` hands the piece back to `places`), an edge back from that slot; anything else starts the walk from it. |
| `handed target` | 228 | The number of the slot handed to, when its function is of the program, has no variant for a processor and has that parameter. |
| `handed known` | 236 | Whether slot j of the function named m, which is not among those asked, is open. |
| `closing` | 244 | The walk: each slot taken from the list is closed, and each open slot handed to it closes and joins the list. |
| `row walked` | 251 | The row of a function after the walk: each slot open when its number is. |
| `fed slots` | 260 | The slots of functions of its own part of the graph of calls that a function gives a value that is none of its parameters: such a slot changes from call to call, and a copy would ask for a copy for each value made again, so it is no slot to copy for. |
| `one part` | 264 | Whether two functions lie in one part of the graph of calls (`call parts`). |
| `slot fed` | 272 | The slots fed so, by the number of their function and their place in its row. |
| `sites sent` | 280 | One walk of a function with the function values built and the types of the places in view: a call, or a value built, that gives a slot one of them goes to its copy; a call that fixes kinds goes to the copy for them. |
| `SiteKind` | 286 | Which known sites a walk sends: those that give a slot a function value, or those that give a region of a known form. What is known of a value goes from the callers down, before a call is opened; a copy for forms is made of a body whose calls are opened, so from the functions called up (walks). |
| type `SiteView` | 290 | What a walk has in view: the function values built, the types of the places bound, the type of what the function gives (what a call in the last place takes back). |
| `sent walk` | 293 | The walk of a body with what is in view (`SiteView`), sending each known site to its copy and gathering the copies asked for. |
| type `SentRhs` | 318 | A right side sent to the copies: the form and the copies it asks for. |
| `rhs sent` | 321 | A right side, whose value has type t, with its call or function value sent to a copy, and the copy asked for. |
| `region seen` | 338 | — |
| `closure seen` | 343 | The table of function values built in view with the place of a closure added, unchanged for any other right side. |
| `sent cases` | 347 | The cases of a choice with their bodies replaced by the walked ones. |
| `call sent` | 356 | The copy a call that takes back a value of type t goes to: for a function value a slot is given, else for the kinds it fixes. |
| `known forms` | 368 | The regions made in view a site of m gives to a parameter of m of a region type: by the place of the parameter, the form and the atoms of each. None when m is not a function of the program, or is the round a loop goes on in when its tests do not hold: they asked what a copy of it would ask. |
| `region given` | 377 | — |
| `form of given` | 384 | — |
| `argument given` | 388 | Argument j of a call sent to a copy for forms: the atoms of the region given there, else itself. |
| `known slot` | 397 | The first argument that gives a slot of m a function value built in view: the copy asked for, and the arguments of the copy (what the value took from around it, in the place of the value). |
| `values numbered` | 409 | The program with a number for each function of its own whose value a body makes. |
| `one numbered` | 412 | The program with a number for one function value, when it had none. |
| `number given` | 421 | The number of a function value, when it has one. |
| `number to give` | 427 | The number of the value v for parameter j of m, function k, when a copy can be made for it. |
| `lies apart` | 433 | Whether no function lies above parameter j of m, function k, and in the tree of the value of number v too. |
| `tree apart` | 437 | The same of a tree: whether a value of that tree may be given to parameter j of m. |
| `above place` | 445 | The functions a parameter of m at place q lies under in the tree of m: m as it was written; and, for one that a value given to m had taken, those above the slot of that value, and that value's own. |
| `way numbered` | 452 | The program with one more number for what lies above a parameter: both sets. Without one of them the number has no row, and nothing is given under that parameter. |
| `tree of` | 462 | The functions of the tree of a name, as they were written: each value given by the tree kept for its number. |
| `root function` | 470 | A function as it was written, whatever its name says was made of it. |
| `fn joined` | 475 | A set of functions with one more, once. |
| `fn within` | 480 | Whether a function is in a set. |
| `fns joined` | 484 | Both sets, the functions of the smaller put into the larger. |
| `fns apart` | 490 | Whether two sets share no function: the functions of the smaller are looked for in the larger. |
| `written members` | 495 | The functions of a set. |
| `given lines` | 500 | What the numbers in the names of the functions stand for: a line for each value given to a copy the program has, and for those given to that value. |
| `values under` | 505 | The numbers of the values given under a name. |
| `values in name` | 508 | The numbers of the values a name holds. |
| `asked name` | 515 | The name of the copy an ask names: `ForFunction` for a function value, `ForKinds` for kinds. |
| `copy counted` | 522 | The program with one more copy counted, by what it was made for. |
| `copy for` | 531 | The copy of g an ask names, made by one function for both (16 R17: the copy of R7): for a function value, when the value is a function of the program (`value copy`); for kinds, always (`kinds put`). |
| `forms copy` | 545 | The copy of g for the forms fs: each parameter j of a region of form w becomes its parts, parameters of their own (`RegionPart`: the tensor, then the first place and the count of each axis with a range, or its index), and the region is made again from them at the start of the body, at the place of the parameter, so the body reads it as before (16 R16). |
| `form params` | 552 | The parameters in the place of parameter j, `fs` the forms a copy fixes by the number of the parameter. |
| `value copy` | 562 | The copy for a function value: the slot is replaced by the values the value took (parameters of their own, under a site no place of g uses), and the slot is that value built again. |

When you change a function, change its row.

## `lib/middle/opt/loops.ridgun` (1490 lines)

**Why an operand a row hands to another thread is a place that keeps it (16 R13; ADR-0041; FINDINGS E549).** The entry of a send copies the value it is given into the queue (`rg_pra_queue_put`: `rg_clone`, one holder more for a value of no mutable part), and the code keeps its own holder: after the call the value has two. The table of positions read that operand as only read, so the walk of one holder (`known owners`) kept the variable of one holder through the call, and the block of the first message of `send 3 to sq` was reused in place for the second while the first waited in the mailbox: the agent answered 9 25 25 for 9 16 25. The fact is the registry's: `handed by` gives the operands a row hands to another thread, which stage 6 reads for what crosses (`row marks`); stage 8 reads the same fact (one home, law 3), as a position of its own. It takes a holder for the walk of one holder (`takes holder`) and makes a parameter given to it, or one a part of which is, owned (`given flow`): a function that sends its parameter lets the value get a holder the caller cannot see, so the caller must not read it as lent and keep it as of one holder. It does not keep the value for the counts (`keeps value`, `consumes`): the code still holds its own holder and lets it go at its last use. Why not `EntryTakes`: the entry does not take the code's holder, it adds its own, so the code would hand on a holder no one lets go. Why not a call that adds a holder in the walk of one holder only: the caller of a function that sends its parameter would still read the parameter as lent; the mode is the one place a caller reads what its callee does with a value.

**Why an operand that may lie in what a row gives has more than one holder after the call (16 R13; FINDINGS E1039).** `list nth or` gives the value for a list too short itself, with one holder more, and `:` puts its item in the list it gives. The variable of that operand is then not the only holder, and a block taken from it would be written while what the row gave is read. What a row may give back is in its types and nowhere else: an operand whose type lies in the type of the result (`lent back`, common/builtins). A number, a character, a truth value, a text and unit are left out (`whole types`, one list): the code takes no such block apart, so nothing rests on their owner. That is true of the passes there are, so the verifier does not lean on it: it asks of every value a row may give back, a text too, and the day a pass takes the block of a text a wrong mark is an internal error with its place, and no write in a text somebody reads. The operands of an entry the compiler calls itself (`value copied`) are read alike. One position says it for the walk of one holder, for the parameters a function owns, and for the verifier of the holders. Not chosen: a list of the rows that give an operand back, which would be right until a row is added.

**Why an item of a list a function is lent takes no holder (16 R2; FINDINGS E1086).** A list lent is held by whoever called until the function ends, and is not changed. An item read from it lives as long, so it is lent too, and what is read of it in turn (`items lent`). It takes a holder where it is kept, as any value lent does. The read says it with the word a part has (`Change`), so an item read after its list went, or given away with no holder, breaks the rules every value lent is judged by (`held spot`). One item is not lent: that of which the code asks whether it is held once, to write a new list in its block (16 R21). The question is written before the reads are found lent and counts the holder the function has, so with none it would answer yes of an item its list still holds. Such an item takes its holder at the read, and the question asked of a value with no holder is refused (`AskedAlone`). Not chosen: a third answer of `Holders` beside `Sole` and `Asked`, a second place for what the way of taking the parameter says; the same for a list the function owns, which would keep the list for the item and copy it where it is changed in between.

**Why the parts outliving a value given away take their holders before it.** A part read keeps its value alive as long as the part is read (`with sources`). When the value is given away (to a function that owns it, an entry that takes it) and a part read before is read after, the value had one more holder at that place, and the function that took it, finding two holders, copied it to change it: a loop of n steps that reads a number of its state before handing the state on (`until stable`, the lexer, the parser) copied the whole state at each step, n² in all. Now the parts read at that place or later are given up just before it (`value point`, `outliving point`): the value gets one more holder for the `Unpack`, which, finding two, gives each part its own holder and the value one less, so the value reaches the place with the one holder it had. One rule for every value and every part, by the one pass that places the parts. A part is read as long as a part of it is (`part read from`, FINDINGS E801): the line of a place, itself a part of a state, held the state past the call that takes it, as only the reads of the place by its own name were asked. Not chosen: a holder for every part read (Perceus; an `Inc` and a `Dec` for every read of a field of a lent value), a second walk of liveness to find the parts (a second home for liveness), a rule for the measure of `until stable` (a case).

**Why.** `fuse loops` is a line of four: `joined loops` (first `sizes carried`: the size of an axis of a tensor a loop made is the atom of that axis of its space, so a `Shape` that reads it is that atom and a check that it has those sizes is dropped, E502; then two loops in a row whose spaces are the same atoms become one, the shapes asked between them of tensors the run does not make asked before the run, `shapes ahead`, since a shape does not change while loops run and a check that stops the run stops it before the loops, when every read or write, in either, of a tensor the other writes is at the element the loop is at and neither takes it whole; a tensor one writes at other places or by index the other does not touch: FR-COMP-031 points 6 and 16. A loop that makes a new tensor, writes one where it lies or folds joins by that one rule; element i of each runs in the order written, which is the result of the statements one after the other; a later loop reads the element an earlier one wrote from the step that wrote it; the writes in place are always kept, the other outputs when the code after reads them), `once loops` (each value of a loop is made once: at an element every step runs before any output writes and a step is a function of its operands, so a step that reads the tensor a step before reads at the same place, or applies the same row or cut to the same operands, is that step, and what reads it reads the one before; a sum of one element read n times reads it once, FR-COMP-047; the steps kept are found by a key made of their kind and the steps they read, so a chain of n steps costs n lookups, not n² comparisons), `guarded program` (a write at the elements of a tensor, `a_i = e`, is made apart and copied when the loop reads, at another place, the tensor itself, always, or another tensor, when the run finds it is its block; the holders pass takes the test away where the tensor written has one holder, `out marked`, 16 R6 and R13; a write at the place a value gives writes in the order of the elements, which its reads see, point 14; and the axes are ordered so that the innermost is the one most reads and writes step by one along, R10, except where the order is the meaning: a write by a value, a fold of Reals), then `entry and round` (rounds.ridgun). The block of a tensor read for the last time by a loop that makes a tensor of its kind at the element is renewed by the holders pass (`reused` in counts.ridgun, `Renew`; `known owners` marks it `Sole` when the build knows its one holder). Not chosen: joining in the lowering (it sees one expression, not the statements after it), steps made once in the layout (L sees slots, not the values of steps), a search through every step before for one that is the same (n² comparisons for a sum of n terms), a loop for each statement that writes in place (point 6 is one loop), knowing one holder in stage 8 before the holders are written (a second home for that fact).

**A map of scalar steps.** Before the loops are joined, `mapped program` makes a loop of a map of every axis of a tensor of whole numbers into a new tensor, when its function is a closure of nothing whose body is scalar steps (`scalar body`, ASSUMPTIONS A160): the element read, then the steps of the body. One function says it for every map, and the loop then joins with the loops beside it by the one rule above. A choice in the body computes every arm and takes one value with three rows of the table (`chosen`), since no scalar step can stop the program. Not chosen: a row of three operands for the choice (L takes two operands, and every generator writes the three rows already); a map with threads made a loop (the threads asked for would be lost); a fold made a loop (a loop carries no value from one element to the next).

A step of a loop names the steps before it by their numbers; joined, each is renumbered after the steps of the loops before (`arg renumbered`). A number with no step before it cannot be renumbered: the run is then an internal error of stage 8 at the places of its loops (`run lost`, an `Unlowered` the verifier of M says with the stage and the place), never a step that keeps its old number and reads the value of another (law 5). Not chosen: `list nth or` with the number kept (the program would compute with a wrong value and say nothing).

**Why the value of a loop joined holds only the outputs that give one (FR-COMP-047 points 1 and 14; FINDINGS E558).** A write into a tensor that was there is kept for its effect, and its value is unit. The loop joined of two writes bound its outputs as a tuple anyway; the code after read none of its parts, so the parts went and the tuple stayed, and every round built a block of three words and let go of it. Point 14 says a round taken reserves no block on the way round. So a write gives no value (`out lasts`, one function in M that stage 8 and stage 9 both read): the loop is bound to the one output that gives a value, to the tuple of those that give one, or, when none does, at the place of its first write as unit (`loop bound`); stage 9 builds the same value (`loop result`). Not chosen: to remove the tuple when nothing reads its parts. That would leave a block made for writes in every program where one part is read, and a second rule to say when a tuple may go.

| Function or type | File | Line | What it does |
|---|---|---|---|
| `joined loops` | 42 | Two loops in a row over one space are one loop when every read or write, in either of them, of a tensor the other writes is at the element the loop is at, and neither takes such a tensor whole as a number; a tensor one of them writes at other places, or at the place a value gives, the other does not touch. A loop that makes a new tensor, writes a tensor where it lies or folds joins by that one rule. Element i of each loop then runs in the order the loops are written, which is the result of the loops one after the other. The steps of the loop joined are those of each loop in order, a read of an element written before taken from the step that wrote it; its outputs are the writes into tensors that were there and those the code after the run reads (the last one when it reads none: the loop still stops on tensors of other axes); one output is the value, several a tuple whose parts take the places of the outputs. Two tensors that may be one block, where the rule asks them apart, are asked so once before the loop joined (`Apart`, 06 Joining): when they are one, the loops run one after the other as written (`apart chosen`). A block the body made is apart from every other at build time (16 R13), and asks nothing. | Two loops in a row over one space are one loop when every read or write, in either of them, of a tensor the other writes is at the element the loop is at, and neither takes such a tensor whole as a number; a tensor one of them writes at other places, or at the place a value gives, the other does not touch. A loop that makes a new tensor, writes a tensor where it lies or folds joins by that one rule. Element i of each loop then runs in the order the loops are written, which is the result of the loops one after the other. The steps of the loop joined are those of each loop in order, a read of an element written before taken from the step that wrote it; its outputs are the writes into tensors that were there and those the code after the run reads (the last one when it reads none: the loop still stops on tensors of other axes); one output is the value, several a tuple whose parts take the places of the outputs. Two tensors that may be one block, where the rule asks them apart, are asked so once before the loop joined (`Apart`, 06 Joining): when they are one, the loops run one after the other as written (`apart chosen`). A block the body made is apart from every other at build time (16 R13), and asks nothing. |
| `runs joined` | 45 | A function with the runs of its body joined. | 1.1.68.175 |
| `sizes carried` | 58 | 69 | The sizes of a tensor are a fact of it that no write changes, so what the body learns of them holds in the rest of it: after a loop, every tensor the loop made, read or wrote at the element has the sizes of its space; after a check that a tensor has some sizes, it has them. A `Shape` that reads the size of an axis of a tensor whose sizes are known is that atom, and a check that it has the sizes it is known to have is gone. What is learned first stays. |
| `sizes told` | 63 | Statement b, the sizes known already put in it, and what it tells the rest. `known`: the atom each `Shape` that is gone gave, which every statement after it reads in its place. | 1.1.68.175 |
| `pair learned` | 83 | 87 | The sizes of a tensor learned, unless the body knew them already. |
| `axis learned` | 87 | 93 | What the body knows of the size of axis j of tensor g; nothing when no loop and no check said it. |
| `sizes of` | 94 | What the body knows of the sizes of tensor g, none when it knows nothing of it. |  |
| `size of number` | 99 | — |  |
| `sizes held` | 104 | 105 | Whether the body knows that a tensor has as many axes as a check asks, each of the size asked of it. |
| `size answered` | 109 | 110 | A size asked is the one known; one not asked is answered. |
| `sizes learned` | 114 | 115 | The sizes of tensor g learned axis by axis, but those the body knew already; what no check asks and no loop proves stays not known. |
| `first size` | 120 | 121 | Of two that may be known of one axis, the one known first. |
| `lanes sized` | 125 | 126 | A value of n lanes has the space [n] (ASSUMPTIONS A186), unless the body knew its sizes. |
| `sized by space` | 133 | 134 | The tensors whose sizes a loop proves once it has run, each with them: the one new tensor it makes, each tensor a step reads, each tensor an output writes, at the element or at axes of the space. |
| `step sized` | 142 | 143 | The tensor a step reads, with the sizes the loop proves of it. |
| `out sized` | 147 | 148 | The tensor an output writes where it lies (`Into`), with the sizes the loop proves of it. |
| `placed sizes` | 155 | 156 | The sizes a tensor has when a loop reads or writes it at a place: at the element, those of the space; at axes ks of the space, its axis j has the size of axis ks_j of the space, as the layout steps through it (`horner words`); at a value, none. |
| `space sized` | 164 | 165 | The size of the index of the space each axis is the whole of, when every axis is one. |
| `size of place` | 167 | 168 | — |
| `whole filled` | 1225 | 204 | Whether the one output of a loop is the whole of tensor t, of kind el, at the axes of its space in their order, no step reads t, and its space is the counts of the axes region r goes along and then the sizes ns: the walk of a map writes the new tensor its caller made for it, and once the walk is opened at its call and made a loop, the two are in one body. |
| `step reads` | 1233 | 209 | — |
| `region counts` | 1239 | 215 | The counts of the axes the region made at place r goes along, in their order. |
| `made of space` | 172 | 221 | A loop whose value is one new tensor of the axes of its space: at the element, or at every axis whole in order. |
| `Walked` | 181 | What the walk holds of the code it has passed, which it goes through from its end: the next site no place or label is under (a run that asks its tensors apart takes three, for the places and labels of its two arms and its tests), and the places that code reads. A place is bound once, so what is read of it in the code passed is what is read of it after it is bound, and no run reads the code after it again to know. | 1.1.68.175 |
| `walked reads` | 183 | What is passed, with the places some atoms read. | 1.1.68.175 |
| `BlocksKnown` | loops.ridgun | 188 | What is known of the blocks of a function: where each came from (`block origins`); the pairs of tensors asked apart (`Apart`) of which one at least was found one block where a join is entered, by its label; and those of which that is known in the code at hand. |
| `blocks known` | loops.ridgun | 196 | What is known of the blocks of f before any way of it is taken. A join counts as the way of a question answered no only when every jump to it is one (`bkn_ways`): another path may come to it with nothing asked. |
| `question asked` | loops.ridgun | 207 | The place a statement gives the answer to, with the two tensors it asks apart. |
| `way refused` | loops.ridgun | 213 | The join a choice on a question goes to when its two tensors are one block, with them. |
| `arm refused` | loops.ridgun | 219 | The pair of a choice whose test is a question asked: one block, where the test does not hold. |
| `jump label` | loops.ridgun | 225 | The join a body ends by going to. |
| `known refused` | loops.ridgun | 231 | What is known where at least one of some pairs is one block; with none, what was known. |
| `known at join` | loops.ridgun | 237 | What is known in the code of join l, and in the last way of a choice on a. |
| `known in rest` | loops.ridgun | 241 | What is known in the way a choice takes when no case holds: of a question, that its two tensors are one block. |
| `joined walk` | 247 | 233 | The body with its runs joined, and the next site no place or label of it is under; a run that asks its tensors apart takes three sites. |
| `case joined` | 263 | 251 | One case of a choice with its runs joined, the sites threaded. |
| `RunLoop` | loops.ridgun | 270 | A loop of a run: the place it is bound at, its type, the loop, and the place and the type of each value it gives, in the order of the outputs that give one. That of its one value, or of its writes, is its own; a loop that already gives several (`LoopsOf`) is followed by the parts of its value, each bound to a place, and `Unread` stands for one nobody reads. |
| `loop met` | loops.ridgun | 273 | The loop bound at q with the places of its values, and the code after them. |
| `parts met` | loops.ridgun | 281 | The values read of the loop at q by the statements after it, by their number, and the code after those; one read again is the place it was read to. |
| `value met` | loops.ridgun | 289 | — |
| `outs placed` | loops.ridgun | 296 | Every output of a loop of a run with the place and the type of its value: one that gives a value those of it; a write, which gives unit, the place of the loop when it is the first of a loop of writes alone, and none otherwise. |
| `out placed` | loops.ridgun | 304 | One output more, `takes` whether it takes the next of the places left. |
| `places bound` | loops.ridgun | 310 | The places of the values of a loop, and its own. |
| `RunSoFar` | 320 | A run of loops as it grows: its loops, the last first, and the first of them, whose space and order it has. What the next loop is asked is held as sets, each a union over the loops so far: the tensors the run writes at the element, those it writes elsewhere or folds, those it touches elsewhere than at the element or takes whole, and those it names at all; and of the tensors that may be one block with another (those the body did not make), those written where they lie and those read, each with its place. Then the values the run makes and every place its loops name; the shapes asked before it; the statements left until after it, the last first, with the places they make, those they read and those they count; and the pairs of tensors it asks apart. A loop that joins costs what it names itself, however long the run is. | 1.1.68.175 |
| `run started` | 338 | A run with no loop yet, of the space and order of its first. | 1.1.68.175 |
| `run grown` | 344 | The run with one loop more, bound at its place. | 1.1.68.175 |
| `line left` | 357 | The run with a statement left until after it. | 1.1.68.175 |
| `atom places` | 364 | The places among atoms. | 1.1.68.175 |
| `run gathered` | 373 | 260 | The loops of a run, the shapes asked between them and the statements left until after them: a `Shape` of a tensor the run does not make, before a loop that joins the run, is asked before the run (a shape does not change while loops run, and a check that stops the run stops it before the loops instead of after them); a statement that cannot act, or a count, is left until after the run when the loop past it joins (`left past`). The pairs of tensors the run asks apart gathered too. |
| `answered no` | loops.ridgun | 386 | Whether some questions hold every pair of which one is known to be one block: the answer is then known, and is no. |
| `to be asked` | loops.ridgun | 390 | Whether the pair is one of the questions, as it is written. |
| `pair to ask` | 393 | A pair of tensors to ask apart, once. | 1.1.68.175 |
| `size waits` | loops.ridgun | 397 | Whether a size of a can be asked before the run: neither the run nor a statement left makes what it reads. |
| `counts wait` | loops.ridgun | 401 | Whether what x counts can be counted after the run: each is made by the run, or is none of its places. |
| `lines passed` | 406 | The run past the statements at the head of b before the next loop: a shape asked of a tensor neither the run nor a statement left makes, and the statements the run can leave until after it; and what follows them. | 1.1.68.175 |
| `can wait` | 414 | 278 | A statement the loops of a run can leave until after them: one that cannot act, or a count, which only moves when a holder lets go. |
| `left past` | 422 | Whether a loop joins past the statements the run leaves until after it: it reads nothing they make; they read nothing it writes in place; and a count among them is of a value the run makes, or of one no loop of the run reads or writes (moved later, it cannot change how a loop holds its value). | 1.1.68.175 |
| `places to count` | 429 | The value a count is of. | 1.1.68.175 |
| `written in place` | 436 | 301 | The tensors a loop writes where they lie, or whose block it renews. |
| `out in place` | 439 | 304 | — |
| `run joined` | 446 | 319 | — |
| `line made` | 461 | The right side of a statement held apart. | 1.1.68.175 |
| `asked around` | 464 | 329 | The shapes a run asks, put before its code. |
| `apart chosen` | 472 | 337 | A run whose tensors may be one block where the rule asks them apart (06 Joining; FR-COMP-031 point 16): each pair asked once before the loop (`Apart`); when every pair is apart the loop joined, else the loops one after the other as written; both go on to the code after, a join whose parameters are the places of the run it reads; each arm has places of its own under a site. |
| `run renamed` | 489 | 353 | One loop of a run with its place, and every place of the run it reads, under a site. |
| `value renamed` | loops.ridgun | 492 | — |
| `loop let` | 498 | 364 | — |
| `apart asked` | 506 | 369 | One pair asked apart at a place of its own: when they are, the code inside, else the loops as written. |
| `stands apart` | loops.ridgun | 512 | Whether what a loop names and writes meets nothing of the run away from the element. |
| `joins run` | 524 | 384 | Whether a loop can join the run before it, and the pairs of tensors it then asks apart: of the same space; it reads at the element only what the run writes at the element, and nothing the run writes elsewhere or folds; what it writes the run touches only at the element. A tensor that may be the block of one written where it lies (`may be one`) is a pair asked apart before the loop: the loop reading such a tensor of one the run writes so, the run reading such a tensor of one the loop writes so but at the element. A block the body made asks nothing (16 R13). |
| `none among` | 533 | Whether none of some places is in a set. | 1.1.68.175 |
| `pairs unsure` | 539 | The tensors that may be one block, a write of the run with a read of the loop and a read of the run with a write of the loop; two places at the element are right though they are one, for every step runs before any write. | 1.1.68.175 |
| `names beside` | 549 | The tensors a loop names elsewhere than at the element it is at, or takes whole as a number: an operand of a step, the value of a place, or the value an output writes. | 1.1.68.175 |
| `names touched` | 552 | Every tensor a loop reads, writes or takes whole. | 1.1.68.175 |
| `places touched` | 556 | Every place a loop reads or writes a tensor at. | 1.1.68.175 |
| `tensor touched` | 559 | The tensor of a read or a write. | 1.1.68.175 |
| `place touched` | 562 | Where a read or a write is. | 1.1.68.175 |
| `names taken` | 565 | The places a loop takes whole, as numbers. | 1.1.68.175 |
| `step taken` | 568 | What a step takes whole. | 1.1.68.175 |
| `out taken` | 573 | What an output takes whole. | 1.1.68.175 |
| `into taken` | 576 | What the place of a write takes whole. | 1.1.68.175 |
| `in place writes` | 582 | 401 | The tensors a loop writes where they lie, with the kind of their elements and the place written. |
| `in place write` | 585 | 404 | — |
| `tensor reads` | 591 | 410 | The tensors a loop reads, with the kind of their elements and the place read. |
| `step tensor read` | 594 | 413 | — |
| `Touch` | 601 | A tensor a run writes where it lies, or reads: the kind of its elements, and whether that is at the element the loop is at. However often the loops of a run read one tensor, it is asked about once. | 1.1.68.175 |
| `touches told` | 605 | The tensors met with those of some writes or reads, but for the blocks made here that no statement gives on, which are apart from every other (`KeptHere`). | 1.1.68.175 |
| `touch of` | 610 | A write or a read as what the run asks of it. | 1.1.68.175 |
| `may be one` | 618 | Whether a tensor written where it lies and a tensor read, neither of them a block the body made anew (`blocks made`), may be one block and are not known to be: they are not one tensor (the rules of one place hold for it), and their elements are of one kind. Two parameters, or a parameter and a part of a value, may be one block (a tensor given twice, FR-COMP-031 point 16). | 1.1.68.175 |
| `totals at` | 622 | 434 | The place of a loop that folds: its value, or the tuple of its values, is there only when it ends. |
| `out folds` | 625 | 439 | An output that folds: the value of its loop is there only when it ends. |
| `written here` | 632 | 449 | The tensors a loop writes at the element it is at: a new tensor at its place, a block renewed, a tensor written at the element. |
| `out here` | 637 | 452 | — |
| `into here` | 645 | 460 | The tensor an output writes at the element the loop is at, where it lies. |
| `fresh away` | 652 | 467 | A new tensor a loop writes in another order of its axes than the space's (the value of a left side with letters, FR-COMP-010 point 2): written away from the element, so no loop that reads it joins. |
| `fresh place away` | 657 | 470 | — |
| `written away` | 663 | 476 | The tensors a loop writes at other places than the element it is at, or at the place a value gives. |
| `out away` | 666 | 479 | — |
| type `Joining` | 674 | 539 | The steps of the loop joined so far, the value each place the run made has at an element, and the outputs in their order, each with its place and type, and where those of a place are; and the places of the writes that became the value of an output (`output joined`). |
| `run made` | 686 | 544 | `first`, `lead`: the place and the loop of the first of the run, whose space and order the loop joined takes; `read`: the places the code after reads. A step that names a step past those before it cannot be renumbered: the run is an internal error of stage 8 at its places, said by the verifier of M (`Unlowered`). |
| `run lost` | 702 | 557 | — |
| `loop bound` | 709 | 564 | The loop joined, bound to its value: the value of the one output that gives one, or the tuple of the outputs that give one, each output bound to its part. A write gives none (`out lasts`, M): its place, when the code after reads it, is bound to unit. With no output that gives a value the loop is bound at the place of its first write, whose value, unit, is the value of the loop. |
| `writes bound` | 723 | 574 | The places of writes the code after reads, each bound to unit. |
| `units bound` | 726 | — | 1.1.68.164 |
| `first of out` | 729 | 577 | — |
| `second of out` | loops.ridgun | 732 | — |
| `third of out` | 735 | 580 | — |
| `parts bound` | loops.ridgun | 739 | The values of the loop at place g, each bound to its place by its number, held as `ks` say; one nobody reads is not. |
| `part bound` | 742 | 584 | Output j of the loop joined, at its place, a part of the tuple of them. |
| type `Stepped` | 749 | 548 | The steps of one loop as they join: the value of each in the loop joined, the steps joined so far, and what could not be renumbered. |
| `loop joined` | 753 | 593 | One loop of the run joined: each of its steps renumbered after those before, a read of what the run made taken from the step that made it; its output kept with its place. |
| `output joined` | 766 | One output more. A write at the element of a tensor the run makes there gives that element its last value: it is the value of the output that makes the tensor, so the element is written once. Any other output is one of the loop joined. | 1.1.68.164 |
| `outputs at` | 774 | The outputs so far at place g, by their order. | 1.1.68.175 |
| `output given last` | 778 | Output i with x for its value. | 1.1.68.175 |
| `out joining` | loops.ridgun | 784 | An output with its place, its value that of the loop joined. |
| `outs lost` | 789 | 607 | — |
| `step joined` | 795 | 613 | The value of each step of the loop in the loop joined, and the steps joined so far. |
| `step pushed` | 802 | 622 | — |
| `step renumbered` | 809 | 627 | — |
| `op renumbered` | 815 | 638 | — |
| `cut renumbered` | 820 | 643 | — |
| `place renumbered` | 825 | 648 | — |
| `value renumbered` | 830 | 654 | — |
| `args renumbered` | 835 | 659 | — |
| `args added` | 838 | 662 | — |
| `arg renumbered` | 844 | 669 | The value step k of a loop has in the loop joined, when the loop has a step k. |
| `out renumbered` | 852 | 677 | — |
| `made value` | 859 | 684 | A tensor written at every element, new or where it lies: the loops after read its element as the value last written there. |
| `once loops` | 873 | At an element every step runs before any output writes, and a step is a function of its operands: a step that reads the tensor a step before it reads, at the same place, or applies the same row or the same cut to the same operands, has the value of that step. It is not made again, and what reads it reads the step before (a sum of one element read n times reads it once). The steps keep their order; each names only steps before it, so a step of a loop the verifier of M takes is always renumbered, and a loop that is not keeps its steps as they are. | At an element every step runs before any output writes, and a step is a function of its operands: a step that reads the tensor a step before it reads, at the same place, or applies the same row or the same cut to the same operands, has the value of that step. It is not made again, and what reads it reads the step before (a sum of one element read n times reads it once). The steps keep their order; each names only steps before it, so a step of a loop the verifier of M takes is always renumbered, and a loop that is not keeps its steps as they are. |
| `once body` | 876 | 701 | — |
| type `Valued` | 883 | 670 | The value each step has in the loop made once, and the steps kept, each once, found by the values it reads: its place among them is its number. |
| `loop once` | 885 | 710 | — |
| `step valued` | 894 | 722 | A step renumbered: the value of a step kept before it that is the same, else a step kept. |
| `step kept` | 900 | 734 | — |
| `step asks` | loops.ridgun | 906 | The values a step reads, of its tensor, its operands and its place. |
| `place asks` | loops.ridgun | 912 | — |
| `axis asks` | loops.ridgun | 918 | — |
| `args order` | loops.ridgun | 924 | — |
| `arg order` | loops.ridgun | 927 | — |
| `laned fn` | 944 | 772 | A loop over one axis of a size the build knows, 1 to 64 elements, whose steps are of kinds of whole numbers and whose outputs are new tensors of steps, is the same steps on lanes (FR-COMP-034 points 10 and 11: the element-wise operators of group code): a read at the element is the lanes of row 0 of its tensor, which has the size of the space; a read at the place a value gives is the elements at the places its lanes give; a row of the table of scalar operations and a cut are each on lanes. Each output is the tensor made of its lanes, the value of the loop that tensor or the tuple of them; the identities read the lanes in place of a tensor read back as lanes, and drop a tensor nothing reads. Any other loop stays as it is. A loop over one axis of a size the build knows, 1 to 64 elements, whose steps are of kinds of whole numbers and whose outputs are new tensors of steps, is the same steps on lanes (FR-COMP-034 points 10 and 11: the element-wise operators of group code): a read at the element is the lanes of row 0 of its tensor, which has the size of the space; a read at the place a value gives is the elements at the places its lanes give; a row of the table of scalar operations and a cut are each on lanes. Each output is the tensor made of its lanes, the value of the loop that tensor or the tuple of them; the identities read the lanes in place of a tensor read back as lanes, and drop a tensor nothing reads. Any other loop stays as it is. A loop over one axis of a size the build knows, 1 to 64 elements, whose steps are of kinds of whole numbers and whose outputs are new tensors of steps, is the same steps on lanes (FR-COMP-034 points 10 and 11: the element-wise operators of group code): a read at the element is the lanes of row 0 of its tensor, which has the size of the space; a read at the place a value gives is the elements at the places its lanes give; a row of the table of scalar operations and a cut are each on lanes. Each output is the tensor made of its lanes, the value of the loop that tensor or the tuple of them; the identities read the lanes in place of a tensor read back as lanes, and drop a tensor nothing reads. Any other loop stays as it is. A loop over one axis of a size the build knows, 1 to 64 elements, whose steps are of kinds of whole numbers and whose outputs are new tensors of steps, is the same steps on lanes (FR-COMP-034 points 10 and 11: the element-wise operators of group code): a read at the element is the lanes of row 0 of its tensor, which has the size of the space; a read at the place a value gives is the elements at the places its lanes give; a row of the table of scalar operations and a cut are each on lanes. Each output is the tensor made of its lanes, the value of the loop that tensor or the tuple of them; the identities read the lanes in place of a tensor read back as lanes, and drop a tensor nothing reads. Any other loop stays as it is. A loop over one axis of a size the build knows, 1 to `group most` elements, whose steps are of kinds of whole numbers and whose outputs are new tensors of steps, is the same steps on lanes (FR-COMP-034 points 10 and 11: the element-wise operators of group code): a read at the element is the lanes of row 0 of its tensor, which has the size of the space; a read at the place a value gives is the elements at the places its lanes give; a row of the table of scalar operations and a cut are each on lanes. Each output is the tensor made of its lanes, the value of the loop that tensor or the tuple of them; the identities read the lanes in place of a tensor read back as lanes, and drop a tensor nothing reads. Any other loop stays as it is. The loops of an operation are group code (FR-COMP-034 point 11), laned; those of any other function stay loops, whose outputs may take the block of a tensor read for the last time. |
| `laned body` | 949 | 777 | — |
| `loop lanes` | 958 | 786 | The steps of a loop as operations on lanes, each its place, type and right side, and each output by its kind and the step it takes, when the loop goes so. |
| `lanes outs` | 966 | 793 | The outputs of a loop on lanes: new tensors at the element, each of a kind of whole number and the value of a step. |
| `lane out` | 969 | 796 | — |
| `step on lanes` | 976 | 804 | A step of a kind of whole number that reads at the element, at the place a value gives, or is a row or a cut. |
| `wide statement` | 985 | 815 | Step j of the loop at q as an operation on n lanes, at its own place; a read at the place a value gives is bounded by the count of the elements of its tensor, as in the loop. |
| `lane arg` | 994 | 824 | What a step reads: the lanes of a step before it, or a number of the function, the same in every lane. |
| `lanes bound` | 1001 | 830 | The steps on lanes, then each output the tensor made of its lanes after them, and the value of the loop: that tensor, or the tuple of them. |
| `loop values read` | 1014 | A body where each value read of the loop at q is the atom of its place: a loop that gives several is read by its values alone (`InLoop`). | 1.1.68.176 |
| `loop value` | 1020 | Value j of a loop; one it does not give is a fault of this stage, said where it is read. | 1.1.68.176 |
| `lanes block` | 1025 | 838 | — |
| `guarded program` | 1038 | 854 | A write at the elements of a tensor (`a_i = e`) gives each element the value the right side had before any was written, so it is made apart, then copied, when the loop reads, at a place other than the one written, the tensor itself (always: the same variable is known by identity) or another tensor, which may be its block: then the run compares their addresses once before the loop. The holders pass takes that test away where the tensor written has one holder (`known owners`: no other variable can hold its block). A write at the place a value gives writes in the order of the elements, which its reads see (point 14): nothing is made apart. The innermost axis is the one most reads and writes step by one along (the last axis of each tensor); a loop that writes by a value, or folds Reals, keeps the order of the elements. |
| `guarded body` | 1041 | 857 | — |
| `loop guarded` | 1046 | 862 | — |
| `space axes` | 1049 | 865 | — |
| `out guarded` | 1052 | 868 | — |
| `loop ordered` | 1059 | 905 | The axes in the order the loop goes over them: the one most reads and writes step by one along is the innermost, the others in their order; a tie keeps the last. |
| `most along` | 1068 | 914 | — |
| `times along` | 1073 | 919 | — |
| `keeps order` | 1079 | 925 | A loop whose order is that of its meaning: it writes by a value (point 14), or folds Reals over two or more indices, whose order is the order of the sum; one index folded keeps its own order wherever it stands (16 R10). |
| `order kept` | 1082 | 928 | Whether an output keeps the order of its loop (`keeps order`). |
| `step along` | 1089 | 935 | The axis a read steps by one along: the last it takes; at the element, the last of the space. |
| `place along` | 1094 | 941 | — |
| `last index` | 1101 | 948 | The index of the space the place on the last axis of a tensor steps along; none when it is fixed. |
| `out along` | 1108 | 955 | An output written at the element steps by one along the last axis of the space. |
| `unmet put` | 1118 | The program with function g as it was under that name, when it has none yet. | The program with function g as it was under that name, when it has none yet. |
| `forms sent back` | 1130 | 1119 | A copy made for forms whose round is still a round when the copies are all made: its body becomes the regions made again and the call of the function it was made from, so no region is made each round. The regions made again are those its name says, as when it was made (`regions remade`): the body may no longer make one of them, whose rows it reads and writes as rows of a table. The function called is the one the copy was made from with its kinds kept (`forms removed`): no copy for kinds is made after this pass, so a copy for kinds whose function of the same kinds is not in the program stays as it is. So does a round that makes no region: the rows it goes along are read and written as rows of a table. |
| `form sent back` | 1133 | 1122 | — |
| `remakes region` | loops.ridgun | 1144 | Whether the body of a round still makes a region of its parameters alone, wherever it makes it (a copy made after for the kinds of its elements may make it in an arm). |
| `region of params` | 1150 | 1142 | For a region a body makes, whether it is of parameters alone. |
| `atom given` | 1155 | 1147 | — |
| `self called` | 1161 | 1162 | — |
| `fresh loops` | 1173 | A loop whose one output is the whole of a tensor made for it in the same body, which nothing reads before, makes that tensor itself: it gives it (`Fresh`) at the place of the tensor, and the tensor is not made. So it joins the loops beside it as a loop that makes its tensor. The making goes down to the loop, so what is asked is one of order: nothing names the tensor before the loop, not even a read of an element, which would read a tensor not made yet. From it no second name follows. It is no second reckoning of what may be one block (`BlockFrom` says which blocks were given on, and a read gives none on). | A loop whose one output is the whole of a tensor made for it in the same body, which nothing reads before, makes that tensor itself: it gives it (`Fresh`) at the place of the tensor, and the tensor is not made. So it joins the loops beside it as a loop that makes its tensor. The making goes down to the loop, so what is asked is one of order: nothing names the tensor before the loop, not even a read of an element, which would read a tensor not made yet. From it no second name follows. It is no second reckoning of what may be one block (`BlockFrom` says which blocks were given on, and a read gives none on). |
| `LoopsView` | 1177 | What the walk asks of the whole function: every place it reads, and the value each place is bound to. | 1.1.68.175 |
| `fresh body` | 1181 | 1176 | — |
| `fresh walk` | 1184 | The body with the zeros a loop writes whole made by it, and the places of those zeros. | 1.1.68.175 |
| `fresh past` | 1197 | The same past a statement, which ends the zeros it reads. | 1.1.68.175 |
| `made to fill` | 1203 | Whether a tensor is made to be written: of zeros, or along a region, which leaves its elements unwritten. | 1.1.68.175 |
| `news unread` | 1209 | The new tensors a right side does not read. | 1.1.68.175 |
| `filled whole` | 1213 | The new tensor the one output of a loop is the whole of, with its type. A tensor a loop makes has the axes of one it reads (`shape source`), so a loop that reads none of the sizes of its space, as one along a part of a table, writes the one made before it. | 1.1.68.175 |
| `writes made` | 1246 | 1193 | Whether the one output of loop lp writes z at every axis of its space from 0, its space the sizes xs, and no step reads z. |
| `out made new` | 1254 | 1198 | — |
| `has loops` | loops.ridgun | 1258 | Whether a function repeats. |
| `loop here` | loops.ridgun | 1261 | — |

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
| `renewed place` | counts.ridgun | 304 | The variable an output renews, when its holders pass the test given. |
| `blocks renewed` | counts.ridgun | 1130 | The blocks a loop renews: each tensor let go just after it gives its block to the first new output of the kind it is read at that no tensor gave one yet. A loop that makes two tensors, each of the kind and sizes of one let go after it, renews both blocks, so a step that gives new names to what it computes (`a1 = a_i + b_i`, `b1 = …`) is taken as the one written in place is; one block per loop would leave the second output a new block each round. |
| `block renewed` | counts.ridgun | 1133 | One tensor let go after the loop: its block to the first output it renews, and it among the tensors that gave one; else nothing changes. |
| `renew kind` | counts.ridgun | 1109 | A tensor let go just after a loop that reads it only at the element it is at, and makes a new tensor of the kind of its elements, gives that output its block (`Renew`): the loop writes each element after it read it. The kind it is read at, when it is read so. |
| `element read` | counts.ridgun | 1119 | The kind of a read of x at the element the loop is at. |
| `renew outs` | counts.ridgun | 1140 | The first new tensor of that kind is written so: it renews a block. |
| `renews` | counts.ridgun | 1148 | A new tensor of the sizes of the space of n axes, at the element or the whole of each index in order, of the kind of the reads of x. |
| `renewed out` | counts.ridgun | 1154 | — |
| `out marked` | holders.ridgun | 295 | An output the build knows the holders of needs no test (16 R6, R13): a write in place of a tensor that has one holder is apart from every other tensor (no other variable can hold its block), so only a read of the tensor itself still makes it apart. Nor does a name that is only lent its value stand beside it: a region, and a tensor of other axes on the same data, hold the tensor they are of; an element read of a tensor gets a holder; and a join is lent a parameter only where every jump gives it a value the function was lent (`way flow`). |
| `out cost` | rounds.ridgun | 588 | What an output of a loop pays each round: a new tensor reserves a block, a block renewed when the run says it has one holder asks, a write made apart first reserves one. |

## Why a round carries its groups as lanes, why group code is laned before calls are opened, and why lanes are read back only from a tensor nothing changes (FR-COMP-047 points 5, 14; ASSUMPTIONS A186, A189; FINDINGS E501, E507)

**A round carries its groups as lanes.** The loop over the blocks of SHA-256 (`sha absorb`) handed itself the two groups `sha block` gives back: each round made them two tensors for its own call and read them back as lanes, so its line said "it makes part0(n15) in a new block each round" (FR-COMP-047 point 14: a round pays its work and no block reserved). The round is the one place where the call and the parameters are both seen, so `entry and round` decides it there (`lanes carried`): a parameter the round reads as the whole lanes of one group crosses as those lanes when every call of the round hands it a tensor the body made of lanes of that group and shares with nothing else, and no path that goes on reads it as a tensor. Each condition keeps a meaning of the program: the tensor handed was new and held by nothing else, so a tensor of the same lanes stands for it when a path that leaves the round needs one; a parameter passed on unchanged, or made otherwise, may be a tensor of the caller, whose writes the caller sees (FR-COMP-011 point 3), so it stays a tensor; a path that goes on and reads it as a tensor would make one each round. The tensor is made on each path where it is first read, or before a join whose code reads it, so the code and what jumps to it read one tensor. Not chosen: a parameter of lanes for every group (a tensor of the caller would become a copy); the tensor at the start of each round (a block each round); a pass of its own after the rounds (the rounds are where both ends are seen; a later pass would find them again).

**Why the entry asks whether two tensors are apart (16 R12, R6; FINDINGS E429).** A loop that writes a tensor in place while it reads another at places a value gives asks whether the two are one block, and makes its value first when they are. When every self call gives both back the same, the answer is the same each round: a round that asks again pays, each time, for what the entry knows (FR-COMP-047 point 14). So the entry asks once and calls the copy of the round with no guard (`ApartOf`), or the round as it is. Not chosen: the answer carried by the round as a value (a test each round, and the code that makes the value first stays in the loop); a copy also for the pairs that are one block (that program makes its value first in any case, so the copy would gain nothing).

**Group code is laned before calls are opened.** Only the loops of an operation are laned (A186: group code; the loops of other functions may take the block of a tensor read for the last time), and calls were opened first: an operation opened into a function that is none (`ctr block` into the loop of AES rows) brought its loops into a function whose loops are not laned, so `z_i + n` stayed a loop over a tensor made of lanes. Opening a call must not change the code its body gets (FR-COMP-047 point 14: the cost of a round does not depend on the way of writing), so the loops are made, joined and laned before calls are opened (`group code laned`) and again after, for the maps the opened calls and the copies bring. A function with no loop is left as it is: these passes read loops alone, and its identities were applied before (`simplified program` once at the start, `open all` to each function it walks; FINDINGS E792). Not chosen: laning the loops of every function (A186 keeps them loops); a mark on each loop of where it came from (a field the line before opening already answers); never opening an operation (a call each round where the body is small).

**Lanes are read back only from a tensor nothing changes (FINDINGS E507).** The identity that reads the lanes a group was made of in place of the read of its tensor (`lanes made`) did not see a write between them: `g = group pick a [...]; g_(0) = 99; g_i + b_i` gave the lanes of the pick in an operation whose loop was laned (commit 28 on). A tensor is a value others may write through (FR-COMP-011 point 3), and a write, a call, a loop that renews it or a copy kept elsewhere may give it other elements on any path to the read, a join's code included. So each function's walk knows the variables some statement may change or share (`changed places`: each named otherwise than to read elements, lanes or the shape, or to count), and the identity holds only for a tensor none of them names; the round's handing uses the same test (`changed besides round`). Not chosen: forgetting the tensor at a write on the path (a join's code is walked apart from what jumps to it, and a call or a copy changes it too); no identity (a tensor made and read back each time a group crosses a call of an operation).

## A loop over a group made one operation on lanes (ASSUMPTIONS A186; FINDINGS E501)

**Why.** An element-wise expression whose space is the lanes of one group, `x_i = (r_i xor b_i) rotl 7`, is a loop of M over a few elements. `laned fn` (middle/opt/loops) makes it one value of type `Lanes`: each step of the loop an operation on lanes (`wide statement`: a read of a tensor at the element `LanesRead`, a read by a value `LanesLooked` with its count, a row of the table `LanesEach`, a word given to every lane), the output the lanes of its last step, a tensor made of them only where the value leaves (`MadeLanes`). It runs after `once` and before the second simplification, so the identities then see the lanes read back from a tensor just made of lanes and use the lanes (`lanes made`, middle/opt/identities): no tensor between two operations on lanes. A loop longer than 64 elements, or of an element that is not a whole number, stays a loop. Not chosen: the lanes made in the lowering for each expression (the lowering would need to know which loops fuse, which the optimiser decides); a new pass of its own after the fusion of loops (the fused loop over a page is not a group, and laning it first would hide the lanes from the identities).


**Why a block given up waits along the path, and not only up to the next choice (FR-COMP-047 points 3 and 4; FINDINGS E967).** A round reads the parts of its record first and chooses then, so the block of the record and the value made next stood on two sides of a choice, and each round took a block and freed one. How many values of each size of block a path still makes is counted from its end backwards, once for the body (`blocks wanted`); a value let go gives its block while
that is not 0, and where more wait than are still to be made, the last given go on and the others are let go there. The list of those that wait has the last given first, a jump gives it by columns from the front, and the parameters of a join wait in the order of their columns: so a block that is one on every way always stands before one that may be none, and is never let go for it. A first form kept the first given, and a value was then made in a new block beside the one just freed. At a choice each way takes the blocks it can use and lets the others go where it begins, so none is held past the last value it could serve; at a join they are parameters of its code, as many of each size as the jump with the most has, and a jump with fewer gives none, which `Reuse` and the end of a block read already as a block that was not free. How many reach a join is known only when all before it is written, so a body in which any does is gone over twice, never once for each join. The size of a block is its words and not the number of its parts:
a tuple of three and a constructor of two take the same block. What waiting costs is what any value that lives on costs, one let go in each way that ends without it; a value the program itself keeps past the choice costs the same. Not chosen: the choice moved before the reads (each way would read the parts again), and the block kept until the function returns.

**Why how a join takes a parameter is kept by the place of that parameter (`FnModes`; 06 `own` step 2; FINDINGS E967).** A function has its parameters by position, because a call gives its arguments by position, and so are its modes. A parameter of a join has a place no other value of the function has, and every step between the deciding of the modes and the last question about them writes a join back with the
places it had. Its mode stood for a while at a position counted over the text of the whole function: a block that waits, one parameter more for one join, moved the modes of every join below it, and a value was let go by a way that did not hold it. By its place a mode is moved by nothing. A counted parameter with no mode is one a step added after they were decided and told nobody of: the verifier of the stage refuses it (`undecided joins`). A block is not asked, since its type
holds no count. Not chosen: no position for a parameter that is a block (a clause for one type, and the next parameter a step adds would move them again); the modes decided again after each step (why a value is held is no longer in the code once its parts are given up).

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
what the program works with, and is asked before every stretch. The other asks a row of which no is always a right answer (`says when`; `ToldAt`, common/builtins): it says that
work may be shared, and a thread told no does its pieces itself. So it may go unasked: it is asked only where the range goes on after a stretch of the most places, and what is left within one is
done. That others write the word at any moment is not the reason: it lets one reading stand for a stretch, and not none. So a range as short as one stretch is not offered, and the price of asking is paid by work that is longer than it. A stretch is cut where the form of each region is in
view: of a region only given the round cannot know where a row ends, and its stretches would end inside one. Of places with no axes, a list among them,
a stretch is a number of places added to the counter, or all that are left. The walk of a held range knows both: it keeps how many items are left at least
(`ItemLeft`, middle/opt/owning), from the test that a number so far past the first lies before the end. Not chosen: a least size of a range under which
nothing is offered, given by the runtime (it knows no work); an offer after some time, by a clock (a question at each place, dearer than a light one).
The round of a stretch has the parameters its work at a place reads, its counter, and where it stops (`params worked`). What its round only hands on from turn to turn as it is (the word it asks, the end of
the range, the handle of the range on offer) is read by the ways out, which a stretch has none of. That is no saving of arguments: a handle given to a function is a reading of it as a value, and the walk of ranges refuses
a copy that does it, so with every parameter given no stretch took the items of its list (`pieces as loops`, test optimiser, asks for one that does and for no copy refused). Not chosen: to have the walk pass over a handle
given and not read. It would then rest on what the function given does with it, where now what is not needed is not given.
The steps of a stretch are 16 384 by a rule: ten offers that nobody comes for, 70 to 75 ns each where another processor is free (run-ranges.sh, R6: 8 places, all processors), over the shortest step, 0.086 ns by group, are 8 700, and the
number is the next power of two. It was 4 096, a guess.

**How whether a piece may wait is answered (16 R15; FR-COMP-047 point 15; middle/opt/chosen, `waits answered`).** A thread that waits frees its processor, and what it holds back then nobody can take. So for a piece that may wait the range is offered whatever runs, and its
parts are of one place. The library asks (`may wait`), and stage 8 answers once the calls are open: where the function is made in the function that asks, as a copy for a function value makes it again, by what it reaches in the graph of calls that has the values applied; where it is not, yes, and the dump of stage 8 says how many times that was (`unsaid line`). The rows say which of them wait
(`does_waits`), and the rings of calls are gone through from those called up, so all questions of a program cost one walk. A function that applies a value it did not make may wait, as any value could. It is answered before the rounds are cut in stretches, since a range that is always
offered has nothing to weigh. On a target of one thread nobody takes a place, so `told` is no and `may wait` is no question. Not chosen: a kind of number for a function that waits (each copy would be made twice before anything is known); the answer inside the identities of a function (a walk of the
graph for each question).

**What the walk of a held range proves of a range on offer (16 R21; 03 section 7; middle/opt/owning).** A function value made over items of a list, with the truth value that goes with them and without their two ends, is offered once, from the first of its items to their end: from then on they are the range's and not the
function's. Who is given the handle is said by two facts of a function. `SharesItems`: it holds no part, and when it returns no place is left to begin. `HoldsPart`: it holds one, the range it owns of the same items, and when it returns that part is done or given back. The walk goes over a function with the stage of each
handle: nothing asked; a part asked for and not known to be there; a part there, with those of its two ends that were read; a part held; none left. A part is given on, whole, to a function that holds it, or given back from the first place it has not begun. Refused: a value over items that is read, called or offered twice; a range offered from
other numbers than those of its items, not ended, or ended with places left to begin; a part asked for while one is held; places given back of which one was taken. Not chosen: a number of parts that are out (nothing in the program says it); one fact for both kinds of function (03 section 7). That a range is ended is asked of every function, whatever its places are: the handles a function offered and has not ended are one more thing a way holds (`handles moved`), so one left where a way ends, one ended twice and one ended by who was given it are refused by one rule, for ranges of items and of numbers. And where a handle goes (`handles read`): to a row that reads it, to a function of the program or to another name; never into a value, nor back to who called, nor to anything once its range has ended, as its block may be given back then. Which parameters are handles is followed through the calls from the functions that offer a range (`handles given`), so a function that is given one is asked the same. The function value that gives the rest of a part back holds a handle as the library writes it; no value of it is left after stage 8, since a function given a known function has its own copy (R7). Not chosen: to read the sources of the library for it, which are not the code that runs; a type for a handle, as the rows and the calls say it already.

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
| `LendEnv` | 33 | What is asked of a call: the program with the calls that read a value after them named, how its functions take their parameters and those they keep whole; its loops, the functions that reach each other by calls, callers of others before them, with the loop of each function; and the nodes of its parameters with, as edges, what the calls inside each loop give of one to another, and the ones a loop does not keep lent, whoever enters it. |
| `Lending` | 47 | What a loop keeps lent on every turn is a set: by the number of each function of it, the name of its code with those places lent; none for a function given nothing lent. The codes made so far, and what they ask for: the sets of each loop, the last found first; each set by the key of its places, and by the call that asks for it; the names given; the codes. |
| `LendCode` | 56 | One code being made: its function; the set it is written for, and the one a call inside its loop that keeps a value goes to; how it holds its values. |
| `calls lent` | 65 | The program with each call that keeps a value lending it: first each call of a value its body reads after is named so, which no mode changes; then, loop by loop, callers first, the codes of its functions, one for each set of places it is asked to keep lent. A loop keeps a place lent when every call inside it gives that place a value lent, so the calls inside a code stay in it, and a loop has no more codes than its callers ask for, and one its own calls ask for. (A code for what each call gives, turn after turn, is one for each step a parameter takes from place to place.) `rooms`: the parameters a function is to own though it keeps nothing of them. |
| `program of codes` | 72 | The program of the codes a run reaches, once every loop has made its own. |
| `called numbers` | 81 | The functions a function calls, by their numbers. |
| `calls made` | 86 | The call a statement makes, with what it gives. |
| `lend env` | 92 | The loops of the program, its nodes, and what the calls inside each loop do to them. |
| `lend flow` | 104 | What the body of a function gives the places of its own loop: a value it holds makes the place lost to lending, and one read from a parameter, of the function or of a join, is as that parameter is. |
| `own places` | 114 | The parameters a function owns when nothing is lent to it. |
| `turn flow` | 119 | What a place given a value inside its loop, or a parameter of a join, rests on. |
| `turn given` | 126 | The edge or the seed a value given to a place of the loop makes. |
| `turn owned` | 133 | Whether parameter j of m is its own, and not one lent to it. |
| `turn node` | 138 | The node of the place a call inside the loop of function k gives a value, unless the caller keeps that value or the function called only reads it. |
| `same loop` | 146 | Whether two functions reach each other by calls. |
| `loop lent` | 152 | The codes of the functions of loop c: as they are, then for each set asked for by the loops before it, whose codes are all made, and by its own calls. |
| `set made` | 157 | The codes of the functions of a loop for one set. |
| `set of turns` | 165 | The set the calls of a loop that keep a value ask for: what each of them finds lent. |
| `turns asked` | 171 | The calls of a function inside its loop that keep a value. |
| `ask found` | 177 | One such call: the function and the places kept. |
| `places left` | 183 | The nodes of the places function h owns that a call does not lend it. |
| `set asked` | 190 | The set a call of function h with places js lent asks for, asked once. |
| `set told` | 197 | The set a call asked for, when it was asked before. |
| `ask key` | 202 | The key of a function and the places asked of it. |
| `set without` | 206 | The greatest set loop c keeps lent when the nodes `left` are not: those these reach are not either. |
| `row lent` | 218 | The places a set lends of one function. |
| `lent name given` | 228 | The name of the code of function k with places js lent: the sets of a loop that lend it the same places are told apart by how many came before. |
| `set within` | 237 | Whether every place a set lends is lent by the other. |
| `row within` | 240 | Whether a code lends every place another does. |
| `code made` | 248 | A function a set lends nothing runs as it is. |
| `code written` | 256 | The code under its name, each call in it named for what it is given; the calls of the loops after this one ask for their sets. |
| `call asked` | 268 | The set a call of another loop asks for, noted. |
| `called by` | 277 | The name a call has: inside its loop, that of the set the code is written for, or of the one the calls that keep a value ask for when it lends no less; of another loop, that of the set it asks for. |
| `name from set` | 284 | The name of a function in a set, or its own when the set lends it nothing. |
| `places given` | 292 | The places a call gives a value lent to the function it is in, or that its body keeps, where the function called would own it. |
| `lent by` | 325 | — |
| `is lent` | 300 | A counted value the function only reads: a parameter of it that is lent, or a value read from one. |
| `may lend` | 307 | Whether a call may lend at place j of a function: one that keeps it whole needs a holder of it whoever calls, and an operation with variants is one table of codes the run chooses from, all taking their parameters one way. |
| `AliveEnv` | 312 | ── The values read after a call ── One walk from the end of each path, as that of the holders (middle/opt/counts, `counted body`): a `Jump` is followed by the code of its join. |
| `alive named` | 315 | A function with each call told the places whose value the body keeps past it. |
| `kept named` | 330 | A call with the places whose value the body keeps past it. |
| `is alive` | 342 | A value read after the call or at another place of it, by its name; or a part of a value read there, which then cannot give the part up. A part read from the value before the call is a value of its own: it takes a holder before the value goes (counts, `value point`), so it keeps nothing. |
| `alive at` | 347 | Whether what is read there keeps a value, or reads the value it is a part of. |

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
| `Walks` | 61 | The program, and what is known of each function the roots reach, by its number: what it names, how it reads its parameters, which of them are slots, whether a call of it may be opened, and who names it, with the numbers of arguments of the values each makes of it. `wlk_kept`: those a pass still to come reads by name. `wlk_owed`: those that wait, made or changed or told something new since they were walked. Then how many the roots were found to have lost, how many walks of a function there were, and how many rounds; how many functions the graph was asked for, one as many times as it was, and the most there were on one cycle. |
| `GroupState` | 80 | Where a group stands: of functions not yet asked of the graph; of functions that reach each other; settled; settled and changed since; or left. |
| `CallGroup` | 86 | The functions of a group (some may have left it), those that wait, the next first, and those told something since, the last first, which wait behind them; the values made of its functions, by their numbers of arguments; for each node (`CallNode`) what it names from the one that holds it on; and by the one that holds them, the nodes it holds. Of a cycle, those walked since it was last asked which are whole (`cycle judged`). |
| `group of` | 97 | A group of some functions, with nothing yet known of what holds them. |
| `Walking` | 105 | A round: the groups by their numbers, the group of each function, and the groups not left, the next on top; then the functions walked that have known sites not yet sent to their copies, the last walked first, each once: those whose turn it is (`wkg_sending`), and those that wait for theirs, until every group was left once (`wkg_begun`). For what is whole: by a function that is not, the one it calls that holds it; by that one, those it holds, each with the functions it calls that were not looked at yet; and those held that call one that may be opened since. |
| `WalkAsk` | 124 | What the walk asks next, with all that is needed to answer: the parts of a group in the graph of calls; the slots of some functions, on a cycle or not; whether a function has a known site of a kind; the program with those sites sent to their copies; a function with its calls opened and its body settled; a function made a loop or asked its ways out once a stretch. Or nothing: no function waits. The walk calls no pass: the join does the work (`asks answered`, compose), and what came of it is entered here (`parts entered` and those after it). |
| `AskedWalk` | 133 | The walk with what it asks. |
| `WalkLeft` | 138 | What the walk still has to do with what it was at when it asked, the first taken up first: the nodes of a group to be tried; the functions to be judged whole, each with those it calls still to be looked at; those of a cycle to be judged; those that tell what they are, on a cycle or not, each with whether it gained a slot; a function whose regions are to be given, one to be made a loop, one that has been walked. |
| `kept program` | 141 | The program the walks leave: the functions the roots reach, with how many rounds and walks there were and what the graph was asked. |
| `staying kept` | 152 | The calls that stay for the room (16 R23) of the functions walked, and those told before of the others. |
| `closed by size` | 157 | A function some function calls and that no call opens for its size alone. |
| `is called` | 163 | — |
| `functions adopted` | 171 | What is known of a program before its first round, of the functions its roots reach (`live`): all of them wait. |
| `adopted` | 180 | Function k with its rows, and those a pass still to come reads by its name. |
| `rows told` | 187 | What the body of function k names and how it reads its parameters, in the place of what was known. |
| `names known` | 194 | What function k was last known to name. |
| `namer put` | 197 | Function k put among those that name j, with the numbers of arguments of the values it makes of it. |
| `named less` | 202 | Function k taken from those that name j. |
| `forgotten` | 206 | Function k is known no more: nothing the roots reach names it. |
| `is named` | 211 | Whether anything names function k, or a pass still to come reads it by name. |
| `any namer` | 214 | Whether some function is in the table. |
| `round begun` | 220 | A round before its first step: one group of all functions, on the stack, not asked of the graph yet. |
| `round closed` | 230 | What only functions the roots do not reach name is lost. `live`: those the roots reach. |
| `next asked` | 237 | The walk gone on as far as its own tables carry it, and what it asks then. |
| `order gone` | 243 | One thing done: what was left when the walk last asked goes before anything on the stack. |
| `left resumed` | 248 | — |
| `left put` | 258 | — |
| `stack gone` | 263 | The known sites waiting for their turn go before the group on top, once nothing of it waits; then the groups; then the next to send. When there is none of these, no function waits. |
| `nothing waits` | 275 | Whether group i is settled and none of its functions waits: what is to be sent goes before it is asked again or left. |
| `sends begun` | 281 | It is the turn of function k, when its sites were not sent before it, and of those on a cycle with it. |
| `cycle mates` | 287 | The functions on a cycle with function k; none when it is on none. |
| `group walked` | 295 | One thing done for the group on top. |
| `group put` | 305 | Group i as it now is. |
| `group left` | 308 | Group i left, and off the stack. |
| `group parted` | 313 | A group that names a function of a group below it on the stack joins that one; else it is asked for its parts. |
| `parts entered` | 322 | The parts of group i, which is on top, in the order of those called first, and what was asked of the graph counted. |
| `group below` | 331 | The group of function j when it stands below group i on the stack. |
| `rows among` | 336 | The rows of some functions. |
| `made among` | 340 | The values made of some functions, by whoever makes them. |
| `value stands` | 346 | Function k among those whose value takes n arguments, once. |
| `groups joined` | 351 | Group i put into group d, which stands below it. |
| `altered` | 361 | A group whose functions are no longer those it was asked with. |
| `parts sorted` | 370 | One part: the group is to be settled. Several: each is a group, those called first on top. |
| `part seated` | 377 | One part of a group, as a group of its own. |
| `group settled` | 386 | A group that is a cycle tells what it is, and each of its nodes is given the one that holds it; a function on no cycle leaves when it waits no more. |
| `slots asked` | 395 | The slots of some functions, on a cycle or not, asked with what is known of them. |
| `slots entered` | 401 | The slots found: each of those functions is to tell what it now is. |
| `functions told` | 408 | The first of some functions tells what it is, and the others are left. |
| `leaving tried` | 417 | Each of some nodes of group i leaves it when nothing it names holds it: a function in no group left, or the values of a number of arguments some function of the group is made as. A node held keeps what it names from that one on, as what has left does not come back; so each name is looked at once. One that leaves has those it held tried. A function that waits is tried when it has been walked. |
| `stays in` | 428 | Whether a node is in group i and does not wait. |
| `names ahead` | 434 | What a node names, from the one that held it when it was last tried. |
| `held from` | 440 | Some names from the first that holds a node of group i on; none when none does. |
| `holds there` | 446 | Whether a node holds those of group i that name it. |
| `node left` | 453 | A node out of group i: the values of a number of arguments hold nothing more; a function has a group of its own, left, and tells what it is. |
| `function told` | 469 | A function is whole when it has been walked, its known sites are sent and those it calls are whole; those on a cycle with it are not waited for, and are never opened. Only a whole function is opened, or copied for the form of a region: one with sites to send may lead back to itself by a copy it asks for; and one that calls a function not yet whole would grow after it was opened, and all it was opened in would be walked again for each function under it. A function not whole is held by one it calls, and looks for the next only when that one is whole, so each call is looked at once. Function k out of its group, or on a cycle that stays: those that name it wait when it gained a slot. One of a cycle is judged when the cycle is left, with its functions walked. |
| `function judged` | 479 | Function k, walked: whole, or held, or with sites to send. |
| `cycle judged` | 485 | The functions of the cycle of group i that were walked since it was last left, the first of them judged, but those that left it or wait again. |
| `judged there` | 490 | Function k judged, when it is still in group i and does not wait. |
| `wholes tried` | 497 | Each of some functions, with those it calls that are still to be looked at: it is held by the first that is not whole; or walked again, when one it calls may be opened since it was held; or whole, unless it gives one it calls a region of a form it knows, which is asked. |
| `sites entered` | 506 | Whether function k has a known site of a kind. Those that give a slot a value are to be sent. One that gives a region of a known form is not whole yet: its calls are to be sent to the copies for their forms; one that gives none is whole, and those it held are tried. |
| `copies entered` | 517 | Function k with its sites of a kind sent, in program p: it waits again, behind the copies made for it, which its body now names. Sent for a value, no copy is too early: its name says what the call gives and nothing of the body, and the body it is made of, with calls still to open or not, is walked to its end as a function of its own. Sent for the form of a region, the functions it calls are whole, so a copy is made of a body whose calls are opened, and one that is a counted round is made its loop as soon as it calls itself. It holds itself until it has been walked again. |
| `body sent` | 526 | Function k with the body program p has for it, before the others that wait. |
| `from unwhole` | 530 | Some functions from the first that is not whole on; none when each is. |
| `is unwhole` | 537 | Whether function j is not whole: it waits to be walked, it has sites to send, or one it calls holds it. |
| `hold placed` | 541 | Function k held by function j, with those it calls after j, and not to be opened. |
| `freed by` | 545 | The functions function j holds: one held by another since is that one's. |
| `whole made` | 549 | Function k is whole: it may be opened, or not, by its row. When it now may, those that name it are walked again. |
| `on cycle` | 560 | Whether function k is on a cycle, as its group was last settled. |
| `opens put` | 567 | Whether function k may be opened, kept. |
| `opens told` | 579 | Function j names one that may now be opened: it is walked again, but not before it is whole; one with sites to send is walked when they are sent. |
| `namers known` | 586 | The functions that name function k. |
| `callees known` | 590 | The functions function k calls, but those on a cycle with it. |
| `waiting` | 599 | Function k waits, before the others of its group (`ahead`: one made or changed) or behind them, so that one told of many things is walked once for all; a group left stands on the stack again. |
| `waits put` | 608 | Function k among those of its group that wait, before the others or behind them. |
| `group called` | 612 | Group i with a function that waits: on the stack again if it was left. |
| `walked at` | 617 | Function k walked, when it waits. |
| `goes on` | 631 | Whether function k calls itself, alone or through others, and goes on after such a call: it may lie on a cycle, and what it goes on after may lead back to it. While its group is not parted again since it changed, it is taken to; when the group is, function k tells what it is, and a call that stayed for nothing is opened then (`function told`). |
| `opened entered` | 641 | Function k with its calls opened and its body settled, g: and the calls of it that stay for the room. |
| `stayed idle` | 648 | Whether a call of function k stayed for the room of a recursion that function k is known by now not to be in. |
| `loop asked` | 659 | Function k made its loop when its body is a counted round on one place of tensors (16 R16), else asked its ways out once a stretch: a call of a loop may then be opened, as it no longer calls itself, and the loop joins those around it. Neither is too early. A round is a loop only when all it does at a place is in view, so with a call still to open it is none. One that is cut has a way out besides its count, so it can become no loop, and the work of a place is known, so no call is left in it but of an operation, which weighs the same opened or not; the stretch is a function of its own, which waits, and becomes a loop when it is one. |
| `loop entered` | 667 | Function k made so, in the program that holds what it now calls; or as it was. |
| `walk done` | 673 | Function k has been walked: with what it names now, it may leave its group, and whether it has known sites to send is asked; one whose sites wait already keeps its turn. |
| `sends put` | 685 | Function k among those whose sites are to be sent. |
| `sites wanted` | 691 | The known sites of function k, when it is still known, asked sent to their copies. |
| `made again` | 699 | Function k made g, in program p, which holds what g calls: it waits again. |
| `body renewed` | 705 | Function k with a new body. When it names or reads otherwise than before, its group has changed: what it names for the first time joins the group, and what nothing names any more is forgotten. |
| `group altered` | 714 | The group of function k, which has a new row, as changed. |
| `values added` | 721 | Group i with the values the body of function k makes of its functions: those of so many arguments name one more. |
| `value added` | 727 | One more function whose value takes n arguments: what those values name is looked at again. |
| `names joined` | 731 | Each of the functions js that is not known joins the group of function k, waits, and has those it names join too. |
| `copy slotted` | 743 | What is known with function j the slots of a copy from the start, so that a site of its own is known before the graph is asked with the copy in it. |
| `names dropped` | 747 | Each of the functions js that nothing names is forgotten, and then those only it named. |

## `lib/middle/opt/alike.ridgun` (189 lines)

One function for each code (FR-COMP-047 point 11): functions whose code is the same are one, and every call of the others is a call of that one. The copies made for what a call fixes come out the same when what was fixed does (two lambdas of one text given to `map`), and so do the entry and the round of a function that calls itself when the round is given nothing the entry has not (16 R12). It is the first thing done with a program stage 8 gave and its verifiers read (back/lir/compose, `laid out`). Before that a name says more than its code: a round knows what its entry asked, and that its value has one holder, by who calls it, and one function called by the callers of two would know only what both do. The functions are gone over with those called first, so that when one is looked at, what it calls is named by the function that stands for it: two codes are then compared as they are. One that calls itself calls the one it is compared with. Each function is found by a number of its whole code, so the pass costs the size of the program. Functions on a cycle of several stay as they are: whether two such cycles are one is asked of both whole, for each pair of them. The program; by the key of a name, the functions left out and the one that stands for each; and by the number of their code, those that may stand for another.

| Function or type | Line | What it does |
|---|---|---|
| `OneCode` | 33 | The program; by the key of a name, the functions left out and the one that stands for each; and by the number of their code, those that may stand for another; and the roots, which are kept under their own names. |
| `one for each code` | 36 | The program with one function for each code its functions have. |
| `part coded` | 42 | The functions of one part of the graph of calls, each with what it calls named by those that stand. |
| `function coded` | 48 | Function k, on a cycle with no other when it is `alone`: left out when one that is kept has its code; else kept. |
| `joined to` | 59 | Function k, which is f, left out: the one named m stands for it. |
| `reached by name` | 66 | Whether something other than a call asks which function it is: a variant is chosen by its name at start (16 R18), and the code of an `idem` function is what its value is kept by. |
| `code noted` | 73 | Function k by the number of its code: as it is compared, its own name told as such, and, when it calls itself, as one that calls it is, so that an entry finds its round. |
| `same code` | 83 | Whether function j has the code of function k, which is f: it takes and gives the same, the same way, and does the same, a call f makes of itself being one of j. |
| `put for` | 92 | The name m, or b when m is a. |
| `callees named` | 98 | A function with each one it calls, or makes a value of, named by the one that stands for it. |
| `standing for` | 102 | The name of the function that stands for the one named m: its own, when that one was kept. |
| `code number` | 110 | It is made of what a program writes many of: names, constants, numbers of parts, operations and their kinds. The places are not in it, only that an atom is one. The names in `own` are told as the function itself. That two codes of one number are the same `same code` says. |
| `site number` | 114 | A statement by what it says, without the bodies inside it, which `m sites` goes over. |
| `way number` | 125 | The number a label is told by. |
| `atom number` | 131 | An atom by its constant; every place alike. |
| `text hashed` | 144 | The number of a text: a hash of every byte of it. Its length would give one number to all the texts of one length. |
| `atoms numbered` | 148 | The numbers of some atoms, in their order. |
| `rhs number` | 152 | An operation by its kind, what it names and its atoms. |
| `other number` | 170 | The number of what is told apart by its operands alone. |
| `step numbered` | 174 | A step of a loop by its kind, that of its values, and the row of its operation. |
| `made number` | 181 | What a block is made as: its constructor, or a tuple. |
| `shape number` | 186 | What a part is read of: its constructor, when it has one. |
| `case number` | 192 | What a way of a choice is taken for. |
| `callee number` | 202 | What a call goes to: a function by its name, an entry of the runtime by its number, a value by its atom. |
| `name number` | 209 | The number of a name; none of its own for one of `own`. |

## `lib/middle/opt/growing.ridgun` (271 lines)

The one rule of what grows where it lies, read over the program stage 8 gives: an operation that changes a value on the heap has the one holder of it, unless what runs after reads that value again. Where a second holder stands and nothing reads the value again, the operation copies all of it at each turn, and a list, a text or a group of a table made of n items costs n times n (FR-COMP-047 points 2, 3 and 7). `ridgunc dump --stage copies` prints a line for each such place, and the gate holds their number for the compiler itself. The rule is asked of the program and of no shape of it: who changes a value is one walk of the graph of the parameters (counts, `given flow`), and what is read again is what the code after reads, of the value, of what it lies in, or of that part of it. Two things it does not say: a value whose second holder is made on another path or by a caller that keeps the value for good, which only a run can tell; and the emptiness of the value itself asked after the change, which counts as a read. What one function is read with: its facts, its nodes in the graph of the parameters, the first node of every function, the nodes an operation changes, and what the code of each join around reads, and holds. Of the code from a point on: what it reads; the values something in it holds, to read them or to let them go;

| Function or type | Line | What it does |
|---|---|---|
| `CopyEnv` | 30 | What one function is read with: its facts, its nodes in the graph of the parameters, the first node of every function, the nodes an operation changes, and what the code of each join around reads, and holds. |
| `CopiesBelow` | 40 | Of the code from a point on: what it reads; the values something in it holds, to read them or to let them go; the values it changes and does not read again, each with what is held after its change: those of the next operation, whose holders are made just before it, and all of them, for a part read with a holder of its own; and those copied. |
| `copied unread` | 43 | Each value copied where it is changed and not read again, with the function that changes it. |
| `copied lines` | 51 | The lines `ridgunc dump --stage copies` prints, a name of the program said by `name`. |
| `change flow` | 56 | The parameters an entry of the runtime is given to change, themselves or by a part, through every call: a place that only keeps a value changes nothing, and a number a parameter holds has one size, whatever is made of it. |
| `grown param` | 65 | What an atom is, or is read from (`asked param`), when a copy of the atom is of the size of it (`may grow`). |
| `atom grows` | 70 | Whether a copy of an atom is of the size of it (`may grow`): a place that holds a block of the heap; a number is none. |
| `changing spot` | 76 | A place that may change what it is given: an entry that takes it, or that copies it because it is read again; a parameter of a function or of a join, as the graph says of it. |
| `copies within` | 83 | One function: its copies, and the graph past its nodes, whose numbers follow those of the functions before. |
| `copies below` | 93 | A body from its first statement, read from its end. |
| `copies above` | 106 | Above one statement. A holder made for a value the next operation changes is the second one; one made for an operation before that is kept by it, and the change has to copy. A part has a second holder while the value it is read from is held (`still held`): that value let go before the change, the part has the one made for it. |
| `reads named` | 117 | What a statement reads: a part of a value by the name of the part, and nothing where a holder is given or let go. |
| `let go before` | 124 | A holder of a value let go before the next operation changes it: one made above this point is the one let go. |
| `still held` | 129 | Whether what a value is read from is held; one read from none is held by its own name, which the holder made leaves. |
| `copy standing` | 134 | The value at v when one of these changes is of it, and a second holder stands there by what is held after it. |
| `copies told` | 140 | Where an operation is given `spots`, by what is read after it (in `below`) and before it (`reads`). |
| `changes put` | 151 | Values changed by an operation, each with what is held after it, put among the changes. |
| `changed unread` | 157 | The value at a place of an operation that changes it, when what is read around it, at the other places of the operation and after it, is not it; and whether the place copies it itself, since the call lends it. A parameter of a join is lent only when no way to the join has a holder to give it: a text the program has written, or a value something else keeps. An operation that changes it has to copy it. |
| `may grow` | 167 | A value whose copy is of the size of it: a block on the heap that the program has not written. An `Int` is a word or a block of one size, whatever is made of it. |
| `is changed` | 171 | Whether a place changes what it is given: an entry does; a parameter does when an operation below it does. |
| `is lent there` | 183 | Whether a place is given its value lent, so that what changes it copies it. |
| `read again` | 191 | Whether the code after reads the value at v again: by its name, as the same part read once more, or with a value it lies in read whole. A parameter its name says is lent is read again by the caller. |
| `reads with` | 203 | What is read before atoms are: each value; and a value read from another is that one, or one part of it. |
| `holds with` | 207 | What is held before atoms are given or let go: each value, and all it is read from. |
| `atoms meant` | 211 | The names the read of an atom counts under: its own, and the part or the whole value it was read from. |
| `part place` | 219 | The name of part j of the value at r, whatever place a statement reads it into. |
| `ends named` | 229 | What the end of a path reads, or a choice. A constructor or a truth asked of a value is no read of what it holds. |
| `asks whole` | 235 | Whether a test reads what the value holds: a constructor and a truth are told by the word alone. |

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
| `RangeBox` | 33 | A box of the table a range may go through: the counts of the axes the loop goes along; each region with the part of it the box has in its place; and what the run must find of numbers for the range to be that box, with the statements that work it out. |
| `RangeBoxes` | 37 | The boxes a range may go through, in the order the run tries them; what it must find for any of them, with the statements all of them read; and the next number of a place. |
| `RangeAxes` | 40 | What the boxes of a range are made of: its counter, the counts of the axes gone along, and each region with the first place of the range on each of those. |
| `BoxLoop` | 43 | The loop through one box: the statements before it and what the run must find for it; what each round makes of what every round has; and the loop. |
| `range as loop` | 47 | The round f as a loop, when it has no way out but its count, its other rounds are steps on the regions in view and write at least once, and its last gives a value every round has. The round a loop goes on in when what it asks does not hold is no loop again. |
| `range left` | 56 | The function whose round goes on when what the loop of f asks does not hold: the one f was copied from for the forms of its regions, one for all its copies, to which the call gives those regions whole; f itself when it is no such copy. |
| `range made` | 61 | — |
| `box looped` | 72 | The loop through a box, when the work at a place is one. What the run found for every box is not asked again. |
| `value left` | 80 | The value the last round gives, when it is one every round has. |
| `range box` | 91 | The boxes a range may be: the whole of the region whose places it stops at, when the counter starts at the first; else one for each axis gone along. |
| `axis boxes` | 102 | A box for each axis gone along, the first axis first: part of that axis, at one index of each axis before it, with every axis after it whole. Asked for any of them: that the counter is no less than 0, that the range ends no later than the places do, and that the regions go along as many. |
| `axes indexed` | 115 | The index on each axis of place x of a walk over some axes, their counts from the last to the first: the statements, the last first, the next number of a place, and the indices from the first axis to the last. The last axis goes fastest, as the walk of a region does. |
| `region begun` | 125 | A region with the first place of the range on each axis it goes along, `indices` the index of that place on them, after those done: the statements, the last first, and the next number of a place. |
| `index begun` | 133 | The sum of the first place of an axis and an index on it, which is the index itself from 0. |
| `axis box` | 139 | The box of axis k gone along, after those before it: its count, the product of the counts after it, and the index of the first place on it. |
| `axes parted` | 149 | How many times the range goes over the axes after one, whose product is `inner`; and that it begins and ends where they do. With no axis after, that is the places it has. |
| `axis ended` | 161 | That `count` places from index `at` on end within axis k. The first axis ends where the places of the region do, which is asked for any box. |
| `region narrowed` | 168 | A region with the part of it the box of axis k has in its place, `count` places of that axis, after those done. |
| `axis narrowed` | 175 | One axis more of a region, j the axes gone along before it: of axis k, the places of the range from its first; of one before it, the index of that place; one after it, and one it gives, as it is. |
| `range looped` | 185 | The body of a round made a loop for each box it may go through: what it did before its stop, and what its rounds made of what every round has, the same for each box; the statements the boxes read and what the run must find for any; then the boxes, each with its loop and the value a of the last round; and where none holds the round of gf as it was. That round takes its regions whole: those of a copy for forms are the ones its name says (`regions remade`), made here where the body makes them no longer. |
| `box exit` | 199 | Where a range goes on that is not the box asked: 0 is the round as it was, i the box after i others. |
| `boxes tried` | 203 | The boxes from the i-th on, one asked where the one before it does not hold, their questions at the places from j on. |
| `box asked` | 211 | The loop of a box and the value a, when the run finds what it must, else label l. |
| `asks placed` | 217 | The tests of what is asked, each at a place of its own from j on. |
| `forms remade` | 221 | The statements that make the regions of gf from the parts f takes in their place, when f is a copy of it for their forms, each of the kind f holds. |
| `kind parted` | 229 | The type of a region parameter of gf in f, which takes its parts: a copy for kinds may hold its elements in another way. |
| `line asked at` | 234 | — |

## `lib/middle/opt/stretches.ridgun` (223 lines)

`stretched` (16 R18, *A stretch between two askings*): a round that may leave after its count, as the places of a range do when somebody would take some, asks its ways out once for a stretch of its places. The places of a stretch are a round of their own (`StretchOf`), counted and with no way out, so what is made of such a round is made of it by the functions that make it: a loop (`range as loop`), turns of several rows (`wide turns`), a bounded copy. Nothing else cuts a round for asking. The round itself keeps its ways out, and runs a stretch of one place where they are not all known not to be taken. It is so only where the work at a place is known from its form (`work known`) and each way out has a test that is the same at every place (`ways asked`); a round that calls a function of unknown work asks before each place. The scalar steps of a stretch, about (16 R18). A thread offers work at most one stretch later than with none, some microseconds, short beside the 50 a worker takes to wake (core/agents.ll, `rg_look_ns`); and the question is one word read against thousands of steps.

| Function or type | Line | What it does |
|---|---|---|
| `WorkAt` | 31 | The work at a place, as numbers to multiply, and the statements that read those of them that are sizes: each reads what every round has. |
| `stretched` | 34 | The round f, asking its ways out once a stretch, and the round of a stretch. A round has one: it is not cut again. |
| `place body` | 49 | What a round does at a place, as a body: its regions, its statements, and how it goes on. |
| `params worked` | 54 | The places among the parameters of f of those its work at a place reads, its counter one of them. One that each round only hands on as it is, as the handle of a range on offer or its end, is asked by the ways out and by nothing of a stretch: the round of a stretch does not have it. |
| `items at` | 62 | The items of a list at some places of it. |
| `operands made` | 66 | A body with the operands of every call of n to itself made of those they were. |
| `round of stretch` | 73 | The round of a stretch: the work of f at each place from its counter to one more parameter, its last. Its others are those of f at `js`. It gives nothing: what f gives, its last round gives. |
| `region line` | 86 | The statement that makes a region. |
| `round asking` | 91 | The round that asks: no way out taken by the tests that are the same at every place, a stretch of many; else its ways as they were, and where it leaves by none of them, a stretch of one. |
| `lines parted` | 118 | Some statements parted in two, each part in their order: those some atoms are worked out by, and the rest. The round that asks has before every stretch what its length and the tests asked always need; the rest is what an advice is worked out by. That stands where the advice is used, so a stretch that ends its range reads no word other threads write (16 R15). |
| `places told` | 126 | The places a row gives its answer to of which no is always a right one (`ToldAt`, common/builtins). They are read off the statements once, however many tests are looked for among them. |
| `says when` | 130 | Whether a test asks such a place: so it may go unasked, as if told no. |
| `moment read` | 135 | Whether a right side asks such a row. |
| `tests stayed` | 141 | Body b where each test has the truth value beside it, else label l. |
| `line copied` | 145 | A statement copied: at a place under the site, what it reads as `under` says. |
| `StretchPlace` | 151 | What the round that asks works out for its stretches, each at a place of its own: that its counter is 0 or more; the end of a stretch of one place and its run; the share of the steps one place takes, and the most places so; the end of so many, and whether the range goes on after it; the places left where it does not, the fewest of the two; how many places the stretch has, its end and its run; and the run of all that is left. The products and the axes tried take the places after them. |
| `stretch number` | 167 | One home for the numbers of those places. |
| `stretch place` | 183 | — |
| `StretchExit` | 188 | The joins of the round that asks: a stretch of one place; the fewest of the places left and the most of a stretch; the places it has; and, of axis i, the axis after it, and the fewest of its indices. |
| `stretch exit` | 190 | — |
| `stretch run` | 199 | The stretch up to `end`, given the parameters of f at `js`, its unit at place `at`, and the round again from there. |
| `counter moved` | 205 | — |
| `stretch most` | 212 | The most places of a stretch, those whose work is `stretch steps`, one at least, with the statements that work them out and the next number of a place: a number written where the work at a place is one. |
| `stretch counted` | 226 | A stretch of many places, `moments` around what is done where the range goes on after the most places of one. Of a range over places with no axes it is the most places there, and all that are left elsewhere: each end is one the walk of a held range knows (middle/opt/owning), so the items of a list are given on by stretches. Of one over axes it is the largest box from the counter on (`axis tried`) within the fewest of those two. |
| `BoxFrom` | 251 | Where the box of a stretch begins, and the places it has at most. |
| `axis tried` | 255 | The places of the largest box, tried from axis i on, each axis with its count and the product of the counts after it: where the first place begins the axes after i, and their product is no more than the places it may have, it is so many of them, up to the end of axis i; else the next axis is tried. The last has none after it, so it always serves. |
| `places within` | 275 | The fewest of `rows` and the indices left on axis i, of so many, from place `above` of a walk over it and the axes before it. The first axis ends where the range does or after it. |
| `lesser chosen` | 286 | The lesser of a and b at place q, then the rest, joined at l, the test at place `asked`. |
| `work known` | 296 | The scalar steps at a place, as numbers to multiply: those of the loop its step is, elements times steps; or, of a round of operations on rows, the sum of its statements. The steps are those the code does: one on a group is one step whatever its lanes, as one on a number is. None only when a statement calls a function, makes a value, or loops over a size the round alone knows: steps that are seen are always counted. |
| `statement work` | 308 | The work of a statement added to what was counted, where it is known; a call or an end that leaves the round has none. |
| `rhs work` | 317 | The steps of a right side: none of one that names, reads a size, a region or a word of the record of the thread, or writes the row it is given; one of a scalar operation, of an element read or written, of a value put at a place of a block, of a row read as a group, and of an operation on a group, called or opened here; one of a part of a value, a real, a feature or a block asked; and those of a loop of a written space. Not known of any other. |
| `row work` | 330 | — |
| `region in view` | 336 | Whether the form of the region a row is given is in view as far as the steps of the row hang on it: where its elements lie, or its rows. |
| `form in view` | 345 | Whether a region is made in view, so its form is known: a round over the places of one it is only given says nothing of where a row of them ends. It is cut once it is copied for the form (walks, `wholes tried`). |
| `made region` | 351 | Whether a right side makes a region. |
| `size stated` | 356 | — |

## `lib/middle/opt/owning.ridgun` (631 lines)

The items of a list a function owns (16 R21): a range of places, from a number up to another, each of which holds an item nobody else takes. What may be done with a range is said here once, by the functions of a held range: it learns from a test whether an item is left, gives its first item, takes a value at the place it left, is cut at a number between its two, is given on, and is one where the arms of a choice meet. Whether the items are the function's to take or are held with the list is a truth value of the run that goes with the range from the question to its end. The walk over a body with the ranges it holds at each statement refuses all else. The pass that writes the forms (middle/opt/taking) asks this walk about what it would write, and the verifier asks it about what stands written, with the functions of the program and nothing else. ── A held range ── A number as a walk knows it: a place moved by a number written, or that number alone.

| Function or type | Line | What it does |
|---|---|---|
| `left beyond` | 29 | What is known of them once the first n are gone. |
| `items before` | 35 | How many items of a range lie before a number, when so many are told to be there. |
| `range taken` | 42 | The range without the item at `a`, which is its first and was asked: none for any other place, for one not asked, while a place taken before waits for its value, and where nothing says how the range ends. |
| `open left` | 50 | What waits for a value once the item at a place is taken: the place, where the range ends filled. |
| `range stored` | 55 | The range with a value at `a`, the place taken last. |
| `range given` | 62 | What is left of a range when its items from `a` to `b` are given on to what ends them as `ends` says: none when they are not one end of the range, or are cut from it at a number that is not told to have so many of its items before it. |
| `ends alike` | 74 | Whether a range may end so: it ends so already, or nothing says yet how it does and it is emptied. One is filled only into the block made for its values. |
| `whole of` | 80 | The value a place is, or is read from at the end of its chain. |
| `range faults` | 88 | The faults of a body whose function owns what its facts say: every item of a range taken once, none twice, and each range ended; of any function, that each range it offers has ended on every way, and that no handle outlives its range. `lent` tells the parameters at which a function is given a handle. |
| `part items` | 102 | The items a fact says the function holds a part of: another fact says which it owns. |
| `range begun` | 107 | The range a fact says the function starts with. |
| `offer begun` | 113 | The range on offer a fact says the function is given: one whose part it holds is that of the items it owns by another fact. |
| `ranges walked` | 122 | One walk of a body, with what is known and what is held where it starts; the code of a join is walked once, with what the ways to it agree on. |
| `arm passed` | 143 | The walk of the arm taken when a truth value is x, with what that says. |
| `after statement` | 147 | What a way holds after a statement, and the faults of it. What a list was asked holds up to the next statement that reads it. |
| `handles moved` | 156 | What a way holds after a statement, of the handles it names, by what its row says: a range offered owes its end, and pays it once. A handle let go is no more than a holder less. |
| `handle paid` | 165 | The same once the range of handle h has ended, or that it was not this function's to end. Of one that had ended, that it was read is the fault. |
| `handle over` | 172 | A handle, over when it is the one at place h. |
| `handle of` | 178 | How the handle at a place stands, when it is one. |
| `handles read` | 185 | The faults of atoms read, by what is done with each: a handle whose range has ended is read no more, and one whose range has not goes to a row that reads it, to a function of the program, which is asked the same, or to another name, and nowhere it could be read from later. |
| `handle read` | 191 | The same of one atom. |
| `outlives` | 199 | Whether what is done with a value may leave it to be read after the statement by what no walk of this function sees. |
| `handles lent` | 207 | The handles a function is given, by the numbers of the parameters that are one. |
| `handles given` | 214 | The parameters at which each function of a program is given a handle, by its number: those the functions that offer a range give theirs to, and those these give it on to. A handle goes nowhere else (`handles read`), so none is missed. Its time is that of the program, and of the functions given one. |
| `handles named` | 221 | Those of the function of a name. |
| `handle offered` | 225 | The handle a statement makes. |
| `handles passed` | 231 | The parameters, each with the number of its function, that a function gives its handles to, under every name they have in it. |
| `handles onward` | 238 | The parameters a function that is given a handle at one gives it on to. |
| `named again` | 242 | A value given another name, with the one it had. |
| `name joined` | 248 | The names of the handles a function has, with one more when it is another name of one of them. |
| `handles called` | 254 | The parameters a statement gives one of some places to. |
| `handles at` | 261 | The parameters of the function of a name at which some atoms stand that are handles. |
| `asked still` | 267 | What a way holds when a statement reads some atoms: an answer about a list read again is not kept. |
| `reads whole` | 273 | Whether an atom is value v or is read from it. |
| `after other` | 278 | The same of a statement that asks no list and opens none. A holder more or less of a block reads no place of it. |
| `item off` | 296 | Item i taken of the items at `xs`, with the truth value that goes with them, or that it is refused. |
| `value put` | 304 | Value v put at place i of the block b of a range, or that it is refused. |
| `ranges filling` | 313 | The ranges whose values go into block b. |
| `is filled` | 317 | Whether b is the block the values of a range go into, of one held here or of one on offer. |
| `range of` | 321 | The range held at a place. |
| `range put` | 327 | What a way holds with one of its ranges as it is now. |
| `range instead` | 331 | A range, or the one that stands for it now when it is the same items. |
| `range opened` | 337 | The items p of a list, all of them up to its count: the list was asked just before, and nothing read it since. |
| `unread when` | 345 | Whether a range is its own when w, from its first item, and nothing says yet how its items end. |
| `block opened` | 350 | A block for the values made of the items of a list: the list was asked whether its own may be it, none of its items is taken yet, the row gives a block that holds nothing, and it has as many places. |
| `range ended` | 357 | A list let go: its range is over, with the truth value and the end that go with it. |
| `opened here` | 364 | Whether a range was opened here on the items of list xs. |
| `after call` | 370 | What a way holds after a call: a function that owns items is given its ranges with their blocks, and what else is given is read as a value; but a block may be given to a function that leaves its places as they were. |
| `items places` | 385 | The places among its parameters at which a function is given items, a block for their values or the handle of a range. |
| `shared places` | 391 | The places of the parameters by which a function is given items on offer. |
| `share given` | 397 | The part of a range one parameter of a call is given, with its truth value as it is and its block. |
| `ends into` | 410 | How a part ends that is given with some blocks: filled into the one, or emptied. |
| `is piece` | 416 | Whether a place is a function value that goes over items and was not offered. |
| `is offer` | 420 | Whether an atom is the handle of a range on offer. |
| `piece made` | 425 | A function value made with items: it goes over them between the two numbers it is called with, which are none of the values it holds. A value that held the two ends would be a range nobody gives back, and one that held a handle could give back what it does not own. |
| `value over` | 435 | What a function value of these holds is of a range one parameter of its function says it owns; none when it is not. |
| `range offered` | 445 | The items from lo to hi offered whole, by a function value p that goes over them: they are those of the handle q from now on. |
| `items offered` | 453 | The same of the items of one list. |
| `offer act` | 464 | What a row given a handle does with its range; none for a row that does nothing with its places. |
| `offers moved` | 474 | A statement at place q that does something with the range of handle x, done for the items of each list it is of. |
| `offer moved` | 479 | The same for one list: a part is asked for when none is held; its ends are read once each, and with both it is held; what is left of it is given back from its first place to its end; and the range ends when no place is left to begin. |
| `no part held` | 493 | Whether the way holds no part of a range on offer: none was asked for since the last, or the one it held is over. |
| `range gone` | 500 | What the way holds without the range of some items that is over: the next part of them takes its place. |
| `part begun` | 504 | A range on offer once an end of its part was read: with both, the way holds the part, a range of the items as any other. |
| `places back` | 512 | The part held of a range on offer once its places from a on are given back: a is the first not taken. |
| `same offer` | 518 | Whether two are the same range on offer, of the same items. |
| `offer put` | 522 | What a way holds with one of its ranges on offer as it is now. |
| `offer instead` | 526 | Range on offer s where o is the same range as it was, else o. |
| `offer given` | 533 | A handle given to a function that says it is given one: one that holds no part of the range leaves none of its places to begin; one given the part held, whose items it was given just before (`share given`), leaves it over. |
| `offer at` | 546 | The range on offer whose handle and items a call gives at two places. |
| `kept back` | 553 | The faults of atoms read where only the forms of a range may: the items, the list they lie in and its parts, the block the values go into, a function value over them, the handle of a range on offer. |
| `read guarded` | 557 | The fault of one atom read as a value, when it is one of those. |
| `range holds` | 565 | Whether a range holds value v: its items, its list or its block. |
| `offer holds` | 569 | Whether a range on offer holds value v: its handle, its items or their block. |
| `range remains` | 573 | What a way that ends leaves: a range with items or with a block, a function value over items, a range on offer that is not as is owed, one offered there and not ended. |
| `offer paid` | 583 | Whether a range on offer is where a way ends as it is owed. |
| `range fault text` | 592 | What a fault says, with the names of the program. |
| `act text` | 618 | What was done with a range on offer, as a text. |
| `stage text` | 629 | How far a range on offer is, as a text. |
| `done text` | 638 | What was wrong with a statement at a place of a range. |
| `ranged text` | 643 | A range as a text, or that there is none. |
| `ranges text` | 648 | The ranges of a way as a text. |
| `range text` | 652 | One range as a text: its ends, its items, whether one is left and the place that waits for a value. |
| `left text` | 661 | Whether an item is left, as a text; nothing when it was not asked. |
| `spot text` | 667 | A number as a text. |

## `lib/middle/opt/taking.ridgun` (792 lines)

A list at its last use gives its items up to the function that goes over it (16 R21; FR-COMP-047 points 2 and 3). Such a function reads the list at places that go up one by one, or hands parts of it on; it is written once more over the items (`TakenOf m j`), with a truth value that says whether the list has no other holder: then an item is taken, else it is read with one holder more, as before. A call that goes over the whole list calls a function that asks the list, runs that code and lets the list go (`OpenOf m j`). Where the items are read into a block made for as many, the block is that of the list when the truth value says so (`FilledOf m j b`). Which functions these are is no matter of shape: each is written as it would take, and the walk of a held range (middle/opt/owning) says whether it may; one refused refuses those that give it a range, so the greatest set is left. ── What a body does with its lists ──

| Function or type | Line | What it does |
|---|---|---|
| `GivesOn` | 37 | A function named with what it is given: called, or made a function value of. |
| `FnLists` | 42 | A function, its number, what is known of its numbers, and by the place of each list the items read of it and what it is given to; every function it names with what it gives it; the pairs of numbers it tests; the function values it makes, by their places; and the numbers at which a part of a range on offer begins, or is given back from, each with the handle of the range. |
| `lists seen` | 54 | What a function does with its lists, by one walk of its statements in their order. |
| `list site` | 60 | What one statement adds to it. |
| `list read` | 67 | A right side that gives q, a value of type t: a function given lists, an item read, two numbers tested, a range offered, or a part of one. |
| `offer noted` | 83 | A range offered from lo to hi: the function of the value that goes over it is given what the value holds, and the two numbers. |
| `begins noted` | 89 | A number at which a part of the range of handle h begins. |
| `order noted` | 95 | Two numbers a statement tests, when both are known. |
| `gives noted` | 100 | A function given values, noted once for the function and once for each place it is given. |
| `give noted` | 104 | A place a function is given. |
| `TakeNode` | 111 | Function `tn_fn` with the items of the list at its parameter `tn_list`; and, where they are read into a block it is given, the parameter of that block. |
| `RangeTop` | 114 | Where a range begins and ends, by the parameters of the function: the end is one of them, or the count of the list. |
| `TakeBounds` | 118 | The two, and the parameter that is the handle of the range on offer they are a part of; each none while nothing says it. A function with a handle and no beginning nor end holds no part of the range: it takes them one after the other. |
| `TakeGraph` | 127 | The functions of a program with what they do with their lists; the nodes, each with its number, found by that of its function; what each gives its range to; where the range of each begins and ends; the copies that stand, and the functions that ask a list and run one, by the numbers of the nodes; and, of each function that knows what its entry asked, the calls of it, by the function that makes them. And, by the number of its node, what each copy was refused for by the walk of ranges, or the function that asks its list. It grows: what is known of a function or a node is worked out once, and a function written later is one more. Two things are those of the program before. The functions that leave a block as it was: a copy takes items or fills a block, so it is none. And the ring of calls each node of the graph is on, by its key: a copy calls what the function it is written from calls, or copies of them, so it is on a ring only where that one is, and has the number of its ring. |
| `lists known` | 143 | What the functions of a program do with their lists, with no node yet. |
| `function read` | 149 | The graph once function k of its program, f, is read. |
| `calls numbered` | 157 | The calls of a function, each with the number of the function it is of. |
| `calls forgotten` | 161 | The table of calls without those function k made of function h, which is read again. |
| `call noted` | 168 | The table of calls with one more of function h, made by function k. |
| `fn asked before` | 172 | Whether function h knows what its entry asked (16 R19). |
| `functions written` | 176 | The graph with some functions written again, by their numbers, and with those made that the program does not have. |
| `ring joined` | 185 | The graph once function k, a copy, is on the ring of the function it is written from. |
| `nodes grown` | 193 | The graph with the nodes `starts` and what each of them gives its range to, and with the copies of the new ones that stand. Where a range begins and ends is settled over the parts of the new nodes, those given to first; a node there before gives them nothing to settle. |
| `node unmade` | 206 | Whether the graph has no node like n. |
| `node added` | 210 | A node with its number. |
| `node order` | 214 | An order of the nodes, by the function, the list and the block. |
| `node at` | 220 | The number of a node. |
| `nodes alone` | 226 | A function with each list it reads an item of or gives on. |
| `touches list` | 235 | Whether a function reads an item of a list or gives it on. |
| `may take` | 243 | Whether the code of a function may be written with the items of its parameter j its own, as far as its type and the function say: a value that is a block, whose tag nobody asks. That it is a list is said by who reads an item of it (`touches list`). Not a parameter of an operation, whose variants all take theirs one way. One its name says is lent may be: a call that gives a part of a range on is not the last to read the list, so it was written as one that lends it, and the code that takes owns the part and nothing else of the list. No list begins there: where its caller has no range, a list lent is not opened (`node whole`), and a function that is lent one is no node by itself (`nodes alone`). |
| `nodes given` | 250 | The nodes a node gives its range to: a function given its list once, and its block once where it has one. |
| `lists of` | 254 | What the function of a node does with its lists. |
| `list place` | 258 | The place of the list of a node, and that of its block. |
| `param place` | 263 | The place of parameter j of a function: j is one of its own places (`with places` of its parameters), or that of an argument, which `mode faults` holds against them; a place read past them binds nothing (`Unread`), and `verify m` says it where it is used. |
| `node called` | 269 | The node a call gives the range of node n to: its function is given the list at one place, and the block at one where n has one. |
| `node open` | 278 | The node of function h with the list at j, when it may take it. |
| `args at` | 284 | The places at which a function is given a value. |
| `bounds told` | 289 | How many ends are said in a part of the graph: what grows until the part is settled. |
| `ends said` | 295 | One for each thing that is said of a range. |
| `bounds marked` | 299 | The ends of node i, with those of the others as they are so far. |
| `bounds of` | 307 | A range begins at a parameter its items are read beside, or that is given as the beginning of a part. Of more than one it is that whose range the tests say an end of: a round that gives on all that is left goes on from the end, and that part begins there with nothing in it. It ends at the number the beginning is compared with on each way (`ends fitting`), the count of the list or a parameter; else where the parts given on end. |
| `handle given` | 323 | The parameter that is the handle of the range on offer a node goes over: one of which a part begins where the items do, or where those given on do; or the one a function the items are given to has. |
| `bounds at` | 334 | The ends of the range of a node. |
| `first known` | 340 | The first of some values that is there. |
| `param beside` | 346 | The parameter a number is, moved or not. |
| `low given` | 351 | The parameter that is given on as the beginning of a part. |
| `spot given` | 357 | The number a function is given at one of its parameters. |
| `top given` | 364 | Where a range of xs ends when a part of it is given on that ends as b says. |
| `top at` | 373 | What a number is as the end of a range of xs. |
| `tops compared` | 381 | What the numbers beside parameter l are compared with, that a range of xs may end at. |
| `side compared` | 386 | What a is compared with, when a is parameter l, moved or not, and b may end a range of xs. |
| `ends fitting` | 394 | Of the numbers a range of xs from parameter l may end at, those it ends at on every way: where the first item is read the tests say that one is left before the number, and where the function returns with none read and none given on, that none is. A number the function compares for another reason is no end, wherever that comparison is written. None where no way says it: the parts given on do. |
| `spot ended` | 404 | The number a range of xs ends at; none for the count of a list the function does not read. |
| `EndsSeen` | 410 | What the ways walked so far say of some ranges that differ in where they end: the ends that hold on each, none before the first that says one; and what the ways that jump to each label know of them. |
| `ends agreed` | 413 | The ends that hold on one way more. |
| `ways ended` | 422 | Where some ranges of xs may end, by each way of a body as far as the first item read, the first part given on, or the return. |
| `TakeCopy` | 445 | What a copy is written by: the function as it was, its list, the place of the count of its items, and that of the truth value that goes with them. |
| `taken copy` | 448 | The function of a node written over the items of its list; none where nothing says where its range begins or ends, nor whose parts it takes. |
| `items known` | 465 | What the copy of a node knows of its items: the range it owns, with the handle of which that is a part; or the handle alone, whose parts it takes. Nothing when that is not said. |
| `end place` | 480 | The place of the number a range of xs ends at. |
| `node name` | 485 | The name of the function that takes the items of a node. |
| `param taken` | 491 | A parameter of the function that takes: the list is its items. |
| `known touches` | 497 | Whether what a round knows is of its list: where it goes over the items the count is a number, and nothing is asked of the list. |
| `items taken` | 503 | A body with each item of the list taken where it was read, and read where it was read again; with its count read as the place that has it; and each function given the range named as the one that takes it. `seen`: the items taken on the way here, each with the place that holds it. |
| `item taken` | 514 | A right side in the code that takes, and the item it takes when it takes one. |
| `seen as` | 536 | Whether an item taken before is the one read now, read as the same type. |
| `call taken` | 540 | A function given the range, by the name of the code that takes it, given the count and the truth value as well; any other as it is. |
| `copies stood` | 549 | The graph with the copies of its new nodes that the walk of a held range lets stand. One it refuses refuses each that gives it a range, and so does one refused before; and a function that knows what its entry asked (16 R19) takes only when each that calls it does, as it has no entry but that one. |
| `CopyVerdict` | 565 | What is said of the copy of a node by itself: it stands; it is not wanted; or the walk of ranges refuses it, and for what. |
| `refusal noted` | 568 | What the walk refused a copy for, by the number of its node. |
| `walk verdict` | 576 | What the walk of ranges says of a function written here, by the items its calls are given. The calls are open by now, so what is refused of a handle (`handles read`) is refused of the same code as at the end of the stage; one refused is not made, the program stands, and the dump of stage 8 says so (`unmade line`). What it does with a handle it is given is as in the function it is written from, and is asked of the program whole. |
| `edge back` | 582 | When the code node i gives its range to is refused, so is i; and when i is, so is a code whose entry i is. |
| `knows entry` | 589 | Whether the function of a node knows what its entry asked. |
| `calls unmet` | 593 | The new nodes of functions that know what their entry asked, called where no node gives them the range. |
| `calls bare` | 599 | Whether one of the calls a function makes of that of a node does not give it the range. |
| `call met` | 603 | Whether a call gives the node a range its caller has as a node too. |
| `copy judged` | 614 | Whether a copy may stand: not when none could be written; nor when the walk refuses it; nor when an item it would let go one by one is a word of a type never counted, which has nothing to give up, or a real, which a list holds in a block of its own; or it ends by a call that may come back to it: its entry has work after its call, so such calls would each keep a frame. |
| `items named` | 624 | The items the function of a name is given: one of the copies, or one the program has. |
| `copy named` | 630 | The copy of a name, when it is that of a node and stands. |
| `node copied` | 638 | The node a copy is of, by its name. |
| `node numbered` | 645 | The node of the function named g with its list and its block. |
| `item worth` | 651 | Whether an item is worth the taking: one that is counted, or any that makes room for a value put in its place. |
| `ends by` | 655 | What a body ends by a call of, in the graph of calls: a function, or any value of so many arguments. An entry of the runtime is none. |
| `comes back` | 663 | Whether what is called may come back to the function of a node: the two are on one ring of calls. The program makes no value of a number of arguments that is no node, so a call of one runs nothing; a function on no ring is not known, so it may. |
| `ring numbers` | 671 | For each node of the graph of calls, by its key, the number of the ring it is on. A value applied may be any the program makes of so many arguments, so a call that comes back only through a value held in data is on the ring too. |
| `entries stood` | 679 | The graph with the functions that ask a list (`fn opening`) for the nodes some call of the functions given gives a list from its first item to its last, where the walk lets them stand; and those of them it did not have, each with the number of its node. |
| `entry judged` | 692 | The function that asks the list of a node, with the number of the node and what the walk says of it. |
| `node whole` | 699 | The first of the nodes a call gives a list whole that has a function among those given; none for a function that knows what its entry asked, which nobody calls so, nor for a list the call lends, which is read after it. |
| `range whole` | 709 | Whether a call gives a node the whole of its list: from number 0 up to the count. |
| `count given` | 719 | The count of the list a call gives a node, when it was read before. |
| `fn opening` | 726 | The function of a node for a list gone over from its first item to its last: the list is asked for its holders, once; its items are gone over with the answer; and the list goes. It reads no parameter that says where a range begins or ends: every call of it gives those of the whole list. |
| `whole given` | 744 | What the code over the items of list xs, parameter l, is given at parameter j, which is q: the items for the list, 0 and the count where its range begins and ends. |
| `FillFn` | 754 | A function where a block may be filled: its lists; the lists it holds itself, each a value it made or a parameter it owns, and no part of another; the places read from each value, which it keeps alive; and, by the place of each block it reads as a list, which places are read after that. |
| `fill fn` | 757 | None for a function that makes no block to be filled. |
| `block begun` | 771 | Whether a statement makes a block whose places hold nothing yet. |
| `holds itself` | 778 | Whether a place is a value the function holds: it is counted, was read from no other, and is no parameter the name of the function says is lent. |
| `param held so` | 781 | — |
| `lists later` | 788 | What is read ahead of a body, and with it what is read after each block of it read as a list. |
| `later joined` | 798 | What is known of the blocks of two ways; of one that both read, what the second says. |
| `block listed` | 802 | The block a statement reads as a list. |
| `SiteLines` | 809 | The statements between a block made and the list read of it: those of the block, the call that puts the values among them; those that ask nothing of the block, before the call and after it; the call, with the node it is of; and the list whose items it reads. |
| `FillSite` | 813 | A block made for as many values as a list has items, on the way to where it is read as the list of them: the block with its type, the row that makes it and the number of its places; the statements up to the one that gives the list, that one, and the body after. |
| `fill site` | 817 | What a statement that makes a block begins, when the values are put in it by one call given a list of as many items at its last use: the call reads nothing else that lies in the list, and neither the list nor what was read from it is read after. |
| `lines to list` | 830 | The statements up to the one that reads block q as a list, with that one and the body after it; none when there is no such one before the next choice. |
| `site lines` | 838 | The statements between, when they are such: one call puts the values, and what else is done to block q only readies its pages. |
| `lines of block` | 858 | The statements that read block q or what one of them made, and the others. |
| `line of block` | 864 | One of those statements, among those of the block when it reads it or what one of them made. |
| `lines around` | 870 | The statements beside a call, those before it and those after it, in their order. |
| `calls so` | 876 | Whether a statement is the call go. |
| `lines until` | 882 | The statements before a call, the last first. |
| `put call` | 890 | The call that puts a value at each place of block q: it gives nothing back, and is given with the block one list that has as many items as the block has places, which nothing holds after it (a call that kept it would lend it). |
| `lists counted` | 900 | The lists a call may have the items of, with the place each is given at. |
| `list counted` | 904 | A list given at place j, when it has n items and the function keeps no other hold on it. |
| `readies pages` | 911 | Whether a statement leaves the places of block q as they were: a function that does, a row that says so, or a statement that does not read it. |
| `lists filled` | 918 | The graph once each such block is that of the list, where the code that fills it stands. |
| `fills asked` | 925 | The nodes a function asks for: the code that would fill each of its blocks. |
| `fills written` | 929 | A function with its blocks filled where the code that does it stands, with its number. |
| `fill written` | 935 | The body with each such block that of its list, when that is held once and is the whole of its vector. |
| `fill stands` | 941 | Whether the code that fills stands, and the call asks it for the whole of the list. |
| `fill lines` | 949 | The statements of a site: the list asked for its holders and whether it is whole, its items, the block found, what was done to it with the call given the items, the list let go once every value is put, and the block read as the list. |
| `line filled` | 963 | A statement done to the block of a site: the call that puts the values is given the items, their count and the answer of the list, and the list goes after it; any other is as it was. |
| `atom given` | 973 | What the code that goes over the items is given for x: the items for the list. |
| `lists owned` | 980 | The parameters each function is to own so that its callers give the list up: those whose items it takes, by the numbers of the functions. |
| `lists named` | 988 | Such lists by the names of the functions. |
| `program taking` | 995 | The program with the lists at their last use given up to the functions that go over them (16 R21): first into the blocks made for as many values, then those gone over whole by a call. Of its functions and of those written, the ones it reaches stay. |
| `functions many` | 1004 | How many functions the program of a graph has. |
| `lists each` | 1008 | What some functions do with their lists, by their numbers. |
| `nodes read` | 1012 | The nodes of functions that may take a list alone. |
| `lists opened` | 1020 | The graph once each call of functions `ks` that gives a list whole to one that may take its items is given to the function that asks the list; then the same of the functions written for those calls, until there is none: such a function may give another list whole. It ends: a copy has one list fewer to take than the function it is written from, so there are at most as many turns as the most lists one function is given, and one. A turn reads the functions the turn before wrote, with the callers of those that know what their entry asked, and no other. |
| `functions opened` | 1030 | The functions that ask a list, those met this turn, with the copies each of them reaches that the program does not have. What a copy it has reaches was written with it. |
| `copy unwritten` | 1037 | Whether the copy of a node stands and the program does not have it. |
| `takes opened` | 1041 | A function with each such call given to the function that asks the list, with its number; none when it has no such call. |
| `name opened` | 1048 | The name of the function a call is given to. |
| `rooms owned` | 1055 | The parameters function f of p is to own though it keeps nothing of them: those whose block a value it makes could have, and the lists it goes over, by the numbers of the functions and of their parameters. |

## `lib/middle/opt/roots.ridgun` (48 lines)

The functions a program is reached from, as the rows declare them: its `main`, what a library exports, or every function of the file the build starts at. Asked by the driver before stage 7. The names a run of the entry starts from: its `main`, or, for a library, every exported function. The `main` of the file the build starts at, when it has one.

| Function or type | Line | What it does |
|---|---|---|
| `entry roots` | 18 | The names a run of the entry starts from: its `main`, or, for a library, every exported function. |
| `file roots` | 25 | The names `ridgunc steps` starts from: every function written in the file the build starts at, reached from its `main` or not, so each that calls itself has its line (FR-COMP-047 point 14). |
| `written in` | 30 | — |

## `lib/middle/opt/handling.ridgun` (771 lines)

How a value is handled where it stands (06 `own`): the positions of a statement and what each takes, the mode of each parameter, whether a type is counted, and what is known of the value of a place. How a variable holds its value: it is one holder of a counted value (`Owning`: it gives the value away or lets it go), it reads a value something else holds (`Lent`: a parameter the caller keeps, a parameter of a join every jump gives such a value, a part that cannot change read from its value), or the value has no count (a word, a value written in the program). What is known of the variables of a function before any count: a row for each place, and the parameters of each join in their order. What is known of a place, in one row, as a question of its holder asks most of it at once: its type; the value it is read from (a part that cannot change, the same value under another name); the block it is a part of; the parameter it is; whether its value is written in the program; and whether an `Unpack` gives it (it borrows from its value until the `Unpack`, and holds its own after).

| Function or type | Line | What it does |
|---|---|---|
| `Holding` | 22 | How a variable holds its value: it is one holder of a counted value (`Owning`: it gives the value away or lets it go), it reads a value something else holds (`Lent`: a parameter the caller keeps, a parameter of a join every jump gives such a value, a part that cannot change read from its value), or the value has no count (a word, a value written in the program). |
| `VarFacts` | 25 | What is known of the variables of a function before any count: a row for each place, and the parameters of each join in their order. |
| `PlaceFacts` | 31 | What is known of a place, in one row, as a question of its holder asks most of it at once: its type; the value it is read from (a part that cannot change, the same value under another name); the block it is a part of; the parameter it is; whether its value is written in the program; and whether an `Unpack` gives it (it borrows from its value until the `Unpack`, and holds its own after). |
| `ParamAs` | 34 | The parameter a place is: one of the function, by its position; one of a join; or none. |
| `BlockPart` | 37 | A part read from a block: the value it was read from, the shape of that block, and its number. |
| `VarEntry` | 39 | — |
| `Origin` | 44 | Where the value of a right side comes from: read from a variable with no count of its own, an atom of the program, or a value the operation makes, with one holder. A part that can change is read with a holder of its own (FR-COMP-037). |
| `part origin` | 48 | A part of a constructor or a tuple lies in the block of its value, and a value of a loop beside its others, each of which may give it up (`Unpack`); the first element of a list lies in its vector, read through it. |
| `origin of` | 56 | Where the result of an operation comes from. |
| `var facts` | 73 | What is known of the variables of a function before any count: their types, what each is read from, the position of each parameter and the variables written in the program. |
| `site entries` | 79 | The facts the first form of a body gives: the type of a variable it defines and where its value is read from. |
| `place entries` | 88 | The type and the origin of the place a statement binds. `Unread` binds no variable: a statement done for what it does (a count, an `Unpack`) has no fact, so the facts hold one entry for each variable, not one for each such statement. |
| `given entries` | 96 | The parts an `Unpack` gives are values of their own after it, each with its holder: `source of` and `part block of` no longer find the value they were read from; the verifier still finds it, as they borrow from it before the `Unpack`. |
| `entry known` | 103 | The facts with one entry added to them. |
| `origin told` | 112 | A counted value read from another is held through it; a word read is a copy, tied to nothing. |
| `fact told` | 126 | The row of a place changed; a place met for the first time has a row that says nothing. |
| `facts held` | 133 | The facts of a function once it is decided how it takes each parameter: a value taken from a slot the function owns has the holder the slot had, and is read from it no more; one taken from a slot it is lent is lent as the slot is. Before that is decided a value taken stands for its slot, so what is asked of it is asked of the slot. |
| `taken held` | 136 | — |
| `place facts` | 142 | The row of a place; none for one nothing binds. |
| `join param` | 146 | Parameter j of a join, by its place: a jump gives its atom j to it. None where the join has no such parameter, which `verify m` says. |
| `param of place` | 152 | The parameter a place is; none for one nothing binds. |
| `is param` | 158 | Whether a place is a parameter, of the function or of a join. |
| `param number` | 162 | The position of a parameter of the function; none for a parameter of a join and for any other place. |
| `is counted` | 168 | Whether a variable holds a counted value that is not written in the program. |
| `counted facts` | 174 | The same of the row of a place, for who has it already. |
| `place holds` | 180 | The one reading of the type of a place: whether it is one that `asks` takes. A place no statement and no parameter binds has none: `verify m` says it where it is read, an internal error of the stage, so what is answered here then builds nothing. |
| `type asked` | 186 | Whether the type of a row is one that `asks` takes. |
| `holding of` | 192 | How a variable holds its value, given how the function takes its parameters. A value made here has a holder of its own. |
| `holding said` | 198 | How the place q holds its value, by its row. |
| `param held` | 208 | Whether a counted place read from no other is owned: a parameter of the function as its position says, one of a join as its place says; any other is made here, with a holder of its own. A parameter of a join that nobody decided is an internal error of the stage (`undecided joins`), so what is read here then builds nothing. |
| `source of` | 215 | The value a variable is read from, and the block a part lies in: none for a part an `Unpack` gives, which holds its own value after it. |
| `source said` | 221 | What a row says its place is read from, unless the place was given a holder of its own. |
| `part block of` | 226 | — |
| `joined places` | 232 | The parameters of the joins of a function. |
| `root place` | 236 | The variable a variable is read from at the end of its chain: itself when it is read from none. |
| `with sources` | 242 | A variable and every variable it is read from: a value read from another keeps that one alive. |
| `uses of` | 249 | The places a list of atoms keeps alive: each variable and everything it is read from, added to a set. |
| `atom uses` | 252 | The places one atom keeps alive, added to a set. |
| `Position` | 269 | It keeps the value (`Kept`: a value made of it, a function value, the result), an entry of the runtime takes it and may change it in place (`EntryTakes`), it gives it to parameter j of a function of the program, which keeps it or reads it as its mode says (`ByMode`), or to parameter j of a join, the same (`ToJoin`), the runtime keeps a holder of its own while the code keeps the one it has (`RuntimeKeeps`: an operand a row hands to another thread, `handed by`, which the queue holds until the other side takes it, or one that may lie in what the row gives, `lent back`, which that value holds; or an operand of an entry, `runtime held`), it reads the rest of the list, which the list becomes when nothing reads it after (`GivesRest`), it is read before the operation runs, where the holder its entry takes is made (`LentFirst`), it is asked whether the holder the function has of it is the only one, or its block or an item is taken as that answer says (`AskedAlone`: the answer counts the function's holder, so there must be one), it is changed for whoever holds it, as the `mut` of the language says (`WrittenIn`: nothing is freed or kept by the write, and the value written in is `Kept`, so it has its holder), or it only reads it (a row of the registry, a part read, a test). |
| `adds holder` | 274 | Whether a value of more than one holder may be left where an operation takes one so. |
| `rhs positions` | 280 | The operands of an operation, each with how its place takes it. |
| `room positions` | 326 | What is done with the room of a group: it is given the holder of a value another did (`RoomGiven`); another thread may take one more holder of each value lent to it or shown there, as an entry may (`runtime held`), and so until the room is left. |
| `position by` | 333 | What the code does with an operand taken in way t. |
| `stored position` | 337 | What a tensor keeps of a value written into it or made with it (`element take`). |
| `made positions` | 343 | The places of a tensor made: its items, the value it is filled with and the list it is made of are stored (`stored position`); the sizes are read; a tensor given other axes is taken, whatever it holds. |
| `loop positions` | 354 | A loop reads every tensor and number it is given but the tensors it writes in place (lent to it, FR-COMP-031 AC-31), and keeps the tensor whose block it renews (as `Reuse`). |
| `loop position` | 362 | What a loop does with an atom it is given; nothing is said here of a tensor whose block it renews. |
| `written into` | 369 | The tensor an output is written into where it lies. |
| `end positions` | 375 | What the last operation of a path does with each atom it is given. |
| `numbered positions` | 385 | The atoms of a call to a function of the program, each paired with its parameter number. |
| `row positions` | 393 | An operand a row reuses is taken by its entry; the others, and the operands of the rest after its parameters, are read (16 R3). A lent operand is read by the code: the call makes the holder its entry takes. The operands of a call of a row, with the places of those the runtime keeps a holder of. |
| `operand position` | 401 | An operand the entry takes; else one what it writes holds, as a value made holds its parts; else one lent, whose holder is made before the entry runs; else one of which the runtime keeps a holder of its own (16 R13: the build knows it has more than one holder after the call); else one the row reads. |
| `runtime kept` | 412 | The operands of row k that the runtime keeps a holder of: those it hands to another thread, and those that may lie in what it gives. A row the registry lacks is refused by the verifier of M after this stage (`row fault`), so no code is made of it; until then each operand is taken as kept, the reading that lets no holder go. |
| `read only` | 417 | The atoms marked as only read. |
| `more held` | 421 | The atoms an operation gives one more holder: that of an `Inc`, those of which it takes a holder made for it or the runtime keeps one, and those a row may give back. The marks of one holder and the verifier of the holders both read it. |
| `returned atoms` | 426 | The atoms a row may give back, or hold in what it gives. A row the registry lacks is said by `verify m` (`row fault`); here it may give back each. |
| `may come as` | 436 | Whether the value of an atom may be one of a type a row gives it back as. A row from any value to a text gives back a text alone, and a value that always has parts is none, nor a number: it is not given back as one. An atom written in the program has no holder to ask of. |
| `runtime held` | 442 | What an entry the compiler calls itself is given: it may give back what it is given, with one holder more (`rg_value_copied` gives the value itself when nothing in it is copied), or keep it (the value of an `idem` function). |
| `kept all` | 445 | The atoms marked as kept. |
| `position atom` | 448 | The atom of a pair of atom and position. |
| `position taken` | 451 | — |
| `Modes` | 455 | By the number of each function. |
| `ModeFlow` | 478 | The parameters of the program are the nodes of a graph; an edge says "when the first is owned, so is the second", and the owned parameters are those its seeds reach. Seeds: a parameter the body gives away itself (returns it, puts it in a value or a function value, gives it to a function value); one whose block a value made after its last use could hold (`rooms of`), so that a function that builds a tree from a tree uses its blocks again; every parameter of a function reached as a value, of a root, of a lambda; the parameter of a callee that a call in the last place gives a value the caller owns (R2). Edges: from a callee's parameter to the caller's parameter given to it itself (the caller then moves it), and from a caller's parameter to the callee's parameter a call in the last place gives it or a part of it (R2: nothing can let it go after that call). So the modes are one walk of the graph, each node and each edge once, whatever the order of the calls. A parameter its name says is lent (`lent params`) is no node of it: no call gives it a value to keep. A parameter of a join is two nodes. One is held (`held node`): the join lets its value go, so every jump gives it a holder. It is so when some jump gives it a value the function owns, or one read from it (`way flow`): a parameter owned, a parameter of a join held, a value made. When every jump gives a value something outlives the join for, the join only reads it, and gives a holder to what it keeps (16 R20). The other is asked for (`wanted node`): the code of the join keeps it, a part of it, or could use its block, which it can do only when the parameters its value is read from are owned, so they are. For a parameter of the function the two are one node. With the seeds and the edges, the next free node and, by the number of each function with joins, the parameters of these with the node of each that is held. |
| `Nodes` | 481 | The nodes of the parameters of a function and of its joins, by their places: the held ones, and those asked for. |
| `held node` | 484 | The node of a place; none for a place that is no parameter. |
| `wanted node` | 487 | — |
| `join node` | 492 | The held node of parameter j of a join. |
| `nodes begun` | 498 | The nodes of a function: those of its own parameters it has, those of its joins are the next free ones, two for each. |
| `nodes put` | 509 | The nodes of some places, put among those of others. |
| `flow begun` | 512 | — |
| `FnNodes` | 517 | A function of the program, its number and the first node of its parameters. A walk of the functions is given these, so no function is asked for by a number that may have no node. |
| `parameter nodes` | 520 | The nodes of the parameters of a function, in their order. |
| `SoleClaims` | 526 | What the marks of one holder rest on in the whole program (16 R13): by the number of a function, whether each of its parameters is said to have one holder at every call, and whether its result is; and the functions something else than a call of the program reaches, of which no parameter can be said so. The solver says it (`claims made`, middle/opt/holders) and the verifier of the holders judges it (`owned faults`, middle/opt/counts). |
| `Started` | 530 | The functions with their nodes, in the order of their numbers; the first node of each by the key of its name, for a call, which has only the name (`param node`); and the next free node. |
| `modes of` | 533 | How each parameter of each function is given: lent, or owned. |
| `first nodes` | 542 | The first node of each function, by its number and name. |
| `nodes met` | 548 | What the seeds reach, but the nodes left out and what is reached through them alone. |
| `lent nodes` | 554 | — |
| `KeptWhole` | 561 | Those it gives itself to a place that keeps them (a value, its result, an entry that takes them), or to a parameter kept whole of a function it calls or of a join of it: on such a path it needs a holder of its own, whoever calls it. Every other owned parameter is owned for its parts or its block, which only a value of one holder can give up. |
| `wholly kept` | 563 | — |
| `whole flow` | 569 | — |
| `is kept whole` | 579 | Whether parameter j of a function is kept whole. A function the program lacks is said by `callees missing`, and a parameter the function lacks by `mode faults`: what is read of either here builds nothing. |
| `started` | 584 | The numbering of the parameters with function k added: its first node and the next free one. |
| `modes at` | 590 | The modes of a function, by the nodes that are owned. |
| `mode flow` | 597 | Adds to the flow the seeds and the edges that one function gives, every parameter being a seed when the function is reached as a value. |
| `site flow` | 607 | Adds to the flow what one form of a body does with its atoms: seeds for parameters it keeps, edges for those it gives to a function of the program. |
| `way flow` | 617 | A value given to a join: its parameter is held when the function owns the value, or the one it is read from. |
| `ways held` | 627 | The modes of the parameters of a function and of its joins, given which of its own it owns. |
| `site positions` | 636 | What one statement does with each atom it is given. |
| `given flow` | 644 | What a place asks of the parameter it is given, by its node (`asked param`, `wanted node`; none when it is given something else). A place that keeps it, or takes it to change it, is a seed; a parameter of a function of the program or of a join, an edge from that parameter to it. |
| `asked param` | 659 | What a place given `a` asks something of: `a` itself, or the value the counted part `a` is read from (FR-COMP-047 point 7: a parameter the callee keeps a part of is not borrowed). Only a parameter, of the function or of a join, has a node (`wanted node`), so nothing is asked of any other. Owned, the parameter gives its parts up (`Unpack`, 16 R4) and the part moves with its one holder, so a list in a field of a value has one holder when it grows, in the body or in a function it is given to (FR-COMP-047 points 2 and 3); lent, the part would get one more holder, or be copied at the change itself. |
| `asked flow` | 668 | What the code of a join asks of its parameter j, it asks of the parameter its value is or is read from, whose node is i. A parameter the join lacks is said by `verify m` (`jump fault`); one that holds no counted value has no node, and keeps what it is given whole. |
| `last flow` | 676 | A call in the last place: its callee's parameter is owned when it is given a value the caller owns (R2), so an edge from the caller's parameter it is read from; and, given the parameter itself, the edge back as for any call. |
| `direct param` | 685 | A counted parameter, of the function or of a join, given as it is, not a part of it. |
| `param node` | 693 | The node of parameter j of the function a name calls; none for a parameter the name says is lent, and for a name the program does not have, which is reached as a value. |
| `seed added` | 698 | — |
| `edge added` | 701 | The flow with an edge added. |
| `param owned` | 706 | Whether parameter j of a function is owned, by the numbers its functions have in the program. A name the program does not have is said by `callees missing`, so what is read of it here builds nothing. |
| `modes numbered` | 712 | The modes of function k; those of a function of no parameters where the table has none for it (`modes of` gives every function of the program its own). |
| `fn modes` | 717 | The modes of the parameters of the function of a name, none if there is none. |
| `RunLet` | 732 | A part of a constructor or a tuple that cannot change is read right after the `Let` that binds its value, or at the start of its run of `Let` when the value comes from before the run. A read changes nothing, so the body computes the same; and the last use of the value then comes before the operations that take its parts, so `parts taken` finds each part given a holder and the value let go around one operation, and the value gives its parts up (`Unpack`): a list held in a field of a value of one holder grows in place. The count of a list or a text is read there too: read after the list grew, it would keep it held while it grows. A run ends at the first statement that is no `Let`, and a part read in an arm stays in it, where the shape of the value is known; but what always holds of a value (`fact read`) is read in the run already where the run gives that value, or a part of it, to a place that may change it, and only such reads of it follow (`raised early`). |
| `let run` | 735 | The `Let` that open a body, and the statement that ends them. |
| `param known` | 741 | A parameter, of the function or of a join, with its type. |

## `lib/middle/opt/viewing.ridgun` (153 lines)

What a pass sees of the values before a statement (13 §4): the rows a form reads, the rest a case leaves, and where each block came from, so that two of them are known to be apart. What is known on a path: the value each variable was made by, the atom read in place of a variable, the constructor a choice found a variable to have, the value and position each part that cannot change was read from, the joins one jump reaches, with their parameters and code, the number of jumps to each label (counted once for each round, in one walk), how each variable bound so far is held, the variables a statement of the function may change or share (`changed places`), the lists one statement alone reads, to join them to another (`iv_joined`), and the items of each of those built so far (`iv_items`); and the function the path is of, with its parameters (`iv_own`). A comparison the build knows (`compared`, an `Apart` of one atom twice, and one of two blocks that cannot be one, `iv_origins`) is its truth value, an atom like any.

| Function or type | Line | What it does |
|---|---|---|
| `RowsSaid` | 18 | Where the rows of a region lie (`GivenRows`): how many elements each has, the first row, how many the region goes along, and its jumps, two numbers each. |
| `rows of form` | 21 | What the form of a region says of its rows, and its atoms; none when it does not give rows. |
| `rows in view` | 28 | The tensor a region made in view (`made`) is of, the kind of its elements and where its rows lie, when its form says it. |
| `rows made` | 34 | The same of what a statement makes. |
| `row origin` | 43 | Where the rows lie that row c of a region is counted from, with the statements that work it out: the first row, and for each jump the rows it passes, as many times as c has reached it. |
| `jumps passed` | 47 | The rows of the jumps js that place c has passed, added to where the rows lie so far (`lo`), from number k of the row at q. |
| `BlockFrom` | 63 | Where the value of a place came from, the statements of the function counted in the order they run (the code of a join after the code that jumps to it): a block made here that no statement gives on (`KeptHere`), one made here and first given on at statement n (`GivenOn n`), or a value of elsewhere that came at statement n (`CameFrom n`), which may be any block given on until then. |
| `BlocksSeen` | 66 | The places seen so far, and the number of the next statement. |
| `block origins` | 69 | Where each block a function names came from: its parameters before its first statement. |
| `blocks noted` | 73 | One walk of the statements, each with the number it runs at. |
| `block noted` | 84 | The value of the statement at hand put at its place. A word is no block, and is not noted. |
| `came noted` | 94 | Values that came from elsewhere, all at one statement: the parameters of a function or of a join. |
| `given noted` | 100 | The blocks made here that the statement at hand gives on, but for those one before it gave. |
| `known apart` | 105 | Whether two places cannot name one block: one was made here, and the other was made here too, or came before anything was given the first. Of a place not noted nothing is known. |
| `first given` | 115 | The first statement that gives a block made here on: n, when none before it did. |

## `lib/middle/opt/turnlines.ridgun` (198 lines)

The lines of a round and the ways out of it (16 R18): what a turn makes before it goes on, where it leaves, and what each way asks. A statement: its place, its type, its right side. The statements a body starts with, in order, and the rest. Statements in order before a body. The ways out of a round after its count, on the way to its call: a tree of choices by a truth value, each with the statements before it, its test, and what each truth of the test leads to. It leaves there, or stays in the round; a choice of which no arm leaves is one that stays.

| Function or type | Line | What it does |
|---|---|---|
| `TurnLine` | 15 | A statement: its place, its type, its right side. |
| `GoesOn` | 18 | How a round goes on: the number that moves, the order in which it stands to the other while the round goes on, and that other. |
| `goes on by` | 23 | What a statement says of how a round goes on whose way on is taken when its value is `on`: a comparison of a number that moves with one that does not, read with the one that moves first, whichever side it was written on and whichever truth goes on. The one reader of the end of a round (16 R16 to R18). |
| `lines before` | 32 | The statements a body starts with, in order, and the rest. |
| `lines body` | 38 | Statements in order before a body. |
| `WaysOut` | 43 | The ways out of a round after its count, on the way to its call: a tree of choices by a truth value, each with the statements before it, its test, and what each truth of the test leads to. It leaves there, or stays in the round; a choice of which no arm leaves is one that stays. |
| `ArmRead` | 47 | The arm that calls the round, read along the way to that call: the statements up to its last way out, its ways out, what it does after them, and the arm with another body in place of that. |
| `arm read` | 53 | The arm b read, when it calls round me: statements, then a second choice by a truth value, of which one arm goes on to the call and the other leaves; or the code that goes on to it written as a join, and before it the choices that lead there or leave (`ways leaving`); and so on. From the first thing on that is neither, it is what the round does when it does not leave. Nothing when b never calls it. What calls the round is known from what is read inside, so each body is read once, however many ways out there are. |
| `calls itself` | 83 | Whether a right side is a call of the round. |
| `arm whole` | 89 | An arm with no way out. |
| `ways ahead` | 93 | An arm read further on, with the statements and the ways out before it, and what `around` puts around its code. |
| `way kept` | 99 | The ways out of an arm, as an item of those of the round: none when every path of it stays. |
| `ways leaving` | 107 | The ways a body leaves by without going to join l: the body itself when nothing in it goes there; else, of a choice by a truth value, those of each arm. None when what it does with values chooses the way; and none when a statement on the way to l does more than work out a value: the round would go on without it. |
| `kids leaving` | 121 | A body whose way is no choice by a truth value: it leaves when nothing inside it goes to l. |
| `choice leaving` | 127 | A choice by t after some statements, with the ways of each arm: all one way when both arms are. |
| `WaysAsked` | 138 | What a round asks before some of its places in the stead of its ways out: the statements the tests are worked out by, and the tests, each with the truth a way is taken on. |
| `ways asked` | 143 | The first test on each way out that is the same at every place, the values of `staying` being so, `before` the statements of the round before its ways. None when a way has no such test: a round may then leave at a place where it did not at the one before. The ways are gone down once for the tests, and once for the statements, each of which reads only what lies before it. |
| `way asked` | 155 | The tests asked so far, the last first, with those of one tree more. |
| `truth asked` | 166 | The tests so far, and that of one arm of a choice: the round leaves when t is the truth value the arm is of, unless every path of the arm stays. |
| `way lines` | 172 | The statements of a tree of ways after those so far, the last first. |
| `line alike` | 178 | The values that are the same at every place, with that of a statement whose operands are. |
| `line wanted` | 184 | Walking back over statement l: the statements kept to work out some places, and those places, with l and what it reads when it makes one of them. |
| `let as line` | 189 | — |
| `tests held` | 193 | Body b where every test holds, else label l. |
| `works out` | 197 | Whether a statement does nothing but work out a value, count the places of a region, or make a region or a function value. |
| `lines by place` | 204 | The right side that makes each place. |
| `TurnAsk` | 209 | A test of the turn: the statements it needs, and the truth it asks. |
| `Questions` | 213 | The questions a turn, or the entry of a round, asks before it: the next free site, the place its new places are under, the statements made for the next question and the questions so far, the last first in both. |
| `asks from` | 215 | — |
| `value entered` | 219 | A value made before the next question, at the next free site. Nothing else gives a place to a value a question reads. |
| `truth entered` | 225 | A question: whether truth a holds, after the statements it reads. |
| `order entered` | 229 | The question whether a and b stand in an order. |

## `lib/middle/opt/roundseen.ridgun` (535 lines)

A round seen as a loop over the elements of its regions (16 R16): the scalar work of a turn, the axes each region is read along, and what the run must be asked before. What the run must find before a round goes as a loop: two numbers in an order, or that two tensors are not one block. The loop of a round, and what the run must find for it, the counts equal and the tensors apart: the space is `along`, the counts of the axes the round goes along, and after them the space of its step, when that is a loop; each region read or written goes along as many, and a row is written of the sizes the step makes it with.

| Function or type | Line | What it does |
|---|---|---|
| `RunAsk` | 17 | What the run must find before a round goes as a loop: two numbers in an order, or that two tensors are not one block. |
| `loop of round` | 22 | The loop of a round, and what the run must find for it, the counts equal and the tensors apart: the space is `along`, the counts of the axes the round goes along, and after them the space of its step, when that is a loop; each region read or written goes along as many, and a row is written of the sizes the step makes it with. |
| `region used` | 38 | 1068 |
| `counts asked` | 44 | The pairs of counts of region u and of the space that are not one atom. |
| `rows asked` | 48 | The sizes a row is written with that are not one atom with those its region gives there. |
| `counts apart` | 54 | The size of the space at the index an axis is written whole along and the count c of that axis, when they are not one atom. |
| `out of round` | 60 | A write of a round: into the tensor of its region at the place of the region. Which tensors it is made apart from is asked before the loop (`write asks`). |
| `write asks` | 70 | That the tensor an output writes is no block of one the loop reads at another place. A round reads there what the rounds before it wrote, and a loop what was there before it: so where the two are one the round stays a round. One tensor under two names is found by the run, and under one name is known here: the question is then of one atom twice, which is false. |
| `Ending` | 77 | How a part of a round ends: giving the value of the function, going on to a join with values, or calling the round itself. |
| `Scalars` | 84 | What the walk of a round has found: its steps so far, the value of each place bound (a step or an atom, and its type), the regions it may read and write, the regions read or written, the writes in order, what is made in the round of what every round has, which the loop makes once before it; the rows, by place; and the space of the loop its step is, empty when the step is of scalars. |
| `RoundRow` | 96 | A row a round holds, a tensor: the one a region gives at the counter; or the one its step makes, by the value and the kind of each element and the place of that element, on each axis of the row, in the space of the loop. |
| `RoundWrite` | 99 | A write of a round at its counter: the region, the value, and its place on each axis the region gives (none for an element). |
| `RoundView` | 104 | What a round has in view: the regions made in its body from what every round has, by place; its counter; its name, by which it calls itself; its parameters but the counter, which every round has as the first (ranges, `moves by one`); and how many axes it goes along. |
| `RegionSeen` | 107 | A region made in view: the kind of its elements, the way of each axis, its tensor and its parts. |
| `scalar part` | 111 | A part of a body: a row of the table of scalar operations on words, a loop on a row, a size, a value passed on, a choice of a whole number or a truth value, a join of the arms of one, the value given. |
| `same atom` | 151 | Whether an atom of a region (its tensor, a first place, a count) is the same in every round: a number, or a parameter but the counter. A region made of such atoms in a round (where a function given to the walk was opened) is the same region in every round, so its parts stand for it before the loop. |
| `region seen` | 158 | Whether a statement before made the region r. |
| `round row` | 166 | A row of a round on its regions or its counter: the element of a region read at the counter, a step (its place the one of the region, by its ways; a word, as an element of a whole number kind is, whatever the type of a variable of the signature held it as); a value written at the counter into a region, an output; the counter plus one, the counter of the next round. A region with an axis given gives a row at a place, no element, and is written with one. |
| `word kind` | 189 | Whether an element kind is a whole number held in a word. |
| `region place` | 198 | The place of a loop that reads region rs at the place the counter names: on each axis gone along the next index of the space, the whole of it when the region goes along the whole axis, else a part from its first place; on each fixed axis its index; on each axis it gives, the next of gs, from the first place of that axis. None when the region does not give as many axes as gs. |
| `ways placed` | 201 | 1299 |
| `axis put` | 212 | A place before the places of the axes after it, when each is known. |
| `axis from` | 217 | A place on an axis counted from its place a on: the index itself from a, or the sum of the two when the build has it. |
| `sum known` | 228 | The sum of two places of an axis, when one is the first or both are numbers whose sum is a word; a number below 0 is no place. |
| `steps joined` | 240 | The loop a round has for its step, its steps joined to those of the round: its space comes after the axes the round goes along, so each of its indices moves up by as many; a row a region gives is read in the table, at the place of the region and of the element; any other tensor is one every round has. Its one output, a new tensor, is a row the round holds. What it reads is what R16 says such a step reads: the element at the counter, by indices, and what every round has. A row read at the place a value gives is not the element at the counter, and a number worked out from the row is not one every round has: a round of such a step is no loop, nor is one of two steps. |
| `axes of place` | 255 | The axes of a place in a space of m: every index in its order at the element; a place at a value is on none. |
| `axes held` | 261 | The same in the space of the loop of the round, whose first n indices are the round's own. |
| `step moved` | 267 | A step of the loop of a round, m the axes of its space and off the steps of the round before it. |
| `place moved` | 280 | The tensor the loop of a round reads as a at a place of its own space, and where: the table, for a row a region gives. |
| `row held` | 298 | The row a round holds at an atom, if it is one. |
| `axes moved` | 304 | Places on axes in the space of the step, in that of the loop, where n indices come before. |
| `axis moved` | 308 | One place on an axis moved so: an index is n further on, and an atom the one that holds it before the loop. |
| `arg moved` | 320 | A value a step of the loop of a round reads: an earlier step of that loop, moved past those of the round; or what every round has. A word the round works out for its row is none of these. |
| `number staying` | 330 | A number the same in every round, by the atom that holds it before the loop. |
| `size said` | 337 | The size of an axis of a row a region gives, the count of that axis of the region; and of a tensor every round has, read once before the loop. |
| `scalar arg` | 351 | What an operand is for a loop, with its type: one of the values known as scalars, or a whole number; nothing for the rest. |
| `scalar args` | 357 | 1322 |
| `arg joined` | 360 | 1325 |
| `arg of` | 365 | 1332 |
| `arg type` | 368 | 1335 |
| `stepped` | 373 | Row k on the atoms xs, bound to q: a step, when the row is one of the table of scalar operations and reads its operands as words of 64 bits (`word row`). |
| `word row` | 382 | Whether row o on operands held as t is the same row at the kind of the steps: every row on whole numbers; on truth values, the rows that keep 0 and 1 (`not` of 1 is no truth value at 64 bits). |
| `truth row` | 390 | Whether a scalar row may give a truth value: an order does, and `and`, `or` and `xor` of truth values. |
| `value bound` | 395 | 1393 |
| `step added` | 398 | 1396 |
| `params bound` | 401 | 1399 |
| `param bound` | 407 | A parameter of a join bound to the value an arm gives it. Every value a part binds is a word (a step, an element of a region of whole numbers, a number), so a parameter held as a value or as a word of any type, which an element of the kind a copy for kinds put in place still is in the types of the function it copies (16 R17), or as a counted value is that word: an Int. |
| `switch chosen` | 415 | A choice of a whole number or a truth value: the steps of every arm, then the value of the first arm whose test holds; the arms end alike (all give the value of the function, or all go on to one join with as many values). |
| `arms kept` | 422 | The arms of a choice computed, when none of them writes or has a loop: every arm is computed, so a write in one would be done whichever arm the test takes. |
| `armed` | 429 | The arm of the default, or of the last case when there is none, and every other case with the number its test reads; Nothing when a test reads no whole number or truth value. |
| `tested arms` | 439 | 1445 |
| `arm tested` | 442 | 1448 |
| `test number` | 447 | 1455 |
| `truth word` | 453 | 1467 |
| `arm chosen` | 460 | Case (k, body) before the value chosen so far: its steps after those so far, then each of its values when the value tested is k, else the value so far. |
| `values chosen` | 469 | 1482 |
| `arg picked` | 474 | a when the truth value c is 1, b when it is 0, with no jump: b xor ((a xor b) * c), three rows of the table every generator writes (ASSUMPTIONS A160). |
| `value chosen` | 479 | 1485 |
| `axes alike` | 485 | The counts of the axes gone along of the first of some regions, and each pair of counts the run must find equal for the others to go along as many; none when there is no region, or one goes along none, or along more axes or fewer. |
| `round viewed` | 493 | What a round has in view with counter c, along one axis, with no region yet. |

## `lib/middle/opt/rowways.ridgun` (354 lines)

How each tensor of a round moves from a turn to the next (16 R18): a row, a step of so many, or not at all; and how many turns are left. A value of a turn, for its rows: one atom, the same in every row, with the lanes it holds if it holds lanes; one word for each row; or the place of one value of lanes holding the lanes of every row side by side, n lanes of the element each (the vector values of M, 06). What a parameter of a round is from one row to the next: the same, or a number that goes up or down by a number written, above 0. Which way a number goes from row to row.

| Function or type | Line | What it does |
|---|---|---|
| `RowValue` | 22 | A value of a turn, for its rows: one atom, the same in every row, with the lanes it holds if it holds lanes; one word for each row; or the place of one value of lanes holding the lanes of every row side by side, n lanes of the element each (the vector values of M, 06). |
| `RowStep` | 26 | What a parameter of a round is from one row to the next: the same, or a number that goes up or down by a number written, above 0. |
| `RowsWay` | 29 | Which way a number goes from row to row. |
| `way moved` | 32 | A number moved by another that way. |
| `RoundParts` | 38 | A round as a turn reads it: the statements before its test, the test and its arms, and the statements of the arm that calls round, before its call of the round. |
| `Widening` | 43 | What a turn is written from: the program, which of its operations reach a choice, the target, the set of the version, the rows of a turn (before the width is worked out, the largest `by`); and what it has written: the next site no place is under, the value of each place for the rows, the parts of lanes cut out for one row, and the statements, the last first. |
| `places moving` | 55 | The parameters of a round that change from row to row. |
| `round parts` | 59 | The parts of a round of that shape, and what its call of itself gives. |
| `param by row` | 70 | What a parameter is from one row to the next, by what the call of the round gives it: itself, or itself moved by a number written (`number beside`) that is not 0 and at most `word margin`. |
| `counter moves` | 80 | A number moved by one: an add or a take away (`row moves`) of the parameter and one. |
| `moved by` | 86 | Up by a number above 0, down by one below. |
| `TurnNames` | 93 | What the statements of a turn name: the first place of each number made (`FirstMade`), the numbers beside those that move, the type of each place, the atoms named other than for a shape with their rows, where each block came from (`block origins`), and what makes each place. |
| `blocks asked` | 108 | What the entry of the round asks so that the statements of a turn may run for all its rows each, one statement after the other: a tensor of write is named by one statement alone but for its shape, or by each at the row of the counter (16 R18): one that moves, or beside one, the same in all of them. Then no row of the turn reads what another writes, as each number of a row is another row of the tensor (`LanesRead`), and in one row the statements keep their order. A row whose number stays is every row's, so what one row wrote the next reads: such a round goes one row a turn. The same holds of another tensor the statements name, which may be the same block under another name: it is known here to be another (`known apart`), or named at that same row, or asked at the entry to be another (`TwoBlocks`). None when a tensor can be neither. |
| `turn names` | 120 | What the statements ls of a round of f name: the row each place holds, the type of each, and the places that stay through the rounds. |
| `flat asked` | 133 | The facts of every pair, each once; none when a pair has none. |
| `rows of atom` | 139 | The rows of an atom the statements name. |
| `told apart` | 145 | What is asked of tensor x, written, and of tensor y, so that no row reads or writes in y what another row writes in x: nothing where they are known to be two blocks, where both are named at one row of the counter, or where y is what a statement gives of the tensors it names, each asked in its turn; else that they are two, when both are given to the round and stay. None when it cannot be asked. |
| `two blocks` | 154 | The fact of two tensors, one for both orders: each may be written, and asked beside the other. |
| `tensor staying` | 160 | Whether q holds one tensor through all the rounds, so that asking of it before the first is asking of it in each. |
| `gives operands` | 167 | Whether a place is what a statement of the turn gives of its operands alone: an operation on groups, a name for a value, or a tensor given other axes. |
| `rows beside` | 173 | Whether two tensors are both named at one row of the counter, of as many lanes. |
| `row like` | 179 | Whether a row lies where another does in a tensor on the same data: whatever count each is checked below. |
| `tensors touched` | 186 | The places whose blocks a statement reads or writes: every value on the heap it names, but for a shape, and for a list of which it reads an item that is no block. |
| `blocks among` | 192 | The places of some atoms that hold a value on the heap. |
| `block place` | 196 | The place of an atom that names a block; a number, and a place that holds none, give nothing. |
| `block held` | 202 | Whether what q holds lies on the heap. |
| `NumberMake` | 208 | What a number is worked out from: an operation of the table of scalars on atoms, or a size read. Two of one make are one number. |
| `FirstMade` | 211 | The makes met so far, each with the place first made so, and that place for each place made so again. |
| `number noted` | 215 | The makes with that of one statement more, its operands each by the first place made as it was: so a number is met once, however many are worked out from it. |
| `number make` | 223 | What a right side works out, when it is a number two places may have been worked out alike. |
| `make order` | 230 | The order of the table of the makes. |
| `RowNamed` | 242 | A row of a tensor a statement reads or writes: where its rows lie, its number, their count, each by the first place made as it was; and the lanes of a row. |
| `line names` | 246 | The atoms statement l names other than for a shape, each once more in its row of the table, with the row of it the statement reads or writes when it is a tensor of rows. |
| `lanes of line` | 254 | The lanes of the row a statement reads, which are its value, or writes, which are its last operand; none of any other statement. |
| `row named` | 263 | The run of lanes from lo to j, of n, as it stands before the loop. |
| `row met` | 269 | The row of x a right side reads or writes; none when it takes x another way. |
| `one row named` | 276 | Whether the statements that name a tensor are one, or all name one row of it, the row of the counter. |
| `row of counter` | 283 | Whether a row is that of the counter: a number that moves, or one beside it. |
| `RowsLeft` | 294 | What the rows left are (16 R18, "while g or more are left"): the test of the round compares a number that moves with a value that stays, and the arm that calls round is taken while the comparison holds. The number (`left_moves`) goes to the value (`left_goal`) by `left_step` a row, up or down (`left_way`), and one more (`left_slack`) for a comparison that holds at the value itself; so g or more rows are left when the way between them is above g - 1 steps. The place of the test names the statements the turn asks with. |
| `count left` | 296 | The rows left, when the test of the round compares a number that moves by one with a value that stays and the arm that calls round is taken while it holds. |
| `arm taken when` | 307 | The truth the arm that calls round is taken on: the test of its case; the other truth when it is the arm that no case names and one case names the other. |
| `case truth` | 313 | — |
| `truth turned` | 318 | — |
| `left of order` | 323 | The rows left of a comparison of a number that moves and a value that stays, on either side. |
| `number moved` | 329 | The way an atom that is a parameter moves, up when its row adds, and by how much; nothing for one that does not. |
| `step of param` | 334 | — |
| `stays at entry` | 340 | A value the round has when it starts and never changes: a constant, or a parameter that stays. |
| `left by order` | 348 | The rows left for a number q going by s up while below n (n − q), or down while above it (q − n); one more when the comparison holds at n itself, and as many when it holds until q is n: a number that goes by more than one may pass n and go on, so of that one the rows are not known. |
| `line at` | 356 | The turn with a statement written last at the place given. |
| `place made` | 360 | A new place under q, at the next site. Nothing else of a turn gives a place its number. |
| `line made` | 364 | A statement written last at a new place under q, and that place. |

## `lib/middle/opt/rangefacts.ridgun` (375 lines)

What a walk over the ranges of a list knows (13 §5): the items a function owns, what is left of a range it holds, what a condition tells, and how the ways that meet at a label agree. A number as a walk knows it: a place moved by a number written, or that number alone. The items left in a range: nothing asked of them since the last was taken; so many at least, one or more; or none. The items `hrg_items` from the number `hrg_from` up to `hrg_to`, which is never the lesser, both words of a list's places; the truth value that says whether the list has no other holder (`hrg_when`). How the range ends (`hrg_ends`; not said yet of one opened here, until a function that says it is given a part, or a block is made for its values), the place whose item was taken and which holds no new value yet (`hrg_open`: of a range that ends filled), and, of one opened here, its list and what that was asked.

| Function or type | Line | What it does |
|---|---|---|
| `Spot` | 18 | A number as a walk knows it: a place moved by a number written, or that number alone. |
| `ItemLeft` | 21 | The items left in a range: nothing asked of them since the last was taken; so many at least, one or more; or none. |
| `HeldRange` | 27 | The items `hrg_items` from the number `hrg_from` up to `hrg_to`, which is never the lesser, both words of a list's places; the truth value that says whether the list has no other holder (`hrg_when`). How the range ends (`hrg_ends`; not said yet of one opened here, until a function that says it is given a part, or a block is made for its values), the place whose item was taken and which holds no new value yet (`hrg_open`: of a range that ends filled), and, of one opened here, its list and what that was asked. |
| `ListOpened` | 38 | The list whose items a function goes over from its first to its last, and what it was asked before. |
| `spots apart` | 41 | How far a number is past another, when the two are one place, or none, moved. |
| `spot moved` | 47 | A number n more. |
| `range learnt` | 52 | What a range learns of `a` and `b` being in the order `o`, when one is a place of the range beside its first and the other its end. |
| `range asked` | 60 | What the number `d` past the first of a range says of it, being in the order `o` with the end. The first is never past the end, so a first that is not the end is before it. |
| `left told` | 72 | What is known of the items left once n of them are told to be there: the most told so far. |
| `some left` | 78 | Whether an item is there to be taken. |
| `range over` | 84 | Whether nothing is left to take of a range, nor to put in it. |
| `range alike` | 88 | Whether two ranges begin and end at the same places, and are open alike. |
| `range met` | 95 | The range where two ways meet, when both leave it one: over on both, or with the same places left and the same place open. What only one of them asked is not known after. |
| `ends met` | 106 | How a range ends where two ways meet: as the one that says it, or as both when they say the same. Two that say it differently leave no range: what one of them owes the other does not. |
| `left met` | 114 | What is known of an item being left where two ways meet: what both say. |
| `OwnedParam` | 123 | By their places among its parameters: the items, the first number of the range and its end, the truth value that goes with it, and the block its values go into when it ends filled. |
| `SharedParam` | 127 | By their places among its parameters: the handle of a range on offer, its items, the truth value that goes with them and the block its values go into when it ends filled, of a function that holds no part of it; or the handle and the items, of one that holds a part. |
| `FnItems` | 130 | The items a function says it is given: the ranges it owns, and those on offer. |
| `no items` | 133 | Those of a function that is given none. |
| `items params` | 137 | The items a function says it is given. |
| `named items` | 141 | The items the function of a name is given in a program: none when it has no such function. |
| `shared param` | 147 | The range on offer one fact says the function is given, when all it is said by are parameters. |
| `owned param` | 158 | The range one fact says the function owns, when all it is said by are parameters. |
| `params at` | 166 | The numbers of the parameters some atoms are, when each is one. |
| `InOrder` | 170 | Two numbers a truth value says are in an order. |
| `RangeFacts` | 175 | What the statements before say, on this way: the items each function is given, and which functions leave the places of a block they are given as they were; the numbers beside others; the tests made; the first place that holds the count of a list; and the value each part was read from. |
| `range facts begun` | 184 | What is known where a function starts, given what is known of each function: nothing of its own numbers. |
| `spot of` | 188 | The number an atom is; none for one that is no number. |
| `facts learnt` | 197 | The facts learnt a statement that gives a value of type t. |
| `source noted` | 206 | The value a counted part is read from, which it lies in as long as the function holds no more of it; a word read is a copy. |
| `count noted` | 214 | The first place a count of a list is read into is its count: any read after it is that place. |
| `spot noted` | 220 | A place known to be a number, when one is known. |
| `pair noted` | 225 | A row of two numbers: a test, or one moved by the other. |
| `spot beside` | 233 | The number c past another, when that one is known. |
| `arm learnt` | 238 | The ranges in the arm taken when a truth value is x, and those on offer: a part of one was asked for, and is held or none is left. |
| `part learnt` | 246 | A range on offer once the answer whether a part was taken is x. |
| `test of` | 253 | The test a truth value was made by, when a statement before made it. |
| `PieceValue` | 259 | A function value that goes over the items `pcv_items` from the first number it is called with to the second, with the truth value that goes with them and how they end: only the row that offers a range may be given it. |
| `OfferStage` | 263 | How far a range on offer is: no part of it held nor asked for; one asked for, with the place of the answer; one given, with the places its two ends were read into so far; one held, which is the range held of its items; or none of its places left to begin. |
| `HandleIs` | 266 | How a handle stands on a way: its end is owed by the function, which offered the range; it was lent by who called; or its range has ended. |
| `HandleNow` | 269 | A handle, by its place, as it stands. |
| `OfferOwes` | 273 | What is owed of the items of a range on offer where the way ends: by the function that offered it, nothing past the end its handle owes (`rn_handles`); by one that is given it, that none of its places is left to begin, or that the part held is over. |
| `SharedNow` | 276 | A range on offer: its handle, its items with their truth value and how they end, how far it is, and what is owed. |
| `OfferAct` | 279 | What a statement does with a range on offer. |
| `AskedNow` | 282 | What a list was asked, with the place of the answer. |
| `RangesNow` | 286 | What a way holds: its ranges; the function values that go over items and were not offered; the ranges on offer; what a list was asked, as long as nothing after it read the list, which could give it one more holder; and each handle the function may name, with how it stands: that of a range it offered, of items or not, and one it was given. |
| `RangeFault` | 294 | What the walk refuses: an item taken, or a value put, that is not the next (`does`), with the range as it stands, if one is held; ways that meet and hold other ranges; a list whose items are gone over and which was not asked; a block for its values that is not made as the range asks; a list let go other than its items were gone over; a part given on that is no end of what is held or without its truth value or its block, with its two ends, or that is not held; a function that owns items given something else; a function value that goes over items given to what does not offer it; a range on offer asked for a part while one is held, ended before none is left, given back what is no end of its part, or given on otherwise than it stands (`does`); a place that a range holds read as a value; a way that ends and leaves a range, a function value over items, or a range on offer; a range ended by who did not offer it; a handle read once its range has ended, or put where it may outlive it; items no fact says the function owns. |
| `ItemDone` | 314 | What a statement does with a place of a range. |
| `RangesOut` | 317 | What the walk found: the faults, the last first; and what the ways that jump to each label hold there, met. |
| `faults put` | 320 | Faults put with those found before, the last first. |
| `at label` | 325 | What the ways that jump to a label hold where its code begins; none when no way does. |
| `jump met` | 329 | A jump to a label: what this way holds has to be what the ways before it held. |
| `ways alike` | 337 | Whether two ways hold as many ranges, and the same values, shares and handles. |
| `ways agreed` | 343 | What two ways hold where they meet, when they hold the same. |
| `handles left` | 351 | The handles whose range has not ended. |
| `handles met` | 355 | The handles where two ways meet that leave the same ones: those of the first, and those of the second that are over and that the first never had. |
| `walk refuses` | 359 | What a function is refused for, each thing once, by the faults the walk found in it. |
| `refused over` | 363 | What the rule a fault breaks is about. |

## `lib/middle/opt/rangeshape.ridgun` (142 lines)

The shape of a function over a range (16 R17): the places it takes, the parts it goes on with, and the work a place of it costs. What the places made of a round are named from: a site no place of it is under, and a place of it. Number j of the places so made. The names of the places made of a round, its counter their root. The two arms of the choice a counted round starts with: the counter, the number it stops at, the region whose places that number counts, when it is one; the statements before the choice, the arm it stops by and the one that goes on, read; the test, and the truth it stops on.

| Function or type | Line | What it does |
|---|---|---|
| `PlaceNames` | 18 | What the places made of a round are named from: a site no place of it is under, and a place of it. |
| `new place` | 21 | Number j of the places so made. |
| `names free` | 25 | The names of the places made of a round, its counter their root. |
| `RangeShape` | 30 | The two arms of the choice a counted round starts with: the counter, the number it stops at, the region whose places that number counts, when it is one; the statements before the choice, the arm it stops by and the one that goes on, read; the test, and the truth it stops on. |
| `range shape` | 42 | The shape of a round that goes on while its counter is under a number every round has: a test of the two, and one arm that calls the round. What comes before the test is done once more than there are places, so it is nothing but values. |
| `arm staying` | 59 | Of two arms the one that calls the round, with its truth and read, and the other; nothing when both do, or none. |
| `region counted` | 67 | The region of those made before the test whose places the number `end` counts: the count read of it (`places asked`), or the number of rows a region says it goes along. |
| `places asked` | 76 | The region a right side counts the places of. |
| `rows as many` | 82 | Whether a region says that the rows it goes along are as many as a. |
| `is counter` | 86 | Whether an atom is the counter of a round: a parameter that is a whole number, which each call the round makes of itself gives plus one. |
| `moves by one` | 92 | Whether each call the round makes of itself is last and gives the counter plus one, and every other parameter as it was. |
| `param by one` | 97 | — |
| `rhs held` | 102 | — |
| `PlaceWork` | 109 | The statements of a round before its choice and on the way on, without those that only work out what nothing after reads; the regions among them made of what every round has; and how the round ends. |
| `work read` | 111 | — |
| `line worked` | 120 | Walking back over a statement of the round: kept when it does more than work out a value, or when what is kept after it reads its place. |
| `region staying` | 126 | The region a statement makes of what every round has, with its place. |
| `steps read` | 132 | The work at a place as scalar steps and one loop on regions, for a loop along so many axes, when it is that, writes and ends in the round again. |
| `products inward` | 141 | For each count the product of those after it, the first first, and that of all: the statements and the next number of a place. |
| `count multiplied` | 145 | One count more, before those done: what they are multiplied to is the product after it. A product of one is no step. |

## `lib/middle/opt/slotting.ridgun` (135 lines)

What a function does with each function value it is given (16 R4): the slots of its parameters and the calls that fill them. How a variable is read: as the function of an application, as the argument of a slot (a parameter of a function, called or built as a value), or otherwise. For each function, by its number, whether each parameter is a slot that may be copied for. What the slots ask of the body of a function, read once for as long as the body stays as it is: how each parameter is read, and the slots it gives a variable that is none of its parameters. The slots with those of function k as it is made, when it is a copy for a value: those of the function it is a copy of, and in the place of the one given those of the function given, for the values that one took.

| Function or type | Line | What it does |
|---|---|---|
| `ParamUse` | 17 | How a variable is read: as the function of an application, as the argument of a slot (a parameter of a function, called or built as a value), or otherwise. |
| `Slots` | 20 | For each function, by its number, whether each parameter is a slot that may be copied for. |
| `FnUses` | 24 | What the slots ask of the body of a function, read once for as long as the body stays as it is: how each parameter is read, and the slots it gives a variable that is none of its parameters. |
| `slots born` | 28 | The slots with those of function k as it is made, when it is a copy for a value: those of the function it is a copy of, and in the place of the one given those of the function given, for the values that one took. |
| `born from` | 32 | The row of function k by its name m, when that is the name of a copy for a value. |
| `open row` | 41 | The slots known of the function named m; none when none are. |
| `given slot` | 45 | The slots a body gives a variable that is not among `own`, its parameters. |
| `slot open` | 50 | Whether parameter j of function k is a slot still. |
| `uses in` | 55 | What the slots ask of a body. A parameter read otherwise than a slot may be is no slot, whatever else reads it: one such use says it. |
| `uses kept` | 62 | The uses of one parameter; one that is no slot's use stands for all. |
| `slot gained` | 68 | Whether function k has a slot that it had not before. |
| `slot count` | 71 | How many parameters function k has slots told for. |
| `used place` | 74 | The place of a pair of place and use. |
| `use of pair` | 77 | The use of a pair of place and use. |
| `form uses` | 81 | How the operands of one form use each value: given on to a function by its place, applied, or only read. What is inside a join is not of it. |
| `rhs uses` | 94 | The places an operation reads, each with what it does with a function held there: applies it, hands it on, or something else. |
| `handed uses` | 105 | The variables of a list of arguments, each handed to its parameter of a function. |
| `read else` | 110 | The variables of a list of atoms, each read otherwise. |
| `read place` | 113 | — |

## `lib/middle/opt/proving.ridgun` (62 lines)

What a function knows, held against what its callers say (16 R19): each caller of a function that knows something says no less. A function that knows what its entry asked (16 R19) is called by functions that know the same (itself, its one-row copy), by any whose own facts say each condition of what the call gives, and by one other, its entry: a fact of the program, read from its calls, so that a pass calling a bounded round from a place that asked nothing is refused. `told`: the callers of every such function that say less (`callers otherwise`). Each function that knows what its entry asked with each function that calls it and says less, read once from the calls of the program and found by the name of the one called.

| Function or type | Line | What it does |
|---|---|---|
| `known callers` | 19 | A function that knows what its entry asked (16 R19) is called by functions that know the same (itself, its one-row copy), by any whose own facts say each condition of what the call gives, and by one other, its entry: a fact of the program, read from its calls, so that a pass calling a bounded round from a place that asked nothing is refused. `told`: the callers of every such function that say less (`callers otherwise`). |
| `callers otherwise` | 26 | Each function that knows what its entry asked with each function that calls it and says less, read once from the calls of the program and found by the name of the one called. |
| `caller otherwise` | 31 | One call more, noted when the function called knows what its entry asked and the one that calls it knows something else. |
| `names passed` | 38 | The names a statement or an end of a body names (`named here`), each with what it is given where it is called, and with nothing where only a value is made of it: who applies that value is not known. |
| `call passed` | 45 | The function of the program a call reaches, with the call; none for a routine of the runtime or a value applied. |
| `says less` | 52 | Whether function g, which names f, says less than f knows. A call by one that knows the same goes on in what both know; any other call says what the caller's own facts say of what it gives; and a value made of f says nothing of what f will be given, which is less only where f knows something. |
| `conditions left` | 59 | The conditions function f knows that the facts of who calls it do not say of what the call gives. |
| `handed said` | 63 | Whether the facts said hold what a call hands on: a condition that no place of the caller can state is held by none. |

## `lib/middle/opt/sparing.ridgun` (84 lines)

Which functions do nothing a program can see, and which leave a block they are given as it was (16 R29). The functions that do nothing a program can see, nor does any they reach, by the keys of their nodes: the most there are, in one walk of the graph of calls from those called up. A variant the run may choose in place of a function is one it reaches. Its time is that of the program and its calls. The quiet functions known so far, with those of a ring of calls when each is quiet and calls only such.

| Function or type | Line | What it does |
|---|---|---|
| `functions quiet` | 19 | The functions that do nothing a program can see, nor does any they reach, by the keys of their nodes: the most there are, in one walk of the graph of calls from those called up. A variant the run may choose in place of a function is one it reaches. Its time is that of the program and its calls. |
| `ring quiet` | 25 | The quiet functions known so far, with those of a ring of calls when each is quiet and calls only such. |
| `node quiet` | 33 | Whether a node of the graph of calls does nothing a program can see itself. The values of so many arguments never do: a function that applies one is not quiet, whatever values the program makes. |
| `body quiet` | 40 | Whether each statement of a body does nothing a program can see, what it names is in the program, and a function it has a row run is one it made itself, and so names: any other could do anything. |
| `value made here` | 47 | The place of a function value a statement makes. |
| `values run` | 53 | The function values a statement has a row run. |
| `spares places` | 60 | Whether a function leaves every place of a block it is given as it was and reads none, and gives nothing: it is quiet. Such a function readies the pages of a block before its values come. |
| `site quiet` | 66 | Whether a statement of a body does nothing a program can see. |
| `rhs quiet` | 76 | A statement that gives a value of type t, whose function, when it calls one, is asked of that function; the rows of a round cut in pieces; the arithmetic of its places, which gives a word and stops nothing; and a holder more or less of what it reads. |

## `lib/middle/opt/entering.ridgun` (45 lines)

How the functions of a program are come into (13 §4), as other stages ask it: those one call alone comes to, and the roots a call comes back to. It reads the graph of calls (middle/opt/callgraph) and changes nothing. By the number of each function, those of the functions it names. It says who names a function, and nothing of what one can reach: a value applied and a variant the run chooses are named by nobody. That is asked of `call edges`. The functions that know what their entry asked (16 R19, R21) and that only one call comes to, by an entry that does nothing else in the program: it knows nothing itself, names no other function and calls no value. Such an entry has no call under which its frame would hold the slots of the other for nothing. A last call of itself is a round of it, and no other call that comes to it. No row of functions is made one: one that knows is no entry.

| Function or type | Line | What it does |
|---|---|---|
| `call numbers` | 18 | By the number of each function, those of the functions it names. It says who names a function, and nothing of what one can reach: a value applied and a variant the run chooses are named by nobody. That is asked of `call edges`. |
| `asked alone` | 27 | The functions that know what their entry asked (16 R19, R21) and that only one call comes to, by an entry that does nothing else in the program: it knows nothing itself, names no other function and calls no value. Such an entry has no call under which its frame would hold the slots of the other for nothing. A last call of itself is a round of it, and no other call that comes to it. No row of functions is made one: one that knows is no entry. |
| `named times` | 41 | How many times a table says a function is named. |
| `turning roots` | 45 | The roots of a program that are among some names, or on a cycle of the graph of calls. |

## `lib/middle/opt/backward.ridgun` (314 lines)

One walk of M from the end of each path to its start, for every pass that asks what is read after a point (06, *One walk of M backwards*). The walk holds what is alive at each point: the numbers of the names, the numbers of the text and the set of each join. A pass gives it what is its own: what a statement or an end reads, what comes down to it, what it makes of each, and how many words a place has.   - What is alive at a point is one set (common/keyset), in which each name has the place in the text of its first read ahead: what two points share is met     once, and to join two ways, or to take one from another, costs what they differ in and not all that is alive (FR-COMP-047 point 11).   - Code of a join is written before the code that jumps to it. So a name is read by the code of a join around a point when its place is before the start of     the innermost rest the point stands in, and by that rest itself when it is not: one comparison.   - A point has what is known of its names with it, so it can be kept and asked later. ── What is alive at a point ── What a walk may ask of a place: whether it is read ahead, or whether something ahead holds it, to read it or to let it go. The numbers of the names met so far, given in turn, by what is asked of the place; and the name of each number. Those whose holders the frame notes have theirs before the walk, by the place of each there (`note key`): then the names of a run of places are a run of numbers.

| Function or type | Line | What it does |
|---|---|---|
| `AliveName` | 25 | What a walk may ask of a place: whether it is read ahead, or whether something ahead holds it, to read it or to let it go. |
| `NamesMet` | 29 | The numbers of the names met so far, given in turn, by what is asked of the place; and the name of each number. Those whose holders the frame notes have theirs before the walk, by the place of each there (`note key`): then the names of a run of places are a run of numbers. |
| `AliveAt` | 32 | A point: the names alive there, each with the place in the text of its first read ahead; their numbers; and where the innermost rest around the point starts. |
| `alive number` | 34 | — |
| `alive has` | 39 | — |
| `held has` | 42 | — |
| `joins read` | 46 | Whether the code of a join a path goes to from the point reads a place. |
| `name alive` | 49 | — |
| `under join` | 55 | Whether a point stands in the rest of some join: with none, no join reads anything ahead of it. |
| `alive words` | 59 | The words of the names alive at a point. |
| `note key` | 63 | The number of the name whose holder place k of the frame notes: above that of any other. |
| `note bit` | 66 | — |
| `LessRead` | 72 | What is read ahead of a point and not of another: the places, in their order, as the numbers follow the walk and nothing written may; of the names the frame notes, the runs of their places there, each the first and the last; the places held ahead and read by nothing; and a statement for each number of the set that is the number of no name, of which no code is made: the verifier of M says it, an internal error of the function it is in. |
| `read less` | 74 | — |
| `places sorted` | 84 | Some places in their order: the numbers of a set follow the walk. |
| `NumberRead` | 88 | A number of a set: the name it is of, or the statement that says that it is of none. |
| `read numbered` | 90 | — |
| `meant to read` | 95 | — |
| `meant to hold` | 99 | — |
| `meant by none` | 103 | — |
| `lost said` | 108 | A body after the statements that say what was lost. |
| `ReadBeside` | 113 | What is alive after a statement, and how many of its places name each place. |
| `read beside` | 116 | By what each place of the statement reads. |
| `atoms counted` | 119 | — |
| `atom counted` | 122 | — |
| `is beside` | 128 | Whether a place is read after the statement or at another place of it than the one that reads `own`. |
| `AliveRound` | 135 | What is alive before a statement or an end, and after it: after an end, what the code of the join it jumps to reads. |
| `JoinBack` | 138 | A join walked: its label and parameters; what was made of its code, and what is alive where that starts, its parameters among it; and what was made of its rest. |
| `WayBack` | 141 | A way of a choice walked: its test, none for the way of every other value; what was made of it; and what is alive where it starts. |
| `BackwardPass` | 146 | What comes down (`D`): how a statement changes it, and the test of a way of a choice on an atom. What each reads: a statement; and an end, or a choice itself. What is made (`V`), each by what comes down to it and what is alive there: of a statement and what was made after it; of the end of a path; of a join; of a choice. And the words of a place. |
| `told nothing` | 158 | What comes down of a pass that is told nothing on the way. |
| `asked nothing` | 161 | — |
| `no words` | 165 | A place that weighs nothing, for a pass that asks no words. |
| `atoms read` | 169 | The names of the places some atoms read. |
| `choice again` | 173 | A choice made again of its ways. |
| `tested way` | 176 | — |
| `other way` | 180 | — |
| `RestAround` | 186 | What stands around a point: where the innermost rest around it starts in the text, and what is alive before a jump to each join it may go to. |
| `BackState` | 189 | The number of the next statement in the text, the statements before the code of a join and that before its rest; of the next part of a set; and the names met. |
| `read backward` | 192 | What a pass makes of a body, and what is alive where the body starts. |
| `read noting` | 196 | The same of a body the frame notes some names of, each by its place there. |
| `body back` | 204 | A body: down its statements, and back from its end. |
| `run entered` | 211 | The statements that open a body, the last first, each with what comes down to it and its number; and what comes down to the statement that ends them. |
| `text passed` | 218 | — |
| `let back` | 221 | — |
| `places written` | 229 | Before a cell is written nothing of what is read of it after is there to be held. |
| `end back` | 234 | — |
| `jump alive` | 248 | A jump reads what the code of its join reads. The set of a join is put here before its rest is walked, and the jumps to it stand in that rest. One that stands anywhere else is a fault of M and not of the walk, and has one home: `verify m` (`jump fault`) says it with its function and its label on every build, before any code is made. |
| `path back` | 251 | — |
| `join back` | 258 | The code of a join, then its rest: a jump of the rest goes to it, and what is alive before the join is what is alive where the rest starts. |
| `way back` | 267 | — |
| `reads entered` | 278 | With what the statement at `at` reads: a name that is there from an earlier place stays as it is. |
| `read entered` | 281 | — |
| `place meant` | 287 | — |
| `name met` | 291 | — |
| `number kept` | 299 | — |
| `places ended` | 305 | Without the places a statement binds, whatever is asked of them. |
| `name ended` | 308 | — |

## `lib/middle/opt/calling.ridgun` (105 lines)

The calls opened once the walk of stage 8 has ended (16 R22 to R24): which functions are offered, those of a cycle and those a step wrote, when they are small; each call of one opened once, by the bodies as they stand; and each function one call reaches moved to that call. It ends: what a copy brings is not opened. The functions a call of which is opened, by their numbers. ── Which are offered ── The functions a call of which is offered to be opened once the walk has opened those of functions in no cycle (16 R22): those in a cycle whose body is small, by the same number; and those that were in one until closing parted them, the entries that ask once what each round asked (16 R19), as what a step makes after the opening is offered too (R24).

| Function or type | Line | What it does |
|---|---|---|
| `Offered` | 20 | The functions a call of which is opened, by their numbers. |
| `offered cycles` | 26 | The functions a call of which is offered to be opened once the walk has opened those of functions in no cycle (16 R22): those in a cycle whose body is small, by the same number; and those that were in one until closing parted them, the entries that ask once what each round asked (16 R19), as what a step makes after the opening is offered too (R24). |
| `offered entries` | 35 | The entries of rounds: each called itself while the walk went, so it was in a cycle. |
| `offered takers` | 39 | What the taking of lists wrote. |
| `offered made` | 43 | Those a step of this stage made after the walk, or left with less than they had, whose body is small (16 R24): `made` says which by the name. |
| `small apart` | 50 | Whether function k, f, is small, and its calls are as those of any other. |
| `calls offered` | 56 | Each call of the functions offered, but of a function to itself, opened by the body the function had before any was: so every call is opened once, a function grows by no more than the bodies it calls, and the order of the functions decides nothing. |
| `functions offering` | 62 | The functions that call one of those offered. |
| `calls offer` | 65 | — |
| `call moved` | 69 | Function k with each call of a function offered opened by the bodies of program p, and the calls that stay for the room of a level (R23), put in program q. |
| `staying put` | 75 | — |
| `staying still` | 84 | Of the calls told before of function g, those that still stand in it and are not told again: here only the calls of some functions are asked. |
| `calls standing` | 91 | The call of a function by name that a statement or an end of a body is, with the place of its value. |
| `callers joined` | 99 | Each function one call of the program reaches in the place of that call, whatever its size (16 R23), those lowest first: so what moves has already taken in what it calls alone. A function takes in all that is its own at once, so its room is measured before any of them. |

## `lib/middle/opt/cellwise.ridgun` (320 lines)

The cells of a function made parameters of the joins whose code needs what they hold (06, *Cells*): the first thing stage 8 does with a body as it was lowered. From the leaves, what is read of each cell after each point says which joins need it. A cell that few joins need goes into their parameters: what a way to a join wrote is given to it, beside a mark that says whether it was written where some way did not. A cell that more joins need than its writes pay for stays, and lies in the frame of the function. ── Which joins need which cells ── What the walk from the leaves finds: the number of the next part of a set; how many joins need each cell; the cells more need than may; what is read from the start of each join on; and what is wrong.

| Function or type | Line | What it does |
|---|---|---|
| `CellNeeds` | 23 | What the walk from the leaves finds: the number of the next part of a set; how many joins need each cell; the cells more need than may; what is read from the start of each join on; and what is wrong. |
| `needs of cells` | 25 | — |
| `needed from` | 32 | The cells read from the start of a body on, before they are written again. |
| `needed at` | 45 | What the join a jump goes to needs. Its code stands around the jump and was walked before it; a jump to one that was not is a fault, and never one that needs nothing. |
| `fault met` | 50 | — |
| `arm needing` | 53 | — |
| `need before` | 60 | What is needed before a statement, by what is needed after it, of the cells of the table: nothing of a cell before it is opened or written. |
| `need changed` | 72 | — |
| `join needing` | 78 | A join needs these cells: each is counted once more, and one that passes what it may is left, here and in the joins around. |
| `cell counted` | 83 | — |
| `cells given on` | 94 | Each function with its cells made parameters of joins, and how many of each stay, for `ridgunc steps` to say (01 A5). |
| `cells staying` | 100 | — |
| `function celled` | 106 | — |
| `cells housed` | 115 | The cells of a function each in its home: the parameters of the joins that need it, or the frame. |
| `lines left` | 129 | The cells that stay: where one of a line does, all of them, as one is asked for all. |
| `cells refused` | 138 | A function some cell of which is not as its rules say: its body says why, which the verifier of M gives as an internal error at the place of its declaration, and no code is made of it. |
| `cells among` | 144 | The table with the rows of the cells of which `asked` holds, and no other. |
| `framed from` | 152 | The cells of the table stay in the frame. The last read of one on a way takes what it holds out of it, and a write nothing reads is none. What a way that reads a cell no more does with what it holds is said where every holder is counted (middle/opt/counts). With each body, what it needs of the cells. |
| `arm framed` | 171 | — |
| `deed framed` | 177 | — |
| `deed ended` | 185 | A deed done to a cell nothing reads after it. |
| `CellNow` | 194 | What a way holds of a cell: a value; or, where some way to it wrote the cell and some did not, the mark that says which, the slot, and what fills it. A cell with no line here is not written on the way. |
| `CellTold` | 197 | A cell that a join takes, with whether every way to the join wrote it. |
| `CellsGiven` | 200 | The cells to give on, and what each join takes of them. A join with no line is one no way goes to. |
| `joins told` | 203 | What each join a way goes to takes: of the cells its code needs, those some way to it wrote. |
| `join told` | 207 | — |
| `cells told on` | 213 | Those of the set that some way wrote and that are to be given on: a cell with no row here is one that stays. |
| `given on` | 219 | A body with these cells gone, given what the way to it holds of each. A join no way goes to goes with them. |
| `params told` | 240 | — |
| `cell entered` | 249 | The mark that says whether a cell is filled is that of the first of its line. |
| `words told` | 258 | What a way gives a join of a cell, by what it holds of it. A join told that every way wrote a cell gets nothing from one that did not: the verifier of M refuses such a jump. |
| `mark given` | 267 | What fills a cell, after the mark where the cell is the one of its line that is asked. |
| `cell opening given` | 273 | The opening of a cell that is given on is gone; that of one that stays is left. |
| `deed given` | 280 | A deed done to a cell that is given on is what the way holds from there on; one done to a cell that stays is left. |
| `cell value` | 290 | — |
| `choice given` | 296 | The choice on whether cell k holds something: gone where the way says it, else made on its mark, and the way that holds it takes the slot, and that of each cell beside it. |
| `slot perhaps` | 310 | The slot of a cell that may hold nothing, with its number. |
| `arms held` | 316 | The way where the cell asked holds something, and the one where it holds nothing, as the lowering writes the choice. |

## `lib/middle/opt/closing.ridgun` (36 lines)

What the closing of a program reads and leaves (16 §2; compose, `closed forms`): which functions have no closed form yet, and each closed form in the place of the function it was made from. The functions with no closed form yet, by their numbers: what closing makes is closed by its name. Each closed form under the name of its function and in its place; what closing made beside it as it is. Of the calls that stay for the room, those of the open forms go with them, and those of a closed form are of the function whose place it takes; a function with no closed form keeps its own.

| Function or type | Line | What it does |
|---|---|---|
| `functions unclosed` | 14 | The functions with no closed form yet, by their numbers: what closing makes is closed by its name. |
| `forms placed` | 19 | Each closed form under the name of its function and in its place; what closing made beside it as it is. Of the calls that stay for the room, those of the open forms go with them, and those of a closed form are of the function whose place it takes; a function with no closed form keeps its own. |
| `staying placed` | 25 | — |
| `form placed` | 31 | — |

## `lib/middle/opt/depth.ridgun` (127 lines)

The room a level of a recursion takes (16 R23, FR-COMP-047 point 13): the most words of places alive at one point of a function, by one walk from the end of each path to its start, and what it would be with a call opened. It is not the frame, which the stages after this one make: it is the least a frame must hold, and it rises and falls with it. Opening a body never makes the stack deeper. In a function that calls itself and goes on after the call, a call is opened only where what is alive across it, with the most the body called holds, is no more than the function has alive somewhere already. So every opening is judged by itself, and all of them together leave the function with the room it had. A call of a function, by its name or through a function value: which of its operands is a word of its own once the call is opened, being alive nowhere past the call; and the words alive across it. The most words alive at any point of a body, and its calls. The room of a function: the most words alive at one point, and its calls, in the order `code calls` gives them.

| Function or type | Line | What it does |
|---|---|---|
| `CallAcross` | 23 | A call of a function, by its name or through a function value: which of its operands is a word of its own once the call is opened, being alive nowhere past the call; and the words alive across it. |
| `BodySeen` | 26 | The most words alive at any point of a body, and its calls. |
| `Room` | 29 | The room of a function: the most words alive at one point, and its calls, in the order `code calls` gives them. |
| `room taken` | 31 | — |
| `room inside` | 37 | The words of the room of a function opened at a call, less those of the parameters whose operand has a place already. |
| `place words` | 44 | The places of a function that have not one word: a group of lanes has those its bytes fill, a value that says nothing has none. |
| `words put` | 49 | — |
| `type words` | 54 | — |
| `words at` | 62 | — |
| `body seen` | 67 | A value made is held where it is made, read or not; so are the parameters of a join where its code begins. The words alive at a point are the weight of its set. |
| `let seen` | 77 | — |
| `held beside` | 85 | The words alive at a point with some places bound there held too, read or not. |
| `path seen` | 88 | — |
| `join seen` | 95 | — |
| `choice seen` | 102 | — |
| `call across` | 108 | The call a statement makes, by what is alive after it, and the words of that but the value it gives. |
| `call kept` | 114 | A call that may be opened, now or once the function value it goes through is known. |
| `operands own` | 120 | Of each operand, whether it is a place that nothing reads past the call and that is not given before it in the call too. |
| `operand own` | 123 | — |

## `lib/middle/opt/forways.ridgun` (485 lines)

`written for ways` (16 R27; FR-COMP-047 point 17): the code of a join is written for each way only where that pays and fits. A `||` line that some ways to a join computed and others did not reaches it with a mark (06, *A join is written once*), which stage 8 made a number (`joins parted`), and a use asks it. In a copy of the join for the ways that bring one set of marks nothing is asked: each is known, and the choice on it is its arm. The mark is the code, the copies an optimisation of it, under three rules, counted before any copy is written:   1. on the cheapest path that asks a mark, the marks cost more than `asking share` of its work: their tests, and the words that hand them on; work the      build does not know counts as large;   2. every copy of the function, with the code that repeats around it, is within the cache of instructions of the target;   3. in code a run repeats the first rule is not asked; the second always is. A join every way to which brings the same marks has one copy, which costs nothing, so no rule is asked of it. What the copies of a program are decided with: how many statements its target keeps at hand; and, by the number of each function a run repeats, how many run with it when it is called, no more than one over that.

| Function or type | Line | What it does |
|---|---|---|
| `CopyRoom` | 30 | What the copies of a program are decided with: how many statements its target keeps at hand; and, by the number of each function a run repeats, how many run with it when it is called, no more than one over that. |
| `PathCost` | 33 | A way through a code to its end: the steps of it, and how many of them are there for the marks alone: the tests of them, and the words that hand them on. |
| `CodeWeight` | 37 | A code: how many statements it has; the cheapest way through it, and the cheapest that asks a mark, none where every such way does work the build does not know; and whether it asks a mark at all. |
| `WeighedIn` | 40 | What a code is weighed with: the program, and the parameters of each join that takes a mark. |
| `MarksKnown` | 43 | What is known of the marks where the code stands: the number of each, by its place. |
| `CopyView` | 47 | A function as its copies are decided: the marks each join takes, by their numbers among its parameters; the weight of the code of each; the cheapest way to each; how many statements more may be written; and whether a run repeats it. |
| `KeptOnce` | 55 | Why the code of a join is written once: for each way it would spare less than its share, or be past what the target keeps at hand. |
| `CopyCount` | 59 | Where the count of the copies stands: the statements they add; the joins of which no copy is written, each with why; and what the ways met so far bring to each join of each of its marks, in their order: the number of one that is known. |
| `WaysWritten` | 62 | The functions with a join written for its ways, by their numbers; and, by the name of each function some joins of which are not for want of room, how many. |
| `asking share` | 65 | Of 100 steps, how many a path may spend on its marks before it pays to write its joins for each way: the owner's figure (FR-COMP-047 point 17). |
| `copy room` | 71 | What the copies of a program are decided with; nothing for a program no join of which takes a mark, which is then what it was. |
| `written for ways` | 85 | The functions of a program with the code of their joins written for each way, where that pays and fits, and what is not for want of room, in the order of the program. |
| `ways noted` | 91 | One function more, by its number: its code when a join of it is written for each way, and how many of its joins are not for want of room. |
| `code for ways` | 103 | The code of a function with the joins that are not refused written for each way; nothing when there is none. |
| `ways of fn` | 112 | What a function is with its joins written for their ways; nothing when it stays as it was. |
| `ways kept` | 116 | The program with the functions some joins of which are written once for want of room, for `ridgunc steps` to say (01 A5). |
| `is mark` | 121 | The number a mark is, among the places of M: whether the cell of a line holds something (06, *Cells*), given to a join or asked. |
| `of cell` | 129 | Whether a parameter is given what a cell holds. |
| `marks taken` | 137 | The marks each join of a function takes; a join that takes none has no line. |
| `params marked` | 141 | The parameters of each join that takes a mark. |
| `params with mark` | 144 | — |
| `marks of join` | 151 | — |
| `view of copies` | 157 | — |
| `comes back` | 168 | Whether a run that is at a node of a ring can come back to it. |
| `nodes of values` | 174 | The functions made into values: what one is given to may call it any number of times. |
| `ring around` | 179 | The table with the statements that run with each function of a ring: its own, the others of the ring, and those of what they call, which are in the table before. A code two of them call counts twice, and no more is counted than says that it does not fit; so the count is one walk of the graph. |
| `node size` | 187 | — |
| `repeated noted` | 193 | One node more a run repeats, with what runs beside: each function of it by its number. |
| `code weighed` | 200 | A code weighed from its end, with the weight of the code of each join, those it may jump to given. |
| `arm weighed` | 217 | — |
| `weight on` | 223 | A code after a statement of so many steps, none when they are not known. |
| `path on` | 228 | — |
| `choice weighed` | 234 | A choice among codes: one step, which asks a mark when it is made on one. |
| `mark asked of` | 243 | — |
| `jump weighed` | 247 | — |
| `jump cost` | 253 | A jump is one step, and one for each word it gives. |
| `mark words` | 259 | Of the words given for these parameters, those that are there for a mark: the mark, and what stands in the place of a value that was not computed. |
| `given for mark` | 262 | — |
| `cheapest` | 266 | — |
| `cheaper` | 271 | — |
| `rhs steps` | 277 | The steps of a right side (`rhs work`), and of a value made: one, and one for each of its parts. |
| `steps ahead` | 284 | The cheapest way to each join, for the code that starts after this one: a join comes after the code that jumps to it. A join no such way reaches has no line: each does work the build does not know. |
| `way after` | 302 | — |
| `copies pay` | 306 | Whether it pays to write the code of a join for each way: it asks a mark, and a run repeats it, or on the cheapest path that asks the marks cost more than their share. |
| `copies counted` | 317 | The copies of a code counted, where these marks are known: each join after the code that jumps to it, so the ways to it are met when it is decided. A code inside a copy is counted in each, and a join refused in one is written once in all. No more is walked than fits. |
| `join counted` | 333 | — |
| `kept once` | 344 | Why a join these sets of marks reach is written once, when it is: it was refused where its code was met before, or its copies spare too little, or these statements more do not fit. One set that says a mark has one copy, which takes no room. |
| `without label` | 352 | — |
| `way added` | 355 | — |
| `way order` | 360 | — |
| `ways of joins` | 364 | The sets of marks the ways to a join bring, each once, in their order. |
| `marks brought` | 370 | What a jump brings of each mark of its join. |
| `number known` | 376 | — |
| `marks added` | 385 | What is known in the code of a copy: of each mark of its join, the number its ways bring. |
| `mark added` | 388 | — |
| `arm of way` | 394 | The arm a choice on a mark goes to, when the mark is known. |
| `arms told` | 403 | The arms of a choice, each with what is known there: in the arm of a number a mark is that number, and in the arm of every other, when one is tested, the other of the two a mark may be, as an optional has two constructors. |
| `number tested` | 410 | — |
| `mark told` | 415 | What is known where a value is one of these numbers: a mark, when there is one alone. |
| `CopyPlan` | 422 | The joins of a function written for their ways, but those refused. |
| `copies written` | 425 | A code where these marks are known, with its joins written, and what the ways in it bring to the joins outside it. |
| `marks copied` | 452 | The marks of a join whose code is written for its ways; nothing for any other join. |
| `JoinCopied` | 457 | — |
| `copy of join` | 460 | The copy of a join for the ways that bring these marks, before the code that jumps to it. |
| `arm written` | 466 | — |
| `marks left out` | 472 | The parameters of a join, or the atoms of a jump to it, without those of the marks that are known. |
| `mark gone` | 477 | — |
| `marks put` | 483 | A statement with the marks it reads as the numbers known. |

## `lib/middle/opt/narrowing.ridgun` (235 lines)

A parameter of which a function reads one part is that part (16 R25). A function given a whole value for one part of it keeps the whole alive to its last read, and its caller cannot let it go before. Here the callers read the part and give it, so `own`, which comes after, lets the whole go at its last use in the caller. It is asked of the functions reached only by a call that names them, and of the parts every value of the type has and nothing changes while it lives: such a read says the same before the call as in the function called. One walk over the components of the graph of calls, callees first: a function is judged when those it calls take what they will take, so one that only handed the whole on reads one part of it too. Inside a component it goes on until no parameter becomes a part. The one part a function reads of what it is given at a place: which part, by what shape, and the type it is held as. How far the walk is: the program; what became of the parameters of each function, by their places among them, a table for each time some did, the first time first; and the functions whose code changed. The program with each such parameter given as its part, and the functions whose code is another.

| Function or type | Line | What it does |
|---|---|---|
| `PartRead` | 24 | The one part a function reads of what it is given at a place: which part, by what shape, and the type it is held as. |
| `Narrowed` | 28 | How far the walk is: the program; what became of the parameters of each function, by their places among them, a table for each time some did, the first time first; and the functions whose code changed. |
| `narrowed program` | 32 | The program with each such parameter given as its part, and the functions whose code is another. `fixed` are the functions something else than such a call reaches, and `rows` what each names. |
| `calls of row` | 38 | — |
| `part narrowed` | 43 | The functions of a component: each with what it gives to those judged already, then judged, until none of their parameters becomes a part. It ends: each time a parameter is a part of what it was, and the parts of a type a function is written with are finite in number. |
| `members judged` | 48 | — |
| `parts found` | 59 | The parameters of function k that become a part each, by their places among them; nothing when there is none, or when something else than a call that names it reaches the function. |
| `parts alone` | 69 | Of a function, each parameter it uses only to read one and the same part, or to give on as that same parameter in a call of itself. |
| `place of param` | 75 | — |
| `PlaceUse` | 79 | What a function does with a parameter: it reads this part of it, or does something else with it. |
| `part of use` | 81 | — |
| `use noted` | 85 | — |
| `uses here` | 92 | The uses a statement of function m makes of its parameters, whose places among them are given. |
| `uses given` | 100 | The uses of a call: the parameter j of the function given on as its parameter j is none. |
| `stands same` | 107 | — |
| `wholes used` | 112 | — |
| `atom places` | 115 | — |
| `of parameters` | 118 | — |
| `lies always` | 123 | Whether every value a place of the type holds has the parts of this shape: a value of the one constructor of its type, or a tuple. The parts of any other are there only after a test, or are no part that lies in the value. |
| `member written` | 130 | Function k with its own parameters as the table of its parts says, and each call of a function of the table given them. |
| `touched` | 142 | — |
| `function tabled` | 148 | Whether a table has the function of a name. |
| `parameters taken` | 154 | A function with each of these parameters the part, and each read of the part the parameter. |
| `parameter taken` | 160 | — |
| `place read` | 165 | — |
| `reads moved` | 168 | — |
| `GivenParts` | 174 | What the walk of a body reads: the program, the parts each function takes, and the function the body is of. |
| `PartsGiven` | 177 | A call with what stands before it, and the number of the next that has reads. |
| `calls narrowed` | 180 | A body with the parts each call gives read before it; `n` numbers the calls, so each read has a place of its own. |
| `case read` | 201 | — |
| `other read` | 206 | — |
| `call given` | 213 | A call given the parts its function takes, one table after the other. |
| `parts asked` | 216 | — |
| `table given` | 225 | The call with one table more: each operand whose parameter became a part is that part, read before the call, but for the parameter itself given on by the function to itself, which is the part. |
| `operand given` | 231 | — |

## `lib/middle/opt/rowgroups.ridgun` (54 lines)

The rows a map goes along read as groups of lanes (16 R18, 16 §2): a step that closes a function. A function that reads rows of a region a map goes along, each read as the lanes of that row, as the lowering reads a row by its index (`row read`); none when it reads none. So the walk of a map along rows is the round over them a program writes itself, and what holds for one holds for the other (16 R18). It is no identity: a round whose step is a loop on the row is one loop, which reads the table where it lies (`range as loop`), and a round that reads groups is no loop ever after; so it is a step that closes a function (`groups in`, 16 §2). A function with the rows it works on read as groups and the identities applied again; as it was where it has none.

| Function or type | Line | What it does |
|---|---|---|
| `rows taken` | 21 | A function that reads rows of a region a map goes along, each read as the lanes of that row, as the lowering reads a row by its index (`row read`); none when it reads none. So the walk of a map along rows is the round over them a program writes itself, and what holds for one holds for the other (16 R18). It is no identity: a round whose step is a loop on the row is one loop, which reads the table where it lies (`range as loop`), and a round that reads groups is no loop ever after; so it is a step that closes a function (`groups in`, 16 §2). |
| `groups in` | 28 | A function with the rows it works on read as groups and the identities applied again; as it was where it has none. |
| `row read there` | 34 | Whether a statement reads a row of a region of the table `made` that says where its rows lie. |
| `row taken` | 40 | A body with each such row read as lanes, and the tensor the statement gave made of them. |
| `run put` | 52 | Statements before a body, in their order. |

## `lib/middle/opt/settling.ridgun` (52 lines)

A function settled (16 R6, 01 A4): the table of its statements made once, each rule applied to what is due until nothing is, and its body written once. Three kinds of rule change the table, and each puts due what it touched: the identities of a statement and the opening of a call, asked of each statement due, in the order of their numbers; and what a join is asked, a parameter of it taken apart or a jump to it sent on, when no statement is due. When nothing is due the choices whose ways are one code are that code, asked once. It ends, as each of its rules does (identities, opening, parted): so it costs the statements, and what each change touches. A function by the identities and its joins alone, no call opened. A function with its calls opened too, and those that stay for the room of a recursion.

| Function or type | Line | What it does |
|---|---|---|
| `simplified program` | 22 | — |
| `simplify function` | 26 | A function by the identities and its joins alone, no call opened. |
| `function settled` | 30 | A function with its calls opened too, and those that stay for the room of a recursion. |
| `table settled` | 35 | — |
| `fn of table` | 38 | — |
| `due settled` | 42 | The first statement due by its rules, else the first join asked, until none is. |
| `stmt ruled` | 48 | — |

## `lib/middle/opt/statements.ridgun` (1026 lines)

The table of the statements of one function (01 A4), which the step that settles it works on: each statement by its number, with what stands before it, what follows it and its arms by the same numbers; and with it who reads each place and who jumps to each label, so that a change says at once what it touched (`stl_due`). It is made once from the body (`code put`), the rules of the step change it until nothing is due, and the body is written once from it (`code written`). M is a tree and keeps one form: no other step sees the table. The numbers go up in the order the code runs: what jumps to a join before the code of the join. What is put later before a statement says of which (`stl_from`: by the first number put, the last one and that statement), so the order holds for it too (`runs before`). Each change costs what it touches: the readers of the place, the jumps to the label. A fact a choice tells is known in its arms and in those under them, each with one map that shares the map of the arm around it; one learnt later costs the arms under it. What a statement does. The numbers are of statements: what follows it, the first of the code of a join, the first of each arm (`Begins`, which stands for no statement: what follows it is).

| Function or type | Line | What it does |
|---|---|---|
| `Does` | 28 | What a statement does. The numbers are of statements: what follows it, the first of the code of a join, the first of each arm (`Begins`, which stands for no statement: what follows it is). |
| `Stmt` | 35 | A statement: the arm it lies in, the number of what stands before it (for the first of an arm, the statement the arm is of; nothing before the first of the function), and what it does. |
| `ArmTells` | 38 | What a choice tells of a value in an arm: its constructor; in the arm of every other value, those it is none of; or the truth value it is. |
| `Arm` | 43 | An arm: a stretch of statements every path to which knows the same. The code of a join and what follows a call are arms too, that tell nothing of their own: a call opened makes what follows it the code of a join. The arm around it, none for that of the whole function; what its choice tells and which arm of which choice it is; all that is known in it; the arm it is of every choice it lies in; and the arms right under it. |
| `OpenEnv` | 56 | What the walk of one function reads of the others: those whose calls may be opened, told when the part of the graph each lies in was settled (walks); the set of features the function is written for, if it is a version; whether closing made it; whether it calls itself, alone or through others, and goes on after such a call; the functions it may come back from that go on after such a call (none in the walk, which opens no function of a cycle); and whether a call that comes with a body opened is opened too. So a call asks one search, however large the function called. |
| `LevelRoom` | 60 | The room of the function as it was when the table was made (16 R23): the most words alive at one point, and each call by the number of its statement. One that came with a body opened at another call has alive across it what that one had and what it has in the body. |
| `Bound` | 63 | What binds a place: the statement, and of a parameter of a join its number among them. |
| `Settling` | 67 | The table, by the number of a statement, a place, a label or the number of an arm; the parameters of a join by their numbers; the jumps to it, each with what it gives by the number of the parameter, and the places each gives, with the numbers it gives them at; and what is due: the statements, taken in their order; the joins a parameter of which may be taken apart, asked when no statement is due. |
| `ItemsSeen` | 98 | The items of a list in view, in order: those written, or those of one list and then those of another. A list joined to another holds the two as they stand, so a chain of n joins is n nodes; its items are written in a row once, where the list made is read by something else than a join. |
| `table made` | 102 | The table of a function, with every statement due. `env` says which calls may be opened; none where none may. |
| `level measured` | 112 | The table with the room of its function, when that goes on after a call of itself or may come back from one that does; no other asks for it, as there the two rooms are one above the other already. |
| `calls measured` | 121 | The room with the calls of a body put from statement `first` on, `more` words being alive across all of it. The walk that measures them meets them in the order the body was put in: what follows a join before the code of it, the arms of a choice as they stand. |
| `call deeper` | 126 | — |
| `may open later` | 130 | Whether a statement is a call that may be opened, now or once the function value it goes through is known (`call kept`). |
| `code put` | 137 | A body put in the table in an arm, after statement `at`, whose next is the next number: each statement as it comes, the code of a join after what jumps to it. |
| `arm after` | 159 | The arm what follows a statement lies in: one of its own after a call, which may be opened. |
| `case put` | 165 | An arm of choice n, with what it tells. |
| `rest put` | 170 | — |
| `arm put` | 178 | A code put as an arm of statement n; the number it begins at. |
| `arm made` | 186 | A new arm in another, with what it tells. |
| `arms telling` | 195 | What the tests of a choice on an atom tell in their arms, and in the arm of every other value: of one truth value asked, the other. |
| `test told` | 198 | — |
| `rest told` | 203 | — |
| `truth told` | 211 | A truth value is read in place of x only where x is held as one. |
| `arm known` | 217 | An arm with all that is known in it: what the arm around knows, and what it tells itself. |
| `fact added` | 226 | What a choice tells of a value with what is known of it: a value that is none of some, and then none of others, is none of all. |
| `arms known` | 233 | Some arms known again, and all those under them. |
| `arm tells` | 243 | An arm that tells another thing than before: it and those under it know it, and the statements there that read the value are due. |
| `knowers due` | 251 | The statements that read a value, due where something is known of it. |
| `fact at` | 257 | What is known of a value at a statement by the choices around it. |
| `arm of` | 262 | — |
| `way at` | 268 | Which arm of choice c a statement lies in, by the number it begins at. |
| `arm moved` | 274 | Arm k, now in another: it knows what that one does, and what is new to it makes the readers of it due. |
| `arm around` | 281 | — |
| `arm changed` | 284 | — |
| `under added` | 288 | Arm k right under arm o. |
| `arm unhung` | 292 | Arm k no more under the one around it. |
| `told between` | 296 | The values the arms from `at` out to one of `ends`, or to that of the whole function, tell something of. |
| `stmt at` | 307 | — |
| `does atoms` | 310 | — |
| `does read` | 318 | The places a statement reads, once each. |
| `places once` | 321 | — |
| `does change` | 325 | The places a statement may change or share: each it names otherwise than to read the elements, the lanes or the shape of a tensor, or to count it. |
| `asks apart` | 332 | The places a statement asks whether they lie apart. |
| `does give` | 338 | The places whose block a statement gives on. |
| `does take` | 346 | The places a statement takes whole: each it reads otherwise than to read a part of it, to choose by its constructor, to give it to a parameter of a join that nothing takes whole, or to take a slot whose value nothing takes whole. |
| `takes whole` | 355 | Whether a statement takes one place whole, asked of that place alone: of what a jump gives, by the numbers it gives it at. |
| `given on at` | 361 | The parameters statement n gives a place to, when it is a jump, or the place it takes from it, when that is a slot. |
| `numbers given` | 368 | The numbers at which jump j gives a place, the first first. |
| `ctor tested` | 373 | — |
| `PartHow` | 378 | How a part is read of a value: as part of its shape, or, of a real in a number block, as its 64 bits, held as said. |
| `WhichPart` | 381 | A part a statement reads of a value a jump may give in its parts: the value, how the part is read and its number. |
| `jumped part` | 383 | — |
| `taken by jump` | 390 | The shapes a value built in view has: the parts of a constructor, of a tuple. |
| `params met` | 396 | The parameters of the join at a label. |
| `param met` | 401 | — |
| `join of label` | 405 | The join at a label: its number and its parameters. |
| `param of` | 413 | The parameter of a join a place is: the join and its number there. |
| `bound at` | 421 | The statement that binds a place. |
| `taken whole` | 426 | — |
| `is read` | 429 | — |
| `numbers under` | 434 | By place or by label, a set of statements; a key with none is not there. |
| `numbers in` | 437 | — |
| `jumps to` | 440 | — |
| `noted under` | 443 | — |
| `gone under` | 446 | — |
| `stmt put` | 454 | A statement put at its number, which is due with it. |
| `binds noted` | 460 | What a statement binds: a place with how it is held, a join with its parameters. |
| `held put` | 469 | — |
| `binds gone` | 473 | What a statement bound, no more: a parameter taken out of a join is one of none. |
| `bound gone` | 479 | — |
| `reads noted` | 482 | — |
| `jump noted` | 490 | — |
| `jump numbered` | 500 | One number more at which jump j gives a place, before those there. |
| `whole noted` | 504 | Statement n takes q whole. The first that does so of a parameter of a join tells those that give it a value: they take whole what they give. |
| `whole gone` | 512 | Statement n takes q whole no more. The last that did so of a parameter of a join tells those that give it a value, each of which is asked again. |
| `whole asked` | 519 | — |
| `givers of` | 525 | The jumps that give parameter q of a join a place, each with the place; the slot q was taken from, with the statement that took it. |
| `slot taken` | 532 | The slot a place was taken from, with the number of that statement. |
| `jump gives` | 540 | What jump j gives parameter i of its join, found by the number: a join of k parameters is asked of each of them. |
| `reads gone` | 550 | What a statement read, no more. A place read by nobody then, or by one alone, makes what binds it due, and that one: a value nobody reads is not made, a list one join alone reads is put in it. A block it gave on may lie apart from another now. |
| `unchanged due` | 563 | A value no statement changes any more may be read as what it was made of. |
| `left due` | 568 | — |
| `jump gone` | 576 | — |
| `due put` | 588 | — |
| `due all` | 591 | — |
| `join due` | 594 | — |
| `param due` | 600 | The join of a parameter, asked whether it is taken apart when no statement is due. |
| `readers due` | 606 | What reads a value is due when what makes it is another. |
| `stmt changed` | 613 | Statement n does another thing: what it read and what reads it are told. One that does what it did is as it was. |
| `first due` | 621 | The statement an arm is of is due when the first of the arm is another: a join whose code is one last statement is that statement where it is jumped to. |
| `next of` | 629 | What follows a statement. |
| `with next` | 634 | — |
| `stmts linked` | 642 | Statement b stands after statement a. |
| `stmt gone` | 649 | A statement no more in the table: what it read and what it bound with it. |
| `stmt out` | 660 | A statement taken out from between the one before it and the one after. |
| `stmt before` | 668 | A statement put before statement n: its number, and what it does, given what follows it. |
| `put inside` | 677 | The statements numbered from a to b run before statement `at`, though their numbers are after it. |
| `code in place` | 681 | A body put in the place of statement n, a last one: it follows what stood before n, and each place and label it binds is new, to the body and to the table. |
| `naming met` | 689 | A naming that has met those of the names a body binds that the table has. |
| `body in place` | 696 | The same of a body whose names are new already. |
| `run before` | 706 | Statements put before n, in their order. |
| `bind before` | 709 | — |
| `code gone` | 715 | A code no path reaches: its statements gone, those of the codes in it too. |
| `stmts gone` | 720 | — |
| `stmts under` | 728 | The statements that follow one, on every way. |
| `code spliced` | 736 | The code that begins at b in the place of statement n, a last one or a choice: it follows what stood before n, in the arm of n, and knows what is known there. |
| `atom stands` | 745 | Atom a read in place of q by every statement that reads it, and those due; what bound it, due. |
| `due bound` | 752 | The statement that binds a place, due. |
| `reader mapped` | 755 | — |
| `does mapped` | 760 | — |
| `atom now` | 768 | The atom that stands for an atom now: what is noted beside the table may name a place that another took the place of since. |
| `held alike` | 776 | Whether an atom is held as type t asks, so that it may be read in place of a value of that type. |
| `made at` | 780 | What a place was made by, when a statement makes it. |
| `made of` | 787 | — |
| `slot held` | 793 | Whether an atom is a slot, which may be empty. |
| `taken by stmt` | 797 | What a statement takes of a slot. |
| `arm straight` | 803 | Whether no choice lies between statement m and arm `around` it: what is told at the start of that arm is all that says m runs. |
| `arms straight` | 806 | — |
| `unchosen out` | 813 | The arm around one that is of no choice still there. |
| `is chosen` | 819 | Whether an arm is one of a choice that is still there. |
| `atom filled` | 823 | An atom as a value read at statement n: what a slot holds is taken before it. |
| `jump given` | 831 | Jump j as one to the join at l that gives xs: a slot given to a parameter that is none is taken before it. |
| `param fitted` | 836 | — |
| `place fresh` | 844 | A name for a place about to be bound, held as t: its own, else one of a new site. |
| `places fresh` | 849 | — |
| `next fresh` | 854 | — |
| `label fresh` | 859 | — |
| `rhs put` | 865 | — |
| `jump replaced` | 871 | Jump j, which gives values for parameters ps, as the last statement b that reads those. |
| `last put` | 879 | A last statement in the place of statement j: a slot it names where a value is read is taken before it. |
| `value given` | 888 | What is read in place of a parameter where a jump gave it: what the jump gives, or a new place bound to it when it is not held as the parameter asks. |
| `atoms given at` | 895 | — |
| `last of code` | 902 | The one statement a code is, when it gives a value back, goes on to another join or stops the run. What it takes of a slot before that is read there as the slot: where the statement is put, it is taken again (`last put`). |
| `last from` | 905 | — |
| `came at` | 914 | The statement a place gets its value at: the first of the code of its join for a parameter of one, and the start for one of the function. |
| `case chosen` | 923 | The arm a choice on atom a takes at statement n: the first whose test it passes, else the rest; none when a test before that one is not answered there. |
| `test answer` | 932 | What a test answers for an atom, by its constructor when it is in view, or by what it is when it is a literal. |
| `ctor in view` | 939 | The constructor of a value at statement n: the one it is made by, or the one a choice around found. |
| `other answer` | 948 | What a test answers for a value of which a choice around told what it is not. |
| `literal answer` | 954 | What a test answers for a literal; none for a test of what a literal is not. |
| `kind of literal` | 963 | The kind of member a literal is; none for one that is a member of no union. |
| `literal member` | 973 | Whether a literal of kind g is of a kind, or of one of several. |
| `ctor answer` | 982 | What a test answers for a value of constructor s; none for a test that says nothing of it. |
| `kind answer` | 989 | Whether a value of constructor s is of a kind: only of one that names it. |
| `runs before` | 1000 | Whether statement a runs before statement b on every path that has both. What was put before a statement runs before it, and in the order it was put. |
| `line of` | 1004 | A statement by the ones it was put before, the first of them first, and itself. |
| `lines before` | 1009 | — |
| `code written` | 1017 | — |

## `lib/middle/opt/unmaking.ridgun` (622 lines)

A value the rounds of a function make only to take it apart is not made (16 R6, FR-COMP-047 point 5). A parameter of a join that is only taken apart leaves it (parted); a parameter of a function cannot, as a call gives a value at each place and never an empty one. So a function that is given a value built in view, by itself or by another of its cycle, at a parameter it only takes apart, gets a copy for what that value is made as: in it the choices on the parameter are answered, and the parts its code reads are parameters, in place of the value. Every call that gives such a value goes to the copy; one that gives a value not built in view calls the function as it is, which takes it apart and goes on in the copies. A parameter is only taken apart when each use of it is a choice by constructor, a read of a part that cannot change, or the call of a function of its cycle at a parameter that is such a one too: the greatest set, found by taking out until nothing leaves it. What a copy is given for a parameter is every part any function it reaches by such calls reads. The copies are found before any is put in the program: those the calls of the cycle ask, then those the calls of these copies do, a value given on being known in them. There is one for each set of parameters, what each is made as and the parts taken of it, which is what its name says, so they end; and one the program has already is not made again. All the copies of a function are at most twice its size, and none of a function that goes on after a call that comes back holds more words at one point than it does (16 R23): each function that would pass either has the parameter whose copies bring most left whole, with those that give it one, and the cycle is asked again; `ridgunc steps` says it. What it costs (FR-COMP-047 point 11), n the statements of a cycle with its calls: which parameters are only taken apart, and what is read of each, are found once, by a walk of who gives each on and one of the components of that graph, n log n. Each time parameters are left whole the copies are walked again from the calls of the cycle, so only those asked now are counted; what such a walk costs is a look for each copy, not its code: the code of a copy, and what its calls ask, stand until a parameter of its function or of one it calls is left whole. A join whose code is one call in the last place that gives a parameter of it to such a function is that call at each jump to it: there the value may be in view.

| Function or type | Line | What it does |
|---|---|---|
| `PartAsked` | 36 | A part read of a value: its number and the type it is read at. |
| `ApartParam` | 39 | A parameter only taken apart: the parts read of it, by what the value is made as (`made key`), and the parameters it is given on to, each by the number of its function and its place there. |
| `ApartParams` | 42 | Those of some functions, by the number of the function and the place of the parameter. |
| `GivenBy` | 45 | The parameters that give each on, by the numbers of both. |
| `ApartUse` | 48 | What a function does with a parameter where it names it. |
| `SeenMade` | 51 | A value known to be made as this: the atoms it was built with, where it was built in view; the places of its parts, where a copy is given them. |
| `UnmakingOf` | 54 | What a walk of a body reads: the program, the parameters taken apart, the parameters whose value a copy knows, and which copies a call may go to. |
| `InView` | 57 | What is in view at a statement: the values known, and the joins that are one last call, each with its parameters. |
| `AskedCopies` | 60 | What the walk carries: the next number free for a place, and the copies its calls ask. |
| `CopyWanted` | 61 | — |
| `CopyMade` | 64 | A copy made: its size, what it holds more than its function at one point where that may not be, and the copies its calls ask. |
| `CopiesOf` | 69 | What is said once of a function that is copied, and its copies: the first number free for a place of a copy; the most statements they may have together; the most words one may hold at one point, where the function goes on after a call that comes back; the copies, by the keys of their names; the statements they have, with those of the copies the program had; and whether they are past what they may be, after which no other is made. |
| `CopiesFound` | 72 | What one walk from the calls of a cycle has found: the copies, by the function each is of; those still to be looked at; and the functions whose copies went past what they may be, with what they are past. |
| `CycleAsked` | 76 | What a cycle was asked: the parameters taken apart that are left; the copies the calls of each function ask, as it stands in the program; the copies of the last walk that still stand; and the parameters left whole so far. |
| `CycleRead` | 80 | What is read of a cycle each time it is asked: the program, the functions of the cycle, where recursions go on, who gives each parameter on, the functions of the cycle that call each, and the statements of the copies the program has of each function. |
| `CyclesUnmade` | 83 | What the cycles gave: their parameters taken apart, their copies, and the parameters left whole. |
| `values unmade` | 87 | The program with those copies behind its functions, and each call that may go to one sent there. |
| `copies there` | 100 | The statements of the copies of this rule that the program has of each function. |
| `copy there` | 103 | — |
| `whole told` | 111 | The parameters left whole told anew of the functions that were asked, by their numbers. |
| `cycle unmade` | 118 | What a cycle adds: its parameters taken apart and its copies, none when no call of it gives one a value built in view; and those left whole. |
| `copies all` | 129 | — |
| `callers among` | 133 | The functions of a cycle that call each function of it. |
| `copies of row` | 138 | — |
| `asks told` | 142 | The copies the calls of some functions ask as they stand in the program, told anew. |
| `asks of cycle` | 148 | Those of the whole cycle. |
| `any copy` | 152 | What a walk of a body reads while the copies are found: a call may go to any. |
| `params beside` | 155 | — |
| `cycle asked` | 160 | The copies a cycle asks with these parameters taken apart; or it is to be asked again, each function whose copies are past the bounds with such parameters less. It ends: each time one leaves. |
| `asked again` | 172 | The cycle with some parameters left whole, and those that give them on. What was found stands but for the functions of these, whose copies had them, and for those that call one, whose calls give them: none of their copies stands, and what these ask as they stand in the program is told anew. |
| `copies dropped` | 181 | — |
| `no copies` | 185 | What is said once of function k, with no copy. |
| `params beyond` | 189 | The parameters to be left whole of a function whose copies are past the bounds, by the numbers of the function and the place, each with what is said of it: those that bring most. |
| `params told` | 194 | — |
| `bringing most` | 202 | The parameters of function k whose copies bring most: by the statements of the copies made for what each is made as, and among equals by the words these are given in its place. Those equal in both are told apart by nothing but their order, so all of them are. |
| `words given` | 209 | — |
| `brought` | 213 | What a copy brings for parameter j, by what that is made as in it: 0 when the copy is not for it. |
| `weighed at` | 216 | — |
| `form of copy` | 221 | — |
| `greatest by` | 226 | — |
| `copies asked` | 232 | The copies the calls of function k ask. |
| `params begun` | 241 | Those of function k by its own uses of them: none of an operation, of a function whose code the run chooses, nor of one that knows what its entry asked. |
| `params apart of` | 246 | — |
| `param apart of` | 252 | — |
| `use joined` | 257 | — |
| `parts joined` | 263 | — |
| `uses apart` | 267 | The uses a statement makes of the parameters, each by its place among them. |
| `gives uses` | 277 | — |
| `given use` | 282 | — |
| `seat uses` | 287 | — |
| `atom seats` | 290 | — |
| `is by ctor` | 295 | — |
| `apart seats` | 301 | Every parameter that is one, by its numbers. |
| `apart at` | 304 | — |
| `gives on to` | 308 | What a parameter is given on to: nothing when it is none only taken apart. |
| `given by` | 311 | — |
| `apart settled` | 316 | Those that stay, each given on only to one that stays, with the parts read of each wherever it is given on. |
| `given from` | 322 | Some parameters, and every one that is given on, directly or through others, to one of them. |
| `params without` | 326 | The parameters without some, those that give them on among these. What is read of those that stay is what it was: none of them is given on to one that leaves. |
| `parts settled` | 332 | Each parameter with the parts any it is given on to reads: over the components of the graph of who is given on to whom, those given to first, so each is asked once. Those of a component are given on to one another, and read the same. |
| `parts shared` | 341 | — |
| `parts gathered` | 346 | — |
| `parts read put` | 350 | — |
| `param apart at` | 356 | Parameter j of the function of a name, when it is one only taken apart. |
| `copies found` | 363 | Each copy asked looked at, and those their calls ask left to be; `stand` are the copies made before that still hold. |
| `copy found` | 369 | One copy more, unless it is among them, the program has it, or those of its function are past what they may be. |
| `copy name` | 384 | The name of the copy of a function for some parameters, each made as said: it says the parts the copy takes too, so two copies of one name are one. |
| `copy under` | 390 | The copy of a name among those of a function. |
| `copy standing` | 396 | The copy of that name made before, or made now. |
| `row of copies` | 404 | The row of function k, f: what this walk has of it; or what is said once of it, with no copy yet. |
| `copies begun` | 410 | — |
| `words held` | 415 | — |
| `copies past` | 421 | What the copies of a function are past with copy c among them, of so many statements in all: more than they may have together; or what that copy is past by itself. |
| `room beyond` | 427 | What a copy is past by itself, where its function has a bound on the words it holds. |
| `room past` | 432 | — |
| `copy unmade` | 438 | The copy of f of that name for some parameters, each made as said, settled, and the copies its calls ask; its new places are under numbers from `site` on. |
| `param in copy` | 448 | Parameter j in the copy: itself, or a parameter for each part, and then what is known of its value. |
| `parts wanted` | 457 | The parts a copy of the function of a name is given for its parameter j, made as m. |
| `body unmade` | 463 | — |
| `code unmade` | 466 | — |
| `line before` | 488 | — |
| `lines put` | 491 | — |
| `part known` | 495 | What the copy is given for a part of parameter q. |
| `atom of part` | 501 | The atom of a part of a value known: its place where a copy is given it, or what the value was built with. |
| `arm of made` | 507 | The arm a choice on parameter q takes in the copy. |
| `is made as` | 514 | — |
| `made seen` | 519 | — |
| `gives param` | 528 | Whether a call in the last place gives a parameter of the join it stands in to a function that only takes it apart. |
| `jump unmade` | 536 | That call at a jump, what the jump gives bound to places of its own. |
| `given line` | 548 | What jump number n gives a parameter of the join, as a line of its own. |
| `line seen` | 551 | — |
| `call unmade` | 555 | A call sent to the copy for the values built in view that it gives, with the lines that name their parts, and that copy asked; or as it is. |
| `form given` | 566 | — |
| `made given` | 570 | The values built in view that a call of m gives to parameters it only takes apart, each by the place of its parameter. |
| `atom seen` | 575 | — |
| `args given` | 581 | The operands of a call of the copy, call number n: the parts of each such value in its place, named by a line each; none when a part is not in view. |
| `arg given` | 588 | — |
| `param place` | 600 | — |
| `calls to copies` | 609 | Every function with its calls that may go to a copy sent there, and settled when one was. |
| `fn sent` | 614 | — |

## `lib/middle/opt/unrolling.ridgun` (153 lines)

A call of a small round whose run is short is that run (16 R24, FR-COMP-047 point 12). The numbers written at a call may say how many rounds it takes: then no choice of a way out is left in them, and the rounds one after another, each settled, are the code of the call. It is tried and not reckoned: the round is opened in a function that only calls it, then where it calls itself there, until no call of it is left. The call stays as it is when a choice between ending and going on is left to the run, or when the rounds together are over the size a body may have to be opened (`open bound`), which also bounds the tries: so it ends, and a function grows by no more than an opened call may bring. Of what a round knows by its entry only what is said of its numbers is no loss in the copy, where they are written: one that knows more stays a call. A run being written out: the function that holds it, how many tries are left, and whether no call is left in it. What the walk of a function carries: its next free site, how many calls were tried as their run, and how many of them stayed calls. Each such call of the program written out, by the bodies as they stand.

| Function or type | Line | What it does |
|---|---|---|
| `RunWritten` | 24 | A run being written out: the function that holds it, how many tries are left, and whether no call is left in it. |
| `RunsTried` | 27 | What the walk of a function carries: its next free site, how many calls were tried as their run, and how many of them stayed calls. |
| `short runs written` | 30 | Each such call of the program written out, by the bodies as they stand. |
| `runs written` | 35 | — |
| `runs told` | 43 | — |
| `is short round` | 49 | Whether f is a small function that calls itself, only in the last place, and knows nothing by its entry but of its numbers. |
| `last call of` | 55 | — |
| `is of numbers` | 60 | — |
| `runs asked` | 67 | The round a statement calls with numbers that decide its first choice, and that call. |
| `run asked` | 73 | — |
| `calls spelled` | 81 | A body with those calls written out, the next free site and what was tried carried. |
| `run written` | 99 | The round f as function g calls it, its rounds one after another and no call of it left; none when that is not so within the bound. |
| `number or param` | 107 | — |
| `round written` | 113 | One round more in the place of the call of f. |
| `goes on` | 127 | Whether every path of a body comes to the call of n: no choice says whether it goes on. |
| `first choice said` | 135 | Whether the numbers written at a call say the first choice of a function: what is read before it is worked out of them alone. |
| `choice said` | 140 | — |
| `is said by` | 148 | — |
