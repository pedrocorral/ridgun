---
id: FR-COMP-013
title: User-Defined Generic Types, Lexical Closures, and Production Regression Hardening
status: implemented
priority: must
created: 2026-10-26
updated: 2026-12-25
depends_on:
  - FR-COMP-001
  - FR-COMP-002
  - FR-COMP-005
  - FR-COMP-009
  - FR-COMP-012
verified_by: []
---
# FR-COMP-013 — User-Defined Generic Types, Lexical Closures, and Production Regression Hardening

Until 2026-12-13 this text named the files and the internal types of the compiler that do each
part, and mixed the rule with its history. It now says what a program can write, what the build
answers and what a run costs (ADR-0048).

## Statement
The language, the compiler `ridgunc` and the standard library `ridgun-libs` give: generic types
declared by the user; anonymous functions that capture the names around them; memory given back
across threads and agents with no leak; imports that follow the folder of the importing file; and
a runtime that is built once and kept.

1. **Generic sum types and records declared by the user (`type Name A B = ...`).**
   - A `type` declaration may declare one or more type parameters in capitals (`A`..`Z`, or type
     variables of several letters, listed after the name of the type) before `=`:
     - Generic sum types: `type Result T E = Ok T | Err E`, `type Box A = Box A`,
       `type Maybe A = Some A | Nothing`
     - Generic records: `type Page T = items: [T], total: Int`, `type Pair A B = fst: A, snd: B`
   - A type written with its arguments (`Result Int String`, `Page User`, `[Box Int]`) is
     accepted in `fn ::` signatures, in the fields of records inside records, and in the values of
     constructors.
   - **The number of arguments.** Where a type is written (a signature, a field, the value of a
     constructor), a declared type with parameters is written either alone, for any value of it
     (`fn :: count Box => Int`), or with as many arguments as it has parameters (`Box Int`,
     `Pair String Int`). Any other number stops the build, at the declaration that writes it. The
     error names the type, its number of parameters and the arguments written.
     The inputs of a signature are grouped by the patterns of the first clause. When a function
     has more input types than patterns, a type with parameters takes its arguments from the
     types after it (`fn :: two Box Int Int => Int` with `two b n` is a `Box Int` and an `Int`).
     The output has no patterns. So beside another type, a type with its arguments is in
     parentheses (FR-COMP-008): `=> (Box Int) Int`; `=> Box Int Int` for `type Box A` is refused.
   - Building a value of a generic type, matching it, reading its fields and updating them
     (`with field = val`) take fresh type variables at each place of use. So different uses
     (`Ok 42` and `Ok "hello"`, `Page [1, 2] 2` and `Page ["a"] 1`) each get their own types and
     do not collide in one module or one function.

2. **Lambdas, which capture the names around them (`(x => expr)`, `(a b => expr)`, `(=> expr)`,
   `((a b) => expr)`).**
   - An anonymous function in parentheses (`(x => expr)`, `(a b => expr)`, `(=> expr)`,
     `((a b) => expr)`) is a function value like any other (`(A => B)`, `(A, B => C)`, `(=> R)`,
     `((A, B) => C)`).
   - **Parentheses are mandatory**: every lambda is written inside parentheses `(... => ...)`.
     `x => expr` without them on the right of `=` does not build, with the message
     `"lambda expression must be enclosed in parentheses: '(x => expr)'"`.
   - **A lambda of no parameter (`(=> expr)`)**: `fn :: main => ()` writes no `()` before `=>`,
     and a lambda follows the same rule. A lambda of no parameter is written `(=> expr)`, and its
     function type in a signature is written `(=> Type)`. `(() => expr)` as a lambda and
     `(() => Type)` in a signature do not build; each message says the form to write.
   - **Several parameters or one tuple (`(a b => expr)` vs. `((a b) => expr)`)**: `(a b => expr)`
     is a lambda of several parameters (`(A, B => R)`). `((a b) => expr)` (or `((a, b) => expr)`)
     is a lambda of one parameter that takes a tuple apart (`((A, B) => R)`). When a call gives a
     lambda of several parameters where a lambda of one tuple is expected (or the other way), the
     type error has a note that tells `(a b => ...)` from `((a b) => ...)`.
   - **A body of several lines**: a lambda may have a new line after `=>`, and then an indented
     block of several statements (or a block of `|` guards) before the closing `)`:
     ```ridgun
     [1, 2, 3] map (x =>
       doubled = x * 2
       doubled + offset
     )
     ```
   - **Types in capitals, values in small letters (`(Conn => Conn)` vs. `(conn => conn)`)**:
     `(Conn => Conn)` is a function type and `(conn => conn)` is a lambda value. Type names in
     capitals `(Conn => Conn)` in an expression, and parameter names in small letters
     `(conn => conn)` in a `fn ::` signature, do not build; each message says what is wrong.
   - **A lambda is known by its `=>`.** In an expression, a `(` group whose `=>` stands at the
     level of the group, after a run of words, literals and groups with nothing else between
     them, is read as a lambda. Each parameter is then read on its own. A name, `_` or a tuple of
     names is taken. Any other (a constructor such as `Some x` or `Conn`, a literal, a list, a `:`
     pattern) stops the build with a syntax error at that parameter. The error says that a lambda
     takes names and tuples of names, and that a choice on a value is written as alternatives
     `(| pattern => ... | otherwise => ...)` (ADR-0040 point 1). The reading goes on after the
     `)` of the lambda, so the groups around it close as written. The same head after `=` without
     parentheses gives the error of the mandatory parentheses, whatever its parameters. A `,`, an
     operator or a `|` before the `=>` makes the group no lambda (a tuple, alternatives, a guard).
   - A lambda may capture immutable local names and the parameters of the function around it
     (`offset = 10`, `xs map (x => x + offset)`). It may be given to higher-order functions
     (`map`, `filter`, `fold`, or a user's function that takes `(A => B)`).
   - A lambda that captures is a partial application: a function with the captured values
     already given. It follows the `RMM1`/`RMM2` counting of references. A captured value of the
     heap (`String`, `[T]`, ADTs, records) is cloned when it is captured and dropped when the
     lambda is dropped.

3. **No leak of memory across threads and agents; `Maybe` is built in.**
   - The heap of a program has 16 arenas, shared out among its threads. A block that one thread
     frees is used again by another thread before new memory is asked of the system. So agents
     with state (`S M => S`, `S M => S R`) and agents without state of several arguments
     (`A B => R`) that exchange messages of the heap across threads run in bounded, constant
     memory. The program does not pile up blocks taken from the system (`mmap`).
   - `type Maybe A = Some A | Nothing` is a built-in polymorphic type. So `try receive from ag`
     gives `Some val` or `Nothing` directly, and the program declares no `Maybe` of its own. It is
     the last tier of every scope. A module that declares its own `Some` or `Nothing` uses its
     own where it writes the name alone, and writes the built-in ones with their type,
     `Maybe.Some` and `Maybe.Nothing` (ADR-0039 rule 7, FR-COMP-045 point 7).

4. **An import inside a subfolder starts from the importing file; `str split` uses constant
   stack.**
   - A file imports a module from a subfolder (`import "sub/a"` or `import sub/a`), and that
     module imports a sibling or nested module (`import b` or `import "b"`). `ridgunc` looks for
     that second module first in the folder of the module that imports it, and then in the root
     folder of the project.
   - `str split` of the library `str` (`str.ridgunlib`) is a loop of tail calls with an
     accumulator. It checks the first byte before it cuts a slice. So splitting a long text does
     not grow the call stack and makes no slice it does not need.

5. **The runtime is kept between builds; a program of many modules builds in `N log N` time.**
   - `ridgunc` keeps the static native runtime image (`.rt`) and the linker script in `/tmp`,
     under a key that is the version of the runtime of the compiler. Later runs use the kept
     image again.
   - Every pass of the compiler over the whole program takes time that grows at most as
     `N log N` with the size `N` of the program. The passes are: the expansion of imports and the
     qualifying of names; the registration of duplicates and of signatures in the type check; the
     safety summaries of the analysis; the search for the code that is reached; the pool of
     texts; the writing of instructions and of the dispatch table; the writing of LLVM IR. No
     pass has a step that grows as the square of `N`, such as an append to the end of a list
     inside a loop. So an application of many modules builds in seconds and in bounded memory. An
     automated assertion of the build speed in the test suite verifies it.

6. **Regressions of 0.9.29 that stay fixed.**
   - A partial application kept in a local name (`f = tag "x"`) and given to a higher-order
     function (`apply f r`) is called as a function value, and no record of the heap is damaged.
   - The operators `<`, `>`, `<=`, `>=` compare two `String` values in the order of a dictionary,
     as well as two `Int` values.
   - `||map` and `||filter` with a lambda that captures outer names handle the elements of the
     list in parallel, on worker threads.
   - `and` and `or` stop early: the right operand is not evaluated when the left operand decides
     the result.
   - Names:
     - a parameter hides a function of one argument with the same name;
     - a function of one argument and a mixfix operator that share their first word live together;
     - extra arguments to a function of several words give an error of the number of arguments
       that names the function found;
     - a syntax error at the top level names the source file, the function it is in, and a piece
       of the text.
   - `write file` creates a new file with mode `0644` (`0666` before `umask`) and keeps the
     permissions of an existing file when it writes over it.
   - A write gives its result to who called it. `write file path text` and `write bytes path
     bytes` give a `Result () FileErr`: `Ok ()` when every byte was written, and
     `Err e` when the system refuses (no room, no permission, no such folder). They never stop
     the program and never fail in silence; a text the system took in part is written on until
     all of it is written or the system refuses.
     - `type FileErr = path: String, errno: Int, reason: String` is built in as `Result` is: the
       file, the number the system gives (the one `sys open` gives, with no sign, FR-COMP-007)
       and its text.
     - The program says what it does with it: alternatives on `Ok` and `Err`, or `-> ()` to drop
       it. A line that drops it with no word does not build (FR-COMP-014 point 4).
     - `echo` is not part of this and stays as it is.
   - `stable deps`, and the search of `ridgunc` in `.stable/deps/`, take a direct dependency of
     the project before a copy nested inside another dependency
     (`.stable/deps/<dep>/.stable/deps/`).

## Rationale
- Reports from production, from Solstice, named five blockers and gaps:
  1. Memory that grew when agents worked across threads (`RG-069`): the thread that produced and
     the thread that worked had different arenas of the heap.
  2. `try receive from` was awkward to use (`RG-062`, opened again); imports from a subfolder did
     not follow the importing file (`RG-025`); `str split` was slow (`RG-091`).
  3. No generic types declared by the user (`type Result T E`, `type Page T`), so the layers that
     store data used agents as wrappers with no type.
  4. No lambdas that capture (`(x => ...)`), so every handler passed its context by hand.
  5. Slow builds of an SDK of many modules.
- **The number of arguments (point 1).** Not chosen: reading the output as the inputs are read,
  the first words as the arguments and the rest as other types. The output has no patterns to say
  how many types it has, so its reading would depend on the declaration of each type alone: one
  parameter added to a type would change the meaning of every output that writes it, without an
  error.
- **A lambda is known by its `=>` (point 2).** Not chosen: keep knowing a lambda by its parameters
  (all of them names) and add a case for each other parameter. The `=>` is what the writer meant;
  the parameters are what may be wrong.

## Acceptance Criteria
1. **AC-1 (generic sum types and records declared by the user)**: a program declares and uses
   `type Result T E = Ok T | Err E` and `type Page T = items: [T], total: Int` with several
   concrete types in the same program. It builds, passes the type check and runs with the
   expected output.
2. **AC-2 (lambdas that capture)**: lambdas (`(x => x + k)`, `(a b => a + b + prefix)`) that
   capture an outer `Int`, `String` or record work in `map`, `filter`, `fold` and in a user's
   higher-order function, with no leak of memory.
3. **AC-3 (no leak across threads with agents — `RG-069`; built-in `Maybe` — `RG-062`)**: 50,000
   or more messages of the heap (`String` and records) are sent to and received from agents with
   state (`S M => S R`) and agents of 2 arguments. The run ends with a peak resident memory of
   16 MB or less (no 4 MB block taken from the system with `mmap` beyond those of the start), and
   `try receive from ag` works with no `type Maybe` declared.
4. **AC-4 (imports from a subfolder — `RG-025`; fast `str split` — `RG-091`)**: `main.ridgun`
   imports `sub/a.ridgun`, which imports its sibling `b.ridgun`; the program builds and runs.
   `str split` splits a text of several thousand parts with tail calls, in time that grows as the
   number of parts.
5. **AC-5 (regression battery)**: the regression tests for `RG-069`, `RG-025`, `RG-091`,
   `RG-062`, generic types and lambdas pass under `tests/run.ridgun` and `./bin/stable test`.

## Deviations of the installed compiler
Checked on 1.1.68, 2026-12-13. The text above is the rule; these are the places where the
compiler does not follow it.
- Point 2, the message for a pattern as a lambda parameter: it shows the alternatives as
  `(| pattern => ... | _ => ...)`, and `| _ =>` does not build (FR-COMP-038).
- Point 3, a module with its own `Some`: under a signature that expects `Maybe Int`, a bare
  `Some n` in a pattern is read as the built-in's and builds. In a call it is the module's own,
  as the rule says.
- Point 6, the mode of a new file: `write file` makes it `0644` under a umask of 000 too, so the
  mode is not "`0666` before `umask`". Under a umask of 077 it is `0600`.
- Point 6, a call with too many arguments: `add two 1 2 3` for a function of two says
  "'<expr>' is not a function"; it does not name `add two` and the number it takes.
- Point 5, the runtime image kept in `/tmp`: no `.rt` file is written there; the build keeps an
  object file of the runtime in `/tmp` and the programs it built under `~/.cache/ridgun`.
- Point 6, `||map` with a lambda that captures: in parallel over 64 elements, not over 4
  (FR-COMP-009, deviations).
- Point 6, the result of a write: `write file` and `write bytes` give `()`, and when the system
  refuses they say nothing and the program goes on (ASSUMPTIONS A225; the executor's reading of
  1.1.68.179, not a run of this session).

## History
- 2026-12-13: names written with `_` (`new_channel`, `write_file`), `map` with the function
  first and `tests/run.py` were left from before 1.1.32; corrected.
- Points 3 to 5 each answer a report from production. Point 3: `RG-069` (memory across threads),
  `RG-062` and `RG-063` (built-in `Maybe`). Point 4: `RG-025` (imports from a subfolder),
  `RG-091` (`str split`). Point 5: `WR-004` (speed of the build).
- 0.9.29: point 6, the reports in the order of its lines: `TL-001` (partial applications),
  `TL-002` (texts compared), `TL-003` (`Channel`), `RG-100` (`||map` and `||filter` with
  lambdas), `RG-103` (`and`, `or`), `WR-002` (a parameter hides a function), `WR-003` (a function
  and an operator share a word), `WR-001` (the number of arguments), `CH-001` (syntax errors at
  the top level), `WR-005` (`write_file`), `RG-104` (`.stable/deps/`).
- 1.1.46 (ADR-0039 rule 7): the built-in `Maybe` is the last tier of every scope. Up to 1.1.45
  the order of the bindings of the type check chose between a module's `Some` and the built-in.
- 1.1.52 (FINDINGS A152): the number of arguments of a type. Up to 1.1.51 every word after the
  name of the type was an argument, and the error came at a use, far from the signature
  (`expected Box Int String`).
- 1.1.55 (FINDINGS A154): a lambda is known by its `=>`. Up to 1.1.54 a lambda was known by its
  parameters, all of them names, with one case for another parameter (`(Conn => Conn)`, "type
  signature cannot be used as an expression"). A constructor pattern fell through to the reading
  of a group, and the error named an outer `(` that was closed.
- 2026-12-13 (ADR-0048): restated as behaviour. The names of the files, passes and internal
  types of the compiler left the text.
- 2026-12-13: compared with FR-COMP-014 and FR-COMP-038. The example of a lambda of several
  lines gave the function to `map` first (it does not build since 1.1.32): the collection is
  first now, and the example runs. The alternatives of the lambda message end in `otherwise`.
- 2026-12-25 (the owner's decision): point 6, a write gives its result. The owner asked what
  Linus Torvalds would do with `write file "informe.txt" texto` when the file cannot be written,
  and took that answer: the function gives the failure to who called it, and the compiler does not
  let it be dropped with no word (the kernel's `__must_check`). Why: until now the program went on
  as if it had written, and the data was lost with nobody told. Not chosen: the program stops
  with a message (the requirements session wrote that on this day and the owner withdrew it; it
  takes the choice from who called, and a server would end because a line of a log could not be
  written); silence, as it was. `write bytes` follows `write file` because it is the same act
  (the requirements session). What it costs: every program that writes `write file` alone on a
  line no longer builds until it says what it does with the result. A step in which that is a
  warning first was told to the owner and is not here: no stage of the compiler gives a warning,
  every diagnostic stops the build (design 02, Diagnostics), so the line is refused at once and
  the message gives the two ways to write it (the requirements session; the owner may overrule).
