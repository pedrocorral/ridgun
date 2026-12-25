; ============================================================
; src/main/runtime/core/idem.ll
; The results of `idem ::` functions (FR-COMP-035).
;
; An `idem` function runs its body once for each different arguments; the
; other times it gives the result it had. The compiler writes, for a call:
;     idem_get (args.., f)    -> 0: not there, run the body; else there
;     idem_take ()            -> the result that was there
;     idem_put (result)       -> the result, now kept
; where f is the function value of the body: the results of a function are
; kept under the address of its code, so two copies of one function of the
; source, for two kinds of elements, keep theirs apart (16 R17).
;
; One table holds the results of every idem function of the program: a
; node for each (function, arguments). A node is made by the first call,
; with the state "the body is running"; a second thread that asks for the
; same arguments sleeps at the place of its answer, as one that waits for a
; reply (agents.ll), so the body runs once and the wait takes no processor. Arguments are compared
; by value (`rg_equal`). Results and arguments are kept until the program
; ends.
;
; A node is words: 0 hash, 1 function, 2 number of arguments, 3 result,
; 4 state (0 the body runs, 1 done), 5 the thread slot that runs it plus 1,
; 6 the node this thread was computing before, 7 the place those that wait
; for the answer sleep at (0 while nobody does), 8.. the arguments.
; @implements FR-COMP-035
; ============================================================

declare i64 @rg_alloc(i64)
declare void @rg_free(i64)
declare i64 @rg_ld(i64)
declare void @rg_st(i64, i64)
declare i64 @rg_ldb(i64)
declare i64 @rg_t_data(i64)
declare i64 @rg_t_dims(i64)
declare i64 @rg_t_rank(i64)
declare i64 @rg_t_len(i64)
declare i64 @rg_t_lg(i64)
declare i1 @rg_t_counted(i64)
declare i1 @rg_is_heap(i64)
declare i64 @rg_tag(i64)
declare i64 @rg_w1(i64)
declare i64 @rg_parts_n(i64)
declare i64 @rg_marks(i64)
declare i1 @rg_marked(i64, i64)
declare i64 @rg_part(i64, i64)
declare i64 @rg_ctor_name(i64)
declare i64 @rg_slen(i64)
declare i64 @rg_str_data(i64)
declare i64 @rg_llen(i64)
declare i64 @rg_list_at(i64, i64)
declare i1 @rg_equal(i64, i64)
declare i64 @rg_clone(i64)
declare i64 @rg_slot()
declare void @rg_lock(i64)
declare void @rg_unlock(i64)
declare i64 @rg_reply_made()
declare i64 @rg_reply_put(i64, i64)
declare i64 @rg_reply_taken(i64, i64)
declare i64 @rg_repr_unit()
declare i64 @rg_drop(i64)
declare void @rg_fatal(ptr, i64)
declare void @rg_fill(i64, i8, i64)

@rg_idem_lock = internal global i32 0
@rg_idem_tab = internal global i64 0
@rg_idem_cap = internal global i64 0
@rg_idem_count = internal global i64 0
declare ptr @rg_rec_idem_pending(i64)
declare ptr @rg_rec_idem_hit(i64)
@rg_msg_idem_self = private constant [68 x i8] c"an idem function calls itself with the same arguments: it never ends"

; ── A number for a value: equal values give the same number ──

define internal i64 @rg_idem_mix(i64 %h, i64 %x) alwaysinline {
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
  %h1 = call i64 @rg_idem_mix(i64 %h, i64 %w)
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
  %g1 = call i64 @rg_idem_mix(i64 %g, i64 %b)
  %j1 = add i64 %j, 1
  br label %bytes
done:
  ret i64 %g
}

; A real as a number read whole: 0.0 and -0.0 are equal, so they give the same number.
define internal i64 @rg_idem_real(i64 %h, i64 %bits) {
  %x = bitcast i64 %bits to double
  %z = fcmp oeq double %x, 0.0
  %w = select i1 %z, i64 0, i64 %bits
  %r = call i64 @rg_idem_mix(i64 %h, i64 %w)
  ret i64 %r
}

; The parts of a tuple or a constructor value, each a value or a real.
define internal i64 @rg_idem_parts(i64 %h0, i64 %o) {
entry:
  %n = call i64 @rg_parts_n(i64 %o)
  %marks = call i64 @rg_marks(i64 %o)
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %next ]
  %h = phi i64 [ %h0, %entry ], [ %h1, %next ]
  %more = icmp ult i64 %i, %n
  br i1 %more, label %body, label %done
body:
  %v = call i64 @rg_part(i64 %o, i64 %i)
  %real = call i1 @rg_marked(i64 %marks, i64 %i)
  br i1 %real, label %bits, label %value
bits:
  %hr = call i64 @rg_idem_real(i64 %h, i64 %v)
  br label %next
value:
  %hv = call i64 @rg_idem_val(i64 %v)
  %hm = call i64 @rg_idem_mix(i64 %h, i64 %hv)
  br label %next
next:
  %h1 = phi i64 [ %hr, %bits ], [ %hm, %value ]
  %i1 = add i64 %i, 1
  br label %loop
done:
  ret i64 %h
}

; The number of tensor t from h0: its sizes, then its elements, the bytes of numbers (what
; `rg_t_equal` compares) or each value as `rg_idem_val` reads it.
define internal i64 @rg_idem_tensor(i64 %h0, i64 %t) {
entry:
  %r = call i64 @rg_t_rank(i64 %t)
  %s = call i64 @rg_t_dims(i64 %t)
  %sb = shl i64 %r, 3
  %hs = call i64 @rg_bytes_mixed(i64 %h0, i64 %s, i64 %sb)
  %d = call i64 @rg_t_data(i64 %t)
  %n = call i64 @rg_t_len(i64 %t)
  %held = call i1 @rg_t_counted(i64 %t)
  br i1 %held, label %loop, label %words
words:
  %lg = call i64 @rg_t_lg(i64 %t)
  %nb = shl i64 %n, %lg
  %hw = call i64 @rg_bytes_mixed(i64 %hs, i64 %d, i64 %nb)
  ret i64 %hw
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %body ]
  %h = phi i64 [ %hs, %entry ], [ %h1, %body ]
  %more = icmp slt i64 %i, %n
  br i1 %more, label %body, label %done
body:
  %off = shl i64 %i, 3
  %ea = add i64 %d, %off
  %e = call i64 @rg_ld(i64 %ea)
  %he = call i64 @rg_idem_val(i64 %e)
  %h1 = call i64 @rg_idem_mix(i64 %h, i64 %he)
  %i1 = add i64 %i, 1
  br label %loop
done:
  ret i64 %h
}

; Numbers, texts, lists, tuples, tensors and values of a type are read whole.
; Anything else gives one number for all: it is still compared by value.
define i64 @rg_idem_val(i64 %v) {
entry:
  %heap = call i1 @rg_is_heap(i64 %v)
  br i1 %heap, label %obj, label %word
word:
  %hw = call i64 @rg_idem_mix(i64 1469598103934665603, i64 %v)
  ret i64 %hw
obj:
  %t = call i64 @rg_tag(i64 %v)
  %h0 = call i64 @rg_idem_mix(i64 1469598103934665603, i64 %t)
  switch i64 %t, label %other [ i64 0, label %num
                               i64 1, label %str
                               i64 2, label %list
                               i64 3, label %tuple
                               i64 4, label %adt
                               i64 5, label %tensor ]
tensor:
  %hx5 = call i64 @rg_idem_tensor(i64 %h0, i64 %v)
  ret i64 %hx5
num:
  %w0 = call i64 @rg_ld(i64 %v)
  %w1 = call i64 @rg_w1(i64 %v)
  %isreal = icmp eq i64 %w0, 0
  br i1 %isreal, label %real, label %whole
real:
  %hx = call i64 @rg_idem_real(i64 %h0, i64 %w1)
  ret i64 %hx
whole:
  %hn = call i64 @rg_idem_mix(i64 %h0, i64 %w1)
  ret i64 %hn
str:
  %sl = call i64 @rg_slen(i64 %v)
  %sd = call i64 @rg_str_data(i64 %v)
  %hs = call i64 @rg_bytes_mixed(i64 %h0, i64 %sd, i64 %sl)
  ret i64 %hs
list:
  %ln = call i64 @rg_llen(i64 %v)
  br label %lloop
lloop:
  %i = phi i64 [ 0, %list ], [ %i1, %lbody ]
  %hl = phi i64 [ %h0, %list ], [ %hl1, %lbody ]
  %lmore = icmp slt i64 %i, %ln
  br i1 %lmore, label %lbody, label %ldone
lbody:
  %ea = call i64 @rg_list_at(i64 %v, i64 %i)
  %ev = call i64 @rg_ld(i64 %ea)
  %he = call i64 @rg_idem_val(i64 %ev)
  %hl1 = call i64 @rg_idem_mix(i64 %hl, i64 %he)
  %i1 = add i64 %i, 1
  br label %lloop
ldone:
  ret i64 %hl
tuple:
  %hdr = call i64 @rg_ld(i64 %v)
  %hth = call i64 @rg_idem_mix(i64 %h0, i64 %hdr)
  %ht = call i64 @rg_idem_parts(i64 %hth, i64 %v)
  ret i64 %ht
adt:
  %nt = call i64 @rg_ctor_name(i64 %v)
  %nl = call i64 @rg_slen(i64 %nt)
  %nd = call i64 @rg_str_data(i64 %nt)
  %ha = call i64 @rg_bytes_mixed(i64 %h0, i64 %nd, i64 %nl)
  %hf = call i64 @rg_idem_parts(i64 %ha, i64 %v)
  ret i64 %hf
other:
  ret i64 %h0
}

; The number of a call: the function and its n arguments at slots.
define internal i64 @rg_idem_key(i64 %id, i64 %slots, i64 %n) {
entry:
  %h0 = call i64 @rg_idem_mix(i64 1469598103934665603, i64 %id)
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %body ]
  %h = phi i64 [ %h0, %entry ], [ %h1, %body ]
  %more = icmp slt i64 %i, %n
  br i1 %more, label %body, label %done
body:
  %off = shl i64 %i, 3
  %a = add i64 %slots, %off
  %v = call i64 @rg_ld(i64 %a)
  %hv = call i64 @rg_idem_val(i64 %v)
  %h1 = call i64 @rg_idem_mix(i64 %h, i64 %hv)
  %i1 = add i64 %i, 1
  br label %loop
done:
  ret i64 %h
}

; ── The table ────────────────────────────────────────────────

define internal i64 @rg_idem_word(i64 %node, i64 %i) alwaysinline {
  %off = shl i64 %i, 3
  %a = add i64 %node, %off
  %v = call i64 @rg_ld(i64 %a)
  ret i64 %v
}

define internal void @rg_idem_set(i64 %node, i64 %i, i64 %v) alwaysinline {
  %off = shl i64 %i, 3
  %a = add i64 %node, %off
  call void @rg_st(i64 %a, i64 %v)
  ret void
}

; 1 when the node is the call (id, the n arguments at slots).
define internal i1 @rg_idem_is(i64 %node, i64 %hash, i64 %id, i64 %slots, i64 %n) {
entry:
  %nh = call i64 @rg_idem_word(i64 %node, i64 0)
  %ni = call i64 @rg_idem_word(i64 %node, i64 1)
  %nn = call i64 @rg_idem_word(i64 %node, i64 2)
  %e1 = icmp eq i64 %nh, %hash
  %e2 = icmp eq i64 %ni, %id
  %e3 = icmp eq i64 %nn, %n
  %e12 = and i1 %e1, %e2
  %e = and i1 %e12, %e3
  br i1 %e, label %loop, label %no
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %same ]
  %more = icmp slt i64 %i, %n
  br i1 %more, label %body, label %yes
body:
  %ki = add i64 %i, 8
  %k = call i64 @rg_idem_word(i64 %node, i64 %ki)
  %off = shl i64 %i, 3
  %a = add i64 %slots, %off
  %v = call i64 @rg_ld(i64 %a)
  %eq = call i1 @rg_equal(i64 %k, i64 %v)
  br i1 %eq, label %same, label %no
same:
  %i1 = add i64 %i, 1
  br label %loop
yes:
  ret i1 true
no:
  ret i1 false
}

; The node of the call, or 0. The lock is held.
define internal i64 @rg_idem_find(i64 %hash, i64 %id, i64 %slots, i64 %n) {
entry:
  %cap = load i64, ptr @rg_idem_cap, align 8
  %none = icmp eq i64 %cap, 0
  br i1 %none, label %miss, label %start
start:
  %tab = load i64, ptr @rg_idem_tab, align 8
  %mask = sub i64 %cap, 1
  %at0 = and i64 %hash, %mask
  br label %probe
probe:
  %at = phi i64 [ %at0, %start ], [ %at1, %next ]
  %off = shl i64 %at, 3
  %a = add i64 %tab, %off
  %node = call i64 @rg_ld(i64 %a)
  %empty = icmp eq i64 %node, 0
  br i1 %empty, label %miss, label %look
look:
  %is = call i1 @rg_idem_is(i64 %node, i64 %hash, i64 %id, i64 %slots, i64 %n)
  br i1 %is, label %hit, label %next
next:
  %at2 = add i64 %at, 1
  %at1 = and i64 %at2, %mask
  br label %probe
hit:
  ret i64 %node
miss:
  ret i64 0
}

; Puts a node in the table at tab of cap places (a place is free: the table is never full).
define internal void @rg_idem_place(i64 %tab, i64 %cap, i64 %node) {
entry:
  %hash = call i64 @rg_idem_word(i64 %node, i64 0)
  %mask = sub i64 %cap, 1
  %at0 = and i64 %hash, %mask
  br label %probe
probe:
  %at = phi i64 [ %at0, %entry ], [ %at1, %next ]
  %off = shl i64 %at, 3
  %a = add i64 %tab, %off
  %cur = call i64 @rg_ld(i64 %a)
  %free = icmp eq i64 %cur, 0
  br i1 %free, label %put, label %next
next:
  %at2 = add i64 %at, 1
  %at1 = and i64 %at2, %mask
  br label %probe
put:
  call void @rg_st(i64 %a, i64 %node)
  ret void
}

; Room for one node more: the table is at most half full. The lock is held.
define internal void @rg_idem_room() {
entry:
  %cap = load i64, ptr @rg_idem_cap, align 8
  %count = load i64, ptr @rg_idem_count, align 8
  %twice = shl i64 %count, 1
  %tight = icmp uge i64 %twice, %cap
  br i1 %tight, label %grow, label %done
grow:
  %dbl = shl i64 %cap, 1
  %first = icmp eq i64 %cap, 0
  %ncap = select i1 %first, i64 64, i64 %dbl
  %bytes = shl i64 %ncap, 3
  %ntab = call i64 @rg_alloc(i64 %bytes)
  call void @rg_fill(i64 %ntab, i8 0, i64 %bytes)
  %tab = load i64, ptr @rg_idem_tab, align 8
  br label %loop
loop:
  %i = phi i64 [ 0, %grow ], [ %i1, %step ]
  %more = icmp ult i64 %i, %cap
  br i1 %more, label %body, label %swap
body:
  %off = shl i64 %i, 3
  %a = add i64 %tab, %off
  %node = call i64 @rg_ld(i64 %a)
  %has = icmp ne i64 %node, 0
  br i1 %has, label %move, label %step
move:
  call void @rg_idem_place(i64 %ntab, i64 %ncap, i64 %node)
  br label %step
step:
  %i1 = add i64 %i, 1
  br label %loop
swap:
  store i64 %ntab, ptr @rg_idem_tab, align 8
  store i64 %ncap, ptr @rg_idem_cap, align 8
  br i1 %first, label %done, label %freeold
freeold:
  call void @rg_free(i64 %tab)
  br label %done
done:
  ret void
}

; ── The three steps of a call ────────────────────────────────

; lookup (slots, n, id): the n arguments are at slots (borrowed). 1 when the result is there
; (it is kept for `take`); 0 when the body must run, after which `keep` is called.
define i64 @rg_idem_lookup(i64 %slots, i64 %n, i64 %id) {
entry:
  %hash = call i64 @rg_idem_key(i64 %id, i64 %slots, i64 %n)
  %me0 = call i64 @rg_slot()
  %me = add i64 %me0, 1
  %lock = ptrtoint ptr @rg_idem_lock to i64
  br label %try
try:
  call void @rg_lock(i64 %lock)
  %node = call i64 @rg_idem_find(i64 %hash, i64 %id, i64 %slots, i64 %n)
  %found = icmp ne i64 %node, 0
  br i1 %found, label %have, label %make
have:
  %state = call i64 @rg_idem_word(i64 %node, i64 4)
  %done = icmp ne i64 %state, 0
  br i1 %done, label %hit, label %running
hit:
  %val = call i64 @rg_idem_word(i64 %node, i64 3)
  %own = call i64 @rg_clone(i64 %val)
  call void @rg_unlock(i64 %lock)
  %hp = call ptr @rg_rec_idem_hit(i64 %me0)
  store i64 %own, ptr %hp, align 8
  ret i64 1
running:
  %owner = call i64 @rg_idem_word(i64 %node, i64 5)
  %mine = icmp eq i64 %owner, %me
  br i1 %mine, label %self, label %wait
self:
  call void @rg_unlock(i64 %lock)
  call void @rg_fatal(ptr @rg_msg_idem_self, i64 68)
  unreachable
wait:
  %p0 = call i64 @rg_idem_word(i64 %node, i64 7)
  %alone = icmp eq i64 %p0, 0
  br i1 %alone, label %opened, label %asleep
opened:
  %p1 = call i64 @rg_reply_made()
  call void @rg_idem_set(i64 %node, i64 7, i64 %p1)
  br label %asleep
asleep:
  %place = phi i64 [ %p0, %wait ], [ %p1, %opened ]
  %held = call i64 @rg_clone(i64 %place)
  call void @rg_unlock(i64 %lock)
  ; the place is answered when the body ends, and never closed, so no text of a place closed is given
  %told = call i64 @rg_reply_taken(i64 %held, i64 0)
  %dh = call i64 @rg_drop(i64 %held)
  br label %try
make:
  call void @rg_idem_room()
  %words = add i64 %n, 8
  %bytes = shl i64 %words, 3
  %new = call i64 @rg_alloc(i64 %bytes)
  call void @rg_idem_set(i64 %new, i64 0, i64 %hash)
  call void @rg_idem_set(i64 %new, i64 1, i64 %id)
  call void @rg_idem_set(i64 %new, i64 2, i64 %n)
  call void @rg_idem_set(i64 %new, i64 3, i64 0)
  call void @rg_idem_set(i64 %new, i64 4, i64 0)
  call void @rg_idem_set(i64 %new, i64 5, i64 %me)
  %pp = call ptr @rg_rec_idem_pending(i64 %me0)
  %prev = load i64, ptr %pp, align 8
  call void @rg_idem_set(i64 %new, i64 6, i64 %prev)
  call void @rg_idem_set(i64 %new, i64 7, i64 0)
  store i64 %new, ptr %pp, align 8
  br label %keys
keys:
  %i = phi i64 [ 0, %make ], [ %i1, %key ]
  %more = icmp slt i64 %i, %n
  br i1 %more, label %key, label %placed
key:
  %off = shl i64 %i, 3
  %a = add i64 %slots, %off
  %v = call i64 @rg_ld(i64 %a)
  %c = call i64 @rg_clone(i64 %v)
  %ki = add i64 %i, 8
  call void @rg_idem_set(i64 %new, i64 %ki, i64 %c)
  %i1 = add i64 %i, 1
  br label %keys
placed:
  %tab = load i64, ptr @rg_idem_tab, align 8
  %cap = load i64, ptr @rg_idem_cap, align 8
  call void @rg_idem_place(i64 %tab, i64 %cap, i64 %new)
  %count = load i64, ptr @rg_idem_count, align 8
  %count1 = add i64 %count, 1
  store i64 %count1, ptr @rg_idem_count, align 8
  call void @rg_unlock(i64 %lock)
  ret i64 0
}

; hit (): the result `lookup` found, given to the caller.
define i64 @rg_idem_hit_value() {
  %me = call i64 @rg_slot()
  %hp = call ptr @rg_rec_idem_hit(i64 %me)
  %v = load i64, ptr %hp, align 8
  store i64 0, ptr %hp, align 8
  ret i64 %v
}

; keep (result): the body gave its result (borrowed); the table keeps it with a holder of its own.
define i64 @rg_idem_keep(i64 %result) {
entry:
  %me = call i64 @rg_slot()
  %pp = call ptr @rg_rec_idem_pending(i64 %me)
  %node = load i64, ptr %pp, align 8
  %prev = call i64 @rg_idem_word(i64 %node, i64 6)
  store i64 %prev, ptr %pp, align 8
  %keep = call i64 @rg_clone(i64 %result)
  %lock = ptrtoint ptr @rg_idem_lock to i64
  call void @rg_lock(i64 %lock)
  call void @rg_idem_set(i64 %node, i64 3, i64 %keep)
  call void @rg_idem_set(i64 %node, i64 4, i64 1)
  %place = call i64 @rg_idem_word(i64 %node, i64 7)
  call void @rg_idem_set(i64 %node, i64 7, i64 0)
  call void @rg_unlock(i64 %lock)
  %waited = icmp ne i64 %place, 0
  br i1 %waited, label %tell, label %done
tell:
  %unit = call i64 @rg_repr_unit()
  %put = call i64 @rg_reply_put(i64 %unit, i64 %place)
  %dp = call i64 @rg_drop(i64 %place)
  br label %done
done:
  ret i64 %result
}

; Every answer kept, and the arguments it is kept under, let go, and the table with them. No body runs and nothing will ask.
; A program that kept no answer made no table.
define void @rg_idem_let_go() {
entry:
  %tab = load i64, ptr @rg_idem_tab, align 8
  %made = icmp ne i64 %tab, 0
  br i1 %made, label %table, label %none
table:
  %cap = load i64, ptr @rg_idem_cap, align 8
  store i64 0, ptr @rg_idem_tab, align 8
  store i64 0, ptr @rg_idem_cap, align 8
  store i64 0, ptr @rg_idem_count, align 8
  br label %loop
loop:
  %i = phi i64 [ 0, %table ], [ %i1, %next ]
  %more = icmp ult i64 %i, %cap
  br i1 %more, label %body, label %done
body:
  %off = shl i64 %i, 3
  %a = add i64 %tab, %off
  %node = call i64 @rg_ld(i64 %a)
  %has = icmp ne i64 %node, 0
  br i1 %has, label %kept, label %next
kept:
  %n = call i64 @rg_idem_word(i64 %node, i64 2)
  %last = add i64 %n, 8
  %v = call i64 @rg_idem_word(i64 %node, i64 3)
  %dv = call i64 @rg_drop(i64 %v)
  br label %args
args:
  %k = phi i64 [ 8, %kept ], [ %k1, %arg ]
  %some = icmp slt i64 %k, %last
  br i1 %some, label %arg, label %gone
arg:
  %w = call i64 @rg_idem_word(i64 %node, i64 %k)
  %dw = call i64 @rg_drop(i64 %w)
  %k1 = add i64 %k, 1
  br label %args
gone:
  call void @rg_free(i64 %node)
  br label %next
next:
  %i1 = add i64 %i, 1
  br label %loop
done:
  call void @rg_free(i64 %tab)
  ret void
none:
  ret void
}
