# docs/requirements/functional/tooling/ — Tooling requirements index

| ID | File | Title | Status |
|---|---|---|---|
| `FR-TOOL-001` | `FR-TOOL-001-canonical-source-code-formatting.md` | Canonical aesthetic source code formatting (`stable format`) | `implemented` |
| `FR-TOOL-002` | `FR-TOOL-002-project-scaffolding-dependencies-and-install.md` | Project scaffolding (`new`/`init`), dependency management (`deps`/`add`), and binary installation (`install`) in `stable` | `implemented` |
| `FR-TOOL-003` | `FR-TOOL-003-extensible-stable-plugins-and-custom-tasks.md` | Extensible `stable` architecture (custom `task` definitions in `build.ridgun`, `plugins`, and open command extensions for frameworks) | `implemented` |
| `FR-TOOL-004` | `FR-TOOL-004-editor-syntax-colouring.md` | Syntax colouring in gedit, Emacs and VS Code tells a function, an operator and a variable apart | `draft` |
| `FR-TOOL-005` | `FR-TOOL-005-ridgunc-struct-proposes-an-order-of-definition.md` | `ridgunc struct` prints a file with its functions in an order of definition, and writes nothing | `implemented` |
| `FR-TOOL-006` | `FR-TOOL-006-stable-prompt-line-editing-and-history.md` | On a terminal, the `stable>` prompt edits the line and Up and Down walk the history | `implemented` |
| `FR-TOOL-007` | `FR-TOOL-007-ridgunc-values-prints-the-values-a-file-declares.md` | `ridgunc values` prints the values a build file declares, read by the parser, each with its place; `stable` takes every value from it | `draft` |
| `FR-TOOL-008` | `FR-TOOL-008-stable-asks-the-compiler-and-reads-no-source.md` | `stable` asks the compiler what a project holds (`ridgunc modules`, `operations`, `format`) and reads no source itself | `draft` |
| `FR-TOOL-009` | `FR-TOOL-009-stable-test-runs-first-what-failed-or-is-new.md` | `stable test` runs first the suites that failed last time and the new ones | `draft` |
