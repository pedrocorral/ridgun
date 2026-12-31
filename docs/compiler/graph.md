# src/main/ridgun/lib/common/graph.ridgun: function reference

Source: `src/main/ridgun/lib/common/graph.ridgun` (module `graph`, 1.1.68.24, 08 step 0.4). It imports `common.map` and `common.extremes`. In 1.1.68.24 only the unit tests use it. 09 §2 names its users, each from its own step: the marks (12), the parameter modes and the order of inlining (13), the lines of a `Par` (12).

## Why
09 §2: one function for the components of a graph, so each pass that needs them does not write its own. Tarjan's algorithm: each node is visited once and each edge followed once.

The order it gives: a component comes after every component it reaches (the callees first). A pass that needs what a node reaches settles the components in that order.

What the walk knows of a node is `Visit = Open Int | Done`: a node not in the map is not visited yet, which is a case of the walk, not a missing value. The number and the lowest number of the node being visited are arguments, and a visit gives back the lowest number it reached, so no read of the walk can miss. 

**Why the stack holds the number of each node, and the walk gives no `Maybe`** (FINDINGS E803). A component is the nodes of the stack numbered
from its first one up. With the number beside the node, closing a component takes the top while its number is not below that one: there is
nothing to look for that might not be there, so `components` gives the components and no other answer. Up to 1.1.68.177 the stack was a map by
position, a search of it could miss, and `Nothing` said that the walk had broken its own rule. No program could reach that answer, yet
each place that asks had to write what to do with it: some said an internal error, and in the optimiser it left a pass undone and
said nothing. A type that cannot say it needs none of them. Not chosen: an internal error at each place, which keeps an answer no walk gives and the
code that carries it through three stages; the two walks of Kosaraju, which need the graph turned round.

The stack and the components found were maps because a list in the record was copied whole at each change of the record, and a cycle of 20 000
nodes ran out of 4 GB (2026-12-13). A list in a record of one holder now grows and shrinks where it lies (FR-COMP-047 points 2 and 3), so they
are lists. `closed from` takes the record apart by its pattern, so each part has one holder there. The time and the memory of a cycle of n nodes are held by
`tests/runtime/run-common.sh`.

| Function | What it does | Cost and notes |
|---|---|---|
| `edges read` | 32 | The edges of a graph of the nodes 0 to n - 1: by node, the nodes it leads to, each read once by `leads`. A node with no row leads to none. The walks read them as a table, so each is written once for every graph. |
| `edges turned` | 36 | The same edges the other way: by node, those that lead to it. | — |
| `marked part` | 71 | A component that rests on itself is settled; the node of any other is marked. | — |
| `cycle settled` | 75 | — | — |
| `settle all` | 82 | The same table of nodes that are all due at first, in the order given, where `readers` says who reads what a node sets. For facts that many nodes set and read: the readers are told by the fact, so no edge is written for each two of its nodes, and a fact that grew costs its readers. | — |
| `Due` | 86 | The nodes still to be marked: those of this turn, those of the next (the last one put first), and which these are, so that none is there twice. | — |
| `due settled` | 88 | — | — |
| `due put` | 97 | — | — |
| `readers among` | 103 | The nodes of a component that rest on each of them. | — |
| `in cycle` | 110 | Whether a component goes back to where it began: one of several nodes, or a node that leads to itself. | — |
| `closed from` | 146 | The nodes of the stack numbered from i up are a component. |
| `numbered from` | 152 | The nodes at the top of the stack that are numbered from i up, the top first, and the stack below them. |
| `Visit` | What the walk knows of a node it has met. A node not in the map is not visited yet: that is a case of the walk, not a missing value. `Open i`: visited with the number i, and on the stack. `Done`: its component is closed. No read of the walk can miss: the number and the lowest number of the node being visited are arguments, and a visit gives back the lowest number it reached. | one for each node met |
| `GraphWalk` | The state of the walk (a record, 03): the number the next node visited gets; what the walk knows of each node met; the nodes met whose component is not closed, each with its number, the last met first; the components found, the last closed first. | one for a walk |
| `components among` | The components of the part of a graph that lies among some nodes, in the same order; edges to other nodes are not followed. `key` tells the nodes apart. | n + e steps of those nodes, each a search of a map, however large the graph. |
| `components` | The components of the graph of the nodes 0 to n - 1, whose edges from a node are given by a function. The walk cannot fail. In each component the nodes go from the top of the stack down to the node that closed it. | n + e steps, each a search of a map: (n + e) log n. |
| `settle over` | The least table over the components of a graph (09 §2): the components in the order `components` gives them, callees first; in each, `mark` is given every node until `by` says the table did not grow over the nodes of the component. It ends when `mark` only grows the table and `by` counts what is set for the nodes it is given: the marks of the checks (12), the modes of the parameters (13). `by` reads the nodes of one component only, so the whole costs the size of the graph and not its square. | — |
| `settled part` | One part marked until its measure does not change. | — |
| `visit from` | Starts a walk at each node not yet visited, in the order of the numbers. | |
| `strong from` | Visits a node: gives it the next number and `Open`, puts it on the stack, follows its edges, closes its component when its lowest number is its own; gives the lowest number. | |
| `follow edges` | For each edge: a node not visited is visited and gives its lowest number; an `Open` node gives its number; a `Done` node gives nothing. | |

## What a graph reaches (15 §3), 1.1.68.61
`closure from` gives everything reached from some roots, each node once, in the order nodes are first reached. A node is known by a key; its value is made once, given its number in that order, and the nodes it leads to are read from its value, so what is found while a node is made (the imports a file writes) is made once (ASSUMPTIONS A43). Its users: the graph of files (04 stage 3a, `files`); the closure of `export` (08 step 2d).

| Function | Line | What it does | Notes |
|---|---|---|---|
| `closure from` | 166 | The values of the nodes reached from the roots, in the order first reached. | Each node made once, each edge followed once; the keys seen are a level tree: (nodes + edges) × log nodes. |
| `closure beyond` | 170 | The same walk past nodes made before: their keys are seen, and the numbers go on (the graph of files, once the packages answer what the project does not have). | 1.1.68.62 |
| `NodesMet` | 174 | What a walk has reached: the keys of the nodes, and how many it numbered. | — |
| `node first met` | 177 | One node: nothing when it was reached before; else its value, the nodes it leads to, and itself among those reached. | — |
| `value met` | 183 | A node made: its value, those it leads to, and the walk with it. | — |
| `node met` | 187 | One key more reached. | — |
| `Learnt` | 191 | What a walk made, and what it knows after it. | 1.1.68.172 |
| `closure learning` | 194 | The same walk, each node made with what the walk learnt from those before it, and what is said of it said of the whole. | 1.1.68.172 |
| `closure learnt` | 200 | The same of a walk that starts with nothing met. | — |
| `learnt one` | 204 | One node of a walk that learns; nothing when it was reached before. | — |
| `learnt on` | 210 | A node made, with what the walk knows now. | — |
| `all learnt` | 214 | What the walk made and what it knows after the last. | — |

Tests: src/test/ridgun/test files.ridgun (through `load sources`), tests/runtime/run-files.sh (a chain of n files, linear).
