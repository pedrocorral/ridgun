---
id: FR-COMP-010
title: Typed tensors (`Tensor[...]`), subscripts, rows and columns, maps in place, and bit operations
status: implemented
priority: must
created: 2026-10-23
updated: 2026-12-18
depends_on:
  - FR-COMP-001
  - FR-COMP-002
  - FR-COMP-004
related:
  - ADR-0048
  - FR-COMP-011
verified_by: [TS-COMP-010]
---
# FR-COMP-010 — Typed tensors, subscripts, maps in place, bit operations

Corrected on 2026-12-13 (ADR-0048) where this text and the compiler differed. Each correction was
checked on the installed compiler (1.1.68) and agrees with FR-COMP-011.

## Statement
1. **The type.** A tensor holds elements of one type, side by side in one block of memory.
   - `Tensor[T]`: elements of type `T`, any rank. `T` is any type (FR-COMP-020); the numeric
     ones are those of FR-COMP-018, and this requirement is about them.
   - `Tensor[T^k]`: rank `k`, sizes not said (`Tensor[Byte^4]`).
   - `Tensor[T * d1 * … * dk]`: each size a number above 0, or free (`0` or `_`), or, in the
     parameter of a clause, a name that takes the size: `(Tensor[U64 * 16] v)`,
     `(Tensor[Byte * f * c] m)`.
   - Written as an expression, `Tensor[T * d1 * … * dk]` makes a tensor. There each size is a
     value: a number, a name that is read, or an expression in parentheses
     (`Tensor[U8 * (k + 1)]`). `0` is the size zero, a tensor of no elements, as a name whose
     value is 0 gives. `_` is not a size there and does not build.
   - An integer element keeps every bit of its type; none passes through a `Real`.
2. **Subscripts.**
   - `m_(i)` and `m_(i, j)` read an element. `m_ij`, with letters, stands for every element:
     inside an expression it is element-wise, and alone (`x = m_ij`) it is a copy of the tensor
     (FR-COMP-031 point 1, FR-COMP-022). **Deviation of the installed compiler** (checked on
     1.1.68): `x = m_ij` alone gives the same tensor, not a copy; a write to `x` changes `m`.
   - **What stands in a place of `m_( , )`.** One of four:
     - a value: a number, a name that is read, an expression. It fixes that dimension: `m_(3,)`
       is row 3, and `m_(i,)` is row `i` when `i` is a name of the scope. When `i` is no name of
       the scope the build says so, as for any name.
     - a range `a..b`: that dimension from `a` to `b`.
     - `*`: that dimension is gone along.
     - nothing: that dimension is not gone along. It stays whole in each step.
   - **A letter in parentheses never runs.** The letters that run are written without parentheses
     (`m_ij`), and they are for the algebra of indices: products as `m_ij * h_jk` and
     element-wise expressions (FR-COMP-031). `letter=value` (`m_(i=3,)`, `m_(i=a..b,)`) is not
     part of the language: the value is written alone, `m_(3,)`, `m_(a..b,)`.
   - `*` is written in the collection of a map (point 3). Outside one it does not build:
     `r = m_(*,)` is an error.
   - `m_(i) = e` and `m_(i, j) = e` write it. The write changes the tensor itself, for every name
     that holds it (FR-COMP-002 point 7). (This text said "in place when it has one holder"; the
     compiler and FR-COMP-011 write through.)
   - `m_(r,)` and `m_(,c)` read a row and a column, and a range `m_(r1..r2, c1..c2)` reads a block.
     The result is a **new tensor** with those elements: a later write to it does not change `m`.
     (This text said "a view of the buffer"; the compiler copies the elements once, and FR-COMP-011
     point 5 states the cost.)
   - `m_(r,) = v` and `m_(,c) = v` write a row and a column of `m` itself with the elements of `v`;
     a later write to `v` does not change `m`.
   - **Limit of the installed compiler** (checked on 1.1.68): a column is read and written on
     `Tensor[U64]`; on `Tensor[U32]` and `Tensor[U8]` the build says that it is not available,
     and so does a map over the rows of a `Tensor[U8]` (FR-COMP-022). A row is read and written
     on the three.
3. **Maps over a tensor.**
   - `m_ij map f` applies `f` to every element of `m` and gives a **new tensor** of the results,
     with the shape of `m`. `m` does not change.
   - `m_(*,) map f` goes along the rows and gives each row to `f` as a tensor of one dimension:
     `f` is a function of a tensor of one dimension. `m_(,*) map f` does the same along the
     columns, and `m_(a..b,) map f` along the rows from `a` to `b`. The result is a new tensor
     that holds the result of `f` for each row or column. `m` does not change.
   - A subscript with no `*` and no range goes along nothing: `m_(3,) map f` gives row 3, a
     tensor of one dimension, to `f`.
   - `in place` after the function writes the results into `m` itself, in each of these forms:
     `m_ij map f in place`, `m_(*,) map f in place`, `m_(,*) map f in place`. Its value is `m`,
     the whole tensor, so that operations can be written one after the other.
   - The map that gives a new tensor is the `map` of a list (FR-COMP-014 point 1): the collection
     comes first. `m_ij map f`, `m_ij -> map f` and `map m_ij f` are one call.
   - `||map` in each of these forms does the same on several threads (FR-COMP-001).
   - **The installed compiler** (1.1.68) reads the forms of before: `map f in m_(i,)`, a letter
     that runs in parentheses, `m_(i=a..b,)`. The new line of the compiler builds the forms of
     this point.
4. **Bit operations.** `xor`, `and`, `or`, `shl`, `shr`, `rotr`, `rotl` and `not` on `Int`, `U64`,
   `U32` and `Byte` are each one instruction of the processor, with no call. On two tensors of one
   shape written with subscripts (`A_ij xor B_ij`, `and`, `or`) they work element by element
   (the cost: FR-COMP-011 point 5).

## Rationale
- Hashing and numerical code (Argon2id, Blake2b, PBKDF2, ChaCha20) needs bit instructions and
  changes in place over blocks of 64-bit words, without turning Ridgun into a language of pointers.
- The subscript that already writes a product (`A_ik @ B_kj`) and a sum (`A_ij + B_ij`) also names a
  row, a column and an element, so the notation stays one.

## Acceptance Criteria
1. **AC-1 (the type)**: `Tensor[Byte]`, `Tensor[Byte^4]`, `Tensor[U64 * 16]`, `Tensor[U64 * 8 * 16]`
   and a pattern that takes the sizes, `(Tensor[U64 * r * c] m)`, are read, checked, formatted and
   run in `fn ::` and `op ::`.
2. **AC-2 (bit operations)**: `xor`, `and`, `or`, `not`, `shl`, `shr`, `rotr`, `rotl` on 64-bit
   integers are single instructions, and work element by element on tensors (`x_ij xor y_ij`).
3. **AC-3 (subscripts and maps in place)**: `v_(i) = …` changes `v`; `m_(r,)` and `m_(,c)` give a row
   and a column; `m_(*,) map f in place`, `m_(,*) map f in place` and
   `m_(*,) ||map f in place` change the rows and columns of `m`. Verified by the block
   compression of BlaMka (`blamka g`, `blamka p16`) on `Tensor[U64 * 8 * 16]`.
   `m_ij map f` gives a new tensor with `f` of every element, and `m` reads as before; so do
   `m_(*,) map f` and `m_(,*) map f` with the rows and the columns. `r = m_(*,)` does not
   build.
4. **AC-4 (who sees a write)**: after `b = a`, a write through `b` is read through `a`; a write in a
   function is read by its caller; a write to `r = m_(0,)` is not read through `m`.
   With two indexes too (`w_ij = w_ij + 5` on a `Tensor[U32 * 2 * 2]`): from 1.1.68.138 every
   name of the tensor and the caller read 15 (FINDINGS E211; up to 1.1.68.137 another name and
   the caller still read 10).

## History
- 2026-12-16: point 1 said `0` is a free size and did not speak of a tensor that is made, where
  `Tensor[U64 * 0]` is the tensor of no elements FR-COMP-031 point 11 needs. The line is added.
  The installed compiler (1.1.68) does this, and takes an expression in parentheses as a size.
- 2026-12-17: AC-4 no longer records a deviation for two indexes: 1.1.68.138 writes them in place
  (FINDINGS E211).
- 2026-12-18 (the owner's decision; FINDINGS E331): point 3 wrote the map that gives a new tensor
  with the function first (`map f m_ij`), the order the collection operators had up to 1.1.31
  (FR-COMP-014, History). Since 1.1.32 those words read as `map (f m_ij)`, and no case wrote the
  form. It is written `m_ij map f`, as the map of a list, and it gives a new tensor. The forms with
  `in`, which write into the tensor itself, are as they were.
- 2026-12-18 (the owner's decisions on the places of a subscript): a place in parentheses holds a
  value, a range, `*` or nothing. `*` is the dimension gone along, and nothing is the dimension
  that is not. Up to now a letter in parentheses was a value in a read (`m_(i, j)`) and an index
  that runs in a map (`m_(i,)`), and nothing written told them apart. `letter=value` is gone. The
  map that writes into the tensor itself takes the collection first, as every other:
  `m_ij map f in place` (it was `map f in m_ij`).
- 2026-12-18 (the owner's decisions): a subscript with no `*` and no range in a map gives its
  whole value to the function; a map in place gives the whole tensor it wrote.
