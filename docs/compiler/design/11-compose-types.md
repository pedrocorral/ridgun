---
id: DESIGN-COMP-11
title: The composition of stage 5 — finding the types, worked out to the function
status: accepted
related: [ADR-0047, ADR-0029, ADR-0039, FR-COMP-030, FR-COMP-040, FR-COMP-042, DESIGN-COMP-STONE, DESIGN-COMP-05, DESIGN-COMP-09]
read_when: Before writing any function of the inference; before changing how a type, an overload or a conversion is found.
---
# 11 — Stage 5 composed: finding the types

This is `front/check/compose.ridgun` as a document. Its joining is compiled: `form/stage5.ridgun`
holds every combiner below over empty leaves and builds with `ridgunc check` (1.1.68).

## 1. The general rule the whole stage rests on
> **Every part of a function states what must hold between types. One solver makes all of it hold, or
> names the two types that cannot be one. The answer is written on every node.**

Stating and solving are apart. Stating makes every unknown, and an unknown is known **by its place**
(the node that asks for it). Solving makes none. So what is stated is a set, and **the order of the
code cannot change a type** (FR-COMP-042 point 2): not by care, but because nothing reads an order.

Everything the present checker treats as a case is that rule with other data:
| What is written | Why the rule already covers it |
|---|---|
| A whole number | `In`: its type is one of the number types (FR-COMP-016) |
| `a + b`, any operator | `Choose` over the rows of the table of operators (FR-COMP-030) |
| A name that several declarations share | `Choose` over those symbols |
| A call of one known function, a constructor, a built-in | `Choose` with one candidate: the same constraint |
| A field that several records have; a field of one record | `HasField` over those fields; one candidate is the same |
| A lambda given to a function | the lambda is wanted as the parameter's function type: an equation |
| The result of the signature reaches every branch | what is wanted of a node is handed to the parts that give its value |
| A value of a member where its union is declared (ADR-0039) | `Member`, the one constraint with a direction: it writes `Inject` |
| A value at the result of a function declared `()` (FR-COMP-014) | `Member` with `AsResult`: it writes `Drop` |
| A number where a union is declared | the union and its members are one more set on the unknown |
| Branches of two types and no declared type | a `Member` nobody fixed becomes an equation, and fails with both types named |
| A tuple given where several parameters are wanted | fitting the arguments of a candidate |
| `+` on two unknowns that nothing fixes | the one default (ADR-0029 point 7), applied when nothing else can move |
| An unknown nothing fixes | a diagnostic at its place: the unknown carries its node |

## 2. The types that pass inside the stage
```
type Meta       = At Int Int | OfLocal Local     -- unknown k of node n (0 is the node's own type); the type of a local
type Want       = Returned Type | Wanted Type | Free   -- what the place of a node asks: the result of a function; a declared place; nothing
type Place      = AsResult | AsOperand   -- `Result` is a type of the language, so it cannot be a constructor here
type Why        = …                              -- which rule stated it, for the message
type Candidate  = sym: Sym, params: [Type], rest: Maybe Type, result: Type   -- a Sig with its variables made unknowns of the node
type Constraint = Eq Type Type Why
                | In Type [Type] Why
                | Choose Int [Candidate] [Type] Type      -- node, candidates, arguments, result
                | HasField Int [Sym] Type Type            -- node, fields, record, result
                | Member Int Type Type Place              -- node, the type it has, the type wanted, which place wants it
type Answer     = types: Meta → Type, chosen: node → Sym with its instantiation, converts: node → Conversion
```
`Meta` replaces `Meta Int` of 03 §1: no counter exists, and a message about an unknown has its span.
Every node of N has a number `id`, dense in its function, given by the last leaf of stage 4.

## 3. The general parts it rests on
| Level | Part | Used here for |
|---|---|---|
| 1 | `each`, `gather`, `give`, `flat`, `beside` (`\|\|` lines), `fold`, `until stable … by` | every combiner |
| 1 | `hand down` (a value passed from each node to its parts); `fold tree` | what is wanted of each node; writing T from the leaves up |
| 2 | `Type` with its printer; `Sig` with `instantiate at` | every rule |
| 2 | N with `kids` and **`value parts`** (the parts of a node that give its value: the results of the arms of a `Match`, the rest of a `Let`) | handing down what is wanted. Lowering reads the same function for the last position of a body |
| 2 | The table of operators; the symbols (which type is a member of which union) | `Choose`; `Member` |
| 2 | T, its builders and its verifier | the output |

**The type with its operations, of this stage:** `Solve` (file `unify`), the unknowns bound so far:
`find`, `unify` (equality: six cases, no union, no name of a built-in), `mark` and `undo to` (to try
and take back), `wait on`, `take woken`, `progress` (how much is settled: the measure that ends the
loops).

**Files of types of `front/check`:** `captures`; `deeds`; `matrix`; `needing`; `offering`; `reaching`; `typed`; `unify`.

**Shared inside `front/check`:** `line places`; `own functions`; `still awaited`; `told ctors`.

## 4. The tree
There is **no knot**: the recursion over N is in the general parts (`hand down`, `fold tree`), not in
a function of the stage. `L` marks a leaf.
```
type program                              line: known of L → each function: checked in → gather   (with bodies read L and operators typed L, for what a function asks of the rows)
├─ checked in                             what type function says, retold as held by written holder L
└─ type function                          line: signature equations L · hand down (sig result L, kid wants L) and each node: node equations L · mutable equations L, joined by flat (with read algebras L, letter reads L) → solved → t written L (with algebra meant L, signature in error L)
   └─ solved                              line: asked now L (on fresh solve L, with fn sites L, signed letters L) → run → met last → settle → leftover L
      ├─ run                              until stable by progress L: round L
      ├─ met last                         line: same name equations L → posed L → fold: constraint met L
      └─ settle                           until stable by progress L: defaulted → release held L
         └─ defaulted                     until stable by progress L: flow → default L
            └─ flow                       until stable by progress L: run → release open L
```
The tree as built (2026-12-27, from the joins of `front/check/compose`). What a constraint does by
its kind (`Eq`: unify; `In`: `in set`; `Choose`: `narrow`; `HasField`: `field of`; `Member`:
`hold`) is the inside of `constraint met`, in `solve`, which the first fold and each round both
ask; what a node states by its kind (`value equations`, `kind equations`, the patterns) is the
inside of `node equations`; T is written by `t written`, one leaf. Until this date the tree drew
`equations`, `body equations`, `solve`, `step`, `round` and `typed` as joins, which no compose
file held. `type program` and `type function` still compute as they join (they bind what they
hand on and make two records): K2, owed with the rest of that rule.

## 5. The combiners, as compiled
```ridgun
fn :: type program [NFn] Symbols => Out [TFn]
      type program fs    syms    =  fs each (f => type function f syms) -> gather

fn :: type function NFn Symbols => Out TFn
      type function f   syms    =  equations f syms -> solve -> give (a => typed f a)

fn :: equations NFn Symbols => [Constraint]
      equations f   syms    =
        || signature equations f syms -> head
        || body equations f syms      -> nodes
        || pattern equations f        -> pats
        flat [head, nodes, pats]

fn :: body equations NFn Symbols => [Constraint]
      body equations f   syms    =
        hand down (body f) (sig result f syms) (n w => kid wants n w syms) ->
          each ((n w) => node equations n w syms) -> flat

fn :: node equations NExpr Want Symbols => [Constraint]
      node equations n     w    syms    =
        || value equations n w   -> flows
        || kind equations n syms -> rules
        flat [flows, rules]

fn :: solve [Constraint] => Out Answer
      solve cs           =  cs fold (s c => step s c) empty solve -> settle -> leftover

fn :: settle Solve => Solve
      settle s     =  s until stable (x => x -> defaulted -> release held) by progress

fn :: defaulted Solve => Solve
      defaulted s     =  s until stable (x => x -> flow -> default) by progress

fn :: flow Solve => Solve
      flow s     =  s until stable (x => x -> run -> release open) by progress

fn :: run Solve => Solve
      run s     =  s until stable round by progress
```
The nesting of `settle` is the whole of the "end of a function", and it is an order of rank, not of
the code. First, everything that follows from what is written (`run`). Then a `Member` whose wanted
type nobody declared is made equal (`release open`). Only when nothing of that is left, the default.
Only when no default is left, a `Member` whose type had is still unknown takes the type wanted
(`release held`). Each inner loop runs again after an outer step.

## 6. The leaves and their contracts
| Leaf | Takes | Gives | Never |
|---|---|---|---|
| `signature equations` | the function and its `Sig` | each parameter's local is its parameter type | reads the body |
| `sig result` | the function and its `Sig` | `Returned` its result | — |
| `kid wants` | a node, what is wanted of it, the symbols | what is wanted of each part: its `value parts` get the node's own want; an argument of a call with one candidate gets that parameter; the body of a lambda wanted as a function gets `Returned` that result; a condition gets `Bool`; a field's value gets the field's type; every other part is `Free` | looks inside a part; solves |
| `value equations` | a node and what is wanted of it | a node with value parts: equal to what is wanted, or, when `Free`, each value part equal to it. A node with none, and wanted: `Member` of what is wanted, with `AsResult` when it is `Returned` | knows the kind of a node beyond its `value parts` |
| `kind equations` | a node, the symbols | the rule of its kind (the table of 05): its unknowns, and what holds between its type and those of its parts | handles what is wanted; tests the name of a function or a built-in |
| `narrow` | the solution, a `Choose` | keeps the candidates that fit the arguments and the result (tried, then taken back). One left: writes it for the node, and states `Member` of each argument in its parameter, or `Spread` when one tuple stands for that many parameters. None: a diagnostic with the candidates and the types found. Several: waits | prefers by order of declaration, by tier or by name; applies a default |
| `field of` | the solution, a `HasField` | record known: the field of that type, or a diagnostic; unknown: waits | guesses a record from the name of the field |
| `hold` | the solution, a `Member` | The wanted is a union and the type had is one of its members, through nested unions: writes `Inject` for the node. The wanted is `()`, the place is `AsResult` and the type had is not `()`: writes `Drop` for the node. The type had is unknown and the wanted is a union: the type had is `In` the union and its members, and it waits. The wanted is unknown, and the type had is a member of some union or the place is `AsResult`: waits. Every other case: equal | is called by `unify`; converts a part of a type; this is the one home of unions (ADR-0039) and of `Drop` |
| `release open` | the solution | every `Member` that waits and whose wanted type is unknown becomes an equation: where no declared type is expected, the two must be one (ADR-0039 point 3) | touches a `Member` whose wanted type is known |
| `release held` | the solution | every `Member` that waits and whose type had is unknown becomes an equation: nothing asked for less than the type wanted | runs while a default can still apply |
| `default` | the solution | every unknown whose set holds `Int` becomes `Int` (ADR-0029 point 7) | any other default |
| `leftover` | the solution | the `Answer`; a diagnostic at the node of each constraint that still waits ("several declarations fit") and of each unknown still free; both become `TError` | binds anything else |
| `known of` (`givens`) | the rows, the signatures | in an `Out`, what stage 5 reads of the table: the types the language names, and the rows that act on them | reads a body |
| `operators typed` (`givens`) | the rows, the signatures | the rows of each operator, by the symbol it is read by, each with its type as its row signs it | chooses one |
| `read algebras` (`equations`) | whether a call is a contraction, what solving said of a name (or nothing yet), a body | what each node does to the axes, by its number | states an equation |
| `letter reads` (`equations`) | what is known, a body | the reads at letters each value makes, with their letters and types, so the axes read at one letter have one size before anything is solved (FR-COMP-031 point 2) | waits for the solving |
| `contraction called` (`equations`) | the rows, what is called | whether it is one of `@` | reads the name of a function: the row says |
| `node equations` (`equations`) | what is known, the algebras, the letter reads, a node and what is wanted of it | the constraints of that node: what is wanted of it and the rule of its kind (05); a name of two meanings holds those of each until its local is known (FR-COMP-031 point 16) | solves; reads another node |
| `mutable equations` (`equations`) | the nodes | a local that is set has one type, where its values meet | reads a local that is not set |
| `same name equations` (`equations`) | the nodes | a name that several patterns joined by `or` give has one type (FR-COMP-038) | — |
| `signed letters` (`equations`) | what is known, a function | the letters written for the variables of its signature, by number, for what is said | — |
| `fn sites` (`equations`) | what is known, a function | the place of every node, pattern, local and variable of a type written alone in the signature, with span and type | — |
| `constraint met` (`solve`) | what is known, the state, a posed constraint | the state after that constraint, by its kind: bound, narrowed, said, or left to wait | meets a second one; depends on who asks, the first fold or a round |
| `round` (`solve`) | the state, what is known | the constraints woken at the least node taken and each run, until none is left | defaults; releases a `Member` |
| `algebra meant` (`solve`) | the state, a node | whether the name read there is a product of the algebra of indices, once the solving has said it | decides it |

**Operations of types that a join asks** (2026-12-27). Each had a row here while its file held leaves too; the file is one of types now (09 §9), so its contract is its header in the code. What each takes and gives, as the row said it:
- `in set` (front/check/unify): takes the solution, an `In`; gives bound: in the set, or a diagnostic that names the set. Unbound: the set is joined with the sets already on the unknown by their common part; one type left: bound; none: a diagnostic that names both sets; else waits.
- `bodies read` (front/meaning/core): takes the functions of N; gives those whose bodies are read, by the number of their symbol.
- `written holder` (front/meaning/spelling): takes the names of the symbols, a symbol; gives the function as a diagnostic says what it stands in.
- `fresh solve` (front/check/unify): takes the types that make values, the notes, the sites, how names are written; gives the state of a group before its first equation.
- `asked now` (front/check/unify): takes the state, constraints; gives the state with them posed and woken, each run when its node is the least that has any.
- `posed` (front/check/unify): takes the state, constraints; gives them, each with the next number, and the state.
- `progress` (front/check/unify): takes the state; gives how much is settled: the unknowns bound, the choices made, the constraints set aside or said (the measure that ends each `until stable`).
- `t written` (front/check/typed): takes the answer, what is asked of the rows, the algebras, the function of N, whether its signature is in error; gives in an `Out`, the function of T: each node with its type, the symbol chosen with its instantiation, the conversions the answer has for it, and what the verifier finds.
- `signature in error`: front/meaning/sigs: its row is in 10.

## 7. What working this out changed
**In 05.** Stating is apart from solving, so the stating is a pure function of N and the symbols.
`infer` and `check` are not two functions: what a place wants is data (`Want`) handed down. `One` and
`Among` are one constraint. The end of a function is the nesting of `settle`.
**In 03.** A node of N has a number. A `Meta` is a place, not a counter.
**In 09.** A seventh shape, `beside`: several functions on the same value, joined — the `||` lines of
the language. `Out` gains `give`. The walk family gains `hand down`. `until stable` is told its
measure. And three facts of the language shape every combiner: the flowing value is the first
parameter (a pipe gives it there); a line that goes on ends in `->`; a combiner hands the other
arguments through a small lambda, because the language has no partial application.
**A new shared part.** `value parts` of N: one home for "which parts give the value of a node".

## 8. Decided here
- **Where a value becomes `()`.** Only at the result of a function whose result is `()`: a declared
  function, or a lambda wanted as a function type that gives `()` (FR-COMP-014). Not at a parameter,
  not at a field. The fact is data: `Returned` in `Want`, `AsResult` in `Member`.
- **A number written where a union is declared.** While a `Member` waits with a union wanted, the
  type had is one of the union and its members. Sets on one unknown are joined by their common part,
  so `3` where `Int | String` is declared is `Int`. The default runs before a held `Member` is made
  an equation, so `3` where `Int | Float | String` is declared is `Int` too.
- **No conversion inside a type.** A conversion is a node, so only a whole value is converted. A
  function that gives a member is not a function that gives the union; the diagnostic names both.
- **The arguments of a name that several declarations share** are typed with nothing wanted of them.
  Stating comes before choosing, so no declared type is expected there, and ADR-0039 point 3 holds as
  it is: branches of two members do not build; the diagnostic says to write the type.
- **A variable of a signature is fixed in its own body** (ADR-0029 point 1). The comparison run of
  the migration (08) lists every source that builds today only because the present checker does not
  hold this; they are corrected in that step.
