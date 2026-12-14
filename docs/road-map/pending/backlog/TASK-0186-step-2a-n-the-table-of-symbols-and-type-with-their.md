---
id: TASK-0186
title: Step 2a: N, the table of symbols and Type, with their verifier and dump
status: pending             # pending | going-on | blocked | completed
created: 2026-12-14
completed:
requirements: [FR-COMP-047]
tests: []                   # TS-* to automate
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
- [ ] `front/meaning/symbols`: `SymKind`, `Slot`, `Body`, `SymInfo`, `Sig`, `Attrs`; the table as `Loci SymInfo` with its operations (add, get, the rows of the registry first: ADR-0033)
- [ ] `front/check/type`: `Type` and `Sig` of 03 §3, with the printer of a type
- [ ] `front/meaning/core`: N of 03 §5, the node numbers dense in each function; one builder for each node (10 §3), each deciding nothing
- [ ] The verifier of N (04 stage 4, last paragraph): no `Word`, no `Row`; every `Local` bound before its use on every path; every `Callee` a symbol of the table. A fault is an internal error with the stage and the place
- [ ] The printer of N and `ridgunc dump --stage 4` (the dump family of step 1f)
- [ ] Unit tests of each operation, builder and check (values in, values out), on both targets
## Progress log (append-only, newest last)
- 2026-12-14: created by splitting TASK-0172 (08 step 2) into tasks of a day.
## Files changed (keep current)
-
## Verification performed (command → result, newest last)
-
## Exact next actions
1. Read the context files; then the first item of the plan.
## Decisions / open questions
- The design (docs/compiler/design) is the owner's: it is read and followed, never edited. Where it seems wrong, the case goes to FINDINGS.
- The measure of growth is the rule of tests/runtime/growth.sh (ASSUMPTIONS A35).
## Definition of done checklist
- [ ] Closed when: the types, the verifier and the printer exist, each with its tests; nothing of the build reads them yet.
- [ ] Every new or moved function has its test at its stage (values in, values out)
- [ ] The compiler built by itself builds itself to the same bytes (fixed point)
- [ ] No ratchet of 01 §9 went up; the lines of the ratchets lowered where a count fell
- [ ] Installed (bin/ridgunc), committed (+0.0.0.1), docs/compiler/*.md say what is true
- [ ] Nothing of docs/compiler/design edited
