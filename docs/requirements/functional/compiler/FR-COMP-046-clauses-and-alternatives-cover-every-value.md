---
id: FR-COMP-046
title: The clauses of a function and the alternatives on a value cover every value; the build checks it
status: approved
priority: must
created: 2026-12-12
updated: 2026-12-12
depends_on:
  - FR-COMP-017
  - FR-COMP-038
  - FR-COMP-045
related:
  - ADR-0040
  - ADR-0044
  - ADR-0039
  - ADR-0035
  - ADR-0031
verified_by:
  - TS-COMP-046
---
# FR-COMP-046 — Clauses and alternatives cover every value

## Statement
1. **Where.** The clauses of a function or an operator (`fn ::`, `op ::`), and the alternatives on a value (`v ->`, `(| … )`), SHALL cover every value of the type they match. Guards keep FR-COMP-038, Guards 5.
2. **What covers.**
   - A name, `_` in a clause, and `otherwise` SHALL cover every value.
   - A type with constructors SHALL be covered when every constructor appears, each with its fields covered. This holds for a declared sum type, a record, `Bool`, `Maybe`, `Result`, and a named union (its constructors are those of its members and its own, FR-COMP-045).
   - A list SHALL be covered by `[]` together with `(x:rest)`, where `x` and `rest` are covered.
   - A tuple SHALL be covered when every combination of its elements is covered.
   - A literal SHALL cover its own value only.
   - A tensor pattern that writes its rank (`(Tensor[U8 * r * c] g)`) SHALL cover the tensors of that rank whose dimensions its own patterns cover; one that does not write its rank (`(Tensor[U8] t)`, `(Tensor[U8 ^ k] t)`) SHALL cover every tensor. A tensor type that writes its rank (`Tensor[Int * 2]`) has that rank only; one that does not (`Tensor[U8]`) has ranks without end (from 1.1.63, FINDINGS A175).
   - A value of a type parameter SHALL be covered only by a pattern that covers every value.
   - An alternative with a condition (`| p and c =>`) SHALL cover nothing.
3. **The error.** Clauses or alternatives that leave a value uncovered SHALL stop the build. The error SHALL:
   - be held by the function that holds them, at their place;
   - name one value that is not covered, written as a pattern;
   - say that a clause or an alternative for it, or one that covers every value, makes the build pass.
4. **Run time.** A program that builds SHALL NOT stop with the run-time error of FR-COMP-017 point 2. If that check is reached, it SHALL be said as an internal error of the compiler, naming the function of the program that holds the clauses or the alternatives.
5. **What no value reaches** (ADR-0044, from 1.1.63). A clause or an alternative SHALL be reached: some value it takes SHALL be left by the clauses or the alternatives before it that take every value they take (those without guards, or whose guards end with `otherwise`; an alternative with a condition takes nothing for those after it). One that is not reached SHALL stop the build. The error SHALL:
   - be held by the function that holds it, an alternative at the first constructor it writes;
   - write its patterns as the program wrote them;
   - say that removing it, or writing it before the clause or the alternative that takes its values, makes the build pass.

## Rationale
See ADR-0040. Up to 1.1.52, a value that no clause or alternative takes builds, and the program stops when it runs. For alternatives, the message names `__rg_lambda_0`, a function the program does not have (FINDINGS A153). Forcing `otherwise` everywhere was not chosen. On a type with constructors, it is never taken, and a constructor added later falls into it without a word.

## Acceptance Criteria
- **AC-1:** `fn :: f Int => Int` with the clauses `f 1 = 10` and `f 2 = 20` stops the build. The error names `f`, its place, and an `Int` other than 1 and 2. With a third clause `f n = 0`, it builds.
- **AC-2:** alternatives `m -> | Some n => n` on a `Maybe Int` stop the build and name `Nothing`. With `| Nothing => 0` added, they build, with no `otherwise`.
- **AC-3:** a match over the union `AppErr = FileErr | NotFound` with no clause for `NotFound` stops the build and names `NotFound`. This replaces FR-COMP-045 AC-7.
- **AC-4:** `[]` with `(x:rest)` covers a list. `[]` with `[x]` does not, and the error names a list of two elements or more.
- **AC-5:** the alternatives `| (True, _) =>` and `| (_, True) =>` stop the build and name `(False, False)`.
- **AC-6:** `| n and n > 0 =>` followed by `| n and n <= 0 =>` stops the build: conditions are not read, as for guards.
- **AC-7:** a constructor added to a declared type stops the build at every match that does not take it.
- **AC-9:** `kname KA n = "a"`, `kname k n = "other"`, `kname KC n = "c"` stop the build and name the clause with the patterns `KC n`. The alternatives `| (True, _) =>`, `| (_, True) =>`, `| (True, True) =>` stop the build and name `(True, True)`. An alternative with a condition, followed by one with the same pattern, builds.
- **AC-10:** `size of (Tensor[U8 * n] _) = n` alone, on `Tensor[U8]`, stops the build and names `(Tensor[_ * _ * _] _)`, a tensor of rank 2. With `size of _ = 0` added it builds. On `Tensor[Int * 2]` the clause of rank 1 alone builds. A clause `(Tensor[Int * 3] v)` after `(Tensor[Int * n] v)` is never reached.
- **AC-8:** the compiler and `stable` build with the check. The cases that read the run-time error (ADR-0040 `affects`) become cases of the build error.

## Implementation
Built in 1.1.56 (2026-12-12).
- `src/main/ridgun/lib/front/check/cover.ridgun`: the patterns of the clauses are the rows of a matrix, one column for
  each parameter; a value no row takes is found by the algorithm of usefulness of Maranget (ADR-0040)
  and given back as patterns (`cover missing`). A column of a type with constructors is split by them
  when every one stands at the head of some row; any other column (`Int`, `Real`, `String`, `Char`, a
  tensor whose type does not write its rank, a function, a type parameter) is covered only by a row that
  takes every value, and the value it names is a literal no row writes (`0`, `""`), a tensor of the first
  rank no row writes, or `_`. A tensor pattern that writes its rank is the constructor `#t<rank>`, with a
  column of `Int` for each dimension (`cover normal`); a tensor type that writes its rank has that one
  constructor (`cover ctors`). Up to 1.1.62 every tensor pattern took every value (FINDINGS A175). A column whose type the checker did not find
  takes the type that has every constructor its patterns write.
- `typecheck.ridgun` (`cover errs`): every function and every function the alternatives were lifted to,
  with the types of their parameters (the signature, or what the walk of the callers found for a lifted
  one); the constructors of every declared type, built-in or of the program, a union with its own and
  those of every type it reaches (`cover table of`). A clause covers what its patterns cover when it has
  no guards or its guards end with `otherwise`; an alternative with a condition has it in every guard
  (`alternative case`), so it covers nothing. The names a lifted function captures, the same name first
  in every clause, are not part of the value the message writes (`cover captured`).
- The error: held by the function (`errors in holders` gives alternatives to their holder), at the
  place of its declaration, or for alternatives at the first constructor they write.
- `compiler.ridgun` (`no match msg`): the stop that stays is "internal error of the compiler: no clause
  of '<function of the program>' took the value it was given".
- A function with another error (a syntax error in it, or an error the other checks hold by it) is
  not checked: the reading drops or changes the clause the error is in, and a value "no clause takes"
  would only repeat that fault (one fault, one message). It is checked once it builds without it.
- The whole check waits while a declaration could not be read or was refused (an error of the file,
  held in the fourth list of the program since 1.1.58, ADR-0042; an `expand type` of the opaque type of
  another module) or a type declaration has an error: those add or drop constructors, and what the check says would follow from them.
- The type of a column is its declared type when that type has every constructor the column writes;
  else the type that declares the constructor written (the map of the declarers of the constructors,
  apart from the map of the types since 1.1.68.13; up to then `of:<constructor>` in one map). A type of the
  program named like a built-in one (ADR-0033 rule 2) shares its name, not its constructors.
- AC-8: the check found fifteen places in the compiler's own source (FINDINGS A164), none in the
  prelude, one in `stable` (`fmt format clause line`, formatter.ridgun) and four in `hashmap.ridgun`
  of the library `stable` takes from `.stable/deps` (`hm vt`, `hm grow dense`, `hm put go`,
  `hm add go`), which its own project changes. A value the language can give got its clause; a value an earlier pass removes
  (a spine, an operator mark, alternatives or a place in the lowering, `sys os` and `NCallRuntime` in a
  back end that never gets them, a choice among no name in the reading of names) got a clause that says
  the internal error and stops with exit 70, the convention the compiler already had (`known fn id`).
  Why not `_ => ...` with a default value: a default hides the fault the check is there to find.

Point 5 built in 1.1.63 (2026-12-12).
- `cover.ridgun`: a clause is reached when its row is useful against the rows of the clauses before it
  that take every value they take (`cover clauses unreached`, `cover useful`): the same algorithm as
  for a missing value, asked whether a row adds a value. A row of a sequence binding is a row of `_`.
- `typecheck.ridgun` (`cover fn errs`, `cover unreached errs`): a function says its missing value and
  its clauses not reached; alternatives are said at the place of their first constructor, without the
  names the lifted function captures. The patterns are written back as the program wrote them
  (`cover text`, `name@p`, a tensor pattern with its dimensions).
- What the check found: in the compiler, the clause of `s.f = e` in `rewrite form` (FINDINGS A173), a
  second `held by _ e = e` in compiler.ridgun, and a clause of `parse atom base` for `() => e` after
  the one for `()` (FINDINGS A174); in `stable`, nothing. In the cases, the example of merged clauses of
  FR-COMP-005 (its `_` took nothing, now it takes `DbError`), an `otherwise` after alternatives that
  took every `Maybe Int`, and with the tensor patterns by rank (FINDINGS A175) nine functions on tensors
  that took some ranks only; each got a clause for the others, as a program must.

Why not other ways: forcing `otherwise` (ADR-0040 option 1), a warning (option 3) and only a better
message (option 2) leave a program that builds and stops; see ADR-0040.
