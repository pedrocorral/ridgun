---
id: ADR-0047
title: The compiler is a line of stages, each with its own data; a name is a number; a fact has one home
status: accepted
date: 2026-12-13
supersedes: []
affects:
  - ADR-0009
  - ADR-0015
  - ADR-0029
  - ADR-0031
  - ADR-0032
  - ADR-0033
  - ADR-0042
  - ADR-0043
  - ADR-0045
  - ADR-0046
  - docs/compiler/design/
  - src/main/ridgun/lib/
---
# ADR-0047 — The compiler is a line of stages, each with its own data

## Context
The audit of the sources at 1.1.68.18 (`docs/compiler/design/00-audit.md`) found that almost every
known fault comes from twelve causes, and that the first four are of data:
1. one tree type (`RExpr`, 32 constructors, 41 kinds of form) is made by the parser and rewritten in
   place by every later pass;
2. a name is a text (`__U__`, `module.name`, `__user__`, `_idembody`, `__rg_lambda_k`), down to run
   time, where a function value is the text of its name;
3. a type is a text in the tree, with two more representations beside it;
4. the checker computes a type for every expression and keeps none; the lowering gets facts keyed by
   the names of variables.

Accepted decisions already asked for the cure of parts of this (ADR-0009, ADR-0029, ADR-0032,
ADR-0033, ADR-0042, ADR-0043). Each was carried out as far as the one tree allowed, and each left
"later steps". ADR-0046 shows the mechanism: the clean form of its decision, a field on the
declaration, was refused because the declaration "is matched in 126 places", so the fact stayed in the
spelling of a name. While the right change costs 126 edits and the wrong one costs two functions, the
wrong one is chosen, by people and by agents alike.

## Options
1. **Go on repairing by finding.** Each fault, and each "rule written twice" (FINDINGS E1–E38), gets
   its repair. Not chosen: it is what produced the present state; the causes stay, so the findings
   do not end. About 280 tests of a text against a literal and 830 calls that cut a text are the
   measure of how far it went.
2. **Write a new compiler beside this one and switch at the end.** Not chosen: nothing ships until
   the end; two compilers must be kept alive for the whole time; a fault found late has no stage to
   be found in. The compiler builds itself, so a break of the old one stops the work on the new one.
3. **Replace stage by stage, behind adapters, on a fixed design of the data.** Chosen. The design
   fixes the types first; each stage is rewritten from its algorithm; an adapter from the new type to
   the old one keeps one pipeline shipping; the adapter is deleted when the next stage is done.
4. **Keep the one tree and add a type slot and a symbol slot to its nodes.** Not chosen: it cures
   causes 3 and 4 in part and leaves 1 and 2; every pass would still have to know which nodes of
   other stages it may meet, and the cover check could not list the places a new node touches.

## Decision
1. **A line of stages.** The compiler is eleven stages in a line (`02-architecture.md`). A stage is a
   function from one type to the next, without input or output. A folder imports only `common/` and
   the folders before it. The driver alone sequences stages, prints, reads and writes files, runs
   tools, and owns the cache and the parallel build.
2. **Five trees.** S (what is written), N (names read, no sugar), T (a type on every node), M
   (functions in normal form with join points), L (machine words, structured control), as given in
   `03-data.md`. A node of one stage never appears in the type of another.
3. **Identity is a number.** From stage 3 on, every declared thing is a `Sym` and every local a
   `Local`. Text is data at three edges only: the source, the messages, the names in the output file.
   A fact about a declaration is a field of its symbol; a built-in is a symbol whose body is a row of
   the registry.
4. **A type is parsed once**, into one `Type`, at stage 3. No stage holds or compares a type as text.
5. **One inference gives the typed tree** (`05-check.md`). The lowering reads types from nodes and
   receives no fact keyed by a name.
6. **One pass owns memory** (`06-middle.md`): every copy, move, borrow, drop and reuse is written by
   it, from liveness on M.
7. **One selection table, one assembler, one object** (`07-back.md`). A size is the length of encoded
   bytes; an address is computed once, by the linker of objects; a target is listed only when its
   runtime is built for it.
8. **The seven laws of `docs/compiler/design/STONE.md` bind every change** to the compiler from the
   day this is accepted. `01-rules.md` spells them out with their checks (`ridgunc lint`, the cover
   check, the ratchets in the gate). (Amended by the owner's order on 2026-12-13: the laws were
   gathered in the stone; the limits on the size of a function, of its parameters and of a file were
   removed, because what makes the design good is how its parts are joined, made general and reused:
   laws VI and VII, made concrete in `09-composition.md`.)
9. **The order of work is `08-migration.md`**: steps 0–6, one pipeline at all times, each step closed
   by the comparison run, the fixed point and the gate.

The language does not change. Every FR and the ADRs about the language (0020, 0021, 0024, 0025, 0028,
0031, 0036, 0039, 0040, 0041, 0044) stand as they are; this decision says with which data and which
algorithms they are implemented.

## Consequences
- ADR-0009 and ADR-0029 are completed by decision 5; ADR-0033 by decision 3; ADR-0032 by decision 7;
  ADR-0042 and ADR-0043 hold by construction (an error and a form are nodes of typed trees).
  Each is marked done only when the functions of its inventory are absent from the sources.
- ADR-0045 is the layout of decision 1, with `driver/` and `back/lir/` added and the rule on imports
  enforced.
- ADR-0046 is superseded when step 2 of the migration ends: a part of a function is a field of its
  symbol, and `part name` / `fn role` have nothing left to spell or read. Until then it stands.
- ADR-0015 rule 1 is implemented in the driver or replaced: an open point for the owner.
- The requirements need three answers before the steps that depend on them (`08-migration.md`, open
  points 1–3): the column rule for blocks (FR-COMP-041), the text of FR-COMP-002 against what is
  built, and which targets stay in the table without a runtime of their own.
- Cost: every hand-written file of `src/main/ridgun/lib` is replaced or deleted over the steps. During
  the migration the adapters hold the old spellings in one place each. The documents of
  `docs/compiler/*.md` (one for each source file) are rewritten at step 6.
- What is gained is measured by the ratchets of `01-rules.md` §9 reaching their goals, and by the
  classes of fault that the types make impossible (`03-data.md` §10).
