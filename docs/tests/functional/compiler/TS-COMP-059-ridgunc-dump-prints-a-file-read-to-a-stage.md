---
id: TS-COMP-059
title: ridgunc dump prints a file read to a stage by the printer of its type, then its diagnostics, in time and memory that grow as its input
level: functional
covers: [FR-COMP-047, FR-COMP-041]
status: automated
automated_in:
  - tests/runtime/run-dump.sh
  - src/test/ridgun/test parser.ridgun
  - src/test/ridgun/test declare.ridgun
---
# TS-COMP-059 — ridgunc dump prints a file read to a stage

Step 1 of `docs/compiler/design/08-migration.md` (TASK-0183) and 01 §7 T1: `ridgunc dump --stage N
FILE` reads the file to stage N, prints it by the printer of that stage's type and then its
diagnostics, sorted by file, place and words, once (02, the driver, points 1 and 2). Stage 2 prints S in
the dump of `front/read/dump`, each node followed by the bytes of its span and the file by the
places of its comments. It is the only path to a stage under work (08 principle 3).

## Preconditions / fixtures
- `bin/ridgunc`; run `sh tests/runtime/run-dump.sh` from the repository root (the gate runs it as
  the group `dump`).

## Steps / inputs
Small files written by the script, each with the output and status it must give; the sources of
`front/read`; files of n lines, five to an item, at n = 10 000, 20 000 and 30 000.

## Expected results (map to acceptance criteria)
| AC | Aspect | Check | Expected |
|---|---|---|---|
| AC-1 | result | a clause with an index and a comment | each node followed by `@from-to`; the line `-- comments` with the place of the comment; status 0 |
| AC-2 | result | e41, e42 of `test parser`: the dump with places of a clause, an index, a signature with its slots and types, a text with code | the places are the bytes of each span |
| AC-3 | neighbours | a file with no comment | the line `-- comments` alone |
| AC-4 | errors | a group never closed | the tree, then `syntax error at FILE:1:8: ...`; status 1 |
| AC-5 | errors | `--stage 9` | refused, with the stages that have a dump; status 2 |
| AC-6 | errors | no `--stage` | refused with the form of the command; status 2 |
| AC-7 | context | every source of `front/read` | status 0 |
| AC-8 | speed | 10 000, 20 000, 30 000 lines | 10 000 lines more give as many items more; the instructions at n, 2n and 3n grow by two steps, the second under 1.2 times the first and the first at least 500 000 000 (tests/runtime/growth.sh, ASSUMPTIONS A35), n = 4 000 |
| AC-9 | memory | the peak resident memory | the peak at n, 2n and 3n grows by two steps, the second under 1.2 times the first and the first at least 4 096 KB (growth.sh), n = 20 000 |
| AC-10 | result | `dump --stage 3b` of an entry that imports a module | the rows of both files, each with its number, module, owner, facts, what is written and its place, in the order of the graph; status 0 |
| AC-11 | neighbours | the same dump | row 0 is the module of the built-ins and no row of the prelude stands before the rows of the built-ins |
| AC-12 | errors | a type declared twice, at stage 3b | the diagnostic at the second (line and column) with a note at the first, no row for the second; status 1 |
| AC-13 | errors | a file that is not there; a stage with no dump | `the file is not there`, status 2; the refusal names the stages `2, 3b`, status 2 |
| AC-14 | context, speed, memory | every source of `front/meaning`; 4 000 to 12 000 and 20 000 to 60 000 lines | status 0; the instructions and the peak of stage 3b grow by two steps, as AC-8 and AC-9 |
| AC-15 | result | `dump --stage 3c` of an entry that imports a module; `dump --stage 3b` of the same | the scope of the section of the entry: its own module, the module it imports, the prelude and the built-ins, the words of its modules; each row of 3b with its section, then the sections with their imports; the refusal names the stages that have a dump |
| AC-16 | result | `dump --stage 3d` of an entry that imports a module | the signature of each row of the two files: its template with a hole for each parameter, its types, the type each constructor belongs to; the refusal names the stages `2, 3b, 3c, 3d` (TS-COMP-065 AC-8) |
| AC-17 | neighbours | `dump --stage repr` of a program of one line, and `src/main/runtime/core/repr.ll` | the same bytes: the runtime is built with the numbers and the forms of constructors the compiler writes a program with. A type added to the registry and not to the file gave a runtime that names its constructors by other numbers, and no group read the two together |

Not covered here: the dumps of the stages after 2 (each step of 08 adds its row to `stage dumps`);
the targets (the command prints text, built on the host); `ridgunc lint` (TS-COMP-060).
