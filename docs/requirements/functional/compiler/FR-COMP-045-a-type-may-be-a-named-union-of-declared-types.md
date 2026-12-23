---
id: FR-COMP-045
title: A type may be a named union of declared types; receive from timeout gives Result T ReplyErr
status: implemented
priority: must
created: 2026-12-11
updated: 2026-12-22
depends_on:
  - FR-COMP-013
  - FR-COMP-017
related:
  - ADR-0039
  - ADR-0029
  - ADR-0031
  - ADR-0033
  - ADR-0040
verified_by: [TS-COMP-045]
---
# FR-COMP-045 — A named union of declared types

## Statement
1. **Members.** In `type U = M1 | M2 | ...`, a member written as the name alone of a type that the
   module sees, without type parameters, SHALL be that type. Any other member SHALL be a constructor
   of `U`, as before. A member that names a type with parameters, a union with type parameters and
   a cycle of unions SHALL stop the build with an error that names the declaration. A member with
   the name of the type it declares SHALL be its constructor (`type Timeout = Timeout`). A member
   written with its module (`type L = m.T`) SHALL stay an alias of that type (FR-COMP-012 point 2).
2. **Values.** A value of a member type SHALL be a value of the union, with no constructor around
   it, also through a member that is itself a union.
3. **Where a type is expected.** Where a parameter, a result, a field or an operand of a
   constructor has a declared type, a value of one of its member types SHALL hold. A type parameter
   that stands only in the fields of the constructors of its type, not inside a function type,
   SHALL follow its member: `Result T ReplyErr` holds where `Result T AppErr` is expected.
4. **No other union.** A signature SHALL NOT write a union without a name. Values of two types where
   no declared type is expected SHALL stop the build, as before.
5. **Matches.** A match over a value of a union SHALL take the constructors of its members and its
   own; a cause reached through two members is one constructor. A value no clause takes SHALL give
   the run-time error of FR-COMP-017. (Changed by ADR-0040 on 2026-12-12: from the version that builds
   FR-COMP-046, a match that takes no clause for a constructor of the union does not build.)
6. **Tags.** Within a union no two constructors SHALL have the same tag at run time (the name of the
   constructor and its number of fields): a union whose constructors would have two with one tag SHALL
   stop the build with an error that names both types.
7. **Built-ins.** `type Result T E = Ok T | Err E`, `type Timeout = Timeout`,
   `type Stopped = Stopped` and `type ReplyErr = Timeout | Stopped` SHALL be built-in types, in the last tier of every scope (ADR-0033). A
   module that declares its own `Result`, `Ok`, `Err`, `Timeout` or `Stopped` SHALL use its own, and SHALL
   write the built-in constructors with their type (`Result.Ok`, `Timeout.Timeout`). The same SHALL
   hold for every built-in constructor (`Maybe.Some`).
8. **`receive from timeout r n`**, with `r` the place of a reply (FR-COMP-009 point 3), SHALL have the type `Result T ReplyErr`, where `T` is what
   `receive from r` gives: `Ok v` when the reply is in its place within `n` ms, `Err Stopped` as soon as
   it will never come, because the agent was stopped before it began the message, `Err Timeout` when
   the time passes first.

## Rationale
ADR-0039. Up to 1.1.43 the result of `receive from timeout` had no declared type (`TyUnknown`), and
a program could only print it (FINDINGS A80).

## Acceptance criteria
- **AC-1:** with `type NotFound = NotFound String`, `type FileErr = NotFound` and
  `type AppErr = ReplyErr | FileErr`, a function `=> AppErr` that gives `Timeout` and one that gives
  `NotFound "x"` build, and a match over their results prints the cause of each.
- **AC-2:** a value of `Result Int ReplyErr` given to a parameter of type `Result Int AppErr` builds
  and runs.
- **AC-3:** alternatives that give a `ReplyErr` and a `FileErr` to a local without a declared type stop
  the build with "two types that must be one".
- **AC-4:** `receive from timeout r 10` gives `Err Timeout` when `r` is the place of a message whose
  reply has not come, `Err Stopped` when its agent was stopped before the message, and `Ok 5` once
  the reply `5` is in its place; a match on the three prints each case.
- **AC-5:** `type Unit2 = Box` with `type Box A = Box A` stops the build and names `Box`;
  `type Ping = Pong` with `type Pong = Ping` stops the build and names the way round,
  `Ping, Pong, Ping` (a name of one capital letter is a type variable, so not `type A = B`).
- **AC-8:** a union of `Light` and `Paint`, two types that share the constructor `Red`, stops the
  build and names both types; a type of the program with a constructor `Timeout Int` builds beside
  the built-in `Timeout`, which it writes `Timeout.Timeout`; one with a constructor `Stopped Int` beside the built-in
  `Stopped`, which it writes `Stopped.Stopped`.
- **AC-6:** a module that declares `type Res = Ok Int | Bad` matches the result of
  `receive from timeout` with `Result.Ok v` and `Result.Err Timeout.Timeout`.
- **AC-9:** a match over `AppErr` that has no clause for `Stopped` stops the build and names it, as for
  every constructor of a union (FR-COMP-046); a signature that names `ChanErr` stops the build.
- **AC-7:** a match over `AppErr` that has no clause for `NotFound` builds, and a `NotFound` value
  gives the run-time error of FR-COMP-017. Replaced by FR-COMP-046 AC-3 since 1.1.56, which builds
  FR-COMP-046: the match stops the build and names `(NotFound _)`.

## Implementation
1.1.46 (2026-12-11), as ADR-0039 "Implementation" says. Cases: TS-COMP-045.
Changed on 2026-12-22 by the owner (FR-COMP-009 points 2 and 3, AC-16): the union of the causes was
`ChanErr = Timeout`, a name of the channels the language no longer has, and it said nothing of an
agent that was stopped; it is `ReplyErr = Timeout | Stopped`.
