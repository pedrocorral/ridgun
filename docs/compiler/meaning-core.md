# src/main/ridgun/lib/front/meaning/core.ridgun: function reference

Written with the source of ridgunc 1.1.68.60 on 2026-12-14 (08 step 2a, TASK-0186).

N, the core tree (03 §5): `NFn`, `NExpr`, `NKind`, the patterns, and the walk of N (03 §9): `n kids` and `n map kids`, the only functions that may end a match on `NKind` with a catch-all; they name every kind. The kinds have the prefix `N` and the patterns `P`, as S has `S` (ASSUMPTIONS A42). The builders of 04 come with the reader (08 step 2g).

| Function | Line | What it does | Notes |
|---|---|---|---|
| `scope kinds` | 57 | Every kind of scope, the list a quota reads its settings by. |  |
| `scope kind word` | 60 | The word that names a kind of scope in a quota (FR-COMP-007): its one spelling, read by the builders and by the dump. | One home for the words of the kinds (law 3). |
| `n kids` | 77 | The direct children of a node in the order they are evaluated: a match its values, then each condition and result; the `||` lines, then the result; patterns are not children. |  |
| `n arm kids` | 103 | The condition of each arm when it has one, then its result. |  |
| `n bind values` | 108 | The values of the `||` lines. |  |
| `n field kids` | 112 | The values of the fields. |  |
| `n map kids` | 116 | The node with each child replaced by what the function gives of it; the number and the place kept. |  |
| `n map kind` | 119 | The same, on the kind. |  |
| `n map all` | 144 | The function on each node of a list. |  |
| `n map arms` | 148 | The function on the condition and the result of each arm. |  |
| `n map binds` | 153 | The function on the value of each `||` line. |  |
| `n map fields` | 157 | The function on the value of each field. |  |
| `function of clauses` | 166 | A function (04 stage 4; 10 §4): its parameters, and the arms of its clauses matched against them, its locals still known by their places. | The builder of 10 §3; it decides nothing. |
| `number locals` | 178 | The locals of a function given dense numbers in the order the walk meets them, the parameters first, with their count; its nodes numbered 0 to m - 1 in the order of the walk (10 §6). Nothing else changes. | The numbers the verifier of N asks for: dense locals inside the count, dense node numbers. |
| `number local` | 184 | The number of a local: the one it was given, or the next. |   |
| `number all locals` | 189 | The numbers of a list of locals, in order. |   |
| `number node` | 196 | A node: its number first, then its parts. |   |
| `number kind` | 202 | The parts of a node in the order they are evaluated: a value before the pattern that binds it, a match its values then its arms; each kind named. |   |
| `number nodes` | 277 | A list of nodes, in order. |   |
| `number arms` | 284 | An arm: its patterns, its condition, its result. |   |
| `number cond` | 292 | The condition of an arm, when it has one. |   |
| `number binds` | 299 | A line of `||`: its value, then its pattern. |   |
| `number fields` | 306 | The values of the fields. |   |
| `number pats` | 312 | A list of patterns, in order. |   |
| `number pat` | 318 | A pattern: the locals it binds, its parts; each kind named. |   |

Tests: src/test/ridgun/test core.ridgun (kids checks), tests/runtime/run-core.sh.
