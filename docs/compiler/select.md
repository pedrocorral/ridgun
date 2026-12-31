# select.ridgun: function reference

## `lib/back/gen/select.ridgun` (208 lines)

Stage 10, one table of selection (07): the statements of a function of L become the instructions of a target, written once over a small description each target gives (`TargetCode`). `Block`, `Repeat` and `If` become labels and jumps here; what a target gives is a value set, a word stored, a test and a jump, and its calling rule. A slot is read and set where it lies (`Home`, back/lir/homes): a register of the target or a word of the frame, which the frame says (`home at`). A new statement of L is one case here and nothing in a target, unless it needs a new operation. The frame of a function: its parameters, the home of each slot, the words of the frame its slots take, the kept registers it uses, the words of its block (`FrameBlock` of L), the rule it is called by, whether it calls and goes on after, and the most operands it hands to a call in the last place. What a call reaches: a function by its symbol and its rule, or the code at the address a word holds (the second entry of a function value, by `value conv`).

| Function or type | Line | What it does |
|---|---|---|
| `TargetCode` | 33 | What a target gives, each in the frame of the function: a slot given the value of an expression; a word stored at an address; an element stored; a jump to a label; a jump to a label taken when a comparison is what the truth says; a slot given a sum, a difference or a product and a jump to a label taken when "it fits 64 bits" is what the truth says; and by its calling rule, the start of a function, a call, a return, a call in the last place; a stop. Each reads every operand before it sets a home, since the last value a home held may be one of them (back/lir/homes). |
| `Selected` | 51 | The code made so far: the straight items, those written after them, and which of the two is being written; the number of the next `If`; whether what was written last goes on to what comes next; the jump that ends it, not written yet; the labels placed at this point, not written yet; and how many jumps go to each label: one nobody goes to is not placed, and what stands after it is reached by no path and is not written. |
| `block end label` | 63 | The labels of a function: the end of a `Block` and the head of a `Repeat` by the number of their label of L, the second arm and the end of an `If` by its number; four numbers apart, so no two meet. |
| `repeat head label` | 66 | — |
| `if other label` | 69 | — |
| `if end label` | 72 | — |
| `selected fn` | 78 | The instructions of a function: its start, its statements, then those that stand aside. A path that comes to the end of the statements, which the verifier of L finds none has, stops there: what is written after is another path's. |
| `stmts selected` | 85 | — |
| `reached here` | 89 | Whether a path comes to this point: from what was written last, or from a jump to a label placed here. |
| `items put` | 93 | Items put at the end of the code being written. |
| `settled at` | 99 | The jump held back written, then the labels of this point: what comes next is written after them. |
| `emitted` | 109 | Instructions at this point; where no path comes none is written. |
| `placed label` | 150 | Label l at this point: a jump to it held back is not written and falls here; it is placed when another goes to it. |
| `head placed` | 161 | The head of a `Repeat`: a label the jumps of its body go to after it is placed, at the start of a line of code. The same loop then lies the same way in the lines wherever it stands, and costs the same (FR-COMP-047 point 12). |
| `way closed` | 116 | Instructions no path goes on after: a return, a stop. |
| `went to` | 120 | A jump to label l, held back: what comes next is written after it, unless that is where it goes. |
| `aimed at` | 126 | One jump more that goes to label l. |
| `asked at` | 130 | A test at this point, which jumps to label l on one of its ways. |
| `still asked` | 136 | What a test still asks at this point: all of it where a jump comes here too, for that path did not run the instruction written last. |
| `last written` | 142 | The item written last where the code is being written; none before the first. |
| `stmt selected` | 167 | One statement of L as instructions of the target, after those selected so far. |
| `aside selected` | 191 | What stands aside, written by `made`. Where only jumps come to it, it goes after the straight code: the labels of this point are its own, and at its end it jumps back to a label placed here in their stead. Where the code before goes on to it, or in what is aside already, it stands where it is. |
| `if selected` | 203 | An `If`. An arm that is one jump is no code of its own: the test jumps where it goes. Else the test jumps to the second arm, and the first goes on to what follows both; the arm written first is the one with something to run on the straight way. |
| `fit selected` | 217 | A `SetOr`: when its `rest` is one jump, the operation jumps there when the result does not fit; else to `rest`, which stands aside. |
| `ways selected` | 226 | Two ways of a test numbered n that went to the second or goes on to the first, both going on after them. |
| `jump of` | 233 | Where the statements jump when they are one jump. |

When you change a function, change its row.

**Why a target gives whole statements and not steps through two scratch registers.** `TargetCode` had an operand into scratch 0 or 1, scratch 0 into a slot, and an operation between them, so no target could say `add rbx, 5`. Now it gives a slot its value (`tc_set`) with the operands as L writes them, and chooses the form by where each lies. What is the same on every target stays here: the labels, the shape of an `If`, and the moves done at once.

**Why an arm that is one jump has no code.** The head of nearly every loop is `If c [Leave l] []`. Written as an arm it is a test, a jump over, a jump out: two jumps a turn. The test can jump where the arm goes.

**Why the moves of a call are ordered here.** The operands of a call go into the registers of its rule, and an operand may lie in the register of another. `moves ordered` writes first the registers nobody still reads and opens each ring with one spare register. Not chosen: every operand through the stack, two memory accesses each.

**Whether a path reaches a point is said by the walk** (FINDINGS E769). The jump over the second arm of an
`If` is written only when a path reaches the end of the first. The walk that writes the arm knows it when it
gets there (`sel_open`): a jump, a return or a stop closes the path, a label opens it, and after an `If` it is
open when either arm left it so. Not chosen: a function that reads the arm down to its last statements (it was
so): asked at each `If` of a chain of n, it reads the chain n times.

**Why no jump goes to what follows it, by the walk and not by a pass after it** (FINDINGS E815). A jump is held back (`sel_going`) until something is written after it. When the next thing is the label it goes to, it was no jump. The labels of a point are held back in the same way (`sel_here`), and one no jump goes to is not written, so what comes after it is known to be reached by no path. Every form of choice is written by the same three words, a jump, a label and a test, and none of them asks which arm is empty. Not chosen: a pass that takes out jumps from the items. It would read again what the walk knew.

**Why what stands aside is a second list of items.** `aside selected` writes an `Aside`, and a stop, to `sel_late`, which comes after the straight code of its function. The test before it jumps there, and it jumps back. The code every run goes over is then in one piece. Where the straight path itself goes on into it, it stands where it is: two jumps would be more than none. What is aside already goes no further. The arm of an `If` written first is the one that does not stand aside.

**Why a call that keeps the registers makes no frame** (`call site`). A frame is made for what a call may change and for its arguments on the stack. This call does neither, so a function of one sum is its operation, a jump and its return.

## `lib/back/gen/compose.ridgun` (85 lines)

Stage 10 (02, 07, 14 §4): the words of a program as code, by one of three generators, each with an entry of its own, as what each gives has a type of its own: an encoder an object (`machine code`), LLVM the text of one part after another (`ll modules`), WebAssembly bodies whose numbers are places in the module of the runtime (`web bodies`). Each gives every slot a home first, in the registers it offers.

| Function or type | Line | What it does |
|---|---|---|
| `machine code` | 32 | The object of a program that starts at `m`, by the encoder of a processor: the one place that asks which. |
| `coded program` | 38 | The data are taken out first, so each function is let go as soon as it is in bytes. |
| `function code` | 44 | A function in bytes, its slots in the registers of the encoder. |
| `faults of homes` | 48 | What the homes of a function break: what the verifier of L finds in them, then what the pass that gave them asks of itself. |
| `native items` | 52 | The instructions of a function whose slots have homes. |
| `native text` | 56 | The text of stage 10 by an encoder, a function after another. |
| `ll modules` | 61 | The texts of a program for LLVM, one for each part and then the start, which makes the choices of them all. Each is given to `hand` with its number as soon as it is written and the functions of its part are let go, so one text is held at a time; what `hand` gives of each is given, the start first. |
| `part written` | 70 | The text of a part: these functions and these data, and what `more` puts to the module they make. |
| `loops taken` | 74 | A function and those made of its loops, when they stand apart. |
| `function housed` | 80 | A function as LLVM writes it: its loops taken out, then a home for every slot of each; LLVM offers no register, so each is a word of the frame. |
| `web bodies` | 88 | The functions of a program for WebAssembly, at their places in the module of the runtime, the start last. |

## `lib/back/gen/frames.ridgun` (189 lines)

The frame of a function of L as a generator of machine code sees it (07): the home of each slot, where an operand lies, what a call reaches, and the moves that hand its arguments on, in an order that loses none. A file of types (09 §9): the selection and each target ask it, and it knows no instruction. The frame of a function: its parameters, the home of each slot, the words of the frame its slots take, the registers of words its slots lie in, those of them it keeps for its caller, the words of its block (`FrameBlock` of L), the rule it is called by, whether it calls what may change the registers and goes on after, the most operands it hands to a call in the last place, and how many arguments come in registers.

| Function or type | Line | What it does |
|---|---|---|
| `Frame` | 23 | The frame of a function: its parameters, the home of each slot, the words of the frame its slots take, the registers of words its slots lie in, those of them it keeps for its caller, the words of its block (`FrameBlock` of L), the rule it is called by, whether it calls what may change the registers and goes on after, the most operands it hands to a call in the last place, and how many arguments come in registers. |
| `Callee` | 37 | What a call reaches: a function by its name and its rule, or the code at the address a word holds (the second entry of a function value, by `value conv`). |
| `frame of` | 41 | The frame of a function of L, its slots in their homes; `kept` are the registers a call keeps, `passed` how many arguments its rule passes in registers. |
| `notes offset` | 52 | The bytes from the block of the frame to its last n words, where the function notes values. |
| `word register put` | 56 | The register of words a home is, put with those met so far. |
| `call site` | 63 | A call the function goes on after, but one that keeps the registers, which needs no frame, as none does a call the run ends in: a call in the last place of a function of the C rule is one, as its frame cannot be handed on. |
| `count handed` | 71 | — |
| `home at` | 79 | The home of slot k. A slot with none lies nowhere: no instruction can name it, and the target refuses the function there, beside what the verifier of the homes says (back/lir/homes). |
| `FrameWord` | 84 | A word of the frame of a function: one of its own, by its number, or the word a stack argument came in, by its place among the stack arguments. Where each lies in memory is the processor's. |
| `Lies` | 88 | An operand as an instruction finds it: in a register of words, in one of Reals, in a word of the frame, a number, or the address of a name; a slot that lies nowhere, by its number. |
| `lies in` | 90 | — |
| `slot lies` | 98 | Where slot k lies: a word of the frame is one to the machine, the home of a value or what a call saves in. A parameter that comes on the stack and has a word of the frame for its home stays in the word it came in, which is the function's own. |
| `came read put` | 108 | The words of stack arguments operands are read from, by their places, with that of one more. |
| `lies in words` | 114 | Whether slot k has a register of words for its home. |
| `callee given` | 120 | The operand the code of a function value is read from. |
| `callee conv` | 126 | The rule a callee is called by: its own, or that of every function value. |
| `code asked` | 132 | The code of a function value as one more operand, of register r. |
| `WordFrom` | 136 | A word on its way into a register: from a register, or from anything else, which no move changes. |
| `RegMove` | 138 | — |
| `move asked` | 141 | The operand of a call and the register its rule passes it in, as a move. |
| `word home` | 147 | The register of words an operand lies in. |
| `moves ordered` | 159 | The moves in an order in which none writes a register another still reads. One whose register no other reads goes next; when there is none, the moves left stand in rings, and one ring is opened: the register its first move writes is kept in `spare`, which those that read it read from then on. A ring opened is at its end before the next one is met, so one spare register is enough. Time: the square of the moves, which are no more than the registers of a calling rule. |
| `moves taken` | 162 | — |
| `spare read` | 171 | — |
