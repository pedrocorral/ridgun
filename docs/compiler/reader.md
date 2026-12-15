# src/main/ridgun/lib/front/meaning/reader.ridgun: function reference

The leaves of stage 4, the reader of names (10 §6; 1.1.68.72, 08 step 2f, TASK-0191): a row cut at the marks of its operators, the pieces between its pipes, and the operators joined by the levels of one table (common/builtins, `operators`). A run is read by its parts: `classify`, `best reading`, `operator callee` (1.1.68.73). The decisions are ASSUMPTIONS A77, A79 and A80; the tests are TS-COMP-066. Why the levels are used after the runs are read and not in `cut at marks`, as 10 §2 draws it: a word operator is an operator only where no reading of its run takes it, and it stands below the marks of comparison (FINDINGS E102); building the tree in the cut would need the word operators before any name is read, which docs/lang/spec.md does not allow. Why the tree is generic in its operands and not built of N at once: the leaf is tested on texts, and the operands of N are built by the reader after `operator callee` (10 §4, `read operator`).

Why `Part` is `InS SExpr | InN NExpr` and not `Written SExpr | Cut MarkTree` (10 §2): under A79 the left side of a pipe and the head of a segment arrive read, as N, not as a tree to read; `Written` is a type of front/meaning/declare. Why `Lead` and not `Head`: the name is a type of front/meaning/sigs.

Why `pipe form` asks the modules below a node of the trie (template, `takes subject`) and not the readings: FR-COMP-014 point 3 counts a template with more words (`3 -> scaled` with `_ scaled by _` is a call that lacks `by`), and a reading ends only where a whole template ends; a walk under the node would cost as many nodes as the templates below it, the modules below cost the smaller of two maps (FR-COMP-047). Why `statement form` does not decide `e -> v` itself: whether `v` is bound is the rule of `pipe form`, its one home (10 §7); the statement says only that its row ends in a pipe to one item (`EndsInPipe`), and the reader of a block asks `pipe form` (ASSUMPTIONS A81).

| Function or type | Line | What it does | Notes |
|---|---|---|---|
| `RowPiece` | 34 | A row cut at the marks of its operators: a run of items with no such mark between them, or the operator of a mark and where it is written. | 1.1.68.72; 1.1.68.73: named `RowPiece`, the name `Piece` is taken by front/meaning/sigs. |
| `Piped` | 38 | A row cut at its pipes: the pieces before the first, then each pipe with the pieces after it, up to the next. | 1.1.68.72 |
| `Joined` | 41 | An operand already read, or an operator, in the order of the row: what `join operators` joins. | 1.1.68.72 |
| `Joint` | 45 | The operators of a row joined: an operand; an operator with its operands (none: the operator as a value); the place of an operand that is missing, said in a diagnostic. | 1.1.68.72 |
| `Part` | 49 | A part of a run: an item as written, in S, or a value already read, in N (the left side of a pipe, the head read before the rest of its segment). | 1.1.68.73 |
| `Lead` | 53 | The head of a segment (10 §2 `Head`; the name is taken by front/meaning/sigs): the reading with the most words; its first part, a value, when no name reads from it; none, said in a diagnostic. | 1.1.68.73 |
| `PipeForm` | 57 | What follows a pipe: a call the value enters, a word the value is bound to, a drop, or options matched against the value. | 1.1.68.74 |
| `Statement` | 62 | A statement of a block: a value bound to a pattern (`v = e`), a value given, or a value whose row ends in a pipe to one item, which `pipe form` says is bound to it or is a call (`e -> v`): the row before that pipe, the pieces after it, the whole statement. | 1.1.68.74 |
| `Called` | 65 | The value of a head: a call of its callee with the operands of its holes, or its first part. | 1.1.68.74 |
| `cut at marks` | 72 | The items of a row, cut at each mark the table of operators has; a mark it has not (a word of a list built-in written with marks) stays an item of its run. `marks`: the table of marks by number, as the lexer numbered them. | 1.1.68.72 |
| `pieces of` | 75 | The pieces so far and the run being made, item by item. | 1.1.68.72 |
| `mark number` | 85 | The number of a mark in the table of marks; none for any other item. | 1.1.68.72 |
| `run piece` | 89 | The run being made as a piece, when it has items. | 1.1.68.72 |
| `signed numbers` | 99 | A mark of `sign marks` written against the number after it is the sign of that number: at the front of a row, after an operator, and after an operand it does not touch; else the operator. | 1.1.68.75: A86 |
| `signed from` | 102 | The pieces with each mark asked whether it signs the number after it. | 1.1.68.75 |
| `signed mark` | 108 | A mark before a run: the sign of its number, joined to the run before it, or the mark. | 1.1.68.75 |
| `signs here` | 116 | Whether a mark may be a sign: at the front, after an operator, or after an operand whose last item it does not touch. | 1.1.68.75 |
| `joined run` | 121 | The run of the number, joined to the run before it when an operand stands there (`f x -1` is one run). | 1.1.68.75 |
| `negative first` | 127 | The run with its first item the number negative, from the place of the mark, when the mark signs and touches it. | 1.1.68.75 |
| `is sign` | 133 | Whether an operator is spelled with a mark of `sign marks`. | 1.1.68.75 |
| `negated` | 136 | A literal negative: a whole number, 9223372036854775808 as the smallest Int, a real with its minus; a raw literal is none. | 1.1.68.75 |
| `pipe pieces` | 147 | The pieces of a row told apart at the marks of the operator that joins as the pipe, the lowest: what is before the first pipe, and what each pipe gives its form to (FR-COMP-014 point 3, `pipe form`). A pipe with nothing before it or after it is said there. | 1.1.68.72 |
| `piped of` | 150 | The pieces before the first pipe. | 1.1.68.72 |
| `afters of` | 157 | The pieces after each pipe, up to the next. | 1.1.68.72 |
| `is pipe` | 164 | Whether an operator joins as the pipe. | 1.1.68.72 |
| `said sides` | 168 | A side of a pipe with no piece, said at the pipe. | 1.1.68.72 |
| `first side` | 171 | Nothing before the first pipe. | 1.1.68.72 |
| `after side` | 175 | Nothing after a pipe. | 1.1.68.72 |
| `join operators` | 187 | The operators of a row joined by their levels and by how they join (common/builtins, `operators`): a higher level first; at one level, those that join from the left from the left, those that join from the right from the right, and two that join neither way are said. An operator written before its operand takes the expression of the levels above its own (`not a == b` is the negation of `a == b`); with no operand after it, it is the operator as a value. `row`: the place of the row, where an operand missing at its end is said. | 1.1.68.72 |
| `climb` | 191 | The expression of the levels from `least` up at the front of the list, and what is after it. | 1.1.68.72 |
| `operand of` | 195 | One operand: an operand read, or an operator written before its operand with what it takes. | 1.1.68.72 |
| `prefix operand` | 202 | An operator written before its operand, with the expression of the levels above its own; alone, as a value, when no operand follows. | 1.1.68.72 |
| `starts operand` | 208 | Whether an operand starts the list: an operand read, or an operator written before its operand. | 1.1.68.72 |
| `joined from` | 215 | The operators after an operand that join at the level `least` or above, each with the operand after it. | 1.1.68.72 |
| `takes left` | 222 | Whether an operator after an operand takes it as its left operand at the level `least`. | 1.1.68.72 |
| `right level` | 231 | The least level of the operand after an operator: its own when it joins from the right, the next above it otherwise. | 1.1.68.72 |
| `no chain` | 236 | Two operators of one level that join neither way, one after the other (`a < b < c`). | 1.1.68.72 |
| `applied one` | 242 | An operator with its one operand. | 1.1.68.72 |
| `applied two` | 245 | An operator with its two operands. | 1.1.68.72 |
| `whole joined` | 249 | The whole row joined: nothing may be left after the expression. | 1.1.68.72 |
| `left over` | 256 | An operator left after the whole expression: one written before its operand, after an operand; the pipe, which `pipe pieces` cuts before the operators are joined. | 1.1.68.72 |
| `end of row` | 264 | The empty place at the end of a row. | 1.1.68.72 |
| `classify` | 272 | Whether a part may be a word of a name: a bare word, with whether it is a local, a constructor's word, and a mark the table of operators has not, by its spelling; every other part is a value. Nothing is opened and the scope is not asked. | 1.1.68.73 |
| `word item` | 281 | A bare word, with whether it is a local; one kind of node of S asked (01 F7). | 1.1.68.73 |
| `name item` | 285 | A constructor's word. | 1.1.68.73 |
| `mark item` | 289 | A mark the table of operators has not, by its spelling; a number not in the table is an internal error. | 1.1.68.73 |
| `best reading` | 301 | The head of a segment from the readings from its first item: the one with the most words, then the one whose holes hold the longest names written whole. Two such that read the items otherwise are said with both templates, and none is the head; with no reading, a first part that is a value or a local is the head, and a bare word is said, with the names whose words are all in the segment in another order. | 1.1.68.73; 1.1.68.77: takes the items after the first and the trie, for the names in another order; 1.1.68.78: the longest names in the holes (A91) |
| `with filled` | 318 | Of the readings with the most words, those whose holes hold the longest names written whole (ADR-0031 rule 3, A91). | 1.1.68.78 |
| `most filled` | 323 | The most words of the names written whole in the holes of a reading. | 1.1.68.78 |
| `filled words` | 329 | The words of the names written whole in the holes of a reading. | 1.1.68.78 |
| `fill words` | 332 | The words of one fill: none for an item or the rest, its items for a name written whole. | 1.1.68.78; 1.1.68.79: the rest |
| `most words` | 306 | The most words of the readings. | 1.1.68.73 |
| `with words` | 312 | The readings with that many words. | 1.1.68.73 |
| `same reading` | 337 | Whether two readings read the items alike: the same end, fills and next item. | 1.1.68.73 |
| `one reading` | 340 | The head, when every other reading with as many words reads alike; else the two said. | 1.1.68.73 |
| `no reading` | 344 | The head with no reading: a value or a local first; a bare word said, with the names whose words are all in the segment in another order. | 1.1.68.73; 1.1.68.77: the names in another order (A89) |
| `other order` | 352 | The names whose words are all in the segment from a word, in another order: the hint said after a fault of no reading (design 10 §6). | 1.1.68.77 |
| `order names` | 356 | The hint as text: nothing for no name. | 1.1.68.77 |
| `operator callee` | 366 | The symbols declared for an operator that the scope sees, of every tier: the built-in one and every overload. Stage 5 chooses among them by the types (FR-COMP-030); this leaf chooses none. | 1.1.68.73 |
| `callee of placed` | 371 | The symbols as a callee: one, or the symbols among which stage 5 chooses. | 1.1.68.73 |
| `pipe form` | 383 | What follows a pipe, the one home of FR-COMP-014 point 3: a list of options is matched against the value; `()` drops it; a bare word alone (on the line or below) is bound to the value when it is a local or when no name of the scope takes a value written before it (a template that begins with a hole and that word, by `takes subject`: a function, an operator, a field); anything else is a call the value enters. Whether the call would be whole, and whether the word is written again, do not count. | 1.1.68.74 |
| `one after pipe` | 387 | One item after a pipe: options, `()`, a bare word, or a call. | 1.1.68.74 |
| `word after pipe` | 394 | A bare word after a pipe: bound when it is a local or when no name of the scope takes a value before it. | 1.1.68.74 |
| `unwrapped` | 402 | An item that wraps one item, a block of one line or a row of one item, is that item: the options of `x ->` written on the lines below are a block of one row. | 1.1.68.74 |
| `block one` | 408 | The one line of a block of one line. | 1.1.68.74 |
| `row one` | 412 | The one item of a row of one item. | 1.1.68.74 |
| `arms written` | 416 | The options of a list of options. | 1.1.68.74 |
| `unit written` | 420 | Whether an item is `()`. | 1.1.68.74 |
| `statement form` | 429 | One statement of a block: `p = e` binds; a row whose last pipe is followed by one item ends in a pipe, and `pipe form` says whether that item is bound (FR-COMP-014 point 3: only the last pipe of a line may bind); any other statement gives its value. The value is not read. | 1.1.68.74 |
| `bind parts` | 435 | The pattern and the value of `p = e`. | 1.1.68.74 |
| `row items` | 439 | The items of a row. | 1.1.68.74 |
| `last pipe at` | 444 | The place of the last pipe among the items of a row. | 1.1.68.74 |
| `is pipe mark` | 450 | Whether an item is a mark of the operator that joins as the pipe. | 1.1.68.74 |
| `spelled pipe` | 455 | Whether a spelling is the pipe's. | 1.1.68.74 |
| `piped statement` | 462 | A row whose last pipe is followed by one item: the items before that pipe as a row of their own. | 1.1.68.74 |
| `first items` | 468 | The first k items of a list. | 1.1.68.74 |
| `row of items` | 476 | Items as one row, from the start of the first to the end of the last; at the place of the statement when there is none. | 1.1.68.74 |
| `apply` | 484 | The head of a segment with the operands written after it: its value alone, or that value applied to them. Whether the value can be applied is for stage 5 to judge. | 1.1.68.74 |
| `called value` | 488 | The value of a head alone. | 1.1.68.74 |
