# driver/: function reference

The commands that build (design 02, 01 S2): only `driver/` reads files, the clock and the environment, and runs outside tools. `pipeline` runs the line of stages (`stages`), refuses what the target lacks, and writes the executable by the generators of the row of the target: LLVM (the IR in parts by the graph of calls, each part compiled by `llc` and kept in the cache, linked with the object of the runtime), the encoder of the compiler (no outside tool), or the module of wasm32. `cache` keeps the built executables, `jobs` finds and runs the outside tools and keeps the objects of the parts, `settings` reads what a build is asked from the environment once, `dumps` prints each stage for `ridgunc dump`, `report` prints the diagnostics, `lints` runs the lints.

## `lib/driver/pipeline.ridgun` (475 lines)

| Function or type | Line | What it does |
|---|---|---|
| `disk world` | 59 | The disk, the working folder, the home folder and the `build.ridgun` of the working folder, as the loader of the program asks for them (`RgWorld`, front/meaning/modules; 04 stage 3: the driver gives the reading, the stage does no I/O). The two folders and the build file are read once a load. |
| `disk text` | 64 | The text of a file of the disk, or none when no entry of that path is there or it is a folder; an empty file is a file. |
| `disk entry` | 68 | What `file lstat` says of a path (FR-VM-002): whether an entry is there, and its kind. |
| `home folder` | 74 | The home folder: `HOME`, else `USERPROFILE` (Windows). |
| `read by stages` | 81 | The program whose entry is `path`, with the text `text`, read by stages 1 to 4, with what each stage said. |
| `loaded sources` | 85 | The paths and texts of the files read, the prelude first (file 0). |
| `diags said` | 90 | What a line of diagnostics says of a program, by the path and text of its files, printed one way for every command, and the status. |
| `stop status` | 95 | 1 when any diagnostic stops the build, otherwise 0. |
| `kept key` | 105 | The key of the cache of executables: all a build is made from but the compiler and the target, so two builds of one key say the same. It is the mode, then for each file read, in the order of reading, its path, whether it is of a library, the files its imports lead to, and its text. A program whose files gave an error has no key: the error is not in the files, and an executable kept for them would hide it. |
| `file key text` | 110 | A file as the key has it: its path, whether it is of a library, the files its imports lead to, its text. |
| `mode mark` | 113 | The mark of the strict mode in the key. |
| `lib mark` | 117 | The text " lib" for a library build and the empty text otherwise. |
| `build program` | 124 | `strict`: the rules of strict mode are checked over the files no library brought. |
| `build source` | 131 | Builds an executable from a source text: loads the sources (the phase "load source and imports" of `--timings`, which holds the lexer of every file: ADR-0036 point 7), reuses a cached executable when one matches, and otherwise runs the stages and keeps the result in the cache. |
| `exe cache path` | 145 | The file of the cache for this build (driver/cache); none when the build keeps none. |
| `build loaded` | 150 | Runs the front stages and the checks of stage 6 on the loaded sources, timing each, and goes on to the later stages with the status of the diagnostics. |
| `build checked` | 159 | Runs stage 7 when the checks said no stop, and lets the trees of the files and the typed functions go before stage 8; otherwise returns the status unchanged. |
| `build lowered` | 170 | Runs stages 8 and 9 on the program stage 7 gave, with the rows, the signatures and the texts of the files alone. |
| `build words` | 178 | The faults the verifiers of M and L found stop the build as internal errors (70). |
| `build started` | 185 | Checks that the program has a `main` without parameters and starts the build with the tools found, or says the error. |
| `main params` | 195 | The number of parameters of the functions that carry the link name of `main`. |
| `build by first` | 203 | The first generator of the row whose tools are there makes the code. LLVM passed over for a missing tool is said once, naming the tools (FR-COMP-043 AC-2); a program with processor operations is not built without LLVM (AC-3). |
| `build without tools` | 213 | Handles a build when some LLVM tools are missing: an error if they are required, otherwise a note and a build with the compiler's own encoder. |
| `build without llvm` | 222 | The build of a target whose tools of LLVM are not there, by the encoder of its row when it has one. |
| `encoder there` | 232 | The processor of the first encoder among the generators of a row. |
| `encoder name` | 239 | The processor as a message says it. |
| `has processor ops` | 246 | A program with processor code: a variant of a function for a processor (`arch ::`, FR-COMP-034), or a version of a round written for a set of features, into which variants are opened (16 R18); asked for x86_64-linux, it needs the tools of LLVM. |
| `is processor link` | 249 | Whether a link names processor code: a variant, or a function written for a set of features (`set written for`). |
| `build by encoder` | 262 | Builds with the x86-64 encoder of the compiler, refusing programs with processor operations. |
| `encoded and written` | 265 | Encodes and links the image of the program, timing it, and writes the file. |
| `encoded image` | 274 | The object of the program and that of the runtime, linked where the script of `ld` loads a program, starting where the runtime starts. |
| `encoded object` | 278 | The object of a program by the encoder of its processor. |
| `runtime object` | 284 | The object of the runtime for a processor, with what a fault calls it. |
| `linked objects` | 290 | Objects, each with its name for a fault, linked: every fault of every one, or the program in memory. |
| `missed in` | 296 | What was wrong with an object, each fault with what was being read; none of one that was read. |
| `read whole` | 302 | The object that was read; none when it was not. |
| `image written` | 307 | Writes the executable bytes of a linked image and sets them executable, or says the link faults and returns 1. |
| `build by wasm` | 320 | The module of the program: the runtime of wasm32 with the program put into it (back/out/wasm). |
| `module written` | 327 | Writes the bytes of a WebAssembly module to a file, or says its faults and returns 1. |
| `build with tools` | 336 | Writes the LLVM IR parts of the program and builds them with the tools found. |
| type `PartsMade` | 355 | The IR of the parts of a program, or what stage 10 could not write of it. |
| `parts built` | 357 | — |
| `kept ir` | 374 | RIDGUN_KEEP_IR=<file> keeps a copy of the IR of the program, every part as the build cut it, to read what a build made; the parts built are the same with it and without it. Such a build uses no cache (driver/settings), so the IR of each of its n parts is in the work folder. Such a build uses no cache (driver/settings), so the IR of each of its n parts is in the work folder. Such a build uses no cache (driver/settings), so the IR of each of its n parts is in the work folder. Such a build uses no cache (driver/settings), so the IR of each of its n parts is in the work folder. Such a build uses no cache (driver/settings), so the IR of each of its n parts is in the work folder. |
| `build in folder` | 339 | Compiles each IR part to an object (in parallel, through the object cache of the folder the build options give, none when it is ""), links the objects, then removes the work folder. |
| `pruned where kept` | 378 | The old files of the cache of executables pruned, when an executable was kept |
| `objects linked` | 383 | Links the objects into the output, or says an error when any part failed to compile. |
| `file bytes` | 395 | The bytes of a file as an object is read from. |
| `linker status` | 398 | The status of the link: sets the output executable when the linker succeeded, otherwise says an error and returns 1. |
| `chmod said` | 404 | 0 when the change of mode succeeded, otherwise 1. |
| `program placed` | 417 | The parts of a program, each written as IR and put where its object is made of it as soon as it is written, so the build holds the text of one part at a time, and the functions of L of a part are let go with it. The first is the data of the pool with the start the runtime calls, which makes the choices of every part and calls `main`; it is written last, when the choices are known. Nothing is built of a program with a function that has a statement with no form (`module faults`). |
| `PartWritten` | 431 | A part as text, the choices it holds, which the start makes, and the statements with no form in it; and the same once its text is in its place. |
| `PartPlaced` | 432 | — |
| `part placed` | 434 | — |
| `part printed` | 437 | One part as text, with the choices it holds and its statements with no form; its module is let go as soon as the text is made. |
| `program parts` | 448 | The functions cut into parts (ADR-0015 rule 1): the components of the graph of calls, callees first, a recursive group never cut, packed in that order so callers stay with their callees. A part ends after a component whose first symbol hashes to 0 modulo `part spread`: the cuts depend on the names alone, so a change in one function makes one part again, not every part after it. |
| `fn edges` | 454 | The indexes of the functions that a function refers to, from the links in its body; linear in the size of the body. |
| `stmt links` | 458 | The code and data a statement names. |
| `operand links` | 480 | The link names that a list of operands refer to. |
| `operand link` | 483 | The link name an operand takes the address of, if any. |
| `parts filled` | 489 | — |
| `component packed` | 492 | Adds the functions of one component to the pending part and cuts the part when the rule says so. |
| `part cut` | 497 | Closes the pending part when its newest functions end a part, otherwise keeps it open. |
| `ends part` | 502 | Whether a component ends its part: the hash of its first symbol modulo `part weight` below its weight, its statements, so the cut depends on that component alone. |
| `part weight` | 511 | A part holds 8192 statements of L on average: a part costs about a quarter of a second of `opt` and `llc` against the few milliseconds their processes take to start, and a change rebuilds that much. |
| `parts closed` | 514 | The finished parts plus the pending one when it is not empty. |
| `build shared library` | 524 | A shared library (`--so`): the program is read and checked first (`shared source`), then refused when it has no error (ADR-0016, E408); an unknown target says the refusal of targets. |
| `shared source` | 531 | Reads the program, runs `checked line` and the lacks of the target, and says what they find (`shared refused`). |
| `shared refused` | 540 | With no error, the refusal of ADR-0016 and status 1; else the status of the errors said. |
| `write rglib file` | 548 | Reads a source file and writes its library file. |
| `rglib text` | 551 | Writes a library file from a source text: front stages and checks, then the library, or an error for an empty source. |
| `rglib checked` | 563 | A bundle holds each file of the library once, as written (`-- RIDGUNLIB2`, ADR-0036 point 2, `bundle v2 text`): the files no library brought, the file built first; its header counts the functions of T (ASSUMPTIONS A121). |
| `rglib header` | 568 | The header lines of a library file: format, compiler name and number of functions. |

## `lib/driver/cache.ridgun` (74 lines)

| Function or type | Line | What it does |
|---|---|---|
| `exe cache tools` | 24 | The cache tag for an executable built with LLVM (".llvm") or without it (".plain"). |
| `exe cache join` | 28 | A mark of 0 is what the hash gives for a key or a range it does not take: no cache then, or every program would have the same name. |
| `exe cache mark` | 32 | 64 bits of the text under a key of 16 bytes. |
| `exe cache name` | 37 | The file of a build in the folder `dir`: none without the bytes of the compiler or without a source, since every program would then have one name. |
| `exe cache copy` | 44 | True when the file `cached` of the cache is there and is not empty: it is copied to `output_bin`, marked as used now, and the copy has its size. |
| `file size` | 56 | The bytes of a file, when there is one: 0 is an empty file. |
| `exe cache keep` | 63 | After a build that gave 0: the executable is kept as `cached`, written to a name of this process and renamed, and the old files of the folder are removed. The status is given back. |

## `lib/driver/paths.ridgun` (76 lines)

What the compiler and `stable` ask of a path and write to it. A module of its own, so that `stable` has it without the tools of a build. Before 1.1.68.176 the driver wrote with `write file`, which gives (): a full disk gave a file cut short and status 0 (FINDINGS E748, E749).

| Function or type | Line | What it does | Version |
|---|---|---|---|
| `link end` | 16 | The path at the end of the links a path leads through: the path itself when it is no link, and a link still after as many as Linux follows (`link hops`, its ELOOP bound). | 1.1.68.176 |
| `link hops` | 21 | The most links a path is followed through, as Linux does. | 1.1.68.176 |
| `link target` | 25 | Where a link leads: its target, which a relative one reads from the folder of the link. | 1.1.68.176 |
| `end facts` | 31 | The size of the file a path names and the time it was written, or nothing when it names none. | 1.1.68.176 |
| `end rights` | 37 | The rights of the file a path names, when it names one. | 1.1.68.176 |
| `NotWritten` | 47 | Why a file does not hold what was to be written: what the system said of the write, or of another step on the way, with the file and the number of the error, whose text is the runtime's to give; or, of a copy, that there is no file to copy, or that it gave fewer or more bytes than it has. | 1.1.68.165 |
| `told written` | 50 | What a write gave, told as every other step is. | 1.1.68.165 |
| `step told` | 55 | What a step on a file gave, 0 or the number of an error below 0. | 1.1.68.165 |
| `not written text` | 61 | What is said of a file that was not written: the file, what was refused, and the number of the system. | 1.1.68.165 |
| `put whole` | 70 | A file put whole at a place: written by `write` beside it, under a name of this process, given its rights, then put there. So nobody reads one half written, a step that is refused leaves what was at the place and nothing beside it, and a program that runs from there keeps the file it has. | 1.1.68.165 |
| `put beside` | 80 | The file beside, once it is written, given its rights and put in its place. | 1.1.68.165 |
| `replace text` | 87 | A file of the user given a new text, with the rights it has. A link stays: the file at its end is the one replaced. | 1.1.68.176 |
| `file copied` | 94 | A file copied to a place with its rights. The file is opened before it is read, as only that says why it cannot be: a read gives no bytes for a file that gives none. | 1.1.68.165 |
| `bytes put` | 105 | The bytes read of a file put at the place of the copy, when they are as many as the file has. | 1.1.68.165 |
| `rights given` | 111 | The rights a file is given; one with none said keeps those it was made with. | 1.1.68.165 |

## `lib/driver/jobs.ridgun` (297 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `Tool` | 27 | A tool: its name, and the file found for it on PATH, when one is. |
| type `Toolchain` | 29 | The outside tools of a build by LLVM: `opt`, `llc` and the linker, each found once. |
| `found tools` | 31 | The opt, llc and ld tools found in the folders of the PATH. |
| `tool on path` | 36 | A tool with its name and the first existing file of that name in the given folders. |
| `first file` | 39 | The first existing path of a list, or the empty text. |
| `is there` | 45 | Whether a path names an existing file. |
| `tools run` | 52 | The tools a build by LLVM for a processor runs: `ld` only for x86-64. What `llc` makes for ARM64 the compiler links itself (back/out/link): an `ld` for x86-64 links nothing for another processor. |
| `missing tools` | 59 | Those of them that are not on PATH. |
| `path folders` | 63 | The folders of PATH, in order; an empty entry is no folder. |
| `tools mark` | 67 | What an object depends on beside its IR: the files of `opt` and `llc`, each its size and time. |
| `tool mark` | 70 | What tells a tool from another of its name: its bytes and time, or that it is gone |
| `file mark` | 74 | A text of the size and time of a file, used as its mark, or "gone" when absent. |
| `run tools` | 82 | The run of tools one after the other, each with its arguments; the status of the first that fails, or 0. A tool is run with no environment: every path it reads is an argument. One that is not there fails, with the status the shell gives a command not found. One that is not there fails, with the status the shell gives a command not found. One that is not there fails, with the status the shell gives a command not found. One that is not there fails, with the status the shell gives a command not found. One that is not there fails, with the status the shell gives a command not found. One that is not there fails, with the status the shell gives a command not found. One that is not there fails, with the status the shell gives a command not found. One that is not there fails, with the status the shell gives a command not found. One that is not there fails, with the status the shell gives a command not found. One that is not there fails, with the status the shell gives a command not found. One that is not there fails, with the status the shell gives a command not found. One that is not there fails, with the status the shell gives a command not found. One that is not there fails, with the status the shell gives a command not found. One that is not there fails, with the status the shell gives a command not found. One that is not there fails, with the status the shell gives a command not found. One that is not there fails, with the status the shell gives a command not found. One that is not there fails, with the status the shell gives a command not found. One that is not there fails, with the status the shell gives a command not found. One that is not there fails, with the status the shell gives a command not found. One that is not there fails, with the status the shell gives a command not found. |
| `tool status` | 88 | Runs the remaining tools when the status is 0, otherwise returns the status. |
| `said written` | 93 | The status of a file that was to be written: 0, or 1 with the reason said. |
| `work folder` | 103 | A new folder of this build, made with mode 0700 and a name of 128 random bits; none when none can be made. `mkdir` fails on a path that is there, so no file present before is ever read. |
| `temp base` | 110 | The temporary folder, "/tmp" when none is set. |
| `folder made` | 114 | The path when the folder was made (status 0), otherwise the empty text. |
| `random text` | 119 | A text of 32 hex digits from 16 random bytes of the system, when it gives them. |
| `random digits` | 129 | — |
| `work removed` | 134 | The work folder and every file in it go. |
| `part key` | 143 | The key of the object of one part: the hash of its IR by two different keys of 64 bits, so two parts never share an object, and that of the tools and of what they are told. |
| `PartSource` | 151 | Where the object of a part comes from: the cache, which has it; its IR, in the work folder as the part of that number, with the folder of the cache and the file it is kept as, where there is a cache; or nowhere, when its IR could not be written. |
| `source placed` | 154 | The IR of part i, put where its object is made of it unless the cache has that object. |
| `ir placed` | 163 | — |
| `ir file` | 168 | — |
| `opt told` | 172 | What `opt` is told, beside the file it reads and the one it writes. |
| `llc told` | 176 | What `llc` is told: every function starts at a line of the cache. |
| `part object` | 181 | The object of a part, made in the work folder by `opt` and `llc` where the cache had none, and then kept where there is a cache; none when a tool failed. |
| `object made` | 187 | Writes an IR part, compiles it with opt and llc into an object and places it in the cache. |
| `object placed` | 193 | Gives the object path when compilation succeeded, copying it into the cache atomically when there is a cache, or the empty text on failure. |
| `object put away` | 198 | An object made is kept in the cache; none made leaves nothing there. |
| `file put away` | 205 | A file put away in a folder of the cache; one that could not be copied whole is not kept. |
| `folders made` | 211 | Every folder of a path, from the first, made where it is not there. |
| `file touched` | 218 | A file of the cache read now is marked as used now (`utimensat` with no times), so the files that go are those no build used for long. |
| `old files pruned` | 223 | A folder of the cache keeps its files in two bounds: one no build used for two days goes, and over 2 GiB every one not used in the last two hours goes. |
| type `FileAge` | 232 | A file of the cache: its path, its size, how long ago it was used. |
| `file age` | 234 | — |
| `fact size` | 238 | The size of an object of the cache. |
| `bound of` | 241 | The idle time past which objects are removed: short when the cache is over its size limit, long otherwise. |
| `cache bytes` | 246 | The size limit of the object cache: 2 GiB. |
| `idle long` | 249 | The idle time limit when the cache is small: two days in milliseconds. |
| `idle short` | 252 | The idle time limit when the cache is big: two hours in milliseconds. |
| `file pruned` | 255 | — |
| `linked` | 264 | The executable: the objects of the parts and the runtime, linked from 0x400000 with the headers first, by `ld` and the script of `linker script`. The status of `ld`. No option silences a warning (FR-COMP-049 AC-8). |
| `linker script` | 274 | The text of the script: the parts of an executable (`load parts`), each with its rights and from a page of its own, in each the sections of its kinds, and the stack with its rights; notes and unwind sections are dropped. |
| `part word` | 285 | The name of a part in the script. |
| `part head` | 291 | — |
| `part sections` | 299 | The sections of a part: its first on a page of its own, but for the code, which follows the headers of the file. |
| `output section` | 305 | — |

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
| type `Dumped` | 65 | What a dump gives: the files it read, by number from `dumped_from` (each its path and its text, for the places of the diagnostics), and the text printed with the diagnostics. |
| `stage dumps` | 68 | The stages that have a dump: its number, and the reading and printing of one file. |
| `surface dump` | 72 | Stage 2: S of the entry, file 1, each node with its place, then the places of the comments. |
| `rows dump` | 79 | Stage 3b: the rows of every file the graph of the entry reaches, the built-ins first, with the diagnostics of 3a and 3b; the files are those of the graph, the prelude first (file 0). |
| `printer of` | 86 | The printer of a stage by its number; none for a stage with no dump. |
| `dumped stages` | 93 | The numbers of the stages that have a dump, for the words of a refusal. |
| `scopes dump` | 99 | Stage 3c: the scope of every section of every file the graph of the entry reaches, with the diagnostics of 3a, 3b and 3c. |
| `signatures dump` | 108 | Stage 3d: the signature of every row of every file the graph of the entry reaches, with the diagnostics of 3a to 3d. |
| `functions dump` | 119 | Stage 4: N, the function of every row of a function of the files the graph of the entry reaches, in the order of the rows, with the diagnostics of 3a to 4 and the faults the verifier of N finds in each function (02: each stage has its verifier). |
| `front text` | 129 | The printed text of every function of the front line, one per line. |
| `types dump` | 134 | Stage 5: T, every function of N with a type on each node, the declaration each name chose and the conversions, with the diagnostics of 3a to 5 and the faults the verifiers of N and T find. |
| `checks dump` | 142 | Stage 6: what the checks say of T, after the diagnostics of the stages before; the dump of the program is that of T (the checks change nothing). Stage 6s: the same with the rules of strict mode over the files no library brought (`writing`). |
| `optimised dump` | 155 | Stage 7: M, each unit of the program in its normal form, after the diagnostics of the stages before, with the faults the verifier of M finds. Stage 8: M as stage 8 gives it, with the holders of every value, from the roots of the entry; then how many copies were made of a body whose rows had been read as groups (`grouped line`), how many times it was asked whether a function nobody knows may wait (`unsaid line`), how many copies the walk of ranges refused and for what (`unmade line`), and a line for each function that calls itself: what a round pays (`round costs`). |
| `copies dump` | 160 | What the program of stage 8 copies where it could grow in place: a line for each value an operation changes while a second holder stands and nothing reads it again (`copied unread`). |
| `optimised out` | 163 | The text of stage 7 or 8 of a program the front and stage 6 take, after their diagnostics. |
| `past front` | 173 | The front and stage 6 of a source, once; a program they refuse gives its diagnostics and no text, where the build stops (`stops build`); one they take is given to the stage of the dump with its facts and diagnostics. Why one combinator: the five dumps after stage 6 differ only in their stage (law 4). Why not each dump checking for itself: each did the front and the check and went on to lower a program they refused, so the lowering met a node stage 5 could not type and said an internal error of M after the error of the program (FINDINGS E485). |
| `laid dump` | 183 | Stage 9: L, the words of every function as layout gives them, then the pool, with the faults the verifiers of M and L find. |
| `laid out` | 186 | The text of stage 9 of a program the front and stage 6 take. |
| `table dump` | 195 | The table of the entries of the runtime, one line for each (the build of the runtime checks that it exports every symbol). |
| `repr dump` | 201 | The values file of the runtime: the numbers of `repr` and the constructors of the program. |
| `lowered dump` | 206 | The dump of the lowered functions of a source, with the faults of the check and of verifying each function. |
| `lowered out` | 209 | The lowered functions of a program the front and stage 6 take, with the faults of verifying each. |
| `ir dump` | 217 | Stage 10 by LLVM: the IR of the whole program as one module, with the start beside `main`. |
| `ir out` | 220 | The IR of a program the front and stage 6 take, with the faults of stages 9 and 10. |
| `ir module` | 226 | The LLVM module of a program for the Linux x86-64 target, whole, with the start when it has a `main`. |
| `main held` | 233 | The one module of the dump, with the start when the program has a `main` (a library has none). |
| `encoder dump` | 238 | Stage 10 by the encoder of a processor: the instructions of each function for the row given, printed by `shown`. |
| `encoder out` | 241 | The instructions of a program the front and stage 6 take. |
| `web dump` | 248 | Stage 10 for wasm32: the code of each function as it stands in the module, whose places it holds. A library has no module of its own, and the dump says so. |
| `web out` | 251 | The diagnostics of the stages before, and the code. |
| `web words` | 256 | The code of each function of a program; a file with no `main` is said to be no module. |

## `lib/driver/report.ridgun` (44 lines)

| Function or type | Line | What it does |
|---|---|---|
| `source table` | 17 | The table of the files read: the number of each, its path and where its lines start. |
| `lines` | 22 | The lines of the diagnostics, sorted by file and place. |
| `place keys` | 26 | The file of a diagnostic, then its place: one number, the file above every place of a source. |
| `lines of` | 30 | The report lines of a list of diagnostics, appended to an accumulator. |
| `say each` | 35 | Each line, echoed: the one printer of lines of the driver. |

## `lib/driver/lints.ridgun` (46 lines)

| Function or type | Line | What it does |
|---|---|---|
| `read for lint` | 20 | Each file read to S and numbered from n, in order, with its place under the root. |
| `place under` | 29 | Where a file stands under the root: the words of its folders and its name, a folder module (`x/mod.ridgun`) by its folder. Nothing for a file outside the root or not of Ridgun. The root is written with or without its last `/`. |
| `no last slash` | 36 | The path without a final slash, unless it is only one character. |
| `folder module` | 43 | The words of a path with `mod` as the name of its file taken as its folder. |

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
| `stands below` | 58 | Whether a folder is another or lies below it. |
| `full path` | 62 | A path from the root of the disk, written once. |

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
| `item operations` | 60 | The operation an item declares, when it is one with a variant. |
| `variants used` | 67 | The operations with a variant that the functions of the entry call or give as a value, each once. |
| `calls of entry` | 74 | The operations a function of the entry names; none for a function of another file. |
| `operation called` | 80 | The line of a symbol that is an operation with a variant. |
| `file of span` | 87 | The number of the file of a place. |
