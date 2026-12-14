# src/main/ridgun/lib/front/meaning/verify.ridgun: function reference

Written with the source of ridgunc 1.1.68.60 on 2026-12-14 (08 step 2a, TASK-0186).

The verifier of N (04, end of stage 4): every local bound before each use on every path, bound once in its function and inside its count; every symbol of a call, a reference, a record, a field or a pattern a row of the table; the numbers of the nodes 0 to n − 1, each once. N cannot hold a word or a row of S: its type has none. A fault is an internal error of `verify N` at the node it was found in.

| Function | Line | What it does | Notes |
|---|---|---|---|
| `verify n` | 29 | The faults of a function, in the order the walk meets them. | One walk; the sets are level trees: n log n. |
| `dense ids` | 37 | A fault when the greatest node number is not below the count of nodes (each number given once, checked node by node). |  |
| `seen fault` | 42 | One more fault, at a place. |  |
| `bind local` | 46 | A local bound where the walk stands and in the function: inside the count, once. |  |
| `placed local` | 51 | A fault for a local outside the count of the function. |  |
| `bound once` | 56 | A fault for a local bound a second time in the function. |  |
| `bind params` | 61 | The parameters bound. |  |
| `use local` | 65 | A fault for a local used where no binding of it reaches. |  |
| `use sym` | 70 | A fault for a symbol with no row. |  |
| `use syms` | 75 | The same for each symbol a name shares. |  |
| `use callee` | 79 | The symbols of a callee. |  |
| `use field` | 83 | The symbols of a field. |  |
| `count node` | 88 | A node counted: its number given once, the greatest kept. |  |
| `numbered` | 93 | A fault for a number below 0 or given twice. |  |
| `larger of` | 99 | The larger of two numbers. |  |
| `leave` | 106 | The walk after a part of the body goes on with the locals it had before it: what a part binds reaches that part only. |  |
| `check node` | 109 | One node: counted, then its kind. |  |
| `check kind` | 112 | Each kind of N: what it uses, what it binds and for which part. | Names every kind. |
| `check nodes` | 136 | Each node of a list, in order. |  |
| `check arms` | 141 | Each arm binds its patterns for its condition and its result only. |  |
| `check cond` | 145 | The condition of an arm, when it has one. |  |
| `bind par pats` | 151 | The patterns of every `||` line bound: the lines are joined by their data, not their order. |  |
| `check bind values` | 155 | The value of each `||` line, with the locals of every line. |  |
| `check fields` | 159 | Each field: its symbols, then its value. |  |
| `bind pats` | 163 | Each pattern bound, in order. |  |
| `bind pat` | 167 | One pattern: its locals bound, the symbol of a constructor checked. | Names every kind of pattern. |

Tests: src/test/ridgun/test core.ridgun (verify checks, a–l), tests/runtime/run-core.sh (a chain of n lets: no fault, linear).
