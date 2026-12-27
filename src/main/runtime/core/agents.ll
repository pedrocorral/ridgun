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
; (`rg_processors_free` is how many processors they leave), and one that waits, for another thread or in the system, is not while it waits (`rg_wait_begin`). Two
; kinds of work are given to other threads (16 R15), and they differ in who would run them if no other did.
;
; A turn of an agent (`start`) has nobody: the thread that sent the message goes on, holds nothing and never runs it. So a
; thread runs it from then on whatever else runs, a worker with nothing to do or a new one, and the system shares the
; processors among such threads. They are at most as many as the agents with a message to take.
;
; The places of a range of `||` have the thread that offered them, which holds the range and does itself every place nobody else takes (ranges.ll). They
; are taken only while a processor is free (`rg_run_claim`): a place nobody takes loses nothing. At the end of a range its thread does what those that
; took places of it have offered since, and nothing else; with none of it on
; offer it looks for as long as a sleep and a wake cost, and then sleeps, until the last of them ends or one offers again. The threads
; asleep in waits have no bound here: a worker is made when one is needed (threads.ll).
;
; A worker with nothing more to do looks for work, awake, as long as a sleep and a wake cost, whoever else looks, and then
; sleeps (`rg_places_awaited`). So it never pays more than twice what the best choice would have cost, whenever the next work
; comes; and it never looks longer than one wake for each time it sleeps, however many look at once. A thread is woken for work
; only when none looks for it, awake (`rg_looking` counts them) or called a moment ago and on its way (`rg_looker_wanted`): what is offered meanwhile
; costs its thread two loads and no call of the system. Who looks has a processor: nobody is called, and nobody goes on looking, when none is left
; beside the threads that run and those that look at the end of a range (`rg_processors_left`). A thread more than the processors
; would lie in the queue of the system behind one that computes, for milliseconds, and those who offer would take it for one that looks.
; The system may leave a thread there all the same, so a call holds others back only for as long as an answer may take (`rg_answer_ns`). A worker takes nothing before it runs, so the thread of a range goes on with its places until
; then; when it has taken some, more lie on offer and nobody else looks, it calls the next. So the wakes of a
; range follow one another, each after the worker of the last has arrived and found work, and places of a few nanoseconds do
; not put threads to sleep and wake them again.
;
; One rule for a wait that cannot end (A177): the threads that hold work of the program and are not
; asleep in a wait with no limit are counted in one word (`rg_live`, threads.ll). A thread that would leave none awake, while no place lies on
; offer, waits for what nothing can ever send or end, and the program stops. The two are not read at one moment: it reads the word, looks through
; the ranges and reads the word again, which is another each time a thread is awake no more. Read alike twice with nobody awake, it says that
; nobody was between, and so that nothing was offered or taken (`rg_none_awake`). A thread woken by what another did is counted
; awake again by that other, before the wake, and one that takes places before they are gone, so a thread about to run is never missed; one thread
; is the same rule with one thread.
;
; Agents and parallel pieces are not here: the protocol of agents and `pieces` are Ridgun of the
; runtime library (the prelude, 06 and 16 R15), written over these queues, `start`, the entries of ranges.ll,
; the block of results and `thread here`; whether somebody is there to take places is one word, which the code of the program reads (`told`).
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

; ── Work on worker threads (ADR-0014, step c) ─────────────────
; Two kinds: the turns of agents (`start`), which a thread runs from then on whatever else runs, and the places of the ranges threads
; offer (ranges.ll), which one takes only while a processor is free.
;
; ── The states of a thread, their steps, and the counts of threads ──
; This is the one place that says them: a step or a count that is not here is not in the code.
;
; Workers are threads of threads.ll; each has a state in its record (128), the word one with nothing to do sleeps on:
;   0 ended            1 nothing to do, asleep or about to be                 2 called to look for places, and on its way
;   3 started to look  4 given a turn (`start`), or started with one; it lies in the record at 136
;   5 at work          6 it looks for places
; The first thread of the program has none: it is at work from the start, and nobody calls it. A thread at work may wait, and at the end of its
; range it may look (`rg_end_looks`); its state stays 5, and the counts below say which.
;
; Each count is that of the threads in the states it names, whenever no step is under way (tests/runtime/at_rest.c reads it so):
;   rg_threads             the workers in 1 to 6
;   rg_idle                the workers in 1, 2, 3 and 6: they hold no work
;   rg_looking             the workers in 6
;   rg_processors_free     its upper half: the processors, less the workers in 4 and 5 and less the first thread; but one that waits, or looks at the end of its
;                          range, is not taken off. Its lower half: less one for each thread that looks at the end of its range
;   rg_live (low half)     the workers in 4 and 5 and the first thread, but those in a wait with no limit
;
; The steps, who takes each, and what is counted on which side of it:
;   0 to 3    who calls (`rg_looker_wanted`)       rg_idle one more before, rg_threads after
;   0 to 4    who starts a turn (`rg_start`)       a run and rg_live one more before, rg_threads after
;   1 to 2    who calls (`rg_worker_asked`)        nothing
;   1, 2 or 6 to 4   who starts a turn (`rg_worker_given`)   a run and rg_live one more before, rg_idle one less after; of one in 6, rg_looking one less
;                                                  after, by the worker itself as it leaves the look
;   4 to 5    itself (`rg_worker_main`, `rg_turn_taken`)     nothing
;   3, 2 or 1 to 6   itself (`rg_worker_main`)     rg_looking one more before; from 1 it has just ended work
;   6 to 5    itself (`rg_places_awaited`)         after it a run, when there is one; with the places taken rg_live one more, then rg_idle and rg_looking one less
;   5 to 6    itself, there, when it took none     the run it had let go before
;   6 to 1    itself (`rg_worker_main`)            rg_looking one less after
;   5 to 1    itself (`rg_worker_free`)            rg_idle one more before, the run let go after, then rg_live one less
;   1 to 0    itself (`rg_worker_main`)            rg_idle one less before, rg_threads after
; When the system gives no thread, 3 and 4 go back to 0 and the program stops. A count is raised before the step that makes it true of the thread and
; lowered after the one that ends it, so nobody reads less than there is; but for rg_idle as a worker ends, which is lowered before: no thread is started
; while one is counted there, so it may count none that will not come.
;
; Whoever moves a worker out of 1, 2 or 6 does it in one step from the state it saw: the worker itself when it takes places,
; or a thread that gives it a turn or calls it to look. So a worker never holds places and a turn at once. Places it
; takes itself, when a processor is free (`rg_run_claim`): when it is called, and when its work ends. A worker
; with nothing to do, when more have nothing to do than can run at once, ends (A176), and its stack goes back to the system.
; A worker in state 1, 2 or 6 is on the list of those with nothing to do, where it puts itself, the last to come the first to be taken: its
; memory is the one still near a processor. A thread that offers a range puts itself on the list of those with ranges.

declare i64 @rg_slot()
declare i1 @rg_records_turned(ptr, i64, i64, ptr)
declare i1 @rg_has_ranges(i64)
declare i1 @rg_places_on_offer()
declare i1 @rg_places_taken(i64, i64, i64, i64)
declare void @rg_take_run(i64)
declare i64 @rg_take_words()
declare void @rg_take_ended(i64)
declare i64 @rg_repr_true()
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
declare void @__rg_pal_spin()
declare void @rg_heap_enter()
declare void @rg_heap_leave()
declare i64 @__rg_pal_futex_wake(i64, i64)

; The turns started that have not ended: the end of the program waits for them (`rg_work_settle`). A range ends in the call that offered it, so it
; is part of a turn or of the first thread.
@rg_jobs_active = internal global i64 0

; The workers with nothing to do, and the threads with ranges (threads.ll, "Lists of threads"; ranges.ll).
@rg_resting = internal global [3 x i64] zeroinitializer
@rg_offering = external global [3 x i64]

; The processors free: those the process may use, less the threads that run work now, the first of the program and the workers, those not in a
; wait. The first runs from the start. It may be below zero: a turn takes no processor's leave, nor does a thread that comes back from a wait.
; The library reads it before it offers a range (`free word`, `told`). And a number each end of the last turn changes, for `rg_work_settle` to
; sleep on. The word holds two counts, so that they change in one step: the processors free in its upper half, less one in the lower half for each thread that
; looks at the end of its range, which runs nothing and keeps a processor (`rg_processors_left`). It is above zero when a processor is free, and only then, and that is all the program asks of it.
@rg_processors_free = internal global i64 0
@rg_settle_seq = internal global i32 0

; How many threads run work at once: one for each processor the process may use (design 16 R15),
; read from the system once, when the runtime starts (`rg_work_init`).
@rg_processors = internal global i64 1

declare i64 @__rg_pal_processors()

define void @rg_work_init() {
  %n = call i64 @__rg_pal_processors()
  store atomic i64 %n, ptr @rg_processors release, align 8
  %f = sub i64 %n, 1
  %w = shl i64 %f, 32
  store atomic i64 %w, ptr @rg_processors_free release, align 8
  ret void
}

define internal i64 @rg_runs_at_once() alwaysinline {
  %n = load atomic i64, ptr @rg_processors acquire, align 8
  ret i64 %n
}

; One more thread running, when a processor is free: 1, else 0. The one rule of who may take places.
define internal i1 @rg_run_claim() {
entry:
  %r = load atomic i64, ptr @rg_processors_free monotonic, align 8
  br label %try
try:
  %cur = phi i64 [ %r, %entry ], [ %seen, %cas ]
  %room = icmp sgt i64 %cur, 0
  br i1 %room, label %cas, label %no
cas:
  %n = sub i64 %cur, 4294967296
  %c = cmpxchg ptr @rg_processors_free, i64 %cur, i64 %n acq_rel monotonic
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
  %o = atomicrmw add ptr @rg_processors_free, i64 4294967296 acq_rel
  ret void
}

; free word (w): where the word lies that is above zero while somebody could take what a thread holds back during a place, as an Int (`told` reads it): the
; processors free; or, for places that may wait (w), a word that always is, since a thread that waits frees its processor (16 R15).
@rg_always = internal constant i64 1
define i64 @rg_free_word(i64 %wv) {
  %yes = call i64 @rg_repr_true()
  %w = icmp eq i64 %wv, %yes
  %p = select i1 %w, ptr @rg_always, ptr @rg_processors_free
  %v = call i64 @rg_word_place(ptr %p)
  ret i64 %v
}

; The place of a word of the runtime, as an Int: its address, which is even, in the bits of a number.
define i64 @rg_word_place(ptr %p) alwaysinline {
  %a = ptrtoint ptr %p to i64
  %w = or i64 %a, 1
  ret i64 %w
}

; The thread that runs this is about to wait, for another thread or in the system. It lets its run go, and a worker is
; called for the work offered that waits for a run (`rg_looker_wanted`). On one processor that is what lets an agent run while the first
; thread sleeps or reads. It hangs on no time: when nobody is called, somebody looks or is on the way, and sees what lies on offer.
define void @rg_wait_begin() {
  call void @rg_run_release()
  call void @rg_looker_called()
  ret void
}

; The thread came back from its wait: it runs again, at once, also when as many run as the processors; the next worker
; that ends its work then looks, and finds no run while as many run as may (`rg_places_awaited`).
define void @rg_wait_end() {
  %o = atomicrmw sub ptr @rg_processors_free, i64 4294967296 acq_rel
  ret void
}

; The processors left for a thread that would look, or goes on looking, beside the threads that run and those that look at the end of a range.
; Below zero when those are more than the processors.
define i64 @rg_processors_left() {
  %w = load atomic i64, ptr @rg_processors_free seq_cst, align 8
  %m = sub i64 0, %w
  %ends = and i64 %m, 4294967295
  %f0 = add i64 %w, %ends
  %free = ashr i64 %f0, 32
  %n = sub i64 %free, %ends
  ret i64 %n
}

; A thread at the end of its range has nothing to do and looks for what the threads it waits for offer: it runs no more, and keeps its
; processor. The three ways on: it has places or waits for nobody, and runs; or it has looked long enough, and sleeps, so that its processor is there for a
; worker. Each is one step on the one word, so nobody reads a processor less than there is, and calls no one, while a thread goes from one to the other.
define void @rg_end_looks() {
  %o = atomicrmw add ptr @rg_processors_free, i64 4294967295 seq_cst
  ret void
}

define void @rg_end_runs() {
  %o = atomicrmw sub ptr @rg_processors_free, i64 4294967295 seq_cst
  ret void
}

define void @rg_end_sleeps() {
  %o = atomicrmw add ptr @rg_processors_free, i64 1 seq_cst
  call void @rg_looker_called()
  ret void
}

; What each counts is said above ("The states of a thread"). `rg_called` is the record of the one last called to look, 0 before any was: whether it is
; still on its way is read from its own state, and since when from its record (168).
@rg_live = external global i64
@rg_idle = internal global i64 0
@rg_looking = internal global i64 0
@rg_called = internal global i64 0
@rg_settle_waiters = internal global i64 0

; n threads more are awake.
define void @rg_awake_add(i64 %n) alwaysinline {
  %o = atomicrmw add ptr @rg_live, i64 %n acq_rel
  ret void
}

; One thread awake less: the word this left. Its high half is another each time, so a word read twice alike with no thread awake says
; that none was between the two.
define i64 @rg_awake_less() alwaysinline {
  %o = atomicrmw add ptr @rg_live, i64 4294967295 acq_rel
  %live = add i64 %o, 4294967295
  ret i64 %live
}

; 1 when a word of `rg_live` counts no thread awake (its low half).
define i1 @rg_none_awake_in(i64 %live) alwaysinline {
  %a = and i64 %live, 4294967295
  %z = icmp eq i64 %a, 0
  ret i1 %z
}

; The calling thread starts a wait with no limit: it lets its run go, a worker is called for the
; work offered, and the thread is awake no more. The word of `rg_live` this left.
define i64 @rg_sleep_start() {
  call void @rg_wait_begin()
  %live = call i64 @rg_awake_less()
  ret i64 %live
}

; No thread was awake when the caller counted itself out, and its wait has not ended; `live` is the
; word of `rg_live` its own step left. With places on offer a worker is called for them. With none, and nobody awake since, nothing can ever send
; or end, and the program stops: only a thread awake offers places, and one that takes some is counted awake before they are gone.
define void @rg_none_awake(i64 %live) {
entry:
  %any = call i1 @rg_places_on_offer()
  br i1 %any, label %call, label %same
same:
  %now = load atomic i64, ptr @rg_live seq_cst, align 8
  %none = icmp eq i64 %now, %live
  br i1 %none, label %stop, label %done
stop:
  call void @rg_fatal(ptr @rg_msg_deadlock, i64 78)
  unreachable
call:
  fence seq_cst
  call void @rg_looker_wanted()
  br label %done
done:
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
  %u = call i64 @rg_awake_less()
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

; Places may lie on offer that no worker has seen: one is called to look for them, when some do (`rg_looker_wanted`). The caller has let a run
; go, or stopped looking.
define void @rg_looker_called() {
entry:
  fence seq_cst
  %l = load atomic i64, ptr @rg_looking seq_cst, align 8
  %some = icmp ne i64 %l, 0
  br i1 %some, label %done, label %ask
ask:
  %any = call i1 @rg_places_on_offer()
  br i1 %any, label %call, label %done
call:
  call void @rg_looker_wanted()
  br label %done
done:
  ret void
}

; Places lie on offer: a worker is called to look for them, an idle one or a new thread, unless one looks already, no
; processor is left for it, or one was called so short a time ago that it may still come. The caller has first put the places on offer, let a run go, or stopped looking, and set that
; before the reads here by a fence, and a worker that stops looking, or lets a run go, reads the offers after it: so of two threads that do both
; at once, one sees what the other did, and no place is left on offer with every worker asleep. The clock is read only here, when one may be called. Nobody is kept from calling by a count of promises: each reason not to call is a thread that
; looks once more after it was read, and so sees what lies on offer. On a target of one thread nobody is called: `part taken` gives them all to the thread that offered them. A thread started is counted among those with nothing to do from
; before it starts, so a system that gives none is told how many wait. None is started while one has nothing to do: each counted so is on its way, or being
; called by another thread, or reads the offers once more before it sleeps, or as it is given a turn; one that ends is not counted from before its last step.
define void @rg_looker_wanted() {
entry:
  %others = call i1 @__rg_pal_has_threads()
  br i1 %others, label %look, label %done
look:
  %l = load atomic i64, ptr @rg_looking seq_cst, align 8
  %some = icmp ne i64 %l, 0
  br i1 %some, label %done, label %room
room:
  %left = call i64 @rg_processors_left()
  %none = icmp sle i64 %left, 0
  br i1 %none, label %done, label %open
open:
  %now = call i64 @__rg_pal_clock_ns(i64 0)
  %way = call i1 @rg_called_comes(i64 %now)
  br i1 %way, label %done, label %ask
ask:
  %woken = call i1 @rg_worker_asked(i64 %now)
  br i1 %woken, label %done, label %start
start:
  %s = cmpxchg ptr @rg_idle, i64 0, i64 1 seq_cst seq_cst
  %alone = extractvalue { i64, i1 } %s, 1
  br i1 %alone, label %new, label %done
new:
  %t = call i64 @rg_thread_start(i64 ptrtoint (ptr @rg_worker_main to i64), i64 0)
  %r = shl i64 %t, 12
  call void @rg_called_is(i64 %r, i64 %now)
  br label %done
done:
  ret void
}

; Whether the worker last called is on its way, by its own state, and was called so short a time ago that it may still come.
define internal i1 @rg_called_comes(i64 %now) {
entry:
  %r = load atomic i64, ptr @rg_called seq_cst, align 8
  %none = icmp eq i64 %r, 0
  br i1 %none, label %no, label %state
state:
  %p = call ptr @rg_state_of(i64 %r)
  %s = load atomic i32, ptr %p seq_cst, align 4
  switch i32 %s, label %no [ i32 2, label %way
                             i32 3, label %way ]
way:
  %a = add i64 %r, 168
  %ap = inttoptr i64 %a to ptr
  %at = load atomic i64, ptr %ap monotonic, align 8
  %for = sub i64 %now, %at
  %answer = call i64 @rg_answer_ns()
  %soon = icmp slt i64 %for, %answer
  ret i1 %soon
no:
  ret i1 false
}

; The worker of record r is the one last called, now.
define internal void @rg_called_is(i64 %r, i64 %now) {
  %a = add i64 %r, 168
  %ap = inttoptr i64 %a to ptr
  store atomic i64 %now, ptr %ap monotonic, align 8
  store atomic i64 %r, ptr @rg_called seq_cst, align 8
  ret void
}

; The nanoseconds in which a worker called has come, when the system gives it a processor: twice what a wake costs. One that has not lies in the queue of a processor
; at work, however many are free, and may lie there for milliseconds; until it comes it is no reason to call no other.
define internal i64 @rg_answer_ns() alwaysinline {
  %l = call i64 @rg_look_ns()
  %n = mul i64 %l, 2
  ret i64 %n
}

; Whether a worker asleep was found, moved to state 2 and woken. One found in state 2 or 6 was called before and has
; not come, or has begun to look since the caller found nobody looking: it is passed over, and goes behind the others. Whoever takes a worker off the list and leaves it in
; state 1, 2 or 6 puts it back, so a worker that can be taken is on the list, and one at work or ended is off it once it was seen. No more are passed over than
; have nothing to do.
define internal i1 @rg_worker_asked(i64 %now) {
entry:
  %all = load atomic i64, ptr @rg_idle acquire, align 8
  br label %next
next:
  %n = phi i64 [ %all, %entry ], [ %n, %try ], [ %n1, %again ]
  %r = call i64 @rg_records_take(ptr @rg_resting, i64 176)
  %none = icmp eq i64 %r, 0
  br i1 %none, label %no, label %try
try:
  %rec = call ptr @rg_state_of(i64 %r)
  %x = cmpxchg ptr %rec, i32 1, i32 2 seq_cst seq_cst
  %was = extractvalue { i32, i1 } %x, 0
  switch i32 %was, label %next [ i32 1, label %called
                                 i32 2, label %comes
                                 i32 6, label %comes ]
called:
  call void @rg_called_is(i64 %r, i64 %now)
  call void @rg_worker_rests(i64 %r)
  call void @rg_worker_told(i64 %r)
  ret i1 true
comes:
  fence seq_cst
  call void @rg_records_put(ptr @rg_resting, i64 176, i64 %r, i1 false)
  %over = icmp sle i64 %n, 0
  br i1 %over, label %no, label %again
again:
  %n1 = sub i64 %n, 1
  br label %next
no:
  ret i1 false
}

; Where the state of the worker of record r lies.
define internal ptr @rg_state_of(i64 %r) alwaysinline {
  %a = add i64 %r, 128
  %p = inttoptr i64 %a to ptr
  ret ptr %p
}

; Whether the state of the worker of record r was `from`, and is `to` now.
define internal i1 @rg_state_moved(i64 %r, i32 %from, i32 %to) alwaysinline {
  %p = call ptr @rg_state_of(i64 %r)
  %x = cmpxchg ptr %p, i32 %from, i32 %to seq_cst seq_cst
  %ok = extractvalue { i32, i1 } %x, 1
  ret i1 %ok
}

; Worker r, in state 1, 2 or 6, is on the list of those that can be taken.
define internal void @rg_worker_rests(i64 %r) {
  fence seq_cst
  call void @rg_records_put(ptr @rg_resting, i64 176, i64 %r, i1 true)
  ret void
}

; The calling worker, whose state is at %stp, can be taken from now on: it has nothing to do (1), or looks (6).
define internal void @rg_worker_open(ptr %stp, i32 %state) {
  store atomic i32 %state, ptr %stp seq_cst, align 4
  %sa = ptrtoint ptr %stp to i64
  %r = sub i64 %sa, 128
  call void @rg_worker_rests(i64 %r)
  ret void
}

; The worker of the record r, whose state has changed, wakes to read it.
define internal void @rg_worker_told(i64 %r) alwaysinline {
  %sta = add i64 %r, 128
  %w = call i64 @__rg_pal_futex_wake(i64 %sta, i64 1)
  ret void
}

; The turn f, whose holder goes with it, given to a worker with nothing to do: 1, or 0 when there is none. One that looks for
; places is awake and needs no wake, and one called to look comes by itself: it finds the turn instead, and another worker is called when places wait and nobody else looks.
define internal i1 @rg_worker_given(i64 %f) {
entry:
  br label %next
next:
  %r = call i64 @rg_records_take(ptr @rg_resting, i64 176)
  %none = icmp eq i64 %r, 0
  br i1 %none, label %no, label %try
try:
  %sleeps = call i1 @rg_state_moved(i64 %r, i32 1, i32 4)
  br i1 %sleeps, label %wake, label %awake
wake:
  call void @rg_turn_put(i64 %r, i64 %f)
  call void @rg_worker_told(i64 %r)
  br label %called
awake:
  %comes = call i1 @rg_state_moved(i64 %r, i32 2, i32 4)
  br i1 %comes, label %instead, label %looks
looks:
  %ends = call i1 @rg_state_moved(i64 %r, i32 6, i32 4)
  br i1 %ends, label %instead, label %next
instead:
  call void @rg_turn_put(i64 %r, i64 %f)
  br label %called
called:
  ; it has work now, and somebody may have called nobody because it had none
  call void @rg_looker_called()
  ret i1 true
no:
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
; processor's leave as places on offer do. It is counted awake and running before it is given, by the thread that starts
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
  %o = atomicrmw sub ptr @rg_processors_free, i64 4294967296 acq_rel
  %given = call i1 @rg_worker_given(i64 %fc)
  br i1 %given, label %done, label %new
new:
  %t = call i64 @rg_thread_start(i64 ptrtoint (ptr @rg_worker_main to i64), i64 %fc)
  br label %done
done:
  ret i64 0
}

; A worker looks from now on.
define internal void @rg_look_begun() alwaysinline {
  %n = atomicrmw add ptr @rg_looking, i64 1 seq_cst
  ret void
}

; A worker that looked has taken places or a turn, or looks no more: when no other looks, one may be called.
define internal void @rg_look_ended() alwaysinline {
  %n = atomicrmw sub ptr @rg_looking, i64 1 seq_cst
  fence seq_cst
  ret void
}

; The nanoseconds a worker looks for work before it sleeps: what the system takes, about, to put a
; thread to sleep and wake it on another processor. One that looks as long as a wake costs and then
; sleeps has never spent more than twice the least that could be spent, whenever the work comes.
define i64 @rg_look_ns() alwaysinline {
  ret i64 50000
}

; The nanoseconds a range must have lain on offer, watched by a worker, before that worker takes of it or asks its thread for places: what a take costs, about,
; the two threads added. Measured on eight cores by ranges of eight places of some nanoseconds: 850 for each take while a worker is
; awake to take. When a range has kept its thread this long, what is left of it is likely worth the take, which work already done
; has paid for; a lighter one has ended before, and nobody came to it. Twice as
; long or more only delays the places that cost.
define internal i64 @rg_worth_ns() alwaysinline {
  ret i64 1000
}

; The thread at h is watched no more: the next on the list of those with ranges comes to its front, and h goes behind the
; others, or leaves it when it has none. One alone on it stays: 0, and no other is there to be watched.
define internal i1 @rg_offering_turned(i64 %h) alwaysinline {
  %turned = call i1 @rg_records_turned(ptr @rg_offering, i64 184, i64 %h, ptr @rg_has_ranges)
  ret i1 %turned
}

; Whether the calling worker, which looks and whose state is at %stp, has places from now on, those of the take t, and a run claimed for them. It watches the
; first of the threads with ranges: once the oldest range there has been the same for `rg_worth_ns`, it takes of it (`rg_places_taken`); when
; that range has gone before, it watches the next thread, so the light ranges of one never hide those of another; a thread found
; with none is passed over at once. What tells it that the range is the same, and that there is one, is one word of that thread's
; record, read with no lock (`rg_oldest_changed`). It is read when a watch begins and once `rg_worth_ns` later, and not between:
; each read takes the line from the thread that writes it with every range, which then waits for it, and what lay between the two
; asks for no more than the two. A thread that had none left to take has been asked for some: the watch begins again, there or at the next.
; The clock is the watcher's: the thread that offers reads none while one looks. It gives its processor to nobody between two looks at the clock, for the system may
; give it back milliseconds later to one that is still said to look: it gave it up once before it began (`rg_look_comes`), and it looks no
; more when no processor is left for it. It says it is at work (5) before it takes, so nobody gives it a turn as it does.
; 0 when it took none in `rg_look_ns`, when no processor was left, or when it was given a turn instead. Why a clock and not a count of looks: both bounds are times, and what a
; look costs differs with the machine and with who else waits for the processor.
define internal i1 @rg_places_awaited(ptr %stp, i64 %tk) {
entry:
  %t0 = call i64 @__rg_pal_clock_ns(i64 0)
  br label %again
again:
  ; the thread watched (0 none), its word when the watch began, and when that was
  %r = phi i64 [ 0, %entry ], [ %r1, %rest ]
  %v = phi i64 [ 0, %entry ], [ %v1, %rest ]
  %s = phi i64 [ 0, %entry ], [ %s1, %rest ]
  %t = call i64 @__rg_pal_clock_ns(i64 0)
  %watched = icmp ne i64 %r, 0
  %for = sub i64 %t, %s
  %worth = call i64 @rg_worth_ns()
  %short = icmp slt i64 %for, %worth
  %early = and i1 %watched, %short
  br i1 %early, label %time, label %front
front:
  %h = call i64 @rg_records_first(ptr @rg_offering)
  %no = icmp eq i64 %h, 0
  br i1 %no, label %time, label %see
see:
  %wa = add i64 %h, 496
  %wp = inttoptr i64 %wa to ptr
  %w = load atomic i64, ptr %wp acquire, align 8
  %bit = and i64 %w, 1
  %some = icmp ne i64 %bit, 0
  %samer = icmp eq i64 %h, %r
  %samew = icmp eq i64 %w, %v
  %same = and i1 %samer, %samew
  %lain = and i1 %same, %some
  br i1 %lain, label %own, label %other
other:
  ; the thread watched has another range by now, or this one has none: the next one's turn, if there is another
  %none = xor i1 %some, true
  %past = or i1 %samer, %none
  br i1 %past, label %pass, label %time
pass:
  %turned = call i1 @rg_offering_turned(i64 %h)
  br i1 %turned, label %front, label %time
own:
  %c = cmpxchg ptr %stp, i32 6, i32 5 seq_cst seq_cst
  %ok = extractvalue { i32, i1 } %c, 1
  br i1 %ok, label %claim, label %ended
claim:
  %got = call i1 @rg_run_claim()
  br i1 %got, label %take, label %back
take:
  %has = call i1 @rg_places_taken(i64 %h, i64 0, i64 1, i64 %tk)
  br i1 %has, label %found, label %release
release:
  ; a run claimed for nothing may have hidden from another thread that there was room: the look goes on, and reads the offers again
  call void @rg_run_release()
  %left = call i1 @rg_offering_turned(i64 %h)
  br label %back
back:
  call void @rg_worker_open(ptr %stp, i32 6)
  br label %time
time:
  %r1 = phi i64 [ %r, %again ], [ 0, %front ], [ %h, %other ], [ %h, %pass ], [ 0, %back ]
  %v1 = phi i64 [ %v, %again ], [ 0, %front ], [ %w, %other ], [ %w, %pass ], [ 0, %back ]
  %s1 = phi i64 [ %s, %again ], [ 0, %front ], [ %t, %other ], [ %t, %pass ], [ 0, %back ]
  %st = load atomic i32, ptr %stp acquire, align 4
  %looks = icmp eq i32 %st, 6
  br i1 %looks, label %clock, label %ended
clock:
  %d = sub i64 %t, %t0
  %most = call i64 @rg_look_ns()
  %over = icmp sge i64 %d, %most
  br i1 %over, label %ended, label %room
room:
  %left1 = call i64 @rg_processors_left()
  %none1 = icmp sle i64 %left1, 0
  br i1 %none1, label %ended, label %rest
rest:
  call void @__rg_pal_spin()
  br label %again
found:
  ret i1 true
ended:
  ret i1 false
}

; One turn less that has not ended: with the last one, the end of the program goes on (`rg_work_settle`).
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

; A worker that has nothing to run is about to look. It gives its processor up once: a wake may have put it on the processor of the
; thread that called it, which then goes on at once. It is counted among those that look only when it is back, so while it is away
; another may be called, and it is counted before its state says so, so who no more finds it on its way finds it looking. Why not at each
; turn of the look: it is then counted while it is away, or, taken out of the count each time, most ranges find nobody that looks and
; pay for the clock and the list of the workers. Who is counted here goes to the look and nowhere else: that a turn was given meanwhile is
; found there, and the one way out of the look takes the worker out of the count.
define internal void @rg_look_comes() alwaysinline {
  call void @__rg_pal_yield()
  call void @rg_look_begun()
  ret void
}

; The life of a worker. It starts with the turn it is given, or, with none (0), as one called to look for places
; (`rg_looker_wanted`). It runs what it has, then looks for more, and sleeps when
; no work came for as long as a wake costs. What it takes of a range lies in a record of its own call (ranges.ll).
define void @rg_worker_main(i64 %given) {
entry:
  %words = call i64 @rg_take_words()
  %tp = alloca i64, i64 %words, align 8
  %q = ptrtoint ptr %tp to i64
  call void @rg_heap_enter()
  %slot = call i64 @rg_slot()
  %stp = call ptr @rg_rec_state(i64 %slot)
  %sta = ptrtoint ptr %stp to i64
  %me = sub i64 %sta, 128
  %seeks = icmp eq i64 %given, 0
  br i1 %seeks, label %opens, label %starts
opens:
  call void @rg_look_comes()
  call void @rg_worker_open(ptr %stp, i32 6)
  br label %look
starts:
  store atomic i32 5, ptr %stp seq_cst, align 4
  br label %turn
look:
  %has = call i1 @rg_places_awaited(ptr %stp, i64 %q)
  br i1 %has, label %found, label %empty
found:
  ; another is called when more waits and none looks
  %i1 = atomicrmw sub ptr @rg_idle, i64 1 acq_rel
  call void @rg_look_ended()
  call void @rg_looker_called()
  br label %piece
empty:
  ; nothing to do first, then not looking: a thread that finds nobody looking finds this worker to call. A range
  ; offered while it still looked called nobody, so one is called for it here, maybe this one
  %e = cmpxchg ptr %stp, i32 6, i32 1 seq_cst seq_cst
  %eok = extractvalue { i32, i1 } %e, 1
  br i1 %eok, label %rests, label %ended
rests:
  call void @rg_worker_rests(i64 %me)
  br label %ended
ended:
  call void @rg_look_ended()
  call void @rg_looker_called()
  br label %wait
handed:
  %fg = call i64 @rg_turn_taken(ptr %stp)
  br label %turn
turn:
  %f = phi i64 [ %given, %starts ], [ %fg, %handed ]
  call void @rg_turn_run(i64 %f)
  call void @rg_worker_free(ptr %stp)
  call void @rg_work_ended()
  br label %over
piece:
  call void @rg_take_run(i64 %q)
  call void @rg_worker_free(ptr %stp)
  call void @rg_take_ended(i64 %q)
  br label %over
over:
  ; awake no more once its work is told ended; then the ranges, for the run it gave back
  %al = call i64 @rg_awake_less()
  br label %told
told:
  %from = phi i32 [ 1, %over ], [ 2, %comes ]
  call void @rg_look_comes()
  %c = cmpxchg ptr %stp, i32 %from, i32 6 seq_cst seq_cst
  %cok = extractvalue { i32, i1 } %c, 1
  br i1 %cok, label %look, label %ended
wait:
  %st = load atomic i32, ptr %stp acquire, align 4
  switch i32 %st, label %rest [ i32 2, label %comes
                                i32 4, label %handed ]
comes:
  ; called, and here: it looks, unless it was given a turn on its way
  br label %told
rest:
  ; nothing to do, and more workers have nothing to do than can run at once: this one ends
  %ni = load atomic i64, ptr @rg_idle acquire, align 8
  %most = call i64 @rg_runs_at_once()
  %many = icmp sgt i64 %ni, %most
  br i1 %many, label %less, label %sleep
less:
  ; counted no more first, by one step from the count it saw, so no more end than are too many
  %nl = sub i64 %ni, 1
  %ln = cmpxchg ptr @rg_idle, i64 %ni, i64 %nl seq_cst seq_cst
  %lnok = extractvalue { i64, i1 } %ln, 1
  br i1 %lnok, label %leave, label %wait
leave:
  %lv = cmpxchg ptr %stp, i32 1, i32 0 acq_rel monotonic
  %lvok = extractvalue { i32, i1 } %lv, 1
  br i1 %lvok, label %gone, label %stays
stays:
  ; called or given a turn before that step
  %i4 = atomicrmw add ptr @rg_idle, i64 1 seq_cst
  br label %wait
gone:
  call void @rg_heap_leave()
  call void @rg_region_left(i64 %me)
  %t3 = atomicrmw sub ptr @rg_threads, i64 1 acq_rel
  ret void
sleep:
  %w = call i64 @rg_idle_wait(i64 %sta, i64 1, i64 -1)
  br label %wait
}

; The worker has run its work: it has nothing to do, and gives its run back, before the thread that waits for its places wakes, so a
; caller that offers or starts again at once finds this worker and starts no other thread.
define internal void @rg_worker_free(ptr %stp) {
  %i = atomicrmw add ptr @rg_idle, i64 1 acq_rel
  call void @rg_worker_open(ptr %stp, i32 1)
  call void @rg_run_release()
  ret void
}

; The end of a program: the thread sleeps until the turns not
; yet ended have run to their end, so a message sent to an agent before `main` returns is handled. No range of its own is left by then.
define void @rg_work_settle() {
entry:
  %n = load atomic i64, ptr @rg_jobs_active acquire, align 8
  %none = icmp eq i64 %n, 0
  br i1 %none, label %done, label %join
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

; ── The block of the results of parallel pieces (16 R15) ──────
; One block for a range: `block made` makes it, each piece stores its result at its own place in the code
; of the program (`place written`, back/lir/layout `piece placed`: no call),
; and `block as list` gives it as the list of the results, in the order of the indexes. The block is
; a list whose places are not set when it is made: only the rounds of the library make one (common/builtins,
; `thread fn rows`), each writes every place once, and none lets it go or reads it before its last place is done.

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

; pages spanned (v): how many pages the bytes of v lie in past the one its maker wrote in, new from the system or used before, of the largest the system clears at
; once (`__rg_pal_page_bytes`). The maker of a block writes its header, which ends where its bytes begin, so that page is there: a block within one page has none to open.
; 0 where one thread runs, since nobody comes to a page beside it.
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
  %ph = call i64 @rg_page_made(i64 %a, i64 %p)
  %pl = udiv i64 %last, %p
  %c = sub i64 %pl, %ph
  br label %none
none:
  %r = phi i64 [ 0, %entry ], [ 0, %count ], [ %c, %pages ]
  %w = call i64 @rg_int(i64 %r)
  ret i64 %w
}

; The page, of p bytes each, of the byte before a: where the header of the bytes from a on ends.
define internal i64 @rg_page_made(i64 %a, i64 %p) alwaysinline {
  %h = sub i64 %a, 1
  %ph = udiv i64 %h, %p
  ret i64 %ph
}

; page opened (v, i): the page i of those `pages spanned` counts is there to be written when the pieces come, and every place of v is as it
; was. The first byte of v in that page is exchanged for 0 where it is 0: the processor asks for the page as it does for a
; write, whatever the byte is, and one fault brings it (a read before a write would bring two).
define i64 @rg_page_opened(i64 %v, i64 %iv) {
  %i = ashr i64 %iv, 1
  %s = call { i64, i64 } @rg_made_span(i64 %v)
  %a = extractvalue { i64, i64 } %s, 0
  %p = call i64 @__rg_pal_page_bytes()
  %ph = call i64 @rg_page_made(i64 %a, i64 %p)
  %past = add i64 %i, 1
  %pi = add i64 %ph, %past
  %start = mul i64 %pi, %p
  %ptr = inttoptr i64 %start to ptr
  %was = cmpxchg ptr %ptr, i8 0, i8 0 monotonic monotonic, align 1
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
; sleeps nor does the places on offer. A thread asleep with no limit is awake no more (the rule of a wait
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
  %live = call i64 @rg_awake_less()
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
