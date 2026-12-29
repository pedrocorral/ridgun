# src/main/ridgun/lib/front/meaning/alternatives.ridgun: function reference

Written with the source on 2026-12-06 (ridgunc 1.1.5). One row for each function, in source order.

Source: `src/main/ridgun/lib/front/meaning/alternatives.ridgun`. It imports `names`: its sets and places of names are the words of names.ridgun (`name set of`, `any name in`, `name places`; see `names.md`). `parser` (the lowering and, through `param alternatives groups`, `--strict` in `typecheck`) and `formatter` (`stable format`) import it.

## (top of file)
Alternatives on the parameters of a function are its clauses (FR-COMP-038 Alternatives 12). A clause whose whole body is alternatives on a tuple of its own parameters is the function written with clauses: each alternative puts its pattern where the parameter was. The rule is read from a description of the alternatives, not from the tree of the parser, because `stable format` reads text and has no parser: each tool builds the description from what it reads, and the three tools take the same decision.

Types declared here:
- `AlternativeSlot = SlotName String | SlotWild | SlotOther Int [String]`: what a pattern of the tuple is at one place (a name; `_`; another pattern, with its number among the different other patterns of the alternatives and the names it binds). The number is a place in the list `slot others` gives (`slot number`): the compiler numbers its patterns without places by `==`, `stable format` its texts, so each tool reads its patterns its own way and the rule reads numbers. Up to 1.1.68.20 the slot held a text, which the compiler wrote from its pattern (`pattern key`; FINDINGS E43).
- `slot place`, `slot number`: the place of a value among the values met, if it was met; the number of a value and the values met with it (a value met before keeps its number, a new one takes the next). Up to the review of 1.1.68.21 `slot number` gave -1 for a value not in its list, which by construction never happened (law V: no value that names nothing).
- `AlternativeShape = AlternativeShape [AlternativeSlot] Bool [String]`: one alternative (a slot per element, whether it has a condition, the names its condition and result use; more names than are used is safe).
- `ClausePick = PickAlternative Int | PickParam`: what a clause puts where a parameter was.
- `ClauseGroup = ClauseGroup [ClausePick] Int Int`: a clause written by hand (the picks, the first alternative, the number of alternatives).

## The rule

| Function | What it does | Notes |
|---|---|---|
| `AlternativeSlot` | 41 | What a pattern of the tuple is at one position: a name, `_`, or another pattern: its number, to tell two patterns apart, and the names it binds. The number is given in the order the patterns are met (`slot number`): equal patterns have one number. |
| `slot place` | The place of a value among the values met, counted from i, if it was met. | — |
| `slot number` | The number of a value and the values met with it: a value met before keeps its number, a new one takes the next. Every value has a number, so a slot never needs one that names no pattern. | — |
| `AlternativeShape` | 46 | One alternative: a slot for each element of the tuple, whether it has a condition (`and c`), and the names its condition and its result use. More names than are used is safe: it only keeps alternatives as they are. |
| `ClausePick` | 50 | What a clause puts where a parameter was: the alternative's pattern at a position of the tuple, or the name of the parameter. |
| `ClauseGroup` | 54 | A clause written by hand: what goes where each parameter was, the first alternative and the number of alternatives (more than one: guards, the last `\| otherwise =>`). |
| `slots equal` | Whether two lists of slots are the same. | — |
| `leading same slots` | How many shapes at the start have the slots given. | — |
| `conds close` | Whether every shape but the last has a condition and the last has none. | — |
| `join picks` | Two lists of picks as one: a parameter where either takes it. | — |
| `alternative clause picks` | For each alternative, what each parameter becomes; `Nothing` when the alternatives must stay alternatives. Conditions: the elements are parameters, each once (`elems are params`); the last alternative takes every value (`last alternative takes all`, `slots take all`); each alternative passes 3 and 4 (`all alternative picks`). | Used by the lowering. |
| `alternative clause groups` | The clauses as they are written by hand: the picks, and alternatives of the same pattern next to each other as one clause whose alternatives but the last have a condition and the last has none (`written groups`). `Nothing` otherwise. | Used by `--strict` and `stable format`, and by the lowering first. |
| `elems are params`, `last alternative takes all`, `slots take all` | Conditions 1 and 2. The parameters and the names seen are sets by name (`name set of`, ADR-0018 note of 1.1.50). | |
| `slots take all` | Whether every slot takes any value. | — |
| `last alternative takes all` | Whether the last alternative has no condition and every slot takes any value. | — |
| `slot names` | The names a slot binds, added to a list. | — |
| `slots names` | The names every slot binds. | — |
| `all alternative picks`, `alternative picks`, `param pick`, `slot pick` | Condition 3: a parameter used by an alternative (outside the names its pattern binds) keeps its name where it was: the pattern there is the same name, or `_` (then `PickParam`); else the alternative's pattern goes there (`PickAlternative j`); a parameter out of the tuple is `PickParam`. | |
| `checked picks`, `picks checked` | Condition 4: no name is bound twice in one clause. `checked picks` takes the names each pick binds: none for `_` as a parameter, the parameter's name, or the names of the alternative's slot; the names bound so far are a set (1.1.50). `picks checked` asks the set with `any name in` of names.ridgun. | Up to 1.1.50 the file had its own copy, `names meet` (ADR-0018 note of 1.1.51). |
| `slot pick` | What the clause takes at a place: the alternative's own value or none. | — |
| `param pick` | What the clause takes for a parameter: the parameter itself, or the value of the alternative found at its place (`Some`). | — |
| `alternative picks` | What the clause of an alternative takes for each parameter, or none when one cannot be taken. | — |
| `written groups`, `group of run`, `conds close`, `leading same slots`, `slots equal` | Alternatives of the same slots next to each other are one clause; it is written by hand only when each alternative but the last has a condition and the last has none (guards end with `otherwise` and cannot fall to the next clause). `written groups` counts the run of alternatives with the slots of the first one. | |
| `union picks`, `join picks` | The alternatives of one clause may differ where a `_` is: the clause writes the parameter's name when any of them uses it. | |
| `group of run` | The group of clauses of a run of alternatives, or none. | — |
| `slot at`, `slots names`, `slot names` | Small helpers. `alternative picks` takes the set of names (`name set of`) and the first place of each name of a list (`name places`) from names.ridgun; up to 1.1.49 `name index` walked the list for each parameter (ADR-0018 note of 1.1.50, FINDINGS A144). | Up to 1.1.50 the file had its own copies, `name set of` and `name places of` (ADR-0018 note of 1.1.51). |
| `picks checked` | One more pick checked: none when it binds a name already fresh. | — |
| `wild slots` | One of the functions of the row `tuple alternatives` of `parser.md` (Guards with `=>` and pattern alternatives). | moved from desugar.ridgun in 1.1.68.110, the half of the rule that reads the old tree |
