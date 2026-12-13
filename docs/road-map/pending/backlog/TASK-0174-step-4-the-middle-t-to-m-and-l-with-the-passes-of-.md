---
id: TASK-0174
title: Step 4: the middle, T to M and L with the passes of 16; compiler.ridgun and moves deleted
status: pending             # pending | going-on | blocked | completed
created: 2026-12-13
completed:
requirements: [FR-COMP-002, FR-COMP-011, FR-COMP-009, FR-COMP-037]
tests: []                   # TS-* to automate
security: []                # VUL-* to address
context_files: [docs/compiler/design/STONE.md, docs/compiler/design/03-data.md, docs/compiler/design/06-middle.md, docs/compiler/design/07-back.md, docs/compiler/design/08-migration.md, docs/compiler/design/13-compose-middle.md, docs/compiler/design/16-optimizations.md]
scope: [src/main/ridgun/lib/middle/, src/main/ridgun/lib/back/lir/, src/main/ridgun/lib/driver/adapters/, src/main/runtime/]
after: [TASK-0173]
owner:                      # the seat that holds it (agent-001 ...), signed by aix task start
claimed:
claimed_by:                 # tool user@host behind the seat at that moment (stays after the seat is released)
policy:                     # a cycle for this task only (hotfix, release, ...); empty = the project's (aix policy)
---
# TASK-0174 — Step 4: the middle, T to M and L with the passes of 16; compiler.ridgun and moves deleted

## Goal (one sentence)
The middle of 06 and the layout of 07 stage 9: M with lower, match, closure, own, inline, simplify, specialise, loops and reach (16), L with layout and repr; adapter A4 (L to the old native program); `compiler.ridgun`, `moves.ridgun` and the old fusion deleted.
## Plan
- [ ] Split in tasks of a day, prepared as a candidate (principle 3): this step is switched in one change (08 step 4, note)
- [ ] M and L with their verifiers and printers; the verifier of M checks each owned value freed once on each path
- [ ] The runtime entries the passes need (closures, apply, the count operations, how each built-in takes its parameters)
- [ ] The fusion as a pass over M (FINDINGS E47 repaired there)
- [ ] A4 and the comparison run; the traces of FR-COMP-002 AC2
- [ ] In the change that switches: delete `compiler.ridgun`, `moves.ridgun`, `fuse/lower.ridgun`, the rest of `fuse/parse.ridgun`, the lowering half of `cpuops.ridgun`, A3
- [ ] The calls of `key map get` (a value for a missing key) in the files this step writes again go: each place says what a missing key means (a case of its own, a `Diag`, or `ice`); the ratchet "a value for a missing key" is lowered to what is left
## Progress log (append-only, newest last)
- 2026-12-13: created from docs/compiler/design/08-migration.md (ADR-0047), at the owner's request; it starts after TASK-0173.
## Files changed (keep current)
-
## Verification performed (command → result, newest last)
-
## Exact next actions
1. Read the context files; then the first item of the plan.
## Decisions / open questions
- The design (docs/compiler/design) is the owner's: it is read and followed, never edited. Where it seems wrong, the case goes to FINDINGS.
## Definition of done checklist
- [ ] Closed when: The comparison run is clean; the verifier of M passes on every function of the suites and of the compiler; the traces of FR-COMP-002 AC2 pass (08 step 4).
- [ ] Every new or moved function has its test at its stage (values in, values out)
- [ ] The compiler built by itself builds itself to the same bytes (fixed point)
- [ ] The gate is green, apart from the faults open before the task (FINDINGS), each named
- [ ] No ratchet of 01 §9 went up; the lines of the ratchets lowered where a count fell
- [ ] Installed (bin/ridgunc), committed (+0.0.0.1), docs/compiler/*.md say what is true
- [ ] Nothing of docs/compiler/design edited
