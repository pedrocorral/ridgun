---
id: DESIGN-COMP-05
title: Types and checks — one inference that gives the typed tree, and the checks that read it
status: accepted
related: [ADR-0047, ADR-0029, ADR-0009, ADR-0039, ADR-0040, ADR-0044, ADR-0041, FR-COMP-030, FR-COMP-037, FR-COMP-040, FR-COMP-042]
read_when: Before writing or changing how a type is found, how an overload is chosen, how patterns are checked for cover, or any analysis of what a function does.
---
# 05 — Stages 5 and 6: types and checks

## Stage 5 — inference (`front/check/type`, `unify`, `infer`, `typed`)
**In:** `Program N` and the symbols. **Out:** `Program T`, `[Diag]`.
There is **one** typing walk. It finishes ADR-0029 and ADR-0009: the checker asks nobody "do these two
agree"; it states equations, solves them, and writes the answer on every node.

### The solution
`Solve = binds: Loci Type, sizes: Loci Int, waiting: Loci [Constraint], said: KeyMap Int [Diag]`.
The first three tables are by the place of a `Meta`; `said` is by the place a diagnostic is said
at (the start of its span); none is by text. Every table is a persistent map: a solution is a
value, and the one before a step is still whole after it.
- A diagnostic is said once at a place: before one is added, those at its place are asked,
  and no others. (Until 2026-12-28 `Solve` held one list, `diags: [Diag]`, and "said once"
  went through all of it: n wrong lines in one function cost n squared, measured in the
  installed compiler as 2.47 times the instructions for twice the lines; FINDINGS E1049.) What
  was said leaves the stage in the order of the places, which is the order it is printed in
  (02).
- `fresh` gives a new `Meta`. `find t` follows bindings to the end; it reads and writes nothing.
  An unknown bound to an unknown is a union by size: each root keeps the size of its set and the
  smaller set is bound to the larger, so from any unknown to its root there are at most log n
  bindings, and no path is shortened. (Corrected 2026-12-30 on a reading of the requirements
  session: this text said that `find` shortens the path and that a trail undoes a try. The two
  together are wrong, since a path shortened during a try is not on the trail and would stay
  after the try is taken back. The code never did that; it is as said here.)
- `unify a b at why`: after `find` on both —
  1. the same `Meta`, or either is `TError`: done, silently;
  2. a `Meta` and a type: occurs check, bind, wake `waiting` of it; two `Meta`: the union by size;
  3. two `TCon` of the same symbol and the same number of arguments: unify the arguments;
  4. two `TFun`, two `TTuple`, two `TTensor`: part by part (shapes below);
  5. two `TVar` with the same number: done;
  6. anything else: one `Diag` at `at` that prints both types and `why`; nothing is bound.
  A different number of arguments is case 6, never "done". Unification is equality: it knows no
  union and no built-in by name.
- A constraint *tries* a unification on the solution in hand and keeps the result or the solution
  it had: to take a try back is to go on with the value from before it. There is no trail.

### Two directions
How this is composed is in `11-compose-types.md`: stating what must hold is apart from solving it.
`infer` and `check` below are not two functions: what a place wants is a value handed down to each
node, and each node states its equations. The rules of the table are the same.

`infer e` gives the type of `e`; `check e want` is told the type wanted. `check` is used wherever the
context knows the type: an argument (from the `Sig`), the body of a function (its result), the value
of a binding with a written type, the arms of a `Match` (all against one `Meta` made for the match),
the elements of a list (all against one `Meta`), a lambda against a `TFun` (its parameters get their
types before its body is read, so a lambda is typed in place, never by a lifted copy).
The default of `check e want` is `unify (infer e) want`, after the conversions below.

Rules by node of N:
| Node | Rule |
|---|---|
| `Lit` | a whole number: a `Meta` with the constraint `In` over the number types the language lets that literal have (FR-COMP-016, FR-COMP-030); a Real, a text, a Bool: its type |
| `Var l` | the type of the local, from `env: Loci Type` by its number |
| `Call (One s) args` | instantiate the `Sig` of `s` (each of its `vars` a fresh `Meta`); `check` each argument against its parameter; the type is the result |
| `Call (Among ss) args` | `infer` the arguments; add the constraint `Choose node ss args result` |
| `Apply f args` | `infer f`; unify with `TFun (metas) result`; `check` the arguments |
| `Lambda ps body` | parameters from the wanted `TFun`, or fresh; bind the patterns; `infer` the body |
| `Let p e rest` | `infer e`; `check pattern p` against it; then `rest` |
| `Match es arms` | `infer` each scrutinee; each arm: check its patterns against them, its condition against `Bool`, its result against the one `Meta` of the match |
| `Field e (AmongFields fs)` | `infer e`; constraint `HasField node fs type result` |
| `Tensor form parts` | by the form: an element read `a_ij` wants `TTensor elem shape` with as many dimensions as indices, gives `elem`; an expression over subscripts becomes `Each` (06) with its index space |
| `NError` | `TError` |
Inside the body of a function its own type variables are `TVar`: fixed, equal only to themselves.
(Today they are unknowns in their own body; a program that builds only because of that is wrong by
ADR-0029 and will be found by the comparison run of 08.)

### Constraints that wait
A constraint is stored in `waiting` under the `Meta`s it needs, and tried again when one is bound.
- `In meta types` — the literal classes and the operand classes of operators. Solved when the meta
  is bound (must be in the set, else a `Diag`).
- `Choose node candidates args result` — keep the candidates whose `Sig`, instantiated, unifies with
  the arguments and the result (each tried on the solution in hand, which is kept). One left: commit to it and write
  the symbol on the node. None: a `Diag` listing the candidates and the types found. Several: wait.
  Operators are this constraint over the rows of the operator table (FR-COMP-030: every pair of types
  has a defined result or a stated error).
  Functions of one name and several types are this constraint too (04, 3d; decided 2026-12-30: FR-COMP-005 point 3, the owner; not built in 1.1.70.2). In a function
  written for any type its own variables of type are fixed, so three things can be true of the
  candidates, and each has one answer:
  - one fits with the variables fixed (a declaration for any type; the row of an operator that takes
    any type): it is chosen now, as before this decision;
  - none fits with the variables fixed, and one at least would fit for some types of the variables:
    the call **waits for the copies** (below). It is no fault of the function;
  - none would fit for any type: a `Diag` now, listing the candidates and the types found.
  The rule is one for every candidate, a declaration of the sources or a row of the registry of
  operators, and no clause tells them apart: a program may add `op :: Vec + Vec` to the rows of
  `+`, so they stand mixed in any case. So `fn :: add T T => T` with `add a b = a + b`, refused
  before this decision, waits and is chosen in each copy; the copy for a type no row of `+` takes
  is the `Diag`, at the call that asked for it (the executor's reading, 2026-12-30; the design
  session's ruling: law 4, and the requirement speaks of functions and operators alike).
- `HasField node fields record result` — when the record type is known, the field of that type.
- `Member node have want` — the directed rule of ADR-0039. When `want` is a union and `have` is one of
  its members (through nested unions too): write `Inject member` on the node. When they are the same
  type: nothing. When `have` is still a `Meta`: wait. This is `hold`; it is never part of `unify`.

### The end of a function
The order is the nesting of `settle` in 11: everything that follows from what is written; then a
`Member` whose wanted type nobody declared becomes an equation; then the default; last, a `Member`
whose type had is still unknown takes the type wanted.

1. Run the waiting constraints until nothing changes.
2. Apply the **one** default (ADR-0029 point 7): a meta with `In` that holds `Int` becomes `Int`.
   Run the constraints again.
3. A constraint still waiting is a `Diag` at its node ("several declarations fit: …"). A `Meta` still
   free is a `Diag` at the node that made it ("the type of … is not determined"). Both become `TError`.
4. **Write T**: one walk copies N, puts `find` of each type on each node, replaces `Among` by the
   chosen symbol with its instantiation, and writes the conversions: `Inject`, `Spread` (a tuple given
   where several parameters are wanted: decided because the argument's type *is* a tuple and the `Sig`
   has that many parameters, not from the shape of the source), `Drop` (FR-COMP-040).
5. The verifier of T: no `Meta` anywhere; `TError` only where a `Diag` of this function has its span.

Functions are typed one at a time, in any order: every top-level function has a `Sig` from stage 3,
so no function needs another's body. The solution is thrown away after step 4; T keeps the answer.

**Shapes.** `Shape = Ranked [Dim] | AnyRank | RankMeta Meta`, `Dim = Fixed Int | DimVar Int | DimMeta Meta`.
Dimensions unify like types. An unknown size at build time is a `DimVar` of the signature, checked
at run time where the requirement says so.
A tensor type that writes no sizes (`Tensor[U8]`) has a rank the build does not know: `AnyRank`.
It is its own form, never the list of no sizes, which would be a rank of 0 and one value with two
meanings (01, D5). Only a written type makes an `AnyRank`.
A rank the solver has not found yet is a third thing, `RankMeta`: the result of an operation at
letters before its sizes are known, a tensor pattern, a read whose index shape is not known yet.
It is solved like a type: met with a `Ranked` or an `AnyRank` it becomes that, two of them become
one, and one left unbound at the end is as many axes as it is read with, else `AnyRank`. So no
unknown of a type is bound "through" another to carry a shape (`then shape`, `bound through`,
`sizeless joined` go).
The rule of a rank is that of the sizes (ASSUMPTIONS A187), by the same function where a rank is
the number of sizes:
- two written ranks that differ do not build;
- `AnyRank` joined with a written rank gives `AnyRank`: what is not known of one of them is not
  known of both. It does not succeed and forget;
- a value of `AnyRank` given where a rank is written is one check at that place (`Sized`), which
  stops the program with the line of FR-COMP-031 point 15 where the rank or a size differs; a
  value of a written rank given where none is written forgets its rank.

So a rank the type writes is true of the value, and M may carry it from the type (16, OPT-005).
Decided on 2026-12-21 by the design session (FINDINGS E513, E514): the list of no sizes joined
any written rank and asked nothing, so a function typed `Tensor[U8] => Tensor[U8 * 4 * 4]` that
gives back its parameter built, and a value of one rank was typed as another. `RankMeta` added
the same day: the list of no sizes also stood for a rank not found yet, which must be solved, where
a rank not written must stay not known; one form for both is how E514 built.

**Cost:** n log n in the size of the function: each `find` follows at most log n bindings (the
unions by size), each a read of a map; plus the tries of `Choose`, each bounded by its candidates.
**Replaces:** `check expr` and its 67 clauses; `agree`, `holds` and their 58 call sites; `readings`;
`collect poly binds`; `learned type`; `infer lifted`; the conversions between `RType` and `IType`; the
facts by name; first-branch and first-element typing; 20 clauses on the text of a callee (a built-in
has a `Sig` like any function; what is special about it is a column of its row).

## Stage 6 — checks (`front/check/cover`, `marks`, `safety`, `strictness`)
**In:** `Program T`. **Out:** `[Diag]` and `Facts`. No check changes T. Each is one function; they do
not depend on each other, so the driver may run them side by side.

### Cover (ADR-0040, ADR-0044)
For every `Match` of T. The matrix has one row for each arm and one column for each scrutinee; the
type of a column is on the node, never guessed.
- **Missing values** (Maranget's algorithm I): on the first column, collect the heads of the
  patterns. If they are every constructor of the column's type: for each constructor, *specialise* the
  matrix and recurse. Else: take the *default* matrix and recurse; a result is a witness with a
  constructor that is absent. An arm with a condition counts as not matching (only `otherwise` or no
  condition covers).
- **Useless arms** (algorithm U): arm `k` is useful if some value matches it and none of the
  unconditional arms before it. Not useful: a `Diag` at the arm (ADR-0044).
- The constructors of a type come from its symbol: the declared ones; `True`/`False`; empty and
  non-empty for a list; one for a tuple; for Int and String literals the set is open, so only a
  default row covers.
`specialise` and `default` live in `front/check/matrix` and are the same functions the lowering uses
to build decision trees (06): the two cannot disagree on what a pattern matches.

### Marks: what a function does (`marks`)
One call graph of the program is built from T (`Call`, `Ref`, closures made) and cut into strongly
connected components by `common/graph` (Tarjan), once. Each mark is a small lattice computed
bottom-up over the components; inside a component, after the marks of a function change, the
functions that call it are read again and no other (`settle over`; 01 A4). It ends: the lattice is
finite and the marks only grow. A function is read once and once more for each change of the marks
of a function it calls.
| Mark | Starts from | Used by |
|---|---|---|
| `acts` (FR-COMP-040) | built-ins whose row says so; a write to a `mut` field | the check "a line whose value nothing uses must do something" |
| `waits` | built-ins whose row says "may wait" | where an agent step may run (06); never a guess of cost |
| `writes p` for parameter `p` | an in-place write through `p`; passing `p` where the callee `writes` | parallel safety; FR-COMP-037 |
| `sends p` | passing `p` to a send built-in or to a callee that `sends` | use after send; the copy of ADR-0041 |
| `pure` | none of the above | `idem` (FR-COMP-035), reordering of `Par` |
The result is `Facts = by symbol: Loci Marks`. A fact about a value at one place (which copy way a
message takes, ADR-0041) is computed from the **type** on the node when the lowering needs it; it is
not stored by a key.

### Safety of `Par` and of sends (`safety`)
- For a `Par`: the binds form a graph by the locals each uses. A cycle among the binds is a `Diag`
  that names the locals of the cycle. A line may run on another thread, so no line uses a value
  of a mutable type, one that holds a `mut` field at any depth, nor a function that captured
  one (FR-COMP-037 point 4): a `Diag` at
  the value of the line. Nothing else of two lines is said here. What two lines do to one place
  (a tensor written in place, the outside) is judged by `meetings`, over the whole code the
  lines serve (below, the refusals). (Corrected 2026-12-30 on a reading of the
  requirements session. This text still said the rule from before 1.1.70.0: two binds with no
  path between them conflict when both reach one mutable place and one writes it. That rule
  refuses two lines used in two arms of one choice, which never run in one run of the code. The
  code has not had it since 1.1.70.0; it is as said here.)
- Use after send: a walk forward over the body with the set of locals already sent. At a `Match` the
  set after it is the union of the sets of its arms. A use of a sent local is a `Diag` at the use
  that points at the send.

### The place of each `||` line (`placing`)
(decided 2026-12-29 by the design session with the owner's yes; not built yet; FR-COMP-003, FR-COMP-047 point 17; for 1.1.70.0)

The module is `placing` and not `places`: a function may not begin with the name of a module it
imports (ADR-0028). Beside it stand `reaching` (how the code of one function is read, given the
marks) and `meetings` (the refusals).

From 1.1.70.0 a `||` line is a value with no fixed moment: it is computed once at most, between
the start of the code it serves and its first use, and not on a path that does not use it. No
stage is added and no type changes: `Par binds body` stays in N and T. This check gives one fact
by node, **the places of each bind**: where it is computed. Stage 7 reads it (06).

A place of a bind is a node that every path through it reads the bind at. One path may meet
several places of one bind: the first computes, and stage 7 knows at each which it is (06, the
joins). The walk, for each bind:
- a part with no use of the bind: no place;
- a choice is a chain of its conditions: a bind that a condition reads is placed before that
  condition, not before the choice. An arm that reads a bind its condition computed gets it;
- a conditional whose condition does not use it: the places in each branch that uses it;
- a sequence: the places inside each item that uses it. What comes after an item with several
  ways is a join (06);
- a lambda, a repetition, an expression that runs as one thing: before that node. So a bind is
  never computed again at each turn or each call;
- a quota (`with region`, `with timeout`): its setting is read before it; what its body reads is
  placed inside the body, and is no need of the quota as a whole. A line first used under a
  quota is computed under it, so its bytes and its time are the body's: no place crosses the
  entry of a quota. (Written 2026-12-30, as built in 1.1.70.0.)
- a group of lines inside the code (a block with `||` lines of its own): a line of it has no
  place before the code of its group begins. So what the node of a group needs says nothing of
  its own lines: it says what they read outside the group, for those are read with them. (Added
  2026-12-30 on the executor's reading. Without it a line of a block inside was computed before
  the block, where a name it reads may not be bound: FINDINGS E1221, in the code up to 1.1.70.1.)
A use by another bind counts at the places of that bind; the binds are taken users first, by the
graph `safety` builds. A bind with no place is not computed. Binds that every path from a place
reads are placed with it, so that they can run together; a bind that acts is never moved so: it
stays at its first use. A bind that reads the outside (the clock, a file, the network) is moved
only to the start of the expression that first needs it (below): it reads at its first use, for the outside may change by itself and its first use is the moment the
logic asks how the world is (the owner, 2026-12-30: FR-COMP-003 point 3, commit aac1a0c2; not
built in 1.1.70.2). So "touches the outside", by the marks and the rows of the built-ins, is the
one question that keeps a bind at its first use, and a bind that touches only what the program
holds may be computed at any moment of its stretch. Up to 1.1.70.2 only a bind that changes
something stays.
- **Binds needed at one point are placed together** (the owner, 2026-12-30: FR-COMP-003 point 3,
  AC2h). The point is the expression: the operands of an operator, the arguments of a call and
  the parts of a tuple are needed at once, and their order is no order in time. So a bind that
  reads the outside has its place before the expression whose every path reads it, with every
  other bind that expression reads on every path, and they begin together; one that reads the
  value of another waits for that one alone (06, *Agents, parallel lines, scopes*). A bind that
  acts, which stands alone in the code it serves, is placed by the same rule, with the binds of
  its expression that act on nothing. What still tells it from a bind that touches only
  what the program holds: it goes no further up than that expression, neither to the start of
  the code it serves nor over a statement before it, one inside an operand too: a need is two
  sets, what every path reads and what of it is read before any statement, and a statement
  passes up only the second of its first part. A part that may not run (an arm, the right
  operand of `and` and `or`) is an expression of its own. Nothing can stand between that needs
  an order: a line that reads the outside in code that changes it is refused.
  Whether the group is offered to other threads or computed where it stands is a choice of speed
  (`weighing`; 16 R15), which gives no count to what may wait, so such lines are offered.
  Until the owner's word this text took the strict reading, each at its own first use and one
  after the other, as the executor had written it; the design session let it stand and was
  wrong to.
- **A line that calls a function it is given** (decided 2026-12-30 by the design session on
  the executor's ASSUMPTIONS A247). Nothing in the function says whether the function given
  reads the clock. The question "touches the outside" is asked of what the line may call: for a
  parameter, of the functions the program gives it, which the flows of this stage gather for
  the whole program (the same that answer what a function given does, for the refusals). Where
  they do not say (a function offered to code outside the program, a function value that comes
  out of data), the answer is that it touches, and the line stays at its first use: right, or
  refuse (law 5). `|| f x -> a` and `|| f y -> b` needed at one point are computed together in
  either case; what the answer decides is whether they may be computed earlier, with binds
  needed further on. Not chosen: always at the first use (right, and it takes the overlap from
  every function that is given its work); a `Diag` at the call that gives a function that reads the
  outside (reading the outside is no fault); the choice in the copy made for each function
  given (16 R7: those copies are made in stage 8, after the joins of the lines are written).
  **The data it needs is not in the stage yet** (the executor's reading, 2026-12-30). What is
  there goes from a function up to its callers: its deed says what it does in terms of its own
  parameters (`DoneBy j`), each caller puts what it gives in that place, and each call is
  checked against what the lines of the function called forbid. The question here goes the
  other way, so it has its own table, **what a parameter is given**: for parameter j of
  function f, the join of what argument j does at every call of f in the program. A caller
  that hands on its own parameter i gives the row of its parameter i; the table is settled
  from the callers to the called, over the parts of the graph of calls, once (`settle over`,
  12). A row is "not known" where f is used as a value, where f can be called from outside
  the program, and where an argument is a function value that comes out of data. What a call
  gives is already worked out at each call; what is new is the settling downwards, and the
  deeds of the functions given, which are worked out today only for the functions the lines
  ask about. The rows asked are those of the parameters a `||` line calls and of the
  parameters handed on to them, so a program with no such line asks none. Until the table is
  built the strict form stands: such a line stays at its first use.
  As the executor wrote it the same day for the version after 1.1.70.2 (`params given`, in
  `marks`; read by nobody but it, not built): a row holds what the question asks and no more,
  the set of the parameters of a function that some call gives a function that touches the
  outside, and "not known" is in the set, being the same answer. The deeds asked did not have
  to grow: the functions given are reached already from those that give them.

(First written here, the same day, as "a sequence: before the first item that uses it". With two
items that each use the bind under a condition, that computed it on a path that uses it nowhere,
which FR-COMP-003 forbids.)

The same check says the refusals, with the marks of this stage (`acts`, `writes p`, what a
function given as a parameter does, the mutable places of `safety`) and with what the row of a
built-in says it reaches: nothing, a read of the outside, a change of the outside, a change of
what it is given. All these are the marks of this stage and the rows of the registry: no second
set of facts answers "does this call write".
1. Anything in the code the bind serves, other than its own value, changes what the bind reads,
   or reads or changes what the bind changes: before its first use or after it, on a path to a
   use or on none. Another bind of that code is such a thing, whether one uses the other or
   not. What a call changes is what the marks say of the function called, which hold for all
   it calls to any depth (*Marks*, above). Two things the marks cannot tell apart are one
   thing, and everything outside the program is one thing: so a bind that acts is refused
   where anything else in its code reads or changes the outside, and two binds that act are
   both refused. Two reads of the outside change nothing, so they are no conflict.
   *What is shown is a thing of its own* (the executor's A249, form accepted by the design
   session on 2026-12-30; the owner is asked and has not answered). Outside there are two
   things: `OutsideAll`, what a bind can read, and `OutsideSeen`, the order in which what is
   done is seen, which nothing reads back. A row that writes only to standard output or error
   (`ShowsOutside`: `echo`, `out`) writes the second; a row that changes the outside writes
   both; a row that reads it reads the first. So a bind that reads a file meets nothing in code
   that prints, and two binds that act meet on the order. It is a value of the row, carried by
   the deeds, and no condition on a name. A function given has its own demand, `NoShowAt`. What
   it does not see: standard output sent to a file that the same program reads. If the owner
   says no, the two rows change the outside as any other.

   **No path, no order and no moment is asked** (the owner, 2026-12-30: FR-COMP-003 point 3 with
   AC2d and AC2e, FR-COMP-037 point 6; not built in 1.1.70.2). A `||` line touches nothing that
   can change while the code it serves runs. That code is the whole function for a line at the
   column of its body, and the alternative or the expression for a line under one (the reading
   of "la función" by the requirements session, by which AC2g builds): in T, the body of its
   `Par` with the values of the other binds. So the refusal is a fact of sets, and nothing of
   it is a walk in the order the code runs:
   - what a piece of code touches is the sum of what its nodes touch (a store, the marks of a
     call, the row of a built-in): a table by thing of how many nodes read it and how many
     change it. One walk from the leaves makes the table of each `Par`, the smaller table put
     into the larger (01 A8);
   - a bind is asked with what its own value touches: of each thing it reads, whether the table
     of its code, less its own, has a change; of each thing it changes, whether that has a read
     or a change. So all the binds of a function cost what they touch, within n log n. A thing
     that may be one with others is asked against those too, as before.
   With `|| sum of t -> s`, `|| norm of t -> n`, then `write s`, a store into `t`, and `write
   (s + n)`, both lines are refused: the code stores into what they read. The place of a bind
   (above) stays a choice of speed between the start of its code and its first use; it never
   decided a value, and now nothing near it decides a refusal either.

   The owner keeps this refusal for the programmer and not for the program (2026-12-30, the
   same commit aac1a0c2): a line could take what it reads as it is at its first use and the
   program would have one meaning; the refusal spares the programmer following the flow to know
   which value a line sees. So no stage after this check may rest on it for more than it says:
   a line that reads the outside still has a moment, its first use (above).

   This replaces the rule of 2026-12-29, the stretch up to the first use, which this text said
   until today (as "before a place of the bind" up to a2de144b, then by the first use), and
   the refusal of two binds that act and are first used on one path, which is now a case of
   this one. Under that rule a program built or not by the order of its lines. As built up to
   1.1.70.2 `meetings` walks the code in the order it runs, keeps for each thing who changed it
   last and who read it since, and joins the ways of a choice: the rule asks none of that any
   more. What a node touches (`reaching`), which things may be one, and what is asked of a
   function given as a parameter stay as they are. Not chosen (the owner): the stretch up to
   the first use. The rule needs that the `Par` of the lines of a block holds the whole block,
   the plain lines written before them too: it does, by the executor's reading (`read block`
   takes the `||` lines of a block apart wherever they stand and serves all the rest with them:
   front/meaning/compose, `read apart`, `read served`).

   One consequence, said so that it surprises nobody: the clock is the outside. A line that reads
   the time, or waits by it, is refused in a function that prints or writes; in a function of
   its own that touches the outside in no other way it builds.
2. The code has one `||` line and no other, and its place is the start of that code: there is
   nothing to choose (FR-COMP-003 AC2f). A chain of several lines is not this case.
3. A bind acts and nothing uses its value: it has no place, so it would never act.
Each is a `Diag` at the line, which says to write it as a plain line.
Whether a message to an agent (a send, an ask, a wait) counts for refusal 1 is the
language and is open with the owner (asked 2026-12-29). Until their word it does not count, as
before 1.1.70.0.

**Cost** (FR-COMP-047 point 11; written 2026-12-30 by the design session, which had left this
section without one). The walk is said above bind by bind; it is computed for all the binds of
a function at once, in two walks of its tree and never one walk for each bind: one from the
leaves, which gives each node the lines its code may read and those it reads on every path; one
from the root, which carries the lines computed on every way so far and gives the places. The
places are one for each use at most. The sets are persistent and are joined at their tops, so
two of m and n lines cost m log (n / m) whichever is the small one, and all the joins of a
function are within n log n (01 A8). For the rest to be within it, three things hold, by
reasoning of the design session and checked against no build:
- a line computed has computed the lines its value reads, so a node is asked the lines its own
  locals name, and never the lines those read in turn;
- a line that acts or reads the outside is in the sets of the expression that needs it, and in
  none above it, so it is met once for each expression that reads it;
- a set of lines is asked "which of these is not computed yet" at the start of the code, at the
  start of the code of each group for the lines of that group, and where a path may not come
  (an arm, a right operand that may not run, a body under a quota), and nowhere else: at any other node what it reads on every path its parent reads on every path
  too. An arm of a choice of two arms or more has a use of each line it reads on every path, so
  all these questions together are within twice the uses.
What is kept for a node is a set the walk already holds, not a list made for the node.
As built up to 1.1.70.2 (read, not run): the two walks are for all binds at once and the joins
cost as said, but the walk from the root goes through whole sets at a node: all a node of
several parts reads on every path (`lines first`), those and all read from there on wherever a
line is placed (`lines here`), the first of two sets to find those in both (`both set`), and
it makes a list of lines for each choice (`lines grown`). That is nodes × lines of a group, a
square for a function with many `||` lines. The cost of the refusals is said with refusal 1,
below. The row is FINDINGS E1225: open in 1.1.70.2, whose code is above the bound here, and
repaired in the version after it. Its shape of growth, `waiting`, is red in 1.1.70.2 (the
executor's measure, 2026-12-30: 500 and 2 000 lines, 6.1 times the instructions and 8 times the
memory, where the test allows 5). So 1.1.70.2 is not installed: 1.1.70.3, which holds the
repair, goes on 1.1.70.1. No bound was moved.
The three things hold in the code written for the version after 1.1.70.2 (the executor's word,
2026-12-30; its tree read in part by the design session, built by no one yet). Two costs of that
code are above the bound, each in one shape, and are said here so that neither is a silent
limit:
- **What the code after may read is a list of sets, one for each node around that has code
  after it** (`lnw_later`; a statement of a block adds none for the statements after it, so the
  list is as long as the nesting is deep, not as the block is long). A line asked "may the code
  after read it" goes through the list: asks × depth of nesting. Within the bound while the
  nesting is no deeper than the logarithm of the size; d choices one inside another with k lines
  computed in the innermost and read after all of them cost d × d × k where the joins must be
  given d × k parameters.
- **A line computed on some way is read after a join by its name, or by a line not computed yet
  that reads it and is itself read there** (`still awaited`), and the lines that read it are gone
  up once for each join. A chain of r lines that read each other and are read nowhere after, with
  a line computed at each of j joins that the first of the chain reads, costs j × r.
Not chosen for either: one set joined at each node on the way down (a block of m statements
under code that reads m lines later joins m times two sets of m: a square in a plain shape,
where the list has it only in a deep one); the sets closed under "the lines a line reads" (a
row of lines that each read two that read the one before joins the same lines again at each).
The two are in the row FINDINGS E1227, with a third that is no cost of this stage: n choices one
inside another, each on a line of its own, all read after them (`lines_nested`). There M itself
holds joins × lines parameters, and every stage that reads M pays for them. The row stays open in
1.1.70.3; no answer is wrong by any of the three. Each of the two functions says its cost in its
header as it is (01 A1), and the shapes are measured and written down as they come.

The form that was owed is one for the three, and it is not in this stage: **a value that the ways
of a choice leave different is a cell, and no join of the lowering is given it** (06, *Cells*;
decided 2026-12-31 by the design session; not built). With it this stage says where a line is
computed and nothing of what each join must be given: the list of sets of what is read after a
node (`lnw_later`) and the walk up the lines that wait (`still awaited`) go, and nothing takes
their place here.

**Not chosen:** a step from T to T that moves each bind to its place before the lowering. It makes
two forms of T, placed and not placed, that no type tells apart. A mark "computed or not" tested
at each use when the program runs: FR-COMP-047 point 17 forbids it.

### Declarations
The rules about `idem`, `arch`, `opaque`, `mut` and exports that are about one declaration are checked
here from `Attrs` and the `Sig`, each in one function.

### Strict mode (`strictness`)
The module is `strictness` and not `strict`: the language refuses a function whose name begins with
the name of an imported module (ADR-0028), and the entries of 12 are `strict program` and `strict
values`. (2026-12-27; the design had both names since 2026-12-13 and nothing was built by them.)

Checks of how the source is written. They read S (and its spans), not tokens and not text; they parse
nothing again.

**The depth of a call** (FR-COMP-051; decided 2026-12-29 by the design session with the owner's yes; not built yet; for 1.1.70.0) is the one check of
writing that S cannot say, because S does not know which words are calls. It is one leaf: it
reads the tree after stage 4 and the marks "given by a pipe" of `Written` (04). A call adds one
level over the deepest of its operands that are calls and that no pipe gave it. A formula, a subscript
and a constructor add no level and hide none.

**Replaces:** `cover owner type` and the other guesses of a column's type; `cover captured`; the
analyzer's two passes in source order, its types from text and its lists of call names; the cost tiers
that nothing reads (removed); the second parse of strict mode.

### Copies by type (the last step of stage 5; decided 2026-12-30: FR-COMP-005 point 3, the owner; not built in 1.1.70.2)
A call chosen by the types is chosen when the program is built, never when it runs. In a function
written for any type that means once for each type it is used with: the function gets **a copy for
each list of types** its variables take, and the call is chosen in the copy.
- **Which functions.** One that holds a call that waits; and one that calls such a function with
  types that hold its own variables, to any depth: found once, over the components of the calls
  (`common/graph`). Every other function is passed on as it is, and nothing changes for a program
  with no call that waits.
- **Where.** At the end of stage 5, when the solving of a function has nothing else to do. So a
  copy is a function as any other: T holds one symbol for each call and no unknown, as it always
  did, and stages 6 to 11 read a copy as they read every function. Nothing of T or of stage 6
  knows that copies exist.
- **The data.** The state of the solving of a function is one value that nothing changes: the
  unknowns told, what waits for each, what was chosen and converted. Every rule reads the head of
  a type through one function, and a variable of the function is given back by it as it is. A
  copy is that same state with the types of the copy beside it: the same function gives, for a
  variable, its type. What waited is woken, the last steps run, and T is written from N by the
  function that writes every T. What was chosen with the variables fixed stays chosen. A copy is
  known by the function and the list of types: asked twice, it is made once.
- **What is left to the copies.** The calls that wait; every constraint that shares an unknown
  with one of them; and so on: found once for the function, when nothing else acts (`closure
  from`). The last steps of the solving (the default, the release, what is said of an unknown)
  leave those alone in the function and run on them in each copy.
- **What a call that waits gives.** An unknown, as any call. It is told at once when one type
  over the variables of the function is what every candidate left gives (for `suma Int Int =>
  Int` and `suma Real Real => Real` on `T`: `T`; for two that give `String`: `String`). Where
  more than one such type fits (one candidate `Int => Int` on `T`: `Int` or `T`, the same type
  in every copy that builds) or none does (`norm Int => Int` and `norm Vec => Real` on `T`),
  nothing is told by the call: the unknown is told by what reads it (`norm x` read by a
  signature `=> Int` is told `Int` by that equation), or it is left to the copies with what
  reads it (`to text (norm x)`, each copy with its own `to text`).
  No program is refused for it (FR-COMP-047 point 9: no right program is refused for want of
  code). A type the function writes and a copy does not give is a `Diag` in that copy.
- **The step.** From the functions that need no copy, each call of one that does asks for its copy
  with the types of the call. In the copy each call that waited is tried again as `Choose` tries
  it, with the same function: one candidate left is written on the node; none is a `Diag` at the
  call; several is the `Diag` of `Choose` that names them. A copy asks for the copies its own
  calls need, until none is asked.
- **What a fault in a copy says.** Every `Diag` of a copy, of stage 5 or after, says the copy
  (the function and its types) and the chain of calls that asked for it: one rule, by the origin
  the copy carries. Two `Diag`s of the same place and the same words are said once: so a fault
  that does not rest on the types (an arm a match lacks) is said once however many copies there
  are, and one that does has the types in its words and is said for each. No check is told
  apart by whether it reads a type.
- **It ends.** A function that asks for itself with the same types finds the copy made. One that
  asks for itself with larger types each time has no last copy: when a copy of a function is asked
  on the chain of a copy of the same function whose types it holds inside its own (a type holds
  another inside when it is that type, or a part of it holds it, or it is the same constructor of
  types and each part holds the part in its place), the build stops with a `Diag` at the call and
  the chain. Every endless chain has such a pair (the tree theorem of Kruskal), so nothing is
  bounded by a number. This `Diag` is a fault of the program against the language and no
  limit of the compiler (01 A5; FR-COMP-047 point 9): the language chooses by types when the
  program is built, this program asks a choice for types without end, and no memory builds it.
- **Sizes.** A size in the type of a copy can be one the program does not write: a group read at
  another width has its size worked out (`group regrouped`, the one place that makes a new number;
  read in the tree of 1.1.70.5, 2026-12-30), and with an operation on elements that widens each
  one the size grows: `[U8 * 16]`, `[U64 * 16]`, `[U8 * 128]`, `[U8 * 1024]`. A function that asks
  itself so has no two equal lists of types. So a size stands inside another when the two are
  equal, or when both are over the greatest size that stands in the signatures and in the types
  of the functions as they are typed before any copy, and the first is not larger than the
  second. So the number holds every size written in a type or in an expression, and those
  worked out from them outside the copies (the executor's reading). It is one fact of the
  program, found once, and only for a program that has copies.
  It ends: up to that number the sizes are finitely many, and over it a sequence without end of
  whole numbers has one not larger than a later one; with the heads of the types, as above.
  Over that number no declaration names either size, so nothing the program writes tells the
  two copies apart.
  What it can refuse and should not: a chain whose end rests on two sizes being equal, both
  worked out in the copies and both over that number. No program known does it; it is the row
  FINDINGS E1250, open, and nothing is built for it.
- **After it** no call waits and no function that held one is passed on without its copies: T has
  no way to say either, so no verifier has to refuse it.
- **A function with a call that waits and that nobody calls** has no copy: it gets no code, and
  it is read by stage 5 alone. A call in it that no type could fit is said; what stage 6 would
  say of it (an arm a match lacks) is said when a call gives it types. `ridgunc steps` names
  each such function, so it is not silent. This is the cost of the place, and it is accepted:
  the other way keeps a second form of T for stage 6 to read without types.
- **Cost.** As many copies as lists of types reach each function along the calls, each proportional
  to its function, in stage 5 and in every stage after it (FR-COMP-047 point 11 counts copies so,
  as for the known functions of point 6).
  A function that is copied or asks a copy is solved twice: its solution is found again when the
  copies are made and serves all of them, so that the solutions of the whole program never stand
  at one time. The question of the endless chain reads, for a new copy, the copies of the same
  function above it and no other: what stands above a copy is kept by function, so a chain of n
  functions that each ask the next costs n and not n times n.
- *The first place of this step, the same day, was the last of stage 6*, so that what stage 6
  found served every copy by the number of the node and a fault was said once. It asked for a
  callee that waits in T (`Chosen | Waits`), an unknown in T, the facts of stage 6 joined over
  the candidates at a node that waits, the checks that read a type asked again in each copy, two
  more rules in the verifier of T, and it had no answer for a node whose very class waits on
  the type (a tensor or not: its two readings have other nodes, so no fact by number serves
  both). The executor read that the state of the solving serves a copy as it stands; with the
  step here all of that is gone and one way is left (laws 3 and 7).
- Not chosen, for the sizes: equality alone (the step has no end); "not larger" over all sizes
  (it refuses a chain that a declaration for `[U8 * 1024]` ends); the greatest size of the types
  alone (a size written in an expression can be what a choice compares with); a most number of
  copies or of steps (a limit with no reason in the program, 01 A5).
- Not chosen: a `Diag` where no type over the variables says what a call that waits gives (the
  executor's first reading: it refuses a program the language allows, for want of the code that
  types it in the copy); the constant type taken at the end where two fit (not needed: the
  unknown is left to the copies); a clause for the rows of the registry of operators; stage 6
  asked of a function nobody calls for the checks that read no type (a list of checks kept by
  hand, and the second form of T back);
  the choice when the program runs, by a table or by a test of the value (the
  requirement forbids it); a copy of every function for any type for each type (code for nothing:
  such a function with no call that waits runs on any value as it does now); the copies in stage 8
  beside those by kind (16 R17), on M (a call no declaration fits must be a `Diag` with its place,
  and M has neither); classes of types, and a compiler that works out what a function for any
  type needs of its types (the owner: not now).
- Left as it is: the copies stage 8 makes by kind (R17) are a second way a function comes to have
  copies. They are for speed and change no meaning; these change which function is called. Whether
  one step can serve both is not looked at here.
- Not looked at: what a library given as a shared object offers of a function that waits, which
  has no code of its own.

## What stage 7 receives
`Program T` and `Facts`. It never asks for the type of a name, the kind of a tensor "of this variable
in this function", or the key of an expression. Every question it has is answered by the node in its
hand. If one is not, the type T is missing a field: that is a change to 03, not a new fact by name.
