; ============================================================
; tests/runtime/threads.ll
; Concurrency tests of the IR runtime (ADR-0014), written against the
; runtime itself: they link with the Linux runtime object, whose `_start`
; calls `rg_program_main` below, and check with real threads what the
; comments of src/main/runtime/core say must hold. Eight threads are started
; once with rg_thread_start and kept, so no test starts threads of its own.
; Each test gives the eight one function to run (`team_run`) and waits until
; all eight are back. The slot of a thread is the number of its region
; (core/threads.ll); `main slot` keeps the first thread's.
;   T1 shared reference counts end where they began after 8 threads take and
;      let go one holder of one object 400 000 times each (rg_value_inc,
;      rg_value_dec)
;   T2 the mutex gives exact totals (rg_lock, rg_unlock: 8 threads, 200 000
;      increments each)
;   T3 every thread has its own slot, the one rg_thread_start gave it, and
;      `thread here` gives it (rg_slot, rg_thread_here); no team thread has
;      the main thread's
;   T4 blocks made by one thread and freed by another keep their contents and
;      the live count returns to its start (rg_block, rg_block_release)
;   T5 worker threads are kept and reused: 50 rounds of as many lines as run at once, 8 at most, run together
;      (`together`: each a range of one place, rg_range_offered, rg_range_ended), the lines of a round held until all of them run at once;
;      every round gives its values and runs each job on a worker of its own, and after the
;      first round there are no more threads: none is started while a worker is parked
;   T6 a queue with 4 producers (rg_pra_queue_put) and 4 consumers, two that
;      wait (rg_pra_queue_taken) and two that poll (rg_pra_queue_tried): nothing lost,
;      nothing twice, FIFO per producer, the live count back at its start
;   T7 jobs on worker threads: 40 lines run together give 2 * x and one of them runs on
;      a worker while the first thread waits for it, or none where there is one processor, which that thread has; the main thread has nothing on offer before it offers and
;      once the work has settled (rg_has_ranges); 20 turns started (rg_start), whose results nobody
;      takes, leak nothing once rg_work_settle returns; lines run together from
;      a job on a worker all run, on a free processor or on that worker
;      (FR-COMP-047 point 15)
;   T8 the place of a reply (rg_reply_made) is waiting, answered or closed: a wait with a limit
;      (rg_reply_taken_within) gives Err Timeout after about the time asked, Ok as soon as another
;      thread answers, Err Stopped as soon as another thread closes it, and with 0 says which at
;      once; an answered place is neither closed nor answered again, a closed one is not answered
;   TA large blocks of the main thread freed by four threads at once come back
;      to the main thread: 200 rounds of 64 blocks take no new memory
;   TB a thread that ends leaves the top of its stack mapped: a thread started
;      after it on its span (rg_thread_start) runs
;   TC 8 threads offer and finish 20 000 pieces of work each, which workers take
;      and run while their owners finish them (rg_range_offered, rg_range_ended): no range is
;      written after the one that holds its handle may free it, and the live
;      count returns to its start
;   TD the end of a job and its waiters, run first, by the main thread alone
;      and the workers, before the eight threads start (they wait on a futex of
;      their own and count as awake, so no wait could seem to have no end while
;      they live): 60 000 rounds offer a piece of work that offers one of its own and finishes it, and
;      a second piece, then finish the second and the first; 20 000 more
;      start a turn, which finds a worker that looks, one asleep, one about to sleep or none. A piece is finished by the thread that
;      offered it, as the prelude does. So the main thread waits for a job whose own thread waits for another, and each of the
;      two may end before its waiter looks, while it looks, as it goes to sleep or after: no thread is found stuck while a job ends ("every
;      thread waits ... nothing can ever send" stops the run), and the live
;      count returns to its start
;   TE work offered and taken up while another thread starts a wait with no limit, run after TD
;      and before the eight threads start, for the same reason: 200 000 rounds offer a piece, and 200 000 start a turn, that
;      sends its round through a queue and works on for a short time the round gives, and the main
;      thread receives it; a piece is finished a round later. The end of the work of one round meets the offer, the start and the wait of the
;      next: a worker that ends a job takes the next piece off the offer list of the main thread
;      while the main thread begins its wait. Each round receives its own number; no thread is found
;      stuck while a piece is taken up (the threads awake and the work offered are read at one
;      moment, core/agents.ll); the live count returns to its start
; T9 (a reply addressed to another thread is never taken) has no counterpart:
; the runtime's addressed replies went with its agent protocol (fb505d20).
; Run: sh tests/runtime/run-threads.sh  (exit 0 and "all passed")
; ============================================================

declare i64 @rg_thread_start(i64, i64)
declare void @rg_region_left(i64)
declare i64 @rg_slot()
declare ptr @rg_rec_held(i64)
declare i64 @rg_thread_here()
declare void @rg_lock(i64)
declare void @rg_unlock(i64)
declare i64 @rg_obj(i64, i64, i64)
declare i64 @rg_rc(i64)
declare i64 @rg_value_inc(i64)
declare i64 @rg_value_dec(i64)
declare i64 @rg_block(i64)
declare void @rg_block_release(i64)
declare i64 @rg_alloc(i64)
declare void @rg_free(i64)
declare i64 @rg_live_total()
declare i64 @rg_header(i64, i64, i64)
declare i64 @rg_tuple_new(i64)
declare i64 @rg_parts_at(i64)
declare i64 @rg_part(i64, i64)

declare i64 @rg_range_offered(i64, i64, i64, i64)
declare i64 @rg_part_taken(i64)
declare i64 @rg_range_ended(i64)
declare i64 @rg_record_here()
declare i1 @rg_has_ranges(i64)

; Whether the calling thread has no range on offer: the truth word.
define internal i64 @nothing_on_offer() {
  %r = call i64 @rg_record_here()
  %some = call i1 @rg_has_ranges(i64 %r)
  %w = select i1 %some, i64 2, i64 6
  ret i64 %w
}

; The code of a range of one place, whose function value holds a function f of no parameter: f runs for the place, once.
define tailcc i64 @one_place(i64 %g, i64 %av, i64 %bv) {
entry:
  %some = icmp slt i64 %av, %bv
  br i1 %some, label %run, label %done
run:
  %f = call i64 @rg_part(i64 %g, i64 0)
  %r = call i64 @rg_apply0(i64 %f)
  %d = call i64 @rg_value_dec(i64 %r)
  br label %done
done:
  ret i64 0
}

; f (borrowed) offered as a range of one place: the range with its function, a pair.
define internal i64 @offered(i64 %f) {
  %u = call i64 @rg_value_inc(i64 %f)
  %g = call i64 @closure(i64 ptrtoint (ptr @one_place to i64), i64 %f)
  %zero = call i64 @int(i64 0)
  %one = call i64 @int(i64 1)
  %gg = call i64 @rg_value_inc(i64 %g)
  %r = call i64 @rg_range_offered(i64 %zero, i64 %one, i64 2, i64 %g)
  %h = call i64 @rg_tuple_new(i64 2)
  %a = call i64 @rg_parts_at(i64 %h)
  %p = inttoptr i64 %a to ptr
  store i64 %r, ptr %p, align 8
  %q = getelementptr inbounds i64, ptr %p, i64 1
  store i64 %g, ptr %q, align 8
  ret i64 %h
}

; The pair h done with: its place is run here when no worker took it, and the range ends.
define internal i64 @finished(i64 %h) {
entry:
  %r = call i64 @rg_part(i64 %h, i64 0)
  %g = call i64 @rg_part(i64 %h, i64 1)
  br label %ask
ask:
  %w = call i64 @rg_part_taken(i64 %r)
  %some = icmp eq i64 %w, 6
  br i1 %some, label %run, label %over
run:
  %x = call tailcc i64 @one_place(i64 %g, i64 1, i64 3)
  br label %ask
over:
  %u = call i64 @rg_range_ended(i64 %r)
  ret i64 %u
}
declare i64 @rg_apply0(i64)
declare i64 @rg_parts_n(i64)
declare i64 @rg_start(i64)
declare void @rg_work_settle()
declare i64 @rg_pra_queue_made()
declare i64 @rg_pra_queue_put(i64, i64)
declare i64 @rg_pra_queue_taken(i64)
declare i64 @rg_pra_queue_tried(i64)
declare i64 @rg_reply_made()
declare i64 @rg_reply_put(i64, i64)
declare i64 @rg_reply_closed(i64)
declare i64 @rg_reply_taken_within(i64, i64)
declare i64 @rg_ctor_Some()
declare i64 @rg_ctor_Ok()
declare i64 @rg_ctor_Err()
declare i64 @rg_ctor_alone_Timeout()
declare i64 @rg_ctor_alone_Stopped()
declare i64 @__rg_pal_futex_wait(i64, i64, i64)
declare i64 @__rg_pal_futex_wake(i64, i64)
declare void @__rg_pal_yield()
declare void @__rg_pal_sleep_ns(i64)
declare i64 @__rg_pal_clock_ns(i64)
declare i64 @__rg_pal_write(i64, i64, i64)
declare void @__rg_pal_exit(i64)
declare void @llvm.memset.p0.i64(ptr, i8, i64, i1)

; Shared state of one test, 128 words; each test says which words it uses.
@st = internal global [128 x i64] zeroinitializer

@msg_ok = private constant [4 x i8] c"ok T"
@msg_fail = private constant [8 x i8] c"FAILED T"
@msg_all = private constant [11 x i8] c"all passed\0A"
@why_begin = private constant [7 x i8] c"      \00"
@why_is = private constant [3 x i8] c": \00"
@why_and = private constant [3 x i8] c", \00"
@why_end = private constant [2 x i8] c"\0A\00"
@why_0 = private constant [37 x i8] c"TD blocks alive after it, and before\00"
@why_1 = private constant [37 x i8] c"TE blocks alive after it, and before\00"
@why_2 = private constant [37 x i8] c"T1 blocks alive after it, and before\00"
@why_3 = private constant [37 x i8] c"T4 blocks alive after it, and before\00"
@why_4 = private constant [37 x i8] c"T5 blocks alive after it, and before\00"
@why_5 = private constant [37 x i8] c"T6 blocks alive after it, and before\00"
@why_6 = private constant [37 x i8] c"T7 blocks alive after it, and before\00"
@why_7 = private constant [37 x i8] c"T8 blocks alive after it, and before\00"
@why_8 = private constant [37 x i8] c"TC blocks alive after it, and before\00"
@why_9 = private constant [53 x i8] c"TE what a round received, and what it sent, as words\00"
@why_10 = private constant [35 x i8] c"T1 holders the object has, and one\00"
@why_11 = private constant [48 x i8] c"T2 the total of the adders, and what they added\00"
@why_12 = private constant [117 x i8] c"T3 the slot of a thread, and the one it was given; it is to be no other thread's, and what the thread says of itself\00"
@why_13 = private constant [62 x i8] c"T3 what the first thread says it is, and what it is, as words\00"
@why_14 = private constant [43 x i8] c"T4 blocks whose contents changed, and none\00"
@why_15 = private constant [54 x i8] c"T5 what a line gave, and what it is to give, as words\00"
@why_16 = private constant [59 x i8] c"T5 threads there are, and there were after its first round\00"
@why_17 = private constant [100 x i8] c"T5 a line that ran where another of its round did, or on the first thread: its number, and the slot\00"
@why_18 = private constant [90 x i8] c"T5 a line that waited 5 s for the others of its round: its number, and the lines that ran\00"
@why_19 = private constant [32 x i8] c"T6 items out of order, and none\00"
@why_20 = private constant [24 x i8] c"T6 items taken, and put\00"
@why_21 = private constant [39 x i8] c"T6 the sum of the items taken, and put\00"
@why_22 = private constant [61 x i8] c"T6 the sum of the squares of their numbers, and of those put\00"
@why_23 = private constant [56 x i8] c"T6 something is left in the queue: items taken, and put\00"
@why_24 = private constant [54 x i8] c"T7 what a line gave, and what it is to give, as words\00"
@why_25 = private constant [25 x i8] c"T7 lines done, and lines\00"
@why_26 = private constant [51 x i8] c"T7 lines run by a worker, and whether a worker can\00"
@why_27 = private constant [75 x i8] c"T7 whether nothing is on offer before a turn is started, and yes, as words\00"
@why_28 = private constant [37 x i8] c"T7 turns that ran, and turns started\00"
@why_29 = private constant [76 x i8] c"T7 whether nothing is on offer once the work has settled, and yes, as words\00"
@why_30 = private constant [57 x i8] c"T7 the slot that ran a job, and that of the first thread\00"
@why_31 = private constant [84 x i8] c"T7 a line run together within a job did not run: the slot it ran on, and its number\00"
@why_32 = private constant [100 x i8] c"T8 a place gave another answer: the one asked for (0 late, 1 answered, 2 closed), and the limit, ms\00"
@why_33 = private constant [47 x i8] c"T8 how long a wait took, ns, and its limit, ms\00"
@why_34 = private constant [43 x i8] c"TA blocks whose contents changed, and none\00"
@why_35 = private constant [41 x i8] c"TA rounds that took new memory, and none\00"
@why_36 = private constant [80 x i8] c"TB threads started one after another, and the span of the first, which none got\00"
@why_37 = private constant [98 x i8] c"TB a thread that did not start, or did not come to its end: its number, and the span of the first\00"
@why_38 = private constant [69 x i8] c"T3 a thread of the team did not start: threads there are, and wanted\00"
@msg_cpus = private constant [11 x i8] c"processors "

; The processors the process may use, as the PAL reads them from the system, in decimal on a line of
; its own, for run-threads.sh to compare with what the system says.
declare i64 @__rg_pal_processors()

define void @say_processors() {
  %n = call i64 @__rg_pal_processors()
  %w0 = call i64 @__rg_pal_write(i64 1, i64 ptrtoint (ptr @msg_cpus to i64), i64 11)
  call void @number_said(i64 %n)
  call void @text_said(ptr @why_end)
  ret void
}

; Writes a number in decimal.
define internal void @number_said(i64 %n) {
entry:
  %buf = alloca [24 x i8], align 8
  br label %digit
digit:
  %v = phi i64 [ %n, %entry ], [ %q, %digit ]
  %i = phi i64 [ 23, %entry ], [ %i1, %digit ]
  %q = udiv i64 %v, 10
  %r = urem i64 %v, 10
  %ch = add i64 %r, 48
  %c8 = trunc i64 %ch to i8
  %dp = getelementptr i8, ptr %buf, i64 %i
  store i8 %c8, ptr %dp, align 1
  %i1 = sub i64 %i, 1
  %more = icmp ne i64 %q, 0
  br i1 %more, label %digit, label %out
out:
  %from = getelementptr i8, ptr %buf, i64 %i
  %fa = ptrtoint ptr %from to i64
  %len = sub i64 24, %i
  %w1 = call i64 @__rg_pal_write(i64 1, i64 %fa, i64 %len)
  ret void
}

; What a part of the test found that is not as it must be, on a line of its own under no name of a part: a part that fails has said why.
define internal void @wrong(ptr %text, i64 %a, i64 %b) {
  call void @text_said(ptr @why_begin)
  call void @text_said(ptr %text)
  call void @text_said(ptr @why_is)
  call void @number_said(i64 %a)
  call void @text_said(ptr @why_and)
  call void @number_said(i64 %b)
  call void @text_said(ptr @why_end)
  ret void
}

; Whether something holds; said with two values when it does not.
define internal i1 @holds(i1 %ok, ptr %text, i64 %a, i64 %b) {
  br i1 %ok, label %done, label %not
not:
  call void @wrong(ptr %text, i64 %a, i64 %b)
  br label %done
done:
  ret i1 %ok
}

; Whether a number is the one it must be.
define internal i1 @must(ptr %text, i64 %got, i64 %want) {
  %same = icmp eq i64 %got, %want
  %ok = call i1 @holds(i1 %same, ptr %text, i64 %got, i64 %want)
  ret i1 %ok
}

; Writes a text that ends with a zero.
define internal void @text_said(ptr %text) {
entry:
  br label %one
one:
  %i = phi i64 [ 0, %entry ], [ %i1, %one ]
  %p = getelementptr i8, ptr %text, i64 %i
  %c = load i8, ptr %p, align 1
  %i1 = add i64 %i, 1
  %end = icmp eq i8 %c, 0
  br i1 %end, label %out, label %one
out:
  %a = ptrtoint ptr %text to i64
  %w = call i64 @__rg_pal_write(i64 1, i64 %a, i64 %i)
  ret void
}

; Writes the message, then the character '0' + n and a newline.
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

define internal ptr @word(i64 %i) alwaysinline {
  %p = getelementptr inbounds [128 x i64], ptr @st, i64 0, i64 %i
  ret ptr %p
}

define internal i64 @cell(i64 %i) {
  %p = call ptr @word(i64 %i)
  %a = ptrtoint ptr %p to i64
  ret i64 %a
}

define internal void @reset() {
  call void @llvm.memset.p0.i64(ptr @st, i8 0, i64 1024, i1 false)
  ret void
}

define internal i64 @int(i64 %n) alwaysinline {
  %s = shl i64 %n, 1
  %t = or i64 %s, 1
  ret i64 %t
}

define internal i64 @int_of(i64 %v) alwaysinline {
  %n = ashr i64 %v, 1
  ret i64 %n
}

define internal i64 @now_ns() {
  %t = call i64 @__rg_pal_clock_ns(i64 0)
  ret i64 %t
}

; ── The eight threads ────────────────────────────────────────
; team_gen changes for each function given to the threads (a futex word);
; team_fn is that function, team_n how many threads run it (threads
; 0 .. n - 1); team_done counts the threads back from it.
@team_gen = internal global i32 0, align 8
@team_fn = internal global i64 0
@team_n = internal global i64 0
@team_done = internal global i64 0
@team_slots = internal global [8 x i64] zeroinitializer
@main_slot = internal global i64 0

define void @team_main(i64 %id) {
entry:
  br label %wait
wait:
  %last = phi i32 [ 0, %entry ], [ %last, %sleep ], [ %g, %back ]
  %g = load atomic i32, ptr @team_gen acquire, align 8
  %same = icmp eq i32 %g, %last
  br i1 %same, label %sleep, label %work
sleep:
  %lx = zext i32 %last to i64
  %w = call i64 @__rg_pal_futex_wait(i64 ptrtoint (ptr @team_gen to i64), i64 %lx, i64 -1)
  br label %wait
work:
  %fn = load i64, ptr @team_fn, align 8
  %n = load i64, ptr @team_n, align 8
  %mine = icmp slt i64 %id, %n
  br i1 %mine, label %run, label %back
run:
  %fp = inttoptr i64 %fn to ptr
  call void %fp(i64 %id)
  br label %back
back:
  %o = atomicrmw add ptr @team_done, i64 1 acq_rel
  br label %wait
}

; Starts the eight threads; 1 when each got a slot. The runtime counts a worker awake while it holds a
; cell; these threads hold work of the test and no cell, so the thread that starts one counts it awake
; first, and a wait of one of them with no limit takes back a count that was given.
define internal i1 @team_start() {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %ok ]
  %m = icmp slt i64 %i, 8
  br i1 %m, label %go, label %done
go:
  %aw = atomicrmw add ptr @rg_live, i64 1 acq_rel
  %k = call i64 @rg_thread_start(i64 ptrtoint (ptr @team_main to i64), i64 %i)
  %sp = getelementptr inbounds [8 x i64], ptr @team_slots, i64 0, i64 %i
  store i64 %k, ptr %sp, align 8
  %bad = icmp slt i64 %k, 0
  br i1 %bad, label %fail, label %ok
ok:
  %i1 = add i64 %i, 1
  br label %loop
done:
  ret i1 true
fail:
  ret i1 false
}

; The threads 0 .. n - 1 run fn(id); team_wait waits until all eight are back.
define internal void @team_go(i64 %fn, i64 %n) {
  store i64 %fn, ptr @team_fn, align 8
  store i64 %n, ptr @team_n, align 8
  store atomic i64 0, ptr @team_done release, align 8
  %o = atomicrmw add ptr @team_gen, i32 1 release
  %w = call i64 @__rg_pal_futex_wake(i64 ptrtoint (ptr @team_gen to i64), i64 2147483647)
  ret void
}

define internal void @team_wait() {
entry:
  br label %loop
loop:
  %d = load atomic i64, ptr @team_done acquire, align 8
  %all = icmp sge i64 %d, 8
  br i1 %all, label %done, label %y
y:
  call void @__rg_pal_yield()
  br label %loop
done:
  ret void
}

define internal void @team_run(i64 %fn, i64 %n) {
  call void @team_go(i64 %fn, i64 %n)
  call void @team_wait()
  ret void
}

; ── Lines run together (16 R15) ─────────────────────────────
; The lines of tuple t, function values of no parameter (borrowed), run by the entries of work
; offered: lines 1 to n - 1 offered in order, line 0 here, then each finished, the newest first, as
; `halves` finishes the upper half after the lower; the tuple of their values, in their order.
define internal i64 @together(i64 %t) {
entry:
  %n = call i64 @rg_parts_n(i64 %t)
  %out = call i64 @rg_tuple_new(i64 %n)
  %hb = shl i64 %n, 3
  %hs = call i64 @rg_alloc(i64 %hb)
  br label %offer
offer:
  %i = phi i64 [ 1, %entry ], [ %i1, %offered ]
  %more = icmp slt i64 %i, %n
  br i1 %more, label %offered, label %here
offered:
  %line = call i64 @rg_part(i64 %t, i64 %i)
  %w = call i64 @line_writer(i64 %line, i64 %out, i64 %i)
  %h = call i64 @offered(i64 %w)
  %dw = call i64 @rg_value_dec(i64 %w)
  %off = shl i64 %i, 3
  %ha = add i64 %hs, %off
  %hp = inttoptr i64 %ha to ptr
  store i64 %h, ptr %hp, align 8
  %i1 = add i64 %i, 1
  br label %offer
here:
  %l0 = call i64 @rg_part(i64 %t, i64 0)
  %r0 = call i64 @rg_apply0(i64 %l0)
  %at = call i64 @rg_parts_at(i64 %out)
  %ap = inttoptr i64 %at to ptr
  store i64 %r0, ptr %ap, align 8
  %last = sub i64 %n, 1
  br label %finish
finish:
  %j = phi i64 [ %last, %here ], [ %j1, %finished ]
  %left = icmp sgt i64 %j, 0
  br i1 %left, label %finished, label %done
finished:
  %joff = shl i64 %j, 3
  %ja = add i64 %hs, %joff
  %jp = inttoptr i64 %ja to ptr
  %hj = load i64, ptr %jp, align 8
  %u = call i64 @finished(i64 %hj)
  %dh = call i64 @rg_value_dec(i64 %hj)
  %j1 = sub i64 %j, 1
  br label %finish
done:
  call void @rg_free(i64 %hs)
  ret i64 %out
}

; The function value that runs line (borrowed) and writes its value at place i of the tuple out:
; [6 | 3 << 8][code][line][out][i], one holder; it holds line and out too.
define internal i64 @line_writer(i64 %line, i64 %out, i64 %i) {
  %o = call i64 @rg_block(i64 5)
  %h = call i64 @rg_header(i64 6, i64 3, i64 0)
  %p = inttoptr i64 %o to ptr
  store i64 %h, ptr %p, align 8
  %c = getelementptr inbounds i64, ptr %p, i64 1
  store i64 ptrtoint (ptr @line_written to i64), ptr %c, align 8
  %lc = call i64 @rg_value_inc(i64 %line)
  %lp = getelementptr inbounds i64, ptr %p, i64 2
  store i64 %line, ptr %lp, align 8
  %oc = call i64 @rg_value_inc(i64 %out)
  %op = getelementptr inbounds i64, ptr %p, i64 3
  store i64 %out, ptr %op, align 8
  %iv = call i64 @int(i64 %i)
  %ip = getelementptr inbounds i64, ptr %p, i64 4
  store i64 %iv, ptr %ip, align 8
  ret i64 %o
}

define tailcc i64 @line_written(i64 %f) {
  %line = call i64 @rg_part(i64 %f, i64 0)
  %out = call i64 @rg_part(i64 %f, i64 1)
  %iv = call i64 @rg_part(i64 %f, i64 2)
  %i = call i64 @int_of(i64 %iv)
  %r = call i64 @rg_apply0(i64 %line)
  %at = call i64 @rg_parts_at(i64 %out)
  %off = shl i64 %i, 3
  %a = add i64 %at, %off
  %ap = inttoptr i64 %a to ptr
  store i64 %r, ptr %ap, align 8
  ret i64 0
}

; ── Function values ──────────────────────────────────────────
; A function value of no parameter (core/call.ll) whose code is `code` and
; that captured one value x (taken): [6 | 1 << 8][code][x], one holder.
define internal i64 @closure(i64 %code, i64 %x) {
  %o = call i64 @rg_block(i64 3)
  %h = call i64 @rg_header(i64 6, i64 1, i64 0)
  %p = inttoptr i64 %o to ptr
  store i64 %h, ptr %p, align 8
  %c = getelementptr inbounds i64, ptr %p, i64 1
  store i64 %code, ptr %c, align 8
  %xp = getelementptr inbounds i64, ptr %p, i64 2
  store i64 %x, ptr %xp, align 8
  ret i64 %o
}

; A tuple of n function values of code `code`, value i capturing Int (base + i).
define internal i64 @closures(i64 %code, i64 %n, i64 %base) {
entry:
  %t = call i64 @rg_tuple_new(i64 %n)
  %at = call i64 @rg_parts_at(i64 %t)
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %body ]
  %m = icmp slt i64 %i, %n
  br i1 %m, label %body, label %done
body:
  %x0 = add i64 %base, %i
  %x = call i64 @int(i64 %x0)
  %f = call i64 @closure(i64 %code, i64 %x)
  %off = shl i64 %i, 3
  %a = add i64 %at, %off
  %ap = inttoptr i64 %a to ptr
  store i64 %f, ptr %ap, align 8
  %i1 = add i64 %i, 1
  br label %loop
done:
  ret i64 %t
}

; The header of a constructor value is h.
define internal i1 @is_ctor(i64 %v, i64 %h) {
  %p = inttoptr i64 %v to ptr
  %w = load i64, ptr %p, align 8
  %r = icmp eq i64 %w, %h
  ret i1 %r
}

; ── T1 ───────────────────────────────────────────────────────
; Word 0: the object.
define void @t1_worker(i64 %id) {
entry:
  %op = call ptr @word(i64 0)
  %o = load i64, ptr %op, align 8
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %c = call i64 @rg_value_inc(i64 %o)
  %d = call i64 @rg_value_dec(i64 %o)
  %i1 = add i64 %i, 1
  %more = icmp slt i64 %i1, 400000
  br i1 %more, label %loop, label %done
done:
  ret void
}

define internal i1 @t1() {
  call void @reset()
  %live0 = call i64 @rg_live_total()
  %o = call i64 @rg_obj(i64 0, i64 0, i64 0)
  %op = call ptr @word(i64 0)
  store i64 %o, ptr %op, align 8
  call void @team_run(i64 ptrtoint (ptr @t1_worker to i64), i64 8)
  %rc = call i64 @rg_rc(i64 %o)
  %d = call i64 @rg_value_dec(i64 %o)
  %live1 = call i64 @rg_live_total()
  %b = call i1 @must(ptr @why_10, i64 %rc, i64 1)
  %c = call i1 @must(ptr @why_2, i64 %live1, i64 %live0)
  %bc = and i1 %b, %c
  ret i1 %bc
}

; ── T2 ───────────────────────────────────────────────────────
; Word 2: the lock word; word 3: the total.
define void @t2_worker(i64 %id) {
entry:
  %lock = call i64 @cell(i64 2)
  %tp = call ptr @word(i64 3)
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  call void @rg_lock(i64 %lock)
  %v = load i64, ptr %tp, align 8
  %v1 = add i64 %v, 1
  store i64 %v1, ptr %tp, align 8
  call void @rg_unlock(i64 %lock)
  %i1 = add i64 %i, 1
  %more = icmp slt i64 %i1, 200000
  br i1 %more, label %loop, label %done
done:
  ret void
}

define internal i1 @t2() {
  call void @reset()
  call void @team_run(i64 ptrtoint (ptr @t2_worker to i64), i64 8)
  %tp = call ptr @word(i64 3)
  %t = load i64, ptr %tp, align 8
  %b = call i1 @must(ptr @why_11, i64 %t, i64 1600000)
  ret i1 %b
}

; ── T3 ───────────────────────────────────────────────────────
; Words 4 + id: the slot thread id sees; words 20 + id: its `thread here`.
define void @t3_worker(i64 %id) {
  %s = call i64 @rg_slot()
  %h = call i64 @rg_thread_here()
  %i = add i64 %id, 4
  %p = call ptr @word(i64 %i)
  store i64 %s, ptr %p, align 8
  %j = add i64 %id, 20
  %q = call ptr @word(i64 %j)
  store i64 %h, ptr %q, align 8
  ret void
}

define internal i1 @t3() {
entry:
  call void @reset()
  call void @team_run(i64 ptrtoint (ptr @t3_worker to i64), i64 8)
  %main = load i64, ptr @main_slot, align 8
  %mainh = call i64 @rg_thread_here()
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %next ]
  %m = icmp slt i64 %i, 8
  br i1 %m, label %body, label %done
body:
  %ci = add i64 %i, 4
  %p = call ptr @word(i64 %ci)
  %s = load i64, ptr %p, align 8
  %hi = add i64 %i, 20
  %hp = call ptr @word(i64 %hi)
  %h = load i64, ptr %hp, align 8
  %gp = getelementptr inbounds [8 x i64], ptr @team_slots, i64 0, i64 %i
  %given = load i64, ptr %gp, align 8
  %notmain = icmp ne i64 %s, %main
  %fresh = call i1 @slot_unseen(i64 %s, i64 4, i64 %i)
  %same = icmp eq i64 %s, %given
  %hs = call i64 @int(i64 %s)
  %here = icmp eq i64 %h, %hs
  %g1 = and i1 %notmain, %fresh
  %g2 = and i1 %same, %here
  %is_good = and i1 %g1, %g2
  %good = call i1 @holds(i1 %is_good, ptr @why_12, i64 %s, i64 %given)
  br i1 %good, label %next, label %bad
next:
  %i1 = add i64 %i, 1
  br label %loop
bad:
  ret i1 false
done:
  %mh = call i64 @int(i64 %main)
  %r = call i1 @must(ptr @why_13, i64 %mainh, i64 %mh)
  ret i1 %r
}

; 1 when slot s is none of the n words from word `from` on.
define internal i1 @slot_unseen(i64 %s, i64 %from, i64 %n) {
entry:
  br label %loop
loop:
  %j = phi i64 [ 0, %entry ], [ %j1, %next ]
  %m = icmp slt i64 %j, %n
  br i1 %m, label %body, label %yes
body:
  %wj = add i64 %from, %j
  %p = call ptr @word(i64 %wj)
  %v = load i64, ptr %p, align 8
  %eq = icmp eq i64 %v, %s
  br i1 %eq, label %no, label %next
next:
  %j1 = add i64 %j, 1
  br label %loop
yes:
  ret i1 true
no:
  ret i1 false
}

; ── T4 ───────────────────────────────────────────────────────
; Threads 0-3 make blocks of mixed sizes (3 to 384 words) with rg_block, fill
; every word with a pattern and hand them to threads 4-7 through a mailbox of
; 16 cells per pair (words 14 + 16 * pair + cell); the consumer checks every
; word and frees the block with rg_block_release, so each block is freed by
; another thread than the one that made it. Each producer makes 4 000 blocks.
; Errors are counted in word 3.
define internal void @fill(i64 %b, i64 %words, i64 %pat) {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %body ]
  %m = icmp slt i64 %i, %words
  br i1 %m, label %body, label %done
body:
  %o = shl i64 %i, 3
  %a = add i64 %b, %o
  %p = inttoptr i64 %a to ptr
  %v = add i64 %pat, %i
  store i64 %v, ptr %p, align 8
  %i1 = add i64 %i, 1
  br label %loop
done:
  ret void
}

define internal i1 @check(i64 %b, i64 %words, i64 %pat) {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %body ]
  %m = icmp slt i64 %i, %words
  br i1 %m, label %body, label %ok
body:
  %o = shl i64 %i, 3
  %a = add i64 %b, %o
  %p = inttoptr i64 %a to ptr
  %v = load i64, ptr %p, align 8
  %want = add i64 %pat, %i
  %same = icmp eq i64 %v, %want
  %i1 = add i64 %i, 1
  br i1 %same, label %loop, label %bad
ok:
  ret i1 true
bad:
  ret i1 false
}

define internal ptr @mail(i64 %pair, i64 %j) {
  %a = mul i64 %pair, 16
  %b = add i64 %a, 14
  %c = add i64 %b, %j
  %p = call ptr @word(i64 %c)
  ret ptr %p
}

define internal void @add_error() {
  %ep = call ptr @word(i64 3)
  %eo = atomicrmw add ptr %ep, i64 1 monotonic
  ret void
}

define void @t4_worker(i64 %id) {
entry:
  %prod = icmp slt i64 %id, 4
  br i1 %prod, label %ploop, label %c
ploop:
  %i = phi i64 [ 0, %entry ], [ %i1, %palloc ]
  %m = icmp slt i64 %i, 4000
  br i1 %m, label %pb, label %pdone
pb:
  %j = and i64 %i, 15
  %cpp = call ptr @mail(i64 %id, i64 %j)
  br label %pwait
pwait:
  %cv = load atomic i64, ptr %cpp acquire, align 8
  %empty = icmp eq i64 %cv, 0
  br i1 %empty, label %palloc, label %pyield
pyield:
  call void @__rg_pal_yield()
  br label %pwait
palloc:
  %s0 = and i64 %i, 7
  %s1 = shl i64 1, %s0
  %words = mul i64 %s1, 3
  %b = call i64 @rg_block(i64 %words)
  %pat0 = mul i64 %i, 7
  %pat = add i64 %pat0, %id
  call void @fill(i64 %b, i64 %words, i64 %pat)
  store atomic i64 %b, ptr %cpp release, align 8
  %i1 = add i64 %i, 1
  br label %ploop
pdone:
  ret void
c:
  %pair = sub i64 %id, 4
  br label %cloop
cloop:
  %ci = phi i64 [ 0, %c ], [ %ci1, %cnext ]
  %cm = icmp slt i64 %ci, 4000
  br i1 %cm, label %cb, label %cdone
cb:
  %cj = and i64 %ci, 15
  %ccpp = call ptr @mail(i64 %pair, i64 %cj)
  br label %cwait
cwait:
  %blk = load atomic i64, ptr %ccpp acquire, align 8
  %has = icmp ne i64 %blk, 0
  br i1 %has, label %ctake, label %cyield
cyield:
  call void @__rg_pal_yield()
  br label %cwait
ctake:
  store atomic i64 0, ptr %ccpp release, align 8
  %cs0 = and i64 %ci, 7
  %cs1 = shl i64 1, %cs0
  %cwords = mul i64 %cs1, 3
  %cpat0 = mul i64 %ci, 7
  %cpat = add i64 %cpat0, %pair
  %ok = call i1 @check(i64 %blk, i64 %cwords, i64 %cpat)
  call void @rg_block_release(i64 %blk)
  br i1 %ok, label %cnext, label %cbad
cbad:
  call void @add_error()
  br label %cnext
cnext:
  %ci1 = add i64 %ci, 1
  br label %cloop
cdone:
  ret void
}

define internal i1 @t4() {
  call void @reset()
  %live0 = call i64 @rg_live_total()
  call void @team_run(i64 ptrtoint (ptr @t4_worker to i64), i64 8)
  %ep = call ptr @word(i64 3)
  %errors = load i64, ptr %ep, align 8
  %live1 = call i64 @rg_live_total()
  %a = call i1 @must(ptr @why_14, i64 %errors, i64 0)
  %b = call i1 @must(ptr @why_3, i64 %live1, i64 %live0)
  %r = and i1 %a, %b
  ret i1 %r
}

; ── T5 ───────────────────────────────────────────────────────
; Line i of round r captures Int (8 r + i). Line 0 runs on the main thread,
; the others are jobs. There are as many lines as threads run at once, one for each processor, and 8 at most (`@t5_lines`):
; one more would wait for a processor that none of them gives back. Each line counts itself in word 30 and waits until
; all are running (at most 5 s; a line that waits longer counts in word 31), so
; they run on as many threads at once: the main thread waits too, or it would take a
; job back and run it. Word 20 + i: the slot of line i.
@t5_lines = internal global i64 0

define tailcc i64 @t5_line(i64 %f) {
entry:
  %xv = call i64 @rg_part(i64 %f, i64 0)
  %x = call i64 @int_of(i64 %xv)
  %i = and i64 %x, 7
  %s = call i64 @rg_slot()
  %wi = add i64 %i, 20
  %sp = call ptr @word(i64 %wi)
  store i64 %s, ptr %sp, align 8
  %ap = call ptr @word(i64 30)
  %o = atomicrmw add ptr %ap, i64 1 acq_rel
  %t0 = call i64 @now_ns()
  br label %wait
wait:
  %n = load atomic i64, ptr %ap acquire, align 8
  %lines = load i64, ptr @t5_lines, align 8
  %all = icmp sge i64 %n, %lines
  br i1 %all, label %give, label %late
late:
  %t = call i64 @now_ns()
  %el = sub i64 %t, %t0
  %over = icmp sgt i64 %el, 5000000000
  br i1 %over, label %timeout, label %y
y:
  call void @__rg_pal_yield()
  br label %wait
timeout:
  call void @wrong(ptr @why_18, i64 %i, i64 %n)
  %tp = call ptr @word(i64 31)
  %ot = atomicrmw add ptr %tp, i64 1 monotonic
  br label %give
give:
  %d = shl i64 %x, 1
  %r = call i64 @int(i64 %d)
  ret i64 %r
}

; 1 when the lines of round r but line 0 ran each on a slot of its own, none the main thread's, and no thread was started
; for them after round 0: word 41 keeps how many threads there were then. A worker is idle before the
; waiter of its job wakes, so a round finds those of the one before.
define internal i1 @t5_slots(i64 %r) {
entry:
  %main = load i64, ptr @main_slot, align 8
  %lines = load i64, ptr @t5_lines, align 8
  %threads = load atomic i64, ptr @rg_threads acquire, align 8
  %kp = call ptr @word(i64 41)
  %first = icmp eq i64 %r, 0
  br i1 %first, label %keep, label %known
keep:
  store i64 %threads, ptr %kp, align 8
  br label %loop
known:
  %kept = load i64, ptr %kp, align 8
  %more = icmp sgt i64 %threads, %kept
  br i1 %more, label %later, label %loop
later:
  call void @wrong(ptr @why_16, i64 %threads, i64 %kept)
  ret i1 false
loop:
  %i = phi i64 [ 1, %keep ], [ 1, %known ], [ %i1, %next ]
  %m = icmp slt i64 %i, %lines
  br i1 %m, label %body, label %yes
body:
  %wi = add i64 %i, 20
  %p = call ptr @word(i64 %wi)
  %s = load i64, ptr %p, align 8
  %worker = icmp ne i64 %s, %main
  %before = sub i64 %i, 1
  %fresh = call i1 @slot_unseen(i64 %s, i64 21, i64 %before)
  %is_good = and i1 %fresh, %worker
  %good = call i1 @holds(i1 %is_good, ptr @why_17, i64 %i, i64 %s)
  br i1 %good, label %next, label %no
next:
  %i1 = add i64 %i, 1
  br label %loop
yes:
  ret i1 true
no:
  ret i1 false
}

; 1 when the tuple out holds Int 2 (8 r + i) at each i of the lines.
define internal i1 @t5_values(i64 %out, i64 %r) {
entry:
  %lines = load i64, ptr @t5_lines, align 8
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %body ]
  %m = icmp slt i64 %i, %lines
  br i1 %m, label %body, label %yes
body:
  %v = call i64 @rg_part(i64 %out, i64 %i)
  %r8 = shl i64 %r, 3
  %x = add i64 %r8, %i
  %x2 = shl i64 %x, 1
  %want = call i64 @int(i64 %x2)
  %same = call i1 @must(ptr @why_15, i64 %v, i64 %want)
  %i1 = add i64 %i, 1
  br i1 %same, label %loop, label %no
yes:
  ret i1 true
no:
  ret i1 false
}

define internal i1 @t5() {
entry:
  call void @reset()
  %runs = call i64 @__rg_pal_processors()
  %lines = call i64 @llvm.smin.i64(i64 %runs, i64 8)
  store i64 %lines, ptr @t5_lines, align 8
  %live0 = call i64 @rg_live_total()
  br label %round
round:
  %r = phi i64 [ 0, %entry ], [ %r1, %go ]
  %all = phi i1 [ true, %entry ], [ %all2, %go ]
  %m = icmp slt i64 %r, 50
  br i1 %m, label %go, label %done
go:
  %ap = call ptr @word(i64 30)
  store atomic i64 0, ptr %ap release, align 8
  %base = shl i64 %r, 3
  %t = call i64 @closures(i64 ptrtoint (ptr @t5_line to i64), i64 %lines, i64 %base)
  %out = call i64 @together(i64 %t)
  %vals = call i1 @t5_values(i64 %out, i64 %r)
  %dt = call i64 @rg_value_dec(i64 %t)
  %do = call i64 @rg_value_dec(i64 %out)
  %slots = call i1 @t5_slots(i64 %r)
  %b = and i1 %vals, %slots
  %all2 = and i1 %all, %b
  %r1 = add i64 %r, 1
  br label %round
done:
  %tp = call ptr @word(i64 31)
  %late = load i64, ptr %tp, align 8
  %nolate = icmp eq i64 %late, 0
  %live1 = call i64 @rg_live_total()
  %nolost = call i1 @must(ptr @why_4, i64 %live1, i64 %live0)
  %c = and i1 %all, %nolate
  %d = and i1 %c, %nolost
  ret i1 %d
}

; ── T6 ───────────────────────────────────────────────────────
; Threads 0-3 each send 20 000 Ints (producer * 1 000 000 + i) to the queue
; in word 0. Threads 4-7 take one ticket (word 5) for each item they will
; take, until 80 000 tickets are out, so every ticket gets an item: threads 4
; and 5 wait for it in rg_pra_queue_taken, threads 6 and 7 poll rg_pra_queue_tried
; until it gives Some. Checks: the number taken (word 8), the sum of the
; values (word 6), the sum of the squares of the sequence numbers (word 7) as
; a second witness that none came twice, and that each consumer saw every
; producer's values in increasing order (errors in word 3).
define void @t6_worker(i64 %id) {
entry:
  %chp = call ptr @word(i64 0)
  %ch = load i64, ptr %chp, align 8
  %prod = icmp slt i64 %id, 4
  br i1 %prod, label %ploop, label %c
ploop:
  %i = phi i64 [ 0, %entry ], [ %i1, %pb ]
  %m = icmp slt i64 %i, 20000
  br i1 %m, label %pb, label %pdone
pb:
  %v0 = mul i64 %id, 1000000
  %v1 = add i64 %v0, %i
  %v = call i64 @int(i64 %v1)
  %s = call i64 @rg_pra_queue_put(i64 %v, i64 %ch)
  %i1 = add i64 %i, 1
  br label %ploop
pdone:
  ret void
c:
  %last = alloca [4 x i64], align 8
  call void @llvm.memset.p0.i64(ptr %last, i8 -1, i64 32, i1 false)
  %tp = call ptr @word(i64 5)
  %waits = icmp slt i64 %id, 6
  %some = call i64 @rg_ctor_Some()
  br label %cloop
cloop:
  %ticket = atomicrmw add ptr %tp, i64 1 acq_rel
  %more = icmp slt i64 %ticket, 80000
  br i1 %more, label %take, label %cdone
take:
  br i1 %waits, label %recv, label %try
recv:
  %rv = call i64 @rg_pra_queue_taken(i64 %ch)
  br label %got
try:
  %rr = call i64 @rg_pra_queue_tried(i64 %ch)
  %issome = call i1 @is_ctor(i64 %rr, i64 %some)
  br i1 %issome, label %part, label %empty
empty:
  %dn = call i64 @rg_value_dec(i64 %rr)
  call void @__rg_pal_yield()
  br label %try
part:
  %pv = call i64 @rg_part(i64 %rr, i64 0)
  %ds = call i64 @rg_value_dec(i64 %rr)
  br label %got
got:
  %item = phi i64 [ %rv, %recv ], [ %pv, %part ]
  %cv = call i64 @int_of(i64 %item)
  %pr = udiv i64 %cv, 1000000
  %seq = urem i64 %cv, 1000000
  %prok = icmp ult i64 %pr, 4
  br i1 %prok, label %order, label %bad
order:
  %lp = getelementptr inbounds [4 x i64], ptr %last, i64 0, i64 %pr
  %lv = load i64, ptr %lp, align 8
  %inc = icmp sgt i64 %seq, %lv
  store i64 %seq, ptr %lp, align 8
  br i1 %inc, label %count, label %bad
bad:
  call void @add_error()
  br label %count
count:
  %s6 = call ptr @word(i64 6)
  %o6 = atomicrmw add ptr %s6, i64 %cv monotonic
  %sq = mul i64 %seq, %seq
  %s7 = call ptr @word(i64 7)
  %o7 = atomicrmw add ptr %s7, i64 %sq monotonic
  %s8 = call ptr @word(i64 8)
  %o8 = atomicrmw add ptr %s8, i64 1 monotonic
  br label %cloop
cdone:
  ret void
}

define internal i1 @t6() {
entry:
  call void @reset()
  %live0 = call i64 @rg_live_total()
  %ch = call i64 @rg_pra_queue_made()
  %chp = call ptr @word(i64 0)
  store i64 %ch, ptr %chp, align 8
  call void @team_run(i64 ptrtoint (ptr @t6_worker to i64), i64 8)
  %ep = call ptr @word(i64 3)
  %errors = load i64, ptr %ep, align 8
  %np = call ptr @word(i64 8)
  %taken = load i64, ptr %np, align 8
  %s6 = call ptr @word(i64 6)
  %sum = load i64, ptr %s6, align 8
  %s7 = call ptr @word(i64 7)
  %sq = load i64, ptr %s7, align 8
  ; nothing is left in the queue
  %rest = call i64 @rg_pra_queue_tried(i64 %ch)
  %some = call i64 @rg_ctor_Some()
  %left = call i1 @is_ctor(i64 %rest, i64 %some)
  %dr = call i64 @rg_value_dec(i64 %rest)
  %dc = call i64 @rg_value_dec(i64 %ch)
  %live1 = call i64 @rg_live_total()
  ; producers 0..3, i in 0..19999: sum = 20000 * 1000000 * (0+1+2+3) + 4 * (19999 * 20000 / 2)
  %want_sum = add i64 120000000000, 799960000
  ; sum of i^2 for i in 0..19999, four times
  %want_sq = mul i64 4, 2666466670000
  %b = call i1 @must(ptr @why_19, i64 %errors, i64 0)
  %c = call i1 @must(ptr @why_20, i64 %taken, i64 80000)
  %d = call i1 @must(ptr @why_21, i64 %sum, i64 %want_sum)
  %e = call i1 @must(ptr @why_22, i64 %sq, i64 %want_sq)
  %is_f = xor i1 %left, true
  %f = call i1 @holds(i1 %is_f, ptr @why_23, i64 %taken, i64 80000)
  %g = call i1 @must(ptr @why_5, i64 %live1, i64 %live0)
  %bc = and i1 %b, %c
  %de = and i1 %d, %e
  %fg = and i1 %f, %g
  %bcde = and i1 %bc, %de
  %all = and i1 %bcde, %fg
  ret i1 %all
}

; ── TB ──────────────────────────────────────────────
; Word 52: the mark of the thread that ran last. A thread of the test counts itself out of the
; threads, sets the state of its record to 0 and leaves its region to the next, as a worker that ends does, writes its mark and ends.
; It holds no cell, so it was never counted awake.
@rg_threads = external global i64
@rg_live = external global i64

define void @tb_line(i64 %x) {
  %t = atomicrmw sub ptr @rg_threads, i64 1 acq_rel
  %k = call i64 @rg_slot()
  %reg = shl i64 %k, 12
  %st = add i64 %reg, 128
  %stp = inttoptr i64 %st to ptr
  store atomic i32 0, ptr %stp release, align 4
  call void @rg_region_left(i64 %reg)
  %p = call ptr @word(i64 52)
  store atomic i64 %x, ptr %p release, align 8
  ret void
}

; 1 when word 52 holds x and the region of slot k has ended, within 5 s.
define internal i1 @tb_ended(i64 %x, i64 %k) {
entry:
  %t0 = call i64 @now_ns()
  %reg = shl i64 %k, 12
  %ap = add i64 %reg, 8
  %app = inttoptr i64 %ap to ptr
  %p = call ptr @word(i64 52)
  br label %wait
wait:
  %m = load atomic i64, ptr %p acquire, align 8
  %a = load atomic i32, ptr %app acquire, align 4
  %marked = icmp eq i64 %m, %x
  %gone = icmp eq i32 %a, 0
  %both = and i1 %marked, %gone
  br i1 %both, label %yes, label %late
late:
  %t = call i64 @now_ns()
  %el = sub i64 %t, %t0
  %over = icmp sgt i64 %el, 5000000000
  br i1 %over, label %no, label %y
y:
  call void @__rg_pal_yield()
  br label %wait
yes:
  ret i1 true
no:
  ret i1 false
}

; A thread ends; a thread started after it starts on its span, and ends too. The spans are used again in the order they ended, and a worker
; of the parts before ends when more have nothing to do than can run at once, so others may lie before it: threads are started, each ended before
; the next, until one has it, and there are no more to go through than there are spans (at_rest.c).
declare i64 @rg_unit_spans()
define internal i1 @tb() {
entry:
  %p = call ptr @word(i64 52)
  store atomic i64 0, ptr %p release, align 8
  %k1 = call i64 @rg_thread_start(i64 ptrtoint (ptr @tb_line to i64), i64 1)
  %e1 = call i1 @tb_ended(i64 1, i64 %k1)
  %spans = call i64 @rg_unit_spans()
  %last = add i64 %spans, 1
  br i1 %e1, label %again, label %silent
again:
  %n = phi i64 [ 2, %entry ], [ %n1, %next ]
  %k2 = call i64 @rg_thread_start(i64 ptrtoint (ptr @tb_line to i64), i64 %n)
  %e2 = call i1 @tb_ended(i64 %n, i64 %k2)
  br i1 %e2, label %ended, label %silent
ended:
  %same = icmp eq i64 %k1, %k2
  br i1 %same, label %yes, label %next
next:
  %n1 = add i64 %n, 1
  %more = icmp sle i64 %n1, %last
  br i1 %more, label %again, label %no
yes:
  ret i1 true
no:
  call void @wrong(ptr @why_36, i64 %last, i64 %k1)
  ret i1 false
silent:
  %at = phi i64 [ 1, %entry ], [ %n, %again ]
  call void @wrong(ptr @why_37, i64 %at, i64 %k1)
  ret i1 false
}

; ── TC ──────────────────────────────────────────────
; Work offered: a new block, which `finish` lets go.
define tailcc i64 @tc_one(i64 %f) {
  %xv = call i64 @rg_part(i64 %f, i64 0)
  %o = call i64 @rg_obj(i64 0, i64 %xv, i64 0)
  ret i64 %o
}

define void @tc_worker(i64 %id) {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %body ]
  %more = icmp slt i64 %i, 20000
  br i1 %more, label %body, label %done
body:
  %iv = call i64 @int(i64 %i)
  %f = call i64 @closure(i64 ptrtoint (ptr @tc_one to i64), i64 %iv)
  %h = call i64 @offered(i64 %f)
  %df = call i64 @rg_value_dec(i64 %f)
  %u = call i64 @finished(i64 %h)
  %dh = call i64 @rg_value_dec(i64 %h)
  %i1 = add i64 %i, 1
  br label %loop
done:
  ret void
}

define internal i1 @tc() {
  %live0 = call i64 @rg_live_total()
  call void @team_run(i64 ptrtoint (ptr @tc_worker to i64), i64 8)
  call void @rg_work_settle()
  %live1 = call i64 @rg_live_total()
  %same = call i1 @must(ptr @why_8, i64 %live1, i64 %live0)
  ret i1 %same
}

; ── TD ──────────────────────────────────────────────
; The first piece: busies itself for a time its captured Int gives (0 to 300 turns, so the end of a
; job meets the waits of the others at every distance) and gives a new block.
define tailcc i64 @td_inner(i64 %f) {
entry:
  %xv = call i64 @rg_part(i64 %f, i64 0)
  %x = call i64 @int_of(i64 %xv)
  %turns = urem i64 %x, 301
  br label %busy
busy:
  %i = phi i64 [ 0, %entry ], [ %i1, %busy ]
  %i1 = add i64 %i, 1
  %more = icmp slt i64 %i1, %turns
  br i1 %more, label %busy, label %made
made:
  %o = call i64 @rg_obj(i64 0, i64 %xv, i64 0)
  ret i64 %o
}

; A piece with one of its own: offered, and finished by the thread that runs this one. It gives unit.
define tailcc i64 @td_outer(i64 %f) {
  %xv = call i64 @rg_part(i64 %f, i64 0)
  %x = call i64 @int_of(i64 %xv)
  %y = mul i64 %x, 7
  %yv = call i64 @int(i64 %y)
  %fi = call i64 @closure(i64 ptrtoint (ptr @td_inner to i64), i64 %yv)
  %h = call i64 @offered(i64 %fi)
  %d = call i64 @rg_value_dec(i64 %fi)
  %u = call i64 @finished(i64 %h)
  %g = call i64 @rg_value_dec(i64 %h)
  ret i64 0
}

; Round i: the piece with one of its own, then a second, which may end before or after it; the second and the first
; finished here, the last offered first.
define internal void @td_waits(i64 %i) {
  %iv = call i64 @int(i64 %i)
  %f1 = call i64 @closure(i64 ptrtoint (ptr @td_outer to i64), i64 %iv)
  %h1 = call i64 @offered(i64 %f1)
  %d1 = call i64 @rg_value_dec(i64 %f1)
  %f2 = call i64 @closure(i64 ptrtoint (ptr @td_inner to i64), i64 %iv)
  %h2 = call i64 @offered(i64 %f2)
  %d2 = call i64 @rg_value_dec(i64 %f2)
  %u2 = call i64 @finished(i64 %h2)
  %g2 = call i64 @rg_value_dec(i64 %h2)
  %u1 = call i64 @finished(i64 %h1)
  %g1 = call i64 @rg_value_dec(i64 %h1)
  ret void
}

; Round i: a turn started, which nobody waits for; at each 64th all before it end first. A turn has a thread of its own from its start (16 R15), so
; as many started at once as the processor of this thread goes on would each make one: 20 000 rounds took up to two thousand on one processor.
define internal void @td_started(i64 %i) {
entry:
  %k = and i64 %i, 63
  %full = icmp eq i64 %k, 63
  br i1 %full, label %settle, label %start
settle:
  call void @rg_work_settle()
  br label %start
start:
  %iv = call i64 @int(i64 %i)
  %f = call i64 @closure(i64 ptrtoint (ptr @td_inner to i64), i64 %iv)
  %u = call i64 @rg_start(i64 %f)
  %d = call i64 @rg_value_dec(i64 %f)
  ret void
}

define internal void @td_rounds(i64 %fn, i64 %n) {
entry:
  %f = inttoptr i64 %fn to ptr
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %body ]
  %more = icmp slt i64 %i, %n
  br i1 %more, label %body, label %done
body:
  call void %f(i64 %i)
  %i1 = add i64 %i, 1
  br label %loop
done:
  ret void
}

define internal i1 @td() {
  %live0 = call i64 @rg_live_total()
  call void @td_rounds(i64 ptrtoint (ptr @td_waits to i64), i64 60000)
  call void @td_rounds(i64 ptrtoint (ptr @td_started to i64), i64 20000)
  call void @rg_work_settle()
  %live1 = call i64 @rg_live_total()
  %same = call i1 @must(ptr @why_0, i64 %live1, i64 %live0)
  ret i1 %same
}

; ── TE ──────────────────────────────────────────────
@te_queue = internal global i64 0

define internal void @te_busy(i64 %turns) {
entry:
  br label %busy
busy:
  %i = phi i64 [ 0, %entry ], [ %i1, %busy ]
  %i1 = add i64 %i, 1
  %more = icmp slt i64 %i1, %turns
  br i1 %more, label %busy, label %done
done:
  ret void
}

; The piece of round x: busies itself (x mod 61 turns), sends Int x through the queue of TE, and
; busies itself again (7 x mod 31 turns); gives unit. Both times are short: the main thread often
; finds the number waiting and offers the next piece at once, while this job ends, so the worker
; that ends it and the main thread meet on the offer list at every small distance.
define tailcc i64 @te_piece(i64 %f) {
  %xv = call i64 @rg_part(i64 %f, i64 0)
  %x = call i64 @int_of(i64 %xv)
  %t1 = urem i64 %x, 61
  call void @te_busy(i64 %t1)
  %ch = load i64, ptr @te_queue, align 8
  %s = call i64 @rg_pra_queue_put(i64 %xv, i64 %ch)
  %x7 = mul i64 %x, 7
  %t2 = urem i64 %x7, 31
  call void @te_busy(i64 %t2)
  ret i64 0
}

; The handle of the piece offered in the round before, 0 when none.
@te_before = internal global i64 0

; The piece of the round before finished, and the handle h in its place.
define internal void @te_kept(i64 %h) {
entry:
  %b = load i64, ptr @te_before, align 8
  store i64 %h, ptr @te_before, align 8
  %none = icmp eq i64 %b, 0
  br i1 %none, label %done, label %ends
ends:
  %u = call i64 @finished(i64 %b)
  %g = call i64 @rg_value_dec(i64 %b)
  br label %done
done:
  ret void
}

; Round i: its number sent by a piece offered or by a turn started, then received here. The piece is finished
; after the number of the next round has come, so its end meets that round.
define internal i1 @te_round(i64 %i, i1 %offers) {
entry:
  %iv = call i64 @int(i64 %i)
  %f = call i64 @closure(i64 ptrtoint (ptr @te_piece to i64), i64 %iv)
  br i1 %offers, label %offer, label %start
offer:
  %h = call i64 @offered(i64 %f)
  br label %sent
start:
  %u = call i64 @rg_start(i64 %f)
  br label %sent
sent:
  %hk = phi i64 [ %h, %offer ], [ 0, %start ]
  %d = call i64 @rg_value_dec(i64 %f)
  %ch = load i64, ptr @te_queue, align 8
  %got = call i64 @rg_pra_queue_taken(i64 %ch)
  call void @te_kept(i64 %hk)
  %same = call i1 @must(ptr @why_9, i64 %got, i64 %iv)
  ret i1 %same
}

define internal i1 @te() {
entry:
  %live0 = call i64 @rg_live_total()
  %ch = call i64 @rg_pra_queue_made()
  store i64 %ch, ptr @te_queue, align 8
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %body ]
  %ok = phi i1 [ true, %entry ], [ %ok1, %body ]
  %more = icmp slt i64 %i, 400000
  br i1 %more, label %body, label %done
body:
  %offers = icmp slt i64 %i, 200000
  %r = call i1 @te_round(i64 %i, i1 %offers)
  %ok1 = and i1 %ok, %r
  %i1 = add i64 %i, 1
  br label %loop
done:
  call void @te_kept(i64 0)
  call void @rg_work_settle()
  %dc = call i64 @rg_value_dec(i64 %ch)
  %live1 = call i64 @rg_live_total()
  %same = call i1 @must(ptr @why_1, i64 %live1, i64 %live0)
  %all = and i1 %ok, %same
  ret i1 %all
}

; ── T7 ───────────────────────────────────────────────────────
; Words 8 and 9: lines done and lines that ran on a worker; word 10: pieces of
; work offered that ran; word 11: the slot of the outer job; words 12-14: the
; slots of the lines it runs together, each written when its line ran.

; Whether another thread can run beside one that does not wait: a worker is called to a processor that is free, so with one processor none is.
define internal i1 @t7_beside_it() {
  %n = call i64 @__rg_pal_processors()
  %more = icmp sgt i64 %n, 1
  ret i1 %more
}

; The first thread waits until word i is written, at most 5 s: what writes it can only run on a worker. Where none can, it does not wait.
define internal void @t7_written(i64 %i) {
entry:
  %t0 = call i64 @now_ns()
  %p = call ptr @word(i64 %i)
  %can = call i1 @t7_beside_it()
  br i1 %can, label %look, label %done
look:
  %v = load atomic i64, ptr %p acquire, align 8
  %there = icmp ne i64 %v, 0
  br i1 %there, label %done, label %time
time:
  %t = call i64 @now_ns()
  %d = sub i64 %t, %t0
  %late = icmp sgt i64 %d, 5000000000
  br i1 %late, label %done, label %rest
rest:
  call void @__rg_pal_sleep_ns(i64 50000)
  br label %look
done:
  ret void
}

; Line x: counts itself and gives Int 2 x. A line of the first thread waits until one has run on a
; worker: the thread that offers a line may take it back before a worker comes, so without the wait how
; many run on a worker is the system's to say.
define tailcc i64 @t7_double(i64 %f) {
entry:
  %xv = call i64 @rg_part(i64 %f, i64 0)
  %x = call i64 @int_of(i64 %xv)
  %slot = call i64 @rg_slot()
  %main = load i64, ptr @main_slot, align 8
  %onw = icmp ne i64 %slot, %main
  br i1 %onw, label %worker, label %first
worker:
  %w9 = call ptr @word(i64 9)
  %o9 = atomicrmw add ptr %w9, i64 1 release
  br label %count
first:
  call void @t7_written(i64 9)
  br label %count
count:
  %w8 = call ptr @word(i64 8)
  %o8 = atomicrmw add ptr %w8, i64 1 monotonic
  %d = shl i64 %x, 1
  %r = call i64 @int(i64 %d)
  ret i64 %r
}

; A turn started: counts itself and gives a new block, which nobody holds.
define tailcc i64 @t7_started(i64 %f) {
  %xv = call i64 @rg_part(i64 %f, i64 0)
  %o = call i64 @rg_obj(i64 0, i64 %xv, i64 0)
  %w = call ptr @word(i64 10)
  %c = atomicrmw add ptr %w, i64 1 monotonic
  ret i64 %o
}

; A line run together from inside a job: keeps its slot in word 12 + x.
define tailcc i64 @t7_inner(i64 %f) {
  %xv = call i64 @rg_part(i64 %f, i64 0)
  %x = call i64 @int_of(i64 %xv)
  %s = call i64 @rg_slot()
  %wi = add i64 %x, 12
  %p = call ptr @word(i64 %wi)
  store i64 %s, ptr %p, align 8
  ret i64 %xv
}

; The outer job: keeps its slot in word 11 and runs three inner lines together.
define tailcc i64 @t7_outer(i64 %f) {
  %s = call i64 @rg_slot()
  %p = call ptr @word(i64 11)
  store atomic i64 %s, ptr %p release, align 8
  %t = call i64 @closures(i64 ptrtoint (ptr @t7_inner to i64), i64 3, i64 0)
  %out = call i64 @together(i64 %t)
  %dt = call i64 @rg_value_dec(i64 %t)
  %do = call i64 @rg_value_dec(i64 %out)
  ret i64 1
}

; The line beside it: waits until the outer job has begun, so another thread runs that one.
define tailcc i64 @t7_beside(i64 %f) {
  call void @t7_written(i64 11)
  ret i64 1
}

define internal i1 @t7() {
entry:
  call void @reset()
  %live0 = call i64 @rg_live_total()
  ; 40 lines run together
  %t = call i64 @closures(i64 ptrtoint (ptr @t7_double to i64), i64 40, i64 0)
  %out = call i64 @together(i64 %t)
  br label %cl
cl:
  %j = phi i64 [ 0, %entry ], [ %j1, %clb ]
  %okc = phi i1 [ true, %entry ], [ %okc2, %clb ]
  %jm = icmp slt i64 %j, 40
  br i1 %jm, label %clb, label %offer
clb:
  %r = call i64 @rg_part(i64 %out, i64 %j)
  %j2 = shl i64 %j, 1
  %want = call i64 @int(i64 %j2)
  %same = call i1 @must(ptr @why_24, i64 %r, i64 %want)
  %okc2 = and i1 %okc, %same
  %j1 = add i64 %j, 1
  br label %cl
offer:
  %dt = call i64 @rg_value_dec(i64 %t)
  %do = call i64 @rg_value_dec(i64 %out)
  %w8 = call ptr @word(i64 8)
  %done = load i64, ptr %w8, align 8
  %alldone = call i1 @must(ptr @why_25, i64 %done, i64 40)
  %w9 = call ptr @word(i64 9)
  %onw = load i64, ptr %w9, align 8
  %any = icmp sgt i64 %onw, 0
  %can = call i1 @t7_beside_it()
  %is_some = icmp eq i1 %any, %can
  %can_n = zext i1 %can to i64
  %some = call i1 @holds(i1 %is_some, ptr @why_26, i64 %onw, i64 %can_n)
  %none0 = call i64 @nothing_on_offer()
  %quiet0 = call i1 @must(ptr @why_27, i64 %none0, i64 6)
  br label %ol
ol:
  ; 20 turns started; start leaves the function value to its caller
  %k = phi i64 [ 0, %offer ], [ %k1, %olb ]
  %km = icmp slt i64 %k, 20
  br i1 %km, label %olb, label %settle
olb:
  %kv = call i64 @int(i64 %k)
  %f = call i64 @closure(i64 ptrtoint (ptr @t7_started to i64), i64 %kv)
  %of = call i64 @rg_start(i64 %f)
  %df = call i64 @rg_value_dec(i64 %f)
  %k1 = add i64 %k, 1
  br label %ol
settle:
  call void @rg_work_settle()
  %w10 = call ptr @word(i64 10)
  %offered = load i64, ptr %w10, align 8
  %allran = call i1 @must(ptr @why_28, i64 %offered, i64 20)
  %none1 = call i64 @nothing_on_offer()
  %quiet1 = call i1 @must(ptr @why_29, i64 %none1, i64 6)
  ; lines run together from a job on a worker
  %nt = call i64 @rg_tuple_new(i64 2)
  %na = call i64 @rg_parts_at(i64 %nt)
  %np0 = inttoptr i64 %na to ptr
  %f0 = call i64 @closure(i64 ptrtoint (ptr @t7_beside to i64), i64 1)
  store i64 %f0, ptr %np0, align 8
  %np1 = getelementptr inbounds i64, ptr %np0, i64 1
  %f1 = call i64 @closure(i64 ptrtoint (ptr @t7_outer to i64), i64 1)
  store i64 %f1, ptr %np1, align 8
  %nout = call i64 @together(i64 %nt)
  %dnt = call i64 @rg_value_dec(i64 %nt)
  %dno = call i64 @rg_value_dec(i64 %nout)
  %w11 = call ptr @word(i64 11)
  %outer = load i64, ptr %w11, align 8
  %mainw = load i64, ptr @main_slot, align 8
  %aside = icmp ne i64 %outer, %mainw
  %is_outerw = icmp eq i1 %aside, %can
  %outerw = call i1 @holds(i1 %is_outerw, ptr @why_30, i64 %outer, i64 %mainw)
  %w12 = call ptr @word(i64 12)
  %i0 = load i64, ptr %w12, align 8
  %w13 = call ptr @word(i64 13)
  %i1 = load i64, ptr %w13, align 8
  %w14 = call ptr @word(i64 14)
  %i2 = load i64, ptr %w14, align 8
  %is_s0 = icmp ne i64 %i0, 0
  %s0 = call i1 @holds(i1 %is_s0, ptr @why_31, i64 %i0, i64 0)
  %is_s1 = icmp ne i64 %i1, 0
  %s1 = call i1 @holds(i1 %is_s1, ptr @why_31, i64 %i1, i64 1)
  %is_s2 = icmp ne i64 %i2, 0
  %s2 = call i1 @holds(i1 %is_s2, ptr @why_31, i64 %i2, i64 2)
  %live1 = call i64 @rg_live_total()
  %liveok = call i1 @must(ptr @why_6, i64 %live1, i64 %live0)
  %a1 = and i1 %okc, %alldone
  %a2 = and i1 %a1, %some
  %a3 = and i1 %a2, %allran
  %a4 = and i1 %a3, %outerw
  %a5 = and i1 %a4, %s0
  %a6 = and i1 %a5, %s1
  %a7 = and i1 %a6, %s2
  %a8 = and i1 %a7, %liveok
  %a9 = and i1 %a8, %quiet0
  %a10 = and i1 %a9, %quiet1
  ret i1 %a10
}

; ── T8 ───────────────────────────────────────────────────────
; Word 0: a place of a reply. Thread 0 sleeps 20 ms, then answers it with Int 9, or closes it.
define void @t8_answers(i64 %id) {
  call void @__rg_pal_sleep_ns(i64 20000000)
  %pp = call ptr @word(i64 0)
  %p = load i64, ptr %pp, align 8
  %s = call i64 @rg_reply_put(i64 19, i64 %p)
  ret void
}

define void @t8_closes(i64 %id) {
  call void @__rg_pal_sleep_ns(i64 20000000)
  %pp = call ptr @word(i64 0)
  %p = load i64, ptr %pp, align 8
  %s = call i64 @rg_reply_closed(i64 %p)
  ret void
}

; A new place of a reply, kept in word 0.
define internal i64 @t8_place() {
  %p = call i64 @rg_reply_made()
  %pp = call ptr @word(i64 0)
  store i64 %p, ptr %pp, align 8
  ret i64 %p
}

; r is Err why.
define internal i1 @is_err_of(i64 %r, i64 %why) {
  %err = call i64 @rg_ctor_Err()
  %iserr = call i1 @is_ctor(i64 %r, i64 %err)
  %p = call i64 @rg_part(i64 %r, i64 0)
  %same = icmp eq i64 %p, %why
  %b = and i1 %iserr, %same
  ret i1 %b
}

; What place p gives within ms milliseconds is Ok 9 (kind 1), Err Timeout (0) or Err Stopped (2), and the
; wait lasts from least to most nanoseconds.
define internal i1 @t8_gives(i64 %p, i64 %ms, i64 %kind, i64 %least, i64 %most) {
entry:
  %t0 = call i64 @now_ns()
  %r = call i64 @rg_reply_taken_within(i64 %p, i64 %ms)
  %t1 = call i64 @now_ns()
  %el = sub i64 %t1, %t0
  %long = icmp sge i64 %el, %least
  %short = icmp slt i64 %el, %most
  %tmo = call i64 @rg_ctor_alone_Timeout()
  %stp = call i64 @rg_ctor_alone_Stopped()
  %late = icmp eq i64 %kind, 0
  %why = select i1 %late, i64 %tmo, i64 %stp
  %answered = icmp eq i64 %kind, 1
  br i1 %answered, label %ok, label %no
ok:
  %isok = call i1 @is_ok_of(i64 %r, i64 19)
  br label %out
no:
  %isno = call i1 @is_err_of(i64 %r, i64 %why)
  br label %out
out:
  %said = phi i1 [ %isok, %ok ], [ %isno, %no ]
  %d = call i64 @rg_value_dec(i64 %r)
  %answer = call i1 @holds(i1 %said, ptr @why_32, i64 %kind, i64 %ms)
  %within = and i1 %long, %short
  %time = call i1 @holds(i1 %within, ptr @why_33, i64 %el, i64 %ms)
  %b2 = and i1 %answer, %time
  ret i1 %b2
}

; r is Ok v for the Int v.
define internal i1 @is_ok_of(i64 %r, i64 %v) {
  %ok = call i64 @rg_ctor_Ok()
  %isok = call i1 @is_ctor(i64 %r, i64 %ok)
  %p = call i64 @rg_part(i64 %r, i64 0)
  %same = icmp eq i64 %p, %v
  %b = and i1 %isok, %same
  ret i1 %b
}

define internal i1 @t8() {
entry:
  call void @reset()
  %live0 = call i64 @rg_live_total()
  ; a place that waits: Err Timeout after about the time asked, and at once with a limit of 0
  %p1 = call i64 @t8_place()
  %w1 = call i1 @t8_gives(i64 %p1, i64 60, i64 0, i64 50000000, i64 1000000000)
  %w2 = call i1 @t8_gives(i64 %p1, i64 0, i64 0, i64 0, i64 50000000)
  ; answered by another thread 20 ms into a wait of 2 s: the wait ends, and the reply stays
  call void @team_go(i64 ptrtoint (ptr @t8_answers to i64), i64 1)
  %w3 = call i1 @t8_gives(i64 %p1, i64 2000, i64 1, i64 0, i64 1000000000)
  call void @team_wait()
  %w4 = call i1 @t8_gives(i64 %p1, i64 0, i64 1, i64 0, i64 50000000)
  ; an answered place is never closed, nor answered again
  %c1 = call i64 @rg_reply_closed(i64 %p1)
  %c2 = call i64 @rg_reply_put(i64 21, i64 %p1)
  %w5 = call i1 @t8_gives(i64 %p1, i64 1000, i64 1, i64 0, i64 500000000)
  %d1 = call i64 @rg_value_dec(i64 %p1)
  ; closed by another thread 20 ms into a wait of 2 s: Err Stopped then, and at once afterwards
  %p2 = call i64 @t8_place()
  call void @team_go(i64 ptrtoint (ptr @t8_closes to i64), i64 1)
  %w6 = call i1 @t8_gives(i64 %p2, i64 2000, i64 2, i64 0, i64 1000000000)
  call void @team_wait()
  %w7 = call i1 @t8_gives(i64 %p2, i64 0, i64 2, i64 0, i64 50000000)
  ; a closed place is never answered: what is put there is let go
  %c3 = call i64 @rg_reply_put(i64 19, i64 %p2)
  %w8 = call i1 @t8_gives(i64 %p2, i64 1000, i64 2, i64 0, i64 500000000)
  %d2 = call i64 @rg_value_dec(i64 %p2)
  %live1 = call i64 @rg_live_total()
  %liveok = call i1 @must(ptr @why_7, i64 %live1, i64 %live0)
  %a1 = and i1 %w1, %w2
  %a2 = and i1 %a1, %w3
  %a3 = and i1 %a2, %w4
  %a4 = and i1 %a3, %w5
  %a5 = and i1 %a4, %w6
  %a6 = and i1 %a5, %w7
  %a7 = and i1 %a6, %w8
  %a8 = and i1 %a7, %liveok
  ret i1 %a8
}

; ── TA (printed "ok TA") ─────────────────────────────────────
; Large blocks go back to the shard that made them (heap.ll). The main thread
; makes 64 blocks of 6 000 bytes (class 8 KiB) and fills them; threads 0-3
; free them at once (thread k frees blocks k, k + 4, ...), so four threads
; push on the remote list of slot 0 at the same moment. The main thread then
; makes 64 blocks again, and what it holds of the system must be no more than after the first 64 (no new
; memory; which free memory it is given is for the heap to say), and the contents of every block must have been whole when it was
; freed. 200 rounds. Words 14 to 77 hold the blocks; word 3 counts errors;
; word 78 is the round.
define void @ta_worker(i64 %id) {
entry:
  %rp = call ptr @word(i64 78)
  %round = load atomic i64, ptr %rp acquire, align 8
  br label %loop
loop:
  %i = phi i64 [ %id, %entry ], [ %i1, %free ]
  %m = icmp slt i64 %i, 64
  br i1 %m, label %body, label %done
body:
  %ci = add i64 %i, 14
  %cp = call ptr @word(i64 %ci)
  %b = load i64, ptr %cp, align 8
  %pat0 = mul i64 %round, 1000
  %pat = add i64 %pat0, %i
  %ok = call i1 @check(i64 %b, i64 750, i64 %pat)
  br i1 %ok, label %free, label %bad
bad:
  call void @add_error()
  br label %free
free:
  call void @rg_free(i64 %b)
  %i1 = add i64 %i, 4
  br label %loop
done:
  ret void
}

define internal i1 @ta() {
entry:
  call void @reset()
  %s = call i64 @rg_slot()
  %hp = call ptr @rg_rec_held(i64 %s)
  br label %round
round:
  %r = phi i64 [ 0, %entry ], [ %r1, %go ]
  %most = phi i64 [ 0, %entry ], [ %m1, %go ]
  %miss = phi i64 [ 0, %entry ], [ %miss1, %go ]
  %more = icmp slt i64 %r, 200
  br i1 %more, label %mloop, label %end
mloop:
  %i = phi i64 [ 0, %round ], [ %i1, %mbody ]
  %mi = icmp slt i64 %i, 64
  br i1 %mi, label %mbody, label %go
mbody:
  %b = call i64 @rg_alloc(i64 6000)
  %pat0 = mul i64 %r, 1000
  %pat = add i64 %pat0, %i
  call void @fill(i64 %b, i64 750, i64 %pat)
  %ci = add i64 %i, 14
  %cp = call ptr @word(i64 %ci)
  store i64 %b, ptr %cp, align 8
  %i1 = add i64 %i, 1
  br label %mloop
go:
  %held = load i64, ptr %hp, align 8
  %first = icmp eq i64 %r, 0
  %m1 = select i1 %first, i64 %held, i64 %most
  %grown = icmp sgt i64 %held, %m1
  %one = zext i1 %grown to i64
  %miss1 = add i64 %miss, %one
  %rp = call ptr @word(i64 78)
  store atomic i64 %r, ptr %rp release, align 8
  call void @team_run(i64 ptrtoint (ptr @ta_worker to i64), i64 4)
  %r1 = add i64 %r, 1
  br label %round
end:
  %ep = call ptr @word(i64 3)
  %errs = load i64, ptr %ep, align 8
  %noerr = call i1 @must(ptr @why_34, i64 %errs, i64 0)
  %nomiss = call i1 @must(ptr @why_35, i64 %miss, i64 0)
  %ok = and i1 %noerr, %nomiss
  ret i1 %ok
}

; ── The program ──────────────────────────────────────────────
; How many threads of its own the test has started that have not ended: the eight, once they are there.
@own_threads = internal global i64 0
declare i64 @rg_unit_rests(i64)

; Says "ok T<n>" when ok and the threads come to rest with each count that of the threads in the states it names (at_rest.c, which says the
; words when not), else "FAILED T<n>" and ends the run with status 1.
define internal void @report(i1 %ok, i64 %n) {
  br i1 %ok, label %rests, label %bad
rests:
  %own = load i64, ptr @own_threads, align 8
  %r = call i64 @rg_unit_rests(i64 %own)
  %right = icmp ne i64 %r, 0
  br i1 %right, label %good, label %bad
good:
  call void @say(ptr @msg_ok, i64 4, i64 %n)
  ret void
bad:
  call void @say(ptr @msg_fail, i64 8, i64 %n)
  call void @__rg_pal_exit(i64 1)
  unreachable
}

define i64 @rg_program_main() {
entry:
  %ms = call i64 @rg_slot()
  store i64 %ms, ptr @main_slot, align 8
  %rd = call i1 @td()
  call void @report(i1 %rd, i64 20)
  %re = call i1 @te()
  call void @report(i1 %re, i64 21)
  ; a thread that does not start fails T3, which checks the slots
  %team = call i1 @team_start()
  br i1 %team, label %tests, label %noteam
noteam:
  call void @wrong(ptr @why_38, i64 0, i64 8)
  call void @report(i1 false, i64 3)
  unreachable
tests:
  store i64 8, ptr @own_threads, align 8
  %r1 = call i1 @t1()
  call void @report(i1 %r1, i64 1)
  %r2 = call i1 @t2()
  call void @report(i1 %r2, i64 2)
  %r3 = call i1 @t3()
  call void @report(i1 %r3, i64 3)
  %r4 = call i1 @t4()
  call void @report(i1 %r4, i64 4)
  %r6 = call i1 @t6()
  call void @report(i1 %r6, i64 6)
  %r8 = call i1 @t8()
  call void @report(i1 %r8, i64 8)
  %ra = call i1 @ta()
  call void @report(i1 %ra, i64 17)
  %rb = call i1 @tb()
  call void @report(i1 %rb, i64 18)
  %r7 = call i1 @t7()
  call void @report(i1 %r7, i64 7)
  %r5 = call i1 @t5()
  call void @report(i1 %r5, i64 5)
  %rc = call i1 @tc()
  call void @report(i1 %rc, i64 19)
  call void @say_processors()
  %w = call i64 @__rg_pal_write(i64 1, i64 ptrtoint (ptr @msg_all to i64), i64 11)
  ret i64 0
}
