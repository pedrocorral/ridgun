---
id: TASK-0124
title: Inside a module, its names do not repeat the module's name; outside, the module word goes before them (ADR-0028, option C)
status: pending             # pending | going-on | blocked | completed
created: 2026-12-11
completed:
requirements: [FR-COMP-012, FR-COMP-032]
tests: []                   # TS-* to automate
security: []                # VUL-* to address
context_files: [docs/requirements/decisions/ADR-0028-a-module-is-named-with-a-word-before-the-function-or-the-operator.md, docs/requirements/decisions/ADR-0031-one-reading-of-names.md, docs/requirements/functional/compiler/FR-COMP-032-a-module-sees-its-own-names-and-those-it-imports.md, docs/road-map/pending/next/TASK-0117-a-module-is-named-with-a-word-before-the-function-.md]
scope: [src/main/ridgun/lib/front/read/parser.ridgun, src/main/ridgun/lib/front/check/typecheck.ridgun, src/main/ridgun/lib, src/main/ridgun/stable, src/main/ridgun/ridgunc/main.ridgun, tests/runtime/run-modules.sh, tests/runtime/run-fuse-module.sh, docs/compiler]
owner:                      # the seat that holds it (agent-001 ...), signed by aix task start
claimed:
claimed_by:                 # tool user@host behind the seat at that moment (stays after the seat is released)
policy:                     # a cycle for this task only (hotfix, release, ...); empty = the project's (aix policy)
---
# TASK-0124 — Inside a module, its names do not repeat the module's name; outside, the module word goes before them (ADR-0028, option C)

## Goal (one sentence)
Inside `fuse` a function is `operand`, not `fuse operand`; outside, it is called `fuse operand`, as the callers write it today, now read as the module word `fuse` and the function `operand` (ADR-0028 rules 2 and 4).

## Why
The prefix repeats what the module says, in every declaration and every call inside the module. With the module word read before the name, the calls from outside keep their text: only the names inside the module get shorter.

## What there is today (checked on 2026-12-11)
- 1.1.39 does not read the module word: `geo area 3 4`, with `area` in the module `geo`, gives "undefined function 'geo'". So the reading comes first; renaming before it would break every call from outside.
- Names that start with their module's name (branch rg140, `src/main/ridgun`): `fuse` 279 of 298, `llvm` 113 of 218, `arm64` 81 of 84, `wasm` 27 of 28, `target` 8 of 10, `typecheck` 4, `infer` 2, `timing` 2, `macho64` 1.
- Short names two back ends would share: `builtin call` (x86_64, llvm, wasm), `index call` (x86_64, llvm, arm64), `hadamard call` and `rt pal dispatch` (x86_64, arm64), `rt ext` (x86_64, pe64), `prologue` (arm64, wasm), `encode fns` and `encode instrs` (arm64, pe64). None clashes inside its own module. A caller that sees two of them writes the module word: `x86_64 index call`.

## Plan
- [ ] The parser and the checker read a module word before a name (ADR-0028 rule 4): `geo area 3 4`, `geo twice area 1 2`, also when the name is the one of the module's own file and when an operand splits its words. Each module word is one word (ADR-0028 rule 1); words after a module word name a submodule (rule 7): `pub internals starred x` is `starred` of the module `internals` inside `pub` (1.1.41 declares such a module from `module :: pub internals`, but does not read the calls yet).
- [ ] Rule 2 as an error: a function or operator whose name starts with the name of a module visible where it is declared or called does not build, with the message of ADR-0028. Its first run lists the names to rename.
- [ ] The renames, one module per commit (+0.0.1, fixed point, gate): `timing`, `macho64`, `infer`, `typecheck`, `target`, `wasm`, `arm64`, `llvm`, `fuse`. Inside the module the short name; the callers outside do not change. A short name that two modules a caller sees would share gets the module word at that caller.
- [ ] `run-fuse-module.sh` checks the module, not the prefix: every file of `fuse` is in `lib/fuse/` and no other file says `module :: fuse`.
- [ ] Cases in `run-modules.sh`: the module word before a function, before a name of several words, before a name an operand splits; rule 2 refused with its message; two modules that offer one short name, each called with its word.
- [ ] The rows of `docs/compiler/*.md` of each module renamed.

## Order
After TASK-0119 (1.1.40 and 1.1.41, committed), which changed the parser and the scope of names. TASK-0117 keeps the rest of ADR-0028 (rule 3, operators by rule 5, imports with spaces, A57).

## Decisions / open questions
- A prefix that stands for the module without being its name (`fmt` of `formatter` 158, `struct` of `structure` 89, `x86` of `x86_64` 169, `wasm` of `wasm32` 54, `win` of `pe64` 20, `rt` of `rtentries` 16, `walk` of the file `infer/walk.ridgun` 49) is outside rule 2: dropping it changes the calls outside (`formatter align` for `fmt align`), unless the module takes the shorter name. Not decided.

## Progress log (append-only, newest last)
- 2026-12-11: created at the user's request (option C: the module word before the name, as ADR-0028 decides).
- 2026-12-11: since 1.1.41 (b98c847) a `module ::` line of several words declares a submodule (ADR-0028 rule 7, decided by the user); the reading of the first step covers the calls with those words.
