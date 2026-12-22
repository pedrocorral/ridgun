# docs/requirements/functional/vm/ — Runtime I/O & POSIX Built-in Requirements (`VM`)

| Path | What | Read when |
|---|---|---|
| `FR-VM-001-verbatim-file-and-byte-stream-io.md` | Verbatim `read_file` (no import rewriting on data files, exact CRLF and EOF newline preservation) and binary `read_bytes`/`write_bytes` | Fixing `read_file` data fidelity and binary byte stream support |
| `FR-VM-002-posix-filesystem-process-and-security-builtins.md` | Native POSIX built-ins for directory/stat inspection (`list_dir`, `file_lstat`, `sha256_file`), process control (`sys_exec`, `sys_exit`), and privilege separation (`sys_getuid`, `sys_setresuid`, `sys_execve`) | Implementing OS primitives for BSD/Unix userland tools |
| `FR-VM-003-pal-network-sockets.md` | PAL TCP sockets (`net connect`, `net listen`, `net accept`, `net send`, `net recv`, `net option`, `net resolve`…): one interface, Linux system calls and Windows Winsock behind it, Linux errno numbers on every target | Networking from libraries that must run on Linux and Windows |
| `FR-VM-004-a-text-costs-less-memory.md` | A text costs about 135 bytes more than its bytes; two steps lower it: block sizes between the powers of two in the allocator, then a text as one block. Measures of today and the bound each step must reach. |
| `FR-VM-005-a-program-gives-back-the-memory-it-no-longer-uses.md` | The allocator gives back to the system the regions with no live block: at the end of a period of work in which they were not used, and when a thread has waited 100 ms with no work; the quick way makes no call of the system; bounds after a peak, for a server, for level use | Memory of long-running programs, the heap, servers |
