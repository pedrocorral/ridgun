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
   - **What stands in a place of `m_( , )`.** One of three:
     - a value: a number, a name that is read, an expression. It fixes that dimension: `m_(3,)`
       is row 3, and `m_(i,)` is row `i` when `i` is a name of the scope. When `i` is no name of
       the scope the build says so, as for any name.
     - a range `a..b`: that dimension from `a` to `b`.
     - `..`, or nothing: the whole dimension. Nothing is the short form of `..`: `m_(3,)` and
       `m_(3, ..)` are the same.
   - This is what a place selects, in a read, in a write and in a map alike. `r = m_(3,)` is
     row 3.
   - **The algebra of indices.** A statement whose result is written with letters (`-> b_ji`,
     `b_ji = …`) and a product of indices (`@`) read the letters as indices.
     - The order of the letters of the result says where each dimension goes: `b_ji = a_ij` and
       `a_ij -> b_ji` are the transpose of `a`. With more dimensions, any order.
     - There, in parentheses, a letter alone is an index. A value is a number or `letter=value`,
       and `letter=a..b` is that index from `a` to `b`: `a_(i, j, 3) -> b_ji` (the third
       dimension at 3, then the transpose), `a_(i, j=j) -> b_i`,
       `a_(i, j=j) @ g_(j=j, k) -> c_ik`, `m_(i=at, j=a..b, k) @ g_jkl`.
     - These do not build: a letter alone when a variable of that name is in scope; an index
       that is not in the result and is not summed with another operand (`a_(i, j) -> b_i`:
       write `a_(i, j=j) -> b_i`); a letter given a value that is also in the result
       (`a_(i, j=j) -> b_ij`).
     - The result makes the tensor `b` when the value is a tensor (FR-COMP-031 point 16).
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
   - A map goes along what the subscript selects, and `f` takes one element:
     `m_(,) map f` is `f` of every element of `m`; `m_(3,) map f` of every element of row 3;
     `m_(a..b, c..d) map f` of every element of that block. So does `m_ij map f`.
   - **`arg` in a place says that this dimension is the argument of `f`**: it is not gone along,
     and `f` takes it whole.
     - `m_(, arg) map f` goes along the rows, and `f` takes a row, a tensor of one dimension.
       `m_(arg,) map f` goes along the columns, and `f` takes a column.
     - `t_(, arg, arg,) map f`, with `t` of four dimensions, goes along the first and the fourth,
       and `f` takes the matrix of the second and the third.
     - `arg` stands before what the place selects: `m_(, arg a..b) map f` goes along the rows,
       and `f` takes the elements from `a` to `b` of each row. `arg` alone is `arg ..`.
     - `arg` is written in the collection of an operator that goes along it. Anywhere else it
       does not build: `r = m_(, arg)` is an error.
     - A map with nothing to go along does not build: `m_(3, arg) map f` is an error. A row
       whole to a function needs no map: `f m_(3,)`.
   - **Every operator that goes along a collection reads a subscript so**, not `map` alone:
     `filter`, `fold` and the forms on several threads (FR-COMP-014 point 1).
     `m_(, arg) fold f init` goes along the rows, and `f` takes the result so far and a row.
   - **`filter` over a subscript gives a ragged tensor.** A ragged tensor is dense, has the same
     number of dimensions everywhere, and its size along a dimension may differ from one
     position to the next. Of a matrix of 3 by 3, `m_(,) filter (x => x > 5)` gives a tensor of
     two dimensions and three rows, of lengths 1, 2 and 1. An element keeps its order in its
     row, not its column. A map gives one result for each step, so it keeps the shape, and a
     fold gives one value: only a filter takes steps away.
   - **Open:** the ragged tensor as a type has no requirement yet: how it is written, and what
     reads, writes and operators take it. Until it has one, `filter` over a subscript is not
     built.
   - Without `in place` the result is a **new tensor** of the results, and `m` does not change.
   - `in place` after the function writes the results into `m` itself: `m_(,) map f in place`,
     `m_(, arg) map f in place`, `m_ij map f in place`. Its value is `m`, the whole tensor, so
     that operations can be written one after the other.
   - The map of a tensor is the `map` of a list (FR-COMP-014 point 1): the collection comes
     first. `m_ij map f`, `m_ij -> map f` and `map m_ij f` are one call.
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
   and a column; `m_(, arg) map f in place`, `m_(arg,) map f in place` and
   `m_(, arg) ||map f in place` change the rows and columns of `m`. Verified by the block
   compression of BlaMka (`blamka g`, `blamka p16`) on `Tensor[U64 * 8 * 16]`.
   `m_ij map f` gives a new tensor with `f` of every element, and `m` reads as before; so do
   `m_(, arg) map f` and `m_(arg,) map f` with the rows and the columns, and `m_(3,) map f`
   with the elements of row 3.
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
- 2026-12-18, later the same day (the owner's decision, which replaces the two entries before
  this one in what they say of `*`, of the place with nothing and of `m_(3,) map f`): a place
  says what is selected (a value, a range, the whole dimension), and one word, `arg`, says the
  part of a dimension in a map: with `arg` it is the argument of the function, without it the
  map goes along it. Selection and part were one mark before, so a range could not be the
  argument. `*` is no mark of a subscript.
- 2026-12-18 (the owner's decision): the algebra of indices in point 2. The order of the letters
  of the result is the order of the dimensions (the transpose), and in parentheses a value has
  its letter (`j=j`), so that a letter alone is always an index there.
- 2026-12-18 (the owner's decisions): `arg` outside the collection of an operator that goes along
  it, and a map with nothing to go along, do not build; every operator that goes along a
  collection reads a subscript as `map` does.
- 2026-12-18 (the owner's decision): what a filter over a subscript gives is a ragged tensor,
  named so in point 3. The type itself is still to be written.
