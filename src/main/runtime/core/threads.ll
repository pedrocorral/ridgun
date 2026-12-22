; ============================================================
; src/main/runtime/core/threads.ll
; What the runtime needs to run on more than one thread (ADR-0014, step b).
;
; - `rg_mt` is 0 until the first worker thread starts. Reference counts and
;   counters use plain updates while it is 0 and atomic ones after, so a
;   program that never starts a thread keeps the plain path.
; - Every thread, the first one too, runs on a region of its own that the PAL
;   makes when the thread is needed (`__rg_pal_region`): a span of addresses
;   the PAL keeps (`__rg_pal_span`, 1 GiB on Linux, so a call runs a million deep
;   on every thread), whose first page is the RECORD of the thread and whose
;   stack is mapped as it is used, so the address space a program takes is what
;   its stacks use (the PAL's handler of faults). The thread pointer of each thread holds
;   the address of its record, which keeps it at byte 336, so a thread finds its
;   record with one load; its number (its slot) is that address in pages. No
;   table is sized in advance and no bound on the threads is written here. The
;   records are joined in one list, the first the record of the first thread; a
;   sum over the threads walks it.
; - A worker that ends gives back the pages of its stack (the PAL's exit of a
;   thread: what is mapped below the page it ends on) and keeps its record: the
;   blocks its shard made may still live, and
;   the next thread made takes the region again (`rg_region_ended`).
; - A mutex on a futex word (spin, then sleep), for channels and the list of
;   work offered.
; ============================================================

declare i64 @__rg_pal_thread_spawn(i64, i64, i64, i64, i64)
declare i64 @__rg_pal_futex_wait(i64, i64, i64)
declare i64 @__rg_pal_futex_wake(i64, i64)
declare i64 @__rg_pal_slot()
declare i64 @__rg_pal_record(i64)
declare i64 @__rg_pal_region()
declare i64 @__rg_pal_span()
declare i1 @__rg_pal_has_threads()

@rg_mt = global i32 0

; The record of a thread, in bytes. The first line is written when the record is made; the second
; only by other threads (the remote list of its shard, heap.ll); the third by the threads that give
; a worker its work (agents.ll); the rest only by the thread itself. The free lists of its shard,
; one word for each class (0 to 47), start at byte 512.
;   0 next record     8 alive (i32; the system clears it when the thread has ended)
;  12 worker (i32: 1 a thread `rg_thread_start` started, 0 the first thread)
; the words of its heap others share (heap.ll): 64 the large blocks they freed, 72 the bytes of the
;     small ones they freed, 80 whether it has waited past its grace (i32: they read it)
; 128 state (i32: 0 ended, 1 idle, 2 busy, 3 being started)
; 132 flag (i32)     136 box (the cell the worker must run)
; 144 the lock of its offers; 152 its oldest offer, 160 its newest, 168 how many (agents.ll)
; 192 bump, bump end, what is left of its period, live blocks, small bump, small bump end, current run, all
;     runs, bytes held, run tail, run tail end, fresh runs, fresh end, small reserved, hot rings,
;     region depth, idem pending, idem hit (8 bytes each, in this order, to 336)
; 336 the address of the record itself, read through the thread pointer (the PAL's `__rg_pal_slot`)
; 344 the lowest byte of its stack mapped (the PAL's fault handler)
; 352 the three words of the features of the processor, kept by the PAL before the thread runs any
;     code of the program, read by the choice of a version (common/repr `record features offset`)
; 376 the values let go at their last holder, 384 those with a holder left (entries.ll)
; 392 bytes unused, the oldest and the newest free region, the newest of those not needed since the
;     older of its two periods began, the bytes it will have asked when that one ends, the newest of
;     those not needed since the younger began; 440 the nanoseconds the thread has waited since the
;     younger began (heap.ll)
; 512 the free lists (to 896); 1024 the counts kept by the regions open (tensor.ll), to the end of
;     the page
@rg_records = global i64 0

; The slot of the calling thread: the address of its record in pages.
define i64 @rg_slot() alwaysinline {
  %s = call i64 @__rg_pal_slot()
  ret i64 %s
}

; The record of slot s.
define ptr @rg_record_of(i64 %s) alwaysinline {
  %a = call i64 @__rg_pal_record(i64 %s)
  %p = inttoptr i64 %a to ptr
  ret ptr %p
}

; The free list of class c of the shard of slot s.
define ptr @rg_rec_free(i64 %s, i64 %c) alwaysinline {
  %r = call ptr @rg_record_of(i64 %s)
  %c8 = shl i64 %c, 3
  %o = add i64 %c8, 512
  %p = getelementptr inbounds i8, ptr %r, i64 %o
  ret ptr %p
}

; The other words of the record of slot s.
define ptr @rg_rec_remote(i64 %s) alwaysinline {
  %r = call ptr @rg_record_of(i64 %s)
  %p = getelementptr inbounds i8, ptr %r, i64 64
  ret ptr %p
}
define ptr @rg_rec_remote_bytes(i64 %s) alwaysinline {
  %r = call ptr @rg_record_of(i64 %s)
  %p = getelementptr inbounds i8, ptr %r, i64 72
  ret ptr %p
}
define ptr @rg_rec_rested(i64 %s) alwaysinline {
  %r = call ptr @rg_record_of(i64 %s)
  %p = getelementptr inbounds i8, ptr %r, i64 80
  ret ptr %p
}
define ptr @rg_rec_unused(i64 %s) alwaysinline {
  %r = call ptr @rg_record_of(i64 %s)
  %p = getelementptr inbounds i8, ptr %r, i64 392
  ret ptr %p
}
define ptr @rg_rec_oldest(i64 %s) alwaysinline {
  %r = call ptr @rg_record_of(i64 %s)
  %p = getelementptr inbounds i8, ptr %r, i64 400
  ret ptr %p
}
define ptr @rg_rec_newest(i64 %s) alwaysinline {
  %r = call ptr @rg_record_of(i64 %s)
  %p = getelementptr inbounds i8, ptr %r, i64 408
  ret ptr %p
}
define ptr @rg_rec_unneeded(i64 %s) alwaysinline {
  %r = call ptr @rg_record_of(i64 %s)
  %p = getelementptr inbounds i8, ptr %r, i64 416
  ret ptr %p
}
define ptr @rg_rec_period_ends(i64 %s) alwaysinline {
  %r = call ptr @rg_record_of(i64 %s)
  %p = getelementptr inbounds i8, ptr %r, i64 424
  ret ptr %p
}
define ptr @rg_rec_unneeded_lately(i64 %s) alwaysinline {
  %r = call ptr @rg_record_of(i64 %s)
  %p = getelementptr inbounds i8, ptr %r, i64 432
  ret ptr %p
}
define ptr @rg_rec_waited(i64 %s) alwaysinline {
  %r = call ptr @rg_record_of(i64 %s)
  %p = getelementptr inbounds i8, ptr %r, i64 440
  ret ptr %p
}
define ptr @rg_rec_state(i64 %s) alwaysinline {
  %r = call ptr @rg_record_of(i64 %s)
  %p = getelementptr inbounds i8, ptr %r, i64 128
  ret ptr %p
}
define ptr @rg_rec_flag(i64 %s) alwaysinline {
  %r = call ptr @rg_record_of(i64 %s)
  %p = getelementptr inbounds i8, ptr %r, i64 132
  ret ptr %p
}
define ptr @rg_rec_box(i64 %s) alwaysinline {
  %r = call ptr @rg_record_of(i64 %s)
  %p = getelementptr inbounds i8, ptr %r, i64 136
  ret ptr %p
}
define ptr @rg_rec_bump(i64 %s) alwaysinline {
  %r = call ptr @rg_record_of(i64 %s)
  %p = getelementptr inbounds i8, ptr %r, i64 192
  ret ptr %p
}
define ptr @rg_rec_bump_end(i64 %s) alwaysinline {
  %r = call ptr @rg_record_of(i64 %s)
  %p = getelementptr inbounds i8, ptr %r, i64 200
  ret ptr %p
}
define ptr @rg_rec_period_left(i64 %s) alwaysinline {
  %r = call ptr @rg_record_of(i64 %s)
  %p = getelementptr inbounds i8, ptr %r, i64 208
  ret ptr %p
}
define ptr @rg_rec_live(i64 %s) alwaysinline {
  %r = call ptr @rg_record_of(i64 %s)
  %p = getelementptr inbounds i8, ptr %r, i64 216
  ret ptr %p
}
define ptr @rg_rec_sbump(i64 %s) alwaysinline {
  %r = call ptr @rg_record_of(i64 %s)
  %p = getelementptr inbounds i8, ptr %r, i64 224
  ret ptr %p
}
define ptr @rg_rec_sbump_end(i64 %s) alwaysinline {
  %r = call ptr @rg_record_of(i64 %s)
  %p = getelementptr inbounds i8, ptr %r, i64 232
  ret ptr %p
}
define ptr @rg_rec_cur_run(i64 %s) alwaysinline {
  %r = call ptr @rg_record_of(i64 %s)
  %p = getelementptr inbounds i8, ptr %r, i64 240
  ret ptr %p
}
define ptr @rg_rec_runs_all(i64 %s) alwaysinline {
  %r = call ptr @rg_record_of(i64 %s)
  %p = getelementptr inbounds i8, ptr %r, i64 248
  ret ptr %p
}
define ptr @rg_rec_held(i64 %s) alwaysinline {
  %r = call ptr @rg_record_of(i64 %s)
  %p = getelementptr inbounds i8, ptr %r, i64 256
  ret ptr %p
}
define ptr @rg_rec_run_tail(i64 %s) alwaysinline {
  %r = call ptr @rg_record_of(i64 %s)
  %p = getelementptr inbounds i8, ptr %r, i64 264
  ret ptr %p
}
define ptr @rg_rec_run_tail_end(i64 %s) alwaysinline {
  %r = call ptr @rg_record_of(i64 %s)
  %p = getelementptr inbounds i8, ptr %r, i64 272
  ret ptr %p
}
define ptr @rg_rec_run_fresh(i64 %s) alwaysinline {
  %r = call ptr @rg_record_of(i64 %s)
  %p = getelementptr inbounds i8, ptr %r, i64 280
  ret ptr %p
}
define ptr @rg_rec_run_fresh_end(i64 %s) alwaysinline {
  %r = call ptr @rg_record_of(i64 %s)
  %p = getelementptr inbounds i8, ptr %r, i64 288
  ret ptr %p
}
define ptr @rg_rec_small_reserved(i64 %s) alwaysinline {
  %r = call ptr @rg_record_of(i64 %s)
  %p = getelementptr inbounds i8, ptr %r, i64 296
  ret ptr %p
}
define ptr @rg_rec_hot(i64 %s) alwaysinline {
  %r = call ptr @rg_record_of(i64 %s)
  %p = getelementptr inbounds i8, ptr %r, i64 304
  ret ptr %p
}
define ptr @rg_rec_region_depth(i64 %s) alwaysinline {
  %r = call ptr @rg_record_of(i64 %s)
  %p = getelementptr inbounds i8, ptr %r, i64 312
  ret ptr %p
}
define ptr @rg_rec_idem_pending(i64 %s) alwaysinline {
  %r = call ptr @rg_record_of(i64 %s)
  %p = getelementptr inbounds i8, ptr %r, i64 320
  ret ptr %p
}
define ptr @rg_rec_idem_hit(i64 %s) alwaysinline {
  %r = call ptr @rg_record_of(i64 %s)
  %p = getelementptr inbounds i8, ptr %r, i64 328
  ret ptr %p
}

; 1 once a worker has started.
define i1 @rg_is_mt() alwaysinline {
  %mt = load i32, ptr @rg_mt, align 4
  %r = icmp ne i32 %mt, 0
  ret i1 %r
}

; The record at address r joins the list of records.
define internal void @rg_record_join(i64 %r) {
entry:
  %rp = inttoptr i64 %r to ptr
  br label %loop
loop:
  %h = load atomic i64, ptr @rg_records acquire, align 8
  store i64 %h, ptr %rp, align 8
  %c = cmpxchg ptr @rg_records, i64 %h, i64 %r acq_rel monotonic
  %ok = extractvalue { i64, i1 } %c, 1
  br i1 %ok, label %done, label %loop
done:
  ret void
}

; threads init (): the record of the first thread joins the list, before anything is allocated.
define void @rg_threads_init() {
  %s = call i64 @rg_slot()
  %a = call i64 @__rg_pal_record(i64 %s)
  %rp = inttoptr i64 %a to ptr
  %alive = getelementptr inbounds i8, ptr %rp, i64 8
  store i32 1, ptr %alive, align 4
  call void @rg_record_join(i64 %a)
  ret void
}

; ── Counts and counters ──────────────────────────────────────

; One reference more at address a: the update is atomic once there are threads.
declare i64 @rg_repr_immortal_bit()

; One reference more at address a; nothing for a block of the pool (its count has the immortal bit).
define void @rg_rc_inc(i64 %a) alwaysinline {
entry:
  %p = inttoptr i64 %a to ptr
  %c = load atomic i64, ptr %p monotonic, align 8
  %imm = call i64 @rg_repr_immortal_bit()
  %ib = and i64 %c, %imm
  %pool = icmp ne i64 %ib, 0
  br i1 %pool, label %done, label %count
count:
  %mt = load i32, ptr @rg_mt, align 4
  %multi = icmp ne i32 %mt, 0
  br i1 %multi, label %atomic, label %plain
atomic:
  %o = atomicrmw add ptr %p, i64 1 monotonic
  ret void
plain:
  %v1 = add i64 %c, 1
  store i64 %v1, ptr %p, align 8
  ret void
done:
  ret void
}

; One reference less at address a: the new count. A count with the immortal bit (a block of the
; pool, in read-only memory) is neither written nor freed: it gives the count as it is, which is
; above 0, so no caller frees the block.
define i64 @rg_rc_dec(i64 %a) alwaysinline {
entry:
  %p = inttoptr i64 %a to ptr
  %c = load atomic i64, ptr %p monotonic, align 8
  %imm = call i64 @rg_repr_immortal_bit()
  %ib = and i64 %c, %imm
  %pool = icmp ne i64 %ib, 0
  br i1 %pool, label %done, label %count
count:
  %mt = load i32, ptr @rg_mt, align 4
  %multi = icmp ne i32 %mt, 0
  br i1 %multi, label %atomic, label %plain
atomic:
  %o = atomicrmw sub ptr %p, i64 1 acq_rel
  %n = sub i64 %o, 1
  ret i64 %n
plain:
  %v1 = sub i64 %c, 1
  store i64 %v1, ptr %p, align 8
  ret i64 %v1
done:
  ret i64 %c
}

; The count of live blocks (the entry `cmm live blocks`, the leak tests): one counter in the record
; of each thread, changed only by that thread, so the counting never makes threads share a cache
; line; a block freed by another thread than the one that made it leaves a negative count there,
; and the total is the sum over the records.
define void @rg_live_add(i64 %d) alwaysinline {
  %s = call i64 @rg_slot()
  %p = call ptr @rg_rec_live(i64 %s)
  %v = load i64, ptr %p, align 8
  %v1 = add i64 %v, %d
  store i64 %v1, ptr %p, align 8
  ret void
}

define i64 @rg_live_total() {
  %t = call i64 @rg_records_total(i64 216)
  ret i64 %t
}

; One more in the word at `off` of the record of the calling thread.
define void @rg_record_count(i64 %off) alwaysinline {
  %s = call i64 @rg_slot()
  %r = call ptr @rg_record_of(i64 %s)
  %p = getelementptr inbounds i8, ptr %r, i64 %off
  %v = load i64, ptr %p, align 8
  %v1 = add i64 %v, 1
  store i64 %v1, ptr %p, align 8
  ret void
}

; The sum over the records of the word at `off` of each.
define i64 @rg_records_total(i64 %off) {
entry:
  %first = load atomic i64, ptr @rg_records acquire, align 8
  br label %loop
loop:
  %r = phi i64 [ %first, %entry ], [ %next, %add ]
  %t = phi i64 [ 0, %entry ], [ %t1, %add ]
  %end = icmp eq i64 %r, 0
  br i1 %end, label %done, label %add
add:
  %rp = inttoptr i64 %r to ptr
  %lp = getelementptr inbounds i8, ptr %rp, i64 %off
  %v = load i64, ptr %lp, align 8
  %t1 = add i64 %t, %v
  %next = load i64, ptr %rp, align 8
  br label %loop
done:
  ret i64 %t
}

; ── Mutex (a futex word: 0 free, 1 held, 2 held with waiters) ──
define void @rg_lock(i64 %a) {
entry:
  %p = inttoptr i64 %a to ptr
  %c0 = cmpxchg ptr %p, i32 0, i32 1 acquire monotonic
  %ok0 = extractvalue { i32, i1 } %c0, 1
  br i1 %ok0, label %done, label %spin
spin:
  %i = phi i32 [ 0, %entry ], [ %i1, %spinagain ]
  %cs = cmpxchg ptr %p, i32 0, i32 1 acquire monotonic
  %oks = extractvalue { i32, i1 } %cs, 1
  br i1 %oks, label %done, label %spinagain
spinagain:
  %i1 = add i32 %i, 1
  %more = icmp ult i32 %i1, 100
  br i1 %more, label %spin, label %slow
slow:
  br label %wait
wait:
  %x = atomicrmw xchg ptr %p, i32 2 acquire
  %free = icmp eq i32 %x, 0
  br i1 %free, label %done, label %sleep
sleep:
  %r = call i64 @__rg_pal_futex_wait(i64 %a, i64 2, i64 -1)
  br label %wait
done:
  ret void
}

define void @rg_unlock(i64 %a) {
entry:
  %p = inttoptr i64 %a to ptr
  %o = atomicrmw xchg ptr %p, i32 0 release
  %waiters = icmp eq i32 %o, 2
  br i1 %waiters, label %wake, label %done
wake:
  %w = call i64 @__rg_pal_futex_wake(i64 %a, i64 1)
  br label %done
done:
  ret void
}

; ── A thread with no work ────────────────────────────────────
; Every wait of a thread that has nothing to do goes through `rg_idle` (FR-VM-005 point 3): for a word
; other threads write, for a file, or for a time. The lock of a mutex waits by the PAL alone: what
; holds it is short.
declare void @rg_heap_rest()
declare void @rg_heap_wake()
declare void @rg_heap_waited(i64)
declare i1 @rg_heap_large()
declare i64 @rg_heap_grace_ns()
declare i64 @__rg_pal_poll(i64, i64, i64)
declare i64 @__rg_pal_read(i64, i64, i64)
declare void @__rg_pal_sleep_ns(i64)
declare i64 @__rg_pal_clock_ns(i64)

; One wait of `ns` at most (below 0: no limit), by its kind: 0 the futex word at address a while it
; holds b; 1 file a ready for events b; 2 the time alone.
define internal i64 @rg_wait_once(i64 %kind, i64 %a, i64 %b, i64 %ns) {
entry:
  switch i64 %kind, label %time [ i64 0, label %word
                                  i64 1, label %file ]
word:
  %rw = call i64 @__rg_pal_futex_wait(i64 %a, i64 %b, i64 %ns)
  ret i64 %rw
file:
  %free = icmp slt i64 %ns, 0
  %up = add i64 %ns, 999999
  %ms0 = sdiv i64 %up, 1000000
  %ms = select i1 %free, i64 -1, i64 %ms0
  %rf = call i64 @__rg_pal_poll(i64 %a, i64 %b, i64 %ms)
  ret i64 %rf
time:
  call void @__rg_pal_sleep_ns(i64 %ns)
  ret i64 0
}

; The same wait, for a thread whose heap is large counted on the clock and, when it may last longer
; than the grace, in two parts. What came within the grace adds the time it took to come to the waits
; of the period. When nothing came, the heap gives back what is unused, and the thread waits for what
; is left. A thread whose heap is not large reads no clock.
define internal i64 @rg_idle(i64 %kind, i64 %a, i64 %b, i64 %ns) {
entry:
  %grace = call i64 @rg_heap_grace_ns()
  %free = icmp slt i64 %ns, 0
  %past = icmp sgt i64 %ns, %grace
  %long = or i1 %free, %past
  %large = call i1 @rg_heap_large()
  br i1 %large, label %first, label %one
one:
  %r1 = call i64 @rg_wait_once(i64 %kind, i64 %a, i64 %b, i64 %ns)
  ret i64 %r1
first:
  %most = select i1 %long, i64 %grace, i64 %ns
  %t0 = call i64 @__rg_pal_clock_ns(i64 0)
  %r2 = call i64 @rg_wait_once(i64 %kind, i64 %a, i64 %b, i64 %most)
  %word = icmp eq i64 %kind, 0
  %none = select i1 %word, i64 -110, i64 0
  %nothing = icmp eq i64 %r2, %none
  %past1 = and i1 %nothing, %long
  br i1 %past1, label %rest, label %came
came:
  %t1 = call i64 @__rg_pal_clock_ns(i64 0)
  %waited = sub i64 %t1, %t0
  call void @rg_heap_waited(i64 %waited)
  ret i64 %r2
rest:
  call void @rg_heap_rest()
  %t2 = call i64 @__rg_pal_clock_ns(i64 0)
  %gone = sub i64 %t2, %t0
  %left0 = sub i64 %ns, %gone
  %some = icmp sgt i64 %left0, 0
  %left1 = select i1 %some, i64 %left0, i64 0
  %left = select i1 %free, i64 -1, i64 %left1
  %r3 = call i64 @rg_wait_once(i64 %kind, i64 %a, i64 %b, i64 %left)
  call void @rg_heap_wake()
  ret i64 %r3
}

; The futex word at address a while it holds v, `ns` at most (below 0: no limit).
define i64 @rg_idle_wait(i64 %a, i64 %v, i64 %ns) {
  %r = call i64 @rg_idle(i64 0, i64 %a, i64 %v, i64 %ns)
  ret i64 %r
}

; File fd ready for the events (1 to read, 4 to write), `ms` milliseconds at most (below 0: no limit;
; 0 only asks). A limit is cut to the longest the system takes, 24 days.
define i64 @rg_idle_poll(i64 %fd, i64 %events, i64 %ms) {
  %over = icmp sgt i64 %ms, 2147483647
  %m = select i1 %over, i64 2147483647, i64 %ms
  %free = icmp slt i64 %ms, 0
  %ns0 = mul i64 %m, 1000000
  %ns = select i1 %free, i64 -1, i64 %ns0
  %r = call i64 @rg_idle(i64 1, i64 %fd, i64 %events, i64 %ns)
  ret i64 %r
}

; `ns` nanoseconds; none below 1.
define void @rg_idle_sleep(i64 %ns) {
entry:
  %some = icmp sgt i64 %ns, 0
  br i1 %some, label %sleep, label %done
sleep:
  %r = call i64 @rg_idle(i64 2, i64 0, i64 0, i64 %ns)
  br label %done
done:
  ret void
}

; A read of a file: a thread whose heap is large waits for the file first, so that it can give back.
define i64 @rg_idle_read(i64 %fd, i64 %to, i64 %n) {
entry:
  %large = call i1 @rg_heap_large()
  br i1 %large, label %wait, label %read
wait:
  %w = call i64 @rg_idle_poll(i64 %fd, i64 1, i64 -1)
  br label %read
read:
  %r = call i64 @__rg_pal_read(i64 %fd, i64 %to, i64 %n)
  ret i64 %r
}

; ── Starting a thread ────────────────────────────────────────
; The threads a program has besides the first, for the text of a refusal (agents.ll). What can still
; act, in one word so the rule of a wait that cannot end (agents.ll) reads both counts at one moment:
; the low half counts the threads awake, those that hold work of the program and are not asleep in a
; wait with no limit (the first thread at the start, and a thread from the moment it is started);
; the high half counts the cells offered that no thread has begun. Neither half comes near 2^32: a
; thread and a cell each hold memory of their own.
@rg_threads = global i64 0
@rg_live = global i64 1
declare void @rg_threads_refused() noreturn

; The region of a worker that has ended and that the system has let go, taken for a new thread
; (its state 0 becomes 3); 0 when there is none.
define internal i64 @rg_region_ended() {
entry:
  %first = load atomic i64, ptr @rg_records acquire, align 8
  br label %loop
loop:
  %r = phi i64 [ %first, %entry ], [ %next, %skip ]
  %end = icmp eq i64 %r, 0
  br i1 %end, label %none, label %look
look:
  %rp = inttoptr i64 %r to ptr
  %wp = getelementptr inbounds i8, ptr %rp, i64 12
  %w = load i32, ptr %wp, align 4
  %ap = getelementptr inbounds i8, ptr %rp, i64 8
  %a = load atomic i32, ptr %ap acquire, align 4
  %isw = icmp ne i32 %w, 0
  %gone = icmp eq i32 %a, 0
  %free = and i1 %isw, %gone
  br i1 %free, label %claim, label %skip
claim:
  %sp = getelementptr inbounds i8, ptr %rp, i64 128
  %c = cmpxchg ptr %sp, i32 0, i32 3 acquire monotonic
  %ok = extractvalue { i32, i1 } %c, 1
  br i1 %ok, label %got, label %skip
got:
  ret i64 %r
skip:
  %next = load i64, ptr %rp, align 8
  br label %loop
none:
  ret i64 0
}

; rg_thread_start (entry, arg): runs entry(arg) on a new thread, counted awake, on the region of a
; worker that has ended or on a new one; gives its slot. When the system gives no region or no thread, the program
; stops and says how many threads wait (`rg_threads_refused`); on a target of one thread (the PAL
; says so) it gives -1 and the caller runs the work itself.
define i64 @rg_thread_start(i64 %fnp, i64 %arg) {
entry:
  %can = call i1 @__rg_pal_has_threads()
  br i1 %can, label %look, label %one
one:
  ret i64 -1
look:
  %old = call i64 @rg_region_ended()
  %has = icmp ne i64 %old, 0
  br i1 %has, label %start, label %make
make:
  %m = call i64 @__rg_pal_region()
  %none = icmp eq i64 %m, 0
  br i1 %none, label %refused, label %fresh
fresh:
  %mp = inttoptr i64 %m to ptr
  %wp = getelementptr inbounds i8, ptr %mp, i64 12
  store i32 1, ptr %wp, align 4
  %sp0 = getelementptr inbounds i8, ptr %mp, i64 128
  store i32 3, ptr %sp0, align 4
  call void @rg_record_join(i64 %m)
  br label %start
start:
  %reg = phi i64 [ %old, %look ], [ %m, %fresh ]
  %rp = inttoptr i64 %reg to ptr
  %ap = getelementptr inbounds i8, ptr %rp, i64 8
  store atomic i32 1, ptr %ap seq_cst, align 4
  store atomic i32 1, ptr @rg_mt seq_cst, align 4
  %aw = atomicrmw add ptr @rg_live, i64 1 acq_rel
  %selfp = getelementptr inbounds i8, ptr %rp, i64 336
  store i64 %reg, ptr %selfp, align 8
  %rsize = call i64 @__rg_pal_span()
  %top = add i64 %reg, %rsize
  %aa = ptrtoint ptr %ap to i64
  %t = call i64 @__rg_pal_thread_spawn(i64 %fnp, i64 %arg, i64 %top, i64 %aa, i64 %reg)
  %bad = icmp slt i64 %t, 0
  br i1 %bad, label %undo, label %ok
undo:
  store atomic i32 0, ptr %ap release, align 4
  %sp1 = getelementptr inbounds i8, ptr %rp, i64 128
  store atomic i32 0, ptr %sp1 release, align 4
  br label %refused
refused:
  call void @rg_threads_refused()
  unreachable
ok:
  %n = atomicrmw add ptr @rg_threads, i64 1 acq_rel
  %k = lshr i64 %reg, 12
  ret i64 %k
}
