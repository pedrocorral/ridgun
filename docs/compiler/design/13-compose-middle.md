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
One knot: `lower`, over the expressions of T. `L` marks a leaf.
```
lower program                              beside, joined by flat
├─ each function: plain function           map tree: plain form L → T.number nodes
├─ units                                   beside: each function: unit of function L · every lambda (sites, as lambda L): unit of lambda L
├─ each unit: lower unit                   line: lower ⟲ with KRet → function of L
│  └─ lower ⟲                              choose on class of L
│     ├─ Atom       deliver L
│     ├─ Value      in order → rhs of L → deliver L
│     ├─ Seq        lower ⟲ the first, handed: lower ⟲ the rest
│     ├─ Bind       lower ⟲ the value, handed: bind local L around lower ⟲ the rest
│     ├─ Assign     the same, with set local L
│     └─ Choice     in order (the matched values) → lower match
│        └─ lower match                    with exit L around: fold the arms (arm join L, lower ⟲ each result) around emit
│           └─ emit                        choose on the decision (made by decide L)
│              ├─ Leaf     jump to arm L
│              ├─ Test     switch of L, over emit of each case
│              └─ Guard    lower ⟲ the condition, handed: guard switch L
└─ each idem symbol: idem wrapper L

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
fn :: lower unit Piece Env => MFn
      lower unit u    env =  lower (code u) KRet env -> function of u

fn :: lower TExpr Goes Env => MBody
      lower e     k env =  (class of e) ->
        | Atom a          => deliver k (Use a) e
        | Value parts     => in order parts env (atoms => deliver k (rhs of e atoms env) e)
        | Seq a b         => lower a (KBind (v => lower b k env)) env
        | Bind l a b      => lower a (KBind (v => bind local l v (lower b k env))) env
        | Choice es arms  => in order es env (atoms => lower match e atoms arms k env)

fn :: in order [TExpr] Env ([MAtom] => MBody) => MBody
      in order []      _   rest               =  rest []
      in order (p:ps)  env rest               =  lower p (KBind (a => in order ps env (as => rest ([a] :: as)))) env

fn :: lower match TExpr [MAtom] [TExpr] Goes Env => MBody
      lower match e     atoms   arms    k env =
        with exit k e (kx => arms fold (inner arm => arm join arm (lower arm kx env) inner) (emit (decide e atoms) env))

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
| `plain form` | a node whose parts are plain | the same value written with `Let`, `Then`, `Call`, `Lambda`, `Match`: a `Par` is, for each group of lines that do not depend on each other, one call of the runtime's "run together" with a lambda for each line; a `Scope` is enter, the body bound, leave, the value; a `Let` that takes apart is a `Match` of one arm | lowers; lets a guess of cost change a value (01 A7) |
| `as lambda`, `unit of lambda`, `unit of function` | a node; a function | every lambda as a piece whose first parameters are its free locals, named by its place | lowers a body |
| `class of` | a node | its class, naming every kind of node of T | reads a name; lowers |
| `rhs of` | a value node, the atoms of its parts | one right-hand side: by the `body` of its symbol a `Call`, a `Prim` or a call of a runtime entry; a `Closure` when fewer arguments are given than its `Sig` wants, for a `Ref` and for a lambda; `Make`, `Part k` from the field's symbol, `Apply`, the form of a tensor by its type, `Loop` for an `Each`, what `Inject` and `Spread` ask | tests the name of a built-in; asks for a type that is not on the node; writes a memory operation |
| `deliver` | where the value goes, a right-hand side, the node | the `Let` of the node's variable and then: `Ret`, a `Jump`, or the rest. In `KRet` a call is a `TailCall` | exists twice |
| `bind local`, `set local` | a local, an atom, the rest | the local defined around the rest | — |
| `with exit` | where the value goes, the node, what to write inside | when the rest is code (`KBind`): a join that holds the rest once, and the inside told to jump there. Else the inside as it is | copies the rest |
| `decide` | a `Match` with the atoms of its values | the decision tree (Maranget 2008): a row of names only is a `Leaf`, or a `Guard` when it has a condition; else a `Test` on a column the first row tests | lowers; decides what a pattern matches |
| `jump to arm`, `switch of`, `guard switch`, `arm join` | a part of the decision; an arm | that piece of M | — |
| `function of` | a body, its piece | the `MFn` with the table of its variables and dense numbers | — |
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
