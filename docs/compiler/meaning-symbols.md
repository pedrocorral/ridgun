# src/main/ridgun/lib/front/meaning/symbols.ridgun: function reference

Written with the source of ridgunc 1.1.68.60 on 2026-12-14 (08 step 2a, TASK-0186).

The kinds, templates, bodies and facts of a declaration (03 §2), which the rows of stage 3b hold (`Decl`, front/meaning/declare; ASSUMPTIONS A48). The table itself is `Rows`: 1.1.68.95 deleted `Symbols` and `SymInfo`, which only the verifier and the dump of N still read, so stage 4 and its tools read one table (STONE law 3).

| Function | Line | What it does | Notes |
|---|---|---|---|
| `no attrs` | 37 | The facts of a declaration that says none. |  |
| `template as text` | 41 | A template as written in a signature, a hole as `_`: `add _ to _`. |  |
| `slot texts` | 44 | The slots as texts, in order: a word, `_` for a hole, `_...` for a hole that takes the rest. | 1.1.68.79: `Rest` |

Tests: src/test/ridgun/test core.ridgun (the checks of the rows), tests/runtime/run-core.sh.
