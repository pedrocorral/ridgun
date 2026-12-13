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
- [ ] Inventory: each call of an I/O built-in left outside `driver/` (`sh tests/runtime/run-ratchets.sh` counts 52 after TASK-0167): `front/`, `middle/`, `common/timing`, `tools/structure`, and the refusals inside `back/` that TASK-0167 left because they need `Diag` or `ice` (`arm64 too far`, `arm64 too many slots`, `arm64 checked`, `unsigned target error`, `wasm bad runtime`, `wasm rt call`, `x86 flat placed`, `back end fault`, `lookup label offset`, `patch ud2 fail`)
- [ ] The errors the stages give today (`RTypeError`, `RError`) are written as `Diag` by one function each, at the edge, until the stages give `Diag` themselves (steps 2 and 3)
- [ ] `--timings` and the dumps go to the driver: a stage does not read the clock
- [ ] `common/diag` needs a span for every error (its printer has no place-less form, 02): each error of today that has no place (`Fault k "" t`, `type error: …`) gets the span of what it is about (a whole file is the span of its bytes); the cases whose text changes say so
- [ ] `kind word` and `format fault` of `typecheck` go when the errors print through `diag lines`: one list of words for the kinds (`docs/compiler/diag.md`)
- [ ] One file at a time, a commit each; the cases of errors say whether a message moved or changed
- [ ] The I/O ratchet reaches 0 outside `driver/` and `ridgunc/main.ridgun`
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
  stages carry spans (steps 2 and 3), and one function of the driver says them. The I/O ratchet: 41 → 29.- 2026-12-13: 1.1.68.28: the back ends stop nowhere on a fault of the compiler. The verifier runs once,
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

## Files changed (keep current)
- 1.1.68.27: `driver/timing` (moved from `common/`), `driver/pipeline`, `driver/cli`, `driver/jobs`,
  `ridgunc/main`, `tools/structure`, `front/meaning/resolve`, `middle/lower/{compiler,native,moves,cpuops}`;
  tests: `test native verifier` + `run-native.sh` (TS-COMP-051, in the gate loop), `run-internal-errors.sh`
  (through the verifier and the driver), `run-ratchets.sh` (29), `test cross platform targets` (two
  imports; FINDINGS E62); docs/compiler: compiler, native, driver, parser, structure, timing,
  ridgunc-main, INDEX, FINDINGS E62.- 1.1.68.28: `middle/lower/native` (verifier), `middle/lower/cpuops` (`on target`), `driver/pipeline`,
  `back/out/emit`, `back/gen/{asm,x86_64,arm64,wasm,llvm}`, comments in `middle/lower/{compiler,moves}`;
  tests: `test native verifier` (19 checks), `run-internal-errors.sh`, `run-ratchets.sh` (23);
  docs/compiler: native, driver, compiler, asm, FINDINGS E63; TS-COMP-051.

## Verification performed (command → result, newest last)
- 1.1.68.27: the installed 1.1.68.26 builds the source, which builds itself to the same bytes (fixed
  point). Groups with the new compiler: native (unit checks on x86_64-linux and x86_64-elf; 400 000
  functions 806 ms, 200 000 415 ms; peaks 688 084 and 346 064 KB), internal-errors, driver, ratchets
  (I/O 29), imports: all ok.
- Self-build (FR-COMP-047 p11, p13), three pairs interleaved: installed 27.9, 28.3, 28.4 s, peaks
  1 791 212, 1 783 208, 1 781 608 KB; 1.1.68.27 28.3, 28.4, 28.6 s, peaks 1 791 172, 1 792 376,
  1 800 412 KB. The means differ by 0.24 s and 9 MB, inside the spread of each compiler on this machine.- 1.1.68.28: fixed point; groups native (`on target` and the verifier: 400 000 functions 2 670 ms,
  200 000 1 283 ms; peaks 1 110 536 and 526 220 KB), internal-errors, driver, imports, ratchets (I/O 23), cli (sys os and sys arch on
  x86_64-linux, x86_64-elf and wasm32; x86_64-windows; arm64-windows refused), the shared-library
  checks (IDEM_OK ARCH_OK PLAIN_OK): all ok. x86_64-macos and arm64-macos, executable and shared
  library, refused with status 1 and the text of before.
- Self-build (FR-COMP-047 p11, p13), three pairs interleaved: installed 1.1.68.27 27.8, 27.9, 27.7 s,
  peaks 1 784 468, 1 789 500, 1 788 584 KB; 1.1.68.28 27.0, 26.9, 26.8 s, peaks 1 784 600, 1 784 056,
  1 785 512 KB: 0.9 s faster, the same memory.

## Exact next actions
1. The refusals left in the back ends: what a target cannot do (`arm64 checked`, `arm64 too far`,
   `arm64 too many slots`) found before the writer runs; the fixed tables of the runtimes (`wasm rt
   call`, `wasm bad runtime`, `x86 flat placed`, `patch ud2 fail`) proved by the tests of the back
   ends. Then the reads of `modules` to the driver.
## Decisions / open questions
- The design (docs/compiler/design) is the owner's: it is read and followed, never edited. Where it seems wrong, the case goes to FINDINGS.
## Definition of done checklist
- [ ] Closed when: The I/O ratchet is 0 outside `driver/`; every stage is a function the driver calls (08 step 0, closed when).
- [ ] Every new or moved function has its test at its stage (values in, values out)
- [ ] The compiler built by itself builds itself to the same bytes (fixed point)
- [ ] The gate is green, apart from the faults open before the task (FINDINGS), each named
- [ ] No ratchet of 01 §9 went up; the lines of the ratchets lowered where a count fell
- [ ] Installed (bin/ridgunc), committed (+0.0.0.1), docs/compiler/*.md say what is true
- [ ] Nothing of docs/compiler/design edited
