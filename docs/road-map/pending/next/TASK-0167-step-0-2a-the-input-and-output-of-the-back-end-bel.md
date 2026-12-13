---
id: TASK-0167
title: Step 0.2a: the input and output of the back end belong to driver/
status: pending             # pending | going-on | blocked | completed
created: 2026-12-13
completed:
requirements: [FR-COMP-004, FR-COMP-026]
tests: []                   # TS-* to automate
security: []                # VUL-* to address
context_files: [docs/compiler/design/STONE.md, docs/compiler/design/02-architecture.md, docs/compiler/design/08-migration.md, docs/compiler/design/07-back.md, src/main/ridgun/lib/back/gen/llvm.ridgun, src/main/ridgun/lib/back/gen/cpuops.ridgun, src/main/ridgun/lib/back/gen/x86_64.ridgun, src/main/ridgun/lib/back/out/emit.ridgun, src/main/ridgun/ridgunc/main.ridgun]
scope: [src/main/ridgun/lib/back/, src/main/ridgun/lib/driver/, src/main/ridgun/ridgunc/main.ridgun]
after: []
owner:                      # the seat that holds it (agent-001 ...), signed by aix task start
claimed:
claimed_by:                 # tool user@host behind the seat at that moment (stays after the seat is released)
policy:                     # a cycle for this task only (hotfix, release, ...); empty = the project's (aix policy)
---
# TASK-0167 — Step 0.2a: the input and output of the back end belong to driver/

## Goal (one sentence)
The back end gives bytes and the commands of the outside tools as values; `driver/` writes the files, runs `llc` and `ld`, reads and writes the cache and removes the temporary files (02, "the driver owns everything that is not translation", point 5).
## Plan
- [ ] Inventory: each `shell exec`, `read file`, `write file`, `sys getenv`, `sys getpid` of `back/` (llvm, cpuops, x86_64, arm64, wasm, wasm32, emit, elf64, pe64), with the function that holds it
- [ ] One type for a command of an outside tool (program, arguments, the files it reads and writes), built in one place for `llc` and `ld`
- [ ] `driver/pipeline` and `driver/tools`: run the commands, write the outputs, keep the cache; `ridgunc/main.ridgun` calls them
- [ ] Each back-end function that did I/O gives its value; the calls move to the driver one file at a time, a commit each
- [ ] The I/O ratchet line lowered by the count removed
## Progress log (append-only, newest last)
- 2026-12-13: created from docs/compiler/design/08-migration.md (ADR-0047), at the owner's request; it starts after nothing: it may start now.
## Files changed (keep current)
-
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
