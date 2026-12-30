# Ridgun Language Specification

## Overview

Ridgun is a functional, parallel-first language with natural language operators and strong static typing. Its syntax draws inspiration from Haskell and ML family languages while introducing novel constructs for parallelism and human-readable operator definitions.

Key characteristics:
- **Natural language operators** — Operators read like English sentences
- **Implicit parallelism** — Parallel execution is a syntactic primitive, not a library call
- **Strong static typing** — All types are declared in signatures
- **Pattern-style definitions** — Functions and operators are defined by equations

---

## Comments

Single-line comments use `--`:

```ridgun
-- This is a comment
```

---

## Strings

Ridgun has two string literal types with different interpolation behavior.

### Interpolated Strings (double quotes)

Double-quoted strings support **inline code interpolation** using `{expr}`. The expression inside braces is evaluated and its result is inserted into the string.

```ridgun
name = "Ridgun"
"Hello, {name}!"                         -- "Hello, Ridgun!"
"Sum is {sum 3 4}"                       -- "Sum is 7"
"Nested: {factorial 5} done"             -- "Nested: 120 done"
```

To include a literal brace inside `"..."`, either escape it with a backslash (`\{` and `\}`) or double it (`{{` and `}}`):

```ridgun
"Shell expansion: \$\{VAR:-default\}"    -- "Shell expansion: ${VAR:-default}"
"This is {{not interpolated}}"           -- "This is {not interpolated}"
"Use \{ \} or {{}} for literal braces"   -- "Use { } or {} for literal braces"
```

### Raw Strings (single quotes)

Single-quoted strings are **raw** — no interpolation is performed. All characters are treated as literal text, including braces.

```ridgun
'Hello, {name}!'                         -- "Hello, {name}!"
'{this is just pure chars}'              -- "{this is just pure chars}"
'No {interpolation} here'               -- "No {interpolation} here"
```

### Summary

| Syntax | Interpolation | Use case |
|---|---|---|
| `"..."` | Yes — `{expr}` (escape braces with `\{`/`\}` or `{{`/`}}`) | Dynamic strings with embedded expressions |
| `'...'` | No — all literal | Static text, templates, regex patterns |

---

## Program Structure

All executable code in Ridgun must live inside a function or operator. The `main` function is the **required entry point** for program execution.

```ridgun
fn :: main => ()
      main = echo "Hello, Ridgun!"
```

A Ridgun source file may contain only:
- `import` statements
- `type` definitions
- `fn` and `op` declarations and definitions
- A `main` function as the entry point

No loose top-level expressions are allowed. Everything that runs must be called from `main`.

### CLI Usage

```
ridgunc <command> [options] <file.ridgun>
```

| Command | Status | Purpose |
|---|---|---|
| `run <file.ridgun>` | ✅ Active | Compile and execute a Ridgun source file |
| `check <file.ridgun>` | ✅ Active | Type-check and analyze static strategies without running |
| `build <file.ridgun> [-o binary] [--target arch]` | ✅ Active | Build standalone native ELF64 executable |
| `build --lib <file.ridgun> [-o out.ridgunlib]` | ✅ Active | Build reusable Ridgun library (`.ridgunlib` & `.so`) |
| `build --so <file.ridgun> [-o out.so]` | ✅ Active | Build native ELF64 shared library (`ET_DYN` `.so`) |
| `version` / `--version` | ✅ Active | Show compiler version and target architecture |
| `help` / `--help` | ✅ Active | Show usage information |

Common options include `--strict` / `-S` (enforce strict canonical Ridgun syntax rules) and `--target x86_64-linux` / `arm64-linux`. Project-level workflows (`build`, `test`, `check`, `format`, `deps`, interactive REPL) are provided by `stable`.

---

## Functions & Operators

Functions and natural-language/infix operators are declared by a type signature ending in `=> <return_type>`, followed by one or more equations (`cases`). The leading `fn ::` and `op ::` prefixes are **optional**:

- **Canonical prefixless form** (starts at column 0):
  ```ridgun
  list len [A]    => Int
  list len []     =  0
  list len (_:xs) =  1 + (list len xs)

  swap A with B => (B, A)
  swap x with y =  (y, x)
  ```
- **Explicit prefixed form** (`fn ::` / `op ::`, starts at column 0 with clauses aligned at column 6):
  ```ridgun
  fn :: sum Int Int => Int
        sum a   b   =  a + b

  fn :: format app err AppErr        => String
        format app err (IoError msg) =  "IO:{msg}"
  ```
- **Natural-language spaces in `fn ::`, built-ins, and filenames (`FR-COMP-005`)**:
  - `fn ::` declarations and calls support multi-word names separated by spaces (`fn :: format app err AppErr => String`, `fn :: project name => String`), just like `op ::` and prefixless declarations.
  - Operator words (`and`, `or`, `xor`, `not`, `shl`, `shr`, `rotl`, `rotr`) can be words of a function name in any position (`fn :: mask xor Int Int`, `fn :: not empty [Int] => Bool`). A call is read as that function when its words form a known name with the right number of arguments (`mask xor 6 3`); everywhere else the words are operators (`a xor b`). `not` and `with` work the same way: where the tokens spell a declared name that holds them (`loaded or not 1 []`, `with record r 2`), they are words of that name; elsewhere `not` negates and `with` updates a record.
  - The first word of a multi-word call may also be a local variable: in `is ok err = err kind eq (kind err) KNone`, the words `err kind eq` form the known name, and `err` is not read as the subject of a call of `kind`.
  - Built-in runtime and test functions can be called with spaces (`assert equals a b`, `str len s`, `read file p`, `cmm live blocks`) while keeping `_` forms backward-compatible.
  - First-class multi-word function references (`xs map double val`, `xs ||map double val`, `xs filter is even`, `xs fold add pair 0`: the collection first, FR-COMP-005) and `.ridgun` filenames with spaces (`src/test/ridgun/test core language.ridgun`) are supported natively by `ridgunc` and `stable`.

### Polymorphic Type Variables (`A`..`Z`) & Contextual Keywords (`type`, `with`)

To guarantee zero lexical ambiguity between operator words and type parameters in both prefixed (`op ::`) and prefixless signatures:
- **Every type token in a signature starts with an uppercase letter** (or `[...]` / `(...)`):
  - **Single uppercase letters (`A`..`Z`)** denote **polymorphic type variables** (e.g., `[A]`, `(A, B)`, `(A => B)`, `swap A with B => (B, A)`). Repeated occurrences of a type variable across parameters are unified at each call site and substituted into the return type.
  - **Multi-character capitalized identifiers** (`Int`, `String`, `Bool`, `RExpr`, `Tensor`) denote concrete or user-defined types.
  - **Every name of a type is a type.** A name of more than one letter in a signature, in a field or in a value of a constructor is a declared type (of this module or of one it imports, with its module or without), a built-in type, or, in a type declaration, one of its parameters (`type Page Item`). Any other name is a build error at the declaration that writes it: it is not read as a type variable.
- **Every lowercase token** (or operator symbol `+`, `-`, `*`, `/`, `%`) in a top-level signature is part of the function or mixfix operator name.
- **Keywords and names.** A keyword is the keyword only where its form starts; anywhere else the same word is a name (a word of a declared name, a parameter, a local, a field, a parameter of a lambda):
  - `fn`, `op`, `hardware`, `import` and `type` start a declaration: each is the keyword only as the first word of a line that declares with it (`type` also after `expand` or `opaque`), with `::` after `fn`, `op` and `hardware`, and the name of the type after `type`.
  - `with` is the keyword in its forms (`r with f = v`, `Tensor[...] with v`, `with timeout ... do`); `do` only at the end of the header of a quota.
  - `not`, `and`, `or`, `xor`, `otherwise` and `mut` are keywords everywhere and never name anything. One written where a name is bound is a syntax error that names it.
- **What binds is a name or a pattern.** A token that cannot start a pattern, written where a pattern stands (a parameter of a clause, an alternative), is a syntax error that names it; it is never read as `_`. The left of `=` in `x = e` and `mut x = e` is a name or a pattern; any other token there is a syntax error that names it.
- A top-level signature with **one leading lowercase identifier** followed only by types before `=>` is a prefix function (`fn`); any signature with **two or more lowercase words** or operator symbols interleaved with types before `=>` is a mixfix/infix/postfix operator (`op`).

The declaration and definition are separate:
- **Declaration** (`fn ::`) — specifies the name, parameter types, and return type
- **Definition** — binds parameter names and provides the implementation

---

## Operators

Operators are Ridgun's distinctive feature. They are **named with natural language** and defined with `op ::`. Unlike traditional operators (`+`, `-`), Ridgun operators are multi-word expressions that read like sentences.

### Syntax

```
op :: <natural language signature with types> -> <return_type>
      <natural language pattern with params> = <body>
```

### Basic Example

```ridgun
-- Declaration: "add [Int] to [Int]" returns an Int
op :: add Int to Int => Int
      add a to b = a + b
```

Usage would read as: `add 3 to 5` → `8`

The words between typed parameters (`to`, `and`, `in`, etc.) are **keywords of the operator** — they are part of the operator's identity and must appear at call sites, **each in the place the declaration gives it**: `add 3 to 5` calls `add Int to Int`; `add to 3 5` is an error that names the template (ADR-0031). The same holds for a `fn ::` name of several words (`fn :: digits end String Int` is called `digits end "x" 3`). The longer name comes first, then the shorter: a word, also a local variable, is a word of a name when the call then fits that name's template (with a variable `port`, `net local port c` calls `net local port`); where the template puts an operand, the word is an operand (`digits s (i + 1) end` calls the three-parameter `digits`). A word in parentheses is never a word of a name: `digits (end) 5 3` gives the variable `end` to `digits`, and `(digits end) 5 3` is the name `digits end` (ADR-0031 rule 3).

A call is read in the scope of the module where it is written: locals, the module's own names, the modules its file imports, what those offer with `export`, the prelude, the built-ins (ADR-0036 point 5). A name of a module that is not imported there never changes how the words are read (ADR-0031, FR-COMP-012).

### Parallel Operators (`||`)

Operators can express **parallel execution** as a first-class concept using `||`:

```ridgun
-- Solve two configs in parallel with named DAG bindings (|| expr -> var)
op :: solve Conf and Conf in parallel => Res, Res
      solve a and b in parallel     =  res_a, res_b
        || solved a                 -> res_a
        || solved b                 -> res_b
```

Key elements:
- **Multiple return values** — `=> Res, Res` declares two return values
- **`|| expr -> var` block** — Binds sub-computations to result names (`where` is eliminated; `||` unifies all parallel branches)
- **`->`** — Assigns the result of a parallel sub-computation to a variable (or tensor slice `-> out[i, j]`)
- `||` is **conditional parallelism** (see *Parallelism Primitives*): branches that need nothing of each other may run at the same time; a branch that needs the value of another runs after it

### Direct Parallel Pipe Block (`|| expr`)

When an expression or function directly returns a tuple of parallel computations without intermediate variable names, `||` lines appear directly after `=`:

```ridgun
-- Solve two configs in parallel and return their results as a tuple
op :: another way to solve two Conf Conf in parallel => Res, Res
      another way to solve two a b in parallel =
        || solved a
        || solved b
```

Each `||` line may run at the same time as the others (conditional parallelism, see *Parallelism Primitives*). Results are collected in declaration order.

### Operator Overloading

Existing operators (including built-in ones like `+`) can be overloaded for new types:

```ridgun
-- Overload + for Complex numbers
op :: Complex + Complex => Complex
      a + b = (real a) + (real b) + complex_i * ((imaginary a) + (imaginary b))
```

### Precedence

**A call binds tighter than every operator.** A call is a function, or an operator of words, with
its operands. Then come the operators of the language, by level; a higher level binds tighter.

| Level | Operators | Joined | Read as |
|---|---|---|---|
| call | a function or an operator of words with its operands | — | `tenfold 2 + 1` is `(tenfold 2) + 1`; `add 3 to 3 * 2` is `(add 3 to 3) * 2` |
| 5 | `*` `/` `%` `@` `shl` `shr` `rotl` `rotr` `mulhi` `clmul` `clmulhi`; `as` | from the left | `1 + 1 shl 2` is `1 + (1 shl 2)`; `8 / 2 shl 1` is `(8 / 2) shl 1`; `a * b as U8` is `(a * b) as U8` |
| 4 | `+` `-` `::` from the left; `:` from the right | | `2 + 3 * 4` is `2 + (3 * 4)` |
| 3 | `==` `!=` `<` `>` `<=` `>=` | not joined | `a == b == c` does not build |
| 2 | `not` | before its operand | `not a == b` is `not (a == b)` |
| 1 | `and` `or` `xor` | from the left | `6 and 3 + 1` is `6 and (3 + 1)`; `a or b and c` is `(a or b) and c` |
| 0 | `->` | the pipe | below every other |

- **A shift is a product.** `shl` and `shr` multiply and divide by a power of two, and stand at the
  level of `*` and `/`.
- **`and`, `or` and `xor` are one level**, read from the left: `a or b and c` is `(a or b) and c`.
  Write the parentheses when the other reading is meant.
- **`and`, `or` and `xor` are below the comparisons**, on truths and on the bits of whole numbers
  alike. So `x and 7 == 0` is read `x and (7 == 0)`, which does not build (a whole number and a
  truth); write `(x and 7) == 0`.
- **An operand of a call that is a formula takes parentheses**: `add (1 + 2) to 6`. Written
  `add 1 + 2 to 6` it does not build.
- A word operator is an operator only where no name takes it as one of its words: `a xor b`, and
  `mask xor 6 3` with `fn :: mask xor Int Int`.

The compiler keeps this order in one table (`operators`, in `common/builtins.ridgun`); the table
above is written from it (2026-12-29). Its examples were run on 1.1.68.193, but those of `as`, of
`a == b == c` and of `mask xor`, which are taken from the note of that table. The table that
stood here before put the symbolic operators above a call and the operators of words below
everything, which the compiler never did, and did not name `shl` or `shr`.

### Operator Chaining & Idiomatic Left-to-Right Pipelines (`->`) (`FR-COMP-014`)

Operators and functions that transform values or sequences can be **chained left-to-right** so data flows naturally from source to destination without nested right-to-left parentheses (`h (g (f x))`) or disposable intermediate variables (`st1`, `st2`, `st3`).

#### 1. The Recommended Idiomatic Ridgun Pipeline Style (`2b`)

Ridgun unifies infix left-operand invocation and explicit `->` pipeline stages into the same AST. While all four forms below are valid and equivalent, **Form `2b`** (starting naturally with a subject + operation on the left, chaining subsequent transformations with `->`, and binding the final result with `-> target`) is the **recommended idiomatic Ridgun style**:

```ridgun
-- Recommended idiomatic style (2b):
xs map (x => x * 2) -> filter (x => x > 6) -> compact limit 14 -> results

-- Equivalent unified forms (all normalize to the exact same AST):
xs -> map (x => x * 2) -> filter (x => x > 6) -> compact limit 14 -> results  -- (2) explicit -> from subject
xs map (x => x * 2) filter (x => x > 6) compact limit 14 -> results           -- (1) contiguous infix chain
map xs (x => x * 2) -> filter (x => x > 6) -> compact limit 14 -> results     -- (3) prefix start + -> chain
```

Multi-stage pipelines can also be written across indented continuation lines starting with `->`:

```ridgun
raw_nums map (x => x * 3)
  -> filter (x => x >= 12)
  -> fold (acc x => acc + x) 0
  -> total_sum
```

#### 2. Universal `->` First-Argument Rule & Collection Combinators

- **Universal Rule for Functions & Operators**: Any value coming from the left of `->` (or left of an infix call `x op a b`) enters as the **first argument** of the right-hand function or operator:
  - `x -> f a b` $\equiv$ `x f a b` $\equiv$ `f x a b`
  - The value before a name is its first operand whatever follows the name, the value of a call included, so names read left to right: `w low up` $\equiv$ `low w up` $\equiv$ `up (low w)`. A value is applied to what follows it only when no name after it takes it. A name that takes operands at the head of a call is its callee: a constructor, a function or an operator (`plus double 3 4` $\equiv$ `plus (double 3) 4`); a name without operands is a value (`greeting low up` $\equiv$ `up (low greeting)`). A local function is applied to a call in parentheses, `k (low up)`, and two calls side by side are written `(f x) (g y)` (FR-COMP-014 point 1).
  - Works seamlessly for both `fn ::` declarations and `op ::` mixfix declarations without duplicating signatures.
  - If a downstream function needs the piped value at a non-first parameter position, an explicit `_` placeholder places the piped value at `_` (`payload -> write file output_path _ -> ()`).
- **Collection Combinators (`map`, `||map`, `filter`, `||filter`, `fold`)**: They are operators whose first operand is the collection: `op :: [A] map (A => B) => [B]`, `op :: [A] filter (A => Bool) => [A]`, `op :: [A] fold (B A => B) B => B` (the function, then the initial value). By the universal rule the collection comes from the left of the name or of `->` (`xs map f`, `xs -> map f`, `xs filter g`, `xs fold f init`, `xs -> fold f init`); a name of one word written first takes its operands in that order too (`map xs f`, `fold xs f init`). `m_ij map f in place` writes the elements of a tensor in place and gives the whole tensor; `m_(,) map f` maps every element, `m_(, arg) map f` and `m_(arg,) map f` go along the rows and the columns and give `f` each row or column: `arg` marks the dimension `f` takes (FR-COMP-010 point 3). fold reads its collection by the same rule: `m_(, arg) fold f init` gives `f` the value so far and each row in order, and `m fold f init` every element. A subscript that leaves no dimension to go along (`m_(3, arg) map f`) does not build: a row goes whole to a function with no map (`f m_(3,)`). Up to 1.1.31 they were functions with the function first (`map f xs`, `fold f init xs`), and the reader turned the operands around when the collection came first; that exception is gone (ADR-0033 point 4).
- **Agent Stages (`-> send to`, `-> ask to`)**: Piping into `-> send to ag` or `-> ask to ag` passes the left value as the message (`[5, 10, 15] -> sum int list -> send to worker_ag`).
- **Terminal Variable Binding (`-> var`)**: When a pipeline statement in a sequential block ends with `-> var` (where `var` is a local variable name rather than a declared function), it binds `var` (`var = <pipeline_result>`) for the remainder of the block.

#### 3. Sequence Masks in Pipelines (`-> (+ _ _ +) ->`)

When a stage returns a multi-value sequence or tuple, a sequence mask stage (`-> (+ _ _ +) ->`) filters its elements (`+` keeps a position, `_` discards it) and unpacks the selected tuple directly into a multi-argument downstream function:

```ridgun
parse header packet "v0.9.9" -> (+ _ _ +) -> combine code msg -> status_line
```

#### 4. `_ =`-Free Side-Effect Statements & Explicit Unit Discard (`-> ()`)

In sequential blocks, side-effect statements (`echo`, `shell exec`, `log info`, `print error lines`, `sys mkdir`, etc.) are written directly **without `_ =` boilerplate**:

```ridgun
verify strict if enabled strict_mode input_path
s_errs -> format type errors -> print error lines
echo "[ridgunc --strict] {input_path}: {err_c} error(s) found."
sys exit 1
```

A line never leaves a `Result` with no word: it may say that the call failed. `write file` and `write bytes` give one, and so may a function of your own. Read it by alternatives, or leave it with `-> ()`; without either the program does not build:

```ridgun
(write file "report.txt" text) ->
  | Ok _ => echo "written"
  | Err e => echo "{path e}: {reason e}"
write file "notes.txt" text -> ()
```

`Err` holds a `FileErr`, a built-in type with the file, the number the system gives and its text: `type FileErr = path: String, errno: Int, reason: String`.

When the **final expression** of a `=> ()` function calls a helper that returns a non-`()` value (such as `shell exec : String => Int`), append `-> ()` to evaluate the expression, discard its return value, and yield `()`:

```ridgun
fn :: exec built run Int => ()
      exec built run 0   =  shell exec "./target/app" -> ()
      exec built run _   =  sys exit 1
```

#### 5. Point-Free Sequence Operator Chaining

Operators that return sequences can also be chained point-free:

```ridgun
op :: Int Int switch -> Int Int
      a   b   switch =  b   a

op :: Int Int invariant -> Int Int
      a   b   invariant =  a b switch switch
```

> **Note:** `->` and `=>` are both accepted as return type separators in `fn ::` / `op ::` headers. In expressions, `->` is the left-to-right pipeline and binding operator, while `=>` introduces lexical closures `(x => expr)`.

---

## Type System

### Type Signatures

Type signatures appear in declarations after `fn ::` or `op ::` (or without a prefix):

```
fn :: <name> <type1> <type2> ... => <return_type1> <return_type2> ...
op :: <words and types mixed> => <return_type1> <return_type2> ...
```

- Parameters are positional; types appear where parameters are expected.
- **Unified Tuple and Sequence Type Syntax (`FR-COMP-008`)**:
  - In Ridgun, an argument list `T1 T2 ... Tn` and a tuple `(T1, T2, ..., Tn)` represent the same underlying compound type: an ordered, fixed-size sequence of typed values (`seq`).
  - Therefore, space-separated types and comma-separated tuple types are **100% interchangeable** across return types, list brackets, and parenthesized tuples:
    - **Return types after `=>` / `->`**:
      ```ridgun
      fn :: parse header String => Int Int [String String] String
      -- 100% equivalent to:
      fn :: parse header String => (Int, Int, [(String, String)], String)
      ```
    - **Lists of tuples (`[T1 T2 ... Tn]`)**:
      ```ridgun
      [String String]        -- equivalent to [(String, String)]
      [Int String Bool]      -- equivalent to [(Int, String, Bool)]
      ```
    - **Parenthesized tuples (`(T1 T2 ... Tn)`)**:
      ```ridgun
      fn :: fst (A B) => A
            fst (a, _) =  a
      ```
  - **Why this has zero syntactic ambiguity**: Unlike Haskell/ML (where juxtaposition `Maybe Int` denotes type application), parameterized types in Ridgun use explicit parentheses (`(Maybe Int)`), and lists (`[T]`) and tensors (`Tensor[Float * 3 * 3]`) use brackets. Moreover, every type token starts with an uppercase letter (`A`..`Z`, `Int`, `String`), `[`, or `(`, while function and operator words are lowercase. Thus, `T1 T2` never conflicts with type constructors or operator keywords.
- The `=>` (or `->`) arrow separates input types from the return type.

### Built-in Types

| Type | Description |
|---|---|
| `Int` | 64-bit signed integer (`-9223372036854775808 .. 9223372036854775807`) |
| `Real` | Real number |
| `Bool` | Boolean |
| `Char` | Single Unicode character (UTF-8) |
| `String` | Text string (UTF-8) |
| `Complex` | Complex number |
| `Tensor` | Mutable N-dimensional tensor (`Real` elements, CPU) |
| `Tensor_GPU` | Mutable N-dimensional tensor (`Real` elements, GPU) |

> [!NOTE]
> All text in Ridgun is UTF-8 encoded by default. `Char` represents a single Unicode codepoint, `String` is a sequence of `Char`.

### Int Literals (`FR-COMP-016`)

- A decimal literal (`42`, `1_000_000`, `64_KB`) must lie in `0 .. 9223372036854775807` after its unit suffix is applied. A larger literal is a compile error: `integer literal '<text>' is out of range for Int (-9223372036854775808 .. 9223372036854775807)`.
- `9223372036854775808` is valid only after a unary minus: `-9223372036854775808` is the `Int` minimum. `0 - 9223372036854775808` is the same compile error.
- A hexadecimal literal (`0xFF00`, `0x7FFF_FFFF_FFFF_FFFF`) is the 64-bit two's-complement bit pattern of its digits: `0x8000000000000000` is the `Int` minimum and `0xFFFFFFFFFFFFFFFF` is `-1`. More than 16 significant hex digits is a compile error.
- `str_to_int` returns the exact 64-bit value. It ignores leading and trailing ASCII whitespace and every `_`, accepts one `+` or `-` sign (after the prefix for `0x`), and returns `0` for text that is not a number or does not fit in `Int`.

### Bool Literals

`Bool` has two primitive values:

```ridgun
True                                     -- boolean true
False                                    -- boolean false
```

`True` and `False` are constructors — they can be used in expressions, passed as arguments, and pattern-matched:

```ridgun
fn :: is valid Int => Bool
      is valid n =
        | n > 0     => True
        | otherwise => False
```

### Logical Operators

Ridgun uses **word-based lowercase** logical operators instead of symbolic ones:

| Operator | Meaning | Example |
|---|---|---|
| `and` | Logical conjunction | `a and b` |
| `or` | Logical disjunction | `a or b` |
| `xor` | Exclusive or | `a xor b` |
| `not` | Logical negation | `not a` |

```ridgun
result = True and False                  -- False
result = True or False                   -- True
result = True xor True                   -- False
result = not False                       -- True
```

These are infix keyword operators with standard boolean semantics.

### Native Collection Types

#### Lists

Lists are a built-in **immutable** recursive type with dedicated syntax. No manual ADT definition is needed. Lists are suited for functional data processing, symbolic computation, and recursive algorithms. For mutable numeric computation, see **Tensors** below.

**Type syntax:** `[type]` — a list of elements of the given type.

```ridgun
fn :: sum list [Int] => Int
fn :: reverse [Int] => [Int]
```

**Literal syntax:** `[elem1, elem2, ...]` — a list literal. `[]` is the empty list.

```ridgun
fn :: my list => [Int]
my list = [1, 2, 3, 4, 5]
```

**Cons-pattern matching:** `(x:xs)` — destructures a list into its head `x` and tail `xs`. `[]` matches the empty list. Use `_` as a wildcard that matches but does not bind.

```ridgun
fn :: sum list [Int] => Int
      sum list []     = 0
      sum list (x:xs) = x + sum list xs

fn :: list length [Int] => Int
      list length []     = 0
      list length (_:xs) = 1 + list length xs
```

**Concatenation:** `::` joins two lists (or sequences).

```ridgun
fn :: append [Int] [Int] => [Int]
      append a b = a :: b
```

**Sorting by keys (`FR-COMP-021`):** `sort by ints xs keys` and `sort by texts xs keys` return the elements of `xs` ordered by a parallel list of keys. Element `i` of `xs` has key `i` of `keys`. To sort a list by itself, pass it twice.

```ridgun
fn :: sort by ints [A] [Int] => [A]
fn :: sort by texts [A] [String] => [A]

fn :: by age [Person] => [Person]
      by age ps = sort by ints ps (ps map age)
```

- Both sorts are stable: elements with equal keys keep their order.
- `sort by texts` orders like `<` on Strings: byte by byte, and a prefix comes first (`"Z" < "a" < "ab"`).
- The result is a new list. `xs` and `keys` do not change.
- Lists of different lengths stop the program with `runtime error: sort by: the lists have different lengths` (exit status 1).
- Both run natively (a merge sort in the runtime), without a Ridgun call per comparison.

#### Tensors

Tensors are Ridgun's native **mutable** N-dimensional indexed type. They generalize vectors, matrices, and higher-dimensional arrays into a single type. Elements are `Real` by default.

**Element types (`FR-COMP-020`):** a tensor holds elements of any type. A tensor of numbers (`Int`, `U16`, `U32`, `U64`, `I8`, `I16`, `I32`, `I64`, `Usize`, `Real`, `Float`) stores one 64-bit number per element. A tensor of other elements (`String`, `Bool`, `Char`, lists, tuples, records, ADTs) stores one value per element. Both have any number of dimensions. `Tensor_GPU` holds numbers only: another element type is a compile error (`FR-COMP-018`).

**Sized integers (`FR-COMP-031`):** `Tensor[U16]` and `Tensor[U32]` store 2 and 4 bytes per element, as `Tensor[U8]` stores 1. Each is its own type, compatible only with a tensor of the same element type. An element reads as an `Int`; writing an `Int` outside the range stops the program (`runtime error: U32 element out of 0..4294967295`). In element-wise expressions their arithmetic wraps at the width of the type.

**Bytes (`FR-COMP-022`):** `Tensor[U8]` (`Tensor[Byte]` is the same type) stores one byte per element, like `[]byte` or `Vec<u8>`. Reading an element gives an `Int` in 0..255; writing an `Int` outside 0..255 stops the program with `runtime error: U8 element out of 0..255` (exit status 1). A `Tensor[U8]` is only compatible with another `Tensor[U8]`: a parameter of type `Tensor[Int]`, `Tensor` or `Tensor[T]` does not take it. `@`, element-wise and bitwise operators, row and column slices and maps are not available on it. A `Tensor[U8]` that is indexed, shown, hashed or turned into a list must be a variable, a call, an allocation or a copy (`t_ij`).

```ridgun
frame = Tensor[U8 * 4]
frame_(0) = 22
s = tensor to str frame                     -- the 4 bytes as a String
t = tensor from str "hello"                 -- Tensor[U8 * 5]
png = tensor u8 from list [137, 80, 78, 71] -- fixed bytes; a value outside 0..255 is a runtime error
crc = crc32 range t 0 5 0                   -- CRC-32 (IEEE, as zlib), 0..4294967295
crc2 = crc32 range s 2 4 (crc32 range s 0 2 0)  -- chained: same as crc32 range s 0 4 0
```

```ridgun
names = Tensor[String * 3]          -- ["", "", ""]
names_(0) = "ana"
grid = Tensor[Bool * 2 * 3]         -- every element False
visits = Tensor[Visit * 10] with Visit "ana" 1
board = Tensor[Char * 8 * 8] with '.'
cube = Tensor[Int * 2 * 3 * 4] with 7
```

- **Initial values.** An allocation without an initial value gives every element the default of its type: `0` for numbers, the character of code 0 for `Char`, `""` for `String`, `False` for `Bool`, `[]` for lists. Tuples, records and ADTs have no default, so `Tensor[Visit * n]` without `with` is a compile error. `Tensor[T * dims] with v` makes a tensor with every element equal to `v`, for any element type; `v` must have type `T`. 
- **Reads and writes.** `t_(i)` and `t_(i, j)` read and write an element in place in constant time. A tensor is passed to and returned from functions by reference. An index outside the shape (`i < 0` or `i >= d`) stops the program with `runtime error: tensor index out of range` on stderr and exit status 1, on every tensor; this includes row and column slices (`m_(r,)`, `m_(,c)`). A negative index does not count from the end.
- **Sending tensors.** What crosses to another agent is copied in every part that is or holds mutable data, at any depth: a message sent to an agent (`send`, `ask`), the initial state of an agent or a sink, what the step of a new agent captured, and the reply of an agent (also `agent state` of a sink). A tensor is copied wherever it is, in a list, a tuple, an ADT or a record, and what holds it is rebuilt; every other part is shared. Writes on one side never reach the other (ADR-0041; up to 1.1.52 a tensor inside a list, an ADT or a record in a message was a compile error).
- **Lists.** `tensor from list xs` copies a list into a one-dimensional tensor: a list of numbers gives a numeric tensor, any other list gives a tensor of its elements. `tensor to list t` copies a tensor into a list: it gives all its elements, in row order, whatever they are and however many dimensions it has. Both run natively, without a Ridgun loop per element. A tensor literal (`Tensor [...]`) holds numbers only: all `Int` gives a `Tensor[Int]`, all `Real` a `Tensor[Real]`, and a literal that mixes `Int` and `Real` is a compile error (write `1.0`, not `1`).
- **Showing and comparing.** `echo` shows a tensor of non-numeric elements as a list of its elements, and `==` compares the elements. `echo` and string interpolation show a numeric tensor with its element type: `Tensor(shape=[2, 2], data=[1, 2, 3, 4])` for `Int`, `Tensor(shape=[2], data=[1.5, 2.5])` for `Real`. A tensor whose element type is not known is not shown (see element typing below).
- **Numbers only.** Einsum (`@`), arithmetic, matrix products, element-wise and bitwise operators, row and column helpers, and parallel writes (`|| expr -> out[i]`) need tensors of numbers. On a tensor of non-numeric elements they are compile errors, for example `einsum (@) needs a tensor of numbers, got a tensor of String`.
- **Shape patterns.** `(Tensor[String * r * c] g)` and `(Tensor[String * n] v)` match by rank and bind the dimensions, as for numeric tensors. A pattern that writes its rank takes only the tensors of that rank, so a function on `Tensor[String]` (a type that does not write its rank) needs a clause for the other ranks too, `_` or a name; on `Tensor[String * 2]` (rank 1) the pattern of rank 1 is enough (FR-COMP-046 point 2, from 1.1.63).
- **Not yet supported:** the ARM64 backend (its runtime has no `Real` or GenTensor support yet).


**Element typing (`FR-COMP-020` §2):** reading `t_(i ...)` gives the element type of `t`. An element of a `Tensor[Real * n]` is a `Real`: `echo t_(0)` prints the number and `t_(0) + 1.0` type-checks. Writing a value of another type, such as `t_(0) = 1` on a `Real` tensor, is a compile error. A tensor whose element type is not known (a parameter typed `Tensor`) takes a tensor of any element type, as `Tensor[A * n]` does, and its elements are not computed with: reading or writing an element, an element-wise expression, a reduction (`tensor sum`), a product (`@`) and showing it need the element type, and are build errors that ask for it (`Tensor[Int * n]`). The element type is known at compile time (FR-COMP-020); up to 1.1.36 such elements were read as `Int`, and a `Real` tensor passed to a `Tensor` parameter gave the bits of its numbers.

**Literal syntax:** `Tensor` followed by nested brackets. The nesting depth determines the dimensionality.

```ridgun
v = Tensor [1, 2, 3]                    -- 1D (vector), shape: (3)
m = Tensor [[1, 2], [5, 3]]              -- 2D (matrix), shape: (2, 2)
t = Tensor [[[1, 2], [3, 4]],            -- 3D tensor, shape: (2, 2, 2)
            [[5, 6], [7, 8]]]
```

**Indexing:** Both chained and comma-separated indexing are supported.

```ridgun
val = m[0][1]        -- chained indexing: row 0, col 1
val = m[0, 1]        -- comma indexing: equivalent
row = m[0]           -- slice: entire first row
```

**Mutation (in-place):** Tensors are mutable — elements and slices can be modified in place (PyTorch/NumPy style).

```ridgun
m[0, 1] = 5.0                            -- set element
m[0] = Tensor [10, 20]                   -- set entire row
```

**Tensor contraction (`@`):** The `@` operator performs Einstein summation. Subscript indices on each operand define the contraction:

- An index that appears in more than one operand is summed.
- An index that appears in one operand only survives in the result, in order of first appearance (`A_ki @ B_ij` has shape `(k, j)`).
- When every index is summed, the result is a tensor of shape `[1]`.
- An operand has one index per dimension, one letter or more (`M_ij @ V_j` is a matrix times a vector); a known rank that differs from the number of its indices is a build error.
- The operands are `Tensor[Int]` or `Tensor[Real]`; the result has their element type.

```ridgun
-- A has shape (s, d, f), B has shape (n, d, f)
-- Shared indices: d, f → contracted (summed)
-- Result T has shape (s, n)
T = A_sdf @ B_ndf

-- Equivalent to: np.einsum('sdf,ndf->sn', A, B)
```

**The algebra of indices (FR-COMP-010 point 2):** a statement whose result is written with letters (`b_ji = …`, `… -> b_ji`) and a product `@` read the letters as indices.

- The order of the letters of the result says where each dimension goes: `b_ji = a_ij` and `a_ij -> b_ji` are the transpose of `a`; with more dimensions, any order (`u_kij = t_ijk`). A product takes the order of its result too: `a_ij @ g_jk -> c_ki`.
- In parentheses a letter alone is an index, a value is a number or `letter=value`, and `letter=a..b` is that index from `a` to `b`: `a_(i, j, 3) -> b_ji`, `a_(i, j=j) -> b_i`, `a_(i, k=0..2) @ g_(k=0..2, l) -> c_il`.
- These do not build: a letter alone when a name of that word is in scope; an index the result lacks that no other operand of `@` sums (`a_(i, j) -> b_i`: write `a_(i, j=j) -> b_i`); a letter given a value that the result has; a letter of the result that the value does not read; `letter=…` in any other statement.
- The result makes the tensor `b` when the value is a tensor, and binds the name `b_ji` when it is not (`sum_sq = 0`). A value that reads no letters is named as it is, one letter for each dimension (`b_ji = f x`).
- A tensor of values (not of numbers) is put in another order of its dimensions only when that is their order.

Written **without indices**, `A @ B` is the matrix product of two tensors of rank 2, the same as `A_ik @ B_kj`; a chain `A @ B @ C` is `(A @ B) @ C`. A known rank other than 2 is a build error; for other ranks write the indices.

Contraction works across **multiple tensors** in a single expression:

```ridgun
-- A(a,b,c), B(a,b,c), C(a,b,c,d)
-- Shared: a, b, c → contracted. Result R has shape (d)
R = A_abc @ B_abc @ C_abcd

-- Equivalent to: np.einsum('abc,abc,abcd->d', A, B, C)
```

**Hadamard operations (`+`, `-`, `*`, `/`):** Arithmetic operators with subscript indices perform **element-wise** operations. Matching indices align dimensions; unmatched indices are broadcast.

```ridgun
-- Element-wise multiply: same shape, same indices
H = A_ij * B_ij                          -- shape (i, j)

-- Broadcasting: B has fewer dimensions
S = A_ij * B_j                           -- B broadcasts along i

-- Element-wise add
C = A_ij + B_ij

-- Element-wise divide
D = A_ij / B_j                           -- B broadcasts along i
```

This eliminates the need for `unsqueeze`, `expand_dims`, or manual reshaping — the indices **are** the broadcasting rules.

**Element-wise expressions (`FR-COMP-031`):** the operators `+ - * / %`, `and or xor`, `shl shr rotl rotr` take tensor reads and numbers, with any depth, and the whole expression runs as one loop:

```ridgun
fn :: mix Tensor[U32 * n] Tensor[U32 * n] => Tensor[U32 * n]
      mix d a =  (d_i xor a_i) rotl 16        -- one letter for one dimension

s = (a_ij * k) + 1                            -- a number is used for every element
m = (a_ij shr 4) and 0xFF
```

- Every tensor of an expression has the same element type. `U8`, `U16` and `U32` wrap and rotate at 8, 16 and 32 bits; `Int` and `U64` at 64; `Real` takes `+ - * /` with `Real` numbers.
- A shift or rotation count is taken modulo the width; `shr` is logical; `/` and `%` by zero give 0.
- A tensor read has the subscripts of the result, its first ones (`c_i` in `a_ij * c_i`) or its last ones (`b_j` in `a_ij + b_j`).
- Consecutive statements that bind such expressions over tensors of one type run as one loop. A tensor read for the last time, with no other owner, takes the result in place.
- A function that does one such loop and calls itself with the results and one less in its counter (`| k <= 0 = (a, b)` then the statements and `f a1 b1 (k - 1)`) runs as that loop done `k` times, with no call in between. Its other parameters go to the call as they are, or, a number, with a constant added (`at + 4`).
- `t_(index)`, with an element-wise index, reads `t` at the index of each element: `sbox_(x_i)`, `t_((x_i shr 4) and 15)`. The index tensors are integers of any element type; an index outside `t` stops the program.
- `tensor sum e`, `tensor min e` and `tensor max e` give one number from all the elements of an element-wise expression or of a tensor: `tensor sum (a_i * b_i)` is a dot product. The result is an `Int` (a `Real` for `Real` tensors); 0 when there are no elements.

**Bytes and words (`FR-COMP-031`):** `tensor bytes t` gives the bytes of a `Tensor[U8]`, `Tensor[U16]` or `Tensor[U32]` as a `Tensor[U8]`; `tensor u16 from bytes b` and `tensor u32 from bytes b` read the bytes of a `Tensor[U8]` as elements of that width (low byte first; the bytes must be a whole number of elements). `tensor interleave [t0, t1, ...]` puts tensors of one type and one length side by side: element `i * k + j` of the result is element `i` of tensor `j`.

`tensor get le32 b off step n` reads `n` words from the bytes of `b` at `off`, `off + step`, ... and `tensor put le32 b off step w` writes the words of `w` there; the same with `be32`, `le16`, `be16`, `le64` and `be64`.

**Width (`FR-COMP-031`):** `e as U8`, `e as U16`, `e as U32`, `e as U64` give an integer at another width (cut, or widened with zeros): `msg_i xor (w_i as U8)` in an element-wise expression, `n as U16` on an `Int`.

**Writing by index (`FR-COMP-031`):** `t_(index) = value` with an element-wise index writes each value at its index, in the order of the elements: `q_(p_i) = v_i + 1`.

**Writing every element (`FR-COMP-031`, from 1.0.85):** `a_i = e` writes element i of the element-wise expression `e` into element i of the tensor `a`, in place:

```ridgun
a_i = a_i + b_i              -- every element of a
m_ij = m_ij * 2              -- two dimensions
s12_i = (s12_i xor s0_i) rotl 16
```

- The rule is one: **a left side with an index writes the content of a tensor; a left side without one gives a name to a value.** `c = a_i + b_i` is a new tensor named `c`. `mut a` with `a = a_i + b_i` binds the name `a` again; whoever else holds the old tensor does not see it.
- After `a_i = e` the tensor is the same one with new elements: every holder reads them, also the caller that gave it as an argument. It needs no `mut`, and it reserves no tensor.
- `e` is the value it has before the write, also when it reads `a` at other places (`q_i = q_(p_i)`).
- `a` and `e` have the same shape (another shape stops the program) and the same element type (another one does not build; `as U32` changes a width).
- It is a write when `a` is a name in scope and no name `a_i` exists; with no `a` in scope, `r_ij = x_ij xor y_ij` names a new tensor `r_ij`, as before. With a tensor `a` in scope, `a_i = 5` does not build: 5 is not an element-wise expression. (Up to 1.0.84 `a_i = e` named a new value `a_i` and left `a` as it was.)

**Wide and carry-less products:** `a mulhi b` is the high half of the product of two integers taken as unsigned (`*` gives the low half); `a clmul b` and `a clmulhi b` are the low and the high half of the product without carries. They work on `Int`s (64 bits) and element-wise at the width of the element type.

**GPU variant:** `Tensor_GPU` places the tensor on GPU memory for accelerated computation.

```ridgun
g = Tensor_GPU [[1, 2], [3, 4]]
result = g_ij @ g_jk                     -- GPU-accelerated matrix multiply
```

#### Sequences (`seq`)

Sequences are Ridgun's core compound type. A `seq` is an ordered, fixed-size collection of values — essentially a typed tuple. Function and operator parameter lists are implicitly sequences.

```ridgun
-- These parameter types form implicit sequences:
fn :: sum Int Int => Int          -- params: seq(Int, Int)
fn :: process Int Real => Bool   -- params: seq(Int, Real)
```

**Seq binding (`(name)`)** — wrapping a parameter name in parentheses binds all parameters as a single seq variable:

```ridgun
fn :: first of seq Int Int => Int
      first of seq (s)     =  s(+ _)

-- Equivalent without seq binding:
fn :: first of Int Int => Int
      first of s   _   => s
```

**Mask selector (`s(+ _)`)** — extracts elements by mask, where `+` selects a position and `_` skips it:

```ridgun
s(+ _)                -- select 1st, skip 2nd
s(_ +)                -- skip 1st, select 2nd
s(+ _ _ _)            -- select 1st, skip 2nd-4th
s(_ _ _ +)            -- skip 1st-3rd, select 4th
```

**Index selector (`s(0 3)`)** — extracts elements by their zero-based positions:

```ridgun
fn :: extreme points Int Int Int Int => Int Int
      extreme points (s)             =  s(0 3)
```

**Flat join (`:`)** — concatenates two sequences into a single flat sequence:

```ridgun
seq1 = a, b         -- seq(a, b)
seq2 = c, d         -- seq(c, d)
seq1:seq2            -- seq(a, b, c, d)
```

**Nesting (`,`)** — composes sequences as distinct elements (seq of seqs):

```ridgun
seq1, seq2           -- seq(seq(a, b), seq(c, d))
```

**Taking a result apart (`a, b, c = e`)** — binds one name to each value of `e`, as many names as values; `_` stands for a value that is not kept (`a, _, c = three n`). A result of another number of values, or one value, is a build error at the place of `e`. To keep some positions of a longer result, use a sequence mask (`-> (+ _ +) ->`). The same holds for places: `t_(0), u_(1) = two n` writes one place with each value, and a result of another number of values stops the build (from 1.1.64, FINDINGS A177).

### Algebraic Data Types (ADTs)

Ridgun uses **algebraic data types** for user-defined types. There are no classes, methods, or `impl` blocks — functions and operators take types as parameters.

#### Product Types (records) & Record Update Syntax (`with`)

A type with named fields:

```ridgun
type Conf  = host: String, port: Int, tls: Bool
type Point = x: Real, y: Real
```

Fields are accessed by name as functions (`host c`, `port c`), and updated functionally using `with` and `=`:

```ridgun
fn :: get host Conf => String
      get host c    =  host c

-- Functional record update (creates a new Conf with updated fields;
-- mutates in place via Arc::try_unwrap when the record is uniquely owned):
fn :: enable tls Conf => Conf
      enable tls c    =  c with tls = True, port = 443
```

#### Sum Types (variants)

A type with multiple constructors, separated by `|`:

```ridgun
type Result = Ok Int | Err String
type Maybe = Some Int | Nothing
type Color = Red | Green | Blue
```

#### Generic Sum ADTs & Generic Product Records (`FR-COMP-013`)

User-defined Sum ADTs and Product Records may declare one or more uppercase type parameters (`A`..`Z` or capitalized type variable names) between the type name and `=`:

```ridgun
type Result T E = Ok T | Err E
type Maybe A   = Some A | Nothing
type Box A      = Box A
type Page T     = items: [T], total: Int
type Pair A B   = fst: A, snd: B
```

- Parametric type applications (`Result Int String`, `Page User`, `[Box Int]`) can be used in `fn ::` / `op ::` signatures, nested record fields, and ADT constructor payloads.
- A type with parameters is written alone, for any value of it (`fn :: count Box => Int`), or with as many arguments as its parameters (`Box Int`, `Pair String Int`); any other number stops the build at the declaration that writes it (`FR-COMP-013`). Beside another type, a type with its arguments is in parentheses: `=> (Box Int) Int`.
- Constructors (`Ok 42`, `Ok "hello"`, `Page [1, 2] 2`), pattern matching, field accessors (`items p`, `total p`), and functional record updates (`p with total = 10`) instantiate fresh type variables at each call site.
- `type Maybe A = Some A | Nothing` is pre-registered as a built-in polymorphic ADT when not already declared by the user, so `try receive from r` returns `Some v` or `Nothing` without requiring boilerplate declarations (`FR-COMP-013`).
- `type Result T E = Ok T | Err E`, `type Timeout = Timeout`, `type Stopped = Stopped` and `type ReplyErr = Timeout | Stopped` are built in the same way (ADR-0039 rule 7): `receive from timeout r n` gives a `Result T ReplyErr`. A built-in type is the last tier of every scope (ADR-0031 rule 1): a module that declares its own `Ok`, `Err`, `Timeout`, `Stopped` or `Some` uses its own where it writes the name alone, and writes the built-in one with its type (`Result.Ok`, `Timeout.Timeout`, `Maybe.Some`).

#### Unions of Declared Types (`FR-COMP-045`, ADR-0039)

A member of a sum type written as the name alone of a declared type that the module sees, without type parameters, is that type: the sum type is a **union** of its members. A value of a member is a value of the union, with nothing around it; a match over the union takes the constructors of its members and its own. This is the rule of the bare type-name variants (`type Res = String | Int | Gone`, `FR-COMP-005`) for declared types.

```ridgun
type NotFound = NotFound String
type FileErr  = NotFound
type AppErr   = ReplyErr | FileErr

fn :: cause AppErr       => String
      cause Timeout      =  "timeout"
      cause Stopped      =  "stopped"
      cause (NotFound p) =  "not found {p}"

fn :: show Result Int AppErr => String
      show (Ok v)  =  "ok {v}"
      show (Err e) =  "err " + (cause e)
```

- A value of a member holds where its union is expected: a parameter, a result, a field, an operand of a constructor. Not the other way: an `AppErr` given where a `ReplyErr` is expected does not build.
- A type parameter that stands only in the fields of the constructors, not in a function type, follows its member: `Result Int ReplyErr` (what `receive from timeout` gives) holds where `Result Int AppErr` is expected. Lists and tuples follow the same way.
- Only named: a signature does not write `A | B`, and values of two types that meet where no declared type is expected (alternatives that give a local) stop the build with "two types that must be one".
- A member with the name of the type it declares is its constructor (`type Timeout = Timeout`). A member written with its module (`type L = m.T`) alone is an alias of that type (`FR-COMP-012`).
- These do not build, with an error at the declaration: a member that is a type with parameters, a union with type parameters, a union that holds itself through its members, and a union with two constructors of one name and number of fields from two types (a value keeps only the name of its constructor and its number of fields).
- A match takes every constructor of the union, its own and those of its members (from 1.1.56, `FR-COMP-046`, ADR-0040): one that no clause takes stops the build, as for any type.

#### Anonymous Functions & Lexical Closures (`(x => expr)`, `(a b => expr)` — `FR-COMP-013`)

Anonymous functions (lambdas) are written inside parentheses with space-separated parameters followed by `=>` and the body expression (`(x => expr)` or `(a b => expr)`, e.g. `map (x => x + offset) xs`, `fold (acc x => acc + x) 0 xs`) and may capture local variables or parameters from their enclosing lexical scope:

```ridgun
fn :: add offset Int [Int] => [Int]
      add offset k   xs    =  xs map (x => x + k)
```

Five canonical rules govern anonymous functions:

1. **Mandatory parentheses**: Every lambda must be enclosed in parentheses `(... => ...)`. Unparenthesized `x => expr` (such as `f = x => x + 1`) is a compile-time error (`lambda expression must be enclosed in parentheses: '(x => expr)'`). A group is a lambda by its `=>`: its parameters are names, `_` and tuples of names, and any other parameter (`((Some x) => x)`, `(0 => 1)`) is a syntax error at it; to choose on a value, write alternatives `(| Some x => x | None => 0)` (FR-COMP-013, ADR-0040).
2. **Zero-parameter lambdas (`(=> expr)`)**: Ridgun forbids `()` before `=>` in function signatures (`fn :: main => ()`). Consistently, a zero-parameter lambda is written `(=> expr)` (invoked as `thunk ()`), and its type in signatures is `(=> Type)`. Writing `(() => expr)` or `(() => Type)` is a compile-time error.
3. **Multiple parameters vs. tuple destructuring (`(a b => expr)` vs. `((a b) => expr)`)**: `(a b => expr)` is a 2-parameter lambda (such as `fold (acc x => acc + x) 0 xs`), whereas `((a b) => expr)` is a 1-parameter lambda that destructures a tuple (`map ((a b) => a + b) [(1, 2), (3, 4)]`). Mixing them up produces a dedicated type error explaining the difference.
4. **Multi-line lambda bodies**: When `=>` is at the end of the line, the indented block underneath forms a multi-statement (or `|` guard) body closed by `)`:
   ```ridgun
   map (x =>
     doubled = x * 2
     doubled + offset
   ) [1, 2, 3]
   ```
5. **Uppercase types vs. lowercase values**: `(Conn => Conn)` is a function type and `(conn => conn)` is a lambda value. Writing uppercase types `(Conn => Conn)` in an expression or lowercase parameters `(conn => conn)` in a `fn ::` signature is rejected with a clear compile-time error.

Captured bindings are lifted automatically into partial-application closures managed by `RMM1`/`RMM2`.

#### Recursive Types

Types can reference themselves:

```ridgun
type List = Empty | Cons Int List
type Tree = Leaf Int | Node Tree Tree
```

#### Shared Constructor Names Across Types (`FR-COMP-005`)

Multiple `type` declarations can reuse the same variant constructor names (such as `Error`, `Var`, `Lit`, `Nothing`) with the same or different arities. The typechecker disambiguates constructor patterns via the expected parameter type of the column, and resolves constructor calls by argument arity/types and union ADT return types:

```ridgun
type ParseOut = Parsed Int | Error String
type DbOut    = Rows Int   | Error Int String
type MiniExpr = Var String | Lit Int
type MiniPat  = Var String | Lit Int | Wild
```

#### Open Type Extensions (`expand type`) & Automatic `fn ::` Clause Merging (`FR-COMP-005`)

Existing Sum ADTs and Product Records can be extended with `expand type UpperName = ...`:

- **Extending a Sum ADT**: appends new variant constructors to the existing type.
- **Extending a Product Record**: appends new named fields (`field: Type`) and auto-generates their field accessor functions.
- **Type-Name Variants Without Redundant Constructor Names**: in `type` and `expand type` sum declarations, a variant whose name is a bare built-in type (`String`, `Int`, `Real`/`Float`, `Bool`, `Char`) with no extra type arguments after it represents values of that type directly (without writing `Int Int` or `String String`). Callers can pass bare values (`describe "hej"`, `describe 42`) or explicit constructor calls (`describe (String "hej")`, `describe (Int 42)`), and equations can match both literals (`"admin"`, `0`) and typed patterns (`(String s)`, `(Int n)`).
- **Automatic `fn ::` / `op ::` Clause Merging (without `expand fn`)**: re-declaring an existing `fn ::` or `op ::` with new pattern clauses automatically merges those clauses into the existing function definition, placing specific constructor/literal pattern clauses **before** any catch-all (`_` / variable) fallback clause: A second `fn ::` with the same words, the same number of parameters and other types in at least one place is another function, chosen by the types of a call when the program is built, as `op ::` is (`fn :: suma Int Int` and `fn :: suma Real Real` are two functions; FR-COMP-005 point 3).

```ridgun
type Something = String | Int | MyStruct Float Int
expand type Something = Bool

fn :: describe something Something            => String
      describe something "admin"              =  "special_admin"
      describe something 0                    =  "zero_int"
      describe something (String   s)         =  "str:{s}"
      describe something (Int      n)         =  "int:{n}"
      describe something (Bool     b)         =  "bool:{b}"
      describe something (MyStruct ratio cnt) =  "struct:{ratio}:{cnt}"
```

```ridgun
type AppErr = IoError String | Timeout Int

fn :: format app err AppErr        => String
      format app err (IoError msg) =  "IO:{msg}"
      format app err (Timeout ms)  =  "TO:{ms}"
      format app err _             =  "UNKNOWN"

expand type AppErr = AuthError String | DbError Int String

fn :: format app err AppErr              => String
      format app err (AuthError user)    =  "AUTH:{user}"
      format app err (DbError   code db) =  "DB:{code}:{db}"

type AppConfig        = host: String, port: Int
expand type AppConfig = tls: Bool
```

#### Module Namespaces, Qualified Access & Strict Per-Module Import Visibility (`FR-COMP-012`)

Every `.ridgun` file defines a module namespace (derived from its file stem or an explicit `module :: <name>` header), or several, one for each `module ::` line, and may import other modules via `import <mod>` or `import <mod> as <alias>`. A `.ridgunlib` bundle holds the files of a library, each as it was written (ADR-0036 point 2).

1. **Multi-File Modules (`module :: <name>`)**:
   - Multiple files declaring the same `module :: <name>` header (for example, `orm.ridgun` and `orm_changeset.ridgun` both starting with `module :: orm`) share a single logical module namespace `orm` and see each other's types, constructors, record fields, and functions directly (the files the program reads: import a module of several files by its entry file, ADR-0026).
   - One file may hold several modules: a `module ::` line sets the module of the declarations after it, up to the next one. The declarations before the first one are in the module of the file (the root, in the program's file).
   - A module name is one word. A `module ::` line of several words declares a submodule: `module :: pub internals` is the module `internals` inside `pub`, a module of its own that sees `pub` only by an import. It is imported by its words as a path (`import pub/internals`) and messages show it as written (ADR-0028 rule 7, ADR-0036 point 3).
   - An import holds in the file where it is written, as in Scala: the other files of the same module do not see it. In a file of several modules, an import written before the first `module ::` line holds in the whole file, and one written after a `module ::` line holds up to the next. An import that finds no module is an error at its line.
2. **Qualified Access (`mod.Type`, `mod.Constructor`, `mod.field`, `mod.fn`)**:
   - Exported types, Sum ADT constructors, Product Record field accessors, record updates (`with`), and functions can be referenced with a `<mod_or_alias>.` prefix (`http.Config`, `db.Status`, `http.Ok 200`, `http.port cfg`, `http.check status cfg`).
3. **Strict 3-Tier Per-Module Unqualified Name Resolution**:
   - Each module `M` (including the root application module) resolves unqualified types, constructors, record fields, functions, and multi-word calls strictly against `M`'s own import graph in three priority tiers:
     - **Tier 1 — Own Module (`M`)**: Declarations in `M` itself (across all files sharing `module :: M`) always take highest priority.
     - **Tier 2 — Direct Imports of `M`**: If `M` does not define the name, `ridgunc` searches the modules the file of the reference imports (`import D`). If a single direct import `D` defines the name, it resolves unambiguously to `D`'s declaration even if other modules in the compilation unit (transitive dependencies, sibling modules, or the root application) also define the same name. If two or more direct imports of `M` define the same name and `M` does not define it, unqualified references are rejected as ambiguous (`__ambiguous__.<name>`) and must be qualified (`d1.<name>` vs `d2.<name>`).
     - **Tier 3 — What the Direct Imports Offer (`export`)**: Consulted only when neither Tier 1 nor Tier 2 defines the name: the names that the modules of Tier 2 offer with `export m`, followed to their end (FR-COMP-032). What a module imports for its own use is not seen from the modules that import it, so a helper that `solstice` imports internally never reaches `M`, and a direct import in `M` (`import json`) wins over a name an imported module offers with `export`.
     - **Tier 4 — The Prelude (`FR-COMP-024`)**: Consulted only when no module in Tiers 1-3 defines the name. The prelude is the module `prelude`, which `ridgunc` adds to every program; no `import` is needed, and `import prelude` does nothing. It holds generic helpers: `list reverse`, `list take`, `list contains` and `str join`. `list len`, `list drop`, `list nth or` and `list last or` are built-ins since 1.1.54, found in the same last tier (ADR-0033 rule 2), and they take a constant time (FR-COMP-024 point 4). Any other definition of one of these names wins, with no ambiguity error. `ridgunc prelude` prints its source.
   - **Isolation from Unimported Sibling Modules and the Root Application**: Declarations defined only in modules that the file has not imported and that no imported module offers with `export` — including sibling libraries imported by the root application or declarations in the root application itself when compiling an imported library `M` — are invisible to unqualified lookup inside `M` (`__unimported__.<name>`).
4. **Opaque Types (`opaque type`, `FR-COMP-025`)**:
   - `opaque type T = ...` declares a type that other modules can name, hold, pass, store and compare with `==`, but cannot build, match, read or update. Outside the defining module (every file that declares the same `module ::` name), calling a constructor, building a record by position, matching a constructor in a pattern, reading a field with its accessor, using `with`, and `expand type T` are compile errors (`visibility error at FILE:LINE:COLUMN: constructor 'C' of opaque type 'T' is private to module 'm' (used in function 'f')`, at the place of the use, ADR-0035). `_` and plain variables still match opaque values.
   - The defining module exports the functions it chooses, for example a smart constructor that validates its input, so a value of the type is proof that the check was done.
   - `echo` and string interpolation still show the value's constructor and fields; do not rely on `opaque` to keep a secret out of logs.

```ridgun
module :: store

opaque type TenantScope = UnsafeTenantScope String

fn :: sign in String => TenantScope          -- the only way other modules get a TenantScope
      sign in t =  UnsafeTenantScope t
```

---

## Unified `=` Grammar (`(none)`, `|`, `||`) & Local Variables (`FR-COMP-003`)

Every definition or binding in Ridgun — whether a function clause (`fn ::`), an operator clause (`op ::`), an immutable local variable (`x =`), a mutable local variable (`mut x =`), or a guard branch (`| cond =>` / `| otherwise =>`) — ends with `=` and accepts the **exact same four block/expression forms** on the right-hand side:

| Prefix after `=` | Execution Semantics | Meaning |
|---|---|---|
| **Inline `<expr>`** | Single expression (with optional `\|\| expr -> var` lines below) | Evaluates `<expr>` directly (resolving any parallel `\|\|` DAG bindings beneath it). |
| **`(none)`** *(indented lines)* | **Sequential** (top-to-bottom) | Evaluates statements in order (`mut`, assignments, side effects); the last expression is the result. |
| **`\| <cond> = ...`** | **Conditional** (guards & nested decision trees) | Evaluates boolean conditions top-to-bottom until the first `True` branch (or `\| otherwise =`). |
| **`\|\| <expr>`** | **Conditional parallelism** (DAG / tuple) | Evaluates `\|\|` branches at the same time where none needs another and another thread is worth it, else in the order of what each needs (`\|\| expr -> var` for named DAG nodes, `\|\| expr` for parallel tuple results). |

### 1. Guards (`|`) Always Follow `=` (Functions, Operators, Local Variables, and Nested Decision Trees)

Guard blocks (`| cond => ...` and `| otherwise => ...`) **always appear behind an `=`**, unifying function clauses, operator clauses, local variable definitions, and nested conditional trees:

#### Function & Operator Clauses with Guards
```ridgun
fn :: abs Int => Int
      abs n =
        | n < 0     => 0 - n
        | otherwise => n

op :: clamp Int between Int and Int => Int
      clamp x   between lo  and hi  =
        | x < lo    => lo
        | x > hi    => hi
        | otherwise => x
```

#### Local Variable Assignment with Guards
Because `|` is valid after any `=`, local variables can be bound conditionally without needing an `if/else` keyword or a helper function:
```ridgun
discount =
  | is_vip      => 20
  | total > 100 => 10
  | otherwise   => 0
```

#### Multi-Line Sequential Blocks, Deep Decision Trees, and the Column of a Line (FR-COMP-041)
Each guard branch ends with `=>`, so its body can itself be a sequential block (`(none)`), a parallel block (`||`), or **another nested `|` guard block**, which allows decision trees of any depth inside `| cond =>` and `| otherwise =>`.

- **The column of a line ends a list of options** (FR-COMP-041, from 1.1.11), as the layout rule of Haskell does. An *option* is one `|` line of guards or alternatives, or one `||` branch; the *column* of a line is where its first character that is not a space stands.
  - A list of options belongs to the line where its first `|` is.
  - A line further right than that line is part of the current option: its result, a line of its block, or a nested list.
  - A `|` line at the column of the list is the next option of that list.
  - Any other line at that column, or a line further left, ends the list. A line further left can end several lists at once.
  - Several `|` on one line belong to the list that starts on that line: `| n < 0 => -1 | n == 0 => 0 | otherwise => 1`. This is the only case where the column does not decide.
  - `)` and `]` end the lists opened inside them.
  - The line after one that ends with `=`, `=>` or `->` starts further right than that line; otherwise the build stops with a message.
  - A `|` line after lines of a block, and further right than the line that owns the block, starts guards inside that block: guards may follow statements.
  - `|.` and `||.` are not part of the language (up to 1.1.10 they closed a nested level). A written `|.` or `||.` stops the build; `stable format` deletes them.
- The clauses of a function or an operator, and the alternatives on a value, take every value of the type they match (`FR-COMP-046`, ADR-0040, from 1.1.56). A name, `_` and `otherwise` take every value; a type with constructors (a declared type, a record, `Bool`, `Maybe`, `Result`, a union) is taken when every constructor is, each with its fields taken in turn; a list by `[]` with `(x:rest)`; a tuple by every combination of its elements; a literal takes its own value only, so `Int`, `Real`, `String` and `Char` need a name or `_` after their literals; an alternative with a condition (`| p and c =>`) takes nothing, since the build does not read conditions. Clauses or alternatives that leave a value stop the build, held by their function, with one value they do not take written as a pattern (`(Some _)`, `(False, False)`, `(_:_:_)`, `0`). `otherwise` is not needed where the constructors already take every value, and a constructor added to a type later stops the build at every match that does not take it.
- Nothing after `| otherwise =>` is reached, and neither is anything after an alternative whose pattern takes every value with no condition: a name (`| hit => hit`) or a tuple of names and `_` (FR-COMP-038 Alternatives 11 and 13). A `|` line at their column after them stops the build with a message.
- A clause or an alternative that no value reaches stops the build (`FR-COMP-046` point 5, ADR-0044, from 1.1.63): every value it takes is taken by the clauses or the alternatives before it that take every value they take. `f KA = 1`, `f k = 2`, `f KC = 3` stops at `KC`, held by `f`, with its patterns written; remove it, or write it before the clause that takes its values. A clause or an alternative with a condition takes nothing for those after it.
- Alternatives on a tuple of the parameters of a clause, `walk n acc k =  (n, acc, k) ->`, are the clauses of the function (FR-COMP-038 Alternatives 12, from 1.1.5): the compiler lowers them as those clauses, `--strict` refuses those that can be written as clauses, and `stable format` writes them so (`walk 0 a _ =  a`, then `walk m a j =` with guards ending in `| otherwise =>`). Alternatives whose condition is followed by `otherwise` stay alternatives: guards cannot fall to the next clause.
- Several patterns for one result (FR-COMP-038, from 1.1.68.169): `or` joins them, and the alternative is taken when one of them matches, tried from left to right.
  ```ridgun
  op_s ->
    | "<" or "LT"           => a < b
    | "<=" or "LTE" or "LE" => a <= b
    | otherwise             => False
  ```
  - The patterns come first, all of them; the first `and` starts the condition, which holds for whichever matched: `| "<" or "LT" and strict => r`. After that `and`, an `or` is part of the condition.
  - Every pattern gives the same names, each with one type: `| Left n or Right n => n`. A name that one of them does not give, or gives with another type, stops the build at that pattern.
  - `or` stands inside no pattern (`| Some 1 or Some 2 => r`, never `| Some (1 or 2) => r`) and in the head of no clause.
  - A pattern that takes every value, `otherwise` among them, is joined to no other: the others would never be needed.
  - Each pattern counts as an alternative of its own for the rules above: every value taken, and none never reached.
  - `|` starts the next option, so `| "<" | "LT" => r` does not build.
- When to write alternatives (FR-COMP-038, a rule of style): nest them inside a function or an operator where they make it say more, instead of splitting it into many small functions; decide case by case, join functions that belong together, and do not force very long functions.

```ridgun
fn :: evaluate payment Account Customer Payment => String
      evaluate payment account customer payment =
        | is locked account   => "REJECTED_ACCOUNT_LOCKED"
        | amount payment <= 0 => "ERROR_INVALID_AMOUNT"
        | otherwise =>
            | tier customer == "ENTERPRISE" =>
                | amount payment > 50000 =>
                    | has dual signature payment => "APPROVED_ENTERPRISE_DUAL_SIG"
                    | tenure customer > 10       => "RISK_COMMITTEE_REVIEW"
                    | otherwise                  => "REJECTED_ENTERPRISE_LIMIT"
                | country payment != "US" =>
                    | is whitelisted (country payment) => "APPROVED_ENTERPRISE_INTL"
                    | otherwise                        => "HELD_COMPLIANCE_INTL"
                | otherwise => "APPROVED_ENTERPRISE_STANDARD"
            | tier customer == "VIP" =>
                | amount payment > 10000 =>
                    | has 2fa payment => "APPROVED_VIP_2FA"
                    | otherwise       => "REQUEST_VIP_SMS"
                | otherwise => "APPROVED_VIP_DIRECT"
            | otherwise =>
                | amount payment > 1000 =>
                    | has 2fa payment and risk payment < 30 => "APPROVED_RETAIL_2FA"
                    | otherwise                             => "REJECTED_RETAIL_RISK"
                | otherwise => "APPROVED_RETAIL_LOW_AMOUNT"

fn :: charge order Payment => Int
      charge order payment =
        || fetch base fee payment     -> base_fee
        || compute risk score payment -> risk_score
        surcharge =
          | risk_score > 80 => 50
          | otherwise       => 0
        base_fee + surcharge
```

### 2. Immutable by Default (`x = ...`) vs Explicit Mutable Variables (`mut x = ...`)

Inside sequential blocks, local variables follow **Option 1**:
- **Immutable binding (`x = <rhs>`)**:
  - Declares a new immutable local variable `x`.
  - Attempting to reassign `x = ...` later in the same scope without a prior `mut x = ...` declaration is a **compile-time error**.
- **Mutable declaration (`mut x = <rhs>`) & Reassignment (`x = <new_rhs>`)**:
  - `mut x = <rhs>` declares `x` as mutable in the current scope and initializes it.
  - Subsequent reassignments to `x` in the same scope are written simply as `x = <new_rhs>` (without repeating `mut`).
  - Under `RMM2`, reassigning `x = <new_rhs>` increments the new structure (`+1`) **before** decrementing the old structure (`-1`, cascading to its children if its counter reaches `0`).

```ridgun
fn :: accumulate Int => Int
      accumulate n =
        factor = 2
        mut acc = n * factor
        acc = acc + 10
        acc =
          | acc > 100 => 100
          | otherwise => acc
        acc
```

### 3. Pattern Matching on Literals & ADT Constructors

```ridgun
fn :: factorial Int => Int
      factorial 0   =  1
      factorial n   =  n * factorial (n - 1)

fn :: unwrap Result    => Int
      unwrap (Ok n)    =  n
      unwrap (Err msg) =  0

fn :: length List => Int
      length Empty         =  0
      length (Cons _ rest) =  1 + length rest

fn :: sum tree Tree              => Int
      sum tree (Leaf n)          =  n
      sum tree (Node left right) =  sum tree left + sum tree right
```

Constructors, with or without arguments, also match inside tuple and cons patterns (`FR-COMP-017`). Each tuple element is a constructor applied to the sub-patterns up to the next `,`, `:` or `)`:

```ridgun
type Step = Ask Int | End Bool | Stop

fn :: picked (Step, Int) => Int
      picked (End _, _)  =  1
      picked (Ask n, _)  =  n
      picked (Stop, k)   =  k
```

When a call matches no clause (every pattern fails, or no guard of the last clause holds and there is no `otherwise`), the program writes `runtime error: no clause of function '<name>' matches its arguments` to standard error and exits with status 1. It never returns a zero value.

---

## Parallelism Primitives (`||`)

Ridgun unifies all parallel execution under `||` (`where` is removed).

### What `||` means: conditional parallelism

`||` does not promise that a line runs in parallel. It **allows** it. A line runs at the same time
as other lines only when both conditions hold:

1. **No dependency.** The line needs no value that another line of the group gives.
2. **Another thread is worth it.** The compiler judges this, not the programmer. (Today the lines are
   offered when the program runs and a thread that is free takes them; with none free, the thread
   that reached the lines does them itself.)

A line that needs the value of another line runs after it, whatever the order in which the lines are
written. So a group of `||` lines where each needs the one before is a sequence, and is valid.

Consequences:

- A program is right whether its `||` lines ran at the same time or one after the other. Only the
  time changes.
- `||` lines under an expression read as a formula with its values below it. Each line is a pipe
  that ends in the name of its value:
  ```ridgun
  guest write m v b 0 fits
    || bytes held m kind par v ops     -> size
    || held m kind v size              -> b
    || called n ops b -> least _ size  -> fits
  ```
- Two lines with an effect (a write to a file, say) that pass no value between them have no order
  fixed by `||`. When their order matters, write them as sequential lines. From 1.1.70.0 the
  compiler refuses them (see below): write them as sequential lines.

#### From 1.1.70.0: conditional reactive parallelism

A `||` line is **a value with no fixed moment**. The compiler chooses when it is computed. So one
mark says three things, and they are one idea:

1. **It may run at the same time as other lines** (the two conditions above).
2. **It runs after the lines whose values it needs**, whatever the order as written.
3. **It runs only if its value is needed.** A value that no code reached uses is never computed.

What follows from it:

- **A `||` line may stand after the code that uses its value, or before it: the two are the same
  program.** The place of a `||` line in its block says nothing about when it runs. `||` lines
  written before the alternatives that use them are computed only where they are used, as those
  written after. The plain way of writing is the conditions and what is done first, and below
  them where each value comes from; in a long function the values read better before.
  ```ridgun
  called n set ops b1 b2 b3 b4 b5 b6 =
    || operand ops 1 -> a
    || operand ops 2 -> b
    | set == 0       => sys call n a b c d e f
    | set == place 1 => sys call n b1 b c d e f     -- `a` is not computed here
    | otherwise      => not formed                  -- nor `a` nor `b` here
    ...
  ```
- **The indentation says what the line serves.** A `||` line under an alternative or an expression
  serves that alternative or expression only. A `||` line at the column of the body of a function
  serves the whole function.
- **One `||` line alone is valid.** `||` does not say "several".
- **A `||` line gives the same program whatever moment the compiler picks for it.** Its value is
  computed once at most, at some moment between the start of the code it serves and its first
  use, and not at all on a path that does not use it. `||` does not say whether a line runs: the
  main logic decides it, by using the value or not.
- **A `||` line touches nothing that can change while the code it serves runs.** Nothing in that
  code, before or after the first use of the line, may change what the line reads, or read or
  change what the line changes; another `||` line counts, and so does every function the code
  calls, at any depth. Otherwise the line is not a `||` line: the build stops, and it is written
  as a plain line, in its order. So the order of the lines and the moment the compiler picks
  never change whether a program builds, nor what it gives.
  This rule is not needed for the program to have one meaning: the line could take what it
  reads as it is at its first use. It is there only to spare you traps of your own logic.
  Without it, to know which value a line sees, you would follow the flow of the program and look
  whether its first use comes before or after each write.
  - A `||` line may act (a call of the system, a write) when nothing else in the code it serves
    touches the outside. It acts when the logic first needs its value, once, and never on a path
    that does not need it. A line that reads the outside (the clock, a file, the network) reads
    it then too: it sees the world as it is when the logic needs it.
  - The `||` lines needed at one point begin together, those that read the outside or wait too.
    `a + b` needs both its operands: their order says which is which, and is no order in time.
    Only a line that needs the value of another waits for it. Never count on one being first; if
    the order matters, write plain lines. (Lines that read the outside: from 1.1.70.3.)
  - Everything outside the program (files, the screen, the system) counts as one thing. Two lines
    that act are not `||` lines, and neither is a line that acts in code that acts elsewhere: the
    build stops. Write them as plain lines, in their order. Two reads of the outside change
    nothing, so they are no conflict.
  - A line that reads what its code changes, before or after it, is a plain line:
    ```ridgun
    st_(rax) = st_(rax) + 1
    st_(rax) -> now          -- a plain line: its code changes what it reads
    ```
- **A line may end in several names**: `e -> k, p` gives a name to each part of the tuple that `e`
  gives, as `k, p = e` does. It holds for a plain line and for a `||` line. The number of names
  is the number of parts.
  A plain line that ends in `-> name` keeps its value for the lines after it.

```ridgun
fn :: entry is function Tensor[U8] Int => Bool
      entry is function file e =
        | file word file (e + name at address) == 0 => False
        | tag == name kind function => True
        | otherwise => tag == name kind none and file short file (e + name at section) == name in code
        || file_(e + name at kind) and name kind mask -> tag
```

`tag` is not needed by the first condition: it is computed only when that condition is false.

##### Which line is a `||` line, and which is a plain line

A `||` line is right where the compiler has something to choose: to leave the value out, or to
compute it beside another. Three cases say it.

1. **A value that only some alternatives use is a `||` line.** Each is computed only in the
   alternatives that use it. Here the first alternative reads all six values, the second does not
   read `a`, and the last reads none:
   ```ridgun
   called n set ops b1 b2 b3 b4 b5 b6 =
     | set == 0       => sys call n a b c d e f
     | set == place 1 => sys call n b1 b c d e f
     | set == place 2 => sys call n a b2 c d e f
     | otherwise      => not formed
     || operand ops 1 -> a
     || operand ops 2 -> b
     || operand ops 3 -> c
     || operand ops 4 -> d
     || operand ops 5 -> e
     || operand ops 6 -> f
   ```
2. **A value that reads a tensor or the state of the program is a `||` line when nothing in the
   code it serves changes what it reads.** The code a line serves is the alternative or the
   expression it stands under, so what the function did before that code does not count. Here
   the call fills `told`; the alternative that reads it changes nothing:
   ```ridgun
   kind of file fd =
     Tensor[U8 * (status bytes)] -> told
     sys call nr fstat fd told -> r
     | r < 0 => 0
     | otherwise => (low or high) and file kind mask
       || told_(status kind at)                   -> low
       || told_(status kind at + 1) shl byte bits -> high
   ```
3. **A `||` line that stands alone, with a value that every path needs before anything else, is
   not a `||` line.** The compiler has nothing to choose: the value is computed first, always. The
   build stops, and the message says to write it as a plain line. This does not build:
   ```ridgun
   would wait n fd =
     | wanted == 0        => False
     | not file waits fd  => False
     | otherwise          => not file ready fd wanted
     || waits for n -> wanted
   ```
   It is written so:
   ```ridgun
   would wait n fd =
     waits for n -> wanted
     | wanted == 0        => False
     | not file waits fd  => False
     | otherwise          => not file ready fd wanted
   ```
   One `||` line alone is right when some path does not need its value (the `tag` of
   `entry is function` above).

`stable format` writes one empty line between a group of `|` lines and a group of `||` lines at
the same column, in either order (FR-TOOL-001). The line says nothing to the compiler.

Up to 1.1.69 the `||` lines stand before the line that uses their values (or under it), and every
one of them is computed. From 1.1.70.0 a program written so builds as it did, and its `||` values
that a path does not use are no longer computed on that path.

### Named Parallel DAG Bindings (`|| expr -> var`)

```ridgun
fn :: compute total Int Int => Int
      compute total a   b   =  x + y + z
        || heavy calc a     -> x
        || heavy calc b     -> y
        || combine x y      -> z
```

- All `|| expr -> var` lines beneath an expression form a **parallel Directed Acyclic Graph (DAG)**.
- The compiler analyzes variable dependencies across `||` lines (`x` and `y` have no dependencies and run in parallel in Wave 1; `z` depends on `x` and `y` and runs in Wave 2 before `x + y + z` is evaluated).
- Parallel tensor slice writes (`|| expr -> out[i, j]`) are also supported.

### Direct Parallel Pipe Blocks (`|| expr`)

```ridgun
op :: run Conf and Conf in parallel => Res, Res
      run a    and b    in parallel =
        || run process a
        || run process b
```

Each `||` line may run at the same time as the others (conditional parallelism, above), and results are returned as a tuple in declaration order (or joined when placed inside a sequential block).

### Native Agent Model (`agent`, `agent sink` — `FR-COMP-009`)

Ridgun provides typed actor-style agents (`Agent In Out` and fire-and-forget `SinkAgent In State`) that process messages sequentially in isolated state while running concurrently on background worker threads:

| Construct / Built-in | Signature / Syntax | Purpose |
|---|---|---|
| `agent <fn>` | `(In => Out) => Agent In Out` | Spawn a stateless FIFO agent |
| `agent <fn> <init_state>` | `(S In => S Out) S => Agent In Out` | Spawn a stateful agent whose step returns `(new_state, reply)` |
| `agent sink <fn> <init_state> [, mailbox N drop\|block] [, drain D]` | `(S In => S) S => SinkAgent In S` | Spawn a fire-and-forget sink agent with no output queue |
| `idem :: <name> => SinkAgent In S` | Top-level function without arguments (FR-COMP-035) | The one sink agent of the program: the body runs at the first call, every caller gets the same agent, and its messages are handled when `main` ends. `agent ::` and `with agent` were removed in 1.0.54 |
| `send <msg> to <ag>` | `In (Agent In Out) => Reply Out` | Enqueue a message and return at once with the place of its reply: the reply to this message, and to no other, comes there. A `Reply` is a value like any other: it can be bound, kept in a list or a record, given to a function and sent to another agent. A `send` whose value is not used (a line of its own, or `_ = send m to ag`) makes no place, and its reply is freed when the step ends |
| `send <msg> to <sink>` | `In (SinkAgent In S) => ()` | Enqueue a message to a sink agent, which gives no reply |
| `ask <msg> to <ag>` | `In (Agent In Out) => Out` | Send a message and wait for its reply: `receive from (send <msg> to <ag>)` |
| `ask <ag> <msg...>` | `(Agent In Out) In => Out` | The same, the agent first (FR-COMP-009 point 2). A function or operator of the program that fits is called instead of a form: `ask "abc" 1` with a declared `ask String Int => Int` calls it |
| `receive from <reply>` | `(Reply Out) => Out` | Wait until the reply is in its place and return it. When the agent is stopped before it begins the message, the reply will never come, and the program stops at once with the place of the `receive` (`runtime error: main.ridgun:12:9: the agent was stopped before it replied`); `ask` does the same. It stays there: taken twice, it gives the same value twice. On an agent it does not build: write `r = send m to ag` and `receive from r`, or `ask m to ag` |
| `try receive from <reply>` | `(Reply Out) => Maybe Out` | Do not wait: `Some v` when the reply is in its place, `Nothing` when it is not, whether it may still come or never will |
| `receive from timeout <reply> <n>` | `(Reply Out) Int => Result Out ReplyErr` | Wait for the reply no longer than `n` ms: `Ok v` when it is in its place within that time, at once when it is there already; `Err Stopped` as soon as the agent is stopped before it begins the message, at once when it was already, since the reply will never come; `Err Timeout` when the time passes first (`FR-COMP-045`). With `n` of 0 it does not wait, and says which of the three it is. The thread that waits sleeps. The place keeps its message: its holder may take the reply later, by any of the three forms |
| `stop <ag>` / `agent alive <ag>` | `Agent => ()` / `Agent => Bool` | Gracefully stop an agent or check if it is still running |
| `agent flush <ag>` / `agent state <ag>` / `agent dropped <ag>` | Inspection & testing | Drain pending messages, read current state, or read dropped count |

The language has no channel (`FR-COMP-009` point 5). A value is handed on to an agent, `send v to ag`, with `ag` a sink agent or an agent whose step does the work. A sender that must wait uses `ask`, or a sink made with `mailbox N block`. `new channel`, `new bounded channel`, `send ... through` and the type `Channel` do not build, and the message shows the form with an agent.

---

## I/O Primitives

Ridgun provides built-in functions for terminal output.

### `echo`

Prints an arbitrary number of strings to the terminal, separated by spaces, followed by a newline.

```
fn :: echo String... => ()
```

The `...` suffix on the last parameter type marks it as **variadic** — accepting one or more arguments of that type.

```ridgun
echo "hello"                            -- prints: hello
echo "hello" "world" "!"               -- prints: hello world !
echo "result: {result}"                 -- prints: result: 42
```

**What has a text.** `echo` and interpolation (`"{x}"`) show a value by its text: a number, a truth, a character, a string, a list, a tuple, a tensor, a value of a declared type (its constructor and fields). A function (a named one, a partial application `add 1`, a lambda), an agent, a sink and the place of a reply have no text, and neither has a value that holds one (`[add 1]`, `(1, f)`, a field of a function type): showing one is a build error at the place where it is shown.

### `out`

An operator that writes a string directly to the terminal and returns it (allowing chaining).

```
op :: String out => String
```

```ridgun
"hello" out                              -- prints: hello
"step 1 done" out                        -- prints: step 1 done

-- Chaining: out returns the string, so it can be passed onward
fn :: log and process String => String
      log and process s = process (s out) and report
```

### Summary

| Function | Type | Purpose |
|---|---|---|
| `echo` | `String... => ()` | Print strings with spaces and newline |
| `out` | `String => String` | Print string, return it for chaining |

---

## Standard Library

Libraries are imported with `import`:

```ridgun
import test
```

### Unit Testing (`import test`)

A project made by `stable new` holds the module `test` in src/test/ridgun/test.ridgun, a file of its own that it may change.
`stable test` builds and runs each file of that folder.

| Check | Purpose |
|---|---|
| `assert equals A A` | The two values are equal |
| `assert true Bool` | The truth holds |

```ridgun
import test

fn :: sum Int Int => Int
      sum a b =  a + b

fn :: factorial Int => Int
      factorial 0 =  1
      factorial n =  n * factorial (n - 1)

fn :: main => ()
      main =
        assert equals (sum 3 4) 7
        assert equals (factorial 0) 1
        assert true ((factorial 5) == 120)
        echo "all pass"
```

---

## Summary of Syntactic Elements

| Element | Syntax | Purpose |
|---|---|---|
| Comment | `-- text` | Single-line comment |
| Function declaration | `fn :: name types => return` | Declare a function's type signature |
| Function definition | `name params = body` | Define a function's implementation |
| Operator declaration | `op :: words types words => return` | Declare a natural language operator |
| Operator definition | `words params words = body` | Define an operator's implementation |
| Multiple returns | `=> type, type` | Declare multiple return values |
| Variadic parameters | `Type...` | Accept one or more arguments of a type |
| Tensor literal | `Tensor [[1, 2], [3, 4]]` | Create an N-dimensional tensor |
| Tensor indexing | `t[0, 1]` or `t[0][1]` | Access tensor elements |
| Tensor mutation | `t[0, 1] = 5.0` | Mutate tensor elements in place |
| Einstein contraction | `A_ij @ B_jk` | Tensor contraction over shared indices |
| Hadamard operation | `A_ij * B_ij` | Element-wise arithmetic with index alignment |
| `echo` | `echo "a" "b" "c"` | Print strings to terminal |
| `out` | `"text" out` | Output string to terminal |
| Immutable local binding | `x = expr` | Bind an immutable local variable (`=` supports `(none)`, `\|`, `\|\|`) |
| Mutable local binding | `mut x = expr` | Declare a mutable local variable (reassigned via `x = new_expr`) |
| Guard block | `\| cond = expr` | Conditional guard branch after `=` (supports nested `\|`) |
| Parallel DAG block | `\|\| expr -> var` | Parallel sub-computations with named DAG results |
| Parallel pipe block | `\|\| expr` | Parallel execution returning a tuple |
| Operator overloading | `op :: type + type => type` | Overload existing operators for new types |
| Bool literals | `True`, `False` | Boolean primitive values |
| Logical operators | `and`, `or`, `xor`, `not` | Word-based lowercase logical operators |
| Entry point | `fn :: main => ()` | Required program entry point |

---

## Canonical Source Code Formatting (`stable format` & Editor Tooling)

> **Aesthetic Only — Not a Compiler Requirement (`FR-TOOL-001`)**: Ridgun's lexer and parser are insensitive to horizontal column alignment. Unaligned and column-aligned `.ridgun` source files are 100% equivalent to `ridgunc`. The rules below define the **canonical aesthetic layout** applied by `stable format` and GNU Emacs `ridgun-mode` (`C-c C-f`).

1. **Alignment Group per Signature (`fn ::` / `op ::`)**:
   - Each `fn ::` or `op ::` declaration starts an alignment group spanning its signature, its pattern-matching clauses, and its `|| expr -> var` bindings, ending at the next top-level declaration (`fn`, `op`, `arch`, `type`, `import`, `@`).
2. **Column Alignment of LHS Tokens ($C_0 = 6$)**:
   - `fn :: ` and `op :: ` are 6 characters wide, so token $0$ of the signature LHS starts at column $C_0 = 6$.
   - Each token slot $i \in [0, N-1]$ before `=>`/`->` (treating `"..."`, `'...'`, `[...]`, and `(...)` as single tokens) has width $W_i = \max(\text{len}(\text{sig\_tok}_i), \max_{\text{clause} : \text{len}(\text{clause\_tok}_i) \le 18} \text{len}(\text{clause\_tok}_i))$ and starts at column $C_i = C_{i-1} + W_{i-1} + 1$. Clause patterns wider than `18` characters are treated as outliers: they do not stretch $W_i$ for the rest of the group and simply overflow on their own line with 1 space.
   - Matching definition clauses are indented to column $6$ ($C_0$) so the function name or operator words and every argument pattern align vertically beneath their corresponding signature slots.
3. **Vertical Alignment of `=>`, `=`, and `->` ($C_{\text{arrow}}$)**:
   - Let $C_{\text{arrow}} = \max\big(C_{N-1} + W_{N-1} + 1,\; \max_{\text{pipe\_bind}}(8 + 3 + \text{len}(\text{pipe\_lhs}) + 1)\big)$ and $C_{\text{ret}} = C_{\text{arrow}} + \text{len}(\text{arrow}) + 1$.
   - In the signature, `=>` is placed at $C_{\text{arrow}}$ and the return type at $C_{\text{ret}}$.
   - In single-line clauses (`<lhs> = <rhs>`), multi-line block clauses (`<lhs> =`), and guard-headed clauses (`<lhs> =` followed by `| cond => ...`), `=` is placed at $C_{\text{arrow}}$ (aligned directly beneath `=>`); in single-line clauses, `<rhs>` starts at $C_{\text{ret}}$.
   - In parallel DAG bindings (`|| <lhs> -> <rhs>`), `||` starts at column $8$ (`6 + 2`), `->` is placed at $C_{\text{arrow}}$, and `<rhs>` starts at $C_{\text{ret}}$.
   - **Compact Fallback (`> 4` Parameters or `> 80` Columns)**: If a declaration has more than `4` parameter slots or its aligned signature line would exceed `80` characters, horizontal column padding is disabled for that group and tokens are separated by a single space (`" "`) while preserving column-6 clause indentation.
4. **Structural Indentation (2-Space Offset)**:
   - Top-level declarations (`fn`, `op`, `arch`, `type`, `import`, `@`): column `0`.
   - Function/operator clauses under a signature: column `6`.
   - Guards (`| cond => expr`) and parallel pipes (`|| expr` / `|| expr -> var`): `prev_indent + 2` (column `8` inside a clause, or `indent + 2` inside a local binding or nested guard).
   - Sequential block body lines following a line ending in `=`: `prev_indent + 2`.

---

## Sequential & Parallel Higher-Order Collection Operations (`FR-COMP-001`, `FR-COMP-014`)

Ridgun provides standard sequential collection combinators (`map`, `filter`, `fold`) alongside explicit multicore parallel combinators prefixed with `||` (`||map`, `||filter`). All five combinators support both **idiomatic left-to-right pipeline/infix syntax** (`xs map f -> filter g -> fold h 0 -> res`); the collection is their first operand, also when the name is written first (`map xs f`):

| Built-in | Prefix & Pipeline Forms | Execution Model |
|---|---|---|
| `map` | `xs map f` / `xs -> map f` / `map xs f` | **Sequential**: evaluates `f x` strictly left-to-right on the calling thread. |
| `||map` | `xs \|\|map f` / `xs -> \|\|map f` / `\|\|map xs f` | **Parallel (`\|\|`)**: evaluates `f x` across list elements concurrently on worker threads, preserving output order. |
| `filter` | `xs filter p` / `xs -> filter p` / `filter xs p` | **Sequential**: evaluates predicate `p x` strictly left-to-right on the calling thread. |
| `||filter` | `xs \|\|filter p` / `xs -> \|\|filter p` / `\|\|filter xs p` | **Parallel (`\|\|`)**: evaluates predicate `p x` concurrently on worker threads and retains matching elements in order. |
| `fold` | `xs fold f init` / `xs -> fold f init` / `fold xs f init` | **Sequential left fold**: accumulates `acc = f acc x` from left to right starting from `init`. |

---

## Verbatim File I/O, Byte Streams & POSIX Built-ins (`FR-VM-001`, `FR-VM-002`)

1. **Verbatim File & Byte Stream I/O (`FR-VM-001`)**:
   - `read file : String => String` reads file contents verbatim (preserving `\r\n` and exact EOF newline presence/absence, and never running the compiler's `.ridgun` `import` preprocessor on data files).
   - `read bytes : String => Tensor[U8]` reads a file as bytes. `write bytes : String Tensor[U8] => Result () FileErr` writes them, and says why when the system refuses (it also accepts a `[Int]` of values `0..255`).
   - `tensor from str : String => Tensor[U8]` and `tensor to str : Tensor[U8] => String` convert with one copy; any byte `0..255` is allowed.
   - `tensor u8 from list : [Int] => Tensor[U8]` makes a byte tensor from a list of values `0..255` in one allocation; a value outside `0..255` stops the program with `runtime error: U8 element out of 0..255`. (`tensor from list` of `[Int]` gives a `Tensor[Int]`.)
   - `crc32 range : data Int Int Int => Int` (`data` a `String` or a `Tensor[U8]`, then `from`, `to`, `crc`): the CRC-32 of the bytes `from .. to - 1`, chained through `crc` (`0` to start). A range outside the data stops the program with `runtime error: crc32 range: range out of bounds`.
   - `siphash13 range : key data Int Int => Int` (`key` and `data` a `String` or a `Tensor[U8]`, then `from`, `to`): the SipHash-1-3 of the bytes `from .. to - 1` with a key of 16 bytes, 64 bits. `siphash13 range low` gives its low 32 bits. A key that is not 16 bytes, or a range outside the data, gives 0.
   - **Idem functions** (`idem ::`, FR-COMP-035): declared as `fn ::`; the body runs once for each different arguments (compared by value: numbers, texts, lists, tuples, values of a type) and every other call gives the result that run had. Without arguments it is one value, or one agent, for the whole program. Calls from several threads run the body once. A parameter that is a function, an agent or the place of a reply stops the build. The results are kept until the program ends.
   - **Processor operations** (`arch ::`, FR-COMP-034, ADR-0017): a library declares a function on groups (tensors of `U8`, `U16` or `U32`; up to 1.1.70.1, 64 elements at most, and from 1.1.70.3 of any size) with a portable definition and variants written with the instructions of a processor: `name args on x64 [by n] = body`, where `cpu <instruction> operands` names an instruction (`cpu aesenc s k`) with the name its maker gives it. The compiler has the list of instructions (AES, SHA-256 and the carry-less product for x64); a name that is not in it stops the build. The body is group code: element-wise operators with subscripts, `group pick g [..]`, `group pick two a b [..]`, `group as u8|u16|u32 g`, a row of a table `t_(r,)`, a table read `box_(g_i)`, names for values and calls to other `arch ::` functions. The program takes, when it starts, the first variant whose instructions the processor has; `RIDGUN_CPU=2` takes the portable definitions. A function that repeats itself with a count over the rows of a table, with a step of group code, is one loop, and takes `n` rows a turn when it carries no group. Every other back end runs the portable definition.
   - SHA-256 is not in the compiler from 1.0.56: `sha256 str`, `sha256 raw`, `sha256 bytes`, `sha256 file` and `sha256 digest` are functions of the crypto library (`import crypto`), written on `arch ::` functions (FR-COMP-034 AC-5).
2. **POSIX Filesystem, Process & Security Built-ins (`FR-VM-002`)**:
   - **Filesystem**: `list dir`, `file lstat`, `sys mkdir`, `sys chmod`.
   - **Process & Environment**: `sys exec`, `sys chdir`, `sys getcwd`, `sys getenv`, `sys hasenv` (set, also when empty), `sys setenv`, `sys exit`.
   - **Security & Privilege Separation**: `sys getuid`, `sys getgid`, `sys username`, `sys user groups`, `sys lookup uid gid`, `sys setresgid`, `sys setgroups`, `sys setresuid`, `sys execve`, `sys read pass`.
3. **Cross-Platform PAL I/O, Polling, Process Primitives, Target ADTs & Declarative `with timeout` Quotas (`FR-COMP-007`)**:
   - **Pre-Declared Target Platform ADTs**:
     - `type SysOs = Linux | MacOS | Windows | Wasi` (`sys os => SysOs`, open to extension via `expand type SysOs = ...`)
     - `type SysArch = X86_64 | Arm64 | Wasm32` (`sys arch => SysArch`, open to extension via `expand type SysArch = ...`)
   - **Duration Unit Literals**: Integer literals accept `_ms` (`* 1`), `_s` (`* 1000`), and `_min` (`* 60000`) suffixes (e.g., `500_ms`, `5_s`, `2_min`), complementing byte-unit suffixes (`_KB`, `_MB`, `_GB`).
   - **Layer 1 — Cross-Platform PAL Primitives for `.ridgunlib` System Libraries (`posix.ridgunlib` / `io.ridgunlib`)**:
     - `sys os => SysOs` and `sys arch => SysArch` (compile-time target OS and architecture Sum ADTs); a program built for wasm32 answers `Wasi` and `Wasm32`
     - `sys open mode String String => Int` (`path`, portable mode `"r"`, `"w"`, `"a"`, `"rw"`, `"w+"`, `"a+"` -> descriptor/handle `>= 0` or `-errno`, translated per OS target)
     - `sys open String Int Int => Int` (`path`, Ridgun PAL normalized `flags` (`0` = read, `1` = write, `2` = rdwr, `64` = create, `512` = trunc, `1024` = append, `2048` = nonblock), `mode` -> `fd >= 0` or `-errno`)
     - `sys close Int => Int` (`fd` -> `0` or `-errno`)
     - `sys read fd Int Int => String` (`fd`, `max_bytes` -> string read from `fd`)
     - `sys write fd Int String => Int` (`fd`, `data` -> bytes written or `-errno`)
     - `sys read into Int Tensor[U8] Int Int => Int` and `sys write from Int Tensor[U8] Int Int => Int` (`fd`, buffer, `from`, `count` -> bytes read or written, or `-errno`; no allocation; a range outside the buffer stops the program with `runtime error: byte range out of bounds`)
     - `sys poll Int Int Int => Int` (`fd`, Ridgun PAL normalized `events` (`1` = `POLLIN`/read, `4` = `POLLOUT`/write), `timeout_ms` -> `> 0` revents when ready, `0` on timeout, `< 0` on `-errno`; uses `sys remaining ms` when `timeout_ms < 0` inside `with timeout`)
     - `sys terminate Int Bool => Int` (`pid`, `force` -> portable graceful/forced process termination) and `sys kill Int Int => Int` (`pid`, normalized signal -> `0` or `-errno`)
     - `sys call Int Int... => Int` (`nr` plus `0..6` arguments `a1..a6` -> low-level target-OS ABI syscall escape hatch; a `Tensor[U8]` argument passes the address of its first byte and stays alive during the call)
     - `sys time ms => Int`, `sys time ns => Int` and `sys wall time ms => Int` (monotonic clock in milliseconds and nanoseconds, wall clock in milliseconds since 1970-01-01 UTC; read through the vDSO, `FR-COMP-023`) and `sys sleep ms Int => ()`
     - `sys deadline ms => Int` and `sys remaining ms => Int` (active lexical timeout deadline and remaining milliseconds, or `-1` when unbounded)
   - **Layer 2 — Declarative `with timeout <duration> do` Execution Quota**:
     - Just as `with region 64_KB do` sets a lexical byte quota, `with timeout 500_ms do` (or combined `with region 64_KB, timeout 500_ms do`) sets a lexical execution deadline (`sys time ms + duration_ms`) on the current thread context and restores the previous deadline upon block exit:
       ```ridgun
       with timeout 500_ms do
         rem = sys remaining ms
         rc  = sys poll fd 1 rem
         rc
       ```
     - See [`docs/lang/pal-and-system-libraries.md`](pal-and-system-libraries.md) for the complete PAL & System Libraries (`.ridgunlib`) architecture specification.
4. **Reusable Library Compilation (`.ridgunlib` & ELF64 `.so`) and Extensible `stable` (`FR-COMP-006`, `FR-TOOL-003`)**:
   - `ridgunc build --lib <file.ridgun> -o <out.ridgunlib>` and `ridgunc build --so <file.ridgun> -o <lib.so>` (or `stable built lib` / `stable new --lib <name>`) compile modules without requiring `fn :: main => ()` and preserve all exported functions, operators, and types.
   - `stable` discovers custom `fn :: task <words...> => String` commands and `fn :: plugins => [String]` extensions (`plugins/*.ridgun`, `.stable/plugins/*.ridgun`), listed via `stable tasks` and `stable plugins`.

---

## Ridgun Memory Management (RMM): `RMM1` (CMM) & `RMM2` (`FR-COMP-002`)

Ridgun manages heap memory (`String`, `[a]`, `(a, b)`, ADTs, `Tensor`) deterministically without a tracing Garbage Collector (GC) through **Ridgun Memory Management (RMM)**:

1. **Policy `RMM1` — Compiled Memory Management (CMM Linear + Conditional)**:
   - Applied when control flow and called functions are statically known at compile time over non-nested bindings:
     - **Linear CMM (`rg_cmm_move` / `rg_cmm_drop`)**: The compiler determines the exact last-use statement of every local variable at compile time, moving returned variables (`rg_cmm_move(&mut lv_x)`) and emitting unconditional deallocation (`rg_cmm_drop(&mut lv_x)`) immediately after a variable's last use when no may-aliases remain live.
     - **Conditional CMM (`rg_cmm_drop_unless` / `ptr(a) != ptr(c)`)**: When a static branching call (`c = choose list cond a b`) returns one of several candidate inputs and one or more candidates remain live alongside `c`, the compiler builds the **Ancestor May-Alias Table (`RCmmAlias`)** and emits a 1-cycle pointer-identity guard at each variable's static last-use statement:
       ```ridgun
       a = make a ()               -- Allocates M1
       b = make b ()               -- Allocates M2
       c = choose list cond a b    -- b dies here while c is live -> if ptr(b) != ptr(c) { free(b) }
       print list a                -- a dies here while c is live -> if ptr(a) != ptr(c) { free(a) }
       consume list c              -- c dies here (no live peers) -> free(c) (unconditional)
       ```
2. **Policy `RMM2` — Assignment & Cascaded Structure Counting (Active Policy)**:
   - Unifies memory management across functions, branching returns (`choose list`), nested containers (`xs = [a, b, ..., z]`, `xs[3] = a`), mutable local variables (`mut x = ...`), and multi-thread execution:
     - **Primitive Scalars (`Int`, `Real`, `Bool`, `()`)**: Never counted; copied by value on the stack/registers.
     - **Incoming Function Arguments (`pats`)**: **Never touched** (`+0` on entry, `-0` on exit).
     - **Internal Local Variables (`x = ...` / `mut x = ...`)**: Receive **`+1` on assignment** (`x = expr`, `xs[3] = a`). On mutable reassignment (`x = new_expr`), `new_expr` receives `+1` before old `x` receives `-1`.
     - **End of Function / Scope Exit**:
       - Non-returned internal local variables receive `-1` first: if `rc == 0`, the parent block is freed and **cascades `-1` one by one to each direct child structure** (recursively freeing any child whose `rc` reaches `0`).
       - A returned internal local variable (`return a`) receives `-1` (or is moved via `rg_cmm_move`), and even if its `rc` is `0` in transit, it is **spared** so the caller's assignment (`c = make pair ()`) adds `+1` (`0 + 1 = 1`). When an incoming argument is returned (`choose list cond a b`), it was untouched inside the function (`rc = 1`), so the caller's `c = choose list cond a b` adds `+1` (`1 + 1 = 2`, shared between `a` and `c`).
3. **Policy `RMM3`** *(Reserved)*:
   - Reserved for a subsequent aggressive static optimization policy.
   - See [`docs/etc/cmm_architecture.md`](../etc/cmm_architecture.md) for the complete `RMM1` and `RMM2` specification.


