---
id: TASK-0115
title: A text costs less memory: finer block sizes in the allocator, then one block for a text
status: going-on
created: 2026-11-27
completed:
requirements: [FR-VM-004]   # FR-*/NFR-* this task delivers or touches
tests: [TS-VM-004]          # TS-* to automate
security: []                # VUL-* to address
context_files: [docs/tests/functional/vm/TS-VM-004-the-memory-a-text-costs.md, docs/requirements/functional/vm/FR-VM-004-a-text-costs-less-memory.md, docs/requirements/decisions/ADR-0022-a-text-is-one-block-and-the-allocator-has-sizes-between-the-powers-of-two.md] # THE ONLY files an agent must read to work on this task
scope: []                   # paths/globs this task will change (aix task start warns when two going-on tasks overlap)
owner: agent-001
claimed: 2026-11-27T17:03:01Z
claimed_by: claude claude@solarfall
policy:                     # a cycle for this task only (hotfix, release, ...); empty = the project's (aix policy)
---
# TASK-0115 — A text costs less memory

## Goal (one sentence)
A text kept by a program costs half or less of what it costs in 1.0.96, in two steps (finer block sizes in the allocator, then one block for a text), with no change in what any program gives.

## Plan
- [x] the request of Eterval read, reproduced and explained (their file has the answer)
- [x] FR-VM-004, ADR-0022 (proposed), TS-VM-004 (planned, with the brief for the writer of the tests)
- [x] the tests of TS-VM-004 written and passing on 1.0.96 (another writer; the brief is the whole of TS-VM-004): TS-VM-004 is `automated`
- [x] the owner decided: both steps (2026-11-27), and the tests must first say that nothing breaks
- [x] step A built (1.0.97): heap.ll; the bounds of the step in tests/runtime/run-memory-of-texts.sh
- [x] step A: read by another reader; gate and suites; installed and committed (59548ba, 1.0.97)
- [x] step B built (1.0.98): a text as one block; read by another reader (one defect, the blob, fixed); gate passed; installed

## Progress log (append-only, newest last)
- 2026-11-27: opened from the request of Eterval. Nothing of the runtime is changed. The three documents are written and not in a commit, by the owner's word ("no hagas commit por si la cosa no funciona").
- 2026-11-27: step A built. Peaks 133 / 137 / 207 / 362 MB for 4 / 16 / 64 / 200-byte texts (1.0.96: 163 / 177 / 267 / 393); tuples, records, lists 141 / 191 / 141 (181 / 241 / 181). Fixed point holds. The 24 cases of TS-VM-004 pass on LLVM and pure x86-64; WebAssembly peaks do not move (ADR-0022). Read by an independent reader: install (ADR-0022 says what he did); known cost: +26 % memory in a program that cycles through every size class.
- 2026-11-28: step B built. Peaks 72 / 72 / 117 / 267 MB for 4 / 16 / 64 / 200-byte texts, 73 for five rounds; time 0.83 and 0.78 of 1.0.97. The reader found that the images that keep the blob (Windows, macOS, `RIDGUN_RUNTIME=old`) read a text in the old form through two hand-assembled routines: both routines now exist in the two forms (ADR-0022). Fixed point, gate passed, installed.
- 2026-12-30: ready to close. The sources carry `@implements FR-VM-004` since 1.1.70.0 (`src/main/ridgun/lib/common/repr.ridgun`, commit 968a2f7e), so FR-VM-004 is `implemented`; until then the marker was missing and the requirement stayed `approved` with both steps built. The open measure (7 bytes under what the sizes of the blocks give, for texts of 4 bytes) is a number of the allocator that no criterion asks; it stays noted here and is no work of this task. The task is moved by `aix task done TASK-0115`, which runs the policy of the compiler (the checks of the gate): so it is closed by who runs the gate, after it has run on 1.1.70.0.
## Files changed (keep current)
- step B: runtime core value/binop/builtins/format/system, abi helpers/inline, llvm.ridgun, x86_64/pe64/macho64.ridgun, generated modules, version 1.0.98, docs/etc/runtime_contract.md, docs/etc/gentensor.md, tests/runtime/run-memory-of-texts.sh (bounds)
- src/main/runtime/core/heap.ll; generated: x86rt.ridgun, x86flat.ridgun, wasmrt.ridgun; version 1.0.97 (build.ridgun, ridgunc/main.ridgun, stable/main.ridgun)
- tests/runtime/run-memory-of-texts.sh (new), tests/gate.sh, .aix/custom/policies/compiler.yaml (a step); the 24 cases of TS-VM-004
- FR-VM-004, ADR-0022, TS-VM-004, their three indexes, the coverage matrix, this task
## Verification performed (command → result, newest last)
- the program of Eterval on 1.0.96 → 145 / 166 / 264 / 396 bytes for a text, as they measured
- the two programs given whole in TS-VM-004 (1.1 and 2.1) built and run on 1.0.96 → the outputs written there
## Exact next actions
1. Give TS-VM-004 to the writer of the tests.
## Decisions / open questions
- Decided: both steps (ADR-0022 accepted). A step is accepted in this order: the cases on texts (TS-VM-004 group 1), the whole project (fixed point, gate, suites, dependents), a reader with programs made at random against the compiler of before, and only then the bounds of memory and time.
- Open: the measure of today for texts of 4 bytes is 7 bytes under what the sizes of the blocks give.
## Definition of done checklist
- [x] requirements referenced are `implemented`  - [x] tests automated & green (TS-VM-004 `automated`; the gate runs them)
- [x] security entries updated (none: no attack surface)  - [x] docs INDEX updated  - [x] coverage matrix regenerated
