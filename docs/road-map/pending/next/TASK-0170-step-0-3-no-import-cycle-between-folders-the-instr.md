---
id: TASK-0170
title: Step 0.3: no import cycle between folders; the instruction type out of elf64, the parser out of modules
status: pending             # pending | going-on | blocked | completed
created: 2026-12-13
completed:
requirements: []
tests: []                   # TS-* to automate
security: []                # VUL-* to address
context_files: [docs/compiler/design/STONE.md, docs/compiler/design/02-architecture.md, docs/compiler/design/08-migration.md, src/main/ridgun/lib/back/out/elf64.ridgun, src/main/ridgun/lib/front/meaning/modules.ridgun, src/main/ridgun/lib/front/read/parser.ridgun]
scope: [src/main/ridgun/lib/]
after: []
owner:                      # the seat that holds it (agent-001 ...), signed by aix task start
claimed:
claimed_by:                 # tool user@host behind the seat at that moment (stays after the seat is released)
policy:                     # a cycle for this task only (hotfix, release, ...); empty = the project's (aix policy)
---
# TASK-0170 — Step 0.3: no import cycle between folders; the instruction type out of elf64, the parser out of modules

## Goal (one sentence)
The folders import as the line of 02 says (common, then each folder only those to its left): the native instruction type leaves `elf64.ridgun` for the stage that writes it, and the functions of the parser leave `modules.ridgun` (ADR-0045 step 2).
## Plan
- [ ] The graph of imports between folders, printed, with each import that goes right or closes a cycle
- [ ] The native instruction type and its helpers to their own file, imported by the stages that write and read it
- [ ] The parser's functions out of `modules.ridgun`
- [ ] A check of the import line in the gate (the S1 rule of 01 §9 until `ridgunc lint` exists)
## Progress log (append-only, newest last)
- 2026-12-13: created from docs/compiler/design/08-migration.md (ADR-0047), at the owner's request; it starts after nothing: it may start now.
## Files changed (keep current)
-
## Verification performed (command → result, newest last)
-
## Exact next actions
1. Read the context files; then the first item of the plan.
## Decisions / open questions
- The design (docs/compiler/design) is the owner's: it is read and followed, never edited. Where it seems wrong, the case goes to FINDINGS.
## Definition of done checklist
- [ ] Closed when: No import cycle between folders and no import to the right, checked by the gate.
- [ ] Every new or moved function has its test at its stage (values in, values out)
- [ ] The compiler built by itself builds itself to the same bytes (fixed point)
- [ ] The gate is green, apart from the faults open before the task (FINDINGS), each named
- [ ] No ratchet of 01 §9 went up; the lines of the ratchets lowered where a count fell
- [ ] Installed (bin/ridgunc), committed (+0.0.0.1), docs/compiler/*.md say what is true
- [ ] Nothing of docs/compiler/design edited
