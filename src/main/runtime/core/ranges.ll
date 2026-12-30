; ============================================================
; src/main/runtime/core/ranges.ll
; The ranges of parallel work (docs/compiler/design/16, R15): a thread offers a range whole and once, takes the places from its front by
; parts, and another takes the upper half of what nobody has begun.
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
declare i64 @rg_records_find(ptr, i64, ptr)
declare i64 @rg_idle_wait(i64, i64, i64)
declare i64 @rg_apply2(i64, i64, i64)
declare i64 @__rg_pal_clock_ns(i64)
declare void @__rg_pal_yield()
declare i64 @__rg_pal_futex_wake(i64, i64)
declare void @rg_awake_add(i64)
declare i64 @rg_awake_less()
declare i1 @rg_look_goes_on()
declare i1 @rg_look_takes_places()
declare void @rg_end_looks()
declare void @rg_end_runs()
declare void @rg_end_sleeps()
declare void @rg_worker_called()
declare void @rg_none_awake(i64)
declare i1 @rg_none_awake_in(i64)
declare void @rg_wait_end()
declare void @rg_places_called()
declare i64 @rg_look_ns()
declare i64 @rg_word_place(ptr)
declare i64 @rg_limit_here()
declare void @rg_limit_set(i64)
declare i64 @rg_region_count()
declare void @rg_region_count_add(i64)

; The threads that may have ranges on their lists (threads.ll, "Lists of threads").
@rg_offering = global [4 x i64] zeroinitializer

; The bytes of a range: the count of its holders, which lies before the first word of every value, and its words 0 to 120.
define internal i64 @rg_range_bytes() alwaysinline { ret i64 136 }

; The words of the record of a take, 0 to 72: whoever runs one has room for them in its own call.
define i64 @rg_take_words() alwaysinline { ret i64 10 }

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
; who sleeps and who looks (`rg_places_shown`). The word at 496 says both to the
; workers that watch it (agents.ll, `rg_work_awaited`): it is never the same twice, and it is odd while there is one.
define internal void @rg_oldest_changed(i64 %r, i64 %c) alwaysinline {
  %oa = add i64 %r, 152
  call void @rg_put_seen(i64 %oa, i64 %c)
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
  ret void
}

; Whether the thread of the record r has a range on its list.
define i1 @rg_has_ranges(i64 %r) {
  %oa = add i64 %r, 152
  %o = call i64 @rg_got_seen(i64 %oa)
  %some = icmp ne i64 %o, 0
  ret i1 %some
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
  call void @rg_places_called()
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
; any, among those the thread of the record h offered with a number not below `since`. `counted` is 1 for a worker that looks: it is at work from then on, if a
; processor is free (`rg_look_takes_places`), and else the places go back; and 0 for a thread at the end of its range, which is counted already. `counted` threads more are awake from the moment
; they are taken, so no thread that goes to sleep finds the places gone and nobody awake with them. A range with none left is asked for some: its
; thread may hold more than it has begun.
define i1 @rg_places_taken(i64 %h, i64 %since, i64 %counted, i64 %t) {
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
  %none = icmp eq i64 %older, 0
  br i1 %none, label %done, label %beside
beside:
  %on = add i64 %older, 24
  call void @rg_st(i64 %on, i64 %t)
  br label %done
done:
  ret void
}

; The places of the take t are done: the function of its range runs on them. The function is the range's, which lives until the take has ended. While they are
; done the limit in force is that of the thread of the range (word 112), whose `with timeout` they stand in; then that of this thread is again.
define void @rg_take_run(i64 %t) {
  %c = call i64 @rg_ld(i64 %t)
  %fa = add i64 %c, 8
  %f = call i64 @rg_ld(i64 %fa)
  %aa = add i64 %t, 56
  %a = call i64 @rg_ld(i64 %aa)
  %ea = add i64 %t, 64
  %e = call i64 @rg_ld(i64 %ea)
  %av = call i64 @rg_int(i64 %a)
  %ev = call i64 @rg_int(i64 %e)
  %own = call i64 @rg_limit_here()
  %lima = add i64 %c, 112
  %lim = call i64 @rg_ld(i64 %lima)
  call void @rg_limit_set(i64 %lim)
  %fk = call i64 @rg_clone(i64 %f)
  %r = call i64 @rg_apply2(i64 %fk, i64 %av, i64 %ev)
  call void @rg_limit_set(i64 %own)
  %d = call i64 @rg_drop(i64 %r)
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

; Whether the calling thread, whose record is me, has taken places, those of the take t, of what the threads with a take of its range c have offered
; since they took it. The lock of me is held, so none of those takes ends meanwhile.
define internal i1 @rg_part_of_takes(i64 %c, i64 %t) {
entry:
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
  %got = call i1 @rg_places_taken(i64 %who, i64 %since, i64 0, i64 %t)
  br i1 %got, label %yes, label %next
next:
  %oa = add i64 %k, 16
  %older = call i64 @rg_ld(i64 %oa)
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
  %words = call i64 @rg_take_words()
  %tp = alloca i64, i64 %words, align 8
  %t = ptrtoint ptr %tp to i64
  %la = add i64 %c, 72
  %some = call i64 @rg_got_seen(i64 %la)
  %none = icmp eq i64 %some, 0
  br i1 %none, label %over, label %taken
taken:
  %me = call i64 @rg_record_here()
  %lock = call i64 @rg_ranges_lock(i64 %me)
  %wa = add i64 %me, 480
  %ba = add i64 %me, 488
  %bp = inttoptr i64 %ba to ptr
  br label %help
help:
  %left = call i64 @rg_got_seen(i64 %la)
  %all = icmp eq i64 %left, 0
  br i1 %all, label %over, label %try
try:
  call void @rg_lock(i64 %lock)
  %got = call i1 @rg_part_of_takes(i64 %c, i64 %t)
  call void @rg_unlock(i64 %lock)
  br i1 %got, label %run, label %idle
run:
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
  %left1 = call i64 @rg_ld(i64 %la)
  %all1 = icmp eq i64 %left1, 0
  br i1 %all1, label %runs, label %try1
try1:
  %got1 = call i1 @rg_part_of_takes(i64 %c, i64 %t)
  br i1 %got1, label %runs, label %time
time:
  call void @rg_unlock(i64 %lock)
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
  %left2 = call i64 @rg_ld(i64 %la)
  %all2 = icmp eq i64 %left2, 0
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
  %lone = call i1 @rg_none_awake_in(i64 %live)
  br i1 %lone, label %stuck, label %sleep
stuck:
  call void @rg_none_awake(i64 %live)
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
  ; it runs again, with places to do or with none left to wait for. What the threads it waited for offered while it looked called nobody
  %has = phi i1 [ %got3, %wakes ], [ %got4, %runs ]
  call void @rg_put_seen(i64 %wa, i64 0)
  call void @rg_unlock(i64 %lock)
  br i1 %has, label %others, label %over
others:
  call void @rg_worker_called()
  br label %run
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

; Whether any thread has: asked of each on the list of those with ranges, under the lock of that list, which a thread with ranges is always on.
define i1 @rg_places_on_offer() {
  %at3 = call i64 @rg_at_ranges()
  %r = call i64 @rg_records_find(ptr @rg_offering, i64 %at3, ptr @rg_shows_places)
  %some = icmp ne i64 %r, 0
  ret i1 %some
}
