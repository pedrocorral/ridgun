; ============================================================
; src/main/runtime/core/walks.ll
; The walks of a value, part by part: two values read together (`==`, the order, the same value), and the number of a
; value. The text of a value (format.ll) keeps its places here too.
; ============================================================

declare i64 @rg_alloc(i64)
declare i1 @rg_bytes_eq(i64, i64, i64)
declare void @rg_copy(i64, i64, i64)
declare i64 @rg_ctor_place(i64)
declare void @rg_free(i64)
declare i64 @rg_int_of(i64)
declare i1 @rg_is_heap(i64)
declare i1 @rg_is_int(i64)
declare i64 @rg_ld(i64)
declare i64 @rg_ldb(i64)
declare i64 @rg_list_at(i64, i64)
declare i64 @rg_llen(i64)
declare i1 @rg_marked(i64, i64)
declare i64 @rg_marks(i64)
declare i64 @rg_parts_at(i64)
declare i64 @rg_parts_n(i64)
declare i64 @rg_slen(i64)
declare void @rg_st(i64, i64)
declare i64 @rg_str_data(i64)
declare i1 @rg_t_counted(i64)
declare i64 @rg_t_data(i64)
declare i64 @rg_t_dims(i64)
declare i64 @rg_t_kind(i64)
declare i64 @rg_t_len(i64)
declare i64 @rg_t_lg(i64)
declare i64 @rg_t_rank(i64)
declare i1 @rg_t_sized_alike(i64, i64)
declare i64 @rg_tag(i64)
declare i64 @rg_text_compare(i64, i64)
declare i1 @rg_text_equal(i64, i64)
declare i64 @rg_w1(i64)
declare i64 @rg_word_at(i64, i64)
declare void @rg_word_set(i64, i64, i64)

; ── The places a walk has to come back to ────────────────────
; A walk of a value goes into a part before it has read the ones after it. Where it has to come back to lies in memory of
; the walk, never on the stack: a value linked a million deep is read as one of two parts is. The memory is a word for its
; address, one for how many places it has room for, one for how many it holds, then room for sixteen places of n words
; each, which the caller gives with it (3 + 16 * n words); past them it moves to blocks, each twice the one before.

; Readies the memory at p for places of n words.
define void @rg_places_begun(i64 %p, i64 %n) alwaysinline {
  %at = add i64 %p, 24
  call void @rg_word_set(i64 %p, i64 0, i64 %at)
  call void @rg_word_set(i64 %p, i64 1, i64 16)
  call void @rg_word_set(i64 %p, i64 2, i64 0)
  ret void
}

; The address of one more place, to be written.
define i64 @rg_place_put(i64 %p, i64 %n) {
entry:
  %base = call i64 @rg_word_at(i64 %p, i64 0)
  %room = call i64 @rg_word_at(i64 %p, i64 1)
  %held = call i64 @rg_word_at(i64 %p, i64 2)
  %size = shl i64 %n, 3
  %full = icmp eq i64 %held, %room
  br i1 %full, label %grow, label %put
grow:
  %room2 = shl i64 %room, 1
  %bytes = mul i64 %room2, %size
  %new = call i64 @rg_alloc(i64 %bytes)
  %old = mul i64 %room, %size
  call void @rg_copy(i64 %new, i64 %base, i64 %old)
  call void @rg_places_ended(i64 %p)
  call void @rg_word_set(i64 %p, i64 0, i64 %new)
  call void @rg_word_set(i64 %p, i64 1, i64 %room2)
  br label %put
put:
  %at = phi i64 [ %base, %entry ], [ %new, %grow ]
  %off = mul i64 %held, %size
  %r = add i64 %at, %off
  %held1 = add i64 %held, 1
  call void @rg_word_set(i64 %p, i64 2, i64 %held1)
  ret i64 %r
}

; The address of the last place put, which is held no more: read before the next is put; 0 when there is none.
define i64 @rg_place_back(i64 %p, i64 %n) {
entry:
  %held = call i64 @rg_word_at(i64 %p, i64 2)
  %none = icmp eq i64 %held, 0
  br i1 %none, label %no, label %last
last:
  %base = call i64 @rg_word_at(i64 %p, i64 0)
  %held1 = sub i64 %held, 1
  call void @rg_word_set(i64 %p, i64 2, i64 %held1)
  %size = shl i64 %n, 3
  %off = mul i64 %held1, %size
  %r = add i64 %base, %off
  ret i64 %r
no:
  ret i64 0
}

; Gives back the block the places are in, when they moved to one.
define void @rg_places_ended(i64 %p) {
entry:
  %base = call i64 @rg_word_at(i64 %p, i64 0)
  %own = add i64 %p, 24
  %mine = icmp eq i64 %base, %own
  br i1 %mine, label %done, label %block
block:
  call void @rg_free(i64 %base)
  br label %done
done:
  ret void
}

; ── Two values read together ─────────────────────────────────
; Whether two values are the same or equal, and which stands first, is one walk of both, part by part. A place it has
; still to come back to is six words: the addresses of the next part of each value, how many parts are left, the address of the marks of the reals
; among them (0: none), the number of the next part, and what the walk gives when they all agree (the one length less
; the other). A value whose last part is being read has no place kept, so a chain linked by its last part takes no memory.
;
; What is asked (how): 0, the same value, a real by its 64 bits; 1, equal as `==` says, where 0.0 is -0.0 and what is
; no number is equal to nothing, itself included; 2, the order. For 0 and 2 one block is itself, and its parts are not read.
; Gives 0 when they agree; else, for 2, a number below 0 when a stands first and above it when b does.
define internal i64 @rg_read_together(i64 %a, i64 %b, i64 %how) noinline {
entry:
  %first = alloca [2 x i64], align 8
  %own = alloca [99 x i64], align 8
  %pa0 = ptrtoint ptr %first to i64
  %pb0 = add i64 %pa0, 8
  call void @rg_st(i64 %pa0, i64 %a)
  call void @rg_st(i64 %pb0, i64 %b)
  %ps = ptrtoint ptr %own to i64
  call void @rg_places_begun(i64 %ps, i64 6)
  %ordered = icmp eq i64 %how, 2
  br label %part
part:
  %pa = phi i64 [ %pa0, %entry ], [ %pa1, %agree ], [ %ka, %back ], [ %na, %enter ]
  %pb = phi i64 [ %pb0, %entry ], [ %pb1, %agree ], [ %kb, %back ], [ %nb, %enter ]
  %left = phi i64 [ 1, %entry ], [ %left1, %agree ], [ %kl, %back ], [ %nl, %enter ]
  %marks = phi i64 [ 0, %entry ], [ %marks, %agree ], [ %km, %back ], [ %nm, %enter ]
  %i = phi i64 [ 0, %entry ], [ %i1, %agree ], [ %ki, %back ], [ 0, %enter ]
  %last = phi i64 [ 0, %entry ], [ %last, %agree ], [ %kd, %back ], [ %nd, %enter ]
  %over = icmp eq i64 %left, 0
  br i1 %over, label %ended, label %read
ended:
  %even = icmp eq i64 %last, 0
  %k = call i64 @rg_place_back(i64 %ps, i64 6)
  %none = icmp eq i64 %k, 0
  %all = select i1 %even, i1 %none, i1 true
  br i1 %all, label %told, label %back
back:
  %ka = call i64 @rg_word_at(i64 %k, i64 0)
  %kb = call i64 @rg_word_at(i64 %k, i64 1)
  %kl = call i64 @rg_word_at(i64 %k, i64 2)
  %km = call i64 @rg_word_at(i64 %k, i64 3)
  %ki = call i64 @rg_word_at(i64 %k, i64 4)
  %kd = call i64 @rg_word_at(i64 %k, i64 5)
  br label %part
read:
  %va = call i64 @rg_ld(i64 %pa)
  %vb = call i64 @rg_ld(i64 %pb)
  %pa1 = add i64 %pa, 8
  %pb1 = add i64 %pb, 8
  %left1 = sub i64 %left, 1
  %i1 = add i64 %i, 1
  %real = call i1 @rg_marked(i64 %marks, i64 %i)
  br i1 %real, label %bits, label %value
bits:
  %rb = call i64 @rg_reals_told(i64 %va, i64 %vb, i64 %how)
  br label %one
value:
  %itself = call i1 @rg_settled(i64 %va, i64 %vb, i64 %how)
  br i1 %itself, label %agree, label %kinds
kinds:
  %la = call i1 @rg_is_parted(i64 %va)
  %lb = call i1 @rg_is_parted(i64 %vb)
  %both = and i1 %la, %lb
  br i1 %both, label %heads, label %leaves
leaves:
  %rl = call i64 @rg_leaves_told(i64 %va, i64 %vb, i64 %how)
  br label %one
one:
  %r = phi i64 [ %rb, %bits ], [ %rl, %leaves ]
  %same = icmp eq i64 %r, 0
  br i1 %same, label %agree, label %told
agree:
  br label %part
heads:
  %rh = call i64 @rg_heads_told(i64 %va, i64 %vb)
  %ca = call i64 @rg_things_n(i64 %va)
  %cb = call i64 @rg_things_n(i64 %vb)
  %nd = sub i64 %ca, %cb
  %long = icmp ne i64 %nd, 0
  %off = xor i1 %ordered, true
  %unlike = and i1 %long, %off
  %headed = icmp ne i64 %rh, 0
  %differ = or i1 %headed, %unlike
  br i1 %differ, label %apart, label %within
apart:
  %rd = select i1 %headed, i64 %rh, i64 1
  br label %told
within:
  %less = icmp slt i64 %ca, %cb
  %nl = select i1 %less, i64 %ca, i64 %cb
  %na = call i64 @rg_things_at(i64 %va)
  %nb = call i64 @rg_things_at(i64 %vb)
  %nm = call i64 @rg_marks(i64 %va)
  ; the place is kept only when something of it is still to be read or said
  %tail0 = icmp eq i64 %left1, 0
  %tail1 = icmp eq i64 %last, 0
  %tail = and i1 %tail0, %tail1
  br i1 %tail, label %enter, label %keep
keep:
  %s = call i64 @rg_place_put(i64 %ps, i64 6)
  call void @rg_word_set(i64 %s, i64 0, i64 %pa1)
  call void @rg_word_set(i64 %s, i64 1, i64 %pb1)
  call void @rg_word_set(i64 %s, i64 2, i64 %left1)
  call void @rg_word_set(i64 %s, i64 3, i64 %marks)
  call void @rg_word_set(i64 %s, i64 4, i64 %i1)
  call void @rg_word_set(i64 %s, i64 5, i64 %last)
  br label %enter
enter:
  br label %part
told:
  %res = phi i64 [ %last, %ended ], [ %r, %one ], [ %rd, %apart ]
  call void @rg_places_ended(i64 %ps)
  ret i64 %res
}

; Whether two values are told by their words alone: one word, and no block that may hold what is no number where `==` asks.
define internal i1 @rg_settled(i64 %a, i64 %b, i64 %how) alwaysinline {
  %twin = icmp eq i64 %a, %b
  %block = call i1 @rg_is_heap(i64 %a)
  %numbers = icmp eq i64 %how, 1
  %asks = and i1 %block, %numbers
  %asks1 = xor i1 %asks, true
  %r = and i1 %twin, %asks1
  ret i1 %r
}

; Two values, as `rg_read_together` is asked: the walk, and the places it makes, are for two values with parts.
define internal i64 @rg_told(i64 %a, i64 %b, i64 %how) {
entry:
  %s = call i1 @rg_settled(i64 %a, i64 %b, i64 %how)
  br i1 %s, label %agree, label %kinds
agree:
  ret i64 0
kinds:
  %pa = call i1 @rg_is_parted(i64 %a)
  %pb = call i1 @rg_is_parted(i64 %b)
  %both = and i1 %pa, %pb
  br i1 %both, label %walk, label %leaves
walk:
  %w = call i64 @rg_read_together(i64 %a, i64 %b, i64 %how)
  ret i64 %w
leaves:
  %l = call i64 @rg_leaves_told(i64 %a, i64 %b, i64 %how)
  ret i64 %l
}

; The order of two reals: -1, 0 or 1 (0 too when one is no number).
define internal i64 @rg_real_order(double %a, double %b) alwaysinline {
  %lt = fcmp olt double %a, %b
  %gt = fcmp ogt double %a, %b
  %g = select i1 %gt, i64 1, i64 0
  %r = select i1 %lt, i64 -1, i64 %g
  ret i64 %r
}

; Two reals held in their 64 bits, as `rg_read_together` is asked.
define internal i64 @rg_reals_told(i64 %a, i64 %b, i64 %how) alwaysinline {
  %x = bitcast i64 %a to double
  %y = bitcast i64 %b to double
  %o = call i64 @rg_real_order(double %x, double %y)
  %bits = icmp ne i64 %a, %b
  %unsame = zext i1 %bits to i64
  %oeq = fcmp oeq double %x, %y
  %ne = xor i1 %oeq, true
  %unequal = zext i1 %ne to i64
  %is0 = icmp eq i64 %how, 0
  %is1 = icmp eq i64 %how, 1
  %r1 = select i1 %is1, i64 %unequal, i64 %o
  %r = select i1 %is0, i64 %unsame, i64 %r1
  ret i64 %r
}

; Whether the parts of v are values the walk reads one by one: a list, a tuple, a value of a constructor, a tensor of values.
define i1 @rg_is_parted(i64 %v) alwaysinline {
entry:
  %h = call i1 @rg_is_heap(i64 %v)
  br i1 %h, label %heap, label %no
heap:
  %t = call i64 @rg_tag(i64 %v)
  switch i64 %t, label %no [ i64 2, label %yes
                             i64 3, label %yes
                             i64 4, label %yes
                             i64 5, label %tensor ]
tensor:
  %c = call i1 @rg_t_counted(i64 %v)
  ret i1 %c
yes:
  ret i1 true
no:
  ret i1 false
}

; What tells two values with parts from each other before their parts do: their kinds, the sizes of two tensors, the
; places of two constructors in their type. 0 when nothing does.
define internal i64 @rg_heads_told(i64 %a, i64 %b) {
entry:
  %ta = call i64 @rg_tag(i64 %a)
  %tb = call i64 @rg_tag(i64 %b)
  %one = icmp eq i64 %ta, %tb
  br i1 %one, label %kind, label %apart
kind:
  switch i64 %ta, label %none [ i64 4, label %ctor
                                i64 5, label %tensor ]
ctor:
  %pa = call i64 @rg_ctor_place(i64 %a)
  %pb = call i64 @rg_ctor_place(i64 %b)
  %d = sub i64 %pa, %pb
  ret i64 %d
tensor:
  %s = call i1 @rg_t_sized_alike(i64 %a, i64 %b)
  br i1 %s, label %none, label %apart
none:
  ret i64 0
apart:
  ret i64 1
}

; How many parts a value with parts has, and the address of the first; they lie one after the other, a word each.
define i64 @rg_things_n(i64 %v) {
entry:
  %t = call i64 @rg_tag(i64 %v)
  switch i64 %t, label %parts [ i64 2, label %list
                                i64 5, label %tensor ]
list:
  %l = call i64 @rg_llen(i64 %v)
  ret i64 %l
tensor:
  %n = call i64 @rg_t_len(i64 %v)
  ret i64 %n
parts:
  %p = call i64 @rg_parts_n(i64 %v)
  ret i64 %p
}

define i64 @rg_things_at(i64 %v) {
entry:
  %t = call i64 @rg_tag(i64 %v)
  switch i64 %t, label %parts [ i64 2, label %list
                                i64 5, label %tensor ]
list:
  %l = call i64 @rg_list_at(i64 %v, i64 0)
  ret i64 %l
tensor:
  %d = call i64 @rg_t_data(i64 %v)
  ret i64 %d
parts:
  %p = call i64 @rg_parts_at(i64 %v)
  ret i64 %p
}

; Two values of one type of which one at least has no parts the walk reads: numbers, truths and characters, texts, tensors
; of numbers, functions (each the same as itself alone).
define internal i64 @rg_leaves_told(i64 %a, i64 %b, i64 %how) {
entry:
  %ia = call i1 @rg_is_int(i64 %a)
  %ib = call i1 @rg_is_int(i64 %b)
  %ints = and i1 %ia, %ib
  br i1 %ints, label %whole, label %notint
whole:
  %x = call i64 @rg_int_of(i64 %a)
  %y = call i64 @rg_int_of(i64 %b)
  %lt = icmp slt i64 %x, %y
  %gt = icmp sgt i64 %x, %y
  %g = select i1 %gt, i64 1, i64 0
  %w = select i1 %lt, i64 -1, i64 %g
  ret i64 %w
notint:
  %ha = call i1 @rg_is_heap(i64 %a)
  %hb = call i1 @rg_is_heap(i64 %b)
  %blocks = and i1 %ha, %hb
  br i1 %blocks, label %tags, label %words
words:
  ; two truths or two characters stand in the order of their words
  %d = sub i64 %a, %b
  ret i64 %d
tags:
  %ta = call i64 @rg_tag(i64 %a)
  %tb = call i64 @rg_tag(i64 %b)
  %one = icmp eq i64 %ta, %tb
  br i1 %one, label %kind, label %apart
kind:
  switch i64 %ta, label %block [ i64 0, label %real
                                 i64 1, label %text
                                 i64 5, label %tensor ]
real:
  %ra = call i64 @rg_w1(i64 %a)
  %rb = call i64 @rg_w1(i64 %b)
  %r = call i64 @rg_reals_told(i64 %ra, i64 %rb, i64 %how)
  ret i64 %r
text:
  %ordered = icmp eq i64 %how, 2
  br i1 %ordered, label %texts, label %texteq
texts:
  %to = call i64 @rg_text_compare(i64 %a, i64 %b)
  ret i64 %to
texteq:
  %te = call i1 @rg_text_equal(i64 %a, i64 %b)
  %tn = xor i1 %te, true
  %tr = zext i1 %tn to i64
  ret i64 %tr
tensor:
  %s = call i1 @rg_t_sized_alike(i64 %a, i64 %b)
  br i1 %s, label %data, label %apart
data:
  %da = call i64 @rg_t_data(i64 %a)
  %db = call i64 @rg_t_data(i64 %b)
  %n = call i64 @rg_t_len(i64 %a)
  %k = call i64 @rg_t_kind(i64 %a)
  %isreal = icmp eq i64 %k, 2
  %numbers = icmp eq i64 %how, 1
  %each = and i1 %isreal, %numbers
  br i1 %each, label %loop, label %bytes
bytes:
  %lg = call i64 @rg_t_lg(i64 %a)
  %nb = shl i64 %n, %lg
  %be = call i1 @rg_bytes_eq(i64 %da, i64 %db, i64 %nb)
  %bn = xor i1 %be, true
  %br = zext i1 %bn to i64
  ret i64 %br
loop:
  %i = phi i64 [ 0, %data ], [ %i1, %next ]
  %more = icmp ult i64 %i, %n
  br i1 %more, label %body, label %same
body:
  %ea = call i64 @rg_word_at(i64 %da, i64 %i)
  %eb = call i64 @rg_word_at(i64 %db, i64 %i)
  %e = call i64 @rg_reals_told(i64 %ea, i64 %eb, i64 1)
  %eq = icmp eq i64 %e, 0
  br i1 %eq, label %next, label %apart
next:
  %i1 = add i64 %i, 1
  br label %loop
block:
  %itself = icmp eq i64 %a, %b
  br i1 %itself, label %same, label %apart
same:
  ret i64 0
apart:
  ret i64 1
}

; The same value: what one call with the same arguments gives may stand for the other (a kept answer, an item put back).
define i1 @rg_same(i64 %a, i64 %b) {
  %r = call i64 @rg_told(i64 %a, i64 %b, i64 0)
  %e = icmp eq i64 %r, 0
  ret i1 %e
}

; Two equal values of a type that holds a real somewhere, as `==` says (both left alone).
define i1 @rg_equal(i64 %a, i64 %b) {
  %r = call i64 @rg_told(i64 %a, i64 %b, i64 1)
  %e = icmp eq i64 %r, 0
  ret i1 %e
}

; The order of two values: negative, 0 or positive. Numbers by value, characters by their numbers, texts by bytes, lists
; and tuples part by part and then by length, values of constructors by their places and then their parts.
define i64 @rg_compare(i64 %a, i64 %b) {
  %r = call i64 @rg_told(i64 %a, i64 %b, i64 2)
  ret i64 %r
}

; ── A number for a value ─────────────────────────────────────

; The number of value v from h: the same values (`rg_same`) give the same number. Every part is read, in the order
; `rg_read_together` reads them; a value with parts puts its header word and how many they are first, so what lies inside
; it and what follows it are not taken for each other. A place is four words: the address of the next part, how many are
; left, the marks of the reals among them and the number of the next.
define i64 @rg_number_of(i64 %h0, i64 %v0) {
entry:
  %first = alloca i64, align 8
  %own = alloca [67 x i64], align 8
  %f0 = ptrtoint ptr %first to i64
  call void @rg_st(i64 %f0, i64 %v0)
  %ps = ptrtoint ptr %own to i64
  call void @rg_places_begun(i64 %ps, i64 4)
  br label %part
part:
  %h = phi i64 [ %h0, %entry ], [ %h1, %leaf ], [ %h, %back ], [ %hi, %within ], [ %hi, %keep ]
  %at = phi i64 [ %f0, %entry ], [ %at1, %leaf ], [ %ka, %back ], [ %na, %within ], [ %na, %keep ]
  %left = phi i64 [ 1, %entry ], [ %left1, %leaf ], [ %kl, %back ], [ %nl, %within ], [ %nl, %keep ]
  %marks = phi i64 [ 0, %entry ], [ %marks, %leaf ], [ %km, %back ], [ %nm, %within ], [ %nm, %keep ]
  %i = phi i64 [ 0, %entry ], [ %i1, %leaf ], [ %ki, %back ], [ 0, %within ], [ 0, %keep ]
  %over = icmp eq i64 %left, 0
  br i1 %over, label %ended, label %read
ended:
  %k = call i64 @rg_place_back(i64 %ps, i64 4)
  %none = icmp eq i64 %k, 0
  br i1 %none, label %told, label %back
back:
  %ka = call i64 @rg_word_at(i64 %k, i64 0)
  %kl = call i64 @rg_word_at(i64 %k, i64 1)
  %km = call i64 @rg_word_at(i64 %k, i64 2)
  %ki = call i64 @rg_word_at(i64 %k, i64 3)
  br label %part
read:
  %v = call i64 @rg_ld(i64 %at)
  %at1 = add i64 %at, 8
  %left1 = sub i64 %left, 1
  %i1 = add i64 %i, 1
  %real = call i1 @rg_marked(i64 %marks, i64 %i)
  br i1 %real, label %bits, label %value
bits:
  %hb = call i64 @rg_word_mixed(i64 %h, i64 %v)
  br label %leaf
value:
  %parted = call i1 @rg_is_parted(i64 %v)
  br i1 %parted, label %within, label %whole
whole:
  %hw = call i64 @rg_leaf_mixed(i64 %h, i64 %v)
  br label %leaf
leaf:
  %h1 = phi i64 [ %hb, %bits ], [ %hw, %whole ]
  br label %part
within:
  %hh = call i64 @rg_head_mixed(i64 %h, i64 %v)
  %nl = call i64 @rg_things_n(i64 %v)
  %hi = call i64 @rg_word_mixed(i64 %hh, i64 %nl)
  %na = call i64 @rg_things_at(i64 %v)
  %nm = call i64 @rg_marks(i64 %v)
  %tail = icmp eq i64 %left1, 0
  br i1 %tail, label %part, label %keep
keep:
  %s = call i64 @rg_place_put(i64 %ps, i64 4)
  call void @rg_word_set(i64 %s, i64 0, i64 %at1)
  call void @rg_word_set(i64 %s, i64 1, i64 %left1)
  call void @rg_word_set(i64 %s, i64 2, i64 %marks)
  call void @rg_word_set(i64 %s, i64 3, i64 %i1)
  br label %part
told:
  call void @rg_places_ended(i64 %ps)
  ret i64 %h
}

; One word more in the number h.
define i64 @rg_word_mixed(i64 %h, i64 %x) alwaysinline {
  %a = xor i64 %h, %x
  %b = mul i64 %a, 1099511628211
  %c = lshr i64 %b, 29
  %d = xor i64 %b, %c
  ret i64 %d
}

; The number of the n bytes at p from h0: whole words of eight wherever p lies, then the bytes left, fewer than eight. A
; word costs what a byte does, so a text, a name and the numbers of a tensor cost by the word, as a list of numbers does.
define i64 @rg_bytes_mixed(i64 %h0, i64 %p, i64 %n) {
entry:
  %whole = and i64 %n, -8
  br label %words
words:
  %i = phi i64 [ 0, %entry ], [ %i1, %word ]
  %h = phi i64 [ %h0, %entry ], [ %h1, %word ]
  %more = icmp slt i64 %i, %whole
  br i1 %more, label %word, label %bytes
word:
  %a = add i64 %p, %i
  %ap = inttoptr i64 %a to ptr
  %w = load i64, ptr %ap, align 1
  %h1 = call i64 @rg_word_mixed(i64 %h, i64 %w)
  %i1 = add i64 %i, 8
  br label %words
bytes:
  %j = phi i64 [ %whole, %words ], [ %j1, %byte ]
  %g = phi i64 [ %h, %words ], [ %g1, %byte ]
  %left = icmp slt i64 %j, %n
  br i1 %left, label %byte, label %done
byte:
  %c = add i64 %p, %j
  %b = call i64 @rg_ldb(i64 %c)
  %g1 = call i64 @rg_word_mixed(i64 %g, i64 %b)
  %j1 = add i64 %j, 1
  br label %bytes
done:
  ret i64 %g
}

; What a value with parts puts before them: its kind and place; for a tensor of values the sizes of its axes too.
define internal i64 @rg_head_mixed(i64 %h, i64 %v) {
entry:
  %t = call i64 @rg_tag(i64 %v)
  %ht = call i64 @rg_word_mixed(i64 %h, i64 %t)
  switch i64 %t, label %done [ i64 4, label %ctor
                               i64 5, label %tensor ]
ctor:
  %p = call i64 @rg_ctor_place(i64 %v)
  %hp = call i64 @rg_word_mixed(i64 %ht, i64 %p)
  ret i64 %hp
tensor:
  %hs = call i64 @rg_sizes_mixed(i64 %ht, i64 %v)
  ret i64 %hs
done:
  ret i64 %ht
}

; The sizes of the axes of tensor v in the number h.
define internal i64 @rg_sizes_mixed(i64 %h, i64 %v) alwaysinline {
  %r = call i64 @rg_t_rank(i64 %v)
  %s = call i64 @rg_t_dims(i64 %v)
  %n = shl i64 %r, 3
  %x = call i64 @rg_bytes_mixed(i64 %h, i64 %s, i64 %n)
  ret i64 %x
}

; A value with no parts in the number h: a number past the word and a real by their 64 bits, a text and a tensor of
; numbers by their bytes. A function gives its kind alone: `rg_same` tells one from another.
define internal i64 @rg_leaf_mixed(i64 %h, i64 %v) {
entry:
  %heap = call i1 @rg_is_heap(i64 %v)
  br i1 %heap, label %block, label %word
word:
  %hw = call i64 @rg_word_mixed(i64 %h, i64 %v)
  ret i64 %hw
block:
  %t = call i64 @rg_tag(i64 %v)
  %ht = call i64 @rg_word_mixed(i64 %h, i64 %t)
  switch i64 %t, label %other [ i64 0, label %number
                                i64 1, label %text
                                i64 5, label %tensor ]
number:
  %w = call i64 @rg_w1(i64 %v)
  %hn = call i64 @rg_word_mixed(i64 %ht, i64 %w)
  ret i64 %hn
text:
  %sn = call i64 @rg_slen(i64 %v)
  %sd = call i64 @rg_str_data(i64 %v)
  %hl = call i64 @rg_word_mixed(i64 %ht, i64 %sn)
  %hs = call i64 @rg_bytes_mixed(i64 %hl, i64 %sd, i64 %sn)
  ret i64 %hs
tensor:
  %hd = call i64 @rg_sizes_mixed(i64 %ht, i64 %v)
  %d = call i64 @rg_t_data(i64 %v)
  %n = call i64 @rg_t_len(i64 %v)
  %lg = call i64 @rg_t_lg(i64 %v)
  %nb = shl i64 %n, %lg
  %hx = call i64 @rg_bytes_mixed(i64 %hd, i64 %d, i64 %nb)
  ret i64 %hx
other:
  ret i64 %ht
}
