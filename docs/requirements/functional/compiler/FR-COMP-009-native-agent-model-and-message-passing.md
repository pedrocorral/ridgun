---
id: FR-COMP-009
title: Native Agent Model (`agent`, `send ... to`, `receive from`, `try receive from`, `stop`) and Retirement of Legacy `spawn`/`join`
status: implemented
priority: must
created: 2026-10-22
updated: 2026-12-13
depends_on:
  - FR-COMP-001
  - FR-COMP-002
  - FR-COMP-008
verified_by: [TS-COMP-009]
---
# FR-COMP-009 — Agents (`agent`, `send ... to`, `receive from`, `stop`); no `spawn`/`join`

Until 2026-12-13 this text named the parts of the compiler and of the runtime that do each thing.
It now says what a program does and what it costs (ADR-0048).

## Statement
An agent is a function that runs apart from its caller: it takes messages and gives replies, each
with its type. The language and the tools `ridgunc` and `stable` have agents in place of the old
thread forms `spawn` and `join`. An agent is made from an ordinary function or operator (`fn ::`,
`op ::`). Its memory is freed at known moments by the rules `RMM1`/`RMM2` (FR-COMP-002).

1. **Making an agent (`agent`) with no special declaration.**
   - Any function or operator (`fn ::` or `op ::`) can be made an agent. It needs no special header.
     - **Agent without state (`ag = agent fn`)**: given `fn :: M1 ... Mn => R`, `agent fn` makes an
       agent that takes messages of type `(M1, ..., Mn)` (`M1` when there is one input) and gives
       replies of type `R`.
     - **Agent with state (`ag = agent fn init_state`)**: given a step `fn :: S M => S` or
       `fn :: S M => S R` and a first state `init_state :: S`, `agent fn init_state` makes an agent
       with a state of its own, which no one else holds. The state starts as `init_state`.
       - With `fn :: S M => S`, each message gives the new state `s' = fn s msg`. The agent frees
         the old state `s` at once (`RMM1`/`RMM2`) and puts `s'` in its queue of replies.
       - With `fn :: S M => S R` (a result of two values, the first of type `S` and the second of
         type `R`), each message gives the new state `s'`. The agent frees the old state `s` at once
         (`RMM1`/`RMM2`) and puts the reply `r :: R` in its queue of replies.
       - The form comes from the type of the step, never from the shape of a value at run time. A
         state that is a list of two elements or a tuple of two does not change how the result is
         read. This holds for every step: a named function, a lambda, a function passed as a value,
         a step whose type is a variable where it is given to `agent`. The form is decided when the
         agent is made: first from the step's own type (`S M => S` gives the state; `S M => S R`
         gives the state and the reply, whatever `S` is), then from the state the agent keeps. A
         step whose type gives neither form does not build. The error says what the agent keeps and
         what the step gives ("it keeps [Int] and gives Int"). No rule reads the form at run time.

2. **Sending (`send ... to`) and asking (`ask`).**
   - `send <msg> to <agent>` gives the message to `<agent>` and returns at once: the caller does
     not wait for the step. `send <arg1> <arg2> ... to <agent>` packs its arguments into one tuple
     message. A send is a line of its own (`send x to ag`) or is bound (`_ = send x to ag`).
   - `ask <agent> <msg...>` (the agent first, as in Akka) and `ask <msg...> to <agent>` (the Ridgun
     form with `to`) send the message, wait for its reply and give it, with its type `R`.

3. **Taking replies (`receive from`, `try receive from`).**
   - `receive from <agent>` waits until the oldest step in work has ended. It gives the next reply
     `R` of `<agent>`, in the order of the messages (the first sent is the first answered).
   - `try receive from <agent>` does not wait. It gives `Some r` (`Maybe R`) when a reply is ready,
     and `Nothing` when the step still runs or no reply waits.

4. **The end of an agent (`stop`, `agent alive`).**
   - `stop <agent>` (a line of its own, or an expression) ends `<agent>` and closes its queues. It
     frees the state the agent holds and the values that wait in its queues, at once
     (`RMM1`/`RMM2`).
   - `agent alive <agent>` gives `True` (`Bool`) while the agent is active, and `False` after
     `stop <agent>`.

5. **The type `Agent`; no `spawn`/`join`, `global ::`, `context ::`, `shared ::` or `atomic`.**
   - A signature writes the type `Agent` alone, or with its types: `Agent In Out` /
     `(Agent In Out)`.
   - The type of an agent holds what it takes, what it gives and what it keeps: `(Agent In Out S)`.
     `S` is the state of an agent with state, and `()` for an agent made without one. Written
     `Agent In Out`, the type says nothing of what the agent keeps, and holds an agent that keeps
     anything; `agent state` of such an agent does not build. `agent state <ag>` has the type `S`.
   - The old forms are not in the language, its documents, its harnesses or its books: the
     built-ins `spawn` and `join`, and the forms of global or scoped state (`global ::`,
     `context ::`, `shared ::`, `atomic`, and a user's `with <ctx> = <val> do`). A program writes
     explicit parameters; `||` / `||map` / `||filter` for parallel work with a structure; and
     `agent` for a process of its own, with or without state.

6. **Steps run in the background; the build chooses how parallel work runs.**
   - An agent without state (`agent fn`) and an agent with state (`agent fn init_state`) both
     start the step in the background as soon as `send ... to ag` is called. The send returns in
     about 0 ms and does not block the sender, even when the step sleeps (`sys sleep ms`) or does
     heavy work on the processor.
   - `try receive from ag` looks at the step in work and does not block: it gives `Nothing` while
     the step runs and `Some r` when it has ended. For an agent with state, the state goes from
     `S` to `S'` when the step ends (points 1 and 7), not when the reply is taken.
     `receive from ag` waits until the step ends; the thread that waits sleeps.
   - For `||` blocks (a wave of two or more heavy lines that do not depend on each other) and for
     `||map` / `||filter`, the build sorts each function into one of four strategies and chooses
     by it: the work runs in line, one part after another, or on several threads of the system,
     on several cores. `ridgunc check` prints the strategy of each function.

7. **Sink agents (`agent sink`), the agent of a program (`idem ::`, FR-COMP-035), what a program
   reads of an agent, and `Channel` and `Agent` values with several senders.**
   - **Local sink agent (`agent sink`)**:
     `ag = agent sink step_fn [init_state] [, mailbox N drop|block] [, drain D]` makes a sink
     agent: the sender sends and forgets, and gets no reply. The agent handles its messages in
     the order they were sent. Its step is `step_fn :: M => ()` for a sink without state, or
     `step_fn :: S M => S` for a sink with state. It frees each old state at once
     (`RMM1`/`RMM2`) and keeps no queue of replies.
   - **The one sink agent of a program (FR-COMP-035)**: an `idem ::` function without arguments
     whose body is `agent sink ...` gives the same agent to every caller. The agent is made at the
     first call. Its messages are handled when `main` ends, the last one declared first.
     `agent :: <name> = sink ...` is not in the language; the error says to write the `idem ::`
     function.
   - **One way, checked at build time**: `receive from`, `try receive from` and `ask ... to` on a
     sink agent (`SinkAgent`) do not build. The type error says why: a sink agent has no queue of
     replies.
   - **Bounded mailboxes, and what a program reads of an agent**:
     - `mailbox N drop` holds at most `N` messages that wait. It drops a message beyond them and
       does not block the sender. Each drop adds one to the count that `agent dropped <ag> => Int`
       gives.
     - `mailbox N block` handles every message in order and drops none.
     - `agent flush <ag> => ()` handles every message of `<ag>`, in work or waiting.
       `agent state <ag> => S` does the same and then gives a copy of the state of `<ag>` at that
       moment, so a test reads the same state at each run.
     - `with agent <global_ag> = <replacement_ag> do <body>` is not in the language: a test gives
       its spy agent to the function it tests.
   - **`Channel` and `Agent` values with several senders**: a name that holds a `Channel`, an
     `Agent` or a `SinkAgent` can be used in several `send ... to` or `send ... through` calls
     (many senders to one agent, one sender to many worker agents), and the build accepts each
     use. A value sent through a channel or to an agent crosses as ADR-0041 says: its tensors
     are copied, the rest is shared, and the sender keeps its own and may use it after.

## Rationale
- **Two kinds of work, two forms.** `||`, `||map` and `||filter` are for a computation that forks
  and joins inside one scope; the build checks their graph. `agent` is for work that lives long
  and apart from its caller (HTTP/TCP connection handlers, session stores, state machines,
  actors), with a state of its own and typed queues of messages.
- **The best of Erlang, Akka Typed and the memory rules of Ridgun.** From Erlang: memory that no
  other agent sees, and `receive from` written in line. From Akka Typed: the type of a message
  checked at build time. From Ridgun: the state freed at a known moment by `RMM1`/`RMM2`, with no
  garbage collector.
- **Stacks of threads (AC-5).** Not chosen: smaller stacks, since 64 MiB is the depth a recursive
  step may reach; huge pages off for the whole process, since the heap fills its pages as it cuts
  blocks from them.

## Acceptance Criteria
1. **AC-1 (agents without state, messages of several arguments)**: a program makes
   `ag = agent fn`, sends messages of one or of several arguments with `send ... to ag`, and takes
   the results with `receive from ag`. The results are the exact values computed, in the order of
   the messages.
2. **AC-2 (agents with state, `S M => S` and `S M => S R`)**: `ag = agent fn init_state` keeps a
   state of its own and updates it across several messages, with no lock and no leak of memory.
   Both forms work: `S M => S` (a counter) and `S M => S R` (a persistent HTTP or session handler
   that gives a new state and a reply).
3. **AC-3 (`try receive from` without waiting; `stop` and `agent alive`)**: `try receive from ag`
   gives `Nothing` when no reply waits and `Some r` when one is ready. `stop ag` takes
   `agent alive ag` from `True` to `False` and frees the state of the agent.
4. **AC-4 (no `spawn`/`join`)**: `spawn` and `join` are in no part of the compiler, of the
   harnesses, or of the 8 editions of the book (`docs/book/`).
5. **AC-5 (the strategy chosen at build time; a pool of worker threads that stay)**:
   - The build chooses by itself. A trivial function runs in line, as light work on the thread
     of its caller (`InlineSequential` in the output of `ridgunc check`). A heavy or recursive
     `agent`, the waves of a `||` block, and `||map`/`||filter` run on threads of the system, on
     several cores.
   - A pool of worker threads stays for the whole run. A thread started for one batch does the
     next batches too; its stack is not torn down and made again.
   - A program built the LLVM way and a program built by the x86-64 encoder both have the pool
     (ADR-0014); the encoder's is a separate one until TASK-0096.
   - Measured with the Vonkeep benchmark: 16 units of small-text work take 723 ms on one thread
     and 184 ms with four agents.
   - A worker is idle before it wakes the waiter of its job. So a caller that asks again at once
     finds it and starts no other thread; a job posted meanwhile waits in the box and runs next.
   - A stack of a thread is sparse: the system backs it with small pages (on Linux, with
     `MADV_NOHUGEPAGE`), so a stack makes resident only the pages it touches. An agent with a
     recursive step asked 50 000 times runs on one thread and peaks at 5.4 MB.
6. **AC-6 (sink agents, the agent of an `idem ::` function, and shared `Channel`/`Agent`
   values)**: a local `agent sink` and the agent of an `idem ::` function handle messages that
   get no reply, and keep no queue of replies. They hold to `mailbox N drop` (read with
   `agent dropped`) and answer `agent flush` and `agent state`. `receive from`,
   `try receive from` and `ask` on them do not build. A `Channel` or an `Agent` can be shared by
   several worker agents, and the build gives no false `UseAfterChannelSendError`. `agent ::` and
   `with agent` are not in the language.

## Deviations of the installed compiler
Checked on 1.1.68, 2026-12-13. The text above is the rule; these are the places where the
compiler does not follow it.
- Point 6 and AC-5, parallel lines: two `||` lines do not run at the same time. On a machine
  with 16 processors, `fib 36` takes 183 ms and two `||` lines of it take 365 ms. A `||map` over
  4 elements takes the time of `map` (729 and 726 ms); over 64 elements it is about 8 times
  faster. A small list is the common case, and nothing says where the limit is. The measure
  that must hold is FR-COMP-047 point 15.
- Point 6, a send to an agent with a state: the first send returns at once; each later send
  waits for the step in work (three sends of a step of 100 ms take 201 ms).
- Point 7, a sink with no `mailbox` option or with `mailbox N block`: a send returns only when
  the step has ended. So an `idem ::` sink without `drop` handles each message at its send, not
  when `main` ends.
- Point 7, a `mut` name sent and used after: the build stops with `UseAfterChannelSendError`,
  though the sender keeps its own (ADR-0041). A plain name builds and prints, as the rule says.
- Point 1, a step written as a lambda: `agent (s m => s + m) 100` does not build
  ("it keeps Int and gives C"); `agent (s m => f s m) init` with a typed `f` builds.

## History
- 0.9.30: point 7 added (sink agents, the global agent `agent :: <name> = sink ...`, bounded
  mailboxes, `agent dropped`, `agent flush`, `agent state`, `with agent ... do`, shared `Channel`
  and `Agent` values).
- 1.0.54 (FR-COMP-035): `agent :: <name> = sink ...` and `with agent ... do` removed. The one sink
  agent of a program is the body of an `idem ::` function, so a test needs no replacement form.
- 1.1.55 (FINDINGS A159): a worker is idle before it wakes its waiter, and stacks are sparse.
  Before, an agent with a recursive step asked 50 000 times started three threads and peaked at
  24 MB.
- 1.1.66 (FINDINGS A179): `agent state <ag>` has the type `S` of the state. Up to 1.1.65 it had
  the type of the replies.
- 1.1.67 (FINDINGS B31): the form of every step comes from its type when the agent is made. Up to
  1.1.66 a step of a variable type, and a step of neither form, were read at run time by the
  shape of the old state.
- 2026-12-13 (ADR-0048): restated as behaviour. The names of the parts of the compiler and of the
  runtime that start, poll and await a step, classify a function and keep the pool left the text.
- 2026-12-13: compared with FR-COMP-020, FR-COMP-037 and ADR-0041. Point 7 said a value sent is
  given away; ADR-0041 copies what is mutable and the sender keeps its own. Point 6 said the
  state changes when the reply is taken; it changes when the step ends (`agent state` after two
  sends gives the state after both; checked on 1.1.68).
