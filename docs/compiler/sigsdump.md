# src/main/ridgun/lib/front/meaning/sigsdump.ridgun: function reference

The printer of stage 3d (01 §7, T1; 1.1.68.68), for `ridgunc dump --stage 3d` (driver/dumps, `signatures dump`): one line a row that has a signature, `#<n> <template>: <sig>`, then ` of <type>` for a constructor or a field and ` member` for a member of a union; `tests/runtime/run-dump.sh` checks it.

| Function or type | Line | What it does | Notes |
|---|---|---|---|
| `printed signatures` | 22 | The signature of each row of the sources, one a line, in the order of the rows. |  |
| `printed choices` | 25 | The choices of a call as the dump of stage 3d prints them. | |
| `printed signature` | 33 | One row: `#k <template>: <sig>`, its owner, and `member` for a member of a union. |  |
| `type word` | 37 | A type symbol by its template: `Maybe`; `[]`, the type of lists. |  |
| `owner said` | 42 | ` of <type>` for a constructor or a field. |  |
| `member said` | 47 | ` member` for a member of a union. |  |
