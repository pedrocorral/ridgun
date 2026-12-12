---
id: TASK-0125
title: B31 mode 2: the state of an agent whose step is a lambda or a function value grows in place
status: pending             # pending | going-on | blocked | completed
created: 2026-12-12
completed:
requirements: [FR-COMP-009]
tests: []                   # TS-* to automate
security: []                # VUL-* to address
context_files: [docs/compiler/FINDINGS.md, src/main/ridgun/lib/middle/lower/compiler.ridgun, src/main/ridgun/lib/front/check/typecheck.ridgun, docs/requirements/functional/compiler/FR-COMP-009-native-agent-model-and-message-passing.md]
scope: []                   # paths/globs this task will change (aix task start warns when two going-on tasks overlap)
owner:                      # the seat that holds it (agent-001 ...), signed by aix task start
claimed:
claimed_by:                 # tool user@host behind the seat at that moment (stays after the seat is released)
policy:                     # a cycle for this task only (hotfix, release, ...); empty = the project's (aix policy)
---
# TASK-0000 — Title

## Goal (one sentence)
Every step of a stateful agent has its form (7 or 8) from the checker, keyed by the expression of the step; the run-time rule of mode 2 and the hold on the old state are gone, so no step copies the state at each message.
## Plan
- [x] Checker: `agent step form info` gives a form for every step, or an error for a step of neither form (done in E)
- [x] Lowering: `step form of agent` reads `:agstep:<msg site key>`; `:stform:` marks and mode 2 removed (done in E)
- [x] Build ks20b, fix errors, ks20c/ks20d fixed point
- [x] Own cases: lambda step and function-value step grow state in place (max-rss); a state shaped like a pair with a lambda step; a step of neither form does not build
- [x] Docs: FINDINGS B31 closed, FR-COMP-009, TS-COMP-009; install 1.1.67 and commit
## Progress log (append-only, newest last)
- 2026-12-12: created from the list of open faults (session of 1.1.67).
- 2026-12-12: done in 1.1.67 (commit 3e0e03b): checker gives every step its form or an error; `:stform:`, mode 2 and the run-time rule removed.
## Files changed (keep current)
-
## Verification performed (command → result, newest last)
- 4 own cases (runcase, llvm and x86_64-elf) PASS on 1.1.67; on 1.1.66 the generic-step case fails (`((4, 8), 10)`) and the in-place case takes 7.1 s; fixed point ks20c == ks20d.
## Exact next actions
1.
## Decisions / open questions
## Definition of done checklist
- [x] requirements referenced are `implemented`  - [x] tests automated & green
- [x] security entries updated  - [x] docs INDEX updated  - [x] coverage matrix regenerated
