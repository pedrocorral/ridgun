# src/main/ridgun/lib/front/meaning/core.ridgun: function reference

Written with the source of ridgunc 1.1.68.60 on 2026-12-14 (08 step 2a, TASK-0186).

N, the core tree (03 §5): `NFn`, `NExpr`, `NKind`, the patterns, and the walk of N (03 §9): `n kids` and `n map kids`, the only functions that may end a match on `NKind` with a catch-all; they name every kind. The kinds have the prefix `N` and the patterns `P`, as S has `S` (ASSUMPTIONS A42). The builders of 04 come with the reader (08 step 2g). A tensor made in a body is `NTensor` with its form (`TensorForm`): `TensorLiteral` the tensor type and its dimensions, its values in row order the parts (ASSUMPTIONS A106, 1.1.68.102); `TensorZeros` the tensor type and its element, its sizes the parts (A103, A104). A shape pattern is `PTensor` with the tensor type, its element and a pattern for each size (A103). A value at a width (`e as U8`) is `NWidth`, the value and the type (ASSUMPTIONS A111, 1.1.68.128). `NFn` keeps the place each local was bound at, by its number (`nfn_places`, 1.1.68.106).

| Function | Line | What it does | Notes |
|---|---|---|---|
| `n kids` | 112 | The direct children of a node in the order they are evaluated: a match its values, then each condition and result; the `||` lines, then the result; patterns are not children. |  |
| `n arm kids` | 143 | The condition of each arm when it has one, then its result. |  |
| `n axis kids` | 149 | The values of the axes of a tensor read or written, in order: one for `AxisAt`, the two ends of a range for a kept axis that has one, none for any other. | ASSUMPTIONS A100 |
| `n bind values` | 156 | The values of the `||` lines. |  |
| `n field kids` | 160 | The values of the fields. |  |
| `n named` | 167 | The symbols a body names, by a call or as a value, in the order of the walk in depth that takes the children in the order they are evaluated; a name shared by several declarations names each. The calls of a function are those of its body (04, what the tools read). |  |
| `n naming` | 173 | The symbols a node and the nodes under it name, put in front of those met before (A3): the callee of a call, then its operands. Why not a list of the nodes left with the children put in front of it: each such join copies the nodes left, a square in the nodes of a wide or deep body (FINDINGS E475). |  |
| `callee syms` | 178 | The symbols of a callee, onto a list. | 1.1.68.155 |
| `n handed` | 281 | A node and the nodes under it in the order of the walk in depth, each with what it was handed, put in front of those met before (A3). Why not a list of the work left with the children put in front of it: each such join copied the work left, a square in the nodes of a wide or deep tree (a list of 4 000, 8 000 and 16 000 pairs: 33, 109 and 508 ms for `n hand down` alone, 12 and 55 ms against 103 and 3 793 ms for a nest 8 000 and 50 000 deep; FINDINGS E475). The recursion goes as deep as the tree: a nest a million deep is walked in under a second. |  |
| `n map kids` | 182 | The node with each child replaced by what the function gives of it; the number and the place kept. |  |
| `n map kind` | 185 | The same, on the kind. |  |
| `n map axis` | 215 | An axis with its values given to a function: the index, or the ends of a range; a letter as it is. | ASSUMPTIONS A100 |
| `n map all` | 221 | The function on each node of a list. |  |
| `n map arms` | 225 | The function on the condition and the result of each arm. |  |
| `n map binds` | 230 | The function on the value of each `||` line. |  |
| `n map fields` | 234 | The function on the value of each field. |  |
| `function of clauses` | 293 | A function (04 stage 4; 10 §4): its parameters, and the arms of its clauses matched against them, its locals still known by their places. | The builder of 10 §3; it decides nothing. |
| `number locals` | 305 | The locals of a function given dense numbers in the order the walk meets them, the parameters first, with their count and the place each number was bound at (`nfn_places`); its nodes numbered 0 to m - 1 in the order of the walk (10 §6). Nothing else changes. | The numbers the verifier of N asks for: dense locals inside the count, dense node numbers.; 1.1.68.106: the place of each local kept, so that what speaks of a local names it from the source (adapter A2; the messages of stage 5); before, a local set with `mut` lost the place of its word |
| `number local` | 311 | The number of a local: the one it was given, or the next, with the place it had. | 1.1.68.106 |
| `number all locals` | 316 | The numbers of a list of locals, in order. |   |
| `number node` | 323 | A node: its number first, then its parts. |   |
| `number kind` | 329 | The parts of a node in the order they are evaluated: a value before the pattern that binds it, a match its values then its arms; each kind named. |   |
| `number nodes` | 424 | A list of nodes, in order. |   |
| `number axes` | 430 | The axes of a read or a write, their values numbered in order (an index, the two ends of a range); a letter as it is. | ASSUMPTIONS A100 |
| `number arms` | 445 | An arm: its patterns, its condition, its result. |   |
| `number cond` | 453 | The condition of an arm, when it has one. |   |
| `number binds` | 460 | A line of `||`: its value, then its pattern. |   |
| `number fields` | 467 | The values of the fields. |   |
| `number pats` | 473 | A list of patterns, in order. |   |
| `number pat` | 479 | A pattern: the locals it binds, its parts; each kind named. |   |

Tests: src/test/ridgun/test core.ridgun (kids checks), tests/runtime/run-core.sh.
