# docs/compiler/ — what each function of the compiler does

One file for each source file of the compiler and of `stable`, or for the few that make one stage: one row for each function and each type, with what it does and what it costs. The rows were first written by reading every line of the sources on 2026-11-22 and are kept with each change; every function and type of the library had its row on 2026-12-23 (1.1.68.175). A function is a declaration that starts with `fn ::`, `idem ::` or `op ::`; the column "Functions" gives the number the sources of the row held at 1.1.68.175, 9240 in all. Find a function by its name: the line numbers are those of the day the row was written or renewed.

Read `FINDINGS.md` first when you look for something to fix: it is the list of what looked wrong to the readers.

| File | Source | Functions | Read when |
|---|---|---|---|
| `FINDINGS.md` | — | — | Looking for known defects, or settling one: change its state there |
| `ASSUMPTIONS.md` | — | — | The decisions taken without the owner (order of 2026-12-13), each with how to undo it: review them, or look there before you change what one of them decided |
| `design/` | — | — | The design of the compiler (ADR-0047, accepted): the audit of the sources, the rules for every change, the data of each stage, the algorithm of each phase, the order of work (see `design/INDEX.md`). Read `design/01-rules.md` before any change to the compiler |
| `closing/` | — | — | The reports of the six passes that closed the findings on 2026-11-23: the evidence for the state of an item (see `closing/INDEX.md`) |
| `lex.md` | `src/main/ridgun/lib/front/read/token.ridgun`, `lexer.ridgun`, `roles.ridgun` | 66 | Stage 1a of 04 (08 step 1a): the bytes of one file to its tokens with their spans, in one pass; the token holds no text |
| `layout.md` | `src/main/ridgun/lib/front/read/layout.ridgun` | 69 | Stage 1b of 04 (08 step 1b): the tokens of one file with `TOpen`, `TNext` and `TClose`, placed by one off-side rule in one pass; no later stage reads a column |
| `parse.md` | `src/main/ridgun/lib/front/read/surface.ridgun`, `cursor.ridgun`, `parser.ridgun`, `compose.ridgun` | 301 | Stage 2 of 04 (08 steps 1c and 1d): the laid-out tokens of one file to S, by recursive descent on the made tokens; one diagnostic for each fault; `read surface`, the bytes of a file to S |
| `print.md` | `src/main/ridgun/lib/front/read/print.ridgun`, `dump.ridgun` | 138 | The printer of stage 2 of 04 (08 step 1e): S back to text, changing spaces and line breaks only, comments back by span; the dump, S without its spans, the form of the comparison run |
| `compose.md` | `src/main/ridgun/lib/common/compose.ridgun` | 75 | The shapes of joining of 09 §5: `Out`, `plain`, `faults`, `then`, `give`, `gather`, `each`, `flat`, `until stable` |
| `alternatives.md` | `src/main/ridgun/lib/front/meaning/alternatives.ridgun` | 22 | Alternatives on the parameters of a function are its clauses: the one rule for the lowering, `--strict` and `stable format` (FR-COMP-038 Alternatives 12) |
| `builtins.md` | `src/main/ridgun/lib/common/builtins.ridgun`, `specs.ridgun` | 295 | The one registry of the built-ins (ADR-0033): the functions with their arity, the types, the constructors, the internal forms and the words of the grammar |
| `target.md` | `src/main/ridgun/lib/common/target.ridgun` | 65 | The one description of each target: its triple and layout, the generators that build for it, what it lacks and why |
| `repr.md` | `src/main/ridgun/lib/common/repr.ridgun` | 79 | How a value is laid out in a word and on the heap, and the codes the runtime routines read (ADR-0032): what the lowering and every back end share |
| `lir.md` | `src/main/ridgun/lib/back/lir/lir.ridgun`, `back/lir/compose.ridgun`, `printing.ridgun`, `verifying.ridgun`, `renaming.ridgun` | 120 | L, the machine words of 03 §8: its types, printer and verifier, and the combiner of stage 9 |
| `lir-layout.md` | `src/main/ridgun/lib/back/lir/layout.ridgun`, `extents.ridgun`, `together.ridgun`, `described.ridgun`, `linked.ridgun`, `numbered.ridgun`, `tracing.ridgun`, `hoisting.ridgun`, `laying.ridgun` | 543 | Stage 9, layout: M to L by the one description of values, the pool, the second entries, `read once` |
| `homes.md` | `src/main/ridgun/lib/back/lir/homes.ridgun`, `occupied.ridgun`, `sharing.ridgun` | 134 | Stage 9, the last pass over a function: the register or the word of the frame each slot lies in |
| `settled.md` | `src/main/ridgun/lib/back/lir/settled.ridgun` | 79 | Stage 9, before the homes for a generator that offers registers: what each word is worth, so that nothing known is asked or worked out again |
| `entries.md` | `src/main/ridgun/lib/back/runtime/entries.ridgun` | 41 | The table of the entries of the runtime: layout's own, the compiler's calls, one for each row of the registry |
| `names.md` | `src/main/ridgun/lib/common/names.ridgun` | 68 | The words on names that stand on the map by text: sets of names, places of names, names in order, the parts of a name |
| `map.md` | `src/main/ridgun/lib/common/map.ridgun` | 81 | The one map from a key to a value (`KeyMap K V`, a level tree in the order of the keys): every table by name (`KeyMap String V`) or by number (`KeyMap Int V`) |
| `extremes.md` | `src/main/ridgun/lib/common/extremes.ridgun` | 4 | The lesser and the greater of two numbers, the one home of the rule |
| `id.md` | `src/main/ridgun/lib/common/id.ridgun` | 6 | The numbers that name files, symbols, locals and unknown types (03 §1), each its own type |
| `span.md` | `src/main/ridgun/lib/common/span.ridgun` | 18 | The place of what was written: a file and a range of bytes; line and column from the starts of the lines |
| `diag.md` | `src/main/ridgun/lib/common/diag.ridgun` | 22 | One diagnostic for every stage (02): kind, code, span, holder, text, notes; `ice`; the printed text of ADR-0035 |
| `graph.md` | `src/main/ridgun/lib/common/graph.ridgun` | 27 | The components of a graph that may have cycles, callees first (Tarjan, 09 §2), and what a graph reaches from some roots (`closure from`) |
| `check.md` | `src/main/ridgun/lib/front/check/` (`compose`, `declarations`, `equations`, `unify`, `solve`, `typed`, `marks`, `captures`, `cover`, `matrix`, `safety`, `tensors`, `processors`, `texts`, `strictness`, `givens`, `wording`, `deeds`, `offering`, `meetings`, `needing`, `placing`, `reaching`, `copying`) | 1411 | Stages 5 and 6: N to T, every function typed by equations solved callees first; the checks of T and the rules of `--strict` |
| `lowering.md` | `src/main/ridgun/lib/middle/lower/` (`compose`, `lowering`, `matching`, `mir`, `mprogram`, `reals`, `holding`, `environs`, `weighing`, `differing`) | 1115 | Stage 7: T to M, the decision trees of the choices, the verifier and printer of M |
| `optimiser.md` | `src/main/ridgun/lib/middle/opt/` (`compose`, `callgraph`, `opening`, `specialising`, `chosen`, `identities`, `rounds`, `loops`, `lending`, `holders`, `counts`, `bounding`, `turns`, `parted`, `instancing`, `walks`, `alike`, `growing`, `ranges`, `stretches`, `owning`, `taking`, `roots`, `handling`, `viewing`, `turnlines`, `roundseen`, `rowways`, `rangefacts`, `rangeshape`, `slotting`, `proving`, `sparing`, `entering`, `backward`, `calling`, `cellwise`, `closing`, `depth`, `forways`, `narrowing`, `rowgroups`, `settling`, `statements`, `unmaking`, `unrolling`) | 2394 | Stage 8: M to M, calls opened, copies for known functions, identities, rounds, the counts of holders |
| `symbols.md` | `src/main/ridgun/lib/back/gen/symbols.ridgun` | 10 | Stage 10: the symbol and calling rule of each name of L, and the pool as data, for every generator |
| `llvm.md` | `src/main/ridgun/lib/back/gen/llvm.ridgun`, `cutting.ridgun` | 279 | Stage 10 by LLVM: L to the IR as data, one printer |
| `expansion.md` | `src/main/ridgun/lib/back/lir/expansion.ridgun` | 43 | Stage 9 to 10, the one expansion of the rows of scalar operations into words for a generator that lacks an instruction |
| `select.md` | `src/main/ridgun/lib/back/gen/select.ridgun`, `compose.ridgun`, `frames.ridgun` | 53 | Stage 10, the one walk of selection every encoder shares (`TargetCode`) |
| `x86.md` | `src/main/ridgun/lib/back/gen/x86.ridgun` | 103 | Stage 10 by the encoder: the instructions of x86-64 and its `TargetCode` (stage 10e prints them) |
| `arm64.md` | `src/main/ridgun/lib/back/gen/arm64.ridgun` | 124 | Stage 10 by the encoder: the instructions of ARM64 and its `TargetCode` (stage 10a prints them) |
| `encoding.md` | `src/main/ridgun/lib/back/gen/encoding.ridgun` | 17 | What a processor gives an encoder (`NativeCode`), and the object of a program and its text from that, for every processor |
| `asm.md` | `src/main/ridgun/lib/back/gen/asm.ridgun` | 10 | What every encoder shares: labels placed in one walk, references left to the link |
| `wasm32.md` | `src/main/ridgun/lib/back/gen/wasm32.ridgun`, `webcode.ridgun` | 55 | Stage 10 for wasm32: each function of L one function code, structured control kept |
| `object.md` | `src/main/ridgun/lib/back/gen/object.ridgun`, `src/main/ridgun/lib/back/out/relocatable.ridgun`, `src/main/ridgun/lib/common/packed.ridgun` | 90 | Stage 10 gives the object its model holds (sections, symbols, relocations); stage 11 reads the ELF object of the runtime into it |
| `link.md` | `src/main/ridgun/lib/back/out/link.ridgun`, `compose.ridgun` | 69 | Stage 11: objects into one image, every name given its address, every address written |
| `elf.md` | `src/main/ridgun/lib/back/out/elf.ridgun`, `reaching.ridgun` | 44 | Stage 11: the ELF64 executable of an image |
| `wasm.md` | `src/main/ridgun/lib/back/out/wasm.ridgun` | 75 | Stage 11 for wasm32: the program put into the module of the runtime |
| `stages.md` | `src/main/ridgun/lib/driver/stages.ridgun` | 31 | The line of stages the driver runs, and the results each command reads |
| `driver.md` | `src/main/ridgun/lib/driver/` (`pipeline`, `cache`, `jobs`, `settings`, `dumps`, `lints`, `paths`, `projectfiles`, `operations`, `commandline`, `bundles`) | 235 | The commands that build: the files written, the outside tools, the cache, the dumps |
| `buildfile.md` | `src/main/ridgun/lib/front/read/buildfile.ridgun`, `src/main/ridgun/lib/common/filevalues.ridgun` | 18 | The build file read by the parser of the language: entries, dependencies, literals |
| `prelude.md` | `src/main/ridgun/prelude/prelude.ridgun`, held as `lib/front/meaning/prelude.ridgun` | 177 | The prelude every program has, written in Ridgun and embedded by `prelude/embed.sh` |
| `files.md` | `src/main/ridgun/lib/front/meaning/files.ridgun` | 109 | Where the file an import names is: the one ordered search of FR-COMP-028 and FR-COMP-029 over the world the driver gives; 04 stage 3a, the graph of files |
| `declare.md` | `src/main/ridgun/lib/front/meaning/declare.ridgun` | 119 | Stage 3b, the symbols: one row for each declaration, constructor, field and module, the built-ins first; a second type of one name in one module said, a second `fn ::` of one template joined (08 step 2c). |
| `rowsdump.md` | `src/main/ridgun/lib/front/meaning/rowsdump.ridgun` | 19 | The printer of stage 3b: the rows in a short form, one a line, for `ridgunc dump --stage 3b`. |
| `template.md` | `src/main/ridgun/lib/front/meaning/template.ridgun` | 118 | The trie of templates of stage 3c: one for the program, each template also by its subject form; `readings`, every path from the first item a scope sees. |
| `scope.md` | `src/main/ridgun/lib/front/meaning/scope.ridgun` | 81 | Stage 3c, the scopes: the outlook of `export` of each module, the tiers of each section, the words of its modules, `declarations of`. |
| `scopedump.md` | `src/main/ridgun/lib/front/meaning/scopedump.ridgun` | 6 | The printer of stage 3c, for `ridgunc dump --stage 3c`. |
| `sigs.md` | `src/main/ridgun/lib/front/meaning/sigs.ridgun`, `signing.ridgun` | 187 | Stage 3d, the signatures: each written type read once in the scope of its section into a `Type`, the `Sig` of every row, and the trie with every template as cut. |
| `reader-compose.md` | `src/main/ridgun/lib/front/meaning/` (`compose`, `reading`, `lines`, `targets`, `shapes`, `runs`, `paths`, `letters`, `guarding`, `declaring`, `agents`, `reached`, `results`, `notfound`, `forms`, `refusing`, `piecing`, `parens`) | 504 | Stage 4, the combiners of the reader of names: rows, pipes, runs, segments read left to right, operators joined. |
| `locals.md` | `src/main/ridgun/lib/front/meaning/locals.ridgun` | 25 | Stage 4, the locals: each word bound known by the place of the word that binds it. |
| `reader.md` | `src/main/ridgun/lib/front/meaning/reader.ridgun` | 68 | Stage 4, the leaves of the reader of names: a row cut at the marks of its operators and at its pipes, the operators joined by the levels of one table. |
| `sigsdump.md` | `src/main/ridgun/lib/front/meaning/sigsdump.ridgun` | 5 | The printer of stage 3d, for `ridgunc dump --stage 3d`. |
| `meaning-types.md` | `src/main/ridgun/lib/front/meaning/types.ridgun` | 32 | `Type` and `Sig` (03 §3) |
| `spelling.md` | `src/main/ridgun/lib/front/meaning/spelling.ridgun` | 22 | The names as text: a symbol by its row and the way it is written (`SymNames`), a type and a signature (`Namer`) |
| `meaning-symbols.md` | `src/main/ridgun/lib/front/meaning/symbols.ridgun` | 11 | the kinds, templates, bodies and facts of a declaration, held by the rows of 3b |
| `meaning-core.md` | `src/main/ridgun/lib/front/meaning/core.ridgun` | 78 | N, the core tree (03 §5), and its walk |
| `meaning-verify.md` | `src/main/ridgun/lib/front/meaning/verify.ridgun` | 34 | the verifier of N |
| `meaning-dump.md` | `src/main/ridgun/lib/front/meaning/dump.ridgun` | 22 | the dump of N (stage 4) |
| `formatter.md` | `src/main/ridgun/lib/tools/formatter.ridgun` | 1 | `stable format`, the print of S |
| `structure.md` | `src/main/ridgun/lib/tools/structure.ridgun` | 80 | `ridgunc struct`: the functions of a file in an order of definition |
| `lint.md` | `src/main/ridgun/lib/tools/lint.ridgun` | 271 | `ridgunc lint`: the rules of 01 §9 read over S, each a row (S1: the line of the folders and the cycles of modules; S2: what acts on the world outside driver/; F5: names that say no thing; F6: values no clause reads; F7: trees walked; A3: lists built forwards; D8: no program as text) |
| `timing.md` | `src/main/ridgun/lib/driver/timing.ridgun` | 9 | `--timings`: the clock of each phase, read and printed by the driver |
| — | `src/main/ridgun/lib/common/version.ridgun` | 1 | The version of the toolchain, which `ridgunc version` and `stable version` say; its one function needs no file |
| `ridgunc-main.md` | `src/main/ridgun/ridgunc/main.ridgun` | 84 | The commands and flags of `ridgunc` |
| `stable.md` | `src/main/ridgun/stable/` but `lineedit` | 45 | The build tool, one module for each job; what it asks of `ridgunc` (FR-TOOL-008) |
| `lineedit.md` | `src/main/ridgun/stable/lineedit.ridgun` | 45 | The line editor of the `stable>` prompt: raw terminal, keys, history (FR-TOOL-006) |
| `binary.md` | `src/main/ridgun/lib/common/binary.ridgun`, `keyset.ridgun` | 48 | Whole numbers as a machine holds them |

Not here: the runtime (`src/main/runtime/`, LLVM IR with a comment on each function) and the generated files `x86rt.ridgun`, `arm64rt.ridgun` and `wasmrt.ridgun` (the objects of the runtime as data, written by `build-linux.sh --module` and `build-wasm32.sh`).

How things compile, as opposed to what each function does, is in `docs/etc/`: `lists_and_concatenation.md` (lists and `::`), `cmm_architecture.md` (memory), `fused_elementwise.md` (tensor loops).

When you change a function, change its row. When you add one, add its row.
