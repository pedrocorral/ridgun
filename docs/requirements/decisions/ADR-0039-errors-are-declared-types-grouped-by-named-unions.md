---
id: ADR-0039
title: Errors are values of declared types, grouped by named unions of declared types; receive from timeout gives Result T ChanErr
status: accepted
date: 2026-12-11
supersedes: [the result `TyUnknown` of `receive from timeout` (FINDINGS A80, since 1.1.32)]
affects:
  - src/main/ridgun/lib/parser.ridgun (a member of a `type` declaration that names a declared type)
  - src/main/ridgun/lib/typecheck.ridgun and src/main/ridgun/lib/infer.ridgun (a value of a member where its union is expected)
  - src/main/ridgun/lib/builtins.ridgun (`Result`, `Timeout`, `ChanErr`; the type of `receive_from_timeout`)
  - the tags of constructors in the back ends and the runtime of agents (src/main/runtime/core/agents.ll)
  - FR-COMP-045 (new), FR-COMP-013 (built-in `Maybe`), FR-COMP-017 (a value no clause takes)
  - ADR-0029 (unification), ADR-0031 (rule 1, the tiers), ADR-0033 (the registry)
  - docs/lang/spec.md (sum types; the agent and channel built-ins), docs/book (chapter 7)
  - FINDINGS A80
---
# ADR-0039 — Errors are declared types, grouped by named unions

## Context
`receive from timeout ch n` gives `Ok v` or `Err Timeout` at run time (1.1.43 prints `(Err Timeout)`
on an empty channel). No declared type has these constructors, and since 1.1.32 its type is
`TyUnknown`: a program can print the result and do nothing else with it (FINDINGS A80).
An error needs a type that says its causes. One cause can belong to several groups: a timeout is a
cause of a channel and of a network. Today a constructor belongs to one type, and `expand type`
adds constructors to one type.

## Options (discussed with the owner on 2026-12-11)
1. `Maybe` (`Some v | Nothing`): it does not say the cause.
2. One open `Error` type for every cause: any function may give any cause, and its type says nothing.
3. Polymorphic variants, as in OCaml: constructors used without a declaration, so a misspelt one
   builds. Rejected by the owner: it loses rigour.
4. A constructor around each group, as in Rust (`type AppErr = Chan ChanErr | File FileErr`). It
   works today, but every step wraps, and a cause shared by two groups is written in each.
5. **Named unions of declared types.** A type made of declared types, by name. Scala 3 and Ceylon
   have union types. Java 17 and Kotlin let one case belong to several sealed groups.

## Decision
Option 5, with these limits.
1. **Declaration.** `type AppErr = ChanErr | FileErr`. A member written as the name alone of a type
   that the module sees (ADR-0031 rule 1), and that has no type parameters, is that type. Any other
   member is a constructor of the new type, as today (`type Color = Red | Green`). A member that names
   a type with parameters is an error. A union has no type parameters. A cycle of unions is an error.
2. **A value of a member is a value of the union**, with nothing around it, also through a member
   that is itself a union.
3. **Only named.** A union is declared with `type`. A signature does not write `A | B`, and the
   compiler never makes a union. Where values of two types meet and no declared type is expected
   (alternatives that give a local without a declared type), the build stops, as today: 1.1.43 says
   "two types that must be one: Int and String".
4. **Where a declared type is expected** (a parameter or the result in a signature, a field, an
   operand of a constructor), a value of a member type holds. A type parameter that stands only in
   the fields of the constructors, and not inside a function type, follows its member:
   `Result T ChanErr` holds where `Result T AppErr` is expected. For ADR-0029 this is a unification
   with a direction, at the places where a declared type meets a found one.
5. **The constructors of a union** are those of its members and its own. A cause reached through
   two members is one constructor. A match over a value of the union may take any of them. A value
   that no clause takes gives the run-time error of FR-COMP-017, as for any type. Ridgun does not check
   at build time that a match takes every constructor (1.1.43: a function without a clause for
   `Green` builds and stops at run time), and this decision does not add that check.
6. **At run time** a value keeps the tag of its constructor. Within a union, no two constructors
   have the same tag.
7. **Built-ins** (ADR-0033, the last tier of every scope, as `Maybe` in FR-COMP-013):
   `type Result T E = Ok T | Err E`, `type Timeout = Timeout`, `type ChanErr = Timeout`. A module that
   declares its own `Result`, `Ok`, `Err` or `Timeout` uses its own there (ADR-0031 rule 1). In that
   module the built-in constructors are written with their type: `Result.Ok`, `Timeout.Timeout`
   (the spelling `T.c` of FINDINGS A135).
8. **`receive from timeout ch n`** gives `Result T ChanErr`, where `T` is what `receive from ch`
   gives. The timeout is its only cause today.

## Why
- Everything is declared and named. A misspelt cause does not build, and every constructor belongs
  to a declared type.
- A cause is declared once and can be in several groups, with nothing around it.
- The compiler never invents a type: a union exists only where a program declares it.
- A group is declared where it is used, so it can take the types of other modules without changing
  them. Java and Kotlin declare it in the case instead.

## Not chosen
- Options 1 to 4, for the reasons above.
- Unions without a name in a signature (`Err (ChanErr | FileErr)`), which Scala 3 allows. Such a type
  has no name to document or to write in another signature, and the compiler would make types from
  what a function gives.
- A check at build time that a match takes every constructor. It is a rule for every type, not for
  unions, and no rule of the language asks for it today.

## Consequences
- The type checker learns rules 2, 4 and 5. The registry gets three types, and
  `receive_from_timeout` gets its type.
- The back ends tell apart the constructors of the members of a union (rule 6).
- The other built-ins that can fail keep their results; this decision does not change them. On
  1.1.43, `read file` of a missing file gives `""` and `str to int "abc"` gives `0`.
- docs/lang/spec.md (sum types, the table of built-ins of channels and agents) and chapter 7 of the
  book are rewritten when this is implemented.
