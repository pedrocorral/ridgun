---
id: TASK-0168
title: Step 0.4: common/id, span, diag and graph, the small types every stage shares
status: pending             # pending | going-on | blocked | completed
created: 2026-12-13
completed:
requirements: []
tests: []                   # TS-* to automate
security: []                # VUL-* to address
context_files: [docs/compiler/design/STONE.md, docs/compiler/design/02-architecture.md, docs/compiler/design/03-data.md, docs/compiler/design/09-composition.md, docs/compiler/design/10-compose-names.md, src/main/ridgun/lib/common/ast.ridgun]
scope: [src/main/ridgun/lib/common/]
after: []
owner:                      # the seat that holds it (agent-001 ...), signed by aix task start
claimed:
claimed_by:                 # tool user@host behind the seat at that moment (stays after the seat is released)
policy:                     # a cycle for this task only (hotfix, release, ...); empty = the project's (aix policy)
---
# TASK-0168 — Step 0.4: common/id, span, diag and graph, the small types every stage shares

## Goal (one sentence)
The small types every stage shares exist as 03 writes them: numbers for files, symbols, locals and nodes (`common/id`), the place of a node (`common/span`), one diagnostic for every stage (`common/diag`: severity, code, span, text, notes) and the components of a graph (`common/graph`).
## Plan
- [ ] `common/id`: the number types, each its own type (a file number is not a symbol number)
- [ ] `common/span`: a span as file and byte offsets; the table of line starts that turns a span into line and column when a diagnostic is printed
- [ ] `common/diag`: `Diag` and `ice stage span text` (02, "Diagnostics"); its printer gives the text the cases expect today
- [ ] `common/graph`: the components of a graph, in one function, with its tests
- [ ] Unit tests of each, values in and values out, run by the gate (E55)
## Progress log (append-only, newest last)
- 2026-12-13: created from docs/compiler/design/08-migration.md (ADR-0047), at the owner's request; it starts after nothing: it may start now.
## Files changed (keep current)
-
## Verification performed (command → result, newest last)
-
## Exact next actions
1. Read the context files; then the first item of the plan.
## Decisions / open questions
- The design (docs/compiler/design) is the owner's: it is read and followed, never edited. Where it seems wrong, the case goes to FINDINGS.
## Definition of done checklist
- [ ] Closed when: The four files exist with their tests; nothing else uses them yet but the tests (their users are 0.2b and 0.3).
- [ ] Every new or moved function has its test at its stage (values in, values out)
- [ ] The compiler built by itself builds itself to the same bytes (fixed point)
- [ ] The gate is green, apart from the faults open before the task (FINDINGS), each named
- [ ] No ratchet of 01 §9 went up; the lines of the ratchets lowered where a count fell
- [ ] Installed (bin/ridgunc), committed (+0.0.0.1), docs/compiler/*.md say what is true
- [ ] Nothing of docs/compiler/design edited
