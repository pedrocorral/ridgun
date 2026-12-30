---
id: FR-COMP-037
title: A `mut` field is written in place by its module and never reaches two threads
status: approved
priority: should
created: 2026-12-04
updated: 2026-12-30
depends_on: [FR-COMP-025, FR-COMP-032]
related: [ADR-0024, ADR-0020, FR-COMP-020, FR-COMP-035]
verified_by: [TS-COMP-037]
---
# FR-COMP-037 — A `mut` field is written in place by its module and never reaches two threads

## What you can write
```ridgun
module :: counter

type MyStruct = stuff: Tensor[Int * 8], mut total: Int

op :: MyStruct add stuff Int => ()
      s add stuff n =
        s.total = (total s) + 1
```

1. `mut` before a field lets the field change.
2. `s.total = 4` changes the record `s` itself. No copy is made.
3. Every name that holds the same record sees the change.
4. `s` does not need `mut`.
5. Reading does not change: `total s`.
6. `with` does not change: it gives a new record.

## Who can write
1. Only functions of the module that declares the type.
2. Only fields marked `mut`.

## `s.total` and `d.Config`
1. If `s` is a variable, `s.total` is its field.
2. Otherwise `d.Config` is a name of the module `d`, as it is in a program with no `mut` field.

## The safety rule
1. A type is **mutable** if it contains a `mut` field, at any depth.
2. A function is **mutable** if:
   - it takes a mutable value, or
   - it captured a mutable value, or
   - it may call a mutable function it got as a value.
3. Generic code is checked with the real types of each use.
4. Mutable code does not compile where it runs on other threads:
   - the function of `||map` and `||filter`;
   - a `||` branch;
   - the function of an agent, for what it captured.
5. A function parameter that reaches another thread is under the same rule. A call that gives it
   a closure which captured a mutable value does not compile.
6. Tensors are not part of this rule. A `||` line that reads or writes a tensor follows FR-COMP-003
   point 3: it does not compile when anything in the code it serves, before or after its first
   use, changes what it reads, or reads or changes what it writes; another `||` line counts. So
   two lines that write one tensor do not compile, wherever they are used, and lines that only
   read it compile when nothing in that code writes it.

## Agents and `idem ::`
1. A mutable value cannot be sent to an agent. A tensor sent to an agent is copied:
   this requirement does not change it.
2. An `idem ::` function cannot take or give a mutable value. Its result is shared by all threads.

## Error messages
Each message names the field or the value, its type or its module, and FR-COMP-037:
- `field 'name' of 'Counter' is not mut: it cannot be written (FR-COMP-037)`
- `field 'total' of 'Counter' can be written only by module 'counter' (in function 'main') (FR-COMP-037)`
- `'||map' cannot take a value of type '[Counter]' to another thread: it holds a mut field (FR-COMP-037)`
- `'||map' cannot take 'c' to another thread: it holds a mut field, or captured a value that does (FR-COMP-037)`
- `a '||' branch cannot take 'cs' to another thread: ... (FR-COMP-037)`
- `an 'idem ::' function cannot take or give a value with a mut field: its result is shared by every thread (FR-COMP-037)`

## A tensor filled from a mutable value
```ridgun
        t = Tensor[Counter * 3] with c
```
Here `v` is the value after `with` (`c` in the example).
1. When the element type is mutable, each element gets its own copy of `v` as it is at that
   moment. No element is tied to `v` or to another element.
2. The copy is made once for each element, when the tensor is made.
3. The copy reaches every mutable part of `v`: a record inside a record, a list, a `Maybe`, a
   tuple, the rows of a tensor of rank 2, a type with type arguments, a type that holds itself.
4. Parts that are not mutable (numbers, texts, records without `mut`) are not copied: the
   elements share them. A tensor of a type that is not mutable is filled with `v` itself: its
   elements share one value.
5. `d = c` and `t_(i) = c` give the same record, not a copy.
6. A function held in `v` is not copied: what it captured stays shared.

## Why
- Some values of a record change over time, like a count.
- Without `mut`, you need `with` (a new record) or a tensor of one element.
- Two threads writing one field can free a value twice, and break the memory. The safety rule
  prevents it.

## Acceptance criteria
1. `s.total = 4`, then `total s` is 4, also through another name of the same record.
2. `with` leaves the old record unchanged.
3. Writing a field that is not `mut` does not compile.
4. Writing from another module does not compile.
5. A variable `d` and a module `d`: `d.total = 1` writes the field.
6. A text field written a million times: the memory does not grow.
7. `||map` refuses a function that takes `MyStruct`, and a closure that captured one.
8. A `||` branch that uses a list of `MyStruct` does not compile.
9. `||map`, `||` branches and closures without mutable values still work in a program that has a
   mut type.
10. Sending a `MyStruct` to an agent does not compile.
11. An `idem ::` function that gives a `MyStruct` does not compile.
12. A generic function is allowed in `||map` with `Int` and refused with `MyStruct`.
13. `Tensor[Counter * 3] with c`: a write to one element, or to `c`, changes no other element;
    also through nested records, lists, `Maybe`, tuples, rows, type arguments and a type that
    holds itself.

## Not included
- Reading a field as `s.total`.
- Copying a record with `mut` fields into a message.

## History
- 2026-12-30: point 6 said that two `||` branches that write one tensor do not compile, with no
  path and no first use in it. That was the rule from before 1.1.70.0, when every `||` line ran
  at once. Point 6 now says the rule of FR-COMP-003 point 3 as the owner set it on 2026-12-30: a
  `||` line touches nothing that can change while the code it serves runs. (Found by the design
  session on correcting 05-check, commit a2de144b.)
- 1.0.103 (2026-12-05): `mut` fields, the write `s.f = e` and the safety rule were added. Before,
  a value of a record that changes needed `with` or a tensor of one element.
- 1.1.0 (2026-12-05): a tensor filled from a mutable value gives each element its own copy.
  Shared elements would let a write to one element change the others.
- 2026-12-13: restated as behaviour (ADR-0048). The text no longer names the source file of the
  check of `||` branches, and "as before" and "as today" are said as what the program does.
