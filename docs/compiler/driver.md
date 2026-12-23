# driver/: function reference

The commands that build (design 02, 01 S2): only `driver/` reads files, the clock and the environment, and runs outside tools. `pipeline` runs the line of stages (`stages`), refuses what the target lacks, and writes the executable by the generators of the row of the target: LLVM (the IR in parts by the graph of calls, each part compiled by `llc` and kept in the cache, linked with the object of the runtime), the encoder of the compiler (no outside tool), or the module of wasm32. `cache` keeps the built executables, `jobs` finds and runs the outside tools and keeps the objects of the parts, `settings` reads what a build is asked from the environment once, `dumps` prints each stage for `ridgunc dump`, `report` prints the diagnostics, `lints` runs the lints.

## `lib/driver/pipeline.ridgun` (475 lines)

| Function or type | Line | What it does |
|---|---|---|
| `disk world` | 53 | The disk, the working folder, the home folder and the `build.ridgun` of the working folder, as the loader of the program asks for them (`RgWorld`, front/meaning/modules; 04 stage 3: the driver gives the reading, the stage does no I/O). The two folders and the build file are read once a load. |
| `disk text` | 58 | The text of a file of the disk, or none when no entry of that path is there or it is a folder; an empty file is a file. |
| `disk entry` | 62 | What `file lstat` says of a path (FR-VM-002): whether an entry is there, and its kind. |
| `home folder` | 68 | The home folder: `HOME`, else `USERPROFILE` (Windows). |
| `read by stages` | 75 | The program whose entry is `path`, with the text `text`, read by stages 1 to 4, with what each stage said. |
| `loaded sources` | 79 | The paths and texts of the files read, the prelude first (file 0). |
| `diags said` | 83 | What the line of diags said of a program, printed the same way, and the status. |
| `stop status` | 88 | 1 when any diagnostic stops the build, otherwise 0. |
| `kept key` | 98 | The key of the cache of executables: all a build is made from but the compiler and the target, so two builds of one key say the same. It is the mode, then for each file read, in the order of reading, its path, whether it is of a library, the files its imports lead to, and its text. A program whose files gave an error has no key: the error is not in the files, and an executable kept for them would hide it. |
| `file key text` | 103 | A file as the key has it: its path, whether it is of a library, the files its imports lead to, its text. |
| `mode mark` | 106 | The mark of the strict mode in the key. |
| `lib mark` | 110 | The text " lib" for a library build and the empty text otherwise. |
| `build program` | 117 | `strict`: the rules of strict mode are checked over the files no library brought. |
| `build source` | 124 | Builds an executable from a source text: loads the sources (the phase "load source and imports" of `--timings`, which holds the lexer of every file: ADR-0036 point 7), reuses a cached executable when one matches, and otherwise runs the stages and keeps the result in the cache. |
| `exe cache path` | 138 | The file of the cache for this build (driver/cache), or "" when the build keeps none. |
| `build loaded` | 144 | Runs the front stages and the checks of stage 6 on the loaded sources, timing each, and goes on to the later stages with the status of the diagnostics. |
| `build checked` | 153 | Runs stages 7 to 9 (lowering, optimising, layout) when the checks said no stop, otherwise returns the status unchanged. |
| `build words` | 162 | The faults the verifiers of M and L found stop the build as internal errors (70). |
| `build started` | 169 | Checks that the program has a `main` without parameters and starts the build with the tools found, or says the error. |
| `main params` | 179 | The number of parameters of the functions that carry the link name of `main`. |
| `build by first` | 187 | The first generator of the row whose tools are there makes the code. LLVM passed over for a missing tool is said once, naming the tools (FR-COMP-043 AC-2); a program with processor operations is not built without LLVM (AC-3). |
| `build without tools` | 197 | Handles a build when some LLVM tools are missing: an error if they are required, otherwise a note and a build with the compiler's own encoder. |
| `has processor ops` | 213 | A program with processor code: a variant of a function for a processor (`arch ::`, FR-COMP-034), or a version of a round written for a set of features, into which variants are opened (16 R18); asked for x86_64-linux, it needs the tools of LLVM. |
| `is processor link` | 216 | Whether a link names processor code: a variant, or a function written for a set of features (`set written for`). |
| `build by encoder` | 229 | Builds with the x86-64 encoder of the compiler, refusing programs with processor operations. |
| `encoded and written` | 232 | Encodes and links the image of the program, timing it, and writes the file. |
| `encoded image` | 241 | The object of the program and the object of the runtime, linked where the script of `ld` loads a program, starting where the runtime starts. |
| `image written` | 247 | Writes the executable bytes of a linked image and sets them executable, or says the link faults and returns 1. |
| `build by wasm` | 259 | The module of the program: the runtime of wasm32 with the program put into it (back/out/wasm). |
| `module written` | 266 | Writes the bytes of a WebAssembly module to a file, or says its faults and returns 1. |
| `build with tools` | 277 | Writes the LLVM IR parts of the program and builds them with the tools found. |
| type `PartsMade` | 285 | The IR of the parts of a program, or what stage 10 could not write of it. |
| `build parts` | 287 | Keeps the IR texts when asked and builds them in a work folder, or says each fault of stage 10 as an internal error (70). |
| `kept ir` | 297 | RIDGUN_KEEP_IR=<file> keeps a copy of the IR of the program, every part as the build cut it, to read what a build made; the parts built are the same with it and without it. |
| `build in folder` | 301 | Compiles each IR part to an object (in parallel, through the object cache of the folder the build options give, none when it is ""), links the objects, then removes the work folder. |
| `objects linked` | 317 | Links the objects into the output, or says an error when any part failed to compile. |
| `linker status` | 324 | The status of the link: sets the output executable when the linker succeeded, otherwise says an error and returns 1. |
| `chmod said` | 330 | 0 when the change of mode succeeded, otherwise 1. |
| `part texts` | 340 | The IR of each part: the data of the pool first, then the parts of the functions; the part that holds `main` holds the start the runtime calls. The faults, and no text, when a function has a statement with no form (`module faults`) or the walk of the graph of calls broke its own rule. |
| `start beside` | 355 | The program start function for a main when the main is among the given functions, otherwise nothing. |
| `program parts` | 366 | The functions cut into parts (ADR-0015 rule 1): the components of the graph of calls, callees first, a recursive group never cut, packed in that order so callers stay with their callees. A part ends after a component whose first symbol hashes to 0 modulo `part spread`: the cuts depend on the names alone, so a change in one function makes one part again, not every part after it. |
| `fn edges` | 374 | The indexes of the functions that a function refers to, from the links in its body; linear in the size of the body. |
| `stmt links` | 379 | The code and data a statement names. |
| `operand links` | 399 | The link names that a list of operands refer to. |
| `operand link` | 402 | The link name an operand takes the address of, if any. |
| `parts filled` | 408 | — |
| `component packed` | 411 | Adds the functions of one component to the pending part and cuts the part when the rule says so. |
| `part cut` | 416 | Closes the pending part when its newest functions end a part, otherwise keeps it open. |
| `ends part` | 421 | Whether a component ends its part: the hash of its first symbol modulo `part weight` below its weight, its statements, so the cut depends on that component alone. |
| `part weight` | 430 | A part holds 8192 statements of L on average: a part costs about a quarter of a second of `opt` and `llc` against the few milliseconds their processes take to start, and a change rebuilds that much. |
| `parts closed` | 433 | The finished parts plus the pending one when it is not empty. |
| `build shared library` | 443 | A shared library (`--so`): the program is read and checked first (`shared source`), then refused when it has no error (ADR-0016, E408); an unknown target says the refusal of targets. |
| `shared source` | 450 | Reads the program, runs `checked line` and the lacks of the target, and says what they find (`shared refused`). |
| `shared refused` | 459 | With no error, the refusal of ADR-0016 and status 1; else the status of the errors said. |
| `write rglib file` | 467 | Reads a source file and writes its library file. |
| `rglib text` | 470 | Writes a library file from a source text: front stages and checks, then the library, or an error for an empty source. |
| `rglib checked` | 482 | A bundle holds each file of the library once, as written (`-- RIDGUNLIB2`, ADR-0036 point 2, `bundle v2 text`): the files no library brought, the file built first; its header counts the functions of T (ASSUMPTIONS A121). |
| `rglib header` | 488 | The header lines of a library file: format, compiler name and number of functions. |

## `lib/driver/cache.ridgun` (74 lines)

| Function or type | Line | What it does |
|---|---|---|
| `exe cache tools` | 22 | The cache tag for an executable built with LLVM (".llvm") or without it (".plain"). |
| `exe cache join` | 28 | A mark of 0 is what the hash gives for a key or a range it does not take: no cache then, or every program would have the same name. |
| `exe cache mark` | 34 | 64 bits of the text under a key of 16 bytes. |
| `exe cache name` | 39 | The file of a build in the folder `dir`: "" without a folder, without the bytes of the compiler or without a source. |
| `exe cache copy` | 48 | True when the file `cached` of the cache is there and is not empty: it is copied to `output_bin`, marked as used now, and the copy has its size. |
| `file size` | 60 | The bytes of a file, when there is one: 0 is an empty file. |
| `exe cache keep` | 67 | After a build that gave 0: the executable is kept as `cached`, written to a name of this process and renamed, and the old files of the folder are removed. The status is given back. |

## `lib/driver/jobs.ridgun` (297 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `Tool` | 25 | A tool: its name, and the file found for it on PATH ("" when none is). |
| type `Toolchain` | 27 | The outside tools of a build by LLVM: `opt`, `llc` and the linker, each found once. |
| `found tools` | 29 | The opt, llc and ld tools found in the folders of the PATH. |
| `tool on path` | 34 | A tool with its name and the first existing file of that name in the given folders. |
| `first file` | 37 | The first existing path of a list, or the empty text. |
| `is there` | 43 | Whether a path names an existing file. |
| `missing tools` | 49 | The tools of the list that are not on PATH. |
| `path folders` | 53 | The folders of PATH, in order; an empty entry is no folder. |
| `cut at colons` | 56 | Splits a path list at the colon characters, accumulating the pieces. |
| `end facts` | 65 | What a file is at the end of its links: its size and the time it was written, or nothing when the path names no file. A chain of more links than Linux follows (`link hops`, its ELOOP bound) names no file either. |
| `end of links` | 68 | Follows symbolic links, up to a limit, to the size and time of the final regular file, or nothing. |
| `link hops` | 76 | The most symbolic links followed when looking for a file: 40. |
| `link target` | 80 | Where a link leads: its target, which a relative one reads from the folder of the link. |
| `link folder` | 85 | The folder part of a path, up to its last slash. |
| `slash before` | 88 | The index of the last slash at or before a position of a path, or 0. |
| `tools mark` | 95 | What an object depends on beside its IR: the files of `opt` and `llc`, each its size and time. |
| `file mark` | 98 | A text of the size and time of a file, used as its mark, or "gone" when absent. |
| `run tools` | 105 | The run of tools one after the other, each with its arguments; the status of the first that fails, or 0. A tool is run with no environment: every path it reads is an argument. |
| `tool status` | 109 | Runs the remaining tools when the status is 0, otherwise returns the status. |
| `work folder` | 117 | A new folder of this build, made with mode 0700 and a name of 128 random bits; "" when none can be made. `mkdir` fails on a path that is there, so no file present before is ever read. |
| `temp base` | 124 | The temporary folder, "/tmp" when none is set. |
| `folder made` | 128 | The path when the folder was made (status 0), otherwise the empty text. |
| `random text` | 133 | A text of 32 hex digits from 16 random bytes of the system. |
| `random digits` | 143 | — |
| `work removed` | 148 | The work folder and every file in it go. |
| `part key` | 158 | The key of the object of one part: the hash of its IR, of the level and of the tools, two different keys of 64 bits so two parts never share an object. |
| `part object` | 165 | The object of part i with the IR `text`: from the cache, or made in the work folder by `opt` and `llc` and then kept; "" when a tool failed. |
| `object found` | 168 | The cached object when it exists, touching it, otherwise a newly made object. |
| `object made` | 175 | Writes an IR part, compiles it with opt and llc into an object and places it in the cache. |
| `object placed` | 184 | Gives the object path when compilation succeeded, copying it into the cache atomically when there is a cache, or the empty text on failure. |
| `file put away` | 193 | A file put away in a folder of the cache: written under a name of this process and renamed, so no other build reads one half written. |
| `folders made` | 201 | Every folder of a path, from the first, made where it is not there. |
| `file touched` | 208 | A file of the cache read now is marked as used now (`utimensat` with no times), so the files that go are those no build used for long. |
| `old files pruned` | 213 | A folder of the cache keeps its files in two bounds: one no build used for two days goes, and over 2 GiB every one not used in the last two hours goes. |
| type `FileAge` | 223 | A file of the cache: its path, its size, how long ago it was used. |
| `file age` | 225 | — |
| `fact size` | 229 | The size of an object of the cache. |
| `bound of` | 232 | The idle time past which objects are removed: short when the cache is over its size limit, long otherwise. |
| `cache bytes` | 237 | The size limit of the object cache: 2 GiB. |
| `idle long` | 240 | The idle time limit when the cache is small: two days in milliseconds. |
| `idle short` | 243 | The idle time limit when the cache is big: two hours in milliseconds. |
| `file pruned` | 246 | — |
| `linked` | 255 | The executable: the objects of the parts and the runtime, linked from 0x400000 with the headers first, by `ld` and the script of `linker script`. The status of `ld`. No option silences a warning (FR-COMP-049 AC-8). |
| `linker script` | 266 | The text of the script: the parts of an executable (`load parts`), each with its rights and from a page of its own, in each the sections of its kinds, and the stack with its rights; notes and unwind sections are dropped. |
| `part word` | 277 | The name of a part in the script. |
| `part head` | 283 | — |
| `part sections` | 291 | The sections of a part: its first on a page of its own, but for the code, which follows the headers of the file. |
| `output section` | 297 | — |

## `lib/driver/settings.ridgun` (50 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `BuildOptions` | 22 | The options of a build: the file of a kept IR (RIDGUN_KEEP_IR, "" for none; it changes nothing that is built, 08 principle 3), the folder of the caches (`cache_root`, "" with RIDGUN_KEEP_IR or RIDGUN_NO_CACHE; the cache of objects is its folder `objcache`), and the folder of the cache of executables (`exe_dir`, "" as well with `--timings`, since a program copied from the cache has no phases to time). |
| `build options` | 24 | The options of a build read from the environment variables and the clock flag: the file of a kept IR, the folder of the caches, and the folder of the cache of executables. |
| `asked cache dir` | 31 | The folder of the caches, or "" when the build asks for none. |
| `whole kept` | 37 | The folder of the cache of executables: none for a timed build, which must run to be timed. |
| `caches of` | 42 | The folder of the caches of the user: under XDG_CACHE_HOME, else under HOME, else none. |
| `kept in` | 48 | The folder `sub` of the caches, or "" when the build keeps nothing. |

## `lib/driver/dumps.ridgun` (226 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `Dumped` | 58 | What a dump gives: the files it read, by number from `dumped_from` (each its path and its text, for the places of the diagnostics), and the text printed with the diagnostics. |
| `stage dumps` | 61 | The stages that have a dump: its number, and the reading and printing of one file. |
| `surface dump` | 65 | Stage 2: S of the entry, file 1, each node with its place, then the places of the comments. |
| `rows dump` | 72 | Stage 3b: the rows of every file the graph of the entry reaches, the built-ins first, with the diagnostics of 3a and 3b; the files are those of the graph, the prelude first (file 0). |
| `printer of` | 79 | The printer of a stage by its number; none for a stage with no dump. |
| `dumped stages` | 86 | The numbers of the stages that have a dump, for the words of a refusal. |
| `scopes dump` | 92 | Stage 3c: the scope of every section of every file the graph of the entry reaches, with the diagnostics of 3a, 3b and 3c. |
| `signatures dump` | 101 | Stage 3d: the signature of every row of every file the graph of the entry reaches, with the diagnostics of 3a to 3d. |
| `functions dump` | 112 | Stage 4: N, the function of every row of a function of the files the graph of the entry reaches, in the order of the rows, with the diagnostics of 3a to 4 and the faults the verifier of N finds in each function (02: each stage has its verifier). |
| `front text` | 122 | The printed text of every function of the front line, one per line. |
| `types dump` | 127 | Stage 5: T, every function of N with a type on each node, the declaration each name chose and the conversions, with the diagnostics of 3a to 5 and the faults the verifiers of N and T find. |
| `checks dump` | 135 | Stage 6: what the checks say of T, after the diagnostics of the stages before; the dump of the program is that of T (the checks change nothing). Stage 6s: the same with the rules of strict mode over the files no library brought (`writing`). |
| `optimised dump` | 146 | Stage 7: M, each unit of the program in its normal form, after the diagnostics of the stages before, with the faults the verifier of M finds. Stage 8: M as stage 8 gives it, with the holders of every value, from the roots of the entry; then a line for each function that calls itself: what a round pays (`round costs`). |
| `optimised out` | 149 | The text of stage 7 or 8 of a program the front and stage 6 take, after their diagnostics. |
| `past front` | 159 | The front and stage 6 of a source, once; a program they refuse gives its diagnostics and no text, where the build stops (`stops build`); one they take is given to the stage of the dump with its facts and diagnostics. Why one combinator: the five dumps after stage 6 differ only in their stage (law 4). Why not each dump checking for itself: each did the front and the check and went on to lower a program they refused, so the lowering met a node stage 5 could not type and said an internal error of M after the error of the program (FINDINGS E485). |
| `laid dump` | 169 | Stage 9: L, the words of every function as layout gives them, then the pool, with the faults the verifiers of M and L find. |
| `laid out` | 172 | The text of stage 9 of a program the front and stage 6 take. |
| `table dump` | 181 | The table of the entries of the runtime, one line for each (the build of the runtime checks that it exports every symbol). |
| `repr dump` | 187 | The values file of the runtime: the numbers of `repr` and the constructors of the program. |
| `lowered dump` | 192 | The dump of the lowered functions of a source, with the faults of the check and of verifying each function. |
| `lowered out` | 195 | The lowered functions of a program the front and stage 6 take, with the faults of verifying each. |
| `ir dump` | 203 | Stage 10 by LLVM: the IR of the whole program as one module, with the start beside `main`. |
| `ir out` | 206 | The IR of a program the front and stage 6 take, with the faults of stages 9 and 10. |
| `ir module` | 212 | The LLVM module of a program for the Linux x86-64 target, whole, with the start when it has a `main`. |
| `encoder dump` | 223 | Stage 10 by the encoder: the instructions of each function. |
| `encoder out` | 226 | The instructions of a program the front and stage 6 take. |

## `lib/driver/report.ridgun` (44 lines)

| Function or type | Line | What it does |
|---|---|---|
| `source table` | 17 | The table of the files read: the number of each, its path and where its lines start. |
| `lines` | 22 | The lines of the diagnostics, sorted by file and place. |
| `place keys` | 26 | The file of a diagnostic, then its place: one number, the file above every place of a source. |
| `lines of` | 30 | The report lines of a list of diagnostics, appended to an accumulator. |
| `any stops` | 35 | True when one of the diagnostics stops the run: an error or an internal error. |
| `say each` | 40 | Each line, echoed: the one printer of lines of the driver. |

## `lib/driver/lints.ridgun` (46 lines)

| Function or type | Line | What it does |
|---|---|---|
| `read for lint` | 20 | Each file read to S and numbered from n, in order, with its place under the root. |
| `place under` | 29 | Where a file stands under the root: the words of its folders and its name, a folder module (`x/mod.ridgun`) by its folder. Nothing for a file outside the root or not of Ridgun. The root is written with or without its last `/`. |
| `no last slash` | 36 | The path without a final slash, unless it is only one character. |
| `folder module` | 43 | The words of a path with `mod` as the name of its file taken as its folder. |

When you change a function, change its row.

**Why one decision for both caches, and a timed build with the cache of objects.** A build that keeps nothing (RIDGUN_KEEP_IR, RIDGUN_NO_CACHE) kept no executable but still took its objects from the cache of objects, which read the environment on its own, and a measure at two sizes by LLVM could show no cost without saying so (law 5; law 3: one home for each fact). The decision lives once in the build options (`cache_root`, "" when off) and both caches take their folder from it (`kept in`). `--timings` changes nothing that is built (law 7): it leaves out only the cache of executables (`exe_dir`, `whole kept`), since a program copied whole has no phases to time; it keeps the cache of objects, because how few parts a change builds again is what tests/runtime/run-build-time.sh times (FINDINGS E442). A cold measure asks RIDGUN_NO_CACHE. Not chosen: a second test of the variables in the driver of the objects (a second home); clearing the cache before a measure (the user who asks for no cache still had one); `--timings` with no cache at all, which made the build in parts unmeasurable.
