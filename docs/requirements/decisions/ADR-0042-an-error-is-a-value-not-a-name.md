---
id: ADR-0042
title: An error is a value with its kind, its place and its text, given by the pass that finds it; it is never a name of the program
status: accepted
date: 2026-12-12
supersedes: []
affects:
  - src/main/ridgun/lib/common/ast.ridgun (`RError`, `RErrKind`, `RTypeError`, `EError`, `PatError`, `TokFault`, the fourth list of `RProgram`)
  - src/main/ridgun/lib/front/read/parser.ridgun (`RScopedItem`, `RTypeRead`, `RVariantsRead`, `RFieldsRead`, `RdBoth`, `RdFault`, the errors read from the tokens, `arch ::`)
  - src/main/ridgun/lib/front/check/typecheck.ridgun (`format fault`, `format type errors`, `program faults`), cover.ridgun, compiler.ridgun, fuse/check.ridgun, infer
  - FINDINGS E34, E35, A166; E38 (open)
---
# ADR-0042 — An error is a value, not a name

## Context
- Up to 1.1.57 an error was `TypeError String String`: a holder and a text. Its kind and its place were written into the text and read back from it. A text that began with `at ` was a placed error, `visibility: ` a visibility error, the holder "syntax" a syntax error (FINDINGS E34).
- An error found while the program was read was held as a part of the program with a reserved name: a function `__syntax_error__` or `__unresolved_import__`, a constructor pattern `__syntax_error__`, a call of `__missing_import__`, `__with_agent_removed__`, `__cpu_in_portable__`, `__cpu_no_portable__`, `__cpu_bad_variant__`, a variant or a field `__syntax_error__`, a type `Unknown`, a name of the reader of names `__syntax_error__`, the type texts `__err_unit_fn_type__` and `__err_lower_fn_type__` (FINDINGS E35, 91 places). Every later pass had to know each name, to leave it alone or to say it.
- A program could not declare a type `Unknown`: the reader took it for the mark of a declaration that could not be read (FINDINGS A166).

## Options
1. Keep the texts and the names, and list them in one place. Each pass still has to know them; a text that starts with `at ` by chance still changes its kind.
2. An error is a value of its own type (`Fault kind place text`), and each kind of node that can hold one has a constructor for it. The pass that finds the error gives it; the passes after it see a value of a type, and the build says which functions do not take it (ADR-0040).
3. Stop at the first error. One error per build is less than the build says today (FR-COMP-041).

## Decision
Option 2.
1. An error is `RError = Fault RErrKind String String`: its kind (syntax, visibility, type), its place (`file:line:column`, "" until a pass that knows it gives it) and its text. The text of the build comes from these three (`format fault`), never the other way.
2. An expression, a pattern or a token that could not be read is the node of its error: `EError`, `PatError`, `TokFault` (the tokens that `arch ::` writes). An expression that holds such a node is that error: the rest of it is not read, so no second error follows from it.
3. An error of a declaration (a declaration that cannot be read, an import that reaches no module, a private name used where it is not seen) is an item of the file (`ItemFault`), not a function. The program holds these errors in its own list (`RProgram`, fourth list); the checker says them first.
4. The reading of a declaration gives what it read or the error that stopped it (`RTypeRead`, `RVariantsRead`, `RFieldsRead`); the reader of names gives two names that both fit as `RdBoth`, and what it cannot read as `RdFault`.
5. A type is a value (`RType`, since 1.1.68.19, FINDINGS E38), in `FnDef`, `TypeVariant` and `TypeField` and in the forms of a body (`FTypedTensor`, `FGtNoDefault`). An error found while a type is read, or while the names in it are read (point 6), is the node `TyFault` of the error, where it was found; `type fault of` (common/ast.ridgun) finds it in the value. The checker says it once, held by the function or the type that writes it, and its uses take the unknown type (`undeclared unknown`). Up to 1.1.68 a type was a text and the error was written in it between `__type_fault__` and `__end_type_fault__`, with its kind, its place and its message each in its own part (up to 1.1.58 a syntax error only, `type syntax place` and `type syntax message`); that was the last place where an error was a text.
6. The reading of a name gives a value (`RNameRead`, 1.1.59): the key of one declaration, nothing (no module in scope has it), or the error of the name: two modules of one tier give it, or only a module that is not imported has it. The error is said where the name is read: in an expression `EError`, in a pattern `PatError` at the constructor, in a record update the update, in a type the node `TyFault` where the name was (point 5; up to 1.1.68 its text). Up to 1.1.58 the error was spelled into the name (`__ambiguous__.X`, `__unimported__.X`), and the checker looked for the spelling in a callee, a record field, a constructor of a pattern and a type; a name without arguments was missed and said as "undefined variable '__unimported__.seven'" (FINDINGS A131).

Not taken: option 1 (the names stay, and so does the reading back of the texts); option 3 (fewer errors said, against FR-COMP-041).

## Consequences
- The texts of the errors do not change, except where the kind was wrong: `with agent x = y do` is a syntax error at the place of `with` (was a type error at the declaration); an import that reaches no module is a visibility error at its line (was a type error "in function 'import'"); a function type written `(() => T)` or with lower-case names is a syntax error at the opener (was a type error).
- The errors of the declarations are said before those of the functions; up to 1.1.57 they were said among them, in the order of the file.
- A program may declare a type, a constructor or a function named `Unknown` or `unknown`.
- Since 1.1.59 a constructor of a pattern that only a module not imported has says so ("'Square' is in a module this one does not import"), as a function does; up to 1.1.58 it said "unknown constructor 'Square' in pattern". The other texts of point 6 do not change.
- `stable` and every tool that reads `RProgram` match a program of four lists.
