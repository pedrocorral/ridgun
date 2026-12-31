# target.ridgun: function reference

The one description of each target (ADR-0032 rule 4): its name, its LLVM triple and data layout, the generators that can build for it in the order they are tried (`ByLlvm`, `ByEncoder`, `ByWasm`), and what it lacks, with why (`Lack`, ASSUMPTIONS A148). The rows: `x86_64-linux` (LLVM, else the encoder), `x86_64-elf` and `x86_64-linux-pure` (the encoder), `wasm32` (the module writer, without sockets).

## `lib/common/target.ridgun` (230 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `Generator` | 23 | What makes the code of a target: LLVM (its tools found on PATH), the encoder of the compiler for a processor, which needs no tool (FR-COMP-043), or the WebAssembly writer of the compiler, which needs none either (FR-COMP-026). |
| type `FeatureMask` | 30 | Bits of one of the words of features the runtime finds (`rg_cpu_word`, found once at start): the mask holds when every one of its bits is set in that word. Word 0 is the same on every processor: bit 0, the variants of `arch` functions may run (not under `RIDGUN_CPU=2`, FR-COMP-034 point 4); bit k, the code of level k may run (FR-COMP-031 point 8: the levels of x86-64, 2 to 4, at most the one `RIDGUN_CPU` keeps it at). The other words are those of the processor (`need feature`). |
| type `CpuVersion` | 35 | A version of the code of a function for the processors that have some instructions more: its level, what it needs of the processor, and the features LLVM is told they have (FR-COMP-031 point 8). The runtime runs the highest version the processor has. |
| `RefReach` | 48 | A row: its name, the LLVM triple and data layout of its processor, its generators in the order a build tries them (the first whose tools are there makes the code), the versions LLVM writes of a function that goes over the elements of tensors (none: one version), and the processor whose variants of `arch` functions it runs (none: every operation runs its portable definition, FR-COMP-034 point 8), and the widest vector every level of its processor passes the same way in one register (128 bits: the SSE registers of x86-64 v1 and the vectors of WebAssembly), which the lanes of a group cross a call in (A189), and the rows it keeps in flight, which bound the width of a turn of a round over rows where no variant says `by` (16 R18, `turn width`; a target that runs no variant: one), and whether a program of it has threads. How the code of a program names a function or a datum (07, *A reference further than its field*): by how far it is, in a field of the instruction, or by its whole address in a register. Every build begins near. |
| type `RTarget` | 50 | A row: its name, the LLVM triple and data layout of its processor, its generators in the order a build tries them, what its system lacks, the versions LLVM writes of a function that goes over the elements of tensors, and the processor whose variants of `arch` functions it runs (none: every operation runs its portable definition), and the widest vector every level of its processor passes the same way in one register (`tg_part_bits`, 128 bits), which the lanes of a group cross a call in (A189; llvm.md says why), and the rows it keeps in flight (`tg_turn_rows`, 16 R18: the width of a turn with no `by`; 1 for the encoder and WebAssembly, which write no turns). |
| type `LanesHeld` | 68 | How a generator holds the lanes of a group (ASSUMPTIONS A186): LLVM as one value of a vector type, its instructions on all the lanes at once; the encoder and the WebAssembly writer as one word for each lane, each operation on lanes written lane by lane (back/lir/expansion). |
| `lanes held` | 70 | — |
| `CodeReader` | 77 | Who reads the code of a generator before the machine runs it: a tool that works out what its words are worth, or nobody. `opt` does it for LLVM; a module of WebAssembly is compiled by the engine that runs it. The code of an encoder runs as it is written. |
| `code reader` | 79 | — |
| `RegKind` | 86 | What a register holds: a whole word, or the bits of a Real, which its operations read there. |
| `RegFile` | 94 | The registers of a kind a generator offers for the slots of a function (07, the home of a slot), by their numbers in its encoder: those a call may change, in the order they are taken, those a call keeps, which a function that uses one saves as it starts and gives back as it ends, those the generator keeps for itself, which hold a value inside one statement only, and those a call may change that a call which stands aside leaves as they were (`KeepConv`, back/gen/symbols). A value alive across a call that changes its register is saved before that call and put back after it (back/lir/homes, `calls saved`), so where the call stands aside the straight code pays nothing. |
| `registers offered` | 98 | An encoder offers those of its processor. A generator whose slots are values of its tools (LLVM), or locals (WebAssembly), offers none. |
| `encoder registers` | 111 | Of x86-64: rdi, rsi, r8 to r11, and rbx, r12 to r15, which both rules of a call keep; rax, rcx and rdx are its own (a shift takes its count in rcx, a division its dividend in rdx and rax); xmm2 to xmm15, none kept by a call. A call that stands aside leaves every register of words but r11, rax and those its operands go in, which the encoder puts back after it, and may change every register of Reals. Of ARM64: x0 to x7, x9 to x15, and x19 to x28, which a call keeps; x8, x16 and x17 are its own, x18 the system's, x29 the frame's, x30 the address a call returns to. A call that stands aside leaves x9 to x15, and the encoder saves the others of those a slot lies in beside it. Of Reals, d2 to d7 and d16 to d31; d8 to d15, whose low half a call keeps, are not used. |
| `writes widths` | 126 | Whether a generator writes the operations of the table of scalar operations on whole numbers of a width with instructions of its own: LLVM does, on the types of the machine; for the others back/lir/expansion writes them as operations on words first. |
| `x86 versions` | 134 | The x86-64 versions, numbered as the levels of x86-64 (`RIDGUN_CPU` names them so): plain (2), AVX2 (3), AVX-512 (4), with BMI2, FMA and PCLMULQDQ, which every processor of the last two has. The levels of x86-64: 2 (SSE: 16 registers of 16 bytes), 3 (AVX2: 16 of 32), 4 (AVX-512: 32 of 64). |
| `level mask` | 141 | The bit of word 0 that says the code of level k may run. |
| `variants mask` | 145 | The bit of word 0 that says the variants of `arch` functions may run. |
| `instruction needs` | 152 | What instructions need of the processor (FR-COMP-034 point 4): that variants may run, and the feature of each with the level that holds it (ASSUMPTIONS A185), the bits of one word joined. The needs of a variant: the middle reads its instructions in M to choose a version of a round, the writer of LLVM in L to choose at start. |
| `feature masks` | 157 | The masks a feature needs: its bit, and the bit of word 0 of the level that holds it (ASSUMPTIONS A185). |
| `level masks` | 160 | The bit of word 0 of the level that holds a feature, when one does. |
| `masks joined` | 164 | Masks of one word joined into one, in the order of the words. |
| `bits joined` | 170 | — |
| `needs within` | 175 | Whether a set of features holds every need: the bits of each in the mask of its word (16 R18). |
| `mask held` | 178 | — |
| `level within` | 183 | The widest level a set of features holds (16 R18: the loops of a version are written for it): the versions are in order, the widest last. |
| `linux x86 layout` | 188 | The LLVM data layout text of Linux x86-64. |
| `linux x86` | 192 | Linux on x86-64: by LLVM, and by the encoder where a tool of LLVM is not there. |
| `x86 near bytes` | 199 | How far from an instruction a near reference reaches, in bytes, either way: 32 bits on x86-64; a call of ARM64, 26 bits that count words. A module of WebAssembly names what it holds by number, and has no such bound. |
| `arm near bytes` | 202 | — |
| `rows in flight` | 210 | The rows a processor keeps in flight (16 R18), measured on x86-64: rows that do not depend on one another fill the processor when as many are under way as the cycles an instruction of groups takes (4 at most) times how many it runs at once (2). AES-256 in counter mode, rows in flight 1, 2, 4 and 8, three runs each: 4 096 bytes 2 039-2 124, 1 747-1 906, 1 381-1 395 and 1 271-1 306 ns (OpenSSL 383); 65 536 bytes 33 282-34 088, 28 548-29 093, 21 700-22 326 and 20 184-21 107 ns (OpenSSL 5 911). |
| `x86 code cache` | 215 | The bytes of instructions a processor keeps at hand (16 R27, rule 2). The processors of x86-64 this row is for keep 32 KB for each core. A processor that is not known, as the one that runs a module of WebAssembly and those of ARM64, is taken to keep half of the least known. |
| `unknown code cache` | 218 | — |
| `x86 statement bytes` | 223 | The bytes of instructions of one statement of M, a datum of the row of a target (16 R27, rule 2), which rests on the generator that writes its code: measured over the compiler itself on 2026-12-30, 654 264 statements after stage 8, each figure rounded up. LLVM on x86-64: 8 487 552 bytes. |
| `arm statement bytes` | 228 | On ARM64, whose programs no build makes yet, nothing is measured: a statement is taken to be as large as the largest measured, so no more copies are written than its code has room for (ASSUMPTIONS A246). |
| `encoder statement bytes` | 232 | The encoder, which writes a word of the frame for more of the names of a function: 12 723 924 bytes on x86-64. |
| `wasm statement bytes` | 236 | The WebAssembly writer: 10 060 720 bytes. |
| `takes tools` | 241 | Whether a row asks for the tools of LLVM: they are the first of its generators. |
| `row of build` | 249 | The row a build is made for, from the row of its target and the tools that row asks for and the machine does not have: the row itself when none is absent; else that of its encoder alone, none when it has no encoder. Stages 8 and 9 and the generators read this row, so a program is written for what makes its code (FR-COMP-043 AC-3). |
| `encoder there` | 257 | The processor of the first encoder among the generators of a row. |
| `encoder alone` | 265 | A row whose code the encoder of the compiler makes, which writes one version of a function and no variant of an operation, and so takes one row a turn. |
| `linux x86 encoder` | 270 | Linux on x86-64 by the encoder alone (`--target x86_64-elf`, FR-COMP-043 AC-4). |
| `linux arm64` | 275 | Linux on ARM64, as Linux on x86-64: by LLVM, and by the encoder where a tool of LLVM is not there. Its loops over elements have one version: every ARM64 has registers of 128 bits. |
| `linux arm64 encoder` | 282 | Linux on ARM64 by the encoder alone, as the row of x86-64 (FR-COMP-043 AC-4). |
| `wasi wasm` | 287 | WebAssembly with WASI preview 1 (FR-COMP-026): WASI has no sockets, so `net …` is refused (point 7, AC5); what else it lacks stops the program when it is called, in the runtime. |
| type `TargetName` | 297 | A target as the command line names it: the name it is shown by, its other names, and its row, or none for a target not completed yet. One table for the rows and the refusals. |
| `names table` | 299 | The table of the names of targets. |
| `widest register` | 312 | The bytes of the widest register of any target built: those of the levels of each, and what each passes in one register. |
| `group most` | 320 | The lanes held in registers at most: those of the widest register of any target, each of the narrowest element of a group (01 A5). It is a bound of how a group is held and no rule of the language: a group of more lanes is held as a tensor, and an operation on it goes over its elements (06, *No size of a group and no element of it is refused*). |
| `level room` | 326 | The bytes of groups the registers of a level hold together. |
| `groups room` | 331 | The bytes of groups code for a set of features may hold in registers at once: those of the widest level of the set; of a target that has no levels, the most a level of any target holds. |
| `most room` | 336 | — |
| `named by` | 342 | The targets a name stands for: one, or none. |
| `answers to` | 345 | — |
| `name row` | 348 | — |
| `shown name` | 351 | — |
| `row named` | 355 | The row a name stands for, read from the one table of names. |
| `name system` | 360 | — |
| `system named` | 364 | The system a program built for a name runs on. |
| `machine names` | 370 | The names a program is built for once for each system and processor. |
| `refusal` | 374 | What the build says of a name no row stands for: a target not completed yet, or no target; the targets built listed from the table. |
| `built names` | 380 | The names of the targets built, as a refusal lists them, read from the table. |
| `code line bits` | 387 | Every function starts at a line of 64 bytes (2 to the 6): the same code lies the same way in the lines wherever the function is, so two functions of one code cost the same. Read by `llc` (`-align-all-functions`) and by the x86 encoder (E410). |
| type `LoadPart` | 394 | The parts an executable is loaded in, each on pages of its own (FR-COMP-049). The writer of the compiler and the script given to the linker of the system both cut an executable by these rows. |
| `load parts` | 397 | The parts in the order of their addresses. |
| `part rights` | 402 | What the pages of a part allow, as the format of the file writes it (1 run, 2 write, 4 read): no part may be both written and run. |
| `stack rights` | 409 | The rights of the stack: read and written, never run. |
| `progbits type` | 414 | The types of the sections of a file (the ELF specification): bytes, names with their places, texts, places where an address goes, zeros the file does not hold. |
| `symtab type` | 417 | The type of the table of symbols, 2. |
| `strtab type` | 420 | — |
| `rela type` | 423 | The type of a table of relocations with addends, 4. |
| `nobits type` | 426 | The type of a section of zeros, 8. |
| `write flag` | 430 | What a section says of itself: it is written, it is in memory when the program runs, it is run. |
| `alloc flag` | 433 | The flag of a section loaded with the program, 2. |
| `exec flag` | 436 | The flag of a section of code, 4. |
| `page bytes` | 442 | How far apart the parts of an executable stand, so that no page of the system holds two of them, which rights are given to whole: the largest page a system of the processor has. That is 4096 bytes on x86-64; on ARM64 the system is built for pages of 4, 16 or 64 KiB, and loads no file whose parts stand closer than its own. |
| `condition said` | 449 | The number of a condition that holds when a comparison is what `truth` says: a condition and its opposite differ in the low bit, on x86-64 and on ARM64. |

When you change a function, change its row.

## The rows of scalar operations and the versions of a target (FR-COMP-031 points 8 and 9)

**Why.** Whether a generator has instructions for the operations on whole numbers of a width is data of the target (`writes widths`): LLVM has, and for the encoder and the wasm writer they take the one shared expansion into word operations (`back/lir/expansion`). The operations on Reals are written by every generator, so nothing is asked of a target about them (`RealRow`, back/lir/lir). Until 1.1.68.174 a list of the rows of each generator was asked for every one: it had two answers for whole numbers, all or none, and one for Reals. The versions of the code of the loops (`tg_versions`) are data too: on x86-64 the plain version (level 2), AVX2 (3) and AVX-512 (4), each with the features LLVM is given; `RIDGUN_CPU=2` or `=3` keeps the run on a lower version. Not chosen: a test of the generator in each back end (one fact in three places), a flag of the build (one program for every processor, chosen at run time once).

**Why one word of features for the versions and the variants (FR-COMP-031 point 8, FR-COMP-034 point 4).** The versions of a loop and the variants of an `arch` function are one question asked of the processor: does it have these features. So both are answered by one entry of the runtime, `cpu word (w)`, found once at start, and both are asked by one shape of choice, made once by the start before `main` into a word of the module that a call reads (`choice made`, `chooser of`, back/gen/llvm; llvm.md says why): a need is a mask of the bits of one word, and an option runs when every mask holds. A level is a bit of word 0, as the features of AES-NI or SHA are bits of the words `cpuid` gives (words 1 and 2 on x64), so the levels are no second kind of need. `RIDGUN_CPU=n` keeps the levels at n or below and, at 2, clears bit 0 and the words of the processor, so no variant runs (FR-COMP-034 point 4). Not chosen: the level kept as a number compared with `>=` beside a test of bits for the variants (two shapes of one choice); a table the runtime fills by the symbols of the operations (the runtime would read the program's table of variants); the words asked at each call (a call of the runtime in each call of a known function, FINDINGS E504).

| Function or type | File | Line | What it does |
|---|---|---|---|
| `CpuVersion` | target.ridgun | 38 | A version of the code of a function for the processors that have some instructions more: its level, what it needs of the processor (type `FeatureMask`: bits of one word of the features the runtime finds, `cpu word`) and the features LLVM is told it has, a list (FR-COMP-031 point 8), and the vector registers it has and the bytes of each (16 R18: the width of a turn reads them): the writer joins them for a version of a loop, and adds those of the instructions opened in a version of a round (16 R18). |
| `FeatureMask` | target.ridgun | 33 | Bits of one of the words of features the runtime finds, once at start (`cpu word`): it holds when every bit is set. Word 0 is the same on every processor: bit 0, the variants of `arch` functions may run; bit k, the code of level k may run. The other words are the processor's (`need feature`). |
| `lanes held` | target.ridgun | 60 | — |
| `x86 versions` | target.ridgun | 84 | The x86-64 versions, numbered as the levels of x86-64 (`RIDGUN_CPU` names them so): plain (2), AVX2 (3), AVX-512 (4), with BMI2, FMA and PCLMULQDQ, which every processor of the last two has. Registers: 16 of 16 bytes, 16 of 32, 32 of 64. |
| `level mask` | target.ridgun | 88 | The bit of word 0 that says the code of level k may run. |
| `variants mask` | target.ridgun | 92 | The bit of word 0 that says the variants of `arch` functions may run. |
| `instruction needs` | target.ridgun | 99 | What instructions need of the processor: that variants may run, and the feature of each with the level that holds it (ASSUMPTIONS A185), the bits of one word joined. One home for the needs of a variant: stage 8 reads its instructions in M to choose a version of a round (16 R18), the writer of LLVM in L to choose at start. |
| `feature masks` | target.ridgun | 102 | The masks a feature needs: its bit, and the bit of word 0 of the level that holds it (ASSUMPTIONS A185). |
| `level masks` | target.ridgun | 105 | The bit of word 0 of the level that holds a feature, when one does. |
| `masks joined` | target.ridgun | 109 | Masks of one word joined into one, in the order of the words. |
| `bits joined` | target.ridgun | 112 | — |
| `needs within` | target.ridgun | 117 | Whether a set of features holds every need: the bits of each in the mask of its word (16 R18). |
| `mask held` | target.ridgun | 120 | — |
| `level within` | target.ridgun | 125 | The widest level a set of features holds: the loops of a version of a round are written for it (16 R18). |

## How a target holds the lanes of a group (ASSUMPTIONS A186)

**Why.** M and L carry a group in one form; each target says in its description how it holds one (`LanesHeld`, `lanes held`): LLVM in vectors (`InVectors`), the encoder and wasm32 in a word slot for each lane (`InWordSlots`). The generators read this one fact (`written for`, back/lir/expansion), so no generator tests the name of another. Not chosen: a flag of the build, or a test of the generator in each stage that meets lanes (law 7: one path, the difference in data).
