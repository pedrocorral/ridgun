; ============================================================
; src/main/runtime/core/heap.ll
; The heap allocator (ADR-0013, ADR-0022). Blocks come in size classes: from
; 16 to 4 096 bytes a size at each power of two and one half way to the next
; (16, 24, 32, 48, 64, 96, ... 3 072, 4 096), above that the powers of two up
; to 2^47; each block starts with one word that holds its class, and the
; caller gets the address after it. A freed block goes to the free list of its
; class and is reused for the next request of that class. The memory they are cut from
; is taken from the system in stretches ("Regions", below).
; Memory a program has stopped using goes back to the system (FR-VM-005): at the end of a period of
; work of a thread in which it was not used, and when the thread has waited with nothing to do.
;
; The classes (ADR-0022): the number of a class is an index that grows with
; the size, not a logarithm.
;   0          not a block (a header word of 0 ends a run)
;   1 to 17    small: 16 24 32 48 64 96 128 192 256 384 512 768 1024 1536
;              2048 3072 4096. With j = class - 1 the size is
;              (16 + 8 * (j and 1)) << (j >> 1).
;   18 to 52   large: 2^13 to 2^47, the size is 1 << (class - 5): as far as an address of a program reaches.
; A request of n bytes needs n + 8 (the class word) and gets the smallest block
; that holds it. Every size is a multiple of 8: the address a program gets is
; the block plus 8, as it was with the powers of two.
; ============================================================

declare i64 @__rg_pal_alloc_chunk(i64)
declare i64 @__rg_pal_alloc_stretch(i64)
declare i64 @__rg_pal_give_back(i64, i64)
declare i64 @__rg_pal_page_unit()
declare i64 @__rg_pal_sparse(i64, i64)
declare void @rg_fatal(ptr, i64)
declare void @rg_fatal_count(ptr, i64, i64, ptr, i64) noreturn
@rg_msg_far = private constant [64 x i8] c" bytes or more asked for in one block: no address reaches so far"
declare i64 @llvm.ctlz.i64(i64, i1)
declare i64 @llvm.cttz.i64(i64, i1)
declare i64 @llvm.umin.i64(i64, i64)
declare i64 @llvm.umax.i64(i64, i64)

; One shard per thread, in its record (threads.ll): its own regions and free lists,
; so the allocator takes no lock. A block goes back to the shard that made it:
; a large block carries its shard in its class word (bits 16 and up), a small
; one in the header of its run. A large block freed by another thread is pushed on
; the REMOTE list of its shard (one atomic exchange), and the shard takes the
; whole list into its free regions when it would otherwise cut new memory, at the end of a period and
; when it has waited.
; Why a block goes home and does not join the lists of the thread that frees it: an
; agent that answers texts above 4 KiB makes them in its shard and the caller frees
; them. Kept by the caller, they would never come back to the agent, which would cut
; new memory for every answer, and a server would grow for as long as it runs.
; The words of a shard are words of the record of its thread, on a page of its own: threads that allocate at the same time must not write to the
; same line, or the allocator costs more than the work (four agents used five times the CPU of one). What others write there has lines of its own
; (threads.ll says which words), but for the two of a thread that waits, 480 and 488, written once a wait.
; The remote list of each shard: blocks of the shard freed by other threads,
; linked by their second word. Other threads only push (compare and exchange);
; the shard only takes the whole list (exchange with 0), so a block cannot be
; seen twice. The bytes a shard has handed out are counted (`rg_heap_asked`), changed only by its
; owner. A block names its shard by the slot of its thread.
declare i64 @rg_slot()
declare ptr @rg_rec_free(i64, i64)
declare ptr @rg_rec_remote(i64)
declare ptr @rg_rec_sizes(i64)
declare ptr @rg_rec_period_left(i64)
declare ptr @rg_rec_sbump(i64)
declare ptr @rg_rec_sbump_end(i64)
declare ptr @rg_rec_cur_run(i64)
declare ptr @rg_rec_runs_marked(i64)
declare ptr @rg_rec_bytes_cut(i64)
declare ptr @rg_rec_bytes_marked(i64)
declare ptr @rg_rec_held(i64)
declare i64 @llvm.usub.sat.i64(i64, i64)
declare ptr @rg_rec_units(i64)
declare ptr @rg_rec_oldest(i64)
declare ptr @rg_rec_newest(i64)
declare ptr @rg_rec_told(i64)
declare ptr @rg_rec_waited(i64)
declare ptr @rg_rec_period_ends(i64)
declare ptr @rg_rec_small_reserved(i64)
declare i1 @__rg_pal_has_pages()
declare ptr @rg_rec_hot(i64)
@rg_msg_oom = private constant [13 x i8] c"out of memory"

; heap init (start, end): the memory the program has before it asks for any is [start, end). The thread that
; calls it, the first one, holds its heap.
define void @rg_heap_init(i64 %start, i64 %end) {
  %me = call i64 @rg_slot()
  call void @rg_stretch_pieces(i64 %me, i64 %start, i64 %end)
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

; The size of a block of class c (1 to 52).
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
  %smalls = call i64 @rg_small_classes()
  %isl = icmp ugt i64 %c, %smalls
  %r = select i1 %isl, i64 %large, i64 %small
  ret i64 %r
}

; The size of a small block, read: a block freed or given from a list is added to what its run holds.
@rg_small_sizes = internal constant [18 x i32] [i32 0, i32 16, i32 24, i32 32, i32 48, i32 64, i32 96, i32 128, i32 192, i32 256, i32 384, i32 512, i32 768, i32 1024, i32 1536, i32 2048, i32 3072, i32 4096], align 64
define internal i64 @rg_small_size(i64 %c) alwaysinline {
  %p = getelementptr inbounds [18 x i32], ptr @rg_small_sizes, i64 0, i64 %c
  %v = load i32, ptr %p, align 4
  %r = zext i32 %v to i64
  ret i64 %r
}

; ── Regions ──────────────────────────────────────────────────
; A REGION is a part of the heap that can go back to the system whole (FR-VM-005): a large block, or a
; run of small blocks (1 MiB). Every region is a STRETCH: 2^k bytes at an address that is a multiple of
; 2^k, and its class is that of a block of its size, so a free run and a free block of 1 MiB are one thing.
; Memory comes from the system in stretches, and all else is cut from them:
; - A request is served by the smallest free stretch that holds it, cut in halves down to its size.
;   (FR-VM-005 point 9.)
; - The two halves of one stretch are at addresses that differ in one bit. When both are free they are at once the
;   stretch they were cut from.
;   The AGE of a free stretch is the last moment one of its bytes was in a block, said by the bytes the slot had asked for by
;   then; a half has the age of what was cut, and what is joined that of the younger half. Its UNIT is the size of the
;   largest block let go in it; a half has the unit of what was cut, or its own size where that is smaller.
;   A request smaller than the unit cuts a stretch only when the slot has asked, since its age, for as many bytes as
;   the unit: who let the block go may ask for it again, as a round that makes one large block does, and would then need
;   another as large. New memory costs the bytes of the request, so to wait costs at most what cutting too early would. Why the unit and not
;   the size: blocks of 1 MiB let go together are one stretch, and the next of 1 MiB would wait for the bytes of all.
;   Of one size, the youngest is given whole, for its bytes are the likeliest to be in the cache, and the oldest is cut.
; - A stretch that came from the system is joined with nothing beyond it: a region keeps its ORIGIN, the
;   class of the stretch it was cut from, and only below that is its other half memory of the slot.
; - New memory is of two kinds, and a stretch is of one. A run is written from its first byte to its last (but for the first
;   chunk of a slot, `rg_small_next_run`), and a block of 2 MiB
;   or more in most of its pages, so the system may give theirs in pages of any size, up to 2 MiB at once. A smaller
;   block shares such a page with others, and the end that none of them writes would be held with it: its pages come
;   as they are written. (The compiler reading its own sources held 731 MB in runs and blocks: with one kind the system
;   counted 764, with two 632, as with pages of 4 KiB alone, which took longer.) A region keeps its kind, and once held it
;   serves any request.
; Why not a list for each class that serves its class alone: when a program goes from one size to another,
; what it freed lies unused beside what it asks for (a compiler held 158 MB of free runs while it asked the
; system for blocks of 2 and 4 MB).
; The first word of a region says what it is. A run has class 0 there, since no block has it:
;   bits 0 to 5 its class, 6 the system gives its pages as they are written, 9 it is free and held, 10 to 15 its origin, 16 and up its slot
; The first word of a half is always read by these rules: a region begins there, or the memory is not held
; and reads as zero.
; A free region is HELD (the system counts its pages for the program) or not. The words of one that is held:
;   1 the next older and 2 the next younger of its size and unit, a ring: the slot knows the youngest, and the oldest is before it
;   3 the one free before it and 4 the one after, over all classes: the order in which they go back
;   5 its age: the bytes the slot had asked for when it was last in use; 6 its unit, a class
; Of one that is not held only a note is kept (`rg_note_put`): new memory, or memory given back.
; What a slot counts, in bytes: `held`, the regions the system counts for it, in use or free;
; what is free of them, a number for each unit. A run with one live block counts as in use whole: no part
; of it can go back.

; The two numbers of FR-VM-005. A slot always keeps one chunk, the least it asks the system for
; at once: less would be asked again by the next run. A thread that has waited 100 ms with no work
; gives back the rest: taking a page of 4 KiB again costs 1.6 microseconds (0.4 s for 1 GB), so one
; that gets work ten times a second or more never pays it, and one that is idle holds its peak a
; tenth of a second longer.
; (The classes of small blocks are the first; a run they are cut from is one region of 1 MiB, that of its class, and lies at a multiple of its size.
; From the class of the largest page on, 2 MiB, a region is of whole pages.)
define internal i64 @rg_small_classes() alwaysinline { ret i64 17 }
define internal i64 @rg_run_class() alwaysinline { ret i64 25 }
define internal i64 @rg_page_class() alwaysinline { ret i64 26 }
define internal i64 @rg_run_bytes() alwaysinline {
  %c = call i64 @rg_run_class()
  %n = call i64 @rg_block_size(i64 %c)
  ret i64 %n
}
; The run the small block at p lies in.
define internal i64 @rg_run_of(i64 %p) alwaysinline {
  %n = call i64 @rg_run_bytes()
  %m = sub i64 0, %n
  %r = and i64 %p, %m
  ret i64 %r
}
define internal i64 @rg_heap_chunk() alwaysinline {
  ret i64 4194304
}
define i64 @rg_heap_grace_ns() alwaysinline {
  ret i64 100000000
}

; ── Periods ──────────────────────────────────────────────────
; A PERIOD of a slot ends when it has asked for as many bytes as it held when the period began, or
; when its waits since then add up to the grace: long enough for every region in use to be used,
; whatever the size of the program, and no longer for a thread that gets a small piece of work now and
; then, whose bytes would take hours to reach a peak. What was free from the
; beginning of a period to its end is not needed and goes back (point 3). Two periods run at once, one
; half a period behind the other, so what is free stays at most one period and a half after its last use;
; with one, what was used just after a period began would stay for nearly two.
; What a period did not need is an AMOUNT, for the free memory of each unit ("Regions"): the least that was free at any moment
; of the period. A block taken lowers it where less is left free than that; a block let go does not change it, and a cut or a join only when
; the bytes come under another unit, which they do with what was not needed of them (`rg_unit_moved`). That many bytes go back, those free the
; longest first.
; Why not which stretches were free all the time: a round that takes and lets go 1 MiB cuts it from the stretch it lay in and
; joins it again, so that the whole stretch, 128 MB of it after a peak, is one just let go in each round, and none of it goes back
; for as long as the round goes on. An amount does not ask whose the bytes are.
; Why for each unit: a request smaller than the unit of a stretch waits before it cuts it, so the memory of one unit does not
; serve the requests of another. A round that takes a block of 32 MB and then as much in records has 32 MB free at every moment, first
; of the one and then of the other, and needs both: with one amount they went back and were taken again in every round.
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
  call void @rg_units_turn(i64 %s)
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

; A period of slot s ends and the next begins, with room for a request of n bytes. What others freed is unused memory
; like any other, so it is seen before the unused is counted and one chunk of it stays. The rings are emptied: a block waits there
; until 64 more of its class are freed, which of a class freed now and then is for ever, and it holds its run, most often one
; of another thread, which made it. With the rings left full, up to 64 runs of each class stay so for each thread, as far as a slot may hold: `||map` of
; texts over 4 processors goes from 45 to 80 MB in 51 200 rounds.
define internal void @rg_period_closes(i64 %s, i64 %n) {
  call void @rg_remote_take(i64 %s)
  call void @rg_rings_flush(i64 %s)
  call void @rg_others_seen(i64 %s)
  %over = call i64 @rg_heap_over(i64 %s)
  call void @rg_heap_trim(i64 %s, i64 %over, i1 true)
  call void @rg_period_begins(i64 %s, i64 %n)
  ret void
}

; The thread has waited ns nanoseconds and has work again. The waits of half a period, as its bytes
; are, are half the grace.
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
  call void @rg_period_closes(i64 %s, i64 0)
  br label %done
done:
  ret void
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

; A word says which lists hold something, bit c for class c, so the smallest stretch that holds a request is found with no walk.
define internal void @rg_size_noted(ptr %p, i64 %c) alwaysinline {
  %v = load i64, ptr %p, align 8
  %bit = shl i64 1, %c
  %v1 = or i64 %v, %bit
  store i64 %v1, ptr %p, align 8
  ret void
}
define internal void @rg_size_gone(ptr %p, i64 %c) alwaysinline {
  %v = load i64, ptr %p, align 8
  %bit = shl i64 1, %c
  %not = xor i64 %bit, -1
  %v1 = and i64 %v, %not
  store i64 %v1, ptr %p, align 8
  ret void
}

; The smallest class from k up whose list holds something; 64 when none does.
define internal i64 @rg_size_from(ptr %p, i64 %k) alwaysinline {
  %v = load i64, ptr %p, align 8
  %from = shl i64 -1, %k
  %up = and i64 %v, %from
  %c = call i64 @llvm.cttz.i64(i64 %up, i1 false)
  ret i64 %c
}

; ── The free stretches a slot holds ──────────────────────────
; Those of one size and one unit are a RING by age. The record says which sizes there are, and for each size a word says which
; units, so what a request may take is found with no walk: the youngest of each unit of its own size, and of a larger size
; the oldest of each unit, for when that one is too young all of its unit are. 35 rings for each of 35 sizes, 9 800 bytes, lie after
; the notes of the slot, then the 35 words and what is free of each unit; a program writes the pages of the sizes it uses.
; Why not one ring for each size: a block of 16 MiB just let go would hide, as the older, sixteen blocks of 1 MiB
; let go after it and joined, which a request of 1 MiB may cut at once.
define internal ptr @rg_ring(i64 %s, i64 %c, i64 %u) alwaysinline {
  %tp = call ptr @rg_rec_hot(i64 %s)
  %t = load i64, ptr %tp, align 8
  %row = mul i64 %c, 35
  %n = add i64 %row, %u
  %first = call i64 @rg_table_free()
  %w = sub i64 %n, 648
  %k = add i64 %w, %first
  %p = call ptr @rg_word(i64 %t, i64 %k)
  ret ptr %p
}
define internal ptr @rg_ring_units(i64 %s, i64 %c) alwaysinline {
  %tp = call ptr @rg_rec_hot(i64 %s)
  %t = load i64, ptr %tp, align 8
  %first = call i64 @rg_table_units()
  %w = sub i64 %c, 18
  %k = add i64 %w, %first
  %p = call ptr @rg_word(i64 %t, i64 %k)
  ret ptr %p
}

; Free stretch r of class c, whose word 6 says its unit, joins its ring by its age: the youngest there, or else after those older than it.
; A half of a stretch cut for a request is the oldest at the first look. One cut to go back in part may find older ones of its
; new unit, all of them passed by the same walk (`rg_heap_trim`).
define internal void @rg_ring_put(i64 %s, i64 %r, i64 %c, i1 %youngest) {
entry:
  %size = call i64 @rg_block_size(i64 %c)
  %w6 = call ptr @rg_word(i64 %r, i64 6)
  %u = load i64, ptr %w6, align 8
  %fp = call ptr @rg_unit_word(i64 %s, i64 %u, i64 0)
  call void @rg_word_add(ptr %fp, i64 %size)
  %lp = call ptr @rg_ring(i64 %s, i64 %c, i64 %u)
  %h = load i64, ptr %lp, align 8
  %w1 = call ptr @rg_word(i64 %r, i64 1)
  %w2 = call ptr @rg_word(i64 %r, i64 2)
  %none = icmp eq i64 %h, 0
  br i1 %none, label %alone, label %among
alone:
  store i64 %r, ptr %w1, align 8
  store i64 %r, ptr %w2, align 8
  store i64 %r, ptr %lp, align 8
  %us = call ptr @rg_ring_units(i64 %s, i64 %c)
  call void @rg_size_noted(ptr %us, i64 %u)
  %sp = call ptr @rg_rec_sizes(i64 %s)
  call void @rg_size_noted(ptr %sp, i64 %c)
  %np = call ptr @rg_rec_units(i64 %s)
  call void @rg_size_noted(ptr %np, i64 %u)
  ret void
among:
  br i1 %youngest, label %last, label %place
place:
  %w5 = call ptr @rg_word(i64 %r, i64 5)
  %age = load i64, ptr %w5, align 8
  br label %look
look:
  ; x: older than r, or the youngest while none is known to be
  %x = phi i64 [ %h, %place ], [ %y, %older ]
  %x2 = call ptr @rg_word(i64 %x, i64 2)
  %y = load i64, ptr %x2, align 8
  %y5 = call ptr @rg_word(i64 %y, i64 5)
  %ya = load i64, ptr %y5, align 8
  %is = icmp slt i64 %ya, %age
  br i1 %is, label %older, label %in
older:
  %end = icmp eq i64 %y, %h
  br i1 %end, label %last, label %look
last:
  store i64 %r, ptr %lp, align 8
  br label %in
in:
  %a = phi i64 [ %x, %look ], [ %h, %last ]
  %a2 = call ptr @rg_word(i64 %a, i64 2)
  %b = load i64, ptr %a2, align 8
  store i64 %a, ptr %w1, align 8
  store i64 %b, ptr %w2, align 8
  store i64 %r, ptr %a2, align 8
  %b1 = call ptr @rg_word(i64 %b, i64 1)
  store i64 %r, ptr %b1, align 8
  ret void
}

; Free stretch r of class c leaves its ring.
define internal void @rg_ring_out(i64 %s, i64 %r, i64 %c) {
entry:
  %size = call i64 @rg_block_size(i64 %c)
  %less = sub i64 0, %size
  %w6 = call ptr @rg_word(i64 %r, i64 6)
  %u = load i64, ptr %w6, align 8
  %fp = call ptr @rg_unit_word(i64 %s, i64 %u, i64 0)
  call void @rg_word_add(ptr %fp, i64 %less)
  %lp = call ptr @rg_ring(i64 %s, i64 %c, i64 %u)
  %w1 = call ptr @rg_word(i64 %r, i64 1)
  %n = load i64, ptr %w1, align 8
  %only = icmp eq i64 %n, %r
  br i1 %only, label %empty, label %among
empty:
  store i64 0, ptr %lp, align 8
  %us = call ptr @rg_ring_units(i64 %s, i64 %c)
  call void @rg_size_gone(ptr %us, i64 %u)
  %left = load i64, ptr %us, align 8
  %last = icmp eq i64 %left, 0
  br i1 %last, label %size0, label %done
size0:
  %sp = call ptr @rg_rec_sizes(i64 %s)
  call void @rg_size_gone(ptr %sp, i64 %c)
  ret void
among:
  %h = load i64, ptr %lp, align 8
  %w2 = call ptr @rg_word(i64 %r, i64 2)
  %b = load i64, ptr %w2, align 8
  %b1 = call ptr @rg_word(i64 %b, i64 1)
  store i64 %n, ptr %b1, align 8
  %n2 = call ptr @rg_word(i64 %n, i64 2)
  store i64 %b, ptr %n2, align 8
  %was = icmp eq i64 %h, %r
  %first = select i1 %was, i64 %n, i64 %h
  store i64 %first, ptr %lp, align 8
  ret void
done:
  ret void
}

; Region r, of class c, is free, and with its other half, while that is free too, the stretch
; both were cut from. That one is the youngest of the order and of its ring; its unit is the largest of the two. The unit r brings, u0, is c when a block of
; it was just let go, and the least, 18, when no block ever was: who takes nothing by turns there will not ask for it again, so any request may cut it at once. A half
; that is free has the same first word as r would have: the same class, origin, kind and slot. One held in part,
; or in use, has another there; one not held reads as zero.
define internal void @rg_region_in(i64 %s, i64 %r, i64 %c, i64 %u0) {
entry:
  %w0 = call ptr @rg_word(i64 %r, i64 0)
  %was = load i64, ptr %w0, align 8
  %keep = and i64 %was, 64576
  %own = shl i64 %s, 16
  %h0 = or i64 %keep, %own
  %h1 = or i64 %h0, 512
  %o1 = lshr i64 %was, 10
  %origin = and i64 %o1, 63
  br label %half
half:
  %p = phi i64 [ %r, %entry ], [ %q, %join ]
  %k = phi i64 [ %c, %entry ], [ %k1, %join ]
  %u = phi i64 [ %u0, %entry ], [ %u1, %join ]
  %hdr = or i64 %h1, %k
  %below = icmp ult i64 %k, %origin
  br i1 %below, label %look, label %free
look:
  %size = call i64 @rg_block_size(i64 %k)
  %b = xor i64 %p, %size
  %bw = call ptr @rg_word(i64 %b, i64 0)
  %bh = load i64, ptr %bw, align 8
  %both = icmp eq i64 %bh, %hdr
  br i1 %both, label %join, label %free
join:
  %b6 = call ptr @rg_word(i64 %b, i64 6)
  %ub = load i64, ptr %b6, align 8
  %u1 = call i64 @llvm.umax.i64(i64 %u, i64 %ub)
  call void @rg_ring_out(i64 %s, i64 %b, i64 %k)
  call void @rg_order_out(i64 %s, i64 %b)
  %less = call i64 @llvm.umin.i64(i64 %u, i64 %ub)
  call void @rg_unit_moved(i64 %s, i64 %less, i64 %u1)
  %q = call i64 @llvm.umin.i64(i64 %p, i64 %b)
  %k1 = add i64 %k, 1
  br label %half
free:
  %p0 = call ptr @rg_word(i64 %p, i64 0)
  store i64 %hdr, ptr %p0, align 8
  %age = call i64 @rg_heap_asked(i64 %s)
  %p5 = call ptr @rg_word(i64 %p, i64 5)
  store i64 %age, ptr %p5, align 8
  %p6 = call ptr @rg_word(i64 %p, i64 6)
  store i64 %u, ptr %p6, align 8
  call void @rg_ring_put(i64 %s, i64 %p, i64 %k, i1 true)
  %np = call ptr @rg_rec_newest(i64 %s)
  %n = load i64, ptr %np, align 8
  call void @rg_order_put(i64 %s, i64 %p, i64 %n, i64 0)
  ret void
}

; Region r stands in the order between o, the older, and y, the younger; 0: it is the oldest, or the youngest.
define internal void @rg_order_put(i64 %s, i64 %r, i64 %o, i64 %y) {
  %w3 = call ptr @rg_word(i64 %r, i64 3)
  store i64 %o, ptr %w3, align 8
  %w4 = call ptr @rg_word(i64 %r, i64 4)
  store i64 %y, ptr %w4, align 8
  call void @rg_order_mends(i64 %s, i64 %o, i64 %y, i64 %r, i64 %r)
  ret void
}

; Region r leaves the order.
define internal void @rg_order_out(i64 %s, i64 %r) {
  %w3 = call ptr @rg_word(i64 %r, i64 3)
  %o = load i64, ptr %w3, align 8
  %w4 = call ptr @rg_word(i64 %r, i64 4)
  %y = load i64, ptr %w4, align 8
  call void @rg_order_mends(i64 %s, i64 %o, i64 %y, i64 %y, i64 %o)
  ret void
}

; The one older than a place of the order names `next` as the one after it, and the one newer names `before`.
define internal void @rg_order_mends(i64 %s, i64 %o, i64 %y, i64 %next, i64 %before) {
  %op = call ptr @rg_rec_oldest(i64 %s)
  %yp = call ptr @rg_rec_newest(i64 %s)
  %o4 = call ptr @rg_word(i64 %o, i64 4)
  %y3 = call ptr @rg_word(i64 %y, i64 3)
  %oz = icmp eq i64 %o, 0
  %yz = icmp eq i64 %y, 0
  %oto = select i1 %oz, ptr %op, ptr %o4
  store i64 %next, ptr %oto, align 8
  %yto = select i1 %yz, ptr %yp, ptr %y3
  store i64 %before, ptr %yto, align 8
  ret void
}


; ── What is free of each unit, and what of it was not needed ──
; Three numbers for each unit u, in bytes: 0 what is free now, 1 the least that was free since the older period began,
; 2 the same for the younger. The older period began before the younger, so it had the least the younger had, or less: 1 is never more than 2, nor 2 than 0,
; and one look at 2 says whether anything changes. In a round that takes what it let go nothing does.
; A word of the record says which units have a number that is not 0, bit u for unit u: a program uses few, so the end of a period
; reads those and not all 35.
define internal ptr @rg_unit_word(i64 %s, i64 %u, i64 %k) alwaysinline {
  %tp = call ptr @rg_rec_hot(i64 %s)
  %t = load i64, ptr %tp, align 8
  %first = call i64 @rg_table_amounts()
  %row = mul i64 %k, 35
  %w = sub i64 %u, 18
  %n = add i64 %row, %w
  %n1 = add i64 %n, %first
  %p = call ptr @rg_word(i64 %t, i64 %n1)
  ret ptr %p
}

; Memory of unit u was taken, or went back: what is free of it now is the most that either period did not need.
define internal void @rg_unit_least(i64 %s, i64 %u) alwaysinline {
entry:
  %fp = call ptr @rg_unit_word(i64 %s, i64 %u, i64 0)
  %f = load i64, ptr %fp, align 8
  %yp = call ptr @rg_unit_word(i64 %s, i64 %u, i64 2)
  %y = load i64, ptr %yp, align 8
  %less = icmp ugt i64 %y, %f
  br i1 %less, label %lower, label %done
lower:
  store i64 %f, ptr %yp, align 8
  %op = call ptr @rg_unit_word(i64 %s, i64 %u, i64 1)
  %o = load i64, ptr %op, align 8
  %o1 = call i64 @llvm.umin.i64(i64 %o, i64 %f)
  store i64 %o1, ptr %op, align 8
  br label %done
done:
  ret void
}

; Free bytes that were of unit u are of unit v from now on, by a cut or by a join. What the periods did not need of u and is no longer
; there went with them: so a stretch cut and joined at each turn stays what a period did not need.
define internal void @rg_unit_moved(i64 %s, i64 %u, i64 %v) alwaysinline {
entry:
  %same = icmp eq i64 %u, %v
  br i1 %same, label %done, label %look
look:
  %fp = call ptr @rg_unit_word(i64 %s, i64 %u, i64 0)
  %f = load i64, ptr %fp, align 8
  %yp = call ptr @rg_unit_word(i64 %s, i64 %u, i64 2)
  %y = load i64, ptr %yp, align 8
  %less = icmp ugt i64 %y, %f
  br i1 %less, label %move, label %done
move:
  store i64 %f, ptr %yp, align 8
  %ye = sub i64 %y, %f
  %vy = call ptr @rg_unit_word(i64 %s, i64 %v, i64 2)
  call void @rg_word_add(ptr %vy, i64 %ye)
  %op = call ptr @rg_unit_word(i64 %s, i64 %u, i64 1)
  %o = load i64, ptr %op, align 8
  %oe = call i64 @llvm.usub.sat.i64(i64 %o, i64 %f)
  %o1 = sub i64 %o, %oe
  store i64 %o1, ptr %op, align 8
  %vo = call ptr @rg_unit_word(i64 %s, i64 %v, i64 1)
  call void @rg_word_add(ptr %vo, i64 %oe)
  br label %done
done:
  ret void
}

; n bytes of unit u are to go back: neither period counts them any more.
define internal void @rg_unit_goes(i64 %s, i64 %u, i64 %n) {
  %op = call ptr @rg_unit_word(i64 %s, i64 %u, i64 1)
  %o = load i64, ptr %op, align 8
  %o1 = call i64 @llvm.usub.sat.i64(i64 %o, i64 %n)
  store i64 %o1, ptr %op, align 8
  %yp = call ptr @rg_unit_word(i64 %s, i64 %u, i64 2)
  %y = load i64, ptr %yp, align 8
  %y1 = call i64 @llvm.usub.sat.i64(i64 %y, i64 %n)
  store i64 %y1, ptr %yp, align 8
  ret void
}

; The bytes slot s has free, of all units. Added up when it is asked, at the end of a period and after a wait: no block taken or let go asks it.
define internal i64 @rg_heap_unused(i64 %s) {
entry:
  %np = call ptr @rg_rec_units(i64 %s)
  %all = load i64, ptr %np, align 8
  br label %loop
loop:
  %left = phi i64 [ %all, %entry ], [ %left1, %unit ]
  %sum = phi i64 [ 0, %entry ], [ %sum1, %unit ]
  %none = icmp eq i64 %left, 0
  br i1 %none, label %done, label %unit
unit:
  %u = call i64 @llvm.cttz.i64(i64 %left, i1 true)
  %less = sub i64 %left, 1
  %left1 = and i64 %left, %less
  %fp = call ptr @rg_unit_word(i64 %s, i64 %u, i64 0)
  %f = load i64, ptr %fp, align 8
  %sum1 = add i64 %sum, %f
  br label %loop
done:
  ret i64 %sum
}

; A period begins: the younger is now the older, and of the new one the least so far is what is free. A unit with nothing left in the three is out.
define internal void @rg_units_turn(i64 %s) {
entry:
  %np = call ptr @rg_rec_units(i64 %s)
  %all = load i64, ptr %np, align 8
  br label %loop
loop:
  %left = phi i64 [ %all, %entry ], [ %left1, %unit ], [ %left1, %out ]
  %none = icmp eq i64 %left, 0
  br i1 %none, label %done, label %unit
unit:
  %u = call i64 @llvm.cttz.i64(i64 %left, i1 true)
  %less = sub i64 %left, 1
  %left1 = and i64 %left, %less
  %fp = call ptr @rg_unit_word(i64 %s, i64 %u, i64 0)
  %f = load i64, ptr %fp, align 8
  %op = call ptr @rg_unit_word(i64 %s, i64 %u, i64 1)
  %yp = call ptr @rg_unit_word(i64 %s, i64 %u, i64 2)
  %y = load i64, ptr %yp, align 8
  store i64 %y, ptr %op, align 8
  store i64 %f, ptr %yp, align 8
  %any = or i64 %y, %f
  %zero = icmp eq i64 %any, 0
  br i1 %zero, label %out, label %loop
out:
  call void @rg_size_gone(ptr %np, i64 %u)
  br label %loop
done:
  ret void
}

; Region r of class c is held and no longer free.
define internal void @rg_region_out(i64 %s, i64 %r, i64 %c) {
  call void @rg_ring_out(i64 %s, i64 %r, i64 %c)
  %w0 = call ptr @rg_word(i64 %r, i64 0)
  %hdr = load i64, ptr %w0, align 8
  %plain = and i64 %hdr, -513
  store i64 %plain, ptr %w0, align 8
  call void @rg_order_out(i64 %s, i64 %r)
  ret void
}

; Free region r of class c is cut in two: r is its first half, and the other has been free as long, so it
; stands just before r in the order. Each has the unit of r, or its own size where that is smaller. Cut for a request
; they are the oldest of their rings: it may cut r and might not cut what is there, or it would have; and whoever has asked enough
; for the unit of r since its age has asked enough for a smaller unit, so what was refused is younger.
define internal void @rg_region_halved(i64 %s, i64 %r, i64 %c) {
  %w0 = call ptr @rg_word(i64 %r, i64 0)
  %hdr = load i64, ptr %w0, align 8
  call void @rg_ring_out(i64 %s, i64 %r, i64 %c)
  %c1 = sub i64 %c, 1
  %hdr1 = sub i64 %hdr, 1
  %half = call i64 @rg_block_size(i64 %c1)
  %u = add i64 %r, %half
  %w5 = call ptr @rg_word(i64 %r, i64 5)
  %age = load i64, ptr %w5, align 8
  %w6 = call ptr @rg_word(i64 %r, i64 6)
  %unit = load i64, ptr %w6, align 8
  %unit1 = call i64 @llvm.umin.i64(i64 %unit, i64 %c1)
  store i64 %hdr1, ptr %w0, align 8
  store i64 %unit1, ptr %w6, align 8
  %u0 = call ptr @rg_word(i64 %u, i64 0)
  store i64 %hdr1, ptr %u0, align 8
  %u5 = call ptr @rg_word(i64 %u, i64 5)
  store i64 %age, ptr %u5, align 8
  %u6 = call ptr @rg_word(i64 %u, i64 6)
  store i64 %unit1, ptr %u6, align 8
  call void @rg_ring_put(i64 %s, i64 %u, i64 %c1, i1 false)
  call void @rg_ring_put(i64 %s, i64 %r, i64 %c1, i1 false)
  %w3 = call ptr @rg_word(i64 %r, i64 3)
  %o = load i64, ptr %w3, align 8
  call void @rg_order_put(i64 %s, i64 %u, i64 %o, i64 %r)
  call void @rg_unit_moved(i64 %s, i64 %unit, i64 %unit1)
  ret void
}

; The youngest free stretch of class c, which has some.
define internal i64 @rg_region_youngest(i64 %s, i64 %c) {
entry:
  %us = call ptr @rg_ring_units(i64 %s, i64 %c)
  %all = load i64, ptr %us, align 8
  br label %loop
loop:
  %left = phi i64 [ %all, %entry ], [ %left1, %one ]
  %best = phi i64 [ 0, %entry ], [ %best1, %one ]
  %age = phi i64 [ -1, %entry ], [ %age1, %one ]
  %none = icmp eq i64 %left, 0
  br i1 %none, label %done, label %one
one:
  %u = call i64 @llvm.cttz.i64(i64 %left, i1 true)
  %less = sub i64 %left, 1
  %left1 = and i64 %left, %less
  %lp = call ptr @rg_ring(i64 %s, i64 %c, i64 %u)
  %r = load i64, ptr %lp, align 8
  %w5 = call ptr @rg_word(i64 %r, i64 5)
  %a = load i64, ptr %w5, align 8
  %younger = icmp sgt i64 %a, %age
  %best1 = select i1 %younger, i64 %r, i64 %best
  %age1 = select i1 %younger, i64 %a, i64 %age
  br label %loop
done:
  ret i64 %best
}

; A free stretch of class c, over k, that a request of class k may cut; 0 when there is none. One of a unit the
; request fills may be cut at once. One of a larger unit waits until the slot has asked, since its age, for as many bytes as the unit.
define internal i64 @rg_region_cuttable(i64 %s, i64 %c, i64 %k) {
entry:
  %asked = call i64 @rg_heap_asked(i64 %s)
  %us = call ptr @rg_ring_units(i64 %s, i64 %c)
  %all = load i64, ptr %us, align 8
  br label %loop
loop:
  %left = phi i64 [ %all, %entry ], [ %left1, %one ]
  %none = icmp eq i64 %left, 0
  br i1 %none, label %no, label %one
one:
  %u = call i64 @llvm.cttz.i64(i64 %left, i1 true)
  %less = sub i64 %left, 1
  %left1 = and i64 %left, %less
  %lp = call ptr @rg_ring(i64 %s, i64 %c, i64 %u)
  %y = load i64, ptr %lp, align 8
  %y2 = call ptr @rg_word(i64 %y, i64 2)
  %r = load i64, ptr %y2, align 8
  %w5 = call ptr @rg_word(i64 %r, i64 5)
  %age = load i64, ptr %w5, align 8
  %since = sub i64 %asked, %age
  %size = call i64 @rg_block_size(i64 %u)
  %fills = icmp ule i64 %u, %k
  %waited = icmp sge i64 %since, %size
  %may = or i1 %fills, %waited
  br i1 %may, label %yes, label %loop
yes:
  ret i64 %r
no:
  ret i64 0
}

; A region of class k the slot holds: the youngest free one of that class, or the first part of one of the smallest
; class above it that has one to cut; 0 when there is none. The classes are looked at from k up, and the halves of a cut are the oldest of
; their rings because of that order. A size has no unit above its own, so before the system is asked at most 630 rings are
; looked at, one head each: 35 sizes, with 1 to 35 units. A program of three sizes has six at the most.
define internal i64 @rg_region_take(i64 %s, i64 %k) {
entry:
  %sp = call ptr @rg_rec_sizes(i64 %s)
  br label %from
from:
  %k1 = phi i64 [ %k, %entry ], [ %c1, %above ]
  %c = call i64 @rg_size_from(ptr %sp, i64 %k1)
  %none = icmp eq i64 %c, 64
  br i1 %none, label %no, label %look
look:
  %same = icmp eq i64 %c, %k
  br i1 %same, label %whole, label %above
whole:
  %y = call i64 @rg_region_youngest(i64 %s, i64 %k)
  br label %got
above:
  %r = call i64 @rg_region_cuttable(i64 %s, i64 %c, i64 %k)
  %c1 = add i64 %c, 1
  %waits = icmp eq i64 %r, 0
  br i1 %waits, label %from, label %halve
halve:
  %d = phi i64 [ %c, %above ], [ %d1, %halve ]
  call void @rg_region_halved(i64 %s, i64 %r, i64 %d)
  %d1 = sub i64 %d, 1
  %fits = icmp eq i64 %d1, %k
  br i1 %fits, label %got, label %halve
got:
  %g = phi i64 [ %y, %whole ], [ %r, %halve ]
  %g6 = call ptr @rg_word(i64 %g, i64 6)
  %u = load i64, ptr %g6, align 8
  call void @rg_region_out(i64 %s, i64 %g, i64 %k)
  call void @rg_unit_least(i64 %s, i64 %u)
  ret i64 %g
no:
  ret i64 0
}

; The same, and when no free stretch may serve it, what others freed is seen and it is asked again.
define internal i64 @rg_region_held(i64 %s, i64 %k) {
entry:
  %r = call i64 @rg_region_take(i64 %s, i64 %k)
  %has = icmp ne i64 %r, 0
  br i1 %has, label %got, label %gather
got:
  ret i64 %r
gather:
  call void @rg_remote_take(i64 %s)
  call void @rg_others_seen(i64 %s)
  %g = call i64 @rg_region_take(i64 %s, i64 %k)
  ret i64 %g
}

; A region of class k the slot did not hold, cut from memory given back or from new memory; it holds it now. `little`: in pages as they are written, for one of
; which a part may never be. That is a kind of memory (64) where the system has pages; where it has none all memory is of one kind,
; so none is left out for the other.
; A page of the largest size, 2 MiB (class 26), comes whole at the first word written in it. So of memory in pages of any size what is taken is such a
; page or more, and what of it was not asked for is free memory the slot holds, like any other: taken alone, a run of 1 MiB
; made the system count 2 for it, and a slot held 1 MiB more than it knew. A part smaller than that page is noted only where the rest of its
; page was in use when it went back; the system gives that one in pages of 4 KiB.
define internal i64 @rg_region_fresh(i64 %s, i64 %k, i1 %little) noinline {
entry:
  %pages = call i1 @__rg_pal_has_pages()
  %written = and i1 %little, %pages
  %kind = select i1 %written, i64 64, i64 0
  %any = xor i1 %pages, %written
  %k56 = or i64 %kind, 56
  %sp = call ptr @rg_note_word(i64 %s, i64 %k56)
  %least = call i64 @rg_size_from(ptr %sp, i64 %k)
  %pc = call i64 @rg_page_class()
  %page = icmp uge i64 %least, %pc
  %whole = and i1 %any, %page
  %kp = call i64 @llvm.umax.i64(i64 %k, i64 %pc)
  %t = select i1 %whole, i64 %kp, i64 %k
  %n0 = call i64 @rg_note_take(i64 %s, i64 %t, i64 %kind)
  %has = icmp ne i64 %n0, 0
  br i1 %has, label %got, label %ask
ask:
  call void @rg_stretch_new(i64 %s, i64 %t, i64 %kind)
  %n1 = call i64 @rg_note_take(i64 %s, i64 %t, i64 %kind)
  br label %got
got:
  %n = phi i64 [ %n0, %entry ], [ %n1, %ask ]
  %r = and i64 %n, -4096
  %origin = and i64 %n, 63
  %o10 = shl i64 %origin, 10
  %own = shl i64 %s, 16
  %h0 = or i64 %kind, %own
  %marks = or i64 %h0, %o10
  %size = call i64 @rg_block_size(i64 %t)
  %hp = call ptr @rg_rec_held(i64 %s)
  call void @rg_word_add(ptr %hp, i64 %size)
  br label %fit
fit:
  %d = phi i64 [ %t, %got ], [ %d1, %halve ]
  ; written before its other half is free, which looks here
  %hdr = or i64 %marks, %d
  %w0 = call ptr @rg_word(i64 %r, i64 0)
  store i64 %hdr, ptr %w0, align 8
  %fits = icmp eq i64 %d, %k
  br i1 %fits, label %give, label %halve
halve:
  %d1 = sub i64 %d, 1
  %half = call i64 @rg_block_size(i64 %d1)
  %u = add i64 %r, %half
  %u0 = call ptr @rg_word(i64 %u, i64 0)
  %hdru = or i64 %marks, %d1
  store i64 %hdru, ptr %u0, align 8
  call void @rg_region_in(i64 %s, i64 %u, i64 %d1, i64 18)
  br label %fit
give:
  ret i64 %r
}

; What is free above the chunk a slot keeps, in bytes. That chunk is four runs, and the one the slot cuts from is the first of
; them: it is held whole, most of it with no live block after a peak, and counted beside a chunk it would be a fifth.
define internal i64 @rg_heap_over(i64 %s) {
  %u = call i64 @rg_heap_unused(i64 %s)
  %cp = call ptr @rg_rec_cur_run(i64 %s)
  %run = load i64, ptr %cp, align 8
  %cuts = icmp ne i64 %run, 0
  %size = call i64 @rg_run_bytes()
  %has = select i1 %cuts, i64 %size, i64 0
  %chunk = call i64 @rg_heap_chunk()
  %keep = sub i64 %chunk, %has
  %over = call i64 @llvm.usub.sat.i64(i64 %u, i64 %keep)
  ret i64 %over
}

; Free memory goes back to the system, that free the longest first, `most` bytes of it at the most; with `period`, no more of each unit than
; that period did not need. Of a stretch larger than what is to go a part goes. The order is read once, from the oldest on, and one whose
; unit has nothing to give is passed by. That is three words read for each 8 KiB of free memory at the most, and a period has asked for half of
; what the slot holds, so for each byte asked the work is bounded. Where there are no pages to give back nothing is cut.
define internal void @rg_heap_trim(i64 %s, i64 %most, i1 %period) {
entry:
  %pages = call i1 @__rg_pal_has_pages()
  br i1 %pages, label %start, label %done
start:
  %op = call ptr @rg_rec_oldest(i64 %s)
  %r0 = load i64, ptr %op, align 8
  br label %loop
loop:
  %r = phi i64 [ %r0, %start ], [ %y, %one ], [ %y, %part ]
  %left = phi i64 [ %most, %start ], [ %left, %one ], [ %left1, %part ]
  %end = icmp eq i64 %r, 0
  %gone = icmp eq i64 %left, 0
  %stop = or i1 %end, %gone
  br i1 %stop, label %done, label %one
one:
  %w4 = call ptr @rg_word(i64 %r, i64 4)
  %y = load i64, ptr %w4, align 8
  %w6 = call ptr @rg_word(i64 %r, i64 6)
  %u = load i64, ptr %w6, align 8
  %w0 = call ptr @rg_word(i64 %r, i64 0)
  %hdr = load i64, ptr %w0, align 8
  %c = and i64 %hdr, 63
  %size = call i64 @rg_block_size(i64 %c)
  %np = call ptr @rg_unit_word(i64 %s, i64 %u, i64 1)
  %least = load i64, ptr %np, align 8
  %own = select i1 %period, i64 %least, i64 %size
  %m0 = call i64 @llvm.umin.i64(i64 %own, i64 %size)
  %n = call i64 @llvm.umin.i64(i64 %m0, i64 %left)
  %none = icmp eq i64 %n, 0
  br i1 %none, label %loop, label %part
part:
  %left1 = sub i64 %left, %n
  call void @rg_unit_goes(i64 %s, i64 %u, i64 %n)
  %went = call i1 @rg_region_part(i64 %s, i64 %r, i64 %n)
  br i1 %went, label %loop, label %done
done:
  ret void
}

; n bytes of free stretch r go back, all of it or less; whether the system took them. Both are sums of 8 KiB, the least a stretch has, so the
; halves come to one that goes whole. The first half stays as long as it may, for a request takes that one first (`rg_region_take`), and its
; pages would be asked for again.
define internal i1 @rg_region_part(i64 %s, i64 %r0, i64 %n0) {
entry:
  br label %loop
loop:
  %r = phi i64 [ %r0, %entry ], [ %u, %halve ], [ %r, %rest ]
  %n = phi i64 [ %n0, %entry ], [ %n, %halve ], [ %n1, %rest ]
  %w0 = call ptr @rg_word(i64 %r, i64 0)
  %hdr = load i64, ptr %w0, align 8
  %c = and i64 %hdr, 63
  %size = call i64 @rg_block_size(i64 %c)
  %all = icmp eq i64 %size, %n
  br i1 %all, label %whole, label %halve
whole:
  %x = call i1 @rg_region_back(i64 %s, i64 %r)
  ret i1 %x
halve:
  call void @rg_region_halved(i64 %s, i64 %r, i64 %c)
  %half = lshr i64 %size, 1
  %u = add i64 %r, %half
  %more = icmp ugt i64 %n, %half
  br i1 %more, label %second, label %loop
second:
  %went = call i1 @rg_region_back(i64 %s, i64 %u)
  br i1 %went, label %rest, label %no
rest:
  %n1 = sub i64 %n, %half
  br label %loop
no:
  ret i1 false
}

; Free stretch r goes back whole, with one call of the system; whether it took it. What it refuses (memory locked in place) is free
; as if just let go, joined again with its other half.
define internal i1 @rg_region_back(i64 %s, i64 %r) {
entry:
  %w0 = call ptr @rg_word(i64 %r, i64 0)
  %hdr = load i64, ptr %w0, align 8
  %c = and i64 %hdr, 63
  %w6 = call ptr @rg_word(i64 %r, i64 6)
  %u = load i64, ptr %w6, align 8
  %o1 = lshr i64 %hdr, 10
  %o2 = and i64 %o1, 63
  %kind = and i64 %hdr, 64
  %origin = or i64 %o2, %kind
  %size = call i64 @rg_block_size(i64 %c)
  call void @rg_region_out(i64 %s, i64 %r, i64 %c)
  call void @rg_unit_least(i64 %s, i64 %u)
  %x = call i64 @__rg_pal_give_back(i64 %r, i64 %size)
  %went = icmp eq i64 %x, 0
  br i1 %went, label %gone, label %stays
gone:
  %hp = call ptr @rg_rec_held(i64 %s)
  %less = sub i64 0, %size
  call void @rg_word_add(ptr %hp, i64 %less)
  call void @rg_note_put(i64 %s, i64 %c, i64 %r, i64 %origin)
  ret i1 true
stays:
  call void @rg_region_in(i64 %s, i64 %r, i64 %c, i64 %u)
  ret i1 false
}

; The memory the slot may use and does not hold: what the system gave and no block was cut from, and what went back
; to it. A word written there is a page the system counts, so what is known of it lies apart: a NOTE of two
; words for each stretch, its address with its origin and its kind (64) in the low bits, and the next note of its class and
; kind. The heads of the lists lie after the rings of the slot, those of the second kind 64 words on, then the notes not in use, and the place of the next new
; one and the end of the notes there is room for (at first in the same table, then in pieces of 64 KiB), and the word that
; says which lists hold something.
define internal ptr @rg_note_word(i64 %s, i64 %k) {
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
  %first = call i64 @rg_table_notes()
  %k1 = add i64 %k, %first
  %p = call ptr @rg_word(i64 %t, i64 %k1)
  ret ptr %p
}

; A note not in use.
define internal i64 @rg_note_free(i64 %s) {
entry:
  %fp = call ptr @rg_note_word(i64 %s, i64 53)
  %f = load i64, ptr %fp, align 8
  %none = icmp eq i64 %f, 0
  br i1 %none, label %new, label %used
used:
  %f1 = call ptr @rg_word(i64 %f, i64 1)
  %next = load i64, ptr %f1, align 8
  store i64 %next, ptr %fp, align 8
  ret i64 %f
new:
  %np = call ptr @rg_note_word(i64 %s, i64 54)
  %ep = call ptr @rg_note_word(i64 %s, i64 55)
  %n0 = load i64, ptr %np, align 8
  %e = load i64, ptr %ep, align 8
  %room = icmp ult i64 %n0, %e
  br i1 %room, label %cut, label %more
more:
  %m = call i64 @__rg_pal_alloc_chunk(i64 65536)
  %no = icmp eq i64 %m, 0
  br i1 %no, label %oom, label %got
oom:
  call void @rg_fatal(ptr @rg_msg_oom, i64 13)
  unreachable
got:
  %me = add i64 %m, 65536
  store i64 %me, ptr %ep, align 8
  br label %cut
cut:
  %n = phi i64 [ %n0, %new ], [ %m, %got ]
  %n1 = add i64 %n, 16
  store i64 %n1, ptr %np, align 8
  ret i64 %n
}

; Stretch r of class c, cut from one of the class `origin` says beside the kind, is memory the slot may use and does not hold.
define internal void @rg_note_put(i64 %s, i64 %c, i64 %r, i64 %origin) {
  %n = call i64 @rg_note_free(i64 %s)
  %what = or i64 %r, %origin
  %w0 = call ptr @rg_word(i64 %n, i64 0)
  store i64 %what, ptr %w0, align 8
  %kind = and i64 %origin, 64
  %k = or i64 %kind, %c
  %hp = call ptr @rg_note_word(i64 %s, i64 %k)
  %h = load i64, ptr %hp, align 8
  %w1 = call ptr @rg_word(i64 %n, i64 1)
  store i64 %h, ptr %w1, align 8
  store i64 %n, ptr %hp, align 8
  %k56 = or i64 %kind, 56
  %sp = call ptr @rg_note_word(i64 %s, i64 %k56)
  call void @rg_size_noted(ptr %sp, i64 %c)
  ret void
}

; A stretch of class k and of this kind the slot does not hold, its origin and its kind in the low bits: the last one noted, or the first part of the
; smallest above it; 0 when there is none.
define internal i64 @rg_note_take(i64 %s, i64 %k, i64 %kind) {
entry:
  %k56 = or i64 %kind, 56
  %sp = call ptr @rg_note_word(i64 %s, i64 %k56)
  %c = call i64 @rg_size_from(ptr %sp, i64 %k)
  %none = icmp eq i64 %c, 64
  br i1 %none, label %no, label %look
look:
  %kc = or i64 %kind, %c
  %hp = call ptr @rg_note_word(i64 %s, i64 %kc)
  %n = load i64, ptr %hp, align 8
  br label %some
some:
  %w0 = call ptr @rg_word(i64 %n, i64 0)
  %what = load i64, ptr %w0, align 8
  %w1 = call ptr @rg_word(i64 %n, i64 1)
  %next = load i64, ptr %w1, align 8
  store i64 %next, ptr %hp, align 8
  %empty = icmp eq i64 %next, 0
  br i1 %empty, label %gone, label %unused
gone:
  call void @rg_size_gone(ptr %sp, i64 %c)
  br label %unused
unused:
  %fp = call ptr @rg_note_word(i64 %s, i64 53)
  %f = load i64, ptr %fp, align 8
  store i64 %f, ptr %w1, align 8
  store i64 %n, ptr %fp, align 8
  %r = and i64 %what, -4096
  %origin = and i64 %what, 127
  br label %fit
fit:
  %d = phi i64 [ %c, %unused ], [ %d1, %halve ]
  %fits = icmp eq i64 %d, %k
  br i1 %fits, label %got, label %halve
halve:
  %d1 = sub i64 %d, 1
  %half = call i64 @rg_block_size(i64 %d1)
  %u = add i64 %r, %half
  call void @rg_note_put(i64 %s, i64 %d1, i64 %u, i64 %origin)
  br label %fit
got:
  ret i64 %what
no:
  ret i64 0
}

; Memory [from, to) of the slot, noted as the largest stretches that lie in it. What is under 8 KiB at its ends is not used.
define internal void @rg_stretch_pieces(i64 %s, i64 %from, i64 %to) {
entry:
  %f0 = add i64 %from, 8191
  %f = and i64 %f0, -8192
  %t = and i64 %to, -8192
  br label %loop
loop:
  %a = phi i64 [ %f, %entry ], [ %a1, %piece ]
  %more = icmp ult i64 %a, %t
  br i1 %more, label %piece, label %done
piece:
  ; as large as its address allows and the memory left holds
  %left = sub i64 %t, %a
  %tz = call i64 @llvm.cttz.i64(i64 %a, i1 false)
  %lz = call i64 @llvm.ctlz.i64(i64 %left, i1 false)
  %log = sub i64 63, %lz
  %b = call i64 @llvm.umin.i64(i64 %tz, i64 %log)
  %c = add i64 %b, 5
  call void @rg_note_put(i64 %s, i64 %c, i64 %a, i64 %c)
  %size = call i64 @rg_block_size(i64 %c)
  %a1 = add i64 %a, %size
  br label %loop
done:
  ret void
}

; New memory of a kind for slot s: a stretch from the system that holds a region of class k. It is a quarter of what the slot
; holds, and a chunk at least, so a program that grows asks a number of times that is the logarithm of its
; size, and what it frees can be joined up to a quarter of its memory. It is addresses: the system counts a page
; when it is written. What the system refuses is asked at half the size, down to the request.
; Who asks says its kind (64: pages as they are written). Why not every stretch so: 1.6 microseconds for each 4 KB, for as
; long as a program grows.
define internal void @rg_stretch_new(i64 %s, i64 %k, i64 %kind) {
entry:
  %hp = call ptr @rg_rec_held(i64 %s)
  %h = load i64, ptr %hp, align 8
  %chunk = call i64 @rg_heap_chunk()
  %quarter = lshr i64 %h, 2
  %most = call i64 @llvm.umax.i64(i64 %quarter, i64 %chunk)
  %lz = call i64 @llvm.ctlz.i64(i64 %most, i1 false)
  %cq = sub i64 68, %lz
  %want = call i64 @llvm.umax.i64(i64 %cq, i64 %k)
  br label %ask
ask:
  %c = phi i64 [ %want, %entry ], [ %c1, %half ]
  %size = call i64 @rg_block_size(i64 %c)
  %m = call i64 @__rg_pal_alloc_stretch(i64 %size)
  %none = icmp eq i64 %m, 0
  br i1 %none, label %refused, label %got
refused:
  %least = icmp eq i64 %c, %k
  br i1 %least, label %oom, label %half
half:
  %c1 = sub i64 %c, 1
  br label %ask
oom:
  call void @rg_fatal(ptr @rg_msg_oom, i64 13)
  unreachable
got:
  %u0 = sub i64 %size, 1
  %u1 = add i64 %m, %u0
  %mask = sub i64 0, %size
  %a = and i64 %u1, %mask
  %marks = or i64 %c, %kind
  call void @rg_stretch_pieces(i64 %s, i64 %m, i64 %a)
  call void @rg_note_put(i64 %s, i64 %c, i64 %a, i64 %marks)
  %sparse = icmp ne i64 %kind, 0
  br i1 %sparse, label %small, label %done
small:
  %x = call i64 @__rg_pal_sparse(i64 %a, i64 %size)
  br label %done
done:
  ret void
}

; ── Small blocks: runs ───────────────────────────────────────
; A block of class 1 to 17 (16 bytes to 4 KiB) is cut from a RUN: 1 MiB of
; memory at an address that is a multiple of 1 MiB, with a header of 128 bytes.
; The blocks of a run are cut one after another and are not given again one
; by one: a free block only has a mark in its class word (256), and the run
; counts the bytes cut and the bytes freed. When every block cut is free
; the run is a free region. So what a program makes one after another is at
; addresses one after another, and what it frees costs no list.
; Why not a list of free blocks for each class: it gives blocks again in the order they
; were freed, so after some rounds of making and freeing lists of 20 000 small records
; a new list is spread over all the memory the program has used, 95 cache misses for each
; record and four times the time of a round on fresh memory.
;
; The header of a run, in words. The first line is written by the slot that
; owns the run alone; other threads write one word of the second.
;   0 to 4         the words of a region (0 what it is; 1 to 4 when it is free); of a run in use, 1 and 2
;                  are the bytes marked and the bytes cut that the two sums of the slot have of it
;   5 cut          the bytes of the blocks cut from it, from the moment the slot leaves it
;   6 marked       the bytes of its blocks the slot knows to be free that lie in no list
;   7 listed       the bytes of its blocks that lie in the lists of their classes
;   8 next, 9 the one before, of the runs of the slot to sweep
;  10 mode         0 closed; 1 closed and swept; 2 a free region; 3 being cut
;  11 cut end      where the cutting stopped when the slot left it
;  12 told         the bytes others freed that the slot has not seen (a multiple of 8), and 1 when the run is told (atomic)
;  13 its slot
;  14 the run told before it
;  15 turn         how many marked bytes it has when the slot weighs it again (`rg_run_turns`)
; Bytes and not blocks: a run holds blocks of every class, and by their number half a million cells in use would hide
; forty MB of texts let go.
; Its free blocks are `marked` and `listed` together; what others freed joins `marked` when the slot sees it ("What another
; thread frees", below, says who writes the words 12 and 14 and in what order).
; A run that keeps a few live blocks holds its memory back. A block of the run
; being cut that leaves the ring goes to the list of its class (rg_small_evict). When a slot
; holds a chunk of runs or more and more than a quarter of the bytes cut from them
; is free and in no list, the free blocks of such runs go to the lists of their classes (the run
; is swept) and are given from there. A block in a list has the mark 1024 and, from bit 16, the
; address of the block before it in the list, so that when the last live block of a run goes, its
; blocks leave the lists and the run is a free region as any other: nothing keeps a run for ever.
; The last 64 blocks freed of each small class, for each slot: a block freed is
; kept here first and given again from here, the newest first, so a value that
; lives for a moment takes the block of the one before it, still in the cache
; of the processor. A block that leaves this ring by its other end is the one
; the run counts as free. (Without the ring the short-lived values left dead
; gaps between the long-lived ones of a run: more memory touched, and the
; first round of the measure of item 15 took twice the time.)
; The rings of a slot are one zeroed block of the PAL, made at the first use
; (a table in the image would add its 23 KiB to every program of the pure
; x86-64 back end). For class c: 72 words at (c - 1) * 72: the place of the
; next block, the number of blocks, six words not used, 64 blocks.
; The table of a slot has six parts, one after another, each starting where the one before ends; the numbers are words:
;   the last blocks freed      17 classes of 72                                  0
;   the heads of the notes     128: two kinds of 64 (`rg_note_word`)             `rg_table_notes`
;   the first notes            92 of two words                                   `rg_table_first_notes`
;   the rings of free memory   35 sizes of 35 units (`rg_ring`)                  `rg_table_free`
;   which units a size has     35 (`rg_ring_units`)                              `rg_table_units`
;   what is free of each unit  three rows of 35 (`rg_unit_word`)                 `rg_table_amounts`
; 23 208 bytes, asked as six pages.
define internal i64 @rg_table_notes() alwaysinline {
  %c = call i64 @rg_small_classes()
  %w = call i64 @rg_kept_words()
  %n = mul i64 %c, %w
  ret i64 %n
}
; The words of the last blocks freed of one class, and their bytes; the bytes of the whole table, in pages.
define internal i64 @rg_kept_words() alwaysinline { ret i64 72 }
define internal i64 @rg_kept_bytes() alwaysinline {
  %w = call i64 @rg_kept_words()
  %n = mul i64 %w, 8
  ret i64 %n
}
define internal i64 @rg_table_bytes() alwaysinline { ret i64 24576 }
define internal i64 @rg_table_first_notes() alwaysinline {
  %b = call i64 @rg_table_notes()
  %n = add i64 %b, 128
  ret i64 %n
}
define internal i64 @rg_table_free() alwaysinline {
  %b = call i64 @rg_table_first_notes()
  %n = add i64 %b, 184
  ret i64 %n
}
define internal i64 @rg_table_units() alwaysinline {
  %b = call i64 @rg_table_free()
  %r = mul i64 35, 35
  %n = add i64 %b, %r
  ret i64 %n
}
define internal i64 @rg_table_amounts() alwaysinline {
  %b = call i64 @rg_table_units()
  %n = add i64 %b, 35
  ret i64 %n
}

define internal i64 @rg_hot_table(i64 %s) noinline {
entry:
  %all = call i64 @rg_table_bytes()
  %t = call i64 @__rg_pal_alloc_chunk(i64 %all)
  %none = icmp eq i64 %t, 0
  br i1 %none, label %oom, label %ok
oom:
  call void @rg_fatal(ptr @rg_msg_oom, i64 13)
  unreachable
ok:
  %tp = call ptr @rg_rec_hot(i64 %s)
  store i64 %t, ptr %tp, align 8
  %nw = call i64 @rg_table_first_notes()
  %nwp = call ptr @rg_word(i64 %t, i64 %nw)
  %n = ptrtoint ptr %nwp to i64
  %np = call ptr @rg_note_word(i64 %s, i64 54)
  store i64 %n, ptr %np, align 8
  %ew = call i64 @rg_table_free()
  %ewp = call ptr @rg_word(i64 %t, i64 %ew)
  %e = ptrtoint ptr %ewp to i64
  %ep = call ptr @rg_note_word(i64 %s, i64 55)
  store i64 %e, ptr %ep, align 8
  ret i64 %t
}

; Two sums of a slot decide whether it sweeps (`rg_small_next_run`): the bytes cut of its closed runs, and
; those of them that are free and in no list. A run is weighed in them when it closes, when it is swept, when it goes, when others freed blocks
; of it, and each time its marked bytes come to `turn`, an eighth of the run further: so the sums are less than an eighth of
; each run behind, and a block freed changes one word and looks at one other. A run that was swept has all its bytes in the first, as any other: they are what
; sweeping it again reads. A run is in the list of those to sweep exactly when it weighs some marked blocks.
define internal void @rg_run_weighed(i64 %s, i64 %r) {
entry:
  %w10 = call ptr @rg_word(i64 %r, i64 10)
  %mode = load i64, ptr %w10, align 8
  %closed = icmp ult i64 %mode, 2
  %w5 = call ptr @rg_word(i64 %r, i64 5)
  %cut = load i64, ptr %w5, align 8
  %w6 = call ptr @rg_word(i64 %r, i64 6)
  %marked = load i64, ptr %w6, align 8
  %m1 = select i1 %closed, i64 %marked, i64 0
  %c1 = select i1 %closed, i64 %cut, i64 0
  %w1 = call ptr @rg_word(i64 %r, i64 1)
  %m0 = load i64, ptr %w1, align 8
  store i64 %m1, ptr %w1, align 8
  %w2 = call ptr @rg_word(i64 %r, i64 2)
  %c0 = load i64, ptr %w2, align 8
  store i64 %c1, ptr %w2, align 8
  %mp = call ptr @rg_rec_bytes_marked(i64 %s)
  %dm = sub i64 %m1, %m0
  call void @rg_word_add(ptr %mp, i64 %dm)
  %cp = call ptr @rg_rec_bytes_cut(i64 %s)
  %dc = sub i64 %c1, %c0
  call void @rg_word_add(ptr %cp, i64 %dc)
  ; the next turn: an eighth further, or the last block when that comes first
  %w7 = call ptr @rg_word(i64 %r, i64 7)
  %listed = load i64, ptr %w7, align 8
  %last = sub i64 %cut, %listed
  %eighth = lshr i64 %cut, 3
  %far0 = add i64 %marked, %eighth
  %far = add i64 %far0, 1
  %near = icmp slt i64 %last, %far
  %turn = select i1 %near, i64 %last, i64 %far
  %w15 = call ptr @rg_word(i64 %r, i64 15)
  store i64 %turn, ptr %w15, align 8
  %in = icmp sgt i64 %m0, 0
  %to = icmp sgt i64 %m1, 0
  %moves = xor i1 %in, %to
  br i1 %moves, label %move, label %done
move:
  br i1 %to, label %joins, label %leaves
joins:
  call void @rg_run_joins(i64 %s, i64 %r)
  br label %done
leaves:
  call void @rg_run_leaves(i64 %s, i64 %r)
  br label %done
done:
  ret void
}

; Closed run r after its blocks changed: a free region when each is known to be free, else weighed. A listed block that was taken since
; the run was weighed leaves its turn too early, never too late: then it is only weighed again.
define internal void @rg_run_turns(i64 %s, i64 %r) noinline {
entry:
  %all = call i1 @rg_run_unused(i64 %r)
  br i1 %all, label %empty, label %weigh
empty:
  tail call void @rg_run_emptied(i64 %s, i64 %r)
  ret void
weigh:
  tail call void @rg_run_weighed(i64 %s, i64 %r)
  ret void
}

; Run r joins the runs of the slot to sweep.
define internal void @rg_run_joins(i64 %s, i64 %r) {
entry:
  %lp = call ptr @rg_rec_runs_marked(i64 %s)
  %h = load i64, ptr %lp, align 8
  %w8 = call ptr @rg_word(i64 %r, i64 8)
  store i64 %h, ptr %w8, align 8
  %w9 = call ptr @rg_word(i64 %r, i64 9)
  store i64 0, ptr %w9, align 8
  store i64 %r, ptr %lp, align 8
  %hz = icmp eq i64 %h, 0
  br i1 %hz, label %done, label %back
back:
  %h9 = call ptr @rg_word(i64 %h, i64 9)
  store i64 %r, ptr %h9, align 8
  br label %done
done:
  ret void
}

; Run r leaves them.
define internal void @rg_run_leaves(i64 %s, i64 %r) {
entry:
  %w8 = call ptr @rg_word(i64 %r, i64 8)
  %n = load i64, ptr %w8, align 8
  %w9 = call ptr @rg_word(i64 %r, i64 9)
  %b = load i64, ptr %w9, align 8
  %lp = call ptr @rg_rec_runs_marked(i64 %s)
  %b8 = call ptr @rg_word(i64 %b, i64 8)
  %bz = icmp eq i64 %b, 0
  %bto = select i1 %bz, ptr %lp, ptr %b8
  store i64 %n, ptr %bto, align 8
  %nz = icmp eq i64 %n, 0
  br i1 %nz, label %done, label %next
next:
  %n9 = call ptr @rg_word(i64 %n, i64 9)
  store i64 %b, ptr %n9, align 8
  br label %done
done:
  ret void
}

; Whether every block cut from run r is known to be free.
define internal i1 @rg_run_unused(i64 %r) alwaysinline {
  %w5 = call ptr @rg_word(i64 %r, i64 5)
  %cut = load i64, ptr %w5, align 8
  %w6 = call ptr @rg_word(i64 %r, i64 6)
  %marked = load i64, ptr %w6, align 8
  %w7 = call ptr @rg_word(i64 %r, i64 7)
  %listed = load i64, ptr %w7, align 8
  %f = add i64 %marked, %listed
  %all = icmp eq i64 %f, %cut
  ret i1 %all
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
  %size = call i64 @rg_small_size(i64 %c)
  call void @rg_word_add(ptr %w7, i64 %size)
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
  %hdr = load atomic i64, ptr %w0 acquire, align 8
  %c = and i64 %hdr, 63
  %size = call i64 @rg_block_size(i64 %c)
  %marks = and i64 %hdr, 1280
  %only = icmp eq i64 %marks, 256
  %put = and i1 %only, %listing
  br i1 %put, label %list, label %other
list:
  %w6 = call ptr @rg_word(i64 %r, i64 6)
  %less = sub i64 0, %size
  call void @rg_word_add(ptr %w6, i64 %less)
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
  call void @rg_run_weighed(i64 %s, i64 %r)
  %resp = call ptr @rg_rec_small_reserved(i64 %s)
  %run = call i64 @rg_run_bytes()
  %less = sub i64 0, %run
  call void @rg_word_add(ptr %resp, i64 %less)
  %rc = call i64 @rg_run_class()
  call void @rg_region_in(i64 %s, i64 %r, i64 %rc, i64 %rc)
  ret void
}

; The slot leaves the run it cuts from, if it has one: closed, and a free region when it has no
; live block.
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
  %first = add i64 %r, 128
  %cut = sub i64 %b, %first
  %w5 = call ptr @rg_word(i64 %r, i64 5)
  store i64 %cut, ptr %w5, align 8
  %w10 = call ptr @rg_word(i64 %r, i64 10)
  store i64 0, ptr %w10, align 8
  store i64 0, ptr %curp, align 8
  store i64 0, ptr %bumpp, align 8
  store i64 0, ptr %bendp, align 8
  call void @rg_run_turns(i64 %s, i64 %r)
  br label %done
done:
  ret void
}

; The slot cuts from region r, of 1 MiB, from now on: its header says a run with no block.
define internal void @rg_run_install(i64 %s, i64 %r) {
  %resp = call ptr @rg_rec_small_reserved(i64 %s)
  %whole = call i64 @rg_run_bytes()
  call void @rg_word_add(ptr %resp, i64 %whole)
  %w0 = call ptr @rg_word(i64 %r, i64 0)
  %hdr = load i64, ptr %w0, align 8
  %run = and i64 %hdr, -64
  store i64 %run, ptr %w0, align 8
  %w1 = call ptr @rg_word(i64 %r, i64 1)
  store i64 0, ptr %w1, align 8
  %w2 = call ptr @rg_word(i64 %r, i64 2)
  store i64 0, ptr %w2, align 8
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
  %long = call i64 @rg_run_bytes()
  %end = add i64 %r, %long
  %bendp = call ptr @rg_rec_sbump_end(i64 %s)
  store i64 %end, ptr %bendp, align 8
  ret void
}

; What other threads freed of the runs of slot s joins what the slot knows, and the runs left with no live block are free
; regions. Only the runs told are read, each told by a block freed since: the cost is that of the blocks others freed, not of
; what the slot holds. The order of the words is that of "What another thread frees", below.
define internal void @rg_others_seen(i64 %s) {
entry:
  %tp = call ptr @rg_rec_told(i64 %s)
  %peek = load atomic i64, ptr %tp monotonic, align 8
  %none = icmp eq i64 %peek, 0
  br i1 %none, label %done, label %take
take:
  %first = atomicrmw xchg ptr %tp, i64 0 seq_cst
  br label %loop
loop:
  %r = phi i64 [ %first, %take ], [ %next, %one ], [ %next, %turn ]
  %end = icmp eq i64 %r, 0
  br i1 %end, label %done, label %one
one:
  %w14 = call ptr @rg_word(i64 %r, i64 14)
  %next = load i64, ptr %w14, align 8
  %w12 = call ptr @rg_word(i64 %r, i64 12)
  %told = atomicrmw xchg ptr %w12, i64 0 seq_cst
  %n = and i64 %told, -2
  %w6 = call ptr @rg_word(i64 %r, i64 6)
  call void @rg_word_add(ptr %w6, i64 %n)
  %w10 = call ptr @rg_word(i64 %r, i64 10)
  %mode = load i64, ptr %w10, align 8
  %closed = icmp ult i64 %mode, 2
  br i1 %closed, label %turn, label %loop
turn:
  call void @rg_run_turns(i64 %s, i64 %r)
  br label %loop
done:
  ret void
}

; A block of `size` bytes of run r, marked, freed by a thread that is not its slot `own` ("What another thread frees", steps 2 to 4).
define internal void @rg_run_told(i64 %r, i64 %own, i64 %size) noinline {
entry:
  %w12 = call ptr @rg_word(i64 %r, i64 12)
  br label %look
look:
  %w = load atomic i64, ptr %w12 seq_cst, align 8
  %bit = and i64 %w, 1
  %is = icmp ne i64 %bit, 0
  br i1 %is, label %count, label %tell
count:
  %w2 = add i64 %w, %size
  %x = cmpxchg ptr %w12, i64 %w, i64 %w2 seq_cst seq_cst
  %counted = extractvalue { i64, i1 } %x, 1
  br i1 %counted, label %done, label %look
tell:
  %w1 = or i64 %w, 1
  %y = cmpxchg ptr %w12, i64 %w, i64 %w1 seq_cst seq_cst
  %first = extractvalue { i64, i1 } %y, 1
  br i1 %first, label %put, label %look
put:
  %tp = call ptr @rg_rec_told(i64 %own)
  %w14 = call ptr @rg_word(i64 %r, i64 14)
  br label %push
push:
  %old = load atomic i64, ptr %tp seq_cst, align 8
  store i64 %old, ptr %w14, align 8
  %z = cmpxchg ptr %tp, i64 %old, i64 %r seq_cst seq_cst
  %in = extractvalue { i64, i1 } %z, 1
  br i1 %in, label %look, label %push
done:
  ret void
}

; A run to cut from, for a slot whose run is full, or blocks of class c in the
; list of the class: the free blocks of its runs when too many wait there; else free memory the slot holds; else memory it does not hold. What others freed is
; seen before the last, and the three are asked again.
; Too many is more than a quarter of the bytes cut from runs that hold a chunk or more (FR-VM-005 point 10), so small blocks take at most
; a third more than what is live. It is asked before free memory is cut for a run too: a slot that has let go a
; large block would else cut it up into runs that each keep a few blocks, and none of it would go back. A sweep reads each block of a run once and gives a
; quarter of them or more: at most four heads
; read for a block given again, against a page of the system for every 4 KiB not given again. Why not a half: small blocks
; then take up to twice what is live. Why not an eighth: the reading doubles again, and what they take goes from 4/3 to 8/7.
; The first chunk of runs a slot holds whatever is in it, which is what a thread keeps unused: a block here and
; there that lives on, in a ring of another thread or in the program, keeps its run, and each thread of a parallel
; program comes to hold all it may.
; That first chunk is in pages as they are written: a thread that takes pieces of a map writes 50 KB of it, and pages of the
; largest size would be 2 MB for them, in each thread. Who holds a chunk fills it, so its next runs are in pages of any size.
define internal void @rg_small_next_run(i64 %s, i64 %c) noinline {
entry:
  call void @rg_run_close(i64 %s)
  br label %ask
ask:
  %seen = phi i1 [ false, %entry ], [ true, %gather ]
  %swept = call i1 @rg_runs_swept(i64 %s, i64 %c)
  br i1 %swept, label %out, label %held
held:
  %rc = call i64 @rg_run_class()
  %own = call i64 @rg_region_take(i64 %s, i64 %rc)
  %has = icmp ne i64 %own, 0
  br i1 %has, label %install, label %none
none:
  br i1 %seen, label %fresh, label %gather
gather:
  call void @rg_remote_take(i64 %s)
  call void @rg_others_seen(i64 %s)
  br label %ask
fresh:
  %resp = call ptr @rg_rec_small_reserved(i64 %s)
  %res = load i64, ptr %resp, align 8
  %chunk = call i64 @rg_heap_chunk()
  %little = icmp ult i64 %res, %chunk
  %f = call i64 @rg_region_fresh(i64 %s, i64 %rc, i1 %little)
  br label %install
install:
  %x = phi i64 [ %own, %held ], [ %f, %fresh ]
  call void @rg_run_install(i64 %s, i64 %x)
  br label %out
out:
  ret void
}

; Whether the list of class c has a block, the closed runs of the slot swept for one while more than a quarter of what was cut from them waits. A sweep
; lists what a run has marked, so the run leaves those to sweep and the next is the first; the share is asked before each.
define internal i1 @rg_runs_swept(i64 %s, i64 %c) {
entry:
  %resp = call ptr @rg_rec_small_reserved(i64 %s)
  %res = load i64, ptr %resp, align 8
  %chunk = call i64 @rg_heap_chunk()
  %little = icmp ult i64 %res, %chunk
  br i1 %little, label %no, label %decide
decide:
  %cp = call ptr @rg_rec_bytes_cut(i64 %s)
  %cut = load i64, ptr %cp, align 8
  %mp = call ptr @rg_rec_bytes_marked(i64 %s)
  %marked = load i64, ptr %mp, align 8
  %four = shl i64 %marked, 2
  %inside = icmp sle i64 %four, %cut
  br i1 %inside, label %no, label %first
first:
  %rp = call ptr @rg_rec_runs_marked(i64 %s)
  %w = load i64, ptr %rp, align 8
  %none = icmp eq i64 %w, 0
  br i1 %none, label %no, label %one
one:
  call void @rg_run_walk(i64 %s, i64 %w, i1 true)
  %w10 = call ptr @rg_word(i64 %w, i64 10)
  store i64 1, ptr %w10, align 8
  call void @rg_run_turns(i64 %s, i64 %w)
  %lp = call ptr @rg_rec_free(i64 %s, i64 %c)
  %got = load i64, ptr %lp, align 8
  %have = icmp ne i64 %got, 0
  br i1 %have, label %yes, label %decide
yes:
  ret i1 true
no:
  ret i1 false
}

; ── What another thread frees ────────────────────────────────
; A small block. Four words are written by more than one thread, all in atomic steps but the third and the fourth, whose order comes from
; the others:
;   told of the slot   the first run told. Others put a run before it (compare and exchange); the slot takes all (exchange with 0).
;   12 of the run      even: not told. Odd: told, and the rest is the bytes others freed that the slot has not seen. Others
;                      go from even to odd (tell) and add the size of a block to an odd one (count), each by compare and exchange; the slot
;                      takes it (exchange with 0).
;   14 of the run      the run told before it. Written by the thread that told the run, before the run is on the list; read by the slot.
;   0 of the block     its class word. Marked free by the thread that frees it, before it counts it; read by the slot.
; Who frees block b of run r:                         The slot, when it looks (`rg_others_seen`):
;   1 marks b                                           a takes the list
;   2 if 12 of r is odd, adds the size to it: done      b for each run: reads its 14
;   3 if it is even, makes it odd; if another           c takes its 12, and adds the count to `marked`
;     thread did it first, back to 2                    d the run goes when all its blocks are free
;   4 puts r on the list, and back to 2
; - A run is on the list once: only the thread that made 12 odd puts it there, and 12 is even again only at c, after the
;   slot took the list that held it (a) and read its link (b).
; - No block is lost: it is counted only in an odd word, by the step that sees it odd. The thread that made it odd has the run on
;   the list, or is about to put it there; so a look to come finds the count. If the slot takes the word between 4 and 2,
;   the thread finds it even and tells the run again.
; - Two threads that free blocks of r at one moment: one makes the word odd, the other's exchange fails, it looks again
;   and counts. If it counts before the run is on the list, the first thread has still to put it there.
; - No run goes while another thread reaches it: a thread touches r last in the step that counts its block. Until then the block is not in
;   `marked` nor in `listed`, the two together are less than `cut`, and the slot keeps the run, whoever else frees and
;   whether the slot sweeps it or not. A sweep may list b once it is marked and before it is counted: `marked` is then its size
;   less than what is true until the count comes, so the run looks one block fuller than it is, never emptier.
; - A thread that ended still owns its runs: they and the list are its record's, which is never given back (threads.ll), so who frees a
;   block of its puts the run on the same list. Nobody reads the list until a new thread takes the record (`rg_heap_enter`);
;   that thread is the slot from then on, and sees them at its first look. The runs with no live block went back when the thread
;   ended (`rg_heap_leave`); the others stay with the record till then (FR-VM-005 point 4).
; A large block.
; A block goes to the slot that made it, which alone changes its heap. A slot whose thread has waited
; past its grace says so in the lowest bit of the word its list hangs on: a large block freed for it then goes back
; to the system before it is handed over, while no other thread can reach it. Who hands it over reads the bit and puts the block there by one exchange, so a rest that
; begins between the two makes it read again; and a block handed over before the bit is seen by the look with which the rest begins. Its first page stays,
; for the words of the region, and so does all of it where the system refuses. A thread that wakes just after finds a free region like any other,
; whose pages the system gives again when they are written.

; Large block r of `size` bytes, freed by a thread that is not its owner, goes on the remote list of
; the owner, linked by its second word.
define internal void @rg_remote_push(i64 %r, i64 %owner, i64 %size) noinline {
entry:
  %hp = call ptr @rg_rec_remote(i64 %owner)
  %np = call ptr @rg_word(i64 %r, i64 1)
  br label %loop
loop:
  %whole = phi i1 [ true, %entry ], [ %left, %hand ]
  %old = load atomic i64, ptr %hp seq_cst, align 8
  %bit = and i64 %old, 1
  %rests = icmp ne i64 %bit, 0
  %gives = and i1 %whole, %rests
  br i1 %gives, label %back, label %hand
back:
  %page = call i64 @__rg_pal_page_unit()
  %from = add i64 %r, %page
  %n = sub i64 %size, %page
  %more = icmp sgt i64 %n, 0
  br i1 %more, label %asks, label %hand
asks:
  %g = call i64 @__rg_pal_give_back(i64 %from, i64 %n)
  %stays = icmp ne i64 %g, 0
  br label %hand
hand:
  %left = phi i1 [ %whole, %loop ], [ false, %back ], [ %stays, %asks ]
  %older = and i64 %old, -2
  store i64 %older, ptr %np, align 8
  %new = or i64 %r, %bit
  %x = cmpxchg ptr %hp, i64 %old, i64 %new seq_cst seq_cst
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
  %none = icmp ult i64 %peek, 2
  br i1 %none, label %done, label %take
take:
  %word = atomicrmw and ptr %hp, i64 1 seq_cst
  %first = and i64 %word, -2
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
  call void @rg_region_in(i64 %s, i64 %r, i64 %c, i64 %c)
  br label %loop
done:
  ret void
}

; The heap of slot s when its thread has no work: what others freed is seen, no block waits in a ring
; (one there holds its run), and what is free above the chunk it keeps goes back.
define internal void @rg_heap_settle(i64 %s) {
  call void @rg_remote_take(i64 %s)
  call void @rg_rings_flush(i64 %s)
  call void @rg_others_seen(i64 %s)
  %over = call i64 @rg_heap_over(i64 %s)
  call void @rg_heap_trim(i64 %s, i64 %over, i1 false)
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
  %smalls = call i64 @rg_small_classes()
  %all = icmp eq i64 %c, %smalls
  br i1 %all, label %done, label %ring
ring:
  %kept = call i64 @rg_kept_bytes()
  %off = mul i64 %c, %kept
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

; The thread has waited with no work for its grace. It says so before its heap is settled: a large block another thread
; hands over before that is seen as the heap is settled, one after it goes back by that thread.
define void @rg_heap_rest() {
  %s = call i64 @rg_slot()
  call void @rg_slot_rests(i64 %s)
  call void @rg_heap_settle(i64 %s)
  ret void
}

; Slot s rests from now on.
define internal void @rg_slot_rests(i64 %s) alwaysinline {
  %hp = call ptr @rg_rec_remote(i64 %s)
  %o = atomicrmw or ptr %hp, i64 1 seq_cst
  ret void
}

; The thread goes on after such a wait.
define void @rg_heap_wake() {
  %s = call i64 @rg_slot()
  %hp = call ptr @rg_rec_remote(i64 %s)
  %o = atomicrmw and ptr %hp, i64 -2 seq_cst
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
  call void @rg_slot_rests(i64 %s)
  call void @rg_rings_flush(i64 %s)
  call void @rg_run_close(i64 %s)
  call void @rg_heap_settle(i64 %s)
  %all = call i64 @rg_heap_unused(i64 %s)
  call void @rg_heap_trim(i64 %s, i64 %all, i1 false)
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
  %kept = call i64 @rg_kept_bytes()
  %hoff = mul i64 %c4, %kept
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
  %srun = call i64 @rg_run_of(i64 %shead)
  %sr7 = call ptr @rg_word(i64 %srun, i64 7)
  %ssize = call i64 @rg_small_size(i64 %c)
  %sless = sub i64 0, %ssize
  call void @rg_word_add(ptr %sr7, i64 %sless)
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

; A large block of class c for slot s: free memory it holds, or memory it did not hold.
define internal i64 @rg_large_take(i64 %s, i64 %c) noinline {
entry:
  %h = call i64 @rg_region_held(i64 %s, i64 %c)
  %has = icmp ne i64 %h, 0
  br i1 %has, label %give, label %unheld
unheld:
  %pc = call i64 @rg_page_class()
  %shares = icmp ult i64 %c, %pc
  %f = call i64 @rg_region_fresh(i64 %s, i64 %c, i1 %shares)
  br label %give
give:
  %r = phi i64 [ %h, %entry ], [ %f, %unheld ]
  %u = add i64 %r, 8
  ret i64 %u
}

; The fast paths of alloc and free make no call, so they keep no register: the
; paths that ask for memory are functions of their own, entered by a jump.
; (With them inside, rg_alloc saved and restored seven registers at every
; call: 70 instructions for a block, 96 blocks for a record of the measure of
; item 15; the list of 100 records was 12% slower than before the runs.)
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
  %smalls = call i64 @rg_small_classes()
  %is_small = icmp ule i64 %c, %smalls
  br i1 %is_small, label %small, label %large
small:
  %rs = tail call i64 @rg_small_take(i64 %s, i64 %c)
  ret i64 %rs
large:
  ; the last class is of 2^47 bytes, all a program can address on x86-64; what machine has them is for the system to say
  %far = icmp ugt i64 %c, 52
  br i1 %far, label %none, label %block, !prof !1
none:
  call void @rg_fatal_count(ptr @rg_msg_far, i64 0, i64 %n, ptr @rg_msg_far, i64 64)
  unreachable
block:
  %rl = tail call i64 @rg_large_take(i64 %s, i64 %c)
  ret i64 %rl
}
!0 = !{!"branch_weights", i32 1, i32 1048576}
!1 = !{!"branch_weights", i32 1, i32 1048576}

; The first small block a slot frees: its rings are made, then the block is freed.
define internal void @rg_free_first(i64 %p, i64 %s) noinline {
  %t = call i64 @rg_hot_table(i64 %s)
  call void @rg_free(i64 %p)
  ret void
}

; Small block blk leaves the ring of slot s: its run counts it as free. A block of another slot is
; marked and told to it (`rg_run_told`); its count is the last thing this thread does to that run. A block of a
; closed run of this slot is marked; when no block of the run is live the run is a free region. A
; block of a run that was swept, or of the run being cut, goes to the list of its class: the last
; lived for a moment and is given again before new memory is cut, at an address of that same run.
; Why a block of the run being cut goes to its list and does not wait, marked, for the last block of the run: a structure that
; grows keeps that one live. Each put of a persistent map frees the old path, which the put before made in the run being cut: about 71
; blocks of 48 bytes at 40 000 keys, more than the ring holds. Marked only, they are cut anew at each put, and a map of n keys takes
; 330 bytes a key at 40 000 and 620 at 320 000; from the list it takes 330 at both. Why a block of a closed run is marked and goes to
; no list: with every block on the lists, the rounds of 20 000 records of
; tests/cases/perf/many_small_records_cost_the_same_in_each_round take four times those of 1 000.
define internal void @rg_small_evict(i64 %s, i64 %blk) noinline {
entry:
  %w0 = call ptr @rg_word(i64 %blk, i64 0)
  %hdr = load i64, ptr %w0, align 8
  %c = and i64 %hdr, 63
  %marked = or i64 %c, 256
  %run = call i64 @rg_run_of(i64 %blk)
  %w13 = call ptr @rg_word(i64 %run, i64 13)
  %own = load i64, ptr %w13, align 8
  %mine = icmp eq i64 %own, %s
  br i1 %mine, label %count, label %foreign
foreign:
  ; read by the walk of its owner at any moment, which may give the block again at once: so this thread's last writes in it come before
  store atomic i64 %marked, ptr %w0 release, align 8
  %its = call i64 @rg_small_size(i64 %c)
  tail call void @rg_run_told(i64 %run, i64 %own, i64 %its)
  ret void
count:
  %w10 = call ptr @rg_word(i64 %run, i64 10)
  %mode = load i64, ptr %w10, align 8
  %closed = icmp eq i64 %mode, 0
  br i1 %closed, label %mark, label %list
mark:
  store i64 %marked, ptr %w0, align 8
  %w6 = call ptr @rg_word(i64 %run, i64 6)
  %m0 = load i64, ptr %w6, align 8
  %size = call i64 @rg_small_size(i64 %c)
  %m = add i64 %m0, %size
  store i64 %m, ptr %w6, align 8
  %w15 = call ptr @rg_word(i64 %run, i64 15)
  %turn = load i64, ptr %w15, align 8
  %turns = icmp sge i64 %m, %turn
  br i1 %turns, label %look, label %out
look:
  tail call void @rg_run_turns(i64 %s, i64 %run)
  ret void
list:
  call void @rg_block_listed(i64 %s, i64 %run, i64 %blk, i64 %c)
  %cutting = icmp eq i64 %mode, 3
  br i1 %cutting, label %out, label %swept
swept:
  %all = call i1 @rg_run_unused(i64 %run)
  br i1 %all, label %look, label %out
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
  %smalls = call i64 @rg_small_classes()
  %is_small = icmp ule i64 %c, %smalls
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
  %kept = call i64 @rg_kept_bytes()
  %hoff = mul i64 %c4, %kept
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
  tail call void @rg_region_in(i64 %s, i64 %blk0, i64 %c, i64 %c)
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
