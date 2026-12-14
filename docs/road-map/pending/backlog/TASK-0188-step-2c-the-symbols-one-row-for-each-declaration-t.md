---
id: TASK-0188
title: Step 2c: the symbols: one row for each declaration; two of one template a Diag
status: pending             # pending | going-on | blocked | completed
created: 2026-12-14
completed:
requirements: [FR-COMP-005, FR-COMP-012, FR-COMP-047]
tests: []                   # TS-* to automate
security: []                # VUL-* to address
context_files: [docs/compiler/design/STONE.md, docs/compiler/design/03-data.md, docs/compiler/design/04-front.md, docs/compiler/design/15-compose-front.md]
scope: [src/main/ridgun/lib/front/meaning/declare.ridgun, src/main/ridgun/lib/front/meaning/symbols.ridgun]
parent: TASK-0172
owner:                      # the seat that holds it (agent-001 ...), signed by aix task start
claimed:
claimed_by:                 # tool user@host behind the seat at that moment (stays after the seat is released)
policy:                     # a cycle for this task only (hotfix, release, ...); empty = the project's (aix policy)
---
# TASK-0188 — Step 2c: the symbols: one row for each declaration; two of one template a Diag

## Goal (one sentence)
Stage 3b: one walk over the items of every file in the order of the graph makes one row of the table for each declaration, constructor and field (with its owner) and module section; two declarations of one template in one module are a `Diag` at the second naming the first (ADR-0031 rule 6), but for the kinds that may share a name.
## Plan
- [x] `declare item` (15 §6): the rows with the symbols of one item; reads no body; expands no declaration into others
- [x] `idem`, `arch`, the variants of an operation and its portable definition are fields of one symbol (`Attrs`); no marker function, no spelled suffix
- [x] The built-ins first, from the rows of the registry (common/builtins, ADR-0033)
- [x] Clauses attached to the signature they follow (the layout nested them)
- [x] FINDINGS E84 repaired: a type declared twice in one module is the `Diag` of rule 6 (on the path of S; the build reads it from 2i, TASK-0194)
- [x] Tests: each kind of item, the shared kinds (FR-COMP-005, a field of two records), the second declaration, on both targets
## Progress log (append-only, newest last)
- 2026-12-14: created by splitting TASK-0172 (08 step 2) into tasks of a day.
- 2026-12-14: read 04 3b, 03 §2, 15 §6, ADR-0031 rule 6, FR-COMP-005; the cases of `expand type` across modules. The open points are under Decisions.
- 2026-12-14, 1.1.68.64: the built-in types are rows: `builtin typedefs` moved to common/builtins and `is runtime type`, `generic runtime types`, `builtin ctor type` (Maybe), `runtime ctor fields` (Maybe) are read from it (E95: `SinkAgent` was no runtime type; A47: `True`/`False` stay a row of a primitive type). Tests: test common e31–e37 on both targets, the case of E95.
- 2026-12-14, 1.1.68.65: stage 3b written: front/meaning/declare (`declare files`, `declare item`), the built-ins first (row 0 their module; types, constructors, the functions of the registry by their row, A53, E96); modules (A52); functions joined (A49); types said twice (E84); `expand type` owners named (A51); constructors by their name (A50); `Rows` of `Decl`, no `Sig` before 3d (A48). Tests: test declare (17 checks) on both targets; the rows of every source (988) with no diagnostic but the cases that must not build and two demos that do not build (tests/runtime/declare-decided.txt); 3n rows for n declarations, growth measured (run-declare.sh). Left for the next change: the dump of the rows (`ridgunc dump`), which needs the world of the disk in the driver.
- 2026-12-14, 1.1.68.66: `ridgunc dump --stage 3b`: the dump reads the world of the disk (`RgWorld`, `Dumped` with the files it read), the printer of the rows (front/meaning/rowsdump, A54). Tests: run-dump (TS-COMP-059 AC-10 to AC-14): the rows of two files, the built-ins first, a type said twice with status 1, a file not there with status 2, the 14 sources of front/meaning, the growth of stage 3b.
- 2026-12-14, 1.1.68.67: a field of two records is two rows with no diagnostic (test declare e18); each row knows its section (A56), for 3c. The plan and the definition of done hold; `aix task done` waits while the gate fails on E50 and A6, which are older than this task.

## Files changed (keep current)
-
## Verification performed (command → result, newest last)
- 2026-12-14, 1.1.68.65: `RIDGUNC=d sh tests/runtime/run-declare.sh` → all ok: unit checks on both targets; 988 sources, diagnostics only in cases that must not build and the two decided demos; 3n rows; instructions 3.68e9/7.36e9/11.05e9 at 2 000/4 000/6 000; peak 579/1 184/1 819 MB at 20 000/40 000/60 000. Fixed point c = d.
-
## Exact next actions
1. 1.1.68.63, before 3b: the built-in types and constructors of common/builtins become rows (ADR-0033: the registry is rows), and the predicates (`is prim type`, `is runtime type`, `generic runtime types`, `is thread type`, `runtime ctor fields`, `builtin ctor type`, `is builtin ctor`) are read from them, one home; the -1 of `runtime ctor fields` and the "" of `builtin ctor type` become `Maybe`. Keep the facts exactly: `SinkAgent` takes 2 types and lives on a thread, but `is runtime type` says False for it today (say it in FINDINGS if it is a fault, do not change it here).
2. 1.1.68.64: front/meaning/declare.ridgun, stage 3b: `Rows` (the declarations by number, the first row of each module, kind and template, the diagnostics); `Decl` with the written signature (no `Sig` before 3d); `Owner` (a type of the table, or the name `expand type` wrote, read at 3d); the built-ins first; the walk over the items of `files` in order; module sections; clauses attached; rule 6 for types (E84); a second `fn ::` of one template joins the first (FR-COMP-005 point 3); `ridgunc dump` of the rows; tests on both targets; the rows of every source of the suites (run-files compare, or its own line).
## Decisions / open questions
- What 04 stage 3b does not name, read on 2026-12-14 (to decide by STONE and note in ASSUMPTIONS when written):
  - FR-COMP-005 point 3: a second `fn ::`/`op ::` of one template in one module merges its clauses into the first (one symbol); whether the merge is allowed (the clauses take constructors the first does not name) needs the patterns read, so it is decided where clauses are read (stage 4/5), not at 3b. 04 3b point 2 (a second declaration is a Diag) holds for types, not for functions.
  - FR-COMP-005 point 2: `expand type X` adds constructors or fields to a type that may be in another module (tests/cases/opaque: only an opaque type refuses it). Its owner is known only through the scope (3c/3d): the row says the owner as written, and 3d resolves it.
  - 3b has no `Sig` yet (3d makes it from what was written): the rows of 3b carry the written signature; `Symbols` with `Sig` is the output of 3d. No placeholder `Sig`.
  - FR-COMP-005 point 4: a variant named by a type (`type Something = String | Int`) is a constructor row whose words are that name.
- The design (docs/compiler/design) is the owner's: it is read and followed, never edited. Where it seems wrong, the case goes to FINDINGS.
- The measure of growth is the rule of tests/runtime/growth.sh (ASSUMPTIONS A35).
## Definition of done checklist
- [x] Closed when: the table of symbols of every source of the suites and of the compiler is made, and E84 is a Diag.
- [x] Every new or moved function has its test at its stage (values in, values out)
- [x] The compiler built by itself builds itself to the same bytes (fixed point)
- [x] No ratchet of 01 §9 went up; the lines of the ratchets lowered where a count fell
- [x] Installed (bin/ridgunc), committed (+0.0.0.1), docs/compiler/*.md say what is true
- [x] Nothing of docs/compiler/design edited
