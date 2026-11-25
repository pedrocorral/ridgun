---
id: TASK-0109
title: Close the nine findings of the reading of 2026-11-25 (A39 to A42, C7, C8, D9 to D11)
status: going-on
created: 2026-11-25
completed:
requirements: [FR-COMP-027, FR-COMP-034, FR-COMP-016]  # FR-*/NFR-* this task delivers or touches
tests: []                   # TS-* to automate
security: []                # VUL-* to address
context_files:              # THE ONLY files an agent must read to work on this task
  - docs/compiler/FINDINGS.md
  - docs/requirements/functional/compiler/FR-COMP-027-conversions-between-int-and-real.md
  - docs/requirements/functional/compiler/FR-COMP-016-full-64-bit-int-literals-and-str-to-int.md
  - docs/requirements/decisions/ADR-0015-compilation-is-memoized-and-parallel-by-call-graph-chunks.md
  - docs/compiler/llvm.md
  - docs/compiler/stable.md
scope: [src/main/ridgun/lib/llvm.ridgun, src/main/ridgun/lib/compiler.ridgun, src/main/ridgun/lib/ast.ridgun, src/main/ridgun/stable/main.ridgun, src/main/runtime/core/bytes.ll, docs/compiler, docs/requirements, tests]   # paths/globs this task will change (aix task start warns when two going-on tasks overlap)
owner: agent-001
claimed: 2026-11-25T14:50:34Z
claimed_by: claude claude@solarfall
policy:                     # a cycle for this task only (hotfix, release, ...); empty = the project's (aix policy)
---
# TASK-0109 — Close the nine findings of the reading of 2026-11-25

## Goal (one sentence)
Each of the nine rows opened in `docs/compiler/FINDINGS.md` on 2026-11-25 is fixed, or settled by a document, with a test where the code changes.

## Plan
Read first, for each: its row in FINDINGS.md, the requirement of its area, the rows of its functions in `docs/compiler/`.
- [ ] A41: `host llvm tools` asks for `llvm-extract` and `llvm-split`, which the build script does not run. Confirm in the script; take them out of the list; test: the list of tools is the tools the script names.
- [ ] A42: `stable test`, "a test calls the operation": a text in single quotes is a text; an `op ::` name is a declared name. A case for each in `tests/runtime/run-stable.sh`.
- [ ] A39: `llvm fn hinted` and the first branch of `emit llvm fn linked` ask one function, not two copies of a condition.
- [ ] A40: `str to real` of a text that is not a number. No requirement says what `str to real`, `real to str`, `real to bits` and `real from bits` give (they came in 1.0.75 without one). FR-COMP-016 says `str to int` gives 0 for a text that is not a number, and FR-COMP-027 says the conversions are total. Write the four functions into FR-COMP-027 with that rule, and a case that holds it.
- [ ] C8: is builtin 157 still reached? If not, remove its number from the compiler and its entry from the runtime.
- [ ] C7: `llvm text def` without the parameter it does not use.
- [ ] D9, D10, D11: the three comments say what the code does (303 lines; no `compile rexpr`; the parts are written by ridgunc, and the label of the time).
- [ ] The rows of `docs/compiler/` for every function touched; the states in FINDINGS.md.
- [ ] One version (1.0.83), fixed point, `aix check --task TASK-0109`.

## Progress log (append-only, newest last)
- 2026-11-25: opened from TASK-0108. Read: the nine rows; FR-COMP-016 AC-3 and FR-COMP-027 (for A40).

## Files changed (keep current)
-
## Verification performed (command → result, newest last)
-
## Exact next actions
1. A41: read `ir build script text` in llvm.ridgun and list the tools it runs.

## Decisions / open questions
- One run of the cycle of TASK-0108 (`aix task done`, 2026-11-25) failed one required check; the run before it and the run after it passed all twelve, with no change between them. Which check failed is not known: only the last four lines of that run were kept. A check that fails one time in three is a defect of the check or of what it measures. From now on the whole output of a cycle is kept (rule "keep the full failure output"); when it happens again, the check is named here and fixed.
- A40 is settled by the rule the language already has for `str to int` (FR-COMP-016 AC-3: invalid text gives 0), not by a new decision. If the owner wants an error instead, both functions change together.

## Definition of done checklist
- [ ] requirements referenced are `implemented`  - [ ] tests automated & green
- [ ] security entries updated  - [ ] docs INDEX updated  - [ ] coverage matrix regenerated
