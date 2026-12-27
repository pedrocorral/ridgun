---
id: DESIGN-COMP-13
title: The composition of stages 7 and 8 — lowering and optimising, worked out to the function
status: accepted
related: [ADR-0047, ADR-0009, ADR-0041, FR-COMP-002, FR-COMP-009, FR-COMP-035, FR-COMP-036, DESIGN-COMP-STONE, DESIGN-COMP-06, DESIGN-COMP-09]
read_when: Before writing any function of the lowering, of the decision trees, of closures, of ownership, of loops or of inlining.
---
# 13 — Stages 7 and 8 composed: lower and optimise

This is `middle/lower/compose.ridgun` and `middle/opt/compose.ridgun` as a document. Their joining is
compiled: `form/stage7.ridgun` and `form/stage8.ridgun` build with `ridgunc check` (1.1.68).

## 1. The general rules the two stages rest on
> **Lowering.** A node gives its value to whoever asked for it. To lower a node is to lower its parts
> in the order they run, and then say how its value is made from theirs. Where the value goes is
> **handed to the node**; it never chooses.

> **Optimising.** Each pass is a function from M to M that keeps the meaning. A pass reads the
> structure of M and the answers handed to it; it reads no other pass.

| What is written, or wanted | Why the rule already covers it |
|---|---|
| A call, a constructor, a field, a tensor form, a function taken as a value | a *value node*: its parts in order, then one right-hand side chosen by the data of its symbol |
| The last position of a body (`Ret`, a tail call) | where the value goes is `KRet`: one function, `deliver`, writes it. No copy "for tail" |
| Clauses, alternatives, guards | all `Match`: one decision tree |
| The code after a choice | where the value goes is a join, made once by `with exit`: nothing is copied |
| `\|\|` lines; `with timeout`, `with region`; a `Let` that takes a value apart | written first with `Let`, `Then`, `Call`, `Lambda`, `Match` (`plain form`), so the lowering has no rule for them |
| A lambda, a `\|\|` line | a function like any other: lowered by the same `lower unit` |
| A name for each variable and label | its place: the node it holds the value of. No counter is carried |
| Every copy, move, drop and reuse | one pass, `own`, after everything that changes the code |

## 2. The types that pass inside the stages
```
type Goes     = KRet | KJump Label | KBind (MAtom => MBody)     -- where the value of a node goes
type Class    = Atom MAtom | Value [TExpr] | Seq TExpr TExpr | Bind Local TExpr TExpr
              | Assign Local TExpr TExpr | Choice [TExpr] [TArm]
type Piece    = name: Sym, params: [Local], code: TExpr          -- a declared function, a lambda, a `||` line
type Decision = Leaf arm | Test column [Decision] | Guard arm TExpr Decision Decision
type Modes    = by symbol: for each parameter, Owned or Borrowed
type Live     = for each point of a body, the variables used after it
```
A point of a body is the variable its `Let` defines. `MVar` and `Label` are places (`OfNode n`,
`OfLocal l`); `function of` gives the dense numbers at the end, as stage 4 does for locals.
`Decision` is a value: it can be printed and tested without lowering anything.

## 3. The general parts they rest on
| Level | Part | Used here for |
|---|---|---|
| 1 | `each`, `flat`, `beside`, `fold`, `until stable` | every combiner |
| 1 | `common/graph`: `components`, `reachable from`; `settle over` | the order of inlining; what is reached; the parameter modes |
| 1 | The walk family: `map tree`, `sites`, `fold tree` | `plain form` on every node; finding every lambda; a decision tree to switches |
| 2 | The matrix of patterns: `specialise`, `default` | `decide`: the same two functions as the cover check, so the two cannot disagree |
| 2 | T with `kids`, `number nodes`; the symbols, with the `body` of each (source, inline operation, runtime entry) | `class of`, `rhs of` |
| 2 | M with `fold body`, its verifier, **`live after`** (for each point, the variables used after it) and **`recursion shape`** (for a function that calls itself: which parameter counts, which is state, how many times it runs) and **`round costs`** (what a round pays beyond its work: 16) | `place counts` and `entry and round` here; the driver, for `ridgunc steps`; the slots and the jump of a tail call in stage 9 |
| 2 | `common/repr` (which values are counted) | `rhs of`, `place counts` |

**Shared inside stage 7:** `lower` (the knot), `in order`, `with exit`, `deliver`.

## 4. The trees
Two knots in stage 7: `lower node`, over the expressions of T, and `tree code`, over the decision (a
child's code needs the path its parent writes on the way down, so no fold carries it). `L` marks a
leaf. The rest of the code is handed to each step (`Goes`), for the code of a step encloses what
follows it. The eight steps of a value stand in the line in their order, which matters. Until
2026-12-27 the tree drew a value as two steps and the 22 joins of the stage stood in a file of
leaves (E1007).
```
lower program                            line: catalog of · record layouts L · words of L · step waits · sources told L → each function: lowered fn → program of L → crossed program L
└─ lowered fn                            beside, joined by flat: each unit of units of L: lower unit · idem wrappers · value units L · each function value its nodes make: partial unit L · reference unit L · pack unit L
   ├─ idem wrappers                      choose on is idem L: idem wrapper L, or nothing
   └─ lower unit                         line: unit begun L → unit code → unit made L
      └─ unit code                       choose on unit form L: lower node ⟲, or taken apart and then lower node ⟲

lower node ⟲                             choose on node class L
├─ NodeAtom: deliver L
├─ NodeValue: value lowered
│  └─ value lowered                      line: parts in order → opened L → packed L → defaulted L → crossed L → waits given L → library tupled L → kept read L → delivered L
│     └─ parts in order                  each part, handed on: lower node ⟲
├─ NodeSeq: lower node ⟲ · lower node ⟲  the first, then the second
├─ NodeBind: bound by                    around lower node ⟲ the value; inside it lower node ⟲ the rest
│  └─ bound by                           choose by left or bound L: the rest, or pattern bound
│     └─ pattern bound                   choose on the kind of pattern: a name held (set held L), nothing, or taken apart
│        └─ taken apart                  line: patterns arm L → choice read L → the rest in a join of its own (arm params L, arm entered L) → tree code ⟲
├─ NodeAssign: set held L                between lower node ⟲ the value and lower node ⟲ the rest
├─ NodeChoice: lower match               after parts in order of what is chosen on
│  └─ lower match                        with exit L around with values
│     └─ with values                     values kept L around arm joins
│        └─ arm joins                    line: choice read L → tree code ⟲ → fold the arms around it: arm join
│           └─ arm join                  line: arm params L → arm entered L → lower node ⟲ the result
├─ NodeDecided: decided code             after lower node ⟲ the left operand
│  └─ decided code                       with exit L around decided arms
│     └─ decided arms                    beside: goes with L · lower node ⟲ the right operand
├─ NodePar: par groups                   over par layers L
│  └─ par groups                         each layer, handed on: layer lowered; then lower node ⟲ the result
│     └─ layer lowered                   choose on the layer: one line, bound by around lower node ⟲; several, lines handed L around each of lines given L: line bound
│        └─ line bound                   line: pattern bound
├─ NodeScope: quota code                 after lower node ⟲ its setting
│  └─ quota code                         line: quota entered L → lower node ⟲ the body → quota left L
└─ NodeUnread: node unread L

tree code ⟲                              choose on the decision
├─ Leaf: arm jump L
├─ Guard: guarded
│  └─ guarded                            choose on guarding L: arm jump L, or condition asked, for one way of several before a join of the rows below (places of way L, first branched L)
│     └─ condition asked                 line: locals bound L → lower node ⟲ the condition → arm jump L
├─ Test: case of, other emitted          each case, then the rest (last branched L)
│  ├─ case of                            line: branched L → told test L → parts read L around tree code ⟲
│  └─ other emitted                      tree code ⟲ where the choice has a rest
└─ Expand: parts read L                  around tree code ⟲

optimise                                   line: open calls → fuse loops → reach → own
├─ open calls                              until stable: inline → simplify → specialise (16)
│  └─ inline                               line: calls of L → components → fold, callees first: inline into L
├─ fuse loops                              each function: line: join loops L → guard in place L → entry and round L (M.recursion shape); flat
├─ reach                                   line: roots L, calls of L → reachable from → keep L
└─ own                                     line: modes → each function: own function → known owners
   ├─ modes                                line: calls of L → components → settle over, with mode step L, by owned count
   ├─ own function                         line: M.live after → place counts L → take parts L → reuse L → cancel L
   └─ known owners                         line: owners → each function: unasked L
      └─ owners                            line: calls of L → components → fresh results → sole parameters
         ├─ fresh results                  settle over, with fresh step L, by fresh count
         └─ sole parameters                callers first (common/graph) → settle over, with sole step L, by sole count
```

## 5. The combiners, as compiled
```ridgun
fn :: optimise Program => Program
      optimise p       =  p -> open calls -> fuse loops -> reach -> own

fn :: modes Program => Modes
      modes p       =  calls of p -> components -> settle over (all borrowed p) with mode step by owned count

fn :: own function MFn Modes => MFn
      own function f   m     =  live after f -> (live => place counts f live m) -> take parts -> reuse -> cancel
```
The joining of `fuse loops`, of `own` with `known owners`, and `round costs` are in 16 §2, as
compiled.
In stage 7 the shape is `line`, written with the rest handed to each step, because the code of a step
encloses the code of what follows it.

## 6. The leaves and their contracts
| Leaf | Takes | Gives | Never |
|---|---|---|---|
| `deliver` | where the value goes, a right-hand side, the node | the `Let` of the node's variable and then: `Ret`, a `Jump`, or the rest. In `KRet` a call is a `TailCall` | exists twice |
| `units of` | a function of T, its variants | itself, each variant for a processor, each lambda and each `\|\|` line that runs with others, as units of code | lowers a body |
| `unit begun` | what the program knows, a unit | its signature, and its parameters held by their places | lowers a body |
| `unit form` | a unit | whether its parameters are names, or patterns to take apart | — |
| `unit made` | the unit begun, its code | the `MFn`: parameters as the machine takes them, lanes read first, tail calls written | — |
| `node class` | a node, what is known at it | its class, naming every kind of node of T | lowers |
| `opened`, `packed`, `defaulted`, `crossed`, `waits given`, `library tupled`, `kept read` | a value node, its operands as the one before left them, the rest as code | the code of that one matter, then the rest given the operands: a tuple opened, the rest of a variadic call made a list, a default put in front, what goes to another agent copied, whether an agent's step may wait, the rest of a library call made a tuple, the parts a record keeps read | asks what another of them asks |
| `left or bound` | a pattern, the rest, how it binds | where the value goes: left where it is made when the pattern takes nothing, else to what binds it | — |
| `patterns arm` | patterns that take values apart | the one arm they are | — |
| `choice read` | the values, the arms | the decision tree (Maranget 2008), and for each row the arm it takes and what it binds | lowers |
| `arm params`, `arm entered` | an arm | the parameters of its join; what its code knows of them | — |
| `arm jump` | a row reached | the jump to the join of its arm, with the atoms its patterns bind | — |
| `guarding` | a row | that it asks nothing, or its condition with what it binds, alone or one way of several | lowers the condition |
| `parts read` | a value, its head, the code inside | each part read, then that code | — |
| `told test` | a test, its head | the test as the type of the value has it told | — |
| `par layers` | the `\|\|` lines | them in layers, by what each reads and not by the order written | — |
| `lines handed`, `lines given` | a layer of several lines | the one call that runs them; each line with the atom of its result | binds a result |
| `quota entered`, `quota left` | a quota, its setting or its body's value | the call that begins it, around the body; the call that ends it, and the quota's value | lowers the body |
| `values kept` | the values chosen on, the arms, the choice | the values made one tuple first, where a pattern names them all | — |
| `with exit` | where the value goes, the node, what is written inside | one way out: code that follows is a join, written once; a place is gone to as it is | copies the rest |
| `goes with` | where the value goes, an atom | the way there | makes a join |
| `places of way`, `first branched`, `last branched`, `branched` | a code or a place on the path | the same on the path of its own way, so a label and a place are bound once | — |
| `partial unit`, `reference unit`, `pack unit` | a node that makes a function value: too few arguments given, a name used as a value, an agent | the function that value runs, when the node is such a one | lowers a body |
| `delivered` | where the value goes, a node, its atoms | its right-hand side made (`rhs of`) and given on; a function value applied as its type says | — |
| `value units` | a function of T | the second entry of an operation reached as a value | lowers a body |
| `crossed program` | the program of M | it with each real crossed between its 64 bits and a block where 03 §7 says | — |
| `words of` | the rows, the signatures | which types are held as a word and which are counted | — |
| `real parts` | the signatures, those words | for each constructor with a real, which of its parts are one | — |
| `sources told` | the rows, the sources, the functions | the text of each file that holds a call told its place | reads a file no such call is in |
| `is idem`, `variant places` | the rows, a function | whether its results are kept; its variants for a processor, in the order written | — |
| `program of` | the functions, the names, the parts that are reals | the program of M | changes a function |
| `set held` | what is known, a local, an atom | the same with the local held by the atom | writes code |
| `handed on`, `atoms handed on` | things in order, what follows the last | each given what follows it as code; the second gives the rest the atom of each | — |
| `node unread` | a node with no type | the stop that says so, an internal error with its place | — |
| `arm taken`, `pathed` | a row; a path and a label | the number of its arm; the label as that path has it | — |
| `locals bound` | what is known, what a way binds | the same with those locals held | writes code |
| `stop unmatched`, `stop unread` | nothing | the stop when no clause matches; the stop of a test with no value | — |
| `idem wrapper` | a symbol marked `idem` | the function that looks its arguments up, and calls and stores when they are new (FR-COMP-035) | — |
| `inline into` | the program, a function | the program with each call of a small function that is not in a cycle replaced by its body, its `Ret` a jump to a join at the call | inlines by name; changes meaning |
| `join loops`, `guard in place`, `entry and round` | a function (and its recursion shape) | two loops over one space joined; a write in place guarded by `Apart`; a function that calls itself last, as its entry and its round (16, R12; FR-COMP-036, FR-COMP-047 point 14) | reads what another pass printed; reads a way of writing |
| `roots`, `keep` | the program | the roots by the kind of build; the program with only what was reached | — |
| `mode step` | a function, the modes so far | its parameters that must be owned: returned, stored, captured, written in place, or given to an owned parameter | loops |
| `place counts` | a function, its liveness, the modes | `Inc` and `Dec` by rule 4 of 06: the one home of FR-COMP-002 | is helped by any other stage |
| `reuse`, `cancel` | a function | a `Dec` and a `Make` of one size as a `Reuse`; an `Inc` and a `Dec` with nothing between that can free, removed | — |

## 7. What working this out changed
**In 06.** The builder with its counters is gone: names are places. `Par` and `Scope` are not lowered:
they are first written with forms the lowering already has. "Leave on every way out" holds by
construction, since a body that is bound has one exit. Lambdas, `||` lines and declared functions are
lowered by one function. The decision tree is a value between two steps.
**In 03.** A constructor cannot have a name of one capital letter (a pattern reads it as a variable):
the atoms of M are `Var`, `Num`, `Real`, `Text`, `Unit`, `Global`, not `V`, `I`, `R`, `S`, `G`.
**In 09.** The line with the rest handed to each step.

**Found while compiling** (faults of 1.1.68, to be repaired where they are, 01 §8):
- A function type inside a function type is read as `()` when it holds a type variable:
  `fn :: f (A, (B => C) => C) A => C` does not build; with `Int` in place of the letters it does. So
  `in order` stands in the stage for now. It is the general part "each step handed the rest", and
  moves to `common/compose` when the fault is repaired.
- A sum type must be written on one line: a `|` at the start of the next line is read as a guard.

**Decided here:**
- `place counts` is written from the behaviour (the traces of AC2 of FR-COMP-002), not from the
  mechanisms that text names: they are in no source. The requirement is rewritten in step 4 (06).
- The catalog of optimizations and FR-COMP-011 are part of this stage. `16-optimizations.md` adds
  the passes they need: the line is now `open calls → fuse loops → reach → own`, with `simplify` and
  `specialise` inside `open calls`, `take parts` in `own function`, and one more line in `mode step`.
- FR-COMP-047 points 14 to 16 are part of this stage too (16, R12 to R15): `as repeat` is
  `entry and round` and gives one function or two; `own` ends with `known owners`; `round costs`
  is an operation of M beside `recursion shape`. Their leaves and contracts are in 16 §2.
