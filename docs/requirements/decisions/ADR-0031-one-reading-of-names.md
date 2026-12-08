---
id: ADR-0031
title: The words of a body are read as names once, in the scope where they are written, by the templates of the declarations
status: accepted
date: 2026-12-08
supersedes: []
affects:
  - src/main/ridgun/lib/parser.ridgun (the module pass `resolve scoped state`, the normalization `normalize fns`, `finish op header`)
  - docs/lang/spec.md (natural-language names, operators)
  - FR-COMP-005 (point 5: names of several words)
  - FR-COMP-012 (point 3: names by tiers)
  - FR-COMP-013 (WR-001 to WR-003)
  - docs/compiler/names-inventory.md (the 32 mechanisms this replaces)
  - FINDINGS A61 (RG-128), A62 (RG-129)
  - ADR-0028 (the module word): its rules 4 to 6 are read by the same reading
---
# ADR-0031 — The words of a body are read as names once, in the scope where they are written

## Context
A body is parsed as a row of words. Two passes then decide what the words mean, and they do not agree.
The module pass (`resolve scoped state`) resolves most words one by one. A word that two modules define
becomes `m.word`. The normalization (`normalize fns`) runs later. It joins words into names from one
table of the whole program. A declaration with two or more lower-case words is an operator
(docs/lang/spec.md). Its template, meaning which places are words and which are operands, is used for
the clause heads and then dropped (`finish op header` keeps only the joined name). So a call is matched
by its words wherever they stand. Anything that does not fit is taken as an operand.

Nobody decided this; it follows from the dropped template. Three bugs come from it:
- `add to 3 5` calls `add Int to Int` and gives 8.
- `digits s (i + 1) end` calls `digits end String Int` from another module, with `end` a parameter
  (A61, RG-128).
- A word that two modules define breaks every operator that has it as a word (A62, RG-129).

docs/compiler/names-inventory.md counts 39 mechanisms. 32 of them stand where a general rule should be.
Seven read the whole program instead of the module's scope. The rest are rules for one report,
hand-kept lists, orders that decide, fallbacks and limits.

## Options considered
1. Fix A61 and A62 one by one: check locals in `extract mixfix call`, protect operator words in the
   module pass. This adds two rules to the 32, and the next name that matches a word breaks again.
2. Keep words free in place and read them by scope only. A61 goes, but out-of-place calls like
   `add to 3 5` stay valid. To tell a word from an operand, guesses are still needed.
3. One reading, by scope and by template. Calls follow the template, as an operator's words do in
   every example of spec.md. Programs that write words out of place stop building, with a message.

## Decision
Option 3. These are the rules.

1. **Scope.** A body sees, in this order: its locals; its module's own names; the names of the
   modules it imports directly; those of the modules they import in turn (transitive); the built-ins,
   as one more tier with one table. A name that the module cannot see does not change how a body is
   read, nor does any other declaration in the program.
2. **Templates.** A declaration with several lower-case words has a template: its words and its
   operands, each in its place (`add _ to _`, `digits end _ _`, `respond text _ on _`). A call
   matches a template only with every word in its place. `add to 3 5` matches nothing and is an
   error that names the template. FR-COMP-014 gives the first operand two more places, and only
   those: before the whole call, followed by the template without that operand (`xs map f`;
   `3 add to 5` is `add 3 to 5`), and from a pipe (`3 -> add to 5`). Everything else stays in
   the order of the template. When two templates match at one place, the longer one wins
   (more words). When they are equally long, it is ambiguous and the build stops.
3. **Locals.** A local is never a word of a name, except the first word when the scope has a name
   that starts with it (docs/lang/spec.md: `err kind eq`). A local in any later place is an operand.
4. **One reading.** Words become a name once, in the scope of the body, before the name is resolved.
   The whole name then goes to its declaration by the tiers of rule 1. Two declarations of one name
   in one tier are an error in every tier, the own one included.
5. **Fields** are names of their own kind in the same scope. A joined name is a function or an
   operator, never a field.
6. **No limits and no order.** The transitive tiers are the full closure. A second definition of
   one name in one module is an error, not dropped. The result does not depend on the order of the
   declarations or of the imports.

ADR-0028 (a module word in front of a name) is read by the same rules: the module word chooses the
scope in which the words after it are matched.

Not in this decision: `e -> v` (whether `v` is bound or called), which depends on the language and
not on names (names-inventory 3.4).

## Consequences
- Requirements to update: docs/lang/spec.md (operators: the words of a call stand where the
  declaration puts them; locals and the first word); FR-COMP-005 point 5; FR-COMP-012 point 3
  (the reading is done in scope, before the resolution); FR-COMP-013 WR-003.
- Tests: cases for each rule in `tests/cases/names/` (positions, locals in later places, a name of
  an unseen module, two modules with an operator word, ambiguity in the own tier, fields); the
  module cases of `tests/runtime/run-modules.sh` keep passing.
- Code: the template is kept with each declaration. One table of templates is built per module
  scope. The normalization matches by template in that table. The module pass resolves joined names,
  not words. The mechanisms of names-inventory sections 1 to 5 go, each one named in the Progress
  section below when it goes.
- Programs: a call with its words out of place stops building, with a message that names the
  template. Each case found in the suite or the gate is written in FINDINGS.

## Order of the work
The compiler builds itself, so each step builds with the compiler installed by the step before.
1. Keep the template with each declaration; match calls by template; locals never a later word
   (A61; inventory 2.1-2.4, 2.9, 3.3).
2. Build the table per module scope and read before resolving; the module pass resolves whole names
   (A62; inventory 1.2-1.8, 2.10-2.16, 3.5).
3. The built-ins as one table, the last tier (inventory 4.1-4.3, 2.5): TASK-0118. The encoding of `_` (inventory 1.7, 2.14, 2.15) goes in step 2; TASK-0120 asked for that decision and is closed by this ADR.
4. No order and no limits (inventory 5.1-5.5).

## Size
The reading of names is about 1 500 lines of parser.ridgun (the normalization, 2 990-4 330; the module pass, 4 400-6 240). Each step below is one version, built with the one before and checked by the gate.

## Progress
- 1.1.26 (2026-12-08): rule 1 in the type checker. A call of a local is a call of that local (`resolve callee for args`); a local that is not a function no longer falls through to the function of the same name (RG-127, FINDINGS A63: it built and the call gave `()`).
