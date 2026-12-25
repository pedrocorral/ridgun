---
id: TS-TOOL-008
title: ridgunc modules, operations and format answer for a project, and stable reads no source
level: functional
covers: [FR-TOOL-008]
status: automated
automated_in:
  - tests/runtime/run-cli.sh
  - tests/runtime/run-stable.sh
  - tests/runtime/run-lint.sh
  - tests/runtime/run-growth.sh
  - src/test/ridgun/test file values.ridgun
---
# TS-TOOL-008 — `stable` asks the compiler

## Preconditions / fixtures
- `bin/ridgunc` and `bin/stable`, or those named by `RIDGUNC` and `STABLE`.
- The projects are written by the scripts into a temporary folder under `~/.cache/ridgun-tests`.

## Steps / inputs
| Part | Input | What it checks |
|---|---|---|
| result | `ridgunc modules` of a folder with sources one and four folders down, texts beside them, `.stable`, an empty folder | A line for each source, by its path from the folder, in the order of the paths (AC-1). |
| neighbours | a link to a file, to a folder beside, to a folder above, to nothing; the folder asked from inside it | The first two are followed, the others give nothing, and the command ends. |
| result | `-o <out>` before and after the folder | The same lines, in the file only. |
| errors | a folder that is not there, a file in its place, none given | Status 1 and a message each. |
| result | `ridgunc operations` of a file with the signature of an operation on two lines and one that calls it by its module; `--declared`; `--called` | One line `declared` and one `called`, each with its place; each half is its lines of the whole (AC-2). |
| result | `ridgunc format` of a file twice | `formatted` and then `unchanged`, the bytes of the print (AC-3). |
| errors | a file that does not read, given to `format` with others and to `operations` | Its errors, status 1; `format` leaves it and writes the others; `operations` writes no file (AC-5). |
| context | `stable check`, `run`, `test`, `format` on a project with a source and a test four folders down | Each reaches it (AC-1). |
| neighbours | `stable test` with an operation whose signature is on two lines, called by its module or not at all | The second is asked for its test (AC-2). |
| context | the imports of every module of `stable` | None is a stage of the compiler (AC-4). |
| result, errors | each kind of value written as a line and read back; lines cut short | The value comes back; a line that is none gives nothing. |
| speed | `ridgunc operations --called` of n functions that call one another | It grows as the program. |

## Expected results (map to acceptance criteria)
- AC-1 → result (`modules`), context (`stable` on a deep source).
- AC-2 → result (`operations`), neighbours (`stable test`).
- AC-3 → result (`format`), and `run-stable.sh` for the layout itself (TS-TOOL-001).
- AC-4 → context (the imports, run-lint.sh).
- AC-5 → errors.

## Not covered here
- The time of `ridgunc modules` on a folder of thousands of files.
- A folder the user may not read.
