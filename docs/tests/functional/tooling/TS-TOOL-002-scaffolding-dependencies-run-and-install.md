---
id: TS-TOOL-002
title: stable new and init make a project that checks and tests; deps and add take packages by name from omni.lock; run builds only after a change; install puts the binary in place
level: functional
covers: [FR-TOOL-002]
status: automated
automated_in:
  - src/test/ridgun/test lib and plugins.ridgun
  - tests/runtime/run-stable.sh
  - tests/toolchain/stable_deps_keeps_sources.sh
  - tests/toolchain/stable_dev_links.sh
  - tests/toolchain/stable_run_rebuilds.sh
---
# TS-TOOL-002 — Project scaffolding, dependencies, `stable run` and `stable install`

FR-TOOL-002 writes its criteria as AC1 to AC8 (in the order AC1, AC2, AC4, AC6, AC7, AC5, AC3, AC8).

## Preconditions / fixtures
- `bin/stable` and `bin/ridgunc` (the suite takes `target/stable_candidate` and `target/ridgunc_candidate` first when they exist; `run-stable.sh` takes `STABLE` and `RIDGUNC` and puts copies of both first in `PATH`).
- `test lib and plugins.ridgun` is a program of `src/test/ridgun/`; `bin/stable test` builds and runs it from the repository root. It works in `target/test_lib_work/`. An `omni.lock` written by the test stands in for `omni install`.
- `sh tests/runtime/run-stable.sh` from the repository root.
- The three scripts of `tests/toolchain/` take the `stable` binary and a work folder: `bash tests/toolchain/<script>.sh <stable> <dir>`. The runner `tests/run.ridgun` starts them as toolchain checks 12, 13 and 14. `stable_dev_links.sh` sets `HOME` to a folder of its own.

## Steps / inputs
| Test file | What it checks |
|---|---|
| `src/test/ridgun/test lib and plugins.ridgun` | `stable new hello_app` makes `build.ridgun`, `src/main/ridgun/hello_app/main.ridgun`, `src/test/ridgun/test.ridgun`, `src/test/ridgun/test main.ridgun` and `.gitattributes`; a second `stable new hello_app` ends with 1 and says the project exists. In the new project `stable check` (0 errors), `stable test` (1/1 passed), `stable clean`, `stable built` (the binary `target/hello_app`) and `stable run` (`Hello from hello_app!`) end with 0. `stable init` in an empty folder writes `build.ridgun` and keeps a `.gitattributes` that was there; a second `stable init` says `build.ridgun already exists`. `stable new -l` and `stable new --lib` make a library project. `stable add ../mathkit` fails and leaves `build.ridgun` as it was; `stable add mathkit` writes `dependencies =  ["mathkit"]` and puts `mathkit.ridgunlib` in `.stable/deps/`; `stable deps` says the dependencies are synchronized; the program then imports `mathkit` and runs. A project with two programs: `stable built beta` builds `beta` alone, `stable run` builds and runs `alpha`, `stable run beta` runs `beta`. `stable check` on a type error and `stable test` on a failing suite end with 1. `stable install alpha` with another `HOME` writes `$HOME/.local/bin/alpha` and `bin/alpha`. Also `stable version`, `--version`, `-v`, `help`, and a session on standard input (`info`, `reload`, `tasks`, `exit`). |
| `tests/runtime/run-stable.sh` | On a project of `stable new`: `stable run` after `stable build` does not build again; after a change of a source it builds again. `stable check` reports a source two folders down with a type error. `stable add` of a library of `omni.lock` changes the one `dependencies` clause of a `build.ridgun` written with `idem ::` headers, and writes the declaration with real line ends when there is none; `stable deps` reads it. The test binaries go to the `target dir` of `build.ridgun`. `stable help` lists every command and flag; `stable build --target` alone says the target is missing. |
| `tests/toolchain/stable_run_rebuilds.sh` | `stable run` in a project with no `target/` builds and prints `uno`; after the source is written again at once, it prints `Building` and `dos`; a third run prints `dos` and no `Building`. |
| `tests/toolchain/stable_deps_keeps_sources.sh` | A package folder with two modules and no bundle, named in `omni.lock`: after `stable deps` the modules are under `.stable/deps/pkg/src/main/ridgun/lib/`, the project's `src/` has its one file, and `stable run` of a program that imports `pkg` prints `42`. |
| `tests/toolchain/stable_dev_links.sh` | With no link, `stable deps` of a name that `omni.lock` does not have fails and `~/.stable/dev-links` does not exist. After `stable dev link pkg <folder>`, `stable deps` prints `Developer link`, copies the folder to `.stable/deps/pkg/` and leaves `dependencies` as it was. Refused: a link whose `build.ridgun` names another project, a path as the name, a folder with `$(…)` in its name (the command in it does not run). A link file written by hand with a folder that does not exist makes `stable deps` fail. After `stable dev unlink pkg`, `stable deps` fails again. |

## Expected results (map to acceptance criteria)
- FR-TOOL-002 AC1 → `test lib and plugins.ridgun` (`stable new hello_app`, then `stable check` and `stable test`), `run-stable.sh` (`stable new demo`, build, run, check). The test file the suite looks for is `src/test/ridgun/test main.ridgun`; the requirement names `test_main.ridgun`. `.gitignore` is not checked.
- FR-TOOL-002 AC2 → `test lib and plugins.ridgun` (`stable add mathkit`, `stable deps`, then `import mathkit` resolves from `.stable/deps/`), `run-stable.sh` (`stable add gadget`, a library file), `stable_deps_keeps_sources.sh` (a package folder).
- FR-TOOL-002 AC4 → partly: `test lib and plugins.ridgun` proves that `stable add` refuses a path (`../mathkit`). `stable_dev_links.sh` proves that `stable deps` fails for a name that is not in `omni.lock` (there is no `omni.lock`; the message is not checked). A URL, a lock entry with the version `local`, a version other than the locked one, the text `omni install <name>` in the message, and "never runs git" are not proven.
- FR-TOOL-002 AC6 → `stable_run_rebuilds.sh` (the three runs; the second source is written right after the first run, without a wait), `run-stable.sh` (run after build, run after a change).
- FR-TOOL-002 AC7 → `stable_deps_keeps_sources.sh`.
- FR-TOOL-002 AC5 → `stable_dev_links.sh`. "After `stable dev unlink` the name resolves through `omni.lock` again" is seen as: `stable deps` fails again, because the script has no `omni.lock`. A link whose package is not a name is proven with `../pkg`.
- FR-TOOL-002 AC3 → partly: `test lib and plugins.ridgun` proves that `stable install alpha` writes `~/.local/bin/alpha` and `bin/alpha`. The mode `0755` and the ELF64 format of the file are not checked, and the installed file is not run.
- FR-TOOL-002 AC8 → not proven by an automated test of this TS. No test runs `stable.exe` under Wine.

## Not covered here (to avoid duplication)
- Point 4 of the Statement ("no shell"): no test checks that `stable` starts nothing through `/bin/sh`. `run-stable.sh` checks one effect of it (`RIDGUN_CPU=2` reaches the second run of a suite); that check belongs to TS-COMP-034.
- `stable dev links` (the list of links): no test.
- The stamp file `<binary>.stamp` and what it hashes (bundles, `omni.lock`, the compiler binary): the tests change a source only.
- see TS-COMP-006 for `stable built lib` and library projects, TS-COMP-029 for which packages a build sees, TS-TOOL-001 for `stable format`, TS-TOOL-003 for tasks and plugins.
- see TS-COMP-034 for the checks of `run-stable.sh` on `stable test` and `arch ::` functions.
