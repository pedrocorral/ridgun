---
id: ADR-0039
title: Errors are values of declared types, grouped by named unions of declared types; receive from timeout gives Result T ReplyErr
status: accepted
date: 2026-12-11
supersedes: [the result `TyUnknown` of `receive from timeout` (FINDINGS A80, since 1.1.32)]
affects:
  - src/main/ridgun/lib/common/ast.ridgun (`TypeMember`, a member of a union)
  - src/main/ridgun/lib/front/read/parser.ridgun (`with members`: a member is decided by the scope of its declaration; `ctor in scope`: a built-in constructor the program also has is written with its type)
  - src/main/ridgun/lib/front/check/typecheck.ridgun and src/main/ridgun/lib/front/check/infer/mod.ridgun (`holds` and `hold`: a value of a member where its union is expected; the constructors and the limits of a union)
  - src/main/ridgun/lib/common/builtins.ridgun (`Result`, `Timeout`, `ChanErr`; the type of `receive_from_timeout`)
  - src/main/ridgun/lib/middle/lower/compiler.ridgun (the copy of a value of a union: by the constructors of its members)
  - FR-COMP-045 (new), FR-COMP-013 (built-in `Maybe`), FR-COMP-017 (a value no clause takes)
  - ADR-0029 (unification), ADR-0031 (rule 1, the tiers), ADR-0033 (the registry)
  - docs/lang/spec.md (sum types; the agent and channel built-ins), docs/book (chapter 7)
  - FINDINGS A80
---
# ADR-0039 — Errors are declared types, grouped by named unions

**Changed on 2026-12-22 by the owner** (FR-COMP-009 points 2 to 4, AC-16): the built-in union is
`type ReplyErr = Timeout | Stopped`, with `type Stopped = Stopped`, and `ChanErr` is not in the
language. `receive from timeout r n` waits for the reply in the place `r` and gives `Result T ReplyErr`:
`Err Stopped` when the agent was stopped before it began the message. Why: the language has no channel
for the old name to mean, and a stopped agent is a second cause, which is what a union of causes is
for. Every rule below stands as it is, and reads `ReplyErr` where it was written with `ChanErr`.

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
   A member with the name of the type it declares is its constructor, as rule 7 writes it
   (`type Timeout = Timeout`), not a union with itself. A member written with its module
   (`type HttpConfig = http.Config`) is an alias of that type, as FR-COMP-012 point 2 says; only the
   name alone makes a member. (Found while implementing, 2026-12-11: up to 1.1.45 the module pass
   also took `type A = B`, with `B` a type of the program written alone, for an alias of `B`
   (`is single variant alias`). No requirement asked for that reading, and no case, source or
   document of the repository wrote it; rule 1 replaces it.)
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
   `Green` builds and stops at run time), and this decision does not add that check. ADR-0040 (2026-12-12)
   adds it: a match that takes no clause for a constructor of the union will not build (FR-COMP-046).
6. **At run time** a value keeps the tag of its constructor: its name and its number of fields.
   Within a union, no two constructors have the same tag: a union whose constructors would have two
   with one tag (two types of a module may share a constructor, FR-COMP-005) does not build, and the
   error names both types.
7. **Built-ins** (ADR-0033, the last tier of every scope, as `Maybe` in FR-COMP-013):
   `type Result T E = Ok T | Err E`, `type Timeout = Timeout`, `type ChanErr = Timeout`. A module that
   declares its own `Result`, `Ok`, `Err` or `Timeout` uses its own there (ADR-0031 rule 1). In that
   module the built-in constructors are written with their type: `Result.Ok`, `Timeout.Timeout`
   (the spelling `T.c` of FINDINGS A135). They are declared where `Maybe` is, in the registry of the
   compiler, and the same rule holds for `Maybe` and the other built-in constructors.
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
- Nothing changes in the back ends or in the runtime: a value of a union is a value of its member,
  with the tag it has (rule 6).
- The other built-ins that can fail keep their results; this decision does not change them. On
  1.1.43, `read file` of a missing file gives `""` and `str to int "abc"` gives `0`.
- docs/lang/spec.md (sum types, the table of built-ins of channels and agents) and chapter 7 of the
  book are rewritten when this is implemented.

## Implementation (1.1.46, 2026-12-11)
- **Members (rule 1).** A variant is a constructor (`TypeVariant`) or a member (`TypeMember`, ast). The
  reading of the file gives constructors; the module pass makes the members (`with members`), after
  the table of the types and before those of the constructors, by the scope of the declaration: the
  own modules, the imports, the prelude, then the built-in types. Not chosen: the reading of the
  file, which has no scope; the checker, after the tables of the constructors took the member for one
  (`type FileErr = NotFound` would be a second constructor `NotFound`, without fields). Up to 1.1.45
  the module pass also took an unqualified `type A = B` for an alias of `B`, so `type Late = Late`
  was an alias of itself and did not build (FINDINGS A143).
- **Where a declared type is expected (rule 4).** `hold` (infer) is `unify` with one more case: a
  type is a member of the union expected, and the arguments of a type follow theirs where its
  parameter follows (`follows table`: a parameter that stands in the fields of the constructors and
  not in a function type, a tensor or a type whose parameter does not follow; lists and tuples follow;
  `Agent`, `SinkAgent` and function types do not). The checker asks it (`holds`, found then expected)
  at 15 places: a result of a body or of a guard, an argument of a function or of a constructor
  (fixed, variadic, of a chain, of a record call), an overload, a field of a record, a constructor
  looked up for its type, what an agent takes or keeps. Every other place where two types meet asks
  `agree`, as before, and so does a type variable bound by two arguments: it is one type (rule 3).
  Not chosen: the members in the table of `embeds`, which `unify` reads both ways: an `AppErr` would
  hold where a `ChanErr` is expected, and two alternatives of a local would be a member and its union.
- **Matches (rule 5).** A constructor of a member is a constructor of each union that reaches it
  (`union ctor types`), so the pattern `Timeout` fits a value of `AppErr`.
- **Tags (rule 6).** `union errs`: a union with type parameters, a member with type parameters, a
  union that holds itself (named by the way round, `Ping, Pong, Ping`), and two constructors of one
  name and number of fields from two types stop the build at the declaration. Not chosen: a tag with
  the name of the type, which every match would compare and the runtime of agents would write
  (`Ok`, `Err`, `Timeout`), for unions that hold two types of one constructor only.
- **Built-ins (rule 7).** `Result`, `Timeout` and `ChanErr` are in the registry, as `Maybe`
  (`builtin typedefs`, `is runtime type`, `generic runtime types`, `runtime ctor fields`). Not chosen:
  their declaration in the prelude. Tried on 2026-12-11: a program with its own `Result` or its own
  `Timeout Int` did not build, because the types and constructors of the prelude take part in the
  collisions of the modules as those of any module. A built-in constructor that a type of the program
  also has is written with its type by the module pass (`ctor in scope`: `Timeout.Timeout`), and the
  checker binds the built-in one by that spelling only (`builtin typedefs hidden by`). Up to 1.1.45
  both were the name alone, and the order of the bindings chose: a program's `Some Int` hid the
  built-in `Some`, and the `Timeout` without fields hid a program's `Timeout Int` ("'Timeout' is not
  a function").
- **Copies.** A value of a union sent to another thread is copied by the constructors of its members
  (`member variants`, compiler), and a union holds a `mut` field when a member does.
- **Cost.** The members, the constructors of the unions, their limits and the parameters that follow
  are made once, through maps by name (`typedef map`). 800 unions of two levels, each matched by one
  function: the check takes 845 ms, against 701 ms over sum types with the same constructors; peak
  memory 342 and 318 MB (tests/runtime/run-build-time.sh).

## Progress
- 1.1.46 (2026-12-11): implemented as above. Cases: tests/cases/adts (14) and
  tests/cases/agents/receive_from_timeout_gives_a_result_of_reply_err (TS-COMP-045). FINDINGS A80
  and A143 fixed. Found on the way: FINDINGS A144 (the check of n sum types each matched by a
  function grows faster than n, without unions too).
