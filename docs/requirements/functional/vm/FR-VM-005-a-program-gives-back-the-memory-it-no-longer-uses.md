---
id: FR-VM-005
title: A program gives back to the system the memory it no longer uses
status: approved
priority: must
created: 2026-12-21
updated: 2026-12-21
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
2. **Not at every free.** Asking the system for memory costs far more than taking a free block.
   So a thread keeps a *reserve* of unused memory and takes from it first. The reserve of a thread
   is at most the larger of one chunk of the allocator and a quarter of the live memory of that
   thread. With a quarter, a program whose live memory moves by less than a quarter of itself
   asks the system for nothing, and what it holds unused is never more than a fifth of what the
   system counts for it.
3. **When it is given back.** At two moments, and at no other:
   - when a thread frees a region and its unused memory is then above its reserve: the regions
     above the reserve go back, the ones unused the longest first;
   - when a thread is about to wait with no work (for a message, a lock, a time, an input): its
     unused memory above one chunk goes back before it waits.
   So a server that has passed a peak and waits for its next request holds what it uses, not what
   it once used.
4. **Every thread.** The rule holds for the memory of each thread, and for a block freed by a
   thread other than the one that made it. When a thread ends, all its unused memory goes back.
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
  and then waits for an input, when its resident memory is read while it waits, then it is at most
  its resident memory before the peak plus one chunk.
- **AC-2 (small blocks too).** The same with 1 GB of records of 48 bytes kept in a list, then
  dropped: at most its resident memory before the peak plus one chunk, plus a quarter of what is
  still live.
- **AC-3 (a server after a peak).** Given an agent that answers requests, when it answers one that
  needs 512 MB and then a thousand that need 1 MB each, then after the thousand its resident
  memory is at most twice what a run of only the thousand small ones holds.
- **AC-4 (freed by another thread).** The peak of AC-1 made by one thread and dropped by another
  goes back the same.
- **AC-5 (level use asks nothing).** Given a loop that makes and drops a block of 1 MiB a million
  times, and one that makes and drops a million texts of 16 bytes, when the calls of the system
  for memory are counted after the first thousand rounds, then there are none.
- **AC-6 (no slower).** The loops of FR-VM-004 AC-8 and the group `tests/cases/perf` take at most
  1.05 times their time before this requirement, same run.
- **AC-7 (sawtooth).** Given a program whose live memory goes ten times from 100 MB to 1 GB and
  back, when its calls of the system for memory are counted, then they grow with the memory given
  back, not with the number of blocks: at most one call for each region.
- **AC-8 (same results).** Every group of the gate gives the outputs it gave.
- **AC-9 (WebAssembly).** The cases run on wasm32 with the outputs of today; no bound on memory is
  asked there.

## Constraints
- No thread of its own for this, and no timer: a program with one thread stays a program with one
  thread. The two moments of point 3 are enough.
- The heap of a thread stays without a lock (FR-COMP-047 point 15).
- No number in the code without its reason beside it; the two numbers here (one chunk, a quarter)
  are in one place.

## Out of scope
- Giving the addresses themselves back, and moving live blocks to empty a region.
- A way for a program to set the reserve. One can be added later without breaking a program.
- ADR-0049 (experimental, not approved): nothing here depends on it.

## Rationale
- Why not at every free: a loop that makes and drops one large block would call the system twice a
  round.
- Why not after a time: it needs a clock read on the quick way or a thread that wakes. The moment
  a thread waits is the moment its memory is of no use to it, and costs nothing while it works.
- Why a reserve that follows the live memory: a fixed one is too large for a small program and too
  small for a large one that moves a tenth of its memory each second.
