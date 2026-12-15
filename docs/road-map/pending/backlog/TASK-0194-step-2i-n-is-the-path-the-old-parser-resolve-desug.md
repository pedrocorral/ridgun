---
id: TASK-0194
title: Step 2i: N is the path; the old parser, resolve, desugar and the loader go
status: pending             # pending | going-on | blocked | completed
created: 2026-12-14
completed:
requirements: [FR-COMP-012, FR-COMP-014, FR-COMP-024, FR-COMP-032, FR-COMP-047]
tests: []                   # TS-* to automate
security: []                # VUL-* to address
context_files: [docs/compiler/design/STONE.md, docs/compiler/design/03-data.md, docs/compiler/design/04-front.md, docs/compiler/design/08-migration.md]
scope: [src/main/ridgun/lib/front/, src/main/ridgun/lib/driver/, src/main/ridgun/ridgunc/main.ridgun]
parent: TASK-0172
owner:                      # the seat that holds it (agent-001 ...), signed by aix task start
claimed:
claimed_by:                 # tool user@host behind the seat at that moment (stays after the seat is released)
policy:                     # a cycle for this task only (hotfix, release, ...); empty = the project's (aix policy)
---
# TASK-0194 — Step 2i: N is the path; the old parser, resolve, desugar and the loader go

## Goal (one sentence)
N is the path of the build; in the same change the old parser, `resolve.ridgun`, the loading and the prelude string of `modules.ridgun`, `expand cpu ops`, the lambda lifter of `desugar.ridgun` with its forwarders, `shadow builtins` and the lists of keyword words go.
## Plan
- [ ] The driver builds through stages 1–4 and A2; no flag keeps the old reader
- [ ] Deleted, each by grep: the old parser, `resolve.ridgun`, the loading and the prelude string of `modules.ridgun`, `expand cpu ops`, `desugar.ridgun` and `finish lift lambda fn`, `finish lift lambda`, `finish lift alternatives fn`, `finish lift alternative`, `lift alternative step`, `lift fndef step`, `collapse poly param step`, `shadow builtins`, the lists of keyword words (one table, FINDINGS E41)
- [ ] The instructions of a variant (`cpu aesenc a b`) read by stage 4 from rows of the registry made from the one table of the instructions, before `expand cpu ops` goes (FINDINGS E111)
- [ ] The errors of the meaning are `Diag` at the span of their cause, said by the driver through `diag lines` (moved from TASK-0169); each case whose text changes says so
- [ ] The calls of `key map get` in the files written again go: each place says what a missing key means; the ratchet is lowered
- [ ] ASSUMPTIONS A39 and A40 closed: struct and strict read N's calls and keys
- [ ] FINDINGS E87: a case of the build where a lambda parameter is named as a function of a module the file reaches through another import (the reproduction of E87); it builds and prints `[2, 3]`
- [ ] FINDINGS E91: the words a version removed before `::` (`agent ::`, 1.0.54; tests/cases/removed) are said by the reader of S with the message the cases expect, from rows of data (the word, the version, what to write instead) read by `unknown kind item`, not by a clause for a word; today the reader of S says every such word with the one message of a word that writes no kind
- [ ] FR-COMP-047 point 11: the compiler building itself takes no more time or memory than the installed one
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
- [ ] Closed when: the build reads by N; every deleted function is absent (grep); the fixed point holds; the reserved-names ratchet counts only A2.
- [ ] Every new or moved function has its test at its stage (values in, values out)
- [ ] The compiler built by itself builds itself to the same bytes (fixed point)
- [ ] No ratchet of 01 §9 went up; the lines of the ratchets lowered where a count fell
- [ ] Installed (bin/ridgunc), committed (+0.0.0.1), docs/compiler/*.md say what is true
- [ ] Nothing of docs/compiler/design edited
