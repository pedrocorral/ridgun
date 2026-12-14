---
id: TS-COMP-057
title: The parser of stage 2 reads the laid-out tokens of a file to S, the surface tree, in one pass, with one diagnostic for each fault
level: functional
covers: [FR-COMP-047, FR-COMP-041, FR-COMP-048, FR-COMP-007, FR-COMP-039]
status: automated
automated_in:
  - src/test/ridgun/test parser.ridgun
  - tests/runtime/run-parser.sh
  - tests/runtime/reading-stage.sh
  - tests/runtime/reading-decided.txt
---
# TS-COMP-057 — The parser reads the tokens of a file to S

Step 1 of `docs/compiler/design/08-migration.md` (TASK-0180, TASK-0181) and 04 stage 2: the tokens
of one file, laid out by stage 1b, to S (`front/read/surface`), by the rules of `front/read/parser`
on the cursor of `front/read/cursor`. No name is known: a row keeps its atoms side by side, and a
list of `|` options is one node. The reader in use stays beside it until step 2 (TASK-0172).

## Preconditions / fixtures
- `bin/ridgunc`; run `sh tests/runtime/run-parser.sh` from the repository root (the gate runs it as
  the group `parser`).

## Steps / inputs
The unit checks are sources written by hand, each with S in a short form: the dump of
`front/read/dump` (its header gives it: an item in `{ }`, a row in `( )`, a type in `< >`, a block
`B[ ]`, options `A[ ]`, `||` lines `P[ ]`, an error `!`), the form the printer's round trip
compares too (TS-COMP-058). The fault checks give the words of the
diagnostic and their count. The comparison run parses each source of the compiler and of the
suites (`files` mode). The speed run takes a number n and reads a file of n lines; `deep` and n read a call nested n deep and a chain of n `::`.

## Expected results (map to acceptance criteria)
| AC | Aspect | Check | Expected |
|---|---|---|---|
| AC-1 | result | e1, e2, e3: a signature and its clauses; an operator; a mark as its name | the words, the marks and the types of the slots; the clauses nested in the signature |
| AC-2 | result | e4: a signature written without its kind word | read as a signature, since `=>` comes before `=` |
| AC-3 | result | e5, e6, e7: variants on two lines; fields on one line; fields on the lines after `=` | one part for each variant or field |
| AC-4 | result | e8, e9: opaque and expand, a parameter; module, imports with and without `as`, export | each item with what it names |
| AC-5 | result | e10, e11: every form of a type; a list of two types, a list of a tuple | a name, a name with its module, a list, a tuple, a group, a function, a shape, a rest, the unit |
| AC-6 | result | e12, e13: every literal, a text with code inside a text; a tuple, a list, a lambda, a mask, an index | each atom with its span |
| AC-7 | result | e14, e15: guards after `=`; alternatives after `->` | one `SArms` node each (ASSUMPTIONS A16) |
| AC-8 | result | e16: a bind of two names, `\|\|` lines, `mut`, an update | `a, b = e` binds a tuple; the `\|\|` lines are one node; `with f = v` sets fields |
| AC-9 | result | e17, e31: a quota and its block; a quota inside a row | `with … do` and its body (FR-COMP-007) |
| AC-10 | result | e18, e19: the variants of `arch`; options inside a lambda inside a group | the options in the body of the lambda, a block (FR-COMP-048 point 6) |
| AC-11 | neighbours | e20, e13: `with` that is no update; `type` as a word of a name; `e [i]` beside `e[i]` | a word; a clause; a list beside a word against an index |
| AC-12 | result | e31: `mut` before a field, a field without `:`, `(=> Int)`, clauses whose names start with `opaque type` and `import` | the words before the field and whether `:` is written; a function of no parameter; clauses, since `=` comes first |
| AC-12b | result | e34: `fn :: fnv1a 32 String => Int` and its clause | a number is a word of the name; in the clause, a literal of the row |
| AC-12c | result | e35: `(acc x => x)` and `(a, b => a)` | the parameters of a lambda as written: one row of two, or two rows (one tuple parameter for stage 4) |
| AC-12d | result | e36: `with k (y ->` and a block of options, `) do` and its block | a quota: the next element of a part opened inside its words leaves the depth as it is (FINDINGS E67) |
| AC-12e | result | e37: `f (a, b) [c] m[i]` | `fold tree` meets 14 nodes: the row, each atom, each group and the row of each of its parts |
| AC-12f | result | e38: a lambda, a text with code, an update, a list with an option | the leaves in the order of evaluation: parameters before the body, the code of a text, the base of an update before its values, the head of an option before its body |
| AC-12g | result | e39, e40: `map kids` with the identity on every kind of node; with a function that gives a word | the node printed the same; each child replaced |
| AC-19c | speed, memory | `walk` mode: `fold tree` over n lines and a call nested n deep | linear time and memory at 10 000, 20 000 and 30 000; no limit of depth |
| AC-13 | errors | e21–e24, e27: a token that cannot stand among the slots, start a type, a variant, an expression, a declaration | one diagnostic in the words of FR-COMP-041 point 11, at the token |
| AC-14 | errors | e25, e26: a clause with no `=`; the item after it | the diagnostic, and the next item read |
| AC-15 | errors | e28: a token after the end of a clause | the diagnostic names the end of the clause |
| AC-16 | errors | e29, e30: an empty file; a right file | no item; no diagnostic |
| AC-16b | errors | e33: a text whose code is never closed (`"{\"a\":"`) | the three diagnostics of the lexer (an unknown character, the text and its code not closed) and none of the parser: one fault is not said twice (FINDINGS E65) |
| AC-17 | targets | the unit checks | pass on x86_64-linux (LLVM) and x86_64-elf (the pure encoder) |
| AC-18 | result | the comparison run: every source of the compiler and of the suites but the cases written not to build, in groups of 100 paths | no diagnostic, and every group read; with no library in `.stable/deps` the run fails rather than read none |
| AC-18b | context | the comparison run reads the libraries of `.stable/deps`, as other projects get them; e32: a program with agents | no diagnostic but the decided ones of `tests/runtime/reading-decided.txt`, each named (E65); a block of binds and calls |
| AC-19 | speed | 10 000, 20 000 and 30 000 lines of items, rows, texts and options (lexer, layout, parser) | 10 000 lines more give as many items more; the instructions at n, 2n and 3n grow by two steps, the second under 1.2 times the first and the first at least 500 000 000 (tests/runtime/growth.sh, ASSUMPTIONS A35), n = 5 000 |
| AC-19b | speed, memory | a call nested n deep and a chain of n `::` in a row, n = 10 000, 20 000, 30 000 (`deep`) | the depth n read back; the instructions at n, 2n and 3n grow by two steps, the second under 1.2 times the first and the first at least 500 000 000 (tests/runtime/growth.sh, ASSUMPTIONS A35), n = 5 000; the peak at n, 2n and 3n grows by two steps, the second under 1.2 times the first and the first at least 4 096 KB (growth.sh), n = 20 000 |
| AC-20 | memory | peak resident memory at n, 2n and 3n | the peak at n, 2n and 3n grows by two steps, the second under 1.2 times the first and the first at least 4 096 KB (growth.sh), n = 20 000 |
| AC-21 | result, errors | e44: `idem ::`; e45, e46: `fnn ::` with a clause under it, then `fn ::`; e47, e48: `agent ::` after an item; e49: `module ::` | the kind of a signature is a `SigKind` read from `sig kinds` (`idem` kept, e18 `arch`, e4 none); a word before `::` that writes no kind is one diagnostic naming the four kinds, at the byte where the word starts (a span of no bytes, as `hand span` gives every diagnostic of the parser), the item skipped with its part and the next item read; `module ::` stays a module line (E91) |
- AC-22: `export` reads the path it names as an import does: a word, a path with `/`, a text; a path that ends with no name is said at its end (test parser e9, e50; 1.1.68.67).

Not covered here: the reading of names (stage 4); declare (stage 3); the printer of S (TS-COMP-058,
TASK-0182); the reader in use, which the suites cover as before; the lexer (TS-COMP-055) and the
layout (TS-COMP-056).
