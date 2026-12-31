; ============================================================
; src/main/runtime/pal/wasm32.ll
; The PAL for wasm32 (ADR-0008, ADR-0013): every system operation the
; runtime needs, as functions of i64 words. System calls are imports of WASI
; (wasi_snapshot_preview1), which every wasm host offers: wasmtime, Node,
; wasm-interp --wasi, and a small shim in the browser. Memory
; comes from memory.grow.
; ============================================================

declare i64 @rg_cstrlen(i64)
declare i32 @llvm.wasm.memory.grow.i32(i32, i32)
declare i32 @llvm.wasm.memory.size.i32(i32)

declare i32 @wasi_fd_write(i32, i32, i32, i32) #0
declare i32 @wasi_fd_read(i32, i32, i32, i32) #1
declare void @wasi_proc_exit(i32) #2

attributes #0 = { "wasm-import-module"="wasi_snapshot_preview1" "wasm-import-name"="fd_write" }
attributes #1 = { "wasm-import-module"="wasi_snapshot_preview1" "wasm-import-name"="fd_read" }
attributes #2 = { "wasm-import-module"="wasi_snapshot_preview1" "wasm-import-name"="proc_exit" noreturn }

declare i32 @wasi_clock_time_get(i32, i64, i32) #3
declare i32 @wasi_poll_oneoff(i32, i32, i32, i32) #4
declare i32 @wasi_args_sizes_get(i32, i32) #5
declare i32 @wasi_args_get(i32, i32) #6
declare i32 @wasi_environ_sizes_get(i32, i32) #7
declare i32 @wasi_environ_get(i32, i32) #8
declare i32 @wasi_fd_prestat_get(i32, i32) #9
declare i32 @wasi_fd_prestat_dir_name(i32, i32, i32) #10
declare i32 @wasi_path_open(i32, i32, i32, i32, i32, i64, i64, i32, i32) #11
declare i32 @wasi_fd_close(i32) #12
declare i32 @wasi_path_filestat_get(i32, i32, i32, i32, i32) #13
declare i32 @wasi_path_readlink(i32, i32, i32, i32, i32, i32) #14
declare i32 @wasi_fd_readdir(i32, i32, i32, i64, i32) #15
declare i32 @wasi_path_create_directory(i32, i32, i32) #16
declare i32 @wasi_path_remove_directory(i32, i32, i32) #17
declare i32 @wasi_path_unlink_file(i32, i32, i32) #18
declare i32 @wasi_path_rename(i32, i32, i32, i32, i32, i32) #19

attributes #3 = { "wasm-import-module"="wasi_snapshot_preview1" "wasm-import-name"="clock_time_get" }
attributes #4 = { "wasm-import-module"="wasi_snapshot_preview1" "wasm-import-name"="poll_oneoff" }
attributes #5 = { "wasm-import-module"="wasi_snapshot_preview1" "wasm-import-name"="args_sizes_get" }
attributes #6 = { "wasm-import-module"="wasi_snapshot_preview1" "wasm-import-name"="args_get" }
attributes #7 = { "wasm-import-module"="wasi_snapshot_preview1" "wasm-import-name"="environ_sizes_get" }
attributes #8 = { "wasm-import-module"="wasi_snapshot_preview1" "wasm-import-name"="environ_get" }
attributes #9 = { "wasm-import-module"="wasi_snapshot_preview1" "wasm-import-name"="fd_prestat_get" }
attributes #10 = { "wasm-import-module"="wasi_snapshot_preview1" "wasm-import-name"="fd_prestat_dir_name" }
attributes #11 = { "wasm-import-module"="wasi_snapshot_preview1" "wasm-import-name"="path_open" }
attributes #12 = { "wasm-import-module"="wasi_snapshot_preview1" "wasm-import-name"="fd_close" }
attributes #13 = { "wasm-import-module"="wasi_snapshot_preview1" "wasm-import-name"="path_filestat_get" }
attributes #14 = { "wasm-import-module"="wasi_snapshot_preview1" "wasm-import-name"="path_readlink" }
attributes #15 = { "wasm-import-module"="wasi_snapshot_preview1" "wasm-import-name"="fd_readdir" }
attributes #16 = { "wasm-import-module"="wasi_snapshot_preview1" "wasm-import-name"="path_create_directory" }
attributes #17 = { "wasm-import-module"="wasi_snapshot_preview1" "wasm-import-name"="path_remove_directory" }
attributes #18 = { "wasm-import-module"="wasi_snapshot_preview1" "wasm-import-name"="path_unlink_file" }
attributes #19 = { "wasm-import-module"="wasi_snapshot_preview1" "wasm-import-name"="path_rename" }

; One iovec and the count WASI writes back (the runtime runs on one thread).
@rg_iov = internal global [2 x i32] zeroinitializer
@rg_iocount = internal global i32 0

define internal i64 @rg_io(i1 %is_write, i64 %fd, i64 %buf, i64 %len) {
entry:
  %b32 = trunc i64 %buf to i32
  %l32 = trunc i64 %len to i32
  store i32 %b32, ptr @rg_iov, align 4
  %lp = getelementptr inbounds [2 x i32], ptr @rg_iov, i32 0, i32 1
  store i32 %l32, ptr %lp, align 4
  %fd32 = trunc i64 %fd to i32
  %iov = ptrtoint ptr @rg_iov to i32
  %cnt = ptrtoint ptr @rg_iocount to i32
  br i1 %is_write, label %w, label %r
w:
  %ew = call i32 @wasi_fd_write(i32 %fd32, i32 %iov, i32 1, i32 %cnt)
  br label %done
r:
  %er = call i32 @wasi_fd_read(i32 %fd32, i32 %iov, i32 1, i32 %cnt)
  br label %done
done:
  %e = phi i32 [ %ew, %w ], [ %er, %r ]
  %bad = icmp ne i32 %e, 0
  %n = load i32, ptr @rg_iocount, align 4
  %n64 = zext i32 %n to i64
  %neg = call i64 @rg_errno(i32 %e)
  %res = select i1 %bad, i64 %neg, i64 %n64
  ret i64 %res
}

; write (fd, address, length): the bytes written, or a negative error.
define i64 @__rg_pal_write(i64 %fd, i64 %buf, i64 %len) {
  %r = call i64 @rg_io(i1 true, i64 %fd, i64 %buf, i64 %len)
  ret i64 %r
}

; read (fd, address, length): the bytes read (0 at the end), or a negative error.
define i64 @__rg_pal_read(i64 %fd, i64 %buf, i64 %len) {
  %r = call i64 @rg_io(i1 false, i64 %fd, i64 %buf, i64 %len)
  ret i64 %r
}

; ── Start ────────────────────────────────────────────────────
; The compiler puts the program into the module of the runtime (back/out/wasm) and writes two words
; of it: `rg_wasm_heap_from`, where the heap starts, after the data of the program, which lies from
; `__heap_base`; and `rg_wasm_main_code`, the place in the table of `i64 rg_program_main()` (07; C
; convention, no operand). `rg_wasm_run` is the one way in: it makes the heap from there to the end
; of the memory and writes the names of the constructors (`rg_runtime_init`), runs the program, ends
; it (`rg_program_ended`), and gives the word `main` gives. The module exports it as `ridgun_main`
; (FR-COMP-026 AC7); `_start`, the entry of a WASI command, runs it and exits with status 0. A module
; of the runtime alone (both words 0) has no program: it gives 0 at once.
@__heap_base = external global i8
@rg_wasm_heap_from = global i64 0, align 8
@rg_wasm_main_code = global i64 0, align 8
declare void @rg_runtime_init(i64)
declare void @rg_program_ended()

define i64 @rg_wasm_run() {
  %from = load volatile i64, ptr @rg_wasm_heap_from, align 8
  %base = ptrtoint ptr @__heap_base to i64
  %none = icmp eq i64 %from, 0
  %heap = select i1 %none, i64 %base, i64 %from
  %aligned0 = add i64 %heap, 15
  %aligned = and i64 %aligned0, -16
  call void @rg_runtime_init(i64 %aligned)
  %code = load volatile i64, ptr @rg_wasm_main_code, align 8
  %absent = icmp eq i64 %code, 0
  br i1 %absent, label %empty, label %run
run:
  %main = inttoptr i64 %code to ptr
  %r = call i64 %main()
  call void @rg_program_ended()
  ret i64 %r
empty:
  ret i64 0
}

define void @_start() {
  %r = call i64 @rg_wasm_run()
  call void @__rg_pal_exit(i64 0)
  unreachable
}

; exit (code): ends the program.
define void @__rg_pal_exit(i64 %code) noreturn {
  %c32 = trunc i64 %code to i32
  call void @wasi_proc_exit(i32 %c32)
  unreachable
}

; memory end: the address just past the memory the program may use now.
define i64 @__rg_pal_memory_end() {
  %pages = call i32 @llvm.wasm.memory.size.i32(i32 0)
  %p64 = zext i32 %pages to i64
  %end = shl i64 %p64, 16
  ret i64 %end
}

; give back (addr, len): the memory of a WebAssembly module cannot shrink, so nothing is taken, and that is what the answer
; says: the heap uses it again.
define i64 @__rg_pal_give_back(i64 %addr, i64 %len) {
  ret i64 1
}

; has pages: WebAssembly has one memory, whose pages are of one size and never go back.
define i1 @__rg_pal_has_pages() alwaysinline {
  ret i1 false
}

; sparse (addr, len): WebAssembly has no pages to choose; nothing to do.
define i64 @__rg_pal_sparse(i64 %addr, i64 %len) {
  ret i64 0
}

; alloc chunk (bytes): a fresh zeroed region of at least `bytes` bytes, or 0
; when there is no memory left. On wasm32 it grows the memory at its end.
define i64 @__rg_pal_alloc_chunk(i64 %bytes) {
entry:
  %b = add i64 %bytes, 65535
  %pages = lshr i64 %b, 16
  %p32 = trunc i64 %pages to i32
  %old = call i32 @llvm.wasm.memory.grow.i32(i32 0, i32 %p32)
  %fail = icmp eq i32 %old, -1
  br i1 %fail, label %none, label %ok
none:
  ret i64 0
ok:
  %o64 = zext i32 %old to i64
  %addr = shl i64 %o64, 16
  ret i64 %addr
}

; alloc stretch (bytes, a power of two of 4096 or more): a fresh zeroed stretch at an address that is a multiple of its
; size, or 0. The address given is where the fresh memory begins: the memory grows at its end alone, so what lies
; between that and the stretch is the program's too.
define i64 @__rg_pal_alloc_stretch(i64 %bytes) {
entry:
  %m = call i64 @__rg_pal_memory_end()
  %u0 = sub i64 %bytes, 1
  %u1 = add i64 %m, %u0
  %mask = sub i64 0, %bytes
  %a = and i64 %u1, %mask
  %end = add i64 %a, %bytes
  %within = icmp ule i64 %end, 4294967296
  br i1 %within, label %grow, label %none
none:
  ret i64 0
grow:
  %len = sub i64 %end, %m
  %r = call i64 @__rg_pal_alloc_chunk(i64 %len)
  ret i64 %r
}

; LLVM may lower copies to calls of memcpy, memset and memmove (size_t is
; i32 here): give them, on the runtime's own loops.
declare void @rg_copy(i64, i64, i64)
declare void @rg_fill(i64, i8, i64)
declare i64 @rg_ld(i64)
declare void @rg_st(i64, i64)

define ptr @memcpy(ptr %d, ptr %s, i32 %n) {
  %di = ptrtoint ptr %d to i64
  %si = ptrtoint ptr %s to i64
  %n64 = zext i32 %n to i64
  call void @rg_copy(i64 %di, i64 %si, i64 %n64)
  ret ptr %d
}

define ptr @memmove(ptr %d, ptr %s, i32 %n) {
  %r = call ptr @memcpy(ptr %d, ptr %s, i32 %n)
  ret ptr %r
}

define ptr @memset(ptr %d, i32 %v, i32 %n) {
  %di = ptrtoint ptr %d to i64
  %b = trunc i32 %v to i8
  %n64 = zext i32 %n to i64
  call void @rg_fill(i64 %di, i8 %b, i64 %n64)
  ret ptr %d
}

; ── Errors ───────────────────────────────────────────────────
; The PAL gives errors as Linux numbers (-errno), on every target. WASI has numbers of its own, 0 to
; 76: this table holds that of Linux for each, in their order, the last (what the host gave no right
; to) as an operation not permitted. A number past them is an error of input or output (5).
@rg_errnos = internal constant [77 x i16] [
  i16 0, i16 7, i16 13, i16 98, i16 99, i16 97, i16 11, i16 114, i16 9, i16 74, i16 16, i16 125,
  i16 10, i16 103, i16 111, i16 104, i16 35, i16 89, i16 33, i16 122, i16 17, i16 14, i16 27, i16 113,
  i16 43, i16 84, i16 115, i16 4, i16 22, i16 5, i16 106, i16 21, i16 40, i16 24, i16 31, i16 90,
  i16 72, i16 36, i16 100, i16 102, i16 101, i16 23, i16 105, i16 19, i16 2, i16 8, i16 37, i16 67,
  i16 12, i16 42, i16 92, i16 28, i16 38, i16 107, i16 20, i16 39, i16 131, i16 88, i16 95, i16 25,
  i16 6, i16 75, i16 130, i16 1, i16 32, i16 71, i16 93, i16 91, i16 34, i16 30, i16 29, i16 3,
  i16 116, i16 110, i16 26, i16 18, i16 1]

define internal i64 @rg_errno(i32 %e) {
entry:
  %known = icmp ult i32 %e, 77
  br i1 %known, label %row, label %other
row:
  %p = getelementptr inbounds [77 x i16], ptr @rg_errnos, i32 0, i32 %e
  %n = load i16, ptr %p, align 2
  %n64 = zext i16 %n to i64
  %r = sub i64 0, %n64
  ret i64 %r
other:
  ret i64 -5
}

; ── Clocks and sleep ─────────────────────────────────────────
@rg_tbuf = internal global i64 0

; clock ns (kind): 0 the monotonic clock, 1 the wall clock, in ns.
define i64 @__rg_pal_clock_ns(i64 %kind) {
  %wall = icmp ne i64 %kind, 0
  %id = select i1 %wall, i32 0, i32 1
  %a = ptrtoint ptr @rg_tbuf to i32
  %e = call i32 @wasi_clock_time_get(i32 %id, i64 1000, i32 %a)
  %t = load i64, ptr @rg_tbuf, align 8
  ret i64 %t
}

; sleep ns (ns): waits on a relative clock subscription.
@rg_sub = internal global [6 x i64] zeroinitializer
@rg_evt = internal global [4 x i64] zeroinitializer
@rg_nevt = internal global i32 0

define void @__rg_pal_sleep_ns(i64 %ns) {
entry:
  %pos = icmp sgt i64 %ns, 0
  br i1 %pos, label %go, label %done
go:
  ; userdata 0, tag 0 (clock), clock id 1 (monotonic), timeout, precision, flags 0
  %p0 = getelementptr inbounds [6 x i64], ptr @rg_sub, i32 0, i32 0
  store i64 0, ptr %p0, align 8
  %p1 = getelementptr inbounds [6 x i64], ptr @rg_sub, i32 0, i32 1
  store i64 0, ptr %p1, align 8
  %p2 = getelementptr inbounds [6 x i64], ptr @rg_sub, i32 0, i32 2
  store i64 1, ptr %p2, align 8
  %p3 = getelementptr inbounds [6 x i64], ptr @rg_sub, i32 0, i32 3
  store i64 %ns, ptr %p3, align 8
  %p4 = getelementptr inbounds [6 x i64], ptr @rg_sub, i32 0, i32 4
  store i64 1000, ptr %p4, align 8
  %p5 = getelementptr inbounds [6 x i64], ptr @rg_sub, i32 0, i32 5
  store i64 0, ptr %p5, align 8
  %si = ptrtoint ptr @rg_sub to i32
  %ei = ptrtoint ptr @rg_evt to i32
  %ni = ptrtoint ptr @rg_nevt to i32
  %e = call i32 @wasi_poll_oneoff(i32 %si, i32 %ei, i32 1, i32 %ni)
  br label %done
done:
  ret void
}

; ── Arguments and environment ────────────────────────────────
; args (buffer, capacity) and env (buffer, capacity): the bytes the
; NUL-terminated strings need; when they fit, they are written one after the
; other at buffer (arguments from argv[0]; environment entries as KEY=VALUE).
@rg_cnt = internal global [2 x i32] zeroinitializer

declare i64 @rg_alloc(i64)
declare i64 @rg_path_wrong(i64, i64)
declare void @rg_free(i64)

define internal i64 @rg_strings(i1 %env, i64 %buf, i64 %cap) {
entry:
  %c = ptrtoint ptr @rg_cnt to i32
  %c4 = add i32 %c, 4
  br i1 %env, label %es, label %as
es:
  %e1 = call i32 @wasi_environ_sizes_get(i32 %c, i32 %c4)
  br label %sized
as:
  %e2 = call i32 @wasi_args_sizes_get(i32 %c, i32 %c4)
  br label %sized
sized:
  %e = phi i32 [ %e1, %es ], [ %e2, %as ]
  %bad = icmp ne i32 %e, 0
  br i1 %bad, label %none, label %ok
none:
  ret i64 0
ok:
  %n = load i32, ptr @rg_cnt, align 4
  %szp = getelementptr inbounds [2 x i32], ptr @rg_cnt, i32 0, i32 1
  %sz = load i32, ptr %szp, align 4
  %sz64 = zext i32 %sz to i64
  %fits = icmp sle i64 %sz64, %cap
  br i1 %fits, label %get, label %size
size:
  ret i64 %sz64
get:
  %n64 = zext i32 %n to i64
  %pb = shl i64 %n64, 2
  %pb8 = add i64 %pb, 8
  %ptrs = call i64 @rg_alloc(i64 %pb8)
  %p32 = trunc i64 %ptrs to i32
  %b32 = trunc i64 %buf to i32
  br i1 %env, label %eg, label %ag
eg:
  %g1 = call i32 @wasi_environ_get(i32 %p32, i32 %b32)
  br label %got
ag:
  %g2 = call i32 @wasi_args_get(i32 %p32, i32 %b32)
  br label %got
got:
  call void @rg_free(i64 %ptrs)
  ret i64 %sz64
}

define i64 @__rg_pal_args(i64 %buf, i64 %cap) {
  %r = call i64 @rg_strings(i1 false, i64 %buf, i64 %cap)
  ret i64 %r
}

define i64 @__rg_pal_env(i64 %buf, i64 %cap) {
  %r = call i64 @rg_strings(i1 true, i64 %buf, i64 %cap)
  ret i64 %r
}

; ── Paths ────────────────────────────────────────────────────
; WASI opens files relative to directories the host gives at start
; (preopens). The PAL finds the preopen named "/" and the one named "."
; once. A path is resolved as follows: an absolute path, or any path after a
; chdir, goes to "/" without its leading slashes; a relative path goes to
; "."; with no "." it is made absolute with the working directory.
@rg_pre_root = internal global i32 -2
@rg_pre_dot = internal global i32 -2
@rg_pstat = internal global [2 x i32] zeroinitializer
@rg_pname = internal global [8 x i8] zeroinitializer
; the working directory after a chdir, as a path is resolved: the folder of the host it lies in (-1: none was gone to, so it is the host's), and
; the way to it from there
@rg_cwd_fd = internal global i32 -1
@rg_cwd = internal global [4096 x i8] zeroinitializer
@rg_cwd_len = internal global i32 0
; the resolved path: directory fd, address, length
@rg_rfd = internal global i32 0
@rg_rpath = internal global [4096 x i8] zeroinitializer
@rg_rlen = internal global i32 0

define internal void @rg_find_preopens() {
entry:
  %r0 = load i32, ptr @rg_pre_root, align 4
  %done0 = icmp ne i32 %r0, -2
  br i1 %done0, label %out, label %init
init:
  store i32 -1, ptr @rg_pre_root, align 4
  store i32 -1, ptr @rg_pre_dot, align 4
  br label %loop
loop:
  ; the host numbers them from 3, none left out: the first number that is none ends them
  %fd = phi i32 [ 3, %init ], [ %fd1, %next ]
  %ps = ptrtoint ptr @rg_pstat to i32
  %e = call i32 @wasi_fd_prestat_get(i32 %fd, i32 %ps)
  %bad = icmp ne i32 %e, 0
  br i1 %bad, label %out, label %name
name:
  %lp = getelementptr inbounds [2 x i32], ptr @rg_pstat, i32 0, i32 1
  %len = load i32, ptr %lp, align 4
  %small = icmp ule i32 %len, 2
  br i1 %small, label %read, label %next
read:
  store i64 0, ptr @rg_pname, align 8
  %pn = ptrtoint ptr @rg_pname to i32
  %e2 = call i32 @wasi_fd_prestat_dir_name(i32 %fd, i32 %pn, i32 %len)
  %c0 = load i8, ptr @rg_pname, align 1
  %c1p = getelementptr inbounds [8 x i8], ptr @rg_pname, i32 0, i32 1
  %c1 = load i8, ptr %c1p, align 1
  %slash = icmp eq i8 %c0, 47
  %dot = icmp eq i8 %c0, 46
  %one = icmp eq i32 %len, 1
  %c1slash = icmp eq i8 %c1, 47
  %dotslash = and i1 %dot, %c1slash
  %isroot = and i1 %slash, %one
  %isdot1 = and i1 %dot, %one
  %isdot = or i1 %isdot1, %dotslash
  %rprev = load i32, ptr @rg_pre_root, align 4
  %rnone = icmp eq i32 %rprev, -1
  %setr = and i1 %isroot, %rnone
  %rnew = select i1 %setr, i32 %fd, i32 %rprev
  store i32 %rnew, ptr @rg_pre_root, align 4
  %dprev = load i32, ptr @rg_pre_dot, align 4
  %dnone = icmp eq i32 %dprev, -1
  %setd = and i1 %isdot, %dnone
  %dnew = select i1 %setd, i32 %fd, i32 %dprev
  store i32 %dnew, ptr @rg_pre_dot, align 4
  br label %next
next:
  %fd1 = add i32 %fd, 1
  br label %loop
out:
  ret void
}


; Append n bytes at src to the resolved path; false when it does not fit.
define internal i1 @rg_rput(i64 %src, i64 %n) {
entry:
  %l = load i32, ptr @rg_rlen, align 4
  %l64 = zext i32 %l to i64
  %e = add i64 %l64, %n
  %fit = icmp sle i64 %e, 4096
  br i1 %fit, label %put, label %no
put:
  %base = ptrtoint ptr @rg_rpath to i64
  %d = add i64 %base, %l64
  call void @rg_copy(i64 %d, i64 %src, i64 %n)
  %e32 = trunc i64 %e to i32
  store i32 %e32, ptr @rg_rlen, align 4
  ret i1 true
no:
  ret i1 false
}

; The n bytes at p under what stands in the resolved path, with one slash between; false when they do not fit.
define internal i1 @rg_joined(i64 %p, i64 %n) {
entry:
  %l = load i32, ptr @rg_rlen, align 4
  %none = icmp eq i32 %l, 0
  br i1 %none, label %slash, label %look
look:
  %l1 = sub i32 %l, 1
  %lp = getelementptr inbounds [4096 x i8], ptr @rg_rpath, i32 0, i32 %l1
  %c = load i8, ptr %lp, align 1
  %ends = icmp eq i8 %c, 47
  br i1 %ends, label %put, label %slash
slash:
  %s = ptrtoint ptr @rg_slash to i64
  %a = call i1 @rg_rput(i64 %s, i64 1)
  br label %put
put:
  %ok = phi i1 [ true, %look ], [ %a, %slash ]
  %b = call i1 @rg_rput(i64 %p, i64 %n)
  %r = and i1 %ok, %b
  ret i1 %r
}

; The resolved path made the working directory a chdir went to.
define internal void @rg_put_went() {
  %fd = load i32, ptr @rg_cwd_fd, align 4
  store i32 %fd, ptr @rg_rfd, align 4
  %l = load i32, ptr @rg_cwd_len, align 4
  store i32 %l, ptr @rg_rlen, align 4
  %l64 = zext i32 %l to i64
  %d = ptrtoint ptr @rg_rpath to i64
  %s = ptrtoint ptr @rg_cwd to i64
  call void @rg_copy(i64 %d, i64 %s, i64 %l64)
  ret void
}

; The working directory of the host: PWD from the environment, or "/".
@rg_slash = private constant [1 x i8] c"/"
@rg_pwd = private constant [4 x i8] c"PWD="

; Append the host's working directory to the resolved path; false when it does not fit.
define internal i1 @rg_put_host_cwd() {
entry:
  %need = call i64 @__rg_pal_env(i64 0, i64 0)
  %has = icmp sgt i64 %need, 0
  br i1 %has, label %get, label %root
get:
  %buf = call i64 @rg_alloc(i64 %need)
  %got = call i64 @__rg_pal_env(i64 %buf, i64 %need)
  %end = add i64 %buf, %need
  br label %scan
scan:
  %p = phi i64 [ %buf, %get ], [ %pn, %skip ]
  %more = icmp ult i64 %p, %end
  br i1 %more, label %test, label %freeroot
test:
  %pp = inttoptr i64 %p to ptr
  %m = call i1 @rg_prefix(ptr %pp, ptr @rg_pwd, i64 4)
  br i1 %m, label %found, label %skip
skip:
  %z = call i64 @rg_cstrlen(i64 %p)
  %pn0 = add i64 %p, %z
  %pn = add i64 %pn0, 1
  br label %scan
found:
  %v = add i64 %p, 4
  %vl = call i64 @rg_cstrlen(i64 %v)
  %ok = call i1 @rg_rput(i64 %v, i64 %vl)
  call void @rg_free(i64 %buf)
  ret i1 %ok
freeroot:
  call void @rg_free(i64 %buf)
  br label %root
root:
  %s = ptrtoint ptr @rg_slash to i64
  %ok2 = call i1 @rg_rput(i64 %s, i64 1)
  ret i1 %ok2
}

define internal i1 @rg_prefix(ptr %a, ptr %b, i64 %n) {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %eq ]
  %more = icmp slt i64 %i, %n
  br i1 %more, label %body, label %yes
body:
  %pa = getelementptr inbounds i8, ptr %a, i64 %i
  %pb = getelementptr inbounds i8, ptr %b, i64 %i
  %ca = load i8, ptr %pa, align 1
  %cb = load i8, ptr %pb, align 1
  %e = icmp eq i8 %ca, %cb
  %i1 = add i64 %i, 1
  br i1 %e, label %eq, label %no
eq:
  br label %loop
yes:
  ret i1 true
no:
  ret i1 false
}

; Resolve the path (p, n) into rg_rfd / rg_rpath / rg_rlen; 0 or -errno. An empty path names nothing
; (-2), and one that does not fit with the working directory before it is too long (-36), as on Linux.
define internal i64 @rg_resolve(i64 %p, i64 %n) {
entry:
  %w = call i64 @rg_path_wrong(i64 %p, i64 %n)
  %wrong = icmp ne i64 %w, 0
  br i1 %wrong, label %cannot, label %some
cannot:
  ret i64 %w
some:
  call void @rg_find_preopens()
  store i32 0, ptr @rg_rlen, align 4
  %root = load i32, ptr @rg_pre_root, align 4
  %dotfd = load i32, ptr @rg_pre_dot, align 4
  %pp = inttoptr i64 %p to ptr
  %c0 = load i8, ptr %pp, align 1
  %abs = icmp eq i8 %c0, 47
  %went = load i32, ptr @rg_cwd_fd, align 4
  %moved = icmp sge i32 %went, 0
  br i1 %abs, label %absolute, label %relative
relative:
  br i1 %moved, label %joincwd, label %rel_host
rel_host:
  %hasdot = icmp sge i32 %dotfd, 0
  br i1 %hasdot, label %todot, label %joinhost
todot:
  store i32 %dotfd, ptr @rg_rfd, align 4
  %okd = call i1 @rg_rput(i64 %p, i64 %n)
  br i1 %okd, label %fixempty, label %toolong
joincwd:
  call void @rg_put_went()
  %ok1 = call i1 @rg_joined(i64 %p, i64 %n)
  br i1 %ok1, label %ok, label %toolong
joinhost:
  %okh = call i1 @rg_put_host_cwd()
  br i1 %okh, label %joined, label %toolong
joined:
  %okj = call i1 @rg_joined(i64 %p, i64 %n)
  br i1 %okj, label %fromroot, label %toolong
absolute:
  %ok4 = call i1 @rg_rput(i64 %p, i64 %n)
  br i1 %ok4, label %fromroot, label %toolong
fromroot:
  %hasroot = icmp sge i32 %root, 0
  br i1 %hasroot, label %strip, label %noroot
noroot:
  ret i64 -13
strip:
  store i32 %root, ptr @rg_rfd, align 4
  ; drop the leading slashes of rg_rpath
  %len = load i32, ptr @rg_rlen, align 4
  br label %sloop
sloop:
  %k = phi i32 [ 0, %strip ], [ %k1, %sbody ]
  %inr = icmp slt i32 %k, %len
  br i1 %inr, label %stest, label %sdone
stest:
  %kp = getelementptr inbounds [4096 x i8], ptr @rg_rpath, i32 0, i32 %k
  %kc = load i8, ptr %kp, align 1
  %isl = icmp eq i8 %kc, 47
  br i1 %isl, label %sbody, label %sdone
sbody:
  %k1 = add i32 %k, 1
  br label %sloop
sdone:
  %nl = sub i32 %len, %k
  %base = ptrtoint ptr @rg_rpath to i64
  %k64 = zext i32 %k to i64
  %src = add i64 %base, %k64
  %nl64 = zext i32 %nl to i64
  call void @rg_copy(i64 %base, i64 %src, i64 %nl64)
  store i32 %nl, ptr @rg_rlen, align 4
  br label %fixempty
fixempty:
  %fl = load i32, ptr @rg_rlen, align 4
  %empty = icmp eq i32 %fl, 0
  br i1 %empty, label %dot, label %ok
dot:
  store i8 46, ptr @rg_rpath, align 1
  store i32 1, ptr @rg_rlen, align 4
  br label %ok
ok:
  ret i64 0
toolong:
  ret i64 -36
}

; ── Files ────────────────────────────────────────────────────
@rg_fdout = internal global i32 0

; open (path, length, flags, mode): a file descriptor or -errno. Flags as on
; Linux: access 0 read, 1 write, 2 both; 64 create, 128 exclusive, 512
; truncate, 1024 append, 2048 non-blocking, 65536 directory.
define i64 @__rg_pal_open(i64 %p, i64 %n, i64 %flags, i64 %mode) {
entry:
  %r = call i64 @rg_resolve(i64 %p, i64 %n)
  %bad = icmp ne i64 %r, 0
  br i1 %bad, label %fail, label %go
fail:
  ret i64 %r
go:
  %creat = and i64 %flags, 64
  %excl = and i64 %flags, 128
  %trunc = and i64 %flags, 512
  %dir = and i64 %flags, 65536
  %o1 = icmp ne i64 %creat, 0
  %o2 = icmp ne i64 %dir, 0
  %o4 = icmp ne i64 %excl, 0
  %o8 = icmp ne i64 %trunc, 0
  %v1 = select i1 %o1, i32 1, i32 0
  %v2 = select i1 %o2, i32 2, i32 0
  %v4 = select i1 %o4, i32 4, i32 0
  %v8 = select i1 %o8, i32 8, i32 0
  %a = or i32 %v1, %v2
  %b = or i32 %a, %v4
  %oflags = or i32 %b, %v8
  %app = and i64 %flags, 1024
  %nb = and i64 %flags, 2048
  %f1 = icmp ne i64 %app, 0
  %f4 = icmp ne i64 %nb, 0
  %w1 = select i1 %f1, i32 1, i32 0
  %w4 = select i1 %f4, i32 4, i32 0
  %fdflags = or i32 %w1, %w4
  %acc = and i64 %flags, 3
  %rd = icmp ne i64 %acc, 1
  %wr = icmp ne i64 %acc, 0
  ; rights by the access mode, as a host opens a file to write for any right that changes it: to read, fd_read (bit 1) and fd_readdir (14); to
  ; write, fd_write (6), fd_allocate (8) and fd_filestat_set_size (22); and with both the others of a file or a folder, bits 2 to 27
  %rr = select i1 %rd, i64 16386, i64 0
  %rw = select i1 %wr, i64 4194624, i64 0
  %rrw = or i64 %rr, %rw
  %rights = or i64 %rrw, 264224444
  %fd = load i32, ptr @rg_rfd, align 4
  %path = ptrtoint ptr @rg_rpath to i32
  %len = load i32, ptr @rg_rlen, align 4
  %out = ptrtoint ptr @rg_fdout to i32
  %e = call i32 @wasi_path_open(i32 %fd, i32 1, i32 %path, i32 %len, i32 %oflags, i64 %rights, i64 %rights, i32 %fdflags, i32 %out)
  %err = icmp ne i32 %e, 0
  br i1 %err, label %werr, label %okfd
werr:
  %x = call i64 @rg_errno(i32 %e)
  ret i64 %x
okfd:
  %nfd = load i32, ptr @rg_fdout, align 4
  %nfd64 = zext i32 %nfd to i64
  ret i64 %nfd64
}

; close (fd): 0 or -errno.
define i64 @__rg_pal_close(i64 %fd) {
  %f = trunc i64 %fd to i32
  %e = call i32 @wasi_fd_close(i32 %f)
  %r = call i64 @rg_errno(i32 %e)
  ret i64 %r
}

; One path operation: 0 make a folder, 1 remove a folder, 2 remove a file.
define internal i64 @rg_path_op(i64 %op, i64 %p, i64 %n) {
entry:
  %r = call i64 @rg_resolve(i64 %p, i64 %n)
  %bad = icmp ne i64 %r, 0
  br i1 %bad, label %fail, label %go
fail:
  ret i64 %r
go:
  %fd = load i32, ptr @rg_rfd, align 4
  %path = ptrtoint ptr @rg_rpath to i32
  %len = load i32, ptr @rg_rlen, align 4
  switch i64 %op, label %unlink [ i64 0, label %mkdir
                                  i64 1, label %rmdir ]
mkdir:
  %e0 = call i32 @wasi_path_create_directory(i32 %fd, i32 %path, i32 %len)
  br label %done
rmdir:
  %e1 = call i32 @wasi_path_remove_directory(i32 %fd, i32 %path, i32 %len)
  br label %done
unlink:
  %e2 = call i32 @wasi_path_unlink_file(i32 %fd, i32 %path, i32 %len)
  br label %done
done:
  %e = phi i32 [ %e0, %mkdir ], [ %e1, %rmdir ], [ %e2, %unlink ]
  %x = call i64 @rg_errno(i32 %e)
  ret i64 %x
}

define i64 @__rg_pal_mkdir(i64 %p, i64 %n, i64 %mode) {
  %r = call i64 @rg_path_op(i64 0, i64 %p, i64 %n)
  ret i64 %r
}

define i64 @__rg_pal_rmdir(i64 %p, i64 %n) {
  %r = call i64 @rg_path_op(i64 1, i64 %p, i64 %n)
  ret i64 %r
}

define i64 @__rg_pal_unlink(i64 %p, i64 %n) {
  %r = call i64 @rg_path_op(i64 2, i64 %p, i64 %n)
  ret i64 %r
}

; rename (from, from length, to, to length): 0 or -errno.
@rg_rpath2 = internal global [4096 x i8] zeroinitializer

define i64 @__rg_pal_rename(i64 %p, i64 %n, i64 %q, i64 %m) {
entry:
  %r = call i64 @rg_resolve(i64 %q, i64 %m)
  %bad = icmp ne i64 %r, 0
  br i1 %bad, label %fail, label %second
second:
  %fd2 = load i32, ptr @rg_rfd, align 4
  %len2 = load i32, ptr @rg_rlen, align 4
  %d2 = ptrtoint ptr @rg_rpath2 to i64
  %s1 = ptrtoint ptr @rg_rpath to i64
  %l2 = zext i32 %len2 to i64
  call void @rg_copy(i64 %d2, i64 %s1, i64 %l2)
  %r2 = call i64 @rg_resolve(i64 %p, i64 %n)
  %bad2 = icmp ne i64 %r2, 0
  br i1 %bad2, label %fail2, label %go
fail:
  ret i64 %r
fail2:
  ret i64 %r2
go:
  %fd1 = load i32, ptr @rg_rfd, align 4
  %len1 = load i32, ptr @rg_rlen, align 4
  %p1 = ptrtoint ptr @rg_rpath to i32
  %p2 = ptrtoint ptr @rg_rpath2 to i32
  %e = call i32 @wasi_path_rename(i32 %fd1, i32 %p1, i32 %len1, i32 %fd2, i32 %p2, i32 %len2)
  %x = call i64 @rg_errno(i32 %e)
  ret i64 %x
}

; stat (path, length, out, through): 0 or -errno. A link at the end of the path is told of itself, or, with `through` 1, what it leads to.
; out[0] kind (1 file, 2 folder, 3 link, 4 fifo, 5 socket, 6 block, 7 char,
; 0 unknown), out[1] links, out[2] size, out[3] mtime (s), out[4] mode bits
; (0: unknown on this system).
@rg_fst = internal global [8 x i64] zeroinitializer

define i64 @__rg_pal_stat(i64 %p, i64 %n, i64 %out, i64 %through) {
entry:
  %r = call i64 @rg_resolve(i64 %p, i64 %n)
  %bad = icmp ne i64 %r, 0
  br i1 %bad, label %fail, label %go
fail:
  ret i64 %r
go:
  %x = call i64 @rg_seen(i64 %through)
  %err = icmp ne i64 %x, 0
  br i1 %err, label %werr, label %fill
werr:
  ret i64 %x
fill:
  %tp = getelementptr inbounds [8 x i64], ptr @rg_fst, i32 0, i32 2
  %t8 = load i8, ptr %tp, align 8
  %kind = call i64 @rg_kind(i8 %t8)
  %op = inttoptr i64 %out to ptr
  store i64 %kind, ptr %op, align 8
  %nlp = getelementptr inbounds [8 x i64], ptr @rg_fst, i32 0, i32 3
  %nl = load i64, ptr %nlp, align 8
  %o1 = getelementptr inbounds i64, ptr %op, i64 1
  store i64 %nl, ptr %o1, align 8
  %szp = getelementptr inbounds [8 x i64], ptr @rg_fst, i32 0, i32 4
  %sz = load i64, ptr %szp, align 8
  %o2 = getelementptr inbounds i64, ptr %op, i64 2
  store i64 %sz, ptr %o2, align 8
  %mtp = getelementptr inbounds [8 x i64], ptr @rg_fst, i32 0, i32 6
  %mt = load i64, ptr %mtp, align 8
  %mts = udiv i64 %mt, 1000000000
  %o3 = getelementptr inbounds i64, ptr %op, i64 3
  store i64 %mts, ptr %o3, align 8
  %o4 = getelementptr inbounds i64, ptr %op, i64 4
  store i64 0, ptr %o4, align 8
  ret i64 0
}

; What the resolved path names, at `rg_fst`: 0, or -errno. A link is told of itself, or, with `through` 1, what it leads to.
define internal i64 @rg_seen(i64 %through) {
  %fd = load i32, ptr @rg_rfd, align 4
  %path = ptrtoint ptr @rg_rpath to i32
  %len = load i32, ptr @rg_rlen, align 4
  %buf = ptrtoint ptr @rg_fst to i32
  %how = trunc i64 %through to i32
  %e = call i32 @wasi_path_filestat_get(i32 %fd, i32 %how, i32 %path, i32 %len, i32 %buf)
  %x = call i64 @rg_errno(i32 %e)
  ret i64 %x
}

define internal i64 @rg_kind(i8 %t) {
entry:
  switch i8 %t, label %unknown [ i8 4, label %file
                                 i8 3, label %dir
                                 i8 7, label %link
                                 i8 6, label %sock
                                 i8 5, label %sock
                                 i8 1, label %block
                                 i8 2, label %char ]
file:
  ret i64 1
dir:
  ret i64 2
link:
  ret i64 3
sock:
  ret i64 5
block:
  ret i64 6
char:
  ret i64 7
unknown:
  ret i64 0
}

; readlink (path, length, buffer, capacity): the bytes of the target, or -errno.
@rg_used = internal global i32 0

define i64 @__rg_pal_readlink(i64 %p, i64 %n, i64 %buf, i64 %cap) {
entry:
  %r = call i64 @rg_resolve(i64 %p, i64 %n)
  %bad = icmp ne i64 %r, 0
  br i1 %bad, label %fail, label %go
fail:
  ret i64 %r
go:
  %fd = load i32, ptr @rg_rfd, align 4
  %path = ptrtoint ptr @rg_rpath to i32
  %len = load i32, ptr @rg_rlen, align 4
  %b = trunc i64 %buf to i32
  %c = trunc i64 %cap to i32
  %u = ptrtoint ptr @rg_used to i32
  %e = call i32 @wasi_path_readlink(i32 %fd, i32 %path, i32 %len, i32 %b, i32 %c, i32 %u)
  %err = icmp ne i32 %e, 0
  br i1 %err, label %werr, label %ok
werr:
  %x = call i64 @rg_errno(i32 %e)
  ret i64 %x
ok:
  %used = load i32, ptr @rg_used, align 4
  %u64 = zext i32 %used to i64
  ret i64 %u64
}

; list dir (path, length, buffer, capacity): the entry names, each followed
; by a NUL byte, in the order the system gives them ("." and ".." left out).
; The result is the bytes they need; they are written only when they fit.
; -errno when the folder cannot be read.
; The system reads a folder from its start up to where the last block ended, each time it is asked: each block is
; twice the one before, so a folder of n names is read as many times as n has digits, not n times.
define i64 @__rg_pal_list_dir(i64 %p, i64 %n, i64 %buf, i64 %cap) {
entry:
  %fd = call i64 @__rg_pal_open(i64 %p, i64 %n, i64 65536, i64 0)
  %bad = icmp slt i64 %fd, 0
  br i1 %bad, label %fail, label %go
fail:
  ret i64 %fd
go:
  %fd32 = trunc i64 %fd to i32
  %u = ptrtoint ptr @rg_used to i32
  br label %batch
batch:
  %room = phi i64 [ 4096, %go ], [ %room2, %bdone ]
  %cookie = phi i64 [ 0, %go ], [ %ck, %bdone ]
  %need = phi i64 [ 0, %go ], [ %nd, %bdone ]
  %tmp = call i64 @rg_alloc(i64 %room)
  %t32 = trunc i64 %tmp to i32
  %room32 = trunc i64 %room to i32
  %e = call i32 @wasi_fd_readdir(i32 %fd32, i32 %t32, i32 %room32, i64 %cookie, i32 %u)
  %err = icmp ne i32 %e, 0
  br i1 %err, label %finish, label %parse
parse:
  %used = load i32, ptr @rg_used, align 4
  %used64 = zext i32 %used to i64
  %end = add i64 %tmp, %used64
  br label %ent
ent:
  %q = phi i64 [ %tmp, %parse ], [ %qn, %advance ]
  %nd = phi i64 [ %need, %parse ], [ %nd2, %advance ]
  %ck = phi i64 [ %cookie, %parse ], [ %next, %advance ]
  %hdr_end = add i64 %q, 24
  %hfits = icmp ule i64 %hdr_end, %end
  br i1 %hfits, label %rdent, label %bdone_partial
rdent:
  %qp = inttoptr i64 %q to ptr
  %next = load i64, ptr %qp, align 1
  %nlp = getelementptr inbounds i8, ptr %qp, i64 16
  %nl32 = load i32, ptr %nlp, align 1
  %nl = zext i32 %nl32 to i64
  %name = add i64 %q, 24
  %nend = add i64 %name, %nl
  %nfits = icmp ule i64 %nend, %end
  br i1 %nfits, label %useent, label %bdone_partial
useent:
  %skip = call i1 @rg_dots(i64 %name, i64 %nl)
  br i1 %skip, label %advance_skip, label %add
add:
  %nl1 = add i64 %nl, 1
  %after = add i64 %nd, %nl1
  %fit = icmp sle i64 %after, %cap
  br i1 %fit, label %copy, label %advance_add
copy:
  %dst = add i64 %buf, %nd
  call void @rg_copy(i64 %dst, i64 %name, i64 %nl)
  %zp0 = add i64 %dst, %nl
  %zp = inttoptr i64 %zp0 to ptr
  store i8 0, ptr %zp, align 1
  br label %advance_add
advance_add:
  br label %advance
advance_skip:
  br label %advance
advance:
  %nd2 = phi i64 [ %after, %advance_add ], [ %nd, %advance_skip ]
  %qn = add i64 %nend, 0
  br label %ent
bdone_partial:
  ; a full buffer means more entries: read again from the last cookie
  %full = icmp eq i32 %used, %room32
  call void @rg_free(i64 %tmp)
  br i1 %full, label %bdone, label %finish_ok
bdone:
  %room2 = shl i64 %room, 1
  br label %batch
finish_ok:
  %c = call i64 @__rg_pal_close(i64 %fd)
  ret i64 %nd
finish:
  call void @rg_free(i64 %tmp)
  %c2 = call i64 @__rg_pal_close(i64 %fd)
  %x = call i64 @rg_errno(i32 %e)
  ret i64 %x
}

; 1 for the names "." and "..".
define internal i1 @rg_dots(i64 %p, i64 %n) {
entry:
  %pp = inttoptr i64 %p to ptr
  %c0 = load i8, ptr %pp, align 1
  %d0 = icmp eq i8 %c0, 46
  %n1 = icmp eq i64 %n, 1
  %n2 = icmp eq i64 %n, 2
  %p1 = getelementptr inbounds i8, ptr %pp, i64 1
  %c1 = load i8, ptr %p1, align 1
  %d1 = icmp eq i8 %c1, 46
  %one = and i1 %d0, %n1
  %two0 = and i1 %d0, %d1
  %two = and i1 %two0, %n2
  %r = or i1 %one, %two
  ret i1 %r
}

; ── Working directory ────────────────────────────────────────
; getcwd (buffer, capacity): the bytes of the working directory, written
; when they fit; -errno when the program went to one that is no longer there.
define i64 @__rg_pal_getcwd(i64 %buf, i64 %cap) {
entry:
  %fd = load i32, ptr @rg_cwd_fd, align 4
  %moved = icmp sge i32 %fd, 0
  br i1 %moved, label %went, label %host
went:
  call void @rg_put_went()
  %there = call i64 @rg_folder()
  switch i64 %there, label %from [ i64 -2, label %gone
                                   i64 -20, label %gone ]
gone:
  ret i64 %there
from:
  ; its text: that of the folder of the host it lies in, and the way from there, which is `.` for that folder itself
  store i32 0, ptr @rg_rlen, align 4
  %root = load i32, ptr @rg_pre_root, align 4
  %inroot = icmp eq i32 %fd, %root
  br i1 %inroot, label %top, label %under
top:
  %s = ptrtoint ptr @rg_slash to i64
  %ok1 = call i1 @rg_rput(i64 %s, i64 1)
  br label %way
under:
  %ok2 = call i1 @rg_put_host_cwd()
  br label %way
way:
  %okf = phi i1 [ %ok1, %top ], [ %ok2, %under ]
  %l = load i32, ptr @rg_cwd_len, align 4
  %c0 = load i8, ptr @rg_cwd, align 1
  %one = icmp eq i32 %l, 1
  %dot = icmp eq i8 %c0, 46
  %itself = and i1 %one, %dot
  br i1 %itself, label %told, label %join
join:
  %c = ptrtoint ptr @rg_cwd to i64
  %l64 = zext i32 %l to i64
  %okj = call i1 @rg_joined(i64 %c, i64 %l64)
  %okb = and i1 %okf, %okj
  br label %told
host:
  store i32 0, ptr @rg_rlen, align 4
  %okh = call i1 @rg_put_host_cwd()
  br label %told
told:
  %fits = phi i1 [ %okf, %way ], [ %okb, %join ], [ %okh, %host ]
  br i1 %fits, label %text, label %long
long:
  ret i64 -36
text:
  %tl = load i32, ptr @rg_rlen, align 4
  %tl64 = zext i32 %tl to i64
  %room = icmp sle i64 %tl64, %cap
  br i1 %room, label %copy, label %size
copy:
  %r = ptrtoint ptr @rg_rpath to i64
  call void @rg_copy(i64 %buf, i64 %r, i64 %tl64)
  br label %size
size:
  ret i64 %tl64
}

; Whether the resolved path leads to a folder: 0, or -errno when it does not.
define internal i64 @rg_folder() {
entry:
  %x = call i64 @rg_seen(i64 1)
  %bad = icmp ne i64 %x, 0
  br i1 %bad, label %fail, label %kind
fail:
  ret i64 %x
kind:
  %tp = getelementptr inbounds [8 x i64], ptr @rg_fst, i32 0, i32 2
  %t = load i8, ptr %tp, align 8
  %k = call i64 @rg_kind(i8 %t)
  %isdir = icmp eq i64 %k, 2
  %e = select i1 %isdir, i64 0, i64 -20
  ret i64 %e
}

; Whether the last part of the resolved path is a folder the part itself names, so that `..` after it says the path before it: not `..`, and not a link,
; out of which `..` leads elsewhere.
define internal i1 @rg_last_own() {
entry:
  %l = load i32, ptr @rg_rlen, align 4
  %two = icmp sge i32 %l, 2
  br i1 %two, label %ends, label %ask
ends:
  %a = sub i32 %l, 1
  %b = sub i32 %l, 2
  %ap = getelementptr inbounds [4096 x i8], ptr @rg_rpath, i32 0, i32 %a
  %bp = getelementptr inbounds [4096 x i8], ptr @rg_rpath, i32 0, i32 %b
  %ac = load i8, ptr %ap, align 1
  %bc = load i8, ptr %bp, align 1
  %ad = icmp eq i8 %ac, 46
  %bd = icmp eq i8 %bc, 46
  %dots = and i1 %ad, %bd
  br i1 %dots, label %alone, label %ask
alone:
  %first = icmp eq i32 %b, 0
  br i1 %first, label %no, label %before
before:
  %c = sub i32 %l, 3
  %cp = getelementptr inbounds [4096 x i8], ptr @rg_rpath, i32 0, i32 %c
  %cc = load i8, ptr %cp, align 1
  %cut = icmp eq i8 %cc, 47
  br i1 %cut, label %no, label %ask
ask:
  %x = call i64 @rg_seen(i64 0)
  %bad = icmp ne i64 %x, 0
  br i1 %bad, label %no, label %kind
kind:
  %tp = getelementptr inbounds [8 x i64], ptr @rg_fst, i32 0, i32 2
  %t = load i8, ptr %tp, align 8
  %k = call i64 @rg_kind(i8 %t)
  %isdir = icmp eq i64 %k, 2
  ret i1 %isdir
no:
  ret i1 false
}

; The resolved path with no part that says nothing: no empty one, no `.`, and no `..` after a folder it can take away (`rg_last_own`). So a program that goes in
; and out of folders for ever keeps a short path, and `getcwd` says it as a system does. It is read from the second path and written again from its start, never longer.
define internal void @rg_shortened() {
entry:
  %n = load i32, ptr @rg_rlen, align 4
  %n64 = zext i32 %n to i64
  %from = ptrtoint ptr @rg_rpath2 to i64
  %to = ptrtoint ptr @rg_rpath to i64
  call void @rg_copy(i64 %from, i64 %to, i64 %n64)
  store i32 0, ptr @rg_rlen, align 4
  br label %part
part:
  %i = phi i32 [ 0, %entry ], [ %i1, %next ]
  %some = icmp slt i32 %i, %n
  br i1 %some, label %scan, label %done
scan:
  %j = phi i32 [ %i, %part ], [ %j1, %inside ]
  %in = icmp slt i32 %j, %n
  br i1 %in, label %test, label %cut
test:
  %jp = getelementptr inbounds [4096 x i8], ptr @rg_rpath2, i32 0, i32 %j
  %jc = load i8, ptr %jp, align 1
  %slash = icmp eq i8 %jc, 47
  br i1 %slash, label %cut, label %inside
inside:
  %j1 = add i32 %j, 1
  br label %scan
cut:
  %l = sub i32 %j, %i
  %i1 = add i32 %j, 1
  %ap = getelementptr inbounds [4096 x i8], ptr @rg_rpath2, i32 0, i32 %i
  %a = load i8, ptr %ap, align 1
  %ad = icmp eq i8 %a, 46
  switch i32 %l, label %put [ i32 0, label %next
                              i32 1, label %one
                              i32 2, label %two ]
one:
  br i1 %ad, label %next, label %put
two:
  %bi = add i32 %i, 1
  %bp = getelementptr inbounds [4096 x i8], ptr @rg_rpath2, i32 0, i32 %bi
  %b = load i8, ptr %bp, align 1
  %bd = icmp eq i8 %b, 46
  %dots = and i1 %ad, %bd
  br i1 %dots, label %up, label %put
up:
  %r = load i32, ptr @rg_rlen, align 4
  %top = icmp eq i32 %r, 0
  br i1 %top, label %put, label %own
own:
  %may = call i1 @rg_last_own()
  br i1 %may, label %back, label %put
back:
  %k = phi i32 [ %r, %own ], [ %k1, %look ]
  %start = icmp eq i32 %k, 0
  br i1 %start, label %less, label %look
look:
  %k1 = sub i32 %k, 1
  %kp = getelementptr inbounds [4096 x i8], ptr @rg_rpath, i32 0, i32 %k1
  %kc = load i8, ptr %kp, align 1
  %ks = icmp eq i8 %kc, 47
  br i1 %ks, label %less, label %back
less:
  %kept = phi i32 [ 0, %back ], [ %k1, %look ]
  store i32 %kept, ptr @rg_rlen, align 4
  br label %next
put:
  %i64 = zext i32 %i to i64
  %l64 = zext i32 %l to i64
  %p = add i64 %from, %i64
  %held = load i32, ptr @rg_rlen, align 4
  %first = icmp eq i32 %held, 0
  br i1 %first, label %start1, label %join
start1:
  %ok1 = call i1 @rg_rput(i64 %p, i64 %l64)
  br label %next
join:
  %ok2 = call i1 @rg_joined(i64 %p, i64 %l64)
  br label %next
next:
  br label %part
done:
  %e = load i32, ptr @rg_rlen, align 4
  %empty = icmp eq i32 %e, 0
  br i1 %empty, label %here, label %out
here:
  ; the folder of the host itself
  store i8 46, ptr @rg_rpath, align 1
  store i32 1, ptr @rg_rlen, align 4
  br label %out
out:
  ret void
}

; chdir (path, length): 0, or -errno when the path leads to no folder. The working directory is the path as it was resolved, in the folder of
; the host it was found in: a host may give the program one folder and not the root.
define i64 @__rg_pal_chdir(i64 %p, i64 %n) {
entry:
  %r = call i64 @rg_resolve(i64 %p, i64 %n)
  %bad = icmp ne i64 %r, 0
  br i1 %bad, label %fail, label %look
fail:
  ret i64 %r
look:
  %x = call i64 @rg_folder()
  %none = icmp ne i64 %x, 0
  br i1 %none, label %refused, label %set
refused:
  ret i64 %x
set:
  call void @rg_shortened()
  %fd = load i32, ptr @rg_rfd, align 4
  store i32 %fd, ptr @rg_cwd_fd, align 4
  %l = load i32, ptr @rg_rlen, align 4
  store i32 %l, ptr @rg_cwd_len, align 4
  %l64 = zext i32 %l to i64
  %d = ptrtoint ptr @rg_cwd to i64
  %s = ptrtoint ptr @rg_rpath to i64
  call void @rg_copy(i64 %d, i64 %s, i64 %l64)
  ret i64 0
}

; poll (fd, events, ms): waits until an event of fd comes or ms milliseconds pass (ms < 0: no limit). The events
; asked for are 1, it can be read, and 4, it can be written; 8, a fault of the other end, and 16, the other end closed,
; come asked or not. Gives the set of those that came, 0 when the time passed, or -errno (-9: fd is not open). A
; negative fd only waits.
; The system here tells of the other end only beside a read or a write: a wait for neither is refused (-95).
; A subscription is 48 bytes, the clock, the read and the write at most; its number is the event it asks for, 0 the clock.
@rg_psub = internal global [18 x i64] zeroinitializer
@rg_pevt = internal global [12 x i64] zeroinitializer

; The subscription at s to an event of fd, by its number and the word of the system for it.
define internal void @rg_poll_ask(i64 %s, i64 %event, i64 %word, i64 %fd) {
  call void @rg_st(i64 %s, i64 %event)
  %w = add i64 %s, 8
  call void @rg_st(i64 %w, i64 %word)
  %f = add i64 %s, 16
  call void @rg_st(i64 %f, i64 %fd)
  ret void
}

define i64 @__rg_pal_poll(i64 %fd, i64 %events, i64 %ms) {
entry:
  %base = ptrtoint ptr @rg_psub to i64
  call void @rg_fill(i64 %base, i8 0, i64 144)
  %hasfd = icmp sge i64 %fd, 0
  %asked = and i64 %events, 5
  %neither = icmp eq i64 %asked, 0
  %no = and i1 %hasfd, %neither
  br i1 %no, label %refused, label %time
refused:
  ret i64 -95
time:
  %timed = icmp sge i64 %ms, 0
  br i1 %timed, label %clock, label %file
clock:
  %c1 = add i64 %base, 16
  call void @rg_st(i64 %c1, i64 1)
  %ns = mul i64 %ms, 1000000
  %c3 = add i64 %base, 24
  call void @rg_st(i64 %c3, i64 %ns)
  %c4 = add i64 %base, 32
  call void @rg_st(i64 %c4, i64 1000)
  br label %file
file:
  %n0 = phi i64 [ 0, %time ], [ 1, %clock ]
  br i1 %hasfd, label %reads, label %call
reads:
  %rd = and i64 %events, 1
  %isrd = icmp ne i64 %rd, 0
  br i1 %isrd, label %read, label %writes
read:
  %ro = mul i64 %n0, 48
  %rs = add i64 %base, %ro
  call void @rg_poll_ask(i64 %rs, i64 1, i64 1, i64 %fd)
  %n1 = add i64 %n0, 1
  br label %writes
writes:
  %n2 = phi i64 [ %n0, %reads ], [ %n1, %read ]
  %wr = and i64 %events, 4
  %iswr = icmp ne i64 %wr, 0
  br i1 %iswr, label %write, label %call
write:
  %wo = mul i64 %n2, 48
  %ws = add i64 %base, %wo
  call void @rg_poll_ask(i64 %ws, i64 4, i64 2, i64 %fd)
  %n3 = add i64 %n2, 1
  br label %call
call:
  %n = phi i64 [ %n0, %file ], [ %n2, %writes ], [ %n3, %write ]
  %none = icmp eq i64 %n, 0
  br i1 %none, label %zero, label %wait
wait:
  %si = ptrtoint ptr @rg_psub to i32
  %ei = ptrtoint ptr @rg_pevt to i32
  %ni = ptrtoint ptr @rg_nevt to i32
  %n32 = trunc i64 %n to i32
  %e = call i32 @wasi_poll_oneoff(i32 %si, i32 %ei, i32 %n32, i32 %ni)
  %bad = icmp ne i32 %e, 0
  br i1 %bad, label %err, label %scan
err:
  %x = call i64 @rg_errno(i32 %e)
  ret i64 %x
zero:
  ret i64 0
scan:
  %got32 = load i32, ptr @rg_nevt, align 4
  %got = zext i32 %got32 to i64
  %eb = ptrtoint ptr @rg_pevt to i64
  br label %loop
loop:
  %k = phi i64 [ 0, %scan ], [ %k1, %next ]
  %set = phi i64 [ 0, %scan ], [ %set1, %next ]
  %more = icmp ult i64 %k, %got
  br i1 %more, label %body, label %all
all:
  ret i64 %set
body:
  %eo = mul i64 %k, 32
  %ea = add i64 %eb, %eo
  %event = call i64 @rg_ld(i64 %ea)
  %isfd = icmp ne i64 %event, 0
  br i1 %isfd, label %ready, label %next
ready:
  %erra = add i64 %ea, 8
  %ew = call i64 @rg_ld(i64 %erra)
  %code = and i64 %ew, 65535
  %failed = icmp ne i64 %code, 0
  br i1 %failed, label %ferr, label %came
ferr:
  %c32 = trunc i64 %code to i32
  %y = call i64 @rg_errno(i32 %c32)
  ret i64 %y
came:
  %fa = add i64 %ea, 24
  %flags = call i64 @rg_ld(i64 %fa)
  %closed = and i64 %flags, 1
  %hup = shl i64 %closed, 4
  %with = or i64 %event, %hup
  br label %next
next:
  %one = phi i64 [ 0, %body ], [ %with, %came ]
  %set1 = or i64 %set, %one
  %k1 = add i64 %k, 1
  br label %loop
}

; ── Threads (ADR-0014) ───────────────────────────────────────
; wasm32 here has no threads: spawn is refused and the runtime runs every job
; on the calling thread.
define i64 @__rg_pal_thread_spawn(i64 %entry, i64 %arg, i64 %stack_top, i64 %alive, i64 %record) {
  ret i64 -38
}

; The one thread of the module: its record is this block (threads.ll), its slot 0, and no region is
; made for another. Exported: the code of a program may read a word of it (`RecordHere`, back/lir/lir).
@rg_wasm_record = global [512 x i64] zeroinitializer, align 64

define i64 @__rg_pal_slot() alwaysinline {
  ret i64 0
}

define i64 @__rg_pal_record(i64 %s) alwaysinline {
  ret i64 ptrtoint (ptr @rg_wasm_record to i64)
}

define i64 @__rg_pal_region() {
  ret i64 0
}

; span (): wasm32 runs one thread, on the shadow stack of FR-COMP-026.
define i64 @__rg_pal_span() {
  ret i64 0
}

; The smallest length of memory by itself: one page of the module.
define i64 @__rg_pal_page_unit() alwaysinline { ret i64 65536 }

; The page the memory of the module grows by. No other thread runs, so nobody asks.
define i64 @__rg_pal_page_bytes() alwaysinline {
  ret i64 65536
}

define i1 @__rg_pal_has_threads() alwaysinline {
  ret i1 false
}

; No other thread runs, so no word another writes is waited for.
define void @__rg_pal_spin() alwaysinline {
  ret void
}

define void @__rg_pal_yield() {
  ret void
}

; futex wait on the one thread: no other thread can change the word, so a word that holds the value
; sleeps out the time (-110), and one that does not gives -11 at once. A wait with no time never
; comes here: the rule of a wait that cannot end stops the program first (core/agents.ll).
define i64 @__rg_pal_futex_wait(i64 %addr, i64 %expected, i64 %timeout_ns) {
entry:
  %p = inttoptr i64 %addr to ptr
  %v = load i32, ptr %p, align 4
  %vw = zext i32 %v to i64
  %same = icmp eq i64 %vw, %expected
  %timed = icmp sge i64 %timeout_ns, 0
  %rest = and i1 %same, %timed
  br i1 %rest, label %sleep, label %changed
sleep:
  call void @__rg_pal_sleep_ns(i64 %timeout_ns)
  ret i64 -110
changed:
  ret i64 -11
}

define i64 @__rg_pal_futex_wake(i64 %addr, i64 %count) {
  ret i64 0
}

; One thread has no other to wait for.
define i1 @__rg_pal_barrier_ready() { ret i1 true }
define void @__rg_pal_barrier() { ret void }

; ── The target ───────────────────────────────────────────────
; os value, arch value: the constructors of `SysOs` and `SysArch` (core/repr.ll) of this target,
; for the entries `sys os` and `sys arch`.
declare i64 @rg_ctor_alone_Wasi()
declare i64 @rg_ctor_alone_Wasm32()

define i64 @__rg_pal_os_value() {
  %v = call i64 @rg_ctor_alone_Wasi()
  ret i64 %v
}

define i64 @__rg_pal_arch_value() {
  %v = call i64 @rg_ctor_alone_Wasm32()
  ret i64 %v
}

; processors (): wasm32 runs on one thread.
define i64 @__rg_pal_processors() {
  ret i64 1
}

; cpu word (w): the features (common/target, `FeatureMask`): wasm has one version of the code of
; the loops over elements, the plain (word 0, bit 2), and no variant of an `arch` function.
define i64 @__rg_pal_cpu_word(i64 %w) {
  %zero = icmp eq i64 %w, 0
  %v = select i1 %zero, i64 4, i64 0
  ret i64 %v
}

; ── Calls of function values ─────────────────────────────────

; The runtime calls a function value f only here, with its arguments (each taken, and f too): the
; code at the offset of the code of f takes f and then the arguments, by the program's own rule
; (A143). wasm has one rule for every call, the types of the table say what a call takes.
declare i64 @rg_fn_code(i64)

define i64 @rg_apply0(i64 %f) {
  %code = call i64 @rg_fn_code(i64 %f)
  %fp = inttoptr i64 %code to ptr
  %r = call i64 %fp(i64 %f)
  ret i64 %r
}
define i64 @rg_apply2(i64 %f, i64 %a, i64 %b) {
  %code = call i64 @rg_fn_code(i64 %f)
  %fp = inttoptr i64 %code to ptr
  %r = call i64 %fp(i64 %f, i64 %a, i64 %b)
  ret i64 %r
}
