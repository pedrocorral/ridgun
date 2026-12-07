---
id: FR-VM-002
title: Native POSIX Filesystem, Process, and Security Built-ins
status: implemented
priority: must
created: 2026-10-17
updated: 2026-10-17
depends_on: [FR-VM-001]
verified_by: [TS-VM-002]
related: [ADR-0008]
---
# FR-VM-002 — Native POSIX Filesystem, Process, and Security Built-ins

## Statement
The `ridgunc` runtime SHALL provide direct OS/POSIX built-in functions for filesystem inspection (`list_dir`, `file_lstat`, `sys_mkdir`, `sys_chmod`), process and environment management (`sys_exec`, `sys_chdir`, `sys_getcwd`, `sys_getenv`, `sys_setenv`, `sys_exit`), and privilege separation (`sys_getuid`, `sys_getgid`, `sys_username`, `sys_user_groups`, `sys_lookup_uid_gid`, `sys_setresgid`, `sys_setgroups`, `sys_setresuid`, `sys_execve`, `sys_read_pass`) without invoking `/bin/sh`.

## Functional Specification

### 1. Filesystem & Hierarchy Built-ins (for `ls`, `find`, `mtree`)
- **`list_dir : String => [String]`**: Returns sorted entry names in directory `path` (excluding `.` and `..`, or raw entries via `std::fs::read_dir`).
- **`file_lstat : String => (Bool, String, Int, Int, Int, String, String, Int, String)`**:
  - Inspects `path` via `lstat(2)` (not following symlinks) and returns `(exists, kind, mode, nlink, size, owner, group, mtime, symlink_target)` where `kind` is `"file"`, `"dir"`, `"link"`, `"fifo"`, `"sock"`, `"block"`, or `"char"`, and `mode` is the octal permission bits (`0o7777`).
- **`sha256_file`**: removed in 1.0.56; `sha256 file` is a function of the crypto library (FR-COMP-034 AC-5).
- **`sys_mkdir : String Int => Int`**: Creates directory `path` with mode `mode`, returning `0` on success.
- **`sys_chmod : String Int => Int`**: Sets permissions on `path` to `mode`, returning `0` on success.
- **`remove_file : String => Int`**: Removes the file (or link) `path`, returning `0` or `-errno` (`unlinkat(2)`). It does not remove a folder.
- **`remove_dir : String => Int`**: Removes the empty folder `path`, returning `0` or `-errno` (`-39`, `ENOTEMPTY`, when it holds anything).
- **`rename_path : String String => Int`**: Renames `from` to `to`, replacing `to` when it exists, returning `0` or `-errno` (`renameat(2)`).
- These three are in the shared runtime extension (ids 122-124), like `sys_execve`. Their names are not `sys_unlink` / `sys_rmdir` / `sys_rename`: the `posix` library already defines those (returning `Bool`), and a builtin takes precedence over a user function of the same name. The x86-64 and LLVM backends and the Windows layer have them; ARM64 does not have the extension yet (FR-COMP-022). Programs use them instead of `rm`, `rmdir` and `mv` through a shell, or Linux system call numbers through `sys_call`.

### 2. Process & Environment Built-ins (for `apply`, `make`, `sh`)
- **`sys_exec : String [String] [String] => Int`**: Spawns executable `prog` directly (`Command::new(prog).args(args)`) without `/bin/sh` and returns its exit status code.
- **`sys_chdir : String => Int`**: Changes the current working directory of the running process (`std::env::set_current_dir`).
- **`sys_getcwd : => String`**: Returns the current working directory path.
- **`sys_getenv : String => String`**: Returns the value of environment variable `key` (or `""` if unset).
- **`sys_hasenv : String => Bool`** (1.1.14): `True` when the environment variable `key` is set, also when its value is empty; `False` when it is not set. `sys_getenv` gives `""` in both cases, so a program could not tell `TZ=""` (UTC for glibc) from an unset `TZ` (the zone of `/etc/localtime`); the libs team found it on 2026-12-07. Not chosen: `sys_getenv` giving a `Maybe String` (every caller of `sys_getenv` would change), and an empty text read as unset (it is not: POSIX keeps the two apart).
- **`sys_setenv : String String => Int`**: Sets environment variable `key = val` in the current process.
- **`sys_exit : Int => ()`**: Terminates the current process immediately with exit code `code` (`std::process::exit(code)`).

### 3. Security & Privilege Built-ins (for OpenBSD `doas`)
- **`sys_getuid : => Int`** and **`sys_getgid : => Int`**: Return real UID and GID of the calling process.
- **`sys_username : Int => String`**: Resolves a numeric UID to its username from `/etc/passwd`.
- **`sys_user_groups : String => [String]`**: Returns all group names to which `username` belongs (`/etc/passwd` primary GID + `/etc/group` supplementary memberships).
- **`sys_lookup_uid_gid : String => (Int, Int)`**: Resolves `username` to `(uid, gid)` (or `(-1, -1)` if not found).
- **`sys_setresgid : Int => Int`**, **`sys_setgroups : [Int] => Int`**, **`sys_setresuid : Int => Int`**: Drop or switch group and user credentials directly via libc/Linux syscalls.
- **`sys_execve : String [String] [String] => Int`**: Replaces the current process image with `execve(2)`: `prog` is the file to run, `argv` is the complete argument vector, `argv[0]` included (`sys execve "/bin/ls" ["ls", "-l"] env`), and `envp` is the explicit sanitized environment (`KEY=VAL` list); **never** invokes `/bin/sh`. It returns only on failure, with `-errno` (since 0.9.50; before, `prog` was always inserted as `argv[0]`).
- **`sys_read_pass : String => String`**: Prints `prompt` to `/dev/tty` with terminal echo disabled (`termios`), reads one line, restores terminal state, and returns the password string.

## Acceptance Criteria
- AC1: `list_dir` and `file_lstat` inspect directories, permissions, sizes, timestamps, and symlinks without spawning a shell.
- AC2: `sys_exit 1` terminates the Ridgun binary with OS exit code `1`.
- AC3: `sys_exec` and `sys_execve` execute target binaries directly with argument vectors containing spaces or shell metacharacters without shell interpretation.
- AC4: `remove_file`, `remove_dir` and `rename_path` remove a file, remove an empty folder and rename (replacing the target) with `0`, and return `-2` for a missing path and `-39` for `remove_dir` of a folder with files (`tests/cases/files/remove_file_dir_and_rename_path_return_errno.ridgun`).
- AC5: `sys_hasenv "TZ"` is `True` with `TZ=Europe/Madrid` and with `TZ=` (empty), and `False` with `TZ` unset; `sys_getenv "TZ"` gives `""` for the last two (`tests/runtime/run-hasenv.sh`, `tests/cases/runtime/sys_hasenv_tells_an_empty_variable_from_an_unset_one.ridgun`).
