# tests/functional/vm/ — test specifications

| Path | What | Read when |
|---|---|---|
| `TS-VM-002-posix-filesystem-process-and-user-builtins.md` | `remove file`, `remove dir`, `rename path`, `sys mkdir`, `sys exec`, `sys execve`, pipes, wait, kill, chmod, user and group builtins act without a shell and answer 0 or `-errno` | Changing a filesystem, process or user builtin of the runtime |
| `TS-VM-003-tcp-sockets.md` | The `net` builtins on the loopback address: echo, errors as negative errno, argument checks, whole blocks and short reads, options, buffers freed | Changing a `net` builtin, socket timeouts or the errno mapping |
