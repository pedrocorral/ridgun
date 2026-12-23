---
id: TASK-0177
title: Step 6: close the migration; the old types, the adapters and every ratchet at its goal
status: pending             # pending | going-on | blocked | completed
created: 2026-12-13
completed:
requirements: []
tests: []                   # TS-* to automate
security: []                # VUL-* to address
context_files: [docs/compiler/design/STONE.md, docs/compiler/design/01-rules.md, docs/compiler/design/08-migration.md, docs/compiler/FINDINGS.md]
scope: [src/main/ridgun/lib/common/ast.ridgun, src/main/ridgun/lib/driver/adapters/, docs/compiler/, tests/runtime/run-ratchets.sh]
after: [TASK-0176]
owner:                      # the seat that holds it (agent-001 ...), signed by aix task start
claimed:
claimed_by:                 # tool user@host behind the seat at that moment (stays after the seat is released)
policy:                     # a cycle for this task only (hotfix, release, ...); empty = the project's (aix policy)
---
# TASK-0177 — Step 6: close the migration; the old types, the adapters and every ratchet at its goal

## Goal (one sentence)
The migration is closed: the old types of `common/ast.ridgun` and `driver/adapters` deleted, `docs/compiler/*.md` one file for each new source file, the FINDINGS the types made impossible closed, the decisions this design completes marked done, every ratchet at its goal and a fixed check.
## Plan
- [x] Delete the old types and the adapters
- [x] Bring `docs/compiler/*.md` to the new files
- [x] Close the FINDINGS the types made impossible, each with the type that makes it so
- [x] Mark ADR-0009, 0029, 0032, 0033 and 0045 done, each by a `grep` of its inventory
- [x] Each ratchet at its goal; the script fails on any count over the goal
## Progress log (append-only, newest last)
- 2026-12-13: created from docs/compiler/design/08-migration.md (ADR-0047), at the owner's request; it starts after TASK-0176.
- 2026-12-23 (1.1.68.175): `common/ast.ridgun` and `driver/adapters` are in no commit since 1.1.68.158. Every function and type of the library has its row in `docs/compiler`, no row names one that is gone, and the index counts them from the sources. The five decisions are marked done. Forty functions no program reached are deleted, and rule L7 of `ridgunc lint` allows none (E729). The last counts of 01 §9 are at their goals (E732), and `run-ratchets.sh` allows none of its patterns outside their homes. Open: the FINDINGS the gate of that build closes.
## Files changed (keep current)
-
## Verification performed (command → result, newest last)
-
## Exact next actions
1. Read the context files; then the first item of the plan.
## Decisions / open questions
- The design (docs/compiler/design) is the owner's: it is read and followed, never edited. Where it seems wrong, the case goes to FINDINGS.
## Definition of done checklist
- [ ] Closed when: Every ratchet is at its goal and is a fixed check (08 step 6).
- [ ] Every new or moved function has its test at its stage (values in, values out)
- [ ] The compiler built by itself builds itself to the same bytes (fixed point)
- [ ] The gate is green, apart from the faults open before the task (FINDINGS), each named
- [ ] No ratchet of 01 §9 went up; the lines of the ratchets lowered where a count fell
- [ ] Installed (bin/ridgunc), committed (+0.0.0.1), docs/compiler/*.md say what is true
- [ ] Nothing of docs/compiler/design edited
- [ ] The owner has reviewed every row of docs/compiler/ASSUMPTIONS.md (A1 on) and each is confirmed or undone; named in particular A8 (nested guards: depth times size), A9 (the table of labels, TASK-0175) and A38 (the formatter without the columns of FR-TOOL-001 §2 and §3)
- [ ] No row of docs/compiler/FINDINGS.md is open: each is closed by its step or by the type that makes it impossible, checked with grep
