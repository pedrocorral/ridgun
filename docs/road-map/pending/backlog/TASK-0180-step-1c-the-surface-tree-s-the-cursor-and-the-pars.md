---
id: TASK-0180
title: Step 1c: the surface tree S, the Cursor and the parser of items, signatures and types
status: pending             # pending | going-on | blocked | completed
created: 2026-12-13
completed:
requirements: [FR-COMP-047, FR-COMP-041, FR-COMP-014]
tests: []                   # TS-* to automate
security: []                # VUL-* to address
context_files: [docs/compiler/design/STONE.md, docs/compiler/design/03-data.md, docs/compiler/design/04-front.md, docs/compiler/design/15-compose-front.md, docs/compiler/design/form/stage1to3.ridgun]
scope: [src/main/ridgun/lib/front/read/surface.ridgun, src/main/ridgun/lib/front/read/cursor.ridgun, src/main/ridgun/lib/front/read/parser.ridgun, src/main/ridgun/lib/front/read/compose.ridgun]
parent: TASK-0171
owner:                      # the seat that holds it (agent-001 ...), signed by aix task start
claimed:
claimed_by:                 # tool user@host behind the seat at that moment (stays after the seat is released)
policy:                     # a cycle for this task only (hotfix, release, ...); empty = the project's (aix policy)
---
# TASK-0180 — Step 1c: the surface tree S, the Cursor and the parser of items, signatures and types

## Goal (one sentence)
The types of S (03 §4), the `Cursor` with its questions, `many` and `recover`, and the rules of the parser for a file, its items, signatures and types (04 stage 2), each a function `Cursor => Parsed node`.
## Plan
- [ ] `front/read/surface`: `SFile`, `SItem`, `SExpr`, `SKind`, `SType`, each node with its span
- [ ] `front/read/cursor`: `position`, `expect`, `recover`, `item start`, `type start`, `many`
- [ ] `parse file`, `item`, `signature item`, the type, import, export, module and agent items, and `type` (the second knot)
- [ ] Tests: each item kind, each type form, an error item and where it restarts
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
- [ ] FR-COMP-047 points 11 to 13 for the parser of items, signatures and types: n items with their signatures and types, at n = 10 000 and 20 000; the time of the larger less than 3 times the smaller plus 300 ms, its peak memory less than 2.5 times, in a script of `tests/runtime` the gate runs (as `run-lexer.sh` of TASK-0178); and the compiler built by itself takes no more time or memory than the installed one. The places where such a stage goes quadratic are measured, not assumed: a list grown at its end, a recovery that reads an item again from its start, a search of every token for each comment.
- [ ] Closed when: every item and type of the sources of the suites and of the compiler parses to S with no `Diag`.
- [ ] Every new or moved function has its test at its stage (values in, values out)
- [ ] The compiler built by itself builds itself to the same bytes (fixed point)
- [ ] The gate is green, apart from the faults open before the task (FINDINGS), each named
- [ ] No ratchet of 01 §9 went up; the lines of the ratchets lowered where a count fell
- [ ] Installed (bin/ridgunc), committed (+0.0.0.1), docs/compiler/*.md say what is true
- [ ] Nothing of docs/compiler/design edited
