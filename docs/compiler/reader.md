# src/main/ridgun/lib/front/meaning/reader.ridgun: function reference

The leaves of stage 4, the reader of names (10 §6; 1.1.68.72, 08 step 2f, TASK-0191): a row cut at the marks of its operators, the pieces between its pipes, and the operators joined by the levels of one table (common/builtins, `operators`). A run is read by its parts: `classify`, `best reading`, `operator callee` (1.1.68.73). The decisions are ASSUMPTIONS A77, A79 and A80; the tests are TS-COMP-066. Why the levels are used after the runs are read and not in `cut at marks`, as 10 §2 draws it: a word operator is an operator only where no reading of its run takes it, and it stands below the marks of comparison (FINDINGS E102); building the tree in the cut would need the word operators before any name is read, which docs/lang/spec.md does not allow. Why the tree is generic in its operands and not built of N at once: the leaf is tested on texts, and the operands of N are built by the reader after `operator callee` (10 §4, `read operator`).

Why `Part` is `InS SExpr | InN NExpr` and not `Written SExpr | Cut MarkTree` (10 §2): under A79 the left side of a pipe and the head of a segment arrive read, as N, not as a tree to read; `Written` is a type of front/meaning/declare. Why `Lead` and not `Head`: the name is a type of front/meaning/sigs.

Why `pipe form` asks the modules below a node of the trie (template, `takes subject`) and not the readings: FR-COMP-014 point 3 counts a template with more words (`3 -> scaled` with `_ scaled by _` is a call that lacks `by`), and a reading ends only where a whole template ends; a walk under the node would cost as many nodes as the templates below it, the modules below cost the smaller of two maps (FR-COMP-047). Why `statement form` does not decide `e -> v` itself: whether `v` is bound is the rule of `pipe form`, its one home (10 §7); the statement says only that its row ends in a pipe to one item (`EndsInPipe`), and the reader of a block asks `pipe form` (ASSUMPTIONS A81).

| Function or type | Line | What it does | Notes |
|---|---|---|---|
| `RowPiece` | 37 | A row cut at the marks of its operators: a run of items with no such mark between them, or the operator of a mark and where it is written. | 1.1.68.72; 1.1.68.73: named `RowPiece`, the name `Piece` is taken by front/meaning/sigs. |
| `Piped` | 41 | A row cut at its pipes: the pieces before the first, then each pipe with the pieces after it, up to the next. | 1.1.68.72 |
| `Joined` | 46 | An operand already read, or an operator, in the order of the row: what `join operators` joins. `Suffix`: an operator written after its operand with its type read (`as U8`), as what it makes of its operand (1.1.68.128). | 1.1.68.72 |
| `Joint` | 51 | The operators of a row joined: an operand; an operator with its operands (none: the operator as a value); the place of an operand that is missing, said in a diagnostic. `Suffixed`: an operand and what a suffix makes of it (1.1.68.128). | 1.1.68.72 |
| `Part` | 55 | A part of a run: an item as written, in S, or a value already read, in N (the left side of a pipe, the head read before the rest of its segment). | 1.1.68.73 |
| `Lead` | 59 | The head of a segment (10 §2 `Head`; the name is taken by front/meaning/sigs): the reading with the most words; its first part, a value, when no name reads from it; none, said in a diagnostic. | 1.1.68.73 |
| `PipeForm` | 63 | What follows a pipe: a call the value enters, a word the value is bound to, a drop, or options matched against the value. | 1.1.68.74 |
| `Statement` | 68 | A statement of a block: a value bound to a pattern (`v = e`), a value given, or a value whose row ends in a pipe to one item, which `pipe form` says is bound to it or is a call (`e -> v`): the row before that pipe, the pieces after it, the whole statement. | 1.1.68.74 |
| `Called` | 71 | The value of a head: a call of its callee with the operands of its holes, or its first part. | 1.1.68.74 |
| `cut at marks` | 78 | The items of a row, cut at each mark the table of operators has; a mark it has not (a word of a list built-in written with marks) stays an item of its run. `marks`: the table of marks by number, as the lexer numbered them. | 1.1.68.72 |
| `pieces of` | 81 | The pieces so far and the run being made, item by item. | 1.1.68.72 |
| `mark number` | 91 | The number of a mark in the table of marks; none for any other item. | 1.1.68.72 |
| `run piece` | 95 | The run being made as a piece, when it has items. | 1.1.68.72 |
| `signed numbers` | 105 | A mark of `sign marks` written against the number after it is the sign of that number: at the front of a row, after an operator, and after an operand it does not touch; else the operator. | 1.1.68.75: A86 |
| `signed from` | 108 | The pieces with each mark asked whether it signs the number after it. | 1.1.68.75 |
| `signed mark` | 114 | A mark before a run: the sign of its number, joined to the run before it, or the mark. | 1.1.68.75 |
| `signs here` | 122 | Whether a mark may be a sign: at the front, after an operator, or after an operand whose last item it does not touch. | 1.1.68.75 |
| `joined run` | 127 | The run of the number, joined to the run before it when an operand stands there (`f x -1` is one run). | 1.1.68.75 |
| `negative first` | 133 | The run with its first item the number negative, from the place of the mark, when the mark signs and touches it. | 1.1.68.75 |
| `is sign` | 139 | Whether an operator is spelled with a mark of `sign marks`. | 1.1.68.75 |
| `negated` | 142 | A literal negative: a whole number, 9223372036854775808 as the smallest Int, a real with its minus; a raw literal is none. | 1.1.68.75 |
| `pipe pieces` | 153 | The pieces of a row told apart at the marks of the operator that joins as the pipe, the lowest: what is before the first pipe, and what each pipe gives its form to (FR-COMP-014 point 3, `pipe form`). A pipe with nothing before it or after it is said there. | 1.1.68.72 |
| `piped of` | 156 | The pieces before the first pipe. | 1.1.68.72 |
| `afters of` | 163 | The pieces after each pipe, up to the next. | 1.1.68.72 |
| `is pipe` | 170 | Whether an operator joins as the pipe. | 1.1.68.72 |
| `said sides` | 174 | A side of a pipe with no piece, said at the pipe. | 1.1.68.72 |
| `first side` | 177 | Nothing before the first pipe. | 1.1.68.72 |
| `after side` | 181 | Nothing after a pipe. | 1.1.68.72 |
| `join operators` | 193 | The operators of a row joined by their levels and by how they join (common/builtins, `operators`): a higher level first; at one level, those that join from the left from the left, those that join from the right from the right, and two that join neither way are said. An operator written before its operand takes the expression of the levels above its own (`not a == b` is the negation of `a == b`); with no operand after it, it is the operator as a value. `row`: the place of the row, where an operand missing at its end is said. | 1.1.68.72 |
| `climb` | 197 | The expression of the levels from `least` up at the front of the list, and what is after it. | 1.1.68.72 |
| `operand of` | 201 | One operand: an operand read, or an operator written before its operand with what it takes. A suffix where an operand stands: the operand missing before it, said. | 1.1.68.72 |
| `prefix operand` | 209 | An operator written before its operand, with the expression of the levels above its own; alone, as a value, when no operand follows. | 1.1.68.72 |
| `starts operand` | 215 | Whether an operand starts the list: an operand read, or an operator written before its operand. A suffix starts none. | 1.1.68.72 |
| `joined from` | 223 | The operators after an operand that join at the level `least` or above, each with the operand after it. A suffix that joins at `least` or above takes the operand before it (`Suffixed`) and the joining goes on. | 1.1.68.72 |
| `takes left` | 233 | Whether an operator after an operand takes it as its left operand at the level `least`. `as` joins from the left. | 1.1.68.72 |
| `right level` | 243 | The least level of the operand after an operator: its own when it joins from the right, the next above it otherwise. | 1.1.68.72 |
| `no chain` | 248 | Two operators of one level that join neither way, one after the other (`a < b < c`). | 1.1.68.72 |
| `applied one` | 254 | An operator with its one operand. | 1.1.68.72 |
| `applied two` | 257 | An operator with its two operands. | 1.1.68.72 |
| `whole joined` | 261 | The whole row joined: nothing may be left after the expression. A suffix left over is said as an operator is. | 1.1.68.72 |
| `left over` | 269 | An operator left after the whole expression: one written before its operand, after an operand; the pipe, which `pipe pieces` cuts before the operators are joined. `as` left over is an internal error, as the operators that join from the left. | 1.1.68.72 |
| `end of row` | 278 | The empty place at the end of a row. | 1.1.68.72 |
| `classify` | 286 | Whether a part may be a word of a name: a bare word, with whether it is a local, a constructor's word, and a mark the table of operators has not, by its spelling; every other part is a value. Nothing is opened and the scope is not asked. | 1.1.68.73; 1.1.68.84: words in parentheses (`closed item`) |
| `word item` | 296 | A bare word, with whether it is a local; one kind of node of S asked (01 F7). | 1.1.68.73; 1.1.68.82: a word with dots is none (`bare of`) |
| `name item` | 301 | A name: the word of a constructor, or a local when a pattern bound it (only a variable letter is ever bound, A102). | 1.1.68.73; 1.1.68.82: a name with dots is none (`bare of`); 1.1.68.100: the local of a variable letter |
| `closed item` | 307 | Words in parentheses, one at least not a local: a name written whole, which no word outside joins (ADR-0031 rules 3 and 4). | 1.1.68.84 |
| `closed of` | 313 | The words of such parentheses, and whether one is not a local. | 1.1.68.84 |
| `bare of` | 323 | A word as a word of a name; a word with dots is none: a name written whole with its path, a value of its own (A97). | 1.1.68.82 |
| `has dot` | 328 | Whether a word is written with dots (`word parts`, the rule of the lexer). | 1.1.68.82 |
| `dotted pieces` | 333 | The pieces of a word written with dots, in order (`g.area`, `Result.Ok`, `g.Shape.Square`); none for a word without (ADR-0028 rule 9; FR-COMP-045 point 7). | 1.1.68.82 |
| `sub head` | 340 | The word of a tensor before its subscript: a word, or a name with a capital (`M_ij`). | ; 1.1.68.152: moved from compose, one home with `named whole` |
| `sub full` | 346 | The whole spelling of a subscript of letters (`a_ij`); none for a group of places. | 1.1.68.126; 1.1.68.152: moved from compose, one home with `named whole` |
| `named whole` | 355 | A subscript of letters where a name stands (the name a `->` binds, a word of the row of a clause) is the word of its whole spelling (FR-COMP-031 point 16). | 1.1.68.152 |
| `word spelled` | 361 | The spelling of a word of S. | 1.1.68.82 |
| `name spelled` | 365 | The spelling of a name of S. | 1.1.68.82 |
| `pieces of path` | 369 | Two pieces or more, or none. | 1.1.68.82 |
| `mark item` | 373 | A mark the table of operators has not, by its spelling; a number not in the table is an internal error. | 1.1.68.73 |
| `best reading` | 387 | The head of a segment from the readings from its first item: the one with the most words, then the one whose holes hold the longest names written whole. Two such that read the items otherwise are said with both templates, and none is the head. It takes one reading and the others, so there is always a best; the head with no reading is `no reading`. | 1.1.68.73; 1.1.68.77: takes the items after the first and the trie, for the names in another order; 1.1.68.78: the longest names in the holes (A91); 1.1.68.150: then the reading that reads every item (FR-COMP-005 point 1); 1.1.68.180: one order (`goodness`) in one walk |
| `Best` | 393 | The best of the readings seen so far, and those as good as it, in their order. | 1.1.68.165 |
| `better kept` | 396 | The best with one more reading, x, of n items. | 1.1.68.165 |
| `goodness` | 405 | How good a reading of n items is, what decides first in front: its words; those of the names written whole in its holes, for the longer name comes first in a hole too, a local that makes it longer a word of it (ADR-0031 rule 3; ASSUMPTIONS A91); and whether it reads every item. | 1.1.68.165 |
| `items left out` | 409 | 0 for a reading of all n items, less for any other. | 1.1.68.165 |
| `first apart` | 415 | The first difference of two lists of numbers, item by item; 0 when there is none. | 1.1.68.165 |
| `filled words` | 430 | The words of the names written whole in the holes of a reading. | 1.1.68.78 |
| `fill words` | 433 | The words of one fill: none for an item or the rest, its items for a name written whole. | 1.1.68.78; 1.1.68.79: the rest; 1.1.68.84: a call, by the words of its name |
| `unfilled words` | 441 | The words of the name of a call in a hole: the items it spans that none of its fills covers (the longer name first, ADR-0031 rule 3). | 1.1.68.84 |
| `most words` | 421 | The most words of the readings. | 1.1.68.73 |
| `with words` | 427 | The readings with that many words. | 1.1.68.73 |
| `same reading` | 451 | Whether two readings are one: the same symbols at their ends, the same next item, and the same operands as written, a word or a local in a hole by its spelling (ASSUMPTIONS A115). | 1.1.68.73; 1.1.68.148 |
| `same fills` | 455 | Fills are one when they are of one kind, span the same items and end on the same symbols. | 1.1.68.165 |
| `same fill` | 461 | Whether two fills are one, of the same kind. | 1.1.68.165 |
| `syms ending` | 470 | The symbols the scope sees where a name ends. | 1.1.68.165 |
| `fills as written` | 473 | The fills of a reading with each word or local in a hole at the first place it is written. | 1.1.68.148 |
| `fill as written` | 476 | One fill so. | 1.1.68.148 |
| `first bare` | 483 | The place of the first item that is the bare word. | 1.1.68.148 |
| `end named` | 491 | What a reading ends on, by its names: one, or those declared alike. | 1.1.68.165 |
| `one reading` | 494 | The head, when every other reading with as many words reads alike; else the two said. | 1.1.68.73 |
| `no reading` | 500 | The head with no reading: a value or a local first; a bare word said, with the first word after it that no name starts (`out of place`), or the names whose words are all in the segment in another order. | 1.1.68.73; 1.1.68.77: the names in another order (A89); 1.1.68.84: a name in parentheses is the value in parentheses |
| `word next` | 511 | The word written right after the first, when names of the scope begin with the first and none goes on with it. | 1.1.68.165 |
| `bare word` | 518 | The word an item is, when it may be a word of a name and is no local: what `removed name said` (surface) reads. | 1.1.68.171 |
| `stray word` | 523 | The first word after the head that starts no name of the scope and is no local. |  |
| `spaced name` | 532 | A word written with `_` whose parts are the words of a name of the scope: a name is written with spaces between its words. |  |
| `other order` | 538 | The names whose words are all in the segment from a word, in another order: the hint said after a fault of no reading (design 10 §6). | 1.1.68.77; 1.1.68.84: none from a name in parentheses |
| `order names` | 543 | The hint as text: nothing for no name. | 1.1.68.77; 1.1.68.84: each name once |
| `operator callee` | 553 | The symbols declared for an operator that the scope sees, of every tier: the built-in one and every overload. Stage 5 chooses among them by the types (FR-COMP-030); this leaf chooses none. | 1.1.68.73 |
| `callee of placed` | 558 | The symbols as a callee: one, or the symbols among which stage 5 chooses. | 1.1.68.73 |
| `pipe form` | 571 | What follows a pipe, the one home of FR-COMP-014 point 3: a list of options is matched against the value; `()` drops it; a bare word alone (on the line or below) is bound to the value when it is a local or when no name of the scope takes a value written before it (a template that begins with a hole and that word, by `takes subject`: a function, an operator, a field); anything else is a call the value enters. Whether the call would be whole, and whether the word is written again, do not count. The word bound is the item as written, so `e -> b_ji` is `b_ji = e` (FR-COMP-010 point 2). |
| `one after pipe` | 575 | One item after a pipe: options, `()`, a bare word, or a call. | 1.1.68.74; 1.1.68.152: a subscript of letters there is its whole word (`named whole`) |
| `word after pipe` | 582 | A bare word after a pipe: bound when it is a local or when no name of the scope takes a value before it. | 1.1.68.74 |
| `unwrapped` | 590 | An item that wraps one item, a block of one line or a row of one item, is that item: the options of `x ->` written on the lines below are a block of one row. | 1.1.68.74 |
| `block one` | 596 | The one line of a block of one line. | 1.1.68.74 |
| `row one` | 600 | The one item of a row of one item. | 1.1.68.74 |
| `arms written` | 604 | The options of a list of options. | 1.1.68.74 |
| `unit written` | 608 | Whether an item is `()`. | 1.1.68.74 |
| `is otherwise` | 615 | Whether the head of an option is written `otherwise`: the option no condition guards. | 1.1.68.83 |
| `pattern and condition` | 622 | The head of an alternative: its pattern, and the condition after the first `and` at its level, with items on both sides (FR-COMP-038 point 3). | 1.1.68.83 |
| `split at condition` | 627 | The items before the first `and`, kept the last first, and those after it. | 1.1.68.83 |
| `patterns and condition` | 635 | The head of an alternative as it is read: its patterns, one or more, in the order they are tried, and its condition, which holds for whichever matched (FR-COMP-038, several patterns for one result). | 1.1.68.169 |
| `patterns joined` | 640 | The patterns `or` joins at the level of a row. An `or` with nothing on a side joins none, and stays in the row to be said where the pattern is read. | 1.1.68.169 |
| `joined onto` | 647 | One more item: after an `or`, a new run starts; any other goes on the last. | 1.1.68.169 |
| `is condition word` | 654 | Whether an item is the word `and`, an operator written as a word; no constructor has it. | 1.1.68.83 |
| `items row` | 660 | Items side by side as one row of S, from the first to the last; the place given for none. | 1.1.68.83 |
| `last item` | 664 | The last of a list that is not empty. | 1.1.68.83 |
| `function written` | 669 | Whether an item is a function value written as such: a local, a lambda, options in parentheses. | 1.1.68.83 |
| `lambda written` | 676 | Whether an item is a lambda. | 1.1.68.83 |
| `options in paren` | 680 | Whether an item is options in parentheses. | 1.1.68.83 |
| `paren items` | 687 | The items of a row in parentheses. | 1.1.68.83 |
| `par written` | 692 | The lines of `||` a statement is, alone or as the one item of a row. | 1.1.68.83 |
| `par lines of` | 695 | The lines of an item of `||` lines. | 1.1.68.83 |
| `split par` | 701 | The items before the `||` lines a row ends with, and those lines; the row and none when it ends with none (spec: `|| expr -> var` after the value that reads them). | 1.1.68.83 |
| `par last` | 706 | The same, from the last item of the row. | 1.1.68.83 |
| `Assign` | 715 | How a value is given its place: a word, whose reading says what the value does (`giving`), a pattern of new locals, `mut x`, a field of the record a word reads, elements by an index, or `mut` before an index (said). | 1.1.68.83 |
| `assign form` | 717 | The place the left side of `=`, or the word after the last pipe of a line, gives (spec: immutable by default; FR-COMP-031, mutable fields). | 1.1.68.83 |
| `left spelled` | 727 | A left side with each subscript of letters as the word it spells (`named whole`), `mut b_ji` too. | 1.1.68.164 |
| `mutable sub` | 735 | `mut a_(i)`: the subscript, which `assign form` says (`MutableSubscript`); after `mut` a word with letters is a word. | 1.1.68.98, FR-COMP-031 point 16 |
| `is mutable word` | 741 | Whether a node is the word `mut`. |   |
| `index written` | 749 | A left side that writes a tensor along its axes, by an index in brackets or in parentheses (`ElementWrite`). A subscript of letters is a word: what it reads says whether it writes (`giving`, locals.md). | 1.1.68.98, ASSUMPTIONS A100 |
| `mutable named` | 754 | `mut x`: the word and its place. | 1.1.68.83 |
| `mutable pair` | 760 | The same, from its two items. | 1.1.68.83 |
| `lone spelled` | 766 | A word alone, with no dot, as written or as the one item of a row. | 1.1.68.83 |
| `statement form` | 777 | One statement of a block: `p = e` binds; a row whose last pipe is followed by one item ends in a pipe, and `pipe form` says whether that item is bound (FR-COMP-014 point 3: only the last pipe of a line may bind); any other statement gives its value. The value is not read. | 1.1.68.74 |
| `bind parts` | 785 | The pattern and the value of `p = e`. | 1.1.68.74 |
| `row items` | 789 | The items of a row. | 1.1.68.74 |
| `line whole` | 797 | The items of a line whose pipe is its last mark and that goes on in the line below (`xs map f ->`, then `filter g -> flat`): the one line of the block the pipe opens is the rest of the line, as if it were written after the pipe. Lines of more than one, or alternatives, stay the block they are. |  |
| `line below` | 803 | The items of the one line of the block that ends a row. |  |
| `row in line` | 807 | — |  |
| `last pipe at` | 812 | The place of the last pipe among the items of a row. | 1.1.68.74 |
| `is pipe mark` | 818 | Whether an item is a mark of the operator that joins as the pipe. | 1.1.68.74 |
| `spelled pipe` | 823 | Whether a spelling is the pipe's. | 1.1.68.74 |
| `piped statement` | 830 | A row whose last pipe is followed by one item: the items before that pipe as a row of their own. | 1.1.68.74 |
| `first items` | 837 | The first k items of a list. | 1.1.68.74 |
| `row of items` | 845 | Items as one row, from the start of the first to the end of the last; at the place of the statement when there is none. | 1.1.68.74 |
| `apply` | 853 | The head of a segment with the operands written after it: its value alone, or that value applied to them. Whether the value can be applied is for stage 5 to judge. | 1.1.68.74 |
| `called value` | 857 | The value of a head alone. | 1.1.68.74 |
| `Binding` | 865 | The words a group of patterns binds (of a clause, an alternative, a lambda), the locals the group sees, those around it and its own, and the place the group stands (`BindPlace`). | 1.1.68.81; 1.1.68.116: `binding_place` |
| `BindPlace` | 869 | Where a group of patterns stands: the patterns of a clause or of an alternative, the parameters of a lambda, the left of `=`, the names of the lines of `||`; what is said of a keyword bound there names it. | 1.1.68.116 |
| `place words` | 872 | The place of a group as what is said of a word bound there says it. | 1.1.68.116 |
| `keyword bound` | 879 | What is said of a word that names nothing, bound at a place (`nothing named`). | 1.1.68.116 |
| `mutable checked` | 885 | The word `mut` binds: said when it names nothing (`mut otherwise = 1`); true when it names a local. | 1.1.68.116 |
| `binding at` | 891 | The words bound nowhere yet, for a group at a place: every reading of a group of patterns starts here. | 1.1.68.116 |
| `Bound` | 895 | A pattern read, and the words bound once it is read. | 1.1.68.81 |
| `Bounds` | 898 | The patterns of a group read so far, the last first, and the words bound by them. | 1.1.68.81 |
| `bounds read` | 904 | Items read one after another into patterns, each with the binding those before it left; every item read, the diagnostics in their order. The one combiner of a group of patterns (a clause, a tuple, a list, the holes of a constructor, the sizes of a shape, the left of `=`, the parameters of a lambda). | E469: the patterns grow at the end of a list held once, in the order written; before, each pattern was put in front of the list kept in the record, which copied it whole at each item, and `bounds pats` turned it round at the end |
| `bounds grown` | 907 | The walk of `bounds read`: the patterns so far, the binding and the diagnostics, each its own accumulator. | E469 |
| `bound joined` | 911 | One pattern read put at the end of the patterns, its binding and its diagnostics passed on. | E469 |
| `head items` | 919 | The items of a clause's row in the holes of the template of its own symbol (10 §6): a word as that word, a mark by its spelling, a number by its digits; a word not in its place, an item more or one missing said with the template; no other name looked up. | 1.1.68.81 |
| `head from` | 922 | The items from one slot on, kept in a list the last first. | 1.1.68.81; 1.1.68.152: a subscript of letters there is its whole word (`named whole`) |
| `holes only` | 940 | Whether only holes are left of a template: where `(s)` binds every parameter as one sequence. |   |
| `slot is hole` | 835 | A hole or a last hole that takes the rest; not a word of the template. |   |
| `binds the sequence` | 944 | Whether an item is a word alone in parentheses where the parameters stand: it binds them all as one sequence (spec, seq binding). | 1.1.68.81 |
| `lone word` | 948 | Whether an item is one word, alone or as the one item of a row. | 1.1.68.81 |
| `hole taken` | 955 | The item of a hole: a sign against the number after it is that number negative, as in an expression (A86); any other item as written. | 1.1.68.81 |
| `signed item` | 963 | The number after a mark, negative, when the mark is a sign written against it. | 1.1.68.81 |
| `sign of spelling` | 968 | The same, from the spelling of the mark. | 1.1.68.81 |
| `word of item` | 975 | The word an item writes as a template writes it: a word, the spelling of a mark, the digits of a number; none for any other item. | 1.1.68.81; 1.1.68.83: one question for each kind of S (lint F7) |
| `digits written` | 982 | The value of a whole number written. | 1.1.68.83 |
| `pattern item` | 988 | The item of a part of a pattern: a name may be the word of a constructor; a word binds, so it is no word of a name (the kind of S decides). | 1.1.68.81 |
| `word pattern` | 995 | A word where a pattern stands: `_` matches any value; a word that names nothing is said with the place of its group (`keyword bound`); else a new local (`bound word`). `otherwise` is a pattern only as the whole pattern of an option (`option pattern`). | 1.1.68.81; 1.1.68.83: `otherwise` matches any value too; 1.1.68.116: keywords said |
| `bound word` | 1001 | The local of a word, or the diagnostic of a word bound twice by one group. | 1.1.68.81 |
| `literal pattern` | 1007 | A literal where a pattern stands: the pattern of that value. | 1.1.68.81 |
| `unsigned least` | 1014 | The diagnostic of 9223372036854775808 with no minus before it; one home for expressions and patterns. | 1.1.68.81 |
| `text pattern` | 1019 | A text where a pattern stands: the pattern of that text; one with code in it is said. | 1.1.68.81 |
| `text pieces` | 1024 | The text of a text with no code in it. | 1.1.68.81 |
| `not a pattern` | 1031 | A form that cannot start a pattern, said with what it is (spec: never read as `_`). | 1.1.68.81 |
| `list pattern` | 1036 | The patterns of a list written whole, which is no pattern and is said where it is read (`read pattern`, 1.1.68.129): each a head, the empty list last, so that its names are bound as written and nothing after it is said. | 1.1.68.81 |
| `joint pattern` | 1042 | A pattern joined by operators: `:` gives the pattern of a list that is not empty; any other operator joins no pattern. A suffix is never read in a pattern: an internal error. | 1.1.68.81 |
| `operator pattern` | 1048 | One operator of a joined pattern, by its row (`cons mark`). | 1.1.68.81 |
| `no operator pattern` | 1054 | The diagnostic of an operator that joins no pattern. | 1.1.68.81 |
