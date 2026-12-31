---
id: TS-COMP-009
title: Agents shared by several threads give each asker its own reply, do not block each other, wait with a timeout, and free what they make
level: functional
covers: [FR-COMP-009]
status: automated
automated_in:
  - tests/cases/agents/messages_from_several_threads_cost_the_same_each_at_two_sizes.ridgun
  - tests/cases/agents/parallel_lines_that_compute_in_the_step_of_an_agent_run_on_free_processors.ridgun
  - tests/cases/agents/two_agents_stuck_while_a_third_ends_last_stop_the_program.ridgun
  - tests/cases/adts/two_reals_of_one_value_are_one_pattern.ridgun
  - tests/cases/agents/a_recursive_step_asked_in_a_loop_starts_one_thread_and_stays_small.ridgun
  - tests/cases/runtime/a_program_that_allocates_little_keeps_little_resident.ridgun
  - src/test/ridgun/test core language.ridgun
  - tests/cases/agents/a_text_kept_as_the_state_of_an_agent_is_replaced_without_growth.ridgun
  - tests/cases/agents/agent_of_a_function_of_four_parameters.ridgun
  - tests/cases/agents/agent_replies_mixed_send_receive.ridgun
  - tests/cases/agents/agent_replies_with_ask.ridgun
  - tests/cases/agents/answers_reach_the_asker_with_send_and_ask_mixed.ridgun
  - tests/cases/agents/hang_agents_sys_poll.ridgun
  - tests/cases/agents/large_texts_answered_by_an_agent_are_given_again.ridgun
  - tests/cases/agents/heavy_function_through_a_long_chain_of_callers.ridgun
  - tests/cases/agents/no_leak_50k_messages.ridgun
  - tests/cases/agents/receive_from_timeout_gives_ok_or_err_timeout.ridgun
  - tests/cases/agents/rg108_send_same_string_twice.ridgun
  - tests/cases/agents/send_in_one_guard_branch_use_in_another.ridgun
  - tests/cases/agents/stateful_and_ask.ridgun
  - tests/cases/agents/stateful_state_shaped_like_a_pair.ridgun
  - tests/cases/agents/stateless_fifo.ridgun
  - tests/cases/agents/texts_grown_by_an_agent_and_freed_by_the_caller_are_given_again.ridgun
  - tests/cases/agents/step_from_lambda_or_function_value.ridgun
  - tests/cases/agents/try_receive_and_stop.ridgun
  - tests/cases/agents/try_receive_no_busy_wait.ridgun
  - tests/cases/agents/try_receive_record.ridgun
  - tests/cases/agents/a_mutable_name_used_after_chan_send_builds.ridgun
  - tests/cases/agents/a_mutable_name_used_after_a_piped_send_builds.ridgun
  - tests/cases/agents/a_mutable_name_sent_in_a_guard_branch_builds.ridgun
  - tests/cases/agents/values_made_by_agents_are_freed_by_the_caller.ridgun
  - tests/cases/parallel/four_agents_with_the_same_work_take_the_same_time.ridgun
  - tests/cases/perf/large_texts_made_and_dropped_on_one_thread_reuse_their_blocks.ridgun
  - tests/cases/perf/parallel_agents_not_slower.ridgun
  - tests/cases/removed/global_declaration_fails.ridgun
  - tests/cases/removed/spawn_fails.ridgun
  - tests/runtime/run-threads.sh
  - tests/cases/agents/a_message_of_a_declared_type_made_elsewhere_reaches_the_agent.ridgun
  - tests/cases/agents/the_state_of_an_agent_is_read_after_the_job_of_its_last_message.ridgun
  - tests/cases/agents/agent_flush_waits_for_the_job_of_a_stateful_agent.ridgun
  - tests/cases/agents/the_first_state_of_an_agent_has_the_type_its_step_keeps.ridgun
  - tests/cases/agents/a_message_to_a_stateful_agent_has_the_type_its_step_takes.ridgun
  - tests/cases/agents/the_state_an_agent_gives_has_the_type_of_its_state.ridgun
  - tests/cases/agents/agent_state_needs_a_type_that_says_what_the_agent_keeps.ridgun
  - tests/cases/agents/agent_state_gives_what_the_agent_keeps.ridgun
  - tests/cases/agents/an_agent_made_by_a_generic_function_reads_its_step_by_its_form.ridgun
  - tests/cases/agents/a_step_that_gives_neither_its_state_nor_a_pair_does_not_build.ridgun
  - tests/cases/agents/a_step_of_a_variable_state_type_has_its_form_from_its_own_type.ridgun
---
# TS-COMP-009 — Agents under load: replies, timeouts and memory

## Preconditions / fixtures
- The compiler `bin/ridgunc` is built (or `RIDGUNC` names another build).
- The LLVM tools (`opt`, `llc`) and `ld` are installed. The runner builds each case for LLVM and for the pure x86-64 encoder (`--target x86_64-elf`).
- A machine with more than one core: the cases start up to 8 client agents at once.
- Run the group: `sh tests/run-groups.sh agents`. Do not run it under `nice`: five cases have a time limit.
- Run the same cases for WebAssembly: `FLAGS=--wasm sh tests/run-groups.sh agents`. The runner does not run `values_made_by_agents_are_freed_by_the_caller.ridgun` there: it carries `-- needs-threads`, and a WebAssembly program has one thread.
- The time limits (`max-ms`) are checked on LLVM only. The memory limit (`max-rss-mb`) is checked on both native builds.

## Steps / inputs
| Test file | What it checks |
|---|---|
| `tests/cases/agents/agent_replies_mixed_send_receive.ridgun` | 8 client agents at once use one agent with a state; each sends and takes its reply from the place its send gave, and the places of the clients are kept in a list: 0 wrong answers, within 10 s. |
| `tests/cases/agents/agent_replies_with_ask.ridgun` | The same with `ask`: 0 wrong answers, within 10 s. |
| `tests/cases/agents/answers_reach_the_asker_with_send_and_ask_mixed.ridgun` | The main thread sends 300 messages and takes each reply from the place of its message with `try receive from`, while 8 client agents `ask` the same agent with a state: 0 wrong answers for the clients and for the main thread, and 300 answers for the main thread, within 20 s. |
| `tests/cases/agents/hang_agents_sys_poll.ridgun` | 8 agents at once each start an inner agent that calls `sys poll`. All end with the right values within 5 s: no deadlock. |
| `tests/cases/agents/receive_from_timeout_gives_ok_or_err_timeout.ridgun` | AC-14: `receive from timeout` gives `Err Timeout` once the time has passed and no sooner, from the place of a reply that waits behind its step, and `Ok` of a reply that is there, at once, as often as it is asked, also with a limit of 0. |
| `tests/cases/agents/a_reply_that_comes_after_its_limit_is_taken_later_from_its_place.ridgun` | AC-14: a step of 200 ms and a limit of 50: `Err Timeout` between 50 and 100 ms; the reply is taken later from its place; a place let go after `Err Timeout` leaves no block. |
| `tests/cases/agents/no_new_channel.ridgun`, `no_new_bounded_channel.ridgun`, `no_send_through_a_channel.ridgun`, `no_type_channel_in_a_signature.ridgun`, `no_receive_from_timeout_of_a_value_that_is_no_reply.ridgun` | AC-15: each of the four forms stops the build with the form that is written with an agent; a value that is no place of a reply is refused. |
| `tests/cases/agents/rg108_send_same_string_twice.ridgun` | An immutable `String` parameter is sent to two agents in the same function, and the build passes (register item RG-108). |
| `tests/cases/agents/values_made_by_agents_are_freed_by_the_caller.ridgun` | Four agents answer 150 questions each with a list of 400 texts. The caller adds the lengths and drops the lists. The sum is right and the program stays inside 200 MB and 20 s. |
| `tests/cases/agents/large_texts_answered_by_an_agent_are_given_again.ridgun` | An agent answers 40 000 questions with a new text of 5 000 to 10 994 bytes (large blocks of 8 and 16 KiB); the caller keeps nothing. The sum is right and the program stays inside 60 MB (1.0.100: 403 MB). |
| `tests/cases/agents/texts_grown_by_an_agent_and_freed_by_the_caller_are_given_again.ridgun` | An agent answers 40 000 questions with a text of 1 100 to 3 800 bytes built by doubling and joining, as `str repeat` of the library does (small blocks of 2 and 3 KiB and large blocks of 8 KiB). The sum is right and the program stays inside 60 MB (1.0.100: 106 MB). |
| `tests/cases/agents/a_text_kept_as_the_state_of_an_agent_is_replaced_without_growth.ridgun` | An agent replaces its state, a text of 70 to 12 004 bytes, at each of 40 000 messages and answers the length of the text it held. The sum is right and the program stays inside 60 MB (1.0.100: 274 MB). |
| `tests/cases/agents/the_state_of_an_agent_is_read_after_the_job_of_its_last_message.ridgun` | A stateful agent whose step is heavy runs each message as a job; `agent state` waits for the job of the last message and gives the state after it (`[1, 2, 3]`, then `[1, 2, 3, 4]` after an ask), and the ask after it is given the reply of its own message (4). Up to 1.1.64 it gave the state from before the job (FINDINGS A178). Aspects: result, neighbours (`ask` after `agent state`). |
| `tests/cases/agents/agent_flush_waits_for_the_job_of_a_stateful_agent.ridgun` | `agent flush` on a stateful agent whose step is heavy waits for the job of the last message: what the step prints comes before the line after the flush, every time; a second flush with nothing to wait for gives at once (FINDINGS A178). Aspects: result, neighbours (a second flush, then `agent state`). |
| `tests/cases/agents/the_first_state_of_an_agent_has_the_type_its_step_keeps.ridgun` | `agent keep "x"`, where `keep` keeps a list of numbers, stops the build at the agent: "agent initial state has type String, expected [Int]". Aspects: errors, neighbours. |
| `tests/cases/agents/a_message_to_a_stateful_agent_has_the_type_its_step_takes.ridgun` | `send "one" to ag`, where the step of `ag` takes a number after its state, stops the build at the send: "agent message has type String, expected Int". Aspects: errors, neighbours. |
| `tests/cases/agents/the_state_an_agent_gives_has_the_type_of_its_state.ridgun` | `s + 1` on the state of an agent that keeps a list stops the build; up to 1.1.65 it built and printed `()` (FINDINGS A179). Aspects: errors, neighbours. |
| `tests/cases/agents/agent_state_needs_a_type_that_says_what_the_agent_keeps.ridgun` | `agent state` of a parameter of type `Agent Int Int` stops the build: the type does not say what the agent keeps. Aspects: errors, neighbours. |
| `tests/cases/agents/agent_state_gives_what_the_agent_keeps.ridgun` | `agent state` gives a list for a step that keeps a list, the same through `(Agent Int Int [Int])`, and `()` for an agent without a state; the replies keep their type. Aspects: result, neighbours, context. |
| `tests/cases/agents/an_agent_made_by_a_generic_function_reads_its_step_by_its_form.ridgun` | A generic `started f s = agent f s` given `bump`, a step over a pair state that gives (new state, reply): the replies are 10 and 12, the state (4, 8) then (5, 9) (1.1.66 gave `((4, 8), 10)` then `(((), 11), ())`, FINDINGS B31). Aspects: result, context. |
| `tests/cases/agents/a_step_that_gives_neither_its_state_nor_a_pair_does_not_build.ridgun` | A step `[Int] Int => Int` does not build, and the error says what the agent keeps and what the step gives (1.1.66 built it and kept an Int as the state). Aspects: errors. |
| `tests/cases/agents/a_step_of_a_variable_state_type_has_its_form_from_its_own_type.ridgun` | `S Int => S` gives its state and `S Int => S Int` gives (state, reply), over a list state and a text state. Aspects: result, context. |
| `tests/cases/agents/a_late_reply_is_never_given_to_another_question.ridgun` | 3 000 times a message is sent, its reply is looked for once and its place let go, and another question is asked: 0 replies of another question; then a message of 50 ms is given up and `ask 1` gives 1. Aspects: result, neighbours. |
| `tests/cases/agents/two_lines_of_parallel_work_that_send_to_one_agent_take_their_own_replies.ridgun` | Two `\|\|` lines each send 1 000 different messages to one agent and take each reply from its place: 0 wrong. Aspects: result, context. |
| `tests/cases/agents/a_million_sends_whose_replies_nobody_takes_keep_no_memory.ridgun` | A million `send` lines of their own leave no block alive and stay inside 200 MB. Aspects: memory, speed. |
| `tests/cases/agents/a_place_let_go_before_its_reply_keeps_no_memory.ridgun` | Places let go while their step runs, and one nobody read: the steps end (the state counts them) and no block stays. Aspects: memory, neighbours. |
| `tests/cases/agents/a_reply_taken_twice_gives_the_same_value_twice.ridgun` | `receive from r` twice and `try receive from r` after give the same number, real, text and list; a tensor taken and written leaves the one in the place as it came. Aspects: result, neighbours, targets. |
| `tests/cases/agents/a_question_and_a_send_whose_reply_is_taken_give_the_same.ridgun` | `ask m to ag`, `ask ag m` and `receive from (send m to ag)` give the same for every form of step and for replies of eight types. Aspects: result, context, targets. |
| `tests/cases/agents/a_place_is_kept_in_data_given_to_functions_and_sent_to_agents.ridgun` | A place in a list, a record and a variable that changes, given to a function of any type, and sent to two agents that wait at it with the main thread. Aspects: context, result, neighbours. |
| `tests/cases/agents/a_send_of_its_own_needs_no_mark_in_strict_mode.ridgun` | A `send` whose value is not used, in each place a program can write it, builds in strict mode. Aspects: context, result. |
| `tests/cases/agents/a_reply_is_not_received_from_its_agent.ridgun`, `a_reply_is_not_looked_for_in_its_agent.ridgun` | `receive from ag` and `try receive from ag` do not build, and the message shows the three forms. Aspects: errors, context, neighbours. |
| `tests/cases/agents/a_sink_agent_gives_no_place_and_no_reply.ridgun` | A `send` to a sink gives `()`, and `receive from` it does not build. Aspects: errors, neighbours. |
| `tests/cases/perf/large_texts_made_and_dropped_on_one_thread_reuse_their_blocks.ridgun` | The neighbour of the three cases above: one thread, no agent, makes and drops 300 000 texts of 5 000 to 10 994 bytes. A block freed by the thread that made it still goes to its own free list: the sum is right, the program stays inside 20 MB and 1.5 s (0.3 s with LLVM and 0.4 s with the pure encoder on 2026-12-01, as with 1.0.100). |
| `src/test/ridgun/test core language.ridgun` | Unit suite (run by `bin/stable test`), section "v0.9.30 Sink Agents": one reply taken by three worker agents, `agent sink` with `agent state` and `agent dropped`, a sink agent declared with `idem ::`, and `ask` on an agent. |

## Expected results (map to acceptance criteria)
- `tests/cases/agents/a_recursive_step_asked_in_a_loop_starts_one_thread_and_stays_small.ridgun` → FR-COMP-009 AC-5 (memory, speed, targets): 50 000 asks to an agent whose step is recursive stay under 12 MB and 2 s on llvm and x86_64-elf; the worker is idle before the asker wakes and the stacks make resident only what they touch (1.1.55, FINDINGS A159: 20 to 24 MB and three threads with 1.1.54). The count of threads is not read by the case; `strace -f` showed it once (3 with 1.1.54, 1 with 1.1.55).
- `tests/cases/runtime/a_program_that_allocates_little_keeps_little_resident.ridgun` → ADR-0022 note of 1.1.55 (memory): a program without agents that allocates a few blocks stays under 4 MB (6.3 MB with 1.1.54). WebAssembly is not run: its peak does not follow the allocator (ADR-0022).
- FR-COMP-009 AC-1 → `stateless_fifo.ridgun` (several messages to one stateless agent come back in FIFO order; a message of several arguments), `agent_of_a_function_of_four_parameters.ridgun` (a message of four arguments), `rg108_send_same_string_twice.ridgun` (two stateless agents, one message each).
- FR-COMP-009 AC-2, the wrong uses → `the_first_state_of_an_agent_has_the_type_its_step_keeps.ridgun` (a first state of another type) and `a_message_to_a_stateful_agent_has_the_type_its_step_takes.ridgun` (a message of another type) do not build.
- FR-COMP-009 AC-2 → `stateful_and_ask.ridgun` (the two step forms `S M => S` and `S M => S R` keep their state across messages), `stateful_state_shaped_like_a_pair.ridgun` and `step_from_lambda_or_function_value.ridgun` (the form comes from the signature of the step, also for a lambda). `agent_replies_mixed_send_receive.ridgun`, `agent_replies_with_ask.ridgun` and `answers_reach_the_asker_with_send_and_ask_mixed.ridgun` prove right answers to many messages from several threads at once. Partly for "without memory leaks": `no_leak_50k_messages.ridgun` has the bound of 16 MB on a stateless agent; `a_text_kept_as_the_state_of_an_agent_is_replaced_without_growth.ridgun` has the bound of 60 MB on a stateful one.
- FR-COMP-009 AC-3 → `try_receive_and_stop.ridgun` (`Some r` when ready, as often as it is asked, `Nothing` for a message a stopped agent did not handle, `stop`, `agent alive` from `True` to `False`), `try_receive_record.ridgun` (`Some r` when the reply is a record), `answers_reach_the_asker_with_send_and_ask_mixed.ridgun` (300 answers read with `try receive from`). "`stop` frees the state of the agent" is not checked.
- FR-COMP-009 AC-4 → partly: `tests/cases/removed/spawn_fails.ridgun` proves that `spawn` and `join` do not compile. No test reads the harnesses or the book editions.
- FR-COMP-009 AC-5 → partly: `hang_agents_sys_poll.ridgun` proves that 8 agents with inner agents and a blocking call do not starve the worker pool. `four_agents_with_the_same_work_take_the_same_time.ridgun` and `parallel_agents_not_slower.ridgun` prove that agents run on several cores. `heavy_function_through_a_long_chain_of_callers.ridgun` proves that a heavy function runs as a job and `send` comes back before the work ends. `tests/runtime/run-threads.sh` tests the worker pool of the runtime (`threads.ll`). `values_made_by_agents_are_freed_by_the_caller.ridgun` proves that four agents work for one caller and that the memory they make is given back. Missing: the choice of inline execution for a trivial function, and the times of the criterion (723 ms and 184 ms).
- FR-COMP-009 AC-6 → partly: `test core language.ridgun` (section "v0.9.30 Sink Agents") asserts the place of one reply given to three worker agents and read afterwards, a local `agent sink` with `mailbox 2 drop` (`agent dropped` is `1`, `agent state`, `agent flush`), and the agent of an `idem ::` function that keeps the three messages in order. `a_sink_agent_gives_no_place_and_no_reply.ridgun` proves that a sink gives nothing to receive from. Not proven: an `Agent` descriptor shared by several workers. `rg108_send_same_string_twice.ridgun` is a neighbour (no false error for an immutable payload).
- FR-COMP-009 AC-7 → `a_late_reply_is_never_given_to_another_question.ridgun`.
- FR-COMP-009 AC-8 → `two_lines_of_parallel_work_that_send_to_one_agent_take_their_own_replies.ridgun`; the same from nine threads in `answers_reach_the_asker_with_send_and_ask_mixed.ridgun`.
- FR-COMP-009 AC-9 → `a_million_sends_whose_replies_nobody_takes_keep_no_memory.ridgun`.
- FR-COMP-009 AC-10 → `a_place_let_go_before_its_reply_keeps_no_memory.ridgun`.
- FR-COMP-009 AC-11 → `a_reply_is_not_received_from_its_agent.ridgun` and `a_reply_is_not_looked_for_in_its_agent.ridgun`.
- FR-COMP-009 AC-12 → `a_question_and_a_send_whose_reply_is_taken_give_the_same.ridgun` for the values; the speed of `ask` by the perf cases of agents.
- FR-COMP-009 AC-13 → `a_reply_taken_twice_gives_the_same_value_twice.ridgun`.
- FR-COMP-009 point 7 (no criterion states it) → `the_state_of_an_agent_is_read_after_the_job_of_its_last_message.ridgun` and `agent_flush_waits_for_the_job_of_a_stateful_agent.ridgun`: `agent state` and `agent flush` drain the job in flight of a stateful agent whose step is heavy.
- beyond the criteria → the three "replies" cases prove that a reply reaches the place of its message and nothing else. `values_made_by_agents_are_freed_by_the_caller.ridgun` proves a property of the allocator with several threads (Vonkeep item 15), not a criterion. The three cases of 2026-12-01 (`large_texts_answered_by_an_agent_are_given_again`, `texts_grown_by_an_agent_and_freed_by_the_caller_are_given_again`, `a_text_kept_as_the_state_of_an_agent_is_replaced_without_growth`) prove that a block made by one thread and freed by another goes back to the thread that made it (Vonkeep item 16, ADR-0014 "Change of 2026-12-01"); the last one is also the first bound of memory on a stateful agent (AC-2). Test TA of `tests/runtime/threads.ll` proves the same rule for four threads that free blocks of one owner at the same moment. Not covered: a small block of a run that is "kept by the lists" freed by another thread (it needs a thread that has reserved more than 16 MiB of small runs, more than half of them free); its path in `rg_free` is the same push as for a large block.

## Not covered here (to avoid duplication)
- see TS-COMP-035 for `idem ::` functions, among them one that runs once across threads.
- see TS-COMP-020 for a tensor sent to an agent.
- see TS-COMP-001 for `||map` and `||filter`, which use the same worker pool.
- see TS-COMP-011 for the allocator with one thread (memory used again, small records, regions).
- see TS-COMP-005 for a function of the program named like a builtin.
- That the wait of `receive from timeout` lasts the time asked is tested in `tests/runtime/threads.ll` (T8), run by `tests/runtime/run-threads.sh`. The pure x86-64 backend still uses the old runtime, which returns at once.

## Tests that got the marker on 2026-11-25
These files proved a criterion of this TS, or a point of its requirement, and carried no marker. They carry `@tests TS-COMP-009` now and are in `automated_in`. What each one proves, as it was written when the list was made:

- `tests/cases/agents/stateless_fifo.ridgun` → FR-COMP-009 AC-1.
- `tests/cases/agents/agent_of_a_function_of_four_parameters.ridgun` → FR-COMP-009 AC-1 (a message of four arguments). Its `source:` line names no requirement.
- `tests/cases/agents/stateful_and_ask.ridgun` → FR-COMP-009 AC-2.
- `tests/cases/agents/stateful_state_shaped_like_a_pair.ridgun` → FR-COMP-009 AC-2 (the form comes from the signature of the step).
- `tests/cases/agents/step_from_lambda_or_function_value.ridgun` → FR-COMP-009 AC-2 (a step that is a lambda or a function value).
- `tests/cases/agents/no_leak_50k_messages.ridgun` → FR-COMP-009 AC-2, partly ("without memory leaks", here on a stateless agent). It also names FR-COMP-002.
- `tests/cases/agents/try_receive_and_stop.ridgun` → FR-COMP-009 AC-3.
- `tests/cases/agents/try_receive_record.ridgun` → FR-COMP-009 AC-3 (`Some r` when the reply is a record).
- `tests/cases/agents/try_receive_no_busy_wait.ridgun` → FR-COMP-009 statement point 6 (a poll does not block and costs little); no criterion states the cost.
- `tests/cases/removed/spawn_fails.ridgun` → FR-COMP-009 AC-4.
- `tests/cases/removed/global_declaration_fails.ridgun` → FR-COMP-009 statement point 5 (`global ::` removed); AC-4 names only `spawn` and `join`.
- `tests/cases/parallel/four_agents_with_the_same_work_take_the_same_time.ridgun` → FR-COMP-009 AC-5 (agents run on several cores).
- `tests/cases/perf/parallel_agents_not_slower.ridgun` → FR-COMP-009 AC-5, as a proposal (its `source:` line says that no document promises it).
- `tests/cases/agents/heavy_function_through_a_long_chain_of_callers.ridgun` → FR-COMP-009 AC-5 (a heavy function runs as a job; `send` comes back at once). Its `source:` line names no requirement.
- `tests/runtime/run-threads.sh` → FR-COMP-009 AC-5 (the worker pool of the runtime, `threads.ll`). It names no requirement.
- `tests/cases/agents/a_mutable_name_used_after_a_piped_send_builds.ridgun`, `tests/cases/agents/a_mutable_name_used_after_chan_send_builds.ridgun`, `tests/cases/agents/a_mutable_name_sent_in_a_guard_branch_builds.ridgun`, `tests/cases/agents/a_mutable_first_state_of_an_agent_stays_the_senders.ridgun`, `tests/cases/agents/a_mutable_message_of_ask_stays_the_senders.ridgun` → FR-COMP-009 point 7 and ADR-0041: the sender keeps its own value, so a `mut` name used after a send builds (up to step 3 of 08 the installed compiler refused it, a deviation; FINDINGS E280). `tests/cases/agents/send_in_one_guard_branch_use_in_another.ridgun` → FR-COMP-009 statement point 7.
- `tests/cases/functions/function_value_with_list_argument.ridgun` names FR-COMP-001 and FR-COMP-009; it is listed under TS-COMP-001.
- `tests/cases/functions/syscall_variadic_padding_and_agent_dce.ridgun` names FR-COMP-007 and FR-COMP-009; it is listed under TS-COMP-005.

## A message of a declared type made elsewhere (1.1.50, FINDINGS A149)
`agents/a_message_of_a_declared_type_made_elsewhere_reaches_the_agent`: a `Pair` made by another function, whose constructor `main` does not name, is sent to an agent and answered (7, 11) on both back ends. The check of tensors in messages reads the declaration of the type (TS-COMP-020).

## The processor a wait uses (AC-14)
`tests/cases/agents/a_receive_that_waits_two_seconds_sleeps_and_uses_no_processor.ridgun` bounds the processor time of the thread that waits at 1 ms, as the criterion says, read from the system for that thread alone. It bounded the whole program at 100 ms before, which a wait that wakes a hundred times a second passes.

## A place is waiting, answered or closed (AC-16, 2026-12-22)
- `agents/a_stop_wakes_a_receive_with_a_limit_which_says_stopped` → `Err Stopped` less than 100 ms after the stop; the step in work ends and its reply comes; the closed place read by each form.
- `agents/a_limit_of_zero_says_whether_a_reply_waits_is_there_or_will_never_come` → the three states read with a limit of 0 and by `try receive from`, on every target.
- `agents/a_stop_while_a_receive_waits_stops_the_program_with_its_line`, `agents/receive_from_a_stopped_agent_gives_the_replies_left_then_stops_the_program`, `agents/a_stop_while_asks_wait_stops_the_program_with_the_line_of_the_ask`, `agents/an_ask_to_a_stopped_agent_stops_the_program_with_the_line_of_the_ask`, `agents/an_ask_with_the_agent_first_says_its_line_when_the_agent_was_stopped`, `agents/a_receive_given_to_a_map_says_its_own_line_when_the_agent_was_stopped` → the program stops at once, with the place of the `receive` or the `ask` and why.
- `agents/two_hundred_thousand_closed_places_leave_no_memory_behind` → memory and time of closed places.
- `tests/runtime/threads.ll` T8 → the runtime alone: an answered place is neither closed nor answered again, a closed one is not answered.
- `src/test/ridgun/test lowering.ridgun` → the call of the library is given the place of the `receive` and of the `ask`.
