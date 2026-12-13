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
