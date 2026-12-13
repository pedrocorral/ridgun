---
id: DESIGN-COMP-00
title: Audit of the compiler sources — the root causes
status: accepted
related: [ADR-0047, ADR-0009, ADR-0029, ADR-0031, ADR-0032, ADR-0013, ADR-0015, ADR-0045, ADR-0046]
read_when: To know what is wrong in the compiler today and why; before judging a fix as "local" or "of the root".
---
# 00 — Audit: the root causes

Sources read: `src/main/ridgun/lib` and `ridgunc/main.ridgun` at 1.1.68.18 (2026-12-13), every hand-written
line. Findings by file, with lines, are in `00-audit-phases.md`.

## 1. Verdict
The compiler works because each of some hundreds of faults got its own repair. It is not built on a
data model that makes those faults impossible. Twelve root causes explain almost every finding; they
are of data, not of style. No function is very wrong on its own: of about 5 200 functions fewer than a dozen
are over 100 lines. The dirt is in what the functions pass to each other.

The strongest evidence is in an accepted decision. ADR-0046 (2026-12-13) wanted to record that a
function is a part the compiler wrote for a declaration. The clean answer, a field on the declaration,
was refused because "`FnDef` is matched in 126 places". So the fact went into the spelling of the name
(`f_idembody`), with one function to write the spelling and one to read it back. When the right fix
costs 126 edits and the wrong one costs two functions, every agent chooses the wrong one, each time.
That is how the code got here, and no rule about style will stop it. The types must change first.

## 2. Method and limits
- Ten readers each read one part whole and wrote a report; nothing was built or run. I then counted
  again, with `grep` and `awk`, the claims this file gives as numbers, and opened the lines of the
  claims marked ✓ in `00-audit-phases.md`.
- Counts leave out generated files (`x86rt`, `x86flat`, `wasmrt`, `llvminl`) and lines over 1 500
  characters (machine code as lists).
- Another session was changing `typecheck.ridgun`, `ast.ridgun`, `parser.ridgun` and the files of
  `fuse` while the readers worked. Line numbers there may be off by some lines.
- Not audited: the runtime (`src/main/runtime`, 22 370 lines of LLVM IR), `stable/`, the tests.
- A claim about behaviour ("gives wrong code") is read from the code, not observed, unless it says so.

## 3. The size of the problem
| Measure | Value |
|---|---|
| Hand-written lines / bytes / functions | about 39 200 / 2.4 MB / 5 220 |
| Largest files (lines) | `compiler` 5 785, `typecheck` 4 982, `parser` 4 465, `resolve` 3 633, `modules` 2 225, `cpuops` 2 024, `llvm` 1 934, `fuse/parse` 1 612 |
| Constructors of the one tree: `RExpr` / kinds of `RForm` / `RNativeInstr` | 32 / 41 / 75 |
| Functions with 7 or more parameters (most: 21, `fuse rep checked`) | 190 |
| Functions that are one instruction switch: `lower expr`, `emit llvm instr`, `x8664 encode instr`, `arm64 encode instr`, `check expr`, `lower agent call`, `wasm instr` | 301, 190, 177, 164, 166, 160, 110 lines |
| Separate full walks of `RExpr`, each with its own helpers (readers' count) | more than 60 |
| Tests of a text against a literal (`== "x"`, `!= "x"`) | 279 |
| Calls that cut or search a text (`str starts with`, `str contains`, `str slice`, …) | 830 |
| Places that parse or print a type as text (`parse type str`, `rtype to str`) | 175 |
| Reserved names written into texts (`"__…`) | 145 |
| Look-ups of a built-in by its name at a call site (`call number "…"`) | 134 |
| Memory instructions written by hand in the lowering (`NCloneSlot`, `NMoveSlot`, `NCmmDropSlot`, …) | 276 |
| Offsets typed by hand inside encoders (`cur_vaddr + N`) | 118 |
| `echo`, `sys exit`, `shell exec`, file I/O inside library files | 96 |
| Comments that tell history ("Up to 1.x …") / that cite a finding or task | 241 / 345 |

## 4. The twelve root causes
Each has: what it is, the evidence, the family of faults it produces, and the answer of the design.

### C1. One tree for every stage
`RExpr` (`common/ast.ridgun:60`) is made by the parser and rewritten in place by the resolver, the
normalizer, the fusion, the checker (`shadow builtins`) and the lowering. Nodes private to one stage
live in the shared type: `ESpine`, `EOpMark` (reader only), `EAt` (places), and 41 kinds of `RForm`
from five stages (`FLambda`, `FFuse String`, `FMove`, `FLend`, `FSlot`, `FCpuUnit` …). The invariant
"after stage X there is no node Y" is a comment (`ast.ridgun:66`).
- Produces: "pass P did not know node Q" (FINDINGS E30 and its kin); `program without places`, a
  second copy of the whole program; passes that undo what an earlier pass wrote (`rd out is name`,
  `grouped name`); passes that match the exact statements another pass printed (`fuse rep step`,
  `match tup unpack stmts`, the four peepholes of `emit llvm instr list`).
- Answer: five types, S N T M L, one for each stage (02, 03).

### C2. A name is a text
Words are joined with `_`; a written `_` becomes `__U__`; a subscript becomes `a__S__k`; a collision
adds `module.`; a shadowed built-in gets `__user__`; a lambda is `__rg_lambda_<k>`; a part is a
suffix (`_idembody`, `_cpuvariant_v2`). Six hand splitters cut names again and two of them disagree
on `__U__`. A function *value* at run time is the text of its name, and three dispatchers compare
texts to call it (`compiler.ridgun:2244`, `moves.ridgun:154-295`).
- Produces: every "reserved spelling" fault; a user name that looks like a part is read as one
  (`role mark at` searches anywhere in the name); a String equal to a function name is callable;
  locals that shadow a name are not seen by passes that go by name (the inliner, `struct`).
- Answer: `Sym` and `Local` numbers from stage 3; text at three edges only (02 Identity).

### C3. A type is a text, and there are three types of type
The tree holds types as `String` (`FnDef String [String] String`). The checker parses them
(`parse type str`), prints them to compare (`(rtype to str t) == b`), and splits the print into
words to ask "is it mutable". An error in a type is written *into* the type text
(`__type_fault__…__end_type_fault__`) and cut out later by offsets. Beside the text there are
`RType` (checker) and `IType` (inference), joined by two conversion functions used 46 times.
`TyVar String` means five things (a letter of a signature, `U8`, `_out`, `Result`, `Actor`).
- Produces: every "the two readers of a type disagree" fault (E38 and before); guesses such as
  `str starts with pty "Tensor"`; two more parsers of type text in `fuse` and `cpuops`.
- Answer: `Sig` parsed once at stage 3; one `Type` (03 §3).

### C4. The checker computes types and throws them away
ADR-0009 and ADR-0029 said it; neither is done in substance.
`check expr` types every expression bottom-up with no expected type and returns `(RType, errors)`;
nothing is stored. A second typing walk (`infer`) exists and is used as a yes/no oracle: `agree`
and `holds` (58 call sites) convert both types, make a fresh solution, unify, count the errors and
drop the solution. The lowering gets "facts" in the error list (`RTypeError = TcError | TypeFact`),
keyed by the *name* of a variable or by `msg site key`, the expression printed as text.
- Produces: first-branch and first-element typing (`check guard expr first`, `finish list type`);
  facts merged to "unknown" when two bindings share a name; run-time tests where the type was known
  (`NIsList`, `NMatchTuple sp 2`); a language restriction that exists only for the lowering
  ("bind this Tensor[U8] to a variable before using it here").
- Answer: one inference that gives T, a type on every node (05).

### C5. The low-level form is a stack of slots with no structure
`RNativeInstr` is an accumulator machine with numbered frame slots and flat labels. It is declared in
the ELF writer (`back/out/elf64.ridgun:17`). Labels and frame sizes are counted by hand at each emit
site (`nc set lbl st (lbl + k)`); `lower agent call` uses slots `sp` to `sp+31` and label offsets to
`+41`, and its comments record the faults from miscounting.
- Produces: no liveness, so memory management is eleven syntactic mechanisms on the tree (C6);
  pattern matching clause by clause with re-tests; every back end rebuilds control flow from jumps;
  LLVM gets text templates over `%acc` and `%frame` and must find the values again.
- Answer: M (normal form, join points) for analysis; L (structured, words) for output (03 §7-8).

### C6. Memory management has no owner
Clone on every read; `move once` by counting names in a clause; `take field`; `share cons`; borrow
masks with a global exclusion list; last-use drops per block, written twice (plain and tail);
deferred moves of tail calls; `NClearLocals`; hand-written clone/drop in instruction lists; `FMsgCopy`
/`FLend`; a back-end rule for `::`. 81 functions emit a memory instruction. FR-COMP-002 asks for an
alias table (`RCmmAlias`) and `drop_unless`; neither word is in the sources or the runtime.
- Produces: the leak and double-free families; each new form needs its own drop logic in two places.
- Answer: one ownership pass over M (06).

### C7. The phases are a knot
`parser` imports `resolve`, `modules`, `buildfile` and `middle.opt.fuse`, and they import it back.
`typecheck` imports `fuse`, `parser`, `lexer`, `modules`. `compiler`, `moves`, `cpuops`, `emit` import
each other and every back end. `llvm` imports `parser` and `resolve`. Every back end imports the ELF
writer. The pipeline is sequenced in five files (`modules:1904`, `cpuops:2002`, `compiler:5238` and
`:5770`, `emit:82`, `typecheck:5002`), none of them the driver. `--strict` and `--lib` run the front
end two or three times. Stages print, exit and run shells.
- Produces: no stage can be tested alone; a change anywhere can break anything; ADR-0045 could only
  move files, not cut imports.
- Answer: a line of folders that import leftwards; the driver owns I/O (02).

### C8. State is positional and plumbing is most of the code
`RModCtx` has 14 positional fields, `RTcProg` 10, `RNativeEnv` 9 (holding 17 maps by name), `ISolve`
7, `RLlFn` 8. Results are tuples, taken apart by small functions: in the parser 100 functions are
named `finish…`, `wrap…` or `prepend…` and 251 of 636 have three lines or fewer. Three maps travel
through 17 signatures of `resolve` and are never read. `fn_name` appears 841 times in `typecheck`,
only to tag errors.
- Produces: one grammar rule spread over six functions; dead parameters nobody dares remove.
- Answer: records with named fields; one state value for each stage (01 rules).

### C9. Facts about built-ins live in many tables and in the callers
`builtins.ridgun` has 12 parallel tables keyed by the same spelling, and they disagree (14 rows
without a type, 24 without a number). Outside it, about 190 literals name a built-in at a call site;
`lower expr` has 15 clauses on `ECall "<name>"`, `check expr` 13, `x86 builtin call` 22 guards.
The five element kinds of a tensor have 12 tables in five encodings in `fuse` alone.
- Produces: "the list was not updated" (E2, E10, E11, E37).
- Answer: one row for each built-in, a symbol like any other; a stage reads the row (03 §2).

### C10. Fusion is a text program decided before types exist
The reader builds `EForm (FFuse "<postfix text>") leaves`. The text is tokenised again at 33 call
sites by three tokenisers (the compiler, LLVM's `fz tok`, the runtime), and five stack interpreters
restate what each token takes. Fusion is decided in the parser from the spelling of a variable
(`a_ij`) and from type texts. The repeat rule (FR-COMP-036) matches six statement shapes that fusion
itself printed a moment before, and strips every place of the function so that they match.
- Produces: the E38 family; a possible live defect (§7).
- Answer: `Each` in T, `MLoop` in M: a typed value from recognition to the back ends (06).

### C11. Each back end is written again; there is no object
Instruction selection exists three times (77 + 77 + 75 clauses) and a fourth as LLVM text. For 41 of
75 instructions the three say the same thing: "these operands, that runtime entry". Addresses come
from seven mechanisms, none a relocation. No writer has sections or symbols; six drivers concatenate
`page0 :: runtime :: code :: rodata`. The x86-64 back end holds the runtime three ways (a 93 KB blob,
8 KB of hand routines, the llc-built runtime behind a table). ARM64 has stubs that do not do the
operation (`"make_adt"` is `mov; ret`, `"clone_slot"` is `nop; ret`). Mach-O is 204 lines no build
reaches. ADR-0013 (one runtime for every target) is true for wasm32 only. ADR-0015 rule 1 (parts by
call graph) is not what runs: parts are chosen by a hash of the name.
- Answer: one selection table, one assembler with fixups, one object model (07).

### C12. The process: one fault, one clause, one comment
A fault is repaired where it shows. The repair adds a clause for the reported shape and a comment
that tells the story ("Up to 1.1.x …", "FINDINGS A139"). Seven guards in `rd read callee` each cite
their finding. The audit of 2026-12-10 (FINDINGS E1–E38) closed 38 "rule written twice" items one by
one; the 39th will come, because C1–C4 make writing a rule twice the cheap move.
With it: nine channels for an error in the reader alone, and defaults that hide a fault (`EInt 0`,
`TyInt`, `EUnit`, function id 0, address 4214136, `x86 flat entry _ = 0`, `KindUnknown`).
- Answer: the rules of 01 and the bug protocol there.

## 5. Distance from accepted decisions
| Decision | State in the sources |
|---|---|
| ADR-0009 the lowering reads types | Not done. Strings became constructors (`RLowerFact`); still keyed by name; still default to "unknown" |
| ADR-0029 types by unification | The unifier exists and is correct in its core; the checker does not use it to type. `restrict` (the one default) is called only by a test |
| ADR-0031 names read against templates | Rules 2–4 implemented in `rd …`; 15 of 32 inventory rows still have code; rule 1 (tiers) is written five times; not-found falls back to "as written" |
| ADR-0032 back-end rules | Rules 1–2 partly; rule 3 (no sentinel) moved one layer down and came back in LLVM (`off >= 2^40`, `ar + 100`); rule 6 (sizes) for whole instructions only |
| ADR-0013 one runtime | wasm32 yes; x86-64 Linux partly; Windows, macOS, ARM64 no |
| ADR-0015 parallel LLVM by call graph | Not what runs (hash of the name); the ADR text still says `llvm-split` |
| ADR-0033 one registry of built-ins | 12 tables in the file, about 190 literals outside |
| ADR-0045 folders by phase | Step 1 (moves) done; imports unchanged |
| FR-COMP-002 memory model | Behaviour by other means; the mechanism the text describes is absent (a conflict to rule on) |

## 6. What is good and stays
These are the parts the design keeps, most of them as they are.
- The layout pass: one stack of typed levels (`lexer.ridgun:19-168`). The spine idea: the parser
  decides no name and no operator. `mark level`: one table of operators.
- `expr kids` / `expr map kids` (`ast.ridgun:410-486`): the one-walk idea, used too little.
- `RNameMap`, the persistent level tree (`names.ridgun`). Errors as values in the tree (ADR-0042).
- The reader's core: the template as data, `rd fit`, `rd pick two`, `RNameRead` with tier hits.
- The graph of files (ADR-0036): files read once, own scope, imports as edges.
- `alternatives.ridgun`: a pure rule on a small type, shared with the formatter.
- `unify` with occurs check and union by rank; `hold` apart from `unify`.
- `cover.ridgun`: Maranget's two algorithms, readable as the paper.
- `thread call rows`, `runtime call rows`, `rtentries`: tables that are data.
- `wasm instr`: one line for each instruction over six operand helpers; it is almost the selection
  table. The wasm32 encoders and decoders that stop on an unknown shape.
- In `fuse`: the closed token set, the invariant "element i is read before element i is written", the
  trip-count rule, the run-time alias question with the code as written as the other branch.
- The cpu instruction table that "holds no algorithm"; `RLowerKind` (program and library, one path).
- The habit, already in many places, of an internal error instead of a default (`known fn id`,
  `form not lowered`, `back end fault`).

## 7. Defects seen in passing
Not repaired here: the source tree is in another session's hands. Each needs its own task.
1. `middle/opt/fuse/parse.ridgun:1010` calls `into target (…)`. No function `into target` is defined
   in `src/main/ridgun/lib` (commit de366e7 removed it). The line is on the path of `a_i = e` when `a`
   is not read before. The compiler accepts an unknown name in its own source because a name not
   found is kept "as written" (C2, C12). Not run here.
2. `infer/mod.ridgun:271`: `unify` accepts two different types when one embeds the other, both ways,
   and binds nothing. `Int ~ Num` and `Num ~ Real` both hold; the result depends on the order.
3. `infer/mod.ridgun:250`: two type lists of different length unify silently.
4. ARM64: the runtime stubs do not do the operation, and the refusal list (`arm64 missing op`) omits
   instructions whose stub is as empty. A program may build and run wrong. Read, not run.
5. `compiler.ridgun:1465, 2584`: a function that calls itself is "heavy", and "heavy" decides that an
   agent step runs on its own thread. A cost guess changes behaviour.
6. `llvm.ridgun:1508-1522`: a script and an object in `/tmp` under a name that can be guessed are
   trusted when present. On a shared machine another user can put them there.
7. `moves.ridgun:102`: an unknown function gets id 0.
8. FR-COMP-002 names `RCmmAlias` and `rg_cmm_drop_unless`; neither is in the sources or the runtime.
