---
id: TASK-0119
title: Modules are read as a graph of files, not pasted into one text
status: going-on
created: 2026-12-08
completed:
after: []
requirements: [FR-COMP-012, FR-COMP-032]  # FR-*/NFR-* this task delivers or touches
tests: [TS-COMP-012, TS-COMP-032]  # TS-* to automate
security: []                # VUL-* to address
context_files: [docs/compiler/parser.md, docs/compiler/FINDINGS.md, docs/requirements/decisions/ADR-0027-the-files-of-the-compiler-become-ordinary-modules.md, tests/runtime/run-modules.sh]
scope: [src/main/ridgun/lib/front/read/parser.ridgun]
owner: agent-001
claimed: 2026-12-08T12:21:58Z
claimed_by: claude claude@solarfall
policy:                     # a cycle for this task only (hotfix, release, ...); empty = the project's (aix policy)
---
# TASK-0119 — Modules are read as a graph of files, not pasted into one text

## Goal (one sentence)
Each file of a program is read once, its imports are the edges of a graph of modules, and each module is parsed with its own scope, so that whether a module is read, and what it sees, does not depend on the order of the imports.

## Why
An import pastes the text of the module into one text with marker lines (`@__rg_mod_enter__`, `@__rg_mod_exit__`, `@__rg_mod_import__`, `@__rg_mod_alias__`, `@__rg_file__`, `@__rg_user_src__`) and a list of specs already seen. FINDINGS A53 came from it (fixed in 1.1.23 by ending the fixed list), and A54 is still open: a spec is marked as seen before it is known whether it was found, so a module may never be read, depending on the order of the imports, and the places tried depend on the folder of the importing file.

## Plan
- [x] An ADR: ADR-0030 (a module is known by its file); the graph of separately parsed modules is not needed for A54 and A60 and is left for its own decision
- [x] Cases first: A54 in both orders, A60 (RG-126: a name reached only through a transitive import replaces one of the program's own files; the clash reported in a file that imports both although one is direct), cycles, a module imported from two folders, a bundle beside a source module.
- [x] Implement (1.1.25): ADR-0030 built; gate passed; A54 and A60 fixed. The graph of separately parsed modules is left for its own decision.

## Progress log (append-only, newest last)
- 2026-12-08: created; found while ADR-0027 was done (A53, A54).
- 2026-12-08: RG-126 (FINDINGS A60) added: the same flat space of names makes a transitive module's name replace the app's own; Solstice addons depend on it.
- 2026-12-08: A60 diagnosed: a module is known by the last part of its path (`mod name of spec`), and `module :: X` in a file entered as S makes S and X one module (`add mod rename`); two files `app/router` and `forum/router` become one module. The graph of this task must key a module by its file or its declared name.
- 2026-12-08: moved ahead of TASK-0117 and of step 3 of TASK-0116 by the user (Solstice addons become modules with plain names; A60 binds an app name to an addon's).
- 2026-12-08: ADR-0030 written and accepted; 5 cases in run-modules.sh (2 pass on 1.1.24); built (1.1.25 candidate): all 39 module cases pass.
- 2026-12-08: 1.1.25 installed and committed (6404f58); note for the Solstice team appended to /tmp/ridgun-compiler/rg-126-transitive-module-replaces-app-name.md.
- 2026-12-11: the user chose "grafo primero" and the Scala rule for imports (A102). ADR-0036 written and accepted; steps 1 and 2 in code on branch rg140 (1.1.40): `load program` (graph of files, read once by path), `Scope module file lib`, imports per file, `module ::` names all words, bundles `-- RIDGUNLIB2` written and `-- RIDGUNLIB1` read, lexer `tokenize file`, no marker lines. Also A121 (module name of one word), A122 (an import found nowhere dropped), A123 (`RGC1` line skipped).
- 2026-12-11: 1.1.40 installed and committed (1054e33); its gate failed on 9 cases of one file with several modules (A127) and on its own check of groups (A128). Someone pointed out that ADR-0036 contradicted ADR-0028 rule 1; ADR-0036 was then read against every earlier ADR and FR (15 findings, each checked against 1.1.39 and 1.1.40). The user decided that a `module ::` line of several words declares a submodule (ADR-0028 rule 7) and refused a first fix of A132 as a patch ("corrige la regla, no la parchees"). 1.1.41 (b98c847): sections, submodules, ADR-0030 point 2, `export` of a spec, a module of the project before any package whatever the order (FR-COMP-028 point 4), a cache key without paths; fixed point k147 = k148 = k149; gate run once after the commit.
## Files changed (keep current)
-
## Verification performed (command → result, newest last)
-
## Exact next actions
1. Read the gate of 1.1.41 (G/gate141); fix what it shows.
2. TASK-0121 (names read once): the ADR-0037 draft is `proposed`; its 12 findings against the earlier decisions (FR-COMP-007:34, FR-VM-002:29, ADR-0004:32, ADR-0035 places, ADR-0031:143, ADR-0033 forms, types and constructors) must be settled in it before code; A131 belongs to it.
3. Calls with module words to a submodule (`pub internals f x`) belong to TASK-0117 (ADR-0028 step 3).
## Decisions / open questions
- TASK-0117 (ADR-0028, imports with spaces) touches the same code; the one that starts second builds on the other.
## Definition of done checklist
- [ ] requirements referenced are `implemented`  - [ ] tests automated & green
- [ ] security entries updated  - [ ] docs INDEX updated  - [ ] coverage matrix regenerated
