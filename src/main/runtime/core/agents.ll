; ============================================================
; src/main/runtime/core/agents.ll
; Channels, jobs and agents (FR-COMP-009, FR-COMP-026 §6), and the entries that use them
; (core/entries.ll).
;
; A channel is a block [8, queue, head, lock, signal, closed, forever, tokens]: the queue is a value
; vector, the items waiting are those from index head to its length; lock is the mutex of this
; channel alone (threads.ll); the first half of signal is a number each put changes, the second the
; number of threads asleep on the channel with a limit of time; closed is 0, or the text a receive on
; the empty channel stops the program with (the stop of an agent closes its queues, FR-COMP-009
; point 4); forever is the same pair for the threads asleep with no limit, and tokens the number of
; those a put has counted awake again and that have not taken it yet. A receive on an empty channel
; sleeps on signal or forever, a put wakes one sleeper and a close wakes them all. A channel can also be named by an Int k: the global channel k (agents declared at
; top level), made on first use; the table of global channels has a lock of its own.
;
; A job runs a function value of no parameter (`code (f)`) on a worker thread, or at once on the
; calling thread; its handle is a heap object [7, cell, result]. Work offered (`offer`, 16 R15) goes
; to a worker, or waits in a list that workers take from. At most one worker for each processor the process may use runs work at once
; (`rg_run_claim`); a worker asleep in a wait lets its run go (`rg_wait_begin`), so the work offered
; runs on another worker meanwhile. A thread that waits runs no other work: it sleeps. The threads
; asleep in waits have no bound here: a worker is made when one is needed (threads.ll).
;
; One rule for a wait that cannot end (A177): `rg_awake` counts the threads that hold work of the
; program and are not asleep in a wait with no limit. A thread that would leave none awake, while no
; work is offered, waits for what nothing can ever send or end, and the program stops. A thread woken
; by what another did is counted awake again by that other, before the wake, so a thread about to
; run is never missed; one thread is the same rule with one thread.
;
; Agents are not here: their protocol is Ridgun of the runtime library (the prelude, 06), written
; over these channels, `offer` and `thread here`.
; ============================================================

declare i64 @rg_ld(i64)
declare void @rg_st(i64, i64)
declare i1 @rg_has_tag(i64, i64)
declare i64 @rg_w1(i64)
declare i64 @rg_w2(i64)
declare i64 @rg_obj(i64, i64, i64)
declare i64 @rg_vec(i64, i64, i64)
declare i64 @rg_vcap(i64)
declare i64 @rg_vdata(i64)
declare i64 @rg_vlen(i64)
declare void @rg_vset_len(i64, i64)
declare i64 @rg_alloc(i64)
declare void @rg_free(i64)
declare void @rg_copy(i64, i64, i64)
declare i64 @rg_list_alloc(i64, i64)
declare i64 @rg_list_at(i64, i64)
declare i64 @rg_llen(i64)
declare i64 @rg_apply0(i64)
declare i64 @rg_map_list(i64, i64)
declare i64 @rg_filter_list(i64, i64)
declare i64 @rg_clone(i64)
declare i64 @rg_drop(i64)
declare void @rg_fatal(ptr, i64)
declare void @rg_live_add(i64)
declare i64 @rg_str_data(i64)
declare i64 @rg_slen(i64)

; ── Channels ─────────────────────────────────────────────────

define internal i64 @rg_chan_new() {
  %h = call i64 @rg_vec(i64 8, i64 0, i64 8)
  %b = call i64 @rg_alloc(i64 72)
  call void @rg_st(i64 %b, i64 1)
  %o = add i64 %b, 8
  call void @rg_st(i64 %o, i64 8)
  %a1 = add i64 %o, 8
  call void @rg_st(i64 %a1, i64 %h)
  %a2 = add i64 %o, 16
  call void @rg_st(i64 %a2, i64 0)
  %a3 = add i64 %o, 24
  call void @rg_st(i64 %a3, i64 0)
  %a4 = add i64 %o, 32
  call void @rg_st(i64 %a4, i64 0)
  %a5 = add i64 %o, 40
  call void @rg_st(i64 %a5, i64 0)
  %a6 = add i64 %o, 48
  call void @rg_st(i64 %a6, i64 0)
  %a7 = add i64 %o, 56
  call void @rg_st(i64 %a7, i64 0)
  call void @rg_live_add(i64 1)
  ret i64 %o
}

; The global channels: a block of words, one per Int name, 0 until used.
@rg_globals = internal global i64 0
@rg_nglobals = internal global i64 0

; The channel named by v (left alone): v itself, or global channel k for
; the Int k. 0 when v is neither.
define internal i64 @rg_chan_of(i64 %v) {
entry:
  %ischan = call i1 @rg_has_tag(i64 %v, i64 8)
  br i1 %ischan, label %self, label %int
self:
  ret i64 %v
int:
  %bit = and i64 %v, 1
  %isint = icmp ne i64 %bit, 0
  br i1 %isint, label %global, label %none
none:
  ret i64 0
global:
  %k = ashr i64 %v, 1
  %neg = icmp slt i64 %k, 0
  br i1 %neg, label %none, label %room
room:
  %n = load i64, ptr @rg_nglobals, align 8
  %fits = icmp slt i64 %k, %n
  br i1 %fits, label %get, label %grow
grow:
  %k1 = add i64 %k, 1
  %n2 = shl i64 %n, 1
  %big = icmp sgt i64 %k1, %n2
  %nn0 = select i1 %big, i64 %k1, i64 %n2
  %small = icmp slt i64 %nn0, 16
  %nn = select i1 %small, i64 16, i64 %nn0
  %bytes = shl i64 %nn, 3
  %nb = call i64 @rg_alloc(i64 %bytes)
  call void @rg_zero(i64 %nb, i64 %bytes)
  %old = load i64, ptr @rg_globals, align 8
  %obytes = shl i64 %n, 3
  %hasold = icmp ne i64 %old, 0
  br i1 %hasold, label %move, label %set
move:
  call void @rg_copy(i64 %nb, i64 %old, i64 %obytes)
  call void @rg_free(i64 %old)
  br label %set
set:
  store i64 %nb, ptr @rg_globals, align 8
  store i64 %nn, ptr @rg_nglobals, align 8
  br label %get
get:
  %g = load i64, ptr @rg_globals, align 8
  %off = shl i64 %k, 3
  %a = add i64 %g, %off
  %c = call i64 @rg_ld(i64 %a)
  %made = icmp ne i64 %c, 0
  br i1 %made, label %have, label %make
make:
  ; a channel named by an Int is a global agent's: the compiler's start-up
  ; code (`build gagent chan instrs`) sends Int 0 to the channel it creates
  ; for it, meaning "no sink yet", and flush and `with agent` read that first
  %c2 = call i64 @rg_chan_new()
  call void @rg_st(i64 %a, i64 %c2)
  call void @rg_chan_put(i64 %c2, i64 1)
  ret i64 %c2
have:
  ret i64 %c
}

define internal void @rg_zero(i64 %p, i64 %n) {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %body ]
  %more = icmp slt i64 %i, %n
  br i1 %more, label %body, label %done
body:
  %a = add i64 %p, %i
  call void @rg_st(i64 %a, i64 0)
  %i1 = add i64 %i, 8
  br label %loop
done:
  ret void
}

; Put v (taken) at the end of channel c's queue.
define internal void @rg_chan_put(i64 %c, i64 %v) {
entry:
  %h = call i64 @rg_w1(i64 %c)
  %len = call i64 @rg_vlen(i64 %h)
  %cap = call i64 @rg_vcap(i64 %h)
  %full = icmp sge i64 %len, %cap
  br i1 %full, label %compact, label %put
compact:
  ; move the waiting items to the front, then grow when still full
  %head = call i64 @rg_w2(i64 %c)
  %d = call i64 @rg_vdata(i64 %h)
  %n = sub i64 %len, %head
  %hoff = shl i64 %head, 3
  %src = add i64 %d, %hoff
  %nbytes = shl i64 %n, 3
  call void @rg_copy(i64 %d, i64 %src, i64 %nbytes)
  call void @rg_vset_len(i64 %h, i64 %n)
  %ha = add i64 %c, 16
  call void @rg_st(i64 %ha, i64 0)
  %still = icmp sge i64 %n, %cap
  br i1 %still, label %grow, label %put
grow:
  %cap2 = shl i64 %cap, 1
  %bytes = shl i64 %cap2, 3
  %nd = call i64 @rg_alloc(i64 %bytes)
  call void @rg_copy(i64 %nd, i64 %d, i64 %nbytes)
  call void @rg_free(i64 %d)
  call void @rg_st(i64 %h, i64 %cap2)
  %da = add i64 %h, 8
  call void @rg_st(i64 %da, i64 %nd)
  br label %put
put:
  %l2 = call i64 @rg_vlen(i64 %h)
  %dd = call i64 @rg_vdata(i64 %h)
  %off = shl i64 %l2, 3
  %at = add i64 %dd, %off
  call void @rg_st(i64 %at, i64 %v)
  %l3 = add i64 %l2, 1
  call void @rg_vset_len(i64 %h, i64 %l3)
  ret void
}

; The number of items waiting in c.
define internal i64 @rg_chan_count(i64 %c) {
  %h = call i64 @rg_w1(i64 %c)
  %len = call i64 @rg_vlen(i64 %h)
  %head = call i64 @rg_w2(i64 %c)
  %n = sub i64 %len, %head
  ret i64 %n
}

; Take the item at position i of the waiting items of c (0 = the first).
define internal i64 @rg_chan_take(i64 %c, i64 %i) {
entry:
  %h = call i64 @rg_w1(i64 %c)
  %d = call i64 @rg_vdata(i64 %h)
  %len = call i64 @rg_vlen(i64 %h)
  %head = call i64 @rg_w2(i64 %c)
  %k = add i64 %head, %i
  %off = shl i64 %k, 3
  %a = add i64 %d, %off
  %v = call i64 @rg_ld(i64 %a)
  %first = icmp eq i64 %i, 0
  br i1 %first, label %front, label %middle
front:
  call void @rg_st(i64 %a, i64 0)
  %head1 = add i64 %head, 1
  %ha = add i64 %c, 16
  %empty = icmp sge i64 %head1, %len
  br i1 %empty, label %reset, label %advance
reset:
  call void @rg_vset_len(i64 %h, i64 0)
  call void @rg_st(i64 %ha, i64 0)
  ret i64 %v
advance:
  call void @rg_st(i64 %ha, i64 %head1)
  ret i64 %v
middle:
  ; close the gap
  %k1 = add i64 %k, 1
  %soff = shl i64 %k1, 3
  %src = add i64 %d, %soff
  %rest = sub i64 %len, %k1
  %bytes = shl i64 %rest, 3
  call void @rg_copy(i64 %a, i64 %src, i64 %bytes)
  %len1 = sub i64 %len, 1
  %lasto = shl i64 %len1, 3
  %lasta = add i64 %d, %lasto
  call void @rg_st(i64 %lasta, i64 0)
  call void @rg_vset_len(i64 %h, i64 %len1)
  ret i64 %v
}

@rg_msg_deadlock = private constant [78 x i8] c"every thread waits with no limit and no work is offered: nothing can ever send"

; ── Jobs ─────────────────────────────────────────────────────

; A job that has run at once: the handle [7, 0, result] of a job whose work is done. The function
; value (taken) is let go after it ran.
define internal i64 @rg_job_inline(i64 %f, i64 %x) {
  %r = call i64 @rg_apply0(i64 %f)
  %d = call i64 @rg_drop(i64 %f)
  %h = call i64 @rg_obj(i64 7, i64 0, i64 %r)
  ret i64 %h
}

; ── Jobs on worker threads (ADR-0014, step c) ────────────────
; A job cell is five words: [state, function, argument, result, waiters]. State 0 is running or
; waiting to run, 1 is done, 2 is running with nobody holding its handle any more (the worker then
; frees the result and the cell); waiters counts the threads asleep on it with no limit that the
; end of the job has not counted awake yet. The handle of a job on a worker is a heap value with tag
; 7 that holds the address of the cell; a job that ran at once keeps the tuple form above.
;
; Workers are threads of threads.ll; each has, in its record, a state (0 ended, 1 idle, 2 busy, 3
; being started), a flag word to sleep on and a box for the cell it must run. A job goes to an idle
; worker, or to a new thread, when fewer workers run than the processors (`rg_run_claim`), or else runs on
; the calling thread. A job started from a worker thread runs on that thread, so no job waits for a
; worker that is itself waiting. A worker with nothing to do, when as many workers are idle as can
; run at once, ends (A176), and its stack goes back to the system.

declare i64 @rg_slot()
declare ptr @rg_record_of(i64)
declare ptr @rg_rec_state(i64)
declare ptr @rg_rec_flag(i64)
declare ptr @rg_rec_box(i64)
declare i64 @rg_thread_start(i64, i64)
declare void @rg_fatal_count(ptr, i64, i64, ptr, i64)
@rg_records = external global i64
@rg_threads = external global i64
declare i64 @__rg_pal_futex_wait(i64, i64, i64)
declare i64 @__rg_pal_futex_wake(i64, i64)

; Jobs on worker threads that have not ended. A receive on an empty channel
; waits while some other thread may still send, and only stops with the
; deadlock message when nothing else can run.
@rg_jobs_active = internal global i64 0

; The workers that run work now (busy and not asleep in a wait), at most one for each processor the
; process may use but for a worker that wakes from a wait; and a number each end of the last job
; changes, for `rg_work_settle` to sleep on.
@rg_running = internal global i64 0
@rg_settle_seq = internal global i32 0

; How many workers run work at once: one for each processor the process may use (design 16 R15),
; read from the system once, when the runtime starts (`rg_work_init`).
@rg_processors = internal global i64 1

declare i64 @__rg_pal_processors()

define void @rg_work_init() {
  %n = call i64 @__rg_pal_processors()
  store atomic i64 %n, ptr @rg_processors release, align 8
  ret void
}

define internal i64 @rg_runs_at_once() alwaysinline {
  %n = load atomic i64, ptr @rg_processors acquire, align 8
  ret i64 %n
}

; One more worker running, when fewer than the processors run: 1, else 0.
define internal i1 @rg_run_claim() {
entry:
  %r = load atomic i64, ptr @rg_running monotonic, align 8
  %most = call i64 @rg_runs_at_once()
  br label %try
try:
  %cur = phi i64 [ %r, %entry ], [ %seen, %cas ]
  %full = icmp sge i64 %cur, %most
  br i1 %full, label %no, label %cas
cas:
  %n = add i64 %cur, 1
  %c = cmpxchg ptr @rg_running, i64 %cur, i64 %n acq_rel monotonic
  %ok = extractvalue { i64, i1 } %c, 1
  %seen = extractvalue { i64, i1 } %c, 0
  br i1 %ok, label %yes, label %try
yes:
  ret i1 true
no:
  ret i1 false
}

; One worker running less.
define internal void @rg_run_release() {
  %o = atomicrmw sub ptr @rg_running, i64 1 acq_rel
  ret void
}

; The thread that runs this is about to sleep in a wait: a worker lets its run go, and work offered
; that waits for a run goes to a worker now.
define internal void @rg_wait_begin() {
entry:
  %w = call i1 @rg_is_worker()
  br i1 %w, label %leave, label %done
leave:
  call void @rg_run_release()
  call void @rg_offer_spill()
  br label %done
done:
  ret void
}

; The thread woke from a wait: a worker runs again.
define internal void @rg_wait_end() {
entry:
  %w = call i1 @rg_is_worker()
  br i1 %w, label %back, label %done
back:
  %o = atomicrmw add ptr @rg_running, i64 1 acq_rel
  br label %done
done:
  ret void
}

; 1 when the calling thread is a worker.
define internal i1 @rg_is_worker() alwaysinline {
  %s = call i64 @rg_slot()
  %r = call ptr @rg_record_of(i64 %s)
  %wp = getelementptr inbounds i8, ptr %r, i64 12
  %w = load i32, ptr %wp, align 4
  %b = icmp ne i32 %w, 0
  ret i1 %b
}

; The threads awake (the rule above, threads.ll). The idle workers.
@rg_awake = external global i64
@rg_idle = internal global i64 0
@rg_settle_waiters = internal global i64 0

define internal void @rg_awake_add(i64 %n) alwaysinline {
  %o = atomicrmw add ptr @rg_awake, i64 %n acq_rel
  ret void
}

; The calling thread starts a wait with no limit: a worker lets its run go and the work offered goes
; to workers, and the thread is awake no more. 1 when no thread is left awake.
define internal i1 @rg_sleep_start() {
  call void @rg_wait_begin()
  %o = atomicrmw sub ptr @rg_awake, i64 1 acq_rel
  %last = icmp eq i64 %o, 1
  ret i1 %last
}

; No thread is awake and the wait of the caller has not ended: work offered goes to workers; with
; none offered, nothing can ever send or end, and the program stops.
define internal void @rg_none_awake() {
entry:
  %h = load atomic i64, ptr @rg_offer_head acquire, align 8
  %none = icmp eq i64 %h, 0
  br i1 %none, label %stop, label %spill
stop:
  call void @rg_fatal(ptr @rg_msg_deadlock, i64 78)
  unreachable
spill:
  call void @rg_offer_spill()
  ret void
}

; A thread that waits with no limit for what word w counts (the waiters of a cell, of a counter, of
; the end of the work) joins it before it reads its condition the last time.
define internal void @rg_waiter_in(i64 %w) {
  %p = inttoptr i64 %w to ptr
  %o = atomicrmw add ptr %p, i64 1 seq_cst
  ret void
}

; The thread leaves the waiters of w. When the thread that ended the wait has counted it awake, w no
; longer holds it; else it takes its place back from w, and counts itself awake when it had stopped
; being awake (`slept`). A thread that had not and was counted takes that count back.
define internal void @rg_waiter_out(i64 %w, i1 %slept) {
entry:
  %p = inttoptr i64 %w to ptr
  br label %loop
loop:
  %n = load atomic i64, ptr %p seq_cst, align 8
  %z = icmp eq i64 %n, 0
  br i1 %z, label %counted, label %try
try:
  %n1 = sub i64 %n, 1
  %c = cmpxchg ptr %p, i64 %n, i64 %n1 seq_cst seq_cst
  %ok = extractvalue { i64, i1 } %c, 1
  br i1 %ok, label %mine, label %loop
mine:
  br i1 %slept, label %self, label %done
self:
  call void @rg_awake_add(i64 1)
  br label %done
counted:
  br i1 %slept, label %done, label %undo
undo:
  call void @rg_awake_add(i64 -1)
  br label %done
done:
  ret void
}

; The thread that ends what word w counts counts every waiter awake again, before it wakes them.
define internal void @rg_waiters_woken(i64 %w) {
  %p = inttoptr i64 %w to ptr
  %n = atomicrmw xchg ptr %p, i64 0 seq_cst
  call void @rg_awake_add(i64 %n)
  ret void
}

; The system gives no more threads: the program stops and says how many wait.
@rg_msg_refused = private constant [34 x i8] c"the system gives no more threads: "
@rg_msg_refused_wait = private constant [13 x i8] c" threads wait"

define void @rg_threads_refused() noreturn {
  %t = load atomic i64, ptr @rg_threads acquire, align 8
  %all = add i64 %t, 1
  %a = load atomic i64, ptr @rg_awake acquire, align 8
  %i = load atomic i64, ptr @rg_idle acquire, align 8
  %b = sub i64 %all, %a
  %w = sub i64 %b, %i
  call void @rg_fatal_count(ptr @rg_msg_refused, i64 34, i64 %w, ptr @rg_msg_refused_wait, i64 13)
  unreachable
}

; The cell c to a worker, a run claimed for it: an idle worker, or a new thread, counted awake
; either way before it can run. 1 when it went; 0 on a target of one thread, and the run is given
; back.
define internal i1 @rg_job_place(i64 %c) {
entry:
  %posted = call i1 @rg_job_post(i64 %c)
  br i1 %posted, label %yes, label %start
start:
  %t = call i64 @rg_thread_start(i64 ptrtoint (ptr @rg_worker_main to i64), i64 %c)
  %ok = icmp sge i64 %t, 0
  br i1 %ok, label %yes, label %no
no:
  call void @rg_run_release()
  ret i1 false
yes:
  ret i1 true
}

; Runs the job of a cell: its result. A cell whose function is -1 is a task
; of the runtime itself (a chunk of a parallel map): its argument is the
; address of [function, argument], an IR function of one word. Any other cell runs its function
; value (its holder is the cell's) with no argument.
define internal i64 @rg_job_run(i64 %cell) {
entry:
  %fa = add i64 %cell, 8
  %f = call i64 @rg_ld(i64 %fa)
  %xa = add i64 %cell, 16
  %x = call i64 @rg_ld(i64 %xa)
  %istask = icmp eq i64 %f, -1
  br i1 %istask, label %task, label %job
task:
  %fn = call i64 @rg_ld(i64 %x)
  %ta = add i64 %x, 8
  %arg = call i64 @rg_ld(i64 %ta)
  %fp = inttoptr i64 %fn to ptr
  call void %fp(i64 %arg)
  ret i64 0
job:
  %r = call i64 @rg_apply0(i64 %f)
  %d = call i64 @rg_drop(i64 %f)
  ret i64 %r
}

; The job is over: publish the result, or free everything when its handle is gone.
define internal void @rg_job_done(i64 %cell, i64 %result) {
entry:
  call void @rg_job_publish(i64 %cell, i64 %result)
  %o1 = atomicrmw sub ptr @rg_jobs_active, i64 1 acq_rel
  %last = icmp eq i64 %o1, 1
  br i1 %last, label %wake, label %done
wake:
  call void @rg_waiters_woken(i64 ptrtoint (ptr @rg_settle_waiters to i64))
  %q = atomicrmw add ptr @rg_settle_seq, i32 1 release
  %w = call i64 @__rg_pal_futex_wake(i64 ptrtoint (ptr @rg_settle_seq to i64), i64 2147483647)
  br label %done
done:
  ret void
}

; The job of a cell has its result: its waiters wake, or the result and the cell are let go when
; nobody holds its handle any more.
define internal void @rg_job_publish(i64 %cell, i64 %result) {
entry:
  %ra = add i64 %cell, 24
  call void @rg_st(i64 %ra, i64 %result)
  %sp = inttoptr i64 %cell to ptr
  %c = cmpxchg ptr %sp, i64 0, i64 1 release monotonic
  %ok = extractvalue { i64, i1 } %c, 1
  br i1 %ok, label %wake, label %detached
wake:
  %wa = add i64 %cell, 32
  call void @rg_waiters_woken(i64 %wa)
  %w = call i64 @__rg_pal_futex_wake(i64 %cell, i64 2147483647)
  ret void
detached:
  %d = call i64 @rg_drop(i64 %result)
  call void @rg_free(i64 %cell)
  ret void
}

define void @rg_worker_main(i64 %first) {
entry:
  %slot = call i64 @rg_slot()
  %stp = call ptr @rg_rec_state(i64 %slot)
  %flp = call ptr @rg_rec_flag(i64 %slot)
  %bxp = call ptr @rg_rec_box(i64 %slot)
  %fla = ptrtoint ptr %flp to i64
  store atomic i32 2, ptr %stp release, align 4
  br label %run
run:
  ; whoever gave this worker its cell claimed its run (`rg_run_claim`) and counted it awake
  %cell = phi i64 [ %first, %entry ], [ %next, %got ], [ %q, %claimed ]
  %r = call i64 @rg_job_run(i64 %cell)
  ; idle, and its run given back, before the waiter of the job wakes: a caller that asks again at
  ; once finds this worker (`rg_job_post`) and starts no other thread. A job posted meanwhile waits
  ; in the box and runs when `wait` sees its flag. The worker is awake no more once its job is done.
  store atomic i32 1, ptr %stp release, align 4
  %i0 = atomicrmw add ptr @rg_idle, i64 1 acq_rel
  call void @rg_run_release()
  call void @rg_job_done(i64 %cell, i64 %r)
  call void @rg_awake_add(i64 -1)
  br label %offered
offered:
  ; work offered and not taken runs here before the worker sleeps, when a run is free; a job posted
  ; to this worker meanwhile (it is busy already) comes first, and the offered one goes back
  %q = call i64 @rg_offer_take()
  %hasq = icmp ne i64 %q, 0
  br i1 %hasq, label %runs, label %wait
runs:
  %ran = call i1 @rg_run_claim()
  br i1 %ran, label %claim, label %back
claim:
  %cl = cmpxchg ptr %stp, i32 1, i32 2 acquire monotonic
  %clok = extractvalue { i32, i1 } %cl, 1
  br i1 %clok, label %claimed, label %unrun
unrun:
  call void @rg_run_release()
  br label %back
back:
  call void @rg_offer_put(i64 %q)
  br label %wait
claimed:
  %i1 = atomicrmw sub ptr @rg_idle, i64 1 acq_rel
  call void @rg_awake_add(i64 1)
  br label %run
wait:
  %fl = load atomic i32, ptr %flp acquire, align 4
  %has = icmp ne i32 %fl, 0
  br i1 %has, label %got, label %rest
rest:
  ; nothing to do, and more workers idle than can run at once: this one ends
  %ni = load atomic i64, ptr @rg_idle acquire, align 8
  %most = call i64 @rg_runs_at_once()
  %many = icmp sgt i64 %ni, %most
  br i1 %many, label %leave, label %sleep
leave:
  %lv = cmpxchg ptr %stp, i32 1, i32 0 acq_rel monotonic
  %lvok = extractvalue { i32, i1 } %lv, 1
  br i1 %lvok, label %gone, label %wait
gone:
  %i2 = atomicrmw sub ptr @rg_idle, i64 1 acq_rel
  %t2 = atomicrmw sub ptr @rg_threads, i64 1 acq_rel
  ret void
sleep:
  %w = call i64 @__rg_pal_futex_wait(i64 %fla, i64 0, i64 -1)
  br label %wait
got:
  ; the thread that posted the cell counted this worker out of the idle ones and awake
  store atomic i32 0, ptr %flp release, align 4
  %next = load atomic i64, ptr %bxp acquire, align 8
  br label %run
}

; The handle of a job on a worker.
define internal i64 @rg_job_handle(i64 %cell) {
  %h = call i64 @rg_obj(i64 7, i64 %cell, i64 0)
  ret i64 %h
}

; Hands the cell to an idle worker, counted out of the idle ones and awake: 1, or 0 when none is idle.
define internal i1 @rg_job_post(i64 %cell) {
entry:
  %first = load atomic i64, ptr @rg_records acquire, align 8
  br label %scan
scan:
  %r = phi i64 [ %first, %entry ], [ %nx, %next ]
  %end = icmp eq i64 %r, 0
  br i1 %end, label %none, label %try
try:
  %rp = inttoptr i64 %r to ptr
  %stp = getelementptr inbounds i8, ptr %rp, i64 128
  %c = cmpxchg ptr %stp, i32 1, i32 2 acquire monotonic
  %ok = extractvalue { i32, i1 } %c, 1
  br i1 %ok, label %post, label %next
next:
  %nx = load i64, ptr %rp, align 8
  br label %scan
post:
  %i = atomicrmw sub ptr @rg_idle, i64 1 acq_rel
  call void @rg_awake_add(i64 1)
  %bxp = getelementptr inbounds i8, ptr %rp, i64 136
  store atomic i64 %cell, ptr %bxp release, align 8
  %flp = getelementptr inbounds i8, ptr %rp, i64 132
  store atomic i32 1, ptr %flp release, align 4
  %fla = ptrtoint ptr %flp to i64
  %w = call i64 @__rg_pal_futex_wake(i64 %fla, i64 1)
  ret i1 true
none:
  ret i1 false
}

; Gives a filled cell to a worker: an idle one, or a new thread. 1 when it
; went to a worker, 0 when the caller has to run it.
define internal i1 @rg_job_dispatch(i64 %c) {
entry:
  %a0 = atomicrmw add ptr @rg_jobs_active, i64 1 acquire
  %ran = call i1 @rg_run_claim()
  br i1 %ran, label %place, label %no
place:
  %went = call i1 @rg_job_place(i64 %c)
  br i1 %went, label %yes, label %no
no:
  %a1 = atomicrmw sub ptr @rg_jobs_active, i64 1 release
  ret i1 false
yes:
  ret i1 true
}

; spawn (function value, unused), the function value taken: a job handle. On the first thread and on
; a worker alike: the job goes to a free processor, and runs here when none takes it; a worker that
; awaits it sleeps and leaves its processor (A176).
define internal i64 @rg_job_spawn(i64 %f, i64 %x) {
entry:
  %c = call i64 @rg_alloc(i64 40)
  call void @rg_st(i64 %c, i64 0)
  %fa = add i64 %c, 8
  call void @rg_st(i64 %fa, i64 %f)
  %xa = add i64 %c, 16
  call void @rg_st(i64 %xa, i64 %x)
  %ra = add i64 %c, 24
  call void @rg_st(i64 %ra, i64 0)
  %wa = add i64 %c, 32
  call void @rg_st(i64 %wa, i64 0)
  %went = call i1 @rg_job_dispatch(i64 %c)
  br i1 %went, label %handle, label %free
free:
  call void @rg_free(i64 %c)
  br label %inline
handle:
  %h = call i64 @rg_job_handle(i64 %c)
  ret i64 %h
inline:
  %r = call i64 @rg_job_inline(i64 %f, i64 %x)
  ret i64 %r
}

; await on a worker's handle: waits for the end, keeps the result in the
; handle (its second word; the first word becomes 0) and gives a copy of it.
; Like the tuple form, the handle can be awaited again and each time gives
; the same result; the one reference this call was given is dropped.
define internal i64 @rg_job_await(i64 %h) {
entry:
  %cell = call i64 @rg_w1(i64 %h)
  %fin = icmp eq i64 %cell, 0
  br i1 %fin, label %give, label %wait
wait:
  %sp = inttoptr i64 %cell to ptr
  %wa = add i64 %cell, 32
  %s = load atomic i64, ptr %sp acquire, align 8
  %done = icmp eq i64 %s, 1
  br i1 %done, label %take, label %join
join:
  call void @rg_waiter_in(i64 %wa)
  %s1 = load atomic i64, ptr %sp seq_cst, align 8
  %d1 = icmp eq i64 %s1, 1
  br i1 %d1, label %early, label %start
early:
  call void @rg_waiter_out(i64 %wa, i1 false)
  br label %take
start:
  %last = call i1 @rg_sleep_start()
  br i1 %last, label %final, label %sleep
final:
  %s2 = load atomic i64, ptr %sp seq_cst, align 8
  %d2 = icmp eq i64 %s2, 1
  br i1 %d2, label %woke, label %stuck
stuck:
  call void @rg_none_awake()
  br label %sleep
sleep:
  %w = call i64 @__rg_pal_futex_wait(i64 %cell, i64 0, i64 -1)
  %s3 = load atomic i64, ptr %sp acquire, align 8
  %d3 = icmp eq i64 %s3, 1
  br i1 %d3, label %woke, label %sleep
woke:
  call void @rg_wait_end()
  call void @rg_waiter_out(i64 %wa, i1 true)
  br label %take
take:
  %ra = add i64 %cell, 24
  %r = call i64 @rg_ld(i64 %ra)
  call void @rg_free(i64 %cell)
  %h1 = add i64 %h, 8
  call void @rg_st(i64 %h1, i64 0)
  %h2 = add i64 %h, 16
  call void @rg_st(i64 %h2, i64 %r)
  br label %give
give:
  %h2g = add i64 %h, 16
  %res = call i64 @rg_ld(i64 %h2g)
  %copy = call i64 @rg_clone(i64 %res)
  %d = call i64 @rg_drop(i64 %h)
  ret i64 %copy
}

; The last reference to a handle on a worker is gone (called by drop): once
; awaited it holds the result (second word); else a job that has ended frees
; its result and cell, and one that is running will do it.
define void @rg_job_drop(i64 %cell, i64 %result) {
  %fin = icmp eq i64 %cell, 0
  br i1 %fin, label %held, label %detach
held:
  %d = call i64 @rg_drop(i64 %result)
  ret void
detach:
  call void @rg_job_detach(i64 %cell)
  ret void
}

define void @rg_job_detach(i64 %cell) {
entry:
  %isnull = icmp eq i64 %cell, 0
  br i1 %isnull, label %done, label %go
go:
  %sp = inttoptr i64 %cell to ptr
  %c = cmpxchg ptr %sp, i64 0, i64 2 acq_rel monotonic
  %ok = extractvalue { i64, i1 } %c, 1
  br i1 %ok, label %done, label %ended
ended:
  %ra = add i64 %cell, 24
  %r = call i64 @rg_ld(i64 %ra)
  %d = call i64 @rg_drop(i64 %r)
  call void @rg_free(i64 %cell)
  br label %done
done:
  ret void
}

; ── Work offered (16 R15) ────────────────────────────────────
; `offer f` hands the function f of no parameter to a thread and returns at once: an idle worker
; takes it, else a new worker while a slot is free, when fewer run than the processors; when fewer run and no
; thread can take it, it runs on the thread that offers it; else it waits in the list of work
; offered, the oldest first, under @rg_offer_lock. A worker whose job ends takes from the list
; before it sleeps, and a worker that goes to sleep in a wait gives its run to the list
; (`rg_offer_spill`): no offered work waits for a thread that waits for it, and no thread that waits
; runs work it does not wait for. The job has no holder of its handle (`finish` of 16 R15 is not
; built), so its cell frees itself when it ends.
@rg_offer_lock = internal global i32 0
@rg_offer_head = internal global i64 0
@rg_offer_tail = internal global i64 0

; The cell c at the end of the list of work offered (a link of two words: cell, next).
define internal void @rg_offer_put(i64 %c) {
entry:
  %n = call i64 @rg_alloc(i64 16)
  call void @rg_st(i64 %n, i64 %c)
  %na = add i64 %n, 8
  call void @rg_st(i64 %na, i64 0)
  %lock = ptrtoint ptr @rg_offer_lock to i64
  call void @rg_lock(i64 %lock)
  %t = load i64, ptr @rg_offer_tail, align 8
  %none = icmp eq i64 %t, 0
  br i1 %none, label %first, label %after
first:
  store atomic i64 %n, ptr @rg_offer_head monotonic, align 8
  br label %done
after:
  %ta = add i64 %t, 8
  call void @rg_st(i64 %ta, i64 %n)
  br label %done
done:
  store i64 %n, ptr @rg_offer_tail, align 8
  call void @rg_unlock(i64 %lock)
  ret void
}

; The oldest cell of the list of work offered, taken out of it; 0 when the list is empty.
define internal i64 @rg_offer_take() {
entry:
  %h0 = load atomic i64, ptr @rg_offer_head monotonic, align 8
  %empty0 = icmp eq i64 %h0, 0
  br i1 %empty0, label %none, label %locked
locked:
  %lock = ptrtoint ptr @rg_offer_lock to i64
  call void @rg_lock(i64 %lock)
  %h = load i64, ptr @rg_offer_head, align 8
  %empty = icmp eq i64 %h, 0
  br i1 %empty, label %unlock, label %take
unlock:
  call void @rg_unlock(i64 %lock)
  br label %none
take:
  %c = call i64 @rg_ld(i64 %h)
  %ha = add i64 %h, 8
  %next = call i64 @rg_ld(i64 %ha)
  store atomic i64 %next, ptr @rg_offer_head monotonic, align 8
  %last = icmp eq i64 %next, 0
  br i1 %last, label %clear, label %out
clear:
  store i64 0, ptr @rg_offer_tail, align 8
  br label %out
out:
  call void @rg_unlock(i64 %lock)
  call void @rg_free(i64 %h)
  ret i64 %c
none:
  ret i64 0
}

; While runs are free, the oldest work offered goes to a worker.
define internal void @rg_offer_spill() {
entry:
  br label %loop
loop:
  %h = load atomic i64, ptr @rg_offer_head monotonic, align 8
  %empty = icmp eq i64 %h, 0
  br i1 %empty, label %done, label %claim
claim:
  %got = call i1 @rg_run_claim()
  br i1 %got, label %take, label %done
take:
  %q = call i64 @rg_offer_take()
  %none = icmp eq i64 %q, 0
  br i1 %none, label %give, label %place
give:
  call void @rg_run_release()
  br label %done
place:
  %ok = call i1 @rg_job_place(i64 %q)
  br i1 %ok, label %loop, label %back
back:
  call void @rg_offer_put(i64 %q)
  br label %done
done:
  ret void
}

; The end of a program: the thread sleeps until the work offered and the jobs not yet ended have
; run to their end, so a message sent to an agent before `main` returns is handled.
define void @rg_work_settle() {
entry:
  %n = load atomic i64, ptr @rg_jobs_active acquire, align 8
  %none = icmp eq i64 %n, 0
  br i1 %none, label %done, label %join
join:
  call void @rg_offer_spill()
  call void @rg_waiter_in(i64 ptrtoint (ptr @rg_settle_waiters to i64))
  %n1 = load atomic i64, ptr @rg_jobs_active seq_cst, align 8
  %z1 = icmp eq i64 %n1, 0
  br i1 %z1, label %early, label %start
early:
  call void @rg_waiter_out(i64 ptrtoint (ptr @rg_settle_waiters to i64), i1 false)
  br label %done
start:
  %last = call i1 @rg_sleep_start()
  br i1 %last, label %final, label %sleep
final:
  %n2 = load atomic i64, ptr @rg_jobs_active seq_cst, align 8
  %z2 = icmp eq i64 %n2, 0
  br i1 %z2, label %woke, label %stuck
stuck:
  call void @rg_none_awake()
  br label %sleep
sleep:
  %s = load atomic i32, ptr @rg_settle_seq acquire, align 4
  %n3 = load atomic i64, ptr @rg_jobs_active acquire, align 8
  %z3 = icmp eq i64 %n3, 0
  br i1 %z3, label %woke, label %nap
nap:
  %sx = zext i32 %s to i64
  %w = call i64 @__rg_pal_futex_wait(i64 ptrtoint (ptr @rg_settle_seq to i64), i64 %sx, i64 -1)
  br label %sleep
woke:
  call void @rg_wait_end()
  call void @rg_waiter_out(i64 ptrtoint (ptr @rg_settle_waiters to i64), i1 true)
  br label %done
done:
  ret void
}

; offer (f): the function value f (borrowed) of no parameter runs on a thread, in a cell whose
; handle nobody holds (state 2).
define i64 @rg_offer(i64 %f) {
entry:
  %fc = call i64 @rg_clone(i64 %f)
  %c = call i64 @rg_alloc(i64 40)
  call void @rg_st(i64 %c, i64 2)
  %fa = add i64 %c, 8
  call void @rg_st(i64 %fa, i64 %fc)
  %xa = add i64 %c, 16
  call void @rg_st(i64 %xa, i64 0)
  %ra = add i64 %c, 24
  call void @rg_st(i64 %ra, i64 0)
  %wa = add i64 %c, 32
  call void @rg_st(i64 %wa, i64 0)
  %a0 = atomicrmw add ptr @rg_jobs_active, i64 1 acquire
  %ran = call i1 @rg_run_claim()
  br i1 %ran, label %place, label %list
place:
  %went = call i1 @rg_job_place(i64 %c)
  br i1 %went, label %done, label %here
here:
  ; a run is free and no thread can take it (a target of one thread): the work runs on the thread
  ; that offers it, which waits for nothing
  %r = call i64 @rg_job_run(i64 %c)
  call void @rg_job_done(i64 %c, i64 %r)
  br label %done
list:
  ; as many workers run as the processors: each takes from the list when its work ends or it goes to sleep in a wait
  call void @rg_offer_put(i64 %c)
  br label %done
done:
  ret i64 0
}

; thread here (): the number of the thread that runs it, an Int: the number of its region
; (threads.ll), different for every two threads alive at once.
define i64 @rg_thread_here() {
  %s = call i64 @rg_slot()
  %v = call i64 @rg_int(i64 %s)
  ret i64 %v
}

; ── Parallel map and filter (||map, ||filter) ────────────────
declare i64 @rg_ldb(i64)
; The list is split into chunks (up to 8); the chunks after the first go to
; workers as tasks, the first runs on the calling thread, and the caller waits
; for all of them. Short lists, and calls made from a worker, run in order.
; Every chunk works on its own indices, so the results keep the order.
;
; A chunk descriptor: [function value, list, out, own (0 or 1), start, end,
; remaining (address of the counter the caller waits on), flags (filter)].

declare i64 @rg_apply1(i64, i64)

; Chunk of a map: out[i] = f xs[i] for i in [start, end).
define void @rg_pmap_chunk(i64 %d) {
entry:
  %f = call i64 @rg_ld(i64 %d)
  %xa = add i64 %d, 8
  %xs = call i64 @rg_ld(i64 %xa)
  %oa0 = add i64 %d, 16
  %out = call i64 @rg_ld(i64 %oa0)
  %na = add i64 %d, 24
  %own = call i64 @rg_ld(i64 %na)
  %sa = add i64 %d, 32
  %start = call i64 @rg_ld(i64 %sa)
  %ea = add i64 %d, 40
  %end = call i64 @rg_ld(i64 %ea)
  br label %loop
loop:
  %i = phi i64 [ %start, %entry ], [ %i1, %call ]
  %more = icmp slt i64 %i, %end
  br i1 %more, label %body, label %done
body:
  %ia = call i64 @rg_list_at(i64 %xs, i64 %i)
  %v = call i64 @rg_ld(i64 %ia)
  %isown = icmp ne i64 %own, 0
  br i1 %isown, label %take, label %clone
take:
  call void @rg_st(i64 %ia, i64 0)
  br label %call
clone:
  %c = call i64 @rg_clone(i64 %v)
  br label %call
call:
  %x = phi i64 [ %v, %take ], [ %c, %clone ]
  %y = call i64 @rg_apply1(i64 %f, i64 %x)
  %oa = call i64 @rg_list_at(i64 %out, i64 %i)
  call void @rg_st(i64 %oa, i64 %y)
  %i1 = add i64 %i, 1
  br label %loop
done:
  call void @rg_pchunk_done(i64 %d)
  ret void
}

; Chunk of a filter: flags[i] = 1 when f xs[i] is True.
define void @rg_pfilter_chunk(i64 %d) {
entry:
  %f = call i64 @rg_ld(i64 %d)
  %xa = add i64 %d, 8
  %xs = call i64 @rg_ld(i64 %xa)
  %sa = add i64 %d, 32
  %start = call i64 @rg_ld(i64 %sa)
  %ea = add i64 %d, 40
  %end = call i64 @rg_ld(i64 %ea)
  %fa = add i64 %d, 56
  %flags = call i64 @rg_ld(i64 %fa)
  br label %loop
loop:
  %i = phi i64 [ %start, %entry ], [ %i1, %body ]
  %more = icmp slt i64 %i, %end
  br i1 %more, label %body, label %done
body:
  %ia = call i64 @rg_list_at(i64 %xs, i64 %i)
  %v = call i64 @rg_ld(i64 %ia)
  %xc = call i64 @rg_clone(i64 %v)
  %t = call i64 @rg_apply1(i64 %f, i64 %xc)
  %keep = icmp eq i64 %t, 6
  %dt = call i64 @rg_drop(i64 %t)
  %fl = add i64 %flags, %i
  %kv = zext i1 %keep to i64
  call void @rg_stb(i64 %fl, i64 %kv)
  %i1 = add i64 %i, 1
  br label %loop
done:
  call void @rg_pchunk_done(i64 %d)
  ret void
}

declare void @rg_stb(i64, i64)

; A chunk is finished: one less on the caller's counter, and wake it.
define internal void @rg_pchunk_done(i64 %d) {
  %ra = add i64 %d, 48
  %rem = call i64 @rg_ld(i64 %ra)
  %p = inttoptr i64 %rem to ptr
  %o = atomicrmw sub ptr %p, i64 1 release
  %last = icmp eq i64 %o, 1
  br i1 %last, label %count, label %wake
count:
  %wa = add i64 %rem, 8
  call void @rg_waiters_woken(i64 %wa)
  br label %wake
wake:
  %w = call i64 @__rg_pal_futex_wake(i64 %rem, i64 2147483647)
  ret void
}

; Runs the chunks [lo, hi) of n in `chunks` pieces: descriptors in `descs`
; (chunks * 64 bytes), tasks in `tasks` (chunks * 16 bytes); `fn` runs a chunk.
; The first chunk runs here; the others go to workers or run here too when no
; worker takes them. Waits for all.
define internal void @rg_pfor(i64 %descs, i64 %tasks, i64 %chunks, i64 %fn, i64 %counter) {
entry:
  call void @rg_st(i64 %counter, i64 %chunks)
  %wa = add i64 %counter, 8
  call void @rg_st(i64 %wa, i64 0)
  br label %post
post:
  %k = phi i64 [ 1, %entry ], [ %k1, %posted ]
  %m = icmp slt i64 %k, %chunks
  br i1 %m, label %one, label %first
one:
  %do = mul i64 %k, 64
  %d = add i64 %descs, %do
  %to = shl i64 %k, 4
  %t = add i64 %tasks, %to
  call void @rg_st(i64 %t, i64 %fn)
  %ta = add i64 %t, 8
  call void @rg_st(i64 %ta, i64 %d)
  %c = call i64 @rg_alloc(i64 40)
  call void @rg_st(i64 %c, i64 2)
  %cf = add i64 %c, 8
  call void @rg_st(i64 %cf, i64 -1)
  %cx = add i64 %c, 16
  call void @rg_st(i64 %cx, i64 %t)
  %cr = add i64 %c, 24
  call void @rg_st(i64 %cr, i64 0)
  %cw = add i64 %c, 32
  call void @rg_st(i64 %cw, i64 0)
  %sent = call i1 @rg_job_dispatch(i64 %c)
  br i1 %sent, label %posted, label %inline
inline:
  call void @rg_free(i64 %c)
  %fp = inttoptr i64 %fn to ptr
  call void %fp(i64 %d)
  br label %posted
posted:
  %k1 = add i64 %k, 1
  br label %post
first:
  %fp0 = inttoptr i64 %fn to ptr
  call void %fp0(i64 %descs)
  br label %wait
wait:
  %cp = inttoptr i64 %counter to ptr
  %v = load atomic i64, ptr %cp acquire, align 8
  %z = icmp eq i64 %v, 0
  br i1 %z, label %done, label %join
join:
  call void @rg_waiter_in(i64 %wa)
  %v1 = load atomic i64, ptr %cp seq_cst, align 8
  %z1 = icmp eq i64 %v1, 0
  br i1 %z1, label %early, label %start
early:
  call void @rg_waiter_out(i64 %wa, i1 false)
  br label %done
start:
  %last = call i1 @rg_sleep_start()
  br i1 %last, label %final, label %sleep
final:
  %v2 = load atomic i64, ptr %cp seq_cst, align 8
  %z2 = icmp eq i64 %v2, 0
  br i1 %z2, label %woke, label %stuck
stuck:
  call void @rg_none_awake()
  br label %sleep
sleep:
  %v3 = load atomic i64, ptr %cp acquire, align 8
  %z3 = icmp eq i64 %v3, 0
  br i1 %z3, label %woke, label %nap
nap:
  %w = call i64 @__rg_pal_futex_wait(i64 %counter, i64 %v3, i64 -1)
  br label %sleep
woke:
  call void @rg_wait_end()
  call void @rg_waiter_out(i64 %wa, i1 true)
  br label %done
done:
  ret void
}

; How many chunks for n items: one for each processor the pieces can run on, never more than the
; items (FR-COMP-047 point 15: no list is too short, and the memory grows with the processors, not
; with the items). On a worker too: a thread that waits for its chunks sleeps and leaves its
; processor (A176), and a chunk no processor takes runs on the thread that asked (`rg_pfor`).
define internal i64 @rg_pchunks(i64 %n) {
  %most = call i64 @rg_runs_at_once()
  %fewer = icmp slt i64 %n, %most
  %c = select i1 %fewer, i64 %n, i64 %most
  %some = icmp sgt i64 %c, 1
  %r = select i1 %some, i64 %c, i64 1
  ret i64 %r
}

; Fills the descriptors of `chunks` chunks over [0, n).
define internal void @rg_pfill(i64 %descs, i64 %chunks, i64 %n, i64 %f, i64 %xs, i64 %out, i64 %own, i64 %counter, i64 %flags) {
entry:
  br label %loop
loop:
  %k = phi i64 [ 0, %entry ], [ %k1, %body ]
  %m = icmp slt i64 %k, %chunks
  br i1 %m, label %body, label %done
body:
  %do = mul i64 %k, 64
  %d = add i64 %descs, %do
  call void @rg_st(i64 %d, i64 %f)
  %a1 = add i64 %d, 8
  call void @rg_st(i64 %a1, i64 %xs)
  %a2 = add i64 %d, 16
  call void @rg_st(i64 %a2, i64 %out)
  %a3 = add i64 %d, 24
  call void @rg_st(i64 %a3, i64 %own)
  %lo = mul i64 %k, %n
  %start = sdiv i64 %lo, %chunks
  %k2 = add i64 %k, 1
  %hi = mul i64 %k2, %n
  %end = sdiv i64 %hi, %chunks
  %a4 = add i64 %d, 32
  call void @rg_st(i64 %a4, i64 %start)
  %a5 = add i64 %d, 40
  call void @rg_st(i64 %a5, i64 %end)
  %a6 = add i64 %d, 48
  call void @rg_st(i64 %a6, i64 %counter)
  %a7 = add i64 %d, 56
  call void @rg_st(i64 %a7, i64 %flags)
  %k1 = add i64 %k, 1
  br label %loop
done:
  ret void
}

; ||map (xs, f): like map, with the chunks on the pool; both borrowed.
define i64 @rg_par_map_list(i64 %xs, i64 %f) {
entry:
  %n = call i64 @rg_llen(i64 %xs)
  %chunks = call i64 @rg_pchunks(i64 %n)
  %seq = icmp sle i64 %chunks, 1
  br i1 %seq, label %sequential, label %parallel
sequential:
  %r0 = call i64 @rg_map_list(i64 %xs, i64 %f)
  ret i64 %r0
parallel:
  %ownw = add i64 0, 0
  %out = call i64 @rg_list_alloc(i64 %n, i64 %n)
  %db = mul i64 %chunks, 64
  %descs = call i64 @rg_alloc(i64 %db)
  %tb = shl i64 %chunks, 4
  %tasks = call i64 @rg_alloc(i64 %tb)
  %counter = call i64 @rg_alloc(i64 16)
  call void @rg_pfill(i64 %descs, i64 %chunks, i64 %n, i64 %f, i64 %xs, i64 %out, i64 %ownw, i64 %counter, i64 0)
  call void @rg_pfor(i64 %descs, i64 %tasks, i64 %chunks, i64 ptrtoint (ptr @rg_pmap_chunk to i64), i64 %counter)
  call void @rg_free(i64 %descs)
  call void @rg_free(i64 %tasks)
  call void @rg_free(i64 %counter)
  ret i64 %out
}

; ||filter (xs, f): the flags are computed on the pool, the list is built in
; order here; both borrowed.
define i64 @rg_par_filter_list(i64 %xs, i64 %f) {
entry:
  %n = call i64 @rg_llen(i64 %xs)
  %chunks = call i64 @rg_pchunks(i64 %n)
  %seq = icmp sle i64 %chunks, 1
  br i1 %seq, label %sequential, label %parallel
sequential:
  %r0 = call i64 @rg_filter_list(i64 %xs, i64 %f)
  ret i64 %r0
parallel:
  %db = mul i64 %chunks, 64
  %descs = call i64 @rg_alloc(i64 %db)
  %tb = shl i64 %chunks, 4
  %tasks = call i64 @rg_alloc(i64 %tb)
  %counter = call i64 @rg_alloc(i64 16)
  %flags = call i64 @rg_alloc(i64 %n)
  call void @rg_pfill(i64 %descs, i64 %chunks, i64 %n, i64 %f, i64 %xs, i64 0, i64 0, i64 %counter, i64 %flags)
  call void @rg_pfor(i64 %descs, i64 %tasks, i64 %chunks, i64 ptrtoint (ptr @rg_pfilter_chunk to i64), i64 %counter)
  %out = call i64 @rg_list_alloc(i64 0, i64 %n)
  %h = call i64 @rg_w1(i64 %out)
  br label %build
build:
  %i = phi i64 [ 0, %parallel ], [ %i1, %next ]
  %k = phi i64 [ 0, %parallel ], [ %k2, %next ]
  %more = icmp slt i64 %i, %n
  br i1 %more, label %body, label %fin
body:
  %fa = add i64 %flags, %i
  %fv = call i64 @rg_ldb(i64 %fa)
  %keep = icmp ne i64 %fv, 0
  br i1 %keep, label %put, label %next
put:
  %ia = call i64 @rg_list_at(i64 %xs, i64 %i)
  %v = call i64 @rg_ld(i64 %ia)
  %x = call i64 @rg_clone(i64 %v)
  br label %store
store:
  %oa = call i64 @rg_list_at(i64 %out, i64 %k)
  call void @rg_st(i64 %oa, i64 %x)
  %kp = add i64 %k, 1
  call void @rg_vset_len(i64 %h, i64 %kp)
  br label %next
next:
  %k2 = phi i64 [ %kp, %store ], [ %k, %body ]
  %i1 = add i64 %i, 1
  br label %build
fin:
  call void @rg_free(i64 %descs)
  call void @rg_free(i64 %tasks)
  call void @rg_free(i64 %counter)
  call void @rg_free(i64 %flags)
  ret i64 %out
}

; ── Channels for the entries ─────────────────────────────────
; Every change of the queue of a channel happens under the lock of that channel; the table of global
; channels has @rg_globals_lock. A receive on an empty channel sleeps on the signal of the channel
; while a thread awake may still send; when none is, nothing can, and the run stops.

@rg_globals_lock = internal global i32 0
declare void @rg_lock(i64)
declare i64 @rg_int(i64)
declare void @rg_unlock(i64)
declare void @__rg_pal_sleep_ns(i64)
declare i64 @rg_now_ms()
declare i64 @rg_tuple_new(i64)
declare i64 @rg_parts_at(i64)
declare i64 @rg_parts_n(i64)
declare i64 @rg_part(i64, i64)
declare i64 @rg_ctor1(i64, i64, i64)
declare i64 @rg_ctor_Some()
declare i64 @rg_ctor_name_Some()
declare i64 @rg_ctor_alone_Nothing()
declare i64 @rg_ctor_Ok()
declare i64 @rg_ctor_name_Ok()
declare i64 @rg_ctor_Err()
declare i64 @rg_ctor_name_Err()
declare i64 @rg_ctor_alone_Timeout()

; A new channel, with one holder.
define i64 @rg_chan_make() {
  %c = call i64 @rg_chan_new()
  ret i64 %c
}

; The channel of v (a channel, or the Int of a global channel), or 0.
define i64 @rg_chan_find(i64 %v) {
entry:
  %ischan = call i1 @rg_has_tag(i64 %v, i64 8)
  br i1 %ischan, label %self, label %table
self:
  ret i64 %v
table:
  ; the table of global channels is the one thing its lock guards
  %lock = ptrtoint ptr @rg_globals_lock to i64
  call void @rg_lock(i64 %lock)
  %c = call i64 @rg_chan_of(i64 %v)
  call void @rg_unlock(i64 %lock)
  ret i64 %c
}

; The address of the lock of channel c, and of its signal: the low half a number each put changes,
; the high half the threads asleep on it.
define internal i64 @rg_chan_lock_of(i64 %c) alwaysinline {
  %a = add i64 %c, 24
  ret i64 %a
}

define internal i64 @rg_chan_signal_of(i64 %c) alwaysinline {
  %a = add i64 %c, 32
  ret i64 %a
}

; The address of the signal of the threads asleep on channel c with no limit, and of its tokens.
define internal i64 @rg_chan_forever_of(i64 %c) alwaysinline {
  %a = add i64 %c, 48
  ret i64 %a
}

define internal i64 @rg_chan_tokens_of(i64 %c) alwaysinline {
  %a = add i64 %c, 56
  ret i64 %a
}

; Put v (taken) at the end of the queue of channel c. A thread asleep on c with no limit is counted
; awake and given a token before it is woken; else one asleep with a limit is woken.
define void @rg_chan_give(i64 %c, i64 %v) {
entry:
  %lock = call i64 @rg_chan_lock_of(i64 %c)
  call void @rg_lock(i64 %lock)
  call void @rg_chan_put(i64 %c, i64 %v)
  %sa = call i64 @rg_chan_signal_of(i64 %c)
  %sp = inttoptr i64 %sa to ptr
  %seq = load i32, ptr %sp, align 8
  %seq1 = add i32 %seq, 1
  store atomic i32 %seq1, ptr %sp release, align 8
  %wp = getelementptr inbounds i8, ptr %sp, i64 4
  %sleepers = load i32, ptr %wp, align 4
  %fa = call i64 @rg_chan_forever_of(i64 %c)
  %fp = inttoptr i64 %fa to ptr
  %fwp = getelementptr inbounds i8, ptr %fp, i64 4
  %fk = load i32, ptr %fwp, align 4
  %anyf = icmp ne i32 %fk, 0
  br i1 %anyf, label %claim, label %timed
claim:
  %fk1 = sub i32 %fk, 1
  store i32 %fk1, ptr %fwp, align 4
  %ta = call i64 @rg_chan_tokens_of(i64 %c)
  %tp = inttoptr i64 %ta to ptr
  %t = load i64, ptr %tp, align 8
  %t1 = add i64 %t, 1
  store i64 %t1, ptr %tp, align 8
  %fs = load i32, ptr %fp, align 8
  %fs1 = add i32 %fs, 1
  store atomic i32 %fs1, ptr %fp release, align 8
  call void @rg_awake_add(i64 1)
  call void @rg_unlock(i64 %lock)
  %wf = call i64 @__rg_pal_futex_wake(i64 %fa, i64 1)
  ret void
timed:
  call void @rg_unlock(i64 %lock)
  %any = icmp ne i32 %sleepers, 0
  br i1 %any, label %wake, label %done
wake:
  %w = call i64 @__rg_pal_futex_wake(i64 %sa, i64 1)
  br label %done
done:
  ret void
}

; The first value waiting in c (its holder goes to the caller), or 0 with *got = 0 when none is.
define i64 @rg_chan_poll(i64 %c, ptr %got) {
entry:
  %lock = call i64 @rg_chan_lock_of(i64 %c)
  call void @rg_lock(i64 %lock)
  %n = call i64 @rg_chan_count(i64 %c)
  %has = icmp sgt i64 %n, 0
  br i1 %has, label %take, label %none
take:
  %v = call i64 @rg_chan_take(i64 %c, i64 0)
  call void @rg_unlock(i64 %lock)
  store i64 1, ptr %got, align 8
  ret i64 %v
none:
  call void @rg_unlock(i64 %lock)
  store i64 0, ptr %got, align 8
  ret i64 0
}

; The first value of c, waiting at most until the time `end` in ms (0 - 1: no limit): the value with
; *got = 1, or 0 with *got = 0 at the limit; a closed channel, once empty, stops the program with its
; text. Under the lock, an empty channel counts this thread among its sleepers (with a limit, or with
; none) and reads their signal; the thread sleeps while the signal is that number, so a put between
; the unlock and the sleep is seen. A thread asleep with no limit is awake no more (the rule of a wait
; that cannot end); the put that wakes it counts it awake and leaves it a token, which it takes when
; it wakes.
define internal i64 @rg_chan_wait(i64 %c, i64 %end, ptr %got) {
entry:
  %lock = call i64 @rg_chan_lock_of(i64 %c)
  %sa = call i64 @rg_chan_signal_of(i64 %c)
  %sp = inttoptr i64 %sa to ptr
  %wp = getelementptr inbounds i8, ptr %sp, i64 4
  %fa = call i64 @rg_chan_forever_of(i64 %c)
  %fp = inttoptr i64 %fa to ptr
  %fwp = getelementptr inbounds i8, ptr %fp, i64 4
  %ta = call i64 @rg_chan_tokens_of(i64 %c)
  %tp = inttoptr i64 %ta to ptr
  %timed = icmp sge i64 %end, 0
  %ca = add i64 %c, 40
  br label %try
try:
  call void @rg_lock(i64 %lock)
  %n = call i64 @rg_chan_count(i64 %c)
  %has = icmp sgt i64 %n, 0
  br i1 %has, label %take, label %empty
take:
  %v = call i64 @rg_chan_take(i64 %c, i64 0)
  call void @rg_unlock(i64 %lock)
  store i64 1, ptr %got, align 8
  ret i64 %v
empty:
  %txt = call i64 @rg_ld(i64 %ca)
  %closed = icmp ne i64 %txt, 0
  br i1 %closed, label %shut, label %alive
shut:
  call void @rg_unlock(i64 %lock)
  call void @rg_fault(i64 %txt)
  unreachable
alive:
  br i1 %timed, label %limit, label %forever
limit:
  %now = call i64 @rg_now_ms()
  %left = sub i64 %end, %now
  %over = icmp sle i64 %left, 0
  br i1 %over, label %none, label %nap
none:
  call void @rg_unlock(i64 %lock)
  store i64 0, ptr %got, align 8
  ret i64 0
nap:
  %seq = load i32, ptr %sp, align 8
  %k = load i32, ptr %wp, align 4
  %k1 = add i32 %k, 1
  store i32 %k1, ptr %wp, align 4
  call void @rg_unlock(i64 %lock)
  %ns = mul i64 %left, 1000000
  %sx = zext i32 %seq to i64
  call void @rg_wait_begin()
  %r = call i64 @__rg_pal_futex_wait(i64 %sa, i64 %sx, i64 %ns)
  call void @rg_wait_end()
  call void @rg_lock(i64 %lock)
  %j = load i32, ptr %wp, align 4
  %j1 = sub i32 %j, 1
  store i32 %j1, ptr %wp, align 4
  call void @rg_unlock(i64 %lock)
  br label %try
forever:
  ; the run goes and the work offered goes to workers before the thread counts itself asleep
  call void @rg_unlock(i64 %lock)
  call void @rg_wait_begin()
  call void @rg_lock(i64 %lock)
  %n2 = call i64 @rg_chan_count(i64 %c)
  %has2 = icmp sgt i64 %n2, 0
  br i1 %has2, label %ftake, label %fempty
ftake:
  %v2 = call i64 @rg_chan_take(i64 %c, i64 0)
  call void @rg_unlock(i64 %lock)
  call void @rg_wait_end()
  store i64 1, ptr %got, align 8
  ret i64 %v2
fempty:
  %txt2 = call i64 @rg_ld(i64 %ca)
  %closed2 = icmp ne i64 %txt2, 0
  br i1 %closed2, label %shut, label %register
register:
  %fk = load i32, ptr %fwp, align 4
  %fk1 = add i32 %fk, 1
  store i32 %fk1, ptr %fwp, align 4
  %o = atomicrmw sub ptr @rg_awake, i64 1 acq_rel
  %fs = load i32, ptr %fp, align 8
  call void @rg_unlock(i64 %lock)
  %last = icmp eq i64 %o, 1
  br i1 %last, label %stuck, label %fsleep
stuck:
  call void @rg_none_awake()
  br label %fsleep
fsleep:
  %fseq = phi i32 [ %fs, %register ], [ %fs, %stuck ], [ %fs2, %again ]
  %fx = zext i32 %fseq to i64
  %fr = call i64 @__rg_pal_futex_wait(i64 %fa, i64 %fx, i64 -1)
  call void @rg_lock(i64 %lock)
  %tk = load i64, ptr %tp, align 8
  %tok = icmp sgt i64 %tk, 0
  br i1 %tok, label %claimed, label %again
claimed:
  %tk1 = sub i64 %tk, 1
  store i64 %tk1, ptr %tp, align 8
  call void @rg_unlock(i64 %lock)
  call void @rg_wait_end()
  br label %try
again:
  %fs2 = load i32, ptr %fp, align 8
  call void @rg_unlock(i64 %lock)
  br label %fsleep
}

; receive (c): the first value of c; while none is there, the thread sleeps on c while another thread
; may send it.
define i64 @rg_chan_receive(i64 %c) {
  %got = alloca i64, align 8
  %v = call i64 @rg_chan_wait(i64 %c, i64 -1, ptr %got)
  ret i64 %v
}

; try receive (c): `Some v`, or `Nothing` when c is empty.
define i64 @rg_chan_try(i64 %c) {
entry:
  %got = alloca i64, align 8
  %v = call i64 @rg_chan_poll(i64 %c, ptr %got)
  %g = load i64, ptr %got, align 8
  %ok = icmp ne i64 %g, 0
  br i1 %ok, label %some, label %none
some:
  %h = call i64 @rg_ctor_Some()
  %n = call i64 @rg_ctor_name_Some()
  %s = call i64 @rg_ctor1(i64 %h, i64 %n, i64 %v)
  ret i64 %s
none:
  %z = call i64 @rg_ctor_alone_Nothing()
  ret i64 %z
}

; receive with a limit (c, ms): `Ok v` when a value comes within ms milliseconds, else `Err Timeout`.
define i64 @rg_chan_receive_ms(i64 %c, i64 %ms) {
entry:
  %got = alloca i64, align 8
  %start = call i64 @rg_now_ms()
  %end = add i64 %start, %ms
  %v = call i64 @rg_chan_wait(i64 %c, i64 %end, ptr %got)
  %g = load i64, ptr %got, align 8
  %ok = icmp ne i64 %g, 0
  br i1 %ok, label %yes, label %no
yes:
  %oh = call i64 @rg_ctor_Ok()
  %on = call i64 @rg_ctor_name_Ok()
  %r = call i64 @rg_ctor1(i64 %oh, i64 %on, i64 %v)
  ret i64 %r
no:
  %eh = call i64 @rg_ctor_Err()
  %en = call i64 @rg_ctor_name_Err()
  %t = call i64 @rg_ctor_alone_Timeout()
  %e = call i64 @rg_ctor1(i64 %eh, i64 %en, i64 %t)
  ret i64 %e
}

; pra close (c, text): channel c closed with text (borrowed): a receive on it, once it is empty,
; stops the program with the text; every thread asleep on it wakes. A channel closed twice keeps
; its first text.
define i64 @rg_pra_close(i64 %x, i64 %text) {
entry:
  %c = call i64 @rg_chan_find(i64 %x)
  %lock = call i64 @rg_chan_lock_of(i64 %c)
  call void @rg_lock(i64 %lock)
  %ca = add i64 %c, 40
  %old = call i64 @rg_ld(i64 %ca)
  %open = icmp eq i64 %old, 0
  br i1 %open, label %close, label %done
close:
  %t = call i64 @rg_clone(i64 %text)
  call void @rg_st(i64 %ca, i64 %t)
  %sa = call i64 @rg_chan_signal_of(i64 %c)
  %sp = inttoptr i64 %sa to ptr
  %seq = load i32, ptr %sp, align 8
  %seq1 = add i32 %seq, 1
  store atomic i32 %seq1, ptr %sp release, align 8
  ; every thread asleep on it with no limit is counted awake and given a token
  %fa = call i64 @rg_chan_forever_of(i64 %c)
  %fp = inttoptr i64 %fa to ptr
  %fwp = getelementptr inbounds i8, ptr %fp, i64 4
  %fk = load i32, ptr %fwp, align 4
  store i32 0, ptr %fwp, align 4
  %fkw = zext i32 %fk to i64
  %ta = call i64 @rg_chan_tokens_of(i64 %c)
  %tp = inttoptr i64 %ta to ptr
  %tk = load i64, ptr %tp, align 8
  %tk1 = add i64 %tk, %fkw
  store i64 %tk1, ptr %tp, align 8
  %fs = load i32, ptr %fp, align 8
  %fs1 = add i32 %fs, 1
  store atomic i32 %fs1, ptr %fp release, align 8
  call void @rg_awake_add(i64 %fkw)
  call void @rg_unlock(i64 %lock)
  %w = call i64 @__rg_pal_futex_wake(i64 %sa, i64 2147483647)
  %wf = call i64 @__rg_pal_futex_wake(i64 %fa, i64 2147483647)
  ret i64 0
done:
  call void @rg_unlock(i64 %lock)
  ret i64 0
}

; pra fault (text): the program stops with the text (borrowed).
define i64 @rg_pra_fault(i64 %text) {
  call void @rg_fault(i64 %text)
  unreachable
}

define internal void @rg_fault(i64 %text) noreturn {
  %d = call i64 @rg_str_data(i64 %text)
  %n = call i64 @rg_slen(i64 %text)
  %p = inttoptr i64 %d to ptr
  call void @rg_fatal(ptr %p, i64 %n)
  unreachable
}

; ── Lines run together ───────────────────────────────────────

; run together (t): the function values of no parameter in tuple t (borrowed) run at once, the
; first on this thread and the others as jobs; the tuple of their values, in their order.
define i64 @rg_together(i64 %t) {
entry:
  %n = call i64 @rg_parts_n(i64 %t)
  %out = call i64 @rg_tuple_new(i64 %n)
  %op = call i64 @rg_parts_at(i64 %out)
  %none = icmp eq i64 %n, 0
  br i1 %none, label %done, label %spawn
spawn:
  br label %sloop
sloop:
  %i = phi i64 [ 1, %spawn ], [ %i1, %sbody ]
  %smore = icmp ult i64 %i, %n
  br i1 %smore, label %sbody, label %first
sbody:
  %f = call i64 @rg_part(i64 %t, i64 %i)
  %fc = call i64 @rg_clone(i64 %f)
  %h = call i64 @rg_job_spawn(i64 %fc, i64 0)
  %off = shl i64 %i, 3
  %slot = add i64 %op, %off
  call void @rg_st(i64 %slot, i64 %h)
  %i1 = add i64 %i, 1
  br label %sloop
first:
  %f0 = call i64 @rg_part(i64 %t, i64 0)
  %r0 = call i64 @rg_apply0(i64 %f0)
  call void @rg_st(i64 %op, i64 %r0)
  br label %wloop
wloop:
  %j = phi i64 [ 1, %first ], [ %j1, %wbody ]
  %wmore = icmp ult i64 %j, %n
  br i1 %wmore, label %wbody, label %done
wbody:
  %woff = shl i64 %j, 3
  %wslot = add i64 %op, %woff
  %hj = call i64 @rg_ld(i64 %wslot)
  %rj = call i64 @rg_job_await(i64 %hj)
  call void @rg_st(i64 %wslot, i64 %rj)
  %j1 = add i64 %j, 1
  br label %wloop
done:
  ret i64 %out
}
