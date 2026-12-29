---
id: FR-COMP-051
title: With --strict a call nested deeper than two is written as a pipe
type: functional
status: approved
priority: must
created: 2026-12-29
updated: 2026-12-29
depends_on:
  - FR-COMP-003
  - FR-COMP-014
related:
  - FR-COMP-040
  - FR-TOOL-001
tests: []
---
# FR-COMP-051 — With `--strict` a call nested deeper than two is written as a pipe

A call has no brackets, so each call inside another takes a pair of parentheses. Three calls deep,
a line is read from the inside out and its parentheses must be counted:

```ridgun
guest write m v b 0 (least r (capped (operand ops par)))
```

The pipe is the standard way of working in Ridgun (owner, 2026-12-29: "Mi idea inicial era
fomentar los pipes como forma standard de trabajar"). The same line as a pipe reads in the order in
which it happens and has no parentheses:

```ridgun
operand ops par -> capped -> least r _ -> guest write m v b 0 _
```

The owner decided it on 2026-12-29. It goes into 1.1.70.0, after 1.1.69.0 works.

## Statement
1. **The depth of a call.** A call none of whose arguments is a call has depth 0. Any other call
   has depth 1 more than the deepest of its arguments that are calls.
2. **With `--strict`, a call of depth greater than 2 does not build.** The message names the place
   and says: "write it as a pipe (`value -> step -> call … _`), or give each value a `||` line
   under the call".
3. **What is not counted as a call**: a formula of symbolic and word operators (`a + b * c`,
   `x shl 3`); a name with no argument (`width word`); a subscript (`st_(cell rip)`); a constructor
   with its values. A lambda, and a `{…}` inside a text, are counted on their own, from 0.
   **What is not counted adds no level and hides none**: the depth of an argument that is a
   formula, a subscript or a constructor is that of the deepest call among its own parts. So
   `f (a + g (h (k x)))` has depth 3 and does not build with `--strict`, as `f (g (h (k x)))`.
4. **Without `--strict` nothing changes.**

## The three forms that take its place
- **One value through several steps**: one pipe that ends in the call.
- **Several values for one call or one formula**: the call above, and under it one `||` line for
  each value, each a pipe that ends in its name. The lines run in the order of what each needs,
  and at the same time where none needs another (conditional parallelism, FR-COMP-003):
  ```ridgun
  guest write m v b 0 fits
    || bytes held m kind par v ops     -> size
    || held m kind v size              -> b
    || called n ops b -> least _ size  -> fits
  ```
- **A value used in two places**: its pipe ends in a name, and the name is used. The value of a
  pipe goes to one place: `7 -> joined 1 _ _` does not build, and stays so.

A pipe is cut where a value must be kept: the cut says "this value is used again".

## Why
- One way to write a deep line, the one the language was made for, instead of a habit of each
  writer.
- Not chosen: **a limit on the length of a line.** It refuses a long flat line and lets a short
  deep one pass.
- Not chosen: **an error of every build.** Programs written before would stop building for a
  matter of form; `--strict` is where the form is asked (FR-COMP-040, FR-COMP-038 Alternatives 12).
- Not chosen: **new syntax to name a value in the middle of a pipe.** The cut already says it.

## Acceptance Criteria
- AC1: Given `f (g (h (k x)))`, when built with `--strict`, then the build stops at that call with
  the message of point 2; without `--strict` it builds.
- AC2: Given `f (g (h x))`, then it builds with `--strict`.
- AC3: Given `f (a + (b * (c - d)))` and `f (g (st_(cell rip)) (width word))`, then both build with
  `--strict`: a formula, a subscript and a name with no argument are not calls.
- AC4: Given the three forms above, each gives the result of the nested line it replaces.
- AC5: Given `||` lines under a call where each needs the one before, written in any order, then
  the result is that of the nested line.

## Before it is built
The compiler's sources, the prelude, `stable` and the examples are counted for calls this rule
refuses. The rewriting of the compiler's long lines and nested steps is 1.1.69.1; this rule comes
after it.

## History
- 2026-12-29 (requirements session, on a question of the executor): point 3 says that a formula
  hides no level. Read to the letter, point 1 let `f (a + g (h (k x)))` pass, because the argument
  of `f` is a formula and not a call; the owner's rule is "a call nested deeper than two", and the
  three calls are nested there with the same parentheses to count. A rule that a `+ 0` turns off
  is not a rule.
- 2026-12-29: written. The way of counting (points 1 and 3) is the requirements session's; the
  rule, the limit of two and the pipe as the form to write are the owner's.
