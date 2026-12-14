---
id: TASK-0181
title: Step 1d: the parser of rows, atoms, texts, bodies and options
status: going-on
created: 2026-12-13
completed:
requirements: [FR-COMP-047, FR-COMP-041, FR-COMP-039, FR-COMP-038]
tests: [TS-COMP-057]        # TS-* to automate
security: []                # VUL-* to address
context_files: [docs/compiler/design/STONE.md, docs/compiler/design/03-data.md, docs/compiler/design/04-front.md, docs/compiler/design/15-compose-front.md]
scope: [src/main/ridgun/lib/front/read/parser.ridgun, src/main/ridgun/lib/front/read/compose.ridgun]
parent: TASK-0171
owner: agent-001
claimed: 2026-12-14T00:43:43Z
claimed_by: claude claude@solarfall
policy:                     # a cycle for this task only (hotfix, release, ...); empty = the project's (aix policy)
---
# TASK-0181 — Step 1d: the parser of rows, atoms, texts, bodies and options

## Goal (one sentence)
The rules of the parser for clauses, bodies, rows, atoms (literals, texts with code, groups, lists, lambdas, masks, indexes) and options (04 stage 2): `row` is the first knot; no operator applied, no name joined.
## Plan
- [x] `clause item`, `body`, `row`, `atom`, `options` as 15 §4 draws them
- [x] Tests: each atom, a text with code inside a text, a block, guards and alternatives, an error in a row and where it restarts
## Progress log (append-only, newest last)
- 2026-12-13: created by splitting TASK-0171 (08 step 1) into tasks of a day.
- 2026-12-14: written with TASK-0180/TASK-0181 as one version (ASSUMPTIONS A18): S, the cursor, the rules, `surface of`. The comparison run found forms the reader in use takes and 04 does not write, now read (A21): a field without `:`, `mut` before a field, clauses whose names start with `import`, `export` or `opaque type`, a quota inside a row, `(=> T)`, a number in the name of a signature. It found two errors of 1.1.68.37's layout (a lambda of several lines inside a group; `"{"` in test lexer), repaired in 1.1.68.37 before its commit, and E65 (a library against the brace rule; the parser said a text not closed after the lexer: repaired, `closer fault`).
- 2026-12-14: the names of 15 §3 (`expect`, `recover`); the wiring of 15 §5 in `front/read/compose` (`surface of`; 02 names it `read file`, a built-in).
- 2026-12-14: committed as 1.1.68.38.
## Files changed (keep current)
- `src/main/ridgun/lib/front/read/surface.ridgun`, `cursor.ridgun`, `parser.ridgun`, `compose.ridgun` (new); `front/read/lexer.ridgun` (the bytes of a token, 1.1.68.37)
- `src/test/ridgun/test parser.ridgun` (new); `tests/runtime/run-parser.sh` (new), `reading-stage.sh` (new, shared with `run-layout.sh`), `reading-decided.txt` (new); `tests/gate.sh` (the group `parser`)
- docs: `docs/compiler/parse.md` (new), `INDEX.md`, `ASSUMPTIONS.md` (A16 to A21), `FINDINGS.md` (E65); TS-COMP-057 (new), TS-COMP-056, the test INDEX
## Verification performed (command → result, newest last)
- `test parser` built by 1.1.68.37 → `[PASS] test parser` (e1 to e34)
- `sh tests/runtime/run-parser.sh` with 1.1.68.37 → the unit checks pass on x86_64-linux and x86_64-elf; the 683 sources of the compiler, the suites and the 38 libraries of .stable/deps that must build parse with no diagnostic but the decided ones (E65, log.ridgunlib:132, three diagnostics of the lexer); 20 000 lines in 1 315 ms, 10 000 in 655 ms; peak 309 212 KB against 159 712 KB; a call nested 20 000 deep and a chain of 20 000 `::` in 510 ms, 10 000 in 253 ms; peak 127 200 KB against 64 560 KB
- `sh tests/runtime/run-layout.sh` through the shared runner → passes as before (683 sources)
- `sh tests/runtime/run-ratchets.sh` → every count at or under its line
- The compiler 1.1.68.38 built by itself builds itself to the same bytes
## Exact next actions
1. The gate of 1.1.68.38; `aix task done` once the required checks of the cycle pass (they include `as-dependency`, E50, and `build-tool`, A6, open before this task). Then TASK-0182.
## Decisions / open questions
- The design (docs/compiler/design) is the owner's: it is read and followed, never edited. Where it seems wrong, the case goes to FINDINGS.
## Definition of done checklist
- [x] FR-COMP-047 points 11 to 13 for the parser of rows, atoms, texts, bodies and options: n lines of bodies with rows, texts and options; a chain of `::` and a call nested n deep, at n = 10 000 and 20 000; the time of the larger less than 3 times the smaller plus 300 ms, its peak memory less than 2.5 times, in a script of `tests/runtime` the gate runs (as `run-lexer.sh` of TASK-0178); and the compiler built by itself takes no more time or memory than the installed one. The places where such a stage goes quadratic are measured, not assumed: a list grown at its end, a recovery that reads an item again from its start, a search of every token for each comment.
- [x] Closed when: every source of the suites and of the compiler parses to S with no `Diag`.
- [x] Every new or moved function has its test at its stage (values in, values out)
- [x] The compiler built by itself builds itself to the same bytes (fixed point)
- [ ] The gate is green, apart from the faults open before the task (FINDINGS), each named
- [x] No ratchet of 01 §9 went up; the lines of the ratchets lowered where a count fell
- [x] Installed (bin/ridgunc), committed (+0.0.0.1), docs/compiler/*.md say what is true
- [x] Nothing of docs/compiler/design edited
