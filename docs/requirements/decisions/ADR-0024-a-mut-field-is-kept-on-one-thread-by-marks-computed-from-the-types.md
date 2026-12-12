---
id: ADR-0024
title: A `mut` field is kept on one thread by marks computed from the types
status: accepted
date: 2026-12-04
supersedes: []
affects:
  - FR-COMP-037
  - FR-COMP-020
  - FR-COMP-035
  - src/main/ridgun/lib/front/read/parser.ridgun
  - src/main/ridgun/lib/front/check/typecheck.ridgun
  - src/main/ridgun/lib/middle/lower/compiler.ridgun
  - src/main/runtime/core/value.ll
---
# ADR-0024 — A `mut` field is kept on one thread by marks computed from the types

## Context
- The owner wants record fields that change in place: `s.total = 4` (2026-12-04).
- Today a field changes only with `with`, which makes a new record when the old one is shared.
- Writing a field frees its old value.
- Two threads writing the same field can free one value twice. That breaks the memory.
- So a record with a `mut` field must never be used by two threads at once.

## Options
1. **Marks from the types (taken).** A type with a `mut` field is mutable. A function that takes, captures or calls something mutable is mutable. Mutable code cannot run on other threads.
   - Good: the compiler already knows types and captures. Errors come at build time.
   - Bad: it refuses some safe programs, for example threads that only read.
2. **Marks from the writes.** Mark only functions that really write.
   - Refuses fewer programs, but needs every write, through every call. It can come later.
3. **Atomic writes.** Every write pays an atomic operation, and `s.total = (total s) + 1` still loses updates.
4. **A check at run time.** Errors come only when the program runs.
5. **A lock in each record.** Slower, and two locks can deadlock.
6. **No `mut` fields; use a tensor of one element.** Works today, but the fields lose their names.

## Decision
Option 1, as the owner set it out.
- `s.total = e` is a field when `s` is a variable. Otherwise `d.Config` keeps its meaning.
- Only the module of the type writes its `mut` fields.
- Tensors stay out of the marks. The compiler already checks what each `||` branch writes into a tensor (`analyzer.ridgun`, found while building this). Marking tensors would refuse branches that only read one, which work today.
- A function parameter that reaches another thread is marked (a fixed point over the calls). A closure that captured a mutable value cannot be given to it.
- A name given a value that read a mutable value, when it can hold a closure, is marked too.
- A mutable value cannot go to an agent. A tensor is still copied.
- `idem ::` cannot take or give a mutable value.

## Consequences
- A program without `mut` fields is checked as before: the marks are empty and no check runs.
- Code changed: parser (`mut` field, `s.f = e`, the module check), typechecker (the marks and the refusals), compiler (builtin 168), `value.ll` and `builtins.ll` (`rg_adt_put`: a write with no copy).
- Tests: TS-COMP-037, the cases of `tests/cases/mutfields`.
