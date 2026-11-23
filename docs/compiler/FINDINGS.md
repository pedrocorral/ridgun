# Defects found while the function reference was written (2026-11-22)

Nine readers went through the 3 653 functions of the compiler and of `stable` to write `docs/compiler/*.md`. Each reported what looked wrong. This is that list, as a work queue. Nothing here was found by a failing test: each item was read in the code and must be confirmed with a test before it is fixed.

State: `open` (not looked at again), `confirmed` (a test shows it), `fixed in <version>`, `not a fault` (with the reason). Change the state in this file in the commit that settles the item.

## A. Wrong results or silent failures

| # | Where | What | State |
|---|---|---|---|
| A1 | `compiler.ridgun` `env str off`, `lookup fn id map`, field and local lookups (lines 938, 1060, 1318, 1331) | A string that is not in the pool gives offset 0, an unknown function id 0, an unknown field position 0, an unknown local slot 0. All silent. An unknown lower-case name in `lower var expr` (1607) becomes a text with its own name. | fixed in 1.0.66 for the function number (`known fn id`: the build stops and names it). The string offset, the field position and the local slot still give 0: open |
| A2 | `compiler.ridgun` `compute heavy fn set` (1195) | The fixpoint stops after 8 rounds and gives the set as it is: a long chain of callers can stay unmarked. | open |
| A3 | `compiler.ridgun` `find entry fn name` (4467) | Without `main`, the last function without parameters is the entry; `demo_all` wins over `main` when it comes first. | not a fault as written: a program with `demo_all` before `main` starts at `main` (run on 1.0.65). The rule without `main` was not looked at |
| A4 | `compiler.ridgun` `build native target ...` (5090) | An unknown target name gives an x86-64 ELF, not an error. | fixed in 1.0.65 |
| A5 | `compiler.ridgun` loop units (7293-7296) | When the wide step of an `arch ::` loop has errors they are dropped and the loop runs one row at a time, with no message. | not a fault: the loop is right, only narrow. A note at build time when a `by n` variant is not used would help: open as an improvement |
| A6 | `compiler.ridgun` `cpu loop width` (7256) against `cpu x64 feats` (6104, 6140) | `by 8` is accepted in one place and has no form in the other; the message says "by 1, 2 or 4". | fixed in 1.0.66: `by` is 1, 2 or 4, checked for every variant |
| A7 | `compiler.ridgun` `cpu variant check` (6137) | A variant whose body names no instruction passes whatever its processor name. | fixed in 1.0.66: the processor name is checked for every variant |
| A8 | `compiler.ridgun` (6760, 6772, 6995) | The type check of an `arch ::` result passes a table or an Int with a message that says "a result is a group"; the wrapper would end without `rg_cpu_drop` in that case. | open |
| A9 | `compiler.ridgun` `cpu call` (6674) | Calls between `arch ::` functions do not check the arguments against the parameters. | open |
| A10 | `compiler.ridgun` (5198) | The `.so` path checks neither `cpu units errors` nor `idem errors`. | open |
| A11 | `compiler.ridgun` `shadow expr` (4786-4800) | Renames every `EVar` with a shadowed name; patterns are left: a parameter named like a shadowed function would be read under the `__user__` name. Read, not tested. | open |
| A12 | `compiler.ridgun` dispatch (4529-4595) | The spawn dispatch has no arm for functions of more than 3 parameters (falls to unit); call2 has none for 0 or 1. | open |
| A13 | `typecheck.ridgun` `check case guards or body` (2075, 2063) | A case with guards never has its body expression checked; a pattern-constructor error skips the check of the body. | not a fault: the bodies of the guards are checked. `f x | x > 0 = "a" + 1` gives the type error, and an undefined name in a guard body is reported (run on 1.0.65) |
| A14 | `analyzer.ridgun` (514) against `typecheck.ridgun` (305, 2547) | The analyzer takes the second argument of `chan_send` as the message; the checker puts the message first. | open |
| A15 | `analyzer.ridgun` `check guards safety branch` (617) | Drops the moved names of each branch: a send inside a guard branch is not seen as a move afterwards. | open |
| A16 | `lexer.ridgun` (269) | A character no clause knows becomes `TokNewline`. | fixed in 1.0.67: a syntax error that names the character |
| A17 | `parser.ridgun` `parse hardware decl` (2984) | Gives `[]` as the rest: every token after a `hardware ::` declaration is dropped. | open |
| A18 | `arm64.ridgun` (159 against 336; 158) | The size table says `NReturn` is 52 bytes, the encoder writes 56; `NTailCallFn` has the same gap of 4. Labels after a return would be off by 4. | open |
| A19 | `arm64.ridgun` (506 against 586-593) | Jump table slot 54 branches to the last word of the slot 53 routine. | open |
| A20 | `arm64.ridgun` (207-208) | `NLoadAdt0 -1 0` uses rodata offset 28, length 5; x86-64 and LLVM use offset 22, length 6. | open |
| A21 | `arm64.ridgun` (116-120) | No clause for `NMatchAdt ... -5`; x86-64 and LLVM have one. | open |
| A22 | `macho64.ridgun` (121-132) | The code signature states a header of 88 bytes; the two parts written are 92: identifier and hashes sit 4 bytes after the stated offsets. Every page hash is the same fixed digest. | open |
| A23 | `pe64.ridgun` `patch ud2` (270-279) | Stops silently at the first site that does not hold the expected bytes and leaves the rest unpatched. | open |
| A24 | `elf64.ridgun` `lookup label offset` (73) | Gives 0 for a missing label, with no error. | open |
| A25 | `llvm.ridgun` (1257, 1371) | `has host llvm toolchain` tests only `/usr/bin/llc`; the script needs six more tools. The fallback ignores `cpu_ir`. | open |
| A26 | `llvm.ridgun` (1214, 1017) | `llvm.fshr` is declared for i8 and i16 only; `fz rot op` can emit the i32 and i64 forms. May be declared in `llvminl.ridgun`: to check. | open |
| A27 | `stable/main.ridgun` (832-836) | The check "every `arch ::` variant has a test" is a substring test on the text of the suites: a name in a comment, or inside a longer name, passes. | open. The strict form was written and taken out on 2026-11-22: with it `stable test` of libs stops (`sha256 rounds`, `sha256 schedule`, `aes round`, `aes last round` are named in comments only). It goes in when libs has those tests |
| A28 | `stable/main.ridgun` (644-680, 724) | `stable build` never writes `<binary>.stamp`; the first `stable run` after it builds again. | fixed in 1.0.65 |
| A29 | `stable/main.ridgun` (109-114) | `list rg files in` reads two folder levels: `stable check` and `stable format` miss deeper sources. | not a fault. Two levels is the unit `stable check` can check alone: the files below are parts of a module. Tried at every depth on 2026-11-22: Solstice went from 1 module and 0 errors to 44 and 4, Vonkeep from 3 and 0 to 6 and 38 |
| A30 | `stable/main.ridgun` (393-395) | The reader of `build.ridgun` does not know `idem ::` or `arch ::` headers. | open |
| A31 | `stable/main.ridgun` (848, 883, 1651) | Test and plugin binaries always go to `target/`, not the `target dir` of `build.ridgun`. | open |
| A32 | `stable/main.ridgun` (864) | The second test run (`RIDGUN_CPU=2`) goes through the shell; Windows has no `sh`. | open |
| A33 | `ridgunc/main.ridgun` (292) | `--timings` is not removed from the arguments: `ridgunc build --timings file` takes it as the file. | fixed in 1.0.65 |
| A34 | `ridgunc/main.ridgun` (286, 235-238) | An unknown command prints the help and ends with status 0; `host triple` always says `x86_64`. | fixed in 1.0.65 (the status of an unknown command); `host triple` open |
| A35 | `formatter.ridgun` (352-353, 425, 616) | The "inside a where part" flag is never set: the `where` alignment code cannot run. `arch ::` and `idem ::` headers fall to the bare-signature rule (223-228). | open |
| A36 | `wasm32.ridgun` (433) | `wasm global skip` reads the constant with the unsigned reader. | open |

## B. Time and memory

| # | Where | What | State |
|---|---|---|---|
| B1 | `parser.ridgun` block statements (2606-2685, 2517-2598) | A token taken by one function is put back by another (`[TokIdent name] :: rest`) at every statement that starts with a name. | fixed in 1.0.64 by the runtime (`rg_is_put_back`) |
| B2 | `parser.ridgun` `parse items loop` (8032) | `[TokIdent "export"] :: rest` on all the tokens that are left: not the item taken, so a copy for each `export a/b`. | open |
| B3 | `parser.ridgun` `parse type decl after params` (3142), `tensor elem prefix` (261), `parse agent sink comma after nl` (1820) | Put-backs of an item that is not the one taken. | open |
| B4 | `parser.ridgun` arities (4121, 4133, 4143, 3209, 3231, 4347, 4352) | The arity list is given to every clause and each prepends to it while others hold it: a copy of the whole list for each clause and each `let`. It is walked with waiting recursion for each call expression. | open |
| B5 | `parser.ridgun` `scan own rg lines` (5540), `append rglib resolved` (5306), `append own rg after local` (5492) | The source text so far is joined again at each import line, then walked a second time. | open |
| B6 | `parser.ridgun` `project build file`, `in project`, `declared packages` (5070-5086) | `build.ridgun` is read and scanned at every call, once for each import and base. Existence tests read whole files, which are then read again (4934, 5005, 5333). | open |
| B7 | `parser.ridgun` waiting recursion over all the functions or types (6223, 7248, 7474, 7479, 8217, 8235, 8250, 8256, 3257) | Depth is the number of functions of the program and its libraries; `merge type def` is the square of the number of types. | open |
| B8 | `parser.ridgun` strings (689, 708, 125) | One join for each character of a string literal and of an identifier with `_`. | open |
| B9 | `compiler.ridgun` blocks (2928, 2969, 2992, 3345, 3362, 3393, 3052, 3079, 3411) | `cmm stmts vars rest []` is computed again at every statement of a block: the square of the block length. | open |
| B10 | `compiler.ridgun` (4908-4914, 5970, 7177, 7396-7412, 5180) | `idem names`, `cpu operation names` and `cpu unit names` are computed several times, each quadratic in the number of functions; the whole `arch ::` IR is generated twice for each build. | fixed in 1.0.67 for `idem names` and `cpu operation names` (one walk over the markers; a test program of Vonkeep: 11.3 s to 2.5 s in the lowering phase). The `arch ::` IR is still generated twice: open |
| B11 | `compiler.ridgun` `lower library to native` (4991-5025) | Computes no borrow masks: the functions of a library never borrow their parameters. | open |
| B12 | `compiler.ridgun` `collect disp expr` (4485) | Adds every string literal and variable name of the program to the dispatch set, which is also the borrow exclusion: a function named like any of them never borrows. | open |
| B13 | `compiler.ridgun` (6241, 6257) | `cg line` and `cg def` build the IR text again with `+` for each line. | open |
| B14 | `compiler.ridgun` (955-999) | `collect fields from list` and `ambiguous field alts` are quadratic in the number of record fields. | open |
| B15 | `compiler.ridgun` `lower agent call` (2102-2256) | Every `send_to` call site gets the whole state machine inline: several hundred instructions. | open |
| B16 | `compiler.ridgun` (3679-3680) | The name of an `:as:` pattern (the matched list of FR-COMP-024) is always stored with a clone, even when a move is allowed. | open |
| B17 | `typecheck.ridgun` (2444, 2427, 2422) | `strict fndef list errors` joins errors after its own call returns, over all the functions of the program. | open |
| B18 | `typecheck.ridgun` (2272-2276, 2227, 1765, 2213, 1620, 2688, 1867) | The bind trees are built twice, every lambda body and some sub-expressions are checked twice. | open |
| B19 | `typecheck.ridgun` (2204, 296) | `xs :: acc` and `[bind] :: env` on lists other holders keep: possible copies. To measure. | open |
| B20 | `analyzer.ridgun` (409, 430) | `collect bind accesses` builds the summary tree from the whole list at every call. | open |
| B21 | `stable/main.ridgun` (759) | The stamp walk skips only `target` and `.git`: `.stable/deps` is read and hashed at each `stable run`. | open |
| B22 | `parser.ridgun` `str bst prio` | The search trees of the compiler were ordered by a number made of four characters and the length: with names that look alike a tree became a list. Found on 2026-11-23 with tests/runtime/run-build-time.sh. | fixed in 1.0.67: a hash of the whole name |

## C. Code nobody calls

| # | Where | What | State |
|---|---|---|---|
| C1 | `compiler.ridgun` lines 61-361 | The bytecode lowering (`compile rprogram` and about 34 functions), with wrong operations inside (`compile binop`: shifts give multiply and divide, rotates give xor). | open |
| C2 | `compiler.ridgun` | `lower make repeated list` (1721), `share cons exprs` (4017), `cpu head feats` (6008), `cpu index list` (6473), `build native so library` (5209, always ends in an error), `build native fast executable` (5217, same body as `build native executable`), `cpu loop result types` (7164, same body as `cpu result types`). | open |
| C3 | `typecheck.ridgun`, `analyzer.ridgun`, `ast.ridgun`, `lexer.ridgun` | `is u8 elem` (1538); `lookup fn summary` (76), `classify expr strategy` (211), `verify rprogram` (707); `fuse has gather` (333); `count tokens` (288). | open |
| C4 | `llvm.ridgun` | `emit llvm fn` (470), `llvm target triple` (554), `llvm unroll init frame` (104, called only by itself). | open |
| C5 | `wasm32.ridgun` | `wasm module bytes` (153), `wasm f64` (18) and 18 instruction functions. | open |
| C6 | `formatter.ridgun`, `ridgunc/main.ridgun`, `pe64.ridgun` | `fmt format clause line fallback` (484); `shared ext for target` (117); `payload_len` (87). | open |

## D. Comments and help that say something else than the code

| # | Where | What | State |
|---|---|---|---|
| D1 | Headers of `compiler.ridgun`, `typecheck.ridgun`, `analyzer.ridgun`, `ast.ridgun`, `lexer.ridgun` | Give the path `src/main/ridgun/<file>`; the files are in `lib/`. `compiler.ridgun` says "Full Ridgun v0.9.0 Spec"; the `.ridgunlib` header (5038) writes "ridgunc v0.9.8". | open |
| D2 | `compiler.ridgun` (3848) | The section comment of FR-COMP-024 still says the heads are all variables. Misplaced comments at 1611, 4045, 5320, 6014. Section titles that cover much more than they name (2594-3094, 3627-3843; none between 1534 and 2419). | open |
| D3 | `typecheck.ridgun` (2459-2464, 943-945) | The list of tensor fact kinds lacks B, H, W, L; a message says "numeric operands" where `Char` and `String` pass. Section titles do not match their content (873-945, 1589-1983). | open |
| D4 | `x86_64.ridgun` (857-925) | The names and comments of the blob routines for slots 40-52 do not match their callers. | open |
| D5 | `llvm.ridgun` (1242-1248, 1289-1290) | Comments on how the cached runtime and the cache key are named do not match the code. | open |
| D6 | `parser.ridgun` (4859, 252) | "newest first" for the extension lists, and the tensor type text, do not match the code. Three hand-kept lists of built-ins differ (3253, 3347, 3488). | open |
| D7 | `stable/main.ridgun` (1662-1685), `ridgunc/main.ridgun` (240-253) | The help omits commands and flags the code accepts (`version`, `fmt`, `q`, `build --target`, `build all-targets`; `--strict`, `--timings`). | fixed in 1.0.65 for `ridgunc` (`--strict`, `--timings`); `stable` open |
| D8 | `pe64.ridgun` (191), `wasm32.ridgun` (130, 347) | "three DLLs" where there are four; a pair type written without a comma; a comment that promises a value the function does not give. | open |
