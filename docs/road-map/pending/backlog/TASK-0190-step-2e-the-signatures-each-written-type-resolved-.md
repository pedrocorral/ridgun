---
id: TASK-0190
title: Step 2e: the signatures: each written type resolved once, in its scope
status: pending             # pending | going-on | blocked | completed
created: 2026-12-14
completed:
requirements: [FR-COMP-012, FR-COMP-047]
tests: [TS-COMP-065]                   # TS-* to automate
security: []                # VUL-* to address
context_files: [docs/compiler/design/STONE.md, docs/compiler/design/03-data.md, docs/compiler/design/04-front.md, docs/compiler/design/15-compose-front.md]
scope: [src/main/ridgun/lib/front/meaning/declare.ridgun]
parent: TASK-0172
owner:                      # the seat that holds it (agent-001 ...), signed by aix task start
claimed:
claimed_by:                 # tool user@host behind the seat at that moment (stays after the seat is released)
policy:                     # a cycle for this task only (hotfix, release, ...); empty = the project's (aix policy)
---
# TASK-0190 — Step 2e: the signatures: each written type resolved once, in its scope

## Goal (one sentence)
Stage 3d: each written `SType` resolved once, in the scope of its file, into a `Type`; a name not found is a `Diag` and `TError`; this is the one place a written type is read.
## Plan
- [ ] `resolve type name` (15 §6), by the tiers, with `map tree` over the written type
- [x] A type variable is what the language says one is; the result is the `Sig` of the symbol
- [x] `declared`: the scopes beside, then the signatures (15 §4)
- [x] Tests: every kind of written type, a qualified type (FR-COMP-012), a name not found, on both targets
## Progress log (append-only, newest last)
- 2026-12-14 1.1.68.68: stage 3d, front/meaning/sigs (`signatures of`) and its printer sigsdump (`ridgunc dump --stage 3d`); every source of the repository read through it with no diagnostic but the cases that must not build and the decided ones (tests/runtime/run-sigs.sh); test sigs e1–e20 on both targets (TS-COMP-065). Decisions A62–A76; findings E97 (templates after the tries, the tensor's row), E98 (`Agent` and its state, data of the registry), E99 (a module of the program by its word, 3c), E100 (`map tree` cannot read a row of types: the first box stays open).
- 2026-12-14: created by splitting TASK-0172 (08 step 2) into tasks of a day.
## Files changed (keep current)
-
## Verification performed (command → result, newest last)
-
## Exact next actions
1. Read the context files; then the first item of the plan.
## Decisions / open questions
- `resolve type name` is the recursion of `one type` and `pieces`, not `map tree`: FINDINGS E100, ASSUMPTIONS A76; the first box closes when the owner names the part of the walk family.
- The design (docs/compiler/design) is the owner's: it is read and followed, never edited. Where it seems wrong, the case goes to FINDINGS.
- The measure of growth is the rule of tests/runtime/growth.sh (ASSUMPTIONS A35).
## Definition of done checklist
- [ ] Closed when: the `Sig` of every symbol of the suites and of the compiler is made; no other function reads a written type in the new path.
- [ ] Every new or moved function has its test at its stage (values in, values out)
- [ ] The compiler built by itself builds itself to the same bytes (fixed point)
- [ ] No ratchet of 01 §9 went up; the lines of the ratchets lowered where a count fell
- [ ] Installed (bin/ridgunc), committed (+0.0.0.1), docs/compiler/*.md say what is true
- [ ] Nothing of docs/compiler/design edited
