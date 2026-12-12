---
id: ADR-0035
title: Every error of the compiler says the place of what it is about
status: accepted
date: 2026-12-10
supersedes: []
affects: [ADR-0034, src/main/ridgun/lib/common/ast.ridgun, src/main/ridgun/lib/front/read/parser.ridgun, src/main/ridgun/lib/front/check/typecheck.ridgun, src/main/ridgun/lib/front/check/analyzer.ridgun, src/main/ridgun/lib/middle/lower/compiler.ridgun, src/main/ridgun/ridgunc/main.ridgun, docs/compiler/typecheck.md]
---
# ADR-0035 — Every error of the compiler says the place of what it is about

## Context
ADR-0034 gave a place to every syntax error, the ones of the parser and the ones of the reading of names. The
errors of the meaning (types, the visibility of private constructors and fields, the checks of `--strict`, the
analysis) are made after the reading, on the tree whose names are read, normalized and with its lambdas lifted,
and they said only the function: `type error in function 'main': undefined variable 'to'`. A function of 40
lines with one error is searched by hand. The tree after the reading kept no place: the spine of ADR-0034 is
read away, and the passes after it (normalization, lifting, type checking, analysis, code) know no tokens.

## Options considered
1. A place in every node of the tree (a field in each constructor of `RExpr`, `RPattern`, `RFnDef`). Exact, and
   it changes every pattern of every pass and of the code generators: thousands of patterns for a place that the
   code generators never use.
2. A node around what is written at a place, `EAt tokens expr` (and `PatAt tokens pattern` was weighed), made by the reading
   in place of each spine, kept through normalization, lifting, type checking
   and analysis, and taken away before the code is made (for patterns, see decision 2). The passes that walk the kids of a node see through it
   (`expr kids`); the passes that look at the shape of a kid look through it (`bare`). The code generators never
   see it.
3. A table of places beside the tree, keyed by the path of each node. Every pass that rebuilds the tree
   (normalization, lifting) would have to keep the paths in step; a pass that forgot would give wrong places
   without a word.

## Decision
Option 2, and the rule of the place of an error: an error says the place of the innermost thing written at a
known place that holds it.
1. Expressions. The reading of names gives `EAt tokens e` for each spine (ADR-0034): the tokens where it is
   written, a reference to the list the parser read. The parser keeps in a spine every written application
   (constructors and names of modules included) and a constructor alone, not only the ones whose names are
   read: a constructor is what an error of visibility is about. An error made while an expression under it is
   checked (types, the unification of `infer`, the analysis through `ErrAt`), and without a place of its own,
   takes that place. Visibility is checked before the reading, on the spines: their tokens give the place of
   the use the error names. The place is found in the tokens only for an error (ADR-0034: a place found for
   each expression would cost its line each time).
2. Patterns. A constructor pattern keeps the tokens where its name is written, a third field: `PatCtor name
   patterns tokens`. An error about a constructor in a pattern (one no type declares, one whose type does not
   fit) takes that place. Not a node `PatAt`: 169 functions walk patterns, in the normalization, the module
   pass and the code generators, and each one would have to see through it, or give wrong code without a word;
   the field costs only the patterns that already name `PatCtor`, and the code ignores it. An error about
   another part of a pattern takes the place of 3.
3. Declarations. The program has a third list, the place of the declaration of each function by the name
   the module pass gives it (`DeclPlace name tokens`): each declaration keeps its tokens from the parser
   (`ScopedFn`). An error with no place from 1 or 2 (a signature, a function declared twice, a check of a
   whole function) takes the place of its function. No error is left without a place: a function made by
   the compiler itself (a lifted lambda) is said by the function that holds it, at that place. A function
   fused as a loop (`:fuse:`, FR-COMP-036) is fused without its places, since fusion reads the shape of its
   statements, and keeps only the place of its declaration.
4. The program with places is the one checked; the code is made from it with the places taken away
   (`program without places`), in one walk. `parse tokens` gives that program, for every use that makes code
   only (the helpers of the code generators, the structure of the command line).
5. The text of an error: `syntax error at FILE:LINE:COLUMN: message`, `type error at FILE:LINE:COLUMN in
   function 'f': message`, `visibility error at FILE:LINE:COLUMN: message`.

Not taken: option 1 (thousands of patterns, for code generators that do not use the place); option 3 (places
kept in step by hand through each pass that rebuilds the tree).

## Consequences
- Every walk over expressions before the code is made sees `EAt`: one that walks the kids
  goes through it; one that looks at the shape of a kid (a statement that is a call, the left side of a pipe)
  looks at `bare e`. The inventory of these walks is in the progress of this decision.
- The checks of a whole statement (a line whose value nothing uses, `--strict`) take the place of the expression
  of the statement.
- Cases: tests/cases/syntax, type-inference, adts, alternatives, functions and opaque, one per kind of error and
  place; tests/runtime/run-modules.sh, a type error in an imported file.
- docs/compiler/typecheck.md: the text of a type error.
- 1.1.37 source (2026-12-11): an operand that the reading gives as one item keeps its tokens where it is written: a stage of a pipe (`xs -> lenght`) and the value taken apart by `a, b, c = e` are spines of one item (`written at`), so their errors have their place, not the place of the declaration (FINDINGS A100).
- 1.1.37 source (2026-12-11): a type declaration has its place, as a function has (rule 3): the reading keeps its tokens, and an error about a type is held by `type T` and says `in type 'T'` at that place (FINDINGS A107).
- 1.1.48 (2026-12-12): the errors found while the code is made have the place of their holder (rule 3;
  FINDINGS A146). Up to 1.1.47 they were texts without a place, made in compiler.ridgun: the checks of
  the variants of `arch ::`, the errors of writing the code of the processor operations, the check of
  the parameters of `idem ::` and a call of `net` on wasm32. Each is now held by the function it is
  about (a variant, the function whose body was written, the unit, the idem function, the function
  that calls `net`, a lambda by the function that holds it) and is said as a type error at the place
  of that function's declaration (`build errors text`, typecheck.ridgun), in `build`, `build --so` and
  `check` (rule 5: these are checks of the meaning, made after the types). A variant of `arch ::` is
  declared at its clause. Not chosen: a fourth text, "build error at" (one more form for a tool that
  reads the errors, for checks of the same kind); the place of the expression in a body (the code of
  the operations is made from the program without places, rule 4).
