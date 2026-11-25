# docs/compiler/closing/ — the reports that closed the findings

The reports of the six passes that closed the items of `docs/compiler/FINDINGS.md` on 2026-11-23: for each item the verdict, the functions that changed, and the evidence or the test. They say what was true on that day; the state of an item now is in `FINDINGS.md`.

| Path | What | Read when |
|---|---|---|
| `backends.md` | Items A18-A26, A36, C4, C5, D4, D5, D8: the back ends | Asking why a function of a back end (LLVM, x86-64, ARM64, WebAssembly, the writers of executables) changed on that day, or what stands for its test |
| `compiler-a.md` | Items of `compiler.ridgun`, first part: what was wrong in the code it gives, with the test file of each | Asking why the lowering changed, or looking for the test of one of these items |
| `compiler-b.md` | Items B9 to B16 of `compiler.ridgun`: time and memory of the lowering, with how the cost grows before and after | Working on the cost of the lowering of long blocks, many fields, many functions or `arch ::` code |
| `parser.md` | Items A17, B2 to B8, D6: the parser, with how it was checked that the program tree is the same | Changing the walks of `parser.ridgun` that these items made faster |
| `tools.md` | Items A30, A31, A32, B21, D7 (`stable`), A34 (`host triple`), A35, C6: the build tool, the command line, the formatter | Changing `stable`, the commands of `ridgunc` or the formatter where these items touched them |
| `typecheck.md` | Items A14, A15, B17 to B20, C3, D3, D1: the type checker, the analyzer, the lexer, `ast` | Changing the functions of these four files that the items touched |
