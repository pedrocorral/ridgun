---
id: TASK-0120
title: Look at how names with underscores are told from names with spaces
status: pending             # pending | going-on | blocked | completed
created: 2026-12-08
completed:
after: [TASK-0119]
requirements: []            # FR-*/NFR-* this task delivers or touches
tests: []                   # TS-* to automate
security: []                # VUL-* to address
context_files: [docs/compiler/parser.md]
scope: [src/main/ridgun/lib/parser.ridgun]
owner:                      # the seat that holds it (agent-001 ...), signed by aix task start
claimed:
claimed_by:                 # tool user@host behind the seat at that moment (stays after the seat is released)
policy:                     # a cycle for this task only (hotfix, release, ...); empty = the project's (aix policy)
---
# TASK-0120 — Look at how names with underscores are told from names with spaces

## Goal (one sentence)
Decide, from reading the code, whether the encoding of underscores in names is a sound mechanism or a set of special cases that a table of symbols with scopes should replace.

## Why
The parser has 16 functions `encode … underscores` / `decode … underscores` (1.1.23): a `_` written in a name becomes `__U__` in each construct, so that a name with underscores is not taken for the same name with spaces. Some rows of parser.md record reports fixed there (`head as written`, ColdGrid report of 2026-11-19). Not read closely yet: this is a question, not a finding.

## Plan
- [ ] Read the 16 functions and the reports fixed in them; list what each case decides and why.
- [ ] Say whether one rule covers them; if it does not, write an ADR with the general way, else close this with the reason.

## Progress log (append-only, newest last)
- 2026-12-08: created; seen while looking for parts of the compiler that gather special cases.
## Files changed (keep current)
-
## Verification performed (command → result, newest last)
-
## Exact next actions
1. Read the encode/decode functions of parser.ridgun with their rows in parser.md.
## Decisions / open questions
## Definition of done checklist
- [ ] requirements referenced are `implemented`  - [ ] tests automated & green
- [ ] security entries updated  - [ ] docs INDEX updated  - [ ] coverage matrix regenerated
