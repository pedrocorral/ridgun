---
id: TS-COMP-002
title: A builtin function passed by name to map and fold runs and gives its values
level: functional
covers: [FR-COMP-002]
status: automated
automated_in:
  - src/test/ridgun/test core language.ridgun
  - tests/cases/functions/builtin_passed_to_map.ridgun
---
# TS-COMP-002 — Builtin functions passed as values

## Preconditions / fixtures
- The compiler `bin/ridgunc` is built (or `RIDGUNC` names another build).
- The LLVM tools (`opt`, `llc`) and `ld` are installed. The runner builds the case for LLVM and for the pure x86-64 encoder (`--target x86_64-elf`).
- Run the group: `sh tests/run-groups.sh functions`.
- Run the same case for WebAssembly: `FLAGS=--wasm sh tests/run-groups.sh functions`.

## Steps / inputs
| Test file | What it checks |
|---|---|
| `tests/cases/functions/builtin_passed_to_map.ridgun` | `int to str` and `str len` given by name to `map`, and `str concat` given by name to `fold`, run and print `[1, 2, 3]`, `[4, 5]`, `[1, 2, 3]` and `abc`. |
| `src/test/ridgun/test core language.ridgun` | Unit suite (run by `bin/stable test`): `cmm check ptr identity`, `cmm trace elegir`, `cmm trace cascada`, `rmm2 trace nested` and `rmm2 rebind self trace` give the expected counts of live blocks (`cmm live blocks`) after values are chosen, dropped and assigned again. |

The `source:` line of the case names FR-COMP-002. The case holds texts and lists that the callbacks make and drop, but it checks only the printed values. It does not count live blocks.

## Expected results (map to acceptance criteria)
- FR-COMP-002 AC1 → not proven by an automated test of this TS. The case runs code that RMM manages, and it does not look at the memory.
- FR-COMP-002 AC2 → partly: `test core language.ridgun` asserts `cmm trace elegir True` is `(2, 1, 1, 0, 1, 1)`, as the criterion says. For `cmm trace elegir False` the suite asserts `(2, 2, 1, 0, 2, 0)`; the criterion says `(2, 2, 1, 0, 1, 1)`. The suite and the requirement do not agree; this TS did not find which one is right. `cmm trace cascada True True` is asserted as `(1, 1, 0)` and `cmm trace cascada False False` as `(2, 1, 0)`.
- FR-COMP-002 AC3 → not proven by an automated test of this TS. The bootstrap and the suites run in the gate (`tests/gate.sh`), not in a case.
- beyond the criteria → `builtin_passed_to_map.ridgun` proves that a builtin given by name to `map` or `fold` is called as a function value. FR-COMP-001 (statement, point 1) states this; TS-COMP-001 lists the same file.

## Not covered here (to avoid duplication)
- see TS-COMP-001 for `map`, `filter`, `fold` and the parallel forms.
- see TS-COMP-011 for memory that stays level in long loops, for values that move at their last use, and for `with region` (`region_quota_counts_the_bytes_of_its_body.ridgun` names FR-COMP-002).
- see TS-COMP-009 for values that one thread makes and another thread frees, and for a value sent to two agents (`rg108_send_same_string_twice.ridgun` names FR-COMP-002).
- No case of `tests/cases/` in this TS reads `cmm live blocks`; the unit suite `test core language.ridgun` does.

## Tests that got the marker on 2026-11-25
- `src/test/ridgun/test core language.ridgun` → FR-COMP-002 AC2 (`cmm trace elegir`, `cmm trace cascada`), and the counts of live blocks of `cmm check ptr identity`, `rmm2 trace nested` and `rmm2 rebind self trace`. It carried `@tests FR-COMP-002`, a requirement id in the place of a TS id; the lines are `@tests TS-COMP-002` now.
- `tests/cases/agents/no_leak_50k_messages.ridgun` and `tests/cases/agents/use_after_pipe_send_fails.ridgun` name FR-COMP-002 and FR-COMP-009. They carry the marker of TS-COMP-009 and are listed there.
