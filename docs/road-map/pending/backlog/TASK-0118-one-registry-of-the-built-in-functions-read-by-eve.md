---
id: TASK-0118
title: One registry of the built-in functions, read by every phase
status: pending             # pending | going-on | blocked | completed
created: 2026-12-08
completed:
after: [TASK-0116, TASK-0121]
requirements: [FR-COMP-012]
tests: []                   # TS-* to automate
security: []                # VUL-* to address
context_files: [docs/compiler/type-inference-inventory.md, docs/compiler/parser.md, docs/compiler/compiler.md, docs/compiler/typecheck.md]
scope: [src/main/ridgun/lib/front/read/parser.ridgun, src/main/ridgun/lib/front/check/typecheck.ridgun, src/main/ridgun/lib/middle/lower/compiler.ridgun]
owner:                      # the seat that holds it (agent-001 ...), signed by aix task start
claimed:
claimed_by:                 # tool user@host behind the seat at that moment (stays after the seat is released)
policy:                     # a cycle for this task only (hotfix, release, ...); empty = the project's (aix policy)
---
# TASK-0118 — One registry of the built-in functions, read by every phase

## Goal (one sentence)
What a built-in is (its name, arity, type, whether it is pure or heavy, how it is lowered) is written once, in one registry, and the parser, the type checker and the lowering read it instead of their own tables.

## Why
Counted on 1.1.23 (2026-12-08), the facts of the built-ins are in at least 12 tables of three files:
- parser: `is std builtin` (146 clauses), `std builtin arity` (125), `builtin arity entries`, `is compiler builtin ident`;
- compiler: `builtin call id` (130), `builtin zero arg id` (18), `is heavy call name` (26), `is tensor helper name` (13), `is agent call name` (11);
- typecheck: `builtin fn types` (137 types), `specialize hof return`, `numeric tensor helper name`, `word builtin bits`.
A new built-in is written in several of them, and they disagree already: parser.md records that `str_concat` and `chan_send` have an arity but are not std built-ins, and `sys_os` is one but has no arity. The same family: internal forms written as names (`:tensor-clone:`, `__record_update__`, `__field_put__`, `__mutable__`, `__alternatives__`) that each phase recognises by text.

## Plan
- [x] An ADR: what the registry holds, where it lives, how each phase reads it, and whether the internal forms become constructors of the AST; options and why not.
- [x] Measure: one row per built-in from every table, and the disagreements between them.
- [x] Move the tables one phase at a time, each step with its gate (parser 1.1.29; type checker and lowering 1.1.30; the backends are TASK-0122).

## Progress log (append-only, newest last)
- 2026-12-08: created; ADR-0029 point 9 leaves this out of the inference.
- 2026-12-09: ADR-0033 written (the registry, the last tier, internal forms by spelling, the words of the grammar, `_` in built-in names). Phase 1, the parser (ADR-0031 step 3, 1.1.29): src/main/ridgun/lib/common/builtins.ridgun holds the 153 functions with their arities, the built-in types and constructors and the words of the grammar; the parser's lists are gone (names-inventory 4.1-4.3, 2.5). Measured before: `is std builtin` 146 names (127 functions, 19 internal forms), `std builtin arity` 125, `builtin arity entries` 153; the arities agree where two lists hold a name. Next: the type checker (`builtin fn types`, `pure builtin names`), then the lowering (`builtin call id` and the flags).
- 2026-12-09: phases 2 and 3 (1.1.30): the type checker and the lowering read the registry (ADR-0033, Progress). Measured: `builtin fn types` 144 entries for 137 names (7 with several types; the 16 functions without one are typed by rules of the type checker); `builtin call id` 130 names, 127 of them built-ins, and `mailbox`, `channel`, `__rg_field_put`; `is heavy call name` 26 names, 13 of which no phase makes. A signature left without its clauses by the move built and failed when the compiler ran: FINDINGS A75, now refused. Left: the backends (TASK-0122, ADR-0032 rule 1).
## Files changed (keep current)
-
## Verification performed (command → result, newest last)
-
## Exact next actions
1. List every built-in name of every table above with what each table says of it.
## Decisions / open questions
- 2026-12-08: the backends read this registry too (ADR-0032 rule 1, docs/compiler/backend-inventory.md rows 1-3: number, name, arity, owner, symbol), so TASK-0122 comes after this task.
- 2026-12-08: this task is step 3 of ADR-0031 (the built-ins are one table, the last tier of every scope). It removes docs/compiler/names-inventory.md rows 4.1 (three lists of built-ins that differ: `is std builtin`, `std builtin arity`, `builtin arity entries`), 4.2, 4.3 and 2.5, and in the type checker the built-in types now kept by name (type-inference-inventory, `builtin fn types`). It comes after step 2 of TASK-0121, which builds the per-module table it becomes the last tier of.
- TASK-0116 (inference) reads `builtin fn types` until this is done; the types of the registry should be the ones the inference needs (signatures with variables and constrained unknowns).
## Definition of done checklist
- [ ] requirements referenced are `implemented`  - [ ] tests automated & green
- [ ] security entries updated  - [ ] docs INDEX updated  - [ ] coverage matrix regenerated
