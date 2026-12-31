; ============================================================
; src/main/runtime/core/ranges.ll
; The ranges of parallel work (docs/compiler/design/16, R15): a thread offers a range whole and once, takes the places from its front by
; parts, and another takes the upper half of what nobody has begun. And the groups of `||` lines, whose range lies in the frame of who holds them ("The room of a group").
;
; The entries of the library are `range offered`, `part taken`, `asked word`, `rest given back` and `range ended`; `part first` and `part end` are two words;
; `pieces` and what it calls, over them, are Ridgun (the prelude). Who runs, who looks for work and who sleeps is agents.ll.
;
; A range is a heap value of kind 7, held by the call that offered it, and its own handle. Its words:
;     0 the kind        8 the function of two numbers that does the places from the one to the other
;    16 the first place nobody has begun                24 the end of those
;    32 above zero once another thread asks for places  40, 48 the first and the end of the part its thread holds
;    56 how many places that part has                   64 the end (24) when it was taken
;    72 the last take of it that has not ended          80 whether a place of it may wait: then each part is one place
;    88, 96 the range offered before it, and after it, by the same thread, on the list of that thread
;   104 its number among those its thread offered      112 the limit of `with timeout` in force where it was offered
;   120 the bytes the takes of it asked for, those that have ended: its thread counts them at its end
; Its thread writes 16, and the thread that takes writes 24, under the lock of the list the range lies on. Each writes its word and then
; reads the other's, in the one order all threads see (the protocol of Cilk-5: Frigo, Leiserson and Randall, 1998). So when both come to
; the last places, one at least sees the other. The one that takes then puts the end back and goes without; the thread of the range goes to
; the lock, where nobody else is, and reads the end again. So each place has one that begins it. The thread pays one such write for a part,
; and the lock only there and once at the end.
;
; A take is some places of a range a thread has taken from another. Its record lies in the call that runs them. Its words:
;     0 the range       8 the record of the thread that offered it    16, 24 the takes of that range beside it, older and newer
;    32 the record of the thread that took    40 how many ranges that thread had offered by then
;    48 the take that thread held before      56, 64 the first and the end of the places    72 the count of that thread when it took (tensor.ll, "Regions")
;    80 how many ranges and groups the thread that took had offered when the thread of the range, at its end, last read it      88 when that was, 0 before
; The two are written by the thread of the range alone.
; Those of a range are linked under the lock of its thread; those of a thread, by 48, are read by that thread alone.
;
; While a range has takes that run, its thread at `range ended` does only what the threads that took have offered since: that work is part of the
; places it waits for, so it waits for nothing it did not wait for already. Other work might wait for what only the rest of this thread does
; after, and the thread would sleep on top of what must wake it.
; The lock of the takers' lists is taken inside that of the thread that waits. No ring of such waits can be: whoever waits has offered the
; range it waits for after it took what it runs, so along such a ring each range would be younger than the one before.
; ============================================================

declare i64 @rg_at_oldest_turns()
declare i64 @rg_at_ranges()
declare i64 @rg_alloc(i64)
declare i64 @rg_ld(i64)
declare void @rg_st(i64, i64)
declare i64 @rg_drop(i64)
declare i64 @rg_clone(i64)
declare i64 @rg_int(i64)
declare i64 @rg_int_of(i64)
declare i64 @rg_bool(i1)
declare i64 @rg_repr_true()
declare i64 @rg_repr_unit()
declare i64 @rg_repr_part_first_offset()
declare i64 @rg_repr_part_end_offset()
declare void @rg_live_add(i64)
declare i64 @rg_slot()
declare ptr @rg_record_of(i64)
declare void @rg_lock(i64)
declare void @rg_unlock(i64)
declare void @rg_records_put(ptr, i64, i64, i1)
declare i64 @rg_records_find(ptr, i64, i64, ptr)
declare i64 @rg_idle_wait(i64, i64, i64)
declare i64 @rg_apply2(i64, i64, i64)
declare i64 @__rg_pal_clock_ns(i64)
declare void @__rg_pal_yield()
declare i64 @__rg_pal_futex_wake(i64, i64)
declare void @rg_awake_add(i64)
declare i64 @rg_awake_less()
declare i1 @rg_look_goes_on()
declare i1 @rg_look_takes_places()
declare i1 @rg_records_leave(ptr, i64, i64, i64)
declare void @rg_end_looks()
declare void @rg_end_runs()
declare void @rg_end_sleeps()
declare void @rg_worker_called()
declare void @rg_none_awake(i64)
declare void @rg_wait_end()
declare void @rg_places_offered()
declare void @rg_seen_next()
declare void @rg_seen_by_all()
declare i1 @rg_is_looked()
declare void @rg_looks_begun(i64)
declare i64 @rg_look_of(i64)
declare void @rg_looks_lent(i64)
declare void @rg_looks_as(i64, i64)
declare void @rg_looks_back()
declare void @rg_looks_ended(i64)
declare i64 @rg_records_first(ptr)
declare i1 @__rg_pal_has_threads()
declare i64 @rg_look_ns()
declare i64 @rg_worth_ns()
declare i64 @rg_word_place(ptr)
declare i64 @rg_limit_here()
declare void @rg_limit_set(i64)
declare i64 @rg_region_count()
declare void @rg_region_count_add(i64)

; The threads that may have ranges on their lists (threads.ll, "Lists of threads").
@rg_offering = global [4 x i64] zeroinitializer

; The bytes of a range: the count of its holders, which lies before the first word of every value, and its words 0 to 120.
define internal i64 @rg_range_bytes() alwaysinline { ret i64 136 }

; The words of the record of a take, 0 to 96: whoever runs one has room for them in its own call.
define i64 @rg_take_words() alwaysinline { ret i64 12 }

; ── The words both sides write ───────────────────────────────
; Word at address a, written, or read, in the one order all threads see.
define internal void @rg_put_seen(i64 %a, i64 %v) alwaysinline {
  %p = inttoptr i64 %a to ptr
  store atomic i64 %v, ptr %p seq_cst, align 8
  ret void
}
define internal i64 @rg_got_seen(i64 %a) alwaysinline {
  %p = inttoptr i64 %a to ptr
  %v = load atomic i64, ptr %p seq_cst, align 8
  ret i64 %v
}

; The record of the calling thread, as an address.
define i64 @rg_record_here() alwaysinline {
  %s = call i64 @rg_slot()
  %p = call ptr @rg_record_of(i64 %s)
  %r = ptrtoint ptr %p to i64
  ret i64 %r
}

; The lock of the list of the record r: of its ranges, and of the takes of them.
define internal i64 @rg_ranges_lock(i64 %r) alwaysinline {
  %a = add i64 %r, 184
  ret i64 %a
}

; ── The list of a thread ─────────────────────────────────────
; The oldest range of the record r, whose lock is held, is c now, another than before, or none (0). The one order is for the thread of r, which looks next
; who sleeps and who looks (`rg_places_shown`).
define internal void @rg_oldest_changed(i64 %r, i64 %c) alwaysinline {
  %oa = add i64 %r, 152
  call void @rg_put_seen(i64 %oa, i64 %c)
  %ga = add i64 %r, 264
  %g = call i64 @rg_ld(i64 %ga)
  call void @rg_offer_changed(i64 %r, i64 %c, i64 %g)
  ret void
}

; What the thread of the record r, which runs this, has had longest on offer: c is the oldest of its ranges now, or the oldest of its groups, and `beside` that of the other list. While the other list has any, one of
; its own stands there longer, since what a thread offers last ends first, and nothing changes. The word at 496 says to the
; workers that watch it (agents.ll, `rg_work_awaited`) which it is, and whether there is one: it is never the same twice, and it is odd while there is one.
define internal void @rg_offer_changed(i64 %r, i64 %c, i64 %beside) alwaysinline {
entry:
  %alone = icmp eq i64 %beside, 0
  br i1 %alone, label %turn, label %done
turn:
  %at1 = call i64 @rg_at_oldest_turns()
  %wa = add i64 %r, %at1
  %wp = inttoptr i64 %wa to ptr
  %w = load atomic i64, ptr %wp monotonic, align 8
  %odd = or i64 %w, 1
  %next = add i64 %odd, 1
  %some = icmp ne i64 %c, 0
  %bit = zext i1 %some to i64
  %w1 = or i64 %next, %bit
  store atomic i64 %w1, ptr %wp release, align 8
  br label %done
done:
  ret void
}

; Whether the thread of the record r has a range on its list, or a group: of the calling thread, what is so.
define i1 @rg_has_ranges(i64 %r) {
  %oa = add i64 %r, 152
  %o = call i64 @rg_got_seen(i64 %oa)
  %ga = add i64 %r, 264
  %g = call i64 @rg_got_before(i64 %ga)
  %any = or i64 %o, %g
  %has = icmp ne i64 %any, 0
  ret i1 %has
}

; The calling thread begins to wait, or its work has ended: with nothing on offer it leaves the list of the threads that have. It leaves by its own hand alone, as what it reads of itself is so: another that
; read nothing there might read it before what the thread has just offered, and take it off with that.
define void @rg_offers_left() {
entry:
  %me = call i64 @rg_record_here()
  %at = call i64 @rg_at_ranges()
  %la = add i64 %me, %at
  %listed = call i64 @rg_got_before(i64 %la)
  %out = icmp eq i64 %listed, 0
  br i1 %out, label %done, label %ask
ask:
  %has = call i1 @rg_has_ranges(i64 %me)
  br i1 %has, label %done, label %leave
leave:
  %l = call i1 @rg_records_leave(ptr @rg_offering, i64 %at, i64 %me, i64 -1)
  br label %done
done:
  ret void
}

; The range c, new, at the newest end of the list of the record r, the lock of r held.
define internal void @rg_range_linked(i64 %r, i64 %c) {
entry:
  %ma = add i64 %r, 464
  %number = call i64 @rg_ld(i64 %ma)
  %ia = add i64 %c, 104
  call void @rg_st(i64 %ia, i64 %number)
  %number1 = add i64 %number, 1
  call void @rg_st(i64 %ma, i64 %number1)
  %na = add i64 %r, 160
  %n = call i64 @rg_ld(i64 %na)
  %oa = add i64 %c, 88
  call void @rg_st(i64 %oa, i64 %n)
  %wa = add i64 %c, 96
  call void @rg_st(i64 %wa, i64 0)
  call void @rg_st(i64 %na, i64 %c)
  %none = icmp eq i64 %n, 0
  br i1 %none, label %first, label %after
first:
  call void @rg_oldest_changed(i64 %r, i64 %c)
  ret void
after:
  %nw = add i64 %n, 96
  call void @rg_st(i64 %nw, i64 %c)
  ret void
}

; The range c out of the list of the record r, the lock of r held.
define internal void @rg_range_unlinked(i64 %r, i64 %c) {
entry:
  %oa = add i64 %c, 88
  %older = call i64 @rg_ld(i64 %oa)
  %wa = add i64 %c, 96
  %newer = call i64 @rg_ld(i64 %wa)
  %noold = icmp eq i64 %older, 0
  br i1 %noold, label %oldest, label %linkold
oldest:
  call void @rg_oldest_changed(i64 %r, i64 %newer)
  br label %newside
linkold:
  %ow = add i64 %older, 96
  call void @rg_st(i64 %ow, i64 %newer)
  br label %newside
newside:
  %nonew = icmp eq i64 %newer, 0
  br i1 %nonew, label %newest, label %linknew
newest:
  %na = add i64 %r, 160
  call void @rg_st(i64 %na, i64 %older)
  ret void
linknew:
  %no = add i64 %newer, 88
  call void @rg_st(i64 %no, i64 %older)
  ret void
}

; ── The thread of a range ────────────────────────────────────
; range offered (lo, hi, w, f): a range of the places lo to hi, of which f, the range's own from now on, does those from one number to another, and w says whether a place may
; wait; its handle. The places lie where a free worker can take of them from now on, and one is woken for them, or started, when none looks and a
; processor is free. No place is done here.
define i64 @rg_range_offered(i64 %lov, i64 %hiv, i64 %wv, i64 %f) {
entry:
  %lo = call i64 @rg_int_of(i64 %lov)
  %hi = call i64 @rg_int_of(i64 %hiv)
  %bytes = call i64 @rg_range_bytes()
  %b = call i64 @rg_alloc(i64 %bytes)
  call void @rg_st(i64 %b, i64 1)
  %c = add i64 %b, 8
  call void @rg_st(i64 %c, i64 7)
  %fa = add i64 %c, 8
  call void @rg_st(i64 %fa, i64 %f)
  %loa = add i64 %c, 16
  call void @rg_st(i64 %loa, i64 %lo)
  %hia = add i64 %c, 24
  call void @rg_st(i64 %hia, i64 %hi)
  %aa = add i64 %c, 32
  call void @rg_st(i64 %aa, i64 0)
  %na = add i64 %c, 56
  call void @rg_st(i64 %na, i64 0)
  %sa = add i64 %c, 64
  call void @rg_st(i64 %sa, i64 %hi)
  %ta = add i64 %c, 72
  call void @rg_st(i64 %ta, i64 0)
  %xa = add i64 %c, 80
  %yes = call i64 @rg_repr_true()
  %w = icmp eq i64 %wv, %yes
  %wx = zext i1 %w to i64
  call void @rg_st(i64 %xa, i64 %wx)
  %lima = add i64 %c, 112
  %lim = call i64 @rg_limit_here()
  call void @rg_st(i64 %lima, i64 %lim)
  %cta = add i64 %c, 120
  call void @rg_st(i64 %cta, i64 0)
  call void @rg_live_add(i64 1)
  %me = call i64 @rg_record_here()
  %lock = call i64 @rg_ranges_lock(i64 %me)
  call void @rg_lock(i64 %lock)
  call void @rg_range_linked(i64 %me, i64 %c)
  call void @rg_unlock(i64 %lock)
  %at2 = call i64 @rg_at_ranges()
  call void @rg_records_put(ptr @rg_offering, i64 %at2, i64 %me, i1 false)
  call void @rg_places_shown(i64 %me)
  ret i64 %c
}

; The thread of the record me has places on offer it had not before. A thread at the end of its range that waits for what this one took does them: it
; looks and finds them, or it sleeps and is rung, and nobody else is called. Where there is none such, a worker is called when none looks. The caller has written the places in the one order these words are read in: the first range of its list by the word
; of the oldest, places given back by the first place of their range; and a range put behind others under the lock of the list, which who looks for places takes. So of
; two threads that write and then read, this one and one that goes to sleep or looks no more, one at least sees the other.
define internal void @rg_places_shown(i64 %me) {
entry:
  %ha = add i64 %me, 472
  %last = call i64 @rg_ld(i64 %ha)
  br label %one
one:
  %t = phi i64 [ %last, %entry ], [ %outer, %before ]
  %none = icmp eq i64 %t, 0
  br i1 %none, label %call, label %held
held:
  %c = call i64 @rg_ld(i64 %t)
  %ra = add i64 %t, 8
  %r = call i64 @rg_ld(i64 %ra)
  %wa = add i64 %r, 480
  %w = call i64 @rg_got_seen(i64 %wa)
  %looks = icmp eq i64 %w, %c
  br i1 %looks, label %seen, label %down
seen:
  ; the thread of that range looks for them: when more is left once it has taken some, it calls the next
  ret void
down:
  %asleep = or i64 %c, 1
  %sleeps = icmp eq i64 %w, %asleep
  br i1 %sleeps, label %ring, label %before
before:
  %oa = add i64 %t, 48
  %outer = call i64 @rg_ld(i64 %oa)
  br label %one
ring:
  ; so does a thread that slept: the bell is its call, and it takes back the processor it let go
  call void @rg_bell_rung(i64 %r)
  ret void
call:
  call void @rg_places_offered()
  ret void
}

; part taken (r): whether some places of the range r, whose first and end the program reads from its words 40 and 48 (common/repr), are this thread's from now on.
; One place the first time, and after a part during which a worker took of the range or asked for places; else twice as many as the last. Always one
; where a place may wait: its thread would sleep with the others of its part begun by nobody and seen by nobody, and what it waits for may be
; what one of them does. With none left the range is on its thread's list no more.
define i64 @rg_part_taken(i64 %c) {
entry:
  %fa = add i64 %c, 16
  %ea = add i64 %c, 24
  %aa = add i64 %c, 32
  %na = add i64 %c, 56
  %sa = add i64 %c, 64
  %b = call i64 @rg_ld(i64 %fa)
  %e = call i64 @rg_got_seen(i64 %ea)
  %left = sub i64 %e, %b
  %some = icmp sgt i64 %left, 0
  br i1 %some, label %size, label %last
size:
  %asked = call i64 @rg_got_seen(i64 %aa)
  %quiet = icmp eq i64 %asked, 0
  %seen = call i64 @rg_ld(i64 %sa)
  %same = icmp eq i64 %seen, %e
  %calm = and i1 %quiet, %same
  %xa = add i64 %c, 80
  %wx = call i64 @rg_ld(i64 %xa)
  %works = icmp eq i64 %wx, 0
  %alone = and i1 %calm, %works
  %n0 = call i64 @rg_ld(i64 %na)
  %twice = shl i64 %n0, 1
  %first = icmp eq i64 %n0, 0
  %grown = select i1 %first, i64 1, i64 %twice
  %want = select i1 %alone, i64 %grown, i64 1
  %most = icmp slt i64 %want, %left
  %n = select i1 %most, i64 %want, i64 %left
  %to = add i64 %b, %n
  call void @rg_put_seen(i64 %fa, i64 %to)
  %e1 = call i64 @rg_got_seen(i64 %ea)
  %apart = icmp sle i64 %to, %e1
  br i1 %apart, label %got, label %last
last:
  ; the last places, or a worker at the same ones: what is left is read where nobody else is
  %me = call i64 @rg_record_here()
  %lock = call i64 @rg_ranges_lock(i64 %me)
  call void @rg_lock(i64 %lock)
  %e2 = call i64 @rg_ld(i64 %ea)
  %want2 = add i64 %b, 1
  %any = icmp slt i64 %b, %e2
  %to2 = select i1 %any, i64 %want2, i64 %b
  call void @rg_st(i64 %fa, i64 %to2)
  br i1 %any, label %one, label %over
over:
  call void @rg_range_unlinked(i64 %me, i64 %c)
  call void @rg_unlock(i64 %lock)
  %no = call i64 @rg_bool(i1 false)
  ret i64 %no
one:
  call void @rg_unlock(i64 %lock)
  br label %got
got:
  %end = phi i64 [ %to, %size ], [ %to2, %one ]
  %now = phi i64 [ %e1, %size ], [ %e2, %one ]
  %loud = call i64 @rg_ld(i64 %aa)
  %called = icmp ne i64 %loud, 0
  br i1 %called, label %heard, label %held
heard:
  call void @rg_st(i64 %aa, i64 0)
  br label %held
held:
  %pf = call i64 @rg_repr_part_first_offset()
  %pa = add i64 %c, %pf
  call void @rg_st(i64 %pa, i64 %b)
  %pe = call i64 @rg_repr_part_end_offset()
  %qa = add i64 %c, %pe
  call void @rg_st(i64 %qa, i64 %end)
  %count = sub i64 %end, %b
  call void @rg_st(i64 %na, i64 %count)
  call void @rg_st(i64 %sa, i64 %now)
  %yes = call i64 @rg_bool(i1 true)
  ret i64 %yes
}

; asked word (r): where the word lies that is above zero once another thread asked for places of the range r, as an Int (`told` reads it).
define i64 @rg_asked_word(i64 %c) {
  %a = add i64 %c, 32
  %p = inttoptr i64 %a to ptr
  %v = call i64 @rg_word_place(ptr %p)
  ret i64 %v
}

; rest given back (r, a): the places from a to the end of the part this thread holds of the range r have not begun, and are on offer again.
define i64 @rg_rest_given_back(i64 %c, i64 %av) {
  %a = call i64 @rg_int_of(i64 %av)
  %fa = add i64 %c, 16
  call void @rg_put_seen(i64 %fa, i64 %a)
  %me = call i64 @rg_record_here()
  call void @rg_places_shown(i64 %me)
  %u = call i64 @rg_repr_unit()
  ret i64 %u
}

; ── The thread that takes ────────────────────────────────────
; Whether some places are the calling thread's from now on, those of the take t: the upper half of what nobody has begun of the oldest range that has
; any, among those the thread of the record h offered with a number not below `since` and below `before`: what is offered from there on has not yet lasted (`rg_worth_ns`). `counted` is 1 for a worker that looks: it is at work from then on, if a
; processor is free (`rg_look_takes_places`), and else the places go back; and 0 for a thread at the end of its range, which is counted already. `counted` threads more are awake from the moment
; they are taken, so no thread that goes to sleep finds the places gone and nobody awake with them. A range with none left is asked for some: its
; thread may hold more than it has begun.
define i1 @rg_places_taken(i64 %h, i64 %since, i64 %before, i64 %counted, i64 %t) {
entry:
  %oa = add i64 %h, 152
  %o0 = call i64 @rg_got_seen(i64 %oa)
  %empty = icmp eq i64 %o0, 0
  br i1 %empty, label %no, label %locked
locked:
  %lock = call i64 @rg_ranges_lock(i64 %h)
  call void @rg_lock(i64 %lock)
  %o = call i64 @rg_ld(i64 %oa)
  br label %one
one:
  %c = phi i64 [ %o, %locked ], [ %newer, %next ]
  %end = icmp eq i64 %c, 0
  br i1 %end, label %none, label %age
age:
  %ia = add i64 %c, 104
  %i = call i64 @rg_ld(i64 %ia)
  %young = icmp sge i64 %i, %before
  br i1 %young, label %none, label %old
old:
  %its = icmp sge i64 %i, %since
  br i1 %its, label %left, label %next
left:
  %fa = add i64 %c, 16
  %ea = add i64 %c, 24
  %b = call i64 @rg_got_seen(i64 %fa)
  %e = call i64 @rg_ld(i64 %ea)
  %n = sub i64 %e, %b
  %some = icmp sgt i64 %n, 0
  br i1 %some, label %cut, label %ask
cut:
  %lower = ashr i64 %n, 1
  %at = add i64 %b, %lower
  call void @rg_put_seen(i64 %ea, i64 %at)
  %b1 = call i64 @rg_got_seen(i64 %fa)
  %apart = icmp sle i64 %b1, %at
  %looks = icmp ne i64 %counted, 0
  br i1 %apart, label %whose, label %back
whose:
  br i1 %looks, label %steps, label %got
steps:
  %may = call i1 @rg_look_takes_places()
  br i1 %may, label %got, label %crowded
crowded:
  call void @rg_put_seen(i64 %ea, i64 %e)
  br label %none
back:
  ; its thread has come this far meanwhile
  call void @rg_put_seen(i64 %ea, i64 %e)
  br label %ask
ask:
  %aa = add i64 %c, 32
  %asked = call i64 @rg_got_seen(i64 %aa)
  %yet = icmp eq i64 %asked, 0
  br i1 %yet, label %loud, label %next
loud:
  call void @rg_put_seen(i64 %aa, i64 1)
  br label %next
next:
  %wa = add i64 %c, 96
  %newer = call i64 @rg_ld(i64 %wa)
  br label %one
none:
  call void @rg_unlock(i64 %lock)
  br label %no
no:
  ret i1 false
got:
  call void @rg_take_begun(i64 %t, i64 %c, i64 %h, i64 %at, i64 %e)
  call void @rg_awake_add(i64 %counted)
  call void @rg_unlock(i64 %lock)
  ret i1 true
}

; The record t of a take by the calling thread: the places a to e of the range c, which the thread of the record h offered; the lock of h held.
define internal void @rg_take_begun(i64 %t, i64 %c, i64 %h, i64 %a, i64 %e) {
entry:
  %me = call i64 @rg_record_here()
  call void @rg_st(i64 %t, i64 %c)
  %ha = add i64 %t, 8
  call void @rg_st(i64 %ha, i64 %h)
  %la = add i64 %c, 72
  %older = call i64 @rg_ld(i64 %la)
  %oa = add i64 %t, 16
  call void @rg_st(i64 %oa, i64 %older)
  %na = add i64 %t, 24
  call void @rg_st(i64 %na, i64 0)
  call void @rg_put_seen(i64 %la, i64 %t)
  %wa = add i64 %t, 32
  call void @rg_st(i64 %wa, i64 %me)
  %ma = add i64 %me, 464
  %made = call i64 @rg_ld(i64 %ma)
  %sa = add i64 %t, 40
  call void @rg_st(i64 %sa, i64 %made)
  %ka = add i64 %me, 472
  %held = call i64 @rg_ld(i64 %ka)
  %ba = add i64 %t, 48
  call void @rg_st(i64 %ba, i64 %held)
  call void @rg_st(i64 %ka, i64 %t)
  %fa = add i64 %t, 56
  call void @rg_st(i64 %fa, i64 %a)
  %ea = add i64 %t, 64
  call void @rg_st(i64 %ea, i64 %e)
  %ca = add i64 %t, 72
  %count = call i64 @rg_region_count()
  call void @rg_st(i64 %ca, i64 %count)
  %ta = add i64 %t, 88
  call void @rg_st(i64 %ta, i64 0)
  %none = icmp eq i64 %older, 0
  br i1 %none, label %done, label %beside
beside:
  %on = add i64 %older, 24
  call void @rg_st(i64 %on, i64 %t)
  br label %done
done:
  ret void
}

; Whether some places are the calling thread's from now on, or with `groups` a line, of what the thread of the record h has on offer with a number below `before`: a worker that looks asks it, and gets 1 when so, or what `rg_lines_got` says.
define i32 @rg_offer_taken(i64 %h, i64 %before, i1 %groups, i64 %t) {
entry:
  %p = call i1 @rg_places_taken(i64 %h, i64 0, i64 %before, i64 1, i64 %t)
  br i1 %p, label %yes, label %asks
asks:
  br i1 %groups, label %lines, label %no
lines:
  %l = call i32 @rg_lines_taken(i64 %h, i64 %before, i64 %t)
  ret i32 %l
yes:
  ret i32 1
no:
  ret i32 0
}

; How many ranges and groups the thread of the record h has offered: what lies there with a number below it was there when this was read.
define i64 @rg_offered_by(i64 %h) alwaysinline {
  %na = add i64 %h, 464
  %n = call i64 @rg_got_before(i64 %na)
  ret i64 %n
}

; What a look at groups gives when what lasted there has nothing left to take, and what has something is younger: the thread does light groups inside one that lasts, and nobody comes to them.
define i32 @rg_only_young() alwaysinline { ret i32 2 }

; The places of the take t are done: the function of its range runs on them; or its lines are (`rg_lines_run`). The function is the range's, which lives until the take has ended. While they are
; done the limit in force is that of the thread of the range (word 112), whose `with timeout` they stand in; then that of this thread is again.
define void @rg_take_run(i64 %t) {
entry:
  %c = call i64 @rg_ld(i64 %t)
  %own = call i64 @rg_limit_here()
  %lima = add i64 %c, 112
  %lim = call i64 @rg_ld(i64 %lima)
  call void @rg_limit_set(i64 %lim)
  %me = call i64 @rg_record_here()
  call void @rg_looks_lent(i64 %me)
  %group = call i1 @rg_is_lines(i64 %c)
  br i1 %group, label %lines, label %places
lines:
  call void @rg_lines_run(i64 %t)
  br label %done
places:
  %fa = add i64 %c, 8
  %f = call i64 @rg_ld(i64 %fa)
  %aa = add i64 %t, 56
  %a = call i64 @rg_ld(i64 %aa)
  %ea = add i64 %t, 64
  %e = call i64 @rg_ld(i64 %ea)
  %av = call i64 @rg_int(i64 %a)
  %ev = call i64 @rg_int(i64 %e)
  %fk = call i64 @rg_clone(i64 %f)
  %r = call i64 @rg_apply2(i64 %fk, i64 %av, i64 %ev)
  %d = call i64 @rg_drop(i64 %r)
  br label %done
done:
  call void @rg_limit_set(i64 %own)
  ret void
}

; The take t, whose places are done, has ended: it is no take of its range any more, and with the last one the thread of the range wakes, if it sleeps. What it asked for
; goes from the count of this thread to that of the range. Nothing
; of the range is read once the lock is free, as its thread may let it go then.
define void @rg_take_ended(i64 %t) {
entry:
  %me = call i64 @rg_record_here()
  %ba = add i64 %t, 48
  %held = call i64 @rg_ld(i64 %ba)
  %ka = add i64 %me, 472
  call void @rg_st(i64 %ka, i64 %held)
  %ca = add i64 %t, 72
  %before = call i64 @rg_ld(i64 %ca)
  %count = call i64 @rg_region_count()
  %asked = sub i64 %count, %before
  %less = sub i64 0, %asked
  call void @rg_region_count_add(i64 %less)
  %c = call i64 @rg_ld(i64 %t)
  %ha = add i64 %t, 8
  %h = call i64 @rg_ld(i64 %ha)
  %lock = call i64 @rg_ranges_lock(i64 %h)
  call void @rg_lock(i64 %lock)
  %cta = add i64 %c, 120
  %others = call i64 @rg_ld(i64 %cta)
  %sum = add i64 %others, %asked
  call void @rg_st(i64 %cta, i64 %sum)
  %la = add i64 %c, 72
  %oa = add i64 %t, 16
  %older = call i64 @rg_ld(i64 %oa)
  %na = add i64 %t, 24
  %newer = call i64 @rg_ld(i64 %na)
  %newest = icmp eq i64 %newer, 0
  %newo = add i64 %newer, 16
  %from = select i1 %newest, i64 %la, i64 %newo
  call void @rg_put_seen(i64 %from, i64 %older)
  %oldest = icmp eq i64 %older, 0
  br i1 %oldest, label %left, label %link
link:
  %on = add i64 %older, 24
  call void @rg_st(i64 %on, i64 %newer)
  br label %left
left:
  ; once the last take is off the list the range may be gone, so nothing of it is read: what its thread does lies in the record of that thread
  %none = and i1 %newest, %oldest
  %wa = add i64 %h, 480
  %w = call i64 @rg_got_seen(i64 %wa)
  %asleep = or i64 %c, 1
  %sleeps = icmp eq i64 %w, %asleep
  call void @rg_unlock(i64 %lock)
  %ring = and i1 %none, %sleeps
  br i1 %ring, label %rung, label %done
rung:
  call void @rg_bell_rung(i64 %h)
  br label %done
done:
  ret void
}

; ── The end of a range ───────────────────────────────────────
; The bell of a thread (488 of its record, i32) is 0 from before the thread says that it sleeps until somebody rings it, or it goes on by itself.
; Who changes it from 0 to 1 counts the thread awake and wakes it: so of several that ring, one does. One that rings late finds a 1, or a
; thread about to sleep again, which reads its condition once more.
define internal void @rg_bell_rung(i64 %r) {
entry:
  %ba = add i64 %r, 488
  %bp = inttoptr i64 %ba to ptr
  %x = cmpxchg ptr %bp, i32 0, i32 1 seq_cst seq_cst
  %ok = extractvalue { i32, i1 } %x, 1
  br i1 %ok, label %wake, label %done
wake:
  call void @rg_awake_add(i64 1)
  %k = call i64 @__rg_pal_futex_wake(i64 %ba, i64 1)
  br label %done
done:
  ret void
}

; Whether the calling thread has taken places, those of the take t, of what the threads with a take of its range c have offered since they took it. Its lock is held, so none of those takes ends meanwhile.
define internal i1 @rg_part_of_takes(i64 %c, i64 %t) {
entry:
  %me = call i64 @rg_record_here()
  %g = call i64 @rg_look_of(i64 %me)
  %looked = icmp eq i64 %g, 1
  %la = add i64 %c, 72
  %last = call i64 @rg_ld(i64 %la)
  br label %one
one:
  %k = phi i64 [ %last, %entry ], [ %older, %next ]
  %end = icmp eq i64 %k, 0
  br i1 %end, label %no, label %ask
ask:
  %wa = add i64 %k, 32
  %who = call i64 @rg_ld(i64 %wa)
  %sa = add i64 %k, 40
  %since = call i64 @rg_ld(i64 %sa)
  %got = call i1 @rg_places_taken(i64 %who, i64 %since, i64 9223372036854775807, i64 0, i64 %t)
  br i1 %got, label %yes, label %lines
lines:
  br i1 %looked, label %group, label %next
group:
  ; lines are taken once they have lasted: those that lay there when the caller was here before, `rg_worth_ns` ago at the least
  %na = add i64 %k, 80
  %ta = add i64 %k, 88
  %n = call i64 @rg_ld(i64 %na)
  %t0 = call i64 @rg_ld(i64 %ta)
  %now = call i64 @__rg_pal_clock_ns(i64 0)
  %first = icmp eq i64 %t0, 0
  br i1 %first, label %noted, label %lasts
lasts:
  %for = sub i64 %now, %t0
  %worth = call i64 @rg_worth_ns()
  %ripe = icmp sge i64 %for, %worth
  br i1 %ripe, label %tries, label %next
tries:
  %g1 = call i32 @rg_lines_got(i64 %who, i64 %since, i64 %n, i64 0, i64 %t)
  %got1 = icmp eq i32 %g1, 1
  br i1 %got1, label %yes, label %noted
noted:
  %n1 = call i64 @rg_offered_by(i64 %who)
  call void @rg_st(i64 %na, i64 %n1)
  call void @rg_st(i64 %ta, i64 %now)
  br label %next
next:
  %oa = add i64 %k, 16
  %older = call i64 @rg_ld(i64 %oa)
  br label %one
yes:
  ret i1 true
no:
  ret i1 false
}

; Whether the calling thread, at the end of c and with its own lock held, is to be among those that look at groups before it can take more: a thread that took of c has some on offer, and it is not yet.
define internal i1 @rg_groups_met(i64 %c) {
entry:
  %me = call i64 @rg_record_here()
  %g = call i64 @rg_look_of(i64 %me)
  %looks = icmp eq i64 %g, 1
  br i1 %looks, label %no, label %all
all:
  %la = add i64 %c, 72
  %last = call i64 @rg_ld(i64 %la)
  br label %one
one:
  %k = phi i64 [ %last, %all ], [ %older, %next ]
  %end = icmp eq i64 %k, 0
  br i1 %end, label %no, label %ask
ask:
  %wa = add i64 %k, 32
  %who = call i64 @rg_ld(i64 %wa)
  %oa = add i64 %who, 264
  %o = call i64 @rg_got_before(i64 %oa)
  %some = icmp ne i64 %o, 0
  br i1 %some, label %yes, label %next
next:
  %na = add i64 %k, 16
  %older = call i64 @rg_ld(i64 %na)
  br label %one
yes:
  ret i1 true
no:
  ret i1 false
}

; range ended (r): every place of the range r is done, and r may go (borrowed). Its thread, which has taken places of it until none was left,
; waits here for those others took. Until then it does what they have offered since; with none of that on offer it looks, as a worker does
; (`rg_look_ns`), for a bounded time and while a processor is left for it, its processor given at each turn to any thread that waits for one, and then sleeps: places
; done sooner end before it would have slept. While it looks it is at work no more, so the word of the pool tells those threads that somebody would take.
define i64 @rg_range_ended(i64 %c) {
entry:
  %la = add i64 %c, 72
  %some = call i64 @rg_got_seen(i64 %la)
  %none = icmp eq i64 %some, 0
  br i1 %none, label %over, label %taken
taken:
  call void @rg_takes_awaited(i64 %c)
  br label %over
over:
  %cta = add i64 %c, 120
  %others3 = call i64 @rg_ld(i64 %cta)
  call void @rg_region_count_add(i64 %others3)
  %fa = add i64 %c, 8
  %f = call i64 @rg_ld(i64 %fa)
  %df = call i64 @rg_drop(i64 %f)
  %unit = call i64 @rg_repr_unit()
  ret i64 %unit
}

; Whether nothing is left to wait for of c, a range or lines on offer, whose thread holds its own lock: no take of it runs.
define internal i1 @rg_wait_over(i64 %c) {
  %la = add i64 %c, 72
  %left = call i64 @rg_ld(i64 %la)
  %none = icmp eq i64 %left, 0
  ret i1 %none
}

; The wait of the calling thread at the end of c, its range or its lines, until all of it has ended. What it waits for is said by the word at 480 of its record: c, and 1 more while it sleeps.
define internal void @rg_takes_awaited(i64 %c) {
entry:
  %words = call i64 @rg_take_words()
  %tp = alloca i64, i64 %words, align 8
  %t = ptrtoint ptr %tp to i64
  %me = call i64 @rg_record_here()
  %lock = call i64 @rg_ranges_lock(i64 %me)
  %wa = add i64 %me, 480
  %ba = add i64 %me, 488
  %bp = inttoptr i64 %ba to ptr
  %was = call i64 @rg_look_of(i64 %me)
  br label %help
help:
  call void @rg_lock(i64 %lock)
  %all = call i1 @rg_wait_over(i64 %c)
  br i1 %all, label %free, label %try
free:
  call void @rg_unlock(i64 %lock)
  br label %over
try:
  %got = call i1 @rg_part_of_takes(i64 %c, i64 %t)
  call void @rg_unlock(i64 %lock)
  br i1 %got, label %run, label %idle
run:
  ; it has taken some, however it came to them: another is called when more lie there. What it is counted as is what it was, so who offered something has asked for itself already
  call void @rg_worker_called()
  call void @rg_take_run(i64 %t)
  call void @rg_take_ended(i64 %t)
  br label %help
idle:
  ; nothing to do: it says that it looks, and runs no more, so the word of the processors free tells the threads it waits for that somebody would take
  call void @rg_put_seen(i64 %wa, i64 %c)
  call void @rg_end_looks()
  %from = call i64 @__rg_pal_clock_ns(i64 0)
  br label %look
look:
  call void @rg_lock(i64 %lock)
  %all1 = call i1 @rg_wait_over(i64 %c)
  br i1 %all1, label %runs, label %try1
try1:
  %got1 = call i1 @rg_part_of_takes(i64 %c, i64 %t)
  br i1 %got1, label %runs, label %groups
groups:
  %more = call i1 @rg_groups_met(i64 %c)
  call void @rg_unlock(i64 %lock)
  br i1 %more, label %shown, label %time
shown:
  call void @rg_looks_begun(i64 %me)
  br label %look
time:
  %now = call i64 @__rg_pal_clock_ns(i64 0)
  %d = sub i64 %now, %from
  %most = call i64 @rg_look_ns()
  %long = icmp sge i64 %d, %most
  br i1 %long, label %rest, label %room
room:
  %on = call i1 @rg_look_goes_on()
  br i1 %on, label %yield, label %rest
yield:
  call void @__rg_pal_yield()
  br label %look
rest:
  ; it looks no more; it says that it sleeps, only then looks the last time, and calls after it
  call void @rg_end_sleeps()
  store atomic i32 0, ptr %bp seq_cst, align 8
  call void @rg_lock(i64 %lock)
  %asleep = or i64 %c, 1
  call void @rg_put_seen(i64 %wa, i64 %asleep)
  fence seq_cst
  %all2 = call i1 @rg_wait_over(i64 %c)
  br i1 %all2, label %stays, label %try2
try2:
  %got2 = call i1 @rg_part_of_takes(i64 %c, i64 %t)
  br i1 %got2, label %stays, label %down
stays:
  %got3 = phi i1 [ false, %rest ], [ true, %try2 ]
  %b = atomicrmw xchg ptr %bp, i32 1 seq_cst
  %rung = icmp ne i32 %b, 0
  br i1 %rung, label %uncount, label %wakes
uncount:
  ; somebody rang, and counted awake a thread that was
  %u = call i64 @rg_awake_less()
  br label %wakes
down:
  call void @rg_unlock(i64 %lock)
  call void @rg_worker_called()
  %live = call i64 @rg_awake_less()
  call void @rg_none_awake(i64 %live)
  call void @rg_looks_ended(i64 %me)
  br label %sleep
sleep:
  %up = load atomic i32, ptr %bp seq_cst, align 8
  %awake = icmp ne i32 %up, 0
  br i1 %awake, label %woke, label %nap
nap:
  %z = call i64 @rg_idle_wait(i64 %ba, i64 0, i64 -1)
  br label %sleep
woke:
  call void @rg_put_seen(i64 %wa, i64 0)
  call void @rg_wait_end()
  br label %help
wakes:
  call void @rg_wait_end()
  br label %found
runs:
  %got4 = phi i1 [ false, %look ], [ true, %try1 ]
  call void @rg_end_runs()
  br label %found
found:
  ; it runs again, with places to do or with none left to wait for
  %has = phi i1 [ %got3, %wakes ], [ %got4, %runs ]
  call void @rg_put_seen(i64 %wa, i64 0)
  call void @rg_unlock(i64 %lock)
  br i1 %has, label %run, label %over
over:
  ; it looked at groups for this wait alone
  call void @rg_looks_as(i64 %me, i64 %was)
  ret void
}

; ── The room of a group ──────────────────────────────────────
; The `||` lines of one point (16 R15, *A group nobody comes for costs what its lines cost*). A group has a room in the frame of the function that holds it: no block, no count and no lock are
; needed for it until another thread comes. Its thread does the lines in their order, each by its name; one that comes takes the upper part of those that are left and does them by their numbers, through the one
; function of the group. Lines on offer, those of the whole group or a part another thread took, are a range that lies on a stack; the words both kinds have lie where a range has them, so a take is the same of all:
;     0 the kind, 8                                  8 the function of the group: of the room and the number of a line
;    16 the first line its thread has not begun      24 the end of those                       32 the room of the group: the lines of the whole group are their own
;    40 how many lines the group has                 48 0: how many lines one that reads none reads    56 1 once all of the group has ended and it is on offer no more
;    64 of the room the parts whose threads sleep until a line has ended, 1 more while it is written of a thread that nothing of its groups can begin and this one has lines left; and of each part the next of them      72 the last take that has not ended      80 the record of its thread
;    88, 96 the lines offered before them and after them    104 their number    112 the limit    120 the bytes of their takes
; A room has more, from `rg_repr_room_head` on: a word for the state of each line, a word for the value of each, the words the lines read from around them, and for each line that reads others of the group how many
; and which. The state of a line is where those lie, and 0 once its value is there; of a line its own thread did it is written only when another reads it.
;
; The steps are those of the table of R15. The thread that offers lines writes them and makes them the last of its list. Before line q it writes that it begins q and then reads the end (`rg_line_mine`): below it, the line is
; its own, and else it reads the end again where nobody else is, under its lock. At the end (`rg_lines_closed`) it takes them off its list, reads whether anybody looks at its lines, waits for the lock if so,
; and then until no take of them runs.
; Who comes is among those that look (threads.ll, `rg_looks_begun`): it says so, asks for the one barrier, with no lock held, and only then takes the lock and reads the list. So the thread that
; offers either has left before, and its group is off the list, or reads that somebody looks: then it waits for the lock before it leaves a room, and has a fence between the line it begins and the end it reads. Who has the
; lock writes as the end the last line up to the middle of what is left that may begin, and reads the first again: above it, the old end is put back. What it took is on offer in its turn, when it is more than one line,
; so the thread that waits at its end takes of it. A line of it that reads one from below, still at work elsewhere, is waited for: a line reads only lines before it, so the first that has not ended never waits.
; The system serves the barriers of a program one at a time, and each stops every thread of it. So a worker asks for one, and stays among those that look until it finds no more work: what it takes meanwhile costs the thread of the group
; a fence for each line, and no barrier. One that comes while another looks asks for none.
; While it does what it took it comes to nobody, and its look is lent on: a thread that has closed `rg_looks_paid_most` groups one after another, with a fence at each line and nobody that took of them, takes back every look so lent. So a line that runs long
; on a worker costs the light groups of the others nothing, and the worker asks for a barrier again when it is back.
; That nothing on offer of a thread can begin is a fact, and is written as one (656 of its record): whoever finds it leaves a mark in each room with lines left, and who ends a line of a room so marked shows the groups again.
; Each read after a write of the thread that offers is by `rg_seen_next`. The steps are gone through in every order by tests/runtime/group_steps.py.
declare i64 @rg_repr_room_head()
declare i64 @rg_repr_room_word_offset()

; The room a word names (common/repr, `room word offset`): code of the program holds that word, which no walk of a block takes for one.
define internal i64 @rg_room_of(i64 %w) alwaysinline {
  %o = call i64 @rg_repr_room_word_offset()
  %c = sub i64 %w, %o
  ret i64 %c
}

; Whether c, of which places or lines are taken, is lines on offer and no range.
define internal i1 @rg_is_lines(i64 %c) alwaysinline {
  %k = call i64 @rg_ld(i64 %c)
  %is = icmp eq i64 %k, 8
  ret i1 %is
}

; Word at address a, written for others to read with what was written before it, and read so.
define internal void @rg_put_after(i64 %a, i64 %v) alwaysinline {
  %p = inttoptr i64 %a to ptr
  store atomic i64 %v, ptr %p release, align 8
  ret void
}
define internal i64 @rg_got_before(i64 %a) alwaysinline {
  %p = inttoptr i64 %a to ptr
  %v = load atomic i64, ptr %p acquire, align 8
  ret i64 %v
}

; Where the state of line q lies in the room r.
define internal i64 @rg_line_state(i64 %r, i64 %q) alwaysinline {
  %h = call i64 @rg_repr_room_head()
  %o = shl i64 %q, 3
  %b = add i64 %r, %h
  %a = add i64 %b, %o
  ret i64 %a
}

; The lines b to e of the group whose room is r and whose function is f, written by the calling thread, that of the record me, as c: on no list. Word 64 is written by who made the room, as a line may be given before the others are offered.
define internal void @rg_lines_laid(i64 %c, i64 %me, i64 %r, i64 %f, i64 %b, i64 %e) alwaysinline {
  call void @rg_st(i64 %c, i64 8)
  %fa = add i64 %c, 8
  call void @rg_st(i64 %fa, i64 %f)
  %ba = add i64 %c, 16
  call void @rg_st(i64 %ba, i64 %b)
  %ea = add i64 %c, 24
  call void @rg_st(i64 %ea, i64 %e)
  %ra = add i64 %c, 32
  call void @rg_st(i64 %ra, i64 %r)
  %da = add i64 %c, 56
  call void @rg_st(i64 %da, i64 0)
  %ta = add i64 %c, 72
  call void @rg_st(i64 %ta, i64 0)
  %ha = add i64 %c, 80
  call void @rg_st(i64 %ha, i64 %me)
  ret void
}

; Those lines, offered: the last of the list of the calling thread from now on, and nobody has found it with nothing to take.
define internal void @rg_lines_offered(i64 %c, i64 %r, i64 %f, i64 %b, i64 %e) alwaysinline {
entry:
  %me = call i64 @rg_record_here()
  call void @rg_lines_laid(i64 %c, i64 %me, i64 %r, i64 %f, i64 %b, i64 %e)
  %others = call i1 @__rg_pal_has_threads()
  br i1 %others, label %link, label %done
link:
  %cta = add i64 %c, 120
  call void @rg_st(i64 %cta, i64 0)
  %ma = add i64 %me, 464
  %number = call i64 @rg_ld(i64 %ma)
  %ia = add i64 %c, 104
  call void @rg_st(i64 %ia, i64 %number)
  %lima = add i64 %c, 112
  %limw = add i64 %me, 416
  %lim = call i64 @rg_ld(i64 %limw)
  call void @rg_st(i64 %lima, i64 %lim)
  %wa = add i64 %me, 272
  %last = call i64 @rg_ld(i64 %wa)
  %oa = add i64 %c, 88
  call void @rg_st(i64 %oa, i64 %last)
  %nwa = add i64 %c, 96
  call void @rg_st(i64 %nwa, i64 0)
  call void @rg_put_after(i64 %wa, i64 %c)
  %none = icmp eq i64 %last, 0
  br i1 %none, label %first, label %after
first:
  %ga = add i64 %me, 264
  call void @rg_put_after(i64 %ga, i64 %c)
  %oldest = add i64 %me, 152
  %ranges = call i64 @rg_ld(i64 %oldest)
  call void @rg_offer_changed(i64 %me, i64 %c, i64 %ranges)
  br label %shown
after:
  %lw = add i64 %last, 96
  call void @rg_put_after(i64 %lw, i64 %c)
  br label %shown
shown:
  ; the count after the list: who reads the new count finds these lines there (`rg_lines_there`)
  %number1 = add i64 %number, 1
  call void @rg_put_after(i64 %ma, i64 %number1)
  call void @rg_seen_next()
  %at = call i64 @rg_at_ranges()
  %la = add i64 %me, %at
  %listed = call i64 @rg_got_before(i64 %la)
  %out = icmp eq i64 %listed, 0
  br i1 %out, label %list, label %call
list:
  call void @rg_offering_put(i64 %me)
  br label %call
call:
  call void @rg_places_offered()
  br label %done
done:
  ret void
}

; The thread of the record me is on the list of those that offer: once, before its first group or range is taken by anybody.
define internal void @rg_offering_put(i64 %me) noinline cold {
  %at = call i64 @rg_at_ranges()
  call void @rg_records_put(ptr @rg_offering, i64 %at, i64 %me, i1 false)
  ret void
}

; Whether line q of the lines c is for their thread, the calling one, to do; else that and those after it are another's.
define internal i1 @rg_line_mine(i64 %c, i64 %q) {
entry:
  %q1 = add i64 %q, 1
  %ba = add i64 %c, 16
  call void @rg_put_after(i64 %ba, i64 %q1)
  call void @rg_seen_next()
  %ea = add i64 %c, 24
  %e = call i64 @rg_got_before(i64 %ea)
  %below = icmp slt i64 %q, %e
  br i1 %below, label %yes, label %again
again:
  %da = add i64 %c, 56
  %d = call i64 @rg_ld(i64 %da)
  %ended = icmp ne i64 %d, 0
  br i1 %ended, label %no, label %sure
sure:
  %ma = add i64 %c, 80
  %me = call i64 @rg_ld(i64 %ma)
  %lock = call i64 @rg_ranges_lock(i64 %me)
  call void @rg_lock(i64 %lock)
  %e1 = call i64 @rg_ld(i64 %ea)
  call void @rg_unlock(i64 %lock)
  %own = icmp slt i64 %q, %e1
  ret i1 %own
yes:
  ret i1 true
no:
  ret i1 false
}

; How many groups a thread closes one after another, paying for those that look and with nobody that takes, before it takes back the looks lent on: what it paid by then is about what one that looks again pays for its barrier.
define internal i64 @rg_looks_paid_most() alwaysinline { ret i64 64 }

; Whether the calling thread, that of the record me, whose lock it holds, has now closed that many (664 of its record; a take of its lines makes it 0).
define internal i1 @rg_looks_paid(i64 %me) {
  %pa = add i64 %me, 664
  %n = call i64 @rg_ld(i64 %pa)
  %n1 = add i64 %n, 1
  %most = call i64 @rg_looks_paid_most()
  %many = icmp sge i64 %n1, %most
  %left = select i1 %many, i64 0, i64 %n1
  call void @rg_st(i64 %pa, i64 %left)
  ret i1 %many
}

; The lines c, the last the calling thread offered, are on offer no more, and every one of them has ended.
define internal void @rg_lines_closed(i64 %c) alwaysinline {
entry:
  %da = add i64 %c, 56
  call void @rg_st(i64 %da, i64 1)
  %others = call i1 @__rg_pal_has_threads()
  br i1 %others, label %off, label %done
off:
  %me = call i64 @rg_record_here()
  %oa = add i64 %c, 88
  %older = call i64 @rg_ld(i64 %oa)
  %wa = add i64 %me, 272
  call void @rg_put_after(i64 %wa, i64 %older)
  %none = icmp eq i64 %older, 0
  br i1 %none, label %last, label %before
last:
  %ga = add i64 %me, 264
  call void @rg_put_after(i64 %ga, i64 0)
  %ra = add i64 %me, 152
  %ranges = call i64 @rg_ld(i64 %ra)
  call void @rg_offer_changed(i64 %me, i64 0, i64 %ranges)
  br label %look
before:
  %ow = add i64 %older, 96
  call void @rg_put_after(i64 %ow, i64 0)
  br label %look
look:
  ; the one read that `rg_seen_next` makes, which has its fence in `rg_looks_met`
  fence syncscope("singlethread") seq_cst
  %looked = call i1 @rg_is_looked()
  br i1 %looked, label %wait, label %takes
wait:
  call void @rg_looks_met(i64 %me)
  br label %takes
takes:
  ; the bytes after the take: the last take to end has written them before
  %ta = add i64 %c, 72
  %t = call i64 @rg_got_seen(i64 %ta)
  %cta = add i64 %c, 120
  %bytes = call i64 @rg_ld(i64 %cta)
  %any = or i64 %t, %bytes
  %alone = icmp eq i64 %any, 0
  br i1 %alone, label %done, label %out
out:
  call void @rg_takes_closed(i64 %c)
  br label %done
done:
  ret void
}

; Somebody looks, and the calling thread, that of the record me, has taken lines off its list: whoever holds its lock may have read them there and is waited for. What the thread pays for the looks is counted.
define internal void @rg_looks_met(i64 %me) noinline cold {
entry:
  fence seq_cst
  %lock = call i64 @rg_ranges_lock(i64 %me)
  call void @rg_lock(i64 %lock)
  %many = call i1 @rg_looks_paid(i64 %me)
  call void @rg_unlock(i64 %lock)
  br i1 %many, label %back, label %done
back:
  call void @rg_looks_back()
  br label %done
done:
  ret void
}

; Some of the lines c were taken: the calling thread, whose they are, waits until no take of them runs, and counts the bytes these asked for.
define internal void @rg_takes_closed(i64 %c) noinline cold {
entry:
  %ta = add i64 %c, 72
  %t = call i64 @rg_got_seen(i64 %ta)
  %over = icmp eq i64 %t, 0
  br i1 %over, label %count, label %wait
wait:
  call void @rg_takes_awaited(i64 %c)
  br label %count
count:
  %cta = add i64 %c, 120
  %bytes = call i64 @rg_ld(i64 %cta)
  call void @rg_region_count_add(i64 %bytes)
  ret void
}

; The thread that holds the group of n lines whose room is c, and whose function is f, offers it, but for line 0, which is its own.
define i64 @rg_room_opened(i64 %w, i64 %f, i64 %n) {
  %c = call i64 @rg_room_of(i64 %w)
  call void @rg_lines_offered(i64 %c, i64 %c, i64 %f, i64 1, i64 %n)
  ret i64 0
}

; Whether line q of the group is for its thread, the calling one, to do by its name. Else its value lies in the room when this is back: it was there before, or every line of the group has ended.
define i64 @rg_room_mine(i64 %w, i64 %q) {
entry:
  %c = call i64 @rg_room_of(i64 %w)
  %q1 = add i64 %q, 1
  %ba = add i64 %c, 16
  call void @rg_put_after(i64 %ba, i64 %q1)
  fence syncscope("singlethread") seq_cst
  %looked = call i1 @rg_is_looked()
  br i1 %looked, label %asks, label %quick
quick:
  %ea = add i64 %c, 24
  %e = call i64 @rg_got_before(i64 %ea)
  %below = icmp slt i64 %q, %e
  br i1 %below, label %own, label %asks
own:
  %a = call i64 @rg_line_state(i64 %c, i64 %q)
  %state = call i64 @rg_ld(i64 %a)
  %left = icmp ne i64 %state, 0
  %z = call i64 @rg_bool(i1 %left)
  ret i64 %z
asks:
  %z1 = call i64 @rg_room_asked(i64 %c, i64 %q)
  ret i64 %z1
}

; The same where somebody looks at groups, or the line may be another's.
define internal i64 @rg_room_asked(i64 %c, i64 %q) noinline {
entry:
  %own = call i1 @rg_line_mine(i64 %c, i64 %q)
  br i1 %own, label %left, label %others
left:
  %a = call i64 @rg_line_state(i64 %c, i64 %q)
  %state = call i64 @rg_ld(i64 %a)
  %there = icmp eq i64 %state, 0
  br i1 %there, label %no, label %yes
others:
  %da = add i64 %c, 56
  %d = call i64 @rg_ld(i64 %da)
  %ended = icmp ne i64 %d, 0
  br i1 %ended, label %no, label %close
close:
  call void @rg_lines_closed(i64 %c)
  br label %no
yes:
  %y = call i64 @rg_bool(i1 true)
  ret i64 %y
no:
  %z = call i64 @rg_bool(i1 false)
  ret i64 %z
}

; The thread of the group, the calling one, leaves its room: every line has ended, and nobody comes to it any more.
define i64 @rg_room_ended(i64 %w) {
entry:
  %c = call i64 @rg_room_of(i64 %w)
  %da = add i64 %c, 56
  %d = call i64 @rg_ld(i64 %da)
  %ended = icmp ne i64 %d, 0
  br i1 %ended, label %done, label %close
close:
  call void @rg_lines_closed(i64 %c)
  br label %done
done:
  ret i64 0
}

; The value v of line q of the group is there, or was before the group was offered, for the lines that read it and for the thread of the group; the room has the holder of v, or is lent it. The threads that wait for a line look again.
define i64 @rg_room_put(i64 %w, i64 %q, i64 %v) {
entry:
  %r = call i64 @rg_room_of(i64 %w)
  %na = add i64 %r, 40
  %n = call i64 @rg_ld(i64 %na)
  %j = add i64 %n, %q
  %va = call i64 @rg_line_state(i64 %r, i64 %j)
  call void @rg_st(i64 %va, i64 %v)
  %a = call i64 @rg_line_state(i64 %r, i64 %q)
  call void @rg_put_after(i64 %a, i64 0)
  call void @rg_seen_next()
  %wna = add i64 %r, 64
  %wn = call i64 @rg_got_before(i64 %wna)
  %none = icmp eq i64 %wn, 0
  br i1 %none, label %done, label %ring
ring:
  call void @rg_line_waits_rung(i64 %r)
  br label %done
done:
  ret i64 0
}

; Whether line q of the room r is left to do and every line it reads has ended.
define internal i1 @rg_line_begins(i64 %r, i64 %q) {
entry:
  %a = call i64 @rg_line_state(i64 %r, i64 %q)
  %s = call i64 @rg_got_before(i64 %a)
  %there = icmp eq i64 %s, 0
  br i1 %there, label %no, label %reads
reads:
  %m = call i64 @rg_ld(i64 %s)
  br label %read
read:
  %i = phi i64 [ 0, %reads ], [ %i1, %state ]
  %more = icmp slt i64 %i, %m
  br i1 %more, label %state, label %yes
state:
  %i1 = add i64 %i, 1
  %io = shl i64 %i1, 3
  %ia = add i64 %s, %io
  %k = call i64 @rg_ld(i64 %ia)
  %ka = call i64 @rg_line_state(i64 %r, i64 %k)
  %ks = call i64 @rg_got_before(i64 %ka)
  %ended = icmp eq i64 %ks, 0
  br i1 %ended, label %read, label %no
yes:
  ret i1 true
no:
  ret i1 false
}

; Where the lines b to e of the lines c are cut for a thread that comes to them: at the last up to their middle that may begin, or else at the first after it; -1 when none may. A line after the
; middle has to be found too: one before it may wait for what that line does.
define internal i64 @rg_lines_cut(i64 %c, i64 %b, i64 %e) {
entry:
  %ra = add i64 %c, 32
  %r = call i64 @rg_ld(i64 %ra)
  %n = sub i64 %e, %b
  %some = icmp sgt i64 %n, 0
  br i1 %some, label %middle, label %none
middle:
  %half = ashr i64 %n, 1
  %m = add i64 %b, %half
  br label %one
one:
  %q = phi i64 [ %m, %middle ], [ %q1, %next ]
  %may = call i1 @rg_line_begins(i64 %r, i64 %q)
  br i1 %may, label %found, label %next
next:
  %q1 = sub i64 %q, 1
  %left = icmp sge i64 %q1, %b
  br i1 %left, label %one, label %beyond
beyond:
  %u = phi i64 [ %m, %next ], [ %u1, %later ]
  %u1 = add i64 %u, 1
  %more = icmp slt i64 %u1, %e
  br i1 %more, label %later, label %none
later:
  %can = call i1 @rg_line_begins(i64 %r, i64 %u1)
  br i1 %can, label %after, label %beyond
found:
  ret i64 %q
after:
  ret i64 %u1
none:
  ret i64 -1
}

; Whether some lines are the calling thread's from now on, those of the take t: the upper part of what nobody has begun of the oldest lines on offer with one that may begin, among those the thread of
; the record h offered with a number not below `since` and below `before`. 1 when so; 0 when nothing of them may be taken; `rg_only_young` when nothing may and others lie there that are younger. The calling thread is among those that look (`rg_looks_begun`); `counted` is as `rg_places_taken` says it.
; The end written and the first read have a fence between them here, as the first written and the end read have in `rg_line_mine` while somebody looks: one of the two sees the other.
define internal i32 @rg_lines_got(i64 %h, i64 %since, i64 %before, i64 %counted, i64 %t) {
entry:
  %ga = add i64 %h, 264
  %g0 = call i64 @rg_got_before(i64 %ga)
  %empty = icmp eq i64 %g0, 0
  br i1 %empty, label %no, label %locked
locked:
  %lock = call i64 @rg_ranges_lock(i64 %h)
  call void @rg_lock(i64 %lock)
  %g = call i64 @rg_got_before(i64 %ga)
  br label %one
one:
  %c = phi i64 [ %g, %locked ], [ %newer, %next ]
  %end = icmp eq i64 %c, 0
  br i1 %end, label %none, label %age
age:
  %ia = add i64 %c, 104
  %i = call i64 @rg_ld(i64 %ia)
  %young = icmp sge i64 %i, %before
  br i1 %young, label %light, label %old
old:
  %its = icmp sge i64 %i, %since
  br i1 %its, label %left, label %next
light:
  ; the list goes from the oldest on, so every other is as young
  call void @rg_unlock(i64 %lock)
  %only = call i32 @rg_only_young()
  ret i32 %only
left:
  %ba = add i64 %c, 16
  %ea = add i64 %c, 24
  %b = call i64 @rg_got_seen(i64 %ba)
  %e = call i64 @rg_ld(i64 %ea)
  %at = call i64 @rg_lines_cut(i64 %c, i64 %b, i64 %e)
  %some = icmp sge i64 %at, 0
  br i1 %some, label %cut, label %next
cut:
  call void @rg_put_seen(i64 %ea, i64 %at)
  fence seq_cst
  %b1 = call i64 @rg_got_seen(i64 %ba)
  %apart = icmp sle i64 %b1, %at
  br i1 %apart, label %whose, label %back
whose:
  %looks = icmp ne i64 %counted, 0
  br i1 %looks, label %steps, label %got
steps:
  %may = call i1 @rg_look_takes_places()
  br i1 %may, label %got, label %crowded
crowded:
  call void @rg_put_after(i64 %ea, i64 %e)
  br label %none
back:
  ; its thread has come this far meanwhile
  call void @rg_put_after(i64 %ea, i64 %e)
  br label %next
next:
  %wa = add i64 %c, 96
  %newer = call i64 @rg_got_before(i64 %wa)
  br label %one
none:
  call void @rg_unlock(i64 %lock)
  br label %no
no:
  ret i32 0
got:
  %pa = add i64 %h, 664
  call void @rg_st(i64 %pa, i64 0)
  call void @rg_take_begun(i64 %t, i64 %c, i64 %h, i64 %at, i64 %e)
  call void @rg_awake_add(i64 %counted)
  call void @rg_unlock(i64 %lock)
  ret i32 1
}

; Whether some lines of the thread of the record h are the calling worker's from now on, those of the take t. It is among those that look from the first lines it comes to until it stops looking for work (agents.ll,
; `rg_worker_main`): so it asks for one barrier, however many lines it takes meanwhile. Where it got none it finds out whether any can begin, and else nobody comes until one can.
define internal i32 @rg_lines_taken(i64 %h, i64 %before, i64 %t) {
entry:
  %shows = call i1 @rg_shows_lines(i64 %h)
  br i1 %shows, label %comes, label %no
comes:
  %me = call i64 @rg_record_here()
  call void @rg_looks_begun(i64 %me)
  %got = call i32 @rg_lines_got(i64 %h, i64 0, i64 %before, i64 1, i64 %t)
  switch i32 %got, label %light [ i32 1, label %done i32 0, label %asks ]
light:
  ; the caller comes to this thread no more in this look, so nobody pays for it
  call void @rg_looks_ended(i64 %me)
  br label %done
asks:
  %left = call i1 @rg_lines_there(i64 %h)
  br label %no
done:
  ret i32 %got
no:
  ret i32 0
}

; The lines of the take t are done by the calling thread, which offers them in its turn when they are more than one: each by its number, once those it reads have ended.
define internal void @rg_lines_run(i64 %t) {
entry:
  %bytes = call i64 @rg_repr_room_head()
  %pp = alloca i8, i64 %bytes, align 8
  %p = ptrtoint ptr %pp to i64
  %c = call i64 @rg_ld(i64 %t)
  %fa = add i64 %c, 8
  %f = call i64 @rg_ld(i64 %fa)
  %ra = add i64 %c, 32
  %r = call i64 @rg_ld(i64 %ra)
  %aa = add i64 %t, 56
  %a = call i64 @rg_ld(i64 %aa)
  %ea = add i64 %t, 64
  %e = call i64 @rg_ld(i64 %ea)
  %rp = inttoptr i64 %r to ptr
  %room = call i64 @rg_word_place(ptr %rp)
  %pw = add i64 %p, 64
  call void @rg_st(i64 %pw, i64 0)
  %a1 = add i64 %a, 1
  %several = icmp slt i64 %a1, %e
  br i1 %several, label %offer, label %alone
offer:
  call void @rg_lines_offered(i64 %p, i64 %r, i64 %f, i64 %a, i64 %e)
  br label %one
alone:
  %me = call i64 @rg_record_here()
  call void @rg_lines_laid(i64 %p, i64 %me, i64 %r, i64 %f, i64 %a, i64 %e)
  br label %state
one:
  %qo = phi i64 [ %a, %offer ], [ %q1, %next ]
  %own = call i1 @rg_line_mine(i64 %p, i64 %qo)
  br i1 %own, label %state, label %over
state:
  %q = phi i64 [ %qo, %one ], [ %a, %alone ]
  %sa = call i64 @rg_line_state(i64 %r, i64 %q)
  %s = call i64 @rg_got_before(i64 %sa)
  %there = icmp eq i64 %s, 0
  br i1 %there, label %next, label %ask
ask:
  %may = call i1 @rg_line_begins(i64 %r, i64 %q)
  br i1 %may, label %run, label %wait
wait:
  call void @rg_line_awaited(i64 %p, i64 %r, i64 %q)
  br label %run
run:
  %qv = call i64 @rg_int(i64 %q)
  %fk = call i64 @rg_clone(i64 %f)
  %v = call i64 @rg_apply2(i64 %fk, i64 %room, i64 %qv)
  %d = call i64 @rg_drop(i64 %v)
  br label %next
next:
  %q1 = add i64 %q, 1
  %more = icmp slt i64 %q1, %e
  br i1 %more, label %one, label %over
over:
  br i1 %several, label %close, label %done
close:
  call void @rg_lines_closed(i64 %p)
  br label %done
done:
  ret void
}

; ── A line that waits for those it reads ─────────────────────
; The calling thread, whose lines are p, waits until line q of the room r may begin. It takes nothing meanwhile: what it could take may read the very lines it has yet to do. It reads the state of what q reads for
; `rg_look_ns`, while a processor is left for it, and nobody is told; and then it sleeps. For that it goes on the list of the room, and asks for the barrier: so who ends a line and then reads that list finds it there, or has
; ended the line before it looks for the last time. The word at 480 of its record is p while it sleeps, 3 more.
define internal void @rg_line_awaited(i64 %p, i64 %r, i64 %q) {
entry:
  call void @rg_end_looks()
  %from = call i64 @__rg_pal_clock_ns(i64 0)
  br label %look
look:
  %may = call i1 @rg_line_begins(i64 %r, i64 %q)
  br i1 %may, label %runs, label %time
runs:
  call void @rg_end_runs()
  ret void
time:
  %now = call i64 @__rg_pal_clock_ns(i64 0)
  %d = sub i64 %now, %from
  %most = call i64 @rg_look_ns()
  %long = icmp sge i64 %d, %most
  br i1 %long, label %rest, label %room
room:
  %on = call i1 @rg_look_goes_on()
  br i1 %on, label %yield, label %rest
yield:
  call void @__rg_pal_yield()
  br label %look
rest:
  call void @rg_end_sleeps()
  %me = call i64 @rg_record_here()
  %wa = add i64 %me, 480
  %ba = add i64 %me, 488
  %bp = inttoptr i64 %ba to ptr
  %asleep = or i64 %p, 3
  %ha = add i64 %r, 80
  %h = call i64 @rg_ld(i64 %ha)
  %lock = call i64 @rg_ranges_lock(i64 %h)
  %la = add i64 %r, 64
  %pa = add i64 %p, 64
  call void @rg_lock(i64 %lock)
  %lp = inttoptr i64 %la to ptr
  %last = call i64 @rg_got_before(i64 %la)
  %beside = and i64 %last, -2
  call void @rg_st(i64 %pa, i64 %beside)
  %more = sub i64 %p, %beside
  %o = atomicrmw add ptr %lp, i64 %more seq_cst
  call void @rg_unlock(i64 %lock)
  call void @rg_seen_by_all()
  br label %again
again:
  store atomic i32 0, ptr %bp seq_cst, align 8
  call void @rg_put_seen(i64 %wa, i64 %asleep)
  fence seq_cst
  %may1 = call i1 @rg_line_begins(i64 %r, i64 %q)
  br i1 %may1, label %stays, label %down
down:
  call void @rg_worker_called()
  %live = call i64 @rg_awake_less()
  call void @rg_none_awake(i64 %live)
  br label %sleep
sleep:
  %up = load atomic i32, ptr %bp seq_cst, align 8
  %awake = icmp ne i32 %up, 0
  br i1 %awake, label %again, label %nap
nap:
  %z = call i64 @rg_idle_wait(i64 %ba, i64 0, i64 -1)
  br label %sleep
stays:
  %b = atomicrmw xchg ptr %bp, i32 1 seq_cst
  %rung = icmp ne i32 %b, 0
  br i1 %rung, label %uncount, label %wakes
uncount:
  ; somebody rang, and counted awake a thread that was
  %u = call i64 @rg_awake_less()
  br label %wakes
wakes:
  call void @rg_wait_end()
  call void @rg_put_seen(i64 %wa, i64 0)
  call void @rg_lock(i64 %lock)
  br label %one
one:
  %a = phi i64 [ %la, %wakes ], [ %xa, %next ]
  %x0 = call i64 @rg_got_before(i64 %a)
  %x = and i64 %x0, -2
  %its = icmp eq i64 %x, %p
  br i1 %its, label %out, label %next
next:
  %xa = add i64 %x, 64
  br label %one
out:
  ; by what they differ: the lowest bit of the first is not of this list
  %after = call i64 @rg_ld(i64 %pa)
  %ap = inttoptr i64 %a to ptr
  %less = sub i64 %after, %p
  %o1 = atomicrmw add ptr %ap, i64 %less seq_cst
  call void @rg_unlock(i64 %lock)
  ret void
}

; That something of the groups of the thread of the record r may begin, as far as anybody knows; asked of each record of a list, and never the one looked for.
define internal i1 @rg_shown_again(i64 %r) {
  %xa = add i64 %r, 656
  call void @rg_put_after(i64 %xa, i64 0)
  ret i1 false
}

; A line of the room r has ended: when somebody found that nothing on offer of this room could begin (the lowest bit of its word 64), the groups of every thread are shown again, and a worker is called for them as for new ones; and
; each thread asleep until a line may begin is rung.
define internal void @rg_line_waits_rung(i64 %r) noinline {
entry:
  %la = add i64 %r, 64
  %lp = inttoptr i64 %la to ptr
  %w0 = atomicrmw and ptr %lp, i64 -2 seq_cst
  %b0 = and i64 %w0, 1
  %hidden = icmp ne i64 %b0, 0
  br i1 %hidden, label %shows, label %waits
shows:
  ; who found that nothing may begin wrote so of a thread before it left the mark here
  %at = call i64 @rg_at_ranges()
  %s = call i64 @rg_records_find(ptr @rg_offering, i64 %at, i64 0, ptr @rg_shown_again)
  call void @rg_places_offered()
  br label %waits
waits:
  %p0 = and i64 %w0, -2
  %nobody = icmp eq i64 %p0, 0
  br i1 %nobody, label %leaves, label %rings
leaves:
  ret void
rings:
  %ha = add i64 %r, 80
  %h = call i64 @rg_ld(i64 %ha)
  %lock = call i64 @rg_ranges_lock(i64 %h)
  call void @rg_lock(i64 %lock)
  %w1 = call i64 @rg_got_before(i64 %la)
  %first = and i64 %w1, -2
  br label %one
one:
  %p = phi i64 [ %first, %rings ], [ %beside, %next ]
  %end = icmp eq i64 %p, 0
  br i1 %end, label %done, label %ask
ask:
  %ma = add i64 %p, 80
  %me = call i64 @rg_ld(i64 %ma)
  %wa = add i64 %me, 480
  %w = call i64 @rg_got_seen(i64 %wa)
  %asleep = or i64 %p, 3
  %sleeps = icmp eq i64 %w, %asleep
  br i1 %sleeps, label %ring, label %next
ring:
  call void @rg_bell_rung(i64 %me)
  br label %next
next:
  %pa = add i64 %p, 64
  %beside = call i64 @rg_ld(i64 %pa)
  br label %one
done:
  call void @rg_unlock(i64 %lock)
  ret void
}

; Whether the thread of the record r shows lines to who looks: it has a group on offer, and it is not known that nothing of its groups can begin: that is so when the count of what it has offered (464) is the one
; written where that was found (656), which another offer and the end of a line it waited for make unlike. Read with no lock and no barrier: a yes too many costs a look.
define internal i1 @rg_shows_lines(i64 %r) {
entry:
  %ga = add i64 %r, 264
  %g = call i64 @rg_got_before(i64 %ga)
  %some = icmp ne i64 %g, 0
  br i1 %some, label %when, label %no
when:
  %na = add i64 %r, 464
  %n = call i64 @rg_got_before(i64 %na)
  %xa = add i64 %r, 656
  %x = call i64 @rg_got_before(i64 %xa)
  %known = icmp eq i64 %x, %n
  br i1 %known, label %no, label %yes
yes:
  ret i1 true
no:
  ret i1 false
}

; Whether a line on offer of the thread of the record r, whose lock the caller holds, may begin. With `marks` each room with lines left of which none may is told so first (the lowest bit of its word 64), and then asked: a line of it that ends
; meanwhile is seen here, or its thread sees the mark.
define internal i1 @rg_lines_asked(i64 %r, i1 %marks) {
entry:
  %ga = add i64 %r, 264
  %g = call i64 @rg_got_before(i64 %ga)
  br label %one
one:
  %c = phi i64 [ %g, %entry ], [ %newer, %next ]
  %end = icmp eq i64 %c, 0
  br i1 %end, label %no, label %left
left:
  %ba = add i64 %c, 16
  %b = call i64 @rg_got_before(i64 %ba)
  %ea = add i64 %c, 24
  %e = call i64 @rg_ld(i64 %ea)
  %some = icmp slt i64 %b, %e
  br i1 %some, label %lines, label %next
lines:
  br i1 %marks, label %mark, label %ask
mark:
  %ra = add i64 %c, 32
  %room = call i64 @rg_ld(i64 %ra)
  %wa = add i64 %room, 64
  %wp = inttoptr i64 %wa to ptr
  %o = atomicrmw or ptr %wp, i64 1 seq_cst
  fence seq_cst
  br label %ask
ask:
  %at = call i64 @rg_lines_cut(i64 %c, i64 %b, i64 %e)
  %may = icmp sge i64 %at, 0
  br i1 %may, label %yes, label %next
next:
  %na = add i64 %c, 96
  %newer = call i64 @rg_got_before(i64 %na)
  br label %one
yes:
  ret i1 true
no:
  ret i1 false
}

; Whether the thread of the record r, another than the calling one, which is among those that look, has lines on offer of which one may begin. When none may, that is written for who comes (`rg_shows_lines`): first the count the thread had
; before its groups were read, then the marks, and then they are read again. So whoever ends a line one of them waits for finds the mark, and writes the word after this did; or the line was seen ended here.
define internal i1 @rg_lines_there(i64 %r) {
entry:
  %shows = call i1 @rg_shows_lines(i64 %r)
  br i1 %shows, label %some, label %no
some:
  %lock = call i64 @rg_ranges_lock(i64 %r)
  call void @rg_lock(i64 %lock)
  %na = add i64 %r, 464
  %n = call i64 @rg_got_before(i64 %na)
  %may = call i1 @rg_lines_asked(i64 %r, i1 false)
  br i1 %may, label %free, label %none
none:
  %xa = add i64 %r, 656
  call void @rg_put_after(i64 %xa, i64 %n)
  %may1 = call i1 @rg_lines_asked(i64 %r, i1 true)
  br i1 %may1, label %again, label %free
again:
  call void @rg_put_after(i64 %xa, i64 0)
  br label %free
free:
  %has = phi i1 [ true, %some ], [ false, %none ], [ true, %again ]
  call void @rg_unlock(i64 %lock)
  ret i1 %has
no:
  ret i1 false
}

; ── What lies on offer ───────────────────────────────────────
; Whether the thread of the record r has a range with a place nobody has begun.
define internal i1 @rg_shows_places(i64 %r) {
entry:
  %oa = add i64 %r, 152
  %o0 = call i64 @rg_got_seen(i64 %oa)
  %empty = icmp eq i64 %o0, 0
  br i1 %empty, label %no, label %locked
locked:
  %lock = call i64 @rg_ranges_lock(i64 %r)
  call void @rg_lock(i64 %lock)
  %o = call i64 @rg_ld(i64 %oa)
  br label %one
one:
  %c = phi i64 [ %o, %locked ], [ %newer, %next ]
  %end = icmp eq i64 %c, 0
  br i1 %end, label %done, label %ask
ask:
  %fa = add i64 %c, 16
  %b = call i64 @rg_got_seen(i64 %fa)
  %ea = add i64 %c, 24
  %e = call i64 @rg_ld(i64 %ea)
  %some = icmp slt i64 %b, %e
  br i1 %some, label %done, label %next
next:
  %wa = add i64 %c, 96
  %newer = call i64 @rg_ld(i64 %wa)
  br label %one
done:
  %has = phi i1 [ false, %one ], [ true, %ask ]
  call void @rg_unlock(i64 %lock)
  ret i1 %has
no:
  ret i1 false
}

; Whether any thread has something on offer that can be taken now, asked by one that is counted otherwise than before or watches no more: of itself first, whose offers it reads as it wrote them. Who offers a group writes it plainly and then
; reads those counts, so the caller is among those that look (`rg_looks_begun`) while it reads the others: then of the two one at least calls.
; The list is held from one record to the next, and not while a record is asked: one that has left it meanwhile was at work since, and the answer is yes.
define i1 @rg_places_on_offer() {
entry:
  %first = call i64 @rg_records_first(ptr @rg_offering)
  %nobody = icmp eq i64 %first, 0
  br i1 %nobody, label %no, label %own
own:
  %me = call i64 @rg_record_here()
  %places = call i1 @rg_shows_places(i64 %me)
  br i1 %places, label %yes, label %lines
lines:
  %lock = call i64 @rg_ranges_lock(i64 %me)
  call void @rg_lock(i64 %lock)
  %mine = call i1 @rg_lines_asked(i64 %me, i1 false)
  call void @rg_unlock(i64 %lock)
  br i1 %mine, label %yes, label %looks
looks:
  %was = call i64 @rg_look_of(i64 %me)
  call void @rg_looks_begun(i64 %me)
  %at = call i64 @rg_at_ranges()
  br label %walk
walk:
  %from = phi i64 [ 0, %looks ], [ %r, %group ]
  %r = call i64 @rg_records_find(ptr @rg_offering, i64 %at, i64 %from, ptr @rg_has_ranges)
  %none = icmp eq i64 %r, 0
  br i1 %none, label %over, label %still
still:
  %left = icmp eq i64 %r, -1
  br i1 %left, label %over, label %ask
ask:
  %p = call i1 @rg_shows_places(i64 %r)
  br i1 %p, label %over, label %group
group:
  %g = call i1 @rg_lines_there(i64 %r)
  br i1 %g, label %over, label %walk
over:
  %any = phi i1 [ false, %walk ], [ true, %still ], [ true, %ask ], [ true, %group ]
  call void @rg_looks_as(i64 %me, i64 %was)
  ret i1 %any
yes:
  ret i1 true
no:
  ret i1 false
}
