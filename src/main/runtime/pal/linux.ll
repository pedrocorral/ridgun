; ============================================================
; src/main/runtime/pal/linux.ll
; The PAL for Linux (ADR-0008, ADR-0013): the same contract as pal/wasm32.ll, on raw
; system calls. It is one for every processor: what a processor differs in it asks of its file
; (pal/linux-x86_64.ll, pal/linux-arm64.ll), a call of the system by its name (`rg_nr_NAME`).
; Errors are -errno, as the contract says; Linux already gives them in that form.
;
; The program starts at `_start` (the file of the processor): it keeps the
; initial stack pointer (for the arguments and the environment), maps the
; first heap chunk, sets up the runtime on it (`rg_runtime_init`) and calls
; `i64 rg_program_main()`, the function every program defines (07): C
; convention, no operand. When it returns the program exits with status 0; a
; program that exits by itself (`sys exit`) never returns here. The symbol is
; declared weak so that the runtime object, linked before a program, names no
; symbol it leaves undefined.
; ============================================================

; A thread (ADR-0014): __rg_clone_thread(entry, arg, stack_top, alive, record)
; starts entry(arg) on the stack that ends at stack_top, with its thread pointer
; at its record, and gives the thread id, or -errno. When entry returns,
; the pages of its stack for faults go back to the system (madvise DONTNEED),
; its stack below the page of its last two words is unmapped (the record notes
; the stack mapped from that page up, for the next thread on the span, whose
; start writes the two words at the same place; the stack pointer is then the
; end of the stack, past its last page) and the
; thread ends; the system then writes 0 to the i32 at `alive` and wakes its
; waiters. clone flags: VM, FS, FILES, SIGHAND, THREAD, SYSVSEM, SETTLS,
; CHILD_CLEARTID.
; Every thread, the first too, runs on a region of its own (`__rg_pal_region`):
; the system's stack is 8 MiB, and a program that recurses 1 000 000 times
; without a tail call needs more. __rg_switch_stack(top, fn, arg) calls fn(arg)
; with the stack pointer at top and comes back to the old stack.
declare void @rg_copy(i64, i64, i64)
declare void @rg_fill(i64, i8, i64)
declare i64 @rg_ld(i64)
declare i64 @rg_repr_record_self_offset()
declare i64 @rg_repr_record_features_offset()
declare void @rg_st(i64, i64)
declare void @rg_runtime_init(i64)
declare void @rg_program_ended()
declare extern_weak i64 @rg_program_main()

; Where the program is, as a whole address: the one reference of the runtime to code that is not its own, so it reaches a program of any size. It is read when the program
; starts, and not known by the optimiser, which would name the function again.
@rg_program_at = internal global ptr @rg_program_main
declare i64 @__rg_clone_thread(i64, i64, i64, i64, i64)
declare i64 @__rg_switch_stack(i64, i64, i64)
declare void @__rg_sig_return()
declare i64 @rg_nr_chdir()
declare i64 @rg_nr_clock_gettime()
declare i64 @rg_nr_close()
declare i64 @rg_nr_exit_group()
declare i64 @rg_nr_futex()
declare i64 @rg_nr_membarrier()
declare i64 @rg_nr_getcwd()
declare i64 @rg_nr_getdents64()
declare i64 @rg_nr_madvise()
declare i64 @rg_nr_mkdirat()
declare i64 @rg_nr_mmap()
declare i64 @rg_nr_mprotect()
declare i64 @rg_nr_munmap()
declare i64 @rg_nr_nanosleep()
declare i64 @rg_nr_newfstatat()
declare i64 @rg_nr_openat()
declare i64 @rg_nr_ppoll()
declare i64 @rg_nr_read()
declare i64 @rg_nr_readlinkat()
declare i64 @rg_nr_renameat()
declare i64 @rg_nr_rt_sigaction()
declare i64 @rg_nr_sched_getaffinity()
declare i64 @rg_nr_sched_yield()
declare i64 @rg_nr_sigaltstack()
declare i64 @rg_nr_unlinkat()
declare i64 @rg_nr_write()
declare i64 @rg_linux_sys(i64, i64, i64, i64, i64, i64, i64)
declare i64 @rg_linux_own(i64)
declare void @rg_linux_own_set(i64)
declare i64 @rg_linux_sp()
declare i64 @rg_linux_span_first()
declare i64 @rg_linux_open_flags(i64)
declare i64 @rg_linux_stat_mode_offset()
declare i64 @rg_linux_stat_links_offset()
declare i64 @rg_linux_stat_links_mask()
declare void @rg_linux_spin()
declare i64 @rg_cpu_level()
declare i64 @rg_cpu_features(i64)

; ── System calls ─────────────────────────────────────────────
; A buffer on the stack given to the system lies above the stack pointer. The stack of a thread is
; mapped as it is used (`__rg_pal_region`), and the system answers EFAULT, not a fault, for a page
; not mapped; so before every system call, when the stack pointer is below what the thread has
; mapped (byte 344 of its record), the page under it is read: the fault maps the stack from there up
; (`rg_on_fault`), every buffer of every frame with it. Before the first thread has its record the
; thread pointer holds `rg_boot_record`, whose word is 0. The first operand is the number of the call,
; asked of the processor by the name of the call (`rg_nr_NAME`).
define internal i64 @rg_sys(i64 %nr, i64 %a, i64 %b, i64 %c, i64 %d, i64 %e, i64 %f) alwaysinline {
entry:
  %lo = call i64 @rg_linux_own(i64 344)
  %sp = call i64 @rg_linux_sp()
  %below = icmp ult i64 %sp, %lo
  br i1 %below, label %touch, label %call
touch:
  %tp = inttoptr i64 %sp to ptr
  %tv = load volatile i8, ptr %tp, align 1
  br label %call
call:
  %r = call i64 @rg_linux_sys(i64 %nr, i64 %a, i64 %b, i64 %c, i64 %d, i64 %e, i64 %f)
  ret i64 %r
}

; The raw system call: the primitive under the process builtins, execve and the sockets
; of posix/posix.ll, which give it a number by its name, and under `sys call`, whose number is the
; program's own word and goes to the system as it is.
define i64 @__rg_pal_syscall(i64 %nr, i64 %a, i64 %b, i64 %c, i64 %d, i64 %e, i64 %f) {
  %r = call i64 @rg_sys(i64 %nr, i64 %a, i64 %b, i64 %c, i64 %d, i64 %e, i64 %f)
  ret i64 %r
}

; The address of the array of environment pointers the program started with.
define i64 @__rg_pal_envp() {
  %sp = load i64, ptr @rg_sp, align 8
  %argc = call i64 @rg_ld(i64 %sp)
  %n8 = shl i64 %argc, 3
  %e0 = add i64 %sp, %n8
  %e = add i64 %e0, 16
  ret i64 %e
}

; ── Start ────────────────────────────────────────────────────
@rg_sp = internal global i64 0

@rg_boot_record = internal global [64 x i64] zeroinitializer, align 4096

; The spans below are cut into pages of 4096 bytes. A system built for pages of 16 or 64 KiB, as one for
; ARM64 may be, cannot map them so: the program says it and ends, before it has touched anything.
define void @__rg_linux_start(i64 %sp) noreturn {
  %boot = ptrtoint ptr @rg_boot_record to i64
  call void @rg_linux_own_set(i64 %boot)
  store i64 %sp, ptr @rg_sp, align 8
  %page = call i64 @rg_linux_aux(i64 6)
  %wide = icmp ugt i64 %page, 4096
  br i1 %wide, label %pages, label %small
pages:
  call void @rg_fatal(ptr @rg_msg_pages, i64 96)
  unreachable
small:
  call void @rg_vdso_init()
  %st = call i64 @__rg_pal_region()
  %stbad = icmp eq i64 %st, 0
  br i1 %stbad, label %nostack, label %onstack
nostack:
  call void @rg_fatal(ptr @rg_msg_nostack, i64 42)
  unreachable
onstack:
  %so = call i64 @rg_repr_record_self_offset()
  %selfp = add i64 %st, %so
  %selfq = inttoptr i64 %selfp to ptr
  store i64 %st, ptr %selfq, align 8
  call void @rg_linux_own_set(i64 %st)
  %act = ptrtoint ptr @rg_fault_act to i64
  %nr1 = call i64 @rg_nr_rt_sigaction()
  %sa = call i64 @rg_sys(i64 %nr1, i64 11, i64 %act, i64 0, i64 8, i64 0, i64 0)
  %span = call i64 @__rg_pal_span()
  %top = add i64 %st, %span
  %r = call i64 @__rg_switch_stack(i64 %top, i64 ptrtoint (ptr @rg_run_program to i64), i64 0)
  call void @__rg_pal_exit(i64 0)
  unreachable
}

@rg_msg_nostack = private constant [42 x i8] c"the system gives no memory for the program"
@rg_msg_pages = private constant [96 x i8] c"the system has pages of more than 4096 bytes, and a program of Ridgun runs on pages of 4096 only"
declare void @rg_fatal(ptr, i64)

; The span of a thread, the first too: 1 GiB of addresses the runtime keeps for it (a call 1 000 000
; deep on every thread, FR-COMP-026), of which only what is used is mapped, so the address space a
; program takes is what its stacks use. In bytes from its start:
;   0 the record of the thread (a page); 4096 a guard page; 8192 the stack the thread runs its faults
;   on (64 KiB); 73728 the end of the stack, never mapped: a fault there is a stack that ran out (1
;   MiB, more than any frame of L); 1122304 to the end, the stack, mapped from the top down as it
;   grows (`rg_on_fault`). Byte 344 of the record holds the lowest address of the stack mapped.
define i64 @__rg_pal_span() alwaysinline {
  ret i64 1073741824
}

; The runtime makes every mapping of the process but the heap's (which the system places from the
; top of the address space down): the spans are placed from `rg_linux_span_first` up, one after the other, so no
; mapping of the runtime lands in the addresses a span keeps. Each piece of a span is mapped where it
; must lie or not at all (MAP_FIXED_NOREPLACE): a place taken by anything is passed for the next span.
; `rg_span_next` counts the bytes of those handed out.
@rg_span_next = internal global i64 0

; region (): a new span (above), its record, its stack for faults and the top 256 KiB of its stack
; mapped; 0 when the system gives no memory.
define i64 @__rg_pal_region() {
entry:
  br label %try
try:
  %out = atomicrmw add ptr @rg_span_next, i64 1073741824 acq_rel
  %first = call i64 @rg_linux_span_first()
  %b = add i64 %first, %out
  %low = call i64 @rg_map_at(i64 %b, i64 73728)
  %lowok = icmp eq i64 %low, %b
  br i1 %lowok, label %top, label %lowno
lowno:
  %taken = icmp eq i64 %low, 1
  br i1 %taken, label %try, label %none
top:
  %ts = add i64 %b, 1073479680
  %t = call i64 @rg_map_at(i64 %ts, i64 262144)
  %topok = icmp eq i64 %t, %ts
  br i1 %topok, label %made, label %topno
topno:
  %nr2 = call i64 @rg_nr_munmap()
  %u = call i64 @rg_sys(i64 %nr2, i64 %b, i64 73728, i64 0, i64 0, i64 0, i64 0)
  %ttaken = icmp eq i64 %t, 1
  br i1 %ttaken, label %try, label %none
made:
  %g = add i64 %b, 4096
  %nr3 = call i64 @rg_nr_mprotect()
  %pr = call i64 @rg_sys(i64 %nr3, i64 %g, i64 4096, i64 0, i64 0, i64 0, i64 0)
  %sp = call i64 @__rg_pal_sparse(i64 %ts, i64 262144)
  %lop = add i64 %b, 344
  %lo = inttoptr i64 %lop to ptr
  store i64 %ts, ptr %lo, align 8
  ret i64 %b
none:
  ret i64 0
}

; map at (addr, bytes): addr when that many bytes are mapped there (readable, writable, private,
; mapped when touched), 1 when something lies there already, 0 when the system gives no memory. A
; system that takes the address as a hint and maps elsewhere has its mapping given back: taken.
define internal i64 @rg_map_at(i64 %a, i64 %n) {
entry:
  %nr4 = call i64 @rg_nr_mmap()
  %m = call i64 @rg_sys(i64 %nr4, i64 %a, i64 %n, i64 3, i64 1064994, i64 -1, i64 0)
  %there = icmp eq i64 %m, %a
  br i1 %there, label %got, label %not
got:
  ret i64 %a
not:
  %isaddr = icmp ult i64 %m, -4095
  br i1 %isaddr, label %elsewhere, label %err
elsewhere:
  %nr5 = call i64 @rg_nr_munmap()
  %u = call i64 @rg_sys(i64 %nr5, i64 %m, i64 %n, i64 0, i64 0, i64 0, i64 0)
  ret i64 1
err:
  %exists = icmp eq i64 %m, -17
  %r = select i1 %exists, i64 1, i64 0
  ret i64 %r
}

; A fault of a thread, run on its stack for faults (the stack itself may be what is spent), by
; where it lies in the span of the thread (whose start the record keeps at byte 336):
; - below the stack mapped and above its end: the stack grows; at least 64 KiB more is mapped,
;   down to the page of the fault, and the thread goes on;
; - at the end of the stack: the stack ran out; the program stops and says so, status 1;
; - when the system gives no memory for the stack, the program stops and says that;
; - anywhere else: no fault of a stack; the signal gets its own action back, and the fault, run
;   again, takes it. It was no stack: memory was touched where the program has no right to it (a constant or
;   the code written, FR-COMP-049), which is said first.
@rg_msg_stack = private constant [100 x i8] c"the stack of a thread ran out: a call went deeper than the stack holds (a function that never stops)"
@rg_msg_rights = private constant [122 x i8] c"runtime error: memory was read or written where the program has no right to it: a fault of the compiler or of the runtime\0A"
@rg_msg_stack_mem = private constant [52 x i8] c"the system gives no memory for the stack of a thread"
@rg_fault_act = private constant [4 x i64] [i64 ptrtoint (ptr @rg_on_fault to i64), i64 201326596, i64 ptrtoint (ptr @__rg_sig_return to i64), i64 0]
@rg_fault_default = private constant [4 x i64] [i64 0, i64 0, i64 0, i64 0]
define internal void @rg_on_fault(i32 %sig, ptr %info, ptr %ctx) {
entry:
  %ap = getelementptr inbounds i8, ptr %info, i64 16
  %addr = load i64, ptr %ap, align 8
  %ro = call i64 @rg_repr_record_self_offset()
  %rec = call i64 @rg_linux_own(i64 %ro)
  %end = add i64 %rec, 73728
  %bottom = add i64 %rec, 1122304
  %mlp = add i64 %rec, 344
  %mlq = inttoptr i64 %mlp to ptr
  %mapped = load i64, ptr %mlq, align 8
  %ge = icmp uge i64 %addr, %end
  %lt = icmp ult i64 %addr, %bottom
  %ran = and i1 %ge, %lt
  br i1 %ran, label %spent, label %grows
spent:
  call void @rg_fatal(ptr @rg_msg_stack, i64 100)
  unreachable
grows:
  %inb = icmp uge i64 %addr, %bottom
  %inm = icmp ult i64 %addr, %mapped
  %grow = and i1 %inb, %inm
  br i1 %grow, label %more, label %other
more:
  %pg = and i64 %addr, -4096
  %want = sub i64 %pg, 61440
  %deep = icmp ult i64 %want, %bottom
  %from = select i1 %deep, i64 %bottom, i64 %want
  %len = sub i64 %mapped, %from
  %m = call i64 @rg_map_at(i64 %from, i64 %len)
  %ok = icmp eq i64 %m, %from
  br i1 %ok, label %grown, label %nomem
grown:
  store i64 %from, ptr %mlq, align 8
  ret void
nomem:
  call void @rg_fatal(ptr @rg_msg_stack_mem, i64 52)
  unreachable
other:
  %mr = ptrtoint ptr @rg_msg_rights to i64
  %w = call i64 @__rg_pal_write(i64 2, i64 %mr, i64 122)
  %d = ptrtoint ptr @rg_fault_default to i64
  %nr6 = call i64 @rg_nr_rt_sigaction()
  %r = call i64 @rg_sys(i64 %nr6, i64 11, i64 %d, i64 0, i64 8, i64 0, i64 0)
  ret void
}

; thread ready (): the calling thread runs its faults on the 64 KiB of its region after the first
; guard page (sigaltstack), so that a stack spent can still say so. Every thread calls it first: the
; first thread before the program, a worker before its entry.
define void @__rg_pal_thread_ready() {
  %ss = alloca [3 x i64], align 8
  %ro = call i64 @rg_repr_record_self_offset()
  %rec = call i64 @rg_linux_own(i64 %ro)
  %lo = add i64 %rec, 8192
  store i64 %lo, ptr %ss, align 8
  %fp = getelementptr inbounds i64, ptr %ss, i64 1
  store i64 0, ptr %fp, align 8
  %zp = getelementptr inbounds i64, ptr %ss, i64 2
  store i64 65536, ptr %zp, align 8
  %a = ptrtoint ptr %ss to i64
  %nr7 = call i64 @rg_nr_sigaltstack()
  %r = call i64 @rg_sys(i64 %nr7, i64 %a, i64 0, i64 0, i64 0, i64 0, i64 0)
  call void @rg_cpu_kept()
  ret void
}

; slot (): the address of the record of the calling thread in pages: its thread pointer holds
; the record, which keeps its own address at byte `record self offset` (common/repr).
define i64 @__rg_pal_slot() alwaysinline {
  %o = call i64 @rg_repr_record_self_offset()
  %r = call i64 @rg_linux_own(i64 %o)
  %s = lshr i64 %r, 12
  ret i64 %s
}

; record (slot): the address of the record of the thread of that slot.
define i64 @__rg_pal_record(i64 %s) alwaysinline {
  %a = shl i64 %s, 12
  ret i64 %a
}

; The largest page the system clears at once when a thread first writes in it: a huge page, of 2 MB on every processor with pages of 4096. Where the
; system gives none, only the first small page of each is opened, and the rest are small pages the threads share out.
define i64 @__rg_pal_page_bytes() alwaysinline {
  ret i64 2097152
}

; has threads (): this target runs threads.
define i1 @__rg_pal_has_threads() alwaysinline {
  ret i1 true
}

; Runs the program with its heap starting at `heap`.
define i64 @rg_run_program(i64 %heap) {
  call void @__rg_pal_thread_ready()
  call void @rg_runtime_init(i64 %heap)
  call void @rg_cpu_find()
  %program = load volatile ptr, ptr @rg_program_at
  %r = call i64 %program()
  call void @rg_program_ended()
  ret i64 %r
}

; ── Input, output, exit, memory ──────────────────────────────
define i64 @__rg_pal_write(i64 %fd, i64 %buf, i64 %len) {
  %nr8 = call i64 @rg_nr_write()
  %r = call i64 @rg_sys(i64 %nr8, i64 %fd, i64 %buf, i64 %len, i64 0, i64 0, i64 0)
  ret i64 %r
}

define i64 @__rg_pal_read(i64 %fd, i64 %buf, i64 %len) {
  %nr9 = call i64 @rg_nr_read()
  %r = call i64 @rg_sys(i64 %nr9, i64 %fd, i64 %buf, i64 %len, i64 0, i64 0, i64 0)
  ret i64 %r
}

define void @__rg_pal_exit(i64 %code) noreturn {
  %nr10 = call i64 @rg_nr_exit_group()
  %r = call i64 @rg_sys(i64 %nr10, i64 %code, i64 0, i64 0, i64 0, i64 0, i64 0)
  unreachable
}

; memory end: a program starts with no memory for its heap, which asks for all it needs; so the heap begins and ends at 0.
define i64 @__rg_pal_memory_end() {
  ret i64 0
}

; has pages: the system backs memory with pages, whose size may be asked for (`sparse`) and which it takes back (`give back`).
define i1 @__rg_pal_has_pages() alwaysinline {
  ret i1 true
}

; sparse (addr, len): a region the runtime touches here and there (a stack):
; the system backs it with small pages. With transparent huge pages set to
; `always`, each word written in a stack slot would make 2 MiB resident. madvise(addr, len, MADV_NOHUGEPAGE); its result is not needed.
define i64 @__rg_pal_sparse(i64 %addr, i64 %len) {
  %nr11 = call i64 @rg_nr_madvise()
  %r = call i64 @rg_sys(i64 %nr11, i64 %addr, i64 %len, i64 15, i64 0, i64 0, i64 0)
  ret i64 %r
}

; give back (addr, len): the system takes the memory of these whole pages; the addresses stay the
; program's and read as zeros when they are used again. 0, or what it refused with. madvise(addr, len, MADV_DONTNEED).
define i64 @__rg_pal_give_back(i64 %addr, i64 %len) {
  %nr12 = call i64 @rg_nr_madvise()
  %r = call i64 @rg_sys(i64 %nr12, i64 %addr, i64 %len, i64 4, i64 0, i64 0, i64 0)
  ret i64 %r
}

; alloc chunk (bytes): a fresh zeroed region of at least `bytes` bytes, or 0.
define i64 @__rg_pal_alloc_chunk(i64 %bytes) {
  %b = add i64 %bytes, 4095
  %len = and i64 %b, -4096
  %nr13 = call i64 @rg_nr_mmap()
  %m = call i64 @rg_sys(i64 %nr13, i64 0, i64 %len, i64 3, i64 16418, i64 -1, i64 0)
  %ok = icmp ult i64 %m, -4095
  %r = select i1 %ok, i64 %m, i64 0
  ret i64 %r
}

; alloc stretch (bytes, a power of two of 4096 or more): a fresh zeroed stretch at an address that is a multiple of its
; size, or 0. The address given is where the fresh memory begins, and here that is the stretch: twice the
; addresses are asked for and what lies around it goes back at once.
define i64 @__rg_pal_alloc_stretch(i64 %bytes) {
entry:
  %twice = shl i64 %bytes, 1
  %len = sub i64 %twice, 4096
  %m = call i64 @__rg_pal_alloc_chunk(i64 %len)
  %none = icmp eq i64 %m, 0
  br i1 %none, label %no, label %got
no:
  ret i64 0
got:
  %u0 = sub i64 %bytes, 1
  %u1 = add i64 %m, %u0
  %mask = sub i64 0, %bytes
  %a = and i64 %u1, %mask
  %before = sub i64 %a, %m
  %isbefore = icmp ne i64 %before, 0
  br i1 %isbefore, label %low, label %above
low:
  %nr14 = call i64 @rg_nr_munmap()
  %x = call i64 @rg_sys(i64 %nr14, i64 %m, i64 %before, i64 0, i64 0, i64 0, i64 0)
  br label %above
above:
  %end = add i64 %a, %bytes
  %all = add i64 %m, %len
  %after = sub i64 %all, %end
  %isafter = icmp ne i64 %after, 0
  br i1 %isafter, label %high, label %done
high:
  %nr15 = call i64 @rg_nr_munmap()
  %y = call i64 @rg_sys(i64 %nr15, i64 %end, i64 %after, i64 0, i64 0, i64 0, i64 0)
  br label %done
done:
  ret i64 %a
}

; LLVM may lower copies to calls of memcpy, memset and memmove.
define ptr @memcpy(ptr %d, ptr %s, i64 %n) {
  %di = ptrtoint ptr %d to i64
  %si = ptrtoint ptr %s to i64
  call void @rg_copy(i64 %di, i64 %si, i64 %n)
  ret ptr %d
}

define ptr @memmove(ptr %d, ptr %s, i64 %n) {
  %r = call ptr @memcpy(ptr %d, ptr %s, i64 %n)
  ret ptr %r
}

define ptr @memset(ptr %d, i32 %v, i64 %n) {
  %di = ptrtoint ptr %d to i64
  %b = trunc i32 %v to i8
  call void @rg_fill(i64 %di, i8 %b, i64 %n)
  ret ptr %d
}

; ── Clocks and sleep ─────────────────────────────────────────
; The vDSO function clock_gettime (0 until found, -1 when the system has none):
; the kernel maps a small ELF image into every process and gives its address
; in the auxiliary vector (AT_SYSINFO_EHDR); its dynamic symbol table names
; it (`rg_linux_clock_name`). Reading a clock then needs no system call.
@rg_vdso_clock = internal global i64 0
@rg_linux_clock_name = external constant i8

define internal void @rg_vdso_init() {
entry:
  %at = call i64 @rg_linux_aux(i64 33)
  %none = icmp eq i64 %at, 0
  br i1 %none, label %keep, label %look
look:
  %fn = call i64 @rg_vdso_find(i64 %at)
  br label %keep
keep:
  %f = phi i64 [ 0, %entry ], [ %fn, %look ]
  %ok = icmp ne i64 %f, 0
  %r = select i1 %ok, i64 %f, i64 -1
  store i64 %r, ptr @rg_vdso_clock, align 8
  ret void
}

; aux (tag): what the system told the program of itself under that tag as it started (the auxiliary
; vector, which lies after the environment), or 0.
define i64 @rg_linux_aux(i64 %tag) {
entry:
  %envp = call i64 @__rg_pal_envp()
  br label %skipenv
skipenv:
  %p = phi i64 [ %envp, %entry ], [ %p1, %skipenv ]
  %w = call i64 @rg_ld(i64 %p)
  %p1 = add i64 %p, 8
  %zero = icmp eq i64 %w, 0
  br i1 %zero, label %loop, label %skipenv
loop:
  %a = phi i64 [ %p1, %skipenv ], [ %a2, %next ]
  %is = call i64 @rg_ld(i64 %a)
  %end = icmp eq i64 %is, 0
  br i1 %end, label %none, label %test
test:
  %hit = icmp eq i64 %is, %tag
  br i1 %hit, label %found, label %next
next:
  %a2 = add i64 %a, 16
  br label %loop
found:
  %av = add i64 %a, 8
  %v = call i64 @rg_ld(i64 %av)
  ret i64 %v
none:
  ret i64 0
}

; The 16 bits at address a, with no sign.
define internal i64 @rg_ld16(i64 %a) {
  %p = inttoptr i64 %a to ptr
  %v = load i16, ptr %p, align 1
  %z = zext i16 %v to i64
  ret i64 %z
}

; The address of that function in the image at `base`, or 0.
define internal i64 @rg_vdso_find(i64 %base) {
entry:
  %poff_a = add i64 %base, 32
  %poff = call i64 @rg_ld(i64 %poff_a)
  %pnum_a = add i64 %base, 56
  %pnum = call i64 @rg_ld16(i64 %pnum_a)
  %ph = add i64 %base, %poff
  br label %phloop
phloop:
  %i = phi i64 [ 0, %entry ], [ %i1, %phnext ]
  %bias = phi i64 [ 0, %entry ], [ %bias2, %phnext ]
  %dyn = phi i64 [ 0, %entry ], [ %dyn2, %phnext ]
  %m = icmp slt i64 %i, %pnum
  br i1 %m, label %phbody, label %phdone
phbody:
  %off = mul i64 %i, 56
  %e = add i64 %ph, %off
  %type = call i64 @rg_ld32(i64 %e)
  %va = add i64 %e, 16
  %vaddr = call i64 @rg_ld(i64 %va)
  %isload = icmp eq i64 %type, 1
  %isdyn = icmp eq i64 %type, 2
  %nb = sub i64 %base, %vaddr
  %first = icmp eq i64 %bias, 0
  %takeb = and i1 %isload, %first
  %bias1 = select i1 %takeb, i64 %nb, i64 %bias
  %dyn1 = select i1 %isdyn, i64 %vaddr, i64 %dyn
  br label %phnext
phnext:
  %bias2 = phi i64 [ %bias1, %phbody ]
  %dyn2 = phi i64 [ %dyn1, %phbody ]
  %i1 = add i64 %i, 1
  br label %phloop
phdone:
  %hasdyn = icmp ne i64 %dyn, 0
  br i1 %hasdyn, label %dynscan, label %fail
dynscan:
  %d0 = add i64 %dyn, %bias
  br label %dloop
dloop:
  %d = phi i64 [ %d0, %dynscan ], [ %d2, %dnext ]
  %hash = phi i64 [ 0, %dynscan ], [ %hash2, %dnext ]
  %str = phi i64 [ 0, %dynscan ], [ %str2, %dnext ]
  %sym = phi i64 [ 0, %dynscan ], [ %sym2, %dnext ]
  %dt = call i64 @rg_ld(i64 %d)
  %dva = add i64 %d, 8
  %dv = call i64 @rg_ld(i64 %dva)
  %dend = icmp eq i64 %dt, 0
  br i1 %dend, label %dfin, label %dcase
dcase:
  %isH = icmp eq i64 %dt, 4
  %isS = icmp eq i64 %dt, 5
  %isY = icmp eq i64 %dt, 6
  %dvb = add i64 %dv, %bias
  %hash1 = select i1 %isH, i64 %dvb, i64 %hash
  %str1 = select i1 %isS, i64 %dvb, i64 %str
  %sym1 = select i1 %isY, i64 %dvb, i64 %sym
  br label %dnext
dnext:
  %hash2 = phi i64 [ %hash1, %dcase ]
  %str2 = phi i64 [ %str1, %dcase ]
  %sym2 = phi i64 [ %sym1, %dcase ]
  %d2 = add i64 %d, 16
  br label %dloop
dfin:
  %okh = icmp ne i64 %hash, 0
  %oks = icmp ne i64 %str, 0
  %oky = icmp ne i64 %sym, 0
  %o1 = and i1 %okh, %oks
  %o2 = and i1 %o1, %oky
  br i1 %o2, label %symscan, label %fail
symscan:
  %nch_a = add i64 %hash, 4
  %nchain = call i64 @rg_ld32(i64 %nch_a)
  br label %sloop
sloop:
  %k = phi i64 [ 0, %symscan ], [ %k1, %snext ]
  %km = icmp slt i64 %k, %nchain
  br i1 %km, label %sbody, label %fail
sbody:
  %so = mul i64 %k, 24
  %se = add i64 %sym, %so
  %nm = call i64 @rg_ld32(i64 %se)
  %nmp = add i64 %str, %nm
  %same = call i1 @rg_cstr_equal(i64 %nmp, i64 ptrtoint (ptr @rg_linux_clock_name to i64))
  %shn_a = add i64 %se, 6
  %shn = call i64 @rg_ld16(i64 %shn_a)
  %defd = icmp ne i64 %shn, 0
  %hit = and i1 %same, %defd
  br i1 %hit, label %got, label %snext
snext:
  %k1 = add i64 %k, 1
  br label %sloop
got:
  %va2 = add i64 %se, 8
  %sv = call i64 @rg_ld(i64 %va2)
  %addr = add i64 %sv, %bias
  ret i64 %addr
fail:
  ret i64 0
}

; clock ns (kind): 0 the monotonic clock, 1 the wall clock, in ns.
define i64 @__rg_pal_clock_ns(i64 %kind) {
entry:
  %ts = alloca [2 x i64], align 8
  %wall = icmp ne i64 %kind, 0
  %id = select i1 %wall, i64 0, i64 1
  %a = ptrtoint ptr %ts to i64
  %fn = load i64, ptr @rg_vdso_clock, align 8
  %has = icmp sgt i64 %fn, 0
  br i1 %has, label %fast, label %slow
fast:
  %fp = inttoptr i64 %fn to ptr
  %id32 = trunc i64 %id to i32
  %fr = call i32 %fp(i32 %id32, ptr %ts)
  br label %read
slow:
  %nr16 = call i64 @rg_nr_clock_gettime()
  %e = call i64 @rg_sys(i64 %nr16, i64 %id, i64 %a, i64 0, i64 0, i64 0, i64 0)
  br label %read
read:
  %sp = getelementptr inbounds [2 x i64], ptr %ts, i64 0, i64 0
  %ns = getelementptr inbounds [2 x i64], ptr %ts, i64 0, i64 1
  %s = load i64, ptr %sp, align 8
  %n = load i64, ptr %ns, align 8
  %sec = mul i64 %s, 1000000000
  %t = add i64 %sec, %n
  ret i64 %t
}

; sleep ns (ns): waits, and continues after an interruption.
define void @__rg_pal_sleep_ns(i64 %ns) {
entry:
  %req = alloca [2 x i64], align 8
  %rem = alloca [2 x i64], align 8
  %pos = icmp sgt i64 %ns, 0
  br i1 %pos, label %go, label %done
go:
  %s = udiv i64 %ns, 1000000000
  %n = urem i64 %ns, 1000000000
  %r0 = getelementptr inbounds [2 x i64], ptr %req, i64 0, i64 0
  %r1 = getelementptr inbounds [2 x i64], ptr %req, i64 0, i64 1
  store i64 %s, ptr %r0, align 8
  store i64 %n, ptr %r1, align 8
  br label %wait
wait:
  %rq = phi ptr [ %req, %go ], [ %rem, %again ]
  %a = ptrtoint ptr %rq to i64
  %b = ptrtoint ptr %rem to i64
  %nr17 = call i64 @rg_nr_nanosleep()
  %e = call i64 @rg_sys(i64 %nr17, i64 %a, i64 %b, i64 0, i64 0, i64 0, i64 0)
  %intr = icmp eq i64 %e, -4
  br i1 %intr, label %again, label %done
again:
  br label %wait
done:
  ret void
}

; ── Arguments and environment ────────────────────────────────
; The strings from the array of pointers at `arr` (ending in 0): the bytes
; they need with their NUL bytes, written one after the other at buf when
; they fit in cap.
define internal i64 @rg_pack(i64 %arr, i64 %buf, i64 %cap) {
entry:
  br label %size
size:
  %i = phi i64 [ 0, %entry ], [ %i2, %size_next ]
  %tot = phi i64 [ 0, %entry ], [ %tot2, %size_next ]
  %slot = add i64 %arr, %i
  %p = call i64 @rg_ld(i64 %slot)
  %end = icmp eq i64 %p, 0
  br i1 %end, label %decide, label %measure
measure:
  %l = call i64 @rg_cstrlen(i64 %p)
  %l1 = add i64 %l, 1
  %tot2 = add i64 %tot, %l1
  br label %size_next
size_next:
  %i2 = add i64 %i, 8
  br label %size
decide:
  %fits = icmp sle i64 %tot, %cap
  br i1 %fits, label %write, label %out
write:
  br label %wloop
wloop:
  %j = phi i64 [ 0, %write ], [ %j2, %wcopy ]
  %off = phi i64 [ 0, %write ], [ %off2, %wcopy ]
  %wslot = add i64 %arr, %j
  %wp = call i64 @rg_ld(i64 %wslot)
  %wend = icmp eq i64 %wp, 0
  br i1 %wend, label %out, label %wcopy
wcopy:
  %wl = call i64 @rg_cstrlen(i64 %wp)
  %wl1 = add i64 %wl, 1
  %dst = add i64 %buf, %off
  call void @rg_copy(i64 %dst, i64 %wp, i64 %wl1)
  %off2 = add i64 %off, %wl1
  %j2 = add i64 %j, 8
  br label %wloop
out:
  ret i64 %tot
}

declare i64 @rg_ldb(i64)
declare i64 @rg_ld32(i64)
declare i64 @rg_cstrlen(i64)
declare i1 @rg_cstr_equal(i64, i64)

define i64 @__rg_pal_args(i64 %buf, i64 %cap) {
  %sp = load i64, ptr @rg_sp, align 8
  %argv = add i64 %sp, 8
  %r = call i64 @rg_pack(i64 %argv, i64 %buf, i64 %cap)
  ret i64 %r
}

define i64 @__rg_pal_env(i64 %buf, i64 %cap) {
entry:
  %sp = load i64, ptr @rg_sp, align 8
  %argc = call i64 @rg_ld(i64 %sp)
  %n8 = shl i64 %argc, 3
  %envp0 = add i64 %sp, %n8
  %envp = add i64 %envp0, 16
  %r = call i64 @rg_pack(i64 %envp, i64 %buf, i64 %cap)
  ret i64 %r
}

; ── Files and folders ────────────────────────────────────────
; A NUL-terminated copy of path (p, n) in dst (4096 bytes): 0, or what is wrong with it (`rg_path_wrong`).
declare i64 @rg_path_wrong(i64, i64)

define internal i64 @rg_cpath(i64 %p, i64 %n, i64 %dst) {
entry:
  %w = call i64 @rg_path_wrong(i64 %p, i64 %n)
  %wrong = icmp ne i64 %w, 0
  br i1 %wrong, label %fail, label %ok
fail:
  ret i64 %w
ok:
  call void @rg_copy(i64 %dst, i64 %p, i64 %n)
  %end = add i64 %dst, %n
  call void @rg_fill(i64 %end, i8 0, i64 1)
  ret i64 0
}

; open (path, length, flags, mode): a file descriptor or -errno. Flags as on
; Linux: access 0 read, 1 write, 2 both; 64 create, 128 exclusive, 512
; truncate, 1024 append, 2048 non-blocking, 65536 directory.
define i64 @__rg_pal_open(i64 %p, i64 %n, i64 %flags, i64 %mode) {
entry:
  %buf = alloca [4096 x i8], align 8
  %d = ptrtoint ptr %buf to i64
  %r = call i64 @rg_cpath(i64 %p, i64 %n, i64 %d)
  %bad = icmp ne i64 %r, 0
  br i1 %bad, label %fail, label %go
fail:
  ret i64 %r
go:
  %own = call i64 @rg_linux_open_flags(i64 %flags)
  %fl = or i64 %own, 524288
  %nr = call i64 @rg_nr_openat()
  %fd = call i64 @rg_sys(i64 %nr, i64 -100, i64 %d, i64 %fl, i64 %mode, i64 0, i64 0)
  ret i64 %fd
}

define i64 @__rg_pal_close(i64 %fd) {
  %nr18 = call i64 @rg_nr_close()
  %r = call i64 @rg_sys(i64 %nr18, i64 %fd, i64 0, i64 0, i64 0, i64 0, i64 0)
  ret i64 %r
}

; The calls on one path, looked for from the working directory (-100, AT_FDCWD): a new folder (its
; mode), and what a name is taken away with (512, AT_REMOVEDIR, for a folder).
define internal i64 @rg_path1(i64 %nr, i64 %p, i64 %n, i64 %arg) {
entry:
  %buf = alloca [4096 x i8], align 8
  %d = ptrtoint ptr %buf to i64
  %r = call i64 @rg_cpath(i64 %p, i64 %n, i64 %d)
  %bad = icmp ne i64 %r, 0
  br i1 %bad, label %fail, label %go
fail:
  ret i64 %r
go:
  %x = call i64 @rg_sys(i64 %nr, i64 -100, i64 %d, i64 %arg, i64 0, i64 0, i64 0)
  ret i64 %x
}

define i64 @__rg_pal_mkdir(i64 %p, i64 %n, i64 %mode) {
  %nr = call i64 @rg_nr_mkdirat()
  %r = call i64 @rg_path1(i64 %nr, i64 %p, i64 %n, i64 %mode)
  ret i64 %r
}

define i64 @__rg_pal_rmdir(i64 %p, i64 %n) {
  %nr = call i64 @rg_nr_unlinkat()
  %r = call i64 @rg_path1(i64 %nr, i64 %p, i64 %n, i64 512)
  ret i64 %r
}

define i64 @__rg_pal_unlink(i64 %p, i64 %n) {
  %nr = call i64 @rg_nr_unlinkat()
  %r = call i64 @rg_path1(i64 %nr, i64 %p, i64 %n, i64 0)
  ret i64 %r
}

define i64 @__rg_pal_chdir(i64 %p, i64 %n) {
entry:
  %buf = alloca [4096 x i8], align 8
  %d = ptrtoint ptr %buf to i64
  %r = call i64 @rg_cpath(i64 %p, i64 %n, i64 %d)
  %bad = icmp ne i64 %r, 0
  br i1 %bad, label %fail, label %go
fail:
  ret i64 %r
go:
  %nr = call i64 @rg_nr_chdir()
  %x = call i64 @rg_sys(i64 %nr, i64 %d, i64 0, i64 0, i64 0, i64 0, i64 0)
  ret i64 %x
}

define i64 @__rg_pal_rename(i64 %p, i64 %n, i64 %q, i64 %m) {
entry:
  %b1 = alloca [4096 x i8], align 8
  %b2 = alloca [4096 x i8], align 8
  %d1 = ptrtoint ptr %b1 to i64
  %d2 = ptrtoint ptr %b2 to i64
  %r1 = call i64 @rg_cpath(i64 %p, i64 %n, i64 %d1)
  %bad1 = icmp ne i64 %r1, 0
  br i1 %bad1, label %fail1, label %second
fail1:
  ret i64 %r1
second:
  %r2 = call i64 @rg_cpath(i64 %q, i64 %m, i64 %d2)
  %bad2 = icmp ne i64 %r2, 0
  br i1 %bad2, label %fail2, label %go
fail2:
  ret i64 %r2
go:
  %nr = call i64 @rg_nr_renameat()
  %x = call i64 @rg_sys(i64 %nr, i64 -100, i64 %d1, i64 -100, i64 %d2, i64 0, i64 0)
  ret i64 %x
}

; stat (path, length, out, through): 0 or -errno. A link at the end of the path is told of itself, or, with `through` 1, what it leads to.
; out[0] kind (1 file, 2 folder, 3 link, 4 fifo, 5 socket, 6 block, 7 char,
; 0 unknown), out[1] links, out[2] size, out[3] mtime (s), out[4] mode bits.
define i64 @__rg_pal_stat(i64 %p, i64 %n, i64 %out, i64 %through) {
entry:
  %buf = alloca [4096 x i8], align 8
  %st = alloca [18 x i64], align 8
  %d = ptrtoint ptr %buf to i64
  %s = ptrtoint ptr %st to i64
  %r = call i64 @rg_cpath(i64 %p, i64 %n, i64 %d)
  %bad = icmp ne i64 %r, 0
  br i1 %bad, label %fail, label %go
fail:
  ret i64 %r
go:
  %nr = call i64 @rg_nr_newfstatat()
  ; 256 (AT_SYMLINK_NOFOLLOW): the link itself
  %itself = icmp eq i64 %through, 0
  %how = select i1 %itself, i64 256, i64 0
  %e = call i64 @rg_sys(i64 %nr, i64 -100, i64 %d, i64 %s, i64 %how, i64 0, i64 0)
  %err = icmp ne i64 %e, 0
  br i1 %err, label %werr, label %fill
werr:
  ret i64 %e
fill:
  ; struct stat: st_size at 48 and st_mtime at 88 on every processor; where st_nlink and st_mode lie is
  ; the processor's.
  %lo = call i64 @rg_linux_stat_links_offset()
  %la = add i64 %s, %lo
  %lw = call i64 @rg_ld(i64 %la)
  %lm = call i64 @rg_linux_stat_links_mask()
  %nl = and i64 %lw, %lm
  %mo = call i64 @rg_linux_stat_mode_offset()
  %ma = add i64 %s, %mo
  %mw = call i64 @rg_ld(i64 %ma)
  %mode = and i64 %mw, 4294967295
  %a48 = add i64 %s, 48
  %size = call i64 @rg_ld(i64 %a48)
  %a88 = add i64 %s, 88
  %mt = call i64 @rg_ld(i64 %a88)
  %ft = and i64 %mode, 61440
  %kind = call i64 @rg_kind(i64 %ft)
  %bits = and i64 %mode, 4095
  call void @rg_st(i64 %out, i64 %kind)
  %o1 = add i64 %out, 8
  call void @rg_st(i64 %o1, i64 %nl)
  %o2 = add i64 %out, 16
  call void @rg_st(i64 %o2, i64 %size)
  %o3 = add i64 %out, 24
  call void @rg_st(i64 %o3, i64 %mt)
  %o4 = add i64 %out, 32
  call void @rg_st(i64 %o4, i64 %bits)
  ret i64 0
}

; The kind of a file from the type bits of its mode.
define internal i64 @rg_kind(i64 %ft) {
entry:
  switch i64 %ft, label %unknown [ i64 32768, label %file
                                   i64 16384, label %dir
                                   i64 40960, label %link
                                   i64 4096, label %fifo
                                   i64 49152, label %sock
                                   i64 24576, label %block
                                   i64 8192, label %char ]
file:
  ret i64 1
dir:
  ret i64 2
link:
  ret i64 3
fifo:
  ret i64 4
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
define i64 @__rg_pal_readlink(i64 %p, i64 %n, i64 %buf, i64 %cap) {
entry:
  %pb = alloca [4096 x i8], align 8
  %d = ptrtoint ptr %pb to i64
  %r = call i64 @rg_cpath(i64 %p, i64 %n, i64 %d)
  %bad = icmp ne i64 %r, 0
  br i1 %bad, label %fail, label %go
fail:
  ret i64 %r
go:
  %nr = call i64 @rg_nr_readlinkat()
  %x = call i64 @rg_sys(i64 %nr, i64 -100, i64 %d, i64 %buf, i64 %cap, i64 0, i64 0)
  ret i64 %x
}

; list dir (path, length, buffer, capacity): the entry names, each followed
; by a NUL byte, in the order the system gives them ("." and ".." left out).
; The result is the bytes they need; they are written only when they fit.
; -errno when the folder cannot be read.
define i64 @__rg_pal_list_dir(i64 %p, i64 %n, i64 %buf, i64 %cap) {
entry:
  %tmp = alloca [8192 x i8], align 8
  %t = ptrtoint ptr %tmp to i64
  %fd = call i64 @__rg_pal_open(i64 %p, i64 %n, i64 65536, i64 0)
  %bad = icmp slt i64 %fd, 0
  br i1 %bad, label %fail, label %batch
fail:
  ret i64 %fd
batch:
  %need = phi i64 [ 0, %entry ], [ %need2, %nextbatch ]
  %nr19 = call i64 @rg_nr_getdents64()
  %got = call i64 @rg_sys(i64 %nr19, i64 %fd, i64 %t, i64 8192, i64 0, i64 0, i64 0)
  %more = icmp sgt i64 %got, 0
  br i1 %more, label %ent, label %finish
ent:
  %off = phi i64 [ 0, %batch ], [ %off2, %entnext ]
  %need1 = phi i64 [ %need, %batch ], [ %need3, %entnext ]
  %fin = icmp sge i64 %off, %got
  br i1 %fin, label %nextbatch, label %rec
rec:
  %rp = add i64 %t, %off
  %lw = add i64 %rp, 16
  %hw = call i64 @rg_ld(i64 %lw)
  %reclen = and i64 %hw, 65535
  %name = add i64 %rp, 19
  %len = call i64 @rg_cstrlen(i64 %name)
  %dots = call i1 @rg_dots(i64 %name, i64 %len)
  br i1 %dots, label %skip, label %keep
keep:
  %l1 = add i64 %len, 1
  %end = add i64 %need1, %l1
  %fits = icmp sle i64 %end, %cap
  br i1 %fits, label %put, label %count
put:
  %dst = add i64 %buf, %need1
  call void @rg_copy(i64 %dst, i64 %name, i64 %l1)
  br label %count
count:
  br label %entnext
skip:
  br label %entnext
entnext:
  %need3 = phi i64 [ %end, %count ], [ %need1, %skip ]
  %off2 = add i64 %off, %reclen
  br label %ent
nextbatch:
  %need2 = phi i64 [ %need1, %ent ]
  br label %batch
finish:
  %r = call i64 @__rg_pal_close(i64 %fd)
  %failed = icmp slt i64 %got, 0
  %all = select i1 %failed, i64 %got, i64 %need
  ret i64 %all
}

define internal i1 @rg_dots(i64 %p, i64 %n) {
entry:
  %one = icmp eq i64 %n, 1
  %two = icmp eq i64 %n, 2
  %b0 = call i64 @rg_ldb(i64 %p)
  %p1 = add i64 %p, 1
  %b1 = call i64 @rg_ldb(i64 %p1)
  %d0 = icmp eq i64 %b0, 46
  %d1 = icmp eq i64 %b1, 46
  %a = and i1 %one, %d0
  %b0d = and i1 %two, %d0
  %b = and i1 %b0d, %d1
  %r = or i1 %a, %b
  ret i1 %r
}

; ── Working directory ────────────────────────────────────────
; getcwd (buffer, capacity): the bytes of the working directory, written
; when they fit; -errno on error.
define i64 @__rg_pal_getcwd(i64 %buf, i64 %cap) {
entry:
  %tmp = alloca [4096 x i8], align 8
  %t = ptrtoint ptr %tmp to i64
  %nr20 = call i64 @rg_nr_getcwd()
  %n = call i64 @rg_sys(i64 %nr20, i64 %t, i64 4096, i64 0, i64 0, i64 0, i64 0)
  %bad = icmp sle i64 %n, 0
  br i1 %bad, label %fail, label %ok
fail:
  ret i64 %n
ok:
  %l = sub i64 %n, 1
  %fits = icmp sle i64 %l, %cap
  br i1 %fits, label %copy, label %done
copy:
  call void @rg_copy(i64 %buf, i64 %t, i64 %l)
  br label %done
done:
  ret i64 %l
}

; poll entries (at, n, ms): the n entries at `at`, each a file, the events asked of it and those that came,
; until one comes or ms milliseconds pass (ms < 0: no limit): how many came, or -errno.
define i64 @__rg_pal_poll_entries(i64 %at, i64 %n, i64 %ms) {
entry:
  %ts = alloca [2 x i64], align 8
  %nr = call i64 @rg_nr_ppoll()
  %none = icmp slt i64 %ms, 0
  br i1 %none, label %call, label %timed
timed:
  %s = udiv i64 %ms, 1000
  %m = urem i64 %ms, 1000
  %ns = mul i64 %m, 1000000
  %p1 = getelementptr inbounds [2 x i64], ptr %ts, i64 0, i64 1
  store i64 %s, ptr %ts, align 8
  store i64 %ns, ptr %p1, align 8
  %tsa = ptrtoint ptr %ts to i64
  br label %call
call:
  %limit = phi i64 [ 0, %entry ], [ %tsa, %timed ]
  %r = call i64 @rg_sys(i64 %nr, i64 %at, i64 %n, i64 %limit, i64 0, i64 0, i64 0)
  ret i64 %r
}

; poll (fd, events, ms): waits until an event of fd comes or ms milliseconds pass (ms < 0: no limit). The events
; asked for are 1, it can be read, and 4, it can be written; 8, a fault of the other end, and 16, the other end closed,
; come asked or not. Gives the set of those that came, 0 when the time passed, or -errno (-9: fd is not open). A
; negative fd only waits.
define i64 @__rg_pal_poll(i64 %fd, i64 %events, i64 %ms) {
entry:
  %pfd = alloca [2 x i32], align 4
  %fd32 = trunc i64 %fd to i32
  %ev32 = trunc i64 %events to i32
  %asked = and i32 %ev32, 5
  %f0 = getelementptr inbounds [2 x i32], ptr %pfd, i64 0, i64 0
  store i32 %fd32, ptr %f0, align 4
  %f1 = getelementptr inbounds [2 x i32], ptr %pfd, i64 0, i64 1
  store i32 %asked, ptr %f1, align 4
  %a = ptrtoint ptr %pfd to i64
  %hasfd = icmp sge i64 %fd, 0
  %n = select i1 %hasfd, i64 1, i64 0
  br label %wait
wait:
  %r = call i64 @__rg_pal_poll_entries(i64 %a, i64 %n, i64 %ms)
  %intr = icmp eq i64 %r, -4
  br i1 %intr, label %wait, label %done
done:
  %came = icmp sgt i64 %r, 0
  br i1 %came, label %which, label %out
which:
  %v = load i32, ptr %f1, align 4
  %got = lshr i32 %v, 16
  %unopened = and i32 %got, 32
  %open = icmp eq i32 %unopened, 0
  %set32 = and i32 %got, 29
  %set = zext i32 %set32 to i64
  %res = select i1 %open, i64 %set, i64 -9
  ret i64 %res
out:
  ret i64 %r
}

; ── Threads (ADR-0014) ───────────────────────────────────────
define i64 @__rg_pal_thread_spawn(i64 %entry, i64 %arg, i64 %stack_top, i64 %alive, i64 %record) {
  %r = call i64 @__rg_clone_thread(i64 %entry, i64 %arg, i64 %stack_top, i64 %alive, i64 %record)
  ret i64 %r
}

; The thread looks at a word again and again, and says so to the processor (`rg_linux_spin`).
define void @__rg_pal_spin() alwaysinline {
  call void @rg_linux_spin()
  ret void
}

define void @__rg_pal_yield() {
  %nr21 = call i64 @rg_nr_sched_yield()
  %r = call i64 @rg_sys(i64 %nr21, i64 0, i64 0, i64 0, i64 0, i64 0, i64 0)
  ret void
}

; futex wait (address of an i32, the value it must still hold, timeout in ns,
; negative: none): 0 when woken, -11 when the value had changed, -110 when
; the time passed, -4 when interrupted.
define i64 @__rg_pal_futex_wait(i64 %addr, i64 %expected, i64 %timeout_ns) {
entry:
  %ts = alloca [2 x i64], align 8
  %tsa = ptrtoint ptr %ts to i64
  %none = icmp slt i64 %timeout_ns, 0
  br i1 %none, label %forever, label %timed
forever:
  %nr22 = call i64 @rg_nr_futex()
  %r0 = call i64 @rg_sys(i64 %nr22, i64 %addr, i64 128, i64 %expected, i64 0, i64 0, i64 0)
  ret i64 %r0
timed:
  %s = udiv i64 %timeout_ns, 1000000000
  %n = urem i64 %timeout_ns, 1000000000
  %p0 = getelementptr inbounds [2 x i64], ptr %ts, i64 0, i64 0
  %p1 = getelementptr inbounds [2 x i64], ptr %ts, i64 0, i64 1
  store i64 %s, ptr %p0, align 8
  store i64 %n, ptr %p1, align 8
  %nr23 = call i64 @rg_nr_futex()
  %r1 = call i64 @rg_sys(i64 %nr23, i64 %addr, i64 128, i64 %expected, i64 %tsa, i64 0, i64 0)
  ret i64 %r1
}

; futex wake (address, how many threads at most): the number woken.
define i64 @__rg_pal_futex_wake(i64 %addr, i64 %count) {
  %nr24 = call i64 @rg_nr_futex()
  %r = call i64 @rg_sys(i64 %nr24, i64 %addr, i64 129, i64 %count, i64 0, i64 0, i64 0)
  ret i64 %r
}

; barrier ready: whether the system makes every thread of the process pass a full barrier when one asks for it (`membarrier`, private and expedited). The process
; says once that it will ask (16), and then asks (8).
define i1 @__rg_pal_barrier_ready() {
  %nr = call i64 @rg_nr_membarrier()
  %r = call i64 @rg_sys(i64 %nr, i64 16, i64 0, i64 0, i64 0, i64 0, i64 0)
  %ok = icmp eq i64 %r, 0
  ret i1 %ok
}

define void @__rg_pal_barrier() {
  %nr = call i64 @rg_nr_membarrier()
  %r = call i64 @rg_sys(i64 %nr, i64 8, i64 0, i64 0, i64 0, i64 0, i64 0)
  ret void
}

; ── The target ───────────────────────────────────────────────
; os value, arch value: the constructors of `SysOs` and `SysArch` (core/repr.ll) of this target,
; for the entries `sys os` and `sys arch`; the second is in the file of the processor.
declare i64 @rg_ctor_alone_Linux()

define i64 @__rg_pal_os_value() {
  %v = call i64 @rg_ctor_alone_Linux()
  ret i64 %v
}

; ── The processor ────────────────────────────────────────────
@rg_cpu_words = internal global [3 x i64] zeroinitializer
@rg_cpu_key = private constant [11 x i8] c"RIDGUN_CPU="

; cpu find (): the words of the features of the processor (common/target, `FeatureMask`), found once
; when the program starts, before `rg_program_main`, which fills the table of the variants from them.
; Word 0: bit 0 when the variants of `arch` functions may run, and bit k for each level k the code
; of the loops over elements may run (FR-COMP-031 point 8), from 2, which every processor has, to the
; highest of this one (`rg_cpu_level`). Words 1 and 2 are the processor's (`rg_cpu_features`).
; `RIDGUN_CPU=n` in the environment, n from 2 to 4, keeps the levels at n or below; at 2, no variant
; runs and words 1 and 2 are 0 (FR-COMP-034 point 4).
define internal void @rg_cpu_find() {
entry:
  %hw = call i64 @rg_cpu_level()
  %cap = call i64 @rg_cpu_env_cap()
  %lt = icmp slt i64 %cap, %hw
  %l = select i1 %lt, i64 %cap, i64 %hw
  %l1 = add i64 %l, 1
  %top = shl i64 1, %l1
  %below = sub i64 %top, 1
  %levels = and i64 %below, -4
  %on = icmp sge i64 %cap, 3
  %vbit = zext i1 %on to i64
  %w0 = or i64 %levels, %vbit
  store i64 %w0, ptr @rg_cpu_words, align 8
  br i1 %on, label %features, label %keep
features:
  %w1 = call i64 @rg_cpu_features(i64 1)
  %w2 = call i64 @rg_cpu_features(i64 2)
  %p1 = getelementptr inbounds [3 x i64], ptr @rg_cpu_words, i64 0, i64 1
  %p2 = getelementptr inbounds [3 x i64], ptr @rg_cpu_words, i64 0, i64 2
  store i64 %w1, ptr %p1, align 8
  store i64 %w2, ptr %p2, align 8
  br label %keep
keep:
  call void @rg_cpu_kept()
  ret void
}

; cpu kept (): the words of the features copied into the record of the calling thread, at `record
; features offset` (common/repr): the first thread after `cpu find`, a worker in `thread ready`,
; before any code of the program runs on it.
define internal void @rg_cpu_kept() {
  %ro = call i64 @rg_repr_record_self_offset()
  %rec = call i64 @rg_linux_own(i64 %ro)
  %fo = call i64 @rg_repr_record_features_offset()
  %at = add i64 %rec, %fo
  %to = inttoptr i64 %at to ptr
  %s0 = getelementptr inbounds [3 x i64], ptr @rg_cpu_words, i64 0, i64 0
  %s1 = getelementptr inbounds [3 x i64], ptr @rg_cpu_words, i64 0, i64 1
  %s2 = getelementptr inbounds [3 x i64], ptr @rg_cpu_words, i64 0, i64 2
  %v0 = load i64, ptr %s0, align 8
  %v1 = load i64, ptr %s1, align 8
  %v2 = load i64, ptr %s2, align 8
  %t1 = getelementptr inbounds i64, ptr %to, i64 1
  %t2 = getelementptr inbounds i64, ptr %to, i64 2
  store i64 %v0, ptr %to, align 8
  store i64 %v1, ptr %t1, align 8
  store i64 %v2, ptr %t2, align 8
  ret void
}

; cpu word (w): word w of the features found at the start; a word past 2 is 0.
define i64 @__rg_pal_cpu_word(i64 %w) {
  %in = icmp ult i64 %w, 3
  br i1 %in, label %get, label %none
get:
  %p = getelementptr inbounds [3 x i64], ptr @rg_cpu_words, i64 0, i64 %w
  %v = load i64, ptr %p, align 8
  ret i64 %v
none:
  ret i64 0
}

; processors (): how many processors the process may use, read from the system: the processors of
; its affinity mask (sched_getaffinity). The mask has room for 8192, the most a Linux kernel is built
; for; a system that answers nothing gives 1.
declare i64 @llvm.ctpop.i64(i64)

define i64 @__rg_pal_processors() {
entry:
  %buf = alloca [1024 x i8], align 8
  %p = ptrtoint ptr %buf to i64
  call void @rg_fill(i64 %p, i8 0, i64 1024)
  %nr25 = call i64 @rg_nr_sched_getaffinity()
  %n = call i64 @__rg_pal_syscall(i64 %nr25, i64 0, i64 1024, i64 %p, i64 0, i64 0, i64 0)
  br label %count
count:
  %i = phi i64 [ 0, %entry ], [ %i1, %word ]
  %acc = phi i64 [ 0, %entry ], [ %acc1, %word ]
  %more = icmp ult i64 %i, 128
  br i1 %more, label %word, label %done
word:
  %wp = getelementptr i64, ptr %buf, i64 %i
  %w = load i64, ptr %wp, align 8
  %c = call i64 @llvm.ctpop.i64(i64 %w)
  %acc1 = add i64 %acc, %c
  %i1 = add i64 %i, 1
  br label %count
done:
  %none = icmp slt i64 %acc, 1
  %r = select i1 %none, i64 1, i64 %acc
  ret i64 %r
}

; The level `RIDGUN_CPU` keeps the code at: its digit from 2 to 4, else 4 (no limit).
define internal i64 @rg_cpu_env_cap() {
entry:
  %envp = call i64 @__rg_pal_envp()
  br label %walk
walk:
  %i = phi i64 [ 0, %entry ], [ %i1, %next ]
  %off = shl i64 %i, 3
  %slot = add i64 %envp, %off
  %sp = inttoptr i64 %slot to ptr
  %s = load i64, ptr %sp, align 8
  %end = icmp eq i64 %s, 0
  br i1 %end, label %unset, label %test
test:
  %m = call i1 @rg_cpu_key_at(i64 %s)
  br i1 %m, label %found, label %next
next:
  %i1 = add i64 %i, 1
  br label %walk
found:
  %vp = add i64 %s, 11
  %vptr = inttoptr i64 %vp to ptr
  %ch = load i8, ptr %vptr, align 1
  %d = zext i8 %ch to i64
  %n = sub i64 %d, 48
  %lo = icmp slt i64 %n, 2
  %hi = icmp sgt i64 %n, 4
  %bad = or i1 %lo, %hi
  %v = select i1 %bad, i64 4, i64 %n
  ret i64 %v
unset:
  ret i64 4
}

; Whether the text at s starts with `RIDGUN_CPU=`.
define internal i1 @rg_cpu_key_at(i64 %s) {
entry:
  br label %loop
loop:
  %j = phi i64 [ 0, %entry ], [ %j1, %same ]
  %done = icmp eq i64 %j, 11
  br i1 %done, label %yes, label %cmp
cmp:
  %a = add i64 %s, %j
  %ap = inttoptr i64 %a to ptr
  %c = load i8, ptr %ap, align 1
  %kp = getelementptr inbounds [11 x i8], ptr @rg_cpu_key, i64 0, i64 %j
  %k = load i8, ptr %kp, align 1
  %eq = icmp eq i8 %c, %k
  %j1 = add i64 %j, 1
  br i1 %eq, label %same, label %no
same:
  br label %loop
yes:
  ret i1 true
no:
  ret i1 false
}

; ── Calls of function values ─────────────────────────────────

; The runtime calls a function value f only here, with its arguments (each taken, and f too): the
; code at the offset of the code of f takes f and then the arguments, by the program's own rule
; (A143). Where LLVM makes the code that rule is `tailcc`: the function called takes its arguments on the stack back
; as it returns.
declare i64 @rg_fn_code(i64)

define i64 @rg_apply0(i64 %f) {
  %code = call i64 @rg_fn_code(i64 %f)
  %fp = inttoptr i64 %code to ptr
  %r = call tailcc i64 %fp(i64 %f)
  ret i64 %r
}
define i64 @rg_apply2(i64 %f, i64 %a, i64 %b) {
  %code = call i64 @rg_fn_code(i64 %f)
  %fp = inttoptr i64 %code to ptr
  %r = call tailcc i64 %fp(i64 %f, i64 %a, i64 %b)
  ret i64 %r
}
