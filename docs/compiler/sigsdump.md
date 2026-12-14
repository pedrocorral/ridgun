# src/main/ridgun/lib/front/meaning/sigsdump.ridgun: function reference

The printer of stage 3d (01 §7, T1; 1.1.68.68), for `ridgunc dump --stage 3d` (driver/dumps, `signatures dump`): one line a row that has a signature, `#<n> <template>: <sig>`, then ` of <type>` for a constructor or a field and ` member` for a member of a union; `tests/runtime/run-dump.sh` checks it.

| Function or type | Line | What it does | Notes |
|---|---|---|---|
| `printed signatures` | 21 | The signature of each row of the sources, one a line, in the order of the rows. |  |
| `printed signature` | 24 | One row: `#k <template>: <sig>`, its owner, and `member` for a member of a union. |  |
| `type word` | 28 | A type symbol by its template: `Maybe`; `[]`, the type of lists. |  |
| `owner said` | 33 | ` of <type>` for a constructor or a field. |  |
| `member said` | 38 | ` member` for a member of a union. |  |
