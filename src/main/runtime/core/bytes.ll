; ============================================================
; src/main/runtime/core/bytes.ll
; Byte tensors, CRC-32 and byte I/O (FR-COMP-022, FR-COMP-023,
; docs/etc/runtime_ext.md, ADR-0013).
;
; A Tensor[U8] is a numeric tensor (tag 5) whose shape is [W] and whose W
; data words hold: word 0 the rank k, words 1 .. k the dimensions, then the
; bytes, packed and zero padded to a whole word.
;
; Builtins (they take their slots; a borrowed slot is cleared, not dropped):
;   103 crc32 range (data, from, to, crc)
;   148 siphash13 range (key, data, from, to), 149 siphash13 range low
;   104 new (fill, d1 .. dk)    105 t_(i ..) (i1 .. ik, t borrowed)
;   106 t_(i ..) = v (i1 .. ik, v, t borrowed)   107 dim (k, t borrowed)
;   108 from str  109 to str  110 to list  111 to words (for echo)
;   112 read bytes (path)  113 write bytes (path, data)
;   114 sys read into, 115 sys write from (fd, t, from, count)
;   119 from list   (20, 21, 36, 89, 117, 118 were SHA-256: in the crypto library from 1.0.56)
; System calls, execve and sockets (116, 120, 125 .. 135) are not part of
; the wasm32 target (FR-COMP-026): they stop with rg_no_builtin.
; @implements FR-COMP-023
; ============================================================

declare i64 @rg_t_kind(i64)
declare void @rg_t_set_kind(i64, i64)
declare i64 @rg_ld(i64)
declare i64 @rg_fuse_get(i64, i64, i64)
declare i64 @rg_fuse_leaf(i64)
declare i64 @rg_fuse_len(i64, i64)
declare i64 @rg_fuse_data(i64, i64)
declare void @rg_fuse_put(i64, i64, i64, i64)
declare void @rg_st(i64, i64)
declare i64 @rg_ldb(i64)
declare void @rg_stb(i64, i64)
declare i1 @rg_has_tag(i64, i64)
declare i64 @rg_w1(i64)
declare i64 @rg_alloc(i64)
declare void @rg_free(i64)
declare void @rg_copy(i64, i64, i64)
declare void @rg_fill(i64, i8, i64)
declare i64 @rg_str_alloc(i64, i64)
declare i64 @rg_str_from(i64, i64)
declare i64 @rg_str_data(i64)
declare i64 @rg_str_len(i64)
declare i64 @rg_list_alloc(i64, i64)
declare i64 @rg_list_at(i64, i64)
declare i64 @rg_list_len(i64)
declare i64 @rg_box_int(i64)
declare i64 @rg_int(i64)
declare i64 @__rg_rt_drop_val(i64)
declare void @rg_fatal(ptr, i64) noreturn
declare void @rg_oob() noreturn
declare void @rg_no_builtin(i64) noreturn
declare void @rg_drop_slots(i64, i64)
declare i64 @rg_w2(i64)
declare i64 @__rg_rt_make_tuple(i64, i64)
declare i64 @rg_idem_get(i64, i64, i64)
declare i64 @rg_idem_put(i64)
declare i64 @rg_idem_take()
declare i64 @rg_t_new(i64, i64)
declare i64 @rg_t_data(i64)
declare i64 @rg_t_len(i64)
declare i64 @rg_t_rank(i64)
declare i64 @rg_t_dims(i64)
declare i64 @rg_word_at(i64, i64)
declare void @rg_word_set(i64, i64, i64)
declare i64 @rg_raw_word(i64)
declare i64 @rg_index_of(i64)
declare i64 @rg_read_file(i64)
declare i64 @rg_write_fd_all(i64, i64, i64)
declare i64 @__rg_pal_open(i64, i64, i64, i64)
declare i64 @__rg_pal_close(i64)
declare i64 @__rg_pal_read(i64, i64, i64)
declare i64 @__rg_pal_write(i64, i64, i64)
declare i32 @llvm.fshr.i32(i32, i32, i32)

@rg_msg_u8 = private constant [24 x i8] c"U8 element out of 0..255"
@rg_msg_words = private constant [80 x i8] c"tensor u32 from bytes: the number of bytes is not a multiple of the element size"
@rg_msg_ilv = private constant [65 x i8] c"tensor interleave: the tensors differ in their number of elements"
@rg_msg_ilv0 = private constant [32 x i8] c"tensor interleave: an empty list"
@rg_msg_u16 = private constant [27 x i8] c"U16 element out of 0..65535"
@rg_msg_u32 = private constant [32 x i8] c"U32 element out of 0..4294967295"
@rg_msg_crc = private constant [32 x i8] c"crc32 range: range out of bounds"
@rg_msg_wbytes = private constant [34 x i8] c"write bytes: element out of 0..255"
@rg_msg_io = private constant [24 x i8] c"byte range out of bounds"
@rg_hex = private constant [16 x i8] c"0123456789abcdef"
@rg_crc_tab = internal global [256 x i32] zeroinitializer
@rg_crc_ready = internal global i1 false

; ── Tensor[U8] ───────────────────────────────────────────────

; A packed tensor holds elements of 1, 2 or 4 bytes (U8, U16, U32): the first
; data word is rank + (lg << 32), lg the size as a power of two. A Tensor[U8]
; has lg 0, so its word is its rank.
define i64 @rg_u8_rank(i64 %t) {
  %d = call i64 @rg_t_data(i64 %t)
  %h = call i64 @rg_ld(i64 %d)
  %k = and i64 %h, 4294967295
  ret i64 %k
}

define i64 @rg_u8_lg(i64 %t) {
  %d = call i64 @rg_t_data(i64 %t)
  %h = call i64 @rg_ld(i64 %d)
  %lg = lshr i64 %h, 32
  ret i64 %lg
}

define i64 @rg_u8_count(i64 %t) {
entry:
  %d = call i64 @rg_t_data(i64 %t)
  %k = call i64 @rg_u8_rank(i64 %t)
  br label %loop
loop:
  %j = phi i64 [ 0, %entry ], [ %j1, %body ]
  %n = phi i64 [ 1, %entry ], [ %n1, %body ]
  %more = icmp slt i64 %j, %k
  br i1 %more, label %body, label %done
body:
  %j1 = add i64 %j, 1
  %x = call i64 @rg_word_at(i64 %d, i64 %j1)
  %n1 = mul i64 %n, %x
  br label %loop
done:
  ret i64 %n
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

; A new Tensor[U8] of rank k with the dimensions at dims (negative as 0),
; every byte fill.
define i64 @rg_u8_new(i64 %k, i64 %dims, i64 %fill) {
  %t = call i64 @rg_pk_new(i64 %k, i64 %dims, i64 %fill, i64 0)
  ret i64 %t
}

; The same for elements of 2^lg bytes.
define i64 @rg_pk_new(i64 %k, i64 %dims, i64 %fill, i64 %lg) {
entry:
  br label %prod
prod:
  %j = phi i64 [ 0, %entry ], [ %j1, %pbody ]
  %n = phi i64 [ 1, %entry ], [ %n1, %pbody ]
  %more = icmp slt i64 %j, %k
  br i1 %more, label %pbody, label %make
pbody:
  %x = call i64 @rg_word_at(i64 %dims, i64 %j)
  %pos = icmp sgt i64 %x, 0
  %x1 = select i1 %pos, i64 %x, i64 0
  %n1 = mul i64 %n, %x1
  %j1 = add i64 %j, 1
  br label %prod
make:
  %nb = shl i64 %n, %lg
  %n7 = add i64 %nb, 7
  %nw = lshr i64 %n7, 3
  %h = add i64 %k, 1
  %w = add i64 %h, %nw
  %t = call i64 @rg_t_new(i64 1, i64 %w)
  %sd = call i64 @rg_t_dims(i64 %t)
  call void @rg_st(i64 %sd, i64 %w)
  %d = call i64 @rg_t_data(i64 %t)
  %wb = shl i64 %w, 3
  call void @rg_fill(i64 %d, i8 0, i64 %wb)
  %lgs = shl i64 %lg, 32
  %hdr = or i64 %k, %lgs
  call void @rg_st(i64 %d, i64 %hdr)
  ; kind 3 + lg: B, H or W (FINDINGS A52)
  %pkk = add i64 %lg, 3
  call void @rg_t_set_kind(i64 %t, i64 %pkk)
  br label %dl
dl:
  %i = phi i64 [ 0, %make ], [ %i1, %dbody ]
  %dm = icmp slt i64 %i, %k
  br i1 %dm, label %dbody, label %bytes
dbody:
  %y = call i64 @rg_word_at(i64 %dims, i64 %i)
  %ypos = icmp sgt i64 %y, 0
  %y1 = select i1 %ypos, i64 %y, i64 0
  %i1 = add i64 %i, 1
  call void @rg_word_set(i64 %d, i64 %i1, i64 %y1)
  br label %dl
bytes:
  %b = call i64 @rg_u8_bytes(i64 %t)
  %fz = icmp eq i64 %fill, 0
  br i1 %fz, label %made, label %fl
fl:
  %fi = phi i64 [ 0, %bytes ], [ %fi1, %flb ]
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
  %b = call i64 @rg_u8_bytes(i64 %t)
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
  %sl = call i64 @rg_str_len(i64 %v)
  store i64 %sd, ptr %data, align 8
  store i64 %sl, ptr %len, align 8
  ret i1 true
t:
  %ist = call i1 @rg_has_tag(i64 %v, i64 5)
  br i1 %ist, label %u8, label %no
u8:
  %b = call i64 @rg_u8_bytes(i64 %v)
  %n = call i64 @rg_u8_count(i64 %v)
  store i64 %b, ptr %data, align 8
  store i64 %n, ptr %len, align 8
  ret i1 true
no:
  store i64 0, ptr %data, align 8
  store i64 0, ptr %len, align 8
  ret i1 false
}

; The byte offset of the k indices at idx (cleared) in t; stops when the
; rank differs or an index is out of range.
define i64 @rg_u8_offset(i64 %t, i64 %idx, i64 %k) {
entry:
  %d = call i64 @rg_t_data(i64 %t)
  %rank = call i64 @rg_u8_rank(i64 %t)
  %same = icmp eq i64 %rank, %k
  br i1 %same, label %loop, label %bad
loop:
  %j = phi i64 [ 0, %entry ], [ %j1, %ok ]
  %off = phi i64 [ 0, %entry ], [ %off1, %ok ]
  %more = icmp slt i64 %j, %k
  br i1 %more, label %body, label %done
body:
  %sa0 = shl i64 %j, 3
  %sa = add i64 %idx, %sa0
  %iv = call i64 @rg_ld(i64 %sa)
  call void @rg_st(i64 %sa, i64 0)
  %x = call i64 @__rg_rt_drop_val(i64 %iv)
  %i = call i64 @rg_index_of(i64 %iv)
  %j1 = add i64 %j, 1
  %dim = call i64 @rg_word_at(i64 %d, i64 %j1)
  %in = icmp ult i64 %i, %dim
  br i1 %in, label %ok, label %bad
ok:
  %m = mul i64 %off, %dim
  %off1 = add i64 %m, %i
  br label %loop
done:
  ret i64 %off
bad:
  call void @rg_oob()
  unreachable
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

; An element of 2^lg bytes: 0 .. 2^(8 * 2^lg) - 1.
define void @rg_pk_check(i64 %b, i64 %lg) {
entry:
  switch i64 %lg, label %w1 [ i64 1, label %w2
                              i64 2, label %w4 ]
w1:
  call void @rg_u8_check(i64 %b)
  ret void
w2:
  %ok2 = icmp ult i64 %b, 65536
  br i1 %ok2, label %good, label %bad2
w4:
  %ok4 = icmp ult i64 %b, 4294967296
  br i1 %ok4, label %good, label %bad4
good:
  ret void
bad2:
  call void @rg_fatal(ptr @rg_msg_u16, i64 27)
  unreachable
bad4:
  call void @rg_fatal(ptr @rg_msg_u32, i64 32)
  unreachable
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

; 104 (fill, d1 .. dk)
define i64 @rg_u8_new_b(i64 %slots, i64 %n) {
entry:
  %dims = alloca i64, i64 %n, align 8
  %dp = ptrtoint ptr %dims to i64
  %fv = call i64 @rg_slot_at(i64 %slots, i64 0)
  %fill = call i64 @rg_int_arg(i64 %fv)
  call void @rg_u8_check(i64 %fill)
  %k = sub i64 %n, 1
  br label %loop
loop:
  %j = phi i64 [ 0, %entry ], [ %j1, %body ]
  %more = icmp slt i64 %j, %k
  br i1 %more, label %body, label %done
body:
  %j1 = add i64 %j, 1
  %dv = call i64 @rg_slot_at(i64 %slots, i64 %j1)
  %d = call i64 @rg_int_arg(i64 %dv)
  call void @rg_word_set(i64 %dp, i64 %j, i64 %d)
  br label %loop
done:
  call void @rg_drop_slots(i64 %slots, i64 %n)
  %t = call i64 @rg_u8_new(i64 %k, i64 %dp, i64 %fill)
  ret i64 %t
}

; 141 (lg, fill, d1 .. dk): a packed tensor of elements of 2^lg bytes.
define i64 @rg_pk_new_b(i64 %slots, i64 %n) {
entry:
  %dims = alloca i64, i64 %n, align 8
  %dp = ptrtoint ptr %dims to i64
  %lv = call i64 @rg_slot_at(i64 %slots, i64 0)
  %lg = call i64 @rg_int_arg(i64 %lv)
  %fv = call i64 @rg_slot_at(i64 %slots, i64 1)
  %fill = call i64 @rg_int_arg(i64 %fv)
  call void @rg_pk_check(i64 %fill, i64 %lg)
  %k = sub i64 %n, 2
  br label %loop
loop:
  %j = phi i64 [ 0, %entry ], [ %j1, %body ]
  %more = icmp slt i64 %j, %k
  br i1 %more, label %body, label %done
body:
  %j1 = add i64 %j, 1
  %j2 = add i64 %j, 2
  %dv = call i64 @rg_slot_at(i64 %slots, i64 %j2)
  %d = call i64 @rg_int_arg(i64 %dv)
  call void @rg_word_set(i64 %dp, i64 %j, i64 %d)
  br label %loop
done:
  call void @rg_drop_slots(i64 %slots, i64 %n)
  %t = call i64 @rg_pk_new(i64 %k, i64 %dp, i64 %fill, i64 %lg)
  ret i64 %t
}

; ── Bytes and words, and tensors side by side (FR-COMP-031) ───
; The elements of a packed tensor are stored in the order of their bytes
; (the low byte first), so its bytes and its words are the same memory.

; 142: a Tensor[U8] of one dimension with the bytes of a packed tensor.
define i64 @rg_pk_bytes(i64 %t) {
  %lg = call i64 @rg_u8_lg(i64 %t)
  %n = call i64 @rg_u8_count(i64 %t)
  %nb = shl i64 %n, %lg
  %dims = alloca i64, align 8
  store i64 %nb, ptr %dims, align 8
  %dp = ptrtoint ptr %dims to i64
  %r = call i64 @rg_u8_new(i64 1, i64 %dp, i64 0)
  %dst = call i64 @rg_u8_bytes(i64 %r)
  %src = call i64 @rg_u8_bytes(i64 %t)
  call void @rg_copy(i64 %dst, i64 %src, i64 %nb)
  ret i64 %r
}

; 143, 145: a packed tensor of one dimension, of elements of 2^lg bytes, with
; the bytes of a Tensor[U8]; stops when the bytes are not a whole number of
; elements.
define i64 @rg_pk_words(i64 %b, i64 %lg) {
entry:
  %nb = call i64 @rg_u8_count(i64 %b)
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
  %r = call i64 @rg_pk_new(i64 1, i64 %dp, i64 0, i64 %lg)
  %dst = call i64 @rg_u8_bytes(i64 %r)
  %src = call i64 @rg_u8_bytes(i64 %b)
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
  %k0 = call i64 @rg_list_len(i64 %xs)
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
  %n = call i64 @rg_fuse_len(i64 %f, i64 %lg)
  %total = mul i64 %n, %k
  %dims = alloca i64, align 8
  store i64 %total, ptr %dims, align 8
  %dp = ptrtoint ptr %dims to i64
  %packed = icmp ult i64 %lg, 3
  br i1 %packed, label %pk, label %wd
pk:
  %rp = call i64 @rg_pk_new(i64 1, i64 %dp, i64 0, i64 %lg)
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
  %dst = call i64 @rg_fuse_data(i64 %r, i64 %lg)
  br label %each
each:
  %j = phi i64 [ 0, %fill ], [ %j1, %next ]
  %jm = icmp ult i64 %j, %k
  br i1 %jm, label %one, label %done
one:
  %ta = call i64 @rg_list_at(i64 %xs, i64 %j)
  %t0 = call i64 @rg_ld(i64 %ta)
  %t = call i64 @rg_fuse_leaf(i64 %t0)
  %tn = call i64 @rg_fuse_len(i64 %t, i64 %lg)
  %same = icmp eq i64 %tn, %n
  br i1 %same, label %copy, label %differ
copy:
  %src = call i64 @rg_fuse_data(i64 %t, i64 %lg)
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
; when they do not.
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
  %n1 = sub i64 %n, 1
  %span = mul i64 %n1, %stride
  %lastw = add i64 %off, %span
  %endb = add i64 %lastw, %size
  %over0 = icmp ugt i64 %endb, %nb
  %wrap = icmp ult i64 %endb, %off
  %over = or i1 %over0, %wrap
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
  %nb = call i64 @rg_u8_count(i64 %dst)
  %db = call i64 @rg_u8_bytes(i64 %dst)
  %n = call i64 @rg_fuse_len(i64 %src, i64 %lg)
  %sd = call i64 @rg_fuse_data(i64 %src, i64 %lg)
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
  %nb = call i64 @rg_u8_count(i64 %src)
  %sb = call i64 @rg_u8_bytes(i64 %src)
  call void @rg_words_fit(i64 %nb, i64 %off, i64 %stride, i64 %n, i64 %lg)
  %dims = alloca i64, align 8
  store i64 %n, ptr %dims, align 8
  %dp = ptrtoint ptr %dims to i64
  %packed = icmp ult i64 %lg, 3
  br i1 %packed, label %pk, label %wd
pk:
  %rp = call i64 @rg_pk_new(i64 1, i64 %dp, i64 0, i64 %lg)
  br label %fill
wd:
  %rw = call i64 @rg_t_new(i64 1, i64 %n)
  %rwd = call i64 @rg_t_dims(i64 %rw)
  call void @rg_st(i64 %rwd, i64 %n)
  br label %fill
fill:
  %r = phi i64 [ %rp, %pk ], [ %rw, %wd ]
  %dd = call i64 @rg_fuse_data(i64 %r, i64 %lg)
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

; 105 (i1 .. ik, t borrowed)
define i64 @rg_u8_get_b(i64 %slots, i64 %n) {
  %k = sub i64 %n, 1
  %ta0 = shl i64 %k, 3
  %ta = add i64 %slots, %ta0
  %t = call i64 @rg_ld(i64 %ta)
  call void @rg_st(i64 %ta, i64 0)
  %off = call i64 @rg_u8_offset(i64 %t, i64 %slots, i64 %k)
  %b = call i64 @rg_u8_bytes(i64 %t)
  %lg = call i64 @rg_u8_lg(i64 %t)
  %x = call i64 @rg_fuse_get(i64 %b, i64 %off, i64 %lg)
  %r = call i64 @rg_int(i64 %x)
  ret i64 %r
}

; 106 (i1 .. ik, v, t borrowed)
define i64 @rg_u8_set_b(i64 %slots, i64 %n) {
  %k1 = sub i64 %n, 1
  %ta0 = shl i64 %k1, 3
  %ta = add i64 %slots, %ta0
  %t = call i64 @rg_ld(i64 %ta)
  call void @rg_st(i64 %ta, i64 0)
  %k = sub i64 %n, 2
  %va0 = shl i64 %k, 3
  %va = add i64 %slots, %va0
  %vv = call i64 @rg_ld(i64 %va)
  %v = call i64 @rg_int_arg(i64 %vv)
  %lg = call i64 @rg_u8_lg(i64 %t)
  call void @rg_pk_check(i64 %v, i64 %lg)
  call void @rg_st(i64 %va, i64 0)
  %x = call i64 @__rg_rt_drop_val(i64 %vv)
  %off = call i64 @rg_u8_offset(i64 %t, i64 %slots, i64 %k)
  %b = call i64 @rg_u8_bytes(i64 %t)
  call void @rg_fuse_put(i64 %b, i64 %off, i64 %lg, i64 %v)
  ret i64 0
}

; 107 (k, t borrowed): the rank (k = 0) or dimension k.
define i64 @rg_u8_dim_b(i64 %slots) {
entry:
  %kv = call i64 @rg_ld(i64 %slots)
  %k = call i64 @rg_int_arg(i64 %kv)
  call void @rg_st(i64 %slots, i64 0)
  %s1 = add i64 %slots, 8
  %t = call i64 @rg_ld(i64 %s1)
  call void @rg_st(i64 %s1, i64 0)
  %d = call i64 @rg_t_data(i64 %t)
  %rank = call i64 @rg_u8_rank(i64 %t)
  %z = icmp eq i64 %k, 0
  br i1 %z, label %r, label %dim
r:
  %rr = call i64 @rg_int(i64 %rank)
  ret i64 %rr
dim:
  %in = icmp ule i64 %k, %rank
  br i1 %in, label %get, label %zero
get:
  %x = call i64 @rg_word_at(i64 %d, i64 %k)
  %rx = call i64 @rg_int(i64 %x)
  ret i64 %rx
zero:
  %r0 = call i64 @rg_int(i64 0)
  ret i64 %r0
}

; A List of Ints, one per byte of t.
define i64 @rg_u8_to_list(i64 %t) {
entry:
  %n = call i64 @rg_u8_count(i64 %t)
  %b = call i64 @rg_u8_bytes(i64 %t)
  %lg = call i64 @rg_u8_lg(i64 %t)
  %out = call i64 @rg_list_alloc(i64 %n, i64 %n)
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %body ]
  %more = icmp slt i64 %i, %n
  br i1 %more, label %body, label %done
body:
  %x = call i64 @rg_fuse_get(i64 %b, i64 %i, i64 %lg)
  %v = call i64 @rg_int(i64 %x)
  %oa = call i64 @rg_list_at(i64 %out, i64 %i)
  call void @rg_st(i64 %oa, i64 %v)
  %i1 = add i64 %i, 1
  br label %loop
done:
  ret i64 %out
}

; A numeric tensor of the same shape, one word per byte (echo).
define i64 @rg_u8_to_words(i64 %t) {
entry:
  %d = call i64 @rg_t_data(i64 %t)
  %k = call i64 @rg_u8_rank(i64 %t)
  %lg = call i64 @rg_u8_lg(i64 %t)
  %n = call i64 @rg_u8_count(i64 %t)
  %r = call i64 @rg_t_new(i64 %k, i64 %n)
  %rdims = call i64 @rg_t_dims(i64 %r)
  %src = add i64 %d, 8
  %kb = shl i64 %k, 3
  call void @rg_copy(i64 %rdims, i64 %src, i64 %kb)
  %rd = call i64 @rg_t_data(i64 %r)
  %b = call i64 @rg_u8_bytes(i64 %t)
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
  %n0 = call i64 @rg_list_len(i64 %xs)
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
  %b = call i64 @rg_u8_bytes(i64 %t)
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

define void @rg_crc_init() {
entry:
  br label %outer
outer:
  %i = phi i32 [ 0, %entry ], [ %i1, %store ]
  %om = icmp ult i32 %i, 256
  br i1 %om, label %bits, label %done
bits:
  br label %inner
inner:
  %c = phi i32 [ %i, %bits ], [ %c1, %inner ]
  %k = phi i32 [ 0, %bits ], [ %k1, %inner ]
  %low = and i32 %c, 1
  %sh = lshr i32 %c, 1
  %x = xor i32 %sh, -306674912
  %odd = icmp ne i32 %low, 0
  %c1 = select i1 %odd, i32 %x, i32 %sh
  %k1 = add i32 %k, 1
  %km = icmp ult i32 %k1, 8
  br i1 %km, label %inner, label %store
store:
  %ie = zext i32 %i to i64
  %p = getelementptr inbounds [256 x i32], ptr @rg_crc_tab, i64 0, i64 %ie
  store i32 %c1, ptr %p, align 4
  %i1 = add i32 %i, 1
  br label %outer
done:
  store i1 true, ptr @rg_crc_ready, align 1
  ret void
}

define i64 @rg_crc32(i64 %crc, i64 %p, i64 %n) {
entry:
  %ready = load i1, ptr @rg_crc_ready, align 1
  br i1 %ready, label %go, label %init
init:
  call void @rg_crc_init()
  br label %go
go:
  %c0 = trunc i64 %crc to i32
  %c0n = xor i32 %c0, -1
  br label %loop
loop:
  %i = phi i64 [ 0, %go ], [ %i1, %body ]
  %c = phi i32 [ %c0n, %go ], [ %c1, %body ]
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
  call void @rg_drop_slots(i64 %slots, i64 %n)
  %ri = call i64 @rg_int(i64 %r)
  ret i64 %ri
}


declare void @llvm.memcpy.p0.p0.i64(ptr, ptr, i64, i1)

; ── Byte I/O ─────────────────────────────────────────────────

; 112 read bytes (path): the content, or an empty Tensor[U8].
define i64 @rg_read_bytes_b(i64 %slots, i64 %n) {
  %p = call i64 @rg_slot_at(i64 %slots, i64 0)
  %s = call i64 @rg_read_file(i64 %p)
  %sd = call i64 @rg_str_data(i64 %s)
  %sl = call i64 @rg_str_len(i64 %s)
  %t = call i64 @rg_u8_from(i64 %sd, i64 %sl)
  %x = call i64 @__rg_rt_drop_val(i64 %s)
  call void @rg_drop_slots(i64 %slots, i64 %n)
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
  %xn = call i64 @rg_list_len(i64 %v)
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
  call void @rg_drop_slots(i64 %slots, i64 %n)
  ret i64 0
}

; Replace the file at path (a String) with n bytes at d.
define void @rg_write_out(i64 %path, i64 %d, i64 %n) {
entry:
  %ps = call i1 @rg_has_tag(i64 %path, i64 1)
  br i1 %ps, label %open, label %done
open:
  %pd = call i64 @rg_str_data(i64 %path)
  %pl = call i64 @rg_str_len(i64 %path)
  %fd = call i64 @__rg_pal_open(i64 %pd, i64 %pl, i64 577, i64 420)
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
define i64 @rg_fd_range_b(i64 %id, i64 %slots, i64 %n) {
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
  %rd = icmp eq i64 %id, 114
  br i1 %rd, label %read, label %write
read:
  %r1 = call i64 @__rg_pal_read(i64 %fd, i64 %a, i64 %count)
  br label %done
write:
  %r2 = call i64 @__rg_pal_write(i64 %fd, i64 %a, i64 %count)
  br label %done
done:
  %r = phi i64 [ %r1, %read ], [ %r2, %write ]
  call void @rg_drop_slots(i64 %slots, i64 %n)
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
@rg_msg_grp_idx = private constant [40 x i8] c"group pick: an index is out of the group"
@rg_msg_grp_kind = private constant [50 x i8] c"group pick two: the groups have different elements"
@rg_msg_grp_as = private constant [58 x i8] c"group as: the bytes are not a whole number of the elements"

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
  %lg = call i64 @rg_u8_lg(i64 %g)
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
  %k = call i64 @rg_u8_count(i64 %g)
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

; 150 (g, list) and 151 (a, b, list): a group of the elements the list names,
; in its order; with two groups an index from the size of a on names b.
; 162 and 163: the same for groups of 64-bit elements.
define i64 @rg_grp_pick(i64 %a, i64 %b, i64 %xs, i64 %two, i64 %wide) {
entry:
  %lg = call i64 @rg_g_lg(i64 %a, i64 %wide)
  %lgb = call i64 @rg_g_lg(i64 %b, i64 %wide)
  %samek = icmp eq i64 %lg, %lgb
  br i1 %samek, label %go, label %kind
kind:
  call void @rg_fatal(ptr @rg_msg_grp_kind, i64 50)
  unreachable
go:
  %na = call i64 @rg_g_count(i64 %a, i64 %wide)
  %nb0 = call i64 @rg_g_count(i64 %b, i64 %wide)
  %is2 = icmp ne i64 %two, 0
  %nb = select i1 %is2, i64 %nb0, i64 0
  %tot = add i64 %na, %nb
  %n = call i64 @rg_list_len(i64 %xs)
  %r = call i64 @rg_g_new(i64 %n, i64 %lg)
  %dst = call i64 @rg_g_bytes(i64 %r, i64 %wide)
  %sa = call i64 @rg_g_bytes(i64 %a, i64 %wide)
  %sb = call i64 @rg_g_bytes(i64 %b, i64 %wide)
  br label %loop
loop:
  %i = phi i64 [ 0, %go ], [ %i1, %put ]
  %more = icmp slt i64 %i, %n
  br i1 %more, label %body, label %done
body:
  %xa = call i64 @rg_list_at(i64 %xs, i64 %i)
  %xv = call i64 @rg_ld(i64 %xa)
  %idx = call i64 @rg_int_arg(i64 %xv)
  %neg = icmp slt i64 %idx, 0
  %past = icmp sge i64 %idx, %tot
  %bad = or i1 %neg, %past
  br i1 %bad, label %oob, label %put
oob:
  call void @rg_fatal(ptr @rg_msg_grp_idx, i64 40)
  unreachable
put:
  %ina = icmp slt i64 %idx, %na
  %src = select i1 %ina, i64 %sa, i64 %sb
  %jb = sub i64 %idx, %na
  %j = select i1 %ina, i64 %idx, i64 %jb
  %v = call i64 @rg_fuse_get(i64 %src, i64 %j, i64 %lg)
  call void @rg_fuse_put(i64 %dst, i64 %i, i64 %lg, i64 %v)
  %i1 = add i64 %i, 1
  br label %loop
done:
  ret i64 %r
}

; 152, 153, 154 (g): the same bytes as a group of elements of 2^lgd bytes.
; 161 (g, lgd, wide): the same, to 64-bit elements too (lgd 3) and from them
; (`wide`).
define i64 @rg_grp_as(i64 %g, i64 %lgd, i64 %wide) {
entry:
  %lg = call i64 @rg_g_lg(i64 %g, i64 %wide)
  %n = call i64 @rg_g_count(i64 %g, i64 %wide)
  %nb = shl i64 %n, %lg
  %size = shl i64 1, %lgd
  %mask = sub i64 %size, 1
  %rest = and i64 %nb, %mask
  %whole = icmp eq i64 %rest, 0
  br i1 %whole, label %make, label %bad
bad:
  call void @rg_fatal(ptr @rg_msg_grp_as, i64 58)
  unreachable
make:
  %m = lshr i64 %nb, %lgd
  %r = call i64 @rg_g_new(i64 %m, i64 %lgd)
  %dw = icmp eq i64 %lgd, 3
  %dwide = zext i1 %dw to i64
  %dst = call i64 @rg_g_bytes(i64 %r, i64 %dwide)
  %src = call i64 @rg_g_bytes(i64 %g, i64 %wide)
  call void @rg_copy(i64 %dst, i64 %src, i64 %nb)
  ret i64 %r
}

@rg_msg_grp_row = private constant [84 x i8] c"a row of a table of groups: the table needs two dimensions and the row must be in it"
@rg_msg_grp_put = private constant [78 x i8] c"a row write of a group: the group must have the size and the elements of a row"

; The address of row r of the packed table t of two dimensions, and the bytes
; of a row in *nbp; stops when t has another rank or r is not a row.
define i64 @rg_grp_row_at(i64 %t, i64 %r, ptr %nbp) {
entry:
  %k = call i64 @rg_u8_rank(i64 %t)
  %is2 = icmp eq i64 %k, 2
  br i1 %is2, label %dims, label %bad
dims:
  %d = call i64 @rg_t_data(i64 %t)
  %rows = call i64 @rg_word_at(i64 %d, i64 1)
  %cols = call i64 @rg_word_at(i64 %d, i64 2)
  %neg = icmp slt i64 %r, 0
  %past = icmp sge i64 %r, %rows
  %out = or i1 %neg, %past
  br i1 %out, label %bad, label %ok
bad:
  call void @rg_fatal(ptr @rg_msg_grp_row, i64 84)
  unreachable
ok:
  %lg = call i64 @rg_u8_lg(i64 %t)
  %nb = shl i64 %cols, %lg
  store i64 %nb, ptr %nbp, align 8
  %base = call i64 @rg_u8_bytes(i64 %t)
  %off = mul i64 %r, %nb
  %a = add i64 %base, %off
  ret i64 %a
}

; 155 (t, r): row r of a packed table as a group (a copy).
define i64 @rg_grp_row(i64 %t, i64 %r) {
  %nbp = alloca i64, align 8
  %src = call i64 @rg_grp_row_at(i64 %t, i64 %r, ptr %nbp)
  %nb = load i64, ptr %nbp, align 8
  %lg = call i64 @rg_u8_lg(i64 %t)
  %n = lshr i64 %nb, %lg
  %dims = alloca i64, align 8
  store i64 %n, ptr %dims, align 8
  %dp = ptrtoint ptr %dims to i64
  %g = call i64 @rg_pk_new(i64 1, i64 %dp, i64 0, i64 %lg)
  %dst = call i64 @rg_u8_bytes(i64 %g)
  call void @rg_copy(i64 %dst, i64 %src, i64 %nb)
  ret i64 %g
}

; 156 (r, g, t): the group g becomes row r of the packed table t (t is borrowed).
define void @rg_grp_row_put(i64 %t, i64 %r, i64 %g) {
entry:
  %nbp = alloca i64, align 8
  %dst = call i64 @rg_grp_row_at(i64 %t, i64 %r, ptr %nbp)
  %nb = load i64, ptr %nbp, align 8
  %lgt = call i64 @rg_u8_lg(i64 %t)
  %lgg = call i64 @rg_u8_lg(i64 %g)
  %ng = call i64 @rg_u8_count(i64 %g)
  %gb = shl i64 %ng, %lgg
  %s1 = icmp eq i64 %lgt, %lgg
  %s2 = icmp eq i64 %gb, %nb
  %same = and i1 %s1, %s2
  br i1 %same, label %copy, label %bad
bad:
  call void @rg_fatal(ptr @rg_msg_grp_put, i64 78)
  unreachable
copy:
  %src = call i64 @rg_u8_bytes(i64 %g)
  call void @rg_copy(i64 %dst, i64 %src, i64 %nb)
  ret void
}

; The address of row r of the table t, whose rows have k elements, and the
; bytes of a row in *nbp. The table has two dimensions with rows of k, or one
; dimension that is a multiple of k (the same bytes in the same order).
; `wide`: a table of 64-bit elements, a numeric tensor (see rg_g_lg).
define i64 @rg_rows_at(i64 %t, i64 %r, i64 %k, i64 %wide, ptr %nbp) {
entry:
  %ist = call i1 @rg_has_tag(i64 %t, i64 5)
  %kpos = icmp sgt i64 %k, 0
  %can = and i1 %ist, %kpos
  br i1 %can, label %kind, label %shape
kind:
  %w = icmp ne i64 %wide, 0
  br i1 %w, label %words, label %packed
words:
  %wrank = call i64 @rg_t_rank(i64 %t)
  %wdims = call i64 @rg_t_dims(i64 %t)
  %wd0 = call i64 @rg_word_at(i64 %wdims, i64 0)
  %wtwo = icmp eq i64 %wrank, 2
  br i1 %wtwo, label %wcols, label %ranks
wcols:
  %wd1 = call i64 @rg_word_at(i64 %wdims, i64 1)
  br label %ranks
packed:
  %prank = call i64 @rg_u8_rank(i64 %t)
  %pd = call i64 @rg_t_data(i64 %t)
  %pd0 = call i64 @rg_word_at(i64 %pd, i64 1)
  %ptwo = icmp eq i64 %prank, 2
  br i1 %ptwo, label %pcols, label %ranks
pcols:
  %pd1 = call i64 @rg_word_at(i64 %pd, i64 2)
  br label %ranks
ranks:
  %rank = phi i64 [ %wrank, %words ], [ 2, %wcols ], [ %prank, %packed ], [ 2, %pcols ]
  %d0 = phi i64 [ %wd0, %words ], [ %wd0, %wcols ], [ %pd0, %packed ], [ %pd0, %pcols ]
  %d1 = phi i64 [ 0, %words ], [ %wd1, %wcols ], [ 0, %packed ], [ %pd1, %pcols ]
  %two = icmp eq i64 %rank, 2
  br i1 %two, label %table, label %flat
table:
  %same = icmp eq i64 %d1, %k
  br i1 %same, label %row, label %shape
flat:
  %one = icmp eq i64 %rank, 1
  %rem = urem i64 %d0, %k
  %whole = icmp eq i64 %rem, 0
  %fok = and i1 %one, %whole
  br i1 %fok, label %frows, label %shape
frows:
  %fr = udiv i64 %d0, %k
  br label %row
row:
  %rows = phi i64 [ %d0, %table ], [ %fr, %frows ]
  %in = icmp ult i64 %r, %rows
  br i1 %in, label %ok, label %out
shape:
  call void @rg_fatal(ptr @rg_msg_cpu_rows, i64 130)
  unreachable
out:
  call void @rg_fatal(ptr @rg_msg_cpu_row, i64 58)
  unreachable
ok:
  %lg = call i64 @rg_g_lg(i64 %t, i64 %wide)
  %nb = shl i64 %k, %lg
  store i64 %nb, ptr %nbp, align 8
  %base = call i64 @rg_g_bytes(i64 %t, i64 %wide)
  %off = mul i64 %r, %nb
  %a = add i64 %base, %off
  ret i64 %a
}

; 164 (t, r, k, wide): row r of a table with rows of k elements, as a group (a
; copy). The portable form of a loop over rows reads its rows with this: the
; table may have one dimension.
define i64 @rg_rows_get(i64 %t, i64 %r, i64 %k, i64 %wide) {
  %nbp = alloca i64, align 8
  %src = call i64 @rg_rows_at(i64 %t, i64 %r, i64 %k, i64 %wide, ptr %nbp)
  %nb = load i64, ptr %nbp, align 8
  %lg = call i64 @rg_g_lg(i64 %t, i64 %wide)
  %g = call i64 @rg_g_new(i64 %k, i64 %lg)
  %dst = call i64 @rg_g_bytes(i64 %g, i64 %wide)
  call void @rg_copy(i64 %dst, i64 %src, i64 %nb)
  ret i64 %g
}

; 165 (r, g, t, wide): the group g becomes row r of the table t (borrowed),
; whose rows have the elements of g.
define void @rg_rows_put(i64 %t, i64 %r, i64 %g, i64 %wide) {
entry:
  %nbp = alloca i64, align 8
  %k = call i64 @rg_g_count(i64 %g, i64 %wide)
  %dst = call i64 @rg_rows_at(i64 %t, i64 %r, i64 %k, i64 %wide, ptr %nbp)
  %nb = load i64, ptr %nbp, align 8
  %lgt = call i64 @rg_g_lg(i64 %t, i64 %wide)
  %lgg = call i64 @rg_g_lg(i64 %g, i64 %wide)
  %same = icmp eq i64 %lgt, %lgg
  br i1 %same, label %copy, label %bad
bad:
  call void @rg_fatal(ptr @rg_msg_grp_put, i64 78)
  unreachable
copy:
  %src = call i64 @rg_g_bytes(i64 %g, i64 %wide)
  call void @rg_copy(i64 %dst, i64 %src, i64 %nb)
  ret void
}

@rg_msg_cpu_arg = private constant [90 x i8] c"a processor operation: an argument is not a group of the size and the elements it declares"

; The entry points the code of a processor operation calls (the LLVM back end
; writes that code; these have their own names so that it declares them once).
; A group or a table of elements of 1, 2 or 4 bytes (lg 0, 1, 2) is a packed
; tensor. One of 8 bytes (lg 3) is a numeric tensor: its data are the 64-bit
; words themselves (tensor.ll). The code that calls says which with lg; the
; type checker has made sure the tensor is of that kind.
; cpu_open (t, k, lg): the address of the k elements of 2^lg bytes of group t.
define i64 @rg_cpu_open(i64 %t, i64 %k, i64 %lg) {
entry:
  %ist = call i1 @rg_has_tag(i64 %t, i64 5)
  br i1 %ist, label %kind, label %bad
kind:
  %wide = icmp eq i64 %lg, 3
  br i1 %wide, label %words, label %shape
words:
  %wn = call i64 @rg_t_len(i64 %t)
  %wok = icmp eq i64 %wn, %k
  br i1 %wok, label %wyes, label %bad
wyes:
  %wa = call i64 @rg_t_data(i64 %t)
  ret i64 %wa
shape:
  %lgt = call i64 @rg_u8_lg(i64 %t)
  %n = call i64 @rg_u8_count(i64 %t)
  %s1 = icmp eq i64 %lgt, %lg
  %s2 = icmp eq i64 %n, %k
  %ok = and i1 %s1, %s2
  br i1 %ok, label %yes, label %bad
bad:
  call void @rg_fatal(ptr @rg_msg_cpu_arg, i64 90)
  unreachable
yes:
  %a = call i64 @rg_u8_bytes(i64 %t)
  ret i64 %a
}

; cpu_table (t, lg): the address of the elements of a table.
define i64 @rg_cpu_table(i64 %t, i64 %lg) {
entry:
  %ist = call i1 @rg_has_tag(i64 %t, i64 5)
  br i1 %ist, label %kind, label %bad
bad:
  call void @rg_fatal(ptr @rg_msg_cpu_arg, i64 90)
  unreachable
kind:
  %wide = icmp eq i64 %lg, 3
  br i1 %wide, label %words, label %yes
words:
  %wa = call i64 @rg_t_data(i64 %t)
  ret i64 %wa
yes:
  %a = call i64 @rg_u8_bytes(i64 %t)
  ret i64 %a
}

; cpu_new (k, lg, addr): a new group of k elements of 2^lg bytes; its bytes are at *addr.
define i64 @rg_cpu_new(i64 %k, i64 %lg, ptr %addr) {
entry:
  %wide = icmp eq i64 %lg, 3
  br i1 %wide, label %words, label %packed
words:
  %w = call i64 @rg_t_new(i64 1, i64 %k)
  %wd = call i64 @rg_t_dims(i64 %w)
  call void @rg_word_set(i64 %wd, i64 0, i64 %k)
  %wa = call i64 @rg_t_data(i64 %w)
  store i64 %wa, ptr %addr, align 8
  ret i64 %w
packed:
  %dims = alloca i64, align 8
  store i64 %k, ptr %dims, align 8
  %dp = ptrtoint ptr %dims to i64
  %g = call i64 @rg_pk_new(i64 1, i64 %dp, i64 0, i64 %lg)
  %a = call i64 @rg_u8_bytes(i64 %g)
  store i64 %a, ptr %addr, align 8
  ret i64 %g
}

define i64 @rg_cpu_int(i64 %v) {
  %n = call i64 @rg_int_arg(i64 %v)
  ret i64 %n
}

define void @rg_cpu_drop(ptr %slots, i64 %n) {
  %s = ptrtoint ptr %slots to i64
  call void @rg_drop_slots(i64 %s, i64 %n)
  ret void
}

define i64 @rg_cpu_tuple(ptr %slots, i64 %n) {
  %s = ptrtoint ptr %slots to i64
  %t = call i64 @__rg_rt_make_tuple(i64 %s, i64 %n)
  ret i64 %t
}

@rg_msg_cpu_rows = private constant [130 x i8] c"a loop over the rows of a table: the table needs rows of the size the function declares, or one dimension that is a multiple of it"
@rg_msg_cpu_row = private constant [58 x i8] c"a loop over the rows of a table: a row is out of the table"

; cpu_rows (t, k, lg): the number of rows of the table t, whose rows have k
; elements of 2^lg bytes. The table has two dimensions with rows of k, or one
; dimension with a number of elements that is a multiple of k: the elements
; are in the same order either way, so a text turned into a tensor is read by
; rows as it is, without a copy.
define i64 @rg_cpu_rows(i64 %t, i64 %k, i64 %lg) {
entry:
  %ist = call i1 @rg_has_tag(i64 %t, i64 5)
  br i1 %ist, label %kind, label %bad
kind:
  %wide = icmp eq i64 %lg, 3
  br i1 %wide, label %words, label %shape
words:
  %wrank = call i64 @rg_t_rank(i64 %t)
  %wdims = call i64 @rg_t_dims(i64 %t)
  %wd0 = call i64 @rg_word_at(i64 %wdims, i64 0)
  %wone = icmp eq i64 %wrank, 1
  br i1 %wone, label %flat, label %wtwo
wtwo:
  %wis2 = icmp eq i64 %wrank, 2
  br i1 %wis2, label %wcols, label %bad
wcols:
  %wc = call i64 @rg_word_at(i64 %wdims, i64 1)
  %wsame = icmp eq i64 %wc, %k
  br i1 %wsame, label %wyes, label %bad
wyes:
  ret i64 %wd0
shape:
  %rank = call i64 @rg_u8_rank(i64 %t)
  %lgt = call i64 @rg_u8_lg(i64 %t)
  %d = call i64 @rg_t_data(i64 %t)
  %d0 = call i64 @rg_word_at(i64 %d, i64 1)
  %s2 = icmp eq i64 %lgt, %lg
  br i1 %s2, label %ranks, label %bad
ranks:
  %one = icmp eq i64 %rank, 1
  br i1 %one, label %flat, label %two
two:
  %is2 = icmp eq i64 %rank, 2
  br i1 %is2, label %cols, label %bad
cols:
  %c = call i64 @rg_word_at(i64 %d, i64 2)
  %s3 = icmp eq i64 %c, %k
  br i1 %s3, label %yes, label %bad
flat:
  %n = phi i64 [ %wd0, %words ], [ %d0, %ranks ]
  %rem = urem i64 %n, %k
  %whole = icmp eq i64 %rem, 0
  br i1 %whole, label %fyes, label %bad
fyes:
  %fr = udiv i64 %n, %k
  ret i64 %fr
bad:
  call void @rg_fatal(ptr @rg_msg_cpu_rows, i64 130)
  unreachable
yes:
  ret i64 %d0
}

; cpu_check (r, rows): stops the program when r is not a row.
define void @rg_cpu_check(i64 %r, i64 %rows) {
entry:
  %in = icmp ult i64 %r, %rows
  br i1 %in, label %ok, label %bad
bad:
  call void @rg_fatal(ptr @rg_msg_cpu_row, i64 58)
  unreachable
ok:
  ret void
}

; ── Dispatch ─────────────────────────────────────────────────

; 167 (k, t1, .., tn-1): the first k tensors are those a loop writes in place,
; the others those it reads. True when each tensor written is on a block of
; elements of its own among all that are listed (two tensors that are only
; read may share one). One question for a loop of several statements
; (FR-COMP-031 AC-37, ADR-0020 "As built (1.0.95)"). The tensors are lent:
; their slots are emptied here, not dropped. The block of each tensor listed is
; read once into %wblk (0 for a value that is no tensor); then each tensor written
; is compared with those after it, a number with a number. Up to 1.1.64 the block
; of the second tensor of each pair was read again for every pair: with sixteen
; tensors written (120 pairs) a question took 2 312 instructions, 1 324 from
; 1.1.65, and ten double rounds of ChaCha20 written in place took 1.13 times the
; same rounds with new names on LLVM, 1.06 times from 1.1.65 (FINDINGS B32).
define i64 @rg_write_apart(i64 %slots, i64 %n) {
entry:
  %wblk = alloca i64, i64 %n, align 8
  %k167v = call i64 @rg_slot_at(i64 %slots, i64 0)
  %k167 = call i64 @rg_int_arg(i64 %k167v)
  br label %wb_l
wb_l:
  %wl = phi i64 [ 1, %entry ], [ %wl1, %wb_lnext ]
  %wlmore = icmp slt i64 %wl, %n
  br i1 %wlmore, label %wb_lbody, label %wa_i
wb_lbody:
  %wlv = call i64 @rg_slot_at(i64 %slots, i64 %wl)
  %wlt = call i1 @rg_has_tag(i64 %wlv, i64 5)
  br i1 %wlt, label %wb_ltensor, label %wb_lnext
wb_ltensor:
  %wld = call i64 @rg_w2(i64 %wlv)
  br label %wb_lnext
wb_lnext:
  %wlb = phi i64 [ %wld, %wb_ltensor ], [ 0, %wb_lbody ]
  %wlp = getelementptr inbounds i64, ptr %wblk, i64 %wl
  store i64 %wlb, ptr %wlp, align 8
  %wl1 = add i64 %wl, 1
  br label %wb_l
wa_i:
  %wi = phi i64 [ 1, %wb_l ], [ %wi1, %wa_inext ]
  %wimore = icmp sle i64 %wi, %k167
  br i1 %wimore, label %wa_ibody, label %wa_yes
wa_ibody:
  %wap = getelementptr inbounds i64, ptr %wblk, i64 %wi
  %wad = load i64, ptr %wap, align 8
  %wat = icmp ne i64 %wad, 0
  br i1 %wat, label %wa_j0, label %wa_inext
wa_j0:
  %wj0 = add i64 %wi, 1
  br label %wa_j
wa_j:
  %wj = phi i64 [ %wj0, %wa_j0 ], [ %wj1, %wa_jnext ]
  %wjmore = icmp slt i64 %wj, %n
  br i1 %wjmore, label %wa_cmp, label %wa_inext
wa_cmp:
  %wbp = getelementptr inbounds i64, ptr %wblk, i64 %wj
  %wbd = load i64, ptr %wbp, align 8
  %wsame = icmp eq i64 %wad, %wbd
  br i1 %wsame, label %wa_no, label %wa_jnext
wa_jnext:
  %wj1 = add i64 %wj, 1
  br label %wa_j
wa_inext:
  %wi1 = add i64 %wi, 1
  br label %wa_i
wa_yes:
  br label %wa_clear
wa_no:
  br label %wa_clear
wa_clear:
  %wres = phi i64 [ 6, %wa_yes ], [ 2, %wa_no ]
  br label %wa_c
wa_c:
  %wc = phi i64 [ 1, %wa_clear ], [ %wc1, %wa_cbody ]
  %wcmore = icmp slt i64 %wc, %n
  br i1 %wcmore, label %wa_cbody, label %wa_done
wa_cbody:
  %wco = shl i64 %wc, 3
  %wca = add i64 %slots, %wco
  call void @rg_st(i64 %wca, i64 0)
  %wc1 = add i64 %wc, 1
  br label %wa_c
wa_done:
  ret i64 %wres
}

define i64 @rg_builtin_bytes(i64 %id, i64 %slots, i64 %n) {
entry:
  switch i64 %id, label %none [ i64 103, label %crc
                                i64 104, label %new
                                i64 105, label %get
                                i64 106, label %set
                                i64 107, label %dim
                                i64 108, label %fromstr
                                i64 109, label %tostr
                                i64 110, label %tolist
                                i64 111, label %towords
                                i64 112, label %readb
                                i64 113, label %writeb
                                i64 114, label %range
                                i64 115, label %range
                                i64 119, label %fromlist
                                i64 141, label %pknew
                                i64 142, label %bytesof
                                i64 143, label %words16
                                i64 145, label %words32
                                i64 144, label %ilv
                                i64 146, label %putw
                                i64 147, label %getw
                                i64 148, label %sip
                                i64 149, label %siplow
                                i64 150, label %gpick
                                i64 151, label %gpick2
                                i64 152, label %gas0
                                i64 153, label %gas1
                                i64 154, label %gas2
                                i64 155, label %grow
                                i64 156, label %gput
                                i64 157, label %gas3
                                i64 158, label %idget
                                i64 159, label %idput
                                i64 160, label %idtake
                                i64 161, label %gasw
                                i64 162, label %gpickw
                                i64 163, label %gpick2w
                                i64 164, label %rowsget
                                i64 165, label %rowsput
                                i64 166, label %apart
                                i64 167, label %wapart ]
idget:
  ; (arguments.., function): the last slot is the number of the idem function
  %na158 = sub i64 %n, 1
  %io158 = shl i64 %na158, 3
  %ia158 = add i64 %slots, %io158
  %iv158 = call i64 @rg_ld(i64 %ia158)
  call void @rg_st(i64 %ia158, i64 0)
  %id158 = call i64 @rg_int_arg(i64 %iv158)
  %r158 = call i64 @rg_idem_get(i64 %slots, i64 %na158, i64 %id158)
  ret i64 %r158
idput:
  ; (result, function): the result is taken from its slot
  %v159 = call i64 @rg_ld(i64 %slots)
  call void @rg_st(i64 %slots, i64 0)
  %r159 = call i64 @rg_idem_put(i64 %v159)
  call void @rg_drop_slots(i64 %slots, i64 %n)
  ret i64 %r159
idtake:
  %r160 = call i64 @rg_idem_take()
  ret i64 %r160
gas3:
  %g157 = call i64 @rg_slot_at(i64 %slots, i64 0)
  %r157 = call i64 @rg_grp_as(i64 %g157, i64 3, i64 0)
  call void @rg_drop_slots(i64 %slots, i64 %n)
  ret i64 %r157
gasw:
  %g161 = call i64 @rg_slot_at(i64 %slots, i64 0)
  %l161v = call i64 @rg_slot_at(i64 %slots, i64 1)
  %l161 = call i64 @rg_int_arg(i64 %l161v)
  %w161v = call i64 @rg_slot_at(i64 %slots, i64 2)
  %w161 = call i64 @rg_int_arg(i64 %w161v)
  %r161 = call i64 @rg_grp_as(i64 %g161, i64 %l161, i64 %w161)
  call void @rg_drop_slots(i64 %slots, i64 %n)
  ret i64 %r161
rowsget:
  %t164 = call i64 @rg_slot_at(i64 %slots, i64 0)
  %r164v = call i64 @rg_slot_at(i64 %slots, i64 1)
  %r164 = call i64 @rg_int_arg(i64 %r164v)
  %k164v = call i64 @rg_slot_at(i64 %slots, i64 2)
  %k164 = call i64 @rg_int_arg(i64 %k164v)
  %w164v = call i64 @rg_slot_at(i64 %slots, i64 3)
  %w164 = call i64 @rg_int_arg(i64 %w164v)
  %g164 = call i64 @rg_rows_get(i64 %t164, i64 %r164, i64 %k164, i64 %w164)
  call void @rg_drop_slots(i64 %slots, i64 %n)
  ret i64 %g164
wapart:
  %wres = call i64 @rg_write_apart(i64 %slots, i64 %n)
  ret i64 %wres
apart:
  ; 166 (a, b): true when the two values are not two tensors on one block of
  ; elements. A view of a tensor, or the same bytes read at another width, is
  ; another tensor on the same block: the question is about the block, so two
  ; parts of one block that do not meet are not apart either (the safe side).
  ; For a step that repeats and writes in place (FR-COMP-036 AC-20, ADR-0021).
  %a166 = call i64 @rg_slot_at(i64 %slots, i64 0)
  %b166 = call i64 @rg_slot_at(i64 %slots, i64 1)
  %ta166 = call i1 @rg_has_tag(i64 %a166, i64 5)
  %tb166 = call i1 @rg_has_tag(i64 %b166, i64 5)
  %both166 = and i1 %ta166, %tb166
  br i1 %both166, label %apart2, label %apartyes
apart2:
  %da166 = call i64 @rg_w2(i64 %a166)
  %db166 = call i64 @rg_w2(i64 %b166)
  %same166 = icmp eq i64 %da166, %db166
  br i1 %same166, label %apartno, label %apartyes
apartyes:
  call void @rg_drop_slots(i64 %slots, i64 %n)
  ret i64 6
apartno:
  call void @rg_drop_slots(i64 %slots, i64 %n)
  ret i64 2
rowsput:
  %r165v = call i64 @rg_slot_at(i64 %slots, i64 0)
  %r165 = call i64 @rg_int_arg(i64 %r165v)
  %g165 = call i64 @rg_slot_at(i64 %slots, i64 1)
  %t165 = call i64 @rg_slot_at(i64 %slots, i64 2)
  %w165v = call i64 @rg_slot_at(i64 %slots, i64 3)
  %w165 = call i64 @rg_int_arg(i64 %w165v)
  call void @rg_rows_put(i64 %t165, i64 %r165, i64 %g165, i64 %w165)
  %ta165 = add i64 %slots, 16
  call void @rg_st(i64 %ta165, i64 0)
  call void @rg_drop_slots(i64 %slots, i64 %n)
  %u165 = call i64 @rg_int(i64 0)
  ret i64 %u165
gpickw:
  %g162 = call i64 @rg_slot_at(i64 %slots, i64 0)
  %x162 = call i64 @rg_slot_at(i64 %slots, i64 1)
  %r162 = call i64 @rg_grp_pick(i64 %g162, i64 %g162, i64 %x162, i64 0, i64 1)
  call void @rg_drop_slots(i64 %slots, i64 %n)
  ret i64 %r162
gpick2w:
  %a163 = call i64 @rg_slot_at(i64 %slots, i64 0)
  %b163 = call i64 @rg_slot_at(i64 %slots, i64 1)
  %x163 = call i64 @rg_slot_at(i64 %slots, i64 2)
  %r163 = call i64 @rg_grp_pick(i64 %a163, i64 %b163, i64 %x163, i64 1, i64 1)
  call void @rg_drop_slots(i64 %slots, i64 %n)
  ret i64 %r163
grow:
  %t155 = call i64 @rg_slot_at(i64 %slots, i64 0)
  %rv155 = call i64 @rg_slot_at(i64 %slots, i64 1)
  %ri155 = call i64 @rg_int_arg(i64 %rv155)
  %r155 = call i64 @rg_grp_row(i64 %t155, i64 %ri155)
  call void @rg_drop_slots(i64 %slots, i64 %n)
  ret i64 %r155
gput:
  %rv156 = call i64 @rg_slot_at(i64 %slots, i64 0)
  %ri156 = call i64 @rg_int_arg(i64 %rv156)
  %g156 = call i64 @rg_slot_at(i64 %slots, i64 1)
  %t156 = call i64 @rg_slot_at(i64 %slots, i64 2)
  call void @rg_grp_row_put(i64 %t156, i64 %ri156, i64 %g156)
  %ta156 = add i64 %slots, 16
  call void @rg_st(i64 %ta156, i64 0)
  call void @rg_drop_slots(i64 %slots, i64 %n)
  %u156 = call i64 @rg_int(i64 0)
  ret i64 %u156
gpick:
  %g150 = call i64 @rg_slot_at(i64 %slots, i64 0)
  %x150 = call i64 @rg_slot_at(i64 %slots, i64 1)
  %r150 = call i64 @rg_grp_pick(i64 %g150, i64 %g150, i64 %x150, i64 0, i64 0)
  call void @rg_drop_slots(i64 %slots, i64 %n)
  ret i64 %r150
gpick2:
  %a151 = call i64 @rg_slot_at(i64 %slots, i64 0)
  %b151 = call i64 @rg_slot_at(i64 %slots, i64 1)
  %x151 = call i64 @rg_slot_at(i64 %slots, i64 2)
  %r151 = call i64 @rg_grp_pick(i64 %a151, i64 %b151, i64 %x151, i64 1, i64 0)
  call void @rg_drop_slots(i64 %slots, i64 %n)
  ret i64 %r151
gas0:
  %g152 = call i64 @rg_slot_at(i64 %slots, i64 0)
  %r152 = call i64 @rg_grp_as(i64 %g152, i64 0, i64 0)
  call void @rg_drop_slots(i64 %slots, i64 %n)
  ret i64 %r152
gas1:
  %g153 = call i64 @rg_slot_at(i64 %slots, i64 0)
  %r153 = call i64 @rg_grp_as(i64 %g153, i64 1, i64 0)
  call void @rg_drop_slots(i64 %slots, i64 %n)
  ret i64 %r153
gas2:
  %g154 = call i64 @rg_slot_at(i64 %slots, i64 0)
  %r154 = call i64 @rg_grp_as(i64 %g154, i64 2, i64 0)
  call void @rg_drop_slots(i64 %slots, i64 %n)
  ret i64 %r154
sip:
  %r148 = call i64 @rg_sip_b(i64 %slots, i64 0)
  call void @rg_drop_slots(i64 %slots, i64 %n)
  ret i64 %r148
siplow:
  %r149 = call i64 @rg_sip_b(i64 %slots, i64 1)
  call void @rg_drop_slots(i64 %slots, i64 %n)
  ret i64 %r149
putw:
  %r146 = call i64 @rg_put_words_b(i64 %slots)
  call void @rg_drop_slots(i64 %slots, i64 %n)
  ret i64 %r146
getw:
  %r147 = call i64 @rg_get_words_b(i64 %slots)
  call void @rg_drop_slots(i64 %slots, i64 %n)
  ret i64 %r147
bytesof:
  %v142 = call i64 @rg_slot_at(i64 %slots, i64 0)
  %r142 = call i64 @rg_pk_bytes(i64 %v142)
  call void @rg_drop_slots(i64 %slots, i64 %n)
  ret i64 %r142
words16:
  %v143 = call i64 @rg_slot_at(i64 %slots, i64 0)
  %r143 = call i64 @rg_pk_words(i64 %v143, i64 1)
  call void @rg_drop_slots(i64 %slots, i64 %n)
  ret i64 %r143
words32:
  %v145 = call i64 @rg_slot_at(i64 %slots, i64 0)
  %r145 = call i64 @rg_pk_words(i64 %v145, i64 2)
  call void @rg_drop_slots(i64 %slots, i64 %n)
  ret i64 %r145
ilv:
  %v144 = call i64 @rg_slot_at(i64 %slots, i64 0)
  %l144v = call i64 @rg_slot_at(i64 %slots, i64 1)
  %l144 = call i64 @rg_int_arg(i64 %l144v)
  %r144 = call i64 @rg_interleave(i64 %v144, i64 %l144)
  call void @rg_drop_slots(i64 %slots, i64 %n)
  ret i64 %r144
pknew:
  %r141 = call i64 @rg_pk_new_b(i64 %slots, i64 %n)
  ret i64 %r141
crc:
  %r1 = call i64 @rg_crc_b(i64 %slots, i64 %n)
  ret i64 %r1
new:
  %r2 = call i64 @rg_u8_new_b(i64 %slots, i64 %n)
  ret i64 %r2
get:
  %r3 = call i64 @rg_u8_get_b(i64 %slots, i64 %n)
  ret i64 %r3
set:
  %r4 = call i64 @rg_u8_set_b(i64 %slots, i64 %n)
  ret i64 %r4
dim:
  %r5 = call i64 @rg_u8_dim_b(i64 %slots)
  ret i64 %r5
fromstr:
  %v6 = call i64 @rg_slot_at(i64 %slots, i64 0)
  %dp6 = alloca i64, align 8
  %lp6 = alloca i64, align 8
  %ok6 = call i1 @rg_bytes_of(i64 %v6, ptr %dp6, ptr %lp6)
  %d6 = load i64, ptr %dp6, align 8
  %l6 = load i64, ptr %lp6, align 8
  %r6 = call i64 @rg_u8_from(i64 %d6, i64 %l6)
  call void @rg_drop_slots(i64 %slots, i64 %n)
  ret i64 %r6
tostr:
  %v7 = call i64 @rg_slot_at(i64 %slots, i64 0)
  %dp7 = alloca i64, align 8
  %lp7 = alloca i64, align 8
  %ok7 = call i1 @rg_bytes_of(i64 %v7, ptr %dp7, ptr %lp7)
  %d7 = load i64, ptr %dp7, align 8
  %l7 = load i64, ptr %lp7, align 8
  %r7 = call i64 @rg_str_from(i64 %d7, i64 %l7)
  call void @rg_drop_slots(i64 %slots, i64 %n)
  ret i64 %r7
tolist:
  %v8 = call i64 @rg_slot_at(i64 %slots, i64 0)
  %r8 = call i64 @rg_u8_to_list(i64 %v8)
  call void @rg_drop_slots(i64 %slots, i64 %n)
  ret i64 %r8
towords:
  %v9 = call i64 @rg_slot_at(i64 %slots, i64 0)
  %r9 = call i64 @rg_u8_to_words(i64 %v9)
  call void @rg_drop_slots(i64 %slots, i64 %n)
  ret i64 %r9
readb:
  %r10 = call i64 @rg_read_bytes_b(i64 %slots, i64 %n)
  ret i64 %r10
writeb:
  %r11 = call i64 @rg_write_bytes_b(i64 %slots, i64 %n)
  ret i64 %r11
range:
  %r12 = call i64 @rg_fd_range_b(i64 %id, i64 %slots, i64 %n)
  ret i64 %r12
fromlist:
  %v13 = call i64 @rg_slot_at(i64 %slots, i64 0)
  %r13 = call i64 @rg_u8_from_list(i64 %v13)
  call void @rg_drop_slots(i64 %slots, i64 %n)
  ret i64 %r13
none:
  %rp = call i64 @rg_builtin_posix(i64 %id, i64 %slots, i64 %n)
  ret i64 %rp
}

; The builtins that need a POSIX system (sys call, processes, execve): posix/
; posix.ll has them; a target without one keeps this weak stub.
define weak i64 @rg_builtin_posix(i64 %id, i64 %slots, i64 %n) {
  call void @rg_no_builtin(i64 %id)
  unreachable
}
