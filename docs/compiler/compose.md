# src/main/ridgun/lib/common/compose.ridgun: function reference

Source: `src/main/ridgun/lib/common/compose.ridgun` (module `compose`, 1.1.68.33, 08 step 1a, TASK-0178). It imports `common.diag`. The shapes of joining of 09 §5 at level 1: they know nothing of Ridgun, and the combiner of every stage is written with them. `form/compose.ridgun` of the design gives the same parts; the lexer of stage 1a (`lex.md`) is their first user.

## Why
09 §5: a combiner holds calls, lambdas that only hand arguments on, and constructors, and no test. `Out T` carries the diagnostics of a step to the next, so no function takes a result apart by hand and none can drop a diagnostic. `line`, `fold` and `beside` are the language itself (`->`, `fold`, `||`) and have no function here.

Tests: `src/test/ridgun/test common.ridgun` (TS-COMP-049, AC-13 to AC-16): each combiner on values written by hand, the order of the diagnostics, and `until stable` over 100 000 steps.

| Function | Line | What it does | Cost and notes |
|---|---|---|---|
| `Out` | 20 | A value and the diagnostics found while it was made, in their order. | The one carrier of diagnostics between steps (09 §5); no other function builds or opens one (K9). |
| `plain` | 23 | A value with no diagnostic. |  |
| `faults` | 27 | A value with the diagnostics found while it was made. |  |
| `gather` | 41 | A list of results as one: the values in order, the diagnostics in the order of the list. | One pass over the list. |
| `int range` | 50 | The whole numbers from `a` up to `b`, without `b`, after the numbers already in `acc` (given last first). | — |
| `list any` | 56 | Whether some item, or every item, of a list is one `f` says yes to. | — |
| `list every` | 62 | Whether every item of a list has a property. | — |
| `flat` | 69 | The lists of a list, one after another. |  |
| `put once` | 85 | The list with y at its end, when it does not hold y yet. | One for every stage: stage 6 (`marks`) and the lowering (`letters code`) use it. |
| `all given`, `both given` | 85 | Every value of a list of `Maybe`, when each is given; else none. | — |
| `maybe list` | 100 | The value a `Maybe` holds, as a list of none or one. | — |
| `with places` | 107 | The items of a list each with its place from 0, in one pass: a walk that needs the place of an item reads it here, and never asks a list for the item at a place (law 5: no value stands in for one the list does not have). | — |
| `places from` | 110 | The items of a list from a place, each with its place. | — |
| `place index` | 114 | The place of an item with its place. | — |
| `place item` | 117 | The item of an item with its place. | — |
| `zipped` | 128 | The items of two lists side by side, as many as the shorter has. | — |
| `zip step` | 131 | One more pair of items added. | — |
| `in braces` | 147 | A text between braces, a space inside each: the braces of a file another tool reads (LLVM IR), written by their codes since a text of the source holds none. | — |
