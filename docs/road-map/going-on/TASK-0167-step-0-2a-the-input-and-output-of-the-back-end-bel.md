---
id: TASK-0167
title: Step 0.2a: the input and output of the back end belong to driver/
status: going-on
created: 2026-12-13
completed:
requirements: [FR-COMP-004, FR-COMP-026]
tests: [TS-COMP-004]
security: []                # VUL-* to address
context_files: [docs/compiler/design/STONE.md, docs/compiler/design/02-architecture.md, docs/compiler/design/08-migration.md, docs/compiler/design/07-back.md, src/main/ridgun/lib/back/gen/llvm.ridgun, src/main/ridgun/lib/back/gen/cpuops.ridgun, src/main/ridgun/lib/back/gen/x86_64.ridgun, src/main/ridgun/lib/back/out/emit.ridgun, src/main/ridgun/ridgunc/main.ridgun]
scope: [src/main/ridgun/lib/back/, src/main/ridgun/lib/driver/, src/main/ridgun/ridgunc/main.ridgun]
after: []
owner: agent-001
claimed: 2026-12-13T13:50:14Z
claimed_by: claude claude@solarfall
policy:                     # a cycle for this task only (hotfix, release, ...); empty = the project's (aix policy)
---
# TASK-0167 — Step 0.2a: the input and output of the back end belong to driver/

## Goal (one sentence)
The back end gives bytes and the commands of the outside tools as values; `driver/` writes the files, runs `llc` and `ld`, reads and writes the cache and removes the temporary files (02, "the driver owns everything that is not translation", point 5).
## Plan
- [x] Inventory: 137 calls of I/O built-ins in 75 functions outside `driver/` (the ratchet's pattern saw 96: it missed `write bytes`, `rename path`, `sys chmod`, `sys open`, `sys getenv` and the rest of the system rows)
- [x] `driver/pipeline`, `driver/cache`, `driver/jobs`, `driver/cli` (the files of 02); `ridgunc/main.ridgun` calls `pipeline`
- [x] The LLVM back end gives its IR as a value (`RLlvmIr`); the x86-64 encoder takes the runtime as a parameter; the environment is read once (`build options`)
- [x] The I/O ratchet counts every system built-in, calls only, and its line is 52 (from 142 measured the same way)
- [ ] The tool records run without a shell: moved to step 5 (TASK-0176), where the build script is replaced; a record for a shell script would be a record of a text (decided 2026-12-13, docs/compiler/driver.md)
## Progress log (append-only, newest last)
- 2026-12-13: created from docs/compiler/design/08-migration.md (ADR-0047), at the owner's request; it starts after nothing: it may start now.
- 2026-12-13: done in 1.1.68.23. The composition of the build, the cache, the tool runs and the writing of files moved to `driver/`; the refusals inside the back end stay for TASK-0169 (they need `Diag`). E57 recorded (module names grow as a square).
- 2026-12-13: the gate of 1.1.68.23 (`S/gate23`) failed only on faults open before the task: the stable build (the `hashmap` dependency in .stable/deps, with the build tool and the prompt of stable that need it), E50 (cases as a dependency) and the case of E47 (a build-error case that fails until E47 is fixed). `aix task done` refuses while they stand; the owner chose to keep the task open until they are fixed, then close it without --force.
## Files changed (keep current)
- src/main/ridgun/lib/driver/{pipeline,cache,jobs,cli}.ridgun (new)
- src/main/ridgun/lib/back/gen/{llvm,cpuops,x86_64}.ridgun, back/out/{emit,elf64}.ridgun, middle/lower/compiler.ridgun, ridgunc/main.ridgun
- src/test/ridgun/test driver.ridgun (new), test llvm codegen, test wasm backend, test cross platform targets
- tests/runtime/run-driver.sh (new), run-ratchets.sh, tests/gate.sh
- docs/compiler/driver.md (new), llvm.md, compiler.md, elf64.md, x86_64.md, ridgunc-main.md, INDEX.md, FINDINGS.md (E57); docs/tests/functional/compiler/TS-COMP-004 (new)
## Verification performed (command → result, newest last)
-
## Exact next actions
1. Read the context files; then the first item of the plan.
## Decisions / open questions
- The design (docs/compiler/design) is the owner's: it is read and followed, never edited. Where it seems wrong, the case goes to FINDINGS.
## Definition of done checklist
- [ ] Closed when: No `shell exec`, `read file`, `write file`, `sys getenv` or `sys getpid` in `back/`; the I/O ratchet is lower by that count.
- [ ] Every new or moved function has its test at its stage (values in, values out)
- [ ] The compiler built by itself builds itself to the same bytes (fixed point)
- [ ] The gate is green, apart from the faults open before the task (FINDINGS), each named
- [ ] No ratchet of 01 §9 went up; the lines of the ratchets lowered where a count fell
- [ ] Installed (bin/ridgunc), committed (+0.0.0.1), docs/compiler/*.md say what is true
- [ ] Nothing of docs/compiler/design edited
