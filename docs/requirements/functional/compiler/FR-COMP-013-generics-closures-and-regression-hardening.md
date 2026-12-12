---
id: FR-COMP-013
title: User-Defined Generic Types, Lexical Closures, and Production Regression Hardening
status: implemented
priority: must
created: 2026-10-26
updated: 2026-12-11
depends_on:
  - FR-COMP-001
  - FR-COMP-002
  - FR-COMP-005
  - FR-COMP-009
  - FR-COMP-012
verified_by: []
---
# FR-COMP-013 — User-Defined Generic Types, Lexical Closures, and Production Regression Hardening

## Statement
The Ridgun language, `ridgunc` compiler, and `ridgun-libs` standard library SHALL provide user-defined generic types, anonymous lexical closures, leak-free cross-thread/agent memory reclamation, transitive subdirectory imports, and fast incremental runtime emission:

1. **User-Defined Generic Sum ADTs and Product Records (`type Name A B = ...`)**:
   - A `type` declaration MAY declare one or more uppercase type parameters (`A`..`Z` or multi-letter type variables listed after the type name) before `=`:
     - Generic Sum ADTs: `type Result T E = Ok T | Err E`, `type Box A = Box A`, `type Maybe A = Some A | Nothing`
     - Generic Product Records: `type Page T = items: [T], total: Int`, `type Pair A B = fst: A, snd: B`
   - Parametric type references (`Result Int String`, `Page User`, `[Box Int]`) SHALL be accepted in `fn ::` signatures, nested record fields, and ADT constructor payloads.
   - **The number of arguments (from 1.1.52, FINDINGS A152).** Where a type is written (a signature, a field, the value of a constructor), a declared type with parameters SHALL be written either alone, for any value of it (`fn :: count Box => Int`), or with as many arguments as it has parameters (`Box Int`, `Pair String Int`). Any other number SHALL stop the build, at the declaration that writes it, with an error that names the type, its number of parameters and the arguments written. The inputs of a signature are grouped by the patterns of the first clause: when a function has more input types than patterns, a type with parameters takes its arguments from the types after it (`fn :: two Box Int Int => Int` with `two b n` is a `Box Int` and an `Int`; `collapse poly param list`, parser.ridgun). The output has no patterns, so beside another type a type with its arguments is in parentheses (FR-COMP-008): `=> (Box Int) Int`; `=> Box Int Int` for `type Box A` is refused. Up to 1.1.51 every word after the name of the type was an argument, and the error came at a use, far from the signature (`expected Box Int String`). Not chosen: reading the output as the inputs are read, the first words as the arguments and the rest as other types. The output has no patterns to say how many types it has, so its reading would depend on the declaration of each type alone: one parameter added to a type would change the meaning of every output that writes it, without an error.
   - Constructing, pattern-matching, reading fields, and updating fields (`with field = val`) on generic ADTs and records SHALL instantiate fresh type variables per use site so that distinct instantiations (`Ok 42` vs `Ok "hello"`, `Page [1, 2] 2` vs `Page ["a"] 1`) unify polymorphically without collision in the same module or function.

2. **Lexical Closures / Anonymous Functions (`(x => expr)`, `(a b => expr)`, `(=> expr)`, `((a b) => expr)`)**:
   - Ridgun SHALL support parenthesized anonymous lambda expressions (`(x => expr)`, `(a b => expr)`, `(=> expr)`, `((a b) => expr)`) as first-class function values (`(A => B)`, `(A, B => C)`, `(=> R)`, `((A, B) => C)`).
   - **Mandatory Parentheses**: Every lambda expression SHALL be enclosed in parentheses `(... => ...)`. Writing an unparenthesized `x => expr` on the right-hand side of `=` SHALL be rejected at compile time with `"lambda expression must be enclosed in parentheses: '(x => expr)'"`.
   - **Zero-Parameter Lambdas (`(=> expr)`)**: Consistent with Ridgun's `fn :: main => ()` rule forbidding `()` before `=>`, a zero-parameter lambda SHALL be written `(=> expr)` and its function type in signatures SHALL be written `(=> Type)`. Writing `(() => expr)` as a lambda or `(() => Type)` in a signature SHALL be rejected at compile time with a clear diagnostic.
   - **Multiple Parameters vs. Tuple Destructuring (`(a b => expr)` vs. `((a b) => expr)`)**: `(a b => expr)` declares a multi-parameter lambda (`(A, B => R)`), whereas `((a b) => expr)` (or `((a, b) => expr)`) declares a 1-parameter lambda that destructures a tuple (`((A, B) => R)`). When a call passes a multi-parameter lambda where a 1-tuple lambda is expected (or vice versa), the typechecker SHALL include an explicit diagnostic note distinguishing `(a b => ...)` from `((a b) => ...)`.
   - **Multi-Line Lambda Bodies**: A lambda MAY place a newline after `=>` followed by an indented multi-statement block (or `|` guard block) before the closing `)`:
     ```ridgun
     map (x =>
       doubled = x * 2
       doubled + offset
     ) [1, 2, 3]
     ```
   - **Uppercase Types vs. Lowercase Values (`(Conn => Conn)` vs. `(conn => conn)`)**: `(Conn => Conn)` is a function type and `(conn => conn)` is a lambda value. Writing uppercase type names `(Conn => Conn)` in an expression or lowercase parameter names `(conn => conn)` in a `fn ::` signature SHALL be rejected at compile time with a clear diagnostic.
   - **A lambda is known by its `=>` (1.1.55, FINDINGS A154).** In an expression, a `(` group whose `=>` stands at the level of the group, after a run of words, literals and groups with nothing else between them, SHALL be read as a lambda. Each parameter is then read on its own: a name, `_` or a tuple of names is taken; any other (a constructor such as `Some x` or `Conn`, a literal, a list, a `:` pattern) SHALL stop the build with a syntax error at that parameter that says a lambda takes names and tuples of names, and that a choice on a value is written as alternatives `(| pattern => ... | _ => ...)` (ADR-0040 point 1). The reading goes on after the `)` of the lambda, so the groups around it close as written. The same head after `=` without parentheses gives the error of the mandatory parentheses, whatever its parameters. A `,`, an operator or a `|` before the `=>` makes the group no lambda (a tuple, alternatives, a guard).
     - Not chosen: keep knowing a lambda by its parameters (all of them names) and add a case for each other parameter. Up to 1.1.54 that was the rule, with one such case (`(Conn => Conn)`, "type signature cannot be used as an expression"); a constructor pattern fell through to the reader of a group, and the error named an outer `(` that was closed. The `=>` is what the writer meant; the parameters are what may be wrong.
   - An anonymous lambda MAY capture immutable local variables and function parameters from its enclosing lexical scope (`offset = 10`, `map (x => x + offset) xs`) and pass them to higher-order functions (`map`, `filter`, `fold`, or user-defined higher-order functions taking `(A => B)`).
   - Captured lexical bindings SHALL be lifted deterministically into partial-application closures compatible with `RMM1`/`RMM2` reference counting so that captured heap values (`String`, `[T]`, ADTs, records) are cloned on capture and dropped when the closure is dropped.

3. **Leak-Free Cross-Thread / Agent Arena Reclamation (`RG-069`) and Built-in `Maybe` (`RG-062`/`RG-063`)**:
   - The native `RMM` 16-arena sharded heap allocator (`x86_64.ridgun`) SHALL reclaim freed blocks across producer/consumer threads (via cross-arena free-list stealing before slab bump-allocation) so that stateful agents (`S M => S`, `S M => S R`) and multi-argument stateless agents (`A B => R`) exchanging heap messages across threads operate in bounded constant memory without accumulating `mmap` slabs.
   - `type Maybe A = Some A | Nothing` SHALL be a built-in polymorphic ADT, allowing `try receive from ag` to return `Some val` or `Nothing` directly without requiring manual `Maybe` boilerplate. It is the last tier of every scope: a module that declares its own `Some` or `Nothing` SHALL use its own where it writes the name alone, and SHALL write the built-in ones with their type, `Maybe.Some` and `Maybe.Nothing` (ADR-0039 rule 7, FR-COMP-045 point 7; up to 1.1.45 the order of the bindings of the checker chose).

4. **Transitive Relative Module Imports in Subdirectories (`RG-025`) and Tail-Recursive `str split` (`RG-091`)**:
   - When a file imports a module from a subdirectory (`import "sub/a"` or `import sub/a`) and that module imports a sibling or nested module (`import b` or `import "b"`), `ridgunc` SHALL resolve transitive imports relative to the importing module's own directory first, falling back to the project root directory.
   - `str split` in `str.ridgun` (`str.ridgunlib`) SHALL use a tail-recursive accumulator loop with a fast first-byte character check (`str_char_at`) before slicing so that splitting long strings does not grow the call stack or allocate redundant intermediate slices.

5. **Cached Native Runtime Image and $\mathcal{O}(N \log N)$ Multi-Module Compilation Speed (`WR-004`)**:
   - `ridgunc` SHALL cache the static native `.rt` runtime binary and linker script in `/tmp` (keyed by compiler runtime version) and reuse the cached image across invocations.
   - All whole-program compiler passes (`parser.ridgun` import expansion and AST qualifying, `typecheck.ridgun` duplicate/signature registration, `analyzer.ridgun` safety summaries, `compiler.ridgun` dead-code reachability, string-pool construction, instruction emission, and dispatch table generation, and `llvm.ridgun` IR emission) SHALL use $\mathcal{O}(N \log N)$ balanced trees (`RStrSet`, `RStrMap`, `RStrIntMap`, `RCgSigMap`, `RFnRefsMap`) and $\mathcal{O}(N)$ prepend-then-reverse accumulators instead of $\mathcal{O}(N^2)$ list appends so multi-module applications compile in seconds within bounded memory, verified by an automated compilation-speed assertion in the test suite.

6. **v0.9.29 Production Regression Hardening (`TL-001`..`TL-003`, `RG-100`, `RG-103`, `RG-104`, `WR-001`..`WR-005`, `CH-001`)**:
   - Partial applications stored in local variables (`f = tag "x"`) and passed to higher-order functions (`apply f r`) SHALL invoke the closure dispatcher without corrupting heap records (`TL-001`).
   - Relational operators `<`, `>`, `<=`, `>=` SHALL support lexicographical `String` comparison in addition to `Int` (`TL-002`).
   - Built-in `Channel` type annotations SHALL unify cleanly with channel handles returned by `new_channel` (`TL-003`).
   - `||map` and `||filter` with closures capturing outer variables SHALL dispatch each list element in parallel across worker threads (`RG-100`).
   - Logical `and` and `or` SHALL short-circuit so the right-hand operand is not evaluated when the left-hand operand determines the result (`RG-103`).
   - Function parameters SHALL shadow same-named 1-argument functions (`WR-002`), 1-argument functions and mixfix operators sharing a prefix word SHALL coexist (`WR-003`), extra arguments to multi-word functions SHALL report an arity mismatch on the resolved function name (`WR-001`), and top-level parse errors SHALL include the source file, function context, and token excerpt (`CH-001`).
   - `write_file` SHALL create new files with mode `0644` (`0666` before `umask`) and preserve existing file permissions on overwrite (`WR-005`).
   - `stable deps` and `ridgunc` `.stable/deps/` resolution SHALL prefer direct top-level dependencies over nested transitive `.stable/deps/<dep>/.stable/deps/` copies (`RG-104`).

## Rationale
- Production feedback from Solstice identified five concrete blockers and ergonomic gaps:
  1. Cross-thread agent memory growth (`RG-069`) when producer and worker threads hash to different allocator arenas.
  2. Re-opened `try receive from` ergonomics (`RG-062`), transitive subdirectory imports (`RG-025`), and `str split` performance (`RG-091`).
  3. Missing user-defined generic types (`type Result T E`, `type Page T`), forcing persistence layers to use agents as untyped wrappers.
  4. Missing lexical closures (`(x => ...)`), forcing repetitive manual context threading across handlers.
  5. Compilation latency across multi-module SDK builds.

## Acceptance Criteria
1. **AC-1 (User-Defined Generic ADTs & Records)**: Declaring and using `type Result T E = Ok T | Err E` and `type Page T = items: [T], total: Int` with multiple concrete instantiations in the same program compiles, typechecks, and runs with expected output.
2. **AC-2 (Lexical Closures)**: Anonymous lambdas (`(x => x + k)`, `(a b => a + b + prefix)`) capturing outer `Int`, `String`, or record variables work in `map`, `filter`, `fold`, and user-defined higher-order functions without memory leaks.
3. **AC-3 (Zero Cross-Thread Agent Leak — `RG-069` & Built-in `Maybe` — `RG-062`)**: Sending and receiving 50,000+ heap messages (`String` and records) through stateful agents (`S M => S R`) and 2-argument agents completes with max RSS $\le 16\text{ MB}$ (zero extra 4 MB `mmap` slabs beyond startup baseline), and `try receive from ag` works without declaring `type Maybe`.
4. **AC-4 (Transitive Subdirectory Imports — `RG-025` & Fast `str split` — `RG-091`)**: `main.ridgun` importing `sub/a.ridgun` which imports sibling `b.ridgun` compiles and runs cleanly, and `str split` splits multi-thousand-part strings in tail-recursive $\mathcal{O}(N)$ time.
5. **AC-5 (Regression Battery)**: Dedicated regression tests for `RG-069`, `RG-025`, `RG-091`, `RG-062`, generic types, and closures pass under `python3 tests/run.py` and `./bin/stable test`.
