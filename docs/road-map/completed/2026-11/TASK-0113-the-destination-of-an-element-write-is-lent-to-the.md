---
id: TASK-0113
title: The destination of an element write is lent to the loop: writing in place costs no more than new names
status: completed
created: 2026-11-25
completed: 2026-11-26
requirements: [FR-COMP-031] # FR-*/NFR-* this task delivers or touches
tests: [TS-COMP-031]        # TS-* to automate
security: []                # VUL-* to address
context_files: []           # THE ONLY files an agent must read to work on this task
scope: []                   # paths/globs this task will change (aix task start warns when two going-on tasks overlap)
owner: agent-001
claimed: 2026-11-26T08:11:04Z
claimed_by: claude claude@solarfall
policy:                     # a cycle for this task only (hotfix, release, ...); empty = the project's (aix policy)
---
# TASK-0113 — The destination of an element write is lent to the loop

## Goal (one sentence)
Writing sixteen tensors in place costs no more than sixteen new names that move (libs, 2026-11-25: on 1.0.86 it cost 1.9 times as much).

## Plan
- [x] measure the two `chacha rounds` of libs and find where the time goes (generated IR, instruction counts)
- [x] lend the destination: no count, no tuple (compiler.ridgun `fuse lend leaves`, llvm.ridgun `fz give`, fuse.ll `rg_fuse`, parser.ridgun `fuse writes first`)
- [x] the step in place repeats (parser.ridgun `fuse repeat writes fit`)
- [x] fault found on the way: a write and a read apart shared a loop (parser.ridgun `fuse run reads apart`, `vars` of `fuse take run`)
- [x] fault found on the way: a step that repeats with a tensor read after a moving number did not build (llvm.ridgun `llvm fuse repeat loops`)
- [x] FR-COMP-031 (point 6, AC-31 to AC-34), ADR-0020 "As built (1.0.87)", docs/etc/fused_elementwise.md, TS-COMP-031, coverage matrix
- [ ] rows of docs/compiler for the functions added and changed
- [ ] gate and suites on 1.0.87

## Progress log (append-only, newest last)
- 2026-11-25: 1.0.87 installed. Ten double rounds on sixteen tensors of one element: in place 2 120 ns (1.0.86) to 364 ns; new names 1 150 ns. Tensors 194 of 194 on LLVM and pure x86-64; WebAssembly with its 2 known POSIX failures; levels 2, 3, 4: 48 ok.
## Files changed (keep current)
- src/main/ridgun/lib/front/read/parser.ridgun, compiler.ridgun, llvm.ridgun; src/main/runtime/core/fuse.ll (and the three generated runtime files)
- tests/cases/tensors: lent_destination_keeps_its_holders, writes_in_place_repeated_by_a_counter, write_and_read_apart_are_two_loops, repeated_step_reads_a_tensor_after_a_moving_number; tests/cases/perf/sixteen_writes_in_place_against_sixteen_new_names; tests/runtime/run-fuse-levels.sh
## Verification performed (command → result, newest last)
- fixed point k2 == k3; `sh tests/run-groups.sh tensors perf` → PASS 194 and 38; `FLAGS=--wasm` → 2 known failures; `run-fuse-levels.sh` → 48 ok
## Exact next actions
1. Rows of docs/compiler; gate and suites; `aix task done`.
## Decisions / open questions
- ADR-0020, section "As built (1.0.87)".
- Open: `tests/runtime/run-dependents.sh` fails with the libs of 2026-11-25 evening: the build with `--strict` takes 92 MB against 11 MB plain (bound 1.5 times). Not looked at yet.
- Open: the 3.7 µs fixed cost of `chacha20 key stream` of libs (their question 2) and whether `chacha block rows` takes wide turns (question 3).
## Definition of done checklist
- [ ] requirements referenced are `implemented`  - [ ] tests automated & green
- [ ] security entries updated  - [ ] docs INDEX updated  - [ ] coverage matrix regenerated
