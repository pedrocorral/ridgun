# src/main/ridgun/lib/front/meaning/verify.ridgun: function reference

Written with the source of ridgunc 1.1.68.60 on 2026-12-14 (08 step 2a, TASK-0186).

The verifier of N (04, end of stage 4): every local bound before each use on every path, bound once in its function and inside its count; every symbol of a call, a reference, a record, a field or a pattern a row of the table; the numbers of the nodes 0 to n − 1, each once. N cannot hold a word or a row of S: its type has none. A fault is an internal error of `verify N` at the node it was found in.

| Function | Line | What it does | Notes |
|---|---|---|---|
| `verify n` | 30 | The faults of a function, in the order the walk meets them. | One walk; the sets are level trees: n log n. |
| `dense ids` | 38 | A fault when the greatest node number is not below the count of nodes (each number given once, checked node by node). |  |
| `seen fault` | 43 | One more fault, at a place. |  |
| `seen binding` | 47 | A local bound where the walk stands and in the function: inside the count, once. |  |
| `placed local` | 52 | A fault for a local outside the count of the function. |  |
| `bound once` | 57 | A fault for a local bound a second time in the function. |  |
| `bind params` | 62 | The parameters bound. |  |
| `use local` | 66 | A fault for a local used where no binding of it reaches. |  |
| `use sym` | 71 | A fault for a symbol with no row. |  |
| `use syms` | 76 | The same for each symbol a name shares. |  |
| `use callee` | 80 | The symbols of a callee. |  |
| `use field` | 84 | The symbols of a field. |  |
| `count node` | 89 | A node counted: its number given once, the greatest kept. |  |
| `numbered` | 94 | A fault for a number below 0 or given twice. |  |
| `larger of` | 100 | The larger of two numbers. |  |
| `leave` | 107 | The walk after a part of the body goes on with the locals it had before it: what a part binds reaches that part only. |  |
| `check node` | 110 | One node: counted, then its kind. |  |
| `check kind` | 113 | Each kind of N: what it uses, what it binds and for which part. | Names every kind. |
| `meanings checked` | 145 | The two meanings of a name are two readings of one place of the source (ASSUMPTIONS A158), and stage 5 keeps one: each is checked from where the walk stands, so a local both bind is bound once, and the walk goes on with the locals either binds. |  |
| `binder kept` | 151 | — |  |
| `check nodes` | 154 | Each node of a list, in order. |  |
| `check arms` | 159 | Each arm binds its patterns for its condition and its result only. |  |
| `check cond` | 163 | The condition of an arm, when it has one. |  |
| `bind par pats` | 169 | The patterns of every `||` line bound: the lines are joined by their data, not their order. |  |
| `check bind values` | 173 | The value of each `||` line, with the locals of every line. |  |
| `check fields` | 177 | Each field: its symbols, then its value. |  |
| `bind pats` | 181 | Each pattern bound, in order. |  |
| `bind pat` | 185 | One pattern: its locals bound, the symbol of a constructor checked. | Names every kind of pattern. |

Tests: src/test/ridgun/test core.ridgun (verify checks, a–l), tests/runtime/run-core.sh (a chain of n lets: no fault, linear).
