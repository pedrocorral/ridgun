---
id: TASK-0112
title: a_i = e writes the elements of the tensor a in place (FR-COMP-031 point 16, ADR-0020)
status: pending             # pending | going-on | blocked | completed
created: 2026-11-25
completed:
requirements: [FR-COMP-031]  # FR-*/NFR-* this task delivers or touches
tests: [TS-COMP-031]         # TS-* to automate
security: []                # VUL-* to address
context_files: []           # THE ONLY files an agent must read to work on this task
scope: []                   # paths/globs this task will change (aix task start warns when two going-on tasks overlap)
owner:                      # the seat that holds it (agent-001 ...), signed by aix task start
claimed:
claimed_by:                 # tool user@host behind the seat at that moment (stays after the seat is released)
policy:                     # a cycle for this task only (hotfix, release, ...); empty = the project's (aix policy)
---
# TASK-0112 — `a_i = e` writes the elements of the tensor `a` in place

## Goal (one sentence)
The statement the libs team wrote, `a_i = a_i + b_i`, changes the tensor `a` in place, and a form that would silently do something else does not build.

## Plan
- [x] The requirement and the decision before the code: FR-COMP-031 point 16 with AC-25 to AC-30; ADR-0020 (five options, why each lost).
- [x] Checked that no statement of that form in the compiler, its tests or the libs of `.stable/deps` changes meaning (21 statements).
- [x] Runtime and LLVM back end: a result with a destination (`d<leaf>`, `rg_fuse_into`).
- [x] Parser: the mark while names are resolved; the mark as a result of a loop, joined or alone; a read by index made in two.
- [x] Type checker: the element type; `a_i = 5` with a tensor `a` in scope.
- [x] Tests: five cases in `tests/cases/tensors/`, one in `tests/cases/perf/`.
- [x] 1.0.85 installed and committed (59219a2) after the fixed point and the group `tensors`.
- [ ] Gate and suites (running after the install).
- [ ] `tests/runtime/run-fuse-levels.sh` takes the new case in (AC-30, levels 2, 3, 4).
- [ ] The rows of `docs/compiler/`, TS-COMP-031, docs/lang/spec.md: commit.
- [ ] `aix check`, `aix task done`.

## Progress log (append-only, newest last)
- 2026-11-25: first try marked the statement after the names were resolved: too late, the right side had already taken `a_i` as a variable. The mark is made where the names in scope are known.
- 2026-11-25: the group `tensors` found, before the install, that the table of destinations of the runtime was not set for a program with one result (16 cases failed on the pure encoder). One line.
- 2026-11-25: `a_i = b_i as U32` stopped with "the shapes differ": the shapes were compared with one element size for both tensors. `rg_fuse_into` compares the rank and each dimension.

## Verification performed (command → result, newest last)
- fixed point of 1.0.85; `sh tests/run-groups.sh tensors` → 180 of 180 (LLVM and pure x86-64)
- the new perf case → ok

## Exact next actions
1. Read the result of the gate and the suites.
2. Add the case to `run-fuse-levels.sh`; commit the documents; `aix check --task TASK-0112`.

## Decisions / open questions
- Not decided (ADR-0020): a left side whose subscripts differ from those of the right side (`c_ji = m_ij`); a write into a part of a tensor with free subscripts (`m_(r, j) = v_j`).

## Definition of done checklist
- [ ] requirements referenced are `implemented`  - [ ] tests automated & green
- [ ] security entries updated  - [ ] docs INDEX updated  - [ ] coverage matrix regenerated
