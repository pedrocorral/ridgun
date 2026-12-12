---
id: TASK-0126
title: RG-139: importing a library bundle gives the module the bundle is named after, whatever file it stores first
status: pending             # pending | going-on | blocked | completed
created: 2026-12-12
completed:
requirements: [FR-COMP-012, FR-COMP-032]
tests: []                   # TS-* to automate
security: []                # VUL-* to address
context_files: [docs/compiler/FINDINGS.md, src/main/ridgun/lib/front/read/parser.ridgun, src/main/ridgun/lib/middle/lower/compiler.ridgun, /home/boogie/ridgun/solstice/docs/ridgun-compiler/register.md, /tmp/ridgun-compiler/rg-139-bundle-import-first-file-module.md, docs/requirements/decisions/ADR-0036-a-program-is-a-graph-of-files.md, docs/requirements/decisions/ADR-0030-a-module-is-known-by-its-file.md]
scope: []                   # paths/globs this task will change (aix task start warns when two going-on tasks overlap)
owner:                      # the seat that holds it (agent-001 ...), signed by aix task start
claimed:
claimed_by:                 # tool user@host behind the seat at that moment (stays after the seat is released)
policy:                     # a cycle for this task only (hotfix, release, ...); empty = the project's (aix policy)
---
# TASK-0000 — Title

## Goal (one sentence)
An app that writes `import kit` sees module `kit` and its exports even when the bundle stores `text_internals` first, and the bundle writes each path without `..` (ADR-0030 point 6).
## Plan
- [x] Repro in scratchpad rg139 (done: text_internals stored first, paths with `..`)
- [x] Find where the importer takes the module of the first held file (`load held files`, `DefaultNamed`) and make the import read the module of the bundle's own file
- [x] Write paths normalised (`normal path`) in `v2 section`
- [x] Cases: library of three files imported by an app; path without `..`
- [x] Docs: FINDINGS row, ADR-0036; fixed point, install, commit; Solstice register row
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
