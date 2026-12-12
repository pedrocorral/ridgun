---
id: TASK-0122
title: Each fact of the backends is written once (ADR-0032)
status: pending             # pending | going-on | blocked | completed
created: 2026-12-08
completed:
after: [TASK-0118]
requirements: []            # FR-*/NFR-* this task delivers or touches
tests: []                   # TS-* to automate
security: []                # VUL-* to address
context_files: [docs/requirements/decisions/ADR-0032-each-fact-of-the-backends-is-written-once.md, docs/compiler/backend-inventory.md]
scope: [src/main/ridgun/lib/back/gen/llvm.ridgun, src/main/ridgun/lib/back/gen/x86_64.ridgun, src/main/ridgun/lib/back/gen/arm64.ridgun, src/main/ridgun/lib/back/gen/wasm.ridgun, src/main/ridgun/lib/back/gen/wasm32.ridgun, src/main/ridgun/lib/back/out/macho64.ridgun, src/main/runtime/abi]
owner:                      # the seat that holds it (agent-001 ...), signed by aix task start
claimed:
claimed_by:                 # tool user@host behind the seat at that moment (stays after the seat is released)
policy:                     # a cycle for this task only (hotfix, release, ...); empty = the project's (aix policy)
---
# TASK-0122 — Each fact of the backends is written once (ADR-0032)

## Goal (one sentence)
The 18 rows of docs/compiler/backend-inventory.md that TASK-0096 and ADR-0009 do not remove are replaced by the seven rules of ADR-0032, with the suite unchanged and green.

## Plan
- [x] Check first whether rows 15 (more than 20 fused leaves) and 25 (512 slots or more on ARM64) can be reached from a program; if they can, each is a wrong result: write it in FINDINGS and fix it first (rule 7).
- [x] Rule 4: one target description; `sys os` and `sys arch` true on every target (row 7, 18).
- [x] Rule 1: the backends read the registry of TASK-0118 (rows 1-3).
- [x] Rule 3: one operation per native instruction (rows 8, 13).
- [x] Rules 5 and 6: records instead of text read back; one copy of each rule; limits derived or measured (rows 9, 10, 14, 16, 17, 19, 26, 28).
- [x] Rule 7: Mach-O signature (row 27). The build without LLVM (row 20) stays: a designed path, see ADR-0032 "Not changed".

## Progress log (append-only, newest last)
- 2026-12-08: created from the backend inventory (ADR-0032).
- 2026-12-09: rows 15 and 25 checked. Row 15 cannot be reached: the build refuses a 21st tensor of another kind ("reads at most 20 tensors"); two cases pin it. Row 25 can: a function of 600 locals built for `aarch64-macos` read other slots; FINDINGS A76, the build stops and names it (1.1.31).
- 2026-12-09: rule 4 (rows 7, 18): target.ridgun; `sys os` on wasm32 answered `Linux` (FINDINGS A77), now `Wasi`.
- 2026-12-09: rule 1 (rows 1-3): `builtin owner`; the LLVM back end and the x86-64 encoder read it; the runtime lost its two forwarding entries.
- 2026-12-09: rule 3 (rows 8, 13): ten instructions in place of the sentinels; the runtime codes in elf64.ridgun.
- 2026-12-09: rule 6, rows 9 and 10: one register-form condition with no argument limit; function numbers in elf64; unrolling bounded by the body; optnone by role.
- 2026-12-09: rule 6, rows 14, 17, 19, 26, 28: fused-loop coverage named; part sizes written once with their measurement; tool paths once; sizes measured by encoding; the wasm runtime module decoded by the format.
- 2026-12-09: rule 7, row 27: macOS builds stop and name the page hashes the compiler cannot write.
- 2026-12-09: rule 5, row 16: the IR records carry their calls and fused or processor entries; the parts are declared from them; the text readers are gone.

## Exact next actions
1. The first plan item (rows 15 and 25).

## Decisions / open questions
- ADR-0015 and the code disagree on how parts are cut (call graph or hash of the name).
