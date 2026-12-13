---
id: TS-TOOL-007
title: ridgunc values gives the values of a build file with their bytes, and stable reads every value through it
level: functional
covers: [FR-TOOL-007, FR-COMP-029]
status: automated
automated_in:
  - tests/runtime/run-stable.sh
  - tests/runtime/run-modules.sh
---
# TS-TOOL-007 — `ridgunc values` and `stable` reading through it

## Preconditions / fixtures
- `bin/ridgunc` and `bin/stable`, or those named by `RIDGUNC` and `STABLE`.
- `sh tests/runtime/run-stable.sh` and `sh tests/runtime/run-modules.sh` from the repository root.
  The projects are written by the scripts into a temporary folder under `~/.cache/ridgun-tests`.

## Steps / inputs
| Part | Input | What it checks |
|---|---|---|
| result | `build.ridgun` with `project name =`, `target dir =` and `dependencies =`, each value on the next line | `stable info` shows the name and the target dir (AC-1). |
| result | `op :: task quoted` with its command on the next line: `"printf '%s\|%s\n' \"a{{b}}\" 'c\\d'"` | `stable tasks` lists it; `stable quoted` prints `a{b}\|c\d` (AC-5). |
| result | `ridgunc values build.ridgun`, then with `-o <out>` | Four lines; the bytes given for `project name` cut `"other"` out of the file; the folder lists the same files before and after; `-o` writes the same lines and prints nothing (AC-2). |
| neighbours | `stable add gadget` on that file, `omni.lock` naming a library file | The file is the expected text: only the list changed, to `["one", "two", "gadget"]`, its comment kept; no `values` file in `.stable` (AC-3). |
| errors | a task `"a{b}"`; a `project name` `"a" + "b"` | `stable tasks`, `stable info` end with status 1 and `build.ridgun:<line>:<column>: the value of '…' is not a literal` (AC-4). |
| errors | a line `dependencies [String]` that is no declaration | `stable info` ends with status 1, the line `[ridgunc values] Error: at build.ridgun:4:…` and `build.ridgun cannot be read` (AC-7). |
| speed, memory | `ridgunc values` on `src/main/ridgun/lib/front/read/rtree/parser.ridgun` (10 000 lines, 24 values) | Status 0, the value `no otherwise message`; at most 5 s and 512 MB of peak memory (`VmHWM` sampled every 20 ms; 375 ms and 90 MB on 2026-12-11). |
| context | `idem :: dependencies` with `["old", "pk"]` on the next line; `main` imports `pk.kit` | The build sees the package and prints `hello x! serving y!`; with `["old"]` the build fails (AC-6, FR-COMP-029). |

## Expected results (map to acceptance criteria)
- AC-1 → result (`stable info`).
- AC-2 → result (`ridgunc values`, `-o`).
- AC-3 → neighbours (`stable add`).
- AC-4 → errors (code).
- AC-5 → result (`stable quoted`).
- AC-6 → context (run-modules.sh).
- AC-7 → errors (a line that is no declaration).

## Not covered here
- A plugin file and a linked folder (`stable dev link`) read through `ridgunc values`: they take
  the same `values of file` as `build.ridgun`; the existing cases of plugins and dev links run
  through it, but none has a value on the next line.
- `omni.lock` with `locked packages` on the next line: written by omni on one line.
- That `stable` runs `ridgunc values` once per file and text: checked by hand on 2026-12-11 with a
  `ridgunc` that wrote its arguments (one call for `stable info`, one for `stable build`).
- The time of one run on a build file: 4 to 6 ms on that of the compiler, measured by hand; the
  script bounds a run on a large file instead.
- Every `build.ridgun` on the machine (26) was read by `ridgunc values` on 2026-12-11 without an
  error or a body of code; not in a script, since those projects are not in this repository.
