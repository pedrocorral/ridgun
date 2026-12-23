---
id: TS-COMP-006
title: A module without main builds as a .ridgunlib bundle, stable builds the bundle of a library project, and another program imports it
level: functional
covers: [FR-COMP-006]
status: automated
automated_in:
  - src/test/ridgun/test lib and plugins.ridgun
  - tests/cases/strings/stdlib_imports_outside_project.ridgun
  - tests/runtime/run-cases-as-dependency.sh
---
# TS-COMP-006 — Library bundles (`.ridgunlib`) without `main`

## Preconditions / fixtures
- `bin/ridgunc` and `bin/stable` (the suite takes `target/ridgunc_candidate` and `target/stable_candidate` first when they exist).
- The libraries of the libs repository (`str`, `io.ridgunlib`; the case has the line `uses-libs`).
- A shell: the suite starts the tools with `shell exec` and works in `target/test_lib_work/`, which it removes at the end.
- Run the suite with `bin/stable test` from the repository root. Run the case with `sh tests/run-groups.sh strings`.
- `sh tests/runtime/run-cases-as-dependency.sh [groups]` from the repository root (`RIDGUNC=<path>`); it works in the cache folder of the user and takes long for every group.

## Steps / inputs
| Test file | What it checks |
|---|---|
| `src/test/ridgun/test lib and plugins.ridgun` | Section "FR-COMP-006": `ridgunc build --lib geom_lib.ridgun -o geom_lib` on a module with a type, functions and no `main` ends with status 0 and writes `geom_lib.ridgunlib`; the bundle starts with `-- RIDGUNLIB1`, has the line `-- SELF_HOSTED_COMPILER: ridgunc` and the text `math cube`; no `geom_lib.so` is written; a program that imports `"…/geom_lib.rglib"` builds, runs and gets the right values. Section 4 of the `stable` part: `stable new --lib mathkit`, `stable test`, `stable built lib` write `target/mathkit.ridgunlib` and no `target/libmathkit.so`. Section 6c: `hello_app` imports `mathkit` from `.stable/deps/mathkit.ridgunlib` and `stable check`, `stable built`, `stable run` print the text of the library function. Section 6c-bis: a project with sources named `.rg` and a bundle named `.rglib` in `.stable/deps` checks, builds and runs. Sections 8 and 11: modules of several files and of several modules built with `--lib`, then imported as bundles after their sources are removed. |
| `tests/cases/strings/stdlib_imports_outside_project.ridgun` | `import strlib`, `import io`, `import posix`, `import crypto` resolve for a file that is in no project, and their functions give the right values. |
| `tests/runtime/run-cases-as-dependency.sh` | Every acceptance case that promises an output and has no import, no module of its own, no promised exit status and no libraries: everything but `main` is written as a bundle `.stable/deps/caselib.ridgunlib` (`module :: caselib`) and `main` imports it. The program must print what the case promises. |

## Expected results (map to acceptance criteria)
- FR-COMP-006 AC-1 → partly: `test lib and plugins.ridgun` (the build with `--lib` and no `main` ends with 0; the importing program calls `math cube` and the functions on the type of the library). "All top-level functions and types are kept" is checked for the names the importing program uses and for the text `math cube` in the bundle, not for every declaration. The manifest lines `-- EXPORT_FN:` and `-- EXPORT_TYPE:` are not checked.
- FR-COMP-006 AC-2 → partly: `test lib and plugins.ridgun` proves that `ridgunc build --lib … -o <out>` and `stable built lib` write no `.so`. "`ridgunc build --so` for a Linux target ends with exit status 1" is not proven by a test of this TS (`tests/runtime/run-cli.sh` runs `build --so` on a program with an `idem ::` error, which stops for that error).
- FR-COMP-006 AC-3 → `test lib and plugins.ridgun` (`stable built lib` gives `target/mathkit.ridgunlib`; `hello_app` imports it and runs).
- FR-COMP-006 AC-4 → partly: `test lib and plugins.ridgun` proves that `-o geom_lib` (no extension) writes `geom_lib.ridgunlib`, that `import "…/geom_lib.rglib"` finds `geom_lib.ridgunlib`, and that sources named `.rg` and a bundle named `.rglib` are found. `--lib` without `-o` is not run. The order (`.ridgun` before `.rg`, `.ridgunlib` before `.rglib`) when both files are there is not proven.
- beyond the criteria → `stdlib_imports_outside_project.ridgun` proves point 3 of the Statement for the standard library outside a project. `test lib and plugins.ridgun` proves `stable new --lib` and `stable new -l` (point 2: the files of a library project) and that a bundle keeps a module of several files and its `module ::` name (sections 8 and 11).
- beyond the criteria → `tests/runtime/run-cases-as-dependency.sh` proves the last line of point 3 of the Statement ("importing a library exposes all of its `type`, `fn ::` and `op ::` declarations") for the features of the whole case suite: a function, type or operator works the same when it comes from a bundle in `.stable/deps`. The bundles of the script are written as text; they are not made by `ridgunc build --lib`, so the script does not prove AC-1 or AC-3.

## Not covered here (to avoid duplication)
- `project kind` returning `"both"`, and the default kind when `build.ridgun` does not say it: no test.
- The places of point 3 with the prefix `lib` (`target/lib<name>.ridgunlib`): no test uses them. The tests put bundles at `target/<name>.ridgunlib` and `.stable/deps/<name>.ridgunlib`.
- see TS-COMP-028 for an import that names its package, and TS-COMP-029 for the packages a project sees.
- see TS-COMP-032 and TS-COMP-034 for what a bundle keeps of `arch ::`, `idem ::` and prelude names (`tests/runtime/run-modules.sh`).
- see TS-TOOL-002 for `stable new`, `stable add` and `stable deps`.
