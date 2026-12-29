---
id: TS-COMP-063
title: Stage 3b, the symbols — one row for each declaration, constructor, field and module, the built-ins first
level: functional
covers: [FR-COMP-005, FR-COMP-013, FR-COMP-047]
status: automated
automated_in:
  - src/test/ridgun/test declare.ridgun
  - src/test/ridgun/test declare sources.ridgun
  - tests/runtime/run-declare.sh
---
# TS-COMP-063 — The symbols: one row for each declaration, the built-ins first

Step 2c of `docs/compiler/design/08-migration.md` (TASK-0188) and 04 stage 3b: `declare files`
(`front/meaning/declare`) over the files the graph of stage 3a gives. The build does not read the
rows yet (08 step 2i).

## Preconditions / fixtures
- `bin/ridgunc`; run `sh tests/runtime/run-declare.sh` from the repository root (the gate runs it as
  the group `declare`).

## Acceptance criteria
- AC-1 (result): the rows of the built-ins come first: row 0 their module, the primitive types, the
  declared built-in types with their constructors, `True` and `False` owned by `Bool`, then one row
  for each function of the registry, with its template and its body; the registry gives no
  diagnostic (e1, e2, e3).
- AC-2 (result): a function, an operator of words and of a mark, a number of a name (e4); `idem`,
  `arch` with the processor of a clause (e5); a type, its variants and its fields with their owner,
  `mut`, `opaque`, and the constructor of a record after its fields, the type its owner (e6, e18;
  ASSUMPTIONS A84); the module of the prelude, of the entry (`main`), of a `module ::` line, and
  of a file with none (its stem, e15).
- AC-3 (errors): a type declared twice in one module is one diagnostic at the second, with a note at
  the first, and the second makes no row (ADR-0031 rule 6; FINDINGS E84; e7, e8).
- AC-4 (neighbours): a second `fn ::` of one template in one module joins the first (FR-COMP-005
  point 3, e9); a clause at the level of the file joins the signature before it (e10); one name in
  two modules is two rows (e14); two types of one module share a constructor; `expand type` names
  the type it adds to (e12).
- AC-5 (errors): a clause before any signature (e11); a type that mixes variants and fields (e13);
  the clause after a signature that could not be read says nothing more (e16).
- AC-9 (errors): two files with a type declared twice in each: the two diagnostics in the order of the files and of the items, and the table without
  the second rows (e24): what is said stands beside the table and not in it (09 §7, FINDINGS E990).
- AC-6 (context): every source of tests/cases, src/test/ridgun and src/main/ridgun gives its rows
  over the files its graph reaches on the disk, with no diagnostic but in the cases that must not
  build and the sources of tests/runtime/declare-decided.txt.
- AC-7 (speed, memory): a file of n declarations gives 3n rows; the instructions at n = 2 000,
  4 000, 6 000 and the peak at n = 20 000, 40 000, 60 000 grow as n or n log n (growth.sh).
- AC-8 (targets): the unit checks on LLVM and on the x86-64 encoder.

Not covered here: the scopes (3c), the signatures and the owners `expand type` names (3d), whether
joined clauses may be joined (stage 4), the members of a union (3d).
