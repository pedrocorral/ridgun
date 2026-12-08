---
id: TASK-0116
title: Types are inferred by unification in the module infer (ADR-0029)
status: pending             # pending | going-on | blocked | completed
created: 2026-12-08
completed:
requirements: [FR-COMP-038, FR-COMP-030]  # FR-*/NFR-* this task delivers or touches
tests: [TS-COMP-038]        # TS-* to automate
security: []                # VUL-* to address
context_files: [docs/requirements/decisions/ADR-0029-types-are-inferred-by-unification.md, docs/compiler/type-inference-inventory.md, docs/compiler/typecheck.md, src/main/ridgun/lib/typecheck.ridgun, src/main/ridgun/lib/ast.ridgun]
scope: [src/main/ridgun/lib/infer/, src/main/ridgun/lib/typecheck.ridgun, src/main/ridgun/lib/ast.ridgun, tests/cases/type-inference/]
owner:                      # the seat that holds it (agent-001 ...), signed by aix task start
claimed:
claimed_by:                 # tool user@host behind the seat at that moment (stays after the seat is released)
policy:                     # a cycle for this task only (hotfix, release, ...); empty = the project's (aix policy)
---
# TASK-0116 — Types are inferred by unification in the module infer (ADR-0029)

## Goal (one sentence)
The type checker finds every type that is not written by unification in the module `infer`, and every special case of `docs/compiler/type-inference-inventory.md` is gone, with the suite unchanged except for the faults the steps name.

## Why
The checker applies a rule of the place where a type is not known (an `Int` by default, the first type known among branches, results written by name, three markers for lifted alternatives). The rules meet: RG-125 (FINDINGS A58) broke in 1.1.21 because of the rule added for RG-123. ADR-0029 replaces them by one mechanism.

## Plan
- [ ] Cases first, in `tests/cases/type-inference/`, at the three levels of ADR-0029 ("How it is checked"), each with its expected output or error; RG-123 and RG-125 among them.
- [ ] Step 1: the module `infer` (`TyMeta`, `TyCon`, `unify` with the occurs check, instantiation of signatures, constrained unknowns, the one default) with its own unit cases; not used by the checker yet.
- [ ] Step 2: lifted lambdas and alternatives inferred with the function that holds them; section 4 of the inventory goes; A58 fixed.
- [ ] Step 3: calls and arithmetic; `specialize hof return`, the defaults to `Int`, `first known type` go.
- [ ] Step 4: named types become `TyCon` (`RType` in `ast`); the texts `adt:` and `Maybe `, the comparisons by name of `Agent`, `SinkAgent`, `Channel` go.
- [ ] Step 5: `types compatible` goes; facts leave the list of errors.
- [ ] After each step: gate, build time and memory against the version before (stop over 10 %), the inventory row marked gone with its version, typecheck.md rows.

## Progress log (append-only, newest last)
- 2026-12-08: created after ADR-0029 and the inventory.
## Files changed (keep current)
-
## Verification performed (command → result, newest last)
-
## Exact next actions
1. Write the cases of the three levels in `tests/cases/type-inference/` and see which fail on 1.1.23.
## Decisions / open questions
- TASK-0082 (the lowering reads the checked types) depends on the types this task gives.
- The registry of built-ins is TASK-0118; until then the inference reads `builtin fn types`.
## Definition of done checklist
- [ ] requirements referenced are `implemented`  - [ ] tests automated & green
- [ ] security entries updated  - [ ] docs INDEX updated  - [ ] coverage matrix regenerated
