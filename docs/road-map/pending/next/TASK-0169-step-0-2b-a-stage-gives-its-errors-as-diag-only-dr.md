---
id: TASK-0169
title: Step 0.2b: a stage gives its errors as Diag; only driver/ prints and exits
status: pending             # pending | going-on | blocked | completed
created: 2026-12-13
completed:
requirements: [FR-COMP-041]
tests: []                   # TS-* to automate
security: []                # VUL-* to address
context_files: [docs/compiler/design/STONE.md, docs/compiler/design/02-architecture.md, docs/compiler/design/08-migration.md, src/main/ridgun/lib/common/diag.ridgun, src/main/ridgun/lib/front/meaning/resolve.ridgun, src/main/ridgun/lib/front/meaning/modules.ridgun, src/main/ridgun/lib/middle/lower/compiler.ridgun, src/main/ridgun/ridgunc/main.ridgun]
scope: [src/main/ridgun/lib/front/, src/main/ridgun/lib/middle/, src/main/ridgun/lib/back/, src/main/ridgun/lib/driver/, src/main/ridgun/ridgunc/main.ridgun]
after: [TASK-0168, TASK-0167]
owner:                      # the seat that holds it (agent-001 ...), signed by aix task start
claimed:
claimed_by:                 # tool user@host behind the seat at that moment (stays after the seat is released)
policy:                     # a cycle for this task only (hotfix, release, ...); empty = the project's (aix policy)
---
# TASK-0169 — Step 0.2b: a stage gives its errors as Diag; only driver/ prints and exits

## Goal (one sentence)
No stage prints or exits: each gives its result and a list of `Diag`; `driver/report` sorts them by file and place, prints them once and decides the exit code (02, the driver, points 2 and 3).
## Plan
- [ ] Inventory: each call of an I/O built-in left outside `driver/` (`sh tests/runtime/run-ratchets.sh` counts 52 after TASK-0167): `front/`, `middle/`, `common/timing`, `tools/structure`, and the refusals inside `back/` that TASK-0167 left because they need `Diag` or `ice` (`arm64 too far`, `arm64 too many slots`, `arm64 checked`, `unsigned target error`, `wasm bad runtime`, `wasm rt call`, `x86 flat placed`, `back end fault`, `lookup label offset`, `patch ud2 fail`)
- [ ] The errors the stages give today (`RTypeError`, `RError`) are written as `Diag` by one function each, at the edge, until the stages give `Diag` themselves (steps 2 and 3)
- [ ] `--timings` and the dumps go to the driver: a stage does not read the clock
- [ ] `common/diag` needs a span for every error (its printer has no place-less form, 02): each error of today that has no place (`Fault k "" t`, `type error: …`) gets the span of what it is about (a whole file is the span of its bytes); the cases whose text changes say so
- [ ] `kind word` and `format fault` of `typecheck` go when the errors print through `diag lines`: one list of words for the kinds (`docs/compiler/diag.md`)
- [ ] One file at a time, a commit each; the cases of errors say whether a message moved or changed
- [ ] The I/O ratchet reaches 0 outside `driver/` and `ridgunc/main.ridgun`
## Progress log (append-only, newest last)
- 2026-12-13: created from docs/compiler/design/08-migration.md (ADR-0047), at the owner's request; it starts after TASK-0168, TASK-0167.
## Files changed (keep current)
-
## Verification performed (command → result, newest last)
-
## Exact next actions
1. Read the context files; then the first item of the plan.
## Decisions / open questions
- The design (docs/compiler/design) is the owner's: it is read and followed, never edited. Where it seems wrong, the case goes to FINDINGS.
## Definition of done checklist
- [ ] Closed when: The I/O ratchet is 0 outside `driver/`; every stage is a function the driver calls (08 step 0, closed when).
- [ ] Every new or moved function has its test at its stage (values in, values out)
- [ ] The compiler built by itself builds itself to the same bytes (fixed point)
- [ ] The gate is green, apart from the faults open before the task (FINDINGS), each named
- [ ] No ratchet of 01 §9 went up; the lines of the ratchets lowered where a count fell
- [ ] Installed (bin/ridgunc), committed (+0.0.0.1), docs/compiler/*.md say what is true
- [ ] Nothing of docs/compiler/design edited
