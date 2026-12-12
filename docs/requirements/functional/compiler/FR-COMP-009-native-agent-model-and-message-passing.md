---
id: FR-COMP-009
title: Native Agent Model (`agent`, `send ... to`, `receive from`, `try receive from`, `stop`) and Retirement of Legacy `spawn`/`join`
status: implemented
priority: must
created: 2026-10-22
updated: 2026-10-30
depends_on:
  - FR-COMP-001
  - FR-COMP-002
  - FR-COMP-008
verified_by: [TS-COMP-009]
---
# FR-COMP-009 — Native Agent Model (`agent`, `send ... to`, `receive from`, `try receive from`, `stop`) and Retirement of Legacy `spawn`/`join`

## Statement
The Ridgun language and `ridgunc` / `stable` toolchain SHALL replace legacy unstructured `spawn`/`join` thread primitives with a native, strongly-typed **Agent Model** built directly on standard Ridgun functions (`fn ::` and `op ::`) and deterministic `RMM1`/`RMM2` memory management:

1. **Zero Boilerplate Agent Creation (`agent`)**:
   - Any standard Ridgun function or operator (`fn ::` or `op ::`) MAY be instantiated as an autonomous agent without introducing special declaration headers:
     - **Stateless Agent (`ag = agent fn`)**: Given `fn :: M1 ... Mn => R`, `agent fn` creates an agent with an input mailbox of type `(M1, ..., Mn)` (or `M1` when $n = 1$) and an output mailbox of type `R`.
     - **Stateful Agent (`ag = agent fn init_state`)**: Given a state-transition function `fn :: S M => S` or `fn :: S M => S R` and an initial state `init_state :: S`, `agent fn init_state` creates an isolated stateful agent initialized with `init_state`.
       - When `fn :: S M => S`, each processed message transitions the internal state `s' = fn s msg`, deterministically releases the previous state `s` (`RMM1`/`RMM2`), and enqueues `s'` in the agent's output queue.
       - When `fn :: S M => S R` (a 2-element tuple/sequence return type where the first component is `S` and the second is `R`), each processed message transitions the internal state to `s'`, deterministically releases the previous state `s` (`RMM1`/`RMM2`), and enqueues the response `r :: R` in the agent's output queue.
       - The form SHALL be decided from the step's signature, not from the run-time shape of the state or the result: a state that is a 2-element list or a 2-tuple SHALL NOT change how the result is read. For every step (a named function, a lambda, a function passed as a value, a step whose type is a variable where it is given to `agent`), the form SHALL be decided from its type when the agent is created: from the step's own type first (`S M => S` gives the state, `S M => S R` gives (state, reply), whatever `S` is), then from the state the agent keeps. A step whose type gives neither form SHALL NOT build, and the error SHALL say what the agent keeps and what the step gives. No rule SHALL read the form at run time (up to 1.1.66 a step of a variable type, and a step of neither form, were read by the shape of the old state; FINDINGS B31).

2. **Asynchronous Message Sending (`send ... to`) & Synchronous Request-Reply (`ask`)**:
   - `send <msg> to <agent>` (and multi-argument `send <arg1> <arg2> ... to <agent>`, which packs the arguments into a tuple message) SHALL immediately dispatch the message to `<agent>` in the background without blocking the caller, and may be used either as a standalone statement (`send x to ag`) or bound (`_ = send x to ag`).
   - `ask <agent> <msg...>` (Akka prefix style) and `ask <msg...> to <agent>` (Ridgun `to` style) SHALL perform a synchronous request-reply on `<agent>`, returning the typed response `R` directly.

3. **Blocking and Non-Blocking Response Retrieval (`receive from` & `try receive from`)**:
   - `receive from <agent>` SHALL await completion of the oldest in-flight job and return the next response `R` from `<agent>`'s output mailbox in FIFO order.
   - `try receive from <agent>` SHALL poll `<agent>`'s oldest in-flight job or output mailbox without blocking and return `Some r` (`Maybe R`) if a response is ready or `Nothing` if still running or empty.

4. **Deterministic Lifecycle & Cleanup (`stop` & `agent alive`)**:
   - `stop <agent>` (usable as a standalone statement or expression) SHALL terminate `<agent>`, close its mailboxes, and deterministically release its held state and queued values via `RMM1`/`RMM2`.
   - `agent alive <agent>` SHALL return `True` (`Bool`) while the agent is active and `False` after `stop <agent>`.

5. **Type Representation (`Agent`) & Retirement of `spawn`/`join`, `global ::`, `context ::`, `shared ::`, and `atomic`**:
   - Type signatures SHALL support `Agent` (both unparameterized `Agent` and parameterized `Agent In Out` / `(Agent In Out)`).
   - The type of an agent holds what it takes, what it gives and what it keeps: `(Agent In Out S)`, where `S` is the state of a stateful agent and `()` for an agent made without one. Written `Agent In Out`, the type says nothing of what the agent keeps and holds an agent that keeps anything; `agent state` of such an agent does not build. `agent state <ag>` has the type `S` (1.1.66, FINDINGS A179: up to 1.1.65 it had the type of the replies).
   - Legacy unstructured `spawn` and `join` built-ins, as well as global/scoped state constructs (`global ::`, `context ::`, `shared ::`, `atomic`, and user `with <ctx> = <val> do`), SHALL be removed from the language, documentation, harnesses, and books in favor of explicit parameters, `||` / `||map` / `||filter` (for structured dataflow parallelism), and `agent` (for decoupled stateful/service processes).

6. **True Background Concurrent Execution (`b_id 57` `async_spawn`, `b_id 58` `async_poll`, `b_id 59` `async_await`) & Smart Compile-Time Strategy Selection**:
   - Both **stateless (`agent fn`, status `3`)** and **stateful (`agent fn init_state`, status `2`)** agents SHALL dispatch their handlers asynchronously in the background via `b_id 57` (`async_spawn`) immediately when `send ... to ag` is called, returning in ~0 ms without blocking the sender even when the handler sleeps (`sys sleep ms`) or executes heavy CPU work.
   - `try receive from ag` SHALL poll the in-flight background job via `b_id 58` (`async_poll`) without blocking (`Nothing` while running, `Some r` when finished, transitioning stateful agent state `S -> S'` upon harvesting), and `receive from ag` SHALL await completion via `b_id 59` (`async_await` / `FUTEX_WAIT`).
   - Independent `||` DAG waves ($\ge 2$ heavy branches via `"__rg_par_eval__"`) and `||map` / `||filter` consult the static analyzer's 4-tier `RFnSummary` classification to select inline sequential execution vs multicore OS kernel thread execution (`NCallBuiltin 54` / `56`).

7. **Fire-and-Forget Sink Agents (`agent sink`), the agent of a program (`idem ::`, FR-COMP-035), Observability & Shared Channel/Agent Descriptors (`v0.9.30`)**:
   - **Local Sink Agents (`agent sink`)**: `ag = agent sink step_fn [init_state] [, mailbox N drop|block] [, drain D]` creates a fire-and-forget sink agent that processes messages in FIFO order (`step_fn :: M => ()` for stateless sinks or `step_fn :: S M => S` for stateful sinks), releasing previous states via `RMM1`/`RMM2` without accumulating an output response queue.
   - **The one sink agent of a program (from 1.0.54, FR-COMP-035)**: an `idem ::` function without arguments whose body is `agent sink ...` gives the same agent to every caller; it is made at the first call and its messages are handled when `main` ends, the last one declared first. `agent :: <name> = sink ...` was removed in 1.0.54.
   - **Compile-Time One-Way Enforcement**: Calling `receive from`, `try receive from`, or `ask ... to` on a sink agent (`SinkAgent`) SHALL be rejected at compile time with a descriptive type error.
   - **Bounded Mailboxes & Observability Intrinsics**:
     - `mailbox N drop` caps pending messages at `N` and drops excess messages without blocking the sender, incrementing the dropped counter read by `agent dropped <ag> => Int`.
     - `mailbox N block` processes all messages in order without dropping.
     - `agent flush <ag> => ()` drains all in-flight and queued messages of `<ag>`, and `agent state <ag> => S` flushes and returns a snapshot of `<ag>`'s current internal state for deterministic testing.
     - `with agent <global_ag> = <replacement_ag> do <body>` was removed in 1.0.54 with `agent ::`: a test gives its spy agent to the function it tests.
   - **Shared `Channel` & `Agent` Descriptors**: Variables holding `Channel`, `Agent`, or `SinkAgent` descriptors MAY be passed across multiple `send ... to` or `send ... through` calls (fan-in/fan-out across worker agents) without triggering `ErrUseAfterSend`, while regular heap payloads sent through channels or to agents remain affine (`ErrUseAfterSend`).

## Rationale
- **Orthogonal Concurrency Model**: `||`, `||map`, and `||filter` solve scoped computational fork-join parallelism with compile-time DAG verification, while `agent` solves long-lived, decoupled service concurrency (HTTP/TCP connection handlers, session stores, state machines, actors) with isolated state and typed message queues.
- **Best of Erlang + Akka Typed + Native RMM**: Ridgun agents combine Erlang's true memory isolation and inline `receive from` ergonomics with Akka Typed's compile-time message type safety and Ridgun's zero-GC deterministic `RMM1`/`RMM2` state reclamation.

## Acceptance Criteria
1. **AC-1 (Stateless & Multi-Argument Agents)**: Creating `ag = agent fn`, sending single or multi-argument messages via `send ... to ag`, and collecting results via `receive from ag` returns the exact computed outputs in FIFO order.
2. **AC-2 (Stateful Agents `S M => S` and `S M => S R`)**: Creating `ag = agent fn init_state` preserves and updates isolated state across multiple messages without locks or memory leaks, supporting both `S M => S` (counter) and `S M => S R` (persistent HTTP/session handler returning new state + response).
3. **AC-3 (Non-Blocking `try receive from` and `stop` / `agent alive`)**: `try receive from ag` returns `Nothing` when no response is queued and `Some r` when ready; `stop ag` transitions `agent alive ag` from `True` to `False` and frees the agent's state.
4. **AC-4 (Retirement of `spawn`/`join`)**: `spawn` and `join` are removed from the compiler, harnesses, and all 7 book editions (`docs/book/`).
5. **AC-5 (Smart Compile-Time Strategy Selection & Persistent Worker Pool)**: `compiler.ridgun` automatically selects lightweight green execution (`StratInlineSequential`) for trivial functions and multicore OS thread execution (`SYS_clone`, `NCallBuiltin 54`/`56`) for heavy/recursive `agent`s, `||` DAG waves, and `||map`/`||filter`, backed by a persistent `futex` worker thread pool that reuses spawned OS worker threads across batches without repeated stack teardown. The pool lives in the runtime (`src/main/runtime/core/agents.ll` and `threads.ll`, ADR-0014); the old x86-64 runtime keeps its own until the encoder moves to the IR runtime (TASK-0096). Measured with the Vonkeep benchmark: 16 units of small-text work, one thread 723 ms, four agents 184 ms. A worker is idle before it wakes the waiter of its job, so a caller that asks again at once finds it and starts no other thread; a job posted meanwhile waits in the box and runs next. A stack of a thread is sparse: the system backs it with small pages (`__rg_pal_sparse`, MADV_NOHUGEPAGE on Linux), so a stack makes resident only the pages it touches (1.1.55, FINDINGS A159: an agent with a recursive step asked 50 000 times started three threads and peaked at 24 MB; now one thread and 5.4 MB). Not chosen: smaller stacks, since 64 MiB is the depth a recursive step may reach; huge pages off for the whole process, since the heap fills its pages as it cuts blocks from them.
6. **AC-6 (Sink Agents `agent sink`, the agent of an `idem ::` function, and Shared Descriptors; `agent ::` and `with agent` removed in 1.0.54)**: Local `agent sink` and the agent of an `idem ::` function process fire-and-forget messages without accumulating output queues, enforce `mailbox N drop` (`agent dropped`), support `agent flush`, `agent state`, reject `receive from`/`try receive from`/`ask` at compile time, and allow `Channel`/`Agent` descriptors to be shared across multiple worker agents without false-positive `UseAfterChannelSendError`.
