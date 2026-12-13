# Fused element-wise expressions: how they are compiled

Requirement: `FR-COMP-031`. Design task: `TASK-0103`.

## The path of an expression
| Step | Where | What it does |
|---|---|---|
| 1. Recognise | `parser.ridgun`, `make add or hadamard` and `fuse late expr` | An operator with a tensor read on one side becomes `ECall ":fuse:" ((EStr code):leaves)`. Reads with two or more subscript letters are seen while parsing; one-letter reads (`a_i`) after names are resolved, when `a_i` is known not to be a variable. |
| 2. Join statements | `parser.ridgun`, `fuse blocks stmts` | A run of consecutive statements that bind fused expressions of one known element type and the same subscripts becomes one node with several results, bound to a tuple and unpacked. |
| 2b. Repeat | `parser.ridgun`, `fuse repeat case` | A function whose second branch is one loop followed by a call of itself with the results and `k - 1` gets that branch replaced by the loop run `k` times (tokens `f<leaf>` and `n`). The same branch written with writes in place (`fuse repeat writes fit`: one loop whose results are all writes, then the call with every parameter as it is) is that loop with ` n` added and no `f<leaf>`: a result is written where its leaf is read. |
| (2b is not called since 1.0.91: 2c takes its functions.) | | |
| 2c. Repeat, by what the function is | `parser.ridgun`, `fuse rep cases` | Any clause whose last branch is one loop and a call of the function itself, with one stop that compares a number that moves with something fixed: the loop run the number of times (` n`), then the call as written with the values after those times, or the value of the loop when the stop gives back the state (FR-COMP-036, ADR-0021). |
| 3. Type | `typecheck.ridgun`, `fuse check` | Element types agree, numbers have the type of the elements, subscripts fit. The result is a tensor, or a tuple of tensors. |
| 3b. Keep a write and a read apart in two loops | `parser.ridgun`, `fuse run reads apart`, `fuse scalars free` | A statement that writes a tensor in place and one that reads it by index or inside a number never share a loop (ADR-0020). |
| 4. Give operands away | `compiler.ridgun`, `move fuse leaves` and `fuse with moves` | A tensor read for the last time is moved into its slot, not shared. |
| 4b. Lend the destinations | `compiler.ridgun`, `fuse lend leaves` | The leaf of a tensor the loop writes (`d<leaf>`) is the slot of its name with no count taken (`NPeekSlot`); the runner empties it and gives the unit for that result (ADR-0020). |
| 5. Lower | `compiler.ridgun`, `lower expr` of `":fuse:"` | The leaves go to consecutive slots; `NHadamard (1000 + kinds) slot off len` names the program text in the read-only data and carries the element kind of each tensor, known from the facts of the type checker. |
| 6a. Run, LLVM | `llvm.ridgun`, `llvm fuse fn` | One function per program and kinds, three times (plain, AVX2, AVX-512) and a dispatcher. |
| 6b. Run, others | `src/main/runtime/core/fuse.ll`, `rg_fuse` | `__rg_rt_hadamard` with an operator of 1000 or more runs the program element by element. |

## The two texts
The node of the syntax tree keeps the subscripts; the program the runtime reads keeps how each tensor lies in the result.

| In the tree (`ast.ridgun`) | In the program (`fuse.ll`) | Meaning |
|---|---|---|
| `t<subs>` | `e`, `p` or `u` | the next leaf, a tensor: of the shape of the result, of its first dimensions, of its last ones |
| `s` | `s` | the next leaf, a number |
| `c<n>` | `c<n>` | the integer n |
| `x<id>` | `x<id>` | a binary operator (`binop id`) |
| `w<k>`, `l<k>` | the same | set value k from the top of the stack; read value k |
| `o` | `o` | the top of the stack is the next result |
| `b` ... `g` | ... `g` | `t_(index)`: the index tokens, then `g` reads the next leaf (a tensor) at the index on top |
| `r<id>` | `r<id>` | the last token: one number from all the elements (0 sum, 30 smallest, 31 largest) |
| `f<k>` | `f<k>` | after `o`: that result is what leaf k holds the next time round |
| `n` | `n` | the next leaf is a number: the program runs that many times (at least once) |
| `v<c>` | `v<c>` | the next leaf: a number that moves by c each time the program runs |
| `k<d>` | `k<d>` | `e as U8`: the value on top at the width of kind d |
| `y` | `y` | `t_(index) = value`, the last token: the next leaf (a tensor) gets the value under the index, at that index |

The kinds are not in the text: `kinds` is a number with one digit of 3 bits per tensor leaf, the first leaf lowest (1 `N` 64-bit integers, 2 `R` Reals, 3 `B` U8, 4 `H` U16, 5 `W` U32); leaves after the 20th have the kind of the 20th. A value has the kind of the tensor it was read from, a number takes the kind of the value it meets, and an operator gives the kind of its operands. Both runners follow the kinds through the program once, before the loop.

Rule every program keeps: element i of every `e` leaf is read before element i of any result is written. The statements of a run put their `o` tokens at the end. This is what lets a result be one of the tensors the program reads (`rg_fuse_take`); only an `e` leaf of the kind of the result can be taken, never a tensor read by index.

## A program that runs several times
The first time every leaf is read where it is. After it, a leaf that a result feeds is read in that result, and the result is written in place (element i is read before it is written). Only a leaf that a result feeds can take a result. In the LLVM function the elements go in pieces of 256: each piece runs all its times before the next one starts, so sixteen tensors of `U32` stay in the first cache however long the tensors are. The loop over the times is around the loop over the elements, which is the one that is vectorised.

A parameter that the call gives as it is stays a leaf that nothing feeds; a number given with a constant added is a `v<c>` leaf. A tensor read by index inside a joined loop is a leaf of its own, wrapped as `:tbl: t` in the tree so that the same name read element by element is another leaf. An index outside its tensor sets a flag kept in memory across the pieces and the times (`%badp`), read after the loops.

## Writing by index
A program with `y` gives nothing and has no result tensor. Its loop does not carry the mark that says its elements are independent, so the elements run in their order: two elements may name one place, and an element may read what another wrote.

## The types of the values
The type checker follows the element type of each value through the program (`fuse walk`): a tensor read has its element type, a number has none until it meets one, an operator needs two values of one type, `as` changes it, an index is any integer, and the tensor read or written by index gives or takes its own type.

## Operators that are not one instruction everywhere
- `mulhi` (21): in the LLVM function, a product at twice the width; in the runtime, from 32-bit halves (`rg_mulhi`, binop.ll), because wasm32 has no 128-bit product without a library.
- `clmul`, `clmulhi` (22, 23): `rg_clmul_soft` (binop.ll) is the definition, one bit at a time. `__rg_clmul` (abi/helpers.ll) uses PCLMULQDQ at CPU level 3 and up; the LLVM function and the scalar fast path call it.
- A program that reads by index or gives one number, and also reads along rows (`p` or `u`), is not specialised: its function calls the runtime.

## Packed tensors
`Tensor[U16]` and `Tensor[U32]` use the layout of `Tensor[U8]` (`runtime_ext.md`): the first data word is `rank + (lg << 32)`, `lg` the element size as a power of two, so a `Tensor[U8]` is unchanged. Builtin 141 `(lg, fill, d1 .. dk)` makes one; reads and writes are builtins 105 and 106, which take the size from the tensor. The lowering treats the kinds `H` and `W` as `B` everywhere but in a fused program (`packed as b`).

## Bytes, words and tensors side by side
`tensor put le32` and the like (146) and `tensor get ...` (147) take a mode: the size of the word as a power of two, plus 16 for the high byte first. They are loops with a step, one word at a time.

Builtins of the runtime (`bytes.ll`), not fused programs: 142 `tensor bytes`, 143 and 145 `tensor u16 from bytes` and `tensor u32 from bytes` (one copy of the bytes), 144 `tensor interleave` (list, element size). The element size of `tensor interleave` is the kind of the first tensor written in the list; for a list that comes from elsewhere, the kind the type checker found for the result, one per function.

## The LLVM function
- Elements are loaded and stored with the machine type of the kind (`i8`, `i16`, `i32`, `i64`, `double`); rotations are `llvm.fshl` and `llvm.fshr`.
- Loads and stores carry `!llvm.access.group` and the loop `llvm.loop.parallel_accesses`: elements at different indices never depend on each other, so the vectoriser needs no overlap checks, however many tensors a program reads and writes.
- The three versions differ only in `"target-features"`. `rg_cpu_level` (fuse.ll) reads the flags the system lists in `/proc/cpuinfo` once; `RIDGUN_CPU` lowers the level.
- An index is checked without leaving the loop: an index outside reads element 0 and sets a flag; after the loop the flag stops the program.
- A reduction is a value carried by the loop; integers are joined at 64 bits. A sum of `Real`s keeps the order of the elements, so it is not vectorised.
- `RIDGUN_KEEP_IR=<file>` keeps the IR of a build, to read what a program got.

## Measured on 2026-11-19 (AMD Ryzen 7 8845HS, one core)
| Case | Time |
|---|---|
| One fused call, one result, one element (the fixed cost) | 24 ns |
| ChaCha20 quarter round, 64 blocks at once, eight statements written apart (eight calls) | 360 ns |
| The same eight statements in one block (one loop, results in place) | 97 ns |
| The same with the runtime routine (pure x86-64 encoder) | about 5 000 ns |
| ChaCha20, 20 rounds, 64 blocks at once (the key stream of 4096 bytes), 16 tensors of `U32`, each double round one block of 64 statements; checked against RFC 8439 2.3.2 | 1.0.38: 8.8 µs; 1.0.39: 4.4 µs |
| of which: making the 16 tensors and the counters | 2.1 µs; 1.5 µs (element writes of `U32` in line) |
| of which: the ten double rounds | 5.4 µs as ten calls; 1.75 µs as one loop run ten times |
| of which: adding the first state (16 statements, one loop) | 1.1 µs |
| The same at CPU level 2 (plain x86-64), 1.0.39 | 6.4 µs |
| A whole page of 4096 bytes encrypted, 1.0.40: the key stream, `tensor interleave` of the 16 tensors, `tensor bytes`, `xor` with the message | 5.6 µs (7.5 µs at level 2) |
| The same with the runtime routine (pure x86-64 encoder) | about 600 µs |

In 1.0.38 the time was in the fixed cost of ten fused calls with 16 results each (a tuple of 16, its unpacking, a call of 17 arguments). Running the step ten times inside one call removed it.

## Not done
- A small tensor of fixed shape as a register value across calls (design point D3 of `TASK-0103`).
- The fixed cost of a run with several results (about 500 ns for 16 tensors in and 16 out): the leaves are opened one call each, the results come back in a tuple that is unpacked, and a function of more than 8 arguments takes the slow call path. A step that repeats avoids it (above); a step done once still pays it.
- Tests of the AVX-512 version need a machine that has it; `tests/runtime/run-fuse-levels.sh` runs the levels the machine has.
