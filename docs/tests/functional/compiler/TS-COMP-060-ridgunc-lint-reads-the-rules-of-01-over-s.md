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
(functions no program reaches, law 7 of STONE, A212; FINDINGS E729); in 1.2.0 the rules of 09 §9 on how functions are composed: K2 (a
function that joins computes nothing, FINDINGS E992), K3 (a call goes down: no leaf calls a join, E993), K5 (no ring among the joins but
through a knot, E995) and K9 (an outcome is built and opened in common/compose only, E990). K5 and K9 are given what the design declares by `--design FILE`, a line
for each, which `tests/runtime/design_names.py ROOT --design` reads from the trees of the design at each run. ASSUMPTIONS A28 gives the form.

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
| AC-9 | context | the compiler, `src/main/ridgun/lib`, `ridgunc/main.ridgun` and `stable` | every finding is one that tests/known-lint.txt holds, by the rule, the folder and what it is of; every line of the list is found; no version of the list is longer than the one before, but by what a rule finds that this version is the first to ask. No finding is held by a number |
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
| AC-23 | result | e49 to e55: in the file of the joins of a stage, a clause and an option for what is not named, an operator, options with no value before them, a condition after a pattern, a number, a text, a function that calls none of its stage, several of these in one | K2 once at each function, with all that was found in it |
| AC-24 | neighbours | e47, e48, e56: a line, an each, a choose with every constructor named, the parts of a pair named by the only option, a name that holds `and` or a number; the same function in a file of leaves, in common/compose, outside the library | nothing |
| AC-25 | result, neighbours | e62, e63: a leaf that calls a join of its stage; a function of the same name in a file that is not imported | K3 at the leaf, naming both; nothing |
| AC-26 | result | e57, e59, e60: two joins that call one another; the same with a knot of another stage; a join that calls itself | K5 once a ring, at its first function, naming all of it |
| AC-27 | neighbours | e58, e61: a ring through a knot; a leaf that calls itself | nothing |
| AC-28 | result | e64 to e67: outside common/compose, the value of an outcome read by its name, what was said read by its name, an outcome built, one taken apart by a pattern | K9 at the function, naming the part or the type |
| AC-29 | neighbours | e68, e69: a longer name that begins with the name of a part; a file that does not import the outcomes | nothing |
| AC-30 | context | the compiler, with the knots of the design | as AC-9, for K2, K3, K5 and K9; the design gives at least one knot |
| AC-32 | result, errors | e84, e86, e87, e90, e91: a leaf two joins call; one the design lists as shared in another stage; a leaf that calls a leaf of another file; a function of a file of types that takes and gives none of them; a file of types that calls a leaf, a shared one too | K3 and K4, at the function, naming who calls it |
| AC-33 | neighbours | e83, e85, e88, e89: a leaf with one caller; one the design lists as shared, called by two joins and by a leaf; a folder with no joins | nothing |
| AC-37 | result, neighbours | e92, e93, e94, e187: a leaf one join calls twice; a word the registry gives a name, which is no call of the leaf of that name; that leaf called by its own name; a function of the prelude whose last word is the name of a function the file imports, which is no call of it | nothing; nothing; K3; nothing |
| AC-34 | result, neighbours | e183 to e186: one module name said in two folders; in two files of one folder, by a file with no module line, outside the library | K13 in both files; nothing |
| AC-35 | result, neighbours | e960, e961: a file `compose` in a folder that is no stage and in one that is | nothing; K2 |
| AC-36 | result, errors, neighbours | e970 to e972: the one text of a file a script made of its source; the same text in a file no script made; a file a script made that holds a second function | nothing; D8; D8 |
| AC-31 | errors | `--design` with a file that is not there | status 1 and the name of the file |
| AC-12 | memory | the peak resident memory | the peak at n, 2n and 3n grows by two steps, the second under 1.2 times the first and the first at least 4 096 KB (growth.sh), n = 20 000 |

Not covered here: none of the rules of 01 §9 (rows of the lint still to write, TASK-0183); the
second half of S1, entries offered by `export` (no file has one, A28); a value of a type that comes to a file by a function of a third file
whose signature does not name the type (K9); the second half of K3 (only the joins call a leaf) and K4, which
wait for the design to say which files hold types and which parts are shared (FINDINGS E993, E994).
