---
id: ADR-0043
title: A form of the language is a node of the tree with its kind, never a call of a reserved name
status: accepted
date: 2026-12-12
supersedes: []
affects:
  - src/main/ridgun/lib/common/ast.ridgun (`EForm`, `RForm`, `expr kids`, `expr map kids`)
  - src/main/ridgun/lib/front/read/parser.ridgun, typecheck.ridgun, compiler.ridgun, analyzer.ridgun, builtins.ridgun, fuse/*.ridgun, infer/*.ridgun (every walk of an expression)
  - FINDINGS E36
---
# ADR-0043 — A form of the language is a node, not a call

## Context
- Up to 1.1.60 a form of the language that has parts but no node of its own was a call with a reserved name: a lambda `__lambda__`, a pipe `__pipe__`, an application read later `__chain__`, an operand in parentheses `__group__`, a record update `__record_update__`, `s.f = e` `__field_put__`, and about 40 forms with colons (`:typed-tensor:`, `:gt-new:`, `:fuse:` ...) (FINDINGS E36, about 550 places with the marks of the compiler).
- Every walk told the form from a call by its text. A walk that handles calls in general handled the forms too, as calls of a function that does not exist; a program could not name them only because the lexer refuses `__` and `:`.

## Options
1. Keep the names and list them in one place. Every walk still compares texts.
2. One constructor of `RExpr` for each form (`ELambda`, `EPipe` ...): each walk that goes through the parts writes one clause for each.
3. One constructor for the forms, `EForm RForm [RExpr]`: the kind of the form is a value of its own type (`RForm`), and the parts are a list, as the arguments of a call were. A walk over the parts writes one clause; a pass that treats a form in its own way matches its kind.

## Decision
Option 3.
1. A form is `EForm kind parts`. `expr kids` and `expr map kids` give and rewrite its parts, so every walk that goes through `expr kids` reads a form as before.
2. A walk with its own clause for a call writes its own clause for a form: a form calls no function of the program, so it holds no name of a callee; its parts are walked.
3. A kind is told by its constructor, never by a text. A form whose kind holds a value (the size of a tuple, the name of a field) holds it in the constructor.
4. The forms move in steps, each a version: the six forms the reading of a body makes (`FLambda`, `FPipe`, `FChain`, `FGroup`, `FRecordUpdate`, `FFieldPut`) first; then the forms with colons of tensors; then those of the element-wise programs (`fuse`) and the marks of the code (`#move`, `#take`).

Not taken: option 1 (the texts stay); option 2 (about 40 constructors, each one more clause in every walk).

## Consequences
- No walk compares the name of a call with a reserved name for these forms.
- `is internal form` (builtins.ridgun) is gone when the last kind has moved.
- The texts of the errors do not change.

## Implementation
- Step 1, 1.1.61: the six forms of the reading. Step 2, 1.1.62: the forms over tensors.
- Step 3, 1.1.64: the forms of the fused loops (`FFuse code`, `FTable`, `FWritesApart k`, `FTensorsApart`, `FIntoError`, `FAs t`) and the marks of the code (`FMove`, `FLend`, `FTakeField f`, `FSlot k`, `FMsgCopy way`, `FU8Words`, `FUnpack2`, `FIdemUnit k`, `FCpuUnit k`); a tuple taken apart is `FTupleTaken n` and its items `FTupleItem k`, so no pass reads the role of a name of the compiler (`:tup-`, `:idx-tup-`). What a form does is said by its kind: `form acts` (a fused loop acts when its program writes a tensor it is given), `form word`. Two faults were found by the move: a line of a fused loop that only reads was dropped without a word (FINDINGS A176), and places taken from a result of another size built (FINDINGS A177).
- Left for the next steps (FINDINGS E36, E37): the patterns `:as:` and `:tensor-pat:`, the tokens of the processor variants, the names `:into:` and `:intoval:` of the fused loops, the keys of the tables of the lowering, the values `__multi__` and `__builtin__`, the type `__opaque__`. `is internal form` stays until they are gone.
