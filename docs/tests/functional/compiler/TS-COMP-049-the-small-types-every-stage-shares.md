---
id: TS-COMP-049
title: The small types every stage shares give what they must, in time and memory that grow as n log n
level: functional
covers: [FR-COMP-047]
status: automated
automated_in:
  - src/test/ridgun/test common.ridgun
  - tests/runtime/run-common.sh
---
# TS-COMP-049 — The small types every stage shares

Step 0.4 of `docs/compiler/design/08-migration.md` (TASK-0168): `common/map`, `common/id`,
`common/span`, `common/diag` and `common/graph` (02, 03 §1, 09 §2; the design is ADR-0047); and,
from step 1a (TASK-0178), the shapes of joining of `common/compose` (09 §5). The speed
and memory checks are the general rule of FR-COMP-047: each measured at two sizes.

## Preconditions / fixtures
- `bin/ridgunc`; run `sh tests/runtime/run-common.sh` from the repository root (the gate runs it as
  the group `common`).

## Steps / inputs
The unit checks are values written by hand; the speed run takes a size n and builds a map of n keys
and the components of a cycle of n nodes.

## Expected results (map to acceptance criteria)
| AC | Aspect | Check | Expected |
|---|---|---|---|
| AC-1 | result | a map by number: get, has, size, put, put first | what was put, once per key; `put first` keeps a value, `put` replaces it |
| AC-2 | result | 4 096 keys put in order | a tree of height 13 at most |
| AC-3 | neighbours | the map by text | the same functions give the same answers as by number |
| AC-4 | result | `file number`, `sym number`, `local number` | the number given |
| AC-5 | result | `line starts`, `line and column` | the starts after each newline; line and column from 1, an empty line included |
| AC-6 | errors | `stops build` | an error and an internal error stop the build, a warning does not |
| AC-7 | result | `diag lines` | `type error at a.ridgun:2:1 in function 'f': …` and a note line; no holder when nothing holds the error |
| AC-8 | errors | a span whose file is not in the table | said as an internal error of `diag`, not a guessed file |
| AC-9 | result | `components` of: no node, a chain, a cycle with a loop, a node and a cycle of three | the components, none before one it reaches |
| AC-10 | targets | the unit checks | pass on x86_64-linux (LLVM) and x86_64-elf (the pure encoder) |
| AC-11 | speed | the speed run at 40 000 and 80 000 | the instructions at n, 2n and 3n grow by two steps, the second under 1.2 times the first and the first at least 500 000 000 (tests/runtime/growth.sh, ASSUMPTIONS A35), n = 10 000 |
| AC-12 | memory | peak resident memory at n, 2n and 3n | the peak at n, 2n and 3n grows by two steps, the second under 1.2 times the first and the first at least 4 096 KB (growth.sh), n = 40 000 |
| AC-13 | result | `plain`, `faults`, `value`, `diags` of `common/compose` (08 step 1a) | a value with no diagnostic; a value with its own |
| AC-14 | neighbours | `then` and `gather` of results with diagnostics | the value of the last step; the diagnostics in the order of the steps and of the list (a `then` that put them the other way round fails it) |
| AC-15 | result | `give`, `each`, `flat` | a plain function on the value, the diagnostics kept; every item; the lists in order |
| AC-16 | result | `until stable` from a value that moves and from one that does not; 100 000 steps | stops where the measure stays; the value given back; no stack grows with the steps |
| AC-17 | result, errors | `key map at most` at a key, between two keys, past the last, below the first, in an empty map (e28, e29; 1.1.68.48) | the key itself; the greatest key below; the last; nothing; nothing |
| AC-18 | result | the line of byte 24 995 of 5 000 lines of five bytes (e30) | line 5 000, column 1; 5 001 starts |
| AC-19 | speed | k diagnostics of one file of n lines printed with their lines (`ridgunc lint`, TS-COMP-060 AC-11) | grows as n: one search for each diagnostic, not a walk of the lines (FINDINGS B42) |
| AC-20 | result, neighbours, errors | the built-in types of common/builtins (e31–e37), on LLVM and on the x86-64 encoder | the types with parameters, the type and the fields of each constructor and the names of the runtime types are read from `builtin typedefs`; `True` has fields and no declared type; a member (`Timeout` of `ReplyErr`) is no constructor of the union; a name that is none gives `Nothing` (E95) |

| AC-21 | result, errors | `folded along`, `passed along`, `led along`, `followed along` (e910 to e916) | the last state and what was said in the order of the items; `passed along` and `folded along` over the same items give one last state and one list of sayings |

Not covered here: the use of these types by the stages (step 0.2b and later carry their own
cases); other targets than the two above.
