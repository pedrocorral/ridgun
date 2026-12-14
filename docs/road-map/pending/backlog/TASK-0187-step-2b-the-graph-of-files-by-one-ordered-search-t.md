---
id: TASK-0187
title: Step 2b: the graph of files by one ordered search; the prelude is a file
status: pending             # pending | going-on | blocked | completed
created: 2026-12-14
completed:
requirements: [FR-COMP-024, FR-COMP-028, FR-COMP-029, FR-COMP-047]
tests: []                   # TS-* to automate
security: []                # VUL-* to address
context_files: [docs/compiler/design/STONE.md, docs/compiler/design/03-data.md, docs/compiler/design/04-front.md, docs/compiler/design/15-compose-front.md, docs/compiler/design/form/stage1to3.ridgun]
scope: [src/main/ridgun/lib/front/meaning/files.ridgun, src/main/ridgun/lib/common/graph.ridgun, src/main/ridgun/lib/driver/]
parent: TASK-0172
owner:                      # the seat that holds it (agent-001 ...), signed by aix task start
claimed:
claimed_by:                 # tool user@host behind the seat at that moment (stays after the seat is released)
policy:                     # a cycle for this task only (hotfix, release, ...); empty = the project's (aix policy)
---
# TASK-0187 — Step 2b: the graph of files by one ordered search; the prelude is a file

## Goal (one sentence)
Stage 3a: the graph of files from the entry by `closure from`, each import found by one ordered search (the project root, then the declared packages), the prelude the first node as a file of the compiler's library embedded as data; no I/O in the stage (the driver gives `read`).
## Plan
- [ ] `closure from` in common/graph (15 §3), with its tests; `reach` of stage 8 is the same part
- [ ] `imports of`: the files an item `Import` names, by the one ordered search of FR-COMP-028 and FR-COMP-029; a file not found is a `Diag` at the import with the places searched; no path guessed
- [ ] `load file`: read (given) → lex → layout → parse file; a bundle opened into its files and treated the same
- [ ] The prelude as a file of the library, embedded as data by the build; the prelude string of `modules.ridgun` is not read by this stage
- [ ] `files`: the line of 15 §5; the order of the graph is the order of first reach (`File` numbers)
- [ ] Tests of each leaf with a `read` made of a map (no file system), on both targets; growth linear in files and edges (growth.sh)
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
- [ ] Closed when: `files` gives the graph of every source of the suites and of the compiler, the same set the loader of today reads, or each difference decided.
- [ ] Every new or moved function has its test at its stage (values in, values out)
- [ ] The compiler built by itself builds itself to the same bytes (fixed point)
- [ ] No ratchet of 01 §9 went up; the lines of the ratchets lowered where a count fell
- [ ] Installed (bin/ridgunc), committed (+0.0.0.1), docs/compiler/*.md say what is true
- [ ] Nothing of docs/compiler/design edited
