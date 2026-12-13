---
id: FR-COMP-042
title: A type that is not written is found from its uses, and the order of the code does not change it
status: draft
priority: must
created: 2026-12-08
updated: 2026-12-13
depends_on: [FR-COMP-038]
related:
  - ADR-0029
  - FR-COMP-013
  - FR-COMP-030
  - FR-COMP-038
verified_by: [TS-COMP-042]
---
# FR-COMP-042 — A type that is not written is found from its uses

Terms used here:
- an *unknown* is the type of a name or an expression that no signature gives: a local, a
  parameter of a lambda, the value of alternatives, the result of an operator on unknowns;
- a *use* is a place that says something of a type: a signature, an argument given to a function,
  an operator, a branch, a pattern.

## Statement
1. **Every expression has one type.** A type that is not written is found from its uses (ADR-0029).
2. **The order of the code does not change a type.** Branches of guards and of alternatives, the
   statements of a block and the arguments of a call give the same types in any order. A use that
   comes later fixes an unknown as well as one that comes first.
3. **A generic signature is taken anew at each call.** In `fn :: identity A => A`, `identity 3` is
   an `Int` and `identity "a"` a `String`; `map`, `filter` and `fold` are generic functions like
   any other (docs/lang/spec.md, Generics).
4. **The type a place expects goes into what is written there.** The result of a signature is the
   type of the body; the type of a parameter is the type of the lambda given to it.
5. **Alternatives and lambdas take their types where they are.** A name they capture has the type
   it has in the function around them; the value of alternatives is the type of their branches.
6. **An operator on unknowns waits for a use.** `+` on two unknowns is a number or a text until a
   use fixes which one. An unknown that no use fixes, at the end of its function, takes one type
   by one rule, the same for every such unknown (ADR-0029 point 7). The order of the checks does
   not choose the type.
7. **Two uses that disagree stop the build,** with a message that names both types.

## Acceptance Criteria
1. **AC-1 (low)**: `identity 3` and `identity "a"` keep their types; the first of a list of texts
   is a text; `map` of a function to Bools gives a list of Bools.
2. **AC-2 (middle)**: a parameter that is a function, called inside an alternative, gives its
   result type; the same branches in either order give the same type; captured texts joined
   inside alternatives are a text; a lambda on two unknowns given where texts are expected, or
   called with texts after it is written, joins texts; the result of a generic function is that
   of its lambda.
3. **AC-3 (high)**: alternatives given as a function inside alternatives; a function returned and
   called later; a generic record through a generic function.
4. **AC-4 (errors)**: a text added to an Int, and alternatives whose branches give a text and an
   Int, do not build.
5. **AC-5**: the special cases listed in docs/compiler/type-inference-inventory.md are gone
   (TASK-0116).

## Not covered yet
- A tensor through a lambda and the step of an agent (ADR-0029 "high"): cases to write with step 2
  of TASK-0116.
- The occurs check (an unknown that contains itself): a unit case of the inference alone, not a
  case of a program.

## History
- 2026-12-08: written with ADR-0029. The first case of AC-2 (a parameter that is a function,
  called inside an alternative) is the fault RG-125.
- 2026-12-13: restated as behaviour (ADR-0048). Point 6 said that the rule is "written in one
  place", and the last line named the module of the compiler that holds the unit case; both now
  say only what a writer sees.
