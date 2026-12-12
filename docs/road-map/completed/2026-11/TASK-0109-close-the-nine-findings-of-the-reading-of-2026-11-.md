---
id: TASK-0109
title: Close the nine findings of the reading of 2026-11-25 (A39 to A42, C7, C8, D9 to D11)
status: completed
created: 2026-11-25
completed: 2026-11-25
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
scope: [src/main/ridgun/lib/back/gen/llvm.ridgun, src/main/ridgun/lib/middle/lower/compiler.ridgun, src/main/ridgun/lib/common/ast.ridgun, src/main/ridgun/stable/main.ridgun, src/main/runtime/core/bytes.ll, docs/compiler, docs/requirements, tests]   # paths/globs this task will change (aix task start warns when two going-on tasks overlap)
owner: agent-001
claimed: 2026-11-25T18:42:38Z
claimed_by: claude claude@solarfall
policy:                     # a cycle for this task only (hotfix, release, ...); empty = the project's (aix policy)
---
# TASK-0109 — Close the nine findings of the reading of 2026-11-25

## Goal (one sentence)
Each of the nine rows opened in `docs/compiler/FINDINGS.md` on 2026-11-25 is fixed, or settled by a document, with a test where the code changes.

## Plan
Read first, for each: its row in FINDINGS.md, the requirement of its area, the rows of its functions in `docs/compiler/`.
- [x] A41: `host llvm tools` asks for `llvm-extract` and `llvm-split`, which the build script does not run. Confirm in the script; take them out of the list; test: the list of tools is the tools the script names.
- [x] A42: `stable test`, "a test calls the operation": a text in single quotes is a text; an `op ::` name is a declared name. A case for each in `tests/runtime/run-stable.sh`.
- [x] A39: `llvm fn hinted` and the first branch of `emit llvm fn linked` ask one function, not two copies of a condition.
- [x] A40: `str to real` of a text that is not a number. No requirement says what `str to real`, `real to str`, `real to bits` and `real from bits` give (they came in 1.0.75 without one). FR-COMP-016 says `str to int` gives 0 for a text that is not a number, and FR-COMP-027 says the conversions are total. Write the four functions into FR-COMP-027 with that rule, and a case that holds it.
- [x] C8: is builtin 157 still reached? If not, remove its number from the compiler and its entry from the runtime.
- [x] C7: `llvm text def` without the parameter it does not use.
- [x] D9, D10, D11: the three comments say what the code does (303 lines; no `compile rexpr`; the parts are written by ridgunc, and the label of the time).
- [x] The rows of `docs/compiler/` for every function touched; the states in FINDINGS.md.
- [ ] One version (1.0.83), fixed point, `aix check --task TASK-0109`.

## Progress log (append-only, newest last)
- 2026-11-25: opened from TASK-0108. Read: the nine rows; FR-COMP-016 AC-3 and FR-COMP-027 (for A40).
- 2026-11-25: A41 confirmed in the script (it runs opt, llc, ld, llvm-as, llvm-link) and fixed; A39, C7, D9, D10, D11 fixed; C8 is not a fault (157 is what makes the name a builtin; a comment says so).
- 2026-11-25: A42 fixed in `stable` (a text in single quotes; the runs of words of an `op ::`).
- 2026-11-25: A40. Measured before the change: `str to real` gave 0.0 for `abc`, an empty text, `-`, `.`; and 12.0 for `12abc`, where `str to int "12abc"` gives 0. The second was not in the finding: it came out of measuring. `str to real` now takes a text only when the whole of it is a number. FR-COMP-027 has the four functions of 1.0.75, the rule and its reasons.

## Files changed (keep current)
- src/main/ridgun/lib/back/gen/llvm.ridgun, parser.ridgun (the prelude), compiler.ridgun (a comment), ast.ridgun (a comment), stable/main.ridgun
- tests/cases/numbers/real_as_text_and_as_bits_is_exact.ridgun, tests/runtime/run-stable.sh, tests/runtime/run-build-time.sh (the time label), src/test/ridgun/test llvm codegen.ridgun
- docs/requirements/functional/compiler/FR-COMP-027-*.md and its INDEX row; docs/compiler/ (llvm, parser, stable, compiler, ast, ridgunc-main, FINDINGS, INDEX)
## Verification performed (command → result, newest last)
- fixed point of 1.0.83 (k2 and k3 the same file)
- `sh tests/run-groups.sh numbers` → 12 of 12; with `FLAGS=--wasm` → 6 of 6
- `sh tests/runtime/run-stable.sh` → the build tool holds (the three new cases among them)
- `test llvm codegen` → pass (the tools of the list are those of the script)
- `run-build-time.sh`, `run-arch-functions.sh`, `run-cli.sh` → rc 0; unit tests `lib and plugins`, `strings`, `core language` → pass
- `crypto` of the libs in .stable/deps with 1.0.83 → the SHA-256 of "abc" of FIPS 180-4
- docs/compiler: every function with its row and every row with its function (0 and 0, 19 files); `aix docs validate` → 0 errors
## Exact next actions
1. `aix check --task TASK-0109` with its whole output kept; `aix task done TASK-0109`.

## Decisions / open questions
- One run of the cycle of TASK-0108 (`aix task done`, 2026-11-25) failed one required check; the run before it and the run after it passed all twelve, with no change between them. Which check failed is not known: only the last four lines of that run were kept. A check that fails one time in three is a defect of the check or of what it measures. From now on the whole output of a cycle is kept (rule "keep the full failure output"); when it happens again, the check is named here and fixed.
- A40 is settled by the rule the language already has for `str to int` (FR-COMP-016 AC-3: invalid text gives 0), not by a new decision. If the owner wants an error instead, both functions change together.

## Definition of done checklist
- [ ] requirements referenced are `implemented`  - [ ] tests automated & green
- [ ] security entries updated  - [ ] docs INDEX updated  - [ ] coverage matrix regenerated
