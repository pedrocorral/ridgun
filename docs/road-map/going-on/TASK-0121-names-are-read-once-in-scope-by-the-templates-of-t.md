---
id: TASK-0121
title: Names are read once, in scope, by the templates of the declarations (ADR-0031)
status: going-on
created: 2026-12-08
completed:
requirements: [FR-COMP-005, FR-COMP-012]
tests: [TS-COMP-005]
security: []                # VUL-* to address
context_files: [docs/requirements/decisions/ADR-0031-one-reading-of-names.md, docs/compiler/names-inventory.md, docs/compiler/FINDINGS.md]
scope: [src/main/ridgun/lib/front/read/parser.ridgun, tests/cases/names, tests/runtime/run-modules.sh]
owner: agent-001
claimed: 2026-12-08T13:53:17Z
claimed_by: claude claude@solarfall
policy:                     # a cycle for this task only (hotfix, release, ...); empty = the project's (aix policy)
# TASK-0121 — Names are read once, in scope, by the templates of the declarations (ADR-0031)

## Goal (one sentence)
The words of a body become names once, in the scope of their module, by the declared templates (each word in its place), and the 32 special cases of docs/compiler/names-inventory.md go.

## Plan
- [x] Inventory (docs/compiler/names-inventory.md), ADR-0031, spec.md, FR-COMP-005 point 5, FR-COMP-012 point 3.
- [x] Cases first: tests/cases/names/ an_operator_called_with_a_word_out_of_place_does_not_build, a_name_of_several_words_called_with_its_words_apart_does_not_build, a_parameter_is_never_a_later_word_of_a_name (fail on 1.1.25), a_parameter_may_be_the_first_word_of_a_name, operator_words_in_their_places_call_it (pass on 1.1.25, neighbours).
- [x] Step 1: keep the template with each declaration; match calls by template; a local never a later word (A61; inventory 2.1-2.4, 2.9, 3.3).
- [x] Step 2: table per module scope, reading before resolving; the module pass resolves whole names (A62; inventory 1.2-1.8, 2.10-2.16, 3.5). Cases in run-modules.sh (RG-129 set: ~/.cache/ridgun-tests/rg129; A61 v5 set: ~/.cache/ridgun-tests/rg128).
- [x] Step 3: built-ins as one table, last tier (inventory 4.1-4.3, 2.5).
- [x] Step 4: no order, no limits (inventory 5.1-5.5).

## Progress log (append-only, newest last)
- 2026-12-08: inventory, ADR-0031 and cases written. Where the template is lost: `finish op header` (parser.ridgun ~6723) keeps only `join words underscore`; `scan op header` gives `tmpl` ([Bool], True = operand). FnDef is matched in 199 places (all files); ScopedFn only in parser.ridgun (35). The pipeline: `parse tokens` = `normalize program (parse items ...)` (parser ~9014).
- 2026-12-23: the four steps were met by the stages that replaced the parser of this task, not by changing it: the rows of `front/meaning/declare` keep the template of each declaration, `front/meaning/scope` has the table of each module, with the built-ins as its last tier (`common/builtins`), and `front/meaning/template` reads the words of a body against them. The functions the task was to change (`norm call`, `extract mixfix call`, `reduce infix steps`, `reduce postfix spine`, `finish op header`, the thread of `arities`) and the inventory of special cases are gone. The task closes with the gate of the end of the rewrite.

## Exact next actions
1. The gate at the end of the rewrite; then close.

## Decisions / open questions
- The positions of a template are fixed (user, 2026-12-08: `add to 3 5` is not valid).
- 2026-12-08: design read from the code. (1) The template is lost in `finish op header`; `parse chunk fn` can read it again with `scan op header` and give it to `ScopedFn` (a fourth field; 35 sites, parser only). (2) Downstream of the parser nothing needs the template: it lives in a map from the declared name (`mk.name` and `name`) to `[Bool]`, built from the `ScopedFn` list in `parse tokens`. (3) The words are joined in two places that thread `arities` through about 100 functions (`norm call`, `extract mixfix call`, `reduce infix steps`, `reduce postfix spine`, `norm call chain*`); the new reader replaces them with one matcher, not a parameter added to each. (4) Operators (`and`, `or`, `xor`, `+`, ...) are parsed into `EBin` before names are known (inventory 2.6), so a template with an operator word is read by flattening `EBin` back into words; reading names before operators is its own step. (5) The module pass rewrites calls in `rewrite call expr` / `rewrite call lower` with the module context (`special_ff`), the place where the per-module table of step 2 goes.
