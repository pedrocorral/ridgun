# driver/: the commands that build

Source: `src/main/ridgun/lib/driver/` (08 step 0, TASK-0167, 1.1.68.23). Four files, one job each
(02, the table of folders): `pipeline` (the commands), `cache` (the kept executables), `jobs` (the
outside tools), `cli` (what a build is asked from the environment). `ridgunc/main.ridgun` calls the
entries of `pipeline`.

## Why the driver, and why now
01 S2: no stage does input or output, reads the clock or the environment; only `driver/` does. Up to
1.1.68.22 the composition of the build lived in `cpuops.ridgun` and `compiler.ridgun`, the run of the
LLVM tools in `llvm.ridgun`, the writing of a bundle in `emit.ridgun` and of an executable in
`elf64.ridgun`; `x86_64.ridgun` and `llvm.ridgun` read `RIDGUN_RUNTIME`, `RIDGUN_KEEP_IR` and
`RIDGUN_ONE_FILE` where they wrote code. A stage that reads the environment gives two programs for one
source (01 S3). Now the environment is read once (`build options`) and reaches the back end as
values: the LLVM back end gives its IR as a value (`RLlvmIr`, `llvm.md`) and the x86-64 encoder takes
the choice of runtime as a parameter (`elf of x8664`).

Decided against: a global option the back end asks (it is the environment again under another name);
keeping the tool runs in `llvm.ridgun` until step 5 (the I/O ratchet would count them as a stage's,
and step 5 replaces the script anyway: moving it now costs a move, not a rewrite).

What this step leaves for others:
- 0.2b (TASK-0169): the refusals inside the stages (the ARM64 limits, `arm64 checked`, `unsigned
  target error`, the wasm runtime checks, the internal errors of `elf64` and `pe64`) still print and
  exit; they become `Diag` and `ice`, which need `common/diag` (0.4, TASK-0168). Done in 1.1.68.29:
  no stage ends the process. What the target cannot give a program is refused by the driver before
  any writer runs (`refused by target`); what the compiler's own tables hold (the wasm runtime, the
  x86-64 jump table, the Windows syscall sites) is proved once by TS-COMP-052, and the writers are
  total on it.
- step 5 (TASK-0176): the build script becomes tool records run without a shell, and the parts of
  ADR-0015 become chunks of the call graph kept by the driver (07).

## pipeline
| Function | What it does | Notes |
|---|---|---|
| `disk world` | What the loader of the program reads, from the disk: `disk text`, `list dir`, the working folder (`sys getcwd`), the home folder (`home folder`) and the `build.ridgun` of the working folder (`rg world`, front/meaning/modules). | 04 stage 3: the driver gives the reading, the stage does no I/O. Up to 1.1.68.29 the loader read them itself; that was the last I/O of a stage (the I/O ratchet is 0 outside `driver/`). |
| `disk text` | The text of a file of the disk, or none when no entry of that path is there or it is a folder; an empty file is a file (FINDINGS E90). | |
| `disk entry` | What `file lstat` says of a path (FR-VM-002): no entry, or a folder, is no file; else the text `read file` reads. | An entry that is a link is read through `read file` (ASSUMPTIONS A46). |
| `home folder` | `HOME`, else `USERPROFILE` (Windows). | Moved from the loader (`resolve parser home dir`). |
| `read by stages` | The program whose entry is a path, with its text, read by stages 1 to 4 (`stages of` after `load sources`): its files, rows, signatures and the functions of N, with what each stage said. | 1.1.68.155. Every command that reads a program (`build`, `--so`, `--lib`, `check`, `run`, `steps`, `struct`) calls it, or `stages of` after the files are loaded; up to 1.1.68.155 they called `load from disk` and the old reader (TASK-0194). |
| `stages of` | The files of a program, read by stages 3 and 4. | 1.1.68.156: the build keys its cache on the files before it reads them. |
| `adapted` | The program N gives, written as the old tree by adapter A2: what the checker and the lowering take until they read N (08). | 1.1.68.155 |
| `strict errors` | The errors of `--strict` of a program read by stages (`check strict program`, front/check/typecheck), over the files no library brought and the functions A2 gives of them (ASSUMPTIONS A39). | 1.1.68.156 |
| `loaded sources` | The paths and texts of the files read, the prelude first (file 0): the table the diagnostics are said with. | 1.1.68.156 (it was in ridgunc/main) |
| `reading said` | Prints what reading the program said (`report.lines`, the place of each diagnostic in its file) and gives the status of the run: 1 when one stops it. | 1.1.68.156: one place for every command. |
| `stop status` | 1 when a diagnostic stops the run, else 0. | |
| `loaded key`, `lib mark` | The key of the cache of executables: the path and the text of each file read, a library marked. | 1.1.68.156, in place of `graph source` of the old loader. |
| `build native executable` | `build native target executable` for `x86_64-linux`. | `ridgunc run` and `ridgunc build` call it. The twin `build native fast executable` is gone (law 7). |
| `build native target executable`, `build native target text` | Reads the options once (`build options`) and the text of the file; an empty or missing file is an error; else loads the files (stages 1 and 3a) and builds them through the cache (`build native target keyed`). | The entry of `build --target`. |
| `exe cache path` | The file of the cache for this build, or "" when the options keep none. Reads the bytes of the compiler (`/proc/self/exe`) only when there is a folder. | |
| `build native target keyed` | A copy from the cache, when it has the file; else the build, kept when it gives 0. | |
| `build native target read`, `build native target said`, `build native target placed` | Reads the files by stages 3 and 4 (phase "parse"); what the reading says is printed, and a program it stops is not built; else A2 gives the program to the checker (phase "typecheck and analysis"). | 1.1.68.156 |
| `build native target after check` | No functions, or no `main`: an error. Else lowers the program. With type errors: prints them. | |
| `build native target lowered` | The faults of the compiler that the lowering recorded stop the build (`internal errors said`, status 70); else writes the code of the processor operations once. The verifier runs later, on the program on its target (`build targeted`). | |
| `internal errors said` | Prints each fault of the compiler as `[ridgunc] internal error: … Please report it with the source that gave it.` and gives 70: the one place that says an internal error of the lowering (02, the driver). | |
| `build native so lowered` | The faults the lowering recorded stop a shared library too. | |
| `has main fn` | True when a function is named `main`. | |
| `build native target with cpu` | With no error in the processor operations: checks the built-ins of the target (`builtin errors for`); else prints the errors. | |
| `build native target supported` | With no error: builds for the target named; else prints them. | |
| `build for target` | "" is an unknown target; any other gets the program on the target (`on target`). | |
| `build targeted` | The verifier of the native program (`lowered faults`) runs once, on the program the back end gets; a fault stops the build with an internal error; then what the target cannot give the program (`refused by target`) stops it with an error (`build allowed`); else `build on back end`. | Up to 1.1.68.27 it ran on the program before `on target`, and each back end stopped itself on an instruction it does not take (`back end fault`) or on a label or function it did not find (`lookup label offset`). |
| `build allowed`, `build so allowed` | No refusal: the back end writes the file; else `refusals said`. | |
| `refusals said` | Prints each refusal of the target as `[ridgunc build] Error: …` and gives 1. | Up to 1.1.68.28 the page hashes were refused here and the ARM64 limits in the back ends (`arm64 checked`, `arm64 reached`), which ended the process. |
| `build on back end` | The format of the target chooses the back end: `llvm` builds with LLVM; any other writes the file of `file for format` with the runtime the options say. | |
| `verified` | The faults of the native program (`lowered faults`), with the time the verifier took (`--timings`: "verify the native program"). | |
| `build so for target`, `build so targeted` | The same for a shared library: the program on the target, if the verifier finds no fault in it and the target refuses nothing of it, is written by `so for format`. | Up to 1.1.68.27 `emit so elf for target` and `so for target` (back/out/emit) did it, and a refusal ended the process there. |
| `unknown target error` | Prints the target and the names of the targets; gives 1. | |
| `build llvm x8664 executable` | With every LLVM tool: the LLVM build (`jobs`); else the pure encoder. | |
| `build x8664 without llvm` | The x86-64 encoder writes the program and a note names the missing tools; a program with processor operations stops (FR-COMP-043, FR-COMP-034). | |
| `write elf64 executable` | Writes the bytes and makes the file executable (mode 0755). | |
| `build native target so library` … `build native so checked` | The same line for a shared library: read by stages (`build native so text`, `build native so said`), check, lower every function as a root (`lower library to native`), `emit so elf for target`. | |
| `write so bytes` | No bytes (Linux, ADR-0016): an error; else writes the file. | |
| `write rglib file`, `write rglib file text`, `write rglib said`, `write rglib after check` | The line of a library bundle: read by stages, check, `rglib payload` (`emit.ridgun`) with the files read, write. | 1.1.68.156: the bundle is written from the files of stage 3a (`bundle v2 text`, front/meaning/files) |

## cache
The rule of the cache of executables is the comment at the head of the file: the name of a kept file
holds the texts of the files a build loads, the bytes of the compiler, the target, `RIDGUN_RUNTIME`
and whether the LLVM tools are there.

| Function | What it does | Notes |
|---|---|---|
| `exe cache dir` | `$XDG_CACHE_HOME/ridgun/execache`, else `$HOME/.cache/ridgun/execache`, else "". | |
| `exe cache name` | "" without a folder, without the bytes of the compiler or without a source. Else `exe cache join` of two marks of the source and one of the compiler. | |
| `exe cache join` | "" when a mark is 0; else `<dir>/<a>.<b>.<c>.<target>.<runtime><.llvm or .plain>`. | |
| `exe cache mark` | 64 bits of a text under a key of 16 bytes (`siphash13 range`). | |
| `exe cache tools` | `.llvm` or `.plain`. | |
| `exe cache copy` | Copies a kept file to the output and marks it used; False without a name or a file. | A shell line (step 5 makes it a tool record). |
| `exe cache keep` | After a build that gave 0: keeps the output under a temporary name, renames it, removes the old files of the folder. Gives the status back. Without a name: nothing. | |

## cli
| Function | What it does | Notes |
|---|---|---|
| `BuildOptions` | A record: `keep_ir_at`, `ir_one_file`, `runtime_name`, `kept_exe_dir`, each read by its name (`keep_ir_at opts`). | 03: a type of more than three parts has named fields. 1.1.68.23 had four positional parts, against that rule (an implementation error, repaired in 1.1.68.24). |
| `build options` | Reads `RIDGUN_KEEP_IR`, `RIDGUN_ONE_FILE`, `RIDGUN_RUNTIME`, `RIDGUN_NO_CACHE`, `XDG_CACHE_HOME`, `HOME` and `--timings`, once. | The one place a build reads them. |
| `asked cache dir` | "" with `--timings`, with a kept IR or with `RIDGUN_NO_CACHE`; else the folder. | |
| `ir in one file` | True with `RIDGUN_ONE_FILE` or a kept IR. | |
| `ir runtime on` | False when `RIDGUN_RUNTIME` is `old`. | |

## jobs
The LLVM build of an executable: the IR, the runtime object and the linker script are written in
work files, and a shell script runs `opt`, `llc` and `ld` on them. A large program is written as
parts (ADR-0015) that the script compiles together, keeping each object in a cache. The tools are
read by their full path; the build needs them all.

| Function | What it does | Notes |
|---|---|---|
| `RLlvmTool`, `tool path`, `host llvm tools` | The five programs the script runs (`opt`, `llc`, `ld`, `llvm-as`, `llvm-link`) by their full path, each written once. | |
| `check host llc fd`, `missing host llvm tools`, `has host llvm toolchain` | A tool is there when its file opens; the build with LLVM needs every one. | |
| `rt fingerprint` | A number from bytes; the name of the script holds it, so another script is never a stale copy. | |
| `ir runtime object path`, `ensure ir runtime object` | The object of the IR runtime (`x86rt.ridgun`), written once to a file named by its id, through a name of this process and a rename. | |
| `ir build script text`, `ir build script location`, `ensure ir build script file` | The build script and its file. | Step 5 replaces it with tool records. |
| `ir runtime linker script` | The linker script: everything in one load segment from 0x400000, headers first. | |
| `keep llvm ir` | Writes a copy of the IR where `RIDGUN_KEEP_IR` says. | |
| `write llvm ir`, `write ir parts` | One text to the `.ll` file (and its copy), or each part into the folder of the parts (made with mode 0700). | |
| `build llvm ir runtime executable` | Writes the work files, runs the script, and `finish llvm link`. | |
| `finish llvm link` | Removes the work files; with 0 makes the output executable, else prints the failure and gives 1. | |
| `check chmod status` | 0 for status 0, else 1: the status of making the output executable (from `back/out/elf64` in 1.1.68.26: it reads what the system said, which is the driver's). | |

### The build script (`ir build script text`)

Steps, in order:

1. `jobs` is `$RIDGUN_JOBS`, or `nproc` when it is not set.
2. Plain path, when the file `$base.d/part0` does not exist (ridgunc wrote one file): `/usr/bin/opt -O2` to `$base.bc`, `/usr/bin/llc -O2 -filetype=obj` to `$base.o`, `/usr/bin/ld -n --no-warn-rwx-segments -T <lds> $base.o <runtime object> -o <out>`; the script exits with that status. The cache is not used on this path.
3. Cache folder: `$XDG_CACHE_HOME/ridgun/objcache`; else `$HOME/.cache/ridgun/objcache`; else `/tmp/__rg_objcache`. It is exported as `RG_CACHE`. The script makes the folder and the work folder `$base.d`.
4. Bounds of the cache: every `*.o*` file not modified for 2880 minutes (two days) is deleted; then, when `du -sm` of the folder is over 2048 (2 GB), every `*.o*` file not modified for 120 minutes (two hours) is deleted. A hit runs `touch -c` on the object, so "not modified" means "not used".
5. Work files of killed builds: entries of `/tmp` named `__rg_llvm_*`, except `__rg_llvm_rtobj_*`, older than 180 minutes are removed with `rm -rf`.
6. `RG_LLVM` is the first 12 characters of the md5 of `/usr/bin/llc --version`.
7. In `$base.d`: `/usr/bin/llvm-as inl.ll -o inl.bc`, then `inl.ll` is removed (so that `part*` names only the parts).
8. For each `part*` file, `xargs -P $jobs` runs: `/usr/bin/llvm-link <part> inl.bc --only-needed -o <part>.l`; the key is the md5 of `<part>.l` (32 characters), a dash, and `RG_LLVM`. When `$RG_CACHE/<key>.o` exists and is not empty, it is copied to `<part>.o` and touched. Else `/usr/bin/opt -O2` and `/usr/bin/llc -O2 -filetype=obj` make `<part>.o`, which is copied to `$RG_CACHE/<key>.o.tmp<pid>` and renamed to `$RG_CACHE/<key>.o`. A failure removes `$base.d` and exits with 1.
9. `/usr/bin/ld -n --no-warn-rwx-segments -T <lds> $base.d/part*.o <runtime object> -o <out>`; `$base.d` is removed; the script exits with the status of `ld`.

Facts from the comment: the cache is in the cache folder of the user, not in `/tmp`, which is memory on many systems. Up to 1.0.58 it was `/tmp/__rg_objcache` with a bound of seven days only: 11 GB of memory in three days of work (2026-11-22). The key of an object holds the hash of the part (with `inl.bc` linked in) and the LLVM version; the level is always `-O2`. `RIDGUN_JOBS` is the number of jobs of `xargs`; the number of parts is set by ridgunc (`part count`), not by the script.

## dumps (1.1.68.43, TASK-0183)
`ridgunc dump --stage N FILE` (01 §7, T1): the file read to stage N and printed by the printer of its type. A stage is a row of `stage dumps`, by the number 04 gives it, with the reading and printing of one file; the command looks the number up, and a number with no row is refused with the numbers that have one. Each step of 08 that writes a stage adds its row; this is the only path to a stage under work (08 principle 3). Decided against: a clause of `dispatch cli` for each stage (a new stage would touch the dispatch, and the refusal could not name the stages that have a dump).

| Function | What it does | Notes |
|---|---|---|
| `Dumped` | What a dump gives: the files it read from `dumped_from` (path and text, for the places of the diagnostics) and the text with the diagnostics. | 1.1.68.66: a stage after 3a reads every file the entry reaches, so the dump says which. |
| `stage dumps` | The stages that have a dump: its number and its reading and printing of the entry, in the world the driver gives (`RgWorld`). | Five rows: stage 2, stage 3b (1.1.68.66), stage 3c (1.1.68.67), stage 3d (1.1.68.68), stage 4 (1.1.68.97). |
| `surface dump` | Stage 2: S of the entry, file 1, with the place of each node and comment (`file placed`), and the diagnostics of stages 1a to 2. |  |
| `rows dump` | Stage 3b: the rows of every file the graph of the entry reaches (`load sources`, then `rows of files`), printed by `printed rows`, with the diagnostics of 3a and 3b; the files from 0, the prelude first. | 1.1.68.66, TASK-0188. |
| `scopes dump` | Stage 3c: the scope of every section of every file the graph of the entry reaches, printed by `printed scopes`, with the diagnostics of 3a, 3b and 3c. | 1.1.68.67, TASK-0189. |
| `signatures dump` | Stage 3d: the signature of every row of the sources the graph of the entry reaches, printed by `printed signatures` (front/meaning/sigsdump), with the diagnostics of 3a to 3d. | 1.1.68.68, TASK-0190. |
| `functions dump` | Stage 4: N, the function of every row of a function of the files the graph of the entry reaches (`read program`), in the order of the rows, printed by `function text` (front/meaning/dump), with the diagnostics of 3a to 4 and every fault the verifier of N finds in a function (`verify n`). | 1.1.68.97, TASK-0192. The verifier runs at each dump of the stage (02: each stage has its verifier). |
| `printer of` | The printer of a stage by its number; none for a stage with no dump. |  |
| `dumped stages` | The numbers of the stages that have a dump, for the words of a refusal. |  |
| `reading of` (ridgunc/main) | The entry read from the world of the disk and given to the printer; nothing when it is not there. | 1.1.68.66: up to then the dump read the file with `read file`, which gives "" for a path that is not there. |
| `show dump` (ridgunc/main) | Prints the text, then the diagnostics by the table of the files the dump read; status 1 when one stops a build, status 2 when the file is not there. |  |

## report (1.1.68.43, TASK-0183)
The diagnostics of a run as 02 point 2 asks: sorted by file and place and printed once, each by `lines` (common/diag, ADR-0035). `ridgunc dump` prints with it; the build prints through it from step 2 (TASK-0172), when the stages give `Diag`.

| Function | What it does | Notes |
|---|---|---|
| `source table` | The table of the files read: the number of each, its path, where its lines start. | Numbers from the one given, in order. |
| `lines` | The lines of the diagnostics, sorted by file and place. | One sort (`sort by ints`) by `place key` (common/span). |
| `place keys` | The key of each diagnostic, in order. |  |
| `lines of` | The lines of each diagnostic, in order. |  |
| `any stops` | True when one of the diagnostics stops a run (`stops build`). |  |

## lints (1.1.68.44, TASK-0183)
The files `ridgunc lint --root DIR FILES` is given (01 §9), read for `tools/lint`: each read to S (stage 2) and numbered in order, with its place under the root. The place is a fact of the path, text at the edge (02), so the driver says it and the lint reads words only (ASSUMPTIONS A28). `ridgunc/main.ridgun` reads the files, calls `read for lint` and `rule faults`, and prints what both give through `report`. driver/ may not import tools/ (S1), so the call of the lint is in `ridgunc/main.ridgun`, which stands above the line.

| Function | What it does | Notes |
|---|---|---|
| `read for lint` | Each file read to S and numbered from n, in order, with its place under the root; the diagnostics of reading them. |  |
| `place under` | Where a file stands under the root: the words of its folders and its name, a folder module (`x/mod.ridgun`) by its folder; Nothing outside the root or for a file that is not a source. The root with or without its last `/`. | Cuts the path at `/` with `pieces between` (front/read/lexer). |
| `no last slash` | The root without its last `/`. |  |
| `folder module` | The words of a path, `mod` as the name of its file taken as its folder. |  |
