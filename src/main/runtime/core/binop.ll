; ============================================================
; src/main/runtime/core/binop.ll
; Numbers as values (an Int past 63 bits lies in a block), products of 128 bits, and the join and the order of texts and of
; lists. The operators on numbers are written in the program itself (06).
; ============================================================

declare i64 @rg_ld(i64)
declare void @rg_st(i64, i64)
declare i1 @rg_is_heap(i64)
declare i64 @rg_tag(i64)
declare i64 @rg_w1(i64)
declare i64 @rg_w2(i64)
declare i64 @rg_rc(i64)
declare i64 @rg_obj(i64, i64, i64)
declare i64 @rg_vcap(i64)
declare i64 @rg_vdata(i64)
declare void @rg_vretain(i64)
declare i64 @rg_vlen(i64)
declare i64 @rg_vrc(i64)
declare void @rg_vset_len(i64, i64)
declare i64 @rg_str_data(i64)
declare i64 @rg_slen(i64)
declare i64 @rg_str_alloc(i64, i64)
declare i64 @rg_str_cap(i64)
declare i64 @rg_grown_size(i64, i64)
declare void @rg_content_moved(i64)
declare void @rg_str_set_len(i64, i64)
declare i64 @rg_list_at(i64, i64)
declare i64 @rg_llen(i64)
declare i64 @rg_list_alloc(i64, i64)
declare i64 @rg_bytes_order(i64, i64, i64)
declare void @rg_copy(i64, i64, i64)
declare void @rg_fill(i64, i8, i64)
declare i64 @rg_clone(i64)
declare i64 @rg_drop(i64)

; ── Ints ─────────────────────────────────────────────────────

; An Int value from a 64-bit integer: tagged when it fits in 63 bits.
define i64 @rg_box_int(i64 %x) {
entry:
  %s = shl i64 %x, 1
  %back = ashr i64 %s, 1
  %fits = icmp eq i64 %back, %x
  br i1 %fits, label %tag, label %box
tag:
  %t = or i64 %s, 1
  ret i64 %t
box:
  %o = call i64 @rg_obj(i64 -9223372036854775808, i64 %x, i64 0)
  ret i64 %o
}

; 1 when v is a tagged or boxed Int.
define i1 @rg_is_int(i64 %v) {
entry:
  %low = and i64 %v, 1
  %t = icmp eq i64 %low, 1
  br i1 %t, label %yes, label %h
h:
  %hp = call i1 @rg_is_heap(i64 %v)
  br i1 %hp, label %w, label %no
w:
  %word = call i64 @rg_ld(i64 %v)
  %b = icmp eq i64 %word, -9223372036854775808
  ret i1 %b
yes:
  ret i1 true
no:
  ret i1 false
}

; The 64-bit integer of an Int value.
define i64 @rg_int_of(i64 %v) {
entry:
  %low = and i64 %v, 1
  %t = icmp eq i64 %low, 1
  br i1 %t, label %tagged, label %boxed
tagged:
  %n = ashr i64 %v, 1
  ret i64 %n
boxed:
  %p = call i64 @rg_w1(i64 %v)
  ret i64 %p
}

; The number of an Int value for a place where the system reads 32 bits with a sign: that number, or the end of those 32 bits it lies past,
; which is no file, no program, no signal and no option. Given whole, the system would read its low half, and that may name one.
define i64 @rg_int32_of(i64 %v) {
  %n = call i64 @rg_int_of(i64 %v)
  %m = call i64 @llvm.smax.i64(i64 %n, i64 -2147483648)
  %r = call i64 @llvm.smin.i64(i64 %m, i64 2147483647)
  ret i64 %r
}

; The product of two words without carries (polynomials over GF(2)): its low
; 64 bits (hi = 0) or its high 64 bits. One bit of b at a time: the meaning
; of `clmul` and `clmulhi` on every target.
define i64 @rg_clmul_soft(i64 %a, i64 %b, i64 %hi) {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %next ]
  %lo = phi i64 [ 0, %entry ], [ %lo2, %next ]
  %h = phi i64 [ 0, %entry ], [ %h2, %next ]
  %more = icmp ult i64 %i, 64
  br i1 %more, label %body, label %done
body:
  %bit0 = lshr i64 %b, %i
  %bit = and i64 %bit0, 1
  %on = icmp ne i64 %bit, 0
  %sl = shl i64 %a, %i
  %inv = sub i64 64, %i
  %z = icmp eq i64 %i, 0
  %invs = select i1 %z, i64 1, i64 %inv
  %sr0 = lshr i64 %a, %invs
  %sr = select i1 %z, i64 0, i64 %sr0
  %lo1 = xor i64 %lo, %sl
  %h1 = xor i64 %h, %sr
  br label %next
next:
  %lo2 = select i1 %on, i64 %lo1, i64 %lo
  %h2 = select i1 %on, i64 %h1, i64 %h
  %i1 = add i64 %i, 1
  br label %loop
done:
  %wanthi = icmp ne i64 %hi, 0
  %r = select i1 %wanthi, i64 %h, i64 %lo
  ret i64 %r
}

; The high 64 bits of the product of two words taken as unsigned, from their
; 32-bit halves (no 128-bit product: wasm32 has none without a library).
define i64 @rg_mul_hi(i64 %a, i64 %b) {
  %al = and i64 %a, 4294967295
  %ah = lshr i64 %a, 32
  %bl = and i64 %b, 4294967295
  %bh = lshr i64 %b, 32
  %ll = mul i64 %al, %bl
  %lh = mul i64 %al, %bh
  %hl = mul i64 %ah, %bl
  %hh = mul i64 %ah, %bh
  %llh = lshr i64 %ll, 32
  %lhl = and i64 %lh, 4294967295
  %hll = and i64 %hl, 4294967295
  %m1 = add i64 %llh, %lhl
  %mid = add i64 %m1, %hll
  %lhh = lshr i64 %lh, 32
  %hlh = lshr i64 %hl, 32
  %midh = lshr i64 %mid, 32
  %r1 = add i64 %hh, %lhh
  %r2 = add i64 %r1, %hlh
  %r = add i64 %r2, %midh
  ret i64 %r
}

; ── Equality and order ───────────────────────────────────────

; Whether two texts are the same bytes. A text begins at a multiple of 8, and its bytes follow its length, so it is read in whole
; words from its length on: word 0 is the length, and the last is the one that holds the last byte, which for a text of no byte
; is the length itself. What that word holds after the last byte belongs to nobody and is shifted out: the first byte lies lowest, so
; the bytes to drop are the highest, 64 - 8n of them in bits, and the shift is taken modulo 64: none when the bytes fill it.
; One rule for every length. A whole word that begins at a multiple of 8 and holds a byte of the text lies inside the memory the text lies in.
define i1 @rg_text_equal(i64 %a, i64 %b) {
entry:
  %shared = icmp eq i64 %a, %b
  br i1 %shared, label %yes, label %lengths
lengths:
  %n = call i64 @rg_slen(i64 %a)
  %nb = call i64 @rg_slen(i64 %b)
  %alike = icmp eq i64 %n, %nb
  br i1 %alike, label %words, label %no
words:
  %up = add i64 %n, 7
  %last = and i64 %up, -8
  br label %next
next:
  %i = phi i64 [ 8, %words ], [ %i1, %whole ]
  %inside = icmp ult i64 %i, %last
  br i1 %inside, label %whole, label %tail
whole:
  %x = call i64 @rg_text_word(i64 %a, i64 %i)
  %y = call i64 @rg_text_word(i64 %b, i64 %i)
  %i1 = add i64 %i, 8
  %same = icmp eq i64 %x, %y
  br i1 %same, label %next, label %no
tail:
  %xl = call i64 @rg_text_word(i64 %a, i64 %last)
  %yl = call i64 @rg_text_word(i64 %b, i64 %last)
  %differ = xor i64 %xl, %yl
  %bits = mul i64 %n, -8
  %after = and i64 %bits, 63
  %kept = shl i64 %differ, %after
  %r = icmp eq i64 %kept, 0
  ret i1 %r
yes:
  ret i1 true
no:
  ret i1 false
}

; The word i bytes after the length of text o.
define internal i64 @rg_text_word(i64 %o, i64 %i) alwaysinline {
  %l = add i64 %o, 8
  %a = add i64 %l, %i
  %w = call i64 @rg_ld(i64 %a)
  ret i64 %w
}

; The order of texts a and b by their bytes, then by length: negative, 0 or positive.
define i64 @rg_text_compare(i64 %a, i64 %b) {
entry:
  %la = call i64 @rg_slen(i64 %a)
  %lb = call i64 @rg_slen(i64 %b)
  %da = call i64 @rg_str_data(i64 %a)
  %db = call i64 @rg_str_data(i64 %b)
  %short = icmp slt i64 %la, %lb
  %m = select i1 %short, i64 %la, i64 %lb
  %o = call i64 @rg_bytes_order(i64 %da, i64 %db, i64 %m)
  %ld = sub i64 %la, %lb
  %same = icmp eq i64 %o, 0
  %r = select i1 %same, i64 %ld, i64 %o
  ret i64 %r
}

; 1 when v is a Real.
define i1 @rg_is_realv(i64 %v) {
entry:
  %h = call i1 @rg_is_heap(i64 %v)
  br i1 %h, label %w, label %no
w:
  %word = call i64 @rg_ld(i64 %v)
  %z = icmp eq i64 %word, 0
  ret i1 %z
no:
  ret i1 false
}

; The Real of a number value (an Int is converted).
define double @rg_num_of(i64 %v) {
entry:
  %r = call i1 @rg_is_realv(i64 %v)
  br i1 %r, label %real, label %int
real:
  %b = call i64 @rg_w1(i64 %v)
  %x = bitcast i64 %b to double
  ret double %x
int:
  %n = call i64 @rg_int_of(i64 %v)
  %y = sitofp i64 %n to double
  ret double %y
}

; ── Concatenation ────────────────────────────────────────────

; 1 when the object and its vector are held only here and the vector owns
; room for `more` items after its end.
define i1 @rg_can_grow(i64 %o, i64 %more) {
entry:
  %rc = call i64 @rg_rc(i64 %o)
  %one = icmp sle i64 %rc, 1
  br i1 %one, label %vec, label %no
vec:
  %h = call i64 @rg_w1(i64 %o)
  %vrc = call i64 @rg_vrc(i64 %h)
  %vone = icmp sle i64 %vrc, 1
  %cap = call i64 @rg_vcap(i64 %h)
  %len = call i64 @rg_vlen(i64 %h)
  %need = add i64 %len, %more
  %room = icmp sle i64 %need, %cap
  %ok = and i1 %vone, %room
  ret i1 %ok
no:
  ret i1 false
}

; 1 when the String is held only here and its block has room for `more` bytes after its end.
define i1 @rg_str_can_grow(i64 %o, i64 %more) {
entry:
  %rc = call i64 @rg_rc(i64 %o)
  %one = icmp sle i64 %rc, 1
  br i1 %one, label %room, label %no
room:
  %cap = call i64 @rg_str_cap(i64 %o)
  %len = call i64 @rg_slen(i64 %o)
  %need = add i64 %len, %more
  %ok = icmp sle i64 %need, %cap
  ret i1 %ok
no:
  ret i1 false
}

; String a + b (both taken). An empty side gives the other side, nothing copied (the identity of
; `+` on texts, as of `::` on lists); else a grows in place when held alone with room, or a new text.
define i64 @rg_text_concat(i64 %a, i64 %b) {
entry:
  %la = call i64 @rg_slen(i64 %a)
  %lb = call i64 @rg_slen(i64 %b)
  %anone = icmp eq i64 %la, 0
  br i1 %anone, label %giveb, label %hasa
giveb:
  %ga = call i64 @rg_drop(i64 %a)
  ret i64 %b
hasa:
  %bnone = icmp eq i64 %lb, 0
  br i1 %bnone, label %givea, label %both
givea:
  %gb = call i64 @rg_drop(i64 %b)
  ret i64 %a
both:
  %db = call i64 @rg_str_data(i64 %b)
  %grow = call i1 @rg_str_can_grow(i64 %a, i64 %lb)
  br i1 %grow, label %inplace, label %fresh
inplace:
  %da = call i64 @rg_str_data(i64 %a)
  %end = add i64 %da, %la
  call void @rg_copy(i64 %end, i64 %db, i64 %lb)
  %n = add i64 %la, %lb
  call void @rg_str_set_len(i64 %a, i64 %n)
  %x = call i64 @rg_drop(i64 %b)
  ret i64 %a
fresh:
  %tot = add i64 %la, %lb
  %sz = call i64 @rg_grown_size(i64 %tot, i64 24)
  call void @rg_content_moved(i64 %tot)
  %cap = sub i64 %sz, 24
  %o = call i64 @rg_str_alloc(i64 %tot, i64 %cap)
  %d = call i64 @rg_str_data(i64 %o)
  %da2 = call i64 @rg_str_data(i64 %a)
  call void @rg_copy(i64 %d, i64 %da2, i64 %la)
  %d2 = add i64 %d, %la
  call void @rg_copy(i64 %d2, i64 %db, i64 %lb)
  %y = call i64 @rg_drop(i64 %a)
  %z = call i64 @rg_drop(i64 %b)
  ret i64 %o
}

; Put the items of List src into dst at address `at` (taken from src when it
; is held only here, else cloned). src is dropped.
define void @rg_list_give(i64 %src, i64 %at) {
entry:
  %n = call i64 @rg_llen(i64 %src)
  %rc = call i64 @rg_rc(i64 %src)
  %h = call i64 @rg_w1(i64 %src)
  %vrc = call i64 @rg_vrc(i64 %h)
  %r1 = icmp sle i64 %rc, 1
  %v1 = icmp sle i64 %vrc, 1
  %own = and i1 %r1, %v1
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %put ]
  %more = icmp slt i64 %i, %n
  br i1 %more, label %body, label %done
body:
  %ea = call i64 @rg_list_at(i64 %src, i64 %i)
  %e = call i64 @rg_ld(i64 %ea)
  br i1 %own, label %put, label %clone
clone:
  %c = call i64 @rg_clone(i64 %e)
  br label %put
put:
  %v = phi i64 [ %e, %body ], [ %c, %clone ]
  %off = shl i64 %i, 3
  %da = add i64 %at, %off
  call void @rg_st(i64 %da, i64 %v)
  %i1 = add i64 %i, 1
  br label %loop
done:
  br i1 %own, label %cut, label %drop
cut:
  %s = call i64 @rg_w2(i64 %src)
  call void @rg_vset_len(i64 %h, i64 %s)
  br label %drop
drop:
  %x = call i64 @rg_drop(i64 %src)
  ret void
}

; 1 when List b and its vector are held only here and b has room for
; `more` items before its start index. The slots before the start hold
; items left by list_tail, unreachable once b is the sole holder.
define i1 @rg_can_prepend(i64 %o, i64 %more) {
entry:
  %rc = call i64 @rg_rc(i64 %o)
  %one = icmp sle i64 %rc, 1
  br i1 %one, label %vec, label %no
vec:
  %h = call i64 @rg_w1(i64 %o)
  %vrc = call i64 @rg_vrc(i64 %h)
  %vone = icmp sle i64 %vrc, 1
  %s = call i64 @rg_w2(i64 %o)
  %room = icmp sge i64 %s, %more
  %ok = and i1 %vone, %room
  ret i1 %ok
no:
  ret i1 false
}

; Drop the n values at address p and set them to 0.
define void @rg_drop_words(i64 %p, i64 %n) {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %body ]
  %more = icmp slt i64 %i, %n
  br i1 %more, label %body, label %done
body:
  %off = shl i64 %i, 3
  %a = add i64 %p, %off
  %v = call i64 @rg_ld(i64 %a)
  %x = call i64 @rg_drop(i64 %v)
  call void @rg_st(i64 %a, i64 0)
  %i1 = add i64 %i, 1
  br label %loop
done:
  ret void
}

; Whether two items of a list are one: the same word, or two numbers of the same kind and the same 64 bits, since a real
; read off a list and put back is written in a block of its own. The parts of a value are not read: an item that was
; taken off and put back is the same block, and one made anew costs the test nothing.
define internal i1 @rg_same_item(i64 %a, i64 %b) alwaysinline {
entry:
  %one = icmp eq i64 %a, %b
  br i1 %one, label %yes, label %blocks
blocks:
  %ha = call i1 @rg_is_heap(i64 %a)
  %hb = call i1 @rg_is_heap(i64 %b)
  %both = and i1 %ha, %hb
  br i1 %both, label %tags, label %no
tags:
  %ta = call i64 @rg_tag(i64 %a)
  %tb = call i64 @rg_tag(i64 %b)
  %t = or i64 %ta, %tb
  %numbers = icmp eq i64 %t, 0
  br i1 %numbers, label %words, label %no
words:
  %ka = call i64 @rg_ld(i64 %a)
  %kb = call i64 @rg_ld(i64 %b)
  %wa = call i64 @rg_w1(i64 %a)
  %wb = call i64 @rg_w1(i64 %b)
  %k = icmp eq i64 %ka, %kb
  %w = icmp eq i64 %wa, %wb
  %r = and i1 %k, %w
  ret i1 %r
yes:
  ret i1 true
no:
  ret i1 false
}

; Whether the items of a, la of them, are, one by one, the items of the vector of b
; that sit just before the start of b: a clause took those items off a list (`(x:rest)` gives
; `rest` on the same vector, one step further) and a function puts them back (`[x] :: rest`).
; The items before the start of a List are values the vector holds, as the others are: they
; were left by list_tail. Nothing writes to a vector with more than one holder. It reads no further than the first item that is another, and where all are
; the same they need no copy, so to ask costs less than what follows.
define i1 @rg_is_put_back(i64 %a, i64 %b, i64 %la) {
entry:
  %s = call i64 @rg_w2(i64 %b)
  %room = icmp sge i64 %s, %la
  br i1 %room, label %loop, label %no
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %next ]
  %more = icmp slt i64 %i, %la
  br i1 %more, label %body, label %yes
body:
  %ea = call i64 @rg_list_at(i64 %a, i64 %i)
  %e = call i64 @rg_ld(i64 %ea)
  %h = call i64 @rg_w1(i64 %b)
  %d = call i64 @rg_vdata(i64 %h)
  %k0 = sub i64 %s, %la
  %k = add i64 %k0, %i
  %off = shl i64 %k, 3
  %sa = add i64 %d, %off
  %v = call i64 @rg_ld(i64 %sa)
  %eq = call i1 @rg_same_item(i64 %e, i64 %v)
  br i1 %eq, label %next, label %no
next:
  %i1 = add i64 %i, 1
  br label %loop
yes:
  ret i1 true
no:
  ret i1 false
}

; List a :: b (both taken). An empty side gives the other side, nothing copied: the empty list is
; the identity of `::`, so a walk that puts the parts of a leaf (none) in front of the rest of its
; work costs nothing for it. Appending to a List held only here with room
; after its end writes in place; so does prepending to a List held only
; here with room before its start. A List held by others whose vector has the items of a just
; before its start is that vector one step back (rg_is_put_back). Otherwise a new List with room to
; grow (rg_grown_size): the room goes after the items when a is the longer side (an
; append), before them when b is (a prepend), so either accumulator
; (`acc :: [x]` or `[x] :: acc`) runs in amortised constant time.
define i64 @rg_list_concat(i64 %a, i64 %b) {
entry:
  %la = call i64 @rg_llen(i64 %a)
  %lb = call i64 @rg_llen(i64 %b)
  %anone = icmp eq i64 %la, 0
  br i1 %anone, label %giveb, label %hasa
giveb:
  %ga = call i64 @rg_drop(i64 %a)
  ret i64 %b
hasa:
  %bnone = icmp eq i64 %lb, 0
  br i1 %bnone, label %givea, label %both
givea:
  %gb = call i64 @rg_drop(i64 %b)
  ret i64 %a
both:
  %grow = call i1 @rg_can_grow(i64 %a, i64 %lb)
  br i1 %grow, label %inplace, label %tryfront
inplace:
  %h = call i64 @rg_w1(i64 %a)
  %vl = call i64 @rg_vlen(i64 %h)
  %d = call i64 @rg_vdata(i64 %h)
  %off = shl i64 %vl, 3
  %at = add i64 %d, %off
  call void @rg_list_give(i64 %b, i64 %at)
  %nl = add i64 %vl, %lb
  call void @rg_vset_len(i64 %h, i64 %nl)
  ret i64 %a
tryfront:
  %front = call i1 @rg_can_prepend(i64 %b, i64 %la)
  br i1 %front, label %prepend, label %tryback
tryback:
  ; b is held by others too. When the la items of a are the items that sit just before the
  ; start of b in its vector, a :: b is that vector one step back: nothing is copied.
  %putback = call i1 @rg_is_put_back(i64 %a, i64 %b, i64 %la)
  br i1 %putback, label %share, label %fresh
share:
  %sh = call i64 @rg_w1(i64 %b)
  call void @rg_vretain(i64 %sh)
  %ss = call i64 @rg_w2(i64 %b)
  %ss1 = sub i64 %ss, %la
  %so = call i64 @rg_obj(i64 2, i64 %sh, i64 %ss1)
  %sx = call i64 @rg_drop(i64 %a)
  %sy = call i64 @rg_drop(i64 %b)
  ret i64 %so
prepend:
  %bh = call i64 @rg_w1(i64 %b)
  %bd = call i64 @rg_vdata(i64 %bh)
  %bs = call i64 @rg_w2(i64 %b)
  %ns = sub i64 %bs, %la
  %noff = shl i64 %ns, 3
  %pat = add i64 %bd, %noff
  call void @rg_drop_words(i64 %pat, i64 %la)
  call void @rg_list_give(i64 %a, i64 %pat)
  %bw2 = add i64 %b, 16
  call void @rg_st(i64 %bw2, i64 %ns)
  ret i64 %b
fresh:
  %tot = add i64 %la, %lb
  ; a list of one or two items is given the block of three: a list that starts is one that grows
  %small = icmp slt i64 %tot, 3
  %base = select i1 %small, i64 3, i64 %tot
  %held = shl i64 %base, 3
  %sz = call i64 @rg_grown_size(i64 %held, i64 0)
  %items = shl i64 %tot, 3
  call void @rg_content_moved(i64 %items)
  %cap = lshr i64 %sz, 3
  %pre = icmp slt i64 %la, %lb
  br i1 %pre, label %back, label %ahead
ahead:
  %o = call i64 @rg_list_alloc(i64 %tot, i64 %cap)
  br label %fill
back:
  ; vector length cap, the items in [cap - tot, cap), the room zeroed
  %ro = call i64 @rg_list_alloc(i64 %cap, i64 %cap)
  %rs = sub i64 %cap, %tot
  %rh = call i64 @rg_w1(i64 %ro)
  %rd = call i64 @rg_vdata(i64 %rh)
  %rbytes = shl i64 %rs, 3
  call void @rg_fill(i64 %rd, i8 0, i64 %rbytes)
  %rw2 = add i64 %ro, 16
  call void @rg_st(i64 %rw2, i64 %rs)
  br label %fill
fill:
  %n = phi i64 [ %o, %ahead ], [ %ro, %back ]
  %at0 = call i64 @rg_list_at(i64 %n, i64 0)
  call void @rg_list_give(i64 %a, i64 %at0)
  %boff = shl i64 %la, 3
  %at1 = add i64 %at0, %boff
  call void @rg_list_give(i64 %b, i64 %at1)
  ret i64 %n
}

declare i64 @llvm.smax.i64(i64, i64)
declare i64 @llvm.smin.i64(i64, i64)
