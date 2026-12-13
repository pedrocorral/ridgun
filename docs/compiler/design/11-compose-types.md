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

## 4. The tree
There is **no knot**: the recursion over N is in the general parts (`hand down`, `fold tree`), not in
a function of the stage. `L` marks a leaf.
```
type program                              each function, gather
└─ type function                          line: equations → solve → typed
   ├─ equations                           beside, joined by flat
   │  ├─ signature equations       L
   │  ├─ body equations                   line: hand down (sig result L, kid wants L) → each node → flat
   │  │  └─ node equations                beside, joined by flat
   │  │     ├─ value equations     L
   │  │     └─ kind equations      L      one clause for each kind of node
   │  └─ pattern equations         L      one clause for each kind of pattern
   ├─ solve                               line: fold step → settle → leftover L
   │  ├─ step                             choose on the kind of constraint
   │  │  ├─ Eq        Solve.unify
   │  │  ├─ In        in set       L
   │  │  ├─ Choose    narrow       L
   │  │  ├─ HasField  field of     L
   │  │  └─ Member    hold         L
   │  └─ settle                           until stable: defaulted → release held L
   │     └─ defaulted                     until stable: flow → default L
   │        └─ flow                       until stable: run → release open L
   │           └─ run                     until stable: round
   │              └─ round                line: Solve.take woken → fold step
   └─ typed                               fold tree: typed node L
```
`step` is shared by `solve` and `round`: it serves both and knows neither (09 §6).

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
| `pattern equations` | the function | for each pattern, the rule of its kind; a constructor pattern is a `Choose` like a call | reads an expression |
| `in set` | the solution, an `In` | bound: in the set, or a diagnostic that names the set. Unbound: the set is joined with the sets already on the unknown by their common part; one type left: bound; none: a diagnostic that names both sets; else waits | chooses among several types |
| `narrow` | the solution, a `Choose` | keeps the candidates that fit the arguments and the result (tried, then taken back). One left: writes it for the node, and states `Member` of each argument in its parameter, or `Spread` when one tuple stands for that many parameters. None: a diagnostic with the candidates and the types found. Several: waits | prefers by order of declaration, by tier or by name; applies a default |
| `field of` | the solution, a `HasField` | record known: the field of that type, or a diagnostic; unknown: waits | guesses a record from the name of the field |
| `hold` | the solution, a `Member` | The wanted is a union and the type had is one of its members, through nested unions: writes `Inject` for the node. The wanted is `()`, the place is `AsResult` and the type had is not `()`: writes `Drop` for the node. The type had is unknown and the wanted is a union: the type had is `In` the union and its members, and it waits. The wanted is unknown, and the type had is a member of some union or the place is `AsResult`: waits. Every other case: equal | is called by `unify`; converts a part of a type; this is the one home of unions (ADR-0039) and of `Drop` |
| `release open` | the solution | every `Member` that waits and whose wanted type is unknown becomes an equation: where no declared type is expected, the two must be one (ADR-0039 point 3) | touches a `Member` whose wanted type is known |
| `release held` | the solution | every `Member` that waits and whose type had is unknown becomes an equation: nothing asked for less than the type wanted | runs while a default can still apply |
| `default` | the solution | every unknown whose set holds `Int` becomes `Int` (ADR-0029 point 7) | any other default |
| `leftover` | the solution | the `Answer`; a diagnostic at the node of each constraint that still waits ("several declarations fit") and of each unknown still free; both become `TError` | binds anything else |
| `typed node` | a node, its parts already typed, the answer | the node of T: its type, the chosen symbol with its instantiation, and around it the conversions the answer has for this node | decides a conversion; unifies |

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
