---
id: TS-VM-005
title: Memory a program no longer uses goes back to the system, and a program that holds a level amount asks it for nothing
level: functional
covers: [FR-VM-005]
status: automated
automated_in:
  - tests/cases/runtime/memory_of_large_blocks_goes_back_after_a_peak.ridgun
  - tests/cases/runtime/memory_of_small_records_goes_back_after_a_peak.ridgun
  - tests/cases/runtime/memory_freed_by_another_thread_goes_back.ridgun
  - tests/cases/runtime/a_level_use_of_memory_asks_the_system_for_nothing.ridgun
  - tests/cases/runtime/memory_given_back_and_taken_again_holds_what_is_written.ridgun
  - tests/cases/runtime/rounds_that_make_and_drop_everything_ask_the_system_for_nothing.ridgun
  - tests/cases/runtime/an_agent_with_work_within_its_grace_keeps_its_memory.ridgun
  - tests/cases/runtime/a_peak_goes_back_while_the_work_goes_on.ridgun
  - tests/cases/runtime/a_server_after_a_large_request_holds_what_its_small_ones_use.ridgun
  - tests/cases/runtime/small_requests_after_a_large_one_let_its_memory_go_back.ridgun
---
# TS-VM-005 — Memory no longer used goes back to the system

A case reads the resident memory of its own process (`/proc/self/statm`) before a peak, makes the peak,
drops it, waits for longer than the grace of 100 ms (or works on) and reads it again. The bound is the one
the requirement writes, not a number measured. What a program asks of the system is read as the pages it was given
(minor faults, `/proc/self/stat`).

| # | What is asked | Criterion | Case |
|---|---|---|---|
| 1 | A peak of large blocks goes back when the program has waited | AC-1 | `memory_of_large_blocks_goes_back_after_a_peak` |
| 2 | A peak of small records goes back, twice in one run: a run of blocks given back is whole again when it is taken | AC-2 | `memory_of_small_records_goes_back_after_a_peak` |
| 3 | Blocks an agent made on its own thread and its caller drops go back: dropped after the grace of the agent, and at once | AC-4 | `memory_freed_by_another_thread_goes_back` |
| 4 | A loop that makes and drops blocks of one level asks the system for no page after its first rounds | AC-5 | `a_level_use_of_memory_asks_the_system_for_nothing` |
| 5 | Memory given back and taken again holds what is written into it, and zeros where zeros are promised | point 6, AC-8 | `memory_given_back_and_taken_again_holds_what_is_written` |
| 6 | Rounds that make and drop everything ask for no page once level | AC-7, AC-10 | `rounds_that_make_and_drop_everything_ask_the_system_for_nothing` |
| 7 | An agent with a request every 50 ms asks for no page after the first; its memory goes back when the requests stop | AC-11 | `an_agent_with_work_within_its_grace_keeps_its_memory` |
| 8 | After a peak, work with no wait brings the memory down to what that work needs | AC-12 | `a_peak_goes_back_while_the_work_goes_on` |
| 9 | An agent that answered one large request and then a thousand small ones holds what the small ones use | AC-3 | `a_server_after_a_large_request_holds_what_its_small_ones_use` |
| 10 | An agent that answered one large request and then a small one every 50 ms, so that no wait reaches the grace, holds what the small ones use one second later, and asks for no page after that | AC-13 | `small_requests_after_a_large_one_let_its_memory_go_back` |

The rows on what the system holds run on x86-64; on WebAssembly nothing goes back (point 7), and rows 4 and 5 run
there. The time (AC-6, AC-10) is held by the group `tests/cases/perf`.

AC-3 and AC-11 do not pull apart. Memory goes back at the end of a period, and what goes back is what was not used
in it. In AC-11 every request needs the 100 MB again, so each period uses them and nothing goes back while the
requests go on. In AC-3 and AC-13 no small request uses the memory of the large one, so it goes back at the end of
the first period with none of it used: by the bytes asked when the work has no wait (AC-3), by the waits added up when
it has many short ones (AC-13).

What these cases do not say:
- `ask` may run the agent on the thread of the caller; then its memory is the caller's, and goes back when the caller
  works on or waits. Row 3 sends and receives, so that the agent has a thread of its own.
- Row 6 counts after twelve rounds, not two: the runs of small blocks take one MiB more in the first ten, as they did
  before the requirement.
