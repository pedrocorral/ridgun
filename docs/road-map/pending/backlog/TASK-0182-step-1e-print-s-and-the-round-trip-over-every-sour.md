---
id: TASK-0182
title: Step 1e: print S, and the round trip over every source as golden tests
status: pending             # pending | going-on | blocked | completed
created: 2026-12-13
completed:
requirements: [FR-COMP-047, FR-COMP-041, FR-COMP-008]
tests: []                   # TS-* to automate
security: []                # VUL-* to address
context_files: [docs/compiler/design/STONE.md, docs/compiler/design/03-data.md, docs/compiler/design/04-front.md]
scope: [src/main/ridgun/lib/front/read/print.ridgun]
parent: TASK-0171
owner:                      # the seat that holds it (agent-001 ...), signed by aix task start
claimed:
claimed_by:                 # tool user@host behind the seat at that moment (stays after the seat is released)
policy:                     # a cycle for this task only (hotfix, release, ...); empty = the project's (aix policy)
---
# TASK-0182 — Step 1e: print S, and the round trip over every source as golden tests

## Goal (one sentence)
`print : SFile => Text` (04 stage 2), comments put back by span, and the round trip `print (parse f)` over every source of the suites and of the compiler as golden tests.
## Plan
- [ ] `front/read/print`, one function per node kind, through the walk of S
- [ ] The golden tests: the round trip over every source, run by a group of `tests/runtime` and by the gate
## Progress log (append-only, newest last)
- 2026-12-13: created by splitting TASK-0171 (08 step 1) into tasks of a day.
## Files changed (keep current)
-
## Verification performed (command → result, newest last)
-
## Exact next actions
1. Read the context files; then the first item of the plan.
## Decisions / open questions
- The design (docs/compiler/design) is the owner's: it is read and followed, never edited. Where it seems wrong, the case goes to FINDINGS.
## Definition of done checklist
- [ ] FR-COMP-047 points 11 to 13 for the printer of S and the round trip: the print of a tree of n lines, its comments kept, at n = 10 000 and 20 000; the time of the larger less than 3 times the smaller plus 300 ms, its peak memory less than 2.5 times, in a script of `tests/runtime` the gate runs (as `run-lexer.sh` of TASK-0178); and the compiler built by itself takes no more time or memory than the installed one. The places where such a stage goes quadratic are measured, not assumed: a list grown at its end, a recovery that reads an item again from its start, a search of every token for each comment.
- [ ] Closed when: `print (parse f)` gives back every source of the suites and of the compiler (08 step 1).
- [ ] Every new or moved function has its test at its stage (values in, values out)
- [ ] The compiler built by itself builds itself to the same bytes (fixed point)
- [ ] The gate is green, apart from the faults open before the task (FINDINGS), each named
- [ ] No ratchet of 01 §9 went up; the lines of the ratchets lowered where a count fell
- [ ] Installed (bin/ridgunc), committed (+0.0.0.1), docs/compiler/*.md say what is true
- [ ] Nothing of docs/compiler/design edited
