---
id: FR-VM-004
title: A text costs less memory: block sizes between the powers of two, then one block for a text
status: implemented
priority: should
created: 2026-11-27
updated: 2026-12-30
depends_on: []
verified_by: [TS-VM-004]
related: [ADR-0013, ADR-0022]
---
# FR-VM-004 — A text costs less memory

## State
| Criterion | State |
|---|---|
| AC-1 | Held by the 14 cases of `tests/cases/strings` of TS-VM-004 (written before the change); step A (1.0.97) passes them on the three back ends. |
| AC-2 (step A) | Done in 1.0.97 on the LLVM back end and the pure x86-64 encoder: 133, 137, 207 and 362 MB (bounds 141, 148, 221, 381). Checked by `tests/runtime/run-memory-of-texts.sh`. |
| AC-3 (step A) | Done in 1.0.97: tuples 141 MB, records 191 MB, lists 141 MB (1.0.96: 181, 241, 181). |
| AC-4 | Done in 1.0.98 (step B) on the LLVM back end and the pure x86-64 encoder: 72, 72, 117 and 267 MB (bounds 77, 77, 125, 285). Checked by `tests/runtime/run-memory-of-texts.sh`. |
| AC-5 | Held: `one_text_kept_in_many_places_is_one_text` and `a_million_texts_made_and_dropped_five_rounds_leave_nothing` (73 MB; bound 90 since step B). |
| AC-6, AC-7 | Held by the cases of TS-VM-004; step A passes them. |
| AC-8 | Step A: +5 % in the loop of texts. Step B: 0.83 of 1.0.97 in the same loop and 0.78 in a loop that joins, slices and reads (bound 1.1). |
| AC-9 | The three back ends run AC-1, AC-5, AC-6; AC-2 and AC-4 on the first two (the WebAssembly peak does not follow the allocator: ADR-0022). |
| AC-10 to AC-13 | Step A: AC-10 and AC-11 by the cases (all pass); AC-12 and AC-13: see TASK-0115 for the gate and the reader. Step B: the same cases pass on the three back ends; an independent reader compared 21 programs with 1.0.97 (ADR-0022). |

## History
- 2026-12-29: back to `approved` the same day: no code carries `@implements FR-VM-004`, and the check of the documents asks for it before `implemented`. It is set again when the mark is in the code. What was read stays true:
- 2026-12-29: its tests hold with 1.1.69.0 in `bin/` (commit 0b25f96c). Read by the requirements session in the record of the install, `tests/installed/1.1.69.0.txt`, on the installed bytes: the group `memory-of-texts` of the gate (0 lines fail, 3 hold) and the group `checks` (0 fail, 68 hold). The cases were not run again by that session.
