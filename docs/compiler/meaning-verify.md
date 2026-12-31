# src/main/ridgun/lib/front/meaning/verify.ridgun: function reference

Written with the source of ridgunc 1.1.68.60 on 2026-12-14 (08 step 2a, TASK-0186).

The verifier of N (04, end of stage 4): every local bound before each use on every path, bound once in its function and inside its count; every symbol of a call, a reference, a record, a field or a pattern a row of the table; the numbers of the nodes 0 to n − 1, each once. N cannot hold a word or a row of S: its type has none. A fault is an internal error of `verify N` at the node it was found in.

| Function | Line | What it does | Notes |
|---|---|---|---|
| `VEnv` | 25 | What does not change in one function: the table, and the number of its locals. | |
| `Seen` | 29 | What the walk has seen: the locals bound where it stands, every local bound so far in the function, by its number and newest first, the numbers of the nodes, how many nodes, the greatest number, the faults. | |
| `verify n` | 39 | The faults of a function, in the order the walk meets them. | One walk; the sets are level trees: n log n. |
| `beside faults` | 47 | What is kept of a function by number and not in its tree: a place for each of its locals and no other, and, of the values a pipe gives, nodes it has. | |
| `stem names` | 59 | The local of a word with letters and those what is kept of it names. | |
| `stem locals` | 63 | The locals a question asks of and those it answers with. | |
| `unplaced` | 54 | — | |
| `dense ids` | 47 | A fault when the greatest node number is not below the count of nodes (each number given once, checked node by node). |  |
| `seen fault` | 52 | One more fault, at a place. |  |
| `seen binding` | 56 | A local bound where the walk stands and in the function: inside the count, once. |  |
| `placed local` | 61 | A fault for a local outside the count of the function. |  |
| `bound once` | 66 | A fault for a local bound a second time in the function. |  |
| `bind params` | 71 | The parameters bound. |  |
| `use local` | 75 | A fault for a local used where no binding of it reaches. |  |
| `use sym` | 80 | A fault for a symbol with no row. |  |
| `use syms` | 85 | The same for each symbol a name shares. |  |
| `use callee` | 89 | The symbols of a callee. |  |
| `use field` | 93 | The symbols of a field. |  |
| `count node` | 98 | A node counted: its number given once, the greatest kept. |  |
| `numbered` | 103 | A fault for a number below 0 or given twice. |  |
| `leave` | 111 | The walk after a part of the body goes on with the locals it had before it: what a part binds reaches that part only. |  |
| `check node` | 114 | One node: counted, then its kind. |  |
| `check kind` | 118 | Each kind of N: what it uses, what it binds and for which part. | Names every kind. |
| `meanings checked` | 150 | The two meanings of a name are two readings of one place of the source (ASSUMPTIONS A158), and stage 5 keeps one: each is checked from where the walk stands, so a local both bind is bound once, and the walk goes on with the locals either binds. |  |
| `check nodes` | 157 | Each node of a list, in order. |  |
| `check arms` | 162 | Each arm binds its patterns for its condition and its result only. |  |
| `bind ways` | 168 | The ways to take an arm: one or more, the first binds the locals of the arm, and each other binds the same; none is compared when one is in error, for what it binds was said not to be known. | 1.1.68.169 |
| `bound alike` | 176 | A way after the first, checked from where the arm stands: what it binds is what the first bound. | 1.1.68.169 |
| `newly bound` | 184 | The locals bound since a point of the walk, in the order of their numbers. | 1.1.68.169 |
| `pats place` | 187 | — | 1.1.68.169 |
| `check cond` | 191 | The condition of an arm, when it has one. |  |
| `bind par pats` | 197 | The patterns of every `||` line bound: the lines are joined by their data, not their order. |  |
| `check bind values` | 201 | The value of each `||` line, with the locals of every line. |  |
| `check fields` | 205 | Each field: its symbols, then its value. |  |
| `bind pats` | 209 | Each pattern bound, in order. |  |
| `bind pat` | 213 | One pattern: its locals bound, the symbol of a constructor checked. | Names every kind of pattern. |

Tests: src/test/ridgun/test core.ridgun (verify checks, a–l), tests/runtime/run-core.sh (a chain of n lets: no fault, linear).
