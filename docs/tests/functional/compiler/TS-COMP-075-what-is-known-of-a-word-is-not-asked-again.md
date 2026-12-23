---
id: TS-COMP-075
title: What is known of a word is not asked again
level: functional
covers: [FR-COMP-002, FR-COMP-047]
status: automated
automated_in:
  - src/test/ridgun/test settled.ridgun
  - src/test/ridgun/test laid words.ridgun
  - src/test/ridgun/test encoder.ridgun
  - tests/runtime/run-instruction-counts.sh
---
# TS-COMP-075 — What is known of a word is not asked again

## What is checked
Statements of L go in and statements of L come out (`words settled`, back/lir/settled).

| Check | Where | What it asks |
|---|---|---|
| a truth made a value | `test settled` e1, e2 | compared with True it is the comparison itself, with False the opposite one |
| a tag put on and taken off | `test settled` e3, e4 | the number, when it surely has the room; a word read from memory is shifted there and back |
| a question already answered | `test settled` e5, e10, e11 | a divisor written is not asked, nor a place below the size by its bits; the rest of a number that may be below 0 is asked |
| what is not known | `test settled` e6, e9, e13 | what a repeat sets, a value whose slot was set again, a slot two arms set |
| an address | `test settled` e7 | a word at an address made of another and an index is read at the two |
| what a repeat does not change | `test settled` e8, e14 to e16 | an operation on it is done before the repeat, and before each one around that does not change it either; a division stays |
| a word that may change | `test laid words`, `quiet repeat checked` | it is read once where no round writes, also when a path that stops the program calls the runtime; in each round where one writes; after the test that tells it is there |
| a division by a power of two | `test settled` e17, `test encoder` e18, `numbers/a_division_by_a_power_of_two_is_cut_toward_zero_at_every_edge` | a shift and a mask of a number not below 0; shifts cut toward zero of any other; no division of the machine |
| what nothing needs | `test settled` e12 | its slot is not set; a call is made |
| the cost of a turn | run-instruction-counts.sh | FR-COMP-002 AC-6: a character read and compared takes at most 20 instructions on every target |

The results of programs are asked by every case of tests/cases built for `x86_64-elf`; two are written for this
pass: `numbers/what_a_round_works_out_again_from_what_it_does_not_change_is_one_number` and
`mutfields/a_part_written_in_a_round_is_read_again_and_one_nobody_writes_once`.

## Not covered
- The other targets: their tools do the same work on the code they are given, and the pass is not run for them.
