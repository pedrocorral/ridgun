---
id: FR-VM-005
title: A program gives back to the system the memory it no longer uses
status: approved
priority: must
created: 2026-12-21
updated: 2026-12-22
depends_on: []
verified_by: [TS-VM-005]
related: [ADR-0013, ADR-0022, FR-VM-004, FR-COMP-047]
---
# FR-VM-005 — A program gives back to the system the memory it no longer uses

The allocator of the runtime (`src/main/runtime/core/heap.ll`) is part of every program Ridgun
builds. Its first lines say: "Memory is never given back to the system." A freed block is used
again by the program, so nothing leaks; but the system goes on counting for the program the most
it ever held. A server that once needed 8 GB and now needs 200 MB holds 8 GB for as long as it
runs. This requirement ends that.

The owner decided it on 2026-12-21 ("soluciona ambos problemas"; the other is FR-COMP-049). The
bounds below are the requirements session's, set by reasoning; each is confirmed or changed by
its measure, and the measure is written beside the number.

Terms. *Live* memory is the bytes of the blocks the program holds. *Unused* memory is memory the
allocator took from the system that holds no live block and that the system still counts for the
program. A *region* is a part of the allocator's memory that can go back whole: a large block, or
a run of small blocks. *Given back* means the system no longer counts it for the program (its
resident memory goes down); the addresses may stay the program's.

## Statement
1. **A region with no live block can be given back.** A freed large block, and a run of small
   blocks in which every block is free. No region holds a mark that keeps it for ever: a run that
   has been swept can be given back like one that has not.
2. **Only memory that has not been needed for a while.** Asking the system for memory costs far
   more than taking a free block: about 1.6 microseconds for each page of 4 KiB that is taken
   again, 0.4 s for 1 GB (measured, FINDINGS E613). So memory that a thread uses by turns stays
   with it, and only what it has stopped using goes back. One chunk of the allocator always stays.
   "A while" is counted with no clock on the quick way, in two ways (point 3): by the work of the
   thread, and by the time a thread waits with nothing to do.
3. **When it is given back.** At two moments, and at no other:
   - **At the end of a period of work.** A *period* of a thread ends when it has asked for as
     many bytes as it held when the period began, or when its waits since the period began add
     up to the grace, whichever comes first. A region that held no live block at any moment
     of a period goes back at its end. So a loop that makes and drops the same memory at each
     round gives nothing back and takes no page twice: every region is used in every period. And
     a thread that has passed a peak and goes on with smaller work gives back, one period later,
     the regions that work no longer reaches. So does a thread that, after a peak, gets a small
     piece of work every few milliseconds: its waits add up, the period ends, and what the small
     work does not reach goes back, though no single wait reaches the grace and the bytes it
     asks for would take hours to reach the peak.
   - **When a thread has waited with no work for the *grace*.** A thread about to wait (for a
     message, a lock, a time, an input) that holds unused memory above one chunk puts a limit of
     100 ms on that wait. If work comes before the limit, nothing goes back. If none comes, its
     unused memory above one chunk goes back, and it waits on with no limit. A thread with
     nothing to give back waits as it does today. The reason of the number: a thread that gets
     work ten times a second or more never pays for taking memory again, and one that is idle
     holds its peak a tenth of a second longer.
   So a server that has passed a peak and waits for its next request holds what it uses, not what
   it once used; and a program that works by rounds does not pay for it.
   A thread that neither asks for memory nor waits keeps what it holds: nothing it does can tell
   that the memory is no longer needed. That is said here so that it is no silent limit.
4. **Every thread.** The rule holds for the memory of each thread. When a thread ends, all its
   unused memory goes back. A block freed by a thread other than the one that made it goes to the
   thread that made it, as today, and that thread gives it back by point 3 like any other. Where
   that thread has already waited past its grace, a large block is given back by the thread that
   frees it, before it hands the block over: at that moment no other thread can reach the block.
   So an agent that sleeps does not hold the answers its callers have dropped. Two things never
   happen: no thread is woken for memory, and no thread gives back memory that another thread
   can reach. Small blocks freed for a thread that sleeps stay in its runs until it has next
   worked and waited. Small blocks freed for a thread that has ended stay with its record until
   the record serves a new thread; there are as many records as the most threads alive at one
   time. Both are said here so that they are no silent limit.
5. **The quick way does not change.** Taking and freeing a block from the lists of a thread makes
   no call of the system and reads no clock. A program whose live memory stays level makes no call
   of the system for memory once it has reached that level, whatever it allocates and frees.
6. **Nothing changes in what a program means.** A region given back and taken again reads as
   zeros where the allocator promises zeros, and holds nothing of what it held. The quota of
   `with region` counts the bytes asked, as before.
7. **Targets.** Linux on x86-64 and every target whose system can take memory back. On
   WebAssembly the memory of a module cannot shrink; there the unused memory is used again and the
   rule of point 3 does nothing. That is said here so that it is no silent limit.
8. **One home.** The rule is in the allocator and the call of the system in the PAL. No stage of
   the compiler and no library knows of it.

## Acceptance criteria
- **AC-1 (a peak goes back).** Given a program that makes 1 GB of blocks of 1 MiB, drops them all
  and then waits for an input, when its resident memory is read after it has waited for longer
  than the grace, then it is at most its resident memory before the peak plus one chunk.
- **AC-2 (small blocks too).** The same with 1 GB of records of 48 bytes kept in a list, then
  dropped: the same bound, read after the grace.
- **AC-3 (a server after a peak).** Given an agent that answers requests, when it answers one that
  needs 512 MB and then a thousand that need 1 MB each, then after the thousand its resident
  memory is at most twice what a run of only the thousand small ones holds.
- **AC-4 (freed by another thread).** Given an agent that makes 1 GB of blocks of 1 MiB, hands
  them to its caller and waits for its next message, when the caller drops them a second later
  and the resident memory is read, then it is at most what it was before the peak plus one chunk.
  The same with the caller dropping them at once, read after the grace of the agent.
- **AC-5 (level use asks nothing).** Given a loop that makes and drops a block of 1 MiB a million
  times, and one that makes and drops a million texts of 16 bytes, when the calls of the system
  for memory are counted after the first thousand rounds, then there are none.
- **AC-6 (no slower).** The loops of FR-VM-004 AC-8 and the group `tests/cases/perf` take at most
  1.05 times their time before this requirement, same run.
- **AC-7 (sawtooth).** Given a program whose live memory goes ten times from 100 MB to 1 GB and
  back with no wait, when its calls of the system for memory are counted after the second time,
  then there are none: it asks for no memory and gives none back.
- **AC-10 (rounds).** `a_million_texts_made_and_dropped_five_rounds_leave_nothing` takes at most
  1.05 times its time before this requirement (128 ms; it took 205 ms with the first rule of
  point 2).
- **AC-11 (work within the grace).** Given an agent that answers a request needing 100 MB every
  50 ms, a hundred times, when its calls of the system for memory are counted after the first
  request, then there are none. With a second of nothing after the last request, its resident
  memory is then at most what it was before the first plus one chunk.
- **AC-12 (after a peak, no wait).** Given one thread that makes and drops 1 GB once and then, with
  no wait, makes and drops blocks of 1 MiB until it has asked for 4 GB more, then its resident
  memory at the end is at most what it was before the peak plus two chunks.
- **AC-13 (small work after a peak).** Given an agent that answers one request that needs 1 GB,
  and then one that needs 1 KB every 50 ms, when its resident memory is read one second after
  the large one, then it is at most what it was before the large one plus one chunk; and from
  then on it makes no call of the system for memory.
- **AC-8 (same results).** Every group of the gate gives the outputs it gave.
- **AC-9 (WebAssembly).** The cases run on wasm32 with the outputs of today; no bound on memory is
  asked there.

## Constraints
- No thread of its own for this, and no timer of its own: a program with one thread stays a
  program with one thread. The only time used is that of the waits a thread makes anyway: the
  limit put on one, and how long each lasted, read when the wait begins and when it ends, and
  only by a thread that holds unused memory above one chunk. Nothing on the quick way reads a
  clock.
- The heap of a thread stays without a lock (FR-COMP-047 point 15).
- No number in the code without its reason beside it; the two numbers here (one chunk, the grace
  of 100 ms) are in one place, each with its measure.

## Out of scope
- Giving the addresses themselves back, and moving live blocks to empty a region.
- A way for a program to set the grace. One can be added later without breaking a program.
- ADR-0049 (experimental, not approved): nothing here depends on it.

## Rationale
- Why not at every free: a loop that makes and drops one large block would call the system twice a
  round.
- Why not a clock: a clock read on the quick way costs at every block, and a thread that wakes to
  look is a second thread in every program. The limit of a wait is time that costs nothing: the
  thread was going to sleep in the system anyway.
- Why not at once when a thread waits: a server that gets a large request a few times a second
  would give its memory back and take it again at each one.
- Why a period is counted in bytes asked: a period as long as the thread is large is long enough
  for every region in use to be used, whatever the size of the program, and it needs no number.
- Not chosen, the first rule of this point (2026-12-21): a reserve of the larger of one chunk and
  a quarter of the live memory, and all above it given back at a free. A program that drops
  everything at each round has no live memory then, so its reserve was one chunk: it gave all
  back and took it again each round, 47 000 pages a round, and ran in 205 ms where it ran in 128
  (FINDINGS E613). AC-6 was right and the rule was wrong.

## History
- 2026-12-22: points 2 and 3 written again from the measure of the first build (FINDINGS E613);
  AC-1 reads after the grace; AC-7 asks for no call after the second time; AC-10, AC-11 and AC-12
  added. By the requirements session: the header of this requirement says its bounds are changed
  by their measure.
- 2026-12-22 (later): a period also ends when the waits of the thread add up to the grace (a thread with small work every few milliseconds after a peak gave nothing back: found in the build, reported by the executor); the limit of small blocks freed for a thread that has ended is said in point 4; AC-13.
