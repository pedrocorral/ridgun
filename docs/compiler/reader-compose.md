# src/main/ridgun/lib/front/meaning/compose.ridgun: function reference

The combiners of stage 4, the reader of names (10 §4, §5): the reading of a row and of each of its parts, which calls itself, and the joins of the leaves around it. What decides or says a fault from what it reads, with no reading of a part, is a leaf in the file named for what it reads: front/meaning/reader and the ten files of the sections below (reading, declaring, letters, shapes, targets, lines, guarding, agents, runs, paths). Why: the design session asked on 2026-12-18 that compose keep the joins only (law 6, wiring apart from work); a leaf is a function that reaches no reading of a part, found from the calls, so the line between the two is a fact of the code and not a choice. Not chosen: one file of leaves (it would be a second compose by size, 1100 lines read for any one decision); a file per section of compose (its sections are by form of the language, and several hold readings that call themselves, which cannot leave compose). The tests are TS-COMP-066 (src/test/ridgun/test reader compose.ridgun); the decisions are ASSUMPTIONS A77 to A86.

Why the run is read as a list of operands and word operators, and the operators joined after (and not a tree of marks read by `read marks`, 10 §5): a word operator is an operator only where no reading of its run takes it (A77, A79). Why a value is applied only at the head of a run, and each operand after it is a segment that applies nothing: FR-COMP-014 point 1, `f x y` with `f` a local gives `f` the two operands, and `k x low` gives `k` the value of `low x`; an operand that applied would read `x y` as a call. Why the first part and its item are handed apart from those after them (`head segment`, `readings from`): the value of a head is the first part of the rest, read again; put in front of the rest it would copy the rest at every name of a chain, and a row of n names would cost n² (measured: 300 MB at 4 000 names, 59 MB at 8 000 after). Why a module word is read by the same search in the trie of its module (`module segment`), not by a case: design 10 §1 names it an argument of the search, and ADR-0028 rules 4 and 5 are the readings from the part after it, by the most words (A83). Why the forms of 04 (a text, a lambda, a block, options, `||`, `with`, a mask, an index) are an internal error here: 08 gives their builders to step 2g (TASK-0192), and `read expr` names every kind of S, so none is read by chance.

| Function or type | Line | What it does | Notes |
|---|---|---|---|
| `read program` | 55 | Stage 4 (04; 10 §4): the function of every row whose declaration writes the clauses of a function, in the order of the rows. The type of lists of the built-ins, the rows a text with code is built of (`text syms`) and the trie of types are found once, before the functions (an internal error when one is missing), for the sight of 3d each function reads a written type with and for the builder of a text. | 1.1.68.105: the rows of a text; 1.1.68.148 |
| `read function` | 67 | One function: its clauses read in the scope of its section, the declarations written again checked (`duplicates said`), its arms merged, its locals and nodes numbered. | A parameter is known by the place of its type in the signature, where nothing binds.; 1.1.68.105: the rows of a text in its Env; 1.1.68.120; 1.1.68.148 |
| `held in` | 77 | What the reading of a function says: a type error with no holder gets the function (`held by`, ADR-0035 point 5). |  |
| `param places` | 82 | The parameters of a function: a local at the place 3d gives each parameter of its signature (the first type of its piece, FR-COMP-013 point 1). Before 1.1.68.111 a local for each type written, so `fn :: count Page Int` with `count p` had two parameters where its signature has one, `Page Int`. |  1.1.68.111: reads `signed_places`; `slot places` is gone |
| `read expr` | 90 | One expression of S, by its kind. The forms the builders of 04 make into nodes are read by those builders; a text and an index wait for theirs (08 step 2g). |
| `read block` | 128 | A block: its statements in order, each binding its locals for those after it (10 §4: a fold, the locals grow); its value is the value of the last. | 1.1.68.83 |
| `read last` | 135 | The last statement gives the value of the block: a write gives `()`; one that binds a new name is said. | 1.1.68.83; 1.1.68.150: a left side of places alone writes them and gives `()` |
| `all places` | 144 | Whether a left side is places alone (`v_(0), v_(5) = …`): it writes them and binds no name. | 1.1.68.150 |
| `read statement` | 151 | One statement before others: `p = e` and `e -> v` give a value its place (`read bound`), `||` lines bind for the rest (`Par`), any other is done before the rest (`Then`). | 1.1.68.83 |
| `read bound` | 167 | A value given its place (`assign form`): a word (`word bound`), new locals, a new local that may change, a field of a record, elements by an index; `writes` says whether a word with letters may write a tensor, which only `=` does. |  |
| `then done` | 176 | — | 1.1.68.164 |
| `element write` | 179 | — | 1.1.68.164 |
| `elements given` | 186 | What a value given to a word that reads no local does. A word with letters writes the elements of the tensor of the word before its `_` when the value reads elements and that word reads a local (`a_i = a_i + b_i`; one that is no tensor is refused by its type, FR-COMP-031 AC-28); else it is a new name, as any other word. | 1.1.68.164 |
| `elements give` | 191 | — | 1.1.68.164 |
| `word bound` | 198 | A value given to a word, by what it does there (`giving`): known at once, one statement; decided by the types, a new local with the value each answer makes of it (`value by types`), and then what the word was: given its new value, or bound already (`settled by types`). | 1.1.68.164 |
| `new name` | 208 | The one new local of a word: with letters, its value has the letters of the result; without, a word as any pattern binds it. | 1.1.68.164 |
| `already bound` | 213 | — | 1.1.68.164 |
| `sub written` | 218 | A word with letters as the subscript it is written as; any other expression as it is. | 1.1.68.164 |
| `value by types` | 225 | The value of a statement whose left side the types decide: written into the elements of the tensor where the word writes; elsewhere the value of the new local, with the letters of the result. | 1.1.68.164 |
| `value there` | 234 | — | 1.1.68.164 |
| `node by types` | 239 | The node of a choice, with the meaning each answer has. | 1.1.68.164 |
| `meaning by types` | 243 | — | 1.1.68.164 |
| `local bound` | 250 | The new local of a local put value x, and the statements after it. | 1.1.68.164 |
| `let given` | 255 | — | 1.1.68.165 |
| `let one` | 262 | — | 1.1.68.165 |
| `set there` | 267 | What the local of a word is given, once the value has its own: the value, where it is a name; the setting of the local bound with `mut`; nothing, where the value was written into a tensor. | 1.1.68.165 |
| `done there` | 273 | — | 1.1.68.165 |
| `names given below` | 276 | — | 1.1.68.172 |
| `said by types` | 283 | What the answers say of the word, before the statements after it; nothing is written when none says anything, or there is one answer, whose statement said it. | 1.1.68.165 |
| `some meaning` | 288 | — | 1.1.68.164 |
| `is given` | 292 | — | 1.1.68.164 |
| `word said` | 297 | What is said of a word given a value: a name bound already, and one that no line after it reads. | 1.1.68.165 |
| `mutable bound` | 307 | `mut w = e`: a new local that may change, whatever the word read; a word with letters that would write the elements of a tensor is said there (FR-COMP-031 AC-28). | 1.1.68.164 |
| `mutable gives` | 314 | — | 1.1.68.164 |
| `mutable give` | 317 | — | 1.1.68.164 |
| `mutable settled` | 321 | — | 1.1.68.164 |
| `element refused` | 327 | — | 1.1.68.164 |
| `made tensor` | 335 | A shape form where an expression stands: the tensor of zeros it makes (`TensorZeros`), its sizes by `made sizes`. | 1.1.68.101, ASSUMPTIONS A104 |
| `filled tensor` | 339 | A shape form with the value of every element (`SFilled`): the head, the sizes, then the value read as any expression, the first part of `TensorFilled` (ASSUMPTIONS A110). | 1.1.68.127 |
| `made sizes` | 342 | The sizes of a tensor made: each an expression read as any other, `0` the size zero and `_` said as a `_` that stands for nothing (FR-COMP-010 point 1); a rank writes no size and is said. | 1.1.68.101, ASSUMPTIONS A104 |
| `made of` | 346 | The node of a tensor made of the form given (`TensorZeros`, `TensorFilled`); an error node for a head that was said. |   |
| `tensor pattern` | 352 | A shape form where a pattern stands (FR-COMP-020): `PTensor` with the patterns of its sizes (`size patterns`), then the tensor itself. | 1.1.68.101, ASSUMPTIONS A103 |
| `size patterns` | 356 | The patterns of the sizes, in order; a rank `k` is k patterns of any size at it, and a rank that is no number above 0 is said (`rank wanted`). | 1.1.68.101, ASSUMPTIONS A104 |
| `wild patterns` | 362 | Patterns of any size, as many as a rank says, at its place, each put at the end of the list. | 1.1.68.101, ASSUMPTIONS A104 |
| `tensor itself` | 368 | The pattern of the tensor itself: none, or one word after the shape form; a part after it is said. |   |
| `read sub` | 376 | A subscript where it is read: the name of its whole spelling when the scope reads it so, else the tensor read along its axes (`NRead`). | ASSUMPTIONS A100 |
| `sub axes` | 383 | The axes of a subscript: a letter its place (a letter keeps the axis of its place with that letter (`AxisKept`), a place is the value the axis is taken at (`AxisAt`) or, empty, keeps the axis whole; `t_` writes no axis. | ASSUMPTIONS A100 |
| `read along` | 387 | A tensor and the axes of its places. |   |
| `place axis` | 397 | One place of a subscript in parentheses (FR-COMP-010 points 2 and 3): what it selects, the whole axis (a place left empty, or `..`), a range from one end to the other, or a value, the index the axis is taken at, read as any expression (a name no local or declaration gives is said as such); after `arg`, the axis kept is given whole to the function of a map, which stands before a value in no place. A letter keeps what was written (the algebra of indices, FR-COMP-010 point 2): alone, the value of the name of that word when the scope has one, else an index; `j=e`, the value e at the letter j; `i=a..b`, the index i from a to b. Stage 5 says which build where. |
| `letter given` | 410 | `i=a..b`, the index i from a to b, and `j=e`, the value e at the letter j (FR-COMP-010 point 2). A left side `bound letter` refused makes the place one node in error, its right side not read (one fault for one cause, as E284). |
| `read range` | 416 | The two ends of a range, each a row the parser cut at `..` (`SRange`), read as expressions into `NRange`. |   |
| `written axes` | 420 | The tensor and the axes of a left side that writes one; an internal error for a left side with none. |   |
| `place written` | 425 | Whether an item of a left side writes a place of a tensor. |   |
| `let items` | 430 | The pattern of a left side; a tuple whose items write places of tensors binds a local at the place of each (`t_(0), u_(1) = two 4`). A tuple in parentheses there is said first (`parenthesized left`, ADR-0025, 1.1.68.129). |   |
| `let parts` | 433 | The left of `=` read: a tuple written gives its parts, each a place written or a part (`let item`); any other node one part (`left pattern`). | 1.1.68.129 |
| `let item` | 438 | One item of such a tuple: a place written gives a local at its place; any other a pattern. A part that is no place written is a `left pattern` (1.1.68.129). |   |
| `left pattern` | 445 | A part of the left of `=`: a name or a pattern that takes every value of its type (docs/lang/spec.md, what binds; ADR-0040); a literal takes one, and is said: "'4' cannot be the left of '='" (1.1.68.129). | 1.1.68.129 |
| `written places` | 473 | The places a tuple writes, with their tensors and axes. |   |
| `place write` | 478 | One place written: its tensor and axes. |   |
| `after write` | 484 | The statements after a write; none gives `()`. | 1.1.68.83 |
| `read let` | 489 | A value bound to a pattern: its words are locals of the statements after it. | 1.1.68.83; 1.1.68.150: nothing after it gives `()` (`after write`) |
| `read par` | 500 | `||` lines and the statements after them (04: `Par binds result`, the binds in written order; their graph is found from the locals they use). | 1.1.68.83 |
| `par of lines` | 505 | Lines with no name and nothing after them give the tuple of their values (spec, direct parallel pipe block); else each line names its value. | 1.1.68.83 |
| `par tuple` | 511 | The tuple of the lines, each value bound to a local at the place of its line. | 1.1.68.83 |
| `par from binds` | 514 | The values of the lines, read with the locals of every line, and the statements after. | 1.1.68.83 |
| `par result` | 517 | The statements after the lines; none is said. | 1.1.68.83 |
| `par line parts` | 522 | A line of `||`: `e -> name`, by `pipe form`; else a value with no name. | 1.1.68.83 |
| `par line split` | 530 | A line whose pipe goes to a name or a place has the value before that pipe; one whose pipe goes on into a call names nothing, and its value is the whole line. |  |
| `par target` | 539 | What a line's pipe goes to: an element of a tensor, a name, or nothing a line binds. The word at the end of a line whose value is read after it names that value, a name of the scope too (FR-COMP-014 point 3); in lines that give the tuple of their values it is a call where the scope says so. |  |
| `is bare word` | 550 | — |  |
| `read guards` | 560 | Guards: each option a condition, or none when written `otherwise`, and its result (04: `Match []` with conditions). A guard block covers every case, so its last option is `otherwise` (FR-COMP-038 "Guards" 5, "Alternatives" 5): nothing falls to the next clause; else `ended guards` says it. Up to 1.1.68.114 stage 4 read such a block without a word, where the old reader refused it. | 1.1.68.83; 1.1.68.115: `ended guards` |
| `guard arm` | 563 | One guard. | 1.1.68.83 |
| `read alternatives` | 570 | Alternatives on a value: each option a pattern that binds its words for its condition and its result (04: `Match [e] arms`; FR-COMP-038 point 3). | 1.1.68.83 |
| `option pattern` | 577 | The pattern of an option: `otherwise` alone, the option every value takes (FR-COMP-046), or a pattern that binds its words for the condition and the result. The option every other value takes is never `_` alone (FR-COMP-038 "Alternatives" 3, `wild option`); `_` inside a pattern, or with a condition, matches as anywhere. Anywhere else `otherwise` names nothing. | 1.1.68.116; 1.1.68.117: `| _ =>` said |
| `option read` | 583 | The pattern of an option with `_` alone set aside: `otherwise`, the option every value takes, or a pattern that binds its words. | 1.1.68.117 |
| `alternative arm` | 588 | One option of alternatives on a value: its pattern by `option pattern`, its condition after the first `and`, its result. | 1.1.68.83; 1.1.68.116: `option pattern` |
| `arm guarded` | 593 | The condition, if one, and the result of an alternative. | 1.1.68.83 |
| `option scope` | 599 | What the condition and the result of an option see: the locals its first pattern binds, which are those of each other. | 1.1.68.169 |
| `named alike` | 605 | The patterns `or` joins give the same names (FR-COMP-038, several patterns for one result, point 4), each name one local: the one the first pattern binds. A name one pattern lacks is said at it. | 1.1.68.169 |
| `bound as` | 611 | — | 1.1.68.169 |
| `way said` | 620 | A pattern of which something was said is one in error, with the pattern written under it. | 1.1.68.172 |
| `local paired` | 624 | — | 1.1.68.169 |
| `names lacking` | 629 | The names of one pattern that another, x, does not give; none of a pattern in error, which was said. | 1.1.68.169 |
| `read lambda` | 638 | A lambda: its parameters, the items of its rows, patterns that bind their words for its body (04: `Lambda pats e`, not lifted). Each parameter is a name, `_` or a tuple of them (`parameter list`); a lambda whose parameters were refused is a node in error (`lambda node`, 01-rules E2, E415). | 1.1.68.83 |
| `lambda node` | 645 | The lambda, or a node in error when its parameters said a fault. |  |
| `parameter list` | 650 | The parameters of a lambda, each read by `read parameter`, bound in the order written. | 1.1.68.129 |
| `read parameter` | 655 | A parameter of a lambda is a name, `_` or a tuple of them (docs/lang/spec.md, lambdas; ADR-0040 point 1), read as a pattern; `parameter checked` says the rest (1.1.68.129). | 1.1.68.129 |
| `read options value` | 660 | Options in parentheses as a value: a function of one parameter matched by the alternatives (FR-COMP-038), its local at the place of the parentheses. | 1.1.68.83 |
| `text built` | 667 | A text with code (FR-COMP-025): one call of the join of all its parts, in order (ADR-0022), a piece its text, a code the text of its value; a text with no code is the one text its pieces write (`NLit`). Never a join of two at a time. | 1.1.68.105 |
| `text of part` | 672 | One part: a piece, its text; a code, read as an expression, given to the text of a value. | 1.1.68.105 |
| `read with` | 680 | `r with f = v, g = w` (04, the builders of core): the record with those fields changed, `NUpdate`. |   |
| `field given` | 683 | One field of `with` and its value, the field by the readings of the scope (`field named`). |   |
| `read quota` | 688 | A quota: a scope for each setting, the first written the outermost, around the block (FR-COMP-007); the kind of each is the parser's (`SSetting`), carried to `NScope`; a setting the parser could not read is said where it said it. No text of a setting is compared here. | The order of the old reader, which wrapped the first setting around the rest. |
| `agent read` | 699 | `agent f s`, `agent sink f s, …` (FR-COMP-009 points 1 and 7): the call of the row of its kind with the step as a value (the longest name written whole at the head, else the first item), the first state one row if written, and for a sink its mailbox and its drain. | 1.1.68.142 |
| `agent state of` | 706 | The first state, one row, if written. | 1.1.68.142 |
| `read row` | 712 | A row: cut at its marks, told apart at its pipes, read. | 1.1.68.75 |
| `read piped` | 718 | What is before the first pipe, then each pipe on the value so far. | 1.1.68.75 |
| `read after pipe` | 721 | One pipe on the value so far, by `pipe form`: what follows takes the value (`read into`), a word bound where the value is no operand is said, a drop discards it, alternatives are left to the builders of 04. | 1.1.68.75; 1.1.68.83: alternatives by `read alternatives`; a word bound where nothing follows by `bind in expression` |
| `bind in expression` | 731 | A word after the last pipe where no statement follows: a local is the value applied (ASSUMPTIONS A98); any other word said. | 1.1.68.83 |
| `read into` | 739 | What follows a pipe, given its value: in the place of the placeholder written there, or with none as the first part; two placeholders are said (FR-COMP-014 point 2, A92). | 1.1.68.78; 1.1.68.83: after a function value, the value as its first operand (`function first`) |
| `read flat` | 749 | The pieces of a row between two pipes: the runs read, the operators joined; the value of the pipe before as the first part, or in the place of the placeholder. | 1.1.68.75; 1.1.68.78: the placeholder |
| `read pieces` | 752 | The runs read and the operators between them, in order; the placeholder given the value of the pipe. | 1.1.68.75; 1.1.68.78: the placeholder |
| `read parts` | 760 | The parts of a run, each classified once. | 1.1.68.75 |
| `masks taken` | 765 | A mask after a part takes the value of that part, in a run and after a pipe (docs/lang/spec.md, sequence masks, the mask selector); a mask first in its run is said, an error left in its place. | One rule for `s(+ _)` and `-> (+ _ +) ->`: the value of a pipe is the part before the mask. |
| `masked parts` | 771 | The parts after one: a mask there takes its value. |; 1.1.68.150: a selector too (`selector of`) |
| `part value` | 778 | The value of a part: read when it is still of S. |   |
| `read run` | 784 | A run: a word operator no reading takes, or a segment with the operands given to its value. The items are those of the parts, one for one. `as` reads the type after it (`typed suffix`). A word operator is one only where its form starts (`form starts`). | 1.1.68.75; 1.1.68.84: says a tie of such an operator (`closed tie`) |
| `typed suffix` | 793 | An operator written after its operand with a type after it (`as U8`), then the rest of the run: the type read (`width of`), and a `Suffix` that makes `NWidth` of the operand, from the operand to the type (FR-COMP-031 point 13; ASSUMPTIONS A111). Called only where `form starts` saw the type. | 1.1.68.128 |
| `given operands` | 798 | The value of a head applied to the operands after it, then the rest of the run. | 1.1.68.75 |
| `applied run` | 801 | The value of a head applied to its operands, an operand of the operators, then the rest of the run. | 1.1.68.75 |
| `operands from` | 806 | The operands after a head, each a segment. A word operator ends them only where its form starts (`form starts`, 1.1.68.128). | 1.1.68.75 |
| `read clause` | 822 | One clause: the items its template reads (`items of decl`), in the holes of that template (`head items`), read as patterns that bind their words, then its body with those locals (10 §4). | 1.1.68.81; 1.1.68.150: a sequence binding holds its number of values (`sequence bound`) |
| `read arm` | 827 | The arm of a clause: its patterns, no condition, its body read with their locals. | 1.1.68.81 |
| `read patterns` | 831 | The patterns of a group, in order: each binds its words for those after it and for the body. | 1.1.68.81 |
| `pattern list` | 834 | The patterns of a list of items from a binding, by `bounds read`. | 1.1.68.81 |
| `sub pattern` | 839 | A subscript where a pattern stands: letters bind the name of the whole spelling; a group of places is said (written only by `=`). |   |
| `read pattern` | 846 | One pattern of S, by its kind, one clause for each kind; a form that cannot start a pattern is said with what it is. A list is matched by `[]` and `(x:xs)`: a list written with elements is said at its `[`, "'[' cannot be a pattern", its pattern kept (`list pattern`) so that its names are bound and nothing after it is said again (docs/lang/spec.md; FINDINGS A120; 1.1.68.129). | 1.1.68.81; 1.1.68.82: a word with dots by `word or path` |
| `name pattern` | 875 | A name where a pattern stands: one capital letter (`type letter`, never a type nor a constructor, which 3b refuses) is a local, as a lower word; else a constructor. | 1.1.68.81; 1.1.68.82: a name with dots is a constructor with its path |
| `word or path` | 882 | A word where a pattern stands: a local it binds, or a constructor written with dots. | 1.1.68.82 |
| `pattern of row` | 889 | A row where a pattern stands: cut at its marks, its runs read left to right, the marks joined by their levels. | 1.1.68.81 |
| `pattern piped` | 892 | The pieces of a pattern row joined; a pipe joins no pattern. | 1.1.68.81 |
| `pattern pieces` | 896 | The pieces of a pattern row, read left to right. | 1.1.68.81 |
| `pattern piece` | 899 | One piece: a run read as a pattern, or a mark kept for the joining. | 1.1.68.81 |
| `pattern run` | 906 | A run of a pattern: a constructor and the patterns in its holes, found by the readings of the scope as the head of an expression is (10 §3); else one part alone. | 1.1.68.81; 1.1.68.82: a constructor with dots (`dotted pattern`), else `pattern in scope` |
| `pattern in scope` | 912 | A run of a pattern read by the readings of the scope; a part no reading starts from, alone. | 1.1.68.82 |
| `dotted pattern` | 919 | A constructor written with dots and its parts: its last piece read where its path says; no reading said with its type or its module, a path of no module and no type said. | 1.1.68.82 |
| `pattern reading` | 927 | The best of the readings from the first part of a run, read as a constructor and its parts where the lookup says. | 1.1.68.82 |
| `pattern alone` | 932 | A part no reading starts from: a shape form is a shape pattern (`tensor pattern`), any other part is read by `part alone`. | 1.1.68.81; 1.1.68.84: any item that is no word |
| `part alone` | 937 | A part no reading starts from that is no shape form: a pattern by its kind, a variable letter a local; a name with parts no constructor reads, or a part with others after it, is said. |   |
| `run in error` | 946 | A run of a pattern in error at its first part: said, with the patterns of the parts after it, which bind their names as written, so the body says nothing more of them. |  |
| `pattern lead` | 951 | A constructor and its parts: the declarations the reading ends on that are constructors, each hole a pattern. | 1.1.68.81; 1.1.68.82: its declarations by `lookup callee` |
| `pattern fills` | 958 | The holes of a constructor, read left to right by `bounds read`; a hole that cannot be read is a pattern in error, so the constructor keeps its number of parts. | 1.1.68.81 |
| `fill pattern` | 962 | A hole of a constructor: the pattern of its item; a constructor of no part written whole. | 1.1.68.81; 1.1.68.84: a constructor with its parts as a part, said |
| `head segment` | 969 | The head of a segment and its value, then the names written after it that take that value, left to right. `p`, `i`: the first part and its item; `ps`, `is`: those after it. | 1.1.68.75; 1.1.68.82: a word with dots first (`dotted segment`), else `named segment` |
| `named segment` | 974 | The head of a segment of a word without dots: the module its words name, else the readings of the scope. | 1.1.68.82 |
| `dotted segment` | 982 | A name written with dots, the head of a segment: its last piece read where its path says, from the parts after it; a path of no module and no type said; a head in error is the whole segment, read no further (E284). | 1.1.68.82; E460: the parts after a head in error are not read |
| `dotted lead` | 987 | The readings from the last piece of a path, in the trie of its module or of the scope; none said by `dotted unread`. | 1.1.68.82 |
| `dotted unread` | 997 | A name written with dots from whose last piece no reading starts: no such constructor of its type, or no such name of its module. | 1.1.68.82 |
| `segment in scope` | 1001 | The head of a segment read in the trie of the scope; with no reading, the words of a module of the program the section does not see (`unseen segment`). | 1.1.68.75; 1.1.68.78: a module not seen (A90) |
| `unnamed lead` | 1007 | The head no name of the scope reads. | 1.1.68.165 |
| `lead from scope` | 1011 | What a head read in the names of the section gives, with the parts after it. | 1.1.68.165 |
| `unseen segment` | 1017 | Where no name of the scope reads, words that name a module of the program the section does not see: its names written with its word (FR-COMP-012 point 3); only there (ADR-0031 rule 1, A90). Else, from a word that is no local, `not imported`. | 1.1.68.78 |
| `not imported` | 1029 | Words that read a name of a module the section does not see (`program trie`) are said as that name, which does not arrive (FR-COMP-032 point 5, E411); words no module reads are said by `lead in scope`. |  |
| `arrives not` | 1036 | The text of FR-COMP-032 point 5 for the longest reading: of the names it reads, the first the scope does not see, at its place (FINDINGS E446). |  |
| `names unseen` | 1042 | That text for the declarations a name ends on. |  |
| `NameRead` | 1047 | A name a reading reads: the place of its first part, from 0, and where its words end. |  |
| `names read` | 1050 | The names a reading reads, in the order written, each with its place (`NameRead`): its own, then those in its holes. |  |
| `names filling` | 1053 | Those of its holes. |  |
| `name filling` | 1056 | Those of one hole: a name written whole, or the name of a call and those of its holes. |  |
| `module segment` | 1067 | After the words of a module, the reading from the part that follows them in the trie of that module: a name of the module (rule 4) or its operator after the first operand (rule 5), by the most words; nothing there is said (rule 6). | 1.1.68.75: A83 |
| `module lead` | 1074 | The head read in the trie of the module; with no reading there, the diagnostic of rule 6 at the part, with the names of the module whose words are all there in another order; the segment ends there, its parts not read (E284). | 1.1.68.75; 1.1.68.77: the names in another order (ASSUMPTIONS A89); 1.1.68.82: the lookup of the module |
| `read lead` | 1081 | The value of the head, and the parts and items after it. | 1.1.68.75; 1.1.68.79: a reading whose last hole takes the rest; 1.1.68.82: takes a `Lookup`, not a trie |
| `rest fill` | 1136 | The place where the hole that takes the rest starts, if the reading has one. | 1.1.68.79 |
| `read rest call` | 1144 | A named head whose last hole takes the rest: the fills before it, then the operands from its place, each a segment, up to the end of the run or a word operator no reading takes (A93). | 1.1.68.79; 1.1.68.82: its declarations by `lookup callee` |
| `rest operands` | 1150 | The call with its fixed operands and those of the rest, made by `made call`, and the parts and items after them. | 1.1.68.79 |
| `chained` | 1092 | The value of a segment as the first part of the rest, read again while a name takes it: a name of the scope (`subject in scope`), or a name written with the words of its module after the value (`module path of parts`, `subject in module`). | 1.1.68.75; 1.1.68.119: `subject unread`; on os2/warp, step 2: a name written with its module after a value (FINDINGS E268). Why not a second reading of the dotted word as a Value item: the module's trie is the one place its names are read (ADR-0028 rule 4), so the value is read there as at the head of a segment. |
| `subject in scope` | 1097 | The readings of the scope from the value; none: `subject unread`; else the best, taken by its name in the scope. | on os2/warp, step 2 |
| `subject in module` | 1103 | The readings of the module from the value and the last piece of the dotted word; none: read with the scope, as before; else the best, taken by its name in the trie of the module. | on os2/warp, step 2 |
| `module path of parts`, `module path` | 1661 | The path of a dotted word at the first of the parts when its first pieces name a module; none for a constructor after its type (`Result.Ok`), which takes no value before it. | on os2/warp, step 2 |
| `subject unread` | 1117 | A value no reading takes as the first operand of the name after it: when a name of the scope takes a value before the word that follows and that word reads as a head, the value is its operand whatever follows (ADR-0031 rule 2), so the words stand out of their places and that is said (`no reading`, design 10 §6), never the value applied to that reading; a word that reads nothing is said where it is read; else the value stands alone. | 1.1.68.119 |
| `taken by name` | 1123 | The value taken by the name after it, read where the reading was found (the scope or the module, its `Lookup`), and read again; a diagnostic said, the value stands. | 1.1.68.75; 1.1.68.82: the lookup of the scope |
| `read call` | 1129 | A named head: a call of the declarations its reading ends on, by the tiers, with its fills read; with no fill and holes left open, the name given as a value (`made or whole`). | 1.1.68.75; 1.1.68.82: its declarations by `lookup callee`; 1.1.68.112: `made or whole` |
| `read fill` | 1155 | A hole filled by one part, a value or a local; or by a name written whole. | 1.1.68.75; 1.1.68.79: the rest is read by `read rest call`, an internal error here; 1.1.68.84: a call |
| `called with` | 1165 | A name and its operands, read, with `k` holes left open: what the name says, what they say, and the call, whether it heads an expression or fills a hole. Of the type of a tensor written in parentheses only that is said: what its operands say comes from the same fault. `touched`: whether the part after the name touches it. | 1.1.68.165 |
| `first value` | 1171 | The value of a part that no name reads from: a local, a value of S read by its kind, a value of N. | 1.1.68.75 |
| `word node` | 1180 | The node of a word that may read a local, by what it reads: a local; none, the word then read as one that names no local, a word with letters as the elements of a tensor; or the two meanings, stage 5 keeping the one the types say, with what reading each said (ASSUMPTIONS A158). | 1.1.68.164 |

**Why what a word reads is a choice the types decide (FR-COMP-010 point 2, FR-COMP-031 point 16; ASSUMPTIONS A158, FINDINGS E632).** `b_ji = e` makes the tensor `b` when `e` is a tensor, and binds the name `b_ji` when it is not; only the types say which, and stage 4 knows none. So the locals hold, for each word, what it reads as a `Choice`: a local, none, or one of two by whether some locals hold a tensor. After `b_ji = e` with the new local l, `b` reads l if l is a tensor and what it read before if not, and `b_ji` reads no local if l is a tensor (its elements are then read through `b`) and l if not. Every question about a word is asked of that one value: `word node` reads it (`NByType` where there is a choice), and `giving` says what a value given to it does, a new local, the new value of a `mut`, or a write of elements. Two questions in a row with the same answer are one (`either`), so k names on one word ask one question of k locals, and a word reads its tensor through its own local alone (`tensor named`), so a read costs the same whatever k is. Not chosen: a local with one word it hides, followed one step (the way before E632): the word of three names read the second, and a value given to it went to the newest; reading the whole statement once for each meaning, which is 2^k readings of the line and binds its lambdas in each; deciding by the scope alone (a tensor only when `b` is one already), which would make `b_ji = a_ij` a name, against point 16; a default meaning for an unknown type, which would build a program that may run wrong (law 5). A letter in parentheses is an index (`Indexed`), or a letter given a value (`AxisNamed`: `j=e`, or a letter alone that names a value of the scope, which stage 6 says under the algebra).

**How a statement whose word the types decide is written.** Its value goes to a new local once (`local bound`): written into the elements of the tensor where the word writes, itself elsewhere (`value by types`); what the word was is settled after it (`settled by types`): the new value of a `mut`, or the fault of a name bound already. A write that stage 5 keeps names nothing, and T has it as any write (`let written`), so its loop is the loop of a write known at once.

## `lib/front/meaning/reading.ridgun`

A leaf of stage 4, the reader of names: What every reading of stage 4 reads (10 §4): the environment of the stage, a segment, the operands and joins a reading gives, the paths of names looked up, and the parts of a row by their spans. Each function decides or says a fault from what it reads; front/meaning/compose joins them.

| Function or type | Line | What it does | Notes |
|---|---|---|---|
| `Env` | 36 | What every function of the stage reads: the rows, the trie and the scope of the section, the locals, the table of marks, the sight of 3d, the variables of the signature, the rows a text with code is built of (`TextSyms`). | 1.1.68.75; 1.1.68.105 `env_program` is the trie of every module of the program, made once and asked only where no name of the scope reads (E850); `env_section` is the number of the section, which an error of a name not found is asked by. |
| `FormSyms` | 40 | The rows a form of the grammar is built of, found once for the program: the text of a value and the join, the agent and the sink. In `Env` (`env_forms`). | 1.1.68.105; agents 1.1.68.142 (was `TextSyms`) |
| `Segment` | 43 | A segment read: its value, and the parts and their items after it. | 1.1.68.75 |
| `form syms` | 46 | The four rows by their keys (`form row key`), once; nothing when one is missing, which `read program` says as an internal error. | 1.1.68.142 (was `text syms`) |
| `form sym` | 52 | The row of one form, by its key. | 1.1.68.165 |
| `Axed` | 58 | A tensor and its axes (04: the tensor and its index list; ASSUMPTIONS A100). | 1.1.68.112 |
| `words before` | 64 | The bare words that stand right before an item of a row, in their order. | 1.1.68.146 |
| `Operands` | 70 | The operands after a head: each a segment of its own, up to the end of the run or a word operator no reading takes. | 1.1.68.75 |
| `sequence bound` | 81 | One local of a clause where the template has two holes or more binds them all as one sequence, and holds their number. | 1.1.68.150 |
| `env with locals` | 86 | The environment with other locals. | 1.1.68.81 |
| `Joins` | 90 | The pieces of a pattern row read so far, the last first, and the words bound by them. | 1.1.68.81 |
| `Reach` | 94 | Which modules a word in front of a name may name: those the section sees, or every module of the program. | 1.1.68.78 |
| `Owned` | 98 | The type written before a constructor with a dot, or none. | 1.1.68.82 |
| `Lookup` | 100 | Where the head of a segment is read: a trie, and the type written before a constructor with a dot, when one is. | 1.1.68.82 |
| `Path` | 104 | A name written with dots: where it is read, its last piece, and the words of the module its first pieces name. | 1.1.68.82 |
| `local word` | 107 | The local a bare word, or a variable letter a pattern bound, stands for. | 1.1.68.75; 1.1.68.100: a variable letter (A102) |
| `local spelled` | 112 | — | 1.1.68.164 |
| `part span` | 117 | The place of a part. | 1.1.68.75 |
| `part at` | 123 | The part at a place of a segment; one the reading gives is always there, so its absence is an internal error at the segment. | 1.1.68.75 |
| `touching` | 130 | Whether the part at a place and the one after it touch, as `Tensor(Int)` and never `Tensor (Int)`. It is asked of the parts and not of what they are read as: the value of a group in parentheses stands where what it holds does. | 1.1.68.165 |
| `parts span` | 136 | The place of the first n parts: from the start of the first to the end of the last (`nth part`). | 1.1.68.75 |
| `parts placed` | 141 | The first n parts of a run whose first part is read apart, by their places from 0: what the fills of a reading read in log n. The rest of the run is walked, never copied with the first part in front of it, so a row of n names read left to right costs n log n. | 1.1.68.102 |
| `nth part` | 145 | The part k places from the first, or the last when the run is shorter: the end of `parts span`, walked. | 1.1.68.102 |
| `first parts` | 151 | The first n parts. | 1.1.68.75 |
| `spans of` | 157 | The place of values, from the first to the last. | 1.1.68.75 |
| `spans from` | 162 | What a call takes in the source, from its head, whose span is given, to its last operand. | |
| `templates of` | 167 | The names of the scope as the diagnostics write them, by their templates. | 1.1.68.165 |
| `literal` | 172 | A literal of S as a literal of N. | 1.1.68.75; 1.1.68.81: its diagnostic from `unsigned least` |
| `value slot` | 73 | A slot of a template that takes a value: a hole, or the rest. | |
| type `ParTarget` | 60 | — | |
## `lib/front/meaning/declaring.ridgun` (188 lines)

A leaf of stage 4, the reader of names: The written items of a section joined into the functions of stage 4 (10 §5): their clauses, the rows of the functions, and what is declared twice or merged. Each function decides or says a fault from what it reads; front/meaning/compose joins them.

| Function or type | Line | What it does | Notes |
|---|---|---|---|
| type `FnRow` | 33 | A row of a function: its number, its declaration, the items it writes, in the order written (3b holds them the last written first: the order of the clauses is the order they are tried). | 1.1.68.111 |
| `function rows` | 35 | The rows of functions, with their declarations and items. |   |
| `row of function` | 41 | A row of a function, when its declaration writes one, its items in the order written (3b holds them the last written first; the order of the clauses is the order they are tried). | 1.1.68.106: in the order written (FINDINGS E146) |
| `section trie put` | 49 | The trie of the names of each section, made once (`section trie`). | 1.1.68.148 |
| `clause vars` | 54 | The variables of the signature of a function, closed: a type written in a clause names those of its signature; a function with no signature has none. | 1.1.68.101, ASSUMPTIONS A103 |
| type `WrittenClause` | 61 | A clause as written: the row left of `=`, the body, the number of the declaration of the function it is written under (0 for the first signature, 1 for the one written again, and so on) and the place of that signature. | 1.1.68.111; 1.1.68.120 |
| `clauses written` | 66 | The clauses written the items of a function, in their order, each with the number of its declaration and the place of that declaration's signature. | 1.1.68.107: the number of its declaration, for `arms merged` (FINDINGS E147); 1.1.68.120 |
| type `ItemClauses` | 73 | What an item gives the clauses of a function: the items nested in a signature, one clause, or none. | 1.1.68.111 |
| `item kind clauses` | 77 | What an item gives to the clauses of a function: the items of a signature, one clause (with the number and place of its declaration), or nothing. | 1.1.68.107; 1.1.68.120 |
| type `DeclaredArm` | 88 | An arm of a function with the number of its declaration and the place of that declaration's signature. | 1.1.68.120 |
| `duplicates said` | 99 | FR-COMP-005 point 3: a declaration written again joins the earlier ones when each of its clauses takes a constructor none of them names (the first constructor of its patterns); any other stops the build, said at its signature (ADR-0035 rule 4). The constructors named grow by declaration: the earlier ones are a map by the number of their symbol, the current one a list joined to the map when the next declaration starts, so each clause costs log n. The arms of one declaration follow each other (`clauses written`), so a declaration refused skips only its own; what it named is not taken and its arms are no part of the function, so that one fault is said once (its clauses are not said to be never reached) and the declarations after it are judged as written. `told` says what is known of the file of a place. | 1.1.68.120 |
| `declarations refused` | 107 | The arm each declaration refused is refused by, in their order. | 1.1.68.173 |
| `arms after decl` | 117 | The arms that follow those of one declaration: drops the leading arms of that number and stops at the first of another. | 1.1.68.141 (was a filter of all the rest) |
| `duplicate fn` | 124 | The fault of a declaration written again that does not join: "duplicate function definition '<name>'", in the function, at its signature. | 1.1.68.120 |
| `arm ctor` | 128 | The first constructor the patterns of an arm take, if any (`first ctor`). | 1.1.68.120 |
| `first ctor` | 131 | The first pattern of a list that is a constructor, as its callee. | 1.1.68.120 |
| `arm ctors` | 136 | The constructors named so far by a declaration, with the first one of an arm added. | 1.1.68.120 |
| `callee candidates` | 142 | The symbols a callee may be: one, or those the scope did not choose among. | 1.1.68.141 |
| `ctor taken earlier` | 148 | Whether an earlier declaration names a constructor the callee may be (any of its symbols in the map). | 1.1.68.141 (was `callee among`, a filter of a list) |
| `ctors taken with` | 151 | The map of the constructors named, with the symbols of one callee put in. | 1.1.68.141 |
| `arms merged` | 161 | The arms of a function written in one declaration or in several, in the order they are tried: those of one stay as written; of several, the arms with given shapes in the order written, then those that take every value, the last declaration first. One walk. | 1.1.68.107; 1.1.68.120 |
| `of one declaration` | 169 | Whether every arm is of one declaration: they then stand as written. | 1.1.68.175 |
| `arm takes all` | 174 | An arm with no condition and no guards whose every pattern is a new local or `_`. | 1.1.68.107 |
| `has guards` | 179 | A result that is guards: a match of no value. | 1.1.68.107 |
| `pat takes all` | 183 | A pattern that takes every value: a new local or `_`. | 1.1.68.107 |

## `lib/front/meaning/letters.ridgun`

A leaf of stage 4, the reader of names: Names with letters (FR-COMP-010 point 2, FR-COMP-031 point 16; ASSUMPTIONS A158): which locals have letters, how a subscript is spelled, the letters a subscript names and the axes they give. Each function decides or says a fault from what it reads; front/meaning/compose joins them.

| Function or type | Line | What it does | Notes |
|---|---|---|---|
| `unread binding` | 33 | The diagnostic of a last statement that binds a name no statement reads. | 1.1.68.83 |
| `word letters` | 38 | The word before the last `_` of a word and the codes of the letters after it, when it is written as a subscript (`b_ji`). | 1.1.68.164 |
| `lettered subscript` | 44 | A word written as a subscript, as that subscript. | 1.1.68.164 |
| `letter codes` | 49 | — |
| `named tensor` | 54 | A name after a shape form binds the tensor (`PAs`); `_` matches it without a name; any other pattern is said. |   |
| `mutable written` | 59 | The diagnostic of `mut` before a subscript of a tensor in scope (FR-COMP-031 point 16). |   |
| `sub spelling` | 63 | A subscript as written, for a diagnostic. |   |
| `sub tensor word` | 67 | The word of the tensor of a subscript or an index, for a diagnostic. |   |
| `sub as name` | 78 | The spelling of a subscript of letters that the scope reads as a name; a group of places is always a subscript. Its whole spelling is `sub full`. | FR-COMP-031 point 16 |
| `sub named` | 84 | An item of a row that the scope reads as a name by its whole spelling is that word. | 1.1.68.164 |
| `named subscript` | 93 | The rule of the scope: a name when the whole spelling is in scope, or when the word before the `_` is not. | FR-COMP-031 point 16; 1.1.68.152: the word before the `_` counts only as a tensor of the scope (`tensor in scope`) |
| `held named` | 100 | The locals where one of ls holds what was asked. Of a tensor: the word before the `_` of w reads that local when it may read it, for one word names one tensor (FR-COMP-031 point 16). | 1.1.68.165 |
| `reads elements` | 107 | Whether a value reads elements, by the types where they decide it: some node of it does. | 1.1.68.164 |
| `either read` | 110 | — | 1.1.68.164 |
| `node elements` | 116 | Whether a node reads elements: a subscript of letters where its whole spelling is no name, or one with an index at one of its places in parentheses (`t_(j, i)`, `m_(i=0..2, 1)`). | 1.1.68.164 |
| `is index place` | 126 | A place that is an index of the algebra (`place axis`): a letter alone that is no name of the scope, or a letter that runs over a range. | 1.1.68.164 |
| `tensor in scope` | 134 | A tensor of the scope by its word (FR-COMP-031 point 16): a local, or a name that is that word alone; a name of more words that begins with it is none. | 1.1.68.152 |
| `letter alone` | 138 | A place that is one letter alone: its code. |
| `given axis` | 144 | An axis written after `arg`: kept, it is given to the function; a value fixes it, and is said. |
| `bound letter` | 150 | The left side of `i=a..b`: one letter of an axis alone; any other is said at it. |
| `letter of word` | 155 | — |
| `letter axis` | 159 | — |
| `letter number` | 166 | The axis a letter names: any letter, one byte, its code (the owner, 2026-12-17); any other word names none. | 1.1.68.150 |
| `in scope` | 90 | — | |
## `lib/front/meaning/shapes.ridgun`

A leaf of stage 4, the reader of names: The shapes of values made and matched (spec.md "Tensors"; FR-COMP-020): calls of constructors, literals, the shapes of patterns of tensors and lists, a value made or whole. Each function decides or says a fault from what it reads; front/meaning/compose joins them.

| Function or type | Line | What it does | Notes |
|---|---|---|---|
| `made call` | 35 | A call: a constructor of a type with a shape form makes the literal of that tensor (`made literal`), any other is a call (`apply`). Every call of stage 4 is made here: a named head, a head with the rest, a call in a hole. No spelling is compared: the type of the constructor is asked (`shaped ctor`). | 1.1.68.102, ASSUMPTIONS A106 |
| `brackets asked` | 43 | What is said of a call that writes the type of a tensor in parentheses, `Tensor(Int, 2)`: the constructor of a type with a shape, touched (`touching`) by an operand that is no list written. | 1.1.68.165 |
| `shaped ctor` | 50 | The tensor type a constructor makes, when the row of its type is shaped: the question `shaped row` of 3d, the form 3b wrote in the row, never the name (ASSUMPTIONS A106). | 1.1.68.102, ASSUMPTIONS A106 |
| `shaped owner` | 56 | A constructor and the row of its type: that type, when it has a shape form. |   |
| `made literal` | 64 | The literal of a tensor (FR-COMP-020 point 3): `TensorLiteral` with the tensor type and its dimensions from the list written after its name (`written shape`), the values in row order its parts; any other operand is said (`literal wanted`). Stage 5 types it by its form. | 1.1.68.102, ASSUMPTIONS A106 |
| `literal wanted` | 70 | The diagnostic of the constructor of a tensor with no list written after it: a list value becomes a tensor by `tensor from list`. | 1.1.68.102, ASSUMPTIONS A106 |
| `written shape` | 76 | The dimensions and the values of a list written: a level is a dimension while every item of it is a list written and all have one length (FR-COMP-020 point 3); where that stops, the items are the values (`Tensor [[1, 2], [3]]` is one dimension of two lists). Read on N, where a list written is `NList` and nothing else is, after its values were read once. | 1.1.68.102, ASSUMPTIONS A106 |
| `list items` | 81 | The items of a list written, when the node is one. |   |
| `shape levels` | 85 | The levels of a list written, one dimension each, while `same lists` holds. |   |
| `same lists` | 91 | Every cell a list written and all of one length: that length, and their items in order. |   |
| `list level` | 94 | The fold of `same lists`. |   |
| `pattern callee` | 105 | A constructor in a pattern: one of a type with a shape form is said, a tensor is matched by its shape (`(Tensor[T * n] t)`). | 1.1.68.102, ASSUMPTIONS A106 |
| `shape head` | 112 | The head of a shape form written in a body, read by `tensor head` of 3d with the variables of the signature: the tensor and the type of its element. | 1.1.68.101, ASSUMPTIONS A103 |
| `shaped of` | 117 | The kind of a shape pattern; `PError` for a head that was said. |   |
| `size pattern` | 123 | A size where a pattern stands (FR-COMP-010 point 1): a number the literal, `0` any size, a word binds a local at its own place (`_` matches any); a name written twice is said by the rule of patterns; any other atom is said at it, "a size of a pattern is a number, `_` or a name". | 1.1.68.101, ASSUMPTIONS A104 |
| `place of run` | 130 | The place of a run, from its first item to its last. | 1.1.68.81 |
| `shape written` | 134 | The shape form of a node of S, when it is one. | 1.1.68.102 |
| `ctor pattern` | 138 | The pattern of a constructor, and an item after its parts said. | 1.1.68.81 |
| `run item at` | 143 | The item at a place of a run; one a reading gives is always there. | 1.1.68.81 |
| `is rest` | 156 | Whether a fill is the hole that takes the rest. | 1.1.68.79 |
| `made or whole` | 150 | The call of a name with the operands written; with none and holes open, the name as a value, as a name written whole in a hole is (`whole of`, design 10 §1). | 1.1.68.112 |
| `named value` | 162 | A name written whole: with no operand, the value of its call; with operands open, the function as a value (a function, a constructor, a field). | 1.1.68.76: operands open (ASSUMPTIONS A87) |
| `whole of` | 166 | A name written whole; the constructor of a tensor so written has no list of values, and is said. | 1.1.68.102, ASSUMPTIONS A106 |
| `whole name` | 171 | The value of a name written whole: its call with no operand, the function itself with operands open. | 1.1.68.76 |

## `lib/front/meaning/targets.ridgun`

A leaf of stage 4, the reader of names: The left sides of statements: what a write names (a place, a tuple, a field on a path), and what a statement rebinds. Each function decides or says a fault from what it reads; front/meaning/compose joins them.

| Function or type | Line | What it does | Notes |
|---|---|---|---|
| `PlaceWrite` | 34 | The places of tensors a tuple writes (`t_(0), u_(1) = two 4`): each takes the value of its item through a local at its place, written after the binding and before the statements after it. | 1.1.68.112 |
| `tuple written` | 36 | The items of a tuple as written. |   |
| `parenthesized left` | 41 | The names of a result of several values are bound without parentheses (ADR-0025): a tuple in parentheses at the left of `=` is said, `write a, b = e, not (a, b) = e`. | 1.1.68.129 |
| `in parentheses` | 48 | A tuple written in parentheses starts before its first part; `a, b` starts with it (the spans of S say what was written). | 1.1.68.129 |
| `literal written` | 52 | A literal as written, for a diagnostic. | 1.1.68.129 |
| `opening` | 59 | The place of the first byte of a node: the opener of a group, where a list written as a pattern is said. | 1.1.68.129 |
| `writes before` | 62 | The writes of the places, each the local of its item, before the statements after the binding. |   |
| `rebound` | 66 | The diagnostic of a local bound without `mut` given a new value (spec: immutable by default). | 1.1.68.83 |
| `field named` | 73 | The field of a name, by the readings of the scope from its word with one operand, its record; among several, stage 5 chooses by the type. | 1.1.68.83; 1.1.68.153: a field written with dots is read where its path says (`path of`) |
| `field on path` | 78 | The field of the last piece of a path, in the trie of its module; a path of no module is said. | 1.1.68.153 |
| `field in` | 83 | The field of a word in a trie, by its readings with one operand; none is said with the field as written. | 1.1.68.153 |
| `field of lead` | 88 | The fields a reading ends on. | 1.1.68.83 |
| `field of callee` | 92 | A callee as a reference to a field. | 1.1.68.83 |

## `lib/front/meaning/lines.ridgun`

A leaf of stage 4, the reader of names: The `||` lines (FR-COMP-009): the names a line binds, its targets, and the faults of its places and indices. Each function decides or says a fault from what it reads; front/meaning/compose joins them.

| Function or type | Line | What it does | Notes |
|---|---|---|---|
| `ParLine` | 34 | A line of `||`: the value it computes and the name it binds, if one. | 1.1.68.83 |
| `line name` | 48 | The name a line binds; one with none is said. | 1.1.68.83 |
| `line pat` | 63 | The pattern of the local of a line with no name. | 1.1.68.83 |
| `line var` | 66 | The local of a line with no name, as a value. | 1.1.68.83 |
| `par binds` | 75 | The binds of `Par`: each pattern with its value. | 1.1.68.83 |
| `no par name` | 124 | The diagnostic of a line of `||` with no name where one is needed. | 1.1.68.83 |
| `written tensor` | 116 | — | |
| `element told` | 121 | The first name written twice of an element with its place, when there is one. | 1.1.68.175 |
| `is placed` | 42 | — | |
| `binds nothing` | 36 | — | |
| `woven` | 56 | The patterns of the lines in their order: those read for the named lines, and a local at its place for a line that writes an element. | |
| `twice written` | 103 | A tensor word and its numbers, for each place; one written again by a later line is said there. | |
| `unnumbered at` | 89 | — | |
| `element written` | 111 | — | |
| `literal number` | 98 | — | |
| `par places said` | 80 | The places the lines write: each written with numbers, and no two lines one element of one tensor. | |
| `line target` | 69 | — | |
| `places unnumbered` | 85 | — | |
| `written indices` | 93 | The places after the tensor, as written: `t[i, j]` and `t_(i, j)`. | |
## `lib/front/meaning/guarding.ridgun`

A leaf of stage 4, the reader of names: Guards, spreads, wild options and the parameters of lambdas: what ends a guard, what a spread matches, and the faults of a parameter. Each function decides or says a fault from what it reads; front/meaning/compose joins them.

| Function or type | Line | What it does | Notes |
|---|---|---|---|
| `ended guards` | 31 | A guard block whose last option is `otherwise`, else the same block with a diagnostic at it (FR-COMP-038 "Guards" 5, "Alternatives" 5). | 1.1.68.115 |
| `guards unended` | 36 | The diagnostic of a guard block that does not end with `otherwise`. | 1.1.68.115 |
| `spread match` | 41 | Alternatives on a tuple written in place, whose every option is a tuple pattern of that width or `_`, are a match of the elements, no tuple made (FR-COMP-038 point 9); any other alternatives a match of the one value. | 1.1.68.109 |
| `spread arms` | 49 | Each option as the patterns of the elements: a tuple pattern of the width gives its parts, `_` one `_` for each; any other option, no spread. | 1.1.68.109 |
| `tuple parts each` | 57 | A pattern of the tuple as patterns of its n elements: a tuple pattern of the width, its parts; `_`, one `_` for each; any other, none. | 1.1.68.169 |
| `wilds of` | 63 | n patterns `_` at one place. | 1.1.68.109 |
| `wild option` | 68 | The diagnostic of an option written `| _ =>` (FR-COMP-038 "Alternatives" 3), in the words of the old reader. | 1.1.68.117 |
| `parameter checked` | 73 | A parameter read: one kept stays with what its reading says (a keyword, a name bound twice); any other is the one fault said at it, its names bound as written so that the body says nothing more about them. | 1.1.68.129 |
| `kept parameter` | 80 | Names, `_` and tuples of them are kept, and a word alone whose reading refused it (`lone word`): what that reading said is the fault. | 1.1.68.129 |
| `names only` | 84 | A pattern of names, `_` and non-empty tuples of them. | 1.1.68.129 |
| `parameter fault` | 92 | What a lambda does not take: `()`, no parameter, says that a lambda of none is written `(=> e)`; any other the text both readers say (`lambda parameter text` of common/builtins). | 1.1.68.129 |
| `lambda part` | 98 | A parameter of a lambda: a group of several items with no constructor first is one tuple (FR-COMP-013). | 1.1.68.83 |
| `pieces only` | 105 | The text the pieces write, when no part is code. | 1.1.68.105 |

## `lib/front/meaning/agents.ridgun`

A leaf of stage 4, the reader of names: The agent form (FR-COMP-009): the words of an agent, its options and its row. Each function decides or says a fault from what it reads; front/meaning/compose joins them.

| Function or type | Line | What it does | Notes |
|---|---|---|---|
| `agent named` | 36 | Whether a name the scope sees reads the words of the agent form with more: some of the words right before them in the row, the word right after them (ADR-0031 rule 2, ADR-0033 point 2: a name of the program comes before a word of the grammar); then the form is its words again. | 1.1.68.142; 1.1.68.146 |
| `names through` | 41 | Whether a name begins with the words and the word that follows them, or with the words alone when they are more than one. | 1.1.68.146 |
| `named run` | 45 | Whether a name begins with these words, when they are more than one. | 1.1.68.146 |
| `tails of` | 49 | Each run of words that ends where the words end, the whole first and none last. | 1.1.68.146 |
| `unformed` | 55 | The items of a row with each agent form that a name takes made its words again, before the row is read. | 1.1.68.142 |
| `agent words` | 62 | The words of a kind as items of S. | 1.1.68.142 |
| `leading words` | 66 | The words at the head of the items. | 1.1.68.142 |
| `agent fn count` | 71 | The number of words at the head that make the longest name written whole (`is a name whole`); 1 when none does. | 1.1.68.142 |
| `agent options read` | 79 | The mailbox and the drain of a sink; an agent of a step has none. | 1.1.68.142 |
| `sink settings` | 83 | The options of a sink in order, from the defaults of the registry; an option not read was said by the parser. | 1.1.68.142 |
| `agent row sym` | 89 | The row of a kind. | 1.1.68.142 |

## `lib/front/meaning/runs.ridgun`

A leaf of stage 4, the reader of names: The runs of a row: pipes, placeholders, selectors and masks, the suffix of a width and the first word operator. Each function decides or says a fault from what it reads; front/meaning/compose joins them.

| Function or type | Line | What it does | Notes |
|---|---|---|---|
| `function first` | 49 | Whether what follows a pipe starts with a function value: the value is its first operand (FR-COMP-001 §1, ADR-0043). | 1.1.68.83 |
| `placeholder after first` | 53 | The pieces with a `_` after their first item, where the value goes. | 1.1.68.83 |
| `placeholders` | 57 | The placeholders written at the top of the pieces of a row. | 1.1.68.78 |
| `is placeholder` | 62 | Whether an element is the placeholder word of the registry. | 1.1.68.78 |
| `held part` | 66 | An element of a run as a part: the value of the pipe for the placeholder. | 1.1.68.78 |
| `lead operand` | 73 | The value of the pipe before, standing before an operator. | 1.1.68.75 |
| `joint value` | 79 | The tree of operators as nodes of N: an operator with its operands is a call of the symbols declared for it; with none, the operator as a value. An operand and a suffix: what the suffix makes of the value of the operand (1.1.68.128). | 1.1.68.75 |
| `selector of` | 88 | A local that holds a sequence of n values followed by a group of two numbers or more: n, the numbers and the group (docs/lang/spec.md, the index selector). | 1.1.68.150 |
| `numbers written` | 95 | The numbers of a row of literals alone. | 1.1.68.150 |
| `number onto` | 99 | One more number onto those of a row so far; any other item ends them. | 1.1.68.150 |
| `reversed` | 103 | The numbers in the other order. | 1.1.68.150 |
| `selected` | 110 | A selector as a mask: the value matched against a tuple of its n places, a local for each place taken, the value or the tuple of those taken in the order written; a place past the last is said. | 1.1.68.150 |
| `place patterns` | 118 | The patterns of the places from j on. | 1.1.68.150 |
| `taken place` | 124 | The pattern of a place: the local of the first number that takes it, or `_`. | 1.1.68.150 |
| `first taken` | 130 | The local of the first number that takes a place. | 1.1.68.150 |
| `mask of` | 136 | The places of a mask and its span, when the part is one. |   |
| `masked` | 144 | A value matched against a tuple of the places of a mask: a local for each place kept, `_` for each dropped; the value kept, or the tuple of those kept. | The local of place k is numbered by the place k + 1 after the start of the mask, inside it, where nothing else binds: S writes a mask as its places (`Mask [Bool]`, 03 §4), without a place for each. |
| `MaskPlace` | 151 | A place of a mask: kept or not, and its local. |   |
| `mask places` | 153 | The places of a mask with their locals. |   |
| `mask pat` | 157 | The pattern of a place: its local when kept, `_` when dropped. |   |
| `kept value` | 161 | The one value kept, or the tuple of those kept. |   |
| `mask alone` | 165 | A mask with no value before it. |   |
| `suffix ended` | 169 | What follows a suffix and its type: an operator or the end of the expression; a value there is said (`a as U8 a`), not left to `whole joined`. | 1.1.68.128 |
| `width of` | 174 | The type after `as`, read as a written type is (`element type` of 3b, so `U8` is the row of its width). | 1.1.68.128 |
| `form starts` | 182 | A word operator where its form starts: `as`, written after its operand with a type after it, is the keyword only before a capital word; anywhere else its word is a name (docs/lang/spec.md, keywords and names; ASSUMPTIONS A111). | 1.1.68.128 |
| `type first` | 188 | Whether the first part is a capital word, the type `form starts` asks for. | 1.1.68.128 |
| `word operator first` | 194 | A word operator at the front of a run when no reading from it takes its word (ASSUMPTIONS A77). | 1.1.68.75; 1.1.68.84: an operator written before its operand, alone in parentheses |
| `closed tie` | 208 | An operator written before its operand, in parentheses at the front of a run, where a template declared with a hole first takes it as its first operand too: two readings of one length, said (ADR-0031 rule 4). | 1.1.68.84 |
| `word operator unread` | 213 | Whether a word operator stands as an operator: no reading takes it, and it is written as a word. | 1.1.68.75 |
| `pipe bound` | 43 | — | |
| `takes no pipe` | 40 | — | |
| `unpiped word` | 34 | What is said of a word after a pipe that takes nothing: a word that starts no name of the scope and follows no operand is no name of it; any other is a word of names that do not take the value. | |
## `lib/front/meaning/paths.ridgun`

A leaf of stage 4, the reader of names: Paths of names (FR-COMP-014 point 1): the module a path names, the callee looked up, and the parts of a dotted path. Each function decides or says a fault from what it reads; front/meaning/compose joins them.

| Function or type | Line | What it does | Notes |
|---|---|---|---|
| `part pieces` | 31 | The pieces of a part written with dots; none for a value of N. | 1.1.68.82 |
| `path of` | 40 | Where a name written with dots is read: the longest run of its first pieces that names a module (ADR-0028 rules 7 and 9; A73), the trie of that module, else of the scope; then its last piece alone, or a type and a constructor of it (FR-COMP-045 point 7; A97). | 1.1.68.82 |
| `names under` | 47 | The trie a name is read in after the words of module m: the names of m, given operands the scope writes. | 1.1.68.165 |
| `path left` | 50 | The pieces after the module: one, a name; two, a type and its constructor; any other number, none. | 1.1.68.82 |
| `no dotted path` | 55 | The diagnostic of a name written with dots whose pieces before its last two name no module. | 1.1.68.82 |
| `lookup callee` | 62 | The declarations a reading ends on, of the kinds asked: by the tiers of the scope; after a type written with a dot, the constructors of that type. | 1.1.68.82 |
| `module named by` | 69 | The module the words at the front of a segment name, in a reach: the longest run of bare words, none a local, that names one, a module word after a module word its submodule (ADR-0028 rules 1, 3, 7), with those words. | 1.1.68.75: A83; 1.1.68.78: the reach (A90) |
| `longest module` | 73 | The words that name a module, while one more word still names one. | 1.1.68.75 |
| `longer module` | 78 | One more bare word, not a local, after the words of a module. | 1.1.68.75 |
| `module by words` | 84 | A module by its words: one the section sees (its own, an import, an alias: ADR-0028 rule 2), a submodule of the module the words before named (rule 7), or in the reach of the program any module of it. | 1.1.68.78 |
| `module unread` | 93 | The diagnostic of ADR-0028 rule 6: the module, that no name of it reads from what follows, and the hint given. | 1.1.68.75 |
| `module path` | 106 | The path of a name written with the words of its module, at the first of the parts; none for a part with no dot and for a constructor after its type. | |
| `module path of parts` | 100 | The path of a name written with the words of its module, at the first of the parts; none for a part with no dot and for a constructor after its type. | |

## `lib/front/meaning/reached.ridgun` (87 lines)

Which functions stage 4 reads (04): all those of a file this compiler has not checked yet, and of a file it has checked whole (`loaded_checked`) those the others reach: called, given as a value, or carrying a row of the registry that is called. A name that may mean several functions reaches each, as which one it means is said by stage 5; so what is read is never less than what is called, and the verifier of T refuses a call of a function that was not read (`ra_unread`). The rows of the functions with a line in a file not checked yet.

| Function or type | Line | What it does |
|---|---|---|
| `functions asked` | 29 | The rows of the functions with a line in a file not checked yet. |
| `read reached` | 35 | The rows asked and those they reach, each read once by `read`, in the order of the rows. |
| `rows named` | 47 | The rows of the functions one function names. |
| `syms led to` | 52 | The symbols one node leads to: those it names, the functions of the library that carry them, and for a group of `\|\|` lines the one that carries the group. |
| `carriers` | 57 | The functions of the library some calls name. |
| `unread sym` | 62 | Whether a symbol is a function written in a file, or a row carried by one, that is not among those read. |
| `lines carried` | 67 | The call that carries a group of `\|\|` lines; none for another node. |
| `library of sym` | 73 | The calls of the library that carry a symbol: for one that is a row of the registry, those of its row, and with fewer operands used than it gives (`lc_left`), those of that name too. |
| `calls of body` | 78 | The calls of the row a symbol is, or none for a function written in a file. |
| `left form` | 84 | The call of a row whose value nothing takes, when it is another function. |

## `lib/front/meaning/results.ridgun` (68 lines)

What a reading of stage 4 says (02, "Diagnostics"): a list in the order found, each item a diagnostic or an error whose text waits for the names of the program. `Diag` is a diagnostic whose text is written, so such an error is none yet; `texts asked` (front/meaning/notfound) makes a `Diag` of each where it stands, when the functions are read. The value of a reading with what it says is an `Out Saying`, joined as the results of every stage are (common/compose); what stage 4 gives is an `Out Diag`, whose type has no place for one left. An error of a name not found: its place, the section that reads there and the names it reads; what the reader says of it, and its first word; the word after it, when names begin with the first and none goes on so; the first word after the head that is no name of the scope; the names whose words are all there, as the text says them; and what is said of a word written with `_`. It is of what a name may see, so it says its place and no holder (ADR-0035 point 5). A value with diagnostics of the reader, whose texts are written. What a stage before this one gave, with what it said.

| Function or type | Line | What it does |
|---|---|---|
| `Saying` | 18 | — |
| `Unread` | 24 | An error of a name not found: its place, the section that reads there and the names it reads; what the reader says of it, and its first word; the word after it, when names begin with the first and none goes on so; the first word after the head that is no name of the scope; the names whose words are all there, as the text says them; and what is said of a word written with `_`. It is of what a name may see, so it says its place and no holder (ADR-0035 point 5). |
| `says` | 27 | A value with diagnostics of the reader, whose texts are written. |
| `stage said` | 31 | What a stage before this one gave, with what it said. |
| `held said` | 35 | One saying with the holder of what is said in it; an error that waits has none. |
| `not found` | 41 | What is said of a name not found. Only the word after the first and one that is no name of the scope ask something of the program: with neither, the text is whole. |
| `text whole` | 48 | The error of a name not found with its text whole: what the reader says, what is said of a word out of its place, and of the word after the first. |
| `text here` | 52 | The same with what the reader knows alone. |
| `said here` | 58 | What a reading says, each text written with what the reader knows alone: what a meaning of a node keeps, said only if stage 5 keeps the meaning (`Meaning`). A meaning reads one word (`word node`): none follows it, so its text asks nothing of the program. |
| `said now` | 61 | — |
| `waits` | 65 | — |

## `lib/front/meaning/notfound.ridgun` (158 lines)

What is said of a name not found (design 10 §6). The reader keeps such an error with what it knows of the place (`Unread`, front/meaning/results) when its text asks something of the names of the program: whether some name has the word that reads nothing, or the words a name of the section goes on with after the first. The texts are asked once, when the functions are read: a program with no such error makes no table of its names, and one with some makes them once for all, and those of a section at the first error there. The words that go on from the first word of a name, by the modules whose names they are. `ons_own`: by the first word and the module, the words no other module has there and that a name no other module declares leads to: a section sees them wherever it sees the module. `ons_shared`: by the module, the others: several modules have the word, or a nearer tier may hide the names that lead to it, so a section finds which of them it sees (`words shared`). Some words that go on from one word: the first in their order, as many as a diagnostic writes, and how many they are. A word a module shares, after the first word it goes on from, with the symbols of the module it leads to.

| Function or type | Line | What it does |
|---|---|---|
| `Onwards` | 25 | The words that go on from the first word of a name, by the modules whose names they are. `ons_own`: by the first word and the module, the words no other module has there and that a name no other module declares leads to: a section sees them wherever it sees the module. `ons_shared`: by the module, the others: several modules have the word, or a nearer tier may hide the names that lead to it, so a section finds which of them it sees (`words shared`). |
| `Onward` | 28 | Some words that go on from one word: the first in their order, as many as a diagnostic writes, and how many they are. |
| `SharedWord` | 31 | A word a module shares, after the first word it goes on from, with the symbols of the module it leads to. |
| `NameTables` | 34 | What the texts are asked of: every word of a template, and the words that go on. |
| `Texts` | 37 | The diagnostics written so far, the last first, with the shared words of each section that has an error. |
| `texts asked` | 41 | What the reader gives, with a diagnostic made of each error whose text waits, where it stands: what stage 4 gives has none left. |
| `one said` | 49 | — |
| `out of place` | 61 | Where the reading fails after the head: at the first word that is no name of the scope and no local. A word of no name at all is said so; a word some name has, with the words of names all in the segment, is a word out of its place, and the names are said (ADR-0031 rule 2: the error names the template). |
| `going on` | 67 | The words that go on from the first word in the names of the section, when the word after it is none of them. |
| `words going on` | 77 | The words that go on, in a name the section sees, from a first word `w` (`cpu` and the instructions of the processors): those of each module seen, no two of which have one, and the shared words of the section. What it asks is of the modules seen, whatever the program holds and however many names a module has. |
| `words known` | 89 | Every word of a template, of the names and of the operators. |
| `nodes next` | 93 | The nodes one word, one operand or the rest after a node. |
| `onwards of` | 98 | The words that go on from each first word, those of one in their order. A name that takes a value before its first word begins with a hole, so what stands below a word is entered by its plain form. |
| `second words put` | 103 | — |
| `led put` | 108 | Two first words with all the symbols they lead to: a word of one module alone, or one each of the modules shares. `several`: the symbols of the names several modules declare. |
| `placed ended` | 116 | The symbols that end at a node by their plain form. |
| `own put` | 120 | A word of module m alone, put with those of the same first word. |
| `onward longer` | 129 | The words of one module after one word with the next in their order: it is written while they are fewer than a diagnostic writes, and counted. |
| `words shared` | 140 | The shared words of the modules a sight sees that lead to a symbol it does not hide, by the first word, each once whatever modules have it. A name is hidden by its words, whatever the places of its operands, so a hidden name may be the only one with a word there (`pick twin _`, hidden by `pick _ twin`): such a word would read nothing. |
| `shared told` | 146 | One shared word, when a symbol it leads to is not hidden. |
| `onward of` | 154 | The words of a set, as a diagnostic lists them. |
