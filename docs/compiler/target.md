# target.ridgun: function reference

The one description of each target (ADR-0032 rule 4): its name, its LLVM triple and data layout, the generators that can build for it in the order they are tried (`ByLlvm`, `ByEncoder`, `ByWasm`), and what it lacks, with why (`Lack`, ASSUMPTIONS A148). The rows: `x86_64-linux` (LLVM, else the encoder), `x86_64-elf` and `x86_64-linux-pure` (the encoder), `wasm32` (the module writer, without sockets).

## `lib/common/target.ridgun` (203 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `Generator` | 22 | What makes the code of a target: LLVM (its tools found on PATH), the x86-64 encoder of the compiler, which needs no tool (FR-COMP-043), or the WebAssembly writer of the compiler, which needs none either (FR-COMP-026). |
| type `Lack` | 26 | Built-ins the system of a target does not have, refused when the program is built: the names of their entries in the runtime (back/runtime/entries), and why. |
| type `RTarget` | 47 | A row: its name, the LLVM triple and data layout of its processor, its generators in the order a build tries them, what its system lacks, the versions LLVM writes of a function that goes over the elements of tensors, and the processor whose variants of `arch` functions it runs (none: every operation runs its portable definition), and the widest vector every level of its processor passes the same way in one register (`tg_part_bits`, 128 bits), which the lanes of a group cross a call in (A189; llvm.md says why), and the rows it keeps in flight (`tg_turn_rows`, 16 R18: the width of a turn with no `by`; 1 for the encoder and WebAssembly, which write no turns). |
| `linux x86 layout` | 130 | The LLVM data layout text of Linux x86-64. |
| `linux x86` | 134 | Linux on x86-64: by LLVM, and by the encoder where a tool of LLVM is not there. |
| `linux x86 encoder` | 145 | Linux on x86-64 by the encoder alone (`--target x86_64-elf`, FR-COMP-043 AC-4). |
| `code line bits` | 202 | Every function starts at a line of 64 bytes (2 to the 6): the same code lies the same way in the lines wherever the function is, so two functions of one code cost the same. Read by `llc` (`-align-all-functions`) and by the x86 encoder (E410). |
| `wasm wasi` | 150 | WebAssembly with WASI preview 1 (FR-COMP-026): WASI has no sockets, so `net …` is refused (point 7, AC5); what else it lacks stops the program when it is called, in the runtime. |
| `row named` | 175 | The row a name stands for, read from the one table of names. |
| type `TargetName` | 146 | A target as the command line names it: the name it is shown by, its other names, and its row, or none for a target not completed yet. One table for the rows and the refusals. |
| `names table` | 158 | The table of the names of targets. |
| `named by`, `answers to`, `name row`, `shown name` | 54 | The targets a name stands for (one, or none), and the parts of a name of the table. |
| `refusal` | 181 | What the build says of a name no row stands for: a target not completed yet, or no target; the targets built listed from the table. |
| `built names` | 187 | The names of the targets built, as a refusal lists them, read from the table. |
| `named by` | 162 | The targets a name stands for: one, or none. |
| `answers to` | 165 | — |
| `name row` | 168 | — |
| `shown name` | 171 | — |
| `lacks entry` | 191 | Whether a lack names an entry. |
| `lack reason` | 195 | Why a target lacks what a lack names. |

When you change a function, change its row.

## The rows of scalar operations and the versions of a target (FR-COMP-031 points 8 and 9)

**Why.** Which rows of the table of scalar operations a generator has an instruction for is data of the target (`scalar rows`): LLVM has every row on words and the rows of Reals; the encoder and the wasm writer have the rows of Reals, and every other row takes the one shared expansion into word operations (`back/lir/expansion`). The versions of the code of the loops (`tg_versions`) are data too: on x86-64 the plain version (level 2), AVX2 (3) and AVX-512 (4), each with the features LLVM is given; `RIDGUN_CPU=2` or `=3` keeps the run on a lower version. Not chosen: a test of the generator in each back end (one fact in three places), a flag of the build (one program for every processor, chosen at run time once).

**Why one word of features for the versions and the variants (FR-COMP-031 point 8, FR-COMP-034 point 4).** The versions of a loop and the variants of an `arch` function are one question asked of the processor: does it have these features. So both are answered by one entry of the runtime, `cpu word (w)`, found once at start, and both are asked by one shape of choice, made once by the start before `main` into a word of the module that a call reads (`choice made`, `chooser of`, back/gen/llvm; llvm.md says why): a need is a mask of the bits of one word, and an option runs when every mask holds. A level is a bit of word 0, as the features of AES-NI or SHA are bits of the words `cpuid` gives (words 1 and 2 on x64), so the levels are no second kind of need. `RIDGUN_CPU=n` keeps the levels at n or below and, at 2, clears bit 0 and the words of the processor, so no variant runs (FR-COMP-034 point 4). Not chosen: the level kept as a number compared with `>=` beside a test of bits for the variants (two shapes of one choice); a table the runtime fills by the symbols of the operations (the runtime would read the program's table of variants); the words asked at each call (a call of the runtime in each call of a known function, FINDINGS E504).

| Function or type | File | Line | What it does |
|---|---|---|---|
| `CpuVersion` | target.ridgun | 38 | A version of the code of a function for the processors that have some instructions more: its level, what it needs of the processor (type `FeatureMask`: bits of one word of the features the runtime finds, `cpu word`) and the features LLVM is told it has, a list (FR-COMP-031 point 8), and the vector registers it has and the bytes of each (16 R18: the width of a turn reads them): the writer joins them for a version of a loop, and adds those of the instructions opened in a version of a round (16 R18). |
| `FeatureMask` | target.ridgun | 33 | Bits of one of the words of features the runtime finds, once at start (`cpu word`): it holds when every bit is set. Word 0 is the same on every processor: bit 0, the variants of `arch` functions may run; bit k, the code of level k may run. The other words are the processor's (`need feature`). |
| `ScalarOn` | target.ridgun | 53 | What the operands of a row of the table of scalar operations are: whole numbers of any width, or Reals. |
| `ScalarRow` | target.ridgun | 67 | A row of the table of scalar operations a generator writes with instructions of its own. |
| `lanes held` | target.ridgun | 60 | — |
| `scalar rows` | target.ridgun | 72 | The rows each generator has (06, loops): LLVM every one, on the types of the machine; the encoder and the WebAssembly writer those of Reals, which have no expansion into words. Every other row is written as word operations first, by the one expansion of back/lir/expansion. |
| `real rows` | target.ridgun | 78 | — |
| `x86 versions` | target.ridgun | 84 | The x86-64 versions, numbered as the levels of x86-64 (`RIDGUN_CPU` names them so): plain (2), AVX2 (3), AVX-512 (4), with BMI2, FMA and PCLMULQDQ, which every processor of the last two has. Registers: 16 of 16 bytes, 16 of 32, 32 of 64. |
| `x86 rows in flight` | target.ridgun | 141 | The rows x86-64 keeps in flight (16 R18): an instruction of groups takes 4 cycles at most and the processor runs 2 at once, so 8 rows are needed to keep it busy. |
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
