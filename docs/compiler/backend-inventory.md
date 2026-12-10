# Inventory: the special cases of the backends (for ADR-0032)

Taken on 2026-12-08 from 1.1.25: `llvm.ridgun`, `x86_64.ridgun`, `arm64.ridgun`, `wasm.ridgun`,
`wasm32.ridgun`, `elf64.ridgun`, `pe64.ridgun`, `macho64.ridgun` in `src/main/ridgun/lib/`, and
`src/main/runtime/abi/` (`helpers.ll`, `abi/llvm.ll`). It was taken by reading the code; no row was
run. Each row stands where a general rule should be. "T96" means TASK-0096 / ADR-0013 removes it
(the byte blob, the C sources and the hand routines go). "A9" means the ADR-0009 inventory has it.

| # | Mechanism | Where | What it does | Covered | Instead (ADR-0032 rule) |
|---|---|---|---|---|---|
| 1 | Built-ins routed by ranges of their number | llvm 425-434; abi/llvm.ll 78-88 | Ids ≥10000, ≥100, ≥70 and the rest go to four symbols; in the IR runtime two of them only call `__rg_rt_builtin` | T96 in part ; done 1.1.31: `builtin owner` (builtins.ridgun) | 1 |
| 2 | Hand list of built-ins the IR runtime owns | x86_64 16-38 `x86 ir builtin id` | Some ids become id+10000; 57 with count 2; 90 only when pure | T96 in part ; done 1.1.31: `builtin owner` (builtins.ridgun) | 1 |
| 3 | Built-ins with a helper of their own | llvm 398-423 | Each id calls its helper; must agree with row 2 ("none of the numbers above") | — ; done 1.1.31: `builtin owner` (builtins.ridgun) | 1 |
| 4 | Hand-assembled built-ins with their own size table | x86_64 718, 999, 1024, 1031 | Machine code by hand; a lock word before the rodata | T96 | 2 |
| 5 | Runtime slot numbers kept by hand in each backend | x86_64 88; arm64 76 and the order of `build arm64 rt kernel`; wasm 29 (0..65, with gaps) | The same numbering in three or four places | T96 (x86, arm64); — (wasm) | 2 |
| 6 | Fixed page0 and runtime addresses in the LLVM path | llvm 1362, 1890, 1902; elf64 105 | The runtime reads main, spawn, call2, binop at 0x400080 | done 1.1.32 on Linux x86-64: the runtime reads the symbol `__rg_page0`; the LLVM image defines it as a global placed by the linker, the flat image of the pure encoder in its linker script (the one place its layout is written); ARM64 still reads 0x400080 in its stubs (row 24) | 2 |
| 7 | `sys os` / `sys arch` read at fixed offsets of the constant pool | compiler 3116-3120; llvm 240-243, 1527, 1887; wasm 207-209; arm64 455-458; macho64 172-174; pe64 260-262 | wasm32 answers `Linux`/`X86_64`; LLVM always answers `X86_64` | Done 1.1.31: target.ridgun, `on target`; FINDINGS A77 | 4 |
| 8 | Sentinel arguments that select another operation | `NMatchAdt` arity -1..-5; `NAdtField` -1, -2, ≤-10; `NIndex`/`NIndexSet` -1/-2/1/2; `NHadamard` op <0 or ≥1000; `NLoadAdt0`; `NGtConv` modes; `NBinOp` 14-16 | Every backend decodes the numbers again | Done 1.1.31: `NIsPrim`, `NWord1Len`, `NWord2Len`, `NTensorDim`, `NIndexBorrowed`, `NTryCpuOp`, `NFused`, `NCallRuntime`, `NGtConv` of a kind, `NSysOs`/`NSysArch`; the codes the runtime routines read are in elf64.ridgun; `NBinOp` 14-16: `binop id moves left` | 3 |
| 9 | One condition written in seven places, and limits without a reason | llvm 76, 392, 445, 560, 570, 661, 1720 (`fid >= 5 and arity <= 16`); 64 slots at 219, 264, 440, 560; x86_64 743 (32 arguments) | Copies that must agree (FINDINGS A39: two copies diverged once) | Done 1.1.31: one function `llvm reg form` (no limit of arguments; x86-64 none either); the function numbers in elf64.ridgun; clears and tail calls written out while the slots they drop are no more than the instructions of the function, setup and epilogue at any size | 6 |
| 10 | `noinline optnone` for functions 2 and 3 | llvm 537-540 | Decided by the function's number; no reason found | Done 1.1.31: by what the function is: a dispatcher with one arm for each function of the program, whose optimization can only copy the program into it (`dispatches over the program`) | 6 |
| 11 | A run-time Real test before every general index set | llvm 367-368; helpers.ll 1395, 1417 | Guess on the value | A9 row 20 | ADR-0009 |
| 12 | `NIsList` / `NIsGen` | llvm, x86_64, wasm | Guess on the tensor kind | A9 row 2 | ADR-0009 |
| 13 | `NEinsumReal`: "acc = 0 makes the loops run" | x86_64 1220, wasm 243, arm64 532 | A fast path, or 0 so that other code runs | Done 1.1.31: one operation, a try (`NTryEinsumReal`): 0 when the native contraction does not apply, as the LLVM helper also answers for shapes it does not take | 3 |
| 14 | Fused programs sent back to the runtime by their shape | llvm 1297 `llvm fuse fn pick` | Three shapes go to `__rg_rt_hadamard(1000+kinds)` | Done 1.1.31: one function, `llvm fuse writes loops`, the coverage of the two loop forms with its reason; the rest runs in the interpreter every back end has | 6 |
| 15 | Kinds of fused leaves packed in base 8 | llvm 1274 `fz kind digit` | A leaf after the 20th takes the 20th's kind, with no message | Checked 2026-12-09: the build already refuses it (`fuse many kinds errs`, "reads at most 20 tensors"); cases tensors/an_expression_of_more_than_twenty_tensors_of_other_types_fails and ..._of_twenty_one_tensors_of_the_same_last_type_runs. | 7 |
| 16 | Declarations found by reading back the IR text | llvm 1743, 1766, 1677, 1609, 1622 | Decides declarations by the prefix of a name in its own output | Done 1.1.31: each record carries the functions it calls and the fused loops and processor operations it runs, from its instructions; the parts are declared from them; fused entries are external as written; the available_externally copy is built from the record; 19 functions that read IR text are gone. The inline helpers of the runtime are still turned into `linkonce_odr` by text: they are the runtime's IR, an input, not this back end's output | 5 |
| 17 | Sizes of the parts | llvm 1602 (48 functions, 8..128 parts), 1847 (3 000 000 characters), 1810 (303 lines) | No measured reason found | Done 1.1.31: the five numbers are written once, together (`llvm one file limit`, `llvm part fns size`, `llvm parts least`, `llvm parts most`, `llvm inl limit`), with the only measurement of them: the scheme as a whole (1.0.77); none was measured on its own | 6 |
| 18 | A fixed triple, and a table of triples nothing calls | llvm 1362; 591 | Dead list | T96 in part; done 1.1.31: the triple and the layout come from target.ridgun, the table is gone | 4 |
| 19 | The list of LLVM tools kept apart from the script | llvm 1386 | A unit test compares the two (FINDINGS A41) | Done 1.1.31: each path is written once (`llvm tool path`); the script and the list name the tools through it | 6 |
| 20 | When LLVM is missing, the x86-64 encoder builds, with a message that names the tools | llvm 1942 | Not a patch: a designed path (ADR-0032, "Not changed") | — | — |
| 21 | Two runtimes side by side (`RIDGUN_RUNTIME=old`) | x86_64 1373, 53 | | T96 | — |
| 22 | Relocation by byte patterns | x86_64 1320-1342 | Rewrites `mov rax, addr; call rax` runs | T96 | — |
| 23 | Windows: system call sites and import order by hand | pe64 54, 61, 119 | Offsets that change with the bytes | T96 | — |
| 24 | ARM64 runtime stubs | arm64 76-300; pe64 387 | `out`/`echo` print nothing; Real, GenTensor, sort do nothing | T96 | — |
| 25 | ARM64 slot offset taken modulo 4096 | arm64 430-433 | A slot at 512 or more gives wrong code, with no message | Reachable (a function of 600 locals, `--so --target aarch64-macos`): FINDINGS A76; the build stops (1.1.31). | 7 |
| 26 | Size tables apart from the encoders | x86_64 748, 694, 718; arm64 307 | Must agree clause by clause | Done 1.1.31: the size is the length of the encoding (`AnyLabelAt 0`); the three x86-64 tables and the ARM64 one are gone; the images of `stable` for six targets are the same bytes | 6 |
| 27 | Mach-O signature with a fixed digest | macho64 22 | The hash slots are not hashes of the pages | Done 1.1.31: a macOS build (executable or library) stops with a message that names the page hashes the compiler cannot write (`target needs page hashes`); FR-COMP-015 known gaps | 7 |
| 28 | wasm reads the runtime module by assumed shapes | wasm32 377, 390 | Assumes LLVM's exact encoding | Done 1.1.31: the globals, imports and tables are decoded as the format defines them; an expression that is not a constant stops the build, named | 6 |

Not counted: changes with a measured reason or required by the target (the peepholes of
`emit llvm instr list`, the tag checks of the str-len and text-eq paths, fuse pieces of 256,
`weak_odr`, the CPU variants of ADR-0017, the bounds of the cache, `llvminl`, the binary writers
and headers).

## Open questions
- ADR-0015 says the parts follow the call graph; the code splits them by a hash of the function
  name (llvm 1784), for build stability. No ADR supersedes ADR-0015.
- Rows 15 and 25: checked on 2026-12-09 (see the rows).
- Not read: the core runtime, `src/main/runtime/core/*.ll`.
