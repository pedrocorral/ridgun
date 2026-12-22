# tests/functional/vm/ — test specifications

| Path | What | Read when |
|---|---|---|
| `TS-VM-001-verbatim-file-and-byte-stream-io.md` | `read file` gives the bytes of a file as they are (an `import` line, `\r\n`, no added newline, every byte value); `read bytes` / `write bytes` round trip | Changing `read file`, `write file`, `read bytes` or `write bytes` |
| `TS-VM-002-posix-filesystem-process-and-user-builtins.md` | `remove file`, `remove dir`, `rename path`, `sys mkdir`, `sys exec`, `sys execve`, pipes, wait, kill, chmod, user and group builtins act without a shell and answer 0 or `-errno` | Changing a filesystem, process or user builtin of the runtime |
| `TS-VM-003-tcp-sockets.md` | The `net` builtins on the loopback address: echo, errors as negative errno, argument checks, whole blocks and short reads, options, buffers freed | Changing a `net` builtin, socket timeouts or the errno mapping |
| `TS-VM-004-the-memory-a-text-costs.md` | Planned, with the brief for the writer: texts of every length keep their bytes; a million texts, tuples, records and lists kept under a bound that each step of FR-VM-004 lowers; texts made and dropped leave nothing; time and threads. |
| `TS-VM-005-memory-no-longer-used-goes-back-to-the-system.md` | A peak of large blocks, of small records and of blocks another thread frees goes back when the program waits; a level use asks the system for nothing; memory taken again holds what is written | Changing the allocator (`core/heap.ll`) or a wait of the runtime |
