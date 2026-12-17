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

**An experimental design. It is NOT APPROVED and NOT ready to be implemented.** It must be
checked first, and nothing of it is built, in the compiler or anywhere else, until the owner says
so. Its status stays `proposed` until then. No requirement changes because of this text.

It is a direction, not a decision. The rules of "The direction" are the owner's (2026-12-16).
"What the analysis found" is the check of those rules case by case. The analysis is reasoning:
only the two facts of "Context" were run.

Words used here. An **object** is a value that can be written after it is made: a record with a
`mut` field (FR-COMP-037) or a tensor. A **call** is one run of a function or an operator; an
**older call** is one that started before and has not ended. A **holder** of an object is a name,
a field or an element that refers to it. The **count** of an object is the number of its holders,
kept in the object (reference counting).

## Context
FR-COMP-002 deletes a value at a fixed point when the compiler sees who holds it (`RMM1`), and
counts the holders when it does not (`RMM2`). `RMM3` is reserved. Two facts, checked on the
installed compiler (1.1.68.155):
1. **An object put inside another is the same object.** A record with a `mut` field, written after
   it was put in a record, a list, a tuple, a `Some`, a `mut` field, a list held in a `mut` field,
   an element of a tensor, a value built by a function, a value changed by `with`, two joined
   lists and a mapped list, shows the write through both. So does a tensor put in a record or a
   list. One form copies: each element of `Tensor[T * n] with v` is a copy of `v`.
2. **A cycle is never deleted.** A function that makes two records, each held by the other through a
   `mut` field, was called 1 000 times: 4 000 blocks of memory were left. The same function with no
   cycle left none. A count cannot reach zero in a cycle, so FR-COMP-002 point 8 ("nothing is lost")
   does not hold for these programs.

The owner asks for a way to keep nested objects shared, with no garbage collector and without
the usual reference counting, and with no change in how a program is written.

## The direction
1. An object put inside another is the same object. The reference is copied, never the memory.
2. An object is deleted when the call that defined it ends.
3. Deleting an object deletes the objects nested in it. While it deletes, the process keeps the
   **set** of the objects it has deleted. An object reached again, through a second holder or
   through a cycle, is in the set and is left alone.
4. What the process knows is in the set. Nothing is written in an object to delete it.
5. An object with two holders (`c` in `b` and in `d`) is deleted only when both are gone.
6. No garbage collector runs, and a program is written as it is today.

## What the analysis found
### Complete as written: a group that lives and dies in one call
- **Shared.** `b`, `d` and `c` are defined in one call, `c` is in `b` and in `d`. When the call
  ends, `b` is deleted and `c` through it; `d` is deleted, and `c` is in the set. Rule 5 holds.
- **A cycle.** `a` holds `b` and `b` holds `a`. Each is deleted once. This deletes what fact 2 shows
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
  deletion is "the members of the set of the call": cycles and shared objects need no more care,
  and the set is filled as objects are made, not as they are deleted.
- **A word in each object names its call.** One write when the object is made. It is against
  rule 4.

### Open point 2: an object that leaves its call
A value that is returned, or an object stored in an object of an older call (`fill g` defines `c`
and puts it in its parameter `g`). When `fill` ends, `g` still holds `c`, so by rule 5 `c` stays.
`c`, and every object of this call nested in it, must pass to the older call. Three ways:
- **Move them at that moment.** Every object nested in `c` is visited. A structure returned through
  `k` calls is visited `k` times. A function that calls itself `n` deep and returns the list it
  builds costs `n` times `n`: FR-COMP-047 point 11 forbids it.
- **Define them in the older call from the start.** The compiler already moves a returned value to
  its caller at no cost (`RMM1`). It is exact where the compiler sees where the object ends. Where
  that depends on data (one branch keeps the object, another drops it), the object must be given to
  the older call, and it lives longer than it is needed.
- **Join the two sets, in a time that does not depend on their size.** Objects that may reach each
  other end in one set, which dies with the oldest call among them. Nothing is visited. I recall
  this as a published technique ("contaminated garbage collection", Cannarozzi, Plezbert and Cytron,
  2000); the reference is from memory and was not read again.

### Open point 3: an object that nothing holds before its call ends
`s.inner = c2` drops `c1`; a list is rebuilt without one of its items. A deletion that starts from
the names of the call and follows what they hold never reaches `c1`. With the set of the call (open
point 1, first way) `c1` is deleted when the call ends. In both cases it keeps its memory until
then.

### Open point 4: an object taken out of a long-lived object
A state that is changed in place accumulates nothing: `s.total = n` overwrites, and no object is
made. What the function that handles a message makes and does not store dies with its call. A state
that is a value with no `mut` field, built again for each message, is not an object: it stays under
FR-COMP-002 as today (open point 6). A program that stores more data holds more memory because it
asks for it. So a server with a state does not grow by this direction. (A first text of this point,
of 2026-12-17, said that it does. That was wrong: it took a state built again for each message as if
it were made of objects.)

One case is left. A field of a long-lived object is given another object, or an object is taken
out of a table that lives long (a session that ends). The object taken out has lost that holder.
By rule 5 it is deleted then, if it has no other holder. Three ways to know that:
- **A proof when the program is built.** The object was made and stored once, and its reference
  went nowhere else. It is what `RMM1` does, taken from names to fields and elements.
- **One bit in the object: "it has had a second holder".** It is set the first time the object
  gets one and is never cleared. An object that never had a second holder is deleted at once when
  it is taken out, with what it nests under the same rule. One that had waits for the end of its
  call, where the set deletes it, cycles included (an object in a cycle always has the bit). It is
  not a count: nothing is added or taken away as holders come and go. I recall it as a published
  technique (reference counting with one bit); from memory, not read again.
- **A count of the holders**, as today. It is exact.

What the bit leaves: an object that had two holders at some time (a session kept in two tables)
and is taken out of both in a call that does not end keeps its memory until that call ends.

### Open point 5: deleting before the call ends
FR-COMP-002 point 2 deletes a value right after its last use, and FR-COMP-047 point 13 requires a
peak of memory not above that of the installed compiler. If every object waits for the end of its
call, a function that makes ten large tensors one after another holds the ten. So the deletion at
the last use stays wherever the compiler proves that no other holder exists. Rule 5 forbids it in
the other cases: `b` is used for the last time, but `d`, alive in the same call, may hold `c`.

### Open point 6: which values this is for
A value that cannot be written cannot be in a cycle, and nobody can observe that it is shared. The
write in place of FR-COMP-002 point 6 and FR-COMP-047 needs to know that a value has one holder,
which the count gives. So the direction is taken here for objects, and lists, texts, tuples and
records with no `mut` field stay as they are. Tensors need their own look: they are the largest
values, so waiting for the end of a call costs most with them.

### Found to hold
- **Threads.** An object never reaches two threads (FR-COMP-037), and what crosses to an agent is
  copied (ADR-0041). So each set belongs to one thread and needs no lock.
- **A function held as a value.** It is a holder of what it captured, like any other, and a
  function that leaves its call takes what it captured with it (open point 2).

## The composition: the count and the set (the owner, 2026-12-17; NOT APPROVED)
The count says when an object is deleted. The set deletes what a count cannot: the cycles.
1. **The count, as today.** FR-COMP-002 stays: no count is touched where the compiler sees who holds
   the object (`RMM1`), and the holders are counted where it does not (`RMM2`). An object whose last
   holder goes is deleted at once. This is exact for every object that is not in a cycle, the object
   taken out of a long-lived one included (open point 4). For these objects it takes the place of
   rule 2 of the direction.
2. **Which objects can be in a cycle.** Only an object whose type can reach itself through a place
   that can be written: a `mut` field, or an element of a tensor. The compiler knows these types
   when it builds the program.
3. **The set of a call.** Each call keeps the set of the objects of such types that it defined
   and that are not deleted yet. An object that the count deletes leaves the set.
4. **When the call ends**, what is left in its set is held by nothing that lives on, so every
   member is deleted, each once: these are the cycles. A reference from a member to an object that
   is not in the set takes one holder from that object, so every count stays exact.
5. **An object of the set that leaves its call** passes to the set of the older call, with the
   members it nests. How it passes is open point 2, and it is still open.

What it costs, against today: nothing for a type that cannot be in a cycle, whose objects are made
and deleted as they are now. For a type that can, one entry in a set when an object is made and one
taken out when it is deleted, and the deletion of the cycles when the call ends.

What it does to the open points:
- 1 is answered: the set of the call says which objects are its own, and rule 4 of the direction
  holds for the deletion of the cycles. The count is in the object, as it is today.
- 3 and 4 are answered by the count: the object is deleted when its last holder goes.
- 5 is as today: the last use where the compiler sees who holds the object, the count where
  it does not.
- 6 is answered: every value keeps its count, and only the types of point 2 have a set.
- 2 stays open. The count gives one more way: when the call ends, a member with more holders
  than the references that reach it from inside the set is held from outside; it stays, with
  what it nests, and passes to the caller. An object returned through `k` calls is then looked at
  `k` times, the cost FR-COMP-047 point 11 forbids, unless it is looked at once.

## What the analysis says
- For a group of objects that lives and dies in one call the direction is complete, and it deletes
  the cycles that are lost today.
- A long-lived call with a state changed in place accumulates nothing.
- With the count and the set together, no case I examined is left undeleted, and none takes more
  memory than today. The time is that of today except for the types that can be in a cycle.
- Point 4 of the composition rests on open point 2: if an object that leaves its call did not
  pass to the older call, the end of the call would delete an object that is still held. This is
  the first thing to check.

## To check before it is approved
1. Open point 2 with the count: one rule by which an object that leaves its call passes to the older
   one, that visits nothing again for each call it crosses, and under which point 4 never deletes an
   object that is still held.
2. The cost of the set of a call in a program that makes many objects of the types of point 2.
3. The case of fact 2 (1 000 cycles) with no block left, and the same cycles stored in an object of
   an older call, left alone.

## To decide (the owner)
1. Approve or not the composition, after the checks above.
2. Whether `Tensor[T * n] with v` stays a copy for each element, as an exception to rule 1.

## Consequences, if it is checked and then accepted
- FR-COMP-002: point 4 (what is counted), point 8 (cycles are deleted) and the place of `RMM3`.
- FR-COMP-047 point 13: the measure of the peak, for the objects that wait for their call.
- FR-COMP-020 point 6 and FR-COMP-037: one line each on the nested object and on decision 4.
- A case for each open point, and the case of fact 2 with its count of blocks at zero.
