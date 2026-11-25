---
id: TS-TOOL-003
title: Tasks declared in build.ridgun and in plugins run as stable commands, an executable plugin is built and run, and stable lists them
level: functional
covers: [FR-TOOL-003]
status: automated
automated_in:
  - src/test/ridgun/test lib and plugins.ridgun
---
# TS-TOOL-003 — Custom tasks and plugins of `stable`

FR-TOOL-003 writes its criteria as AC1 to AC3.

## Preconditions / fixtures
- `bin/stable` and `bin/ridgunc` (the suite takes `target/stable_candidate` and `target/ridgunc_candidate` first when they exist).
- `test lib and plugins.ridgun` is a program of `src/test/ridgun/`; `bin/stable test` builds and runs it from the repository root. It writes three projects under `target/test_lib_work/`: `web_proj` (tasks `serve` and `db migrate`, `plugins = ["router"]`, `plugins/router.ridgun` with a task `routes`, `plugins/codegen.ridgun` with a `main`), `disambig_proj` (tasks `db`, `db migrate`, `db migrate rollback`, and `.stable/plugins/hidden_plug.ridgun`), `multi_app`.
- The command of a task goes to the shell, so a shell is needed.

## Steps / inputs
| Test file | What it checks |
|---|---|
| `src/test/ridgun/test lib and plugins.ridgun` | Section 5: `stable serve` and `stable db migrate` end with 0 and their commands write `SERVE_OK` and `MIGRATE_OK`. `stable routes` runs the task of the plugin `router` (`ROUTES_OK`). `stable codegen` builds and runs `plugins/codegen.ridgun` (`EXEC_PLUGIN_OK`). `stable tasks` lists `db migrate` and `routes`; `stable plugins` lists `plugins/router.ridgun` and `plugins/codegen.ridgun`; `stable info` shows the project; an unknown command ends with 1 and `Unknown command: 'nonexistent_cmd'`. Section 6a: `stable db`, `stable db migrate` and `stable db migrate rollback --step=2` each run the task with the most words that match, and `--step=2` reaches the command; `stable secret deploy` runs a task of `.stable/plugins/hidden_plug.ridgun`. Section 6f: a session on standard input with `info`, `reload`, `tasks`, `exit` ends with 0. |

## Expected results (map to acceptance criteria)
- FR-TOOL-003 AC1 → `test lib and plugins.ridgun` (a task of one word and tasks of two and three words run; extra arguments are passed on; `stable tasks` lists them).
- FR-TOOL-003 AC2 → `test lib and plugins.ridgun` (a plugin named in `plugins` and a plugin found in `plugins/` without being named, `codegen`; a plugin of `.stable/plugins/`; `stable plugins` lists the two of `web_proj`). The list of `stable plugins` is not checked for the tasks each plugin gives, and `disambig_proj` is not asked for its plugins.
- FR-TOOL-003 AC3 → `test lib and plugins.ridgun` (`stable routes`, `stable serve`, `stable codegen` from start to end).

## Not covered here (to avoid duplication)
- Point 2, the places `src/main/ridgun/plugins/<ext>.ridgun` and `.stable/deps/<ext>/plugin.ridgun`, and the cache file `target/.stable_plugin_<ext>_bin`: no test.
- An executable plugin with a subcommand and arguments (`stable <plugin> <subcommand> [args...]`): the suite runs `stable codegen` with no argument.
- Point 3 (the types `StableConfig` and `StableTask`, extension with `expand type`): no test.
- A task run from the interactive prompt: the session of section 6f lists the tasks and runs none.
- see TS-TOOL-002 for the built-in commands and TS-TOOL-001 for `stable format`.
