---
id: TASK-0108
title: ridgunc 1.0.79 to 1.0.81: allocator fast paths, one map of names, arch 64-bit groups, flat rows, group literals, and their documents
status: completed
created: 2026-11-25
completed: 2026-11-25
requirements: [FR-COMP-034]  # FR-*/NFR-* this task delivers or touches
tests: []                   # TS-* to automate
security: []                # VUL-* to address
context_files:              # THE ONLY files an agent must read to work on this task
  - docs/requirements/functional/compiler/FR-COMP-034-a-library-names-a-processor-instruction-for-an-operation.md
  - docs/requirements/decisions/ADR-0017-processor-operations-are-group-code-compiled-once-for-each-variant.md
  - docs/requirements/decisions/ADR-0018-every-table-of-names-of-the-compiler-is-one-level-tree-in-text-order.md
  - docs/compiler/INDEX.md
scope: [src/main/ridgun/lib, src/main/runtime/core, docs/compiler, docs/requirements, tests]   # paths/globs this task will change (aix task start warns when two going-on tasks overlap)
owner: agent-001
claimed: 2026-11-25T14:10:30Z
claimed_by: claude claude@solarfall
policy:                     # a cycle for this task only (hotfix, release, ...); empty = the project's (aix policy)
---
# TASK-0108 — ridgunc 1.0.79 to 1.0.81 and their documents

Opened after the code was written (2026-11-25): the three versions were made without a task and without their documents, against rules 1 and 3 of AGENTS.md. This task holds what is left to make them complete.

## Goal (one sentence)
The changes of 1.0.79, 1.0.80 and 1.0.81 are in the requirements, the decisions and `docs/compiler/`, with the reasons for each choice, and validated once.

## Plan
- [x] 1.0.79 (commit 2b45115): `rg_alloc`, `rg_free`, `__rg_rt_drop_val` take the short path without a call; search trees by a number of the name (replaced in 1.0.80)
- [x] 1.0.80 (commit 34e085c): every table of names is `RNameMap` (names.ridgun)
- [x] 1.0.81 (commit ce5e3d8): `arch ::` groups of 64 bits, `mulhi`/`clmul`/`clmulhi` in group code, rows of a flat tensor, a group written with its numbers, `check` stops on what stops the build
- [x] FR-COMP-034: points 10 to 13, AC-9 to AC-11, state
- [x] ADR-0017: "As built (1.0.81)"
- [x] ADR-0018: the map of names, the options and why each lost
- [x] `docs/compiler/`: a row for each of the 3 894 functions of 1.0.82 and no row without its function (commit 0ce89ff)
- [x] the gate and the suites on 1.0.81, once: gate pass; suites green but for run-arch-functions.sh, a fault of the script (fixed in 1.0.82, now a step of the gate)
- [x] commit of the documents (ee43a61, 0ce89ff)
- [x] 1.0.82 (commit ee43a61): one place for the errors of `arch ::` and `idem ::`; ADR-0019 and the step `docs` required
- [x] `aix check --task TASK-0108`: every required check passed, `docs` among them (1.0.82)

## Progress log (append-only, newest last)
- 2026-11-25: 1.0.79 and 1.0.80 validated together (gate pass; suites green; WebAssembly with its 11 POSIX cases).
- 2026-11-25: 1.0.81 installed after its own tests (group `tensors` 170 of 170 with LLVM and pure x86-64; WebAssembly but for 2 POSIX cases; 35 cases as a dependency). Gate and suites running.
- 2026-11-25: answer to the libs team in /tmp/ridgun-compiler/2026-11-25/respuesta-a-libs-arch-1.0.81.md.
- 2026-11-25: the owner made the step `docs` required (ADR-0019). `aix docs validate` went from 16 errors to 0.
- 2026-11-25: the reading of the sources for `docs/compiler/` opened nine findings in FINDINGS.md (A39 to A42, C7, C8, D9 to D11): they are TASK-0109.

## Files changed (keep current)
- src/main/ridgun/lib/{names,parser,typecheck,analyzer,compiler,llvm}.ridgun, ridgunc/main.ridgun, stable/main.ridgun
- src/main/runtime/core/{heap,value,bytes}.ll and the generated x86rt, x86flat, wasmrt
- tests/cases/names (2), tests/cases/perf (1), tests/cases/tensors (5 new, 1 edited), src/test/ridgun/test names.ridgun, tests/runtime/run-parse-time.sh, tests/runtime/run-cli.sh
- docs/requirements/functional/compiler/FR-COMP-034-*.md, docs/requirements/decisions/ADR-0017-*.md, ADR-0018-*.md, decisions/INDEX.md

## Verification performed (command → result, newest last)
- `sh tests/gate.sh` on 1.0.80 → GATE-PASS; suites → all green, WebAssembly 11 POSIX failures
- `aix check --task TASK-0108` on 1.0.82 → cycle complete: aspects, modules, dependents, as-dependency, command-line, build-tool, internal-errors, build-time, lowering-size, parse-time, arch-functions, docs all pass
- `sh tests/run-groups.sh tensors` on 1.0.81 → 170 of 170; with `FLAGS=--wasm` → 83 of 85 (2 POSIX)

## Exact next actions
1. Read the result of `aix check --task TASK-0108` (running).
2. `aix task done TASK-0108`.
3. TASK-0109: the nine findings.

## Decisions / open questions
- The policy `compiler` (.aix/custom/policies/compiler.yaml) has the step `docs` as advised, not required: nothing stops a change without its documents. Whether to make it required is the owner's decision.
- No `TS-COMP-034` document exists under `docs/`: the cases carry the marker `@tests TS-COMP-034` and point at nothing (it was so before this task).

## Definition of done checklist
- [ ] requirements referenced are `implemented`  - [ ] tests automated & green
- [ ] security entries updated  - [ ] docs INDEX updated  - [ ] coverage matrix regenerated
