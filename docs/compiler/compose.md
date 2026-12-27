# src/main/ridgun/lib/common/compose.ridgun: function reference

Source: `src/main/ridgun/lib/common/compose.ridgun` (module `compose`, 1.1.68.33, 08 step 1a, TASK-0178). It imports `common.diag`. The shapes of joining of 09 §5 at level 1: they know nothing of Ridgun, and the combiner of every stage is written with them. `form/compose.ridgun` of the design gives the same parts; the lexer of stage 1a (`lex.md`) is their first user.

## Why
09 §5: a combiner holds calls, lambdas that only hand arguments on, and constructors, and no test. `Out S T` carries what a step says to the next, so no function takes a result apart by hand and none can drop what was said. `line`, `fold` and `beside` are the language itself (`->`, `fold`, `||`) and have no function here. The walk family (`fold tree`, `gathered`, `hand down`) is the one walk of every tree of the compiler: each tree gives its `kids` (with what a node hands each part, for `hand down`) and what a node gives (`pick`), so no stage writes a walk of its own and none joins the list of a part to the list gathered (FINDINGS E498). A walk that goes into some nodes only says so in its `kids`; a rewrite of a tree (`once in` of layout, `self moves dropped`) gives the tree again and is no gathering, so it is not written with it.

Tests: `src/test/ridgun/test common.ridgun` (TS-COMP-049, AC-13 to AC-16): each combiner on values written by hand, the order of the diagnostics, and `until stable` over 100 000 steps.

| Function | Line | What it does | Cost and notes |
|---|---|---|---|
| `Out` | 22 | A value and what was said of it while it was made, in the order it was found: `Out S T`, `S` what is said. | The one carrier of what is said between steps (09 §5); no other function builds or opens one (K9). The stages say `Diag`, the reader of names `Saying` (1.1.68.180, E850): one type and one family of joins for both. |
| `plain` | 25 | A value with no diagnostic. |  |
| `faults` | 29 | A value with what was said of it while it was made. |  |
| `then` | 33 | The value of `x` given to `f`; what `x` says, then what `f` does. | |
| `retold` | 43 | The same value, with each thing said of it told in the words of `f`: as many, in the same order. | |
| `(Out` | 48 | The value of `x` given to `f`; the diagnostics of `x`, then those of `f`. | |
| `told next` | 52 | One step of `told along`: the state handed on, and what this item gave. | 1.1.68.165 |
| `parted` | 58 | The value and what was said of it, apart: the one function that opens an outcome. Who may call it is written in 09 §7. | 1.1.68.165 |
| `silent` | 62 | Whether nothing was said of it. | 1.1.68.165 |
| `(Out` | 48 | The value of `x` given to `f`; the diagnostics of `x`, then those of `f`. | |
| `gather` | 66 | A list of results as one: the values in order, the diagnostics in the order of the list. | One pass over the list. |
| `each` | 70 | One function on every item; the items do not depend on each other. | |
| `[A] each` | 70 | One function on every item; the items do not depend on each other. | |
| `int range` | 75 | The whole numbers from `a` up to `b`, without `b`, after the numbers already in `acc` (given last first). | — |
| `list any` | 81 | Whether some item, or every item, of a list is one `f` says yes to. | — |
| `list every` | 87 | Whether every item of a list has a property. | — |
| `flat` | 94 | The lists of a list, one after another. |  |
| `spent each` | 100 | What `f` makes of each item, the list giving each item up before the next is asked: what the items hold alone is let go as what is made of them grows, so the two are never whole at one time. `map` reads its list, which stays whole to the end; this takes it. | 1.1.68.165 |
| `each spent` | 104 | The items left, after those made, the last first. | 1.1.68.178 |
| `A until stable` | 113 | `step` repeated from `x` until the measure `size` of the result does not change. The measure grows by each step that does work (a place in the bytes, a number of rows), so the repetition ends after at most as many steps as the measure can grow. The measure is taken before the step, so the step is the last use of `x` and may change it in place: a state kept alive across the step is copied by it, and a loop of n steps would copy n times. | |
| `put once` | 121 | The list with y at its end, when it does not hold y yet. | One for every stage: stage 6 (`marks`) and the lowering (`letters code`) use it. |
| `all given`, `both given` | 85 | Every value of a list of `Maybe`, when each is given; else none. | — |
| `maybe list` | 136 | The value a `Maybe` holds, as a list of none or one. | — |
| `list at` | 142 | The item of a list at a place counted from 0, when the list has one there: a reader that may ask past the end says what it does then (law 5: no value stands in for one that is not there). | 1.1.68.165 |
| `last among` | 150 | The last of an item and those after it: there is always one. | 1.1.68.174 |
| `last apart` | 156 | The items before the last, and the last, when the list has one. | 1.1.68.174 |
| `list holds at` | 164 | Whether a list has an item at a place and it is as `f` asks. | 1.1.68.165 |
| `with places` | 172 | The items of a list each with its place from 0, in one pass: a walk that needs the place of an item reads it here, and never asks a list for the item at a place (law 5: no value stands in for one the list does not have). | — |
| `places from` | 175 | The items of a list from a place, each with its place. | — |
| `place index` | 179 | The place of an item with its place. | — |
| `place item` | 182 | The item of an item with its place. | — |
| `fold tree` | 193 | A state through every node of a tree, the node before the nodes under it, those in the order `kids` gives them. | Each node once; as deep as the tree. |
| `gathered` | 198 | What `pick` gives of every node of the trees of a list, in the order of the walk: put in front of what was gathered (A3), each list of `pick` reversed, and the whole reversed once. | Each node once and each item twice: linear in the nodes and the items. Why not the list of each part joined to the list gathered (the shape it replaced, 51 places of `acc :: (` at cb3b28f2): such a join copies what the part gathered once for each node above it, a square in a deep tree (FINDINGS E475, E476, E498). Why not a work list with the parts put in front: each such join copies the work left, the same square in a wide tree. |
| `hand down` | 203 | The same, each node with the value its parent handed it: `kids` gives the nodes under a node, each with the value it hands that node (`hand down` of 09 §2). | As `gathered`: the values handed are made once for each node. |
| `first of pair` | 207 | The two items of a pair. | |
| `second of pair` | 210 | The second of a pair. | |
| `zipped` | 214 | The items of two lists side by side, as many as the shorter has. | — |
| `zipped onto` | 217 | One more pair of items put in front; the list is turned once at the end. | — |
| `padded zip` | 223 | Every item of the first list with the item of the second at its place, or the one given where the second is shorter. Linear. | |
| `padded onto` | 226 | The loop of `padded zip`, in front. | |
| `in braces` | 233 | A text between braces, a space inside each: the braces of a file another tool reads (LLVM IR), written by their codes since a text of the source holds none. | — |

## A place a list may not have is asked with `list at` (1.1.68.174)
`list nth or xs k v` and `list last or xs v` take a value to give where the list has no such place. In the compiler that value was made up in some fifty reads, as `key map get` had been in tables (map.md): the home of a slot with none was the word of the frame of its number, which is the word of another slot; the type of an operand a map does not have was the error type; the register past the last was `r?`. None of the fifty is left, and a ratchet counts them (tests/runtime/run-ratchets.sh, its line is 0). Each went by its data:
  - a list that has a last item by how it is made is given as its first item and those after it, and `last among` has always one to give; a list that may be empty gives `last apart`, the items before the last and the last, or `Nothing`.
  - a fact read by the number of an operand is read once, where the operands are, and held with what it is of: a map holds the place of its collection, the type of its function and that of its first value (`MapForm`, `MapMakes`), and a call that lacks one of them is no map but a choice of its declarations; the collection of a map of a tensor is in `MapOver`; the index of a level of a nest is beside its number.
  - a list walked with a number is walked by its items: the lanes of a piece of a vector, the pieces two by two, the axes a map goes along.
  - where a place that is not there has a meaning, one function says it: the size of an axis the type does not write is one the run knows (`dim at`), an argument the type of an agent leaves out is `TLeftOut`.
  - a slot with no home lies nowhere: `home at` gives `Nothing`, what an instruction would need of it is the instruction `NoHome`, which has no bytes, and the assembler refuses the function with the number of the slot, as it does for a label never placed. The verifier of the homes says it too.
Not chosen: `list at` with the same made-up value in its second arm, which is the same fault in more lines; a stop of the compiler inside the read, which has no function and no place to name.
