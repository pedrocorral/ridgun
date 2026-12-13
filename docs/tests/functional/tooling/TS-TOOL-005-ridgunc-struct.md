---
id: TS-TOOL-005
title: ridgunc struct prints the expected order of definition, writes nothing, and its output builds
level: functional
covers: [FR-TOOL-005]
status: automated
automated_in:
  - tests/runtime/run-struct.sh
---
# TS-TOOL-005 — `ridgunc struct`

## Preconditions / fixtures
- `bin/ridgunc`, or the compiler named by `RIDGUNC`.
- `sh tests/runtime/run-struct.sh` from the repository root. The fixtures are written by the
  script into a temporary folder under `~/.cache/ridgun-tests`.

## Steps / inputs
| Part | Input | What it checks |
|---|---|---|
| result | `order.ridgun`: a head of two comment lines, a `type`, `main` calling `total` and `describe`; `total` calls `step` and `helper`; `describe` calls `helper`; `step` calls `sum ints` and, inside `(x => …)`, `leaf`; `helper` calls `leaf`; `is even` and `is odd` call each other and nothing calls them; a comment above `total`; a comment after the last line | The output is the expected text: head, `type`, `leaf`, `helper` (shared by both branches of `main`: before the first branch), `sum ints`, `step`, the comment and `total`, `describe`, `main`, `is odd`, `is even` (the cycle no root reaches, last), the comment of the tail. The file has the same bytes after the run. |
| result | `src/main/ridgun/ridgunc/main.ridgun` | `is ridgunc script` before `strip script prefix` before `strip runner args` (FR-TOOL-005 AC1). |
| errors | a `module ::` after a function; two `module ::` lines; a file that is not there; no file | Status 1 and a message each; no code printed; the file with `module ::` unchanged. |
| context (1.1.16) | `mods/shapes/area.ridgun`: a comment, `module :: shapes`, `area` calling `side` defined below it; `mods/app.ridgun` imports `shapes.area` | The output has `module :: shapes` above both functions and `side` before `area` (the names of a module file are found). The program built with the ordered file prints `16`, as with the file as written. |
| result of `--part` (1.1.16) | `part.ridgun`: `p a` calls `h` and `x`; `main` calls `p a`, `x` and `say`; `say` names `p a` in a comment and a text | `part p: 2 functions, 4 lines, 1 joined as helpers`; `  p a <- main`; `x` among the uses from outside; `joined: h`; one call in, so the comment and the text are not calls; `--part "p a"` gives the same measures. |
| errors of `--part` (1.1.16) | `--part q` (no such function); `--part` alone | Status 1 and a message each. |
| speed of `--part` (1.1.16) | `src/main/ridgun/ridgunc/main.ridgun --part fuse` (the whole compiler) | Status 0, the lines `part fuse: …` and `interface: …`, at most 60 s (16 s measured on 2026-12-07). |
| targets | the output of `order.ridgun` | It builds for `x86_64-linux` (LLVM) and `x86_64-elf` (pure x86-64), and prints what `order.ridgun` prints (`18`, `circle 4`). |
| context | `app.ridgun` importing `helpers.ridgun` of its folder | The output has `import helpers` first, `quad` before `main`, and no function of `helpers.ridgun`. It builds with `--strict` and prints `20`. |
| neighbours | `near.ridgun`: a text in `'…'` over three lines with `fn :: fake => Int` at column 0; an `op ::` calling `add one`; `add one` declared twice | The output is the expected text: the text whole, both blocks of `add one` together and before the `op ::`, `main` last. |
| speed, memory | `src/main/ridgun/lib/front/read/rtree/parser.ridgun` (about 10 000 lines) | Status 0; the same non-blank lines in another order; at most 10 s; at most 1 GB of peak resident memory (VmHWM sampled every 50 ms). |

## Expected results (map to acceptance criteria)
- AC1 → result, `main.ridgun`.
- AC2 → result (`order.ridgun`) and errors (`module ::` after a function): the bytes of the file are compared.
- AC3 → result and neighbours: the expected texts put every function after the functions it uses, but in the cycle.
- AC4 → result: `leaf` and `helper` stand before the branch of `total`, not inside it.
- AC5 → speed (all the lines of `parser.ridgun`) and neighbours (the text over lines).
- AC6 → targets and context.
- AC7 → errors.
- AC8 → context (1.1.16).
- AC9, AC10 → result of `--part`.
- AC11 → errors of `--part`.

## Not covered here
- `arch ::` and `idem ::` blocks, `agent ::`, `global ::`, `@` lines: no fixture has them.
- That the output of a large file builds: checked by hand on 2026-11-30 (the compiler built from
  its own sources, each reordered by `struct`, built the compiler to the same bytes as the
  compiler built from the sources as written). It takes minutes; it is not in the script.
- The order of calls inside a pipeline (`a -> f -> g`): FR-TOOL-005 takes the order the parser
  holds; no fixture depends on it.
- The numbers of `--part` on the compiler (how many functions `fuse` has): they change with the
  code; the case checks that the report is made, and its time. The numbers against the one-off
  script of ADR-0026 were compared by hand on 2026-12-07: `fuse` 291 functions and an interface
  of 25 in both.
- A module of several files whose files call each other: each file is ordered on its own, and
  calls between the files are not edges (rule 3); no fixture has two files of one module.
