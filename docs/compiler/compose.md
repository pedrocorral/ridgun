# src/main/ridgun/lib/common/compose.ridgun: function reference

Source: `src/main/ridgun/lib/common/compose.ridgun` (module `compose`, 1.1.68.33, 08 step 1a, TASK-0178). It imports `common.diag`. The shapes of joining of 09 §5 at level 1: they know nothing of Ridgun, and the combiner of every stage is written with them. `form/compose.ridgun` of the design gives the same parts; the lexer of stage 1a (`lex.md`) is their first user.

## Why
09 §5: a combiner holds calls, lambdas that only hand arguments on, and constructors, and no test. `Out T` carries the diagnostics of a step to the next, so no function takes a result apart by hand and none can drop a diagnostic. `line`, `fold` and `beside` are the language itself (`->`, `fold`, `||`) and have no function here. The walk family (`fold tree`, `gathered`, `hand down`) is the one walk of every tree of the compiler: each tree gives its `kids` (with what a node hands each part, for `hand down`) and what a node gives (`pick`), so no stage writes a walk of its own and none joins the list of a part to the list gathered (FINDINGS E498). A walk that goes into some nodes only says so in its `kids`; a rewrite of a tree (`once in` of layout, `self moves dropped`) gives the tree again and is no gathering, so it is not written with it.

Tests: `src/test/ridgun/test common.ridgun` (TS-COMP-049, AC-13 to AC-16): each combiner on values written by hand, the order of the diagnostics, and `until stable` over 100 000 steps.

| Function | Line | What it does | Cost and notes |
|---|---|---|---|
| `Out` | 23 | A value and the diagnostics found while it was made, in their order. | The one carrier of diagnostics between steps (09 §5); no other function builds or opens one (K9). |
| `plain` | 26 | A value with no diagnostic. |  |
| `faults` | 30 | A value with the diagnostics found while it was made. |  |
| `gather` | 44 | A list of results as one: the values in order, the diagnostics in the order of the list. | One pass over the list. |
| `int range` | 53 | The whole numbers from `a` up to `b`, without `b`, after the numbers already in `acc` (given last first). | — |
| `list any` | 59 | Whether some item, or every item, of a list is one `f` says yes to. | — |
| `list every` | 65 | Whether every item of a list has a property. | — |
| `flat` | 72 | The lists of a list, one after another. |  |
| `put once` | 88 | The list with y at its end, when it does not hold y yet. | One for every stage: stage 6 (`marks`) and the lowering (`letters code`) use it. |
| `all given`, `both given` | 85 | Every value of a list of `Maybe`, when each is given; else none. | — |
| `maybe list` | 103 | The value a `Maybe` holds, as a list of none or one. | — |
| `list at` | 109 | The item of a list at a place counted from 0, when the list has one there: a reader that may ask past the end says what it does then (law 5: no value stands in for one that is not there). | 1.1.68.165 |
| `list holds at` | 117 | Whether a list has an item at a place and it is as `f` asks. | 1.1.68.165 |
| `with places` | 125 | The items of a list each with its place from 0, in one pass: a walk that needs the place of an item reads it here, and never asks a list for the item at a place (law 5: no value stands in for one the list does not have). | — |
| `places from` | 128 | The items of a list from a place, each with its place. | — |
| `place index` | 132 | The place of an item with its place. | — |
| `place item` | 135 | The item of an item with its place. | — |
| `fold tree` | 146 | A state through every node of a tree, the node before the nodes under it, those in the order `kids` gives them. | Each node once; as deep as the tree. |
| `gathered` | 151 | What `pick` gives of every node of the trees of a list, in the order of the walk: put in front of what was gathered (A3), each list of `pick` reversed, and the whole reversed once. | Each node once and each item twice: linear in the nodes and the items. Why not the list of each part joined to the list gathered (the shape it replaced, 51 places of `acc :: (` at cb3b28f2): such a join copies what the part gathered once for each node above it, a square in a deep tree (FINDINGS E475, E476, E498). Why not a work list with the parts put in front: each such join copies the work left, the same square in a wide tree. |
| `hand down` | 156 | The same, each node with the value its parent handed it: `kids` gives the nodes under a node, each with the value it hands that node (`hand down` of 09 §2). | As `gathered`: the values handed are made once for each node. |
| `zipped` | 167 | The items of two lists side by side, as many as the shorter has. | — |
| `zipped onto` | 170 | One more pair of items put in front; the list is turned once at the end. | — |
| `in braces` | 186 | A text between braces, a space inside each: the braces of a file another tool reads (LLVM IR), written by their codes since a text of the source holds none. | — |
