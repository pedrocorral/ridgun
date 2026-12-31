---
id: DESIGN-COMP-16
title: The optimizations of the catalog as general rules of the design
status: accepted
related: [ADR-0047, ADR-0048, FR-COMP-047, FR-COMP-001, FR-COMP-002, FR-COMP-004, FR-COMP-010, FR-COMP-011, FR-COMP-031, FR-COMP-034, FR-COMP-036, DESIGN-COMP-STONE, DESIGN-COMP-03, DESIGN-COMP-06, DESIGN-COMP-07, DESIGN-COMP-13, DESIGN-COMP-14]
read_when: Before writing any pass of stage 8, the ownership pass, the calling rule, the LLVM generator or the parallel part of the runtime; before saying that a change keeps the speed and the memory of today.
---
# 16 — The optimizations of the catalog as general rules

`docs/etc/compiler_optimizations.md` lists 23 optimizations (`OPT-001` to `OPT-023`), one rule ("tail
calls stay last") and four contracts with the memory management. FR-COMP-011 requires each as
behaviour with a measure of time and memory; FR-COMP-047 requires the general rule each is an
instance of, with no shape, name or size at which it stops (ADR-0048, which lists the seven mistakes
of the present code that these rules answer). The files 00 to 15 did not name them. This file does: each one is
a **general rule with one home**, or it is already the result of a rule the design had. None is a
clause for a name or for a shape. Where a rule was missing, it is added here and in its stage.

The catalog's incidents say why this is design and not polish: a tail call lost made memory grow
with the square of the input and crashed the machine; a clone where a move was right made a linear
loop quadratic.

## 1. The rules that were missing
**R1. A call in tail position is `TailCall`, and nothing can follow it.** It is so by the data: in M
`TailCall` ends a body (03 §7). The verifier of M refuses `Let v (Call …)` followed by `Ret v`. So no
pass can put a drop, a move or a store after such a call: it has nowhere to write it. Every target
turns `TailTo` into a jump that frees the frame first, with any number of arguments: a target that
cannot is not in the table (law V: a loop of tail calls never runs out of stack on one target only).
FINDINGS E1251: up to 1.1.70.2 the copy of an operation for several rows, where the operation ends
on a call of another, gives a value back after that call, against this rule. The pass after it
mends it, and no program is known that was built wrong; repaired in 1.1.70.3 by the one step that
writes the last calls (the executor's reading, 2026-12-30).

**R2. A parameter is owned when a tail call gives it a variable the caller owns.** If it were
borrowed, the caller would have to free the variable after the call, and R1 forbids that. This is
one more line in the rule of the modes (06, `own` step 2; "Counting Immutable Beans" has the same
line). It replaces the list of functions that never borrow.

*The function value of an `Apply` is an operand of that kind* (decided 2026-12-30 by the design
session on the executor's finding and proposal, for 1.2.0.0; FINDINGS E1138). An `Apply` does not
know its callee, so the mode of the function value cannot be settled callee by callee as that of
a parameter is: it is one for every `Apply`, and by the line above it is *owned*. A call that
goes on using the value gives it a holder before the call, as it does for any owned parameter;
a call that is its last use gives it as it is. The entry of a function value (`ClosureLink f k`)
takes what the value holds out of it with `Unpack` (R13: the block itself where the count is
one, a holder for each counted value and one count less where it is not) and calls `f` in the
last place; so by the same line the first `k` parameters of a function reached as a value are
owned. One entry for each `k`, as before: there is no second entry "for a call in the last
place", and no mark on the call that says which kind it is.
- Why: as built up to 1.1.70.0 the function value is lent. A function that owns the last holder
  of the value it calls last, directly or inside a list or a record it owns, must let it go
  after the call, so the call is not last and R1 is broken where the data cannot show it:
  `held in ((f:_)) n = f n` grows the stack by about 140 bytes a round (3 000 000 rounds: 424 MB
  on x86-64, and the program stops on wasm32; the executor's figures, the same in 1.1.69.0).
  A program written with continuations cannot run at all at length. 03 §7 already says that a
  long recursion through a function value uses no stack.
- What it costs: a call of a function value that is not known at build time pays one count
  where the caller keeps the value, and the test of `Unpack` in the entry. A function value
  known at build time is called by its copy (R7) and pays nothing, before and after.
- What it gives beside the stack: what a function value holds is let go when its code has read
  it for the last time, and not when the whole chain of calls returns.
- Its cases: a recursion of 3 000 000 rounds through a function value taken from a list the
  function owns, and one through a chain of a million continuations each made by the one
  before, on the three targets, the stack and the memory flat; the unit of the entry: a value
  with one holder is taken apart with no count written, one with two keeps what it holds.
- Not chosen: the value owned only where the call is last (two entries for every function
  reached as a value, or a mark read at each call: one rule in two forms); what the caller
  owes kept in a list of the thread and let go later (hidden state that grows with a round
  that never returns).

**R3. A built-in says how it takes each parameter.** A row of the registry (03 §2) gains, for each
parameter, `owned` or `borrowed`, and `reuses k` when the entry gives back parameter `k` written in
place if it has one owner (text append, list prepend and append, record update). `own` reads the row
as it reads the modes of a function. So a text or a list grown at its last use is grown in place
**at every position**, not only in a tail call, and the runtime entry grows the buffer by doubling.

**R4. The parts of a value at its last use are taken.** When a counted variable is freed just after
some of its parts were counted, `own` writes `Unpack x parts` in place of those `Inc`s and that `Dec`.
With one owner the parts are taken and the block is free for `Reuse`; with more, the parts are
counted and `x` is released. A value that something else holds keeps all its parts (Perceus, "drop
specialisation"). It holds for every record, constructor, tuple and list, for every part.

**R5. A tensor is written through.** FR-COMP-011 point 3: a write in a helper is seen by the caller.
So a write of a tensor takes its target **borrowed**; it never copies, and it does not make the
parameter owned. `Reuse` is for values; it does not apply to a tensor write. (06 said "the write
takes its target owned": that would copy when the caller still holds the tensor.)
This is every write: one element, a row, a column, and every element with any number of indexes
(a loop whose `out` is `Into t`, 06). `Into` names the tensor itself, and M has no form that gives
the written name another tensor: a write that some holder does not see cannot be written. When the
loop reads `t` at other places, the value is made in a block of its own, then written into `t`; the
block lives for that statement (FR-COMP-031 point 16, FR-COMP-047 point 16).

**R6. `simplify`: identities of M, each true for every program.**
- A `Part k` of a value built in view is the atom it was built with. A `Switch` on such a value is
  its arm. An `Apply` of a closure built in view with all its arguments is a `Call`.
- A value built from all the parts of `x`, in order, by the constructor `x` is known to have on this
  path, is `x`. For a list: the first part put before the rest of the same list is that list. Not
  when the type has a `mut` field: a write tells the two apart (FR-COMP-037), so it is a new value.
- A list written before a list written before `xs` is one list written before `xs`.
- A `Let` whose variable nobody reads and whose right side cannot act is removed.
- An operation on whole numbers of a word that needs no statement is its value. The operand,
  when the other is the number that changes nothing for that operation on that side: 0 on either
  side of `+`, `or`, `xor`; 0 after `-` and after a shift or a turn; 1 on either side of `*`; 1
  after `/`; -1 on either side of `and`. The number that decides, where one does: 0 for `*` and
  `and`, -1 for `or`. The number two numbers give, as the processor gives it. Never of a real
  number (`x + 0.0` is not `x` when `x` is -0.0) and never of a tensor. `0 - x`, `1 / x` and a
  shift of 0 by `x` stay operations. One function says it, and the lowering of regions asks that
  one for its own operations. Without it the work after a call (`r + 0`, or what opening a
  function with a known 0 leaves) stays, and the call before it holds a frame. (Said 2026-12-30
  by the design session on the executor's finding, FINDINGS E1180; not built in 1.1.70.1, where
  only an operation on two numbers was worked out.)
- A block that only gives its parameter back is no block: a jump to it is the return of what the
  jump hands it, and a call of a function of the program or of a function value whose value that
  return gives, with nothing between, is a call in tail position. It is asked of every such block
  after any identity, since an identity can take away the work that stood after a call (06,
  "A tail position is known by the continuation"; FR-COMP-047 point 1; said 2026-12-30 by the
  design session, not built in 1.1.70.1).
- A value given to a join and only taken apart after it is not made (FR-COMP-047 point 5;
  `joins parted`): the join is given what tells the value from the others of its type and the
  parts its code reads, in place of the value. **Through any number of joins** (decided
  2026-12-30 by the design session, on the executor's reading of the pass: as built, a join
  whose every jump only passes on the parameter of another join is left whole, and so is the
  one before it, and the block is made; built in 1.1.70.3 as `params reached` of
  middle/opt/parted, brought forward from the version after it for FINDINGS E1223: two joins
  taken apart in one walk gave the slots of the first, which may hold nothing, to the second,
  and the inner values were kept whole). The parameters taken apart are one set of the
  function, found in two steps, each of which ends:
  1. the largest set of parameters of joins of which the code of the join does nothing but
     take the parameter apart (a choice on it, a read of a part) or give it to a parameter of
     the set. Begun with every parameter; one given whole to anything else (a call, a value
     that is made, the return, a parameter outside the set) leaves it, until none does;
  2. of those, the parameters a value built in view reaches: given by a jump, or given on by a
     parameter of the set that one reaches. A parameter no built value reaches stays whole:
     to take it apart would read parts on paths that never ask for them.
  A jump that gives a parameter of the set a value built in view gives the atoms it was built
  with; one that gives it a parameter of the set gives what that one stands for; one that gives
  any other value takes it apart there, once. So a join that must keep the value whole is no
  member, nothing it gives counts as built for the next, and no round of the pass writes again
  what the round before wrote. A row of joins costs one walk (01 A8; FR-COMP-047 point 11).
  One thing the code adds, by its header (the executor, 1.1.70.3): a parameter that may hold no
  value where a jump gives it on to another, or that is given one that may, is taken apart
  together with that other or not at all, for nothing can be read of such a value at the jump.
  **On the table of the statements (01 A4) it is two rules**, each about one join and what
  touches it, in place of the three walks and the two forms (`AsWays`, `AsTagged`) of the pass
  (the executor's form, 2026-12-30, with the design session's changes; not built):
  1. *A parameter taken apart.* It leaves its join, and its number and its slots come in its
     place, when no read of it takes it whole and some jump gives it a value built in view. A
     read is not whole when it reads a part, chooses by constructor, or gives it to a parameter
     that nothing takes whole. How many take it whole is a count kept with the parameter; one
     that comes to 0 puts due those that give to it. A join goes only forward, so the counts
     give the same set as the two steps above. What it is given on to, and a slot that may be
     empty and is given to it, are taken apart with it.
     The number that stands for a constructor is told by the constructor alone (one more than
     that of its symbol: M holds no list of the constructors of a type), never by which joins
     were met: so it is the same in every join, and a parameter hands it on. 0 is given for a
     value not in view that is of none of the constructors the choices of the set ask, and for
     no other: one whose constructor is in view gives its own number, asked or not.
  2. *A jump whose choice is known.* Where the code of a join begins with a choice on a
     parameter of its own, and what a jump gives answers it (a literal, a constructor in view,
     a fact of the path to the jump), the jump goes to that arm. The arms that are more than a
     last statement are made joins first, each with the parameters it reads. It holds for a
     number, a truth value and a text as for a constructor.
  A join whose code is one jump is that jump at each place that goes to it. A value not built in
  view that several jumps give is taken apart in one join they all go to, so the code does not
  grow with the jumps. An arm that takes a parameter whole and also reads its parts gets the
  value and reads them from it: where one jump reaches that arm the value is in view and the
  read is no load; where several do it is one load of a value that is made in any case.
  A choice whose every way is the same code is asked when nothing else is due, once, for all the
  choices of the function from the innermost out: what is joined puts due what follows it. Two
  ways are compared only when they have as many statements, so each choice a statement is
  compared at is at least twice as large as the one inside it, and all the comparisons are
  within n log n (the executor's form). Not when the first statement of an arm changes: two arms
  made equal by a change deep inside would stay two, and which are found would rest on which
  statement changed last.
  The mark of a `||` value rests on this (06, *A join is written once*): a bind known on some
  ways at one join and asked after another that computes nothing of it is the common case.
  How it is known to hold: after stage 8, a function whose text makes no optional holds no
  `Make` of one, over cases with such a bind through one join, two and a round.
  **A slot says in its type that it may be empty** (decided 2026-12-30 by the design session on
  FINDINGS E1252; not built). A join taken apart has a parameter for each part, and one that
  only some constructors fill holds nothing on the other ways. Up to 1.1.70.2 such a slot had
  the type of the part, so a pass that moved the read of a part up, by the rule that a part in
  every value of a type may be read wherever the value lives, moved it above the test of the
  constructor: a program with a `Maybe` of a record, read in two places and changed in the
  first, read memory that was not its own when the value was `Nothing` (1.1.69.0 to 1.1.70.1).
  The rule was right and the type was not. The form:
  - the type of such a parameter is `Slot t`, and three things alone may be done to it: it is
    **taken** (`q = Taken slot`, of type `t`), given to another `Slot t`, or let go, which asks
    whether it holds something. A read of a part, a count, a call take a `t` and never a slot;
    So no function is ever given an empty slot, and what a loop or a round reads before it of a
    parameter of its function is there: two rules of stages 8 and 9 rest on that, and nothing in
    M said it (the executor's reading, 2026-12-30);
  - the block a value gave up (`BlockOf`), which not every way to a join has, is a slot too: it
    may be given to the `Make` that would use it again, which asks whether there is one, as the
    let-go does;
  - `Taken` stands in an arm of the choice on the number of the constructor of that join, for a
    constructor that fills the slot. It costs nothing when the program runs. A value `q` lives
    from there on, so every rule that moves a read "wherever the value lives" is right as it
    is, and no pass asks whether a value may be absent;
  - a slot that every jump fills is no slot: its type becomes `t`, and `Taken` of a `t` is that
    value. So where the constructor is known when the program is built, no slot is left;
  - the verifier of M refuses a slot anywhere but in the three, and a `Taken` that stands in no
    such arm;
  - the form holds to the end of stage 8 and in what stage 9 receives, which writes nothing for
    a `Taken`. The counts, what is given up and what stage 9 reads early are steps that move a
    read or a let-go too; a slot read as what it holds from the counting on would leave each
    of them to its own care again. The let-go of a slot is the one that asks, by its type.
  - **The fault was in the compiler too** (FINDINGS E1254, closed by the executor's test of
    2026-12-30). A compiler built while 1.1.70.3 was made stopped in stage 8 with a fault of
    memory. One text of the compiler, with the repair of E1252, was built twice: by a compiler
    without the repair, and the result stopped; by that result, and the new one did not. Only
    the repair lay between the two builders. So E1252 had put the wrong read into the compiler
    itself. Which function had it was not looked for: any that reads twice a value that may be
    absent can be one. When a slot is `Slot t`, the verifier is run once over the compiler's own
    code with the repair taken out, as the test that it refuses such a read in a large program.
  - **A repair of the compiler is not in the compiler that first has its source.** The installed
    one, which has the fault, makes the first build of a version, and what it writes may be
    wrong without stopping. So the bytes of a version that repairs what the compiler writes are
    reached by two ways, from the installed compiler and from one that has the repair already,
    and are the same bytes. If the first way stops at its first build, the version goes in by
    the second, and its notes say so.
  With it the questions a pass asks of the name of a place (`may be absent`) and what it carries
  to ask them (`known there`) go: until then they are the repair, and each pass that moves a
  read or a count up a path asks them.
  Not chosen: the question kept in each pass (the next pass written forgets it, as this one
  did); a value made for the empty slot that any read may touch (a default: a wrong read would
  give a wrong answer in place of a fault).
- **The same across the calls of a cycle** (`values unmade`, middle/opt/unmaking; the executor's
  rule, accepted by the design session on 2026-12-31; not measured). A parameter of a function
  cannot leave it as a slot of a join does: a call gives a value at each place. So a function that
  is given a value built in view, by itself or by another of its cycle, at a parameter it only
  takes apart, gets a copy for what the value is made as. In the copy the choices on that parameter
  are answered and the parts its code reads are parameters. A call that gives a value not in view
  goes to the function as it is. The parameters are the greatest set, found as in 1 above. There is
  one copy for each set of parameters and what each is made as, one constructor deep, so they end.
  All the copies of a function are at most twice its size, and none that goes on after a call that
  comes back holds more words at a point than it does (R23). Where that would be passed a parameter
  is left whole: the one whose copies bring most code (statements, then words), never the last
  written; equal ones are all left, so no order decides; and `steps` says which and why. The
  rule runs twice, before and after the small calls of a cycle are opened (R22), and the second time
  meets the copies of the first. So the name of a copy says the function, what each parameter is made
  as, and which parts it takes: two copies of one name are one function, and a call goes to the one
  that is there. The bound of twice the size counts those already there. (By reading, the design
  session, 2026-12-31; the fault was found by the executor's tests, one name given to two copies.)

**R7. `specialise`: a function given a known function gets a copy for it.** A call that gives a
function known at the call (a declared function, or a closure built in view) to a slot of the
callee becomes a call of a copy of the callee made for that function. In the copy the parameter is
the function, and what the closure had captured are parameters. There is one copy for each pair
(callee, function), shared by every call.

Which parameters are slots (written out on 2026-12-24 by the design session; before, this rule said
"only applies or hands on unchanged to itself", which is narrower than FR-COMP-047 point 6 and than
R15, and was read both ways). A parameter is a slot when its function does nothing with it but
these three:
- it applies it;
- it hands it on unchanged to a slot of a function it calls: itself, or any other function of the
  program. (A function with variants for a processor is called by what the run chooses, R18; it
  has no one code to copy, and a function handed to it is a value.)
- it builds a function value that holds it, and the code of that function value does nothing with
  it but these three: what a function value holds is a parameter of its code, and a slot of it.
A parameter that is put into data, given back, compared, or handed to a parameter that is no slot
is no slot: where it is applied later, nobody knows which function it is. A parameter that a
function of its own part of the graph of calls gives another value is no slot either (`same`, by
`recursion shape` of M): its value changes from call to call, and a copy would ask for a copy at
each call. The slots are the greatest set that holds this: one walk backwards from the parameters
that are no slot, each closed once.
So a function that hands its function to `map`, a function that gives `map` a lambda around its
function, and a function that calls itself from a lambda are this one rule. The pieces of parallel
work (R15) are the first of the last kind.

The copies are finite. A lambda built in a copy holds the function of that copy, and the callee it
is given to gets a copy for it in turn. So what a copy is made for is a tree: the function given,
and for each function it holds, that function in the same way (an identity of 03 §10, never the
text of a name). No function lies under itself in the tree of a copy: a call that would give a
function `f` a function value in whose tree a copy of `f` already lies is not sent to a copy, and
gives the value. The functions of a program are finite and none comes twice on a path of a tree, so
the trees are finite. (The rule is the executor's, 2026-12-24.)

How many copies, and why their number has no bound of its own. Decided on 2026-12-24 by the design
session (the executor's FINDINGS E772).
- The copies of a function are as many as the different known functions that reach it along the
  calls of the program, to any depth. `v` known functions that go through `m` functions which hand
  them on ask `m` times `v` copies. A row of functions, each giving the next one of two lambdas
  that both hold what it was given, names twice as many different functions at each function of
  the row, and asks that many copies (measured by the executor: 4 copies for a row of 4, 73 for
  8, 1 170 for 12, from a text of 2 118 bytes; a row of 16 did not end in 60 s).
- That number is a fact of the program, not of how the stage works: for every call in it to be
  direct, each of those functions needs its own code. A generic function of C++ or of Rust given
  nested lambdas is made into as many functions, for the same reason.
- FR-COMP-047 point 11 measures a stage against what it reads and what it must give. `specialise`
  must give those copies. What it owes is that the cost follows them: the rounds of `open all`
  together take time and memory that grow with the size of the program and of its copies by at
  most `n log n`, not that size times the number of rounds. A round walks the functions that the
  round before made or changed, and no other.
- It is said, not silent: `ridgunc steps` prints how many copies each rule of this section made
  (R7, R16, R17, R20), so a build that is slow for this reason shows it in one line.
- **Copies up to the memory of the machine, then calls** (the owner, 2026-12-30: FR-COMP-047
  points 6 and 9, commit a9bdbf3e; the form is the design session's; not built in 1.1.70.2). A
  program can ask for more copies than the machine holds. The copies are made up to that
  limit, each counted before it is made. Past it no more are made and the build goes on: the
  calls left give the function as a value, and the function called applies it, which is the
  code it has as written. The build never stops for this and never ends by the limit of memory
  or of time of the machine; `ridgunc steps` names the functions left without their copies.
  Below the limit every copy is made: no other size bounds them.
  (For some hours of 2026-12-30 this said that the build stops there with a `Diag`, as the
  owner's decision. It was a proposal of the requirements session passed on as the owner's by
  mistake; the owner had not decided it.)
  - **One place decides, before each copy** (`copy held`): the statements of M made so far,
    the copy asked among them, times the bytes the build holds for a statement of M, against
    the memory the build was given. The sum begins at the statements of the program itself and
    not at nothing: the bytes for a statement are measured over a whole build, and a large
    program would otherwise pass the memory before the rule stops. A copy that keeps the sum
    within the memory is made. The first that would pass it is not, and none is after it, in
    that round of `open all` or a later one: one answer for the rest of the build, so the
    rounds end at once. The copies are asked in the order of the walk, which is the order of
    the numbers of the functions: which calls stay direct past the limit is a matter of speed
    and never of meaning (01 A7). The sum counts the code that is built, also a copy made on
    the way to another (a copy for two functions given is made in two steps, and the middle
    one is code).
  - *Taken out the same day* (2026-12-30, on the executor's reading of its own code for
    1.1.70.3, by laws 3 and 7): a count of the copies made before each round, of identities
    and no code. It decided nothing, since the sum above already counts each copy before it
    is made; it could not be made the one that decides without being less exact, as it saw
    the final copies and not the code built on the way; and it held the identities of the
    copies a second time, beside their names, to be kept equal for ever.
  - **The call that is left.** It is the call as it was before this rule looked at it: the
    function called as written, given the function as a value. Nothing new is built for it and
    no second form of a function exists. What rests on a copy is lost there and only there: a
    `map` given such a function is no `Loop`, and applies it at each element.
  - **Said, never silent** (point 9): `ridgunc steps` has one line for each function left
    without a copy it asked, with the function given and the memory that was reached.
  - It ends and costs nothing of its own: the trees are finite (above), the sum is one number
    kept with the walk, and no more copies are made than the memory given divided by the
    smallest function.
  - Two numbers come from outside the stage. The memory of the machine is asked once by the
    driver, at the edge, and is an option of the build: stage 8 does no I/O (law 2). The bytes
    for a statement of M are one number of the stage, with the case that measures it over the
    compiler building itself. A build that stays under the memory writes bytes that depend on
    neither number. One that passes it writes bytes that depend on the memory given: that
    option is then part of what the build was given, and the line of `ridgunc steps` says so.
  - Not chosen: a stop with a `Diag` (the owner: the build stops only for a fault of the
    program against the language; a limit of the machine leaves the optimisation out); a count
    by sums along the graph of the functions as written (two calls that hand on the same
    function are counted twice: a figure above the copies, which would leave out copies that
    fit); a bound by the cache of instructions (proposed and withdrawn the same day by the
    requirements session: the copies of one function for different functions run at different
    places of a program and do not compete for it); past the limit, the copies that pay most
    first (it asks the work of every call before any copy: a second weighing, for a case no
    program met so far has); a number of levels (below).

Why this and not another.
- A number of levels after which a function is given as a value: a guarantee that ends at a size
  (FR-COMP-047 point 9), and the level at which it ends cannot be read from the program text.
- Only a parameter that is applied or handed on is a slot; a function held by a lambda is a value
  (no row doubles then). A function `scale f t = t map (x => (f x) * 2.0)` that `inline` does not
  open would call `f` as a value at each element, and its map would be no `Loop` (FR-COMP-047
  points 6 and 14). `inline` opens under a size, so the guarantee would end at that size (point 9).
  Each function of the row has the very shape of `scale`: nothing that can be read in one function
  tells them apart, only how many stand in a row.
- One code for each function, and at each call of a value a choice among the functions that can
  reach it (closure conversion by flow; Reynolds 1972; Cejtin, Jagannathan and Weeks 2000): the
  size stays within the program times the functions. It is a second way to know what a call calls
  (FR-COMP-047 point 10), and a choice inside the loop of a map leaves an operation unknown in a
  version (R18).
- A copy only where the call is in a round of the function that takes it, or only where it takes
  little room (asked on 2026-12-25 with the figures of the compiler itself, FINDINGS E887: of
  7.7 MB of code, 2.3 MB are copies made for a function given; `map` and `fold` 1.5 MB of them;
  a function of M that applies its function to the atoms of a statement, 15 copies of 8 KB).
  Both end the direct call at a size or at a shape of the function that takes it (FR-COMP-047
  points 6 and 9), and a program cannot read from its text which of its calls are direct. The
  rule stays whole. What the figures show is something else: a function given that only reads a
  table is data passed as a function, and the repair is the data (law 1): the table is the
  parameter, one function reads it, and no copy is asked. The names of the symbols were so
  (`Sym => String`), and are a value now.
`map`, `filter`, `fold`, the tensor maps and every function the user writes with a function
parameter are this one rule. They are Ridgun code of the runtime library; no stage knows their names.

**R8. No call receives the address of a slot.** In LLVM the slots are local values that no call
takes, so LLVM keeps them in registers. A direct call passes its arguments by value, for any number of parameters and of slots: a size
changes how many registers are used, never whether the rule holds (FR-COMP-047 point 9). A function
reached through a closure has a second entry that reads them from the closure's call and calls the
first. An entry of the runtime that must write through an address gets a temporary. `OPT-009`,
`OPT-013` and `OPT-015` were three repairs of this one fact.

**R9. What cannot change is said to LLVM.** A load in L carries `Fixed` when `repr` says the word
cannot change while the value lives (a tag, a rank, a size, the address of the data of a tensor). A
row of the runtime entries carries `fresh` when the entry gives memory nobody else holds. An
element of a tensor says which blocks it may lie in (`Reach`, 03 §8). The LLVM generator writes
`!invariant.load` from the first and what it says of blocks apart (`alias.scope`, `noalias`) from
`Reach`, and from nothing else. `fresh` is read by stage 8 (R13: a fresh result has one owner).
It is not said to LLVM as `noalias` on the result of the entry: an element is a step from the
address of the data, and that address is a word read from the block, so a promise about the
pointer to the block does not reach the elements; what reaches them is `Reach`, which says the
fact where it holds. (Until 2026-12-28 this rule asked `noalias` from `fresh`, which was never
built. The design session held to it by its own reasoning that day and was wrong: the executor
read the text for LLVM of a program of tensors with it and without, nine loops of several
lanes and the same six tests of overlap in both, and the six come from what `Reach` could not
say. FINDINGS E1040.)
`Reach` says of each output of a loop what the build knows: an output made by the loop (`Fresh`)
is a block nobody else holds; one that takes a block at its last use (`Renew`) is no other
tensor's, whether its owner is known or asked, by the one question `write misses` (R14) that
the reads moved out of a loop ask too; two outputs of one loop are two blocks.
What an element says of an output holds for one run of the loop that has the output, and no
longer: a block let go and taken again may be the block read in the next round. So the generator
for LLVM says where each output begins to hold (`noalias.scope.decl`), before the innermost loop
that holds every element that names it, found from L itself; L gets no statement for it. An
output whose elements lie in no loop is not said to LLVM at all. A wider place would say apart
two elements that are one block a round later, which is a wrong result at some width of the
lanes; a narrower one only says less (2026-12-28, with the executor's reading).

**R10. The order of the indices of a loop.** In an `MLoop` with more than one index, the innermost is
the index that the most reads step by one. The operation of a loop is chosen outside it: the body
holds no choice of operation (06, the table of `ScalarOp`). The place of `out` counts as a read
here. An index that `out` folds (06) keeps its own order in the sum of each element wherever it
stands among the others, so the order of the indices changes the time, never the result.

**R11. No rule.** The catalog's `OPT-006` was a hash built into the compiler that was given the
pieces of a concatenation. SHA-256 is code of the crypto library since 1.0.56 (FR-COMP-022,
FR-COMP-034), and no built-in reads a text in pieces: a row has no such column, and `simplify` has
no such identity. The number stays so that R12 to R15 keep theirs.

**R12. A function that calls itself last is an entry and a round.** When every call a function makes
of itself is a tail call, `entry and round` writes it as two functions with one body. Callers
outside call the *entry*; its self calls go to the *round*; the self calls of the round go to
itself, and are `Again` (R1). It does so when `recursion shape` shows something to gain: a parameter
that each round replaces by a value the body makes, or a `Let` that cannot change. Two facts then
hold of the round, by rules the design already has:
- Its callers are the entry and itself, so each parameter has the mode that those calls give (R13).
- A `Let` that every round reaches, whose operands are `same` parameters or constants, and whose
  right side cannot act, stop or reserve and reads only words that cannot change (R9: a size, two
  shapes compared, `Apart`; never an element of a tensor or a `mut` field, which a round may
  write), is a parameter of the round: the entry computed it on its own way to the call. Where the path to the self call has
  tested it (the call lies in an arm of a `Switch` on it), the round holds its value and the test
  is not made again (R6).

A round needs no count known before the first time: a stop that reads the state is a round like one
that counts. And M has no "way of writing": a guard, an earlier clause and an alternative are one
`Switch` (06, `match`), and `recursion shape` gives the part of each parameter from what the call
puts in its place. Where the counter stands and how the stop is written are not data that a pass
can read (FR-COMP-047 point 14).

**R13. One owner is known at build time where it can be.** Every operation that lets a value go
or takes its block, `Dec`, `Unpack`, `Reuse` and `Renew` (below),
carries `Owner = Sole | Asked`. `Asked` tests the count at run time. `Sole` is the write in place with
no test. After the counts of `own`, `known owners` marks `Sole` each one whose variable has one owner on
every path: it was made there (a `Make`, a `Fresh` loop, a `Reuse`, a `Renew`, a call whose result
is fresh), or it is a sole parameter, and no `Inc` of it lies between. Two tables say the rest. Each
is a fixed point over the components of the call graph that only loses rows (01 A4):
- *fresh results*, callees first: the result of a function is fresh when every `Ret` gives a
  variable with one owner: one made in its body, or a parameter of it that is sole (below),
  which the function hands on as it got it. The result then rests on that parameter: where
  the parameter loses its one owner, so does the result, and all that rests on it.
- *sole parameters*, callers first: an owned parameter is sole when every call gives it a variable
  with one owner, at its last use. A function reached through a closure, and an exported one, have
  none.

*A row of the runtime that holds an operand past the call* (2026-12-27, FINDINGS E1039; E549 for
the first kind). A variable given to a row has one owner after the call only when the row neither
keeps it, nor gives it back, nor puts it into another operand. Three positions say otherwise,
and all are data of the row, read by `known owners` and by the verifier of the holders alike:
- *kept*: the row hands the operand to another thread (`RuntimeKeeps`);
- *given back*: the result of the row may be the operand, or hold it. This one is read from the
  type of the row and has no word of its own: an operand whose type is the type of the result or
  a part of it (`[A] Int A => A`, the third; `A : [A] => [A]`, both). It holds for a closed type
  as for a variable: a list to a list, a tensor to a tensor;
- *put* (since 2026-12-29, FINDINGS E1091): the row may put the operand into another operand,
  which then holds it with a holder of its own. This one too is read from the types and has no
  word of its own: an operand whose type may lie in what another operand is made of, when that
  other operand is of a type a row can write where it lies (`is written through`: a tensor, and
  a type that lives across threads: a queue, the place of a reply, a block of results, a
  region, an agent; every type is answered there by its name, with no line for the others). A
  list or a record given beside an item is not such a type: a row that looks for an item in a
  list puts nothing in the list, and the item keeps its one owner.
  Why it is here: the write of a value into a tensor said the value was only read. The value
  was made just before, so it had one holder; written, it had two; the mark still said one. As
  long as a let-go asked the run, that cost nothing. Since a `Dec Sole` asks nothing, the block
  was freed while the tensor held it: a `map` over a tensor of pairs that hold lists printed
  another value in place of a pair and ended with status 0 (1.1.68.194, found by its gate;
  1.1.68.193 printed it right). The verifier let it by because it reads the same table.
  What adds a holder to a value is said in one place (`more held`), read by the marks and by
  the verifier; what was a second list of a part of it is gone (FINDINGS E1093: with two, a
  rule left out of one was still answered by the other, and four checks were blind).
After a call with an operand at such a position the variable is not of one owner, its `Sole` is
refused by the verifier, and the result of the row is not fresh.
Another thing a row may do with an operand is make a holder of its own of it (hand a function
value to a new thread, keep a text in a queue, give a block back as a list). Such a row takes
the caller's holder (`Stored`): the caller gives the value away and has none to let go after.
Three rows said `Borrowed` of an operand their entry kept (`start`, the text of `pra_close`,
`block_as_list`), and nothing read it until a `Dec` could be marked: then the closure of an
agent was let go by "its only owner" while the thread held it, and a program with one agent
stood still (2026-12-28, found by the cases before anything was installed). So what a row
says of the holders of its operands is not written by hand and trusted: the table of entries
says for each operand whether the entry makes a holder of it, and the script that reads the
bodies of the runtime refuses an entry that makes one its row does not say, and one whose
row says it takes an operand when some way through its body neither keeps it nor lets it go.
It reads every way from the first block of the body to its end. The table is written by the
compiler and the runtime is built before the compiler that has the new table, so the first
place the script can run is the fixed point of a build: it runs there, and in the gate, and
a failure stops what follows. The script is the one witness that does not read the table, so
it follows an operand wherever it goes: through a cell of memory, through a function that
gives it back, through the numbers a call tells; and where it loses one (a function with no
body) it fails with "nothing is known of its holders", never with "no holder is made" (since
2026-12-29: it had lost the operand of the write into a tensor at a function that gives it
back, and said nothing of ten entries). Its limit, said so that it is no silent one: it
compares the holders an entry adds. A let-go by an entry of an operand its row does not say
taken is only reached, not counted: 32 operands reach eleven such lines, each read by hand
and none lets go of a holder of who calls (the executor's reading, 2026-12-29); programs
run with the blocks alive counted are what asks it.

*The types asked for neither.* A type of whose values the build takes no block apart (unit, a
number, a character, a truth value, a text) is left out of *given back* where the owner of a
parameter is decided, and there alone. They are one list in one place (`whole types`).
(Until 2026-12-28 the list was read for the mark `Sole` too, and the verifier read the rows
with nothing left out: the two could disagree, and did as soon as a `Dec` could be marked.
A list written into a text is given to a row from any value to a text; the mark said the list
keeps its one owner, which is right, and the verifier that the row may have given it back,
which a list cannot be. Since then the mark and the verifier ask one function, with the
type M holds the operand as: a row gives an operand back as unit, a number, a character, a
truth value or a text only when M does not hold the operand as a value that always has parts
(`OwnBlock`, a tensor, a region: 03); as any other type, always. A text is `Counted`, so a
`Counted` value written into a text (a `Maybe`, a value of a type variable) may be that text
and is asked. So the check that found this is as strict as it was, and the marks are stricter
for such a value.) The
reason is not that the runtime never gives such a value back (it does: a text joined to an empty
one is the other, with one holder more). It is that `Unpack` and `Reuse` are made of a value
whose shape is known and `Renew` of a tensor, so no operation the build could mark takes the
block of such a value; what writes a text in place asks its count at run time. Reading them all
would make every number or text given to `+` an owned parameter, for nothing. The list is a
reading of what the build makes today, so a check holds it, and the check leaves nothing out:
the verifier of the holders reads what a row may give back whatever its type, texts too, and
refuses a `Sole` on a value that got one more holder that way. The day an operation takes the
block of a text in place, a wrong mark stops the build. A `Sole` on a text nobody gave back is
right. The list is read for this one use: `Apart` is folded from where two blocks came from,
where an operand of a row counts as given on, texts too; and the result of a row is never
fresh (2026-12-27, the design session with the executor's reading of the code). A parameter given to such a row
is owned. The operands of an entry the compiler calls itself have their positions the same way,
and an operand lent to a row does not keep its variable of one owner past the call. Found by the
first build of the whole text: a value given to `list nth or` for a list too short is what the
row gives, with one holder more; the table said the operand was only read, its variable stayed
`Sole`, and its block was written while the one given back was read. The compiler before the
rewrite had it too. Not chosen: a word in the row of each such built-in (a list to keep by
hand, and the next row written forgets it: law 4, the type already says it).

*The choice of a block reads the owners* (2026-12-28, the design session; FINDINGS E1042). Which
block a value is made in (06, `own` step 5) was chosen inside `own function`, and `known owners`
came after it: the choice could not see what has one owner. It took the last block given, and a
value was made in a block whose count is asked at run time while a block known to have one owner
was let go: a test, and a new block when the answer is no, for nothing (48 of 10 080 values made
in a waiting block, in 39 functions of the compiler). The rule:
- *The fact comes before the choice.* What has one owner rests on where a value was made and on
  the `Inc`s between. The choice of a block changes neither: a value made in a block that waited
  is made there as much as one made in a new block. So the two tables are the same whichever
  block each value takes, and they are made once, after the counts and before any block is
  chosen. What has one owner is a fact of a place at a statement, not of a place: a value may be
  let go in two ways of a choice with an `Inc` before it in one. So it is written where it holds,
  on the statement that lets the value go: `Dec` carries `Owner` as the others do (03), and the
  one walk marks them all before any block is said to be of use. A `Dec` had no word for it, and
  a block had to be bound to have a place to write on: the data could not say the fact (law 1).
  It is not a field for this step alone. A `Dec Sole` that stays a `Dec` is a let-go that does
  not count: stage 9 writes it so when the runtime has the entry for it, and as `Asked` until
  then. What it still asks is what the type of the value leaves open, and nothing else:
  whether the word is a block, where the type allows a number in the word; whether the block
  is of the pool, where the type allows a value of no parts (below); where the type allows
  neither, nothing is read before the block is let go.
- *What `Sole` says.* One owner, or no block of its own: a value of no parts (a constructor
  with none whose type is not a word, a function value that holds nothing) is made new for
  the walk as any `Make` is, and is the one block of the pool that every such value is. No
  write in place can meet it, since it has no size to be taken for (`Reuse` and `Unpack` are
  never made of it); a let-go must not free it, and that is the question of the pool above.
  Not chosen: such a value never `Sole`, which is exact and costs the mark of every parameter
  that some call gives an empty value or `Nothing`, and of all that rest on it (the
  executor's reading, 2026-12-28, FINDINGS E1044).
- *The order of the blocks of a size that wait* has three ranks, by what the build knows of each:
  one that is there and has one owner; one that is there, its count asked; one that may be none
  (a join one of whose jumps gave no block). A value made takes the front, and the back is let
  go. Inside a rank, the last given first, as before.
- *Which blocks are of use* is said once, from the end, with two counts of a size: the values no
  `Sole` block given later serves, and the values no block given later serves. A `Dec Sole` of a
  known shape is bound where the first is above none, a `Dec Asked` where the second is; nothing
  is bound in case and nothing is turned back. Going forward, an `Asked` block that the count no
  longer needs, because enough `Sole` ones wait, is let go as the value it was, at its
  statement. At a jump a block loses its rank: both counts are the second one of the code of
  the join, so a `Sole` block is not carried past a jump for a value an `Asked` one there serves.
- *The marks keep their one home.* `Sole` is decided by the one step that decided it (`unasked`),
  from the tables. The choice reads the rank of a block from the mark of its `Dec`, with no
  table beside it; the `Unpack` made of it and the `Reuse` that takes its block carry that
  owner: copied, not decided again. The verifier of the holders reads the tables again from the
  final code and checks each mark by its own walk, a `Reuse` by the value its block was of. A block that came to a join as its parameter is asked, or may be none.
- *`cancel` stands before the tables.* An `Inc x` and a `Dec x` with nothing between that can free
  `x` would count as an `Inc` between and lose the place its one owner, and the `Dec` would be
  offered as a block that a value cannot take. If the choice of blocks can write such a pair, the
  same function is asked again after it; after `own` none is left, and the verifier of M asks it.
So `own` is two rounds over the functions with the tables between them (§2). Not chosen: a second
choice after the marks (two passes that decide one thing, and the first is thrown away); to
decide `Sole` inside the choice (two homes for it); the marks after the choice with a set of
places read before it (two walks, and a set of places cannot say a place that has one owner in
one way of a choice and not in the other: the executor's reading of the code, 2026-12-28); the
step that says which blocks are of use asked twice, before the marks to bind every block that
might be of use and after them to turn back those that are not (the form code takes when `Dec`
cannot hold the fact).

*What is known of an owner is not forgotten where paths meet* (2026-12-28, the design session on
the executor's reading; FINDINGS E1042). Until that day the walk began the code of a join
knowing nothing, and a function that gives back its parameter said nothing of its result: so
code opened inside a loop lost every `Sole` that a call would have kept, and a result given
back in the code of a join was not known in any caller. The rule is the one of every such
walk: at a join, what holds is what holds at every jump to it.
- A variable from outside the join has one owner in its code when it has one at every jump to
  it; a jump before which it got one more holder loses it there.
- A parameter of the join has one owner when every jump gives it a value of one, and rests on
  all that those values rest on.
- M has no join that jumps to itself (the code of a join does not see its own label, and
  `verify m` refuses such a jump; a round is a call that ends its function), so what comes
  before the code of a join is walked first and one walk is enough.
- One owner says how many hold a value, not how many names it has; and a tensor of one owner
  written in place is taken to be apart from every other tensor (`out marked`). That rests on
  this: **no name that is only lent a value stands beside a variable that owns it alone.** Why
  it holds, by the executor's reading of each place on 2026-12-28 (a reading, not a proof over
  all paths): a join holds its parameter as soon as one jump gives it a value whose root is
  not a lent parameter of the function, so a parameter a join is lent is lent at every jump
  and never names a value made here; a tensor given twice to one call, once owned and once
  lent, gets a holder before the call; a plain move is read by its first name wherever the two
  are held alike; an element read of a tensor is a new value, and a part of a record or a
  list is never of one owner; a region and a tensor of other axes on the same data hold the
  tensor they are of. (This text said for an hour that a parameter a join is lent may be such
  a block and that the write is still asked against it there; that guard protected nothing
  and is not built.)
It does not reach the blocks that wait (above): a block that passes a jump still loses its
rank there, since a way that gave none may stand in its column.
The verifier of the holders asks the same of the final code by a walk of its own, so a `Sole`
in the code of a join where one jump gave the value a second holder is refused when the
compiler is built; that form is a unit.

`Apart x y`, with `x` sole and `y` another variable, is true: a `Switch` on it is its arm (R6);
that no `y` is a lent name of `x` is the sentence above. The
verifier of M checks every `Sole` against these sentences, and it believes nothing the solver
says (2026-12-28). The two tables come to it as claims (`SoleClaims`: for each function,
which parameters are said to have one owner and whether the result is), and each claim is
judged where it is justified, by the walk that checks the balance of the counts, which
carries for each variable whether it may have more holders than one: a result said fresh, at
every `Ret` of its function; a parameter said sole, at every call that gives it; a function
reached as a value, or a root, has no such parameter. A value begins as "may have more" where
nothing says one (the result of a function that does not claim it, what a row gives, a part
taken out, a parameter with no claim). What an unpacking of one owner gives up, the
block of the value, has one holder, since the mark on the value is judged at that same
statement: for a list that block is its rest, which stays in the list's own block. The parts
taken out may have more. Each claim is judged taking the others as given, and
they rest on each other only through those places, so a table that holds at every one of
them is right; it needs no second solver. A claim that does not hold is refused with the
function, the place and which of the two it is; the marks on a let-go, an unpacking and a
tensor renewed are read against the same walk. Until that day the verifier walked with the
solver's own tables for this half: one clause made wrong in the solver gave a program that
printed a wrong value and ended well, and no check spoke (the executor's demonstration;
FINDINGS E1042). The mark on a `Reuse` of a block is judged by the same verifier, in its walk
of the blocks that wait: each block keeps what the `Unpack` that gave it asked (`Asked` for
one that came past a join), and a `Reuse Sole` in a block of one that asked is refused; the
`Unpack Sole` itself is judged where it stands. The older check, which walked every function
again with the solver's tables, is gone: all it still judged alone was that mark, and the
others it judged a second time. What is left of it gives the claims and judges none
(`claims found`). This is law V: the program does not ask
at run time what the build knew.

A loop takes the block of a tensor at its last use. `MOut` gains `Renew Owner x`: the block of `x`
when `x` has one owner, else a new one. `reuse` writes it by the rule it has for `Make`: a `Loop`
whose `out` is `Fresh`, followed by the `Dec` of a tensor `x` of its element kind and space that
the loop reads only at the places it writes, takes `x`. So a round written with new names
(`a1 = a_i + b_i`, then the call with `a1`) and a round written in place (`a_i = a_i + b_i`) are the
same loop: in the round `a` is sole (R12), and `Renew Sole a` is the write into `a`. The entry
reserves one block for each such tensor, once for the whole run: the caller still holds its own.

**R14. What cannot change is read once, on every target.** `read once` is the last step of layout
(07, stage 9). A `Fixed` load (R9) inside a `Repeat`, from a slot of kind `Ptr` that the `Repeat`
does not set, stands before the `Repeat`. It is one pass of L, the same for every target; LLVM is
told the same fact (R9). With R12, a tensor that a round does not replace is such a slot: its
address, its size and its rank are read before the first round.
The same holds for what a `Repeat` does not move. The address of a row or of an element whose
place uses no index of the `Repeat` is computed before it; a read of such an element stands before
it too, where no write of the `Repeat` can reach the block read (`out` is `Fresh`, or the two are
known not to be one block). A place that moves with the index of the `Repeat` is that address plus
the index times the step of its axis. The step of the last axis is the number 1 for every tensor,
a constant; the other steps are sizes, read once as above. The LLVM generator writes the address
of the data once, as an address, and each element as a step from it, never a number turned into
an address at each read: what LLVM cannot follow it cannot join, move out of a loop or write for
several lanes. Added on 2026-12-21 by the design session (FINDINGS E502, E529): the place of each
row of a table that stays was computed from its header at each read, and the step of the last
axis was a word carried in memory, so a product of matrices ran one element at a time.

**R15. Parallel pieces are offered, never guessed.** `||` lines, `||map` and `||filter` are one
thing: the pieces `lo` to `hi` of a range, each done once, each result in the place of its index.
The lines of a group are the pieces of a range of their number; the elements of a list are the
pieces of `||map`. The rule is Ridgun of the runtime library (as the protocol of agents is, 06):
```ridgun
fn :: pieces Int Int (Int => ()) => ()
      pieces lo  hi  piece       =  places (free word (may wait piece)) lo hi piece shared

fn :: shared Int Int (Int => ()) => ()
      shared lo  hi  piece       =
        range offered lo hi (may wait piece) (a b => pieces a b piece) -> r
        parts r piece
        range ended r

fn :: parts Range (Int => ()) => ()
      parts r     piece       =
        | part taken r =>
          places (asked word r) (part first r) (part end r) piece (a b p => rest given back r a)
          parts r piece
        | otherwise    => ()

fn :: places Word Int Int (Int => ()) (Int Int (Int => ()) => ()) => ()
      places w    a   b   piece       rest                        =
        | b - a < 1            => ()
        | b - a > 1 and told w => rest a b piece
        | otherwise            =>
          piece a
          places w (a + 1) b piece rest
```
`places` is the one round: it does places while it is not told, and gives what is left to
`rest`, with the piece: a function value that held the piece would bring its list a second
time, and a list at two places of one call cannot be owned (R21). A thread goes through it twice. First with the word of the runtime that says a
processor is free: told so with more than one place left, it offers them. The thing offered
is the range, whole and once: **the places nobody has begun, as two numbers, the first and
the end**. Then, for each part it takes from the front of that range, with the word of the
range that a worker sets when it asks: told so, it gives back the places of its part it has
not begun. A worker takes the upper half of what is left, and neither waits for the other.
Only the thread writes the first and only a worker the end, a worker under the lock of the
list it holds already. Each writes its own number and then reads the other's, in the one
order all threads see, so of two that meet at the last places one sees the other: the worker
puts the end back and takes none, and the thread goes to the lock and reads the end again
(the protocol of Cilk-5, Frigo, Leiserson and Randall, 1998, with parts of any size). No
length of a range needs a rule.
**A piece that may wait is begun only with the rest in view.** A thread that waits frees its
processor, and what it holds back then nobody can take: fetches that should overlap would run
one after another, and a line that waits for what another line sends would wait for ever.
So `may wait piece` is one fact read twice: for such a piece `free word` gives a word that is
always above zero, so the range is offered whatever runs, and its parts are of one place,
always. The fact is `does_waits` read over the calls where the function is known; a function
the compiler did not follow to its body may wait. So any line of a group may wait for any
other, on any count of processors, on a target that has threads. Up to 1.1.68.187 the halves
gave this to two lines and no more.
On a target of one thread (wasm32) nothing is offered and `told` answers no for every piece
(`known answers`): there a parallel form is its sequential form, and a piece that waits for
what a later piece does waits as it would in `map`. It is a limit of the target, said in
FR-COMP-047 point 15. Not chosen (the design session ordered it for some hours on 2026-12-26
and withdrew it on the executor's reading): the range offered there too, with the wait taking
places of it. On one thread the step of an agent runs inside the send, so what a wait on a
queue waits for always lies beneath it on the stack and no later piece can bring it; and a
sleep that took places would lay 100 000 pieces that each sleep once one on top of the other,
where today they run one after the other and end. The library rests on these entries of the runtime, and on nothing else (the turns
of an agent have one more, `start`: *Work nobody comes back for*, below):
| Entry | Takes | Gives | Never |
|---|---|---|---|
| `told` | where a word lies | whether that word is above zero: one word read inline. It is advice: no is always a right answer, since a thread told no does its places itself | waits; asks another thread |
| `free word` | whether the piece may wait | where the word of the runtime lies that counts the processors free, those of the process less the threads that run (agents may bring it under zero); for a piece that may wait, where a word lies that is always above zero | — |
| `may wait` | a function | whether it may wait, by `does_waits` over its calls: answered in the copy for a known function; true where the function is not known | says no of a function it did not follow |
| `asked word` | a handle | where the word of that range lies that a worker sets to 1 when it finds no place left to take there and the range not ended | — |
| `range offered` | first, end, whether the piece may wait, a function of two numbers | its handle; the places now lie where a free worker can take the upper half of those nobody has begun and run the function on them. It wakes one worker, and only when one sleeps and a processor is free (*Workers*, below) | runs a place; waits |
| `part taken` | a handle | whether places are left; if so a part of them is now this thread's alone, taken from the front by the protocol above. One place the first time, after a part during which a worker took from the range or asked, and always where the piece may wait; else twice as many as the last. It sets the word of the asking to zero | gives a place twice, or one a worker took |
| `part first`, `part end` | a handle | the bounds of the part this thread took last: words of the range that only its thread writes | — |
| `rest given back` | a handle, a place of the part this thread holds | the places from that one to the end of the part lie unbegun again, for a worker or for the next part of this thread; it wakes as `range offered` does | gives back a place begun |
| `range ended` | a handle | when every place a worker took is done: until then it runs what those workers have offered since they took, and nothing else (*While a piece is waited for*, below) | returns while a place of the range is not done; runs work from outside the range |

Every handle is ended, and the verifier of M says so of every function, whatever the range is
of: on each way from a row that offers a range (`OffersRange`) the handle reaches the row that
ends it (`HasEnded`), once, and nothing the function of the range holds is let go before. A
handle stays in view of that rule: it is given only to rows that take a handle and to
functions, which may use it and neither end nor keep it; it is put in no value and given back
by no function; and no row reads it after its end. It
is one rule read from the rows; the walk of the items owned (R21) asks it by the same function
and adds only what is of the items. Until 2026-12-26 the verifier asked it only where items
were owned, and for any other range it held because `shared` is the one place that offers
one: a rule kept by where the code stands (law 4). Decided by the design session on the
executor's question. What it rests on besides: a function value given to a range has no
holder left with who offers (`Stored`), so who offers cannot let go of what it holds; the
unit `lender judged` says so, and the plain way of `rg_rc_dec` rests on it (a count read as 1
is of the only holder, and no value is taken to hold from a place another thread may let go
at that moment).

A free worker looks at the oldest range of a thread. When it has seen the same range lie there
for as long as a take costs (the watch of *Workers*), it takes the upper half of the places not
begun, one place when one is left, and runs the function of the range
on them. That function is `pieces` again, so the worker offers its half in its turn while a
processor is free. Where it finds a range with no place left unbegun and not ended, and has
watched it as long, it sets the word of the asking. What follows:
- *Nothing is hidden.* Every place not begun is in view from the first instant, with one offer.
  A thread holds back only its part, and its first part is one place. It holds more only after
  parts in which nobody came, and gives them back before its next place when a worker asks. So a
  worker waits for one piece at most, whatever the pieces cost and however their cost changes
  along the range; and half of what is left stays in view until the last part. Behind a piece
  that may wait nothing is held at all.
- *Nothing is carried from one range to the next.* There is no count to keep in step with what
  lies on offer: the two numbers of a range are the one home of what is left of it.
- *Pieces that cost.* `n` pieces on `n` free workers: the first takes half, and each one that
  comes takes half of the most that is left. The time is that of one piece and of the wakes,
  which follow one another (*Workers*), for every `n` from 2 up.
- *Pieces that cost little.* While no processor is free a piece pays one word read and nothing
  is offered: on one processor `||map` is `map` and that word. A range that is offered pays one
  offer and its end, one locked instruction for each part (⌈log2 n⌉ + 1 parts when nobody
  comes), and one word read a piece. A piece that may wait pays the offer on every count of
  processors and one locked instruction a place. Where the work of a piece is known (R18, *A stretch between two
  askings*) the word is read once a stretch, and a range within one stretch is never offered:
  `told` is not asked, `places` goes to its end, and nothing of the runtime is called (`free
  word` is an address). A range the compiler cannot weigh is offered whenever a processor is free: that one
  offer is the fixed cost FR-COMP-047 point 15 allows a parallel call. With R7 the piece is
  called directly in the copy of `places`, as in `map`.
- **A group nobody comes for costs what its lines cost** (decided 2026-12-31 by the design session on
  FINDINGS E1156, by reasoning; built and measured nowhere). *The fault.* A group of two or more
  `||` lines whose work the compiler cannot weigh, or that may wait, paid on every call for what
  carries its lines, before anybody asked whether a processor is free: a function value for each
  line, with each counted value it reads counted in and out; the list of those; a block for the
  results; the function value of the piece; the tuple the results are read out into; and an offer
  with its lock and its wake. Measured on a program of 1 470 functions with such groups in the
  functions it calls most (dryfire): 3.2 to 3.7 times the time of the same steps as plain lines
  built by 1.1.70.0, 2.8 on one processor. To ask first whether a processor is free is no
  repair: a program of one thread on a machine of sixteen is told yes every time. Nor is it one
  to ask before each line and to do the lines in turn while told no (the executor's tree of
  2026-12-31): told yes, it pays all of the above. *The form*:
  1. **One code for each line, called two ways.** The code of a line is one function, as today.
     The thread that holds the group calls it by its name, so it is opened into the caller by
     the rule of every call, and its value is a variable. A thread that comes to help calls it by
     its number, through one function of the group. The body of a line is not written a second
     time by the lowering: written in place and apart, d groups one inside another would be 2^d.
  2. **The room of a group is a place of the frame.** It holds the words the lines read, a place
     for the value of each line with whether it is there, and the words of the range (first,
     end, the function of the group, the range before it). Its type is known to the build; no
     block is made. What the lines read is lent for the range: the function holds it until
     `range ended`, which every way reaches (the rule of the handle, above), so nothing is
     counted in or out. A line somebody else did is read from its place in the room after that.
  3. **To offer is to write, and takes no lock.** The thread writes the room and makes it the
     newest range of its record. Before line q it writes `first = q + 1` and reads `end`: below
     it, the line is its own. At the end it takes the range off its record and reads whether
     somebody looks at that range. These are writes followed by a read of a word of the other
     side, so each needs a barrier between, and the barrier is the helper's (its cost is in 4): it
     writes its word,
     asks the system for a barrier on every thread of the process (`membarrier`, private and
     expedited), and then reads the word of the thread. Of two that meet one sees the other, as
     above, and goes to the lock. On a system without that call the thread has its locked
     instruction, as today.
     The steps, in their order; each write here is a plain one but where it says another:

     | The thread with the group | One that comes to help |
     |---|---|
     | writes the room; writes the range as the newest of its record | takes the lock |
     | before line q: writes `first = q + 1`, reads `end`; q < `end`: does the line | writes that it looks at this range; barrier on every thread |
     | else: takes the lock, reads `end` again, gives the lock back; q < `end`: does the line; else the rest is another's | reads whether the range is on the record; no: goes to the last row |
     | at the end: takes the range off the record; reads whether one looks at it; yes: takes the lock and gives it back | reads `first` and `end`; writes `end = m`, the middle of what is left; barrier on every thread |
     | waits until `out` is 0; leaves the room | reads `first`; above m: writes the old `end` back and goes to the last row |
     | | adds one to `out` in one locked step |
     | | writes that it looks at nothing; gives the lock back; does its lines, m to the old `end`; takes one from `out` in one locked step |

     Tried (2026-12-31, the design session): a model of these steps in which a write waits in the
     buffer of its thread, as on x86-64, gone through in every order: 2, 3 and 5 lines with one
     helper, 2, 3 and 4 with two, 2 with three. Each line is done once, nobody touches the room after its
     thread has left it, and nothing stands still. It finds each fault put in on purpose: either
     barrier left out, the second read of `first` left out, `out` not waited for. And it showed one
     the text had not: `out` raised by a plain write is lost beside one that lowers it, and the
     group waits for ever. A second
     model has the lines that read lines of their group (6), a part taken that is a range of its
     taker, in view in its turn, and a thread that waits at the end of its range and helps others
     meanwhile: 3 and 4 lines with one helper, 3 with two, right in every order. A third has
     the sleep of a thread that waits for a line and the bell of the one that ends it: it always goes on,
     and stands still when the barrier, the fence before the last look, or that look is left out. None has
     a line that may wait (5), nor two groups one inside another. On ARM64, whose writes may pass
     one another, they say nothing: there each write another thread rests on is one that releases,
     and each read of it one that acquires.
  4. **Nobody is called for a range that has not lasted.** While ranges are offered one worker
     *watches*. It is a parked worker, first on the list, whose sleep has an end, and a word says
     that there is one. Who offers places reads that word beside the word of the pool and calls
     nobody while it is set; a turn calls it as any parked worker. When its sleep ends it looks
     as every worker does (the watch and the 50 µs of *A look*). It takes a range that lay there
     for the watch, and calls the next worker by the rule of *Who is called*. When it saw ranges
     and none lasted, it sleeps again twice as long, from 50 µs to 1 ms at most; when it saw
     none, or took one, the length begins again, and one that saw none parks as any other and
     clears the word. It clears the word too when it is called for a turn.
     **Who reads what is on offer asks for the barrier first.** A group is offered by plain writes,
     and its thread then reads whether a processor is free and whether somebody watches. So a thread
     that changes what it is counted as (it begins to wait, it found work, it watches no more, it
     looks no more) and then reads the offers has a barrier on every thread between the two. Without
     it each may miss the other: the group is on offer, nobody is called, and it runs on one thread to
     its end, with the right result, so that no test of answers sees it. It is asked for only when the
     list of threads with offers is not empty: a thread goes on that list by a locked step, so a
     program with no group pays nothing at a wait. (Found 2026-12-31 by the design session in the
     executor's tree, where one of the ways had it; tried in every order by a model of the four ways:
     lost in all without, in none with.)
     **A barrier is not free for who comes, and no list is held over one.** The first text said that
     the barrier is the helper's and stopped there. The system serves the barriers of one process
     one at a time: measured on the machine of the project, 1.4 µs with one thread asking, 12 with
     seven, 21 with fifteen. In the executor's build of 2026-12-31 every worker that looked asked for
     them with the lock of the list held, so all stood in one row, with them the worker that had taken
     a line and not begun it. A group worth 6 to 70 µs then took up to 15 times what its lines take in
     turn, on 4 processors and more, and up to 30 times what 1.1.70.1 takes; on 1 and 2 processors,
     and below 2 µs, nothing showed. (That the row is the cause is read in the code and fits the
     profile; the share of each barrier was not measured.) So:
     - Nobody asks for a barrier while it holds the lock of a list. A worker that looks puts the
       first thread of the list behind the others and takes none off. A thread leaves the list by its
       own hand, under its lock, with nothing on offer: when it begins to wait and when it ends. (A
       worker that takes another thread off may do so just as that thread has offered by a plain write
       and read that it is on the list: tried in every order, lost, whoever asks for a barrier later.)
     - A take has the two barriers of the table, under the lock of the one thread it takes from, and is
       counted at work before the second. One for both would write the cut into a room whose thread
       has left it (the first model shows it). The executor writes it with one, asked for with no lock
       held (its form, 2026-12-31): who comes raises the word of the thread, is counted, asks for the
       barrier, and only then takes the lock and cuts; the thread of the group, when that word is not
       0, has a fence between the line it begins and the end it reads, and takes its lock before it
       leaves the room; who comes has a fence between the end it writes and the `first` it reads. By
       its word, tried in every order with one helper and with two. Measured by it the same day: the 8
       to 30 times were gone, but groups of 5 µs took 1.19 to 1.32 times plain lines, and all were
       behind 1.1.70.1, for a barrier in each take.
     - **So a look is said once.** (The executor's form after that measure, 2026-12-31. By its
       measure, median of nine, groups of 5, 15, 30 and 70 µs: on 2 processors at most 1.05 times
       plain lines; on 4 and 16 0.94, 0.62, 0.48 and 0.41 at most, beside 1.1.70.1. On 8 the two
       largest stood once at 3.2 and 0.58; in two later runs that did not come back, and the last gave
       0.46 and 0.39. No cause was found, so it stays open.) Who comes to look at groups says it in one word all threads read, asks for the barrier
       once, and stays among those that look until it parks or takes a turn. While that word is above
       0 every thread has a fence of its own between what it writes and what it reads, and takes its
       lock before it leaves a room. One that begins beside another whose barrier has been asked for
       needs none: every thread has its own fence already.
     - **One that does what it took does not look, and who pays may take its look back.** (The design
       session, the same day, by reasoning; written by the executor, not measured.) Else one line of 10 s on a worker costs every
       light group of the program its fences and a lock for those 10 s, with nobody able to come. A
       thread that closes 64 groups in a row while it is looked at, and nothing taken of them, takes
       back every look whose worker is at work; that worker, when it is back, finds it gone and begins
       one anew, with its barrier. Not chosen: the look ended at each take (a barrier a take, measured
       above); a clock read at each group (it costs what a light group costs).
     - **A look takes only what lay there when it began to watch.** (The executor's, 2026-12-31.) The
       groups of a thread are numbered, so it is a bound on the number. Else the watcher sees a long
       line that lasts and takes from the light groups inside it. Where nothing older is left to take
       it asks that thread no more in this look, and says that it looks no more. By its measure light
       groups beside a long line then take 1.01 to 1.04 times what they take alone.
     - "Nothing of this thread can begin" is a fact kept in its record, with the number of its last
       group, so nobody looks there again until a new group comes or a line of a room it rests on ends.
     - After a take nothing is asked with a barrier. The take knows, from what it read under the lock,
       whether a line that may begin is left there; of the other threads the plain word of their
       groups is enough. A yes too many costs one wake for each take.
     - Who begins to wait or parks asks for one barrier with no lock held, and then looks into the
       groups of each thread exactly, one thread at a time, with the lock of the list given back. A
       plain word is not enough here: while one heavy line runs with nothing left to begin, every
       wait of the program would wake a worker.
     - A worker that looks and finds the lock of a thread held goes to the next thread.
     - A thread that waits for a line reads its state with no lock, and takes the lock when it has
       changed or before it sleeps.
     The first, and the two barriers and the count of the second, are tried in every order; the rest is
     by reasoning. None is built or measured (2026-12-31).
  5. **A line that may wait** has no path of its own. It is in the same room, offered and taken as
     any other. Another line may have to end for it to end, and that one is always in view: what a
     thread has not begun is on offer, in its own range or in the part it took. Who comes for it is
     called by the wait: a thread that begins to wait, for another or in the system, lets its processor
     go and calls a worker for what is on offer (`rg_wait_begin`), so it is so on one processor too.
     (As the executor wrote it, 2026-12-31. The first text called a worker at the offer and took one
     place in each step for such groups: a second path, for what the wait already does.) What rests
     on it: every wait of the runtime begins by that one function.
  6. **A line that reads lines of its group** stands after them in the order of the places. The
     thread goes in order, so what a line reads is there, or a helper has it and the thread waits
     as at the end of the range. A helper takes from a line that may begin. One further on in its part
     whose reads are not there is waited for, and meanwhile the rest of the part is on offer. While it
     waits so the helper takes nothing: what it took could read a line it has yet to do, below it on
     its own stack, and would wait for ever. A line reads only lines before it, so the first that has
     not ended never waits. (The second model has this form.)
  *What it costs.* When nobody comes: one write for each word the lines read, five for the range,
  and one write and one read for each line, all in the frame and in the record of the thread. No
  block, no count, no lock, no call. *What it loses.* The second of two heavy lines may begin 1 ms
  and a look late when only light groups ran before it, and 50 µs and a look late when none did
  after the first call. *What must hold, and is to be tried*: the same steps in `||` lines and in
  plain lines, of work the compiler cannot weigh, within 1.05 times of each other on 1, 2 and 16
  processors, and groups worth 5, 15, 30 and 70 µs too, on 4, 8 and 16. That holds from about 100 ns
  a group on. Below it the fixed cost of FR-COMP-047 point 15 is what is seen: two lines worth 28.5 ns
  took 32.8 (the executor's measure, 2026-12-31). It is bounded by a count, which has no noise: of a group
  of two lines that read two words, nobody coming, 125 instructions more than of the plain lines (122
  as built that day; 186 before the way was opened where it stands). Also: two lines of 20 ms in 22,
  alone and after a second of light groups; a line that takes a helper's place while it is being taken, many times over (each line
  done once); no more than one worker awake for a program whose groups never last.
  *What is lent and counted.* A helper may count a value it was lent up and down for itself, while
  the thread does the same. That is right as the runtime counts today: from the moment a second
  thread is started, every count is changed in one locked step (`rg_mt`, `rg_rc_inc`). The thread
  that offers starts the first worker itself, so the word is set before anybody can take.
  *A limit that stays, said so that it is not silent.* So a program with one group nobody ever
  comes for pays the locked step for every count of the whole program, from its first group on. This
  form takes away the counts the group added and not what those of the program cost more. What
  that is in a program that counts much is to be measured when the form is built; if it breaks
  the 1.05 above, it has a row of its own. No other thread can set or clear that word safely while
  the thread works: it may stand between reading the word and changing a count the plain way.
  Not chosen: a clock read by the thread before each line (it costs what a light line costs, and a
  heavy line with nothing to ask in it hides the next for as long as it lasts); a signal at every
  beat to the thread at work (it breaks calls of the system, and signals belong to the program);
  the group written twice, in place and to be sent, with a choice between them (2^d, above).

The work a thread has on offer is a list of its ranges in its record, under a lock of that
thread and of no other. A range is put there once and taken out once; a worker takes from it
under that lock, so the cell of a range, which lives in the call that offered it, cannot end
under the worker. A part and a place take no lock. The bound on the time is that of work
stealing (Blumofe and Leiserson, 1999).

Decided by the design session on 2026-12-26, on the executor's proposal of the range offered
whole (FINDINGS E951, E952), for the build after 1.1.68.187. Until then the thing offered was
a half: before each piece a thread with
more than one left and nothing on offer offered the upper half and kept the lower (lazy binary
splitting, Tzannes and others, 2010), by the entries `offer`, `finish` and `nothing on offer`,
all three deleted by this. A piece begun then hid what its thread had not cut yet. To hide
nothing took `n - 1` offers; with fewer, a long piece hid others (FINDINGS E705: four pieces of
200 ms took 400 ms). The repair of E705 promised an offer to a worker on its way and counted
the promises, and no way of counting served both: with the count as built, after many light
ranges none was left to give and four pieces of 27 ms took 51 to 54 ms (E951); with a promise
that ends with its cell, written here for some hours on 2026-12-26 and never installed, light
pieces paid for every one. The executor's measures of that day, `||map` over `map` with a
function the compiler cannot weigh: 200 000 ranges of 8 light pieces took 4.4 times `map` on
one processor and 6.3 to 6.9 on 2, 4 and 8 in 1.1.68.186, and 10.7 to 12.7 with the promise of
the cell; 2 000 ranges of 1 000 light pieces took 1.13, 2.21 and 4.47 times on 2, 4 and 8 in
1.1.68.186 (E952). Not chosen:
- *halves and promises*, as above: a fault of the thing offered, which no count repairs;
- *parts by the clock* (the executor's first reading: a part twice as long as the last while a
  part lasts under a microsecond): a clock read a part is most of what a short range costs
  (its trial in C: 83 ns for eight light pieces); and a part held after light pieces hides the
  heavy ones that follow for as long as they all take (a list whose first items are light and
  whose last are heavy), where a worker that asks waits for one;
- *places given only when a worker asks* (private deques, Acar, Charguéraud and Rainey, 2013):
  a thread inside a long piece answers after it, which is E705 again; the asking is right only
  for the part a thread holds, and wrong for all that is left;
- *every place taken by its thread in a step of its own*, for every piece: a locked
  instruction costs more than a light piece; it is paid only where the piece may wait;
- *the two numbers in one word that changes in one step* (the first text of this rule): a
  range longer than the word holds needed a rule of its own;
- *no question whether a processor is free* (the executor's proposal): every range not known
  to lie within a stretch would pay an offer on one processor, where a piece that does not
  wait needs one word read; the fact that says which pieces may wait is needed anyway;
- *the parts of a piece that may wait left to grow, and the limit written down*: whether a
  program ends would hang on the load (five lines held to one processor, the third hidden in
  the part of the second, which waits for it);
- *two rounds, one before the offer and one for a part* (the first text of this rule, of the
  same day): the body of the piece stood in both, and each had its copies; the one round is
  given what to do when told (the executor's note on the size);
- *the deque of Chase and Lev (2005)*, which this text named until 2026-12-25 and was never
  built (ASSUMPTIONS A183): it gives its owner the newest end and another thread the oldest,
  one function at a time, so it holds halves and not what is left of a range.
- *Results.* Each piece writes its own place in one block made for the range (an entry makes the
  block, one writes a place, one gives it as the list or the tuple). The order is that of the
  indexes: the order of the sequential form.
- *What a quota counts.* The bytes a quota counts (`with region`) are those its body asks, and
  the pieces of a range the body offers are of the body, whichever thread does them. The thread
  that offered counts the pieces it does itself as it counts anything else. A thread that takes
  a part of a range it did not offer counts that part apart: its own count is set aside when
  the part begins; when the part ends, what it counted is added to one word of the range, under
  the lock the part already takes, and its own count is put back. The thread that offered adds
  that word to its count at `range ended`, before the count is read for the quota. So whether a
  quota is passed is the same on one processor and on many. Every range has the word, under a
  quota or under none: one path, and the cost is two words moved and one plain add for a part
  taken by another thread, nothing for a piece. An agent made in the body is not a piece: its
  work is its own. Decided 2026-12-30 by the design session on the executor's reading and
  proposal, for 1.2.0.0 (FINDINGS E1131: as built, a piece done by another thread is counted by
  no quota, so a body that passes its quota on one processor does not pass it on eight; read in
  the sources, not run). Not chosen: one count of the quota that every thread adds to at each
  request (a locked add a request, and the quota is asked at the end of its body, so nothing is
  gained by knowing sooner); a limit for each part (a part is as large as the thread that took
  it found it, so the answer would turn on the processors again); the word only for a range
  offered under a quota (the first text of this point: a second path, to save a plain add).
- *Memory.* The block of the results, which the sequential form needs too; and for each worker its
  stack and its offers. It grows with the workers, not with the pieces.
- *Workers.* One for each processor the process may use. A worker is started when work is first
  offered and no started worker is free. A program that offers nothing starts none.
  Nobody knows what a piece costs, so each rule here is a bound or a proof, and none a guess.
  **The threads of a program are counted in one word, and a thread changes what it is counted
  as in one step on that word.** The word (`pool`) holds three counts: the processors *free*
  (those the process may use less the threads at work, which may go below zero), the workers
  that *look* (awake with nothing to do, or called and on their way), and the threads that
  look *at the end of a range* of their own. They lie in it so that the word is above zero
  exactly when a processor is free, which is all `told` reads. A processor is *left* when
  free less the two counts of those that look is above zero: who looks holds a processor.
  Nothing else says what a thread does: no state of a worker is written by another thread,
  and no count is kept beside the word. A worker with nothing to do is *parked*: it is on the
  list of the parked, asleep on a word of its own or about to be.
  Work lies on offer in two places: the ranges of the threads that offer (above), and the
  turns started and not yet taken, in one queue (*Work nobody comes back for*). Nobody is
  handed work. **A thread that looks finds it**: a turn at once and whatever else runs; places
  of a range only from a word that says a processor is free, in the step that counts it at
  work, and only when the range has lain for the watch.
  The steps, each by one thread, each one change of the word:
  | Step | Who | The word, and the order |
  |---|---|---|
  | parked to looking | the thread that calls | one more that looks, from a word it read that allows the call; only then the worker is taken off the list and woken. A thread started is counted the same way before it starts |
  | looking to work | the worker | one less that looks and one less free, in one step |
  | work to looking | the worker, its work ended | one more free and one more that looks, in one step |
  | looking to parked | the worker | on the list first; then one less that looks; then it reads the offers once more, and calls when work lies there (it may be the one called) |
  | work to a wait, and back | the thread | one more free, then it calls; one less free when it is back, whatever the word says |
  | work to looking at the end of its range, and back | the thread | one more free and one more at the end of a range, in one step; back the same way |
  | looking at the end of its range to asleep there | the thread | one less at the end of a range; then it reads its takes once more; then it calls |
  | asleep at the end of its range to work | the thread, rung by the take that offers to it | one less free when it has taken places; who rings calls nobody beside |
  | parked to ended | the worker, under the lock of the list, when it has slept for the grace with nobody calling it and more are parked than the process has processors | none; it leaves the list from where it lies |
  *Who is called.* A thread calls after it has put work on offer, let a processor go, or
  stopped looking, and after nothing else. For places it calls one worker when none looks
  and a processor is left and places lie on offer still, read after the word: who takes
  sets the places apart before its step on the word, so a word in which nobody looks, with
  places there after it, means places nobody comes for, and a word read after the last
  worker that looked took them finds them gone and calls nobody. One function asks it, for
  who offers and for who stops looking (not chosen, and what was written first: the word
  alone for who offers, which called a worker, or started a thread, for places taken between
  the offer and the reading of the word). For turns it calls while fewer look than turns lie
  in the queue, whatever is left. The caller raises the count of those that look by one step from the word it read,
  and then takes a parked worker, or starts a thread when none is parked. So of all that
  offer at one moment one calls, and what is offered while a worker looks or is on its way
  costs its thread one load. A worker that has taken work and sees more on offer calls the
  next. The places a take of a range gives back while the thread of that range looks at its
  end call nobody: that thread takes them. Nor do those offered while it sleeps there: the
  bell that wakes it is its call, for the processor it let go is the one it takes back, and
  it calls the next when it has taken some. (A worker called beside the bell was a second
  thread called for one processor: it stood behind the thread at work, counted as looking,
  and nobody called the worker that had a processor. The executor's measure, E977: rows by
  group on two processors gained nothing in 20 runs of 60 so, and in 0 of 60 with the bell
  alone.)
  *How long a worker stays parked.* A worker that parks always parks. When it has slept for
  the grace of FR-VM-005 (100 ms: the moment a thread with no work gives its memory back, and
  the one time it wakes for that) and nobody has called it, it asks once, under the lock of
  the list: are more parked than the process has processors? Then it leaves the list and
  ends, and its memory goes back by point 4 of that requirement; else it sleeps on with no
  limit, as that requirement says. So the workers a program keeps for its ranges are as many
  as its processors, those it made for turns that ran or waited at one time live 100 ms past
  their last call, and the threads made are at most the most turns there were at once within
  a grace, not one for each turn. A worker called before its grace is past is taken off the
  list by who calls, as any other. One moment and one question for every worker: none is
  parked "for good" or "for a time" when it parks.
  Decided by the design session on 2026-12-28, for the build after 1.1.68.188, on the
  executor's proposal and count. Not chosen, and what this text had for a day: a worker that
  ends in place of parking when as many are parked as there are processors. That bound is
  right for ranges, where no more than the processors can work, and wrong for turns, which
  need a thread for each turn that runs or waits: on one processor two workers took turns
  about, each found the other parked and ended, and the next call made a thread (the
  executor's count on the runtime written to that rule: 18 200 threads made for 20 000 turns
  and 97 000 for 200 000, where 1.1.68.188 made 143 to 5 183 and 300; 330 ms against 45 to
  145, and 2.3 s against 1.0). Nor: every parked worker ended at its grace (a program that
  runs a parallel form every second would make its workers again each time); a worker
  marked when it parks as one that stays or one that goes (two kinds of sleep, and a kind to
  change when one that stays is called).
  *What the grace costs in memory* (2026-12-27, FINDINGS E844). A thread that waits keeps up to
  one chunk of its heap (FR-VM-005 point 3), and a worker lives the grace past its last call: a
  program that calls more workers than it has processors, each again within the grace, keeps
  them all and what each holds. The executor's count on 1.1.68.190, forty agents that make
  texts on sixteen processors: each worker beyond the processors holds some 3 MB when it parks,
  about 1 MB of it free in pieces of 1 MiB or more, the rest in runs with live blocks among
  them; 185 MB in all where 1.1.68.188 held 125. It is the price of not making a thread for
  each turn, and it is bounded: the threads alive within a grace, a chunk each. Not chosen, both
  written and measured: a worker beyond the processors gives back at once all it does not use
  (two forms; 20 % more processor time for agents that take turns, a call of the system at each
  park and page faults at each wake; the second form lost the memory of 16 000 agents on one
  processor, cause not found). Not built: a list of spare chunks of the process, since no chunk
  is wholly unused when such a worker parks, and with pieces of 1 MiB as its unit it frees some
  23 MB of the 60 and nothing where agents take turns. What takes the price away is heaps by
  processor (17, L11). The owner accepted the price on 2026-12-27 ("Sí, lo acepto", to the
  question whether such a program may hold more memory in exchange for making no thread for
  each turn): FR-VM-005 point 4 says it, and its AC-19 and AC-20 are the two cases that take
  the place of the one whose bound the grace broke.
  *No work is left on offer with nobody to come.* Who offers writes the offer and then reads
  the word; who stops looking changes the word and then reads the offers; both in the one
  order all threads see. So of two that do it at one moment, one sees the other: the offer is
  seen, or the caller sees that nobody looks. Who is counted as looking goes to the look and
  to nothing else, and the one way out of the look is the step that takes it out of the
  count. So a count is never left standing for a thread that does something else, which is
  what no test finds until a program stands still.
  *A look.* A worker that looks goes over the queue of turns and the ranges on offer, gives
  its processor to any thread that waits for one, and goes over them again, for 50 µs; then
  it parks. The 50 µs is a number chosen, not read: it came with 1.1.68.172 as "about what a
  sleep and a wake cost", with no measure beside it, and a wake measured on the machine of the
  project on 2026-12-28 takes 6 µs (wake to first step, the middle of 200, three readings).
  This text said until that day that the look lasts what a sleep and a wake cost, and that it
  therefore pays at most twice the best choice; with 50 µs for 6 that is not what it does. The
  number stays because the one trial with the length read (below) changed the length and the
  yield together and was worse, so nothing says what the length alone gives. It looks only while a processor
  is left with itself counted: the word says how many of this process hold one, and the
  system, asked at each turn of the look, gives its processor to whoever else wants it. A
  look away from its processor is still counted, and holds back a call for as long as the
  system keeps it away. Until the worker is back a parallel form is its sequential form,
  which keeps FR-COMP-047 point 15, and a turn in the queue waits as a thread just woken
  waits in the queue of the system. **It is not true that nothing is lost by it**, as this
  text said for two days: the system places a thread when it wakes or is started and not
  while it stands ready, so a worker called may stand behind a thread at work for
  milliseconds beside a free processor, and the call it holds back may be of a worker that
  had a processor to run on. On two processors every case seen had a second call for one
  processor as its cause (above); on four and eight a worker rightly called lands so too
  (E977): *A look that is away*, below. The thread
  of a range at its end looks the same way, over the takes of its range alone (*While a piece
  is waited for*).
  *A look that is away: a limit of this design (FINDINGS E977; 17 L13), said on 2026-12-28
  after eight forms were tried.* The count of
  those that look says what the process asked for, not what the system gave: a worker
  called may stand ready behind another thread for as long as the system likes, and while it
  is counted nobody else is called. What that costs is gain, never the bound of the
  requirement: the parallel form runs as its sequential form meanwhile, which FR-COMP-047
  point 15 allows. The executor's measure of it on the runtime of the build after
  1.1.68.188: rows by group gain nothing for their first milliseconds in up to 6 runs of 27
  on four and eight processors, where 1.1.68.188 has none.
  **Whether a processor is there for one more thread is something the process cannot know;
  it knows only how many of its own threads it has asked to run.** Every rule tried so far
  that calls one more worker on a sign that the first is away also calls one where no
  processor is free, and there the worker called takes places and loses its processor in
  the middle of one, and the thread of the range waits for that place as long as the other
  program's turn lasts. Between a parallel form that starts late and one that runs slower
  than its sequential form, the requirement chooses the first, and so does this text until
  a rule is found that does not pay with the second.
  Not chosen, each written here for a day by the design session and shown wrong by the
  executor's figures before it was built in:
  - a count older than twice the look (100 µs) is of a thread away, and one more is called:
    it closed the cells above, and beside another program on two processors rows by group
    took 1.85 and 1.26 of their sequential form, where 1.1.68.188 and the runtime without it
    take 1.02; the call of a function nobody weighs went from 96 to 101 ns alone;
  - the same, only where the worker that looks stands on the processor of the thread that
    offers: the same harm beside another program (1.83, 1.23), since there our threads
    share the one processor the other program leaves, and the cells above not closed;
  - the wait at the end of a range as a spin that ends in a sleep, in place of the yield:
    no change in 60 runs by turns.
  And the sentence this text had before them, that a look away holds back nothing worth
  having: false, the system places a thread when it wakes or is started and not while it
  stands ready. What 1.1.68.188 does (a call unanswered for 100 µs is lost and another
  worker called, and a look that holds its processor) closes these cells and pays 190 ns a
  call beside another program where this runtime pays 83.
  - the look that gives its processor up by the shortest sleep in place of a yield, so that
    each turn of it is a wake and the system places the worker anew (the executor's form,
    with timers of 1 ns asked for the thread): none of those cells at 262 144 rows, and at
    65 536 rows 17 runs of 27 that gain nothing on two processors where the yield has none,
    and 152 ns a call beside another program where the yield has 83.
  What the executor read in the running program: the two cases look the same from inside.
  Alone on four processors and beside another program on two, a worker stands ready behind
  the thread that offers, on that thread's processor; and a thread just made stands there
  too and does not run, so a rule that answers the sign by making a thread makes the sign
  again (up to 11 counted as looking at one moment, most of them threads that had not run).
  Nothing more is written here until a form holds both cases by measure. (Written 2026-12-27.)
  Two more on 2026-12-28, the last. Both take the yield out, since a thread that yields stays
  in the queue of its processor and the system places a thread only when it wakes:
  - a worker that finds nothing sleeps on its word at once, and the thread at the end of its
    range on its bell;
  - the same after a watch on its processor of the length a wake takes, read on the machine
    (5 991 ns): the form the design session asked for.
  The executor's figures, nine runs of each by turns, other sessions holding the machine at a
  load of 3.4 to 4.3: at 262 144 rows the watch is as the runtime or a little better (4
  processors 0.357 of the sequential form against 0.360, 8 processors 0.371 against 0.380);
  at 65 536 rows it is worse (0.609 against 0.428 on four, 0.624 against 0.482 on eight),
  and on two processors beside another program both forms make the parallel form slower
  than its sequential one (the watch 2.10 and 1.29, sleeping at once 1.92 and 1.25, where
  the runtime has 1.02). So neither is built in: the yield, with its fault, is what keeps a
  light range that follows another from paying a wake, and a worker asleep beside a program
  that holds the other processor is woken into a place it loses.
  **What stays, as the limit.** A parallel form may gain nothing for its first milliseconds
  in some runs, because the system has put a worker just called, or just made, behind a
  thread at work; from inside the process the two cannot be told from a machine with no
  processor to spare, and every rule that acts on the sign costs more where none is to
  spare than it gains where one is. Meanwhile the form is its sequential form (FR-COMP-047
  point 15), never slower by more than the bound of that point. No more forms are tried
  for 1.2.0. What could tell the two cases apart is knowledge the process does not have
  today: on which processor each of its threads stands and whether it has run since its
  call (17 L13).
  *A worker takes only what has lain for as long as a take costs* (1 µs, the watch): it reads
  one word of the thread that offers when the watch begins and once when it ends, and not
  between, since each read takes the line of that word from the thread that writes it with
  every offer. So a range shorter than the watch is never touched, and its thread never waits
  for a line. The clock is the watcher's: the thread that offers reads none. Both bounds are
  times, so a clock holds them and not a count of looks.
  **A watch once begun is ended on the processor it began on**: the look gives its processor
  up between two watches and never inside one. A watch broken by another thread's turn on the
  processor lasts as long as that turn, which is a thousand times the watch and longer than
  the whole look; the worker comes back, its look is over, it parks, and the range is never
  taken. A word that stands at the end of an unbroken watch says one of two things: its
  thread worked for the watch on a range still open, or the watcher holds the processor of
  that very thread, which does not run meanwhile. In both the places taken are run by a
  thread that has a processor, so the take is never work lost. (The executor's unit for it, on two processors with
  every thread held to one: 1 000 places taken in 1 869 ranges of 200 µs; with the yield
  inside the watch, 234 in 10 000. This sentence first named that yield as why rows by group
  on two processors ran as their sequential form through a whole run in 12 runs of 27; with
  the watch unbroken it was still 8 and 11 of 27, so that was not the cause of those runs.)
  *What is checked.* When no step is under way, the three counts of the word are the numbers
  of threads at work, looking, and looking at the end of a range, and the list of the parked
  holds the workers asleep with nothing to do. Every test of the runtime asks it when its
  threads are at rest. Each of the two orders above (offer then word; word then offers) has a
  test that holds a thread between its two halves, and fails when the order is turned.
  Decided by the design session on 2026-12-26, for the build after 1.1.68.188, in place of
  the rules that version was built with: seven states of a worker written by the worker and
  by the threads that called it or gave it a turn; five counts kept beside those states and
  moved in other steps; a call that was a state of its own, with its time, and was taken for
  lost after 100 µs; a look that gave its processor up once and then held it. Four faults of
  one kind were found in them in a day, each by a program that stood still or by a figure:
  a count that said more than the states (the promises of 1.1.68.186; the time of the last
  call; the workers with nothing to do; a worker counted as looking that had gone to a
  turn). The rule above has one home for each fact, so that kind has no place to be.
  It is the rule of the schedulers that take work from each other and call one at a time (a
  count of those that search, raised by who wakes and lowered by who searched, and one more
  look after the count is lowered; the Go scheduler since 1.1, Vyukov 2012), with the thread
  of a range taking only from its own takes (Wagner and Calder 1993). Nothing of it is
  measured yet; the measures of 1.1.68.187 and 1.1.68.188 below are of the rules before.
  Not chosen: a turn handed to a worker that looks or sleeps, by a write to its state (a
  state two threads write; the worker counted as looking went to the turn); a call that is a state of the
  worker called, with its time kept in that worker's record and read as a reason to call
  nobody while it is young (1.1.68.188's form: a state more, written by two threads, and the
  standstill of E966 came from it); a look that holds its processor (under a load from outside the
  process it takes the processor of the thread it serves: 458 ns a call against 83, the
  executor's measure); a look taken out of the count while it gives its processor up (the
  word written at each turn of each look, and its line taken from every thread that offers:
  250 ns a call); a count of the processors the machine has free (no call of the system
  gives it without the cost of a wake).
  The executor's measures on 1.1.68.187 (FINDINGS E898): 200 000 ranges of eight light pieces
  take 10.8, 10.4 and 10.2 ms on 2, 4 and 8 processors beside 10.5 on one by LLVM, and 13.6,
  13.8 and 13.5 beside 14.0 by the own generator; in 1.1.68.186 they took 14 to 19 % more than
  on one. Not chosen then, and still: a wake for every offer (a call of the system for each
  range, more than a light range costs); a worker that sleeps at once (a sleep and a wake for
  each range that follows another); a worker that looks for ever with nothing on offer (a
  processor burnt); the word of the thread read all through the watch (the line taken from
  the offering thread at each read).
- *How many run at once.* A thread runs or waits, whoever started it: the first thread of the
  program is one of them, as a worker is. The runtime counts the threads that run. A thread that
  sleeps in the system (a wait for a reply, a sleep, a read, a socket) is not counted while it
  sleeps. Nor is a thread that looks for work with nothing to do: a worker between two takes
  is counted among those that look, and the thread of a range at `range ended`, once it has
  found nothing to run, among those that look at the end of a range (*Workers*); each is
  counted at work again in the one step that takes it out of that count.
  (Until 1.1.68.188 was built the thread of a range was counted as running while it looked, up
  to the 50 µs of *Workers*: the word of the processors free stayed at 0, the worker that had
  taken the upper half was told nobody would take, and ended it alone. The executor's measure,
  FINDINGS E960, on a build never installed: `||map` of 65 536 rows by group on two free
  processors 1.21 times `map`, where 1.1.68.187 had 0.91. Decided 2026-12-26 on its reading.)
  What a thread does at the end of its range is a state of the thread and lies in its record,
  not in the range, which may be gone when the last take ends. **A place on offer is taken only while fewer threads run than the process has
  processors**: its thread takes it itself in a part of its own, so a place nobody takes loses
  nothing. So no more threads work on pieces than there are processors free,
  and on one processor `||map` is `map` and one word read for a piece.
- *Work nobody comes back for.* The turns of an agent are not such a piece: the thread that sent
  the message holds no handle and never runs them. They are handed over by an entry of their own
  (`start`: takes a function of no parameters, gives nothing, never runs it here and never waits),
  which puts the turn in the queue of turns and calls (*Workers*),
  and **a thread runs them from then on, whatever else runs**: one that looks, else a worker parked, else a new one. The
  system shares the processors among such threads. They are counted as running, so while agents
  fill the processors the pieces stay with their offerers. Their number is at most that of the
  agents with a message to take, one thread for each (an agent takes one message at a time,
  FR-COMP-009).
  Open, for after the whole gate on the build after 1.1.68.188 (the executor's measure on
  1.1.68.188, and 1.1.68.187 has the same rule): 20 000 turns started by a thread that keeps
  the one processor made 750 to 2 179 threads, and two runs of twelve ended for want of
  memory. Whether a turn waits for a thread when as many run turns as there are processors
  is to be decided there; it changes what a program with agents that never wait may rely on.

- *While a piece is waited for.* A thread at `range ended` whose places another worker took runs
  only what that worker has offered since it took them. That work is part of the piece: the
  piece cannot end before it is done, so running it here makes the thread wait for nothing it
  did not wait for already. Any other work could wait, in its turn, for something that only the
  rest of this thread does after the `range ended` (the reply to a message it has not sent yet): the
  thread would then sleep on top of what must wake it, and a program right by its text would
  never end. With nothing of that worker on offer the thread sleeps, is not counted, and is
  woken by the end of those places or by an offer of that worker. A worker with more than one
  place left offers them while a processor is free, and the thread that sleeps frees one, so
  such a sleep lasts one piece, and few threads are asleep at `range ended` at one time: the threads a range makes stay near its processors, and so does the
  memory each keeps (FR-COMP-047 point 15).
  Decided by the design session on 2026-12-25, on the executor's proposal (FINDINGS E841). Until
  then the wait (`finish`, as it was called) ran any work on offer: the fault above, by reasoning and not seen in a run; and
  a thread asleep under such work was replaced by a new one with a heap of its own, 18 to 20
  threads on 16 processors, and a peak that rose with the rounds. Not chosen: any work on offer;
  the thread that waits kept in the count, so that none replaces it (a processor idle for a
  whole piece while other work is on offer); the rest of the function handed to the free worker
  in place of the piece, so that no thread ever waits (it needs a stack one thread can hand to
  another, which this design has not).

Why two entries and not one bound for all (the design session, 2026-12-25; found by E829 and by
reading core/agents.ll). The first thread was in no count, so `p` processors ran `p + 1` threads:
held to one processor `||map` took 1.32 times `map`, where FR-COMP-047 point 15 allows 1.1. And
the turns of an agent were offered as pieces are, so they waited for a run: a step that asks
another agent by `try receive from` in a loop, which does not sleep, kept its run for ever and the
other agent never began. That breaks FR-COMP-009 point 6 (a step starts when its message is sent,
whatever the sender does). Not chosen:
- *the first thread outside the count* (as built): the 1.32 above, on every machine of few
  processors;
- *every thread in the count and nothing started over it*: on one processor a program that sends
  a message and asks by `try receive from` until the answer is there never ends;
- *the first thread asleep while workers do the range*: a hand-over and a wake for every range,
  which a short one pays whole;
- *a turn given up by the thread that asks and gets nothing*: the turn would then run on the
  thread that asks, inside its own step, and a step that computes without asking would still
  hold the other back.

No function decides at run time whether a group or a list is "worth a thread", and none guesses
at build time: there is no length and no guess (law IV; today a list under a certain length runs
on one worker). One thing is known at build time and used (FR-COMP-047 points 15 and 17; built
in 1.1.70.0, FINDINGS E1137): the work of a `||` line whose form says it. `weighing` (a leaf of
`middle/lower`) counts the steps of a line that does a number of steps no value changes: rows of
the registry on words, constructors, parts read, choices, and calls of functions whose own
count is known, callees first over the components of the call graph (a function that comes back
to itself has none). It gives no count for a round, a function given, what goes through a text,
a list or a tensor, nor for what may wait. The lines of a layer that have a count, and together
are within one stretch (R18; `stretch steps`, whose one home is `common/builtins`, beside `row steps`: it is a number in the unit that counts in, and stages 7 and 8 both read it), are computed where
they stand, one after the other; every other line of the layer is offered. A line with no count
is offered when another without a count can run beside it; alone it is computed where it stands.
Every kind of declaration a call may name has its answer in `weighing`: a field called (`am m`) is a
part read. (In the executor's build of 2026-12-31 it had none. In dryfire written
with `||` lines 68 lines of 204 read a field: each was offered, and its value counted. On one
processor the program took 1.56 times the instructions of its plain form; with those 68 lines
written plainly, 1.007.) Before this rule every group of two lines was offered however little it did:
the case of AC-16 took 4 times the form written by hand, against a bound of 1.05.
`range offered` is the row of the registry that hands a function to a thread (03 §2): the check of safety
between threads reads that flag (12).

**R16. A counted round on one place of tensors is a `Loop`.** `Each` is not the only way to write
work on every element. A function that calls itself can do it too, one place each round, and the
maps of a tensor are written so in the runtime library (R7). Such a function is the `MLoop` of 06,
whoever wrote it. `range as loop` reads `recursion shape` and the body, never a name. A function is
such a round when all of this holds:
- every call it makes of itself is last (R1);
- one parameter is a *counter*, and the number of rounds is a formula;
- each round reads tensors only at the place the counter names; each tensor is a `same` parameter,
  or the tensor the round writes;
- from those elements, `same` parameters and constants it computes scalar steps only (06, the table
  of `ScalarOp`);
- it writes the result at that place of one tensor, and hands that tensor on to the next round.

What it gives: the body of the function is the `Loop`, then the result.
- *Space.* The places the counter goes through. A walk over every place of a region (the axes a
  subscript goes along, FR-COMP-010) has the space of that region: the size of each axis gone
  along, in their order. The counter is the number of the place in that order. So it is the space
  an `Each` over the same region has, and the two join. A `Loop` has a fixed number of indices, so
  this is written where the form of the region is known: in the copy made for that form (below).
- *Reads and body.* The tensors read and the scalar steps, as lists of any length.
- *Out.* `Fresh` when the tensor written was made for the walk and nothing read it before the
  first round; else the tensor itself: `Renew` when it has one owner (R13), else `Into`, by the
  rule of writing in place (06; R5).
- *Kinds.* The element kind of each tensor read and of the tensor written, from their types, as
  for every `Loop` (06). In a function written for every element type the kind is a variable; it
  is known in the copy made for a kind (R17), and the `Loop` is made there.

*A region, and its form.* A region is a value that the lowering makes from a subscript, and
nothing else makes one: the tensor, and for each axis its first place, its count, and whether it is
gone along, given whole to the function (`arg`) or fixed at one index. The runtime library reads it
by rows of the registry (how many places it has, the element at a place, the element written at a
place); `range as loop` knows a read at the counter's place by its row, never by arithmetic on the
counter. The *form* of a region is what the build knows of it: how many axes it has, which of
the three each one is, and the size of an axis given whole where the type of the tensor writes it.
A function of the library is written for every form, so inside it the region is a parameter and
the number of its axes is not known.
The form is one more fact that a site fixes, beside the known function (R7) and the known kind
(R17). A *site* is a call, or a function value built: what a function value captures is given
to its body as a call gives its arguments, so the two are asked the one question, for every
fact a site fixes. A site that gives a region made in view to a `same` parameter, or to what a
function value captures, becomes a site of a copy of the callee, or of that body, made for that
form, by the same `copy for`: one for each pair (callee, form). In the
copy the form is known and the parts of the region are parameters (the tensor, the first place
and the count of each axis), as what a closure captured is in R7. There `range as loop` writes
the space from the counts of the axes gone along, as atoms, and the reads at those axes. Where
the region was made, R6 gives each count from the tensor. The forms are those of the subscripts
the program writes, so the copies are finite.
Corrected on 2026-12-25 (FINDINGS E896): this text said "a call", and the code sent a function
value built to the copy for a known function (R7) and not to the copy for a form. `halves`
offers its upper half as a function value that captures the region, so that half of a `||map`
along the rows of a table ran in the code written for every form: two tensors made and three
entries of the runtime called for each row, 140 ns where the lower half took some fifteen
instructions, and `||map` on one processor took three hundred times `map` (the executor's
measure on 1.1.68.180). Not chosen: a quick way of its own for `pieces` (a second loop beside
the one `map` has, law 7); a rule that the library hands a region on by a call and never
captures it (a limit on how a function may be written, which no program would know of).

*A range of places that is a box.* A round need not go through every place of its region: a
piece of parallel work (R15) and a stretch (R18) go from one place of the counter to another.
The places from one number to another, in a space of several axes, are a box of it exactly when
they are part of one axis, at one index of each axis before it, with every axis after it whole.
Every place of the region is the case of the first axis, and part of a row that of the last. A
box is what a `Loop` goes through. So `range as loop` writes one `Loop` for each axis gone
along, with the space `map` has for that axis and those after it, and the run asks, from the
first axis on, for which of them the range is such a box: the first place lies at the beginning
of the axes after it (it is a multiple of the product of their sizes), the number of places is
a multiple of that product, and the part ends within its axis. Where it holds for none, the
round goes on as it was. It is asked once a range, some steps for each axis.
Decided on 2026-12-26 by the design session, on the executor's proposal, from the gate of
1.1.68.186: until then `range box` knew the two ends of this rule only (every axis whole; part
of the last axis), so a piece of a table with rows of 16 was a `Loop` of sixteen places at
most, each asking its box again, and `||map` of each element of `Tensor[U8 * n * 16]` on one
processor took 6.456 ms where `map` took 0.464 (n = 65 536; FR-COMP-047 point 15 allows 1.1).
The cost: a `Loop` with its versions for each axis gone along, where there were two whatever
the axes. Not chosen: a region of one flat axis (2026-12-19: a second kind of space for one
fact); pieces over the first axis alone (a table of two long rows would have two pieces); the
first and the last axis only (a silent limit at three axes); `half way` cutting where a row
ends (the library is written for every form and does not know its axes, and a stretch begins
wherever the one before it ended).

*A region whose rows lie as rows.* In the copy made for a form, the element at a place is a row
of the tensor when all of this holds: one axis is given whole, and it is the last of the tensor,
so a row is one stretch of its memory and a tensor of one axis, as a group is (FR-COMP-034 point
1); its size is in the form; and the elements are whole numbers of a width a group has, in a
number a group has (FR-COMP-034 point 10). The read of the region at the
counter's place is then the read of that row, and the write the write of that row: the two steps
a round over the rows of a table has when a program writes it itself (FR-COMP-034 point 13). So
nothing after tells the two rounds apart, and what holds for one holds for the other: the
versions and the turns of several rows of R18, and the bounded copy of R19.

*A round whose step is a `Loop`.* In the copy made for a form, the element at the counter's
place may be a tensor (an axis given whole), and the function given may work on it with a
`Loop` of its own: `turned a k = a_i xor k_i` along the rows of a table. The condition "scalar
steps only" then reads: scalar steps, or one `Loop` whose reads are that element and `same`
values and whose out is the element written at the counter's place. Such a round is one
`Loop`. Its space is the space of the round and then the space of the step. A read of the
element at an index is a read of the table at the place of both (the axes gone along at the
counter, the axis given whole at that index: `AtAxes`), and the write likewise. No tensor is
made for a row, no region for the round, and nothing is copied. It is the `Loop` that
`m_ij xor k_j` written by hand gives, and nothing after tells the two apart (FR-COMP-047 point
14). `range as loop` does it; there is no pass of its own. Decided by the design session on
2026-12-25, from the executor's M of 1.1.68.180: each row made a tensor, a region and a call of
the runtime that copied the result, 218 ns a row, and 1.1.68.179 did the same. Not chosen: the
row read and written where it lies with the two loops left one inside the other (the round
stays a round, so it takes no turns across rows and joins no loop beside it).
- The row is at the place the axes gone along name, whatever their number and whatever part of
  each the subscript takes: the space is that of the region, as for elements (above). Where the
  rows lie is worked out once, before the walk, and is parameters of the copy: the first row, how
  many rows the region goes along, and for each axis taken in part how many rows are passed over
  at each so many places. The number of a row is then the counter alone, which is what R18 and
  R19 ask of a round over rows: R19 asks it inside the count of the rows (03, `SizeAsked`).
- A function that gives a row of a written size has each result written at its place of one new
  tensor. No tensor is made for a result, and none is copied when the walk ends. Where the type
  does not write the size, the results are tensors of their own, joined when the walk ends.
- A row that is not such a stretch (an axis given whole that is not last, two axes given whole,
  a size only the run knows, elements that are no whole numbers) is a tensor the entry makes for
  the function. The
  result is the same; the cost is that tensor for each place. It is the general way, of which
  the rows above are the part group code can take, and not a second rule.
Why (the design session, 2026-12-25, FINDINGS E836): the form said "given whole" and not how
many elements, so no stage could know that the rows of `m_(, arg) map f` were groups, and an
operation of the processor given to that map was called through the table, once for each row,
on a tensor made for it. Not chosen: a rule of stage 5 for an operation called on an operand
with letters (06, processor operations); a step of M for "a map along groups", which a stage
would then know by its name (against R7).

The function is then a function of one `Loop` and calls nothing: `inline` opens it where it is
called, and joining (06) puts its `Loop` with those beside it. So a map of a tensor by a function
of scalar steps, and an element-wise statement after it, are one pass over the memory with no
tensor between them. The same walk written by a user is that pass too.

What is not this rule, and stays a round (R12: one jump each round, no call):
- a round that calls a function that was not opened, makes a value, reads at another place than
  the counter's, or has a step the table does not have;
- a round whose tensor has a variable for its element kind (R17): a `Loop` has its kinds;
- a round whose region is still a parameter of a form not known when `open calls` ends: a `Loop`
  has its indices;
- a round that hands on a value computed from the elements (a fold). Whether a fold of a tensor is
  a `Loop` is not decided;
- the pieces of parallel work (R15): each piece is a call of `piece`.

Why this rule and not another. Decided on 2026-12-19 (FINDINGS E472).
- With no rule, the maps of a tensor in the library are plain rounds: no call for each element
  (FR-COMP-047 point 14 holds), but a map beside an element-wise statement is two passes and a
  tensor between them. The compiler before made one pass of it, so §4 would not hold.
- A form of M for the maps of a tensor, read by a pass of stage 8, gives the one pass, but then a
  stage knows the maps of a tensor (against R7), and a walk a user writes gets nothing (law 4).
- A space of one index (the places of the region) written inside the function for every form:
  no copy, but it is not the space an `Each` over a region of two axes has, so `m_ij map f`
  beside `m_ij * 2` would be two passes; and it is a second kind of space for one fact (law 3).
  Corrected on 2026-12-20: the first text had the space written in the round itself, "with the
  region made in view after opening", which never holds for a round (it is in a cycle).

**R17. `specialise`: a function given a tensor of a known element kind gets a copy for it.** The
element kind of a tensor (its width, signed or not, a `Real`, a counted value) decides the code that
reads and writes an element. 06 says a tensor form has its kind on the type, and that no kind is
tested at run time. A function may be written for every element type (`Tensor[V * n]`; the maps of
a tensor in the runtime library are). In such a function the kind is a variable of the function.
- M keeps it: the type of a tensor in M holds its element kind, or the variable of the function
  that stands for it (03 §7). Nothing else of a type variable is kept.
- A call says what the type variables of its function stand for, where the kind of a tensor
  depends on them: stage 7 writes on each call and on each function value the kinds that stage 5
  found for those variables. They are a field of the callee, a list of kinds, never part of the
  text of a name (03 §10). (Since 2026-12-22, FINDINGS E625. Before, a kind was fixed only by a
  tensor given or taken back bare, read from the types of M. Those say nothing of a tensor
  inside a list or a record, so a function of any element type that made a tensor and gave it
  back in a list made it in the wrong form.)
- A call fixes a kind when that field holds a known kind where the callee has a variable. Such a
  call becomes a call of a copy of the callee made for those kinds, by the first pass of stage
  8. In the copy each of those variables is the kind, on the type of every tensor it stood on.
- The same copy holds a real in a register (03 §7, since 2026-12-22). A variable that stands on
  a parameter or on the result of a function, and for which a call or a function value gives
  `Real`, is fixed in a copy too. For such a variable the kinds are the ways a value lies (03,
  M: four of them), and "left out" (03 §7: the caller does not know it): "a real"; "a block",
  a value that is always the address of a block (a text, a list, a record, a union of
  records); "a word", one that is never counted (a truth value, a character, unit, a number of
  a fixed width); and "a value", a word or a block told by its tag (`Int`, a union with a
  member held as a word). The table has those rows and no other, so these copies do not
  multiply by the kinds of tensor elements. In the copy for a real the parameter and the
  result are the 64 bits, and no call crosses from a real to a value or back; in the copy for
  a block a holder is called with no tag read, and in the copy for a word nothing is asked or
  called. Since 2026-12-25 (the design session; FINDINGS E877, E895): the text had three
  kinds, and every type but `Real` was "a value", so a list of texts read a tag before each
  call that it always made (a map 66.0 to 68.0 instructions an element, a filter 164.1 to
  177.1, the executor's measure on 1.1.68.180). Not chosen: a fourth kind for the block alone
  (the case that lost, with the word left to read a tag it never needs: one rule, the ways of
  03, not the list of what was measured). Built so far: the real and the block (1.1.68.181).
  The word since 1.1.68.184 (FINDINGS E907): the kinds were a clause each in eight functions,
  and are now the rows of one table (`way row`), of which the word is one.
- *Whether a type is free of reals.* A second fact a site says of a variable, beside how its
  values lie and apart from it: no value of the type holds a real (`RealFree vs`: where none
  of the variables `vs` of the caller does; none listed, it is known). Of a type that may hold
  a real a site says nothing. A function reads it only where it compares values of the
  variable (`AsCompared`, the row of the table for it), by `==` itself or in what it calls
  with it; the copy for `RealFree []` asks whether the values are the same, and the function
  as written reads every part (03 §7, `RowCompared`). So a function that compares, called for
  types with no real and for types with one, is two functions; called for one of the two it
  is one, for the other is not reached. The fact has its own row in the name of a copy, so a
  copy made for it does not multiply by the ways a value lies, and a function that compares
  nothing gets no copy for it. Decided on 2026-12-26 by the design session, on the executor's
  proposal (FINDINGS E940). Not chosen: the fact as a part of `KindLies` (every copy for a
  way would be two); the copy for the type that holds a real and the function as written
  asking "the same" (wrong for a root whose variables nobody says).
- The copy is the copy of R7, made by the same `copy for`: one for each pair (callee, what the call
  fixes), shared by every call. What a call fixes is the known functions (R7), the known kinds,
  the form of a region made in view (R16), and the width of a turn for an operation (R18).
  The kinds are a table with a fixed number of rows, so the copies are finite.
- A call inside the function that hands its own variable on fixes nothing. It is fixed when the
  copy is made: the call in the copy gives a known kind. `open calls` goes on until none is left.

So inside a copy every tensor form and every `Loop` has its kinds from the types, as 06 says, and
R16 makes the `Loop` of a map there. The library holds no number for a kind, and no stage reads
one. A function a user writes for every element type gets the same copies.
A function whose kind is still a variable when `open calls` ends (it is reached only through a
function value, or it is exported) keeps the forms it has for a variable kind: right, with no
`Loop` (R16).

Why this rule and not another. Decided on 2026-12-20 (FINDINGS E472).
- The kind as a number that the lowering gives beside the type, and a copy for each constant: one
  fact in two homes (law 3); only the functions of the library written with that number would
  gain, and the same walk written by a user would not (law 4; R7, last sentence); and a copy for
  each constant has no bound of its own.
- A field of a function with the kind of what it gives: an element reads as an `Int`
  (FR-COMP-031 point 4), so the function given to a map of a `Tensor[U8]` says nothing of `U8`;
  and it speaks of what is written, not of what is read.
- The kind read from the tensor at run time inside the loop: against 06 and FR-COMP-047 point 14.

**The copies of a function have one table, and a copy says the type of each of its places**
(decided 2026-12-29 by the design session with the owner's yes; not built yet; FINDINGS E1076, E1078). The types of the places of
a copy made for kinds are given once, where the copy is made (`kinds put`, `names agreed`, `moves
typed`, in `middle/opt/instancing`), and no later pass works one out: `variable held`, the one
function that types a variable of the copy, gives a number for every kind of whole number, so
`roundseen` makes up no type for a parameter of a join. (First written here, the same day, as
"the three read the types the copy carries": they are the making of the copy, and no earlier
place holds those types; the type of a joined name is known only once the moves are.) The
copies made for a number of rows and the copies made for a known argument (R7, R17) are one table
with one key, the function and what is known of it, and one function that asks whether a copy was
made. A copy is made where a turn first asks for it and stays in the program. Which turn asks
first changes nothing in what is built.

**R18. What the start chooses is a version of a loop; in a version every operation is known.** Two
choices are made when a program starts: the variant of an `arch` operation (FR-COMP-034 point 4)
and the version of a loop (FR-COMP-031 point 8: plain, AVX2, AVX-512). They are one choice: code
made for a set of features of the processor. A level is such a set. FR-COMP-034 point 5 says an
operation used in a loop is part of that loop, with the other operators; so a round does not ask
which variant runs, and does not call it through a table.

A *loop* here is a `Loop` of M or a round (R12). It *reaches* an operation when a call of the
operation stands in what the loop repeats, or in an operation so reached. A loop that reaches an
operation has *versions*, each a copy of the loop made for one set of features `F`:
- *The sets.* The features of each level the target has, and the features of each variant
  reached. Where a round that reaches a variant can take a turn of several rows (below), there
  is one more set for each wider form the target has of an instruction that variant names: the
  features of the variant with the needs of that form (the form of `aesenc` for four groups
  needs the 512-bit level and its own feature). The forms are rows of the table of instructions
  of the target, so these sets are data the build reads. Such a version is written for the
  level that form needs, with its registers, and a step of a turn of `g` rows is one
  instruction for each register of that level, each of the form for the groups one register
  holds: for eight rows, two of the form for four groups on 512 bits, four of the form for two
  on 256, and one a row on registers of 16 bytes. It is the rule the registers already have,
  not a form "for `g` groups" (corrected on 2026-12-21, ASSUMPTIONS A193). So the copies are at most the levels, the variants reached and the
  wider forms of their instructions: never a product of variants and levels. In the order of the
  choice the set of a wider form stands before the set of the variant it widens, the widest
  form first. Added on 2026-12-20 by the design session (FINDINGS E500): without it the turn of
  a variant of one group ran one instruction for each row on a processor that has the form for
  four, and a version for the features of a variant alone was written for the base level and
  its sixteen registers.
- *In the version for `F`.* Every operation reached is the first of its variants whose features
  are within `F`; the portable definition needs none, so there is always one. This is known at the
  build: the call is a call of that variant itself (a part of the symbol, 03), and `inline` opens
  it as it opens any function. An operation called from inside a variant is found the same way,
  from the `F` of the version it stands in. Every `Loop` in the version is written for the widest
  level whose features are within `F`.
- *The choice.* It stands before the loop, once for each run of the loop, never in a round: one
  `Switch` on the word the start filled (R9: a word that cannot change), one arm for each
  version. The processor takes the first version whose features it has, in this order: the
  versions of the variants, in the order FR-COMP-034 point 4 gives the variants; then the levels,
  the widest first. `RIDGUN_CPU` hides features from that word, and from nothing else.
- *Outside a loop* a call of an operation is the `Call` of 06, through the choice of the start.

The copy is again that of R7 and R17: one for each pair (loop, `F`), made once. A target says in
its description (07) which sets it has; a target with one set (the encoder alone, wasm32) has one
version, with the portable definitions opened in it.
A loop that reaches two operations has no version for the features of two variants together unless
one of the sets holds the other; in each version one of them may be the portable definition. That
costs time, never the result. It is the price of copies that do not multiply, and it is said
here so that it is no silent limit (law 4).
*A turn of several rows* (FR-COMP-034 point 6; ADR-0017, which decided what it is). A variant
written `by g` takes `g` groups at once. In a version, a round over rows takes `g` rows a turn
while `g` or more are left, then turns of half that width while that many are left, and so on
down to one row a turn. `g` is given by `turn width`: the largest `by` among the variants that
version takes; where none says `by`, the width worked out below. A round takes such turns
only when no group goes round in it and each of its numbers stays or goes up by one each round
(`recursion shape`: every parameter is `same` or a *counter* by one). A tensor the round both
reads and writes is allowed when every read and every write of it in the round is at the row of
the counter: the rows of a turn then do not depend on one another, and a turn reads its `g` rows
before it writes them (a map along the rows that writes into the tensor itself).
*A stretch between two askings.* A round may have ways out after its count: `pieces` leaves to
`rest` when more than one place is left and it is `told` (R15: a processor is free, or a
worker asks). Where each way out has one
test that is the same at every place of a stretch, that test is asked once, before the stretch:
the stretch goes when it does not hold; when it holds, the round of one place goes on from
there and leaves as it does with no stretches. The places of a stretch are then a counted round
with no way out, and all that this design says of a counted round holds for them, by the same
functions: it is a `Loop` where R16 makes one, and it takes turns of several rows where this
rule gives them. A turn asks nothing; the stretch does.
A test that an entry of the registry gives is the same at every place of a stretch when the
entry reads one word that other threads write at any moment, of the record of the thread or of
the runtime (its row says so: `Carried` is `ToldAt`, a truth read from the word at the address
the row is given, one load that no pass moves; the three generators write it as an atomic
load, since a plain one LLVM may read once for a whole round, as it could in 1.1.68.187, where
the round then never asked again), and no
statement of the stretch writes it: no program can rest on the moment such a word is read, so
one reading stands for the stretch.
A row carried so is advice, and its contract says it: no is always a right answer (R15: a
thread told no does its places itself), so the answer no may be given with no reading, and a
row whose answer a program rests on is never carried so. A way out by such a test is therefore
asked only where more than a stretch is left: what is left within one stretch is done unasked,
and a range as short as one stretch is never offered. The reason: a stretch is the least work
an offer is worth (the number, below). A way out by any other test is asked before every
stretch, as above. Decided on 2026-12-26 on the executor's proposal (FINDINGS E898: light
ranges took 13 % more than on one processor, over the tenth allowed; the executor's measure on
the first build after 1.1.68.186). Not chosen: the same rule resting on "other threads write the word at any
moment" alone, as it was first proposed: that lets one reading stand for many, not none for
one; a word true since before the round began would never be seen by a short range, and a
program that rests on it would be wrong.
A round has stretches only where the work of a place is known from its form: scalar steps, a
`Loop`, the operation of a group on a row, or a value put at a place of the block of results
(`PutAtPlace`: one store, so the pieces of `||map` over a list go by stretches when the work
of the function is known). The steps of a row are read from how it is carried (`Carried`), by
one function and by no name of a row. The work of reading a region is known only where its
form is: a round over a region it was only given has no stretches until it is copied for the
form (FINDINGS E935: cut before, its stretches of 1 025 places ended inside a row, none became
a `Loop`, and `||map` by item took 14 times `map`; the executor's reading of the first build
after 1.1.68.186). A stretch is as many places as make about 16 384
scalar steps, and one place at least; so a row of more steps than that is a stretch alone, and
a table of few long rows is still shared row by row. The steps are those the code of the
version does: a scalar step is one, and an operation on a group is one whatever its lanes
(since 2026-12-26: a row of sixteen bytes done by one operation was counted as sixteen, a
stretch was 256 rows and some 106 ns of work, and its asking a tenth of that: 30.4 µs against
27.2 by group at 65 536 rows on one processor, over the 1.1; the executor's reading of the
gate of 1.1.68.186). Where the places are those of several axes gone along, a stretch is the
largest box (R16, *A range of places that is a box*) from its first place within those steps:
of the first axis at the beginning of whose inner axes the place lies and whose rows, the
places of the axes after it, are no more than the steps of a stretch; the last axis always
serves. So a piece cut inside a row does the rest of that row, then whole rows, then what is
left of the last. The rule of the number: a range is offered only for more than a stretch of
work, so a stretch is the work of at least ten times what an offer costs when nobody takes it,
the tenth FR-COMP-047 point 15 allows; and it stays short beside the 50 µs a worker takes to
wake, since a thread offers at most one stretch later than with none. The number is the power
of two next above that cost times ten, divided by the time of the shortest step. The
executor's measures of 2026-12-26, on a trial build after 1.1.68.186: an offer taken back 80 ns
on one processor and 95 on eight; a step 0.086 ns by group and 0.22 by item. Ten offers are
some 11 000 of the shortest steps, so the number is 16 384: 1.4 µs by group and 3.6 by item.
It was 4 096 until then, with "some microseconds" for its reason, an estimate of this session
that the measure showed wrong (some 0.34 µs). With the range offered whole (R15) what an offer
costs is the offer, its end and the steps of its parts when nobody comes: the number is worked
out again from those figures in the build that has them, and not carried over. A round whose place calls a function of unknown weight has no stretches and asks
before each place, as R15 writes it.
So `||map` on one processor differs from `map` by one word read a stretch. The executor's
measures on 1.1.68.187, `||map` over `map` on a table of 65 536 and of 262 144 rows of sixteen
bytes (FINDINGS E896, E935): on one processor 1.02 to 1.04 by group, 1.01 by row and 1.03 by
element with LLVM, 1.00 and 1.04 with the own generator; on eight 0.56 to 0.69 by group and
0.28 to 0.60 by row with LLVM, 0.27 to 0.47 with the own generator. Open: by element on eight
processors at 65 536 rows LLVM stands at 1.03 where the own generator has 0.27 (asked of the
executor on 2026-12-26). Decided by the
design session on 2026-12-25 (FINDINGS E896: with the question asked before each row, a round
of fifteen instructions a row could not come within the 1.1 of FR-COMP-047 point 15). Not
chosen: the question asked once a turn of `g` rows (the first text of this paragraph, of the
same day: `g` is the width of a register, so rows of sixteen bytes were asked every few rows
and a table of eight rows of a million elements ran on one thread between two askings; and a
round that R16 makes a `Loop` has no turns at all); stretches of its own inside `pieces` (a
rule for one function of the library); a mark on the entry that says "ask less often" (the row
says already what makes it true). `wide turn` writes the body
of a turn of `g` rows from the body of one row:
- a group that stays is that group for every row of the turn;
- a number that stays is one number; a number that goes up with the row is the `g` numbers of
  the rows of the turn, and what is computed from them is `g` numbers;
- a row of a table read at the row is the `g` rows read side by side, and a row written is the
  `g` rows written;
- an operation is its `by g` variant where it has one within the set of the version. Where it
  has none, the call is one call of the copy of that operation *for `g` rows*: the code the
  version runs for it (its variant within the set, or its portable definition), written for `g`
  rows by these same four lines, so the operations it calls are in turn their copies for `g`
  rows, down to the instructions. The width is one more fact a call fixes, and the copy is made
  by the same `copy for` (R7, R17): one for each (operation, set, `g`), shared by every round
  that calls it. Where the body of the operation cannot be written for `g` rows, there is no
  such copy, and the call is a step that cannot be written for `g` rows.

So in a turn the rows go on step by step together (the first step of every row, then the second),
which is what lets the processor work on them at once. Calling the operation once for each row
does not: measured (FINDINGS E500, 2026-12-20), eight calls a turn of a block of AES-256 took
1 941 ns a page against 1 786 ns with one row a turn. And opening the operation into every round
whatever its size would write its code in each round, once for each width, and leave the bound of
opening with no meaning in a version; a copy is written once.

The groups of `g` rows are the vector values of M (06); the `g` numbers of a row are `g` words,
joined into lanes where a lane operation takes them. A body with a step that cannot be written
for `g` rows keeps that version at one row a turn. The results are those of one row a turn, for
every number of rows (FR-COMP-034 point 7).
*Where a turn stops.* A program that stops must stop at the row, and with the line, of one row a
turn, with the rows before it written: the same program on a processor with the wide form and on
one without may not report two faults (law 5). So:
- the test of a turn asks that `g` rows are left and, for each step whose condition is written
  from the counter and from values that stay (a place at the counter inside its axis, at the
  first and the last row of the turn; a table of bytes that holds 256), that condition, as truth
  values. It fails: one row a turn from that row on;
- "can this step stop, given what is known" is one question, asked of a step with what the build
  knows: the count, the sizes a check or a test learned, what the entry of a bounded round asked
  (R19). A step it answers no for stays the checked step of M; M has no step without its check;
- a step that can still stop (a place computed from the data of the row) runs row after row,
  before any write of the turn; a body that cannot be ordered so keeps one row a turn.
Where no variant says `by` the turn is still taken: FR-COMP-034 point 6 ties the turn to the
round (no group goes round, each number stays or goes up by one), not to a `by`. The rows do not
depend on one another, and written side by side the processor works on them at once.
The width is then not chosen: it comes from two facts of the processor and one of the round, and
`turn width` reads them (law 4: no number in the pass).
- *Rows in flight*, a datum of the target beside its levels. Rows that do not depend on one
  another fill the processor when as many are under way as the cycles an instruction of groups
  takes, times the number of them the processor runs at once. For x64 that is 8 (4 cycles at
  most, 2 at once). The row of the target's table holds the number, this reason in one line,
  and the times measured with 1, 2, 4 and 8, so the number is never a habit. Where two widths
  tie in the measure (their times differ by less than the measure differs from one run to the
  next), the datum is the lower one: less code, and nothing lost on a processor that keeps fewer
  rows in flight (the owner, 2026-12-20).
- *The vector registers* of the set of the version (x64: 16; 32 where the set has the 512-bit
  forms).
- *The groups alive at once* in one row of the round, from `live after`, counted in registers as
  the set holds them (a register of the widest form of the set holds the rows of a group that
  form is wide). The count is of the code the turn runs, the same whether that code stands in
  the round or behind a call: a copy for `g` rows that the turn calls counts with its own most,
  added to what the round keeps across the call. A group that is a row of a tensor that stays
  (the keys of a cipher) is not counted: it is in memory and is read where it is used, so it
  needs no register between its uses. Corrected on 2026-12-21 (FINDINGS E542): the count read
  only the body of the round, so the same work took eight rows behind a call and one row opened.

`g` is the largest of 1, 2, 4, 8 (the forms the processors have for several groups) that is not
above the rows in flight and whose rows keep no more groups alive than the registers hold. So a
round with a large row takes a narrower turn, or none, by the rule and not by a word of the
programmer; and a target with no datum takes one row.
The halves for the rest are there so that a short loop loses nothing: with turns of eight and
then one row, a loop of seven rows would take none, where the compiler before took four (§4).
It costs the body written about twice `g` times in each version. That is said here so that it is
no silent limit.
Decided by the owner on 2026-12-20, against the other choice (several rows a turn only where a
variant says `by`): that one leaves a loop slow with no word said unless each library writes
every operation twice, and two texts of one operation can give two results. Here the operation is
written once and the turn is made from that text. No word is added to the language for it: a
word can be added later without breaking a program, never taken away. The first text of this
rule had one row a turn there. Measured (FINDINGS E500): AES-256 in counter mode over a page, whose
operations say no `by`, took 1 958 ns against 385 ns of OpenSSL; the compiler before, with four
rows a turn, 611 ns. So FR-COMP-034 AC-4 and §4 did not hold.
A number of the row is `g` numbers, not "a start and a step": a start and a step cannot go
through `and`, `xor` or a product, which an operation may write (ADR-0017).

Why this rule and not another. Decided on 2026-12-20 (FINDINGS E501, E502).
- A call through the word of the start in every round, as 06 read alone: measured, AES-256 in
  counter mode over a page took 5 069 ns against 392 ns of OpenSSL (14 calls for each block), and
  the portable SHA-256 13 581 ns against 8 625 ns of the compiler before (28 calls for each
  block). The compiler before made the loop one function for the feature, with the variant
  opened in it and the choice once for each run of the loop (611 ns): §4 would not hold.
- A variant opened into a variant of the same processor, with the calling rule kept: the choice
  of the start would stand in two places, the operation and its caller (law 3).
- Every `Switch` on a value that cannot change taken out of every loop: the copies multiply with
  each such `Switch` and nothing bounds them. The choices of the start are bounded by their sets.

**R19. What the count of a round bounds is asked once, before the round.** For a round with a
counter that goes by one to a stop the round tests, `recursion shape` gives the count of rounds as
an atom at the entry. A parameter that moves by one each round then has a first and a last value
at the entry: its start, and its start plus or minus the count. Some steps of the round can stop,
or leave the word for a big number, only by such a parameter:
- the test that the parameter, moved by one, is still a word;
- a place at it on an axis of a tensor that stays, or among the items of a list that stays: the
  entry asks the size of that axis, or the count of the items, and which of the two is said by
  what the read reads (03, `AxisAsked`);
- its sum or difference with a `same` word.

The parameter moves by one, so the first and the last value are the extremes. For each such step
the entry asks its condition at both, once, as truth values and never as a step that stops. It
asks first that the count is not below 0 (a counter already past its stop would have its first
and last value the other way round), and it asks a counter one away from each end of the words,
so that the counter moved by one, in any round, is a word with no fact of its own.
`bounded round` gives two copies of the round:
- the *bounded* round, in which those steps are known to pass. What the entry asked is a field
  of the bounded round, `known` (03): for each condition, its kind and the parameters it is of.
  It is the one home of the fact. No step of M changes its form, and M has no step without its
  check: the layout and the back end, where they write the test of a step and its other path
  (the check of a place, the test that a number is a word, the path to a big number, the test of
  a holder of such a number), ask the one question "can this step stop, given what is known"
  that the turn of R18 asks, with `known`, and write neither where the answer is no;
- the round as it is.

The entry runs the bounded round when every condition holds, and else the round as it is, which
stops, or goes on with big numbers, at the round where it does today. So the results, the stops
and their lines are the same for every input (law 5).
In a bounded round the test of a wide turn (R18) is the count alone.
The verifier of M: a function with a `known` that is not empty is called only by itself and by
the entry that `bounded round` wrote, in the arm where every condition of `known` holds; and each
of its self calls moves each parameter of `known` by one, as `recursion shape` says. So a step is
written without its test only where the test was asked before the round.
An entry asks only what is not said already. A condition of `known` holds where it was asked, or
where a fact of the function that calls says it: one function answers "is this condition said
here" from the facts of that function (03, `Known`), and the pass that writes an entry and the
verifier both read it. A function that owns the items from `a` to `b` of a list (`OwnsItems`, R21)
says that `a` and `b` are words, from 0 to the count of the list: the walk of ranges refuses a
range owned that does not lie inside the count of its items, at every call. It says nothing of
a place among the items (`b` is one past the last), and need not: a round that takes reads no
item by its place, so its entry has no such condition. So
the entry written for a copy that takes asks the conditions its range does not say; where none
is left it asks nothing, its body is the call of the bounded round, and the checked copy, which
nobody calls then, is not written. The verifier's sentence above reads accordingly: a function
with a `known` is called only by itself and where every condition of `known` was asked or is
said, and it is named nowhere else: a value made of it says no condition, so it is refused.
An entry is written again only where the function does nothing but choose: no line of it acts,
and each of its ends hands its own parameters, as they are, to the round or to the checked
copy. That is asked of the body itself, since a new body is put in place of the old one; it
is not taken on trust from the rule that a function which calls one with a `known` is never
opened (section 2), which stands in another place and keeps it true today. Decided by the design session on 2026-12-26, on the executor's proposal, for the build
after 1.1.68.188 (FINDINGS E952: each part of a range on offer went through the entry of the
bounded round, ten comparisons a part, five times in a range of eight places, which its range
already says; the own generator stood at 100.1 and 102.7 ns a call over the bar of 100 on four
and eight processors). Not chosen: the entry left out only when every condition is said, and
whole otherwise (a clause for the case where all are; the rule is by condition); the checks
left and paid by each part (work the walk has already done).
A limit (law 4): the count of rounds is read again from the round as it stands; where it no
longer reads as a round with a count, the entry stays whole.
A pass that writes a function from one that has a `known` keeps it, for the parameters that are
still parameters of what it writes: the entry and the round of R12, a copy for `g` rows, a copy
of `specialise`. The round of R12 is where the time goes, and the facts hold there: it is called
by a function that knows the same and by itself, which is what the verifier asks (FINDINGS E541).
What is not this rule:
- a step whose condition reads the data of the row (a place computed from an element): it stays a
  step that can stop;
- a round with no counter to a stop it tests: it has no count, so no bounded round;
- a round with no such step: no copy is made.

The cost is a second copy of each such round, also of each version of it (R18). It is said here
so that it is no silent limit (law 4).
Why this rule and not another. Decided on 2026-12-20 by the design session (the owner left the
choice to it; FINDINGS E520, E521).
- The tests in every round, as today: measured, the round of the rows of AES-256 in counter mode
  made five of them for each row beside the work of the row, and one row a turn took about twice
  the time of the compiler before for the same work (1 958 ns for a page). §4 did not hold.
- "A parameter that moves by one toward a stop stays a word", with no test: not true of a
  parameter that moves by one toward no stop the round tests (the place `at` of a round that
  counts `k` down). Only the count bounds it, and only a test at the entry knows that its last
  value is a word.
- The sizes of the signature kept in the type of M: they would give the places, not the words,
  and they change 03.
- A second form of each step that makes no check, or a mark on the step: seven forms, or one
  mark on each of many steps, each a place where a wrong pass leaves a read with no check and
  nothing to verify it against. One field on the function is verified at its callers.
- The tests taken out by `simplify` (R6), as the first text of this rule said: the tests are not
  steps of M, the layout and the back end write them, so there was nothing for it to take out
  (corrected on 2026-12-20).
- The tests moved before the round as steps that stop: a program that stops at row 7 would stop
  before row 0, with the writes of seven rows not made (law 5).

**What a round pays is a value: `round costs`.** An operation of M, beside `recursion shape`. For
each function that calls itself, in the M that `optimise` gives, it gives the list of what a round
pays beyond its own work, each with its node:
`RoundCost = NotLast | Calls Sym | Applies | Reserves MVar | Asks MVar` — the self call is not the
last act; a call of a function that was not opened; an `Apply` of a function not known; a block
reserved (a `Make` or a `Fresh` loop that took no block); an owner asked at run time. An empty list
is "one loop". The driver prints it for `ridgunc steps`, with what to change for each; no stage
prints. So every function that calls itself has a line, and the reason given is one the program
has (FR-COMP-047 point 14).

**R20. A call that keeps its value lends it: who owns a parameter is a fact of the call.** `own`
step 2 (06) gives a function one way to take each parameter. A parameter is owned there when the
body keeps a part of it, or could use its block again (R4): with one holder the parts are taken
and the block is free. But a caller that reads the value after the call, or that was itself only
lent it, can give nothing up, and the owned code then counts the parts up and down at each level
(a search in a map: about 360 instructions a level for a search of about 40; FINDINGS E643). So:
- a call whose value the caller keeps, or only reads, runs a copy of the function written with
  that parameter lent. The copy gives a holder to what it keeps and to nothing else. A call at
  the last use of the value runs the function as it is;
- the copy is a function of the program as the copies of R17 are: its name says what it was made
  for (`LentOf m js` beside `ForKinds m ks`), the places lent are data of the name, and the one
  maker of functions from their names makes it. There is no second table of copies;
- a parameter kept whole on some path is not lent: that path needs a holder whoever calls. A
  parameter of an operation with variants is not lent: the run chooses among codes that take
  their parameters one way;
- R1 holds in both: a call in the last place stays one, since a lent value has nothing to free
  after it. A function reached as a value and an exported one take everything owned (Contract 2);
- a function has a copy only for the sets of its owned parameters that some call lends, so the
  copies are finite: at most 2^n - 1 for n such parameters, and never more than the calls
  written. No cap is set. It costs size (the compiler itself: 904 copies of 832 functions among
  11 270, 4.5 % of its binary), never the result. It is said here so that it is no silent limit.
Open (FINDINGS E649): a parameter of a join is lent when every jump to it gives a lent value.
Why this rule and not another. Proposed by the executor (ASSUMPTIONS A203) and accepted on
2026-12-22 by the design session. Not chosen: one way for every call, owned (what was) or lent
(a list held in a field would be copied at each change); asking at run time whether the value
has one holder (it is what the owned code does, at each level).

**R21. The items of a list at its last use are taken by the round that reads them, each in its
turn.** R4 takes the parts of a value at one moment, by their numbers. The items of a list are as
many as the run says, and a round reads one in each turn; so a list at its last use kept all its
items counted, and a `map` of it made a second list while the first lived to the end (FR-COMP-047
point 3 and AC-14; FINDINGS E920). The rule rests on one fact, and the verifier of M checks every
statement against it:
- **The fact.** A body *owns the items* of a list from place `lo` to place `hi`: each is there,
  held once, and nobody else takes it. It is a `Known` of a parameter, or it is born in the body.
  It says also how the range ends: *emptied* (the items are gone and the block with them) or
  *filled* (each place taken was given a new value, and the block is the result). A range is
  from a number to one that is never the lesser, and both are words: the entry asks it once
  (0 <= lo <= the count of the items), and a take and a cut keep it. So `lo != hi` says an item
  is there, and the numbers of a round that takes ask nothing of their tag.
- **Born.** A part of a list with the shape "every item" gives one place, the items, of a
  type of its own in M (never counted: a `Dec` of it would walk items already taken), and the
  list is held by the entry until the round has ended; so a holder more or less of its block
  inside the round is never the last, and reads no place. Whether the list and its vector have one
  holder is asked once, at the entry (a filled range asks one thing more, that the list is the
  whole of its vector; the two are two facts), and the answer is a truth value that goes along
  with the range: *whole* when the items are the body's to take. What a copy that owns items
  is given besides, the count of the list and that truth value, are its first parameters, in
  every copy: a function value has what it holds first and what it is called with after, and
  the function of an offered range (R15) is called with two numbers. One code serves both answers,
  as an `Unpack` of R4 that asks serves both; the cases differ in a value the code reads.
- **Taken.** A read that takes item `a` gives a value with a holder of its own: the item's when
  whole, with no count; one more when not, as the owned code counted it before. It is right
  only where the body owns a range that starts at `a` and the test on that way says `a < hi`;
  the body then owns from `a + 1`. For a filled range the place `a` of the block the values go
  into is written once, after the take of `a` and before the range is given on.
- **Given on.** A call that is given a range is given exactly one the body owns, and the truth
  value with it, unchanged. A range given to `range offered` (R15) is held by its handle: a
  row says that `part taken` gives a part of it, which the body then owns (`GivesPart`, with
  `PartBegins` and `PartEnds` for its two ends); that `rest given back` takes back what that
  part has left from a place on (`GivesBack`); and that the function of the range is called
  with parts of it too (`OffersRange`), so a function value may hold items only when the two
  ends of its range are what it is called with. A function says which handle its items are
  of, and whether it holds a part of it (`SharesItems`, `HoldsPart`, 03 §7). The walk refuses a
  second part while one is held, a handle ended while a part is held or before `part taken`
  said none is left, a handle left when a way ends, and places given back that are not the
  end of the part or of which one was taken. An offer is a site as a call is (R16). Until 2026-12-26 a
  range was also given on in the two parts cut at `half way lo hi`, deleted with the halves.
- **Ended.** A body returns only when each range it still owns is empty on that way. The body
  that made the items ends them when the range has come back: the list is let go, and when
  whole its items are not walked; filled, the block the values went into is the result.
  Whether the items are the body's, and the end of an emptied range, are two functions of the
  runtime asked once a list, not code written at each entry: 23 M instructions more for
  1 000 000 lists of two texts through `map` and `fold` (1 715.6 M against 1 692.6 the LLVM way,
  where the compiler before took 2 487.1; the executor's measure), for the bytes of the code at
  every entry.
So a way out of the round, a second read of an item, a step other than one and a cut that is not
between are each refused by the verifier, and the pass that writes the forms is believed in
nothing. The verifier goes once over the statements with the ranges owned at each point, and the
arms of a choice agree where they meet.
- **Which functions.** No shape of a round is read. The pass walks a body with the range it
  owns and the test on each way, by the functions of a held range (learn by a test, take, cut,
  give on, meet), and a function takes when that walk refuses nothing and every function it
  gives a range to takes too: the greatest such set, by the graph of calls. A function the
  walk refuses is right code that takes nothing, so it is counted and not left unsaid (law
  4): the dump of stage 8 always prints how many copies the walk refused, by what the fault
  is over (items, ways, shares, pieces, offers, handles); one refused is judged once. A copy
  refused over a handle (R15) would be a parallel form of the library that lost its taking,
  so the cases ask 0 of that group (ordered 2026-12-26). So the first turn
  written in an entry, its round, `pieces`, `places` and the function offered are one rule, and
  `map`, `filter`, `fold` and a round of the user differ in what they do with a place. Where
  the range of a round ends is read the same way, from the tests on each way and from no one
  comparison: at the first item read, one is left before that number; at a return with none
  read, none is. The walk knows how many are left at least, and not only that one is: a test
  that a number so far past the first lies before the end says that many, a take uses one up,
  and where two ways meet the fewer stands. So a round may give on several items of a turn and
  then the rest (2026-12-26, the executor's proposal; a fact of the walk, in no node of M).
  So a round may compare its number with others too (FINDINGS E947: in
  1.1.68.186 a second comparison left the round untaken, right and slower), and a round that
  ends at the lesser of two numbers is refused by the walk, since no way out says the range
  to either is empty. The
  functions of a held range are the one home of the rule, with units of their own; the verifier
  is a second walk, over the forms written, and reads nothing the pass worked out. A round that
  goes down, one with a step other than one, one with a way out, one that starts at a number the
  build does not know to be 0, a function value made of the round itself, a list whose items
  are read as two element kinds, two lists gone over side by side when one may end first, and
  for a filled range a list that is part of a longer one, are right and not taken; an emptied
  range of items that are words is not taken either, since nothing of them is counted; nor a
  round whose way out calls, last, a function that can come back to the round, since the entry
  has work after its call (the block goes) and such a chain of last calls would grow the stack
  (R1). Said here so that it is no silent limit.
- **A list with another holder** at its last use runs the same code with the truth value
  false: what it counts an item is what the owned code counted before, and one test of the
  truth value more. A list read again after the call is lent (R20) and is not touched by this
  rule: it takes the instructions it took. There is no second code: the entry is called only
  where the range begins at 0 and ends at the count of the items, which covers `map`, `filter`
  and `fold`, and every other call runs the function as it was.
- **`map`.** The block the values go into, of as many places as the list, is the list's own
  when whole and a new one when not: one form gives it, and the one function that says what a
  right side makes says of it that it makes no new block, so nothing takes the two for apart.
  It is written by the write of a place every block has; the verifier holds that place i is
  written after item i is taken. `filter` and `fold` empty the range; a filtered list is written
  where it is written today, since a block in use gives back no half. Where a block is filled
  is found by the facts of rows and no name: a block that a row says holds nothing
  (`HoldsNothing`), given by one call with a list of as many items at its last use, which the
  function holds itself and reads no more, and read after as the list (`IsThatBlock`); what
  else is done to the block between leaves its places as they were (`SparesPlaces`, or a
  function the program shows to). One limit, said here: the block made and the read of it as
  the list stand in one run of statements, with no choice between them; with one, a new block
  is filled as before.
- **How the set is found.** What the rule knows of a function (the lists it reads, at which
  places, what it gives them to) is worked out once, and the graph grows: a function written
  by the rule is one more, read once. A node is a function with the list it is given; it is
  made once, so the turns end, and they are at most the nodes. The work of a turn is what the
  turn before wrote and nothing else of the program (FR-COMP-047 point 11). The first build
  of 1.1.68.186 made the graph again each time a function was written: six times for the
  compiler, 12 s of the 203 it took to build itself (the executor's measure). As installed,
  each turn still goes over every entry; the design session ordered on 2026-12-26 that it
  read only what the turn before wrote, with a chain of n such functions as a shape of
  growth.
- **The pieces.** `||map` and `||filter` ask the holders once, before the pieces. That every
  place is given to a piece once is said by rows, since the word of a range is the runtime's
  and no walk of M can see it. Each is a fact of its own in the row, with a unit of the runtime
  function that shows it: the parts `part taken` gives of one handle, less what `rest given
  back` takes back, and the parts the function of the range is called with are each place of
  the range once; every one of them is done when `range ended` returns (until 2026-12-26 the
  ranges proved the first, cut at `half way`, and rows said the rest of `offer` and `finish`;
  R15); the call reads and writes no place
  of the block it is given (those that make its pages ready); the block it gives has as many
  places as its number and none holds an item yet (`block made`); the list it gives is the
  block it is given (`block as list`). Each has a unit of the runtime function that shows it.
- **No copy for the answer.** The first build of this rule had two codes, one that takes and
  one for a list with another holder, each a copy by the one maker of functions from their
  names. Most calls give a list the build cannot say is held once (the result of a call, a
  parameter, a join), so nearly every `map`, `filter` and `fold` made for a function given got
  both: the compiler went from 10 974 functions to 18 127 and from 9 403 224 bytes to
  12 814 416, and built itself in 269.5 s of processor for 190.4, to save 3 % of the
  instructions and 5 % of the peak of its own check (the executor's measure, one run each).
  The size alone is over what the gate allows. So the answer is a value and not a copy.
- **What it rests on.** Between the take of item i and the put at place i that place names a
  value the function now owns. Nothing walks the block then, because nothing lets go what a round
  holds except the round's own statements: a thread ends when its entry returns
  (`__rg_clone_thread`), a `stop` of an agent touches no thread and the step that runs goes to
  its end (`pra stopped`), `with timeout` is a deadline that calls read, and all else that ends
  a thread ends the program or lets nothing go (`rg_fatal`; a system call a program makes
  itself). Whatever is added that lets go the holdings of a thread from outside comes through
  this sentence first.
Decided on 2026-12-25 by the design session, on the forms the executor proposed. Not chosen: a
row of the prelude that gives `map` the block of its list (a rule of `map`; `filter`, `fold` and
a round of the user would each need theirs); a fact that two names are one block (two names
for one memory were the three wrong values of that day, FINDINGS E906, E910, E911); a new block
with the items counted when the list is kept (one pass more for the common line); a 0 written
at each place taken (a store an item for a walk that the sentence above shows nobody makes); a
row that says of `pieces` that it gives each place once (believed, where the ranges prove it);
two codes, one for each answer of the entry (above: 36 % of the compiler's bytes); a copy of a
list that has another holder, then taken (the memory of a second list); taking only where the
build knows the holder (156 of 2 311 entries called by name).

**R22. A call is opened inside a cycle too, once; a function that is only a last call is passed
over.** (2026-12-28, FINDINGS E1051; the design session's rule; for 1.2.0, not in 1.1.68.194.)
06 opened a call only of a function in no cycle. The reader of the compiler is one cycle of
322 of the 2 616 functions of stages 1 to 4, since an expression reads its operands and they
read expressions; so every combiner given a step of the reader stands in that cycle and none
of its calls was opened, however small: 26 859 of the 54 626 calls stage 8 of the compiler
leaves are of a function under the size that lies in a cycle. What it cost was seen where a
step gives its outcome: the value is made in one function, given back, and taken apart by the
place that gets it (2 176 of the 25 735 places of the compiler that make a block, in 896
functions), and the rule that leaves no block for a value made and taken apart in one body
(R6) never met them. Of those places this rule reaches 333; R23 and R24 are for the others.
(The executor's counts, by a search of the text of stage 8, 2026-12-28.)
- *Passed over.* A function whose whole body is one last call of another function, with its
  own parameters as the operands in any order, is passed over: a call of it is a call of the
  other, with the operands in the other's order. It is an identity; no size is asked, and it is
  done before any call is opened, again while the function reached is such a one, and it stops
  at a function already passed on that way (functions that only call each other for ever stay
  as they are).
- *Opened once.* After the walk of 06, which opens to any depth the calls of functions in no
  cycle, one pass goes over every function: a call of a function in a cycle, from another
  function, is opened when the other's body is under the size number of 06, with the body the
  other had before the pass. The pass reads all the bodies as they stood before it and does
  not go into a copy it puts, so a call that a copy brings is not opened, in the component or
  in a function outside it (the copy of a function that calls itself brings that call, which
  is then a call of another function). So it ends by construction, every call being opened at
  most once; the result is the same in any order of the functions; a function grows by at
  most the size number for each call it had; and the call needs no mark, so no type of 03
  changes (the executor's reading of `calls opened`, 2026-12-28: it already goes over a body
  once and leaves the copy it puts unwalked; what opened further was the repeat round it).
- *Not itself.* A call of a function in its own body is not opened: the copy would hold the
  same call again, so nothing is removed. Such a call that is last is a round (R12).
- A function that after this calls itself last, where it called another, is a round as any
  other (R12): two functions that only call each other last become one loop.
What holds after it, and is its test: in stage 8 of the compiler no value is made in one
function and only taken apart by the one place that gets it, where that function is under the
size number; a call and a pipe read by stage 4 cost no more than in 1.1.68.193.
Not chosen:
- *One function of each cycle kept, the others opened to any depth.* It opens deeper, but which
  function is kept would be chosen by an order or a guess, and the code built would follow it.
- *A function every end of which gives a value made there gives its parts, and whoever needs
  the block makes it.* It would reach most of the 896 functions whatever their size and their
  callers (452 give the same constructor at every end, 286 several constructors all made
  there; nearly all with one or two parts). But no function of M or L gives back two words
  today: it needs a result of several values in M, in L and on the three targets, where R23
  needs nothing new. It is for what R22 to R24 leave, at most the 313 of the 896 that are
  called from several places, and it is counted again when they are built.
- *The clauses as they were before they became combiners* (10): the cost was of the missing
  rule, not of the composition.

**R23. A function reached from one place is opened there, whatever its size, where that does not
make the stack deeper.** (2026-12-28,
FINDINGS E1051; the design session's rule; for 1.2.0.) The size number of 06 bounds how much
the code grows when a body is copied. A function that one call of the program reaches, by
name, and that is never a value nor a root, is not copied: it moves, and the function is gone
(law 7). So the number is not asked of it. The call is not of the function to itself, and
inside a cycle it is opened by the pass of R22, with the body as it stood. 11 974 of the
15 841 functions of the compiler have one place that calls them, 2 265 of them over the size;
583 of the 896 functions of R22 are such, 367 of them over the size, the largest of 648
statements.
- What it rests on: every stage after it costs in proportion to the size of a function, which
  the shapes of growth already ask of each stage. A stage that grows faster on the longer
  functions this makes is the fault, and gets its row; the rule is not bounded to hide it.
  LLVM's time on a long function is the exception FR-COMP-047 point 11 names.
- **It moves first.** (The executor's finding, 2026-12-31.) Such a function is moved before values
  are unmade across a cycle (R6), whose copies would give it a second call, and before the
  small functions of a cycle are opened (R22), and what is left with one call by that opening is
  moved after it. In the other order the opening of a small function that calls it gives it a
  second call: it is then reached from two places, stays a call, and makes its value each round.
  To move copies nothing, so it takes nothing from what R22 may open.
- Not chosen: a second, larger number for such a function. It would be a limit with no reason
  behind it, and the function just over it would keep its block.
- **Opening never makes the stack deeper** (the owner, 2026-12-30: FR-COMP-047 point 13, commit
  f8f9ef24; "Escojo la 1"; the form is the design session's; not built in 1.1.70.2). As the
  rule stood, a function opened into one that calls itself and goes on after the call gave its
  room to every level of that one, also the levels where it does not run, and a deep recursion
  that ran went out of stack. An optimisation never makes a program that runs fail. So:
  - What stage 8 measures is the most words of places alive at one point of a function, by one
    walk backwards over M with the types M has (the walk that counts the groups alive is the
    same one). It is not the size of the frame, and the text does not call it so: the frame is
    of stage 9 and after (the slots are of L, shared by spans, some in registers by the target,
    and with LLVM and wasm the tool gives the room and the compiler never sees it). It is the
    least a frame must hold, it rises and falls with the frame, and it is the one datum M has.
    One function, and stage 8 its only reader.
  - It is asked of the function that calls, as it stands and with the body opened. Where the
    second is larger, and the function that calls is one that calls itself and goes on after
    the call, by itself or through others (a call that is not last inside its component of
    the graph of calls), the call stays. Everywhere else it is opened as before: in a function
    that does not call itself the two rooms were one above the other already, and the opening
    takes no more than the call did.
  - The room of a function is taken once, by one walk, before any call of it is opened, and with
    it the words alive across each of its calls, those of a function value too. A call is judged
    by them alone: the words alive across it, and the room of the body, against that room. A
    call that comes with a body opened stands at the words alive across the call opened and
    those alive across it in the body, which the walk of the body has given. So no opening asks
    for a second walk, each call is judged apart from the others, and the order of the
    openings decides nothing. The room judged by is that of the function before any opening:
    a level never takes more than it took as it was written.
  - A frame is one size for the whole function, the most at any point. So a body adds room
    wherever what is alive at its place plus what it holds passes the most of the function
    that calls, also when all it holds is free again where that function calls itself.
  - Because the measure is not the frame, its case is the proof and runs on each target: the
    deep recursion below, in the stack it ran in.
  - `ridgunc steps` has a line for each call kept so, with the two rooms.
  - It is asked of every opening into such a function, of a small body under the size number
    of 06 as of one reached from one place: the one rule that judges an opening asks it, and no
    opening has a measure of its own. A bound on what one level grows is no bound on the stack,
    which is that times the depth. It is asked in those functions only, so not of every opening
    of the program. Where a small opening would grow the room of a level the call stays: one
    call more a level, in a function that pays a call a level already.
  - Its case: a function that calls itself, goes on after the call, and calls from one place a
    function of many places, at a depth that ran before R23: it runs, in the same stack.
  *Not chosen*: R23 as it was (it breaks programs that run); room taken for a part of a
  function only while that part runs, in the three back ends (more general, but new machinery
  in three back ends, two instructions at the entry of each branch, and LLVM optimises worse a
  function whose room changes inside it; against this rule it would save the call alone, under
  1 % of its time, and no memory: whoever reopens it answers the design and the risk, not the
  1 %); the small openings left unasked and what a level grows by them printed (the first form
  of this rule, the same day; the requirements session showed it wrong: a program that ran
  fails, and a printed line does not make it run); the frame of stage 9 asked by stage 8 (the
  first text of this bullet: stage 8 cannot have it); no measure, and no body with places of
  its own opened in such a function (simpler, and it keeps more calls than it must).

**R24. What a step makes after the opening is offered to the opening.** (2026-12-28, FINDINGS
E1052; the design session's rule; for 1.2.0.) The line of stage 8 opens the calls first, and
two later steps make functions: `fused program` parts the round of a loop from its entry
(R12), and `program taking` makes the entry of a function that takes the items of a list
(R21) and the copies for a call that lends. 13 052 of the calls stage 8 of the compiler leaves
are of such a function, most of three or four statements: 6 592 of an entry made by `program
taking`, 6 392 of the entry of a loop, which lay in a cycle while the opening walked because
the function still called itself. No rule refused them; the order did.
- A step that makes functions gives, with the program, the functions it made. The calls of
  those functions, and only those, are then judged by the one rule of 06 (`openable row`) and
  opened by the one substitution: no step has an opening of its own.
- It ends: each such call is offered once, and what it brings is not opened again (R22).
- The pass is the one of R22: it reads the bodies as they stood and opens each offered call
  once.
- After `fused program` nothing more is owed: `reach` and `own` come after it.
- After `program taking` two things hold and one is owed (the executor's reading of the
  sources, 2026-12-28). No `Inc` and no `Dec` is there yet (they are made by `counted
  function`, later), and the modes the counts use are worked out after it, so they are those
  of the opened program. But `reads alone` has settled each body before: each part read
  before its value may change, and under one name; a copy opened after it may bring a second
  name for a part the caller has read. So a body that had a call opened there has its reads
  settled again, by the same leaf, before the modes are worked out. A range of items is
  found by its statements and by the place of its list, in middle and in back; the name of
  the entry is used only for names, numbers, parameters and which are lent, so no use of a
  range is tied to the entry it was made in (read at every place that names a range; nothing
  was built to try it).
- The entry that R19 makes is offered as any other: it is a function a step made.
- **A call of a small round whose run is short is that run** (`short runs written`,
  middle/opt/unrolling; the executor's rule, accepted by the design session on 2026-12-31; not
  measured). The numbers written at a call may say how many rounds it takes. The round is opened
  where it is called, then where it calls itself there, until no call of it is left. The call stays
  as it is when a choice between ending and going on is left to the run, or when the rounds together
  are over the size a body may have to be opened. That bound ends the tries too, and a function grows
  by no more than an opened call may bring. The counts of the build say how many calls were tried
  and given up; were they over 1 % of the build, the number of rounds is worked out first.
Not chosen: the opening moved after those steps (they read what it leaves: a loop is fused and
a list's items are taken in the code as opened); each maker writing its calls already opened
(the rule of opening would then live in three places).


**R25. A parameter of which a function reads one part is that part.** (2026-12-28, FINDINGS
E1057; the design session's rule; for 1.2.0.) A function that is given a whole value and reads
one part of it keeps the whole alive to its last read, and its caller cannot let it go before.
It was seen in the compiler building itself for x86_64-elf: the function that makes the object
was given all of what stage 9 made, for the pool alone, and read it last; so the program of L
stayed alive while every function became bytes, 65 MB added in that walk where 1.1.68.193
added 8, and the peak of the build stood 6 % over it. Given the pool, the walk adds 8 MB again
and the peak is under 1.1.68.193 (the executor's trial, memory sampled every 10 ms). `own` had
done what it should with what it was told: the caller did give the value.
- A parameter of a function reached only by name (never a value, never a root), that the
  body uses only to read one and the same part, or to give on as that same parameter in a call
  of the function to itself, becomes a parameter that is that part. Every call reads the part
  before the call and gives it.
- Which reads: those M says are of a part that every value of the type has and that cannot
  change while the value lives (`EveryValue` or a part of a tuple, and `CannotChange`: 03).
  The two are facts each read already carries; nothing new is worked out. A part of a `mut`
  field is left: the function, or something it calls, may write the field before it reads it,
  and a read moved before the call would give the old value, a wrong result and not a cost. A
  part that lies only in the values one test chose is left: before the test it may not be
  there. (The executor's reading of M, 2026-12-28.)
- What it costs, where it costs: a function that reads the part only on a way seldom taken
  makes every call read it, one load. The part is lent where the caller keeps the whole past
  the call, and takes the holder the whole gave up where the call was its last use.
- The type of the place the caller reads the part into is the type the function gives the
  part, as it is. It is true in the caller because a type of M holds no variable of a signature
  after `kinds written`, the first pass of stage 8 (R17), and this rule runs after it. That
  pass gives every function to `kinds put`, those with no copy too: a variable that a copy
  fixes gets its kind, and one that no kind is said of is held as a counted value, told by its
  tag (`ElemCounted Nothing`), as `Standing k` becomes a value of any type. A function called
  with the elements of a tensor of a number kind has a copy for that kind, and its callers call
  the copy; so a place of counted values is never given a tensor of numbers. The verifier of M
  refuses a variable in a type after that pass (from 1.2.0.0), which is what holds this
  sentence true. (2026-12-30; read in `middle/opt/instancing` and `mir` by the executor and by
  the design session, and run by the executor with elements of three kinds given through a
  function, a record that holds one, and a choice of two. Two texts of this point were written
  and withdrawn the same day, each on a reading of `ElemCounted` that the sources did not
  bear: that `Nothing` says "not known", and that a variable stays after the first pass.)
- It is done after the calls are opened (R22 to R24) and before `own`, so the counts are
  placed on the program as it then is: the caller that had the whole at its last use lets it
  go there, by the rules that already stand (R4).
- It is one walk over the components of the graph of calls, callees first: a function is
  judged when those it calls take what they will take, so one that only handed the whole on to
  such a parameter reads one part of it too, and is judged so in the same walk. Inside a
  component it goes on until no parameter becomes a part; each time a parameter is a part of
  what it was, and the parts of a type are finite in number, so it ends. (As built for 1.2.0.0,
  the executor's form. First written here as "repeated until nothing changes" over the whole
  program: the same result, and every function read again at each round.)
What holds after it, and is its test: in stage 8 of the compiler no function reached only by
name has a parameter read by one such part alone. (A search of the sources, functions of one
clause, found 730 of 5 759 parameters of a record read by one field; it did not ask whether
the field is `mut`, so the count that judges the rule is the one over stage 8.)
Not chosen:
- *A line of the lint for each such parameter.* Most of the 730 look into a value that lives
  on anyway; a line for each would be noise, and the build can do it where a person would have
  to.
- *The parts read, when they are several.* Each part is an operand more at every call, and
  what was counted and shown is one part. It is written when a count shows a whole kept alive
  for two.

**R26. An item read from a list the function is lent is lent as well.** (2026-12-28, FINDINGS
E1086; proposed by the executor, accepted by the design session with its conditions.) Who
called holds the list until the function ends, and a list lent is not changed, so its item
has another holder for as long as the function can read it. Until this rule the read gave the
item a holder, the code asked whether it was the only one, and took it back: work for nothing
on every turn of every round that reads records. The records of a list read again cost 115.73
instructions a turn with LLVM, over a bound of 115.3; with the rule 35.72, and 58.26 of at
most 143.0 by the pure generator (the executor's measure).
- The read by index says it (`Change`, 03): `CannotChange` on the item of a list lent, and
  the read gives no holder. There is no new word: it is what a read of a part that cannot
  change already said.
- The item takes a holder where it is kept: given back, put in a value, put in a function
  value, handed to a function that takes it as its own.
- An item the code asks whether it is held once, to write in its block, takes its holder at
  the read (`AskedAlone`). The count of a value with no holder of its own says nothing of who
  else holds it: asked, it answers "one" while the list still holds it. This was the fault of
  the rule as first written (a trial build, never installed): a `map` inside a `map` over a
  list of lists wrote its texts into the items the outer list held. One of the 4 949 such
  questions in stage 8 of the compiler was asked of such an item, in the round of the product
  of tensors; so only that product failed.
- "A list lent is not changed" means: its own block, which items it has and their order are
  not written while it is lent. An item with a `mut` part may be changed, and whoever holds
  the list sees it, as the language says; a `mut` part is read with a holder of its own, so a
  write that lets the old part go does not free what was read out of it.
- An item of a list the function owns takes its holder at the read, as before. To lend it
  the list would have to be held to the item's last read, and copied where it is changed in
  between; that needs what is read after. It is another rule, not written; it is said here so
  that it is no silent limit.
- One home for what a use asks of the holders. Every place an operand can stand (`Position`)
  has one answer (`holder owed`): it gives a holder (a value kept, an entry that takes, a
  parameter the function owns, a jump to a join that owns), it asks for one (`AskedAlone`),
  or it asks nothing (what the runtime keeps by a holder of its own, a rest read into a list
  of its own, a parameter lent, a read, and a write into a value, `WrittenIn`, which changes
  it for whoever holds it and frees and keeps nothing). The answer is written for every
  constructor by its name, with no line for the others, so a new place cannot be added
  without its answer. What places the holders and what judges them both read it; neither
  depends on running before the other.
- The verifier of the holders refuses, each by its own line: the list let go, written over,
  given to a function that takes it or put in a function value before the item's last read;
  the item given away with no holder of its own; a value with no holder of its own asked
  whether it is held once. The verifier of M refuses `CannotChange` on an element of a
  tensor, on a number the read makes a value, and on an item the runtime gives.
What holds after it, and is its test: in stage 8 of the compiler no question of one holder
is asked of an item read with none (0 of 4 958), and no value with one more holder is given
as one of a single holder (0 of 2 302 calls); and the compiler built with the rule as first
written is refused by `own` on its own sources (the executor's counts).
Not chosen:
- *A third answer of `Owner`* (`Kept`, the design session's first word for it): two words
  for one fact, since `Change` already says "read with no holder".
- *Repairing the first form where it failed* (the one round): the fault was a class, any
  value with no holder asked whether it is alone, and the rule is said of the class.
- *The bound moved, or the test of stage 9 put back* so that LLVM spills nothing: the count
  is what the code costs.


**R27. The code of a join is written for each way only where that pays and fits.** (FR-COMP-047
point 17; the three rules are the owner's, 2026-12-30, with the five details the requirement
gives; the form here is the design session's. Not built in 1.1.70.2.) The lowering writes a
join once, and a bind some ways computed and others did not reaches it held or not (06, *A join
is written once*). Asking that mark is a test of a word at each use. A copy of the code of the
join for each set of binds computed asks nothing: in a copy every bind is computed or is not,
and the choice on it is its arm (R6). The copies are the optimisation; the mark is the code.
- **Where it is asked.** Of every join that takes a bind held or not, in one pass of the line of
  stage 8 that stands after the calls are opened and before `own` (so the code of a function
  opened into another is judged where it runs, and what the copies hold is counted once). Where every way
  brings the bind, or none does, there is no mark and nothing to copy.
- **What is counted first.** Before a copy is written: the sets of binds that reach the join
  along the jumps of the function, which are its copies (as many as reach it, not two to the
  number of binds); the size of the code each copy repeats, joins inside it with theirs; and
  the work of the cheapest path that passes a use that asks. One walk of the function gathers
  them, a set for each join (01 A8). The unit is the step, the one `weighing` counts in (R15) and
  the stretches too (R18). The pass is on M and asks the work of a path of statements, so it
  reads the steps of each right side where the stretches read them (`rhs work`); `weighing`
  gives the steps of a whole function of T and is not asked here. A right side whose steps
  that function does not know is the call of unknown work of rule 1. (Made exact 2026-12-30 on
  the executor's reading: this said only "the one `weighing` counts in".)
- **Rule 1, the cost.** The copies are written when what the marks cost on the cheapest path
  that asks one is more than 5 in 100 of the work of that path. What a mark costs is all it
  adds to the path: each test of it, and each word a jump gives to hand it on, with the word
  given in the place of a value that was not computed. A jump is one step and one more for each
  word it gives, whatever the word is, so the path and the part of the marks are counted in one
  unit. A mark kept in a cell (06, *Cells*) costs its writes and its reads there. A call whose
  work the build does not know counts as large: a path with one asks for no copy.
  (Corrected 2026-12-31. The owner's rule is "the marks cost more than 5 %"; this text of the
  design session said "the tests of the marks", which is a part of it, and 1.1.70.3 was first
  written so: a mark handed on by d joins cost nothing in the count. The executor saw it when
  the owner reminded them of the limit. A word given may cost nothing in the end, when it is in
  its register already: the count is then on the side of writing copies, which rule 2 bounds.)
- **Rule 3, a repetition.** In a function on a cycle of the calls of the program, by itself or
  through others, and in any code that runs inside a repetition (the body of a round or of a
  loop, a function given to one), the copies are written also under 5 in 100.
- **Rule 2, the room, which bounds both.** All the copies of a function together, with the code
  that repeats around them (the round or the loop they stand in and what it calls), are within
  the cache of instructions of the target. Where they are not, no copy of that join is
  written, and the join stays as the lowering wrote it. The size of that cache is a fact of
  the target and stands in its row (07), with the size of a statement of M on it, measured
  over the compiler itself and written with its date. A target whose cache is not known has
  a prudent one in its row: half of the smallest known.
  A join refused by this rule alone is said: `ridgunc steps` has a line for each function with
  such joins, with how many and the size (01 A5). A join refused by rule 1 is not said, as
  nothing that pays was left out. (Seen by the executor, 2026-12-31: the limit was silent.)
- **One form, whatever is copied.** A join whose copies are refused is not a second kind of
  code: it is the code of the lowering, right by itself, and the copies change no value. No
  flag asks for them or refuses them, and the same program gives the same bytes.
- **Left for after 1.2.0** (the owner, 2026-12-30: "Coste desconocido, por ahora vale, lo
  pondremos como mejora tras las 1.2.0"): an estimate of the work of a call the build does
  not know (17, L14).
- A copy for a set of binds that no run can bring (two conditions of which one follows from
  the other) is written like the others: which sets reach a join is read from the jumps, and
  nothing here reasons about the conditions. Where the ranges of R6 show a jump is never
  taken, it is gone before this rule counts.
- Not chosen: the copies as the base, with the mark where they are too many (what
  1.1.70.0 to 1.1.70.2 would become: the code a program gets would change form at a bound);
  a count of the binds as the bound (three binds in a round may fit and pay, twenty at the
  top of a program do neither: the rule is cost and room, not a number); the decision in the
  lowering (it does not know what is opened into what, nor what repeats).

**R28. The elements of a tensor at its last use are taken by the loop that reads them.** (Decided
2026-12-31 by the design session, by reasoning; written in the executor's tree of 1.1.70.3, read, not
measured.) A tensor of values holds one holder
of each element (06, *Elements of any kind*). So a loop that only moves them, as a table of texts
with its axes in another order, gained a holder for each element, and lost one for each when the
tensor it read was let go just after: two changes a value for nothing.
- **Which.** A tensor of a kind with holders that is let go just after the loop, that the loop
  reads by one read and names nowhere else, where the place of that read is every index of the
  space once and each alone, in any order. So each element is read exactly once: an axis read at the whole of an index
  has the size of that index (`placed sizes`), so the loop leaves none out. A diagonal, a part
  and an element read twice are not this and are copied as before. It is asked where the block
  of a tensor at its last use is given to an output (`Renew`), by the same walk, and a tensor
  whose block an output takes is not taken here: that output has its own rule.
- **The datum.** The read says how it has its elements: *lent*, as today, or *taken*, with the
  holders of the tensor known to be one or asked (`Holders`, as `Renew` has them). A read that
  takes gives its value with a holder. Each output that stores the value needs one: the first has
  that of the read, each other gains one, and a value no output stores is let go.
- **Asked once.** Whether the tensor has one holder, and is the whole of its data with nobody else
  on it, is asked before the loop, and the answer is a word the loop reads (R21): where it is not,
  the read gains the holder, so one code serves both. After the loop the tensor is let go, and
  when it was whole its elements are not walked.
- **The verifier.** A loop that takes a tensor ends its variable, as one that renews it does. It
  refuses a read that takes where an index is missing, written twice, or not alone.
- *Its tests*: a table of texts with its axes changed, with one holder and with two; the blocks
  alive at the end are none in both, and with one holder no count of a text changes in the loop;
  the diagonal of the same table, which copies.
- *What it gains* is not measured. *Not chosen*: any set of places shown by reasoning to be read
  once (nothing but whole axes is known to need it); a runtime routine for the axes changed (a
  second way to move elements).

## 2. Where stage 8 changes
From 1.1.70.3 the line of stage 8 is data (13, `m passes`): `optimise` is the fold over its rows, and
`open calls` and `opened program` below are no functions any more, their steps being rows of that list.
The sketch stays as it was drawn, for the order of the steps.
```ridgun
fn :: optimise Program => Program
      optimise p       =  p -> open calls -> fuse loops -> reach -> own

fn :: open calls Program => Program
      open calls p       =  p -> open all -> versions given -> (q => q until stable closed round by functions unclosed)

fn :: closed round Program => Program         -- what is left to open is opened; then each function not yet closed is closed, once
      closed round q     =  q -> open all -> (r => (unclosed of r) fold (acc k => closed acc k) r)

fn :: closed Program Int => Program           -- one function whose content is final: its closed form, a function beside its open form
      closed q       k   =  q -> groups read k -> waits answered k -> bounded round k -> turn written k

fn :: open all Program => Program
      open all p         =  p -> first walks -> (w => w until stable one round by walks lost) -> still reached

fn :: one round Walk => Walk                  -- every function owed a walk, those called before those that call
      one round w    =  (owed in order w) fold (acc k => walked acc k) w

fn :: walked Walk Int => Walk                 -- one function
      walked w    k   =  w -> calls settled k -> loop given k

-- `open all` goes function by function. A function is owed a walk at the start, and again when it is
-- told something new: one it calls was opened, became a `Loop` or was given a copy. `calls settled`
-- opens its calls (`inline`), then the identities and `joins parted` until neither changes the body
-- (`simplify`), again while a call may still be opened; `copies given` and `forms given` send its known
-- sites to their copies (`specialise`: R7, R16, R17) and end in `loop given` for the copy. `loop given`
-- takes the first of two that gives: `range as loop` (the function is that `Loop`); `stretched` (the
-- round that asks and the round of a stretch, which is owed a walk and may be a `Loop` in its turn).
-- A round ends when a walk told nobody anything.
-- **From the inside out: a function is closed when its content is final** (the rule is the owner's,
-- 2026-12-30, relayed by the requirements session; its ground in the requirements is FR-COMP-047
-- point 14; the form is the design session's; not built in 1.1.70.2).
-- The steps of stage 8 are of two kinds. Some build: a call opened, the identities, `joins parted`, a
-- copy for a known value or form, `range as loop`. A later step can build on what they leave. Some
-- close: rows read as groups, the answer whether a function may wait, a round bounded, a turn of
-- several rows. Nothing builds on what they leave: a round that reads groups never becomes a `Loop`,
-- and neither does a round that such a function is opened into, nor a copy made of either.
-- Four rules, and no order of the walk decides what any function becomes (law 4):
-- 1. A function has two forms. Its open form is what the steps that build leave; it is the one that
--    is opened into another function and that a copy is made of. Its closed form is made from the
--    open one by the steps that close, and is what stage 9 is given. A closed form is never opened
--    into another function and never copied. It is a function of the program under a name of its
--    own, the closed form of m, and at the end of stage 8 each takes the place of its m. Nobody
--    calls it by that name, so no step has to ask whether a form is closed: it can only call. That
--    the name is there is what says m is closed, the one datum for the four steps (the executor's
--    reading, 2026-12-30: the program holds one function for a name, and `open all` needs the
--    open forms and the calls of the closed ones at once). What closing makes beside the closed
--    form (the bounded copy, the checked one, the round of one row) is closed too, and one
--    function of the name says so of all of them. A copy of an operation for several rows is an
--    open form: walked and closed in its turn, so a round inside it is bounded as any other.
-- 2. The content of a function is final when nothing in it is left to open. Before the versions are
--    made that is not so of a function that reaches a choice of a variant (the table `choices
--    reached`). Once they are made it is so of every function: a version has its set, and in a
--    function with no set a call of an operation goes through the choice of the run, which
--    nothing opens. So every function is closed, the one where the run chooses also: it has rows
--    to read as groups and pieces that may wait as any other (the executor's reading, 2026-12-30).
-- 3. A version says, of each call of an operation, which code its set gives: a definition, where
--    the set holds no variant of the operation, for one row or for several; else a variant (were
--    only the variant for one row to keep the call, an operation with a variant for eight rows
--    and none for one would have its definition opened before the turn could find the variant).
--    A call whose code is a definition is from then on a call as any other and is opened as
--    such, before anything closes: so the portable copy of a round has the loops of its operations
--    in it when it is made a `Loop`, bounded and turned, as the same loop written by hand has
--    (point 14). A call whose code is a variant stays a call until its turn is written, since the
--    turn is what puts the variant of several rows in its place.
-- 4. Whether a turn is possible is a question, and writes nothing: it is asked of the round as
--    `rows taken` would leave it, with its operations as calls, when the versions are made. It
--    reads the shape of the round and the variants declared. Where no variant says `by`, the
--    width of the turn also reads the groups alive at once in each operation called, as that
--    operation stands when the versions are made, to fit the registers (R18): a matter of speed,
--    read from a program in which the first walk has ended, so no order decides it.
-- So the line. All is opened with the operations as calls; the versions are made, once; then, until
-- no function is left unclosed, what is left to open is opened and each function whose content is
-- final and that is not closed is closed, once. The first time round opens the definitions the
-- versions made calls of. A closed form is walked by `open all` as any function: the time after its
-- closing, the variants its turn names are opened into it, each after the copy its form asks is
-- made and walked (a variant given a region is a copy for that form first). What that brings is a
-- function as any other, walked and closed in its turn. It ends: a function is closed once, and
-- each time round but the last closes one or opens a call, of which `open all` has its bound (no
-- function that may lie on a cycle is opened: FINDINGS E1243).
-- `versions given` once is enough: a function born later carries the set of the one it was copied
-- from, and a call of an operation opened later in a version is judged by that set. The verifier of
-- stage 8 says it: no round that reaches an operation with a variant that asks something of the
-- processor is left without a set.
-- `open all` is told from which function on it owes a walk: the versions and the closed forms are
-- added behind those already walked, so each time after the first it walks what is new and what
-- that tells, not the program again.
-- The steps that close one function, in their order: its rows read as groups, since the steps after
-- stand on the lanes each statement names; whether it may wait; its round bounded, the entry beside
-- the bounded and the checked copies; its turn, which asks its conditions of that entry and is taken
-- by the bounded copy. Nothing of a variant waits for the count of the round: every read and write
-- of a row is written by the turn, and the variant is given groups (the executor's reading of
-- middle/opt/turns, 2026-12-30).
-- Cost: the walk as before; each function closed once; the question of a turn once for each set of a
-- round. In proportion to the program times the sets of the target.
-- That rows read as groups is no step of the walk was
-- decided 2026-12-26 on the executor's finding (FINDINGS E957; its measures on two builds after
-- 1.1.68.187, neither installed: `||map` along rows by a function of the program took 20 times `map`
-- on one processor and 11 on eight. First the rows of the round were read as groups before the
-- function given was opened; then, held back until the function was "whole", the rows of the small
-- function were read as groups and it was opened into the round after. In 1.1.68.187 the copy for
-- the form happened to be made last, and the order hid both). Not chosen: a predicate that says when
-- the step is safe inside the walk (`whole`: wrong twice, and right only by what the walk does
-- later; it still says what is opened and what is copied for a form, which a later turn builds on);
-- the step kept in the walk for a round, since a round is never opened (it is copied: a round with
-- one region in view and a function value not yet known would read its rows as groups, and the copy
-- for the value would come from that body).
-- Why a walk and not a line of passes over the whole program (as this block had it until 2026-12-25,
-- and the code until 1.1.68.176): each pass read every function at each round though one had changed,
-- so the time was the program times the rounds. The steps and their order for one function are the
-- same; only who is read again differs (FR-COMP-047 point 11).

-- What this replaced (until 2026-12-30; the code of 1.1.70.2 still has it): a fixed line, `opened
-- program → waits answered → versions given → bounded rounds → wide turns → opened program`, the three
-- in the middle once, between two `open all`. Its reason was that a turn must read the calls of its
-- operations before anything opens them; but only the turn needs that, and the line also bounded and
-- answered before the content was there. It had four limits, written here as limits: a round the
-- second `open all` made was not bounded and took no turn; a round that could be a `Loop` only once
-- its operations were opened was never one; a copy the second made of a body that read groups could
-- be no `Loop`, counted as `cpm_grouped`; a function only the second made known kept the answer "may
-- wait". All four were an order deciding (law 4), and the first two broke point 14 for a function
-- given to `map` that calls an operation. They go with the line, and `cpm_grouped` with them: no copy
-- is made of a closed form. The rule that `inline` does not open a function that calls one with a
-- `known` (R19) is no rule of its own any more: a `known` is written by closing, and rule 1 says a
-- closed form is never opened; `known callers` checks the asks of an entry as before. So the row
-- that judges an opening asks two things of the function, that it lies on no cycle and its size,
-- and the stack of R23.
-- The case that proves it (the owner's): `totals = rows map (f => sum f)`, `sum` an operation with a
-- portable definition, built for the set with no variant. The loop over the elements has the same
-- instructions as that loop written by hand in the place of the call. Beside it: the cases of E957
-- (`||map` along rows by a function of the program), and a round that takes a turn by a variant.
-- *Not chosen*: the line with a third `open all` and the three steps again after it (a round the last
-- one makes is still left as it was: the limit moves, it does not go); the steps that close as steps
-- of the walk, done again each time a function is walked (a function is closed as many times as it
-- is told something, and a form closed too early is opened into its callers, which is E957); a
-- predicate that says when a step that closes is safe inside the walk (`whole`: wrong twice).
-- `waits answered` (R15, `may wait`): of a function whose content is final, each question whether a
-- function may wait is answered in the function that asks it. A function value made in that function,
-- or known by the copy it stands in (R7), may wait when, by the graph of calls as it stands then, it
-- reaches a row that waits; one that is not known there may. No question is left after it. On a
-- target of one thread every question, and every `told`, is answered no. The dump prints how many
-- questions were answered "may wait" for want of the function.

fn :: counted function MFn Modes => MFn
      counted function f   m     =  live after f -> (live => place counts f live m) -> take parts -> cancel

fn :: blocks chosen MFn Owners => MFn
      blocks chosen f   o      =  f -> (g => unasked g o) -> blocks wanted -> run reused -> tails written

fn :: fuse function MFn => [MFn]
      fuse function f   =  f -> join loops -> guard in place -> (g => entry and round g (recursion shape g))

fn :: own Program => Program
      own p       =  modes p -> (m => functions p each (f => counted function f m)) -> Program -> known owners

-- Before the modes are read for the counts, three steps prepare the program, in this order (as
-- built, 1.1.68.186): the parts of a value read before it is given to a function that may change it;
-- `calls lent` (R20); `program taking` (R21). `lists owned` is asked first, of the program as it
-- came: the parameters a function is to own so that its callers give the list up are rooms the
-- modes read beside those of R2. The modes are read again after `program taking`, for the counts.

fn :: known owners Program => Program
      known owners p       =  owners p -> (o => functions p each (f => blocks chosen f o)) -> Program

fn :: owners Program => Owners
      owners p       =  calls of p -> components -> (comps => fresh results comps p -> sole parameters comps)

fn :: round costs Program => [[Cost]]
      round costs p       =  functions p each costs of a round
```
`fresh results` and `sole parameters` are `settle over` (09) with `fresh step` and `sole step`; the
second takes the components callers first (the order of `common/graph`, turned). `form/stage8.ridgun` holds these with `simplify` and
`specialise`, over empty leaves, and builds; `form/stage9to11.ridgun` holds `read once` at the end
of `layout function`.
| Leaf | Takes | Gives | Never |
|---|---|---|---|
| `known values`, `rebuilt values`, `unused values` | a function | the identities of R6 | reads the name of a function; changes what the program gives |
| `known function sites` | the program, the recursion shape of each function | every call that gives a known function to a `same` parameter the callee only applies or hands on | copies |
| `known kind sites` (R17) | the program | every call that gives, or takes back, a tensor of a known element kind where the callee has a variable for it | copies; reads the name of a function |
| `known region sites` (R16) | the program, the recursion shape of each function | every call, and every function value built, that gives a region made in view to a `same` parameter or to what the value captures | copies; reads the name of a function |
| `copy for` | the program, such a call | the program with the copy for that pair, made once, and the call sent to it. The pair is (callee, what the call fixes): known functions (R7), known kinds (R17), the form of a region (R16), whose parts become parameters, the width of a turn for an operation (R18) | makes a second copy for one pair |
| `versions` (R18) | a function, its recursion shape, the sets of features of the target | the function; or, when a loop of it reaches an operation, the function with one copy of that loop for each set (the levels, the variants reached), each call of an operation in a copy sent to the variant its set gives, and the `Switch` of the choice before the loop | puts a choice in a round; makes a copy for a set that no level has and no variant reached needs; makes two copies for one set |
| `wide turn` (R18; `wide turns` is each round of a version through it) | a round of a version, the set of that version, the width `turn width` gives | the round; or, when no group goes round in it and each number stays or goes up by one, the round that takes `g` rows a turn while `g` are left and then one | takes a width `turn width` did not give; changes what the round gives for any number of rows; lifts a round where a group goes round |
| `turn width` (R18) | a round of a version, the set of that version, the `by` of the variants within it, the rows in flight of the target, the vector registers of the set, the groups alive at once in a row (`live after`) | `g`: the largest `by`, each no more than the rows whose widest group the registers of the set hold (06, E1242); or, where none says, the largest of 1, 2, 4, 8 within the rows in flight whose rows fit the registers | holds a number of its own; gives a width whose rows do not fit the registers |
| `bounded round` (R19; `bounded rounds` is each round through it) | a round, its recursion shape (the count, the parameters that move by one) | the round; or, when a step of it can stop or leave the word only by such a parameter, the entry with its conditions asked once, the bounded round and the round as it is | asks a condition as a step that stops; changes where a program stops; copies a round with no such step |
| `calls left` | the program | the number of `Apply`s, of such calls, and of calls of an operation through the choice inside a loop | — |
| `take parts` | a function with its counts | `Unpack` by R4 | changes a value that has two owners |
| `lists owned` (R21) | the program | by the number of each function, the parameters whose items it takes: those its callers are to give up | writes a function; names a parameter of a function whose walk of a held range refuses |
| `program taking` (R21) | the program after `calls lent` | the program with each block filled where its list lies (`FilledOf`), each call that goes over a whole list at its last use sent to the function that asks the list (`OpenOf`), the functions over the items (`TakenOf`), and of all of them those the program reaches | reads the name of a function; writes a function the walk of a held range refuses; makes a second code for the answer of the list; reads the whole program again in a turn |
| the walk of a held range (R21; `middle/opt/owning`) | a body, the range it owns, the test on each way | what the body may do with the range at each point (learn by a test, take, cut, give on, meet), or the statement refused | reads what the pass worked out when it runs as the verifier of M |
| `mode step` (changed) | a function, the modes so far | as in 13, and the line of R2 | — |
| `range as loop` (R16) | a program, a function | the function; or, when it is a counted round with no way out whose places are a box of its regions, the function whose body asks what the build does not know and is that `Loop`, or goes on as it was when the run answers no | reads the name of a function; makes a `Loop` of a round that calls, makes a value, reads at another place or hands on a value computed from the elements; makes one of a round a loop went on in |
| `range box` (R16) | the names free in the round, its shape, the regions in view | the boxes the round may go through, one for each axis gone along: part of that axis at one index of each axis before it, with every axis after it whole; the counts the loop goes along, the regions as that box takes them, and what the run must find | gives a box with places the range has not |
| `arm read` (R18, the ways out) | the name of a round, the arm that calls it | its statements, its ways out, what it does after them, and the arm with another body in that place | takes as a way out one with a statement on it that does more than work out a value: that arm is read whole |
| `stretched` (R18) | a program, a function | nothing; or, when each way out has a test alike at every place and the work of a place is known, the round that asks once a stretch and the round of a stretch | changes what the round gives; cuts a round whose work is not known; makes a loop or a turn |
| `stretch counted` (R18) | the round, the scalar steps of a place | the number of places: the fewest of those left, those of the largest box from the first place when several axes are gone along, and 1 + 16 384 / the steps of a place, an operation on a group counted as one step | gives less than one place |
| `entry and round` (in place of `as repeat`) | a function, its recursion shape | the function; or, when every self call is last and the shape shows a gain, its entry and its round by R12 | reads a way of writing; needs a count |
| `reuse` (changed) | a function | as in 13, and a `Fresh` loop before the `Dec` of a tensor it reads only where it writes, as `Renew` (R13) | takes a tensor the loop reads at other places |
| `fresh step`, `sole step` | a function, the two tables so far | the tables without the result that is not fresh, and without the parameters of the functions it calls that it gives a variable not known to have one owner | adds a row |
| `unasked` | a function, the two tables | each `Reuse`, `Unpack` and `Renew` of a variable with one owner on every path marked `Sole`; `Apart` of such a variable and another as true | marks one that an `Inc` precedes |
| `costs of a round` | a function that calls itself, after `optimise` | its `RoundCost`s, each with its node | prints; changes the function |
| `read once` (stage 9) | a function of L | each `Fixed` load in a `Repeat`, from a `Ptr` slot the `Repeat` does not set, before the `Repeat` (R14) | moves a load whose slot is set inside |
| the places of a loop (stage 9, in `node words`) | an `MLoop`, its space | the address of each place laid at the level of the deepest index it uses, from the one the level before leaves; the last-axis index added with no multiply; a read at that level where no output of the loop can be its block (R14) | computes inside a `Repeat` an address it does not move; moves a read a write of the loop may reach |

## 3. Every entry of the catalog and its home
| Catalog | Is the result of | Home |
|---|---|---|
| OPT-001 leaf and tuple-return inlining | `inline` for any small function not in a cycle; the tuple is never built by R6 | 06 inline, R6 |
| OPT-002 self tail call; moves at the last use | R1; `own` step 4 (the last use is the move) | 03 M, 06 own |
| OPT-003 drops at the last use | `own` steps 3 and 4 | 06 own |
| OPT-004 a tensor allocated at once | each tensor form is one `Prim` or one entry | 06 |
| OPT-005 tensor reads and writes without allocation; a write seen by the caller | the form is a `Prim` with kind and rank from the type; R5 | 06, R5 |
| OPT-006 a hash of a concatenation | nothing: the hash is library code since 1.0.56, and FR-COMP-011 point 6 keeps no guarantee for it | — |
| OPT-007 `a:b:c:xs` built once | R6, third identity | R6 |
| OPT-008 word operations in registers; full `U64`; a byte of a text read without a copy | a word never counts (`own` step 1) and R8; `repr` keeps today's form of a `U64`; R3 (`borrowed`) | 06, 07 repr, R3 |
| OPT-009 the frame in registers; direct calls in tensor maps | R8; R7 | R8, R7 |
| OPT-010 loads hoisted; fresh memory | R9 | R9 |
| OPT-011 rows and columns copied by the machine | each form is one `Prim` or one entry; the selector of the target | 06, 14 |
| OPT-012 vector loops; matrix product in cache order | `MLoop` with the table of `ScalarOp`; a product at letters is a `Loop` whose `out` folds the indices its place lacks (06); R10 gives the order | 06 loops, R10 |
| OPT-013 arguments in registers | R8 | R8 |
| OPT-014 `map`, `filter`, `fold` with a known function | R7 | R7 |
| OPT-015 a tail-call loop in registers | R1 and R8: a self tail call is `Again` with the parameters set | 07, R8 |
| OPT-016 a field read without a call or a copy | a field read is `Part k`; a `Part` borrows | 06 |
| OPT-017 a parameter passed on and read by a later argument | M is in normal form: the read is before the call, so the call is the last use | 03 M |
| OPT-018 borrowed parameters | the modes (`own` step 2), for every parameter and not only those matched; R2 | 06 own, R2 |
| OPT-019 tail calls between functions | R1 | R1 |
| OPT-020 a text grown in place | R3 | R3 |
| OPT-021 a rebuilt pattern is the matched value | R6, second identity | R6 |
| OPT-022 a field taken at the last use of its record | R4 | R4 |
| OPT-023 the only use moves | `own` step 4 | 06 own |
| Rule: tail calls stay last | R1, R2 | 03 M |
| Contract 1: how a value lies | `repr` is the one description; the kind of every variable is static (`MType`), so a word gets no count and no drop. This design does not change the form of a word | 07 repr |
| Contract 2: who owns at a call | the modes; a function reached through a closure, and an exported one, take everything owned | 06 own |
| Contract 3: tensors written in place | R5 | R5 |
| Contract 4: closures and specialisation | R7 passes what was captured as parameters | R7 |

The points of FR-COMP-047 that the catalog does not have:
| Point | Is the result of | Home |
|---|---|---|
| 14: work on tensors repeated by a function is one loop, however written | R1 (no call); M has no way of writing, and R12 (nothing that cannot change is done twice); R13 (`Renew`: no block, no owner asked); R14 (no tensor opened again); `MLoop` holds its reads and its steps as lists of any length, and a target short of registers uses slots (R8); R16 (a counted round on one place of tensors is the `Loop` itself, joined with those beside it) | 06 loops, R12, R13, R14, R16 |
| 14: `ridgunc steps` has a line for every function that calls itself | `round costs` | M |
| 15: parallel work runs in parallel at every size, and is never slower for small pieces | R15; R7 (the piece is called directly) | the runtime library, R15 |
| 16: every write to a tensor writes the tensor | R5: `Into` is the tensor, with any number of indexes | 06 loops, R5 |

Two more, of other requirements:
| What | Is the result of | Home |
|---|---|---|
| FR-COMP-010 point 3: a map of a tensor of any element type is the same loop as for one | R17 (the copy for the kind), then R7 and R16 | R17 |
| FR-COMP-034 points 4 to 6, AC-2 and AC-4: an operation in a loop is part of the loop | R18 (the version of the loop, the variant opened in it) | 06 processor operations, R18 |

## 4. How it is known to hold
- The acceptance tests of FR-COMP-011 and the cases under `tests/cases/perf/` are the tests of the
  pass named in §3. A pass is not done while one of them is slower or larger than today.
- The comparison run of the migration (08) compares time and peak memory, not only results, for each
  of those cases and for the compiler building itself.
- Each rule has a case at two sizes that bounds the ratio of the times and the peak memory, on
  every back end, in the gate (FR-COMP-047 points 12 and 13). One time at one size does not show a
  cost that grows with the square of the input.
- The compiler is under the same rule: each stage grows by at most `n log n` in what it reads and
  what it must give (the `Cost` section of each of 04 to 07), and the self-build is not slower or
  larger (FR-COMP-047 point 11). For `specialise` two cases at two sizes (R7): a row of functions
  that each give the next one lambda around what they were given, where the copies grow as the
  row; and the row with two lambdas at two lengths, where the copies grow four times. In both the
  time and the peak memory grow by less than five times for four times the copies.
- FR-COMP-047 AC-11 to AC-13 are the tests of R12 to R15 and of R5: six ways of writing one round,
  parallel pieces that cost and that do not, a write with one, two and three indexes.
- A case that bounds one time by another measures two loops the build cannot remove: each reads
  data given at run time and its result is printed. A loop that only counts is no measure: a
  counted round with nothing in it is run with no loop (R19), so the bound falls to its constant
  and the case passes or fails by the noise of the machine. A case whose measured loop the build
  removes is not a pass: it measures nothing, and says so. Added on 2026-12-21 by the design
  session (FINDINGS E543).
- The catalog's last rule stays a rule of work: every run has a limit of memory and of time.

## 5. What is not shown yet
The rules are reasoned from the catalog, the requirement and the papers named; no leaf is written.
R7 is the largest: it ends because no function lies under itself in the tree of a copy and only
`same` parameters are slots. The first tests of its leaf: a function that changes the function it
hands on, which must get no copy; and a function that gives `map` a lambda around its own function
parameter, in which the function must be called directly.
R12 to R15 are reasoned from FR-COMP-047 points 14 to 16 and from the papers named. Their joining
builds (`form/`), and `pieces` over stand-ins of its three entries does each piece once, in order.
Nothing else of them is run: the bounds of R15 are those of the papers, and the runtime of today
has none of the three entries. The first test of `unasked` is a variable with an `Inc` on one path
only, which must stay `Asked`; of `entry and round`, a function whose stop reads the state.
R16 is reasoned from 06 (loops, `recursion shape`) and R7. `form/stage8.ridgun` does not hold
`range as loop` yet; the code has had it since before 1.1.68.180, by the name `round as loop`
until 1.1.68.181. Its first tests: a map of a tensor beside an
element-wise statement over the same region, which must be one `Loop`; and a round that reads at
another place than the counter's, which must stay a round.
R17 is reasoned from 06 (the kind is on the type) and R7. R18 is reasoned from FR-COMP-034 points
4 to 6, FR-COMP-031 point 8 and R12, and from what the compiler before did, read from the code it
gave (2026-12-20). `form/stage8.ridgun` holds neither `known kind sites` nor `versions`, and
nothing of the two is run. Their first tests. R17: one function written for every element type,
called with a `Tensor[U8]` and with a `Tensor[Int]`, which must give two copies, each with its
kind on every tensor form, and one copy when called twice with one kind. R18: a round that calls
an operation of two variants, which must give one copy for each set with the variant opened in it
and one `Switch` before the round; and a call of the operation outside any loop, which must stay
a `Call`.
The copy for the form of a region (R16) and `wide turn` (R18) were added on 2026-12-20; neither
is in `form/stage8.ridgun` and nothing of them is run. Their first tests. The form: a map of the
library called with a region of two axes gone along and with one of one axis, which must give two
copies, each a `Loop` of that many indices, and `m_ij map f` beside `m_ij * 2`, which must be one
`Loop`. `wide turn`: a round over ten rows with a group that stays and a number that goes up with
the row, which must take rows 0 to 7 by its `by 4` variant and rows 8 and 9 by the one-row
variant (FR-COMP-034 AC-12); and a round in which a group goes round, which must stay at one row.
The width of the target where no variant says `by` (R18) and R19 were added on 2026-12-20 by the
design session; `bounded round` is not in `form/stage8.ridgun` and nothing of them is run by it.
Their first tests. The width: a round over ten rows whose operations say no `by`, which on a
target of four rows in flight must take rows 0 to 7 in two turns of four and rows 8 and 9 in one
turn of two, and on a target of eight one turn of eight and one of two, with the results of one
row a turn; a loop of seven rows, which must take a turn of four, one of two and one row; and a
round whose row keeps more groups alive than half the registers, which must take one row a turn. R19: a
round that counts `k` down and writes at `at`, which must have no test of a word and no check of a
place in its bounded copy; the same round given a tensor of fewer rows than the count, which must
stop at the row and with the line of today, the rows before it written; and the same round given a
start whose last value is no word, which must give the result of today.
