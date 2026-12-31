# src/main/ridgun/lib/front/meaning/core.ridgun: function reference

Written with the source of ridgunc 1.1.68.60 on 2026-12-14 (08 step 2a, TASK-0186).

N, the core tree (03 §5): `NFn`, `NExpr`, `NKind`, the patterns, and the walk of N (03 §9): `n kids` and `n map kids`, the only functions that may end a match on `NKind` with a catch-all; they name every kind. The kinds have the prefix `N` and the patterns `P`, as S has `S` (ASSUMPTIONS A42). The builders of 04 come with the reader (08 step 2g). A tensor made in a body is `NTensor` with its form (`TensorForm`): `TensorLiteral` the tensor type and its dimensions, its values in row order the parts (ASSUMPTIONS A106, 1.1.68.102); `TensorZeros` the tensor type and its element, its sizes the parts (A103, A104). A shape pattern is `PTensor` with the tensor type, its element and a pattern for each size (A103). A value at a width (`e as U8`) is `NWidth`, the value and the type (ASSUMPTIONS A111, 1.1.68.128). `NFn` keeps the place each local was bound at, by its number (`nfn_places`, 1.1.68.106).

| Function | Line | What it does | Notes |
|---|---|---|---|
| `NFn` | 28 | A function: its symbol, its parameters, its body, the number of its locals, and the place where each local is bound, by its number (`place key`: a word written, or the place stage 4 made it at), so that what speaks of a local can name it from the source. A place holds its file: the clauses of one function may stand in several files of its module, and a byte alone would make one local of two. | |
| `NExpr` | 30 | An expression of N: its place, its number in the function, what it is. | |
| `NKind` | 50 | `NRef`: a function or a constructor as a value. `NCall`: a known name with its operands; `NApply`: a value applied to operands. `NLetMut`, `NSet`: a local that may be set, and a setting of it. `NThen`: a value whose result is not used, then the rest. `NPar`: the `\|\|` lines, joined by the locals they use, and the result. `NUpdate`: a record with fields changed (`r with f = e`). `NFieldOf`, `NFieldSet`: a field read, a field set. `NTensor`: a tensor made, with its parts. `NRead`: a tensor read along its axes: an element, a row, a column, a block, or every element (`t_(i)`, `m_(r,)`, `a_ij`, `t_`). `NWrite`: a tensor written along its axes with a value. `NDiscard`: a written `-> ()`. `NScope`: `with timeout`, `with region`, with its argument and its body. `NWidth`: a value at the width of a type, `e as U8` (FR-COMP-031 point 13; ASSUMPTIONS A111). `NIndexed`: the value of a statement whose result is written with letters (`b_ji = e`, `e -> b_ji`), with the letters of the result, which stage 5 reads as the algebra of indices when the value is a tensor (FR-COMP-010 point 2; ASSUMPTIONS A158). `NByType`: a word that such a statement gave a local, or a value given to one, with two meanings: the first when one of the locals holds what is asked (`Held`), the second when none does; stage 5 keeps one, once the types of the locals are known (FR-COMP-031 point 16). `NDone`: the value of the new local of such a statement in the answers that name no value: what the statement does, and the local holds nothing. `NError`: what could not be read, said in a diagnostic where it was found. | |
| `Held` | 80 | What a question of the types asks of a local: whether it holds a tensor, or nothing, its statement having named no value (`NDone`). | — |
| `Meaning` | 84 | One meaning of a name a left side with letters bound: its node, and what reading it said, which is said only when stage 5 keeps this meaning (ASSUMPTIONS A158). | |
| `Literal` | 89 | A value written in the source. A text with no code in it is one literal. A text in single quotes (`LitRaw`) of one character is a `Char` or a `String`, as its type says: stage 5 writes which in T, the character by its number in Unicode (`LitChar`) or the text (`LitText`), so T holds no `LitRaw`. | |
| `FieldRef` | 94 | The field a name gives: of one declaration, or of those that share the name (stage 5 chooses by types). | |
| `NArm` | 99 | An arm of a match: the ways to take it, one or more, tried in their order, each a pattern for each value matched; a condition, the result. Every way binds the same locals: a name the patterns joined by `or` give is one local (FR-COMP-038, several patterns for one result). | |
| `NBind` | 102 | A line of `\|\|`: the pattern it binds and its value. | |
| `NField` | 105 | A field given its value. | |
| `TensorForm` | 111 | The forms of a tensor made: a literal; zeros of a written tensor type, which tensor (the `Sym` of its `TTensor`) and the type of its elements, its sizes the parts (ASSUMPTIONS A103); the same filled with a value, the value the first part and the sizes after it (`Tensor[T * dims] with v`, FR-COMP-020 point 6; ASSUMPTIONS A110). | |
| `NAxis` | 124 | An axis of a tensor read or written is taken at one index (a value in its place: `t_(i)`, `m[i, j]`, `t_(x_i)`), or kept (FR-COMP-010 point 2): what a place selects, a range `a..b` or the whole axis. Apart from what it selects, a kept axis is gone along by a map (a place, or a letter written without parentheses, `a_ij`, the code of the letter; any letter, FR-COMP-031 point 2), or given whole to its function (`arg`, at the place of the word, FR-COMP-010 point 3). `t_` writes no axis: every axis is kept. The result of a read has one dimension for each kept axis (stage 5). A place in parentheses keeps what was written (FR-COMP-010 point 2, the algebra of indices; ASSUMPTIONS A158): a letter with a value (`AxisNamed`: `j=e`, or a letter alone that names a value of the scope, its read), or a letter that is an index (`Indexed`: a letter alone that names nothing of the scope, or `i=a..b`). Which of them build is said by stage 5, which knows whether the place is under the algebra. | |
| `Going` | 126 | How a kept axis is gone over: by a map (a place, or a letter written without parentheses), given whole to its function at the place of the word, or by a letter that is an index. | |
| `Lettered` | 130 | The letter of a place in parentheses, where it is written, and whether it is given with `=` (`j=e`, `i=a..b`) or written alone. | |
| `NRange` | 133 | The two ends of a range, as written (`a..b`). | |
| `NPat` | 135 | A pattern of N: its place and what it is. | |
| `PKind` | 142 | `PBind`: a new local. `PCtor`: a constructor and the patterns of its parts. `PCons`: the head and the rest of a list; `PEmpty`: the empty list. `PAs`: a local for the whole value matched. `PTensor`: a shape pattern (FR-COMP-020): which tensor, the type of its elements as written, a pattern for each dimension written (ASSUMPTIONS A102, A103). `PError`: a pattern said, with the patterns of the parts read after it, whose names stand bound. | |
| `fresh node` | 161 | A node of N as the reader makes it: with no number, which `number locals` gives once the function is whole. | — |
| `given by pipe` | 181 | A value given by a pipe to what takes it: `number locals` puts it among those of its function (`nfn_piped`). | |
| `wild patterns` | 165 | `n` patterns that take any value, in front of `acc`. | — |
| `n kids` | 171 | The direct children of a node in the order they are evaluated: a match its values, then each condition and result; the `||` lines, then the result; patterns are not children. |  |
| `n arm kids` | 202 | The condition of each arm when it has one, then its result. |  |
| `n axis kids` | 208 | The values of the axes of a tensor read or written, in order: one for `AxisAt`, the two ends of a range for a kept axis that has one, none for any other. | ASSUMPTIONS A100 |
| `n bind values` | 215 | The values of the `||` lines. |  |
| `n field kids` | 219 | The values of the fields. |  |
| `n named` | 226 | The symbols a body names, by a call or as a value, in the order of the walk in depth that takes the children in the order they are evaluated; a name shared by several declarations names each. The calls of a function are those of its body (04, what the tools read). |  |
| `n callees` | 230 | The symbols one node names: the callee of a call, a function or a constructor given as a value. | |
| `callee syms` | 235 | The symbols of a callee, in order. | 1.1.68.155 |
| `n map kids` | 239 | The node with each child replaced by what the function gives of it; the number and the place kept. |  |
| `n map kind` | 243 | The same, on the kind. |  |
| `n map axis` | 273 | An axis with its values given to a function: the index, or the ends of a range; a letter as it is. | ASSUMPTIONS A100 |
| `n map arms` | 279 | The function on the condition and the result of each arm. |  |
| `n map binds` | 284 | The function on the value of each `||` line. |  |
| `n map fields` | 288 | The function on the value of each field. |  |
| `node placeless` | 318 | — | |
| `kind placeless` | 322 | A kind without the places of the nodes under it, nor those it holds itself: its patterns' and its axes'. | |
| `pat placeless` | 335 | — | |
| `axis placeless` | 350 | — | |
| `value parts` | 295 | The parts of a node that give its value (11 §3): the rest of a binding, the second of two, the results of the arms of a match, the result of the `\|\|` lines, the body of a scope that gives it (`scope wraps`). Lowering reads the same for the last place of a body. | |
| `n hand down` | 329 | Every node with what was handed down to it from above (11 §3, the walk family): the node and its value, then each child with what `f` hands it, in the order of `n kids`. | |
| `function of clauses` | 337 | A function (04 stage 4; 10 §4): its parameters, and the arms of its clauses matched against them, its locals still known by their places. | The builder of 10 §3; it decides nothing. |
| `none numbered` | 413 | Before the first local and the first node. | |
| `number locals` | 349 | The locals of a function given dense numbers in the order the walk meets them, the parameters first, with their count and the place each number was bound at (`nfn_places`); its nodes numbered 0 to m - 1 in the order of the walk (10 §6). Nothing else changes. | The numbers the verifier of N asks for: dense locals inside the count, dense node numbers.; 1.1.68.106: the place of each local kept, so that what speaks of a local names it from the source (adapter A2; the messages of stage 5); before, a local set with `mut` lost the place of its word |
| `number local` | 355 | The number of a local: the one it was given, or the next, with the place it had. | 1.1.68.106 |
| `number all locals` | 360 | The numbers of a list of locals, in order. |   |
| `number node` | 367 | A node: its number first, then its parts. |   |
| `numbered given` | 434 | What was written of the node just numbered, kept beside the tree. | |
| `stems numbered` | 441 | The locals with letters by their numbers, once the walk has met every local. One it has not met stood in a statement that was refused, which is said there: it binds nothing, and a word that would read it reads nothing. | |
| `stem numbered` | 444 | — | |
| `locals numbered` | 516 | — | |
| `number kind` | 374 | The parts of a node in the order they are evaluated: a value before the pattern that binds it, a match its values then its arms; each kind named. |   |
| `number nodes` | 469 | A list of nodes, in order. |   |
| `number axes` | 476 | The axes of a read or a write, their values numbered in order (an index, the two ends of a range); a letter as it is. | ASSUMPTIONS A100 |
| `number arms` | 491 | An arm: its patterns, its condition, its result. |   |
| `number ways` | 499 | — | 1.1.68.169 |
| `number cond` | 505 | The condition of an arm, when it has one. |   |
| `number binds` | 512 | A line of `||`: its value, then its pattern. |   |
| `number fields` | 519 | The values of the fields. |   |
| `pattern kids` | 525 | — | 1.1.68.169 |
| `pattern in error` | 539 | Whether a pattern, or one in it, is in error: what it binds was not read whole. | 1.1.68.172 |
| `is pattern error` | 619 | — | |
| `pattern renamed` | 547 | A pattern with each local it binds that has another in the table replaced by it. | 1.1.68.169 |
| `local renamed` | 560 | — | 1.1.68.169 |
| `number pats` | 565 | A list of patterns, in order. |   |
| `number pat` | 572 | A pattern: the locals it binds, its parts; each kind named. |   |
| `spans from` | 601 | What a call takes in the source, from its head, whose span is given, to its last operand. | — |
| `spans of` | 606 | From the first of the values to the last; `at` where there is none. | — |
| `top pats` | 610 | The patterns a node binds directly, numbered from 1. | — |
| `with numbers` | 614 | Patterns side by side, the first numbered k, each after all the parts of the one before. | — |
| `pat size` | 618 | The number of patterns in a pattern, counting itself and all its parts. | — |
| `bound pats` | 622 | The patterns an expression binds itself. | — |
| `literal written` | 652 | — | — |
| `node type` | 661 | The type of a node. A variable read has the type of its local: they are one unknown, so nothing has to say that they are equal, and what does not fit is said at the use, by what asks it there. | — |
| `callee candidates` | 667 | The symbols a callee may be: one, or those among which the scope did not choose. | — |
| `then done` | 672 | The step k at the place p, then the rest. | — |
| `is given` | 675 | — | — |
| `made of` | 680 | A tensor made of the values es, by the form given; what was said of its shape stands where it could not be read. | — |
| `par binds` | 685 | Each pattern with its value, one after another. | — |
| `block binds` | 768 | The locals the statements of a block bind one after another: what the value of a `\|\|` line of the block may read, with the names of the lines. | |
| `pattern binds` | 775 | — | |
| `local bound here` | 778 | — | |
| `bodies read` | 690 | The functions whose bodies are read, by the number of their symbol. | — |

Tests: src/test/ridgun/test core.ridgun (kids checks), tests/runtime/run-core.sh.
