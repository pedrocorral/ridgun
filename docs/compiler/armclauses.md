# src/main/ridgun/lib/armclauses.ridgun: function reference

Written with the source on 2026-12-06 (ridgunc 1.1.5). One row for each function, in source order.

Source: `src/main/ridgun/lib/armclauses.ridgun`. It imports nothing. `parser` (the lowering and, through `param arms groups`, `--strict` in `typecheck`) and `formatter` (`stable format`) import it.

## (top of file)
Arms on the parameters of a function are its clauses (FR-COMP-038 Arms 12). A clause whose whole body is arms on a tuple of its own parameters is the function written with clauses: each arm puts its pattern where the parameter was. The rule is read from a description of the arms, not from the tree of the parser, because `stable format` reads text and has no parser: each tool builds the description from what it reads, and the three tools take the same decision.

Types declared here:
- `ArmSlot = SlotName String | SlotWild | SlotOther String [String]`: what a pattern of the tuple is at one place (a name; `_`; another pattern, with a text that tells two patterns apart and the names it binds).
- `ArmShape = ArmShape [ArmSlot] Bool [String]`: one arm (a slot per element, whether it has a condition, the names its condition and result use; more names than are used is safe).
- `ClausePick = PickArm Int | PickParam`: what a clause puts where a parameter was.
- `ClauseGroup = ClauseGroup [ClausePick] Int Int`: a clause written by hand (the picks, the first arm, the number of arms).

## The rule

| Function | What it does | Notes |
|---|---|---|
| `arm clause picks` | For each arm, what each parameter becomes; `Nothing` when the arms must stay arms. Conditions: the elements are parameters, each once (`elems are params`); the last arm takes every value (`last arm takes all`, `slots take all`); each arm passes 3 and 4 (`all arm picks`). | Used by the lowering. |
| `arm clause groups` | The clauses as they are written by hand: the picks, and arms of the same pattern next to each other as one clause whose arms but the last have a condition and the last has none (`written groups`). `Nothing` otherwise. | Used by `--strict` and `stable format`, and by the lowering first. |
| `elems are params`, `last arm takes all`, `slots take all` | Conditions 1 and 2. | |
| `all arm picks`, `arm picks`, `param pick`, `slot pick` | Condition 3: a parameter used by an arm (outside the names its pattern binds) keeps its name where it was: the pattern there is the same name, or `_` (then `PickParam`); else the arm's pattern goes there (`PickArm j`); a parameter out of the tuple is `PickParam`. | |
| `checked picks`, `checked step`, `pick names`, `names meet` | Condition 4: no name is bound twice in one clause. | |
| `written groups`, `group of run`, `conds close`, `same slots run`, `leading same slots`, `slots equal` | Arms of the same slots next to each other are one clause; it is written by hand only when each arm but the last has a condition and the last has none (guards end with `otherwise` and cannot fall to the next clause). | |
| `union picks`, `join picks` | The arms of one clause may differ where a `_` is: the clause writes the parameter's name when any of them uses it. | |
| `name index`, `slot at`, `slots names`, `slot names` | Small helpers. | |
