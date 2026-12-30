---
id: FR-COMP-005
title: Shared ADT Constructor Names Across Types, Open Type Extensions (expand type), and Automatic Function Clause Merging
status: implemented
priority: must
created: 2026-10-21
updated: 2026-12-30
depends_on:
  - FR-COMP-003
  - FR-COMP-004
verified_by: [TS-COMP-005, TS-COMP-007, TS-UNIT-001]
---
# FR-COMP-005 — Shared ADT Constructor Names, Open Type Extensions (`expand type`), Clause Merging

## Statement
A constructor name may be used by several `type` declarations, a type is open to extension with
`expand type`, and the clauses of several `fn ::` / `op ::` declarations of one name are merged:
1. **Shared Constructor Names Across Multiple `type` Structures**:
   - Several `type` declarations may define sum variants with the same constructor name (such
     as `Error`, `Var`, `Lit`, `Nothing`, `Empty`), even with different payload types or a
     different number of fields:
     ```ridgun
     type ParseResult = Ok Int   | Error String
     type DbResult    = Rows Int | Error Int String
     type Expr        = Var String | Lit Int
     type Pattern     = Var String | Lit Int | Wild
     ```
   - In a pattern and in a constructor call, a shared name is the constructor of the type that
     the signature of the enclosing `fn ::` or `op ::` expects in that column. The type may also
     be written in front (`TypeName.CtorName`). A name that the module shares with a built-in
     type (`Some`, `Nothing`, `Ok`, `Err`) is the module's own when it is written alone; the
     built-in one is written with its type, `Maybe.Some` (ADR-0039 rule 7, FR-COMP-013).
2. **Open Type Extensions (`expand type`)**:
   - `expand type UpperName = ...` extends an existing sum ADT (`type UpperName = ...`) with
     more variant constructors, or an existing product record
     (`type UpperName = field: Type, ...`) with more fields:
     ```ridgun
     type Error = IoError String | Timeout Int
     expand type Error = AuthError String | DbError Int String

     type ServerConfig = host: String, port: Int
     expand type ServerConfig = tls: Bool, max_conns: Int
     ```
   - `expand` is a keyword only before `type` at top level, so an identifier named `expand` in
     a program stays valid.
3. **Automatic `fn ::` / `op ::` Clause Merging (Without `expand fn`)**:
   - Further clauses for an existing function or operator are declared with the standard
     `fn ::` / `op ::` syntax, and they are merged into the definition of the function:
     ```ridgun
     fn :: format_err Error         => String
           format_err (IoError msg) =  "IO: {msg}"
           format_err (Timeout ms)  =  "Timeout: {ms}ms"
           format_err _             =  "Unknown error"

     fn :: format_err Error                => String
           format_err (AuthError user)     =  "Auth denied: {user}"
     ```
   - In the merged function, the clauses with a specific pattern (a constructor, a literal, a
     cons cell, or a tuple) come before the catch-all clauses (`_` or a bare variable) of the
     earlier declaration. So the new variants are matched before the default. Above, `DbError`
     falls to `_`.
   - A second declaration is merged when its clauses take constructors the first does not name.
     Any other second declaration (a literal, a list, a tuple, a constructor already taken)
     stops the build: "duplicate function definition" (ADR-0031, 1.1.32; checked on 1.1.68).
   - A catch-all that the merged clauses leave nothing to take is never reached, and stops the
     build like any such clause (FR-COMP-046 point 5, ADR-0044). Clauses are merged only within
     one module (ADR-0030), so the declaration that wrote the catch-all can remove it.
   - **Same words, other types: another function** (2026-12-30, the owner). A second `fn ::`
     can have the words of the first, the same number of parameters, and another type in at
     least one place. Then it is another function, as an `op ::` of other types is another
     operator: `fn :: suma Int Int` and `fn :: suma Real Real` are two functions. A call chooses
     one by the types of its operands, when the program is built, never when it runs. In a
     function written for any type, the call is chosen in the copy made for each type. A call
     that no declaration fits stops the build at the call; inside a function for any type, it
     stops in the copy where it happens, and says which call asked for that copy. The operators
     of the language are chosen by the same rule: `fn :: add T T => T` with `add a b = a + b`
     builds, and the copy for a type with no `+` stops the build. What a call gives may differ
     with the declaration chosen (`norm Int => Int`, `norm Vec => Real`): in a function for any
     type it is known in each copy, so `to text (norm x)` builds and no program is refused for
     it. Merging, as above, is for a second declaration with the same words and the same types.
     Whether two declarations are one function is known only where their types are read.
   - Not decided: the same words with a different number of parameters. The owner will decide.
4. **Type-Name Variants Without Redundant Constructor Names
   (`type Something = String | Int | MyStruct Real Int`)**:
   - In a sum declared with `type` or `expand type`, a variant may be the name of a built-in
     type (`String`, `Int`, `Real`/`Float`, `Bool`, `Char`) or of another declared `type` /
     record, with no type arguments after it. Such a variant is a direct member of that type,
     and needs no second constructor name (such as `Int Int` or `String String`):
     ```ridgun
     type Something = String | Int | MyStruct Real Int
     expand type Something = Bool
     ```
   - A value of a type-name variant may be passed directly as a bare value (`describe "hello"`,
     `describe 42`, `describe True`) or through the type name used as a constructor
     (`describe (String "hello")`, `describe (Int 42)`). Pattern matching takes both literal
     patterns (`describe "admin"`, `describe 0`) and typed patterns (`describe (String s)`,
     `describe (Int n)`, `describe (Bool b)`).
5. **Natural-Language Spaces in `fn ::` Declarations, Built-in Calls, and Filenames (`" "` is
   not `"_"`; `--strict` Enforcement)**:
   - A `fn ::` declaration and its clauses accept a function name of several words separated
     by spaces (e.g., `fn :: describe something Something => String`,
     `fn :: project name => String`, `fn :: sum variadic Int... => Int`). Names of one word are
     accepted too, and names with underscores when `--strict` is not enabled.
   - A call of a name of several words has each word in the place its declaration gives it, as
     an operator does (`digits end "x" 3` for `fn :: digits end String Int`). A call with a word
     out of place is refused with a message that names the declaration. A local or a
     parameter may be a word of a name in scope, the first or a later one: with a local `end`,
     `digits end "x" 3` is still the name `digits end`. A word in parentheses is never a word of
     a name: `digits (end) 5 3` gives `end` to `digits` (ADR-0031 rule 3).
   - Spaces (`" "`) and underscores (`"_"`) in the names of user-defined functions and operators
     are never equivalent. A function declared with spaces (`fn :: report build status`) is
     distinct from `report_build_status`. Calling `report_build_status` (or the reverse) fails
     compilation: the name is not defined.
   - The standard built-in functions and the `test` assertions are called with spaces
     (`assert equals a b`, `assert true cond`, `str len s`, `str slice s a b`,
     `read file path`, `write file path text`, `cmm live blocks`, etc.). A built-in is named
     only with spaces: a `_` written is part of the name in every name. So `str_len s` names no
     declaration, and fails with a message that gives the name with spaces (ADR-0033 rule 5).
   - Under `--strict` mode, `_` is forbidden in all `fn ::` / `op ::` declarations AND in all
     function calls and function references (including built-ins). It stays permitted in
     parameter names and local variable bindings (`my_var = 1`, `input_path`, tensor subscripts
     `a_i`).
   - `stable` and `ridgunc` accept source and test filenames that contain spaces (such as
     `src/test/ridgun/test basics.ridgun`, `src/test/ridgun/test core language.ridgun`,
     `src/test/ridgun/test parallel and tensors.ridgun`, and
     `src/test/ridgun/test strings.ridgun`).

## Rationale
- Constructor names like `Error`, `Var`, `Lit`, and `Empty` reused across types need no
  artificial Hungarian prefixes (`PatVar`, `EVar`, `TyVar`). The mandatory tabular type
  signatures of Ridgun tell the types apart.
- Bare type names (`String | Int | MyStruct Real Int`) inside `type` and `expand type` avoid
  redundant `Int Int` / `String String` declarations. Callers pass `"hello"` or `42` directly,
  with no wrapper call.
- `expand type` together with standard `fn ::` clause merging solves the Expression Problem
  cleanly, with no redundant `expand fn` keyword.
- Spaces instead of `_` in `fn ::` declarations, built-in calls, and filenames make Ridgun code
  read like natural language across functions, operators, and modules.

## Acceptance Criteria
1. **AC-1 (Shared Constructors)**: Two or more `type` definitions sharing constructor names
   (`Error`, `Var`, `Lit`) typecheck, pattern-match, and execute without collision.
2. **AC-2 (`expand type` for ADTs and Records)**: `expand type` adds new constructors to sum
   ADTs and new fields (with accessors and `with` updates) to product records.
3. **AC-3 (Automatic `fn ::` Clause Merging)**: Subsequent `fn ::` declarations for the same
   function merge their clauses ahead of base catch-all `_` clauses.
4. **AC-4 (Type-Name Variants)**: `type Something = String | Int | MyStruct Real Int` accepts
   bare `"hello"` / `42` as well as `String "hello"` / `Int 42`, and matches both literal
   patterns and `(String s)` / `(Int n)` patterns at runtime.
5. **AC-5 (Natural-Language Spaces in `fn ::`, Built-ins, and Filenames)**: Multi-word `fn ::`
   definitions, space-separated built-in/test calls (`assert equals`, `str len`, `read file`),
   and space-separated test suite filenames (`test basics.ridgun`, `test core language.ridgun`,
   `test parallel and tensors.ridgun`, `test strings.ridgun`) pass `stable check` and
   `stable test`.
6. **AC-6 (Same words, other types)**: `fn :: suma Int Int => Int` and `fn :: suma Real Real =>
   Real` build together, and each call runs the one its operands fit. A function for any type
   that calls `suma` or `+` builds; called with `Int` and with `Real`, each copy runs its own.
   Called with a type that has neither, the build stops at the call inside, naming the call
   that asked for the copy. With `norm Int => Int` and `norm Vec => Real`, a function for any
   type that writes `to text (norm x)` builds and gives the text of each.

## History
- 2026-12-30, point 3, operators and what a call gives; AC-6. Two consequences of the rule below,
  said in words when the executor began to build it (the design session's reading, 05 "Copies
  by type", commit 82d554fa). The operators of the language go by the rule of functions: the
  point said "as an `op ::` of other types is another operator", and the owner spoke of
  "funciones/operadores". And what a call gives is known in each copy, as the call is. Not
  chosen: the operators of the language apart from those of the program (a case of its own,
  and `add a b = a + b` refused while `add a b = suma a b` builds); a program refused because
  what a call gives depends on the declaration chosen (the executor's first reading: a right
  program refused for want of code, against FR-COMP-047 point 9).
- 2026-12-30, point 3, same words and other types. Until now a second `fn ::` with the words of
  the first was merged into it, or refused. So `suma Int Int` and `suma Real Real` could not
  stand together, while `op ::` was already chosen by types. The owner: "diferentes tipos: suma
  Int Int, suma Real Real"; "el sobrecargar funciones/operadores permite trabajar con
  abstracciones y sin ello no se puede"; "Las clases de Haskell son otro nivel. No querría
  entrar en ese jardin por ahora"; "acepto tu propuesta sencilla de validar en tiempo de
  compilación. Es un caso de mi estrategia general, que el compilador tenga toda la
  inteligencia posible, no la ejecución."

  Not chosen:
  - Classes of types, as in Haskell, and a compiler that deduces what a function for any type
    needs of it, which is the same machinery. Not now.
  - A name for each type, as in C (`abs`, `labs`, `fabs`): no function can be written once for
    all of them.
  - A table of functions read when the program runs: it is the work of the compiler, and it
    costs a call through a pointer.
- 2026-12-13: point 5 said "a local is not a word of the name, except its first word"; ADR-0031
  rule 3 corrected that wording the day it was written. Point 3 said every specific clause of a
  second declaration is merged; since 1.1.32 only new constructors are.
- ADR-0033 rule 5: a built-in is named only with spaces. Up to 1.1.28 the underscore forms were
  allowed when `--strict` was not enabled.
- 1.1.63 (FR-COMP-046 point 5, ADR-0044): a catch-all that is never reached stops the build.
  Up to 1.1.62 the example of point 3 had a clause for `DbError` too, and its `_` was never
  reached.
- 2026-12-13: restated as behaviour (ADR-0048).
- 2026-12-13: compared with FR-COMP-013 and FR-COMP-040. Point 1 gave a shared name to the type
  the signature expects with no word on the built-in types; ADR-0039 rule 7 gives the module's
  own first. Point 4 tied names of one word to builds without `--strict`; only `_` is refused.
