; ============================================================
; src/main/runtime/core/agents.ll
; Channels, jobs and agents (FR-COMP-009, FR-COMP-026 §6), and the entries that use them
; (core/entries.ll).
;
; A channel is a block [8, queue, head, lock, signal, closed, forever, tokens, keeps]: the queue is a value
; vector, the items waiting are those from index head to its length; lock is the mutex of this
; channel alone (threads.ll); the first half of signal is a number each put changes, the second the
; number of threads asleep on the channel with a limit of time; closed is 0, or the text a receive on
; the empty channel stops the program with (the stop of an agent closes its queues, FR-COMP-009
; point 4); forever is the same pair for the threads asleep with no limit, and tokens the number of
; those a put has counted awake again and that have not taken it yet; keeps is 0, or 1 for the place
; of a reply (FR-COMP-009 point 3), which keeps what is put in it: a receive gives the value and
; leaves it there. A receive on an empty channel sleeps on signal or forever; a put wakes one sleeper,
; the one that takes the value, a reply put in its place every one, and so does a close. A channel can also be named by an Int k: the global channel k (agents declared at
; top level), made on first use; the table of global channels has a lock of its own.
;
; Work offered (`offer`, 16 R15) is a function value of no parameter in a cell, which lies in the
; list of offers of the thread that offered it until a worker takes it or that thread takes it back
; (`finish`); its handle is a heap object [7, cell, result]. At most one worker for each processor
; the process may use runs work at once (`rg_run_claim`); a worker asleep in a wait lets its run go
; (`rg_wait_begin`), so the work offered runs on another worker meanwhile. A thread that finishes a
; cell another thread took runs other work offered until that cell is done, and sleeps only when no
; work is on offer. The threads asleep in waits have no bound here: a worker is made when one is
; needed (threads.ll).
;
; One rule for a wait that cannot end (A177): the threads that hold work of the program and are not
; asleep in a wait with no limit, and the cells offered that no thread has begun, are counted in one
; word (`rg_live`, threads.ll). A thread that would leave none awake, while no work is offered, waits
; for what nothing can ever send or end, and the program stops. The two counts are read at one
; moment, from the word the thread's own step changed: read one after the other, a worker could take
; up the last cell between the two reads, and the thread would see no thread awake and then no work
; offered, each true when read and false together. A thread woken by what another did is counted
; awake again by that other, before the wake, so a thread about to run is never missed; one thread
; is the same rule with one thread.
;
; Agents and parallel pieces are not here: the protocol of agents and `pieces` are Ridgun of the
; runtime library (the prelude, 06 and 16 R15), written over these channels, `offer`, `finish`,
; the block of results and `thread here`; `nothing on offer` is the word of the record that counts
; the offers, read by the code of the program (common/repr `record offers count offset`).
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
declare i64 @rg_apply0(i64)
declare i64 @rg_clone(i64)
declare i64 @rg_drop(i64)
declare void @rg_fatal(ptr, i64)
declare void @rg_live_add(i64)
declare i1 @__rg_pal_has_threads()
declare i64 @rg_str_data(i64)
declare i64 @rg_slen(i64)

; ── Channels ─────────────────────────────────────────────────

define internal i64 @rg_chan_new() {
  %h = call i64 @rg_vec(i64 8, i64 0, i64 8)
  %b = call i64 @rg_alloc(i64 80)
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
  %a8 = add i64 %o, 64
  call void @rg_st(i64 %a8, i64 0)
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

@rg_msg_alone = private constant [50 x i8] c"internal error: a worker on a target of one thread"
@rg_msg_deadlock = private constant [78 x i8] c"every thread waits with no limit and no work is offered: nothing can ever send"

; ── Jobs ─────────────────────────────────────────────────────


; ── Jobs on worker threads (ADR-0014, step c) ────────────────
; A cell begins with five words: [state, function, argument, result, waiters] (the cell of work
; offered has three more, below). State 0 is held and not done, 1 is done, 2 is not done with nobody
; holding its handle any more (the thread that runs it then frees the result and the cell), 3 and 4
; are 0 and 2 while the cell lies on offer; waiters counts the threads asleep on it with no limit that
; the end of the job has not counted awake yet. The handle is a heap value with tag 7 that holds the
; address of the cell, and its result once awaited.
;
; Workers are threads of threads.ll; each has, in its record, a state (0 ended, 1 idle, 2 busy, 3
; being started), a flag word to sleep on and a box for the cell it must run. A cell goes to an idle
; worker, or to a new thread, when fewer workers run than the processors (`rg_run_claim`); a worker
; whose job ends takes work offered before it sleeps. A worker with nothing to do, when as many
; workers are idle as can run at once, ends (A176), and its stack goes back to the system.

declare i64 @rg_slot()
declare ptr @rg_record_of(i64)
declare i64 @rg_repr_record_offers_count_offset()
declare ptr @rg_rec_state(i64)
declare ptr @rg_rec_flag(i64)
declare ptr @rg_rec_box(i64)
declare i64 @rg_thread_start(i64, i64)
declare void @rg_fatal_count(ptr, i64, i64, ptr, i64)
@rg_records = external global i64
@rg_threads = external global i64
declare i64 @rg_idle_wait(i64, i64, i64)
declare void @rg_heap_enter()
declare void @rg_heap_leave()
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

; The threads awake and the cells offered (the rule above, threads.ll). The idle workers.
@rg_live = external global i64
@rg_idle = internal global i64 0
@rg_settle_waiters = internal global i64 0

define internal void @rg_awake_add(i64 %n) alwaysinline {
  %o = atomicrmw add ptr @rg_live, i64 %n acq_rel
  ret void
}

; 1 when a word of `rg_live` counts no thread awake (its low half).
define internal i1 @rg_none_awake_in(i64 %live) alwaysinline {
  %a = and i64 %live, 4294967295
  %z = icmp eq i64 %a, 0
  ret i1 %z
}

; The calling thread starts a wait with no limit: a worker lets its run go and the work offered goes
; to workers, and the thread is awake no more. The word of `rg_live` this left.
define internal i64 @rg_sleep_start() {
  call void @rg_wait_begin()
  %o = atomicrmw sub ptr @rg_live, i64 1 acq_rel
  %live = sub i64 %o, 1
  ret i64 %live
}

; No thread was awake when the caller counted itself out, and its wait has not ended; `live` is the
; word of `rg_live` its own step left. Work offered then goes to workers; with none offered at that
; moment, nothing can ever send or end, and the program stops.
define internal void @rg_none_awake(i64 %live) {
entry:
  %none = icmp eq i64 %live, 0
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
  %l = load atomic i64, ptr @rg_live acquire, align 8
  %a = and i64 %l, 4294967295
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

; Runs the job of a cell: its result. The cell runs its function value (its holder is the cell's)
; with no argument.
define internal i64 @rg_job_run(i64 %cell) {
entry:
  %g = atomicrmw sub ptr @rg_live, i64 4294967296 acq_rel
  %fa = add i64 %cell, 8
  %f = call i64 @rg_ld(i64 %fa)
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
; nobody holds its handle any more. Three steps, in this order: the state says the job is ending
; (5), the waiters joined so far are counted awake, the state says it is done (1). A waiter that
; joins after the count reads 5 or 1 when it looks (`rg_job_await`), so it never sleeps uncounted
; and never wakes by itself while another thread finds none awake. The state 1 is the last word
; written to the cell: from then on the holder of the handle may free it, so a thread that reads 5
; waits the few steps to 1 before it frees; the wake after it gives the system only the address.
define internal void @rg_job_publish(i64 %cell, i64 %result) {
entry:
  %ra = add i64 %cell, 24
  call void @rg_st(i64 %ra, i64 %result)
  %sp = inttoptr i64 %cell to ptr
  %c = cmpxchg ptr %sp, i64 0, i64 5 seq_cst seq_cst
  %ok = extractvalue { i64, i1 } %c, 1
  br i1 %ok, label %wake, label %detached
wake:
  %wa = add i64 %cell, 32
  call void @rg_waiters_woken(i64 %wa)
  store atomic i64 1, ptr %sp release, align 8
  %w = call i64 @__rg_pal_futex_wake(i64 %cell, i64 2147483647)
  ret void
detached:
  %d = call i64 @rg_drop(i64 %result)
  call void @rg_free(i64 %cell)
  ret void
}

define void @rg_worker_main(i64 %first) {
entry:
  call void @rg_heap_enter()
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
  ; work offered and not taken runs here before the worker sleeps, when a run is free. A run is
  ; claimed before a cell is taken, and the worker stays idle until it holds one, so a thread that
  ; posts work finds it. A cell once taken runs and never goes back on offer: a cell on offer lies on
  ; the list of the thread that offered it, where its `finish` looks. When a job was posted to this
  ; worker meanwhile, the cell goes to another worker with the run claimed for it, and the posted job
  ; runs here.
  %ran = call i1 @rg_run_claim()
  br i1 %ran, label %take, label %wait
take:
  %q = call i64 @rg_offer_take()
  %hasq = icmp ne i64 %q, 0
  br i1 %hasq, label %claim, label %unrun
unrun:
  call void @rg_run_release()
  br label %wait
claim:
  %cl = cmpxchg ptr %stp, i32 1, i32 2 acquire monotonic
  %clok = extractvalue { i32, i1 } %cl, 1
  br i1 %clok, label %claimed, label %passed
passed:
  %placed = call i1 @rg_job_place(i64 %q)
  br i1 %placed, label %wait, label %alone
alone:
  ; a worker runs only where the system gives threads, where a cell can always be placed
  call void @rg_fatal(ptr @rg_msg_alone, i64 50)
  unreachable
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
  call void @rg_heap_leave()
  %i2 = atomicrmw sub ptr @rg_idle, i64 1 acq_rel
  %t2 = atomicrmw sub ptr @rg_threads, i64 1 acq_rel
  ret void
sleep:
  %w = call i64 @rg_idle_wait(i64 %fla, i64 0, i64 -1)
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
  ; joined, then the state: ending (5) or done (1) means the end began before this thread joined,
  ; so it stays awake and waits for 1; any other (held, on offer) sleeps, counted awake again by
  ; the job's end
  call void @rg_waiter_in(i64 %wa)
  %s1 = load atomic i64, ptr %sp seq_cst, align 8
  switch i64 %s1, label %start [ i64 5, label %ending
                                 i64 1, label %early ]
ending:
  %s4 = load atomic i64, ptr %sp acquire, align 8
  %d4 = icmp eq i64 %s4, 1
  br i1 %d4, label %early, label %ending
early:
  call void @rg_waiter_out(i64 %wa, i1 false)
  br label %take
start:
  %live = call i64 @rg_sleep_start()
  %last = call i1 @rg_none_awake_in(i64 %live)
  br i1 %last, label %final, label %sleep
final:
  ; the last awake: a job that is ending or done wakes this thread; any other is stuck unless work
  ; is on offer
  %s2 = load atomic i64, ptr %sp seq_cst, align 8
  switch i64 %s2, label %stuck [ i64 5, label %sleep
                                 i64 1, label %sleep ]
stuck:
  call void @rg_none_awake(i64 %live)
  br label %sleep
sleep:
  %w = call i64 @rg_idle_wait(i64 %cell, i64 0, i64 -1)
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
; its result and cell, and one that is running will do it. On a target of one thread, one still on
; offer runs at once: so the step of an agent runs when its message arrives (FR-COMP-026 point 6).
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
  br label %look
look:
  ; on offer (3), held (0), ending (5) or done (1): each read again until one step holds
  %s = load atomic i64, ptr %sp acquire, align 8
  switch i64 %s, label %look [ i64 3, label %offered
                               i64 0, label %held
                               i64 1, label %ended ]
offered:
  %o = cmpxchg ptr %sp, i64 3, i64 4 acq_rel monotonic
  %ook = extractvalue { i64, i1 } %o, 1
  br i1 %ook, label %left, label %look
left:
  %others = call i1 @__rg_pal_has_threads()
  br i1 %others, label %done, label %alone
alone:
  ; one thread: no other takes the cell and nobody finishes it, so it runs here and now
  %oa = add i64 %cell, 40
  %owner = call i64 @rg_ld(i64 %oa)
  %lock = call i64 @rg_offers_lock(i64 %owner)
  call void @rg_lock(i64 %lock)
  call void @rg_offers_unlink(i64 %owner, i64 %cell)
  call void @rg_unlock(i64 %lock)
  call void @rg_offer_ran(i64 %cell)
  br label %done
held:
  %c = cmpxchg ptr %sp, i64 0, i64 2 acq_rel monotonic
  %ok = extractvalue { i64, i1 } %c, 1
  br i1 %ok, label %done, label %look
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
; The two entries the rule of parallel pieces rests on, `offer` and `finish`, and the word of the
; record that counts the offers, which the program reads itself (`nothing on offer`, one load, no
; call); `pieces` and `halves` over them are Ridgun of the runtime library (the prelude).
; Each thread keeps the cells it offered and nobody took in a list of its record, linked both ways
; under a lock of its own, one cell allocated for each offer (not the deque of Chase and Lev the
; design names: ASSUMPTIONS A183): at byte 144 the lock (i32), 152 the oldest cell, 160 the newest,
; 168 how many. `finish` takes its own cell from whatever place of the list it lies at; any other
; thread takes the oldest (`rg_offer_take`), so a thief gets the largest half. A cell offered has 64 bytes: 0 its state,
; 8 its function, 16 0, 24 its result, 32 its waiters, 40 the record whose list holds it, 48 the
; older cell, 56 the newer one. The states of a cell: 0 held and not done, 1 done, 2 not done and
; nobody holds its handle, 3 on offer and held, 4 on offer and nobody holds its handle, 5 ending:
; its result written and its waiters being counted (`rg_job_publish`).

; The cells offered that have not begun to run are the high half of `rg_live` (threads.ll): up in
; `offer`, down when the cell starts (`rg_job_run`), never on the way between (a cell a worker took and
; runs next, counted awake or not, is one). A worker counts itself awake before the cell it took
; starts, so the word never counts neither while one is about to run.

; The list of offers of the record at address r: its lock, as an address.
define internal i64 @rg_offers_lock(i64 %r) alwaysinline {
  %a = add i64 %r, 144
  ret i64 %a
}

; The record of the calling thread, as an address.
define internal i64 @rg_record_here() alwaysinline {
  %s = call i64 @rg_slot()
  %p = call ptr @rg_record_of(i64 %s)
  %r = ptrtoint ptr %p to i64
  ret i64 %r
}

; The cell c at the newest end of the list of the record r, the lock of r held; its state from not on
; offer to on offer (0 to 3, 2 to 4).
define internal void @rg_offers_push(i64 %r, i64 %c) {
entry:
  %sp = inttoptr i64 %c to ptr
  %held = cmpxchg ptr %sp, i64 0, i64 3 acq_rel acquire
  %hok = extractvalue { i64, i1 } %held, 1
  br i1 %hok, label %linked, label %loose
loose:
  store atomic i64 4, ptr %sp release, align 8
  br label %linked
linked:
  %ca = add i64 %c, 40
  call void @rg_st(i64 %ca, i64 %r)
  %na = add i64 %r, 160
  %n = call i64 @rg_ld(i64 %na)
  %oa = add i64 %c, 48
  call void @rg_st(i64 %oa, i64 %n)
  %wa = add i64 %c, 56
  call void @rg_st(i64 %wa, i64 0)
  %none = icmp eq i64 %n, 0
  br i1 %none, label %first, label %after
first:
  %fa = add i64 %r, 152
  call void @rg_st(i64 %fa, i64 %c)
  br label %done
after:
  %nw = add i64 %n, 56
  call void @rg_st(i64 %nw, i64 %c)
  br label %done
done:
  call void @rg_st(i64 %na, i64 %c)
  %ko = call i64 @rg_repr_record_offers_count_offset()
  %ka = add i64 %r, %ko
  %kp = inttoptr i64 %ka to ptr
  %k = load i64, ptr %kp, align 8
  %k1 = add i64 %k, 1
  store atomic i64 %k1, ptr %kp release, align 8
  ret void
}

; The cell c out of the list of the record r, wherever it lies, the lock of r held; its state from
; on offer to not on offer (3 to 0, 4 to 2).
define internal void @rg_offers_unlink(i64 %r, i64 %c) {
entry:
  %oa = add i64 %c, 48
  %older = call i64 @rg_ld(i64 %oa)
  %wa = add i64 %c, 56
  %newer = call i64 @rg_ld(i64 %wa)
  %noold = icmp eq i64 %older, 0
  br i1 %noold, label %wasoldest, label %linkold
wasoldest:
  %fa = add i64 %r, 152
  call void @rg_st(i64 %fa, i64 %newer)
  br label %newside
linkold:
  %ow = add i64 %older, 56
  call void @rg_st(i64 %ow, i64 %newer)
  br label %newside
newside:
  %nonew = icmp eq i64 %newer, 0
  br i1 %nonew, label %wasnewest, label %linknew
wasnewest:
  %na = add i64 %r, 160
  call void @rg_st(i64 %na, i64 %older)
  br label %count
linknew:
  %no = add i64 %newer, 48
  call void @rg_st(i64 %no, i64 %older)
  br label %count
count:
  %ko = call i64 @rg_repr_record_offers_count_offset()
  %ka = add i64 %r, %ko
  %kp = inttoptr i64 %ka to ptr
  %k = load i64, ptr %kp, align 8
  %k1 = sub i64 %k, 1
  store atomic i64 %k1, ptr %kp release, align 8
  %sp = inttoptr i64 %c to ptr
  %held = cmpxchg ptr %sp, i64 3, i64 0 acq_rel acquire
  %hok = extractvalue { i64, i1 } %held, 1
  br i1 %hok, label %done, label %loose
loose:
  store atomic i64 2, ptr %sp release, align 8
  br label %done
done:
  ret void
}

; The cell c at the newest end of the list of the calling thread.
define internal void @rg_offer_put(i64 %c) {
entry:
  %r = call i64 @rg_record_here()
  %lock = call i64 @rg_offers_lock(i64 %r)
  call void @rg_lock(i64 %lock)
  call void @rg_offers_push(i64 %r, i64 %c)
  call void @rg_unlock(i64 %lock)
  ret void
}

; The oldest cell of the list of the record r, taken out of it; 0 when it holds none.
define internal i64 @rg_offers_oldest(i64 %r) {
entry:
  %ko = call i64 @rg_repr_record_offers_count_offset()
  %ka = add i64 %r, %ko
  %kp = inttoptr i64 %ka to ptr
  %k0 = load atomic i64, ptr %kp acquire, align 8
  %empty0 = icmp eq i64 %k0, 0
  br i1 %empty0, label %none, label %locked
locked:
  %lock = call i64 @rg_offers_lock(i64 %r)
  call void @rg_lock(i64 %lock)
  %fa = add i64 %r, 152
  %c = call i64 @rg_ld(i64 %fa)
  %empty = icmp eq i64 %c, 0
  br i1 %empty, label %unlock, label %take
take:
  call void @rg_offers_unlink(i64 %r, i64 %c)
  br label %unlock
unlock:
  call void @rg_unlock(i64 %lock)
  ret i64 %c
none:
  ret i64 0
}

; The oldest cell offered by any thread, the calling one first, taken out of its list; 0 when no
; thread has one on offer.
define internal i64 @rg_offer_take() {
entry:
  %here = call i64 @rg_record_here()
  %own = call i64 @rg_offers_oldest(i64 %here)
  %got = icmp ne i64 %own, 0
  br i1 %got, label %found, label %others
others:
  %first = load atomic i64, ptr @rg_records acquire, align 8
  br label %scan
scan:
  %r = phi i64 [ %first, %others ], [ %nx, %next ]
  %end = icmp eq i64 %r, 0
  br i1 %end, label %nothing, label %try
try:
  %c = call i64 @rg_offers_oldest(i64 %r)
  %has = icmp ne i64 %c, 0
  br i1 %has, label %stolen, label %next
next:
  %rp = inttoptr i64 %r to ptr
  %nx = load i64, ptr %rp, align 8
  br label %scan
stolen:
  ret i64 %c
found:
  ret i64 %own
nothing:
  ret i64 0
}

; While runs are free, the oldest work offered goes to a worker.
define internal void @rg_offer_spill() {
entry:
  br label %loop
loop:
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
  ; a target of one thread: the work goes back on offer, where `finish` or the end of the program
  ; runs it
  call void @rg_offer_put(i64 %q)
  br label %done
done:
  ret void
}

; The end of a program: the work still on offer runs here, then the thread sleeps until the jobs not
; yet ended have run to their end, so a message sent to an agent before `main` returns is handled.
define void @rg_work_settle() {
entry:
  br label %help
help:
  %n = load atomic i64, ptr @rg_jobs_active acquire, align 8
  %none = icmp eq i64 %n, 0
  br i1 %none, label %done, label %spill
spill:
  call void @rg_offer_spill()
  %q = call i64 @rg_offer_take()
  %got = icmp ne i64 %q, 0
  br i1 %got, label %runq, label %join
runq:
  call void @rg_offer_ran(i64 %q)
  br label %help
join:
  call void @rg_waiter_in(i64 ptrtoint (ptr @rg_settle_waiters to i64))
  %n1 = load atomic i64, ptr @rg_jobs_active seq_cst, align 8
  %z1 = icmp eq i64 %n1, 0
  br i1 %z1, label %early, label %start
early:
  call void @rg_waiter_out(i64 ptrtoint (ptr @rg_settle_waiters to i64), i1 false)
  br label %done
start:
  %live = call i64 @rg_sleep_start()
  %last = call i1 @rg_none_awake_in(i64 %live)
  br i1 %last, label %final, label %sleep
final:
  %n2 = load atomic i64, ptr @rg_jobs_active seq_cst, align 8
  %z2 = icmp eq i64 %n2, 0
  br i1 %z2, label %woke, label %stuck
stuck:
  call void @rg_none_awake(i64 %live)
  br label %sleep
sleep:
  %s = load atomic i32, ptr @rg_settle_seq acquire, align 4
  %n3 = load atomic i64, ptr @rg_jobs_active acquire, align 8
  %z3 = icmp eq i64 %n3, 0
  br i1 %z3, label %woke, label %nap
nap:
  %sx = zext i32 %s to i64
  %w = call i64 @rg_idle_wait(i64 ptrtoint (ptr @rg_settle_seq to i64), i64 %sx, i64 -1)
  br label %sleep
woke:
  call void @rg_wait_end()
  call void @rg_waiter_out(i64 ptrtoint (ptr @rg_settle_waiters to i64), i1 true)
  br label %done
done:
  ret void
}

; The cell q taken from a list runs on the calling thread to its end.
define internal void @rg_offer_ran(i64 %q) {
  %r = call i64 @rg_job_run(i64 %q)
  call void @rg_job_done(i64 %q, i64 %r)
  ret void
}

; offer (f): the function f (borrowed) of no parameter lies where a free worker can take it, and its
; handle is given at once. When a processor is free, a worker that sleeps is woken for the oldest
; work offered, or a worker is started when none is free (`rg_offer_spill`); it never runs here.
define i64 @rg_offer(i64 %f) {
entry:
  %fc = call i64 @rg_clone(i64 %f)
  %c = call i64 @rg_alloc(i64 64)
  call void @rg_st(i64 %c, i64 0)
  %fa = add i64 %c, 8
  call void @rg_st(i64 %fa, i64 %fc)
  %xa = add i64 %c, 16
  call void @rg_st(i64 %xa, i64 0)
  %ra = add i64 %c, 24
  call void @rg_st(i64 %ra, i64 0)
  %wa = add i64 %c, 32
  call void @rg_st(i64 %wa, i64 0)
  %a0 = atomicrmw add ptr @rg_jobs_active, i64 1 acquire
  %g = atomicrmw add ptr @rg_live, i64 4294967296 acq_rel
  call void @rg_offer_put(i64 %c)
  call void @rg_offer_spill()
  %h = call i64 @rg_job_handle(i64 %c)
  ret i64 %h
}

; finish (h): when no worker took the function of the handle h, it runs here; else the calling
; thread runs other work offered until the worker that took it is done, and sleeps only when no work
; is on offer. The handle is left to the caller (borrowed); the function gave ().
define i64 @rg_finish(i64 %h) {
entry:
  %cell = call i64 @rg_w1(i64 %h)
  %gone = icmp eq i64 %cell, 0
  br i1 %gone, label %end, label %mine
mine:
  %r = call i64 @rg_record_here()
  %lock = call i64 @rg_offers_lock(i64 %r)
  call void @rg_lock(i64 %lock)
  %oa = add i64 %cell, 40
  %owner = call i64 @rg_ld(i64 %oa)
  %sp = inttoptr i64 %cell to ptr
  %s = load atomic i64, ptr %sp acquire, align 8
  %offered = icmp eq i64 %s, 3
  %here = icmp eq i64 %owner, %r
  %back = and i1 %offered, %here
  br i1 %back, label %takeback, label %helped
takeback:
  call void @rg_offers_unlink(i64 %r, i64 %cell)
  call void @rg_unlock(i64 %lock)
  call void @rg_offer_ran(i64 %cell)
  br label %end
helped:
  call void @rg_unlock(i64 %lock)
  br label %help
help:
  %s1 = load atomic i64, ptr %sp acquire, align 8
  %done1 = icmp eq i64 %s1, 1
  br i1 %done1, label %end, label %other
other:
  %q = call i64 @rg_offer_take()
  %none = icmp eq i64 %q, 0
  br i1 %none, label %end, label %runq
runq:
  call void @rg_offer_ran(i64 %q)
  br label %help
end:
  %hc = call i64 @rg_clone(i64 %h)
  %v = call i64 @rg_job_await(i64 %hc)
  %d = call i64 @rg_drop(i64 %v)
  ret i64 0
}

; ── The block of the results of parallel pieces (16 R15) ──────
; One block for a range: `block made` makes it, each piece writes its own place (`place written`),
; and `block as list` gives it as the list of the results, in the order of the indexes. The block is
; a list whose places are 0 until written, so a block let go before every place was written frees
; what it holds and nothing else.

; block made (n): a block of n places, each 0.
define i64 @rg_block_made(i64 %nv) {
  %n = ashr i64 %nv, 1
  %b = call i64 @rg_list_alloc(i64 %n, i64 %n)
  %a = call i64 @rg_list_at(i64 %b, i64 0)
  %bytes = shl i64 %n, 3
  call void @rg_zero(i64 %a, i64 %bytes)
  ret i64 %b
}

; place written (b, i, v): v at the place i of the block b, both borrowed: the place holds v too.
define i64 @rg_place_written(i64 %b, i64 %iv, i64 %v) {
  %i = ashr i64 %iv, 1
  %a = call i64 @rg_list_at(i64 %b, i64 %i)
  %vc = call i64 @rg_clone(i64 %v)
  call void @rg_st(i64 %a, i64 %vc)
  ret i64 0
}

; block as list (b): the block b (borrowed) as the list of its places, which it shares.
define i64 @rg_block_as_list(i64 %b) {
  %l = call i64 @rg_clone(i64 %b)
  ret i64 %l
}

; thread here (): the number of the thread that runs it, an Int: the number of its region
; (threads.ll), different for every two threads alive at once.
define i64 @rg_thread_here() {
  %s = call i64 @rg_slot()
  %v = call i64 @rg_int(i64 %s)
  ret i64 %v
}

; ── Channels for the entries ─────────────────────────────────
; Every change of the queue of a channel happens under the lock of that channel; the table of global
; channels has @rg_globals_lock. A receive on an empty channel sleeps on the signal of the channel
; while a thread awake may still send; when none is, nothing can, and the run stops.

@rg_globals_lock = internal global i32 0
declare void @rg_lock(i64)
declare i64 @rg_int(i64)
declare void @rg_unlock(i64)
declare i64 @rg_now_ms()
declare i64 @rg_ctor1(i64, i64, i64)
declare i64 @rg_ctor_Some()
declare i64 @rg_ctor_form_Some()
declare i64 @rg_ctor_alone_Nothing()
declare i64 @rg_ctor_Ok()
declare i64 @rg_ctor_form_Ok()
declare i64 @rg_ctor_Err()
declare i64 @rg_ctor_form_Err()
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

; Whether channel c keeps what is put in it.
define internal i1 @rg_chan_keeps(i64 %c) alwaysinline {
  %a = add i64 %c, 64
  %k = call i64 @rg_ld(i64 %a)
  %r = icmp ne i64 %k, 0
  ret i1 %r
}

; The first value waiting in c, of which there is one, under its lock: taken out of the queue, or,
; from a channel that keeps it, given with a holder of its own.
define internal i64 @rg_chan_first(i64 %c) alwaysinline {
entry:
  %keeps = call i1 @rg_chan_keeps(i64 %c)
  br i1 %keeps, label %stay, label %take
stay:
  %h = call i64 @rg_w1(i64 %c)
  %d = call i64 @rg_vdata(i64 %h)
  %head = call i64 @rg_w2(i64 %c)
  %off = shl i64 %head, 3
  %at = add i64 %d, %off
  %kept = call i64 @rg_ld(i64 %at)
  %shared = call i64 @rg_clone(i64 %kept)
  ret i64 %shared
take:
  %v = call i64 @rg_chan_take(i64 %c, i64 0)
  ret i64 %v
}

; Every thread asleep on channel c, under its lock, told that it changed: those asleep with no limit
; are counted awake, each with a token. Gives how many they are: the caller lets the lock go and then
; wakes them (`rg_chan_wake_all`).
define internal i64 @rg_chan_tell_all(i64 %c) {
  %sa = call i64 @rg_chan_signal_of(i64 %c)
  %sp = inttoptr i64 %sa to ptr
  %seq = load i32, ptr %sp, align 8
  %seq1 = add i32 %seq, 1
  store atomic i32 %seq1, ptr %sp release, align 8
  %wp = getelementptr inbounds i8, ptr %sp, i64 4
  %timed = load i32, ptr %wp, align 4
  %tw = zext i32 %timed to i64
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
  %all = add i64 %tw, %fkw
  ret i64 %all
}

define internal void @rg_chan_wake_all(i64 %c, i64 %n) {
entry:
  %any = icmp ne i64 %n, 0
  br i1 %any, label %wake, label %done
wake:
  %sa = call i64 @rg_chan_signal_of(i64 %c)
  %fa = call i64 @rg_chan_forever_of(i64 %c)
  %w = call i64 @__rg_pal_futex_wake(i64 %sa, i64 2147483647)
  %wf = call i64 @__rg_pal_futex_wake(i64 %fa, i64 2147483647)
  br label %done
done:
  ret void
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

; reply made (): the place of the reply to one message: a channel that keeps what is put in it.
define i64 @rg_reply_made() {
  %c = call i64 @rg_chan_new()
  %a = add i64 %c, 64
  call void @rg_st(i64 %a, i64 1)
  ret i64 %c
}

; reply put (v, c): a copy of v (borrowed) in the place c, once: every thread that waits for it takes
; it.
define i64 @rg_reply_put(i64 %v, i64 %c) {
  %vc = call i64 @rg_clone(i64 %v)
  %lock = call i64 @rg_chan_lock_of(i64 %c)
  call void @rg_lock(i64 %lock)
  call void @rg_chan_put(i64 %c, i64 %vc)
  %asleep = call i64 @rg_chan_tell_all(i64 %c)
  call void @rg_unlock(i64 %lock)
  call void @rg_chan_wake_all(i64 %c, i64 %asleep)
  ret i64 0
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
  %v = call i64 @rg_chan_first(i64 %c)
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
  %v = call i64 @rg_chan_first(i64 %c)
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
  %others = call i1 @__rg_pal_has_threads()
  br i1 %others, label %asleep, label %alone
alone:
  ; one thread: what this wait is for can only come from the work offered, which no other thread takes
  call void @rg_unlock(i64 %lock)
  %q = call i64 @rg_offer_take()
  %work = icmp ne i64 %q, 0
  br i1 %work, label %runq, label %nowork
runq:
  call void @rg_offer_ran(i64 %q)
  br label %try
nowork:
  call void @rg_lock(i64 %lock)
  br label %asleep
asleep:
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
  %r = call i64 @rg_idle_wait(i64 %sa, i64 %sx, i64 %ns)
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
  %v2 = call i64 @rg_chan_first(i64 %c)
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
  %o = atomicrmw sub ptr @rg_live, i64 1 acq_rel
  %live = sub i64 %o, 1
  %fs = load i32, ptr %fp, align 8
  call void @rg_unlock(i64 %lock)
  %last = call i1 @rg_none_awake_in(i64 %live)
  br i1 %last, label %stuck, label %fsleep
stuck:
  call void @rg_none_awake(i64 %live)
  br label %fsleep
fsleep:
  %fseq = phi i32 [ %fs, %register ], [ %fs, %stuck ], [ %fs2, %again ]
  %fx = zext i32 %fseq to i64
  %fr = call i64 @rg_idle_wait(i64 %fa, i64 %fx, i64 -1)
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
  %n = call i64 @rg_ctor_form_Some()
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
  %on = call i64 @rg_ctor_form_Ok()
  %r = call i64 @rg_ctor1(i64 %oh, i64 %on, i64 %v)
  ret i64 %r
no:
  %eh = call i64 @rg_ctor_Err()
  %en = call i64 @rg_ctor_form_Err()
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
  %asleep = call i64 @rg_chan_tell_all(i64 %c)
  call void @rg_unlock(i64 %lock)
  call void @rg_chan_wake_all(i64 %c, i64 %asleep)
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
