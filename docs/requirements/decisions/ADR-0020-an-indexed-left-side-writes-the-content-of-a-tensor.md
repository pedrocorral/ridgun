---
id: ADR-0020
title: A left side with an index writes the content of a tensor; `a_i = e` writes every element
status: accepted
date: 2026-11-25
supersedes: []
affects:
  - FR-COMP-031
  - docs/lang/spec.md
  - src/main/ridgun/lib/parser.ridgun
  - src/main/ridgun/lib/typecheck.ridgun
  - src/main/ridgun/lib/compiler.ridgun
  - src/main/ridgun/lib/llvm.ridgun
  - src/main/runtime/core/fuse.ll
---
# ADR-0020 — A left side with an index writes the content of a tensor; `a_i = e` writes every element

## Context
The libs team wrote the natural form for an operation in place, `a_i = a_i + b_i` (2026-11-25). Up to 1.0.84 the compiler took it without a word and did something else: `a_i` on the left was the name of a new variable, the tensor `a` kept its elements, and nothing said so. Measured with 1.0.83: after `a_i = a_i + b_i` on tensors of 1 and 2, `a` is still 1.

What the language already says (docs/lang/spec.md, FR-COMP-031), checked the same day:
- a name is immutable unless it is declared `mut`; the content of a tensor is mutable: `t_(3) = v`, `t_(r,) = g` and `q_(p_i) = v_i + 1` write in place, and a tensor is passed by reference;
- on the right, `a_i` is element i of `a`;
- `c = a_i + b_i` gives a name to a new value. With `mut a`, `a = a_i + b_i` binds the name again: the compiler reuses the memory when nothing else holds the tensor (measured: no new block), and makes a new tensor otherwise (measured: one new block; four for four statements on tensors that come as parameters). Whoever else holds the old tensor does not see the change. It is not a write in place: it cannot change the tensor a caller gave.

So one operation could not be written: change the elements of a tensor someone else holds too.

## Options considered
1. **`a_i = e` writes the elements of `a`.** The same notation means the same on both sides of `=`: element i of `a`. It is one rule with the writes there are: a left side with an index writes content, a left side without one names a value. No new syntax.
2. **`a_(i) = e`.** Inside the parentheses `i` is an expression: with a variable `i` in scope it is the write of one element. The reader cannot tell which one is meant without looking for `i`.
3. **Only `mut a` and `a = e`.** It is binding, not writing: it cannot express "change the tensor I was given", and whether it reserves depends on who else holds the tensor.
4. **A new operator (`a <- e`, `a := e`, `a_i += b_i`).** New syntax for what the rule of option 1 already gives.
5. **Make `a_i = e` a build error when `a` is a tensor.** It ends the silent wrong result with a small change, and leaves the operation without a notation.

## Decision
Option 1 (owner, 2026-11-25: "`a_i = a_i + b_i` is right because it acts on the element").

- **When it is a write.** The left side is `<name>_<letters>` with letters of a subscript (`i j k l`); `<name>` is a variable in scope; no variable `<name>_<letters>` exists; the right side is an element-wise expression. Then the statement writes into `<name>`, which must be a tensor of the shape and the element type of the right side. When `<name>` is not a variable in scope, or a variable `<name>_<letters>` exists, the statement is what it was: a binding of the name `<name>_<letters>`. When `<name>` is a tensor in scope and the right side is not an element-wise expression (`a_i = 5`, `a_i = f x`, `a_i = f b_i`, also after `mut`), the build fails: a binding there would leave `a` as it was with no message, which is the fault this decision closes. A function applied to the elements is written inside an element-wise expression the loop knows; a call of an ordinary function on each element is not a loop of FR-COMP-031 and is not available as a write. Checked on the sources of the compiler, its tests and the libs of `.stable/deps` (21 statements of that form): none has the base name in scope with an element-wise right side, so none changes meaning (`r_ij = x_ij xor y_ij` has no `r`).
- **The value.** The right side is the value of the expression before the write. The loop of FR-COMP-031 reads element i of every operand before it writes element i of a result, so the result is written straight into `a` and nothing is reserved. Only a read of `a` at other places (`a_(p_i)`) needs the value made first.
- **How it is built.** The loop writes into the tensor of a leaf named in the program (a destination), whoever else holds it. It is not the rule "a leaf that nothing else holds takes a result" (FR-COMP-031 point 7): that one is a saving the compiler may make; this one is what the program asks.

## Consequences
- FR-COMP-031 point 16 and AC-25 to AC-30; docs/lang/spec.md, the section of tensors.
- The libs can write a quarter round as four writes, with no new names and no tensor reserved, also on tensors that come as parameters.
- A reader must know that `x_i = e` is a write when a tensor `x` is in scope. It is the price of subscripts written with `_` in a language whose names may have `_`; a read has had the same rule since FR-COMP-031.
- Not decided here: a left side whose subscripts differ from those of the right side (`c_ji = m_ij`), and a write into a part of a tensor with free subscripts (`m_(r, j) = v_j`).
