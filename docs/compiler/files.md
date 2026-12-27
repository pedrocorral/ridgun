# src/main/ridgun/lib/front/meaning/files.ridgun: function reference

The search was moved from `front/meaning/modules.ridgun` in 1.1.68.61 (08 step 2b, TASK-0187), unchanged: its rows were those of `parser.md`, which covers `modules.ridgun`; their lines are those of this file. The graph of files of 04 stage 3a (`files` and the functions after it) is new in 1.1.68.61. The readers of a bundle (`bundle of`, from `bundle folder` to `v2 text`; the two text helpers they use, `line end at` and `blank trimmed`, live in common/names) were moved here from `modules.ridgun` in 1.1.68.62, their rows from `parser.md`: their files are `Held` rows, which the loader of the build turns into its own (`rg held of`), and the graph opens a bundle with them (ASSUMPTIONS A44).

Where the file an import names is (04 stage 3a; FR-COMP-028, FR-COMP-029, ADR-0030 point 6): one ordered search over a world the driver gives (`RgWorld`), so the stage does no I/O. The old loader (`modules.ridgun`) and the graph of files of stage 3a both ask it: one home for the rule of the search.

**What makes two files one (ADR-0030 point 7).** A file is known by its project and its path in it (`Home`, `file key`). Its project is the nearest folder above it with a `build.ridgun`, under the name that file gives; a file with none above it, or whose `build.ridgun` gives no name (ASSUMPTIONS A205), is known by its path. A bundle is the files of one project as they were built, so it writes what each is: `-- PROJECT <name>` when it is not that of the file before, `-- AS <path in the project>`, `-- DIGEST <mark>` of the text, beside `-- FILE <path>` and `-- TEXT <n>`. A program that reaches one file twice, by two bundles or by a bundle and the project itself, reads it once (`Reaches`, `settled`). When the two texts are not the same the build stops and names both places: neither is the right one, and to take the first would let the order of two imports decide what a program does. A bundle written before the rule holds no project; its files are known by their paths under its folder, as before, and the message of a file read twice says to build the bundle again.

Not chosen: the text of a file as its name, for two files with one text are two modules with two scopes, and two with a line of difference would both be read; the path the bundle was built at, which is another on every machine.

| Function | Line | What it does | Notes |
|---|---|---|---|
| `is prelude spec` | 33 | True for `prelude module`: `import prelude` names the prelude, which every program has already (FR-COMP-024), so it reads no file and does nothing. | Up to 1.1.22 this was `is core compiler mod`, a fixed list of the names of the files of the compiler, whose text was put into the root of the program; ADR-0027 ended it. |
| `prelude module` | 37 | The module of the prelude, file 0 of the graph: an import names it so, and stage 3b gives the prelude this module (1.1.68.65). |  |
| `stem of` | 42 | What stands before the extension of a name, the first of the list it ends with; none when it ends with none of them, or is no more than one. | 1.1.68.175 |
| `stem or whole` | 49 | A name without its extension, when it has one of the list; else the name. | 1.1.68.175 |
| `library exts` | 54 | Gives `[".ridgunlib", ".rglib"]`. |  |
| `source exts` | 62 | Gives `[".ridgun", ".rg"]`. |  |
| `module exts` | 65 | The library extensions, then the source extensions. |  |
| `strip module ext` | 69 | The path without its source or library extension. |  |
| `has module ext` | 72 | True when the spec ends with a source or library extension. |  |
| `is library spec` | 76 | True when the spec ends with a library extension. |  |
| `stem with exts` | 79 | One stem with each extension. | Waits: `[s + e] :: (rec)`. |
| `with exts` | 85 | Every stem with every extension, stem by stem: a nearer place wins over a farther one and, in one place, the first extension of the list wins. | Waits: `(paths of one stem) :: (rec)`. Depth = number of stems. |
| `PackagePlace` | 91 | A place where a package keeps its modules (FR-COMP-028 point 2): its folder in the package, what may stand after the name there (`/lib`, for a module that is a folder), and the extensions of what it holds. | 1.1.68.165 |
| `package places` | 94 | The places, in the order they are asked. | 1.1.68.165 |
| `dep subdir paths` | 102 | For each package folder `d` under `deps_base`: a library spec gives `d/target/bundles`, `d/target`, `d` with the library extensions; any other spec gives those and `d/src/main/ridgun/lib`, `d/src/main/ridgun`, `d/src/main/ridgun/spec/lib` with the source extensions. | Waits: several `::` joins after the recursive call. Depth = number of package folders. 6 or 12 paths for each package. |
| `package files` | 109 | The files the module `name` may be in, in each place of the package whose folder is `root`, among the extensions asked. | 1.1.68.165 |
| `spec module` | 114 | The name of a module an import writes: its path of words (`store`, `pub/internals`). |  |
| `norm spec path` | 117 | A spec with a module extension stays. Else each `.` becomes `/` (`pk.db.mod` gives `pk/db/mod`). |  |
| `mod name of spec` | 122 | The module name of a spec: without its extension, dots read as slashes, the part after the last `/`. |  |
| `after last slash` | 126 | The text after the last `/` of a path, all of it when it has none (`last place of` of common/names). |  |
| `rg world` | 141 | The world of a reader, a lister, the working and home folders and the text of `build.ridgun`, or none when there is none (an empty `build.ridgun` makes a project). | — |
| `RgWorld`, `rg world` | 129 | What the loader reads (04 stage 3: the driver gives the reading, this stage does no I/O): a reader of files (the text of a file, or none when there is no file of that path: an empty file is a file, 1.1.68.62), a lister of folders, the working folder, the home folder, whether the working folder has a `build.ridgun`, and the entries of its `dependencies` (`declared entries in`, once a load). `rg world` makes it from a reader, a lister, the two folders and the text of `build.ridgun`. | The driver makes it from the disk (`disk world`, driver/pipeline); a test makes it from texts in memory (TS-COMP-054). Up to 1.1.68.29 the loader read the disk, the environment and the working folder itself (`project build file` and `declared entries`, `idem ::`; `resolve parser home dir`; `sys getcwd` in `path key`). Not chosen: a reader for each kind of read passed to each function, which is the same record spread over many parameters. |
| `world read`, `world list`, `world cwd`, `world home` | 137 | The reader, the lister and the two folders of a world. |  |
| `world list` | 153 | The files of a folder in the world. | — |
| `world cwd` | 156 | The folder of work of the world. | — |
| `world home` | 159 | The home folder of the world. | — |
| `in project` | 168 | True when the working folder of the world has a `build.ridgun`. | A field of the world. Used by many functions of this section. |
| `entry package name` | 171 | The part of an entry after its last `/`. |  |
| `package name of` | 175 | The name of a dependency: the text before its first `@`, all of it when it has none. |  |
| `declared entries in` | 182 | The entries of `dependencies` as the parser reads the text (`file values`, `file value named`, `literal texts`), each without the version after `@`. | Up to 1.1.44 it found the text `fn :: dependencies` and the first `[` and `]` after it (FINDINGS E33). |
| `declared entries` | 185 | The entries of `dependencies` of `build.ridgun`, from the world. | Found once a load, when the world is made (`rg world`). |
| `declared packages` | 191 | The names of the declared packages. An entry of `dependencies` is a name (`"libs"`, `"libs@0.3"`) or a path to a package folder or to one module file; the name is the last part of the path. | Reads and scans `build.ridgun` at each call. |
| `visible package` | 195 | `[name]` when the build may see the package folder `name`, else []. | Two fields of the world; in a project one search of the declared names. |
| `qualified dep paths` | 204 | `import pk.db.mod`: the paths of the module `db/mod` of the package in the folder `pk`, where a package keeps its modules (its bundles and its sources); none for a spec with no `/`. |  |
| `package and rest` | 211 | The first folder of an import written with folders, and what is after it; none for one written with no folder, or from the root of the disk. | 1.1.68.175 |
| `spec root dir` | 218 | The first folder of an import written with folders; the whole import when it is written with none, or from the root of the disk. |  |
| `package folders` | 226 | The package folders of a place the build may look into: in a project the declared packages, else the entries of `base` (`world list`). | Two fields of the world in a project, or a listing of the folder. |
| `all deps base paths` | 231 | For each base folder: `base/spec` with the extensions; the package named as the root of the spec; for a spec that is not a library, the qualified paths; then every package folder of the base. | Waits: several `::` joins after the recursive call. `package folders base` runs for each base (a directory listing, or a read of `build.ridgun`). The list can be long: 12 paths for each package of each base. |
| `folder and above` | 240 | A folder and those above it, as many as said, the nearest first. | 1.1.68.165 |
| `all deps places` | 246 | Every place a package can be installed in (the only places outside a project): `.stable/deps` in the current folder, in `pdir` and in the five folders above it, `.omni/lib`, `.local/lib/ridgun` and `.stable/deps` in the home folder of the world (`world home`). | 10 places. |
| `stdlib deps bases` | 252 | In a project: `[".stable/deps"]`. Else `all deps places`. |  |
| `entry path paths` | 257 | An entry without `/` gives nothing. An entry that is a module file gives that file when its name without extension is the spec. A folder entry gives `dep subdir paths` and `qualified dep paths` for it. | Waits: `[e] :: (rec)` and joins after the recursive call. Depth = number of entries. |
| `declared path paths` | 267 | Where a module is when its package was declared by path: inside the folder named, or the file named itself. Outside a project: []. |  |
| `Sought` | 274 | A file the search found: its path, written once (`normal path`: no `.` or `..` part, no `//`), its text, and whether a library brings it (a package or a bundle). | |
| `try read candidate` | 280 | The first candidate that is a file, empty or not, through the world (`world read`): its path written once (`normal path`: no `.` or `..` part, no `//`) and its text (`Sought`); none when no candidate is a file. Up to 1.1.68.61 a candidate whose text was empty was passed over, so an empty file was no file (FINDINGS E90). | Reads each candidate until one is a file. |
| `candidate path` | 287 | The path of the first candidate that is a file, or none. | Reads the whole file to know that it is there. |
| `has candidate` | 292 | Whether a candidate is a file. | Reads the whole file to know that it is there. |
| `rglib bundle candidates` | 297 | The places of the bundle or module of a package that a spec names. A library spec: local places first (the stem, `pdir`, `target/bundles`, `build`, `target`, `dist`, `lib`), then the packages. Another spec: the packages, then the local places. (Up to 1.1.38 `resolve rglib bundle raw`, which read them.) |  |
| `find rglib bundle` | 310 | A bundle or a module of a package: `try read candidate` over `rglib bundle candidates`, with the spec as written, then after `norm spec path`. The prelude is no file: every caller decides it before the search (`import of`, `load imports`; ASSUMPTIONS A46). |  |
| `with folder entries` | 318 | Each stem, followed by the same stem with `/mod`: the entry file of a module folder at that place (1.1.17, FR-COMP-012 AC-8). |  |
| `local rg candidate paths` | 325 | The paths where a local source module can be: 12 stems (`pdir/spec`, `pdir/spec/lib`, one, two and three folders up, `../lib`, `../../main/ridgun/lib`, `../../main/ridgun`, `src/main/ridgun/lib`, `src/main/ridgun`, `src/main/ridgun/spec/lib`, `spec`), each followed by its `/mod` (`with folder entries`, 1.1.17; up to 1.1.16 only `pdir/spec/mod`), each with the source extensions. An import that names its file with a source extension finds it under either name; a library extension is left as it is. | 48 paths. |
| `find local rg module` | 332 | A module of the project: the first candidate path that has a text (`local rg candidate paths`), with the spec as written, then after `norm spec path`; its path and its text, or ("", ""). 1.1.39 joins `read local rg module raw`, `find local rg module raw` and the two fallbacks. | Up to 96 file reads on a miss. |
| `has same dir rglib` | 338 | True when a library bundle of the spec is in `pdir`. | Reads the whole bundle to give a Bool. |
| `hidden packages` | 344 | The packages the project does not declare that have the module, of the first place that has one. | 1.1.68.165 |
| `hidden qualified package` | 352 | `import pk.mod` where the folder `pk` of `.stable/deps` has the module but is not declared: gives `pk`, else none; a spec with no `/` (its place `Nothing`) has none. |  |
| `hidden message for` | 357 | What is said of a module a project cannot see: in a package build.ridgun does not list, or found at a place outside the dependencies; none when it is nowhere. |  |
| `packages with module` | 364 | The package folders of a base that have the module. | Tail call; appends to an accumulator. One path search (file reads) for each package folder. |
| `undeclared entries` | 370 | The entries that are not in the declared set. | Waits: `[e] :: (rec)`. One search of the set for each entry (`hidden message scan` makes the set with `name set of`). |
| `every place paths` | 376 | For each place: `place/spec` with the module extensions, then the paths in every folder of the place. | Waits: joins after the recursive call. One `list dir` for each place. |
| `hidden message scan` | 381 | Looks for the module in the folders of `.stable/deps` that are not declared, and in every install place. Gives the message of `hidden message for`. | A directory listing of `.stable/deps` and of each of the 9 places; file reads for every candidate path. Runs only when an import is not found. |
| `hidden message of` | 386 | When the spec names its package first and that folder has the module: the message for that package. Else `hidden message scan`. | Calls `hidden qualified package` twice with the same arguments (the files are read twice). |
| `hidden import message` | 393 | An import a project cannot see: the message that says where the module is, or none (outside a project, none: an empty `build.ridgun` makes a project). |  |
| `ambiguous import message` | 398 | "import ... is ambiguous: the packages 'a' and 'b' both have it; write the package first, as in 'import a.spec'". With fewer than two names: "import ... is ambiguous". |  |
| `ambiguous in bases` | 403 | For each base: when the module is found directly, in the package named as its root, or by its qualified path, gives [] (not ambiguous). Else lists the package folders that have it and decides with alternatives on that list: none tries the other bases, one gives [], two or more are given (1.1.12 joins `ambiguous in base`). | Up to three path searches for each base, then one search for each package folder; each search reads files. |
| `ambiguous import packages` | 424 | The packages that have the module of an import written without its package, when there are two or more. `import prelude` gives []. |  |
| `path key` | 435 | The path of a file from the root of the disk, without its `.` and `..` parts and with `//` made one. One file has one such path, whatever folders the import went through (`lib/kit/server/../../kit/base/words.ridgun` is `lib/kit/base/words.ridgun`) and whether it was found from the working folder (`src/main/ridgun/lib/names.ridgun`, a candidate of `local rg candidate paths`) or from the folder of the program (`/p/src/test/ridgun/../../main/ ridgun/lib/names.ridgun`). A relative and an absolute path to one file are one key, so the file is read once. | Up to 1.1.68.29 it asked the process for its working folder (`sys getcwd`) at each call. |
| `normal path` | 440 | A path without its `.` and `..` parts and with `//` made one. |  |
| `path lead` | 443 | "/" for an absolute path, else "". |  |
| `kept path parts` | 449 | The parts kept, the last first: `.` and empty parts go, `..` takes away the part before it (`path part up`). | Tail call. |
| `path part up` | 456 | `..` over the parts kept: the last part goes; with none, or a `..` last, the `..` is kept. |  |
| `Project` | 464 | A project: its folder, from the root of the disk, and the name its `build.ridgun` gives. | 1.1.68.172 |
| `Asked` | 468 | The project of a folder, if it is in one, and the folders asked so far, each with its answer: a `build.ridgun` is read once a load, whatever the number of files under it. | 1.1.68.172 |
| `folders known` | 471 | The folders known before any file is read: the working folder, when it is a project. | 1.1.68.172 |
| `project at` | 478 | The project of the files of a folder: that of the nearest folder, itself or above it, that holds a `build.ridgun`. A `build.ridgun` that gives no name makes no project a file is known by (ASSUMPTIONS A205). | 1.1.68.172 |
| `project read` | 485 | — | 1.1.68.172 |
| `project written` | 492 | The project the values of a `build.ridgun` make of its folder. | 1.1.68.172 |
| `Home` | 499 | A file of a project: the name of the project and the path from its folder. | 1.1.68.172 |
| `home of` | 502 | A file of the disk, by its path from the root, in the project of its folder. | 1.1.68.172 |
| `file key` | 511 | The key of a file: its project and its path in it, wherever it was reached; for a file of no project, its path from the root of the disk. That path starts with `/`, so a key of one kind is never a key of the other. | 1.1.68.172 |
| `digest of text` | 516 | The mark of a text: two texts of one mark are taken for one. | 1.1.68.172 |
| `find import file` | 522 | The file an import names, from the folder of the file that writes it: a bundle beside, else a file of the project, else a bundle or a file of a package when no two packages have it; none when it is nowhere, or in two packages. |  |
| `find project file` | 528 | The file of an import in the project: a bundle beside the importer, else a module of the project. |  |
| `find package file` | 534 | The file of an import in the packages (FR-COMP-028 points 2 and 3). |  |
| `from a library` | 537 | A file found in a package or a bundle: brought by a library. |  |
| `find rglib in package` | 541 | The file in the packages when no two have the module; none when two have it. |  |
| `HeldLink` | 559 | An import the bundle wrote beside the text: the path as written and the file of the bundle it names, when the bundle names one. | |
| `Bundle` | 563 | What a bundle is: one file, itself (it starts with no header of a form), or the files it holds, the library's own file first. | |
| `HeldOpen` | 568 | A file of form 1 while its lines are read: its path, its lines (the last first), their number, its links (the last first), the file the import marker just read names (none after any other line), and the file of the bundle each import of its text names, by the path as written. | |
| `bundle of` | 570 | What a bundle is: `BundleHeld` with the files of form 2 (`-- RIDGUNLIB2`) or of form 1 (`-- RIDGUNLIB1`), else `BundleOne`, the bundle itself one file. The one reader of a bundle: the loader of the build (`load bundle`) and the graph of files ask it. |  |
| `bundle folder` | 581 | The folder whose files a bundle holds (ADR-0030 point 6): the project above the build folder the bundle is in, else `<dir>/<P>`, where `stable deps` puts a package (FR-COMP-029 point 2). Up to 1.1.41 always `<dir>/<P>` (FINDINGS A134). |  |
| `build folders` | 586 | `target/bundles`, `target`, `build`, `dist`: the folders of a project where the search of a bundle looks. |  |
| `above build folder` | 590 | The folder a build folder is in, for a folder that is one of the list or ends with one. | 1.1.68.175 |
| `held file path` | 599 | A file of a bundle: its path in the folder of the bundle, through `normal path`. The six places that read a path of a bundle use it. |  |
| `quoted text` | 604 | The text between the first two double quotes of a line, when there is one: a marker with no text between them names nothing. |  |
| `word and rest` | 612 | The first word of a line, and what is after it and its space. | 1.1.68.175 |
| `first word` | 617 | The first word of a text. |  |
| `after first word` | 620 | The text after its first word. |  |
| `bundle mark` | 625 | What a line of a bundle marks: the word after the `--` it starts with, and the text after that word; none for a line that is no mark. | 1.1.68.175 |
| `is import` | 631 | A line of the text that is an import (`import old/part`). | |
| `written import` | 638 | The path of the import a line of a file of a 1.1.39 bundle writes (`-- import old/part`), when it writes one. | |
| `bundle v1 files` | 651 | A bundle of `-- RIDGUNLIB1`: each file read back as it was written, its imports as lines of its text and the file each names in `held_at`, as form 2 holds them (ADR-0036 point 2, E414). | The only reader of the old markers. |
| `v1 marked` | 684 | An import marker: its link, and the file it names for the written line after it. |  |
| `v1 lines` | 654 | Reads the lines of a bundle of form 1. |  |
| `v1 line` | 659 | One line of a bundle of form 1: a marker changes the open files, any other line is a line of the open file. |  |
| `v1 root` | 669 | Opens the first file of a bundle of form 1. |  |
| `v1 entered path` | 673 | The path of an entered file. |  |
| `v1 held path` | 678 | The path of a held file under the bundle's folder. |  |
| `v1 add line` | 691 | A line of the file; the one after an import marker that writes the import is that import: a line of the text, the file it names put in `held_at`, the marker's link gone. |  |
| `v1 at` | 700 | Truncates or pads the lines of the open file to `n - 1`. |  |
| `lines kept` | 704 | The lines aligned to `@__rg_at__`, the import read back kept as the line before. |  |
| `lines to count` | 710 | The lines, cut or padded with empty lines to a count. |  |
| `drop first` | 716 | The list without its first n items. |  |
| `v1 exit` | 720 | Closes the open file. |  |
| `v1 held` | 724 | A held file from an open one. |  |
| `v1 finish` | 727 | The files of the bundle, the first one first. |  |
| `project named` | 752 | The name of the project of a file, "" for a file of none. | 1.1.68.172 |
| `bundle v2 text`, `v2 section`, `v2 import lines` | 682 | The text of a bundle of form 2 for the files of a program no library brought, the file read first first: each file as `-- FILE <path>`, the imports that name a file of the bundle as `-- IMPORT <spec>` and `-- AT <path>`, `-- TEXT <n>` and its bytes. The inverse of `bundle v2 files`, beside it: one home for the format. | 1.1.68.156: moved from the old loader (modules.ridgun), written from the files stage 3a read (`Loaded`, `Imported`). |
| `v2 section` | 756 | The lines of one file in the dump of the files: its path, then each import and where it was found. | — |
| `v2 project line` | 761 | — | 1.1.68.172 |
| `v2 home line` | 766 | — | 1.1.68.172 |
| `v2 import lines` | 771 | The lines of an import that names a file of the bundle; none for another. | — |
| `Unbundled` | 780 | What the lines of a bundle of form 2 have given so far: the folder its paths are from; the files, the last first; and what the lines since say of the next: its project, its path, the file of the project it is, the import in hand, the file of the bundle each import names, the digest. | 1.1.68.172 |
| `bundle v2 files` | 782 | The files of a bundle of form 2: `-- FILE <path>`, `-- IMPORT <spec>` with `-- AT <path>`, `-- TEXT <n>` and n bytes. | The length ends a text, so no line of a text is read as a line of the bundle. |
| `v2 lines` | 785 | — | 1.1.68.172 |
| `v2 line` | 790 | — | 1.1.68.172 |
| `v2 told` | 799 | What a line of a bundle of form 2 says of the file after it; a word not known says nothing. | 1.1.68.175 |
| `Holder` | 812 | Where a file was read: on the disk; in a bundle, by the path of the bundle and the digest it records of the text, when it records one; or in the compiler, which holds the text of the runtime library (`InCompiler`, E822). | 1.1.68.172 |
| `Found` | 819 | A file to read: its path (the path it was first found at, written once), its text, whether it is a file of a library (found in a package or a bundle), and, for a file of a bundle, the files of the bundle its imports name (`held_at`) and the imports the bundle wrote beside its text (`held_links`); whether this compiler has checked it whole already, as the driver says; the place of the import that reached it; where it was read; and the file of a project a bundle records that it is. | |
| `Entering` | 822 | A file to read with what it is: the file of a project, when it is one, and its key (`file key`). | 1.1.68.172 |
| `Entered` | 825 | Files with what they are, and the folders asked for it. | 1.1.68.172 |
| `entering` | 827 | — | 1.1.68.172 |
| `entering one` | 834 | A file of a bundle is the file of a project the bundle records; every other, of a bundle that records none among them, is one of the project of the folder it lies in (ADR-0030 point 6). | 1.1.68.172 |
| `Imported` | 850 | An import of a file: its place, the path as written (a dot and a slash alike), the path of the file it names when the search finds one, and, when it finds none, the packages that both have it (FR-COMP-028 point 3), what is said of a package that hides it (FR-COMP-029), and whether it waits for the files of the project to be read (an import of a file of the project that the project does not have). That an import found nowhere is an error is decided once the modules the files declare are known (ADR-0036 point 5). | |
| `ImportReach` | 854 | What one import gives the graph: the import, the files it leads to (a bundle leads to every file it holds), and what stage 3a says of it. | |
| `Loaded` | 863 | A file of the program: its number, its path, its text, whether it is a file of a library, whether this compiler has checked it whole already, its imports and the files they lead to. The build of the compiler checks the prelude (`test reader compose`), so it has the fact; the file of a library does not say which compiler checked it, so a library has it not; a file of the program never has it: what nobody calls in it is checked as the rest. And what the file is: the file of a project, when it is one, its key, where it was read, and the bundle that holds it when that bundle records no project for it. | |
| `FileTree` | 867 | A file beside its tree, as stage 3a gives it. The tree stands beside the file and not in it: stages 3b to 4 read it, and what the stages after them hold is the files, so a tree is let go where the last that reads it ends, by the types and by no order of a caller. | 1.1.68.165 |
| `bare files` | 870 | The files without their trees. | 1.1.68.165 |
| `own files` | 874 | The files that no library brought, and the same with their trees. | 1.1.68.165 |
| `own trees` | 878 | The trees of the files of the project, without those of its packages. | 1.1.68.165 |
| `load sources` | 889 | The files of a program, the prelude first (file 0), then the entry (file 1), then each file in the order it is first reached; each read once, whatever the number of imports that name it and of the places it was reached in (`file key`). The driver gives the world, the text of the prelude (data of the compiler) and the entry with its text. A file of the project looks for its imports in the project; one the project does not have names a module a file of the project declares, else it is looked for in the packages once the files of the project are read (ADR-0036 point 5), and the walk goes on from the files the packages give. A file of a library looks everywhere at once. @implements FR-COMP-024 | The files and the imports, times the logarithm of the files. |
| `loaded from` | 901 | The files reached from some, each once by its key, the numbers from `count` on. | 1.1.68.172 |
| `plain found` | 904 | A file to read that no bundle holds, with whether it is a file of a library. |  |
| `held found` | 908 | A file of the bundle at path p. |  |
| `Reaches` | 914 | One path names one file and one file has one text, however many places it was reached in: the key each path was reached by, the files said once, and what is said. | 1.1.68.172 |
| `settled` | 918 | The files with each import naming its file by the path that file was entered by; a file reached with two texts, or a path reached as two files, stops the build (ADR-0030 point 7). | 1.1.68.172 |
| `imports settled` | 927 | A file with each import led to the file it reaches. | 1.1.68.165 |
| `import settled` | 930 | — | 1.1.68.172 |
| `path entered` | 936 | The path the file of a path was entered by; a path no file was reached at is left as it is. | 1.1.68.172 |
| `reach checked` | 943 | — | 1.1.68.172 |
| `reach said` | 952 | What is wrong with a file, said once for it, at the import that reached it so. | 1.1.68.172 |
| `texts matched` | 959 | A file reached again: where it was entered, or in another place, with the same text. A bundle that records no digest says nothing of its text, and the file entered first stands (ADR-0030 point 6). | 1.1.68.172 |
| `digest held` | 967 | — | 1.1.68.172 |
| `holder said` | 972 | — | 1.1.68.172 |
| `file named` | 977 | — | 1.1.68.172 |
| `declared modules` | 984 | The modules the files of the project declare (ADR-0036 points 3 and 5). |  |
| `file modules` | 990 | The modules of one file of the project: the names of its module lines; for a file with none, its stem; the entry with none declares none. | The numbered key of a second file of one stem (`stem__2`, ADR-0030 point 1) is given when the modules are known (2d). |
| `module lines` | 996 | The words of the module lines of a file, joined by `/`; every other kind of item gives none. | Names every kind of item. |
| `RModLine` | 1016 | What a `module ::` line names: the root of the program (`main`, `root`), a module by its path of words, a module of the runtime library (`ModLibrary`, a line of the file the compiler holds: another module than one a program gives the same words), or nothing, for a line whose name is not words (the file keeps its key, and the module pass says the line is wrong). A module name is one word (ADR-0028 rule 1); a line of several words names a submodule (ADR-0028 rule 7, decided by the user on 2026-12-11): `module :: pub internals` is the module `internals` inside `pub`, a module of its own (ADR-0026: its own names and imports), known by its path of words, `pub/internals`, as an import names it (`import pub/internals`). A file with no module line is the module of its stem, `ModStem`: the k-th file of that stem has its own module, keyed with its number from the second on (ADR-0030 point 1; ASSUMPTIONS A45). A module line of the file of the runtime library names a module of the library, `ModLibrary`: it is another module than one a program gives the same words, so no line of a program enters it. | |
| `module line of` | 1020 | What the words of a module line name, joined by `/` (ADR-0036 point 3, ADR-0028 rule 7): `main` and `root` the root (`ModRoot`), no words none (`ModNotWords`), else the module of that path of words (`ModNamed`). One home for the graph and the loader of the build (moved from modules.ridgun in 1.1.68.62). |  |
| `module named` | 1027 | A module line names a module, but the root (`module line of`). |  |
| `Answer` | 1037 | A file of the project with the imports the project did not have answered: one that names a module the project declares stays a name of a module; the packages answer the others. | |
| `answer kept` | 1040 | One more file answered, the last first, with the folders asked for it. | 1.1.68.172 |
| `later reach` | 1051 | One import that waits: a module the project declares stays a name of a module; else the packages answer it (`find package file`). |  |
| `load found` | 1059 | One file: read to S (`read surface`) as the file of its number; each import of its text looked for from the folder of the file, unless the bundle of the file names the file it leads to; then the imports its bundle wrote beside the text. |  |
| `bundle unnamed` | 1069 | The bundle that holds a file and records no project for it. | 1.1.68.172 |
| `imports of` | 1074 | The imports of the items of a file, in order; every other kind of item gives none. | Names every kind of item. |
| `import of` | 1086 | One import: `import prelude` adds no edge; an import that names a file of the bundle the file is in leads to no file (the bundle led to all of them); else the search (`find import file`). |  |
| `first search` | 1095 | A file of a library looks everywhere at once (`find import file`); a file of the project in the project (`find project file`), and an import the project does not have waits (`imported_later`). |  |
| `searched import` | 1101 | The import the search answers: a bundle (`bundle import`), another file, with whether it is a file of a library, or none (`not found import`). |  |
| `not found import` | 1107 | When the search finds none: the packages that both have the module, an error at the import (FR-COMP-028 point 3); else what is said of a package that hides it (`hidden import message`, FR-COMP-029). |  |
| `bundle import` | 1113 | An import that finds a bundle names the library's own file, the first it holds, and leads to every file it holds; a bundle that holds no file is an error at the import. |  |
| `link reach` | 1120 | An import a bundle of form 1 wrote beside the text: it names a file of the bundle; the bundle wrote no place for it, so its place is the start of the file (ASSUMPTIONS A44). |  |

Tests: src/test/ridgun/test files.ridgun and tests/runtime/run-files.sh (the graph, in a world made of a map); tests/cases/modules and tests/cases/packages (the search, through the build). The old loader and its tests are gone: the graph is the only one.
