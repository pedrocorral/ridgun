# src/main/ridgun/lib/front/meaning/reader.ridgun: function reference

The leaves of stage 4, the reader of names (10 §6; 1.1.68.72, 08 step 2f, TASK-0191): a row cut at the marks of its operators, the pieces between its pipes, and the operators joined by the levels of one table (common/builtins, `operators`). A run is read by its parts: `classify`, `best reading`, `operator callee` (1.1.68.73). The decisions are ASSUMPTIONS A77, A79 and A80; the tests are TS-COMP-066. Why the levels are used after the runs are read and not in `cut at marks`, as 10 §2 draws it: a word operator is an operator only where no reading of its run takes it, and it stands below the marks of comparison (FINDINGS E102); building the tree in the cut would need the word operators before any name is read, which docs/lang/spec.md does not allow. Why the tree is generic in its operands and not built of N at once: the leaf is tested on texts, and the operands of N are built by the reader after `operator callee` (10 §4, `read operator`).

Why `Part` is `InS SExpr | InN NExpr` and not `Written SExpr | Cut MarkTree` (10 §2): under A79 the left side of a pipe and the head of a segment arrive read, as N, not as a tree to read; `Written` is a type of front/meaning/declare. Why `Lead` and not `Head`: the name is a type of front/meaning/sigs.

Why `pipe form` asks the modules below a node of the trie (template, `takes subject`) and not the readings: FR-COMP-014 point 3 counts a template with more words (`3 -> scaled` with `_ scaled by _` is a call that lacks `by`), and a reading ends only where a whole template ends; a walk under the node would cost as many nodes as the templates below it, the modules below cost the smaller of two maps (FR-COMP-047). Why `statement form` does not decide `e -> v` itself: whether `v` is bound is the rule of `pipe form`, its one home (10 §7); the statement says only that its row ends in a pipe to one item (`EndsInPipe`), and the reader of a block asks `pipe form` (ASSUMPTIONS A81).

| Function or type | Line | What it does | Notes |
|---|---|---|---|
| `Joint` | 38 | The operators of a row joined: an operand; an operator with its operands (none: the operator as a value); the place of an operand that is missing, said in a diagnostic. `Suffixed`: an operand and what a suffix makes of it (1.1.68.128). | 1.1.68.72 |
| `Lead` | 42 | The head of a segment (10 §2 `Head`; the name is taken by front/meaning/sigs): the reading with the most words; its first part, a value, when no name reads from it; none, said in a diagnostic. | 1.1.68.73 |
| `join operators` | 52 | The operators of a row joined by their levels and by how they join (common/builtins, `operators`): a higher level first; at one level, those that join from the left from the left, those that join from the right from the right, and two that join neither way are said. An operator written before its operand takes the expression of the levels above its own (`not a == b` is the negation of `a == b`); with no operand after it, it is the operator as a value. `row`: the place of the row, where an operand missing at its end is said. | 1.1.68.72 |
| `climb` | 56 | The expression of the levels from `least` up at the front of the list, and what is after it. | 1.1.68.72 |
| `operand of` | 60 | One operand: an operand read, or an operator written before its operand with what it takes. A suffix where an operand stands: the operand missing before it, said. | 1.1.68.72 |
| `prefix operand` | 68 | An operator written before its operand, with the expression of the levels above its own; alone, as a value, when no operand follows. | 1.1.68.72 |
| `starts operand` | 74 | Whether an operand starts the list: an operand read, or an operator written before its operand. A suffix starts none. | 1.1.68.72 |
| `joined from` | 82 | The operators after an operand that join at the level `least` or above, each with the operand after it. A suffix that joins at `least` or above takes the operand before it (`Suffixed`) and the joining goes on. | 1.1.68.72 |
| `takes left` | 92 | Whether an operator after an operand takes it as its left operand at the level `least`. `as` joins from the left. | 1.1.68.72 |
| `right level` | 102 | The least level of the operand after an operator: its own when it joins from the right, the next above it otherwise. | 1.1.68.72 |
| `no chain` | 107 | Two operators of one level that join neither way, one after the other (`a < b < c`). | 1.1.68.72 |
| `applied one` | 113 | An operator with its one operand. | 1.1.68.72 |
| `applied two` | 116 | An operator with its two operands. | 1.1.68.72 |
| `whole joined` | 120 | The whole row joined: nothing may be left after the expression. A suffix left over is said as an operator is. | 1.1.68.72 |
| `left over` | 128 | An operator left after the whole expression: one written before its operand, after an operand; the pipe, which `pipe pieces` cuts before the operators are joined. `as` left over is an internal error, as the operators that join from the left. | 1.1.68.72 |
| `end of row` | 137 | The empty place at the end of a row. | 1.1.68.72 |
| `classify` | 145 | Whether a part may be a word of a name: a bare word, with whether it is a local, a constructor's word, and a mark the table of operators has not, by its spelling; every other part is a value. Nothing is opened and the scope is not asked. | 1.1.68.73; 1.1.68.84: words in parentheses (`closed item`) |
| `part item` | 159 | The item a part is; none for a mark the table of marks has not. | |
| `pipe placed` | 172 | The parts of a run in the order they are read. The value of a pipe is the first operand of the name the run begins with after it, also of one whose first word is a local (`6 -> next start` is `next start 6`). Where no name begins there, a function value, a local, a lambda or options in parentheses, takes it: the value stands after it, as at a `_` written there (FR-COMP-001 §1, ADR-0043). | |
| `name begun` | 179 | Whether a name of the scope that takes the value of a pipe begins with part e, which the parts ps follow. | |
| `function written` | 185 | A function value written as such: a local, a lambda, options in parentheses. | |
| `lambda written` | 190 | — | |
| `options in paren` | 194 | — | |
| `mark item` | 155 | A mark the table of operators has not, by its spelling; a number not in the table is an internal error. | 1.1.68.73 |
| `best reading` | 169 | The head of a segment from the readings from its first item: the one with the most words, then the one whose holes hold the longest names written whole. Two such that read the items otherwise are said with both templates, and none is the head. It takes one reading and the others, so there is always a best; the head with no reading is `no reading`. | 1.1.68.73; 1.1.68.77: takes the items after the first and the trie, for the names in another order; 1.1.68.78: the longest names in the holes (A91); 1.1.68.150: then the reading that reads every item (FR-COMP-005 point 1); 1.1.68.180: one order (`goodness`) in one walk |
| `Best` | 175 | The best of the readings seen so far, and those as good as it, in their order. | — |
| `better kept` | 178 | The best with one more reading, x, of n items. | — |
| `goodness` | 187 | How good a reading of n items is, what decides first in front: its words; those of the names written whole in its holes, for the longer name comes first in a hole too, a local that makes it longer a word of it (ADR-0031 rule 3; ASSUMPTIONS A91); and whether it reads every item. | — |
| `items left out` | 191 | 0 for a reading of all n items, less for any other. | — |
| `first apart` | 197 | The first difference of two lists of numbers, item by item; 0 when there is none. | — |
| `filled words` | 212 | The words of the names written whole in the holes of a reading. | 1.1.68.78 |
| `fill words` | 215 | The words of one fill: none for an item or the rest, its items for a name written whole. | 1.1.68.78; 1.1.68.79: the rest; 1.1.68.84: a call, by the words of its name |
| `unfilled words` | 223 | The words of the name of a call in a hole: the items it spans that none of its fills covers (the longer name first, ADR-0031 rule 3). | 1.1.68.84 |
| `most words` | 203 | The most words of the readings. | 1.1.68.73 |
| `with words` | 209 | The readings with that many words. | 1.1.68.73 |
| `same reading` | 233 | Whether two readings are one: the same symbols at their ends, the same next item, and the same operands as written, a word or a local in a hole by its spelling (ASSUMPTIONS A115). | 1.1.68.73; 1.1.68.148 |
| `same fills` | 237 | Fills are one when they are of one kind, span the same items and end on the same symbols. | — |
| `same fill` | 243 | Whether two fills are one, of the same kind. | — |
| `syms ending` | 252 | The symbols the scope sees where a name ends. | — |
| `fills as written` | 255 | The fills of a reading with each word or local in a hole at the first place it is written. | 1.1.68.148 |
| `fill as written` | 258 | One fill so. | 1.1.68.148 |
| `first bare` | 265 | The place of the first item that is the bare word. | 1.1.68.148 |
| `one reading` | 272 | The head, when every other reading with as many words reads alike; else the two said. | 1.1.68.73 |
| `no reading` | 278 | The head with no reading: a value or a local first; a bare word said, with the first word after it that no name starts (`out of place`), or the names whose words are all in the segment in another order. | 1.1.68.73; 1.1.68.77: the names in another order (A89); 1.1.68.84: a name in parentheses is the value in parentheses |
| `word next` | 290 | The word written right after the first, when names of the scope begin with the first and none goes on with it. | — |
| `bare word` | 297 | The word an item is, when it may be a word of a name and is no local: what `removed name said` (surface) reads. | 1.1.68.171 |
| `stray word` | 302 | The first word after the head that starts no name of the scope and is no local. |  |
| `spaced name` | 311 | A word written with `_` whose parts are the words of a name of the scope: a name is written with spaces between its words. |  |
| `other order` | 317 | The names whose words are all in the segment from a word, in another order: the hint said after a fault of no reading (design 10 §6). | 1.1.68.77; 1.1.68.84: none from a name in parentheses |
| `order names` | 323 | The hint as text: nothing for no name. | 1.1.68.77; 1.1.68.84: each name once |
| `par written` | 332 | The lines of `||` a statement is, alone or as the one item of a row. | 1.1.68.83 |
| `mutable checked` | 338 | The word `mut` binds: said when it names nothing (`mut otherwise = 1`); true when it names a local. | 1.1.68.116 |
| `head items` | 347 | The items of a clause's row in the holes of the template of its own symbol (10 §6): a word as that word, a mark by its spelling, a number by its digits; a word not in its place, an item more or one missing said with the template; no other name looked up. | 1.1.68.81 |
| `word missing` | 361 | A word of a template that is not in its place in a clause, said at what stands there. | |
| `head from` | 351 | The items from one slot on, kept in a list the last first. | 1.1.68.81; 1.1.68.152: a subscript of letters there is its whole word (`named whole`) |
| `holes only` | 369 | Whether only holes are left of a template: where `(s)` binds every parameter as one sequence. |   |
| `slot is hole` | 835 | A hole or a last hole that takes the rest; not a word of the template. |   |
| `binds the sequence` | 372 | Whether an item is a word alone in parentheses where the parameters stand: it binds them all as one sequence (spec, seq binding). | 1.1.68.81 |
| `hole taken` | 378 | The item of a hole: a sign against the number after it is that number negative, as in an expression (A86); any other item as written. | 1.1.68.81 |
| `signed item` | 386 | The number after a mark, negative, when the mark is a sign written against it. | 1.1.68.81 |
| `sign of spelling` | 391 | The same, from the spelling of the mark. | 1.1.68.81 |
| `word of item` | 398 | The word an item writes as a template writes it: a word, the spelling of a mark, the digits of a number; none for any other item. | 1.1.68.81; 1.1.68.83: one question for each kind of S (lint F7) |
| `literal pattern` | 406 | A literal where a pattern stands: the pattern of that value. | 1.1.68.81 |
| `text pattern` | 414 | A text where a pattern stands: the pattern of that text; one with code in it is said. | 1.1.68.81 |
| `text pieces` | 419 | The text of a text with no code in it. | 1.1.68.81 |
| `list pattern` | 426 | The patterns of a list written whole, which is no pattern and is said where it is read (`read pattern`, 1.1.68.129): each a head, the empty list last, so that its names are bound as written and nothing after it is said. | 1.1.68.81 |
| `joint pattern` | 432 | A pattern joined by operators: `:` gives the pattern of a list that is not empty; any other operator joins no pattern. A suffix is never read in a pattern: an internal error. | 1.1.68.81 |
| `operator pattern` | 438 | One operator of a joined pattern, by its row (`cons mark`). | 1.1.68.81 |
| `no operator pattern` | 444 | The diagnostic of an operator that joins no pattern. | 1.1.68.81 |
| `fullest` | 448 | The readings that use the most words. | — |
