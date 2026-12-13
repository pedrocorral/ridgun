# src/main/ridgun/lib/common/graph.ridgun: function reference

Source: `src/main/ridgun/lib/common/graph.ridgun` (module `graph`, 1.1.68.24, 08 step 0.4). It imports `common.map`. In 1.1.68.24 only the unit tests use it. 09 §2 names its users, each from its own step: the marks (12), the parameter modes and the order of inlining (13), the lines of a `Par` (12).

## Why
09 §2: one function for the components of a graph, so each pass that needs them does not write its own. Tarjan's algorithm: each node is visited once and each edge followed once.

The order it gives: a component comes after every component it reaches (the callees first). A pass that needs what a node reaches settles the components in that order.

The state of the walk is the record `GraphWalk`. The stack and the components found are `KeyMap Int` by position, not lists. The first version kept the stack as a list in the state; the state is passed through the frames of the walk, and a list held that way was copied whole at each push: a cycle of 20 000 nodes ran out of 4 GB (2026-12-13). With maps, a cycle of 80 000 nodes takes 1.8 s and 2.1 times the memory of 40 000 (`tests/runtime/run-common.sh`).

| Function | What it does | Cost and notes |
|---|---|---|
| `components` | The components of the graph of the nodes 0 to n - 1, whose edges from a node are given by a function. In each component the nodes go from the top of the stack down to the node that closed it. | n + e steps, each a search of a map: (n + e) log n. |
| `in order` | The components found, in the order they were closed. | |
| `visit from` | Starts a walk at each node not yet visited, in the order of the numbers. | |
| `strong from` | Visits a node: gives it the next number, puts it on the stack, follows its edges, closes its component when it is the first node of it. | |
| `follow edges` | For each edge: a node not visited is visited and lowers the number of this node to its own; a node on the stack lowers it to its number. | |
| `lower low` | Sets the lowest number of a node to a lower one. | |
| `close at` | When the lowest number of a node is its own: the nodes of the stack down to it are a component. | |
| `stack part` | The nodes at the positions from the top down to a position. | |
| `off stack` | Marks the nodes of a component as no longer on the stack. | |
