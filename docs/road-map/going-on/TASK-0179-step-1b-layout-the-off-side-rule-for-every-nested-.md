---
id: TASK-0179
title: Step 1b: layout, the off-side rule for every nested thing (04 stage 1b, FR-COMP-048)
status: going-on
created: 2026-12-13
completed:
requirements: [FR-COMP-047, FR-COMP-041, FR-COMP-048]
tests: [TS-COMP-056]        # TS-* to automate
security: []                # VUL-* to address
context_files: [docs/compiler/design/STONE.md, docs/compiler/design/04-front.md, docs/compiler/design/15-compose-front.md, docs/compiler/design/form/stage1to3.ridgun, docs/requirements/functional/compiler/FR-COMP-041*, docs/requirements/functional/compiler/FR-COMP-048*]
scope: [src/main/ridgun/lib/front/read/layout.ridgun]
parent: TASK-0171
owner: agent-001
claimed: 2026-12-14T00:01:57Z
claimed_by: claude claude@solarfall
policy:                     # a cycle for this task only (hotfix, release, ...); empty = the project's (aix policy)
---
# TASK-0179 — Step 1b: layout, the off-side rule for every nested thing (04 stage 1b, FR-COMP-048)

## Goal (one sentence)
The layout of 04 stage 1b: one off-side rule for items, clauses, blocks and options, written as `Open`, `Next` and `Close` tokens, so no later stage looks at a column.
## Plan
- [x] `lines of`, `close left`, `meet`, `token step`, `close all` as the leaves of 15 §6; `layout` as the combiner of 15 §5
- [x] Tests: each point of FR-COMP-041 and FR-COMP-048 (a line that closes several levels, `|.`, a body line not further right, a group that pops what was opened inside, the line breaks held before the `Close`s, FINDINGS B27)
- [x] The comparison run lists every source of the suites and of the compiler that breaks the column rule; each is corrected or written down (08 step 1)
## Progress log (append-only, newest last)
- 2026-12-13: created by splitting TASK-0171 (08 step 1) into tasks of a day.
- 2026-12-13: `front/read/layout` written as 15 §5 and §6 draw it; the made tokens in `front/read/token`; the decisions the design leaves open are ASSUMPTIONS A10 (the source is given, for the column of a tab), A11 (the level of the clauses), A12 (`do`).
- 2026-12-14: measuring its speed found two faults of the compiler, not of the layout: FINDINGS B39 (a name given at its last mention to a borrowed parameter or to `with` was cloned), fixed in 1.1.68.35, and B41 (a clause that may fall to the next kept its copied parameters to the end of the function), fixed in 1.1.68.36 (A13).
- 2026-12-14: the parser of TASK-0180 read every source with this layout and found a lambda of several lines inside `( )` laid out with no `TNext`: the body line after `=>` opens a block inside a group too (FR-COMP-048 point 6; the case `inside a group` deleted). test lexer writes `"{{"` for `TOpen`.
- 2026-12-14: the ratchet of text surgery counted the bytes the layout read (549 against 547): `column of indent` moves to the lexer, and a word is read with `token bytes` (01 §9 names the lexer the home of the bytes).
- 2026-12-14: committed as 1.1.68.37; the speed check of `run-layout.sh` counts the tokens as growing with the lines (a file that has a line has one token of its own).
## Files changed (keep current)
- src/main/ridgun/lib/front/read/layout.ridgun, front/read/token.ridgun, front/read/lexer.ridgun (the bytes a later stage reads: `token bytes`, `column of indent`)
- src/test/ridgun/test layout.ridgun, src/test/ridgun/test lexer.ridgun
- tests/runtime/run-layout.sh, tests/gate.sh (the group `layout`)
- docs/compiler/layout.md, docs/compiler/lex.md, docs/compiler/INDEX.md, docs/compiler/ASSUMPTIONS.md (A10 to A12)
- docs/tests/functional/compiler/TS-COMP-056-the-layout-places-every-line-by-one-off-side-rule.md and its INDEX row
## Verification performed (command → result, newest last)
- `sh tests/runtime/run-layout.sh` with 1.1.68.37 → the unit checks pass on x86_64-linux and x86_64-elf; the 640 sources that must build lay out with no diagnostic; 20 000 lines in 305 ms, 10 000 in 146 ms; tokens 70 001, 140 001, 210 001; peak 87 560 KB against 46 604 KB.
- `sh tests/runtime/run-lexer.sh` with 1.1.68.37 → passes (517 ms against 261 ms).
- `sh tests/runtime/run-ratchets.sh` → every count at or under its line.
- `sh tests/runtime/run-layout.sh` with the installed 1.1.68.37, the libraries of .stable/deps in the comparison and e24 (agents) → passes; 678 sources with no diagnostic; 296 ms against 146 ms.
- The compiler 1.1.68.37 built by itself builds itself to the same bytes.
## Exact next actions
1. The gate of 1.1.68.37; then TASK-0180.
## Decisions / open questions
- The design (docs/compiler/design) is the owner's: it is read and followed, never edited. Where it seems wrong, the case goes to FINDINGS.
## Definition of done checklist
- [x] FR-COMP-047 points 11 to 13 for the layout: a file of n lines, nested three deep, at n = 10 000 and 20 000; the time of the larger less than 3 times the smaller plus 300 ms, its peak memory less than 2.5 times, in a script of `tests/runtime` the gate runs (as `run-lexer.sh` of TASK-0178); and the compiler built by itself takes no more time or memory than the installed one. The places where such a stage goes quadratic are measured, not assumed: a list grown at its end, a recovery that reads an item again from its start, a search of every token for each comment.
- [x] Closed when: every source of the suites and of the compiler lays out with no `Diag`, or each one listed is corrected or decided.
- [x] Every new or moved function has its test at its stage (values in, values out)
- [x] The compiler built by itself builds itself to the same bytes (fixed point)
- [ ] The gate is green, apart from the faults open before the task (FINDINGS), each named
- [x] No ratchet of 01 §9 went up; the lines of the ratchets lowered where a count fell
- [x] Installed (bin/ridgunc), committed (+0.0.0.1), docs/compiler/*.md say what is true
- [x] Nothing of docs/compiler/design edited
