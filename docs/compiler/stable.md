# src/main/ridgun/stable: function reference

`stable` is the build tool of a Ridgun project. It is a program of its own (ADR-0001) and holds no part of the compiler: what it needs to know of a source it asks `ridgunc` (FR-TOOL-008). Each job is one module, from values to values; `main` joins them. The line editor of the prompt has a document of its own, `lineedit.md`.

| Module | Its job |
|---|---|
| `main` | starts it |
| `commands` | the table of commands |
| `prompt` | the prompt |
| `building` | build, run, install, clean |
| `checking` | check, format, info |
| `testing` | test |
| `newproject` | new, init |
| `dependencies` | deps, add, dev |
| `owntasks` | tasks and plugins |
| `project` | the values of the build file |
| `asking` | what is asked of `ridgunc` |
| `answers` | the lines of `ridgunc values` |
| `folders` | files and folders |
| `console` | what is printed |

## Overview of the main mechanisms

**What is asked of the compiler** (`asking`). `ridgunc values` gives the values of a build file, `modules` the sources of a folder, `operations` the operations of the processor that files declare or call, `format` writes files in the layout of the language, `check` and `build` do what they say. `sys exec` gives the status of a program and not what it prints, so an answer comes in a file of `.stable`, whose name has the number of the process, and the file is taken away once read. When the compiler says that a file does not read, `stable` stops there: the reason is on the screen already.

**Which compiler** (`compiler path`). In this order: the one `RIDGUNC` names, if that file is there; `ridgunc_candidate` or `ridgunc` beside `stable`, when `stable` was started by a path; `bin/ridgunc`; `target/ridgunc`; the one of the `PATH`.

**The project** (`project`). `found project` gives the values of `build.ridgun` as a record, or nothing when the folder has none. Every command takes it. A value of another kind than the one needed, or code in the place of a literal, stops `stable` with its place. When `strict mode` is True, every `check` and `build` gets `--strict`.

**Dependencies (`stable deps`, `stable add`, ADR-0003).**
1. `build.ridgun` lists package names in `dependencies = [...]`, each `name` or `name@version`. A name that holds `/`, `\`, `:` or starts with `.` or `~` is refused: paths and URLs are not allowed.
2. `stable` never downloads. `omni` installs packages and writes `omni.lock` in the project. `stable` reads the list `locked packages` of `omni.lock`; each entry is `name|product|library|version|digest|artifact` (fields 0 to 5).
3. For each dependency, a developer link is looked up first (below). Without one, the entry of `omni.lock` with that name is used. No entry: error "is not installed: run `omni install`". Version field `local`: error. A version asked in `build.ridgun` that differs from the locked one: error.
4. If the artifact (field 5) is a `.ridgunlib`/`.rglib` file, `stable` only checks that the file exists; nothing is copied. Otherwise the artifact is a package folder: `.stable/deps/<name>` is removed and the folder is copied there, without any entry named `.stable` or `target`.
5. After a folder copy, the library bundles (`.ridgunlib`, `.rglib`) of the first of these folders that has any are copied to `.stable/deps/`: `<source>/target/bundles`, `<source>/target`, `<copy>/target/bundles`, `<copy>/target`, `<copy>`. The bundle named after the dependency is always copied; another bundle only when `.stable/deps/<its name>` is not a folder. A `.rglib` beside a `.ridgunlib` of the same name is not copied (a build from before 1.0.10).
6. The list stops at the first dependency that fails.

**Developer links (`stable dev ...`, ADR-0005).** The file `~/.stable/dev-links` (from `HOME`) holds lines `name|absolute-folder`. It is outside every project, so no repository can bring a link. A link is checked when made and at each use: the name is a plain package name; the folder is absolute, has no `" $ ` \ | '` or newline, has a `build.ridgun`, and that file's `project name` equals the link name. When a dependency has a valid link, a warning is printed and the linked folder is copied to `.stable/deps/<name>` in place of the package `omni` installed. An invalid link is an error, not a fallback.

**Tests (`stable test`).** The suites are the sources of the test folder, at any depth, whose name starts with `test_` or `test `. Before any runs, the operations of the processor with a variant that the sources declare are compared with those the suites call (FR-COMP-034 point 7, ADR-0017 point 7); one that no suite calls stops the command. Each suite is built in the output folder, run, and taken away. When the project has such an operation, each suite that passes runs again with `RIDGUN_CPU=2`, which takes the portable definitions.

**The mark of the sources (`stable run`).** A program is built again unless the file `<program>.stamp` says that it was built of the sources there are now. The mark is SipHash-1-3 of a line for each source, bundle and `omni.lock` below the folder, its digest and its path, without `./target` and `./.git`, and of the bytes of the compiler. It compares bytes and not times. A build for this machine writes it, and one that fails takes it away.

**Commands** (`commands`). The table has a row for each: the words that ask for it, what the help says, and what it does with the project and the words typed after it. The help, `stable tasks` and the run read the same table. A word that no row has is looked for among the tasks of the project (the one of the longest name), and then among its plugins.

**Why the commands are a table** (law 1). The help was one text and the dispatch another, and a command could be in one of them alone. Not chosen: a function for each command and a match on its words. The words would again be in two places.

**Why the project is a value passed on** and not read where it is needed. Each part that read the build file asked the compiler again, and two of them could see two files. The prompt reads it before each command, since the one before may have changed it.

## `stable/main.ridgun` (33 lines)

`stable`, the build tool of Ridgun: the words it was started with run as one command, or its prompt when there are none. Each job is a module beside this one, from values to values; what `stable` has to know of a source it asks of `ridgunc`, a program of its own (ADR-0001, ADR-0038, FR-TOOL-008). The words after the name of the program, and after its source when `ridgunc run` started it from there.

| Function or type | Line | What it does |
|---|---|---|
| `typed words` | 16 | The words after the name of the program, and after its source when `ridgunc run` started it from there. |
| `is own source` | 22 | Whether a word of the command line is the source of `stable` itself, as `ridgunc run` gives it. |
| `main` | 25 | The words run as one command, or the prompt when there are none. |
| `ends as` | 30 | Ends the program with a status; with 0 it just ends. |

## `stable/commands.ridgun` (145 lines)

The command line of `stable`: a table with a row for each command, which the help and the run both read; then the tasks of the project and its plugins (FR-TOOL-003). A command: the words that ask for it, what the help says of it, a form and its meaning a line, and what it does in a folder, with the project there when there is one, on the words typed after it. ── The table ──

| Function or type | Line | What it does |
|---|---|---|
| `Row` | 25 | A command: the words that ask for it, what the help says of it, a form and its meaning a line, and what it does in a folder, with the project there when there is one, on the words typed after it. |
| `rows` | 29 | The rows of the table, those of each kind one after the other. |
| `starting rows` | 33 | The commands that make a project. |
| `package rows` | 40 | The commands on the packages of a project. |
| `build rows` | 48 | The commands that build and run. |
| `source rows` | 58 | The commands on the sources of a project. |
| `tool rows` | 65 | The commands that say what there is. |
| `leaving words` | 77 | The words that end the prompt. |
| `run typed` | 84 | The words typed after `stable`, or on a line of its prompt: a command, else a task of the project, else a plugin by its name. |
| `run row` | 92 | What a row does, on the project and the words after the command. |
| `run named plugin` | 95 | A plugin run by its name; a word that names nothing is refused. |
| `on project` | 101 | A command that needs the project of the folder. |
| `format asked` | 105 | The sources of the project written, or the files named. |
| `show help` | 113 | The forms of every command with their meaning. |
| `show form` | 120 | A form and its meaning in two columns; a form wider than its column has its meaning on the line below. |
| `show version` | 128 | The version of the toolchain. |
| `show tasks` | 133 | The words of every command, then the tasks of the project. |
| `say reloaded` | 140 | The project is read again before each command, so all there is to do is to say which it is. |

## `stable/prompt.ridgun` (51 lines)

The prompt of `stable` (FR-TOOL-006): a line read, its command run, and the next, until one that leaves.

| Function or type | Line | What it does |
|---|---|---|
| `open prompt` | 17 | What the prompt says first, then its lines. |
| `greet` | 23 | The project of the folder said, or that there is none. |
| `blue text` | 32 | The text of the prompt, in its colour. |
| `lines read` | 38 | The lines entered so far, the newest first, go from one line to the next. |
| `line run` | 45 | The project is read again before each command, as the one before may have made or changed it. |

## `stable/building.ridgun` (227 lines)

What a project builds: its programs and its library, for this machine or for another; a program run, built again only when a source changed; the programs installed; what a build left taken away. ── What there is to build ── A program: its name and the file its `main` is in. The programs of a project: one for each folder of its sources with a `main`; with none, the main entry.

| Function or type | Line | What it does |
|---|---|---|
| `Program` | 25 | A program: its name and the file its `main` is in. |
| `programs` | 28 | The programs of a project: one for each folder of its sources with a `main`; with none, the main entry. |
| `programs in folders` | 33 | The programs of the folders below the sources that have a `main`. |
| `program named` | 36 | The program of a name: its entry is `<sources>/<name>/main`. |
| `BuildFor` | 42 | Where a build is for: this machine, or another by its name. |
| `machines` | 45 | The machines `stable build all-targets` builds for. |
| `ending for` | 48 | The end of the name of a program on the machine it is for: `.exe` for Windows. |
| `words for` | 54 | The words of `ridgunc build` that say the machine. |
| `said machine` | 58 | The machine as a message says it; nothing for this one. |
| `build program` | 64 | A program built into a folder. What is built for this machine keeps the mark of its sources, so a run after it builds nothing. |
| `build each` | 79 | How many of the programs were not built, as a status. |
| `build everywhere` | 82 | Every program for each of the machines, each machine in its folder of `<output>/dist`. |
| `build library` | 86 | The library of a project, in one bundle. |
| `library entry` | 96 | The file a library starts at: the one named, or the one of that name in the sources, or the main entry. |
| `BuildAsked` | 107 | What the words after `build` ask: every program, or one, for a machine; every machine; the library, or one. |
| `build asked` | 109 | What the words after `build` ask. |
| `first word` | 121 | The first of some words, if any. |
| `build` | 125 | What was asked, done: its status. |
| `mark of` | 140 | The file of the mark of a program. |
| `digest` | 143 | The number of some bytes: SipHash-1-3 with a key of `stable`. |
| `source mark` | 146 | The mark of the sources there are now, with that of the compiler. |
| `compiler mark` | 151 | The number of the bytes of the compiler; its name when it is one of the `PATH`. |
| `files marked` | 158 | The files a build reads below a path. `.stable/deps` is read on purpose: tests and scripts write the libraries there without `stable deps`, also twice in one second. |
| `mark sources` | 164 | The mark written beside a program built for this machine. |
| `is current` | 170 | Whether a program is there and was built of the sources there are now. |
| `run program` | 176 | The first word names a program, when there is one of that name; without it, the main entry is run with every word. |
| `run built` | 181 | A program run, built before when its sources changed. |
| `install` | 192 | Every program of the output folder goes to `bin/`, and to `~/.local/bin` unless a link has its name there. |
| `is program` | 202 | Whether a file may be run by its owner. |
| `install file` | 205 | A program put in `bin/`, and in the folder of programs of the user unless a link has its name there. |
| `file put in place` | 212 | The old file goes first: a program that runs cannot be written over. |
| `clean` | 219 | Takes away what a build leaves in the output folder. |
| `is left by build` | 225 | Whether the name of a file is one of those a build leaves. |

## `stable/checking.ridgun` (85 lines)

The sources of a project checked, and written in the layout of the language; the project said in a page. ── `stable check` ──

| Function or type | Line | What it does |
|---|---|---|
| `check project` | 21 | Every source of the project checked, and how many have errors. |
| `check file` | 29 | A source checked and said: whether it is well. |
| `format sources` | 41 | Every source of the project, and its build file, when no file is named. |
| `format files` | 47 | The compiler formats them all in one run (FR-TOOL-008); a file that does not read is left as it is. |
| `FormatDone` | 57 | What the compiler did to a file, by the word its line starts with. |
| `format said` | 59 | What the compiler did to a file, said, from its word and its path. |
| `show project` | 72 | The page of `stable info`. |

## `stable/testing.ridgun` (91 lines)

The tests of a project: each file of the test folder whose name says so, built and run, in any folder below it. The files whose name says they are a test, below a folder. ── The operations of the processor (FR-COMP-034 point 7, ADR-0017 point 7) ── An `arch ::` function with a variant runs other code on a processor that has the instruction. So the tests of a project that has one run twice: as they are, and with RIDGUN_CPU=2, which takes the portable definitions. And an operation with a variant that no test calls stops `stable test`. With none in the project, no test is asked. The operations of some lines that are not among those called, each by its words.

| Function or type | Line | What it does |
|---|---|---|
| `test files` | 19 | The files whose name says they are a test, below a folder. |
| `is test name` | 22 | Whether the name of a file says that it is a test. |
| `untested` | 31 | The operations of some lines that are not among those called, each by its words. |
| `say untested` | 37 | The message for an operation that no test calls. |
| `test project` | 42 | The suites run, once every operation with a variant has a test. |
| `run suites` | 52 | Every suite run, and how many passed. |
| `say twice` | 62 | The message for a project whose suites run twice. |
| `run suite` | 67 | A test built where the project builds, run, and taken away: whether it passed. |
| `say passed` | 80 | The result of a suite, in a line. |
| `agrees` | 85 | The run with the portable definitions. `sys exec` adds the variable to what the program sees, with no shell. |

## `stable/newproject.ridgun` (104 lines)

A new project: the files it starts with, as data. A file of a new project: its path, and its lines. `@` stands for the name of the project in both. ── What a project starts with ── The folders a project starts with, those of its files aside. Files every repository of a project has, unless the folder has its own. GitHub does not know Ridgun and labels a

| Function or type | Line | What it does |
|---|---|---|
| `FirstFile` | 18 | A file of a new project: its path, and its lines. `@` stands for the name of the project in both. |
| `first files` | 22 | The files a new project starts with, by what it builds. |
| `first folders` | 27 | The folders a project starts with, those of its files aside. |
| `repository files` | 32 | Files every repository of a project has, unless the folder has its own. GitHub does not know Ridgun and labels a repository with whatever other language it finds: no label is better than a wrong one. |
| `value lines` | 36 | A value of a build file, as three lines. |
| `build lines` | 39 | The build file of a new project. |
| `program lines` | 45 | The source of a new program. |
| `library lines` | 48 | The source of a new library. |
| `greeting lines` | 51 | The function both write first. |
| `program test lines` | 54 | The test of a new program. |
| `library test lines` | 57 | The test of a new library. |
| `assertion lines` | 60 | The two lines a test asks a value with. |
| `write first` | 70 | A file of a new project written, unless it is there. |
| `start project` | 73 | The folders and the files of a new project made in a folder. |
| `said builds` | 80 | What the project builds, as the message says it. |
| `builds asked` | 85 | What the words of `new` and `init` ask to build. |
| `new project` | 91 | `stable new [--lib] <name>`: a project in a folder of its name. |
| `started in place` | 98 | `stable init [--lib]`: a project in the folder `stable` runs in, named as the folder. |

## `stable/dependencies.ridgun` (258 lines)

The packages of a project (ADR-0003): `build.ridgun` lists their names, `omni` installs them and records each in `omni.lock`, and `stable` copies what `omni` installed under `.stable/deps`, where the compiler reads it. `stable` never downloads. A developer may read a package from a checkout of its own (ADR-0005). ── What a project asks for ── A package asked for as it is written, `name` or `name@version`; no version is any.

| Function or type | Line | What it does |
|---|---|---|
| `Wanted` | 24 | A package asked for as it is written, `name` or `name@version`; no version is any. |
| `wanted` | 26 | A package asked in the build file: its name, and its version after `@`. |
| `declared packages` | 31 | The packages the build file lists. |
| `Locked` | 37 | A package of `omni.lock`: its name, its version, and the library file or the folder it was installed in. |
| `locked packages` | 40 | A line of the lock is `name\|product\|library\|version\|digest\|artifact`. |
| `locked read` | 43 | A package of `omni.lock` read from its fields. |
| `synchronize packages` | 47 | Every package a project names is made ready, in its order, up to the first that cannot be. |
| `say when none` | 55 | The message for a project with no packages. |
| `each ready` | 59 | The packages made ready one after the other, up to the first that fails. |
| `package ready` | 65 | A package made ready from its link, or from what `omni` installed. |
| `is path or address` | 75 | Whether a name is a path or an address, which are not allowed. |
| `not installed` | 78 | The message for a package `omni` did not install. |
| `locked ready` | 81 | A package `omni` installed made ready, when its version is the one asked. |
| `library ready` | 88 | A package put in `.stable/deps`: a bundle is only looked for, a folder is copied. |
| `folder ready` | 97 | A package that is a folder: copied under `.stable/deps`, with its bundles beside it. Nothing goes to the sources of the project (FR-TOOL-002 AC7). |
| `bundles in` | 111 | The library files of a folder. |
| `copy bundles` | 116 | The bundles of the first folder that has any: the one of the package always, another unless a package of its name is there as a folder. A `.rglib` beside a `.ridgunlib` of its name is a build from before 1.0.10, and is not copied. |
| `is newest` | 121 | Whether a bundle is the newest of its name beside it. |
| `bundle name` | 125 | The name of a bundle without its ending. |
| `add package` | 131 | The build file takes the name once the package is ready, so an addition that fails leaves it as it was. |
| `package added` | 139 | A package put in the list of the build file. |
| `write packages` | 146 | Only the bytes of the list change, where the compiler read it (FR-TOOL-007 point 4); a file without the list gets its declaration at the end. |
| `packages declaration` | 158 | The declaration of a list of packages, for a build file that has none. |
| `DevLink` | 166 | A link of a developer: the package and the folder it is built from. |
| `home folder` | 168 | The home folder of the user. |
| `file of links` | 171 | Where the links are kept, outside every project. |
| `dev links` | 174 | The links there are. |
| `link read` | 179 | A link read from its line. |
| `write links` | 182 | The links written. |
| `link named` | 187 | The link of a package, if it has one. |
| `linked ready` | 192 | A linked package copied from its folder, with a warning. |
| `wrong in link` | 200 | Why a link cannot be used, or nothing. |
| `own name of` | 211 | The name a folder gives itself in its build file. |
| `holds unsafe` | 216 | Characters a link may not hold: the file of the links is written in lines and marks, and a path of theirs is said in commands a person copies. |
| `develop` | 219 | What the words after `dev` ask, done. |
| `full folder` | 225 | A folder by its path from the root of the disk. |
| `link made` | 232 | A link made, once its folder is a project of that name. |
| `other links` | 240 | The links but that of a package. |
| `link removed` | 243 | A link taken away. |
| `show links` | 250 | The links, a line each. |

## `stable/owntasks.ridgun` (119 lines)

The tasks a project adds to `stable`: a value named `task <words>` of its build file or of a plugin, whose text is a command of the shell; and the plugins, each a program of its own. A task: its words, its command, and the file it is of. ── Found ──

| Function or type | Line | What it does |
|---|---|---|
| `OwnTask` | 21 | A task: its words, its command, and the file it is of. |
| `own tasks` | 25 | The tasks of the build file, then those of the plugins. |
| `tasks of plugin` | 28 | The tasks the file of a plugin declares. |
| `tasks among` | 31 | The tasks among some values: those whose name starts with `task`. |
| `task made` | 34 | A task of its declaration. |
| `plugin files` | 38 | The plugins the build file names, then those in the folders of plugins, each once. |
| `plugin path` | 44 | The file a plugin is in: the one named, or the one of that name where plugins are kept. |
| `task asked` | 53 | The task the words typed ask for, with the words after its name: the one of the longest name, the first of two as long. The name is typed in words, or in one word joined by `_`. |
| `words after name` | 58 | A task with the words typed after its name, when the words start with it. |
| `longer task` | 65 | Of two tasks that match, the one of the longer name; the first when they are as long. |
| `run own task` | 73 | A task is a command of the shell, the one thing `stable` gives to it, with the words typed after its name. |
| `run plugin` | 80 | A plugin is built where the project builds, run, and taken away. |
| `builds in` | 90 | The output folder of the project, or the usual one without a project. |
| `is strict` | 94 | Whether the project asks for strict mode. |
| `show own tasks` | 100 | The tasks of the project, said. |
| `show each task` | 106 | A line for each task, or how to declare one. |
| `show plugins` | 110 | The plugins, said. |
| `show each plugin` | 116 | A line for each plugin, or how to add one. |

## `stable/project.ridgun` (104 lines)

The project of a folder, as its `build.ridgun` declares it: its values, each of its kind or a stop with the reason and the place (FR-TOOL-007 point 2). What a project builds: programs, or a library. A project, with every value its build file declares: its tasks and its plugins are among them. The project of the folder `stable` runs in, or nothing when it has no build definition.

| Function or type | Line | What it does |
|---|---|---|
| `Builds` | 20 | What a project builds: programs, or a library. |
| `Project` | 23 | A project, with every value its build file declares: its tasks and its plugins are among them. |
| `found project` | 26 | The project of the folder `stable` runs in, or nothing when it has no build definition. |
| `declared project` | 31 | The project the values of a build file say, each value missing by its usual one. |
| `values declared` | 38 | The values of the build file of a project; none without one. |
| `output folder` | 43 | Where a build goes when no project says it. |
| `built kind` | 46 | What a project builds, by the word of its build file. |
| `kind word` | 50 | The word for what a project builds. |
| `value named` | 57 | The value of a name, the first when it is written twice. |
| `literal of` | 63 | The literal of a name, or nothing when the file does not write it; code in its place stops `stable`. |
| `literal held` | 68 | The literal a value holds; code stops `stable`. |
| `text of` | 76 | A text by its name, or the one given when the file has none. |
| `texts of` | 83 | A list of texts; a text is the list of its words (`plugins = "web openapi"`). |
| `truth of` | 90 | A truth by its name, or the one given when the file has none. |
| `stopped` | 99 | A value of another kind than the one needed stops `stable`. |

## `stable/asking.ridgun` (111 lines)

What `stable` asks of the compiler, which it runs and never holds (ADR-0001): the values of a build file, the modules of a folder, the operations of the processor, files formatted, a program checked or built. `sys exec` gives the status of a program and not what it prints, so an answer comes in a file of `.stable`. ── Which compiler ── The compiler asked: the one RIDGUNC names; the one beside `stable`, a candidate first; the one of the project; the one of the PATH.

| Function or type | Line | What it does |
|---|---|---|
| `compiler path` | 25 | The compiler asked: the one RIDGUNC names; the one beside `stable`, a candidate first; the one of the project; the one of the PATH. |
| `beside stable` | 34 | The compilers in the folder `stable` was started from, when its first word says a folder. |
| `asked` | 42 | The status of a command of the compiler and the lines it gives. |
| `text left` | 52 | What the compiler wrote; nothing when it stopped before it wrote. |
| `lines or stop` | 59 | The lines of a question that has an answer for every file that reads; the compiler has said why for one that does not, and `stable` stops there. |
| `values in file` | 67 | The values a build file declares (FR-TOOL-007), asked of the compiler each time: who needs them twice keeps them. |
| `gathered values` | 72 | The values of the lines of an answer. |
| `modules below` | 76 | The source files below a folder, at any depth; none when it is not there. |
| `operations told` | 83 | The operations of the processor with a variant that some files declare, or call, by the word asked with: a line each, the same for one operation whoever is asked. |
| `second part` | 88 | What stands after the first tab of a line. |
| `format lines` | 92 | What the compiler did to each file it was given to format, a line each. |
| `strict words` | 98 | The word for strict mode, when it is asked. |
| `checks well` | 102 | Whether the compiler finds no error in a file. |
| `builds well` | 106 | Whether the compiler built `out` of an entry, by the options given. |

## `stable/answers.ridgun` (94 lines)

The lines of `ridgunc values` read back into the values they say (common/filevalues writes them). It reads the answer of the compiler, one literal in one form, and no source. Each reader takes a text and a place in it, and gives what stands there with the place after it, or nothing when what stands there is not of its form. A line read back, or nothing for a text that is no such line. What a declaration holds, with the place its name ends at: the first ` = ` with a literal up to the end of the

| Function or type | Line | What it does |
|---|---|---|
| `value line read` | 18 | A line read back, or nothing for a text that is no such line. |
| `value line from` | 23 | The rest of the line of a value, once its first byte is known. |
| `held value read` | 32 | What a declaration holds, with the place its name ends at: the first ` = ` with a literal up to the end of the line, or the first ` is code at `, from byte `i` on. A name holds neither. |
| `stands at` | 41 | Whether a text has a piece at a place. |
| `literal read` | 44 | A literal at a place, by the character it starts with. |
| `text read` | 57 | A text from its byte `i` to its closing quote; `from` is where the piece being read starts, and `pieces` are those before it, the last first. |
| `escape read` | 66 | The byte an escape at a place stands for. |
| `literals read` | 72 | The values of a list from its next one to its closing bracket; `met` are those before it, the last first. |
| `signed number read` | 78 | A whole number at a place, with its sign. |
| `whole number read` | 85 | A row of digits at a place, as a number. |
| `digits stop` | 90 | The place after the digits that start at a place. |

## `stable/folders.ridgun` (155 lines)

Paths, files and folders, by calls of the system and no shell: Windows has no `sh`. ── Paths ── The place of the last mark that parts the folders of a path, `/` or `\`, before the place `to`; -1 with none. The last name of a path. The folder a path is in, by its writing: "" when it names none.

| Function or type | Line | What it does |
|---|---|---|
| `last mark` | 18 | The place of the last mark that parts the folders of a path, `/` or `\`, before the place `to`; -1 with none. |
| `base name` | 25 | The last name of a path. |
| `parent folder` | 29 | The folder a path is in, by its writing: "" when it names none. |
| `name of program` | 35 | The name of the folder a program's `main` is in, which is the name of the program. |
| `exe ending` | 39 | What the file of a program ends with, by the system it runs on. |
| `host ending` | 45 | The end of the name of a program on this machine. |
| `is source file` | 50 | Source and library files (ADR-0010): `.ridgun` and `.ridgunlib`; the names before 1.0.10, `.rg` and `.rglib`, are still read, after the new ones. |
| `is library file` | 53 | Whether the name of a file is that of a bundle. |
| `source path of` | 57 | The source file of a path written without its ending: the one there, and `.ridgun` when there is none. |
| `build file in` | 63 | The build definition of a folder. |
| `build file` | 67 | The build definition of the folder `stable` runs in. |
| `names in` | 73 | The names in a folder, in the order of their bytes; none when it is no folder. |
| `sorted texts` | 78 | Texts in the order of their bytes. |
| `ensure folder` | 84 | A folder with those above it that are missing. |
| `stop unless written` | 92 | A file that could not be written stops `stable`: what comes next would build on it. |
| `write new file` | 98 | A file written unless it is there. |
| `rewrite file` | 104 | A file of the user with a new text: whole, or as it was. |
| `discard file` | 109 | A file taken away, if it is there. |
| `remove tree` | 113 | A folder with all it holds; a link is taken away and not followed. |
| `copy file` | 121 | A file copied with its rights. |
| `copy tree` | 129 | A folder copied with all it holds but what has one of the names in `skip`, at any depth. |
| `words of` | 140 | The words of a text: what stands between its spaces. |
| `words from` | 143 | The words of a text from a place on. |
| `parted` | 151 | What stands before the first `mark` of a text and after it; the whole text and nothing when it has none. |

## `stable/console.ridgun` (61 lines)

What `stable` says: a line with its tag in colour. Everything it prints of its own goes through here. A tag between brackets, its word in colour.

| Function or type | Line | What it does |
|---|---|---|
| `Colour` | 11 | The colours of a message. |
| `colour code` | 13 | The number of a colour for the terminal. |
| `painted` | 20 | A tag between brackets, its word in colour. |
| `log tagged` | 25 | A message after its tag in a colour. |
| `log info` | 28 | A message of what is being done. |
| `log warn` | 31 | A warning. |
| `log error` | 34 | An error. |
| `log success` | 37 | A message of what was done. |
| `log item` | 41 | One thing of several: its tag two columns in, and what is said at one column whatever the tag is. |
| `log ok` | 44 | The line of a thing found well. |
| `log section` | 47 | The title of a part of a page. |
| `refused` | 51 | Why a command does not do what it is asked, with the status it ends with. |
| `well done` | 57 | What a command did, with the status of one that ends well. |
