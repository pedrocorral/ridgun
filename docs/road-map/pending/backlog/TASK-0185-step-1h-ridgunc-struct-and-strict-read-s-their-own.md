---
id: TASK-0185
title: Step 1h: ridgunc struct and --strict read S; their own grammars go
status: pending             # pending | going-on | blocked | completed
created: 2026-12-13
completed:
requirements: [FR-COMP-047, FR-COMP-041]
tests: []                   # TS-* to automate
security: []                # VUL-* to address
context_files: [docs/compiler/design/STONE.md, docs/compiler/design/04-front.md, src/main/ridgun/lib/tools/structure.ridgun]
scope: [src/main/ridgun/lib/tools/structure.ridgun, src/main/ridgun/lib/front/read/tokencheck.ridgun]
parent: TASK-0171
owner:                      # the seat that holds it (agent-001 ...), signed by aix task start
claimed:
claimed_by:                 # tool user@host behind the seat at that moment (stays after the seat is released)
policy:                     # a cycle for this task only (hotfix, release, ...); empty = the project's (aix policy)
---
# TASK-0185 — Step 1h: ridgunc struct and --strict read S; their own grammars go

## Goal (one sentence)
`ridgunc struct` and `--strict` read S; their own scanners and grammars are deleted.
## Plan
- [ ] `ridgunc struct` on S
- [ ] `--strict` on S
- [ ] The old scanners deleted, each by grep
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
- [ ] FR-COMP-047 points 11 to 13 for `ridgunc struct` and `--strict` over S: struct and strict of n lines, at n = 10 000 and 20 000; the time of the larger less than 3 times the smaller plus 300 ms, its peak memory less than 2.5 times, in a script of `tests/runtime` the gate runs (as `run-lexer.sh` of TASK-0178); and the compiler built by itself takes no more time or memory than the installed one. The places where such a stage goes quadratic are measured, not assumed: a list grown at its end, a recovery that reads an item again from its start, a search of every token for each comment.
- [ ] Closed when: `ridgunc struct` and `--strict` read S; their scanners are absent (grep).
- [ ] Every new or moved function has its test at its stage (values in, values out)
- [ ] The compiler built by itself builds itself to the same bytes (fixed point)
- [ ] The gate is green, apart from the faults open before the task (FINDINGS), each named
- [ ] No ratchet of 01 §9 went up; the lines of the ratchets lowered where a count fell
- [ ] Installed (bin/ridgunc), committed (+0.0.0.1), docs/compiler/*.md say what is true
- [ ] Nothing of docs/compiler/design edited
