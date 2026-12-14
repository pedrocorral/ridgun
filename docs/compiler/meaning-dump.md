# src/main/ridgun/lib/front/meaning/dump.ridgun: function reference

Written with the source of ridgunc 1.1.68.60 on 2026-12-14 (08 step 2a, TASK-0186).

N in a short form: the dump of stage 4 (01 §7, T1), complete. A node is `(<form> <parts>)^<number>@<from>-<to>`; a symbol its template and number; the symbols a name shares in `< | >`; a local `l3`. One pass: the pieces gathered, the last first, and joined once; each list walked by a function of its own, with no lambda. `ridgunc dump --stage 4` comes with the reader (08 step 2g).

| Function | Line | What it does | Notes |
|---|---|---|---|
| `dump n` | 20 | A function: `fn <symbol> (<params>) locals <n> = <body>`. | Linear in the size of the tree. |
| `local texts` | 23 | The parameters as `l<k>`. |  |
| `dn` | 28 | A node: its form, its parts, its number and its place. |  |
| `dk` | 31 | Each kind of N as its form and parts. | Names every kind. |
| `dns` | 56 | Each node of a list after a space. |  |
| `darms` | 60 | Each arm: `(arm <patterns> if <condition> => <result>)`. |  |
| `dcond` | 64 | The condition of an arm, when it has one. |  |
| `dbinds` | 68 | Each `||` line: `<pattern> = <value>; `. |  |
| `dfields` | 72 | Each field: ` <field> = <value>`. |  |
| `dps` | 77 | Each pattern after a space. |  |
| `dp` | 81 | One pattern. | Names every kind of pattern. |
| `literal text` | 92 | A literal: a number as written, a raw text in `'`, a text in `"`. |  |
| `callee text` | 98 | A callee: its symbol, or the symbols it shares in `< | >`. |  |
| `field text` | 102 | A field the same way. |  |
| `sym texts` | 106 | The symbols as texts, in order. |  |
| `tensor form text` | 110 | The form of a tensor as a word. |  |
| `scope kind text` | 117 | `timeout` or `region`. |  |

Tests: src/test/ridgun/test core.ridgun (dump checks), tests/runtime/run-core.sh (the dump of a chain of n lets: linear).
