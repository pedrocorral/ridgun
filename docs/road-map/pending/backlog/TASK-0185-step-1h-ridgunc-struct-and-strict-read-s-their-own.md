---
id: TASK-0185
title: Step 1h: ridgunc struct and --strict read S; their own grammars go
status: pending             # pending | going-on | blocked | completed
created: 2026-12-13
completed:
requirements: [FR-COMP-047, FR-COMP-041]
tests: [TS-COMP-008, TS-TOOL-005]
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
- [x] `ridgunc struct` on S
- [x] `--strict` on S
- [x] The old scanners deleted, each by grep
## Progress log (append-only, newest last)
- 2026-12-13: created by splitting TASK-0171 (08 step 1) into tasks of a day.
- 2026-12-14, 1.1.68.59: `--strict` checks the signatures of S (front/check/strict, every kind of signature, each fault at its word or type, the name as written); the header scanner of typecheck (thirteen functions) and `strict bare decl err` are gone. S read faults are said by the reader of the build alone (ASSUMPTIONS A39). The compiler broke two strict checks of its own (FINDINGS E83), repaired; run-strict.sh checks the compiler under `check --strict`.
- 2026-12-14, 1.1.68.59: `ridgunc struct` cuts its blocks from the items and comments of S (tools/structure); its line scanner, its kinds of lines and the names read by the old parser are gone. The calls come from front/meaning (`program calls`), given by the driver, since a tool imports common and front/read only (02); a signature meets its function by `key of written` (ASSUMPTIONS A40). Over 941 sources the output is the same but for three decided differences (FR-TOOL-005, 1.1.68.59). Found: E84 (a type declared twice is read silently; 08 step 2), E85 (`--part` printed `  U  `, missed lines; fixed).
## Files changed (keep current)
- src/main/ridgun/lib/front/check/strict.ridgun (new), front/check/typecheck.ridgun, common/ast.ridgun, front/read/surface.ridgun, tools/lint.ridgun
- src/main/ridgun/lib/tools/structure.ridgun, front/meaning/resolve.ridgun, common/names.ridgun, front/read/rtree/lexer.ridgun, front/read/rtree/parser.ridgun, ridgunc/main.ridgun
- src/test/ridgun/test strict.ridgun, test structure.ridgun (new); tests/runtime/run-strict.sh (new), run-struct.sh, run-ratchets.sh, gate.sh; tests/cases/strict/header_error_after_many_functions_is_reported.ridgun
- docs/compiler: strict.md (new), structure.md, typecheck.md, parse.md, lint.md, parser.md, names.md, lexer.md, ridgunc-main.md, INDEX.md, ASSUMPTIONS.md (A39, A40), FINDINGS.md (E83, E84, E85); FR-TOOL-005; TS-COMP-008
## Verification performed (command → result, newest last)
- `sh tests/runtime/run-strict.sh` → unit checks on both targets, the compiler passes its own `check --strict`, diagnostics grow by one step, instructions and peak linear.
- `sh tests/runtime/run-struct.sh` → every check, the unit checks of the blocks on both targets, blocks linear in instructions and peak.
- the struct of 1.1.68.58 and of 1.1.68.59 over the 941 sources of src/main/ridgun and tests/cases → 860 the same bytes, 9 without the blank lines before the tail, 33 syntax-error cases refused with their diagnostics, 38 `module ::` faults said at their place.
- `struct --part fuse`, `cpu`, `prr` on the compiler → the same as 1.1.68.58.
- fixed point from 1.1.68.58: c = d.
## Exact next actions
1. Close with `aix task done` when E50 and A6 no longer fail (the policy runs the gate).
## Decisions / open questions
- The design (docs/compiler/design) is the owner's: it is read and followed, never edited. Where it seems wrong, the case goes to FINDINGS.
- The measure of the first item of the checklist is the rule of tests/runtime/growth.sh (ASSUMPTIONS A35): at n, 2n and 3n, the second step under 1.2 times the first, in instructions and in peak; it replaced "3 times plus 300 ms" for every script in 1.1.68.49.
## Definition of done checklist
- [x] FR-COMP-047 points 11 to 13 for `ridgunc struct` and `--strict` over S: struct and strict of n lines, at n = 10 000 and 20 000; the time of the larger less than 3 times the smaller plus 300 ms, its peak memory less than 2.5 times, in a script of `tests/runtime` the gate runs (as `run-lexer.sh` of TASK-0178); and the compiler built by itself takes no more time or memory than the installed one. The places where such a stage goes quadratic are measured, not assumed: a list grown at its end, a recovery that reads an item again from its start, a search of every token for each comment.
- [x] Closed when: `ridgunc struct` and `--strict` read S; their scanners are absent (grep).
- [x] Every new or moved function has its test at its stage (values in, values out)
- [x] The compiler built by itself builds itself to the same bytes (fixed point)
- [ ] The gate is green, apart from the faults open before the task (FINDINGS), each named
- [ ] No ratchet of 01 §9 went up; the lines of the ratchets lowered where a count fell
- [ ] Installed (bin/ridgunc), committed (+0.0.0.1), docs/compiler/*.md say what is true
- [x] Nothing of docs/compiler/design edited
