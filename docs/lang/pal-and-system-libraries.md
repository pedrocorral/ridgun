# Ridgun — Platform Abstraction Layer (PAL) & System Libraries (`posix.ridgunlib`, `io.ridgunlib`) Specification

This specification defines the contract between the **Ridgun Compiler (`ridgunc`)** and the **Ridgun System Libraries (`posix.ridgunlib`, `io.ridgunlib`, `unix-tools`)** across all supported and planned OS targets (`Linux`, `MacOS`, `Windows`) and CPU architectures (`X86_64`, `Arm64`).

---

## 1. Architecture Overview: 2-Layer PAL + Target Sum ADTs

Ridgun avoids exposing raw Linux-only syscall numbers or OS-specific bitflags in portable libraries by splitting system interaction into two compiler layers plus strongly typed target ADTs:

1. **Pre-Declared Target Platform Sum ADTs (`sys os => SysOs`, `sys arch => SysArch`)**:
   - Rather than returning untyped `String`s (which are prone to typos and cannot be checked by the typechecker), `ridgunc` pre-declares two extensible Sum ADTs:
     ```ridgun
     type SysOs   = Linux | MacOS | Windows
     type SysArch = X86_64 | Arm64
     ```
   - `sys os => SysOs` and `sys arch => SysArch` are resolved by the backend at compile time into zero-overhead `NLoadAdt0` constants (`Linux` / `X86_64` on `x86_64-linux`, `Linux` / `Arm64` on `arm64-linux`).
   - Libraries can dispatch cleanly by **tabular pattern matching** on `SysOs` / `SysArch`, compare with `==` (`(sys os) == Linux`), or extend them for custom bare-metal/BSD targets via `expand type SysOs = FreeBSD | BareMetal` (`FR-COMP-005`).

2. **Layer 1 — Cross-Platform PAL Primitives (`sys open mode`, `sys open`, `sys close`, `sys read fd`, `sys write fd`, `sys poll`, `sys terminate`, `sys kill`, `sys call`)**:
   - All flag masks and poll event masks passed to Layer 1 primitives use **Ridgun PAL Normalized Constants**.
   - Each backend (`x86_64.ridgun` ELF64, `arm64.ridgun` ELF64, and future `Mach-O` macOS / `PE64` Windows backends) translates those normalized constants into the native OS kernel ABI (`openat`/`poll`/`kill` on Linux, `open`/`poll`/`kill` on macOS, `CreateFileW`/`WaitForSingleObject`/`WSAPoll`/`TerminateProcess` on Windows).
   - Both natural-language space-separated syntax (`sys open mode path "r"`) and underscore-separated syntax (`sys open mode path "r"`) are accepted identically.

3. **Layer 2 — Declarative Execution Quotas (`with timeout <duration> do`)**:
   - Integer literals support duration suffixes: `_ms` (`* 1`), `_s` (`* 1000`), and `_min` (`* 60000`).
   - `with timeout 500_ms do <body>` (and combined `with region 64_KB, timeout 500_ms do <body>`) pushes a lexical deadline (`sys time ms + duration_ms`) onto the thread-local PAL deadline stack, clamping to any stricter outer deadline (`min(outer, new)`) and restoring the outer deadline on exit.
   - Inside a `with timeout` block, `sys deadline ms => Int` returns the active epoch deadline (`0` if unbounded), `sys remaining ms => Int` returns the remaining milliseconds (`-1` if unbounded, `0` if expired), and `sys poll fd events -1` automatically clamps its wait time to `sys remaining ms`.

---

## 2. Compiler Built-In PAL Reference (`FR-COMP-007`)

### 2.1 Target Platform Introspection

| Primitive | Signature | Description |
|---|---|---|
| `sys os` | `=> SysOs` | Compile-time target operating system (`Linux \| MacOS \| Windows`). |
| `sys arch` | `=> SysArch` | Compile-time target CPU architecture (`X86_64 \| Arm64`). |

Example of idiomatic multi-OS dispatch in a `.ridgunlib` library without `if/else` chains:

```ridgun
fn :: path separator SysOs   => String
      path separator Linux   =  "/"
      path separator MacOS   =  "/"
      path separator Windows =  "\\"

fn :: null device => String
      null device =  null device for (sys os)

fn :: null device for SysOs   => String
      null device for Windows =  "NUL"
      null device for _       =  "/dev/null"
```

### 2.2 Descriptor / Handle I/O & Readiness Polling

| Primitive | Signature | Normalized PAL Contract |
|---|---|---|
| `sys open mode` | `String String => Int` | Opens `path` with portable mode string `"r"`, `"w"`, `"a"`, `"rw"`, `"w+"`, or `"a+"` (default permission `0644` / `420` when creating). Returns descriptor/handle `>= 0` or negative error code (`-errno`). |
| `sys open` | `String Int Int => Int` | Opens `path` with Ridgun PAL normalized `flags` (`0` = read-only, `1` = write-only, `2` = read-write, `64` = create, `512` = truncate, `1024` = append, `2048` = non-blocking) and permission `mode` (e.g. `420` for `0644`). |
| `sys close` | `Int => Int` | Closes `fd`/handle. Returns `0` on success or negative `-errno`. |
| `sys read fd` | `Int Int => String` | Reads up to `max_bytes` from `fd`/handle (`0` = stdin, `1` = stdout, `2` = stderr, or opened file/pipe/FIFO). Returns `""` on EOF (`0` bytes) or error. |
| `sys write fd` | `Int String => Int` | Writes `data` to `fd`/handle. Returns bytes written (`>= 0`) or negative `-errno`. |
| `sys poll` | `Int Int Int => Int` | Polls `fd` for normalized `events` (`1` = `POLLIN` readable, `4` = `POLLOUT` writable, `8` = `POLLERR`, `16` = `POLLHUP`) with `timeout_ms` (`-1` = infinite or clamped to `sys remaining ms` when inside `with timeout`, `0` = non-blocking poll, `> 0` = max wait in ms). Returns `> 0` ready event bitmask, `0` on timeout, or `< 0` on `-errno`. |

### 2.2b TCP Sockets (`FR-VM-003`, ADR-0008)

A handle from these operations also works with `sys close`, `sys poll`, `sys read fd` and `sys write fd`. Errors are negative Linux errno numbers on every target (`-110` timeout, `-111` refused, `-104` reset, `-32` broken pipe, `-98` address in use, `-2` host name not found). A timeout of `-1` waits without limit, or for the time left inside `with timeout`.

| Primitive | Signature | Normalized PAL Contract |
|---|---|---|
| `net connect` | `String Int Int => Int` | Connects to `host` (IPv4 text or a name) and `port` within the timeout. Returns a handle or `-errno`. |
| `net listen` | `String Int Int => Int` | Listens on `host` (`""` = every address) and `port` (`0` = a free port) with a backlog. Address reuse is on. |
| `net accept` | `Int Int => Int` | Waits for a connection within the timeout. Returns its handle or `-errno`. |
| `net send` | `Int Data Int => Int` | Sends a String or `Tensor[U8]`. Returns the bytes sent (fewer when the timeout ended first) or `-errno`. |
| `net recv into` | `Int Tensor[U8] Int Int Int => Int` | Receives up to `count` bytes into the tensor from index `from`. Returns the bytes received, `0` when the peer closed, or `-errno`. |
| `net recv` | `Int Int Int => String` | Receives up to `max` bytes. Returns `""` at the end, on timeout or on error. |
| `net shutdown` | `Int Int => Int` | Shuts down reading (`0`), writing (`1`) or both (`2`). |
| `net option` | `Int String Int => Int` | Sets `"nodelay"`, `"keepalive"`, `"reuseport"`, `"broadcast"`, `"rcvbuf"` or `"sndbuf"`. An unknown name returns `-92`. |
| `net local port` | `Int => Int` | The local port of the handle. |
| `net peer ip` | `Int => String` | The peer's IPv4 address as text, `""` on error. |
| `net resolve` | `String => String` | The first IPv4 address of a host name, `""` when there is none. |

### 2.3 Clocks, Deadlines, Signals & Low-Level Escape Hatch

| Primitive | Signature | Normalized PAL Contract |
|---|---|---|
| `sys time ms` | `=> Int` | Monotonic millisecond clock (`CLOCK_MONOTONIC`). |
| `sys sleep ms` | `Int => ()` | Sleeps for `ms` milliseconds (`nanosleep` / `Sleep`). |
| `sys deadline ms` | `=> Int` | Active lexical deadline in monotonic ms (`0` when outside `with timeout`). |
| `sys remaining ms` | `=> Int` | Milliseconds remaining until active lexical deadline (`-1` when outside `with timeout`, `0` when expired). |
| `sys getpid` | `=> Int` | Current process ID (`> 0`). |
| `sys terminate` | `Int Bool => Int` | Cross-platform process termination: `force = False` sends graceful termination (`SIGTERM` on POSIX), `force = True` forces immediate termination (`SIGKILL` on POSIX, `TerminateProcess` on Windows). Returns `0` or `-errno`. |
| `sys kill` | `Int Int => Int` | Sends normalized signal (`0` = existence probe, `2` = `SIGINT`, `9` = `SIGKILL`, `15` = `SIGTERM`) to `pid` (or process group when `pid < 0`). Returns `0` or `-errno`. |
| `sys pipe` | `=> Int Int` | Creates an OS pipe (`__NR_pipe = 22`) and returns `(read_fd, write_fd)` (or `(-1, -1)` on error). |
| `sys waitpid` | `Int Int => Int Int` | Waits for child process `pid` with `options` (`0` = blocking, `1` = `WNOHANG`) via `__NR_wait4 = 61` and returns `(ret_pid, exit_status)` decoded via `WIFEXITED`/`WEXITSTATUS` (`0..255`) and `WIFSIGNALED` (`128 + WTERMSIG`). |
| `sys call` | `Int Int... => Int` | Low-level target-ABI raw syscall (`nr` plus `0..6` arguments `a1..a6`) for OS-specific drivers. Guard with `sys os` / `sys arch` when used. |

---

## 3. Recommended `.ridgunlib` Library Surface (`io.ridgunlib` & `posix.ridgunlib`)

### 3.1 `io.ridgunlib` — High-Level Timeout-Aware I/O Wrappers

```ridgun
type IoResult = IoOk String | IoTimeout | IoEof | IoError Int

fn :: io read with timeout String Int     => IoResult
      io read with timeout path   wait_ms =
        with timeout wait_ms do
          -- Open non-blocking (0 + 2048 = O_RDONLY | O_NONBLOCK) so FIFO/device open never hangs
          fd = sys open path 2048 0
          io read poll step fd

fn :: io read poll step Int => IoResult
      io read poll step fd =
        | fd < 0 => IoError fd
        | otherwise =>
          -- timeout_ms = -1 automatically uses `sys remaining ms` from the active `with timeout` block
          ev = sys poll fd 1 (0 - 1)
          io read after poll fd ev

fn :: io read after poll Int Int => IoResult
      io read after poll fd  ev =
        | ev == 0 =>
          sys close fd -> ()
          IoTimeout
        | ev < 0 =>
          sys close fd -> ()
          IoError ev
        | otherwise =>
          chunk = sys read fd fd 65536
          sys close fd -> ()
          io wrap chunk chunk

fn :: io wrap chunk String => IoResult
      io wrap chunk ""     =  IoEof
      io wrap chunk s      =  IoOk s
```

### 3.2 `posix.ridgunlib` — Symbolic Constants & Process Helpers

```ridgun
-- Normalized PAL Open Flags
fn :: o rdonly   => Int
      o rdonly   =  0

fn :: o wronly   => Int
      o wronly   =  1

fn :: o rdwr     => Int
      o rdwr     =  2

fn :: o creat    => Int
      o creat    =  64

fn :: o trunc    => Int
      o trunc    =  512

fn :: o append   => Int
      o append   =  1024

fn :: o nonblock => Int
      o nonblock =  2048

-- Normalized PAL Poll Events
fn :: poll in  => Int
      poll in  =  1

fn :: poll out => Int
      poll out =  4

fn :: poll err => Int
      poll err =  8

fn :: poll hup => Int
      poll hup =  16

-- Normalized Signals
fn :: sig int  => Int
      sig int  =  2

fn :: sig kill => Int
      sig kill =  9

fn :: sig term => Int
      sig term =  15

fn :: process exists Int => Bool
      process exists pid =  (sys kill pid 0) == 0
```

---

## 4. Building & Distributing `.ridgunlib` and `.so` Libraries

Compile any library module without requiring `main`:

```bash
# Emit portable Ridgun library bundle (.ridgunlib)
./bin/ridgunc build --lib src/main/ridgun/lib/io.ridgun -o target/io.ridgunlib

# Emit native ELF64 shared object (.so)
./bin/ridgunc build --so src/main/ridgun/lib/io.ridgun -o target/libio.so

# Or via stable in a library project (`stable new --lib io`):
./bin/stable built lib
```
