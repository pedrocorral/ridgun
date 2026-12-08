---
id: TASK-0119
title: Modules are read as a graph of files, not pasted into one text
status: pending             # pending | going-on | blocked | completed
created: 2026-12-08
completed:
after: [TASK-0117]
requirements: [FR-COMP-012, FR-COMP-032]  # FR-*/NFR-* this task delivers or touches
tests: [TS-COMP-012, TS-COMP-032]  # TS-* to automate
security: []                # VUL-* to address
context_files: [docs/compiler/parser.md, docs/compiler/FINDINGS.md, docs/requirements/decisions/ADR-0027-the-files-of-the-compiler-become-ordinary-modules.md, tests/runtime/run-modules.sh]
scope: [src/main/ridgun/lib/parser.ridgun]
owner:                      # the seat that holds it (agent-001 ...), signed by aix task start
claimed:
claimed_by:                 # tool user@host behind the seat at that moment (stays after the seat is released)
policy:                     # a cycle for this task only (hotfix, release, ...); empty = the project's (aix policy)
---
# TASK-0119 — Modules are read as a graph of files, not pasted into one text

## Goal (one sentence)
Each file of a program is read once, its imports are the edges of a graph of modules, and each module is parsed with its own scope, so that whether a module is read, and what it sees, does not depend on the order of the imports.

## Why
An import pastes the text of the module into one text with marker lines (`@__rg_mod_enter__`, `@__rg_mod_exit__`, `@__rg_mod_import__`, `@__rg_mod_alias__`, `@__rg_file__`, `@__rg_user_src__`) and a list of specs already seen. FINDINGS A53 came from it (fixed in 1.1.23 by ending the fixed list), and A54 is still open: a spec is marked as seen before it is known whether it was found, so a module may never be read, depending on the order of the imports, and the places tried depend on the folder of the importing file.

## Plan
- [ ] An ADR: the graph (nodes, edges, where a spec is looked for, cycles, which are allowed by ADR-0026), how the parser gets one module at a time, what happens to the markers and to library bundles; options and why not.
- [ ] Cases first: A54 in both orders, A60 (RG-126: a name reached only through a transitive import replaces one of the program's own files; the clash reported in a file that imports both although one is direct), cycles, a module imported from two folders, a bundle beside a source module.
- [ ] Implement, with the time and memory of the build of the compiler measured against the version before.

## Progress log (append-only, newest last)
- 2026-12-08: created; found while ADR-0027 was done (A53, A54).
- 2026-12-08: RG-126 (FINDINGS A60) added: the same flat space of names makes a transitive module's name replace the app's own; Solstice addons depend on it.
- 2026-12-08: A60 diagnosed: a module is known by the last part of its path (`mod name of spec`), and `module :: X` in a file entered as S makes S and X one module (`add mod rename`); two files `app/router` and `forum/router` become one module. The graph of this task must key a module by its file or its declared name.
## Files changed (keep current)
-
## Verification performed (command → result, newest last)
-
## Exact next actions
1. Read the functions of parser.md that handle the markers and the seen list, and write the ADR.
## Decisions / open questions
- TASK-0117 (ADR-0028, imports with spaces) touches the same code; the one that starts second builds on the other.
## Definition of done checklist
- [ ] requirements referenced are `implemented`  - [ ] tests automated & green
- [ ] security entries updated  - [ ] docs INDEX updated  - [ ] coverage matrix regenerated
