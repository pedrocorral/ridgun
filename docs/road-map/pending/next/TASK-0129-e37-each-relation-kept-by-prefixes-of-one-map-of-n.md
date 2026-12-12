---
id: TASK-0129
title: E37: each relation kept by prefixes of one map of names gets its own map
status: pending             # pending | going-on | blocked | completed
created: 2026-12-12
completed:
requirements: []
tests: []                   # TS-* to automate
security: []                # VUL-* to address
context_files: [docs/compiler/FINDINGS.md, src/main/ridgun/lib/middle/lower/compiler.ridgun, src/main/ridgun/lib/front/read/parser.ridgun, src/main/ridgun/lib/front/check/typecheck.ridgun]
scope: []                   # paths/globs this task will change (aix task start warns when two going-on tasks overlap)
owner:                      # the seat that holds it (agent-001 ...), signed by aix task start
claimed:
claimed_by:                 # tool user@host behind the seat at that moment (stays after the seat is released)
policy:                     # a cycle for this task only (hotfix, release, ...); empty = the project's (aix policy)
---
# TASK-0000 — Title

## Goal (one sentence)
The map-key prefixes `#br/#fz/#g/#u/#b`, `:agstep:`, `__user__`/`__app__`, the `"type "` holder, `__multi__`, `__builtin__` and `__opaque__` become one map or one field per relation.
## Plan
- [ ] Inventory by grep
- [ ] One map per relation, read by one function
- [ ] grep shows no prefix left
- [ ] Own cases; fixed point; install; commit
- [ ] FINDINGS E37 closed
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
