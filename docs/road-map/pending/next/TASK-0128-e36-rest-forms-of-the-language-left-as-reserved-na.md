---
id: TASK-0128
title: E36 rest: forms of the language left as reserved names become nodes
status: pending             # pending | going-on | blocked | completed
created: 2026-12-12
completed:
requirements: [FR-COMP-012]
tests: []                   # TS-* to automate
security: []                # VUL-* to address
context_files: [docs/compiler/FINDINGS.md, src/main/ridgun/lib/middle/lower/compiler.ridgun, src/main/ridgun/lib/front/read/parser.ridgun, src/main/ridgun/lib/front/check/typecheck.ridgun, docs/requirements/decisions/ADR-0043-a-form-of-the-language-is-a-node-not-a-call.md]
scope: []                   # paths/globs this task will change (aix task start warns when two going-on tasks overlap)
owner:                      # the seat that holds it (agent-001 ...), signed by aix task start
claimed:
claimed_by:                 # tool user@host behind the seat at that moment (stays after the seat is released)
policy:                     # a cycle for this task only (hotfix, release, ...); empty = the project's (aix policy)
---
# TASK-0000 — Title

## Goal (one sentence)
No form of the language is told from a call by its text: `__cpuvar__`, `__cpu__<instr>`, `:into:`, `:intoval:`, `:as:`, `:tensor-pat:`, `#i/#r/#s/#t`, `#C(a,b)`, `:reps:`, `:tup-rp:`, `:inl-` and the ":" tests of `is pure inline stmt` and `move part pat names` are nodes with their kind (ADR-0043).
## Plan
- [ ] Inventory by grep of each spelling
- [ ] Each spelling becomes a kind of EForm / pattern node
- [ ] grep shows none left
- [ ] Own cases per family; fixed point; install; commit
- [ ] FINDINGS E36 closed only when the inventory is empty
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
