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
type WalkAsk  = AskParts | AskSlots | AskSites | AskCopies | AskOpened | AskLoop | AskNothing   -- what the walk of `open all` asks next, each with the functions it asks of and all its pass needs
type WalkLeft = what the order was at when it asked (who leaves, who is whole, who is judged, who is told, who is walked); the first is taken up again first
```
A point of a body is the variable its `Let` defines. `MVar` and `Label` are places (`OfNode n`,
`OfLocal l`); `function of` gives the dense numbers at the end, as stage 4 does for locals.
`Decision` is a value: it can be printed and tested without lowering anything.

## 3. The general parts they rest on
| Level | Part | Used here for |
|---|---|---|
| 1 | `each`, `flat`, `beside`, `fold`, `until stable` | every combiner |
| 1 | `until done`, with `Stepping` (09 §5) | `round walked`, `function settled`, `body settled`: each stops by a question, not by a size |
| 2 | `simplify function` (`middle/opt/identities`): a function of M by the identities. It keeps the meaning and takes no choice, so any pass may ask it, as `live after`; it has no row in §6 | `worked loops`, `body settled`, `groups in`; the turns and the choice of ways |
| 1 | `common/graph`: `components`, `reachable from`; `settle over` | the order of inlining; what is reached; the parameter modes |
| 1 | The walk family: `map tree`, `sites`, `fold tree` | `plain form` on every node; finding every lambda; a decision tree to switches |
| 2 | The matrix of patterns: `specialise`, `default` | `decide`: the same two functions as the cover check, so the two cannot disagree |
| 2 | T with `kids`, `number nodes`; the symbols, with the `body` of each (source, inline operation, runtime entry) | `class of`, `rhs of` |
| 2 | M with `fold body`, its verifier, **`live after`** (for each point, the variables used after it) and **`recursion shape`** (for a function that calls itself: which parameter counts, which is state, how many times it runs) and **`round costs`** (what a round pays beyond its work: 16) | `place counts` and `entry and round` here; the driver, for `ridgunc steps`; the slots and the jump of a tail call in stage 9 |
| 2 | `common/repr` (which values are counted) | `rhs of`, `place counts` |

**Files of types of `middle/lower`:** `environs`; `holding`; `matching`; `mir`; `mprogram`.

**Files of types of `middle/opt`:** `callgraph`; `handling`; `opening`; `rangefacts`; `rangeshape`; `roundseen`; `rowways`; `slotting`; `turnlines`; `viewing`.

**Shared inside `middle/lower`:** `arm jump`; `choice read`; `handed on`; `join at`; `joins written`; `parts read`; `with exit`.

**Shared inside `middle/opt`:** `entry again`; `functions quiet`; `range faults`; `rhs work`; `rooms of`; `simplify function`; `spares places`.

## 4. The trees
Two knots in stage 7: `lower node`, over the expressions of T, and `tree code`, over the decision (a
child's code needs the path its parent writes on the way down, so no fold carries it). `L` marks a
leaf. The rest of the code is handed to each step (`Goes`), for the code of a step encloses what
follows it. The eight steps of a value stand in the line in their order, which matters. Until
2026-12-27 the tree drew a value as two steps and the 22 joins of the stage stood in a file of
leaves (E1007).
```
lower program                            line: catalog of · record layouts L · words of L · step waits · sources told L · known steps L → each function: lowered fn, told line places L (12) and line steps L → program of L → crossed program L
└─ lowered fn                            beside, joined by flat: each unit of units of L: lower unit · idem wrappers · value units L · each function value its nodes make: partial unit L · reference unit L · pack unit L
   ├─ idem wrappers                      choose on is idem L: idem wrapper L, or nothing
   └─ lower unit                         line: unit begun L → unit code → unit made L
      └─ unit code                       choose on unit form L: lower node ⟲, or taken apart and then lower node ⟲

lower node ⟲                             line: lines due L → lines computed → node lowered, or line given back where the node only names a line
├─ lines computed                        choose on whether a line has its place before the node: none, the node; some, over par layers L, handed on from before node L: layer lowered; then the node, after lines L
│  └─ layer lowered                      choose on the layer: one line, line begins L around lower node ⟲, bound by; several, lines handed L around each of lines given L: line bound
│     └─ line bound                      line: pattern bound
├─ line given back                       choose on known of line L: held on some ways and not on others, mark asked L (held, node lowered; not, lower node ⟲ of the line, the last thing done there); else lower node ⟲ of the line
└─ node lowered                          choose on node class L
   ├─ NodeAtom: deliver L
   ├─ NodeValue: value lowered
   │  └─ value lowered                   line: parts in order → opened L → packed L → defaulted L → crossed L → waits given L → library tupled L → kept read L → delivered L
   │     └─ parts in order               each part, handed on: lower node ⟲
   ├─ NodeSeq: lower node ⟲ · lower node ⟲  the first, then the second
   ├─ NodeBind: bound by                 around lower node ⟲ the value; inside it lower node ⟲ the rest
   │  └─ bound by                        choose by left or bound L: the rest, or pattern bound
   │     └─ pattern bound                choose on the kind of pattern: a name held (set held L), nothing, or taken apart
   │        └─ taken apart               line: patterns arm L → choice read L → join at L → the rest in that join, written by joins written L (arm params L, arm entered L) → tree code ⟲
   ├─ NodeAssign: set held L             between lower node ⟲ the value and lower node ⟲ the rest
   ├─ NodeChoice: lower match            after parts in order of what is chosen on
   │  └─ lower match                     with exit L around with values
   │     └─ with values                  values kept L around arm joins
   │        └─ arm joins                 line: choice read L → tree code ⟲, each row going to arm at L → fold the arms around it: arm join
   │           └─ arm join               line: arm params L → arm entered L → lower node ⟲ the result, in the join of arm at L written by joins written L
   ├─ NodeDecided: decided code          after lower node ⟲ the left operand
   │  └─ decided code                    with exit L around decided arms
   │     └─ decided arms                 beside: goes with L · lower node ⟲ the right operand
   ├─ NodePar: lower node ⟲              the result; the lines of the node stand before the nodes that are their places (lines computed)
   ├─ NodeScope: quota code              after lower node ⟲ its setting
   │  └─ quota code                      line: quota entered L → lower node ⟲ the body → quota left L
   └─ NodeUnread: node unread L

tree code ⟲                              choose on the decision
├─ Leaf: arm jump L
├─ Guard: guarded
│  └─ guarded                            choose on guarding L: arm jump L, or condition asked, for one way of several before a join of the rows below (join at L with lines unknown L, jump to L, joins written L, places of way L, first branched L)
│     └─ condition asked                 line: locals bound L → lower node ⟲ the condition → arm jump L
├─ Test: case of, other emitted          each case, then the rest (last branched L)
│  ├─ case of                            line: branched L → told test L → parts read L around tree code ⟲
│  └─ other emitted                      tree code ⟲ where the choice has a rest
└─ Expand: parts read L                  around tree code ⟲

optimise                                       fold over m passes: each pass makes of the program the next
└─ m passes                                    line: passes begun · passes opening · passes ended, the line of stage 8 as data: 18 passes, each a name that is printed and what it makes of a program
   ├─ passes begun                             line: kinds written L → variants run L → simplified program L → group code laned
   │  └─ group code laned                      each function: worked loops
   │     └─ worked loops                       choose on has loops L: line: fresh loops L → joined loops L → once loops L → laned fn L → simplify function
   ├─ passes opening                           line: open all → groups read → waits answered L → versions given L around turn possible L → bounded rounds L → wide turns L → open all → groups read
   │  ├─ open all                              line: reached numbers L → functions adopted L → round walked until stable by the functions lost → kept program L
   │  │  └─ round walked                       line: round begun L → next asked L and asks answered, until done → reached numbers L → round closed L
   │  │     └─ asks answered                   choose on what the walk asks
   │  │        ├─ AskParts:                    line: call parts L → parts entered L
   │  │        ├─ AskSlots:                    line: slots found L → slots entered L
   │  │        ├─ AskSites:                    line: sites known L → sites entered L
   │  │        ├─ AskCopies:                   line: sites copied L → copies entered L
   │  │        ├─ AskOpened: function settled  until done: calls opened L → body settled → calls renewed; then body renewed L
   │  │        │  ├─ calls renewed             choose on calls left L
   │  │        │  └─ body settled              until done: simplify function → joins renewed
   │  │        │     └─ joins renewed          choose on joins parted L
   │  │        ├─ AskLoop: body turned         choose on range as loop L, then on stretched L; then loop entered L
   │  │        └─ AskNothing:                  the walk has ended
   │  └─ groups read                           each function: groups in
   │     └─ groups in                          choose on rows taken L: simplify function
   └─ passes ended                             line: forms sent back L → group code laned → joins for ways → guarded program L → fused program L → reached program L → owned program
      ├─ joins for ways                        choose on copy room L: none, the program; some, line: written for ways L → each function: copies settled (on ways of fn L) → ways kept L   (16, R27)
      │  └─ copies settled                     choose on the function as written: a function, body settled; none, the function as it was
      └─ owned program                         line: lists owned L → modes of L, by rooms asked → each function: reads alone L → calls lent L → program taking L → modes of L, by rooms of L → each function: counted function L → known owners → modes told L (with lists named L)
         ├─ rooms asked                        line: rooms of L · rooms owned L
         └─ known owners                       line: owners L → each function: blocks chosen (then program again)
            └─ blocks chosen                   line: unasked L → blocks wanted L → run reused L (then tails written)

optimised faults                           each function, joined by flat: m faults of the form (verify m · variables left L · comparisons left L · real faults L · callees missing L · known callers L · range faults L, said by range fault text L) · m faults of the holders (owned faults L · mode faults L, given the claims by claims found L)   (with callers otherwise L, functions quiet L, handles given L, named items L, spares places L, handles named L)
```

**The line of stage 8 is data** (2026-12-30, 1.1.70.3; decided by the design session). `m passes` gives
the passes in their order, each an `MPass`: a name, which is printed and which no condition reads, and a
function from a program to a program. `optimise` is the fold over that list and nothing else. The reason is
the verifier: 06 asks `verify m` after each pass in the test build, and until this date nothing could ask
it, since the line was a chain of calls inside two functions (`optimise` and `open calls`, with
`opened program` under it; both are gone, their steps are rows). A test folds the same list and asks the
verifier after each row, over programs of which each row changes one at least; a row that changes none is
named there. A build pays nothing. Two rows have steps of their own that are no passes over the program:
`open all` answers one ask of its walk at a time, over functions, and `owned program` shares what its steps
asked between them; a fault inside either is said at its end. Not chosen: the verifier in
`dump --stage 8`, which the cases of growth measure; a flag of the build that asks it, since no flag
changes what is built (law 7).

**What a verifier gives** (2026-12-27, FINDINGS E1018). `verify n` and `verify t` give a `Diag` at
the node, since N and T hold a `Span` at each node. M holds none: a place says the number of a
node, not where it is written. So `verify m` gives texts that name the function and the place by
its number, and `m faults` makes of each an internal error at the declaration of the function.
The two shapes follow from what the types hold. Not chosen: spans carried in M to stage 9, for
internal errors alone.

## 5. The combiners, as compiled
```ridgun
fn :: optimise MProgram RTarget => MProgram
      optimise p tg =  (m passes tg) fold (q pass => (mps_run pass) q) p

fn :: modes Program => Modes
      modes p       =  calls of p -> components -> settle over (all borrowed p) with mode step by owned count

fn :: counted function MFn Modes => MFn
      counted function f   m     =  live after f -> (live => place counts f live m) -> take parts -> cancel

fn :: known owners Program Modes => Program
      known owners p       m     =  owners p m -> (o => each f => blocks chosen f o)

fn :: blocks chosen MFn Owners => MFn
      blocks chosen f   o      =  f -> (g => unasked g o) -> blocks wanted -> run reused -> tails written
```
`own` is two rounds over the functions with the tables of the owners between them: the choice of
a block reads what has one owner (16 R13, *The choice of a block reads the owners*; 2026-12-28,
FINDINGS E1042). `known owners` is the second round and a join: its leaf is `owners`.
The joining of `fuse loops`, of the two rounds of `own`, and `round costs` are in 16 §2, as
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
| `arm jump` | the join each way of an arm has on this path (a function `ArmWay => JoinAt`), the way of each row with what its patterns bind (`WayCode`), a row reached | the jump to the join of its arm, with the atoms its patterns bind | — |
| `guarding` | a row | that it asks nothing, or its condition with what it binds, alone or one way of several | lowers the condition |
| `parts read` | a value, its head, the code inside | each part read, then that code | — |
| `told test` | a test, its head | the test as the type of the value has it told | — |
| `par layers` | the steps of the lines whose work is known, the `\|\|` lines | them in layers, by what each reads and not by the order written; in a layer, the lines with a count that together are within one stretch each alone, to be computed where it stands, and the rest together, to be offered (16, R15) | guesses the work of a line with no count |
| `known steps` (`weighing`) | the graph of calls, how values are held | the steps of every function whose work its form says, among those the `\|\|` lines of the program reach, callees first; none for one that comes back to itself, and of the others nobody asks, so a program with no line weighs nothing | counts a round, a function given, a text, a list, a tensor or what may wait |
| `line steps` (`weighing`) | those steps, a function of T | the steps of each of its `\|\|` lines whose work is known, by the number of the line | gives a count to a line it cannot weigh |
| `lines handed`, `lines given` | a layer of several lines | the one call that runs them; each line with the atom of its result | binds a result |
| `lines due` | the environment, where the value of a node goes, the node | what stands before the node: the `\|\|` lines whose place is that node (05, the place of each `\|\|` line) and that are not computed on the way here, each once. Where the function gives back the name of the line that runs last and alone, that line is the value given back and no line before it (`\|\| f x -> r`, then `r`, is `f x`: nothing after reads the name), so a call there is in tail position (06) | computes one |
| `lines unknown` | the environment, some lines | those of them not computed on the way here | — |
| `known of line` | the environment, a line | what is known of the line where the code stands: computed on every way, or held on some and not on others with the place of its mark; nothing when no way computed it | — |
| `layers asked` | the environment, the layers of lines due | the layers as they run where the code stands: a line held or not is asked by itself, whatever it would have been offered with | — |
| `line begins` | the environment, a line, its mark or none, the code after, how the line is computed | the line computed and the code after; with a mark, asked by it, and both ways in one join | computes nothing itself |
| `mark asked` | the environment, a line, the place of its mark, the code where it is held, the code where it is not | the choice on the mark: the first given what is known there, the second | computes the line |
| `read behind` | the table of the places, a node | the lines the code after that node may read (`JoinLines`) | — |
| `before node` | the environment, a node | the environment of the code of the lines before it: its path goes through them | — |
| `after lines` | the environment before the lines, the lines, the one after their code | the latter on the path of the former, with the lines known computed | — |
| `join at` | the environment, a label, a node, the locals and the lines its code reads | the join (`JoinAt`): its label made here once with the path, so every jump to it holds the same one | writes it |
| `arm at` | the environment, a choice, the number of an arm, the arm | the join of that arm, with the lines its result reads that are not computed yet | — |
| `jump to` | a join, the atoms given, the environment | the jump, with the locals the join takes and its lines computed on this way; the label says which those are (`WithLines`) | computes a line |
| `joins written` | a join, its parameters, the environment, its code, the code that jumps to it | that code with the join written once for each set of lines its jumps come with (06): as many versions as sets that reach it, and no test when the program runs | writes a version no jump comes to |
| `quota entered`, `quota left` | a quota, its setting or its body's value | the call that begins it, around the body; the call that ends it, and the quota's value | lowers the body |
| `values kept` | the values chosen on, the arms, the choice | the values made one tuple first, where a pattern names them all | — |
| `with exit` | where the value goes, the node, what is written inside | one way out: code that follows is a join, written once; a place is gone to as it is | copies the rest |
| `goes with` | where the value goes, an atom | the way there | makes a join |
| `places of way`, `first branched`, `last branched`, `branched` | a code or a place on the path | the same on the path of its own way, so a label and a place are bound once | — |
| `partial unit`, `reference unit`, `pack unit` | a node that makes a function value: too few arguments given, a name used as a value, an agent | the function that value runs, when the node is such a one | lowers a body |
| `delivered` | where the value goes, a node, its atoms | its right-hand side made (`rhs of`) and given on; a function value applied as its type says | — |
| `value units` | a function of T | the second entry of an operation reached as a value | lowers a body |
| `crossed program` | the program of M | it with each real crossed between its 64 bits and a block where 03 §7 says | — |
| `sources told` | the rows, the sources, the functions | the text of each file that holds a call told its place | reads a file no such call is in |
| `is idem`, `variant places` | the rows, a function | whether its results are kept; its variants for a processor, in the order written | — |
| `handed on`, `atoms handed on` | things in order, what follows the last | each given what follows it as code; the second gives the rest the atom of each | — |
| `node unread` | a node with no type | the stop that says so, an internal error with its place | — |
| `locals bound` | what is known, what a way binds | the same with those locals held | writes code |
| `stop unmatched`, `stop unread` | nothing | the stop when no clause matches; the stop of a test with no value | — |
| `idem wrapper` | a symbol marked `idem` | the function that looks its arguments up, and calls and stores when they are new (FR-COMP-035) | — |
| `kinds written` (`instancing`) | the program | it with a copy of each function for each set of kinds it is called with, and nothing its roots do not reach; the functions in the order written, then the copies as met | changes what a function computes |
| `variables left` (`instancing`) | a function of M | a fault for each variable of its signature that a type of it still names: none is left after `kinds written` (16, R17 and R25) | speaks of a comparison that hangs on a variable: that is a row, not a type |
| `variants run`, `versions given`, `waits answered` (`chosen`) | the program, the target | only the variants the target may run (FR-COMP-034 points 4 and 8); each function as its versions for the sets of the target, with the copies a version calls; the answer to each question whether a function may wait (16 R15) | reads the machine that builds |
| `simplified program`, `simplify function` (`identities`) | the program (and one function) | the values the build knows and those nobody reads taken out, until none is left; the meaning kept | takes a choice: any pass may ask it (§3) |
| `rows taken` (`identities`) | a function | it with each read of rows of a region a map goes along as the lanes of that row; nothing when it reads none | — |
| `answered` (`identities`) | a kind of question, a type | whether the question has one answer for every value of the type | — |
| `has loops`, `fresh loops`, `joined loops`, `once loops`, `laned fn` (`loops`) | a function | whether it repeats; a loop whose one output is a tensor made for it making that tensor itself (16 R16); two loops in a row over one space as one, when each read or write of a tensor the other writes is at the element in hand (FR-COMP-031 points 6, 7, 16); each value of a loop made once; a loop over a group of 1 to 64 elements as operations on lanes (FR-COMP-034 points 10, 11) | joins loops over two spaces; changes the order in which elements are written |
| `copy room` (`forways`) | the program, the target | what the copies of the code of joins are decided with (the most a function may grow, what stands around each join, the functions that repeat), or nothing for a program no join of which takes a mark | changes the program |
| `written for ways` (`forways`) | that room, the program | the functions with the code of their joins that take the mark of a `||` line written once for each way, where that pays and fits (16 R27), by number; and, for each function with joins whose copies pay and do not fit, how many | writes a copy that does not fit; leaves a join out for want of room and does not count it |
| `ways of fn` (`forways`) | what `written for ways` gave, the program, a function | that function as written for its ways, or nothing when it stays as it was | — |
| `ways kept` (`forways`) | the program, what `written for ways` gave | the program with the count of the joins left for want of room, by function, which `ridgunc steps` prints (01 A5) | changes a function |
| `room given` (`specialising`) | the program, the memory the build was given | the program with that memory and the count of its own statements, which the sum of the copies begins at (16 R7) | — |
| `guarded program`, `forms sent back`, `unmet put` (`loops`) | the program | a write at the elements of a tensor made apart and then copied where the loop reads another place of it (16 R6, R10, R13); a copy made for forms whose round is still a round sent back to the function it was made from; a function put under its name when the program has none | — |
| `bounded rounds` (`bounding`) | the program | it with the looks at the clock and the bounds its rounds share taken out of them | changes how often a bound is asked beyond what the rule of 16 gives |
| `wide turns`, `turn possible` (`turns`) | the program, the target (a round, a set) | each round of a version as a turn of several rows where the set has the wider forms (16 R18), with the copies its turns call; whether a round takes such a turn | — |
| `fused program` (`rounds`) | the program | each function that calls itself last as an entry and a round (16 R12) | changes a function that calls itself elsewhere |
| `slots found`, `sites known`, `sites copied` (`specialising`) | the program, the slots, a function | the slots of some functions added to those of the functions they hand to; whether a function has a known site of a kind; the program with those sites sent to their copies | makes a copy for a value a function already stands in |
| `range as loop`, `range left` (`ranges`) | the program, a round | the round as a loop, when it has no way out but its count and its last gives a value every round has, or nothing; the function whose round goes on when what the loop asks does not hold | — |
| `stretched` (`stretches`) | the program, a round | the round asking its ways out once a stretch, with the round of a stretch; or nothing | changes what a way out gives |
| `lists owned`, `lists named`, `rooms owned`, `program taking` (`taking`) | the program | the parameters each function is to own so that its callers give the list up, by number and by name; those it is to own though it keeps nothing of them; the program with the lists at their last use given up to the functions that go over them (16 R21) | takes a list that has another holder |
| `rooms of`, `modes told` (`counts`) | the program, which parameters a function writes a new value in the place of | how each parameter of each function is given, lent or owned: returned, stored, captured, written in place, or given to an owned parameter; the program with those modes, by which its code is written and verified | loops outside `settle over` |
| `reads alone` (`counts`) | the program, the modes, a function | the function with its reads settled, where the modes say what takes a value to change it, and with a name of its own for each value (`places apart`), by which what is known of a value is kept from here on | counts a holder |
| `calls lent` (`lending`) | the program, the rooms | each call that keeps a value lending it, loop by loop, callers first | lends a value the call gives up |
| `counted function` (`counts`) | the program, the modes, a function | the function with its holders counted, `Inc` and `Dec` by rule 4 of 06, and its values taken apart at their last use; an `Inc` and a `Dec` with nothing between that can free removed: the one home of FR-COMP-002 | chooses a block; is helped by any other stage |
| `owners` (`holders`) | the program, the modes | which parameters, joins and results have one holder at every place that gives them (16 R13), each function walked once | says so of a function reached as a value; guesses: where it is not known the count is read |
| `unasked` (`holders`) | the owners, a function | the function with each value let go marked where it has one owner | marks what the table does not bear out |
| `blocks wanted` (`counts`) | what the code of each join around wants, what each value is made as where known, a body | the body with each block that is of use bound to a place, and what it wants of each size | binds a block no later value wants |
| `run reused` (`counts`) | a body with what it wants | the body with each value made in the best known of the blocks that wait, and the others let go | asks who has one owner |
| `claims found` (`holders`) | the program, the modes | the claims on parameters and results, as the solver found them | judges any of them (`owned faults` does) |
| `owned faults`, `mode faults` (`counts`) | the program, the modes, the claims, a function | what breaks the balance of the counts in it; each claim that does not hold where it is justified and each mark on a value that may have more holders than one (16 R13); every place of a call for which the function called has no mode | repairs; works the modes out again from the code; believes the solver |
| `asked alone` (`entering`) | the program of M | the names of the functions that know what their entry asked, that one call alone comes to, that call standing in an entry which does nothing else in the program: it knows nothing itself, names no other function and calls no value | joins two functions (stage 9 does, 14) |
| `callers otherwise`, `known callers` (`proving`) | the program (a function) | each function that knows what its entry asked with each caller that says less; for one function, those callers as faults (16 R19) | — |
| `handles given`, `handles named`, `functions quiet` (`sparing`) | the program (a name) | the items a function is given; the parameters at which each is given a handle of a range; the functions that do nothing a program can see, nor any they reach | — |
| `spares places` (`sparing`) | the program, the functions that are quiet, a name | whether that function leaves every place of a block it is given as it was | — |
| `range faults`, `range fault text` (`owning`) | those facts, a function | every item of a range taken once, none twice, each range ended on every way, no handle outliving its range: what breaks it, and its text with the names of the program | repairs |
| `functions adopted` | the program, the functions its roots reach | what is known of each before the first round; all of them wait | asks the graph |
| `round begun` | the walks | a round before its first step: one group of all functions, not asked of the graph yet | works a function |
| `next asked` | the walk | the walk gone on as far as its own tables carry it, and what it asks then (`WalkAsk`), with all the pass needs | calls a pass; reads a body |
| `parts entered` | the group asked, its parts in the order of those called first | the groups of those parts on the stack, and what was asked of the graph counted | works out a part |
| `slots entered` | the functions asked, the slots found | those slots known, and each function left to tell what it now is | finds a slot |
| `sites entered` | a function, the kind of site, whether it has one | that function to be sent; or whole, with those it held left to be tried | reads its sites |
| `copies entered` | a function, the kind, the program with its sites sent | that program; the function waits again behind the copies its body now names | makes a copy |
| `body renewed` | a function, its body | the rows of that body in the place of the old; the functions it now names wait when they are new | changes the body |
| `loop entered` | a function, itself as a loop or a stretch with its program, or nothing | that, or the walk as it was | asks whether it is a loop |
| `round closed` | the walks, the functions the roots reach | what nothing reaches forgotten, and counted | asks what is reached |
| `kept program` | the walks | the program of the functions known, with its counts | changes a function |
| `joins parted` | a function | it with each join parted that takes apart a value a way to it builds; nothing when no body changes | changes what is computed |
| `real faults` (`reals`) | the names, the program, a function of M | each place where it holds a real one way and gives it the other: an atom, the value of a statement, the arguments of a jump, the value given back | mends one |
| `callees missing` (`counts`) | the names, the program, a function of M | each name the function calls, or makes a value of, that the program does not have, with the function | mends one; leaves it for the link to say |
| `one for each code` (`alike`) | the program of M | it with one function for each code its functions have, and each call naming the one that stands | joins two functions that differ in anything but the name and the names of places: the function is compared whole, the set of features it is written for with it (03, `MFn`) |

**Operations of types that a join asks** (2026-12-27). Each had a row here while its file held leaves too; the file is one of types now (09 §9), so its contract is its header in the code. What each takes and gives, as the row said it:
- `program again` (middle/lower/mprogram): takes a program, its functions; gives the program with those functions.
- `tails written` (middle/lower/mir): takes a body; gives it with each call that is its last act written as such.
- `arm params` (middle/lower/environs): takes an arm; gives the parameters of its join; what its code knows of them.
- `arm entered` (middle/lower/environs): takes an arm; gives the parameters of its join; what its code knows of them.
- `words of` (middle/lower/holding): takes the rows, the signatures; gives which types are held as a word and which are counted.
- `real parts` (middle/lower/holding): takes the signatures, those words; gives for each constructor with a real, which of its parts are one.
- `program of` (middle/lower/mprogram): takes the functions, the names, the parts that are reals; gives the program of M.
- `set held` (middle/lower/environs): takes what is known, a local, an atom; gives the same with the local held by the atom.
- `pathed` (middle/lower/mir): takes a row; a path and a label; gives the number of its arm; the label as that path has it.
- `rows of names` (middle/opt/callgraph): takes the program, the rows of its functions; gives the rows of every function; the components of the graph of calls among some rows, those called first; the functions the roots reach, and the program with only those, the order of the rest kept.
- `call parts` (middle/opt/callgraph): takes the program, the rows of its functions; gives the rows of every function; the components of the graph of calls among some rows, those called first; the functions the roots reach, and the program with only those, the order of the rest kept.
- `reached numbers` (middle/opt/callgraph): takes the program, the rows of its functions; gives the rows of every function; the components of the graph of calls among some rows, those called first; the functions the roots reach, and the program with only those, the order of the rest kept.
- `reached program` (middle/opt/callgraph): takes the program, the rows of its functions; gives the rows of every function; the components of the graph of calls among some rows, those called first; the functions the roots reach, and the program with only those, the order of the rest kept.
- `modes of` (middle/opt/handling): takes the program, which parameters a function writes a new value in the place of; gives how each parameter of each function is given, lent or owned: returned, stored, captured, written in place, or given to an owned parameter; the program with those modes, by which its code is written and verified.
- `named items` (middle/opt/rangefacts): takes the program (a name); gives the items a function is given; the parameters at which each is given a handle of a range; the functions that do nothing a program can see, nor any they reach.
- `calls opened` (middle/opt/opening): takes the program, what may be opened, a function; gives the function with each call opened of a function that may be: its body in the place of the call, its `Ret` a jump to a join at the call.
- `calls left` (middle/opt/opening): takes the program, what may be opened, a function; gives whether it still calls one that may be opened.

**The walk of `open all` (2026-12-27).** It is an order (which function is worked next) and the
work on one function. Until this date the second was called from inside the first: the order
stood in a file of leaves (`walks`) and called nine passes of other files from there, so no join
said in which line they stand, and K3 could not hold. What the order asks next is now a value
(`WalkAsk`); the join `asks answered` does the work and hands the answer back; what the order
was at when it asked lies in its state (`WalkLeft`) and not in a recursion, so `open all` has no
knot. The order of the work is the one of before: the proof is the text of stage 8 the same to
the byte. `optimise` above is the line as built; until this date the tree drew it with four steps.

## 7. What the optimisation that follows adds

Not built in the series 1.1.70.x, and no part of the trees and of the contracts above until it is
(said 2026-12-30 by the design session, on the executor's word that the repairs of structure go
out first, as 1.1.70.x, and the steps of 16 R22 to R25 after them, whole). When they are built,
these lines take their places in section 4 and the row its place in section 6, in the same
change. Until then the rows of `m passes`, the line of `optimise`, and the line of `owned program` are as
section 4 has them; the steps below enter as rows of that list. The join written once (06) and the
copies of a join (16 R27) are in the same state: decided 2026-12-30, not built in 1.1.70.2; `joins written`
and `jump to` in section 6 say the lowering as built, one version of a join for each set of lines.

    m passes                                   line: kinds written L → variants run L → simplified program L → group code laned → calls handed L → the rows of passes opening → cycles opened → forms sent back L → group code laned → joins for ways → guarded program L → fused program L → entries opened → reached program L → parameters narrowed → owned program
    ├─ cycles opened                           line: calls offered, of offered cycles L → reached program L → callers joined   (16, R22 and R23)
    │  ├─ calls offered                        each function: offer taken; then program again L
    │  │  └─ offer taken                       choose on calls left L, the function itself not among those offered: calls opened L → body settled
    │  └─ callers joined                       over movers ordered L of called once L, lowest first: offer taken, the body put back by body replaced L
    ├─ entries opened                          line: offered made L, of the entries of rounds → calls offered   (16, R24)
    ├─ parameters narrowed                     line: rows of names L · reached apart L → narrowed program L → each function it changed: body settled, put back by body replaced L   (16, R25)
    └─ owned program                           line: lists owned L → modes of L, by rooms asked → each function: reads alone L → calls lent L → program taking L → takers opened → modes of L, by rooms of L → each function: counted function L → known owners → modes told L (with lists named L)
       ├─ takers opened                        choose on whether a call of what the taking of lists wrote is left (offered made L, calls left L): calls offered → modes of L, by rooms of L → each function: read again   (16, R24)
       │  └─ read again                        choose on whether the function is one of those that had such a call: reads alone L

| Function | Takes | Gives | Never |
|---|---|---|---|
| `narrowed program` (`narrowing`) | the program, the functions each one names, the functions something else than a call by name reaches | the program where each parameter of which a function reads one part is that part, read by every caller before the call; and the numbers of the functions whose body is another (16, R25) | touches a function that is a value or a root; a part of a `mut` field; a part that is there only after a test |

## 8. What working this out changed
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
  `specialise` inside `open calls`, `take parts` in `counted function`, and one more line in `mode step`.
- FR-COMP-047 points 14 to 16 are part of this stage too (16, R12 to R15): `as repeat` is
  `entry and round` and gives one function or two; `own` is two rounds, `counted function` and then `known owners`; `round costs`
  is an operation of M beside `recursion shape`. Their leaves and contracts are in 16 §2.
