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
- [ ] Step 2: rename, one module or a few at a time (`fuse programs` → `programs` in `fuse`, `fuse programs` from outside, as the callers write it today), each with its gate. Where the prefix is the module's name, the callers outside do not change. `run-fuse-module.sh` checks the module, not the prefix: every file of `fuse` is in `lib/fuse/` and no other file says `module :: fuse`.
- [ ] Step 3: the parser and the checker read rules 1 to 8; A57 fixed; build time and memory against the version before (stop over 10 %).
- [ ] Step 4: the compiler uses the space form for its calls and imports.
- [ ] Step 5: FR-COMP-012 takes the rules as acceptance criteria; TS-COMP-012 and run-modules.sh a case for each rule and each error.

## Progress log (append-only, newest last)
- 2026-12-08: created after ADR-0028.
- 2026-12-11: measured again on branch rg140 (`src/main/ridgun`): names that start with their module's name or with a word that stands for it, by module: `fuse` 279 of 298, `x86_64` (`x86`) 169 of 184, `formatter` (`fmt`) 158 of 159, `llvm` 113 of 218, `structure` (`struct`) 89 of 89, `arm64` 81 of 84, `wasm32` (`wasm`) 54 of 83, `infer/walk.ridgun` (`walk`) 49, `wasm` 27 of 28, `pe64` (`win`) 20 of 43, `rtentries` (`rt`) 16 of 16, `target` 8 of 10, `typecheck` 4, `infer` 2, `timing` 2, `macho64` 1. Short names two back ends would share once their prefix goes: `builtin call` (x86_64, llvm, wasm), `index call` (x86_64, llvm, arm64), `hadamard call` and `rt pal dispatch` (x86_64, arm64), `rt ext` (x86_64, pe64), `prologue` (arm64, wasm), `encode fns` and `encode instrs` (arm64, pe64); none clashes inside its own module. With the module word (rule 4), a caller that sees two of them writes `x86_64 index call`, `arm64 index call`. TASK-0124 to TASK-0128, written the same day for these renames, were removed: they repeated steps 1 and 2 of this task.
- 2026-12-11: TASK-0124 (option C) takes steps 1 and 2 and the reading of rule 4 of step 3: the module word before a name, rule 2 as an error, and the renames.
## Files changed (keep current)
-
## Verification performed (command → result, newest last)
-
## Exact next actions
1. Build the trial compiler of step 1 in the cache and keep its list.
## Decisions / open questions
- A prefix that is not the module's name but stands for it (`fmt` of `formatter`, `struct` of `structure`, `x86` of `x86_64`, `rt` of `rtentries`, `win` of `pe64`, `wasm` of `wasm32`, `walk` of the file `infer/walk.ridgun`) is outside rule 2. Dropping it inside the module means the callers outside write the module word (`formatter align`, not `fmt align`), unless the module takes the shorter name. Not decided (2026-12-11).
- The dot form stays until a later decision (rule 9). Types and constructors keep the dot.
- TASK-0119 (modules read as a graph) would change where imports are resolved; if it starts first, rule 8 is written there.
## Definition of done checklist
- [ ] requirements referenced are `implemented`  - [ ] tests automated & green
- [ ] security entries updated  - [ ] docs INDEX updated  - [ ] coverage matrix regenerated
