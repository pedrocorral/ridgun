---
id: TS-TOOL-001
title: stable format rewrites a source file, changes nothing on a second run, and keeps arch and idem declarations under their name
level: functional
covers: [FR-TOOL-001]
status: automated
automated_in:
  - src/test/ridgun/test lib and plugins.ridgun
  - tests/runtime/run-stable.sh
---
# TS-TOOL-001 — Canonical source formatting (`stable format`)

FR-TOOL-001 writes its criteria as AC1 to AC5.

## Preconditions / fixtures
- `bin/stable` and `bin/ridgunc` (the suite takes `target/stable_candidate` first when it exists; the script takes `STABLE` and `RIDGUNC`).
- `test lib and plugins.ridgun` is a program of `src/test/ridgun/`; `bin/stable test` builds and runs it from the repository root. It formats a file of the project `hello_app` that it made with `stable new`.
- `sh tests/runtime/run-stable.sh` from the repository root. It works in a temporary folder under `~/.cache/ridgun-tests`.

## Steps / inputs
| Test file | What it checks |
|---|---|
| `src/test/ridgun/test lib and plugins.ridgun` | A file with one `fn ::` and two clauses written with single spaces. `stable format <file>` ends with 0 and prints the tag `fmt`. A second `stable format <file>` ends with 0, prints `(already formatted)`, and the file is the same text as after the first run. |
| `tests/runtime/run-stable.sh` | A file with two `arch ::` declarations (with `on x64` and `by 4` variants), two `idem ::` declarations (one with guards, one with a block) and one `fn ::` whose body has a pipe (`xs -> map … -> sum`). `stable format` leaves the file as it is. The same file with every line of the declarations flush left, and with every line three columns too far right, comes back to the expected text. |
| `tests/runtime/run-stable.sh` (alternatives) | A body line that starts with the first word of the function and ends with `->` (`get value k ->` in `get int`) stays in the body, and the alternatives after a body line `lookup k ->` go two columns deeper (FR-COMP-038 "Pattern alternatives" 10); a formatted file is left as it is. |
| `tests/runtime/run-stable.sh` (alternatives on the parameters) | Seven functions. Written as clauses: alternatives with a condition closed by an alternative of the same pattern (guards ending with `otherwise`), a constructor (put in parentheses) with the comment of the clause, the comment of an alternative and a comment line at column 0 between alternatives, a result below its alternative with a blank line inside it. Left as written: a result that uses a parameter its pattern replaced, a condition followed by `otherwise`, a tuple that is not only parameters, a last alternative that does not take every value. A second run changes nothing; the original and the formatted file give the same output, and the formatted file builds with `--strict` (FR-COMP-038 Alternatives 12, 1.1.5). |
| `tests/runtime/run-stable.sh` (`|.` and alternatives at the column of `->`) | `stable format` drops every `|.` (from 1.1.11, FR-COMP-041), after `otherwise` and after alternatives that end on a constructor, a comment on the line kept; alternatives written at the column of their `->` move two columns in; guards under a guard that ends with `=>` go two columns in; a second run changes nothing |
| `tests/runtime/run-stable.sh` (`|.` after an alternative that takes every value) | `stable format` drops the `|.` after a one-line `| hit => hit` (alone on the next line) or `| (a, _) => a |.`; the outer alternative after it keeps its column; a guard on a name keeps its block; the text with `|.` does not build with 1.1.11, the formatted one gives the values |
| `tests/runtime/run-stable.sh` (texts in the braces of a text) | the case `strings/a_text_inside_the_braces_of_a_text_is_read_as_a_text` is left as it is and a second run changes nothing (up to 1.1.10 each run added a blank line) |
| `tests/runtime/run-stable.sh` (results left of their line) | a result written left of its `| cond =>` line moves two columns past it with its lines and the next `| otherwise =>` stays; the last line of a block written left of it, before the next option, moves to the column of the block; `|. |.` on one line loses both; the signature keeps its columns (a body line that calls the function is not a clause head); a second run changes nothing and the program builds and runs (FR-TOOL-001, FR-COMP-041, 1.1.11) |

## Expected results (map to acceptance criteria)
- FR-TOOL-001 AC1 → partly: `test lib and plugins.ridgun` proves that `stable format <file>` rewrites the file in place and ends with 0; it does not compare the result with an expected text. `run-stable.sh` compares the result with an expected text for `arch ::`, `idem ::` and one `fn ::` group: clauses under the first word of the name, guards and block bodies two columns in, `=` of a block clause after the patterns. Aligned columns of several clauses with patterns of other widths, an `op ::` group, the 18-character outlier rule and the compact form of wide signatures are not proven.
- FR-TOOL-001 AC2 → not proven by an automated test of this TS. No test runs `stable format` without a path.
- FR-TOOL-001 AC3 → partly: `run-stable.sh` (alternatives on the parameters) builds one file before and after `stable format`, compares the outputs, and builds the result with `--strict`. No test runs it on other files.
- FR-TOOL-001 AC5 → `run-stable.sh` (alternatives on the parameters).
- beyond the criteria → the constraint "idempotent" is proven by `test lib and plugins.ridgun` (second run, same text) and by `run-stable.sh` (a formatted file is left as it is). `run-stable.sh` proves that a pipe `->` in a body is not taken as a `where` binding. The layout of `arch ::` and `idem ::` (clauses at column 8) is not in the text of FR-TOOL-001; the script holds it.

## Not covered here (to avoid duplication)
- "String literals and comments are kept": only the comments around alternatives on the parameters are compared (`run-stable.sh`); other comments and texts are not.
- The interactive form `stable> format`: no test.
- see TS-COMP-034 and TS-COMP-035 for `arch ::` and `idem ::` themselves, and TS-TOOL-002 for the other checks of `run-stable.sh`.
