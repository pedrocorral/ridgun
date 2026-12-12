---
id: ADR-0044
title: A clause or an alternative that no value reaches stops the build
status: accepted
date: 2026-12-12
supersedes:
  - ADR-0040 decision 6 (clauses that are never taken were not included)
affects:
  - FR-COMP-046 (point 5, AC-9), FR-COMP-038 (Alternatives 11 and 13 become cases of this rule), FR-COMP-005 point 3 (the example of merged clauses)
  - src/main/ridgun/lib/front/check/cover.ridgun (`cover useful`, `cover clauses unreached`), src/main/ridgun/lib/front/check/typecheck.ridgun (`cover fn errs`, `cover unreached errs`)
  - the clauses of the compiler, of `stable` and of the libraries of `.stable/deps` that no value reaches
  - docs/lang/spec.md (pattern matching), FINDINGS A173
---
# ADR-0044 — A clause that no value reaches stops the build

## Context
- A clause written after a clause that takes every value it takes is never reached, and the build says nothing. Checked on 2026-12-12 with 1.1.62: `kname KA n = "a"`, `kname k n = "other"`, `kname KC n = "c"` builds, and `kname KC 1` gives `other`.
- The compiler had one such clause, which it did not say: from 1.1.61 the clause of `s.f = e` in `rewrite form` came after the clause that takes every form, and its field was no longer read as a field (FINDINGS A173). No case showed a difference.
- ADR-0040 decision 6 left this out. It kept only what FR-COMP-038 already refuses: a `|` line after `| otherwise =>` or after an alternative of names.
- The check of ADR-0040 already reads the patterns as the rows of a matrix with the algorithm of Maranget. The same algorithm says whether a row is useful after the rows before it (L. Maranget, "Warnings for pattern matching", JFP 17(3), 2007, section 3). A row that is not useful is a clause that no value reaches.

## Options
1. **Keep it out (ADR-0040 decision 6).** The fault of A173 stays possible and silent.
2. **A warning.** ADR-0040 option 3 was not chosen for the same reason: a build that passes keeps the fault. The compiler has no warnings either.
3. **Only a clause after a clause of names and `_`.** This is a special case of the rule. It misses `KA` after `(KA, _)` and `(_, KA)`, and `KC` after the clauses of every constructor.
4. **A clause or an alternative that no value reaches stops the build, by the usefulness of Maranget.** Chosen.

## Decision
1. A clause of a function or an operator is reached when some value it takes is left by the clauses before it that take every value they take. Those are the clauses without guards, or with guards that end with `otherwise`, as in ADR-0040.
2. The same holds for an alternative on a value. An alternative with a condition takes nothing for the alternatives after it, and it is reached or not like any other.
3. A clause or an alternative that is not reached stops the build. The error:
   - is held by the function that holds it (an alternative at the first constructor it writes, ADR-0035);
   - writes its patterns as the program wrote them;
   - says the two ways out: remove it, or write it before the clause that takes its values.
4. A clause whose whole list of patterns is one name in parentheses (`f (args) = ...`) takes every value.

## Consequences
- A program with a clause that no value reaches stops building. This is a breaking change. The note of the version says so.
- The compiler, `stable` and the libraries of `.stable/deps` must pass the check. What the check finds in the compiler is fixed in the version that builds it. Each such clause is removed, or put where it is reached.
- Clauses merged from a second declaration (FR-COMP-005 point 3) are checked as one function. A catch-all of the first declaration that the merged clauses leave nothing to take is never reached and stops the build. The merge joins only declarations of one module (ADR-0030), so the module that wrote the catch-all can remove it. The example of FR-COMP-005 had such a catch-all; it now leaves one constructor to it.
- A tensor pattern was read as taking every value (ADR-0040, 1.1.56). This rule found that it is wrong: `(Tensor[U8 * r * c] g)` takes only tensors of rank 2. A tensor pattern that writes its rank is a constructor of that rank, with one column for each dimension; a tensor type that does not write its rank has ranks without end (FINDINGS A175). Functions that took only some ranks of such a type now stop the build, as FR-COMP-046 point 4 asks.
- FR-COMP-038 Alternatives 11 and 13 (a line after `otherwise`, a line after an alternative of names) are cases of this rule. The reader still says them first, as a syntax error.
- Requirement: FR-COMP-046 point 5 and AC-9.
