---
id: TASK-0120
title: Look at how names with underscores are told from names with spaces
status: pending             # pending | going-on | blocked | completed
created: 2026-12-08
completed:
after: [TASK-0119]
requirements: [FR-COMP-012]
tests: []                   # TS-* to automate
security: []                # VUL-* to address
context_files: [docs/compiler/parser.md]
scope: [src/main/ridgun/lib/front/read/parser.ridgun]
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
- [x] Read the functions and the reports fixed in them (names-inventory rows 1.7, 2.14, 2.15).
- [x] One rule covers them: ADR-0031 rules 1 and 5; the work is in TASK-0121 step 2.

## Progress log (append-only, newest last)
- 2026-12-08: created; seen while looking for parts of the compiler that gather special cases.
- 2026-12-08: decided by the names inventory and ADR-0031. The encoding is a set of special cases, not a sound mechanism: `_` is encoded `__U__` unless the name is a field of any type of the whole program (`encode all scoped fns`, `should encode base underscores`; docs/compiler/names-inventory.md row 1.7), a joined name never names a field (row 2.14, ColdGrid report 2026-11-19 case 4), and a name written with `_` takes the function when the field is not in scope (row 2.15, `head as written`, ColdGrid case 1). One rule covers them: ADR-0031 rules 1 and 5 (fields and functions are names of the module's scope, each of its own kind). The work is step 2 of TASK-0121, which removes the three rows; the other encode/decode functions are read there.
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
- 2026-12-08: closed. The encoding of `_` is a set of special cases (names-inventory 1.7, 2.14, 2.15); ADR-0031 rules 1 and 5 replace them by the reading of names in scope, and TASK-0121 does the work (step 2).
