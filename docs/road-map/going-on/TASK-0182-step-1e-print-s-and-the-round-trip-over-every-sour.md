---
id: TASK-0182
title: Step 1e: print S, and the round trip over every source as golden tests
status: going-on
created: 2026-12-13
completed:
requirements: [FR-COMP-047, FR-COMP-041, FR-COMP-008]
tests: [TS-COMP-058]        # TS-* to automate
security: []                # VUL-* to address
context_files: [docs/compiler/design/STONE.md, docs/compiler/design/03-data.md, docs/compiler/design/04-front.md]
scope: [src/main/ridgun/lib/front/read/print.ridgun, src/main/ridgun/lib/front/read/dump.ridgun]
parent: TASK-0171
owner: agent-001
claimed: 2026-12-14T01:43:54Z
claimed_by: claude claude@solarfall
policy:                     # a cycle for this task only (hotfix, release, ...); empty = the project's (aix policy)
---
# TASK-0182 — Step 1e: print S, and the round trip over every source as golden tests

## Goal (one sentence)
`print : SFile => Text` (04 stage 2), comments put back by span, and the round trip `print (parse f)` over every source of the suites and of the compiler as golden tests.
## Plan
- [x] `front/read/print`, one function per node kind, through the walk of S
- [x] The golden tests: the round trip over every source, run by a group of `tests/runtime` and by the gate
- [x] `front/read/dump`: S without its spans, the form in which the round trip compares two trees (and the checks of the parser read S); TASK-0183 prints it from the driver
## Progress log (append-only, newest last)
- 2026-12-13: created by splitting TASK-0171 (08 step 1) into tasks of a day.
- 2026-12-14: 1.1.68.39. `front/read/print` and `front/read/dump`; `tests/runtime/run-print.sh` (TS-COMP-058) in the gate. Faults found on the way, each an implementation error of the printer before its commit, each repaired by its general rule: options written where the layout reads them (`opens body`, shared with the layout); the writer copied its text at each piece and the walk copied each node, a list or a record used again after a field read or a call (the Pen and the nodes taken apart by patterns, a field read before the last use); a lambda that holds a local copied the list it was given (a function for each list, no lambda; FINDINGS E63 measured). The ratchet of text surgery names the printer as a home, as 01 §9 does. Gate of 1.1.68.38 classified: the faults open before (E47, E50, A6) and `module names` speed, which fails and passes by turns with the same code (FINDINGS E66).
- 2026-12-14: 1.1.68.40. Implementation errors of 1.1.68.39 and 1.1.68.38 against 03 §9 (only the walks end a match with a catch-all): the printer ended its matches on S with one, and the parser chose the parameters of a lambda with one. Each piece of the print now says whether it opens and a space between atoms is a piece, so one total `p atom` places options by the last piece as the layout does; the marks around a tuple are given to it. S keeps the parameters of a lambda as written (rows told apart by `,`). Golden tests: e35 of the parser, e26 of the printer. `p atoms after` is `p spaced atoms` (F5). The rest of the code of step 1 has 55 such matches (layout, cursor, parser, diag): next commit.
- 2026-12-14: 1.1.68.41. The 55 matches of layout, cursor, parser and diag name each constructor (FINDINGS E67): four questions asked of a token by class (`nest of`, `line part of`, `mark row of`, `text part of`), each naming every kind, atom starts that hold the literal and the mark row, roles, levels and severities named each; ASSUMPTIONS A25 says what the rule reaches. Found and repaired on the way: the next element of a part counted as its end in `first ender` and `do ahead` (e36).
## Files changed (keep current)
- src/main/ridgun/lib/front/read/print.ridgun, dump.ridgun (new); lexer.ridgun (`breaks between`, `starts its line`); layout.ridgun (`opens body`)
- src/test/ridgun/test print.ridgun (new); test parser.ridgun (reads S through the dump)
- tests/runtime/run-print.sh (new), reading-stage.sh, run-ratchets.sh, tests/gate.sh
- docs/compiler/print.md (new), lex.md, layout.md, INDEX.md, ASSUMPTIONS.md (A22, A23), FINDINGS.md (E63, E66); TS-COMP-058 (new), TS-COMP-057, the test INDEX
## Verification performed (command → result, newest last)
- `sh tests/runtime/run-print.sh` (RIDGUNC=1.1.68.39) → every check ok: 25 unit checks on both targets; 686 sources and the 38 libraries print back to the same tree; 10 000 / 20 000 lines in 243 / 481 ms, 51 332 / 96 388 KB; nested 10 000 / 20 000 in 175 / 302 ms
- `run-parser.sh`, `run-layout.sh`, `run-ratchets.sh` → ok
- self-build 1.1.68.39 → fixed point (c and d the same bytes)
## Exact next actions
1. The gate of 1.1.68.39; then `aix task done` once the policy can pass (E50, A6 make it fail today).
## Decisions / open questions
- The design (docs/compiler/design) is the owner's: it is read and followed, never edited. Where it seems wrong, the case goes to FINDINGS.
## Definition of done checklist
- [x] FR-COMP-047 points 11 to 13 for the printer of S and the round trip: the print of a tree of n lines, its comments kept, at n = 10 000 and 20 000; the time of the larger less than 3 times the smaller plus 300 ms, its peak memory less than 2.5 times, in a script of `tests/runtime` the gate runs (as `run-lexer.sh` of TASK-0178); and the compiler built by itself takes no more time or memory than the installed one. The places where such a stage goes quadratic are measured, not assumed: a list grown at its end, a recovery that reads an item again from its start, a search of every token for each comment.
- [x] Closed when: `print (parse f)` gives back every source of the suites and of the compiler (08 step 1).
- [x] Every new or moved function has its test at its stage (values in, values out)
- [x] The compiler built by itself builds itself to the same bytes (fixed point)
- [ ] The gate is green, apart from the faults open before the task (FINDINGS), each named
- [x] No ratchet of 01 §9 went up; the lines of the ratchets lowered where a count fell
- [x] Installed (bin/ridgunc), committed (+0.0.0.1), docs/compiler/*.md say what is true
- [x] Nothing of docs/compiler/design edited
