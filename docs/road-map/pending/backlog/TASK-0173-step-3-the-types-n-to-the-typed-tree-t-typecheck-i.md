---
id: TASK-0173
title: Step 3: the types, N to the typed tree T; typecheck, infer and analyzer deleted
status: pending             # pending | going-on | blocked | completed
created: 2026-12-13
completed:
requirements: [FR-COMP-042, FR-COMP-013, FR-COMP-038, FR-COMP-040]
tests: []                   # TS-* to automate
security: []                # VUL-* to address
context_files: [docs/compiler/design/STONE.md, docs/compiler/design/03-data.md, docs/compiler/design/05-check.md, docs/compiler/design/08-migration.md, docs/compiler/design/11-compose-types.md, docs/compiler/design/12-compose-checks.md]
scope: [src/main/ridgun/lib/front/check/, src/main/ridgun/lib/driver/adapters/]
after: [TASK-0172]
owner:                      # the seat that holds it (agent-001 ...), signed by aix task start
claimed:
claimed_by:                 # tool user@host behind the seat at that moment (stays after the seat is released)
policy:                     # a cycle for this task only (hotfix, release, ...); empty = the project's (aix policy)
---
# TASK-0173 — Step 3: the types, N to the typed tree T; typecheck, infer and analyzer deleted

## Goal (one sentence)
The checks of 05: type, unify, infer, the typed tree T, matrix, cover, marks and safety with the verifier and dump of T; adapter A3 (T to the old tree and facts); `typecheck.ridgun`, `infer/`, `analyzer.ridgun` and `fuse/check.ridgun` deleted.
## Plan
- [ ] Split in tasks of a day before it starts
- [ ] T, its verifier and its printer first
- [ ] The agent step as a type the inference can say (FINDINGS E50), and the restriction of operands (E54), decided in 05 before code
- [ ] The errors of the types (`RTypeError`) are `Diag` at the span of their cause, made by the stage, said by the driver through `diag lines`; `kind word` and `format fault` go, with one list of words for the kinds (`docs/compiler/diag.md`); the cases whose text changes say so (moved from TASK-0169)
- [ ] A3 and the comparison run; each program that built only by first-branch typing goes to the owner (08 step 3, expect)
- [ ] In the change that makes T the path: delete the old checker and A2
- [ ] The calls of `key map get` (a value for a missing key) in the files this step writes again go: each place says what a missing key means (a case of its own, a `Diag`, or `ice`); the ratchet "a value for a missing key" is lowered to what is left
## Progress log (append-only, newest last)
- 2026-12-13: created from docs/compiler/design/08-migration.md (ADR-0047), at the owner's request; it starts after TASK-0172.
## Files changed (keep current)
-
## Verification performed (command → result, newest last)
-
## Exact next actions
1. Read the context files; then the first item of the plan.
## Decisions / open questions
- The design (docs/compiler/design) is the owner's: it is read and followed, never edited. Where it seems wrong, the case goes to FINDINGS.
## Definition of done checklist
- [ ] Closed when: The comparison run is clean; the inventories of ADR-0029 and ADR-0009 (checker side) have no row whose function is still in the sources (08 step 3).
- [ ] Every new or moved function has its test at its stage (values in, values out)
- [ ] The compiler built by itself builds itself to the same bytes (fixed point)
- [ ] The gate is green, apart from the faults open before the task (FINDINGS), each named
- [ ] No ratchet of 01 §9 went up; the lines of the ratchets lowered where a count fell
- [ ] Installed (bin/ridgunc), committed (+0.0.0.1), docs/compiler/*.md say what is true
- [ ] Nothing of docs/compiler/design edited
