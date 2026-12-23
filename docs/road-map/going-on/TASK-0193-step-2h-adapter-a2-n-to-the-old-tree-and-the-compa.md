---
id: TASK-0193
title: Step 2h: adapter A2 (N to the old tree) and the comparison run
status: going-on
created: 2026-12-14
completed:
requirements: [FR-COMP-047]
tests: []                   # TS-* to automate
security: []                # VUL-* to address
context_files: [docs/compiler/design/STONE.md, docs/compiler/design/03-data.md, docs/compiler/design/04-front.md, docs/compiler/design/08-migration.md]
scope: [src/main/ridgun/lib/driver/adapters/, tests/runtime/]
parent: TASK-0172
owner: agent-001
claimed: 2026-12-16T12:04:37Z
claimed_by: claude claude@solarfall
policy:                     # a cycle for this task only (hotfix, release, ...); empty = the project's (aix policy)
---
# TASK-0193 — Step 2h: adapter A2 (N to the old tree) and the comparison run

## Goal (one sentence)
Adapter A2 (08 step 2): `N → RProgram`, the one function that still knows the spellings the old checker and lowering expect, and the comparison run: the old stage, and the new stage plus the adapter, print the same.
## Plan
- [ ] `driver/adapters/a2`: N to the old tree, names spelled as the old checker and lowering read them; the reserved-names ratchet counts only this file
- [ ] The comparison run over every source of the suites and of the compiler: the print of the old tree from the old reader and from N plus A2; each difference classified (an error of the old reader, of the new, or a decided one in FINDINGS)
- [ ] A script of tests/runtime for the comparison, in the gate
## Progress log (append-only, newest last)
- 2026-12-14: created by splitting TASK-0172 (08 step 2) into tasks of a day.
- 2026-12-16 (1.1.68.106): adapter A2, first part (driver/adapters/a2): functions, cases and guards, locals named from their binders (N keeps the place of each local, `nfn_places`), calls by their rows, text, blocks, records, lambdas and matches of a value lifted, tuples taken apart, `||` lines, tensors made, read and written at indices, the library functions reached by symbol; the print of the old tree (driver/adapters/oldtree); golden checks (test compare). The comparison run over the sources is next.
- 2026-12-16 (1.1.68.107): A2 gives the names the old reader gave (a name two modules declare with its module before it, `prelude.` for a shadowed prelude function, a shared constructor after its type), the parts `expand type` adds (by the owners 3d found), the files in the order of the graph of imports, the lifted functions as the old lifter typed them, `True`/`False` as values, `()` and `-> ()`, a mask as `select` and a seq binding as `seq`; the spellings of reserved names and of `main` have one home in common/names (E154); stage 4 merges the clauses of a function written again (FR-COMP-005 point 3, FINDINGS E147). The comparison run is a group of the gate (tests/runtime/run-compare.sh with compare-trees.py), with run-reader.sh, which the gate had left out (E148). Gaps of stages 3 and 4 found by the run: E149 to E152 and E155 (the index selector `s(0 3)`); a decided difference: E153. Next: the counts of the first whole run become the bounds of run-compare.sh, then each difference that is A2's is closed.
- 2026-12-16 (1.1.68.108): two names of A2 renamed (E156, seen by the check of 1.1.68.106). The comparison run, first whole count with 1.1.68.107: of 913 sources 296 give one tree, 222 differ, 58 the old reader refuses, 337 stages 3 and 4 refuse; the bounds of run-compare.sh are 222 and 337. run-compare.sh also measures a chain of n modules. Stages 1 to 4 and A2 take 41 s over the compiler where the old reader takes 10.5 s (E157). Next: the differences that are A2's (applied types, a constructor with no values, `U8`, a type written without its parameters, tuples of alternatives), then the rename of ADR-0028 step 2 (E105).
- 2026-12-16 (1.1.68.109): A2 gives constructors with no value, union members, the option type, a type written without its parameters and packed elements as the old reader does; stage 4 spreads alternatives on a tuple written in place (FR-COMP-038 point 9, E158). Of the 222 sources that differed, 185 still do. Next: FR-COMP-038 point 12 (alternatives on the parameters as clauses), then the remaining groups.
- 2026-12-16 (1.1.68.110): FR-COMP-038 Alternatives 12 through the one rule: the half of it that reads the old tree moved from desugar.ridgun to alternatives.ridgun (`param clauses`), called by desugar and by A2. Of the 222 sources that differed, 159 still do. The refused path of stage 4 measured (E157): it grows as n and costs no more than an accepted reading; its growth cases are in run-compare.sh.
- 2026-12-23: the adapter, the old tree and the comparison run are gone (08 step 6 deletes `driver/adapters`): the old checker and lowering the adapter served were replaced, so nothing reads the old tree and there is no second reader to compare with. The items of the plan are not ticked, for they ask for files that must not exist. What the comparison was to prove is held by the golden tests of stages 1 to 4 and by the cases of `tests/cases`. The task closes with the gate of the end of the rewrite.
## Files changed (keep current)
- src/main/ridgun/lib/driver/adapters/a2.ridgun, oldtree.ridgun; src/test/ridgun/test compare.ridgun; front/meaning/core.ridgun (`nfn_places`); front/meaning/compose.ridgun (clause order, `arms merged`); tests/runtime/run-compare.sh, compare-trees.py; tests/gate.sh; docs/compiler/adapters.md
## Verification performed (command → result, newest last)
-
## Exact next actions
1. The gate at the end of the rewrite; then close.
## Decisions / open questions
- The design (docs/compiler/design) is the owner's: it is read and followed, never edited. Where it seems wrong, the case goes to FINDINGS.
- The measure of growth is the rule of tests/runtime/growth.sh (ASSUMPTIONS A35).
## Definition of done checklist
- [ ] Closed when: the comparison run is clean (08 step 2, closed when).
- [ ] Every new or moved function has its test at its stage (values in, values out)
- [ ] The compiler built by itself builds itself to the same bytes (fixed point)
- [ ] No ratchet of 01 §9 went up; the lines of the ratchets lowered where a count fell
- [ ] Installed (bin/ridgunc), committed (+0.0.0.1), docs/compiler/*.md say what is true
- [ ] Nothing of docs/compiler/design edited
