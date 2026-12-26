# homes.ridgun: function reference

## `lib/back/lir/homes.ridgun` (530 lines)

The home of each slot (07, the home of a slot): the last pass over a function of L, for the registers a generator offers (common/target, `registers offered`), once its scalars and lanes are written for it (back/lir/expansion). A slot lies in a register of the target or in a word of the frame, two slots whose values are never alive at once in the same one. A generator that offers no register, as its slots are values of its tools or locals of its machine, gets every slot in the frame by the same pass. The walk meets the statements in their order and gives each two points, for it reads before it sets; the two branches of an `If` come one after the other. The span of a slot runs from the first to the last point where it is set or read. Every jump but `Again` goes forward, so on any path a value lives between its set and its read, inside the span. A `Repeat` is a region: a slot live at its start (met there before the region, or read there before it is set) lives through the whole region, since `Again` takes the walk back to the start. Two slots that may not share have spans that meet. The slots are taken in the order their spans start. A register first (`register given`): one that is free, which a call keeps when the span crosses a call; when none is, the slot read least among those that hold one goes to the frame, a read counted by the depth of the repeats around it, so what a loop works on stays in registers. Then the frame (`scan painted`): a word given back by a slot whose span ended, of its kind, else a new one (where slots are values of a tool, a slot that holds an address shares only with another that does, `lfn_ptrs`, and one that holds lanes only with another of the same lanes, `lfn_lanes`). Memory is one span a slot and one mark for each slot met in each repeat around it; time is n log n, the walk with its maps and the sorts, with no table of pairs and no set of live slots carried through the statements (FR-COMP-047 point 11). A span covers the gaps between two lives of a slot, so a slot may take a home another could have shared: the frame is a little larger at worst, never wrong. The parameters keep their numbers: they are set at the entry, point 0.

| Function or type | Line | What it does |
|---|---|---|
| `Spans` | 54 | The walk: the point it is at, the span of each slot so far (its first and last point), for each repeat open around the point (the innermost first) the slots met in it with whether each was read there first (True) or set, the repeats closed, the moves; the calls; what the reads of each slot count and what its sets do; what the statement at the point counts, and each one after it, in their order; the last point each slot was named at, the points of the jumps that have not landed, those of the jumps to each label, the point the innermost branch started after, and the gaps of each slot, the last point of each by its first. |
| `CallPoints` | 58 | The calls that keep the registers a call keeps, and those that keep more (`LeavesKept`): the point of each, with what it and those before it count. |
| `Move` | 62 | A move `k = j` of one slot into another, at its point of the walk, and the point after which the value k held before it is needed by nobody (`old value over`). |
| `Knit` | 65 | The spans once the moves are joined, the slot each joined slot goes with, and how many others go with a slot. |
| `Region` | 69 | A repeat: its first and last points, and the slots met in it, each with whether it was read there before it was set. |
| `HomeKind` | 73 | What a slot holds, as its home asks it: a word, a Real, an address, or lanes: what each is and how many. Two slots share a home only when they hold the same. |
| `Paint` | 76 | The number each slot takes, and how many numbers there are. |
| `Lived` | 80 | A slot with the first and the last point of its span, and its gaps: what is asked of a span is asked of a slot that has one, never of a number that may have none. |
| `Homing` | 84 | What the choice of a home reads: the registers offered, the calls, what the reads of each slot count, what each costs in the frame, and the slots a register of Reals holds. |
| `HeldReg` | 87 | A register that holds a slot, to the end of its span, but in its gaps. |
| `RegAsked` | 91 | A register a slot could take, with the slots it would turn out: those that hold it and are not clear of the span, the lowest number among them, and what the reads of them all count. |
| `RegSweep` | 95 | The registers held at the point of the sweep, the home of each slot that has one so far, and the kept registers the function uses, which it saves. |
| `homed` | 99 | The function, whose calls of the runtime are of the entries of table t, with a home for each slot, its slots numbered again: the parameters, the words of the frame, then those of the registers, each a number of its own. |
| `moves joined` | 103 | The function with the slot a move sets and the one it reads made one, where that may be (`move joined`), and those moves gone. |
| `slots housed` | 112 | The same before a call saves anything. What the numbers slots share break (back/lir/sharing) stands first in the function, and no generator writes it. |
| `numbers housed` | 139 | The home of each number, from 0: a parameter its register or a word of the frame, the words of the frame in their order, then the registers of the slots `held`. `given` is by the slots as the walk met them: a parameter, one of the first n, is the only one whose number is still its own. |
| `home listed` | 145 | The homes so far, the last first, and the words of the frame among them. |
| `housed` | 152 | A function written for a generator, its slots in the homes that generator offers. One that offers registers has no tool after it, so what its words are worth is settled first (back/lir/settled). |
| `reals held` | 160 | The slots a register of Reals holds: those an operation on Reals gives or reads and none on words reads. Nothing is asked where no register is offered. |
| `real noted` | 167 | — |
| `real uses` | 173 | The slots a statement gives a Real or reads as one. |
| `real given` | 181 | An order of two Reals gives a truth, every other operation a Real. |
| `word uses` | 190 | The slots a statement reads as words: an address, a place, what an operation on words takes. |
| `expr words` | 213 | The slots an expression reads as words. |
| `home kind` | 224 | The kind of a home: where registers are offered, a word or a Real, as the registers are; where none is, what the slots of the tools are typed by (`slot kind`). |
| `register given` | 233 | A slot at the start of its span: the registers of slots whose spans ended are free. It takes the first that is open to it (`registers open`), else that of the slot read least, if it is read more. |
| `file for slot` | 243 | The file of the kind a slot asks; none where no register is offered. |
| `kind of register` | 248 | — |
| `registers open` | 254 | The free registers a slot may take, the best first. |
| `holds against` | 258 | Whether a slot that holds register r keeps another out of it: the span of the other does not lie in one of its gaps. |
| `within gap` | 262 | Whether the points from lo to hi lie in one of the gaps. |
| `registers worth` | 269 | The registers of a file a slot is better in than in the frame, the one that costs it least in front. Of two that cost the same: one that no call in the span changes, which leaves the kept ones to the slots that cross a call; then a kept one; then one saved around the calls. |
| `keeping cost` | 279 | What a kept register costs: the two moves that save it as the function starts and give it back as it ends, once for all the slots in it. |
| `changed across` | 285 | Whether a call in the span of a slot, aside or not, changes a register that calls may change. |
| `crosses call` | 289 | Whether one of the calls stands inside the span of a slot, past its start and before its end. |
| `saving cost` | 295 | What it costs a slot to lie in a register a call may change: two moves at each call in its span that does not keep it. |
| `calls crossed` | 303 | What the calls inside the span of a slot count, past its start and before its end: what a call reads ends at its first point, what it gives starts at its second. |
| `counted to` | 307 | How much the calls up to a point weigh: the sum the table has at the last call not after it. |
| `register taken` | 312 | — |
| `saved with` | 317 | — |
| `register changed` | 323 | No register is open: of those this slot could take, the one whose slots are read least is given to it, and they go to the frame, when all of them are read less than this one; else this one does. |
| `register asked` | 331 | What it takes to give register r to a slot. |
| `read least` | 337 | Of two registers, the one whose slots are read less; of two alike, the one with the lowest number of a slot. |
| `slot turned out` | 345 | A slot that loses its register, which goes to the frame. |
| `Crossed` | 351 | The slots not come to yet and those alive at the point of the walk, and the ones alive across each call, by its point. |
| `calls saved` | 358 | The function, its homes given, with what lies in a register a call does not keep saved before that call and put back after it, when it is alive across it. Each such register has one word of the frame, since no two slots alive at once lie in it: a call saves at most the registers there are, whatever is alive, and what lies in the frame is not touched. A slot in a gap at the call holds nothing that is read later, and is not saved; the choice of its home counted it, as it reads the span whole. |
| `unkept over` | 371 | The point of each call with the slots alive across it in a register it does not keep. |
| `lying in` | 378 | The slots that lie in a register of the files that `asks` says, in the order given. |
| `lies so` | 382 | Whether a home is a register of the file that `asks` says. |
| `registers across` | 388 | The registers of the files that hold a slot across some call, in the order of the files. |
| `word lent` | 395 | A slot with the slot of the frame numbered for its register. |
| `alive over` | 401 | The slots alive across each call: the calls in the order of their points, each slot taken up once and let go once. |
| `call crossed` | 405 | The slots alive across the call at the point p: come to by then, with their end past it, and in no gap once it is made. |
| `slots begun` | 412 | The slots whose spans start at p or before it, taken up. |
| `stmts saving` | 419 | The statements after the point p, each two points further, as the walk of the spans counts them (`stmts met`), and the point of the last. |
| `saving joined` | 423 | What was made so far with the statement after it. |
| `stmt saving` | 429 | The statement at the point p, the calls in it with what each saves, and the last point inside it. |
| `call saving` | 464 | A call between what it saves and what it puts back, each slot with the word that holds it; the slot the call itself sets keeps what it gives. |
| `walk faults` | 473 | What the homes break is said by a walk of its own (back/lir/occupied), which reads no span. |
| `weighing faults` | 477 | That the walk of the spans met as many statements as were weighed: with one more or one less each would count what another does. |
| `Rounds` | 485 | The walk from the last statement to the first: what each statement from here on counts, in their order, and the repeats a path from here comes round in, that is whose `Again` it reaches, each by how many are open around it and itself, the deepest first. |
| `Weighing` | 488 | Where the walk stands: how many repeats are open, the rounds a jump to each label comes to, and whether it stands aside. |
| `counts told` | 492 | What each statement of a function counts. The way out of a loop stands inside its `Repeat` and runs once each time the loop is entered, so a statement counts by the repeats it comes round in, not by those it stands in (07). |
| `stmts weighed` | 496 | The rounds of a list of statements, from the last to the first: `after` is what runs after them. |
| `stmt weighed` | 500 | The same of one statement, and of those inside it: what stands aside, each way of a choice, the body of a block or of a loop. |
| `within weighed` | 525 | A statement whose way goes on into `r`: what it holds, or what follows it. |
| `way weighed` | 529 | A statement with two ways from it: one goes into `inner`, what it holds first, and the other into `other`. |
| `repeat weighed` | 533 | A repeat, the d-th open: a path that comes to its `Again` comes round in it; from outside, it comes round in those its body leaves to. |
| `count put` | 539 | One statement in front of the rest, from which a path comes round in the repeats given. |
| `rounds count` | 545 | What a statement counts by the repeats it comes round in: eight times more for each one deeper, and past eight no more. |
| `rounds joined` | 551 | Two lists of repeats, each the deepest first, as one. |
| `spans walked` | 560 | — |
| `spans lived` | 563 | — |
| `slots by start` | 567 | The slots with their spans, in the order the spans start. |
| `slot lived` | 572 | — |
| `aliased slot` | 577 | The slot a slot goes with once the moves are joined (`move joined`), which goes with no other: of two joined the one more go with stays, so the way to it is short. |
| `painted slot` | 583 | The number a slot is painted with; a slot no span holds, which no statement reads, keeps its own. |
| `move joined` | 594 | A move `k = j` joins the two slots, of one kind and one of them no parameter, when the life of j ends at it and what k held before is needed by nobody once j is set (`mv_over`): the value made in j is made in k at once, and the move is `s = s` (`self moves dropped`). So `t = k - 1; k = t` counts down in place, and a chain of moves takes one home. The span of the two is from the first point of either to the last. The moves come in the order of their points, so a slot joined is joined before any move out of it. Time: the short ways to the two slots, and a put for each. |
| `slots joined` | 603 | Two slots made one: a parameter stays itself; of two others, the one more slots go with. |
| `span given` | 611 | The span of the slot `a` taken into the one of `b`. |
| `span taken in` | 617 | The span of slot k made to hold the points from `lo` to `hi`. |
| `self moves dropped` | 621 | A move of a slot into itself, left by the moves joined, is no statement. |
| `self move kept` | 624 | — |
| `slot kind` | 630 | The kind of a slot of a tool: lanes, an address or a word. |
| `home key` | 637 | The key a kind is found by: which it is, then what it holds. |
| `lanes painted` | 645 | A slot that holds lanes marks the number it took with its lanes. |
| `ptr painted` | 651 | A slot that holds an address marks the number it took; a slot no statement names took none. |
| `Spare` | 657 | The numbers given back, with their kind under its key (`home key`), and the next new number. |
| `Sweep` | 660 | The slots not yet past, in the order their spans end, and the numbers free. |
| `Granted` | 663 | A number taken and the numbers free after it. |
| `scan painted` | 670 | The slots in the order their spans start. Before each, the slots whose spans ended before its start give their numbers back; it takes a number given back of its own kind, else a new one. Any number free there is right, and taken in this order the numbers are as many as the spans open at once (intervals coloured in the order they start): time n log n for the two sorts and the maps, memory one span and one number for each slot. |
| `given back` | 682 | The slots whose spans end before point lo give their numbers back, each to the numbers free of its kind. Each began before lo, so it took its number already. |
| `number freed` | 687 | — |
| `number taken` | 691 | A number of the kind asked: one given back, else a new one. |
| `free of` | 697 | The numbers free of a kind. |
| `free kept` | 701 | The numbers free of a kind are cs from now on; another kind with the same key keeps its own. |
| `stmts met` | 708 | The statements of a list in their order, each two points further: what it reads is met at the first, what it sets at the second. |
| `branch met` | 712 | The statements of a branch, which not every path that comes to the statement around them goes through. |
| `stmt begun` | 720 | The point of the next statement, and what it counts: the walk meets the statements in the order they were counted in, each once, which the verifier asks (`housing faults`). |
| `stmt met` | 729 | One statement: the slots it reads, then the slot it sets; the branches of an `If` one after the other; a `SetOr` sets its slot, then its `rest` is a branch, so what `rest` reads lies in another home; the body of a `Repeat` as a region. |
| `repeat met` | 755 | The body of a repeat, with a region of its own open around it, from the point of the repeat to the last point of its body. A slot met only in it is met in every repeat around it too. |
| `innermost met` | 762 | The slots met in the innermost open region. |
| `move noted` | 768 | A move, noted at its point for `move joined`, before the slot it sets is met. |
| `jump noted` | 772 | A jump to label l, at the point after its statement's. |
| `jumps landed` | 779 | The end of a block: the jumps to it land here, and what follows reads after them as after the statement before it. One back to the start of a repeat never lands so: what it leads to stands before it. |
| `old value over` | 785 | The point after which nobody needs the value slot k holds before the statement at hand sets it: the last that names k; the last jump that has not landed, which could take a path to a statement that reads it; and the start of the branch the statement is in, past which the other branch may read it. |
| `call met` | 795 | A call: what it reads, its point, by what it leaves of the registers of who calls it, the slot of its result. |
| `point called` | 804 | The point p of a call put with those that keep the registers, or with the others; nothing lives past one the run ends in. |
| `slots read` | 810 | — |
| `operand met` | 813 | — |
| `slot set` | 819 | — |
| `gap noted` | 823 | The gap of a slot met before that ends where the statement at hand sets it. |
| `slot met` | 831 | Slot k met at a point, read (True) or set: its span takes the point, and each open region where it was not met yet marks how it was met first. |
| `first met` | 835 | — |
| `region spanned` | 842 | A region closed: each slot live at its start, met before it or read in it before it is set, lives through all of it. |
| `head live` | 845 | — |
| `span widened` | 851 | — |

When you change a function, change its row.

**Why a home for each slot, in one pass of L.** A slot was a word of the frame, and the encoder wrote each statement by itself: its operands from memory into two scratch registers, its result back to memory. A turn of a loop took five to ten times the instructions of LLVM's (a character compared 127 against 17, FINDINGS E688). What was missing was a fact, not faster templates: which slot lies in which register. The pass gives it once, from the registers a generator says it offers (common/target, `registers offered`), and every reader of L reads it with one function (`home at`). LLVM and WebAssembly choose registers themselves and offer none, so the same pass gives them words, as before. Not chosen: a pass over the instructions of x86-64 after selection, since each target would need its own and it would have to find again what L says; a graph of the slots alive together, whose size is the square of the slots alive at once (FR-COMP-047 point 11); registers chosen statement by statement as they are written, which a loop spoils at its second turn.

**Why the slot read least goes to the frame.** When every register is taken, one slot has to lie in memory. The usual choice by spans is the one whose span ends last, which in a loop is the very value the loop works on. A read is counted eight times for each `Repeat` around it, so what an inner loop reads outweighs what is only carried across it. A register a call keeps costs a store and a load in its function, so it is taken for a slot read more than twice, or when the function saves it already.

**Why a statement has two points.** A statement reads before it sets, so the slot it sets may take the register of one read there for the last time. With one point the two spans met and `k = j + 1` always took two registers. A call stands at its first point: what it reads may lie in a register the call changes, and so may its result.

**Why a move joins two slots only past `old value over`.** `t = k - 1; k = t` can be done in the register of k when nobody reads the old k once t is made. The spans cannot say it, since the span of k covers the whole loop. Three points do: the last statement that names k, the last jump (a path that leaves there may read k after), and the start of the list the move is in (the other arm of a choice may read k). Past the greatest of them the old value is dead.

**Why the homes have a verifier.** A slot in a wrong register gives a wrong result and no fault. `housing faults` walks the function again, now by its new numbers, and says two slots alive at once in one register, a slot alive across a call in a register the call changes, a register the target does not offer, and a slot with no home. The encoder says them with the faults of the assembler, so such a program is not built.

**Why the slots take numbers by spans.** Two slots may share a number when their values are never live at once. The walk meets the statements in their order and gives each slot one span: the first and the last point where it is set or read; the two branches of an `If` are numbered one after the other. Every jump but `Again` goes forward, so on any path a value lives between its set and its read, inside its span. A `Repeat` is a region: a slot live at its start (met before it, or read in it before it is set) lives through all of it, since `Again` takes the walk back to the start; each repeat marks how each slot met in it was met first, and the regions widen the spans once the walk ends. Two slots that may not share have spans that meet. The slots are then taken in the order their spans start; before each, the slots whose spans ended before its start give their numbers back (a second list, the slots in the order their spans end), and it takes a number given back of its kind, else a new one. Taken in this order, any free number is right and the numbers are as many as the spans open at once. Memory is one span and one number for each slot; time is n log n, the two sorts and the maps (FR-COMP-047 point 11). Not chosen: the least free number for each slot, from the numbers the open spans hold, which costs the slots times the spans open at once (25 million steps for 5 000 values all live together). Not chosen: the table of the pairs that clash (a map of maps), which was the square of the slots, 194 s and 2.2 GB for a function of 5 000 values read after a loop. Not chosen either: a number given where a slot becomes live in the walk, which needs the numbers of the slots live there at each point and gives the same result. Not chosen: the set of live slots carried backward through the statements, with what is live at each label found by rounds; the join of two branches and the spans taken at each end of a branch cost the live slots at every `If`, the square of the values (stages 7 to 9 took 2.8 s at 400 values, 12 s at 800), and a span from the first to the last event already covers what that set gave. A span covers the gaps between two lives of a slot, so the frame may be a little larger than with the pairs, and never wrong.

**Why a read in what stands aside counts for nothing, and a call there takes no register from the straight code** (FINDINGS E815). The registers are given by how often a slot is read. A read few runs come to is one more reason to keep a value in a register that every run pays for. So the walk reads an `Aside` and the `rest` of a `SetOr` with a weight of 0 (`aside met`): the slot still lives there, and its home is right there. The points of the calls are two lists (`CallPoints`): a slot across an ordinary call takes a register that call keeps, and a slot across a call that stands aside only may take any register such a call spares (`rf_spared` of common/target), which cost its function nothing to use. The verifier of the homes asks by the same function (`lost held`). Not chosen: the lost registers saved around the call by the code that calls. They are saved by the entry, once, in the runtime, and not in each place of each program. Not chosen: a slot split in two, one part for the straight code and one for the call. It is a second way of giving homes, for what a rule of calling already gives.

**Why the `Aside` saves what the entry does not keep** (`saved aside`; design 07, FINDINGS E807). The rule by which the entries keep registers keeps those of words and none of reals. A real alive across such a call would then live in the frame, and every round would pay a load and a store for a call no round makes. So the homes are given as if the call were not there (`slots housed`), and then the statement of the call is written with a copy to a word of the frame before it and one back after it, for each register that holds a value across it. A register has one such word in the function, since no two values alive at once lie in it. So a call saves at most the registers there are, whatever is alive. Not chosen: the saves first and the homes after them, as in 1.1.68.179. The homes were not known, so every Real alive was saved, also those of the frame: with r of them and n such calls, r times n moves (FINDINGS E847). This is the only place where the homes add statements. They are plain moves between slots, so the selection, both ways of writing and the verifier read them as any other. The verifier asks it again on its own (`aside faults`): each slot of such a kind alive across such a call is saved before it and put back after. Not chosen: an entry that keeps the registers of reals too. No rule of LLVM does it at a price an entry can pay, sixteen registers saved at each call. Not chosen: the reals in the frame when such a call is in their span. It was so until this version, and it is the straight path that pays for the side one.

## `lib/back/lir/occupied.ridgun` (260 lines)

The verifier of the homes of slots (07, the home of a slot): one walk of the function forward, as it runs, that holds for each register of the target the slot whose value lies in it. A slot read from a register that does not hold it on every way there is a fault: another slot was written there, or a call changed the register. It reads the statements, the homes, the registers of the target and what each entry leaves of them, and nothing of what the pass that gave the homes worked out (spans, gaps, what a call saves), so a fault of that pass is not repeated here. Where ways meet, a register holds a slot when it does on every way. At the start of a repeat the ways back are not known yet: what a register holds there is a meeting, a number, and holds when each way back brings the same slot. So the body is walked once: what is read by a meeting is noted, and at the end the meetings that do not hold, and those that take from them, are found in one go (`lost through`). Time: the statements, and at each place where ways meet the registers there are for each way. A word a call saves in (`SavedIn`) is held as a register is, and a move to it or from it carries what the place it reads holds: no call empties one, so a register is given back what lay in it, and one given another's is refused where it is read. A word that is the home of slots is not followed: there may be as many as there are values alive at once, and holding each where ways meet costs one by the other. What a place holds, a register or a word a call saves in: the value of a slot, for certain (`by` is 0), or when meeting `by` holds. A way the function runs, at a point: it has ended, or goes on with what each place holds, by its number (`place number`).

| Function or type | Line | What it does |
|---|---|---|
| `Tenant` | 26 | What a place holds, a register or a word a call saves in: the value of a slot, for certain (`by` is 0), or when meeting `by` holds. |
| `Way` | 29 | A way the function runs, at a point: it has ended, or goes on with what each place holds, by its number (`place number`). |
| `Tenancy` | 34 | The walk: the way at the point; the ways that jump to each label; the number of the next meeting; for each meeting those that hold only when it does; the meetings that do not hold; what is read by a meeting, as what is said when it does not hold; what was read of a register that holds no such value. |
| `Housed` | 37 | What the walk reads: the entries of the runtime, the registers offered, and the home of each slot. |
| `housing faults` | 40 | What the homes of a function break: a slot with no home, a register the target does not offer, a slot read from a register that does not hold it. |
| `home faults` | 51 | What the home of slot k breaks by itself. |
| `lost through` | 58 | The meetings that do not hold: those of a list, and each that takes from one of them. |
| `place number` | 65 | The number of the place a home is, when what lies in it is followed: a register of either kind, a word a call saves in. |
| `place of slot` | 73 | The place slot k lies in, by its number. |
| `is saving` | 79 | Whether slot k is a word a call saves in. |
| `params held` | 85 | What the registers hold as the function starts: its parameters; of two in one register neither is known to lie there. |
| `param alone` | 90 | — |
| `stmts passed` | 95 | — |
| `stmt passed` | 99 | One statement, when a way comes to it. |
| `saves or puts back` | 106 | Whether a statement is a move to a word a call saves in, or from one. |
| `value carried` | 113 | What the places hold after such a move: the one it sets, what the one it reads held. A word gives back what was saved once, so what a register is given back was saved since the last time. |
| `word given back` | 122 | — |
| `stmt run` | 126 | What a statement whose operands were asked makes of the way that comes to it with `held` in the registers. |
| `operand asked` | 153 | An operand read: a slot in a register, which must hold it. A word a call saves in is the home of no value to read. |
| `slot housed` | 168 | What the registers hold once slot k is set. |
| `slot emptied` | 174 | The same when what was written in the place of slot k is no value of it. |
| `way called` | 180 | The way after a call that leaves of the registers what `after` says, and sets a slot when it gives one. |
| `result housed` | 186 | — |
| `files changed` | 190 | What the registers hold without those of each file that `which` gives. |
| `way jumped` | 194 | A way that jumps to label l. |
| `way beside` | 198 | The statements of a second way that starts as `from` says, and where it meets the first, which stands at `one`. |
| `ways met` | 205 | The way that goes on where some meet: none when each has ended; with a slot in a register when every way that comes has it there. |
| `way registers` | 211 | — |
| `tenants met` | 218 | Register r, which holds t on one way: it holds the slot from here on when it does on the others, by the meeting they all have it by, or by one more that takes from those of each. |
| `tenant alike` | 227 | By what register r holds slot k on a way, when it does. |
| `tenant put` | 232 | — |
| `meeting made` | 238 | One meeting more, which holds only when each of those given does. |
| `repeat opened` | 244 | The start of a repeat: each register that holds a slot holds it by a meeting of its own, numbered in the order of the registers. |
| `repeat closed` | 249 | The end of a repeat with label l, whose meetings are numbered from `first` in the order of what the registers held before it: each holds when every way back brings the slot it was made for. |
| `meeting asked` | 255 | Meeting m, that register r holds the slot of t, asked of a way back. |

## `lib/back/lir/sharing.ridgun` (78 lines)

The verifier of the numbers slots share (07, the home of a slot): the pass gives one number, a word of the frame or a slot of a tool, to several slots whose values are never alive at once. Here the function is walked as it was written, each slot under a name of its own, beside the number each got. What it asks is enough, and needs no set of values alive at any point. Take the statements in the order they are written, and the slots of one number in the order they are named in. They stand in turns: once another slot of the number is named, one named before never is again; and no turn starts inside a repeat that the slot before it was carried into, named before the repeat and in it. Then no slot is written over while its value is still to be read. For a path goes on in the order of the statements, but where it comes round in a repeat. Between a set of a slot and a read of it on a path with no such way back lie only statements between the two, which are of its turn. On one with a way back, the slot has a value where the repeat starts and is read past there with no set between: then it was set before the repeat, since each slot is set before it is read on every path (the verifier of L) and the first round is such a path; so the whole repeat is of its turn when it is read in it, and when it is read only after it, the turn holds the repeat too. It reads the statements and the numbers, and nothing of what the pass worked out (spans, regions, gaps). Time: a few searches for each slot a statement names. The walk: the point it is at; the repeats open around it, by the points they started at; the slot whose turn it is under each number; the points each slot was first and last named at; what breaks the rule, the last first. What the numbers given to the slots of a function break. A slot with none keeps its own.

| Function or type | Line | What it does |
|---|---|---|
| `Turns` | 24 | The walk: the point it is at; the repeats open around it, by the points they started at; the slot whose turn it is under each number; the points each slot was first and last named at; what breaks the rule, the last first. |
| `turns broken` | 27 | What the numbers given to the slots of a function break. A slot with none keeps its own. |
| `turns walked` | 32 | — |
| `turn walked` | 36 | One statement: what it reads, then what it sets, then the statements inside it, those of a repeat with its start open around them. |
| `slot read` | 45 | — |
| `name met` | 52 | Slot k named at the point of the walk: in its own turn, or first of a turn that ends the one of another slot of its number. |
| `turn begun` | 63 | — |
| `turn broken` | 67 | What is wrong with a turn of slot k after one of slot j. |
| `carried round` | 74 | Whether a slot was named before the start of a repeat that is still open, and named again in it. |
