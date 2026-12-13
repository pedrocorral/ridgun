---
id: TASK-0170
title: Step 0.3: no import cycle between folders; the instruction type out of elf64, the parser out of modules
status: going-on
created: 2026-12-13
completed:
requirements: [FR-COMP-047]
tests: [TS-COMP-050]       # TS-* to automate
security: []                # VUL-* to address
context_files: [docs/compiler/design/STONE.md, docs/compiler/design/02-architecture.md, docs/compiler/design/08-migration.md, src/main/ridgun/lib/back/out/elf64.ridgun, src/main/ridgun/lib/front/meaning/modules.ridgun, src/main/ridgun/lib/front/read/parser.ridgun]
scope: [src/main/ridgun/lib/]
after: []
owner: agent-001
claimed: 2026-12-13T16:04:53Z
claimed_by: claude claude@solarfall
policy:                     # a cycle for this task only (hotfix, release, ...); empty = the project's (aix policy)
---
# TASK-0170 — Step 0.3: no import cycle between folders; the instruction type out of elf64, the parser out of modules

## Goal (one sentence)
The folders import as the line of 02 says (common, then each folder only those to its left): the native instruction type leaves `elf64.ridgun` for the stage that writes it, and the functions of the parser leave `modules.ridgun` (ADR-0045 step 2).
## Plan
- [x] The graph of imports between folders, printed, with each import that goes right or closes a cycle
- [x] The native instruction type and its helpers to their own file, imported by the stages that write and read it
- [x] The parser's functions out of `modules.ridgun`
- [x] A check of the import line in the gate (the S1 rule of 01 §9 until `ridgunc lint` exists)
## Progress log (append-only, newest last)
- 2026-12-13: created from docs/compiler/design/08-migration.md (ADR-0047), at the owner's request; it starts after nothing: it may start now.
- 2026-12-13: 1.1.68.26: every import keeps the line of 02; what moved and why is in ADR-0045 (step 2,
  second part). The place of `back/runtime` in the line is open for the design owner (FINDINGS E61).
## Files changed (keep current)
- New: `common/repr`, `middle/lower/native`, `back/gen/asm`, `front/read/tokencheck`; moved: `fuse/*` to
  `front/read/fusetext`, `front/meaning/fusing`, `front/check/fusecheck`, `middle/lower/fuselower`;
  `middle/opt/moves` and `back/gen/cpuops` to `middle/lower`; `tools/buildfile` to `front/read`.
- Imports of about 60 files; `tests/runtime/run-imports.sh` (new, in the gate loop);
  `tests/runtime/run-fuse-module.sh`; docs/compiler: `repr.md`, `native.md`, `asm.md`, `tokencheck.md`
  (new), `elf64.md`, `fuse.md`, `driver.md`, `target.md`, `parser.md`, `x86_64.md`, `arm64.md`,
  INDEX, FINDINGS E61; ADR-0045 (step 2, second part); TS-COMP-050.
## Verification performed (command → result, newest last)
- The installed 1.1.68.25 builds the source, which builds itself to the same bytes (fixed point).
- `run-imports.sh` → 3 ok (the compiler keeps the line; an import to the right and one of `tools/`
  from a stage are refused and named); `run-fuse-module.sh` with the new compiler → all ok;
  `run-ratchets.sh` → no count over its line.
- Self-build of this source (FR-COMP-047 p11, p13): installed 1.1.68.25 28.1 s and 25.8 s, peak
  1 783 556 and 1 767 792 KB; 1.1.68.26 29.4 s and 26.2 s, peak 1 766 108 and 1 766 368 KB (runs
  interleaved: the time is the same within the spread of the machine; memory 17 MB lower).
- The gate on 1.1.68.26 (`sh tests/gate.sh`, 2026-12-13): fixed point OK, `imports` ok, every group
  green but the faults open before the task: the stable build (the `hashmap` dependency in
  .stable/deps, refused by ADR-0040) and the two groups that need that build (build tool, prompt of
  stable); FINDINGS E50 (one case as a dependency); FINDINGS E47 (its case among those that must not
  build).
## Exact next actions
1. None: done.
## Decisions / open questions
- The design (docs/compiler/design) is the owner's: it is read and followed, never edited. Where it seems wrong, the case goes to FINDINGS.
## Definition of done checklist
- [x] Closed when: No import cycle between folders and no import to the right, checked by the gate.
- [x] Every new or moved function has its test at its stage (values in, values out)
- [x] The compiler built by itself builds itself to the same bytes (fixed point)
- [x] The gate is green, apart from the faults open before the task (FINDINGS), each named
- [x] No ratchet of 01 §9 went up; the lines of the ratchets lowered where a count fell
- [x] Installed (bin/ridgunc), committed (+0.0.0.1), docs/compiler/*.md say what is true
- [x] Nothing of docs/compiler/design edited
