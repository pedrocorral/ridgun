; ============================================================
; src/main/runtime/core/agents.ll
; Queues, jobs and agents (FR-COMP-009, FR-COMP-026 §6), and the entries that use them
; (core/entries.ll).
; @implements FR-COMP-009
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
; A thread runs or waits, whoever started it, the first of the program among them. Two kinds of work are given to other threads (16 R15), and they differ in who
; would run them if no other did.
;
; A turn of an agent (`start`) has nobody: the thread that sent the message goes on, holds nothing and never runs it. So a
; thread runs it from then on whatever else runs, one that looks for work, a worker parked or a new one, and the system shares the
; processors among such threads. They are at most as many as the agents with a message to take.
;
; The places of a range of `||` have the thread that offered them, which holds the range and does itself every place nobody else takes (ranges.ll). They
; are taken only while a processor is free (`rg_look_takes_places`): a place nobody takes loses nothing. At the end of a range its thread does what those that
; took places of it have offered since, and nothing else; with none of it on
; offer it looks for as long as a sleep and a wake cost, and then sleeps, until the last of them ends or one offers again. The threads
; asleep in waits have no bound here: a worker is made when one is needed (threads.ll).
;
; A worker with nothing more to do looks for work, awake, as long as a sleep and a wake cost, whoever else looks, and then
; sleeps (`rg_work_awaited`). So it never pays more than twice what the best choice would have cost, whenever the next work
; comes. Who looks has a processor: a thread more than the processors would lie in the queue of the system behind one that computes, for milliseconds. Who is called, and how
; it is known who looks, is said below ("Who runs, who looks and who sleeps").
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

; A queue of the runtime's own is no value of the program, so it is not among its live blocks; one of the program is.
define i64 @rg_queue_new() {
  %q = call i64 @rg_queue_made()
  call void @rg_live_add(i64 1)
  ret i64 %q
}

define internal i64 @rg_queue_made() {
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

; ── Work on worker threads (ADR-0014, step c; 16 R15, *Workers*) ─────────────────
; Work lies on offer in two places: the turns started and not yet taken, in one queue (`start`), and the ranges of the threads that offer (ranges.ll).
; Nobody is handed work. A thread that looks finds it: a turn at once and whatever else runs, places of a range only while a processor is free.
;
; ── Who runs, who looks and who sleeps ──
; This is the one place that says it: a step that is not here is not in the code.
;
; `rg_pool` is one word that holds three counts:
;   free    the processors the process may use, less the threads at work; below zero when more are at work
;   ends    the threads that look at the end of a range of their own
;   looks   the workers that look: awake with nothing to do, or called and on their way
; and is free * 2^40 - ends * 2^20 - looks: so it is above zero exactly when a processor is free, and that is all `told` reads of it. Each thread keeps 2^30
; of the 2^47 addresses of a process, so no count comes near 2^20. A processor is left when free less ends less looks is above zero: who looks holds one.
; The first thread of the program is at work from the start.
;
; A thread changes what it is counted as in one step on that word, and nobody else changes it for it, but for who calls a worker and counts it before it comes.
; No other word says what a thread does. A worker with nothing to do is parked: it is on the list of the parked, `rg_parked`, asleep on a word of its own
; record (128) or about to be. That word is 0 from before the worker goes on the list, and 1 from when a caller that took it off the list calls it: one
; writes it at a time.
;
; The steps, who takes each, and in which order:
;   parked to looking        who calls (`rg_worker_called`): looks one more, from a word that allows the call; then the worker is taken off the list and woken.
;                            A thread started is counted the same way before it starts (`rg_worker_comes`)
;   looking to work          the worker: looks one less and free one less in one step; for places from a word that says a processor is free (`rg_look_takes_places`)
;   work to looking          the worker, its work ended: free one more and looks one more in one step; then it tells the end of its work, and looks
;   looking to parked        the worker (`rg_worker_main`): on the list; then looks one less; then it reads the offers once more, and calls when work lies there.
;                            It may be the one called: its word is 1 before it sleeps, and it does not
;   parked to ended          the worker, when it has slept for the grace of the heap (heap.ll) with nobody calling it, and more are parked than can run at once: it leaves the list from
;                            where it lies, asked and done under the lock of the list (`rg_records_leave`); the word does not change. Else it gives its memory back and sleeps on with no limit
;   work to a wait           the thread (`rg_wait_begin`): free one more; then it calls. Back: free one less, whatever the word says (`rg_wait_end`)
;   work to looking at the end of its range     the thread (`rg_end_looks`): free one more and ends one more in one step. Back the same way (`rg_end_runs`)
;   from there to asleep there                  the thread (`rg_end_sleeps`): ends one less; then it reads its takes once more; then it calls. Back as from a wait
;
; Who is called. A thread calls after it has put work on offer, let a processor go, or stopped looking, and after nothing else: for the turns, while fewer look than turns
; lie in the queue, whatever is left; for places, when none looks and a processor is left. So of all that offer at one moment one calls, and what is offered
; while a worker looks or is on its way costs its thread one load. The wakes of a range follow one another, each after the worker of the last has
; found work, and places of a few nanoseconds put no thread to sleep and wake none.
;
; How long a worker stays parked. The workers a program keeps are as many as can run at once, which is all that ranges can use. Turns need more: a thread for each that runs or waits, and those
; are kept for the grace after their last call, so that agents that take turns about make no thread for each turn. One moment and one question for every worker: none is parked for good
; or for a time when it parks (A176).
;
; No work is left on offer with nobody to come. Who offers writes the offer and then reads the word; who stops looking changes the word and then
; reads the offers; both in the one order all threads see. So of two that do it at one moment one sees the other. Who is counted among those that look goes to
; the look and to nothing else, and the one way out of the look is the step that takes it out of the count.

declare i64 @rg_slot()
declare i1 @rg_records_turned(ptr, i64, i64, ptr)
declare i1 @rg_has_ranges(i64)
declare i1 @rg_places_on_offer()
declare i1 @rg_places_taken(i64, i64, i64, i64)
declare void @rg_take_run(i64)
declare i64 @rg_take_words()
declare void @rg_take_ended(i64)
declare i64 @rg_repr_true()
declare ptr @rg_rec_called(i64)
declare i64 @rg_thread_start(i64, i64)
declare void @rg_fatal_count(ptr, i64, i64, ptr, i64)
declare void @rg_records_put(ptr, i64, i64, i1)
declare i1 @rg_records_leave(ptr, i64, i64, i64)
declare i64 @rg_records_first(ptr)
declare i64 @rg_records_take(ptr, i64)
declare i64 @rg_records_count(ptr)
declare void @rg_region_left(i64)
@rg_threads = external global i64
declare i64 @rg_idle_wait(i64, i64, i64)
declare i64 @rg_idle_first(i64, i64, i64, i64, i1)
declare i64 @rg_idle_past(i64, i64, i64, i64)
declare i1 @rg_idle_nothing(i64, i64)
declare i64 @rg_heap_grace_ns()
declare i64 @__rg_pal_clock_ns(i64)
declare void @__rg_pal_yield()
declare void @__rg_pal_spin()
declare void @rg_heap_enter()
declare void @rg_heap_leave()
declare i64 @__rg_pal_futex_wake(i64, i64)

; The turns started that have not ended: the end of the program waits for them (`rg_work_settle`). A range ends in the call that offered it, so it
; is part of a turn or of the first thread. And a number each end of the last turn changes, for `rg_work_settle` to sleep on.
@rg_jobs_active = internal global i64 0
@rg_settle_seq = internal global i32 0

; The workers parked, the last to come the first to be taken, as its memory is the one still near a processor; and the threads with ranges (threads.ll,
; "Lists of threads"; ranges.ll).
@rg_parked = internal global [4 x i64] zeroinitializer
@rg_offering = external global [4 x i64]

; How many threads run work at once: one for each processor the process may use (design 16 R15),
; read from the system once, when the runtime starts (`rg_work_init`).
@rg_processors = internal global i64 1

declare i64 @__rg_pal_processors()

define void @rg_work_init() {
  %n = call i64 @__rg_pal_processors()
  store atomic i64 %n, ptr @rg_processors release, align 8
  %f = sub i64 %n, 1
  %one = call i64 @rg_pool_free_one()
  %w = mul i64 %f, %one
  store atomic i64 %w, ptr @rg_pool release, align 8
  ret void
}

define internal i64 @rg_runs_at_once() alwaysinline {
  %n = load atomic i64, ptr @rg_processors acquire, align 8
  ret i64 %n
}

; ── The word ──
@rg_pool = internal global i64 0

; What one more processor free, and one more thread that looks at the end of its range, are in the word; one more worker that looks is 1 less.
define internal i64 @rg_pool_free_one() alwaysinline { ret i64 1099511627776 }
define internal i64 @rg_pool_end_one() alwaysinline { ret i64 -1048576 }

; One step of the calling thread: d more in the word.
define internal void @rg_pool_moved(i64 %d) alwaysinline {
  %o = atomicrmw add ptr @rg_pool, i64 %d seq_cst
  ret void
}

; Whether the word was w, and has d more now.
define internal i1 @rg_pool_moved_from(i64 %w, i64 %d) alwaysinline {
  %n = add i64 %w, %d
  %x = cmpxchg ptr @rg_pool, i64 %w, i64 %n seq_cst seq_cst
  %ok = extractvalue { i64, i1 } %x, 1
  ret i1 %ok
}

define internal i64 @rg_pool_now() alwaysinline {
  %w = load atomic i64, ptr @rg_pool seq_cst, align 8
  ret i64 %w
}

; The workers that look, in a word w of the pool.
define internal i64 @rg_pool_looks(i64 %w) alwaysinline {
  %m = sub i64 0, %w
  %l = and i64 %m, 1048575
  ret i64 %l
}

; The processors left in a word w: those free, less one for each thread that looks, a worker or a thread at the end of its range.
define internal i64 @rg_pool_left(i64 %w) alwaysinline {
  %m = sub i64 0, %w
  %l = and i64 %m, 1048575
  %e0 = lshr i64 %m, 20
  %e = and i64 %e0, 1048575
  %over = ashr i64 %m, 40
  %n0 = add i64 %over, %e
  %n1 = add i64 %n0, %l
  %n = sub i64 0, %n1
  ret i64 %n
}

; The step of a worker that looks to work: one less that looks and a processor less that is free.
define internal i64 @rg_pool_look_to_work() alwaysinline {
  %f = call i64 @rg_pool_free_one()
  %d = sub i64 1, %f
  ret i64 %d
}

; Whether the calling worker, which looks and has set places apart for itself (`rg_places_taken`), is at work with them from now on: when a processor is free. The one rule of who may
; take places. It is asked last: a worker at work before it knows that there are any hides one that looks, and another would be called, or a thread started, in its place.
define i1 @rg_look_takes_places() {
entry:
  br label %try
try:
  %w = call i64 @rg_pool_now()
  %free = icmp sgt i64 %w, 0
  br i1 %free, label %step, label %no
step:
  %d = call i64 @rg_pool_look_to_work()
  %ok = call i1 @rg_pool_moved_from(i64 %w, i64 %d)
  br i1 %ok, label %yes, label %try
yes:
  ret i1 true
no:
  ret i1 false
}

; The calling worker has ended its work: it looks from now on.
define internal void @rg_work_to_look() {
  %d = call i64 @rg_pool_look_to_work()
  %b = sub i64 0, %d
  call void @rg_pool_moved(i64 %b)
  ret void
}

; Whether a thread that looks, and is counted so, goes on: a processor is left for it.
define i1 @rg_look_goes_on() {
  %w = call i64 @rg_pool_now()
  %n = call i64 @rg_pool_left(i64 %w)
  %ok = icmp sge i64 %n, 0
  ret i1 %ok
}

; free word (w): where the word lies that is above zero while somebody could take what a thread holds back during a place, as an Int (`told` reads it): the
; pool; or, for places that may wait (w), a word that always is, since a thread that waits frees its processor (16 R15).
@rg_always = internal constant i64 1
define i64 @rg_free_word(i64 %wv) {
  %yes = call i64 @rg_repr_true()
  %w = icmp eq i64 %wv, %yes
  %p = select i1 %w, ptr @rg_always, ptr @rg_pool
  %v = call i64 @rg_word_place(ptr %p)
  ret i64 %v
}

; The place of a word of the runtime, as an Int: its address, which is even, in the bits of a number.
define i64 @rg_word_place(ptr %p) alwaysinline {
  %a = ptrtoint ptr %p to i64
  %w = or i64 %a, 1
  ret i64 %w
}

; The thread that runs this is about to wait, for another thread or in the system. It lets its processor go, and a worker is
; called for the work on offer. On one processor that is what lets an agent run while the first thread sleeps or reads.
define void @rg_wait_begin() {
  %f = call i64 @rg_pool_free_one()
  call void @rg_pool_moved(i64 %f)
  call void @rg_worker_called()
  ret void
}

; The thread came back from its wait: it is at work again, at once, also when as many are as the processors.
define void @rg_wait_end() {
  %f = call i64 @rg_pool_free_one()
  %d = sub i64 0, %f
  call void @rg_pool_moved(i64 %d)
  ret void
}

; A thread at the end of its range has nothing to do and looks for what the threads it waits for offer: it is at work no more, and holds its
; processor. The three ways on: it has places or waits for nobody, and is at work; or it has looked long enough, and sleeps, so that its processor is there for a
; worker. Each is one step, so nobody reads a processor less than there is, and calls no one, while a thread goes from one to the other.
define internal i64 @rg_pool_work_to_end() alwaysinline {
  %f = call i64 @rg_pool_free_one()
  %e = call i64 @rg_pool_end_one()
  %d = add i64 %f, %e
  ret i64 %d
}

define void @rg_end_looks() {
  %d = call i64 @rg_pool_work_to_end()
  call void @rg_pool_moved(i64 %d)
  ret void
}

define void @rg_end_runs() {
  %d = call i64 @rg_pool_work_to_end()
  %b = sub i64 0, %d
  call void @rg_pool_moved(i64 %b)
  ret void
}

; It reads its takes once more after this, and then calls (`rg_worker_called`).
define void @rg_end_sleeps() {
  %e = call i64 @rg_pool_end_one()
  %d = sub i64 0, %e
  call void @rg_pool_moved(i64 %d)
  ret void
}

; ── Who is awake ──
; The threads that hold work of the program and are not in a wait with no limit (threads.ll).
@rg_live = external global i64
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

; The calling thread starts a wait with no limit: it lets its processor go, a worker is called for the
; work offered, and the thread is awake no more. The word of `rg_live` this left.
define i64 @rg_sleep_start() {
  call void @rg_wait_begin()
  %live = call i64 @rg_awake_less()
  ret i64 %live
}

; No thread was awake when the caller counted itself out, and its wait has not ended; `live` is the
; word of `rg_live` its own step left. With places on offer a worker is called for them. With none, and nobody awake since, nothing can ever send
; or end, and the program stops: only a thread awake offers places, and one that takes some is counted awake before they are gone. A turn is counted awake
; from its start.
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
  call void @rg_places_called()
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

; The system gives no more threads: the program stops and says how many wait: those there are, less those at work, those that look and those parked. The
; caller had counted the one that does not come among those that look, and takes it back.
@rg_msg_refused = private constant [34 x i8] c"the system gives no more threads: "
@rg_msg_refused_wait = private constant [13 x i8] c" threads wait"

define void @rg_threads_refused() noreturn {
  call void @rg_pool_moved(i64 1)
  %t = load atomic i64, ptr @rg_threads acquire, align 8
  %all = add i64 %t, 1
  %w = call i64 @rg_pool_now()
  %left = call i64 @rg_pool_left(i64 %w)
  %most = call i64 @rg_runs_at_once()
  %held = sub i64 %most, %left
  %parked = call i64 @rg_records_count(ptr @rg_parked)
  %a = sub i64 %all, %held
  %n = sub i64 %a, %parked
  call void @rg_fatal_count(ptr @rg_msg_refused, i64 34, i64 %n, ptr @rg_msg_refused_wait, i64 13)
  unreachable
}

; One worker is called for the places on offer, when none looks, a processor is left for it, and places lie there still: the one rule of who is called for places.
; While one looks, or is on its way, that is one load. The offers are read after the word: who takes places has set them apart before its step on the word, so a word
; in which nobody looks any more and places that still lie there are places nobody comes for. A call for a range just taken would wake a worker, or make a thread, for
; nothing. When another thread has moved between the reading of the word and the step on it, all is read again. On a target of one thread nobody is called: `part taken`
; gives them all to the thread that offered them.
define void @rg_places_called() {
entry:
  %others = call i1 @__rg_pal_has_threads()
  br i1 %others, label %read, label %done
read:
  %w = call i64 @rg_pool_now()
  %may = call i1 @rg_none_looks(i64 %w)
  br i1 %may, label %ask, label %done
ask:
  %any = call i1 @rg_places_on_offer()
  br i1 %any, label %step, label %done
step:
  %ok = call i1 @rg_pool_moved_from(i64 %w, i64 -1)
  br i1 %ok, label %comes, label %read
comes:
  call void @rg_worker_comes()
  br label %done
done:
  ret void
}

; Whether a word of the pool allows a call for places.
define internal i1 @rg_none_looks(i64 %w) alwaysinline {
  %l = call i64 @rg_pool_looks(i64 %w)
  %none = icmp eq i64 %l, 0
  %left = call i64 @rg_pool_left(i64 %w)
  %room = icmp sgt i64 %left, 0
  %ok = and i1 %none, %room
  ret i1 %ok
}

; Whether a word of the pool allows one more call for a turn, asked after the word was read: fewer look than turns lie in the queue. A turn has a thread from its start,
; whatever else runs, so it does not ask whether a processor is left. The one rule of how many threads turns make.
define internal i1 @rg_turn_calls(i64 %w) alwaysinline {
  %l = call i64 @rg_pool_looks(i64 %w)
  %t = call i64 @rg_turns_waiting()
  %fewer = icmp slt i64 %l, %t
  ret i1 %fewer
}

; The caller has put a turn in the queue, let a processor go, or stopped looking, in a step before this. Workers are called while fewer look than turns lie
; in the queue, each counted by a step from the word that was read before the queue, so when another thread has moved meanwhile both are read again; and then one
; for the places on offer (`rg_places_called`).
define void @rg_worker_called() {
entry:
  %others = call i1 @__rg_pal_has_threads()
  br i1 %others, label %read, label %done
read:
  %w = call i64 @rg_pool_now()
  %more = call i1 @rg_turn_calls(i64 %w)
  br i1 %more, label %step, label %places
step:
  %ok = call i1 @rg_pool_moved_from(i64 %w, i64 -1)
  br i1 %ok, label %comes, label %read
comes:
  call void @rg_worker_comes()
  br label %read
places:
  call void @rg_places_called()
  br label %done
done:
  ret void
}

; A worker, counted already among those that look, comes to look: the one parked last, or a new thread when none is parked.
define internal void @rg_worker_comes() {
entry:
  %r = call i64 @rg_records_take(ptr @rg_parked, i64 168)
  %none = icmp eq i64 %r, 0
  br i1 %none, label %start, label %wake
wake:
  %a = add i64 %r, 128
  %p = inttoptr i64 %a to ptr
  store atomic i32 1, ptr %p seq_cst, align 4
  %k = call i64 @__rg_pal_futex_wake(i64 %a, i64 1)
  br label %done
start:
  %t = call i64 @rg_thread_start(i64 ptrtoint (ptr @rg_worker_main to i64), i64 0)
  br label %done
done:
  ret void
}

; ── The turns ──
; The queue of the turns started and not yet taken, made when the first is started and never let go, its lock, and how many lie in it, written under the lock in the one
; order all threads see.
@rg_turns = internal global i64 0
@rg_turns_lock = internal global i32 0
@rg_turns_count = internal global i64 0

define internal i64 @rg_turns_waiting() alwaysinline {
  %n = load atomic i64, ptr @rg_turns_count seq_cst, align 8
  ret i64 %n
}

; The turn f, whose holder goes with it, at the end of the queue.
define internal void @rg_turn_put(i64 %f) {
entry:
  call void @rg_lock(i64 ptrtoint (ptr @rg_turns_lock to i64))
  %q0 = load i64, ptr @rg_turns, align 8
  %none = icmp eq i64 %q0, 0
  br i1 %none, label %make, label %put
make:
  %m = call i64 @rg_queue_made()
  store i64 %m, ptr @rg_turns, align 8
  br label %put
put:
  %q = phi i64 [ %q0, %entry ], [ %m, %make ]
  call void @rg_queue_put(i64 %q, i64 %f)
  %n = call i64 @rg_queue_count(i64 %q)
  store atomic i64 %n, ptr @rg_turns_count seq_cst, align 8
  call void @rg_unlock(i64 ptrtoint (ptr @rg_turns_lock to i64))
  ret void
}

; Whether a turn was in the queue: the first of it is the caller's from now on, at %fp.
define internal i1 @rg_turn_taken(ptr %fp) {
entry:
  %n0 = call i64 @rg_turns_waiting()
  %some = icmp ne i64 %n0, 0
  br i1 %some, label %locked, label %no
locked:
  call void @rg_lock(i64 ptrtoint (ptr @rg_turns_lock to i64))
  %q = load i64, ptr @rg_turns, align 8
  %n1 = call i64 @rg_queue_count(i64 %q)
  %still = icmp ne i64 %n1, 0
  br i1 %still, label %take, label %none
take:
  %f = call i64 @rg_queue_take(i64 %q)
  store i64 %f, ptr %fp, align 8
  %n = sub i64 %n1, 1
  store atomic i64 %n, ptr @rg_turns_count seq_cst, align 8
  call void @rg_unlock(i64 ptrtoint (ptr @rg_turns_lock to i64))
  ret i1 true
none:
  call void @rg_unlock(i64 ptrtoint (ptr @rg_turns_lock to i64))
  br label %no
no:
  ret i1 false
}

; A turn runs, and its holder goes.
define internal void @rg_turn_run(i64 %f) {
  %r = call i64 @rg_apply0(i64 %f)
  %df = call i64 @rg_drop(i64 %f)
  %dr = call i64 @rg_drop(i64 %r)
  ret void
}

; start (f): a thread runs the function f (borrowed) of no parameter from now on, whatever else runs: one that looks, else a worker
; parked, else a new one. It gives nothing: nobody waits for it, and the caller never runs it, so it takes no
; processor's leave as places on offer do. It is counted awake before it lies in the queue. On a target of one thread it runs here and now: so the step of an
; agent runs when its message arrives (FR-COMP-026 point 6).
define i64 @rg_start(i64 %f) {
entry:
  %fc = call i64 @rg_clone(i64 %f)
  %others = call i1 @__rg_pal_has_threads()
  br i1 %others, label %offer, label %alone
alone:
  call void @rg_turn_run(i64 %fc)
  ret i64 0
offer:
  %a0 = atomicrmw add ptr @rg_jobs_active, i64 1 acquire
  call void @rg_awake_add(i64 1)
  call void @rg_turn_put(i64 %fc)
  call void @rg_worker_called()
  ret i64 0
}

; ── The look ──
; The nanoseconds a thread looks for work before it sleeps: what the system takes, about, to put a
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
  %turned = call i1 @rg_records_turned(ptr @rg_offering, i64 136, i64 %h, ptr @rg_has_ranges)
  ret i1 %turned
}

; What a look found: nothing, a turn, or places. The worker is at work, counted so, when it found either.
define internal i32 @rg_found_nothing() alwaysinline { ret i32 0 }
define internal i32 @rg_found_turn() alwaysinline { ret i32 1 }
define internal i32 @rg_found_places() alwaysinline { ret i32 2 }

; One watch of the look: whether places of the first thread with a range on offer are the take t from now on. A thread found with none is passed over at once. Once the oldest
; range there has been the same for `rg_worth_ns`, the watcher takes of it (`rg_places_taken`), if a processor is free; when that range has gone before, or nothing of it
; was left, the next thread comes to the front, so the light ranges of one never hide those of another. What tells that the range is the same, and that there is one, is
; one word of that thread's record, read with no lock (`rg_oldest_changed`). It is read when the watch begins and once `rg_worth_ns` later, and not between: each read takes the
; line from the thread that writes it with every range, which then waits for it, and what lay between the two asks for no more than the two.
; The watcher holds its processor from the first reading to the second. Given up between the two, the processor is another thread's for a thousand times the watch, and the range
; has gone when the watcher is back, each time. Held, a word that stands has one of two meanings: its thread worked all the while on a range still open, or the watcher stands on the processor
; of that very thread, which does not run. In both the places go to a thread that has a processor.
define internal i1 @rg_places_watched(i64 %tk) {
entry:
  br label %front
front:
  %h = call i64 @rg_records_first(ptr @rg_offering)
  %no = icmp eq i64 %h, 0
  br i1 %no, label %none, label %see
see:
  %wa = add i64 %h, 496
  %wp = inttoptr i64 %wa to ptr
  %w = load atomic i64, ptr %wp acquire, align 8
  %bit = and i64 %w, 1
  %some = icmp ne i64 %bit, 0
  br i1 %some, label %watch, label %past
past:
  %next = call i1 @rg_offering_turned(i64 %h)
  br i1 %next, label %front, label %none
watch:
  %s = call i64 @__rg_pal_clock_ns(i64 0)
  br label %held
held:
  call void @__rg_pal_spin()
  %t = call i64 @__rg_pal_clock_ns(i64 0)
  %for = sub i64 %t, %s
  %worth = call i64 @rg_worth_ns()
  %short = icmp slt i64 %for, %worth
  br i1 %short, label %held, label %watched
watched:
  %w1 = load atomic i64, ptr %wp acquire, align 8
  %same = icmp eq i64 %w, %w1
  br i1 %same, label %own, label %turned
own:
  %has = call i1 @rg_places_taken(i64 %h, i64 0, i64 1, i64 %tk)
  br i1 %has, label %found, label %turned
turned:
  %left = call i1 @rg_offering_turned(i64 %h)
  br label %none
found:
  ret i1 true
none:
  ret i1 false
}

; The look of the calling worker, counted among those that look: what it found, a turn at %fp or the take t. At each turn of the look it takes the first of the turns, whatever the
; word says, or else watches one thread with ranges (`rg_places_watched`), and then gives its processor to any thread that waits for one. It is counted as one that looks while it
; is away: a call for places is held back until it is there again, and until then a parallel form is its sequential form.
; It ends with nothing after `rg_look_ns`, or when no processor is left with itself counted. Why a clock and not a count of looks: both bounds are times, and what a
; look costs differs with the machine and with who else waits for the processor.
define internal i32 @rg_work_awaited(ptr %fp, i64 %tk) {
entry:
  %t0 = call i64 @__rg_pal_clock_ns(i64 0)
  br label %again
again:
  %turn = call i1 @rg_turn_taken(ptr %fp)
  br i1 %turn, label %works, label %ranges
works:
  %d1 = call i64 @rg_pool_look_to_work()
  call void @rg_pool_moved(i64 %d1)
  %ft = call i32 @rg_found_turn()
  ret i32 %ft
ranges:
  %places = call i1 @rg_places_watched(i64 %tk)
  br i1 %places, label %found, label %time
time:
  %t = call i64 @__rg_pal_clock_ns(i64 0)
  %d = sub i64 %t, %t0
  %most = call i64 @rg_look_ns()
  %over = icmp sge i64 %d, %most
  br i1 %over, label %ended, label %room
room:
  %on = call i1 @rg_look_goes_on()
  br i1 %on, label %rest, label %ended
rest:
  call void @__rg_pal_yield()
  br label %again
found:
  %fp2 = call i32 @rg_found_places()
  ret i32 %fp2
ended:
  %fn = call i32 @rg_found_nothing()
  ret i32 %fn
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

; ── The life of a worker ──
; It is started to look, and counted so before it starts. It runs what the look finds, looks again, and is parked when the look finds nothing; and ends when nobody has called it for the
; grace and more are parked than can run at once. What it takes of a range lies in a record of its own call (ranges.ll). When its work has ended it looks from before it tells so: a caller
; that offers or starts again at once finds a worker that looks, and starts no other thread.
define void @rg_worker_main(i64 %none) {
entry:
  %words = call i64 @rg_take_words()
  %tp = alloca i64, i64 %words, align 8
  %q = ptrtoint ptr %tp to i64
  %fp = alloca i64, align 8
  call void @rg_heap_enter()
  %slot = call i64 @rg_slot()
  %wp = call ptr @rg_rec_called(i64 %slot)
  %wa = ptrtoint ptr %wp to i64
  %me = sub i64 %wa, 128
  br label %look
look:
  %what = call i32 @rg_work_awaited(ptr %fp, i64 %q)
  %turned = call i32 @rg_found_turn()
  %isturn = icmp eq i32 %what, %turned
  br i1 %isturn, label %turn, label %other
other:
  %placed = call i32 @rg_found_places()
  %isplaces = icmp eq i32 %what, %placed
  br i1 %isplaces, label %piece, label %rest
turn:
  ; it stopped looking, so another is called when more lies on offer
  call void @rg_worker_called()
  %f = load i64, ptr %fp, align 8
  call void @rg_turn_run(i64 %f)
  call void @rg_work_to_look()
  call void @rg_work_ended()
  br label %over
piece:
  call void @rg_worker_called()
  call void @rg_take_run(i64 %q)
  call void @rg_work_to_look()
  call void @rg_take_ended(i64 %q)
  br label %over
over:
  ; awake no more once its work is told ended
  %al = call i64 @rg_awake_less()
  br label %look
rest:
  store atomic i32 0, ptr %wp seq_cst, align 4
  call void @rg_records_put(ptr @rg_parked, i64 168, i64 %me, i1 true)
  call void @rg_pool_moved(i64 1)
  call void @rg_worker_called()
  br label %wait
wait:
  %c = load atomic i32, ptr %wp acquire, align 4
  %called = icmp ne i32 %c, 0
  br i1 %called, label %look, label %sleep
sleep:
  %grace = call i64 @rg_heap_grace_ns()
  %z = call i64 @rg_idle_first(i64 0, i64 %wa, i64 0, i64 %grace, i1 true)
  %uncalled = call i1 @rg_idle_nothing(i64 0, i64 %z)
  br i1 %uncalled, label %past, label %wait
past:
  %most = call i64 @rg_runs_at_once()
  %leaves = call i1 @rg_records_leave(ptr @rg_parked, i64 168, i64 %me, i64 %most)
  br i1 %leaves, label %gone, label %stays
stays:
  %y = call i64 @rg_idle_past(i64 0, i64 %wa, i64 0, i64 -1)
  br label %wait
gone:
  call void @rg_heap_leave()
  call void @rg_region_left(i64 %me)
  %t = atomicrmw sub ptr @rg_threads, i64 1 acq_rel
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
