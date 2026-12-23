---
id: TS-COMP-051
title: The verifiers of M and L refuse what their stage did not make, and the build stops with an internal error
level: functional
covers: [FR-COMP-047]
status: automated
automated_in:
  - src/test/ridgun/test laid words.ridgun
---
# TS-COMP-051 — The verifiers of M and L

Each stage has a verifier (design 02). A fault of the compiler itself is found by the verifier of
its stage and said as an internal error that names the stage and the function; the build stops with
status 70 and writes nothing. No source program can ask for such a fault, so the check gives the
verifier of L a function written by hand.

## Preconditions / fixtures
- The unit tests of `test laid words` (`labels once`, `left to`), which `tests/runtime/run-units.sh`
  builds with the compiler, beside every other unit that writes a function of L.

## Expected results (map to acceptance criteria)
| AC | Aspect | Check | Expected |
|---|---|---|---|
| AC-1 | result | a function of L whose `Leave` names the `Block` around it | no fault |
| AC-2 | errors | a function of L whose `Leave` names a label no `Block` around it has | one fault, its text naming the function (`L of 'ghost fn'`) |

Not covered here: the verifier of M on a function written by hand; the status 70 of the driver,
which no source reaches; the place of an internal error, which is `File 0` (FINDINGS E320).
