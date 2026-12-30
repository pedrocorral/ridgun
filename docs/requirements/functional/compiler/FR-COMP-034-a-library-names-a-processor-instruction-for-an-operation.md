---
id: FR-COMP-034
title: A library names a processor instruction for an operation on tensors
status: approved
priority: should
created: 2026-11-21
updated: 2026-12-30
depends_on:
  - FR-COMP-031
related:
  - FR-COMP-033
  - ADR-0017
verified_by: [TS-COMP-034]
---
# FR-COMP-034 — A library names a processor instruction for an operation on tensors

## Statement
The declaration is `arch ::` (a function with variants for a processor architecture). Nothing is
written in quotes: `on x64`, `cpu aesenc`. The older form `cpu op ::` does not build.
1. **A processor operation.** A library declares an operation on small tensors of a fixed shape
   (a *group*: `Tensor[U32 * 4]`, `Tensor[U8 * 16]`, `Tensor[U64 * 2]`) with:
   - a **portable definition**, written in Ridgun, that every target runs;
   - zero or more **variants**, each for one architecture (`on x64`, `on arm64`), written with the
     instructions of that processor. The features a variant needs are not written: they are those
     of its instructions.
2. **The compiler knows no algorithm.** A variant names an instruction by the name its maker gives
   it (`cpu aesenc`). The compiler knows which instructions there are, and the feature of the
   processor each one needs. It checks the shapes of the operands and passes the call on. It knows
   that an instruction exists, not what it is for: nothing of SHA-256 or AES is in the compiler or
   the runtime.
3. **A variant is a short piece of code, not one instruction.** The processors do not split the
   work the same way (see the two cases). So a variant may call several instructions, reorder the
   elements of a group and use the element-wise operators.
4. **Chosen when the program starts.** For each operation the program takes the first variant
   whose features the processor has. It takes the portable definition when there is none.
   `RIDGUN_CPU=2` makes every operation take the portable definition.
5. **Over many groups.** In an element-wise expression, an operation applies to each group of a
   tensor whose last dimension is the group (`Tensor[U8 * n * 16]`: each of the `n` blocks). It is
   part of the fused loop of FR-COMP-031, with the other operators.
6. **Wider variants.** A variant may take several groups at once (four AES blocks in one 512-bit
   instruction). The loop uses it for the groups it has and the narrower one for the rest.
   - A loop takes several rows a turn when no group goes round in it and each of its numbers stays
     or goes up by one.
   - A group that stays (the first bytes of a counter block) is allowed. So is a number that goes
     up with the row and is given to an operation (`ctr + at`). A counter mode takes the `by n`
     variant.
7. **Same result everywhere.** A variant and the portable definition give the same bits for every
   input. The suite of the library runs each operation twice, with and without `RIDGUN_CPU=2`. An
   operation with a variant and no test that compares the two does not pass `stable test`.
8. **Other targets.** WebAssembly, and any processor with no variant, run the portable definition.
   A program builds for every target.
9. **Errors at build time.** Each of these does not build, and the message names the operation and
   the variant: an instruction the compiler does not have, operands of another shape, a variant
   without a portable definition. `ridgunc check` stops on the same errors with the same messages:
   it does not pass a program the build refuses.
10. **The elements of a group.** A group has elements of 8, 16, 32 or 64 bits (`U8`, `U16`, `U32`,
    `U64`), as many as the program gives. How many are held in registers is the compiler's,
    one number for every target, computed from the table of targets, so that a group is held the
    same on all of them; a larger group is held as a tensor, as a group of 64-bit elements
    is a tensor of `Int` whose elements are the 64-bit words. The portable definition and the
    variants take the same groups.
11. **Group code.** The body of an operation is made of:
    - the element-wise operators `+ - * mulhi clmul clmulhi and or xor shl shr rotl rotr`, for
      every width of element;
    - `group pick`, `group pick two`, and `group as u8/u16/u32/u64` (the same bytes read with
      another width);
    - a row of a table parameter, a group written with its numbers, a call of another operation;
    - in a variant, `cpu <instruction>`.

    `group pick` and `group as` are functions of the language too: outside an operation they give
    the same groups.
12. **A group written with its numbers.** `group u8 [..]`, `group u16 [..]`, `group u32 [..]`,
    `group u64 [..]`: one element or more, each a number written in the source or any other value
    of a number type. A number wider than the element is cut to it, when the program is built or
    when it runs. In an operation it is a constant, with no tensor behind it (the start state of a
    hash). In ordinary code it is a tensor with those elements. An operation may have no
    parameters.
13. **Over the rows of a table.** A function that repeats an operation over the rows of a table
    (`out_(at,) = op msg_(at,) ...`, calling itself with `at + 1`) is one loop.
    - Its table parameters take a tensor of two dimensions whose rows have the declared size, or a
      tensor of one dimension whose size is a multiple of that size. The bytes are in the same
      order, so a text turned into a tensor is read by rows as it is, with no copy.
    - A tensor that is not whole rows stops the program with a message.
    - Point 8 holds here too: the portable form takes the same tables.

### The form in a library (ADR-0017)
```ridgun
arch :: aes round Tensor[U8 * 16] Tensor[U8 * 16] => Tensor[U8 * 16]
        aes round state key =  (mix columns (shift rows (sub bytes state)))_i xor key_i
        aes round state key on x64 =  cpu aesenc state key
        aes round state key on arm64  =  (cpu aesmc (cpu aese state (state_i xor state_i)))_i xor key_i
```

## The two cases this is designed against
1. **SHA-256, four rounds.** The operation takes the state (two groups of four 32-bit words) and
   four message words already added to their constants. It gives the new state.
   - x86-64 with `sha`: two calls of `sha256rnds2` (two rounds each), with the halves of the group
     swapped between them. The message schedule is two more operations, on `sha256msg1` and
     `sha256msg2`.
   - arm64 with `sha2`: `sha256h` and `sha256h2` (four rounds each half of the state). The
     schedule is `sha256su0` and `sha256su1`.
   - The two processors keep the eight words of the state in a different order. That is why the
     operation is "four rounds" and each variant is code (point 3).
   - A single message is a chain: each block needs the one before. The operation makes each block
     fast. Several messages at once are a tensor of states (point 5).
2. **AES, one round.** The operation takes a block and a round key.
   - x86-64 with `aes`: `aesenc` does the whole round and adds the key at the end.
   - arm64 with `aes`: `aese` adds a key first and `aesmc` mixes the columns, so the variant adds
     a zero key and then the round key.
   - x86-64 with `vaes` and `avx512f`: one instruction does four blocks (point 6).
   - Counter mode is a tensor of blocks, so the fused loop does all the blocks of a page in one
     pass (point 5).

## Rationale
- The libraries are written in Ridgun and the compiler has no code for one cipher or one hash
  (decision of the owner, 2026-11-21). Fused tensor loops (FR-COMP-031) gave ChaCha20 the speed of
  hand-written code with no such code.
- Some algorithms were given their own instructions by the processor makers. No general
  optimisation produces them: the compiler would have to recognise the algorithm. OpenSSL reaches
  them with assembly written by hand for each processor and a choice at start.
- This requirement is the same thing inside the language: the library says which instruction does
  a step, and gives the step in Ridgun for the processors that lack it.
- A precedent is in the compiler: `clmul` runs on the carry-less multiply instruction when the
  processor has it and on portable code otherwise. It was written by hand in the runtime for that
  one operator.

## Facts checked (2026-11-21, this machine, LLVM 19)
- LLVM assembles `sha256rnds2`, `sha256msg1`, `sha256msg2`, `aesenc`, `aesenclast` and the 512-bit
  `aesenc` for x86-64, and `sha256h`, `aese`, `aesmc` for arm64, from calls with operands of
  4 × 32 bits, 2 × 64 bits and 16 × 8 bits.
- The processor here has `sha_ni`, `aes`, `vaes`, `pclmulqdq`, `avx2` and `avx512f`.
- SHA-256 of the runtime (portable code): 12 µs for 4000 bytes.
- Not checked: the speed of OpenSSL on this machine; arm64 at run time (no such machine here).

## Acceptance Criteria
1. **AC-1 (SHA-256 in a library)**: a SHA-256 written in a library with the operations of case 1
   gives the digests of FIPS 180-4 for `""`, `"abc"` and the 896-bit message, with and without
   `RIDGUN_CPU=2`.
2. **AC-2 (speed of SHA-256)**: on a processor with the instructions, that SHA-256 hashes 4000
   bytes in at most twice the time of OpenSSL's on the same machine.
3. **AC-3 (AES in a library)**: AES-128 and AES-256 written with the operation of case 2 give the
   vectors of FIPS 197 Appendix C, with and without `RIDGUN_CPU=2`.
4. **AC-4 (many blocks)**: AES-256 in counter mode over a page of 4096 bytes is one fused loop,
   and takes at most twice the time of OpenSSL's on the same machine.
5. **AC-5 (no algorithm in the compiler)**: the strings `sha256` and `aes` appear in the compiler
   and the runtime only where a program may name an instruction. The SHA-256 that the compiler
   gave every program as builtin functions moves to the library with the same results.
6. **AC-6 (portable everywhere)**: the programs of AC-1 and AC-3 build for WebAssembly and give
   the same output.
7. **AC-7 (same bits)**: for each operation, a test with 1000 random inputs compares the variant
   and the portable definition. `stable test` fails for an operation with a variant and no such
   test.
8. **AC-8 (errors)**: an unknown instruction name, an operand of another shape, and a variant
   without a portable definition each stop the build with a message that names the operation.
   `ridgunc check` stops on each with the same message.
9. **AC-9 (64-bit groups)**: an operation on `Tensor[U64 * n]` gives, for each operator of point
   11, what the operator gives on single numbers, as vector code and on WebAssembly.
10. **AC-10 (a group written with its numbers)**: an operation without parameters gives the start
    state of SHA-256 from two such groups. The same expression in ordinary code gives a tensor
    with the same elements. A name in the list builds: its value is cut to the element when the
    program runs.
11. **AC-11 (rows of a flat tensor)**: a loop over rows reads and writes a tensor of one dimension
    with the same result as a table of two, in no more time, on every target. A tensor that is
    not whole rows stops the program.
12. **AC-12 (a wide turn runs its variant)**: in a loop over ten rows with a group that stays and
    a number that goes up with the row, rows 0 to 7 run the `by 4` variant and rows 8 and 9 the
    variant of one row, each with the elements and the number of its own row. A loop whose group
    goes round runs one row at a time. With `RIDGUN_CPU=2` every row is the portable definition,
    also when a variant names no instruction. AES-128 in counter mode written that way gives the
    blocks of OpenSSL.

## Not in scope
- Instructions that need the operating system or a privilege.
- Choosing a variant by measuring at run time.
- Constant-time behaviour of the portable definition: it is the library's duty (an AES S-box read
  from a table is not constant-time).
- arm64 variants are written and built, and run only when a machine is there to test them.

## Design
ADR-0017: the words of the declaration, group code, the two lowerings, profiles chosen at start,
and the order in which it is built. Its last sections say what was built and what differs.

## State (ridgunc 1.0.84 for AC-12; 1.0.81 for AC-8 to AC-11; 1.0.56 for the others)
Each row is the state at the version the heading gives for it. The lines of the table are long.

| Criterion | State |
|---|---|
| AC-1 SHA-256 in a library | The compiler side is done: `tests/cases/tensors/arch_sha256_matches_fips_180_4.ridgun` gives the three digests on both paths. The library is the libs team's work |
| AC-2 speed of SHA-256 | 2.09 us for 4032 bytes; OpenSSL 3.5 on the same machine 1.84 us for 4096 |
| AC-3 AES in a library | AES-128 only, in `arch_aes_block_matches_fips_197.ridgun`. AES-256 and the library: libs |
| AC-4 many blocks | One loop, four rows a turn (`arch_loop_over_the_rows_of_a_table.ridgun`): AES-128 of 4096 bytes in 0.36 us with the 512-bit variant (`by 4`) and 0.41 us with the 128-bit one; OpenSSL ECB 0.28 us. AES-256 and counter mode: libs |
| AC-5 no algorithm in the compiler | Done in 1.0.56: builtins 20, 21, 36, 89, 117 and 118 are gone from the compiler and the IR runtime; the crypto library has `sha256 str`, `raw`, `bytes`, `file` and `digest`. `stable` stamps the sources with SipHash-1-3. Left: the bytes of the old x86-64 blob (pure encoder only) still hold its SHA-256 until TASK-0096 deletes the blob; no program can reach them. The Mach-O writer holds one digest as a constant |
| AC-6 portable everywhere | The AES case builds and runs on WebAssembly |
| AC-7 same bits | `stable test` runs every suite twice and asks for a test that names each operation with a variant. The 1000 random inputs are for the library's tests |
| AC-8 errors | An instruction in the portable definition, no portable definition, a malformed variant, and anything that is not group code stop the build. `check` and `build` agree since 1.0.81 (`tests/runtime/run-cli.sh`) |
| AC-9 64-bit groups | Done in 1.0.81: `tests/cases/tensors/arch_groups_of_64_bit_elements.ridgun`, with LLVM, pure x86-64 and WebAssembly. Poly1305 and GHASH on them are the libs team's work and are not measured here |
| AC-10 a group written with its numbers | Done in 1.0.81: `group_written_with_its_numbers.ridgun`, `group_written_with_a_name_in_it_fails.ridgun` |
| AC-11 rows of a flat tensor | Done in 1.0.81: `arch_loop_over_a_flat_tensor_by_rows.ridgun` (the same bytes, the time bound, the memory bound), `arch_loop_over_a_flat_tensor_that_is_not_whole_rows_fails.ridgun`; the three targets |
| AC-12 a wide turn runs its variant | Done in 1.0.84. Which definition ran: `tests/runtime/run-arch-wide-turns.sh` (LLVM only: the variants are vector code; it fails with 1.0.83). The values: `tests/cases/tensors/arch_counter_loop_with_a_group_that_stays.ridgun` (the blocks of `openssl enc -aes-128-ecb`), with LLVM, pure x86-64 and WebAssembly |

## Facts checked (2026-11-25, this machine, ridgunc 1.0.81)
- **A time withdrawn the same day.** This section gave two times for a loop of AES-128 in counter
  mode over 4 096 bytes: 665 ns with the `by 4` variant, 698 ns with the one-block variant only.
  The two programs ran the same code: in that loop the `by 4` variant did not run.
  - The libs team showed it by writing a wrong instruction in the `by 4` variant: their suite
    passed all the same. The same check here gave the same answer.
  - The loop has a group parameter (`iv`). In 1.0.81 a loop took several rows a turn only when
    none of its parameters was a group (ADR-0017).
  - In the loop with no group parameter (`arch_loop_over_the_rows_of_a_table.ridgun`) the wrong
    instruction changes the result: there the variant runs.
- What it teaches: a time that does not move is not proof that a variant runs. A test must fail
  when the variant is not taken.
- Not checked: the time of Poly1305, GHASH and SHA-256 of the libs with points 10 to 13.

## Deviations of the installed compiler
Checked on 1.1.68, 2026-12-13, on x86-64. The Statement is the rule; these are the places where
the compiler does not follow it yet.
- Point 5: the form that applies an operation to each group of `Tensor[U8 * n * 16]` is the map
  of FR-COMP-010 point 3, `m_(, arg) map f`: it goes along the groups and `f` takes one (the
  requirements session, 2026-12-25; it is the form the owner decided on 2026-12-18 for a function
  that takes a row; FINDINGS E836). Not checked yet: that it is one loop, with the turns of
  several groups of point 6, as the loop over the rows of a table is (point 13; ADR-0017, "As
  built").
  - An operation called on an operand written with letters (`flip m_ij k`) is a type error. No
    rule of the language gives that form a meaning, and the owner has decided none: it is not
    built.
  - `flip m k`, the whole tensor given where a group is asked, builds and stops when it runs. It
    must not build (point 9: an operand of another shape).
- Points 2 and 9, AC-8: an instruction given operands of another shape
  (`cpu aesenc a b` with `Tensor[U32 * 4]`) passes `ridgunc check`. The LLVM way then stops with
  an error of the LLVM tools that names no operation. The pure x86-64 encoder builds it.
- Point 4: a program built by the pure x86-64 encoder (`--target x86_64-elf`) runs the portable
  definition, also on a processor that has the features of a variant. Point 7 makes the result
  the same; the speed is that of the portable definition.
- "The form in a library": the example does not build as written. A subscript on a call in
  parentheses, `(f x)_i`, does not build. The cases write the same operation as
  `group as u8 (cpu aesenc (group as u64 s) (group as u64 k))`.
- An operation with six results stops the program with a crash (signal 11) when it is called,
  built the LLVM way. Five results work.

## History
- 1.0.47 to 1.0.51: the declaration was `cpu op ::`.
- 1.0.52 (2026-11-21): the declaration is `arch ::`. The word before ` :: ` says what is asked of
  the function.
- 1.0.53: nothing is written in quotes (`on x64`, `cpu aesenc`). A library names an instruction as
  its maker does, so it does not depend on the names of another tool.
- 1.0.56: the SHA-256 builtins left the compiler and the runtime (AC-5). AC-5 named them by their
  numbers: 20, 21, 36, 89, 117 and 118.
- 1.0.81: points 10 to 13 and AC-8 to AC-11.
- 1.0.84: point 6 allows a group that stays and a number that goes up with the row, and AC-12
  checks it. Up to 1.0.83 any group parameter kept the loop at one row a turn, so a counter mode
  never took its `by n` variant.
- 2026-12-13: restated as behaviour (ADR-0048). Point 2 no longer speaks of a table of the
  compiler and of the names the code generator has. The rule of 1.0.81 in the second "Facts
  checked" section is said without the name of the function that held it.
- 2026-12-30, points 10 and 12, AC-10: no number of elements of a group, and no element that is a
  value and not a number written in the source, stops the build. The 64 elements at most and the
  name in the list that stopped the build were limits of the compiler written as rules
  (FR-COMP-047 point 9). The owner: "Pues que lo escriba y BIEN escrito".
- 2026-12-30, point 10: how many elements are held in registers is one number for every target,
  from the table of targets (06), so that a group is held the same on all of them. The point said
  "computed from the target", which reads as one number for each. Not chosen: a number for each
  target (two forms of one group; on a narrow target a group past its own number would go to a
  tensor in memory where several registers, or their place on the stack, cost less).
