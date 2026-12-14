---
id: TASK-0184
title: Step 1g: stable format reads S; its own scanner goes
status: pending             # pending | going-on | blocked | completed
created: 2026-12-13
completed:
requirements: [FR-COMP-047, FR-COMP-041, FR-COMP-008]
tests: [TS-COMP-058]        # TS-* to automate
security: []                # VUL-* to address
context_files: [docs/compiler/design/STONE.md, docs/compiler/design/04-front.md, src/main/ridgun/lib/tools/formatter.ridgun]
scope: [src/main/ridgun/lib/tools/formatter.ridgun]
parent: TASK-0171
owner:                      # the seat that holds it (agent-001 ...), signed by aix task start
claimed:
claimed_by:                 # tool user@host behind the seat at that moment (stays after the seat is released)
policy:                     # a cycle for this task only (hotfix, release, ...); empty = the project's (aix policy)
---
# TASK-0184 — Step 1g: stable format reads S; its own scanner goes

## Goal (one sentence)
`stable format` formats S through `print`; its own scanner and grammar are deleted.
## Plan
- [x] The formatter on S
- [x] The comparison: the formatter gives the files it gave before on every source, or each difference is decided and written
## Progress log (append-only, newest last)
- 2026-12-13: created by splitting TASK-0171 (08 step 1) into tasks of a day.
- 2026-12-14 (1.1.68.58): `tools/formatter` is one function, `format ridgun source` = `surface of` then `print file` (04, what the tools read); its scanner, its column alignment and its rewrites of code (97 functions) are deleted. `stable format` writes nothing for a file that does not read, says its diagnostics and ends with status 1 (`FormatDone`). The differences from the formatter of 1.1.68.57 are decided in ASSUMPTIONS A38 (design 04 over FR-TOOL-001 §2–3, the owner's "Design wins"); FR-TOOL-001 has a note. The ratchets fell: text surgery 546 → 450, literal tests of a text 161 → 147.
## Files changed (keep current)
- src/main/ridgun/lib/tools/formatter.ridgun, src/main/ridgun/stable/main.ridgun, src/main/ridgun/lib/front/read/rtree/lexer.ridgun (a comment)
- src/test/ridgun/test formatter.ridgun, tests/runtime/run-formatter.sh, tests/runtime/run-stable.sh, tests/runtime/run-ratchets.sh, tests/gate.sh
- docs/compiler/formatter.md, stable.md, INDEX.md, ASSUMPTIONS.md (A38); FR-TOOL-001 (note); TS-COMP-058 (AC-18 to AC-21)
## Verification performed (command → result, newest last)
- `sh tests/runtime/run-formatter.sh` (1.1.68.57) → the unit checks on both targets; 695 sources format with no diagnostic but the decided E65 and a second format changes nothing; lines, instructions and peak grow as n.
- `sh tests/runtime/run-stable.sh` with a `stable` built in a scratch copy whose hashmap library was made to pass ADR-0040 (A6 holds for the real one) → the build tool holds, the three checks of `stable format` included.
- `sh tests/runtime/run-ratchets.sh` → every count at or under its line.
## Exact next actions
1. Read the context files; then the first item of the plan.
## Decisions / open questions
- The design (docs/compiler/design) is the owner's: it is read and followed, never edited. Where it seems wrong, the case goes to FINDINGS.
- The speed line of the checklist is measured by tests/runtime/growth.sh (n, 2n and 3n, the second step under 1.2 times the first), the one rule of every check of speed and memory since 1.1.68.50; its head says why two sizes against `3 times + 300 ms` let a square pass.
## Definition of done checklist
- [ ] FR-COMP-047 points 11 to 13 for `stable format` over S: the format of a file of n lines with comments, at n = 10 000 and 20 000; the time of the larger less than 3 times the smaller plus 300 ms, its peak memory less than 2.5 times, in a script of `tests/runtime` the gate runs (as `run-lexer.sh` of TASK-0178); and the compiler built by itself takes no more time or memory than the installed one. The places where such a stage goes quadratic are measured, not assumed: a list grown at its end, a recovery that reads an item again from its start, a search of every token for each comment.
- [ ] Closed when: the formatter gives the same files as before, or each difference is a decided one (08 step 1); its scanner is absent (grep).
- [ ] Every new or moved function has its test at its stage (values in, values out)
- [ ] The compiler built by itself builds itself to the same bytes (fixed point)
- [ ] The gate is green, apart from the faults open before the task (FINDINGS), each named
- [ ] No ratchet of 01 §9 went up; the lines of the ratchets lowered where a count fell
- [ ] Installed (bin/ridgunc), committed (+0.0.0.1), docs/compiler/*.md say what is true
- [ ] Nothing of docs/compiler/design edited
