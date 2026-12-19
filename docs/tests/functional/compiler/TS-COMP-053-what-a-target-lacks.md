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

The row of a target (common/target) lists the entries of the runtime it lacks and why (ASSUMPTIONS
A148); wasm32 lacks the sockets. A build reads T after the checks: each call or value of such a row
is a type error at its place, held by the function it is written in (one inside a lambda by the
function the lambda is written in), and the build writes nothing (FR-COMP-026 point 7, ADR-0035
rule 3).

## Preconditions / fixtures
- `bin/ridgunc`; run `sh tests/runtime/run-cli.sh` from the repository root (the gate runs it).

## Expected results (map to acceptance criteria)
| AC | Aspect | Check | Expected |
|---|---|---|---|
| AC-1 | errors | `net connect` in a lambda of `dial all`, built for wasm32 | status not 0, no file, `type error at netl.ridgun:3:C in function 'dial all': 'net connect' is not available for the target wasm32: WASI preview 1 has no sockets` |
| AC-2 | targets | a program with no such call, built for wasm32 | a module (`\0asm`) |

Not covered here: the same program built for x86_64-linux, which has the sockets; a built-in given
as a value rather than called.
