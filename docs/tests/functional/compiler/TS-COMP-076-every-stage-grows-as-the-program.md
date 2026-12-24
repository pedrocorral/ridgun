---
id: TS-COMP-076
title: Every stage grows as the program, whatever the program is long in
level: functional
covers: [FR-COMP-047]
status: automated
automated_in:
  - tests/runtime/run-growth.sh
  - src/test/ridgun/test common.ridgun
  - src/test/ridgun/test optimiser.ridgun
---
# TS-COMP-076 — Every stage grows as the program, whatever the program is long in

## What is checked
One program is long in one thing: clauses, constructors, members of a union, levels of
unions, declarations of one function, fields, parameters, parts of a pattern, parameters of a round, loops, new tensors, reads, values let
go, function values, texts, real sums, guards, choices, choices each in the one before, lists joined, calls each in
the one before, texts of one length as values and as heads of clauses, changes of a mutable local, uses of a generic
function, types that hold one another, comments. Each is written at n, 2n and 4n, and every stage that has a dump reads it.

| Check | Where | What it asks |
|---|---|---|
| a stage grows as the program | run-growth.sh | the instructions of its own (its dump less that of the stage before it; the three writers of stage 10, by LLVM, by the encoder and for wasm32, each less stage 9) rise from 2n to 4n by less than 2.4 times what they rise from n to 2n (FR-COMP-047 points 11 to 13) |
| a stage under the floor | run-growth.sh | the line names it: what it costs at 4n is what any run does, and it is not judged |
| a program that does not build | run-growth.sh | the group fails and says why: a shape is always a program of the language |
| a list a program makes longer | run-growth.sh | the instructions of the run itself, a list held in a value made longer n times, at n, 2n and 4n: another field, or the count, of the old value asked after it grew; the count asked before a choice; a way of a choice each; in a pair (FR-COMP-047 points 2, 12 and 13; FINDINGS E768 to E770) |
| what a statement carries past its end | `test settled` e22, e23 | a parameter only a repeat names is still carried from round to round; of 50 choices each in the one before, only the slot read after them crosses their ends |
| the first item of each thing told of a list | `test common` e92 to e94 | `once by` keeps the order, tells apart two things found by one number, and takes a search for each item |

## Why beside the growth of each stage
run-types.sh, run-lowering.sh, run-optimise.sh and run-lir.sh ask one stage of the shapes somebody thought of. The
faults E710, E712, E715, E724, E725 and E743 were each in a shape nobody had asked of that stage. Here a shape is one line, and every
stage is asked of it.

## Why the run of a program too
E768 and E770 were lists copied at each step by programs whose every stage grew well: only the run says it, and a
bound in milliseconds holds one size on one machine.

## Not covered
- The forms of the run on wasm32 and the pure x86-64 target: what copies is decided at stage 8, one for all.
- The peak of memory: the groups of each stage measure it.
- What `opt`, `llc` and `ld` cost.
