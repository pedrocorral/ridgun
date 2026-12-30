; ============================================================
; src/main/runtime/core/tensor.ll
; Tensors and the list helpers of the lowering (FR-COMP-020, FR-COMP-021,
; docs/etc/gentensor.md, ADR-0013).
;
; The helpers of the tensor entries (core/entries.ll): tensors made and read, the order of a List
; by keys, Reals and their bits, `with region`, element-wise operators and contraction. Operands
; are borrowed.
; ============================================================

declare i1 @rg_bytes_eq(i64, i64, i64)
declare i64 @rg_block(i64)
declare i64 @rg_parts_n(i64)
declare i64 @rg_repr_parts_shift()
declare i64 @rg_repr_tensor_tag()
declare i64 @rg_ld(i64)
declare void @rg_st(i64, i64)
declare i1 @rg_is_heap(i64)
declare i64 @rg_tag(i64)
declare i1 @rg_has_tag(i64, i64)
declare i64 @rg_w1(i64)
declare i64 @rg_alloc(i64)
declare void @rg_free(i64)
declare void @rg_fill(i64, i8, i64)
declare i64 @rg_list_alloc(i64, i64)
declare i64 @rg_list_at(i64, i64)
declare i64 @rg_llen(i64)
declare i64 @rg_text_compare(i64, i64)
declare i64 @rg_clone(i64)
declare void @rg_fatal(ptr, i64) noreturn
declare i64 @rg_mul_hi(i64, i64)
declare i64 @rg_shapes_differ()
declare i64 @rg_tn_like(i64, i64, i64)
declare i64 @rg_fuse_get(i64, i64, i64)
declare void @rg_fuse_put(i64, i64, i64, i64)
declare i64 @rg_clmul_soft(i64, i64, i64)

@rg_msg_oob = private constant [25 x i8] c"tensor index out of range"
@rg_msg_elements = private constant [59 x i8] c"a tensor of more elements than a machine has memory to hold"
@rg_msg_sortlen = private constant [41 x i8] c"sort by: the lists have different lengths"

define void @rg_oob() noreturn {
  call void @rg_fatal(ptr @rg_msg_oob, i64 25)
  unreachable
}

; ── Words ────────────────────────────────────────────────────

; The raw word of a number: the integer of an Int, the bits of a Real.
; Any other value is its own word.
define i64 @rg_raw_word(i64 %v) {
entry:
  %low = and i64 %v, 1
  %t = icmp eq i64 %low, 1
  br i1 %t, label %tagged, label %h
tagged:
  %n = ashr i64 %v, 1
  ret i64 %n
h:
  %num = call i1 @rg_has_tag(i64 %v, i64 0)
  br i1 %num, label %boxed, label %other
boxed:
  %p = call i64 @rg_w1(i64 %v)
  ret i64 %p
other:
  ret i64 %v
}

; An index value as an integer; -1 when it is not an Int.
define i64 @rg_index_of(i64 %v) {
entry:
  %low = and i64 %v, 1
  %t = icmp eq i64 %low, 1
  br i1 %t, label %tagged, label %h
tagged:
  %n = ashr i64 %v, 1
  ret i64 %n
h:
  %num = call i1 @rg_has_tag(i64 %v, i64 0)
  br i1 %num, label %w, label %bad
w:
  %word = call i64 @rg_ld(i64 %v)
  %isint = icmp eq i64 %word, -9223372036854775808
  br i1 %isint, label %boxed, label %bad
boxed:
  %p = call i64 @rg_w1(i64 %v)
  ret i64 %p
bad:
  ret i64 -1
}

; ── Tensor objects ───────────────────────────────────────────

; A tensor is a block that holds the address of its data and then the size of each of its axes, a word
; each; the number of its axes is the size of the block, in the bits of its header where every block
; has its number of parts (common/repr). The data is a block of its own: a count, then the elements
; side by side, the last axis fastest, each as wide as its kind: a number, or a value, of which the
; data is a holder. Several tensors may hold one data block: a tensor given where a type writes other
; axes over the same elements is a new one on the same data (`rg_tensor_shaped`), of as many elements.

; A block of data of n bytes (not set), with one holder. Its address is that of the first element.
define i64 @rg_data_new(i64 %n) {
  %all = add i64 %n, 8
  %b = call i64 @rg_alloc(i64 %all)
  call void @rg_st(i64 %b, i64 1)
  %d = add i64 %b, 8
  ret i64 %d
}

; A new tensor of kind k with n axes (their sizes not set) on the data at d, whose holder it takes.
define i64 @rg_t_on(i64 %n, i64 %d, i64 %k) {
  %w = add i64 %n, 2
  %t = call i64 @rg_block(i64 %w)
  %ps = call i64 @rg_repr_parts_shift()
  %parts = shl i64 %n, %ps
  %hi = shl i64 %k, 32
  %tag = call i64 @rg_repr_tensor_tag()
  %h0 = or i64 %hi, %parts
  %h = or i64 %h0, %tag
  call void @rg_st(i64 %t, i64 %h)
  %da = add i64 %t, 8
  call void @rg_st(i64 %da, i64 %d)
  ret i64 %t
}

; A new tensor of the given rank (the sizes of its axes not set) and n words of data (not set; as many as `rg_room_asked` lets), of
; kind N; a maker of another kind sets it (rg_t_set_kind).
define i64 @rg_t_new(i64 %rank, i64 %n) {
  call void @rg_room_asked(i64 %n)
  %bytes = shl i64 %n, 3
  %d = call i64 @rg_data_new(i64 %bytes)
  %t = call i64 @rg_t_on(i64 %rank, i64 %d, i64 1)
  ret i64 %t
}

; ── The kind of the words of a tensor ──
; A tensor keeps what its words are, in the high half of its tag word (the
; tag, 5, is the low half): 1 N (64-bit integers), 2 R (Reals, the IEEE-754
; bits), 3 B, 4 H, 5 W (U8, U16, U32: elements of 1, 2 and 4 bytes, bytes.ll), the digits of the
; fused programs (fuse.ll), 6 V (values of any other type, each a word with a holder of its own). Every maker sets it: from the values it is made
; of (a literal, a List, a fill), from the tensor it is made from (an index,
; a column, an element-wise result, a copy), or from what it computes (a
; fused program gives its kind, an einsum Ints, a packed tensor its size).
; The text of a tensor reads it at any depth (rg_buf_tensor).
define i64 @rg_t_kind(i64 %t) alwaysinline {
  %w = call i64 @rg_ld(i64 %t)
  %k = lshr i64 %w, 32
  ret i64 %k
}

; Whether the elements of tensor t are values, each with a holder of its own.
define i1 @rg_t_counted(i64 %t) alwaysinline {
  %k = call i64 @rg_t_kind(i64 %t)
  %r = icmp eq i64 %k, 6
  ret i1 %r
}

define void @rg_t_set_kind(i64 %t, i64 %k) alwaysinline {
  %w0 = call i64 @rg_ld(i64 %t)
  %lo = and i64 %w0, 4294967295
  %hi = shl i64 %k, 32
  %w = or i64 %hi, %lo
  call void @rg_st(i64 %t, i64 %w)
  ret void
}

; The kind of the words a value gives a tensor made of it: a Real 2, a
; tensor its own, a List that of its first element, anything else 1.
define i64 @rg_value_kind(i64 %v) {
entry:
  br label %walk
walk:
  %x = phi i64 [ %v, %entry ], [ %e, %first ]
  %h = call i1 @rg_is_heap(i64 %x)
  br i1 %h, label %obj, label %int
obj:
  %t = call i64 @rg_tag(i64 %x)
  switch i64 %t, label %int [ i64 0, label %num
                              i64 2, label %list
                              i64 5, label %tensor ]
num:
  %w = call i64 @rg_ld(i64 %x)
  %isr = icmp eq i64 %w, 0
  %k = select i1 %isr, i64 2, i64 1
  ret i64 %k
list:
  %n = call i64 @rg_llen(i64 %x)
  %has = icmp sgt i64 %n, 0
  br i1 %has, label %first, label %int
first:
  %ea = call i64 @rg_list_at(i64 %x, i64 0)
  %e = call i64 @rg_ld(i64 %ea)
  br label %walk
tensor:
  %tk = call i64 @rg_t_kind(i64 %x)
  ret i64 %tk
int:
  ret i64 1
}

define i64 @rg_t_rank(i64 %t) alwaysinline {
  %r = call i64 @rg_parts_n(i64 %t)
  ret i64 %r
}

; The address of the sizes of the axes.
define i64 @rg_t_dims(i64 %t) alwaysinline {
  %d = add i64 %t, 16
  ret i64 %d
}

; The address of the first element.
define i64 @rg_t_data(i64 %t) alwaysinline {
  %d = call i64 @rg_w1(i64 %t)
  ret i64 %d
}

; The number of elements: the product of the sizes.
define i64 @rg_t_len(i64 %t) {
  %d = call i64 @rg_t_dims(i64 %t)
  %r = call i64 @rg_t_rank(i64 %t)
  %n = call i64 @rg_product(i64 %d, i64 %r)
  ret i64 %n
}

; Whether two tensors have the same axes, each of the same size.
define i1 @rg_t_sized_alike(i64 %a, i64 %b) {
entry:
  %ra = call i64 @rg_t_rank(i64 %a)
  %rb = call i64 @rg_t_rank(i64 %b)
  %same = icmp eq i64 %ra, %rb
  br i1 %same, label %sizes, label %no
sizes:
  %sa = call i64 @rg_t_dims(i64 %a)
  %sb = call i64 @rg_t_dims(i64 %b)
  %sn = shl i64 %ra, 3
  %r = call i1 @rg_bytes_eq(i64 %sa, i64 %sb, i64 %sn)
  ret i1 %r
no:
  ret i1 false
}

; The size in bytes, as a power of two, of the elements of tensor t: 3 for the kinds of 64-bit words,
; else 3 less than its kind.
define i64 @rg_t_lg(i64 %t) {
  %k = call i64 @rg_t_kind(i64 %t)
  %pk = icmp uge i64 %k, 3
  %lg0 = sub i64 %k, 3
  %lg = select i1 %pk, i64 %lg0, i64 3
  ret i64 %lg
}

define i64 @rg_word_at(i64 %d, i64 %i) alwaysinline {
  %off = shl i64 %i, 3
  %a = add i64 %d, %off
  %v = call i64 @rg_ld(i64 %a)
  ret i64 %v
}

define void @rg_word_set(i64 %d, i64 %i, i64 %v) alwaysinline {
  %off = shl i64 %i, 3
  %a = add i64 %d, %off
  call void @rg_st(i64 %a, i64 %v)
  ret void
}

declare i64 @llvm.ctlz.i64(i64, i1)
declare i64 @llvm.umin.i64(i64, i64)

; Stops the run when n elements, or a count below 0, are 2^59 or more: their bytes are more than any machine gives.
define void @rg_room_asked(i64 %n) alwaysinline {
entry:
  %held = icmp ult i64 %n, 576460752303423488
  br i1 %held, label %fine, label %over, !prof !0
fine:
  ret void
over:
  call void @rg_fatal(ptr @rg_msg_elements, i64 59)
  unreachable
}

; The number of elements of a tensor of the n sizes at d, none below 0 (`rg_tn_unset` refuses one). One of 2^59 elements or more
; stops the run: its bytes are more than any machine gives, and a product that wrapped would ask for a small block and write
; past it. The check is made at every axis, between the product of the axes before it and its size. Both under 2^29: their product is
; under 2^58, so it is inside a word and under the mark, and is made as it is; 2^29 is the most that says so of both with one comparison.
; Else their bits are counted: with 68 zeros in front or more, both together, the product is under 2^60 and is made; with fewer it is
; 2^59 or more, and is given as 2^59 until every axis is read, for one of 0 further on makes a tensor of no elements.
define i64 @rg_product(i64 %d, i64 %n) {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %next ]
  %p = phi i64 [ 1, %entry ], [ %p1, %next ]
  %more = icmp slt i64 %i, %n
  br i1 %more, label %body, label %done
body:
  %x = call i64 @rg_word_at(i64 %d, i64 %i)
  %both = or i64 %p, %x
  %few = icmp ult i64 %both, 536870912
  br i1 %few, label %plain, label %wide
plain:
  %pp = mul i64 %p, %x
  br label %next
wide:
  %x1 = call i64 @llvm.umin.i64(i64 %x, i64 576460752303423488)
  %low = mul i64 %p, %x1
  %zp = call i64 @llvm.ctlz.i64(i64 %p, i1 false)
  %zx = call i64 @llvm.ctlz.i64(i64 %x1, i1 false)
  %zeros = add i64 %zp, %zx
  %far = icmp ult i64 %zeros, 68
  %pw = select i1 %far, i64 576460752303423488, i64 %low
  br label %next
next:
  %p1 = phi i64 [ %pp, %plain ], [ %pw, %wide ]
  %i1 = add i64 %i, 1
  br label %loop
done:
  call void @rg_room_asked(i64 %p)
  ret i64 %p
}

; A new tensor of kind k on the data at d, whose holder it takes: its axes are the n sizes at dims.
define i64 @rg_t_over(i64 %n, i64 %dims, i64 %d, i64 %k) {
entry:
  %t = call i64 @rg_t_on(i64 %n, i64 %d, i64 %k)
  %td = call i64 @rg_t_dims(i64 %t)
  br label %loop
loop:
  %j = phi i64 [ 0, %entry ], [ %j1, %body ]
  %more = icmp slt i64 %j, %n
  br i1 %more, label %body, label %made
body:
  %x = call i64 @rg_word_at(i64 %dims, i64 %j)
  call void @rg_word_set(i64 %td, i64 %j, i64 %x)
  %j1 = add i64 %j, 1
  br label %loop
made:
  ret i64 %t
}

; A new tensor of words with the given dimensions (n of them at dims), none of its elements set: its maker writes each one.
define i64 @rg_t_unset(i64 %dims, i64 %n) {
  %tot = call i64 @rg_product(i64 %dims, i64 %n)
  %bytes = shl i64 %tot, 3
  %d = call i64 @rg_data_new(i64 %bytes)
  %t = call i64 @rg_t_over(i64 %n, i64 %dims, i64 %d, i64 1)
  ret i64 %t
}

; Every element of tensor t set to 0, whatever its place held.
define void @rg_t_zeroed(i64 %t) {
  %d = call i64 @rg_t_data(i64 %t)
  %n = call i64 @rg_t_len(i64 %t)
  %lg = call i64 @rg_t_lg(i64 %t)
  %bytes = shl i64 %n, %lg
  call void @rg_fill(i64 %d, i8 0, i64 %bytes)
  ret void
}

; ── make_tensor ──────────────────────────────────────────────

; ── Reading and writing elements ─────────────────────────────

; list_get (list, index): a clone of the element; out of range stops.
; ── What the run time keeps of a list, read and not walked (FR-COMP-024 point 4) ──
; A list is a vector and the place of its first element (w1, w2), so its length, element i, its
; last element and the list after n elements take a constant time. Each routine takes its operands
; (the built-ins 171 to 174 give them owned) and gives a new reference. The type checker lets only
; a list reach them.

; ── sort_by ──────────────────────────────────────────────────

; 1 when key a sorts before key b: by value (mode 0, Ints), by bytes
; (mode 1, Strings).
define i1 @rg_key_less(i64 %a, i64 %b, i64 %mode) {
entry:
  %texts = icmp ne i64 %mode, 0
  br i1 %texts, label %t, label %n
n:
  %ra = call i64 @rg_raw_word(i64 %a)
  %rb = call i64 @rg_raw_word(i64 %b)
  %lt = icmp slt i64 %ra, %rb
  ret i1 %lt
t:
  %c = call i64 @rg_text_compare(i64 %a, i64 %b)
  %lt2 = icmp slt i64 %c, 0
  ret i1 %lt2
}

; sort_by (list, keys, mode): a new List of clones of the items, in the
; order of their keys; stable (bottom-up merge sort of the indices). Both
; lists are borrowed.
; @implements FR-COMP-021
define i64 @rg_sort_by(i64 %xs, i64 %keys, i64 %mode) {
entry:
  %xl = call i1 @rg_has_tag(i64 %xs, i64 2)
  %kl = call i1 @rg_has_tag(i64 %keys, i64 2)
  %nx = call i64 @rg_llen(i64 %xs)
  %nk = call i64 @rg_llen(i64 %keys)
  %n = select i1 %xl, i64 %nx, i64 0
  %m = select i1 %kl, i64 %nk, i64 0
  %same = icmp eq i64 %n, %m
  br i1 %same, label %chk, label %bad
bad:
  call void @rg_fatal(ptr @rg_msg_sortlen, i64 41)
  unreachable
chk:
  %has = icmp sgt i64 %n, 0
  br i1 %has, label %alloc, label %empty
empty:
  %e = call i64 @rg_list_alloc(i64 0, i64 0)
  ret i64 %e
alloc:
  %bytes = shl i64 %n, 3
  %a = call i64 @rg_alloc(i64 %bytes)
  %b = call i64 @rg_alloc(i64 %bytes)
  br label %init
init:
  %i0 = phi i64 [ 0, %alloc ], [ %i0n, %init ]
  call void @rg_word_set(i64 %a, i64 %i0, i64 %i0)
  %i0n = add i64 %i0, 1
  %im = icmp slt i64 %i0n, %n
  br i1 %im, label %init, label %passes
passes:
  %w = phi i64 [ 1, %init ], [ %w2, %pend ]
  %src = phi i64 [ %a, %init ], [ %dst, %pend ]
  %dst = phi i64 [ %b, %init ], [ %src, %pend ]
  %wm = icmp slt i64 %w, %n
  br i1 %wm, label %runs, label %fill
runs:
  %lo = phi i64 [ 0, %passes ], [ %lo2, %rdone ]
  %lm = icmp slt i64 %lo, %n
  br i1 %lm, label %run, label %pend
run:
  %mid0 = add i64 %lo, %w
  %midlt = icmp slt i64 %mid0, %n
  %mid = select i1 %midlt, i64 %mid0, i64 %n
  %w2x = shl i64 %w, 1
  %hi0 = add i64 %lo, %w2x
  %hilt = icmp slt i64 %hi0, %n
  %hi = select i1 %hilt, i64 %hi0, i64 %n
  br label %merge
merge:
  %ii = phi i64 [ %lo, %run ], [ %ii1, %put ]
  %jj = phi i64 [ %mid, %run ], [ %jj1, %put ]
  %kk = phi i64 [ %lo, %run ], [ %kk1, %put ]
  %km = icmp slt i64 %kk, %hi
  br i1 %km, label %pick, label %rdone
pick:
  %iok = icmp slt i64 %ii, %mid
  %jok = icmp slt i64 %jj, %hi
  br i1 %jok, label %jcand, label %takei
jcand:
  br i1 %iok, label %cmp, label %takej
cmp:
  %xi = call i64 @rg_word_at(i64 %src, i64 %ii)
  %xj = call i64 @rg_word_at(i64 %src, i64 %jj)
  %kia = call i64 @rg_list_at(i64 %keys, i64 %xi)
  %ki = call i64 @rg_ld(i64 %kia)
  %kja = call i64 @rg_list_at(i64 %keys, i64 %xj)
  %kj = call i64 @rg_ld(i64 %kja)
  %jless = call i1 @rg_key_less(i64 %kj, i64 %ki, i64 %mode)
  br i1 %jless, label %takej, label %takei
takei:
  %vi = call i64 @rg_word_at(i64 %src, i64 %ii)
  br label %put
takej:
  %vj = call i64 @rg_word_at(i64 %src, i64 %jj)
  br label %put
put:
  %pv = phi i64 [ %vi, %takei ], [ %vj, %takej ]
  %di = phi i64 [ 1, %takei ], [ 0, %takej ]
  call void @rg_word_set(i64 %dst, i64 %kk, i64 %pv)
  %ii1 = add i64 %ii, %di
  %dj = sub i64 1, %di
  %jj1 = add i64 %jj, %dj
  %kk1 = add i64 %kk, 1
  br label %merge
rdone:
  %lo2 = add i64 %lo, %w2x
  br label %runs
pend:
  %w2 = shl i64 %w, 1
  br label %passes
fill:
  %out = call i64 @rg_list_alloc(i64 %n, i64 %n)
  br label %floop
floop:
  %fi = phi i64 [ 0, %fill ], [ %fin, %fbody ]
  %fm = icmp slt i64 %fi, %n
  br i1 %fm, label %fbody, label %fdone
fbody:
  %x = call i64 @rg_word_at(i64 %src, i64 %fi)
  %xa = call i64 @rg_list_at(i64 %xs, i64 %x)
  %xv = call i64 @rg_ld(i64 %xa)
  %c = call i64 @rg_clone(i64 %xv)
  %oa = call i64 @rg_list_at(i64 %out, i64 %fi)
  call void @rg_st(i64 %oa, i64 %c)
  %fin = add i64 %fi, 1
  br label %floop
fdone:
  call void @rg_free(i64 %a)
  call void @rg_free(i64 %b)
  ret i64 %out
}

; ── Lists and tensors ────────────────────────────────────────

; The tensor of one axis of the numbers of a List, of the kind of its first; a List with no item gives
; the tensor of none.
define i64 @rg_list_tensor(i64 %xs) {
entry:
  %dims = alloca i64, align 8
  %n = call i64 @rg_llen(i64 %xs)
  store i64 %n, ptr %dims, align 8
  %dp = ptrtoint ptr %dims to i64
  %t = call i64 @rg_t_unset(i64 %dp, i64 1)
  %d = call i64 @rg_t_data(i64 %t)
  %lk = call i64 @rg_value_kind(i64 %xs)
  call void @rg_t_set_kind(i64 %t, i64 %lk)
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %body ]
  %more = icmp slt i64 %i, %n
  br i1 %more, label %body, label %done
body:
  %ea = call i64 @rg_list_at(i64 %xs, i64 %i)
  %e = call i64 @rg_ld(i64 %ea)
  %w = call i64 @rg_raw_word(i64 %e)
  call void @rg_word_set(i64 %d, i64 %i, i64 %w)
  %i1 = add i64 %i, 1
  br label %loop
done:
  ret i64 %t
}

; ── Regions ──────────────────────────────────────────────────

; `with region q do` body (FR-COMP-002): enter notes the count of this thread;
; exit gives True when the body asked for no more than q bytes (q = 0: no
; limit) and False when it did, and the program makes its value of its own type
; (`Ok value` or `QuotaExceeded`). The count of a thread is the bytes asked by
; what it runs of its own: what others did of the ranges it offered is in it,
; and what it did of the ranges of others is not (ranges.ll), so a body counts
; the same on one processor and on many. The runtime has one
; heap, so nothing is released at exit. The count at each enter is kept in the
; record of the thread (threads.ll), from byte 1024 to the end of its page: 384
; regions inside one another on one thread; one more stops the program.
declare i64 @rg_slot()
declare i64 @rg_repr_true()
declare i64 @rg_repr_false()
declare ptr @rg_record_of(i64)
declare ptr @rg_rec_region_depth(i64)
declare i64 @rg_heap_asked(i64)
declare ptr @rg_rec_for_others(i64)
@rg_msg_regions = private constant [52 x i8] c"more than 384 regions inside one another on a thread"

; The place of the count kept by the region at depth d of slot s.
define internal ptr @rg_region_base(i64 %s, i64 %d) alwaysinline {
  %r = call ptr @rg_record_of(i64 %s)
  %d8 = shl i64 %d, 3
  %o = add i64 %d8, 1024
  %p = getelementptr inbounds i8, ptr %r, i64 %o
  ret ptr %p
}

; The count of the calling thread, and n bytes more in it.
define i64 @rg_region_count() {
  %s = call i64 @rg_slot()
  %a = call i64 @rg_heap_asked(i64 %s)
  %op = call ptr @rg_rec_for_others(i64 %s)
  %o = load i64, ptr %op, align 8
  %n = add i64 %a, %o
  ret i64 %n
}
define void @rg_region_count_add(i64 %n) {
  %s = call i64 @rg_slot()
  %op = call ptr @rg_rec_for_others(i64 %s)
  %o = load i64, ptr %op, align 8
  %o1 = add i64 %o, %n
  store i64 %o1, ptr %op, align 8
  ret void
}

define i64 @rg_region_open() {
entry:
  %s = call i64 @rg_slot()
  %dp = call ptr @rg_rec_region_depth(i64 %s)
  %d = load i64, ptr %dp, align 8
  %room = icmp slt i64 %d, 384
  br i1 %room, label %push, label %deep
deep:
  call void @rg_fatal(ptr @rg_msg_regions, i64 52)
  unreachable
push:
  %av = call i64 @rg_region_count()
  %bp = call ptr @rg_region_base(i64 %s, i64 %d)
  store i64 %av, ptr %bp, align 8
  %d1 = add i64 %d, 1
  store i64 %d1, ptr %dp, align 8
  ret i64 0
}

define i64 @rg_region_close(i64 %quota) {
entry:
  %s = call i64 @rg_slot()
  %dp = call ptr @rg_rec_region_depth(i64 %s)
  %d0 = load i64, ptr %dp, align 8
  %d = sub i64 %d0, 1
  store i64 %d, ptr %dp, align 8
  %av = call i64 @rg_region_count()
  %bp = call ptr @rg_region_base(i64 %s, i64 %d)
  %base = load i64, ptr %bp, align 8
  %used = sub i64 %av, %base
  %limited = icmp sgt i64 %quota, 0
  %over = icmp sgt i64 %used, %quota
  %fail = and i1 %limited, %over
  br i1 %fail, label %exceeded, label %ok
exceeded:
  %no = call i64 @rg_repr_false()
  ret i64 %no
ok:
  %yes = call i64 @rg_repr_true()
  ret i64 %yes
}

; ── Builtins ─────────────────────────────────────────────────

declare i64 @llvm.fshr.i64(i64, i64, i64)
declare i64 @llvm.fshl.i64(i64, i64, i64)

define i64 @rg_word_op(i64 %op, i64 %a, i64 %b) {
entry:
  switch i64 %op, label %xor [ i64 0, label %add
                               i64 1, label %sub
                               i64 2, label %mul
                               i64 11, label %and
                               i64 12, label %or
                               i64 3, label %div
                               i64 4, label %rem
                               i64 17, label %shl
                               i64 18, label %shr
                               i64 19, label %rotr
                               i64 20, label %rotl
                               i64 21, label %mulhi
                               i64 22, label %clmul
                               i64 23, label %clmulhi ]
div:
  ; a divisor of 0 gives 0 (as `rg_hadamard_op`); -1 is done as a negation, which cannot trap
  %dz = icmp eq i64 %b, 0
  %dm = icmp eq i64 %b, -1
  %dsafe0 = select i1 %dz, i64 1, i64 %b
  %dsafe = select i1 %dm, i64 1, i64 %dsafe0
  %dq = sdiv i64 %a, %dsafe
  %dneg = sub i64 0, %a
  %dq1 = select i1 %dm, i64 %dneg, i64 %dq
  %dr = select i1 %dz, i64 0, i64 %dq1
  ret i64 %dr
rem:
  %rz = icmp eq i64 %b, 0
  %rm1 = icmp eq i64 %b, -1
  %rsafe0 = select i1 %rz, i64 1, i64 %b
  %rsafe = select i1 %rm1, i64 1, i64 %rsafe0
  %rq = srem i64 %a, %rsafe
  %rbad = or i1 %rz, %rm1
  %rres = select i1 %rbad, i64 0, i64 %rq
  ret i64 %rres
mulhi:
  %hr = call i64 @rg_mul_hi(i64 %a, i64 %b)
  ret i64 %hr
clmul:
  %cl = call i64 @rg_clmul_soft(i64 %a, i64 %b, i64 0)
  ret i64 %cl
clmulhi:
  %ch = call i64 @rg_clmul_soft(i64 %a, i64 %b, i64 1)
  ret i64 %ch
rotr:
  %tr = call i64 @llvm.fshr.i64(i64 %a, i64 %a, i64 %b)
  ret i64 %tr
rotl:
  %tl = call i64 @llvm.fshl.i64(i64 %a, i64 %a, i64 %b)
  ret i64 %tl
shl:
  %c1 = and i64 %b, 63
  %rl = shl i64 %a, %c1
  ret i64 %rl
shr:
  %c2 = and i64 %b, 63
  %rr = lshr i64 %a, %c2
  ret i64 %rr
add:
  %r0 = add i64 %a, %b
  ret i64 %r0
sub:
  %r1 = sub i64 %a, %b
  ret i64 %r1
mul:
  %r2 = mul i64 %a, %b
  ret i64 %r2
and:
  %r3 = and i64 %a, %b
  ret i64 %r3
or:
  %r4 = or i64 %a, %b
  ret i64 %r4
xor:
  %r5 = xor i64 %a, %b
  ret i64 %r5
}

; ── Sequence masks ───────────────────────────────────────────

; ── Einstein summation and Hadamard operations ───────────────

; Record the dimensions of tensor t under the letters sub[0 .. n-1] (words, each the number of a
; letter): dim[letter] is the size of the axis that letter reads, -1 while none was read. The run stops
; when t has not one axis for each letter, or a letter reads axes of two sizes.
define internal void @rg_letter_dims(i64 %t, i64 %sub, i64 %n, i64 %dim) {
entry:
  %rank = call i64 @rg_t_rank(i64 %t)
  %dims = call i64 @rg_t_dims(i64 %t)
  %axes = icmp eq i64 %rank, %n
  br i1 %axes, label %loop, label %differ
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %set ]
  %more = icmp slt i64 %i, %n
  br i1 %more, label %body, label %done
body:
  %c = call i64 @rg_word_at(i64 %sub, i64 %i)
  %d = call i64 @rg_word_at(i64 %dims, i64 %i)
  %was = call i64 @rg_word_at(i64 %dim, i64 %c)
  %new = icmp slt i64 %was, 0
  %same = icmp eq i64 %was, %d
  %ok = or i1 %new, %same
  br i1 %ok, label %set, label %differ
set:
  call void @rg_word_set(i64 %dim, i64 %c, i64 %d)
  %i1 = add i64 %i, 1
  br label %loop
done:
  ret void
differ:
  %x = call i64 @rg_shapes_differ()
  unreachable
}

; Step the letters ord[0 .. n-1] (the last fastest) through their
; dimensions; 0 when every combination was seen.
define i1 @rg_odometer(i64 %ord, i64 %n, i64 %dim, i64 %val) {
entry:
  %last = sub i64 %n, 1
  br label %loop
loop:
  %i = phi i64 [ %last, %entry ], [ %i1, %wrap ]
  %ok = icmp sge i64 %i, 0
  br i1 %ok, label %body, label %end
body:
  %c = call i64 @rg_word_at(i64 %ord, i64 %i)
  %x = call i64 @rg_word_at(i64 %val, i64 %c)
  %x1 = add i64 %x, 1
  %d = call i64 @rg_word_at(i64 %dim, i64 %c)
  %lt = icmp slt i64 %x1, %d
  br i1 %lt, label %set, label %wrap
set:
  call void @rg_word_set(i64 %val, i64 %c, i64 %x1)
  ret i1 true
wrap:
  call void @rg_word_set(i64 %val, i64 %c, i64 0)
  %i1 = sub i64 %i, 1
  br label %loop
end:
  ret i1 false
}

; contract (slots, code): the product of the n tensors in slots (borrowed) at their letters, Ints, or
; Reals when the first is a tensor of Reals (FR-COMP-010 point 2, FR-COMP-020). The build gives
; the letters as numbers (code, a block of words): the number of letters, the number of operands,
; then for each operand the number of its axes and the letter of each, then the number of axes of
; the result and the letter of each. A letter is a number below the first word; a letter of an
; operand that the result lacks is summed. With no letter in the result it has shape [1].
define i64 @rg_contract(i64 %slots, i64 %code) {
entry:
  %nl = call i64 @rg_word_at(i64 %code, i64 0)
  ; a word for each letter, and one more: the result of no letter has one axis
  %room = add i64 %nl, 1
  %dimt = alloca i64, i64 %room, align 8
  %valt = alloca i64, i64 %room, align 8
  %ords = alloca i64, i64 %room, align 8
  %odims = alloca i64, i64 %room, align 8
  %roomb = shl i64 %room, 3
  %dim = ptrtoint ptr %dimt to i64
  %val = ptrtoint ptr %valt to i64
  %ord = ptrtoint ptr %ords to i64
  %od = ptrtoint ptr %odims to i64
  call void @rg_fill(i64 %dim, i8 -1, i64 %roomb)
  call void @rg_fill(i64 %val, i8 0, i64 %roomb)
  %n = call i64 @rg_word_at(i64 %code, i64 1)
  %stn = add i64 %n, 1
  %starts = alloca i64, i64 %stn, align 8
  %st = ptrtoint ptr %starts to i64
  br label %ordl
ordl:
  %w = phi i64 [ 0, %entry ], [ %w1, %ordb ]
  %wm = icmp slt i64 %w, %nl
  br i1 %wm, label %ordb, label %scan
ordb:
  call void @rg_word_set(i64 %ord, i64 %w, i64 %w)
  %w1 = add i64 %w, 1
  br label %ordl
scan:
  ; starts[o] is the place in code of the count of the axes of operand o
  %o = phi i64 [ 0, %ordl ], [ %o1, %sbody ]
  %pos = phi i64 [ 2, %ordl ], [ %pos1, %sbody ]
  %sm = icmp slt i64 %o, %n
  br i1 %sm, label %sbody, label %result
sbody:
  call void @rg_word_set(i64 %st, i64 %o, i64 %pos)
  %cnt = call i64 @rg_word_at(i64 %code, i64 %pos)
  %pos1a = add i64 %pos, %cnt
  %pos1 = add i64 %pos1a, 1
  %o1 = add i64 %o, 1
  br label %scan
result:
  %nout = call i64 @rg_word_at(i64 %code, i64 %pos)
  %outp = add i64 %pos, 1
  %outo = shl i64 %outp, 3
  %out = add i64 %code, %outo
  br label %dloop
dloop:
  %k = phi i64 [ 0, %result ], [ %k1, %dnext ]
  %km = icmp slt i64 %k, %n
  br i1 %km, label %dbody, label %odl
dbody:
  %ko = shl i64 %k, 3
  %ta = add i64 %slots, %ko
  %t = call i64 @rg_ld(i64 %ta)
  %sp = call i64 @rg_word_at(i64 %st, i64 %k)
  %sc = call i64 @rg_word_at(i64 %code, i64 %sp)
  %sp1 = add i64 %sp, 1
  %spo = shl i64 %sp1, 3
  %sa = add i64 %code, %spo
  call void @rg_letter_dims(i64 %t, i64 %sa, i64 %sc, i64 %dim)
  br label %dnext
dnext:
  %k1 = add i64 %k, 1
  br label %dloop
odl:
  %g = phi i64 [ 0, %dloop ], [ %g1, %odb ]
  %gm = icmp slt i64 %g, %nout
  br i1 %gm, label %odb, label %build
odb:
  %gc = call i64 @rg_word_at(i64 %out, i64 %g)
  %gd = call i64 @rg_word_at(i64 %dim, i64 %gc)
  call void @rg_word_set(i64 %od, i64 %g, i64 %gd)
  %g1 = add i64 %g, 1
  br label %odl
build:
  %none = icmp eq i64 %nout, 0
  br i1 %none, label %scalar, label %shaped
scalar:
  call void @rg_word_set(i64 %od, i64 0, i64 1)
  br label %shaped
shaped:
  %rank = phi i64 [ %nout, %build ], [ 1, %scalar ]
  ; the operands are of one element, by their type, and the product is of it too
  %t0 = call i64 @rg_ld(i64 %slots)
  %k0 = call i64 @rg_t_kind(i64 %t0)
  %lg = call i64 @rg_t_lg(i64 %t0)
  %reals = icmp eq i64 %k0, 2
  %res = call i64 @rg_tn_like(i64 %t0, i64 %rank, i64 %od)
  call void @rg_t_zeroed(i64 %res)
  %rd = call i64 @rg_t_data(i64 %res)
  ; every letter needs a dimension above 0 for any term to exist
  br label %zchk
zchk:
  %z = phi i64 [ 0, %shaped ], [ %z1, %zok ]
  %zm = icmp slt i64 %z, %nl
  br i1 %zm, label %zbody, label %term
zbody:
  %zd = call i64 @rg_word_at(i64 %dim, i64 %z)
  %zpos = icmp sgt i64 %zd, 0
  %z1 = add i64 %z, 1
  br i1 %zpos, label %zok, label %done
zok:
  br label %zchk
term:
  br label %ploop
ploop:
  %pk = phi i64 [ 0, %term ], [ %pk1, %pbody ]
  %prod = phi i64 [ 1, %term ], [ %prod1, %pbody ]
  %fprod = phi double [ 1.0, %term ], [ %fprod1, %pbody ]
  %pm = icmp slt i64 %pk, %n
  br i1 %pm, label %pbody, label %padd
pbody:
  %pko = shl i64 %pk, 3
  %pta = add i64 %slots, %pko
  %pt = call i64 @rg_ld(i64 %pta)
  %pp = call i64 @rg_word_at(i64 %st, i64 %pk)
  %pc = call i64 @rg_word_at(i64 %code, i64 %pp)
  %pp1 = add i64 %pp, 1
  %ppo = shl i64 %pp1, 3
  %psa = add i64 %code, %ppo
  %poff = call i64 @rg_out_offset(i64 %psa, i64 %pc, i64 %dim, i64 %val)
  %pd = call i64 @rg_t_data(i64 %pt)
  %pw = call i64 @rg_fuse_get(i64 %pd, i64 %poff, i64 %lg)
  %prod1 = mul i64 %prod, %pw
  %pf = bitcast i64 %pw to double
  %fprod1 = fmul double %fprod, %pf
  %pk1 = add i64 %pk, 1
  br label %ploop
padd:
  %ooff = call i64 @rg_out_offset(i64 %out, i64 %nout, i64 %dim, i64 %val)
  %cur = call i64 @rg_fuse_get(i64 %rd, i64 %ooff, i64 %lg)
  %isum = add i64 %cur, %prod
  %curf = bitcast i64 %cur to double
  %fsum = fadd double %curf, %fprod
  %fsumw = bitcast double %fsum to i64
  %sum = select i1 %reals, i64 %fsumw, i64 %isum
  call void @rg_fuse_put(i64 %rd, i64 %ooff, i64 %lg, i64 %sum)
  %again = call i1 @rg_odometer(i64 %ord, i64 %nl, i64 %dim, i64 %val)
  br i1 %again, label %term, label %done
done:
  ret i64 %res
}

; The flat offset of the letters out[0 .. n-1] (words, each the number of a letter), each letter's
; value in val[letter] and its dimension in dim[letter].
define i64 @rg_out_offset(i64 %out, i64 %n, i64 %dim, i64 %val) {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %body ]
  %off = phi i64 [ 0, %entry ], [ %off1, %body ]
  %more = icmp slt i64 %i, %n
  br i1 %more, label %body, label %done
body:
  %c = call i64 @rg_word_at(i64 %out, i64 %i)
  %d = call i64 @rg_word_at(i64 %dim, i64 %c)
  %x = call i64 @rg_word_at(i64 %val, i64 %c)
  %m = mul i64 %off, %d
  %off1 = add i64 %m, %x
  %i1 = add i64 %i, 1
  br label %loop
done:
  ret i64 %off
}

!0 = !{!"branch_weights", i32 1000000, i32 1}
