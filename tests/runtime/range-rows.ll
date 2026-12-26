; ============================================================
; tests/runtime/range-rows.ll
; What the rows of the registry say of a range of items (`RangeFact`, common/builtins; design 16 R21), asked of the
; functions of the runtime themselves: the compiler believes these six facts, and no walk of a program can see them.
;   R1 half way: the number given is not under the first nor past the second, and is the first only when the two are one or
;      follow each other; the middle of the two, rounded down, for numbers of any size, under 0 too
;   R2 offer: a function offered runs once, whoever runs it: 4 000 pieces, 32 on offer at a time
;   R3 finish: when it returns, the piece has ended: its last write is there, and nothing of it comes later
;   R4 page opened: every byte of a block whose places are set is as it was, each page opened again and again, alone
;      and while another thread writes that same page; and on a block not set, which stays so
;   R5 block made: it has as many places as asked, is held once and begins where its vector does; nothing is let go when its
;      places are written, on memory where other values lay, and it goes with what they hold
;   R6 block as list: the list given is the block, held once more
;   R7 the end of a list whose items were taken, for each place its vector may keep before it: those before go, those taken stay
;   R8 list owned: said of a list one holder has, with a vector of its own; not when either has another holder, nor of one that begins past the
;      first place of its vector when that is asked
; R2, R3 and the second part of R4 ask for a second thread: on a target that has none, or with one processor, a line says they were
; not asked. Run: sh tests/runtime/run-range-rows.sh
; ============================================================

declare i64 @rg_half_way(i64, i64)
declare i64 @rg_offer(i64)
declare i64 @rg_finish(i64)
declare i64 @rg_pages_spanned(i64)
declare i64 @rg_page_opened(i64, i64)
declare i64 @rg_block_made(i64)
declare void @rg_st(i64, i64)
declare i64 @rg_block_as_list(i64)
declare i64 @rg_list_owned(i64, i64)
declare i64 @rg_list_ended(i64, i64)
declare i64 @rg_list_rest(i64)
declare i64 @rg_repr_true()
declare i64 @rg_list_at(i64, i64)
declare i64 @rg_llen(i64)
declare i64 @rg_box_int(i64)
declare i64 @rg_int_of(i64)
declare i64 @rg_obj(i64, i64, i64)
declare i64 @rg_rc(i64)
declare i64 @rg_value_inc(i64)
declare i64 @rg_value_dec(i64)
declare i64 @rg_w1(i64)
declare i64 @rg_w2(i64)
declare i64 @rg_block(i64)
declare i64 @rg_header(i64, i64, i64)
declare i64 @rg_part(i64, i64)
declare i64 @rg_live_total()
declare void @rg_work_settle()
declare i64 @__rg_pal_processors()
declare i1 @__rg_pal_has_threads()
declare i64 @__rg_pal_page_bytes()
declare void @__rg_pal_yield()
declare i64 @__rg_pal_write(i64, i64, i64)
declare void @__rg_pal_exit(i64)

@msg_ok = private constant [4 x i8] c"ok R"
@msg_fail = private constant [8 x i8] c"FAILED R"
@msg_not = private constant [11 x i8] c"not asked R"
@msg_all = private constant [11 x i8] c"all passed\0A"

; Pairs of numbers, the first never the greater: one number, two that follow each other, about 0, and past 63 bits.
@pairs = private constant [13 x [2 x i64]] [
  [2 x i64] [i64 0, i64 0], [2 x i64] [i64 7, i64 7], [2 x i64] [i64 0, i64 1], [2 x i64] [i64 7, i64 8], [2 x i64] [i64 0, i64 1000001],
  [2 x i64] [i64 -8, i64 -7], [2 x i64] [i64 -9, i64 4], [2 x i64] [i64 4611686018427387903, i64 4611686018427387904],
  [2 x i64] [i64 4611686018427387904, i64 9223372036854775807], [2 x i64] [i64 9223372036854775806, i64 9223372036854775807],
  [2 x i64] [i64 -9223372036854775808, i64 -9223372036854775807], [2 x i64] [i64 -9223372036854775808, i64 9223372036854775807],
  [2 x i64] [i64 -4611686018427387905, i64 -4611686018427387904]]

; What the pieces write: how many times each ran, and how far it has come.
@ran = internal global [32 x i64] zeroinitializer
@come = internal global [32 x i64] zeroinitializer
; The thread that writes: whether it has begun, whether it is to end, and the rounds it did.
@begun = internal global i64 0
@over = internal global i64 0
@rounds = internal global i64 0

define internal void @say(ptr %m, i64 %len, i64 %n) {
  %b = alloca [2 x i8], align 1
  %d = add i64 %n, 48
  %d8 = trunc i64 %d to i8
  store i8 %d8, ptr %b, align 1
  %nl = getelementptr inbounds [2 x i8], ptr %b, i64 0, i64 1
  store i8 10, ptr %nl, align 1
  %ma = ptrtoint ptr %m to i64
  %w1 = call i64 @__rg_pal_write(i64 1, i64 %ma, i64 %len)
  %ba = ptrtoint ptr %b to i64
  %w2 = call i64 @__rg_pal_write(i64 1, i64 %ba, i64 2)
  ret void
}

; Says "ok R<n>", or "FAILED R<n>" and ends the run with status 1.
define internal void @report(i1 %ok, i64 %n) {
  br i1 %ok, label %good, label %bad
good:
  call void @say(ptr @msg_ok, i64 4, i64 %n)
  ret void
bad:
  call void @say(ptr @msg_fail, i64 8, i64 %n)
  call void @__rg_pal_exit(i64 1)
  unreachable
}

; Whether a second thread can run beside this one.
define internal i1 @two_run() {
entry:
  %has = call i1 @__rg_pal_has_threads()
  br i1 %has, label %count, label %none
count:
  %n = call i64 @__rg_pal_processors()
  %two = icmp sgt i64 %n, 1
  ret i1 %two
none:
  ret i1 false
}

; A function value of no parameter whose code is `code` and that captured the number i.
define internal i64 @piece(i64 %code, i64 %i) {
  %o = call i64 @rg_block(i64 3)
  %h = call i64 @rg_header(i64 6, i64 1, i64 0)
  %p = inttoptr i64 %o to ptr
  store i64 %h, ptr %p, align 8
  %c = getelementptr inbounds i64, ptr %p, i64 1
  store i64 %code, ptr %c, align 8
  %iv = call i64 @rg_box_int(i64 %i)
  %xp = getelementptr inbounds i64, ptr %p, i64 2
  store i64 %iv, ptr %xp, align 8
  ret i64 %o
}

; ── R1 ──────────────────────────────────────────────
define internal i1 @r1() {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %fine ]
  %more = icmp slt i64 %i, 13
  br i1 %more, label %body, label %good
body:
  %lp = getelementptr inbounds [13 x [2 x i64]], ptr @pairs, i64 0, i64 %i, i64 0
  %hp = getelementptr inbounds [13 x [2 x i64]], ptr @pairs, i64 0, i64 %i, i64 1
  %lo = load i64, ptr %lp, align 8
  %hi = load i64, ptr %hp, align 8
  %lv = call i64 @rg_box_int(i64 %lo)
  %hv = call i64 @rg_box_int(i64 %hi)
  %mv = call i64 @rg_half_way(i64 %lv, i64 %hv)
  %m = call i64 @rg_int_of(i64 %mv)
  %dl = call i64 @rg_value_dec(i64 %lv)
  %dh = call i64 @rg_value_dec(i64 %hv)
  %dm = call i64 @rg_value_dec(i64 %mv)
  ; what lies between the two, counted from the first: a word of no sign holds it
  %far = sub i64 %hi, %lo
  %from = sub i64 %m, %lo
  %half = lshr i64 %far, 1
  %middle = icmp eq i64 %from, %half
  br i1 %middle, label %fine, label %bad
fine:
  %i1 = add i64 %i, 1
  br label %loop
good:
  ret i1 true
bad:
  ret i1 false
}

; ── R2 and R3 ───────────────────────────────────────
; The piece i: it counts that it ran, then comes to 200 a number at a time, for the thread that finishes it to see it on its way.
define tailcc i64 @piece_runs(i64 %f) {
entry:
  %iv = call i64 @rg_part(i64 %f, i64 0)
  %i = call i64 @rg_int_of(i64 %iv)
  %rp = getelementptr inbounds [32 x i64], ptr @ran, i64 0, i64 %i
  %o = atomicrmw add ptr %rp, i64 1 monotonic
  %cp = getelementptr inbounds [32 x i64], ptr @come, i64 0, i64 %i
  br label %loop
loop:
  %n = phi i64 [ 1, %entry ], [ %n1, %loop ]
  store volatile i64 %n, ptr %cp, align 8
  %n1 = add i64 %n, 1
  %more = icmp sle i64 %n1, 200
  br i1 %more, label %loop, label %done
done:
  ret i64 0
}

; 125 rounds of 32 pieces offered, then finished, the newest first; 0 when each ran once and had ended, 2 when one ran otherwise than once, 3
; when one had not ended.
define internal i64 @pieces_run() {
entry:
  %hs = alloca [32 x i64], align 8
  br label %round
round:
  %r = phi i64 [ 0, %entry ], [ %r1, %next ]
  %rm = icmp slt i64 %r, 125
  br i1 %rm, label %offers, label %good
offers:
  %i = phi i64 [ 0, %round ], [ %i1, %offered ]
  %im = icmp slt i64 %i, 32
  br i1 %im, label %offered, label %ends
offered:
  %rp = getelementptr inbounds [32 x i64], ptr @ran, i64 0, i64 %i
  store atomic i64 0, ptr %rp monotonic, align 8
  %cp = getelementptr inbounds [32 x i64], ptr @come, i64 0, i64 %i
  store volatile i64 0, ptr %cp, align 8
  %f = call i64 @piece(i64 ptrtoint (ptr @piece_runs to i64), i64 %i)
  %h = call i64 @rg_offer(i64 %f)
  %df = call i64 @rg_value_dec(i64 %f)
  %hp = getelementptr inbounds [32 x i64], ptr %hs, i64 0, i64 %i
  store i64 %h, ptr %hp, align 8
  %i1 = add i64 %i, 1
  br label %offers
ends:
  %j = phi i64 [ 31, %offers ], [ %j1, %ended ]
  %jm = icmp sge i64 %j, 0
  br i1 %jm, label %end, label %looks
end:
  %ep = getelementptr inbounds [32 x i64], ptr %hs, i64 0, i64 %j
  %e = load i64, ptr %ep, align 8
  %u = call i64 @rg_finish(i64 %e)
  %du = call i64 @rg_value_dec(i64 %u)
  %de = call i64 @rg_value_dec(i64 %e)
  %gp = getelementptr inbounds [32 x i64], ptr @come, i64 0, i64 %j
  %g = load volatile i64, ptr %gp, align 8
  %there = icmp eq i64 %g, 200
  store volatile i64 0, ptr %gp, align 8
  br i1 %there, label %ended, label %early
ended:
  %j1 = sub i64 %j, 1
  br label %ends
early:
  ret i64 3
looks:
  ; every piece has ended: none writes where 0 was put, and none ran again
  %k = phi i64 [ 0, %ends ], [ %k1, %quiet ]
  %km = icmp slt i64 %k, 32
  br i1 %km, label %look, label %next
look:
  %qp = getelementptr inbounds [32 x i64], ptr @come, i64 0, i64 %k
  %q = load volatile i64, ptr %qp, align 8
  %still = icmp eq i64 %q, 0
  br i1 %still, label %counted, label %early
counted:
  %np = getelementptr inbounds [32 x i64], ptr @ran, i64 0, i64 %k
  %n = load atomic i64, ptr %np monotonic, align 8
  %one = icmp eq i64 %n, 1
  br i1 %one, label %quiet, label %twice
quiet:
  %k1 = add i64 %k, 1
  br label %looks
twice:
  ret i64 2
next:
  %r1 = add i64 %r, 1
  br label %round
good:
  ret i64 0
}

; ── R4 ──────────────────────────────────────────────
; The word of place i in round r: no byte of it is 0, and its lowest bit is 1, so it is a number and nothing to let go.
define internal i64 @pattern(i64 %i, i64 %r) {
  %a = mul i64 %i, 31
  %b = add i64 %a, %r
  %c = and i64 %b, 63
  %d = shl i64 %c, 1
  %e = or i64 %d, 129
  %w = mul i64 %e, 72340172838076673
  ret i64 %w
}

; The places of block v from `from` to `to`, every `by`, written as in round r.
define internal void @written(i64 %v, i64 %from, i64 %to, i64 %by, i64 %r) {
entry:
  br label %loop
loop:
  %i = phi i64 [ %from, %entry ], [ %i1, %body ]
  %more = icmp slt i64 %i, %to
  br i1 %more, label %body, label %done
body:
  %w = call i64 @pattern(i64 %i, i64 %r)
  %a = call i64 @rg_list_at(i64 %v, i64 %i)
  %p = inttoptr i64 %a to ptr
  store volatile i64 %w, ptr %p, align 8
  %i1 = add i64 %i, %by
  br label %loop
done:
  ret void
}

; Whether those places are as round r left them.
define internal i1 @stand(i64 %v, i64 %from, i64 %to, i64 %by, i64 %r) {
entry:
  br label %loop
loop:
  %i = phi i64 [ %from, %entry ], [ %i1, %same ]
  %more = icmp slt i64 %i, %to
  br i1 %more, label %body, label %good
body:
  %w = call i64 @pattern(i64 %i, i64 %r)
  %a = call i64 @rg_list_at(i64 %v, i64 %i)
  %p = inttoptr i64 %a to ptr
  %x = load volatile i64, ptr %p, align 8
  %eq = icmp eq i64 %x, %w
  br i1 %eq, label %same, label %bad
same:
  %i1 = add i64 %i, %by
  br label %loop
good:
  ret i1 true
bad:
  ret i1 false
}

; Every page of v opened, `times` times.
define internal void @opened(i64 %v, i64 %pages, i64 %times) {
entry:
  br label %loop
loop:
  %n = phi i64 [ 0, %entry ], [ %n1, %body ]
  %all = mul i64 %pages, %times
  %more = icmp slt i64 %n, %all
  br i1 %more, label %body, label %done
body:
  %i = urem i64 %n, %pages
  %iv = call i64 @rg_box_int(i64 %i)
  %u = call i64 @rg_page_opened(i64 %v, i64 %iv)
  %n1 = add i64 %n, 1
  br label %loop
done:
  ret void
}

; The other thread: it writes the even places of the block kept in @shared, round after round, until told to end.
@shared = internal global i64 0
@places = internal global i64 0
define tailcc i64 @writer(i64 %f) {
entry:
  %v = load i64, ptr @shared, align 8
  %n = load i64, ptr @places, align 8
  store atomic i64 1, ptr @begun release, align 8
  br label %round
round:
  %r = phi i64 [ 1, %entry ], [ %r1, %round ]
  call void @written(i64 %v, i64 0, i64 %n, i64 2, i64 %r)
  store atomic i64 %r, ptr @rounds release, align 8
  %r1 = add i64 %r, 1
  %o = load atomic i64, ptr @over acquire, align 8
  %go = icmp eq i64 %o, 0
  br i1 %go, label %round, label %done
done:
  ret i64 0
}

; The block has the places of three pages and a half, so it starts within one and ends within another.
define internal i1 @r4(i1 %two) {
entry:
  %pb = call i64 @__rg_pal_page_bytes()
  %half = mul i64 %pb, 7
  %n = lshr i64 %half, 4
  %nv = call i64 @rg_box_int(i64 %n)
  %v = call i64 @rg_block_made(i64 %nv)
  %first = call i64 @rg_list_at(i64 %v, i64 0)
  %next = call i64 @rg_list_at(i64 %v, i64 %n)
  %last = sub i64 %next, 1
  %pf = udiv i64 %first, %pb
  %pl = udiv i64 %last, %pb
  %pd = sub i64 %pl, %pf
  %pages = add i64 %pd, 1
  ; the pages a program is told of: those the block lies in, or none where nobody comes beside
  %sv = call i64 @rg_pages_spanned(i64 %v)
  %s = call i64 @rg_int_of(i64 %sv)
  %threads = call i1 @__rg_pal_has_threads()
  %want = select i1 %threads, i64 %pages, i64 0
  %told = icmp eq i64 %s, %want
  ; places not set, opened first: they hold 0 and hold it after
  call void @unset(i64 %v, i64 %n)
  call void @opened(i64 %v, i64 %pages, i64 2)
  %empty = call i1 @unset_still(i64 %v, i64 %n)
  ; places set, opened alone
  call void @written(i64 %v, i64 0, i64 %n, i64 1, i64 0)
  call void @opened(i64 %v, i64 %pages, i64 3)
  %alone = call i1 @stand(i64 %v, i64 0, i64 %n, i64 1, i64 0)
  %a1 = and i1 %told, %empty
  %a2 = and i1 %a1, %alone
  br i1 %two, label %beside, label %goes
beside:
  store i64 %v, ptr @shared, align 8
  store i64 %n, ptr @places, align 8
  %f = call i64 @piece(i64 ptrtoint (ptr @writer to i64), i64 0)
  %h = call i64 @rg_offer(i64 %f)
  %df = call i64 @rg_value_dec(i64 %f)
  br label %waits
waits:
  ; the piece is taken by a worker: finished here before, it would never end
  %b = load atomic i64, ptr @begun acquire, align 8
  %up = icmp eq i64 %b, 1
  br i1 %up, label %opens, label %yields
yields:
  call void @__rg_pal_yield()
  br label %waits
opens:
  call void @opened(i64 %v, i64 %pages, i64 20000)
  %did = load atomic i64, ptr @rounds acquire, align 8
  %enough = icmp sge i64 %did, 3
  br i1 %enough, label %ends, label %opens
ends:
  store atomic i64 1, ptr @over release, align 8
  %u = call i64 @rg_finish(i64 %h)
  %du = call i64 @rg_value_dec(i64 %u)
  %dh = call i64 @rg_value_dec(i64 %h)
  %rl = load atomic i64, ptr @rounds acquire, align 8
  %even = call i1 @stand(i64 %v, i64 0, i64 %n, i64 2, i64 %rl)
  %odd = call i1 @stand(i64 %v, i64 1, i64 %n, i64 2, i64 0)
  %b1 = and i1 %even, %odd
  %b2 = and i1 %a2, %b1
  br label %goes
goes:
  %ok = phi i1 [ %a2, %entry ], [ %b2, %ends ]
  %dv = call i64 @rg_value_dec(i64 %v)
  ret i1 %ok
}

; The n places of v with nothing in them.
define internal void @unset(i64 %v, i64 %n) {
  %a = call i64 @rg_list_at(i64 %v, i64 0)
  %p = inttoptr i64 %a to ptr
  %b = shl i64 %n, 3
  call void @llvm.memset.p0.i64(ptr align 8 %p, i8 0, i64 %b, i1 false)
  ret void
}
declare void @llvm.memset.p0.i64(ptr, i8, i64, i1)

define internal i1 @unset_still(i64 %v, i64 %n) {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %same ]
  %more = icmp slt i64 %i, %n
  br i1 %more, label %body, label %good
body:
  %a = call i64 @rg_list_at(i64 %v, i64 %i)
  %p = inttoptr i64 %a to ptr
  %x = load volatile i64, ptr %p, align 8
  %eq = icmp eq i64 %x, 0
  br i1 %eq, label %same, label %bad
same:
  %i1 = add i64 %i, 1
  br label %loop
good:
  ret i1 true
bad:
  ret i1 false
}

; ── R5, R6 and R7 ───────────────────────────────────
; A value of its own for place i: a block that holds the number i.
define internal i64 @thing(i64 %i) {
  %iv = call i64 @rg_box_int(i64 %i)
  %o = call i64 @rg_obj(i64 -9223372036854775808, i64 %iv, i64 0)
  ret i64 %o
}

; A block of n places, a thing written in each: one store, as layout writes it for a program (`PutAtPlace`).
define internal i64 @things(i64 %n) {
entry:
  %nv = call i64 @rg_box_int(i64 %n)
  %b = call i64 @rg_block_made(i64 %nv)
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %body ]
  %more = icmp slt i64 %i, %n
  br i1 %more, label %body, label %done
body:
  %t = call i64 @thing(i64 %i)
  %place = call i64 @rg_list_at(i64 %b, i64 %i)
  call void @rg_st(i64 %place, i64 %t)
  %i1 = add i64 %i, 1
  br label %loop
done:
  ret i64 %b
}

; Blocks of 1 to 64 places, each made twice, the second time in memory the first left; every one is let go with what it holds.
define internal i1 @r5() {
entry:
  %live0 = call i64 @rg_live_total()
  br label %loop
loop:
  %n = phi i64 [ 2, %entry ], [ %n1, %fine ]
  %more = icmp slt i64 %n, 130
  br i1 %more, label %body, label %ends
body:
  %size = lshr i64 %n, 1
  %b = call i64 @things(i64 %size)
  %len = call i64 @rg_llen(i64 %b)
  %rc = call i64 @rg_rc(i64 %b)
  %from = call i64 @rg_w2(i64 %b)
  %c1 = icmp eq i64 %len, %size
  %c2 = icmp eq i64 %rc, 1
  %c3 = icmp eq i64 %from, 0
  %c12 = and i1 %c1, %c2
  %c = and i1 %c12, %c3
  %live = call i64 @rg_live_total()
  %grown = sub i64 %live, %live0
  %d = call i64 @rg_value_dec(i64 %b)
  %back = call i64 @rg_live_total()
  %gone = icmp eq i64 %back, %live0
  %held = icmp sgt i64 %grown, %size
  %g = and i1 %gone, %held
  %ok = and i1 %c, %g
  br i1 %ok, label %fine, label %bad
fine:
  %n1 = add i64 %n, 1
  br label %loop
ends:
  ret i1 true
bad:
  ret i1 false
}

define internal i1 @r6() {
  %live0 = call i64 @rg_live_total()
  %b = call i64 @things(i64 9)
  %l = call i64 @rg_block_as_list(i64 %b)
  %same = icmp eq i64 %b, %l
  %rc = call i64 @rg_rc(i64 %b)
  %two = icmp eq i64 %rc, 2
  %d1 = call i64 @rg_value_dec(i64 %b)
  %left = call i64 @rg_rc(i64 %l)
  %one = icmp eq i64 %left, 1
  %d2 = call i64 @rg_value_dec(i64 %l)
  %back = call i64 @rg_live_total()
  %gone = icmp eq i64 %back, %live0
  %a = and i1 %same, %two
  %c = and i1 %a, %one
  %ok = and i1 %c, %gone
  ret i1 %ok
}

; A list that begins at place `from` of its vector of 5 things, whose items were taken, for each place: the ones before go with the list, and those taken are held
; as they were, once, until they are let go here.
define internal i1 @r7() {
entry:
  %kept = alloca [5 x i64], align 8
  %live0 = call i64 @rg_live_total()
  br label %loop
loop:
  %from = phi i64 [ 0, %entry ], [ %from1, %fine ]
  %more = icmp sle i64 %from, 5
  br i1 %more, label %body, label %ends
body:
  %b = call i64 @things(i64 5)
  br label %take
take:
  %i = phi i64 [ 0, %body ], [ %i1, %took ]
  %im = icmp slt i64 %i, 5
  br i1 %im, label %took, label %empties
took:
  %a = call i64 @rg_list_at(i64 %b, i64 %i)
  %p = inttoptr i64 %a to ptr
  %x = load i64, ptr %p, align 8
  %kp = getelementptr inbounds [5 x i64], ptr %kept, i64 0, i64 %i
  store i64 %x, ptr %kp, align 8
  %i1 = add i64 %i, 1
  br label %take
empties:
  %sa = add i64 %b, 16
  %sp = inttoptr i64 %sa to ptr
  store i64 %from, ptr %sp, align 8
  %yes = call i64 @rg_repr_true()
  %u = call i64 @rg_list_ended(i64 %b, i64 %yes)
  %live1 = call i64 @rg_live_total()
  %taken = sub i64 5, %from
  %others = sub i64 %live1, %live0
  %right = icmp eq i64 %taken, %others
  br i1 %right, label %goes, label %bad
goes:
  %j = phi i64 [ %from, %empties ], [ %j1, %whole ]
  %jm = icmp slt i64 %j, 5
  br i1 %jm, label %go, label %counted
go:
  %jp = getelementptr inbounds [5 x i64], ptr %kept, i64 0, i64 %j
  %y = load i64, ptr %jp, align 8
  %held = call i64 @rg_rc(i64 %y)
  %once = icmp eq i64 %held, 1
  %nv = call i64 @rg_w1(i64 %y)
  %n = call i64 @rg_int_of(i64 %nv)
  %itself = icmp eq i64 %n, %j
  %as = and i1 %once, %itself
  %d = call i64 @rg_value_dec(i64 %y)
  br i1 %as, label %whole, label %bad
whole:
  %j1 = add i64 %j, 1
  br label %goes
counted:
  %live2 = call i64 @rg_live_total()
  %none = icmp eq i64 %live2, %live0
  br i1 %none, label %fine, label %bad
fine:
  %from1 = add i64 %from, 1
  br label %loop
ends:
  ret i1 true
bad:
  ret i1 false
}

; What `list owned` says, one bit for each answer True: of the list, of the list as a whole.
define internal i64 @owned(i64 %xs) {
  %yes = call i64 @rg_repr_true()
  %a = call i64 @rg_list_owned(i64 %xs, i64 0)
  %b = call i64 @rg_list_owned(i64 %xs, i64 1)
  %at = icmp eq i64 %a, %yes
  %bt = icmp eq i64 %b, %yes
  %ab = zext i1 %at to i64
  %bb = zext i1 %bt to i64
  %b2 = shl i64 %bb, 1
  %r = or i64 %ab, %b2
  ret i64 %r
}

; A list alone; with a second holder; with its vector held by the list after its first item; that list, alone with the vector; the end of a list that is not owned.
define internal i1 @r8() {
  %live0 = call i64 @rg_live_total()
  %b = call i64 @things(i64 5)
  %one = call i64 @owned(i64 %b)
  %c1 = icmp eq i64 %one, 3
  %i = call i64 @rg_value_inc(i64 %b)
  %two = call i64 @owned(i64 %b)
  %c2 = icmp eq i64 %two, 0
  %e = call i64 @rg_list_ended(i64 %b, i64 0)
  %left = call i64 @rg_rc(i64 %b)
  %c3 = icmp eq i64 %left, 1
  %t = call i64 @rg_list_rest(i64 %b)
  %shared = call i64 @owned(i64 %b)
  %c4 = icmp eq i64 %shared, 0
  %part = call i64 @owned(i64 %t)
  %c5 = icmp eq i64 %part, 0
  %d = call i64 @rg_value_dec(i64 %b)
  %rest = call i64 @owned(i64 %t)
  %c6 = icmp eq i64 %rest, 1
  %g = call i64 @rg_value_dec(i64 %t)
  %back = call i64 @rg_live_total()
  %c7 = icmp eq i64 %back, %live0
  %a1 = and i1 %c1, %c2
  %a2 = and i1 %c3, %c4
  %a3 = and i1 %c5, %c6
  %a4 = and i1 %a1, %a2
  %a5 = and i1 %a3, %c7
  %ok = and i1 %a4, %a5
  ret i1 %ok
}

; ── The program ──────────────────────────────────────────────
define i64 @rg_program_main() {
entry:
  %a = call i1 @r1()
  call void @report(i1 %a, i64 1)
  %two = call i1 @two_run()
  br i1 %two, label %pieces, label %without
pieces:
  %live0 = call i64 @rg_live_total()
  %k = call i64 @pieces_run()
  call void @rg_work_settle()
  %live1 = call i64 @rg_live_total()
  %same = icmp eq i64 %live0, %live1
  %once = icmp ne i64 %k, 2
  %ended = icmp ne i64 %k, 3
  %b = and i1 %once, %same
  call void @report(i1 %b, i64 2)
  call void @report(i1 %ended, i64 3)
  br label %rest
without:
  call void @say(ptr @msg_not, i64 11, i64 2)
  call void @say(ptr @msg_not, i64 11, i64 3)
  br label %rest
rest:
  %d = call i1 @r4(i1 %two)
  call void @report(i1 %d, i64 4)
  %e = call i1 @r5()
  call void @report(i1 %e, i64 5)
  %f = call i1 @r6()
  call void @report(i1 %f, i64 6)
  %g = call i1 @r7()
  call void @report(i1 %g, i64 7)
  %h = call i1 @r8()
  call void @report(i1 %h, i64 8)
  %w = call i64 @__rg_pal_write(i64 1, i64 ptrtoint (ptr @msg_all to i64), i64 11)
  ret i64 0
}
