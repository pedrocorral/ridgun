# settled.ridgun: function reference

## `lib/back/lir/settled.ridgun` (627 lines)

What the words of a function are worth, for a generator whose code no tool reads again (the encoder of x86-64): a pass of L between the words an operation is written in and the homes of the slots. Layout writes each step of M by itself: the truth of a comparison made a value and then compared, a number tagged and untagged, a division that asks its divisor. Read one after the other, most of it is known, and here it is worked out once, by what each word is and never by the shape of a statement. The walk gives each value a name of its own, the slot that held it and how many times that slot had been set, so what is known of a value never grows false: when its slot is set again the value has no slot, and a statement that would read it keeps the words it had. What a slot holds after an `If`, a `Block` or a `Repeat` is what it held before, unless one of its statements sets the slot; what a `Repeat` sets is unknown from its start, as `Again` comes back there. An operation on what a `Repeat` does not set is done once, before it (`steady now`), and at the end the values no statement needs are not made (`needless dropped`). Not chosen: a rule in layout for each pair of steps, which holds for the pair and not for the next one, and which LLVM and the engines of WebAssembly do by themselves; the same pass for their code, which would pay for it at every build and gain nothing. Time: a look into a map for each operand, and for a `Repeat` one for each slot set in it.

| Function or type | Line | What it does |
|---|---|---|
| `Worth` | 33 | What a word is worth: a number; the address of a name; or a value a slot held, by the slot and how many times it had been set, with what its numbers can be, when that is known, and how it was made. |
| `Making` | 37 | How a value was made: by an operation on two values, by a comparison (1 or 0), or in a way nothing is told of: read from memory, given by a call, a parameter. |
| `Given` | 40 | What an expression gives: a value there was, or a new one. |
| `Verdict` | 43 | What a comparison says: the same on every run, or the comparison that is left of it. |
| `Settling` | 48 | What the walk knows at a point: the worth of each slot and how many times it had been set when it got it, how many times each slot is set so far, the next slot of none, the innermost `Repeat` around the point, if one is, and whether a path reaches the point. |
| `Round` | 51 | A `Repeat` under the walk: the slots it sets, and the operations that go out of it, the last first. |
| `words settled` | 53 | The pass: the walk from the parameters, of which nothing is known, then the slots nothing needs dropped, then the operations a repeat does not change done before it. |
| `stmts settled` | 61 | Statements by what is known before them, up to the first no path goes on after: nothing reaches what follows it. The arm an `If` surely takes stands in its place, and is walked with what follows it. |
| `arm known` | 70 | The arm an `If` surely takes, when what its two operands are worth decides it. |
| `stmt settled` | 78 | A statement with each operand by what it is worth, and what is known after it. What a slot was worth before a `Block`, a `Repeat` or an `If` is what is asked after it; the counts of the sets go on. |
| `aside settled` | 123 | Statements that stand aside: nothing of theirs is done before the `Repeat` around, where every run would pay it and every round would hold it in a register. |
| `fitting now` | 130 | Whether what is known of two words says that their operation fits 64 bits on every run. |
| `path closed` | 133 | No path reaches the point after this statement. |
| `slot unknown` | 137 | Slot k set once more, to a value nothing is known of. |
| `result unknown` | 140 | The slot a call sets, when it sets one, holds a value nothing is known of. |
| `set settled` | 145 | A slot set: to a value there was, read from the slot or the number it is; else to the operation that is left of its own. A slot set to the value it holds is not set. |
| `sets now` | 159 | How many times slot k is set so far. |
| `slot worth` | 162 | Slot k set once more, to a value of this worth. |
| `held anew` | 168 | A value whose slot was set again, held from here by slot k. |
| `expr kept` | 173 | The expression made anew, else the one written. |
| `steady now` | 181 | An operation of a `Repeat` on numbers and slots it does not set gives one word in every round, so it is done before it, into a slot of its own, and its place in the `Repeat` is a copy of that slot. A division stays: it stands after the test of its divisor. |
| `same each round` | 186 | Whether a value is the same in every round: a number, a name, or held by a slot the `Repeat` does not set. |
| `divides` | 191 | Whether an operation divides, which stops the machine for a divisor of 0. |
| `goes out` | 194 | An operation put among those that go out of the `Repeat` around the point. |
| `went out` | 201 | The operations that went out of a `Repeat`, in their order, where it stands: each goes on out of the `Repeat` around, when that one sets none of its slots, or stays there as one of its statements. |
| `out again` | 207 | An operation that went out of a `Repeat`, where that one stands: out of the one around too, or a statement of it, which then sets its slot. |
| `operand worth` | 214 | What an operand is worth here: what its slot was given, while the slot was not set again since; else a value of its own of which nothing is known. |
| `leaf now` | 223 | The operand that holds a value here: none when its slot was set again. |
| `operand settled` | 230 | The operand that holds the same value and costs least: a number, the first slot that held it, or itself. |
| `slot settled` | 236 | An operand read as an address: a slot stays one. |
| `addr settled` | 242 | An address some bytes past a value: past what that value was made of, when it was a sum with a number. |
| `is near` | 251 | Whether an instruction can say a number of bytes past an address: 31 bits and a sign, on every machine this pass is for. |
| `made how` | 254 | How a value was made; a number and a name were made in no way told of. |
| `element settled` | 261 | The address of an element and its index: an address made of another and an index by the bytes of the element is read as the two, which one instruction adds. |
| `base and index` | 269 | An address made of two values as a slot and the index of an element, when the second is an index by the bytes of the element. |
| `index of element` | 275 | The slot whose value times the bytes of an element is q. |
| `slot now` | 281 | The slot that holds a value here, when one does. |
| `expr worth` | 287 | What an expression gives: a value there was, or a new one with its extent and how it is made. |
| `expr settled` | 306 | The expression as it is written, each operand by what it is worth. A word read at an address made of another and an index is an element of eight bytes, when the element says all that is owed: an element is read where it stands, and no more is said of it. |
| `leave alone` | 327 | Whether what a load says of its word is a leave alone, to read it less often than it stands, which nobody has to take, so a step may drop it. That other threads write the word is what whoever writes the instruction has to know, and no step drops that. |
| `making left` | 333 | The expression that makes a value so, when what it is made of is held here. |
| `worked` | 346 | What an operation on two values gives: the number, when both are; a number second, where the two may change places; a difference with a number as a sum. |
| `turns about` | 356 | Whether an operation gives the same with its operands in the other order. |
| `new value` | 359 | A new value made by an operation, with its extent. |
| `by number` | 366 | An operation of a value and a number, by how the value was made: two sums are one; bits put in and taken out again leave the value; so does a shift there and back of a value that has the room; a mask of bits a value has none past changes nothing. A division of a value not below 0 by a power of two is a shift, and what is left of it a mask. |
| `is count` | 383 | A shift by more than nothing that leaves a word some bits a number of the build can say. |
| `put in zeros` | 387 | Whether the bits of c lie where x surely has none: below the place it was shifted to. |
| `has room` | 393 | Whether a value shifted n to the left is still its number: it has n bits to spare. |
| `not below zero` | 399 | Whether a value is surely 0 or above it. |
| `mask keeps` | 405 | Whether a mask of the low bits holds every bit a value has. |
| `worth extent` | 411 | Between which numbers a value lies, when that is known. |
| `word extent` | 419 | The extent of an operation on 64 bits: of a value nothing is known of, what the operation leaves whatever it was; else what it makes of the ends of the two (`ends worked`). |
| `scalar of word` | 433 | The operation of the table of scalar operations a word operation is; the shift that copies the sign is none. |
| `cond settled` | 449 | The comparison an `If` is left to ask, where its operands are held here; else the one it had. |
| `verdict of` | 460 | What a comparison of two values says; a number goes second, but under `IsBelow`, which has no other way round. |
| `numbers compared` | 467 | A comparison of two numbers; `IsBelow` as numbers without a sign. |
| `lowest word` | 479 | The least word: with its bit turned, words in the order they have as numbers without a sign are in the order they have with one. |
| `turned round` | 482 | The comparison that says the same of its operands in the other order. |
| `opposite` | 493 | The comparison that holds when c does not; `IsBelow` has none in L. |
| `equal asked` | 506 | Whether a value is a number, or is not, asked of what the value was made of: of a value shifted or with bits put in, the number those bits leave, and never when it has others there; of a truth, the comparison itself. |
| `same zeros` | 518 | Whether the bits of n below the place y was shifted to are those of k. |
| `truth asked` | 524 | Whether a comparison holds (`holds`), or does not, asked where its truth x was compared. |
| `by ends` | 531 | What the ends of two values say of a comparison, when they say it for every number between them. |
| `ends compared` | 538 | A comparison of two extents, when it holds for every pair of their numbers, or for none. |
| `sure of` | 549 | True when a comparison surely holds, False when it surely does not. |
| `SlotCross` | 561 | Which slots cross the end of a statement that holds others. The statements stand at points, each before those inside it, as a walk of the tree meets them. A slot is named from its first point to its last; one set inside a statement and named only there holds nothing anybody reads after it, nor from one round of a `Repeat` to the next, since every path of L sets a slot before it reads it (the verifier, back/lir/lir); a parameter is set at the entry, point 0. So most slots of a function cross no end, and a slot set under n statements is met again only at the ends it crosses, never at the n. |
| `slots crossing` | 563 | For each statement that holds others, by its point, the slots set in it that are named outside it too. |
| `named at point` | 570 | Slot k named at a point past every one before it. |
| `list crossed` | 575 | The same through a list of statements. |
| `stmt crossed` | 578 | A statement: a set noted, or the slots of the statements inside that cross its end. |
| `named outside` | 589 | Whether slot k is named at a point that is not past p and up to q. |
| `ValueWalk` | 599 | What the walk that names each value set knows: the point it is at and the slots that cross the end of each statement (`slots crossing`); the value each slot holds, by a number of its own; the next number; the values each is made of; those read by a statement that does more than set a slot; the slots set since the statements around the point began that a statement after them may read, each with its value; and the value of each set an expression alone gives, the last first. |
| `Outside` | 605 | What a statement that holds others needs, once they are walked, of the walk before it: the value each slot holds, the slots set since the statements around it began, and the slots that cross its end. It is taken out before they are walked: the lists of the walk grow at their front, in place, while nobody else has them, and a walk kept whole for after would have each copied at the first value named inside. |
| `needless dropped` | 612 | The statements without the sets whose value nothing needs: a value is needed when a statement that does something reads it, or when a value that is needed is made of it. So a value that only makes itself again is not, nor one whose slot is set again before it is read. A choice left with nothing in either arm goes too. A `SetOr` stays, and with it what runs when its result does not fit: every way to the end of that sets its slot, read after or not. A `SetOr` stays, and with it what runs when its result does not fit: every way to the end of that sets its slot, read after or not. A `SetOr` stays, and with it what runs when its result does not fit: every way to the end of that sets its slot, read after or not. A `SetOr` stays, and with it what runs when its result does not fit: every way to the end of that sets its slot, read after or not. A `SetOr` stays, and with it what runs when its result does not fit: every way to the end of that sets its slot, read after or not. |
| `values named` | 619 | The values of the statements of a list, one after the other. |
| `value named` | 625 | A `Block`, a `Repeat` or an `If` sets a slot on some of the paths through it: after it, and from the start of a `Repeat`, a slot that crosses its end holds a value made of the one before it and of each one set inside. |
| `value numbered` | 652 | Slot k given a new value, made of others. |
| `values held` | 658 | The values slots hold; one no statement has set holds what the function was given. |
| `values asked` | 661 | The values a statement that does something reads, needed whatever follows. |
| `outside of` | 666 | `Outside`, taken out of the walk before the insides of a statement are walked. |
| `insides joined` | 670 | The walk after a statement whose insides leave it at their end or by a jump, from the walk of those. |
| `joins made` | 677 | A new value for each slot that crosses the end of a statement, made of the one it held before it; they alone are the slots set. |
| `joins fed` | 682 | The state after statements with the values `met` for the slots that cross their end: each made of those set inside too, and what each slot holds from there on. |
| `join fed` | 687 | The value a slot holds after such statements, made of one more value set inside them. |
| `only gives` | 693 | Whether an expression does nothing but give its value: an operation on lanes may stop the program. |
| `values needed` | 698 | The values needed: those asked, and all they are made of, each met once. |
| `sets kept` | 706 | The statements that stay, by whether each set an expression alone gives is needed, in the order of the walk; and what is left to say of the sets after them. |
| `set kept` | 711 | One statement of the walk of `sets kept`. |
| `result kept` | 746 | A statement that only gives a value, kept when the next answer says so. |
| `choice kept` | 752 | A choice, unless nothing is left in either arm. |

When you change a function, change its row.

**Why the values and not the statements.** The truth of a comparison is made a value by three statements (a word 1 or 0, shifted, a bit put in) and compared by a fourth. A rule that looks for those four finds them only while nothing stands between them. Here each statement is read once, by what its operands are worth, so any number of steps between two gives the same answer, and a new step of layout needs no new rule.

**Why a value is named by its slot and how many times it was set.** Layout shares its slots among many words of a round. A map from a slot to what it holds would have to look, at each set, for every value made of the old one. A value that says which setting of the slot it is needs no look: when the slot is set again its number differs, and what was made of the old one is still true of the old one.

**Why the pass runs only where registers are offered.** LLVM and the engines of WebAssembly do this work on the code they are given. Done twice, it costs time in each build and changes nothing in the program.

**Why the operations of a repeat go out here and its loads do not.** A load is valid only where its address holds a block, which layout knows and says (`read once`, `Hold`). An operation on numbers is valid anywhere.

**Why what is needed is asked of values and not of slots.** Layout shares a slot among many words of a round, so a slot is needed whenever one of them is. Asked by slot, a tag that only a path to a stop had used stayed in the loop of the characters, three instructions of twenty-one, because its slot held the byte read next. Each set now makes a value with a number of its own. After statements that set a slot on some paths, the slot holds a value made of each one it may be. Not chosen: the slots read ahead, carried backwards through the statements, a set of slots at each point and a second walk for each repeat inside another, more than the code they save on a long function.

**Why a value is joined only where it can be read (FINDINGS E725).** After a statement that sets a slot on some paths, the slot holds one of several values, so it gets a value made of them. Given to every slot set inside, at the end of every statement around it, that is n slots times the statements they stand under: guards 80 deep cost 3.4 times guards 40 deep. A slot is told apart by where it is named: `slots crossing` gives each statement the slots set in it and named outside it, and those alone are joined at its end. A slot named only inside is set before it is read on every path, which the verifier of L holds, so nothing of it is carried, neither past the end nor to the next round of a `Repeat`. A parameter is set at the entry, so it is named there. Not chosen: the statement each slot belongs to, found as the nearest one that holds all its names, a climb for each name where the first and the last point say the same with one look.

**Why nothing leaves what stands aside** (`aside settled`; FINDINGS E815). An operation on what a `Repeat` does not change is done before the `Repeat`. One of an `Aside` would then be done on every run and hold a register through every round. So the walk of an `Aside` has no `Repeat` around it.
