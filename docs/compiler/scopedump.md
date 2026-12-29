# src/main/ridgun/lib/front/meaning/scopedump.ridgun: function reference

The printer of stage 3c (01 §7, T1; 1.1.68.67), for `ridgunc dump --stage 3c` (driver/dumps, `scopes dump`); `tests/runtime/run-dump.sh` checks it.

| Function or type | Line | What it does | Notes |
|---|---|---|---|
| `printed scopes` | 21 | The scope of each section, one a line. |  |
| `printed scope` | 24 | One scope: its tiers in their order, then its words. |  |
| `printed tier` | 30 | The modules of one tier, by their numbers. |  |
| `pair tier` | 33 | The tier of a pair. |  |
| `pair module` | 36 | The module of a pair. |  |
| `printed word` | 39 | A word and the module it names. |  |
