---
id: DESIGN-COMP-16
title: The optimizations of the catalog as general rules of the design
status: accepted
related: [ADR-0047, ADR-0048, FR-COMP-047, FR-COMP-001, FR-COMP-002, FR-COMP-004, FR-COMP-010, FR-COMP-011, FR-COMP-031, FR-COMP-036, DESIGN-COMP-STONE, DESIGN-COMP-03, DESIGN-COMP-06, DESIGN-COMP-07, DESIGN-COMP-13, DESIGN-COMP-14]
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

**R2. A parameter is owned when a tail call gives it a variable the caller owns.** If it were
borrowed, the caller would have to free the variable after the call, and R1 forbids that. This is
one more line in the rule of the modes (06, `own` step 2; "Counting Immutable Beans" has the same
line). It replaces the list of functions that never borrow.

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

**R7. `specialise`: a function given a known function gets a copy for it.** A call that gives a
function known at the call (a declared function, or a closure built in view) to a parameter that the
callee only applies or hands on unchanged to itself (`same`, by `recursion shape` of M) becomes a
call of a copy of the callee made for that function. In the copy the parameter is the function, and
what the closure had captured are parameters. There is one copy for each pair (callee, function),
shared by every call. Only `same` parameters are copied for, so the copies are finite.
A closure that the callee builds, and that hands the parameter back to the callee unchanged, counts
as the callee. So a function that calls itself from a lambda is this rule too; the pieces of
parallel work (R15) are the first such.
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
row of the runtime entries carries `fresh` when the entry gives memory nobody else holds. The LLVM
generator writes `!invariant.load` and `noalias` from those two facts and from nothing else.

**R10. The order of the indices of a loop.** In an `MLoop` with more than one index, the innermost is
the index that the most reads step by one. The operation of a loop is chosen outside it: the body
holds no choice of operation (06, the table of `ScalarOp`).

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

**R13. One owner is known at build time where it can be.** `Reuse`, `Unpack` and `Renew` (below)
carry `Owner = Sole | Asked`. `Asked` tests the count at run time. `Sole` is the write in place with
no test. After `own function`, `known owners` marks `Sole` each one whose variable has one owner on
every path: it was made there (a `Make`, a `Fresh` loop, a `Reuse`, a `Renew`, a call whose result
is fresh), or it is a sole parameter, and no `Inc` of it lies between. Two tables say the rest. Each
is a fixed point over the components of the call graph that only loses rows (01 A4):
- *fresh results*, callees first: the result of a function is fresh when every `Ret` gives a
  variable made in its body with one owner.
- *sole parameters*, callers first: an owned parameter is sole when every call gives it a variable
  with one owner, at its last use. A function reached through a closure, and an exported one, have
  none.

`Apart x y`, with `x` sole and `y` another variable, is true: a `Switch` on it is its arm (R6). The
verifier of M checks every `Sole` against these sentences. This is law V: the program does not ask
at run time what the build knew. A fresh result is also said to LLVM (R9).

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

**R15. Parallel pieces are offered, never guessed.** `||` lines, `||map` and `||filter` are one
thing: the pieces `lo` to `hi` of a range, each done once, each result in the place of its index.
The lines of a group are the pieces of a range of their number; the elements of a list are the
pieces of `||map`. The rule is Ridgun of the runtime library (as the protocol of agents is, 06):
```ridgun
fn :: pieces Int Int (Int => ()) => ()
      pieces lo  hi  piece       =
        | hi - lo < 1                      => ()
        | hi - lo > 1 and nothing on offer => halves lo ((lo + hi) / 2) hi piece
        | otherwise                        =>
          piece lo
          pieces (lo + 1) hi piece

fn :: halves Int Int Int (Int => ()) => ()
      halves lo  mid hi  piece       =
        offer (=> pieces mid hi piece) -> upper
        pieces lo mid piece
        finish upper
```
It rests on three entries of the runtime, and on nothing else:
| Entry | Takes | Gives | Never |
|---|---|---|---|
| `offer` | a function of no parameters | its handle; the function now lies where a free worker can take it. It wakes one worker, and only when one sleeps | runs it; waits |
| `finish` | a handle | when no worker took the function: runs it here. Else: does other offered work until the worker that took it is done | sleeps while work is on offer |
| `nothing on offer` | — | whether this worker has no function on offer: one word of the worker, read inline | asks another worker |

Before each piece, a worker that has two or more left and nothing on offer offers the upper half and
keeps the lower. So **a worker with more than one piece left always has work on offer**, and a free
worker takes it without waiting for anyone. The method is lazy binary splitting (Tzannes and others,
2010) over the deque of Chase and Lev (2005); the bound on the time is that of work stealing
(Blumofe and Leiserson, 1999). What follows:
- *Pieces that cost.* `n` pieces on `n` free workers: every offer is taken at once. The time is
  that of one piece and of at most ⌈log2 n⌉ hand-overs, for every `n` from 2 up.
- *Pieces that cost little.* A piece pays one word read. A range that nobody helps with makes at
  most ⌈log2 n⌉ offers in all, each one closure. With R7 the piece is called directly in a copy of
  `pieces`, as in `map`.
- *Results.* Each piece writes its own place in one block made for the range (an entry makes the
  block, one writes a place, one gives it as the list or the tuple). The order is that of the
  indexes: the order of the sequential form.
- *Memory.* The block of the results, which the sequential form needs too; and for each worker its
  stack and its offers. It grows with the workers, not with the pieces.
- *Workers.* One for each processor the process may use. A worker is started when work is first
  offered and no started worker is free. A program that offers nothing starts none.

No function decides, at build time or at run time, whether a group or a list is "worth a thread":
there is no length and no guess (law IV; today a list under a certain length runs on one worker).
`offer` is the row of the registry that hands a function to a thread (03 §2): the check of safety
between threads reads that flag (12).

**R16. A counted round on one place of tensors is a `Loop`.** `Each` is not the only way to write
work on every element. A function that calls itself can do it too, one place each round, and the
maps of a tensor are written so in the runtime library (R7). Such a function is the `MLoop` of 06,
whoever wrote it. `round as loop` reads `recursion shape` and the body, never a name. A function is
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
  an `Each` over the same region has, and the two join.
- *Reads and body.* The tensors read and the scalar steps, as lists of any length.
- *Out.* `Fresh` when the tensor written was made for the walk and nothing read it before the
  first round; else the tensor itself: `Renew` when it has one owner (R13), else `Into`, by the
  rule of writing in place (06; R5).

The function is then a function of one `Loop` and calls nothing: `inline` opens it where it is
called, and joining (06) puts its `Loop` with those beside it. So a map of a tensor by a function
of scalar steps, and an element-wise statement after it, are one pass over the memory with no
tensor between them. The same walk written by a user is that pass too.

What is not this rule, and stays a round (R12: one jump each round, no call):
- a round that calls a function that was not opened, makes a value, reads at another place than
  the counter's, or has a step the table does not have;
- a round that hands on a value computed from the elements (a fold). Whether a fold of a tensor is
  a `Loop` is not decided;
- the pieces of parallel work (R15): each piece is a call of `piece`.

Why this rule and not another. Decided on 2026-12-19 (FINDINGS E472).
- With no rule, the maps of a tensor in the library are plain rounds: no call for each element
  (FR-COMP-047 point 14 holds), but a map beside an element-wise statement is two passes and a
  tensor between them. The compiler before made one pass of it, so §4 would not hold.
- A form of M for the maps of a tensor, read by a pass of stage 8, gives the one pass, but then a
  stage knows the maps of a tensor (against R7), and a walk a user writes gets nothing (law 4).

**What a round pays is a value: `round costs`.** An operation of M, beside `recursion shape`. For
each function that calls itself, in the M that `optimise` gives, it gives the list of what a round
pays beyond its own work, each with its node:
`RoundCost = NotLast | Calls Sym | Applies | Reserves MVar | Asks MVar` — the self call is not the
last act; a call of a function that was not opened; an `Apply` of a function not known; a block
reserved (a `Make` or a `Fresh` loop that took no block); an owner asked at run time. An empty list
is "one loop". The driver prints it for `ridgunc steps`, with what to change for each; no stage
prints. So every function that calls itself has a line, and the reason given is one the program
has (FR-COMP-047 point 14).

## 2. Where stage 8 changes
```ridgun
fn :: optimise Program => Program
      optimise p       =  p -> open calls -> fuse loops -> reach -> own

fn :: open calls Program => Program
      open calls p       =  p until stable (x => x -> inline -> simplify -> specialise -> rounds as loops) by calls left

fn :: own function MFn Modes => MFn
      own function f   m     =  live after f -> (live => place counts f live m) -> take parts -> reuse -> cancel

fn :: fuse function MFn => [MFn]
      fuse function f   =  f -> join loops -> guard in place -> (g => entry and round g (recursion shape g))

fn :: own Program => Program
      own p       =  modes p -> (m => functions p each (f => own function f m)) -> Program -> known owners

fn :: known owners Program => Program
      known owners p       =  owners p -> (o => functions p each (f => unasked f o)) -> Program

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
| `copy for` | the program, such a call | the program with the copy for that pair, made once, and the call sent to it | makes a second copy for one pair |
| `calls left` | the program | the number of `Apply`s and of such calls | — |
| `take parts` | a function with its counts | `Unpack` by R4 | changes a value that has two owners |
| `mode step` (changed) | a function, the modes so far | as in 13, and the line of R2 | — |
| `round as loop` (R16; `rounds as loops` is each function through it) | a function, its recursion shape | the function; or, when it is a counted round on one place of tensors, the function whose body is that `Loop` and its result | reads the name of a function; makes a `Loop` of a round that calls, makes a value, reads at another place or hands on a value computed from the elements |
| `entry and round` (in place of `as repeat`) | a function, its recursion shape | the function; or, when every self call is last and the shape shows a gain, its entry and its round by R12 | reads a way of writing; needs a count |
| `reuse` (changed) | a function | as in 13, and a `Fresh` loop before the `Dec` of a tensor it reads only where it writes, as `Renew` (R13) | takes a tensor the loop reads at other places |
| `fresh step`, `sole step` | a function, the two tables so far | the tables without the result that is not fresh, and without the parameters of the functions it calls that it gives a variable not known to have one owner | adds a row |
| `unasked` | a function, the two tables | each `Reuse`, `Unpack` and `Renew` of a variable with one owner on every path marked `Sole`; `Apart` of such a variable and another as true | marks one that an `Inc` precedes |
| `costs of a round` | a function that calls itself, after `optimise` | its `RoundCost`s, each with its node | prints; changes the function |
| `read once` (stage 9) | a function of L | each `Fixed` load in a `Repeat`, from a `Ptr` slot the `Repeat` does not set, before the `Repeat` (R14) | moves a load whose slot is set inside |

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
| OPT-012 vector loops; matrix product in cache order | `MLoop` with the table of `ScalarOp`; R10 | 06 loops, R10 |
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

## 4. How it is known to hold
- The acceptance tests of FR-COMP-011 and the cases under `tests/cases/perf/` are the tests of the
  pass named in §3. A pass is not done while one of them is slower or larger than today.
- The comparison run of the migration (08) compares time and peak memory, not only results, for each
  of those cases and for the compiler building itself.
- Each rule has a case at two sizes that bounds the ratio of the times and the peak memory, on
  every back end, in the gate (FR-COMP-047 points 12 and 13). One time at one size does not show a
  cost that grows with the square of the input.
- The compiler is under the same rule: each stage grows by at most `n log n` in its input (the
  `Cost` section of each of 04 to 07), and the self-build is not slower or larger (FR-COMP-047
  point 11).
- FR-COMP-047 AC-11 to AC-13 are the tests of R12 to R15 and of R5: six ways of writing one round,
  parallel pieces that cost and that do not, a write with one, two and three indexes.
- The catalog's last rule stays a rule of work: every run has a limit of memory and of time.

## 5. What is not shown yet
The rules are reasoned from the catalog, the requirement and the papers named; no leaf is written.
R7 is the largest: its bound (only `same` parameters) is the reason it ends, and the first test of
its leaf is a function that changes the function it hands on, which must get no copy.
R12 to R15 are reasoned from FR-COMP-047 points 14 to 16 and from the papers named. Their joining
builds (`form/`), and `pieces` over stand-ins of its three entries does each piece once, in order.
Nothing else of them is run: the bounds of R15 are those of the papers, and the runtime of today
has none of the three entries. The first test of `unasked` is a variable with an `Inc` on one path
only, which must stay `Asked`; of `entry and round`, a function whose stop reads the state.
R16 is reasoned from 06 (loops, `recursion shape`) and R7. `form/stage8.ridgun` does not hold
`round as loop` yet, and nothing of R16 is run. Its first tests: a map of a tensor beside an
element-wise statement over the same region, which must be one `Loop`; and a round that reads at
another place than the counter's, which must stay a round.
