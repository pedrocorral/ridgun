# src/main/ridgun/ridgunc/main.ridgun: function reference

Source: `src/main/ridgun/ridgunc/main.ridgun`, brought up to 1.1.68.175 on 2026-12-23. The file is the command line of the compiler `ridgunc` (FR-COMP-004, FR-COMP-006, FR-COMP-015). It reads its words and prints; the work is in the line of stages (`driver/stages`, `docs/compiler/stages.md`), the builds in `driver/pipeline` and the dumps in `driver/dumps`.

## Commands
| Command | What it does | Status when it cannot |
|---|---|---|
| `run <file> [args...]` | Builds the program into `target/.ridgunc_run_bin`, runs it with the arguments, removes it, and ends with its status. | 1 |
| `check <file>` | Reads and checks the program: its diagnostics, or how many functions it has. | 1 |
| `build <file> [-o out] [--target name]` | Builds a program, `a.out` when no output is named. The words are read in any order. | 1; 2 for a line that cannot be read |
| `build --lib <file> [-o out]` | Writes the bundle of the sources, `.ridgunlib`. | 1; 2 |
| `build --so <file> [-o out]` | A shared library: no target makes one yet (ADR-0016). | 1; 2 |
| `steps <file>` | The functions that call themselves: each is one loop, or what its round pays (FR-COMP-036 point 8). | 1 |
| `struct <file> [--part prefix]` | The file with its functions in an order of definition, or the measures of a part (FR-TOOL-005). | 1 |
| `values <file> [-o out]` | The values a file declares, each with its bytes in the file (FR-TOOL-007). | 1 |
| `dump --stage <n> <file>` | The file read to a stage, by the printer of its type (01 §7). | 1; 2 for a stage without a dump or a file that is not there |
| `lint --root <dir> [--design <file>] <file>...` | What breaks the rules of 01 §9 and 09 §9, by rule and place. `--design`: what the design declares, one a line: its knots, for K5, and who may open an outcome, for K9. A line that declares neither is refused. | 1; 2 for a line that cannot be read |
| `prelude`, `version`, `help` | The prelude as text, the version, the commands. | |

`--strict`, `--quiet` and `--timings` may stand anywhere on the line. A word that is no command is said with status 2.

## Why
A command that cannot do what it is asked says why on one line, `[ridgunc <command>] Error: <why>`, by one function (`refused`); up to 1.1.68.174 each command wrote its own. What a line leaves out is `Nothing` (`BuildWords`), never an empty text, so `-o ""` is a name that cannot be written and not the name nobody gave.

## Before the commands
| Function | Line | What it does |
|---|---|---|
| `is ridgunc script` | 38 | The source of ridgunc itself, by the end of its path: `ridgunc.ridgun` or `ridgunc/main.ridgun`, after a `/` or alone. |
| `path ends with file` | 41 | Whether a path is a file name or ends with `/` and it. |
| `strip script prefix` | 44 | Drops a leading `run <script of ridgunc>` or `<script of ridgunc>`, so that ridgunc started as a script sees only its own arguments. |
| `strip runner args` | 53 | The arguments without the name of the program. |
| `has strict flag` | 57 | Whether `--strict` is among the arguments. |
| `strip strict flag` | 62 | The arguments without `--strict`. |
| `run cli help` | 67 | Prints the commands and their options. |
| `host os` | 91 | The system ridgunc runs on. |
| `host cpu` | 95 | The processor ridgunc runs on, as a triple names it. |
| `host triple` | 100 | The triple of the system ridgunc runs on, for its line of version. |
| `run cli version` | 106 | Prints the version, and the triple of the system it runs on. |
| `refused` | 113 | A command that cannot do what it is asked: why, on one line, and the status it ends with (1: what it was given to read stops it; 2: its line cannot be read). |
| `no source text` | 118 | What a command says of a file that is empty or not there. |

## `ridgunc run`
| Function | Line | What it does |
|---|---|---|
| `run binary path` | 124 | The program of `ridgunc run`, built for the system ridgunc runs on. |
| `exec built run` | 128 | The program runs without a shell: its arguments reach it unchanged. It is removed when it ends. |
| `run cli run` | 135 | Builds the program into `target/.ridgunc_run_bin` and runs it with the arguments given. |
| `quiet mode` | 143 | --quiet (anywhere on the command line): no line for a successful build. |

## `ridgunc check`
| Function | Line | What it does |
|---|---|---|
| `run cli check` | 150 | The program read and checked by stages 1 to 6 (with the rules of strict mode under --strict): its diagnostics, then a line for a program none of them stops. |
| `run cli check text` | 153 | The text of the file read and checked; an empty or missing one is refused. |
| `check said` | 160 | The last line of `check`: how many functions, or how many errors, then the status. |

## `ridgunc steps` (FR-COMP-036 point 8)
| Function | Line | What it does |
|---|---|---|
| `run cli steps` | 175 | `ridgunc steps <file>`: each function that calls itself, as stage 8 gives it for the target a build takes when none is named: one loop, or what its round pays, each cost with what to write instead. Exit status 0; it builds nothing. |
| `run cli steps text` | 178 | The text of the file read and checked, then the report; an empty or missing one is refused. |
| `steps said` | 185 | The rounds of the functions that call themselves with their costs, as stage 8 gives them; or the status of the errors. |
| `print steps lines` | 189 | The lines of the report, or that no function calls itself. |

## `ridgunc struct`
| Function | Line | What it does |
|---|---|---|
| `struct calls of` | 200 | The program as `struct` reads it (ASSUMPTIONS A40): each function of N by the place of its signature (`place key`), with its words and the places of the functions it names, in the order of its body; the functions in the order of N. |
| `signatures at` | 207 | Each signature of a function by its place, to the place of the function: its first signature. |
| `sig item` | 220 | Whether an item is a signature. |
| `placed fn` | 231 | The place of the declaration of each function of N and its words, by the number of its symbol. |
| `calls of fn` | 238 | A function of N in the program `struct` reads: its place, its words, the places it names (after those of another function of the same symbol, a variant). |
| `places named` | 244 | The places of the symbols that are functions of N, in their order; a built-in has none. |
| `run cli struct part of` | 250 | The measures of the part, or that no function has the prefix. |
| `struct said` | 259 | What `struct` prints, or the diagnostics of reading the files and status 1 when one stops it; the files are numbered from `first`. |
| `run cli struct part loaded` | 266 | The program read by stages for the measures; an empty or missing file is refused. |
| `run cli struct part read` | 270 | What reading says, when it stops; else the measures. |
| `run cli struct part` | 277 | `ridgunc struct <file> --part <prefix>`: the measures of a part of the program of the file (FR-TOOL-005 rule 6, ADR-0026). Writes no file. Exit status 0. |
| `run cli struct text` | 280 | The blocks of the text of the file; an empty or missing one is refused. |
| `run cli struct read` | 285 | The blocks of the file read to S, then the program read by stages 1 to 4 for its calls. |
| `struct by n` | 290 | What reading the program says, when it stops; else the file with its functions in the order proposed. |
| `run cli struct` | 297 | `ridgunc struct <file>`: the text of the file with its functions in an order of definition (FR-TOOL-005). It reads the program as `check` does and writes no file. Exit status 0. |

## `ridgunc values`
| Function | Line | What it does |
|---|---|---|
| `run cli values` | 309 | `ridgunc values <file> [-o <out>]` (FR-TOOL-007, ADR-0038): the values the file declares, read by stage 2 (`file values`), one line each: `<start>-<end> <name> = <literal>`, the bytes of the file the value takes, its name with its words apart, its literal as the lexer reads it back; a body that is code, not a literal, is `<start>-<end> <name> is code at <place>`. They go to `<out>` when it is given (`stable` reads them there: `sys exec` gives it the status of a program, not what it prints), else to standard output; no other file is written. A file that does not read stops it with each diagnostic and status 1. |
| `values of file` | 312 | The values of a file that is there; else it is refused. |
| `values report` | 316 | The errors with status 1, or the lines of the values. |
| `value fault` | 323 | The diagnostic of a value that does not read; none for the others. |
| `values written` | 329 | The lines to the file given, or to standard output. |
| `file value line` | 336 | The line of a value; none for an error, which `values report` says before any line. |
| `code place` | 343 | The place of a byte of a file as the diagnostics write it: the path, the line and the column. |

## `ridgunc build`
| Function | Line | What it does |
|---|---|---|
| `say unless quiet` | 350 | A line that `--quiet` leaves out. |
| `say so status` | 355 | How the build of a shared library ended; status 1 when it failed. |
| `is shared lib suffix` | 362 | Whether a path ends as a shared library does on one of the systems. |
| `say rglib status` | 366 | How the build of a bundle ended; status 1 when it failed. |
| `strip rg ext` | 373 | The path without the extension of a source. |
| `say build status` | 376 | How the build of a program ended; status 1 when it failed. |
| `run cli build lib` | 385 | A library: a shared library by its suffix, else a bundle (`.ridgunlib` added when the name has no suffix of a library). |
| `run cli build so` | 393 | Asks for a shared library; no target makes one yet (ADR-0016), and the build says so. |
| `run cli build target` | 399 | Without --target, a program is built for the system ridgunc runs on, the one target of the table. |
| `LibKind` | 405 | The two kinds of library `build` writes: the bundle of the sources, and the shared library. |
| `BuildWords` | 409 | The words of `build`, read in any order, each when it was given; with no kind of library it builds a program. `bw_error`: why the line cannot be read. |
| `read build words` | 411 | The words read one after another; the first that cannot be read ends it with the reason. |
| `build kind` | 422 | The kind of library asked for, once: two kinds are refused. |
| `build word error` | 427 | Why an option cannot be read: its value is missing, or it is none of `build`. |
| `given or` | 432 | What was given, else what holds when it was not. |
| `run cli build words` | 436 | Refuses a line that cannot be read or names no file; else builds. |
| `build by kind` | 442 | The bundle, the shared library or the program, with what the line leaves out: the output by the name of the file (`a.out` for a program), the target `x86_64-linux`. |
| `dispatch cli` | 448 | The command by its first word; a word that is none is said with status 2. |
| `main` | 479 | Reads the arguments: the flags may stand anywhere on the line, the rest goes to `dispatch cli`; last, the peak of memory when `--timings` asks for it. |

## `ridgunc dump --stage N` (01 §7, T1)
| Function | Line | What it does |
|---|---|---|
| `run cli dump` | 494 | The file read to the stage, in the world of the disk, and printed by the printer of its type (driver/dumps), then its diagnostics, sorted, once (driver/report); status 1 when one of them stops a build, status 2 when the file is not there. |
| `reading of` | 502 | The entry read from the world and given to the printer; nothing when it is not there. |
| `show dump` | 507 | The text of a dump, then its diagnostics; status 1 when there is one, 2 when the file is not there. |

## `ridgunc lint --root DIR [--design FILE] FILES` (01 §9)
| Function | Line | What it does |
|---|---|---|
| `run cli lint` | 520 | The files read to S (driver/lints), the rules read over them (tools/lint), then what breaks each and the diagnostics of reading, sorted, once; status 1 when there is one. |
| `read sources` | 529 | Each path with the text of its file. |
