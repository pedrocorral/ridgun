---
id: ADR-0033
title: The built-ins are one registry, the last tier of every scope
status: accepted
date: 2026-12-09
supersedes: []
affects:
  - src/main/ridgun/lib/common/builtins.ridgun (new), parser.ridgun, typecheck.ridgun, compiler.ridgun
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
1. **One registry**: the module `builtins` (src/main/ridgun/lib/common/builtins.ridgun), which imports
   only `ast` and `names`. It holds the built-in functions (one row each: the spelling of the name,
   its words joined by `_`, and its arity), the built-in types, the built-in constructors and the
   words of the grammar. The facts of the other phases (the type, the lowering, whether it is heavy
   or pure) are kept in the same module, one table for each fact, keyed by the spelling of the
   function (a list literal does not go across lines in Ridgun, so one row with every fact would be a
   line of thousands of characters); the backends read it after that (ADR-0032 rule 1, TASK-0122).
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
   `fold` are built-in operators declared as a name is (`BuiltinOp`, its template): the collection is
   their first operand (`op :: [A] map (A => B)`, `op :: [A] fold (B A => B) B`), so `xs map f`,
   `xs -> map f` and `map xs f` are one call by FR-COMP-014, with no rule of their own; `map f in x` is
   the template `map _ in _`. Up to 1.1.31 they were functions with the function first, and a list of
   them (`is combinator builtin`) let the reader turn their operands around when the collection came
   first, with two orders for `fold`. That list was a rule for five names; the declaration is the
   rule every name follows. The routines of the runtime still take the function first: the lowering
   puts the operands in the slots they read (compiler.ridgun, `lower map or closure map`).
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

## Progress
- 1.1.29 (2026-12-09): the parser reads the registry (ADR-0031 step 3): the functions with their arities, the types, the constructors, the words of the grammar.
- 1.1.30 source (2026-12-09): the type checker and the lowering read it too. Moved into `builtins`: the types of the built-ins (`builtin fn types`, with the types they are written with), the built-ins that only give a value (`pure builtin names`), the widths of the word reads and writes (`word builtin bits`), the lowering numbers (`builtin call id`, `builtin zero arg id`), and which built-ins may wait or belong to the agent model (`is heavy builtin`, `is agent builtin`), and the collection combinators the parser reads in a chain (`is combinator builtin`). The types of the built-ins of no operand used as values are the results of their types (`builtin value types`), no longer a second list. The facts of the internal forms stay with the phase that makes them (rule 3): `pure form names`, `call id of` for `__rg_field_put`, the forms `ask`, `agent`, `agent sink`. Gone: the aliases `mailbox` and `channel` (in no case and not in docs/lang/spec.md; the check of agents took a variable named `channel` for a channel), and 13 names of `is heavy call name` that no phase makes and no program can call (`posix_read`, `socket_send`, ...).
- 1.1.32 source (2026-12-10): `send v through ch` is the template `send _ through _` of the registry (`BuiltinOp "send_through" [False, True, False, True]`), as `map _ in _` is. It was a function of two operands, `send through _ _`, so the reading of 1.1.32 did not find `send v through ch` (cases agents/send_in_one_guard_branch_use_in_another, agents/receive_from_timeout_gives_ok_or_err_timeout). `send m to a` and `ask m to a` stay forms of the grammar: their message may come from a pipe (`-> send to ag`, FR-COMP-014 point 2), which a template that begins with a word does not take.
- 1.1.35 source (2026-12-10): the facts of the calls that take a value to another thread or wait for one are one table, `thread call rows` (the message operand, whether a call waits, whether it hands its operands to another thread). Gone: `is heavy builtin` here, `is yielding builtin` and `is channel send call` in the analysis, `is thread callee` and `msg arg pos` in the checker, `msg send names` and the copies of the message by name in the lowering (FINDINGS E2, E10). Not chosen: one flag function per fact, as before; each list lacked names the others had.
- 1.1.36 source (2026-12-10): the built-in types that take types (`generic runtime types`: `Maybe`, `Agent`, `SinkAgent`), the constructors of the built-in types with their fields (`runtime ctor fields`, which `is runtime ctor` reads) and the thread types (`is thread type`) are rows of builtins.ridgun; the parser no longer names `Maybe`, `Some`, `Agent` or `Channel` (FINDINGS E9, E23).
- 1.1.37 source (2026-12-11): the calls of the runtime that the compiler makes itself are rows of the registry (`runtime call rows`, 44 numbers that had no name), and `builtin owner` takes its rows by spelling; the lowering and the back ends write the spelling, never the number (FINDINGS E11).
- Done in 1.1.68.175 (2026-12-23), by `grep` of the inventory over src/main/ridgun/lib: the registry is one table of
  rows (`registry rows`, with the type of each in the words of the language), the last tier of every scope (stage
  3b); no table keyed by spelling stands beside it, and the internal forms of rule 3 (`:tensor-clone:`,
  `__record_update__`, `__pipe__`) are gone: each is a node of N.
