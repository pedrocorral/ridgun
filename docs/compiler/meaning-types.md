# src/main/ridgun/lib/front/meaning/types.ridgun: function reference

Written with the source of ridgunc 1.1.68.60 on 2026-12-14 (08 step 2a, TASK-0186).

The types of the language as the compiler holds them (03 §3): `Type`, `Dim`, `Sig`, and their text. Since 1.1.68.68 `TTensor` holds the row of its tensor (`Tensor` or `Tensor_GPU`), its element and its dimensions (A71). A written type is read into a `Type` once, at stage 3 (08 step 2e); no stage holds a type as text. The file stands in front/meaning, not in front/check where 03 names it: stage 3 makes the types, and front/check is to its right in the line of the folders (02; ASSUMPTIONS A41).

| Function | Line | What it does | Notes |
|---|---|---|---|
| `inner types` | 26 | The types directly inside a type, in the order they are written: the `kids` of the walk of a type (03 §9). The dimensions of a tensor are no types; `sizes in` reads them. | |
| `is tensor type` | 37 | Whether a type is a tensor. | Here, the home of `Type`, since the solver (`values met`) and the typed tree both read it; it was in front/check/typed.ridgun. |
| `type as text` | 74 | A type as text, each symbol by the name the given function gives it; an argument with arguments in parentheses; `v0` a variable, `?3.1` and `?l2` the unknowns, `!` the error. | The text of the dumps and of the diagnostics of stage 5. |
| `arg text` | 92 | A type standing as an argument: in parentheses when it has arguments of its own. | Names every constructor (03 §9). |
| `arg texts` | 104 | The arguments as texts, in order. |  |
| `as texts` | 108 | The types as texts, in order. |  |
| `dim texts` | 112 | The dimensions of a tensor, each after ` * `. |  |
| `meta text` | 119 | An unknown: `?n.k`, or `?lk` for the type of a local. |  |
| `sig text` | 127 | A signature: the parameters side by side, a last one that takes the rest with `...`, then `=>` and the result. |  |
| `rest texts` | 134 | The parameter that takes the rest, as one text, or none. |  |

Tests: src/test/ridgun/test core.ridgun (types checks), tests/runtime/run-core.sh.
