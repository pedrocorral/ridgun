; ============================================================
; src/main/runtime/pal/linux-arm64.ll
; Linux on ARM64: what of the layer of Linux is the processor's (ADR-0008, ADR-0013).
; Inline assembly appears only in the files of the processors.
;
; What the layer of Linux (pal/linux.ll) asks of a processor, and this file answers:
;   `rg_nr_NAME`, the number the system has here for each call the runtime makes: the one table of them;
;   `rg_linux_sys`, the instruction that calls it;
;   the thread pointer: `rg_linux_own` reads a word of the record it holds, `rg_linux_own_set` sets it;
;   the stack pointer: `rg_linux_sp`; the start `_start`, `__rg_switch_stack` and `__rg_clone_thread`,
;   and the way back from a signal, `__rg_sig_return`;
;   the numbers the system has here for what lies in a file's answer and in the flags of `open`;
;   where the spans of the threads begin, the name of the clock the system maps, how a thread that looks
;   at a word again and again waits, and what the processor has (`rg_cpu_level`, `rg_cpu_features`).
; ============================================================

; 344 in the lines below is the word of a record that holds the lowest address of the stack mapped
; (`__rg_pal_span`), and a number put in x8 is that of the call named beside it: assembly reads no
; function, so it is written here (tests/runtime/run-system-numbers.sh asks the headers for each).
; The first frame of a thread has no caller: its frame pointer and its return address are 0.
module asm ".globl _start"
module asm ".type _start, %function"
module asm "_start:"
module asm "  mov x0, sp"
module asm "  mov x29, xzr"
module asm "  mov x30, xzr"
module asm "  and x9, x0, #-16"
module asm "  mov sp, x9"
module asm "  bl __rg_linux_start"
module asm "  brk #1"
module asm ".size _start, . - _start"

; __rg_switch_stack(top, fn, arg) calls fn(arg) with the stack pointer at top and comes back to the
; old stack, whose pointer lies in the first word of the new one.
module asm ".globl __rg_switch_stack"
module asm ".type __rg_switch_stack, %function"
module asm "__rg_switch_stack:"
module asm "  stp x29, x30, [sp, #-16]!"
module asm "  mov x9, sp"
module asm "  and x10, x0, #-16"
module asm "  mov sp, x10"
module asm "  str x9, [sp, #-16]!"
module asm "  mov x0, x2"
module asm "  blr x1"
module asm "  ldr x9, [sp]"
module asm "  mov sp, x9"
module asm "  ldp x29, x30, [sp], #16"
module asm "  ret"
module asm ".size __rg_switch_stack, . - __rg_switch_stack"

; __rg_clone_thread(entry, arg, stack_top, alive, record), as pal/linux.ll says it. `clone` takes here
; the thread pointer before the word written as the thread ends; on x86-64 it is the other way round.
module asm ".globl __rg_clone_thread"
module asm ".type __rg_clone_thread, %function"
module asm "__rg_clone_thread:"
module asm "  and x9, x2, #-16"
module asm "  stp x0, x1, [x9, #-16]!"
module asm "  mov x10, x3"
module asm "  mov x3, x4"
module asm "  mov x4, x10"
module asm "  mov x1, x9"
module asm "  mov x2, xzr"
module asm "  mov w0, #0x0f00"
module asm "  movk w0, #0x2d, lsl #16"
module asm "  mov x8, #220 // clone"
module asm "  svc #0"
module asm "  cbnz x0, 1f"
module asm "  mov x29, xzr"
module asm "  mov x30, xzr"
module asm "  bl __rg_pal_thread_ready"
module asm "  ldp x9, x0, [sp], #16"
module asm "  blr x9"
module asm "  mrs x19, tpidr_el0"
module asm "  add x0, x19, #2, lsl #12"
module asm "  mov x1, #65536"
module asm "  mov x2, #4"
module asm "  mov x8, #233 // madvise"
module asm "  svc #0"
module asm "  mov x0, #0x2000"
module asm "  movk x0, #0x11, lsl #16"
module asm "  add x0, x19, x0"
module asm "  sub x1, sp, #16"
module asm "  and x1, x1, #-4096"
module asm "  str x1, [x19, #344]"
module asm "  sub x1, x1, x0"
module asm "  mov x8, #215 // munmap"
module asm "  svc #0"
module asm "  mov x0, xzr"
module asm "  mov x8, #93 // exit"
module asm "  svc #0"
module asm "1:"
module asm "  ret"
module asm ".size __rg_clone_thread, . - __rg_clone_thread"

module asm ".globl __rg_sig_return"
module asm ".type __rg_sig_return, %function"
module asm "__rg_sig_return:"
module asm "  mov x8, #139 // rt_sigreturn"
module asm "  svc #0"
module asm "  brk #1"
module asm ".size __rg_sig_return, . - __rg_sig_return"

; The raw system call: the number in x8, the operands in x0 to x5, the answer in x0; the system leaves
; every other register as it was.
define i64 @rg_linux_sys(i64 %nr, i64 %a, i64 %b, i64 %c, i64 %d, i64 %e, i64 %f) alwaysinline {
  %r = call i64 asm sideeffect "svc #0", "={x0},{x8},{x0},{x1},{x2},{x3},{x4},{x5},~{memory}"(i64 %nr, i64 %a, i64 %b, i64 %c, i64 %d, i64 %e, i64 %f)
  ret i64 %r
}

; The word at `at` of the record of the calling thread, which the thread pointer (tpidr_el0) holds. It is
; read where it is asked (`sideeffect`): the start sets the pointer twice, and a read LLVM is free to move
; would find the record the thread had before.
define i64 @rg_linux_own(i64 %at) alwaysinline {
  %t = call i64 asm sideeffect "mrs $0, tpidr_el0", "=r"()
  %w = add i64 %t, %at
  %p = inttoptr i64 %w to ptr
  %v = load i64, ptr %p, align 8
  ret i64 %v
}

define void @rg_linux_own_set(i64 %record) alwaysinline {
  call void asm sideeffect "msr tpidr_el0, $0", "r"(i64 %record)
  ret void
}

define i64 @rg_linux_sp() alwaysinline {
  %sp = call i64 asm sideeffect "mov $0, sp", "=r"()
  ret i64 %sp
}

; The spans begin at 128 GiB: a system built for addresses of 39 bits gives a program 512 GiB of them.
define i64 @rg_linux_span_first() alwaysinline { ret i64 137438953472 }

; The bits 14 to 17 of the flags of `open`, which the contract has as x86-64 has them (direct, large
; file, a folder only, no link followed): here the last two of them stand first.
define i64 @rg_linux_open_flags(i64 %f) alwaysinline {
  %rest = and i64 %f, -245761
  %d0 = lshr i64 %f, 2
  %d = and i64 %d0, 49152
  %u0 = shl i64 %f, 2
  %u = and i64 %u0, 196608
  %m = or i64 %d, %u
  %r = or i64 %rest, %m
  ret i64 %r
}

; struct stat: st_mode at 16 (4 bytes), st_nlink at 20 (4 bytes).
define i64 @rg_linux_stat_mode_offset() alwaysinline { ret i64 16 }
define i64 @rg_linux_stat_links_offset() alwaysinline { ret i64 20 }
define i64 @rg_linux_stat_links_mask() alwaysinline { ret i64 4294967295 }

@rg_linux_clock_name = constant [23 x i8] c"__kernel_clock_gettime\00"

; `yield` does nothing on a processor with one thread a core; `isb` holds the thread for the time its
; instructions take to come again.
define void @rg_linux_spin() alwaysinline {
  call void asm sideeffect "isb", ""()
  ret void
}

declare i64 @rg_ctor_alone_Arm64()

define i64 @__rg_pal_arch_value() {
  %v = call i64 @rg_ctor_alone_Arm64()
  ret i64 %v
}

; The level of the code of the loops: one here, the plain one (common/target has no version for ARM64).
define i64 @rg_cpu_level() {
  ret i64 2
}

; Word 1 of the features: the capabilities the system says the processor has (AT_HWCAP). Word 2: none.
declare i64 @rg_linux_aux(i64)

define i64 @rg_cpu_features(i64 %w) {
  %one = icmp eq i64 %w, 1
  br i1 %one, label %caps, label %none
caps:
  %v = call i64 @rg_linux_aux(i64 16)
  ret i64 %v
none:
  ret i64 0
}

; The numbers of the calls of the system the runtime makes, on ARM64. Every processor has each of these calls: where the older
; ones have two forms of a call, the runtime makes the one they all have (`openat`, not `open`).
define i64 @rg_nr_accept4() alwaysinline { ret i64 242 }
define i64 @rg_nr_bind() alwaysinline { ret i64 200 }
define i64 @rg_nr_chdir() alwaysinline { ret i64 49 }
define i64 @rg_nr_clock_gettime() alwaysinline { ret i64 113 }
define i64 @rg_nr_clone() alwaysinline { ret i64 220 }
define i64 @rg_nr_close() alwaysinline { ret i64 57 }
define i64 @rg_nr_connect() alwaysinline { ret i64 203 }
define i64 @rg_nr_execve() alwaysinline { ret i64 221 }
define i64 @rg_nr_exit_group() alwaysinline { ret i64 94 }
define i64 @rg_nr_fchmodat() alwaysinline { ret i64 53 }
define i64 @rg_nr_fcntl() alwaysinline { ret i64 25 }
define i64 @rg_nr_futex() alwaysinline { ret i64 98 }
define i64 @rg_nr_membarrier() alwaysinline { ret i64 283 }
define i64 @rg_nr_getcwd() alwaysinline { ret i64 17 }
define i64 @rg_nr_getdents64() alwaysinline { ret i64 61 }
define i64 @rg_nr_getgid() alwaysinline { ret i64 176 }
define i64 @rg_nr_getpeername() alwaysinline { ret i64 205 }
define i64 @rg_nr_getpid() alwaysinline { ret i64 172 }
define i64 @rg_nr_getsockname() alwaysinline { ret i64 204 }
define i64 @rg_nr_getsockopt() alwaysinline { ret i64 209 }
define i64 @rg_nr_getuid() alwaysinline { ret i64 174 }
define i64 @rg_nr_ioctl() alwaysinline { ret i64 29 }
define i64 @rg_nr_kill() alwaysinline { ret i64 129 }
define i64 @rg_nr_listen() alwaysinline { ret i64 201 }
; The smallest length the system gives back or takes by itself: one page. A Linux of ARM64 has pages of 4, 16 or 64 KiB, and this is whole ones of each.
define i64 @__rg_pal_page_unit() alwaysinline { ret i64 65536 }

define i64 @rg_nr_madvise() alwaysinline { ret i64 233 }
define i64 @rg_nr_mkdirat() alwaysinline { ret i64 34 }
define i64 @rg_nr_mmap() alwaysinline { ret i64 222 }
define i64 @rg_nr_mprotect() alwaysinline { ret i64 226 }
define i64 @rg_nr_munmap() alwaysinline { ret i64 215 }
define i64 @rg_nr_nanosleep() alwaysinline { ret i64 101 }
define i64 @rg_nr_newfstatat() alwaysinline { ret i64 79 }
define i64 @rg_nr_openat() alwaysinline { ret i64 56 }
define i64 @rg_nr_pidfd_open() alwaysinline { ret i64 434 }
define i64 @rg_nr_pipe2() alwaysinline { ret i64 59 }
define i64 @rg_nr_ppoll() alwaysinline { ret i64 73 }
define i64 @rg_nr_read() alwaysinline { ret i64 63 }
define i64 @rg_nr_readlinkat() alwaysinline { ret i64 78 }
define i64 @rg_nr_recvfrom() alwaysinline { ret i64 207 }
define i64 @rg_nr_renameat() alwaysinline { ret i64 38 }
define i64 @rg_nr_rt_sigaction() alwaysinline { ret i64 134 }
define i64 @rg_nr_sched_getaffinity() alwaysinline { ret i64 123 }
define i64 @rg_nr_sched_yield() alwaysinline { ret i64 124 }
define i64 @rg_nr_sendto() alwaysinline { ret i64 206 }
define i64 @rg_nr_setgroups() alwaysinline { ret i64 159 }
define i64 @rg_nr_setresgid() alwaysinline { ret i64 149 }
define i64 @rg_nr_setresuid() alwaysinline { ret i64 147 }
define i64 @rg_nr_setsockopt() alwaysinline { ret i64 208 }
define i64 @rg_nr_shutdown() alwaysinline { ret i64 210 }
define i64 @rg_nr_sigaltstack() alwaysinline { ret i64 132 }
define i64 @rg_nr_socket() alwaysinline { ret i64 198 }
define i64 @rg_nr_unlinkat() alwaysinline { ret i64 35 }
define i64 @rg_nr_wait4() alwaysinline { ret i64 260 }
define i64 @rg_nr_write() alwaysinline { ret i64 64 }
