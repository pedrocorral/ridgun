---
id: TS-VM-002
title: The filesystem, process and user builtins act without a shell and answer with 0, a value or a negative errno
level: functional
covers: [FR-VM-002, FR-COMP-007]
status: automated
automated_in:
  - tests/cases/files/a_folder_with_no_right_to_write_is_made_under_parents_that_are_missing.ridgun
  - tests/cases/files/a_program_that_goes_from_folder_to_folder_writes_where_it_is.ridgun
  - tests/cases/runtime/a_number_past_32_bits_names_no_program_and_no_file.ridgun
  - tests/cases/runtime/an_empty_folder_in_the_path_is_the_working_one.ridgun
  - tests/cases/runtime/who_a_program_is_does_not_change_beside_another_thread.ridgun
  - tests/cases/files/a_folder_is_made_where_none_stands_and_not_over_a_file.ridgun
  - tests/cases/runtime/a_text_with_a_zero_byte_names_no_program_and_no_file.ridgun
  - tests/cases/files/remove_file_dir_and_rename_path_return_errno.ridgun
  - tests/cases/files/sys_mkdir_makes_the_parent_folders.ridgun
  - tests/cases/functions/syscall_variadic_padding_and_agent_dce.ridgun
  - tests/cases/runtime/execve_passes_the_whole_argv.ridgun
  - tests/cases/runtime/processes_exec_wait_pipe_kill_and_chmod.ridgun
  - tests/cases/runtime/sys_exit_code.ridgun
  - tests/cases/runtime/sys_hasenv_tells_an_empty_variable_from_an_unset_one.ridgun
  - tests/runtime/run-hasenv.sh
  - tests/cases/runtime/users_groups_shell_and_ids.ridgun
  - tests/cases/files/an_error_of_a_path_has_one_number_on_every_target.ridgun
---
# TS-VM-002 — POSIX filesystem, process and user builtins

## Preconditions / fixtures
- The compiler under test: `bin/ridgunc` (or `RIDGUNC=<path>`).
- Run the cases with `sh tests/run-groups.sh files runtime`. Each case is built and run with the LLVM back end and with the pure x86-64 encoder.
- A Linux system with `/bin/sh`, `/bin/true`, `/usr/bin/printf`, `/proc`, and the files `/etc/passwd` and `/etc/group` with a user `root` of uid 0.
- A folder the test may write in: the cases make and remove their own files and folders.
- The cases need no privilege: `sys setresuid` and `sys setresgid` are called with the ids the process already has.
- These cases were not checked on WebAssembly for this document; the builtins need processes and a filesystem.

## Steps / inputs
| Test file | What it checks |
|---|---|
| `tests/cases/files/remove_file_dir_and_rename_path_return_errno.ridgun` | `rename path` renames and replaces a target. `remove dir` of a folder with a file gives `-39`. `remove file` and `remove dir` give `0`, then `-2` for the missing path. The folder is empty at the end. |
| `tests/cases/files/sys_mkdir_makes_the_parent_folders.ridgun` | `sys mkdir "a/b/c" mode` makes the missing parent folders and gives `0`; it gives `0` again when the folder is there. |
| `tests/cases/runtime/processes_exec_wait_pipe_kill_and_chmod.ridgun` | `sys exec` runs a program without a shell and gives its exit code: the status byte, `0` when a signal killed it, `127` when it cannot start. An argument `a b;c $HOME *` arrives unchanged. A name without `/` is found in `PATH`. The environment is ours, plus `sys setenv`, plus the given list. `sys pipe`, `sys waitpid`, `sys kill`, `sys terminate` and `sys chmod` answer as documented, with `-errno` for failures. |
| `tests/cases/runtime/execve_passes_the_whole_argv.ridgun` | `sys execve` of a missing program gives `-2`. `sys execve` of `/bin/sh` replaces the process; `argv[0]` is the one given (`mysh`), the other arguments and the given environment arrive. |
| `tests/cases/runtime/users_groups_shell_and_ids.ridgun` | `sys username 0` is `root`. `sys lookup uid gid` gives `(0, 0)` for `root` and `(-1, -1)` for an unknown name. `sys user groups` of an unknown name is `[]`. `sys getuid` and `sys getgid` answer. `sys setresuid` and `sys setresgid` with our own ids give `0`. `shell exec` gives the status byte of `/bin/sh -c`, with the environment set by `sys setenv`. |

## Expected results (map to acceptance criteria)
- FR-VM-002 AC1 → not proven by an automated test of this TS. `remove_file_dir_and_rename_path_return_errno.ridgun` calls `list dir` once, on an empty folder; no case of this TS calls `file lstat`.
- FR-VM-002 AC2 → `tests/cases/runtime/sys_exit_code.ridgun`: `sys exit 3` ends the program with status 3 and runs nothing after it. The criterion names the status 1; the case uses 3.
- FR-VM-002 AC3 → `processes_exec_wait_pipe_kill_and_chmod.ridgun` (`sys exec`: an argument with spaces and shell characters is printed unchanged), `execve_passes_the_whole_argv.ridgun` (`sys execve`: the whole argument vector). Partly for `sys execve`: its arguments in the case hold a shell script given to `/bin/sh` on purpose; no argument with shell characters is shown to arrive unchanged at a program that is not a shell.
- FR-VM-002 AC4 → `remove_file_dir_and_rename_path_return_errno.ridgun`.
- FR-COMP-007 AC-1 → not proven by an automated test of this TS; see TS-COMP-005 (`src/test/ridgun/test lib and plugins.ridgun`).
- FR-COMP-007 AC-2 → partly: `processes_exec_wait_pipe_kill_and_chmod.ridgun` proves `sys kill` and `sys terminate` on a child process. The other primitives of the criterion (`sys os`, `sys arch`, `sys open`, `sys read fd`, `sys write fd`, `sys poll`, `sys call`, the deadline functions) are not proven here; see TS-COMP-005.
- FR-COMP-007 AC-3 → not proven by an automated test of this TS; see TS-COMP-005 (`src/test/ridgun/test lib and plugins.ridgun`). `tests/cases/net/tcp_errors_and_options.ridgun` (TS-VM-003) proves one use of a `with timeout` block.
- FR-COMP-007 AC-4 → not proven by an automated test of this TS; `src/test/ridgun/test lib and plugins.ridgun` is the suite the requirement names, and it carries the marker of TS-COMP-005.
- FR-COMP-007 AC-5 → not proven by an automated test of this TS; `tests/cases/names/user_function_shadows_builtin_of_same_name.ridgun` (TS-COMP-005) proves it.
- beyond the criteria → the cases prove behaviour of the "Functional Specification" of FR-VM-002 that no criterion states: `sys mkdir` makes parent folders (`sys_mkdir_makes_the_parent_folders.ridgun`); the exit codes of `sys exec` (signal, 127, `PATH`, environment), `sys pipe`, `sys waitpid`, `sys chmod` (`processes_exec_wait_pipe_kill_and_chmod.ridgun`); `sys execve` gives `-errno` for a missing program (`execve_passes_the_whole_argv.ridgun`); the user and group builtins of section 3 and `shell exec` (`users_groups_shell_and_ids.ridgun`).

Not proven by an automated test of this TS (builtins of the Statement that no case calls): `file lstat`, `sys chdir`, `sys getcwd`, `sys setgroups`, `sys read pass`.

- beyond the criteria → the files of users, groups, hosts and servers of names are read whole, however long: `tests/runtime/run-system-files.sh`, at three sizes, the last over 1 MiB.

## Not covered here (to avoid duplication)
- see TS-VM-003 for TCP sockets (FR-VM-003).
- see TS-COMP-022 for file and descriptor I/O on `Tensor[U8]` and `sys call` buffers.
- see TS-COMP-005 for a user function that takes the name of a builtin (`remove file`, `rename path`; FR-COMP-007 AC-5).
- Reading and writing whole files is FR-VM-001: see TS-VM-001 (`tests/cases/files/write_then_read_bytes.ridgun`).
- The Windows layer and ARM64 are not run by these cases.

## Tests that got the marker on 2026-11-25
These files proved a criterion of this TS, or a point of its requirement, and carried no marker. They carry `@tests TS-VM-002` now and are in `automated_in`. What each one proves, as it was written when the list was made:

- `tests/cases/runtime/sys_exit_code.ridgun` → FR-VM-002 AC2 (`sys exit n` ends the program with status n and runs nothing after it).
- `tests/cases/functions/syscall_variadic_padding_and_agent_dce.ridgun` → FR-COMP-007 AC-2, partly (`sys call` with 1 to 7 arguments). Its source line also names FR-COMP-009.

## sys hasenv (1.1.14)
- FR-VM-002 AC5 → `tests/runtime/run-hasenv.sh`: the program started with `TZ` set, empty and unset, on x86_64-linux and x86_64-elf (context, targets); `tests/cases/runtime/sys_hasenv_tells_an_empty_variable_from_an_unset_one.ridgun`: `sys setenv` with an empty and a full value, a variable nobody set, and `sys getenv` next to it (result, neighbours), on every back end. Not covered: wasm32 started with a variable from outside (the case runner sets none).
