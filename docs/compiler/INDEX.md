# docs/compiler/ — what each function of the compiler does

One file for each source file of the compiler and of `stable`: one row for each function, in source order, with what it does and what it costs. The tables are those written by reading every line of the sources on 2026-11-22 (ridgunc 1.0.63), brought up to the sources of ridgunc 1.0.93 on 2026-11-25 and of ridgunc 1.0.96 on 2026-11-26; 4 085 functions. A function is a declaration that starts with `fn ::`, `idem ::`, `arch ::` or `op ::` (`op ::` is used in `stable/main.ridgun` and once in `formatter.ridgun`; `idem ::` three times in `parser.ridgun`; no file has `arch ::`). The column "Functions" and the last line of each file give the number of functions of the source. Find a function by its name: in `parser.md`, `typecheck.md`, `compiler.md`, `llvm.md` and `ridgunc-main.md` every row has the line number of 1.0.96; in the other files a row written or changed on 2026-11-25 has the line number of 1.0.81 to 1.0.86, the other rows those of 2026-11-22.

Read `FINDINGS.md` first when you look for something to fix: it is the list of what looked wrong to the readers.

| File | Source | Functions | Read when |
|---|---|---|---|
| `FINDINGS.md` | — | — | Looking for known defects, or settling one: change its state there |
| `ASSUMPTIONS.md` | — | — | The decisions taken without the owner (order of 2026-12-13), each with how to undo it: review them, or look there before you change what one of them decided |
| `design/` | — | — | The design of the compiler (ADR-0047, accepted): the audit of the sources, the rules for every change, the data of each stage, the algorithm of each phase, the order of work (see `design/INDEX.md`). Read `design/01-rules.md` before any change to the compiler |
| `closing/` | — | — | The reports of the six passes that closed the findings on 2026-11-23: the evidence for the state of an item (see `closing/INDEX.md`) |
| `lex.md` | `src/main/ridgun/lib/front/read/token.ridgun`, `lexer.ridgun` | 86 | Stage 1a of 04 (08 step 1a): the bytes of one file to its tokens with their spans, in one pass; the token holds no text |
| `layout.md` | `src/main/ridgun/lib/front/read/layout.ridgun` | 75 | Stage 1b of 04 (08 step 1b): the tokens of one file with `TOpen`, `TNext` and `TClose`, placed by one off-side rule in one pass; no later stage reads a column |
| `parse.md` | `src/main/ridgun/lib/front/read/surface.ridgun`, `cursor.ridgun`, `parser.ridgun`, `compose.ridgun` | 241 | Stage 2 of 04 (08 steps 1c and 1d): the laid-out tokens of one file to S, by recursive descent on the made tokens; one diagnostic for each fault; `read surface`, the bytes of a file to S |
| `print.md` | `src/main/ridgun/lib/front/read/print.ridgun`, `dump.ridgun` | 130 | The printer of stage 2 of 04 (08 step 1e): S back to text, changing spaces and line breaks only, comments back by span; the dump, S without its spans, the form of the comparison run |
| `compose.md` | `src/main/ridgun/lib/common/compose.ridgun` | 8 | The shapes of joining of 09 §5: `Out`, `plain`, `faults`, `then`, `give`, `gather`, `each`, `flat`, `until stable` |
| `alternatives.md` | `src/main/ridgun/lib/front/meaning/alternatives.ridgun` | 30 | Alternatives on the parameters of a function are its clauses: the one rule for the lowering, `--strict` and `stable format` (FR-COMP-038 Alternatives 12) |
| `builtins.md` | `src/main/ridgun/lib/common/builtins.ridgun` | 113 | The one registry of the built-ins (ADR-0033): the functions with their arity, the types, the constructors, the internal forms and the words of the grammar |
| `target.md` | `src/main/ridgun/lib/common/target.ridgun` | 8 | The one description of each target: its triple and layout, the generators that build for it, what it lacks and why |
| `repr.md` | `src/main/ridgun/lib/common/repr.ridgun` | 26 | How a value is laid out in a word and on the heap, and the codes the runtime routines read (ADR-0032): what the lowering and every back end share |
| `lir.md` | `src/main/ridgun/lib/back/lir/lir.ridgun`, `back/lir/compose.ridgun` | 67 | L, the machine words of 03 §8: its types, printer and verifier, and the combiner of stage 9 |
| `lir-layout.md` | `src/main/ridgun/lib/back/lir/layout.ridgun` | 122 | Stage 9, layout: M to L by the one description of values, the pool, the second entries, `read once` |
| `homes.md` | `src/main/ridgun/lib/back/lir/homes.ridgun` | 72 | Stage 9, the last pass over a function: the register or the word of the frame each slot lies in |
| `settled.md` | `src/main/ridgun/lib/back/lir/settled.ridgun` | 69 | Stage 9, before the homes for a generator that offers registers: what each word is worth, so that nothing known is asked or worked out again |
| `entries.md` | `src/main/ridgun/lib/back/runtime/entries.ridgun` | 25 | The table of the entries of the runtime: layout's own, the compiler's calls, one for each row of the registry |
| `names.md` | `src/main/ridgun/lib/common/names.ridgun` | 55 | The words on names that stand on the map by text: sets of names, places of names, names in order, the parts of a name |
| `map.md` | `src/main/ridgun/lib/common/map.ridgun` | 19 | The one map from a key to a value (`KeyMap K V`, a level tree in the order of the keys): every table by name (`KeyMap String V`) or by number (`KeyMap Int V`) |
| `id.md` | `src/main/ridgun/lib/common/id.ridgun` | 3 | The numbers that name files, symbols, locals and unknown types (03 §1), each its own type |
| `span.md` | `src/main/ridgun/lib/common/span.ridgun` | 5 | The place of what was written: a file and a range of bytes; line and column from the starts of the lines |
| `diag.md` | `src/main/ridgun/lib/common/diag.ridgun` | 16 | One diagnostic for every stage (02): kind, code, span, holder, text, notes; `ice`; the printed text of ADR-0035 |
| `graph.md` | `src/main/ridgun/lib/common/graph.ridgun` | 13 | The components of a graph that may have cycles, callees first (Tarjan, 09 §2), and what a graph reaches from some roots (`closure from`) |
| `check.md` | `src/main/ridgun/lib/front/check/` (`compose`, `declarations`, `equations`, `unify`, `solve`, `typed`, `marks`, `captures`, `cover`, `matrix`, `safety`, `tensors`, `processors`, `texts`, `strict`) | 649 | Stages 5 and 6: N to T, every function typed by equations solved callees first; the checks of T and the rules of `--strict` |
| `lowering.md` | `src/main/ridgun/lib/middle/lower/` (`compose`, `lowering`, `matching`, `mir`) | 196 | Stage 7: T to M, the decision trees of the choices, the verifier and printer of M |
| `optimiser.md` | `src/main/ridgun/lib/middle/opt/` (`compose`, `callgraph`, `opening`, `specialising`, `chosen`, `identities`, `rounds`, `loops`, `lending`, `holders`, `counts`) | 290 | Stage 8: M to M, calls opened, copies for known functions, identities, rounds, the counts of holders |
| `symbols.md` | `src/main/ridgun/lib/back/gen/symbols.ridgun` | 6 | Stage 10: the symbol and calling rule of each name of L, and the pool as data, for every generator |
| `llvm.md` | `src/main/ridgun/lib/back/gen/llvm.ridgun` | 50 | Stage 10 by LLVM: L to the IR as data, one printer |
| `expansion.md` | `src/main/ridgun/lib/back/lir/expansion.ridgun` | 22 | Stage 9 to 10, the one expansion of the rows of scalar operations into words for a generator that lacks an instruction |
| `select.md` | `src/main/ridgun/lib/back/gen/select.ridgun` | 13 | Stage 10, the one walk of selection every encoder shares (`TargetCode`) |
| `x86.md` | `src/main/ridgun/lib/back/gen/x86.ridgun` | 42 | Stage 10 by the encoder: the instructions of x86-64, its `TargetCode`, the object of a program, the printer of stage 10e |
| `asm.md` | `src/main/ridgun/lib/back/gen/asm.ridgun` | 7 | What every encoder shares: labels placed in one walk, references left to the link |
| `wasm32.md` | `src/main/ridgun/lib/back/gen/wasm32.ridgun` | 28 | Stage 10 for wasm32: each function of L one function code, structured control kept |
| `object.md` | `src/main/ridgun/lib/back/gen/object.ridgun`, `src/main/ridgun/lib/back/out/relocatable.ridgun` | 57 | Stage 10 gives the object its model holds (sections, symbols, relocations); stage 11 reads the ELF object of the runtime into it |
| `link.md` | `src/main/ridgun/lib/back/out/link.ridgun` | 33 | Stage 11: objects into one image, every name given its address, every address written |
| `elf.md` | `src/main/ridgun/lib/back/out/elf.ridgun` | 2 | Stage 11: the ELF64 executable of an image |
| `wasm.md` | `src/main/ridgun/lib/back/out/wasm.ridgun` | 83 | Stage 11 for wasm32: the program put into the module of the runtime |
| `stages.md` | `src/main/ridgun/lib/driver/stages.ridgun` | 9 | The line of stages the driver runs, and the results each command reads |
| `driver.md` | `src/main/ridgun/lib/driver/` (`pipeline`, `cache`, `jobs`, `settings`, `dumps`, `report`, `lints`) | 143 | The commands that build: the files written, the outside tools, the cache, the dumps |
| `buildfile.md` | `src/main/ridgun/lib/front/read/buildfile.ridgun` | 16 | The build file read by the parser of the language: entries, dependencies, literals |
| `prelude.md` | `src/main/ridgun/prelude/prelude.ridgun`, held as `lib/front/meaning/prelude.ridgun` | 79 | The prelude every program has, written in Ridgun and embedded by `prelude/embed.sh` |
| `files.md` | `src/main/ridgun/lib/front/meaning/files.ridgun` | 132 | Where the file an import names is: the one ordered search of FR-COMP-028 and FR-COMP-029 over the world the driver gives; 04 stage 3a, the graph of files |
| `declare.md` | `src/main/ridgun/lib/front/meaning/declare.ridgun` | 83 | Stage 3b, the symbols: one row for each declaration, constructor, field and module, the built-ins first; a second type of one name in one module said, a second `fn ::` of one template joined (08 step 2c). |
| `rowsdump.md` | `src/main/ridgun/lib/front/meaning/rowsdump.ridgun` | 18 | The printer of stage 3b: the rows in a short form, one a line, for `ridgunc dump --stage 3b`. |
| `template.md` | `src/main/ridgun/lib/front/meaning/template.ridgun` | 95 | The trie of templates of stage 3c: one for the program, each template also by its subject form; `readings`, every path from the first item a scope sees. |
| `scope.md` | `src/main/ridgun/lib/front/meaning/scope.ridgun` | 78 | Stage 3c, the scopes: the outlook of `export` of each module, the tiers of each section, the words of its modules, `declarations of`. |
| `scopedump.md` | `src/main/ridgun/lib/front/meaning/scopedump.ridgun` | 6 | The printer of stage 3c, for `ridgunc dump --stage 3c`. |
| `sigs.md` | `src/main/ridgun/lib/front/meaning/sigs.ridgun` | 147 | Stage 3d, the signatures: each written type read once in the scope of its section into a `Type`, the `Sig` of every row, and the trie with every template as cut. |
| `reader-compose.md` | `src/main/ridgun/lib/front/meaning/compose.ridgun` | 265 | Stage 4, the combiners of the reader of names: rows, pipes, runs, segments read left to right, operators joined. |
| `locals.md` | `src/main/ridgun/lib/front/meaning/locals.ridgun` | 9 | Stage 4, the locals: each word bound known by the place of the word that binds it. |
| `reader.md` | `src/main/ridgun/lib/front/meaning/reader.ridgun` | 146 | Stage 4, the leaves of the reader of names: a row cut at the marks of its operators and at its pipes, the operators joined by the levels of one table. |
| `sigsdump.md` | `src/main/ridgun/lib/front/meaning/sigsdump.ridgun` | 5 | The printer of stage 3d, for `ridgunc dump --stage 3d`. |
| `meaning-types.md` | `src/main/ridgun/lib/front/meaning/types.ridgun` | 8 | `Type` and `Sig` (03 §3) and their text |
| `meaning-symbols.md` | `src/main/ridgun/lib/front/meaning/symbols.ridgun` | 3 | the kinds, templates, bodies and facts of a declaration, held by the rows of 3b |
| `meaning-core.md` | `src/main/ridgun/lib/front/meaning/core.ridgun` | 26 | N, the core tree (03 §5), and its walk |
| `meaning-verify.md` | `src/main/ridgun/lib/front/meaning/verify.ridgun` | 26 | the verifier of N |
| `meaning-dump.md` | `src/main/ridgun/lib/front/meaning/dump.ridgun` | 21 | the dump of N (stage 4) |
| `formatter.md` | `src/main/ridgun/lib/tools/formatter.ridgun` | 1 | `stable format`, the print of S |
| `structure.md` | `src/main/ridgun/lib/tools/structure.ridgun` | 84 | `ridgunc struct`: the functions of a file in an order of definition |
| `lint.md` | `src/main/ridgun/lib/tools/lint.ridgun` | 143 | `ridgunc lint`: the rules of 01 §9 read over S, each a row (S1: the line of the folders and the cycles of modules; S2: what acts on the world outside driver/; F5: names that say no thing; F6: values no clause reads; F7: trees walked; A3: lists built forwards; D8: no program as text) |
| `timing.md` | `src/main/ridgun/lib/driver/timing.ridgun` | 3 | `--timings`: the clock of each phase, read and printed by the driver |
| `ridgunc-main.md` | `src/main/ridgun/ridgunc/main.ridgun` | 41 | The commands and flags of `ridgunc` |
| `stable.md` | `src/main/ridgun/stable/main.ridgun` | 286 | The build tool: dependencies, tests, the source stamp |
| `lineedit.md` | `src/main/ridgun/stable/lineedit.ridgun` | 47 | The line editor of the `stable>` prompt: raw terminal, keys, history (FR-TOOL-006) |

Not here: the runtime (`src/main/runtime/`, LLVM IR with a comment on each function) and the generated files `x86rt.ridgun` and `wasmrt.ridgun` (the objects of the runtime as data, written by `build-linux-x86_64.sh --module` and `build-wasm32.sh`).

How things compile, as opposed to what each function does, is in `docs/etc/`: `lists_and_concatenation.md` (lists and `::`), `cmm_architecture.md` (memory), `fused_elementwise.md` (tensor loops).

When you change a function, change its row. When you add one, add its row.
