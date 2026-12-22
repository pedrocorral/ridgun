---
id: FR-COMP-009
title: Native Agent Model (`agent`, `send ... to`, `receive from`, `try receive from`, `receive from timeout`, `stop`); no `spawn`/`join`, no channels
status: implemented
priority: must
created: 2026-10-22
updated: 2026-12-22
depends_on:
  - FR-COMP-001
  - FR-COMP-002
  - FR-COMP-008
verified_by: [TS-COMP-009]
---
# FR-COMP-009 — Agents (`agent`, `send ... to`, `receive from`, `stop`); no `spawn`/`join`, no channels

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
         the old state `s` at once (`RMM1`/`RMM2`), and `s'` is the reply to the message.
       - With `fn :: S M => S R` (a result of two values, the first of type `S` and the second of
         type `R`), each message gives the new state `s'`. The agent frees the old state `s` at once
         (`RMM1`/`RMM2`), and `r :: R` is the reply to the message.
       - The form comes from the type of the step, never from the shape of a value at run time. A
         state that is a list of two elements or a tuple of two does not change how the result is
         read. This holds for every step: a named function, a lambda, a function passed as a value,
         a step whose type is a variable where it is given to `agent`. The form is decided when the
         agent is made: first from the step's own type (`S M => S` gives the state; `S M => S R`
         gives the state and the reply, whatever `S` is), then from the state the agent keeps. A
         step whose type gives neither form does not build. The error says what the agent keeps and
         what the step gives ("it keeps [Int] and gives Int"). No rule reads the form at run time.

2. **Sending (`send ... to`): every message has its own place for its reply.** (The owner,
   2026-12-22. Before, an agent had one queue of replies, and a reply was matched to its
   message only by the order in which replies were taken.)
   - `send <msg> to <agent>` gives the message to `<agent>` and returns at once: the caller does
     not wait for the step. `send <arg1> <arg2> ... to <agent>` packs its arguments into one tuple
     message.
   - It gives a value: the place where the reply to this message, and to no other, will be. Its
     type is `Reply R`, `R` the type of the replies of the agent. (The name `Reply` is the
     requirements session's; the owner may change it.) The value can be bound, given to a
     function, kept in a list and sent to another agent, like any value.
   - A reply reaches the place of its message and nothing else. No rule matches a reply to a
     message by order, by time or by who asks. So two parts of a program that send to one agent
     can never take each other's reply, and a reply that nobody waits for any more never reaches
     a later question.
   - A `send` whose value is not used (a line of its own, or `_ = send x to ag`) makes no place:
     the reply is freed when the step ends, and such a send costs no more than the message. So
     replies that nobody takes do not pile up.
   - When the last holder of a place lets it go before the reply has come, the reply is freed
     when it comes. The step is not cancelled: the agent finishes it, and the next message waits
     behind it as before.
   - **A place is in one of three states, and that is one fact** (the owner, 2026-12-22):
     *waiting* (its message is in the queue or its step is running), *answered* (the reply is
     in it, and stays), or *closed* (the reply will never come). A place is closed when its
     agent is stopped before the step of its message began (point 4), and from its making when
     the message was sent to an agent already stopped. A place never leaves *answered* or
     *closed*. Every form that reads a place (point 3) reads this fact and no other.

3. **Taking a reply (`receive from`, `try receive from`, `receive from timeout`), and asking
   (`ask`).**
   - `receive from <reply>` waits until the reply is in its place and gives it, with its type `R`.
   - `try receive from <reply>` does not wait. It gives `Some r` (`Maybe R`) when the reply is in
     its place, and `Nothing` when it is not.
   - A reply stays in its place: taking it twice gives the same value twice.
   - `ask <msg...> to <agent>` and `ask <agent> <msg...>` (the agent first, as in Akka) are
     `receive from (send <msg...> to <agent>)`, and nothing else: one way for a reply to reach
     who asked, not two. It costs no more than it did when it had a box of its own.
   - `receive from <agent>` and `try receive from <agent>` do not build. The message says how it
     is written now: `r = send m to ag` and `receive from r`, or `ask m to ag`. A program written
     for the old rule never builds and does something else.
   - Several replies in the order of their messages: keep the places in a list and take each
     (`sent = ms map (m => send m to ag)`, then `sent map (r => receive from r)`).
   - `receive from timeout <reply> <n>` waits for the reply no longer than `n` ms (the owner,
     2026-12-22), and says how the wait ended. Its type is `Result R ReplyErr`, with
     `type ReplyErr = Timeout | Stopped` (FR-COMP-045):
     - `Ok r` when the place is *answered* within that time, at once when it is already;
     - `Err Stopped` when the place is *closed*: at once when it is already, and as soon as the
       agent is stopped when the wait had begun, whatever is left of `n`;
     - `Err Timeout` when `n` ms pass with the place still *waiting*. With `n` of 0 it does not
       wait, and says which of the three the place is in.
     The wait is a sleep, not a loop of questions: the thread that waits uses no processor, and
     it wakes when the reply comes, the agent stops or the time ends. The place is not let go
     by the time passing: its holder may take the reply later, by any of the three forms.
     Whoever lets the place go after `Err Timeout` has the late reply freed (point 2).
   - What each form gives of a *closed* place: `receive from timeout` gives `Err Stopped`;
     `try receive from` gives `Nothing`, as of a place that waits, since it asks only whether a
     reply is there now; `receive from` and `ask` give a value of type `R` and have none to
     give, so the program stops, at once also when the wait had begun, and the message says
     the line of the `receive` or `ask` and that the agent was stopped before it replied. A
     program that handles a stopped agent writes the form with a limit.
   - The name `ChanErr` is not in the language: there is no channel for it to name.

4. **The end of an agent (`stop`, `agent alive`).**
   - `stop <agent>` (a line of its own, or an expression) ends `<agent>` and closes its queue of messages. It
     frees the state the agent holds and the messages that wait, at once (`RMM1`/`RMM2`). A reply
     already in its place stays there for its holders. A step that is running when the agent
     is stopped ends, and its reply comes. The place of a message whose step had not begun is
     *closed* (point 2): whoever waits on it is woken, and each form gives what point 3 says.
   - `agent alive <agent>` gives `True` (`Bool`) while the agent is active, and `False` after
     `stop <agent>`.

5. **The type `Agent`; no `spawn`/`join`, `global ::`, `context ::`, `shared ::` or `atomic`;
   no channels.**
   - The language has no channel (the owner, 2026-12-22). `new channel`, `new bounded channel`,
     `send ... through` and the type `Channel` do not build, and the message says how the same is
     written with an agent: a value handed on is `send v to ag`, with `ag` a sink agent (point 7)
     or an agent whose step does the work; a sender that must wait is `ask`, or a sink with
     `mailbox N block`. No part of the prelude, of the runtime or of a built program holds a
     queue that is not the queue of an agent.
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
   - `try receive from r`, `r` the reply of a message, does not block: it gives `Nothing` while
     the step of that message waits or runs and `Some r` when it has ended. For an agent with state, the state goes from
     `S` to `S'` when the step ends (points 1 and 7), not when the reply is taken.
     `receive from r` waits until that step ends; the thread that waits sleeps.
   - For `||` blocks (a wave of two or more heavy lines that do not depend on each other) and for
     `||map` / `||filter`, the build sorts each function into one of four strategies and chooses
     by it: the work runs in line, one part after another, or on several threads of the system,
     on several cores. `ridgunc check` prints the strategy of each function.

7. **Sink agents (`agent sink`), the agent of a program (`idem ::`, FR-COMP-035), what a program
   reads of an agent, and `Agent` values with several senders.**
   - **Local sink agent (`agent sink`)**:
     `ag = agent sink step_fn [init_state] [, mailbox N drop|block] [, drain D]` makes a sink
     agent: the sender sends and forgets, and gets no reply. The agent handles its messages in
     the order they were sent. Its step is `step_fn :: M => ()` for a sink without state, or
     `step_fn :: S M => S` for a sink with state. It frees each old state at once
     (`RMM1`/`RMM2`) and gives no replies: a `send` to it gives `()`.
   - **The one sink agent of a program (FR-COMP-035)**: an `idem ::` function without arguments
     whose body is `agent sink ...` gives the same agent to every caller. The agent is made at the
     first call. Its messages are handled when `main` ends, the last one declared first.
     `agent :: <name> = sink ...` is not in the language; the error says to write the `idem ::`
     function.
   - **One way, checked at build time**: `receive from`, `try receive from` and `ask ... to` on a
     sink agent (`SinkAgent`) do not build. The type error says why: a sink agent gives no replies.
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
   - **`Agent` values with several senders**: a name that holds an `Agent` or a `SinkAgent` can
     be used in several `send ... to` calls (many senders to one agent, one sender to many
     worker agents), and the build accepts each use. A value sent to an agent crosses as
     ADR-0041 says: its tensors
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
- **One way to pass a value between threads.** A channel is the queue of an agent with no agent:
  no state, and nobody who handles what comes. What it does, an agent does: a value handed on is
  a `send` to a sink, a sender held back is `ask` or a sink with `mailbox N block`, and work
  shared out to several workers is `||map` or an agent that hands it on. Two forms for one thing
  are two rules to learn and two paths to keep right, and the one with no owner of its values
  is where a value goes to whoever takes next.
- **Stacks of threads (AC-5).** Not chosen: smaller stacks, since 64 MiB is the depth a recursive
  step may reach; huge pages off for the whole process, since the heap fills its pages as it cuts
  blocks from them.

## Acceptance Criteria
1. **AC-1 (agents without state, messages of several arguments)**: a program makes
   `ag = agent fn`, sends messages of one or of several arguments with `send ... to ag`, keeps
   the place each send gives, and takes each result with `receive from`. Each result is the
   exact value computed for the message of its place.
2. **AC-2 (agents with state, `S M => S` and `S M => S R`)**: `ag = agent fn init_state` keeps a
   state of its own and updates it across several messages, with no lock and no leak of memory.
   Both forms work: `S M => S` (a counter) and `S M => S R` (a persistent HTTP or session handler
   that gives a new state and a reply).
3. **AC-3 (`try receive from` without waiting; `stop` and `agent alive`)**: `try receive from r`
   gives `Nothing` while the reply of its message has not come and `Some r` when it has. `stop ag` takes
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
6. **AC-6 (sink agents, the agent of an `idem ::` function, and shared `Agent`
   values)**: a local `agent sink` and the agent of an `idem ::` function handle messages that
   get no reply. They hold to `mailbox N drop` (read with
   `agent dropped`) and answer `agent flush` and `agent state`. `receive from`,
   `try receive from` and `ask` on them do not build. An `Agent` can be shared by
   several worker agents, and the build accepts each use. `agent ::` and
   `with agent` are not in the language.
7. **AC-7 (a late reply answers no other question)**: given an agent whose step takes
   `n * 100` ms and gives `n`, when a program sends 3, waits 50 ms for its reply with
   `try receive from`, gives up, then asks 1 and waits, then it is given 1. Done 3 000 times in a
   row, no question is given the reply of another.
8. **AC-8 (two senders, one agent)**: given two `||` lines that each send 1 000 different
   messages to one agent and take the reply of each, then every reply taken is that of its own
   message.
9. **AC-9 (replies nobody takes cost nothing)**: given a million `send` lines of their own to an
   agent that gives replies, when the run ends, then no block is alive that the program did not
   keep, and the memory in use never grew with the number of sends.
10. **AC-10 (a place let go)**: given a `send` whose place is let go before its step ends, when
    the step ends and the run ends, then no block is alive that the program did not keep.
11. **AC-11 (the old form does not build)**: `receive from ag` and `try receive from ag` with `ag`
    an agent do not build, and the message shows `r = send m to ag`, `receive from r` and
    `ask m to ag`.
12. **AC-12 (`ask` is the two together)**: for every agent of the cases of this requirement,
    `ask m to ag` gives what `receive from (send m to ag)` gives; and the cases of
    `tests/cases/perf` that ask an agent take at most 1.05 times their time before this rule.
13. **AC-13 (taken twice)**: `receive from r` twice, and `try receive from r` after it, give the
    same value.
14. **AC-14 (a reply waited for with a limit of time)**: given an agent whose step takes 200 ms
    and `r = send m to ag`, when the program runs `receive from timeout r 50`, then it gives
    `Err Timeout` after 50 ms and before 100 ms, and the thread that waited used less than 1 ms
    of processor; `receive from r` after it gives the reply of `m`; `receive from timeout r 50`
    after the reply has come gives `Ok` of it at once. When the place is let go after
    `Err Timeout` and the run ends, no block is alive that the program did not keep.
15. **AC-15 (no channels)**: `new channel`, `new bounded channel 4`, `send 1 through ch` and a
    signature that writes `Channel` each stop the build, with a message that shows the form with
    an agent. `receive from timeout` of anything that is not a place of a reply does not build.
    No source of the prelude or of the runtime has an entry or a type for a channel, and the
    cases of `tests/` hold none but the cases of this point.
16. **AC-16 (a stopped agent is said, and at once)**: given an agent busy with a step of
    200 ms and a second message `r2 = send m2 to ag` that waits behind it, when another line
    stops the agent 20 ms later while the program waits in `receive from timeout r2 5000`, then
    it gives `Err Stopped` less than 100 ms after the `stop`. The place of the first message
    gives `Ok` of its reply. On `r2` after that: `receive from timeout r2 0` gives
    `Err Stopped`, `try receive from r2` gives `Nothing`, and `receive from r2` stops the
    program with a message that has the line of the `receive` and says the agent was stopped
    before it replied. A message sent to an agent already stopped gives `Err Stopped` at once.
    On a place that waits, `receive from timeout r 0` gives `Err Timeout`. `ChanErr` is in no
    source of the compiler, of the prelude or of the runtime.

## Deviations of the installed compiler
Checked on 1.1.68, 2026-12-13. The text above is the rule; these are the places where the
compiler does not follow it.
- Points 2 and 3 as written on 2026-12-22 are not built: an agent has one queue of replies,
  `receive from` takes an agent, `ask` has a box of its own, and a reply that nobody took is
  given to whoever takes next (the report of 2026-12-22 on `ask int with timeout`: asked 1, given
  3).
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
- 2026-12-22 (the owner): every message has its own place for its reply. `send` gives that
  place, `receive from` and `try receive from` take from it, and `ask` is the two together. The
  queue of replies of an agent is gone from the rule, and `receive from <agent>` no longer
  builds. Why: a reply was matched to its message by order alone, so a reply that came after its
  asker stopped waiting was given to the next question, with no message. Not chosen: a time limit
  on `ask` alone (it leaves two ways for a reply to reach who asked, and leaves the queue as it
  is); the runtime numbering the questions with no change of the text (who "the asker" is cannot
  be said for parallel lines); a limit inside the agent only (an agent that hangs then hangs
  whoever asks).
- 2026-12-22 (the owner): the language has no channel, and `receive from timeout` waits for a
  reply (point 3, point 5, AC-14, AC-15). Why: a channel gives nothing that an agent does not
  give; it came from the languages of channels (CSP, Go) beside the model of agents the language
  chose, and in this repository nothing used one but its own tests. The one idea kept is the wait
  with a limit of time, which a reply lacked: without it a limit was a loop of `try receive from`
  and a pause in every program. Not chosen: both forms kept (two ways for one thing); channels
  kept and the limit added to a reply too (the same, and the limit would have two homes). - 2026-12-22, checked on 1.1.68.171: a `mut` name sent to an agent and used after builds, and the
  sender has its own (`mut x = 5`, `send x to ag`, `x = x + 1`, `echo x` prints 6). The deviation
  that said the build stops there left this text, and so did the name of the error it gave.
- 2026-12-22 (the owner): a place is waiting, answered or closed, and every form reads that one
  fact; `receive from timeout` wakes when the agent stops and gives `Err Stopped`; the type of
  its error is `ReplyErr = Timeout | Stopped`, and `ChanErr` left the language (points 2, 3 and
  4, AC-16). Why: "the reply will never come" was no fact, so each form said it its own way
  (the program stopped, `Nothing`, `Timeout` after the whole time), and a library that promises
  to say "agent stopped" at once could only ask every millisecond. The name changes now because
  it named a thing the language no longer has, and after 1.2.0 a change of name breaks the
  programs of others. Not chosen: `Stopped` added to the form with a limit alone, as a case of
  it (the fact would have no home, and the next form to need it would guess again);
  `receive from` and `ask` giving a `Result` (every `ask` of every program would change for a
  rare case; who handles it writes the form with a limit); `try receive from` giving the cause
  (it is the short form of "is a reply there now", and a limit of 0 says the cause).
