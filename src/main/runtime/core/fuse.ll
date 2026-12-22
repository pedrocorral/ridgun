; ============================================================
; src/main/runtime/core/fuse.ll
; The elements of a numeric tensor by their size: 1, 2 or 4 bytes (lg 0 to 2) or a 64-bit word (lg 3). Up to stage 9 this file also held the
; interpreter of fused element-wise programs; the new line computes an element-wise expression in
; the program itself, so only the accessors are left.
; ============================================================

declare i1 @rg_has_tag(i64, i64)
declare void @rg_fatal(ptr, i64) noreturn

@rg_msg_fuse_t = private constant [37 x i8] c"element-wise expression: not a tensor"

; The tensor in a leaf slot, checked; stops when the value is not a tensor.
define i64 @rg_fuse_leaf(i64 %v) {
entry:
  %ok = call i1 @rg_has_tag(i64 %v, i64 5)
  br i1 %ok, label %yes, label %no
yes:
  ret i64 %v
no:
  call void @rg_fatal(ptr @rg_msg_fuse_t, i64 37)
  unreachable
}

; Element i at address d, of size 2^lg bytes, as an unsigned word.
define i64 @rg_fuse_get(i64 %d, i64 %i, i64 %lg) alwaysinline {
entry:
  %off = shl i64 %i, %lg
  %a = add i64 %d, %off
  %p = inttoptr i64 %a to ptr
  switch i64 %lg, label %w8 [ i64 0, label %w1
                              i64 1, label %w2
                              i64 2, label %w4 ]
w1:
  %b1 = load i8, ptr %p, align 1
  %z1 = zext i8 %b1 to i64
  ret i64 %z1
w2:
  %b2 = load i16, ptr %p, align 1
  %z2 = zext i16 %b2 to i64
  ret i64 %z2
w4:
  %b4 = load i32, ptr %p, align 1
  %z4 = zext i32 %b4 to i64
  ret i64 %z4
w8:
  %b8 = load i64, ptr %p, align 8
  ret i64 %b8
}

define void @rg_fuse_put(i64 %d, i64 %i, i64 %lg, i64 %v) alwaysinline {
entry:
  %off = shl i64 %i, %lg
  %a = add i64 %d, %off
  %p = inttoptr i64 %a to ptr
  switch i64 %lg, label %w8 [ i64 0, label %w1
                              i64 1, label %w2
                              i64 2, label %w4 ]
w1:
  %t1 = trunc i64 %v to i8
  store i8 %t1, ptr %p, align 1
  ret void
w2:
  %t2 = trunc i64 %v to i16
  store i16 %t2, ptr %p, align 1
  ret void
w4:
  %t4 = trunc i64 %v to i32
  store i32 %t4, ptr %p, align 1
  ret void
w8:
  store i64 %v, ptr %p, align 8
  ret void
}
