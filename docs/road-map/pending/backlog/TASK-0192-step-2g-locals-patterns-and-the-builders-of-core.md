---
id: TASK-0192
title: Step 2g: locals, patterns and the builders of core
status: pending             # pending | going-on | blocked | completed
created: 2026-12-14
completed:
requirements: [FR-COMP-014, FR-COMP-047]
tests: []                   # TS-* to automate
security: []                # VUL-* to address
context_files: [docs/compiler/design/STONE.md, docs/compiler/design/03-data.md, docs/compiler/design/04-front.md, docs/compiler/design/10-compose-names.md, docs/compiler/design/form/stage4.ridgun]
scope: [src/main/ridgun/lib/front/meaning/locals.ridgun, src/main/ridgun/lib/front/meaning/core.ridgun, src/main/ridgun/lib/front/meaning/reader.ridgun]
parent: TASK-0172
owner:                      # the seat that holds it (agent-001 ...), signed by aix task start
claimed:
claimed_by:                 # tool user@host behind the seat at that moment (stays after the seat is released)
policy:                     # a cycle for this task only (hotfix, release, ...); empty = the project's (aix policy)
---
# TASK-0192 — Step 2g: locals, patterns and the builders of core

## Goal (one sentence)
Stage 4, locals and patterns, and the builders of core (04): one scope of locals for the clause, the patterns of the row left of `=` against the template of the symbol, and every sugar of the table of 04 made into nodes of N; the lambda is not lifted.
## Plan
- [ ] `locals`: `bind`, `find`, `has`; `head items`; `word pattern`, `literal pattern`; `number locals` (10 §6)
- [ ] A name bound twice in one pattern is a `Diag`; each binding form pushes its locals for the part it covers
- [ ] The builders for each row of the table of 04: clauses, guards, alternatives, pipes, lets, `-> ()`, texts, `with`, tensors, `||` lines, `with timeout` and `with region`, lambdas
- [ ] The width `e as T` (FINDINGS E110), once the design gives its node of N; the tensor index `t_(i)`, `a_ij` (E108)
- [ ] The verifier of N passes on every function read
- [ ] `ridgunc dump --stage 4`: the dump of N (front/meaning/dump) of a file, in the dump family of step 1f (moved from TASK-0186)
- [ ] Tests of each leaf and builder with hand-made inputs, on both targets
## Progress log (append-only, newest last)
- 2026-12-14: created by splitting TASK-0172 (08 step 2) into tasks of a day.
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
- [ ] Closed when: every function of the suites and of the compiler is an `NFn` the verifier accepts.
- [ ] Every new or moved function has its test at its stage (values in, values out)
- [ ] The compiler built by itself builds itself to the same bytes (fixed point)
- [ ] No ratchet of 01 §9 went up; the lines of the ratchets lowered where a count fell
- [ ] Installed (bin/ridgunc), committed (+0.0.0.1), docs/compiler/*.md say what is true
- [ ] Nothing of docs/compiler/design edited
