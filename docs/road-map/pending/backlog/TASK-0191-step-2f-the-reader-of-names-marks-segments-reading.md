---
id: TASK-0191
title: Step 2f: the reader of names: marks, segments, readings; the golden tests
status: pending             # pending | going-on | blocked | completed
created: 2026-12-14
completed:
requirements: [FR-COMP-014, FR-COMP-032, FR-COMP-047]
tests: [TS-COMP-066]
security: []                # VUL-* to address
context_files: [docs/compiler/design/STONE.md, docs/compiler/design/03-data.md, docs/compiler/design/04-front.md, docs/compiler/design/10-compose-names.md, docs/compiler/design/form/stage4.ridgun]
scope: [src/main/ridgun/lib/front/meaning/reader.ridgun, src/main/ridgun/lib/front/meaning/compose.ridgun, src/test/ridgun/]
parent: TASK-0172
owner:                      # the seat that holds it (agent-001 ...), signed by aix task start
claimed:
claimed_by:                 # tool user@host behind the seat at that moment (stays after the seat is released)
policy:                     # a cycle for this task only (hotfix, release, ...); empty = the project's (aix policy)
---
# TASK-0191 — Step 2f: the reader of names: marks, segments, readings; the golden tests

## Goal (one sentence)
Stage 4, reading one row (04, 10): cut at the marks, classify the items, the readings from the trie, the one with most words wins, two of the same words an ambiguity, the head resolved by the tiers, the operands read after; the examples of ADR-0031 and FR-COMP-014 are its golden tests.
## Plan
- [ ] `cut at marks`, `classify`, `best reading`, `operator callee`, `pipe form` (the one home of FR-COMP-014 point 3), `statement form`, `apply` (10 §6), each with its tests
- [ ] The combiners of 10 §5 as `front/meaning/compose`, the knots expressions, patterns, mark trees
- [ ] A module word in front of a segment chooses the trie of that module (ADR-0028)
- [ ] The golden tests: every example of ADR-0031 and FR-COMP-014, each from the sentence of 10 §1 and the data of the templates; one that cannot be derived goes to the owner as a question, not a clause
- [ ] Growth: rows of n items, templates of k slots (n × k), nothing grows with the number of declarations
## Progress log (append-only, newest last)
- 2026-12-14: created by splitting TASK-0172 (08 step 2) into tasks of a day.
- 2026-12-14 (1.1.68.70): the table of operators, one list of rows (spelling, mark or word, level, join) in common/builtins; the lexer's marks and the reader in use (`mark level`, `mark prefix`) read it. The word operators of docs/lang/spec.md meet the cut at marks of 04 and 10 by A77 (FINDINGS E102).
- 2026-12-14 (1.1.68.71): each operator of the table is a row of the registry by its template; an operator's template, built-in or an overload, is below a second root of the trie, where no reading of a name starts (A78); the reader finds it there (`operator ends`). The peak of run-scope's E66 shape is measured from n = 1 500 (E103).
- 2026-12-15 (1.1.68.72): the leaves `cut at marks`, `pipe pieces` and `join operators` (front/meaning/reader), with test reader and run-reader.sh (TS-COMP-066); the levels are used after the runs are read (A79).
- 2026-12-15 (1.1.68.73): front/meaning/locals (each word by the place that binds it); the leaves `classify`, `best reading` (ties that read otherwise are said, A80) and `operator callee`; `Piece` renamed `RowPiece` (sigs has `Piece`), the head is `Lead` (sigs has `Head`).
- 2026-12-15 (1.1.68.74): the leaves `pipe form` (FR-COMP-014 point 3, by `takes subject`: the modules below each node of the trie), `statement form` (`EndsInPipe`, A81) and `apply`; run-sigs measures its peak from n = 2 000 (E103).
- 2026-12-15 (1.1.68.75): the combiners of stage 4 (front/meaning/compose: rows, pipes, runs, segments read left to right, operators joined), tested by src/test/ridgun/test reader compose.ridgun; a name written whole fills a hole only after the first item (A82); `readings from` takes the first item apart, so a chain of n names costs n, not n² (300 MB at 4 000 names before, 59 MB at 8 000 after). The module word (ADR-0028 rules 4 to 7, A83); the constructor of a record (3b, A84); the trie of the names apart from the types (3d, A85); a minus written against a number is its sign (A86). A context check reads every clause of front/meaning, front/read and common: no internal error; the diagnostics left are at names of the old compiler (FINDINGS E105). E104: a call of a function value of two arguments compares names one by one (design 06 replaces it).
- 2026-12-15 (1.1.68.76): a name written whole with its operands open is the function as a value (A87, closes A59); A58 closed (the negation is the prefix operator of the table). The golden examples of ADR-0031 and FR-COMP-014 (test reader compose e10, e11) read as design 10 derives them; five written otherwise in those texts are A88, for the owner.
- 2026-12-15 (1.1.68.77): with no reading, the diagnostic names the templates whose words are all in the segment in another order (design 10 §6, A89), at the head and after a module word.
- 2026-12-15 (1.1.68.78): the context check reads the compiler as one program and every program of the suites (913 entries, 999 files, no internal error). Repaired what it found: a module the section does not see changed readings (E106, A90); a local was read as a name of one word (E107); ties of a local or name followed by the rest of a longer name go to the longer (A91, ADR-0031 rule 3); the placeholder of a pipe (A92). Owed: `echo` and `T...` (A58 reopened, 1.1.68.79); the tensor index forms (E108, TASK-0192).
- 2026-12-15 (1.1.68.79): a hole of kind `Rest` (design 10 §3): `T...` at 3b and 3d, its edge in the trie, filled by the operands to the end of the run; `echo` a row of the registry (`rest fn rows`). A58 closed, A93; the count of the rest is owed to stage 5. Context: 0 internal errors, no `echo` fault left (2 816 faults, all at their cause or owed to 2g).
- 2026-12-15 (1.1.68.80): `send_to` and `ask_to` are rows of the registry with their places (`send _ to _`), as written and as `send_through`; `ask <ag> <msg...>` a row whose last hole takes the rest (A94); the agents case group passes, 142 of 142. Also E109 (sizes of one peak of run-scope.sh) closed in .79; E112 (the peaks measured with transparent huge pages off, tests/runtime/nothp.py) closed in .80. What the context still reads to a fault that is not its cause is owed with its place: the width `e as T` (E110: N has no node for a type, the design gives it; then TASK-0192), the instructions `cpu` (E111, TASK-0194), the tensor index (E108, TASK-0192), and the bodies the builders make (2g). The other faults are at their cause: E105 (names that start with the word of a module the section sees), the cases that must not build.
## Files changed (keep current)
- src/main/ridgun/lib/common/builtins.ridgun (`operators`), src/main/ridgun/lib/front/read/rtree/parser.ridgun (`mark level`, `mark prefix` read it), src/test/ridgun/test common.ridgun (e38-e41)
- src/main/ridgun/lib/front/meaning/declare.ridgun (`registry operators`, `operator slots`, `is operator template`), template.ridgun (`names root`, `operators root`, `operator ends`), src/test/ridgun/test scope.ridgun (e19-e22), tests/runtime/run-scope.sh
- src/main/ridgun/lib/front/meaning/reader.ridgun, src/test/ridgun/test reader.ridgun, tests/runtime/run-reader.sh, docs/compiler/reader.md, TS-COMP-066
- src/main/ridgun/lib/front/meaning/locals.ridgun, docs/compiler/locals.md
## Verification performed (command → result, newest last)
- 1.1.68.70: fixed point; run-common, lexer, layout, parser, print, formatter, lint, ratchets ok; groups names 230/230, syntax 104/104, functions 108/108.
- 1.1.68.71: fixed point; run-declare, scope, sigs, dump, lint, ratchets ok.
- 1.1.68.72: fixed point; run-reader, lint, ratchets, dump ok.
- 1.1.68.73: fixed point; run-reader, lint, ratchets ok.
- 1.1.68.74: fixed point; run-reader, scope, sigs, declare, dump, lint, ratchets ok.
- 1.1.68.75: fixed point; run-reader (with the combiners), scope, sigs, declare, dump, lint, ratchets: see the commit.
## Exact next actions
1. Read the context files; then the first item of the plan.
## Decisions / open questions
- The design (docs/compiler/design) is the owner's: it is read and followed, never edited. Where it seems wrong, the case goes to FINDINGS.
- The measure of growth is the rule of tests/runtime/growth.sh (ASSUMPTIONS A35).
## Definition of done checklist
- [ ] Closed when: every row of every source of the suites and of the compiler reads to N, or to a Diag at its cause.
- [ ] Every new or moved function has its test at its stage (values in, values out)
- [ ] The compiler built by itself builds itself to the same bytes (fixed point)
- [ ] No ratchet of 01 §9 went up; the lines of the ratchets lowered where a count fell
- [ ] Installed (bin/ridgunc), committed (+0.0.0.1), docs/compiler/*.md say what is true
- [ ] Nothing of docs/compiler/design edited
