---
id: FR-COMP-001
title: First-Class Functions and Sequential (`map`, `filter`, `fold`) vs Parallel (`||map`, `||filter`) Higher-Order List Operations
status: implemented
priority: must
created: 2026-10-17
updated: 2026-12-13
depends_on: []
verified_by: [TS-COMP-001]
---
# FR-COMP-001 — First-Class Functions; `map`, `filter`, `fold`; Parallel `||map`, `||filter`

## Statement
A function is a first-class value: a program passes it to another function. The language provides
the standard **sequential** higher-order operations on collections (`map`, `filter`, `fold`) and
their explicit **parallel** counterparts (`||map`, `||filter`), named with the `||` prefix that
means parallel everywhere in Ridgun.

## Rationale
- In Ridgun the `||` token means parallel execution across the whole language: `|| expr -> var`
  for parallel DAG bindings, and `||` branches ended by the column of the next line (FR-COMP-041).
- `map` and `filter` are the standard operations, left to right and sequential. Their multicore
  counterparts are named **`||map`** and **`||filter`**. So parallelism is 100% explicit,
  orthogonal, and plain to the eye, and no ad-hoc prefix is invented (`seq_*` or `par_*`).
- Not chosen: asking for parentheses around a long function name given as a value. A call of the
  same name needs none, and the two places would follow different rules.

## Functional Specification

### 1. First-Class Function Values
- The name of a top-level function `f` written in argument position, with none of its arguments,
  is the function itself as a value. It is not a call of `f`. This holds for a function of one or
  more parameters.
- A function value is called with its arguments where it is used, and the call runs the function
  the value names. Which function that is may be known only when the program runs.
- A function whose name has several words is given as a value the same way, with no parentheses
  and no limit on the number of words: `xs map add one to the number`. The words are joined into
  the longest declared name they start with (a record field of that name does not count).

### 2. Standard Sequential Higher-Order Built-ins (`map`, `filter`, `fold`)
- **`op :: [A] map (A => B) => [B]`** (`xs map f`):
  - Evaluates `f x` strictly left to right on the current thread, from index `0` to `n - 1`.
- **`op :: [A] filter (A => Bool) => [A]`** (`xs filter p`):
  - Evaluates the predicate `p x` strictly left to right on the current thread. It keeps the
    elements where `p x == True`, in their original relative order.
- **`op :: [A] fold (B A => B) B => B`** (`xs fold f init`, a left fold):
  - Evaluates the accumulator `acc = f acc x` in order from left to right, starting from the
    initial value `init`.

### 3. Parallel Higher-Order Built-ins (`||map`, `||filter`)
- **`||map`** (`xs ||map f`, the collection first as `map`):
  - Evaluates `f x` for the elements of `xs` at the same time, on worker threads over several
    processors. A list of two or more elements goes to the workers, unless the build runs the
    function in line as light work (FR-COMP-009 AC-5); the result is the same, and FR-COMP-047
    point 15 bounds the time. Each worker has a stack of 64 MiB.
  - The result keeps the order of the list: `[f x_0, f x_1, ..., f x_{n-1}]`.
- **`||filter`** (`xs ||filter p`, the collection first as `filter`):
  - Evaluates the predicate `p x` for the elements of `xs` at the same time, on worker threads
    over several processors. It keeps the elements where `p x == True`, in their original
    relative order.

## Acceptance Criteria
- AC1: Given `fn :: square Int => Int` (`square x = x * x`), both `[1, 2, 3, 4] map square` and
  `[1, 2, 3, 4] ||map square` evaluate to `[1, 4, 9, 16]`.
- AC2: Given `fn :: is_even Int => Bool` (`is_even x = (x % 2) == 0`), both
  `[1, 2, 3, 4] filter is_even` and `[1, 2, 3, 4] ||filter is_even` evaluate to `[2, 4]`.
- AC3: Given `fn :: add Int Int => Int`, `[1, 2, 3, 4] fold add 0` evaluates to `10`.
- AC4: A function of 5, 6 and 7 words given as a value without parentheses to `map` and `filter`,
  in the program and from a library in `.stable/deps`, gives the same result as the same call
  through a lambda. A shorter function whose name is the start of a longer one is still chosen
  when the words stop there (`xs map add one` beside `add one to the number`).

## Deviations of the installed compiler
Checked on 1.1.68, 2026-12-13. The text above is the rule; these are the places where the
compiler does not follow it.
- Section 3 (`||map`, `||filter`): a list of two or more elements does not go to the workers.
  On a machine with 16 processors a `||map` over 4 elements of 183 ms each takes 729 ms, the
  time of `map`; over 64 elements it is about 8 times faster (FR-COMP-009, deviations). The
  measure that must hold is FR-COMP-047 point 15.

## History
- 2026-12-13: the signatures and AC1 to AC3 gave the function first (`map square [1, 2, 3, 4]`).
  Since 1.1.32 the collection comes first (ADR-0033 point 4, FR-COMP-014 point 1); run on 1.1.68.
- 1.1.4: a function name of 5 words or more is joined when it is given as a value. Up to 1.1.3
  only names of 2, 3 and 4 words were joined there; a longer name stayed separate words and the
  call did not build.
- 2026-12-13: restated as behaviour (ADR-0048). The names of the symbols of the runtime that
  held and called a function value, and of the thread call of the workers, left the text.
