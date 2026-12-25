---
id: TASK-0137
title: RG-019: `stable check` skips modules in subfolders of `lib/` that no program imports
status: pending             # pending | going-on | blocked | completed
created: 2026-12-12
completed:
requirements: []
tests: []                   # TS-* to automate
security: []                # VUL-* to address
context_files: [src/main/ridgun/stable/main.ridgun, /home/boogie/ridgun/solstice/docs/ridgun-compiler/register.md, /home/boogie/ridgun/solstice/docs/ridgun-compiler/language.md]
scope: []                   # paths/globs this task will change (aix task start warns when two going-on tasks overlap)
owner:                      # the seat that holds it (agent-001 ...), signed by aix task start
claimed:
claimed_by:                 # tool user@host behind the seat at that moment (stays after the seat is released)
policy:                     # a cycle for this task only (hotfix, release, ...); empty = the project's (aix policy)
---
# TASK-0000 — Title

## Goal (one sentence)
Reproduce Solstice's RG-019 on ridgunc 1.1.67 with the repro of its register; if it still fails, fix it by the general rule of its family and add the case; if it no longer fails, add the case that shows it and tell Solstice in their register.
## Plan
- [ ] Run the repro of RG-019 from /home/boogie/ridgun/solstice/docs/ridgun-compiler/language.md or its register row on 1.1.67 (timeout + ulimit)
- [ ] Classify: patch or implementation error, or no longer a fault
- [ ] Fix by the general rule (docs first: FR/ADR, FINDINGS row)
- [ ] Own cases one by one, then the 3-build fixed point; install and commit +0.0.1
- [ ] Write the result into Solstice's register row (status, version)
## Progress log (append-only, newest last)
- 2026-12-12: created from the list of open faults (session of 1.1.67).
- 2026-12-13: still fails on 1.1.68: `stable check` reads `lib/<a>/<b>/x.ridgun` two levels deep only (stable.md:65,163).
- 2026-12-25: `ridgunc modules` gives the sources of a folder at any depth and `stable` takes them from it (FR-TOOL-008); it walks no folder itself. The case is in run-stable.sh: a source four folders down, imported by no program, is checked and formatted. To be closed when the gate has held with it.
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
