# src/main/ridgun/lib/front/meaning/compose.ridgun: function reference

The combiners of stage 4, the reader of names (10 §4, §5; 1.1.68.75, 08 step 2f, TASK-0191): they join the leaves of front/meaning/reader and decide nothing. The tests are TS-COMP-066 (src/test/ridgun/test reader compose.ridgun); the decisions are ASSUMPTIONS A77 to A86.

Why the run is read as a list of operands and word operators, and the operators joined after (and not a tree of marks read by `read marks`, 10 §5): a word operator is an operator only where no reading of its run takes it (A77, A79). Why a value is applied only at the head of a run, and each operand after it is a segment that applies nothing: FR-COMP-014 point 1, `f x y` with `f` a local gives `f` the two operands, and `k x low` gives `k` the value of `low x`; an operand that applied would read `x y` as a call. Why the first part and its item are handed apart from those after them (`head segment`, `readings from`): the value of a head is the first part of the rest, read again; put in front of the rest it would copy the rest at every name of a chain, and a row of n names would cost n² (measured: 300 MB at 4 000 names, 59 MB at 8 000 after). Why a module word is read by the same search in the trie of its module (`module segment`), not by a case: design 10 §1 names it an argument of the search, and ADR-0028 rules 4 and 5 are the readings from the part after it, by the most words (A83). Why the forms of 04 (a text, a lambda, a block, options, `||`, `with`, a mask, an index) are an internal error here: 08 gives their builders to step 2g (TASK-0192), and `read expr` names every kind of S, so none is read by chance.

| Function or type | Line | What it does | Notes |
|---|---|---|---|
| `Env` | 39 | What every function of the stage reads: the rows, the trie and the scope of the section, the locals, the table of marks, the sight of 3d, the variables of the signature, the rows a text with code is built of (`TextSyms`). | 1.1.68.75; 1.1.68.105 |
| `TextSyms` | 42 | The rows a text with code is built of, found once for the program: the text of a value, the join. In `Env` (`env_texts`). | 1.1.68.105 |
| `Segment` | 45 | A segment read: its value, and the parts and their items after it. | 1.1.68.75 |
| `read program` | 51 | Stage 4 (04; 10 §4): the function of every row whose declaration writes the clauses of a function, in the order of the rows. The type of lists of the built-ins, the rows a text with code is built of (`text syms`) and the trie of types are found once, before the functions (an internal error when one is missing), for the sight of 3d each function reads a written type with and for the builder of a text. | 1.1.68.105: the rows of a text |
| `text syms` | 60 | Both rows by their keys (`text row key`), once; nothing when one is missing, which `read program` says as an internal error. | 1.1.68.105 |
| `function rows` | 68 | The rows of functions, with their declarations and items. |   |
| `row of function` | 73 | A row of a function, when its declaration writes one, its items in the order written (3b holds them the last written first; the order of the clauses is the order they are tried). | 1.1.68.106: in the order written (FINDINGS E146) |
| `written fn items` | 79 | The items a declaration of a function writes; none for the other kinds, each named. |   |
| `read function` | 89 | One function: its clauses read in the scope of its section against its template, its parameters at the places of their types in its signature, then numbered (`number locals`); an internal error for a row whose section has no scope. Its Env holds the sight of 3d for its section and the variables of its signature (`clause vars`). | A parameter is known by the place of its type in the signature, where nothing binds.; 1.1.68.105: the rows of a text in its Env |
| `clause vars` | 99 | The variables of the signature of a function, closed: a type written in a clause names those of its signature; a function with no signature has none. | 1.1.68.101, ASSUMPTIONS A103 |
| `clauses written` | 108 | The clauses of the items of a function, in their order: those its signature holds, and those after it at the level of the file. |   |
| `item kind clauses` | 117 | What an item gives of clauses: the items it holds, one clause, or none; each kind named. |   |
| `param places` | 128 | The parameters of a function: a local at the place of each type of its signature before `=>`. |   |
| `slot places` | 133 | The places of the types among the slots of a signature. |   |
| `read expr` | 144 | One expression of S, by its kind. The forms the builders of 04 make into nodes (a text, a lambda, a block, options, parallel lines, `with`, a mask, an index) are read by those builders (08 step 2g). | 1.1.68.75; 1.1.68.83: a block, options, `||` lines, a binding, a lambda by their builders; options in parentheses a function; a row that ends with `||` lines; a block begins a scope (`block start`) |
| `read block` | 177 | A block: its statements in order, each binding its locals for those after it (10 §4: a fold, the locals grow); its value is the value of the last. | 1.1.68.83 |
| `read last` | 183 | The last statement gives the value of the block: a write gives `()`; one that binds a new name is said. | 1.1.68.83 |
| `unread binding` | 193 | The diagnostic of a last statement that binds a name no statement reads. | 1.1.68.83 |
| `read statement` | 198 | One statement before others: `p = e` and `e -> v` give a value its place (`read assign`), `||` lines bind for the rest (`Par`), any other is done before the rest (`Then`). | 1.1.68.83 |
| `read assign` | 210 | A value given its place (`assign form`): `Let`, `LetMut`, `Set`, `FieldSet`; a local bound without `mut` given a new value is said and read as a new local. | 1.1.68.83 |
| `assign named` | 213 | A left side given its value, the subscripts of letters already read as names or subscripts (`left named`): new locals, a mutable one, a setting, a field set, a tensor written (`NWrite`), or `mut` before a subscript said. |   |
| `made call` | 227 | A call: a constructor of a type with a shape form makes the literal of that tensor (`made literal`), any other is a call (`apply`). Every call of stage 4 is made here: a named head, a head with the rest, a call in a hole. No spelling is compared: the type of the constructor is asked (`shaped ctor`). | 1.1.68.102, ASSUMPTIONS A106 |
| `shaped ctor` | 233 | The tensor type a constructor makes, when the row of its type is shaped: the question `shaped row` of 3d, the form 3b wrote in the row, never the name (ASSUMPTIONS A106). | 1.1.68.102, ASSUMPTIONS A106 |
| `shaped owner` | 239 | A constructor and the row of its type: that type, when it has a shape form. |   |
| `made literal` | 247 | The literal of a tensor (FR-COMP-020 point 3): `TensorLiteral` with the tensor type and its dimensions from the list written after its name (`written shape`), the values in row order its parts; any other operand is said (`literal wanted`). Stage 5 types it by its form. | 1.1.68.102, ASSUMPTIONS A106 |
| `literal wanted` | 253 | The diagnostic of the constructor of a tensor with no list written after it: a list value becomes a tensor by `tensor from list`. | 1.1.68.102, ASSUMPTIONS A106 |
| `written shape` | 259 | The dimensions and the values of a list written: a level is a dimension while every item of it is a list written and all have one length (FR-COMP-020 point 3); where that stops, the items are the values (`Tensor [[1, 2], [3]]` is one dimension of two lists). Read on N, where a list written is `NList` and nothing else is, after its values were read once. | 1.1.68.102, ASSUMPTIONS A106 |
| `list items` | 264 | The items of a list written, when the node is one. |   |
| `shape levels` | 268 | The levels of a list written, one dimension each, while `same lists` holds. |   |
| `same lists` | 274 | Every cell a list written and all of one length: that length, and their items in order. |   |
| `list level` | 277 | The fold of `same lists`. |   |
| `pattern callee` | 288 | A constructor in a pattern: one of a type with a shape form is said, a tensor is matched by its shape (`(Tensor[T * n] t)`). | 1.1.68.102, ASSUMPTIONS A106 |
| `shape head` | 295 | The head of a shape form written in a body, read by `tensor head` of 3d with the variables of the signature: the tensor and the type of its element. | 1.1.68.101, ASSUMPTIONS A103 |
| `made tensor` | 303 | A shape form where an expression stands: the tensor of zeros it makes (`TensorZeros`), its sizes by `made sizes`. | 1.1.68.101, ASSUMPTIONS A104 |
| `made sizes` | 306 | The sizes of a tensor made: each an expression read as any other, `0` the size zero and `_` said as a `_` that stands for nothing (FR-COMP-010 point 1); a rank writes no size and is said. | 1.1.68.101, ASSUMPTIONS A104 |
| `made of` | 310 | The node of a tensor made; an error node for a head that was said. |   |
| `tensor pattern` | 316 | A shape form where a pattern stands (FR-COMP-020): `PTensor` with the patterns of its sizes (`size patterns`), then the tensor itself. | 1.1.68.101, ASSUMPTIONS A103 |
| `shaped of` | 319 | The kind of a shape pattern; `PError` for a head that was said. |   |
| `size patterns` | 324 | The patterns of the sizes, in order; a rank `k` is k patterns of any size at it, and a rank that is no number above 0 is said (`rank wanted`). | 1.1.68.101, ASSUMPTIONS A104 |
| `size pattern` | 332 | A size where a pattern stands (FR-COMP-010 point 1): a number the literal, `0` any size, a word binds a local at its own place (`_` matches any); a name written twice is said by the rule of patterns; any other atom is said at it, "a size of a pattern is a number, `_` or a name". | 1.1.68.101, ASSUMPTIONS A104 |
| `wild patterns` | 339 | Patterns of any size, as many as a rank says, at its place. | 1.1.68.101, ASSUMPTIONS A104 |
| `tensor itself` | 345 | The pattern of the tensor itself: none, or one word after the shape form; a part after it is said. |   |
| `named tensor` | 350 | A name after a shape form binds the tensor (`PAs`); `_` matches it without a name; any other pattern is said. |   |
| `mutable written` | 355 | The diagnostic of `mut` before a subscript of a tensor in scope (FR-COMP-031 point 16). |   |
| `sub spelling` | 359 | A subscript as written, for a diagnostic. |   |
| `sub tensor word` | 363 | The word of the tensor of a subscript or an index, for a diagnostic. |   |
| `sub head` | 373 | The word of a tensor before its subscript: a word, or a name with a capital (`M_ij`). |   |
| `read sub` | 385 | A subscript where it is read: the name of its whole spelling when the scope reads it so, else the tensor read along its axes (`NRead`). | ASSUMPTIONS A100 |
| `sub as name` | 392 | The spelling of a subscript of letters that the scope reads as a name; a group of places is always a subscript. | FR-COMP-031 point 16 |
| `named subscript` | 398 | The rule of the scope: a name when the whole spelling is in scope, or when the word before the `_` is not. | FR-COMP-031 point 16 |
| `in scope` | 403 | A local of that spelling, or a name the scope sees that begins with it (`names a word`). |   |
| `left named` | 407 | A left side as the scope reads it, also after `mut`: a subscript of letters that is a name is that word. |   |
| `sub named` | 412 | A subscript of letters that the scope reads as a name, as that word; anything else as it is. |   |
| `sub axes` | 420 | The axes of a subscript: a letter its place (a letter keeps the axis of its place with that letter (`AxisKept`), a place is the value the axis is taken at (`AxisAt`) or, empty, keeps the axis whole; `t_` writes no axis. | ASSUMPTIONS A100 |
| `read along` | 424 | A tensor and the axes of its places. |   |
| `place axis` | 431 | One place of a subscript: empty, the axis kept whole; `i=a..b`, kept with the letter and the range; a range the parser read (`SRange`), kept, a range; a lone letter no local or name reads, kept with that letter; any other place the value the axis is taken at. No mark of a place is read here. | 1.1.68.99, ASSUMPTIONS A101, 1.1.68.104 |
| `letter or value` | 437 | A lone letter keeps its axis with that letter; any other place is the value the axis is taken at. |   |
| `read range` | 442 | The two ends of a range, each a row the parser cut at `..` (`SRange`), read as expressions into `NRange`. |   |
| `free letter` | 446 | A lone word of a place that no local or name of the scope reads and that is a letter of an axis: the last tier of the scope (ADR-0031 rule 1). | 1.1.68.99, ASSUMPTIONS A101 |
| `bound letter` | 452 | The left side of `i=a..b`: one letter of an axis alone; any other is said at it. | 1.1.68.99, ASSUMPTIONS A101 |
| `letter of word` | 457 | The place of a lone word in `axis letters`. |   |
| `ranged` | 462 | The right side of `i=a..b`: a range the parser read (`SRange`); any other is said at it. | 1.1.68.99, ASSUMPTIONS A101, 1.1.68.104 |
| `letter axis` | 466 | A letter as its axis; an internal error for one that is no letter of `axis letters` (the parser lets none through). |   |
| `letter place` | 471 | The place of a letter in `axis letters`. |   |
| `written axes` | 478 | The tensor and the axes of a left side that writes one; an internal error for a left side with none. |   |
| `place written` | 487 | Whether an item of a left side writes a place of a tensor. |   |
| `tuple written` | 492 | The items of a tuple as written. |   |
| `let items` | 496 | The pattern of a left side; a tuple whose items write places of tensors binds a local at the place of each (`t_(0), u_(1) = two 4`). |   |
| `let item` | 501 | One item of such a tuple: a place written gives a local at its place; any other a pattern. |   |
| `written places` | 506 | The places a tuple writes, with their tensors and axes. |   |
| `place write` | 511 | One place written: its tensor and axes. |   |
| `writes before` | 516 | The writes of the places, each the local of its item, before the statements after the binding. |   |
| `rebound` | 520 | The diagnostic of a local bound without `mut` given a new value (spec: immutable by default). | 1.1.68.83 |
| `after write` | 524 | The statements after a write; none gives `()`. | 1.1.68.83 |
| `field named` | 530 | The field of a name, by the readings of the scope from its word with one operand, its record; among several, stage 5 chooses by the type. | 1.1.68.83 |
| `field of lead` | 535 | The fields a reading ends on. | 1.1.68.83 |
| `field of callee` | 539 | A callee as a reference to a field. | 1.1.68.83 |
| `read let` | 544 | A value bound to a pattern: its words are locals of the statements after it. | 1.1.68.83 |
| `ParLine` | 550 | A line of `||`: the value it computes and the name it binds, if one. | 1.1.68.83 |
| `read par` | 555 | `||` lines and the statements after them (04: `Par binds result`, the binds in written order; their graph is found from the locals they use). | 1.1.68.83 |
| `par of lines` | 560 | Lines with no name and nothing after them give the tuple of their values (spec, direct parallel pipe block); else each line names its value. | 1.1.68.83 |
| `is named` | 565 | Whether a line of `||` binds a name. | 1.1.68.83 |
| `line name` | 569 | The name a line binds; one with none is said. | 1.1.68.83 |
| `par tuple` | 574 | The tuple of the lines, each value bound to a local at the place of its line. | 1.1.68.83 |
| `line pat` | 577 | The pattern of the local of a line with no name. | 1.1.68.83 |
| `line var` | 580 | The local of a line with no name, as a value. | 1.1.68.83 |
| `par from binds` | 583 | The values of the lines, read with the locals of every line, and the statements after. | 1.1.68.83 |
| `par result` | 586 | The statements after the lines; none is said. | 1.1.68.83 |
| `par binds` | 590 | The binds of `Par`: each pattern with its value. | 1.1.68.83 |
| `par line parts` | 594 | A line of `||`: `e -> name`, by `pipe form`; else a value with no name. | 1.1.68.83 |
| `par named` | 599 | The name of a line when its last pipe binds. | 1.1.68.83 |
| `no par name` | 603 | The diagnostic of a line of `||` with no name where one is needed. | 1.1.68.83 |
| `read guards` | 610 | Guards: each option a condition, or none when written `otherwise`, and its result (04: `Match []` with conditions). | 1.1.68.83 |
| `guard arm` | 613 | One guard. | 1.1.68.83 |
| `read alternatives` | 620 | Alternatives on a value: each option a pattern that binds its words for its condition and its result (04: `Match [e] arms`; FR-COMP-038 point 3). | 1.1.68.83 |
| `alternative arm` | 623 | One alternative: its pattern, then its condition and result with its locals. | 1.1.68.83 |
| `arm guarded` | 627 | The condition, if one, and the result of an alternative. | 1.1.68.83 |
| `read lambda` | 635 | A lambda: its parameters, the items of its rows, patterns that bind their words for its body (04: `Lambda pats e`, not lifted). | 1.1.68.83 |
| `lambda part` | 640 | A parameter of a lambda: a group of several items with no constructor first is one tuple (FR-COMP-013). | 1.1.68.83 |
| `read options value` | 647 | Options in parentheses as a value: a function of one parameter matched by the alternatives (FR-COMP-038), its local at the place of the parentheses. | 1.1.68.83 |
| `text built` | 654 | A text with code (FR-COMP-025): one call of the join of all its parts, in order (ADR-0022), a piece its text, a code the text of its value; a text with no code is the one text its pieces write (`NLit`). Never a join of two at a time. | 1.1.68.105 |
| `text of part` | 659 | One part: a piece, its text; a code, read as an expression, given to the text of a value. | 1.1.68.105 |
| `pieces only` | 664 | The text the pieces write, when no part is code. | 1.1.68.105 |
| `read with` | 673 | `r with f = v, g = w` (04, the builders of core): the record with those fields changed, `NUpdate`. |   |
| `field given` | 676 | One field of `with` and its value, the field by the readings of the scope (`field named`). |   |
| `read quota` | 681 | A quota: a scope for each setting, the first written the outermost, around the block (FR-COMP-007); the kind of each is the parser's (`SSetting`), carried to `NScope`; a setting the parser could not read is said where it said it. No text of a setting is compared here. | The order of the old reader, which wrapped the first setting around the rest. |
| `read row` | 688 | A row: cut at its marks, told apart at its pipes, read. | 1.1.68.75 |
| `read piped` | 694 | What is before the first pipe, then each pipe on the value so far. | 1.1.68.75 |
| `read after pipe` | 697 | One pipe on the value so far, by `pipe form`: what follows takes the value (`read into`), a word bound where the value is no operand is said, a drop discards it, alternatives are left to the builders of 04. | 1.1.68.75; 1.1.68.83: alternatives by `read alternatives`; a word bound where nothing follows by `bind in expression` |
| `bind in expression` | 707 | A word after the last pipe where no statement follows: a local is the value applied (ASSUMPTIONS A98); any other word said. | 1.1.68.83 |
| `read into` | 714 | What follows a pipe, given its value: in the place of the placeholder written there, or with none as the first part; two placeholders are said (FR-COMP-014 point 2, A92). | 1.1.68.78; 1.1.68.83: after a function value, the value as its first operand (`function first`) |
| `function first` | 724 | Whether what follows a pipe starts with a function value: the value is its first operand (FR-COMP-001 §1, ADR-0043). | 1.1.68.83 |
| `placeholder after first` | 728 | The pieces with a `_` after their first item, where the value goes. | 1.1.68.83 |
| `placeholders` | 732 | The placeholders written at the top of the pieces of a row. | 1.1.68.78 |
| `is placeholder` | 737 | Whether an element is the placeholder word of the registry. | 1.1.68.78 |
| `read flat` | 744 | The pieces of a row between two pipes: the runs read, the operators joined; the value of the pipe before as the first part, or in the place of the placeholder. | 1.1.68.75; 1.1.68.78: the placeholder |
| `read pieces` | 747 | The runs read and the operators between them, in order; the placeholder given the value of the pipe. | 1.1.68.75; 1.1.68.78: the placeholder |
| `held part` | 752 | An element of a run as a part: the value of the pipe for the placeholder. | 1.1.68.78 |
| `lead operand` | 759 | The value of the pipe before, standing before an operator. | 1.1.68.75 |
| `joint value` | 765 | The tree of operators as nodes of N: an operator with its operands is a call of the symbols declared for it; with none, the operator as a value. | 1.1.68.75 |
| `read parts` | 774 | The parts of a run, each classified once. | 1.1.68.75 |
| `masks taken` | 779 | A mask after a part takes the value of that part, in a run and after a pipe (docs/lang/spec.md, sequence masks, the mask selector); a mask first in its run is said, an error left in its place. | One rule for `s(+ _)` and `-> (+ _ +) ->`: the value of a pipe is the part before the mask. |
| `masked parts` | 785 | The parts after one: a mask there takes its value. |   |
| `mask of` | 791 | The places of a mask and its span, when the part is one. |   |
| `part value` | 796 | The value of a part: read when it is still of S. |   |
| `masked` | 803 | A value matched against a tuple of the places of a mask: a local for each place kept, `_` for each dropped; the value kept, or the tuple of those kept. | The local of place k is numbered by the place k + 1 after the start of the mask, inside it, where nothing else binds: S writes a mask as its places (`Mask [Bool]`, 03 §4), without a place for each. |
| `MaskPlace` | 810 | A place of a mask: kept or not, and its local. |   |
| `mask places` | 812 | The places of a mask with their locals. |   |
| `mask pat` | 816 | The pattern of a place: its local when kept, `_` when dropped. |   |
| `kept value` | 820 | The one value kept, or the tuple of those kept. |   |
| `mask alone` | 824 | A mask with no value before it. |   |
| `read run` | 829 | A run: a word operator no reading takes, or a segment with the operands given to its value. The items are those of the parts, one for one. | 1.1.68.75; 1.1.68.84: says a tie of such an operator (`closed tie`) |
| `given operands` | 836 | The value of a head applied to the operands after it, then the rest of the run. | 1.1.68.75 |
| `applied run` | 839 | The value of a head applied to its operands, an operand of the operators, then the rest of the run. | 1.1.68.75 |
| `Operands` | 846 | The operands after a head: each a segment of its own, up to the end of the run or a word operator no reading takes. | 1.1.68.75 |
| `operands from` | 848 | The operands after a head, each a segment. | 1.1.68.75 |
| `word operator first` | 856 | A word operator at the front of a run when no reading from it takes its word (ASSUMPTIONS A77). | 1.1.68.75; 1.1.68.84: an operator written before its operand, alone in parentheses |
| `closed tie` | 869 | An operator written before its operand, in parentheses at the front of a run, where a template declared with a hole first takes it as its first operand too: two readings of one length, said (ADR-0031 rule 4). | 1.1.68.84 |
| `word operator unread` | 874 | Whether a word operator stands as an operator: no reading takes it, and it is written as a word. | 1.1.68.75 |
| `read clause` | 890 | One clause: the items its template reads (`template items`), in the holes of that template (`head items`), read as patterns that bind their words, then its body with those locals (10 §4). | 1.1.68.81 |
| `read arm` | 893 | The arm of a clause: its patterns, no condition, its body read with their locals. | 1.1.68.81 |
| `env with locals` | 896 | The environment with other locals. | 1.1.68.81 |
| `read patterns` | 900 | The patterns of a group, in order: each binds its words for those after it and for the body. | 1.1.68.81 |
| `pattern list` | 903 | The patterns of a list of items, from a group read so far. | 1.1.68.81 |
| `sub pattern` | 908 | A subscript where a pattern stands: letters bind the name of the whole spelling; a group of places is said (written only by `=`). |   |
| `read pattern` | 915 | One pattern of S, by its kind, one clause for each kind; a form that cannot start a pattern is said with what it is. | 1.1.68.81; 1.1.68.82: a word with dots by `word or path` |
| `name pattern` | 940 | A name where a pattern stands: one capital letter (`type letter`, never a type nor a constructor, which 3b refuses) is a local, as a lower word; else a constructor. | 1.1.68.81; 1.1.68.82: a name with dots is a constructor with its path |
| `word or path` | 947 | A word where a pattern stands: a local it binds, or a constructor written with dots. | 1.1.68.82 |
| `pattern of row` | 954 | A row where a pattern stands: cut at its marks, its runs read left to right, the marks joined by their levels. | 1.1.68.81 |
| `pattern piped` | 957 | The pieces of a pattern row joined; a pipe joins no pattern. | 1.1.68.81 |
| `Joins` | 962 | The pieces of a pattern row read so far, the last first, and the words bound by them. | 1.1.68.81 |
| `pattern pieces` | 964 | The pieces of a pattern row, read left to right. | 1.1.68.81 |
| `pattern piece` | 967 | One piece: a run read as a pattern, or a mark kept for the joining. | 1.1.68.81 |
| `place of run` | 971 | The place of a run, from its first item to its last. | 1.1.68.81 |
| `pattern run` | 978 | A run of a pattern: a constructor and the patterns in its holes, found by the readings of the scope as the head of an expression is (10 §3); else one part alone. | 1.1.68.81; 1.1.68.82: a constructor with dots (`dotted pattern`), else `scope pattern` |
| `scope pattern` | 984 | A run of a pattern read by the readings of the scope; a part no reading starts from, alone. | 1.1.68.82 |
| `dotted pattern` | 991 | A constructor written with dots and its parts: its last piece read where its path says; no reading said with its type or its module, a path of no module and no type said. | 1.1.68.82 |
| `pattern reading` | 999 | The best of the readings from the first part of a run, read as a constructor and its parts where the lookup says. | 1.1.68.82 |
| `pattern alone` | 1004 | A part no reading starts from: a shape form is a shape pattern (`tensor pattern`), any other part is read by `part alone`. | 1.1.68.81; 1.1.68.84: any item that is no word |
| `shape written` | 1009 | The shape form of a node of S, when it is one. | 1.1.68.102 |
| `part alone` | 1013 | A part no reading starts from that is no shape form: a pattern by its kind, a variable letter a local; a name with parts no constructor reads, or a part with others after it, is said. |   |
| `pattern lead` | 1022 | A constructor and its parts: the declarations the reading ends on that are constructors, each hole a pattern. | 1.1.68.81; 1.1.68.82: its declarations by `lookup callee` |
| `ctor pattern` | 1029 | The pattern of a constructor, and an item after its parts said. | 1.1.68.81 |
| `pattern fills` | 1033 | The holes of a constructor, read left to right. | 1.1.68.81 |
| `fill pattern` | 1037 | A hole of a constructor: the pattern of its item; a constructor of no part written whole. | 1.1.68.81; 1.1.68.84: a constructor with its parts as a part, said |
| `run item at` | 1044 | The item at a place of a run; one a reading gives is always there. | 1.1.68.81 |
| `head segment` | 1049 | The head of a segment and its value, then the names written after it that take that value, left to right. `p`, `i`: the first part and its item; `ps`, `is`: those after it. | 1.1.68.75; 1.1.68.82: a word with dots first (`dotted segment`), else `named segment` |
| `named segment` | 1054 | The head of a segment of a word without dots: the module its words name, else the readings of the scope. | 1.1.68.82 |
| `part pieces` | 1059 | The pieces of a part written with dots; none for a value of N. | 1.1.68.82 |
| `dotted segment` | 1065 | A name written with dots, the head of a segment: its last piece read where its path says, from the parts after it; a path of no module and no type said. | 1.1.68.82 |
| `dotted lead` | 1070 | The readings from the last piece of a path, in the trie of its module or of the scope; none said by `dotted unread`. | 1.1.68.82 |
| `dotted unread` | 1080 | A name written with dots from whose last piece no reading starts: no such constructor of its type, or no such name of its module. | 1.1.68.82 |
| `path of` | 1088 | Where a name written with dots is read: the longest run of its first pieces that names a module (ADR-0028 rules 7 and 9; A73), the trie of that module, else of the scope; then its last piece alone, or a type and a constructor of it (FR-COMP-045 point 7; A97). | 1.1.68.82 |
| `path left` | 1094 | The pieces after the module: one, a name; two, a type and its constructor; any other number, none. | 1.1.68.82 |
| `no dotted path` | 1099 | The diagnostic of a name written with dots whose pieces before its last two name no module. | 1.1.68.82 |
| `lookup callee` | 1106 | The declarations a reading ends on, of the kinds asked: by the tiers of the scope; after a type written with a dot, the constructors of that type. | 1.1.68.82 |
| `scope segment` | 1110 | The head of a segment read in the trie of the scope; with no reading, the words of a module of the program the section does not see (`unseen segment`). | 1.1.68.75; 1.1.68.78: a module not seen (A90) |
| `scope lead` | 1115 | The best reading of the scope as the head, read with its operands. | 1.1.68.78; 1.1.68.82: the lookup of the scope |
| `unseen segment` | 1121 | Where no name of the scope reads, words that name a module of the program the section does not see: its names written with its word (FR-COMP-012 point 3); only there (ADR-0031 rule 1, A90). | 1.1.68.78 |
| `Reach` | 1128 | Which modules a word in front of a name may name: those the section sees, or every module of the program. | 1.1.68.78 |
| `Owned` | 1132 | The type written before a constructor with a dot, or none. | 1.1.68.82 |
| `Lookup` | 1133 | Where the head of a segment is read: a trie, and the type written before a constructor with a dot, when one is. | 1.1.68.82 |
| `Path` | 1137 | A name written with dots: where it is read, its last piece, and the words of the module its first pieces name. | 1.1.68.82 |
| `module named by` | 1142 | The module the words at the front of a segment name, in a reach: the longest run of bare words, none a local, that names one, a module word after a module word its submodule (ADR-0028 rules 1, 3, 7), with those words. | 1.1.68.75: A83; 1.1.68.78: the reach (A90) |
| `longest module` | 1146 | The words that name a module, while one more word still names one. | 1.1.68.75 |
| `longer module` | 1151 | One more bare word, not a local, after the words of a module. | 1.1.68.75 |
| `module by words` | 1157 | A module by its words: one the section sees (its own, an import, an alias: ADR-0028 rule 2), a submodule of the module the words before named (rule 7), or in the reach of the program any module of it. | 1.1.68.78 |
| `module segment` | 1168 | After the words of a module, the reading from the part that follows them in the trie of that module: a name of the module (rule 4) or its operator after the first operand (rule 5), by the most words; nothing there is said (rule 6). | 1.1.68.75: A83 |
| `module lead` | 1175 | The head read in the trie of the module; with no reading there, the diagnostic of rule 6 at the part, with the names of the module whose words are all there in another order. | 1.1.68.75; 1.1.68.77: the names in another order (ASSUMPTIONS A89); 1.1.68.82: the lookup of the module |
| `module unread` | 1179 | The diagnostic of ADR-0028 rule 6: the module, that no name of it reads from what follows, and the hint given. | 1.1.68.75 |
| `read lead` | 1185 | The value of the head, and the parts and items after it. | 1.1.68.75; 1.1.68.79: a reading whose last hole takes the rest; 1.1.68.82: takes a `Lookup`, not a trie |
| `rest fill` | 1210 | The place where the hole that takes the rest starts, if the reading has one. | 1.1.68.79 |
| `read rest call` | 1218 | A named head whose last hole takes the rest: the fills before it, then the operands from its place, each a segment, up to the end of the run or a word operator no reading takes (A93). | 1.1.68.79; 1.1.68.82: its declarations by `lookup callee` |
| `rest operands` | 1224 | The call with its fixed operands and those of the rest, made by `made call`, and the parts and items after them. | 1.1.68.79 |
| `is rest` | 1227 | Whether a fill is the hole that takes the rest. | 1.1.68.79 |
| `chained` | 1193 | The value of a segment as the first part of the rest, read again while a name takes it. | 1.1.68.75 |
| `taken by name` | 1198 | The value taken by the name after it, and read again; a diagnostic said, the value stands. | 1.1.68.75; 1.1.68.82: the lookup of the scope |
| `read call` | 1203 | A named head: a call of the declarations its reading ends on, by the tiers, with its fills read. | 1.1.68.75; 1.1.68.82: its declarations by `lookup callee` |
| `read fill` | 1233 | A hole filled by one part, a value or a local; or by a name written whole. | 1.1.68.75; 1.1.68.79: the rest is read by `read rest call`, an internal error here; 1.1.68.84: a call |
| `named value` | 1241 | A name written whole: with no operand, the value of its call; with operands open, the function as a value (a function, a constructor, a field). | 1.1.68.76: operands open (ASSUMPTIONS A87) |
| `whole of` | 1245 | A name written whole; the constructor of a tensor so written has no list of values, and is said. | 1.1.68.102, ASSUMPTIONS A106 |
| `whole name` | 1250 | The value of a name written whole: its call with no operand, the function itself with operands open. | 1.1.68.76 |
| `first value` | 1255 | The value of a part that no name reads from: a local, a value of S read by its kind, a value of N. | 1.1.68.75 |
| `local word` | 1262 | The local a bare word, or a variable letter a pattern bound, stands for. | 1.1.68.75; 1.1.68.100: a variable letter (A102) |
| `part span` | 1269 | The place of a part. | 1.1.68.75 |
| `part at` | 1275 | The part at a place of a segment; one the reading gives is always there, so its absence is an internal error at the segment. | 1.1.68.75 |
| `parts span` | 1281 | The place of the first n parts: from the start of the first to the end of the last (`nth part`). | 1.1.68.75 |
| `parts placed` | 1286 | The first n parts of a run whose first part is read apart, by their places from 0: what the fills of a reading read in log n. The rest of the run is walked, never copied with the first part in front of it, so a row of n names read left to right costs n log n. | 1.1.68.102 |
| `nth part` | 1290 | The part k places from the first, or the last when the run is shorter: the end of `parts span`, walked. | 1.1.68.102 |
| `first parts` | 1296 | The first n parts. | 1.1.68.75 |
| `spans of` | 1302 | The place of values, from the first to the last. | 1.1.68.75 |
| `end named` | 1307 | A template as the diagnostics write it. | 1.1.68.75 |
| `sym template` | 1310 | The template of a row as the diagnostics write it. | 1.1.68.75 |
| `literal` | 1317 | A literal of S as a literal of N. | 1.1.68.75; 1.1.68.81: its diagnostic from `unsigned least` |
