---
id: ADR-0020
title: A left side with an index writes the content of a tensor; `a_i = e` writes every element
status: accepted
date: 2026-11-25
supersedes: []
affects:
  - FR-COMP-031
  - docs/lang/spec.md
  - src/main/ridgun/lib/front/read/parser.ridgun
  - src/main/ridgun/lib/front/check/typecheck.ridgun
  - src/main/ridgun/lib/middle/lower/compiler.ridgun
  - src/main/ridgun/lib/back/gen/llvm.ridgun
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

## As built (1.0.87): the destination is lent, a write and a read apart are two loops, the step in place repeats
Three things the reading and the measures of 2026-11-25 added. Each follows from the decision above; none is a rule for one program.

**1. The destination is lent to the loop.** In 1.0.85 and 1.0.86 the loop got each destination as one more holder (a count taken), gave it back as a result in a tuple, and the tuple was dropped (a count given back). Nothing of that is in the decision: the loop writes the elements of a tensor that its name holds before, during and after. Measured on the `chacha rounds` of libs (sixteen tensors of one element, ten double rounds, one loop for each round): 4 500 instructions for a round in place against 2 400 with new names that move; 2 120 ns against 1 150 ns. Options:
- *Keep the destination as a holder and make the tuple cheaper.* Lost: the count and the tuple say something false (that the loop holds and gives a tensor), and each stays a cost for each destination of each loop.
- *Move the destination into the loop and move it back to the name.* Lost: the name would be empty while the loop runs; a second name of the same tensor is still a holder, so nothing is gained in meaning, and a statement is added after every loop.
- *Lend it (taken).* The leaf of a destination is the value of the slot of the name with no count (`#lend`, `NPeekSlot`); `rg_fuse_into` empties the leaf; the result is the unit, and a loop whose results are all writes gives the unit and makes no tuple. The results that are writes come first in a loop, so a result with a new name, which looks for a leaf nothing else holds, never finds a lent one.

**2. A write and a read apart are two loops.** A loop reads element i of every tensor before it writes element i of a result; that is why one loop can do `a_i = a_i + b_i` and the statements after it. It does not hold for a read at another place (`a_(p_i)`) or once before the loop (`a_(0)` as a number): in one loop with a write of `a` the first reads elements already written and the second reads the old number. 1.0.85 and 1.0.86 made one loop of them: wrong elements, no message (found on 2026-11-25 by a case written for point 3). The statement that comes second starts a new loop. No other option is right: the order of two statements is their meaning.

**3. The step in place repeats.** A function that does one loop and calls itself with `k - 1` is that loop done `k` times (FR-COMP-031 point 6). It was taken only when written with new names and a tuple given back. With writes in place the function is the same step, and simpler: the call gives every tensor as it is, each time reads what the time before wrote, nothing goes from a result to a leaf. Without it the form the owner asked for was the slow one: ten loops opened for ten rounds against one. Measured after 1 and 3 (same program): 364 ns in place, 1 150 ns with new names. The shape taken is as narrow as the one for new names; widening both is TASK-0114.

## As built (1.0.95): a name does not say which tensor it holds
The decision says: the right side is the value of the expression before the write, and a read of `a` at other places needs the value made first. Up to 1.0.94 "a read of `a`" was decided by the name. With one tensor under two names (`once a a p`, where the function writes `a_i = (a_i * 3) + tab_(p_i) + 1`) the loop wrote in place while it read the same elements by index: the LLVM back end gave one result (it reads a whole group of elements before it writes it), the runtime another (one element after the other), and neither was the value before the write. Found by the reading of the candidate 1.0.95, on a program with no step that repeats; the fault is as old as the write in place (1.0.85).

The same fault, wider, in loops of several statements, on every back end alike: in such a loop each element reads its tensors once and then every statement is done on that element. `c_i = b_i + 1` then `n = c_i + a_i`, with `a` the tensor `c` under another name, gave `n` the old elements of `a`; `a_i = a_i + b_i` then `b_i = b_i + a_i` with one tensor twice likewise. Found by the second reading of the candidate, with programs made at random and their values worked out by the rule "each statement after the one before, the right side is the value before the write".

What a loop does decides, not the names in it. A loop that writes in place **asks, when it runs**, and a name is never taken for an answer:
- **A loop of several statements with a write in place** asks one question (builtin 167): is each tensor it writes on a block of elements of its own among all the tensors it reads and writes? Yes: the loop. No: the statements one after the other, each its own loop. A tensor that is no name the block knows (a function with no parameters): always one after the other.
- **One statement that writes in place and reads tables by index** asks whether every table is apart from the tensor written (builtin 166). Apart: the loop writes in place. Not apart, or a table that is no plain name: the value is made first, then written.
- **A number that is not plain** (`t_(0)`, a call) is read once before the loop, and nothing can be asked about what it reads: a statement with one never shares a loop with a write in place.
- One statement that reads its tensors element by element needs no question: an element is read before it is written, whatever the names.

Options that lost:
- *Always make the value first, never join a write* (right, and what the write in place and the loop of several statements were made to save: a new tensor for each statement).
- *A copy of a table when it is not apart* (right for one statement; in a loop of several the copy hides what an earlier statement wrote).
- *One question for each pair of tensors* (the first form of this candidate): for sixteen tensors, 240 calls each time; one call that compares them all costs about 120 ns for sixteen.
- *Let each back end do what it does* (two meanings for one program).

Cost, measured on the rounds of ChaCha20 of libs written in place (sixteen tensors of one element, ten double rounds in one loop): 421 ns before the question, 543 ns with it; with new names 1 190 ns.

As built (1.1.65): the question is a function of the runtime of its own, `rg_write_apart`, which reads the block of each tensor once into a table on its stack and then compares numbers for the pairs. Up to 1.1.64 it read the slot, the tag and the block of the second tensor again for every pair: with sixteen tensors 2 312 instructions a question, now 1 324. Once B30 made the form with new names move its tensors (1.1.64), that cost made the rounds written in place 1.13 times the rounds with new names on LLVM; 1.06 times now (FINDINGS B32). The pairs stay, n(n-1)/2 for n tensors written: the tensors a loop writes are names in its source, a few. Not chosen: sorting the blocks, which needs its own loop and moves for those few.

## Consequences
- FR-COMP-031 point 16 and AC-25 to AC-34, point 6; docs/lang/spec.md, the section of tensors.
- The libs can write a quarter round as four writes, with no new names and no tensor reserved, also on tensors that come as parameters.
- A reader must know that `x_i = e` is a write when a tensor `x` is in scope. It is the price of subscripts written with `_` in a language whose names may have `_`; a read has had the same rule since FR-COMP-031.
- Not decided here: a left side whose subscripts differ from those of the right side (`c_ji = m_ij`), and a write into a part of a tensor with free subscripts (`m_(r, j) = v_j`).
