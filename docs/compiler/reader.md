# src/main/ridgun/lib/front/meaning/reader.ridgun: function reference

The leaves of stage 4, the reader of names (10 §6; 1.1.68.72, 08 step 2f, TASK-0191): a row cut at the marks of its operators, the pieces between its pipes, and the operators joined by the levels of one table (common/builtins, `operators`). A run is read by its parts: `classify`, `best reading`, `operator callee` (1.1.68.73). The decisions are ASSUMPTIONS A77, A79 and A80; the tests are TS-COMP-066. Why the levels are used after the runs are read and not in `cut at marks`, as 10 §2 draws it: a word operator is an operator only where no reading of its run takes it, and it stands below the marks of comparison (FINDINGS E102); building the tree in the cut would need the word operators before any name is read, which docs/lang/spec.md does not allow. Why the tree is generic in its operands and not built of N at once: the leaf is tested on texts, and the operands of N are built by the reader after `operator callee` (10 §4, `read operator`).

Why `Part` is `InS SExpr | InN NExpr` and not `Written SExpr | Cut MarkTree` (10 §2): under A79 the left side of a pipe and the head of a segment arrive read, as N, not as a tree to read; `Written` is a type of front/meaning/declare. Why `Lead` and not `Head`: the name is a type of front/meaning/sigs.

| Function or type | Line | What it does | Notes |
|---|---|---|---|
| `RowPiece` | 33 | A row cut at the marks of its operators: a run of items with no such mark between them, or the operator of a mark and where it is written. | 1.1.68.72; 1.1.68.73: named `RowPiece`, the name `Piece` is taken by front/meaning/sigs. |
| `Piped` | 37 | A row cut at its pipes: the pieces before the first, then each pipe with the pieces after it, up to the next. | 1.1.68.72 |
| `Joined` | 40 | An operand already read, or an operator, in the order of the row: what `join operators` joins. | 1.1.68.72 |
| `Joint` | 44 | The operators of a row joined: an operand; an operator with its operands (none: the operator as a value); the place of an operand that is missing, said in a diagnostic. | 1.1.68.72 |
| `Part` | 48 | A part of a run: an item as written, in S, or a value already read, in N (the left side of a pipe, the head read before the rest of its segment). | 1.1.68.73 |
| `Lead` | 52 | The head of a segment (10 §2 `Head`; the name is taken by front/meaning/sigs): the reading with the most words; its first part, a value, when no name reads from it; none, said in a diagnostic. | 1.1.68.73 |
| `cut at marks` | 59 | The items of a row, cut at each mark the table of operators has; a mark it has not (a word of a list built-in written with marks) stays an item of its run. `marks`: the table of marks by number, as the lexer numbered them. | 1.1.68.72 |
| `pieces of` | 62 | The pieces so far and the run being made, item by item. | 1.1.68.72 |
| `mark number` | 72 | The number of a mark in the table of marks; none for any other item. | 1.1.68.72 |
| `run piece` | 76 | The run being made as a piece, when it has items. | 1.1.68.72 |
| `pipe pieces` | 85 | The pieces of a row told apart at the marks of the operator that joins as the pipe, the lowest: what is before the first pipe, and what each pipe gives its form to (FR-COMP-014 point 3, `pipe form`). A pipe with nothing before it or after it is said there. | 1.1.68.72 |
| `piped of` | 88 | The pieces before the first pipe. | 1.1.68.72 |
| `afters of` | 95 | The pieces after each pipe, up to the next. | 1.1.68.72 |
| `is pipe` | 102 | Whether an operator joins as the pipe. | 1.1.68.72 |
| `said sides` | 106 | A side of a pipe with no piece, said at the pipe. | 1.1.68.72 |
| `first side` | 109 | Nothing before the first pipe. | 1.1.68.72 |
| `after side` | 113 | Nothing after a pipe. | 1.1.68.72 |
| `join operators` | 125 | The operators of a row joined by their levels and by how they join (common/builtins, `operators`): a higher level first; at one level, those that join from the left from the left, those that join from the right from the right, and two that join neither way are said. An operator written before its operand takes the expression of the levels above its own (`not a == b` is the negation of `a == b`); with no operand after it, it is the operator as a value. `row`: the place of the row, where an operand missing at its end is said. | 1.1.68.72 |
| `climb` | 129 | The expression of the levels from `least` up at the front of the list, and what is after it. | 1.1.68.72 |
| `operand of` | 133 | One operand: an operand read, or an operator written before its operand with what it takes. | 1.1.68.72 |
| `prefix operand` | 140 | An operator written before its operand, with the expression of the levels above its own; alone, as a value, when no operand follows. | 1.1.68.72 |
| `starts operand` | 146 | Whether an operand starts the list: an operand read, or an operator written before its operand. | 1.1.68.72 |
| `joined from` | 153 | The operators after an operand that join at the level `least` or above, each with the operand after it. | 1.1.68.72 |
| `takes left` | 160 | Whether an operator after an operand takes it as its left operand at the level `least`. | 1.1.68.72 |
| `right level` | 169 | The least level of the operand after an operator: its own when it joins from the right, the next above it otherwise. | 1.1.68.72 |
| `no chain` | 174 | Two operators of one level that join neither way, one after the other (`a < b < c`). | 1.1.68.72 |
| `applied one` | 180 | An operator with its one operand. | 1.1.68.72 |
| `applied two` | 183 | An operator with its two operands. | 1.1.68.72 |
| `whole joined` | 187 | The whole row joined: nothing may be left after the expression. | 1.1.68.72 |
| `left over` | 194 | An operator left after the whole expression: one written before its operand, after an operand; the pipe, which `pipe pieces` cuts before the operators are joined. | 1.1.68.72 |
| `end of row` | 202 | The empty place at the end of a row. | 1.1.68.72 |
| `classify` | 210 | Whether a part may be a word of a name: a bare word, with whether it is a local, a constructor's word, and a mark the table of operators has not, by its spelling; every other part is a value. Nothing is opened and the scope is not asked. | 1.1.68.73 |
| `word item` | 219 | A bare word, with whether it is a local; one kind of node of S asked (01 F7). | 1.1.68.73 |
| `name item` | 223 | A constructor's word. | 1.1.68.73 |
| `mark item` | 227 | A mark the table of operators has not, by its spelling; a number not in the table is an internal error. | 1.1.68.73 |
| `best reading` | 239 | The head of a segment from the readings from its first item: the one with the most words. Two with the most words that read the items otherwise are said with both templates, and none is the head; with no reading, a first part that is a value or a local is the head, and a bare word is said. No tier, order of declaration or kind of name prefers one. `at`: the place of the first part; `named`: the template a reading ends on, as the diagnostic writes it. | 1.1.68.73 |
| `most words` | 244 | The most words of the readings. | 1.1.68.73 |
| `with words` | 250 | The readings with that many words. | 1.1.68.73 |
| `same reading` | 253 | Whether two readings read the items alike: the same end, fills and next item. | 1.1.68.73 |
| `one reading` | 256 | The head, when every other reading with as many words reads alike; else the two said. | 1.1.68.73 |
| `no reading` | 260 | The head with no reading: a value or a local first, or a bare word said. | 1.1.68.73 |
| `operator callee` | 270 | The symbols declared for an operator that the scope sees, of every tier: the built-in one and every overload. Stage 5 chooses among them by the types (FR-COMP-030); this leaf chooses none. | 1.1.68.73 |
| `callee of placed` | 275 | The symbols as a callee: one, or the symbols among which stage 5 chooses. | 1.1.68.73 |
