---
id: FR-COMP-050
title: A variable may not take the name of a function
type: functional
status: approved
priority: must
created: 2026-12-29
updated: 2026-12-29
depends_on:
  - FR-COMP-005
related:
  - FR-COMP-003
  - FR-TOOL-004
tests: []
---
# FR-COMP-050 — A variable may not take the name of a function

A function with no argument is written as a name (`second`), and so is a variable. Today a variable
bound in a clause with the name of a function hides the function from there on, and nothing says so:

```ridgun
fn :: second => Int
      second =  1000000000

fn :: main => ()
      main =
        second = 2
        echo (int to str (5 * second))      -- 10, not 5000000000
```

The program builds and gives a wrong number. This happened in the tests of `dryfire` on 2026-12-29.

The owner decided it on 2026-12-29 ("introducimos todo esto"). It goes into 1.1.70.0, after 1.1.69.0
works.

## Statement
1. **A variable of a clause may not have the name of a function that can be read there.** A
   variable is a parameter, a name bound with `=` or `mut`, a name a pipe or a `||` line ends in
   (`-> name`), a name of a pattern, and a parameter of a lambda. A function that can be read there
   is one of the module, of its imports as FR-COMP-012 orders them, and of the language itself.
2. **The build stops at the variable**, with the place, the name, and where the function is
   defined: "`second` is already a function (defined at …): give the variable another name."
3. **Only a whole name counts.** A variable is one word. A function of several words is not hidden
   by a variable that is one of its words; that case is not changed here.
4. **Not a rule of `--strict`.** It is an error of every build: the fault it prevents gives a wrong
   result with no message.

## Why
- A reader of `5 * second` cannot tell the variable from the function without reading the whole
  clause. The language already refuses a doubt of this kind: a name bound twice without `mut` is
  an error (FR-COMP-003).
- Not chosen: **a warning.** A program that prints a warning and a wrong number is still wrong.
- Not chosen: **the variable wins and is allowed** (today). It is the rule of most languages, where
  a call has brackets and so a function is never taken for a variable. Ridgun has no brackets.
- Not chosen: **the function wins.** The binding would then do nothing, silently.

## Acceptance Criteria
- AC1: Given the program above, when it is built, then the build stops at `second = 2` with the
  message of point 2, and no executable is written.
- AC2: Given a parameter, a `-> name`, a name of a pattern and a parameter of a lambda, each with
  the name of a function with no argument of the module, then each build stops with that message.
- AC3: Given a function `fn :: double Int => Int` and a variable `double`, then the build stops
  as well: a function of one word that takes arguments counts too.
- AC4: Given a variable `width` and a function `width word`, then the program builds as before.
- AC5: Given a variable with the name of a function of a module that the file does not import,
  then the program builds.

## Before it is built
The compiler's sources, the libraries of the prelude, `stable`, the examples and `tests/cases` are
counted for variables that this rule refuses; each is renamed in the same change.

## History
- 2026-12-29: written. The requirements session reads "a local" in the owner's words as every
  variable of a clause, parameters included: the fault is the same for each.
