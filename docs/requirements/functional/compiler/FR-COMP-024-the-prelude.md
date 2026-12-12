---
id: FR-COMP-024
title: The Prelude
type: functional
domain: compiler
status: implemented
priority: must
created: 2026-11-10
updated: 2026-12-12
depends_on: [FR-COMP-012]
related: [ADR-0004, ADR-0033]
verified_by: [TS-COMP-024]
---
# FR-COMP-024 — The Prelude

## Statement
Every Ridgun program SHALL be able to call a small set of generic list and string helpers without an `import`. The set is called the prelude. Since 1.1.54 four of them (`list len`, `list drop`, `list nth or`, `list last or`) are built-ins (point 4); a program calls them in the same way and they are found in the same place (point 2).

```ridgun
fn :: list len [A] => Int
fn :: list reverse [A] => [A]
fn :: list take [A] Int => [A]             -- the first n elements (none when n <= 0)
fn :: list drop [A] Int => [A]             -- all but the first n elements
fn :: list nth or [A] Int A => A           -- element i, or the default when i is out of range
fn :: list last or [A] A => A              -- the last element, or the default when the list is empty
fn :: list contains [A] A => Bool
fn :: str join [String] String => String   -- the strings with the separator between them
```

## Requirements
1. **Always there.** `ridgunc` adds the prelude to every program as the module `prelude`. A program SHALL NOT need `import prelude`; if it writes it anyway, the line does nothing.
2. **Lowest priority.** A name is looked up in the prelude only when it is defined neither in the current module, nor in a module the current file imports, nor in what those modules offer with `export` (FR-COMP-032 point 1; up to 1.1.39 this said "directly or transitively"). Any other definition of the same name wins, with no ambiguity error. Existing programs and libraries therefore keep their meaning. A built-in is found in the same last tier (ADR-0033 rule 2), so the four helpers that are built-ins keep this priority: a definition of `list len` in the program or in a module it imports is the one called.
3. **Generic.** Each helper works for any element type, including tuples, records and ADTs, with `==` as the equality of `list contains`.
4. **Cost.** What the run time keeps of a list is read, not walked. A list is a vector of its elements and the place of its first one, so:
   - `list len` (the length), `list nth or` (element i), `list last or` (the last element) and `list drop` (the list after n elements) take a constant time, whatever the length of the list; `list drop` gives a list that shares the vector, as the tail of a pattern `(x:xs)` does;
   - `list take`, `list reverse`, `list contains` and `str join` make or compare each element, and run in linear time, as tail calls;
   - a program that calls none of them is no larger than before.
   Up to 1.1.53 the first four walked the list one element at a time, and each step made a tail (FINDINGS A157).
5. **Visible.** `ridgunc prelude` prints the prelude's source. The four built-ins are not in it: their types are in the registry of the built-ins (`builtin fn types`, builtins.ridgun).

## Rationale
- ridgunc and stable held about 220 small helpers, many of them copies of the same function for another element type: 15 copies of "reverse a list", for example.
- libs repeats the pattern too: `list take` and `list str take`, `list reverse` and `list str reverse`.
- The compiler cannot import libs, because libs is compiled with the compiler. Basic helpers therefore belong to the language.
- Helpers for a domain stay in libs, for example `math` or `json`.
- The four built-ins (point 4): the run time keeps the length of every list, and a Ridgun body cannot read it: the language has no form that gives the length or the element at a place. A body that walks the list is the only one the prelude could hold. Not chosen:
  - keep the four in the prelude, with bodies that call two new built-ins for the length and the element at a place: two names more for the same four operations, and a call more for each;
  - keep them linear: the sources of the compiler and stable call `list len` in more than 300 places, and a program that asks for the length in a loop becomes quadratic;
  - a new form of the grammar for the length: it is one operation of one type, which a name says.

## Out of scope
- Helpers that take a function (`list any`, `list all`).
- Maps and sets.

## Implementation status
Implemented in 0.9.54 (TASK-0070).
- The source is `prelude source` in `src/main/ridgun/lib/front/read/parser.ridgun`. Up to 1.1.39 `load rg with libs` appended it after the imports, between module markers; since 1.1.40 it is the first file of the graph of files (ADR-0036 point 1), and it is still found last.
- The lowest-priority lookup is in the module resolver: the `prelude tier` functions after the transitive imports.
- A prelude function never counts as a name collision. When another module defines the same name, that module keeps the plain name and the prelude's function is renamed `prelude.<name>`, found only in the last tier.
- In 0.9.54 it counted as a collision, so `import list` from libs broke `list nth or`: the operator word `or` inside the name is matched against the plain name. Fixed in 0.9.55.
- 0.9.55 (TASK-0070, phase B): the compiler uses the prelude in place of 36 per-type copies.
- 1.1.54 (FINDINGS A157): `list len`, `list nth or`, `list last or` and `list drop` are built-ins 171 to 174 of the run time (src/main/runtime/core/builtins.ll, rows in `list fn rows`, builtins.ridgun), and the prelude no longer defines them.
- Test: `tests/cases/modules/prelude_*.ridgun`; `tests/cases/lists/` for the four built-ins.
