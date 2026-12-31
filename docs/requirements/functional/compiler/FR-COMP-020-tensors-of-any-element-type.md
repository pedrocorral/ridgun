---
id: FR-COMP-020
title: Tensors of Any Element Type
type: functional
domain: compiler
status: approved
priority: must
created: 2026-11-07
updated: 2026-12-30
depends_on:
  - FR-COMP-018
related: [FR-COMP-019, ADR-0041]
verified_by: [TS-COMP-020]
---
# FR-COMP-020 — Tensors of Any Element Type

Restated on 2026-12-13 as behaviour (ADR-0048). Which part of the compiler does each thing is the
matter of the design. What changed, and when, is in "History". In this text a *numeric tensor* is
a tensor whose elements are numbers, a *GenTensor* is a tensor whose elements are not numbers, and
"point N" is point N of "Requirements" (other documents write it "§N").

## Statement
A `Tensor` holds elements of any type, not only numbers: `String`, `Bool`, `Char`, lists, tuples,
records and ADTs. A GenTensor is written as a numeric tensor is: its shape, the reads and writes
`t_(i)`, the shape patterns. The compiler handles a GenTensor apart, so a numeric tensor keeps
its form in memory and its speed.

## Decisions
- **One name.** Every tensor is called `Tensor` in the language, whatever its element type.
  Precedent: TensorFlow tensors with `tf.string` elements.
- **The element type is part of the type**, next to the shape, and the build knows it. Reading
  `t_(i)` from a `Tensor[String * n]` gives a `String`.
- **GenTensor inside.** A GenTensor is a kind of value apart from a numeric tensor. What is made
  for numeric tensors (the fast forms of `@`, the matrix product, the operations on rows and
  columns) never receives one.

## Requirements
1. **Element types.** `Tensor[T * n ...]` and `Tensor[T]` accept any type `T`,
   in types and in allocation expressions. For `Tensor` this replaces the build error of
   FR-COMP-018 §2.
   - The type of a tensor is written with brackets, and in no other way. `Tensor(T, n ...)`,
     with parentheses and commas, is not a form of the language: written in a type or in an
     expression it does not build, and the message gives the form with brackets.
     Another type keeps its argument in parentheses where it has one (`Box(Int)` is `Box (Int)`,
     FR-COMP-008): the rule is of the tensor, whose element and sizes stand in brackets.
   **Deviation of the installed compiler** (run by the executor on a build of 1.1.68.180, not
   by this session): the form does not build, but with other messages. In a signature
   `Tensor(Int, 2)` says "'2' cannot start a type" and three errors that follow from it; as an
   expression it says "a tensor literal is the list of its values written after its name".
   Neither gives the form with brackets.
2. **Element typing.** `t_(i ...)` has the element type of `t`, for every tensor, the numeric ones
   included. An element of a `Real` tensor is a `Real`: `echo t_(1)` prints the number and
   `t_(1) + 1.0` passes the type check.
3. **Reads and writes.**
   - `t_(i ...)` reads an element and `t_(i ...) = v` writes it, in constant time and in place, as
     on a numeric tensor.
   - An index of fewer dimensions than the tensor has reads a row (`row = m[0]`, spec.md
     "Indexing"). The row has the type of a tensor of the remaining dimensions. This holds on every
     target.
   - A literal has the dimensions its rows give when they are literal Lists of one shape:
     `Tensor [[1.5, 2.5], [3.5, 4.5]]` is 2 by 2. The List is written after a space, as an
     argument is. `Tensor[` with the bracket touching starts the type with its sizes
     (FR-COMP-010 point 1), so `Tensor[1, 2, 3]` does not build, and the message says how the
     literal is written. **Deviation of the installed compiler** (checked on 1.1.68):
     `Tensor[1, 2, 3]` builds as the literal.
4. **Passing by reference.** A tensor given to a function, or returned by one, is not copied, as
   with numeric tensors.
5. **Memory (RMM).** Writing an element adds one reference to the new value and drops one from the
   old value. Freeing a tensor drops one reference from every element. Cloning a tensor adds one
   reference to every element.
6. **Initial values.**
   - An allocation can give an initial value for every element type (for example a `Visit` value
     repeated `n` times).
   - The syntax is `Tensor[T * dims] with v`, for example `Tensor[Visit * 10] with Visit "ana" 1`
     or `Tensor[Char * 8 * 8] with '.'`. `v` has type `T`.
   - An allocation without an initial value is allowed only for element types with a default
     value: `0` for numbers, the character of code 0 for `Char`, `""` for `String`, `False` for
     `Bool`, `[]` for lists. For tuples, records and ADTs it is a build error.
7. **Numeric-only operations.**
   - `@` (einsum), element-wise arithmetic and matrix products are build errors when an operand
     has elements that are not numbers.
   - An operand whose element type is not known (a parameter typed `Tensor`) is a build error too.
     So are reading, writing and showing the elements of such a tensor. The reason: what the
     program must do for each depends on the element type, and the tensor does not carry that
     type at run time. (It carries its shape and, when it is numeric, the kind of its numbers
     for its text: point 10.)
   - `Tensor_GPU` keeps numeric elements only (the error of FR-COMP-018 stays for it).
8. **Index out of range.** On every tensor, numeric or not, a read or write with an index outside
   the shape (`i < 0` or `i >= d`) stops the program with
   `runtime error: tensor index out of range` (stderr, exit status 1), as FR-COMP-017 does for a
   call that matches no clause.
   - The program does not get a zero value, and nothing is written outside the tensor.
   - A negative index is out of range; it does not count from the end.
   - This covers element access (`t_(i ...)`, also with fewer indices than the rank) and row and
     column slices (`m_(r,)`, `m_(,c)` and their writes).
9. **Lists.** `tensor from list xs` (one dimension, any element type) and `tensor to list t` are
   native operations: no Ridgun code runs for each element.
10. **Showing and comparing.**
    - `echo` and `==` on a GenTensor show and compare the elements by their type.
    - Two tensors are equal when they have the same sizes and the same elements. `==` between
      two tensors of different sizes is `False` and `!=` is `True`, written whole or with
      letters (`m == b`, `m_ij == b_i`): it asks no size of its operands and never stops the
      program. (The requirements session, 2026-12-28, from FR-COMP-030 point 1, which lets no
      combination end in an error at run time: `m == b` gave `False` and `m_ij == b_i`, of the
      same two, stopped the program; FINDINGS E1045. Not chosen: to refuse it when the program
      is built, since the sizes are mostly not known then.)
    - `echo` and string interpolation show the elements of a numeric tensor by their type too
      (`data=[1, 2]` for `Int`, `data=[1.5, 2.5]` for `Real`).
    - A tensor literal of `Real`s keeps its values and has type `Tensor[Real]`. A literal that
      mixes `Int` and `Real` is a build error.
    - The text of a numeric tensor is the same wherever it is shown: alone, as any expression,
      inside a List, a tuple, a constructor or a text.
    - For that a numeric tensor keeps the kind of its numbers at run time. Everything that makes a
      tensor sets the kind: from the values the tensor is made of, from the tensor it is made
      from, or from what it computes. The text is written from that kind. (The way not chosen is
      in "Rationale".)
    - The images with the old runtime (Windows, macOS, `RIDGUN_RUNTIME=old`) have tensors that do
      not keep their kind. There the text of a numeric tensor is written from the type the build
      knows at the place where the tensor is shown. This second way goes away with that runtime
      (TASK-0096).
      **Deviation of the installed compiler** (checked on 1.1.68 with `RIDGUN_RUNTIME=old` and
      `--target x86_64-elf`): `re = Tensor [1.5, 2.5]` then `echo re` prints `data=[0.0, 0.0]`.
11. **Parallel writes.** `|| ... -> out[i]` into a GenTensor builds, as into a numeric tensor, and
    gives what the lines give one after another. Two parallel tasks can change the reference count
    of the same value: the compiler keeps the counts right. Where it does not run the lines at the
    same time, `ridgunc steps` says so (FR-COMP-047 point 9).
    **Deviation of the installed compiler** (checked on 1.1.68): the build error comes when the
    `||` lines stand under a header expression. When they stand in the middle of a block the
    program builds and stops when it runs ("field index out of range").
13. **Sending tensors.**
    - A tensor sent to an agent (`send`, `ask`) or
      given as the initial state of an agent is a copy. The receiver never gets the tensor of the
      sender, so a write on one side never reaches the other.
    - This holds for every value that crosses to another agent, the reply included, and at any
      depth (ADR-0041). Every part that is or holds mutable data (a tensor of any element type) is
      copied. A list, tuple, constructor or record that holds one is rebuilt. Every other part is
      shared. The type of the value decides what is copied.
    - Ridgun has no shared type (`shared ::` was removed by FR-COMP-009).
12. **Backends.** Every requirement holds on LLVM, the pure x86-64 encoder and the ARM64 encoder
    (ELF64, Mach-O 64, PE32+).

## Phases
1. Element typing in the type check (point 2). It also fixes `Real` tensor elements.
2. GenTensor storage with RMM (points 1, 3 to 6, 8 and 10), on every back end.
3. Native list conversion (point 9).
4. Build errors for numeric-only operations, `Tensor_GPU` and parallel writes (points 7 and 11).
5. Errors of range on numeric tensors (point 8) and copies on send (point 13).

## Implementation status (0.9.45)
- Built the LLVM way and by the pure x86-64 encoder, a program does the Statement (shape patterns
  included) and points 1 to 11 and 13 (phases 1 to 5).
- Every case of `tests/cases/tensors` gives the same output and exit status built the LLVM way and
  by the pure x86-64 encoder (`--target x86_64-elf`).
- Point 12: the ARM64 build of a program with a GenTensor stops with a message that names what
  the ARM64 runtime lacks, and writes no file (checked on 1.1.68; TASK-0096). The ARM64 runtime
  has no `Real` and no GenTensor yet.
- A GenTensor has one or two dimensions; a third dimension is a build error.
- Initial value (point 6): `Tensor[T * dims] with v` works on numeric tensors of any rank and on
  GenTensors of one or two dimensions.
- A tensor made by a generic function (`Tensor[V * n] with v`) is a GenTensor even when `V` is
  `Int` or `Real`. A function with a `Tensor[Int]` or `Tensor[Real]` parameter takes it: a read
  and a write through the parameter find out at run time which kind of tensor they got. Only
  programs that make such a tensor pay for that check.
- Making a GenTensor of n elements costs one allocation and n references, not n appends to a
  list.
- `@` on `Tensor[Real]` operands computes with `Real`s.
- **Limit of the installed compiler** (checked on 1.1.68): a generic function that reads a
  numeric `Tensor[Real]` (made with `Tensor[Real * n]`, not by a generic function) gets the 64
  bits of the number as an `Int` (1.5 is read as 4609434218613702656).
- `A @ B` without indices is the matrix product of two tensors of rank 2, the same as
  `A_ik @ B_kj`. It works on `Int` and `Real`, in a chain, and with a call as an operand. A known
  rank other than 2 is a build error.
  **Deviation of the installed compiler** (checked on 1.1.68): the error comes when the rank is
  written in the type of a parameter. With `a = Tensor[Int * 2 * 2 * 2] with 1`, `a @ a` builds
  and gives a tensor of shape `[2, 2]`.

## Open questions
- None is open. ADR-0041 (2026-12-12) decided the last one: a tensor inside a list, an ADT or a
  record is copied on send, and the reply of an agent is copied as a message is (point 13).

## Rationale
- An indexed collection of any type with constant-time access is a basic building block: memo
  tables, caches and hash maps with any value type, lookup tables, graph adjacency lists. Lists
  give linear-time access, and tensors held only numbers.
- The ridgun-libs team asked for this as a separate `Array A` type (2026-11-07). Ridgun provides
  it as `Tensor` instead, with one name and one syntax for every element type.
- The text of a numeric tensor (point 10). Not chosen: to take the type the build knows at each
  place a value is shown, and to give it to the runtime as a description of the whole type. A
  tensor in a generic function, or in a constructor of a type with parameters, has no known type
  there, so the text would still be wrong at some depth.

## Out of scope
- Sparse tensors (FR-COMP-019).
- `Tensor_GPU` with non-numeric elements.

## History
- 2026-12-30, point 11: the build error "until a safe rule is defined" is gone. A program that
  writes a GenTensor from `||` lines is right Ridgun; the only reason for the error was code the
  compiler did not have (FR-COMP-047 point 9: the build stops only for a fault of the program
  against the language). the owner: "Pues que lo escriba y BIEN escrito".
- 2026-11-07: the user decided point 8 (an index out of range stops the program) and point 13 (a
  sent tensor is a copy).
- Before this requirement every element was typed `Int`, so a `Real` element printed its raw
  64-bit pattern (point 2).
- 0.9.45: done on LLVM and the pure x86-64 encoder. A GenTensor is not a kind of block of its own,
  as "Decisions" had planned: one of one dimension is held as a list is, one of two dimensions as
  a list of rows, and the type check keeps numeric-only code away from it. Details:
  `docs/etc/gentensor.md`.
- 0.9.45 (libs report 2026-11-08): a tensor made by a generic function is taken by a `Tensor[Int]`
  or `Tensor[Real]` parameter for writes as for reads. Making a GenTensor became one allocation
  and n references instead of n appends: 1,000,000 `String` elements in about 20 ms instead of
  790 ms. `@` on `Tensor[Real]` computes with `Real`s (loops; the LLVM way has a faster path for
  two operands of rank 2); before, it multiplied the bits as integers and gave zeros.
- 1.1.12: `A @ B` without indices became the matrix product. Before, it built and stopped at run
  time with "operator on values of wrong type" (FINDINGS A51).
- Up to 1.1.36 the elements of a tensor whose element type is not known were read as `Int`, and
  a `Real` tensor gave the bits of its numbers (FINDINGS E29). Now they do not build (point 7).
- Up to 1.1.52 a message whose tensor was inside a list, an ADT or a record was a build error,
  and from 1.1.50 so was every message of a type that can hold a tensor, `Close` included
  (FINDINGS A155).
- 1.1.53 (ADR-0041, decided by the user on 2026-12-12): every value that crosses to another agent
  is copied in its mutable parts, at any depth, the reply included (point 13).
- Up to 1.1.55 a literal had no dimensions, so `m[1]` of a literal table had the type of an
  element, and an x86-64 image stopped there with an illegal instruction (FINDINGS A160). Now a
  literal has the dimensions of its rows (point 3).
- 1.1.56 (FINDINGS A52): a numeric tensor keeps the kind of its numbers at run time, and its text
  is the same wherever it is shown (point 10).
- 2026-12-13: point 7 said a tensor holds its elements as 64-bit words and nothing of their
  type; point 10 keeps the kind of the numbers, and FR-COMP-022 and FR-COMP-031 pack `U8`, `U16`
  and `U32`. Point 7 now agrees with them.
- 2026-12-16: point 3 says how the literal is told from the type with its sizes: by the space.
  A rule on what the first value is cannot hold: `Tensor[True, False]` begins as a type does.
- 2026-12-25 (the owner's decision): `Tensor(T, n ...)` is removed. It was the first way the type
  was written (0.9.9, 2026-10-22: types with parameters took parentheses); the form with brackets
  came with FR-COMP-010 the day after, and this requirement and FR-COMP-018 went on naming both.
  It never built as an expression. The owner keeps the form with brackets "because it is more
  mathematical"; the first one may go. Not chosen: both forms kept, two ways to write one thing
  and a rule of its own for a type word that `(` touches, which in an expression is a call of a
  constructor. What it costs: nothing that built. The line written here first said that the form
  built in a signature; run on 1.1.68.180 it does not ("'2' cannot start a type"), so the change
  is the message. `docs/examples/06_tensors_and_einsum.ridgun` writes it in three signatures.
- 2026-12-28 (the requirements session): point 10, two tensors of different sizes are not equal,
  with letters as without; before, the form with letters stopped the program (FINDINGS E1045).
