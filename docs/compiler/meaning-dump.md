# src/main/ridgun/lib/front/meaning/dump.ridgun: function reference

Written with the source of ridgunc 1.1.68.60 on 2026-12-14 (08 step 2a, TASK-0186).

N in a short form: the dump of stage 4 (01 §7, T1), complete. A node is `(<form> <parts>)^<number>@<from>-<to>`; a symbol its template and number; the symbols a name shares in `< | >`; a local `l3`. One pass: the pieces gathered, the last first, and joined once; each list walked by a function of its own, with no lambda. `ridgunc dump --stage 4` comes with the reader (08 step 2g).

| Function | Line | What it does | Notes |
|---|---|---|---|
| `dump n` | 22 | A function: `fn <symbol> (<params>) locals <n> = <body>`. | Linear in the size of the tree. |
| `local texts` | 25 | The parameters as `l<k>`. |  |
| `dn` | 30 | A node: its form, its parts, its number and its place. |  |
| `dk` | 33 | Each kind of N as its form and parts. | Names every kind. |
| `daxes` | 61 | Each axis after a space: the value it is taken at, or `(kept` with its letter (`along k`) and its range (`range a b`), each when it has one, and `)`. | ASSUMPTIONS A100 |
| `dletter` | 66 | The letter of a kept axis, when it has one. |  |
| `drange` | 70 | The range of a kept axis, when it has one. |  |
| `dns` | 75 | Each node of a list after a space. |  |
| `darms` | 79 | Each arm: `(arm <patterns> if <condition> => <result>)`. |  |
| `dcond` | 83 | The condition of an arm, when it has one. |  |
| `dbinds` | 87 | Each `||` line: `<pattern> = <value>; `. |  |
| `dfields` | 91 | Each field: ` <field> = <value>`. |  |
| `dps` | 96 | Each pattern after a space. |  |
| `dp` | 100 | One pattern. | Names every kind of pattern. |
| `literal text` | 112 | A literal: a number as written, a raw text in `'`, a text in `"`. |  |
| `callee text` | 118 | A callee: its symbol, or the symbols it shares in `< | >`. |  |
| `field text` | 122 | A field the same way. |  |
| `sym texts` | 126 | The symbols as texts, in order. |  |
| `row text` | 133 | A symbol as the dumps print it: the template of its row and its number (`add _ to _#12`); `#12` for a symbol with no row, which the verifier says. | Two symbols of one spelling print apart; the rows of 3b, the one table (1.1.68.95). |
| `tensor form text` | 139 | The form of a tensor: a literal with its tensor and dimensions (`literal Tensor[2 * 2]`), its values after it; zeros with the tensor and its element as written, its sizes after it. | 1.1.68.102 |

Tests: src/test/ridgun/test core.ridgun (dump checks), tests/runtime/run-core.sh (the dump of a chain of n lets: linear).
