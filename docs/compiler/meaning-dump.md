# src/main/ridgun/lib/front/meaning/dump.ridgun: function reference

Written with the source of ridgunc 1.1.68.60 on 2026-12-14 (08 step 2a, TASK-0186).

N in a short form: the dump of stage 4 (01 §7, T1), complete. A node is `(<form> <parts>)^<number>@<from>-<to>`; a symbol its template and number; the symbols a name shares in `< | >`; a local `l3`. One pass: the pieces gathered, the last first, and joined once; each list walked by a function of its own, with no lambda. `ridgunc dump --stage 4` comes with the reader (08 step 2g).

| Function | Line | What it does | Notes |
|---|---|---|---|
| `function text` | 23 | A function: `fn <symbol> (<params>) locals <n> = <body>`. | Linear in the size of the tree. |
| `local texts` | 26 | The parameters as `l<k>`. |  |
| `dn` | 31 | A node: its form, its parts, its number and its place. |  |
| `dk` | 34 | Each kind of N as its form and parts. | Names every kind. |
| `held word` | 65 | The word of what a question asks of its locals. | 1.1.68.165 |
| `letters word` | 69 | — |  |
| `daxes` | 74 | Each axis after a space: the value it is taken at, or `(kept` with how it goes (`along`, `whole`, `runs i`) and its range (`range a b`) when it has one, and `)`. |
| `going word` | 80 | — |
| `lettered word` | 87 | A letter of a place in parentheses: `i`, or `i=` when it is given with `=`. |  |
| `drange` | 92 | The range of a kept axis, when it has one. |  |
| `dns` | 97 | Each node of a list after a space. |  |
| `darms` | 101 | Each arm: `(arm <patterns> if <condition> => <result>)`. |  |
| `dways` | 106 | The ways to take an arm, `or` between two. | 1.1.68.169 |
| `dcond` | 111 | The condition of an arm, when it has one. |  |
| `dbinds` | 115 | Each `||` line: `<pattern> = <value>; `. |  |
| `dfields` | 119 | Each field: ` <field> = <value>`. |  |
| `dps` | 124 | Each pattern after a space. |  |
| `dp` | 128 | One pattern. | Names every kind of pattern. |
| `literal text` | 140 | A literal: a number as written, a raw text in `'`, a text in `"`. |  |
| `callee text` | 147 | A callee: its symbol, or the symbols it shares in `< | >`. |  |
| `field text` | 151 | A field the same way. |  |
| `sym texts` | 155 | The symbols as texts, in order. |  |
| `row text` | 162 | A symbol as the dumps print it: the spelling of its row (`row spelling`) and its number (`add _ to _#12`); `#12` for a symbol with no row, which the verifier says. | Two symbols of one spelling print apart; the rows of 3b, the one table (1.1.68.95).; 1.1.68.105: a row with no words prints the spelling the registry writes |
| `row spelling` | 169 | The spelling of a row in the dumps: its template; a row no name reaches has none, and prints the spelling the registry writes (`text_join`). | 1.1.68.105 |
| `written row name` | 175 | The name a row is written with in the registry (`written name`), else its spelling: the one home of this rule, read by the table of entries and by the lack check (E407). |  |
| `tensor form text` | 181 | The form of a tensor: a literal with its tensor and dimensions (`literal Tensor[2 * 2]`), its values after it; zeros with the tensor and its element as written, its sizes after it; filled the same, its value and sizes after it (1.1.68.127). | 1.1.68.102 |

Tests: src/test/ridgun/test core.ridgun (dump checks), tests/runtime/run-core.sh (the dump of a chain of n lets: linear).
