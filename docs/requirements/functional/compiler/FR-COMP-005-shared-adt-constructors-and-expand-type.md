---
id: FR-COMP-005
title: Shared ADT Constructor Names Across Types, Open Type Extensions (expand type), and Automatic Function Clause Merging
status: implemented
priority: must
created: 2026-10-21
updated: 2026-10-21
depends_on:
  - FR-COMP-003
  - FR-COMP-004
verified_by: [TS-COMP-005, TS-COMP-007, TS-UNIT-001]
---
# FR-COMP-005 — Shared ADT Constructor Names Across Types, Open Type Extensions (`expand type`), and Automatic Function Clause Merging

## Statement
The Ridgun language and `ridgunc` compiler SHALL support constructor name reuse across distinct `type` declarations, open type extension via `expand type`, and automatic clause merging for `fn ::` / `op ::` declarations:
1. **Shared Constructor Names Across Multiple `type` Structures**:
   - Multiple `type` declarations MAY define sum variants with the same constructor name (such as `Error`, `Var`, `Lit`, `Nothing`, `Empty`), even with different payload types or arities:
     ```ridgun
     type ParseResult = Ok Int   | Error String
     type DbResult    = Rows Int | Error Int String
     type Expr        = Var String | Lit Int
     type Pattern     = Var String | Lit Int | Wild
     ```
   - Pattern matching and constructor calls SHALL resolve shared constructor names using the expected column type from the enclosing `fn ::` or `op ::` signature (and also allow optional `TypeName.CtorName` qualification).
2. **Open Type Extensions (`expand type`)**:
   - `expand type UpperName = ...` SHALL extend an existing sum ADT (`type UpperName = ...`) with additional variant constructors, or extend an existing product record (`type UpperName = field: Type, ...`) with additional fields:
     ```ridgun
     type Error = IoError String | Timeout Int
     expand type Error = AuthError String | DbError Int String

     type ServerConfig = host: String, port: Int
     expand type ServerConfig = tls: Bool, max_conns: Int
     ```
   - `expand` SHALL be a contextual keyword before `type` at top level so existing identifiers named `expand` remain valid.
3. **Automatic `fn ::` / `op ::` Clause Merging (Without `expand fn`)**:
   - Declaring additional clauses for an existing function or operator via standard `fn ::` / `op ::` syntax SHALL merge the new clauses into the function definition:
     ```ridgun
     fn :: format_err Error         => String
           format_err (IoError msg) =  "IO: {msg}"
           format_err (Timeout ms)  =  "Timeout: {ms}ms"
           format_err _             =  "Unknown error"

     fn :: format_err Error                => String
           format_err (AuthError user)     =  "Auth denied: {user}"
     ```
   - When merging clauses, specific pattern clauses (matching a constructor, literal, cons cell, or tuple) SHALL be ordered ahead of catch-all wildcard/variable clauses (`_` or bare variable) from the earlier declaration so extended variants are matched before default fallbacks. Above, `DbError` falls to `_`.
   - A catch-all that the merged clauses leave nothing to take is never reached, and SHALL stop the build like any such clause (FR-COMP-046 point 5, ADR-0044, from 1.1.63). Clauses are merged only within one module (ADR-0030), so the declaration that wrote the catch-all can remove it. Up to 1.1.62 this example had a clause for `DbError` too, and its `_` was never reached.
4. **Type-Name Variants Without Redundant Constructor Names (`type Something = String | Int | MyStruct Real Int`)**:
   - In `type` and `expand type` sum declarations, a variant whose name is a built-in type (`String`, `Int`, `Real`/`Float`, `Bool`, `Char`) or another declared `type` / record with no extra type arguments after it SHALL represent a direct member of that type without requiring a duplicate constructor name (such as `Int Int` or `String String`):
     ```ridgun
     type Something = String | Int | MyStruct Real Int
     expand type Something = Bool
     ```
   - Values of a type-name variant MAY be passed either directly as bare values (`describe "hello"`, `describe 42`, `describe True`) or via explicit type-constructor application (`describe (String "hello")`, `describe (Int 42)`), and pattern matching SHALL support both literal patterns (`describe "admin"`, `describe 0`) and typed patterns (`describe (String s)`, `describe (Int n)`, `describe (Bool b)`).
5. **Natural-Language Spaces in `fn ::` Declarations, Built-in Calls, and Filenames (`" "` $\neq$ `"_"` & `--strict` Enforcement)**:
   - `fn ::` declarations and clauses SHALL accept multi-word function names separated by spaces (e.g., `fn :: describe something Something => String`, `fn :: project name => String`, `fn :: sum variadic Int... => Int`) in addition to single-word/underscore names when `--strict` is not enabled.
   - A call of a name of several words SHALL have each word in the place its declaration gives it, as an operator does (`digits end "x" 3` for `fn :: digits end String Int`); a call with a word out of place SHALL be refused with a message that names the declaration. A local SHALL NOT be a word of the name, except its first word (ADR-0031).
   - Spaces (`" "`) and underscores (`"_"`) in user-defined function and operator names SHALL NEVER be treated as equivalent: a function declared with spaces (`fn :: report build status`) is distinct from `report_build_status`, and calling `report_build_status` (or vice versa) SHALL fail compilation with an undefined function error.
   - Standard built-in functions and `test` assertions SHALL be callable with spaces (`assert equals a b`, `assert true cond`, `str len s`, `str slice s a b`, `read file path`, `write file path text`, `cmm live blocks`, etc.); a built-in SHALL be named only with spaces: a `_` written is part of the name in every name, so `str_len s` names no declaration and SHALL fail with a message that gives the name with spaces (ADR-0033 rule 5; up to 1.1.28 the underscore forms were allowed when `--strict` was not enabled).
   - Under `--strict` mode, `_` SHALL be forbidden in all `fn ::` / `op ::` declarations AND in all function calls and function references (including built-ins), while remaining permitted in parameter names and local variable bindings (`my_var = 1`, `input_path`, tensor subscripts `a_i`).
   - `stable` and `ridgunc` SHALL support source and test filenames containing spaces (such as `src/test/ridgun/test basics.ridgun`, `src/test/ridgun/test core language.ridgun`, `src/test/ridgun/test parallel and tensors.ridgun`, and `src/test/ridgun/test strings.ridgun`).

## Rationale
- Allowing constructor names like `Error`, `Var`, `Lit`, and `Empty` to be reused across types eliminates artificial Hungarian prefixes (`PatVar`, `EVar`, `TyVar`) and leverages Ridgun's mandatory tabular type signatures for type-directed disambiguation.
- Allowing bare type names (`String | Int | MyStruct Real Int`) inside `type` and `expand type` avoids redundant `Int Int` / `String String` declarations and lets callers pass `"hello"` or `42` directly without boilerplate wrapper calls.
- Supporting `expand type` together with standard `fn ::` clause merging solves the Expression Problem cleanly without introducing redundant `expand fn` keywords.
- Supporting spaces instead of `_` in `fn ::` declarations, built-in calls, and filenames makes Ridgun code read consistently like natural language across functions, operators, and modules.

## Acceptance Criteria
1. **AC-1 (Shared Constructors)**: Two or more `type` definitions sharing constructor names (`Error`, `Var`, `Lit`) typecheck, pattern-match, and execute without collision.
2. **AC-2 (`expand type` for ADTs and Records)**: `expand type` adds new constructors to sum ADTs and new fields (with accessors and `with` updates) to product records.
3. **AC-3 (Automatic `fn ::` Clause Merging)**: Subsequent `fn ::` declarations for the same function merge their clauses ahead of base catch-all `_` clauses.
4. **AC-4 (Type-Name Variants)**: `type Something = String | Int | MyStruct Real Int` accepts bare `"hello"` / `42` as well as `String "hello"` / `Int 42`, and matches both literal patterns and `(String s)` / `(Int n)` patterns at runtime.
5. **AC-5 (Natural-Language Spaces in `fn ::`, Built-ins, and Filenames)**: Multi-word `fn ::` definitions, space-separated built-in/test calls (`assert equals`, `str len`, `read file`), and space-separated test suite filenames (`test basics.ridgun`, `test core language.ridgun`, `test parallel and tensors.ridgun`, `test strings.ridgun`) pass `stable check` and `stable test`.
