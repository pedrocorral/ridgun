---
id: TASK-0171
title: Step 1: the reader, tokens to the surface tree S and back to text
status: pending             # pending | going-on | blocked | completed
created: 2026-12-13
completed:
requirements: [FR-COMP-041, FR-COMP-008, FR-COMP-014, FR-COMP-048]
tests: []                   # TS-* to automate
security: []                # VUL-* to address
context_files: [docs/compiler/design/STONE.md, docs/compiler/design/03-data.md, docs/compiler/design/04-front.md, docs/compiler/design/08-migration.md, docs/compiler/design/15-compose-front.md, src/main/ridgun/lib/tools/formatter.ridgun, src/main/ridgun/lib/tools/structure.ridgun]
scope: [src/main/ridgun/lib/front/read/, src/main/ridgun/lib/tools/]
after: [TASK-0169, TASK-0170]
owner:                      # the seat that holds it (agent-001 ...), signed by aix task start
claimed:
claimed_by:                 # tool user@host behind the seat at that moment (stays after the seat is released)
policy:                     # a cycle for this task only (hotfix, release, ...); empty = the project's (aix policy)
---
# TASK-0171 — Step 1: the reader, tokens to the surface tree S and back to text

## Goal (one sentence)
The reader of 04 stages 1 and 2: `token`, `lexer`, `layout` (every block), `surface` (S), `parser` and `print`, with `ridgunc dump --stage 2` and `ridgunc lint` over S; `stable format`, `ridgunc struct` and `--strict` read S and their own scanners are deleted.
## Plan
- [x] Split in tasks of a day (rules.md): TASK-0178 (compose, token, lexer), TASK-0179 (layout), TASK-0180 (S, Cursor, items and types), TASK-0181 (rows, atoms, bodies, options), TASK-0182 (print, round trip), TASK-0183 (dump and lint), TASK-0184 (`stable format`), TASK-0185 (`ridgunc struct`, `--strict`)
- [ ] Golden tests: `print (parse f)` gives back each source of the suites and of the compiler
- [ ] The formatter on S gives the files it gave before, or each difference is decided and written
- [ ] The build still reads with the old parser (no adapter in this step)
- [ ] The calls of `key map get` (a value for a missing key) in the files this step writes again go: each place says what a missing key means (a case of its own, a `Diag`, or `ice`); the ratchet "a value for a missing key" is lowered to what is left
## Progress log (append-only, newest last)
- 2026-12-13: created from docs/compiler/design/08-migration.md (ADR-0047), at the owner's request; it starts after TASK-0169, TASK-0170.
## Files changed (keep current)
-
## Verification performed (command → result, newest last)
-
## Exact next actions
1. Read the context files; then the first item of the plan.
## Decisions / open questions
- The design (docs/compiler/design) is the owner's: it is read and followed, never edited. Where it seems wrong, the case goes to FINDINGS.
- 2026-12-13: the new files take the names of the design (`front/read/lexer`, `front/read/parser`);
  the old reader, which the build uses until step 2 ends, moves as it is to a folder named for the
  tree it makes (a move: 08 principle 4). Why: one name for one thing (law 3); step 2 then deletes
  one folder whole, and no new file carries a name chosen only to differ from an old one. Not
  chosen: new names beside the old files (the design's names would be taken by what step 2
  deletes); the new reader in a folder of its own (the design places it in `front/read`).
## Definition of done checklist
- [ ] Closed when: `print (parse f)` gives back every source of the suites and of the compiler; the formatter gives the same files as before, or each difference is a decided one (08 step 1).
- [ ] Every new or moved function has its test at its stage (values in, values out)
- [ ] The compiler built by itself builds itself to the same bytes (fixed point)
- [ ] The gate is green, apart from the faults open before the task (FINDINGS), each named
- [ ] No ratchet of 01 §9 went up; the lines of the ratchets lowered where a count fell
- [ ] Installed (bin/ridgunc), committed (+0.0.0.1), docs/compiler/*.md say what is true
- [ ] Nothing of docs/compiler/design edited
