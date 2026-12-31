# src/main/ridgun/lib/common/compose.ridgun: function reference

Source: `src/main/ridgun/lib/common/compose.ridgun` (module `compose`, 1.1.68.33, 08 step 1a, TASK-0178). It imports `common.diag`. The shapes of joining of 09 §5 at level 1: they know nothing of Ridgun, and the combiner of every stage is written with them. `form/compose.ridgun` of the design gives the same parts; the lexer of stage 1a (`lex.md`) is their first user.

## Why
09 §5: a combiner holds calls, lambdas that only hand arguments on, and constructors, and no test. `Out S T` carries what a step says to the next, so no function takes a result apart by hand and none can drop what was said. `line`, `fold` and `beside` are the language itself (`->`, `fold`, `||`) and have no function here. The walk family (`fold tree`, `gathered`, `hand down`) is the one walk of every tree of the compiler: each tree gives its `kids` (with what a node hands each part, for `hand down`) and what a node gives (`pick`), so no stage writes a walk of its own and none joins the list of a part to the list gathered (FINDINGS E498). A walk that goes into some nodes only says so in its `kids`; a rewrite of a tree (`once in` of layout, `self moves dropped`) gives the tree again and is no gathering, so it is not written with it.

Tests: `src/test/ridgun/test common.ridgun` (TS-COMP-049, AC-13 to AC-16): each combiner on values written by hand, the order of the diagnostics, and `until stable` over 100 000 steps.

| Function | Line | What it does | Cost and notes |
|---|---|---|---|
| `Out` | 23 | A value and what was said of it while it was made, in the order it was found; or, of a stage that could not give its value, what was said alone (E1016). | The one carrier of what is said between steps (09 §5); no other function builds or opens one (K9). The stages say `Diag`, the reader of names `Saying` (1.1.68.180, E850): one type and one family of joins for both. |
| `plain` | 26 | A value with no diagnostic. |  |
| `faults` | 30 | A value with what was said of it while it was made. |  |
| `no value` | 34 | No value, and why: the type asks for the first thing said, so it is never without a word. What comes after it hands it on and does not run. | — |
| `then` | 33 | The value of `x` given to `f`; what `x` says, then what `f` does. | |
| `retold` | 43 | The same value, with each thing said of it told in the words of `f`: as many, in the same order. | |
| `told along` | 60 | The same, where the words of one ask what was found for those before it: `f` gives, of what was found so far and a saying, the saying told and what is found now. | |
| `(Out` | 65 | The value of `x` given to `f`; the diagnostics of `x`, then those of `f`. | |
| `said whole` | 59 | An outcome with all that was said as f gives it. | — |
| `[A] handed along` | 70 | Items in their order, each given what the one before passed on: what is made of each, in the order of the items, and what the last passed on. | — |
| `given along` | 74 | One step of `handed along`: what this item made, and the state for the next. | — |
| `[A] folded along` | 81 | One state through items in their order, as `fold` takes it, where each step gives its next state in an outcome: the last state, with what each step said in the order of the items. | — |
| `[A] passed along` | 86 | Items in their order, each given what the one before passed on, where what is made of one is an outcome: the values and what the last passed on, with what was said of each. The values made are a part of the state of `folded along`. | — |
| `making joined` | 90 | What was made before, then what was made of this one, with what is passed on. | — |
| `[A] led along` | 96 | Items not all known beforehand: `f` gives of each what is made of it, if anything, the items it leads to, which go before those left, and what it passes on. The values are in the order they were made. It ends when no item is left: `f` gives each item once, by what it passes on (the set of those seen), and nothing here asks it. | — |
| `leading on` | 100 | The items left, the first of them given to `f`; the values made, the last first. | — |
| `[A] followed along` | 108 | The same, where what is made of an item is an outcome: what is passed on is the outcome so far, and once it has no value no item left is given to `f`. It ends as `led along` does: `f` gives each item once. | — |
| `outcome over` | 112 | The values made, in the outcome of what was passed on. | — |
| `leading said` | 116 | One item, given what the ones before passed on, when they did. | — |
| `leading joined` | 121 | What was made of an item and what it leads to, beside the outcome of what it passes on. | — |
| `saying joined` | 44 | What was said before, then an outcome with what it says. | — |
| `give` | 49 | A function that cannot fail, on the value; what was said kept. | |
| `parted` | 127 | The value, where there is one, and what was said, apart: the one function that opens an outcome, and the one place that learns there is no value. Who may call it is written in 09 §7. | — |
| `silent` | 132 | Whether nothing was said of it. An outcome with no value says why, so it is never silent. | — |
| `judged whole` | 137 | An outcome whose value may be wrong as a whole: then that one fault is said, with the value to go on with, in place of what was said of its parts, which comes from the same fault; else as `then`. It asks for the fault, so nothing said is let go for nothing. | — |
| `any said` | 144 | Whether `f` answers yes to anything said of it; neither the value nor a saying is given out. | — |
| `clean value` | 149 | The value, when nothing was said of it; that something was said is all a caller learns else. | — |
| `(Out` | 65 | The value of `x` given to `f`; the diagnostics of `x`, then those of `f`. | |
| `gather` | 156 | A list of results as one: the values in order, the diagnostics in the order of the list. | One pass over the list. |
| `gathering on` | 160 | One result after those before it. | — |
| `each` | 70 | One function on every item; the items do not depend on each other. | |
| `[A] each` | 167 | One function on every item; the items do not depend on each other. | |
| `int range` | 172 | The whole numbers from `a` up to `b`, without `b`, after the numbers already in `acc` (given last first). | — |
| `list any` | 178 | Whether some item, or every item, of a list is one `f` says yes to. | — |
| `list every` | 184 | Whether every item of a list has a property. | — |
| `flat` | 191 | The lists of a list, one after another. |  |
| `spent each` | 197 | What `f` makes of each item, the list giving each item up before the next is asked: what the items hold alone is let go as what is made of them grows, so the two are never whole at one time. `map` reads its list, which stays whole to the end; this takes it. | — |
| `each spent` | 201 | The items left, after those made, the last first. | 1.1.68.178 |
| `until done` | 217 | A step done again on what it gave, until it says that it has ended: what it gave then. No step is done after it. Each step is the last use of what the one before gave, so it may change it in place. That it ends is for the step to say why; `until stable` is for one that does not know when. | |
| `A until stable` | 210 | `step` repeated from `x` until the measure `size` of the result does not change. The measure grows by each step that does work (a place in the bytes, a number of rows), so the repetition ends after at most as many steps as the measure can grow. The measure is taken before the step, so the step is the last use of `x` and may change it in place: a state kept alive across the step is copied by it, and a loop of n steps would copy n times. | |
| `Stepping` | 218 | What a step gives: a state to go on from, or the last one. | — |
| `A until done` | 222 | A step done again on what it gave, until it says that it has ended: what it gave then. No step is done after it. Each step is the last use of what the one before gave, so it may change it in place. That it ends is for the step to say why; `until stable` is for one that does not know when. | — |
| `A until settled` | 229 | The same, where what a step gives is an outcome: the state it ended with, with what each stepping said in their order. A step that gives no value is the last. | — |
| `stepping said` | 233 | One step on what the ones before gave, when they did, after what they said. | — |
| `stepping joined` | 238 | Whether a step was the last, beside the outcome of what it gave. | — |
| `put once` | 244 | The list with y at its end, when it does not hold y yet. | One for every stage: stage 6 (`marks`) and the lowering (`letters code`) use it. |
| `all given`, `both given` | 85 | Every value of a list of `Maybe`, when each is given; else none. | — |
| `maybe list` | 259 | The value a `Maybe` holds, as a list of none or one. | — |
| `maybe or` | 264 | The value a `Maybe` holds, or else the one given. | — |
| `maybe then` | 268 | — | — |
| `maybe holds` | 273 | Whether there is a value, and it is one the function given takes. | — |
| `list at` | 279 | The item of a list at a place counted from 0, when the list has one there: a reader that may ask past the end says what it does then (law 5: no value stands in for one that is not there). | — |
| `last among` | 285 | The last of an item and those after it: there is always one. | 1.1.68.174 |
| `last apart` | 291 | The items before the last, and the last, when the list has one. | 1.1.68.174 |
| `list holds at` | 299 | Whether a list has an item at a place and it is as `f` asks. | — |
| `with places` | 307 | The items of a list each with its place from 0, in one pass: a walk that needs the place of an item reads it here, and never asks a list for the item at a place (law 5: no value stands in for one the list does not have). | — |
| `places from` | 310 | The items of a list from a place, each with its place. | — |
| `place index` | 314 | The place of an item with its place. | — |
| `place item` | 317 | The item of an item with its place. | — |
| `items placed` | 321 | The items of a list whose places are asked, in their order. | — |
| `fold tree` | 332 | A state through every node of a tree, the node before the nodes under it, those in the order `kids` gives them. | Each node once; as deep as the tree. |
| `gathered` | 337 | What `pick` gives of every node of the trees of a list, in the order of the walk: put in front of what was gathered (A3), each list of `pick` reversed, and the whole reversed once. | Each node once and each item twice: linear in the nodes and the items. Why not the list of each part joined to the list gathered (the shape it replaced, 51 places of `acc :: (` at cb3b28f2): such a join copies what the part gathered once for each node above it, a square in a deep tree (FINDINGS E475, E476, E498). Why not a work list with the parts put in front: each such join copies the work left, the same square in a wide tree. |
| `given before` | 341 | The items ys in front of a list, the last of them first: nothing is made for a node that gives none. | — |
| `any under` | 346 | Whether a node of the trees of a list is one asked for: the walk ends at the first that is, and makes no list. | — |
| `hand down` | 351 | The same, each node with the value its parent handed it: `kids` gives the nodes under a node, each with the value it hands that node (`hand down` of 09 §2). | As `gathered`: the values handed are made once for each node. |
| `built up` | 356 | What `step` makes of a node and of what it made of the nodes under it, those in the order `kids` gives them: the walk that goes from the ends of a tree to its root. | — |
| `first of pair` | 360 | The two items of a pair. | |
| `second of pair` | 363 | The second of a pair. | |
| `zipped` | 367 | The items of two lists side by side, as many as the shorter has. | — |
| `padded zip` | 373 | Every item of the first list with the item of the second at its place, or the one given where the second is shorter. Linear. | |
| `padded onto` | 376 | The loop of `padded zip`, in front. | |
| `in braces` | 383 | A text between braces, a space inside each: the braces of a file another tool reads (LLVM IR), written by their codes since a text of the source holds none. | — |
| `number place` | 388 | The place of letter r among the letters ls, when it is one of them (stages 5 and 7 read the axes of the algebra of indices by it). | — |
| `longest of` | 391 | — | — |
| `both summed` | 397 | The sum of two counts, when both are known. | — |
| `listed for` | 402 | What a table written as pairs has for a key; none for a key it has not. | — |
| `without one` | 409 | A list with the first item that is x taken out. | — |
| `items past` | 416 | What stands from the place n of a run on, `xs` those after its head, which is at the place 0. | — |
| `slot place` | 420 | The place of a value among the values met, counted from i, if it was met. | — |
| `slot number` | 428 | The number of a value and the values met with it: a value met before keeps its number, a new one takes the next. Every value has a number, so a slot never needs one that names no pattern. | — |

## A state beside an outcome (09 §7)
Some walks hand a state from item to item and say something on the way. Until 1.1.68.189 the state held the list of what was said, each stage in its own field, and a reader of the state could let it go with no word (FINDINGS E990, E1009). There is one shape for each question, and the state holds only what the next item needs: `folded along`, a state alone; `passed along`, a value of each item too; `led along` and `followed along`, where an item adds items to be gone through next (the graph of files). `passed along` rests on `folded along`: one loop, so the two cannot come to say things in another order. Where a state is only learnt from (which functions are reached), the walk is `closure learning` (common/graph), over an outcome too. A value that may be wrong as a whole is another question, and has its own part, `judged whole`: that one fault is said in place of what its parts said, and the work goes on with the value given beside it; else it is `then`. Two readers (the type of a parameter, a call through a value) had each opened the outcome to ask it. Not chosen: a field for the sayings in each state (each user joins it by hand, and one that forgets is right by its type); an outcome opened at each item and closed again (the rule of who may open one would have nothing to refuse). `then` takes its first outcome apart by its pattern, so that nothing of it is held while the second function runs: that function is the rest of the stage.

## A place a list may not have is asked with `list at` (1.1.68.174)
`list nth or xs k v` and `list last or xs v` take a value to give where the list has no such place. In the compiler that value was made up in some fifty reads, as `key map get` had been in tables (map.md): the home of a slot with none was the word of the frame of its number, which is the word of another slot; the type of an operand a map does not have was the error type; the register past the last was `r?`. None of the fifty is left, and a ratchet counts them (tests/runtime/run-ratchets.sh, its line is 0). Each went by its data:
  - a list that has a last item by how it is made is given as its first item and those after it, and `last among` has always one to give; a list that may be empty gives `last apart`, the items before the last and the last, or `Nothing`.
  - a fact read by the number of an operand is read once, where the operands are, and held with what it is of: a map holds the place of its collection, the type of its function and that of its first value (`MapForm`, `MapMakes`), and a call that lacks one of them is no map but a choice of its declarations; the collection of a map of a tensor is in `MapOver`; the index of a level of a nest is beside its number.
  - a list walked with a number is walked by its items: the lanes of a piece of a vector, the pieces two by two, the axes a map goes along.
  - where a place that is not there has a meaning, one function says it: the size of an axis the type does not write is one the run knows (`dim at`), an argument the type of an agent leaves out is `TLeftOut`.
  - a slot with no home lies nowhere: `home at` gives `Nothing`, what an instruction would need of it is the instruction `NoHome`, which has no bytes, and the assembler refuses the function with the number of the slot, as it does for a label never placed. The verifier of the homes says it too.
Not chosen: `list at` with the same made-up value in its second arm, which is the same fault in more lines; a stop of the compiler inside the read, which has no function and no place to name.
