---
id: FR-VM-005
title: A program gives back to the system the memory it no longer uses
status: approved
priority: must
created: 2026-12-21
updated: 2026-12-27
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
   with it, and only what it has stopped using goes back. One chunk of the allocator always stays:
   the run the thread is cutting small blocks from and the free memory beside it are a chunk in
   all, counted together and never one beside the other.
   "A while" is counted with no clock on the quick way, in two ways (point 3): by the work of the
   thread, and by the time a thread waits with nothing to do.
3. **When it is given back.** At two moments, and at no other:
   - **At the end of a period of work.** A *period* of a thread ends when it has asked for as
     many bytes as it held when the period began, or when its waits since the period began add
     up to the grace, whichever comes first. What a period did not need goes back at its end,
     and that is an amount, not a list of regions: of the free memory of each unit (point 9),
     the least that was free at any moment of the period. That many bytes of that unit go back,
     those free the longest first; a stretch larger than what is left to give is cut in halves,
     and the half a request would take first stays. A cut or a join inside the period changes
     nothing in the amount. So a loop that makes and drops the same memory at each round gives
     nothing back and takes no page twice: at some moment of every period none of it is free.
     So does a loop that uses two sizes by turns, a large block and then as much in small ones:
     each is counted with its unit, and each was all in use at some moment. And a thread that
     has passed a peak and goes on with smaller work gives back, one period later, all that the
     smaller work leaves free at every moment, though it cuts its blocks from the memory of the
     peak and joins them to it again at each round. So does a thread that, after a peak, gets a small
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
   **What the threads alive cost** (the owner, 2026-12-27). Since a thread that waits keeps up to
   one chunk (point 3), a program keeps unused at most one chunk for each thread it has alive,
   and its workers live a grace past their last call (design 16, *Workers*). So a program with
   more agents at work than processors, each called again within that grace, holds more memory
   than one whose workers end at once, and makes no thread for each turn in exchange. That cost
   is accepted: it has a bound, the threads alive and a chunk each, and it does not grow with
   time. AC-19 and AC-20.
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
9. **Unused memory serves a request of any size.** The unused memory of a thread is kept in
   *stretches*: 2^k bytes at an address that is a multiple of 2^k. Where a stretch is asked for
   and none of its size is free, a larger one is cut in two halves; two free halves are joined
   at once into the stretch they were cut from. So memory freed as blocks of one size serves
   blocks of another, larger or smaller, and a thread asks the system for memory only when no
   free stretch that it may cut covers the request. A request that is no power of two takes the
   2^k of addresses that covers it: the end it never writes is no memory of the program (the
   system counts the pages written), and `with region` counts the bytes asked. Four rules go
   with it:
   - **The age of a stretch** is the last moment one of its bytes was in a block. The two halves
     of a stretch cut keep its age; a stretch joined has the age of its younger half, never the
     hour of the join. The age says which stretch a request may cut (below) and which bytes go
     back first; it does not say how many go back: that is the amount of point 3. Bytes that
     change unit by a cut or a join (below) take with them what was not needed of them: the
     unit they leave never counts more than it has, the unit they come to counts them as not
     needed only so far as they were, and what was needed at some moment is in no amount.
   - **The unit of a stretch** is the size of the largest block that was let go in it. The two
     halves of a stretch cut have its unit, or their own size where that is smaller; a stretch
     joined has the larger unit of its halves.
   - **A request smaller than the unit waits.** A request of the unit's size or more takes or
     cuts a free stretch at once. A request smaller than the unit cuts the stretch only when the
     thread has asked, since the age of the stretch, for as many bytes as the unit. This is
     point 2 for one block, with the measure of the period: a block that a thread takes and
     drops by turns is found whole at its next turn, whatever smaller blocks were made between,
     and blocks of one size dropped together and joined are taken again one by one with no
     wait. The price, said here so that it is no silent limit: a thread that drops a block and
     then makes only smaller ones holds, until the block has waited, at most that one block
     more than it uses; the block then goes back by point 3 or is cut.
   - **Which one.** Of the free stretches of one size and one unit, the one freed last is given
     whole (its pages are the ones just written) and the one freed first is cut. So one look at
     a size and a unit says whether any stretch of them may be cut: if the oldest is too young,
     all are. A request looks at the sizes from its own up, the smallest first.
10. **Small blocks that wait are at most a quarter.** A small block freed in a run that is no
   longer being cut waits until its run is swept; then it is in the list of its class and is
   given again. A thread whose runs hold more than one chunk sweeps them, before it takes a new
   run, when more than a quarter of the bytes cut from them are free and wait. The share is
   counted in bytes, and the two sums are kept by the thread: taking a run walks no list of
   runs.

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
- **AC-14 (another size).** Given a thread that makes 256 MB of blocks of 64 KiB, drops them all
  and, with no wait, makes 256 MB of blocks of 1 MiB, when its resident memory is read at its
  highest, then it is at most what the blocks of 1 MiB alone hold plus one chunk. With the two
  sizes changed over: at most what the blocks of 64 KiB alone hold, plus one chunk and one
  block of 1 MiB.
- **AC-15 (a large block by turns among blocks that stay).** Given a loop that sixteen times
  makes a block of 32 MB, drops it and makes a thousand records that stay, when its resident
  memory is read at its highest, then it is at most one block of 32 MB, the records and one
  chunk; and after the second round no call of the system asks for the 32 MB. (.180 held
  51.7 MB; the first build of point 9, which cut the block for the records, held 76 MB.)
- **AC-16 (blocks dropped together).** The program of AC-7 made of blocks of 1 MiB: its resident
  memory is never above its live memory at the peak plus one chunk.
- **AC-17 (small blocks that wait).** Given a thread that holds 1 GB of records of 48 bytes in a
  list and, a hundred times, drops one in ten of them and makes as many of the same size, when its
  resident memory is read at its highest, then it is at most 4/3 of its live bytes at that
  moment plus one chunk.
- **AC-18 (two sizes by turns).** Given a loop that sixteen times makes a block of 32 MB and drops
  it, then makes 32 MB of records of 48 bytes and drops them, when its calls of the system for
  memory are counted after the third round, then there are none: it asks for no memory and
  gives none back. Its resident memory is at most the block, the records and one chunk. (After
  the third and not the second: in the third round 1 MiB goes back, the half of a page of
  2 MiB of the system that no round needed, a period and a half after the first round. That is
  point 3 at work.)
- **AC-19 (threads kept).** Given forty agents on sixteen processors that each make texts and are
  called every 80 ms, when the peak of resident memory is read after each of many rounds, then
  it does not grow with the rounds, and it is at most the live data and one chunk for each
  thread alive.
- **AC-20 (threads that ended).** Given the same agents called further apart than the grace of a
  worker, when the peak of resident memory is read, then it is at most 163 840 KB: the workers
  have ended between the calls, and all their unused memory has gone back (point 4).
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
- What the allocator counts as held is what the system counts for the program. Where the system
  gives memory in pages of 2 MiB, new memory is taken in whole such pages, so that no byte the
  system counts is unknown to the count (FINDINGS E930).
- No number in the code without its reason beside it; the numbers here (one chunk, the grace
  of 100 ms, the quarter of point 10) are in one place, each with its measure.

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

- Why stretches of 2^k (point 9, 2026-12-25): before it a free region served only blocks of
  its own class, so a program that used one size and then another held both (FINDINGS E891: at
  the peak of a check of 12 800 sums, 158.7 of 202 MB were free runs). With a power of two at
  a multiple of its size, the other half of a stretch is found from its address alone: to cut
  and to join need no search and no list in order. Not chosen: free regions of any size kept
  in order of address (the lowest that covers is found by a walk or a tree at every free, and
  the heap of a thread has no such work on its quick way); a block cut to the pages that cover
  it (written and dropped by the executor: 20 000 rounds of one tensor of 40 KB held 560 MB).
- Why a unit and not the size of the stretch (point 9): free halves are joined at once, so a
  round of blocks of 1 MiB dropped together is one stretch of the whole round. A wait measured
  by the stretch would make the next round ask the system for all of it again. The unit is what
  the program takes by turns; it is data the stretch holds. Not chosen: no wait at all
  (a block of 32 MB taken by turns among records that stay was cut for the records and asked
  of the system again at each round: 76 MB against 51.7); the wait counted by the size of the
  stretch (the first form of the executor, right for one block and wrong after a join);
  joining only at the end of a period (blocks of 64 KiB dropped would not serve a block of
  1 MiB until then). Why as many bytes as the unit: with the future unknown, to wait for as
  much as the block is worth costs at most twice the best choice, and no rule without the
  future does better (to rent or to buy).
- Why a quarter (point 10): what waits is bounded by a quarter of what the runs have cut
  instead of a half, and the sweep reads at most four block heads for a block given again
  instead of two, against a page of the system for every 4 KiB not given again (point 2). Not
  chosen: a half (the number before 2026-12-25, held as much waiting as live); an eighth (the
  work doubles again and the bound moves only from 4/3 to 8/7). Its measure, from the executor,
  with the stretches: the check of 12 800 sums peaks at 168.8 MB with a quarter and 204.4 with
  a half; of 12 800 names, 86.5 and 102.0. The time is owed and goes here.
- Why an amount and not the regions left untouched (point 3, 2026-12-26): free halves are joined
  at once (point 9), so a round that takes one block of 1 MiB cuts it from the stretch of a
  past peak and joins it again at each turn, and the whole stretch is as young as the round.
  No region was "free for a whole period", and a quarter of the peak stayed for as long as the
  round went on (the executor's measure with the runtime alone: 400 blocks of 1 MiB let go,
  then 6 400 rounds of one; 33 792 KB held at the end, 32 768 of them unused, where 1.1.68.180
  held 5 120). The least that was free during the period is what the period could have done
  without, whatever was cut and joined in it; it is one number that the allocator keeps as it
  takes and frees a stretch. Proposed by the executor; the same program then holds 4 096 KB.
  Not chosen: the age of a joined stretch as that of its older half (a block just let go and
  joined to an old half would go back at once, and be asked again at the next round); joining
  only at the end of a period (as above: blocks of 64 KiB dropped would not serve a block of
  1 MiB until then); an age kept for each half under a joined stretch (a tree in every
  stretch, which is the stretch not joined).
- Why the amount is counted for each unit and not once for the thread (the requirements
  session's, by reasoning; AC-18 is its measure): one amount is right only where any free
  byte serves any request. Point 9 says it does not: a request smaller than the unit of a
  stretch waits before it cuts it, so that a block taken by turns is found whole. A loop that
  makes a block of 32 MB, drops it, and then makes and drops as much in records has 32 MB free
  at every moment, the block's or the records'; one amount would give 32 MB back at each
  period, and the next round would take them again from the system. The unit is the line the
  allocator itself draws between memory that serves one kind of request and memory that
  serves another, so need is counted on each side of it. A unit is a power of two, so the
  amounts are as many as the sizes of stretches, three numbers each (free now, and the least
  of the two periods that overlap). Its measure, from the executor with the runtime alone:
  in the loop of AC-18, pages of 2 MiB asked of the system in each round from the fourth on,
  16 with one amount and 0 with one for each unit. Its price: two blocks taken and let go a
  million times with nothing written in them take 782.7 M instructions for 756.4 at 40 000
  bytes and 871.7 for 836.9 at 1 MiB, and the same at 48 bytes; inside AC-6. Not chosen: one
  amount (above, and measured); an amount for each size of stretch (a cut or a join would move bytes between
  them at every block, and the amount would again say nothing).
- Points 9 and 10 are the requirements session's, by the owner's order that the inner rules of
  speed and memory are decided there (2026-12-20).

## History
- 2026-12-27: point 4, *what the threads alive cost*; AC-19 and AC-20 (FINDINGS E844). Since
  1.1.68.189 a worker lives 100 ms past its last call, so that agents that take turns make no
  thread for each turn; the case of forty agents on sixteen processors then held 185 MB where
  1.1.68.188 held 125, over its bound of 163 840 KB (the executor's counts). The owner was asked
  whether a program with more agents at work than processors may hold more memory in exchange
  for making no thread for each turn, and answered: "Sí, lo acepto". The one case becomes two:
  threads that ended keep the old bound; threads kept are bound by the rule and must not grow
  with the rounds. Not chosen: a worker beyond the processors gives back at once all it does not
  use (written and measured in two forms: 20 % more processor time for agents that take turns);
  keeping the bound and making the heaps belong to the processors before 1.1.69.0 (large work in
  the runtime; it is design 17 L11, the list of 1.4.0).
- 2026-12-26: what goes back at the end of a period is an amount, the least that was free in it,
  counted for each unit (point 3; the age bullet of point 9); what the chunk is (point 2); new
  memory in whole pages of the system (Constraints); AC-18. Found by the gate of 1.1.68.186,
  which failed AC-2, AC-3 and AC-12 as cases (FINDINGS E930 and the row of this fault). The
  amount is the executor's proposal; that it is counted for each unit is the requirements
  session's. ASSUMPTIONS A227 stays as decided for the age of a joined stretch; the age no
  longer says how much goes back.
- 2026-12-25: points 9 and 10, AC-14 to AC-17 (FINDINGS E891; ASSUMPTIONS A227 decided: the age
  of a joined stretch is that of its younger half). The reasons and what was not chosen are in
  the Rationale.
- 2026-12-25 (later), three corrections from the executor's reading of points 9 and 10. One
  look is exact for a size and a unit, not for a size: of two free stretches of 16 MiB, the
  older one block just let go and the younger sixteen blocks of 1 MiB joined, a request of
  1 MiB may cut the younger at once, and a look at the oldest of the size said wait. The first
  text of point 10 named 16 MiB and a walk over the runs: both were read by the requirements
  session in the allocator of 1.1.68.179 and were gone in 1.1.68.180 (FINDINGS E844); the
  number is one chunk. The share did count blocks and counts bytes from 1.1.68.181.
- 2026-12-22: points 2 and 3 written again from the measure of the first build (FINDINGS E613);
  AC-1 reads after the grace; AC-7 asks for no call after the second time; AC-10, AC-11 and AC-12
  added. By the requirements session: the header of this requirement says its bounds are changed
  by their measure.
- 2026-12-22 (later): a period also ends when the waits of the thread add up to the grace (a thread with small work every few milliseconds after a peak gave nothing back: found in the build, reported by the executor); the limit of small blocks freed for a thread that has ended is said in point 4; AC-13.
