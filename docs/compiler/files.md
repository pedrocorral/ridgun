# src/main/ridgun/lib/front/meaning/files.ridgun: function reference

The search was moved from `front/meaning/modules.ridgun` in 1.1.68.61 (08 step 2b, TASK-0187), unchanged: its rows were those of `parser.md`, which covers `modules.ridgun`; their lines are those of this file. The graph of files of 04 stage 3a (`files` and the functions after it) is new in 1.1.68.61. The readers of a bundle (`bundle of`, from `bundle folder` to `v2 text`; the two text helpers they use, `line end at` and `blank trimmed`, live in common/names) were moved here from `modules.ridgun` in 1.1.68.62, their rows from `parser.md`: their files are `Held` rows, which the loader of the build turns into its own (`rg held of`), and the graph opens a bundle with them (ASSUMPTIONS A44).

Where the file an import names is (04 stage 3a; FR-COMP-028, FR-COMP-029, ADR-0030 point 6): one ordered search over a world the driver gives (`RgWorld`), so the stage does no I/O. The old loader (`modules.ridgun`) and the graph of files of stage 3a both ask it: one home for the rule of the search.

| Function | Line | What it does | Notes |
|---|---|---|---|
| `is prelude spec` | 32 | True for `prelude module`: `import prelude` names the prelude, which every program has already (FR-COMP-024), so it reads no file and does nothing. | Up to 1.1.22 this was `is core compiler mod`, a fixed list of the names of the files of the compiler, whose text was put into the root of the program; ADR-0027 ended it. |
| `prelude module` | 36 | The module of the prelude, file 0 of the graph: an import names it so, and stage 3b gives the prelude this module (1.1.68.65). | |
| `ends with ext` | 39 | True when the string is longer than the extension and ends with it. | |
| `ext of` | 42 | The first extension of the list that the string ends with, or "". | |
| `library exts` | 48 | Gives `[".ridgunlib", ".rglib"]`. | |
| `source exts` | 56 | Gives `[".ridgun", ".rg"]`. | |
| `module exts` | 59 | The library extensions, then the source extensions. | |
| `strip ext len` | 62 | Cuts the length of the extension from the end of the string; an empty extension changes nothing. | |
| `strip module ext` | 67 | The path without its source or library extension. | |
| `has module ext` | 70 | True when the spec ends with a source or library extension. | |
| `is library spec` | 73 | True when the spec ends with a library extension. | |
| `stem with exts` | 76 | One stem with each extension. | Waits: `[s + e] :: (rec)`. |
| `with exts` | 82 | Every stem with every extension, stem by stem: a nearer place wins over a farther one and, in one place, the first extension of the list wins. | Waits: `(paths of one stem) :: (rec)`. Depth = number of stems. |
| `dep subdir paths` | 86 | For each package folder `d` under `deps_base`: a library spec gives `d/target/bundles`, `d/target`, `d` with the library extensions; any other spec gives those and `d/src/main/ridgun/lib`, `d/src/main/ridgun`, `d/src/main/ridgun/spec/lib` with the source extensions. | Waits: several `::` joins after the recursive call. Depth = number of package folders. 6 or 12 paths for each package. |
| `spec module` | 96 | The name of a module an import writes: its path of words (`store`, `pub/internals`). |  |
| `norm spec path` | 99 | A spec with a module extension stays. Else each `.` becomes `/` (`pk.db.mod` gives `pk/db/mod`). | |
| `last slash idx` | 105 | Index of the last `/` from `pos`; gives `last_s` when there is none. | |
| `mod name after slash` | 111 | The text after index `sl`, or the whole text when `sl < 0`. | |
| `mod name of spec` | 116 | The module name of a spec: without its extension, dots read as slashes, the part after the last `/`. | |
| `RgWorld`, `rg world` | 129 | What the loader reads (04 stage 3: the driver gives the reading, this stage does no I/O): a reader of files (the text of a file, or none when there is no file of that path: an empty file is a file, 1.1.68.62), a lister of folders, the working folder, the home folder, whether the working folder has a `build.ridgun`, and the entries of its `dependencies` (`declared entries in`, once a load). `rg world` makes it from a reader, a lister, the two folders and the text of `build.ridgun`. | The driver makes it from the disk (`disk world`, driver/pipeline); a test makes it from texts in memory (TS-COMP-054). Up to 1.1.68.29 the loader read the disk, the environment and the working folder itself (`project build file` and `declared entries`, `idem ::`; `resolve parser home dir`; `sys getcwd` in `path key`). Not chosen: a reader for each kind of read passed to each function, which is the same record spread over many parameters. |
| `world read`, `world list`, `world cwd`, `world home` | 137 | The reader, the lister and the two folders of a world. | |
| `in project` | 155 | True when the working folder of the world has a `build.ridgun`. | A field of the world. Used by many functions of this section. |
| `entry package name` | 158 | The part of an entry after its last `/`. | |
| `find sub` | 161 | Index of the first place at or after `pos` where `sub` is in `s`; -1 when there is none or `pos < 0`. | One `str slice` and one comparison for each position. |
| `package name cut` | 168 | The text before index `at`, or the whole text when `at < 0`. | |
| `package name of` | 173 | The entry without the version after `@`. | |
| `declared entries in` | 178 | The entries of `dependencies` as the parser reads the text (`file values`, `file value named`, `literal texts`), each without the version after `@`. | Up to 1.1.44 it found the text `fn :: dependencies` and the first `[` and `]` after it (FINDINGS E33). |
| `declared entries` | 181 | The entries of `dependencies` of `build.ridgun`, from the world. | Found once a load, when the world is made (`rg world`). |
| `declared packages` | 187 | The names of the declared packages. An entry of `dependencies` is a name (`"libs"`, `"libs@0.3"`) or a path to a package folder or to one module file; the name is the last part of the path. | Reads and scans `build.ridgun` at each call. |
| `visible package` | 191 | `[name]` when the build may see the package folder `name`, else []. | Two fields of the world; in a project one search of the declared names. |
| `first slash idx` | 197 | Index of the first `/` from `pos`, or -1. | |
| `qualified dep paths at` | 203 | No `/` in the spec: []. Else `dep subdir paths` for the package before the first `/` (when `visible package` lets it) and the module after it. | |
| `qualified dep paths` | 210 | `import pk.db.mod`: the paths of the module `db/mod` of the package in the folder `pk`, where a package keeps its modules (its bundles and its sources). | |
| `spec root dir` | 214 | Unclear: gives `ident mod prefix slice base sl`, where `base` is the spec without its extension and `sl` the index of its first `/`. `ident mod prefix slice` is declared outside this range. | |
| `spec root dir fallback` | 220 | `spec root dir`, or the spec without its extension when that is "" (1.1.12 joins `spec root dir or strip`). | |
| `package folders` | 226 | The package folders of a place the build may look into: in a project the declared packages, else the entries of `base` (`world list`). | Two fields of the world in a project, or a listing of the folder. |
| `all deps base paths` | 231 | For each base folder: `base/spec` with the extensions; the package named as the root of the spec; for a spec that is not a library, the qualified paths; then every package folder of the base. | Waits: several `::` joins after the recursive call. `package folders base` runs for each base (a directory listing, or a read of `build.ridgun`). The list can be long: 12 paths for each package of each base. |
| `all deps places` | 240 | Every place a package can be installed in (the only places outside a project): `.stable/deps` in the current folder, in `pdir` and in up to four folders above it, `.omni/lib`, `.local/lib/ridgun` and `.stable/deps` in the home folder of the world (`world home`). | 9 places. |
| `stdlib deps bases` | 245 | In a project: `[".stable/deps"]`. Else `all deps places`. | |
| `entry folder at` | 250 | "." when the index of the slash is `<= 0`; else the text before it. | |
| `entry folder` | 255 | The part of an entry before its last `/`. | |
| `entry path paths` | 258 | An entry without `/` gives nothing. An entry that is a module file gives that file when its name without extension is the spec. A folder entry gives `dep subdir paths` and `qualified dep paths` for it. | Waits: `[e] :: (rec)` and joins after the recursive call. Depth = number of entries. |
| `declared path paths` | 268 | Where a module is when its package was declared by path: inside the folder named, or the file named itself. Outside a project: []. | |
| `try read candidate` | 281 | The first candidate that is a file, empty or not, through the world (`world read`): its path written once (`normal path`: no `.` or `..` part, no `//`) and its text (`Sought`); none when no candidate is a file. Up to 1.1.68.61 a candidate whose text was empty was passed over, so an empty file was no file (FINDINGS E90). | Reads each candidate until one is a file. |
| `candidate path` | 288 | The path of the first candidate that is a file, or none. | Reads the whole file to know that it is there. |
| `has candidate` | 293 | Whether a candidate is a file. | Reads the whole file to know that it is there. |
| `rglib bundle candidates` | 298 | The places of the bundle or module of a package that a spec names. A library spec: local places first (the stem, `pdir`, `target/bundles`, `build`, `target`, `dist`, `lib`), then the packages. Another spec: the packages, then the local places. (Up to 1.1.38 `resolve rglib bundle raw`, which read them.) |  |
| `find rglib bundle` | 311 | A bundle or a module of a package: `try read candidate` over `rglib bundle candidates`, with the spec as written, then after `norm spec path`. The prelude is no file: every caller decides it before the search (`import of`, `load imports`; ASSUMPTIONS A46). |  |
| `with folder entries` | 320 | Each stem, followed by the same stem with `/mod`: the entry file of a module folder at that place (1.1.17, FR-COMP-012 AC-8). | |
| `local rg candidate paths` | 327 | The paths where a local source module can be: 12 stems (`pdir/spec`, `pdir/spec/lib`, one, two and three folders up, `../lib`, `../../main/ridgun/lib`, `../../main/ridgun`, `src/main/ridgun/lib`, `src/main/ridgun`, `src/main/ridgun/spec/lib`, `spec`), each followed by its `/mod` (`with folder entries`, 1.1.17; up to 1.1.16 only `pdir/spec/mod`), each with the source extensions. An import that names its file with a source extension finds it under either name; a library extension is left as it is. | 48 paths. |
| `find local rg module` | 334 | A module of the project: the first candidate path that has a text (`local rg candidate paths`), with the spec as written, then after `norm spec path`; its path and its text, or ("", ""). 1.1.39 joins `read local rg module raw`, `find local rg module raw` and the two fallbacks. | Up to 96 file reads on a miss. |
| `rglib dir of` | 339 | The folder part of a path (up to its last `/`); "." when the path has no `/`. | Walk of the path, character by character. |
| `has same dir rglib` | 346 | True when a library bundle of the spec is in `pdir`. | Reads the whole bundle to give a Bool. |
| `file folder` | 353 | The folder of a file: the folder of its path (`rglib dir of`). The imports of the program and of every file an import finds are looked for from it (ADR-0030 point 6). Up to 1.1.67 a file found by an import used `child pdir for spec`, the folder of its importer joined with the folder part of the spec, which is not the file's own folder when the file is found under `lib/` (FINDINGS A181). | |
| `hidden qualified package` | 357 | `import pk.mod` where the folder `pk` of `.stable/deps` has the module: gives `pk`, else none. | File reads through `has candidate`. |
| `hidden message for` | 363 | What is said of a module a project cannot see: in a package build.ridgun does not list, or found at a place outside the dependencies; none when it is nowhere. |  |
| `packages with module` | 370 | The package folders of a base that have the module. | Tail call; appends to an accumulator. One path search (file reads) for each package folder. |
| `undeclared entries` | 376 | The entries that are not in the declared set. | Waits: `[e] :: (rec)`. One search of the set for each entry (`hidden message scan` makes the set with `name set of`). |
| `every place paths` | 382 | For each place: `place/spec` with the module extensions, then the paths in every folder of the place. | Waits: joins after the recursive call. One `list dir` for each place. |
| `hidden message scan` | 387 | Looks for the module in the folders of `.stable/deps` that are not declared, and in every install place. Gives the message of `hidden message for`. | A directory listing of `.stable/deps` and of each of the 9 places; file reads for every candidate path. Runs only when an import is not found. |
| `hidden message of` | 391 | When the spec names its package first and that folder has the module: the message for that package. Else `hidden message scan`. | Calls `hidden qualified package` twice with the same arguments (the files are read twice). |
| `hidden import message` | 398 | An import a project cannot see: the message that says where the module is, or none (outside a project, none: an empty `build.ridgun` makes a project). |  |
| `ambiguous import message` | 403 | "import ... is ambiguous: the packages 'a' and 'b' both have it; write the package first, as in 'import a.spec'". With fewer than two names: "import ... is ambiguous". | |
| `ambiguous in bases` | 408 | For each base: when the module is found directly, in the package named as its root, or by its qualified path, gives [] (not ambiguous). Else lists the package folders that have it and decides with alternatives on that list: none tries the other bases, one gives [], two or more are given (1.1.12 joins `ambiguous in base`). | Up to three path searches for each base, then one search for each package folder; each search reads files. |
| `ambiguous import packages` | 429 | The packages that have the module of an import written without its package, when there are two or more. `import prelude` gives []. | |
| `path key` | 441 | The key of a file: its path made absolute from the working folder of the world (`world cwd`), then `normal path`. One file is one key whether it was found by a path from the working folder or by one from the folder of the program. | Up to 1.1.68.29 it asked the process for its working folder (`sys getcwd`) at each call. |
| `normal path` | 446 | A path without its `.` and `..` parts and with `//` made one. |  |
| `path lead` | 449 | "/" for an absolute path, else "". |  |
| `path parts` | 454 | The parts of a path between its `/`. | Appends to an accumulator. |
| `kept path parts` | 461 | The parts kept, the last first: `.` and empty parts go, `..` takes away the part before it (`path part up`). | Tail call. |
| `path part up` | 468 | `..` over the parts kept: the last part goes; with none, or a `..` last, the `..` is kept. |  |
| `joined path` | 474 | The parts joined with `/`. |  |
| `find import file` | 482 | The file an import names, from the folder of the file that writes it: a bundle beside, else a file of the project, else a bundle or a file of a package when no two packages have it; none when it is nowhere, or in two packages. |  |
| `find project file` | 488 | The file of an import in the project: a bundle beside the importer, else a module of the project. |  |
| `find package file` | 494 | The file of an import in the packages (FR-COMP-028 points 2 and 3). |  |
| `from a library` | 497 | A file found in a package or a bundle: brought by a library. |  |
| `find rglib in package` | 501 | The file in the packages when no two have the module; none when two have it. |  |
| `not found message` | 506 | An import found nowhere: the two packages that have it, else the one that hides it, else none. |  |
| `is bundle path` | 512 | True for a path with the extension of a library (`library exts`). |  |
| `bundle of` | 538 | What a bundle is: `BundleHeld` with the files of form 2 (`-- RIDGUNLIB2`) or of form 1 (`-- RIDGUNLIB1`), else `BundleOne`, the bundle itself one file. The one reader of a bundle: the loader of the build (`load bundle`) and the graph of files ask it. |  |
| `bundle folder` | 550 | The folder whose files a bundle holds (ADR-0030 point 6): the project above the build folder the bundle is in, else `<dir>/<P>`, where `stable deps` puts a package (FR-COMP-029 point 2). Up to 1.1.41 always `<dir>/<P>` (FINDINGS A134). | |
| `bundle folder in` | 553 | `bundle folder` with the folder of the path: the build folder it ends with is cut off (`.` when nothing is left), or the path loses its extension. | |
| `path dir of` | 559 | The folder of a path as written, `""` for a file of the working folder. | |
| `build folders` | 564 | `target/bundles`, `target`, `build`, `dist`: the folders of a project where the search of a bundle looks. | |
| `build folder of` | 568 | The build folder a folder ends with, as it ends (`target` or `/target`), else `""`. | First match in the order of `build folders`. |
| `held file path` | 576 | A file of a bundle: its path in the folder of the bundle, through `normal path`. The six places that read a path of a bundle use it. | |
| `quoted text` | 580 | The text between the first two double quotes ("" if none). |  |
| `quoted text from` | 583 | The same from a position. |  |
| `first word` | 590 | The first word of a text. |  |
| `after first word` | 593 | The text after its first word. |  |
| `first space at` | 596 | The position of the first space, the length if none. |  |
| `min int` | 602 | The smaller of two integers. |  |
| `bundle v1 files` | 612 | The files of a bundle of form 1: each pasted text between its markers becomes the file of its path; `@__rg_at__ n` gives the file back its line numbers. | The only reader of the old markers. |
| `v1 lines` | 615 | Reads the lines of a bundle of form 1. |  |
| `v1 line` | 620 | One line of a bundle of form 1: a marker changes the open files, any other line is a line of the open file. |  |
| `v1 root` | 630 | Opens the first file of a bundle of form 1. |  |
| `v1 entered path` | 634 | The path of an entered file. |  |
| `v1 held path` | 639 | The path of a held file under the bundle's folder. |  |
| `v1 alias edge` | 643 | An edge for an alias marker. |  |
| `v1 edge` | 646 | Adds an edge to the open file. |  |
| `v1 add line` | 650 | Adds a line to the open file. |  |
| `v1 at` | 656 | Truncates or pads the lines of the open file to `n - 1`. |  |
| `lines to count` | 660 | The lines, cut or padded with empty lines to a count. |  |
| `drop first` | 666 | The list without its first n items. |  |
| `v1 exit` | 670 | Closes the open file. |  |
| `v1 held` | 674 | A held file from an open one. |  |
| `v1 finish` | 677 | The files of the bundle, the first one first. |  |
| `bundle v2 text`, `v2 section`, `v2 import lines` | 688 | The text of a bundle of form 2 for the files of a program no library brought, the file read first first: each file as `-- FILE <path>`, the imports that name a file of the bundle as `-- IMPORT <spec>` and `-- AT <path>`, `-- TEXT <n>` and its bytes. The inverse of `bundle v2 files`, beside it: one home for the format. | 1.1.68.156: moved from the old loader (modules.ridgun), written from the files stage 3a read (`Loaded`, `Imported`). |
| `bundle v2 files` | 705 | The files of a bundle of form 2: `-- FILE <path>`, `-- IMPORT <spec>` with `-- AT <path>`, `-- TEXT <n>` and n bytes. | The length ends a text, so no line of a text is read as a line of the bundle. |
| `v2 files` | 708 | Reads the sections of a bundle of form 2. |  |
| `v2 file line` | 713 | One header line of a section. |  |
| `v2 import` | 720 | The `-- AT` line after an `-- IMPORT` line: puts the spec and its file into the map of the section (`str map put`: a spec written twice keeps its first file, as the walk of the list did up to 1.1.50). |  |
| `v2 text` | 725 | The n bytes of a text. |  |
| `load sources` | 760 | The files of a program: the prelude (file 0, its text given by the driver), the entry (file 1), then each file in the order it is first reached, each read to S once (`closure from`). A file of the project looks for its imports in the project; once those files are read, what the project does not have names a module a file of the project declares, else the packages answer it, and the walk goes on from what they give (`closure beyond`): the rule of the loader of the build (ADR-0036 point 5). | The files and the imports, times the logarithm of the files. |
| `plain found` | 768 | A file to read that no bundle holds, with whether it is a file of a library. |  |
| `held found` | 771 | A file of a bundle to read, with the files of the bundle its imports name and the imports written beside its text. |  |
| `declared modules` | 776 | The modules the files of the project declare (ADR-0036 points 3 and 5). |  |
| `file modules` | 782 | The modules of one file of the project: the names of its module lines; for a file with none, its stem; the entry with none declares none. | The numbered key of a second file of one stem (`stem__2`, ADR-0030 point 1) is given when the modules are known (2d). |
| `module lines` | 788 | The words of the module lines of a file, joined by `/`; every other kind of item gives none. | Names every kind of item. |
| `module line of` | 808 | What the words of a module line name, joined by `/` (ADR-0036 point 3, ADR-0028 rule 7): `main` and `root` the root (`ModRoot`), no words none (`ModNotWords`), else the module of that path of words (`ModNamed`). One home for the graph and the loader of the build (moved from modules.ridgun in 1.1.68.62). |  |
| `module named` | 815 | A module line names a module, but the root (`module line of`). |  |
| `answered later` | 825 | A file of the project with the imports the project did not have answered; a file of a library as it is. |  |
| `later reach` | 834 | One import that waits: a module the project declares stays a name of a module; else the packages answer it (`find package file`). |  |
| `load found` | 842 | One file: read to S (`read surface`) as the file of its number; each import of its text looked for from the folder of the file, unless the bundle of the file names the file it leads to; then the imports its bundle wrote beside the text. |  |
| `imports of` | 849 | The imports of the items of a file, in order; every other kind of item gives none. | Names every kind of item. |
| `import of` | 861 | One import: `import prelude` adds no edge; an import that names a file of the bundle the file is in leads to no file (the bundle led to all of them); else the search (`find import file`). |  |
| `first search` | 870 | A file of a library looks everywhere at once (`find import file`); a file of the project in the project (`find project file`), and an import the project does not have waits (`imported_later`). |  |
| `searched import` | 876 | The import the search answers: a bundle (`bundle import`), another file, with whether it is a file of a library, or none (`not found import`). |  |
| `not found import` | 882 | When the search finds none: the packages that both have the module, an error at the import (FR-COMP-028 point 3); else what is said of a package that hides it (`hidden import message`, FR-COMP-029). |  |
| `bundle import` | 888 | An import that finds a bundle names the library's own file, the first it holds, and leads to every file it holds; a bundle that holds no file is an error at the import; a bundle with no header is one file. |  |
| `link reach` | 895 | An import a bundle of form 1 wrote beside the text: it names a file of the bundle; the bundle wrote no place for it, so its place is the start of the file (ASSUMPTIONS A44). |  |

Tests: src/test/ridgun/test files.ridgun and tests/runtime/run-files.sh (the graph, in a world made of a map; the graph against the loader of the build on every source of the suites and of the compiler, `test files compare.ridgun`); tests/runtime/run-loader-world.sh (src/test/ridgun/test loader world.ridgun), tests/cases/modules and tests/cases/packages (the search, through the build).
