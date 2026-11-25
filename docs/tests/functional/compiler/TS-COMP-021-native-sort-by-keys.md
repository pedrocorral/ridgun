---
id: TS-COMP-021
title: "`sort by ints` and `sort by texts` order a list by a list of keys, are stable, and stop on lists of different lengths"
level: functional
covers: [FR-COMP-021]
status: automated
automated_in:
  - tests/cases/lists/sort_by_ints_and_texts.ridgun
  - tests/cases/lists/sort_by_lists_of_different_lengths_fails.ridgun
  - tests/cases/perf/sort_by_100k_elements.ridgun
---
# TS-COMP-021 — Native sort by keys

FR-COMP-021 has no section "Acceptance Criteria". This TS maps the tests to the numbered items of its section "Requirements" (§1 to §7).

Two tests are functional. `sort_by_100k_elements.ridgun` is a performance test: it has a time limit (`max-ms: 1000`).

## Preconditions / fixtures
- The compiler `bin/ridgunc` (or the one named by `RIDGUNC`).
- The LLVM tools for the LLVM path. The runner builds each case for LLVM and for the pure x86-64 encoder.
- A machine that is not loaded, for the time limit. Do not run the group under `nice`.
- Run: `sh tests/run-groups.sh lists perf`. For WebAssembly: `FLAGS=--wasm sh tests/run-groups.sh lists perf`.

## Steps / inputs
| Test file | What it checks |
|---|---|
| `tests/cases/lists/sort_by_ints_and_texts.ridgun` | The two sorts return the elements in the order of their keys. Equal keys keep the input order. Texts are ordered like `<` (bytes; a prefix comes first). The sorts work on an empty list, a list of one element, a list of records, a list built at run time and the tail of a list. |
| `tests/cases/lists/sort_by_lists_of_different_lengths_fails.ridgun` | A key list of another length stops the program with `runtime error: sort by: the lists have different lengths` and exit status 1. |
| `tests/cases/perf/sort_by_100k_elements.ridgun` | Each sort orders 100 000 pseudo-random elements. The whole program, with the building of the lists, ends in under 1 000 ms. |

## Expected results (map to acceptance criteria)
- FR-COMP-021 §1 (order) → `sort_by_ints_and_texts.ridgun`
- FR-COMP-021 §2 (stable) → `sort_by_ints_and_texts.ridgun`
- FR-COMP-021 §3 (new list, inputs unchanged, one more reference) → not proven by an automated test of this TS. No case reads `xs` or `keys` again after the sort, and no case counts live heap blocks.
- FR-COMP-021 §4 (lengths) → `sort_by_lists_of_different_lengths_fails.ridgun`
- FR-COMP-021 §5 (any list) → `sort_by_ints_and_texts.ridgun`
- FR-COMP-021 §6 (speed) → partly, `sort_by_100k_elements.ridgun`. The limit of the case is 1 000 ms for the whole program on each backend. The requirement is 100 ms for `sort by ints` alone on LLVM. The case does not time the sort alone.
- FR-COMP-021 §7 (backends) → partly. The runner builds the three cases for LLVM and for the pure x86-64 encoder. No test checks the ARM64 placeholder.

## Not covered here (to avoid duplication)
- Lists in general (`map`, `filter`, `fold`, `::`, patterns): tests in `tests/cases/lists/` under other TS ids.
- `tensor from list` and `tensor to list`: see TS-COMP-020.
- Sorting tensors in place and a comparison function given by the caller: out of scope of FR-COMP-021.

## Tests without a marker that belong here
none
