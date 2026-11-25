# tests/functional/unit/ — test specifications

| Path | What | Read when |
|---|---|---|
| `TS-UNIT-001-unknown-constructor-and-pipe-into-a-local.md` | An unknown constructor in a pattern is a build error (RG-106); `expr -> name` binds a local when a record field has the same name. Despite its id, its tests are acceptance cases | Changing constructor patterns in the type checker, or how `->` binds a name |
