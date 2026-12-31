---
id: TS-COMP-053
title: A call of what a target lacks is refused at its place before anything is written
level: functional
covers: [FR-COMP-047, FR-COMP-026]
status: automated
automated_in:
  - tests/runtime/run-cli.sh
---
# TS-COMP-053 — What a target lacks

What the system of a target lacks is known by its runtime alone: an entry with no code there stops the
program and says which built-in it is. wasm32 has no sockets. A program that names one is built, and
the call stops it (FR-COMP-026 point 7).

## Preconditions / fixtures
- `bin/ridgunc`; run `sh tests/runtime/run-cli.sh` from the repository root (the gate runs it).

## Expected results (map to acceptance criteria)
| AC | Aspect | Check | Expected |
|---|---|---|---|
| AC-1 | errors | `net connect` in a lambda of `dial all`, built for wasm32 and run | it builds; the run ends with status 1 and `runtime error: builtin net connect not available on this target` |
| AC-2 | targets | a program with no such call, built for wasm32 | a module (`\0asm`) |

Not covered here: the same program built for x86_64-linux, which has the sockets. The eleven built-ins of the network are asked by
`src/test/ridgun/test wasm backend.ridgun`.
