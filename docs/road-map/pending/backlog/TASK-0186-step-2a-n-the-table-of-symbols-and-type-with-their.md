---
id: TASK-0186
title: Step 2a: N, the table of symbols and Type, with their verifier and dump
status: pending             # pending | going-on | blocked | completed
created: 2026-12-14
completed:
requirements: [FR-COMP-047]
tests: [TS-COMP-061]
security: []                # VUL-* to address
context_files: [docs/compiler/design/STONE.md, docs/compiler/design/03-data.md, docs/compiler/design/04-front.md, docs/compiler/design/09-composition.md]
scope: [src/main/ridgun/lib/front/meaning/core.ridgun, src/main/ridgun/lib/front/meaning/symbols.ridgun, src/main/ridgun/lib/front/check/type.ridgun, src/main/ridgun/lib/front/meaning/dump.ridgun]
parent: TASK-0172
owner:                      # the seat that holds it (agent-001 ...), signed by aix task start
claimed:
claimed_by:                 # tool user@host behind the seat at that moment (stays after the seat is released)
policy:                     # a cycle for this task only (hotfix, release, ...); empty = the project's (aix policy)
---
# TASK-0186 — Step 2a: N, the table of symbols and Type, with their verifier and dump

## Goal (one sentence)
The data of 03 §2, §3 and §5 as types of their own files: the table of symbols (`SymInfo`, `Slot`, `Sig`, `Attrs`, `Body`), `Type`, and N (`NFn`, `NExpr`, `NKind`, `NPat`, `Callee`), each with its verifier and its printer.
## Plan
- [x] `front/meaning/symbols`: `SymKind`, `Slot`, `Body`, `SymInfo`, `Attrs`, `Variant`; the table by number (`KeyMap Int SymInfo`: `Loci` is a draft, FR-COMP-044) with `add symbol`, `symbol of`, `next sym`; the rows of the registry are put first by 2c
- [x] `Type`, `Dim` and `Sig` of 03 §3 with their text, in `front/meaning/types` (ASSUMPTIONS A41: front/check is to the right of stage 3)
- [x] `front/meaning/core`: N of 03 §5 and its walk (`n kids`, `n map kids`); the builders come with the reader that calls them (2g)
- [x] The verifier of N (04 stage 4, last paragraph): no `Word`, no `Row`; every `Local` bound before its use on every path; every `Callee` a symbol of the table. A fault is an internal error with the stage and the place
- [x] The printer of N (`front/meaning/dump`); `ridgunc dump --stage 4` moves to 2g, the first step that makes N from a source (ASSUMPTIONS A42)
- [x] Unit tests of each operation and check (values in, values out), on both targets
## Progress log (append-only, newest last)
- 2026-12-14: created by splitting TASK-0172 (08 step 2) into tasks of a day.
- 2026-12-14, 1.1.68.60: `front/meaning/types`, `symbols`, `core`, `verify`, `dump` written with their unit checks (test core) and run-core.sh (the gate group `core`); TS-COMP-061. Decided: A41 (the place of `Type`), A42 (the names of the constructors; no `PTensor`, no kind of a hole, no `LMinInt` in N; the dump command with 2g).
## Files changed (keep current)
- src/main/ridgun/lib/front/meaning/types.ridgun, symbols.ridgun, core.ridgun, verify.ridgun, dump.ridgun (new)
- src/test/ridgun/test core.ridgun (new); tests/runtime/run-core.sh (new), tests/gate.sh, tests/runtime/run-lint.sh (the new files among those 08 writes)
- docs/compiler/meaning-types.md, meaning-symbols.md, meaning-core.md, meaning-verify.md, meaning-dump.md (new), INDEX.md, ASSUMPTIONS.md (A41, A42); TS-COMP-061 and its index row
## Verification performed (command → result, newest last)
- `sh tests/runtime/run-core.sh` → the unit checks on both targets; a chain of 20 000, 40 000 and 60 000 lets: no fault, instructions and peak linear.
- a copy of test core with two expectations changed → the two checks fail, with their texts.
- `sh tests/runtime/run-lint.sh` → the new files break no rule; `sh tests/runtime/run-ratchets.sh` → no count above its line (a number sentinel of the first draft of the verifier was taken out).
- fixed point from 1.1.68.59: c = d.
## Exact next actions
1. Close with `aix task done` when E50 and A6 no longer fail (the policy runs the gate).
## Decisions / open questions
- The design (docs/compiler/design) is the owner's: it is read and followed, never edited. Where it seems wrong, the case goes to FINDINGS.
- The measure of growth is the rule of tests/runtime/growth.sh (ASSUMPTIONS A35).
## Definition of done checklist
- [x] Closed when: the types, the verifier and the printer exist, each with its tests; nothing of the build reads them yet.
- [x] Every new or moved function has its test at its stage (values in, values out)
- [x] The compiler built by itself builds itself to the same bytes (fixed point)
- [x] No ratchet of 01 §9 went up; the lines of the ratchets lowered where a count fell
- [ ] Installed (bin/ridgunc), committed (+0.0.0.1), docs/compiler/*.md say what is true
- [x] Nothing of docs/compiler/design edited
