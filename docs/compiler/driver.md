# driver/: function reference

The commands that build (design 02, 01 S2): only `driver/` reads files, the clock and the environment, and runs outside tools. `pipeline` runs the line of stages (`stages`), refuses what the target lacks, and writes the executable by the generators of the row of the target: LLVM (the IR in parts by the graph of calls, each part compiled by `llc` and kept in the cache, linked with the object of the runtime), the encoder of the compiler (no outside tool), or the module of wasm32. `cache` keeps the built executables, `jobs` finds and runs the outside tools and keeps the objects of the parts, `settings` reads what a build is asked from the environment once, `dumps` prints each stage for `ridgunc dump`, `report` prints the diagnostics, `lints` runs the lints.

## `lib/driver/pipeline.ridgun` (475 lines)

| Function or type | Line | What it does |
|---|---|---|
| `disk world` | 53 | The disk, the working folder, the home folder and the `build.ridgun` of the working folder, as the loader of the program asks for them (`RgWorld`, front/meaning/modules; 04 stage 3: the driver gives the reading, the stage does no I/O). The two folders and the build file are read once a load, and what is wrong with the build file is said with the world. |
| `disk text` | 58 | The text of a file of the disk, or none when no entry of that path is there or it is a folder; an empty file is a file. |
| `disk entry` | 62 | What `file lstat` says of a path (FR-VM-002): whether an entry is there, and its kind. |
| `home folder` | 68 | The home folder: `HOME`, else `USERPROFILE` (Windows). |
| `read by stages` | 75 | The program whose entry is `path`, with the text `text`, read by stages 1 to 4, with what each stage said. |
| `checked table` | 79 | The files of a program as the report names them, the prelude first (file 0). |
| `kept key` | 88 | The key of the cache of executables: all a build is made from but the compiler and the target, so two builds of one key say the same. It is the mode, then for each file read, in the order of reading, its path, whether it is of a library, the files its imports lead to, and its text. A program whose files gave an error has no key: the error is not in the files, and an executable kept for them would hide it. |
| `file key text` | 93 | A file as the key has it: its path, whether it is of a library, the files its imports lead to, its text. |
| `mode mark` | 99 | The mark of the strict mode in the key. |
| `lib mark` | 103 | The text " lib" for a library build and the empty text otherwise. |
| `build program` | 110 | `strict`: the rules of strict mode are checked over the files no library brought. |
| `build source` | 118 | Builds an executable from a source text: loads the sources (the phase "load source and imports" of `--timings`, which holds the lexer of every file: ADR-0036 point 7), reuses a cached executable when one matches, and otherwise runs the stages and keeps the result in the cache. |
| `exe cache path` | 132 | The file of the cache for this build (driver/cache); none when the build keeps none. |
| `build loaded` | 138 | Runs the front stages and the checks of stage 6 on the loaded sources, timing each, and goes on to the later stages with the status of the diagnostics. |
| `LineBuilt` | 149 | What the stages make of a program: its files, for the report, and its words; no words when stages 1 to 6 said anything, for then none after them runs. |
| `line built` | 152 | A program from the end of its checks to its words. |
| `words built` | 158 | Stage 7, and the program let go before stage 8: only what the back end reads of it is kept. |
| `words lowered` | 168 | Stages 8 and 9 of the program stage 7 gave. Nothing here holds the trees of the files, the typed functions or the facts of the checks. |
| `built table` | 176 | The table of the files of a program built, for what is told of it. |
| `ended build` | 182 | The end of a build, from what was made and how many diagnostics were told: those of a program that has its words are of the verifiers of M and L, internal errors (70), and so is a stage that gave no value. |
| `build started` | 188 | Checks that the program has a `main` without parameters and starts the build with the tools found, or says the error. |
| `main params` | 198 | The number of parameters of the functions that carry the link name of `main`. |
| `build by first` | 206 | The first generator of the row whose tools are there makes the code. LLVM passed over for a missing tool is said once, naming the tools (FR-COMP-043 AC-2); a program with processor operations is not built without LLVM (AC-3). |
| `build without tools` | 216 | Handles a build when some LLVM tools are missing: an error if they are required, otherwise a note and a build with the compiler's own encoder. |
| `tools lacking` | 224 | Each tool that is not there, with what needs it. |
| `build without llvm` | 228 | The build of a target whose tools of LLVM are not there, by the encoder of its row when it has one. |
| `encoder there` | 239 | The processor of the first encoder among the generators of a row. |
| `encoder name` | 246 | The processor as a message says it. |
| `has processor ops` | 253 | A program with processor code: a variant of a function for a processor (`arch ::`, FR-COMP-034), or a version of a round written for a set of features, into which variants are opened (16 R18); asked for x86_64-linux, it needs the tools of LLVM. |
| `build by encoder` | 258 | Builds with the x86-64 encoder of the compiler, refusing programs with processor operations. |
| `encoded and written` | 261 | Encodes and links the image of the program, timing it, and writes the file. |
| `encoded file` | 269 | The executable of a program: its object and that of the runtime. |
| `runtime given` | 275 | The object of the runtime for a processor, as the bytes the compiler holds. |
| `runtime bytes` | 278 | — |
| `tool given` | 284 | An object `llc` wrote in a file for a processor. |
| `file written` | 287 | — |
| `build by wasm` | 296 | The module of the program: the runtime of wasm32, read before the code is written, with the program put into it. |
| `web written` | 303 | — |
| `build with tools` | 309 | Writes the LLVM IR parts of the program and builds them with the tools found. |
| `parts built` | 328 | — |
| `sources built` | 335 | The objects of the parts, each made where the cache has none, and linked. |
| `kept ir` | 349 | RIDGUN_KEEP_IR=<file> keeps a copy of the IR of the program, every part as the build cut it, to read what a build made; the parts built are the same with it and without it. Such a build uses no cache (driver/settings), so the IR of each of its n parts is in the work folder. Such a build uses no cache (driver/settings), so the IR of each of its n parts is in the work folder. Such a build uses no cache (driver/settings), so the IR of each of its n parts is in the work folder. Such a build uses no cache (driver/settings), so the IR of each of its n parts is in the work folder. Such a build uses no cache (driver/settings), so the IR of each of its n parts is in the work folder. |
| `build in folder` | 313 | Compiles each IR part to an object (in parallel, through the object cache of the folder the build options give, none when it is ""), links the objects, then removes the work folder. |
| `pruned where kept` | 353 | The old files of the cache of executables pruned, when an executable was kept |
| `objects linked` | 358 | Links the objects of the parts with the runtime of their processor into the output, or says an error when any part failed to compile. |
| `file bytes` | 368 | The bytes of a file as an object is read from. |
| `chmod said` | 371 | 0 when the change of mode succeeded, otherwise 1. |
| `build shared library` | 383 | A shared library (`--so`): the program is read and checked first (`shared source`), then refused when it has no error (ADR-0016, E408); an unknown target says the refusal of targets. |
| `shared source` | 390 | Reads the program, runs `checked line` and the lacks of the target, and says what they find (`shared refused`). |
| `shared refused` | 396 | With no error, the refusal of ADR-0016 and status 1; else the status of the errors said. |
| `write rglib file` | 404 | Reads a source file and writes its library file. |
| `rglib text` | 407 | Writes a library file from a source text: front stages and checks, then the library, or an error for an empty source. |
| `rglib checked` | 416 | A bundle holds each file of the library once, as written (`-- RIDGUNLIB2`, ADR-0036 point 2, `bundle v2 text`): the files no library brought, the file built first; its header counts the functions of T (ASSUMPTIONS A121). |
| `rglib header` | 420 | The header lines of a library file: format, compiler name and number of functions. |

## `lib/driver/cache.ridgun` (74 lines)

| Function or type | Line | What it does |
|---|---|---|
| `exe cache tools` | 24 | The cache tag for an executable built with LLVM (".llvm") or without it (".plain"). |
| `exe cache join` | 28 | A mark of 0 is what the hash gives for a key or a range it does not take: no cache then, or every program would have the same name. |
| `exe cache mark` | 34 | 64 bits of the text under a key of 16 bytes. |
| `exe cache name` | 39 | The file of a build in the folder `dir`: none without the bytes of the compiler or without a source, since every program would then have one name. |
| `exe cache copy` | 49 | True when the file `cached` of the cache is there and is not empty: it is copied to `output_bin`, marked as used now, and the copy has its size. |
| `file size` | 61 | The bytes of a file, when there is one: 0 is an empty file. |
| `exe cache keep` | 68 | After a build that gave 0: the executable is kept as `cached`, written to a name of this process and renamed, and the old files of the folder are removed. The status is given back. |

## `lib/driver/paths.ridgun` (76 lines)

What the compiler and `stable` ask of a path and write to it. A module of its own, so that `stable` has it without the tools of a build. Before 1.1.68.176 the driver wrote with `write file`, which gives (): a full disk gave a file cut short and status 0 (FINDINGS E748, E749).

| Function or type | Line | What it does | Version |
|---|---|---|---|
| `SystemAsk` | 12 | What the driver and `stable` ask of the system by its number, which is another on each processor: the words of a terminal (`ioctl`), and the times of a file (`utimensat`). | 1.1.68.194 |
| `system number` | 14 | — | 1.1.68.194 |
| `link end` | 25 | The path at the end of the links a path leads through: the path itself when it is no link, and a link still after as many as Linux follows (`link hops`, its ELOOP bound). | 1.1.68.176 |
| `link hops` | 30 | The most links a path is followed through, as Linux does. | 1.1.68.176 |
| `link target` | 34 | Where a link leads: its target, which a relative one reads from the folder of the link. | 1.1.68.176 |
| `end facts` | 40 | The size of the file a path names and the time it was written, or nothing when it names none. | 1.1.68.176 |
| `end rights` | 46 | The rights of the file a path names, when it names one. | 1.1.68.176 |
| `NotWritten` | 56 | Why a file does not hold what was to be written: what the system said of the write, or of another step on the way, with the file and the number of the error, whose text is the runtime's to give; or, of a copy, that there is no file to copy, or that it gave fewer or more bytes than it has. | 1.1.68.182 |
| `told written` | 59 | What a write gave, told as every other step is. | 1.1.68.182 |
| `step told` | 64 | What a step on a file gave, 0 or the number of an error below 0. | 1.1.68.182 |
| `not written text` | 70 | What is said of a file that was not written: the file, what was refused, and the number of the system. | 1.1.68.182 |
| `put whole` | 79 | A file put whole at a place: written by `write` beside it, under a name of this process, given its rights, then put there. So nobody reads one half written, a step that is refused leaves what was at the place and nothing beside it, and a program that runs from there keeps the file it has. | 1.1.68.182 |
| `put beside` | 89 | The file beside, once it is written, given its rights and put in its place. | 1.1.68.177 |
| `replace text` | 96 | A file of the user given a new text, with the rights it has. A link stays: the file at its end is the one replaced. | 1.1.68.176 |
| `file copied` | 103 | A file copied to a place with its rights. The file is opened before it is read, as only that says why it cannot be: a read gives no bytes for a file that gives none. | 1.1.68.182 |
| `bytes put` | 114 | The bytes read of a file put at the place of the copy, when they are as many as the file has. | 1.1.68.169 |
| `rights given` | 120 | The rights a file is given; one with none said keeps those it was made with. | 1.1.68.182 |

## `lib/driver/jobs.ridgun` (297 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `Tool` | 26 | A tool: its name, and the file found for it on PATH, when one is. |
| type `Toolchain` | 28 | The outside tools of a build by LLVM: `opt`, `llc` and the linker, each found once. |
| `found tools` | 30 | The opt and llc tools found in the folders of the PATH. |
| `tool on path` | 35 | A tool with its name and the first existing file of that name in the given folders. |
| `first file` | 38 | The first existing path of a list, or the empty text. |
| `is there` | 44 | Whether a path names an existing file. |
| `tools run` | 50 | The tools a build by LLVM runs, for any processor. |
| `missing tools` | 54 | Those of them that are not on PATH. |
| `path folders` | 58 | The folders of PATH, in order; an empty entry is no folder. |
| `tools mark` | 62 | What an object depends on beside its IR: the files of `opt` and `llc`, each its size and time. |
| `tool mark` | 65 | What tells a tool from another of its name: its bytes and time, or that it is gone |
| `file mark` | 69 | A text of the size and time of a file, used as its mark, or "gone" when absent. |
| `run tools` | 76 | The run of tools one after the other, each with its arguments, up to the first that fails, which is said. A tool is run with no environment: every path it reads is an argument. One that is not there fails, with the status the shell gives a command not found. One that is not there fails, with the status the shell gives a command not found. One that is not there fails, with the status the shell gives a command not found. One that is not there fails, with the status the shell gives a command not found. One that is not there fails, with the status the shell gives a command not found. One that is not there fails, with the status the shell gives a command not found. One that is not there fails, with the status the shell gives a command not found. One that is not there fails, with the status the shell gives a command not found. One that is not there fails, with the status the shell gives a command not found. One that is not there fails, with the status the shell gives a command not found. One that is not there fails, with the status the shell gives a command not found. One that is not there fails, with the status the shell gives a command not found. One that is not there fails, with the status the shell gives a command not found. One that is not there fails, with the status the shell gives a command not found. One that is not there fails, with the status the shell gives a command not found. One that is not there fails, with the status the shell gives a command not found. One that is not there fails, with the status the shell gives a command not found. One that is not there fails, with the status the shell gives a command not found. One that is not there fails, with the status the shell gives a command not found. |
| `tool run` | 79 | — |
| `tool ended` | 84 | — |
| `said written` | 89 | The status of a file that was to be written: 0, or 1 with the reason said. |
| `work folder` | 99 | A new folder of this build, made with mode 0700 and a name of 128 random bits; none when none can be made. `mkdir` fails on a path that is there, so no file present before is ever read. |
| `temp base` | 106 | The temporary folder, "/tmp" when none is set. |
| `folder made` | 110 | The path when the folder was made (status 0), otherwise the empty text. |
| `random text` | 115 | A text of 32 hex digits from 16 random bytes of the system, when it gives them. |
| `random digits` | 125 | — |
| `work removed` | 130 | The work folder and every file in it go. |
| `part key` | 139 | The key of the object of one part: the hash of its IR by two different keys of 64 bits, so two parts never share an object, and that of the tools and of what they are told. |
| `PartSource` | 147 | Where the object of a part comes from: the cache, which has it; its IR, in the work folder as the part of that number, with the folder of the cache and the file it is kept as, where there is a cache. |
| `source placed` | 151 | The IR of part i, put where its object is made of it unless the cache has that object; none when its file could not be written, which is told there as of any file. |
| `ir placed` | 160 | — |
| `part file` | 166 | The file of a part in the work folder: its IR (`ll`), the IR made better (`bc`), its object (`o`). |
| `part text` | 169 | — |
| `ir texts` | 174 | The text of the IR of a part that is in the work folder; one the cache had the object of has none there. |
| `opt told` | 179 | What `opt` is told, beside the file it reads and the one it writes. |
| `llc told` | 183 | What `llc` is told: every function starts at a line of the cache. |
| `part object` | 188 | The object of a part, made in the work folder by `opt` and `llc` where the cache had none, and then kept where there is a cache; none when a tool failed, which is said. |
| `object made` | 193 | Writes an IR part, compiles it with opt and llc into an object and places it in the cache. |
| `object put away` | 200 | An object made is kept in the cache. |
| `file put away` | 206 | A file put away in a folder of the cache; one that could not be copied whole is not kept. |
| `folders made` | 212 | Every folder of a path, from the first, made where it is not there. |
| `file touched` | 219 | A file of the cache read now is marked as used now (`utimensat` with no times), so the files that go are those no build used for long. |
| `old files pruned` | 224 | A folder of the cache keeps its files in two bounds: one no build used for two days goes, and over 2 GiB every one not used in the last two hours goes. |
| type `FileAge` | 233 | A file of the cache: its path, its size, how long ago it was used. |
| `file age` | 235 | — |
| `fact size` | 239 | The size of an object of the cache. |
| `bound of` | 242 | The idle time past which objects are removed: short when the cache is over its size limit, long otherwise. |
| `cache bytes` | 247 | The size limit of the object cache: 2 GiB. |
| `idle long` | 250 | The idle time limit when the cache is small: two days in milliseconds. |
| `idle short` | 253 | The idle time limit when the cache is big: two hours in milliseconds. |
| `file pruned` | 256 | — |

## `lib/driver/settings.ridgun` (50 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `BuildOptions` | 22 | The options of a build: the file of a kept IR (RIDGUN_KEEP_IR, when it is set; it changes nothing that is built, 08 principle 3), the folder of the caches (`cache_root`, none with RIDGUN_KEEP_IR or RIDGUN_NO_CACHE; the cache of objects is its folder `objcache`), and the folder of the cache of executables (`exe_dir`, none as well with `--timings`, since a program copied from the cache has no phases to time). |
| `build options` | 24 | The options of a build read from the environment variables and the clock flag: the file of a kept IR, the folder of the caches, and the folder of the cache of executables. |
| `variable given` | 31 | What a variable of the environment says; one that is not set and one set to nothing say nothing. |
| `asked cache dir` | 37 | The folder of the caches; none when an IR is kept or no cache is asked. |
| `whole kept` | 43 | The folder of the cache of executables: none for a timed build, which must run to be timed. |
| `caches of` | 48 | The folder of the caches of the user: under XDG_CACHE_HOME, else under HOME, else none. |
| `kept in` | 54 | The folder `sub` of the caches; none when the build keeps nothing. |

## `lib/driver/dumps.ridgun` (226 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `Dumped` | 66 | What a dump gives: the files it read, by number from `dumped_from` (each its path and its text, for the places of the diagnostics), and the text printed. |
| `stage dumps` | 69 | The stages that have a dump: its number, and the reading and printing of one file. |
| `surface dump` | 90 | Stage 2: S of the entry, file 1, each node with its place, then the places of the comments. |
| `rows dump` | 97 | Stage 3b: the rows of every file the graph of the entry reaches, the built-ins first, with the diagnostics of 3a and 3b; the files are those of the graph, the prelude first (file 0). |
| `dumped stages` | 103 | The numbers of the stages that have a dump, for the words of a refusal. |
| `scopes dump` | 109 | Stage 3c: the scope of every section of every file the graph of the entry reaches, with the diagnostics of 3a, 3b and 3c. |
| `signatures dump` | 117 | Stage 3d: the signature of every row of every file the graph of the entry reaches, with the diagnostics of 3a to 3d. |
| `functions dump` | 126 | Stage 4: N, the function of every row of a function of the files the graph of the entry reaches, in the order of the rows, with the diagnostics of 3a to 4 and the faults the verifier of N finds in each function (02: each stage has its verifier). |
| `functions unasked` | 131 | Stage 4 of every function, those a build does not ask for too. |
| `functions printed` | 137 | The functions of stage 4 printed, with the faults the verifier of N finds in each. |
| `front text` | 142 | The printed text of every function of the front line, one per line. |
| `types dump` | 147 | Stage 5: T, every function of N with a type on each node, the declaration each name chose and the conversions, with the diagnostics of 3a to 5 and the faults the verifiers of N and T find. |
| `checks dump` | 153 | Stage 6: what the checks say of T, after the diagnostics of the stages before; the dump of the program is that of T (the checks change nothing). Stage 6s: the same with the rules of strict mode over the files no library brought. |
| `optimised dump` | 163 | Stage 7: M, each unit of the program in its normal form, after the diagnostics of the stages before, with the faults the verifier of M finds. Stage 8: M as stage 8 gives it, with the holders of every value, from the roots of the entry; then how many copies were made of a body whose rows had been read as groups (`grouped line`), how many times it was asked whether a function nobody knows may wait (`unsaid line`), how many copies the walk of ranges refused and for what (`unmade line`), and a line for each function that calls itself: what a round pays (`round costs`). |
| `copies dump` | 168 | What the program of stage 8 copies where it could grow in place: a line for each value an operation changes while a second holder stands and nothing reads it again (`copied unread`). |
| `optimised out` | 173 | The text of stage 7 or 8 of a program the front and stage 6 take, after their diagnostics. |
| `past front` | 184 | The front and stage 6 of a source, once; a program they refuse gives its diagnostics and no text, where the build stops (`stops build`); one they take is given to the stage of the dump with its facts and diagnostics. Why one combinator: the five dumps after stage 6 differ only in their stage (law 4). Why not each dump checking for itself: each did the front and the check and went on to lower a program they refused, so the lowering met a node stage 5 could not type and said an internal error of M after the error of the program (FINDINGS E485). |
| `stage dumped` | 191 | The program given to the stage. Its files are read first, so the stage is the last to hold it. |
| `laid dump` | 198 | Stage 9: L, the words of every function as layout gives them, then the pool, with the faults the verifiers of M and L find. |
| `laid out` | 201 | The text of stage 9 of a program the front and stage 6 take. |
| `table dump` | 210 | The table of the entries of the runtime, one line for each (the build of the runtime checks that it exports every symbol). |
| `repr dump` | 214 | The values file of the runtime: the numbers of `repr` and the constructors of the program. |
| `lowered dump` | 219 | The dump of the lowered functions of a source, with the faults of the check and of verifying each function. |
| `lowered out` | 222 | The lowered functions of a program the front and stage 6 take, with the faults of verifying each. |
| `ir dump` | 231 | Stage 10 by LLVM: the IR of the whole program as one module, with the start beside `main`. |
| `ir out` | 234 | The IR of a program the front and stage 6 take, with the faults of stages 9 and 10. |
| `ir printed` | 238 | The text of a module, with each statement that has no form in it as an internal error. |
| `ir module` | 241 | The LLVM module of a program for the Linux x86-64 target, whole, with the start when it has a `main`. |
| `main held` | 248 | The one module of the dump, with the start when the program has a `main` (a library has none). |
| `functions shown` | 253 | The functions of the program as an encoder shows them, a line between two. |
| `encoder dump` | 257 | Stage 10 by the encoder of a processor: the instructions of each function for the row given, printed by `shown`. |
| `encoder out` | 260 | The instructions of a program the front and stage 6 take. |
| `web dump` | 265 | Stage 10 for wasm32: the code of each function as it stands in the module, whose places it holds. A library has no module of its own, and the dump says so. |
| `web out` | 268 | The diagnostics of the stages before, and the code. |
| `web words` | 271 | The code of each function of a program; a file with no `main` is said to be no module. |
| `web shown` | 277 | Each function as its bytes; what the module has no room for, or does not have, is said, and then none is shown. |
| `bodies in hex` | 281 | The code of each function in digits, given up as its line is written. |

## `lib/driver/report.ridgun` (44 lines)

| Function or type | Line | What it does |
|---|---|---|
| `source table` | 18 | The table of the files read: the number of each, its path and where its lines start. |
| `lines` | 23 | The lines of the diagnostics, sorted by file, place and words. |
| `lines of` | 42 | The report lines of a list of diagnostics, appended to an accumulator. |
| `say each` | 47 | Each line, echoed: the one printer of lines of the driver. |
| `told out` | 56 | The diagnostics of a command printed, sorted, and how many they were, beside the value: the one place where what the stages say is taken from what they made (09 §7), once at the end of each line of a command. There is no value when a stage could not give one. `files` gives the table of the files the value was made of, asked for only when something is said; it is told when there is none. |
| `said out` | 62 | The end of `told out`, once the value and what was said are apart. |
| `fault said` | 69 | One fault of a build that no stage says, printed as any other: it stands at no place of a source. |

## `lib/driver/lints.ridgun` (46 lines)

| Function or type | Line | What it does |
|---|---|---|
| `read for lint` | 21 | Each file read to S and numbered from n, in order, with its place under the root. |
| `seen for lint` | 25 | The prelude read to S: what every file sees of it with no import. |
| `one for lint` | 29 | One file read to S. |
| `place under` | 35 | Where a file stands under the root: the words of its folders and its name, a folder module (`x/mod.ridgun`) by its folder. Nothing for a file outside the root or not of Ridgun. The root is written with or without its last `/`. |
| `no last slash` | 43 | The path without a final slash, unless it is only one character. |
| `folder module` | 50 | The words of a path with `mod` as the name of its file taken as its folder. |

When you change a function, change its row.

**Why a folder, a file or a key that is not there is `Nothing` (FINDINGS E714).** The folder of a cache, the file of a tool and the key
of an executable were an empty text when there was none, and a path made of an empty text is a path: a tool that is not installed was run
by the name "", and a program whose source could not be read had a key like any other. The type says it now and each reader matches both
cases: with no folder nothing is kept, with no key the program is built, and a tool that is not there gives the status 127, as in a shell.

**Why one decision for both caches, and a timed build with the cache of objects.** A build that keeps nothing (RIDGUN_KEEP_IR, RIDGUN_NO_CACHE) kept no executable but still took its objects from the cache of objects, which read the environment on its own, and a measure at two sizes by LLVM could show no cost without saying so (law 5; law 3: one home for each fact). The decision lives once in the build options (`cache_root`, "" when off) and both caches take their folder from it (`kept in`). `--timings` changes nothing that is built (law 7): it leaves out only the cache of executables (`exe_dir`, `whole kept`), since a program copied whole has no phases to time; it keeps the cache of objects, because how few parts a change builds again is what tests/runtime/run-build-time.sh times (FINDINGS E442). A cold measure asks RIDGUN_NO_CACHE. Not chosen: a second test of the variables in the driver of the objects (a second home); clearing the cache before a measure (the user who asks for no cache still had one); `--timings` with no cache at all, which made the build in parts unmeasurable.

## `lib/driver/projectfiles.ridgun` (66 lines)

The source files of a folder, as `ridgunc modules` gives them (FR-TOOL-008): those of the folder and of every folder below it, whatever the depth. A name says what is a source; no file is read. A folder on the way down from the one asked, `wk_top`: its path from there, empty or ended by `/`; where it lies on the disk; and where each folder above it on the way lies. The paths from a folder to its source files, in the order of their bytes. What an entry of a folder gives.

| Function or type | Line | What it does |
|---|---|---|
| `Walk` | 17 | A folder on the way down from the one asked, `wk_top`: its path from there, empty or ended by `/`; where it lies on the disk; and where each folder above it on the way lies. |
| `sources of folder` | 20 | The paths from a folder to its source files, in the order of their bytes. |
| `sources inside` | 25 | — |
| `sources of entry` | 29 | What an entry of a folder gives. |
| `source named` | 38 | — |
| `sources below` | 44 | A folder whose name starts with a point holds what the tools keep, and no source of the project. |
| `sources at link` | 51 | What a link gives: a source, or the files of the folder it leads to. A link to a folder the walk is inside of would give the same files again without an end, so it gives none. |
| `stands below` | 59 | Whether a folder is another or lies below it. |
| `full path` | 63 | A path from the root of the disk, written once. |

**Why a name says what is a source and no file is read** (`projectfiles`). `stable` asks for the files of a folder to check and format them, and a file that does not read is one of them: it is the one its author wants to hear about. Reading them would also cost each file twice, here and in the command that follows. Not chosen: the files the entries of the project reach. A module that no program uses yet would never be checked.

## `lib/driver/operations.ridgun` (89 lines)

What `ridgunc operations` says of a file: the operations of the processor it declares with a variant (stage 2), and those its functions call (stages 1 to 4). `stable test` asks for a test of each operation (FR-COMP-034 point 7, FR-TOOL-008). A call is a node of N that names the symbol, so a name in a comment, in a text or inside a longer name is none, and an operation of another module with the same words is another. What is asked of a file: the operations it declares, those it calls, or both.

| Function or type | Line | What it does |
|---|---|---|
| `OperationsAsked` | 29 | What is asked of a file: the operations it declares, those it calls, or both. |
| `DeclaredIn` | 34 | A file operations are declared in, as it is named wherever it is reached: the project it is of, empty when it is of none, with its path there, or its path from the root of the disk (ADR-0030); and the byte each of its lines starts at. |
| `declaring file` | 36 | — |
| `operation told` | 43 | An operation as a line: what the file does with it, its words, the place of its signature and the project of that place, with a tab between two. All but the first are the same from the file that declares it and from any program that calls it. |
| `place in file` | 49 | The first byte of a place in its file. |
| `variants declared` | 53 | The operations with a variant a file declares, in their order: its own items, with no import read. |
| `variants in` | 60 | The operations with a variant among the items of a file. |
| `item operations` | 64 | The operation an item declares, when it is one with a variant. |
| `variants used` | 73 | The operations with a variant that the functions of the entry call or give as a value, each once. |
| `calls of entry` | 81 | The operations a function of the entry names; none for a function of another file. |
| `operation called` | 88 | The line of a symbol that is an operation with a variant. |
| `file of span` | 95 | The number of the file of a place. |

## `lib/driver/commandline.ridgun` (59 lines)
The line `ridgunc` was given, read once (FINDINGS E1070). An option is ridgunc's up to the file of `run`; every word after that file is the program's. Not chosen: a set of options no program may have, which is what there was, and which takes a word from whoever writes a program.

| Function or type | Line | What it does |
|---|---|---|
| type `CommandLine` | 12 | The options of ridgunc that were written, and the words that are none of them: the command first, then what it is given. |
| type `LineAt` | 15 | Where a walk of the line stands: at the command, at the file `run` is given, or past them. |
| `is ridgunc script` | 42 | The source of ridgunc itself, by the end of its path: `ridgunc.ridgun` or `ridgunc/main.ridgun`, after a `/` or alone. |
| `free options` | 17 | — |
| `command read` | 20 | — |
| `option given` | 23 | — |
| `line apart` | 27 | `had` holds the words in the order opposite to the line's. Each round takes a word. |
| `after word` | 36 | What comes after a word that is no option of any place. |
| `path ends with file` | 47 | Whether a path is a file name or ends with `/` and it. |
| `strip script prefix` | 50 | Drops a leading `run <script of ridgunc>` or `<script of ridgunc>`, so that ridgunc started as a script sees only its own arguments. |
| `strip runner args` | 59 | The arguments without the name of the program. |

## `lib/driver/bundles.ridgun` (345 lines)

The format of a library bundle (ADR-0036 point 2): the one place that reads it and that writes it. `bundle opened` gives the files a bundle holds, or what does not read in it, and is what the world of stage 3a opens a bundle with (`rg world`); `bundle v2 text` writes the bundle of a program. What is written, read again, gives the same files. A bundle that does not start with `-- RIDGUNLIB` is one file, the bundle itself; one of a form not known here is said. A line that has no place in the form is said and never passed over, so a bundle cut or changed is not read as a smaller one. The forms this compiler reads, each with its reader: of the path of the bundle, the folder of its files and its text.

| Function or type | Line | What it does |
|---|---|---|
| `bundle opened` | 20 | — |
| `bundle forms` | 28 | The forms this compiler reads, each with its reader: of the path of the bundle, the folder of its files and its text. |
| `form marked` | 32 | The form the first line of a bundle marks: what is written after `RIDGUNLIB`; none for a text that is no bundle. |
| `form unread` | 37 | — |
| `bundle folder` | 47 | The folder whose files a bundle holds: the project above the build folder the bundle is in (`target/bundles`, `target`, `build`, `dist`: the folders where the search of a bundle looks in a project, `rglib bundle candidates`, and in a package, FR-COMP-028 point 2; `stable build lib` writes into `target`), else `<dir>/<P>`, the folder of its name beside it (where `stable deps` copies a bundle, FR-COMP-029 point 2). |
| `build folders` | 52 | — |
| `above build folder` | 56 | The folder a build folder is in, for a folder that is one of the list or ends with one. |
| `held file path` | 65 | A file of a bundle: its path in the folder of the bundle, written once (`normal path`). |
| `bundle mark` | 71 | What a line of a bundle marks: the word after the `--` it starts with, and the text after that word; none for a line that is no mark. |
| `word and rest` | 77 | The first word of a line, and what is after it and its space. |
| `first word` | 82 | — |
| `after first word` | 85 | — |
| `quoted text` | 90 | The text between the first two double quotes of a line, when there is one: a marker with no text between them names nothing. |
| `HeldOpen` | 110 | A file while its lines are read: its path, its lines (the last first), their number, its links (the last first), the file the import marker just read names (none after any other line), and the file of the bundle each import of its text names, by the path as written. |
| `Pasted` | 114 | What the lines have given so far: whether a marker was read, before which the lines are the header; the file they are of, those it is pasted in, from the inside out, those whole, the last first, and the first line that has no place. |
| `v1 opened` | 116 | — |
| `v1 lines` | 124 | — |
| `v1 line` | 129 | — |
| `v1 root` | 146 | The first file, named once and before any other marker; the lines before it are the header. |
| `v1 entered path` | 151 | — |
| `v1 link` | 157 | The link an import marker writes: the first of these words, and the file the line names. |
| `v1 held path` | 160 | — |
| `v1 marked` | 166 | An import marker: its link, kept beside the text, and the file it names, for the written line after it. |
| `v1 add line` | 172 | A line of the file. The one after an import marker that writes the import (`-- import old/part`) is that import: a line of the text, and the file it names by its path as written; the marker's link goes, since the text holds the import now. |
| `written import` | 178 | The path of the import a line of a file writes (`-- import old/part`), when it writes one. |
| `v1 at` | 186 | `@__rg_at__ n`: the lines the loader of then wrote around an import (an empty line, its marker lines) are taken away, or empty lines added, so that the next line is line n. The import itself, the last line read back, stays the line before it: the loader of then wrote no `import` line of its own. |
| `lines kept` | 189 | — |
| `lines to count` | 195 | — |
| `v1 exit` | 202 | The file in hand is whole, and the lines go on with the one it is pasted in. |
| `v1 held` | 207 | — |
| `line misplaced` | 210 | — |
| `bundle v2 text` | 227 | The text of a bundle for the files of a program no library brought, after the header, the file read first (`root`) first. |
| `project named` | 236 | The name of the project of a file, "" for a file of none. |
| `v2 section` | 240 | — |
| `v2 project line` | 248 | — |
| `v2 home line` | 253 | — |
| `v2 import lines` | 258 | The lines of an import that names a file of the bundle; none for another. |
| `Unbundled` | 267 | What the lines have given so far: the folder its paths are from; whether the header is over; the files, the last first; the project in hand; the file whose text is not read yet, with what the lines since its `FILE` say of it; the import whose `AT` is not read yet; and the first line that has no place. |
| `Announced` | 277 | A file before its text: its path, the file of the project it is, the file of the bundle each import names, and the digest. |
| `v2 opened` | 279 | — |
| `v2 lines` | 288 | — |
| `v2 line` | 294 | One line, whose end is e; that of the text of a file takes its bytes too, and the end of line after them. |
| `is size` | 306 | Whether a word is a number of bytes or of a line, as a bundle writes one: digits and no more, and a number this machine holds. |
| `v2 held` | 310 | A file with its text, of `size` bytes as the bundle says. |
| `text past` | 316 | What is wrong when the line a text leaves does not end where the text does: the bundle holds bytes that are of no file. |
| `v2 told` | 322 | What a line says of the file after it. |
| `v2 misplaced` | 335 | A line with no place: one of the header says nothing here, any other is said. |
| `links whole` | 341 | The files a bundle holds, one with an import led to a file the bundle has not marked as not whole. |
