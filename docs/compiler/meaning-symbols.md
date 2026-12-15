# src/main/ridgun/lib/front/meaning/symbols.ridgun: function reference

Written with the source of ridgunc 1.1.68.60 on 2026-12-14 (08 step 2a, TASK-0186).

The one table of everything that has a declaration (03 §2), the built-ins included as its first rows (ADR-0033, 08 step 2c). A symbol is the number of its row; a fact about a declaration is a field of its row (`Attrs`). The table is a level tree by number (`KeyMap Int SymInfo`, 03 §1: FR-COMP-044 `Loci` is a draft). The kinds, bodies and the constructors of a callee have a prefix of their type (`IsFn`, `BodySource`) where the names of 03 are already constructors of the old tree (ASSUMPTIONS A42).

| Function | Line | What it does | Notes |
|---|---|---|---|
| `no attrs` | 44 | The facts of a declaration that says none. |  |
| `no symbols` | 47 | The empty table; its first row is 0. |  |
| `next sym` | 51 | The number the next row gets. |  |
| `add symbol` | 55 | The table with one more row at `next sym`. | A search in the level tree: log n. |
| `symbol of` | 60 | The row of a symbol, `Nothing` past the table. | A symbol with no row is a fault of the stage that holds it, said by the caller (01 rule 5). |
| `symbol count` | 63 | How many rows. |  |
| `template as text` | 67 | A template as written in a signature, a hole as `_`: `add _ to _`. |  |
| `slot texts` | 70 | The slots as texts, in order: a word, `_` for a hole, `_...` for a hole that takes the rest. | 1.1.68.79: `Rest` |
| `symbol text` | 77 | A symbol as the dumps print it: its template and its number (`add _ to _#12`); `#12` for a symbol with no row. | Two symbols of one spelling print apart. |

Tests: src/test/ridgun/test core.ridgun (symbols checks), tests/runtime/run-core.sh.
