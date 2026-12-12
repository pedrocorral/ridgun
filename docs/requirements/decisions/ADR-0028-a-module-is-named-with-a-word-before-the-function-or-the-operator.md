---
id: ADR-0028
title: A module is named with a word before the function or the operator, and in imports with spaces
status: accepted
date: 2026-12-08
supersedes: []
affects:
  - FR-COMP-012
  - TS-COMP-012
  - FINDINGS A57
  - src/main/ridgun/lib/front/read/parser.ridgun
  - src/main/ridgun/lib/front/check/typecheck.ridgun
  - every file of the compiler with a function whose name starts with the name of a module
---
# ADR-0028 — A module is named with a word before the function or the operator

## Context
A name of another module is written today with a dot: `geo.area 3 4`, `g.area 2 5` after
`import geo as g`, `geo.twice area 7`. That works for functions. It does not work for an
operator of several parts: `geo.clamp 42 between 0 and 10` gives "undefined function
'geo.clamp'" and "undefined variable 'between'" (FINDINGS A57). The dot joins the module to the
first word only, while an operator has parts spread between its arguments.

Ridgun names are already several words (`is prelude spec`, `clamp _ between _ and _`). A module
written as one more word in front fits that: `geo area 3 4`, `geo clamp 42 between 0 and 10`,
`m4 a op b`. Imports are written with dots too (`import fuse.lower`, `import sub.fz`).

A word in front is only clear if a module word can never be taken for something else. Measured
on the sources of 1.1.23 on 2026-12-08: 531 functions of the compiler have a name that starts
with the name of a module: `fuse …` 275 (in `fuse`), `llvm …` 111 (in `llvm` and `llvminl`),
`wasm …` 77 (in `wasm32`, `wasm`, `wasmrt` and `compiler`), `arm64 …` 52, `names …` 5 (in
`alternatives`, `typecheck`, `parser`), `alternatives …` 4 (in `parser`), `typecheck …` 3,
`timing …` 2, `compiler …` 1 (in `ridgunc/main`), `macho64 …` 1. With `import fuse`,
`fuse programs x` could be the function `fuse programs` or the function `programs` of `fuse`.

## Options considered
1. **Keep the dot, and make it reach the parts of an operator** (`geo.clamp 42 between 0 and
   10`). It fixes A57 only: the dot stays a second way to join words, beside the space.
2. **A word in front, with rules that keep it clear** (chosen). One way to join the words of a
   name, the space, for functions, operators and imports. It costs the renaming of the 531
   functions above, and programs whose names start with a module name stop building.
3. **A word in front, with the reading chosen by the compiler when two exist** (the own name
   first, or the longest name). No renaming, but the reader cannot tell from the text which one
   is called, and a new import can change what a call means without a word.

## Decision
Option 2. These are the rules.

1. **A module name is one word.** `module :: my data` is refused. With two words, `my data f x`
   could be the module `my` and the function `data f`. Every module name in `src` and `tests`
   is one word today.
2. **No function or operator name starts with the name of a module that is visible where it is
   declared or called** (its own module, a module it imports, or an alias of one). It is a
   build error, not a warning: `'fuse programs' starts with the name of the module 'fuse':
   inside 'fuse' call it 'programs', and from outside 'fuse programs'`. The prefix that is
   written by hand today is what the module word gives.
3. **No variable has the name of a visible module or alias** (a parameter, a local, a name
   bound by a pattern). It is a build error. On purpose it makes no sense, and by accident it
   happens with modules named after plain words (`names`, `code`, `timing`).
4. **The module word goes with the name that follows it, when that module has that name**:
   `m4 f x op y` is `(m4 f x) op y`, the function `f` of `m4` applied to `x`, then `op` as
   always. A function or an operator whose first part comes first is the same:
   `geo clamp 42 between 0 and 10` is the operator `clamp _ between _ and _` of `geo`.
5. **Otherwise the module word goes with the operator that follows its first operand**:
   `m4 a op b`, with `a` a variable, `m4 3 op 4` and `m4 (f x) op y` are the operator `op` of
   `m4` applied to its two operands. Parentheses are how the writer chooses rule 5 when rule 4
   would apply: when `m4` has a function `a` and the writer has a variable `a`, `m4 a op b` is the
   function (rule 4) and `m4 (a) op b` the variable.
6. **When the module has neither the name nor the operator, the build stops** and says so:
   `'m4' is a module, and neither 'a' nor 'op' is in it`.
7. **A module word after a module word is a submodule**: `modulo1 modulo2 my function x`, as
   `import modulo1 modulo2`. An alias is one word and counts as a module word.
   (2026-12-11, decided by the user: a `module ::` line of several words declares that submodule.
   `module :: my data` is the module `data` inside `my`, not refused as rule 1 first said; rule 1
   stays for each word, and `my data f x` reads by this rule. Done for the module line and the
   imports in 1.1.41, ADR-0036 point 3; the calls with module words come with this decision's
   step 3.)
8. **Imports are written with spaces**: `import fuse lower`, `import sub fz`,
   `import compiler as c`. `as` cannot be a module name.
9. **The dot form stays for now**, in calls and in imports (`geo.area`, `import fuse.lower`).
   Whether it goes, and when, is decided later, after the space form has been used.

Not in this decision: types and constructors (`http.Config`, `d.Ok`, `(http.Ok code)` in a
pattern). A signature is a row of words, the lowercase ones being the parts of the name
(`fn :: is prelude spec String => Bool`), so `fn :: open db Config => Int` could be the function
`open db` or the function `open` of a `db.Config`. Rule 2 does not cover it, because `db` is not
the first word. Types keep the dot until that has its own decision.

## Order of the work
The compiler builds itself, so each step builds with the compiler installed by the step before.
1. **Measure.** A trial compiler with rules 2 and 3 as errors (in the cache, not installed) is
   given the sources of the compiler. The names it refuses are the list to rename, from its own
   name resolution, not from a match of words in the text (the count above is such a match).
2. **Rename**, one module at a time: `fuse programs` becomes `programs` inside `fuse`, and the
   calls from outside become `fuse.programs` (the dot form, which the installed compiler reads).
   A name that becomes the same as one of the importing module is called with its module there.
   One version for each module or a few, each with its gate.
3. **The compiler reads the new forms**: rules 1 to 8 in the parser and the type checker. FINDINGS
   A57 is fixed by rule 4. The time and memory of the build of the compiler are measured against
   the version before; a growth over 10 % stops the step and is looked at first. One version.
4. **The compiler uses the space form** for its own calls and imports, after step 3 is installed.
5. FR-COMP-012 takes the rules as acceptance criteria; TS-COMP-012 and `tests/runtime/run-modules.sh`
   take a case for each rule and for each error.

## Consequences
- The space joins the words of a name in calls and imports, the module word too; the dot form
  remains, for now.
- An operator of several parts of another module is called with its module (A57).
- A function name no longer repeats its module: the module says it.
- A program with a function, an operator or a variable named after a visible module stops
  building, with a message that says what to rename.
- Not decided here: the end of the dot form (rule 9), and how types and constructors are named
  with their module.
