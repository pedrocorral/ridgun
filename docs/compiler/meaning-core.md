# src/main/ridgun/lib/front/meaning/core.ridgun: function reference

Written with the source of ridgunc 1.1.68.60 on 2026-12-14 (08 step 2a, TASK-0186).

N, the core tree (03 §5): `NFn`, `NExpr`, `NKind`, the patterns, and the walk of N (03 §9): `n kids` and `n map kids`, the only functions that may end a match on `NKind` with a catch-all; they name every kind. The kinds have the prefix `N` and the patterns `P`, as S has `S` (ASSUMPTIONS A42). The builders of 04 come with the reader (08 step 2g).

| Function | Line | What it does | Notes |
|---|---|---|---|
| `scope kinds` | 56 | Every kind of scope, the list a quota reads its settings by. |  |
| `scope kind word` | 59 | The word that names a kind of scope in a quota (FR-COMP-007): its one spelling, read by the builders and by the dump. | One home for the words of the kinds (law 3). |
| `n kids` | 76 | The direct children of a node in the order they are evaluated: a match its values, then each condition and result; the `||` lines, then the result; patterns are not children. |  |
| `n arm kids` | 102 | The condition of each arm when it has one, then its result. |  |
| `n bind values` | 107 | The values of the `||` lines. |  |
| `n field kids` | 111 | The values of the fields. |  |
| `n map kids` | 115 | The node with each child replaced by what the function gives of it; the number and the place kept. |  |
| `n map kind` | 118 | The same, on the kind. |  |
| `n map all` | 143 | The function on each node of a list. |  |
| `n map arms` | 147 | The function on the condition and the result of each arm. |  |
| `n map binds` | 152 | The function on the value of each `||` line. |  |
| `n map fields` | 156 | The function on the value of each field. |  |

Tests: src/test/ridgun/test core.ridgun (kids checks), tests/runtime/run-core.sh.
