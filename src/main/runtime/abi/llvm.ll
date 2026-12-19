; ============================================================
; src/main/runtime/abi/llvm.ll
; The processor operations of x86-64 (FINDINGS: `cpu instructions` of the registry), linked only
; into the runtime for x86-64. Each entry takes groups of 16 bytes (a packed tensor of 16, 8 or 4
; elements, or a numeric tensor of two 64-bit words), borrowed, and gives a new group of the
; elements and size of its first operand. core/entries.ll has weak stand-ins of the same entries
; for the targets without these instructions. A function that uses an instruction asks for the
; feature of it, so the rest of the runtime keeps to the base x86-64.
; ============================================================

declare i64 @rg_t_kind(i64)
declare i64 @rg_g_lg(i64, i64)
declare i64 @rg_g_count(i64, i64)
declare i64 @rg_g_bytes(i64, i64)
declare i64 @rg_g_new(i64, i64)
declare i64 @rg_int_of(i64)
declare void @rg_fatal(ptr, i64)

declare <2 x i64> @llvm.x86.aesni.aesenc(<2 x i64>, <2 x i64>)
declare <2 x i64> @llvm.x86.aesni.aesenclast(<2 x i64>, <2 x i64>)
declare <2 x i64> @llvm.x86.aesni.aesdec(<2 x i64>, <2 x i64>)
declare <2 x i64> @llvm.x86.aesni.aesdeclast(<2 x i64>, <2 x i64>)
declare <2 x i64> @llvm.x86.aesni.aesimc(<2 x i64>)
declare <4 x i32> @llvm.x86.sha256rnds2(<4 x i32>, <4 x i32>, <4 x i32>)
declare <4 x i32> @llvm.x86.sha256msg1(<4 x i32>, <4 x i32>)
declare <4 x i32> @llvm.x86.sha256msg2(<4 x i32>, <4 x i32>)
declare <2 x i64> @llvm.x86.pclmulqdq(<2 x i64>, <2 x i64>, i8 immarg)

@rg_msg_cpu_group = private constant [70 x i8] c"a processor operation: an operand is not a group of 16 bytes (a block)"

; 1 when group g is a numeric tensor of 64-bit words (kinds 3 to 5 are packed).
define internal i64 @rg_cpu_wide(i64 %g) {
  %k = call i64 @rg_t_kind(i64 %g)
  %lo = icmp uge i64 %k, 3
  %hi = icmp ule i64 %k, 5
  %packed = and i1 %lo, %hi
  %w = select i1 %packed, i64 0, i64 1
  ret i64 %w
}

; The address of the 16 bytes of group g; stops when g has another size.
define internal i64 @rg_cpu_bytes(i64 %g) {
entry:
  %h = and i64 %g, 7
  %blk = icmp eq i64 %h, 0
  %nz = icmp ne i64 %g, 0
  %isb = and i1 %blk, %nz
  br i1 %isb, label %size, label %bad
size:
  %w = call i64 @rg_cpu_wide(i64 %g)
  %lg = call i64 @rg_g_lg(i64 %g, i64 %w)
  %n = call i64 @rg_g_count(i64 %g, i64 %w)
  %nb = shl i64 %n, %lg
  %ok = icmp eq i64 %nb, 16
  br i1 %ok, label %good, label %bad
good:
  %a = call i64 @rg_g_bytes(i64 %g, i64 %w)
  ret i64 %a
bad:
  call void @rg_fatal(ptr @rg_msg_cpu_group, i64 70)
  unreachable
}

define internal <2 x i64> @rg_cpu_q(i64 %g) {
  %a = call i64 @rg_cpu_bytes(i64 %g)
  %p = inttoptr i64 %a to ptr
  %v = load <2 x i64>, ptr %p, align 1
  ret <2 x i64> %v
}

define internal <4 x i32> @rg_cpu_d(i64 %g) {
  %a = call i64 @rg_cpu_bytes(i64 %g)
  %p = inttoptr i64 %a to ptr
  %v = load <4 x i32>, ptr %p, align 1
  ret <4 x i32> %v
}

; A new group of the elements and size of group like, holding the 16 bytes of v.
define internal i64 @rg_cpu_give(i64 %like, <2 x i64> %v) {
  %w = call i64 @rg_cpu_wide(i64 %like)
  %lg = call i64 @rg_g_lg(i64 %like, i64 %w)
  %n = call i64 @rg_g_count(i64 %like, i64 %w)
  %r = call i64 @rg_g_new(i64 %n, i64 %lg)
  %a = call i64 @rg_g_bytes(i64 %r, i64 %w)
  %p = inttoptr i64 %a to ptr
  store <2 x i64> %v, ptr %p, align 1
  ret i64 %r
}

define internal i64 @rg_cpu_give_d(i64 %like, <4 x i32> %v) {
  %q = bitcast <4 x i32> %v to <2 x i64>
  %r = call i64 @rg_cpu_give(i64 %like, <2 x i64> %q)
  ret i64 %r
}

define i64 @rg_cpu_aesenc(i64 %a, i64 %b) #0 {
  %x = call <2 x i64> @rg_cpu_q(i64 %a)
  %y = call <2 x i64> @rg_cpu_q(i64 %b)
  %v = call <2 x i64> @llvm.x86.aesni.aesenc(<2 x i64> %x, <2 x i64> %y)
  %r = call i64 @rg_cpu_give(i64 %a, <2 x i64> %v)
  ret i64 %r
}

define i64 @rg_cpu_aesenclast(i64 %a, i64 %b) #0 {
  %x = call <2 x i64> @rg_cpu_q(i64 %a)
  %y = call <2 x i64> @rg_cpu_q(i64 %b)
  %v = call <2 x i64> @llvm.x86.aesni.aesenclast(<2 x i64> %x, <2 x i64> %y)
  %r = call i64 @rg_cpu_give(i64 %a, <2 x i64> %v)
  ret i64 %r
}

define i64 @rg_cpu_aesdec(i64 %a, i64 %b) #0 {
  %x = call <2 x i64> @rg_cpu_q(i64 %a)
  %y = call <2 x i64> @rg_cpu_q(i64 %b)
  %v = call <2 x i64> @llvm.x86.aesni.aesdec(<2 x i64> %x, <2 x i64> %y)
  %r = call i64 @rg_cpu_give(i64 %a, <2 x i64> %v)
  ret i64 %r
}

define i64 @rg_cpu_aesdeclast(i64 %a, i64 %b) #0 {
  %x = call <2 x i64> @rg_cpu_q(i64 %a)
  %y = call <2 x i64> @rg_cpu_q(i64 %b)
  %v = call <2 x i64> @llvm.x86.aesni.aesdeclast(<2 x i64> %x, <2 x i64> %y)
  %r = call i64 @rg_cpu_give(i64 %a, <2 x i64> %v)
  ret i64 %r
}

define i64 @rg_cpu_aesimc(i64 %a) #0 {
  %x = call <2 x i64> @rg_cpu_q(i64 %a)
  %v = call <2 x i64> @llvm.x86.aesni.aesimc(<2 x i64> %x)
  %r = call i64 @rg_cpu_give(i64 %a, <2 x i64> %v)
  ret i64 %r
}

define i64 @rg_cpu_sha256rnds2(i64 %a, i64 %b, i64 %c) #1 {
  %x = call <4 x i32> @rg_cpu_d(i64 %a)
  %y = call <4 x i32> @rg_cpu_d(i64 %b)
  %z = call <4 x i32> @rg_cpu_d(i64 %c)
  %v = call <4 x i32> @llvm.x86.sha256rnds2(<4 x i32> %x, <4 x i32> %y, <4 x i32> %z)
  %r = call i64 @rg_cpu_give_d(i64 %a, <4 x i32> %v)
  ret i64 %r
}

define i64 @rg_cpu_sha256msg1(i64 %a, i64 %b) #1 {
  %x = call <4 x i32> @rg_cpu_d(i64 %a)
  %y = call <4 x i32> @rg_cpu_d(i64 %b)
  %v = call <4 x i32> @llvm.x86.sha256msg1(<4 x i32> %x, <4 x i32> %y)
  %r = call i64 @rg_cpu_give_d(i64 %a, <4 x i32> %v)
  ret i64 %r
}

define i64 @rg_cpu_sha256msg2(i64 %a, i64 %b) #1 {
  %x = call <4 x i32> @rg_cpu_d(i64 %a)
  %y = call <4 x i32> @rg_cpu_d(i64 %b)
  %v = call <4 x i32> @llvm.x86.sha256msg2(<4 x i32> %x, <4 x i32> %y)
  %r = call i64 @rg_cpu_give_d(i64 %a, <4 x i32> %v)
  ret i64 %r
}

; pclmulqdq (a, b, imm): the immediate picks the 64-bit halves (bit 0 of a, bit 4 of b); the
; instruction needs it fixed, so each of the four choices is its own call.
define i64 @rg_cpu_pclmulqdq(i64 %a, i64 %b, i64 %iv) #2 {
entry:
  %x = call <2 x i64> @rg_cpu_q(i64 %a)
  %y = call <2 x i64> @rg_cpu_q(i64 %b)
  %i = call i64 @rg_int_of(i64 %iv)
  %sel = and i64 %i, 17
  switch i64 %sel, label %c00 [ i64 1, label %c01
                                i64 16, label %c10
                                i64 17, label %c11 ]
c00:
  %v0 = call <2 x i64> @llvm.x86.pclmulqdq(<2 x i64> %x, <2 x i64> %y, i8 0)
  br label %done
c01:
  %v1 = call <2 x i64> @llvm.x86.pclmulqdq(<2 x i64> %x, <2 x i64> %y, i8 1)
  br label %done
c10:
  %v2 = call <2 x i64> @llvm.x86.pclmulqdq(<2 x i64> %x, <2 x i64> %y, i8 16)
  br label %done
c11:
  %v3 = call <2 x i64> @llvm.x86.pclmulqdq(<2 x i64> %x, <2 x i64> %y, i8 17)
  br label %done
done:
  %v = phi <2 x i64> [ %v0, %c00 ], [ %v1, %c01 ], [ %v2, %c10 ], [ %v3, %c11 ]
  %r = call i64 @rg_cpu_give(i64 %a, <2 x i64> %v)
  ret i64 %r
}

attributes #0 = { "target-features"="+sse2,+aes" }
attributes #1 = { "target-features"="+sse2,+sha" }
attributes #2 = { "target-features"="+sse2,+pclmul" }
