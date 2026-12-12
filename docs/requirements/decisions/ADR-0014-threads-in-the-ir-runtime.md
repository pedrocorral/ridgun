---
id: ADR-0014
title: Threads live in the IR runtime: the runtime owns the worker pool, the PAL gives threads and futexes, shared state is made safe inside the runtime
status: accepted
date: 2026-11-16
supersedes: []
affects: [ADR-0013, ADR-0008, FR-COMP-009, FR-COMP-001, FR-COMP-026, TASK-0096, src/main/runtime/core/agents.ll, src/main/runtime/core/heap.ll, src/main/runtime/core/value.ll, src/main/runtime/pal/linux-x86_64.ll, src/main/ridgun/lib/back/gen/llvm.ridgun, src/main/ridgun/lib/back/gen/x86_64.ridgun]
---
# ADR-0014 — Threads in the IR runtime

## Context
ADR-0013 (rule 2) says the IR runtime gets threads from atomics plus a small `clone` in the Linux PAL. Reading both runtimes (2026-11-16) shows what that means in practice:

- The IR runtime is single-threaded. `agents.ll` runs a job when it is spawned; `heap.ll` has one bump pointer and one set of free lists; reference counts are plain `add`/`sub` (`value.ll`, three places); channel operations take no lock.
- The old x86-64 runtime has the threads: a pool of 8 worker slots (state at a fixed address, `futex` to sleep and wake), a sharded allocator (TASK-0024), work for `||map`, `||filter`, `||` waves and agents (FR-COMP-009 AC-5).
- The LLVM backend does part of the work itself in generated helpers: the channel spin lock (`__rg_chan_lock`), the thread-tagged replies (`gettid`), and `__rg_builtin_job_spawn`, which reads the old pool's state at the fixed address 4288300. With the IR runtime that address is not a pool: the helper waits for a free slot forever (the four agent cases time out for this reason).

So threads are split across the runtime and the backends, and the backends know the old runtime's memory. That is the same drift ADR-0013 removes.

## Options considered
1. Keep the thread code in each backend's helpers and give the IR runtime the pool state at the same address. Keeps the duplication; ARM64, Windows and the pure encoder would each repeat it.
2. The runtime owns everything about threads; backends call runtime builtins only. One source, one place to test; the PAL gives the system part.
3. Run every job on the calling thread (what the IR runtime does today). Correct for results, but FR-COMP-009 AC-5 asks for multicore execution.

## Decision
Option 2, in steps. The principles:

1. **The runtime owns the pool and the jobs.** Builtins 57 (spawn), 58 (poll), 59 (await), 96-99 (thread id, tagged send and receive), 51 (receive with timeout) and the channel builtins 1, 32, 33, 35, 50 are complete in the runtime. The backends call them and carry no thread code, no lock and no fixed address. A pool of up to 8 persistent workers starts at the first job; a job started from a worker, or while every slot is busy, runs on the calling thread (what the old runtime does for workers), so no wait can deadlock the pool.
2. **PAL interface (ADR-0008).** `__rg_pal_thread_spawn(entry, arg)` gives a thread (a stack of its own, the thread pointer set), `__rg_pal_thread_id()`, `__rg_pal_futex_wait(address, expected, timeout_ns)`, `__rg_pal_futex_wake(address, count)`, `__rg_pal_yield()`. The Linux PAL implements them with `clone`, `futex`, `sched_yield` and the thread register (`fs` on x86-64). wasm32 answers `-ENOSYS` to spawn: the runtime then runs every job on the calling thread, as today (ADR-0011).
3. **Reference counts are atomic once there is a second thread.** One global flag, set before the first worker starts, picks the form of every count update (`atomicrmw` or plain). Single-thread programs pay one predictable branch. All updates go through two functions, so this is one change.
4. **The allocator is sharded by thread.** Each thread has its own free lists and bump region (thread-local data through the thread register; on a single-thread target it is one set). A block goes back to the shard that made it: a block freed by another thread goes on the remote list of its owner (see "Change of 2026-12-01" below). Chunks come from the PAL (`mmap`, thread safe). No lock on the fast path.
5. **Channels, jobs and the pool are guarded by locks in the runtime** (spin a few times, then `futex_wait`), with the thread-tagged reply semantics of the contract (`runtime_contract.md` §5.5) unchanged.
6. **Order of work.** (a) The backend stops calling the pool at a fixed address and calls builtin 57: jobs run synchronously on the IR runtime (correct, not parallel): the six cases that wait on agents pass. (b) Thread-safe counts, allocator and channels, with the PAL thread interface, tested by themselves with the flag forced on. (c) The pool: parallel jobs, `||map`, `||filter`. (d) The builtins that need a timeout (51).

## Consequences
- **Tests (each step, run many times to show races):** counts shared by workers (a list read by many threads), allocator stress (allocate, send, free on another thread; sum checked, no growth after a million rounds), channels (several producers and consumers: no item lost, none twice, FIFO per producer), jobs (results in order, nested jobs, a worker that raises an error), the program ends while workers sleep, leak counters (`live`, `freed`) equal at the end, and the timing proposal `perf/parallel_agents_not_slower`.
- **Requirements to update:** FR-COMP-009 (AC-5 names `x86_64.ridgun` as the pool's home: it moves to the runtime), runtime contract §5.5 and §7.
- **Code to update:** `agents.ll`, `heap.ll`, `value.ll`, `pal/linux-x86_64.ll`, `pal/wasm32.ll` (stubs); `llvm.ridgun` loses `__rg_chan_lock*`, `__rg_builtin_gettid`, `__rg_builtin_job_spawn` and the tagged-reply helpers; `x86_64.ridgun` loses the pool and the locks when the encoder moves to the IR runtime.
- **Risk:** the allocator and counts are the hardest part to get right and the hardest to see failing. The flag keeps single-thread programs on the proven plain path, and every step must pass the whole suite with the flag on and off.

## Change of 2026-12-01 (1.0.101): a block goes back to the thread that made it
**Why.** Decision 4 said that a block freed by another thread joins the free lists of the freeing thread. That is wrong when the flow of blocks has one direction. An agent that answers a new text at each message makes its blocks in its own shard, and the caller frees them in the caller's shard. The caller never asks for blocks of that size, and the agent never sees them again: it cuts new memory for every answer. Vonkeep item 16 (2026-11-30) measured it: a server whose writer agent keeps pages of changing size grew without limit. The reproducer `agentmem` grew by 8 KB at each answer of 5 to 11 KB, by 2.3 KB at each answer of 1.1 to 3.8 KB, and an agent that kept a text of 70 to 12 004 bytes as its state reached 274 MB after 40 000 messages. The same functions called on one thread stayed at 8 MB. Compilers 1.0.96, 1.0.97, 1.0.98 and 1.0.100 were measured and all show it: it is not a result of ADR-0022.

**What the allocator does now (`heap.ll`).**
- A large block (above 4 KiB) carries the slot of the thread that made it in its class word, at bit 16 and up. A small block has its owner in the header of its run (word 4), as before.
- A thread that frees a block of another thread pushes it on the **remote list** of the owner: one compare and exchange, with the second word of the block as the link. Small blocks still go first through the ring of the freeing thread and are counted by their run, as before. Only a small block of a run that is "kept by the lists" (mode 1) goes on the remote list.
- The owner takes its whole remote list with one exchange, and puts each block in the free list of its class. It does this only when it would otherwise cut new memory: in the slow path of small blocks (the run is full), and for a large block when its free list is empty. The fast paths are unchanged.
- No block is seen twice: other threads only push, and only the owner empties the list. That is why a plain compare and exchange is enough (the ABA case of a lock-free stack needs a pop of one item, and there is none).

**Options not taken.**
- A lock on the free lists of each shard: every free from the owner would take the lock too, and the fast path would cost an atomic operation for all programs.
- Give a freed block to the freeing thread (as before) and rebalance the shards from time to time: the memory would still grow between two rebalances, and the rule of when to rebalance has no good answer for a flow of blocks in one direction.
- One shared list per class for all threads: every allocation and free would contend on it (four agents used five times the CPU of one when two threads wrote the same cache line, ADR-0022).

**Tests.** `tests/runtime/threads.ll` test TA (four threads free 64 large blocks of the main thread at once, 200 rounds; every new block must be one the main thread made before; it fails with the allocator of 1.0.100). Cases `agents/large_texts_answered_by_an_agent_are_given_again`, `agents/texts_grown_by_an_agent_and_freed_by_the_caller_are_given_again` and `agents/a_text_kept_as_the_state_of_an_agent_is_replaced_without_growth` (TS-COMP-009): 403, 106 and 274 MB with 1.0.100; under 20 MB with 1.0.101. Case `perf/large_texts_made_and_dropped_on_one_thread_reuse_their_blocks` is the neighbour: one thread keeps its memory and its time. It found that the first build of this change was 40% slower on one thread although the new code does not run there: the copy loop of a text had moved to another alignment. The runtime is now compiled with `-align-loops=64` (`build-linux-x86_64.sh`), and the two allocators take the same time.
