---
id: TS-COMP-064
title: Stage 3c, the scopes — the tiers of each section, one trie of templates, the readings of a row
level: functional
covers: [FR-COMP-012, FR-COMP-014, FR-COMP-032, FR-COMP-047]
status: automated
automated_in:
  - src/test/ridgun/test scope.ridgun
  - src/test/ridgun/test declare sources.ridgun
  - tests/runtime/run-scope.sh
  - tests/runtime/run-dump.sh
---
# TS-COMP-064 — The scopes: the tiers of each section, one trie of templates

Step 2d of `docs/compiler/design/08-migration.md` (TASK-0189) and 04 stage 3c: `templates of`
(`front/meaning/template`) and `scopes of` (`front/meaning/scope`) over the rows of stage 3b. The
build does not read them yet (08 step 2i).

## Preconditions / fixtures
- `bin/ridgunc`; run `sh tests/runtime/run-scope.sh` from the repository root (the gate runs it as the
  group `scope`).

## Acceptance criteria
- AC-1 (result): `readings` gives a template of words and holes with its operands in their places
  (e1), the subject form (e2), every reading of a row, the longer name and the shorter with a name
  written whole (e3, e4).
- AC-2 (result, neighbours): the own module before a module the section imports (e5); an import
  before a module it offers with `export` (e6); a module offered, followed (e7); the prelude in the
  last tier (e8); a module neither imported nor offered gives no reading (e9).
- AC-3 (errors, neighbours): one name in two modules of one tier is said (ADR-0031 rule 4, e10);
  constructors of two types share a name (e11).
- AC-4 (errors): an import that names no module (ADR-0036 point 5, e12), but `import prelude` (e15);
  an export that names no import of its module (e13); an export written as a text is read as the
  path of an import (e16).
- AC-5 (neighbours): an alias names its module in its section only; the word of an import and of the
  own module (e14).
- AC-10 (neighbours, errors): an import written before the first `module ::` line of a file holds in
  every section of the file (ADR-0036 point 5, e17), and one that names no module is said once (e18).
- AC-11 (result, neighbours): every operator of the table of operators is a row of the registry by
  its template (`_ + _`, `not _`), the pipe none; the template of an operator, built-in or an
  overload (`op :: V + V`), is below the root of the operators, both seen of every tier; no reading
  of a name takes a word operator by its own template (`a and b`), and a name may hold one
  (`mask xor _ _`) (e19-e22; ASSUMPTIONS A77, A78).
- AC-6 (context): every source of tests/cases, src/test/ridgun and src/main/ridgun gives its scopes
  with no diagnostic but in the cases that must not build and the sources of
  tests/runtime/declare-decided.txt.
- AC-7 (speed, memory): an entry that imports n modules, each offering one module with `export`, sees
  n + 4 modules; the instructions at n = 200, 400, 600 and the peak at n = 1 000, 2 000, 3 000 grow as
  n or n log n (growth.sh; FINDINGS E57), and the entry reads one name of those modules once; n
  modules that each declare and read one name read it once in each of their sections, and the
  instructions and the peak grow as n or n log n (FINDINGS E66, E101).
- AC-8 (targets): the unit checks on LLVM and on the x86-64 encoder.
- AC-9 (result): `ridgunc dump --stage 3c` prints the scope of each section (TS-COMP-059 AC-15).

Not covered here: the readings of stage 4 (a mark, a pipe, a module word in front of a segment,
`Rest`), the signatures (3d), a word of several modules (a submodule).
