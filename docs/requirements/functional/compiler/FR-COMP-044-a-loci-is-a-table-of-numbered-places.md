---
id: FR-COMP-044
title: A Loci is a table of numbered places that may be empty, built into the compiler
type: functional
status: draft
priority: should
created: 2026-12-10
updated: 2026-12-10
depends_on: []
related:
  - ADR-0033
  - FR-COMP-020
  - FR-COMP-014
tests: []
---
# FR-COMP-044 — A Loci is a table of numbered places that may be empty

Terms used here:
- a *locus* is one numbered place of a `Loci`; it is *occupied* (it holds a value) or *empty*;
- the *size* of a `Loci` is the number of its loci, empty ones included; its *count* is the number of occupied loci;
- the *free stack* holds the empty loci that `put` may fill, the one freed last on top.

## Statement
The language SHALL have a built-in generic type `Loci T`: a table of numbered loci, each empty or holding a value of type `T`, whose positions never move. Reading a locus gives `Maybe T`. Emptying a locus leaves a hole, and the other loci keep their numbers. `put` fills the empty locus freed last, `push` always adds a locus at the end, and a `Loci` may have a maximum size. The compiler SHALL know the type and its operations (ADR-0033: one registry of the built-ins) and give them the code of a built-in, not of a library type: each operation in constant time, with no value of `Maybe` built when the code only tests it.

## Rationale
Many programs keep objects in numbered places that must stay valid after other objects leave: connections by number, entities of a simulation, open files, the jobs of a pool. Unix gives a process such a table for its files (`open` gives the lowest free number, `close` leaves a hole). Most languages leave this structure to libraries (Rust `slab`, `slotmap`), built on a list of optional values. Then each read builds an optional value, and nothing reuses the holes. A built-in type lets the compiler keep the values, the marks of the empty loci and the free stack in one block, and read a locus with no allocation.

## Operations
The collection is the first operand, as for every operator of the language (FR-COMP-014 point 1).

| Form | Type | What it does |
|---|---|---|
| `new loci` | `=> Loci T` | An empty `Loci` without a maximum. |
| `new bounded loci n` | `Int => Loci T` | An empty `Loci` of at most `n` loci (as `new bounded channel n`). |
| `loci_(i)`, `loci[i]`, `loci get i` | `(Loci T) Int => Maybe T` | `Some v` when locus `i` holds `v`; `Nothing` when it is empty, when `i` is past the end, or when `i` is negative. |
| `loci_(i) = v`, `loci[i] = v`, `v -> loci_(i)` | `(Loci T) Int T => ()` | Locus `i` holds `v`. Past the end, the `Loci` grows to `i + 1` loci; the loci between the old end and `i` are empty and go to the free stack so that `put` takes the lowest of them first. |
| `loci put v` | `(Loci T) T => Int` | `v` goes into the locus on top of the free stack, or at the end when the stack is empty; gives that locus. |
| `loci push v` | `(Loci T) T => Int` | `v` goes into a new locus at the end, whatever the free stack holds; gives that locus. |
| `loci pop` | `(Loci T) => Maybe T` | Takes the value of the last occupied locus, as a stack does, and drops the empty loci left at the end; `Nothing` when no locus is occupied. |
| `loci delete i` | `(Loci T) Int => Maybe T` | Empties locus `i`, gives what it held, and puts `i` on the free stack; `Nothing` (and nothing changes) when it was already empty or does not exist. |
| `loci count` | `(Loci T) => Int` | The number of occupied loci. |
| `loci size` | `(Loci T) => Int` | The number of loci, empty ones included. |

The index forms are those of a list, which accepts `xs_(i)` and `xs[i]` (the compiler of 1.1.32 reads both; the spec names `xs[3]` only in its section on memory): `loci_(i)` is the form written in the spec, the book and the cases, as `t_(i)` is the form of one element of a tensor (spec, Tensors: "Reads and writes"), and `loci[i]` is read the same, so that a program written as for a list builds. `loci_i` (a subscript, as in an element-wise expression), `loci_(x_i)` (an element-wise index) and `loci_(i, j)` stop the build with a message: a `Loci` has one dimension, and walking it is out of scope (below).

## Acceptance criteria
- AC1: `put` after `delete 1` then `delete 3` on five occupied loci gives `3`, and the next `put` gives `1` (the empty locus freed last is filled first).
- AC2: `loci push v` on a `Loci` with empty loci gives the locus at the end, and the size grows by one.
- AC3: `loci_(7) = x` on a `Loci` of size 3 gives size 8; `loci_(5)` is `Nothing`; the next four `put` give 3, 4, 5, 6.
- AC4: `pop` on `[a, _, c, _]` gives `Some c` and leaves size 2 (`[a, _]`); the next `put` gives `1`, never `2` or `3`.
- AC5: `loci_(i)`, `get`, `delete` and `pop` on an empty locus, past the end or with a negative `i` give `Nothing` and change nothing.
- AC6: on `new bounded loci 100`, `loci_(100) = x`, and `push` or `put` when the size is 100 and no locus is free, stop the program with a message that names the maximum and the locus asked; `loci_(99) = x` succeeds.
- AC7: `count` and `size` are right after any sequence of the operations above (one case generates such sequences and compares with a model written as a list of `Maybe T`).
- AC8: each operation takes constant time: a program that makes n operations takes time proportional to n, measured at two sizes as the other growth checks of the gate are (`tests/runtime`).
- AC9: `match loci_(i)` and `loci_(i) -> | Some v => … | Nothing => …` read the locus with no allocation (a check of the lowered code, as the other checks of lowering in the gate).
- AC11: `loci[i]` reads and writes as `loci_(i)` does; `loci_i`, `loci_(x_i)` and `loci_(i, j)` stop the build with a message that says a `Loci` is read one locus at a time.
- AC10: the forms build and run the same on every target of the compiler (LLVM, the x86-64 encoder, wasm32).

## Actors & permissions
- Any program. No new permission.

## Constraints & edge cases
- `T` is any type: numbers, texts, records, sum types, lists, tensors, other `Loci`.
- An index kept after `delete i` may read a value that a later `put` placed in `i`. This is the price of reuse, as for the numbers of files after `close`; the spec and the book say so. A generation number in each index (slot map) is not part of this requirement.
- A `Loci` is written in place and follows the rules of memory of the language (RMM1/RMM2): a value leaves the `Loci` (by `delete`, `pop` or a write over it) with its count of references given back.
- A `Loci` sent to an agent, through a channel, or given as the state of an agent is copied, as a tensor is (spec, Tensors: "Sending tensors").
- The type is `Loci`: a word of the registry of built-in types (ADR-0033), so a user type named `Loci` follows the rule of names that a user name shadows a built-in.

## Data & privacy
- None.

## Security & observability notes
- AC6 bounds the memory a `Loci` can take when the program asks for it; without a maximum, `loci_(i) = v` with a large `i` takes memory for `i + 1` loci. The spec says so next to the form.

## Out of scope
- `loci_i` in element-wise expressions. A meaning exists (as the masked arrays of NumPy: an empty locus stays empty in the result, `a_i + b_i` is empty where either is), for `T` a number; a later requirement if a program needs it.
- Generation numbers in the indexes (slot map).
- Walking a `Loci` (`map`, `filter`, `fold` over its occupied loci); a later requirement, after this type exists.
- Shrinking a `Loci` other than by `pop`.
