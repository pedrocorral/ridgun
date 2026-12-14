# src/main/ridgun/lib/front/meaning/scopedump.ridgun: function reference

The printer of stage 3c (01 §7, T1; 1.1.68.67), for `ridgunc dump --stage 3c` (driver/dumps, `scopes dump`); `tests/runtime/run-dump.sh` checks it.

| Function or type | Line | What it does | Notes |
|---|---|---|---|
| `printed scopes` | 19 | The scope of each section, one a line. |  |
| `printed scope` | 22 | One scope: its tiers in their order, then its words. |  |
| `printed tier` | 28 | The modules of one tier, by their numbers. |  |
| `pair tier` | 31 | The tier of a pair. |  |
| `pair module` | 34 | The module of a pair. |  |
| `printed word` | 37 | A word and the module it names. |  |
