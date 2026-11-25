# tests/functional/ — the TS documents that prove the functional requirements

| Path | What | Read when |
|---|---|---|
| `compiler/INDEX.md` | `TS-COMP-*`: the compiler and the language (the acceptance cases of `tests/cases/`, the scripts of `tests/runtime/`, the unit tests of `src/test/ridgun/`) | A change of the compiler, the runtime or the language |
| `tooling/INDEX.md` | `TS-TOOL-*`: the build tool `stable` (format, new, deps, run, install, tasks, plugins) | A change of `stable` or of the formatter |
| `vm/INDEX.md` | `TS-VM-*`: the builtins of the system layer (files, processes, sockets) | A change of a PAL or of a system builtin |
| `unit/INDEX.md` | `TS-UNIT-*`: unit tests that belong to no single requirement of a domain | A change of the functions they test |
