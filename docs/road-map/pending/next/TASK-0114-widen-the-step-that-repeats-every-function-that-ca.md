---
id: TASK-0114
title: Widen the step that repeats: every function that calls itself last and whose step is a loop on tensors runs as that loop done n times
status: pending             # pending | going-on | blocked | completed
created: 2026-11-25
completed:
requirements: [FR-COMP-036, FR-COMP-031] # FR-*/NFR-* this task delivers or touches
tests: [TS-COMP-036]        # TS-* to automate
security: []                # VUL-* to address
context_files: [docs/requirements/functional/compiler/FR-COMP-031-an-element-wise-expression-is-one-loop.md, docs/etc/fused_elementwise.md, docs/compiler/parser.md] # THE ONLY files an agent must read to work on this task
scope: []                   # paths/globs this task will change (aix task start warns when two going-on tasks overlap)
owner:                      # the seat that holds it (agent-001 ...), signed by aix task start
claimed:
claimed_by:                 # tool user@host behind the seat at that moment (stays after the seat is released)
policy:                     # a cycle for this task only (hotfix, release, ...); empty = the project's (aix policy)
---
# TASK-0114 — Widen the step that repeats

## Goal (one sentence)
Every function that calls itself in last place and whose step is a loop on tensors runs as that loop done n times, whatever way it is written; the rule is stated by that property, not by the shape of the text.

## Why (owner, 2026-11-25)
Ridgun has no loop statement: every iteration is a function that calls itself. A function the rule takes pays no call, no tuple and no opening of its tensors for each time. Measured on 2026-11-25 (1.0.87, one double round of ChaCha20 on sixteen tensors of one element): about 950 ns for a round outside the rule (new names, one round for each call), about 110 ns inside it. Owner: "ampliar/ensanchar todo lo humanamente posible. Dada la naturaleza de Ridgun, esta podría ser una gran inversión".

## What the rule takes today (parser.ridgun, `fuse repeat case`; FR-COMP-031 point 6)
A clause with exactly two guards; the first is exactly `k <= 0`; the counter is the last parameter; the call gives `k - 1`; the branch is one loop and the call, nothing else; the first branch gives back parameters (form with new names) or `()` (form in place, 1.0.87); a number moves by a constant only.

## What to decide and write first (requirement and ADR before code)
- The property that defines the rule, and its proof of equal meaning (what a time reads, what it writes, what the next time reads).
- Each limit of today, one by one: keep it with its reason, or drop it. Candidates: any place of the counter; other guards (`k == 0`, `k < 1`, a counter that goes up to `n`); a base case that gives any expression; statements around the loop that do not touch the state; several loops in one step; a step that reads its counter; a number that moves by something other than a constant; a function with more than one clause; functions that call each other.
- What cannot be taken, and why, so that it is not tried again.
- How a program knows a function was taken (a test fails when a step that should repeat does not: as `run-arch-wide-turns.sh` does for wide turns).

## Plan
- [ ] read FR-COMP-031 point 12, docs/etc/fused_elementwise.md, the rows of `fuse repeat ...` in docs/compiler/parser.md
- [ ] write the requirement (points, acceptance criteria) and the ADR (options, why each lost)
- [ ] implement, with tests on every aspect and the check that a step is taken
- [ ] measure on the functions of libs that iterate on tensors

## Progress log (append-only, newest last)
- 2026-11-25: opened by the owner's word while TASK-0113 added the form in place to the rule.
- 2026-11-25: FR-COMP-036 and ADR-0021 written first. 1.0.88 installed: the rule by what the function is (parser.ridgun `fuse rep ...`). Eleven ways of writing taken, seven not, same values as written on LLVM and pure x86-64; WebAssembly with its 2 known failures; levels 54 ok. Left for the next steps (FR-COMP-036 "Not in scope"): two stops that count, a step with its own condition, a number that moves by a fixed parameter, statements before the loop, the reading shared with the loops over rows.
- 2026-11-25: a reading of the code of 1.0.88 against the proof found two programs with other values than as written (a clause before with a branch that may be false; a stop that reads a tensor held under two names). Closed in 1.0.89: stops are read only when plain, a step in place reads no tensor apart from its elements, only an `Int` moves. ADR-0021 "As built (1.0.89)".
- 2026-11-25: a second reading found two more (a plain stop that compares tensors; a number of the loop that is a call, as old as the rule). Closed in 1.0.90. The rule in one sentence is in ADR-0021 "As built (1.0.90)".
- 2026-11-26: third reading, two readers who ran programs: five faults confirmed, three of them in the first way of writing (since 1.0.39). 1.0.91: one rule, `fuse repeat case` is not called. Left: delete the functions only it used; the two faults that are not of this rule (FINDINGS).
- 2026-11-26: 1.0.92: the two faults that were not of this rule are closed (a loop that reads the tensor of a function with no parameters), and the 23 functions of the first rule are deleted. Nothing found by the three readings is open.
- 2026-11-26: candidate 1.0.94: `ridgunc steps`, several stops, the step under its own condition, `==` with any step. Read by another reader before it is installed.
## Files changed (keep current)
-
## Verification performed (command → result, newest last)
-
## Exact next actions
1. docs/etc/repeated_steps.md is the map of what is left, in order: telling why a step is not taken; effects; holders; more stops; then the new requirement for stops that read the state.
## Decisions / open questions
## Definition of done checklist
- [ ] requirements referenced are `implemented`  - [ ] tests automated & green
- [ ] security entries updated  - [ ] docs INDEX updated  - [ ] coverage matrix regenerated
