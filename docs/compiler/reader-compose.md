# src/main/ridgun/lib/front/meaning/compose.ridgun: function reference

The combiners of stage 4, the reader of names (10 §4, §5): the reading of a row and of each of its parts, which calls itself, and the joins of the leaves around it. What decides or says a fault from what it reads, with no reading of a part, is a leaf in the file named for what it reads: front/meaning/reader and the ten files of the sections below (reading, declaring, letters, shapes, targets, lines, guarding, agents, runs, paths). Why: the design session asked on 2026-12-18 that compose keep the joins only (law 6, wiring apart from work); a leaf is a function that reaches no reading of a part, found from the calls, so the line between the two is a fact of the code and not a choice. Not chosen: one file of leaves (it would be a second compose by size, 1100 lines read for any one decision); a file per section of compose (its sections are by form of the language, and several hold readings that call themselves, which cannot leave compose). The tests are TS-COMP-066 (src/test/ridgun/test reader compose.ridgun); the decisions are ASSUMPTIONS A77 to A86.

Why the run is read as a list of operands and word operators, and the operators joined after (and not a tree of marks read by `read marks`, 10 §5): a word operator is an operator only where no reading of its run takes it (A77, A79). Why a value is applied only at the head of a run, and each operand after it is a segment that applies nothing: FR-COMP-014 point 1, `f x y` with `f` a local gives `f` the two operands, and `k x low` gives `k` the value of `low x`; an operand that applied would read `x y` as a call. Why the first part and its item are handed apart from those after them (`head segment`, `readings from`): the value of a head is the first part of the rest, read again; put in front of the rest it would copy the rest at every name of a chain, and a row of n names would cost n² (measured: 300 MB at 4 000 names, 59 MB at 8 000 after). Why a module word is read by the same search in the trie of its module (`module segment`), not by a case: design 10 §1 names it an argument of the search, and ADR-0028 rules 4 and 5 are the readings from the part after it, by the most words (A83). Why the forms of 04 (a text, a lambda, a block, options, `||`, `with`, a mask, an index) are an internal error here: 08 gives their builders to step 2g (TASK-0192), and `read expr` names every kind of S, so none is read by chance.

| Function or type | Line | What it does | Notes |
|---|---|---|---|
| `read program` | 57 | Stage 4 (04; 10 §4): the function of every row whose declaration writes the clauses of a function, in the order of the rows. The type of lists of the built-ins, the rows a text with code is built of (`text syms`) and the trie of types are found once, before the functions (an internal error when one is missing), for the sight of 3d each function reads a written type with and for the builder of a text. | 1.1.68.105: the rows of a text; 1.1.68.148 |
| `function reader` | 62 | The reader of a function of the program: what every one of them is read with is made once. | |
| `function reread` | 74 | The reader of a function for one who reads it again and only hands on what it says (`ridgunc fmt`): its sayings as a build says them. | |
| `read function` | 71 | One function: its clauses read in the scope of its section, the declarations written again checked (`duplicates said`), its arms merged, its locals and nodes numbered. | A parameter is known by the place of its type in the signature, where nothing binds.; 1.1.68.105: the rows of a text in its Env; 1.1.68.120; 1.1.68.148 |
| `read expr` | 83 | One expression of S, by its kind. |
| `read block` | 120 | A block: its statements in order, each binding its locals for those after it (10 §4: a fold, the locals grow); its value is the value of the last. | 1.1.68.83 |
| `read statements` | 145 | The statements of a block in order, each binding its locals for those after it (10 §4: a fold, the locals grow); the value is the value of the last. With none after the lines of `\|\|`, nothing gives the value of the block, which is said; a block of the parser has one at least. | |
| `read last` | 127 | The last statement gives the value of the block: a write gives `()`; one that binds a new name is said. | 1.1.68.83; 1.1.68.150: a left side of places alone writes them and gives `()` |
| `read statement` | 136 | One statement before others: `p = e` and `e -> v` give a value its place (`read bound`), `||` lines bind for the rest (`Par`), any other is done before the rest (`Then`). | 1.1.68.83 |
| `done before` | 146 | A statement that binds nothing, done before the rest: `\|\|` lines, whose binds the rest reads, or an expression. | — |
| `read bound` | 156 | A value given its place (`assign form`): a word (`word bound`), new locals, a new local that may change, a field of a record, elements by an index; `writes` says whether a word with letters may write a tensor, which only `=` does. |  |
| `element write` | 166 | `e[…] = v`, then the lines after it. | 1.1.68.164 |
| `word bound` | 172 | A value given to a word, by what it does there (`giving`): known at once, one statement; decided by the types, a new local with the value each answer makes of it (`value by types`), and then what the word was: given its new value, or bound already (`settled by types`). | 1.1.68.164 |
| `new name` | 183 | The one new local of a word: with letters, its value has the letters of the result; without, a word as any pattern binds it. | 1.1.68.164 |
| `value by types` | 190 | The value of a statement whose left side the types decide: written into the elements of the tensor where the word writes; elsewhere the value of the new local, with the letters of the result. | 1.1.68.164 |
| `lettered by types` | 197 | The same of a word with letters, given x: `named`, x with the letters of the result; and where only the types say whether the word writes (`c`), the one or the other by their answer. | — |
| `local bound` | 204 | The new local of a local put value x, and the statements after it. | 1.1.68.164 |
| `mutable bound` | 211 | `mut w = e`: a new local that may change, whatever the word read; a word with letters that would write the elements of a tensor is said there (FR-COMP-031 AC-28). | 1.1.68.164 |
| `element refused` | 219 | The same where e may not be written: that is said, and both are read for what else there is to say. | 1.1.68.164 |
| `made tensor` | 227 | A shape form where an expression stands: the tensor of zeros it makes (`TensorZeros`), its sizes by `made sizes`. | 1.1.68.101, ASSUMPTIONS A104 |
| `filled tensor` | 231 | A shape form with the value of every element (`SFilled`): the head, the sizes, then the value read as any expression, the first part of `TensorFilled` (ASSUMPTIONS A110). | 1.1.68.127 |
| `made sizes` | 235 | The sizes of a tensor made: each an expression read as any other, `0` the size zero and `_` said as a `_` that stands for nothing (FR-COMP-010 point 1); a rank writes no size and is said. | 1.1.68.101, ASSUMPTIONS A104 |
| `tensor pattern` | 241 | A shape form where a pattern stands (FR-COMP-020): `PTensor` with the patterns of its sizes (`size patterns`), then the tensor itself. | 1.1.68.101, ASSUMPTIONS A103 |
| `tensor itself` | 245 | The pattern of the tensor itself: none, or one word after the shape form; a part after it is said. |   |
| `read word` | 289 | A word where it is read: the elements of a tensor, where the scope reads it so (`elements named`), else a name. | |
| `read along` | 265 | A tensor and the axes of its places. |   |
| `place axis` | 275 | One place of a subscript in parentheses (FR-COMP-010 points 2 and 3): what it selects, the whole axis (a place left empty, or `..`), a range from one end to the other, or a value, the index the axis is taken at, read as any expression (a name no local or declaration gives is said as such); after `arg`, the axis kept is given whole to the function of a map, which stands before a value in no place. A letter keeps what was written (the algebra of indices, FR-COMP-010 point 2): alone, the value of the name of that word when the scope has one, else an index; `j=e`, the value e at the letter j; `i=a..b`, the index i from a to b. Stage 5 says which build where. |
| `place read` | 281 | The place with no `arg` before it. | — |
| `letter given` | 293 | `i=a..b`, the index i from a to b, and `j=e`, the value e at the letter j (FR-COMP-010 point 2). A left side `bound letter` refused makes the place one node in error, its right side not read (one fault for one cause, as E284). |
| `read range` | 299 | The two ends of a range, each a row the parser cut at `..` (`SRange`), read as expressions into `NRange`. |   |
| `written axes` | 303 | The tensor and the axes of a left side that writes one; an internal error for a left side with none. |   |
| `let items` | 309 | The pattern of a left side; a tuple whose items write places of tensors binds a local at the place of each (`t_(0), u_(1) = two 4`). A tuple in parentheses there is said first (`parenthesized left`, ADR-0025, 1.1.68.129). |   |
| `let parts` | 313 | The left of `=` read: a tuple written gives its parts, each a place written or a part (`let item`); any other node one part (`left pattern`). | 1.1.68.129 |
| `let item` | 319 | One item of such a tuple: a place written gives a local at its place; any other a pattern. A part that is no place written is a `left pattern` (1.1.68.129). |   |
| `left pattern` | 326 | A part of the left of `=`: a name or a pattern that takes every value of its type (docs/lang/spec.md, what binds; ADR-0040); a literal takes one, and is said: "'4' cannot be the left of '='" (1.1.68.129). | 1.1.68.129 |
| `left taken` | 330 | The left side whose kind is known. A literal has been said, and binds nothing. | — |
| `written places` | 335 | The places a tuple writes, with their tensors and axes. |   |
| `place write` | 341 | One place written: its tensor and axes. |   |
| `after write` | 347 | The statements after a write; none gives `()`. | 1.1.68.83 |
| `read let` | 352 | A value bound to a pattern: its words are locals of the statements after it. | 1.1.68.83; 1.1.68.150: nothing after it gives `()` (`after write`) |
| `read served` | 412 | The `\|\|` lines of a block and its statements (04: `Par binds result`, the binds in the order written; which code reads which is all that N says of them). A line `e -> name` binds its name, `e -> k, p` one name for each part of a tuple. The names reach every statement and every line, and the value of a line reads every name of the block, for a line has no fixed moment: where it stood is writing. A line that writes an element binds its value to a local at the place written, and the element is written where the line stood (`line writes`). | |
| `served by lines` | 419 | The same with the names bound: the value of each line, then the statements. | |
| `below statement` | 426 | What the lines below a statement see: the locals it binds with those before it. | |
| `below bound` | 437 | The same of a value given its place (`read bound` says what is wrong with it). | |
| `line writes` | 450 | The elements that lines write, where they stood: the lines run apart, and each writes an element no other of its group writes. Then the statements after them. | |
| `read par` | 363 | `||` lines and the statements after them (04: `Par binds result`, the binds in written order; their graph is found from the locals they use). | 1.1.68.83 |
| `par tuple` | 374 | The tuple of the lines, each value bound to a local at the place of its line. | 1.1.68.83 |
| `read guards` | 392 | Guards: each option a condition, or none when written `otherwise`, and its result (04: `Match []` with conditions). A guard block covers every case, so its last option is `otherwise` (FR-COMP-038 "Guards" 5, "Alternatives" 5): nothing falls to the next clause; else `ended guards` says it. Up to 1.1.68.114 stage 4 read such a block without a word, where the old reader refused it. | 1.1.68.83; 1.1.68.115: `ended guards` |
| `guard arm` | 396 | One guard. | 1.1.68.83 |
| `read alternatives` | 403 | Alternatives on a value: each option a pattern that binds its words for its condition and its result (04: `Match [e] arms`; FR-COMP-038 point 3). | 1.1.68.83 |
| `option pattern` | 410 | The pattern of an option: `otherwise` alone, the option every value takes (FR-COMP-046), or a pattern that binds its words for the condition and the result. The option every other value takes is never `_` alone (FR-COMP-038 "Alternatives" 3, `wild option`); `_` inside a pattern, or with a condition, matches as anywhere. Anywhere else `otherwise` names nothing. | 1.1.68.116; 1.1.68.117: `| _ =>` said |
| `option read` | 417 | The pattern of an option with `_` alone set aside: `otherwise`, the option every value takes, or a pattern that binds its words. | 1.1.68.117 |
| `alternative arm` | 423 | One option of alternatives on a value: its pattern by `option pattern`, its condition after the first `and`, its result. | 1.1.68.83; 1.1.68.116: `option pattern` |
| `arm guarded` | 429 | The condition, if one, and the result of an alternative. | 1.1.68.83 |
| `read lambda` | 437 | A lambda: its parameters, the items of its rows, patterns that bind their words for its body (04: `Lambda pats e`, not lifted). Each parameter is a name, `_` or a tuple of them (`parameter list`); a lambda whose parameters were refused is a node in error (`lambda node`, 01-rules E2, E415). | 1.1.68.83 |
| `parameter list` | 443 | The parameters of a lambda, each read by `read parameter`, bound in the order written. | 1.1.68.129 |
| `read parameter` | 448 | A parameter of a lambda is a name, `_` or a tuple of them (docs/lang/spec.md, lambdas; ADR-0040 point 1), read as a pattern; `parameter checked` says the rest (1.1.68.129). | 1.1.68.129 |
| `read options value` | 453 | Options in parentheses as a value: a function of one parameter matched by the alternatives (FR-COMP-038), its local at the place of the parentheses. | 1.1.68.83 |
| `text built` | 460 | A text with code (FR-COMP-025): one call of the join of all its parts, in order (ADR-0022), a piece its text, a code the text of its value; a text with no code is the one text its pieces write (`NLit`). Never a join of two at a time. | 1.1.68.105 |
| `text of part` | 466 | One part: a piece, its text; a code, read as an expression, given to the text of a value. | 1.1.68.105 |
| `read with` | 474 | `r with f = v, g = w` (04, the builders of core): the record with those fields changed, `NUpdate`. |   |
| `field given` | 478 | One field of `with` and its value, the field by the readings of the scope (`field named`). |   |
| `read quota` | 483 | A quota: a scope for each setting, the first written the outermost, around the block (FR-COMP-007); the kind of each is the parser's (`SSetting`), carried to `NScope`; a setting the parser could not read is said where it said it. No text of a setting is compared here. | The order of the old reader, which wrapped the first setting around the rest. |
| `quota block` | 489 | The block of a quota, when every setting of it could be read. | — |
| `agent read` | 499 | `agent f s`, `agent sink f s, …` (FR-COMP-009 points 1 and 7): the call of the row of its kind with the step as a value (the longest name written whole at the head, else the first item), the first state one row if written, and for a sink its mailbox and its drain. | 1.1.68.142 |
| `agent state of` | 505 | The first state, one row, if written. | 1.1.68.142 |
| `read row` | 511 | A row: cut at its marks, told apart at its pipes, read. | 1.1.68.75 |
| `pieces piped` | 517 | The items of a row cut at its marks, a sign with its number, told apart at the pipes. | — |
| `read piped` | 521 | What is before the first pipe, then each pipe on the value so far. | 1.1.68.75 |
| `read after pipe` | 525 | One pipe on the value so far, by `pipe form`: what follows takes the value (`read into`), a word bound where the value is no operand is said, a drop discards it, alternatives are left to the builders of 04. | 1.1.68.75; 1.1.68.83: alternatives by `read alternatives`; a word bound where nothing follows by `bind in expression` |
| `bind in expression` | 535 | A word after the last pipe where no statement follows: a local is the value applied (ASSUMPTIONS A98); any other word said. | 1.1.68.83 |
| `read into` | 543 | What follows a pipe, given its value: in the place of the placeholder written there, or with none as the first part; two placeholders are said (FR-COMP-014 point 2, A92). | 1.1.68.78; 1.1.68.83: after a function value, the value as its first operand (`function first`) |
| `read flat` | 552 | The pieces of a row between two pipes: the runs read, the operators joined; the value of the pipe before as the first part, or in the place of the placeholder. | 1.1.68.75; 1.1.68.78: the placeholder |
| `read pieces` | 556 | The runs read and the operators between them, in order; the placeholder given the value of the pipe. | 1.1.68.75; 1.1.68.78: the placeholder |
| `read piece` | 560 | One piece after what is made of those before it, with the lead not yet taken: its operands and operators added, and the lead left, which is none. | — |
| `read parts` | 567 | The parts of a run, each classified once. | 1.1.68.75 |
| `masks taken` | 573 | A mask after a part takes the value of that part, in a run and after a pipe (docs/lang/spec.md, sequence masks, the mask selector); a mask first in its run is said, an error left in its place. | One rule for `s(+ _)` and `-> (+ _ +) ->`: the value of a pipe is the part before the mask. |
| `part masked` | 577 | A part after the one held, or after none: the parts that are done, and the one now held. | — |
| `part value` | 587 | The value of a part: read when it is still of S. |   |
| `read run` | 593 | A run: its parts read from left to right as far as it goes, then what stands after each suffix. `as` reads the type after it (`typed suffix`). A word operator is one only where its form starts (`form starts`). | 1.1.68.75; 1.1.68.84: says a tie of such an operator (`closed tie`) |
| `part of run` | 598 | The next part of a run: an operator with a type after it, a word operator no reading takes, or a segment with the operands given to its value. The items are those of the parts, one for one: where either ends the run ends. Each step takes a part. | — |
| `typed suffix` | 607 | An operator written after its operand with a type after it (`as U8`): the type read (`width of`), and a `Suffix` that makes `NWidth` of the operand, from the operand to the type (FR-COMP-031 point 13; ASSUMPTIONS A111). The run goes on in `until settled`, not here. | 1.1.68.128 |
| `operands from` | 613 | The operands after a head, each a segment. A word operator ends them only where its form starts (`form starts`, 1.1.68.128). | 1.1.68.75 |
| `operand taken` | 618 | The next of them, from here to where another reading starts. Each step takes a part. | — |
| `read clause` | 636 | One clause: the items its template reads (`items of decl`), in the holes of that template (`head items`), read as patterns that bind their words, then its body with those locals (10 §4). | 1.1.68.81; 1.1.68.150: a sequence binding holds its number of values (`sequence bound`) |
| `read arm` | 642 | The arm of a clause: its patterns, no condition, its body read with their locals. | 1.1.68.81 |
| `read patterns` | 646 | The patterns of a group, in order: each binds its words for those after it and for the body. | 1.1.68.81 |
| `pattern list` | 650 | The patterns of a list of items from a binding, by `bounds read`. | 1.1.68.81 |
| `read pattern` | 654 | One pattern of S, by its kind, one clause for each kind; a form that cannot start a pattern is said with what it is. A list is matched by `[]` and `(x:xs)`: a list written with elements is said at its `[`, "'[' cannot be a pattern", its pattern kept (`list pattern`) so that its names are bound and nothing after it is said again (docs/lang/spec.md; FINDINGS A120; 1.1.68.129). | 1.1.68.81; 1.1.68.82: a word with dots by `word or path` |
| `pattern read` | 658 | A part whose form is known. One that is no pattern has been said, and binds nothing. | — |
| `pattern of row` | 673 | A row where a pattern stands: cut at its marks, its runs read left to right, the marks joined by their levels. | 1.1.68.81 |
| `pattern piped` | 677 | The pieces of a pattern row joined; a pipe joins no pattern. | 1.1.68.81 |
| `pattern pieces` | 682 | The pieces of a pattern row, read left to right. | 1.1.68.81 |
| `pattern piece` | 686 | One piece: a run read as a pattern, or a mark kept for the joining. | 1.1.68.81 |
| `pattern run` | 693 | A run of a pattern: a constructor and the patterns in its holes, found by the readings of the scope as the head of an expression is (10 §3); else one part alone. | 1.1.68.81; 1.1.68.82: a constructor with dots (`dotted pattern`), else `pattern in scope` |
| `pattern in scope` | 700 | A run of a pattern read by the readings of the scope; a part no reading starts from, alone. | 1.1.68.82 |
| `dotted pattern` | 707 | A constructor written with dots and its parts: its last piece read where its path says; no reading said with its type or its module, a path of no module and no type said. | 1.1.68.82 |
| `pattern reading` | 716 | The best of the readings from the first part of a run, read as a constructor and its parts where the lookup says. | 1.1.68.82 |
| `pattern alone` | 721 | A part no reading starts from: a shape form is a shape pattern (`tensor pattern`), any other part is read by `part alone`. | 1.1.68.81; 1.1.68.84: any item that is no word |
| `part alone` | 727 | A part no reading starts from that is no shape form: a pattern by its kind, a variable letter a local; a name with parts no constructor reads, or a part with others after it, is said. |   |
| `part followed` | 736 | A part with x after it, which is no constructor of it: x is the constructor of the part before it, said, and the patterns after x stay; or x is one part more. | — |
| `run in error` | 743 | A run of a pattern in error at its first part: said, with the patterns of the parts after it, which bind their names as written, so the body says nothing more of them. |  |
| `pattern lead` | 748 | A constructor and its parts: the declarations the reading ends on that are constructors, each hole a pattern. | 1.1.68.81; 1.1.68.82: its declarations by `lookup callee` |
| `pattern fills` | 756 | The holes of a constructor, read left to right by `bounds read`; a hole that cannot be read is a pattern in error, so the constructor keeps its number of parts. | 1.1.68.81 |
| `fill pattern` | 760 | A hole of a constructor: the pattern of its item; a constructor of no part written whole. | 1.1.68.81; 1.1.68.84: a constructor with its parts as a part, said |
| `head segment` | 768 | The head of a segment and its value, then the names written after it that take that value, left to right. `p`, `i`: the first part and its item; `ps`, `is`: those after it. | 1.1.68.75; 1.1.68.82: a word with dots first (`dotted segment`), else `named segment` |
| `named segment` | 774 | The head of a segment of a word without dots: the module its words name, else the readings of the scope. | 1.1.68.82 |
| `dotted segment` | 783 | A name written with dots, the head of a segment: its last piece read where its path says, from the parts after it; a path of no module and no type said; a head in error is the whole segment, read no further (E284). | 1.1.68.82; E460: the parts after a head in error are not read |
| `dotted lead` | 790 | The readings from the last piece of a path, in the trie of its module or of the scope; none said by `dotted unread`. | 1.1.68.82 |
| `segment in scope` | 799 | The head of a segment read in the trie of the scope; with no reading, the words of a module of the program the section does not see (`unseen segment`). | 1.1.68.75; 1.1.68.78: a module not seen (A90) |
| `unnamed lead` | 805 | The head no name of the scope reads. | — |
| `lead from scope` | 809 | What a head read in the names of the section gives, with the parts after it. | — |
| `unseen segment` | 815 | Where no name of the scope reads, words that name a module of the program the section does not see: its names written with its word (FR-COMP-012 point 3); only there (ADR-0031 rule 1, A90). Else, from a word that is no local, `not imported`. | 1.1.68.78 |
| `not imported` | 829 | Words that read a name of a module the section does not see (`program trie`) are said as that name, which does not arrive (FR-COMP-032 point 5, E411); words no module reads are said by `lead in scope`. |  |
| `module segment` | 840 | After the words of a module, the reading from the part that follows them in the trie of that module: a name of the module (rule 4) or its operator after the first operand (rule 5), by the most words; nothing there is said (rule 6). | 1.1.68.75: A83 |
| `module lead` | 848 | The head read in the trie of the module; with no reading there, the diagnostic of rule 6 at the part, with the names of the module whose words are all there in another order; the segment ends there, its parts not read (E284). | 1.1.68.75; 1.1.68.77: the names in another order (ASSUMPTIONS A89); 1.1.68.82: the lookup of the module |
| `read lead` | 855 | The value of the head, and the parts and items after it. | 1.1.68.75; 1.1.68.79: a reading whose last hole takes the rest; 1.1.68.82: takes a `Lookup`, not a trie |
| `read rest call` | 909 | A named head whose last hole takes the rest: the fills before it, then the operands from its place, each a segment, up to the end of the run or a word operator no reading takes (A93). | 1.1.68.79; 1.1.68.82: its declarations by `lookup callee` |
| `chained` | 866 | The value of a segment as the first part of the rest, read again while a name takes it: a name of the scope (`subject in scope`), or a name written with the words of its module after the value (`module path of parts`, `subject in module`). | 1.1.68.75; 1.1.68.119: `subject unread`; on os2/warp, step 2: a name written with its module after a value (FINDINGS E268). Why not a second reading of the dotted word as a Value item: the module's trie is the one place its names are read (ADR-0028 rule 4), so the value is read there as at the head of a segment. |
| `name taking` | 872 | The name taking the value of a segment, given that value: the segment to go on from, whose parts are fewer by the words of the name, or the last one, where none takes it. | — |
| `subject in scope` | 879 | The readings of the scope from the value; none: `subject unread`; else the best, taken by its name in the scope. | on os2/warp, step 2 |
| `subject in module` | 885 | The readings of the module from the value and the last piece of the dotted word; none: read with the scope, as before; else the best, taken by its name in the trie of the module. | on os2/warp, step 2 |
| `module path of parts`, `module path` | 1661 | The path of a dotted word at the first of the parts when its first pieces name a module; none for a constructor after its type (`Result.Ok`), which takes no value before it. | on os2/warp, step 2 |
| `taken by name` | 893 | The value taken by the name after it, read where the reading was found (the scope or the module, its `Lookup`), and read again; a diagnostic said, the value stands. | 1.1.68.75; 1.1.68.82: the lookup of the scope |
| `read call` | 900 | A named head: a call of the declarations its reading ends on, by the tiers, with its fills read; with no fill and holes left open, the name given as a value (`made or whole`). | 1.1.68.75; 1.1.68.82: its declarations by `lookup callee`; 1.1.68.112: `made or whole` |
| `read fill` | 917 | A hole filled by one part, a value or a local; or by a name written whole. | 1.1.68.75; 1.1.68.79: the rest is read by `read rest call`, an internal error here; 1.1.68.84: a call |
| `fill value` | 921 | One of them, given what the fills under it read as: those of a call, its operands. | — |
| `first value` | 929 | The value of a part that no name reads from: a local, a value of S read by its kind, a value of N. | 1.1.68.75 |
| `word node` | 939 | The node of a word that may read a local, by what it reads: a local; none, the word then read as one that names no local, a word with letters as the elements of a tensor; or the two meanings, stage 5 keeping the one the types say, with what reading each said (ASSUMPTIONS A158). | 1.1.68.164 |
| `word meant` | 944 | A word whose reading is known, with the locals of that reading. | — |
| `shape head` | 950 | The head of a shape form written in a body, read by the one reader of written types of 3d with the variables of the signature (ASSUMPTIONS A103): the tensor and the type of its element. | — |
| `width of` | 954 | The type after `as`, read as a written type is. | — |

**Why what a word reads is a choice the types decide (FR-COMP-010 point 2, FR-COMP-031 point 16; ASSUMPTIONS A158, FINDINGS E632).** `b_ji = e` makes the tensor `b` when `e` is a tensor, and binds the name `b_ji` when it is not; only the types say which, and stage 4 knows none. So the locals hold, for each word, what it reads as a `Choice`: a local, none, or one of two by whether some locals hold a tensor. After `b_ji = e` with the new local l, `b` reads l if l is a tensor and what it read before if not, and `b_ji` reads no local if l is a tensor (its elements are then read through `b`) and l if not. Every question about a word is asked of that one value: `word node` reads it (`NByType` where there is a choice), and `giving` says what a value given to it does, a new local, the new value of a `mut`, or a write of elements. Two questions in a row with the same answer are one (`either`), so k names on one word ask one question of k locals, and a word reads its tensor through its own local alone (`tensor named`), so a read costs the same whatever k is. Not chosen: a local with one word it hides, followed one step (the way before E632): the word of three names read the second, and a value given to it went to the newest; reading the whole statement once for each meaning, which is 2^k readings of the line and binds its lambdas in each; deciding by the scope alone (a tensor only when `b` is one already), which would make `b_ji = a_ij` a name, against point 16; a default meaning for an unknown type, which would build a program that may run wrong (law 5). A letter in parentheses is an index (`Indexed`), or a letter given a value (`AxisNamed`: `j=e`, or a letter alone that names a value of the scope, which stage 6 says under the algebra).

**How a statement whose word the types decide is written.** Its value goes to a new local once (`local bound`): written into the elements of the tensor where the word writes, itself elsewhere (`value by types`); what the word was is settled after it (`settled by types`): the new value of a `mut`, or the fault of a name bound already. A write that stage 5 keeps names nothing, and T has it as any write (`let written`), so its loop is the loop of a write known at once.

## Files of types and files of leaves
The stage has one file of joins, files of types and files of leaves (docs/compiler/design/09 §9). A type stands with the functions that make it, read it or ask it, and any file may call those; a function that computes an answer of the stage is a leaf, called by one join. So `piecing` holds the pieces of a row, `reading` what a row is read in, `template` the tries of names, and the passes over them (`runs`, `paths`, `targets`, `shapes`) call no pass of another file. `ridgunc lint` asks it (K3, K4), with the lists the design files give. Why a word leads to nothing is one type, `Misled`, and one sentence for each of its reasons.

## `lib/front/meaning/reading.ridgun`

A leaf of stage 4, the reader of names: What every reading of stage 4 reads (10 §4): the environment of the stage, a segment, the operands and joins a reading gives, the paths of names looked up, and the parts of a row by their spans. Each function decides or says a fault from what it reads; front/meaning/compose joins them.

| Function or type | Line | What it does | Notes |
|---|---|---|---|
| `Env` | 35 | What every function of the stage reads: the rows, the trie and the scope of the section, the locals, the table of marks, the sight of 3d, the variables of the signature, the rows a text with code is built of (`TextSyms`). | 1.1.68.75; 1.1.68.105 `env_program` is the trie of every module of the program, made once and asked only where no name of the scope reads (E850); `env_section` is the number of the section, which an error of a name not found is asked by. |
| `FormSyms` | 50 | The rows a form of the grammar is built of, found once for the program: the text of a value and the join, the agent and the sink. In `Env` (`env_forms`). | 1.1.68.105; agents 1.1.68.142 (was `TextSyms`) |
| `Segment` | 54 | A segment read: its value, the parts and their items after it, and the item its value is to a name written after it: the value a pipe gives as long as no name has taken it. | 1.1.68.75 |
| `form syms` | 57 | The four rows by their keys (`form row key`), once; nothing when one is missing, which `read program` says as an internal error. | 1.1.68.142 (was `text syms`) |
| `Axed` | 64 | A tensor and its axes (04: the tensor and its index list; ASSUMPTIONS A100). | 1.1.68.112 |
| `env with locals` | 72 | The environment with other locals. | 1.1.68.81 |
| `below word` | 78 | After a value given to word w of the left side p (`word given`), after `mut w`, and after a value taken apart by a pattern: the one home of which locals each binds, for the statements after it and for the `\|\|` lines, which see them wherever they stand. | — |
| `below mutable` | 81 | — | — |
| `below pattern` | 84 | — | — |
| `word given` | 88 | What a value given to word w does, by what the word reads; `writes`: whether the statement may write the elements of a tensor. | — |
| `elements given` | 95 | What a value given to a word that reads no local does. A word with letters writes the elements of the tensor of the word before its `_` when the value reads elements and that word reads a local (`a_i = a_i + b_i`; one that is no tensor is refused by its type, FR-COMP-031 AC-28); else it is a new name, as any other word. | — |
| `elements give` | 100 | — | — |
| `head told` | 106 | A word with letters names its first word where the new local at `spot` holds a tensor, and only there: what that word hides (FR-COMP-050) is said by the types, before the statements after it. | — |
| `Joins` | 115 | The pieces of a pattern row read so far, the last first, and the words bound by them. | 1.1.68.81 |
| `Reach` | 119 | Which modules a word in front of a name may name: those the section sees, or every module of the program. | 1.1.68.78 |
| `Path` | 123 | A name written with dots: where it is read, its last piece, and the words of the module its first pieces name. | 1.1.68.82 |
| `templates of` | 126 | The names of the scope as the diagnostics write them, by their templates. | — |
| `lookup callee` | 130 | The declarations a reading ends on, of the kinds asked, for the section read. | — |
| `segment refused` | 134 | The same of the head of a segment: what follows it, whose words it would have read, is read no further. | — |
| `binding of` | 138 | The words bound nowhere yet, for a group at a place, in what is read here. | — |
| `function hidden` | 143 | What is said of a variable with the whole name of a function that can be read here (FR-COMP-050): one of the module, of its imports, or of the language. A name whose first place is an operand (`s out`) is never written as its word alone, so no variable is taken for it. | — |
| `begins with word` | 152 | — | — |
| `hides function` | 157 | The place of the function is a note under it; one of the language stands in no file of the program. | — |
| `wild bound` | 164 | The option every value takes: it binds nothing. | — |
| `in scope` | 168 | Whether a word has a meaning here: a local, or the first word of a name. | — |
| `elements named` | 173 | The tensor and the letters of a word that the scope reads as the elements of a tensor (FR-COMP-031 point 16): a word with letters that is no name of the scope by its whole spelling, after the word of a tensor in scope. None for any other word: it is a name. | — |
| `spells elements` | 179 | — | — |
| `stems bound` | 183 | The words with letters a left side binds, each with the word before them and what that one reads there; `t_` has no letters. | — |
| `stem written` | 188 | — | — |
| `reads elements` | 193 | Whether a value reads elements, by the types where they decide it: some node of it does. | — |
| `either read` | 196 | — | — |
| `node elements` | 202 | Whether a node reads elements: a subscript of letters where its whole spelling is no name, or one with an index at one of its places in parentheses (`t_(j, i)`, `m_(i=0..2, 1)`). | — |
| `is index place` | 213 | A place that is an index of the algebra (`place axis`): a letter alone that is no name of the scope, or a letter that runs over a range. | — |
| `tensor in scope` | 221 | A tensor of the scope by its word (FR-COMP-031 point 16, "a tensor in scope"): a local, or a name that is that word alone; a name of more words that begins with it (`first word _`) is none. | — |
| `path of` | 229 | Where a name written with dots is read: the longest run of its first pieces that names a module (ADR-0028 rules 7 and 9; any module of the program, as ASSUMPTIONS A73), in the trie of that module, else of the scope; then its last piece alone, or a type and a constructor of that type (FR-COMP-045 point 7; ASSUMPTIONS A97), read with the names a nearer tier hides: the type says which (`Timeout.Timeout` beside a `Timeout Int` of the program). | — |
| `module trie` | 237 | The trie a name is read in after the words of module m: the names of m, given operands the scope writes. | — |
| `path left` | 241 | What is left of a path after the words of its module: a name, or a type and a constructor of it, read in that module, or in the scope with none. | — |
| `ctors owned` | 249 | The constructors of the type a word leads to. | — |
| `module named by` | 258 | The module the words at the front of a segment name: the longest run of bare words, none a local, that names one, a module word after a module word being its submodule (ADR-0028 rules 1, 3, 7); with those words. Words of several modules name none, unless a longer run names one. | — |
| `longest module` | 263 | It ends: each turn adds one of the items after the first to the words. | — |
| `longer module` | 270 | One more bare word, not a local, after the words of a module. | — |
| `module by words` | 276 | A module by its words: one the section sees (its own, an import, an alias: ADR-0028 rule 2), a submodule of the module the words before named (rule 7), or any module of the program. | — |
| `taker path` | 285 | The path of the name written with dots at the first of the parts, given the value before it (`i`): none for a part with no dot. After the value of a pipe it is of any name, a constructor with its type among them, whose first part that value is; after a value written there it is of a module alone, for a constructor stands before its parts (FR-COMP-014 points 1 and 2). | — |
| `module path` | 293 | A path that begins with the words of a module, or with those of several; a type before its constructor is none. | — |
| `dotted unread` | 300 | A name written with dots from whose last piece no reading starts: no such constructor of its type, or no such name of its module. | — |
| `PlaceWrite` | 306 | The places of tensors a tuple writes (`t_(0), u_(1) = two 4`): each takes the value of its item through a local at its place, written after the binding and before the statements after it. | — |
| `writes before` | 309 | The places written one after another, then r. | — |
| type `ParTarget` | 66 | — | |
| `Along` | 69 | A run read as far as it goes: what was made of it, the last first, and the parts and their items still to read. | — |
## `lib/front/meaning/declaring.ridgun` (188 lines)

A leaf of stage 4, the reader of names: The written items of a section joined into the functions of stage 4 (10 §5): their clauses, the rows of the functions, and what is declared twice or merged. Each function decides or says a fault from what it reads; front/meaning/compose joins them.

| Function or type | Line | What it does | Notes |
|---|---|---|---|
| type `FnRow` | 34 | A row of a function: its number, its declaration, the items it writes, in the order written (3b holds them the last written first: the order of the clauses is the order they are tried). | 1.1.68.111 |
| `section trie put` | 37 | The trie of the names of each section, made once (`section trie`). | 1.1.68.148 |
| `clause vars` | 42 | The variables of the signature of a function, closed: a type written in a clause names those of its signature; a function with no signature has none. | 1.1.68.101, ASSUMPTIONS A103 |
| type `WrittenClause` | 49 | A clause as written: the row left of `=`, the body, the number of the declaration of the function it is written under (0 for the first signature, 1 for the one written again, and so on) and the place of that signature. | 1.1.68.111; 1.1.68.120 |
| `clauses written` | 54 | The clauses written the items of a function, in their order, each with the number of its declaration and the place of that declaration's signature. | 1.1.68.107: the number of its declaration, for `arms merged` (FINDINGS E147); 1.1.68.120 |
| type `ItemClauses` | 61 | What an item gives the clauses of a function: the items nested in a signature, one clause, or none. | 1.1.68.111 |
| `item kind clauses` | 65 | What an item gives to the clauses of a function: the items of a signature, one clause (with the number and place of its declaration), or nothing. | 1.1.68.107; 1.1.68.120 |
| type `DeclaredArm` | 76 | An arm of a function with the number of its declaration and the place of that declaration's signature. | 1.1.68.120 |
| `duplicates said` | 87 | FR-COMP-005 point 3: a declaration written again joins the earlier ones when each of its clauses takes a constructor none of them names (the first constructor of its patterns); any other stops the build, said at its signature (ADR-0035 rule 4). The constructors named grow by declaration: the earlier ones are a map by the number of their symbol, the current one a list joined to the map when the next declaration starts, so each clause costs log n. The arms of one declaration follow each other (`clauses written`), so a declaration refused skips only its own; what it named is not taken and its arms are no part of the function, so that one fault is said once (its clauses are not said to be never reached) and the declarations after it are judged as written. `told` says what is known of the file of a place. | 1.1.68.120 |
| `declarations refused` | 95 | The arm each declaration refused is refused by, in their order. | 1.1.68.173 |
| `arms after decl` | 105 | The arms that follow those of one declaration: drops the leading arms of that number and stops at the first of another. | 1.1.68.141 (was a filter of all the rest) |
| `duplicate fn` | 112 | The fault of a declaration written again that does not join: "duplicate function definition '<name>'", in the function, at its signature. | 1.1.68.120 |
| `arm ctor` | 120 | The first constructor the patterns of an arm take, if any (`first ctor`). | 1.1.68.120 |
| `first ctor` | 123 | The first pattern of a list that is a constructor, as its callee. | 1.1.68.120 |
| `arm ctors` | 128 | The constructors named so far by a declaration, with the first one of an arm added. | 1.1.68.120 |
| `ctor taken earlier` | 135 | Whether an earlier declaration names a constructor the callee may be (any of its symbols in the map). | 1.1.68.141 (was `callee among`, a filter of a list) |
| `ctors taken with` | 138 | The map of the constructors named, with the symbols of one callee put in. | 1.1.68.141 |
| `arms merged` | 148 | The arms of a function written in one declaration or in several, in the order they are tried: those of one stay as written; of several, the arms with given shapes in the order written, then those that take every value, the last declaration first. One walk. | 1.1.68.107; 1.1.68.120 |
| `of one declaration` | 156 | Whether every arm is of one declaration: they then stand as written. | 1.1.68.175 |
| `arm takes all` | 161 | An arm with no condition and no guards whose every pattern is a new local or `_`. | 1.1.68.107 |
| `has guards` | 166 | A result that is guards: a match of no value. | 1.1.68.107 |
| `pat takes all` | 170 | A pattern that takes every value: a new local or `_`. | 1.1.68.107 |
| `held in` | 177 | What the reading of a function says is said in that function: a type error with no holder gets the function (ADR-0035 point 5). | — |
| `param places` | 182 | The parameters of a function: a local at the place 3d gives each parameter of its signature (the first type of its piece, FR-COMP-013 point 1), where nothing binds. | — |
| `clauses of decl` | 187 | The clauses a declaration writes, in order. | — |
| `decl spelled` | 191 | The words of a declaration, as its signature writes them. | — |
| `unread function` | 195 | A function that could not be read: a body in error, no parameter. | — |

## `lib/front/meaning/letters.ridgun`

A leaf of stage 4, the reader of names: Names with letters (FR-COMP-010 point 2, FR-COMP-031 point 16; ASSUMPTIONS A158): which locals have letters, how a subscript is spelled, the letters a subscript names and the axes they give. Each function decides or says a fault from what it reads; front/meaning/compose joins them.

| Function or type | Line | What it does | Notes |
|---|---|---|---|
| `named tensor` | 32 | A name after a shape form binds the tensor (`PAs`); `_` matches it without a name; any other pattern is said. |   |
| `held named` | 39 | The locals where one of ls holds what was asked. Of a tensor: the word before the `_` of w reads that local when it may read it, for one word names one tensor (FR-COMP-031 point 16). | — |
| `reads held` | 47 | What a word reads in each answer of the types, with the locals of that answer: where a local is held as a tensor, the word before the `_` names it (`held named`). It ends with the choice, each side of which is smaller. | — |
| `given axis` | 52 | An axis written after `arg`: kept, it is given to the function; a value fixes it, and is said. |
| `bound letter` | 60 | The left side of `i=a..b`: one letter of an axis alone; any other is said at it. |
| `letter of word` | 67 | — |
## `lib/front/meaning/shapes.ridgun`

A leaf of stage 4, the reader of names: The shapes of values made and matched (spec.md "Tensors"; FR-COMP-020): calls of constructors, literals, the shapes of patterns of tensors and lists, a value made or whole. Each function decides or says a fault from what it reads; front/meaning/compose joins them.

| Function or type | Line | What it does | Notes |
|---|---|---|---|
| `made call` | 34 | A call: a constructor of a type with a shape form makes the literal of that tensor (`made literal`), any other is a call (`apply`). Every call of stage 4 is made here: a named head, a head with the rest, a call in a hole. No spelling is compared: the type of the constructor is asked (`shaped ctor`). | 1.1.68.102, ASSUMPTIONS A106 |
| `brackets asked` | 42 | What is said of a call that writes the type of a tensor in parentheses, `Tensor(Int, 2)`: the constructor of a type with a shape, touched (`touching`) by an operand that is no list written. | — |
| `shaped ctor` | 49 | The tensor type a constructor makes, when the row of its type is shaped: the question `shaped row` of 3d, the form 3b wrote in the row, never the name (ASSUMPTIONS A106). | 1.1.68.102, ASSUMPTIONS A106 |
| `shaped owner` | 55 | A constructor and the row of its type: that type, when it has a shape form. |   |
| `made literal` | 63 | The literal of a tensor (FR-COMP-020 point 3): `TensorLiteral` with the tensor type and its dimensions from the list written after its name (`written shape`), the values in row order its parts; any other operand is said (`literal wanted`). Stage 5 types it by its form. | 1.1.68.102, ASSUMPTIONS A106 |
| `literal wanted` | 69 | The diagnostic of the constructor of a tensor with no list written after it: a list value becomes a tensor by `tensor from list`. | 1.1.68.102, ASSUMPTIONS A106 |
| `written shape` | 77 | The dimensions and the values of a list written: a level is a dimension while every item of it is a list written and all have one length (FR-COMP-020 point 3); where that stops, the items are the values (`Tensor [[1, 2], [3]]` is one dimension of two lists). Read on N, where a list written is `NList` and nothing else is, after its values were read once. | 1.1.68.102, ASSUMPTIONS A106 |
| `list items` | 82 | The items of a list written, when the node is one. |   |
| `shape levels` | 86 | The levels of a list written, one dimension each, while `same lists` holds. |   |
| `same lists` | 92 | Every cell a list written and all of one length: that length, and their items in order. |   |
| `list level` | 95 | The fold of `same lists`. |   |
| `pattern callee` | 106 | A constructor in a pattern: one of a type with a shape form is said, a tensor is matched by its shape (`(Tensor[T * n] t)`). | 1.1.68.102, ASSUMPTIONS A106 |
| `shaped of` | 112 | The kind of a shape pattern; `PError` for a head that was said. |   |
| `size pattern` | 118 | A size where a pattern stands (FR-COMP-010 point 1): a number the literal, `0` any size, a word binds a local at its own place (`_` matches any); a name written twice is said by the rule of patterns; any other atom is said at it, "a size of a pattern is a number, `_` or a name". | 1.1.68.101, ASSUMPTIONS A104 |
| `place of run` | 128 | The place of a run, from its first item to its last. | 1.1.68.81 |
| `shape written` | 133 | The shape form of a node of S, when it is one. | 1.1.68.102 |
| `ctor pattern` | 138 | The pattern of a constructor, and an item after its parts said. | 1.1.68.81 |
| `run item at` | 145 | The item at a place of a run; one a reading gives is always there. | 1.1.68.81 |
| `is rest` | 158 | Whether a fill is the hole that takes the rest. | 1.1.68.79 |
| `made or whole` | 152 | The call of a name with the operands written; with none and holes open, the name as a value, as a name written whole in a hole is (`whole of`, design 10 §1). | 1.1.68.112 |
| `named value` | 164 | A name written whole: with no operand, the value of its call; with operands open, the function as a value (a function, a constructor, a field). | 1.1.68.76: operands open (ASSUMPTIONS A87) |
| `whole of` | 168 | A name written whole; the constructor of a tensor so written has no list of values, and is said. | 1.1.68.102, ASSUMPTIONS A106 |
| `whole name` | 173 | The value of a name written whole: its call with no operand, the function itself with operands open. | 1.1.68.76 |
| `size patterns` | 179 | The patterns of the sizes, in order; a rank `k` is k patterns of any size at it. | — |
| `rest fill` | 186 | The place where the hole that takes the rest starts, if the reading has one. | — |
| `rest operands` | 192 | The call of c with what it holds and the operands read, and the rest of the row. | — |
| `settings before fault` | 199 | The settings of a quota before the first that could not be read, each with its place, its kind and its value, and what was said of that one; `ks`: those before, the last first. Each step takes one. | — |
| `scopes around` | 205 | A block in the scope of each setting, the first the outermost. | — |
| `called with` | 211 | A name and its operands, read, with `k` holes left open: what the name says, what they say, and the call, whether it heads an expression or fills a hole. Of the type of a tensor written in parentheses only that is said: what its operands say comes from the same fault. `touched`: whether the part after the name touches it. | — |
| `call refused` | 217 | What is said of a call and its operands together, and the error that stands for it. | — |
| `rank made` | 223 | The fault of a tensor made whose type writes a rank and no sizes. | — |
| `shape pattern ended` | 227 | The fault of what follows the name of a shape pattern. | — |
| `item span` | 231 | The place of a name written in several parts of a run of a pattern: from the part at i to the one before the part at j. | — |
| `given fills` | 235 | The fills of a reading but the one that takes the rest. | — |
| `called whole` | 239 | A name that fills a hole, with its operands: no hole of its own is left open. | — |

## `lib/front/meaning/targets.ridgun`

A leaf of stage 4, the reader of names: The left sides of statements: what a write names (a place, a tuple, a field on a path), and what a statement rebinds. Each function decides or says a fault from what it reads; front/meaning/compose joins them.

| Function or type | Line | What it does | Notes |
|---|---|---|---|
| `parenthesized left` | 29 | The names of a result of several values are bound without parentheses (ADR-0025): a tuple in parentheses at the left of `=` is said, `write a, b = e, not (a, b) = e`. | 1.1.68.129 |
| `in parentheses` | 38 | A tuple written in parentheses starts before its first part; `a, b` starts with it (the spans of S say what was written). | 1.1.68.129 |
| `unread binding` | 42 | A block whose last line binds a name. | — |
| `mutable written` | 46 | A name that is not `mut`, written. | — |
| `sub spelling` | 53 | A subscript as written, and the word of its tensor. | — |
| `sub tensor word` | 58 | The word of the tensor of a subscript or an index, for a diagnostic. | — |
| `tensor told` | 64 | — | — |
| `rebound` | 69 | The diagnostic of a local bound without `mut` given a new value (spec: immutable by default). | 1.1.68.83 |
| `field named` | 78 | The field of a name, by the readings of the scope from its word with one operand, its record; among several, stage 5 chooses by the type. | 1.1.68.83; 1.1.68.153: a field written with dots is read where its path says (`path of`) |
| `field on path` | 85 | The field of the last piece of a path, in the trie of its module; a path of no module is said. | 1.1.68.153 |
| `field in` | 91 | The field of a word in a trie, by its readings with one operand; none is said with the field as written. | 1.1.68.153 |
| `field of lead` | 98 | The fields a reading ends on. | 1.1.68.83 |
| `field of callee` | 102 | A callee as a reference to a field. | 1.1.68.83 |
| `all places` | 107 | A left side of places alone (`v_(0), v_(5) = …`): it writes them, and binds no name. | — |
| `value there` | 113 | The value of a block that ends by writing an element: `()` where that is what was asked, else the value named. | — |
| `let given` | 119 | The value x given the name or the pattern p, then the rest. | — |
| `let one` | 128 | — | — |
| `set there` | 133 | What the local of a word is given, once the value has its own: the value, where it is a name; the setting of the local bound with `mut`; nothing, where the value was written into a tensor. | — |
| `done there` | 139 | — | — |
| `word said` | 143 | What is said of a word given a value: a name bound already, and one that no line after it reads. | — |
| `mutable gives` | 150 | What a new local that may change is given; none where the word would write the elements of a tensor, which is refused. | — |
| `mutable give` | 155 | — | — |
| `mutable settled` | 160 | What a block gives that ends with the elements of a name written. | — |
| `reads nothing` | 167 | Whether the last statement of a block gives its value to a name, which no line after it reads: a word bound for the first time, one written with `mut`, or a pattern that is not of places alone. | — |
| `WordUse` | 176 | What a statement that gives a value to a word does, `ss` the statements after it: writes the elements of a tensor, sets a local, names the value for nothing that reads it, or for the statements after it, a name of its own or one bound already (`NameAgain`, which is a fault); or one of these by the types. | — |
| `use of word` | 179 | Which of the six it does: known at once, or decided by the types. | — |
| `writes by types` | 188 | Whether the word writes the elements of a tensor, where the types decide it; none where it is known. | — |
| `meaning told` | 194 | One meaning of a word, read: the node and what reading it said, which waits there and is said when the types keep this meaning. | — |
| `node read` | 200 | The node a reading gave; of one that gave none, the node of an error at the place of the word. | — |

## `lib/front/meaning/lines.ridgun`

A leaf of stage 4, the reader of names: The `||` lines (FR-COMP-009): the names a line binds, its targets, and the faults of its places and indices. Each function decides or says a fault from what it reads; front/meaning/compose joins them.

| Function or type | Line | What it does | Notes |
|---|---|---|---|
| `ParLine` | 35 | A line of `||`: the value it computes and the name it binds, if one. | 1.1.68.83 |
| `line name` | 49 | The name a line binds; one with none is said. | 1.1.68.83 |
| `line pat` | 67 | The pattern of the local of a line with no name. | 1.1.68.83 |
| `line var` | 71 | The local of a line with no name, as a value. | 1.1.68.83 |
| `no par name` | 125 | The diagnostic of a line of `||` with no name where one is needed. | 1.1.68.83 |
| `par line parts` | 129 | `ss`: the statements after these lines, which read what each names. | |
| `par line split` | 136 | A line whose pipe goes to a name or a place has the value before that pipe; one whose pipe goes on into a call names nothing, and its value is the whole line. | |
| `par target` | 144 | What a line's pipe goes to: an element of a tensor, a name, or nothing a line binds. The word at the end of a line whose value is read after it names that value, a name of the scope too (FR-COMP-014 point 3); in lines that give the tuple of their values it is a call where the scope says so. | |
| `bare names alone` | 154 | Whether what stands after a pipe is a word, or words with commas between. | — |
| `is bare word` | 159 | — | |
| `par lines in` | 165 | The lines of `\|\|` a row ends with, and the statements after them: what is written before the lines, which reads their names; none in a row that ends with no such line. | — |
| `gives tuple` | 172 | Whether the lines give the tuple of their values: none names its value, and nothing is written after them. | — |
| `BlockRead` | 176 | The statements of a block with no `\|\|` line, or its lines and the statements they serve, none where nothing is below them. | — |
| `block apart` | 181 | The statements of a block with the `\|\|` lines taken out, and those lines, which serve the whole block wherever they stand (FR-COMP-003). Where a line writes an element, the write stays in its place, after the statements before it: the value alone is a line. A last group that gives the tuple of its values is the value of the block, and stays. | — |
| `value apart` | 191 | The statements of a block before a last group of lines that gives the tuple of its values, and that group; all of them where none does. | — |
| `tuple of lines` | 196 | — | — |
| `valued lines` | 202 | Lines with nothing after them, which give the tuple of their values; none where one names a value, which no code reads. | — |
| `serving lines` | 209 | The lines a statement is, which serve what is read after them. | — |
| `served of statement` | 214 | — | — |
| `par written` | 218 | The lines of `\|\|` a statement is, alone or as the one item of a row. | — |
| `left of statement` | 222 | A statement as it stays in its place: of a group of lines, those that write an element. | — |
| `named lines` | 230 | The lines that name their value; the others write an element. | — |
| `no value line` | 234 | The fault of lines of `\|\|` with no line below them that gives their value. | — |
| `written tensor` | 117 | — | |
| `element told` | 122 | The first name written twice of an element with its place, when there is one. | 1.1.68.175 |
| `is placed` | 43 | Whether a line of `\|\|` writes a place of a tensor. | |
| `binds nothing` | 37 | — | |
| `woven` | 59 | The patterns of the lines in their order: those read for the named lines, and a local at its place for a line that writes an element. | |
| `twice written` | 102 | A tensor word and its numbers, for each place; one written again by a later line is said there. | |
| `unnumbered at` | 90 | — | |
| `element written` | 112 | The element a place writes, as a text that says one element and no other; none when a number is not known. | |
| `par places said` | 82 | The places the lines write: each written with numbers, and no two lines one element of one tensor. | |
| `line target` | 75 | The place or the name a line of `\|\|` gives its value to. | |
| `places unnumbered` | 87 | — | |
| `written indices` | 96 | The places after the tensor, as written: `t[i, j]` and `t_(i, j)`. | |
## `lib/front/meaning/guarding.ridgun`

A leaf of stage 4, the reader of names: Guards, spreads, wild options and the parameters of lambdas: what ends a guard, what a spread matches, and the faults of a parameter. Each function decides or says a fault from what it reads; front/meaning/compose joins them.

| Function or type | Line | What it does | Notes |
|---|---|---|---|
| `ended guards` | 33 | A guard block whose last option is `otherwise`, else the same block with a diagnostic at it (FR-COMP-038 "Guards" 5, "Alternatives" 5). | 1.1.68.115 |
| `guards unended` | 38 | The diagnostic of a guard block that does not end with `otherwise`. | 1.1.68.115 |
| `spread match` | 46 | Alternatives on a tuple written in place, whose every option is a tuple pattern of that width or `_`, are a match of the elements, no tuple made (FR-COMP-038 point 9); any other alternatives a match of the one value. | 1.1.68.109 |
| `spread arms` | 54 | Each option as the patterns of the elements: a tuple pattern of the width gives its parts, `_` one `_` for each; any other option, no spread. | 1.1.68.109 |
| `tuple parts each` | 62 | A pattern of the tuple as patterns of its n elements: a tuple pattern of the width, its parts; `_`, one `_` for each; any other, none. | 1.1.68.169 |
| `wild option` | 69 | The diagnostic of an option written `| _ =>` (FR-COMP-038 "Alternatives" 3), in the words of the old reader. | 1.1.68.117 |
| `parameter checked` | 76 | A parameter read: one kept stays with what its reading says (a keyword, a name bound twice); any other is the one fault said at it, its names bound as written so that the body says nothing more about them. | 1.1.68.129 |
| `parameter refused` | 80 | The fault of a parameter that is not kept, with its names. | — |
| `kept parameter` | 87 | Names, `_` and tuples of them are kept, and a word alone whose reading refused it (`lone word`): what that reading said is the fault. | 1.1.68.129 |
| `names only` | 91 | A pattern of names, `_` and non-empty tuples of them. | 1.1.68.129 |
| `parameter fault` | 99 | What a lambda does not take: `()`, no parameter, says that a lambda of none is written `(=> e)`; any other the text both readers say (`lambda parameter text` of common/builtins). | 1.1.68.129 |
| `lambda part` | 105 | A parameter of a lambda: a group of several items with no constructor first is one tuple (FR-COMP-013). | 1.1.68.83 |
| `pieces only` | 111 | The text the pieces write, when no part is code. | 1.1.68.105 |
| `option scope` | 118 | What the condition and the result of an option see: the locals its first pattern binds, which are those of each other. | — |
| `named alike` | 124 | The patterns `or` joins give the same names (FR-COMP-038, several patterns for one result, point 4), each name one local: the one the first pattern binds. A name one pattern lacks is said at it. | — |
| `bound as` | 130 | — | — |
| `way said` | 139 | A pattern of which something was said is one in error, with the pattern written under it. | — |
| `local paired` | 143 | — | — |
| `names lacking` | 148 | The names of one pattern that another, x, does not give; none of a pattern in error, which was said. | — |
| `lambda node` | 159 | A lambda whose parameters were refused is a node in error: nothing that follows from it is said (01-rules E2). | — |

## `lib/front/meaning/agents.ridgun`

A leaf of stage 4, the reader of names: The agent form (FR-COMP-009): the words of an agent, its options and its row. Each function decides or says a fault from what it reads; front/meaning/compose joins them.

| Function or type | Line | What it does | Notes |
|---|---|---|---|
| `agent named` | 36 | Whether a name the scope sees reads the words of the agent form with more: some of the words right before them in the row, the word right after them (ADR-0031 rule 2, ADR-0033 point 2: a name of the program comes before a word of the grammar); then the form is its words again. | 1.1.68.142; 1.1.68.146 |
| `spells through` | 41 | Whether a name begins with the words and the word that follows them, or with the words alone when they are more than one. | — |
| `named run` | 45 | Whether a name begins with these words, when they are more than one. | 1.1.68.146 |
| `tails of` | 49 | Each run of words that ends where the words end, the whole first and none last. | 1.1.68.146 |
| `unformed` | 55 | The items of a row with each agent form that a name takes made its words again, before the row is read. | 1.1.68.142 |
| `agent words` | 62 | The words of a kind as items of S. | 1.1.68.142 |
| `leading words` | 66 | The words at the head of the items. | 1.1.68.142 |
| `agent fn count` | 71 | The number of words at the head that make the longest name written whole (`is a name whole`); 1 when none does. | 1.1.68.142 |
| `agent options read` | 79 | The mailbox and the drain of a sink; an agent of a step has none. | 1.1.68.142 |
| `sink settings` | 83 | The options of a sink in order, from the defaults of the registry; an option not read was said by the parser. | 1.1.68.142 |
| `agent row sym` | 90 | The row of a kind. | 1.1.68.142 |
| `agent parts` | 96 | The step of an agent, one expression, and the items of its first state (`agent read`): the step is the longest run of words at the head that is a name written whole, else the first item. | — |

## `lib/front/meaning/runs.ridgun`

A leaf of stage 4, the reader of names: The runs of a row: pipes, placeholders, selectors and masks, the suffix of a width and the first word operator. Each function decides or says a fault from what it reads; front/meaning/compose joins them.

| Function or type | Line | What it does | Notes |
|---|---|---|---|
| `held part` | 49 | An element of a run as a part: the value of the pipe for the placeholder. | 1.1.68.78 |
| `joint value` | 57 | The tree of operators as nodes of N: an operator with its operands is a call of the symbols declared for it; with none, the operator as a value. An operand and a suffix: what the suffix makes of the value of the operand (1.1.68.128). | 1.1.68.75 |
| `selector of` | 68 | A local that holds a sequence of n values followed by a group of two numbers or more: n, the numbers and the group (docs/lang/spec.md, the index selector). | 1.1.68.150 |
| `numbers written` | 75 | The numbers of a row of literals alone. | 1.1.68.150 |
| `number onto` | 79 | One more number onto those of a row so far; any other item ends them. | 1.1.68.150 |
| `reversed` | 83 | The numbers in the other order. | 1.1.68.150 |
| `selected` | 90 | A selector as a mask: the value matched against a tuple of its n places, a local for each place taken, the value or the tuple of those taken in the order written; a place past the last is said. | 1.1.68.150 |
| `place patterns` | 102 | The patterns of the places from j on. | 1.1.68.150 |
| `taken place` | 108 | The pattern of a place: the local of the first number that takes it, or `_`. | 1.1.68.150 |
| `first taken` | 114 | The local of the first number that takes a place. | 1.1.68.150 |
| `mask of` | 121 | The places of a mask and its span, when the part is one. |   |
| `masked` | 130 | A value matched against a tuple of the places of a mask: a local for each place kept, `_` for each dropped; the value kept, or the tuple of those kept. | The local of place k is numbered by the place k + 1 after the start of the mask, inside it, where nothing else binds: S writes a mask as its places (`Mask [Bool]`, 03 §4), without a place for each. |
| `MaskPlace` | 137 | A place of a mask: kept or not, and its local. |   |
| `mask places` | 139 | The places of a mask with their locals. |   |
| `mask pat` | 143 | The pattern of a place: its local when kept, `_` when dropped. |   |
| `kept value` | 147 | The one value kept, or the tuple of those kept. |   |
| `mask alone` | 152 | A mask with no value before it. |   |
| `suffixes ended` | 159 | What follows a suffix and its type is an operator, or the end of the run: a value there is said, and is no part of the run. Each step takes what it reads from the list. | — |
| `operands applied` | 167 | A value given its operands, as one more operand of its run, whose parts go on where they end. | — |
| `closed tie` | 177 | An operator written before its operand, in parentheses at the front of a run, where a template declared with a hole first takes it as its first operand too: two readings of one length, said (ADR-0031 rule 4). | 1.1.68.84 |
| `subject unread` | 192 | A value no reading takes as the first operand of the name after it. When a name of the scope takes a value written before the word that follows, that value is its operand whatever follows the name (ADR-0031 rule 2): a reading of that name from its word, of its own, is not given the value, and its words stand out of their places, which is said (`no reading`, design 10 §6), and the rest of the expression is read no further: it is a node in error. A word that reads nothing as a head is said where it is read. A constructor that takes parts is said at its place, and the rest is read no further. Before anything else the value stands alone. | — |
| `name unread` | 199 | The same before a name that is no constructor with parts. | — |
| `word unpiped` | 208 | A word after the last pipe that no statement reads and that names no local. | — |
| `width suffix` | 212 | An operator with the type written after it: the value before it at that width (FR-COMP-031 point 13). `to`: where the type ends. | — |
| `operator callee` | 217 | The symbols declared for an operator that the scope sees, of every tier: the built-in one and every overload. Stage 5 chooses among them by the types (FR-COMP-030); this leaf chooses none. | — |
| `callee of placed` | 222 | The symbols as a callee: one, or the symbols among which stage 5 chooses. | — |
| `pipe bound` | 45 | — | |
| `takes no pipe` | 42 | — | |
| `unpiped word` | 36 | What is said of a word after a pipe that takes nothing: a word that starts no name of the scope and follows no operand is no name of it; any other is a word of names that do not take the value. | |
## `lib/front/meaning/paths.ridgun`

A leaf of stage 4, the reader of names: Paths of names (FR-COMP-014 point 1): the module a path names, the callee looked up, and the parts of a dotted path. Each function decides or says a fault from what it reads; front/meaning/compose joins them.

| Function or type | Line | What it does | Notes |
|---|---|---|---|
| `constructor word` | 24 | The word a constructor may be written with, and the names it is read in: a name, or the last piece of a path. | — |
| `misplaced constructor` | 34 | The fault of a constructor that takes parts, written after a value (FR-COMP-014 point 1); none for anything else, a constructor of no parts among them, whatever other type has the same word with parts (FR-COMP-045 point 7). | — |
| `arrives not` | 40 | The reading ends in names the file does not see: the first of them, and the module that has it. | — |
| `names unseen` | 45 | — | — |
| `NameRead` | 52 | A name a reading reads: the place of its first part, from 0, and where its words end. | — |
| `names read` | 55 | The names a reading reads, in the order they are written: its own, then those in its holes. | — |
| `names filling` | 58 | — | — |
| `name filling` | 61 | — | — |
| `past module` | 69 | What follows the words of a module: the part and the item its name is read from, with those after each; none where nothing does. | — |

## `lib/front/meaning/reached.ridgun` (87 lines)

Which functions stage 4 reads (04): all those of a file this compiler has not checked yet, and of a file it has checked whole (`loaded_checked`) those the others reach: called, given as a value, or carrying a row of the registry that is called. A name that may mean several functions reaches each, as which one it means is said by stage 5; so what is read is never less than what is called, and the verifier of T refuses a call of a function that was not read (`ra_unread`). The rows of the functions with a line in a file not checked yet.

| Function or type | Line | What it does |
|---|---|---|
| `functions asked` | 28 | The rows of the functions with a line in a file not checked yet. |
| `read reached` | 36 | The rows asked and those they reach, each read once by `read`, in the order of the rows. What is said of a function is said in the order they are read. |
| `in row order` | 44 | The functions in the order of their rows, whatever the order they were reached in. |
| `rows named` | 48 | The rows of the functions one function names. |
| `syms led to` | 53 | The symbols one node leads to: those it names, the functions of the library that carry them, and for a group of `\|\|` lines the one that carries the group. |
| `carriers` | 58 | The functions of the library some calls name. |
| `unread sym` | 63 | Whether a symbol is a function written in a file, or a row carried by one, that is not among those read. |
| `function rows` | 68 | The rows of functions, with their declarations and items. |
| `row of function` | 74 | Row k before those given, when it is of a function of the source. |

## `lib/front/meaning/results.ridgun` (68 lines)

What a reading of stage 4 says (02, "Diagnostics"): a list in the order found, each item a diagnostic or an error whose text waits for the names of the program. `Diag` is a diagnostic whose text is written, so such an error is none yet; `texts asked` (front/meaning/notfound) makes a `Diag` of each where it stands, when the functions are read. The value of a reading with what it says is an `Out Saying`, joined as the results of every stage are (common/compose); what stage 4 gives is an `Out Diag`, whose type has no place for one left. An error of a name not found: its place, the section that reads there and the names it reads; what the reader says of it, and its first word; the word after it, when names begin with the first and none goes on so; the first word after the head that is no name of the scope; the names whose words are all there, as the text says them; and what is said of a word written with `_`. It is of what a name may see, so it says its place and no holder (ADR-0035 point 5). A value with diagnostics of the reader, whose texts are written. What a stage before this one gave, with what it said.

| Function or type | Line | What it does |
|---|---|---|
| `Saying` | 21 | — |
| `Unread` | 27 | An error of a name not found: its place, the section that reads there and the names it reads; what the reader says of it, and its first word; the word after it, when names begin with the first and none goes on so; the first word after the head that is no name of the scope; the names whose words are all there, as the text says them; and what is said of a word written with `_`. It is of what a name may see, so it says its place and no holder (ADR-0035 point 5). |
| `says` | 39 | A value with diagnostics of the reader, whose texts are written. |
| `stage said` | 43 | What a stage before this one gave, with what it said. |
| `held said` | 47 | One saying with the holder of what is said in it; an error that waits has none. |
| `not found` | 53 | What is said of a name not found. Only the word after the first and one that is no name of the scope ask something of the program: with neither, the text is whole. |
| `text whole` | 60 | The error of a name not found with its text whole: what the reader says, what is said of a word out of its place, and of the word after the first. |
| `text here` | 64 | The same with what the reader knows alone. |
| `said now` | 67 | — |
| `refused` | 72 | A part of an expression that does not read: the one fault said, and a node in error at its place. |
| `literal` | 77 | A literal of S as a literal of N. 9223372036854775808 with no minus before it is no Int: the minus makes it the smallest (`signed numbers`). |

## `lib/front/meaning/notfound.ridgun` (158 lines)

What is said of a name not found (design 10 §6). The reader keeps such an error with what it knows of the place (`Unread`, front/meaning/results) when its text asks something of the names of the program: whether some name has the word that reads nothing, or the words a name of the section goes on with after the first. The texts are asked once, when the functions are read: a program with no such error makes no table of its names, and one with some makes them once for all, and those of a section at the first error there. The words that go on from the first word of a name, by the modules whose names they are. `ons_own`: by the first word and the module, the words no other module has there and that a name no other module declares leads to: a section sees them wherever it sees the module. `ons_shared`: by the module, the others: several modules have the word, or a nearer tier may hide the names that lead to it, so a section finds which of them it sees (`words shared`). Some words that go on from one word: the first in their order, as many as a diagnostic writes, and how many they are. A word a module shares, after the first word it goes on from, with the symbols of the module it leads to.

| Function or type | Line | What it does |
|---|---|---|
| `Onwards` | 27 | The words that go on from the first word of a name, by the modules whose names they are. `ons_own`: by the first word and the module, the words no other module has there and that a name no other module declares leads to: a section sees them wherever it sees the module. `ons_shared`: by the module, the others: several modules have the word, or a nearer tier may hide the names that lead to it, so a section finds which of them it sees (`words shared`). |
| `Onward` | 30 | Some words that go on from one word: the first in their order, as many as a diagnostic writes, and how many they are. |
| `SharedWord` | 33 | A word a module shares, after the first word it goes on from, with the symbols of the module it leads to. |
| `NameTables` | 36 | What the texts are asked of: every word of a template, and the words that go on. |
| `Texts` | 40 | What the texts have found so far: what they are asked of, made when the first of them waits, and the shared words of each section that has an error. |
| `texts asked` | 44 | What the reader gives, with a diagnostic made of each error whose text waits, where it stands: what stage 4 gives has none left. |
| `one said` | 47 | — |
| `out of place` | 63 | Where the reading fails after the head: at the first word that is no name of the scope and no local. A word of no name at all is said so; a word some name has, with the words of names all in the segment, is a word out of its place, and the names are said (ADR-0031 rule 2: the error names the template). |
| `going on` | 69 | The words that go on from the first word in the names of the section, when the word after it is none of them. |
| `words going on` | 79 | The words that go on, in a name the section sees, from a first word `w` (`cpu` and the instructions of the processors): those of each module seen, no two of which have one, and the shared words of the section. What it asks is of the modules seen, whatever the program holds and however many names a module has. |
| `words known` | 92 | Every word of a template, of the names and of the operators. |
| `nodes next` | 98 | The nodes one word, one operand or the rest after a node. |
| `onwards of` | 103 | The words that go on from each first word, those of one in their order. A name that takes a value before its first word begins with a hole, so what stands below a word is entered by its plain form. |
| `second words put` | 109 | — |
| `led put` | 114 | Two first words with all the symbols they lead to: a word of one module alone, or one each of the modules shares. `several`: the symbols of the names several modules declare. |
| `placed ended` | 122 | The symbols that end at a node by their plain form. |
| `own put` | 126 | A word of module m alone, put with those of the same first word. |
| `onward longer` | 135 | The words of one module after one word with the next in their order: it is written while they are fewer than a diagnostic writes, and counted. |
| `words shared` | 146 | The shared words of the modules a sight sees that lead to a symbol it does not hide, by the first word, each once whatever modules have it. A name is hidden by its words, whatever the places of its operands, so a hidden name may be the only one with a word there (`pick twin _`, hidden by `pick _ twin`): such a word would read nothing. |
| `shared told` | 153 | One shared word, when a symbol it leads to is not hidden. |
| `onward of` | 161 | The words of a set, as a diagnostic lists them. |
| `program trie` | 168 | Every module a file could import seen, none hidden: where no name of the scope reads, the names of the modules a section does not see (FR-COMP-032 point 5). A module of the runtime library is none: no import names it. |
| `module seen` | 173 | A row of a module a file could import put in the set of `program trie`; a module of the runtime library is none. |

## `lib/front/meaning/forms.ridgun` (205 lines)

A leaf of stage 4, the reader of names: What is written, told apart before it is read: a place of a subscript, a pattern, the start of a run, where a pipe goes, a clause whose head did not parse. Each function gives a type front/meaning/compose joins one reading to, so that no join asks a condition. ── A place of a subscript ───────────────────────────────────

| Function or type | Line | What it does |
|---|---|---|
| `SubPlace` | 38 | What a place of a subscript in parentheses selects (FR-COMP-010 points 2 and 3; `place axis`).   WholePlace      nothing written, or `..`: the whole axis   GivenPlace l r  `l=r`: the letter l, given r   RangePlace a b  `a..b`   NamedPlace k    a letter alone that the scope has a name for: its value, at the letter   LetterPlace k   any other letter alone: an index   IndexPlace      a value: the index the axis is taken at |
| `args apart` | 41 | A place with each `arg` before it taken off: where they stand, the last first, and the place after them. Each step takes one off. |
| `place selected` | 46 | One place of a subscript as written: a letter alone is `NamedPlace` when the scope has its name. |
| `PatternForm` | 61 | How a part written where a pattern stands is read (`read pattern`). A word binds a local, and so does a name that begins as a variable does and a subscript of letters, by its whole spelling (`msg_i`); any other name, and a path with dots, is a constructor. What starts no pattern is `NoPattern`, said where it is told apart: a part the parser refused by what the parser found, any other by what it is. |
| `pattern form` | 74 | How one part is read; the fault of a part that starts no pattern is said here. |
| `no pattern` | 103 | A form that cannot start a pattern, where a pattern stands: said with what it is (docs/lang/spec.md: never read as `_`). |
| `word form` | 109 | `x`: the part itself, the first of a run when it is a constructor. |
| `name form` | 115 | A name with a capital letter or of more than one word: a local when it begins as a variable does, else the head of a run. |
| `LonePart` | 125 | The first part of a run of a pattern no constructor reads from, with the parts after it.   LoneLocal w       a word alone: a local   LoneWhole         a part alone, read by its own kind   LoneUnknown w     a name of S no constructor of the scope has, with or without parts   LoneFollowed x xs a part that is no constructor and has another after it: x, and those after x |
| `lone part` | 128 | Which of the four the first part is, by itself and by whether another follows it. |
| `constructor unknown` | 136 | The fault of a name no constructor of the scope has with these parts. |
| `part following` | 142 | The fault of a part written after one that is no constructor. |
| `list whole` | 146 | What is said where a pattern stands: a list written whole, a pipe, and a constructor with its parts beside others. |
| `pipe in pattern` | 150 | The fault of a pipe where a pattern stands. |
| `constructor bare` | 154 | The fault of a constructor written with its parts beside other parts, with no parentheses. |
| `LeftSide` | 159 | What stands on the left of `=`: a literal, which takes one value of its type and not every one, and is said (docs/lang/spec.md, what binds; ADR-0040); or a pattern. |
| `literal left` | 162 | Which of the two stands there; the fault of a literal is said here. |
| `RunStart` | 170 | What a run goes on with: an operator with a type after it, any other word operator, or a segment. |
| `run starts` | 173 | How a run starts: with an operator written after its operand, with one that is a word, or with a segment. |
| `width written` | 180 | The type after an operator written after its operand, with the parts and the items after it. |
| `PipedTo` | 186 | Where the value of a pipe goes in the row after it: into the row, at the placeholder written there or as the first operand of the function it begins with; before it, as its first part; or nowhere, as it has one place and more are written. |
| `piped to` | 190 | Where the value of a pipe goes, by the places marked for it in what follows, and by whether that begins with a function. |
| `piped often` | 197 | The fault of a value given to more than one place. |
| `Taker` | 201 | A name of a module written after a value that it takes: where it is read, and the parts and items from that name on (`chained`). |
| `path taken` | 203 | The path written with the words of a module after a value, and the items after it (`chained`). |
| `words taken` | 212 | The words of a module after a pipe: the name after them is read in that module, and the value of the pipe is its first operand (FR-COMP-014 point 2, ADR-0028 rule 4). After a value written there, those words begin an operand of their own. |
| `clause refused` | 224 | The arm of a clause whose head was refused by the parser: every hole a pattern in error; none for any other. |
| `holes in` | 230 | How many holes a template has. |
| `word operator first` | 235 | A word operator at the front of a run when no reading from it takes its word (ASSUMPTIONS A77); one written before its operand, alone in parentheses (ADR-0031 rule 4: `(not)` is a word of no name). |
| `word operator unread` | 244 | Whether a word operator stands as an operator: no reading takes it, and it is written as a word. |
| `form starts` | 253 | A word operator where its form starts: one written after its operand with a type after it (`as`) is the keyword only before a capital word; anywhere else its word is a name (docs/lang/spec.md, keywords and names). |
| `type first` | 259 | Whether the first part is a capital word, the type `form starts` asks for. |
| `placeholders` | 263 | The placeholders written at the top of the pieces of a row. |

## `lib/front/meaning/refusing.ridgun` (66 lines)

A leaf of stage 4, the reader of names: What becomes of a part that does not read: one fault said, and a node, a pattern or a segment in error, of which nothing more is said (01-rules E2); and what an earlier stage gives always, whose absence is an internal error (`Unmet`). What the parser and the earlier stages hold and a part given to the reader does not: each is an internal error, never a fault of the program.   NoListType    the rows have the type of lists         NoFormRow     the rows have what the forms of the grammar are built of   NoScope       a section with a function has a scope   NoStatement   a block has a statement   RangeAlone    a range stands in a place of a subscript, ArgAlone      and so does `arg`   NoAxis        what writes a tensor has an axis        NoPlace       a left side taken for a place writes one   NoPart        a run of a pattern has a part           NoTypeAfter   an operator read as a suffix has a type after it   RestInCtor    no hole of a constructor takes the rest, PackInCtor   nor several operands   RestAlone     the hole that takes the rest is read with the operands after it

| Function or type | Line | What it does |
|---|---|---|
| `Unmet` | 21 | What the parser and the earlier stages hold and a part given to the reader does not: each is an internal error, never a fault of the program.   NoListType    the rows have the type of lists         NoFormRow     the rows have what the forms of the grammar are built of   NoScope       a section with a function has a scope   NoStatement   a block has a statement   RangeAlone    a range stands in a place of a subscript, ArgAlone      and so does `arg`   NoAxis        what writes a tensor has an axis        NoPlace       a left side taken for a place writes one   NoPart        a run of a pattern has a part           NoTypeAfter   an operator read as a suffix has a type after it   RestInCtor    no hole of a constructor takes the rest, PackInCtor   nor several operands   RestAlone     the hole that takes the rest is read with the operands after it |
| `unmet text` | 35 | What did not hold, in words: the text of an internal error. |
| `broken promise` | 50 | The internal error of a promise that did not hold, at the place read. |
| `broken program` | 54 | The same of the whole program, which has no place. |

## `lib/front/meaning/piecing.ridgun` (369 lines)

The pieces of a row and of a pattern (10 §2): a row cut at its marks and at its pipes, the parts of a run, how a statement, a pipe and the left of `=` are written, and the names a pattern binds as it is read. Each function takes one of these or gives one; the leaves of the stage read them. A row cut at the marks of its operators: a run of items with no such mark between them, or the operator of a mark and where it is written. A row cut at its pipes: the pieces before the first, then each pipe with the pieces after it, up to the next.

| Function or type | Line | What it does |
|---|---|---|
| `RowPiece` | 25 | A row cut at the marks of its operators: a run of items with no such mark between them, or the operator of a mark and where it is written. |
| `Piped` | 29 | A row cut at its pipes: the pieces before the first, then each pipe with the pieces after it, up to the next. |
| `Joined` | 34 | An operand already read, or an operator, in the order of the row: what `join operators` joins. `Suffix`: an operator written after its operand with the type after it, read (`as U8`), as what it makes of its operand. |
| `Part` | 38 | A part of a run: an item as written, in S; or a value already read, in N: the one a pipe gives, or any other (the head read before the rest of its segment, the value a mask makes). |
| `PipeForm` | 42 | What follows a pipe: a call the value enters, a word the value is bound to, a drop, or options matched against the value. |
| `Statement` | 47 | A statement of a block: a value bound to a pattern (`v = e`), a value given, or a value whose row ends in a pipe to one item, which `pipe form` says is bound to it or is a call (`e -> v`): the row before that pipe, the pieces after it, the whole statement. |
| `Giver` | 51 | The mark that gives a value its place in a statement, and where it is written: only `=` may write the elements of a tensor at letters (`writes elements`). A value held while a left side is written is the local at this place (`let given`). |
| `writes elements` | 55 | Whether the statement may write the elements of a tensor: after `->` a word names a new value (FR-COMP-031 point 16; stage 6 refuses there the one of a tensor in scope, `bound subscript`). |
| `giver place` | 59 | — |
| `Called` | 64 | The value of a head: a call of its callee with the operands of its holes, or its first part. |
| `cut at marks` | 69 | The items of a row, cut at each mark the table of operators has; a mark it has not (`\|\|map`, a word of a name written with marks) stays an item of its run. `marks`: the table of marks by number, as the lexer numbered them. |
| `pieces of` | 72 | The pieces so far and the run being made, item by item. |
| `run piece` | 82 | The run being made as a piece, when it has items. |
| `signed numbers` | 90 | A mark of `sign marks` written against the number after it is the sign of that number (`-1`), as the language writes a negative number: at the front of a row or after an operator (`x + -2`), and after an operand it does not touch (`low -3`, `f x -1`), where the number joins the run before it. Else it is the operator (`x - 1`, `x-1`). `LMinInt`, 9223372036854775808, is a number only so. |
| `signed from` | 93 | The pieces with each mark asked whether it signs the number after it. |
| `signed mark` | 99 | A mark before a run: the sign of its number, or the mark. |
| `signs here` | 107 | Whether a mark at `sp` may be a sign: at the front, after an operator, or after an operand it does not touch. `acc`: the pieces before it, the last first. |
| `joined run` | 112 | The run of the number, joined to the run before it when an operand stands there. |
| `pipe pieces` | 119 | The pieces of a row told apart at the marks of the operator that joins as the pipe, the lowest: what is before the first pipe, and what each pipe gives its form to (FR-COMP-014 point 3, `pipe form`). A pipe with nothing before it or after it is said there. |
| `piped of` | 122 | The pieces before the first pipe. |
| `afters of` | 129 | The pieces after each pipe, up to the next. |
| `said sides` | 137 | A side of a pipe with no piece, said at the pipe. |
| `first side` | 140 | Nothing before the first pipe. |
| `after side` | 144 | Nothing after a pipe. |
| `pipe form` | 154 | What follows a pipe, the one home of FR-COMP-014 point 3: a list of options is matched against the value; `()` drops it; a bare word alone (on the line or below) is bound to the value when it is a local or when no name of the scope takes a value written before it (a template that begins with a hole and that word, by `takes subject`: a function, an operator, a field); anything else is a call the value enters. Whether the call would be whole, and whether the word is written again, do not count. The word bound is the item as written, so `e -> b_ji` is `b_ji = e` (FR-COMP-010 point 2). |
| `one after pipe` | 158 | One item after a pipe: options, `()`, a bare word, or a call. |
| `word after pipe` | 166 | A bare word after a pipe: bound when it is a local or when no name of the scope takes a value before it. |
| `unit written` | 172 | Whether an item is `()`. |
| `Assign` | 180 | How the left side of `=`, or the word after the last pipe of a line, gives a value its place: a word, whose reading says what the value does (`giving`); a pattern of new locals; `mut x`, a new local whose value may change; `x.f`, the field `f` of the record the word `x` reads; elements of a tensor by an index in parentheses (docs/lang/spec.md, immutable by default; FR-COMP-031, mutable fields). |
| `assign form` | 183 | What the left of `=` asks for: a name bound, a name made anew, a field, an element. |
| `mutable sub` | 194 | `mut a_(i)`: `mut` binds a name, and a left side with an index writes the content of a tensor (FR-COMP-031 point 16). |
| `mutable named` | 199 | `mut x`: the word and its place. |
| `mutable pair` | 204 | The same, from its two items. |
| `statement form` | 213 | One statement of a block: `p = e` binds; a row whose last pipe is followed by one item ends in a pipe, and `pipe form` says whether that item is bound (FR-COMP-014 point 3: only the last pipe of a line may bind); any other statement gives its value. The value is not read. |
| `bind parts` | 224 | The pattern and the value of `p = e`. |
| `last pipe at` | 229 | The place of the last pipe among the items of a row. |
| `piped statement` | 236 | A row whose last pipe is followed by one item: the items before that pipe as a row of their own. |
| `apply` | 244 | The head of a segment with the operands written after it: its value alone, or that value applied to them. Whether the value can be applied is for stage 5 to judge. |
| `called value` | 248 | The value of a head alone. |
| `Binding` | 254 | The words a group of patterns binds (those of a clause, of an alternative, of a lambda), the locals the group sees, those around it and its own, and the place the group stands. |
| `BindPlace` | 258 | Where a group of patterns stands: the patterns of a clause or of an alternative, the parameters of a lambda, the left of `=`, the names of the lines of `\|\|`. |
| `place words` | 261 | The place of a group as what is said of a word bound there says it. |
| `keyword bound` | 268 | What is said of a word that names nothing (`unbindable`), bound at a place. |
| `binding at` | 277 | The words bound nowhere yet, for a group at a place. |
| `Bound` | 281 | A pattern read, and the words bound once it is read. |
| `Bounds` | 284 | The patterns of a group, in the order written, and the words bound by them. |
| `bounds read` | 288 | Items read one after another into patterns, each with the binding those before it left. Every item is read; what is said is in the order of the items. |
| `word pattern` | 293 | A word where a pattern stands: `_` matches anything; any other word binds a new local at its place, seen from there on. A word this group already bound is said at the second place. |
| `bound word` | 299 | The local of a word, or the diagnostic of a word bound twice by one group. |
| `nth part` | 311 | The part k places from the first, or the last when the run is shorter. |
| `part span` | 318 | Where a part of a row is written. |
| `pattern refused` | 324 | The same of a pattern: it binds nothing more. |
| `lead operand` | 328 | The value of the pipe before, standing before an operator. |
| `parts placed` | 333 | The first n parts of a run whose first part is read apart, by their places from 0: the rest of the run is walked, never copied with the first in front of it. |
| `parts span` | 337 | The place of the first n parts: from the start of the first to the end of the last. |
| `first touching` | 341 | Whether the head of a run and the part after it touch. |
| `touching` | 346 | Whether the part at a place and the one after it touch, as `Tensor(Int)` and never `Tensor (Int)`. It is asked of the parts and not of what they are read as: the value of a group in parentheses stands where what it holds does. |
| `part at` | 353 | The part at a place of a segment; one the reading gives is always there, so its absence is an internal error at the segment. |
| `part span between` | 359 | The place of a name written in several parts: from the part at i to the one before the part at j. |
| `part pieces` | 363 | The words of a dotted path, where a part of a row is one. |
| `value item` | 369 | The item a part is to a name written after it, once its value is read. |
| `sequence bound` | 376 | The patterns of a clause: one local where the template has two holes or more binds them all as one sequence, and holds their number (`sequence held`). |

## `lib/front/meaning/parens.ridgun` (87 lines)

The pairs of parentheses of a file that change nothing (04, *What was written and N does not keep*; FR-TOOL-001): asked by the formatter and by nothing else, so a build pays nothing for it. One rule: a pair is left out when its function, read again without it and without the pairs already out, says the same. The reader of this stage is what judges, so no operator, name or form is known here. What is given is the places of the pairs: the printer writes the text without them (`front/read/print`), here to be read again and in the end to be kept. A file with a function that does not read keeps every pair. What a function says to who compares two writings of it: its N with no place in it (`without places`), and how much strict mode says of the writing. What a function is read again with: its lines written without some pairs, or nothing where a file of it has no text; the spellings of the marks; and what a function says, given a text and the function with its lines taken from that text, or nothing where it has a fault.

| Function or type | Line | What it does |
|---|---|---|
| `SaidOnce` | 28 | What a function says to who compares two writings of it: its N with no place in it (`without places`), and how much strict mode says of the writing. |
| `Rereading` | 34 | What a function is read again with: its lines written without some pairs, or nothing where a file of it has no text; the spellings of the marks; and what a function says, given a text and the function with its lines taken from that text, or nothing where it has a fault. |
| `Passage` | 37 | A part of a function judged by itself: the lines it is read with, and its pairs, those inside a pair before it. |
| `NameGiver` | 41 | A statement that binds names: the words it may bind them by, what stands for it where only its names are asked, the words that has, and whether its names reach the statements before it too, as those of `\|\|` lines do. |
| `needless pairs` | 44 | The pairs that change nothing in the functions of a file. |
| `lines whole` | 49 | — |
| `function freed` | 54 | The pairs of one function that go, each asked one time, from the inside out: a pair is asked for when those inside it are settled, and one around it says nothing of what it holds. No pair of another function is looked at, so a file costs the sum over its functions. |
| `passage freed` | 61 | The pairs a passage lets go, each asked one time, from the inside out: a pair is asked for when those inside it are settled, and one around it says nothing of what it holds. A passage that does not read by itself judges none, and gives them all to be asked for in the function. |
| `freed along` | 68 | The pairs out with those some passages let go. |
| `freed by halves` | 75 | — |
| `pair tried` | 83 | The pairs out with one more, when its function says the same without them. |
| `said again` | 91 | What a function says when it is read again without some pairs, or nothing where it does not read. Its lines are a text of their own, each item at its column, so all its places are of one text. |
| `said of text` | 97 | A text that has not as many items as the function is another function. |
| `is of entry` | 102 | — |
| `passages of` | 109 | A function of one signature and its clauses is judged clause by clause, and a clause of several statements statement by statement: what a statement says is read from its own words and from the names around it, so it is read with those that bind a word of it, each for its names alone, and with nothing else. Any other function is one passage. |
| `clause passages` | 115 | signed: the lines of the signature. |
| `statement passages` | 122 | — |
| `giver noted` | 130 | — |
| `words noted` | 136 | The first statement that gives each word: the one that makes its name, since those after it write in what it holds. |
| `name giver` | 140 | What a statement binds names by, where it does. |
| `lines served` | 149 | — |
| `piece items` | 155 | — |
| `statement lines` | 161 | The lines a statement is read with: those that bind its words, in their order, its own among them, and the value of the block where another statement gave it. |
| `givers of` | 170 | The statements that bind some words and whose names reach statement i. |
| `asked by` | 173 | — |
| `line standing` | 178 | — |
| `enclosed in` | 185 | Each pair in what an item writes of a function, those inside a pair before it. |
| `enclosing under` | 191 | — |
| `enclosing at` | 195 | The pairs under an expression, with its own after them. |
