; ============================================================
; src/main/runtime/core/value.ll
; Values and heap objects (ADR-0013, docs/etc/runtime_contract.md).
;
; A value is one i64 word: a tagged Int (2n + 1), False (2), True (6),
; Unit (0), or the address of a heap object (nonzero, low 3 bits 0).
;
; A block holds its count of holders in the word before it (block - 8); a count with the
; immortal bit (`rg_repr_immortal_bit`) is a block of the pool, in read-only memory: it is never
; written nor freed. The kind of a block is the low byte of its first word (07, A139):
;   0  Real (word 0, w1 = IEEE-754 bits) or a number beyond 63 bits (word 2^63, w1 = value)
;   1  Text: [1][length][bytes ...]
;   2  List: [2][value vector header][index of the first element]
;   3  Tuple: [3 | parts << 8][part 0][part 1] ...
;   4  Constructor: [4 | parts << 8 | place << 32][address of the text of its name][part 0] ...
;   5  Tensor: [5 | axes << 8 | kind << 32][address of its data][size of each axis] (tensor.ll)
;   6  Function value: [6 | captured << 8 | parameters waited << 32][code][captured 0] ...
;   7  A range of places offered (ranges.ll, its own words), 8 queue (agents.ll): [kind][w1][w2]
; A vector header is four words {cap, data, len, rc}. cap = 0 with data /= 0
; means the data is not owned.
;
; Ownership: constructors take the values they are given; accessors give a
; new reference (+1) and leave their argument alone; drop at zero frees the
; object and drops its parts.
; ============================================================

declare i64 @rg_at_let_go()
declare i64 @llvm.vector.reduce.and.v8i64(<8 x i64>)
declare void @rg_record_count(i64)
declare i1 @rg_t_counted(i64)
declare i64 @rg_t_len(i64)
declare i64 @rg_alloc(i64)
declare void @rg_free(i64)
declare i64 @rg_alloc_size(i64)
declare void @rg_copy(i64, i64, i64)
declare i64 @__rg_pal_write(i64, i64, i64)
declare void @__rg_pal_exit(i64)
declare void @__rg_pal_yield()

declare void @rg_live_add(i64)
declare void @rg_rc_inc(i64)
declare i64 @rg_rc_dec(i64)

; ── Words ────────────────────────────────────────────────────

define i64 @rg_ld(i64 %a) alwaysinline {
  %p = inttoptr i64 %a to ptr
  %v = load i64, ptr %p, align 8
  ret i64 %v
}

define void @rg_st(i64 %a, i64 %v) alwaysinline {
  %p = inttoptr i64 %a to ptr
  store i64 %v, ptr %p, align 8
  ret void
}

define i64 @rg_ldb(i64 %a) alwaysinline {
  %p = inttoptr i64 %a to ptr
  %b = load i8, ptr %p, align 1
  %v = zext i8 %b to i64
  ret i64 %v
}

; The 32 bits at address a, with no sign.
define i64 @rg_ld32(i64 %a) alwaysinline {
  %p = inttoptr i64 %a to ptr
  %v = load i32, ptr %p, align 1
  %z = zext i32 %v to i64
  ret i64 %z
}

; The bytes of the C string at p, without the 0 that ends it.
define i64 @rg_cstrlen(i64 %p) {
entry:
  br label %loop
loop:
  %n = phi i64 [ 0, %entry ], [ %n1, %loop ]
  %a = add i64 %p, %n
  %c = call i64 @rg_ldb(i64 %a)
  %n1 = add i64 %n, 1
  %z = icmp eq i64 %c, 0
  br i1 %z, label %done, label %loop
done:
  ret i64 %n
}

; Whether the C strings at x and y are the same text.
define i1 @rg_cstr_equal(i64 %x, i64 %y) {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %next ]
  %xa = add i64 %x, %i
  %ya = add i64 %y, %i
  %xc = call i64 @rg_ldb(i64 %xa)
  %yc = call i64 @rg_ldb(i64 %ya)
  %eq = icmp eq i64 %xc, %yc
  br i1 %eq, label %next, label %no
next:
  %z = icmp eq i64 %xc, 0
  %i1 = add i64 %i, 1
  br i1 %z, label %yes, label %loop
yes:
  ret i1 true
no:
  ret i1 false
}

define void @rg_stb(i64 %a, i64 %v) alwaysinline {
  %p = inttoptr i64 %a to ptr
  %b = trunc i64 %v to i8
  store i8 %b, ptr %p, align 1
  ret void
}

define i1 @rg_is_heap(i64 %v) alwaysinline {
  %nz = icmp ne i64 %v, 0
  %low = and i64 %v, 7
  %al = icmp eq i64 %low, 0
  %r = and i1 %nz, %al
  ret i1 %r
}

; 1 when v is a Char: the low bits of its word are the mark no other word has.
define i1 @rg_is_char(i64 %v) alwaysinline {
  %mask = call i64 @rg_repr_low_mask()
  %mark = call i64 @rg_repr_char_mark()
  %low = and i64 %v, %mask
  %r = icmp eq i64 %low, %mark
  ret i1 %r
}

; The kind of a block: the low byte of its first word.
define i64 @rg_tag(i64 %o) alwaysinline {
  %p = inttoptr i64 %o to ptr
  %w = load i64, ptr %p, align 8
  %r = and i64 %w, 255
  ret i64 %r
}

; 1 when v is a heap object with tag t.
define i1 @rg_has_tag(i64 %v, i64 %t) alwaysinline {
entry:
  %h = call i1 @rg_is_heap(i64 %v)
  br i1 %h, label %test, label %no
test:
  %tag = call i64 @rg_tag(i64 %v)
  %eq = icmp eq i64 %tag, %t
  ret i1 %eq
no:
  ret i1 false
}

define i64 @rg_w1(i64 %o) alwaysinline {
  %a = add i64 %o, 8
  %v = call i64 @rg_ld(i64 %a)
  ret i64 %v
}

define i64 @rg_w2(i64 %o) alwaysinline {
  %a = add i64 %o, 16
  %v = call i64 @rg_ld(i64 %a)
  ret i64 %v
}

define i64 @rg_int(i64 %n) alwaysinline {
  %s = shl i64 %n, 1
  %t = or i64 %s, 1
  ret i64 %t
}

define i64 @rg_bool(i1 %c) alwaysinline {
  %r = select i1 %c, i64 6, i64 2
  ret i64 %r
}

; ── Errors ───────────────────────────────────────────────────

@rg_msg_rterr = private constant [15 x i8] c"runtime error: "
@rg_msg_nl = private constant [1 x i8] c"\0A"

; The stop of a program: of threads that stop at once, the first writes its message and ends the program, and the others wait for that
; end and write nothing. Which one is the first is the first met as the program runs, whatever its place in a group: one that waited for
; the pieces written before it would say nothing at all when one of them never ends.
@rg_stopped = internal global i64 0, align 8

define void @rg_stop_begins() {
entry:
  %was = atomicrmw xchg ptr @rg_stopped, i64 1 seq_cst
  %first = icmp eq i64 %was, 0
  br i1 %first, label %mine, label %other
mine:
  ret void
other:
  call void @__rg_pal_yield()
  br label %other
}

; fatal at (at, its length, why, its length): writes "runtime error: ", the place in the source, why and
; a newline to standard error, and ends the program with status 1.
define void @rg_fatal_at(ptr %at, i64 %alen, ptr %why, i64 %wlen) noreturn {
  call void @rg_stop_begins()
  %pre = ptrtoint ptr @rg_msg_rterr to i64
  %w1 = call i64 @__rg_pal_write(i64 2, i64 %pre, i64 15)
  %a = ptrtoint ptr %at to i64
  %w2 = call i64 @__rg_pal_write(i64 2, i64 %a, i64 %alen)
  %y = ptrtoint ptr %why to i64
  %w3 = call i64 @__rg_pal_write(i64 2, i64 %y, i64 %wlen)
  %nl = ptrtoint ptr @rg_msg_nl to i64
  %w4 = call i64 @__rg_pal_write(i64 2, i64 %nl, i64 1)
  call void @__rg_pal_exit(i64 1)
  unreachable
}

; fatal (message, length): writes "runtime error: <message>" to standard
; error, then a newline, and ends the program with status 1.
define void @rg_fatal(ptr %msg, i64 %len) noreturn {
  call void @rg_stop_begins()
  %pre = ptrtoint ptr @rg_msg_rterr to i64
  %w1 = call i64 @__rg_pal_write(i64 2, i64 %pre, i64 15)
  %m = ptrtoint ptr %msg to i64
  %w2 = call i64 @__rg_pal_write(i64 2, i64 %m, i64 %len)
  %nl = ptrtoint ptr @rg_msg_nl to i64
  %w3 = call i64 @__rg_pal_write(i64 2, i64 %nl, i64 1)
  call void @__rg_pal_exit(i64 1)
  unreachable
}

; fatal count (before, its length, n, after, its length): writes "runtime error: ", the text before,
; n in decimal, the text after and a newline to standard error, and ends the
; program with status 1. It allocates nothing: it says what the system no longer gives.
define void @rg_fatal_count(ptr %pre, i64 %plen, i64 %n, ptr %post, i64 %qlen) noreturn {
entry:
  %buf = alloca [24 x i8], align 1
  call void @rg_stop_begins()
  %rt = ptrtoint ptr @rg_msg_rterr to i64
  %w1 = call i64 @__rg_pal_write(i64 2, i64 %rt, i64 15)
  %pa = ptrtoint ptr %pre to i64
  %w2 = call i64 @__rg_pal_write(i64 2, i64 %pa, i64 %plen)
  %neg = icmp slt i64 %n, 0
  %less = sub i64 0, %n
  %m = select i1 %neg, i64 %less, i64 %n
  br label %digit
digit:
  %i = phi i64 [ 24, %entry ], [ %i1, %digit ]
  %v = phi i64 [ %m, %entry ], [ %q, %digit ]
  %q = udiv i64 %v, 10
  %d = urem i64 %v, 10
  %i1 = sub i64 %i, 1
  %dp = getelementptr inbounds [24 x i8], ptr %buf, i64 0, i64 %i1
  %d8 = trunc i64 %d to i8
  %ch = add i8 %d8, 48
  store i8 %ch, ptr %dp, align 1
  %more = icmp ne i64 %q, 0
  br i1 %more, label %digit, label %sign
sign:
  %i2 = sub i64 %i1, 1
  %mp = getelementptr inbounds [24 x i8], ptr %buf, i64 0, i64 %i2
  store i8 45, ptr %mp, align 1
  %at = select i1 %neg, i64 %i2, i64 %i1
  %sp = getelementptr inbounds [24 x i8], ptr %buf, i64 0, i64 %at
  %sa = ptrtoint ptr %sp to i64
  %len = sub i64 24, %at
  %w3 = call i64 @__rg_pal_write(i64 2, i64 %sa, i64 %len)
  %qa = ptrtoint ptr %post to i64
  %w4 = call i64 @__rg_pal_write(i64 2, i64 %qa, i64 %qlen)
  %nl = ptrtoint ptr @rg_msg_nl to i64
  %w5 = call i64 @__rg_pal_write(i64 2, i64 %nl, i64 1)
  call void @__rg_pal_exit(i64 1)
  unreachable
}

; ── Objects and vectors ──────────────────────────────────────

; A new object [tag word, w1, w2] with one reference.
define i64 @rg_obj(i64 %tagword, i64 %w1, i64 %w2) {
  %b = call i64 @rg_alloc(i64 32)
  call void @rg_st(i64 %b, i64 1)
  %o = add i64 %b, 8
  call void @rg_st(i64 %o, i64 %tagword)
  %a1 = add i64 %o, 8
  call void @rg_st(i64 %a1, i64 %w1)
  %a2 = add i64 %o, 16
  call void @rg_st(i64 %a2, i64 %w2)
  call void @rg_live_add(i64 1)
  ret i64 %o
}

define i64 @rg_rc(i64 %o) alwaysinline {
  %a = sub i64 %o, 8
  %v = call i64 @rg_ld(i64 %a)
  ret i64 %v
}

; A vector header {cap, data, len, rc = 1} with room for cap items of
; `size` bytes (no data block when cap is 0).
define i64 @rg_vec(i64 %cap, i64 %len, i64 %size) {
entry:
  %h = call i64 @rg_alloc(i64 32)
  %has = icmp sgt i64 %cap, 0
  br i1 %has, label %data, label %set
data:
  %bytes = mul i64 %cap, %size
  %d0 = call i64 @rg_alloc(i64 %bytes)
  br label %set
set:
  %d = phi i64 [ 0, %entry ], [ %d0, %data ]
  call void @rg_st(i64 %h, i64 %cap)
  %a1 = add i64 %h, 8
  call void @rg_st(i64 %a1, i64 %d)
  %a2 = add i64 %h, 16
  call void @rg_st(i64 %a2, i64 %len)
  %a3 = add i64 %h, 24
  call void @rg_st(i64 %a3, i64 1)
  ret i64 %h
}

define i64 @rg_vcap(i64 %h) alwaysinline {
  %v = call i64 @rg_ld(i64 %h)
  ret i64 %v
}

define i64 @rg_vdata(i64 %h) alwaysinline {
  %a = add i64 %h, 8
  %v = call i64 @rg_ld(i64 %a)
  ret i64 %v
}

define i64 @rg_vlen(i64 %h) alwaysinline {
  %a = add i64 %h, 16
  %v = call i64 @rg_ld(i64 %a)
  ret i64 %v
}

define void @rg_vset_len(i64 %h, i64 %n) alwaysinline {
  %a = add i64 %h, 16
  call void @rg_st(i64 %a, i64 %n)
  ret void
}

define i64 @rg_vrc(i64 %h) alwaysinline {
  %a = add i64 %h, 24
  %v = call i64 @rg_ld(i64 %a)
  ret i64 %v
}

define void @rg_vretain(i64 %h) {
  %a = add i64 %h, 24
  call void @rg_rc_inc(i64 %a)
  ret void
}

; ── clone and drop ───────────────────────────────────────────

; clone_slot (value): one more reference; the same word.
define i64 @rg_clone(i64 %v) {
entry:
  %h = call i1 @rg_is_heap(i64 %v)
  br i1 %h, label %inc, label %done
inc:
  %a = sub i64 %v, 8
  call void @rg_rc_inc(i64 %a)
  br label %done
done:
  ret i64 %v
}

; drop_val (value): one reference less; at zero the children are dropped and
; the object is freed. Gives 0.
; The path for a value that keeps another holder makes no call, so it saves no
; register; the last holder goes to rg_drop_last by a jump. (With the two in
; one function every drop would pay the registers of the freeing path.)
define i64 @rg_drop(i64 %v) {
entry:
  %h = call i1 @rg_is_heap(i64 %v)
  br i1 %h, label %dec, label %done
dec:
  %a = sub i64 %v, 8
  %rc1 = call i64 @rg_rc_dec(i64 %a)
  %last = icmp sle i64 %rc1, 0
  br i1 %last, label %kids, label %done
kids:
  %r = tail call i64 @rg_drop_last(i64 %v)
  ret i64 %r
done:
  ret i64 0
}

; The two entries that follow are here, and not in core/entries.ll, so that rg_drop_last is called from this file alone: seen from another
; file, each of its calls takes 5 instructions more.

; value end (v): the block v, which has one holder at most, as the build knows, is let go with all it holds alone. How many holders it has is
; not asked, only whether it is of the pool: a constructor with no parts and a function value that holds nothing are one block for every value of
; them, and stay.
define i64 @rg_value_end(i64 %v) {
entry:
  %ca = sub i64 %v, 8
  %cp = inttoptr i64 %ca to ptr
  %c = load atomic i64, ptr %cp monotonic, align 8
  %imm = call i64 @rg_repr_immortal_bit()
  %ib = and i64 %c, %imm
  %pool = icmp ne i64 %ib, 0
  br i1 %pool, label %done, label %last
last:
  %at1 = call i64 @rg_at_let_go()
  call void @rg_record_count(i64 %at1)
  fence acquire
  %r = tail call i64 @rg_drop_last(i64 %v)
  ret i64 %r
done:
  ret i64 0
}

; value own end (v): the same of a block that is of no pool, as its type says: no word of it is read before it is let go.
define i64 @rg_value_own_end(i64 %v) {
  %at2 = call i64 @rg_at_let_go()
  call void @rg_record_count(i64 %at2)
  fence acquire
  %r = tail call i64 @rg_drop_last(i64 %v)
  ret i64 %r
}

; ── A value let go by its last holder ──
; Its parts have one holder less each, and those that were held by it alone are let go in their turn.
; The blocks that wait for their turn are a list of their own: the count of holders of a dead block is
; read by nobody, so that word holds the next one that waits (0 at the end). It takes no stack and no
; memory, whatever the depth of the value: a program that makes a chain with a loop of tail calls
; (FR-COMP-004) lets it go in the same constant stack, on every target. A walk that calls itself for
; each part would take a frame for each link.
;
; The items of a list, a queue or a tensor of values may be any number. Each is let go, with all it
; held, before the next is looked at, so its block is touched once and is given again while it is near.
; When one of them waits for its turn, the dead block that held them keeps where their walk is: its first
; word the items left, its second the block they lie in. Bit 0 of the word that names it in the list (no
; block has it) says so. What holds nothing never waits, so a list of numbers or texts goes in one loop.
; No type says that a list of numbers holds no block, for an Int past 63 bits is one. So each item is asked; and after one that is no
; block, those before it eight at a time.

; The items the walk asks together: as many as the words of one line of memory. Tried on 2026-12-28 beside 4, 16, 32 and 64 (x86-64): lists
; of 15 to 40 numbers take the fewest instructions with 4 or 8, and one of 800 000 made and let go takes 254, 240, 221, 212 and 227 microseconds
; with 4, 8, 16, 32 and 64, and 510 asked one by one.
define internal i64 @rg_items_together() alwaysinline {
  ret i64 8
}

; Whether the eight words at address a are known to be no blocks: a low bit, clear in the address of every block, is set in all of
; them. All numbers have one in common, and all characters another; of words of both, as of a block among them, it says no, and each
; is asked by itself.
define internal i1 @rg_words_plain(i64 %a) alwaysinline {
  %p = inttoptr i64 %a to ptr
  %w = load <8 x i64>, ptr %p, align 8
  %all = call i64 @llvm.vector.reduce.and.v8i64(<8 x i64> %w)
  %mask = call i64 @rg_repr_low_mask()
  %common = and i64 %all, %mask
  %r = icmp ne i64 %common, 0
  ret i1 %r
}

; One holder less of the word v. True when that was its last holder and it holds something, so it waits for its turn; a text
; holds nothing and is freed where it is met.
define internal i1 @rg_part_waits(i64 %v) alwaysinline {
entry:
  %h = call i1 @rg_is_heap(i64 %v)
  br i1 %h, label %dec, label %stays
dec:
  %a = sub i64 %v, 8
  %left = call i64 @rg_rc_dec(i64 %a)
  %last = icmp sle i64 %left, 0
  br i1 %last, label %dead, label %stays
dead:
  %t = call i64 @rg_tag(i64 %v)
  %text = icmp eq i64 %t, 1
  br i1 %text, label %free, label %waits
free:
  call void @rg_free(i64 %a)
  call void @rg_live_add(i64 -1)
  ret i1 false
waits:
  ret i1 true
stays:
  ret i1 false
}

; The same, w the first block that waits. Gives the first that waits then: v when it waits.
define internal i64 @rg_let_part(i64 %v, i64 %w) alwaysinline {
entry:
  %d = call i1 @rg_part_waits(i64 %v)
  br i1 %d, label %wait, label %done
wait:
  %a = sub i64 %v, 8
  call void @rg_st(i64 %a, i64 %w)
  br label %done
done:
  %r = phi i64 [ %w, %entry ], [ %v, %wait ]
  ret i64 %r
}

; The parts of constructor o with reals: one holder less of each that is no real. It is apart, so a
; block with no real pays none of its registers.
define internal i64 @rg_let_marked(i64 %o, i64 %w) noinline {
entry:
  %marks = call i64 @rg_marks(i64 %o)
  %n = call i64 @rg_parts_n(i64 %o)
  %base = call i64 @rg_parts_at(i64 %o)
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %next ]
  %q = phi i64 [ %w, %entry ], [ %q1, %next ]
  %more = icmp ult i64 %i, %n
  br i1 %more, label %body, label %done
body:
  %real = call i1 @rg_marked(i64 %marks, i64 %i)
  br i1 %real, label %next, label %part
part:
  %off = shl i64 %i, 3
  %pa = add i64 %base, %off
  %pv = call i64 @rg_ld(i64 %pa)
  %qp = call i64 @rg_let_part(i64 %pv, i64 %q)
  br label %next
next:
  %q1 = phi i64 [ %q, %body ], [ %qp, %part ]
  %i1 = add i64 %i, 1
  br label %loop
done:
  ret i64 %q
}

; The dead tensor o has one holder less of what its elements lie in. Gives how many words are to be walked when that was the
; last and they are values, and 0 when nothing is left to walk: the elements come after the count of the data, which is one more
; word of the walk and no value now (0).
define internal i64 @rg_elements_begun(i64 %o) noinline {
entry:
  %d = call i64 @rg_w1(i64 %o)
  %b = sub i64 %d, 8
  %tl = call i64 @rg_rc_dec(i64 %b)
  %last = icmp sle i64 %tl, 0
  br i1 %last, label %elements, label %none
elements:
  %held = call i1 @rg_t_counted(i64 %o)
  br i1 %held, label %values, label %numbers
values:
  %n = call i64 @rg_t_len(i64 %o)
  %n1 = add i64 %n, 1
  ret i64 %n1
numbers:
  call void @rg_free(i64 %b)
  ret i64 0
none:
  ret i64 0
}

; The last holder of a value let it go. A text holds nothing: it is freed here, and pays no register of
; the walk, which is given the header read here.
define internal i64 @rg_drop_last(i64 %v) noinline {
entry:
  %h = call i64 @rg_ld(i64 %v)
  %t = and i64 %h, 255
  %text = icmp eq i64 %t, 1
  br i1 %text, label %free, label %walk
free:
  %a = sub i64 %v, 8
  call void @rg_free(i64 %a)
  call void @rg_live_add(i64 -1)
  ret i64 0
walk:
  %r = tail call i64 @rg_drop_walk(i64 %v, i64 %h)
  ret i64 %r
}

; The dead value v and all that is held by it alone: each let go in its turn. A tuple, a constructor and
; a function value let go each of their parts (their header says how many). Only a constructor may hold
; a real in its 64 bits, which is no value to let go: its form says so in one word (common/repr), asked
; once for the block. `head` is the header of v.
define internal i64 @rg_drop_walk(i64 %v, i64 %head) noinline {
entry:
  br label %block
block:
  %o = phi i64 [ %v, %entry ], [ %w1, %dead ], [ %e, %item ]
  %w = phi i64 [ 0, %entry ], [ %w2, %dead ], [ %me, %item ]
  %h = phi i64 [ %head, %entry ], [ %hd, %dead ], [ %hi, %item ]
  %t = and i64 %h, 255
  switch i64 %t, label %free [ i64 2, label %items
                               i64 3, label %tuple
                               i64 4, label %ctor
                               i64 5, label %tensor
                               i64 6, label %closure
                               i64 8, label %queue ]
ctor:
  %f = call i64 @rg_ctor_form(i64 %o)
  %co = call i64 @rg_repr_form_count_offset()
  %ca = add i64 %f, %co
  %k = call i64 @rg_ld(i64 %ca)
  %reals = icmp ne i64 %k, 0
  %cpo = call i64 @rg_repr_ctor_parts_offset()
  br i1 %reals, label %marked, label %parts
marked:
  %wm = call i64 @rg_let_marked(i64 %o, i64 %w)
  br label %free
tuple:
  %tpo = call i64 @rg_repr_tuple_parts_offset()
  br label %parts
closure:
  %fpo = call i64 @rg_repr_closure_parts_offset()
  br label %parts
parts:
  ; the kind that led here says where the parts begin
  %from = phi i64 [ %cpo, %ctor ], [ %tpo, %tuple ], [ %fpo, %closure ]
  %n = call i64 @rg_parts_said(i64 %h)
  %base = add i64 %o, %from
  br label %ploop
ploop:
  %i = phi i64 [ 0, %parts ], [ %i1, %pbody ]
  %q = phi i64 [ %w, %parts ], [ %q1, %pbody ]
  %more = icmp ult i64 %i, %n
  br i1 %more, label %pbody, label %free
pbody:
  %off = shl i64 %i, 3
  %pa = add i64 %base, %off
  %pv = call i64 @rg_ld(i64 %pa)
  %q1 = call i64 @rg_let_part(i64 %pv, i64 %q)
  %i1 = add i64 %i, 1
  br label %ploop
queue:
  ; a queue: the text it was closed with (0 while open, and in the place of a reply), and its items
  %ta = add i64 %o, 40
  %txt = call i64 @rg_ld(i64 %ta)
  %wq = call i64 @rg_let_part(i64 %txt, i64 %w)
  br label %items
tensor:
  %te = call i64 @rg_w1(i64 %o)
  %tb = sub i64 %te, 8
  %tn = call i64 @rg_elements_begun(i64 %o)
  %tany = icmp sgt i64 %tn, 0
  br i1 %tany, label %held, label %free
items:
  %wi = phi i64 [ %w, %block ], [ %wq, %queue ]
  %vh = call i64 @rg_w1(i64 %o)
  %vz = icmp eq i64 %vh, 0
  br i1 %vz, label %free, label %vector
vector:
  %vc = add i64 %vh, 24
  %vleft = call i64 @rg_rc_dec(i64 %vc)
  %vlast = icmp sle i64 %vleft, 0
  br i1 %vlast, label %opened, label %free
opened:
  %cap = call i64 @rg_vcap(i64 %vh)
  %vd = call i64 @rg_vdata(i64 %vh)
  %vn = call i64 @rg_vlen(i64 %vh)
  call void @rg_free(i64 %vh)
  %owned = icmp sgt i64 %cap, 0
  br i1 %owned, label %held, label %free
held:
  %hn = phi i64 [ %tn, %tensor ], [ %vn, %opened ]
  %hb = phi i64 [ %tb, %tensor ], [ %vd, %opened ]
  %hw = phi i64 [ %w, %tensor ], [ %wi, %opened ]
  br label %walk
walk:
  ; the items of the dead block ho not let go yet, from the last to the first; wh waits behind it
  %ho = phi i64 [ %o, %held ], [ %back, %again ]
  %left0 = phi i64 [ %hn, %held ], [ %bn, %again ]
  %block1 = phi i64 [ %hb, %held ], [ %bb, %again ]
  %wh = phi i64 [ %hw, %held ], [ %bw, %again ]
  br label %iloop
iloop:
  %left = phi i64 [ %left0, %walk ], [ %left1, %asked ], [ %left1, %plain ], [ %ahead, %group ]
  %any = icmp sgt i64 %left, 0
  br i1 %any, label %ibody, label %iend
ibody:
  %left1 = sub i64 %left, 1
  %ioff = shl i64 %left1, 3
  %ia = add i64 %block1, %ioff
  %e = call i64 @rg_ld(i64 %ia)
  %held1 = call i1 @rg_is_heap(i64 %e)
  br i1 %held1, label %asked, label %plain
asked:
  %waits = call i1 @rg_part_waits(i64 %e)
  br i1 %waits, label %item, label %iloop
plain:
  ; after an item that is no block, where a group ends: a list of blocks never asks of a group
  %gn = call i64 @rg_items_together()
  %gm = sub i64 %gn, 1
  %past = and i64 %left1, %gm
  %edge = icmp eq i64 %past, 0
  br i1 %edge, label %groups, label %iloop
groups:
  %ahead = phi i64 [ %left1, %plain ], [ %below, %group ]
  %gany = icmp sgt i64 %ahead, 0
  br i1 %gany, label %group, label %iend
group:
  %below = sub i64 %ahead, %gn
  %goff = shl i64 %below, 3
  %ga = add i64 %block1, %goff
  %gplain = call i1 @rg_words_plain(i64 %ga)
  br i1 %gplain, label %groups, label %iloop
item:
  call void @rg_st(i64 %ho, i64 %left1)
  %ob = add i64 %ho, 8
  call void @rg_st(i64 %ob, i64 %block1)
  %oa = sub i64 %ho, 8
  call void @rg_st(i64 %oa, i64 %wh)
  %me = or i64 %ho, 1
  %hi = call i64 @rg_ld(i64 %e)
  br label %block
iend:
  call void @rg_free(i64 %block1)
  br label %free
free:
  %d = phi i64 [ %o, %block ], [ %o, %marked ], [ %o, %ploop ], [ %o, %tensor ], [ %o, %items ], [ %o, %vector ], [ %o, %opened ], [ %ho, %iend ]
  %w1 = phi i64 [ %w, %block ], [ %wm, %marked ], [ %q, %ploop ], [ %w, %tensor ], [ %wi, %items ], [ %wi, %vector ], [ %wi, %opened ], [ %wh, %iend ]
  %da = sub i64 %d, 8
  call void @rg_free(i64 %da)
  call void @rg_live_add(i64 -1)
  %end = icmp eq i64 %w1, 0
  br i1 %end, label %done, label %next
next:
  %run = and i64 %w1, 1
  %isrun = icmp ne i64 %run, 0
  br i1 %isrun, label %again, label %dead
again:
  %back = sub i64 %w1, 1
  %bn = call i64 @rg_ld(i64 %back)
  %bb = call i64 @rg_w1(i64 %back)
  %ba = sub i64 %back, 8
  %bw = call i64 @rg_ld(i64 %ba)
  br label %walk
dead:
  %wa = sub i64 %w1, 8
  %w2 = call i64 @rg_ld(i64 %wa)
  %hd = call i64 @rg_ld(i64 %w1)
  br label %block
done:
  ret i64 0
}

; ── Blocks of parts (07, A139) ───────────────────────────────

declare i64 @rg_repr_low_mask()
declare i64 @rg_repr_char_mark()
declare i64 @rg_repr_parts_shift()
declare i64 @rg_repr_alternative_shift()
declare i64 @rg_repr_mutable_shift()
declare i64 @rg_repr_tuple_tag()
declare i64 @rg_repr_ctor_tag()
declare i64 @rg_repr_tuple_parts_offset()
declare i64 @rg_repr_ctor_parts_offset()
declare i64 @rg_repr_ctor_form_offset()
declare i64 @rg_repr_form_name_offset()
declare i64 @rg_repr_form_count_offset()
declare i64 @rg_repr_form_marks_offset()
declare i64 @rg_repr_closure_parts_offset()
declare i64 @rg_repr_closure_code_offset()
declare i64 @rg_repr_immortal_bit()

; A block of n words after its count, with one holder (the words are not set).
define i64 @rg_block(i64 %n) {
  %w = add i64 %n, 1
  %bytes = shl i64 %w, 3
  %b = call i64 @rg_alloc(i64 %bytes)
  call void @rg_st(i64 %b, i64 1)
  %o = add i64 %b, 8
  call void @rg_live_add(i64 1)
  ret i64 %o
}

; The block o freed, what it holds kept (a block of the pool is left as it is).
define void @rg_block_release(i64 %o) {
entry:
  %a = sub i64 %o, 8
  %c = call i64 @rg_ld(i64 %a)
  %imm = call i64 @rg_repr_immortal_bit()
  %ib = and i64 %c, %imm
  %pool = icmp ne i64 %ib, 0
  br i1 %pool, label %done, label %free
free:
  call void @rg_free(i64 %a)
  call void @rg_live_add(i64 -1)
  br label %done
done:
  ret void
}

; The number of parts of a tuple, a constructor or a function value: the bits of its header from
; parts_shift to mutable_shift.
define i64 @rg_parts_n(i64 %o) {
  %h = call i64 @rg_ld(i64 %o)
  %n = call i64 @rg_parts_said(i64 %h)
  ret i64 %n
}

; The number of parts a header h says.
define internal i64 @rg_parts_said(i64 %h) {
  %ps = call i64 @rg_repr_parts_shift()
  %as = call i64 @rg_repr_mutable_shift()
  %lo = lshr i64 %h, %ps
  %width = sub i64 %as, %ps
  %one = shl i64 1, %width
  %mask = sub i64 %one, 1
  %n = and i64 %lo, %mask
  ret i64 %n
}

; Whether a value of a constructor is of a mutable type (FR-COMP-037): the bit mutable_shift of
; its header.
define i1 @rg_ctor_mutable(i64 %o) {
  %h = call i64 @rg_ld(i64 %o)
  %ms = call i64 @rg_repr_mutable_shift()
  %b = lshr i64 %h, %ms
  %one = and i64 %b, 1
  %m = icmp ne i64 %one, 0
  ret i1 %m
}

; The number of a constructor in the program (the bits from alternative_shift): the constructors of
; one type are numbered in their order.
define i64 @rg_ctor_place(i64 %o) {
  %h = call i64 @rg_ld(i64 %o)
  %as = call i64 @rg_repr_alternative_shift()
  %p = lshr i64 %h, %as
  ret i64 %p
}

; The address of part 0 of a tuple, a constructor or a function value.
define i64 @rg_parts_at(i64 %o) {
entry:
  %t = call i64 @rg_tag(i64 %o)
  %tt = call i64 @rg_repr_tuple_tag()
  %ct = call i64 @rg_repr_ctor_tag()
  %ist = icmp eq i64 %t, %tt
  %isc = icmp eq i64 %t, %ct
  %to = call i64 @rg_repr_tuple_parts_offset()
  %co = call i64 @rg_repr_ctor_parts_offset()
  %fo = call i64 @rg_repr_closure_parts_offset()
  %o1 = select i1 %isc, i64 %co, i64 %fo
  %off = select i1 %ist, i64 %to, i64 %o1
  %a = add i64 %o, %off
  ret i64 %a
}

; Part i of a tuple, a constructor or a function value (borrowed: no holder is added).
define i64 @rg_part(i64 %o, i64 %i) {
  %b = call i64 @rg_parts_at(i64 %o)
  %off = shl i64 %i, 3
  %a = add i64 %b, %off
  %v = call i64 @rg_ld(i64 %a)
  ret i64 %v
}

; The header word of a block of kind k with n parts at place p. The count has the 23 bits from parts_shift to mutable_shift, and what
; has parts is written in the source, part by part: what grows as the program runs keeps its length in a word.
define i64 @rg_header(i64 %k, i64 %n, i64 %p) {
  %ps = call i64 @rg_repr_parts_shift()
  %as = call i64 @rg_repr_alternative_shift()
  %ns = shl i64 %n, %ps
  %pp = shl i64 %p, %as
  %h0 = or i64 %k, %ns
  %h = or i64 %h0, %pp
  ret i64 %h
}

; A new tuple of n parts (not set), with one holder.
define i64 @rg_tuple_new(i64 %n) {
  %w = add i64 %n, 1
  %o = call i64 @rg_block(i64 %w)
  %tt = call i64 @rg_repr_tuple_tag()
  %h = call i64 @rg_header(i64 %tt, i64 %n, i64 0)
  call void @rg_st(i64 %o, i64 %h)
  ret i64 %o
}

; A tuple of the n values at address vals (taken: their holders go to the tuple).
define i64 @rg_tuple_from(i64 %vals, i64 %n) {
  %o = call i64 @rg_tuple_new(i64 %n)
  %b = call i64 @rg_parts_at(i64 %o)
  %bytes = shl i64 %n, 3
  call void @rg_copy(i64 %b, i64 %vals, i64 %bytes)
  ret i64 %o
}

; 1 when v is a tuple.
define i1 @rg_is_tuple(i64 %v) {
  %tt = call i64 @rg_repr_tuple_tag()
  %r = call i1 @rg_has_tag(i64 %v, i64 %tt)
  ret i1 %r
}

; A new constructor value of header h (its kind, parts and place) and the form at form, its
; parts not set, with one holder.
define i64 @rg_ctor_new(i64 %h, i64 %form) {
  %ps = call i64 @rg_repr_parts_shift()
  %as = call i64 @rg_repr_mutable_shift()
  %lo = lshr i64 %h, %ps
  %width = sub i64 %as, %ps
  %one = shl i64 1, %width
  %mask = sub i64 %one, 1
  %n = and i64 %lo, %mask
  %w = add i64 %n, 2
  %o = call i64 @rg_block(i64 %w)
  call void @rg_st(i64 %o, i64 %h)
  %fo = call i64 @rg_repr_ctor_form_offset()
  %fa = add i64 %o, %fo
  call void @rg_st(i64 %fa, i64 %form)
  ret i64 %o
}

; A constructor value of one part (taken), of header h and the form at form.
define i64 @rg_ctor1(i64 %h, i64 %form, i64 %v) {
  %o = call i64 @rg_ctor_new(i64 %h, i64 %form)
  %p = call i64 @rg_parts_at(i64 %o)
  call void @rg_st(i64 %p, i64 %v)
  ret i64 %o
}

; The address of the form of a constructor value.
define internal i64 @rg_ctor_form(i64 %o) {
  %fo = call i64 @rg_repr_ctor_form_offset()
  %a = add i64 %o, %fo
  %f = call i64 @rg_ld(i64 %a)
  ret i64 %f
}

; The address of the name text of a constructor value.
define i64 @rg_ctor_name(i64 %o) {
  %f = call i64 @rg_ctor_form(i64 %o)
  %no = call i64 @rg_repr_form_name_offset()
  %a = add i64 %f, %no
  %n = call i64 @rg_ld(i64 %a)
  ret i64 %n
}

; Which parts of a block of parts are reals, held in their 64 bits (03 §7): the address of the marks
; of its constructor, or 0 when it has none, as a tuple and a function value.
define i64 @rg_marks(i64 %o) {
entry:
  %ct = call i64 @rg_repr_ctor_tag()
  %isc = call i1 @rg_has_tag(i64 %o, i64 %ct)
  br i1 %isc, label %ctor, label %none
ctor:
  %f = call i64 @rg_ctor_form(i64 %o)
  %co = call i64 @rg_repr_form_count_offset()
  %ca = add i64 %f, %co
  %k = call i64 @rg_ld(i64 %ca)
  %has = icmp ne i64 %k, 0
  br i1 %has, label %some, label %none
some:
  %mo = call i64 @rg_repr_form_marks_offset()
  %m = add i64 %f, %mo
  ret i64 %m
none:
  ret i64 0
}

; 1 when part i of the block whose marks are at m is a real.
define i1 @rg_marked(i64 %m, i64 %i) alwaysinline {
entry:
  %none = icmp eq i64 %m, 0
  br i1 %none, label %no, label %look
look:
  %w = lshr i64 %i, 6
  %wo = shl i64 %w, 3
  %a = add i64 %m, %wo
  %word = call i64 @rg_ld(i64 %a)
  %b = and i64 %i, 63
  %s = lshr i64 %word, %b
  %bit = trunc i64 %s to i1
  ret i1 %bit
no:
  ret i1 false
}

; The code address of a function value.
define i64 @rg_fn_code(i64 %f) {
  %co = call i64 @rg_repr_closure_code_offset()
  %a = add i64 %f, %co
  %c = call i64 @rg_ld(i64 %a)
  ret i64 %c
}

; ── Strings ──────────────────────────────────────────────────

; A String is one block [reference count][tag = 1][length][bytes ...] (ADR-0022, step B):
; the count at o - 8, the tag at o, the length at o + 8, the bytes from o + 16. The room after
; the bytes is what the block has beyond them (rg_str_cap); nothing else is stored.

; A new String of n bytes (contents not set) with room for at least cap bytes.
define i64 @rg_str_alloc(i64 %n, i64 %cap) {
  %big = icmp sgt i64 %n, %cap
  %c = select i1 %big, i64 %n, i64 %cap
  %sz = add i64 %c, 24
  %b = call i64 @rg_alloc(i64 %sz)
  call void @rg_st(i64 %b, i64 1)
  %o = add i64 %b, 8
  call void @rg_st(i64 %o, i64 1)
  %a1 = add i64 %o, 8
  call void @rg_st(i64 %a1, i64 %n)
  call void @rg_live_add(i64 1)
  ret i64 %o
}

; A new String with a copy of n bytes at src.
define i64 @rg_str_from(i64 %src, i64 %n) {
  %o = call i64 @rg_str_alloc(i64 %n, i64 %n)
  %d = call i64 @rg_str_data(i64 %o)
  call void @rg_copy(i64 %d, i64 %src, i64 %n)
  ret i64 %o
}

define i64 @rg_str_data(i64 %o) alwaysinline {
  %d = add i64 %o, 16
  ret i64 %d
}

define i64 @rg_slen(i64 %o) alwaysinline {
  %a = add i64 %o, 8
  %n = call i64 @rg_ld(i64 %a)
  ret i64 %n
}

define void @rg_str_set_len(i64 %o, i64 %n) alwaysinline {
  %a = add i64 %o, 8
  call void @rg_st(i64 %a, i64 %n)
  ret void
}

; The bytes the block of a String can hold.
define i64 @rg_str_cap(i64 %o) alwaysinline {
  %b = sub i64 %o, 8
  %sz = call i64 @rg_alloc_size(i64 %b)
  %c = sub i64 %sz, 24
  ret i64 %c
}

; The n bytes at a, 4 to 7, as a word whose lowest byte is the first: two halves, which may share bytes.
define internal i64 @rg_word_4to7(i64 %a, i64 %n) alwaysinline {
  %lp = inttoptr i64 %a to ptr
  %lo = load i32, ptr %lp, align 1
  %n4 = sub i64 %n, 4
  %h = add i64 %a, %n4
  %hp = inttoptr i64 %h to ptr
  %hi = load i32, ptr %hp, align 1
  %l64 = zext i32 %lo to i64
  %h64 = zext i32 %hi to i64
  %hs = shl i64 %h64, 32
  %w = or i64 %l64, %hs
  ret i64 %w
}

; The n bytes at a, 1 to 3, the same way: the first, the one in the middle and the last, which may be one byte.
define internal i64 @rg_word_1to3(i64 %a, i64 %n) alwaysinline {
  %x = call i64 @rg_ldb(i64 %a)
  %half = lshr i64 %n, 1
  %m = add i64 %a, %half
  %y = call i64 @rg_ldb(i64 %m)
  %n1 = sub i64 %n, 1
  %l = add i64 %a, %n1
  %z = call i64 @rg_ldb(i64 %l)
  %yh = shl i64 %y, 8
  %zh = shl i64 %z, 16
  %xy = or i64 %x, %yh
  %w = or i64 %xy, %zh
  ret i64 %w
}

; Eight bytes at a, from any address, as they lie.
define internal i64 @rg_word_8(i64 %a) alwaysinline {
  %p = inttoptr i64 %a to ptr
  %w = load i64, ptr %p, align 1
  ret i64 %w
}

; The order of the n bytes at a and the n at b: -1, 0 or 1. Eight bytes at a time; the last eight end at the last byte, and may begin in
; bytes already found equal. No byte outside the n is read. Words are compared as they lie: whether two are the same says nothing
; of the order of their bytes. The first two that differ, and no others, have their first byte moved to the highest place,
; where a word is compared from: a target with no instruction for it, as WebAssembly, pays many for each turn. The first eight are asked
; before the loop: most texts differ there, or have no more, and the way into a loop is not free (its first instruction starts a
; line of the code).
define internal i64 @rg_order_of(i64 %a, i64 %b, i64 %n) alwaysinline {
entry:
  %long = icmp uge i64 %n, 8
  br i1 %long, label %words, label %short
words:
  %ha = call i64 @rg_word_8(i64 %a)
  %hb = call i64 @rg_word_8(i64 %b)
  %hsame = icmp eq i64 %ha, %hb
  br i1 %hsame, label %rest, label %differ
rest:
  %last = sub i64 %n, 8
  %none8 = icmp eq i64 %last, 0
  br i1 %none8, label %equal, label %loop
loop:
  %i = phi i64 [ 8, %rest ], [ %i1, %next ]
  %in = icmp ult i64 %i, %last
  %at = select i1 %in, i64 %i, i64 %last
  %pa = add i64 %a, %at
  %pb = add i64 %b, %at
  %wa = call i64 @rg_word_8(i64 %pa)
  %wb = call i64 @rg_word_8(i64 %pb)
  %same = icmp eq i64 %wa, %wb
  br i1 %same, label %next, label %differ
next:
  %i1 = add i64 %i, 8
  br i1 %in, label %loop, label %equal
short:
  %four = icmp uge i64 %n, 4
  br i1 %four, label %mid, label %few
mid:
  %ma = call i64 @rg_word_4to7(i64 %a, i64 %n)
  %mb = call i64 @rg_word_4to7(i64 %b, i64 %n)
  %msame = icmp eq i64 %ma, %mb
  br i1 %msame, label %equal, label %differ
few:
  %none = icmp eq i64 %n, 0
  br i1 %none, label %equal, label %some
some:
  %fa = call i64 @rg_word_1to3(i64 %a, i64 %n)
  %fb = call i64 @rg_word_1to3(i64 %b, i64 %n)
  %fsame = icmp eq i64 %fa, %fb
  br i1 %fsame, label %equal, label %differ
differ:
  %x = phi i64 [ %ha, %words ], [ %wa, %loop ], [ %ma, %mid ], [ %fa, %some ]
  %y = phi i64 [ %hb, %words ], [ %wb, %loop ], [ %mb, %mid ], [ %fb, %some ]
  %xt = call i64 @llvm.bswap.i64(i64 %x)
  %yt = call i64 @llvm.bswap.i64(i64 %y)
  %less = icmp ult i64 %xt, %yt
  %r = select i1 %less, i64 -1, i64 1
  ret i64 %r
equal:
  ret i64 0
}

define i64 @rg_bytes_order(i64 %a, i64 %b, i64 %n) {
  %o = call i64 @rg_order_of(i64 %a, i64 %b, i64 %n)
  ret i64 %o
}

; Whether the n bytes at a and at b are equal: the same walk, whose order nothing asks, so no word is turned round.
define i1 @rg_bytes_eq(i64 %a, i64 %b, i64 %n) {
  %o = call i64 @rg_order_of(i64 %a, i64 %b, i64 %n)
  %r = icmp eq i64 %o, 0
  ret i1 %r
}

declare i64 @llvm.bswap.i64(i64)

; ── Lists and tuples ─────────────────────────────────────────

; A new List of n values (not set) with room for cap.
define i64 @rg_list_alloc(i64 %n, i64 %cap) {
  %big = icmp sgt i64 %n, %cap
  %c0 = select i1 %big, i64 %n, i64 %cap
  %h = call i64 @rg_vec(i64 %c0, i64 %n, i64 8)
  %o = call i64 @rg_obj(i64 2, i64 %h, i64 0)
  ret i64 %o
}

; The address of element i of a List (from its first element).
define i64 @rg_list_at(i64 %o, i64 %i) alwaysinline {
  %h = call i64 @rg_w1(i64 %o)
  %d = call i64 @rg_vdata(i64 %h)
  %s = call i64 @rg_w2(i64 %o)
  %k = add i64 %s, %i
  %off = shl i64 %k, 3
  %a = add i64 %d, %off
  ret i64 %a
}

define i64 @rg_llen(i64 %o) alwaysinline {
  %h = call i64 @rg_w1(i64 %o)
  %n = call i64 @rg_vlen(i64 %h)
  %s = call i64 @rg_w2(i64 %o)
  %l = sub i64 %n, %s
  ret i64 %l
}

; ── Reals ────────────────────────────────────────────────────

define i64 @rg_real(double %x) {
  %b = bitcast double %x to i64
  %o = call i64 @rg_obj(i64 0, i64 %b, i64 0)
  ret i64 %o
}

