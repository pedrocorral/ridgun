# src/main/ridgun/lib/front/meaning/core.ridgun: function reference

Written with the source of ridgunc 1.1.68.60 on 2026-12-14 (08 step 2a, TASK-0186).

N, the core tree (03 §5): `NFn`, `NExpr`, `NKind`, the patterns, and the walk of N (03 §9): `n kids` and `n map kids`, the only functions that may end a match on `NKind` with a catch-all; they name every kind. The kinds have the prefix `N` and the patterns `P`, as S has `S` (ASSUMPTIONS A42). The builders of 04 come with the reader (08 step 2g). A tensor made in a body is `NTensor` with its form (`TensorForm`): `TensorLiteral` the tensor type and its dimensions, its values in row order the parts (ASSUMPTIONS A106, 1.1.68.102); `TensorZeros` the tensor type and its element, its sizes the parts (A103, A104). A shape pattern is `PTensor` with the tensor type, its element and a pattern for each size (A103).

| Function | Line | What it does | Notes |
|---|---|---|---|
| `scope kinds` | 72 | Every kind of scope, the list a quota reads its settings by. |  |
| `scope kind word` | 75 | The word that names a kind of scope in a quota (FR-COMP-007): its one spelling, read by the builders and by the dump. | One home for the words of the kinds (law 3). |
| `n kids` | 94 | The direct children of a node in the order they are evaluated: a match its values, then each condition and result; the `||` lines, then the result; patterns are not children. |  |
| `n arm kids` | 122 | The condition of each arm when it has one, then its result. |  |
| `n axis kids` | 128 | The values of the axes of a tensor read or written, in order: one for `AxisAt`, the two ends of a range for a kept axis that has one, none for any other. | ASSUMPTIONS A100 |
| `n bind values` | 134 | The values of the `||` lines. |  |
| `n field kids` | 138 | The values of the fields. |  |
| `n map kids` | 142 | The node with each child replaced by what the function gives of it; the number and the place kept. |  |
| `n map kind` | 145 | The same, on the kind. |  |
| `n map axis` | 172 | An axis with its values given to a function: the index, or the ends of a range; a letter as it is. | ASSUMPTIONS A100 |
| `n map all` | 177 | The function on each node of a list. |  |
| `n map arms` | 181 | The function on the condition and the result of each arm. |  |
| `n map binds` | 186 | The function on the value of each `||` line. |  |
| `n map fields` | 190 | The function on the value of each field. |  |
| `function of clauses` | 199 | A function (04 stage 4; 10 §4): its parameters, and the arms of its clauses matched against them, its locals still known by their places. | The builder of 10 §3; it decides nothing. |
| `number locals` | 211 | The locals of a function given dense numbers in the order the walk meets them, the parameters first, with their count; its nodes numbered 0 to m - 1 in the order of the walk (10 §6). Nothing else changes. | The numbers the verifier of N asks for: dense locals inside the count, dense node numbers. |
| `number local` | 217 | The number of a local: the one it was given, or the next. |   |
| `number all locals` | 222 | The numbers of a list of locals, in order. |   |
| `number node` | 229 | A node: its number first, then its parts. |   |
| `number kind` | 235 | The parts of a node in the order they are evaluated: a value before the pattern that binds it, a match its values then its arms; each kind named. |   |
| `number nodes` | 319 | A list of nodes, in order. |   |
| `number axes` | 325 | The axes of a read or a write, their values numbered in order (an index, the two ends of a range); a letter as it is. | ASSUMPTIONS A100 |
| `number arms` | 337 | An arm: its patterns, its condition, its result. |   |
| `number cond` | 345 | The condition of an arm, when it has one. |   |
| `number binds` | 352 | A line of `||`: its value, then its pattern. |   |
| `number fields` | 359 | The values of the fields. |   |
| `number pats` | 365 | A list of patterns, in order. |   |
| `number pat` | 371 | A pattern: the locals it binds, its parts; each kind named. |   |

Tests: src/test/ridgun/test core.ridgun (kids checks), tests/runtime/run-core.sh.
