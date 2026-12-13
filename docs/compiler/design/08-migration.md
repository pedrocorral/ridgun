---
id: DESIGN-COMP-08
title: From the present sources to the design — the order of work
status: accepted
related: [ADR-0047, ADR-0045, DESIGN-COMP-01, DESIGN-COMP-02]
read_when: Before planning or starting a step of the rewrite; to know what may live beside what, and when the old code of a stage is deleted.
---
# 08 — Migration

## Principles
1. **The compiler ships at every step.** Each step ends with the fixed point (the compiler built by
   itself builds itself to the same bytes), the gate green, and the binaries installed.
2. **One pipeline.** At any time the build goes through one line of stages. Where a new stage hands
   to an old one there is an **adapter**: one function from the new type to the old type, in
   `driver/adapters`, with the step that deletes it written here.
3. **A candidate is not a path.** A new stage under work may be reached only by `ridgunc dump` and by
   the comparison run. It is never a user option, never a fallback, never chosen by an environment
   variable. The change that makes it the pipeline deletes what it replaces, in the same change.
4. **New code obeys 01 from its first line.** Old code is not polished: it is replaced. The only
   edits to old code are deletions, moves, and repairs of real faults.
5. **Nothing is translated line by line.** A new stage is written from its section of 04–07 and from
   the requirements. The old code is read for the cases it knows, which become golden tests.

## The comparison run (used at the end of every step)
For the sources of the test suites and the compiler itself:
- **Dumps.** Where an adapter gives the old form, the old stage and the new stage plus adapter must
  print the same thing (places apart). A difference is a fault in one of them; it is classified
  (01 §8) and written down before it is repaired.
- **Behaviour.** Every test program gives the same output and exit code built by the installed
  compiler and by the candidate.
- **Fixed point**, then the gate, once.
Every run has a time limit and a memory limit and keeps its whole log.
A program that the new stage refuses and the old one took is not repaired by loosening the stage. It
is written down with the rule that refuses it: either the program is wrong and is corrected, or the
requirement has a gap and is completed.

## The steps
Each row: what is written, what is deleted, the adapter, how the step is known to be closed.

### Step 0 — Stop the growth (no change of behaviour)
| | |
|---|---|
| Decide | ADR-0047 is accepted (2026-12-13). The open points below answered, at least 1 and 2 |
| Add | `common/id`, `span`, `diag`, `graph` (components). The ratchets of 01 §9 in the gate |
| Move | The composition of the pipeline, the cache, the tool commands, every `echo` / `sys exit` / `shell exec` out of `modules`, `cpuops`, `compiler`, `emit`, `llvm`, `typecheck`, `resolve`, `moves` into `driver/`. The instruction type out of `elf64.ridgun`. The parser's functions out of `modules`. This is step 2 of ADR-0045 |
| Delete | What nothing reaches: `RInstr`, `RCompiledFn`, `RCompiledProg`, `RDimBind`; the dead functions named in 00b; the cost tiers; the standalone wasm writer; `emit llvm ir` (its test calls the real path) |
| Repair | The defects of 00 §7, each as its own task, each classified first |
| Closed when | No import cycle between folders; the I/O ratchet is 0 outside `driver/`; every stage is a function the driver calls |

### Step 1 — Read (04 stages 1–2)
| | |
|---|---|
| Write | `token`, `lexer`, `layout` (every block), `surface` (S), `parser`, `print`; `ridgunc dump --stage 2`; `ridgunc lint` over S (01 §9) |
| First users | `stable format`, `ridgunc struct`, `--strict`: moved onto S in this step. Their own scanners and grammars are deleted |
| Adapter | none yet: the build still reads with the old parser until step 2 ends. This is the one place where two readers of the language exist, and it is no worse than today (the formatter has its own now) |
| Closed when | `print (parse f)` gives back every source of the suites and of the compiler; the formatter gives the same files as before on them, or each difference is a decided one |

### Step 2 — Meaning (04 stages 3–4)
| | |
|---|---|
| Write | `files`, `symbols`, `scope`, `declare`, `template`, `reader`, `core` (N); verifier and dump of N |
| Adapter A2 | `N → RProgram`: writes the old tree, with names spelled as the old checker and lowering expect. The one function that still knows those spellings |
| Delete | `parser.ridgun` (old), `resolve.ridgun`, the loading and the prelude string of `modules.ridgun`, `expand cpu ops`, the lambda lifter (`desugar.ridgun`, which left the parser on 2026-12-13, with its forwarders `finish lift lambda fn`, `finish lift lambda`, `finish lift alternatives fn`, `finish lift alternative`, `lift alternative step`, `lift fndef step`, `collapse poly param step`), `shadow builtins`, the lists of the keyword words (the lexer's `classify word` and `is keyword everywhere`, builtins `is grammar word`, the list of the formatter: one table of words, the lexer giving `Word` and the grammar asking for it where it may stand, 15-compose-front; FINDINGS E41), the adapter "The words of a name" of `common/names.ridgun` (`last dot idx` and the functions after it in that section: names as text `module.base`, which symbols replace) |
| Closed when | The comparison run is clean; the examples of ADR-0031 and FR-COMP-014 are golden tests of stage 4; the "reserved names" ratchet counts only the adapter |

### Step 3 — Types (05)
| | |
|---|---|
| Write | `type`, `unify`, `infer`, `typed` (T), `matrix`, `cover`, `marks`, `safety`; verifier and dump of T |
| Adapter A3 | `T → RProgram + [RFactOf]`: locals get unique spellings from their numbers, so the facts by name the old lowering asks for are exact; `Each` is written as the old fused node by one function |
| Delete | `typecheck.ridgun`, `infer/`, `analyzer.ridgun`, `fuse/check.ridgun`, the recognition half of `fuse/parse.ridgun`, A2 |
| Closed when | The comparison run is clean; the inventories of ADR-0029 and ADR-0009 (checker side) have no row whose function is still in the sources (by `grep`) |
| Expect | Programs that built only because of first-branch typing or because a signature's variables were unknowns in their own body. Each goes to the owner |

### Step 4 — Middle and layout (06, 07 stage 9)
| | |
|---|---|
| Write | `mir` (M), `lower`, `match`, `closure`, `own`, `inline`, `simplify`, `specialise`, `loops`, `reach` (the passes and their rules: 16); `lir` (L), `layout`, `repr`; verifiers and dumps of M and L |
| Runtime | New entries: closures and `apply`; the count operations as `own` uses them; how each built-in takes its parameters, in its row (16, R3). The agent protocol and the tensor helpers as files of the runtime library. The three entries of parallel work (`offer`, `finish`, `nothing on offer`) and `pieces` over them in the runtime library, in place of the choice by length of today (16, R15). The values file generated from `repr` |
| Adapter A4 | `L → RNativeProg`: each `CallRt` becomes the old instruction of that entry, structured control becomes labels. The old encoders keep working unchanged |
| Delete | `compiler.ridgun`, `moves.ridgun`, `fuse/lower.ridgun` and the rest of `fuse/parse.ridgun`, the lowering half of `cpuops.ridgun`, A3 |
| Closed when | The comparison run is clean; the verifier of M (each owned value freed once on each path) passes on every function of the suites and of the compiler; the traces of FR-COMP-002 AC2 pass |
| Note | This is the one step that cannot be cut smaller: owned and borrowed parameters and the form of a function value change how every function calls every other. It is prepared as a candidate (principle 3) for as long as it needs, and switched in one change |

### Step 5 — Back (07 stages 10–11)
| | |
|---|---|
| Write | `asm`, `object`, `link`, the writers; `select` and the `TargetCode` of x86-64 and wasm; `llvm` as data with one printer; `entries` generated from the runtime; the chunks and cache of ADR-0015 in `driver/` |
| May start early | `asm`, `object`, `link` and the writers can be put under the *old* encoders any time after step 0: they need no new tree |
| Delete | The old runtime blob and hand routines, the runtime switch, `x86_64.ridgun`'s and `wasm.ridgun`'s instruction switches, `llvm.ridgun`'s templates and its copy of the loop compiler, the text half of `cpuops.ridgun`, `elf64.ridgun`'s other jobs, A4; and the targets the owner takes out of the table (open point 3) |
| Closed when | The comparison run is clean on every target left in the table; no number of `repr` and no runtime symbol appears as a literal outside their files (by `grep`) |

### Step 6 — Close
Delete `common/ast.ridgun`'s old types and `driver/adapters`. Bring `docs/compiler/*.md` (one file for
each source file) to the new files. Set the state of the FINDINGS that the types made impossible.
Mark as done, each by `grep` of its inventory, the decisions that this design completes (ADR-0009,
0029, 0032, 0033, 0045). Every ratchet is at its goal, and becomes a fixed check.

## Order and what can run side by side
```
0 ──▶ 1 ──▶ 2 ──▶ 3 ──▶ 4 ──▶ 5 ──▶ 6
 └──────────────▶ 5a (assembler, object, writers under the old encoders)
```
Step 1 and step 5a touch no file that steps 2–4 touch. Inside a step, the files of one folder are
one writer's work at a time. No step starts while another session holds the files it deletes.

## What a task for an agent looks like
One file of one stage, with: the section of 04–07 that states its algorithm; the type files of 03 it
reads and gives; the rules of 01; the golden tests to pass. Not "make test X pass". An agent that
finds the design does not cover a case stops and writes the case down; it does not add a clause.

## The open points, decided
Decided on 2026-12-13 by the laws of the stone. The reason of each is where the point stood.
| # | Point | Decision | Done in |
|---|---|---|---|
| 1 | The column rule is stated for options only (FR-COMP-041) | One rule for options, declarations, clauses and the lines of a block: FR-COMP-048 (04, 15) | step 1 |
| 2 | FR-COMP-002 names `RCmmAlias` and `rg_cmm_drop_unless`, which are in no source | The requirement is rewritten as behaviour; they are not built. The traces of its AC2 are the test (06) | step 4 |
| 3 | ARM64, Windows and macOS have no runtime built the one way | Each is completed the one way, in that order; the old path of a target goes when the target passes on the new one; none builds that may run wrong (07) | step 5 |
| 4 | ADR-0015 rule 1 is not what runs | The rule of the ADR is implemented with `components`; the hash of the name goes (07) | step 5 |
| 5 | A variable of a signature is fixed in its own body | It is fixed: ADR-0029 point 1. The comparison run lists the sources that break; they are corrected (11) | step 3 |
| 6 | The defects of 00 §7 | A defect that gives a wrong program today is repaired in the present code as the general rule, by the session that holds the file. Every other defect goes with its stage | step 0 and on |
| 7 | The catalog of optimizations and FR-COMP-011 were not in the design | Each is a general rule with one home (16). FR-COMP-011 is the floor in time and memory; FR-COMP-047 is the rule without limits (ADR-0048). Time and peak memory are part of the comparison run | steps 4 and 5 |

## What this plan does not promise
It gives no dates. The steps are ordered by what depends on what, not by size. The sizes are not
known until step 1 shows how much shorter a stage is when its data is right; that number, measured,
is the first honest estimate for the rest.
