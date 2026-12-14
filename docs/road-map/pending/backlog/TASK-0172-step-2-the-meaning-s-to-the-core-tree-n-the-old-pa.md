---
id: TASK-0172
title: Step 2: the meaning, S to the core tree N; the old parser, resolve and desugar deleted
status: pending             # pending | going-on | blocked | completed
created: 2026-12-13
completed:
requirements: [FR-COMP-012, FR-COMP-024, FR-COMP-032, FR-COMP-014]
tests: []                   # TS-* to automate
security: []                # VUL-* to address
context_files: [docs/compiler/design/STONE.md, docs/compiler/design/03-data.md, docs/compiler/design/04-front.md, docs/compiler/design/08-migration.md, docs/compiler/design/10-compose-names.md, docs/compiler/design/15-compose-front.md]
scope: [src/main/ridgun/lib/front/meaning/, src/main/ridgun/lib/front/read/, src/main/ridgun/lib/driver/adapters/]
after: [TASK-0171]
owner:                      # the seat that holds it (agent-001 ...), signed by aix task start
claimed:
claimed_by:                 # tool user@host behind the seat at that moment (stays after the seat is released)
policy:                     # a cycle for this task only (hotfix, release, ...); empty = the project's (aix policy)
---
# TASK-0172 — Step 2: the meaning, S to the core tree N; the old parser, resolve and desugar deleted

## Goal (one sentence)
The meaning of 04 stages 3 and 4: files, symbols, scope, declare, template, reader and the core tree N with its verifier and dump; adapter A2 (N to the old tree) is the one function that still knows the old spellings.
## Plan
- [x] Split in tasks of a day before it starts: TASK-0186 (2a, N, symbols, Type), TASK-0187 (2b, files), TASK-0188 (2c, symbols), TASK-0189 (2d, tries and scopes), TASK-0190 (2e, signatures), TASK-0191 (2f, the reader of names), TASK-0192 (2g, locals, patterns, core), TASK-0193 (2h, A2 and the comparison), TASK-0194 (2i, N the path, the old code goes)
- [ ] N, its verifier and its printer first
- [ ] The names of modules by number: the time of `module names` grows with their number, not its square (FINDINGS E57); golden tests from the examples of ADR-0031 and FR-COMP-014
- [ ] The errors of the meaning (`RError`, and the `Fault` texts of the loader and of `resolve`) are `Diag` at the span of their cause, made by the stage, said by the driver through `diag lines`; an error of today with no place gets the span of what it is about (a whole file is the span of its bytes); the cases whose text changes say so (moved from TASK-0169)
- [ ] A2 and the comparison run (08): old stage and new stage plus adapter print the same
- [ ] When the parser reads the tokens of stage 1a (TASK-0178): FR-COMP-047 point 11 holds (the compiler building itself takes no more time or memory than the installed one); the lexer takes 1.56 µs and 528 bytes for each token against 1.09 µs and 445 bytes for the reader in use (FINDINGS B35: the general rules that close it); FR-COMP-039 goes back to `implemented` and its AC-3 becomes a build-error case of TS-COMP-039; `tokencheck` no longer says an unknown character (the lexer says it in the same words)
- [ ] In the change that makes N the path: delete the old parser, `resolve.ridgun`, the loading and the prelude string of `modules.ridgun`, `expand cpu ops`, the lambda lifter of `desugar.ridgun`, `shadow builtins`, the lists of keyword words (one table, FINDINGS E41)
- [ ] The calls of `key map get` (a value for a missing key) in the files this step writes again go: each place says what a missing key means (a case of its own, a `Diag`, or `ice`); the ratchet "a value for a missing key" is lowered to what is left
## Progress log (append-only, newest last)
- 2026-12-13: created from docs/compiler/design/08-migration.md (ADR-0047), at the owner's request; it starts after TASK-0171.
- 2026-12-14: split into TASK-0186 to TASK-0194; TASK-0171 (step 1) is done in code with 1.1.68.59.
## Files changed (keep current)
-
## Verification performed (command → result, newest last)
-
## Exact next actions
1. Read the context files; then the first item of the plan.
## Decisions / open questions
- The design (docs/compiler/design) is the owner's: it is read and followed, never edited. Where it seems wrong, the case goes to FINDINGS.
## Definition of done checklist
- [ ] Closed when: The comparison run is clean; the examples of ADR-0031 and FR-COMP-014 are golden tests of stage 4; the reserved-names ratchet counts only the adapter (08 step 2).
- [ ] Every new or moved function has its test at its stage (values in, values out)
- [ ] The compiler built by itself builds itself to the same bytes (fixed point)
- [ ] The gate is green, apart from the faults open before the task (FINDINGS), each named
- [ ] No ratchet of 01 §9 went up; the lines of the ratchets lowered where a count fell
- [ ] Installed (bin/ridgunc), committed (+0.0.0.1), docs/compiler/*.md say what is true
- [ ] Nothing of docs/compiler/design edited
