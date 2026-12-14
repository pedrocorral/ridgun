# src/main/ridgun/lib/front/meaning/files.ridgun: function reference

The search was moved from `front/meaning/modules.ridgun` in 1.1.68.61 (08 step 2b, TASK-0187), unchanged: its rows were those of `parser.md`, which covers `modules.ridgun`; their lines are those of this file. The graph of files of 04 stage 3a (`files` and the functions after `is bundle path`) is new in 1.1.68.61; a bundle is not opened by it (ASSUMPTIONS A43).

Where the file an import names is (04 stage 3a; FR-COMP-028, FR-COMP-029, ADR-0030 point 6): one ordered search over a world the driver gives (`RgWorld`), so the stage does no I/O. The old loader (`modules.ridgun`) and the graph of files of stage 3a both ask it: one home for the rule of the search.

| Function | Line | What it does | Notes |
|---|---|---|---|
| `is prelude spec` | 31 | True for `prelude`: `import prelude` names the prelude, which every program has already (FR-COMP-024), so it reads no file and does nothing. | Up to 1.1.22 this was `is core compiler mod`, a fixed list of the names of the files of the compiler, whose text was put into the root of the program; ADR-0027 ended it. |
| `ends with ext` | 34 | True when the string is longer than the extension and ends with it. | |
| `ext of` | 37 | The first extension of the list that the string ends with, or "". | |
| `library exts` | 43 | Gives `[".ridgunlib", ".rglib"]`. | |
| `source exts` | 51 | Gives `[".ridgun", ".rg"]`. | |
| `module exts` | 54 | The library extensions, then the source extensions. | |
| `strip ext len` | 57 | Cuts the length of the extension from the end of the string; an empty extension changes nothing. | |
| `strip module ext` | 62 | The path without its source or library extension. | |
| `has module ext` | 65 | True when the spec ends with a source or library extension. | |
| `is library spec` | 68 | True when the spec ends with a library extension. | |
| `stem with exts` | 71 | One stem with each extension. | Waits: `[s + e] :: (rec)`. |
| `with exts` | 77 | Every stem with every extension, stem by stem: a nearer place wins over a farther one and, in one place, the first extension of the list wins. | Waits: `(paths of one stem) :: (rec)`. Depth = number of stems. |
| `dep subdir paths` | 81 | For each package folder `d` under `deps_base`: a library spec gives `d/target/bundles`, `d/target`, `d` with the library extensions; any other spec gives those and `d/src/main/ridgun/lib`, `d/src/main/ridgun`, `d/src/main/ridgun/spec/lib` with the source extensions. | Waits: several `::` joins after the recursive call. Depth = number of package folders. 6 or 12 paths for each package. |
| `norm spec path` | 90 | A spec with a module extension stays. Else each `.` becomes `/` (`pk.db.mod` gives `pk/db/mod`). | |
| `last slash idx` | 96 | Index of the last `/` from `pos`; gives `last_s` when there is none. | |
| `mod name after slash` | 102 | The text after index `sl`, or the whole text when `sl < 0`. | |
| `mod name of spec` | 107 | The module name of a spec: without its extension, dots read as slashes, the part after the last `/`. | |
| `RgWorld`, `rg world` | 124 | What the loader reads (04 stage 3: the driver gives the reading, this stage does no I/O): a reader of files ("" when there is none), a lister of folders, the working folder, the home folder, whether the working folder has a `build.ridgun`, and the entries of its `dependencies` (`declared entries in`, once a load). `rg world` makes it from a reader, a lister, the two folders and the text of `build.ridgun`. | The driver makes it from the disk (`disk world`, driver/pipeline); a test makes it from texts in memory (TS-COMP-054). Up to 1.1.68.29 the loader read the disk, the environment and the working folder itself (`project build file` and `declared entries`, `idem ::`; `resolve parser home dir`; `sys getcwd` in `path key`). Not chosen: a reader for each kind of read passed to each function, which is the same record spread over many parameters. |
| `world read`, `world list`, `world cwd`, `world home` | 127 | The reader, the lister and the two folders of a world. | |
| `in project` | 145 | True when the working folder of the world has a `build.ridgun`. | A field of the world. Used by many functions of this section. |
| `entry package name` | 148 | The part of an entry after its last `/`. | |
| `find sub` | 151 | Index of the first place at or after `pos` where `sub` is in `s`; -1 when there is none or `pos < 0`. | One `str slice` and one comparison for each position. |
| `package name cut` | 158 | The text before index `at`, or the whole text when `at < 0`. | |
| `package name of` | 163 | The entry without the version after `@`. | |
| `declared entries in` | 168 | The entries of `dependencies` as the parser reads the text (`file values`, `file value named`, `literal texts`), each without the version after `@`. | Up to 1.1.44 it found the text `fn :: dependencies` and the first `[` and `]` after it (FINDINGS E33). |
| `declared entries` | 171 | The entries of `dependencies` of `build.ridgun`, from the world. | Found once a load, when the world is made (`rg world`). |
| `declared packages` | 177 | The names of the declared packages. An entry of `dependencies` is a name (`"libs"`, `"libs@0.3"`) or a path to a package folder or to one module file; the name is the last part of the path. | Reads and scans `build.ridgun` at each call. |
| `visible package` | 181 | `[name]` when the build may see the package folder `name`, else []. | Two fields of the world; in a project one search of the declared names. |
| `first slash idx` | 187 | Index of the first `/` from `pos`, or -1. | |
| `qualified dep paths at` | 193 | No `/` in the spec: []. Else `dep subdir paths` for the package before the first `/` (when `visible package` lets it) and the module after it. | |
| `qualified dep paths` | 200 | `import pk.db.mod`: the paths of the module `db/mod` of the package in the folder `pk`, where a package keeps its modules (its bundles and its sources). | |
| `spec root dir` | 204 | Unclear: gives `ident mod prefix slice base sl`, where `base` is the spec without its extension and `sl` the index of its first `/`. `ident mod prefix slice` is declared outside this range. | |
| `spec root dir fallback` | 210 | `spec root dir`, or the spec without its extension when that is "" (1.1.12 joins `spec root dir or strip`). | |
| `package folders` | 216 | The package folders of a place the build may look into: in a project the declared packages, else the entries of `base` (`world list`). | Two fields of the world in a project, or a listing of the folder. |
| `all deps base paths` | 221 | For each base folder: `base/spec` with the extensions; the package named as the root of the spec; for a spec that is not a library, the qualified paths; then every package folder of the base. | Waits: several `::` joins after the recursive call. `package folders base` runs for each base (a directory listing, or a read of `build.ridgun`). The list can be long: 12 paths for each package of each base. |
| `all deps places` | 230 | Every place a package can be installed in (the only places outside a project): `.stable/deps` in the current folder, in `pdir` and in up to four folders above it, `.omni/lib`, `.local/lib/ridgun` and `.stable/deps` in the home folder of the world (`world home`). | 9 places. |
| `stdlib deps bases` | 235 | In a project: `[".stable/deps"]`. Else `all deps places`. | |
| `entry folder at` | 240 | "." when the index of the slash is `<= 0`; else the text before it. | |
| `entry folder` | 245 | The part of an entry before its last `/`. | |
| `entry path paths` | 248 | An entry without `/` gives nothing. An entry that is a module file gives that file when its name without extension is the spec. A folder entry gives `dep subdir paths` and `qualified dep paths` for it. | Waits: `[e] :: (rec)` and joins after the recursive call. Depth = number of entries. |
| `declared path paths` | 258 | Where a module is when its package was declared by path: inside the folder named, or the file named itself. Outside a project: []. | |
| `try read candidate` | 269 | Reads each path in order through the world (`world read`). Gives the first path whose text is not empty, written once (`normal path`: no `.` or `..` part; up to 1.1.67 as the candidate was written, FINDINGS A180), with its text, or ("", ""). The one reader of candidates: the loader of libraries needs the file and its text (ADR-0030 point 6, 1.1.39), and `try read candidate paths` and `try find candidate path` take one of the two from it. | One file read for each path tried. |
| `found path` | 275 | The path of a (path, text) that a finder gave. |  |
| `found text` | 278 | The text of a (path, text) that a finder gave. |  |
| `rglib bundle candidates` | 281 | The places of the bundle or module of a package that a spec names. A library spec: local places first (the stem, `pdir`, `target/bundles`, `build`, `target`, `dist`, `lib`), then the packages. Another spec: the packages, then the local places. (Up to 1.1.38 `resolve rglib bundle raw`, which read them.) |  |
| `find rglib bundle` | 293 | A bundle or a module of a package: `try read candidate` over `rglib bundle candidates`, with the spec as written, then after `norm spec path`; ("", "") for `import prelude`. | One file read for each place tried. |
| `with folder entries` | 304 | Each stem, followed by the same stem with `/mod`: the entry file of a module folder at that place (1.1.17, FR-COMP-012 AC-8). | |
| `local rg candidate paths` | 311 | The paths where a local source module can be: 12 stems (`pdir/spec`, `pdir/spec/lib`, one, two and three folders up, `../lib`, `../../main/ridgun/lib`, `../../main/ridgun`, `src/main/ridgun/lib`, `src/main/ridgun`, `src/main/ridgun/spec/lib`, `spec`), each followed by its `/mod` (`with folder entries`, 1.1.17; up to 1.1.16 only `pdir/spec/mod`), each with the source extensions. An import that names its file with a source extension finds it under either name; a library extension is left as it is. | 48 paths. |
| `find local rg module` | 318 | A module of the project: the first candidate path that has a text (`local rg candidate paths`), with the spec as written, then after `norm spec path`; its path and its text, or ("", ""). 1.1.39 joins `read local rg module raw`, `find local rg module raw` and the two fallbacks. | Up to 96 file reads on a miss. |
| `rglib dir of` | 323 | The folder part of a path (up to its last `/`); "." when the path has no `/`. | Walk of the path, character by character. |
| `try find candidate path` | 330 | The path of `try read candidate`. | Reads the whole file to know that it is there. |
| `has same dir rglib` | 333 | True when a library bundle of the spec is in `pdir`. | Reads the whole bundle to give a Bool. |
| `file folder` | 340 | The folder of a file: the folder of its path (`rglib dir of`). The imports of the program and of every file an import finds are looked for from it (ADR-0030 point 6). Up to 1.1.67 a file found by an import used `child pdir for spec`, the folder of its importer joined with the folder part of the spec, which is not the file's own folder when the file is found under `lib/` (FINDINGS A181). | |
| `hidden qualified package` | 344 | `import pk.mod` where the folder `pk` of `.stable/deps` has the module: gives `pk`, else "". | File reads through `try find candidate path`. |
| `hidden message for` | 350 | With a package: "module ... is in the package ..., which build.ridgun does not list in its dependencies; add it with 'stable add ...'". Without a package and without a path: "". With a path only: "module ... was found at ..., outside the dependencies of build.ridgun; ...". | |
| `packages with module` | 357 | The package folders of a base that have the module. | Tail call; appends to an accumulator. One path search (file reads) for each package folder. |
| `undeclared entries` | 363 | The entries that are not in the declared set. | Waits: `[e] :: (rec)`. One search of the set for each entry (`hidden message scan` makes the set with `name set of`). |
| `every place paths` | 369 | For each place: `place/spec` with the module extensions, then the paths in every folder of the place. | Waits: joins after the recursive call. One `list dir` for each place. |
| `hidden message scan` | 374 | Looks for the module in the folders of `.stable/deps` that are not declared, and in every install place. Gives the message of `hidden message for`. | A directory listing of `.stable/deps` and of each of the 9 places; file reads for every candidate path. Runs only when an import is not found. |
| `hidden message of` | 378 | When the spec names its package first and that folder has the module: the message for that package. Else `hidden message scan`. | Calls `hidden qualified package` twice with the same arguments (the files are read twice). |
| `hidden import message` | 386 | For an import a project cannot see: the message that says where the module is (GHC: "it is a member of the hidden package ..."), or "" when it is nowhere. Outside a project and for `import prelude`: "". | |
| `ambiguous import message` | 392 | "import ... is ambiguous: the packages 'a' and 'b' both have it; write the package first, as in 'import a.spec'". With fewer than two names: "import ... is ambiguous". | |
| `ambiguous in bases` | 397 | For each base: when the module is found directly, in the package named as its root, or by its qualified path, gives [] (not ambiguous). Else lists the package folders that have it and decides with alternatives on that list: none tries the other bases, one gives [], two or more are given (1.1.12 joins `ambiguous in base`). | Up to three path searches for each base, then one search for each package folder; each search reads files. |
| `ambiguous import packages` | 418 | The packages that have the module of an import written without its package, when there are two or more. `import prelude` gives []. | |
| `path key` | 430 | The key of a file: its path made absolute from the working folder of the world (`world cwd`), then `normal path`. One file is one key whether it was found by a path from the working folder or by one from the folder of the program. | Up to 1.1.68.29 it asked the process for its working folder (`sys getcwd`) at each call. |
| `normal path` | 435 | A path without its `.` and `..` parts and with `//` made one. |  |
| `path lead` | 438 | "/" for an absolute path, else "". |  |
| `path parts` | 443 | The parts of a path between its `/`. | Appends to an accumulator. |
| `kept path parts` | 450 | The parts kept, the last first: `.` and empty parts go, `..` takes away the part before it (`path part up`). | Tail call. |
| `path part up` | 457 | `..` over the parts kept: the last part goes; with none, or a `..` last, the `..` is kept. |  |
| `joined path` | 463 | The parts joined with `/`. |  |
| `find import file` | 472 | The file of an import: in the project (`find project file`), else in the packages (`find package file`). |  |
| `find project file` | 478 | The file of an import in the project: a bundle beside the importer, else a module of the project. |  |
| `find package file` | 486 | The file of an import in the packages (FR-COMP-028 points 2 and 3). |  |
| `from a library` | 489 | A found file of a library route. |  |
| `find rglib in package` | 492 | No two packages have the module: `find rglib bundle`. Else ("", ""): the import is ambiguous, said by `append rglib not found`. |  |
| `not found message` | 497 | The error of an import found nowhere: the two packages that have it, else the one that hides it, else "". |  |
| `is bundle path` | 503 | True for a path with the extension of a library (`library exts`). |  |
| `files` | 524 | The files of a program: the prelude (file 0, its text given by the driver), the entry (file 1, read by the driver), then each file in the order it is first reached; each read to S once (`closure from`, common/graph). The diagnostics of S of each file, then those of its imports. | The files and the imports, times the logarithm of the files (the set of keys seen). |
| `load found` | 528 | One file: read to S (`surface of`) as the file of its number, and each of its imports looked for from the folder of the file. |  |
| `imports of` | 534 | The imports of the items of a file, in order; every other kind of item gives none. | Names every kind of item. |
| `import of` | 545 | One import: `import prelude` adds no edge; else the file the search finds (`find import file`). |  |
| `found import` | 550 | The file found; when none, the packages that both have the module (`ambiguous import packages`). |  |
| `not found import` | 554 | When no two packages have it, what is said of a package that hides it (`hidden import message`, FR-COMP-029). |  |
| `import faults` | 561 | What stage 3a says of the imports of a file: an import two packages have (FR-COMP-028 point 3), and a bundle, which the graph does not open, each an error at the import. An import found nowhere is decided once the modules are known (ADR-0036 point 5). |  |
| `next files` | 570 | The files the imports of a file lead to. |  |
| `next found` | 573 | Each import found, but a bundle. |  |

Tests: src/test/ridgun/test files.ridgun and tests/runtime/run-files.sh (the graph, in a world made of a map); tests/runtime/run-loader-world.sh (src/test/ridgun/test loader world.ridgun), tests/cases/modules and tests/cases/packages (the search, through the build).
