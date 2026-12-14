---
id: TASK-0187
title: Step 2b: the graph of files by one ordered search; the prelude is a file
status: pending             # pending | going-on | blocked | completed
created: 2026-12-14
completed:
requirements: [FR-COMP-024, FR-COMP-028, FR-COMP-029, FR-COMP-047]
tests: [TS-COMP-062]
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
- [x] `closure from` in common/graph (15 §3): the key of a node, its value made once from its number, the neighbours read from the value (ASSUMPTIONS A43); `reach` of stage 8 is the same part
- [x] `imports of`: the files an item `Import` names, by the one ordered search of FR-COMP-028 and FR-COMP-029; a file not found is a `Diag` at the import with the places searched; no path guessed
- [x] `load found`: the text (given) → S (`surface of`)
- [x] A bundle opened into its files and treated the same: its readers moved to front/meaning/files (`bundle of`, `Held`), the one reader of a bundle (ASSUMPTIONS A44)
- [x] The prelude the first node, its text given by the driver (the string of today is the data the build embeds; A43)
- [x] `files`: the order of the graph is the order of first reach (`File` numbers)
- [x] Tests with a world made of a map (no file system), on both targets; growth linear in files (growth.sh)
## Progress log (append-only, newest last)
- 2026-12-14: created by splitting TASK-0172 (08 step 2) into tasks of a day.
- 2026-12-14, 1.1.68.61: the search of an import moved from modules.ridgun to front/meaning/files (one home: the loader of the build and the graph ask it); `closure from`; `files`, the graph of stage 3a. Found: E86 (S did not read `import a/b`, fixed), E87 (the reader in use reads a lambda parameter as a function of a module reached through another import; repaired by 2i). Decided: A43.
- 2026-12-14, 1.1.68.62: the readers of a bundle moved to front/meaning/files; the graph opens a bundle into its files (A44); `Imported` names a path and `Loaded` the files it leads to. Found by comparing the graph with the loader on 984 sources: E88 (an import the project does not have was looked for in the packages at once), fixed; A45. The text helpers `line end at` and `blank trimmed` have one home, common/names. A review said that an empty file was no file (E90): the world, `build.ridgun`, the search and its messages say none by their types (A46).
## Files changed (keep current)
- src/main/ridgun/lib/front/meaning/files.ridgun (new: the search and the readers of a bundle moved from modules.ridgun, and stage 3a), modules.ridgun, common/graph.ridgun, front/read/parser.ridgun (`slashed path`), driver/pipeline.ridgun and ridgunc/main.ridgun (import files), tools/structure.ridgun (a local renamed, E87)
- src/test/ridgun/test files.ridgun (new), test parser.ridgun (e43), test loader world.ridgun (import files); tests/runtime/run-files.sh (new), tests/gate.sh
- docs/compiler/files.md (new), parser.md, parse.md, graph.md, INDEX.md, FINDINGS.md (E86, E87), ASSUMPTIONS.md (A43); TS-COMP-062
## Verification performed (command → result, newest last)
- `sh tests/runtime/run-files.sh` → the unit checks on both targets; chains of files read once; instructions and peak linear.
- a copy of test files with two expectations changed → both fail with their texts.
- 1.1.68.62: test files with the four bundle checks; a copy with the four changed → four fail.
## Exact next actions
1. Read the context files; then the first item of the plan.
## Decisions / open questions
- The design (docs/compiler/design) is the owner's: it is read and followed, never edited. Where it seems wrong, the case goes to FINDINGS.
- The measure of growth is the rule of tests/runtime/growth.sh (ASSUMPTIONS A35).
## Definition of done checklist
- [x] Closed when: `files` gives the graph of every source of the suites and of the compiler, the same set the loader of today reads, or each difference decided (984 sources, the same set: run-files.sh)
- [x] Every new or moved function has its test at its stage (values in, values out)
- [x] The compiler built by itself builds itself to the same bytes (fixed point)
- [x] No ratchet of 01 §9 went up; the lines of the ratchets lowered where a count fell
- [x] Installed (bin/ridgunc), committed (+0.0.0.1), docs/compiler/*.md say what is true
- [x] Nothing of docs/compiler/design edited
