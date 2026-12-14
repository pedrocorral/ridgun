---
id: TASK-0183
title: Step 1f: ridgunc dump --stage 2 and ridgunc lint over S
status: pending             # pending | going-on | blocked | completed
created: 2026-12-13
completed:
requirements: [FR-COMP-047, FR-COMP-041]
tests: []                   # TS-* to automate
security: []                # VUL-* to address
context_files: [docs/compiler/design/STONE.md, docs/compiler/design/01-rules.md, docs/compiler/design/08-migration.md]
scope: [src/main/ridgun/lib/driver/, src/main/ridgun/ridgunc/main.ridgun]
parent: TASK-0171
owner:                      # the seat that holds it (agent-001 ...), signed by aix task start
claimed:
claimed_by:                 # tool user@host behind the seat at that moment (stays after the seat is released)
policy:                     # a cycle for this task only (hotfix, release, ...); empty = the project's (aix policy)
---
# TASK-0183 — Step 1f: ridgunc dump --stage 2 and ridgunc lint over S

## Goal (one sentence)
`ridgunc dump --stage 2` prints S; `ridgunc lint` reads S for the checks of 01 §9 that are about what is written.
## Plan
- [x] The dump through `print` and a printer of the tree
- [ ] `ridgunc lint` over S; the checks of 01 §9 that read sources move onto it
## Progress log (append-only, newest last)
- 2026-12-13: created by splitting TASK-0171 (08 step 1) into tasks of a day.
- 2026-12-14: 1.1.68.42. Before the lint: the walk of S that 03 §9 asks and step 1c left out (FINDINGS E68): `kids`, `map kids`, `fold tree` in front/read/surface (ASSUMPTIONS A26), checks e37 to e40 and the `walk` measure of the parser group; `tests/runtime/reading-stage.sh` takes any number of measured modes.
- 2026-12-14: 1.1.68.43. `ridgunc dump --stage N FILE`: driver/dumps (a table of the stages that have a dump, one row: 2) and driver/report (diagnostics sorted by file and place, printed once); the dump of S with the place of each node and comment (ASSUMPTIONS A27); `tests/runtime/run-dump.sh` (TS-COMP-059) in the gate.
- 2026-12-14: 1.1.68.44. `ridgunc lint --root DIR FILES`: tools/lint (rules as rows; S1: the line of the folders and the cycles of modules by common/graph; S2: what acts on the world outside driver/), driver/lints (each file read to S with its place), the severity `Breaks` with the rule as its code; S holds an import path as its words; `sys os` and `sys arch` a family of rows of their own. `tests/runtime/run-lint.sh` (TS-COMP-060) in the gate in place of `run-imports.sh` and of the I/O ratchet. Found: three cycles of modules inside folders (FINDINGS E69, a count of 3), a lambda parameter taken for a function (E70). ASSUMPTIONS A28.
- 2026-12-14: 1.1.68.45. F5 in the lint (ASSUMPTIONS A29): S holds a number of a name as `SlotNumber`; seven names of the reader of step 1 renamed (FINDINGS E71 for the two the design names); `run-lint.sh` refuses any finding in the files 08 writes and holds the 183 F5 names of the old code as a count.
- 2026-12-14: 1.1.68.46. F6 in the lint (ASSUMPTIONS A30): one shape of a node for every rule (`shape of`), the functions of a file read once (`functions of`); `no place` of front/read/dump given as a lambda; the 26 holes of the old code held as a count.
- 2026-12-14: 1.1.68.47. F7, A3 and D8 in the lint (ASSUMPTIONS A31 to A33); `common/graph` builds its lists in front and reverses once; A3 286 and D8 53 of the old code held as counts.
- 2026-12-14: 1.1.68.48. The line of a diagnostic is one search of a map of the starts of the lines (`key map at most` in `common/map`): the walk of the lines made `ridgunc lint` grow as the square of its findings (FINDINGS B42), seen by the check of growth n, 2n, 3n. ASSUMPTIONS A32 corrected: an accumulator the call owns is made longer in place.
- 2026-12-14: 1.1.68.49. One rule of growth for the checks of speed and memory of tests/runtime (`growth.sh`, ASSUMPTIONS A35): n, 2n and 3n, the second step under 1.2 times the first, the instructions counted by valgrind; in the lexer, the reading stages, common, native, target refusals, loader world, dump and lint. Asked by the session that checks FR-COMP-047: the bound `3 times plus 300 ms` let a square pass.
- 2026-12-14: 1.1.68.50. FINDINGS E66 closed: the normalization looked up the names of each body in a table of its own, made from the entries whose words the body has; a name n modules declare gave n entries to each body that says it, the square in the phase "parse" (1 373 ms for 400 modules). One table of the program by canonical name; the compiler it builds is the same byte for byte. `run-module-names.sh` measures `ridgunc check` by the growth rule (it fails on 1.1.68.49 with steps of 1.73).
- 2026-12-14: 1.1.68.51. FINDINGS E72, E73 and E80 closed. E72: the selection of a profile was a list with a choice for every operation of the program, made for each unit: n `arch ::` functions cost n × n; it holds the operations the unit reaches. E73: the tiers of a module were lists walked for each name; they are sets, and the modules that declare each name a map made with the tables (`base mod ctx`). E80: the memory of the growth checks is the peak the compiler says of itself (`--timings`, `timing peak`), in the LLVM build, not the peak of a run whose one doubling list climbs by the stairs of the heap (ASSUMPTIONS A36). Found open and recorded: E75, E77, E78, E79. tests/runtime/run-parse-time.sh, run-build-time.sh, run-type-values.sh, run-infer.sh, run-cli.sh and run-lowering-size.sh measured with the compiler of the change.
- 2026-12-14: 1.1.68.52. FINDINGS E79 closed: each `(` walked its group to its `)` for a `=>`, so a call nested n deep cost n × n in the phase "parse"; the first item of a group, read as an expression, says when to ask (`paren or lambda`). 2 000 and 4 000 deep: 90 and 183 ms, against 363 and 1 192. run-parse-time case 21.
- 2026-12-14: 1.1.68.53. FINDINGS E75 closed: every LLVM module begins with its name (`llvm module name`), so `llc` no longer names an object after its file of IR; run-driver builds one program twice on each target and compares the bytes.
- 2026-12-14: 1.1.68.54. FINDINGS E78 closed: the lowering of a tail position gave each part of a `::` chain a new list of what comes after it; an `RAfter` shares the rest. 2 000, 4 000 and 8 000 parts: 144, 230 and 403 MB, against 155, 327 and 853.
- 2026-12-14: 1.1.68.55. F3 in the lint (ASSUMPTIONS A34): the files of level 1 a table; the one finding, `common/compose` importing `common.diag`, comes from the design itself (FINDINGS E76) and is held as a count. The A3 line falls to 284 (the lists of the tail position of 1.1.68.54). Every rule of 01 §9 that S can read is in the lint.
- 2026-12-14: 1.1.68.56. FINDINGS E74 closed: the strict rule of the dropped value read a second reading of the files without the module pass, where `Unit` was a name and two modules' functions of one name were one key; it reads the program's own functions after the pass (`strict own fns`), and the functions the pass reads are one rule (`pass scoped fns`). Two strict cases of modules, one of a name of several words; the 16 lines `put row` of the sha256 case say `-> ()`.
## Files changed (keep current)
-
## Verification performed (command → result, newest last)
-
## Exact next actions
1. Read the context files; then the first item of the plan.
## Decisions / open questions
- The design (docs/compiler/design) is the owner's: it is read and followed, never edited. Where it seems wrong, the case goes to FINDINGS.
## Definition of done checklist
- [ ] FR-COMP-047 points 11 to 13 for `ridgunc dump --stage 2` and `ridgunc lint`: the dump and the lint of n lines, at n = 10 000 and 20 000; the time of the larger less than 3 times the smaller plus 300 ms, its peak memory less than 2.5 times, in a script of `tests/runtime` the gate runs (as `run-lexer.sh` of TASK-0178); and the compiler built by itself takes no more time or memory than the installed one. The places where such a stage goes quadratic are measured, not assumed: a list grown at its end, a recovery that reads an item again from its start, a search of every token for each comment.
- [ ] Closed when: the dump of stage 2 and the lint read S only; the new stage is reached by no other path (08 principle 3).
- [ ] Every new or moved function has its test at its stage (values in, values out)
- [ ] The compiler built by itself builds itself to the same bytes (fixed point)
- [ ] The gate is green, apart from the faults open before the task (FINDINGS), each named
- [ ] No ratchet of 01 §9 went up; the lines of the ratchets lowered where a count fell
- [ ] Installed (bin/ridgunc), committed (+0.0.0.1), docs/compiler/*.md say what is true
- [ ] Nothing of docs/compiler/design edited
