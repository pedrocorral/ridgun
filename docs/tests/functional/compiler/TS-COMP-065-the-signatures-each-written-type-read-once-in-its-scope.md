---
id: TS-COMP-065
title: Stage 3d, the signatures — each written type read once, in the scope of its section
level: functional
covers: [FR-COMP-005, FR-COMP-008, FR-COMP-009, FR-COMP-012, FR-COMP-013, FR-COMP-047]
status: automated
automated_in:
  - src/test/ridgun/test sigs.ridgun
  - src/test/ridgun/test declare sources.ridgun
  - tests/runtime/run-sigs.sh
  - tests/runtime/run-dump.sh
---
# TS-COMP-065 — The signatures: each written type read once, in the scope of its section

Step 2e of `docs/compiler/design/08-migration.md` (TASK-0190) and 04 stage 3d: `signatures of`
(`front/meaning/sigs`) over the rows of 3b, the scopes of 3c and the templates of the types. The
build does not read them yet (08 step 2i).

## Preconditions / fixtures
- `bin/ridgunc`; run `sh tests/runtime/run-sigs.sh` from the repository root (the gate runs it as the
  group `sigs`).

## Acceptance criteria
- AC-1 (result): the words of a name and its types (e1); a type takes the types after it as its
  arguments, and a row of types is cut by the parameters of its names (e2); several results are a
  tuple, a list, a tuple, a function type (e3); variables by their letter, a last parameter that
  takes the rest, a hole of kind `Rest` in the template (e4); a tensor and its dimensions, the integer words are `Int`, `Unit` is `()` (e5).
- AC-2 (result): a constructor, a constructor with no field, a field, a member of a union (e6); a
  built-in function and a built-in constructor by the registry (e7); the trie reads a template with
  a hole for each parameter as cut (e8).
- AC-3 (neighbours): a type of the module over the built-in type of its name (e9); a type written
  with the word of its module (e10), also of a module of the file the section does not import
  (FR-COMP-012 point 3, e20); a variable of the type in its field (e11), and a letter that is no
  parameter, a variable of the part (A74, e15).
- AC-4 (neighbours): a type with parameters written alone is any value of it, in the inputs, after
  `=>` and in a list; the inputs are grouped by the patterns of the first clause, a type taking its
  arguments only when there are more types than patterns, and a pattern may bind a sequence of
  inputs (FR-COMP-013 point 1, A64, e18); an agent with its state, without it, and with it left out
  where the patterns want the types after it (FR-COMP-009 point 5, A75, e19).
- AC-9 (errors): a name that is no type of the scope, whose type is the error (e12); a word in front
  of it that names no module (e13); a type with fewer types after it than it takes, a type with
  parameters as an argument beside another, a type with its arguments beside another without
  parentheses (e14); a second signature of one function with other types (e16); `T...` not last
  (e17).
- AC-5 (context): every source of tests/cases, src/test/ridgun and src/main/ridgun gives its
  signatures with no diagnostic but in the cases that must not build and the sources of
  tests/runtime/declare-decided.txt.
- AC-6 (speed, memory): an entry with n types, each with a constructor and a function that takes it,
  has 3 n + 2 signatures; the instructions at n = 200, 400, 600 and the peak at n = 1 000, 2 000,
  3 000 grow as n or n log n (growth.sh).
- AC-7 (targets): the unit checks on LLVM and on the x86-64 encoder.
- AC-8 (result): `ridgunc dump --stage 3d` prints the signature of each row (TS-COMP-059 AC-16).

Not covered here: the signatures of the built-ins the registry writes no single type for (stage 5,
ASSUMPTIONS A65); the injection of a bare value into a union (stage 5).
