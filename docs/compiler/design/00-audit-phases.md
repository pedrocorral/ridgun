---
id: DESIGN-COMP-00B
title: Audit of the compiler sources — findings by phase
status: accepted
related: [DESIGN-COMP-00, ADR-0047]
read_when: Before working on one file of the compiler, to know what is wrong in it; to find the evidence for a root cause.
---
# 00b — Audit: findings by phase

How to read. `C1`…`C12` are the root causes of `00-audit.md`. A line number is of the tree of
2026-12-13 (1.1.68.18). ✓ marks a claim whose lines I opened or counted again; the rest is as the
reader of that part reported it. The full reports of the readers are not kept in the repository.

Abbreviations: `P` parser, `L` lexer, `R` resolve, `M` modules, `T` typecheck, `C` compiler
(lowering), `F` fuse/parse, `U` cpuops, `V` llvm, `X` x86_64, `A` arm64.

## 1. Reading: lexer and parser (5 443 lines, 758 functions)
| Where | Finding | Cause |
|---|---|---|
| L:902, P:4181-4302 | A token has no place. The place is in the newline token of its line, found by counting tokens; every pass that adds a token rebuilds the newline | C1 |
| P:562 and 33 more | Types are read into text (`"[(A, B)]"`, `"Tensor:E@d1,d2"`), then scanned again by the parser itself | C3 |
| P:947, P:966 | An error in a type is written into the type text and cut out by offsets 14 and 19 | C3, C12 |
| P:1458, 2368, 1737-1801 ✓ | The parser imports `middle.opt.fuse` and builds fused nodes while reading | C7, C10 |
| P:2462, 2298, 1123 | Meaning by spelling: `a_ij = e` becomes a mutation and a clone; a tensor default by the name of the type | C2 |
| P:4099-4360 | `arch ::` / `idem ::` are a macro over tokens that writes marker functions whose body is a number | C2 |
| P:2474, 2544, 3682 | A block ends where the rest of the line "has an equals" or "has a fat arrow"; the columns were dropped after the layout pass | C1 |
| L:541, L:600, L:260 | The lexer rescans the raw line to decide a keyword; `do` is a keyword when the text before it contains `"with timeout"` | C12 |
| P (whole) | 100 functions named `finish`/`wrap`/`prepend`; 74 named `cont`/`step`/`more`; 11 scanners of a line at depth 0; 7 skippers for recovery | C8 |
| P:700, 1403, 1427, 729, 577 | Silent defaults: `EInt 0`, `EUnit`, `PatWild`, `"()"` for what is missing; `mark binop _ = OpAdd` | C12 |
| P:2738-3471, 4374, 4406 | Later jobs in the parser file: lambda lifting, arity tables, `ridgunc steps`, import path search | C7 |
| L:76, M:2080 | `TokBadInt` is three things, told apart by `str starts with s "char "` | C12 |

## 2. Names: resolve (3 633 lines, 513 functions)
| Where | Finding | Cause |
|---|---|---|
| R:556-857 | A 300-line pass encodes `_` as `__U__` and subscripts as `__S__`; six splitters cut names again, two know `__U__` | C2 |
| R:1298, 2165 | A written `m.x` and a resolved `m.x` are one text in one node; "has a dot" is read as "collided" | C2 |
| R:1511, 1753, 2057, 3186, 1684 | The tier rule of ADR-0031 written five times over maps keyed by `"module.name"` | C8, C12 |
| R:2449-2545 | Five loops scan the whole table for each item; a template is split from its text again at each try; the table is rebuilt at 8 call sites | C2 |
| R:2671-2685 | The head of a call is read by seven guards in order, each traced to a finding | C12 |
| R:102-3487 | Eight full walks of `RExpr`, six or seven of each body; the local scope rebuilt four times | C1 |
| R:3379-3416 | Facts as tagged texts `"e:" "p:" "u:" "w:" "b:"`; `OpaqueName` is five positional strings | C2, C8 |
| R (17 signatures) | `ctor_map fn_map field_map` on 106 lines, never read; `cur_mod`, `tnames`, `field_names` as dead | C8 |
| R:1455, 2077, 2171 | A name not found is kept "as written", silently; an unknown `m.f` gives no error | C12 |
| R:2503 ✓ | `rd no hit` prints and calls `sys exit 70` inside the reader | C7 |
| R:2836-2919 | The resolver parses operators, builds tensor nodes, prunes dead library code, checks visibility, sorts `||` lines | C7 |

## 3. Modules, common, driver (about 4 000 lines)
| Where | Finding | Cause |
|---|---|---|
| ast:60, 127 ✓ | One `RExpr` / `RForm` for all stages | C1 |
| ast:179 ✓ | `FnDef String [String] String`: name and types as text | C2, C3 |
| ast:320-328 | Facts for the lowering keyed by names and by printed expressions, carried in the error list | C4 |
| ast:286, 366-370 | `RInstr` (57 constructors), `RCompiledFn`, `RCompiledProg`, `RDimBind`: made and read by nobody | C12 |
| M:682 ✓ | The prelude is a 427-line Ridgun program in a string literal, tokenised at every run | C7 |
| M:232-327 | The core of the parser (`scan op header`, `parse fn cases`) lives in `modules` | C7 |
| M:438-529 | Import search by guessed paths: 12 stems × 2 extensions, 9 places up to `../../../../.stable/deps`; a file "exists" when reading it gives text | C12 |
| M:1468-1478 | The import line is found in tokens, then cut again from the source text with `str slice ln 7` | C2 |
| M:1604-1730 | Two bundle formats read by marker lines; an unknown line is skipped silently | C12 |
| builtins (whole) ✓ | 12 tables by the same spelling that disagree; line 303 is one line of 9 880 characters | C9 |
| target:23 | `Target String String String String String`; `== "llvm"`, `file for format "elf" "X86_64"` | C2 |
| main, M:1904, U:2002, C:5238, emit:82 | The pipeline is composed in five files; `--strict` and `--lib` run the front end 2–3 times | C7 |
| main:383, C:5779 | The default target is `x86_64-linux` whatever the machine is | C12 |

## 4. Types: typecheck (about 5 000 lines, 702 functions)
| Where | Finding | Cause |
|---|---|---|
| T:1716-1740 ✓ | `agree` / `holds`: 58 call sites; each converts two types, makes a solution, unifies, counts errors, drops the solution | C4 |
| T:3538 ✓, 3262 ✓ | A guard block has the type of its first branch; a list that of its first element | C4 |
| T:2363, 2432 | Operators typed by a cascade of guards; `and` on two unknowns is `Bool` because that guard is first | C4 |
| T:3878-3917, 3207 | 13 clauses of `check expr` and 7 of `finish call check` on the text of the callee | C9 |
| T:2946-3011 | `collect poly binds` / `subst poly type`: a second mechanism beside `instantiate` | C4 |
| T:916-1099 | Mutability asked by printing the type, splitting it into words and looking up `"T:"+word` | C3 |
| T:1243, 1693, 2946, 2086, 4436 | Five definitions of "is a type variable" | C3 |
| T:4539 ✓, 4497-4557 | The checker renames functions (`__user__`) and houses collectors the lowering imports | C1, C7 |
| T:2003 | "bind this Tensor[U8] to a variable before using it here": a rule of the language that exists for the lowering | C4 |
| T (whole) | Results are `(RType, [RTypeError])`; 34 functions only project or re-wrap them; `fn_name` 841 times | C8 |
| T:3702, 3997, 4209 | Errors dropped: of `learned type`; of a body after a pattern error; of coverage when any other error exists | C12 |
| T:2612, 4579 | Message text read back (`str contains msg "(in the function '"`); `__user__` cut out of any message | C2 |
| T:4721-5011 | Strict mode scans tokens and parses again | C7 |

## 5. Inference, cover, analyzer, tools
| Where | Finding | Cause |
|---|---|---|
| infer/mod:271 ✓ | `unify` accepts `embeds` both ways and binds nothing | defect |
| infer/mod:250 ✓ | Lists of different length unify silently | defect |
| infer/mod:130 ✓ | `restrict`, the constrained unknown, is called only by a test | C4 |
| infer/walk:317, 234 | 15 of 32 forms and most `RForm`s are a fresh unknown: no equation | C4 |
| infer/walk:429 | Which functions are inferred is decided by `str starts with v "__rg_lambda_"` | C2 |
| cover:168-214 | The type of a column is guessed from constructor names, three tries in order | C4 |
| cover:531-547 | The captures of a lifted function guessed as "same variable name at place k in every clause" | C1 |
| analyzer:271 | "Interprocedural" effects are two passes in source order, no fixed point | C12 |
| analyzer:280-296, 530 | Types from text (`str starts with pty "Tensor"`); five call names by hand beside the registry | C3, C9 |
| analyzer:58, 229 | Cost tiers and strategies computed at every build; nothing reads them | C12 |
| analyzer:361, 192 | "KEPT AS IT WAS": blocks, guards, `where`, parallel pipes are not walked | C12 |
| formatter (whole) | Reads the language from line text with its own word scanner, clause matcher and keyword list; rewrites code under a header that says "purely aesthetic" | C1 |
| structure:189-199 | A header line is tokenised and parsed again to find its name; line kinds are bare Ints | C1 |

## 6. Lowering: compiler.ridgun and moves.ridgun (6 286 lines)
| Where | Finding | Cause |
|---|---|---|
| C:5597 | The input is the untyped tree and `[RFactOf]`; no expression has a type | C4 |
| C:2244 ✓, 2551, 2622 | A function value is the text of its name; a closure is a 2-tuple found by `NMatchTuple sp 2` (12 places); an agent is a 3-tuple | C2, C5 |
| moves:154-295 | Three run-time dispatchers compare function names one by one, with a hand list for each arity 0, 1, 2, 3, ≥4 | C2 |
| C:2726-2884 ✓ | `lower agent call`: 160 lines, one of 2 052 characters, the mailbox sequence nine times | C5 |
| C:238, 585, 650 ✓ | The lowering parses Ridgun source kept in string literals; stubs with false bodies are replaced by name in 11 clauses | C7 |
| C:5018-5046 | Patterns are tested clause by clause, each from the start; no decision tree | C5 |
| C:1934, 1699, 1527, 3766-3893, 4341-4571, 5392-5546 | The eleven mechanisms of memory management | C6 |
| C:3377-3441, 2228-2247 | A call is decided by an eleven-step cascade; a name by six ordered guesses | C4 |
| C:1465 ✓, 2584 ✓ | "Heavy" (self-recursive or tensor syntax) decides the thread of an agent step | defect |
| C:2552, 2555 | The arguments of an indirect call are lowered twice, once for each path | C5 |
| C:3824/4351, 3973/4398, 4714/4867 | Plain and tail versions of statements, `where` and patterns, already different | C5 |
| C:5604, 5614, 5264 | Reachability by name, run twice, fed by hand edges; its result is then read as a fact (`env fn arity env "__rg_gt_poly"`) | C2 |
| C:5175-5250, 5728-5783 | The `--so` driver and the executable cache, with shell lines built from unescaped paths | C7 |
| moves:102 ✓, C:3315, 5403 | Defaults: function id 0, slot 0, `PatVar ""` | C12 |
| C (whole) | 26 jobs in each half; 31 walks of `RExpr`; 25 walks of the program before the first instruction; 30 bare `NBinOp <number>` | C1, C8 |

## 7. Fusion and processor operations (4 300 lines)
| Where | Finding | Cause |
|---|---|---|
| code:34-97, 33 call sites | The fused program is text, tokenised again at each use, in two dialects | C10 |
| F:731-744, 1588 | The repeat rule matches six statement shapes that the join step printed; places are stripped from the whole function to allow it | C1, C10 |
| F:196 and 9 more | Which tokens take a leaf is restated in ten places that differ | C9 |
| F, check, lower, U | Five stack interpreters of the same program; 12 tables of the five element kinds in five encodings | C9 |
| F:1010 ✓ | Calls `into target`, which no file defines | defect |
| F:153-164, 440, 1089 | Roles as the strings `"place"`, `"state"`, `"same"`, `"step"`; temporaries named `":reps:" + name`, `":tup-fz"` | C2 |
| F:463 | `fuse rep checked` takes 21 parameters | C8 |
| U:1178 | `cpuops` is a second lowering, from the tree to LLVM text, that reads the fuse program once more | C5, C7 |
| U:734, 1006 | The text of an SSA name says what a value is (`str starts with t "%tb"`) | C2 |
| U:1385 | A wide body is generated, then dropped when its error list is not empty: errors as control flow | C12 |
| U:1719-1749, F:887, C tail call | Three unrelated readings of "a function that calls itself", each with its own narrow shape | C12 |
| U:1807-2023 | The file also holds the entry of the lowering, the build driver, the target dispatch and the cache policy | C7 |

## 8. LLVM back end (1 934 lines)
| Where | Finding | Cause |
|---|---|---|
| V:306-492 | `emit llvm instr`: 86 clauses of text templates over `%acc` and `%frame`; about 30 % of the file is string literal | C5, C11 |
| V:690-1367 | 678 lines compile the fuse text again into a second token type `RFz`; "both must give the same result" as the runtime | C10 |
| V:532-554 | Four peepholes on sequences the lowering writes, each from one benchmark | C1 |
| V:1561, 1696, 1803-1820 | Reads its own text back: cuts a body by `str len`, counts `\n`, rewrites `define ` by prefix | C2 |
| V:139, 80, 1613, 1740, 1858 | Int fields read by size: `off >= 2^40` is a hashed name; arity stored as `ar + 100` | C12 |
| V:1465-1522, 1906 ✓ | A shell program as string constants inside the generator; files in `/tmp` trusted when present | C7, defect |
| V:1771 ✓ | Parts are chosen by a hash of the name, not by the call graph (ADR-0015 rule 1) | C11 |
| V:306-492, 1350 | The runtime interface is 88 symbols written as literals with hand-written signatures | C9 |
| V:1390, 616 | A second assembler of a module that only a test calls | C12 |
| V (8 functions) | `rodata_len` passed 49 times and read by no template | C8 |

## 9. Pure back ends and writers
| Where | Finding | Cause |
|---|---|---|
| X:1309, A:602, wasm:135 | Instruction selection three times: 77 + 77 + 75 clauses for 75 constructors | C11 |
| X:175-692, 847-1085 | 93 KB of old runtime as lists of numbers, and 8 KB of hand-assembled routines inside the encoder | C11 |
| X:1035-1059 | `x86 builtin call`: 22 tests of a built-in by name, then ranges of its number | C9 |
| X, A | 118 offsets typed by hand (`cur_vaddr + 23`, `+ 357`); rel8 jumps typed as bytes; each instruction encoded four times to get sizes | C5, C11 |
| A:93-210 ✓ | Stubs that do not do the operation; the refusal list omits some of them | defect |
| A:585 | A tail call to another function is a call and a return: the stack grows | defect |
| X:161 ✓, x86flat:88 ✓ | An unknown runtime name gives the address of `init_frame`, or 0 | C12 |
| elf64:17 ✓ | The instruction type, the words of values and the function numbers live in the ELF writer; every format is written by `write elf64 executable` | C7 |
| macho64 (whole) ✓ | Unreachable: `target needs page hashes` stops the build first | C12 |
| pe64:53, 16-37 | Windows: `syscall` sites "found by disassembly" patched to `ud2` and emulated; two C layers as bytes | C11 |
| X:1357, A:670, macho:151, 179, pe:222, 343 | The driver of an image written six times; "four addresses at 0x400080" in four builders | C11 |
| elf64:266-303 | Sentinel codes still choose an operation inside one runtime entry (`-1…-5`, `-10-k`, `1000+k`) | C12 |

## 10. The same thing, counted across the files
| Thing | Copies |
|---|---|
| Parsers or scanners of a type text | parser, resolve, typecheck, fuse, cpuops, analyzer: 6 |
| Tokenisers of source or of a compiler-made text | lexer, formatter, structure, three for fuse, import lines, bundles: 8 |
| Overload choice | `infer pick`, `resolve callee for args` (the comment says they diverged) |
| "What starts a declaration" | 6 lists in lexer and parser that differ; 6 more in the formatter |
| Lists of numeric element types | builtins, parser:1085, modules:2067, and the 12 tables of fuse |
| Length of a list | 5 in parser, 5 in typecheck, `count fndef list` in modules |
| Hex decoder | `x86rt.ridgun`, `wasm32.ridgun` |
| Write to standard error and exit, from inside a stage | compiler (3), resolve, moves, cpuops |
