---
id: TS-COMP-076
title: Every stage grows as the program, whatever the program is long in
level: functional
covers: [FR-COMP-047]
status: automated
automated_in:
  - tests/runtime/run-growth.sh
  - tests/runtime/run-lowering-size.sh
  - src/test/ridgun/test common.ridgun
  - src/test/ridgun/test optimiser.ridgun
  - src/test/ridgun/test lowering.ridgun
---
# TS-COMP-076 — Every stage grows as the program, whatever the program is long in

## What is checked
One program is long in one thing: clauses, constructors, members of a union, levels of
unions, declarations of one function, fields, parameters, parts of a pattern, parameters of a round, loops, new tensors, reads, values let
go, function values, texts, real sums, guards, choices, choices each in the one before, lists joined, calls each in
the one before, texts of one length as values and as heads of clauses, changes of a mutable local, uses of a generic
function, types that hold one another, functions that apply a value given, rows of functions that each hand one on, functions each written with a guard, comments. Each is written at n, 2n and 4n, and every stage that has a dump reads it.

| Check | Where | What it asks |
|---|---|---|
| a stage grows as the program | run-growth.sh | the instructions of its own (its dump less that of the stage before it; the three writers of stage 10, by LLVM, by the encoder and for wasm32, each less stage 9) rise from 2n to 4n by less than 2.4 times what they rise from n to 2n (FR-COMP-047 points 11 to 13); a stage over the rule is asked again from 2n, and from 4n, and the line gives each size (FINDINGS E794) |
| one stage alone | run-growth.sh `--stage N` | only that stage is judged, each shape at its size: what the change of a pass runs before it is installed. A shape that asks little of the stage says so (FINDINGS E1014) |
| a stage under the floor | run-growth.sh | the line names it: what it costs at 4n is what any run does, and it is not judged |
| a program that does not build | run-growth.sh | the group fails and says why: a shape is always a program of the language |
| a list a program makes longer | run-growth.sh | the instructions of the run itself, a list held in a value made longer n times, at n, 2n and 4n: another field, or the count, of the old value asked after it grew; the count asked before a choice; a way of a choice each; in a pair; by a function that takes it; in a record in a record; by a fold in the fold that makes it (FR-COMP-047 points 2, 12 and 13; FINDINGS E768 to E771, E773) |
| a row of functions given functions | run-growth.sh | each function gives the next one lambda around what it was given (`wrapped`), one of two such (`givers`), or what it was given to four callers' values (`handers`): the run up to stage 8 with four times the copies takes under five times the instructions and under five times the peak of memory (FR-COMP-047 AC-8; FINDINGS E772) |
| how many rounds stage 8 takes | run-growth.sh | the same three rows, a row given one function that each has from a pair another gives back (`handed`), and a row of cycles of three functions, each gone only when the one before is known (`cycles`), a row of functions that lead to cycles that stay (`leads`), one function that names n functions of its cycle (`hub`), and a cycle of n that comes apart one function at a time (`peels`): `ridgunc steps` says no more rounds at four times the size than at the size (FR-COMP-047 points 11 to 13) |
| what a round of stage 8 walks | `test optimiser` e295 to e307 | the functions that wait and no other; a function written for any value is lost with its last caller and makes no copy; only a whole one is opened; one the roots do not reach is not walked and not kept; a slot gained has the functions that name it asked again |
| functions of one code | the shape `twins` | a library of n functions of one code, each a root, since a library has no `main`: what is kept of each name is searched and not walked (FINDINGS E803) |
| what our code costs to who reads it | run-lowering-size.sh, one value added n times | the instructions of `opt` on the code written for LLVM, by the same rule: a sum asks its own mark, so no value stands in a condition for each sum (FINDINGS E804) |
| the parts of a graph that reach one another | run-common.sh, cycles of n nodes; `test common` | the walk ends with the components whatever the graph, and gives no other answer (FINDINGS E803) |
| a value read many times in one line on elements | `test lowering` e186, e187; the shape `reads` | what is given in the place of each operand of a loop is one row for each value, and each operand gets its own (FINDINGS E796) |
| a list in a record is changed where it lies | `test optimiser` e308, e309; run-cases-as-dependency.sh, the four cases of `lists` named after `grows where it lies` | stage 8 lends no list that grows: a truth of the record read after a choice, a function that is given the record and makes its list longer, a group of a table in a record past a choice, code two ways lead to (FR-COMP-047 points 2, 3 and 7; FINDINGS E788, E790, E791, E793) |
| a value copied where it is changed, and not read again | `test optimiser` e310 to e320; `lists/a_list_of_a_record_grows_where_it_lies_when_a_number_of_a_record_in_it_is_read_after`; run-optimise.sh, the copies of the compiler | the one rule of the forms above, read over the code stage 8 gives (`ridgunc dump --stage copies`): a second holder at the change is said unless the value, its part or its record is read after; none in the four cases; in the compiler no more than the line of the group (FINDINGS E800) |
| what is read after a list grew | `test optimiser` e294 | a list grown in a way of a function opened there, or in a record in a record, is given back by none of its reads |
| what a statement carries past its end | `test settled` e22, e23 | a parameter only a repeat names is still carried from round to round; of 50 choices each in the one before, only the slot read after them crosses their ends |
| where the handles of ranges go | run-growth.sh, `offers` | n functions that each have a `\|\|map`: every stage as the program, and with four times the row under five times the instructions and the peak of memory: the calls that hand a handle on are read once for the program (16 R15) |
| types met by one constraint | the shape `tuples`; `test types and checks` e164 to e172, e193, e194 | a list written with n tuples: the constraint each of its unknowns wakes is known by its number (FINDINGS E940) |
| a value compared with itself | run-growth.sh, `any`, `handed` and `known`; `test optimiser`, `reals of variables` | a list of n pairs compared with itself n times in a function of any type costs what it costs at the known type: the comparison ends at the block both share (FINDINGS E940) |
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
- The peak of memory but for the rows of functions: the groups of each stage measure it.
- What `llc` and `ld` cost, and `opt` but for one shape.
