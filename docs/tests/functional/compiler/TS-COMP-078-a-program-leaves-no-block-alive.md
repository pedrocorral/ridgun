---
id: TS-COMP-078
title: A program that comes to its end leaves no block alive
level: functional
covers: [FR-COMP-002]
status: automated
automated_in:
  - tests/runtime/run-live-blocks.sh
  - tests/run_case.sh
  - tests/runtime/run-cases-alone.sh
---
# TS-COMP-078 — A program that comes to its end leaves no block alive

Every value goes with its last holder (FR-COMP-002). So a program whose work has ended, and whose runtime has let go of what it keeps until the end, has no block alive. The program counts them itself when the variable `RIDGUN_LIVE` is in its environment. One left, or one let go twice, is a text and status 1.

## What the runtime keeps until the end
The list is `rg_roots_let_go` (core/call.ll), one line for each kind, with its reason. Today it has one: the answers of `idem ::` functions and the arguments they are kept under (FR-COMP-035), with the agents among them.

## Steps / inputs
| Part | Input | What it checks |
|---|---|---|
| memory | every case of `tests/cases` that comes to its end, run by the two programs that run a case, on x86_64-linux, x86_64-elf and wasm32 | No block is left. There is no bound and no list of cases that may leave one. |
| memory | trees, tensors and lists; answers and an agent kept by `idem ::`; variables set; a map and an agent on threads | None is left, and nothing is said. |
| errors | an agent whose state holds its own handle | Asked, it says how many blocks are left and ends with status 1; not asked, it ends as any other. |
| neighbours | a program that ends by `sys exit`, and one that stops by a trap | Their own status and text, and nothing of the count. |
| neighbours | the two programs that run a case | Each asks for the count. |

## Expected results (map to acceptance criteria)
- AC4 → all rows.

## Not covered here
- A program that ends by a trap or by `sys exit`: its values are never let go, so there is nothing to count. They are 73 cases on 2026-12-25.
- The programs the other groups of `tests/runtime` build, and the compiler and `stable` themselves.
- A block made and let go later than it could be: the count is taken at the end (the peaks of memory are asked by the groups `memory-of-texts` and `block-cost`).
