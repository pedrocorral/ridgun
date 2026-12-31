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
; - The threads of one kind something looks for lie on a list of that kind (`rg_records_put`), so finding one costs the same
;   whatever threads the program has or had.
; - A mutex on a futex word (spin, then sleep), for queues and the list of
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
; only by other threads (the remote list of its shard, heap.ll); the third by the threads that call a
; worker (agents.ll); 488 by who rings (ranges.ll); the rest only by the thread itself. The free lists of its shard,
; one word for each class of small block (1 to 17), start at byte 512.
;   0 next record     8 alive (i32; the system clears it when the thread has ended)
;  12 worker (i32: 1 a thread `rg_thread_start` started, 0 the first thread)
;  16 and 24 its place on the list of the ended (`@rg_ended`)
; the words of its heap others share (heap.ll): 64 the large blocks they freed, and in its
;     lowest bit whether the thread has waited past its grace, 72 the runs they freed small ones of
; 128 the word a worker with nothing to do sleeps on (i32): 1 once it was called, 0 from before it is parked (agents.ll)
; 136 and 144 its place on the list of the threads with ranges (ranges.ll), 168 and 176 on that of the workers parked (agents.ll)
; 152 the oldest of its ranges on offer, 160 the newest, 184 the lock of its ranges (ranges.ll)
; 192 which of its lists of free regions hold something, a bit for each class; 208 what is left of its period, live blocks, small bump, small bump end, current run, runs
;     with marked blocks, bytes held (8 bytes each, in this order, to 264); 264 the oldest of its groups on offer, 272 the newest (ranges.ll); 296 the bytes of its runs in use, hot rings,
;     region depth, idem pending, idem hit (the same, to 336)
; 336 the address of the record itself, read through the thread pointer (the PAL's `__rg_pal_slot`)
; 344 the lowest byte of its stack mapped (the PAL's fault handler)
; 352 the three words of the features of the processor, kept by the PAL before the thread runs any
;     code of the program, read by the choice of a version (common/repr `record features offset`)
; 376 the values let go at their last holder, 384 those with a holder left (entries.ll)
; 392 which units have free memory, or had some in its two periods; 400 the oldest and 408 the newest free region; 416 the limit in force of its `with timeout`s, 0 for none (system.ll); 424 the bytes it will have asked when the
;     older of its two periods ends; 432 what a quota of it counts besides the bytes it asked: those of the places others did for it, less those it asked for places of others (ranges.ll); 440 the nanoseconds the thread has waited since the
;     younger began; 448 the bytes cut of its closed runs that no list gives, 456 those of them that are free (heap.ll)
; 464 how many ranges it has offered, 472 the last take it began and has not ended, 480 the range it waits for at its end, 2 more where it waits for a line of a group, 1 more while it sleeps, 488 the bell
;     it sleeps on at the end of a range (i32); 496 a word another each time its
;     oldest range or group is, odd while it has one (ranges.ll, `rg_offer_changed`); 504 its look at the groups of others: 0 none, 1 it looks, 2 it does
;     what it took, and the look is lent on (`rg_looks_begun`; another takes a 2 back)
; 512 the free lists of the small blocks (to 656); 656 the count at 464 when somebody last found that nothing of its groups could begin, and 0 once a line has ended since (ranges.ll, `rg_lines_there`); 664 how many groups it has closed one after another while somebody looked and nobody took of them (`rg_looks_paid`); 1024 the counts kept by the regions open (tensor.ll), to the end of
;     the page
@rg_records = global i64 0

; The words of a record that another file asks for by their place in it.
; the word a worker with nothing to do sleeps on
define i64 @rg_at_called() alwaysinline { ret i64 128 }
; its place on the list of the threads with ranges
define i64 @rg_at_ranges() alwaysinline { ret i64 136 }
; its place on that of the workers parked
define i64 @rg_at_parked() alwaysinline { ret i64 168 }
; the values let go at their last holder
define i64 @rg_at_let_go() alwaysinline { ret i64 376 }
; those with a holder left
define i64 @rg_at_kept() alwaysinline { ret i64 384 }
; the word another each time its oldest range is
define i64 @rg_at_oldest_turns() alwaysinline { ret i64 496 }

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
define ptr @rg_rec_told(i64 %s) alwaysinline {
  %r = call ptr @rg_record_of(i64 %s)
  %p = getelementptr inbounds i8, ptr %r, i64 72
  ret ptr %p
}
define ptr @rg_rec_units(i64 %s) alwaysinline {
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
define ptr @rg_rec_period_ends(i64 %s) alwaysinline {
  %r = call ptr @rg_record_of(i64 %s)
  %p = getelementptr inbounds i8, ptr %r, i64 424
  ret ptr %p
}
define ptr @rg_rec_for_others(i64 %s) alwaysinline {
  %r = call ptr @rg_record_of(i64 %s)
  %p = getelementptr inbounds i8, ptr %r, i64 432
  ret ptr %p
}
define ptr @rg_rec_waited(i64 %s) alwaysinline {
  %r = call ptr @rg_record_of(i64 %s)
  %p = getelementptr inbounds i8, ptr %r, i64 440
  ret ptr %p
}
define ptr @rg_rec_called(i64 %s) alwaysinline {
  %r = call ptr @rg_record_of(i64 %s)
  %p = getelementptr inbounds i8, ptr %r, i64 128
  ret ptr %p
}
define ptr @rg_rec_sizes(i64 %s) alwaysinline {
  %r = call ptr @rg_record_of(i64 %s)
  %p = getelementptr inbounds i8, ptr %r, i64 192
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
define ptr @rg_rec_runs_marked(i64 %s) alwaysinline {
  %r = call ptr @rg_record_of(i64 %s)
  %p = getelementptr inbounds i8, ptr %r, i64 248
  ret ptr %p
}
define ptr @rg_rec_bytes_cut(i64 %s) alwaysinline {
  %r = call ptr @rg_record_of(i64 %s)
  %p = getelementptr inbounds i8, ptr %r, i64 448
  ret ptr %p
}
define ptr @rg_rec_bytes_marked(i64 %s) alwaysinline {
  %r = call ptr @rg_record_of(i64 %s)
  %p = getelementptr inbounds i8, ptr %r, i64 456
  ret ptr %p
}
define ptr @rg_rec_held(i64 %s) alwaysinline {
  %r = call ptr @rg_record_of(i64 %s)
  %p = getelementptr inbounds i8, ptr %r, i64 256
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
define ptr @rg_rec_limit(i64 %s) alwaysinline {
  %r = call ptr @rg_record_of(i64 %s)
  %p = getelementptr inbounds i8, ptr %r, i64 416
  ret ptr %p
}
define ptr @rg_rec_idem_hit(i64 %s) alwaysinline {
  %r = call ptr @rg_record_of(i64 %s)
  %p = getelementptr inbounds i8, ptr %r, i64 328
  ret ptr %p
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
; Several threads take one from a count at once only where each holds one: so whoever reads that the count is one is its only holder, no
; thread can come to hold the block but through it, and it takes that one away as a program of one thread does. The fence sets all that the other
; holders did with the block before, as the subtraction does where there is another.
; This rests on one rule: a value is never taken to hold from a place another thread may let go of at the same moment. A place that threads share
; (a queue, a reply, the table of `idem`) is read and its value taken to hold under the one lock it is emptied under; what a thread was only lent, as the
; function of a range, its lender holds until that thread has ended with it; and no value that can change is reached by two threads (FR-COMP-037).
; For the code of a program the compiler asks it: what a function value holds was given to it, and it to the range, so who offers lets go of neither
; before the range has ended (`owned faults`, middle/opt/counts; test optimiser, `lender judged`).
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
  br i1 %multi, label %shared, label %plain
shared:
  %sole = icmp eq i64 %c, 1
  br i1 %sole, label %last, label %atomic
last:
  fence acquire
  br label %plain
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

; ── What one thread writes and another reads after ───────────
; A thread that writes a word many times, and seldom meets another there, writes it plainly and reads the word of the other after `rg_seen_next`. The other writes its own word, calls
; `rg_seen_by_all`, and then reads. So of the two one at least sees what the other wrote, as when both write in the one order all threads see; and all it costs lies with the one that comes
; seldom: the system makes every thread of the process pass a barrier. Where the system cannot, each side has a fence of its own.
; One that comes often for a while asks once: it says that it looks (`rg_looks_begun`), asks for the barrier, and until it says that it looks no more (`rg_looks_ended`) every thread has a fence of
; its own at `rg_seen_next`, as each reads there whether somebody looks. Whoever asks meanwhile needs no more than its own fence, and one that begins to look then no barrier either: the word has been above
; zero since a barrier every thread passed. The word is alone on its line, as every thread reads it and few write it.
declare i1 @__rg_pal_barrier_ready()
declare void @__rg_pal_barrier()
; who looks: 4294967296 for each whose barrier every thread has passed, and for ever that much where the system has none, written before there is a second thread; 1 for each that has yet to ask
@rg_lookers = global { i64, [15 x i64] } zeroinitializer, align 128

define internal i64 @rg_looker_told() alwaysinline { ret i64 4294967296 }

; Whether somebody looks, so that each thread has fences of its own.
define i1 @rg_is_looked() alwaysinline {
  %w = load atomic i64, ptr @rg_lookers acquire, align 8
  %some = icmp ne i64 %w, 0
  ret i1 %some
}

; Whether every thread has passed a barrier since the word is above zero.
define internal i1 @rg_are_told(i64 %w) alwaysinline {
  %one = call i64 @rg_looker_told()
  %are = icmp uge i64 %w, %one
  ret i1 %are
}

; The look of a thread (504 of its record): 0 it does not look, 1 it looks, 2 it does what it took, and its look is lent on: whoever pays for it, a fence at each `rg_seen_next`, may take it back (`rg_looks_back`), as nobody
; comes on it meanwhile. Only the thread itself writes 1 and 2, and only a 2 is taken back; so a look taken back is begun again with a barrier of its own, and one that was left is gone on with.

; The calling thread, that of the record me, is among those that look from now on, and has asked for the barrier, or needs none.
define void @rg_looks_begun(i64 %me) {
entry:
  %la = add i64 %me, 504
  %lp = inttoptr i64 %la to ptr
  %l = cmpxchg ptr %lp, i64 2, i64 1 seq_cst seq_cst
  %was = extractvalue { i64, i1 } %l, 0
  %looks = icmp ne i64 %was, 0
  br i1 %looks, label %own, label %read
own:
  fence seq_cst
  ret void
read:
  store atomic i64 1, ptr %lp seq_cst, align 8
  %one = call i64 @rg_looker_told()
  br label %again
again:
  %w = load atomic i64, ptr @rg_lookers seq_cst, align 8
  %told = call i1 @rg_are_told(i64 %w)
  br i1 %told, label %beside, label %first
beside:
  %n = add i64 %w, %one
  %x = cmpxchg ptr @rg_lookers, i64 %w, i64 %n seq_cst seq_cst
  %ok = extractvalue { i64, i1 } %x, 1
  br i1 %ok, label %own, label %again
first:
  %o = atomicrmw add ptr @rg_lookers, i64 1 seq_cst
  call void @__rg_pal_barrier()
  %d = sub i64 %one, 1
  %o1 = atomicrmw add ptr @rg_lookers, i64 %d seq_cst
  ret void
}

; How the calling thread, that of the record me, looks now.
define i64 @rg_look_of(i64 %me) alwaysinline {
  %la = add i64 %me, 504
  %lp = inttoptr i64 %la to ptr
  %l = load atomic i64, ptr %lp acquire, align 8
  ret i64 %l
}

; It does what it took from here on: its look, if it has one, is lent on. What it wrote as it took is seen by whoever takes the look back.
define void @rg_looks_lent(i64 %me) {
  %la = add i64 %me, 504
  %lp = inttoptr i64 %la to ptr
  %x = cmpxchg ptr %lp, i64 1, i64 2 seq_cst seq_cst
  ret void
}

; It is not among those that look any more, if it was.
define void @rg_looks_ended(i64 %me) {
entry:
  %la = add i64 %me, 504
  %lp = inttoptr i64 %la to ptr
  %l = atomicrmw xchg ptr %lp, i64 0 seq_cst
  %none = icmp eq i64 %l, 0
  br i1 %none, label %done, label %less
less:
  %one = call i64 @rg_looker_told()
  %o = atomicrmw sub ptr @rg_lookers, i64 %one seq_cst
  br label %done
done:
  ret void
}

; It looks again as it did (`was`, from `rg_look_of`), after a look in the middle of something else.
define void @rg_looks_as(i64 %me, i64 %was) {
entry:
  switch i64 %was, label %done [ i64 0, label %ends i64 2, label %lends ]
ends:
  call void @rg_looks_ended(i64 %me)
  br label %done
lends:
  call void @rg_looks_lent(i64 %me)
  br label %done
done:
  ret void
}

; Every look that is lent on is taken back.
define void @rg_looks_back() noinline {
entry:
  %first = load atomic i64, ptr @rg_records acquire, align 8
  br label %one
one:
  %r = phi i64 [ %first, %entry ], [ %next, %after ]
  %end = icmp eq i64 %r, 0
  br i1 %end, label %done, label %ask
ask:
  %la = add i64 %r, 504
  %lp = inttoptr i64 %la to ptr
  %l = load atomic i64, ptr %lp monotonic, align 8
  %lent = icmp eq i64 %l, 2
  br i1 %lent, label %take, label %after
take:
  %x = cmpxchg ptr %lp, i64 2, i64 0 seq_cst seq_cst
  %ok = extractvalue { i64, i1 } %x, 1
  br i1 %ok, label %less, label %after
less:
  %one1 = call i64 @rg_looker_told()
  %o = atomicrmw sub ptr @rg_lookers, i64 %one1 seq_cst
  br label %after
after:
  %rp = inttoptr i64 %r to ptr
  %next = load i64, ptr %rp, align 8
  br label %one
done:
  ret void
}

define void @rg_seen_next() alwaysinline {
entry:
  fence syncscope("singlethread") seq_cst
  %own = call i1 @rg_is_looked()
  br i1 %own, label %full, label %done
full:
  fence seq_cst
  br label %done
done:
  ret void
}

define void @rg_seen_by_all() {
entry:
  fence seq_cst
  %w = load atomic i64, ptr @rg_lookers seq_cst, align 8
  %own = call i1 @rg_are_told(i64 %w)
  br i1 %own, label %done, label %ask
ask:
  call void @__rg_pal_barrier()
  br label %done
done:
  ret void
}

; Asked once, by the only thread there is, before it starts another.
define internal void @rg_barrier_asked() {
entry:
  %mt = load atomic i32, ptr @rg_mt monotonic, align 4
  %alone = icmp eq i32 %mt, 0
  br i1 %alone, label %ask, label %done
ask:
  %ok = call i1 @__rg_pal_barrier_ready()
  %no = xor i1 %ok, true
  %one = call i64 @rg_looker_told()
  %own = select i1 %no, i64 %one, i64 0
  store atomic i64 %own, ptr @rg_lookers seq_cst, align 8
  br label %done
done:
  ret void
}

; ── Mutex (a futex word: 0 free, 1 held, 2 held with waiters) ──
; A thread that finds it held looks again for a short time, then sleeps. It looks by reading: to write a word another processor
; holds takes the line from it, so each look by an exchange slowed the thread that held the lock, the more the more waited.
define void @rg_lock(i64 %a) {
entry:
  %p = inttoptr i64 %a to ptr
  %c0 = cmpxchg ptr %p, i32 0, i32 1 acquire monotonic
  %ok0 = extractvalue { i32, i1 } %c0, 1
  br i1 %ok0, label %done, label %spin
spin:
  %i = phi i32 [ 0, %entry ], [ %i1, %spinagain ]
  %now = load atomic i32, ptr %p monotonic, align 4
  %open = icmp eq i32 %now, 0
  br i1 %open, label %try, label %spinagain
try:
  %cs = cmpxchg ptr %p, i32 0, i32 1 acquire monotonic
  %oks = extractvalue { i32, i1 } %cs, 1
  br i1 %oks, label %done, label %spinagain
spinagain:
  call void @__rg_pal_spin()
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
declare void @__rg_pal_spin()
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

; Whether a wait of a kind ended with nothing come.
define i1 @rg_idle_nothing(i64 %kind, i64 %r) alwaysinline {
  %word = icmp eq i64 %kind, 0
  %none = select i1 %word, i64 -110, i64 0
  %nothing = icmp eq i64 %r, %none
  ret i1 %nothing
}

; A wait, or the first part of one that goes on when nothing comes. A thread whose heap is large counts it on the clock and adds it to the waits of the period; but for a first part in
; which nothing came, after which the heap is settled (`rg_idle_past`). A thread whose heap is not large reads no clock.
define i64 @rg_idle_first(i64 %kind, i64 %a, i64 %b, i64 %ns, i1 %goes_on) {
entry:
  %large = call i1 @rg_heap_large()
  br i1 %large, label %timed, label %plain
plain:
  %r1 = call i64 @rg_wait_once(i64 %kind, i64 %a, i64 %b, i64 %ns)
  ret i64 %r1
timed:
  %t0 = call i64 @__rg_pal_clock_ns(i64 0)
  %r2 = call i64 @rg_wait_once(i64 %kind, i64 %a, i64 %b, i64 %ns)
  %nothing = call i1 @rg_idle_nothing(i64 %kind, i64 %r2)
  %on = and i1 %nothing, %goes_on
  br i1 %on, label %out, label %count
count:
  %t1 = call i64 @__rg_pal_clock_ns(i64 0)
  %waited = sub i64 %t1, %t0
  call void @rg_heap_waited(i64 %waited)
  br label %out
out:
  ret i64 %r2
}

; The rest of a wait in which nothing came within the grace: a thread whose heap is large gives back what is unused, and waits on.
define i64 @rg_idle_past(i64 %kind, i64 %a, i64 %b, i64 %ns) {
entry:
  %large = call i1 @rg_heap_large()
  br i1 %large, label %rest, label %plain
plain:
  %r1 = call i64 @rg_wait_once(i64 %kind, i64 %a, i64 %b, i64 %ns)
  ret i64 %r1
rest:
  %t0 = call i64 @__rg_pal_clock_ns(i64 0)
  call void @rg_heap_rest()
  %t1 = call i64 @__rg_pal_clock_ns(i64 0)
  %gone = sub i64 %t1, %t0
  %left0 = sub i64 %ns, %gone
  %some = icmp sgt i64 %left0, 0
  %left1 = select i1 %some, i64 %left0, i64 0
  %free = icmp slt i64 %ns, 0
  %left = select i1 %free, i64 -1, i64 %left1
  %r2 = call i64 @rg_wait_once(i64 %kind, i64 %a, i64 %b, i64 %left)
  call void @rg_heap_wake()
  ret i64 %r2
}

; The same wait, in two parts for a thread whose heap is large when it may last longer than the grace.
define internal i64 @rg_idle(i64 %kind, i64 %a, i64 %b, i64 %ns) {
entry:
  %grace = call i64 @rg_heap_grace_ns()
  %free = icmp slt i64 %ns, 0
  %longer = icmp sgt i64 %ns, %grace
  %long = or i1 %free, %longer
  %large = call i1 @rg_heap_large()
  %two = and i1 %long, %large
  br i1 %two, label %first, label %one
one:
  %r1 = call i64 @rg_idle_first(i64 %kind, i64 %a, i64 %b, i64 %ns, i1 false)
  ret i64 %r1
first:
  %r2 = call i64 @rg_idle_first(i64 %kind, i64 %a, i64 %b, i64 %grace, i1 true)
  %nothing = call i1 @rg_idle_nothing(i64 %kind, i64 %r2)
  br i1 %nothing, label %past, label %came
came:
  ret i64 %r2
past:
  %left0 = sub i64 %ns, %grace
  %left = select i1 %free, i64 -1, i64 %left0
  %r3 = call i64 @rg_idle_past(i64 %kind, i64 %a, i64 %b, i64 %left)
  ret i64 %r3
}

; The futex word at address a while it holds v, `ns` at most (below 0: no limit).
define i64 @rg_idle_wait(i64 %a, i64 %v, i64 %ns) {
  %r = call i64 @rg_idle(i64 0, i64 %a, i64 %v, i64 %ns)
  ret i64 %r
}

; A wait in the system gives the run of its thread to another while it lasts (agents.ll).
declare void @rg_wait_begin()
declare void @rg_wait_end()

; The nanoseconds of a time in milliseconds: none for one below 0, and at most what a word holds, 292 years.
define i64 @rg_ms_ns(i64 %ms) {
  %m0 = call i64 @llvm.smax.i64(i64 %ms, i64 0)
  %m = call i64 @llvm.smin.i64(i64 %m0, i64 9223372036854)
  %ns = mul i64 %m, 1000000
  ret i64 %ns
}

declare i64 @llvm.smax.i64(i64, i64)
declare i64 @llvm.smin.i64(i64, i64)

; File fd ready for the events (1 to read, 4 to write), `ms` milliseconds at most (below 0: no limit;
; 0 only asks). A limit is cut to the longest the system takes, 24 days.
define i64 @rg_idle_poll(i64 %fd, i64 %events, i64 %ms) {
entry:
  %over = icmp sgt i64 %ms, 2147483647
  %m = select i1 %over, i64 2147483647, i64 %ms
  %free = icmp slt i64 %ms, 0
  %ns0 = call i64 @rg_ms_ns(i64 %m)
  %ns = select i1 %free, i64 -1, i64 %ns0
  %asks = icmp eq i64 %ns, 0
  br i1 %asks, label %ask, label %wait
ask:
  %r0 = call i64 @rg_idle(i64 1, i64 %fd, i64 %events, i64 0)
  ret i64 %r0
wait:
  call void @rg_wait_begin()
  %r = call i64 @rg_idle(i64 1, i64 %fd, i64 %events, i64 %ns)
  call void @rg_wait_end()
  ret i64 %r
}

; `ns` nanoseconds; none below 1.
define void @rg_idle_sleep(i64 %ns) {
entry:
  %some = icmp sgt i64 %ns, 0
  br i1 %some, label %sleep, label %done
sleep:
  call void @rg_wait_begin()
  %r = call i64 @rg_idle(i64 2, i64 0, i64 0, i64 %ns)
  call void @rg_wait_end()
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
  call void @rg_wait_begin()
  %r = call i64 @__rg_pal_read(i64 %fd, i64 %to, i64 %n)
  call void @rg_wait_end()
  ret i64 %r
}

; ── Starting a thread ────────────────────────────────────────
; The workers there are, whatever they do, for the text of a refusal (agents.ll). What can still
; act, `rg_live`: its low half counts the threads awake, those that hold work of the program and are not asleep in a
; wait with no limit (the first thread at the start, and a worker while it holds places or a turn); its high half is another each time one is awake
; no more, so a thread that reads the word twice alike knows that nothing was between (agents.ll, `rg_none_awake`).
@rg_threads = global i64 0
@rg_live = global i64 1
declare void @rg_threads_refused() noreturn

; ── Lists of threads ─────────────────────────────────────────
; A list is four words: its first record, its last one, its lock, and how many lie on it. A record has two words of its own for each list it may lie
; on. At `off`: 0 while it does not, else the address of the next with bit 0 set (1 alone: it is the last). So it lies on a list once. At `off` + 8: the record before it,
; which is so while it is not the first; what stands there in the first means nothing.
;
; A record on a list may have lost what the list is for (its worker works again, its ranges have ended): nobody takes it out
; then, and who takes it from the list asks. From the list of the threads with ranges none is taken: each leaves it by its own hand (ranges.ll, `rg_offers_left`). It puts itself there when it has it anew. Who has something
; new writes it, then reads the word; who takes a record writes 0 in the word, then reads what it has. So either the first
; finds it is on no list and puts it there, or the second finds what is new. For that each side writes and reads in the one order all threads
; see: what is new is one word so written (the oldest range), or the caller sets it by a fence before it calls (a state, a thread that ends).

; `n` more on a list, whose lock is held.
define internal void @rg_records_more(ptr %list, i64 %n) alwaysinline {
  %cp = getelementptr inbounds i8, ptr %list, i64 24
  %c = load atomic i64, ptr %cp monotonic, align 8
  %c1 = add i64 %c, %n
  store atomic i64 %c1, ptr %cp monotonic, align 8
  ret void
}

; How many records lie on a list.
define i64 @rg_records_count(ptr %list) alwaysinline {
  %cp = getelementptr inbounds i8, ptr %list, i64 24
  %c = load atomic i64, ptr %cp monotonic, align 8
  ret i64 %c
}

; Record r lies on a list: put there, unless it does already, as the first or as the last. One put there is set, by a fence, before what the caller reads after.
define void @rg_records_put(ptr %list, i64 %off, i64 %r, i1 %first) {
entry:
  %ra = add i64 %r, %off
  %rp = inttoptr i64 %ra to ptr
  %w = load atomic i64, ptr %rp seq_cst, align 8
  %out = icmp eq i64 %w, 0
  br i1 %out, label %add, label %done
add:
  %lp = getelementptr inbounds i8, ptr %list, i64 16
  %la = ptrtoint ptr %lp to i64
  call void @rg_lock(i64 %la)
  %w1 = load atomic i64, ptr %rp monotonic, align 8
  %still = icmp eq i64 %w1, 0
  br i1 %still, label %link, label %unlock
link:
  call void @rg_records_more(ptr %list, i64 1)
  %h = load atomic i64, ptr %list monotonic, align 8
  %none = icmp eq i64 %h, 0
  br i1 %none, label %alone, label %some
alone:
  %ep = getelementptr inbounds i8, ptr %list, i64 8
  store atomic i64 1, ptr %rp monotonic, align 8
  store atomic i64 %r, ptr %ep monotonic, align 8
  store atomic i64 %r, ptr %list release, align 8
  br label %unlock
some:
  br i1 %first, label %front, label %back
front:
  call void @rg_records_joined(i64 %off, i64 %r, i64 %h)
  store atomic i64 %r, ptr %list release, align 8
  br label %unlock
back:
  call void @rg_records_last(ptr %list, i64 %off, i64 %r)
  br label %unlock
unlock:
  call void @rg_unlock(i64 %la)
  fence seq_cst
  br label %done
done:
  ret void
}

; Of two records of one list, whose lock is held, `next` comes after r.
define internal void @rg_records_joined(i64 %off, i64 %r, i64 %next) alwaysinline {
  %ra = add i64 %r, %off
  %rp = inttoptr i64 %ra to ptr
  %w = or i64 %next, 1
  store atomic i64 %w, ptr %rp monotonic, align 8
  %na = add i64 %next, %off
  %nb = add i64 %na, 8
  %np = inttoptr i64 %nb to ptr
  store i64 %r, ptr %np, align 8
  ret void
}

; Record r is the last of a list that has others and whose lock is held.
define internal void @rg_records_last(ptr %list, i64 %off, i64 %r) alwaysinline {
  %ra = add i64 %r, %off
  %rp = inttoptr i64 %ra to ptr
  store atomic i64 1, ptr %rp monotonic, align 8
  %ep = getelementptr inbounds i8, ptr %list, i64 8
  %e = load i64, ptr %ep, align 8
  call void @rg_records_joined(i64 %off, i64 %e, i64 %r)
  store atomic i64 %r, ptr %ep monotonic, align 8
  ret void
}

; Whether record r leaves a list, from where it lies: it does when more than `kept` lie there. That is asked and done in one step for whoever has the lock, so of all that ask it
; as many stay as are kept. One that another thread took off before leaves nothing.
define i1 @rg_records_leave(ptr %list, i64 %off, i64 %r, i64 %kept) {
entry:
  %lp = getelementptr inbounds i8, ptr %list, i64 16
  %la = ptrtoint ptr %lp to i64
  call void @rg_lock(i64 %la)
  %ra = add i64 %r, %off
  %rp = inttoptr i64 %ra to ptr
  %w = load atomic i64, ptr %rp monotonic, align 8
  %lies = icmp ne i64 %w, 0
  %there = call i64 @rg_records_count(ptr %list)
  %over = icmp sgt i64 %there, %kept
  %leaves = and i1 %lies, %over
  br i1 %leaves, label %off1, label %unlock
off1:
  call void @rg_records_more(ptr %list, i64 -1)
  store atomic i64 0, ptr %rp monotonic, align 8
  %n = and i64 %w, -2
  %h = load atomic i64, ptr %list monotonic, align 8
  %first = icmp eq i64 %h, %r
  br i1 %first, label %head, label %behind
head:
  store atomic i64 %n, ptr %list release, align 8
  br label %unlock
behind:
  %ba = add i64 %ra, 8
  %bp = inttoptr i64 %ba to ptr
  %b = load i64, ptr %bp, align 8
  %last = icmp eq i64 %n, 0
  br i1 %last, label %tail, label %middle
tail:
  %ta = add i64 %b, %off
  %tp = inttoptr i64 %ta to ptr
  store atomic i64 1, ptr %tp monotonic, align 8
  %ep = getelementptr inbounds i8, ptr %list, i64 8
  store atomic i64 %b, ptr %ep monotonic, align 8
  br label %unlock
middle:
  call void @rg_records_joined(i64 %off, i64 %b, i64 %n)
  br label %unlock
unlock:
  call void @rg_unlock(i64 %la)
  ret i1 %leaves
}

; The first record of a list, which stays there; 0 when it has none.
define i64 @rg_records_first(ptr %list) alwaysinline {
  %h = load atomic i64, ptr %list seq_cst, align 8
  ret i64 %h
}

; The first record of a list, taken off it; 0 when it has none.
define i64 @rg_records_take(ptr %list, i64 %off) {
entry:
  %h0 = call i64 @rg_records_first(ptr %list)
  %none0 = icmp eq i64 %h0, 0
  br i1 %none0, label %none, label %look
look:
  %lp = getelementptr inbounds i8, ptr %list, i64 16
  %la = ptrtoint ptr %lp to i64
  call void @rg_lock(i64 %la)
  %h = load atomic i64, ptr %list monotonic, align 8
  %empty = icmp eq i64 %h, 0
  br i1 %empty, label %unlock, label %take
take:
  %ha = add i64 %h, %off
  %hp = inttoptr i64 %ha to ptr
  %w = load atomic i64, ptr %hp monotonic, align 8
  %n = and i64 %w, -2
  store atomic i64 %n, ptr %list release, align 8
  store atomic i64 0, ptr %hp monotonic, align 8
  call void @rg_records_more(ptr %list, i64 -1)
  br label %unlock
unlock:
  call void @rg_unlock(i64 %la)
  fence seq_cst
  ret i64 %h
none:
  ret i64 0
}

; Another record than r is the first of a list, or may be: r went behind the others, or was not the first any more; false when r is alone on it. It is one step for whoever reads the list under its lock, so none that has
; it is ever missed there.
define i1 @rg_records_turned(ptr %list, i64 %off, i64 %r) {
entry:
  %lp = getelementptr inbounds i8, ptr %list, i64 16
  %la = ptrtoint ptr %lp to i64
  call void @rg_lock(i64 %la)
  %h = load atomic i64, ptr %list monotonic, align 8
  %first = icmp eq i64 %h, %r
  br i1 %first, label %mine, label %unlock
mine:
  %ra = add i64 %r, %off
  %rp = inttoptr i64 %ra to ptr
  %w = load atomic i64, ptr %rp monotonic, align 8
  %n = and i64 %w, -2
  %alone = icmp eq i64 %n, 0
  br i1 %alone, label %unlock, label %back
back:
  store atomic i64 %n, ptr %list release, align 8
  call void @rg_records_last(ptr %list, i64 %off, i64 %r)
  br label %unlock
unlock:
  %turned = phi i1 [ true, %entry ], [ false, %mine ], [ true, %back ]
  call void @rg_unlock(i64 %la)
  ret i1 %turned
}

; The first record of a list of which `has` holds, asked under the lock of the list, of those after the record `from`, or of all when that is 0; 0 when it holds of none, and -1 when `from` lies on the list no more.
define i64 @rg_records_find(ptr %list, i64 %off, i64 %from, ptr %has) {
entry:
  %h0 = call i64 @rg_records_first(ptr %list)
  %none0 = icmp eq i64 %h0, 0
  br i1 %none0, label %none, label %look
look:
  %lp = getelementptr inbounds i8, ptr %list, i64 16
  %la = ptrtoint ptr %lp to i64
  call void @rg_lock(i64 %la)
  %all = icmp eq i64 %from, 0
  br i1 %all, label %start, label %lies
start:
  %h = load atomic i64, ptr %list monotonic, align 8
  br label %one
lies:
  %fa = add i64 %from, %off
  %fp = inttoptr i64 %fa to ptr
  %fw = load atomic i64, ptr %fp monotonic, align 8
  %gone = icmp eq i64 %fw, 0
  %fn = and i64 %fw, -2
  br i1 %gone, label %unlock, label %one
one:
  %r = phi i64 [ %h, %start ], [ %fn, %lies ], [ %n, %next ]
  %end = icmp eq i64 %r, 0
  br i1 %end, label %unlock, label %ask
ask:
  %is = call i1 %has(i64 %r)
  br i1 %is, label %unlock, label %next
next:
  %ra = add i64 %r, %off
  %rp = inttoptr i64 %ra to ptr
  %w = load atomic i64, ptr %rp monotonic, align 8
  %n = and i64 %w, -2
  br label %one
unlock:
  %found = phi i64 [ -1, %lies ], [ %r, %one ], [ %r, %ask ]
  call void @rg_unlock(i64 %la)
  ret i64 %found
none:
  %off0 = icmp ne i64 %from, 0
  %not = sext i1 %off0 to i64
  ret i64 %not
}

; The workers that have ended, the first to end first.
@rg_ended = internal global [4 x i64] zeroinitializer

; The calling worker, whose record is r, ends: its region is for the next thread made, once the system has let it go.
define void @rg_region_left(i64 %r) {
  fence seq_cst
  call void @rg_records_put(ptr @rg_ended, i64 16, i64 %r, i1 false)
  ret void
}

; Whether the system has let go the thread of the record r.
define internal i1 @rg_let_go(i64 %r) alwaysinline {
  %aa = add i64 %r, 8
  %ap = inttoptr i64 %aa to ptr
  %a = load atomic i32, ptr %ap acquire, align 4
  %gone = icmp eq i32 %a, 0
  ret i1 %gone
}

; The region of a worker that has ended and that the system has let go, taken for a new thread;
; 0 when there is none. The one that ended first is asked: when the system still holds it, it holds
; those that ended after it, but for a few steps.
define internal i64 @rg_region_ended() {
entry:
  %h = call i64 @rg_records_first(ptr @rg_ended)
  %has = icmp ne i64 %h, 0
  br i1 %has, label %look, label %none
look:
  %gone = call i1 @rg_let_go(i64 %h)
  br i1 %gone, label %take, label %none
take:
  %r = call i64 @rg_records_take(ptr @rg_ended, i64 16)
  %some = icmp ne i64 %r, 0
  br i1 %some, label %ask, label %none
ask:
  ; another thread may have taken the first meanwhile
  %free = call i1 @rg_let_go(i64 %r)
  br i1 %free, label %got, label %back
got:
  ret i64 %r
back:
  fence seq_cst
  call void @rg_records_put(ptr @rg_ended, i64 16, i64 %r, i1 true)
  ret i64 0
none:
  ret i64 0
}

; rg_thread_start (entry, arg): runs entry(arg) on a new thread, on the region of a
; worker that has ended or on a new one; gives its slot. When the system gives no region or no thread, the program
; stops and says how many threads wait (`rg_threads_refused`); on a target of one thread (the PAL
; says so) nobody is called, so nobody starts one, and it gives -1. What a worker is counted as is said before it is started, by who starts it (agents.ll).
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
  call void @rg_record_join(i64 %m)
  br label %start
start:
  %reg = phi i64 [ %old, %look ], [ %m, %fresh ]
  %rp = inttoptr i64 %reg to ptr
  %ap = getelementptr inbounds i8, ptr %rp, i64 8
  store atomic i32 1, ptr %ap seq_cst, align 4
  call void @rg_barrier_asked()
  store atomic i32 1, ptr @rg_mt seq_cst, align 4
  %selfp = getelementptr inbounds i8, ptr %rp, i64 336
  store i64 %reg, ptr %selfp, align 8
  %rsize = call i64 @__rg_pal_span()
  %top = add i64 %reg, %rsize
  %aa = ptrtoint ptr %ap to i64
  %n = atomicrmw add ptr @rg_threads, i64 1 acq_rel
  %t = call i64 @__rg_pal_thread_spawn(i64 %fnp, i64 %arg, i64 %top, i64 %aa, i64 %reg)
  %bad = icmp slt i64 %t, 0
  br i1 %bad, label %undo, label %ok
undo:
  store atomic i32 0, ptr %ap release, align 4
  %n1 = atomicrmw sub ptr @rg_threads, i64 1 acq_rel
  br label %refused
refused:
  call void @rg_threads_refused()
  unreachable
ok:
  %k = lshr i64 %reg, 12
  ret i64 %k
}
