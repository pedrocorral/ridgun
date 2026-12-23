# src/main/ridgun/lib/front/meaning/verify.ridgun: function reference

Written with the source of ridgunc 1.1.68.60 on 2026-12-14 (08 step 2a, TASK-0186).

The verifier of N (04, end of stage 4): every local bound before each use on every path, bound once in its function and inside its count; every symbol of a call, a reference, a record, a field or a pattern a row of the table; the numbers of the nodes 0 to n − 1, each once. N cannot hold a word or a row of S: its type has none. A fault is an internal error of `verify N` at the node it was found in.

| Function | Line | What it does | Notes |
|---|---|---|---|
| `verify n` | 31 | The faults of a function, in the order the walk meets them. | One walk; the sets are level trees: n log n. |
| `dense ids` | 39 | A fault when the greatest node number is not below the count of nodes (each number given once, checked node by node). |  |
| `seen fault` | 44 | One more fault, at a place. |  |
| `seen binding` | 48 | A local bound where the walk stands and in the function: inside the count, once. |  |
| `placed local` | 53 | A fault for a local outside the count of the function. |  |
| `bound once` | 58 | A fault for a local bound a second time in the function. |  |
| `bind params` | 63 | The parameters bound. |  |
| `use local` | 67 | A fault for a local used where no binding of it reaches. |  |
| `use sym` | 72 | A fault for a symbol with no row. |  |
| `use syms` | 77 | The same for each symbol a name shares. |  |
| `use callee` | 81 | The symbols of a callee. |  |
| `use field` | 85 | The symbols of a field. |  |
| `count node` | 90 | A node counted: its number given once, the greatest kept. |  |
| `numbered` | 95 | A fault for a number below 0 or given twice. |  |
| `larger of` | 101 | The larger of two numbers. |  |
| `leave` | 108 | The walk after a part of the body goes on with the locals it had before it: what a part binds reaches that part only. |  |
| `check node` | 111 | One node: counted, then its kind. |  |
| `check kind` | 114 | Each kind of N: what it uses, what it binds and for which part. | Names every kind. |
| `meanings checked` | 147 | The two meanings of a name are two readings of one place of the source (ASSUMPTIONS A158), and stage 5 keeps one: each is checked from where the walk stands, so a local both bind is bound once, and the walk goes on with the locals either binds. |  |
| `check nodes` | 154 | Each node of a list, in order. |  |
| `check arms` | 159 | Each arm binds its patterns for its condition and its result only. |  |
| `bind ways` | 165 | The ways to take an arm: one or more, the first binds the locals of the arm, and each other binds the same; none is compared when one is in error, for what it binds was said not to be known. | 1.1.68.169 |
| `bound alike` | 173 | A way after the first, checked from where the arm stands: what it binds is what the first bound. | 1.1.68.169 |
| `newly bound` | 181 | The locals bound since a point of the walk, in the order of their numbers. | 1.1.68.169 |
| `pats place` | 184 | — | 1.1.68.169 |
| `no place` | 188 | — | 1.1.68.169 |
| `check cond` | 191 | The condition of an arm, when it has one. |  |
| `bind par pats` | 197 | The patterns of every `||` line bound: the lines are joined by their data, not their order. |  |
| `check bind values` | 201 | The value of each `||` line, with the locals of every line. |  |
| `check fields` | 205 | Each field: its symbols, then its value. |  |
| `bind pats` | 209 | Each pattern bound, in order. |  |
| `bind pat` | 213 | One pattern: its locals bound, the symbol of a constructor checked. | Names every kind of pattern. |

Tests: src/test/ridgun/test core.ridgun (verify checks, a–l), tests/runtime/run-core.sh (a chain of n lets: no fault, linear).
