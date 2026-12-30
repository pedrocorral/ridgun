---
id: TS-COMP-028
title: An import found in two packages stops the build and names both; an import with the package first, or with a path, names one module
level: functional
covers: [FR-COMP-028]
status: automated
automated_in:
  - tests/cases/names/a_module_is_named_whole_when_its_first_word_names_none.ridgun
  - tests/cases/syntax/an_import_that_reaches_no_module_is_said_at_its_line.ridgun
  - src/test/ridgun/test lib and plugins.ridgun
  - tests/runtime/run-modules.sh
---
# TS-COMP-028 — An import may name its package; an import in two packages is an error

## Preconditions / fixtures
- `bin/ridgunc` (the suite takes `target/ridgunc_candidate` first when it exists; the script takes `RIDGUNC`).
- `test lib and plugins.ridgun` is a program of `src/test/ridgun/`; `bin/stable test` builds and runs it from the repository root. Its section "FR-COMP-028" makes the folder `target/test_lib_work/amb/` with three packages in `.stable/deps`: `pk1` (modules `util`, `only`), `pk2` (module `util`), `pk3` (the bundle `target/bundled.ridgunlib`). The folder has no `build.ridgun` in this section, so every package is visible.
- `sh tests/runtime/run-modules.sh` from the repository root.

## Steps / inputs
| Test file | What it checks |
|---|---|
| `src/test/ridgun/test lib and plugins.ridgun` | `import util` with `util` in `pk1` and `pk2`: the build ends with a status that is not 0 and the output has `import 'util' is ambiguous: the packages 'pk1' and 'pk2' both have it` and `import pk1.util`. A program with `import pk2.util`, `import only` and `import pk3.bundled as b` builds and prints `237`: `answer` of `pk2` (2), `lonely` of `pk1` (3), `b.packed` of the bundle (7). |
| `tests/runtime/run-modules.sh` | `export_of_a_module_in_a_folder`: `import web/router` finds `web/router.ridgun` of the project. `two_files_of_one_name_in_two_folders_are_two_modules`: `import px2/db` and `import vk/db` name two files. `an_import_is_looked_for_from_the_folder_of_the_file_that_writes_it` and `an_import_is_looked_for_from_the_folder_of_its_file_from_another_entry`: `import str` in `lib/sk/base/slug.ridgun` reads its sibling `str.ridgun`, not the package `str`, from either entry (1.1.67 read the package, FINDINGS A181). `importing_a_bundle_gives_the_module_it_is_named_after`, `the_names_of_a_file_of_another_module_stay_inside_the_bundle`, `a_bundle_writes_each_file_at_one_path_and_its_own_file_first`: `import tkit` gives `shout` and not `bang`, and the bundle starts with its own file and has no `..` (FINDINGS A180). |
| `syntax/an_import_that_reaches_no_module_is_said_at_its_line` | errors, context | An import of a module the project and its libraries do not have is a visibility error at the import line, held by no function (ADR-0042 point 3; up to 1.1.57 "in function 'import'") |

## Expected results (map to acceptance criteria)
- FR-COMP-028 AC-1 → `test lib and plugins.ridgun`. The two parts of the message are checked as two texts; the words between them (`; write the package first, as in '`) are not.
- FR-COMP-028 AC-2 → partly: `test lib and plugins.ridgun` proves `import pk2.util` (the function of `pk2`). `import pk1.util` and the form with slashes for a package are not run.
- FR-COMP-028 AC-3 → `test lib and plugins.ridgun` (`import only`, a module of `pk1` alone).
- FR-COMP-028 AC-4 → `test lib and plugins.ridgun` (`import pk3.bundled as b`, `b.packed`).
- FR-COMP-028 AC-5 → partly: `run-modules.sh` proves a path with a slash and one folder (`import web/router`). The form with dots and two folders (`import lib.db.paquete`) is not in a test.

## Not covered here (to avoid duplication)
- Point 2, the places inside a package other than `src/main/ridgun/lib/` and `target/` (`target/bundles/`, the package folder itself, `src/main/ridgun/`), and packages of `~/.omni/lib`: no test.
- Point 4: a module of the project before a package of the same name, a package folder named as the module, the same package in two places: no test.
- see TS-COMP-029 for the same folder with a `build.ridgun` (only the declared packages are seen).
- see TS-COMP-032 for the other cases of `run-modules.sh` and TS-COMP-012 for qualified names.
