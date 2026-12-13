---
id: FR-COMP-029
title: A project sees only the packages it declares
status: implemented
priority: must
created: 2026-11-18
updated: 2026-12-13
depends_on:
  - FR-COMP-028
related:
  - ADR-0003
  - ADR-0005
  - ADR-0038
  - FR-TOOL-007
verified_by: []
---
# FR-COMP-029 — A project sees only the packages it declares

## Statement
1. **A project.** A build is in a project when the folder it runs in has a `build.ridgun`.
   `stable` always runs `ridgunc` there.
2. **Declared packages only.** In a project an import that is not a module of the project is looked
   for only in these places:
   - the packages that `fn :: dependencies` of `build.ridgun` lists, in the project's
     `.stable/deps` (where `stable deps` puts them);
   - the bundles that `stable deps` copied there.

   Other folders of `.stable/deps`, `~/.omni/lib`, `~/.local/lib/ridgun`, `~/.stable/deps` and the
   folders above the project are not looked into. This is the rule of Cabal: a module is visible
   only when its package is in `build-depends`.
   The list is the value of `dependencies` as `ridgunc` reads any Ridgun file (FR-TOOL-007 point 6,
   ADR-0038). So the list is seen in every layout the language allows.
3. **The forms of an entry.**
   - `"libs"` and `"libs@0.3"` name the package `libs`.
   - A path to a package folder (`"/home/me/libs"`) names the package of the last part of the
     path, and the build looks into that folder.
   - A path to one module file (`"/home/me/libs/src/main/ridgun/lib/str.ridgun"`) makes that module
     visible.
4. **A hidden package is named.** When an import is not found among the declared packages but an
   installed package has the module, the build fails. The message names the package and the
   command to declare it (`stable add <package>`), as GHC does ("member of the hidden package").
   When the module is found only as a loose file outside every declared package, the message gives
   its path.
5. **Outside a project** (no `build.ridgun` in the current folder) every installed package is
   visible, as before: the rule of plain `ghc`.

## Rationale
- When a build looks into every folder of `.stable/deps` and into folders of the home directory, a
  project can build on one machine and fail on another.
- A stale folder left by an old `stable deps` can win over a declared package.
- Two installed packages with a module of the same name are ambiguous (FR-COMP-028) even when the
  project uses only one of them.
- With this rule the build depends on `build.ridgun` and on nothing else.

## Acceptance Criteria
1. **AC-1**: with `util` in `pk1` and `pk2` and `dependencies = ["pk2@1.0"]`, `import util` builds
   and gives the function of `pk2` (no ambiguity: `pk1` is hidden).
2. **AC-2**: with the same file, `import only` (a module of `pk1`) fails with
   `module 'only' is in the package 'pk1', which build.ridgun does not list in its dependencies; add it with 'stable add pk1'`.
3. **AC-3**: `dependencies = ["<path>/pk1"]` makes the modules of that folder visible.
4. **AC-4**: without a `build.ridgun` the same imports resolve as in FR-COMP-028.
5. **AC-5**: the 21 projects of the ecosystem checked on 2026-11-18 (`ridgunc check` of each main
   entry) give the same result as with 1.0.30.

## Not in scope
- `stable deps` does not remove from `.stable/deps` what `build.ridgun` no longer lists. Such a
  folder is hidden, and an import of it says so.
- Outside a project the places are `.stable/deps` of the current folder and of the five above it,
  `~/.omni/lib`, `~/.local/lib/ridgun` and `~/.stable/deps`.

## Deviations of the installed compiler
Checked on 1.1.68, 2026-12-13. The text above is the rule; these are the places where the
compiler does not follow it.
- Not in scope, "the current folder and the five above it": `.stable/deps` is found one to four
  folders above the current one, and not five above.
- Point 2: a bundle `.stable/deps/pkF.ridgunlib` of a package the list does not name is visible
  (`import pkF` builds and runs).
- Point 4, the message: for a module of a package in `~/.omni/lib`, or in `.stable/deps` of the
  folder above, the message is the one for a loose file; it does not name the package or
  `stable add`.
- A list of `dependencies` broken over two lines is not read: nothing is taken as declared, and
  no message says so.

## History
- 1.0.31: this requirement. Before it a build looked into every folder of `.stable/deps`, into
  three folders of the home directory and into one fixed path of the machine the compiler was
  written on.
- A path of one machine was in the list of places outside a project until 1.0.32.
- After 1.1.44 (ADR-0038): the list of `dependencies` is read as any Ridgun file is. Up to 1.1.44
  it was found by the text `fn :: dependencies` and the first `[` and `]` after it, and a list in
  another layout was not seen.
- 2026-12-13: restated as behaviour, one idea per sentence (ADR-0048).
