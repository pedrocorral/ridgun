---
id: TS-COMP-079
title: The items of a list at its last use are taken by the round that reads them
level: functional
covers: [FR-COMP-047]
status: automated
automated_in:
  - src/test/ridgun/test owning.ridgun
  - src/test/ridgun/test taking.ridgun
  - tests/cases/lists/texts_of_a_list_at_its_last_use_go_through_every_round.ridgun
  - tests/cases/lists/a_round_that_takes_the_records_of_a_list_leaves_none_behind.ridgun
  - tests/cases/lists/a_list_that_another_value_holds_is_not_given_up.ridgun
  - tests/cases/lists/a_list_let_go_lets_go_each_block_among_its_items.ridgun
  - tests/cases/lists/a_map_that_writes_where_it_reads_gives_what_one_that_does_not_gives.ridgun
  - tests/cases/runtime/small_blocks_that_wait_are_at_most_a_quarter.ridgun
  - tests/cases/perf/the_records_of_a_list_at_its_last_use_are_taken_by_each_round_over_it.ridgun
  - tests/cases/perf/the_records_of_a_list_read_again_are_only_read.ridgun
  - tests/cases/perf/a_million_records_at_their_last_use_are_mapped_in_the_memory_of_their_list.ridgun
  - tests/cases/parallel/a_million_records_at_their_last_use_are_mapped_on_threads_in_the_memory_of_their_list.ridgun
  - tests/runtime/run-range-rows.sh
  - tests/runtime/run-growth.sh
  - tests/runtime/run-instruction-counts.sh
  - tests/cases/lists/a_list_made_from_an_item_of_a_list_leaves_the_item_as_it_was.ridgun
  - tests/cases/lists/a_part_of_an_item_of_a_list_lent_is_changed_for_who_holds_the_list.ridgun
  - tests/cases/lists/an_item_of_a_list_another_holds_is_kept_past_it.ridgun
---
# TS-COMP-079 — The items of a list at its last use are taken by the round that reads them

A list held once, at its last use, gives each of its items to the round that reads it, with no count changed, and its memory serves the list the round makes (FR-COMP-047 points 2 and 3; 16 R21). Which rounds do it is read from what they do. No name of a function is asked.

## Steps / inputs
| Part | Input | What it checks |
|---|---|---|
| result | texts given to `map`, `filter`, `fold`, `||map`, `||filter`, a round by places, and one that takes the list apart | Each gives what it gave, and a list read again after its `map` says what it said. |
| result | lists of 1 to 40 numbers mapped at their last use, read after, without their first item, and by `||map` | The same sums, whether the values are written over the items read or in a block of their own. |
| memory | records in rounds of the program: every place, a way out, by twos, down, two lists in step, an item read twice | No block of the list is held once the round has ended, whoever let its items go. |
| memory | a million records given to `map` and to `||map`, on every target | The peak holds one list, not two. |
| errors | a list that a record, a list of lists, a way not taken or the whole it is a part of still holds | Every one of them reads what it read. |
| errors | that walk, of the truth value that goes with a range and of the block its values go into | A truth value made up where a range is given on, or offered; a value put before the item of its place is taken, or elsewhere; a list read after it was asked; a block asked of a list that was not asked whether it is whole: each is refused. |
| errors | the walk of a held range, given bodies no pass wrote | An item taken twice, not in its turn or not asked for; a way that leaves a range; ways that disagree; a part cut at a number not told to lie between: each is refused with its place. |
| result, neighbours | small programs read after stage 8: a round of the program, with its parameters in another order, going on in another function, `fold` and `map`; and one with a way out, by two, down, from the second item, to another number than the count, over two lists that may end apart, reading the item after its own, of truth values, and of a list read again | The first five take an item. The others take none. The verifiers of M say nothing of any. |
| neighbours | the walk, given a round over two lists in step with one end | Each list has its own items and its own truth value; an item of one left, or taken by the value of the other, is refused. |
| neighbours | the functions of a held range, values in and values out | Both answers of each: learn, take, store, cut, give on, meet. |
| context | the functions of the runtime behind the six facts a row says of a range, on threads and on wasm32 | Half way lies between its two numbers, past 63 bits too; what is offered runs once; it has ended when `finish` returns; a page is opened with every byte as it was, beside a thread that writes it; a new block has its places and lets nothing go when they are written; it is the list it is given as. And what is asked of a list before its items are given up, of lists held once, twice, by a part, and past their first place. |
| speed | n functions in a row, each giving its range on to the next | Every stage grows as the program. |
| speed | a record in lists at their last use, and one in a list read again, on both generators of x86-64 | The instructions of each are held to a line; the second takes what it took before the rule. |
| memory | a list let go by its last holder: 1 to 40 items, one of them a block, at each place; numbers, and a union of numbers, characters and texts | Each block is let go, wherever it lies among the groups of eight the walk asks at once. |

## Expected results (map to acceptance criteria)
- AC-14 → all rows.

## Not covered here
- Rounds that are right and whose items are still counted: one with a way out, one that goes by another step than 1, one that goes down, one whose list still has a part read after it. 16 R21 says why for each.
- The instructions on wasm32: the counts of the table are of x86-64.
