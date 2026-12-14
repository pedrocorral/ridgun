---
id: TASK-0189
title: Step 2d: the tries of templates and the scope of each file by its tiers
status: pending             # pending | going-on | blocked | completed
created: 2026-12-14
completed:
requirements: [FR-COMP-012, FR-COMP-032, FR-COMP-047]
tests: [TS-COMP-064]        # TS-* to automate
security: []                # VUL-* to address
context_files: [docs/compiler/design/STONE.md, docs/compiler/design/03-data.md, docs/compiler/design/04-front.md, docs/compiler/design/10-compose-names.md, docs/compiler/design/15-compose-front.md]
scope: [src/main/ridgun/lib/front/meaning/template.ridgun, src/main/ridgun/lib/front/meaning/scope.ridgun]
parent: TASK-0172
owner:                      # the seat that holds it (agent-001 ...), signed by aix task start
claimed:
claimed_by:                 # tool user@host behind the seat at that moment (stays after the seat is released)
policy:                     # a cycle for this task only (hotfix, release, ...); empty = the project's (aix policy)
---
# TASK-0189 — Step 2d: the tries of templates and the scope of each file by its tiers

## Goal (one sentence)
Stage 3c: the trie of templates (`Word w` and `Hole` edges, each symbol also under its subject form) and the scope of each file as its tiers in the order of ADR-0031 rule 1, an alias a separate map to a trie (ADR-0028); the names of modules are numbers.
## Plan
- [x] `front/meaning/template`: `Trie` with `add` and `readings` (10 §3); the subject form an entry, not a case; the kind `Rest` of a hole comes with the registry row that says it (A58, 2f)
- [x] `front/meaning/scope`: `own tier`, `direct tier`, `exported tier` (the closure of `export` by `closure from`), `builtin tier`; `trie for`, `declarations of`
- [x] `import … as m` is a map `m → Trie`
- [x] The time of the names of modules grows with their number, not its square (FINDINGS E57): on the path of S (run-scope.sh); the build reads it from 2i
- [x] Tests: the tiers of ADR-0031 rule 1 on hand-made tables; `readings` on hand-made tries; growth in modules and templates
## Progress log (append-only, newest last)
- 2026-12-14: created by splitting TASK-0172 (08 step 2) into tasks of a day.
- 2026-12-14, 1.1.68.67: front/meaning/template (one trie of the templates of the program, each also by its subject form; `readings`, A55, A59) and front/meaning/scope (the tiers of each section, A56; the words of its modules and aliases, A61; `declarations of`, A57; the modules of imports and exports, A60); stage 3b keeps the sections and the section of each row; `export` is read as the path of an import (parser); `ridgunc dump --stage 3c` (front/meaning/scopedump). Tests: test scope (16 checks) on both targets; the scopes of the 993 sources with no diagnostic but the cases that must not build and the two decided demos; growth in modules (run-scope.sh); run-dump AC-15; test parser e9, e50. `Rest` waits for the registry (A58, 2f). E57: the scopes grow as the modules on the path of S (run-scope.sh); the build reads the old index until 2i, so E57 closes by TASK-0194.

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
- [ ] Closed when: every file of the suites and of the compiler has its scope, and E57 is closed.
- [ ] Every new or moved function has its test at its stage (values in, values out)
- [ ] The compiler built by itself builds itself to the same bytes (fixed point)
- [ ] No ratchet of 01 §9 went up; the lines of the ratchets lowered where a count fell
- [ ] Installed (bin/ridgunc), committed (+0.0.0.1), docs/compiler/*.md say what is true
- [ ] Nothing of docs/compiler/design edited
