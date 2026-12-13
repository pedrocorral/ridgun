---
id: FR-COMP-024
title: The Prelude
type: functional
domain: compiler
status: implemented
priority: must
created: 2026-11-10
updated: 2026-12-13
depends_on: [FR-COMP-012]
related: [ADR-0004, ADR-0033]
verified_by: [TS-COMP-024]
---
# FR-COMP-024 — The Prelude

Restated on 2026-12-13 as behaviour (ADR-0048). "Point N" is point N of "Requirements".

## Statement
Every Ridgun program can call a small set of generic helpers for lists and strings without an
`import`. The set is called the prelude. Four of them (`list len`, `list drop`, `list nth or`,
`list last or`) are built-ins (point 4). A program calls them in the same way, and they are found
in the same place (point 2).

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
1. **Always there.** `ridgunc` adds the prelude to every program as the module `prelude`. A
   program does not need `import prelude`; if it writes it anyway, the line does nothing.
2. **Lowest priority.**
   - A name is looked up in the prelude only when it is defined in none of these: the current
     module, a module the current file imports, and what those modules offer with `export`
     (FR-COMP-032 point 1).
     **Deviation of the installed compiler** (checked on 1.1.68): for the four helpers that are
     built-ins, a definition in a module the file does not import (a module imported by one it
     imports, with no `export`) wins too: `list len [1, 2]` gave that module's result.
   - Any other definition of the same name wins, with no error of ambiguity. So the programs and
     libraries that existed before the prelude keep their meaning.
   - A built-in is found in the same last place (ADR-0033 rule 2). So the four helpers that are
     built-ins keep this priority: a definition of `list len` in the program, or in a module it
     imports, is the one called.
3. **Generic.** Each helper works for any element type, tuples, records and ADTs included.
   `list contains` compares with `==`.
4. **Cost.** What the run time keeps of a list is read, not walked. A list is a vector of its
   elements and the place of its first one, so:
   - `list len` (the length), `list nth or` (element i), `list last or` (the last element) and
     `list drop` (the list after n elements) take a constant time, whatever the length of the
     list; `list drop` gives a list that shares the vector, as the tail of a pattern `(x:xs)`
     does;
   - `list take`, `list reverse`, `list contains` and `str join` make or compare each element, and
     run in linear time, and on a list of 1,000,000 elements;
   - a program that calls none of them is no larger than before.
5. **Visible.** `ridgunc prelude` prints the source of the prelude. The four built-ins are not in
   it: the compiler knows their types as it knows the types of all its built-ins.

## Rationale
- ridgunc and stable held about 220 small helpers, many of them copies of the same function for
  another element type: 15 copies of "reverse a list", for example.
- libs repeats the pattern too: `list take` and `list str take`, `list reverse` and
  `list str reverse`.
- The compiler cannot import libs, because libs is compiled with the compiler. Basic helpers
  therefore belong to the language.
- Helpers for a domain stay in libs, for example `math` or `json`.
- The four built-ins (point 4): the run time keeps the length of every list, and a Ridgun body
  cannot read it: the language has no form that gives the length or the element at a place. A body
  that walks the list is the only one the prelude could hold. Not chosen:
  - keep the four in the prelude, with bodies that call two new built-ins for the length and the
    element at a place: two names more for the same four operations, and a call more for each;
  - keep them linear: the sources of the compiler and stable call `list len` in more than 300
    places, and a program that asks for the length in a loop becomes quadratic;
  - a new form of the grammar for the length: it is one operation of one type, which a name says.

## Out of scope
- Helpers that take a function (`list any`, `list all`).
- Maps and sets.

## Implementation status
- The prelude is the first file of the graph of files of a program (ADR-0036 point 1), and its
  names are still found last (point 2).
- A function of the prelude never counts as a name collision. When another module defines the
  same name, that module keeps the plain name. The function of the prelude is then
  `prelude.<name>`, found only in the last place.
- Tests: `tests/cases/lists/prelude_*.ridgun`,
  `tests/cases/names/a_prelude_function_the_program_defines_is_the_programs.ridgun`,
  `tests/cases/perf/prelude_helpers_are_linear.ridgun`.
- The installed prelude (`ridgunc prelude`) also holds the functions that turn a `Real` into a
  text and back, with their helpers. Points 1 and 2 hold for them as for the eight.

## History
- 0.9.54 (TASK-0070): implemented. A function of the prelude counted as a name collision, so
  `import list` from libs broke `list nth or`: the operator word `or` inside the name is matched
  against the plain name.
- 0.9.55: the collision fixed. Phase B of TASK-0070: the compiler uses the prelude in place of 36
  copies, one for each type.
- 1.1.40: the prelude became the first file of the graph of files. Up to 1.1.39 it was appended
  after the imports. Point 2 said "directly or transitively" up to 1.1.39.
- 1.1.54 (FINDINGS A157): `list len`, `list nth or`, `list last or` and `list drop` became
  built-ins of the run time (171 to 174), and the prelude no longer defines them. Up to 1.1.53
  the four walked the list one element at a time, and each step made a tail.
