---
id: ADR-0032
title: Each fact of the backends is written once, and a limit that would give a wrong result stops the build
status: accepted
date: 2026-12-08
supersedes: []
affects:
  - src/main/ridgun/lib/back/gen/llvm.ridgun, x86_64.ridgun, arm64.ridgun, wasm.ridgun, wasm32.ridgun, elf64.ridgun, pe64.ridgun, macho64.ridgun
  - src/main/runtime/abi/
  - docs/compiler/backend-inventory.md (the rows this replaces)
  - TASK-0096 (ADR-0013), TASK-0118 (the registry of built-ins)
---
# ADR-0032 — Each fact of the backends is written once

## Context
docs/compiler/backend-inventory.md lists 28 special cases in the backends (2026-12-08, 1.1.25).
Eight of them go with TASK-0096 (the byte blob, the C sources and the hand routines). Two are
run-time guesses on types that ADR-0009 removes. The other 18 fall into a few kinds:
- a fact kept in several hand lists that must agree: built-in numbers, runtime slots, sizes, a
  condition written seven times;
- a meaning carried by a magic number inside an instruction;
- the target read from fixed offsets of the constant pool, so wasm32 answers `Linux`;
- the backend reading back its own text to find declarations;
- limits with no reason, two of which may give wrong code without a message (rows 15 and 25).

## Options considered
1. Fix each row when it fails. Each fix is a new copy that must agree with the others.
2. One source for each fact, and errors where today there are silent limits (below).

## Decision
Option 2. These are the rules.
1. **Built-ins have one table**: number, name, arity, owner (the runtime or a helper) and symbol.
   Every backend reads it, and the build checks it against the runtime's exports. It is the
   registry of TASK-0118, read by the backends too (rows 1-3).
2. **The runtime is called by its symbol**, never by a slot number or a fixed address (rows 4-6;
   for the pure encoders this is TASK-0096).
3. **A native instruction means one operation.** An operation that today is chosen by a negative
   or large argument gets its own constructor (rows 8, 13).
4. **One description of the target**: triple, operating system, processor, layout. `sys os` and
   `sys arch` read it, so they say the truth on every target (rows 7, 18).
5. **The backend emits records, not text that it reads again**: each function's code with its
   references and declarations (row 16).
6. **One copy of each rule.** A condition used in several places is one function. A size is the
   length of the encoded bytes. A limit is derived, or written with the measurement that chose it
   (rows 9, 10, 14, 17, 19, 26, 28).
7. **No silent limit.** Where a limit would give a wrong result, the build
   stops with a message that names it (rows 15, 25, 27).

## Consequences
- Tests: a case for each rule that can be seen from a program (`sys os` on wasm32,
  a function with more fused leaves or slots than a backend allows).
- Code: as listed in the inventory; rows already in TASK-0096 are done there.
- The work is TASK-0122, after TASK-0118 (rule 1 needs the registry) and beside TASK-0096.

## Open questions
- ADR-0015 (parts follow the call graph) and the code (parts by a hash of the name) disagree. To be
  settled when rule 6 reaches the part sizes.

## Not changed: the build without LLVM
When a tool of LLVM is missing, the x86-64 encoder of the compiler builds the program and the
message names the missing tools; a program with processor operations (`arch ::`) stops the build,
because the encoder cannot build them (`build x8664 without llvm`, llvm.ridgun). This is a
designed path, not a patch: the x86-64 encoder is kept so that a program builds where LLVM is not
installed (TASK-0096 keeps it on the IR runtime); FR-COMP-043 states it. The first text of this ADR (2026-12-08) listed it
as a silent fallback and made a missing tool stop the build; that was wrong (the message is there,
and the path is the reason the encoder exists) and was taken out the same day.

## Progress
- 1.1.31 source (2026-12-09), rule 7: row 15 cannot be reached (the build already refuses a 21st tensor of another kind); row 25 could (FINDINGS A76): a function of more than 512 values stops the ARM64 build and is named.
- 1.1.31 source (2026-12-09), rule 4: `src/main/ridgun/lib/common/target.ridgun` describes each target once (system, processor, file, LLVM triple and layout). The build chooses its back end from it; `sys os` and `sys arch` are the instructions `NSysOs` and `NSysArch`, given the constructors of the target before any back end (`on target`). wasm32 answers `Wasi` and `Wasm32`, new values of `SysOs` and `SysArch` (FINDINGS A77). Gone: the four lists of target names, the sentinels `NLoadAdt0 -2 0` and `-1 0` in five back ends, the passes of Mach-O and PE that rewrote them, and the table of triples nothing called (rows 7, 18).
- 1.1.31 source (2026-12-09), rule 1: the registry says how the back ends call each lowering number (`builtin owner`, builtins.ridgun): a helper of the runtime by its symbol and the shape of its arguments, or `__rg_rt_builtin`; and which numbers the runtime runs itself (channels, jobs, replies). The LLVM back end calls from it, the x86-64 encoder marks from it. Gone: the eleven helper clauses and the routing by ranges of the LLVM back end, the encoder's own list, and the runtime entries `__rg_rt_ext` and `__rg_rt_pal_dispatch`, which only called `__rg_rt_builtin` (the runtime was built again; the flat image calls `__rg_rt_builtin` at its symbols 7 and 8). The table is keyed by the number: the back ends see numbers, and most of these are internal operations of the lowering with no spelling. A check of the CLI script finds each helper symbol among the runtime's definitions (rows 1-3).
- 1.1.31 source (2026-12-09), rule 3: each operation chosen by a negative or large argument is its own instruction: `NIsPrim` (was `NMatchAdt _ _ _ -1..-5`), `NWord1Len`, `NWord2Len`, `NTensorDim` (was `NAdtField _ -1`, `-2`, `-10-k`), `NIndexBorrowed` (was `NIndex _ _ -k`), `NTryCpuOp` and `NFused` (was `NHadamard` below 0 and from 1000), `NCallRuntime` (was `NCallBuiltin 10000+id`, x86-64 only); `NGtConv` takes a kind, and `NEinsumReal` is `NTryEinsumReal`: one operation, a try that gives 0 when the native contraction does not apply, as the LLVM helper also does for shapes it does not take (row 13). Where a runtime routine takes several operations under one entry, the codes it reads are written once in elf64.ridgun. `NBinOp` 14-16 was not a sentinel but a property of the operator: `binop id moves left` (ast.ridgun) (rows 8, 13).
- 1.1.31 source (2026-12-09), rule 6, rows 9 and 10: the register form is one function, `llvm reg form` (a function of the program, any number of arguments: `tailcc` pops the stack arguments in the callee); the limits of 16 arguments (LLVM) and 32 (x86-64 tail call) had no reason and hid a frame kept for each call (FINDINGS B23). The function numbers 1-5 are written once in elf64.ridgun. The setup and the drop of a frame are written once a function, so they are written out at any size; the clears and tail calls are written at every site, so they are written out while the slots they drop are no more than the instructions of the function (the written-out code never outgrows the body), else the runtime's loops run; this replaces 64 slots at each site, a number with no reason. `optnone` goes to a dispatcher with one arm for each function of the program, whose optimization can only copy the program into it. Not chosen: measuring a number of slots (a number fits the machine it was measured on; the bound by the body holds for any function); letting LLVM decide by making the runtime's frame loops inlinable (a larger change of the runtime module, open if the bound proves too small).
- 1.1.31 source (2026-12-09), rule 6, rows 14, 17, 19, 26, 28: the programs the fused-loop generator writes are one function, the coverage of its two loop forms (`llvm fuse writes loops`), the rest runs in the runtime's interpreter every back end has (row 14). The five sizes of the parts of a large program are written once, together, with the only measurement of them, which is of the scheme as a whole (1.0.77); none was measured on its own (row 17). Each LLVM tool path is written once and the build script names it through `llvm tool path` (row 19). The size of an x86-64 or ARM64 instruction is the length of its encoding at address 0 with every label at 0 (`AnyLabelAt`); the tables are gone, the images of `stable` for six targets are the same bytes, and an x86-64 build of `stable` takes about 5% longer (row 26; not chosen: one-pass encoding with fixups, the same result with a larger change of every encoder). The WebAssembly runtime module is decoded as the format defines it: imported globals, global expressions, table limits (row 28).
- 1.1.31 source (2026-12-09), rule 7, row 27: a build for a macOS target, executable or library, stops with a message: the image needs a code signature with the SHA-256 of each page, and the compiler has no SHA-256 (FR-COMP-034 AC-5). Up to 1.1.30 the signature held one digest of a fixed text in every page slot (FINDINGS A78). FR-COMP-015 records the gap; the Mach-O writer stays for the day the page hashes can be written. Not chosen: an image without a signature (macOS on ARM64 does not run unsigned code; the compiler cannot tell where the file will run); the SHA-256 in the compiler (against FR-COMP-034 AC-5).
- 1.1.31 source (2026-12-09), rule 5, row 16: the record of a function in the IR carries the functions it calls (`NCallFn`, `NTailCallFn`, the only instructions that write `@__rg_fn_<n>`) and the fused loops and processor operations it runs; the writer of the parts declares from them, and from the four numbers page 0 names. The fused-loop entries are written external, as the processor-operation entries already were, so nothing turns `define internal` into `define`; the `available_externally` copy is built from the record's linkage and wrapper length. 19 functions that read IR text are gone. The compiler builds itself through the parts and reaches a fixed point. Left by choice: the inline helpers of the runtime (`llvminl.ridgun`) are made `linkonce_odr` by text, because they are the runtime's IR, an input to this back end, not its output.
- 1.1.32 source (2026-12-10), rule 2, row 6: the runtime for Linux on x86-64 reads the four entry addresses of the program (main, spawn, call2, binop) from the symbol `__rg_page0`, not from 0x400080. The LLVM back end defines it as an ordinary global; its image starts at 0x400000 with the headers (`0x400000 + SIZEOF_HEADERS`), since nothing reads a fixed place any more (without that line the segment began at 0x400f80, not at a page, and the program did not start). The flat runtime of the pure x86-64 encoder defines the symbol in its linker script, the one place where the layout of that image (`build elf64 page0 kind`) is written. The ARM64 stubs still read the fixed address; they go with row 24. Not done here, and why: rows 4, 5, 21, 22 and 23 are one change, because the Windows image (`pe64`) encodes with the same x86-64 encoder on the old blob and its slot numbers; moving the encoder to call the IR runtime by symbol needs the Windows runtime in IR first (TASK-0096), and no Windows or ARM64 program can be run on the machine of this work (no `wine`, no `qemu-user`).
- 1.1.37 source (2026-12-11), rules 1 and 6 (FINDINGS E11, E16): every lowering number has one row under the spelling of its call (`runtime call rows`, `call number`), and the back ends tell the numbers apart by it; the x86-64 encoder keeps the offsets of the `syscall`s with its routines, and pe64.ridgun reads them (`x86 syscall sites`), where it wrote them again; which tail call jumps into the frame of its callee is decided once, before any back end (`tail call jumps`). The same bytes on x86_64-elf, x86_64-windows and wasm32, the same LLVM IR, for every case of tests/cases.
- 1.1.37 source (2026-12-11), rule 1 (FINDINGS E12): the numbers of the entries of the runtime are one table (rtentries.ridgun); the x86-64, ARM64 and WebAssembly back ends keep each entry under its name and call it by the name, and the generator of x86flat.ridgun writes the addresses by name; the address of the text is written once (`image text vaddr`). Still twice: six operations of the runtime of IR, in abi/ and core/ (TASK-0096).
- 1.1.37 source (2026-12-11), rule 1 (FINDINGS E13): the words of the values (a tagged Int, the Bools, Unit, the heap tags and masks) are written once, in elf64.ridgun; the lowering and the four back ends write their immediates from them, and the three faults of ARM64 that read them (`as bool`, `not`, the test of a type on the heap) are gone.
- Done in 1.1.68.175 (2026-12-23), by `grep` of the inventory over src/main/ridgun/lib and src/main/runtime: rule 1,
  the one table is `registry rows` (common/builtins) and `layout calls`; rule 2, the runtime is called by symbols
  (`entry symbol`), and no slot number or fixed address is left; rule 3, each operation of M and L is a constructor
  of its own; rule 4, common/target, which the generator of LLVM now reads for the processor too, where it read the
  letters of the triple; rule 5, each generator gives records (`LlModule`, the objects of back/gen/object) that a
  printer or a writer takes; rules 6 and 7, the limits that would give a wrong result refuse at the cause. The files
  of ARM64, Windows and macOS are not in the tree: those targets come back the one way (08, point 3; TASK-0096).
