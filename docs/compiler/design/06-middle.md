---
id: DESIGN-COMP-06
title: The middle — the typed tree to functions in normal form, ownership, loops, inlining
status: accepted
related: [ADR-0047, ADR-0009, FR-COMP-001, FR-COMP-002, FR-COMP-009, FR-COMP-031, FR-COMP-034, FR-COMP-035, FR-COMP-036, FR-COMP-037, FR-COMP-047, ADR-0021, ADR-0041]
read_when: Before writing or changing the lowering, how patterns become tests, how a function value is called, where a value is copied or freed, how loops are fused, or what is inlined.
---
# 06 — Stages 7 and 8: lower and optimise

M is defined in 03 §7. Two properties make every pass here short: each variable is defined once, and
control is a tree of `Let`, `Switch`, `Join`, `Jump`. A pass is a fold over that tree.

## Stage 7 — lowering (`middle/lower/lower`, `match`, `closure`)
**In:** `Program T`, `Facts`. **Out:** `[MFn]`. It reads types from the nodes; it tests no name.

### Expressions to normal form
`lower e k`: lower `e`, then give its atom to the continuation `k` (the standard way to make A-normal
form in one pass). A variable and a label are known by their place (the node whose value they hold),
so there is no builder and no counter. How the functions are joined, and how `Par`, `Scope` and
lambdas are first written with simpler forms, is in `13-compose-middle.md`.
- A literal, a local, a global: an atom, no code.
- `Call s args`: lower the arguments left to right, then `Let v (Call s atoms)`.
  A built-in whose row says `Inline op` gives `Prim op`; one whose row says `Runtime entry` gives a
  `Call` of that entry. No other treatment of a built-in exists.
- `Let p e rest`: a simple pattern binds; any other is `Match [e] [p => rest]`.
- A tail position is known by the continuation: the same function lowers a body in tail position
  (`Ret`, `TailCall`) and elsewhere. There is no second copy "for tail".
  It is known there when M is made (FR-COMP-047 point 1; decided 2026-12-30 by the design
  session; not built in 1.1.70.1). The arms of a match in tail position are each in tail position:
  such a match makes no block where its arms meet, and each arm ends in its own `Ret` or
  `TailCall`. A value bound to a name that is then the value of the body (`f x -> r`, then `r`) is
  that value in tail position: a call written with a pipe and a name is the call written alone. A
  pass that opens a call in tail position puts the ends of the callee in its place as they are; a
  pass that opens a call elsewhere makes plain calls of the callee's tail calls, since work
  follows them. And work that followed a call can go away in stage 8: in
  `r = (n -> | 0 => acc | otherwise => f (n - 1) (acc + 1))` then `r + 0`, the block where the
  options meet holds an addition when it is lowered, and an identity takes it away. What is left
  is a block that only gives its parameter back. That is an identity of R6 (16), asked of every
  such block after any identity: it is no block, its jumps are the return, and a call whose value
  that return gives is a `TailCall`. So in M no call of a function of the program or of a function
  value is followed, with nothing between but jumps, by the `Ret` of its own value. The verifier
  of M refuses that shape after lowering and after every pass: the pass that leaves a call so is
  named where it leaves it, and no program finds it by its stack. (The same day this paragraph
  first refused the identity of R6, on the ground that the position is known when M is made; the
  case above, found by the executor, shows a position that comes to be only in stage 8.)

### Matches to decision trees (`match`)
The method is Maranget's "Compiling pattern matching to good decision trees" (2008), with the matrix
functions of `front/check/matrix`.
1. Rows = arms; columns = scrutinee atoms. Each arm's result is made a `Join` label whose parameters
   are the locals its patterns bind; an arm is then reached by `Jump`, so no result is copied.
2. If the first row has only wildcards and bindings: bind, test its condition if it has one (`Switch`
   on the Bool; the false side continues with the rows below), and jump to its label.
3. Else choose a column that the first row tests (the leftmost that every row needs, else the
   leftmost). `Switch` on it: for each constructor in the column, the specialised matrix with the
   parts of the value as new columns (`Part k`); the default matrix for the rest.
4. An empty matrix cannot be reached when the cover check passed; it is `Stop` with the no-match
   message of FR-COMP-017, for the cases the language leaves to run time.
A value is tested once on any path. Clauses of a function, alternatives and guards all come here.

### Functions as values (`closure`)
A function value is one kind of object: **code, the number of parameters still wanted, the values
already given**. Its type is `TFun`, so nothing at run time has to guess what it is.
- `Lambda`: its free locals are found by one fold; it becomes a new `MFn` whose first parameters are
  those locals, and the node becomes `Closure sym captured`.
- `Ref s` (a declared function as a value): `Closure s []`.
- `Call s args` with fewer arguments than the `Sig` wants: `Closure s args`.
- `Apply f args` (`f` not known): one `Apply`. The runtime entry compares the number wanted with the
  number given: equal → call the code; fewer → a new closure with more values; more → call, then
  apply the result to the rest (the eval/apply scheme of Marlow and Peyton Jones, 2004).
- `Spread` from T tells where a tuple is opened into arguments; nothing tests a tuple at run time.
**Replaces:** function values as name texts; the three dispatchers that compare names; `NMatchTuple
sp 2` as "is a closure"; `__rg_rest__`; the hand lists for arity 0, 1, 2, 3, ≥4.

### Records, unions, tensors
- `Record`, constructors: `Make sym atoms`. A field read is `Part k`, with `k` from the field's
  symbol and the record type on the node. There is no table of field names for the whole program.
- `Inject m e`: by the representation of the union (07, `repr`): often no code.
- `Tensor` forms: element kind and rank are on the type; each form is one `Prim` or runtime `Call`.
  A missing type cannot happen (T's verifier); there is no "kind unknown, test at run time".
  In a function written for every element type the kind is a variable of the function; a call
  that gives it a tensor of a known kind calls the copy made for that kind, where the kind is on
  the type again (16, R17).
- `Each` (an element-wise expression) becomes `Loop` directly: see Loops below.

### Agents, parallel lines, scopes
- The protocol of agents (FR-COMP-009: mailbox, modes, replies) is written **once**, as functions of
  the runtime library (Ridgun over the queue entries of the runtime, which serve agents and nothing
  else: the language has no channel, FR-COMP-009 point 5). The lowering emits calls of
  them (`agent new`, `send`, `ask`, `receive`, `stop`) with the step function as a closure. What crosses is copied as ADR-0041 says, by the type of the value.
- Whether a step may run on the caller's thread is decided by the mark `waits` of the step function.
- `Par binds result`: order the binds by their dependencies; each group of independent binds is one
  runtime call that takes closures and gives their results (FR-COMP-001, FR-COMP-003). The lines
  of a group whose work the build knows from their form, and that together are within one
  stretch, are computed where they stand, one after the other (`weighing`; 16, R15; from
  1.1.70.0). Every other line is offered, and a free worker takes it: nothing is guessed, and
  work the build does not know is always offered. `||map` and `||filter` are offered by the
  same rule.
  **A line waits for the lines it reads, and never for a layer** (decided 2026-12-30 by the
  design session; its ground is FR-COMP-003 point 3, "only a line that needs the value of
  another waits for it"; FINDINGS E1253; of 1.1.70.3). Before
  it the lines of a point are put in groups by depth and each group ends before the next
  begins (`par layers`): with `c` reading `a` alone, `c` also waits for `b`, so waits of 200,
  600 and 200 ms take 800 where 600 would do. The form:
  - the lines of a point are one group, given to the runtime with, for each, its code, how many
    lines of the group it reads, and which lines read it: the graph `par layers` works out
    already, handed on in place of the depths;
  - a line that reads none is offered. The thread that ends a line puts its value in the place
    of that line and takes one from the count of each line that reads it. Of those that come to
    0 it runs the first itself and offers the others. So no thread sleeps for a line, a row of
    lines that each read the one before is run by one thread with no offer after the first, and
    nothing is asked at run time but a count;
  - the caller runs lines of this group and no other while it waits, and goes on when all have
    ended. A line held already on some way (asked by its mark) counts as ended;
  - a count begins with one more than the lines read, taken when every count is written, so no
    line begins while the table is being made; that of a line held already keeps it, so nobody
    runs it. Taking one is one operation of the runtime, `one less`: the thread that takes the
    last sees all the others wrote before they took theirs;
  - a line gives what its locals hold: it takes its pattern apart itself, once, and a line that
    reads it reads the parts;
  - a line waits for lines of its own code only. A line of the code around a function made
    inside is a name that function is given, as any other;
  - which lines are computed where they stand is asked of each line as now (16 R15): those of
    known small work that read none of the rest go before the group, those that none of the rest
    reads go after it. A line that no other can run beside cuts the group in two.
  Written by the executor on 2026-12-30 in the library (`prp lines`) over the ranges of 16 R15,
  read by the design session, not built.
  Not chosen: the longest line guessed and the others put behind it (no work that waits has a
  count); a line folded into the one line it reads (it serves a line that reads one, and not
  one that reads two: a clause for a shape).
  From 1.1.70.0 (decided 2026-12-29): the lowering reads the places of each bind
  from the facts of stage 6 (05, `placing`). At a place it lowers the binds placed there and not
  yet computed on the way to it, as the group above, ordered by their dependencies, and then the
  node. A bind with no place gets no code. So on every path the first use of a bind computes it
  and no later one does, and a bind no path uses is never computed.
  **A join is written once** (FR-COMP-047 point 17; the owner, 2026-12-30; not built in
  1.1.70.2). A join is what comes after the arms of a choice, after the exits of `and` and `or`,
  after an item of a sequence with several ways: one type. Of each bind, the ways that reach a
  join say one of three things, and the lowering knows which before it writes the join:
  - every way computed it: the join takes its value as a parameter, as any value of the arms;
  - no way computed it: the join takes nothing, and its first use below computes it;
  - the ways differ: the join takes one parameter for it, the bind **held or not**, of type
    `Maybe T` for a bind of type `T`. A way that computed it gives `Some v`, a way that did not
    gives `Nothing`. A use of the bind is then a choice on that parameter: its value, or the
    code of the bind there. After that use it is computed on every way, and a join below takes
    it by the same three.
  The mark of the requirement is the constructor of that parameter; the program asks it at a
  use and nowhere else, and asks nothing where the ways agree. It is a value like any other: a
  path that never uses the bind lets it go by the rule of every value (`own`), with nothing
  written for it here. It is never a block: it is made in view of the jump and taken apart
  after the join, so stage 8 gives the join the number of its constructor and its part in its
  place (16 R6, `joins parted`; FR-COMP-047 point 5), and to ask the mark is to test a word.
  So the code of a function is proportional to what is written, whatever the number of binds.
  Code of a join written once for each set of binds its ways come with is an optimisation of
  stage 8, under three rules (16 R27), and no part of the lowering.
  Until this decision the design said the opposite (2026-12-29: "its code is written once for
  each set of binds its ways come with", with no test in the program), and the lowering of
  1.1.70.0 to 1.1.70.2 is built so: a bind computed in one arm of a choice and read after it
  doubles what follows, three such binds give eight copies and twenty a million, with no bound
  and nothing said. That broke point 11 of the same requirement (a stage grows by `n log n`),
  and the fault was the design session's. Not chosen: a bound on the copies, after which the
  build refuses or changes form (a silent limit, and two forms of one program); a word kept
  beside each bind for the whole function and tested at every use (a test where the build
  knows the answer); the bind computed before the choice whenever a use follows it (work on
  paths that do not use it, which the same point forbids).
  **Cells** (decided 2026-12-31 by the design session on FINDINGS E1227; not built; they rest on
  `Slot t`, 16 R6, and on nothing else that is not built, so they are the next work after it and
  wait neither for the versions planned before them nor for the one walk below). A join that hands on a value it does not read still has a
  parameter for it, so a value changed inside d choices and read after them all costs d
  parameters, and k such values d × k. It is so for a `||` line held or not and for a `mut`
  name alike: with 50, 100 and 200 choices one inside another the text of M is 173 020, 630 343
  and 2 430 204 bytes for lines, and 24 568, 69 281 and 243 552 for `mut` names (measured by the
  design session on the 1.1.70.3 of 2026-12-31, md5 4c9318c7…). The fault is in the type: M can
  say "this value comes by this way" and cannot say "this name holds it". The form:
  - a **cell** is a place of the function with a type. It is opened at the start of the code it
    serves, written where the value is computed or changed, read where it is used. The lowering
    makes one for each `mut` name and each line that the ways of some choice leave different, and
    gives none of them to a join. So M holds the writes and the reads the program has, and
    nothing for the joins between them;
  - the cell of a line is opened empty and its type is `Slot t`: a read asks whether it holds
    something, as the use of a line held or not does today. The cell of a `mut` name is written
    when it is opened and its type is `t`;
  - **stage 8 turns cells into parameters of joins**, in one pass, before the others. A cell
    needs a parameter at each join that is reached from a write of it and after which it is read.
    A cell of w writes becomes parameters when those joins are at most w times the logarithm of
    the statements of the function; if not, it is a cell to the end, stage 9 gives it a place in
    the frame, and `ridgunc steps` says so (01 A5). So all the parameters are within n log n,
    since the writes are statements; and a walk from the leaves that counts the joins of each
    cell drops the cell where its count passes the limit, so the count is within it too. A plain
    function has the code it has today, with every value in a register;
  - a cell belongs to the function that opens it. Code that runs beside it is given the value and
    never the cell, and gives its result back to the function, which writes it.
  - **when the value of a cell is let go** is the rule of every name: right after its last read,
    on every way (FR-COMP-002 point 2). A write ends what is read of the value before it. A way
    out of a choice where a cell is read no more, while another way reads it, lets it go at its
    start; a write that nothing reads lets its value go at once.
  Not chosen: the lines of one choice packed in one value handed from join to join (a block made
  while the program runs, or taken apart and the square is back); a light line computed again
  where it is read (it leaves the heavy ones as they are: a clause for a shape); every cell left
  in the frame (it slows every program for the sake of a rare one).

  **What is read from a point on is one set** (decided 2026-12-31 by the design session, by
  reasoning, checked against no build; with the cells). The backward fold of `own` holds one
  persistent set for each point: the counted names and cells read from there on. A jump has the
  set of the join it goes to. A choice joins the sets of its ways, and each way lets go what the
  whole has and it has not. For that to cost what the ways differ in, and not what they hold:
  - each node of the tree of a set has a number, given when the node is made, from a count the
    fold carries for the function. Two trees of one number are one tree. To join two sets or to
    take one from another stops where the numbers are the same;
  - an operation that changes nothing gives back the tree it was given. To join two trees says who
    holds what comes out: both, the first, the second, or neither (a type), and only for
    neither is a node made; where both do, the one of the lower number comes back, which is the
    older. (The executor's, 2026-12-31. This said "where the two sides hold the same, the lower
    number": asked part by part, that makes a new node when each side has the older of one
    half.) Code is walked after what follows it, so what comes back is the set of the join, and
    the next choice out finds it the same again;
  - two sets that hold the same and were made each by itself are walked whole once, which the
    reads that made them pay for; two made one from the other cost what was put in and taken
    out since.
  So a name read inside a choice and after it costs its reads and nothing for each choice around
  them. What two ways differ in is what one of them lets go, which is a statement written. The
  number is for the cost and for nothing else: with every number different the same text is
  written, and that is its test.
  *What this does not repair, said so that it is no silent limit*: k counted values read in the
  innermost of d choices and nowhere after are let go on each of the d ways out, d × k
  statements of M. It is so of plain names today, and the cells neither make it nor mend it
  (the executor's reading, 2026-12-31). It is the row FINDINGS E1265, with its shape of
  growth (`held_nested`).
  **A run of cells is let go by one statement** (decided 2026-12-31 by the design session on
  E1265; the form below is the executor's of the same day, taken in the stead of the first one;
  written in its tree of 1.1.70.3, read by the design session, not built). A function whose ways
  would let go too much *notes* those values in its frame, and a way lets go a run of notes by one
  statement (`NotesEnded a b`). The rule:
  - **Which.** A set of names says what each way lets go. When all the ways of a function
    together let go more than its statements times their logarithm, the values that more ways than
    that logarithm let go are noted, and `ridgunc steps` says how many. Every other function has
    the code it had. How many ways let go each name is counted over the shared parts of the sets,
    so the count costs what the sets were made with and not the names they hold.
  - **What a note is.** The holder of a value stands at a place of the frame in the stead of its
    name: written there when the function gets it (`NoteHeld`), taken off before it goes elsewhere
    (`NoteGone`). The value itself stays where it was, in its register, and is read there. A cell
    that lies in the frame is noted in the same way, as what it holds.
  - **Where.** A value has the next place after those of the values bound around it. So the values
    a way reads no more are a run of places, cut only at one the way still reads, which that read
    pays for; and the code of a join uses again the places of the rest it is not in. The names
    noted have the greatest numbers of the set, in the order of their places, so a run of places is
    a run of keys.
  - **The runtime** goes over the run in order, and lets go what each place holds. A place is
    emptied before what it held goes, so nothing let go is read there again. An empty place is
    passed over. The work at run time is that of today, with one store for each value got and one for
    each that goes elsewhere. It is right after the last read on every way (FR-COMP-002 point 2).
  - **The verifier of the holders** knows the notes: a value is noted once, where it has a holder and
    nothing stands; a note given back stands; a run is let go only where every way wrote each of its
    places; the jumps to a join bring the same notes; and no way ends with one.
  Not chosen: the values made cells of the frame (the first form, the design session's: each read
  of such a value would be a read of memory, for a fault of the letting go alone); one code that
  lets go the k values, gone to from each way with where to go on after (the code of a way reads
  names bound inside the choices, which that code does not see); a function given the k values (d
  calls of k operands); the values kept in one block (a block made at run time, for a fault of the
  length of the text).
  **Each name in the set has the place of its read** (the executor's, 2026-12-31, in the stead of
  a rule of the design session that was wrong). `counts` asks it: a way may not give up a part of
  a value that the code of a join around it reads. The place is the number of the statement in
  the text of M, `join l(params) = code in rest` with the code before the rest. Where two reads
  of a name meet, on one way or on two, the first in the text stays. All that a point reads from
  outside the rest it stands in comes by a jump to a join around it, whose code is written
  before that rest. So a name in the set is read by the code of a join around the point when its
  place is before the beginning of the innermost rest around the point, and by that rest itself
  when it is not: one comparison, and right for the joins the point goes to and for no other,
  since only a jump to a join brings what its code reads. The place is a fact of the text and
  not of the walk: a verifier counts it by reading M in order. A read of a name that is there
  from the same place or an earlier one makes no node.
  Tried on trees made at random, a program of the rule alone and no build: the executor's, 0
  wrong of 1 324 321 points; the design session's own, 0 wrong of 2 235 424 names asked.
  Each node of the tree holds too the sum of the words of the names under it, so the words held
  at a point are read at the root.
  **The tree is parted by the bits of its keys** (the executor's offer, 2026-12-31, taken). In a
  tree kept level by turning, two sets that hold nearly the same can have two shapes, and what
  they share does not stand at the same place, so nothing bounds what is walked. In a tree
  parted by the bits of a key that is a number, the shape rests on the keys alone: what two
  sets share meets itself, and to join them or to take one away costs at most the depth for
  each key they differ in. The keys are numbers given in turn, so the depth is within the
  logarithm of their count. It is a file of `common/` that knows nothing of Ridgun: numbered
  keys, each with a mark of which the least stays and a weight that is summed. A name gets its
  number when the walk first meets it, for a place is a structure and some have no row; so what
  is listed out of a set is put in the order of the names and never of the numbers, or the text
  written would rest on the walk. It is no second map: it keeps no value for a key, and what asks for a value by a key asks `common/map`.
  **One walk of M backwards, and the passes give it what is theirs** (the executor's offer,
  2026-12-31, taken: law 6). Seven recursions went through the same tree with the same join,
  choice and jump written seven times. The walk alone holds the count of the nodes, the numbers
  of the text, the number of each key and the set of each join. A pass gives it four things and
  no more: the names a statement or an end reads and those it ends; what comes down, and how a
  statement changes it; what is made of a statement, an end, a join and a choice, with the set
  after it; and the weight of a name. A name is a place, or a place with a kind where a pass
  asks two things of a point (what is read, what is held): it is one set all the same. The
  numbers of the text are counted on the way down, statements first, then the code of the join,
  then its rest, which is the order it is written in; no walk is made for them. No pass sees a
  number or a table of joins, and none of the seven has an arm for a join or a jump of its own.
  Not chosen: the sets of all points made once in a table before the passes (each is asked at
  its own point and once, and a pass that drops a statement makes the sets before it anew).
  This replaces the point that holds what it reads itself and a list of the joins it goes to
  (`Ahead` with `JoinAhead`): two ways of keeping one fact would be two homes.
  Not chosen for the place: how many joins stand around the read (this text, for an hour of
  2026-12-31: with a join inside the code of a join, `join a = (join b = (ret) in (read q; jump
  b)) in (jump a)`, the read and the last jump are as deep as each other, and a way would have
  let go what is still read; two branches were compared as if one lay inside the other); the
  number of the read in the order the fold walks (the walk could never change without changing
  what is let go); a second set of what the joins read (once a join is passed, what its code
  reads is the body's own, and a set of names cannot say whose each was).
  Not chosen: the difference taken on what each way reads before it meets the join (the
  executor's offer; it is nothing for a cell read only after the join, but k names read in the
  innermost of d choices and again after them are in what each way reads at every level: d × k);
  the ways found name by name from the places it is read (a jump out of several joins has to be
  met once for each name alive there); a question of the language "are these two the same block"
  (a fact of the memory that a program could then rest on).
- `Scope kind arg body` (`with timeout`, `with region`): enter, body, leave on every way out; the ways
  out are the `Ret`s and `Jump`s of the body, found by the fold.

### What the lowering no longer does
It parses no source: the helpers that are Ridgun code (the general tensor helpers, text to number)
are files of the runtime library, compiled with the program like the prelude. It writes no memory
operation: stage 8 does. It runs no optimisation and no reachability.

## Stage 8 — optimise (`middle/opt/…`): M to M, one pass each
Order: `open calls` (`inline`, `simplify`, `specialise`, until nothing changes), `loops`, `reach`,
`own`. `own` is last because it is the only one that counts uses; it ends with `known owners` (16,
R13). `simplify`, `specialise` and what the catalog of optimizations asks of `own` and of the back
end are in `16-optimizations.md`.

### Ownership (`own`) — the one home of FR-COMP-002
Every clone, move, borrow, drop and in-place reuse of the program is written here. The method is
reference counting placed by liveness, with borrowed parameters and reuse (Ullrich and de Moura,
"Counting Immutable Beans", 2019; Reinking and others, "Perceus", 2021).
1. **Which variables count.** From `MType`: a word (Int, Real, Bool, unit, a small scalar) never
   counts; a heap value does (FR-COMP-002 §3).
2. **How each parameter is taken**: `owned` (the callee must free or pass it on) or `borrowed` (the
   caller keeps it). (A call that keeps its value runs a copy with the parameter lent: 16, R20.) The answer is kept by position for a
   function's own parameters, since a call gives its arguments by position, and by the parameter's
   own place for the parameters of its joins (`FnModes = fnm_params: [Bool], fnm_joins: KeyMap Int
   [(MPlace, Bool)]`). Nothing is found by a number counted over the text of the function: every
   step that gives a join one more parameter would move it for every join below. A counted
   parameter of a join with no answer is refused by the verifier of the stage, with function and
   place; a block that waits is never asked, by its type. (Decided 2026-12-27 for the build after
   1.1.68.188. Not chosen: one row for the function and its joins in the order of the text, which
   gave each join the answers of another once `run reused` added the blocks; a type of parameter
   left out of that row, which is a clause for the one type added late today.) A fixed point over the components of the call graph: start with every parameter
   borrowed; a parameter becomes owned when the body returns it, stores it in a value, captures it,
   passes it to an owned parameter, writes it in place, or when a tail call gives it a variable the
   caller owns (16, R2), or when the body takes it apart and, after its last use, makes a value
   that its block could hold (step 5): borrowed, the block is made new at every call while the
   caller lets the old one go, so a function that builds a tree from a tree (`mirror`) would use
   no block again. It is the rule of the method this pass follows ("Counting Immutable Beans");
   this text left it out until 2026-12-22 (FINDINGS E306). A tensor write does not make it owned (16, R5). Functions that can be called through a
   closure, and exported ones, take everything owned (one calling rule for unknown callers).
   An owned parameter that every call gives a variable with one owner is `sole` (16, R13).
3. **Liveness.** One backward fold over the body gives, for each point, the variables used later.
   `Join` bodies are not recursive, so one pass is exact.
   What the pass knows of a place (its type, the place it was read from, the block it is a part
   of, whether it is a parameter, whether it is fixed, whether it was given) is **one row for
   the place, found once** (`PlaceFacts`), and never a table for each fact searched one after the
   other. (Decided 2026-12-27, FINDINGS E987, the executor's: with seven tables and up to six
   searches for who holds a place, the compiler took 1.74 % more instructions to build itself
   than the one installed, which FR-COMP-047 point 11 forbids; with the row, stage 8 took 6.5 %
   fewer than before, and wrote the same text to the byte.)
4. **Write the operations.**
   - A counted variable given to an owned position: if it is still live after, `Inc` first (this is
     the copy); if this is its last use, nothing (this is the move).
   - Given to a borrowed position: nothing.
   - A counted, owned variable that is dead at a point and was not given away: `Dec` there. At a
     `Switch`, a variable live before it and dead in one arm gets its `Dec` at the start of that arm.
   - `Ret v`: nothing for `v` (returned without a count, as the requirement says).
5. **Reuse.** A `Dec x` followed on the same path by a `Make` of the same size becomes `Reuse x …`:
   the runtime writes in place when `x` is the only owner, else allocates. Among the blocks that
   wait, one known at build time to have one owner stands before one whose count is asked (16 R13,
   *The choice of a block reads the owners*): this step runs after the tables of the owners. The block of a `Dec`
   *waits* along its path for that `Make`, through choices and joins: a join takes the blocks that
   wait as parameters, and a way that has none to give gives `()`, for which `Reuse` makes its
   block new. The blocks of one size that wait are a list, the last given first: a block given
   up goes to its front, a `Make` takes the front, and where more wait than values of the size are
   still to be made after a point, those at the back are let go there. **A join takes the lists of
   its ways by columns**: its i-th parameter of a size is the i-th block of each way, and `()` for
   a way whose list is shorter. A column is *sure* when every way has a block in it. So **every
   sure block stands before every one that may be none**, and no value takes a block that may be
   none while a sure one is let go: a block given up at a point is sure there and goes to the
   front; taking and letting go keep the order; and column i is sure exactly when every way has i
   sure blocks, since each way has its sure ones first. The order is all that is kept; whether a
   block is sure is said by where it stands, and nothing reads it. As many columns are sure as
   the way with the fewest blocks has, which is the most any rule could keep. On every path a
   block given up is used once or let go once, and the verifier of the pass says so of every
   function. (Decided 2026-12-27 for the build after 1.1.68.188, FINDINGS E967, on the
   executor's proof. Not chosen: the block given first goes on, as it was first written: where
   one way of a join gave no block, the later value took a block that is `()` on that way and a
   sure one was freed; the parameters of a join in another order than their columns, which
   breaks the sentence in bold; a mark on each block that says whether every way gives it, as
   this text had it for an hour: no program gives another result with it than without, so it is
   a fact nothing reads. A block is not followed by its name through a join: a column holds one
   way's block on one way and another's on the next, and that is what makes it sure.) A write of a `mut` field
   (FR-COMP-037) is the same rule: the write takes its target owned. A tensor is written through (16,
   R5). The parts of a value at its last use are taken (16, R4). A built-in says how it takes each
   parameter in its row (16, R3). A loop that is the last use of a tensor takes its block by the
   same rule (`Renew`). `Reuse`, `Renew` and `Unpack` say `Sole` where the build knows the one
   owner, and `Asked` where the runtime must look (16, R13).
6. **Cancel.** An `Inc x` and a `Dec x` with nothing between them that can free `x` are removed.
What FR-COMP-002 calls RMM1 (no counter touched when the flow is known) is the result of steps 2, 4
and 6 on such code; RMM2 is what remains. It is one algorithm, not two sets of mechanisms.
**Decided:** FR-COMP-002 is rewritten in step 4 to state the behaviour (what is counted, when, the
traces of its AC2). The alias table (`RCmmAlias`) and `rg_cmm_drop_unless` it names are in no source
and are not built. The traces of AC2 are the acceptance test of this pass.
**Replaces:** the eleven mechanisms of 00 C6; 276 hand-written memory instructions; the borrow masks
with their exclusion lists; the plain and tail copies of the drop logic.

### Inlining (`inline`)
Over the components of the call graph, callees first. A function is inlined at a call when the
call is not of the function to itself and either its body is under a size given by one named
number or that call is the only place of the program that reaches it (16 R23); and, where the
function that calls is one that calls itself and goes on after the call, only when its room
does not grow by the opening, whatever the size of the body (16 R23, *Opening never makes the
stack deeper*; decided 2026-12-30, not built in 1.1.70.2). The walk opens
the calls of functions in no cycle, to any depth; the calls of functions in a cycle are opened
by one pass after it, which reads every body as it stood before the pass, so a call that a
copy brings is not opened (16 R22, which says why and what was not chosen; until 2026-12-28 no
call of a function in a cycle was opened). A step of stage 8 that makes
functions after this one offers their calls to this same rule (16 R24). Inlining is substitution of atoms
for parameters and fresh numbers for its variables and labels; its `Ret` becomes a `Jump` to a join
made at the call. It is by symbol, so a local can never be mistaken for a function.

### Loops (`loops`) — FR-COMP-031, FR-COMP-036, ADR-0021
A fused loop is a value, never a text:
```
type MLoop = space: [MAtom]                    -- the size of each index
           , reads: [(MAtom, [Int])]           -- a tensor and which indices of the space it uses
           , body: [(MVar, ScalarOp, [MAtom])] -- scalar steps, each defined once
           , out: MOut                         -- to: Fresh kind | Renew Owner MAtom | Into MAtom | Number
                                               -- at: the indices of the space its place uses
                                               -- folded: Maybe ReduceOp, for the indices the place lacks
           , kinds: element kind of each read and of the result, from the types
```
- **Made** by the lowering from `Each` of T: the checker already found the index space and typed the
  scalar body. Recognition happens once, on types. `reads` and `body` are lists of any length: no
  number of tensors or of statements ends a loop. `out` is `Into t` when the statement has a left
  side with indexes, for any number of them: the tensor itself, never a new one (16, R5).
- **Made also** by stage 8, from a function that calls itself and does, each round, scalar steps on
  one place of tensors (`range as loop`; 16, R16). A round over a region becomes one in the copy
  made for the form of that region, where the number of its axes is known. It is the same value,
  so joining, writing in place, the verifier and every back end read one form. No other pass makes a `Loop`, and no pass
  reads the name of the function it makes one from.
- **Kinds.** Always known where a `Loop` is made: from T for an `Each`, and for a round from the
  types of M, which hold the kind of each tensor. A round over a tensor whose kind is a variable
  becomes a `Loop` in the copy made for the kind (16, R17), not before.
- **One table of scalar operations** (`ScalarOp`: what it takes, what it gives for each element kind).
  The verifier, the kind rules, the printer and each back end fold over it. Nobody restates it.
- **Elements of any kind; operations on numbers** (decided 2026-12-30 by the design session, on
  the form the executor proposed; the owner's rule is FR-COMP-047 point 9, that no right program
  is refused for want of code; not built in 1.1.70.2). The kind of an element is data of each
  read and of each output, and one of the kinds is a value with holders. A row of `ScalarOp` is
  given numbers, as the table says, and a fold is a row of it; a read and an output are of any
  kind. So a loop with no operation moves elements of any kind: the diagonal of a tensor of
  values, its axes in another order, a part of it written where it lies. One rule says what an
  element with holders asks, and stage 9 writes it from the kind, as it does for a tensor of
  copies of a value (`MadeCopies`, 03 §7) and for one element written (`value written at`):
  - **A tensor holds one holder of each of its elements.** An element read in a loop is lent by
    its tensor; the output that stores it gains a holder of it before the store.
  - **A place holds a value or is not set, and the output says which.** A new tensor that folds
    nothing is not set, each place written once: the store alone. The block of a tensor read for
    the last time (`Renew`) and a tensor written where it lies (`Into`) hold a value at every
    place: the one that was there is read before the store and let go after it, in that order,
    since the value stored may be the one that was there or a part of it.
  - **A tensor made apart is a whole tensor.** Where the guard of an `Into` makes the tensor
    apart, it is made as the runtime copies a tensor of values, every element with a holder of
    its own, and never as a block with nothing set. So the line above has no exception, and the
    elements the loop does not write are there.
  - The type of the element, which says how a holder of it is counted, is read from the type
    of the tensor in M and is no field of the loop. A kind of values has no lanes: that is a
    datum of the kind in the table the selection reads, not a condition on the loop.
  The verifier: every argument of a `StepOp` and of a fold is of a number kind; no kind is a
  variable after the copies made for a kind. Stage 8 counts the tensor as one value and does not
  see its elements; the test of this rule is therefore of the memory when the program ends (as
  many blocks freed as made), for each form of output, on the three targets. Cost: one gain for
  each element stored and one letting go for each place that held a value, in proportion to the
  elements. *Not chosen*: a check that refuses these forms (the state until this day: the code
  was missing, and the lowering had an internal error behind the check); gains and lettings go
  as statements of M inside a loop (the counts of stage 8 are over variables of a function, and
  an element is none: a second home for the count of an element, which stage 9 already has);
  a tensor made apart as an empty block filled before the loop (two forms of one tensor, and a
  place that is neither set nor not). Where the tensor read has one holder and is read for the
  last time, its elements are taken and not copied: 16 R28.
- **An index the result lacks is folded.** The place of `out` names the indices of the space it
  uses. An index of the space that the place lacks is folded by a `ReduceOp`: the element of
  `out` starts at the value that leaves the operation as it is (0 for a sum), and each place of
  that index adds to it, in the order of that index. Where the result goes (`to`) and what is
  folded are two facts, so they are two fields: a folded result is a new tensor, the block of a
  tensor of one owner, the tensor of a left side with letters, or, where the place has no index,
  one number from all (`Number`, the `Fold op` of the text before). The verifier: `folded` is
  there exactly when the place lacks an index of the space, and `Number` has the place of no
  index. So a product at letters (FR-COMP-010 point 2: a letter of an
  operand that the result lacks is summed) is a `Loop`, made by the lowering like any `Each`: the
  space is the letters, each operand is a read at its letters, the body is their product, `out`
  is at the letters of the result with the sum. It is so for any number of operands and of
  letters, and there is no routine of the runtime for a product. The sum of an element is in the
  order of the folded index whatever the order of the others (16, R10), so every target gives the
  same bits, for a `Real` too. Decided on 2026-12-20 by the design session (FINDINGS E529): the
  product was a call of a routine that read each element through its letters at run time,
  20 to 33 times the time of the compiler before for two matrices of 400 and of 800, so 16 §4
  did not hold. Not taken: a form of M for a product, read by its own pass (a second kind of
  loop: no version by level, no joining, nothing R10 orders); a quick path for two axes beside
  the routine, as the compiler before had (law 4).
- **Joining.** Two `Loop`s in a row over the same space, where the second reads what the first makes
  at the same indices, become one: the bodies are put end to end and the read becomes a variable.
  This keeps the invariant that exists today: element `i` of every input is read before element `i`
  of any result is written. Two loops are in a row also when what stands between them can wait:
  a statement that cannot act, or a count, goes after the loops when the loop past it reads
  nothing it makes and writes in place nothing it reads (FINDINGS E527).
- **Writing in place.** A loop whose `out` is `Into t` and that reads `t` at other indices, or reads
  another tensor that may be the same memory, is legal only if they are apart. That is asked at run
  time once (`Prim Apart`), with the loops as written on the other branch: a `Switch` in M. On that
  branch the value is made in a block of its own and then written into `t`, so `t` is the same
  tensor on both. `Apart` of a tensor with one owner is known at build time (16, R13).
- **Repeat** (FR-COMP-036). One analysis, `recursion shape`, answers for a function that calls itself:
  for each parameter, is it a *counter* (changed by a constant toward a stop the first clauses give),
  a *state* (replaced by a result of the body), or the *same*; and how many times the body runs, when
  that is a formula. Four users read its answer: the tail call that becomes a jump, the round that
  becomes a `Loop` (16, R16), the entry and the round of a function that calls itself last (16,
  R12), the loop of a processor operation. It
  reads the structure of M, never statements that another pass printed. A function needs no count
  to be an entry and a round, and M has no way of writing: the place of the counter and the form of
  the stop are not there to be read. What a round pays beyond its work is the value `round costs`
  (16), which the driver prints for `ridgunc steps`.

### Processor operations and `idem`
- `arch ::` (FR-COMP-034): the variants are parts of one symbol (03). A call of the operation is a
  `Call`; `Prim (Cpu instruction)` with vector operands appears only inside the variants. Which
  variant runs is chosen once at start by the features of the processor: a table of the runtime
  filled from the `Attrs`. The portable definition is the variant every target has.
  In a loop the choice is not made each round. A loop that reaches an operation has a version
  for each set of features (the levels, the variants reached); in a version the call is a call of
  the variant its set gives, which `inline` opens, and the choice stands once before the loop
  (16, R18; FR-COMP-034 point 5). So a call through the table is a call outside every loop.
  A round over rows takes as many rows a turn as the widest `by` variant of its version asks,
  then by halves down to one row; where no variant says `by`, the width worked out from the
  rows the target keeps in flight, its vector registers and the groups a row keeps alive (16, R18,
  a turn of several rows; FR-COMP-034 point 6). What the count of a round bounds (a counter that
  stays a word, a place at it) is asked once at the entry, which then runs a copy of the round
  with no such test (16, R19).
- **No size of a group and no element of it is refused** (decided 2026-12-30 by the design
  session, on the forms the executor proposed; the owner's rule is FR-COMP-047 point 9; not
  built in 1.1.70.2).
  - *The elements of a group written.* The operands of the call that makes a group are the
    items of its list, as atoms, got by one function that every reader of that call asks. An
    item is a number written or any other atom. One rule for both, at two moments: the value is
    cut to the element (FR-COMP-034 point 12), a number written at the build, any other by the
    operation. The check keeps the count of the items against the type and nothing else.
  - *How many lanes.* The number of lanes a group may have is no rule. What stays is one bound,
    of what is held in registers: the lanes of the widest register of any row of the table of
    targets at the narrowest element, computed from the rows and written with that reason (01
    A5). A group past it is held as a tensor, as a group of 64-bit elements already is, and an
    operation on it runs over the tensor in turns of groups that fit, which is the round over
    rows of the lines above. So nothing new is built for it.
  - *The widths of `by`.* No list of them. The least is 1. A variant is taken where the row of
    its instruction has a form at that width. The row of an instruction holds every form its
    processor has, so a variant at a width with none names what the processor lacks: a fault of
    the program against its target, a `Diag` at the variant (the same ground as a program that
    does not fit its target, 01 A5). A form the processor has and the row lacks is a fault of
    the table, to repair there.
  - *The word after `on`.* A word that names no row of the table of processors names nothing:
    a `Diag`, as any unknown name. A processor the table has and no target of this build takes
    leaves the portable definition, and `ridgunc steps` names the variant (01 A5).
  - *A group at another width* (`group as`) is a new value. In registers it is the same bits
    and no instruction. Of a group held as a tensor it is a tensor of the element the type
    writes on a copy of the bytes: the copy is the loop a tensor written with letters already
    makes, its one axis onto itself, and `MadeShaped` gives it the other element. The check has
    said the bytes are whole elements of both widths. Until 2026-12-30 this text gave the
    tensor on the same data, and its reason was wrong: it said a write in place asks who else
    holds the data. That is so of a write the build chooses (`Into`, `Renew`). A write the
    program writes is seen by every holder (07; FR-COMP-031 point 16), so `back_(0) = 77`
    changed the group `back` was made of, and only when the group was past the registers: one
    program with two answers by a size that is no rule of the language (FR-COMP-047 point 9).
    Found by the case `group_of_more_lanes_than_the_registers_hold` before any install.
    *Not chosen*: the same data (above); a round that stage 8 writes, a join that counts rows
    with a read, the change of width and a store of each (a third way to make a loop). The copy
    costs its bytes once, for a group past the registers only; to leave it out where nobody
    writes either tensor is a fact nothing finds today, and no program is known that needs it.
  - *The bound is of one group in registers and is no rule of a turn.* A turn of `by g` over
    rows of n lanes is a group of g times n lanes as any other: within the bound in registers,
    past it a tensor. So no variant is left out for the size of its turn, and what a variant
    does on rows of many lanes does not change. Its cost, said as it is (the executor's
    reading of middle/opt/turns, 2026-12-30): a turn is written out for its rows, one
    statement a row for each read, write, counter and operation on words of the round, and one
    position a lane for each pick, so a turn costs g times what a row costs. g is a number the
    program writes, and every g builds and runs, 3 and 5 as well as 8 and 16. *Not chosen*: a
    variant not run when its turn passes the bound (it changes what present programs do, for a
    bound that is about registers).
  - **A turn has the rows the registers hold** (decided 2026-12-31 by the design session on
    FINDINGS E1242; the form is the executor's of the same day, taken in the stead of the first one;
    written in its tree of 1.1.70.3, read by the design session, not built). What a variant says is
    what one row gives, so its answers are the same in turns of any number of rows. A variant written
    `by g` is run for g rows at once, or for the most rows whose widest group, side by side, the
    registers of the level hold together, when g is more (`rows at once`). A row whose group alone
    is past them goes by itself. The rows left are done in narrower turns, as 16 R18 says for every
    round. So:
    - the statements of a turn are bounded by the registers of the level, and not by the number
      the program writes: `by` 256 and `by` 1 024 write the same number of them;
    - no value has to cross from one part of a turn to another, so no tensor is made for one;
    - where two variants come to the same rows, the one written for fewer is taken;
    - a variant run for fewer rows than it says is no silent limit: `ridgunc steps` has a line for it,
      with both numbers (01 A5).
    Its case: the same program with `by` 256 and 1 024 gives the answers of the portable definition,
    and the statements written are the same number for both.
    *Not chosen*: the turn cut at each operation it gives g rows to, with a round of one row between
    the cuts and a tensor of g rows for each value read past one (the first form, the design
    session's: it writes one row whatever g is, and pays for it with a pass over memory for each cut,
    in a loop that is there to be fast); each statement of a turn written as a `Loop` over rows
    and lanes (a second form of every kind of statement).
  *Not chosen*: 64 kept as a rule of the language with its reason unsaid; a second way to hold
  a large group; a variant with no form left out in silence for the portable definition (a
  misspelt width would build and run slower with no word).
  An operation over each group of a tensor has no loop of its own and no rule of its own in stage
  5. It is written with the map that goes along the groups and gives each one whole
  (`m_(, arg) map f`, FR-COMP-010 point 3). That map is a function of the runtime library that
  calls itself over the places of a region (16, R16); R7 gives its copy for the operation, and in
  the copy the call of the operation stands in what the round repeats, so R18 holds for it as for
  the round over the rows of a table a program writes itself (FR-COMP-034 points 5 and 13). The
  step of such a round is group code on the axis given whole, where R16 says scalar steps: the
  axis given whole has the size of the group, and the round is one over rows.
  Not chosen (the design session, 2026-12-25, FINDINGS E836): a rule of stage 5 that reads the
  last letter of an operand as the one that goes round inside the group when the parameter is a
  group. A letter would mean one thing or another by the type of a parameter far from it, a
  second loop over groups would stand beside the round over rows (law 7), and it is a form of the
  language its owner has not decided.
- `idem ::` (FR-COMP-035): a wrapper `MFn` made here from the attribute: look up the arguments in
  the table of the function; found → return; else call the body and store.
Both go down through M and L like any code. There is no second lowering that writes LLVM text.

### Reachability (`reach`)
A worklist from the roots (for a program `main`; for a library its exports; for `--so` the exported
entries) over the symbols each `MFn` names in `Call`, `Closure` and global atoms. Unreached functions
are dropped. It runs once, after inlining. Nothing later asks "was this helper kept" to choose code.

## Verifier and printer of M
Checked after each pass in the test build: each variable defined once and before its uses; each
variable defined once in the whole function, whatever the path and whatever the type (planned for 1.2.0.0, in the code since 1.1.70.1:
one table of the first definitions, and each later definition is a fault. Until then the verifier
said a second definition on one path, and one with another type, and let two values of one type
under one name on two paths pass; the passes after keep what they know of a value by its name, so
what was true of one was believed of the other: FINDINGS E1145, E1142). Stage 7 gives it so from
1.1.70.3: where a function is written, a place the code writes on two paths (the condition of an arm asked on
each path that reaches it, a `||` line read in two arms) takes a name of its own on each path after the first
(`places apart`, an operation of M). After stage 7 each pass gives M so by itself: one that copies or
makes code at a place names the second as it writes (`name bound`: the ends of a call opened, the tensor of a
group made on each path that reads it), and one that writes a whole function again sets its places apart as its
last step, on what it wrote (the joins parted). No pass repairs what another gave. The line of stage 8 is data,
a list of its passes, and the test build folds that same list and asks this verifier after each: a build pays
nothing for it. Until 1.1.70.1 the verifier was asked of what stage 7 gives only in `dump --stage 7`, and once
at the end of stage 8; one walk before the modes of the program were read parted the names for every pass
before it, so from the opening of calls to that walk the passes read M with one name for two values (decided
2026-12-30 by the design session, on what the executor found by asking the verifier between the passes); each
`Jump` goes to a `Join` that encloses it with the right number of atoms; every body ends in `Ret`,
`TailCall`, `Jump` or `Stop`; after `own`, on every path each owned counted variable is given away or
`Dec`'d exactly once. The last check finds a leak or a double free at build time, at the function
that has it. In every pass: no `Let v (Call …)` is followed by `Ret v`; it is a `TailCall` (16, R1).
After `known owners`: every `Sole` has one owner on every path (16, R13).

## Cost
Lowering and each pass are linear in the size of M. The fixed points (parameter modes, inlining
order, fresh results, sole parameters) run over the components of the call graph computed once,
by `settle over`: a function is read once and once more for each change of a fact it reads, so
each costs the edges of the graph times the height of its lattice (01 A4; FR-COMP-047 point 11).
