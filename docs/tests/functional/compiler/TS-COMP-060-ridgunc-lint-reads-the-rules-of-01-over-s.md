---
id: TS-COMP-060
title: ridgunc lint reads the rules the compiler keeps for its own code over S, and says what breaks each at its place, in time and memory that grow as its input
level: functional
covers: [FR-COMP-047]
status: automated
automated_in:
  - src/test/ridgun/test lint.ridgun
  - tests/runtime/run-lint.sh
---
# TS-COMP-060 — ridgunc lint reads the rules of 01 §9 over S

Step 1 of `docs/compiler/design/08-migration.md` (TASK-0183) and 01 §9: `ridgunc lint --root DIR
FILES` reads the files to S (driver/lints), reads the rules over them (tools/lint) and prints what
breaks each as a diagnostic, `breaks rule <rule> at FILE:LINE:COLUMN: …`, sorted by file and place.
From 1.1.68.44: S1 (the line of the folders, the cycles of modules) and S2 (what acts on the world
outside driver/); from 1.1.68.45 F5 (names that say no thing, ASSUMPTIONS A29); from 1.1.68.46 F6 (values no clause
reads, A30); from 1.1.68.47 F7 (trees walked, A31), A3 (lists built forwards, A32) and D8 (no program
as text, A33); from 1.1.68.55 F3 (imports between the levels, A34; FINDINGS E76); from 1.1.68.175 L7
(functions no program reaches, law 7 of STONE, A212; FINDINGS E729). ASSUMPTIONS A28 gives the form.

## Preconditions / fixtures
- `bin/ridgunc`; run `sh tests/runtime/run-lint.sh` from the repository root (the gate runs it as
  the group `lint`).

## Steps / inputs
The unit checks give files, each with its place and source, and the findings they must give. The
runtime script reads the compiler, a small tree with an import to the right, a line without `--root`,
and files of n lines, five to an item, each item with a call that acts, at n = 10 000, 20 000 and
30 000.

## Expected results (map to acceptance criteria)
| AC | Aspect | Check | Expected |
|---|---|---|---|
| AC-1 | result | e1 to e3: an import to the right of the line; a stage that imports tools/; tools/ that imports a stage | S1, at the import, with the folders the file may import |
| AC-2 | result | e5: a file of the library in no folder | S1, at the file |
| AC-3 | result | e6, e7: a cycle of two modules; a module that imports itself | S1 once, at an import of the first module, naming the modules by number |
| AC-4 | neighbours | e4, e8: imports to the left, of common/, inside the folder, of no folder; no cycle; a file outside the library | nothing |
| AC-5 | result | e9, e12 to e14: a system built-in, a call after `->`, the network inside a group in a clause of a signature, `echo` | S2, at the first word of the call |
| AC-6 | neighbours | e10, e11, e15: a call in driver/; `x86 blob echo`; `sys os`; a file outside the library | nothing |
| AC-7 | errors | e16 to e20: the place of a file under the root, with and without its last `/`, a folder module, outside the root, not a source | the words of the place, or none |
| AC-8 | targets | the unit checks | pass on x86_64-linux (LLVM) and x86_64-elf (the pure encoder) |
| AC-9 | context | the compiler, `src/main/ridgun/lib` and `ridgunc/main.ridgun` | no finding in the files 08 writes; no S1 against the line and no S2; what is still counted (F3, A3, D8) at most its line in the script |
| AC-10 | errors | a tree with an import to the right; no `--root` | status 1 and the line `breaks rule S1 at lib/front/check/a.ridgun:2:1: …`; status 2 and the form of the command |
| AC-11 | speed | 10 000, 20 000, 30 000 lines | 10 000 lines more give as many findings more; the instructions at n, 2n and 3n grow by two steps, the second under 1.2 times the first and the first at least 500 000 000 (tests/runtime/growth.sh, ASSUMPTIONS A35), n = 2 000 |
| AC-13 | result | e21 to e23, e25: a name that begins with `finish`, ends with `more`, ends with one digit; a file outside the library | F5, at the signature, naming the name and the word |
| AC-14 | neighbours | e24: `fnv1a 32`, `step count`, `finished`, an operator | nothing |
| AC-15 | result | e26, e28, e30: a value no clause reads; a place every clause leaves with `_`; a clause at the level of the file | F6, at the signature, with the number of the hole |
| AC-16 | neighbours | e27, e29: a place one clause matches and another reads; a head that does not line up; a value read in the code of a text | nothing |
| AC-17 | result | e31, e32, e34, e36: three kinds matched in clauses, then in options, with no walk; `xs :: [n]` in a call of the function itself; a text of 201 characters | F7, A3, D8, each at its place |
| AC-18 | neighbours | e33, e35, e37: every kind; a walk called; `[n] :: xs`; the call of another function; 200 characters; a table | nothing |
| AC-19 | result, neighbours | e38, e39: a part of level 1 that imports a file of level 2; level 1 that imports level 1, level 2 that imports level 2 | F3 at the import; nothing |
| AC-20 | result, neighbours | e40 to e43: two functions that call only one another; a function named as a longer one starts; a library given without a program; a function given as a value, one called after `or`, a walk of a tree, one called by a function whose name starts with a hole | L7 at each of the first three functions; nothing for the rest |
| AC-21 | result | e44: a call that acts after `or` | S2 at the call |
| AC-22 | context | the compiler, given with `ridgunc` and `stable` | no function that no program reaches (L7 0) |
| AC-12 | memory | the peak resident memory | the peak at n, 2n and 3n grows by two steps, the second under 1.2 times the first and the first at least 4 096 KB (growth.sh), n = 20 000 |

Not covered here: none of the rules of 01 §9 (rows of the lint still to write, TASK-0183); the
second half of S1, entries offered by `export` (no file has one, A28).
