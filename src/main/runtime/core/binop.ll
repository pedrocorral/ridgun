; ============================================================
; src/main/runtime/core/binop.ll
; Binary operators (ADR-0013). Operator ids (compiler `binop id`):
;  0 +  1 -  2 *  3 /  4 %  5 ==  6 !=  7 >  8 <  9 >=  10 <=
;  11 and  12 or  13 xor  14 concat  15 flat join  16 matmul
;  17 shift left  18 shift right  19 rotate right  20 rotate left
; Ints: 64-bit wrap-around; / and % truncate; a zero divisor gives 0;
; MIN / -1 = MIN, MIN % -1 = 0; shifts by b & 63 (right is logical); a
; result outside 63 bits is a boxed Int. Comparisons give True / False.
; ============================================================

declare i1 @rg_t_equal(i64, i64)
declare i64 @rg_ld(i64)
declare void @rg_st(i64, i64)
declare i64 @rg_ldb(i64)
declare i1 @rg_is_heap(i64)
declare i64 @rg_tag(i64)
declare i1 @rg_has_tag(i64, i64)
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
declare i64 @rg_parts_n(i64)
declare i64 @rg_marks(i64)
declare i1 @rg_is_char(i64)
declare i1 @rg_marked(i64, i64)
declare i64 @rg_repr_ctor_tag()
declare i64 @rg_repr_tuple_tag()
declare i64 @rg_ctor_place(i64)
declare i64 @rg_part(i64, i64)
declare i64 @rg_ctor_name(i64)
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
declare i1 @rg_bytes_eq(i64, i64, i64)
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

; The kind of a pair of operands of an arithmetic operator: 1 when both are Ints, 2 when both
; are numbers and one is a Real, 0 for any other pair.
define i64 @rg_num_kind2(i64 %a, i64 %b) {
entry:
  %ia = call i1 @rg_is_int(i64 %a)
  %ib = call i1 @rg_is_int(i64 %b)
  %ii = and i1 %ia, %ib
  br i1 %ii, label %ints, label %reals
ints:
  ret i64 1
reals:
  %ra = call i1 @rg_is_realv(i64 %a)
  %rb = call i1 @rg_is_realv(i64 %b)
  %na = or i1 %ia, %ra
  %nb = or i1 %ib, %rb
  %nn = and i1 %na, %nb
  %k = select i1 %nn, i64 2, i64 0
  ret i64 %k
}

; ── Equality and order ───────────────────────────────────────

; Whether texts a and b are the same bytes.
define i1 @rg_text_equal(i64 %a, i64 %b) {
entry:
  %la = call i64 @rg_slen(i64 %a)
  %lb = call i64 @rg_slen(i64 %b)
  %leq = icmp eq i64 %la, %lb
  br i1 %leq, label %bytes, label %no
bytes:
  %da = call i64 @rg_str_data(i64 %a)
  %db = call i64 @rg_str_data(i64 %b)
  %r = call i1 @rg_bytes_eq(i64 %da, i64 %db, i64 %la)
  ret i1 %r
no:
  ret i1 false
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

; Structural equality of two values (both left alone).
define i1 @rg_equal(i64 %a, i64 %b) {
entry:
  %same = icmp eq i64 %a, %b
  br i1 %same, label %yes, label %heaps
heaps:
  %ha = call i1 @rg_is_heap(i64 %a)
  %hb = call i1 @rg_is_heap(i64 %b)
  %both = and i1 %ha, %hb
  br i1 %both, label %tags, label %no
tags:
  %ta = call i64 @rg_tag(i64 %a)
  %tb = call i64 @rg_tag(i64 %b)
  %teq = icmp eq i64 %ta, %tb
  br i1 %teq, label %kind, label %no
kind:
  switch i64 %ta, label %no [ i64 0, label %num
                              i64 1, label %str
                              i64 2, label %list
                              i64 3, label %tuple
                              i64 4, label %adt
                              i64 5, label %tensor ]
num:
  %wa = call i64 @rg_ld(i64 %a)
  %wb = call i64 @rg_ld(i64 %b)
  %pa = call i64 @rg_w1(i64 %a)
  %pb = call i64 @rg_w1(i64 %b)
  %weq = icmp eq i64 %wa, %wb
  %isreal = icmp eq i64 %wa, 0
  %xa = bitcast i64 %pa to double
  %xb = bitcast i64 %pb to double
  %feq = fcmp oeq double %xa, %xb
  %ieq = icmp eq i64 %pa, %pb
  %peq = select i1 %isreal, i1 %feq, i1 %ieq
  %neq = and i1 %weq, %peq
  ret i1 %neq
str:
  %r = call i1 @rg_text_equal(i64 %a, i64 %b)
  ret i1 %r
list:
  %na = call i64 @rg_llen(i64 %a)
  %nb = call i64 @rg_llen(i64 %b)
  %neqn = icmp eq i64 %na, %nb
  br i1 %neqn, label %lloop, label %no
lloop:
  %i = phi i64 [ 0, %list ], [ %i1, %lnext ]
  %lmore = icmp slt i64 %i, %na
  br i1 %lmore, label %lbody, label %yes
lbody:
  %ea = call i64 @rg_list_at(i64 %a, i64 %i)
  %eb = call i64 @rg_list_at(i64 %b, i64 %i)
  %va = call i64 @rg_ld(i64 %ea)
  %vb = call i64 @rg_ld(i64 %eb)
  %e = call i1 @rg_equal(i64 %va, i64 %vb)
  br i1 %e, label %lnext, label %no
lnext:
  %i1 = add i64 %i, 1
  br label %lloop
tuple:
  %r2 = call i1 @rg_parts_equal(i64 %a, i64 %b)
  ret i1 %r2
adt:
  %naa = call i64 @rg_ctor_name(i64 %a)
  %nab = call i64 @rg_ctor_name(i64 %b)
  %nmeq = call i1 @rg_equal(i64 %naa, i64 %nab)
  br i1 %nmeq, label %afields, label %no
afields:
  %r3 = call i1 @rg_parts_equal(i64 %a, i64 %b)
  ret i1 %r3
tensor:
  %r4 = call i1 @rg_t_equal(i64 %a, i64 %b)
  ret i1 %r4
yes:
  ret i1 true
no:
  ret i1 false
}

; Two tuples or two constructor values with the same header (number of parts and place) and
; equal parts.
define i1 @rg_parts_equal(i64 %a, i64 %b) {
entry:
  %ha = call i64 @rg_ld(i64 %a)
  %hb = call i64 @rg_ld(i64 %b)
  %heq = icmp eq i64 %ha, %hb
  br i1 %heq, label %count, label %no
count:
  %n = call i64 @rg_parts_n(i64 %a)
  %marks = call i64 @rg_marks(i64 %a)
  br label %loop
loop:
  %i = phi i64 [ 0, %count ], [ %i1, %next ]
  %more = icmp ult i64 %i, %n
  br i1 %more, label %body, label %yes
body:
  %va = call i64 @rg_part(i64 %a, i64 %i)
  %vb = call i64 @rg_part(i64 %b, i64 %i)
  %real = call i1 @rg_marked(i64 %marks, i64 %i)
  br i1 %real, label %reals, label %values
reals:
  %xa = bitcast i64 %va to double
  %xb = bitcast i64 %vb to double
  %re = fcmp oeq double %xa, %xb
  br i1 %re, label %next, label %no
values:
  %e = call i1 @rg_equal(i64 %va, i64 %vb)
  br i1 %e, label %next, label %no
next:
  %i1 = add i64 %i, 1
  br label %loop
yes:
  ret i1 true
no:
  ret i1 false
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

; The order of two reals: -1, 0 or 1 (0 too when one is no number).
define internal i64 @rg_real_order(double %a, double %b) {
  %lt = fcmp olt double %a, %b
  %gt = fcmp ogt double %a, %b
  %g = select i1 %gt, i64 1, i64 0
  %r = select i1 %lt, i64 -1, i64 %g
  ret i64 %r
}

; The order of two values: negative, 0 or positive. Numbers by value;
; Characters by their numbers; Strings by bytes; Lists and Tuples item by item, then by length.
define i64 @rg_compare(i64 %a, i64 %b) {
entry:
  %ia = call i1 @rg_is_int(i64 %a)
  %ib = call i1 @rg_is_int(i64 %b)
  %ii = and i1 %ia, %ib
  br i1 %ii, label %ints, label %nums
ints:
  %x = call i64 @rg_int_of(i64 %a)
  %y = call i64 @rg_int_of(i64 %b)
  %lt = icmp slt i64 %x, %y
  %gt = icmp sgt i64 %x, %y
  %c1 = select i1 %gt, i64 1, i64 0
  %c = select i1 %lt, i64 -1, i64 %c1
  ret i64 %c
nums:
  %ra = call i1 @rg_is_realv(i64 %a)
  %rb = call i1 @rg_is_realv(i64 %b)
  %na = or i1 %ia, %ra
  %nb = or i1 %ib, %rb
  %nn = and i1 %na, %nb
  br i1 %nn, label %reals, label %strs
reals:
  %fa = call double @rg_num_of(i64 %a)
  %fb = call double @rg_num_of(i64 %b)
  %f = call i64 @rg_real_order(double %fa, double %fb)
  ret i64 %f
strs:
  %sa = call i1 @rg_has_tag(i64 %a, i64 1)
  %sb = call i1 @rg_has_tag(i64 %b, i64 1)
  %ss = and i1 %sa, %sb
  br i1 %ss, label %str, label %lists
str:
  %to = call i64 @rg_text_compare(i64 %a, i64 %b)
  ret i64 %to
lists:
  %qa = call i1 @rg_has_tag(i64 %a, i64 2)
  %qb = call i1 @rg_has_tag(i64 %b, i64 2)
  %qq = and i1 %qa, %qb
  br i1 %qq, label %list, label %tuples
list:
  %lna = call i64 @rg_llen(i64 %a)
  %lnb = call i64 @rg_llen(i64 %b)
  %lshort = icmp slt i64 %lna, %lnb
  %lm = select i1 %lshort, i64 %lna, i64 %lnb
  br label %lloop
lloop:
  %j = phi i64 [ 0, %list ], [ %j1, %lnext ]
  %lmore = icmp slt i64 %j, %lm
  br i1 %lmore, label %lbody, label %llen
lbody:
  %eaa = call i64 @rg_list_at(i64 %a, i64 %j)
  %eba = call i64 @rg_list_at(i64 %b, i64 %j)
  %ea = call i64 @rg_ld(i64 %eaa)
  %eb = call i64 @rg_ld(i64 %eba)
  %ec = call i64 @rg_compare(i64 %ea, i64 %eb)
  %ecz = icmp eq i64 %ec, 0
  br i1 %ecz, label %lnext, label %ldiff
lnext:
  %j1 = add i64 %j, 1
  br label %lloop
ldiff:
  ret i64 %ec
llen:
  %lld = sub i64 %lna, %lnb
  ret i64 %lld
tuples:
  %tut = call i64 @rg_repr_tuple_tag()
  %cot = call i64 @rg_repr_ctor_tag()
  %ta = call i1 @rg_has_tag(i64 %a, i64 %tut)
  %tb = call i1 @rg_has_tag(i64 %b, i64 %tut)
  %tt = and i1 %ta, %tb
  %cka = call i1 @rg_has_tag(i64 %a, i64 %cot)
  %ckb = call i1 @rg_has_tag(i64 %b, i64 %cot)
  %cc = and i1 %cka, %ckb
  %parted = or i1 %tt, %cc
  br i1 %parted, label %places, label %words
words:
  ; two characters stand in the order of their words
  %cha = call i1 @rg_is_char(i64 %a)
  %chb = call i1 @rg_is_char(i64 %b)
  %chars = and i1 %cha, %chb
  br i1 %chars, label %charred, label %other
charred:
  %chd = sub i64 %a, %b
  ret i64 %chd
places:
  ; constructor values in the order of their constructors, then of their parts (a tuple's place is 0)
  %pla = call i64 @rg_ctor_place(i64 %a)
  %plb = call i64 @rg_ctor_place(i64 %b)
  %pld = sub i64 %pla, %plb
  %plne = icmp ne i64 %pld, 0
  br i1 %plne, label %pdiff, label %tuple
pdiff:
  ret i64 %pld
tuple:
  %tna = call i64 @rg_parts_n(i64 %a)
  %tnb = call i64 @rg_parts_n(i64 %b)
  %tshort = icmp ult i64 %tna, %tnb
  %tn = select i1 %tshort, i64 %tna, i64 %tnb
  %marks = call i64 @rg_marks(i64 %a)
  br label %tloop
tloop:
  %k = phi i64 [ 0, %tuple ], [ %k1, %tnext ]
  %tmore = icmp ult i64 %k, %tn
  br i1 %tmore, label %tbody, label %teq
tbody:
  %tva = call i64 @rg_part(i64 %a, i64 %k)
  %tvb = call i64 @rg_part(i64 %b, i64 %k)
  %real = call i1 @rg_marked(i64 %marks, i64 %k)
  br i1 %real, label %treals, label %tvalues
treals:
  %txa = bitcast i64 %tva to double
  %txb = bitcast i64 %tvb to double
  %tro = call i64 @rg_real_order(double %txa, double %txb)
  br label %told
tvalues:
  %tvo = call i64 @rg_compare(i64 %tva, i64 %tvb)
  br label %told
told:
  %tc = phi i64 [ %tro, %treals ], [ %tvo, %tvalues ]
  %tcz = icmp eq i64 %tc, 0
  br i1 %tcz, label %tnext, label %tdiff
tnext:
  %k1 = add i64 %k, 1
  br label %tloop
tdiff:
  ret i64 %tc
teq:
  %tld = sub i64 %tna, %tnb
  ret i64 %tld
other:
  %e = call i1 @rg_equal(i64 %a, i64 %b)
  %oc = select i1 %e, i64 0, i64 1
  ret i64 %oc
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

; 1 when a has 1 to 4 items and they are equal, one by one, to the items of the vector of b
; that sit just before the start of b: a clause took those items off a list (`(x:rest)` gives
; `rest` on the same vector, one step further) and a function puts them back (`[x] :: rest`).
; The items before the start of a List are values the vector holds, as the others are: they
; were left by list_tail. Nothing writes to a vector with more than one holder.
define i1 @rg_is_put_back(i64 %a, i64 %b, i64 %la) {
entry:
  %some = icmp sge i64 %la, 1
  %few = icmp sle i64 %la, 4
  %s = call i64 @rg_w2(i64 %b)
  %room = icmp sge i64 %s, %la
  %c0 = and i1 %some, %few
  %c1 = and i1 %c0, %room
  br i1 %c1, label %loop, label %no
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
  %eq = call i1 @rg_equal(i64 %e, i64 %v)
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

