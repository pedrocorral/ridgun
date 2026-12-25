; ============================================================
; src/main/runtime/core/bytes.ll
; Byte tensors, CRC-32 and byte I/O (FR-COMP-022, FR-COMP-023,
; docs/etc/runtime_ext.md, ADR-0013).
;
; A Tensor[U8] is a numeric tensor (tag 5) whose shape is [W] and whose W
; data words hold: word 0 the rank k, words 1 .. k the dimensions, then the
; bytes, packed and zero padded to a whole word.
;
; The helpers of the byte entries (core/entries.ll): CRC-32, SipHash-1-3, packed tensors and
; their words, groups, byte I/O. A helper that reads argument slots reads them borrowed: the
; slots are a plain array of the entry's operands, nothing in them is let go.
; @implements FR-COMP-023
; ============================================================

declare i64 @rg_data_new(i64)
declare i64 @rg_t_lg(i64)
declare i64 @rg_t_kind(i64)
declare void @rg_t_set_kind(i64, i64)
declare i64 @rg_ld(i64)
declare i64 @rg_fuse_get(i64, i64, i64)
declare i64 @rg_fuse_leaf(i64)
declare void @rg_fuse_put(i64, i64, i64, i64)
declare void @rg_st(i64, i64)
declare i64 @rg_ldb(i64)
declare void @rg_stb(i64, i64)
declare i1 @rg_has_tag(i64, i64)
declare i64 @rg_alloc(i64)
declare void @rg_free(i64)
declare void @rg_copy(i64, i64, i64)
declare void @rg_fill(i64, i8, i64)
declare i64 @rg_str_data(i64)
declare i64 @rg_slen(i64)
declare i64 @rg_list_at(i64, i64)
declare i64 @rg_llen(i64)
declare i64 @rg_box_int(i64)
declare i64 @rg_int(i64)
declare i64 @rg_drop(i64)
declare void @rg_fatal(ptr, i64) noreturn
declare i64 @rg_t_new(i64, i64)
declare i64 @rg_t_over(i64, i64, i64, i64)
declare i64 @rg_t_rank(i64)
declare i64 @rg_product(i64, i64)
declare i64 @rg_t_data(i64)
declare i64 @rg_t_len(i64)
declare i64 @rg_t_dims(i64)
declare void @rg_word_set(i64, i64, i64)
declare i64 @rg_raw_word(i64)
declare i64 @rg_read_file_text(i64)
declare i64 @rg_write_fd_all(i64, i64, i64)
declare i64 @__rg_pal_open(i64, i64, i64, i64)
declare i64 @__rg_pal_close(i64)
declare i64 @rg_idle_read(i64, i64, i64)
declare i64 @__rg_pal_write(i64, i64, i64)

@rg_msg_u8 = private constant [24 x i8] c"U8 element out of 0..255"
@rg_msg_words = private constant [80 x i8] c"tensor u32 from bytes: the number of bytes is not a multiple of the element size"
@rg_msg_ilv = private constant [65 x i8] c"tensor interleave: the tensors differ in their number of elements"
@rg_msg_ilv0 = private constant [32 x i8] c"tensor interleave: an empty list"
@rg_msg_crc = private constant [32 x i8] c"crc32 range: range out of bounds"
@rg_msg_wbytes = private constant [34 x i8] c"write bytes: element out of 0..255"
@rg_msg_io = private constant [24 x i8] c"byte range out of bounds"

; ── Tensor[U8] ───────────────────────────────────────────────

; A new Tensor[U8] of rank k with the dimensions at dims (negative as 0),
; every byte fill.
define i64 @rg_u8_new(i64 %k, i64 %dims, i64 %fill) {
  %t = call i64 @rg_pk_new(i64 %k, i64 %dims, i64 %fill, i64 0)
  ret i64 %t
}

; A new tensor of k axes of the sizes at dims, of elements of 2^lg bytes (lg under 3), none of them set: its maker writes
; each one. Whole words are asked for, and the bytes after the last element are 0.
define i64 @rg_pk_unset(i64 %k, i64 %dims, i64 %lg) {
entry:
  %n = call i64 @rg_product(i64 %dims, i64 %k)
  %nb = shl i64 %n, %lg
  %n7 = add i64 %nb, 7
  %nw = lshr i64 %n7, 3
  %wb = shl i64 %nw, 3
  %b = call i64 @rg_data_new(i64 %wb)
  %none = icmp eq i64 %nw, 0
  br i1 %none, label %made, label %last
last:
  %lw = sub i64 %nw, 1
  call void @rg_word_set(i64 %b, i64 %lw, i64 0)
  br label %made
made:
  %pkk = add i64 %lg, 3
  %t = call i64 @rg_t_over(i64 %k, i64 %dims, i64 %b, i64 %pkk)
  ret i64 %t
}

; The same, each element equal to fill.
define i64 @rg_pk_new(i64 %k, i64 %dims, i64 %fill, i64 %lg) {
entry:
  %t = call i64 @rg_pk_unset(i64 %k, i64 %dims, i64 %lg)
  %b = call i64 @rg_t_data(i64 %t)
  %n = call i64 @rg_t_len(i64 %t)
  %fz = icmp eq i64 %fill, 0
  br i1 %fz, label %zeros, label %fl
zeros:
  %nb = shl i64 %n, %lg
  call void @rg_fill(i64 %b, i8 0, i64 %nb)
  ret i64 %t
fl:
  %fi = phi i64 [ 0, %entry ], [ %fi1, %flb ]
  %fm = icmp ult i64 %fi, %n
  br i1 %fm, label %flb, label %made
flb:
  call void @rg_fuse_put(i64 %b, i64 %fi, i64 %lg, i64 %fill)
  %fi1 = add i64 %fi, 1
  br label %fl
made:
  ret i64 %t
}

; A one-dimensional Tensor[U8] with a copy of n bytes at src.
define i64 @rg_u8_from(i64 %src, i64 %n) {
  %dims = alloca i64, align 8
  store i64 %n, ptr %dims, align 8
  %dp = ptrtoint ptr %dims to i64
  %t = call i64 @rg_u8_new(i64 1, i64 %dp, i64 0)
  %b = call i64 @rg_t_data(i64 %t)
  call void @rg_copy(i64 %b, i64 %src, i64 %n)
  ret i64 %t
}

; The bytes of a String or a Tensor[U8]: 1, with their address and count.
define i1 @rg_bytes_of(i64 %v, ptr %data, ptr %len) {
entry:
  %iss = call i1 @rg_has_tag(i64 %v, i64 1)
  br i1 %iss, label %str, label %t
str:
  %sd = call i64 @rg_str_data(i64 %v)
  %sl = call i64 @rg_slen(i64 %v)
  store i64 %sd, ptr %data, align 8
  store i64 %sl, ptr %len, align 8
  ret i1 true
t:
  %ist = call i1 @rg_has_tag(i64 %v, i64 5)
  br i1 %ist, label %u8, label %no
u8:
  %b = call i64 @rg_t_data(i64 %v)
  %n = call i64 @rg_t_len(i64 %v)
  store i64 %b, ptr %data, align 8
  store i64 %n, ptr %len, align 8
  ret i1 true
no:
  store i64 0, ptr %data, align 8
  store i64 0, ptr %len, align 8
  ret i1 false
}

; An integer argument (an Int, or the payload of a boxed number).
define i64 @rg_int_arg(i64 %v) {
  %w = call i64 @rg_raw_word(i64 %v)
  ret i64 %w
}

define i64 @rg_slot_at(i64 %slots, i64 %i) alwaysinline {
  %o = shl i64 %i, 3
  %a = add i64 %slots, %o
  %v = call i64 @rg_ld(i64 %a)
  ret i64 %v
}

define void @rg_u8_check(i64 %b) {
entry:
  %ok = icmp ult i64 %b, 256
  br i1 %ok, label %good, label %bad
good:
  ret void
bad:
  call void @rg_fatal(ptr @rg_msg_u8, i64 24)
  unreachable
}

; ── Bytes and words, and tensors side by side (FR-COMP-031) ───
; The elements of a packed tensor are stored in the order of their bytes
; (the low byte first), so its bytes and its words are the same memory.

; 142: a Tensor[U8] of one dimension with the bytes of a packed tensor.
define i64 @rg_pk_bytes(i64 %t) {
  %lg = call i64 @rg_t_lg(i64 %t)
  %n = call i64 @rg_t_len(i64 %t)
  %nb = shl i64 %n, %lg
  %dims = alloca i64, align 8
  store i64 %nb, ptr %dims, align 8
  %dp = ptrtoint ptr %dims to i64
  %r = call i64 @rg_u8_new(i64 1, i64 %dp, i64 0)
  %dst = call i64 @rg_t_data(i64 %r)
  %src = call i64 @rg_t_data(i64 %t)
  call void @rg_copy(i64 %dst, i64 %src, i64 %nb)
  ret i64 %r
}

; 143, 145: a packed tensor of one dimension, of elements of 2^lg bytes, with
; the bytes of a Tensor[U8]; stops when the bytes are not a whole number of
; elements.
define i64 @rg_pk_words(i64 %b, i64 %lg) {
entry:
  %nb = call i64 @rg_t_len(i64 %b)
  %size = shl i64 1, %lg
  %mask = sub i64 %size, 1
  %rest = and i64 %nb, %mask
  %whole = icmp eq i64 %rest, 0
  br i1 %whole, label %make, label %bad
make:
  %n = lshr i64 %nb, %lg
  %dims = alloca i64, align 8
  store i64 %n, ptr %dims, align 8
  %dp = ptrtoint ptr %dims to i64
  %r = call i64 @rg_pk_unset(i64 1, i64 %dp, i64 %lg)
  %dst = call i64 @rg_t_data(i64 %r)
  %src = call i64 @rg_t_data(i64 %b)
  call void @rg_copy(i64 %dst, i64 %src, i64 %nb)
  ret i64 %r
bad:
  call void @rg_fatal(ptr @rg_msg_words, i64 80)
  unreachable
}

; 144 (list, lg): the k tensors of the list (each of n elements of 2^lg
; bytes; lg 3: words) side by side: a tensor of one dimension of n * k
; elements, element i * k + j the element i of tensor j.
define i64 @rg_interleave(i64 %xs, i64 %lg) {
entry:
  %isl = call i1 @rg_has_tag(i64 %xs, i64 2)
  %k0 = call i64 @rg_llen(i64 %xs)
  %k = select i1 %isl, i64 %k0, i64 0
  %none = icmp eq i64 %k, 0
  br i1 %none, label %empty, label %first
empty:
  call void @rg_fatal(ptr @rg_msg_ilv0, i64 32)
  unreachable
first:
  %fa = call i64 @rg_list_at(i64 %xs, i64 0)
  %f0 = call i64 @rg_ld(i64 %fa)
  %f = call i64 @rg_fuse_leaf(i64 %f0)
  %n = call i64 @rg_t_len(i64 %f)
  %total = mul i64 %n, %k
  %dims = alloca i64, align 8
  store i64 %total, ptr %dims, align 8
  %dp = ptrtoint ptr %dims to i64
  %packed = icmp ult i64 %lg, 3
  br i1 %packed, label %pk, label %wd
pk:
  %rp = call i64 @rg_pk_unset(i64 1, i64 %dp, i64 %lg)
  br label %fill
wd:
  %rw = call i64 @rg_t_new(i64 1, i64 %total)
  %rwd = call i64 @rg_t_dims(i64 %rw)
  call void @rg_st(i64 %rwd, i64 %total)
  ; words side by side keep the kind of the first tensor (FINDINGS A52)
  %fk = call i64 @rg_t_kind(i64 %f)
  call void @rg_t_set_kind(i64 %rw, i64 %fk)
  br label %fill
fill:
  %r = phi i64 [ %rp, %pk ], [ %rw, %wd ]
  %dst = call i64 @rg_t_data(i64 %r)
  br label %each
each:
  %j = phi i64 [ 0, %fill ], [ %j1, %next ]
  %jm = icmp ult i64 %j, %k
  br i1 %jm, label %one, label %done
one:
  %ta = call i64 @rg_list_at(i64 %xs, i64 %j)
  %t0 = call i64 @rg_ld(i64 %ta)
  %t = call i64 @rg_fuse_leaf(i64 %t0)
  %tn = call i64 @rg_t_len(i64 %t)
  %same = icmp eq i64 %tn, %n
  br i1 %same, label %copy, label %differ
copy:
  %src = call i64 @rg_t_data(i64 %t)
  br label %elem
elem:
  %i = phi i64 [ 0, %copy ], [ %i1, %put ]
  %im = icmp ult i64 %i, %n
  br i1 %im, label %put, label %next
put:
  %v = call i64 @rg_fuse_get(i64 %src, i64 %i, i64 %lg)
  %at0 = mul i64 %i, %k
  %at = add i64 %at0, %j
  call void @rg_fuse_put(i64 %dst, i64 %at, i64 %lg, i64 %v)
  %i1 = add i64 %i, 1
  br label %elem
next:
  %j1 = add i64 %j, 1
  br label %each
differ:
  call void @rg_fatal(ptr @rg_msg_ilv, i64 65)
  unreachable
done:
  ret i64 %r
}

; ── Words in a tensor of bytes, at any place and in either byte order ──
; mode: the size of a word as a power of two (1, 2 or 3), plus 16 for the
; high byte first. A tensor of 2- or 4-byte words is packed; one of 8-byte
; words holds 64-bit elements.

declare i16 @llvm.bswap.i16(i16)
declare i32 @llvm.bswap.i32(i32)
declare i64 @llvm.bswap.i64(i64)

; The word of 2^lg bytes at address a (not aligned), in the order of mode.
define i64 @rg_word_load(i64 %a, i64 %lg, i1 %be) alwaysinline {
entry:
  %p = inttoptr i64 %a to ptr
  switch i64 %lg, label %w8 [ i64 1, label %w2
                              i64 2, label %w4 ]
w2:
  %v2 = load i16, ptr %p, align 1
  %s2 = call i16 @llvm.bswap.i16(i16 %v2)
  %r2 = select i1 %be, i16 %s2, i16 %v2
  %z2 = zext i16 %r2 to i64
  ret i64 %z2
w4:
  %v4 = load i32, ptr %p, align 1
  %s4 = call i32 @llvm.bswap.i32(i32 %v4)
  %r4 = select i1 %be, i32 %s4, i32 %v4
  %z4 = zext i32 %r4 to i64
  ret i64 %z4
w8:
  %v8 = load i64, ptr %p, align 1
  %s8 = call i64 @llvm.bswap.i64(i64 %v8)
  %r8 = select i1 %be, i64 %s8, i64 %v8
  ret i64 %r8
}

define void @rg_word_store(i64 %a, i64 %lg, i1 %be, i64 %v) alwaysinline {
entry:
  %p = inttoptr i64 %a to ptr
  switch i64 %lg, label %w8 [ i64 1, label %w2
                              i64 2, label %w4 ]
w2:
  %t2 = trunc i64 %v to i16
  %s2 = call i16 @llvm.bswap.i16(i16 %t2)
  %r2 = select i1 %be, i16 %s2, i16 %t2
  store i16 %r2, ptr %p, align 1
  ret void
w4:
  %t4 = trunc i64 %v to i32
  %s4 = call i32 @llvm.bswap.i32(i32 %t4)
  %r4 = select i1 %be, i32 %s4, i32 %t4
  store i32 %r4, ptr %p, align 1
  ret void
w8:
  %s8 = call i64 @llvm.bswap.i64(i64 %v)
  %r8 = select i1 %be, i64 %s8, i64 %v
  store i64 %r8, ptr %p, align 1
  ret void
}

; The n words of 2^lg bytes at off, off + stride, ... fit in nb bytes; stops
; when they do not. No product is made that can wrap: the bytes left after off
; and one word, divided by the stride, bound the steps; a stride of 0 reads one
; place.
define void @rg_words_fit(i64 %nb, i64 %off, i64 %stride, i64 %n, i64 %lg) {
entry:
  %none = icmp sle i64 %n, 0
  br i1 %none, label %ok, label %some
some:
  %size = shl i64 1, %lg
  %offneg = icmp slt i64 %off, 0
  %strneg = icmp slt i64 %stride, 0
  %neg = or i1 %offneg, %strneg
  br i1 %neg, label %bad, label %range
range:
  %left0 = sub i64 %nb, %off
  %offover = icmp sgt i64 %off, %nb
  %short = icmp slt i64 %left0, %size
  %left = sub i64 %left0, %size
  %still = icmp eq i64 %stride, 0
  %still1 = zext i1 %still to i64
  %d = add i64 %stride, %still1
  %lim = sdiv i64 %left, %d
  %n1 = sub i64 %n, 1
  %far0 = icmp sgt i64 %n1, %lim
  %moves = xor i1 %still, true
  %far = and i1 %far0, %moves
  %out0 = or i1 %offover, %short
  %over = or i1 %out0, %far
  br i1 %over, label %bad, label %ok
ok:
  ret void
bad:
  call void @rg_fatal(ptr @rg_msg_io, i64 24)
  unreachable
}

; 146 (dst, off, stride, src, mode): word i of src goes to the bytes of dst
; from off + stride * i; gives 0. dst is a Tensor[U8].
define i64 @rg_put_words_b(i64 %slots) {
entry:
  %dst = call i64 @rg_slot_at(i64 %slots, i64 0)
  %offv = call i64 @rg_slot_at(i64 %slots, i64 1)
  %strv = call i64 @rg_slot_at(i64 %slots, i64 2)
  %src = call i64 @rg_slot_at(i64 %slots, i64 3)
  %modev = call i64 @rg_slot_at(i64 %slots, i64 4)
  %off = call i64 @rg_int_arg(i64 %offv)
  %stride = call i64 @rg_int_arg(i64 %strv)
  %mode = call i64 @rg_int_arg(i64 %modev)
  %lg = and i64 %mode, 15
  %bebit = and i64 %mode, 16
  %be = icmp ne i64 %bebit, 0
  %nb = call i64 @rg_t_len(i64 %dst)
  %db = call i64 @rg_t_data(i64 %dst)
  %n = call i64 @rg_t_len(i64 %src)
  %sd = call i64 @rg_t_data(i64 %src)
  call void @rg_words_fit(i64 %nb, i64 %off, i64 %stride, i64 %n, i64 %lg)
  %base = add i64 %db, %off
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %body ]
  %more = icmp slt i64 %i, %n
  br i1 %more, label %body, label %done
body:
  %v = call i64 @rg_fuse_get(i64 %sd, i64 %i, i64 %lg)
  %step = mul i64 %i, %stride
  %a = add i64 %base, %step
  call void @rg_word_store(i64 %a, i64 %lg, i1 %be, i64 %v)
  %i1 = add i64 %i, 1
  br label %loop
done:
  ret i64 0
}

; 147 (src, off, stride, n, mode): a tensor of one dimension of n words read
; from the bytes of src at off, off + stride, ... src is a Tensor[U8].
define i64 @rg_get_words_b(i64 %slots) {
entry:
  %src = call i64 @rg_slot_at(i64 %slots, i64 0)
  %offv = call i64 @rg_slot_at(i64 %slots, i64 1)
  %strv = call i64 @rg_slot_at(i64 %slots, i64 2)
  %nv = call i64 @rg_slot_at(i64 %slots, i64 3)
  %modev = call i64 @rg_slot_at(i64 %slots, i64 4)
  %off = call i64 @rg_int_arg(i64 %offv)
  %stride = call i64 @rg_int_arg(i64 %strv)
  %n0 = call i64 @rg_int_arg(i64 %nv)
  %npos = icmp sgt i64 %n0, 0
  %n = select i1 %npos, i64 %n0, i64 0
  %mode = call i64 @rg_int_arg(i64 %modev)
  %lg = and i64 %mode, 15
  %bebit = and i64 %mode, 16
  %be = icmp ne i64 %bebit, 0
  %nb = call i64 @rg_t_len(i64 %src)
  %sb = call i64 @rg_t_data(i64 %src)
  call void @rg_words_fit(i64 %nb, i64 %off, i64 %stride, i64 %n, i64 %lg)
  %dims = alloca i64, align 8
  store i64 %n, ptr %dims, align 8
  %dp = ptrtoint ptr %dims to i64
  %packed = icmp ult i64 %lg, 3
  br i1 %packed, label %pk, label %wd
pk:
  %rp = call i64 @rg_pk_unset(i64 1, i64 %dp, i64 %lg)
  br label %fill
wd:
  %rw = call i64 @rg_t_new(i64 1, i64 %n)
  %rwd = call i64 @rg_t_dims(i64 %rw)
  call void @rg_st(i64 %rwd, i64 %n)
  br label %fill
fill:
  %r = phi i64 [ %rp, %pk ], [ %rw, %wd ]
  %dd = call i64 @rg_t_data(i64 %r)
  %base = add i64 %sb, %off
  br label %loop
loop:
  %i = phi i64 [ 0, %fill ], [ %i1, %body ]
  %more = icmp slt i64 %i, %n
  br i1 %more, label %body, label %done
body:
  %step = mul i64 %i, %stride
  %a = add i64 %base, %step
  %v = call i64 @rg_word_load(i64 %a, i64 %lg, i1 %be)
  call void @rg_fuse_put(i64 %dd, i64 %i, i64 %lg, i64 %v)
  %i1 = add i64 %i, 1
  br label %loop
done:
  ret i64 %r
}

; A numeric tensor of the same shape, one word per byte (echo).
define i64 @rg_u8_to_words(i64 %t) {
entry:
  %d = call i64 @rg_t_data(i64 %t)
  %k = call i64 @rg_t_rank(i64 %t)
  %lg = call i64 @rg_t_lg(i64 %t)
  %n = call i64 @rg_t_len(i64 %t)
  %r = call i64 @rg_t_new(i64 %k, i64 %n)
  %rdims = call i64 @rg_t_dims(i64 %r)
  %src = call i64 @rg_t_dims(i64 %t)
  %kb = shl i64 %k, 3
  call void @rg_copy(i64 %rdims, i64 %src, i64 %kb)
  %rd = call i64 @rg_t_data(i64 %r)
  %b = call i64 @rg_t_data(i64 %t)
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %body ]
  %more = icmp slt i64 %i, %n
  br i1 %more, label %body, label %done
body:
  %x = call i64 @rg_fuse_get(i64 %b, i64 %i, i64 %lg)
  call void @rg_word_set(i64 %rd, i64 %i, i64 %x)
  %i1 = add i64 %i, 1
  br label %loop
done:
  ret i64 %r
}

; A Tensor[U8] from a List of Ints 0 .. 255.
define i64 @rg_u8_from_list(i64 %xs) {
entry:
  %isl = call i1 @rg_has_tag(i64 %xs, i64 2)
  %n0 = call i64 @rg_llen(i64 %xs)
  %n = select i1 %isl, i64 %n0, i64 0
  br label %chk
chk:
  %i = phi i64 [ 0, %entry ], [ %i1, %cbody ]
  %more = icmp slt i64 %i, %n
  br i1 %more, label %cbody, label %make
cbody:
  %ea = call i64 @rg_list_at(i64 %xs, i64 %i)
  %e = call i64 @rg_ld(i64 %ea)
  %x = call i64 @rg_int_arg(i64 %e)
  call void @rg_u8_check(i64 %x)
  %i1 = add i64 %i, 1
  br label %chk
make:
  %dims = alloca i64, align 8
  store i64 %n, ptr %dims, align 8
  %dp = ptrtoint ptr %dims to i64
  %t = call i64 @rg_u8_new(i64 1, i64 %dp, i64 0)
  %b = call i64 @rg_t_data(i64 %t)
  br label %fill
fill:
  %j = phi i64 [ 0, %make ], [ %j1, %fbody ]
  %fm = icmp slt i64 %j, %n
  br i1 %fm, label %fbody, label %done
fbody:
  %fa = call i64 @rg_list_at(i64 %xs, i64 %j)
  %fe = call i64 @rg_ld(i64 %fa)
  %fx = call i64 @rg_int_arg(i64 %fe)
  %ba = add i64 %b, %j
  call void @rg_stb(i64 %ba, i64 %fx)
  %j1 = add i64 %j, 1
  br label %fill
done:
  ret i64 %t
}

; ── CRC-32 (IEEE 802.3, reflected 0xEDB88320) ────────────────

; What each value of a byte leaves after its eight bits.
@rg_crc_tab = private constant [256 x i32] [
  i32 0, i32 1996959894, i32 -301047508, i32 -1727442502, i32 124634137, i32 1886057615, i32 -379345611, i32 -1637575261,
  i32 249268274, i32 2044508324, i32 -522852066, i32 -1747789432, i32 162941995, i32 2125561021, i32 -407360249, i32 -1866523247,
  i32 498536548, i32 1789927666, i32 -205950648, i32 -2067906082, i32 450548861, i32 1843258603, i32 -187386543, i32 -2083289657,
  i32 325883990, i32 1684777152, i32 -43845254, i32 -1973040660, i32 335633487, i32 1661365465, i32 -99664541, i32 -1928851979,
  i32 997073096, i32 1281953886, i32 -715111964, i32 -1570279054, i32 1006888145, i32 1258607687, i32 -770865667, i32 -1526024853,
  i32 901097722, i32 1119000684, i32 -608450090, i32 -1396901568, i32 853044451, i32 1172266101, i32 -589951537, i32 -1412350631,
  i32 651767980, i32 1373503546, i32 -925412992, i32 -1076862698, i32 565507253, i32 1454621731, i32 -809855591, i32 -1195530993,
  i32 671266974, i32 1594198024, i32 -972236366, i32 -1324619484, i32 795835527, i32 1483230225, i32 -1050600021, i32 -1234817731,
  i32 1994146192, i32 31158534, i32 -1731059524, i32 -271249366, i32 1907459465, i32 112637215, i32 -1614814043, i32 -390540237,
  i32 2013776290, i32 251722036, i32 -1777751922, i32 -519137256, i32 2137656763, i32 141376813, i32 -1855689577, i32 -429695999,
  i32 1802195444, i32 476864866, i32 -2056965928, i32 -228458418, i32 1812370925, i32 453092731, i32 -2113342271, i32 -183516073,
  i32 1706088902, i32 314042704, i32 -1950435094, i32 -54949764, i32 1658658271, i32 366619977, i32 -1932296973, i32 -69972891,
  i32 1303535960, i32 984961486, i32 -1547960204, i32 -725929758, i32 1256170817, i32 1037604311, i32 -1529756563, i32 -740887301,
  i32 1131014506, i32 879679996, i32 -1385723834, i32 -631195440, i32 1141124467, i32 855842277, i32 -1442165665, i32 -586318647,
  i32 1342533948, i32 654459306, i32 -1106571248, i32 -921952122, i32 1466479909, i32 544179635, i32 -1184443383, i32 -832445281,
  i32 1591671054, i32 702138776, i32 -1328506846, i32 -942167884, i32 1504918807, i32 783551873, i32 -1212326853, i32 -1061524307,
  i32 -306674912, i32 -1698712650, i32 62317068, i32 1957810842, i32 -355121351, i32 -1647151185, i32 81470997, i32 1943803523,
  i32 -480048366, i32 -1805370492, i32 225274430, i32 2053790376, i32 -468791541, i32 -1828061283, i32 167816743, i32 2097651377,
  i32 -267414716, i32 -2029476910, i32 503444072, i32 1762050814, i32 -144550051, i32 -2140837941, i32 426522225, i32 1852507879,
  i32 -19653770, i32 -1982649376, i32 282753626, i32 1742555852, i32 -105259153, i32 -1900089351, i32 397917763, i32 1622183637,
  i32 -690576408, i32 -1580100738, i32 953729732, i32 1340076626, i32 -776247311, i32 -1497606297, i32 1068828381, i32 1219638859,
  i32 -670225446, i32 -1358292148, i32 906185462, i32 1090812512, i32 -547295293, i32 -1469587627, i32 829329135, i32 1181335161,
  i32 -882789492, i32 -1134132454, i32 628085408, i32 1382605366, i32 -871598187, i32 -1156888829, i32 570562233, i32 1426400815,
  i32 -977650754, i32 -1296233688, i32 733239954, i32 1555261956, i32 -1026031705, i32 -1244606671, i32 752459403, i32 1541320221,
  i32 -1687895376, i32 -328994266, i32 1969922972, i32 40735498, i32 -1677130071, i32 -351390145, i32 1913087877, i32 83908371,
  i32 -1782625662, i32 -491226604, i32 2075208622, i32 213261112, i32 -1831694693, i32 -438977011, i32 2094854071, i32 198958881,
  i32 -2032938284, i32 -237706686, i32 1759359992, i32 534414190, i32 -2118248755, i32 -155638181, i32 1873836001, i32 414664567,
  i32 -2012718362, i32 -15766928, i32 1711684554, i32 285281116, i32 -1889165569, i32 -127750551, i32 1634467795, i32 376229701,
  i32 -1609899400, i32 -686959890, i32 1308918612, i32 956543938, i32 -1486412191, i32 -799009033, i32 1231636301, i32 1047427035,
  i32 -1362007478, i32 -640263460, i32 1088359270, i32 936918000, i32 -1447252397, i32 -558129467, i32 1202900863, i32 817233897,
  i32 -1111625188, i32 -893730166, i32 1404277552, i32 615818150, i32 -1160759803, i32 -841546093, i32 1423857449, i32 601450431,
  i32 -1285129682, i32 -1000256840, i32 1567103746, i32 711928724, i32 -1274298825, i32 -1022587231, i32 1510334235, i32 755167117 ]

define i64 @rg_crc32(i64 %crc, i64 %p, i64 %n) {
entry:
  %c0 = trunc i64 %crc to i32
  %c0n = xor i32 %c0, -1
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %body ]
  %c = phi i32 [ %c0n, %entry ], [ %c1, %body ]
  %more = icmp slt i64 %i, %n
  br i1 %more, label %body, label %done
body:
  %a = add i64 %p, %i
  %b = call i64 @rg_ldb(i64 %a)
  %b32 = trunc i64 %b to i32
  %x = xor i32 %c, %b32
  %ix = and i32 %x, 255
  %ie = zext i32 %ix to i64
  %tp = getelementptr inbounds [256 x i32], ptr @rg_crc_tab, i64 0, i64 %ie
  %tv = load i32, ptr %tp, align 4
  %sh = lshr i32 %c, 8
  %c1 = xor i32 %tv, %sh
  %i1 = add i64 %i, 1
  br label %loop
done:
  %r = xor i32 %c, -1
  %r64 = zext i32 %r to i64
  ret i64 %r64
}

; 103 (data, from, to, crc)
define i64 @rg_crc_b(i64 %slots, i64 %n) {
entry:
  %dp = alloca i64, align 8
  %lp = alloca i64, align 8
  %v = call i64 @rg_slot_at(i64 %slots, i64 0)
  %fv = call i64 @rg_slot_at(i64 %slots, i64 1)
  %tv = call i64 @rg_slot_at(i64 %slots, i64 2)
  %cv = call i64 @rg_slot_at(i64 %slots, i64 3)
  %from = call i64 @rg_int_arg(i64 %fv)
  %to = call i64 @rg_int_arg(i64 %tv)
  %crc = call i64 @rg_int_arg(i64 %cv)
  %ok = call i1 @rg_bytes_of(i64 %v, ptr %dp, ptr %lp)
  %d = load i64, ptr %dp, align 8
  %l = load i64, ptr %lp, align 8
  %neg = icmp slt i64 %from, 0
  %rev = icmp sgt i64 %from, %to
  %past = icmp sgt i64 %to, %l
  %b1 = or i1 %neg, %rev
  %b2 = or i1 %b1, %past
  %nok = xor i1 %ok, true
  %bad = or i1 %b2, %nok
  br i1 %bad, label %fail, label %go
fail:
  call void @rg_fatal(ptr @rg_msg_crc, i64 32)
  unreachable
go:
  %s = add i64 %d, %from
  %len = sub i64 %to, %from
  %r = call i64 @rg_crc32(i64 %crc, i64 %s, i64 %len)
  %ri = call i64 @rg_int(i64 %r)
  ret i64 %ri
}


; ── Byte I/O ─────────────────────────────────────────────────

; 112 read bytes (path): the content, or an empty Tensor[U8].
define i64 @rg_read_bytes_b(i64 %slots, i64 %n) {
  %p = call i64 @rg_slot_at(i64 %slots, i64 0)
  %s = call i64 @rg_read_file_text(i64 %p)
  %sd = call i64 @rg_str_data(i64 %s)
  %sl = call i64 @rg_slen(i64 %s)
  %t = call i64 @rg_u8_from(i64 %sd, i64 %sl)
  %x = call i64 @rg_drop(i64 %s)
  ret i64 %t
}

; 113 write bytes (path, Tensor[U8] or List of Ints 0 .. 255): gives ().
define i64 @rg_write_bytes_b(i64 %slots, i64 %n) {
entry:
  %dp = alloca i64, align 8
  %lp = alloca i64, align 8
  %p = call i64 @rg_slot_at(i64 %slots, i64 0)
  %v = call i64 @rg_slot_at(i64 %slots, i64 1)
  %isl = call i1 @rg_has_tag(i64 %v, i64 2)
  br i1 %isl, label %list, label %bytes
list:
  %xn = call i64 @rg_llen(i64 %v)
  %cap = add i64 %xn, 8
  %buf = call i64 @rg_alloc(i64 %cap)
  br label %ll
ll:
  %i = phi i64 [ 0, %list ], [ %i1, %lok ]
  %more = icmp slt i64 %i, %xn
  br i1 %more, label %lbody, label %lwrite
lbody:
  %ea = call i64 @rg_list_at(i64 %v, i64 %i)
  %e = call i64 @rg_ld(i64 %ea)
  %x = call i64 @rg_int_arg(i64 %e)
  %ok = icmp ult i64 %x, 256
  br i1 %ok, label %lok, label %lbad
lbad:
  call void @rg_fatal(ptr @rg_msg_wbytes, i64 34)
  unreachable
lok:
  %ba = add i64 %buf, %i
  call void @rg_stb(i64 %ba, i64 %x)
  %i1 = add i64 %i, 1
  br label %ll
lwrite:
  call void @rg_write_out(i64 %p, i64 %buf, i64 %xn)
  call void @rg_free(i64 %buf)
  br label %done
bytes:
  %has = call i1 @rg_bytes_of(i64 %v, ptr %dp, ptr %lp)
  %d = load i64, ptr %dp, align 8
  %l = load i64, ptr %lp, align 8
  br i1 %has, label %bw, label %empty
bw:
  call void @rg_write_out(i64 %p, i64 %d, i64 %l)
  br label %done
empty:
  call void @rg_write_out(i64 %p, i64 0, i64 0)
  br label %done
done:
  ret i64 0
}

; Replace the file at path (a String) with n bytes at d.
define void @rg_write_out(i64 %path, i64 %d, i64 %n) {
entry:
  %ps = call i1 @rg_has_tag(i64 %path, i64 1)
  br i1 %ps, label %open, label %done
open:
  %pd = call i64 @rg_str_data(i64 %path)
  %pl = call i64 @rg_slen(i64 %path)
  %fd = call i64 @__rg_pal_open(i64 %pd, i64 %pl, i64 577, i64 438)
  %bad = icmp slt i64 %fd, 0
  br i1 %bad, label %done, label %write
write:
  %w = call i64 @rg_write_fd_all(i64 %fd, i64 %d, i64 %n)
  %c = call i64 @__rg_pal_close(i64 %fd)
  br label %done
done:
  ret void
}

; 114 / 115 (fd, t, from, count): read into / write from a byte range.
define i64 @rg_fd_range_b(i64 %read, i64 %slots, i64 %n) {
entry:
  %dp = alloca i64, align 8
  %lp = alloca i64, align 8
  %fv = call i64 @rg_slot_at(i64 %slots, i64 0)
  %t = call i64 @rg_slot_at(i64 %slots, i64 1)
  %av = call i64 @rg_slot_at(i64 %slots, i64 2)
  %cv = call i64 @rg_slot_at(i64 %slots, i64 3)
  %fd = call i64 @rg_int_arg(i64 %fv)
  %from = call i64 @rg_int_arg(i64 %av)
  %count = call i64 @rg_int_arg(i64 %cv)
  %ok = call i1 @rg_bytes_of(i64 %t, ptr %dp, ptr %lp)
  %d = load i64, ptr %dp, align 8
  %l = load i64, ptr %lp, align 8
  %b1 = icmp slt i64 %from, 0
  %b2 = icmp slt i64 %count, 0
  %b3 = icmp sgt i64 %from, %l
  %left = sub i64 %l, %from
  %b4 = icmp sgt i64 %count, %left
  %nok = xor i1 %ok, true
  %o1 = or i1 %b1, %b2
  %o2 = or i1 %o1, %b3
  %o3 = or i1 %o2, %b4
  %bad = or i1 %o3, %nok
  br i1 %bad, label %fail, label %go
fail:
  call void @rg_fatal(ptr @rg_msg_io, i64 24)
  unreachable
go:
  %a = add i64 %d, %from
  %rd = icmp ne i64 %read, 0
  br i1 %rd, label %by_read, label %by_write
by_read:
  %r1 = call i64 @rg_idle_read(i64 %fd, i64 %a, i64 %count)
  br label %done
by_write:
  %r2 = call i64 @__rg_pal_write(i64 %fd, i64 %a, i64 %count)
  br label %done
done:
  %r = phi i64 [ %r1, %by_read ], [ %r2, %by_write ]
  %ri = call i64 @rg_box_int(i64 %r)
  ret i64 %ri
}

; ── SipHash-1-3 (Aumasson and Bernstein; c = 1, d = 3) ───────

declare i64 @llvm.fshl.i64(i64, i64, i64)

; One SipRound over the state at v0 .. v3.
define internal void @rg_sipround(ptr %v0, ptr %v1, ptr %v2, ptr %v3) alwaysinline {
  %a0 = load i64, ptr %v0, align 8
  %a1 = load i64, ptr %v1, align 8
  %a2 = load i64, ptr %v2, align 8
  %a3 = load i64, ptr %v3, align 8
  %b0 = add i64 %a0, %a1
  %b1 = call i64 @llvm.fshl.i64(i64 %a1, i64 %a1, i64 13)
  %c1 = xor i64 %b1, %b0
  %c0 = call i64 @llvm.fshl.i64(i64 %b0, i64 %b0, i64 32)
  %b2 = add i64 %a2, %a3
  %b3 = call i64 @llvm.fshl.i64(i64 %a3, i64 %a3, i64 16)
  %c3 = xor i64 %b3, %b2
  %d0 = add i64 %c0, %c3
  %d3 = call i64 @llvm.fshl.i64(i64 %c3, i64 %c3, i64 21)
  %e3 = xor i64 %d3, %d0
  %d2 = add i64 %b2, %c1
  %d1 = call i64 @llvm.fshl.i64(i64 %c1, i64 %c1, i64 17)
  %e1 = xor i64 %d1, %d2
  %e2 = call i64 @llvm.fshl.i64(i64 %d2, i64 %d2, i64 32)
  store i64 %d0, ptr %v0, align 8
  store i64 %e1, ptr %v1, align 8
  store i64 %e2, ptr %v2, align 8
  store i64 %e3, ptr %v3, align 8
  ret void
}

; The 64-bit SipHash-1-3 of the n bytes at p with the key (k0, k1). Bytes are
; read one by one, so the result is the same on every target.
define i64 @rg_siphash13(i64 %k0, i64 %k1, i64 %p, i64 %n) {
entry:
  %v0 = alloca i64, align 8
  %v1 = alloca i64, align 8
  %v2 = alloca i64, align 8
  %v3 = alloca i64, align 8
  %i0 = xor i64 %k0, 8317987319222330741
  %i1 = xor i64 %k1, 7237128888997146477
  %i2 = xor i64 %k0, 7816392313619706465
  %i3 = xor i64 %k1, 8387220255154660723
  store i64 %i0, ptr %v0, align 8
  store i64 %i1, ptr %v1, align 8
  store i64 %i2, ptr %v2, align 8
  store i64 %i3, ptr %v3, align 8
  %whole = and i64 %n, -8
  br label %blocks
blocks:
  %at = phi i64 [ 0, %entry ], [ %at1, %block ]
  %more = icmp slt i64 %at, %whole
  br i1 %more, label %block, label %tail
block:
  %ba = add i64 %p, %at
  %m = call i64 @rg_sip_word(i64 %ba, i64 8)
  %x3 = load i64, ptr %v3, align 8
  %y3 = xor i64 %x3, %m
  store i64 %y3, ptr %v3, align 8
  call void @rg_sipround(ptr %v0, ptr %v1, ptr %v2, ptr %v3)
  %x0 = load i64, ptr %v0, align 8
  %y0 = xor i64 %x0, %m
  store i64 %y0, ptr %v0, align 8
  %at1 = add i64 %at, 8
  br label %blocks
tail:
  %ta = add i64 %p, %whole
  %left = sub i64 %n, %whole
  %tw = call i64 @rg_sip_word(i64 %ta, i64 %left)
  %top = shl i64 %n, 56
  %b = or i64 %tw, %top
  %t3 = load i64, ptr %v3, align 8
  %u3 = xor i64 %t3, %b
  store i64 %u3, ptr %v3, align 8
  call void @rg_sipround(ptr %v0, ptr %v1, ptr %v2, ptr %v3)
  %t0 = load i64, ptr %v0, align 8
  %u0 = xor i64 %t0, %b
  store i64 %u0, ptr %v0, align 8
  %t2 = load i64, ptr %v2, align 8
  %u2 = xor i64 %t2, 255
  store i64 %u2, ptr %v2, align 8
  call void @rg_sipround(ptr %v0, ptr %v1, ptr %v2, ptr %v3)
  call void @rg_sipround(ptr %v0, ptr %v1, ptr %v2, ptr %v3)
  call void @rg_sipround(ptr %v0, ptr %v1, ptr %v2, ptr %v3)
  %f0 = load i64, ptr %v0, align 8
  %f1 = load i64, ptr %v1, align 8
  %f2 = load i64, ptr %v2, align 8
  %f3 = load i64, ptr %v3, align 8
  %g0 = xor i64 %f0, %f1
  %g1 = xor i64 %f2, %f3
  %h = xor i64 %g0, %g1
  ret i64 %h
}

; The k bytes (0 .. 8) at a as a little-endian word.
define internal i64 @rg_sip_word(i64 %a, i64 %k) {
entry:
  br label %loop
loop:
  %j = phi i64 [ 0, %entry ], [ %j1, %body ]
  %w = phi i64 [ 0, %entry ], [ %w1, %body ]
  %m = icmp slt i64 %j, %k
  br i1 %m, label %body, label %done
body:
  %ba = add i64 %a, %j
  %bp = inttoptr i64 %ba to ptr
  %b8 = load i8, ptr %bp, align 1
  %b = zext i8 %b8 to i64
  %sh = shl i64 %j, 3
  %bs = shl i64 %b, %sh
  %w1 = or i64 %w, %bs
  %j1 = add i64 %j, 1
  br label %loop
done:
  ret i64 %w
}

; 148 (key, data, from, to): the 64 bits; 149: the low 32 bits. A key that is
; not 16 bytes, or a range outside the data, gives 0.
; @implements FR-COMP-033
define i64 @rg_sip_b(i64 %slots, i64 %low) {
entry:
  %kp = alloca i64, align 8
  %kl = alloca i64, align 8
  %dp = alloca i64, align 8
  %lp = alloca i64, align 8
  %kv = call i64 @rg_slot_at(i64 %slots, i64 0)
  %v = call i64 @rg_slot_at(i64 %slots, i64 1)
  %fv = call i64 @rg_slot_at(i64 %slots, i64 2)
  %tv = call i64 @rg_slot_at(i64 %slots, i64 3)
  %from = call i64 @rg_int_arg(i64 %fv)
  %to = call i64 @rg_int_arg(i64 %tv)
  %kok = call i1 @rg_bytes_of(i64 %kv, ptr %kp, ptr %kl)
  %ok = call i1 @rg_bytes_of(i64 %v, ptr %dp, ptr %lp)
  %k = load i64, ptr %kp, align 8
  %kn = load i64, ptr %kl, align 8
  %d = load i64, ptr %dp, align 8
  %l = load i64, ptr %lp, align 8
  %k16 = icmp eq i64 %kn, 16
  %neg = icmp slt i64 %from, 0
  %rev = icmp sgt i64 %from, %to
  %past = icmp sgt i64 %to, %l
  %b1 = or i1 %neg, %rev
  %b2 = or i1 %b1, %past
  %g1 = and i1 %kok, %ok
  %g2 = and i1 %g1, %k16
  %nb = xor i1 %b2, true
  %good = and i1 %g2, %nb
  br i1 %good, label %go, label %zero
zero:
  %z = call i64 @rg_int(i64 0)
  ret i64 %z
go:
  %k0 = call i64 @rg_sip_word(i64 %k, i64 8)
  %ka = add i64 %k, 8
  %k1 = call i64 @rg_sip_word(i64 %ka, i64 8)
  %s = add i64 %d, %from
  %len = sub i64 %to, %from
  %h = call i64 @rg_siphash13(i64 %k0, i64 %k1, i64 %s, i64 %len)
  %islow = icmp ne i64 %low, 0
  br i1 %islow, label %lowr, label %full
lowr:
  %h32 = and i64 %h, 4294967295
  %lr = call i64 @rg_int(i64 %h32)
  ret i64 %lr
full:
  %fr = call i64 @rg_box_int(i64 %h)
  ret i64 %fr
}

; ── Groups (FR-COMP-034, ADR-0017): the portable definitions ──

; A group is a packed tensor (elements of 1, 2 or 4 bytes) or, with elements of
; 8 bytes, a numeric tensor of one dimension: its data are the 64-bit words.
; The two look the same to the runtime, so the code that calls says which
; (`wide`: 1 for the numeric one); the type checker knows.
define i64 @rg_g_lg(i64 %g, i64 %wide) {
entry:
  %w = icmp ne i64 %wide, 0
  br i1 %w, label %words, label %packed
words:
  ret i64 3
packed:
  %lg = call i64 @rg_t_lg(i64 %g)
  ret i64 %lg
}

define i64 @rg_g_count(i64 %g, i64 %wide) {
entry:
  %w = icmp ne i64 %wide, 0
  br i1 %w, label %words, label %packed
words:
  %n = call i64 @rg_t_len(i64 %g)
  ret i64 %n
packed:
  %k = call i64 @rg_t_len(i64 %g)
  ret i64 %k
}

define i64 @rg_g_bytes(i64 %g, i64 %wide) {
entry:
  %w = icmp ne i64 %wide, 0
  br i1 %w, label %words, label %packed
words:
  %a = call i64 @rg_t_data(i64 %g)
  ret i64 %a
packed:
  %b = call i64 @rg_u8_bytes(i64 %g)
  ret i64 %b
}

; A new group of n elements of 2^lg bytes, all 0.
define i64 @rg_g_new(i64 %n, i64 %lg) {
entry:
  %w = icmp eq i64 %lg, 3
  br i1 %w, label %words, label %packed
words:
  %t = call i64 @rg_t_new(i64 1, i64 %n)
  %td = call i64 @rg_t_dims(i64 %t)
  call void @rg_word_set(i64 %td, i64 0, i64 %n)
  %ta = call i64 @rg_t_data(i64 %t)
  %tb = shl i64 %n, 3
  call void @rg_fill(i64 %ta, i8 0, i64 %tb)
  ret i64 %t
packed:
  %dims = alloca i64, align 8
  store i64 %n, ptr %dims, align 8
  %dp = ptrtoint ptr %dims to i64
  %r = call i64 @rg_pk_new(i64 1, i64 %dp, i64 0, i64 %lg)
  ret i64 %r
}

; The address of the first byte.
define i64 @rg_u8_bytes(i64 %t) {
  %d = call i64 @rg_t_data(i64 %t)
  %k = call i64 @rg_u8_rank(i64 %t)
  %w = add i64 %k, 1
  %o = shl i64 %w, 3
  %a = add i64 %d, %o
  ret i64 %a
}

; A packed tensor holds elements of 1, 2 or 4 bytes (U8, U16, U32): the first
; data word is rank + (lg << 32), lg the size as a power of two. A Tensor[U8]
; has lg 0, so its word is its rank.
define i64 @rg_u8_rank(i64 %t) {
  %d = call i64 @rg_t_data(i64 %t)
  %h = call i64 @rg_ld(i64 %d)
  %k = and i64 %h, 4294967295
  ret i64 %k
}
