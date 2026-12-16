# src/main/ridgun/lib/front/meaning/dump.ridgun: function reference

Written with the source of ridgunc 1.1.68.60 on 2026-12-14 (08 step 2a, TASK-0186).

N in a short form: the dump of stage 4 (01 §7, T1), complete. A node is `(<form> <parts>)^<number>@<from>-<to>`; a symbol its template and number; the symbols a name shares in `< | >`; a local `l3`. One pass: the pieces gathered, the last first, and joined once; each list walked by a function of its own, with no lambda. `ridgunc dump --stage 4` comes with the reader (08 step 2g).

| Function | Line | What it does | Notes |
|---|---|---|---|
| `dump n` | 21 | A function: `fn <symbol> (<params>) locals <n> = <body>`. | Linear in the size of the tree. |
| `local texts` | 24 | The parameters as `l<k>`. |  |
| `dn` | 29 | A node: its form, its parts, its number and its place. |  |
| `dk` | 32 | Each kind of N as its form and parts. | Names every kind. |
| `daxes` | 60 | Each axis after a space: the value it is taken at, or `(kept` with its letter (`along k`) and its range (`range a b`), each when it has one, and `)`. | ASSUMPTIONS A100 |
| `dletter` | 65 | The letter of a kept axis, when it has one. |  |
| `drange` | 69 | The range of a kept axis, when it has one. |  |
| `dns` | 74 | Each node of a list after a space. |  |
| `darms` | 78 | Each arm: `(arm <patterns> if <condition> => <result>)`. |  |
| `dcond` | 82 | The condition of an arm, when it has one. |  |
| `dbinds` | 86 | Each `||` line: `<pattern> = <value>; `. |  |
| `dfields` | 90 | Each field: ` <field> = <value>`. |  |
| `dps` | 95 | Each pattern after a space. |  |
| `dp` | 99 | One pattern. | Names every kind of pattern. |
| `literal text` | 110 | A literal: a number as written, a raw text in `'`, a text in `"`. |  |
| `callee text` | 116 | A callee: its symbol, or the symbols it shares in `< | >`. |  |
| `field text` | 120 | A field the same way. |  |
| `sym texts` | 124 | The symbols as texts, in order. |  |
| `row text` | 131 | A symbol as the dumps print it: the template of its row and its number (`add _ to _#12`); `#12` for a symbol with no row, which the verifier says. | Two symbols of one spelling print apart; the rows of 3b, the one table (1.1.68.95). |
| `tensor form text` | 136 | The form of a tensor as a word. |  |

Tests: src/test/ridgun/test core.ridgun (dump checks), tests/runtime/run-core.sh (the dump of a chain of n lets: linear).
