# select.ridgun: function reference

Stage 10, the selection of code (07): one walk over the statements of a function of L that every encoder shares; what a target writes for each operation is a value of `TargetCode T`, a record of functions (x86.ridgun gives the one of x86-64). The labels of the structured control of L become numbers: the end of block l is 4l, the head of repeat l 4l+1, the second arm and the end of the n-th `If` 4n+2 and 4n+3, so no two meet. Linear in the statements.

## `lib/back/gen/select.ridgun` (130 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `Frame` | 25 | The frame of a function: its parameters, its slots, the rule it is called by. |
| type `Callee` | 29 | What a call reaches: a function by its symbol and its rule, or the code at the address a word holds (the second entry of a function value, by `value conv`). |
| type `TargetCode` | 40 | What a target gives: an operand into scratch register 0 or 1; scratch 0 into a slot; scratch 0 given scratch 0 and 1 by an operation or a comparison (1 or 0); scratch 0 given the word at scratch 0 and a number of bytes; the word at scratch 0 and a number of bytes given scratch 1; a jump to a label, and one taken when the comparison of scratch 0 with scratch 1 does not hold; and by its calling rule, the start of a function, a call, a return, a call in the last place, a stop. |
| type `Selected` | 43 | The items made so far and the number of the next `If`. |
| `block end label` | 47 | The labels of a function: the end of a `Block` and the head of a `Repeat` by the number of their label of L, the second arm and the end of an `If` by its number; four numbers apart, so no two meet. |
| `repeat head label` | 50 | The label of the head of `Repeat` l of L: 4l+1. |
| `if other label` | 53 | The label of the second arm of the n-th `If`: 4n+2. |
| `if end label` | 56 | The label after the n-th `If`: 4n+3. |
| `frame of` | 60 | The frame of a function of L. |
| `selected fn` | 64 | The instructions of a function: its start, then its statements. |
| `stmts selected` | 70 | Every statement of a list in order, each through `stmt selected`. Linear in the statements. |
| `emitted` | 73 | The items of code added after those selected so far. |
| `placed label` | 76 | A label placed after the code selected so far. |
| `element placed` | 81 | The address of the element at index i past address b, into scratch 0: b itself at index 0, else the index times the bytes of an element, added to b. |
| `two put` | 87 | Two operands into scratch 0 and 1. |
| `stmt selected` | 90 | One statement of L as code of the target: each of the 13 kinds of statement by the operations of `TargetCode`. |
| `set code` | 111 | The word a `Set` gives, into scratch 0. |
| `if selected` | 125 | An `If`: when the comparison does not hold, a jump to the second arm; the first arm ends with a jump over the second. |

When you change a function, change its row.

## Elements and scalar operations

**Why.** `TargetCode` has a field for each new form of L: an element read and written in the bytes of its kind (`tc_load_elem`, `tc_store_elem`), and a row of the table of scalar operations at a kind (`tc_scalar`); the selection gives each the same registers as the word forms, so a target writes them as it writes `Load`, `Store` and `Op`. A row the target lacks has been expanded before (`back/lir/expansion`), so `tc_scalar` sees only rows of `scalar rows`.

| Function or type | File | Line | What it does |
|---|---|---|---|
| `TargetCode` | select.ridgun | 39 | What a target gives: an operand into scratch register 0 or 1; scratch 0 into a slot; scratch 0 given scratch 0 and 1 by an operation or a comparison (1 or 0); scratch 0 given the word at scratch 0 and a number of bytes; the word at scratch 0 and a number of bytes given scratch 1; a jump to a label, and one taken when the comparison of scratch 0 with scratch 1 does not hold; and by its calling rule, the start of a function, a call, a return, a call in the last place, a stop. For the elements of tensors: scratch 0 given the element of a kind at scratch 0 and a number of bytes; that element given scratch 1; scratch 0 given scratch 0 and 1 by a row of the table of scalar operations the target has (common/target, `scalar rows`: back/lir/expansion wrote every other row as words before). |
