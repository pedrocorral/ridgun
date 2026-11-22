# docs/compiler/ — what each function of the compiler does

One file for each source file of the compiler and of `stable`: one row for each function, in source order, with what it does and what it costs. Written by reading every line of the sources on 2026-11-22 (ridgunc 1.0.63); 3 653 functions. Find a function by its name: the line numbers are those of that day.

Read `FINDINGS.md` first when you look for something to fix: it is the list of what looked wrong to the readers.

| File | Source | Functions | Read when |
|---|---|---|---|
| `FINDINGS.md` | — | — | Looking for known defects, or settling one: change its state there |
| `lexer.md` | `src/main/ridgun/lib/lexer.ridgun` | 41 | Text to tokens |
| `ast.md` | `src/main/ridgun/lib/ast.ridgun` | 28, and every type | The types of the program tree, tokens, native instructions |
| `parser.md` | `src/main/ridgun/lib/parser.ridgun` | 1 235 | Tokens to the program: declarations, expressions, modules and imports, libraries, the prelude, `arch ::` and `idem ::` |
| `typecheck.md` | `src/main/ridgun/lib/typecheck.ridgun` | 376 | Types, the strict mode, tensor facts |
| `analyzer.md` | `src/main/ridgun/lib/analyzer.ridgun` | 105 | Parallel safety, moves, cost tiers |
| `compiler.md` | `src/main/ridgun/lib/compiler.ridgun` | 881 | Lowering to native instructions, memory passes (borrow, move, shared rebuilds), reachability, build drivers, fused loops, processor operations |
| `llvm.md` | `src/main/ridgun/lib/llvm.ridgun` | 140 | Native instructions to LLVM IR; the build script and its cache of objects |
| `x86_64.md` | `src/main/ridgun/lib/x86_64.ridgun` | 164 | The pure x86-64 encoder and the old runtime blob |
| `arm64.md` | `src/main/ridgun/lib/arm64.ridgun` | 55 | The ARM64 encoder |
| `wasm.md`, `wasm32.md` | `src/main/ridgun/lib/wasm.ridgun`, `wasm32.ridgun` | 29, 96 | The WebAssembly back end |
| `elf64.md`, `macho64.md`, `pe64.md` | the three writers of executables | 26, 29, 48 | The file an executable is written into |
| `formatter.md` | `src/main/ridgun/lib/formatter.ridgun` | 94 | `stable format` |
| `timing.md` | `src/main/ridgun/lib/timing.ridgun` | 3 | `--timings` |
| `ridgunc-main.md` | `src/main/ridgun/ridgunc/main.ridgun` | 37 | The commands and flags of `ridgunc` |
| `stable.md` | `src/main/ridgun/stable/main.ridgun` | 266 | The build tool: dependencies, tests, the source stamp |

Not here: the runtime (`src/main/runtime/`, LLVM IR with a comment on each function) and the generated files `x86rt.ridgun`, `x86flat.ridgun`, `wasmrt.ridgun`, `llvminl.ridgun`.

How things compile, as opposed to what each function does, is in `docs/etc/`: `lists_and_concatenation.md` (lists and `::`), `cmm_architecture.md` (memory), `fused_elementwise.md` (tensor loops).

When you change a function, change its row. When you add one, add its row.
