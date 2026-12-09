---
id: ADR-0032
title: Each fact of the backends is written once, and a limit that would give a wrong result stops the build
status: accepted
date: 2026-12-08
supersedes: []
affects:
  - src/main/ridgun/lib/llvm.ridgun, x86_64.ridgun, arm64.ridgun, wasm.ridgun, wasm32.ridgun, elf64.ridgun, pe64.ridgun, macho64.ridgun
  - src/main/runtime/abi/
  - docs/compiler/backend-inventory.md (the rows this replaces)
  - TASK-0096 (ADR-0013), TASK-0118 (the registry of built-ins)
---
# ADR-0032 — Each fact of the backends is written once

## Context
docs/compiler/backend-inventory.md lists 28 special cases in the backends (2026-12-08, 1.1.25).
Eight of them go with TASK-0096 (the byte blob, the C sources and the hand routines). Two are
run-time guesses on types that ADR-0009 removes. The other 18 fall into a few kinds:
- a fact kept in several hand lists that must agree: built-in numbers, runtime slots, sizes, a
  condition written seven times;
- a meaning carried by a magic number inside an instruction;
- the target read from fixed offsets of the constant pool, so wasm32 answers `Linux`;
- the backend reading back its own text to find declarations;
- limits with no reason, two of which may give wrong code without a message (rows 15 and 25).

## Options considered
1. Fix each row when it fails. Each fix is a new copy that must agree with the others.
2. One source for each fact, and errors where today there are silent limits (below).

## Decision
Option 2. These are the rules.
1. **Built-ins have one table**: number, name, arity, owner (the runtime or a helper) and symbol.
   Every backend reads it, and the build checks it against the runtime's exports. It is the
   registry of TASK-0118, read by the backends too (rows 1-3).
2. **The runtime is called by its symbol**, never by a slot number or a fixed address (rows 4-6;
   for the pure encoders this is TASK-0096).
3. **A native instruction means one operation.** An operation that today is chosen by a negative
   or large argument gets its own constructor (rows 8, 13).
4. **One description of the target**: triple, operating system, processor, layout. `sys os` and
   `sys arch` read it, so they say the truth on every target (rows 7, 18).
5. **The backend emits records, not text that it reads again**: each function's code with its
   references and declarations (row 16).
6. **One copy of each rule.** A condition used in several places is one function. A size is the
   length of the encoded bytes. A limit is derived, or written with the measurement that chose it
   (rows 9, 10, 14, 17, 19, 26, 28).
7. **No silent limit.** Where a limit would give a wrong result, the build
   stops with a message that names it (rows 15, 25, 27).

## Consequences
- Tests: a case for each rule that can be seen from a program (`sys os` on wasm32,
  a function with more fused leaves or slots than a backend allows).
- Code: as listed in the inventory; rows already in TASK-0096 are done there.
- The work is TASK-0122, after TASK-0118 (rule 1 needs the registry) and beside TASK-0096.

## Open questions
- ADR-0015 (parts follow the call graph) and the code (parts by a hash of the name) disagree. To be
  settled when rule 6 reaches the part sizes.

## Not changed: the build without LLVM
When a tool of LLVM is missing, the x86-64 encoder of the compiler builds the program and the
message names the missing tools; a program with processor operations (`arch ::`) stops the build,
because the encoder cannot build them (`build x8664 without llvm`, llvm.ridgun). This is a
designed path, not a patch: the x86-64 encoder is kept so that a program builds where LLVM is not
installed (TASK-0096 keeps it on the IR runtime); FR-COMP-043 states it. The first text of this ADR (2026-12-08) listed it
as a silent fallback and made a missing tool stop the build; that was wrong (the message is there,
and the path is the reason the encoder exists) and was taken out the same day.

## Progress
- 1.1.31 source (2026-12-09), rule 7: row 15 cannot be reached (the build already refuses a 21st tensor of another kind); row 25 could (FINDINGS A76): a function of more than 512 values stops the ARM64 build and is named.
- 1.1.31 source (2026-12-09), rule 4: `src/main/ridgun/lib/target.ridgun` describes each target once (system, processor, file, LLVM triple and layout). The build chooses its back end from it; `sys os` and `sys arch` are the instructions `NSysOs` and `NSysArch`, given the constructors of the target before any back end (`on target`). wasm32 answers `Wasi` and `Wasm32`, new values of `SysOs` and `SysArch` (FINDINGS A77). Gone: the four lists of target names, the sentinels `NLoadAdt0 -2 0` and `-1 0` in five back ends, the passes of Mach-O and PE that rewrote them, and the table of triples nothing called (rows 7, 18).
- 1.1.31 source (2026-12-09), rule 1: the registry says how the back ends call each lowering number (`builtin owner`, builtins.ridgun): a helper of the runtime by its symbol and the shape of its arguments, or `__rg_rt_builtin`; and which numbers the runtime runs itself (channels, jobs, replies). The LLVM back end calls from it, the x86-64 encoder marks from it. Gone: the eleven helper clauses and the routing by ranges of the LLVM back end, the encoder's own list, and the runtime entries `__rg_rt_ext` and `__rg_rt_pal_dispatch`, which only called `__rg_rt_builtin` (the runtime was built again; the flat image calls `__rg_rt_builtin` at its symbols 7 and 8). The table is keyed by the number: the back ends see numbers, and most of these are internal operations of the lowering with no spelling. A check of the CLI script finds each helper symbol among the runtime's definitions (rows 1-3).
- 1.1.31 source (2026-12-09), rule 3: each operation chosen by a negative or large argument is its own instruction: `NIsPrim` (was `NMatchAdt _ _ _ -1..-5`), `NWord1Len`, `NWord2Len`, `NTensorDim` (was `NAdtField _ -1`, `-2`, `-10-k`), `NIndexBorrowed` (was `NIndex _ _ -k`), `NTryCpuOp` and `NFused` (was `NHadamard` below 0 and from 1000), `NCallRuntime` (was `NCallBuiltin 10000+id`, x86-64 only); `NGtConv` takes a kind, and `NEinsumReal` is `NTryEinsumReal`: one operation, a try that gives 0 when the native contraction does not apply, as the LLVM helper also does for shapes it does not take (row 13). Where a runtime routine takes several operations under one entry, the codes it reads are written once in elf64.ridgun. `NBinOp` 14-16 was not a sentinel but a property of the operator: `binop id moves left` (ast.ridgun) (rows 8, 13).
