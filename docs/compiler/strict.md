# src/main/ridgun/lib/front/check/strict.ridgun: function reference

Brought up to the source of ridgunc 1.1.68.59 on 2026-12-14 (08 step 1h, TASK-0185).

The checks of `--strict` over what a file writes (04, "What the tools read": `--strict` is a set of checks over S). They read the signatures of S, every kind (`fn`, `op`, `arch`, `idem`, and a signature written without a kind word), and give a `Diag` at the span of what each says, held by the function as the program writes its name (`name text` of `front/read/surface`). `check strict program` (typecheck.md, 1.1.68.156) takes S of each file no library brought as stage 3a read it, and gives these to the old printer (`old error of diag`); the checks of the bodies and the dropped values read the functions of those files in the program A2 gives from N (ASSUMPTIONS A39), as the checker does until step 3 of 08. A call written with `_` names nothing in stage 4, in every mode: its check of `--strict` is gone.

Up to 1.1.68.58 the same rules were read from the tokens of every file by a scanner of headers of its own (`check strict hdr tokens` and eleven functions of typecheck), for `fn ::` and `op ::` only, with no place and the name in the spelling of the compiler (`'last_pair'`); a second rule (`strict bare decl err`) said a `_` of the names the scanner had not seen. One rule over S replaces both (STONE law 7).

| Function | Line | What it does | Notes |
|---|---|---|---|
| `item signature diags` | 20 | The diagnostics of the signatures among the items of a file; every other kind of item gives none. | One pass over the items. |
| `signature diags` | 31 | The diagnostics of one signature: its name (`name of`, `name text`), the words of its name, its results. | |
| `fault at` | 36 | An error of kind `ErrType` at a span, held by `function '<name>'`. | |
| `underscore diags` | 40 | Each word of the name written with `_`, at the word: "strict mode: '_' is forbidden in fn/op declaration …" (ADR-0033 rule 5: the words of a name are told apart by spaces). | Every word, not the first alone. |
| `result diags` | 54 | One group of parentheses with something inside, alone (`=> (Box Int)`): "the output of … is written in parentheses"; a first result that is a tuple with commas (`=> (Int, Int)`, `=> (Int, Int) Int`): "tuple output in …". `=> ()` is the type `()`; a tuple after the first type (`=> Maybe (K, V)`) is an argument or a value of its own, which stage 3 tells. | The results of S are types side by side (ASSUMPTIONS A16). |

Tests: src/test/ridgun/test strict.ridgun (e1–e9), tests/runtime/run-strict.sh (both targets, the compiler under `check --strict`, the growth over n lines); tests/cases/strict.
