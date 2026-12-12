---
id: ADR-0017
title: Processor operations are group code, compiled once for each variant and chosen at start
status: accepted
date: 2026-11-21
supersedes: []
affects:
  - FR-COMP-034
  - FR-COMP-031
  - src/main/ridgun/lib/front/read/parser.ridgun
  - src/main/ridgun/lib/front/check/typecheck.ridgun
  - src/main/ridgun/lib/middle/lower/compiler.ridgun
  - src/main/ridgun/lib/back/gen/llvm.ridgun
  - src/main/runtime/core/fuse.ll
  - src/main/runtime/core/bytes.ll
---
# ADR-0017 — Processor operations are group code, compiled once for each variant and chosen at start

## Context
FR-COMP-034 lets a library give an operation on small tensors a portable definition and variants on processor instructions. Three points were open: the words of the declaration, how a variant reorders the elements of a group, and how the program knows what the processor has. Writing the two cases brought a fourth: a hash of one message calls the operation thousands of times in a chain, and a call that goes through heap tensors each time would cost more than the instruction saves.

## Options considered
1. **The body of an operation is ordinary Ridgun; only the leaf is an instruction.** Simple to add. Each call builds tensors on the heap: about 2500 calls for a 4000-byte hash, slower than today.
2. **The body is group code: values are groups that live in vector registers.** An operation may call other operations, all are put in line, and a chain over the blocks of a message is one loop. More to build in the code generator.
3. **The library writes LLVM IR.** No new language. The library is then not Ridgun and not portable.

## Decision
Option 2.

1. **Declaration.** `arch ::` with the types of a function (`cpu op ::` up to 1.0.51). The first clauses are the portable definition. A variant is a clause with `on <processor> "<features>"` before `=`, and `by <n>` when it takes `n` groups at once.
   ```ridgun
   arch :: aes round Tensor[U8 * 16] Tensor[U8 * 16] => Tensor[U8 * 16]
           aes round s k                             =  (mix columns (shift rows (sub bytes s)))_i xor k_i
           aes round s k on x64             =  cpu aesenc s k
           aes round s k on x64 by 4 =  cpu aesenc s k
   ```
2. **Group code.** In the body of an `arch ::` function every value is a group. The body may use:
   - the element-wise operators of FR-COMP-031 with subscripts (`a_i xor b_i`), numbers, and a table read `t_(g_i)`;
   - `group pick g [3, 0, 1, 2]` and `group pick a b [...]`: a fixed reordering of the elements of one group or of two (the list is written in the source; an index out of range does not build);
   - `group as U8 g`, `group as U32 g`, `group as U64 g`: the same bits read with another width, little-endian;
   - a row of a table parameter as a group (`k_(r,)`);
   - statements that name a value, several results, and calls to other `arch ::` functions;
   - `cpu "<instruction>" args` in a variant only.
   Nothing else: no lists, no text, no call to an ordinary function. This is what lets a body be one piece of register code.
3. **Two lowerings of the same body.**
   - LLVM back end: a function on vector values (`<4 x i32>`, `<16 x i8>`), put in line in its callers. `group pick` is a shuffle, `group as` a bit cast, a table read a gather, `cpu x` a call to the code generator's instruction.
   - The pure encoder and WebAssembly: the portable definition as an ordinary function on tensors, with `group pick` and `group as` as runtime builtins. Correct, not fast.
4. **Three places an operation is used.**
   - In an element-wise expression over a tensor whose last dimension is the group: one fused loop over the groups; with a `by n` variant the loop takes `n` groups a turn and the narrower code does the rest.
   - In a function that repeats itself over the rows of a tensor carrying groups as its state (a hash over the blocks of a message): the repeat form of FR-COMP-031, one loop, the state in registers.
   - On tensor values anywhere else: a wrapper loads the groups, calls, and stores the results.
5. **Profiles, chosen at start.** A profile is one variant for each operation a loop or wrapper uses. The compiler builds the loop for each profile, with the features of its variants, and for the portable definitions. At start the program takes the first profile, in the order the library wrote the variants, whose features the processor has. More than 8 profiles for one loop does not build. `RIDGUN_CPU=2` takes the portable one.
6. **Features of the processor.** The PAL gives the list of feature words of the processor. Linux reads them from `/proc/cpuinfo` (`flags` on x86-64, `Features` on arm64); a table in the PAL maps the code generator's names to those words (`sha` to `sha_ni`, `sha2` to `sha2`). A system whose PAL has no list runs the portable definitions. The three levels of FR-COMP-031 are read from the same list.
7. **The test of FR-COMP-034 point 7** is a check of `stable test`: for each `arch ::` function with a variant in the project it looks for a test function that names the operation, and the suite is run a second time with `RIDGUN_CPU=2`.

## Consequences
- **Requirements to update:** FR-COMP-034 becomes `approved`; its "Open points" section is replaced by a reference to this ADR. FR-COMP-031 gains the group loop and the repeat over rows when they are built.
- **Tests to add:** cases for the declaration and its build errors; for `group pick` and `group as` on both lowerings; the vectors of FIPS 180-4 and FIPS 197 with and without `RIDGUN_CPU=2`; a run on WebAssembly.
- **Code to update, in the order it is built:**
  1. Parser and type checker: `arch ::` (then `cpu op ::`), variants, the group code rules, the errors.
  2. Portable lowering on every back end: the body as an ordinary function, `group pick` and `group as` in the runtime. From here a library can write and test operations, slowly.
  3. LLVM lowering of bodies to vector functions, the wrappers, the profiles and the choice at start; the feature list in the PAL.
  4. Group loops in fused expressions, and `by n` variants.
  5. The repeat over rows with groups as state.
  6. In the libraries: SHA-256 and AES on these operations; then the SHA-256 builtins leave the runtime (AC-5).
- **Cost accepted:** two lowerings of group code to keep equal; a loop is compiled once for each profile, which adds build time for the programs that use these operations.
- **Not decided here:** arm64 variants are written by the libraries and run only when a machine is there to test them; Windows has no feature list until its PAL gives one.

## As built (1.0.47 to 1.0.53)
What differs from the decision above, and what is left:
- **Words.** `group pick two a b [..]` for two groups; `group as u8`, `group as u16`, `group as u32` in lower case, and `group as u64` in a variant only. A group has elements of U8, U16 or U32 and 64 elements at most; a table read is a table of 256 elements or more read with a group of bytes.
- **Many groups (point 4).** There is one form, not two: a function that repeats itself with a count over the rows of a table (`t_(at,)` read, `out_(at,) = g` written) is one loop. An operation is not written inside an element-wise expression over a whole tensor.
- **`by n` variants (points 1, 4, 5), from 1.0.51.** A loop whose state is only numbers that stay or go up by 1 (no group goes round) takes `n` rows a turn while `n` or more are left, then one at a time. `n` is the largest `by` of its operations (2, 4 or 8), or 4 when none says. The operations are written a second time at that width: a `by n` variant runs on the `n` groups at once; a variant for one group runs on each of them; a profile where every operation is portable has no wide turns. A loop with a group as state (a hash) stays one row a turn.
- **Features (point 6).** The map from the code generator's names to the words of `/proc/cpuinfo` is in the compiler (`cpu flag word`), not in the PAL; the runtime looks a word up (`rg_cpu_has`).
- **Processors.** Only `x86-64` variants are used. An `arm64` variant is parsed and left out.
- **Where the code is.** In `compiler.ridgun` ("Processor operations as LLVM vector code"), not in a file of its own: a new compiler module must be in the list of core modules, which the installed compiler does not have yet.
- **`stable test` (point 7).** An operation with a variant that no test file names stops `stable test`; each suite runs a second time with `RIDGUN_CPU=2`.
- **The word of the declaration, from 1.0.52.** `arch ::`, decided by the owner on 2026-11-21: the word before ` :: ` says what is asked of the function (it depends on the architecture), it has an even number of letters so the clauses stay on an even column, and it does not need `fn` or `op` after it.
- **No text in quotes, from 1.0.53.** A variant is `name args on x64 [by n] = body` and an instruction is `cpu aesenc operands`: the architecture is one word (`x64`, `arm64`) and the instruction has the name its maker gives it, not the name of the code generator. So the libraries do not depend on LLVM. The compiler has a table of instructions (`cpu x64 base`, `cpu x64 feat`, `cpu x64 wide feat`, `cpu arm64 base` in `compiler.ridgun`): for each name, the name the code generator has for it at 128, 256 and 512 bits and the feature the processor must have. The features of a variant are those of the instructions its body names, at its width; they are not written. The table holds no algorithm. An instruction that is not in it stops the build, and is added to it: today AES (`aesenc`, `aesenclast`, `aesdec`, `aesdeclast`, `aesimc`), SHA-256 (`sha256rnds2`, `sha256msg1`, `sha256msg2`) and the carry-less product (`pclmulqdq`) for x64, and their arm64 names, declared and not run.
- **Left out:** the portable definition is built for the plain x86-64 instructions only; building it also for AVX2 and AVX-512, as the fused loops are, was proposed and is not done. A variant whose body names no instruction has no features and is taken on every x64 processor.

## As built (1.0.81)
What 1.0.81 adds to the section above. The decision is the same: group code, two lowerings kept equal.
- **Elements of 64 bits.** A group has elements of U8, U16, U32 or U64. `group as u64` is allowed in the portable definition and in ordinary code, not in a variant only. A group of 64-bit elements is a numeric tensor (its data are the words), not a packed one. The runtime cannot tell the two apart, so the code that calls says which: `rg_cpu_open`, `rg_cpu_table`, `rg_cpu_new` and `rg_cpu_rows` take the size of the element, and the ordinary lowering uses builtins 161 (`group as`), 162 and 163 (`group pick`, `group pick two`) for groups the type checker knows to be of 64 bits.
- **Operators.** `mulhi`, `clmul` and `clmulhi` are group code, for every width. `mulhi` is the product in elements of twice the width; `clmul` goes one element at a time through `@__rg_clmul` (the instruction of the processor where it has one).
- **A group written with its numbers.** `group u8/u16/u32/u64 [..]`. In vector code a constant; in ordinary code the tensor of its bytes read with the width of the elements (`group literal tensor`), so it needs no builtin of its own. An operation may have no parameters: `:cpu:` then has two arguments and its portable function is named by a call, not by a name (`cpu portable name`).
- **Rows of a flat tensor.** A table parameter of a loop over rows takes one dimension whose size is a multiple of the row. Vector code: `rg_cpu_rows` gives the number of rows for both shapes. Ordinary code: a row has no size in a tensor of one dimension, so the portable form of a unit says the size of the rows of each table parameter in its row reads and writes (`cpu flat rows`), and builtins 164 and 165 take both shapes.
- **`check`.** `program build errors` gives the errors of `arch ::` and `idem ::` that stop a build; `ridgunc check` asks for them.
- **Still left out:** what the section above leaves out.

## As built (1.0.84)
- **Wide turns with a group that stays and a number of the row.** The rule of the section "As built (1.0.47 to 1.0.53)" was "a loop whose state is only numbers that stay or go up by 1": any group among the parameters kept the loop at one row a turn. A counter mode has a group that never changes (the first bytes of the counter block) and gives the row to its operation (`ctr + at`), so its loop never took a `by n` variant. The libs team found it by writing a wrong instruction in their `by 4` variant: their suite passed. Now:
  - a group parameter that stays is repeated for the rows of the turn (`cpu wide groups`); a group that goes round still keeps the loop at one row a turn (`cpu wide moves fit`);
  - a number of a wide turn is one of three things: one number for every row (`CvInt`); the rows of the turn one after another (`CvStep name g`: it keeps the one read and the one write of g rows); any g numbers (`CvLanes name g`, a vector of g words). `+` and `-` of a step and a number give a step; any other arithmetic gives g numbers; with a group, each row gets its number;
  - a number parameter of an operation written at width g is g numbers. A row of a table read with g numbers is g reads side by side (`cpu row lanes`).
- **Why g numbers and not "a start and a step".** A start and a step cannot go through `and`, `xor` or a product with another such number, which an operation is free to write; a vector of g words goes through every operator, and LLVM folds it back to one number where the rows have the same one.
- **A variant that names no instruction and RIDGUN_CPU=2.** Such a variant needs no feature, so the choice at start asked nothing and took it also under RIDGUN_CPU=2, against FR-COMP-034 point 4. A set with no feature asks `rg_cpu_variants` now, which is 0 under RIDGUN_CPU=2.
- **A test that fails when a variant is not taken.** `tests/runtime/run-arch-wide-turns.sh`: an operation whose portable definition, `by 4` variant and one-row variant give three different results on purpose. It is a step of the gate and of the policy. The cases that compare a variant with the portable definition cannot see a variant that never runs.
- **Still as before:** a wide step that group code cannot write leaves the loop at one row a turn with no message (FINDINGS A5).
