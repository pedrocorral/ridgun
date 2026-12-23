; ============================================================
; src/main/runtime/core/heap.ll
; The heap allocator (ADR-0013, ADR-0022). Blocks come in size classes: from
; 16 to 4 096 bytes a size at each power of two and one half way to the next
; (16, 24, 32, 48, 64, 96, ... 3 072, 4 096), above that the powers of two up
; to 2^40; each block starts with one word that holds its class, and the
; caller gets the address after it. A freed block goes to the free list of its
; class and is reused for the next request of that class. Fresh blocks are cut
; from the current chunk; a new chunk comes from the PAL.
; Memory a program has stopped using goes back to the system (FR-VM-005): at the end of a period of
; work of a thread in which it was not used, and when the thread has waited with nothing to do.
;
; The classes (ADR-0022): the number of a class is an index that grows with
; the size, not a logarithm.
;   0          not a block (a header word of 0 ends a run)
;   1 to 17    small: 16 24 32 48 64 96 128 192 256 384 512 768 1024 1536
;              2048 3072 4096. With j = class - 1 the size is
;              (16 + 8 * (j and 1)) << (j >> 1).
;   18 to 45   large: 2^13 to 2^40, the size is 1 << (class - 5).
; A request of n bytes needs n + 8 (the class word) and gets the smallest block
; that holds it. Every size is a multiple of 8: the address a program gets is
; the block plus 8, as it was with the powers of two.
; ============================================================

declare i64 @__rg_pal_alloc_chunk(i64)
declare i64 @__rg_pal_give_back(i64, i64)
declare void @rg_fatal(ptr, i64)
declare i64 @llvm.ctlz.i64(i64, i1)

; One shard per thread, in its record (threads.ll): its own bump region and free lists,
; so the allocator takes no lock. A block goes back to the shard that made it:
; a large block carries its shard in its class word (bits 16 and up), a small
; one in the header of its run. A large block freed by another thread is pushed on
; the REMOTE list of its shard (one atomic exchange), and the shard takes the
; whole list into its free regions when it would otherwise cut new memory, at the end of a period and
; when it has waited.
; Why (Vonkeep, item 16, 2026-11-30): a large block freed by another thread
; joined the freeing thread's lists. An agent that answers texts above 4 KiB
; makes them in its shard and the caller frees them in its own: the agent never
; saw them again and cut new memory for every answer, so a server grew by the
; size of each answer for as long as it ran.
; The words of a shard are words of the record of its thread, on a page no other thread writes but
; for the line of the remote list: threads that allocate at the same time must not write to the
; same line, or the allocator costs more than the work (four agents used five times the CPU of one).
; The remote list of each shard: blocks of the shard freed by other threads,
; linked by their second word. Other threads only push (compare and exchange);
; the shard only takes the whole list (exchange with 0), so a block cannot be
; seen twice. The bytes a shard has handed out are counted (`rg_heap_asked`), changed only by its
; owner. A block names its shard by the slot of its thread.
declare i64 @rg_slot()
declare ptr @rg_rec_free(i64, i64)
declare ptr @rg_rec_remote(i64)
declare ptr @rg_rec_bump(i64)
declare ptr @rg_rec_bump_end(i64)
declare ptr @rg_rec_period_left(i64)
declare ptr @rg_rec_sbump(i64)
declare ptr @rg_rec_sbump_end(i64)
declare ptr @rg_rec_cur_run(i64)
declare ptr @rg_rec_runs_all(i64)
declare ptr @rg_rec_held(i64)
declare ptr @rg_rec_unused(i64)
declare ptr @rg_rec_oldest(i64)
declare ptr @rg_rec_newest(i64)
declare ptr @rg_rec_remote_bytes(i64)
declare ptr @rg_rec_unneeded(i64)
declare ptr @rg_rec_unneeded_lately(i64)
declare ptr @rg_rec_waited(i64)
declare ptr @rg_rec_period_ends(i64)
declare ptr @rg_rec_rested(i64)
declare ptr @rg_rec_run_tail(i64)
declare ptr @rg_rec_run_tail_end(i64)
declare ptr @rg_rec_run_fresh(i64)
declare ptr @rg_rec_run_fresh_end(i64)
declare ptr @rg_rec_small_reserved(i64)
declare ptr @rg_rec_hot(i64)
@rg_msg_oom = private constant [13 x i8] c"out of memory"

; heap init (start, end): the first chunk is [start, end), from its first whole page. The thread that
; calls it, the first one, holds its heap.
define void @rg_heap_init(i64 %start, i64 %end) {
  %s = add i64 %start, 4095
  %a = and i64 %s, -4096
  %me = call i64 @rg_slot()
  %bp = call ptr @rg_rec_bump(i64 %me)
  %ep = call ptr @rg_rec_bump_end(i64 %me)
  store i64 %a, ptr %bp, align 8
  store i64 %end, ptr %ep, align 8
  call void @rg_heap_enter()
  ret void
}

; The class of a request of n bytes: the smallest class whose block holds n + 8.
; With need = n + 8 and b the smallest number with 2^b >= need:
;   need <= 16            class 1
;   need <= 4096          2b - 7 - half, half = 1 when 4 * need <= 3 * 2^b
;   above                 b + 5
define internal i64 @rg_class(i64 %n) alwaysinline {
  %need = add i64 %n, 8
  %t = add i64 %n, 7
  %lz = call i64 @llvm.ctlz.i64(i64 %t, i1 false)
  %b = sub i64 64, %lz
  %bs = and i64 %b, 63
  %need4 = shl i64 %need, 2
  %b3 = shl i64 3, %bs
  %hf = icmp ule i64 %need4, %b3
  %hfi = zext i1 %hf to i64
  %b2 = shl i64 %b, 1
  %m0 = sub i64 %b2, 7
  %mid = sub i64 %m0, %hfi
  %large = add i64 %b, 5
  %isbig = icmp ugt i64 %need, 4096
  %tiny = icmp ule i64 %need, 16
  %r1 = select i1 %isbig, i64 %large, i64 %mid
  %r = select i1 %tiny, i64 1, i64 %r1
  ret i64 %r
}

; The size of a block of class c (1 to 45).
define internal i64 @rg_block_size(i64 %c) alwaysinline {
  %j = sub i64 %c, 1
  %odd = and i64 %j, 1
  %o8 = shl i64 %odd, 3
  %base = add i64 %o8, 16
  %sh = lshr i64 %j, 1
  %small = shl i64 %base, %sh
  %lg = sub i64 %c, 5
  %lgs = and i64 %lg, 63
  %large = shl i64 1, %lgs
  %isl = icmp ugt i64 %c, 17
  %r = select i1 %isl, i64 %large, i64 %small
  ret i64 %r
}

; ── Regions ──────────────────────────────────────────────────
; A REGION is a part of the heap that can go back to the system whole (FR-VM-005): a large block
; (class 18 to 45), or a run of small blocks (class 46, 1 MiB). Every region is whole pages and
; begins at a page. A free region is held (the system counts its pages for the program) or given
; back. The words of a free region that is held:
;   0 its class, and its slot from bit 16
;   1 the next and 2 the one before in the list of its class (its head in the record)
;   3 the one free before it and 4 the one after, over all classes: the order in which they go back
; A region given back holds nothing: its address is on the stack of its class (`rg_given_push`).
; What a slot counts, in bytes: `held`, the regions the system counts for it, in use or free;
; `unused`, those of them that are free. A run with one live block counts as in use whole: no part
; of it can go back.

; The two numbers of FR-VM-005. A slot always keeps one chunk, what it asks the system for when it
; needs runs: less would be asked again by the next run. A thread that has waited 100 ms with no work
; gives back the rest: taking a page of 4 KiB again costs 1.6 microseconds (0.4 s for 1 GB), so one
; that gets work ten times a second or more never pays it, and one that is idle holds its peak a
; tenth of a second longer.
define internal i64 @rg_heap_chunk() alwaysinline {
  ret i64 5242880
}
define i64 @rg_heap_grace_ns() alwaysinline {
  ret i64 100000000
}

; ── Periods ──────────────────────────────────────────────────
; A PERIOD of a slot ends when it has asked for as many bytes as it held when the period began, or
; when its waits since then add up to the grace: long enough for every region in use to be used,
; whatever the size of the program, and no longer for a thread that gets a small piece of work now and
; then, whose bytes would take hours to reach a peak. A region free from the
; beginning of a period to its end is not needed and goes back (point 3). Two periods run at once, one
; half a period behind the other, so a region stays at most one period and a half after its last use;
; with one, a region used just after a period began would stay for nearly two.
; No time is noted for each region: the free ones lie in the order they were freed, so those free
; since a period began are the ones up to the newest of that moment: `unneeded` for the older period,
; `unneeded lately` for the younger. Each moves to the region before it when its own is taken.
; `period left` is what the slot may still ask before the older one ends, and `period ends` what it
; will have asked in all by then. So a block taken lowers one word and looks at its sign, and there is
; no other cost. What is counted is the bytes asked: a list or a text that grows by doubling asks for
; twice what it keeps, and a block has up to twice the request, so counting whole blocks would end a
; period in the middle of a round that fills the heap once. A value that grows is written again in
; a larger block each time, so it asks a period for the room each block adds (`rg_content_moved`), which
; sums to its last block: with whole blocks a round that builds its values item by item asks for
; several times what it holds, and what another round needs goes back in each.

; The bytes slot s has asked for since it began, for the quota of `with region` (tensor.ll).
define i64 @rg_heap_asked(i64 %s) {
  %ep = call ptr @rg_rec_period_ends(i64 %s)
  %e = load i64, ptr %ep, align 8
  %lp = call ptr @rg_rec_period_left(i64 %s)
  %l = load i64, ptr %lp, align 8
  %a = sub i64 %e, %l
  ret i64 %a
}

; A period of slot s begins, half a period before the older one ends, with room for a request of n
; bytes: a slot that holds less than a chunk has nothing to give back, so its period is one chunk.
define internal void @rg_period_begins(i64 %s, i64 %n) {
  %asked = call i64 @rg_heap_asked(i64 %s)
  %hp = call ptr @rg_rec_held(i64 %s)
  %h = load i64, ptr %hp, align 8
  %chunk = call i64 @rg_heap_chunk()
  %small = icmp slt i64 %h, %chunk
  %m0 = select i1 %small, i64 %chunk, i64 %h
  %half = lshr i64 %m0, 1
  %under = icmp slt i64 %half, %n
  %m = select i1 %under, i64 %n, i64 %half
  %lp = call ptr @rg_rec_period_left(i64 %s)
  store i64 %m, ptr %lp, align 8
  %e = add i64 %asked, %m
  %ep = call ptr @rg_rec_period_ends(i64 %s)
  store i64 %e, ptr %ep, align 8
  %np = call ptr @rg_rec_newest(i64 %s)
  %newest = load i64, ptr %np, align 8
  %yp = call ptr @rg_rec_unneeded_lately(i64 %s)
  %younger = load i64, ptr %yp, align 8
  %up = call ptr @rg_rec_unneeded(i64 %s)
  store i64 %younger, ptr %up, align 8
  store i64 %newest, ptr %yp, align 8
  %wp = call ptr @rg_rec_waited(i64 %s)
  store i64 0, ptr %wp, align 8
  ret void
}

; The request of n bytes ends a period of slot s: what was not needed in it goes back, all but a
; chunk, and the request is made in the next.
define internal i64 @rg_period_over(i64 %s, i64 %n) noinline {
  %lp = call ptr @rg_rec_period_left(i64 %s)
  call void @rg_word_add(ptr %lp, i64 %n)
  call void @rg_period_closes(i64 %s, i64 %n)
  %r = call i64 @rg_alloc(i64 %n)
  ret i64 %r
}

; A period of slot s ends and the next begins, with room for a request of n bytes.
define internal void @rg_period_closes(i64 %s, i64 %n) {
  call void @rg_remote_take(i64 %s)
  %chunk = call i64 @rg_heap_chunk()
  call void @rg_others_seen(i64 %s, i64 %chunk)
  call void @rg_heap_trim(i64 %s, i64 %chunk, i1 true)
  call void @rg_period_begins(i64 %s, i64 %n)
  ret void
}

; The thread has waited ns nanoseconds and has work again. The waits of half a period, as its bytes
; are, are half the grace; at their end no block waits in a ring, where it would hold its run.
define void @rg_heap_waited(i64 %ns) {
entry:
  %s = call i64 @rg_slot()
  %wp = call ptr @rg_rec_waited(i64 %s)
  call void @rg_word_add(ptr %wp, i64 %ns)
  %w = load i64, ptr %wp, align 8
  %grace = call i64 @rg_heap_grace_ns()
  %half = lshr i64 %grace, 1
  %over = icmp sge i64 %w, %half
  br i1 %over, label %close, label %done
close:
  call void @rg_rings_flush(i64 %s)
  call void @rg_period_closes(i64 %s, i64 0)
  br label %done
done:
  ret void
}

; The size of a region of class c (18 to 46).
define internal i64 @rg_region_size(i64 %c) alwaysinline {
  %run = icmp eq i64 %c, 46
  %b = call i64 @rg_block_size(i64 %c)
  %r = select i1 %run, i64 1048576, i64 %b
  ret i64 %r
}

; Word k of the block or region at address r.
define internal ptr @rg_word(i64 %r, i64 %k) alwaysinline {
  %rp = inttoptr i64 %r to ptr
  %p = getelementptr inbounds i64, ptr %rp, i64 %k
  ret ptr %p
}

; d more bytes in a word of the record.
define internal void @rg_word_add(ptr %p, i64 %d) alwaysinline {
  %v = load i64, ptr %p, align 8
  %v1 = add i64 %v, %d
  store i64 %v1, ptr %p, align 8
  ret void
}

; Region r of class c, held and free, joins the list of its class and is the newest of the order.
define internal void @rg_region_in(i64 %s, i64 %r, i64 %c) {
entry:
  %w0 = call ptr @rg_word(i64 %r, i64 0)
  %own = shl i64 %s, 16
  %hdr = or i64 %c, %own
  store i64 %hdr, ptr %w0, align 8
  %lp = call ptr @rg_rec_free(i64 %s, i64 %c)
  %h = load i64, ptr %lp, align 8
  %w1 = call ptr @rg_word(i64 %r, i64 1)
  store i64 %h, ptr %w1, align 8
  %w2 = call ptr @rg_word(i64 %r, i64 2)
  store i64 0, ptr %w2, align 8
  store i64 %r, ptr %lp, align 8
  %hz = icmp eq i64 %h, 0
  br i1 %hz, label %age, label %back
back:
  %h2 = call ptr @rg_word(i64 %h, i64 2)
  store i64 %r, ptr %h2, align 8
  br label %age
age:
  %np = call ptr @rg_rec_newest(i64 %s)
  %n = load i64, ptr %np, align 8
  %w3 = call ptr @rg_word(i64 %r, i64 3)
  store i64 %n, ptr %w3, align 8
  %w4 = call ptr @rg_word(i64 %r, i64 4)
  store i64 0, ptr %w4, align 8
  store i64 %r, ptr %np, align 8
  %nz = icmp eq i64 %n, 0
  br i1 %nz, label %first, label %after
first:
  %op = call ptr @rg_rec_oldest(i64 %s)
  store i64 %r, ptr %op, align 8
  br label %count
after:
  %n4 = call ptr @rg_word(i64 %n, i64 4)
  store i64 %r, ptr %n4, align 8
  br label %count
count:
  %size = call i64 @rg_region_size(i64 %c)
  %up = call ptr @rg_rec_unused(i64 %s)
  call void @rg_word_add(ptr %up, i64 %size)
  ret void
}

; Region r of class c leaves the list of its class and the order.
define internal void @rg_region_out(i64 %s, i64 %r, i64 %c) {
entry:
  %w1 = call ptr @rg_word(i64 %r, i64 1)
  %n = load i64, ptr %w1, align 8
  %w2 = call ptr @rg_word(i64 %r, i64 2)
  %b = load i64, ptr %w2, align 8
  %lp = call ptr @rg_rec_free(i64 %s, i64 %c)
  %b1 = call ptr @rg_word(i64 %b, i64 1)
  %bz = icmp eq i64 %b, 0
  %bto = select i1 %bz, ptr %lp, ptr %b1
  store i64 %n, ptr %bto, align 8
  %nz = icmp eq i64 %n, 0
  br i1 %nz, label %age, label %next
next:
  %n2 = call ptr @rg_word(i64 %n, i64 2)
  store i64 %b, ptr %n2, align 8
  br label %age
age:
  %w3 = call ptr @rg_word(i64 %r, i64 3)
  %o = load i64, ptr %w3, align 8
  %w4 = call ptr @rg_word(i64 %r, i64 4)
  %y = load i64, ptr %w4, align 8
  %op = call ptr @rg_rec_oldest(i64 %s)
  %yp = call ptr @rg_rec_newest(i64 %s)
  %o4 = call ptr @rg_word(i64 %o, i64 4)
  %y3 = call ptr @rg_word(i64 %y, i64 3)
  %oz = icmp eq i64 %o, 0
  %yz = icmp eq i64 %y, 0
  %oto = select i1 %oz, ptr %op, ptr %o4
  store i64 %y, ptr %oto, align 8
  %yto = select i1 %yz, ptr %yp, ptr %y3
  store i64 %o, ptr %yto, align 8
  %np = call ptr @rg_rec_unneeded(i64 %s)
  %un = load i64, ptr %np, align 8
  %last = icmp eq i64 %un, %r
  %un1 = select i1 %last, i64 %o, i64 %un
  store i64 %un1, ptr %np, align 8
  %lp2 = call ptr @rg_rec_unneeded_lately(i64 %s)
  %ul = load i64, ptr %lp2, align 8
  %lastl = icmp eq i64 %ul, %r
  %ul1 = select i1 %lastl, i64 %o, i64 %ul
  store i64 %ul1, ptr %lp2, align 8
  %size = call i64 @rg_region_size(i64 %c)
  %less = sub i64 0, %size
  %up = call ptr @rg_rec_unused(i64 %s)
  call void @rg_word_add(ptr %up, i64 %less)
  ret void
}

; A free region of class c that is held, the last one freed; 0 when there is none.
define internal i64 @rg_region_take(i64 %s, i64 %c) {
entry:
  %lp = call ptr @rg_rec_free(i64 %s, i64 %c)
  %r = load i64, ptr %lp, align 8
  %none = icmp eq i64 %r, 0
  br i1 %none, label %done, label %got
got:
  call void @rg_region_out(i64 %s, i64 %r, i64 %c)
  br label %done
done:
  ret i64 %r
}

; Free regions go back to the system, the one free the longest first, until at most `keep` bytes
; are left unused; with `period`, only those not needed since the period began. One call of the
; system for each region.
define internal void @rg_heap_trim(i64 %s, i64 %keep, i1 %period) {
entry:
  %np = call ptr @rg_rec_unneeded(i64 %s)
  %up = call ptr @rg_rec_unused(i64 %s)
  %op = call ptr @rg_rec_oldest(i64 %s)
  %hp = call ptr @rg_rec_held(i64 %s)
  br label %loop
loop:
  %u = load i64, ptr %up, align 8
  %over = icmp sgt i64 %u, %keep
  %r = load i64, ptr %op, align 8
  %un = load i64, ptr %np, align 8
  %upto = select i1 %period, i64 %un, i64 %r
  %some = icmp ne i64 %upto, 0
  %go = and i1 %over, %some
  br i1 %go, label %give, label %done
give:
  %w0 = call ptr @rg_word(i64 %r, i64 0)
  %hdr = load i64, ptr %w0, align 8
  %c = and i64 %hdr, 63
  %size = call i64 @rg_region_size(i64 %c)
  call void @rg_region_out(i64 %s, i64 %r, i64 %c)
  %less = sub i64 0, %size
  call void @rg_word_add(ptr %hp, i64 %less)
  %run = icmp eq i64 %c, 46
  br i1 %run, label %leave, label %push
leave:
  call void @rg_run_leaves(i64 %s, i64 %r)
  br label %push
push:
  %from = call i64 @rg_given_push(i64 %s, i64 %c, i64 %r)
  %end = add i64 %r, %size
  %n = sub i64 %end, %from
  %x = call i64 @__rg_pal_give_back(i64 %from, i64 %n)
  br label %loop
done:
  ret void
}

; The regions given back, a stack of addresses for each class. A region given back can hold no link,
; for a word in it is a page the system counts again; so the addresses lie in pages, 510 in each: a
; region that finds no room for its address keeps its own first page for the ones after it (word 0
; how many, word 1 the page before, then the addresses) and is the last of that page to be taken.
; The heads of the stacks lie after the rings of the slot.
define internal ptr @rg_given_head(i64 %s, i64 %c) {
entry:
  %tp = call ptr @rg_rec_hot(i64 %s)
  %t0 = load i64, ptr %tp, align 8
  %none = icmp eq i64 %t0, 0
  br i1 %none, label %make, label %has
make:
  %t1 = call i64 @rg_hot_table(i64 %s)
  br label %has
has:
  %t = phi i64 [ %t0, %entry ], [ %t1, %make ]
  %k = add i64 %c, 1224
  %p = call ptr @rg_word(i64 %t, i64 %k)
  ret ptr %p
}

; Region r on the stack of its class; the address from which its pages go back.
define internal i64 @rg_given_push(i64 %s, i64 %c, i64 %r) {
entry:
  %hp = call ptr @rg_given_head(i64 %s, i64 %c)
  %page = load i64, ptr %hp, align 8
  %none = icmp eq i64 %page, 0
  br i1 %none, label %open, label %look
look:
  %np = call ptr @rg_word(i64 %page, i64 0)
  %n = load i64, ptr %np, align 8
  %full = icmp uge i64 %n, 510
  br i1 %full, label %open, label %put
put:
  %k = add i64 %n, 2
  %ap = call ptr @rg_word(i64 %page, i64 %k)
  store i64 %r, ptr %ap, align 8
  %n1 = add i64 %n, 1
  store i64 %n1, ptr %np, align 8
  ret i64 %r
open:
  %w0 = call ptr @rg_word(i64 %r, i64 0)
  store i64 0, ptr %w0, align 8
  %w1 = call ptr @rg_word(i64 %r, i64 1)
  store i64 %page, ptr %w1, align 8
  store i64 %r, ptr %hp, align 8
  %from = add i64 %r, 4096
  ret i64 %from
}

; A region of class c given back before, held again; 0 when there is none.
define internal i64 @rg_given_take(i64 %s, i64 %c) {
entry:
  %tp = call ptr @rg_rec_hot(i64 %s)
  %t = load i64, ptr %tp, align 8
  %never = icmp eq i64 %t, 0
  br i1 %never, label %none, label %look
look:
  %hp = call ptr @rg_given_head(i64 %s, i64 %c)
  %page = load i64, ptr %hp, align 8
  %empty = icmp eq i64 %page, 0
  br i1 %empty, label %none, label %some
some:
  %np = call ptr @rg_word(i64 %page, i64 0)
  %n = load i64, ptr %np, align 8
  %last = icmp eq i64 %n, 0
  br i1 %last, label %itself, label %top
top:
  %n1 = sub i64 %n, 1
  store i64 %n1, ptr %np, align 8
  %k = add i64 %n1, 2
  %ap = call ptr @rg_word(i64 %page, i64 %k)
  %a = load i64, ptr %ap, align 8
  br label %got
itself:
  %w1 = call ptr @rg_word(i64 %page, i64 1)
  %before = load i64, ptr %w1, align 8
  store i64 %before, ptr %hp, align 8
  br label %got
got:
  %r = phi i64 [ %a, %top ], [ %page, %itself ]
  ret i64 %r
none:
  ret i64 0
}

; ── Small blocks: runs ───────────────────────────────────────
; A block of class 1 to 17 (16 bytes to 4 KiB) is cut from a RUN: 1 MiB of
; memory at an address that is a multiple of 1 MiB, with a header of 128 bytes.
; The blocks of a run are cut one after another and are not given again one
; by one: a free block only has a mark in its class word (256), and the run
; counts the blocks cut and the blocks freed. When every block cut is free
; the run is a free region. So what a program makes one after another is at
; addresses one after another, and what it frees costs no list.
; Why (Vonkeep, item 15, 2026-11-24): with a list for each class a block was
; given again in the order it was freed. After some rounds of making and
; freeing lists of 20 000 small records, a new list was spread over all the
; memory the program had used: 95 cache misses for each record, against a
; first round on fresh memory that took a quarter of the time.
;
; The header of a run, in words. The first line is written by the slot that
; owns the run alone; other threads write one word of the second.
;   0 to 4         the words of a region (0 its class and slot; 1 to 4 when it is free)
;   5 cut          blocks cut since the run was new
;   6 freed        blocks freed by its slot, less those taken again from a list
;   7 listed       its blocks that lie in the lists of their classes
;   8 next, 9 the one before, of the runs of the slot that are held
;  10 mode         0 closed; 1 closed and swept; 2 a free region; 3 being cut
;  11 cut end      where the cutting stopped when the slot left it
;  12 freed by others  blocks freed by other threads       (atomic)
;  13 its slot
; Its free blocks are `freed` and `freed by others` together, listed or only marked.
; A run that keeps a few live blocks holds its memory back. A block of the run
; being cut that leaves the ring goes to the list of its class (rg_small_evict). When a slot
; holds more than 16 MiB of runs and more than half of the blocks cut from them
; are free and in no list, the free blocks of such runs go to the lists of their classes (the run
; is swept) and are given from there. A block in a list has the mark 1024 and, from bit 16, the
; address of the block before it in the list, so that when the last live block of a run goes, its
; blocks leave the lists and the run is a free region as any other: nothing keeps a run for ever.
; The runs of the last chunk not handed out yet: [fresh, fresh end). A run's
; header is written when the run is first taken (`rg_run_install`), so the
; heap touches no page it has not handed out. Up to 1.1.54 every run of a new
; chunk got its header at once: one word in each MiB, and with transparent
; huge pages each touched 2 MiB became resident (a program that allocated a
; few blocks peaked at 6.3 MB, now 0.2 MB; FINDINGS A159).
; The last 64 blocks freed of each small class, for each slot: a block freed is
; kept here first and given again from here, the newest first, so a value that
; lives for a moment takes the block of the one before it, still in the cache
; of the processor. A block that leaves this ring by its other end is the one
; the run counts as free. (Without the ring the short-lived values left dead
; gaps between the long-lived ones of a run: more memory touched, and the
; first round of the measure of item 15 took twice the time.)
; The rings of a slot are one zeroed block of the PAL, made at the first use
; (a table in the image would add its 46 KiB to every program of the pure
; x86-64 back end). For class c: 72 words at (c - 1) * 72: the place of the
; next block, the number of blocks, six words not used, 64 blocks. 17 classes:
; 9 792 bytes in a table of 12 288 (ADR-0022; it was 9 classes in 8 192); after
; them the heads of the stacks of the regions given back, a word for each class.

define internal i64 @rg_hot_table(i64 %s) noinline {
entry:
  %t = call i64 @__rg_pal_alloc_chunk(i64 12288)
  %none = icmp eq i64 %t, 0
  br i1 %none, label %oom, label %ok
oom:
  call void @rg_fatal(ptr @rg_msg_oom, i64 13)
  unreachable
ok:
  %tp = call ptr @rg_rec_hot(i64 %s)
  store i64 %t, ptr %tp, align 8
  ret i64 %t
}

; New runs for a slot: a chunk from the PAL, joined to what was left of the
; chunk before when it is next to it; every whole MiB inside is a run, taken
; one at a time from the fresh range (`rg_run_fresh`).
define internal void @rg_small_grow(i64 %s) noinline {
entry:
  %chunk = call i64 @rg_heap_chunk()
  %m = call i64 @__rg_pal_alloc_chunk(i64 %chunk)
  %none = icmp eq i64 %m, 0
  br i1 %none, label %oom, label %got
oom:
  call void @rg_fatal(ptr @rg_msg_oom, i64 13)
  unreachable
got:
  %tsp = call ptr @rg_rec_run_tail(i64 %s)
  %tep = call ptr @rg_rec_run_tail_end(i64 %s)
  %ts = load i64, ptr %tsp, align 8
  %te = load i64, ptr %tep, align 8
  %joined = icmp eq i64 %m, %te
  %start = select i1 %joined, i64 %ts, i64 %m
  %end = add i64 %m, %chunk
  %up = add i64 %start, 1048575
  %a = and i64 %up, -1048576
  %room = sub i64 %end, %a
  %n = lshr i64 %room, 20
  %used = shl i64 %n, 20
  %fend = add i64 %a, %used
  %frp = call ptr @rg_rec_run_fresh(i64 %s)
  %fep = call ptr @rg_rec_run_fresh_end(i64 %s)
  store i64 %a, ptr %frp, align 8
  store i64 %fend, ptr %fep, align 8
  store i64 %fend, ptr %tsp, align 8
  store i64 %end, ptr %tep, align 8
  ret void
}

; Run r joins the runs the slot holds.
define internal void @rg_run_joins(i64 %s, i64 %r) {
entry:
  %allp = call ptr @rg_rec_runs_all(i64 %s)
  %h = load i64, ptr %allp, align 8
  %w8 = call ptr @rg_word(i64 %r, i64 8)
  store i64 %h, ptr %w8, align 8
  %w9 = call ptr @rg_word(i64 %r, i64 9)
  store i64 0, ptr %w9, align 8
  store i64 %r, ptr %allp, align 8
  %resp = call ptr @rg_rec_small_reserved(i64 %s)
  call void @rg_word_add(ptr %resp, i64 1048576)
  %hz = icmp eq i64 %h, 0
  br i1 %hz, label %done, label %back
back:
  %h9 = call ptr @rg_word(i64 %h, i64 9)
  store i64 %r, ptr %h9, align 8
  br label %done
done:
  ret void
}

; Run r leaves the runs the slot holds: its memory goes back.
define internal void @rg_run_leaves(i64 %s, i64 %r) {
entry:
  %w8 = call ptr @rg_word(i64 %r, i64 8)
  %n = load i64, ptr %w8, align 8
  %w9 = call ptr @rg_word(i64 %r, i64 9)
  %b = load i64, ptr %w9, align 8
  %allp = call ptr @rg_rec_runs_all(i64 %s)
  %b8 = call ptr @rg_word(i64 %b, i64 8)
  %bz = icmp eq i64 %b, 0
  %bto = select i1 %bz, ptr %allp, ptr %b8
  store i64 %n, ptr %bto, align 8
  %resp = call ptr @rg_rec_small_reserved(i64 %s)
  call void @rg_word_add(ptr %resp, i64 -1048576)
  %nz = icmp eq i64 %n, 0
  br i1 %nz, label %done, label %next
next:
  %n9 = call ptr @rg_word(i64 %n, i64 9)
  store i64 %b, ptr %n9, align 8
  br label %done
done:
  ret void
}

; The free blocks of run r, listed or not.
define internal i64 @rg_run_freed(i64 %r) alwaysinline {
  %w6 = call ptr @rg_word(i64 %r, i64 6)
  %own = load i64, ptr %w6, align 8
  %w12 = call ptr @rg_word(i64 %r, i64 12)
  %others = load atomic i64, ptr %w12 seq_cst, align 8
  %t = add i64 %own, %others
  ret i64 %t
}

; Block blk of class c joins the list of its class, in run r of slot s.
define internal void @rg_block_listed(i64 %s, i64 %r, i64 %blk, i64 %c) {
entry:
  %lp = call ptr @rg_rec_free(i64 %s, i64 %c)
  %h = load i64, ptr %lp, align 8
  %w0 = call ptr @rg_word(i64 %blk, i64 0)
  %hdr = or i64 %c, 1280
  store i64 %hdr, ptr %w0, align 8
  %w1 = call ptr @rg_word(i64 %blk, i64 1)
  store i64 %h, ptr %w1, align 8
  store i64 %blk, ptr %lp, align 8
  %w7 = call ptr @rg_word(i64 %r, i64 7)
  call void @rg_word_add(ptr %w7, i64 1)
  %hz = icmp eq i64 %h, 0
  br i1 %hz, label %done, label %back
back:
  call void @rg_block_before(i64 %h, i64 %blk)
  br label %done
done:
  ret void
}

; The block before a listed block b is now p (0: it is the first).
define internal void @rg_block_before(i64 %b, i64 %p) alwaysinline {
  %w0 = call ptr @rg_word(i64 %b, i64 0)
  %h = load i64, ptr %w0, align 8
  %low = and i64 %h, 65535
  %pb = shl i64 %p, 16
  %h1 = or i64 %low, %pb
  store i64 %h1, ptr %w0, align 8
  ret void
}

; The blocks of closed run r, one after another: with `listing`, those free and only marked go to
; the lists of their classes (the run is swept); without it, those in a list leave it.
define internal void @rg_run_walk(i64 %s, i64 %r, i1 %listing) noinline {
entry:
  %w11 = call ptr @rg_word(i64 %r, i64 11)
  %end = load i64, ptr %w11, align 8
  %first = add i64 %r, 128
  br label %loop
loop:
  %blk = phi i64 [ %first, %entry ], [ %nextblk, %step ]
  %in = icmp ult i64 %blk, %end
  br i1 %in, label %look, label %done
look:
  %w0 = call ptr @rg_word(i64 %blk, i64 0)
  %hdr = load i64, ptr %w0, align 8
  %c = and i64 %hdr, 63
  %size = call i64 @rg_block_size(i64 %c)
  %marks = and i64 %hdr, 1280
  %only = icmp eq i64 %marks, 256
  %put = and i1 %only, %listing
  br i1 %put, label %list, label %other
list:
  call void @rg_block_listed(i64 %s, i64 %r, i64 %blk, i64 %c)
  br label %step
other:
  %inlist = icmp eq i64 %marks, 1280
  %nolisting = xor i1 %listing, true
  %out = and i1 %inlist, %nolisting
  br i1 %out, label %unlist, label %step
unlist:
  %p = lshr i64 %hdr, 16
  %w1 = call ptr @rg_word(i64 %blk, i64 1)
  %n = load i64, ptr %w1, align 8
  %lp = call ptr @rg_rec_free(i64 %s, i64 %c)
  %p1 = call ptr @rg_word(i64 %p, i64 1)
  %pz = icmp eq i64 %p, 0
  %pto = select i1 %pz, ptr %lp, ptr %p1
  store i64 %n, ptr %pto, align 8
  %nz = icmp eq i64 %n, 0
  br i1 %nz, label %step, label %tell
tell:
  call void @rg_block_before(i64 %n, i64 %p)
  br label %step
step:
  %nextblk = add i64 %blk, %size
  br label %loop
done:
  ret void
}

; Every block of closed run r is free: its blocks leave the lists and it joins the free regions.
; Nothing goes back here, so the runs of a slot can be walked while some of them are emptied.
define internal void @rg_run_emptied(i64 %s, i64 %r) noinline {
entry:
  %w7 = call ptr @rg_word(i64 %r, i64 7)
  %listed = load i64, ptr %w7, align 8
  %none = icmp eq i64 %listed, 0
  br i1 %none, label %free, label %unlist
unlist:
  call void @rg_run_walk(i64 %s, i64 %r, i1 false)
  br label %free
free:
  %w10 = call ptr @rg_word(i64 %r, i64 10)
  store i64 2, ptr %w10, align 8
  call void @rg_region_in(i64 %s, i64 %r, i64 46)
  ret void
}

; The slot leaves the run it cuts from, if it has one: closed, and a free region when it has no
; live block. The fence sets the last block cut before the count of the others is read: a thread
; that frees the last block after that reads the count that is final.
define internal void @rg_run_close(i64 %s) {
entry:
  %curp = call ptr @rg_rec_cur_run(i64 %s)
  %r = load i64, ptr %curp, align 8
  %none = icmp eq i64 %r, 0
  br i1 %none, label %done, label %close
close:
  %bumpp = call ptr @rg_rec_sbump(i64 %s)
  %bendp = call ptr @rg_rec_sbump_end(i64 %s)
  %b = load i64, ptr %bumpp, align 8
  %w11 = call ptr @rg_word(i64 %r, i64 11)
  store i64 %b, ptr %w11, align 8
  %w10 = call ptr @rg_word(i64 %r, i64 10)
  store i64 0, ptr %w10, align 8
  store i64 0, ptr %curp, align 8
  store i64 0, ptr %bumpp, align 8
  store i64 0, ptr %bendp, align 8
  fence seq_cst
  %f = call i64 @rg_run_freed(i64 %r)
  %w5 = call ptr @rg_word(i64 %r, i64 5)
  %cut = load i64, ptr %w5, align 8
  %whole = icmp eq i64 %f, %cut
  br i1 %whole, label %empty, label %done
empty:
  call void @rg_run_emptied(i64 %s, i64 %r)
  br label %done
done:
  ret void
}

; The slot cuts from run r from now on: its header says a run with no block.
define internal void @rg_run_install(i64 %s, i64 %r) {
  %own = shl i64 %s, 16
  %hdr = or i64 %own, 46
  %w0 = call ptr @rg_word(i64 %r, i64 0)
  store i64 %hdr, ptr %w0, align 8
  %w5 = call ptr @rg_word(i64 %r, i64 5)
  store i64 0, ptr %w5, align 8
  %w6 = call ptr @rg_word(i64 %r, i64 6)
  store i64 0, ptr %w6, align 8
  %w7 = call ptr @rg_word(i64 %r, i64 7)
  store i64 0, ptr %w7, align 8
  %w10 = call ptr @rg_word(i64 %r, i64 10)
  store i64 3, ptr %w10, align 8
  %w12 = call ptr @rg_word(i64 %r, i64 12)
  store atomic i64 0, ptr %w12 seq_cst, align 8
  %w13 = call ptr @rg_word(i64 %r, i64 13)
  store i64 %s, ptr %w13, align 8
  %curp = call ptr @rg_rec_cur_run(i64 %s)
  store i64 %r, ptr %curp, align 8
  %first = add i64 %r, 128
  %bumpp = call ptr @rg_rec_sbump(i64 %s)
  store i64 %first, ptr %bumpp, align 8
  %end = add i64 %r, 1048576
  %bendp = call ptr @rg_rec_sbump_end(i64 %s)
  store i64 %end, ptr %bendp, align 8
  ret void
}

; A run the slot does not hold: one given back before, or a new one; the slot holds it now.
define internal i64 @rg_run_fresh(i64 %s) {
entry:
  %g = call i64 @rg_given_take(i64 %s, i64 46)
  %has = icmp ne i64 %g, 0
  br i1 %has, label %got, label %look
look:
  %frp = call ptr @rg_rec_run_fresh(i64 %s)
  %fep = call ptr @rg_rec_run_fresh_end(i64 %s)
  %fr = load i64, ptr %frp, align 8
  %fe = load i64, ptr %fep, align 8
  %fits = icmp ult i64 %fr, %fe
  br i1 %fits, label %carve, label %grow
grow:
  call void @rg_small_grow(i64 %s)
  br label %look
carve:
  %fr1 = add i64 %fr, 1048576
  store i64 %fr1, ptr %frp, align 8
  br label %got
got:
  %r = phi i64 [ %g, %entry ], [ %fr, %carve ]
  call void @rg_run_joins(i64 %s, i64 %r)
  %hp = call ptr @rg_rec_held(i64 %s)
  call void @rg_word_add(ptr %hp, i64 1048576)
  ret i64 %r
}

; What other threads freed of the runs of slot s: when it comes to more than `keep` bytes since they
; were last looked at, the runs left with no live block are free regions. A thread that
; frees the last block of a run of another slot does not say which run: it would write to a run its
; owner may already have given back.
define internal void @rg_others_seen(i64 %s, i64 %keep) {
entry:
  %bp = call ptr @rg_rec_remote_bytes(i64 %s)
  %b = load atomic i64, ptr %bp seq_cst, align 8
  %many = icmp sgt i64 %b, %keep
  br i1 %many, label %look, label %done
look:
  %b0 = atomicrmw xchg ptr %bp, i64 0 seq_cst
  %allp = call ptr @rg_rec_runs_all(i64 %s)
  %r0 = load i64, ptr %allp, align 8
  br label %loop
loop:
  %r = phi i64 [ %r0, %look ], [ %n, %test ], [ %n, %empty ]
  %end = icmp eq i64 %r, 0
  br i1 %end, label %done, label %test
test:
  %w8 = call ptr @rg_word(i64 %r, i64 8)
  %n = load i64, ptr %w8, align 8
  %w10 = call ptr @rg_word(i64 %r, i64 10)
  %mode = load i64, ptr %w10, align 8
  %closed = icmp ult i64 %mode, 2
  %f = call i64 @rg_run_freed(i64 %r)
  %w5 = call ptr @rg_word(i64 %r, i64 5)
  %cut = load i64, ptr %w5, align 8
  %all = icmp eq i64 %f, %cut
  %whole = and i1 %closed, %all
  br i1 %whole, label %empty, label %loop
empty:
  call void @rg_run_emptied(i64 %s, i64 %r)
  br label %loop
done:
  ret void
}

; A run to cut from, for a slot whose run is full, or blocks of class c in the
; list of the class: a free run; a run the slot does not hold while it is inside its allowance;
; else the free blocks of the runs that hold memory back.
define internal void @rg_small_next_run(i64 %s, i64 %c) noinline {
entry:
  call void @rg_run_close(i64 %s)
  %chunk = call i64 @rg_heap_chunk()
  call void @rg_others_seen(i64 %s, i64 %chunk)
  %e = call i64 @rg_region_take(i64 %s, i64 46)
  %has = icmp ne i64 %e, 0
  br i1 %has, label %install, label %budget
budget:
  ; The slot may hold 16 MiB of runs whatever is in them. Beyond that it takes a new
  ; run while at most half of the blocks cut from its other runs are free and in no list:
  ; more than half means that live blocks hold back as much memory as they use.
  %resp = call ptr @rg_rec_small_reserved(i64 %s)
  %res = load i64, ptr %resp, align 8
  %allp = call ptr @rg_rec_runs_all(i64 %s)
  %all = load i64, ptr %allp, align 8
  %little = icmp ule i64 %res, 16777216
  br i1 %little, label %fresh, label %tally
tally:
  %q = phi i64 [ %all, %budget ], [ %qn, %tallynext ]
  %qcut = phi i64 [ 0, %budget ], [ %qcut1, %tallynext ]
  %qfree = phi i64 [ 0, %budget ], [ %qfree1, %tallynext ]
  %qz = icmp eq i64 %q, 0
  br i1 %qz, label %decide, label %tallynext
tallynext:
  ; of a swept run only the blocks freed since count: the others are given from the lists
  %pend = call i64 @rg_run_marked(i64 %q)
  %qw5 = call ptr @rg_word(i64 %q, i64 5)
  %qc = load i64, ptr %qw5, align 8
  %qw10 = call ptr @rg_word(i64 %q, i64 10)
  %qm = load i64, ptr %qw10, align 8
  %qm0 = icmp eq i64 %qm, 0
  %qcadd = select i1 %qm0, i64 %qc, i64 %pend
  %qcut1 = add i64 %qcut, %qcadd
  %qfree1 = add i64 %qfree, %pend
  %qw8 = call ptr @rg_word(i64 %q, i64 8)
  %qn = load i64, ptr %qw8, align 8
  br label %tally
decide:
  %twice = shl i64 %qfree, 1
  %inside = icmp ule i64 %twice, %qcut
  br i1 %inside, label %fresh, label %sweep
sweep:
  %w = phi i64 [ %all, %decide ], [ %wn, %sweepnext ]
  %wz = icmp eq i64 %w, 0
  br i1 %wz, label %fresh, label %sweeplook
sweeplook:
  %wpend = call i64 @rg_run_marked(i64 %w)
  %wany = icmp sgt i64 %wpend, 0
  br i1 %wany, label %sweepit, label %sweepnext
sweepit:
  call void @rg_run_walk(i64 %s, i64 %w, i1 true)
  %ww10 = call ptr @rg_word(i64 %w, i64 10)
  store i64 1, ptr %ww10, align 8
  %lp = call ptr @rg_rec_free(i64 %s, i64 %c)
  %got = load i64, ptr %lp, align 8
  %have = icmp ne i64 %got, 0
  br i1 %have, label %out, label %sweepnext
sweepnext:
  %ww8 = call ptr @rg_word(i64 %w, i64 8)
  %wn = load i64, ptr %ww8, align 8
  br label %sweep
fresh:
  %f = call i64 @rg_run_fresh(i64 %s)
  br label %install
install:
  %x = phi i64 [ %e, %entry ], [ %f, %fresh ]
  call void @rg_run_install(i64 %s, i64 %x)
  br label %out
out:
  ret void
}

; The blocks of run r that are free and in no list; 0 for a run that is not closed.
define internal i64 @rg_run_marked(i64 %r) {
  %w10 = call ptr @rg_word(i64 %r, i64 10)
  %mode = load i64, ptr %w10, align 8
  %closed = icmp ult i64 %mode, 2
  %f = call i64 @rg_run_freed(i64 %r)
  %w7 = call ptr @rg_word(i64 %r, i64 7)
  %listed = load i64, ptr %w7, align 8
  %m = sub i64 %f, %listed
  %v = select i1 %closed, i64 %m, i64 0
  ret i64 %v
}

; The fast paths of alloc and free make no call, so they keep no register: the
; paths that ask for memory are functions of their own, entered by a jump.
; (With them inside, rg_alloc saved and restored seven registers at every
; call: 70 instructions for a block, 96 blocks for a record of the measure of
; item 15; the list of 100 records was 12% slower than before the runs.)

; ── What another thread frees ────────────────────────────────
; A block goes to the slot that made it, which alone changes its heap. A slot whose thread has waited
; past its grace says so in a word others read (`rested`): a large block freed for it then goes back
; to the system before it is handed over, while no other thread can reach it. Its first page stays,
; for the words of the region. A thread that wakes just after finds a free region like any other,
; whose pages the system gives again when they are written.

; Large block r of `size` bytes, freed by a thread that is not its owner, goes on the remote list of
; the owner, linked by its second word.
define internal void @rg_remote_push(i64 %r, i64 %owner, i64 %size) noinline {
entry:
  %ap = call ptr @rg_rec_rested(i64 %owner)
  %a = load atomic i32, ptr %ap seq_cst, align 4
  %rested = icmp ne i32 %a, 0
  br i1 %rested, label %back, label %hand
back:
  %from = add i64 %r, 4096
  %n = sub i64 %size, 4096
  %g = call i64 @__rg_pal_give_back(i64 %from, i64 %n)
  br label %hand
hand:
  %hp = call ptr @rg_rec_remote(i64 %owner)
  %np = call ptr @rg_word(i64 %r, i64 1)
  br label %loop
loop:
  %old = load atomic i64, ptr %hp seq_cst, align 8
  store i64 %old, ptr %np, align 8
  %x = cmpxchg ptr %hp, i64 %old, i64 %r seq_cst seq_cst
  %ok = extractvalue { i64, i1 } %x, 1
  br i1 %ok, label %done, label %loop
done:
  ret void
}

; The large blocks other threads freed for slot s are its free regions.
define internal void @rg_remote_take(i64 %s) noinline {
entry:
  %hp = call ptr @rg_rec_remote(i64 %s)
  %peek = load atomic i64, ptr %hp monotonic, align 8
  %none = icmp eq i64 %peek, 0
  br i1 %none, label %done, label %take
take:
  %first = atomicrmw xchg ptr %hp, i64 0 seq_cst
  br label %loop
loop:
  %r = phi i64 [ %first, %take ], [ %next, %one ]
  %end = icmp eq i64 %r, 0
  br i1 %end, label %done, label %one
one:
  %np = call ptr @rg_word(i64 %r, i64 1)
  %next = load i64, ptr %np, align 8
  %w0 = call ptr @rg_word(i64 %r, i64 0)
  %hdr = load i64, ptr %w0, align 8
  %c = and i64 %hdr, 63
  call void @rg_region_in(i64 %s, i64 %r, i64 %c)
  br label %loop
done:
  ret void
}

; The heap of slot s when its thread has no work: what others freed is seen, no block waits in a ring
; (one there holds its run), and all but `keep` bytes of what is unused goes back.
define internal void @rg_heap_settle(i64 %s, i64 %keep) {
  call void @rg_remote_take(i64 %s)
  call void @rg_rings_flush(i64 %s)
  call void @rg_others_seen(i64 %s, i64 %keep)
  call void @rg_heap_trim(i64 %s, i64 %keep, i1 false)
  ret void
}

; Every block in the rings of slot s leaves them, the oldest first.
define internal void @rg_rings_flush(i64 %s) {
entry:
  %tp = call ptr @rg_rec_hot(i64 %s)
  %t = load i64, ptr %tp, align 8
  %none = icmp eq i64 %t, 0
  br i1 %none, label %done, label %class
class:
  %c = phi i64 [ 0, %entry ], [ %c1, %next ]
  %all = icmp eq i64 %c, 17
  br i1 %all, label %done, label %ring
ring:
  %off = mul i64 %c, 576
  %base = add i64 %t, %off
  %headp = call ptr @rg_word(i64 %base, i64 0)
  %cntp = call ptr @rg_word(i64 %base, i64 1)
  %n = load i64, ptr %cntp, align 8
  %empty = icmp eq i64 %n, 0
  br i1 %empty, label %next, label %one
one:
  %head = load i64, ptr %headp, align 8
  %far = sub i64 %head, %n
  %idx = and i64 %far, 63
  %k = add i64 %idx, 8
  %bp = call ptr @rg_word(i64 %base, i64 %k)
  %blk = load i64, ptr %bp, align 8
  %n1 = sub i64 %n, 1
  store i64 %n1, ptr %cntp, align 8
  call void @rg_small_evict(i64 %s, i64 %blk)
  br label %ring
next:
  %c1 = add i64 %c, 1
  br label %class
done:
  ret void
}

; The thread has waited with no work for its grace. It says so before its heap is settled, so that a
; large block another thread frees from then on goes back by that thread.
define void @rg_heap_rest() {
  %s = call i64 @rg_slot()
  %ap = call ptr @rg_rec_rested(i64 %s)
  store atomic i32 1, ptr %ap seq_cst, align 4
  %chunk = call i64 @rg_heap_chunk()
  call void @rg_heap_settle(i64 %s, i64 %chunk)
  ret void
}

; The thread goes on after such a wait.
define void @rg_heap_wake() {
  %s = call i64 @rg_slot()
  %ap = call ptr @rg_rec_rested(i64 %s)
  store atomic i32 0, ptr %ap seq_cst, align 4
  ret void
}

; Whether the thread may have something to give back: it holds more than the chunk it keeps. Blocks in
; its rings and those other threads freed are unused and not counted yet, so what is held is asked.
define i1 @rg_heap_large() {
  %s = call i64 @rg_slot()
  %hp = call ptr @rg_rec_held(i64 %s)
  %h = load i64, ptr %hp, align 8
  %chunk = call i64 @rg_heap_chunk()
  %r = icmp sgt i64 %h, %chunk
  ret i1 %r
}

; The first and the last act of a thread on its heap. A thread that starts may take the record of
; one that ended, with what is still live of its blocks.
define void @rg_heap_enter() {
  call void @rg_heap_wake()
  %s = call i64 @rg_slot()
  call void @rg_period_begins(i64 %s, i64 0)
  ret void
}

; All that is unused goes back. The slot stays rested: a large block of it freed later goes back too.
define void @rg_heap_leave() {
  %s = call i64 @rg_slot()
  %ap = call ptr @rg_rec_rested(i64 %s)
  store atomic i32 1, ptr %ap seq_cst, align 4
  call void @rg_rings_flush(i64 %s)
  call void @rg_run_close(i64 %s)
  call void @rg_heap_settle(i64 %s, i64 0)
  ret void
}

; A small block of class c for slot s: from the ring, from the list of the
; class, or cut from the run.
define internal i64 @rg_small_take(i64 %s, i64 %c) alwaysinline {
entry:
  %htp = call ptr @rg_rec_hot(i64 %s)
  %ht = load i64, ptr %htp, align 8
  %hnotbl = icmp eq i64 %ht, 0
  br i1 %hnotbl, label %slist, label %hlook
hlook:
  %c4 = sub i64 %c, 1
  %hoff = mul i64 %c4, 576
  %hbase = add i64 %ht, %hoff
  %hheadp = inttoptr i64 %hbase to ptr
  %hcntp = getelementptr inbounds i64, ptr %hheadp, i64 1
  %hcnt = load i64, ptr %hcntp, align 8
  %hnone = icmp eq i64 %hcnt, 0
  br i1 %hnone, label %slist, label %hpop
hpop:
  %hhead = load i64, ptr %hheadp, align 8
  %hprev = sub i64 %hhead, 1
  %hidx = and i64 %hprev, 63
  store i64 %hidx, ptr %hheadp, align 8
  %hcnt1 = sub i64 %hcnt, 1
  store i64 %hcnt1, ptr %hcntp, align 8
  %hslot = add i64 %hidx, 8
  %hsp = getelementptr inbounds i64, ptr %hheadp, i64 %hslot
  %hblk = load i64, ptr %hsp, align 8
  %hu = add i64 %hblk, 8
  ret i64 %hu
slist:
  %lp = call ptr @rg_rec_free(i64 %s, i64 %c)
  %shead = load i64, ptr %lp, align 8
  %snone = icmp eq i64 %shead, 0
  br i1 %snone, label %scut, label %spop
spop:
  %snp = call ptr @rg_word(i64 %shead, i64 1)
  %snext = load i64, ptr %snp, align 8
  store i64 %snext, ptr %lp, align 8
  %shp = call ptr @rg_word(i64 %shead, i64 0)
  store i64 %c, ptr %shp, align 8
  %srun = and i64 %shead, -1048576
  %sr6 = call ptr @rg_word(i64 %srun, i64 6)
  call void @rg_word_add(ptr %sr6, i64 -1)
  %sr7 = call ptr @rg_word(i64 %srun, i64 7)
  call void @rg_word_add(ptr %sr7, i64 -1)
  %su = add i64 %shead, 8
  %sonly = icmp eq i64 %snext, 0
  br i1 %sonly, label %sgive, label %sfirst
sfirst:
  call void @rg_block_before(i64 %snext, i64 0)
  br label %sgive
sgive:
  ret i64 %su
scut:
  %size = call i64 @rg_block_size(i64 %c)
  %sbp = call ptr @rg_rec_sbump(i64 %s)
  %sep = call ptr @rg_rec_sbump_end(i64 %s)
  %sb = load i64, ptr %sbp, align 8
  %se = load i64, ptr %sep, align 8
  %snb = add i64 %sb, %size
  %sfits = icmp ule i64 %snb, %se
  br i1 %sfits, label %stake, label %smore
smore:
  %slow = tail call i64 @rg_small_slow(i64 %s, i64 %c)
  ret i64 %slow
stake:
  store i64 %snb, ptr %sbp, align 8
  %sblk = inttoptr i64 %sb to ptr
  store i64 %c, ptr %sblk, align 8
  %scurp = call ptr @rg_rec_cur_run(i64 %s)
  %scur = load i64, ptr %scurp, align 8
  %scutp = call ptr @rg_word(i64 %scur, i64 5)
  call void @rg_word_add(ptr %scutp, i64 1)
  %sr = add i64 %sb, 8
  ret i64 %sr
}

; The run of the slot is full: a run to cut from, or blocks in the list.
define internal i64 @rg_small_slow(i64 %s, i64 %c) noinline {
entry:
  call void @rg_small_next_run(i64 %s, i64 %c)
  %r = call i64 @rg_small_take(i64 %s, i64 %c)
  ret i64 %r
}

; A large block of class c (size bytes) for slot s: a free region it holds, one that other threads
; gave back to it, one the system took back, or one cut from the chunk.
define internal i64 @rg_large_take(i64 %s, i64 %c, i64 %size) noinline {
entry:
  %h = call i64 @rg_region_take(i64 %s, i64 %c)
  %has = icmp ne i64 %h, 0
  br i1 %has, label %give, label %others
others:
  %rhp = call ptr @rg_rec_remote(i64 %s)
  %rh = load atomic i64, ptr %rhp monotonic, align 8
  %given = icmp ne i64 %rh, 0
  br i1 %given, label %back, label %unheld
back:
  call void @rg_remote_take(i64 %s)
  br label %entry2
entry2:
  %h2 = call i64 @rg_region_take(i64 %s, i64 %c)
  %has2 = icmp ne i64 %h2, 0
  br i1 %has2, label %give, label %unheld
unheld:
  %hp = call ptr @rg_rec_held(i64 %s)
  call void @rg_word_add(ptr %hp, i64 %size)
  %g = call i64 @rg_given_take(i64 %s, i64 %c)
  %hasg = icmp ne i64 %g, 0
  br i1 %hasg, label %give, label %bump
bump:
  %bpp = call ptr @rg_rec_bump(i64 %s)
  %epp = call ptr @rg_rec_bump_end(i64 %s)
  %b = load i64, ptr %bpp, align 8
  %e = load i64, ptr %epp, align 8
  %nb = add i64 %b, %size
  %fits = icmp ule i64 %nb, %e
  br i1 %fits, label %cut, label %grow
grow:
  call void @rg_large_grow(i64 %s, i64 %size)
  br label %bump
cut:
  store i64 %nb, ptr %bpp, align 8
  br label %give
give:
  %r = phi i64 [ %h, %entry ], [ %h2, %entry2 ], [ %g, %unheld ], [ %b, %cut ]
  %owner = shl i64 %s, 16
  %hdr = or i64 %c, %owner
  %w0 = call ptr @rg_word(i64 %r, i64 0)
  store i64 %hdr, ptr %w0, align 8
  %u = add i64 %r, 8
  ret i64 %u
}

; The chunk of the slot has no room for `size` bytes: a new chunk from the PAL, joined to the
; old one when it is next to it.
define internal void @rg_large_grow(i64 %s, i64 %size) {
entry:
  %bpp = call ptr @rg_rec_bump(i64 %s)
  %epp = call ptr @rg_rec_bump_end(i64 %s)
  %b = load i64, ptr %bpp, align 8
  %e = load i64, ptr %epp, align 8
  %big = icmp ugt i64 %size, 1048576
  %want = select i1 %big, i64 %size, i64 1048576
  %chunk = call i64 @__rg_pal_alloc_chunk(i64 %want)
  %none = icmp eq i64 %chunk, 0
  br i1 %none, label %oom, label %got
oom:
  call void @rg_fatal(ptr @rg_msg_oom, i64 13)
  unreachable
got:
  %chunk_end = add i64 %chunk, %want
  %contig = icmp eq i64 %chunk, %e
  %nstart = select i1 %contig, i64 %b, i64 %chunk
  store i64 %nstart, ptr %bpp, align 8
  store i64 %chunk_end, ptr %epp, align 8
  ret void
}

; alloc (n): the address of n usable bytes, 8-aligned; not zeroed.
define i64 @rg_alloc(i64 %n) {
entry:
  %c = call i64 @rg_class(i64 %n)
  %s = call i64 @rg_slot()
  %lp = call ptr @rg_rec_period_left(i64 %s)
  %l = load i64, ptr %lp, align 8
  %l1 = sub i64 %l, %n
  store i64 %l1, ptr %lp, align 8
  %over = icmp slt i64 %l1, 0
  br i1 %over, label %period, label %take, !prof !0
period:
  %rp = tail call i64 @rg_period_over(i64 %s, i64 %n)
  ret i64 %rp
take:
  %is_small = icmp ule i64 %c, 17
  br i1 %is_small, label %small, label %large
small:
  %rs = tail call i64 @rg_small_take(i64 %s, i64 %c)
  ret i64 %rs
large:
  %size = call i64 @rg_block_size(i64 %c)
  %rl = tail call i64 @rg_large_take(i64 %s, i64 %c, i64 %size)
  ret i64 %rl
}
!0 = !{!"branch_weights", i32 1, i32 1048576}

; The first small block a slot frees: its rings are made, then the block is freed.
define internal void @rg_free_first(i64 %p, i64 %s) noinline {
  %t = call i64 @rg_hot_table(i64 %s)
  call void @rg_free(i64 %p)
  ret void
}

; Small block blk leaves the ring of slot s: its run counts it as free. A block of another slot is
; marked and counted by one atomic step, the last thing this thread does to that run. A block of a
; closed run of this slot is marked; when no block of the run is live the run is a free region. A
; block of a run that was swept, or of the run being cut, goes to the list of its class: the last
; lived for a moment and is given again before new memory is cut, at an address of that same run.
; Why (FINDINGS E215, 1.1.68.145): a block of the run being cut that left the
; ring was counted by its run and waited for the last block of the run, which
; a structure that grows keeps live. Each put of a persistent map frees the old
; path, which the put before made in the run being cut: about 71 blocks of 48
; bytes at 40 000 keys, more than the ring holds, and the excess was cut anew
; at each put. A map of n keys took 330 bytes a key at 40 000 and 620 at
; 320 000; it takes 330 at both now. (When every block that left the ring went to the lists, the
; rounds of 20 000 records of tests/cases/perf/many_small_records_cost_the_same_in_each_round
; took four times those of 1 000: in a closed run the blocks are only marked.)
; Two threads that free the last two blocks of a run at one moment may each miss the block of the
; other, for the count of the owner is a plain store: the run is then found when the runs are next
; looked at (`rg_others_seen`).
define internal void @rg_small_evict(i64 %s, i64 %blk) noinline {
entry:
  %w0 = call ptr @rg_word(i64 %blk, i64 0)
  %hdr = load i64, ptr %w0, align 8
  %c = and i64 %hdr, 63
  %marked = or i64 %c, 256
  %run = and i64 %blk, -1048576
  %w13 = call ptr @rg_word(i64 %run, i64 13)
  %own = load i64, ptr %w13, align 8
  %mine = icmp eq i64 %own, %s
  br i1 %mine, label %count, label %foreign
foreign:
  store i64 %marked, ptr %w0, align 8
  %w12 = call ptr @rg_word(i64 %run, i64 12)
  %old = atomicrmw add ptr %w12, i64 1 seq_cst
  %size = call i64 @rg_block_size(i64 %c)
  %bp = call ptr @rg_rec_remote_bytes(i64 %own)
  %b = atomicrmw add ptr %bp, i64 %size seq_cst
  ret void
count:
  %w6 = call ptr @rg_word(i64 %run, i64 6)
  call void @rg_word_add(ptr %w6, i64 1)
  %w10 = call ptr @rg_word(i64 %run, i64 10)
  %mode = load i64, ptr %w10, align 8
  %closed = icmp eq i64 %mode, 0
  br i1 %closed, label %mark, label %list
mark:
  store i64 %marked, ptr %w0, align 8
  br label %look
list:
  call void @rg_block_listed(i64 %s, i64 %run, i64 %blk, i64 %c)
  %cutting = icmp eq i64 %mode, 3
  br i1 %cutting, label %out, label %look
look:
  %f = call i64 @rg_run_freed(i64 %run)
  %w5 = call ptr @rg_word(i64 %run, i64 5)
  %cut = load i64, ptr %w5, align 8
  %all = icmp eq i64 %f, %cut
  br i1 %all, label %empty, label %out
empty:
  tail call void @rg_run_emptied(i64 %s, i64 %run)
  ret void
out:
  ret void
}

; free (address from alloc). A large block is a free region of its slot, or goes
; to the remote list of its owner when another thread made it. A small block
; goes into the ring of its class, and the oldest leaves the ring when it is full.
define void @rg_free(i64 %p) {
entry:
  %blk0 = sub i64 %p, 8
  %bp0 = inttoptr i64 %blk0 to ptr
  %hdr = load i64, ptr %bp0, align 8
  %c = and i64 %hdr, 63
  %s = call i64 @rg_slot()
  %is_small = icmp ule i64 %c, 17
  br i1 %is_small, label %small, label %large
small:
  %htp = call ptr @rg_rec_hot(i64 %s)
  %ht = load i64, ptr %htp, align 8
  %hnotbl = icmp eq i64 %ht, 0
  br i1 %hnotbl, label %mktbl, label %ring
mktbl:
  tail call void @rg_free_first(i64 %p, i64 %s)
  ret void
ring:
  %c4 = sub i64 %c, 1
  %hoff = mul i64 %c4, 576
  %hbase = add i64 %ht, %hoff
  %hheadp = inttoptr i64 %hbase to ptr
  %hcntp = getelementptr inbounds i64, ptr %hheadp, i64 1
  %hhead = load i64, ptr %hheadp, align 8
  %hcnt = load i64, ptr %hcntp, align 8
  %hslot = add i64 %hhead, 8
  %hsp = getelementptr inbounds i64, ptr %hheadp, i64 %hslot
  %hnext0 = add i64 %hhead, 1
  %hnext = and i64 %hnext0, 63
  store i64 %hnext, ptr %hheadp, align 8
  %full = icmp eq i64 %hcnt, 64
  br i1 %full, label %evict, label %keep
keep:
  store i64 %blk0, ptr %hsp, align 8
  %hcnt1 = add i64 %hcnt, 1
  store i64 %hcnt1, ptr %hcntp, align 8
  ret void
evict:
  %blk = load i64, ptr %hsp, align 8
  store i64 %blk0, ptr %hsp, align 8
  tail call void @rg_small_evict(i64 %s, i64 %blk)
  ret void
large:
  %own = lshr i64 %hdr, 16
  %mine = icmp eq i64 %own, %s
  br i1 %mine, label %largemine, label %largeremote
largeremote:
  %size = call i64 @rg_block_size(i64 %c)
  tail call void @rg_remote_push(i64 %blk0, i64 %own, i64 %size)
  ret void
largemine:
  tail call void @rg_region_in(i64 %s, i64 %blk0, i64 %c)
  ret void
}

; The usable size of a block from alloc.
define i64 @rg_alloc_size(i64 %p) {
  %blk = sub i64 %p, 8
  %bp = inttoptr i64 %blk to ptr
  %hdr = load i64, ptr %bp, align 8
  %c = and i64 %hdr, 63
  %size = call i64 @rg_block_size(i64 %c)
  %u = sub i64 %size, 8
  ret i64 %u
}

; The bytes to ask for the block of a value that grows, whose content takes n bytes now after `head`
; bytes of its own: the smallest block with room for half as much content again, whole. Every value
; that grows (a text, a list, a buffer, a queue) asks here and has all the room of its block, so one
; that grows item by item is copied a number of times that is constant for each item, and its block is
; at most three times its content. The size of a block goes up by steps of up to twice, so a value that
; asked for twice its content itself had a block of up to four times it.
define i64 @rg_grown_size(i64 %n, i64 %head) {
  %half = lshr i64 %n, 1
  %more = add i64 %n, %half
  %want = add i64 %more, %head
  %c = call i64 @rg_class(i64 %want)
  %size = call i64 @rg_block_size(i64 %c)
  %u = sub i64 %size, 8
  ret i64 %u
}

; n bytes of content that lies in other blocks are written into the block asked for next, one with room
; for half as much again at least (`rg_grown_size`). The period of the slot is asked for the room that
; block adds, so the bytes of the content go back to it: a third of the block or more is asked for
; still, and each period ends. Who holds the other blocks, and so whether they are let go now, is not
; asked: a text joined to itself is lent and taken in one call, and no count of holders tells it from
; one that others keep. What the slot has asked in all (`rg_heap_asked`, the quota of a region) is the
; same.
define void @rg_content_moved(i64 %n) {
  %s = call i64 @rg_slot()
  %lp = call ptr @rg_rec_period_left(i64 %s)
  call void @rg_word_add(ptr %lp, i64 %n)
  %ep = call ptr @rg_rec_period_ends(i64 %s)
  call void @rg_word_add(ptr %ep, i64 %n)
  ret void
}

; Copy (overlapping regions too) and fill, for any target (no libc). They
; are "no-builtins" so LLVM does not turn their loops into memcpy calls.
; The copy goes from the last byte only when the end of the source lies in the
; destination, which one subtraction without sign says; every other copy goes
; from the first, many bytes at a time.
define void @rg_copy(i64 %dst, i64 %src, i64 %n) #0 {
entry:
  %d = inttoptr i64 %dst to ptr
  %s = inttoptr i64 %src to ptr
  %ahead = sub i64 %dst, %src
  %back = icmp ult i64 %ahead, %n
  br i1 %back, label %bloop, label %loop
bloop:
  %j = phi i64 [ %n, %entry ], [ %j1, %bbody ]
  %bmore = icmp sgt i64 %j, 0
  br i1 %bmore, label %bbody, label %done
bbody:
  %j1 = sub i64 %j, 1
  %bsp = getelementptr inbounds i8, ptr %s, i64 %j1
  %bdp = getelementptr inbounds i8, ptr %d, i64 %j1
  %bv = load i8, ptr %bsp, align 1
  store i8 %bv, ptr %bdp, align 1
  br label %bloop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %body ]
  %more = icmp slt i64 %i, %n
  br i1 %more, label %body, label %done
body:
  %sp = getelementptr inbounds i8, ptr %s, i64 %i
  %dp = getelementptr inbounds i8, ptr %d, i64 %i
  %v = load i8, ptr %sp, align 1
  store i8 %v, ptr %dp, align 1
  %i1 = add i64 %i, 1
  br label %loop
done:
  ret void
}

define void @rg_fill(i64 %dst, i8 %v, i64 %n) #0 {
entry:
  %d = inttoptr i64 %dst to ptr
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %body ]
  %more = icmp slt i64 %i, %n
  br i1 %more, label %body, label %done
body:
  %dp = getelementptr inbounds i8, ptr %d, i64 %i
  store i8 %v, ptr %dp, align 1
  %i1 = add i64 %i, 1
  br label %loop
done:
  ret void
}


attributes #0 = { "no-builtins" }
