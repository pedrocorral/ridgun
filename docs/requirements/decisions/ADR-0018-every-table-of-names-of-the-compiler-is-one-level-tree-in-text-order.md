---
id: ADR-0018
title: Every table of names of the compiler is one map, a level tree in the order of the texts
status: accepted
date: 2026-11-25
supersedes: []
affects:
  - src/main/ridgun/lib/common/names.ridgun
  - src/main/ridgun/lib/front/read/parser.ridgun
  - src/main/ridgun/lib/front/check/typecheck.ridgun
  - src/main/ridgun/lib/front/check/analyzer.ridgun
  - src/main/ridgun/lib/middle/lower/compiler.ridgun
  - src/main/ridgun/lib/back/gen/llvm.ridgun
  - docs/compiler/names.md
---
# ADR-0018 — Every table of names of the compiler is one map, a level tree in the order of the texts

## Context
The compiler keeps many tables by name: sets of names, name to text, name to number, the types of a name, the summaries and the signatures of functions, the references of a function, the words of the arities. Up to 1.0.79 they were nine search trees, each with its own copy of the search, and none was kept level.

A tree that is not kept level is fast only when the names arrive spread over its order. So each version looked for an order that spreads them, and each such order failed for some family of names:

| Version | Order of the names | How it failed |
|---|---|---|
| up to 1.0.66 | a number made of four characters and the length | names alike had the same number: 3 000 functions `step<n>` took 2.1 s to lower |
| 1.0.67 | SipHash of the name, computed at every node of every search | a third of the instructions of a type check |
| 1.0.68 | the texts compared from their last character, by a function written in Ridgun | each comparison held and gave back both texts: a fifth of the instructions of a check of a test of Vonkeep |
| 1.0.79 | a number of the name kept in the node | its own tests found two faults before the install: a number made of a part of the name gave long names alike the same number (4 000 of them: 15 s of parse); a number that grows with the name put names that come in order in a row (4 000 `calc s<n>`: 7.6 s against 1.4 s) |

The defect was the same each time: the speed depended on the names of the program.

## Options considered
1. **One generic map, a tree kept level (AVL), in the order of the texts.** A search or an addition takes log(n) steps for any names in any order. An addition gives a new map and the one before stays as it was. A walk gives the names in the order of their texts.
2. **The same tree, with a number of the name before its text in the order** (identity by a hash, the text only when two numbers are equal). Proposed first, on the belief that comparing numbers is cheaper than comparing texts.
3. **A table of names**: each name gets the next whole number when it is first read, and the compiler works with numbers. The number of a name then depends on what was read before it: a new function changes the numbers of the others, which 1.0.78 removed from the IR on purpose (a function keeps its part of the IR when another one is added). In a language without shared state the table must also be passed through every function of the lexer and the parser.
4. **A hash table on tensors**, as `hashmap` of the libs: written in place, one step for a read. The compiler cannot import the one of the libs (the libs are built with the compiler). A table written in place cannot be kept for one scope and grown for another: every such use would copy it.

## Decision
Option 1. `names.ridgun` has `RNameMap V`; the nine trees are that type, and the words of the sets and maps (`str set has`, `str map get`, ...) are each one line over it.

Why not option 2, by experiment (2026-11-25, on the source of 1.0.80 before the number was removed). Three compilers were built that differ only in the number of a name: (a) SipHash-1-3 of the name, (b) SipHash with another key, (c) the same number for every name, so that only the text orders them. All three build the same compiler, byte for byte: no result depends on the order. On a test program of Vonkeep (`test_db`), two runs each: parse 1.60 and 1.65 s with (a), 1.54 and 1.55 s with (c); the other phases equal. The number costs a pass over the name for each search and buys nothing in a level tree, where a search compares about log2(n) names with a builtin that does not hold them. So the number is not there: less code, no collisions to reason about, and a walk in an order that means something.

Why not option 3: the numbers would depend on the order of reading, and the table would be a parameter of every pass.

Why not option 4: no evidence that it pays for a second structure with a rule of use. It is not ruled out: a table that is finished and only read could be a second representation behind the same words, inside `names.ridgun`. It has not been measured.

## Consequences
- The time of a table does not depend on the names of the program. `tests/runtime/run-parse-time.sh` holds the two families that broke 1.0.79; `src/test/ridgun/test names.ridgun` holds the shape (100 000 names in order and backwards: height 24 at most), the walk, and that a map kept before an addition does not change.
- `put first` of a name the map has gives the same map with no new node: the set of the words of a function gets the same word many times.
- Speed against 1.0.79 on `test_db`: parse 1.51 to 1.48 s, typecheck the same, lower 1.45 to 1.41 s. The gain is the guarantee and 77 lines fewer, not the time.
- A walk of a set of names is in the order of the texts. Code that needs the order of the program must keep that order itself (as `arities for wset` does with the place of each entry).
- Requirements to update: none (no behaviour of the language changes). Docs: `docs/compiler/names.md` and the rows of the functions that changed.

## Notes
- 1.1.50 (2026-12-12, FINDINGS A144): the decision covers every collection the compiler asks by name
  whose size the program sets, not only the nine trees of 1.0.80. Up to 1.1.49 the scopes of the
  checker stayed lists: the signatures of the names a function uses, its locals, the bindings of the
  program while its types are registered. So were many sets of names of the other passes (the names
  of a block, the names seen, the names to keep). A lookup walked the list, and a function that names
  n things cost n times n: 1600 types matched by one function took 2 984 ms to check, 800 took 675 ms.
  The rule, as written in the decision: a set or a map by name is an `RNameMap` (a set is
  `RNameMap Bool`). A list stays only where it is walked in order and never asked by name. A literal
  list written in the compiler (keywords, character codes) is a constant of the compiler, not a table
  of the program, and stays. A scope keeps for each name its bindings, the last first, so the first
  binding of a name is the one a list walk found before. A table that a pass needs in the order of the
  program keeps that order beside the map (as `arities for wset` does).
  Not chosen: keeping the lists and making only the slow functions use maps. The cost is in the shape,
  not in a function: each list asked by name grows with some part of the program, and the next program
  with a large block or many types would find the next one.
- 1.1.51 (2026-12-12, FINDINGS A144): the rule applied to every pass, not only the checker. The
  lowering (`compiler.ridgun`: the locals of a function and the names in scope, the inline tables, the
  units of `arch ::` and `idem ::`, the types copied with a tensor), the parser (the free locals of a
  lambda, the arities of the normaliser, the collisions, the aliases, the merge of types and
  functions), the analyzer, the inference, the fuse pass and `stable` ask a map or a set by name.
  - One place for each word of a set, in `names.ridgun`: `name set has`, `name set add`,
    `name set of` (a set made from a list), `name set union`, `name set meets`, `any name in`,
    `all names in`, `name places` (the first place of each name of a list) and `RNameSeq` (names in
    the order they came, each once, with their set). Up to 1.1.50 the parser had the set, and the
    checker, the alternatives, the fuse pass and the lowering each wrote their own copy: four copies
    of the set made from a list, three of the places, two of the names in order (with their
    arguments in two orders), four of "a name of the list is in the set".
  - A list stays where the rule keeps it, and each pass says which in its inventory: a list the
    compiler bounds (the features of an `arch ::` variant, at most 3; the masks of a profile, at most
    8; the tables of the processor operations), a list keyed by a number or a place, a list walked in
    order and never asked by name, a question asked once of a list just made.
  Not chosen: a set type of its own beside `RNameMap`. A set is the map of each name to True; a
  second tree would be the tenth copy of the search that 1.0.80 made one.
- 1.1.68.51 (2026-12-14, FINDINGS E72, E73): two collections the rule kept as lists grew with the
  program, each walked for every name or every unit. The tiers of a module (its own module, its
  direct imports, what they offer) were lists, and each name of its bodies asked every module of a
  tier whether it declares the name: a file that imports n modules and says their n names cost
  n × n. The selection of a profile of an `arch ::` unit was a list keyed by the number of every
  operation of the program, made for each unit: n operations cost n × n. A list keyed by a number
  stays only when what one item reaches bounds its length, not the program.
  - The tiers are sets with their count (`RNameSet` in `names.ridgun`: the map of names to True and
    the number of its names, not a second tree). The modules that declare each name are a map made
    once (`decl mods of names`). A tier and the modules that declare a name meet by a walk of the
    smaller set (`tier mods to ask`).
  - The selection holds the operations the unit reaches, by their number (`KeyMap Int CpuChoice`).
  Not chosen: walking always the tier, or always the modules that declare the name. Each gives one
  of the two shapes n × n: a file that imports n modules and says their names, or n modules that
  each declare a name and say it (tests/runtime/run-module-names.sh).

