---
id: TS-COMP-029
title: In a project an import finds only the packages that build.ridgun declares, and a hidden package is named with the command that declares it
level: functional
covers: [FR-COMP-029]
status: automated
automated_in:
  - src/test/ridgun/test lib and plugins.ridgun
---
# TS-COMP-029 — A project sees only the packages it declares

## Preconditions / fixtures
- `bin/ridgunc` (the suite takes `target/ridgunc_candidate` first when it exists).
- `test lib and plugins.ridgun` is a program of `src/test/ridgun/`; `bin/stable test` builds and runs it from the repository root.
- The section "FR-COMP-029" uses the folder of the section "FR-COMP-028" (`target/test_lib_work/amb/`, packages `pk1`, `pk2`, `pk3` in `.stable/deps`) and writes a `build.ridgun` into it. It removes the `build.ridgun` at the end.

## Steps / inputs
| Test file | What it checks |
|---|---|
| `src/test/ridgun/test lib and plugins.ridgun` | With `dependencies = ["pk2@1.0"]`: the program with `import util` builds and prints `2`. The program with `import only` (a module of `pk1`) does not build; the output has `module 'only' is in the package 'pk1', which build.ridgun does not list in its dependencies` and `stable add pk1`. With `dependencies = ["<absolute path>/.stable/deps/pk1"]`: the same program builds and prints `3`. Before the `build.ridgun` is written (section "FR-COMP-028"), the same folder gives the ambiguity error for `import util` and finds `import only`. |

## Expected results (map to acceptance criteria)
- FR-COMP-029 AC-1 → `test lib and plugins.ridgun` (`import util` gives the function of `pk2`; before, without `build.ridgun`, the same import was ambiguous).
- FR-COMP-029 AC-2 → `test lib and plugins.ridgun`. The two parts of the message are checked as two texts; the words between them (`; add it with '`) are not.
- FR-COMP-029 AC-3 → `test lib and plugins.ridgun` (a dependency written as the path of the package folder).
- FR-COMP-029 AC-4 → `test lib and plugins.ridgun`, by the order of its sections: the folder without `build.ridgun` resolves the imports as FR-COMP-028 says (see TS-COMP-028).
- FR-COMP-029 AC-5 → not proven by an automated test of this TS. It is a check of 21 projects of other repositories, made by hand on 2026-11-18.

## Not covered here (to avoid duplication)
- Point 3, an entry that is the path of one module file: no test.
- Point 4, a module found only as a loose file outside every declared package (the message gives its path): no test.
- Point 2 and "Not in scope": that `~/.omni/lib`, `~/.local/lib/ridgun`, `~/.stable/deps` and the folders above a project are not looked into: no test (the suite does not change `HOME`).
- see TS-TOOL-002 for `stable add` and `stable deps`, which fill `.stable/deps` and `dependencies`.
