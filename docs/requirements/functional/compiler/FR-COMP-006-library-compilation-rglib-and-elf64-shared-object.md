---
id: FR-COMP-006
title: Library Compilation (.ridgunlib Package Bundles) Without Requiring main
status: implemented
priority: must
created: 2026-10-21
updated: 2026-12-13
depends_on:
  - FR-COMP-004
  - FR-COMP-005
related:
  - ADR-0001
  - ADR-0010
  - ADR-0016
verified_by: []
---
# FR-COMP-006 — Library Compilation (`.ridgunlib` Package Bundles) Without Requiring `main`

## Statement
The `ridgunc` compiler and the `stable` project manager compile Ridgun modules and projects as
reusable libraries, in addition to standalone executables. A library is its `.ridgunlib`.

1. **Library Compilation Mode in `ridgunc` (`ridgunc build --lib <input.ridgun> [-o <out>]`)**:
   - `ridgunc build --lib <input.ridgun> [-o <output>]` compiles a Ridgun module as a library.
     The module needs no `fn :: main => ()` entry point.
   - The library keeps **all top-level functions and operators (`fn ::`, `op ::`) and all type
     definitions (`type`, `expand type`)** of the module, whether the module itself uses them or
     not. A program that imports the library can call every function and every record accessor
     of the module: none is left out. What an `opaque type` keeps to its module stays private
     to it (its constructors, its fields, `with`, `expand type`: FR-COMP-025).
   - The output depends on the extension of the output path (or on the default when `-o` is
     omitted):
     - With `-o <path>.ridgunlib` (or the default `<stem>.ridgunlib`): writes a self-contained
       **Ridgun Library Bundle (`.ridgunlib`)**, checked before it is written. The bundle is
       `-- RIDGUNLIB2`: each file of the library once, as written, with its imports (ADR-0036
       point 2). A bundle of `-- RIDGUNLIB1` and a `.rglib` are still read.
     - With `-o <path>.so` (or `build --so`) for a Linux target: stops with a message that names
       ADR-0016 and writes nothing.
     - When `stable built lib` (or `stable build lib` / `project kind = "lib"` in
       `build.ridgun`) is executed, `stable` writes `target/<project_name>.ridgunlib`.

2. **Project Kind & Library Packaging in `build.ridgun` (`project kind`)**:
   - `build.ridgun` may declare `fn :: project kind => String` (or `project_kind`) that returns
     `"lib"`, `"app"`, or `"both"`. The default is `"app"` when
     `src/main/ridgun/<target>/main.ridgun` exists, and `"lib"` when only
     `src/main/ridgun/lib/*.ridgun` exists.
   - `stable new --lib <name>` (or `stable new lib <name>`) scaffolds a library project
     (`project kind = "lib"`, `src/main/ridgun/lib/<name>.ridgun`,
     `src/test/ridgun/test <name>.ridgun`).
   - `stable built lib` (or `stable built` when `project kind` is `"lib"` or `"both"`) bundles
     all modules in `src/main/ridgun/lib/*.ridgun` into `target/<name>.ridgunlib`.

3. **Importing `.ridgunlib` and Library Packages Across Projects**:
   - When a Ridgun source file writes `import <libname>`, the module is searched for in the
     places below. (The order and the folders are those of FR-COMP-028 points 1 and 2, which
     came later and govern; this list is the first one.)
     1. `<current_dir>/<libname>.ridgun` and `src/main/ridgun/lib/<libname>.ridgun`
     2. `target/<libname>.ridgunlib` and `.stable/deps/*/target/<libname>.ridgunlib`: the
        name `stable built lib` gives the bundle (point 1, AC-3; checked on 1.1.68)
     3. `.stable/deps/*/src/main/ridgun/lib/<libname>.ridgun`
   - An import may name its package (`import pk.db.mod`), and a bare import found in two
     packages is an error: FR-COMP-028.
   - Importing a library gives the consumer project all of its `type`, `expand type`, `fn ::`,
     and `op ::` declarations. So the consumer can even extend its types further with
     `expand type` (`FR-COMP-005`), except an opaque type (FR-COMP-025).

## Rationale
Applications such as web frameworks, database drivers, HTTP routers, and numeric/tensor toolkits
must be distributable and compilable as libraries without a dummy `main` entrypoint. They are
Ridgun-native `.ridgunlib` bundles, which keep polymorphic types, `expand type`, and mixfix
operators.

## Acceptance Criteria
1. **AC-1 (`ridgunc build --lib` Without `main`)**: A `.ridgun` module with no `main` function
   compiles cleanly via `ridgunc build --lib <file.ridgun> -o <out.ridgunlib>`. All its
   top-level functions and types are kept: none is left out because nothing uses it.
2. **AC-2 (No Linux shared object, ADR-0016)**: `ridgunc build --lib <file.ridgun> -o <out>`
   and `stable built lib` write no `.so`; `ridgunc build --so` for a Linux target ends with exit
   status 1.
3. **AC-3 (`stable built lib` & `project kind = "lib"`)**: Running `stable built lib` produces
   `target/<name>.ridgunlib`, and another Ridgun program can `import` and call functions/types
   from the compiled library.
4. **AC-4 (File names, ADR-0010)**: `ridgunc build --lib <file.ridgun>` without `-o` writes
   `<file>.ridgunlib`. Imports find a source file as `.ridgun`, then `.rg`, and a bundle as
   `.ridgunlib`, then `.rglib`, in each place they look. An import that names its file
   (`import "io.rglib"`) finds it under either name.

## History
- 2026-11-17 (ADR-0016): the Linux ELF64 `.so` output was removed. It could not be loaded and
  exported nothing. A library is its `.ridgunlib`.
- 1.1.40 (ADR-0036 point 2): the bundle is `-- RIDGUNLIB2`. Up to 1.1.39 it held a header and
  the resolved source of the module, with all internal `import` statements expanded and
  type-checked, plus comments that listed the exported symbols and types (`-- RIDGUNLIB1`,
  `-- EXPORT_FN:`, `-- EXPORT_TYPE:`).
- 2026-12-13: restated as behaviour (ADR-0048). The names of the source files of the compiler
  and of `stable` left the Statement; "public roots" of the call graph and "tree-shaking" became
  what a program that imports the library can call.
- 2026-12-13: compared with FR-COMP-025 and FR-COMP-028. Point 3 named the bundle
  `lib<libname>.ridgunlib`; point 1, AC-3 and FR-COMP-028 AC-4 name it `<libname>.ridgunlib`, and
  that is the file found. Points 1 and 3 now say that an opaque type keeps what FR-COMP-025
  gives it.
