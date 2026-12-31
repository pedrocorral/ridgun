; ============================================================
; tests/runtime/range-rows.ll
; What the rows of the registry say of a range of items (`RangeFact`, common/builtins; design 16 R21), asked of the
; functions of the runtime themselves: the compiler believes these facts, and no walk of a program can see them.
;   R1 part taken: with nobody beside, the parts of a range given back in the middle now and then are its places in their order, each in one
;      part, none before the first number nor past the second, for ranges of 0 to 4 100 places and numbers under 0; none is left after the last
;   R2 range offered: a function offered with 32 places runs each once, whoever runs it, in 125 ranges, places given back or not
;   R3 range ended: when it returns every place has ended: its last write is there, and nothing of it comes later
;   R4 page opened: every byte of a block whose places are set is as it was, each page opened again and again, alone
;      and while another thread writes that same page; and on a block not set, which stays so
;   R5 block made: it has as many places as asked, is held once and begins where its vector does; nothing is let go when its
;      places are written, on memory where other values lay, and it goes with what they hold
;   R6 block as list: the list given is the block, with the one holder it came with
;   R7 the end of a list whose items were taken, for each place its vector may keep before it: those before go, those taken stay
;   R8 list owned: said of a list one holder has, with a vector of its own; not when either has another holder, nor of one that begins past the
;      first place of its vector when that is asked
; The second part of R4 asks for a second thread: on a target that has none, or with one processor, a line says it was
; not asked, and R2 and R3 are then of one thread. Run: sh tests/runtime/run-range-rows.sh
; ============================================================

declare i64 @rg_range_offered(i64, i64, i64, i64)
declare i64 @rg_part_taken(i64)
declare i64 @rg_repr_part_first_offset()
declare i64 @rg_repr_part_end_offset()
declare i64 @rg_rest_given_back(i64, i64)
declare i64 @rg_range_ended(i64)
declare i64 @rg_repr_false()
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
; What each part asks, said with the value it got and the one it must be when they differ (told.ll).
@why_0 = private constant [64 x i8] c"R1 the first place of a part, and the one after those before it\00"
@why_1 = private constant [48 x i8] c"R1 a part with no place: its first, and its end\00"
@why_2 = private constant [67 x i8] c"R1 a part that goes past the range: its end, and that of the range\00"
@why_3 = private constant [57 x i8] c"R1 the place the parts come to, and the end of the range\00"
@why_4 = private constant [73 x i8] c"R3 how far a place had come when its range had ended, and its last write\00"
@why_5 = private constant [61 x i8] c"R3 what a place wrote after its range had ended, and nothing\00"
@why_6 = private constant [35 x i8] c"R2 the times a place ran, and once\00"
@why_7 = private constant [37 x i8] c"R2 blocks alive after it, and before\00"
@why_8 = private constant [50 x i8] c"R4 what a place holds, and what was written there\00"
@why_9 = private constant [42 x i8] c"R4 what a place nobody wrote holds, and 0\00"
@why_10 = private constant [59 x i8] c"R4 the pages a block is said to span, and those it lies in\00"
@why_11 = private constant [46 x i8] c"R5 the places of a block, and those asked for\00"
@why_12 = private constant [45 x i8] c"R5 the holders of a block just made, and one\00"
@why_13 = private constant [46 x i8] c"R5 the place a block begins at, and the first\00"
@why_14 = private constant [53 x i8] c"R5 blocks alive when a block has gone, and before it\00"
@why_15 = private constant [59 x i8] c"R5 blocks alive for a block and its things, and its places\00"
@why_16 = private constant [33 x i8] c"R6 the block, and the list of it\00"
@why_17 = private constant [36 x i8] c"R6 the holders of the list, and one\00"
@why_18 = private constant [37 x i8] c"R6 blocks alive after it, and before\00"
@why_19 = private constant [57 x i8] c"R7 the things left of a list that ended, and those taken\00"
@why_20 = private constant [41 x i8] c"R7 the holders of a thing taken, and one\00"
@why_21 = private constant [47 x i8] c"R7 the thing at a place, and the one put there\00"
@why_22 = private constant [54 x i8] c"R7 blocks alive when the things have gone, and before\00"
@why_23 = private constant [46 x i8] c"R8 a list alone: what is said of it, and both\00"
@why_24 = private constant [60 x i8] c"R8 a list with two holders: what is said of it, and neither\00"
@why_25 = private constant [35 x i8] c"R8 the holders left of it, and one\00"
@why_26 = private constant [62 x i8] c"R8 a list whose rest is held: what is said of it, and neither\00"
@why_27 = private constant [68 x i8] c"R8 the rest of a list that is held: what is said of it, and neither\00"
@why_28 = private constant [71 x i8] c"R8 the rest alone: what is said of it, and only that it has one holder\00"
@why_29 = private constant [37 x i8] c"R8 blocks alive after it, and before\00"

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

; The word that lies `at` bytes into the value v.
define internal i64 @word_of(i64 %v, i64 %at) {
  %a = add i64 %v, %at
  %p = inttoptr i64 %a to ptr
  %w = load i64, ptr %p, align 8
  ret i64 %w
}

; ── R1 ──────────────────────────────────────────────
; The code of a range nobody else comes to: it is never run.
define tailcc i64 @no_place(i64 %f, i64 %a, i64 %b) {
  call void @report(i1 false, i64 1)
  ret i64 0
}

; The range from %lo of %n places, taken by its thread alone before any worker can: whether its parts are its places, in their order. A part of two places
; or more gives back all but its first when the number of its first is even.
define internal i1 @in_order(i64 %lo, i64 %n) {
entry:
  %f = call i64 @piece(i64 ptrtoint (ptr @no_place to i64), i64 0)
  %hi = add i64 %lo, %n
  %lv = call i64 @rg_box_int(i64 %lo)
  %hv = call i64 @rg_box_int(i64 %hi)
  %no = call i64 @rg_repr_false()
  %r = call i64 @rg_range_offered(i64 %lv, i64 %hv, i64 %no, i64 %f)
  br label %ask
ask:
  %at = phi i64 [ %lo, %entry ], [ %b, %all ], [ %a1, %back ]
  %w = call i64 @rg_part_taken(i64 %r)
  %yes = call i64 @rg_repr_true()
  %some = icmp eq i64 %w, %yes
  br i1 %some, label %part, label %over
part:
  %af = call i64 @rg_repr_part_first_offset()
  %a = call i64 @word_of(i64 %r, i64 %af)
  %be = call i64 @rg_repr_part_end_offset()
  %b = call i64 @word_of(i64 %r, i64 %be)
  %next = call i1 @must(ptr @why_0, i64 %a, i64 %at)
  %is_full = icmp slt i64 %a, %b
  %full = call i1 @holds(i1 %is_full, ptr @why_1, i64 %a, i64 %b)
  %is_in = icmp sle i64 %b, %hi
  %in = call i1 @holds(i1 %is_in, ptr @why_2, i64 %b, i64 %hi)
  %ok1 = and i1 %next, %full
  %ok2 = and i1 %ok1, %in
  br i1 %ok2, label %cut, label %bad
cut:
  %a1 = add i64 %a, 1
  %more = icmp slt i64 %a1, %b
  %odd = and i64 %a, 1
  %even = icmp eq i64 %odd, 0
  %gives = and i1 %more, %even
  br i1 %gives, label %back, label %all
back:
  %a1v = call i64 @rg_box_int(i64 %a1)
  %u = call i64 @rg_rest_given_back(i64 %r, i64 %a1v)
  br label %ask
all:
  br label %ask
over:
  %e = call i64 @rg_range_ended(i64 %r)
  %dr = call i64 @rg_value_dec(i64 %r)
  %whole = call i1 @must(ptr @why_3, i64 %at, i64 %hi)
  ret i1 %whole
bad:
  ret i1 false
}

@starts = private constant [3 x i64] [i64 0, i64 -9, i64 1000001]
@counts = private constant [8 x i64] [i64 0, i64 1, i64 2, i64 3, i64 7, i64 64, i64 1000, i64 4100]
define internal i1 @r1() {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %fine ]
  %more = icmp slt i64 %i, 24
  br i1 %more, label %body, label %good
body:
  %s = urem i64 %i, 3
  %c = udiv i64 %i, 3
  %sp = getelementptr inbounds [3 x i64], ptr @starts, i64 0, i64 %s
  %cp = getelementptr inbounds [8 x i64], ptr @counts, i64 0, i64 %c
  %lo = load i64, ptr %sp, align 8
  %n = load i64, ptr %cp, align 8
  %ok = call i1 @in_order(i64 %lo, i64 %n)
  br i1 %ok, label %fine, label %bad
fine:
  %i1 = add i64 %i, 1
  br label %loop
good:
  ret i1 true
bad:
  ret i1 false
}

; ── R2 and R3 ───────────────────────────────────────
; Place i: it counts that it ran, then comes to 200 a number at a time, for the thread that ends the range to see it on its way.
define internal void @place_run(i64 %i) {
entry:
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
  ret void
}

; The places from one number to another: what a worker that takes some runs. The function value is given to it, and it lets it go (16 R2).
define tailcc i64 @places_run(i64 %f, i64 %av, i64 %bv) {
entry:
  %a = call i64 @rg_int_of(i64 %av)
  %b = call i64 @rg_int_of(i64 %bv)
  br label %loop
loop:
  %i = phi i64 [ %a, %entry ], [ %i1, %body ]
  %more = icmp slt i64 %i, %b
  br i1 %more, label %body, label %done
body:
  call void @place_run(i64 %i)
  %i1 = add i64 %i, 1
  br label %loop
done:
  %gone = call i64 @rg_value_dec(i64 %f)
  ret i64 0
}

; 125 ranges of 32 places, each offered, taken by parts and ended; 0 when each place ran once and had ended, 2 when one ran otherwise than once, 3
; when one had not ended.
define internal i64 @pieces_run() {
entry:
  %f = call i64 @piece(i64 ptrtoint (ptr @places_run to i64), i64 0)
  br label %round
round:
  %r = phi i64 [ 0, %entry ], [ %r1, %next ]
  %rm = icmp slt i64 %r, 125
  br i1 %rm, label %offer, label %good
offer:
  call void @llvm.memset.p0.i64(ptr align 8 @ran, i8 0, i64 256, i1 false)
  %lv = call i64 @rg_box_int(i64 0)
  %hv = call i64 @rg_box_int(i64 32)
  %no = call i64 @rg_repr_false()
  %fg = call i64 @rg_value_inc(i64 %f)
  %h = call i64 @rg_range_offered(i64 %lv, i64 %hv, i64 %no, i64 %f)
  br label %ask
ask:
  %w = call i64 @rg_part_taken(i64 %h)
  %yes = call i64 @rg_repr_true()
  %some = icmp eq i64 %w, %yes
  br i1 %some, label %part, label %end
part:
  %af = call i64 @rg_repr_part_first_offset()
  %a = call i64 @word_of(i64 %h, i64 %af)
  %be = call i64 @rg_repr_part_end_offset()
  %b = call i64 @word_of(i64 %h, i64 %be)
  %a1 = add i64 %a, 1
  %more = icmp slt i64 %a1, %b
  %odd = and i64 %r, 1
  %gives = icmp eq i64 %odd, 1
  %cut = and i1 %more, %gives
  br i1 %cut, label %back, label %all
back:
  %a1v = call i64 @rg_box_int(i64 %a1)
  %u = call i64 @rg_rest_given_back(i64 %h, i64 %a1v)
  call void @place_run(i64 %a)
  br label %ask
all:
  %av = call i64 @rg_box_int(i64 %a)
  %bv = call i64 @rg_box_int(i64 %b)
  %fk = call i64 @rg_value_inc(i64 %f)
  %x = call tailcc i64 @places_run(i64 %f, i64 %av, i64 %bv)
  br label %ask
end:
  %e = call i64 @rg_range_ended(i64 %h)
  %dh = call i64 @rg_value_dec(i64 %h)
  br label %ends
ends:
  %j = phi i64 [ 0, %end ], [ %j1, %ended ]
  %jm = icmp slt i64 %j, 32
  br i1 %jm, label %came, label %looks
came:
  %gp = getelementptr inbounds [32 x i64], ptr @come, i64 0, i64 %j
  %g = load volatile i64, ptr %gp, align 8
  %there = call i1 @must(ptr @why_4, i64 %g, i64 200)
  store volatile i64 0, ptr %gp, align 8
  br i1 %there, label %ended, label %early
ended:
  %j1 = add i64 %j, 1
  br label %ends
early:
  ret i64 3
looks:
  ; every place has ended: none writes where 0 was put, and none ran again
  %k = phi i64 [ 0, %ends ], [ %k1, %quiet ]
  %km = icmp slt i64 %k, 32
  br i1 %km, label %look, label %next
look:
  %qp = getelementptr inbounds [32 x i64], ptr @come, i64 0, i64 %k
  %q = load volatile i64, ptr %qp, align 8
  %still = call i1 @must(ptr @why_5, i64 %q, i64 0)
  br i1 %still, label %counted, label %early
counted:
  %np = getelementptr inbounds [32 x i64], ptr @ran, i64 0, i64 %k
  %n = load atomic i64, ptr %np monotonic, align 8
  %one = call i1 @must(ptr @why_6, i64 %n, i64 1)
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
  %df = call i64 @rg_value_dec(i64 %f)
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
  %eq = call i1 @must(ptr @why_8, i64 %x, i64 %w)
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
define tailcc i64 @writer(i64 %f, i64 %from, i64 %to) {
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
  %gone = call i64 @rg_value_dec(i64 %f)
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
  %header = sub i64 %first, 1
  %ph = udiv i64 %header, %pb
  %pl = udiv i64 %last, %pb
  %pages = sub i64 %pl, %ph
  ; the pages a program is told of: those the block lies in past the one its header ends in, or none where nobody comes beside
  %sv = call i64 @rg_pages_spanned(i64 %v)
  %s = call i64 @rg_int_of(i64 %sv)
  %threads = call i1 @__rg_pal_has_threads()
  %want = select i1 %threads, i64 %pages, i64 0
  %told = call i1 @must(ptr @why_10, i64 %s, i64 %want)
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
  %zero = call i64 @rg_box_int(i64 0)
  %oneplace = call i64 @rg_box_int(i64 1)
  %no = call i64 @rg_repr_false()
  %h = call i64 @rg_range_offered(i64 %zero, i64 %oneplace, i64 %no, i64 %f)
  br label %waits
waits:
  ; the one place is taken by a worker: taken here before, it would never end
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
  %none = call i64 @rg_part_taken(i64 %h)
  %u = call i64 @rg_range_ended(i64 %h)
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
  %eq = call i1 @must(ptr @why_9, i64 %x, i64 0)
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
  %c1 = call i1 @must(ptr @why_11, i64 %len, i64 %size)
  %c2 = call i1 @must(ptr @why_12, i64 %rc, i64 1)
  %c3 = call i1 @must(ptr @why_13, i64 %from, i64 0)
  %c12 = and i1 %c1, %c2
  %c = and i1 %c12, %c3
  %live = call i64 @rg_live_total()
  %grown = sub i64 %live, %live0
  %d = call i64 @rg_value_dec(i64 %b)
  %back = call i64 @rg_live_total()
  %gone = call i1 @must(ptr @why_14, i64 %back, i64 %live0)
  %is_held = icmp sgt i64 %grown, %size
  %held = call i1 @holds(i1 %is_held, ptr @why_15, i64 %grown, i64 %size)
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
  %same = call i1 @must(ptr @why_16, i64 %b, i64 %l)
  %left = call i64 @rg_rc(i64 %l)
  %one = call i1 @must(ptr @why_17, i64 %left, i64 1)
  %d2 = call i64 @rg_value_dec(i64 %l)
  %back = call i64 @rg_live_total()
  %gone = call i1 @must(ptr @why_18, i64 %back, i64 %live0)
  %a = and i1 %same, %one
  %ok = and i1 %a, %gone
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
  %right = call i1 @must(ptr @why_19, i64 %others, i64 %taken)
  br i1 %right, label %goes, label %bad
goes:
  %j = phi i64 [ %from, %empties ], [ %j1, %whole ]
  %jm = icmp slt i64 %j, 5
  br i1 %jm, label %go, label %counted
go:
  %jp = getelementptr inbounds [5 x i64], ptr %kept, i64 0, i64 %j
  %y = load i64, ptr %jp, align 8
  %held = call i64 @rg_rc(i64 %y)
  %once = call i1 @must(ptr @why_20, i64 %held, i64 1)
  %nv = call i64 @rg_w1(i64 %y)
  %n = call i64 @rg_int_of(i64 %nv)
  %itself = call i1 @must(ptr @why_21, i64 %n, i64 %j)
  %as = and i1 %once, %itself
  %d = call i64 @rg_value_dec(i64 %y)
  br i1 %as, label %whole, label %bad
whole:
  %j1 = add i64 %j, 1
  br label %goes
counted:
  %live2 = call i64 @rg_live_total()
  %none = call i1 @must(ptr @why_22, i64 %live2, i64 %live0)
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
  %c1 = call i1 @must(ptr @why_23, i64 %one, i64 3)
  %i = call i64 @rg_value_inc(i64 %b)
  %two = call i64 @owned(i64 %b)
  %c2 = call i1 @must(ptr @why_24, i64 %two, i64 0)
  %e = call i64 @rg_list_ended(i64 %b, i64 0)
  %left = call i64 @rg_rc(i64 %b)
  %c3 = call i1 @must(ptr @why_25, i64 %left, i64 1)
  %t = call i64 @rg_list_rest(i64 %b)
  %shared = call i64 @owned(i64 %b)
  %c4 = call i1 @must(ptr @why_26, i64 %shared, i64 0)
  %part = call i64 @owned(i64 %t)
  %c5 = call i1 @must(ptr @why_27, i64 %part, i64 0)
  %d = call i64 @rg_value_dec(i64 %b)
  %rest = call i64 @owned(i64 %t)
  %c6 = call i1 @must(ptr @why_28, i64 %rest, i64 1)
  %g = call i64 @rg_value_dec(i64 %t)
  %back = call i64 @rg_live_total()
  %c7 = call i1 @must(ptr @why_29, i64 %back, i64 %live0)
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
  %same = call i1 @must(ptr @why_7, i64 %live1, i64 %live0)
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
