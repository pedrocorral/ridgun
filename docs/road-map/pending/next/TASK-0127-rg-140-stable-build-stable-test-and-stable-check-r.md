---
id: TASK-0127
title: RG-140: `stable build`, `stable test` and `stable check` read the same file for `import str`
status: pending             # pending | going-on | blocked | completed
created: 2026-12-12
completed:
requirements: [FR-COMP-012]
tests: []                   # TS-* to automate
security: []                # VUL-* to address
context_files: [docs/compiler/FINDINGS.md, src/main/ridgun/lib/front/read/parser.ridgun, src/main/ridgun/stable/main.ridgun, /home/boogie/ridgun/solstice/docs/ridgun-compiler/register.md, /tmp/ridgun-compiler/rg-140-sibling-str-in-library-build.md, docs/requirements/decisions/ADR-0030-a-module-is-known-by-its-file.md]
scope: []                   # paths/globs this task will change (aix task start warns when two going-on tasks overlap)
owner:                      # the seat that holds it (agent-001 ...), signed by aix task start
claimed:
claimed_by:                 # tool user@host behind the seat at that moment (stays after the seat is released)
policy:                     # a cycle for this task only (hotfix, release, ...); empty = the project's (aix policy)
---
# TASK-0000 — Title

## Goal (one sentence)
An import is resolved by one rule (ADR-0030 point 6: beside the importer, then the project, then a package) in every command, and a sibling that hides a library is said with both files named.
## Plan
- [x] Repro: library `al` of the report, `stable build` against `stable check`/`stable test`
- [x] Find the two resolutions (compiler loader vs stable) and keep one
- [x] Warning or error naming both files when a sibling hides a package
- [x] Cases for build and check giving the same result
- [x] Docs, fixed point, install ridgunc and stable, commit; Solstice register row
## Progress log (append-only, newest last)
- 2026-12-12: created from the list of open faults (session of 1.1.67).
- 2026-12-12: done in 1.1.68 (commit c1352a2, FINDINGS A180 A181); closed after the gate.
## Files changed (keep current)
-
## Verification performed (command → result, newest last)
- five cases in tests/runtime/run-modules.sh fail on 1.1.67 and pass on 1.1.68 (run one by one); fixed point ks21b == ks21c.
## Exact next actions
1.
## Decisions / open questions
## Definition of done checklist
- [x] requirements referenced are `implemented`  - [x] tests automated & green
- [x] security entries updated  - [x] docs INDEX updated  - [x] coverage matrix regenerated
