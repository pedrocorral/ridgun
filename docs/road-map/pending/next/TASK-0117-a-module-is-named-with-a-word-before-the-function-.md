---
id: TASK-0117
title: A module is named with a word before the function or the operator (ADR-0028)
status: pending             # pending | going-on | blocked | completed
created: 2026-12-08
completed:
after: [TASK-0116]
requirements: [FR-COMP-012]  # FR-*/NFR-* this task delivers or touches
tests: [TS-COMP-012]        # TS-* to automate
security: []                # VUL-* to address
context_files: [docs/requirements/decisions/ADR-0028-a-module-is-named-with-a-word-before-the-function-or-the-operator.md, docs/requirements/functional/compiler/FR-COMP-012-module-namespaces-and-qualified-types.md, docs/compiler/parser.md, tests/runtime/run-modules.sh]
scope: [src/main/ridgun/lib/, src/main/ridgun/ridgunc/main.ridgun, tests/runtime/run-modules.sh]
owner:                      # the seat that holds it (agent-001 ...), signed by aix task start
claimed:
claimed_by:                 # tool user@host behind the seat at that moment (stays after the seat is released)
policy:                     # a cycle for this task only (hotfix, release, ...); empty = the project's (aix policy)
---
# TASK-0117 — A module is named with a word before the function or the operator (ADR-0028)

## Goal (one sentence)
`geo area 3 4`, `geo clamp 42 between 0 and 10`, `m4 a op b` and `import fuse lower` work by the nine rules of ADR-0028, the compiler uses them for its own calls and imports, and no name of the compiler starts with the name of a module.

## Why
The dot joins a module to the first word only, so an operator of several parts of another module cannot be called (FINDINGS A57). A module word in front is one more word of a name, as Ridgun names already are. It is clear only if no function, operator or variable starts with or is the name of a visible module; 531 functions of the compiler do today.

## Plan
- [ ] Step 1: a trial compiler with rules 2 and 3 as errors lists the names to rename, from its own name resolution.
- [ ] Step 2: rename, one module or a few at a time (`fuse programs` → `programs` in `fuse`, `fuse.programs` from outside), each with its gate.
- [ ] Step 3: the parser and the checker read rules 1 to 8; A57 fixed; build time and memory against the version before (stop over 10 %).
- [ ] Step 4: the compiler uses the space form for its calls and imports.
- [ ] Step 5: FR-COMP-012 takes the rules as acceptance criteria; TS-COMP-012 and run-modules.sh a case for each rule and each error.

## Progress log (append-only, newest last)
- 2026-12-08: created after ADR-0028.
## Files changed (keep current)
-
## Verification performed (command → result, newest last)
-
## Exact next actions
1. Build the trial compiler of step 1 in the cache and keep its list.
## Decisions / open questions
- The dot form stays until a later decision (rule 9). Types and constructors keep the dot.
- TASK-0119 (modules read as a graph) would change where imports are resolved; if it starts first, rule 8 is written there.
## Definition of done checklist
- [ ] requirements referenced are `implemented`  - [ ] tests automated & green
- [ ] security entries updated  - [ ] docs INDEX updated  - [ ] coverage matrix regenerated
