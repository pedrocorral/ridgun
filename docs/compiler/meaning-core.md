# src/main/ridgun/lib/front/meaning/core.ridgun: function reference

Written with the source of ridgunc 1.1.68.60 on 2026-12-14 (08 step 2a, TASK-0186).

N, the core tree (03 §5): `NFn`, `NExpr`, `NKind`, the patterns, and the walk of N (03 §9): `n kids` and `n map kids`, the only functions that may end a match on `NKind` with a catch-all; they name every kind. The kinds have the prefix `N` and the patterns `P`, as S has `S` (ASSUMPTIONS A42). The builders of 04 come with the reader (08 step 2g). A tensor made in a body is `NTensor` with its form (`TensorForm`): `TensorLiteral` the tensor type and its dimensions, its values in row order the parts (ASSUMPTIONS A106, 1.1.68.102); `TensorZeros` the tensor type and its element, its sizes the parts (A103, A104). A shape pattern is `PTensor` with the tensor type, its element and a pattern for each size (A103). A value at a width (`e as U8`) is `NWidth`, the value and the type (ASSUMPTIONS A111, 1.1.68.128). `NFn` keeps the place each local was bound at, by its number (`nfn_places`, 1.1.68.106).

| Function | Line | What it does | Notes |
|---|---|---|---|
| `one character` | 59 | The number in Unicode of the one character a text is, when its bytes are that character in UTF-8 (FR-COMP-020 point 6 writes `Tensor[Char * 8 * 8] with '.'`; spec: a `String` is a sequence of `Char`). | 1.1.68.168 |
| `first number` | 66 | The number the first bytes of a text give, read as those of one character. | 1.1.68.168 |
| `lead bits` | 71 | The bits of the number in the first byte: all those of a byte alone, those after its marks in a byte others follow. | 1.1.68.168 |
| `bytes joined` | 79 | The number with six bits more of each byte from place i on. | 1.1.68.168 |
| `n kids` | 142 | The direct children of a node in the order they are evaluated: a match its values, then each condition and result; the `||` lines, then the result; patterns are not children. |  |
| `n arm kids` | 173 | The condition of each arm when it has one, then its result. |  |
| `n axis kids` | 179 | The values of the axes of a tensor read or written, in order: one for `AxisAt`, the two ends of a range for a kept axis that has one, none for any other. | ASSUMPTIONS A100 |
| `n bind values` | 186 | The values of the `||` lines. |  |
| `n field kids` | 190 | The values of the fields. |  |
| `n named` | 197 | The symbols a body names, by a call or as a value, in the order of the walk in depth that takes the children in the order they are evaluated; a name shared by several declarations names each. The calls of a function are those of its body (04, what the tools read). |  |
| `n callees` | 201 | The symbols one node names: the callee of a call, a function or a constructor given as a value. | |
| `callee syms` | 206 | The symbols of a callee, in order. | 1.1.68.155 |
| `n map kids` | 210 | The node with each child replaced by what the function gives of it; the number and the place kept. |  |
| `n map kind` | 213 | The same, on the kind. |  |
| `n map axis` | 243 | An axis with its values given to a function: the index, or the ends of a range; a letter as it is. | ASSUMPTIONS A100 |
| `n map all` | 249 | The function on each node of a list. |  |
| `n map arms` | 253 | The function on the condition and the result of each arm. |  |
| `n map binds` | 258 | The function on the value of each `||` line. |  |
| `n map fields` | 262 | The function on the value of each field. |  |
| `function of clauses` | 311 | A function (04 stage 4; 10 §4): its parameters, and the arms of its clauses matched against them, its locals still known by their places. | The builder of 10 §3; it decides nothing. |
| `number locals` | 323 | The locals of a function given dense numbers in the order the walk meets them, the parameters first, with their count and the place each number was bound at (`nfn_places`); its nodes numbered 0 to m - 1 in the order of the walk (10 §6). Nothing else changes. | The numbers the verifier of N asks for: dense locals inside the count, dense node numbers.; 1.1.68.106: the place of each local kept, so that what speaks of a local names it from the source (adapter A2; the messages of stage 5); before, a local set with `mut` lost the place of its word |
| `number local` | 329 | The number of a local: the one it was given, or the next, with the place it had. | 1.1.68.106 |
| `number all locals` | 334 | The numbers of a list of locals, in order. |   |
| `number node` | 341 | A node: its number first, then its parts. |   |
| `number kind` | 347 | The parts of a node in the order they are evaluated: a value before the pattern that binds it, a match its values then its arms; each kind named. |   |
| `number nodes` | 442 | A list of nodes, in order. |   |
| `number axes` | 448 | The axes of a read or a write, their values numbered in order (an index, the two ends of a range); a letter as it is. | ASSUMPTIONS A100 |
| `number arms` | 463 | An arm: its patterns, its condition, its result. |   |
| `number cond` | 471 | The condition of an arm, when it has one. |   |
| `number binds` | 478 | A line of `||`: its value, then its pattern. |   |
| `number fields` | 485 | The values of the fields. |   |
| `number pats` | 491 | A list of patterns, in order. |   |
| `number pat` | 497 | A pattern: the locals it binds, its parts; each kind named. |   |

Tests: src/test/ridgun/test core.ridgun (kids checks), tests/runtime/run-core.sh.
