---
id: TASK-0176
title: Step 5: the back end, L to objects for every target; the runtime blob and the instruction switches deleted
status: pending             # pending | going-on | blocked | completed
created: 2026-12-13
completed:
requirements: [FR-COMP-004, FR-COMP-026, FR-COMP-011]
tests: []                   # TS-* to automate
security: []                # VUL-* to address
context_files: [docs/compiler/design/STONE.md, docs/compiler/design/07-back.md, docs/compiler/design/08-migration.md, docs/compiler/design/14-compose-back.md, docs/compiler/design/16-optimizations.md]
scope: [src/main/ridgun/lib/back/, src/main/ridgun/lib/driver/, src/main/runtime/]
after: [TASK-0174, TASK-0175]
owner:                      # the seat that holds it (agent-001 ...), signed by aix task start
claimed:
claimed_by:                 # tool user@host behind the seat at that moment (stays after the seat is released)
policy:                     # a cycle for this task only (hotfix, release, ...); empty = the project's (aix policy)
---
# TASK-0176 — Step 5: the back end, L to objects for every target; the runtime blob and the instruction switches deleted

## Goal (one sentence)
The back end of 07 stages 10 and 11: `select` and the `TargetCode` of x86-64 and wasm, LLVM as data with one printer, the runtime entries generated from the runtime, the chunks and cache of ADR-0015 in `driver/`; the old blob, the runtime switch, the instruction switches and adapter A4 deleted.
## Plan
- [ ] Split in tasks of a day before it starts
- [ ] One table of runtime entries for every target, generated (FINDINGS E12); a built-in a target lacks is refused at build time (E56)
- [ ] `select` per target; LLVM as data with one printer
- [ ] The chunks and the cache of ADR-0015 in the driver
- [ ] The unit tests of the back end run by the gate and read against their rules (E55)
- [ ] The targets the owner takes out of the table (open point 3); ARM64 stays out (TASK-0096)
## Progress log (append-only, newest last)
- 2026-12-13: created from docs/compiler/design/08-migration.md (ADR-0047), at the owner's request; it starts after TASK-0174, TASK-0175.
- 2026-12-18: written on os2/warp, not yet built (the owner asked for every line written before one build): the runtime by value (`core/entries.ll`, `core/repr.ll` written by the compiler), LLVM as data (`back/gen/llvm`), the symbols, the selection and the x86-64 encoder (`symbols`, `select`, `x86`, `asm`), objects, the link and the ELF writer (`object`, `link`, `elf`), wasm32 (`back/gen/wasm32`, `back/out/wasm`, the runtime module `wasmrt`), the target rows with what each lacks, the driver on the new line (`driver/stages`, `driver/pipeline`), the prelude as a file embedded by the build; the old stages, runtime blob and back ends deleted. ASSUMPTIONS A145 to A150, FINDINGS E318 to E322.
## Files changed (keep current)
-
## Verification performed (command → result, newest last)
-
## Exact next actions
- Regenerate `x86rt` and `wasmrt` from the runtime scripts; one build of the compiler by the installed one; the fixed point; the gate; install; commit on os2/warp.
1. Read the context files; then the first item of the plan.
## Decisions / open questions
- The design (docs/compiler/design) is the owner's: it is read and followed, never edited. Where it seems wrong, the case goes to FINDINGS.
## Definition of done checklist
- [ ] Closed when: The comparison run is clean on every target left in the table; no number of `repr` and no runtime symbol appears as a literal outside their files (08 step 5).
- [ ] Every new or moved function has its test at its stage (values in, values out)
- [ ] The compiler built by itself builds itself to the same bytes (fixed point)
- [ ] The gate is green, apart from the faults open before the task (FINDINGS), each named
- [ ] No ratchet of 01 §9 went up; the lines of the ratchets lowered where a count fell
- [ ] Installed (bin/ridgunc), committed (+0.0.0.1), docs/compiler/*.md say what is true
- [ ] Nothing of docs/compiler/design edited
