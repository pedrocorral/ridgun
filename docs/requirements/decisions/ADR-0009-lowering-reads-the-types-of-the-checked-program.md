---
id: ADR-0009
title: The lowering reads the types of the checked program; no fact strings, no run-time shape guesses
status: accepted
date: 2026-11-12
accepted: 2026-12-08
supersedes: []
affects: [FR-COMP-001, FR-COMP-009, FR-COMP-020, FR-COMP-022, src/main/ridgun/lib/front/check/typecheck.ridgun, src/main/ridgun/lib/middle/lower/compiler.ridgun, src/main/ridgun/lib/common/ast.ridgun, src/main/ridgun/lib/back/gen/llvm.ridgun, TASK-0082]
---
# ADR-0009 — The lowering reads the types of the checked program

## Context
The type checker computes a type for every expression and then throws it away. The lowering
(`compiler.ridgun`) works on the untyped AST. When it needs a type, it does one of three things:

1. It reads a **fact string** that the checker smuggles out as a fake type error,
   `TypeError ":tensor-elem:" "fn|key|kind"`, and looks the string up per function.
2. It reads a **mark** stored under a name-prefixed key in an integer map (`":stform:k:name"`,
   `"#g f"`, `"#fa f k"`…). These are derived from signature *strings*.
3. It **guesses at run time** from the value's shape, for example "is this a 2-tuple?". The guess
   fails because, at run time, a list of n elements also matches an n-tuple.

Each of the 2026-11-11/12 reports was patched in one of these three ways: RG-115 twice, a function
value that got the head of its list argument, and a record field read at another record's position
(1.0.8). Every new case adds another key format and fixes only the cases its author thought of.

The rule of this ADR (every new patch of this kind is listed here in the same commit) was not
followed from 1.0.8 to 1.1.25: the inventory was taken again on 2026-12-08 and has nine more rows
(11 to 19), and two that are not type questions (20, 21).

## Options considered
1. **Keep patching.** Fast per report. The fact channel and the marks grow with every case, and
   run-time guesses stay wrong whenever shapes coincide.
2. **Typed lowering.** The checker returns the program with a type on every expression and
   pattern, and the lowering reads those types. One change to the interface between
   `typecheck.ridgun` and `compiler.ridgun`, plus a rewrite of the places listed below.
3. **Tag every run-time value fully** (tuples apart from lists, records by type). Fixes the guesses
   but not the fact channel, and costs memory and time on every value.

## Decision
Option 2. The typed program SHALL give the lowering, for each expression, its resolved type: type
variables instantiated where the checker knows them, and lambdas with their inferred types. The
lowering SHALL decide from that type alone in every case below, and SHALL report an internal error
when a type it needs is missing, never guess.

The types come from inference (ADR-0029). The typed lowering starts after step 5 of ADR-0029, when
the checker gives one solved type per expression and the facts have left the list of errors
(ADR-0029 point 8). Accepted on 2026-12-08 with that order (TASK-0082 after TASK-0116).

Until then, a fix that adds a fact string, a mark, a decision by a function's name or a run-time
shape test is a patch, and it is listed in this inventory in the same commit.

## Inventory: patches the typed lowering replaces
Taken again on 2026-12-08 from 1.1.25. All ten rows of 1.0.8 still exist. "c" = `compiler.ridgun`,
"t" = `typecheck.ridgun`; lines of 1.1.25.

| # | Mechanism | Where | Since | Replaced by |
|---|---|---|---|---|
| 1 | Fact strings `:tensor-elem:` (tensor element kinds, `Tensor[U8]`, string `+`, message copy, show). Keyed by name per function, not per scope: two bindings of one name with different kinds give `"U"` (`merge tensor kind` c 4414) | t: `tensor elem info` 1332, `param tensor infos` 1351, `show tensor fact(s)` 1401-1418, `str add fact` 1628, `with u8 call fact` 1854, `with msg copy facts` 2046; c: `fn tensor elems` 4291, `env tensor kind` 4425 | before 1.0.8 | The element type of the expression's tensor type |
| 2 | Tensor kind `"U"` and its run-time check `NIsList` / `NIsGen`; also decided by whether a helper survived pruning (`__rg_gt_poly` c 5928, `env has gt shape` c 6833) | c: `lower slot index read` 5870, `emit tensor store` 5934, `tensor pat mode` 6836, patterns 6927, 7084, 7090 | before 1.0.8 | A static element type; `"U"` disappears |
| 3 | Agent step form from signature strings, `:stform:k:name` | c: `type key` 7600, `step form of` 7619, `add step form marks` 7625, `stateful step mode` 4877 | 0.9.58 | The step's function type: gone in 1.1.67 (one fact of the checker for every step, `step form of agent`) |
| 4 | Agent step form of a lambda or function value, `:agstep:` (`:lamret:` gone in 1.1.24) | t: `with agent step fact` 1947-1980; c: `typed step mode` 4863 | 1.0.7 | The step's function type: since 1.1.67 the fact is given for every step, keyed by `msg site key` |
| 5 | Agent mode 2: the run-time guess of the step's result shape | c: `known step mode` 4868, `stateful mode check` 4884 | before 1.0.8 | Removed in 1.1.67: mode 7 or 8 is always known; a step of neither form does not build |
| 6 | Record field position: one global name → position map; `#fa`/`#fo`/`#fl`/`#fn` | c: `add field alts` 3466, `lower field alt` 4649, `env field is alt` 4630 | 1.0.8 | The record type of the argument |
| 7 | Field accessor used as a value: one bind per field name | t: `register field accessors` 457 | before 1.0.8 | The accessor's type at the use site |
| 8 | Closure call convention: function values are name strings, closures `(name, captures)` tested with `NMatchTuple`; `__rg_rest__`; any string literal equal to a function name is a dispatch target (`collect disp expr` c 7545) | c: `rest tag off` 3504, `build call2 dispatch instrs` 3603, `emit indirect1 call` 3564, `emit indirect2 call` 4891, map/filter/fold 5367-5444 | 1.0.7 | The callee's type and arity |
| 9 | `__unpack2__`: whether a single argument is a tuple to unpack, decided from syntax and the prefix `__rg_lambda_` | c: `prep call` 3000, 6343 | 0.9.1 | The argument's tuple type |
| 10 | Name-prefixed marks `#g` getter, `#u` unit return, `#b` borrow mask | c: `add getter marks` 7261, `add unit marks` 7254, `put borrow mask` 7636 | 0.9.46 | Typed function entries (borrow masks stay an analysis result) |
| 11 | `__rg_more__`: a function value called with 3 or more arguments, a run-time marker like `__rg_rest__` | c: `more tag off` 3561, 3590, 4793 | 1.0.69 (FINDINGS A12) | The callee's type |
| 12 | `()f` facts: the kind or copy of a call result, keyed by the callee's name in each function (a generic `f` used at two element types merges to `"U"`) | t: `call tensor fact` 1745; fuse/check: `fuse fn leaf facts walk` 281; c: `expr tensor raw kind` 4444, `msg needs copy` 5462 | 0.9.41 | The type of the call |
| 13 | `()tensor_interleave` fact: element size of built-in 144 | t 2908; c: `interleave kind` 4684 | 1.0.40 | The argument's type |
| 14 | Tensor kind decided by the built-in's name (`group_pick`, `group_u8`…, `group_as_*`, `__cpu__…`) | c: `expr tensor raw kind` 4463-4474 | 1.0.47 | The return type of the call |
| 15 | `#take g` and `#fb f`: take a field out instead of copying it, from the field's type *string* (`"String"` or `[`…), keyed by field name across all records | c: `add big field marks` 3420, `take field ok` 3959, `lower take field` 4696 | 1.0.17 (OPT-022) | The field's type in the argument's record type |
| 16 | `:msg-copy:` lowered by `NIsList`, then a heap tag test | c: `lower msg copy` 4593 | 0.9.41 | The message's type |
| 17 | Agent mode from the arity of the name and the heavy set; a function value always gets mode 1 | c: `agent fn mode` 4837, `stateful agent mode` 4847 | not found | The step's function type |
| 18 | Agent or channel told apart at run time | c: `send_to` 4943, `receive_from` 4987, `try_receive_from` 5008 | not found | The `Agent` or `Channel` type |
| 19 | `:real-bits:`: `NRealToBits` on every leaf of a tensor literal that is not an Int literal, decided by syntax | c: `real bits leaf` 5628, 6419 | 0.9.42 | The literal's element type |
| 20 | A run-time Real test before every general index set | llvm 367; runtime helpers.ll 1395, 1417 | not found | The element type (row 1) |

Not type questions, listed so they are not lost: which functions are `idem` or CPU operations is
decided by a marker function placed after them and by program order (c `idem names` 371,
`cpu operation names` 1902; an attribute of the declaration would say it); the analyzer reads
mutable, channel and agent parameters from signature strings (analyzer 293-306, 549-559; it feeds
analysis errors and the SUMMARY header of `.ridgunlib`, not the lowering). Both go with step 4 of
ADR-0029 (signatures parsed once into types).

Not patches (internal nodes or analysis results): the tensor helper nodes of the parser
(`:tensor-row-slice:`…, `:gt-new:`, `:tensor-pat:`), `:typed-tensor:` (the type as written),
`:gt-no-default:`, `:char-zero:`, `:fuse:`, `:tbl:`, `:into-error:`, `:tensors-apart:` and
`:writes-apart:` (run-time alias checks, which no type answers), `#fz` and `#br` (move analysis).

## Consequences
- **Requirements to update:** FR-COMP-009 §1-§2 (no run-time rule for the step form), FR-COMP-020
  (no `"U"` kind), FR-COMP-001 (field accessors and function values by type).
- **Tests:** none should change their expected output. The suite and the unit tests are the
  acceptance test: every patch's case stays green after its mechanism is removed.
- **Code:** `ast.ridgun`, a typed expression form or a type table keyed by expression;
  `typecheck.ridgun` returns the typed program instead of fact strings; `compiler.ridgun` reads types
  and deletes the mechanisms above. The run-time ambiguity between tuples and lists stays, but
  nothing reads it any more.

## Open questions (2026-12-08)
- Row 7: whether the first or the last record's accessor wins. Not checked.
- Row 19: whether a tensor literal with a leaf that is not an Int literal can pass the checker and
  be converted wrongly. Not checked.
- Run-time shape tests in the Ridgun sources of the standard library (`__rg_gt_is_gen`,
  `__rg_gt_is_list`). Not checked.

## Done
In 1.1.68.175 (2026-12-23), by `grep` of the inventory over src/main/ridgun/lib, src/main/ridgun/ridgunc and
src/main/runtime: none of the marks, fact strings, name tests or run-time shape tests of its rows is there. The
lowering reads T (`front/check/typed`), where every node has its type; a type it needs and does not find is an
internal error of the stage. The files the rows name (`typecheck`, `compiler`, `ast`) are gone. The open questions
of 2026-12-08 went with them: a field is found by the record type of its argument, a literal by the type of its
elements, and the prelude is read and checked as any module.
