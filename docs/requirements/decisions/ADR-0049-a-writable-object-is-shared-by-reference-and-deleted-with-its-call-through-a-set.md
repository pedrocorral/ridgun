---
id: ADR-0049
title: A writable object is shared by reference and deleted with the call that defined it, through the set of what is deleted
status: proposed
date: 2026-12-17
supersedes: []
affects:
  - FR-COMP-002
  - FR-COMP-020
  - FR-COMP-037
  - FR-COMP-047
---
# ADR-0049 — A writable object is shared by reference and deleted with its call, through a set

**An experimental design. It is NOT ready to be implemented.** It must be checked first, and
nothing of it is built, in the compiler or anywhere else, until the owner says so. Its status
stays `proposed` until then. No requirement changes because of this text.

It is a direction, not a decision. The rules of "The direction" are the owner's (2026-12-16).
"What the analysis found" is the check of those rules case by case. The analysis is reasoning:
only the two facts of "Context" were run.

Words used here. An **object** is a value that can be written after it is made: a record with a
`mut` field (FR-COMP-037) or a tensor. A **call** is one run of a function or an operator. A
**holder** of an object is a name, a field or an element that refers to it.

## Context
FR-COMP-002 frees a value at a fixed point when the compiler sees who holds it (`RMM1`), and
counts the holders when it does not (`RMM2`). `RMM3` is reserved. Two facts, checked on the
installed compiler (1.1.68.155):
1. **An object put inside another is the same object.** A record with a `mut` field, written after
   it was put in a record, a list, a tuple, a `Some`, a `mut` field, a list held in a `mut` field,
   an element of a tensor, a value built by a function, a value changed by `with`, two joined
   lists and a mapped list, shows the write through both. So does a tensor put in a record or a
   list. One form copies: each element of `Tensor[T * n] with v` is a copy of `v`.
2. **A ring is never freed.** A function that makes two records, each held by the other through a
   `mut` field, was called 1 000 times: 4 000 blocks were left. The same function with no ring
   left none. A count cannot reach zero in a ring, so FR-COMP-002 point 8 ("nothing is lost")
   does not hold for these programs.

The owner asks for a way to keep nested objects shared, with no tracing collector and without
the usual counting, and with no change in how a program is written.

## The direction
1. An object put inside another is the same object. The reference is copied, never the memory.
2. An object is deleted when the call that defined it ends.
3. Deleting an object deletes the objects nested in it. While it deletes, the process keeps the
   **set** of the objects it has deleted. An object reached again, through a second holder or
   through a ring, is in the set and is left alone.
4. What the process knows is in the set. Nothing is written in an object to delete it.
5. An object with two holders (`c` in `b` and in `d`) is deleted only when both are gone.
6. No tracing collector runs, and a program is written as it is today.

## What the analysis found
### Complete as written: a group that lives and dies in one call
- **Shared.** `b`, `d` and `c` are defined in one call, `c` is in `b` and in `d`. When the call
  ends, `b` is deleted and `c` through it; `d` is deleted, and `c` is in the set. Rule 5 holds.
- **A ring.** `a` holds `b` and `b` holds `a`. Each is deleted once. This frees what fact 2 shows
  is lost today.
- **Cost.** The time is one question to the set for each reference followed, so it grows with
  what is deleted and with nothing else. The set takes one address for each object deleted, for
  the time of the deletion only. Deleting a group of a million objects needs that set at the
  moment the memory is given back.
- **When.** The point is fixed by the program and is the same in every run.

No fault was found in this case.

### Open point 1: an object of an older call, nested in an object that dies
`main` defines `c` and calls `f c`; `f` defines `d`, which holds `c`. When `f` ends, `d` is
deleted and `c` is reached. By rule 5 `c` stays: `main` holds it. So the deletion must know that
`c` is not an object of this call. Two ways:
- **Each call keeps the set of the objects it defined.** "Is it mine?" is a question to that set,
  so rule 4 holds. It costs one entry for each object made, kept while the call lives. Then the
  deletion is "the members of the set of the call": rings and shared objects need no more care,
  and the set is filled as objects are made, not as they are deleted.
- **A word in each object names its call.** One write when the object is made. It is against
  rule 4.

### Open point 2: an object that leaves its call
A value that is returned, or an object stored in an object of an older call (`fill g` defines `c`
and puts it in its parameter `g`). When `fill` ends, `g` still holds `c`, so by rule 5 `c` stays.
`c`, and every object of this call nested in it, must pass to the older call. Three ways:
- **Move them at that moment.** It is a walk of what `c` nests. A structure returned through `k`
  calls is walked `k` times. A function that calls itself `n` deep and returns the list it builds
  costs `n` times `n`: FR-COMP-047 point 11 forbids it.
- **Define them in the older call from the start.** The compiler already moves a returned value
  to its caller at no cost (`RMM1`). It is exact where the flow is known. Where the flow depends
  on data (one branch keeps the object, another drops it), the object must be given to the older
  call, and it lives longer than it is needed.
- **Join the two sets in constant time.** Objects that may reach each other end in one set, which
  dies with the oldest call among them. No walk. I recall this as a published technique
  ("contaminated garbage collection", Cannarozzi, Plezbert and Cytron, 2000); the reference is
  from memory and was not read again.

### Open point 3: an object that nothing holds before its call ends
`s.inner = c2` drops `c1`; a list is rebuilt without one of its items. A deletion that walks from
what the call still names never reaches `c1`. With the set of the call (open point 1, first way)
`c1` is deleted when the call ends. In both cases it keeps its memory until then.

### Open point 4: a call that does not end. This is the one that decides
An agent with a state handles messages for hours; a server keeps a table in `main`. Objects that
passed to that call (open point 2) are deleted only when it ends. Every object once stored and
later replaced stays, so the memory grows with the number of messages handled. Today a count
frees each of them when it is replaced. For these programs the direction, alone and as written,
takes more memory than the installed compiler, without a bound.

To delete an object before its call ends, something must say that no other holder is left. I know
three ways and no fourth; this is the limit of what I could find, not a proof that there is none:
- a proof when the program is built (what `RMM1` does where it sees the flow);
- a count of the holders;
- a walk of everything that is still alive, which is a tracing collector.

Two ways to put the direction together with what exists:
1. **The direction and `RMM1`, no count.** An object with one known holder is deleted at its last
   use; every other object waits for its call. A program with shared objects in a long-lived call
   grows as said above.
2. **The direction, `RMM1`, and a count only for the objects that passed to an older call.** An
   object that never leaves its call has no count and dies by the set, rings included; these are
   most objects. An object that passed is counted as today, and freed when its last holder goes.
   A ring among objects that passed stays until that call ends; today it stays until the program
   ends. This is better than today in every case, and it keeps a count for those objects.

### Open point 5: deleting before the call ends
FR-COMP-002 point 2 frees a value right after its last use, and FR-COMP-047 point 13 requires a
peak of memory not above that of the installed compiler. If every object waits for the end of its
call, a function that makes ten large tensors one after another holds the ten. So the deletion at
the last use stays wherever the compiler proves that no other holder exists. Rule 5 forbids it in
the other cases: `b` is used for the last time, but `d`, alive in the same call, may hold `c`.

### Open point 6: which values this is for
A value that cannot be written cannot be in a ring, and nobody can observe that it is shared. The
write in place of FR-COMP-002 point 6 and FR-COMP-047 needs to know that a value has one holder,
which the count gives. So the direction is taken here for objects, and lists, texts, tuples and
records with no `mut` field stay as they are. Tensors need their own look: they are the largest
values, so waiting for the end of a call costs most with them.

### Found to hold
- **Threads.** An object never reaches two threads (FR-COMP-037), and what crosses to an agent is
  copied (ADR-0041). So each set belongs to one thread and needs no lock.
- **A function held as a value.** It is a holder of what it captured, like any other, and a
  function that leaves its call takes what it captured with it (open point 2).

## What the analysis says
- For a group of objects that lives and dies in one call the direction is complete, and it frees
  the rings that are lost today.
- It can be the only way to delete objects only if open point 4 has an answer with no count. I do
  not have one.
- With `RMM1` kept (open point 5) and the count kept for the objects that pass to an older call
  (open point 4, second way), no case I examined is worse than today and the rings inside a call
  are freed. My recommendation is that one. Its price is that the usual counting does not go
  away: it shrinks to the objects that leave their call.

## To decide (the owner)
1. Open point 4: no count, and long-lived calls grow; or a count for the objects that pass.
2. Open point 1: the set of each call, or a word in each object.
3. Open point 2: where the flow depends on data, give the object to the older call, or join sets.
4. Whether `Tensor[T * n] with v` stays a copy for each element, as an exception to rule 1.
5. Open point 6: whether tensors follow this direction or stay as they are.

## Consequences, if it is checked and then accepted
- FR-COMP-002: point 4 (what is counted), point 8 (rings are freed) and the place of `RMM3`.
- FR-COMP-047 point 13: the measure of the peak, for the objects that wait for their call.
- FR-COMP-020 point 6 and FR-COMP-037: one line each on the nested object and on decision 4.
- A case for each open point, and the case of fact 2 with its count of blocks at zero.
