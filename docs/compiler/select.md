# select.ridgun: function reference

## `lib/back/gen/select.ridgun` (208 lines)

Stage 10, one table of selection (07): the statements of a function of L become the instructions of a target, written once over a small description each target gives (`TargetCode`). `Block`, `Repeat` and `If` become labels and jumps here; what a target gives is a value set, a word stored, a test and a jump, and its calling rule. A slot is read and set where it lies (`Home`, back/lir/homes): a register of the target or a word of the frame, which the frame says (`home at`). A new statement of L is one case here and nothing in a target, unless it needs a new operation. The frame of a function: its parameters, the home of each slot, the words of the frame its slots take, the kept registers it uses, the words of its block (`FrameBlock` of L), the rule it is called by, whether it calls and goes on after, and the most operands it hands to a call in the last place. What a call reaches: a function by its symbol and its rule, or the code at the address a word holds (the second entry of a function value, by `value conv`).

| Function or type | Line | What it does |
|---|---|---|
| `Frame` | 27 | The frame of a function: its parameters, the home of each slot, the words of the frame its slots take, the kept registers it uses, the words of its block (`FrameBlock` of L), the rule it is called by, whether it calls and goes on after, and the most operands it hands to a call in the last place. |
| `Callee` | 31 | What a call reaches: a function by its symbol and its rule, or the code at the address a word holds (the second entry of a function value, by `value conv`). |
| `TargetCode` | 39 | What a target gives, each in the frame of the function: a slot given the value of an expression; a word stored at an address; an element stored; a jump to a label; a jump to a label taken when a comparison is what the truth says; a slot given a sum, a difference or a product and a jump to a label taken when "it fits 64 bits" is what the truth says; and by its calling rule, the start of a function, a call, a return, a call in the last place; a stop. Each reads every operand before it sets a home, since the last value a home held may be one of them (back/lir/homes). |
| `Selected` | 43 | The items made so far, the number of the next `If`, and whether a path reaches the end of the items: known as they are made, so no arm is read again to its last statement at each `If` around it. |
| `block end label` | 47 | The labels of a function: the end of a `Block` and the head of a `Repeat` by the number of their label of L, the second arm and the end of an `If` by its number; four numbers apart, so no two meet. |
| `repeat head label` | 50 | — |
| `if other label` | 53 | — |
| `if end label` | 56 | — |
| `frame of` | 60 | The frame of a function of L, its slots in their homes; `kept` are the registers a call keeps. |
| `in frame` | 66 | — |
| `call site` | 73 | A call the function goes on after: a call in the last place of a function of the C rule is one, as its frame cannot be handed on. |
| `count handed` | 95 | — |
| `home at` | 103 | The home of slot k. A slot with none lies nowhere: no instruction can name it, and the target refuses the function there, beside what the verifier of the homes says (back/lir/homes). |
| `selected fn` | 107 | The instructions of a function: its start, then its statements. |
| `stmts selected` | 112 | — |
| `emitted` | 115 | — |
| `placed label` | 118 | — |
| `way closed` | 122 | Items no path goes on after: a jump, a return, a stop. |
| `stmt selected` | 125 | — |
| `if selected` | 149 | An `If`. An arm that is one jump, or nothing, is no code of its own: the test jumps where it goes. Else a jump to the second arm when the comparison does not hold, and one over it at the end of the first, unless no path reaches that end. |
| `fit selected` | 167 | A `SetOr`: when its `rest` is one jump, the operation jumps there; else over it, when the result fits. |
| `jump of` | 176 | Where the statements jump when they are one jump. |
| `arm closed` | 183 | The jump over the second arm, when a path reaches the end of the first. |
| `WordFrom` | 190 | A word on its way into a register: from a register, or from anything else, which no move changes. |
| `RegMove` | 192 | — |
| `move asked` | 195 | The operand of a call and the register its rule passes it in, as a move. |
| `word home` | 201 | The register of words an operand lies in. |
| `moves ordered` | 214 | The moves in an order in which none writes a register another still reads. One whose register no other reads goes next; when there is none, the moves left stand in rings, and one ring is opened: the register its first move writes is kept in `spare`, which those that read it read from then on. A ring opened is at its end before the next one is met, so one spare register is enough. Time: the square of the moves, which are no more than the registers of a calling rule. |
| `moves taken` | 217 | — |
| `spare read` | 223 | — |

When you change a function, change its row.

**Why a target gives whole statements and not steps through two scratch registers.** `TargetCode` had an operand into scratch 0 or 1, scratch 0 into a slot, and an operation between them, so no target could say `add rbx, 5`. Now it gives a slot its value (`tc_set`) with the operands as L writes them, and chooses the form by where each lies. What is the same on every target stays here: the labels, the shape of an `If`, and the moves done at once.

**Why an arm that is one jump has no code.** The head of nearly every loop is `If c [Leave l] []`. Written as an arm it is a test, a jump over, a jump out: two jumps a turn. The test can jump where the arm goes.

**Why the moves of a call are ordered here.** The operands of a call go into the registers of its rule, and an operand may lie in the register of another. `moves ordered` writes first the registers nobody still reads and opens each ring with one spare register. Not chosen: every operand through the stack, two memory accesses each.

**Whether a path reaches a point is said by the walk** (FINDINGS E769). The jump over the second arm of an
`If` is written only when a path reaches the end of the first. The walk that writes the arm knows it when it
gets there (`sel_open`): a jump, a return or a stop closes the path, a label opens it, and after an `If` it is
open when either arm left it so. Not chosen: a function that reads the arm down to its last statements (it was
so): asked at each `If` of a chain of n, it reads the chain n times.
