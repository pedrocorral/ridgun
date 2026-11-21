---
id: TASK-0105
title: Processor operations: cpu op with a portable definition and variants on instructions
status: pending             # pending | going-on | blocked | completed
created: 2026-11-21
completed:
requirements: [FR-COMP-034]  # FR-*/NFR-* this task delivers or touches
tests: []                   # TS-* to automate
security: []                # VUL-* to address
context_files: [docs/requirements/functional/compiler/FR-COMP-034-a-library-names-a-processor-instruction-for-an-operation.md, docs/requirements/decisions/ADR-0017-processor-operations-are-group-code-compiled-once-for-each-variant.md, docs/etc/fused_elementwise.md]  # THE ONLY files an agent must read to work on this task
scope: [src/main/ridgun/lib/parser.ridgun, src/main/ridgun/lib/typecheck.ridgun, src/main/ridgun/lib/compiler.ridgun, src/main/ridgun/lib/llvm.ridgun, src/main/runtime/core/fuse.ll, src/main/runtime/core/bytes.ll, src/main/runtime/pal]  # paths/globs this task will change (aix task start warns when two going-on tasks overlap)
owner:                      # the seat that holds it (agent-001 ...), signed by aix task start
claimed:
claimed_by:                 # tool user@host behind the seat at that moment (stays after the seat is released)
policy:                     # a cycle for this task only (hotfix, release, ...); empty = the project's (aix policy)
---
# TASK-0105 — Processor operations: `cpu op` with a portable definition and variants on instructions

## Goal (one sentence)
A library writes SHA-256 and AES with `cpu op` (FR-COMP-034, ADR-0017) and they run on the processor's instructions where it has them, with nothing of either algorithm in the compiler.
## Plan
Each step is installed and committed when it works (one patch version each).
- [ ] 1. Parser and type checker: `cpu op ::`, variants (`on <processor> "<features>"`, `by <n>`), the group code rules, the build errors (AC-8).
- [ ] 2. Portable lowering on every back end: the body as an ordinary function; `group pick` and `group as` in the runtime. A library can write and test operations (AC-6).
- [ ] 3. LLVM lowering of bodies to vector functions; wrappers; profiles and the choice at start; the feature list in the PAL (ADR-0017 points 3, 5, 6).
- [ ] 4. Group loops in fused expressions, and `by n` variants (AC-4).
- [ ] 5. The repeat over rows with groups as state (a hash over the blocks of a message).
- [ ] 6. The check of `stable test` for an operation with a variant (AC-7).
- [ ] 7. With libs: SHA-256 and AES on these operations (AC-1 to AC-4); then the SHA-256 builtins leave the runtime (AC-5).
## Progress log (append-only, newest last)
- 2026-11-21: requirement approved by the owner; ADR-0017 accepted; task created. Nothing built.
## Files changed (keep current)
-
## Verification performed (command → result, newest last)
- 2026-11-21: `llc` 19 assembles `sha256rnds2`, `sha256msg1`, `sha256msg2`, `aesenc`, `aesenclast`, 512-bit `aesenc` (x86-64) and `sha256h`, `aese`, `aesmc` (arm64) from vector calls → ok. This processor has `sha_ni`, `aes`, `vaes`, `avx512f`.
## Exact next actions
1. Step 1: read how `op ::` and `hardware ::` are parsed (`scan op header`, `parse chunk hw` in parser.ridgun) and add `cpu op`.
## Decisions / open questions
- Step 7 is in the libs repository: this team writes the note with the two operations; libs writes the code.
- arm64 variants cannot be run here.
- Measure OpenSSL on this machine before AC-2 and AC-4 are judged.
## Definition of done checklist
- [ ] requirements referenced are `implemented`  - [ ] tests automated & green
- [ ] security entries updated  - [ ] docs INDEX updated  - [ ] coverage matrix regenerated
