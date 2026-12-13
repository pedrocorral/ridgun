---
id: TASK-0169
title: Step 0.2b: a stage gives its errors as Diag; only driver/ prints and exits
status: going-on
created: 2026-12-13
completed:
requirements: [FR-COMP-041]
tests: []                   # TS-* to automate
security: []                # VUL-* to address
context_files: [docs/compiler/design/STONE.md, docs/compiler/design/02-architecture.md, docs/compiler/design/08-migration.md, src/main/ridgun/lib/common/diag.ridgun, src/main/ridgun/lib/front/meaning/resolve.ridgun, src/main/ridgun/lib/front/meaning/modules.ridgun, src/main/ridgun/lib/middle/lower/compiler.ridgun, src/main/ridgun/ridgunc/main.ridgun]
scope: [src/main/ridgun/lib/front/, src/main/ridgun/lib/middle/, src/main/ridgun/lib/back/, src/main/ridgun/lib/driver/, src/main/ridgun/ridgunc/main.ridgun]
after: [TASK-0168, TASK-0167]
owner: agent-001
claimed: 2026-12-13T16:52:59Z
claimed_by: claude claude@solarfall
policy:                     # a cycle for this task only (hotfix, release, ...); empty = the project's (aix policy)
---
# TASK-0169 — Step 0.2b: a stage gives its errors as Diag; only driver/ prints and exits

## Goal (one sentence)
No stage prints or exits: each gives its result and a list of `Diag`; `driver/report` sorts them by file and place, prints them once and decides the exit code (02, the driver, points 2 and 3).
## Plan
- [x] Inventory: each call of an I/O built-in left outside `driver/` (`sh tests/runtime/run-ratchets.sh` counts 52 after TASK-0167): `front/`, `middle/`, `common/timing`, `tools/structure`, and the refusals inside `back/` that TASK-0167 left because they need `Diag` or `ice` (`arm64 too far`, `arm64 too many slots`, `arm64 checked`, `unsigned target error`, `wasm bad runtime`, `wasm rt call`, `x86 flat placed`, `back end fault`, `lookup label offset`, `patch ud2 fail`)
- [x] ~~The errors the stages give today (`RTypeError`, `RError`) are written as `Diag` by one function each, at the edge~~: moved to TASK-0172 and TASK-0173 (see Decisions)
- [x] `--timings` and the dumps go to the driver: a stage does not read the clock
- [x] ~~`common/diag` needs a span for every error~~: moved to TASK-0172 and TASK-0173
- [x] ~~`kind word` and `format fault` of `typecheck` go~~: moved to TASK-0173
- [x] One file at a time, a commit each (1.1.68.27 to 1.1.68.31)
- [x] The I/O ratchet reaches 0 outside `driver/` and `ridgunc/main.ridgun`
## Progress log (append-only, newest last)
- 2026-12-13: created from docs/compiler/design/08-migration.md (ADR-0047), at the owner's request; it starts after TASK-0168, TASK-0167.
- 2026-12-13: 1.1.68.27, the first part: the clock and the dumps to the driver (`common/timing` is
  `driver/timing`; `tools/structure` gives its lines, `ridgunc/main` prints them); `resolve` picks among
  one hit or more (`rd pick`, `rd best ref` take the first and the rest: no internal stop is left);
  the lowering stops nowhere. Its tables give -1 for a name they do not hold; a fault it sees where it
  holds its state is recorded there (`nc fault`); the verifier of the native program (`native program
  faults`, 02: a verifier for each stage) refuses an operand of -1; the driver says both as internal
  errors with status 70 (`internal errors said`). Why not a check at each search: about a hundred
  searches have no state to record a fault in, and the program they build is the one place that holds
  every answer. Why not `Diag` yet: the native program has no spans; the faults are text until the
  stages carry spans (steps 2 and 3), and one function of the driver says them. The I/O ratchet: 41 → 29.
- 2026-12-13: 1.1.68.28: the back ends stop nowhere on a fault of the compiler. The verifier runs once,
  on the program a back end gets (after `on target`): a label a jump names is a label of its function,
  defined once; a function a call names is a function of the program, numbered once; the four the
  compiler adds are there; no `sys os`, `sys arch` or call of the runtime is left. `lookup label
  offset` gives -1 on a miss; `back end fault`, `target not resolved`, `runtime call not made` are
  gone; the clauses of those instructions write nothing. The refusal of a target that needs page
  hashes is the driver's for a shared library too (`emit so elf for target`, `so for target`,
  `unsigned target bytes` gone). FR-COMP-047 p11: a first form called a closure for each instruction
  (+2 s); with a direct call and a Bool the verifier takes 230 ms; `on target` itself took 1.1 s with
  two `map` and a copy of every instruction, and takes 82 ms walked directly with no copy where
  nothing changes (FINDINGS E63). The I/O ratchet: 29 → 23.
- 2026-12-13: 1.1.68.29: no stage ends the process. Two kinds of refusal were left in the back ends,
  and each goes where its fact lives. What a program asks of a target that its back end cannot give
  (page hashes; on ARM64 an operation the runtime does not have, more than 512 values, a branch that
  does not reach) is one pure function, `target refusals` (back/out/emit, with `arm64 refusals`); the
  driver says each and stops with status 1 before any writer runs (`build allowed`, `refusals said`).
  What the compiler's own tables hold (the wasm runtime exports and globals, the x86-64 jump table
  against `x86 flat base`, the Windows syscall sites) is the same for every program: proved once by
  TS-COMP-052, and the writers are total on it. Why not a check in each writer, as before: a writer
  cannot say a diagnostic (01 S2), and a fact of the compiler checked at each build costs every build
  and is found only by the build that has it. Why one walk for the ARM64 layout: a search of the
  function table for each function is quadratic (TS-COMP-053: 400 000 functions in 2 867 ms, 200 000
  in 1 422 ms). The I/O ratchet: 23 → 9; what is left is the reading of files in `modules`.
- 2026-12-13: 1.1.68.30: the loader of the program reads only through the world the driver gives it
  (04 stage 3: `RgWorld` in front/meaning/modules: a reader of files, a lister of folders, the working
  and home folders, whether there is a `build.ridgun` and its dependencies). The driver makes it from
  the disk (`disk world`, `load from disk`); the state of the load carries it (`load world`), so the
  functions of the load keep their parameters, and the functions of the search take it first. Why a
  record of functions and not the files read before the load: which files are read depends on what
  the imports find, so the reading is asked, not given in advance. Why the entries of `dependencies`
  in the world: they were found once a build (`idem ::`), and a field keeps that once a load without
  a hidden global. `own file first` compares the path the program was loaded at instead of the keys,
  which asked the process for its folder. The I/O ratchet: 9 → 0 outside `driver/`, the closing rule
  of 08 step 0 for I/O; the loader is now tested on texts in memory (TS-COMP-054).
- 2026-12-13: 1.1.68.31: FINDINGS E64, an implementation error of 1.1.68.27 found by the group
  `cases-as-dependency`, which the pieces before did not run: 29 cases whose functions come from a
  library stopped with an internal error of the verifier. The lowering read a rank or a dimension with
  `NAdtField` and the code of the runtime (-1, -10 - k), a twin of `NWord1Len` and `NTensorDim`; the
  verifier reads the operand of `NAdtField` as a field index. Repaired by the rule, not by the case:
  the three functions that took a code take the read itself, and `NAdtField` holds only field
  indices. Not chosen: a verifier that accepts the codes, which would keep the twin and copy the
  codes of the runtime into a second place. On the way, the x86-64 encoder read the length of word 1
  inline, the whole vector where a tail of a List counts from its start; it subtracts the start of a
  List inline, as the runtime does. Not chosen: a call of `adt_field`, as ARM64 and wasm make, which
  made the self-build 0.6 s slower (FR-COMP-047 p11).

## Files changed (keep current)
- 1.1.68.27: `driver/timing` (moved from `common/`), `driver/pipeline`, `driver/cli`, `driver/jobs`,
  `ridgunc/main`, `tools/structure`, `front/meaning/resolve`, `middle/lower/{compiler,native,moves,cpuops}`;
  tests: `test native verifier` + `run-native.sh` (TS-COMP-051, in the gate loop), `run-internal-errors.sh`
  (through the verifier and the driver), `run-ratchets.sh` (29), `test cross platform targets` (two
  imports; FINDINGS E62); docs/compiler: compiler, native, driver, parser, structure, timing,
  ridgunc-main, INDEX, FINDINGS E62.
- 1.1.68.28: `middle/lower/native` (verifier), `middle/lower/cpuops` (`on target`), `driver/pipeline`,
  `back/out/emit`, `back/gen/{asm,x86_64,arm64,wasm,llvm}`, comments in `middle/lower/{compiler,moves}`;
  tests: `test native verifier` (19 checks), `run-internal-errors.sh`, `run-ratchets.sh` (23);
  docs/compiler: native, driver, compiler, asm, FINDINGS E63; TS-COMP-051.
- 1.1.68.29: `back/out/{emit,pe64}`, `back/gen/{arm64,wasm,wasm32,x86_64,asm}`, `driver/pipeline`, a
  comment in `src/main/runtime/build-linux-x86_64.sh`; tests: `test back tables` + `run-back-tables.sh`
  (TS-COMP-052), `test target refusals` + `run-target-refusals.sh` (TS-COMP-053), both in the gate loop;
  `run-ratchets.sh` (9); docs/compiler: arm64, pe64, wasm, wasm32, x86_64, rtentries, compiler, driver;
  TS-COMP-052, TS-COMP-053 and their INDEX rows.
- 1.1.68.30: `front/meaning/modules` (`RgWorld`, the search and the load), `driver/pipeline` (`disk
  world`, `home folder`, `load from disk`), `ridgunc/main`; tests: `test loader world` +
  `run-loader-world.sh` (TS-COMP-054, in the gate loop), `run-ratchets.sh` (0); docs/compiler: parser,
  driver; TS-COMP-054 and its INDEX row.
- 1.1.68.31: `middle/lower/compiler` (`lower dim bounds`, `lower tensor dim bind`, `lower tensor dim
  cond`), `back/gen/x86_64` (`NWord1Len`); tests: `test native verifier` (e20), `test back
  tables` (e8); docs/compiler: compiler, x86_64, FINDINGS E64.

## Verification performed (command → result, newest last)
- 1.1.68.27: the installed 1.1.68.26 builds the source, which builds itself to the same bytes (fixed
  point). Groups with the new compiler: native (unit checks on x86_64-linux and x86_64-elf; 400 000
  functions 806 ms, 200 000 415 ms; peaks 688 084 and 346 064 KB), internal-errors, driver, ratchets
  (I/O 29), imports: all ok.
- Self-build (FR-COMP-047 p11, p13), three pairs interleaved: installed 27.9, 28.3, 28.4 s, peaks
  1 791 212, 1 783 208, 1 781 608 KB; 1.1.68.27 28.3, 28.4, 28.6 s, peaks 1 791 172, 1 792 376,
  1 800 412 KB. The means differ by 0.24 s and 9 MB, inside the spread of each compiler on this machine.
- 1.1.68.28: fixed point; groups native (`on target` and the verifier: 400 000 functions 2 670 ms,
  200 000 1 283 ms; peaks 1 110 536 and 526 220 KB), internal-errors, driver, imports, ratchets (I/O 23), cli (sys os and sys arch on
  x86_64-linux, x86_64-elf and wasm32; x86_64-windows; arm64-windows refused), the shared-library
  checks (IDEM_OK ARCH_OK PLAIN_OK): all ok. x86_64-macos and arm64-macos, executable and shared
  library, refused with status 1 and the text of before.
- Self-build (FR-COMP-047 p11, p13), three pairs interleaved: installed 1.1.68.27 27.8, 27.9, 27.7 s,
  peaks 1 784 468, 1 789 500, 1 788 584 KB; 1.1.68.28 27.0, 26.9, 26.8 s, peaks 1 784 600, 1 784 056,
  1 785 512 KB: 0.9 s faster, the same memory.
- 1.1.68.29: fixed point; groups back-tables (57 entries exported; unit checks), target-refusals (unit
  checks; 400 000 functions 2 867 ms, 200 000 1 422 ms; peaks 533 932 and 267 696 KB), native,
  internal-errors, driver, imports, ratchets (I/O 9), cli (ARM64 slots, echo on arm64-linux and
  arm64-windows, page hashes of x86_64-macos and arm64-macos, executable and library: status 1, the
  same texts, no file), the shared-library checks (IDEM_OK ARCH_OK PLAIN_OK): all ok.
- Self-build, three pairs interleaved: installed 1.1.68.28 26.6, 26.7, 27.0 s, peaks 1 783 104,
  1 787 356, 1 790 468 KB; 1.1.68.29 27.0, 26.9, 26.9 s, peaks 1 785 808, 1 786 368, 1 785 828 KB: the
  means differ by 0.13 s and no memory, inside the spread of each compiler.
- 2026-12-13, the gate once at the end of the step (`sh tests/gate.sh`, at 436933d, 1.1.68.31):
  fixed point OK, ratchets 0 over their line (I/O 0), imports, driver, native, back-tables,
  target-refusals, loader-world and every other group hold. GATE-FAIL only on faults open before the
  task: the `stable` build (with it `build tool` and `prompt of stable`), E47 (one case that must not
  build), E50 (one case as a dependency); and `dependents`, which needs a folder beside the checkout
  that the work tree it ran in does not have.

## Exact next actions
1. None: closed. Step 1 of 08 goes on in TASK-0171 (split in TASK-0178 to TASK-0185).

## Decisions / open questions
- The design (docs/compiler/design) is the owner's: it is read and followed, never edited. Where it seems wrong, the case goes to FINDINGS.
- 2026-12-13: the errors as `Diag` move to the steps that write their stages again: `RError` (the
  meaning) to TASK-0172, `RTypeError` (the types) to TASK-0173. Why: 08 step 0 closes on the I/O
  ratchet, the import cycles and the stages the driver calls, all three met; it does not ask for
  `Diag`. A `Diag` needs a `Span` (a file by number, a range of bytes); the errors of today carry
  their place as text (`file:line:col`), so a `Diag` made at the edge would find the place again by
  reading that text, which `common/span` forbids (02, "a place is never found again by searching
  text"), and would be a second path that step 2 deletes (law 7). The new trees N and T carry the
  span of every node: there each error is a `Diag` at its cause, with no adapter. Not chosen: the
  adapter at the edge (both reasons above); spans added to the old trees now (the trees steps 2 and
  3 replace, written twice).
## Definition of done checklist
- [x] Closed when: The I/O ratchet is 0 outside `driver/`; every stage is a function the driver calls (08 step 0, closed when).
- [x] Every new or moved function has its test at its stage (values in, values out)
- [x] The compiler built by itself builds itself to the same bytes (fixed point)
- [x] The gate is green, apart from the faults open before the task (FINDINGS), each named
- [x] No ratchet of 01 §9 went up; the lines of the ratchets lowered where a count fell
- [x] Installed (bin/ridgunc), committed (+0.0.0.1), docs/compiler/*.md say what is true
- [x] Nothing of docs/compiler/design edited
