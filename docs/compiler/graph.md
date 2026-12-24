# src/main/ridgun/lib/common/graph.ridgun: function reference

Source: `src/main/ridgun/lib/common/graph.ridgun` (module `graph`, 1.1.68.24, 08 step 0.4). It imports `common.map` and `common.extremes`. In 1.1.68.24 only the unit tests use it. 09 §2 names its users, each from its own step: the marks (12), the parameter modes and the order of inlining (13), the lines of a `Par` (12).

## Why
09 §2: one function for the components of a graph, so each pass that needs them does not write its own. Tarjan's algorithm: each node is visited once and each edge followed once.

The order it gives: a component comes after every component it reaches (the callees first). A pass that needs what a node reaches settles the components in that order.

What the walk knows of a node is `Visit = Open Int | Done`: a node not in the map is not visited yet, which is a case of the walk, not a missing value. The number and the lowest number of the node being visited are arguments, and a visit gives back the lowest number it reached, so no read of the walk can miss. The stack and the components found are `KeyMap Int` by position: a list kept in the record was copied whole at each change of the record, and a cycle of 20 000 nodes ran out of 4 GB (2026-12-13). With maps and one map of visits, a cycle of 80 000 nodes takes 838 ms and 2.1 times the memory of 40 000 (`tests/runtime/run-common.sh`, 1.1.68.25; 1.8 s with the four maps of numbers of 1.1.68.24).

`components` gives `Maybe [[Int]]`: `Nothing` only when a position the walk put on the stack is not found, which the walk's own rule makes impossible. The caller says it as an internal error of its stage at its span (01 rule 5); no component is guessed. Up to 1.1.68.24 the walk read missing numbers as 0, a valid node (see `map.md`, "A missing key is `Nothing`").

| Function | What it does | Cost and notes |
|---|---|---|
| `Visit` | What the walk knows of a node it has met. A node not in the map is not visited yet: that is a case of the walk, not a missing value. `Open i`: visited with the number i, and on the stack. `Done`: its component is closed. No read of the walk can miss: the number and the lowest number of the node being visited are arguments, and a visit gives back the lowest number it reached. | one for each node met |
| `GraphWalk` | The state of the walk (a record, 03). The stack and the components found are maps by position: a list kept in the record was copied whole at each change of the record, which made the walk take the square of the nodes in time and in memory. - tj_next:   the number the next node visited gets; - tj_visits: what the walk knows of each node met; - tj_stack:  the node at each position of the stack, from 0 at the bottom; - tj_depth:  the number of positions in use; - tj_found:  the components found, by the order they were closed; - tj_count:  how many were found; - tj_whole:  False once a position the walk put was not found: the walk broke its own rule. | one for a walk |
| `components among` | The components of the part of a graph that lies among some nodes, in the same order; edges to other nodes are not followed. `key` tells the nodes apart. | n + e steps of those nodes, each a search of a map, however large the graph. |
| `components` | The components of the graph of the nodes 0 to n - 1, whose edges from a node are given by a function; `Nothing` when the walk broke its own rule. In each component the nodes go from the top of the stack down to the node that closed it. | n + e steps, each a search of a map: (n + e) log n. |
| `settle over` | The least table over the components of a graph (09 §2): the components in the order `components` gives them, callees first; in each, `mark` is given every node until `by` says the table did not grow over the nodes of the component. It ends when `mark` only grows the table and `by` counts what is set for the nodes it is given: the marks of the checks (12), the modes of the parameters (13). `by` reads the nodes of one component only, so the whole costs the size of the graph and not its square. | — |
| `settled part` | One part marked until its measure does not change. | — |
| `whole or nothing` | The components when the walk kept its rule, else `Nothing`. | |
| `in order` | The components found, in the order they were closed; `Nothing` when a position is not there. | |
| `visit from` | Starts a walk at each node not yet visited, in the order of the numbers. | |
| `strong from` | Visits a node: gives it the next number and `Open`, puts it on the stack, follows its edges, closes its component when its lowest number is its own; gives the lowest number. | |
| `follow edges` | For each edge: a node not visited is visited and gives its lowest number; an `Open` node gives its number; a `Done` node gives nothing. | |
| `close from` | The nodes of the stack from a position up are a component: each becomes `Done`. | |
| `stack part` | The nodes at the positions from the top down to a position; `Nothing` when one is not there. | |
| `closed` | Marks the nodes of a component `Done`. | |

## What a graph reaches (15 §3), 1.1.68.61
`closure from` gives everything reached from some roots, each node once, in the order nodes are first reached. A node is known by a key; its value is made once, given its number in that order, and the nodes it leads to are read from its value, so what is found while a node is made (the imports a file writes) is made once (ASSUMPTIONS A43). Its users: the graph of files (04 stage 3a, `files`); the closure of `export` (08 step 2d).

| Function | Line | What it does | Notes |
|---|---|---|---|
| `closure from` | 140 | The values of the nodes reached from the roots, in the order first reached. | Each node made once, each edge followed once; the keys seen are a level tree: (nodes + edges) × log nodes. |
| `closure beyond` | 144 | The same walk past nodes made before: their keys are seen, and the numbers go on (the graph of files, once the packages answer what the project does not have). | 1.1.68.62 |
| `Learnt` | 148 | What a walk made, and what it knows after it. | 1.1.68.172 |
| `closure learning` | 151 | The same walk, each node made with what the walk learnt from those before it. | 1.1.68.172 |
| `reach from` | 156 | The walk: a node whose key is seen is passed over; else its value is made with the next number and the nodes it leads to go first. |  |

Tests: src/test/ridgun/test files.ridgun (through `load sources`), tests/runtime/run-files.sh (a chain of n files, linear).
