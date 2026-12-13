---
id: DESIGN-COMP-16
title: The optimizations of the catalog as general rules of the design
status: accepted
related: [ADR-0047, ADR-0048, FR-COMP-047, FR-COMP-002, FR-COMP-004, FR-COMP-010, FR-COMP-011, FR-COMP-031, FR-COMP-036, DESIGN-COMP-STONE, DESIGN-COMP-03, DESIGN-COMP-06, DESIGN-COMP-07, DESIGN-COMP-13, DESIGN-COMP-14]
read_when: Before writing any pass of stage 8, the ownership pass, the calling rule or the LLVM generator; before saying that a change keeps the speed and the memory of today.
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

**R6. `simplify`: identities of M, each true for every program.**
- A `Part k` of a value built in view is the atom it was built with. A `Switch` on such a value is
  its arm. An `Apply` of a closure built in view with all its arguments is a `Call`.
- A value built from all the parts of `x`, in order, by the constructor `x` is known to have on this
  path, is `x`. For a list: the first part put before the rest of the same list is that list.
- A list written before a list written before `xs` is one list written before `xs`.
- A `Let` whose variable nobody reads and whose right side cannot act is removed.

**R7. `specialise`: a function given a known function gets a copy for it.** A call that gives a
function known at the call (a declared function, or a closure built in view) to a parameter that the
callee only applies or hands on unchanged to itself (`same`, by `recursion shape` of M) becomes a
call of a copy of the callee made for that function. In the copy the parameter is the function, and
what the closure had captured are parameters. There is one copy for each pair (callee, function),
shared by every call. Only `same` parameters are copied for, so the copies are finite.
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

**R11. A built-in that reads a text in pieces is given the pieces.** A row may say `reads pieces`.
Given a concatenation that nothing else uses, `simplify` hands the pieces to the entry and the
concatenation is never built. What an entry remembers between calls (the first block of a hash) is
inside the entry.

## 2. Where stage 8 changes
```ridgun
fn :: optimise Program => Program
      optimise p       =  p -> open calls -> fuse loops -> reach -> own

fn :: open calls Program => Program
      open calls p       =  p until stable (x => x -> inline -> simplify -> specialise) by calls left

fn :: own function MFn Modes => MFn
      own function f   m     =  live after f -> (live => place counts f live m) -> take parts -> reuse -> cancel
```
`form/stage8.ridgun` holds these with `simplify` and `specialise`, over empty leaves, and builds.
| Leaf | Takes | Gives | Never |
|---|---|---|---|
| `known values`, `rebuilt values`, `unused values` | a function | the identities of R6, R11 | reads the name of a function; changes what the program gives |
| `known function sites` | the program, the recursion shape of each function | every call that gives a known function to a `same` parameter the callee only applies or hands on | copies |
| `copy for` | the program, such a call | the program with the copy for that pair, made once, and the call sent to it | makes a second copy for one pair |
| `calls left` | the program | the number of `Apply`s and of such calls | — |
| `take parts` | a function with its counts | `Unpack` by R4 | changes a value that has two owners |
| `mode step` (changed) | a function, the modes so far | as in 13, and the line of R2 | — |

## 3. Every entry of the catalog and its home
| Catalog | Is the result of | Home |
|---|---|---|
| OPT-001 leaf and tuple-return inlining | `inline` for any small function not in a cycle; the tuple is never built by R6 | 06 inline, R6 |
| OPT-002 self tail call; moves at the last use | R1; `own` step 4 (the last use is the move) | 03 M, 06 own |
| OPT-003 drops at the last use | `own` steps 3 and 4 | 06 own |
| OPT-004 a tensor allocated at once | each tensor form is one `Prim` or one entry | 06 |
| OPT-005 tensor reads and writes without allocation; a write seen by the caller | the form is a `Prim` with kind and rank from the type; R5 | 06, R5 |
| OPT-006 a hash of a concatenation | R11 | R11 |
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
- The catalog's last rule stays a rule of work: every run has a limit of memory and of time.

## 5. What is not shown yet
The rules are reasoned from the catalog, the requirement and the papers named; no leaf is written.
R7 is the largest: its bound (only `same` parameters) is the reason it ends, and the first test of
its leaf is a function that changes the function it hands on, which must get no copy.
