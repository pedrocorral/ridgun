# src/main/ridgun/lib/front/meaning/reader.ridgun: function reference

The leaves of stage 4, the reader of names (10 §6; 1.1.68.72, 08 step 2f, TASK-0191): a row cut at the marks of its operators, the pieces between its pipes, and the operators joined by the levels of one table (common/builtins, `operators`). The decisions are ASSUMPTIONS A77 and A79; the tests are TS-COMP-066. Why the levels are used after the runs are read and not in `cut at marks`, as 10 §2 draws it: a word operator is an operator only where no reading of its run takes it, and it stands below the marks of comparison (FINDINGS E102); building the tree in the cut would need the word operators before any name is read, which docs/lang/spec.md does not allow. Why the tree is generic in its operands and not built of N at once: the leaf is tested on texts, and the operands of N are built by the reader after `operator callee` (10 §4, `read operator`).

| Function or type | Line | What it does | Notes |
|---|---|---|---|
| `Piece` | 26 | A row cut at the marks of its operators: a run of items with no such mark between them, or the operator of a mark and where it is written. | 1.1.68.72 |
| `Piped` | 30 | A row cut at its pipes: the pieces before the first, then each pipe with the pieces after it, up to the next. | 1.1.68.72 |
| `Joined` | 33 | An operand already read, or an operator, in the order of the row: what `join operators` joins. | 1.1.68.72 |
| `Joint` | 37 | The operators of a row joined: an operand; an operator with its operands (none: the operator as a value); the place of an operand that is missing, said in a diagnostic. | 1.1.68.72 |
| `cut at marks` | 44 | The items of a row, cut at each mark the table of operators has; a mark it has not (a word of a list built-in written with marks) stays an item of its run. `marks`: the table of marks by number, as the lexer numbered them. | 1.1.68.72 |
| `pieces of` | 47 | The pieces so far and the run being made, item by item. | 1.1.68.72 |
| `mark number` | 57 | The number of a mark in the table of marks; none for any other item. | 1.1.68.72 |
| `run piece` | 61 | The run being made as a piece, when it has items. | 1.1.68.72 |
| `pipe pieces` | 70 | The pieces of a row told apart at the marks of the operator that joins as the pipe, the lowest: what is before the first pipe, and what each pipe gives its form to (FR-COMP-014 point 3, `pipe form`). A pipe with nothing before it or after it is said there. | 1.1.68.72 |
| `piped of` | 73 | The pieces before the first pipe. | 1.1.68.72 |
| `afters of` | 80 | The pieces after each pipe, up to the next. | 1.1.68.72 |
| `is pipe` | 87 | Whether an operator joins as the pipe. | 1.1.68.72 |
| `said sides` | 91 | A side of a pipe with no piece, said at the pipe. | 1.1.68.72 |
| `first side` | 94 | Nothing before the first pipe. | 1.1.68.72 |
| `after side` | 98 | Nothing after a pipe. | 1.1.68.72 |
| `join operators` | 110 | The operators of a row joined by their levels and by how they join (common/builtins, `operators`): a higher level first; at one level, those that join from the left from the left, those that join from the right from the right, and two that join neither way are said. An operator written before its operand takes the expression of the levels above its own (`not a == b` is the negation of `a == b`); with no operand after it, it is the operator as a value. `row`: the place of the row, where an operand missing at its end is said. | 1.1.68.72 |
| `climb` | 114 | The expression of the levels from `least` up at the front of the list, and what is after it. | 1.1.68.72 |
| `operand of` | 118 | One operand: an operand read, or an operator written before its operand with what it takes. | 1.1.68.72 |
| `prefix operand` | 125 | An operator written before its operand, with the expression of the levels above its own; alone, as a value, when no operand follows. | 1.1.68.72 |
| `starts operand` | 131 | Whether an operand starts the list: an operand read, or an operator written before its operand. | 1.1.68.72 |
| `joined from` | 138 | The operators after an operand that join at the level `least` or above, each with the operand after it. | 1.1.68.72 |
| `takes left` | 145 | Whether an operator after an operand takes it as its left operand at the level `least`. | 1.1.68.72 |
| `right level` | 154 | The least level of the operand after an operator: its own when it joins from the right, the next above it otherwise. | 1.1.68.72 |
| `no chain` | 159 | Two operators of one level that join neither way, one after the other (`a < b < c`). | 1.1.68.72 |
| `applied one` | 165 | An operator with its one operand. | 1.1.68.72 |
| `applied two` | 168 | An operator with its two operands. | 1.1.68.72 |
| `whole joined` | 172 | The whole row joined: nothing may be left after the expression. | 1.1.68.72 |
| `left over` | 179 | An operator left after the whole expression: one written before its operand, after an operand; the pipe, which `pipe pieces` cuts before the operators are joined. | 1.1.68.72 |
| `end of row` | 187 | The empty place at the end of a row. | 1.1.68.72 |
