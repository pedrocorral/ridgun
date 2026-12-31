# back/lir/lir.ridgun and back/lir/compose.ridgun: function reference

Source: `src/main/ridgun/lib/back/lir/lir.ridgun` (module `lir`) and `src/main/ridgun/lib/back/lir/compose.ridgun` (module `compose`), stage 9 of 08 step 4, written on os2/warp (ASSUMPTIONS A123). L is the language of machine words of 03 §8: a function has its parameters (its first slots), its slots, the slots that always hold the address of a block, and its statements; control is structured (`Block`, `Repeat`, `If`, `Leave`, `Again`), so no back end rebuilds structure from jumps. One statement is one operation; the runtime is called by the number of its entry in `back/runtime/entries`. `compose` gathers once what layout reads beside M (each constructor's name, place, parts and word; the table of entries), and gives the printer and the verifier to the dump of stage 9.

## Why
07 and 14 §5: layout is the one place that knows how values lie in memory (`common/repr`); after it, no stage knows a type, a constructor or a built-in name. The verifier of L checks the three rules of 07: every `Leave` and `Again` names a label around it; every slot is set before it is read on every path (the slots set on both arms of an `If`; a path that ended adds nothing; the ways out of a block are its `Leave`s and its end); every entry is given the operands of its row. The kinds of slots (`lfn_ptrs`) are not in 03 §8 but 07 and 16 R14 read them (ASSUMPTIONS A140). Not chosen: a flat list with labels (each back end would rebuild the structure), a type per slot (L knows no type; only `read once` needs to know which slots hold addresses).

## Measured
`tests/runtime/run-lir.sh` (TS-COMP-071): every case of `tests/cases` that builds goes through the verifier of L with no fault; a program of 1 000 to 4 000 functions grows as n.

| Function | File | Line | What it does |
|---|---|---|---|
| `LinkName` | lir.ridgun | 32 | The name of code or data in the output file, made into text at stage 10 (`link name`): a function of M, the second entry of a function reached through a function value that took k values (16 R8: it reads them from the value and calls the first, so a function has one for each k), loop k of a function taken out into a function of its own (stage 10, for the versions of a loop), entry k of the pool, or a word layout could not lay (a constant the pool lacks, a place with no slot), with what it is: an internal error the verifier of L says at its place. |
| `LOperand` | lir.ridgun | 35 | An operand of one operation: a slot of the frame, a whole word, or the address of code or data. |
| `LAddr` | lir.ridgun | 38 | A word in memory: an operand that holds an address, and a number of bytes after it. |
| `Hold` | lir.ridgun | 46 | Whether a word read cannot change while the value it lies in lives (16 R9: a header, a length, a part that is not `mut`), may change by what this thread does, or by what another does at any moment (`Shared`: 16 R15, never moved and never read fewer times than the program asks), and where it lies (`Lying`: in every value the address can hold, or only where a test chose its constructor). `read once` reads where it lies (A140). |
| `WordOp` | lir.ridgun | 52 | The operations on words: 64 bits, two's complement, wrapping; a shift takes the low six bits of its count. `Quot` and `Rem`: the quotient and the remainder of a division cut toward zero, of a divisor that is neither 0 nor -1 (the expansion of `/` and `%`, back/lir/expansion, tests both first, so no generator meets them). |
| `either order` | lir.ridgun | 55 | Whether the operands of an operation may change places. |
| `CondOp` | lir.ridgun | 61 | The comparisons of two words: signed, and `IsBelow` unsigned. |
| `turned round` | lir.ridgun | 64 | The comparison of the two operands in the other order. `IsBelow` has none in L: who turns it has an answer of its own first. |
| `Reach` | lir.ridgun | 99 | Which blocks an element read or written may be (16 R9): any block; the block loop k of the function makes, which nobody else holds (`fresh`); or any block but that one. The LLVM generator says it as scopes (`fn scopes`); the other generators read nothing of it. Not chosen: `noalias` on a parameter of the function of a loop (the function takes a block of words, not the tensors); a guess from the names of the tensors (law 5: from a fact of `repr` or of the entries and from nothing else). |
| `any block` | lir.ridgun | 102 | An element of which nothing is known. |
| `RealRow` | lir.ridgun | 106 | What two Reals can be asked (FR-COMP-031 point 3): `+ - * /` and the orders. |
| `real row` | lir.ridgun | 109 | The operation on Reals a row of the table of scalar operations is, when it is one. |
| `LExpr` | lir.ridgun | 118 | What a `Set` gives its slot: an operand, an operation, a word read, a comparison (1 or 0), an element of a tensor read (`LoadElem`: its kind, the address of the data, the index of the element past it in elements, and which blocks it may be, `Reach`), an operation of the table of scalar operations, the record, an operation on lanes (a row read, `LanesRead`: the address of the data and the number of its first element, so a row is a step of elements from one pointer as an element is, 16 R14). `FrameBlock` n: the address of a block of n words of the frame of the function, set once at its start. |
| `worded` | lir.ridgun | 136 | An operation on two words, as every stage that writes L makes it (layout, expansion): its value when both words are known, else the operation. Why here and not in each generator: the rule is one, and a generator then never meets two known words (the native one wrote `sub 3 1`, two instructions for a constant). Why not a pass over L: the operation would be made and then found again; made once, it is right when made. |
| `word value` | lir.ridgun | 143 | The value of an operation on two known words, as the machine computes it: an `Int` of Ridgun is the same word (64 bits that wrap, `/` and `%` cut toward zero, `shl` and `shr` count modulo 64). A quotient or a remainder by 0 or -1 has none (no generator meets one): `Nothing`. |
| `LCond` | lir.ridgun | 158 | What an `If` tests: a comparison of two words. |
| `LLabel` | lir.ridgun | 161 | A label: a number, unique in its function. |
| `LStmt` | lir.ridgun | 175 | A statement. `StoreElem`: the element given written at the index of elements past the address, in the bytes of its kind, with the blocks it may be (`Reach`). `Fault`: M that stage 9 cannot lay out, said there; the verifier refuses it. |
| `stand aside` | lir.ridgun | 196 | Whether statements run on few runs only: those of one `Aside`, or a stop. |
| `is aside` | lir.ridgun | 201 | Whether a statement runs on few runs only, by its form. |
| `FitOp` | lir.ridgun | 208 | What a `SetOr` makes of its two words. |
| `fit op` | lir.ridgun | 211 | The operation of 64 bits whose result is that of a `SetOr` when it fits. |
| `Home` | lir.ridgun | 220 | Where a slot lies while the function runs (07, the home of a slot): a register of the target, by its kind and its number there, or a word of the frame. `SavedIn`: a word of the frame that is the home of no value of the program: a call keeps in it what a register holds across it (back/lir/homes, `calls saved`). |
| `in frame` | lir.ridgun | 223 | Whether a home is a word of the frame. |
| `LFn` | lir.ridgun | 239 | A function: its name, how many parameters it takes (in its first slots), how many slots its frame has, and its statements. A function of L: its name, its parameters (the first slots), its slots, the slots of values on the heap (07 calls them of kind `Ptr`: an address of a block, or a word a tag tells apart; a slot of that kind shares only with another, back/lir/homes), the slots that hold the lanes of a group, each with the kind and the number of its lanes (ASSUMPTIONS A186), its statements, and the lanes it gives back when it gives back a group (an operation, ASSUMPTIONS A189: its parameters of lanes are among `lfn_lanes`), and the words of marks beside its code when it is the code of a function value (`KindsOf`; none for any other), and the home of each slot, which the last pass gives for the registers of a generator (back/lir/homes): none before it. |
| `slots homed` | lir.ridgun | 252 | The home of each slot by its number, for who asks it of the slots one by one. |
| `variant link` | lir.ridgun | 256 | Whether a link is that of a variant of an `arch` function for a processor, or of a loop taken out of one. |
| `PoolItem` | lir.ridgun | 267 | An entry of the pool of constants: the bytes of a text, a real, an `Int` outside the 63 bits of a word (a number block), the form of a constructor (the entry of the text of its name and its words of marks, common/repr), or a value that holds no part, which is a block never let go: of a constructor (its header and the entry of the form of its constructor), or of a function that takes nothing from around it (its header and the function, whose second entry is its code). |
| `pool words` | lir.ridgun | 271 | What an entry of the pool holds, whole, as a text: its kind and every byte or word, an entry it points at by its number. Two entries of one text are one entry. |
| `Words` | lir.ridgun | 281 | What stage 9 gives (14 §2): the functions and the pool. |
| `l kids` | lir.ridgun | 285 | ── The walk of L ── The lists of statements directly inside a statement. |
| `l map lists` | lir.ridgun | 298 | The statement with each list of statements directly inside it given to `f`: what a pass that rewrites some forms ends with. |
| `Placed` | lir.ridgun | 312 | A statement with its place in the walk of its body, each before those inside it, and those inside it, list by list as `l kids` gives them. Only `l placed` makes one. It is of the body it was made from: what a pass keeps by statement it keeps by `pl_at`, gives this same value to each of its walks, and lets it go with the body. |
| `l placed` | lir.ridgun | 315 | The statements of a body at their places, from 1: 0 is the entry, where the parameters are set. |
| `list placed` | lir.ridgun | 322 | A list of statements from a place on, with those done before it, the last first, and the place after the last inside it. A statement that holds no other costs its `Placed` and its seat in the list: most are such, and every pass that walks a body asks for this. |
| `lists placed` | lir.ridgun | 332 | The lists a statement holds, one after the other, and the place after the last. |
| `stmts inside` | lir.ridgun | 341 | The lists inside a statement by what they are. Their order is that of `l kids`, and it is said here alone, beside it: a statement holds one list (what stands aside, the body of a block or of a repeat, what runs when a result does not fit), and an `If` two, its yes and then its no. |
| `yes inside` | lir.ridgun | 344 | — |
| `no inside` | lir.ridgun | 347 | — |
| `list inside` | lir.ridgun | 352 | The k-th list inside a statement, from 0. One asked of a statement that has none there is a fault of the walk that asks, never no statements: it is a fault of L at that place, which the verifier says and no generator writes (`faults told`). |
| `l folded` | lir.ridgun | 359 | A state through every statement of a body and of the lists inside it, in the order of their places. The lists inside a statement are walked where they are: made one first, each would be copied. |
| `frame words` | 363 | The words of the widest block of the frame a function sets; 0 for none. |  |
| `frame asked` | 366 | — |  |
| `frame noted` | lir.ridgun | 372 | The words where a function notes values; 0 for one that notes none. They lie after its widest block. |
| `notes asked` | lir.ridgun | 375 | — |
| `l sites` | lir.ridgun | 381 | What `pick` gives for every statement of a list and of the lists inside it. |
| `l any` | lir.ridgun | 385 | Whether a statement of a list, or of the lists inside it, is one asked for: the walk ends at the first that is. |
| `faults told` | lir.ridgun | 389 | What is wrong with a function, as its statements say it: a generator writes none that holds such a statement. |
| `lanes left` | lir.ridgun | 394 | What a function holds that LLVM alone has instructions for: lanes, and numbers of their own widths, which are written in words for an encoder and for WebAssembly (back/lir/expansion). One left there is a fault of the function, which neither writes. |
| `lanes held in` | lir.ridgun | 397 | — |
| `fault told` | lir.ridgun | 405 | What one statement says is wrong, when that is what it is. |
| `stmt slots` | lir.ridgun | 411 | The slots a statement reads or sets itself (not those of the statements inside it). |
| `expr slots` | lir.ridgun | 430 | The slots an expression reads, each as often as it reads it. |
| `addr slots` | lir.ridgun | 444 | — |
| `operand slots` | lir.ridgun | 447 | — |
| `link text` | lir.ridgun | 452 | — |
| `EntryUse` | lir.ridgun | 461 | How an entry of the runtime is called: how many operands it takes, and whether a call of it may stand aside. |
| `params set` | lir.ridgun | 464 | The slots a function holds at its start: its parameters. |
| `expr reads` | lir.ridgun | 468 | The operands an expression reads; of an address, its base. |
| `stmt operands` | lir.ridgun | 484 | The operands a statement reads itself (not those of the statements inside it); an address is its operand. |
| `cond reads` | lir.ridgun | 500 | — |
| `addr base` | lir.ridgun | 503 | — |
| `laid out` | compose.ridgun | 40 | The words of the program: L for each function and the pool. Functions of one code are one from here on (middle/opt/alike): what is left to do with a function is read from its code alone. Functions of one code are one from here on (middle/opt/alike): what is left to do with a function is read from its code alone. Functions of one code are one from here on (middle/opt/alike): what is left to do with a function is read from its code alone. Functions of one code are one from here on (middle/opt/alike): what is left to do with a function is read from its code alone. Functions of one code are one from here on (middle/opt/alike): what is left to do with a function is read from its code alone. |
| `to words` | compose.ridgun | 44 | An `MFn` is let go when its `LFn` is made (`spent each`), so what else the program is asked is asked before. |
| `laid function` | compose.ridgun | 53 | A function: its slots, the words of its body, and both as an `LFn`. |
| `node words` | compose.ridgun | 59 | The words of a piece of M from slot n on, which no word of the function has taken, and the next that none has: the knot of the stage. |
| `choice words` | compose.ridgun | 72 | The cases tested in order, each an `If`; when none holds, the case for the rest. |
| `way words` | compose.ridgun | 79 | A case: its test, then its body, from the slot the test left. |
| `rest laid` | compose.ridgun | 85 | The case for the rest, or the stop where M has none. |
| `bound words` | compose.ridgun | 91 | The value of a `Let` into the slots of its place. |
| `rhs words` | compose.ridgun | 95 | A right side by its kind: its value into slot dst, when anybody reads it. |
| `loop words` | compose.ridgun | 123 | A loop: its plan (the slots of its axes, steps and outputs, the order of the axes), the plan written, its value. |
| `laid faults` | compose.ridgun | 143 | What the verifier of L finds in every function and in the functions a back end makes of it (`laid parts`). |
| `laid text` | compose.ridgun | 150 | The text of L: every function, its slots in a frame as a generator that offers no register has them (back/lir/homes), then the pool, an entry a line. |
| `names linked` | compose.ridgun | 162 | Every name of L given the number of what it names, between stage 9 and stage 10 (ADR-0015 rule 2): a symbol the hash of its module and words, an entry of the pool the hash of its content, so a part changes only when its own code does. |
| `pool keyed` | compose.ridgun | 166 | The text each module is hashed by, and the number of each entry of the pool made with them. |
| `link faults` | compose.ridgun | 170 | Two functions, or two entries of the pool, whose link numbers meet: an internal error, never one symbol for two things. |
| `values ir` | compose.ridgun | 129 | LLVM IR, one function for each number the runtime reads, and for each constructor of the program its header and the text of its name, a block of the pool. The runtime's `core/repr.ll` is this text for a program with no declaration of its own: the constructors of the types every program has. A member of a union is no constructor of a block: its value is the value it holds (ADR-0039). |
| `housed` | compose.ridgun | 133 | A function as generator g is to write it: its operations those g has, its words settled where no tool after g does it, each slot in its home. |
| `homed` | compose.ridgun | 139 | A home for each slot, among these registers and the words of the frame; where none is offered every slot is a word of the frame. |
| `holds loop` | lir.ridgun | 507 | Whether statements hold a loop over the elements of tensors. |
| `loop site` | lir.ridgun | 511 | One mark for a round that holds a loop over elements. |
| `stmt sets` | lir.ridgun | 518 | The slots a statement sets itself (not those of the statements inside it). |
| `holds elements` | lir.ridgun | 528 | — |
| `number site` | lir.ridgun | 531 | — |
| `elem site` | lir.ridgun | 540 | What makes a statement one of a loop over the elements of a tensor (FR-COMP-031 point 8): it reads or writes a number where it lies. An item of a list and a counted element are held and let go one by one, so no register of lanes takes them and a version of their loop for each processor would be the same code again. |
| `label top` | lir.ridgun | 549 | The highest label of the statements (0 when there is none). |
| `label of` | lir.ridgun | 553 | The label a statement opens. |
| `element worked` | lir.ridgun | 561 | Row o of the table of scalar operations on two elements of a kind, into slot d. |
| `run ended` | lir.ridgun | 571 | The run ended by an entry that tells what went wrong and never comes back: the path ends there, so what is read after it needs no second reading. It stands aside: at most one run in a program comes to it. |
| `symbol of link` | lir.ridgun | 577 | The symbol of code or data of L. A name of M is written as its code (`mname code`), one for each name, so two names never give one symbol; no symbol of the runtime holds a dot (`entry symbol`). Loop k of a function is its symbol and `w{k}.` (no code of a name starts with `w`). |
| `link offset` | lir.ridgun | 588 | The bytes after the start of the data where the value lies: a block of the pool lies after its count of holders. A word layout could not lay reaches no back end (the verifier of L refuses it); its symbol names nothing, so a link given it refuses the program. |
| `order cond` | lir.ridgun | 595 | The comparison of words of an order of the table. |
| `pool link` | lir.ridgun | 605 | The entry of the pool found for a constant, or the constant it lacks. |

## Elements and scalar operations in L (06, loops)

**Why.** A loop reads and writes elements of their width (`LoadElem`, `StoreElem`: a word holding the integer of the kind widened by its sign, or the bits of a Real) and computes with a row of the table of scalar operations at a kind (`Scalar`), so a generator that has the instruction writes it and one that has not takes the shared expansion. `Quot` and `Rem` are the division cut toward zero of the machine; the expansion guards a divisor of 0 and of -1, so the meaning of the table holds on every target. Not chosen: an operation per kind (L would grow with the kinds), a call of the runtime per element (a call where one instruction does).

| Function or type | File | Line | What it does |
|---|---|---|---|

## Lanes in L (ASSUMPTIONS A186; FINDINGS E501)

**Why.** A group is a value of M of type `Lanes`; L keeps it as a slot of lanes (`lfn_lanes`: for each such slot its element and its number of lanes), an operation on lanes as an expression of its own (`OnLanes`), and lanes stored at an address as a statement (`StoreLanes`). The verifier of L checks the form (`lanes set`, `lanes form read`, `lane operand read`): an operation on lanes sets a slot of lanes; the operands of a pick, a conversion, a cut and the group of a look-up are slots of lanes; a copy between slots of lanes is between the same lanes; no word is put in a slot of lanes and no lanes in a slot of a word. It does not check the target: every target takes the form (back/lir/expansion writes it as words where the target holds lanes so). Not chosen: lanes as words already in L (the vectors of LLVM would be lost, and a group of 16 bytes would be 16 slots in every generator); lanes as blocks in memory (FINDINGS E501).

**Why a path keeps the slots it set in their order (`SetPath`; FR-COMP-047 point 11; FINDINGS E715).** What goes on after a `Block` is what every way out
of it set, and it was worked out from every slot of each of those paths, the whole of what the function had set before the block among
them: n blocks one after the other cost n times n. An `If` had a set of its own for what its arms added, which each statement kept beside
the other. The order says both: the slots a path set since any point of it are the newest of its chain, as many as the two counts differ.
Where paths meet, those of the shortest since they parted are looked for in the others, whatever statement the paths leave.

**Why a path is a chain and what is needed after is taken out before (`SetTrail`, `WayOn`; FINDINGS E761).** Two arms of a choice start from one path. As a list, the first slot either arm sets copies all that was set before it; as a chain, each arm adds its own and shares the rest. And a value the walk still needs after the statements inside may not be held whole while they are walked, or each thing noted inside copies what was noted before: the path and whether it ended are taken out first, and nothing else is kept.

**Why the verifier refuses a label bound twice (FINDINGS E510).** A back end names a block by its label: LLVM refuses a module with two blocks of one name, and the encoder jumps to one of them, so code with a label bound twice builds wrong or not at all, far from its cause. The verifier walks every statement of a function once, both arms of every `If` included, so the set of labels bound so far (`ls_labels`) says it at stage 9, at the function that holds it, as law 5 asks. Not chosen: numbering labels again in each back end (a back end would hide the fault of the layout, and two of them would each need it).

## Loops taken out (07, LLVM; FR-COMP-031 point 8)

**Why the loops apart are taken out of the statement as written.** A read that stands before the loop of its innermost index (16 R14) leaves an element in the loop around that one, so that loop also holds a loop over elements once the inner one is taken out. Taken out as it was made, it held the call of the inner function: that call hands over the block of words in the slot after the slots of the caller, a slot the function of the outer loop does not have (one past its last; `opt` refused the program), and the inner function was called at each turn of the outer one. The statement as written is taken out instead, its loops inside it: the function of a loop is made at each level, so the loops inside it are too, and no statement taken out holds a call of a loop. Not chosen: one slot more in each function of a loop (the call at each turn stays, and a slot is added for a case the rule can make impossible); taking out the outermost loop of the function (a loop that does not stand alone, one that leaves a label outside, would take the statements around it).

**Why the verifier reads the functions of the loops taken out (FINDINGS E545).** A back end with versions writes each loop that can run alone as a function of its own, made from L (`loops apart`). Those functions are L too, but they were made in stage 10, after the verifier, and a function of a loop that read a slot one past its frame went through stage 9: LLVM refused it, and the x86-64 encoder, which takes no loops apart, built the same program and ran it. The making of the functions of loops is a function from L to L, so it lives with L (`lir.ridgun`), and stage 9 hands the verifier every function it gives (`laid parts`): the rule a slot is below the size of the frame now refuses such a function at stage 9, on every target. Not chosen: a verifier called from the LLVM writer (stage 10 has no way to say a fault, and the rule would live in two stages); the functions of loops made for every target (the encoder would write calls it does not need).

**Why the call of a loop hands over what is set before it, and its block is a statement of L (FINDINGS E546).** Once the verifier read the functions of loops, it found the caller reading slots it had not set, for two reasons. The call wrote into the block every slot the statement touched, also those the statement only sets, which nothing had set before it. And the block of words was laid by the LLVM writer in the entry of the function, its address put into the slot after the others outside L, so the verifier saw that slot read and never set. Now the caller sets the slot at its start by a statement of L (`FrameBlock` n, the address of a block of n words of the frame, `frame set`), which LLVM writes as one `alloca` laid with the slots of the entry; and the call hands in the slots the statement reads before it sets them and those set before it that it sets (they keep their value on a way that does not set them), and hands back those it sets on every way out (`slots handed`). What is set before the statement is the walk of the verifier itself: it notes the slots set before each statement under the number it meets it by (`ls_before`), and `loops apart` meets the statements in the same order (`tk_count`), so the rule of what is set lives in one place. A slot the statement sets on some ways only and nothing set before it is handed neither way: the verifier holds the function to read it after only where it is set on every path, and that is no path after this statement. Not chosen: setting every slot of the frame to 0 at the start (a value no program wrote); a walk of its own for what is set (a second copy of the rule of the verifier); the frame laid by each back end outside L (a fact of the function the verifier cannot read).

**Why `Aside` is a statement of L** (design 03 section 8; FINDINGS E815). Layout is the one place that knows it wrote an entry beside a form of its own. What follows from it is for three readers: the homes, the selection and LLVM. So L says the fact, and each reads it. It changes nothing of what the statements do: a printer writes `aside ( … )` around them, a generator with no order of its own to choose, as WebAssembly, writes them where they stand. The `rest` of a `SetOr`, a `Trap` and a `Fault` are aside by their form and carry no second mark. Not chosen: a mark on the call. The load before the call and the store after it are aside too. Not chosen: each reader finds it out from the shape, a call after a test. A call after a test is most often the program's own.

## `lib/back/lir/printing.ridgun` (223 lines)

The text of L: each statement of a function on a line, for `ridgunc dump --stage 9` (07 stage 9).

| Function or type | Line | What it does |
|---|---|---|
| `printed l` | 20 | ── The printer ── |
| `ptrs text` | 26 | — |
| `ptr slot` | 31 | — |
| `lanes slots text` | 34 | — |
| `lane slot text` | 39 | — |
| `gives text` | 43 | The lanes a function gives back, when it gives back a group (A189). |
| `l named` | 50 | A function with every link name it holds given by `to`: its own, those it calls and jumps to, and the addresses its operands take (`names linked`, back/lir/compose). |
| `stmt named` | 54 | A statement with each name of the link in it as `to` gives it. |
| `expr named` | 77 | An expression with each name of the link in it given by `to`. |
| `cond named` | 92 | A condition with its link names given by the map. |
| `addr named` | 95 | An address with its link names given by the map. |
| `operand named` | 98 | An operand with its link name given by the map. |
| `stmts written` | 105 | What a list of statements is written as, with the lists inside it in their places (`text of tree`). |
| `stmt written` | 109 | A statement as text, in the parts that are spelt and the statements inside it. |
| `result text` | 131 | — |
| `label word` | 135 | — |
| `operands text` | 138 | — |
| `operand text` | 141 | — |
| `addr text` | 147 | — |
| `reach text` | 151 | The blocks an element read or written may lie in: the output whose block it is in, then those whose blocks it is not in. |
| `elem addr text` | 155 | The place of an element: its address, then the index of the element past it when one is given. |
| `expr text` | 161 | An expression, as `ridgunc dump` writes it. |
| `cond text` | 182 | — |
| `word op text` | 185 | — |
| `real scalar` | 200 | The row of the table an operation on Reals is. |
| `cond op text` | 208 | — |
| `pool text` | 218 | — |
| `words text` | 228 | The text of L: every function, then the pool, an entry a line. |

## `lib/back/lir/verifying.ridgun` (33 lines)

What a function of L breaks of the rules of L (07 stage 9), and its faults, each at the declaration the function comes from. The faults of a function of L, each an internal error of stage 9 at the place of the declaration its function comes from; a function named as data of the pool is itself the fault.

| Function or type | Line | What it does |
|---|---|---|
| `verify l` | 20 | — |
| `elements astray` | 28 | What reads or writes an element of a tensor at an address that comes from the data of none. Such a loop is taken out and written once for each level of the processor (`elem site`), so a word of another block read as an element says of its loop what is not true. It is asked of a function as layout gives it: a loop taken out is handed its addresses as words. |
| `from data` | 35 | — |
| `astray said` | 40 | — |
| `base told` | 43 | — |
| `slots from data` | 49 | The slots that hold the address of the data of a tensor, or one counted from it, on some way of the function. |
| `data read` | 55 | — |
| `address moved` | 60 | The slots an address goes on from, each with the slot it goes to: a copy, and a sum with a number of bytes. |
| `l faults` | 67 | The faults of a function of L, each an internal error of stage 9 at the place of the declaration its function comes from; a function named as data of the pool is itself the fault. |

## `lib/back/lir/renaming.ridgun` (79 lines)

The statements of a function with its slots sent to others, those they set and those they read (07 stage 9). Where the slots of a code go: each to its row of a table, one with no row being its own; or each some places on. Where slot k goes. The statements with every slot sent where `to` says: those they set and those they read. A statement with each slot it reads or writes as the table sends it.

| Function or type | Line | What it does |
|---|---|---|
| `SlotsTo` | 14 | Where the slots of a code go: each to its row of a table, one with no row being its own; or each some places on. |
| `slot sent` | 17 | Where slot k goes. |
| `slots renamed` | 24 | The statements with every slot sent where `to` says: those they set and those they read. |
| `stmt renamed` | 28 | A statement with each slot it reads or writes as the table sends it. |
| `expr renamed` | 50 | — |
| `cond renamed` | 65 | — |
| `addr renamed` | 68 | — |
| `operand renamed` | 71 | — |
| `result renamed` | 76 | — |
