# tests/functional/tooling/ — test specifications

| Path | What | Read when |
|---|---|---|
| `TS-TOOL-001-stable-format.md` | `stable format` rewrites a file, changes nothing on a second run, and puts the clauses of `arch ::` and `idem ::` under their name | Changing the formatter or the `format` command of `stable` |
| `TS-TOOL-002-scaffolding-dependencies-run-and-install.md` | `stable new`, `init`, `add`, `deps`, developer links, `run` (builds only after a change), `built`, `install`, `check`, `test` on projects made by the tests | Changing a built-in command of `stable`, `omni.lock` handling or the stamp of `stable run` |
| `TS-TOOL-003-custom-tasks-and-plugins.md` | Tasks of `build.ridgun` and of plugins run as `stable` commands; an executable plugin is built and run; `stable tasks` and `stable plugins` list them | Changing task lookup, plugin discovery or the command dispatch of `stable` |
| `TS-TOOL-004-editor-syntax-colouring.md` | Functions, operators and variables get different classes in Emacs, gedit and the VS Code scanner | Changing anything in `editors/` or the builtin list of the type checker |
| `TS-TOOL-005-ridgunc-struct.md` | `ridgunc struct` gives the expected order, writes nothing, its output builds on both back ends, `parser.ridgun` in bounded time and memory | Changing `structure.ridgun` or the `struct` command of `ridgunc` |
| `TS-TOOL-006-stable-prompt-line-editing-and-history.md` | On a terminal made by `script`, the `stable>` prompt edits the line, walks the history (500 lines), ignores unknown keys, and gives the terminal back after `exit`, Ctrl-D, Ctrl-C and inside a task | Changing `stable/lineedit.ridgun` or the prompt loop of `stable` |
| `TS-TOOL-007-ridgunc-values-and-stable-reading-through-it.md` | `ridgunc values` gives each value with its bytes and writes only after `-o`; `stable` reads values on the next line, a task under `op ::`, adds a dependency by its bytes, stops on code and on a file that does not parse; a build sees the packages of a list under `idem ::` | FR-TOOL-007, FR-COMP-029 |
| `TS-TOOL-008-stable-asks-the-compiler-and-reads-no-source.md` | `ridgunc modules`, `operations` and `format`: their lines, `-o`, links, a file that does not read; `stable` reaches a source at any depth and imports no stage of the compiler | FR-TOOL-008; changing `stable` or one of the three commands |
