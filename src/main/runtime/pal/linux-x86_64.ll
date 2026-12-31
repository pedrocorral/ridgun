; ============================================================
; src/main/runtime/pal/linux-x86_64.ll
; Linux on x86-64: what of the layer of Linux is the processor's (ADR-0008, ADR-0013).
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

; `%fs:336` in the lines below is `record self offset` of common/repr, and a number put in eax is that
; of the call named beside it: assembly reads no function, so it is written here
; (tests/runtime/run-system-numbers.sh asks the headers for each).
module asm ".globl _start"
module asm ".type _start, @function"
module asm "_start:"
module asm "  mov %rsp, %rdi"
module asm "  and $-16, %rsp"
module asm "  call __rg_linux_start"
module asm "  ud2"
module asm ".size _start, . - _start"

module asm ".globl __rg_switch_stack"
module asm ".type __rg_switch_stack, @function"
module asm "__rg_switch_stack:"
module asm "  mov %rsp, %rax"
module asm "  and $-16, %rdi"
module asm "  mov %rdi, %rsp"
module asm "  sub $16, %rsp"
module asm "  mov %rax, (%rsp)"
module asm "  mov %rdx, %rdi"
module asm "  call *%rsi"
module asm "  mov (%rsp), %rsp"
module asm "  ret"
module asm ".size __rg_switch_stack, . - __rg_switch_stack"

module asm ".globl __rg_clone_thread"
module asm ".type __rg_clone_thread, @function"
module asm "__rg_clone_thread:"
module asm "  and $-16, %rdx"
module asm "  sub $16, %rdx"
module asm "  mov %rdi, (%rdx)"
module asm "  mov %rsi, 8(%rdx)"
module asm "  mov $0x2d0f00, %edi"
module asm "  mov %rdx, %rsi"
module asm "  xor %edx, %edx"
module asm "  mov %rcx, %r10"
module asm "  mov $56, %eax # clone"
module asm "  syscall"
module asm "  test %rax, %rax"
module asm "  jnz 1f"
module asm "  call __rg_pal_thread_ready"
module asm "  pop %rax"
module asm "  pop %rdi"
module asm "  call *%rax"
module asm "  movq %fs:336, %rdi"
module asm "  add $8192, %rdi"
module asm "  mov $65536, %esi"
module asm "  mov $4, %edx"
module asm "  mov $28, %eax # madvise"
module asm "  syscall"
module asm "  movq %fs:336, %rdi"
module asm "  add $1122304, %rdi"
module asm "  lea -16(%rsp), %rsi"
module asm "  and $-4096, %rsi"
module asm "  movq %rsi, %fs:344"
module asm "  sub %rdi, %rsi"
module asm "  mov $11, %eax # munmap"
module asm "  syscall"
module asm "  mov $60, %eax # exit"
module asm "  xor %edi, %edi"
module asm "  syscall"
module asm "1:"
module asm "  ret"
module asm ".size __rg_clone_thread, . - __rg_clone_thread"


module asm ".globl __rg_sig_return"
module asm ".type __rg_sig_return, @function"
module asm "__rg_sig_return:"
module asm "  mov $15, %eax # rt_sigreturn"
module asm "  syscall"
module asm "  ud2"
module asm ".size __rg_sig_return, . - __rg_sig_return"

; The raw system call: the number in rax, the operands in rdi, rsi, rdx, r10, r8 and r9, the answer in
; rax; rcx and r11 are lost.
define i64 @rg_linux_sys(i64 %nr, i64 %a, i64 %b, i64 %c, i64 %d, i64 %e, i64 %f) alwaysinline {
  %r = call i64 asm sideeffect "syscall", "={rax},{rax},{rdi},{rsi},{rdx},{r10},{r8},{r9},~{rcx},~{r11},~{memory}"(i64 %nr, i64 %a, i64 %b, i64 %c, i64 %d, i64 %e, i64 %f)
  ret i64 %r
}

; The word at `at` of the record of the calling thread, which the thread pointer (fs) holds.
define i64 @rg_linux_own(i64 %at) alwaysinline {
  %p = inttoptr i64 %at to ptr addrspace(257)
  %v = load i64, ptr addrspace(257) %p, align 8
  ret i64 %v
}

; Only the system sets fs on every x86-64: arch_prctl (158, which no other processor has), ARCH_SET_FS.
define void @rg_linux_own_set(i64 %record) alwaysinline {
  %r = call i64 @rg_linux_sys(i64 158, i64 4098, i64 %record, i64 0, i64 0, i64 0, i64 0)
  ret void
}

define i64 @rg_linux_sp() alwaysinline {
  %sp = call i64 asm sideeffect "mov %rsp, $0", "=r"()
  ret i64 %sp
}

; The spans begin at 1 TiB, of the 128 TiB of addresses a program has.
define i64 @rg_linux_span_first() alwaysinline { ret i64 1099511627776 }

; The contract has the flags of `open` as x86-64 has them.
define i64 @rg_linux_open_flags(i64 %f) alwaysinline { ret i64 %f }

; struct stat: st_nlink at 16 (8 bytes), st_mode at 24 (4 bytes).
define i64 @rg_linux_stat_mode_offset() alwaysinline { ret i64 24 }
define i64 @rg_linux_stat_links_offset() alwaysinline { ret i64 16 }
define i64 @rg_linux_stat_links_mask() alwaysinline { ret i64 -1 }

@rg_linux_clock_name = constant [21 x i8] c"__vdso_clock_gettime\00"

; The processor lets the other thread of its core go first, and does not run ahead.
define void @rg_linux_spin() alwaysinline {
  call void asm sideeffect "pause", ""()
  ret void
}

declare i64 @rg_ctor_alone_X86_64()

define i64 @__rg_pal_arch_value() {
  %v = call i64 @rg_ctor_alone_X86_64()
  ret i64 %v
}

; Words 1 and 2 of the features: `cpuid` leaf 1 ecx; leaf 7 ebx, with leaf 7 ecx in its upper 32 bits
; (VAES is bit 41), 0 on a processor whose highest leaf is below 7.
define i64 @rg_cpu_features(i64 %w) {
  %one = icmp eq i64 %w, 1
  br i1 %one, label %leaf1, label %leaves
leaf1:
  %r1 = call { i32, i32, i32, i32 } asm "cpuid", "={ax},={bx},={cx},={dx},{ax},{cx}"(i32 1, i32 0)
  %c1 = extractvalue { i32, i32, i32, i32 } %r1, 2
  %e1 = zext i32 %c1 to i64
  ret i64 %e1
leaves:
  %r0 = call { i32, i32, i32, i32 } asm "cpuid", "={ax},={bx},={cx},={dx},{ax},{cx}"(i32 0, i32 0)
  %most = extractvalue { i32, i32, i32, i32 } %r0, 0
  %has7 = icmp uge i32 %most, 7
  br i1 %has7, label %leaf7, label %none
leaf7:
  %r7 = call { i32, i32, i32, i32 } asm "cpuid", "={ax},={bx},={cx},={dx},{ax},{cx}"(i32 7, i32 0)
  %b7 = extractvalue { i32, i32, i32, i32 } %r7, 1
  %c7 = extractvalue { i32, i32, i32, i32 } %r7, 2
  %eb7 = zext i32 %b7 to i64
  %ec7 = zext i32 %c7 to i64
  %hc7 = shl i64 %ec7, 32
  %e7 = or i64 %eb7, %hc7
  ret i64 %e7
none:
  ret i64 0
}

; What the processor has: cpuid leaf 1 (ecx: PCLMULQDQ 1, FMA 12, SSE4.2 20, POPCNT 23, OSXSAVE 27,
; AVX 28), xgetbv (XCR0: the registers of SSE and AVX 1, 2; of AVX-512 5, 6, 7), leaf 7 (ebx: BMI1 3,
; AVX2 5, BMI2 8, AVX-512 F 16, DQ 17, BW 30, VL 31).
define i64 @rg_cpu_level() {
entry:
  %r1 = call { i32, i32, i32, i32 } asm "cpuid", "={ax},={bx},={cx},={dx},{ax},{cx}"(i32 1, i32 0)
  %c1 = extractvalue { i32, i32, i32, i32 } %r1, 2
  %need1 = and i32 %c1, 412094466
  %ok1 = icmp eq i32 %need1, 412094466
  br i1 %ok1, label %xcr, label %plain
xcr:
  %x = call { i32, i32 } asm "xgetbv", "={ax},={dx},{cx}"(i32 0)
  %x0 = extractvalue { i32, i32 } %x, 0
  %ymm = and i32 %x0, 6
  %okx = icmp eq i32 %ymm, 6
  br i1 %okx, label %leaf7, label %plain
leaf7:
  %r7 = call { i32, i32, i32, i32 } asm "cpuid", "={ax},={bx},={cx},={dx},{ax},{cx}"(i32 7, i32 0)
  %b7 = extractvalue { i32, i32, i32, i32 } %r7, 1
  %need2 = and i32 %b7, 296
  %ok2 = icmp eq i32 %need2, 296
  br i1 %ok2, label %wide, label %plain
wide:
  %need3 = and i32 %b7, -1073545216
  %ok3 = icmp eq i32 %need3, -1073545216
  %zmm = and i32 %x0, 224
  %okz = icmp eq i32 %zmm, 224
  %both = and i1 %ok3, %okz
  %l = select i1 %both, i64 4, i64 3
  ret i64 %l
plain:
  ret i64 2
}

; The numbers of the calls of the system the runtime makes, on x86-64. Every processor has each of these calls: where the older
; ones have two forms of a call, the runtime makes the one they all have (`openat`, not `open`).
define i64 @rg_nr_accept4() alwaysinline { ret i64 288 }
define i64 @rg_nr_bind() alwaysinline { ret i64 49 }
define i64 @rg_nr_chdir() alwaysinline { ret i64 80 }
define i64 @rg_nr_clock_gettime() alwaysinline { ret i64 228 }
define i64 @rg_nr_clone() alwaysinline { ret i64 56 }
define i64 @rg_nr_close() alwaysinline { ret i64 3 }
define i64 @rg_nr_connect() alwaysinline { ret i64 42 }
define i64 @rg_nr_execve() alwaysinline { ret i64 59 }
define i64 @rg_nr_exit_group() alwaysinline { ret i64 231 }
define i64 @rg_nr_fchmodat() alwaysinline { ret i64 268 }
define i64 @rg_nr_fcntl() alwaysinline { ret i64 72 }
define i64 @rg_nr_futex() alwaysinline { ret i64 202 }
define i64 @rg_nr_membarrier() alwaysinline { ret i64 324 }
define i64 @rg_nr_getcwd() alwaysinline { ret i64 79 }
define i64 @rg_nr_getdents64() alwaysinline { ret i64 217 }
define i64 @rg_nr_getgid() alwaysinline { ret i64 104 }
define i64 @rg_nr_getpeername() alwaysinline { ret i64 52 }
define i64 @rg_nr_getpid() alwaysinline { ret i64 39 }
define i64 @rg_nr_getsockname() alwaysinline { ret i64 51 }
define i64 @rg_nr_getsockopt() alwaysinline { ret i64 55 }
define i64 @rg_nr_getuid() alwaysinline { ret i64 102 }
define i64 @rg_nr_ioctl() alwaysinline { ret i64 16 }
define i64 @rg_nr_kill() alwaysinline { ret i64 62 }
define i64 @rg_nr_listen() alwaysinline { ret i64 50 }
; The smallest length the system gives back or takes by itself: one page. A processor of x86-64 has pages of 4 096.
define i64 @__rg_pal_page_unit() alwaysinline { ret i64 4096 }

define i64 @rg_nr_madvise() alwaysinline { ret i64 28 }
define i64 @rg_nr_mkdirat() alwaysinline { ret i64 258 }
define i64 @rg_nr_mmap() alwaysinline { ret i64 9 }
define i64 @rg_nr_mprotect() alwaysinline { ret i64 10 }
define i64 @rg_nr_munmap() alwaysinline { ret i64 11 }
define i64 @rg_nr_nanosleep() alwaysinline { ret i64 35 }
define i64 @rg_nr_newfstatat() alwaysinline { ret i64 262 }
define i64 @rg_nr_openat() alwaysinline { ret i64 257 }
define i64 @rg_nr_pidfd_open() alwaysinline { ret i64 434 }
define i64 @rg_nr_pipe2() alwaysinline { ret i64 293 }
define i64 @rg_nr_ppoll() alwaysinline { ret i64 271 }
define i64 @rg_nr_read() alwaysinline { ret i64 0 }
define i64 @rg_nr_readlinkat() alwaysinline { ret i64 267 }
define i64 @rg_nr_recvfrom() alwaysinline { ret i64 45 }
define i64 @rg_nr_renameat() alwaysinline { ret i64 264 }
define i64 @rg_nr_rt_sigaction() alwaysinline { ret i64 13 }
define i64 @rg_nr_sched_getaffinity() alwaysinline { ret i64 204 }
define i64 @rg_nr_sched_yield() alwaysinline { ret i64 24 }
define i64 @rg_nr_sendto() alwaysinline { ret i64 44 }
define i64 @rg_nr_setgroups() alwaysinline { ret i64 116 }
define i64 @rg_nr_setresgid() alwaysinline { ret i64 119 }
define i64 @rg_nr_setresuid() alwaysinline { ret i64 117 }
define i64 @rg_nr_setsockopt() alwaysinline { ret i64 54 }
define i64 @rg_nr_shutdown() alwaysinline { ret i64 48 }
define i64 @rg_nr_sigaltstack() alwaysinline { ret i64 131 }
define i64 @rg_nr_socket() alwaysinline { ret i64 41 }
define i64 @rg_nr_unlinkat() alwaysinline { ret i64 263 }
define i64 @rg_nr_wait4() alwaysinline { ret i64 61 }
define i64 @rg_nr_write() alwaysinline { ret i64 1 }
