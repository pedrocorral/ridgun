; ============================================================
; src/main/runtime/core/agents.ll
; Queues, jobs and agents (FR-COMP-009, FR-COMP-026 §6), and the entries that use them
; (core/entries.ll).
;
; The language has no channel (FR-COMP-009 point 5): a queue here is the queue of an agent, which only
; the protocol of agents (the prelude) makes, or the place of the reply to one message.
; A queue is a block [8, items, head, lock, signal, closed, forever, tokens, keeps]: items is a value
; vector, the items waiting are those from index head to its length; lock is the mutex of this
; queue alone (threads.ll); the first half of signal is a number each put changes, the second the
; number of threads asleep on the queue with a limit of time; closed is 0, or the text a wait with no
; limit on the empty queue stops the program with (the stop of an agent closes its queues, FR-COMP-009
; point 4; a wait with a limit ends at its limit, point 3); forever is the same pair for the threads
; asleep with no limit, and tokens the number of those a put has counted awake again and that have not
; taken it yet; keeps is 0, or 1 for the place of a reply (FR-COMP-009 point 3), which keeps what is
; put in it: a receive gives the value and leaves it there. A receive on an empty queue sleeps on
; signal or forever; a put wakes one sleeper, the one that takes the value, a reply put in its place
; every one, and so does a close.
;
; A thread runs or waits, whoever started it, the first of the program among them: those that run are counted
; (`rg_running`), and one that waits, for another thread or in the system, is not while it waits (`rg_wait_begin`). Two
; kinds of work are given to other threads (16 R15), and they differ in who would run them if no other did.
;
; A turn of an agent (`start`) has nobody: the thread that sent the message goes on, holds nothing and never runs it. So a
; thread runs it from then on whatever else runs, a worker with nothing to do or a new one, and the system shares the
; processors among such threads. They are at most as many as the agents with a message to take.
;
; A piece of `||` (`offer`) has the thread that offered it, which holds its handle and runs it itself in `finish`. It is
; a function value of no parameter in a cell, which lies in the
; list of offers of the thread that offered it until a worker takes it or that thread takes it back
; (`finish`); its handle is a heap object [7, cell, result]. It is taken only while fewer threads run than the
; processors the process may use (`rg_run_claim`): a piece nobody takes loses nothing. A thread that finishes a
; cell another thread took runs other work offered until that cell is done; with none on offer it looks
; for as long as a sleep and a wake cost, and then sleeps. A cell that ends calls the system only when
; a waiter was counted asleep (`rg_waiters_counted`). The threads asleep in waits have no bound here: a worker is made when one is
; needed (threads.ll).
;
; A thread is woken for work only when none is looking for it (`rg_looker_called`): one worker at a
; time looks (`rg_looking`), awake or on its way, and what is offered meanwhile costs its thread two
; loads and no call of the system. The worker takes nothing before it runs, so the thread that offered
; a piece may still take it back; when it has taken one and more lies on offer, it calls the next
; worker; when it finds none for as long as a wake costs, it sleeps. So the wakes of a range follow one
; another, each after the worker of the last has arrived and found work: an offer that wakes a thread
; is paid by the work it hands over, whatever a piece costs, and pieces of a few nanoseconds do not
; put threads to sleep and wake them again for each half (ASSUMPTIONS A207).
;
; What a thread offers while processors are free is promised to a worker on its way (`rg_offer_promised`),
; and `nothing on offer` counts only the cells promised to nobody. So a thread goes on halving what it
; has while somebody will come for each half, and starts a piece with none of the others left where no
; worker sees them; a piece may take long, and its thread offers nothing while it runs. The promises
; end with each look, so they are no more than the free processors for each worker woken, and short
; pieces cost a few cells more and no wake more.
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
; runtime library (the prelude, 06 and 16 R15), written over these queues, `start`, `offer`, `finish`,
; the block of results and `thread here`; `nothing on offer` is the word of the record that counts
; the offers, read by the code of the program (common/repr `record offers count offset`).
; ============================================================

declare i64 @rg_ld(i64)
declare void @rg_st(i64, i64)
declare i1 @rg_has_tag(i64, i64)
declare i64 @__rg_pal_page_bytes()
declare i64 @rg_t_len(i64)
declare i64 @rg_t_lg(i64)
declare i64 @rg_t_data(i64)
declare i64 @rg_part(i64, i64)
declare i64 @rg_llen(i64)
declare i64 @rg_repr_unit()
declare i64 @rg_w1(i64)
declare i64 @rg_w2(i64)
declare i64 @rg_obj(i64, i64, i64)
declare i64 @rg_vec(i64, i64, i64)
declare i64 @rg_vcap(i64)
declare i64 @rg_vdata(i64)
declare i64 @rg_vlen(i64)
declare void @rg_vset_len(i64, i64)
declare i64 @rg_alloc(i64)
declare i64 @rg_grown_size(i64, i64)
declare void @rg_content_moved(i64)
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

; ── Queues ───────────────────────────────────────────────────

define i64 @rg_queue_new() {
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


; Put v (taken) at the end of queue c. When its room is full, the items that wait go to the front if they fill half of it at
; most, and else into a block with room for half as much again. Either way at least half as many puts as items moved come before
; the next move, so a put costs the same however many wait (FR-COMP-047 point 9). Moved whenever one place was free, a
; queue as long as its room moved every item at each put.
define internal void @rg_queue_put(i64 %c, i64 %v) {
entry:
  %h = call i64 @rg_w1(i64 %c)
  %len = call i64 @rg_vlen(i64 %h)
  %cap = call i64 @rg_vcap(i64 %h)
  %full = icmp sge i64 %len, %cap
  br i1 %full, label %move, label %put
move:
  %head = call i64 @rg_w2(i64 %c)
  %d = call i64 @rg_vdata(i64 %h)
  %n = sub i64 %len, %head
  %hoff = shl i64 %head, 3
  %src = add i64 %d, %hoff
  %nbytes = shl i64 %n, 3
  call void @rg_vset_len(i64 %h, i64 %n)
  %ha = add i64 %c, 16
  call void @rg_st(i64 %ha, i64 0)
  %twice = shl i64 %n, 1
  %roomy = icmp sle i64 %twice, %cap
  br i1 %roomy, label %front, label %grow
front:
  call void @rg_copy(i64 %d, i64 %src, i64 %nbytes)
  br label %put
grow:
  %room = shl i64 %cap, 3
  %bytes = call i64 @rg_grown_size(i64 %room, i64 0)
  %cap2 = lshr i64 %bytes, 3
  call void @rg_content_moved(i64 %nbytes)
  %nd = call i64 @rg_alloc(i64 %bytes)
  call void @rg_copy(i64 %nd, i64 %src, i64 %nbytes)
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
define internal i64 @rg_queue_count(i64 %c) {
  %h = call i64 @rg_w1(i64 %c)
  %len = call i64 @rg_vlen(i64 %h)
  %head = call i64 @rg_w2(i64 %c)
  %n = sub i64 %len, %head
  ret i64 %n
}

; Take the first of the waiting items of c.
define internal i64 @rg_queue_take(i64 %c) {
entry:
  %h = call i64 @rg_w1(i64 %c)
  %d = call i64 @rg_vdata(i64 %h)
  %len = call i64 @rg_vlen(i64 %h)
  %head = call i64 @rg_w2(i64 %c)
  %off = shl i64 %head, 3
  %a = add i64 %d, %off
  %v = call i64 @rg_ld(i64 %a)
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
}

@rg_msg_deadlock = private constant [78 x i8] c"every thread waits with no limit and no work is offered: nothing can ever send"

; ── Jobs ─────────────────────────────────────────────────────


; ── Jobs on worker threads (ADR-0014, step c) ────────────────
; A cell begins with five words: [state, function, promised, result, waiters] (three more link it in the list of offers,
; below). Its states: 0 taken and not done, 1 done, 3 on offer, 5 ending: its result written and its waiters being
; counted (`rg_job_publish`). Waiters counts the threads asleep on it with no limit that the end of the job has not counted
; awake yet. The handle is a heap value with tag 7 that holds the address of the cell, and its result once awaited. Whoever
; offers a piece finishes it before it lets the handle go (`halves`, the prelude), so a cell always has a holder.
;
; Workers are threads of threads.ll; each has, in its record, a state, the word one with nothing to do sleeps on:
;   0 ended          1 nothing to do, asleep or about to be     2 the one that looks for pieces, or is called to
;   3 being started  4 given a turn (`start`), which lies in its record at 136                      5 at work
; Whoever moves a worker out of 1 or 2 does it in one step from the state it saw: the worker itself when it takes a piece,
; or a thread that gives it a turn or calls it to look. So a worker never holds a piece and a turn at once. A piece it
; takes itself, when fewer run than the processors (`rg_run_claim`): when it is called, and when its work ends. A worker
; with nothing to do, when more have nothing to do than can run at once, ends (A176), and its stack goes back to the system.
; A worker that comes to state 1 puts itself on the list of those with nothing to do, the last to come the first to be taken: its
; memory is the one still near a processor. A thread that offers a piece puts itself on the list of those with pieces.

declare i64 @rg_slot()
declare ptr @rg_record_of(i64)
declare i64 @rg_repr_record_offers_count_offset()
declare ptr @rg_rec_state(i64)
declare i64 @rg_thread_start(i64, i64)
declare void @rg_fatal_count(ptr, i64, i64, ptr, i64)
declare void @rg_records_put(ptr, i64, i64, i1)
declare i64 @rg_records_first(ptr)
declare i64 @rg_records_take(ptr, i64)
declare void @rg_region_left(i64)
@rg_threads = external global i64
declare i64 @rg_idle_wait(i64, i64, i64)
declare i64 @__rg_pal_clock_ns(i64)
declare void @__rg_pal_yield()
declare void @rg_heap_enter()
declare void @rg_heap_leave()
declare i64 @__rg_pal_futex_wake(i64, i64)

; Pieces offered and turns started that have not ended. A receive on an empty queue
; waits while some other thread may still send, and only stops with the
; deadlock message when nothing else can run.
@rg_jobs_active = internal global i64 0

; The workers with nothing to do and the threads with pieces on offer (threads.ll, "Lists of threads"), and the record of the
; worker that looked last: the one that looks now, if one does and has begun; its state says whether it is.
@rg_resting = internal global [3 x i64] zeroinitializer
@rg_offering = internal global [3 x i64] zeroinitializer
@rg_looker = internal global i64 0

; The threads that run work now, the first of the program and the workers, those not in a wait: at most one for each
; processor the process may use but for a thread that comes back from a wait. The first runs from the start. And a number each end of the last job
; changes, for `rg_work_settle` to sleep on.
@rg_running = internal global i64 1
@rg_settle_seq = internal global i32 0

; How many threads run work at once: one for each processor the process may use (design 16 R15),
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

; One more thread running, when fewer than the processors run: 1, else 0.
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

; One thread running less.
define internal void @rg_run_release() {
  %o = atomicrmw sub ptr @rg_running, i64 1 acq_rel
  ret void
}

; The thread that runs this is about to wait, for another thread or in the system: it lets its run go, and a worker is
; called for the work offered that waits for a run. On one processor that is what lets an agent run while the first
; thread sleeps or reads.
define void @rg_wait_begin() {
  call void @rg_run_release()
  call void @rg_looker_called()
  ret void
}

; The thread came back from its wait: it runs again, at once, also when as many run as the processors; the next worker
; that ends its job then finds no run and stops (`rg_offer_sought`).
define void @rg_wait_end() {
  %o = atomicrmw add ptr @rg_running, i64 1 acq_rel
  ret void
}

; The threads awake and the cells offered (the rule above, threads.ll). The workers that hold no work:
; those asleep, those on their way and the one that looks. Whether a worker looks for work, or is
; called to (1), or none does (0).
@rg_live = external global i64
@rg_idle = internal global i64 0
@rg_looking = internal global i64 0
; The cells offered since the last look ended that a free processor is promised to.
@rg_promised = internal global i64 0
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

; The calling thread starts a wait with no limit: a worker lets its run go, another is called for the
; work offered, and the thread is awake no more. The word of `rg_live` this left.
define internal i64 @rg_sleep_start() {
  call void @rg_wait_begin()
  %o = atomicrmw sub ptr @rg_live, i64 1 acq_rel
  %live = sub i64 %o, 1
  ret i64 %live
}

; No thread was awake when the caller counted itself out, and its wait has not ended; `live` is the
; word of `rg_live` its own step left. A worker is then called for the work offered; with none offered
; at that moment, nothing can ever send or end, and the program stops.
define internal void @rg_none_awake(i64 %live) {
entry:
  %none = icmp eq i64 %live, 0
  br i1 %none, label %stop, label %call
stop:
  call void @rg_fatal(ptr @rg_msg_deadlock, i64 78)
  unreachable
call:
  call void @rg_looker_called()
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

; The thread that ends what word w counts counts every waiter awake again, before it wakes them: 1 when
; there is one to wake. A thread that joins after this reads its condition after it, finds the wait
; over and does not sleep, so with none here nobody has to be woken and the system is not called.
define internal i1 @rg_waiters_counted(i64 %w) {
entry:
  %p = inttoptr i64 %w to ptr
  %n = atomicrmw xchg ptr %p, i64 0 seq_cst
  %any = icmp ne i64 %n, 0
  br i1 %any, label %some, label %done
some:
  call void @rg_awake_add(i64 %n)
  br label %done
done:
  ret i1 %any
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

; 1 when a piece lies on offer that no thread has begun and fewer threads run than the processors: a worker may take it.
define internal i1 @rg_piece_awaits() alwaysinline {
  %run = load atomic i64, ptr @rg_running seq_cst, align 8
  %most = call i64 @rg_runs_at_once()
  %room = icmp slt i64 %run, %most
  %any = call i1 @rg_some_offered()
  %b = and i1 %room, %any
  ret i1 %b
}

; Work may lie on offer that no worker has seen: one is called to look for it, an idle worker or a new
; thread, unless one looks already, as many run as the processors, or no cell waits to be begun. The
; caller has first put the cell on offer, or let a run go, or stopped looking; the fence sets that
; before the reads here, and a worker that stops looking calls one here in its turn, and one that lets a run go
; reads the offers after it (`rg_offer_sought`): so of two threads that do both at once, one sees what
; the other did, and no cell is left with every worker asleep. On a target of one thread nobody is
; called: `finish`, a receive or the end of the program runs the work. A thread started is counted among
; those with nothing to do from before it starts, so a system that gives none is told how many wait.
define internal void @rg_looker_called() {
entry:
  %others = call i1 @__rg_pal_has_threads()
  br i1 %others, label %look, label %done
look:
  fence seq_cst
  %l = load atomic i64, ptr @rg_looking seq_cst, align 8
  %some = icmp ne i64 %l, 0
  br i1 %some, label %done, label %work
work:
  %any = call i1 @rg_piece_awaits()
  br i1 %any, label %claim, label %done
claim:
  %c = cmpxchg ptr @rg_looking, i64 0, i64 1 seq_cst seq_cst
  %ok = extractvalue { i64, i1 } %c, 1
  br i1 %ok, label %wake, label %done
wake:
  %woken = call i64 @rg_worker_moved(i32 2)
  %none = icmp eq i64 %woken, 0
  br i1 %none, label %start, label %tell
tell:
  call void @rg_worker_told(i64 %woken)
  br label %done
start:
  %i = atomicrmw add ptr @rg_idle, i64 1 acq_rel
  %t = call i64 @rg_thread_start(i64 ptrtoint (ptr @rg_worker_main to i64), i64 0)
  br label %done
done:
  ret void
}

; 1 when a cell offered has not begun (the high half of `rg_live`).
define internal i1 @rg_some_offered() alwaysinline {
  %live = load atomic i64, ptr @rg_live seq_cst, align 8
  %n = lshr i64 %live, 32
  %b = icmp ne i64 %n, 0
  ret i1 %b
}

; A worker with nothing to do, moved to the state `to`: the address of its record; 0 when there is none.
define internal i64 @rg_worker_moved(i32 %to) {
entry:
  br label %next
next:
  %r = call i64 @rg_records_take(ptr @rg_resting, i64 176)
  %none = icmp eq i64 %r, 0
  br i1 %none, label %done, label %try
try:
  ; one that has found work by itself since is passed over: it puts itself on the list when it has none again
  %ok = call i1 @rg_state_moved(i64 %r, i32 1, i32 %to)
  br i1 %ok, label %done, label %next
done:
  ret i64 %r
}

; The worker of the record r from one state to another, if it is in the first.
define internal i1 @rg_state_moved(i64 %r, i32 %from, i32 %to) alwaysinline {
  %sa = add i64 %r, 128
  %stp = inttoptr i64 %sa to ptr
  %c = cmpxchg ptr %stp, i32 %from, i32 %to seq_cst seq_cst
  %ok = extractvalue { i32, i1 } %c, 1
  ret i1 %ok
}

; The calling worker, whose state at %stp has come to 1, is there to be taken.
define internal void @rg_worker_rests(ptr %stp) {
  %sa = ptrtoint ptr %stp to i64
  %r = sub i64 %sa, 128
  call void @rg_records_put(ptr @rg_resting, i64 176, i64 %r, i1 true)
  ret void
}

; The worker of the record r, whose state has changed, wakes to read it.
define internal void @rg_worker_told(i64 %r) alwaysinline {
  %sta = add i64 %r, 128
  %w = call i64 @__rg_pal_futex_wake(i64 %sta, i64 1)
  ret void
}

; The turn f, whose holder goes with it, given to a worker with nothing to do: 1, or 0 when there is none. The one that
; looks for pieces is asked first, for it is awake: another is then called to look in its place, by the thread that took
; it from there.
define internal i1 @rg_worker_given(i64 %f) {
entry:
  %l = load atomic i64, ptr @rg_looking acquire, align 8
  %looks = icmp ne i64 %l, 0
  br i1 %looks, label %awake, label %asleep
awake:
  %a = load atomic i64, ptr @rg_looker acquire, align 8
  %noa = icmp eq i64 %a, 0
  br i1 %noa, label %asleep, label %ask
ask:
  %its = call i1 @rg_state_moved(i64 %a, i32 2, i32 4)
  br i1 %its, label %instead, label %asleep
instead:
  call void @rg_turn_put(i64 %a, i64 %f)
  call void @rg_look_ended()
  call void @rg_looker_called()
  ret i1 true
asleep:
  %s = call i64 @rg_worker_moved(i32 4)
  %nos = icmp eq i64 %s, 0
  br i1 %nos, label %none, label %wake
wake:
  call void @rg_turn_put(i64 %s, i64 %f)
  call void @rg_worker_told(i64 %s)
  ret i1 true
none:
  ret i1 false
}

; The turn f in the record r of a worker moved to state 4: it has work from here on.
define internal void @rg_turn_put(i64 %r, i64 %f) {
  %i = atomicrmw sub ptr @rg_idle, i64 1 acq_rel
  %a = add i64 %r, 136
  %p = inttoptr i64 %a to ptr
  store atomic i64 %f, ptr %p release, align 8
  ret void
}

; The turn the calling worker, in state 4, was given: its state came a few steps before the turn itself.
define internal i64 @rg_turn_taken(ptr %stp) {
entry:
  %p = getelementptr inbounds i8, ptr %stp, i64 8
  br label %read
read:
  %f = load atomic i64, ptr %p acquire, align 8
  %yet = icmp eq i64 %f, 0
  br i1 %yet, label %wait, label %there
wait:
  call void @__rg_pal_yield()
  br label %read
there:
  store i64 0, ptr %p, align 8
  store atomic i32 5, ptr %stp release, align 4
  ret i64 %f
}

; A turn runs, and its holder goes.
define internal void @rg_turn_run(i64 %f) {
  %r = call i64 @rg_apply0(i64 %f)
  %df = call i64 @rg_drop(i64 %f)
  %dr = call i64 @rg_drop(i64 %r)
  ret void
}

; start (f): a thread runs the function f (borrowed) of no parameter from now on, whatever else runs: a worker with
; nothing to do, else a new one. It gives nothing: nobody waits for it, and nobody but that thread runs it, so it takes no
; processor's leave as a piece on offer does. It is counted awake and running before it is given, by the thread that starts
; it. On a target of one thread it runs here and now: so the step of an agent runs when its message arrives (FR-COMP-026
; point 6).
define i64 @rg_start(i64 %f) {
entry:
  %fc = call i64 @rg_clone(i64 %f)
  %others = call i1 @__rg_pal_has_threads()
  br i1 %others, label %hand, label %alone
alone:
  call void @rg_turn_run(i64 %fc)
  ret i64 0
hand:
  %a0 = atomicrmw add ptr @rg_jobs_active, i64 1 acquire
  call void @rg_awake_add(i64 1)
  %o = atomicrmw add ptr @rg_running, i64 1 acq_rel
  %given = call i1 @rg_worker_given(i64 %fc)
  br i1 %given, label %done, label %new
new:
  %t = call i64 @rg_thread_start(i64 ptrtoint (ptr @rg_worker_main to i64), i64 %fc)
  br label %done
done:
  ret i64 0
}

; 1 when a processor is free for one more cell, which is promised to it; else 0. Two threads that ask
; at once may both have the last one: a promise only says how far a thread halves its range.
define internal i64 @rg_offer_promised() {
entry:
  %others = call i1 @__rg_pal_has_threads()
  br i1 %others, label %count, label %no
count:
  %run = load atomic i64, ptr @rg_running monotonic, align 8
  %most = call i64 @rg_runs_at_once()
  %free = sub i64 %most, %run
  %p = load atomic i64, ptr @rg_promised monotonic, align 8
  %room = icmp slt i64 %p, %free
  br i1 %room, label %yes, label %no
yes:
  %o = atomicrmw add ptr @rg_promised, i64 1 monotonic
  ret i64 1
no:
  ret i64 0
}

; The worker that looks has taken a cell, or looks no more: another may be called.
define internal void @rg_look_ended() alwaysinline {
  store atomic i64 0, ptr @rg_promised monotonic, align 8
  store atomic i64 0, ptr @rg_looking seq_cst, align 8
  fence seq_cst
  ret void
}

; The oldest work offered with a run claimed for it, or 0: no cell waits to be begun, or as many run as
; the processors. A run claimed for nothing may have hidden from another thread that there was room
; (`rg_looker_called`), so the offers are read again once it is let go.
define internal i64 @rg_offer_sought() {
entry:
  br label %look
look:
  %any = call i1 @rg_some_offered()
  br i1 %any, label %claim, label %none
claim:
  %got = call i1 @rg_run_claim()
  br i1 %got, label %take, label %none
take:
  %q = call i64 @rg_offer_take()
  %has = icmp ne i64 %q, 0
  br i1 %has, label %found, label %back
back:
  ; the cell counted is on its way to or from a list, in the hands of another thread for a few steps
  call void @rg_run_release()
  fence seq_cst
  call void @__rg_pal_yield()
  br label %look
found:
  ret i64 %q
none:
  ret i64 0
}

; The nanoseconds a worker looks for work before it sleeps: what the system takes, about, to put a
; thread to sleep and wake it on another processor. One that looks as long as a wake costs and then
; sleeps has never spent more than twice the least that could be spent, whenever the work comes.
define internal i64 @rg_look_ns() alwaysinline {
  ret i64 50000
}

; The oldest work offered, with a run claimed for it, by the worker that looks, whose state is at %stp: it gives its
; processor to any other thread that waits for one between two looks. It says it is at work (5) before it takes a piece, so
; nobody gives it a turn as it does. 0 when none came for `rg_look_ns`, or when it was given a turn instead.
define internal i64 @rg_offer_awaited(ptr %stp) {
entry:
  %t0 = call i64 @__rg_pal_clock_ns(i64 0)
  br label %again
again:
  %any = call i1 @rg_piece_awaits()
  br i1 %any, label %own, label %time
own:
  %c = cmpxchg ptr %stp, i32 2, i32 5 seq_cst seq_cst
  %ok = extractvalue { i32, i1 } %c, 1
  br i1 %ok, label %take, label %none
take:
  %q = call i64 @rg_offer_sought()
  %has = icmp ne i64 %q, 0
  br i1 %has, label %found, label %back
back:
  store atomic i32 2, ptr %stp seq_cst, align 4
  br label %time
time:
  %st = load atomic i32, ptr %stp acquire, align 4
  %looks = icmp eq i32 %st, 2
  br i1 %looks, label %clock, label %none
clock:
  %t = call i64 @__rg_pal_clock_ns(i64 0)
  %d = sub i64 %t, %t0
  %most = call i64 @rg_look_ns()
  %over = icmp sge i64 %d, %most
  br i1 %over, label %none, label %rest
rest:
  call void @__rg_pal_yield()
  br label %again
found:
  ret i64 %q
none:
  ret i64 0
}

; The cell its thread has taken begins: it is among the offered no more. A worker is counted awake
; before this step, so `rg_live` never counts neither.
define internal void @rg_cell_begun() alwaysinline {
  %g = atomicrmw sub ptr @rg_live, i64 4294967296 acq_rel
  ret void
}

; A worker with nothing to do begins the cell it has taken: it holds work of the program from here on.
define internal void @rg_cell_taken_up() {
  %i = atomicrmw sub ptr @rg_idle, i64 1 acq_rel
  call void @rg_awake_add(i64 1)
  call void @rg_cell_begun()
  ret void
}

; Runs the job of a cell: its result. The cell runs its function value (its holder is the cell's)
; with no argument.
define internal i64 @rg_job_run(i64 %cell) {
entry:
  %fa = add i64 %cell, 8
  %f = call i64 @rg_ld(i64 %fa)
  %r = call i64 @rg_apply0(i64 %f)
  %d = call i64 @rg_drop(i64 %f)
  ret i64 %r
}

; The piece of a cell is over: its result is there for who holds its handle.
define internal void @rg_job_done(i64 %cell, i64 %result) {
  call void @rg_job_publish(i64 %cell, i64 %result)
  call void @rg_work_ended()
  ret void
}

; One piece or turn less that has not ended: with the last one, the end of the program goes on (`rg_work_settle`).
define internal void @rg_work_ended() {
entry:
  %o1 = atomicrmw sub ptr @rg_jobs_active, i64 1 acq_rel
  %last = icmp eq i64 %o1, 1
  br i1 %last, label %wake, label %done
wake:
  %any = call i1 @rg_waiters_counted(i64 ptrtoint (ptr @rg_settle_waiters to i64))
  br i1 %any, label %tell, label %done
tell:
  %q = atomicrmw add ptr @rg_settle_seq, i32 1 release
  %w = call i64 @__rg_pal_futex_wake(i64 ptrtoint (ptr @rg_settle_seq to i64), i64 2147483647)
  br label %done
done:
  ret void
}

; The job of a cell has its result: its waiters wake. Three steps, in this order: the state says the job is ending
; (5), the waiters joined so far are counted awake, the state says it is done (1). A waiter that
; joins after the count reads 5 or 1 when it looks (`rg_job_await`), so it never sleeps uncounted
; and never wakes by itself while another thread finds none awake. The state 1 is the last word
; written to the cell: from then on the holder of the handle may free it, so a thread that reads 5
; waits the few steps to 1 before it frees; the wake after it, when a waiter was counted, gives the
; system only the address.
define internal void @rg_job_publish(i64 %cell, i64 %result) {
entry:
  %ra = add i64 %cell, 24
  call void @rg_st(i64 %ra, i64 %result)
  %sp = inttoptr i64 %cell to ptr
  store atomic i64 5, ptr %sp seq_cst, align 8
  %wa = add i64 %cell, 32
  %any = call i1 @rg_waiters_counted(i64 %wa)
  store atomic i64 1, ptr %sp release, align 8
  br i1 %any, label %tell, label %done
tell:
  %w = call i64 @__rg_pal_futex_wake(i64 %cell, i64 2147483647)
  br label %done
done:
  ret void
}

; The life of a worker. It starts with the turn it is given, or, with none (0), as the one called to look for pieces
; (`rg_looker_called`). It runs what it has, and then looks for more; it sleeps when another worker looks already, or when
; no work came for as long as a wake costs. A cell once taken runs and never goes back on offer: a cell on
; offer lies on the list of the thread that offered it, where its `finish` looks.
define void @rg_worker_main(i64 %given) {
entry:
  call void @rg_heap_enter()
  %slot = call i64 @rg_slot()
  %stp = call ptr @rg_rec_state(i64 %slot)
  %sta = ptrtoint ptr %stp to i64
  %me = sub i64 %sta, 128
  %seeks = icmp eq i64 %given, 0
  %st0 = select i1 %seeks, i32 2, i32 5
  store atomic i32 %st0, ptr %stp seq_cst, align 4
  br i1 %seeks, label %look, label %turn
look:
  store atomic i64 %me, ptr @rg_looker release, align 8
  %q = call i64 @rg_offer_awaited(ptr %stp)
  %has = icmp ne i64 %q, 0
  br i1 %has, label %found, label %empty
found:
  ; the worker that looks has found a piece: another is called when more waits
  call void @rg_cell_taken_up()
  call void @rg_look_ended()
  call void @rg_looker_called()
  br label %piece
empty:
  ; nothing to do first, then not looking: a thread that finds nobody looking finds this worker to call. A piece
  ; offered while it still looked called nobody, so one is called for it here, maybe this one
  %e = cmpxchg ptr %stp, i32 2, i32 1 seq_cst seq_cst
  %eok = extractvalue { i32, i1 } %e, 1
  br i1 %eok, label %ended, label %wait
ended:
  call void @rg_worker_rests(ptr %stp)
  call void @rg_look_ended()
  call void @rg_looker_called()
  br label %wait
handed:
  %fg = call i64 @rg_turn_taken(ptr %stp)
  br label %turn
turn:
  %f = phi i64 [ %given, %entry ], [ %fg, %handed ]
  call void @rg_turn_run(i64 %f)
  call void @rg_worker_free(ptr %stp)
  br label %over
piece:
  %cell = phi i64 [ %q, %found ], [ %q2, %more ]
  %r = call i64 @rg_job_run(i64 %cell)
  call void @rg_worker_free(ptr %stp)
  call void @rg_job_publish(i64 %cell, i64 %r)
  br label %over
over:
  ; awake no more once its work is counted ended; then the pieces, for the run it gave back
  call void @rg_work_ended()
  call void @rg_awake_add(i64 -1)
  %c = cmpxchg ptr %stp, i32 1, i32 5 seq_cst seq_cst
  %cok = extractvalue { i32, i1 } %c, 1
  br i1 %cok, label %next, label %wait
next:
  %q2 = call i64 @rg_offer_sought()
  %has2 = icmp ne i64 %q2, 0
  br i1 %has2, label %more, label %role
more:
  call void @rg_cell_taken_up()
  br label %piece
role:
  %l = cmpxchg ptr @rg_looking, i64 0, i64 1 seq_cst seq_cst
  %lok = extractvalue { i64, i1 } %l, 1
  %st1 = select i1 %lok, i32 2, i32 1
  store atomic i32 %st1, ptr %stp seq_cst, align 4
  br i1 %lok, label %look, label %rests
rests:
  call void @rg_worker_rests(ptr %stp)
  br label %wait
wait:
  %st = load atomic i32, ptr %stp acquire, align 4
  switch i32 %st, label %rest [ i32 2, label %look
                                i32 4, label %handed ]
rest:
  ; nothing to do, and more workers have nothing to do than can run at once: this one ends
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
  call void @rg_region_left(i64 %me)
  %i3 = atomicrmw sub ptr @rg_idle, i64 1 acq_rel
  %t3 = atomicrmw sub ptr @rg_threads, i64 1 acq_rel
  ret void
sleep:
  %w = call i64 @rg_idle_wait(i64 %sta, i64 1, i64 -1)
  br label %wait
}

; The worker has run its work: it has nothing to do, and gives its run back, before the waiter of a piece wakes, so a
; caller that offers or starts again at once finds this worker and starts no other thread.
define internal void @rg_worker_free(ptr %stp) {
  %i = atomicrmw add ptr @rg_idle, i64 1 acq_rel
  store atomic i32 1, ptr %stp seq_cst, align 4
  call void @rg_worker_rests(ptr %stp)
  call void @rg_run_release()
  ret void
}

; The handle of a job on a worker.
define internal i64 @rg_job_handle(i64 %cell) {
  %h = call i64 @rg_obj(i64 7, i64 %cell, i64 0)
  ret i64 %h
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

; ── Work offered (16 R15) ────────────────────────────────────
; The pieces of `||`: the two entries their rule rests on, `offer` and `finish`, and the word of the
; record that counts the offers, which the program reads itself (`nothing on offer`, one load, no
; call); `pieces` and `halves` over them are Ridgun of the runtime library (the prelude).
; Each thread keeps the cells it offered and nobody took in a list of its record, linked both ways
; under a lock of its own, one cell allocated for each offer (not the deque of Chase and Lev the
; design names: ASSUMPTIONS A183): at byte 144 the lock (i32), 152 the oldest cell, 160 the newest,
; 168 how many of them are promised to no worker. `finish` takes its own cell from whatever place of the list it lies at; any other
; thread takes the oldest (`rg_offer_take`), so a thief gets the largest half. A cell offered has 64 bytes: 0 its state,
; 8 its function, 16 whether it is promised (1, else 0), 24 its result, 32 its waiters, 40 the record whose list holds it, 48 the
; older cell, 56 the newer one.

; The cells offered that have not begun to run are the high half of `rg_live` (threads.ll): up in
; `offer`, down when the cell starts (`rg_cell_begun`), never on the way between (a cell a worker took and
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

; The cell c at the newest end of the list of the record r, the lock of r held; its state from taken to on offer (0 to 3).
define internal void @rg_offers_push(i64 %r, i64 %c) {
entry:
  %sp = inttoptr i64 %c to ptr
  store atomic i64 3, ptr %sp release, align 8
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
  %fp = inttoptr i64 %fa to ptr
  store atomic i64 %c, ptr %fp release, align 8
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
  %pa = add i64 %c, 16
  %promised = call i64 @rg_ld(i64 %pa)
  %free = sub i64 1, %promised
  %k1 = add i64 %k, %free
  store atomic i64 %k1, ptr %kp release, align 8
  ret void
}

; The cell c out of the list of the record r, wherever it lies, the lock of r held; its state from on offer to taken
; (3 to 0).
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
  %fp = inttoptr i64 %fa to ptr
  store atomic i64 %newer, ptr %fp release, align 8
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
  %pa = add i64 %c, 16
  %promised = call i64 @rg_ld(i64 %pa)
  %free = sub i64 1, %promised
  %k1 = sub i64 %k, %free
  store atomic i64 %k1, ptr %kp release, align 8
  %sp = inttoptr i64 %c to ptr
  store atomic i64 0, ptr %sp release, align 8
  ret void
}

; The cell c at the newest end of the list of the calling thread, which is on the list of those with pieces from then on.
define internal void @rg_offer_put(i64 %c) {
entry:
  %r = call i64 @rg_record_here()
  %lock = call i64 @rg_offers_lock(i64 %r)
  call void @rg_lock(i64 %lock)
  call void @rg_offers_push(i64 %r, i64 %c)
  call void @rg_unlock(i64 %lock)
  call void @rg_records_put(ptr @rg_offering, i64 184, i64 %r, i1 true)
  ret void
}

; The oldest cell of the list of the record r, taken out of it; 0 when it holds none.
define internal i64 @rg_offers_oldest(i64 %r) {
entry:
  %fa = add i64 %r, 152
  %fp = inttoptr i64 %fa to ptr
  %c0 = load atomic i64, ptr %fp acquire, align 8
  %empty0 = icmp eq i64 %c0, 0
  br i1 %empty0, label %none, label %locked
locked:
  %lock = call i64 @rg_offers_lock(i64 %r)
  call void @rg_lock(i64 %lock)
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

; The oldest cell offered by a thread, the calling one first, then the first of the list of those with pieces, taken out of its
; list; 0 when none has one on offer. A thread stays the first while it has pieces, and one found with none leaves the list.
define internal i64 @rg_offer_take() {
entry:
  %here = call i64 @rg_record_here()
  %own = call i64 @rg_offers_oldest(i64 %here)
  %got = icmp ne i64 %own, 0
  br i1 %got, label %found, label %others
others:
  %h = call i64 @rg_records_first(ptr @rg_offering)
  %end = icmp eq i64 %h, 0
  br i1 %end, label %found, label %try
try:
  %c = call i64 @rg_offers_oldest(i64 %h)
  %has = icmp ne i64 %c, 0
  br i1 %has, label %found, label %empty
empty:
  %r = call i64 @rg_records_take(ptr @rg_offering, i64 184)
  %none = icmp eq i64 %r, 0
  br i1 %none, label %found, label %ask
ask:
  ; it may have offered since, or be the next after one another thread took off
  %c2 = call i64 @rg_offers_oldest(i64 %r)
  %has2 = icmp ne i64 %c2, 0
  br i1 %has2, label %back, label %others
back:
  call void @rg_records_put(ptr @rg_offering, i64 184, i64 %r, i1 true)
  br label %found
found:
  %q = phi i64 [ %own, %entry ], [ 0, %others ], [ %c, %try ], [ 0, %empty ], [ %c2, %back ]
  ret i64 %q
}

; The end of a program: the work still on offer runs here, then the thread sleeps until the jobs not
; yet ended have run to their end, so a message sent to an agent before `main` returns is handled.
define void @rg_work_settle() {
entry:
  br label %help
help:
  %n = load atomic i64, ptr @rg_jobs_active acquire, align 8
  %none = icmp eq i64 %n, 0
  br i1 %none, label %done, label %call
call:
  call void @rg_looker_called()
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
  call void @rg_cell_begun()
  %r = call i64 @rg_job_run(i64 %q)
  call void @rg_job_done(i64 %q, i64 %r)
  ret void
}

; offer (f): the function f (borrowed) of no parameter lies where a free worker can take it, and its
; handle is given at once. When a processor is free and no worker looks for work, one that sleeps is
; woken, or one is started when none is idle (`rg_looker_called`); the function never runs here.
define i64 @rg_offer(i64 %f) {
entry:
  %fc = call i64 @rg_clone(i64 %f)
  %c = call i64 @rg_alloc(i64 64)
  call void @rg_st(i64 %c, i64 0)
  %fa = add i64 %c, 8
  call void @rg_st(i64 %fa, i64 %fc)
  %xa = add i64 %c, 16
  %promised = call i64 @rg_offer_promised()
  call void @rg_st(i64 %xa, i64 %promised)
  %ra = add i64 %c, 24
  call void @rg_st(i64 %ra, i64 0)
  %wa = add i64 %c, 32
  call void @rg_st(i64 %wa, i64 0)
  %a0 = atomicrmw add ptr @rg_jobs_active, i64 1 acquire
  %g = atomicrmw add ptr @rg_live, i64 4294967296 acq_rel
  call void @rg_offer_put(i64 %c)
  call void @rg_looker_called()
  %h = call i64 @rg_job_handle(i64 %c)
  ret i64 %h
}

; finish (h): when no worker took the function of the handle h, it runs here; else the calling
; thread runs other work offered until the worker that took it is done. When no work is on offer it
; looks, as a worker does (`rg_look_ns`), for as long as a sleep and a wake cost, and then sleeps: a
; piece shorter than that ends before its waiter would have slept, and a long one costs the waiter no
; more than twice the least. The handle is left to the caller (borrowed); the function gave ().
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
  ; %t0: when the thread began to look, 0 while it has found work each time
  %t0 = phi i64 [ 0, %helped ], [ 0, %runq ], [ %from, %look ]
  %s1 = load atomic i64, ptr %sp acquire, align 8
  %done1 = icmp eq i64 %s1, 1
  br i1 %done1, label %end, label %other
other:
  %q = call i64 @rg_offer_take()
  %none = icmp eq i64 %q, 0
  br i1 %none, label %idle, label %runq
idle:
  %now = call i64 @__rg_pal_clock_ns(i64 0)
  %first = icmp eq i64 %t0, 0
  %from = select i1 %first, i64 %now, i64 %t0
  %d = sub i64 %now, %from
  %most = call i64 @rg_look_ns()
  %over = icmp sge i64 %d, %most
  br i1 %over, label %end, label %look
look:
  call void @__rg_pal_yield()
  br label %help
runq:
  call void @rg_offer_ran(i64 %q)
  br label %help
end:
  %hc = call i64 @rg_clone(i64 %h)
  %v = call i64 @rg_job_await(i64 %hc)
  %dv = call i64 @rg_drop(i64 %v)
  ret i64 0
}

; ── The block of the results of parallel pieces (16 R15) ──────
; One block for a range: `block made` makes it, each piece stores its result at its own place in the code
; of the program (`place written`, back/lir/layout `piece placed`: no call),
; and `block as list` gives it as the list of the results, in the order of the indexes. The block is
; a list whose places are not set when it is made: only the rounds of the library make one (common/builtins,
; `thread fn rows`), each writes every place once, and none lets it go or reads it before its last piece ended.

; block made (n): a block of n places, none of them set.
define i64 @rg_block_made(i64 %nv) {
  %n = ashr i64 %nv, 1
  %b = call i64 @rg_list_alloc(i64 %n, i64 %n)
  ret i64 %b
}

; The first byte of what a map makes, and its bytes: the places of a block, or the elements of the tensor of a region; none
; of unit, which a map that makes nothing gives.
define internal { i64, i64 } @rg_made_span(i64 %v) {
entry:
  %unit = call i64 @rg_repr_unit()
  %none = icmp eq i64 %v, %unit
  br i1 %none, label %empty, label %some
empty:
  ret { i64, i64 } zeroinitializer
some:
  %isl = call i1 @rg_has_tag(i64 %v, i64 2)
  br i1 %isl, label %block, label %region
block:
  %bn = call i64 @rg_llen(i64 %v)
  %ba = call i64 @rg_list_at(i64 %v, i64 0)
  %bb = shl i64 %bn, 3
  br label %give
region:
  %t = call i64 @rg_part(i64 %v, i64 0)
  %tn = call i64 @rg_t_len(i64 %t)
  %lg = call i64 @rg_t_lg(i64 %t)
  %ta = call i64 @rg_t_data(i64 %t)
  %tb = shl i64 %tn, %lg
  br label %give
give:
  %a = phi i64 [ %ba, %block ], [ %ta, %region ]
  %n = phi i64 [ %bb, %block ], [ %tb, %region ]
  %r0 = insertvalue { i64, i64 } undef, i64 %a, 0
  %r1 = insertvalue { i64, i64 } %r0, i64 %n, 1
  ret { i64, i64 } %r1
}

; pages spanned (v): how many pages the bytes of v lie in, new from the system or used before, of the largest the system clears at once (`__rg_pal_page_bytes`); 0
; where one thread runs, since nobody comes to a page beside it.
define i64 @rg_pages_spanned(i64 %v) {
entry:
  %others = call i1 @__rg_pal_has_threads()
  br i1 %others, label %count, label %none
count:
  %s = call { i64, i64 } @rg_made_span(i64 %v)
  %a = extractvalue { i64, i64 } %s, 0
  %n = extractvalue { i64, i64 } %s, 1
  %any = icmp ne i64 %n, 0
  br i1 %any, label %pages, label %none
pages:
  %p = call i64 @__rg_pal_page_bytes()
  %end = add i64 %a, %n
  %last = sub i64 %end, 1
  %pf = udiv i64 %a, %p
  %pl = udiv i64 %last, %p
  %d = sub i64 %pl, %pf
  %c = add i64 %d, 1
  br label %none
none:
  %r = phi i64 [ 0, %entry ], [ 0, %count ], [ %c, %pages ]
  %w = call i64 @rg_int(i64 %r)
  ret i64 %w
}

; page opened (v, i): the first byte of v in page i of those it lies in is written, so the page is there when the pieces come.
; It is 0, what a place that holds nothing holds (`region like`), and no place was written before.
define i64 @rg_page_opened(i64 %v, i64 %iv) {
  %i = ashr i64 %iv, 1
  %s = call { i64, i64 } @rg_made_span(i64 %v)
  %a = extractvalue { i64, i64 } %s, 0
  %p = call i64 @__rg_pal_page_bytes()
  %pf = udiv i64 %a, %p
  %pi = add i64 %pf, %i
  %start = mul i64 %pi, %p
  %before = icmp ult i64 %start, %a
  %at = select i1 %before, i64 %a, i64 %start
  %ptr = inttoptr i64 %at to ptr
  store i8 0, ptr %ptr, align 1
  %u = call i64 @rg_repr_unit()
  ret i64 %u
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

; ── Queues for the entries ───────────────────────────────────
; Every change of a queue happens under the lock of that queue. A receive on an empty queue sleeps on the signal of the queue
; while a thread awake may still send; when none is, nothing can, and the run stops.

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
declare i64 @rg_ctor_alone_Stopped()
declare void @rg_fatal_at(ptr, i64, ptr, i64) noreturn

; The address of the lock of queue c, and of its signal: the low half a number each put changes,
; the high half the threads asleep on it.
define internal i64 @rg_queue_lock_of(i64 %c) alwaysinline {
  %a = add i64 %c, 24
  ret i64 %a
}

define internal i64 @rg_queue_signal_of(i64 %c) alwaysinline {
  %a = add i64 %c, 32
  ret i64 %a
}

; The address of the signal of the threads asleep on queue c with no limit, and of its tokens.
define internal i64 @rg_queue_forever_of(i64 %c) alwaysinline {
  %a = add i64 %c, 48
  ret i64 %a
}

define internal i64 @rg_queue_tokens_of(i64 %c) alwaysinline {
  %a = add i64 %c, 56
  ret i64 %a
}

; ── The place of a reply ──
; A queue made by `reply made` is the place of the reply to one message, and is in one of three
; states, held in one word of its block (FR-COMP-009 point 2): 1 waiting, 2 answered, the reply its one
; value, which stays, 3 closed, the reply will never come. It leaves the first state once, under its
; lock, and never leaves the others. The word of any other queue is 0: its values are taken out, and
; the text it is closed with, if any, is the word at 40.
define internal i64 @rg_queue_state_of(i64 %c) alwaysinline {
  %a = add i64 %c, 64
  ret i64 %a
}

; What queue c has for who reads it, under its lock: 0 nothing yet, 1 a value, 2 nothing, ever.
define internal i64 @rg_queue_has(i64 %c) alwaysinline {
entry:
  %a = call i64 @rg_queue_state_of(i64 %c)
  %s = call i64 @rg_ld(i64 %a)
  %place = icmp ne i64 %s, 0
  br i1 %place, label %reply, label %queue
reply:
  %h = sub i64 %s, 1
  ret i64 %h
queue:
  %n = call i64 @rg_queue_count(i64 %c)
  %some = icmp sgt i64 %n, 0
  %ta = add i64 %c, 40
  %t = call i64 @rg_ld(i64 %ta)
  %shut = icmp ne i64 %t, 0
  %none = select i1 %shut, i64 2, i64 0
  %r = select i1 %some, i64 1, i64 %none
  ret i64 %r
}

; The value queue c has, under its lock: taken out of the queue, or, from the place of a reply, given
; with a holder of its own.
define internal i64 @rg_queue_first(i64 %c) alwaysinline {
entry:
  %a = call i64 @rg_queue_state_of(i64 %c)
  %s = call i64 @rg_ld(i64 %a)
  %place = icmp ne i64 %s, 0
  br i1 %place, label %stay, label %take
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
  %v = call i64 @rg_queue_take(i64 %c)
  ret i64 %v
}

; Every thread asleep on queue c, under its lock, told that it changed: those asleep with no limit
; are counted awake, each with a token. Gives how many they are: the caller lets the lock go and then
; wakes them (`rg_queue_wake_all`).
define internal i64 @rg_queue_tell_all(i64 %c) {
  %sa = call i64 @rg_queue_signal_of(i64 %c)
  %sp = inttoptr i64 %sa to ptr
  %seq = load i32, ptr %sp, align 8
  %seq1 = add i32 %seq, 1
  store atomic i32 %seq1, ptr %sp release, align 8
  %wp = getelementptr inbounds i8, ptr %sp, i64 4
  %timed = load i32, ptr %wp, align 4
  %tw = zext i32 %timed to i64
  %fa = call i64 @rg_queue_forever_of(i64 %c)
  %fp = inttoptr i64 %fa to ptr
  %fwp = getelementptr inbounds i8, ptr %fp, i64 4
  %fk = load i32, ptr %fwp, align 4
  store i32 0, ptr %fwp, align 4
  %fkw = zext i32 %fk to i64
  %ta = call i64 @rg_queue_tokens_of(i64 %c)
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

define internal void @rg_queue_wake_all(i64 %c, i64 %n) {
entry:
  %any = icmp ne i64 %n, 0
  br i1 %any, label %wake, label %done
wake:
  %sa = call i64 @rg_queue_signal_of(i64 %c)
  %fa = call i64 @rg_queue_forever_of(i64 %c)
  %w = call i64 @__rg_pal_futex_wake(i64 %sa, i64 2147483647)
  %wf = call i64 @__rg_pal_futex_wake(i64 %fa, i64 2147483647)
  br label %done
done:
  ret void
}

; Put v (taken) at the end of queue c. A thread asleep on c with no limit is counted
; awake and given a token before it is woken; else one asleep with a limit is woken.
define void @rg_queue_give(i64 %c, i64 %v) {
entry:
  %lock = call i64 @rg_queue_lock_of(i64 %c)
  call void @rg_lock(i64 %lock)
  call void @rg_queue_put(i64 %c, i64 %v)
  %sa = call i64 @rg_queue_signal_of(i64 %c)
  %sp = inttoptr i64 %sa to ptr
  %seq = load i32, ptr %sp, align 8
  %seq1 = add i32 %seq, 1
  store atomic i32 %seq1, ptr %sp release, align 8
  %wp = getelementptr inbounds i8, ptr %sp, i64 4
  %sleepers = load i32, ptr %wp, align 4
  %fa = call i64 @rg_queue_forever_of(i64 %c)
  %fp = inttoptr i64 %fa to ptr
  %fwp = getelementptr inbounds i8, ptr %fp, i64 4
  %fk = load i32, ptr %fwp, align 4
  %anyf = icmp ne i32 %fk, 0
  br i1 %anyf, label %claim, label %timed
claim:
  %fk1 = sub i32 %fk, 1
  store i32 %fk1, ptr %fwp, align 4
  %ta = call i64 @rg_queue_tokens_of(i64 %c)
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

; reply made (): the place of the reply to one message, waiting.
define i64 @rg_reply_made() {
  %c = call i64 @rg_queue_new()
  %a = call i64 @rg_queue_state_of(i64 %c)
  call void @rg_st(i64 %a, i64 1)
  ret i64 %c
}

; reply put (v, c): place c is answered with a copy of v (borrowed); every thread that waits for it
; takes it.
define i64 @rg_reply_put(i64 %v, i64 %c) {
  %vc = call i64 @rg_clone(i64 %v)
  %left = call i64 @rg_reply_ended(i64 %c, i64 2, i64 %vc)
  ret i64 0
}

; reply closed (c): place c is closed: its reply will never come, and every thread that waits for it
; is told so.
define i64 @rg_reply_closed(i64 %c) {
  %left = call i64 @rg_reply_ended(i64 %c, i64 3, i64 0)
  ret i64 0
}

; Place c, when it waits, goes to state s, with the value v (taken) when s is answered, and wakes who
; waits for it; a place that is answered or closed stays as it is, and v is let go. Gives 0.
define internal i64 @rg_reply_ended(i64 %c, i64 %s, i64 %v) {
entry:
  %lock = call i64 @rg_queue_lock_of(i64 %c)
  %a = call i64 @rg_queue_state_of(i64 %c)
  %valued = icmp eq i64 %s, 2
  call void @rg_lock(i64 %lock)
  %old = call i64 @rg_ld(i64 %a)
  %waits = icmp eq i64 %old, 1
  br i1 %waits, label %leave, label %ended
leave:
  br i1 %valued, label %answer, label %tell
answer:
  call void @rg_queue_put(i64 %c, i64 %v)
  br label %tell
tell:
  call void @rg_st(i64 %a, i64 %s)
  %asleep = call i64 @rg_queue_tell_all(i64 %c)
  call void @rg_unlock(i64 %lock)
  call void @rg_queue_wake_all(i64 %c, i64 %asleep)
  ret i64 0
ended:
  call void @rg_unlock(i64 %lock)
  br i1 %valued, label %spare, label %done
spare:
  %d = call i64 @rg_drop(i64 %v)
  br label %done
done:
  ret i64 0
}

; The value c has now (its holder goes to the caller), or 0 with *got = 0 when it has none.
define i64 @rg_queue_poll(i64 %c, ptr %got) {
entry:
  %lock = call i64 @rg_queue_lock_of(i64 %c)
  call void @rg_lock(i64 %lock)
  %h = call i64 @rg_queue_has(i64 %c)
  %has = icmp eq i64 %h, 1
  br i1 %has, label %take, label %none
take:
  %v = call i64 @rg_queue_first(i64 %c)
  call void @rg_unlock(i64 %lock)
  store i64 1, ptr %got, align 8
  ret i64 %v
none:
  call void @rg_unlock(i64 %lock)
  store i64 0, ptr %got, align 8
  ret i64 0
}

; What c has, waiting for it at most until the time `end` in ms (0 - 1: no limit), in *got: 1, and the
; value is given; 2, there is none and never will be; 0, the limit came first (`rg_queue_has`). Under
; the lock, a queue with nothing yet counts this thread among its sleepers (with a limit, or with
; none) and reads their signal; the thread sleeps while the signal is that number, so a change between
; the unlock and the sleep is seen. A limit that has passed is a wait of no time: the thread neither
; sleeps nor runs the work offered. A thread asleep with no limit is awake no more (the rule of a wait
; that cannot end); the change that wakes it counts it awake and leaves it a token, which it takes when
; it wakes.
define internal i64 @rg_queue_wait(i64 %c, i64 %end, ptr %got) {
entry:
  %lock = call i64 @rg_queue_lock_of(i64 %c)
  %sa = call i64 @rg_queue_signal_of(i64 %c)
  %sp = inttoptr i64 %sa to ptr
  %wp = getelementptr inbounds i8, ptr %sp, i64 4
  %fa = call i64 @rg_queue_forever_of(i64 %c)
  %fp = inttoptr i64 %fa to ptr
  %fwp = getelementptr inbounds i8, ptr %fp, i64 4
  %ta = call i64 @rg_queue_tokens_of(i64 %c)
  %tp = inttoptr i64 %ta to ptr
  %timed = icmp sge i64 %end, 0
  br label %try
try:
  call void @rg_lock(i64 %lock)
  %h = call i64 @rg_queue_has(i64 %c)
  switch i64 %h, label %none [ i64 0, label %empty
                               i64 1, label %take ]
take:
  %v = call i64 @rg_queue_first(i64 %c)
  call void @rg_unlock(i64 %lock)
  store i64 1, ptr %got, align 8
  ret i64 %v
none:
  %how = phi i64 [ %h, %try ], [ 0, %limit ]
  call void @rg_unlock(i64 %lock)
  store i64 %how, ptr %got, align 8
  ret i64 0
empty:
  br i1 %timed, label %limit, label %alive
limit:
  %now = call i64 @rg_now_ms()
  %rest = sub i64 %end, %now
  %over = icmp sle i64 %rest, 0
  br i1 %over, label %none, label %alive
alive:
  %left = phi i64 [ 0, %empty ], [ %rest, %limit ]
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
  br i1 %timed, label %nap, label %forever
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
  %h2 = call i64 @rg_queue_has(i64 %c)
  switch i64 %h2, label %fover [ i64 0, label %register
                                 i64 1, label %ftake ]
fover:
  call void @rg_unlock(i64 %lock)
  call void @rg_wait_end()
  store i64 %h2, ptr %got, align 8
  ret i64 0
ftake:
  %v2 = call i64 @rg_queue_first(i64 %c)
  call void @rg_unlock(i64 %lock)
  call void @rg_wait_end()
  store i64 1, ptr %got, align 8
  ret i64 %v2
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

; receive (c): the first value of queue c; while none is there, the thread sleeps on c while another
; thread may send it. A queue closed, once it is empty, stops the program with its text.
define i64 @rg_queue_receive(i64 %c) {
entry:
  %got = alloca i64, align 8
  %v = call i64 @rg_queue_wait(i64 %c, i64 -1, ptr %got)
  %g = load i64, ptr %got, align 8
  %ok = icmp eq i64 %g, 1
  br i1 %ok, label %given, label %shut
given:
  ret i64 %v
shut:
  %ta = add i64 %c, 40
  %t = call i64 @rg_ld(i64 %ta)
  call void @rg_fault(i64 %t)
  unreachable
}

@rg_msg_unanswered = private constant [41 x i8] c": the agent was stopped before it replied"

; reply taken (c, at): the reply in place c, waiting for it; a place closed stops the program, at once
; also when the wait had begun, with `at` (borrowed), the place of the `receive` or the `ask` in the
; source, and why.
define i64 @rg_reply_taken(i64 %c, i64 %at) {
entry:
  %got = alloca i64, align 8
  %v = call i64 @rg_queue_wait(i64 %c, i64 -1, ptr %got)
  %g = load i64, ptr %got, align 8
  %ok = icmp eq i64 %g, 1
  br i1 %ok, label %given, label %closed
given:
  ret i64 %v
closed:
  %d = call i64 @rg_str_data(i64 %at)
  %n = call i64 @rg_slen(i64 %at)
  %p = inttoptr i64 %d to ptr
  call void @rg_fatal_at(ptr %p, i64 %n, ptr @rg_msg_unanswered, i64 41)
  unreachable
}

; try receive (c): `Some v`, or `Nothing` when c is empty.
define i64 @rg_queue_try(i64 %c) {
entry:
  %got = alloca i64, align 8
  %v = call i64 @rg_queue_poll(i64 %c, ptr %got)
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

; reply taken within (c, ms): `Ok v` when place c is answered within ms milliseconds; `Err Stopped` as
; soon as it is closed; `Err Timeout` when the time passes first. With 0 it says how the place is now.
define i64 @rg_reply_taken_within(i64 %c, i64 %ms) {
entry:
  %got = alloca i64, align 8
  %start = call i64 @rg_now_ms()
  %end = add i64 %start, %ms
  %v = call i64 @rg_queue_wait(i64 %c, i64 %end, ptr %got)
  %g = load i64, ptr %got, align 8
  switch i64 %g, label %stopped [ i64 0, label %late
                                  i64 1, label %yes ]
yes:
  %oh = call i64 @rg_ctor_Ok()
  %on = call i64 @rg_ctor_form_Ok()
  %r = call i64 @rg_ctor1(i64 %oh, i64 %on, i64 %v)
  ret i64 %r
late:
  %t = call i64 @rg_ctor_alone_Timeout()
  br label %no
stopped:
  %s = call i64 @rg_ctor_alone_Stopped()
  br label %no
no:
  %why = phi i64 [ %t, %late ], [ %s, %stopped ]
  %eh = call i64 @rg_ctor_Err()
  %en = call i64 @rg_ctor_form_Err()
  %e = call i64 @rg_ctor1(i64 %eh, i64 %en, i64 %why)
  ret i64 %e
}

; pra close (c, text): queue c, of an agent, closed with text (borrowed): a receive on it, once it is empty,
; stops the program with the text; every thread asleep on it wakes. A queue closed twice keeps
; its first text.
define i64 @rg_pra_close(i64 %c, i64 %text) {
entry:
  %lock = call i64 @rg_queue_lock_of(i64 %c)
  call void @rg_lock(i64 %lock)
  %ca = add i64 %c, 40
  %old = call i64 @rg_ld(i64 %ca)
  %open = icmp eq i64 %old, 0
  br i1 %open, label %close, label %done
close:
  %t = call i64 @rg_clone(i64 %text)
  call void @rg_st(i64 %ca, i64 %t)
  %asleep = call i64 @rg_queue_tell_all(i64 %c)
  call void @rg_unlock(i64 %lock)
  call void @rg_queue_wake_all(i64 %c, i64 %asleep)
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
