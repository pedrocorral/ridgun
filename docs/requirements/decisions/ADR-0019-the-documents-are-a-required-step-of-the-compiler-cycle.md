---
id: ADR-0019
title: The documents are a required step of the cycle of the compiler
status: accepted
date: 2026-11-25
supersedes: []
affects:
  - .aix/custom/policies/compiler.yaml
  - AGENTS.md
  - docs/compiler/INDEX.md
---
# ADR-0019 — The documents are a required step of the cycle of the compiler

## Context
AGENTS.md puts the accepted ADRs and the approved requirements above the source code, and asks for a task for all work. The policy of this project (`compiler`) made every test step required and the step `docs` (`aix docs validate`) advised only. So the tool stopped a change without its tests and let pass a change without its documents.

What that cost, on 2026-11-25:
- Versions 1.0.79, 1.0.80 and 1.0.81 were written from the code, with no task, and their reasons were only in commit messages and comments.
- FR-COMP-034 (point 8) and ADR-0017 said that WebAssembly and the pure encoder run the portable definition of a processor operation as an ordinary function. It was found again through failing tests, after the code was written.
- `docs/compiler/` was behind its sources by 173 functions without a row and about 60 rows of functions that no longer exist; `aix docs validate` gave 16 errors, 11 of them requirements marked `implemented` with no `@implements` marker in the code.
- The search trees of the compiler were given a new order of names four times (1.0.66 to 1.0.79), each one answering the fault of the one before; no document held why the others had lost (ADR-0018 now does).

## Options considered
1. **Leave `docs` advised** and rely on the rule of AGENTS.md. It is what was in force, and it is what failed: a rule the tool does not check is kept only when the agent remembers it.
2. **Make `docs` required in the policy `compiler`.** `aix check` fails and `aix task done` refuses a task while the documents do not validate.
3. **Use the kit's `standard` policy** (spec, tests, threat, implement, style, modularity, security, docs, coverage, audit, review, drift). It checks more, but its steps are those of an application; the steps this compiler needs (several aspects in proportion to the change, the path of a dependent project, build time, parse time) are the ones `compiler` has.

## Decision
Option 2, decided by the owner on 2026-11-25: "from now on we go in earnest; we must leave a record of every decision we take and why".

What a change of the compiler carries, before its task closes:
- the requirement it delivers or touches: statement, acceptance criteria, state;
- an ADR for each choice of design: the options, why each one lost, and the data or the deduction behind it;
- the rows of `docs/compiler/` for every function added, changed or removed;
- the `@implements` marker in the code for a requirement whose state is `implemented`.

A reader starts from the documents: the requirement and the ADR of the area, then `docs/compiler/<file>.md`, then the code to confirm a detail. Code that differs from a requirement is a conflict (`docs/conflicts/open/`), not a thing to reconcile in silence (AGENTS.md rule 1).

## Consequences
- `.aix/custom/policies/compiler.yaml`: `docs` moved from `advised` to `required`. `.aix/` is not in git, so each checkout of this project must carry that line.
- What `aix docs validate` checks is the form: indexes, links, identifiers, markers. It does not check that a row says what its function does, nor that an ADR gives the real reason. That stays with the author and with the review.
- The 16 errors of the day are closed with this decision (markers for FR-COMP-022 to 025, 027 to 029, 032, 033, 035 and FR-VM-003; the indexes of `docs/etc/` and `docs/compiler/closing/`; two texts read as links).
- Still open, written in TASK-0108: no `TS-COMP-*` document exists, and the test cases carry `@tests TS-COMP-034` markers that point at none (AGENTS.md rule 5).
