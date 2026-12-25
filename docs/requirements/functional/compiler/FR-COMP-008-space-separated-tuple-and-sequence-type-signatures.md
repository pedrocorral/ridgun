---
id: FR-COMP-008
title: Unified Space-Separated Tuple and Sequence Type Signatures
status: implemented
priority: must
created: 2026-10-22
updated: 2026-12-13
depends_on:
  - FR-COMP-003
  - FR-COMP-005
verified_by: [TS-COMP-008]
---
# FR-COMP-008 — Unified Space-Separated Tuple and Sequence Type Signatures

## Statement
The Ridgun language and the `ridgunc` / `stable` toolchain have one type syntax for argument
sequences and tuples. Space-separated types (`T1 T2 ... Tn`) are written without redundant commas
or outer parentheses in return types, in list brackets, and in parenthesized tuple types:

1. **Space-Separated Return Types After `=>`**:
   - `=>` gives the result of a signature (FR-COMP-038: `->` flows, `=>` gives).
     **Deviation of the installed compiler** (checked on 1.1.68): `->` is still taken in the
     place of `=>` in a signature and in a function type.
   - A declared generic type takes its arguments first: `=> Box Int` is one type and
     `[Box Int]` a list of them. Beside another type it is in parentheses: `=> (Box Int) Int`
     (FR-COMP-013). The rules below are for types that take no arguments.
   - After `=>` in a `fn ::`, `op ::`, or prefixless signature, two or more
     space-separated type expressions `T1 T2 ... Tn` are the return type. It is a tuple/sequence
     with one element for each of them, equivalent to `(T1, T2, ..., Tn)`:
     ```ridgun
     fn :: parse header String => Int Int [String String] String
     -- Canonical equivalent:
     fn :: parse header String => (Int, Int, [(String, String)], String)
     ```
   - Each component `Ti` may be any valid type expression: a concrete or user-defined type
     (`Int`, `String`, `RExpr`), a polymorphic type variable (`A`..`Z`), a list type (`[...]`),
     or a parenthesized type (`(...)`).

2. **Space-Separated Tuple Elements Inside List Types (`[T1 T2 ... Tn]`)**:
   - Inside list brackets `[...]`, two or more space-separated (or comma-separated) type
     expressions `[T1 T2 ... Tn]` are a list of tuples with one element for each of them,
     equivalent to `[(T1, T2, ..., Tn)]`:
     ```ridgun
     [String String]        -- equivalent to [(String, String)]
     [Int String Bool]      -- equivalent to [(Int, String, Bool)]
     [[Int Int] String]     -- equivalent to [([(Int, Int)], String)]
     ```

3. **Space-Separated Tuple Elements Inside Parentheses (`(T1 T2 ... Tn)`)**:
   - Inside a parenthesized type expression `(...)`, two or more space-separated (or
     comma-separated) type expressions `(T1 T2 ... Tn)` are a tuple with one element for each of
     them, equivalent to `(T1, T2, ..., Tn)`. The exception is when the parentheses contain a
     function arrow `=>`: that is a first-class function type `(T1 T2 => Ret)`. A
     generic type with its arguments is that type, not a tuple: `(Box Int)`,
     `(Result A String)` (FR-COMP-013). Example:
     ```ridgun
     fn :: fst (A B) => A
           fst (a, _) =  a

     fn :: transform (Int [String String]) => Bool
     ```

4. **Top-Level Input Sequence vs. Nested Tuple Parameter**:
   - Before `=>` in a signature, the space-separated types of
     `fn :: compute Int String Int => Bool` are the top-level input sequence (3 positional
     arguments). Parentheses around a part of them, as in
     `fn :: compute (Int String) Int => Bool`, group that part into a single nested tuple
     parameter slot (2 positional arguments, where the first is a 2-tuple).

5. **100% Backward Compatibility & Canonical Normalization**:
   - The space-separated syntax (`Int Int [String String] String`) and the traditional
     parenthesized/comma-separated syntax (`(Int, Int, [(String, String)], String)`) are one
     type. Both have the same canonical type string `"(Int, Int, [(String, String)], String)"`.
   - All existing Ridgun code that uses `(T1, T2)` and `[(T1, T2)]` stays 100% valid, and is
     interchangeable with the space-separated notation.

## Rationale
- **Conceptual Unity**: In Ridgun, a parameter list `Int String Int` and a tuple
  `(Int, String, Int)` are both typed sequences (`seq`). To require `Int String Int` on the left
  of `=>` and force `(Int, Int, [(String, String)], String)` on the right of `=>` added
  punctuation noise for no reason.
- **No ambiguity**: a declared generic type knows how many arguments it takes, so `Box Int` is
  read as that type and what follows it as the next one (FR-COMP-013); with more arguments than
  parameters the build stops and asks for parentheses. A tensor writes its arguments in
  brackets (`Tensor[Float * 3 * 3]`; the form with parentheses is gone, FR-COMP-020 point 1,
  2026-12-25), and a list in brackets (`[T]`). Every type
  token starts with an uppercase letter (`A`..`Z`, `Int`, `String`), `[`, or `(`, while function
  and operator words are lowercase, so types side by side never collide with operator words.

## Acceptance Criteria
1. **AC-1 (Space-Separated Return Types)**: A signature that returns several space-separated
   types (including mixed identifiers, `[...]` lists, and `(...)` tuples, such as
   `=> Int Int [String String] String`) parses, typechecks, compiles, and runs identically to
   `=> (Int, Int, [(String, String)], String)`.
2. **AC-2 (List of Tuples `[T1 T2 ...]`)**: A list type with space-separated element types
   (`[String String]`, `[Int String Bool]`) parses and typechecks identically to
   `[(String, String)]` and `[(Int, String, Bool)]`.
3. **AC-3 (Parenthesized Space-Separated Tuples `(T1 T2 ...)`)**: Parenthesized tuple types
   `(A B)` and `(Int [String String] String)` work in parameter positions, return types, and
   nested type positions.
4. **AC-4 (Backward Compatibility)**: Existing signatures that use explicit commas and
   parentheses (`(Int, Int, [(String, String)], String)`) continue to pass `stable check` and
   `stable test` without modification.

## History
- 2026-12-13: restated as behaviour (ADR-0048). The name of the source file that made the
  canonical type string left point 5.
- 2026-12-13: compared with FR-COMP-013 and FR-COMP-038. Points 1 and 2 and the rationale said
  that types side by side are always a tuple and never a type with its argument; FR-COMP-013
  gives a declared generic type its arguments. `->` was written as a second arrow of a
  signature; FR-COMP-038 gives it one meaning, and the compiler still takes it.
