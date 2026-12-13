# src/main/ridgun/lib/common/target.ridgun: function reference

Written with the source on 2026-12-09 (ridgunc 1.1.31). One row for each function, in source order.

Source: `src/main/ridgun/lib/common/target.ridgun` (78 lines). It imports nothing. `compiler` and `llvm` import it.

## (top of file)
The one description of each target (ADR-0032 rule 4). A name of the command line (`--target aarch64-macos`) stands for one description: the system and the processor a program sees (`sys os`, `sys arch`), the file the build writes, and on the LLVM path the triple and the data layout. Up to 1.1.30 the names were listed in four places of compiler.ridgun, `sys os` was read at fixed places of the pool, and a table of triples was never called.

Type declared here: `RTarget = Target String String String String String`: system (a constructor of `SysOs`), processor (of `SysArch`), format ("llvm", "elf", "macho", "pe", "wasm"; "" for no target), triple, layout.

Why wasm32 answers `Wasi`: the module calls the WASI functions of its host (tests/wasm/wasi-host.c); no other system is known when it is built. Not chosen: `Linux` (what it answered before; false on any other host), and no answer (`sys os` has a value on every target in docs/lang/spec.md).

| Function | Line | What it does | Cost and notes |
|---|---|---|---|
| `target os` | 22 | The system of a target. | |
| `target arch` | 25 | The processor of a target. | |
| `target format` | 28 | The file of a target; "" for a name that is no target. | |
| `target triple` | 32 | The LLVM triple; "" off the LLVM path. | |
| `target layout` | 36 | The LLVM data layout; "" off the LLVM path. | |
| `target named` | 39 | The description of a name: 26 names for 8 descriptions (x86-64 Linux by LLVM, x86-64 and ARM64 ELF, x86-64 and ARM64 Mach-O, x86-64 and ARM64 PE, wasm32). | |
| `target names` | 73 | The names the error of an unknown target lists, one for each description. | |
| `target needs page hashes` | 84 | True for a target whose image carries a code signature with the SHA-256 of each page (the Mach-O format). The compiler has no SHA-256 (FR-COMP-034 AC-5), so `build for target` and `so for target` stop such a build with a message (ADR-0032 rule 7, backend-inventory row 27; FINDINGS A78). | |
| `llvm path target` | 77 | The target of the LLVM path, the only one it builds: x86-64 Linux. | |
| `image text vaddr` | 87 | 4198400 (0x401000): the address of the first byte of the text of every image the compiler writes (ELF, PE, Mach-O): the jump table of the runtime begins there, and the program's code comes after the runtime. | Up to 1.1.36 the number was written in nine places of five files (FINDINGS E12). |
