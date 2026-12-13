# native.ridgun: function reference

Source: `src/main/ridgun/lib/middle/lower/native.ridgun` (from 1.1.68.26; before in `back/out/elf64.ridgun`). The native program the lowering gives and every back end reads: its instructions, its functions, the numbers of the functions the compiler adds. It is the output type of `middle/lower`, so it lives there and the back ends import it (02, 0.3 of 08). One row for each function, in source order.

- `RGtConv` (line 12): the six kinds of conversion of `NGtConv`.
- `RNativeInstr` (line 14): the native instructions, 65 constructors from `NLabel` to `NReturn`. Each back end has one encoder clause (and, for the pure encoders, one size clause) for each. `NSysOs` and `NSysArch` (1.1.31): `sys os` and `sys arch`, replaced by the target before any back end (`on target`).
- `RNativeFn` (line 16): `NativeFn fid name arity num_slots instrs`.
- `RNativeProg` (line 18): `NativeProg main_fid spawn_fid call2_fid binop_fid fns rodata`.

| Function | Line | What it does | Notes |
|---|---|---|---|
| `gt conv number` | 46 | The number of each kind of `NGtConv`, 0 to 5. | |
| `entry fid`, `spawn dispatch fid`, `call2 dispatch fid`, `binop dispatch fid` | 23 | The numbers 1 to 4 of the functions the compiler adds: the entry and the three dispatchers. | ADR-0032 rule 6: written once, the compiler and the back ends ask here. |
| `first program fid` | 35 | 5: the first number of a function of the program. | |
| `is program fid` | 38 | True for a function of the program. | |
| `dispatches over the program` | 43 | True for the dispatchers with one arm for each function of the program (`spawn`, a call of two arguments). | The LLVM back end does not optimize them (`llvm fn attrs`). |

## The verifier of the native program (1.1.68.27, 1.1.68.28)
It runs once, on the program a back end gets (after `on target`), and finds what a back end would search and not find, or would be given and not take. An operand that names a slot, a text of the pool or a field is not negative: the tables of the lowering give -1 for a name they do not hold, which only a fault of the compiler asks for (up to 1.1.68.26 the lowering stopped the build with `echo` and `sys exit 70` itself: `known fn id`, `known place`). A label a jump names is a label of its function, defined once; a function a call names is a function of the program, numbered once; the four functions the compiler adds are there (up to 1.1.68.27 each back end stopped with an internal error when its search of a label or a function missed, `lookup label offset`). There is no `sys os` and no `sys arch` (`on target` makes them the constructor of the target) and no call of the runtime (`NCallRuntime`, which the x86-64 back end alone makes, after the driver); up to 1.1.68.27 each back end stopped on them (`back end fault`), and their clauses now write nothing. The driver stops before any back end. Every constructor of `RNativeInstr` has its clause, so one added without it does not build.

Why one check on the program on its target, and not one after the lowering and one after `on target`: one walk of the instructions instead of two, and the program it checks is the one the back end reads. Why not a check at each search: the searches are in about a hundred places, with no state to record a fault in; the program they build is the one place that holds every answer. Why a direct call for each instruction, and a Bool: a closure called for each instruction (a first form of 1.1.68.28) made the self-build 2 s slower, and a text compared for each instruction cost 120 ms more than a Bool (FR-COMP-047 p11; FINDINGS E63). The verifier takes about 230 ms of the self-build (`--timings`, "verify the native program"). What it does not check: that a slot is below the slots of its function, that an operand that is a count or a code is in range.

| Function | Line | What it does | Notes |
|---|---|---|---|
| `native instr holds` | – | True when a back end takes the instruction and every operand names what the lowering made: a slot, text or field that is not negative, a label of its function (`labels`), a function of the program (`fids`). | One clause for each of the 75 constructors. |
| `native instr why`, `no back end takes` | – | What is wrong with an instruction `native instr holds` refuses: one no back end takes, or an operand that names nothing. | Computed only for a fault. |
| `native program faults` | – | The faults of a program: a function the compiler adds that is not there, a number two functions have, a label a function defines twice, an instruction with something wrong; in the order of the functions and of their instructions. | One walk for the numbers, one for each function; the sets are maps (`common/map`): n log n. |
| `native fn numbers` | – | The numbers of the functions, and those met again. | |
| `native labels` | – | The labels a function defines, and those defined again. | |
| `native fns faults` | – | The faults of the functions, before an accumulator, the last first. | One reverse at the end: no frame for each function. |
| `native instr faults` | – | One fault for each instruction with something wrong, naming the function, the place and what is wrong, before an accumulator. | |

The driver times it (`verified`, driver/pipeline: "verify the native program" with `--timings`).
