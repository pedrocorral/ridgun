# target.ridgun: function reference

The one description of each target (ADR-0032 rule 4): its name, its LLVM triple and data layout, the generators that can build for it in the order they are tried (`ByLlvm`, `ByEncoder`, `ByWasm`), and what it lacks, with why (`Lack`, ASSUMPTIONS A148). The rows: `x86_64-linux` (LLVM, else the encoder), `x86_64-elf` and `x86_64-linux-pure` (the encoder), `wasm32` (the module writer, without sockets).

## `lib/common/target.ridgun` (126 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `Generator` | 20 | What makes the code of a target: LLVM (its tools found on PATH), the x86-64 encoder of the compiler, which needs no tool (FR-COMP-043), or the WebAssembly writer of the compiler, which needs none either (FR-COMP-026). |
| type `Lack` | 24 | Built-ins the system of a target does not have, refused when the program is built: the names of their entries in the runtime (back/runtime/entries), and why. |
| type `RTarget` | 34 | A row: its name, the LLVM triple and data layout of its processor, its generators in the order a build tries them (the first whose tools are there makes the code), and what its system lacks. |
| `linux x86 layout` | 60 | The LLVM data layout text of Linux x86-64. |
| `linux x86` | 64 | Linux on x86-64: by LLVM, and by the encoder where a tool of LLVM is not there. |
| `linux x86 encoder` | 68 | Linux on x86-64 by the encoder alone (`--target x86_64-elf`, FR-COMP-043 AC-4). |
| `code line bits` | 125 | Every function starts at a line of 64 bytes (2 to the 6): the same code lies the same way in the lines wherever the function is, so two functions of one code cost the same. Read by `llc` (`-align-all-functions`) and by the x86 encoder (E410). |
| `wasm wasi` | 73 | WebAssembly with WASI preview 1 (FR-COMP-026): WASI has no sockets, so `net …` is refused (point 7, AC5); what else it lacks stops the program when it is called, in the runtime. |
| `row named` | 98 | The row a name stands for, read from the one table of names. |
| type `TargetName` | 79 | A target as the command line names it: the name it is shown by, its other names, and its row, or none for a target not completed yet. One table for the rows and the refusals. |
| `names table` | 81 | The table of the names of targets. |
| `named by`, `answers to`, `name row`, `shown name` | 54 | The targets a name stands for (one, or none), and the parts of a name of the table. |
| `refusal` | 104 | What the build says of a name no row stands for: a target not completed yet, or no target; the targets built listed from the table. |
| `built names` | 110 | The names of the targets built, as a refusal lists them, read from the table. |
| `named by` | 85 | The targets a name stands for: one, or none. |
| `answers to` | 88 | — |
| `name row` | 91 | — |
| `shown name` | 94 | — |
| `lacks entry` | 114 | Whether a lack names an entry. |
| `lack reason` | 118 | Why a target lacks what a lack names. |

When you change a function, change its row.

## The rows of scalar operations and the versions of a target (FR-COMP-031 points 8 and 9)

**Why.** Which rows of the table of scalar operations a generator has an instruction for is data of the target (`scalar rows`): LLVM has every row on words and the rows of Reals; the encoder and the wasm writer have the rows of Reals, and every other row takes the one shared expansion into word operations (`back/lir/expansion`). The versions of the code of the loops (`tg_versions`) are data too: on x86-64 the plain version (level 2), AVX2 (3) and AVX-512 (4), each with the features LLVM is given; `RIDGUN_CPU=2` or `=3` keeps the run on a lower version. Not chosen: a test of the generator in each back end (one fact in three places), a flag of the build (one program for every processor, chosen at run time once).

| Function or type | File | Line | What it does |
|---|---|---|---|
| `CpuVersion` | target.ridgun | 29 | A version of the code of a function for the processors that have some instructions more, and the features LLVM is told they have (FR-COMP-031 point 8): the runtime runs the highest version the processor has (`rg_cpu_level`), or the one `RIDGUN_CPU` keeps it at. |
| `ScalarOn` | target.ridgun | 38 | What the operands of a row of the table of scalar operations are: whole numbers of any width, or Reals. |
| `ScalarRow` | target.ridgun | 41 | A row of the table of scalar operations a generator writes with instructions of its own. |
| `scalar rows` | target.ridgun | 46 | The rows each generator has (06, loops): LLVM every one, on the types of the machine; the encoder and the WebAssembly writer those of Reals, which have no expansion into words. Every other row is written as word operations first, by the one expansion of back/lir/expansion. |
| `real rows` | target.ridgun | 52 | — |
| `x86 versions` | target.ridgun | 57 | The x86-64 versions, numbered as the levels of x86-64 (`RIDGUN_CPU` names them so): plain (2), AVX2 (3), AVX-512 (4), with BMI2, FMA and PCLMULQDQ, which every processor of the last two has. |
