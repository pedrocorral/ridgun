---
id: TASK-0166
title: Gate once, after every task above is done
status: pending             # pending | going-on | blocked | completed
created: 2026-12-12
completed:
requirements: []
tests: []                   # TS-* to automate
security: []                # VUL-* to address
context_files: [tests/gate.sh, docs/compiler/FINDINGS.md]
scope: []                   # paths/globs this task will change (aix task start warns when two going-on tasks overlap)
owner:                      # the seat that holds it (agent-001 ...), signed by aix task start
claimed:
claimed_by:                 # tool user@host behind the seat at that moment (stays after the seat is released)
policy:                     # a cycle for this task only (hotfix, release, ...); empty = the project's (aix policy)
---
# TASK-0000 — Title

## Goal (one sentence)
Run `tests/gate.sh` once in the background after all fixes are installed, and report every FAIL with its reason (the library case `strings/stdlib_imports_outside_project` fails until ridgun-libs fixes `c u8 len` and `a2 u8 len`).
## Plan
- [ ] All other tasks of this list done
- [ ] `timeout 14400 sh tests/gate.sh <dir>` in the background
- [ ] Report every FAIL with its reason
- [ ] Fix by the general rule and gate again only for real faults
## Progress log (append-only, newest last)
- 2026-12-12: created from the list of open faults (session of 1.1.67).
## Files changed (keep current)
-
## Verification performed (command → result, newest last)
-
## Exact next actions
1.
## Decisions / open questions
## Definition of done checklist
- [ ] requirements referenced are `implemented`  - [ ] tests automated & green
- [ ] security entries updated  - [ ] docs INDEX updated  - [ ] coverage matrix regenerated
