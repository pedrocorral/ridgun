---
id: FR-COMP-031
title: An element-wise expression on tensors is one loop over machine words
status: implemented
priority: must
created: 2026-11-19
updated: 2026-12-25
depends_on: [FR-COMP-020, FR-COMP-022, FR-COMP-030]
related: [ADR-0013, ADR-0020]
verified_by: [TS-COMP-031]
---
# FR-COMP-031 — An element-wise expression on tensors is one loop over machine words

## Statement
1. **The expression.** An element-wise expression is built from tensor reads with subscripts
   (`a_ij`, `a_i`), numbers (an `Int` or a `Real`, the same for every element) and the operators
   `+ - * / %`, `and or xor`, `shl shr rotl rotr`, `mulhi clmul clmulhi`, with any depth and
   parentheses: `((a_i + b_i) xor d_i) rotl 16`. Its value is a new tensor with the operators
   applied to each element.
2. **Subscripts.** One letter is enough for a tensor of one dimension (`a_i`; any letter is a
   subscript letter). Every tensor read has the subscripts of the result, its first ones or its
   last ones:
   `a_ij + b_j` uses `b` along the first dimension, `a_ij * c_i` uses `c` along the last. Other
   combinations keep the older form of two tensors (`a_ij + b_ji`).
3. **Element types.** All the tensors of one expression have the same element type. It gives the
   width and the arithmetic. In every integer type a shift or rotation count is taken modulo the
   width, `shr` is logical, and `/` and `%` by zero give 0.
   - `Int`, `U64`, `I64`, `Usize`: 64 bits; `+ - *` wrap at 2^64, `/` and `%` are signed.
   - `U8`, `U16`, `U32`: 8, 16, 32 bits, unsigned; at that width `+ - *` wrap and `rotl`, `rotr`
     rotate.
   - `Real`: IEEE 754 binary64 (FR-COMP-030); `+ - * /` only, and its numbers are `Real`.
4. **Packed tensors.** `Tensor[U16]` and `Tensor[U32]` store 2 and 4 bytes per element, as
   `Tensor[U8]` stores 1 (FR-COMP-022). Each is its own type: compatible only with a tensor of the
   same element type. An element reads as an `Int`. Writing an `Int` outside the range of the type
   stops the program (`runtime error: U32 element out of 0..4294967295`). The interfaces of bytes
   (strings, files, hashes, system calls) take `Tensor[U8]` only.
5. **One loop.** An expression runs as one pass over the elements: each operand is read once and the
   result written once, with no call and no allocation per operator.
6. **Several statements, one loop.** Consecutive statements of a block that each bind an
   element-wise expression, over tensors of one element type and the same subscripts, run as one
   loop with several results. A value one statement gives to a later one is not stored in between.
   The element type must be known from the text: a parameter typed `Tensor[U32 * n]`, a tensor made
   with `Tensor[U32 * n]`, or a result of such a statement. Statements that read a tensor by index
   join a loop like the others, when that tensor does not come from the loop's statements.
   A function that does one such loop on its tensors and then calls itself with the results and one
   less in its counter runs as that loop done that many times, without a call in between:
   ```ridgun
   fn :: rounds Tensor[U32 * n] Tensor[U32 * n] Int => Tensor[U32 * n] Tensor[U32 * n]
         rounds a b k =
           | k <= 0 => (a, b)
           | otherwise =>
             a1 = a_i + b_i
             b1 = (b_i xor a1_i) rotl 7
             rounds a1 b1 (k - 1)
   ```
   This way of writing has no rule of its own: the rule of FR-COMP-036 takes it, with its checks
   (the clauses before, the names, the leaves), and says which functions are taken (any place of the
   counter, any stop that compares a number that moves with something fixed, any first branch). A
   number the loop reads must be plain (names, whole numbers, operators), also in this first way of
   writing: the loop reads a number once for all the times, and a call must run each time
   (FR-COMP-036 point 5). The first way of writing, the form that is recognised: the counter is the
   last parameter; the first branch is `k <= 0` and gives back some of the parameters, in their
   order (the state); the second is the statements of one loop followed by the call, with one new
   name for each tensor of the state and `k - 1`. Every other parameter goes to the call as it is (a
   tensor that does not change, a table read by index), or, when it is a number, with a constant
   added or taken away (`at + 4`): the loop then reads a number that moves by that much each time.
   The loop does not read the state by index.
   The same step written with writes in place (point 16) is taken too: the first branch is `k <= 0`
   and gives `()`; the second is one loop whose results are all writes into parameters, followed by
   the call with every parameter as it is (a number that is not written may move by a constant) and
   `k - 1`. Each time reads what the time before wrote, so nothing goes from a result to a tensor.
   Not taken, and run as written: a step that reads a written tensor by index or inside a number,
   a call that gives the tensors in other places. A step that reads its counter is taken
   (FR-COMP-036 point 5; this text said it was not).
   ```ridgun
   fn :: rounds Tensor[U32 * n] Tensor[U32 * n] Int => ()
         rounds a b k =
           | k <= 0 => ()
           | otherwise =>
             a_i = a_i + b_i
             b_i = (b_i xor a_i) rotl 7
             rounds a b (k - 1)
   ```
7. **In place.** A tensor the expression reads for the last time, and that nothing else holds, takes
   a result instead of a new tensor. A tensor with another name or owner is never taken so.
8. **The instructions of the machine.** A program built the LLVM way holds the loop itself, on bare
   elements of the machine type, in three versions: plain x86-64, AVX2 and AVX-512. It runs the
   widest the machine has; `RIDGUN_CPU=2` or `RIDGUN_CPU=3` in the environment keeps it at the plain
   or the AVX2 version. A program built by the x86-64 encoder or for WebAssembly runs the same
   expression element by element: the same result, slower.
9. **Wide and carry-less products.** Three operators on integers, on plain `Int`s and element-wise:
   - `a mulhi b`: the high half of the product of the two numbers taken as unsigned, at the width of
     the type (64 bits for `Int`). With `*`, which gives the low half, it is the whole product.
   - `a clmul b` and `a clmulhi b`: the low and the high half of the product without carries (the
     product of two polynomials over GF(2)), at the width of the type.
   - In a program built the LLVM way `clmul` on 64 bits uses the instruction of the processor when
     it has one (PCLMULQDQ); elsewhere it is computed bit by bit.
10. **Selection by index.** Inside an element-wise expression `t_(index)`, with an element-wise
    expression as the index, reads `t` at the index each element gives: `t_(x_i)`,
    `t_((x_i shr 4) and 15)`. `t` has any shape and is read as one row of elements. The tensors of
    the index are integers and may have another element type than `t`; the result has the element
    type of `t` and the shape of the index. An index outside `t` stops the program
    (`runtime error: tensor index out of range`).
11. **One number from all the elements.** `tensor sum e`, `tensor min e` and `tensor max e`, where
    `e` is an element-wise expression or a tensor, run in the loop of the expression and give one
    number: an `Int` for integer tensors (elements are joined as 64-bit numbers: a sum of bytes is
    not cut to a byte; `min` and `max` compare `Int` elements as signed), a `Real` for `Real`
    tensors. With no elements the result is 0.
12. **Bytes and words.** The elements of a packed tensor are stored with their low byte first, so
    the same bytes can be read as elements of another width:
    - `tensor bytes t`: a `Tensor[U8]` of one dimension with the bytes of a `Tensor[U8]`,
      `Tensor[U16]` or `Tensor[U32]`. `tensor u16 from bytes b` and `tensor u32 from bytes b`: a
      tensor of one dimension with the bytes of a `Tensor[U8]` as elements of that width. Bytes that
      are not a whole number of elements stop the program.
    - `tensor interleave [t0, t1, ...]`: the tensors of the list (one element type, n elements each)
      side by side: a tensor of one dimension whose element `i * k + j` is element `i` of tensor
      `j`. It turns "one tensor per word, n blocks each" into "n blocks, one after the other".
    - `tensor get le32 b off step n` (and `be32`, `le16`, `be16`, `le64`, `be64`): a tensor of one
      dimension with the `n` words read from the bytes of `b` at `off`, `off + step`, ..., in that
      byte order. `tensor put le32 b off step w` (and the others) writes the words of `w` there.
      Words of 16 and 32 bits are `Tensor[U16]` and `Tensor[U32]`; of 64 bits, a tensor of 64-bit
      elements. A word outside the bytes stops the program
      (`runtime error: byte range out of bounds`).
13. **Width.** `e as U8`, `e as U16`, `e as U32` and `e as U64` give an integer at another width:
    cut to it, or widened with zeros. Inside an element-wise expression it lets tensors of two
    element types meet (`msg_i xor (w_i as U8)`); on a plain `Int` it keeps the low bits.
14. **Writing by index.** `t_(index) = value`, with an element-wise index, writes each value at its
    index: `q_(p_i) = v_i + 1`. The elements go in order: if two name one place the last wins, and
    one that reads `t` reads what those before wrote. An index outside `t` stops the program.
16. **Writing every element.** `a_i = e`, where `a` is a tensor in scope and `e` an element-wise
    expression with the subscripts of the left side, writes element i of `e` into element i of `a`:
    `a_i = a_i + b_i`, `m_ij = m_ij * 2`. It is the rule of every write of a tensor (`t_(3) = v`,
    `t_(r,) = g`, point 14): **a left side with an index writes the content of the tensor; a left
    side without one gives a name to a value** (`c = a_i + b_i`). `a` and `e` have one shape and one
    element type: another shape stops the program, another element type does not build.
    - The tensor is the same one after the statement: every holder of it sees the new elements, also
      the caller that gave it as an argument. The name `a` is not bound again, so it needs no `mut`.
    - The right side means what it means in `c = e`: the value of `e` before any element of `a`
      changes. Nothing is reserved when element i of `e` needs only the elements of that place (the
      usual case, point 7: "element i of every operand is read before element i of a result is
      written"); when `e` reads `a` at other places (`a_(p_i)`), the value is made, then written.
    - Consecutive statements of this and of the binding form, on tensors of one element type, same
      subscripts, are one loop (point 6). A later one of the run reads the new elements of `a`.
    - A name with letters after its last `_`, on the left of `=` or after `->`, makes or writes
      a tensor when the value is a tensor: `b_ji = a_ij` and `a_ij -> b_ji` make the tensor `b`
      (FR-COMP-010 point 2, the algebra of indices); `b_ji = a_ij` whether a tensor `b` is in
      scope or not, `a_ij -> b_ji` when none is (next line). When the value is no tensor it is a
      name like any other: `sum_sq = 0`.
    - **After `->`, a tensor that is in scope is neither written nor made again: it does not
      build.** `a_i * 3 -> a_i`, with a tensor `a` in scope, is an error at compile time. The
      message names `a`, says it is already a tensor, and gives the write: `a_i = a_i * 3`. So
      the elements of a tensor are written in one way, the `=` of this point, and `-> b_ji` only
      makes a new tensor (the owner, 2026-12-22).
    - **Deviation of the installed compiler** (1.1.68): with two indexes (`w_ij = w_ij + 5`) the
      other holders and the caller do not see the write (FR-COMP-010, deviations).
15. **Errors.** At compile time: tensors of different element types, a tensor of a type that is not
    a number, a `Real` tensor with an `Int` number or with an operator other than `+ - * /`,
    subscripts that do not fit, a tensor in scope named with a subscript after `->` (point 16).
    At run time: tensors whose shapes differ stop the program with
    `runtime error: element-wise expression: the shapes differ` (1.1.68: not `[2, 3]` and `[3, 2]`).
17. **A letter twice on one tensor is its diagonal.** Where a tensor is read or written with a
    letter that stands at two of its places, or at more, those dimensions are walked together by
    that one letter: `a_ii` is the elements of `a` whose two places are the same number, a tensor
    of one dimension along `i`. So `d_i = a_ii` is the diagonal of `a`, `a_ii = x_i` writes it and
    leaves every other element as it is, `a_ii + b_i` is an element-wise expression as any, and
    the other letters stay what they are (`x_ijk = t_iijk`, `y_ij = t_ijj`). It is one rule for
    every place where a tensor takes letters. It never adds: no sum is made that no word asks
    for. The sum of a diagonal is written with the word, `tensor sum a_ii` (point 11). The
    dimensions under one letter have the same size: sizes known when the program is built and
    different do not build, and at run time they stop the program with the message of point 15.
    A name that is no tensor in scope, written with a letter twice (`b_ii = x_i` with no `b`),
    does not build, with a message at the letter: nothing says what its other elements are.

## Rationale
The cryptography of the libraries used tensors as arrays and did every step element by element on
`Int`, because an operator on tensors was a call that read two tensors and allocated a third, and
because every element had 64 bits. Hand-written kernel code for the same algorithms is fast for
reasons a compiler can give to any tensor expression: elements of the width of their type, values
kept in registers across operations, one instruction for many elements, and no call or allocation in
the loop. None of this is special to cryptography: the same rule serves linear algebra, filters on
columns, images, hashes and counting.

## Acceptance Criteria
1. **AC-1**: `(a_ij * k) + 1`, `(a_ij shr 4) and 0xFF` and `((a_ij + b_ij) xor d_ij) rotl 16` give
   the values of `tests/cases/tensors/fused_elementwise_expressions.ridgun`.
2. **AC-2**: `(a_k xor b_k) + 1` on `Tensor[U64 * n]` builds and gives one value per element.
3. **AC-3**: `a_ij + b_j` and `a_ij * b_i` use `b` along the first and along the last dimension.
4. **AC-4**: they work on `Tensor[U8]` (wrapping at 256) and on `Tensor[Real]` with `Real` numbers.
5. **AC-5**: on `Tensor[U32]`, `0xFFFFFFFF + 2` is `1` and `(0xFFFFFFFF xor 2) rotl 16` is
   `4294836223`; on `Tensor[U16]`, `((40000 * 3) + 65535) rotr 4` is `64843`.
6. **AC-6**: an element of a `Tensor[U32 * 2 * 3]` reads back the `Int` written; writing
   `4294967296` stops the program.
7. **AC-7**: the eight statements of the ChaCha20 quarter round on four `Tensor[U32 * n]` give the
   result of RFC 8439 section 2.1.1 in every element.
8. **AC-8**: after `kept = x` and `s = add x y`, `x` and `kept` keep their values; `add s y`, where
   `s` is not used again, gives the sum.
9. **AC-9**: `a_i * 2` on a `Tensor[Real]` and `a_i xor b_i` on a `Tensor[U32]` and a `Tensor[U8]`
   do not build.
10. **AC-10**: tensors of 3 and 4 elements in `a_i + b_i` stop the program: the message of point 15.
11. **AC-11**: every case here prints the same built the LLVM way at levels 2, 3 and 4
    (`tests/runtime/run-fuse-levels.sh`), by the x86-64 encoder and for WebAssembly.
12. **AC-12**: `t_(x_i)` on a table of 4 bytes and indices `3 0 2 1 3` gives the bytes in that
    order; `(t_(p_i + 1) xor k_i) rotl 8` with `t` a `Tensor[U32]` and `p` a `Tensor[U8]` builds; an
    index 4 into 4 elements stops the program; an index made of a `Real` tensor does not build.
13. **AC-13**: `tensor sum (a_i * b_i)` on `Real` tensors is the dot product; `tensor sum` of 1000
    bytes of 255 is 255000; `tensor max (a_i xor b_i)` is 0 for equal tensors; `tensor sum`,
    `tensor min` and `tensor max` of a tensor of no elements are 0.
14. **AC-14**: `(0 - 1) mulhi (0 - 1)` is `-2` (2^64 - 2), `0x100000000 mulhi 0x100000000` is 1; on
    `Tensor[U32]`, `0xFFFFFFFF mulhi 0x10000` is `65535`.
15. **AC-15**: `3 clmul 3` is 5, `7 clmul 5` is 27, `0x8000000000000000 clmulhi 2` is 1;
    element-wise on `U64` and `U8` the results are those of the bit-by-bit definition, with and
    without the instruction of the processor.
17. **AC-17**: the quarter round of ChaCha20 written as such a function gives, for 0, 1, 2 and 20
    times on 300 elements, the result of doing the step that many times one call at a time, and for
    1 time the result of RFC 8439 2.1.1; the tensors given to it keep their values.
18. **AC-18**: `tensor u32 from bytes` of the bytes of `"abcdefgh"` is `1684234849 1751606885`,
    `tensor bytes` of it gives the 8 bytes back; `tensor interleave [x, y, z]` of three tensors of 3
    elements has 9 elements, `x_0 y_0 z_0 x_1 ...`; 5 bytes as `U32` stop the program;
    `tensor bytes` of a `Tensor[U64]` does not build.
19. **AC-19**: ChaCha20 on a page of 4096 bytes (64 blocks at once: the rounds, `tensor interleave`
    of the 16 tensors, `tensor bytes`, and `xor` with the message) gives the bytes of an
    implementation written apart, which gives the bytes of RFC 8439 2.4.2; encrypting the result
    gives the message back.
20. **AC-20**: a step with a state of two tensors, a tensor that does not change, a table read by
    index and a number that moves by 3, written as a function that calls itself, gives for 0, 1, 2
    and 9 times the result of one call for each time.
21. **AC-21**: from the bytes of `"abcdefghijklmnop"`, `tensor get le32 b 0 4 4` is
    `1684234849 1751606885 1818978921 1886350957`, `tensor get be32` is `1633837924 ...`;
    `tensor put le32 out 0 8 w` and `tensor put be32 out 4 8 w` on 16 bytes give `abcddcbaefghhgfe`;
    a word at byte 13 of 16 stops the program; `tensor put le32` with `Tensor[U16]` does not build.
22. **AC-22**: `msg_i xor (w_i as U8)` on a `Tensor[U8]` and a `Tensor[U32]` builds and uses the low
    byte; `(b_i as U32) shl 24` widens; `0x1FF as U8` is 255.
23. **AC-23**: `q_(p_i) = v_i + 1` with `p = 7 0 3 3` and `v = 10 20 30 40` leaves `41` at place 3;
    `q_(p_i) = q_i` with `p = 1 2 3 3` on `1 2 3 4` leaves `1 1 1 1`; an index of 4 into 4 elements
    stops the program.
24. **AC-24**: twelve statements in a row that each read a `Tensor[U8]` and a `Tensor[U64]` by index
    give the values of the statements done one by one (a loop with tensors of several element types
    takes at most 20 tensors; the statements after them make another loop). One expression with more
    than 20 tensors of several types does not build (a limit of the installed compiler).
16. **AC-16**: every integer operator on `U8`, `U16`, `U32` and `U64` tensors gives the value of its
    definition (`src/test/ridgun/test operator matrix.ridgun`, rows `E`).
25. **AC-25**: after `a_i = a_i + b_i` on two `Tensor[U32 * 16]` of 1 and 2, every element of `a` is
    3 and `b` is unchanged; a second name of the same tensor (`kept = a` before the statement) reads
    3 too; in a function that takes `a` as a parameter, the caller reads 3 after the call.
26. **AC-26**: the statement reserves no tensor: the number of live blocks is the same before and
    after it, for a tensor with one holder, with two holders, and for a parameter.
27. **AC-27**: the four statements of a ChaCha20 quarter round written `s0_i = s0_i + s4_i`,
    `s12_i = (s12_i xor s0_i) rotl 16`, ... give the tensors the values of AC-7 and reserve none.
28. **AC-28**: `a_i = b_i + 1` with tensors of 3 and 4 elements stops the program with the message
    of point 15; `a_i = r_i` with `a` a `Tensor[U32]` and `r` a `Tensor[Real]` does not build;
    `n_i = b_i` with `n` an `Int` in scope does not build; `a_i = 5` with a tensor `a` in scope does
    not build, and neither does `mut a_i = 5`; the message says what the statement means.
29. **AC-29**: `r_ij = x_ij xor y_ij` with no `r` in scope binds a new tensor named `r_ij`, as
    before; `q_i = q_(p_i)` with `p = 1 2 3 3` on `1 2 3 4` leaves `2 3 4 4` (the value is made
    before it is written; compare AC-23, where the write by index goes in order).
30. **AC-30**: the cases of AC-25 to AC-29 print the same built the LLVM way at levels 2, 3 and 4,
    by the x86-64 encoder and for WebAssembly.
31. **AC-31**: a tensor written by `a_i = e` is lent to the loop: the loop is no holder of it and
    gives no value for it. After a loop with a write and a new name the written tensor, its second
    name and the new tensor read their elements; a tensor made, written and dropped in a function
    called 2 000 times leaves no block; ten double rounds of ChaCha20 on sixteen tensors written in
    place take no more time than written with new names that move, within a tenth (the two forms
    cost the same, and a measure of equal costs falls on either side).
32. **AC-32**: a function that writes its tensors in place and calls itself with them and `k - 1`
    gives, for 0, 1, 2 and 50 times, what the step done that many times gives; a number that moves
    is read anew each time; a second holder reads the written elements; nothing is reserved; a
    function that reads its counter, and one that gives its tensors in other places, give the values
    of the function as written.
33. **AC-33**: a statement that writes a tensor in place and a statement that reads that tensor by
    index (`a_(p_i)`) or inside a number (`a_(0)`) are two loops, in either order: the reader sees
    the tensor as it was before a later write and as it is after an earlier one.
34. **AC-34**: a step that repeats and reads a tensor after a number that moves (`a1 = a_i + at`,
    `b1 = b_i + a1_i`) builds and gives the values of the step done that many times.
35. **AC-35**: `tensor sum e`, `tensor min e` and `tensor max e` give a number, and what is done
    with it is done after the loop: `(tensor sum a) + k` is the total plus `k`;
    `a_i + (tensor sum b)` adds the total of `b` to every element of `a`.
36. **AC-36**: an element-wise expression reads the tensor a function with no parameters gives
    (`a_i + seed_i`) with the elements of the result of that function, and calls the function once
    for each place it is written.
38. **AC-38**: with a tensor `a` in scope, `a_i * 3 -> a_i` does not build; the message names
    `a` and gives `a_i = a_i * 3`. With no tensor `b` in scope, `a_ij -> b_ji` builds and makes
    `b`, as before.
37. **AC-37**: statements are done one after the other, and the right side of a write is its value
    before the write, also when one tensor is given under two names: a statement that writes it in
    place and reads it by index under the other name gives every element from the elements as they
    were; a later statement that reads it under the other name (element by element, by index, or
    inside a number) reads the new elements; two writes of it under two names follow each other. A
    program built the LLVM way, by the x86-64 encoder and for WebAssembly gives the same. Statements
    that share a loop keep sharing it when their tensors are apart.
39. **AC-39 (a letter twice)**: with `a` of 3 by 3 holding 1 to 9 by rows, `d_i = a_ii` is
    `1 5 9`; `tensor sum a_ii` is 15; `s = a_ii` is the tensor `1 5 9` and never a sum; after
    `a_ii = z_i` with `z` of three zeros `a` is `0 2 3`, `4 0 6`, `7 8 0`; `a_ii + d_i` is
    `2 10 18`; with `t` of 2 by 2 by 3, `x_ik = t_iik` has the two rows of `t` at `(0, 0)` and
    `(1, 1)`; `a_ii` on a tensor of 2 by 3 does not build, and with sizes not known it stops
    the program with the message of point 15. The same values built the LLVM way at every level.

## Not in scope
- Signed packed types (`I8`, `I16`, `I32`): they keep 64 bits per element.
- Comparisons inside an element-wise expression; reductions other than sum, smallest and largest.
- **Limit of the installed compiler** (FR-COMP-047 point 14 has none): an expression of several
  element types reads at most 20 tensors; the 21st is refused when its type is not the 20th's.
- Statements that give one number, or write by index, do not share a loop with their neighbours.
- A loop that runs several times and also gives one number, writes by index or reads along rows runs
  element by element.
- `tensor bytes` of a tensor of 64-bit elements (`tensor put le64` does it).
- Statements joined across function calls: a loop is statements one after the other in one block.
- ARM64, Windows and macOS: these targets do not have the runtime of the others yet (TASK-0096).

## State of point 16
| Criterion | State |
|---|---|
| AC-25 to AC-29 | Done: `tests/cases/tensors/write_every_element_of_a_tensor_in_place.ridgun`; `tests/cases/perf/element_writes_in_place_cost_no_more_than_new_names.ridgun` (time and memory); for AC-28 `write_every_element_of_another_shape_fails`, `..._of_another_element_type_fails`, `write_every_element_of_a_number_fails`, `tensor_name_with_a_subscript_bound_to_a_plain_value_fails`, `tensor_name_with_a_subscript_bound_with_mut_fails` |
| AC-30 | The cases run built the LLVM way, by the x86-64 encoder and for WebAssembly. The levels 2, 3 and 4 of the LLVM way: `tests/runtime/run-fuse-levels.sh` has to take the first case in |
| AC-31 | Done: `tests/cases/tensors/lent_destination_keeps_its_holders.ridgun`; `tests/cases/perf/sixteen_writes_in_place_against_sixteen_new_names.ridgun` (the two `chacha rounds` of libs, commits `8b674b0` and `819dd23`) |
| AC-32 to AC-37 | Done, the cases in the order of the criteria: `tests/cases/tensors/writes_in_place_repeated_by_a_counter.ridgun`, `tests/cases/tensors/write_and_read_apart_are_two_loops.ridgun`, `tests/cases/tensors/repeated_step_reads_a_tensor_after_a_moving_number.ridgun`, `tests/cases/tensors/a_total_is_a_number_after_its_loop.ridgun`, `tests/cases/tensors/loop_reads_the_tensor_of_a_function_with_no_parameters.ridgun`; for AC-37 `tests/cases/tensors/one_tensor_under_two_names_written_and_read_apart.ridgun` and `tests/cases/tensors/one_loop_of_statements_on_one_tensor_under_two_names.ridgun` |

## History
- 1.0.39: the first way of writing a step that repeats (point 6). 1.0.88: FR-COMP-036 says which
  functions are taken. 1.0.90: a number the loop reads must be plain (a call as a number ran once
  for all the times). 1.0.91: the first way of writing has no rule of its own.
- 1.0.86: the cases of AC-28. 1.0.87: point 16 whole. AC-31, sixteen tensors of one element, ten
  double rounds: 2 120 ns in place on 1.0.86, 364 ns on 1.0.87; with new names 1 150 ns on both.
- Faults closed, each with its case: AC-33 in 1.0.87 (1.0.85 and 1.0.86: wrong elements, no
  message); AC-34 in 1.0.87 (no build, since a step that repeats has a number that moves); AC-35 in
  1.0.88 (`(tensor sum a) + k` alone in a statement gave the total without `k` the LLVM way, and
  stopped with "bad program" the other ways); AC-36 in 1.0.92 (the loop read that tensor as whole
  numbers of 64 bits: no build the LLVM way, wrong elements the others); AC-37 in 1.0.95 (1.0.85 to
  1.0.94: `8 10 20 21` for `8 10 12 14` the LLVM way, another result the others).
- 2026-12-13: restated as behaviour (ADR-0048); versions and faults moved here.
- 1.1.68.138: a left side with two to four subscripts (`m_ij = e`) takes the rule of point 16 as one
  subscript does: before, the old reader bound the base again, so a second name kept the old
  elements (FINDINGS E211; `tests/cases/tensors/a_write_of_every_element_of_a_matrix_is_seen_by_every_holder.ridgun`).
- 2026-12-18: point 2 said the letters are `i j k l`. Any letter is a subscript letter (the
  owner, 2026-12-17), and the compiler reads any.
- 2026-12-18 (the owner's decision): point 16 said that `r_ij = …` with no tensor `r` in scope
  binds a name `r_ij`. The type of the value decides now: a tensor makes the tensor `r`.
- 2026-12-22 (the owner's decision): `e -> a_i` with a tensor `a` in scope does not build (point
  16, AC-38). Before, neither reader wrote the tensor nor refused: each made a new name in
  silence (FINDINGS E214). No case used it.
- 2026-12-25 (the owner's decision): point 17 and AC-39, a letter twice on one tensor is its
  diagonal. Before, no requirement said what it meant, and the installed compiler gave the
  whole tensor for `s = a_ii` with no word and an internal error for the other forms (the
  executor's programs on 1.1.68.180, not run by this session). Not chosen: an error for good
  (the form is the one tensor calculus has for the diagonal, and it fits a letter shared by
  two tensors under `@`); the trace when the letter is not on the left, as tensor calculus
  reads it (the owner: a sum that no word asks for invites faults; the sum is written
  `tensor sum a_ii`). Until it is built the form is refused with a message at the letter.
  The requirements session added, the same day, that a new tensor is not made from its diagonal
  (the last sentence of point 17): the owner's rule says what the letter walks, and nothing
  says what the elements beside it would hold; not chosen, zeros there (a value no word asks
  for).
