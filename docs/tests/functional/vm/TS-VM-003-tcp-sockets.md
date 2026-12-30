---
id: TS-VM-003
title: The TCP builtins connect, listen, accept, send and receive on the loopback address, answer errors as negative errno numbers and free their buffers
level: functional
covers: [FR-VM-003]
status: automated
automated_in:
  - tests/cases/net/a_text_with_a_zero_byte_names_no_host_and_no_option.ridgun
  - tests/cases/net/socket_builtins_give_up_their_buffers.ridgun
  - tests/cases/net/tcp_argument_errors_partial_reads_and_options.ridgun
  - tests/cases/net/tcp_errors_and_options.ridgun
  - tests/cases/net/tcp_loopback_echo.ridgun
---
# TS-VM-003 — TCP sockets

## Preconditions / fixtures
- The compiler under test: `bin/ridgunc` (or `RIDGUNC=<path>`).
- Run the cases with `sh tests/run-groups.sh net`. Each case is built and run with the LLVM back end and with the pure x86-64 encoder; both must print the same lines.
- A Linux system with a loopback interface (`127.0.0.1`), free local ports, and a host table in which `localhost` is `127.0.0.1`.
- The cases use one thread and no outside network. Listeners take port `0` (a free port).
- These cases were not checked on WebAssembly or Windows for this document.

## Steps / inputs
| Test file | What it checks |
|---|---|
| `tests/cases/net/tcp_loopback_echo.ridgun` | A listener on port `0`, its port read with `net local port`, a client and the accepted connection in one thread. `"ping"` sent both ways. `net recv` into a `String` and `net recv into` a `Tensor[U8]`. `net peer ip`. After `net shutdown` of writing the peer reads `0`. Every handle closes with `0`. |
| `tests/cases/net/tcp_errors_and_options.ridgun` | `net connect` to a closed port gives `-111`. `net accept` with a timeout and no client gives `-110`. A wait of `-1` inside a `with timeout` block gives `-110`. `net resolve "localhost"` is `127.0.0.1`. A port with a listener gives `-98`. `net option` with `"nodelay"` gives `0` and with an unknown name `-92`. `net connect` to `localhost` works. |
| `tests/cases/net/tcp_argument_errors_partial_reads_and_options.ridgun` | Every net builtin checks its arguments: `-22` for a bad port, backlog or buffer range, `-9` for a bad descriptor, `-2` for a host that is not found, `-88` for a descriptor that is not a socket. A block of 100 000 bytes is sent and received whole, with a matching checksum. A short read leaves the rest for the next call. Each of the six option names gives `0`. |
| `tests/cases/net/socket_builtins_give_up_their_buffers.ridgun` | The buffer given to `net recv into`, `net send` and `sys call` is freed when the caller drops it: after a loop no heap block is left alive. |

## Expected results (map to acceptance criteria)
- FR-VM-003 AC1 → `tcp_loopback_echo.ridgun` (steps 1 to 5, on the LLVM back end and the pure x86-64 encoder).
- FR-VM-003 AC2 → `tcp_errors_and_options.ridgun` (the lines `refused`, `accept timeout`, `resolve`).
- FR-VM-003 AC3 → not proven by an automated test of this TS. No test builds these programs with `--target x86_64-windows` and runs them under Wine.
- FR-VM-003 AC4 → `tcp_errors_and_options.ridgun` (the line `nodelay: 0 unknown: -92`); `tcp_argument_errors_partial_reads_and_options.ridgun` (every option name gives `0`).
- beyond the criteria → `tcp_argument_errors_partial_reads_and_options.ridgun` proves the argument errors of section 2 (`-22`, `-9`, `-2`), whole blocks and short reads. `tcp_errors_and_options.ridgun` proves `-98` for a port with a listener and a `with timeout` block that bounds a wait of `-1` (section 1, "Timeouts"; FR-COMP-007 AC-3, one use). `socket_builtins_give_up_their_buffers.ridgun` proves that the builtins leave no live buffer (the memory rule of FR-COMP-002 applied to them; FR-VM-003 states no criterion for it).

Not proven by an automated test of this TS (rows of the tables of the Statement that no case reaches): the errors `-104`, `-32`, `-13`, `-101`, `-113`; `net resolve` through a DNS server.

## Not covered here (to avoid duplication)
- see TS-VM-002 for processes, files and users (FR-VM-002), and for `sys kill` and `sys terminate`.
- see TS-COMP-022 for `sys read fd`, `sys write fd` and `sys call` buffers on `Tensor[U8]`.
- see TS-COMP-009 for agents that serve connections.
- ARM64 Linux and macOS do not have these operations (FR-VM-003, "Other targets").

## Tests without a marker that belong here
none
