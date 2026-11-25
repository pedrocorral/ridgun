---
id: TASK-0111
title: A wide loop takes a group that does not change and a number that goes up with the row, so that a by-n variant runs in a counter loop (libs, 2026-11-25)
status: pending             # pending | going-on | blocked | completed
created: 2026-11-25
completed:
requirements: [FR-COMP-034]  # FR-*/NFR-* this task delivers or touches
tests: [TS-COMP-034]         # TS-* to automate
security: []                # VUL-* to address
context_files: []           # THE ONLY files an agent must read to work on this task
scope: []                   # paths/globs this task will change (aix task start warns when two going-on tasks overlap)
owner:                      # the seat that holds it (agent-001 ...), signed by aix task start
claimed:
claimed_by:                 # tool user@host behind the seat at that moment (stays after the seat is released)
policy:                     # a cycle for this task only (hotfix, release, ...); empty = the project's (aix policy)
---
# TASK-0111 — A wide loop takes a group that stays and a number that goes up with the row

## Goal (one sentence)
A loop over rows written as a counter mode takes several rows a turn and runs the `by n` variant of its operations, and a test fails when it does not.

## Plan
- [x] Reproduce what the libs team reported: a wrong instruction in the `by 4` variant leaves the result of the counter loop unchanged (1.0.83).
- [x] Read ADR-0017 ("`by n` variants") and `docs/compiler/compiler.md`, "Several rows a turn": the cause is `cpu loop can widen` (no group parameter at all).
- [x] Code: `CvStep name g`, `CvLanes name g`, a group that stays, number parameters at a width (compiler.ridgun); `rg_cpu_variants` (fuse.ll).
- [x] Tests: `tests/runtime/run-arch-wide-turns.sh` (fails with 1.0.83), `tests/cases/tensors/arch_counter_loop_with_a_group_that_stays.ridgun` (the blocks of OpenSSL).
- [x] Documents: ADR-0017 "As built (1.0.84)", FR-COMP-034 point 6, AC-12 and state, FINDINGS A43 and A44, the rows of `docs/compiler/compiler.md`.
- [ ] `aix check`, `aix task done`.

## Progress log (append-only, newest last)
- 2026-11-25: the claim of 1.0.81 about the time of the `by 4` variant withdrawn (FR-COMP-034, "Facts checked"): that variant did not run.
- 2026-11-25: found while testing: a variant that names no instruction was taken under RIDGUN_CPU=2 (FINDINGS A44). Fixed.
- 2026-11-25: measured after the change, AES-128 counter mode over 4 096 bytes, one core, three runs: 489 to 583 ns with the `by 4` variant, 496 to 502 ns with the one-block variant in turns of four (665 to 698 ns before, one row a turn). The `by 4` variant runs (the wrong-instruction check changes the result) and is not faster here than four one-block rounds.

## Files changed (keep current)
- src/main/ridgun/lib/compiler.ridgun, src/main/runtime/core/fuse.ll and the generated runtime files
- tests/runtime/run-arch-wide-turns.sh, tests/cases/tensors/arch_counter_loop_with_a_group_that_stays.ridgun, tests/gate.sh
- docs: ADR-0017, FR-COMP-034, docs/compiler/compiler.md, FINDINGS.md

## Verification performed (command → result, newest last)
- fixed point of 1.0.84
- `sh tests/runtime/run-arch-wide-turns.sh` → 3 ok with 1.0.84; FAIL with 1.0.83
- `sh tests/runtime/run-arch-functions.sh` → rc 0; groups `tensors` (172), `agents`, `names`, `strict` → pass; `tensors` with WebAssembly → its 2 POSIX cases only
- `sh tests/runtime/run-dependents.sh` → rc 0

## Exact next actions
1. `aix check --task TASK-0111`, keeping its whole output; `aix task done TASK-0111`.

## Decisions / open questions
- A wide step that group code cannot write still leaves the loop at one row a turn with no message (FINDINGS A5, "not a fault"). The new test is how a project sees that its variant runs. Whether the build should say it is open.

## Definition of done checklist
- [ ] requirements referenced are `implemented`  - [ ] tests automated & green
- [ ] security entries updated  - [ ] docs INDEX updated  - [ ] coverage matrix regenerated
