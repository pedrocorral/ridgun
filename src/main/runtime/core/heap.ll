; ============================================================
; src/main/runtime/core/heap.ll
; The heap allocator (ADR-0013, ADR-0022). Blocks come in size classes: from
; 16 to 4 096 bytes a size at each power of two and one half way to the next
; (16, 24, 32, 48, 64, 96, ... 3 072, 4 096), above that the powers of two up
; to 2^40; each block starts with one word that holds its class, and the
; caller gets the address after it. A freed block goes to the free list of its
; class and is reused for the next request of that class. Fresh blocks are cut
; from the current chunk; a new chunk comes from the PAL.
; Memory is never given back to the system.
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
declare void @rg_fatal(ptr, i64)
declare i64 @llvm.ctlz.i64(i64, i1)

; One shard per thread slot (threads.ll): its own bump region and free lists,
; so the allocator takes no lock. A block goes back to the shard that made it:
; a large block carries its shard in its class word (bits 16 and up), a small
; one in the header of its run. A block freed by another thread is pushed on
; the REMOTE list of its shard (one atomic exchange), and the shard takes the
; whole list into its free lists when it would otherwise cut new memory.
; Why (Vonkeep, item 16, 2026-11-30): a large block freed by another thread
; joined the freeing thread's lists. An agent that answers texts above 4 KiB
; makes them in its shard and the caller frees them in its own: the agent never
; saw them again and cut new memory for every answer, so a server grew by the
; size of each answer for as long as it ran.
; Every per-slot word sits on a cache line of its own (8 words apart, arrays
; aligned to 64 bytes): threads that allocate at the same time must not write
; to the same line, or the allocator costs more than the work (found with the
; Vonkeep benchmark: four agents used five times the CPU of one).
@rg_bump = internal global [136 x i64] zeroinitializer, align 64
@rg_bump_end = internal global [136 x i64] zeroinitializer, align 64
@rg_free_lists = internal global [816 x i64] zeroinitializer, align 64
; The remote list of each shard: blocks of the shard freed by other threads,
; linked by their second word. Other threads only push (compare and exchange);
; the shard only takes the whole list (exchange with 0), so a block cannot be
; seen twice.
@rg_remote = internal global [136 x i64] zeroinitializer, align 64
declare i64 @rg_slot()

; The bytes this thread's shard has handed out, for the quota of `with region`
; (tensor.ll). One counter per slot, changed only by its owner.
@rg_alloc_bytes = global [136 x i64] zeroinitializer, align 64
@rg_msg_oom = private constant [13 x i8] c"out of memory"

; heap init (start, end): the first chunk is [start, end).
define void @rg_heap_init(i64 %start, i64 %end) {
  %s = add i64 %start, 15
  %a = and i64 %s, -16
  store i64 %a, ptr @rg_bump, align 8
  store i64 %end, ptr @rg_bump_end, align 8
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

; ── Small blocks: runs ───────────────────────────────────────
; A block of class 1 to 17 (16 bytes to 4 KiB) is cut from a RUN: 1 MiB of
; memory at an address that is a multiple of 1 MiB, with a header of 64 bytes.
; The blocks of a run are cut one after another and are not given again one
; by one: a free block only has a mark in its class word (256), and the run
; counts the blocks cut and the blocks freed. When every block cut is free
; the whole run is new again. So what a program makes one after another is at
; addresses one after another, and what it frees costs no list.
; Why (Vonkeep, item 15, 2026-11-24): with a list for each class a block was
; given again in the order it was freed. After some rounds of making and
; freeing lists of 20 000 small records, a new list was spread over all the
; memory the program had used: 95 cache misses for each record, against a
; first round on fresh memory that took a quarter of the time.
;
; The header of a run, in words:
;   0 cut            blocks cut since the run was new        (owner)
;   1 freed          blocks freed by the slot that owns it   (owner)
;   2 freed by others  blocks freed by another thread        (atomic)
;   3 mode           0 cut in order; 1 kept by the lists; 2 waiting, empty
;   4 owner          the slot that cuts from it
;   5 next of all    the runs of the slot
;   6 next empty     the empty runs of the slot
;   7 cut end        where the cutting stopped when the slot left it
; A run that keeps a few live blocks holds its memory back. A block of the run
; being cut that leaves the ring goes to the list of its class (rg_free). When a slot has
; reserved more than 16 MiB and more than half of the blocks cut from its runs
; are free, the free blocks of such runs go to the lists of their classes (the run is then "kept by the
; lists" for good, the way every block was before) and are given from there.
@rg_sbump = internal global [136 x i64] zeroinitializer, align 64
@rg_sbump_end = internal global [136 x i64] zeroinitializer, align 64
@rg_cur_run = internal global [136 x i64] zeroinitializer, align 64
@rg_runs_all = internal global [136 x i64] zeroinitializer, align 64
@rg_runs_empty = internal global [136 x i64] zeroinitializer, align 64
@rg_run_tail = internal global [136 x i64] zeroinitializer, align 64
@rg_run_tail_end = internal global [136 x i64] zeroinitializer, align 64
; The runs of the last chunk not handed out yet: [fresh, fresh end). A run's
; header is written when the run is first taken (`rg_small_next_run`), so the
; heap touches no page it has not handed out. Up to 1.1.54 every run of a new
; chunk got its header at once: one word in each MiB, and with transparent
; huge pages each touched 2 MiB became resident (a program that allocated a
; few blocks peaked at 6.3 MB, now 0.2 MB; FINDINGS A159).
@rg_run_fresh = internal global [136 x i64] zeroinitializer, align 64
@rg_run_fresh_end = internal global [136 x i64] zeroinitializer, align 64
@rg_small_reserved = internal global [136 x i64] zeroinitializer, align 64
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
; 9 792 bytes in a table of 12 288 (ADR-0022; it was 9 classes in 8 192).
@rg_hot = internal global [136 x i64] zeroinitializer, align 64

define internal i64 @rg_hot_table(i64 %s) noinline {
entry:
  %t = call i64 @__rg_pal_alloc_chunk(i64 12288)
  %none = icmp eq i64 %t, 0
  br i1 %none, label %oom, label %ok
oom:
  call void @rg_fatal(ptr @rg_msg_oom, i64 13)
  unreachable
ok:
  %sl = shl i64 %s, 3
  %tp = getelementptr inbounds [136 x i64], ptr @rg_hot, i64 0, i64 %sl
  store i64 %t, ptr %tp, align 8
  ret i64 %t
}

; New runs for a slot: 5 MiB from the PAL, joined to what was left of the
; chunk before when it is next to it; every whole MiB inside is a run, taken
; one at a time from the fresh range (`rg_small_next_run`).
define internal void @rg_small_grow(i64 %s) noinline {
entry:
  %sl = shl i64 %s, 3
  %m = call i64 @__rg_pal_alloc_chunk(i64 5242880)
  %none = icmp eq i64 %m, 0
  br i1 %none, label %oom, label %got
oom:
  call void @rg_fatal(ptr @rg_msg_oom, i64 13)
  unreachable
got:
  %tsp = getelementptr inbounds [136 x i64], ptr @rg_run_tail, i64 0, i64 %sl
  %tep = getelementptr inbounds [136 x i64], ptr @rg_run_tail_end, i64 0, i64 %sl
  %ts = load i64, ptr %tsp, align 8
  %te = load i64, ptr %tep, align 8
  %joined = icmp eq i64 %m, %te
  %start = select i1 %joined, i64 %ts, i64 %m
  %end = add i64 %m, 5242880
  %up = add i64 %start, 1048575
  %a = and i64 %up, -1048576
  %room = sub i64 %end, %a
  %n = lshr i64 %room, 20
  %used = shl i64 %n, 20
  %fend = add i64 %a, %used
  %frp = getelementptr inbounds [136 x i64], ptr @rg_run_fresh, i64 0, i64 %sl
  %fep = getelementptr inbounds [136 x i64], ptr @rg_run_fresh_end, i64 0, i64 %sl
  store i64 %a, ptr %frp, align 8
  store i64 %fend, ptr %fep, align 8
  br label %done
done:
  %rest = add i64 %a, %used
  store i64 %rest, ptr %tsp, align 8
  store i64 %end, ptr %tep, align 8
  %resp = getelementptr inbounds [136 x i64], ptr @rg_small_reserved, i64 0, i64 %sl
  %res = load i64, ptr %resp, align 8
  %res1 = add i64 %res, %used
  store i64 %res1, ptr %resp, align 8
  ret void
}

; The free blocks of a run go to the lists of their classes, in the order of
; their addresses, and the run is kept by the lists from now on.
define internal void @rg_small_sweep(i64 %r, i64 %s) noinline {
entry:
  %rp = inttoptr i64 %r to ptr
  %modep = getelementptr inbounds i64, ptr %rp, i64 3
  store i64 1, ptr %modep, align 8
  %endp = getelementptr inbounds i64, ptr %rp, i64 7
  %end = load i64, ptr %endp, align 8
  %first = add i64 %r, 64
  %so = mul i64 %s, 48
  br label %loop
loop:
  %blk = phi i64 [ %first, %entry ], [ %nextblk, %step ]
  %in = icmp ult i64 %blk, %end
  br i1 %in, label %look, label %done
look:
  %bp = inttoptr i64 %blk to ptr
  %hdr = load i64, ptr %bp, align 8
  %c = and i64 %hdr, 63
  %lo = icmp eq i64 %c, 0
  %hi = icmp ugt i64 %c, 17
  %bad = or i1 %lo, %hi
  br i1 %bad, label %done, label %ok
ok:
  %size = call i64 @rg_block_size(i64 %c)
  %mark = and i64 %hdr, 256
  %isfree = icmp ne i64 %mark, 0
  br i1 %isfree, label %push, label %step
push:
  store i64 %c, ptr %bp, align 8
  %li = add i64 %so, %c
  %lp = getelementptr inbounds [816 x i64], ptr @rg_free_lists, i64 0, i64 %li
  %head = load i64, ptr %lp, align 8
  %np = getelementptr inbounds i64, ptr %bp, i64 1
  store i64 %head, ptr %np, align 8
  store i64 %blk, ptr %lp, align 8
  br label %step
step:
  %nextblk = add i64 %blk, %size
  br label %loop
done:
  ret void
}

; A run to cut from, for a slot whose run is full, or blocks of class c in the
; list of the class: an empty run; a run whose last blocks another thread
; freed; a new run while the slot is inside its allowance; else the free
; blocks of the runs that hold memory back.
define internal void @rg_small_next_run(i64 %s, i64 %c) noinline {
entry:
  %sl = shl i64 %s, 3
  %curp = getelementptr inbounds [136 x i64], ptr @rg_cur_run, i64 0, i64 %sl
  %cur = load i64, ptr %curp, align 8
  %bumpp = getelementptr inbounds [136 x i64], ptr @rg_sbump, i64 0, i64 %sl
  %bendp = getelementptr inbounds [136 x i64], ptr @rg_sbump_end, i64 0, i64 %sl
  %empp = getelementptr inbounds [136 x i64], ptr @rg_runs_empty, i64 0, i64 %sl
  %allp = getelementptr inbounds [136 x i64], ptr @rg_runs_all, i64 0, i64 %sl
  %hascur = icmp ne i64 %cur, 0
  br i1 %hascur, label %leave, label %empties
leave:
  %bump0 = load i64, ptr %bumpp, align 8
  %curptr = inttoptr i64 %cur to ptr
  %cendp = getelementptr inbounds i64, ptr %curptr, i64 7
  store i64 %bump0, ptr %cendp, align 8
  br label %empties
empties:
  %e = load i64, ptr %empp, align 8
  %noe = icmp eq i64 %e, 0
  br i1 %noe, label %fresh, label %pop
fresh:
  %frp = getelementptr inbounds [136 x i64], ptr @rg_run_fresh, i64 0, i64 %sl
  %fep = getelementptr inbounds [136 x i64], ptr @rg_run_fresh_end, i64 0, i64 %sl
  %fr = load i64, ptr %frp, align 8
  %fe = load i64, ptr %fep, align 8
  %fr1 = add i64 %fr, 1048576
  %fits = icmp ule i64 %fr1, %fe
  %frnz = icmp ne i64 %fr, 0
  %canfr = and i1 %fits, %frnz
  br i1 %canfr, label %carve, label %scan
carve:
  store i64 %fr1, ptr %frp, align 8
  %cvp = inttoptr i64 %fr to ptr
  %cv4 = getelementptr inbounds i64, ptr %cvp, i64 4
  store i64 %s, ptr %cv4, align 8
  %cvall = load i64, ptr %allp, align 8
  %cv5 = getelementptr inbounds i64, ptr %cvp, i64 5
  store i64 %cvall, ptr %cv5, align 8
  store i64 %fr, ptr %allp, align 8
  %cv6 = getelementptr inbounds i64, ptr %cvp, i64 6
  store i64 0, ptr %cv6, align 8
  %cv7 = getelementptr inbounds i64, ptr %cvp, i64 7
  store i64 0, ptr %cv7, align 8
  br label %install
pop:
  %ep = inttoptr i64 %e to ptr
  %enp = getelementptr inbounds i64, ptr %ep, i64 6
  %en = load i64, ptr %enp, align 8
  store i64 %en, ptr %empp, align 8
  br label %install
scan:
  %all0 = load i64, ptr %allp, align 8
  br label %scanloop
scanloop:
  %r = phi i64 [ %all0, %scan ], [ %rn, %scannext ]
  %rz = icmp eq i64 %r, 0
  br i1 %rz, label %budget, label %scanlook
scanlook:
  %rp = inttoptr i64 %r to ptr
  %rmp = getelementptr inbounds i64, ptr %rp, i64 3
  %rm = load i64, ptr %rmp, align 8
  %rcut = load i64, ptr %rp, align 8
  %rflp = getelementptr inbounds i64, ptr %rp, i64 1
  %rfl = load i64, ptr %rflp, align 8
  %rffp = getelementptr inbounds i64, ptr %rp, i64 2
  %rff = load atomic i64, ptr %rffp seq_cst, align 8
  %rtot = add i64 %rfl, %rff
  %rall = icmp eq i64 %rtot, %rcut
  %rm0 = icmp eq i64 %rm, 0
  %rother = icmp ne i64 %r, %cur
  %t1 = and i1 %rall, %rm0
  %take = and i1 %t1, %rother
  br i1 %take, label %install, label %scannext
scannext:
  %rnp = getelementptr inbounds i64, ptr %rp, i64 5
  %rn = load i64, ptr %rnp, align 8
  br label %scanloop
budget:
  ; The slot may reserve 16 MiB whatever it holds. Beyond that it takes a new
  ; run while at most half of the blocks cut from its other runs are free:
  ; more than half means that live blocks hold back as much memory as they use.
  %resp = getelementptr inbounds [136 x i64], ptr @rg_small_reserved, i64 0, i64 %sl
  %res = load i64, ptr %resp, align 8
  %little = icmp ule i64 %res, 16777216
  br i1 %little, label %grow, label %tally
tally:
  %all2 = load i64, ptr %allp, align 8
  br label %tallyloop
tallyloop:
  %q = phi i64 [ %all2, %tally ], [ %qn, %tallynext ]
  %qcut = phi i64 [ 0, %tally ], [ %qcut1, %tallynext ]
  %qfree = phi i64 [ 0, %tally ], [ %qfree1, %tallynext ]
  %qz = icmp eq i64 %q, 0
  br i1 %qz, label %decide, label %tallynext
tallynext:
  %qp = inttoptr i64 %q to ptr
  %qmp = getelementptr inbounds i64, ptr %qp, i64 3
  %qm = load i64, ptr %qmp, align 8
  %qc = load i64, ptr %qp, align 8
  %qflp = getelementptr inbounds i64, ptr %qp, i64 1
  %qfl = load i64, ptr %qflp, align 8
  %qffp = getelementptr inbounds i64, ptr %qp, i64 2
  %qff = load atomic i64, ptr %qffp seq_cst, align 8
  %qf = add i64 %qfl, %qff
  %qm0 = icmp eq i64 %qm, 0
  %qcadd = select i1 %qm0, i64 %qc, i64 0
  %qfadd = select i1 %qm0, i64 %qf, i64 0
  %qcut1 = add i64 %qcut, %qcadd
  %qfree1 = add i64 %qfree, %qfadd
  %qnp = getelementptr inbounds i64, ptr %qp, i64 5
  %qn = load i64, ptr %qnp, align 8
  br label %tallyloop
decide:
  %twice = shl i64 %qfree, 1
  %inside = icmp ule i64 %twice, %qcut
  br i1 %inside, label %grow, label %sweep
grow:
  call void @rg_small_grow(i64 %s)
  br label %empties
sweep:
  %so = mul i64 %s, 48
  %li = add i64 %so, %c
  %lp = getelementptr inbounds [816 x i64], ptr @rg_free_lists, i64 0, i64 %li
  %all1 = load i64, ptr %allp, align 8
  br label %sweeploop
sweeploop:
  %w = phi i64 [ %all1, %sweep ], [ %wn, %sweepnext ]
  %wz = icmp eq i64 %w, 0
  br i1 %wz, label %grow, label %sweeplook
sweeplook:
  %wp = inttoptr i64 %w to ptr
  %wmp = getelementptr inbounds i64, ptr %wp, i64 3
  %wm = load i64, ptr %wmp, align 8
  %wflp = getelementptr inbounds i64, ptr %wp, i64 1
  %wfl = load i64, ptr %wflp, align 8
  %wffp = getelementptr inbounds i64, ptr %wp, i64 2
  %wff = load atomic i64, ptr %wffp seq_cst, align 8
  %wtot = add i64 %wfl, %wff
  %wany = icmp ne i64 %wtot, 0
  %wm0 = icmp eq i64 %wm, 0
  %wother = icmp ne i64 %w, %cur
  %u1 = and i1 %wany, %wm0
  %dosweep = and i1 %u1, %wother
  br i1 %dosweep, label %sweepit, label %sweepnext
sweepit:
  call void @rg_small_sweep(i64 %w, i64 %s)
  %got = load i64, ptr %lp, align 8
  %have = icmp ne i64 %got, 0
  br i1 %have, label %out, label %sweepnext
sweepnext:
  %wnp = getelementptr inbounds i64, ptr %wp, i64 5
  %wn = load i64, ptr %wnp, align 8
  br label %sweeploop
install:
  %x = phi i64 [ %e, %pop ], [ %r, %scanlook ], [ %fr, %carve ]
  %xp = inttoptr i64 %x to ptr
  store i64 0, ptr %xp, align 8
  %x1 = getelementptr inbounds i64, ptr %xp, i64 1
  store i64 0, ptr %x1, align 8
  %x2 = getelementptr inbounds i64, ptr %xp, i64 2
  store atomic i64 0, ptr %x2 seq_cst, align 8
  %x3 = getelementptr inbounds i64, ptr %xp, i64 3
  store i64 0, ptr %x3, align 8
  store i64 %x, ptr %curp, align 8
  %xb = add i64 %x, 64
  store i64 %xb, ptr %bumpp, align 8
  %xe = add i64 %x, 1048576
  store i64 %xe, ptr %bendp, align 8
  br label %out
out:
  ret void
}

; The fast paths of alloc and free make no call, so they keep no register: the
; paths that ask for memory are functions of their own, entered by a jump.
; (With them inside, rg_alloc saved and restored seven registers at every
; call: 70 instructions for a block, 96 blocks for a record of the measure of
; item 15; the list of 100 records was 12% slower than before the runs.)

; A block (its address, not the address after the class word) freed by a
; thread that is not its owner goes on the remote list of the owner.
define internal void @rg_remote_push(i64 %blk, i64 %owner) noinline {
entry:
  %ol = shl i64 %owner, 3
  %hp = getelementptr inbounds [136 x i64], ptr @rg_remote, i64 0, i64 %ol
  %bp = inttoptr i64 %blk to ptr
  %np = getelementptr inbounds i64, ptr %bp, i64 1
  br label %loop
loop:
  %old = load atomic i64, ptr %hp seq_cst, align 8
  store i64 %old, ptr %np, align 8
  %r = cmpxchg ptr %hp, i64 %old, i64 %blk seq_cst seq_cst
  %ok = extractvalue { i64, i1 } %r, 1
  br i1 %ok, label %done, label %loop
done:
  ret void
}

; The blocks other threads freed for slot s go to the lists of their classes.
; 1 when the list of class c then holds a block.
define internal i1 @rg_remote_take(i64 %s, i64 %c) noinline {
entry:
  %sl = shl i64 %s, 3
  %hp = getelementptr inbounds [136 x i64], ptr @rg_remote, i64 0, i64 %sl
  %peek = load atomic i64, ptr %hp monotonic, align 8
  %none = icmp eq i64 %peek, 0
  br i1 %none, label %look, label %take
take:
  %first = atomicrmw xchg ptr %hp, i64 0 seq_cst
  %so = mul i64 %s, 48
  br label %loop
loop:
  %blk = phi i64 [ %first, %take ], [ %next, %push ]
  %end = icmp eq i64 %blk, 0
  br i1 %end, label %look, label %push
push:
  %bp = inttoptr i64 %blk to ptr
  %np = getelementptr inbounds i64, ptr %bp, i64 1
  %next = load i64, ptr %np, align 8
  %hdr = load i64, ptr %bp, align 8
  %bc = and i64 %hdr, 63
  %li = add i64 %so, %bc
  %lp = getelementptr inbounds [816 x i64], ptr @rg_free_lists, i64 0, i64 %li
  %head = load i64, ptr %lp, align 8
  store i64 %head, ptr %np, align 8
  store i64 %blk, ptr %lp, align 8
  br label %loop
look:
  %so2 = mul i64 %s, 48
  %li2 = add i64 %so2, %c
  %lp2 = getelementptr inbounds [816 x i64], ptr @rg_free_lists, i64 0, i64 %li2
  %h2 = load i64, ptr %lp2, align 8
  %has = icmp ne i64 %h2, 0
  ret i1 %has
}

; A small block of class c for slot s: from the ring, from the list of the
; class, or cut from the run.
define internal i64 @rg_small_take(i64 %s, i64 %c) alwaysinline {
entry:
  %sl = shl i64 %s, 3
  %htp = getelementptr inbounds [136 x i64], ptr @rg_hot, i64 0, i64 %sl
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
  %so = mul i64 %s, 48
  %li = add i64 %so, %c
  %lp = getelementptr inbounds [816 x i64], ptr @rg_free_lists, i64 0, i64 %li
  %shead = load i64, ptr %lp, align 8
  %snone = icmp eq i64 %shead, 0
  br i1 %snone, label %scut, label %spop
spop:
  %shp = inttoptr i64 %shead to ptr
  %snp = getelementptr inbounds i8, ptr %shp, i64 8
  %snext = load i64, ptr %snp, align 8
  store i64 %snext, ptr %lp, align 8
  %su = add i64 %shead, 8
  ret i64 %su
scut:
  %size = call i64 @rg_block_size(i64 %c)
  %sbp = getelementptr inbounds [136 x i64], ptr @rg_sbump, i64 0, i64 %sl
  %sep = getelementptr inbounds [136 x i64], ptr @rg_sbump_end, i64 0, i64 %sl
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
  %scurp = getelementptr inbounds [136 x i64], ptr @rg_cur_run, i64 0, i64 %sl
  %scur = load i64, ptr %scurp, align 8
  %scp = inttoptr i64 %scur to ptr
  %scut0 = load i64, ptr %scp, align 8
  %scut1 = add i64 %scut0, 1
  store i64 %scut1, ptr %scp, align 8
  %sr = add i64 %sb, 8
  ret i64 %sr
}

; The run of the slot is full: blocks that other threads gave back, a run to
; cut from, or blocks in the list.
define internal i64 @rg_small_slow(i64 %s, i64 %c) noinline {
entry:
  %got = call i1 @rg_remote_take(i64 %s, i64 %c)
  br i1 %got, label %again, label %run
run:
  call void @rg_small_next_run(i64 %s, i64 %c)
  br label %again
again:
  %r = call i64 @rg_small_take(i64 %s, i64 %c)
  ret i64 %r
}

; A large block of class c (size bytes) for slot s: from the list of the class,
; or cut from the chunk.
define internal i64 @rg_large_take(i64 %s, i64 %c, i64 %size) alwaysinline {
entry:
  %sl = shl i64 %s, 3
  %so = mul i64 %s, 48
  %li = add i64 %so, %c
  %lp = getelementptr inbounds [816 x i64], ptr @rg_free_lists, i64 0, i64 %li
  %head = load i64, ptr %lp, align 8
  %empty = icmp eq i64 %head, 0
  br i1 %empty, label %fresh, label %reuse
reuse:
  %hp = inttoptr i64 %head to ptr
  %np = getelementptr inbounds i8, ptr %hp, i64 8
  %next = load i64, ptr %np, align 8
  store i64 %next, ptr %lp, align 8
  %u = add i64 %head, 8
  ret i64 %u
fresh:
  %rhp = getelementptr inbounds [136 x i64], ptr @rg_remote, i64 0, i64 %sl
  %rh = load atomic i64, ptr %rhp monotonic, align 8
  %given = icmp ne i64 %rh, 0
  br i1 %given, label %back, label %bump
back:
  %again = tail call i64 @rg_large_back(i64 %s, i64 %c, i64 %size)
  ret i64 %again
bump:
  %bpp = getelementptr inbounds [136 x i64], ptr @rg_bump, i64 0, i64 %sl
  %epp = getelementptr inbounds [136 x i64], ptr @rg_bump_end, i64 0, i64 %sl
  %b = load i64, ptr %bpp, align 8
  %e = load i64, ptr %epp, align 8
  %nb = add i64 %b, %size
  %fits = icmp ule i64 %nb, %e
  br i1 %fits, label %cut, label %grow
grow:
  %slow = tail call i64 @rg_large_slow(i64 %s, i64 %c, i64 %size)
  ret i64 %slow
cut:
  store i64 %nb, ptr %bpp, align 8
  %bp = inttoptr i64 %b to ptr
  %owner = shl i64 %s, 16
  %hdr = or i64 %c, %owner
  store i64 %hdr, ptr %bp, align 8
  %r = add i64 %b, 8
  ret i64 %r
}

; Other threads gave blocks back to slot s: they go to its lists, then a large
; block of class c is taken again.
define internal i64 @rg_large_back(i64 %s, i64 %c, i64 %size) noinline {
  %got = call i1 @rg_remote_take(i64 %s, i64 %c)
  %r = call i64 @rg_large_take(i64 %s, i64 %c, i64 %size)
  ret i64 %r
}

; The chunk of the slot has no room: a new chunk from the PAL, joined to the
; old one when it is next to it.
define internal i64 @rg_large_slow(i64 %s, i64 %c, i64 %size) noinline {
entry:
  %sl = shl i64 %s, 3
  %bpp = getelementptr inbounds [136 x i64], ptr @rg_bump, i64 0, i64 %sl
  %epp = getelementptr inbounds [136 x i64], ptr @rg_bump_end, i64 0, i64 %sl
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
  %r = call i64 @rg_large_take(i64 %s, i64 %c, i64 %size)
  ret i64 %r
}

; alloc (n): the address of n usable bytes, 8-aligned; not zeroed.
define i64 @rg_alloc(i64 %n) {
entry:
  %c = call i64 @rg_class(i64 %n)
  %s = call i64 @rg_slot()
  %sl = shl i64 %s, 3
  %abp = getelementptr inbounds [136 x i64], ptr @rg_alloc_bytes, i64 0, i64 %sl
  %abv = load i64, ptr %abp, align 8
  %abn = add i64 %abv, %n
  store i64 %abn, ptr %abp, align 8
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

; The first small block a slot frees: its rings are made, then the block is freed.
define internal void @rg_free_first(i64 %p, i64 %s) noinline {
  %t = call i64 @rg_hot_table(i64 %s)
  call void @rg_free(i64 %p)
  ret void
}

; free (address from alloc). A large block goes to the list of its class, or
; to the remote list of its owner when another thread made it. A small block
; goes into the ring of its class. The block that leaves the ring (the oldest,
; when the ring is full) gets its mark and is counted by its run when the run
; cuts in order and is not the run this slot cuts from now; the run is new
; again when its last block is counted. Else it goes to the list of its class
; (the remote list of the run's owner when that is another thread): a block of
; a run kept by the lists, and a block of the run being cut, which lived for a
; moment and is given again before new memory is cut, at an address of that
; same run.
; Why (FINDINGS E215, 1.1.68.145): a block of the run being cut that left the
; ring was counted by its run and waited for the last block of the run, which
; a structure that grows keeps live. Each put of a persistent map frees the old
; path, which the put before made in the run being cut: about 71 blocks of 48
; bytes at 40 000 keys, more than the ring holds, and the excess was cut anew
; at each put. A map of n keys took 330 bytes a key at 40 000 and 620 at
; 320 000; it takes 330 at both now. A run whose blocks went to the list is
; never whole again while one of them is in it (its count does not reach its
; cut), so the bump of a run never gives a block a list holds. A run left with
; none in a list is still new again when a structure made in it is freed whole
; (the records of tests/cases/perf/many_small_records_cost_the_same_in_each_round:
; when every block that left the ring went to the lists, the rounds of 20 000
; records took four times those of 1 000).
define void @rg_free(i64 %p) {
entry:
  %blk0 = sub i64 %p, 8
  %bp0 = inttoptr i64 %blk0 to ptr
  %hdr = load i64, ptr %bp0, align 8
  %c = and i64 %hdr, 63
  %s = call i64 @rg_slot()
  %is_small = icmp ule i64 %c, 17
  br i1 %is_small, label %small, label %listed
small:
  %sl = shl i64 %s, 3
  %htp = getelementptr inbounds [136 x i64], ptr @rg_hot, i64 0, i64 %sl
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
  %bp = inttoptr i64 %blk to ptr
  %run = and i64 %blk, -1048576
  %rp = inttoptr i64 %run to ptr
  %modep = getelementptr inbounds i64, ptr %rp, i64 3
  %mode = load i64, ptr %modep, align 8
  %inorder = icmp eq i64 %mode, 0
  %ecurp = getelementptr inbounds [136 x i64], ptr @rg_cur_run, i64 0, i64 %sl
  %ecur = load i64, ptr %ecurp, align 8
  %eold = icmp ne i64 %ecur, %run
  %counted = and i1 %inorder, %eold
  br i1 %counted, label %mark, label %listold
mark:
  %marked = or i64 %c, 256
  store i64 %marked, ptr %bp, align 8
  %ownp = getelementptr inbounds i64, ptr %rp, i64 4
  %own = load i64, ptr %ownp, align 8
  %mine = icmp eq i64 %own, %s
  %ffp = getelementptr inbounds i64, ptr %rp, i64 2
  br i1 %mine, label %count, label %foreign
foreign:
  %old = atomicrmw add ptr %ffp, i64 1 seq_cst
  ret void
count:
  %flp = getelementptr inbounds i64, ptr %rp, i64 1
  %fl0 = load i64, ptr %flp, align 8
  %fl1 = add i64 %fl0, 1
  store i64 %fl1, ptr %flp, align 8
  %ff = load atomic i64, ptr %ffp seq_cst, align 8
  %tot = add i64 %fl1, %ff
  %cut = load i64, ptr %rp, align 8
  %all = icmp eq i64 %tot, %cut
  br i1 %all, label %renew, label %out
renew:
  %curp = getelementptr inbounds [136 x i64], ptr @rg_cur_run, i64 0, i64 %sl
  %cur = load i64, ptr %curp, align 8
  %iscur = icmp eq i64 %cur, %run
  br i1 %iscur, label %reset, label %queue
reset:
  store i64 0, ptr %rp, align 8
  store i64 0, ptr %flp, align 8
  store atomic i64 0, ptr %ffp seq_cst, align 8
  %first = add i64 %run, 64
  %bumpp = getelementptr inbounds [136 x i64], ptr @rg_sbump, i64 0, i64 %sl
  store i64 %first, ptr %bumpp, align 8
  ret void
queue:
  store i64 2, ptr %modep, align 8
  %empp = getelementptr inbounds [136 x i64], ptr @rg_runs_empty, i64 0, i64 %sl
  %emp = load i64, ptr %empp, align 8
  %nep = getelementptr inbounds i64, ptr %rp, i64 6
  store i64 %emp, ptr %nep, align 8
  store i64 %run, ptr %empp, align 8
  ret void
out:
  ret void
listold:
  %lownp = getelementptr inbounds i64, ptr %rp, i64 4
  %lown = load i64, ptr %lownp, align 8
  %lmine = icmp eq i64 %lown, %s
  br i1 %lmine, label %listmine, label %listremote
listremote:
  tail call void @rg_remote_push(i64 %blk, i64 %lown)
  ret void
listmine:
  %so2 = mul i64 %s, 48
  %li2 = add i64 %so2, %c
  %lp2 = getelementptr inbounds [816 x i64], ptr @rg_free_lists, i64 0, i64 %li2
  %head2 = load i64, ptr %lp2, align 8
  %np2 = getelementptr inbounds i64, ptr %bp, i64 1
  store i64 %head2, ptr %np2, align 8
  store i64 %blk, ptr %lp2, align 8
  ret void
listed:
  %lgown = lshr i64 %hdr, 16
  %ownmine = icmp eq i64 %lgown, %s
  br i1 %ownmine, label %largemine, label %largeremote
largeremote:
  tail call void @rg_remote_push(i64 %blk0, i64 %lgown)
  ret void
largemine:
  %so = mul i64 %s, 48
  %li = add i64 %so, %c
  %lp = getelementptr inbounds [816 x i64], ptr @rg_free_lists, i64 0, i64 %li
  %head = load i64, ptr %lp, align 8
  %np = inttoptr i64 %p to ptr
  store i64 %head, ptr %np, align 8
  store i64 %blk0, ptr %lp, align 8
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

; Copy (overlapping regions too) and fill, for any target (no libc). They
; are "no-builtins" so LLVM does not turn their loops into memcpy calls.
define void @rg_copy(i64 %dst, i64 %src, i64 %n) #0 {
entry:
  %d = inttoptr i64 %dst to ptr
  %s = inttoptr i64 %src to ptr
  %back = icmp ugt i64 %dst, %src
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
