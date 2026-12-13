---
id: TASK-0175
title: Step 5a: assembler, object, link and writers under the old encoders
status: pending             # pending | going-on | blocked | completed
created: 2026-12-13
completed:
requirements: [FR-COMP-004, FR-COMP-026, FR-COMP-047]
tests: []                   # TS-* to automate
security: []                # VUL-* to address
context_files: [docs/compiler/design/STONE.md, docs/compiler/design/07-back.md, docs/compiler/design/08-migration.md, docs/compiler/design/14-compose-back.md, src/main/ridgun/lib/back/out/elf64.ridgun]
scope: [src/main/ridgun/lib/back/out/, src/main/ridgun/lib/back/gen/asm.ridgun]
after: [TASK-0169, TASK-0170]
owner:                      # the seat that holds it (agent-001 ...), signed by aix task start
claimed:
claimed_by:                 # tool user@host behind the seat at that moment (stays after the seat is released)
policy:                     # a cycle for this task only (hotfix, release, ...); empty = the project's (aix policy)
---
# TASK-0175 — Step 5a: assembler, object, link and writers under the old encoders

## Goal (one sentence)
`asm` (labels, fixups), `object`, `link` and the writers of 07 put under the old encoders: they need no new tree, so they come right after step 0 (08, may start early).
## Plan
- [ ] Split in tasks of a day before it starts
- [ ] `asm` with labels and fixups as tables by number; `object`; `link`; each writer (ELF, Mach-O, PE, wasm module) from an object
- [ ] The old encoders give their instructions to `asm` instead of their own byte lists, one target at a time
- [ ] The comparison run: the same bytes for every test program on each target kept
## Progress log (append-only, newest last)
- 2026-12-13: created from docs/compiler/design/08-migration.md (ADR-0047), at the owner's request; it starts after TASK-0169, TASK-0170.
- 2026-12-13: the tables of labels as maps, with a fault for a miss, asked by a review, come here (ASSUMPTIONS A9).
## Files changed (keep current)
-
## Verification performed (command → result, newest last)
-
## Exact next actions
1. Read the context files; then the first item of the plan.
## Decisions / open questions
- The design (docs/compiler/design) is the owner's: it is read and followed, never edited. Where it seems wrong, the case goes to FINDINGS.
## Definition of done checklist
- [ ] Closed when: Every target in the table writes its file through `asm`, `object`, `link` and its writer, byte for byte as before.
- [ ] Every new or moved function has its test at its stage (values in, values out)
- [ ] The compiler built by itself builds itself to the same bytes (fixed point)
- [ ] Labels and functions are found in tables by number made once (no list searched per jump or call); a label or symbol not in its table is an internal error with stage and place, never an address; `lookup label offset` and `AnyLabelAt` are absent (grep) (docs/compiler/ASSUMPTIONS.md A9)
- [ ] FR-COMP-047 points 11 to 13 for the assembler: a program of 10 000 and of 20 000 functions, each calling the next, built for the pure x86-64 path; the second takes at most 2.5 times the time and memory of the first
- [ ] The gate is green, apart from the faults open before the task (FINDINGS), each named
- [ ] No ratchet of 01 §9 went up; the lines of the ratchets lowered where a count fell
- [ ] Installed (bin/ridgunc), committed (+0.0.0.1), docs/compiler/*.md say what is true
- [ ] Nothing of docs/compiler/design edited
