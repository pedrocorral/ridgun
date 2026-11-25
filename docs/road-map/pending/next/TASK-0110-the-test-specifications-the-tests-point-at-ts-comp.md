---
id: TASK-0110
title: The test specifications the tests point at: TS-COMP, TS-VM and TS-UNIT documents in docs/tests
status: pending             # pending | going-on | blocked | completed
created: 2026-11-25
completed:
requirements: []            # FR-*/NFR-* this task delivers or touches
tests: []                   # TS-* to automate
security: []                # VUL-* to address
context_files: []           # THE ONLY files an agent must read to work on this task
scope: []                   # paths/globs this task will change (aix task start warns when two going-on tasks overlap)
owner:                      # the seat that holds it (agent-001 ...), signed by aix task start
claimed:
claimed_by:                 # tool user@host behind the seat at that moment (stays after the seat is released)
policy:                     # a cycle for this task only (hotfix, release, ...); empty = the project's (aix policy)
---
# TASK-0110 — The test specifications the tests point at

## Goal (one sentence)
Every test of the project points at a test specification that exists, and every requirement has one (AGENTS.md rule 5).

## Plan
- [x] The 27 documents the markers named and that did not exist (24 TS-COMP, TS-VM-002, TS-VM-003, TS-UNIT-001); docs/tests/ with its indexes and rules.
- [x] The 13 requirements that had no specification (TS-COMP-003, 006, 010, 012, 013, 019, 026, 028, 029, TS-TOOL-001 to 003, TS-VM-001).
- [x] Markers: 119 test files had none and several suites had a requirement id where a TS id belongs. Now every test file has a `@tests TS-...` marker but the 16 of the list below.
- [x] `verified_by` of the requirements; `aix docs coverage` (41 requirements, 40 specifications).
- [ ] The requirements still to write (below), and the criteria no test proves.

## What the reading found (the work that follows from this task)
Tests of a rule no requirement states (left without a marker on purpose: the rule must be a requirement first):
1. `lists/concat_and_patterns`: `::` and the list patterns (docs/lang/spec.md).
2. `parallel/dag_cycle_fails`: `||` bindings in a circle do not build.
3. `records/with_update`: `r with f = v, g = w` (owner, 2026-10-23; spec.md still shows the old form).
4. `records/record_type_named_with_one_letter`, `syntax/type_name_of_one_letter_fails`, `syntax/constructor_name_of_one_letter_fails` (FINDINGS A37 only).
5. `removed/hardware_declaration_fails`, `removed/hardware_then_unknown_line_fails`, `syntax/unknown_top_level_line_fails`, `syntax/unknown_character_fails`, `syntax/declaration_without_a_name_fails`.
6. `strings/char_at_bounds`, `strings/interpolation_and_raw`, `strings/slice_concat_consistency`.
7. `tests/runtime/run-internal-errors.sh`.

Requirements that say something the code or a test contradicts:
- FR-COMP-002 AC2: `(2, 2, 1, 0, 1, 1)` in the criterion, `(2, 2, 1, 0, 2, 0)` asserted by the suite.
- FR-COMP-004 point 3 (more than 8 parameters get a plain call) against `mutual_tail_calls_with_ten_parameters` (1.0.68); AC-1 (no `.rs` file) against `tests/integration.rs`.
- FR-COMP-008 AC-4 (comma tuple signatures pass) against `strict/tuple_return_fails`.
- FR-COMP-011: AC-2 says 50 ms, the suite asserts 200 ms; OPT-020 and OPT-023 are tested and not listed; AC-3 (600 000 rounds of SHA-256) has no test.
- FR-COMP-012 Tier 3 (a name of a transitive import is visible) against FR-COMP-032 point 1 and its test.
- FR-COMP-013 point 5 names the trees that ADR-0018 removed; AC-5 and FR-COMP-012 AC-6 name `python3 tests/run.py`.
- FR-COMP-018 title and point 1 (every tensor is numeric) against its own note (only `Tensor_GPU` since 0.9.37).
- FR-COMP-020 to 024 have no acceptance criteria section; FR-COMP-020 is `approved` and implemented.
- FR-COMP-021 point 6, FR-COMP-022 point 9, FR-COMP-023 point 4: the time limits of the tests are looser than the requirement.
- FR-COMP-032: its one marked test proves a rule of the parser no point states.
- FR-COMP-034 AC-1 (the 896-bit message) and AC-3 (Appendix C, AES-256) against the tests (448 bits; Appendix B, AES-128).
- FR-TOOL-001 (still describes `where` and `hardware`), FR-TOOL-002 point 1 (file names), FR-COMP-006 point 3 (`lib` prefix), FR-VM-001 (`read bytes` gives a list; names Rust functions), FR-VM-002 AC2 (status 1; the case uses 3).

Criteria with no test at all: `sys read into` (FR-COMP-022 point 5); FR-COMP-015 AC-4 and AC-5; FR-COMP-031 AC-19 (ChaCha20 on a page) and AC-24 (more than 20 tensors); FR-COMP-013 AC-4 and AC-5; FR-COMP-026 AC-5 and AC-6; FR-COMP-008 AC-2; FR-COMP-019 (a draft, nothing built).

## Progress log (append-only, newest last)
- 2026-11-25: written by reading the tests and the requirements; no test was run to write a document. After the markers: 18 groups of cases pass, the unit suites `operator matrix`, `names`, `basics` pass.

## Verification performed (command → result, newest last)
- for each of the 40 documents, `automated_in` is the set of files that carry its marker; `grep -rn "@tests FR-" tests src/test` gives nothing
- `aix docs validate` → 0 errors; `aix docs coverage` → one gap, FR-COMP-019 (a draft)
- `sh tests/run-groups.sh` on 18 groups → all pass (the markers are comment lines)

## Exact next actions
1. A task for the requirements to write and the contradictions above, one by one, each with the owner's word where the requirement and the code differ.

## Decisions / open questions
- Which side is right in each contradiction is not decided here: AGENTS.md rule 1 asks for a conflict record and the owner's word.

## Definition of done checklist
- [ ] requirements referenced are `implemented`  - [ ] tests automated & green
- [ ] security entries updated  - [ ] docs INDEX updated  - [ ] coverage matrix regenerated
