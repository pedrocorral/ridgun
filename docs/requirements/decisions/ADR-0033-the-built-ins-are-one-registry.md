---
id: ADR-0033
title: The built-ins are one registry, the last tier of every scope
status: accepted
date: 2026-12-09
supersedes: []
affects:
  - src/main/ridgun/lib/builtins.ridgun (new), parser.ridgun, typecheck.ridgun, compiler.ridgun
  - docs/compiler/names-inventory.md rows 4.1, 4.2, 4.3, 2.5
  - ADR-0031 step 3, TASK-0118, ADR-0032 rule 1 (TASK-0122)
---
# ADR-0033 — The built-ins are one registry, the last tier of every scope

## Context
What a built-in is was written in at least 12 tables of three files (TASK-0118). In the parser
alone, three lists of built-in functions differed (measured on the 1.1.28 source, 2026-12-09):
`is std builtin` (146 names: 127 functions and 19 internal forms such as `:tensor-clone:` and
`__record_update__`), `std builtin arity` (125, without the functions of no operand), and
`builtin arity entries` (153: every function of the other two, and the functions of agents,
channels, asserts and the memory counters). The arities agree where two lists have a name. Built-in
types and constructors are lists of their own (`is builtin or poly type`, `is builtin ctor ident`,
`is prim type ctor`), read before the scope, so a type of the program named like a built-in is never
found. The words that the grammar reads are three more lists (`is mixfix reserved word`,
`is infix comb word`, `is stmt only starter`).

## Options considered
1. Keep the lists and add a check that they agree. Every new built-in is still written several
   times, and the check is one more list.
2. One registry module that every phase imports, with one row for each built-in (below).
3. Built-ins written as declarations in the prelude, with a body the compiler supplies. The
   prelude is Ridgun source and has no way to say "lowered by the compiler"; that needs a new form
   of declaration in the language.

## Decision
Option 2. These are the rules.
1. **One registry**: the module `builtins` (src/main/ridgun/lib/builtins.ridgun), which imports
   only `ast` and `names`. It holds the built-in functions (one row each: the spelling of the name,
   its words joined by `_`, and its arity), the built-in types, the built-in constructors and the
   words of the grammar. The facts of the other phases (the type, the lowering, whether it is heavy
   or pure) are added to the row of each function when that phase moves to the registry (TASK-0118);
   the backends read it after that (ADR-0032 rule 1, TASK-0122).
2. **The last tier.** A built-in is a name of the last tier of every scope (ADR-0031 rule 1): its
   words are read by the same rules as any name, the longer name first, and a name of the program
   (own, imported) comes before it. A type or a constructor of the program is found before a
   built-in one of the same name. The one-letter types are type variables, a rule of the grammar.
3. **The internal forms** (`:tensor-clone:`, `__record_update__`, `__pipe__`) are made by the
   compiler, never written by a program: they are known by their spelling, a name between `:` and
   `:` or between `__` and `__` (`is internal form`), and a call of one keeps its arguments as they
   are. They are not built-ins and are not in the registry.
4. **The words of the grammar** are one table in the registry: the words a form of the parser reads
   (`to`, `in`, `as`, `with`, `not`, `and`, `or`, `xor`, `out`, `otherwise`, `agent`, `send`, `ask`),
   and the words that begin a statement (`echo`, `send`, `ask`). The other words of the agent model
   (`receive from`, `send through`, `agent alive`, `stop`) are words of built-in functions and are read
   as any name; up to 1.1.28 they were reserved words too. `map`, `||map`, `filter`, `||filter` and
   `fold` are built-in functions; their forms in docs/lang/spec.md (the collection from a pipe or
   before the name, `map f in xs`, the two orders of the operands of `fold`) are read by the grammar.
5. **A `_` written in a name is part of its spelling, in the names of the built-ins too**
   (ADR-0031 rule 4 and its step 2): `str_len s` names no declaration; the name is `str len`. Up to
   1.1.28 a built-in written with `_` was the built-in, the one exception to the rule; strict mode
   already refused it.

## Consequences
- Code: the parser reads the registry and its own lists go (names-inventory 4.1-4.3, 2.5): this is
  ADR-0031 step 3, one version. The type checker (`builtin fn types`) and the lowering
  (`builtin call id`, `is heavy call name`, ...) move in the versions after it (TASK-0118).
- Programs: a built-in written with `_` stops the build (rule 5). The compiler's own helper functions kept as source text (`s2i src wide` and the others) call the built-ins with spaces. A type or constructor of a
  program with the name of a built-in one is now the program's (rule 2).
- Tests: a case for rules 2, 3 and 5 in `tests/cases/names/`; the suites and the gate.

## Not chosen
- Internal forms as constructors of the AST: every phase reads them by name today, so it changes
  all of them; a task of its own after TASK-0118.
- A list of words of the grammar kept by each form that reads it: the same word (`to`, `in`) is read
  by several forms, and the forms would have to agree.
