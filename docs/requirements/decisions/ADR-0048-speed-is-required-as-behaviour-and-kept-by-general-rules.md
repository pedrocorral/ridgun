---
id: ADR-0048
title: The speed and the memory of compiled programs are required as behaviour with a measure, and obtained by general rules
status: accepted
date: 2026-12-13
supersedes: []
affects:
  - ADR-0047
  - FR-COMP-002
  - FR-COMP-011
  - FR-COMP-047
  - docs/etc/compiler_optimizations.md
  - docs/compiler/design/16-optimizations.md
---
# ADR-0048 — Speed and memory are required as behaviour and kept by general rules

## Context
The compiler has 23 catalogued optimizations (`docs/etc/compiler_optimizations.md`). They are why
programs in pure Ridgun are fast, and the catalog records honestly how each was obtained and what
went wrong. ADR-0047 replaces the code that holds them. The design written for ADR-0047 did not name
the catalog or FR-COMP-011, and FR-COMP-011 stated the optimizations as instructions and symbols of
the present code (`NIndexSet`, `@__rg_fn_{fid}_reg`, `fid >= 5`). So nothing obliged the new code to
keep them, and nothing would have shown their loss.

The catalog also shows seven mistakes of the present code. Each is a fact written in it:
1. **A guarantee written as a mechanism.** It dies with the mechanism, and no test measures it.
2. **An optimization for the shape that was reported.** A text grows in place only in a tail call
   (`OPT-020`; `OPT-022` notes that inside a constructor argument it still copies). A field is taken
   only when it is a list or a text of an owned record parameter read once (`OPT-022`). A rebuilt
   value is recognised only for a list pattern of variables (`OPT-021`). A known function is called
   directly only for `fold`, `map`, `filter`, by name, with nothing captured (`OPT-014`). One fusion
   exists for one function name (`OPT-006`). Each next report needs another clause.
3. **Limits that end a guarantee silently.** At most 8 parameters, at most 24 slots, at most 32
   arguments; on ARM64 a tail call between functions is a real call. The same program is right on
   one target and runs out of stack on another.
4. **One optimization removed another.** Borrowed parameters (`OPT-018`) put a drop after a call in
   tail position. The lexer then kept a frame for each token, lists were copied on each step, and
   the compiler passed 7 GB in 3 seconds. The repair was a list of functions that never borrow.
5. **Two copies of one rule.** The arguments of a tail call were lowered by a second function that
   did not move the last use: 8 000 rounds took 835 ms until it was found.
6. **Cost found by accident.** Time was measured at one size. The linear search of a local by name
   is still quadratic (`OPT-023`, "not covered"), and was seen only when a function grew to
   thousands of statements.
7. **Facts carried in texts.** Which parameter is borrowed, which field may be taken, which name is
   moved are keys of text in a table of arities (`"#b " + name`, `#take`, `#move`, `:as:`).

## Options
1. **Leave the requirements as they are and port each optimization.** Not chosen: the new code would
   copy the 23 clauses with their limits and their exclusion lists; mistakes 2 to 5 would be built
   again on purpose.
2. **Drop the optimizations and add them back when something is slow.** Not chosen: FR-COMP-011 is a
   requirement, the programs of the users depend on it, and mistake 6 says a loss is seen late.
3. **State each guarantee as behaviour with a measure, and obtain it by a general rule that has one
   home.** Chosen.

## Decision
1. **FR-COMP-011 states behaviour and measure.** What a program does and costs, with the cases that
   measure it. It names no instruction and no symbol of the compiler. It is the floor: no change of
   the compiler may fall below it, and a change that replaces how a guarantee is obtained reports
   time and peak memory before and after.
2. **FR-COMP-047 states the rules.** The same guarantees with no shape, name or size at which they
   stop: tail calls on every target with any number of arguments; growth in place at every position;
   parts taken for every part; a rebuilt value for every constructor; a known function for every
   function, with what it captured; every parameter that is not kept is borrowed.
3. **Each rule has one home in the design** (`docs/compiler/design/16-optimizations.md`), and the
   catalog's entries are instances of it. A rule that cannot be stated for every program is not
   written: no optimization is a clause for a name or for a reported shape (law IV of the stone).
4. **What must never be lost is held by the data.** A call in tail position ends a body in the
   form the optimizer works on, so no pass has a place to put work after it. A fact about a
   parameter or a field is a field of a value, never a text.
5. **Time and memory are measured as growth.** Each guarantee has a case at two sizes that bounds the
   ratio of the times and the peak memory, on every back end, in the gate. The compiler is under the same rule: each stage
   grows by at most `n log n`, and the self-build does not get slower or larger.
6. **Fast and clean are one aim.** Where a faster program would need a clause for a case, the general
   rule that gives the same speed is found first. Until it is found, the case stays as slow as the
   general rule leaves it, and that is written down as a gap with its measure.
7. **FR-COMP-002 states behaviour.** It named a table and a guard that are in no source. It now says
   what is counted, when a value is freed, who owns a value at a call, and that a tensor is written
   through. FR-COMP-010 said a write is in place "when refcount == 1"; FR-COMP-011 and the installed
   compiler write through for every holder (checked on 1.1.68: after `b = a`, a write through `b` is
   read through `a`, and a write in a function is read by its caller). FR-COMP-010 is corrected.

Accepted by the owner's order of 2026-12-13: "adapt the requirements to preserve the optimizations";
"it has to be fast without botches; learn from the mistakes of those who made the compiler".

## Consequences
- The 23 entries of the catalog stay as the record of the present code until each pass is replaced;
  then an entry points to its rule.
- FR-COMP-011 stays `implemented`: every point is what the installed compiler does. FR-COMP-047 is
  `approved` and not implemented: the installed compiler has the limits it removes.
- New cases are owed for FR-COMP-047 (growth at every position, parts of every type, a user's
  function with a captured lambda, 12 parameters, the size of the compiler's input). They are
  written with the pass that gives each.
- A program may become faster or smaller than today where a limit is removed. None may become
  slower, and none may use more memory.
