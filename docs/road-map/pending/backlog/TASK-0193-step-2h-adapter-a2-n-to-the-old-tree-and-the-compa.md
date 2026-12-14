---
id: TASK-0193
title: Step 2h: adapter A2 (N to the old tree) and the comparison run
status: pending             # pending | going-on | blocked | completed
created: 2026-12-14
completed:
requirements: [FR-COMP-047]
tests: []                   # TS-* to automate
security: []                # VUL-* to address
context_files: [docs/compiler/design/STONE.md, docs/compiler/design/03-data.md, docs/compiler/design/04-front.md, docs/compiler/design/08-migration.md]
scope: [src/main/ridgun/lib/driver/adapters/, tests/runtime/]
parent: TASK-0172
owner:                      # the seat that holds it (agent-001 ...), signed by aix task start
claimed:
claimed_by:                 # tool user@host behind the seat at that moment (stays after the seat is released)
policy:                     # a cycle for this task only (hotfix, release, ...); empty = the project's (aix policy)
---
# TASK-0193 — Step 2h: adapter A2 (N to the old tree) and the comparison run

## Goal (one sentence)
Adapter A2 (08 step 2): `N → RProgram`, the one function that still knows the spellings the old checker and lowering expect, and the comparison run: the old stage, and the new stage plus the adapter, print the same.
## Plan
- [ ] `driver/adapters/a2`: N to the old tree, names spelled as the old checker and lowering read them; the reserved-names ratchet counts only this file
- [ ] The comparison run over every source of the suites and of the compiler: the print of the old tree from the old reader and from N plus A2; each difference classified (an error of the old reader, of the new, or a decided one in FINDINGS)
- [ ] A script of tests/runtime for the comparison, in the gate
## Progress log (append-only, newest last)
- 2026-12-14: created by splitting TASK-0172 (08 step 2) into tasks of a day.
## Files changed (keep current)
-
## Verification performed (command → result, newest last)
-
## Exact next actions
1. Read the context files; then the first item of the plan.
## Decisions / open questions
- The design (docs/compiler/design) is the owner's: it is read and followed, never edited. Where it seems wrong, the case goes to FINDINGS.
- The measure of growth is the rule of tests/runtime/growth.sh (ASSUMPTIONS A35).
## Definition of done checklist
- [ ] Closed when: the comparison run is clean (08 step 2, closed when).
- [ ] Every new or moved function has its test at its stage (values in, values out)
- [ ] The compiler built by itself builds itself to the same bytes (fixed point)
- [ ] No ratchet of 01 §9 went up; the lines of the ratchets lowered where a count fell
- [ ] Installed (bin/ridgunc), committed (+0.0.0.1), docs/compiler/*.md say what is true
- [ ] Nothing of docs/compiler/design edited
