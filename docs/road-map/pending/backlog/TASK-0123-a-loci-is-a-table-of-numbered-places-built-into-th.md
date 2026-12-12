---
id: TASK-0123
title: A Loci is a table of numbered places, built into the compiler and optimised at compile time (FR-COMP-044)
status: pending             # pending | going-on | blocked | completed
created: 2026-12-10
completed:
requirements: [FR-COMP-044]
tests: []                   # TS-* to automate
security: []                # VUL-* to address
context_files: [docs/requirements/functional/compiler/FR-COMP-044-a-loci-is-a-table-of-numbered-places.md, docs/requirements/decisions/ADR-0033-the-built-ins-are-one-registry.md, src/main/ridgun/lib/common/builtins.ridgun]
scope: [src/main/ridgun/lib/common/builtins.ridgun, src/main/ridgun/lib/front/check/typecheck.ridgun, src/main/ridgun/lib/middle/lower/compiler.ridgun, src/main/ridgun/lib/back/gen/llvm.ridgun, src/main/ridgun/lib/back/gen/x86_64.ridgun, src/main/ridgun/lib/back/gen/wasm.ridgun, src/main/runtime, tests/cases/loci, tests/runtime, docs/lang/spec.md, docs/book]
owner:                      # the seat that holds it (agent-001 ...), signed by aix task start
claimed:
claimed_by:                 # tool user@host behind the seat at that moment (stays after the seat is released)
policy:                     # a cycle for this task only (hotfix, release, ...); empty = the project's (aix policy)
---
# TASK-0123 — A Loci is a table of numbered places, built into the compiler and optimised at compile time

## Goal (one sentence)
`Loci T` and its operations (FR-COMP-044) are a built-in type that the compiler lowers itself, optimised at compile time: one block of memory laid out for `T`, every operation in constant time, and no `Maybe` built when the code only tests it.

## What "optimised at compile time" means here
The compiler, not a library, decides how a `Loci T` is stored and what each operation becomes:
1. **One registry entry.** `Loci`, its forms and their signatures are rows of the registry of built-ins (ADR-0033), read by the parser, the checker and the lowering; no phase keeps a list of its own.
2. **A layout chosen from `T`.** One block holds the size, the count, a mark per locus (occupied or empty), the cells and the free stack. When `T` is a number, a `Bool` or a `Char`, a cell holds the value itself, as a tensor of numbers holds one 64-bit number per element (spec, Tensors); otherwise a cell holds a reference.
3. **Reads with no `Maybe`.** `loci_(i)` (or `loci[i]`) used by a `match`, an alternative or a guard on `Some`/`Nothing` becomes a test of the mark and a read of the cell; a value `Maybe T` is built only when the code keeps it (binds it, returns it, stores it).
4. **Operations in the code of the caller.** `get`, `[i]`, `[i] =`, `count` and `size` are lowered to loads and stores in the caller, not to a call into the runtime; `put`, `push`, `pop` and `delete` call the runtime only to grow the block.
5. **A maximum known at compile time.** `new bounded loci n` with a literal `n` takes its block once, at creation; its operations have no path that grows the block, only the check of the maximum (FR-COMP-044 AC6).
6. **Every target.** The same lowering on LLVM, the x86-64 encoder and wasm32 (FR-COMP-044 AC10), from one description of the layout (ADR-0032 rule 6: one copy of each rule).

## Plan
- [ ] The spec: a section "Loci" beside Tensors with the table of FR-COMP-044, the note on reused indexes and on memory without a maximum; the book (chapter of collections) in every language. The same edit writes in the spec that a list is read and written by index as `xs_(i)` and `xs[i]` (the compiler reads both; the spec has no section on it).
- [ ] The registry: the type `Loci T` and the rows of its forms; `new bounded loci` as `new bounded channel`.
- [ ] The checker: the signatures from the registry; `loci_(i)`, `loci[i]` and their writes on a `Loci` as on a list; `loci_i`, `loci_(x_i)` and `loci_(i, j)` refused with their message (FR-COMP-044 AC11); as on a tensor and a list.
- [ ] The layout (point 2) written once, read by the lowering and the runtime.
- [ ] The lowering: points 3, 4 and 5; the runtime routine that grows the block.
- [ ] The cases in `tests/cases/loci`: one per acceptance criterion of FR-COMP-044 (AC1-AC7, AC10), with errors and neighbours; AC7 generates the sequences of operations and compares with a model written as a list of `Maybe T`.
- [ ] The gate: the growth check of AC8 in `tests/runtime`, and the check of the lowered code of AC9 (no allocation for a read only tested).
- [ ] FR-COMP-044 to `implemented`, its tests named; the INDEX rows.

## Progress log (append-only, newest last)
- 2026-12-10: created with FR-COMP-044. Decisions of the design, taken with the user: `put` fills the empty locus freed last (a free stack, constant time; not the lowest free locus, which needs a heap); writing past the end grows the `Loci` and the loci in between are empty; a `Loci` may have a maximum, and going past it stops the program with a message; reads give `Maybe T`; the name is `Loci` (Latin, "places"; one place is a locus).

- 2026-12-10: read against the code of 1.1.32 (nothing changed yet). The lowering does not receive types: `lower expr env (EIndex ...)` and `emit tensor store` (compiler.ridgun) tell a tensor from a list by a kind per variable name (`env tensor kind`), learned from the `:tensor-elem:` texts of the checker (ADR-0009 inventory row 1), and by a test at run time (`NIsList`, rows 2 and 20; backend-inventory rows 11 and 12). Points 2-5 of this task need the lowering to know that a base is a `Loci T` and what `T` is. The type is known: every function has a signature (`(Loci MyType)`), and a local takes its type from what makes it (`new loci`) or from the signature of the function that gives it; the checker has it. So the lowering reads the type of the base of `x_(i)`, `x[i]` and of each `Loci` form where it is, at those nodes only; no kind text (that would be the patch ADR-0009 removes) and no change to how tensors and lists are lowered (rows 11 and 12 of the backend inventory stay apart).
- 2026-12-10: the index forms, decided with the user: those of a list, the precedent (a list accepts `xs_(i)` and `xs[i]`; checked with ridgunc 1.1.32). `loci_(i)` is the form written in the spec, the book and the cases (as `t_(i)`, one element of a tensor); `loci[i]` is read the same. `loci_i`, `loci_(x_i)` and `loci_(i, j)` stop the build with a message (FR-COMP-044 AC11). Not chosen: `loci[i]` alone (FR-COMP-044 of the morning: unlike the form of one element of a tensor, which the cases write 1054 times against 10 for `[i]`); `_(i)` alone (a program written as for a list would not build). `loci_i` with a meaning (masked, as NumPy: holes stay holes) is left for a later requirement.

## Files changed (keep current)
-

## Verification performed (command → result, newest last)
-

## Exact next actions
1. Write the spec section and the cases of FR-COMP-044 first (they fail; kept outside tests/cases while a gate runs, since its step 5 reads every case), then the registry rows.

## Decisions / open questions
- Not chosen: a library type over `[Maybe T]` (each read builds a `Maybe`, holes are never reused, the layout cannot depend on `T`); generation numbers in the indexes (left out of FR-COMP-044; a later requirement if a program needs them).

## Definition of done checklist
- [ ] requirements referenced are `implemented`  - [ ] tests automated & green
- [ ] security entries updated  - [ ] docs INDEX updated  - [ ] coverage matrix regenerated
