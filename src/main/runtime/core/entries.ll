; ============================================================
; src/main/runtime/core/entries.ll
; The entries of the runtime (07, "The runtime interface"; ASSUMPTIONS A133, A139, A141, A143):
; one exported function for each line of the table of back/runtime/entries, with its symbol and
; its number of operands, each operand and the result one word. An operand is only read
; (borrowed), except the operand a line says it takes: its holder comes with it, and the entry
; writes it in place when it holds it alone, or lets the holder go after making its result. Every
; result has a holder of its own; a line that gives nothing returns 0. A line whose last operand
; is `...` takes the rest of its operands as one tuple.
;
; The entries do one operation each, by the kinds of their operands; the helpers they share are
; the functions of the other files (value, binop, format, tensor, bytes, system, agents, idem).
; The entries of processes, users and sockets are in posix/posix.ll; the functions here of the same
; names are weak: on a target without them they stop the run with the number of their line. The
; instructions of a processor have no entry: the generator that has them writes them in the program,
; and every other target runs the portable definition of the library.
;
; The numbers of the description of values (`rg_repr_*`, the constructors of the prelude) come
; from core/repr.ll, which the compiler writes.
; ============================================================

@rg_msg_optype = private constant [32 x i8] c"operator on values of wrong type"
@rg_msg_shapes = private constant [42 x i8] c"element-wise expression: the shapes differ"
@rg_msg_nl1 = private constant [1 x i8] c"\0A"

declare i64 @rg_at_kept()
declare i64 @rg_at_let_go()
declare i64 @rg_text_compare(i64, i64)
declare i1 @rg_text_equal(i64, i64)
declare void @rg_rc_inc(i64)
declare i64 @rg_t_len(i64)
declare i64 @rg_t_lg(i64)
declare i64 @rg_kind_lg(i64)
declare i64 @rg_t_on(i64, i64, i64)
declare void @rg_vset_len(i64, i64)
declare i64 @rg_vlen(i64)
declare i64 @rg_vdata(i64)
declare i1 @rg_can_grow(i64, i64)
declare i1 @rg_can_prepend(i64, i64)
declare i64 @rg_vrc(i64)
declare i64 @rg_vcap(i64)
declare i64 @rg_rc(i64)

; The helpers of the other files (and of the PAL) the entries call.
declare i64 @__rg_pal_arch_value()
declare i64 @__rg_pal_cpu_word(i64)
declare i64 @__rg_pal_chdir(i64, i64)
declare i64 @__rg_pal_clock_ns(i64)
declare i64 @__rg_pal_close(i64)
declare void @__rg_pal_exit(i64)
declare i64 @__rg_pal_open(i64, i64, i64, i64)
declare i64 @__rg_pal_os_value()
declare i64 @rg_idle_poll(i64, i64, i64)
declare i64 @__rg_pal_rename(i64, i64, i64, i64)
declare i64 @__rg_pal_rmdir(i64, i64)
declare void @rg_idle_sleep(i64)
declare i64 @rg_ms_ns(i64)
declare i64 @__rg_pal_unlink(i64, i64)
declare i64 @rg_alloc(i64)
declare i64 @rg_args_list()
declare i1 @rg_at(i64, i64, i64, i64, i64)
declare i64 @rg_block(i64)
declare void @rg_block_release(i64)
declare i64 @rg_box_int(i64)
declare void @rg_buf_init(i64, i64)
declare void @rg_buf_parts(i64, i64, i64, i64)
declare i64 @rg_buf_str(i64)
declare void @rg_buf_write(i64, i64)
declare i1 @rg_bytes_of(i64, ptr, ptr)
declare i64 @rg_queue_new()
declare void @rg_queue_give(i64, i64)
declare i64 @rg_queue_receive(i64)
declare i64 @rg_reply_taken_within(i64, i64)
declare i64 @rg_queue_try(i64)
declare i64 @rg_char(i64)
declare i64 @rg_clone(i64)
declare void @rg_record_count(i64)
declare i64 @rg_records_total(i64)
declare i1 @rg_contains(i64, i64)
declare void @rg_copy(i64, i64, i64)
declare i64 @rg_crc_b(i64, i64)
declare i1 @rg_ctor_mutable(i64)
declare void @rg_places_ended(i64)
declare i64 @rg_place_back(i64, i64)
declare i64 @rg_place_put(i64, i64)
declare void @rg_places_begun(i64, i64)
declare i64 @rg_cwd_text()
declare i64 @rg_deadline()
declare i64 @rg_dir_names(i64)
declare i64 @rg_drop(i64)
declare i64 @rg_contract(i64, i64)
declare i64 @rg_env_has(i64)
declare void @rg_env_put(i64, i64)
declare i64 @rg_env_text(i64)
declare i1 @rg_equal(i64, i64)
declare i1 @rg_same(i64, i64)
declare void @rg_fatal(ptr, i64)
declare i64 @rg_fd_range_b(i64, i64, i64)
declare void @rg_free(i64)
declare i64 @rg_fuse_get(i64, i64, i64)
declare void @rg_fuse_put(i64, i64, i64, i64)
declare i64 @rg_get_words_b(i64)
declare i1 @rg_has_tag(i64, i64)
declare i64 @rg_idem_hit_value()
declare i64 @rg_idem_keep(i64)
declare i64 @rg_idem_lookup(i64, i64, i64)
declare i64 @rg_index_of(i64)
declare i64 @rg_int(i64)
declare i64 @rg_int_of(i64)
declare i64 @rg_int32_of(i64)
declare i64 @rg_interleave(i64, i64)
declare i1 @rg_is_heap(i64)
declare i1 @rg_is_tuple(i64)
declare i64 @rg_item(i64, i64)
declare i64 @rg_repr_closure_code_offset()
declare i64 @rg_ld(i64)
declare i64 @rg_ldb(i64)
declare i64 @rg_list_alloc(i64, i64)
declare i64 @rg_list_at(i64, i64)
declare i64 @rg_list_concat(i64, i64)
declare void @rg_list_give(i64, i64)
declare i64 @rg_live_total()
declare i64 @rg_llen(i64)
declare i64 @rg_mkdir_all(i64, i64, i64)
declare i1 @rg_leads_to_folder(i64, i64)
declare i1 @rg_names_variable(i64, i64)
declare i64 @rg_text_wrong(i64, i64)
declare i64 @rg_mode_flags(i64)
declare void @rg_no_builtin(ptr, i64)
declare i64 @rg_now_ms()
declare double @rg_num_of(i64)
declare i64 @rg_obj(i64, i64, i64)
declare void @rg_oob()
declare i64 @rg_parse_int(i64)
declare i64 @rg_part(i64, i64)
declare i64 @rg_parts_at(i64)
declare i64 @rg_parts_n(i64)
declare i64 @rg_marks(i64)
declare i1 @rg_marked(i64, i64)
declare i64 @rg_path_status(i64)
declare i64 @rg_pk_bytes(i64)
declare i64 @rg_pk_unset(i64, i64, i64)
declare i64 @rg_pk_words(i64, i64)
declare i64 @rg_put_words_b(i64)
declare i64 @rg_read_bytes_b(i64, i64)
declare i64 @rg_read_fd_text(i64, i64)
declare i64 @rg_read_file_text(i64)
declare i64 @rg_real(double)
declare i64 @rg_real_int(i64, i64)
declare i64 @rg_region_close(i64)
declare i64 @rg_region_open()
declare i64 @rg_remaining_ms()
declare i64 @rg_repr_closure_tag()
declare i64 @rg_repr_ctor_tag()
declare i64 @rg_repr_false()
declare i64 @rg_repr_immortal_bit()
declare i64 @rg_repr_list_tag()
declare i64 @rg_repr_tensor_tag()
declare i64 @rg_repr_true()
declare i64 @rg_repr_tuple_tag()
declare i64 @rg_repr_unit()
declare i64 @rg_sip_b(i64, i64)
declare i64 @rg_slen(i64)
declare i64 @rg_slice(i64, i64, i64)
declare i64 @rg_sort_by(i64, i64, i64)
declare void @rg_st(i64, i64)
declare i64 @rg_str_data(i64)
declare i64 @rg_str_from(i64, i64)
declare i64 @rg_t_data(i64)
declare i64 @rg_t_dims(i64)
declare i64 @rg_t_unset(i64, i64)
declare void @rg_t_zeroed(i64)
declare i64 @rg_t_kind(i64)
declare i1 @rg_t_counted(i64)
declare i64 @rg_t_rank(i64)
declare void @rg_t_set_kind(i64, i64)
declare i64 @rg_tag(i64)
declare i64 @rg_text_concat(i64, i64)
declare i64 @rg_timeout_enter(i64)
declare void @rg_timeout_exit()
declare i64 @rg_tuple_new(i64)
declare i64 @rg_u8_from(i64, i64)
declare i64 @rg_u8_from_list(i64)
declare i64 @rg_value_str(i64)
declare void @rg_vretain(i64)
declare i64 @rg_w1(i64)
declare i64 @rg_w2(i64)
declare i64 @rg_word_at(i64, i64)
declare i64 @rg_word_op(i64, i64, i64)
declare void @rg_word_set(i64, i64, i64)
declare i64 @rg_write_fd_all(i64, i64, i64)

; ── Small helpers ────────────────────────────────────────────

; The truth value of c.
define internal i64 @rg_truth(i1 %c) {
  %t = call i64 @rg_repr_true()
  %f = call i64 @rg_repr_false()
  %r = select i1 %c, i64 %t, i64 %f
  ret i64 %r
}

define internal i1 @rg_is_list(i64 %v) {
  %k = call i64 @rg_repr_list_tag()
  %r = call i1 @rg_has_tag(i64 %v, i64 %k)
  ret i1 %r
}

define internal i1 @rg_is_tensor(i64 %v) {
  %k = call i64 @rg_repr_tensor_tag()
  %r = call i1 @rg_has_tag(i64 %v, i64 %k)
  ret i1 %r
}

; The list that shares the vector of list xs from its item k on (0 <= k <= its length). A list of
; no items holds no vector: from the end on, it is a new empty list, so a tail kept after every item
; was read does not keep the items (FR-COMP-024 point 4: the drop takes a constant time either way).
define internal i64 @rg_list_from_item(i64 %xs, i64 %k) {
entry:
  %n = call i64 @rg_llen(i64 %xs)
  %none = icmp sge i64 %k, %n
  br i1 %none, label %empty, label %shared
empty:
  %e = call i64 @rg_list_alloc(i64 0, i64 0)
  ret i64 %e
shared:
  %h = call i64 @rg_w1(i64 %xs)
  %s = call i64 @rg_w2(i64 %xs)
  call void @rg_vretain(i64 %h)
  %s1 = add i64 %s, %k
  %lt = call i64 @rg_repr_list_tag()
  %r = call i64 @rg_obj(i64 %lt, i64 %h, i64 %s1)
  ret i64 %r
}

; ── The entries of layout ────────────────────────────────────

; block new (n): a block of n words (not counted in n: its count), with one holder.
define i64 @rg_block_new(i64 %n) {
  %o = call i64 @rg_block(i64 %n)
  ret i64 %o
}

; value inc (v): one holder more of v. A word that is not a block, and a block of the pool,
; are left alone.
define i64 @rg_value_inc(i64 %v) {
  %c = call i64 @rg_clone(i64 %v)
  ret i64 0
}

; value dec (v): one holder less of v, let go at its last holder; a word that is not a block, and
; a block of the pool, are left alone. `cmm cond spared` and `cmm cond freed` count the two
; outcomes, each thread in its own record: a drop writes no word another thread writes.
define i64 @rg_value_dec(i64 %v) {
entry:
  %h = call i1 @rg_is_heap(i64 %v)
  br i1 %h, label %block, label %done
block:
  %ca = sub i64 %v, 8
  %cp = inttoptr i64 %ca to ptr
  %c = load atomic i64, ptr %cp monotonic, align 8
  %imm = call i64 @rg_repr_immortal_bit()
  %ib = and i64 %c, %imm
  %pool = icmp ne i64 %ib, 0
  br i1 %pool, label %done, label %count
count:
  %last = icmp sle i64 %c, 1
  br i1 %last, label %freed, label %spared
freed:
  %at1 = call i64 @rg_at_let_go()
  call void @rg_record_count(i64 %at1)
  br label %drop
spared:
  %at2 = call i64 @rg_at_kept()
  call void @rg_record_count(i64 %at2)
  br label %drop
drop:
  %d = call i64 @rg_drop(i64 %v)
  br label %done
done:
  ret i64 0
}

; ── Beside a form written inline ───────────────
; Three of the entries that stand beside code the compiler writes inline, for the few values that code is not for. They, and
; every other the table says keeps the registers (`LeavesKept`, back/runtime/entries.ridgun), are defined `preserve_mostcc`:
; they pay for the registers they use, and the code around the call pays nothing. Who calls one says the same rule; to say
; another has no meaning in LLVM.

; number inc (v): one holder more of an Int its word does not hold; a word is left alone.
define preserve_mostcc i64 @rg_number_inc(i64 %v) {
  %r = call i64 @rg_value_inc(i64 %v)
  ret i64 %r
}

; number dec (v): one holder less of it.
define preserve_mostcc i64 @rg_number_dec(i64 %v) {
  %r = call i64 @rg_value_dec(i64 %v)
  ret i64 %r
}

; number boxed (w): the Int of the 64 bits of w, a block where its word does not hold them.
define preserve_mostcc i64 @rg_number_boxed(i64 %w) {
  %v = call i64 @rg_box_int(i64 %w)
  ret i64 %v
}

; block free (b): the block b is freed; its parts, given elsewhere, are left alone.
define i64 @rg_block_free(i64 %b) {
  call void @rg_block_release(i64 %b)
  ret i64 0
}

; notes end (at, n): of the n words from at on, in the frame of the function that calls, whatever each holds is let go, in order, and the word is left empty. A word
; is emptied before what it held goes, so nothing let go is ever read there again.
define i64 @rg_notes_end(i64 %at, i64 %n) {
entry:
  br label %walk
walk:
  %i = phi i64 [ 0, %entry ], [ %i1, %next ]
  %more = icmp slt i64 %i, %n
  br i1 %more, label %word, label %done
word:
  %o = shl i64 %i, 3
  %a = add i64 %at, %o
  %v = call i64 @rg_ld(i64 %a)
  %unit = call i64 @rg_repr_unit()
  %none = icmp eq i64 %v, %unit
  br i1 %none, label %next, label %held
held:
  call void @rg_st(i64 %a, i64 %unit)
  %u = call i64 @rg_value_dec(i64 %v)
  br label %next
next:
  %i1 = add i64 %i, 1
  br label %walk
done:
  ret i64 0
}

; list new (n): a list of n items, which the caller writes in its vector.
define i64 @rg_list_new(i64 %n) {
  %l = call i64 @rg_list_alloc(i64 %n, i64 %n)
  ret i64 %l
}

; list rest (xs): the list after the first item of xs, sharing its vector; an empty list gives
; an empty list.
define i64 @rg_list_rest(i64 %xs) {
entry:
  %n = call i64 @rg_llen(i64 %xs)
  %has = icmp sgt i64 %n, 0
  br i1 %has, label %rest, label %empty
rest:
  %r = call i64 @rg_list_from_item(i64 %xs, i64 1)
  ret i64 %r
empty:
  %e = call i64 @rg_list_alloc(i64 0, i64 0)
  ret i64 %e
}

; list rest taken (xs, given): the list after the first item of xs, which the caller gives up; given
; is 1 when the first item goes to the caller, 0 when it is let go. A list with one holder is that
; list itself, its start one item on: with a vector of its own the item moves out and its place is
; left empty; with a vector other lists hold, the item given gets a holder more. A list others hold,
; and one whose last item this is, gives a list of its own (`rg_list_from_item`).
define i64 @rg_list_rest_taken(i64 %xs, i64 %given) {
entry:
  %n = call i64 @rg_llen(i64 %xs)
  %more = icmp sgt i64 %n, 1
  %first = icmp ne i64 %given, 0
  %at = call i64 @rg_list_at(i64 %xs, i64 0)
  br i1 %more, label %held, label %apart
held:
  %rc = call i64 @rg_rc(i64 %xs)
  %one = icmp sle i64 %rc, 1
  br i1 %one, label %own, label %apart
own:
  %h = call i64 @rg_w1(i64 %xs)
  %vrc = call i64 @rg_vrc(i64 %h)
  %vone = icmp sle i64 %vrc, 1
  br i1 %vone, label %moved, label %kept
moved:
  br i1 %first, label %emptied, label %let_go
let_go:
  %v = call i64 @rg_ld(i64 %at)
  %dv = call i64 @rg_drop(i64 %v)
  br label %emptied
emptied:
  call void @rg_st(i64 %at, i64 0)
  br label %on
kept:
  br i1 %first, label %counted, label %on
counted:
  %k = call i64 @rg_ld(i64 %at)
  %ck = call i64 @rg_clone(i64 %k)
  br label %on
on:
  %s = call i64 @rg_w2(i64 %xs)
  %s1 = add i64 %s, 1
  %w2 = add i64 %xs, 16
  call void @rg_st(i64 %w2, i64 %s1)
  ret i64 %xs
apart:
  br i1 %first, label %shared, label %other
shared:
  %a = call i64 @rg_ld(i64 %at)
  %ca = call i64 @rg_clone(i64 %a)
  br label %other
other:
  %r = call i64 @rg_list_from_item(i64 %xs, i64 1)
  %dx = call i64 @rg_drop(i64 %xs)
  ret i64 %r
}

; list owned (xs, whole): whether the items of a list may be given up (16 R21): one holder has the list and one its vector, whose places are its
; own (a vector with no room holds none, or places of the program); and, when whole is 1, the list begins where its vector does.
define i64 @rg_list_owned(i64 %xs, i64 %whole) {
  %rc = call i64 @rg_rc(i64 %xs)
  %once = icmp eq i64 %rc, 1
  %h = call i64 @rg_w1(i64 %xs)
  %vrc = call i64 @rg_vrc(i64 %h)
  %alone = icmp eq i64 %vrc, 1
  %cap = call i64 @rg_vcap(i64 %h)
  %room = icmp sgt i64 %cap, 0
  %s = call i64 @rg_w2(i64 %xs)
  %first = icmp eq i64 %s, 0
  %any = icmp eq i64 %whole, 0
  %begins = or i1 %first, %any
  %a = and i1 %once, %alone
  %b = and i1 %room, %begins
  %c = and i1 %a, %b
  %r = call i64 @rg_truth(i1 %c)
  ret i64 %r
}

; list ended (xs, owned): the end of a list each of whose items was read by the round that went over it (16 R21). When it was owned they were
; taken, by who holds them now: the items its vector keeps before the list begins are let go, then the vector and the list, and no
; place of an item taken is read. When not, one holder of the list goes.
define i64 @rg_list_ended(i64 %xs, i64 %owned) {
entry:
  %yes = call i64 @rg_repr_true()
  %taken = icmp eq i64 %owned, %yes
  br i1 %taken, label %emptied, label %held_on
held_on:
  %n = call i64 @rg_value_dec(i64 %xs)
  ret i64 0
emptied:
  %s = call i64 @rg_w2(i64 %xs)
  %h = call i64 @rg_w1(i64 %xs)
  %d = call i64 @rg_vdata(i64 %h)
  br label %walk
walk:
  %i = phi i64 [ 0, %emptied ], [ %i1, %held ]
  %more = icmp slt i64 %i, %s
  br i1 %more, label %held, label %ends
held:
  %o = shl i64 %i, 3
  %a = add i64 %d, %o
  %v = call i64 @rg_ld(i64 %a)
  %u = call i64 @rg_drop(i64 %v)
  %i1 = add i64 %i, 1
  br label %walk
ends:
  call void @rg_free(i64 %d)
  call void @rg_free(i64 %h)
  call void @rg_block_release(i64 %xs)
  ret i64 0
}

; tensor sized (ek, sizes): a new numeric tensor of element kind ek, every element 0, one axis for
; each part of the tuple sizes, of the size that Int gives (the sizes of the space of a loop, in the
; order of the place of the new tensor). The loop checked each size before (a count of a range is
; not under 0, a size of an axis read is that of a tensor).
define i64 @rg_tensor_sized(i64 %ek, i64 %sizes) {
  %t = call i64 @rg_tn_unset(i64 %ek, i64 %sizes)
  call void @rg_t_zeroed(i64 %t)
  ret i64 %t
}

; tensor unset (ek, sizes): as `tensor sized`, none of its elements set: the loop that asks for it writes each one.
define i64 @rg_tensor_unset(i64 %ek, i64 %sizes) {
  %t = call i64 @rg_tn_unset(i64 %ek, i64 %sizes)
  ret i64 %t
}

; run stops (text): the run ends with the text on the error output (status 1).
define i64 @rg_run_stops(i64 %s) {
  %d = call i64 @rg_str_data(i64 %s)
  %n = call i64 @rg_slen(i64 %s)
  %p = inttoptr i64 %d to ptr
  call void @rg_fatal(ptr %p, i64 %n)
  unreachable
}

; ── Tensors ──────────────────────────────────────────────────
; A tensor is the block of tensor.ll: its elements are 64-bit words (kind 1 Ints, kind 2 the bits of
; Reals), of 1, 2 or 4 bytes (kinds 3, 4 and 5: U8, U16 and U32, bytes.ll), or values, each a word
; with a holder of its own (kind 6, the GenTensor of docs/etc/gentensor.md).
;
; The kind of an element (M's `MElem`) is a number here: 0 u8, 1 i8, 2 u16, 3 i16, 4 u32, 5 i32,
; 6 u64, 7 i64, 8 real, 9 value; one entry for each kind gives its number to the helpers below. The
; code for every type knows no kind and gives 9: the kind the tensor keeps is taken (`rg_ek_in`).
; U8, U16 and U32 tensors are packed; i8, i16, i32, u64 and i64 tensors hold words, each element
; cut to its width; Real tensors the bits of the Reals.
;
; The axes of a read or a write are one tuple (layout's `axes words`): an Int for an axis read at
; one place; for an axis kept, the tuple (letter, from, to), letter -1 when it has none and from
; and to unit when the whole axis is kept. `to` is not in the range. The axes after the last given
; are kept whole. A read of one element gives the element; a read that keeps an axis gives a new
; tensor of the axes kept. A write sets the element, or each element of the region: from the
; elements of a tensor given, in their order, or to one value given.

; The size of axis i of tensor t.
define internal i64 @rg_tn_dim(i64 %t, i64 %i) {
  %d = call i64 @rg_t_dims(i64 %t)
  %z = call i64 @rg_word_at(i64 %d, i64 %i)
  ret i64 %z
}

; Word w cut to the width of element kind ek (zero or sign extended); words and Reals pass.
define internal i64 @rg_ek_fit(i64 %ek, i64 %w) {
entry:
  %narrow = icmp ult i64 %ek, 6
  br i1 %narrow, label %cut, label %whole
cut:
  %half = lshr i64 %ek, 1
  %bits = shl i64 8, %half
  %sh = sub i64 64, %bits
  %up = shl i64 %w, %sh
  %sg = and i64 %ek, 1
  %signed = icmp ne i64 %sg, 0
  %s = ashr i64 %up, %sh
  %u = lshr i64 %up, %sh
  %r = select i1 %signed, i64 %s, i64 %u
  ret i64 %r
whole:
  ret i64 %w
}

; The word of value v as an element of kind ek: an Int cut to its width, the bits of a Real, any other
; value itself, whose holder is still that of v.
define internal i64 @rg_ek_word(i64 %ek, i64 %v) {
entry:
  switch i64 %ek, label %int [ i64 8, label %real
                               i64 9, label %value ]
real:
  %x = call double @rg_num_of(i64 %v)
  %w = bitcast double %x to i64
  ret i64 %w
value:
  ret i64 %v
int:
  %raw = call i64 @rg_int_of(i64 %v)
  %f = call i64 @rg_ek_fit(i64 %ek, i64 %raw)
  ret i64 %f
}

; The word of value v put into an element of kind ek: as its word at the kind, when an Int is in the
; range of the kind; else the program stops, saying the kind and its range (FR-COMP-022 point 2,
; FR-COMP-031 point 4). A number read at a kind in a loop is cut (rg_ek_word); one put is checked.
@rg_msg_range_u8 = private constant [24 x i8] c"U8 element out of 0..255"
@rg_msg_range_i8 = private constant [27 x i8] c"I8 element out of -128..127"
@rg_msg_range_u16 = private constant [27 x i8] c"U16 element out of 0..65535"
@rg_msg_range_i16 = private constant [32 x i8] c"I16 element out of -32768..32767"
@rg_msg_range_u32 = private constant [32 x i8] c"U32 element out of 0..4294967295"
@rg_msg_range_i32 = private constant [42 x i8] c"I32 element out of -2147483648..2147483647"
define internal i64 @rg_ek_put(i64 %ek, i64 %v) {
entry:
  %w = call i64 @rg_ek_word(i64 %ek, i64 %v)
  %narrow = icmp ult i64 %ek, 6
  br i1 %narrow, label %int, label %good
int:
  %raw = call i64 @rg_int_of(i64 %v)
  %same = icmp eq i64 %w, %raw
  br i1 %same, label %good, label %bad
good:
  ret i64 %w
bad:
  switch i64 %ek, label %good [ i64 0, label %u8 i64 1, label %i8 i64 2, label %u16 i64 3, label %i16 i64 4, label %u32 i64 5, label %i32 ]
u8:
  call void @rg_fatal(ptr @rg_msg_range_u8, i64 24)
  unreachable
i8:
  call void @rg_fatal(ptr @rg_msg_range_i8, i64 27)
  unreachable
u16:
  call void @rg_fatal(ptr @rg_msg_range_u16, i64 27)
  unreachable
i16:
  call void @rg_fatal(ptr @rg_msg_range_i16, i64 32)
  unreachable
u32:
  call void @rg_fatal(ptr @rg_msg_range_u32, i64 32)
  unreachable
i32:
  call void @rg_fatal(ptr @rg_msg_range_i32, i64 42)
  unreachable
}

; The value of an element of kind ek held as word w, with a holder of its own.
define internal i64 @rg_ek_value(i64 %ek, i64 %w) {
entry:
  switch i64 %ek, label %int [ i64 8, label %real
                               i64 9, label %value ]
real:
  %x = bitcast i64 %w to double
  %r = call i64 @rg_real(double %x)
  ret i64 %r
value:
  %c = call i64 @rg_clone(i64 %w)
  ret i64 %c
int:
  %f = call i64 @rg_ek_fit(i64 %ek, i64 %w)
  %i = call i64 @rg_box_int(i64 %f)
  ret i64 %i
}

; The kind the elements of tensor t are read and written at, where the program gives kind ek: values in
; a tensor of values; ek; or, where the program knows none (9), the one the tensor keeps.
define internal i64 @rg_ek_in(i64 %ek, i64 %t) {
entry:
  %k = call i64 @rg_t_kind(i64 %t)
  %held = icmp eq i64 %k, 6
  %untold = icmp eq i64 %ek, 9
  %ask = or i1 %held, %untold
  br i1 %ask, label %kept, label %told
told:
  ret i64 %ek
kept:
  switch i64 %k, label %int [ i64 2, label %real
                              i64 3, label %byte
                              i64 4, label %half
                              i64 5, label %word
                              i64 6, label %value ]
int:
  ret i64 7
real:
  ret i64 8
byte:
  ret i64 0
half:
  ret i64 2
word:
  ret i64 4
value:
  ret i64 9
}

; The value of an element of tensor t held as word w, with a holder of its own.
define internal i64 @rg_tn_value(i64 %t, i64 %w) {
  %ek = call i64 @rg_ek_in(i64 9, i64 %t)
  %v = call i64 @rg_ek_value(i64 %ek, i64 %w)
  ret i64 %v
}

; Word w of an element of kind ek, held once more when it is a value.
define internal i64 @rg_ek_held(i64 %ek, i64 %w) alwaysinline {
entry:
  %isv = icmp eq i64 %ek, 9
  br i1 %isv, label %value, label %number
value:
  %c = call i64 @rg_clone(i64 %w)
  ret i64 %c
number:
  ret i64 %w
}

; Word w (borrowed) stored as element o, of kind ek and 2^lg bytes, of the data at d, in the place of
; the element that was there, which a tensor of values lets go after.
define internal void @rg_ek_store(i64 %ek, i64 %d, i64 %o, i64 %lg, i64 %w) alwaysinline {
entry:
  %isv = icmp eq i64 %ek, 9
  br i1 %isv, label %value, label %number
value:
  %c = call i64 @rg_clone(i64 %w)
  %old = call i64 @rg_word_at(i64 %d, i64 %o)
  call void @rg_word_set(i64 %d, i64 %o, i64 %c)
  %x = call i64 @rg_drop(i64 %old)
  ret void
number:
  call void @rg_fuse_put(i64 %d, i64 %o, i64 %lg, i64 %w)
  ret void
}

; A new tensor of element kind ek, of rank axes of the sizes at dims, none of its elements set: its maker writes each one,
; once, and reads none before. Where something is added to the elements, or a write gives up what a place held, the zeros
; are asked for apart (`rg_t_zeroed`).
define internal i64 @rg_ek_unset(i64 %ek, i64 %rank, i64 %dims) {
entry:
  %small = icmp ult i64 %ek, 6
  %odd = and i64 %ek, 1
  %even = icmp eq i64 %odd, 0
  %packed = and i1 %small, %even
  br i1 %packed, label %pk, label %words
pk:
  %lg = lshr i64 %ek, 1
  %p = call i64 @rg_pk_unset(i64 %rank, i64 %dims, i64 %lg)
  ret i64 %p
words:
  %t = call i64 @rg_t_unset(i64 %dims, i64 %rank)
  %kind = call i64 @rg_ek_kind(i64 %ek)
  call void @rg_t_set_kind(i64 %t, i64 %kind)
  ret i64 %t
}

; The kind a tensor of elements of kind ek keeps: 3, 4 and 5 for u8, u16 and u32, 2 for real, 6 for value, 1 for the others.
define internal i64 @rg_ek_kind(i64 %ek) {
entry:
  %small = icmp ult i64 %ek, 6
  %odd = and i64 %ek, 1
  %even = icmp eq i64 %odd, 0
  %packed = and i1 %small, %even
  %lg = lshr i64 %ek, 1
  %pk = add i64 %lg, 3
  %isr = icmp eq i64 %ek, 8
  %isv = icmp eq i64 %ek, 9
  %numbers = select i1 %isr, i64 2, i64 1
  %words = select i1 %isv, i64 6, i64 %numbers
  %kind = select i1 %packed, i64 %pk, i64 %words
  ret i64 %kind
}

@rg_msg_size_low = private constant [12 x i8] c"a tensor of "
@rg_msg_size_low_end = private constant [44 x i8] c" elements along an axis: a size is 0 or more"
declare void @rg_fatal_count(ptr, i64, i64, ptr, i64) noreturn

; The same, its axes the sizes in the tuple sizes (Ints). One below 0 stops the run.
define internal i64 @rg_tn_unset(i64 %ek, i64 %sizes) {
entry:
  %r = call i64 @rg_parts_n(i64 %sizes)
  %r1 = add i64 %r, 1
  %bytes = shl i64 %r1, 3
  %dims = call i64 @rg_alloc(i64 %bytes)
  br label %walk
walk:
  %i = phi i64 [ 0, %entry ], [ %i1, %set ]
  %more = icmp ult i64 %i, %r
  br i1 %more, label %put, label %made
put:
  %zv = call i64 @rg_part(i64 %sizes, i64 %i)
  %z = call i64 @rg_int_of(i64 %zv)
  %zneg = icmp slt i64 %z, 0
  br i1 %zneg, label %low, label %set
low:
  call void @rg_fatal_count(ptr @rg_msg_size_low, i64 12, i64 %z, ptr @rg_msg_size_low_end, i64 44)
  unreachable
set:
  call void @rg_word_set(i64 %dims, i64 %i, i64 %z)
  %i1 = add i64 %i, 1
  br label %walk
made:
  %t = call i64 @rg_ek_unset(i64 %ek, i64 %r, i64 %dims)
  call void @rg_free(i64 %dims)
  ret i64 %t
}

; A new tensor of the kind of t, of rank axes of the sizes at dims, none of its elements set (`rg_ek_unset`).
define i64 @rg_tn_like(i64 %t, i64 %rank, i64 %dims) {
entry:
  %lg = call i64 @rg_t_lg(i64 %t)
  %pk = icmp ult i64 %lg, 3
  br i1 %pk, label %packed, label %words
packed:
  %p = call i64 @rg_pk_unset(i64 %rank, i64 %dims, i64 %lg)
  ret i64 %p
words:
  %w = call i64 @rg_t_unset(i64 %dims, i64 %rank)
  %k = call i64 @rg_t_kind(i64 %t)
  call void @rg_t_set_kind(i64 %w, i64 %k)
  ret i64 %w
}

; The range (from, to) of kept axis a over an axis of n elements: the whole axis when a gives
; none; stops when it does not lie in the axis.
define internal void @rg_axis_range(i64 %a, i64 %n, ptr %lo, ptr %hi) {
entry:
  %lv = call i64 @rg_part(i64 %a, i64 1)
  %hv = call i64 @rg_part(i64 %a, i64 2)
  %unit = call i64 @rg_repr_unit()
  %nolo = icmp eq i64 %lv, %unit
  br i1 %nolo, label %whole, label %given
whole:
  store i64 0, ptr %lo, align 8
  store i64 %n, ptr %hi, align 8
  ret void
given:
  %l = call i64 @rg_int_of(i64 %lv)
  %h = call i64 @rg_int_of(i64 %hv)
  %c1 = icmp slt i64 %l, 0
  %c2 = icmp slt i64 %h, %l
  %c3 = icmp sgt i64 %h, %n
  %c12 = or i1 %c1, %c2
  %bad = or i1 %c12, %c3
  br i1 %bad, label %oob, label %ok
ok:
  store i64 %l, ptr %lo, align 8
  store i64 %h, ptr %hi, align 8
  ret void
oob:
  call void @rg_oob()
  unreachable
}

; The region of tensor t, of r axes, that the axes ax name, written at reg: r first places,
; then r counts, then r flags (1: the axis is kept), then r words for the sizes of the axes kept
; (`rg_tn_kept_dims`), then the r sizes of t. A walk writes over the first and the last of these (`rg_tn_first`). They lie in the frame of the
; function that goes over the region: they are five words an axis, and a write into a tensor reserves no block for them
; (FR-COMP-047 point 16). Gives the number of axes kept.
define internal i64 @rg_tn_region(i64 %t, i64 %ax, i64 %reg, i64 %r) {
entry:
  %lop = alloca i64, align 8
  %hip = alloca i64, align 8
  %na = call i64 @rg_parts_n(i64 %ax)
  %r8 = shl i64 %r, 3
  %cnt0 = add i64 %reg, %r8
  %kept0 = add i64 %cnt0, %r8
  %many = icmp ugt i64 %na, %r
  br i1 %many, label %bad, label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %next ]
  %nk = phi i64 [ 0, %entry ], [ %nk1, %next ]
  %more = icmp ult i64 %i, %r
  br i1 %more, label %body, label %done
body:
  %dim = call i64 @rg_tn_dim(i64 %t, i64 %i)
  %r32 = shl i64 %r, 5
  %shape0 = add i64 %reg, %r32
  %so = shl i64 %i, 3
  %sa = add i64 %shape0, %so
  call void @rg_st(i64 %sa, i64 %dim)
  %given = icmp ult i64 %i, %na
  br i1 %given, label %axis, label %rest
rest:
  br label %next
axis:
  %a = call i64 @rg_part(i64 %ax, i64 %i)
  %isk = call i1 @rg_is_tuple(i64 %a)
  br i1 %isk, label %range, label %index
range:
  call void @rg_axis_range(i64 %a, i64 %dim, ptr %lop, ptr %hip)
  %lo = load i64, ptr %lop, align 8
  %hi = load i64, ptr %hip, align 8
  %rn = sub i64 %hi, %lo
  br label %next
index:
  %k = call i64 @rg_index_of(i64 %a)
  %ok = icmp ult i64 %k, %dim
  br i1 %ok, label %next, label %bad
next:
  %plo = phi i64 [ 0, %rest ], [ %lo, %range ], [ %k, %index ]
  %pn = phi i64 [ %dim, %rest ], [ %rn, %range ], [ 1, %index ]
  %pk = phi i64 [ 1, %rest ], [ 1, %range ], [ 0, %index ]
  %io = shl i64 %i, 3
  %la = add i64 %reg, %io
  call void @rg_st(i64 %la, i64 %plo)
  %ca = add i64 %cnt0, %io
  call void @rg_st(i64 %ca, i64 %pn)
  %ka = add i64 %kept0, %io
  call void @rg_st(i64 %ka, i64 %pk)
  %nk1 = add i64 %nk, %pk
  %i1 = add i64 %i, 1
  br label %loop
done:
  ret i64 %nk
bad:
  call void @rg_oob()
  unreachable
}

; The number of elements of the region at reg (rank r).
define internal i64 @rg_tn_total(i64 %reg, i64 %r) {
entry:
  %r8 = shl i64 %r, 3
  %cnt0 = add i64 %reg, %r8
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %body ]
  %p = phi i64 [ 1, %entry ], [ %p1, %body ]
  %more = icmp ult i64 %i, %r
  br i1 %more, label %body, label %done
body:
  %n = call i64 @rg_word_at(i64 %cnt0, i64 %i)
  %p1 = mul i64 %p, %n
  %i1 = add i64 %i, 1
  br label %loop
done:
  ret i64 %p
}

; The sizes of the axes kept of the region at reg (rank r), in their order, written at dims.
define internal void @rg_tn_kept_dims(i64 %reg, i64 %r, i64 %dims) {
entry:
  %r8 = shl i64 %r, 3
  %cnt0 = add i64 %reg, %r8
  %kept0 = add i64 %cnt0, %r8
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %next ]
  %m = phi i64 [ 0, %entry ], [ %m1, %next ]
  %more = icmp ult i64 %i, %r
  br i1 %more, label %body, label %done
body:
  %kf = call i64 @rg_word_at(i64 %kept0, i64 %i)
  %kept = icmp ne i64 %kf, 0
  br i1 %kept, label %put, label %next
put:
  %n = call i64 @rg_word_at(i64 %cnt0, i64 %i)
  call void @rg_word_set(i64 %dims, i64 %m, i64 %n)
  %mp = add i64 %m, 1
  br label %next
next:
  %m1 = phi i64 [ %m, %body ], [ %mp, %put ]
  %i1 = add i64 %i, 1
  br label %loop
done:
  ret void
}

; The place among the elements of t (rank r) of the first element of the region at reg, which is then ready to be walked: the
; sizes of t give way to the distance between two neighbours along each axis, and the first places to how far the walk has
; come along each axis.
define internal i64 @rg_tn_first(i64 %reg, i64 %r) {
entry:
  %r32 = shl i64 %r, 5
  %far0 = add i64 %reg, %r32
  br label %loop
loop:
  %i = phi i64 [ %r, %entry ], [ %im, %body ]
  %off = phi i64 [ 0, %entry ], [ %off1, %body ]
  %far = phi i64 [ 1, %entry ], [ %far1, %body ]
  %more = icmp ugt i64 %i, 0
  br i1 %more, label %body, label %done
body:
  %im = sub i64 %i, 1
  %lo = call i64 @rg_word_at(i64 %reg, i64 %im)
  %dim = call i64 @rg_word_at(i64 %far0, i64 %im)
  call void @rg_word_set(i64 %far0, i64 %im, i64 %far)
  call void @rg_word_set(i64 %reg, i64 %im, i64 0)
  %d = mul i64 %lo, %far
  %off1 = add i64 %off, %d
  %far1 = mul i64 %far, %dim
  br label %loop
done:
  ret i64 %off
}

; The place of the element after the one at place o, in the order of the region's elements: one further along the last axis,
; and at its end back to its start and one further along the axis before. So a walk costs a few steps an element, whatever
; the number of axes. After the last element it is the first again.
define internal i64 @rg_tn_next(i64 %reg, i64 %r, i64 %o) {
entry:
  %r8 = shl i64 %r, 3
  %cnt0 = add i64 %reg, %r8
  %r32 = shl i64 %r, 5
  %far0 = add i64 %reg, %r32
  br label %loop
loop:
  %i = phi i64 [ %r, %entry ], [ %im, %back ]
  %off = phi i64 [ %o, %entry ], [ %off2, %back ]
  %more = icmp ugt i64 %i, 0
  br i1 %more, label %axis, label %done
axis:
  %im = sub i64 %i, 1
  %k = call i64 @rg_word_at(i64 %reg, i64 %im)
  %n = call i64 @rg_word_at(i64 %cnt0, i64 %im)
  %far = call i64 @rg_word_at(i64 %far0, i64 %im)
  %k1 = add i64 %k, 1
  %in = icmp ult i64 %k1, %n
  br i1 %in, label %ahead, label %back
ahead:
  call void @rg_word_set(i64 %reg, i64 %im, i64 %k1)
  %off1 = add i64 %off, %far
  ret i64 %off1
back:
  call void @rg_word_set(i64 %reg, i64 %im, i64 0)
  %gone = mul i64 %k, %far
  %off2 = sub i64 %off, %gone
  br label %loop
done:
  ret i64 %off
}

; 1 when tensor v has the nk axes kept of the region at reg (rank r), each of the size it has there.
define internal i1 @rg_tn_alike(i64 %v, i64 %reg, i64 %r, i64 %nk) {
entry:
  %vr = call i64 @rg_t_rank(i64 %v)
  %ranks = icmp eq i64 %vr, %nk
  br i1 %ranks, label %walk, label %no
walk:
  %dims = call i64 @rg_t_dims(i64 %v)
  %r8 = shl i64 %r, 3
  %cnt0 = add i64 %reg, %r8
  %kept0 = add i64 %cnt0, %r8
  br label %loop
loop:
  %i = phi i64 [ 0, %walk ], [ %i1, %next ]
  %m = phi i64 [ 0, %walk ], [ %m1, %next ]
  %more = icmp ult i64 %i, %r
  br i1 %more, label %body, label %yes
body:
  %kf = call i64 @rg_word_at(i64 %kept0, i64 %i)
  %kept = icmp ne i64 %kf, 0
  br i1 %kept, label %size, label %next
size:
  %n = call i64 @rg_word_at(i64 %cnt0, i64 %i)
  %z = call i64 @rg_word_at(i64 %dims, i64 %m)
  %same = icmp eq i64 %n, %z
  %mp = add i64 %m, 1
  br i1 %same, label %next, label %no
next:
  %m1 = phi i64 [ %m, %body ], [ %mp, %size ]
  %i1 = add i64 %i, 1
  br label %loop
yes:
  ret i1 true
no:
  ret i1 false
}

; The read of tensor t at the axes ax, for element kind ek: the element, or a new tensor of the axes
; kept, each of its elements with a holder of its own.
define internal i64 @rg_tensor_read(i64 %ek0, i64 %t, i64 %ax) {
entry:
  %ek = call i64 @rg_ek_in(i64 %ek0, i64 %t)
  %r = call i64 @rg_t_rank(i64 %t)
  %lg = call i64 @rg_t_lg(i64 %t)
  %src = call i64 @rg_t_data(i64 %t)
  %r1 = add i64 %r, 1
  %words = mul i64 %r1, 5
  %regp = alloca i64, i64 %words, align 8
  %reg = ptrtoint ptr %regp to i64
  %nk = call i64 @rg_tn_region(i64 %t, i64 %ax, i64 %reg, i64 %r)
  %off = call i64 @rg_tn_first(i64 %reg, i64 %r)
  %one = icmp eq i64 %nk, 0
  br i1 %one, label %elem, label %sub
elem:
  %ew = call i64 @rg_fuse_get(i64 %src, i64 %off, i64 %lg)
  %ev = call i64 @rg_ek_value(i64 %ek, i64 %ew)
  ret i64 %ev
sub:
  %r24 = mul i64 %r, 24
  %dims = add i64 %reg, %r24
  call void @rg_tn_kept_dims(i64 %reg, i64 %r, i64 %dims)
  %res = call i64 @rg_tn_like(i64 %t, i64 %nk, i64 %dims)
  %dst = call i64 @rg_t_data(i64 %res)
  %total = call i64 @rg_tn_total(i64 %reg, i64 %r)
  br label %loop
loop:
  %q = phi i64 [ 0, %sub ], [ %q1, %body ]
  %o = phi i64 [ %off, %sub ], [ %o1, %body ]
  %more = icmp ult i64 %q, %total
  br i1 %more, label %body, label %done
body:
  %w0 = call i64 @rg_fuse_get(i64 %src, i64 %o, i64 %lg)
  %w = call i64 @rg_ek_held(i64 %ek, i64 %w0)
  call void @rg_fuse_put(i64 %dst, i64 %q, i64 %lg, i64 %w)
  %o1 = call i64 @rg_tn_next(i64 %reg, i64 %r, i64 %o)
  %q1 = add i64 %q, 1
  br label %loop
done:
  ret i64 %res
}

; The write into tensor t, in place, at the axes ax of v, for element kind ek (t and v borrowed): v
; the element where no axis is kept; else each element of the region from the one of tensor v at its
; place, or v itself in each where v is no tensor. A tensor v has the axes kept, each of the size of the region
; there: of any other nothing is written, and the run stops. An element read of or written into a tensor of
; values goes as a value, a number of another tensor as its word. Gives unit, the value of the
; statement that writes (`t_(i) = v`).
define internal i64 @rg_tensor_write(i64 %ek0, i64 %t, i64 %ax, i64 %v) {
entry:
  %ek = call i64 @rg_ek_in(i64 %ek0, i64 %t)
  %r = call i64 @rg_t_rank(i64 %t)
  %lg = call i64 @rg_t_lg(i64 %t)
  %dst = call i64 @rg_t_data(i64 %t)
  %r1 = add i64 %r, 1
  %words = mul i64 %r1, 5
  %regp = alloca i64, i64 %words, align 8
  %reg = ptrtoint ptr %regp to i64
  %nk = call i64 @rg_tn_region(i64 %t, i64 %ax, i64 %reg, i64 %r)
  %total = call i64 @rg_tn_total(i64 %reg, i64 %r)
  %off = call i64 @rg_tn_first(i64 %reg, i64 %r)
  %vt = call i1 @rg_is_tensor(i64 %v)
  %kept = icmp ne i64 %nk, 0
  %many = and i1 %vt, %kept
  br i1 %many, label %from, label %one
one:
  %w1 = call i64 @rg_ek_put(i64 %ek, i64 %v)
  br label %oloop
oloop:
  %q = phi i64 [ 0, %one ], [ %q1, %obody ]
  %o = phi i64 [ %off, %one ], [ %o1, %obody ]
  %omore = icmp ult i64 %q, %total
  br i1 %omore, label %obody, label %done
obody:
  call void @rg_ek_store(i64 %ek, i64 %dst, i64 %o, i64 %lg, i64 %w1)
  %o1 = call i64 @rg_tn_next(i64 %reg, i64 %r, i64 %o)
  %q1 = add i64 %q, 1
  br label %oloop
from:
  %alike = call i1 @rg_tn_alike(i64 %v, i64 %reg, i64 %r, i64 %nk)
  br i1 %alike, label %data, label %unlike
unlike:
  %x = call i64 @rg_shapes_differ()
  unreachable
data:
  %vlg = call i64 @rg_t_lg(i64 %v)
  %vd = call i64 @rg_t_data(i64 %v)
  %isr = icmp eq i64 %ek, 8
  %tv = icmp eq i64 %ek, 9
  %vv = call i1 @rg_t_counted(i64 %v)
  %values = or i1 %tv, %vv
  br label %floop
floop:
  %p = phi i64 [ 0, %data ], [ %p1, %next ]
  %fo = phi i64 [ %off, %data ], [ %fo1, %next ]
  %fmore = icmp ult i64 %p, %total
  br i1 %fmore, label %fbody, label %done
fbody:
  %w0 = call i64 @rg_fuse_get(i64 %vd, i64 %p, i64 %vlg)
  br i1 %values, label %fvalue, label %fword
fvalue:
  %e = call i64 @rg_tn_value(i64 %v, i64 %w0)
  %ew = call i64 @rg_ek_put(i64 %ek, i64 %e)
  call void @rg_ek_store(i64 %ek, i64 %dst, i64 %fo, i64 %lg, i64 %ew)
  %ed = call i64 @rg_drop(i64 %e)
  br label %next
fword:
  %wf = call i64 @rg_ek_fit(i64 %ek, i64 %w0)
  %w = select i1 %isr, i64 %w0, i64 %wf
  call void @rg_fuse_put(i64 %dst, i64 %fo, i64 %lg, i64 %w)
  br label %next
next:
  %fo1 = call i64 @rg_tn_next(i64 %reg, i64 %r, i64 %fo)
  %p1 = add i64 %p, 1
  br label %floop
done:
  %u = call i64 @rg_repr_unit()
  ret i64 %u
}

; A tensor of element kind ek of the sizes in tuple sizes (Ints): the leaves from tuple items
; (0: none) in their order, the rest fill.
define internal i64 @rg_tn_made(i64 %ek, i64 %sizes, i64 %items, i64 %fill) {
  %r = call i64 @rg_tn_built(i64 %ek, i64 %sizes, i64 %items, i64 %fill, i64 0)
  ret i64 %r
}

; The same, the value that fills it copied for each element as way says (`value_copied`).
define internal i64 @rg_tn_built(i64 %ek, i64 %sizes, i64 %items, i64 %fill, i64 %way) {
entry:
  %t = call i64 @rg_tn_unset(i64 %ek, i64 %sizes)
  %lg = call i64 @rg_t_lg(i64 %t)
  %d = call i64 @rg_t_data(i64 %t)
  %n = call i64 @rg_t_len(i64 %t)
  %fw = call i64 @rg_ek_put(i64 %ek, i64 %fill)
  %hasi = icmp ne i64 %items, 0
  br i1 %hasi, label %cnt, label %el
cnt:
  %np = call i64 @rg_parts_n(i64 %items)
  br label %el
el:
  %ni = phi i64 [ 0, %entry ], [ %np, %cnt ]
  br label %eloop
eloop:
  %q = phi i64 [ 0, %el ], [ %q1, %eput ]
  %emore = icmp ult i64 %q, %n
  br i1 %emore, label %ebody, label %edone
ebody:
  %fromi = icmp ult i64 %q, %ni
  br i1 %fromi, label %eitem, label %efill
efill:
  %fc = call i64 @rg_ek_filled(i64 %ek, i64 %fw, i64 %way)
  br label %eput
eitem:
  %iv = call i64 @rg_part(i64 %items, i64 %q)
  %ib = call i64 @rg_ek_put(i64 %ek, i64 %iv)
  %iw = call i64 @rg_ek_held(i64 %ek, i64 %ib)
  br label %eput
eput:
  %w = phi i64 [ %fc, %efill ], [ %iw, %eitem ]
  call void @rg_fuse_put(i64 %d, i64 %q, i64 %lg, i64 %w)
  %q1 = add i64 %q, 1
  br label %eloop
edone:
  ret i64 %t
}

; Word w of the value that fills a tensor of kind ek, for one of its elements: a number as it is, a value
; copied as way says, with a holder of its own.
define internal i64 @rg_ek_filled(i64 %ek, i64 %w, i64 %way) alwaysinline {
entry:
  %isv = icmp eq i64 %ek, 9
  br i1 %isv, label %value, label %number
value:
  %c = call i64 @rg_value_copied(i64 %w, i64 %way)
  ret i64 %c
number:
  ret i64 %w
}

; ── Regions of tensors (16 R16) ──
; A region is a tuple the layout reads in place (`region made words`, `region address`): 0 the
; tensor, whose holder it takes; 1 the number n of its axes, the rank of the tensor; 2 the count
; of its places, a product of the counts of the axes gone along; 3 the place of its first element,
; in elements; 4 the kind of its elements; then for each axis a, at 5 + 4a, its way (0 gone along,
; 1 given whole, 2 fixed), its first place, its count and the elements between two of its places;
; each an Int. A place is the number of a place gone along, the last
; axis fastest.

; region new (ek, t, codes): the region of tensor t of element kind ek that codes give, a tuple of
; the way of each axis written and its parts: its first place and its count (gone along, given
; whole) or its index (fixed). With no axis written every axis is gone along; else the axes after
; those written are given whole. A range outside its axis, an index outside it or more axes than t
; has stop the run, once, here. t is taken: the region keeps the holder it is given, and lets the tensor go
; when it goes. ek and codes are left as they were.
define i64 @rg_region_new(i64 %ek, i64 %t, i64 %codes) {
entry:
  %n = call i64 @rg_t_rank(i64 %t)
  %na = call i64 @rg_parts_n(i64 %codes)
  %none = icmp eq i64 %na, 0
  %rest = select i1 %none, i64 0, i64 1
  %n4 = shl i64 %n, 2
  %size = add i64 %n4, 5
  %r = call i64 @rg_tuple_new(i64 %size)
  %b = call i64 @rg_parts_at(i64 %r)
  br label %axes
axes:
  %a = phi i64 [ 0, %entry ], [ %a1, %put ]
  %p = phi i64 [ 0, %entry ], [ %p1, %put ]
  %more = icmp ult i64 %a, %n
  br i1 %more, label %axis, label %laid
axis:
  %z = call i64 @rg_tn_dim(i64 %t, i64 %a)
  %written = icmp ult i64 %p, %na
  br i1 %written, label %coded, label %past
past:
  br label %put
coded:
  %wv = call i64 @rg_part(i64 %codes, i64 %p)
  %w = call i64 @rg_int_of(i64 %wv)
  %pf = add i64 %p, 1
  %fv = call i64 @rg_part(i64 %codes, i64 %pf)
  %f = call i64 @rg_int_of(i64 %fv)
  %fixed = icmp eq i64 %w, 2
  br i1 %fixed, label %index, label %range
index:
  %ilow = icmp slt i64 %f, 0
  %ihigh = icmp sge i64 %f, %z
  %iout = or i1 %ilow, %ihigh
  br i1 %iout, label %bad, label %indexed
indexed:
  %pi = add i64 %p, 2
  br label %put
range:
  %pc = add i64 %p, 2
  %cv = call i64 @rg_part(i64 %codes, i64 %pc)
  %c = call i64 @rg_int_of(i64 %cv)
  %rlow = icmp slt i64 %f, 0
  %rneg = icmp slt i64 %c, 0
  %top = add i64 %f, %c
  %rhigh = icmp sgt i64 %top, %z
  %r1 = or i1 %rlow, %rneg
  %rout = or i1 %r1, %rhigh
  br i1 %rout, label %bad, label %ranged
ranged:
  %pr = add i64 %p, 3
  br label %put
put:
  %way = phi i64 [ %rest, %past ], [ 2, %indexed ], [ %w, %ranged ]
  %first = phi i64 [ 0, %past ], [ %f, %indexed ], [ %f, %ranged ]
  %count = phi i64 [ %z, %past ], [ 1, %indexed ], [ %c, %ranged ]
  %p1 = phi i64 [ %p, %past ], [ %pi, %indexed ], [ %pr, %ranged ]
  %at = shl i64 %a, 2
  %at0 = add i64 %at, 5
  %wayv = call i64 @rg_int(i64 %way)
  call void @rg_word_set(i64 %b, i64 %at0, i64 %wayv)
  %at1 = add i64 %at0, 1
  %firstv = call i64 @rg_int(i64 %first)
  call void @rg_word_set(i64 %b, i64 %at1, i64 %firstv)
  %at2 = add i64 %at0, 2
  %countv = call i64 @rg_int(i64 %count)
  call void @rg_word_set(i64 %b, i64 %at2, i64 %countv)
  %at3 = add i64 %at0, 3
  call void @rg_word_set(i64 %b, i64 %at3, i64 %z)
  %a1 = add i64 %a, 1
  br label %axes
laid:
  %all = icmp eq i64 %p, %na
  br i1 %all, label %spaced, label %bad
spaced:
  br label %back
back:
  %k = phi i64 [ %n, %spaced ], [ %km, %stepped ]
  %step = phi i64 [ 1, %spaced ], [ %step1, %stepped ]
  %places = phi i64 [ 1, %spaced ], [ %places1, %stepped ]
  %base = phi i64 [ 0, %spaced ], [ %base1, %stepped ]
  %left = icmp ugt i64 %k, 0
  br i1 %left, label %stepped, label %made
stepped:
  %km = sub i64 %k, 1
  %bt = shl i64 %km, 2
  %b0 = add i64 %bt, 5
  %wa = call i64 @rg_part(i64 %r, i64 %b0)
  %wk = call i64 @rg_int_of(i64 %wa)
  %b1 = add i64 %b0, 1
  %fa = call i64 @rg_part(i64 %r, i64 %b1)
  %fk = call i64 @rg_int_of(i64 %fa)
  %b2 = add i64 %b0, 2
  %ca = call i64 @rg_part(i64 %r, i64 %b2)
  %ck = call i64 @rg_int_of(i64 %ca)
  %b3 = add i64 %b0, 3
  %zk = call i64 @rg_part(i64 %r, i64 %b3)
  %dv = call i64 @rg_int(i64 %step)
  call void @rg_word_set(i64 %b, i64 %b3, i64 %dv)
  %step1 = mul i64 %step, %zk
  %gone = icmp eq i64 %wk, 0
  %pk = mul i64 %places, %ck
  %places1 = select i1 %gone, i64 %pk, i64 %places
  %fd = mul i64 %fk, %step
  %base1 = add i64 %base, %fd
  br label %back
made:
  call void @rg_word_set(i64 %b, i64 0, i64 %t)
  %nv = call i64 @rg_int(i64 %n)
  call void @rg_word_set(i64 %b, i64 1, i64 %nv)
  %pv = call i64 @rg_int(i64 %places)
  call void @rg_word_set(i64 %b, i64 2, i64 %pv)
  %bv = call i64 @rg_int(i64 %base)
  call void @rg_word_set(i64 %b, i64 3, i64 %bv)
  %ekv = call i64 @rg_int(i64 %ek)
  call void @rg_word_set(i64 %b, i64 4, i64 %ekv)
  ret i64 %r
bad:
  call void @rg_oob()
  unreachable
}

; Part j of axis a of region r, as a number.
define internal i64 @rg_region_word(i64 %r, i64 %a, i64 %j) {
  %at = shl i64 %a, 2
  %at0 = add i64 %at, 5
  %k = add i64 %at0, %j
  %v = call i64 @rg_part(i64 %r, i64 %k)
  %w = call i64 @rg_int_of(i64 %v)
  ret i64 %w
}

; The axes of the tensor of region r at place c (an Int), as a read or a write of the tensor takes
; them: an axis gone along at its place, an axis fixed at its index, an axis given whole kept over
; its range. Stops when c is no place of the region.
define internal i64 @rg_region_axes(i64 %r, i64 %cv) {
entry:
  %c = call i64 @rg_int_of(i64 %cv)
  %pv = call i64 @rg_part(i64 %r, i64 2)
  %places = call i64 @rg_int_of(i64 %pv)
  %inside = icmp ult i64 %c, %places
  br i1 %inside, label %start, label %bad
start:
  %nv = call i64 @rg_part(i64 %r, i64 1)
  %n = call i64 @rg_int_of(i64 %nv)
  %o = call i64 @rg_tuple_new(i64 %n)
  %b = call i64 @rg_parts_at(i64 %o)
  br label %loop
loop:
  %i = phi i64 [ %n, %start ], [ %im, %put ]
  %rem = phi i64 [ %c, %start ], [ %rem1, %put ]
  %more = icmp ugt i64 %i, 0
  br i1 %more, label %body, label %done
body:
  %im = sub i64 %i, 1
  %way = call i64 @rg_region_word(i64 %r, i64 %im, i64 0)
  %first = call i64 @rg_region_word(i64 %r, i64 %im, i64 1)
  %count = call i64 @rg_region_word(i64 %r, i64 %im, i64 2)
  switch i64 %way, label %one [ i64 0, label %along
                                i64 1, label %whole ]
along:
  %j = urem i64 %rem, %count
  %rq = udiv i64 %rem, %count
  %k = add i64 %first, %j
  %kv = call i64 @rg_int(i64 %k)
  br label %put
whole:
  %kept = call i64 @rg_tuple_new(i64 3)
  %kb = call i64 @rg_parts_at(i64 %kept)
  %nol = call i64 @rg_int(i64 -1)
  call void @rg_word_set(i64 %kb, i64 0, i64 %nol)
  %fv = call i64 @rg_int(i64 %first)
  call void @rg_word_set(i64 %kb, i64 1, i64 %fv)
  %top = add i64 %first, %count
  %tv = call i64 @rg_int(i64 %top)
  call void @rg_word_set(i64 %kb, i64 2, i64 %tv)
  br label %put
one:
  %iv = call i64 @rg_int(i64 %first)
  br label %put
put:
  %x = phi i64 [ %kv, %along ], [ %kept, %whole ], [ %iv, %one ]
  %rem1 = phi i64 [ %rq, %along ], [ %rem, %whole ], [ %rem, %one ]
  call void @rg_word_set(i64 %b, i64 %im, i64 %x)
  br label %loop
done:
  ret i64 %o
bad:
  call void @rg_oob()
  unreachable
}

; region read (r, c): the value of region r at place c, with a holder of its own: the element when
; no axis is given whole, else a new tensor of the axes given whole (the rows `region_read_at` and
; `region_part_at`, where the layout does not read the element in place).
define i64 @rg_region_read(i64 %r, i64 %c) {
  %ax = call i64 @rg_region_axes(i64 %r, i64 %c)
  %t = call i64 @rg_part(i64 %r, i64 0)
  %ekv = call i64 @rg_part(i64 %r, i64 4)
  %ek = call i64 @rg_int_of(i64 %ekv)
  %v = call i64 @rg_tensor_read(i64 %ek, i64 %t, i64 %ax)
  %d = call i64 @rg_drop(i64 %ax)
  ret i64 %v
}

; region write (r, c, v): v written at place c of region r, v left as it was: the element, or the
; elements of the axes given whole from those of tensor v (the rows `region_written_at` and
; `region_part_written_at`, where the layout does not store the element in place). Gives unit.
define preserve_mostcc i64 @rg_region_write(i64 %r, i64 %c, i64 %v) {
  %ax = call i64 @rg_region_axes(i64 %r, i64 %c)
  %t = call i64 @rg_part(i64 %r, i64 0)
  %ekv = call i64 @rg_part(i64 %r, i64 4)
  %ek = call i64 @rg_int_of(i64 %ekv)
  %w = call i64 @rg_tensor_write(i64 %ek, i64 %t, i64 %ax, i64 %v)
  %d = call i64 @rg_drop(i64 %ax)
  %u = call i64 @rg_repr_unit()
  ret i64 %u
}

; The sizes of the axes region r goes along, in their order, then `extra` places for the sizes of a
; result, into a new tuple of Ints; the number of those axes into %g.
define internal i64 @rg_region_sizes(i64 %r, i64 %extra, ptr %g) {
entry:
  %nv = call i64 @rg_part(i64 %r, i64 1)
  %n = call i64 @rg_int_of(i64 %nv)
  br label %count
count:
  %i = phi i64 [ 0, %entry ], [ %i1, %counted ]
  %k = phi i64 [ 0, %entry ], [ %k1, %counted ]
  %cmore = icmp ult i64 %i, %n
  br i1 %cmore, label %counted, label %sized
counted:
  %w = call i64 @rg_region_word(i64 %r, i64 %i, i64 0)
  %gone = icmp eq i64 %w, 0
  %one = zext i1 %gone to i64
  %k1 = add i64 %k, %one
  %i1 = add i64 %i, 1
  br label %count
sized:
  store i64 %k, ptr %g, align 8
  %all = add i64 %k, %extra
  %o = call i64 @rg_tuple_new(i64 %all)
  %b = call i64 @rg_parts_at(i64 %o)
  br label %fill
fill:
  %a = phi i64 [ 0, %sized ], [ %a1, %next ]
  %s = phi i64 [ 0, %sized ], [ %s1, %next ]
  %fmore = icmp ult i64 %a, %n
  br i1 %fmore, label %look, label %done
look:
  %wa = call i64 @rg_region_word(i64 %r, i64 %a, i64 0)
  %along = icmp eq i64 %wa, 0
  br i1 %along, label %put, label %next
put:
  %c = call i64 @rg_region_word(i64 %r, i64 %a, i64 2)
  %cv = call i64 @rg_int(i64 %c)
  call void @rg_word_set(i64 %b, i64 %s, i64 %cv)
  %sp = add i64 %s, 1
  br label %next
next:
  %s1 = phi i64 [ %s, %look ], [ %sp, %put ]
  %a1 = add i64 %a, 1
  br label %fill
done:
  ret i64 %o
}

; region like (ek, r, more): a new tensor of element kind ek, its axes the counts of the axes region r goes along, then the sizes
; more, a tuple of Ints (the tensor a map writes its results into, `MadeAlong`). The map writes every element once, so a number is not set before; of a tensor of
; values each place holds 0, a word no holder counts, since a write gives up what its place held.
define i64 @rg_region_like(i64 %ek, i64 %r, i64 %more) {
entry:
  %g = alloca i64, align 8
  %n = call i64 @rg_parts_n(i64 %more)
  %sizes = call i64 @rg_region_sizes(i64 %r, i64 %n, ptr %g)
  %gone = load i64, ptr %g, align 8
  %b = call i64 @rg_parts_at(i64 %sizes)
  br label %after
after:
  %i = phi i64 [ 0, %entry ], [ %i1, %size ]
  %left = icmp ult i64 %i, %n
  br i1 %left, label %size, label %sized
size:
  %z = call i64 @rg_part(i64 %more, i64 %i)
  %at = add i64 %gone, %i
  call void @rg_word_set(i64 %b, i64 %at, i64 %z)
  %i1 = add i64 %i, 1
  br label %after
sized:
  %t = call i64 @rg_tn_unset(i64 %ek, i64 %sizes)
  %d = call i64 @rg_drop(i64 %sizes)
  %values = call i1 @rg_t_counted(i64 %t)
  br i1 %values, label %empty, label %made
empty:
  call void @rg_t_zeroed(i64 %t)
  br label %made
made:
  ret i64 %t
}

; region stacked (ek, r, ys, sizes): a new tensor of element kind ek of the results of a map at the places
; of region r, List ys of one result for each place in order, each a tensor of the sizes of the
; first: its axes those r goes along, then those of a result; its elements the leaves of the results
; in order (`rg_result_put`). Results of other sizes stop the run. With no place there is no result to ask, and the axes of one are
; the List sizes, those its type writes. ys and sizes are left as they were.
define i64 @rg_region_stacked(i64 %ek, i64 %r, i64 %ys, i64 %written) {
entry:
  %g = alloca i64, align 8
  %np = call i64 @rg_llen(i64 %ys)
  %pv = call i64 @rg_part(i64 %r, i64 2)
  %places = call i64 @rg_int_of(i64 %pv)
  %same = icmp eq i64 %np, %places
  br i1 %same, label %some, label %bad
some:
  %fw = call i64 @rg_llen(i64 %written)
  %any = icmp ugt i64 %np, 0
  br i1 %any, label %first, label %ranked
first:
  %fa = call i64 @rg_list_at(i64 %ys, i64 0)
  %yf = call i64 @rg_ld(i64 %fa)
  %fr0 = call i64 @rg_result_rank(i64 %yf)
  br label %ranked
ranked:
  %y0 = phi i64 [ 0, %some ], [ %yf, %first ]
  %fr = phi i64 [ %fw, %some ], [ %fr0, %first ]
  %sizes = call i64 @rg_region_sizes(i64 %r, i64 %fr, ptr %g)
  %gone = load i64, ptr %g, align 8
  %sb = call i64 @rg_parts_at(i64 %sizes)
  br label %floop
floop:
  %e = phi i64 [ 0, %ranked ], [ %e1, %fput ]
  %each = phi i64 [ 1, %ranked ], [ %each1, %fput ]
  %fmore = icmp ult i64 %e, %fr
  br i1 %fmore, label %fbody, label %sized
fbody:
  br i1 %any, label %fgiven, label %fwritten
fgiven:
  %zg = call i64 @rg_tn_dim(i64 %y0, i64 %e)
  br label %fput
fwritten:
  %wa = call i64 @rg_list_at(i64 %written, i64 %e)
  %wv = call i64 @rg_ld(i64 %wa)
  %zw = call i64 @rg_int_of(i64 %wv)
  br label %fput
fput:
  %z = phi i64 [ %zg, %fgiven ], [ %zw, %fwritten ]
  %zv = call i64 @rg_int(i64 %z)
  %zat = add i64 %gone, %e
  call void @rg_word_set(i64 %sb, i64 %zat, i64 %zv)
  %each1 = mul i64 %each, %z
  %e1 = add i64 %e, 1
  br label %floop
sized:
  %t = call i64 @rg_tn_unset(i64 %ek, i64 %sizes)
  %d = call i64 @rg_drop(i64 %sizes)
  br label %iloop
iloop:
  %q = phi i64 [ 0, %sized ], [ %q1, %inext ]
  %at = phi i64 [ 0, %sized ], [ %at1, %inext ]
  %imore = icmp ult i64 %q, %np
  br i1 %imore, label %ibody, label %filled
ibody:
  %qa = call i64 @rg_list_at(i64 %ys, i64 %q)
  %yq = call i64 @rg_ld(i64 %qa)
  %fits = call i1 @rg_result_fits(i64 %yq, i64 %y0, i64 %fr)
  br i1 %fits, label %inext, label %bad
inext:
  call void @rg_result_put(i64 %ek, i64 %t, i64 %at, i64 %yq, i64 %fr)
  %at1 = add i64 %at, %each
  %q1 = add i64 %q, 1
  br label %iloop
filled:
  ret i64 %t
bad:
  call void @rg_oob()
  unreachable
}

; Whether result y of a map has the fr axes of the first one, y0, each of its size.
define internal i1 @rg_result_fits(i64 %y, i64 %y0, i64 %fr) {
entry:
  %r = call i64 @rg_result_rank(i64 %y)
  %same = icmp eq i64 %r, %fr
  br i1 %same, label %loop, label %no
loop:
  %a = phi i64 [ 0, %entry ], [ %a1, %next ]
  %more = icmp ult i64 %a, %fr
  br i1 %more, label %axis, label %yes
axis:
  %z = call i64 @rg_tn_dim(i64 %y, i64 %a)
  %z0 = call i64 @rg_tn_dim(i64 %y0, i64 %a)
  %eq = icmp eq i64 %z, %z0
  br i1 %eq, label %next, label %no
next:
  %a1 = add i64 %a, 1
  br label %loop
yes:
  ret i1 true
no:
  ret i1 false
}

; The axes of result y of a map: those of a tensor, none of any other value.
define internal i64 @rg_result_rank(i64 %y) {
entry:
  %t = call i1 @rg_is_tensor(i64 %y)
  br i1 %t, label %tensor, label %value
tensor:
  %r = call i64 @rg_t_rank(i64 %y)
  ret i64 %r
value:
  ret i64 0
}

; The leaves of result y of a map, of fr axes, set as the elements of tensor t of kind ek from place at on: y itself
; when fr is 0, else each element of tensor y in order. y is left as it was.
define internal void @rg_result_put(i64 %ek, i64 %t, i64 %at, i64 %y, i64 %fr) {
entry:
  %leaf = icmp eq i64 %fr, 0
  br i1 %leaf, label %one, label %many
one:
  call void @rg_leaf_put(i64 %ek, i64 %t, i64 %at, i64 %y)
  ret void
many:
  %lg = call i64 @rg_t_lg(i64 %y)
  %src = call i64 @rg_t_data(i64 %y)
  %n = call i64 @rg_t_len(i64 %y)
  br label %loop
loop:
  %e = phi i64 [ 0, %many ], [ %e1, %body ]
  %more = icmp ult i64 %e, %n
  br i1 %more, label %body, label %done
body:
  %w = call i64 @rg_fuse_get(i64 %src, i64 %e, i64 %lg)
  %v = call i64 @rg_tn_value(i64 %y, i64 %w)
  %o = add i64 %at, %e
  call void @rg_leaf_put(i64 %ek, i64 %t, i64 %o, i64 %v)
  %d = call i64 @rg_drop(i64 %v)
  %e1 = add i64 %e, 1
  br label %loop
done:
  ret void
}

; Value v (borrowed) set as element o of tensor t of kind ek, which none was set at before.
define internal void @rg_leaf_put(i64 %ek, i64 %t, i64 %o, i64 %v) {
  %w = call i64 @rg_ek_put(i64 %ek, i64 %v)
  %h = call i64 @rg_ek_held(i64 %ek, i64 %w)
  %d = call i64 @rg_t_data(i64 %t)
  %lg = call i64 @rg_t_lg(i64 %t)
  call void @rg_fuse_put(i64 %d, i64 %o, i64 %lg, i64 %h)
  ret void
}

; A value at the width of element kind ek, a number of whole kind or a value: an Int cut, any value of
; a tensor of values as it is.
define internal i64 @rg_at_width(i64 %ek, i64 %v) {
entry:
  %isv = icmp eq i64 %ek, 9
  br i1 %isv, label %same, label %num
same:
  %c = call i64 @rg_clone(i64 %v)
  ret i64 %c
num:
  %raw = call i64 @rg_int_of(i64 %v)
  %f = call i64 @rg_ek_fit(i64 %ek, i64 %raw)
  %i = call i64 @rg_box_int(i64 %f)
  ret i64 %i
}

; ── Operators ────────────────────────────────────────────────
; An operation on two Ints is at 64 bits: `/` and `%` by 0 give 0, `%` by -1 gives 0, a shift or a
; rotation counts modulo 64, `shr` is logical. The operation is a number (tensor.ll's `rg_word_op`):
; 0 +, 1 -, 2 *, 3 /, 4 %, 11 and, 12 or, 13 xor, 17 shl, 18 shr, 19 rotr, 20 rotl, 21 mulhi,
; 22 clmul, 23 clmulhi.

; A product of tensors given what is no tensor stops the run.
define internal void @rg_op_wrong() noreturn {
  call void @rg_fatal(ptr @rg_msg_optype, i64 32)
  unreachable
}

; ==
define i64 @rg_x3dx3d(i64 %a, i64 %b) {
  %e = call i1 @rg_equal(i64 %a, i64 %b)
  %r = call i64 @rg_truth(i1 %e)
  ret i64 %r
}

; values same (a, b), values apart (a, b): `==` and `!=` between two values of a type that holds no real, where equal is the
; same: a block both share is not read.
define i64 @rg_values_same(i64 %a, i64 %b) {
  %e = call i1 @rg_same(i64 %a, i64 %b)
  %r = call i64 @rg_truth(i1 %e)
  ret i64 %r
}

define i64 @rg_values_apart(i64 %a, i64 %b) {
  %e = call i1 @rg_same(i64 %a, i64 %b)
  %ne = xor i1 %e, true
  %r = call i64 @rg_truth(i1 %ne)
  ret i64 %r
}

; !=
define i64 @rg_x21x3d(i64 %a, i64 %b) {
  %e = call i1 @rg_equal(i64 %a, i64 %b)
  %ne = xor i1 %e, true
  %r = call i64 @rg_truth(i1 %ne)
  ret i64 %r
}

; ── The operators, one entry for each pair of types (common/builtins, `typed rows`) ──
; The code of a program does the operation on two Ints both in a word where the result is a word; it
; calls these for the rest: an operand or a result outside a word. A row of two truth values, of two
; characters or of two Reals has no entry: its code does all of it.

; The operation op on two Ints (tensor.ll's `rg_word_op` says the numbers): at 64 bits, the result
; in a word when it fits.
define internal i64 @rg_int_op(i64 %op, i64 %a, i64 %b) {
  %x = call i64 @rg_int_of(i64 %a)
  %y = call i64 @rg_int_of(i64 %b)
  %w = call i64 @rg_word_op(i64 %op, i64 %x, i64 %y)
  %r = call i64 @rg_box_int(i64 %w)
  ret i64 %r
}

; + on two Ints (a taken).
define preserve_mostcc i64 @rg_Int_Int_x2b(i64 %a, i64 %b) {
  %r = call i64 @rg_int_op(i64 0, i64 %a, i64 %b)
  %d = call i64 @rg_drop(i64 %a)
  ret i64 %r
}

; - on two Ints.
define preserve_mostcc i64 @rg_Int_Int_x2d(i64 %a, i64 %b) {
  %r = call i64 @rg_int_op(i64 1, i64 %a, i64 %b)
  ret i64 %r
}

; * on two Ints.
define preserve_mostcc i64 @rg_Int_Int_x2a(i64 %a, i64 %b) {
  %r = call i64 @rg_int_op(i64 2, i64 %a, i64 %b)
  ret i64 %r
}

; / on two Ints.
define preserve_mostcc i64 @rg_Int_Int_x2f(i64 %a, i64 %b) {
  %r = call i64 @rg_int_op(i64 3, i64 %a, i64 %b)
  ret i64 %r
}

; % on two Ints.
define preserve_mostcc i64 @rg_Int_Int_x25(i64 %a, i64 %b) {
  %r = call i64 @rg_int_op(i64 4, i64 %a, i64 %b)
  ret i64 %r
}

; and on two Ints.
define preserve_mostcc i64 @rg_Int_Int_and(i64 %a, i64 %b) {
  %r = call i64 @rg_int_op(i64 11, i64 %a, i64 %b)
  ret i64 %r
}

; or on two Ints.
define preserve_mostcc i64 @rg_Int_Int_or(i64 %a, i64 %b) {
  %r = call i64 @rg_int_op(i64 12, i64 %a, i64 %b)
  ret i64 %r
}

; xor on two Ints.
define preserve_mostcc i64 @rg_Int_Int_xor(i64 %a, i64 %b) {
  %r = call i64 @rg_int_op(i64 13, i64 %a, i64 %b)
  ret i64 %r
}

; shl on two Ints.
define preserve_mostcc i64 @rg_Int_Int_shl(i64 %a, i64 %b) {
  %r = call i64 @rg_int_op(i64 17, i64 %a, i64 %b)
  ret i64 %r
}

; shr on two Ints.
define preserve_mostcc i64 @rg_Int_Int_shr(i64 %a, i64 %b) {
  %r = call i64 @rg_int_op(i64 18, i64 %a, i64 %b)
  ret i64 %r
}

; rotr on two Ints.
define preserve_mostcc i64 @rg_Int_Int_rotr(i64 %a, i64 %b) {
  %r = call i64 @rg_int_op(i64 19, i64 %a, i64 %b)
  ret i64 %r
}

; rotl on two Ints.
define preserve_mostcc i64 @rg_Int_Int_rotl(i64 %a, i64 %b) {
  %r = call i64 @rg_int_op(i64 20, i64 %a, i64 %b)
  ret i64 %r
}

; mulhi on two Ints.
define preserve_mostcc i64 @rg_Int_Int_mulhi(i64 %a, i64 %b) {
  %r = call i64 @rg_int_op(i64 21, i64 %a, i64 %b)
  ret i64 %r
}

; clmul on two Ints.
define preserve_mostcc i64 @rg_Int_Int_clmul(i64 %a, i64 %b) {
  %r = call i64 @rg_int_op(i64 22, i64 %a, i64 %b)
  ret i64 %r
}

; clmulhi on two Ints.
define preserve_mostcc i64 @rg_Int_Int_clmulhi(i64 %a, i64 %b) {
  %r = call i64 @rg_int_op(i64 23, i64 %a, i64 %b)
  ret i64 %r
}

; not on an Int: its bits inverted.
define preserve_mostcc i64 @rg_Int_not(i64 %a) {
  %n = call i64 @rg_int_of(i64 %a)
  %m = xor i64 %n, -1
  %r = call i64 @rg_box_int(i64 %m)
  ret i64 %r
}

; == on two Ints.
define preserve_mostcc i64 @rg_Int_Int_x3dx3d(i64 %a, i64 %b) {
  %x = call i64 @rg_int_of(i64 %a)
  %y = call i64 @rg_int_of(i64 %b)
  %c = icmp eq i64 %x, %y
  %r = call i64 @rg_truth(i1 %c)
  ret i64 %r
}

; != on two Ints.
define preserve_mostcc i64 @rg_Int_Int_x21x3d(i64 %a, i64 %b) {
  %x = call i64 @rg_int_of(i64 %a)
  %y = call i64 @rg_int_of(i64 %b)
  %c = icmp ne i64 %x, %y
  %r = call i64 @rg_truth(i1 %c)
  ret i64 %r
}

; > on two Ints.
define preserve_mostcc i64 @rg_Int_Int_x3e(i64 %a, i64 %b) {
  %x = call i64 @rg_int_of(i64 %a)
  %y = call i64 @rg_int_of(i64 %b)
  %c = icmp sgt i64 %x, %y
  %r = call i64 @rg_truth(i1 %c)
  ret i64 %r
}

; < on two Ints.
define preserve_mostcc i64 @rg_Int_Int_x3c(i64 %a, i64 %b) {
  %x = call i64 @rg_int_of(i64 %a)
  %y = call i64 @rg_int_of(i64 %b)
  %c = icmp slt i64 %x, %y
  %r = call i64 @rg_truth(i1 %c)
  ret i64 %r
}

; >= on two Ints.
define preserve_mostcc i64 @rg_Int_Int_x3ex3d(i64 %a, i64 %b) {
  %x = call i64 @rg_int_of(i64 %a)
  %y = call i64 @rg_int_of(i64 %b)
  %c = icmp sge i64 %x, %y
  %r = call i64 @rg_truth(i1 %c)
  ret i64 %r
}

; <= on two Ints.
define preserve_mostcc i64 @rg_Int_Int_x3cx3d(i64 %a, i64 %b) {
  %x = call i64 @rg_int_of(i64 %a)
  %y = call i64 @rg_int_of(i64 %b)
  %c = icmp sle i64 %x, %y
  %r = call i64 @rg_truth(i1 %c)
  ret i64 %r
}

; == on two texts.
define i64 @rg_String_String_x3dx3d(i64 %a, i64 %b) {
  %e = call i1 @rg_text_equal(i64 %a, i64 %b)
  %r = call i64 @rg_truth(i1 %e)
  ret i64 %r
}

; != on two texts.
define i64 @rg_String_String_x21x3d(i64 %a, i64 %b) {
  %e = call i1 @rg_text_equal(i64 %a, i64 %b)
  %ne = xor i1 %e, true
  %r = call i64 @rg_truth(i1 %ne)
  ret i64 %r
}

; > on two texts.
define i64 @rg_String_String_x3e(i64 %a, i64 %b) {
  %c = call i64 @rg_text_compare(i64 %a, i64 %b)
  %h = icmp sgt i64 %c, 0
  %r = call i64 @rg_truth(i1 %h)
  ret i64 %r
}

; < on two texts.
define i64 @rg_String_String_x3c(i64 %a, i64 %b) {
  %c = call i64 @rg_text_compare(i64 %a, i64 %b)
  %h = icmp slt i64 %c, 0
  %r = call i64 @rg_truth(i1 %h)
  ret i64 %r
}

; >= on two texts.
define i64 @rg_String_String_x3ex3d(i64 %a, i64 %b) {
  %c = call i64 @rg_text_compare(i64 %a, i64 %b)
  %h = icmp sge i64 %c, 0
  %r = call i64 @rg_truth(i1 %h)
  ret i64 %r
}

; <= on two texts.
define i64 @rg_String_String_x3cx3d(i64 %a, i64 %b) {
  %c = call i64 @rg_text_compare(i64 %a, i64 %b)
  %h = icmp sle i64 %c, 0
  %r = call i64 @rg_truth(i1 %h)
  ret i64 %r
}

; + on two texts (a taken): joined, in a's block when a is held alone and has room.
define i64 @rg_String_String_x2b(i64 %a, i64 %b) {
  %bt = call i64 @rg_clone(i64 %b)
  %r = call i64 @rg_text_concat(i64 %a, i64 %bt)
  ret i64 %r
}

; :: (a and b taken): list a, then the items of list b; in b's vector, before its start, when b is
; held alone and has room there, so `[x] :: rest` costs the items of its left side only.
define i64 @rg_x3ax3a(i64 %a, i64 %b) {
  %r = call i64 @rg_list_concat(i64 %a, i64 %b)
  ret i64 %r
}

; list item before (xs, x): the list of x, then the items of xs, both given: in the vector of xs,
; before its start, when xs is held alone and has room there, else as the list of x joined to xs.
define i64 @rg_list_item_before(i64 %xs, i64 %x) {
entry:
  %room = call i1 @rg_can_prepend(i64 %xs, i64 1)
  br i1 %room, label %put, label %join
put:
  %h = call i64 @rg_w1(i64 %xs)
  %d = call i64 @rg_vdata(i64 %h)
  %s = call i64 @rg_w2(i64 %xs)
  %s1 = sub i64 %s, 1
  %off = shl i64 %s1, 3
  %at = add i64 %d, %off
  %old = call i64 @rg_ld(i64 %at)
  %do = call i64 @rg_drop(i64 %old)
  call void @rg_st(i64 %at, i64 %x)
  %w2 = add i64 %xs, 16
  call void @rg_st(i64 %w2, i64 %s1)
  ret i64 %xs
join:
  %one = call i64 @rg_list_of_item(i64 %x)
  %r = call i64 @rg_list_concat(i64 %one, i64 %xs)
  ret i64 %r
}

; list item after (xs, x): the items of xs, then x, both given: in the vector of xs, after its end,
; when xs is held alone and has room there, else as xs joined to the list of x.
define i64 @rg_list_item_after(i64 %xs, i64 %x) {
entry:
  %room = call i1 @rg_can_grow(i64 %xs, i64 1)
  br i1 %room, label %put, label %join
put:
  %h = call i64 @rg_w1(i64 %xs)
  %d = call i64 @rg_vdata(i64 %h)
  %n = call i64 @rg_vlen(i64 %h)
  %off = shl i64 %n, 3
  %at = add i64 %d, %off
  call void @rg_st(i64 %at, i64 %x)
  %n1 = add i64 %n, 1
  call void @rg_vset_len(i64 %h, i64 %n1)
  ret i64 %xs
join:
  %one = call i64 @rg_list_of_item(i64 %x)
  %r = call i64 @rg_list_concat(i64 %xs, i64 %one)
  ret i64 %r
}

; The list of one item, which is given.
define internal i64 @rg_list_of_item(i64 %x) {
  %one = call i64 @rg_list_alloc(i64 1, i64 1)
  %a = call i64 @rg_list_at(i64 %one, i64 0)
  call void @rg_st(i64 %a, i64 %x)
  ret i64 %one
}

; : (xs taken): x, then the items of list xs.
define i64 @rg_x3a(i64 %x, i64 %xs) {
  %xc = call i64 @rg_clone(i64 %x)
  %r = call i64 @rg_list_item_before(i64 %xs, i64 %xc)
  ret i64 %r
}

; @: the contraction of two tensors on their shared axis (a matrix by a matrix, a matrix by a
; vector, a vector by a matrix, or two vectors), the letters of each as `rg_contract` reads them.
@rg_es_mm = private constant [11 x i64] [i64 3, i64 2, i64 2, i64 0, i64 1, i64 2, i64 1, i64 2, i64 2, i64 0, i64 2]
@rg_es_mv = private constant [9 x i64] [i64 2, i64 2, i64 2, i64 0, i64 1, i64 1, i64 1, i64 1, i64 0]
@rg_es_vm = private constant [9 x i64] [i64 2, i64 2, i64 1, i64 0, i64 2, i64 0, i64 1, i64 1, i64 1]
@rg_es_vv = private constant [7 x i64] [i64 1, i64 2, i64 1, i64 0, i64 1, i64 0, i64 0]

define i64 @rg_x40(i64 %a, i64 %b) {
entry:
  %ta = call i1 @rg_is_tensor(i64 %a)
  %tb = call i1 @rg_is_tensor(i64 %b)
  %both = and i1 %ta, %tb
  br i1 %both, label %ranks, label %wrong
ranks:
  %ra = call i64 @rg_t_rank(i64 %a)
  %rb = call i64 @rg_t_rank(i64 %b)
  %a2 = icmp eq i64 %ra, 2
  %b2 = icmp eq i64 %rb, 2
  %mm0 = ptrtoint ptr @rg_es_mm to i64
  %mv0 = ptrtoint ptr @rg_es_mv to i64
  %vm0 = ptrtoint ptr @rg_es_vm to i64
  %vv0 = ptrtoint ptr @rg_es_vv to i64
  %sa = select i1 %b2, i64 %mm0, i64 %mv0
  %sv = select i1 %b2, i64 %vm0, i64 %vv0
  %code = select i1 %a2, i64 %sa, i64 %sv
  %slots = alloca [2 x i64], align 8
  %s0 = getelementptr inbounds [2 x i64], ptr %slots, i64 0, i64 0
  store i64 %a, ptr %s0, align 8
  %s1 = getelementptr inbounds [2 x i64], ptr %slots, i64 0, i64 1
  store i64 %b, ptr %s1, align 8
  %sp = ptrtoint ptr %slots to i64
  %r = call i64 @rg_contract(i64 %sp, i64 %code)
  ret i64 %r
wrong:
  call void @rg_op_wrong()
  unreachable
}

; ── Copies in the mutable parts (ADR-0041, FR-COMP-037) ─────
; value copied (v, way): v (borrowed) with the parts way names copied, at any depth, each with one
; holder: a tensor (way bit 1), a value of a constructor of a mutable type (bit 2). A list, a tuple, a
; value of a constructor or a function value that holds a part copied is made again; every other part is shared, and v itself
; when nothing in it is copied.
;
; One walk, part by part. The block being gone over is eight values: the block; how far into it its values start (below 0: a list); the address of the
; first; how many they are; the marks of the reals among them (0: none); its copy (0: none is made yet, all before this value being shared); where the
; values of the copy start; the number of the value the walk is at. They are kept in memory of the walk (walks.ll) only while a part of it is gone over, so
; a block whose parts are all shared is read once and written once.
define i64 @rg_value_copied(i64 %v, i64 %way) noinline {
entry:
  %own = alloca [131 x i64], align 8
  %ps = ptrtoint ptr %own to i64
  %k0 = call i64 @rg_copy_kind(i64 %v, i64 %way)
  %alone = icmp eq i64 %k0, 0
  br i1 %alone, label %share, label %begin
begin:
  call void @rg_places_begun(i64 %ps, i64 8)
  br label %open
open:
  ; the value x is gone over, as its kind says
  %x = phi i64 [ %v, %begin ], [ %e, %inner ]
  %kind = phi i64 [ %k0, %begin ], [ %ke, %inner ]
  switch i64 %kind, label %parts [ i64 1, label %list
                                   i64 2, label %tensor ]
list:
  %ln = call i64 @rg_llen(i64 %x)
  %la = call i64 @rg_list_at(i64 %x, i64 0)
  br label %over
tensor:
  %rank = call i64 @rg_t_rank(i64 %x)
  %dims = call i64 @rg_t_dims(i64 %x)
  %tc = call i64 @rg_tn_like(i64 %x, i64 %rank, i64 %dims)
  %src = call i64 @rg_t_data(i64 %x)
  %dst = call i64 @rg_t_data(i64 %tc)
  %len = call i64 @rg_t_len(i64 %x)
  %held = call i1 @rg_t_counted(i64 %x)
  br i1 %held, label %over, label %words
words:
  ; a tensor of numbers has no value left to go over
  %lg = call i64 @rg_t_lg(i64 %x)
  %nb = shl i64 %len, %lg
  call void @rg_copy(i64 %dst, i64 %src, i64 %nb)
  br label %over
parts:
  %pn = call i64 @rg_parts_n(i64 %x)
  %pa = call i64 @rg_parts_at(i64 %x)
  %ph = sub i64 %pa, %x
  %pm = call i64 @rg_marks(i64 %x)
  %changes = icmp eq i64 %kind, 4
  br i1 %changes, label %apart, label %over
apart:
  ; a value of a mutable constructor is copied whatever its parts are
  %ao = call i64 @rg_copy_form(i64 %x, i64 %ph, i64 %pn)
  %aa = add i64 %ao, %ph
  br label %over
over:
  %b = phi i64 [ %x, %list ], [ %x, %tensor ], [ %x, %words ], [ %x, %parts ], [ %x, %apart ], [ %tb, %next ]
  %head = phi i64 [ -1, %list ], [ 0, %tensor ], [ 0, %words ], [ %ph, %parts ], [ %ph, %apart ], [ %thead, %next ]
  %d = phi i64 [ %la, %list ], [ %src, %tensor ], [ %src, %words ], [ %pa, %parts ], [ %pa, %apart ], [ %td, %next ]
  %n = phi i64 [ %ln, %list ], [ %len, %tensor ], [ 0, %words ], [ %pn, %parts ], [ %pn, %apart ], [ %tn, %next ]
  %marks = phi i64 [ 0, %list ], [ 0, %tensor ], [ 0, %words ], [ %pm, %parts ], [ %pm, %apart ], [ %tmarks, %next ]
  %o = phi i64 [ 0, %list ], [ %tc, %tensor ], [ %tc, %words ], [ 0, %parts ], [ %ao, %apart ], [ %o2, %next ]
  %to = phi i64 [ 0, %list ], [ %dst, %tensor ], [ %dst, %words ], [ 0, %parts ], [ %aa, %apart ], [ %to2, %next ]
  %i = phi i64 [ 0, %list ], [ 0, %tensor ], [ 0, %words ], [ 0, %parts ], [ 0, %apart ], [ %i1, %next ]
  %more = icmp slt i64 %i, %n
  br i1 %more, label %part, label %whole
part:
  %e = call i64 @rg_word_at(i64 %d, i64 %i)
  %bits = call i1 @rg_marked(i64 %marks, i64 %i)
  br i1 %bits, label %told, label %value
value:
  %ke = call i64 @rg_copy_kind(i64 %e, i64 %way)
  %leaf = icmp eq i64 %ke, 0
  br i1 %leaf, label %told, label %inner
inner:
  %k = call i64 @rg_place_put(i64 %ps, i64 8)
  call void @rg_word_set(i64 %k, i64 0, i64 %b)
  call void @rg_word_set(i64 %k, i64 1, i64 %head)
  call void @rg_word_set(i64 %k, i64 2, i64 %d)
  call void @rg_word_set(i64 %k, i64 3, i64 %n)
  call void @rg_word_set(i64 %k, i64 4, i64 %marks)
  call void @rg_word_set(i64 %k, i64 5, i64 %o)
  call void @rg_word_set(i64 %k, i64 6, i64 %to)
  call void @rg_word_set(i64 %k, i64 7, i64 %i)
  br label %open
whole:
  ; past the last value: the copy is for the block this one is a part of, or it is the answer
  %f = call i64 @rg_place_back(i64 %ps, i64 8)
  %top = icmp eq i64 %f, 0
  br i1 %top, label %answer, label %back
back:
  %fb = call i64 @rg_word_at(i64 %f, i64 0)
  %fhead = call i64 @rg_word_at(i64 %f, i64 1)
  %fd = call i64 @rg_word_at(i64 %f, i64 2)
  %fn = call i64 @rg_word_at(i64 %f, i64 3)
  %fmarks = call i64 @rg_word_at(i64 %f, i64 4)
  %fo = call i64 @rg_word_at(i64 %f, i64 5)
  %fto = call i64 @rg_word_at(i64 %f, i64 6)
  %fi = call i64 @rg_word_at(i64 %f, i64 7)
  br label %told
told:
  ; the copy c of value ti of the block, 0 when it is shared. The first value copied makes the copy of the block, with one more holder of each value before it
  %tb = phi i64 [ %b, %part ], [ %b, %value ], [ %fb, %back ]
  %thead = phi i64 [ %head, %part ], [ %head, %value ], [ %fhead, %back ]
  %td = phi i64 [ %d, %part ], [ %d, %value ], [ %fd, %back ]
  %tn = phi i64 [ %n, %part ], [ %n, %value ], [ %fn, %back ]
  %tmarks = phi i64 [ %marks, %part ], [ %marks, %value ], [ %fmarks, %back ]
  %oa = phi i64 [ %o, %part ], [ %o, %value ], [ %fo, %back ]
  %toa = phi i64 [ %to, %part ], [ %to, %value ], [ %fto, %back ]
  %ti = phi i64 [ %i, %part ], [ %i, %value ], [ %fi, %back ]
  %c = phi i64 [ 0, %part ], [ 0, %value ], [ %o, %back ]
  %cz = icmp eq i64 %c, 0
  %oz = icmp eq i64 %oa, 0
  %skip = and i1 %oz, %cz
  br i1 %skip, label %next, label %put
put:
  br i1 %oz, label %start, label %store
start:
  %os = call i64 @rg_copy_form(i64 %tb, i64 %thead, i64 %tn)
  %tos = call i64 @rg_copy_values(i64 %os, i64 %thead)
  call void @rg_held_again(i64 %tos, i64 %td, i64 %ti, i64 %tmarks)
  br label %store
store:
  %o1 = phi i64 [ %oa, %put ], [ %os, %start ]
  %to1 = phi i64 [ %toa, %put ], [ %tos, %start ]
  br i1 %cz, label %again, label %write
again:
  %ea = call i64 @rg_word_at(i64 %td, i64 %ti)
  %real = call i1 @rg_marked(i64 %tmarks, i64 %ti)
  %ce = call i64 @rg_part_shared(i64 %ea, i1 %real)
  br label %write
write:
  %val = phi i64 [ %c, %store ], [ %ce, %again ]
  call void @rg_word_set(i64 %to1, i64 %ti, i64 %val)
  br label %next
next:
  %o2 = phi i64 [ 0, %told ], [ %o1, %write ]
  %to2 = phi i64 [ 0, %told ], [ %to1, %write ]
  %i1 = add i64 %ti, 1
  br label %over
answer:
  call void @rg_places_ended(i64 %ps)
  %same = icmp eq i64 %o, 0
  br i1 %same, label %share, label %new
share:
  %s = call i64 @rg_clone(i64 %v)
  ret i64 %s
new:
  ret i64 %o
}

; How v (borrowed) is gone over for its copy: 0, not at all, it is shared; 1, a list; 2, a tensor that way copies; 3, a block with parts; 4, one of a
; mutable constructor that way copies.
define internal i64 @rg_copy_kind(i64 %v, i64 %way) {
entry:
  %none = icmp eq i64 %way, 0
  br i1 %none, label %share, label %look
look:
  %h = call i1 @rg_is_heap(i64 %v)
  %nz = icmp ne i64 %v, 0
  %blk = and i1 %h, %nz
  br i1 %blk, label %obj, label %share
obj:
  %t = call i64 @rg_tag(i64 %v)
  %lt = call i64 @rg_repr_list_tag()
  %nt = call i64 @rg_repr_tensor_tag()
  %tt = call i64 @rg_repr_tuple_tag()
  %ct = call i64 @rg_repr_ctor_tag()
  %ft = call i64 @rg_repr_closure_tag()
  %isl = icmp eq i64 %t, %lt
  br i1 %isl, label %list, label %n1
n1:
  %isn = icmp eq i64 %t, %nt
  br i1 %isn, label %tensor, label %n2
n2:
  %ist = icmp eq i64 %t, %tt
  %isf = icmp eq i64 %t, %ft
  %tf = or i1 %ist, %isf
  br i1 %tf, label %parts, label %n3
n3:
  %isc = icmp eq i64 %t, %ct
  br i1 %isc, label %ctor, label %share
share:
  ret i64 0
list:
  ret i64 1
tensor:
  %tb = and i64 %way, 1
  %tk = shl i64 %tb, 1
  ret i64 %tk
parts:
  ret i64 3
ctor:
  %mb = and i64 %way, 2
  %mut = icmp ne i64 %mb, 0
  %mc = call i1 @rg_ctor_mutable(i64 %v)
  %own = and i1 %mut, %mc
  %ck = select i1 %own, i64 4, i64 3
  ret i64 %ck
}

; A new block of the form of v for its n values, with the head of v and the values not written: a
; list when `head` is below 0, else a block whose values start `head` bytes from its address.
define internal i64 @rg_copy_form(i64 %v, i64 %head, i64 %n) {
entry:
  %isl = icmp slt i64 %head, 0
  br i1 %isl, label %list, label %parts
list:
  %lo = call i64 @rg_list_alloc(i64 %n, i64 %n)
  ret i64 %lo
parts:
  %hw = lshr i64 %head, 3
  %words = add i64 %hw, %n
  %o = call i64 @rg_block(i64 %words)
  call void @rg_copy(i64 %o, i64 %v, i64 %head)
  ret i64 %o
}

; Where the values of a block made by `rg_copy_form` start.
define internal i64 @rg_copy_values(i64 %o, i64 %head) alwaysinline {
entry:
  %isl = icmp slt i64 %head, 0
  br i1 %isl, label %list, label %parts
list:
  %la = call i64 @rg_list_at(i64 %o, i64 0)
  ret i64 %la
parts:
  %a = add i64 %o, %head
  ret i64 %a
}

; A part held once more: a value with one more holder, a real as it is.
define internal i64 @rg_part_shared(i64 %e, i1 %real) {
entry:
  br i1 %real, label %bits, label %value
bits:
  ret i64 %e
value:
  %c = call i64 @rg_clone(i64 %e)
  ret i64 %c
}

; One more holder of each of the k values from address d, stored from address h; `marks` says which
; of them are reals.
define internal void @rg_held_again(i64 %h, i64 %d, i64 %k, i64 %marks) {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %body ]
  %more = icmp slt i64 %i, %k
  br i1 %more, label %body, label %done
body:
  %off = shl i64 %i, 3
  %ea = add i64 %d, %off
  %e = call i64 @rg_ld(i64 %ea)
  %real = call i1 @rg_marked(i64 %marks, i64 %i)
  %ce = call i64 @rg_part_shared(i64 %e, i1 %real)
  %oa = add i64 %h, %off
  call void @rg_st(i64 %oa, i64 %ce)
  %i1 = add i64 %i, 1
  br label %loop
done:
  ret void
}

; tensor filled copies (v, sizes...), given as one tuple: a tensor of values of those sizes, each
; element its own copy of v in its mutable parts (FR-COMP-037, "A tensor filled from a mutable value").
define i64 @rg_tensor_filled_copies(i64 %args) {
entry:
  %all = call i64 @rg_parts_n(i64 %args)
  %n = sub i64 %all, 1
  %sizes = call i64 @rg_tuple_new(i64 %n)
  %sa = call i64 @rg_parts_at(i64 %sizes)
  br label %take
take:
  %i = phi i64 [ 0, %entry ], [ %i1, %one ]
  %more = icmp slt i64 %i, %n
  br i1 %more, label %one, label %made
one:
  %i1 = add i64 %i, 1
  %z = call i64 @rg_part(i64 %args, i64 %i1)
  %zc = call i64 @rg_clone(i64 %z)
  %off = shl i64 %i, 3
  %slot = add i64 %sa, %off
  call void @rg_st(i64 %slot, i64 %zc)
  br label %take
made:
  %v = call i64 @rg_part(i64 %args, i64 0)
  %r = call i64 @rg_tn_built(i64 9, i64 %sizes, i64 0, i64 %v, i64 3)
  %d = call i64 @rg_drop(i64 %sizes)
  ret i64 %r
}

; ── Texts and numbers ────────────────────────────────────────

define i64 @rg_str_len(i64 %s) {
  %n = call i64 @rg_slen(i64 %s)
  %r = call i64 @rg_int(i64 %n)
  ret i64 %r
}

; str char at (s, i): the byte at i as an Int, or -1 outside the text.
define i64 @rg_str_char_at(i64 %s, i64 %iv) {
entry:
  %i = call i64 @rg_int_of(i64 %iv)
  %n = call i64 @rg_slen(i64 %s)
  %ok = icmp ult i64 %i, %n
  br i1 %ok, label %in, label %out
in:
  %d = call i64 @rg_str_data(i64 %s)
  %a = add i64 %d, %i
  %b = call i64 @rg_ldb(i64 %a)
  %r = call i64 @rg_int(i64 %b)
  ret i64 %r
out:
  %m = call i64 @rg_int(i64 -1)
  ret i64 %m
}

; str slice (s, a, b): the bytes [a, b), both clamped to the text.
define i64 @rg_str_slice(i64 %s, i64 %av, i64 %bv) {
  %a = call i64 @rg_int_of(i64 %av)
  %b = call i64 @rg_int_of(i64 %bv)
  %r = call i64 @rg_slice(i64 %s, i64 %a, i64 %b)
  ret i64 %r
}

define i64 @rg_str_contains(i64 %s, i64 %p) {
  %h = call i1 @rg_contains(i64 %s, i64 %p)
  %r = call i64 @rg_truth(i1 %h)
  ret i64 %r
}

define i64 @rg_str_starts_with(i64 %s, i64 %p) {
  %sd = call i64 @rg_str_data(i64 %s)
  %sn = call i64 @rg_slen(i64 %s)
  %pd = call i64 @rg_str_data(i64 %p)
  %pn = call i64 @rg_slen(i64 %p)
  %h = call i1 @rg_at(i64 %sd, i64 %sn, i64 0, i64 %pd, i64 %pn)
  %r = call i64 @rg_truth(i1 %h)
  ret i64 %r
}

; str concat (a taken, b): a then b, in a's block when a is held alone and has room.
define i64 @rg_str_concat(i64 %a, i64 %b) {
  %bc = call i64 @rg_clone(i64 %b)
  %r = call i64 @rg_text_concat(i64 %a, i64 %bc)
  ret i64 %r
}

define i64 @rg_int_to_str(i64 %v) {
  %r = call i64 @rg_value_str(i64 %v)
  ret i64 %r
}

; str to int (s): the Int written in s, 0 when it is none.
; @implements FR-COMP-016
define i64 @rg_str_to_int(i64 %s) {
  %n = call i64 @rg_parse_int(i64 %s)
  %r = call i64 @rg_box_int(i64 %n)
  ret i64 %r
}

; An entry whose types say Real takes and gives it in its 64 bits (03 §7).

; int to real (n): the Real nearest to the Int.
define i64 @rg_int_to_real(i64 %v) {
  %n = call i64 @rg_int_of(i64 %v)
  %f = sitofp i64 %n to double
  %r = bitcast double %f to i64
  ret i64 %r
}

; real to bits (x), real from bits (n): the Int of the 64 bits of a Real, and back.
define i64 @rg_real_to_bits(i64 %x) {
  %r = call i64 @rg_box_int(i64 %x)
  ret i64 %r
}

define i64 @rg_real_from_bits(i64 %v) {
  %r = call i64 @rg_int_of(i64 %v)
  ret i64 %r
}

; The Real as an Int: cut, rounded, floor, ceiling (system.ll's rg_real_int).
define i64 @rg_real_to_int(i64 %v) {
  %r = call i64 @rg_real_int(i64 %v, i64 0)
  ret i64 %r
}

define i64 @rg_real_round(i64 %v) {
  %r = call i64 @rg_real_int(i64 %v, i64 1)
  ret i64 %r
}

define i64 @rg_real_floor(i64 %v) {
  %r = call i64 @rg_real_int(i64 %v, i64 2)
  ret i64 %r
}

define i64 @rg_real_ceil(i64 %v) {
  %r = call i64 @rg_real_int(i64 %v, i64 3)
  ret i64 %r
}

; char from code (c): the text of one Unicode code point, in UTF-8. A number that is of no character (below 0, above 10FFFF, or one of
; the halves of a pair of UTF-16, D800 to DFFF) has no bytes in UTF-8 and stops the run.
@rg_msg_code = private constant [16 x i8] c"char from code: "
@rg_msg_code_end = private constant [30 x i8] c" is the number of no character"
define i64 @rg_char_from_code(i64 %cv) {
entry:
  %c = call i64 @rg_int_of(i64 %cv)
  %out = icmp ugt i64 %c, 1114111
  %top = lshr i64 %c, 11
  %half = icmp eq i64 %top, 27
  %bad = or i1 %out, %half
  br i1 %bad, label %none, label %char
none:
  call void @rg_fatal_count(ptr @rg_msg_code, i64 16, i64 %c, ptr @rg_msg_code_end, i64 30)
  unreachable
char:
  %r = call i64 @rg_char(i64 %c)
  ret i64 %r
}

; text of value (v): the text of any value.
define i64 @rg_text_of_value(i64 %v) {
  %r = call i64 @rg_value_str(i64 %v)
  ret i64 %r
}

; text join (parts...): the texts of the parts one after another.
define i64 @rg_text_join(i64 %t) {
  %buf = alloca [3 x i64], align 8
  %b = ptrtoint ptr %buf to i64
  call void @rg_buf_init(i64 %b, i64 32)
  call void @rg_buf_parts(i64 %b, i64 %t, i64 -1, i64 -1)
  %s = call i64 @rg_buf_str(i64 %b)
  ret i64 %s
}

; echo (values...): their texts on the output, a space between two, then a new line; gives ().
define i64 @rg_echo(i64 %t) {
  %buf = alloca [3 x i64], align 8
  %b = ptrtoint ptr %buf to i64
  call void @rg_buf_init(i64 %b, i64 64)
  call void @rg_buf_parts(i64 %b, i64 %t, i64 32, i64 10)
  call void @rg_buf_write(i64 %b, i64 1)
  ret i64 0
}

; out (s): the text on the output, then a new line; gives the text.
define i64 @rg_out(i64 %s) {
  %d = call i64 @rg_str_data(i64 %s)
  %n = call i64 @rg_slen(i64 %s)
  %w = call i64 @rg_write_fd_all(i64 1, i64 %d, i64 %n)
  %nl = ptrtoint ptr @rg_msg_nl1 to i64
  %w1 = call i64 @rg_write_fd_all(i64 1, i64 %nl, i64 1)
  %c = call i64 @rg_clone(i64 %s)
  ret i64 %c
}

; ── Lists ────────────────────────────────────────────────────

define i64 @rg_list_len(i64 %xs) {
  %n = call i64 @rg_llen(i64 %xs)
  %r = call i64 @rg_int(i64 %n)
  ret i64 %r
}

; list nth or (xs, i, d): item i, or d when there is none.
define i64 @rg_list_nth_or(i64 %xs, i64 %iv, i64 %d) {
entry:
  %i = call i64 @rg_int_of(i64 %iv)
  %n = call i64 @rg_llen(i64 %xs)
  %ok = icmp ult i64 %i, %n
  br i1 %ok, label %item, label %none
item:
  %v = call i64 @rg_item(i64 %xs, i64 %i)
  ret i64 %v
none:
  %c = call i64 @rg_clone(i64 %d)
  ret i64 %c
}

; list last or (xs, d): the last item, or d of an empty list.
define i64 @rg_list_last_or(i64 %xs, i64 %d) {
entry:
  %n = call i64 @rg_llen(i64 %xs)
  %has = icmp sgt i64 %n, 0
  br i1 %has, label %item, label %none
item:
  %k = sub i64 %n, 1
  %v = call i64 @rg_item(i64 %xs, i64 %k)
  ret i64 %v
none:
  %c = call i64 @rg_clone(i64 %d)
  ret i64 %c
}

; list drop (xs, k): the list without its first k items (k clamped to 0 .. length), sharing the
; vector of xs.
define i64 @rg_list_drop(i64 %xs, i64 %kv) {
  %k0 = call i64 @rg_int_of(i64 %kv)
  %n = call i64 @rg_llen(i64 %xs)
  %neg = icmp slt i64 %k0, 0
  %k1 = select i1 %neg, i64 0, i64 %k0
  %big = icmp sgt i64 %k1, %n
  %k = select i1 %big, i64 %n, i64 %k1
  %r = call i64 @rg_list_from_item(i64 %xs, i64 %k)
  ret i64 %r
}

define i64 @rg_sort_by_ints(i64 %xs, i64 %keys) {
  %r = call i64 @rg_sort_by(i64 %xs, i64 %keys, i64 0)
  ret i64 %r
}

define i64 @rg_sort_by_texts(i64 %xs, i64 %keys) {
  %r = call i64 @rg_sort_by(i64 %xs, i64 %keys, i64 1)
  ret i64 %r
}

; ── Tensors as a whole ───────────────────────────────────────

; tensor of list (xs, kind): the tensor of one axis of the numbers of list xs (borrowed), of element
; kind k (an Int, numbered as `rg_tn_made` numbers the kinds), which the build knows from the type the
; tensor has: no item is read to choose it.
define i64 @rg_tensor_of_list(i64 %xs, i64 %kw) {
entry:
  %ek = ashr i64 %kw, 1
  %n = call i64 @rg_llen(i64 %xs)
  %dims = call i64 @rg_alloc(i64 8)
  call void @rg_word_set(i64 %dims, i64 0, i64 %n)
  %t = call i64 @rg_ek_unset(i64 %ek, i64 1, i64 %dims)
  call void @rg_free(i64 %dims)
  %lg = call i64 @rg_t_lg(i64 %t)
  %d = call i64 @rg_t_data(i64 %t)
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %body ]
  %more = icmp slt i64 %i, %n
  br i1 %more, label %body, label %done
body:
  %ea = call i64 @rg_list_at(i64 %xs, i64 %i)
  %e = call i64 @rg_ld(i64 %ea)
  %w = call i64 @rg_ek_put(i64 %ek, i64 %e)
  call void @rg_fuse_put(i64 %d, i64 %i, i64 %lg, i64 %w)
  %i1 = add i64 %i, 1
  br label %loop
done:
  ret i64 %t
}

; tensor of values (xs): the tensor of one axis of the values of list xs, which it takes, and its items
; with it when it held them alone.
define i64 @rg_tensor_of_values(i64 %xs) {
  %n = call i64 @rg_llen(i64 %xs)
  %dims = call i64 @rg_alloc(i64 8)
  call void @rg_word_set(i64 %dims, i64 0, i64 %n)
  %t = call i64 @rg_ek_unset(i64 9, i64 1, i64 %dims)
  call void @rg_free(i64 %dims)
  %d = call i64 @rg_t_data(i64 %t)
  call void @rg_list_give(i64 %xs, i64 %d)
  ret i64 %t
}

; tensor to list (t): a new list of the elements in their order, each a value with a holder of its own.
define i64 @rg_tensor_to_list(i64 %t) {
entry:
  %lg = call i64 @rg_t_lg(i64 %t)
  %d = call i64 @rg_t_data(i64 %t)
  %n = call i64 @rg_t_len(i64 %t)
  %out = call i64 @rg_list_alloc(i64 %n, i64 %n)
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %body ]
  %more = icmp ult i64 %i, %n
  br i1 %more, label %body, label %done
body:
  %w = call i64 @rg_fuse_get(i64 %d, i64 %i, i64 %lg)
  %v = call i64 @rg_tn_value(i64 %t, i64 %w)
  %a = call i64 @rg_list_at(i64 %out, i64 %i)
  call void @rg_st(i64 %a, i64 %v)
  %i1 = add i64 %i, 1
  br label %loop
done:
  ret i64 %out
}

; The sum (how 0), the least (1) or the greatest (2) element of a numeric tensor: an Int, or a Real for a tensor of Reals; 0 when it has
; no element. Ints wrap at 64 bits.
define internal i64 @rg_tn_reduce(i64 %t, i64 %how) {
entry:
  %lg = call i64 @rg_t_lg(i64 %t)
  %d = call i64 @rg_t_data(i64 %t)
  %n = call i64 @rg_t_len(i64 %t)
  %k = call i64 @rg_t_kind(i64 %t)
  %isr = icmp eq i64 %k, 2
  %issum = icmp eq i64 %how, 0
  %ismin = icmp eq i64 %how, 1
  %empty = icmp eq i64 %n, 0
  br i1 %empty, label %finish, label %first
first:
  %w0 = call i64 @rg_fuse_get(i64 %d, i64 0, i64 %lg)
  br label %loop
loop:
  %i = phi i64 [ 1, %first ], [ %i1, %body ]
  %acc = phi i64 [ %w0, %first ], [ %acc1, %body ]
  %more = icmp ult i64 %i, %n
  br i1 %more, label %body, label %finish
body:
  %w = call i64 @rg_fuse_get(i64 %d, i64 %i, i64 %lg)
  %isum = add i64 %acc, %w
  %ilt = icmp slt i64 %w, %acc
  %imin = select i1 %ilt, i64 %w, i64 %acc
  %igt = icmp sgt i64 %w, %acc
  %imax = select i1 %igt, i64 %w, i64 %acc
  %fa = bitcast i64 %acc to double
  %fw = bitcast i64 %w to double
  %fsum = fadd double %fa, %fw
  %fsumw = bitcast double %fsum to i64
  %flt = fcmp olt double %fw, %fa
  %fmin = select i1 %flt, i64 %w, i64 %acc
  %fgt = fcmp ogt double %fw, %fa
  %fmax = select i1 %fgt, i64 %w, i64 %acc
  %isel0 = select i1 %ismin, i64 %imin, i64 %imax
  %isel = select i1 %issum, i64 %isum, i64 %isel0
  %fsel0 = select i1 %ismin, i64 %fmin, i64 %fmax
  %fsel = select i1 %issum, i64 %fsumw, i64 %fsel0
  %acc1 = select i1 %isr, i64 %fsel, i64 %isel
  %i1 = add i64 %i, 1
  br label %loop
finish:
  %res = phi i64 [ 0, %entry ], [ %acc, %loop ]
  %v = call i64 @rg_tn_value(i64 %t, i64 %res)
  ret i64 %v
}

define i64 @rg_tensor_sum(i64 %t) {
  %r = call i64 @rg_tn_reduce(i64 %t, i64 0)
  ret i64 %r
}

define i64 @rg_tensor_min(i64 %t) {
  %r = call i64 @rg_tn_reduce(i64 %t, i64 1)
  ret i64 %r
}

define i64 @rg_tensor_max(i64 %t) {
  %r = call i64 @rg_tn_reduce(i64 %t, i64 2)
  ret i64 %r
}

; tensor bytes (t): a Tensor[U8] of one dimension with the bytes of a packed tensor.
define i64 @rg_tensor_bytes(i64 %t) {
  %r = call i64 @rg_pk_bytes(i64 %t)
  ret i64 %r
}

; ── Bytes and groups (bytes.ll) ──────────────────────────────
; The helpers of bytes.ll read their operands from consecutive words (slots); the entries write
; their operands there. Numbers in the slots are Ints.

; words put (dst, off, stride, src) with mode: the size of a word (lg 1, 2 or 3) + 16 for the high
; byte first.
define internal i64 @rg_words_put(i64 %dst, i64 %off, i64 %stride, i64 %src, i64 %mode) {
  %s = alloca [5 x i64], align 8
  %p0 = getelementptr inbounds [5 x i64], ptr %s, i64 0, i64 0
  store i64 %dst, ptr %p0, align 8
  %p1 = getelementptr inbounds [5 x i64], ptr %s, i64 0, i64 1
  store i64 %off, ptr %p1, align 8
  %p2 = getelementptr inbounds [5 x i64], ptr %s, i64 0, i64 2
  store i64 %stride, ptr %p2, align 8
  %p3 = getelementptr inbounds [5 x i64], ptr %s, i64 0, i64 3
  store i64 %src, ptr %p3, align 8
  %m = call i64 @rg_int(i64 %mode)
  %p4 = getelementptr inbounds [5 x i64], ptr %s, i64 0, i64 4
  store i64 %m, ptr %p4, align 8
  %a = ptrtoint ptr %s to i64
  %r = call i64 @rg_put_words_b(i64 %a)
  ret i64 0
}

define internal i64 @rg_words_get(i64 %src, i64 %off, i64 %stride, i64 %n, i64 %mode) {
  %s = alloca [5 x i64], align 8
  %p0 = getelementptr inbounds [5 x i64], ptr %s, i64 0, i64 0
  store i64 %src, ptr %p0, align 8
  %p1 = getelementptr inbounds [5 x i64], ptr %s, i64 0, i64 1
  store i64 %off, ptr %p1, align 8
  %p2 = getelementptr inbounds [5 x i64], ptr %s, i64 0, i64 2
  store i64 %stride, ptr %p2, align 8
  %p3 = getelementptr inbounds [5 x i64], ptr %s, i64 0, i64 3
  store i64 %n, ptr %p3, align 8
  %m = call i64 @rg_int(i64 %mode)
  %p4 = getelementptr inbounds [5 x i64], ptr %s, i64 0, i64 4
  store i64 %m, ptr %p4, align 8
  %a = ptrtoint ptr %s to i64
  %r = call i64 @rg_get_words_b(i64 %a)
  ret i64 %r
}

define i64 @rg_tensor_put_le16(i64 %d, i64 %o, i64 %s, i64 %t) {
  %r = call i64 @rg_words_put(i64 %d, i64 %o, i64 %s, i64 %t, i64 1)
  ret i64 %r
}

define i64 @rg_tensor_put_le32(i64 %d, i64 %o, i64 %s, i64 %t) {
  %r = call i64 @rg_words_put(i64 %d, i64 %o, i64 %s, i64 %t, i64 2)
  ret i64 %r
}

define i64 @rg_tensor_put_le64(i64 %d, i64 %o, i64 %s, i64 %t) {
  %r = call i64 @rg_words_put(i64 %d, i64 %o, i64 %s, i64 %t, i64 3)
  ret i64 %r
}

define i64 @rg_tensor_put_be16(i64 %d, i64 %o, i64 %s, i64 %t) {
  %r = call i64 @rg_words_put(i64 %d, i64 %o, i64 %s, i64 %t, i64 17)
  ret i64 %r
}

define i64 @rg_tensor_put_be32(i64 %d, i64 %o, i64 %s, i64 %t) {
  %r = call i64 @rg_words_put(i64 %d, i64 %o, i64 %s, i64 %t, i64 18)
  ret i64 %r
}

define i64 @rg_tensor_put_be64(i64 %d, i64 %o, i64 %s, i64 %t) {
  %r = call i64 @rg_words_put(i64 %d, i64 %o, i64 %s, i64 %t, i64 19)
  ret i64 %r
}

define i64 @rg_tensor_get_le16(i64 %t, i64 %o, i64 %s, i64 %n) {
  %r = call i64 @rg_words_get(i64 %t, i64 %o, i64 %s, i64 %n, i64 1)
  ret i64 %r
}

define i64 @rg_tensor_get_le32(i64 %t, i64 %o, i64 %s, i64 %n) {
  %r = call i64 @rg_words_get(i64 %t, i64 %o, i64 %s, i64 %n, i64 2)
  ret i64 %r
}

define i64 @rg_tensor_get_le64(i64 %t, i64 %o, i64 %s, i64 %n) {
  %r = call i64 @rg_words_get(i64 %t, i64 %o, i64 %s, i64 %n, i64 3)
  ret i64 %r
}

define i64 @rg_tensor_get_be16(i64 %t, i64 %o, i64 %s, i64 %n) {
  %r = call i64 @rg_words_get(i64 %t, i64 %o, i64 %s, i64 %n, i64 17)
  ret i64 %r
}

define i64 @rg_tensor_get_be32(i64 %t, i64 %o, i64 %s, i64 %n) {
  %r = call i64 @rg_words_get(i64 %t, i64 %o, i64 %s, i64 %n, i64 18)
  ret i64 %r
}

define i64 @rg_tensor_get_be64(i64 %t, i64 %o, i64 %s, i64 %n) {
  %r = call i64 @rg_words_get(i64 %t, i64 %o, i64 %s, i64 %n, i64 19)
  ret i64 %r
}

define i64 @rg_tensor_u16_from_bytes(i64 %b) {
  %r = call i64 @rg_pk_words(i64 %b, i64 1)
  ret i64 %r
}

define i64 @rg_tensor_u32_from_bytes(i64 %b) {
  %r = call i64 @rg_pk_words(i64 %b, i64 2)
  ret i64 %r
}

; tensor interleave (ts): the tensors of the List side by side, of the size of element of the
; first.
define i64 @rg_tensor_interleave(i64 %xs) {
entry:
  %n = call i64 @rg_llen(i64 %xs)
  %has = icmp sgt i64 %n, 0
  br i1 %has, label %first, label %go
first:
  %a = call i64 @rg_list_at(i64 %xs, i64 0)
  %t = call i64 @rg_ld(i64 %a)
  %lg0 = call i64 @rg_t_lg(i64 %t)
  br label %go
go:
  %lg = phi i64 [ 3, %entry ], [ %lg0, %first ]
  %r = call i64 @rg_interleave(i64 %xs, i64 %lg)
  ret i64 %r
}

; Four operands in slots, for the helpers of bytes.ll that take them so.
define internal i64 @rg_slots4(ptr %s, i64 %a, i64 %b, i64 %c, i64 %d) {
  %p0 = getelementptr inbounds [4 x i64], ptr %s, i64 0, i64 0
  store i64 %a, ptr %p0, align 8
  %p1 = getelementptr inbounds [4 x i64], ptr %s, i64 0, i64 1
  store i64 %b, ptr %p1, align 8
  %p2 = getelementptr inbounds [4 x i64], ptr %s, i64 0, i64 2
  store i64 %c, ptr %p2, align 8
  %p3 = getelementptr inbounds [4 x i64], ptr %s, i64 0, i64 3
  store i64 %d, ptr %p3, align 8
  %r = ptrtoint ptr %s to i64
  ret i64 %r
}

define i64 @rg_crc32_range(i64 %data, i64 %from, i64 %to, i64 %crc) {
  %s = alloca [4 x i64], align 8
  %a = call i64 @rg_slots4(ptr %s, i64 %data, i64 %from, i64 %to, i64 %crc)
  %r = call i64 @rg_crc_b(i64 %a, i64 4)
  ret i64 %r
}

define i64 @rg_siphash13_range(i64 %key, i64 %data, i64 %from, i64 %to) {
  %s = alloca [4 x i64], align 8
  %a = call i64 @rg_slots4(ptr %s, i64 %key, i64 %data, i64 %from, i64 %to)
  %r = call i64 @rg_sip_b(i64 %a, i64 0)
  ret i64 %r
}

define i64 @rg_siphash13_range_low(i64 %key, i64 %data, i64 %from, i64 %to) {
  %s = alloca [4 x i64], align 8
  %a = call i64 @rg_slots4(ptr %s, i64 %key, i64 %data, i64 %from, i64 %to)
  %r = call i64 @rg_sip_b(i64 %a, i64 1)
  ret i64 %r
}

define i64 @rg_sys_read_into(i64 %fd, i64 %t, i64 %from, i64 %count) {
  %s = alloca [4 x i64], align 8
  %a = call i64 @rg_slots4(ptr %s, i64 %fd, i64 %t, i64 %from, i64 %count)
  %r = call i64 @rg_fd_range_b(i64 1, i64 %a, i64 4)
  ret i64 %r
}

define i64 @rg_sys_write_from(i64 %fd, i64 %t, i64 %from, i64 %count) {
  %s = alloca [4 x i64], align 8
  %a = call i64 @rg_slots4(ptr %s, i64 %fd, i64 %t, i64 %from, i64 %count)
  %r = call i64 @rg_fd_range_b(i64 0, i64 %a, i64 4)
  ret i64 %r
}

; tensor from str (s): a Tensor[U8] of the bytes of a text (or of another Tensor[U8]).
define i64 @rg_tensor_from_str(i64 %s) {
entry:
  %dp = alloca i64, align 8
  %lp = alloca i64, align 8
  %ok = call i1 @rg_bytes_of(i64 %s, ptr %dp, ptr %lp)
  br i1 %ok, label %copy, label %empty
copy:
  %d = load i64, ptr %dp, align 8
  %l = load i64, ptr %lp, align 8
  %t = call i64 @rg_u8_from(i64 %d, i64 %l)
  ret i64 %t
empty:
  %e = call i64 @rg_u8_from(i64 0, i64 0)
  ret i64 %e
}

define i64 @rg_tensor_u8_from_list(i64 %xs) {
  %t = call i64 @rg_u8_from_list(i64 %xs)
  ret i64 %t
}

; tensor to str (t): a text of the bytes of a Tensor[U8] (or of another text).
define i64 @rg_tensor_to_str(i64 %t) {
entry:
  %dp = alloca i64, align 8
  %lp = alloca i64, align 8
  %ok = call i1 @rg_bytes_of(i64 %t, ptr %dp, ptr %lp)
  br i1 %ok, label %copy, label %empty
copy:
  %d = load i64, ptr %dp, align 8
  %l = load i64, ptr %lp, align 8
  %s = call i64 @rg_str_from(i64 %d, i64 %l)
  ret i64 %s
empty:
  %e = call i64 @rg_str_from(i64 0, i64 0)
  ret i64 %e
}

; ── Files and the system (system.ll; PAL errors are -errno) ──

define i64 @rg_read_file(i64 %p) {
  %r = call i64 @rg_read_file_text(i64 %p)
  ret i64 %r
}

define i64 @rg_load_rg_source(i64 %p) {
  %r = call i64 @rg_read_file_text(i64 %p)
  ret i64 %r
}

define i64 @rg_read_bytes(i64 %p) {
  %s = alloca [1 x i64], align 8
  store i64 %p, ptr %s, align 8
  %a = ptrtoint ptr %s to i64
  %r = call i64 @rg_read_bytes_b(i64 %a, i64 1)
  ret i64 %r
}

define i64 @rg_list_dir(i64 %p) {
  %r = call i64 @rg_dir_names(i64 %p)
  ret i64 %r
}

define i64 @rg_file_lstat(i64 %p) {
  %r = call i64 @rg_path_status(i64 %p)
  ret i64 %r
}

; sys mkdir (path, mode): makes the missing folders; 0 also when the folder is there; -17 when what is there is no folder.
define i64 @rg_sys_mkdir(i64 %p, i64 %mv) {
entry:
  %m = call i64 @rg_int_of(i64 %mv)
  %d = call i64 @rg_str_data(i64 %p)
  %n = call i64 @rg_slen(i64 %p)
  %c = call i64 @rg_mkdir_all(i64 %d, i64 %n, i64 %m)
  %ex = icmp eq i64 %c, -17
  br i1 %ex, label %there, label %told
there:
  %is = call i1 @rg_leads_to_folder(i64 %d, i64 %n)
  %held = select i1 %is, i64 0, i64 %c
  br label %told
told:
  %v = phi i64 [ %c, %entry ], [ %held, %there ]
  %r = call i64 @rg_int(i64 %v)
  ret i64 %r
}

; sys chdir (path): 0, or -1 when the folder cannot be entered.
define i64 @rg_sys_chdir(i64 %p) {
  %d = call i64 @rg_str_data(i64 %p)
  %n = call i64 @rg_slen(i64 %p)
  %c = call i64 @__rg_pal_chdir(i64 %d, i64 %n)
  %bad = icmp slt i64 %c, 0
  %v = select i1 %bad, i64 -1, i64 0
  %r = call i64 @rg_int(i64 %v)
  ret i64 %r
}

define i64 @rg_sys_getcwd() {
  %r = call i64 @rg_cwd_text()
  ret i64 %r
}

define i64 @rg_sys_getenv(i64 %k) {
  %r = call i64 @rg_env_text(i64 %k)
  ret i64 %r
}

define i64 @rg_sys_hasenv(i64 %k) {
  %r = call i64 @rg_env_has(i64 %k)
  ret i64 %r
}

; sys setenv (key, value): the variable for this process and its children; gives 0, or -22 for a key that names no variable and for a
; value with a 0 in it, and then nothing is set.
define i64 @rg_sys_setenv(i64 %k, i64 %v) {
entry:
  %kd = call i64 @rg_str_data(i64 %k)
  %kl = call i64 @rg_slen(i64 %k)
  %vd = call i64 @rg_str_data(i64 %v)
  %vl = call i64 @rg_slen(i64 %v)
  %named = call i1 @rg_names_variable(i64 %kd, i64 %kl)
  %w = call i64 @rg_text_wrong(i64 %vd, i64 %vl)
  %whole = icmp eq i64 %w, 0
  %ok = and i1 %named, %whole
  br i1 %ok, label %put, label %refused
put:
  call void @rg_env_put(i64 %k, i64 %v)
  %r = call i64 @rg_int(i64 0)
  ret i64 %r
refused:
  %x = call i64 @rg_int(i64 -22)
  ret i64 %x
}

define i64 @rg_sys_exit(i64 %cv) {
  %c = call i64 @rg_int_of(i64 %cv)
  call void @__rg_pal_exit(i64 %c)
  unreachable
}

define i64 @rg_sys_time_ms() {
  %m = call i64 @rg_now_ms()
  %r = call i64 @rg_box_int(i64 %m)
  ret i64 %r
}

define i64 @rg_sys_time_ns() {
  %c = call i64 @__rg_pal_clock_ns(i64 0)
  %r = call i64 @rg_box_int(i64 %c)
  ret i64 %r
}

define i64 @rg_sys_wall_time_ms() {
  %c = call i64 @__rg_pal_clock_ns(i64 1)
  %m = sdiv i64 %c, 1000000
  %r = call i64 @rg_box_int(i64 %m)
  ret i64 %r
}

define i64 @rg_sys_deadline_ms() {
  %d = call i64 @rg_deadline()
  %r = call i64 @rg_box_int(i64 %d)
  ret i64 %r
}

define i64 @rg_sys_remaining_ms() {
  %m = call i64 @rg_remaining_ms()
  %r = call i64 @rg_box_int(i64 %m)
  ret i64 %r
}

define i64 @rg_sys_sleep_ms(i64 %mv) {
  %m = call i64 @rg_int_of(i64 %mv)
  %ns = call i64 @rg_ms_ns(i64 %m)
  call void @rg_idle_sleep(i64 %ns)
  ret i64 0
}

; sys open mode (path, mode): the file opened by a mode text, 0644 when made; -22 for a text that is no mode, and nothing is opened.
define i64 @rg_sys_open_mode(i64 %p, i64 %mode) {
  %f = call i64 @rg_mode_flags(i64 %mode)
  %no = icmp slt i64 %f, 0
  br i1 %no, label %refused, label %open
refused:
  %w = call i64 @rg_int(i64 %f)
  ret i64 %w
open:
  %d = call i64 @rg_str_data(i64 %p)
  %n = call i64 @rg_slen(i64 %p)
  %c = call i64 @__rg_pal_open(i64 %d, i64 %n, i64 %f, i64 420)
  %r = call i64 @rg_int(i64 %c)
  ret i64 %r
}

define i64 @rg_sys_open(i64 %p, i64 %fv, i64 %mv) {
  %f = call i64 @rg_int_of(i64 %fv)
  %m = call i64 @rg_int_of(i64 %mv)
  %d = call i64 @rg_str_data(i64 %p)
  %n = call i64 @rg_slen(i64 %p)
  %c = call i64 @__rg_pal_open(i64 %d, i64 %n, i64 %f, i64 %m)
  %r = call i64 @rg_int(i64 %c)
  ret i64 %r
}

define i64 @rg_sys_close(i64 %fv) {
  %f = call i64 @rg_int32_of(i64 %fv)
  %c = call i64 @__rg_pal_close(i64 %f)
  %r = call i64 @rg_int(i64 %c)
  ret i64 %r
}

define i64 @rg_sys_read_fd(i64 %fv, i64 %mv) {
  %f = call i64 @rg_int32_of(i64 %fv)
  %m = call i64 @rg_int_of(i64 %mv)
  %r = call i64 @rg_read_fd_text(i64 %f, i64 %m)
  ret i64 %r
}

define i64 @rg_sys_write_fd(i64 %fv, i64 %s) {
  %f = call i64 @rg_int32_of(i64 %fv)
  %d = call i64 @rg_str_data(i64 %s)
  %n = call i64 @rg_slen(i64 %s)
  %w = call i64 @rg_write_fd_all(i64 %f, i64 %d, i64 %n)
  %r = call i64 @rg_int(i64 %w)
  ret i64 %r
}

; sys poll (fd, events, ms): a negative ms waits up to what is left of `with timeout`, if any.
define i64 @rg_sys_poll(i64 %fv, i64 %ev, i64 %tv) {
  %f = call i64 @rg_int32_of(i64 %fv)
  %e = call i64 @rg_int_of(i64 %ev)
  %t = call i64 @rg_int_of(i64 %tv)
  %neg = icmp slt i64 %t, 0
  %rem = call i64 @rg_remaining_ms()
  %useleft = icmp sge i64 %rem, 0
  %left = and i1 %neg, %useleft
  %ms = select i1 %left, i64 %rem, i64 %t
  %p = call i64 @rg_idle_poll(i64 %f, i64 %e, i64 %ms)
  %r = call i64 @rg_int(i64 %p)
  ret i64 %r
}

define i64 @rg_remove_file(i64 %p) {
  %d = call i64 @rg_str_data(i64 %p)
  %n = call i64 @rg_slen(i64 %p)
  %c = call i64 @__rg_pal_unlink(i64 %d, i64 %n)
  %r = call i64 @rg_int(i64 %c)
  ret i64 %r
}

define i64 @rg_remove_dir(i64 %p) {
  %d = call i64 @rg_str_data(i64 %p)
  %n = call i64 @rg_slen(i64 %p)
  %c = call i64 @__rg_pal_rmdir(i64 %d, i64 %n)
  %r = call i64 @rg_int(i64 %c)
  ret i64 %r
}

define i64 @rg_rename_path(i64 %p, i64 %q) {
  %pd = call i64 @rg_str_data(i64 %p)
  %pn = call i64 @rg_slen(i64 %p)
  %qd = call i64 @rg_str_data(i64 %q)
  %qn = call i64 @rg_slen(i64 %q)
  %c = call i64 @__rg_pal_rename(i64 %pd, i64 %pn, i64 %qd, i64 %qn)
  %r = call i64 @rg_int(i64 %c)
  ret i64 %r
}

define i64 @rg_cli_args() {
  %r = call i64 @rg_args_list()
  ret i64 %r
}

; sys os, sys arch: the constructors of the target, which its PAL names.
define i64 @rg_sys_os() {
  %r = call i64 @__rg_pal_os_value()
  ret i64 %r
}

define i64 @rg_sys_arch() {
  %r = call i64 @__rg_pal_arch_value()
  ret i64 %r
}

; ── The checks of the memory ─────────────────────────────────

define i64 @rg_cmm_live_blocks() {
  %n = call i64 @rg_live_total()
  %r = call i64 @rg_int(i64 %n)
  ret i64 %r
}

define i64 @rg_cmm_cond_spared() {
  %at3 = call i64 @rg_at_kept()
  %n = call i64 @rg_records_total(i64 %at3)
  %r = call i64 @rg_int(i64 %n)
  ret i64 %r
}

define i64 @rg_cmm_cond_freed() {
  %at4 = call i64 @rg_at_let_go()
  %n = call i64 @rg_records_total(i64 %at4)
  %r = call i64 @rg_int(i64 %n)
  ret i64 %r
}

; cmm same ptr (a, b): True when a and b are the same block.
define i64 @rg_cmm_same_ptr(i64 %a, i64 %b) {
  %e = icmp eq i64 %a, %b
  %h = call i1 @rg_is_heap(i64 %a)
  %s = and i1 %e, %h
  %r = call i64 @rg_truth(i1 %s)
  ret i64 %r
}

; ── The queue of an agent, and the place of a reply (agents.ll) ──
; The protocol of agents is Ridgun of the runtime library (the prelude, 06), written over the queue;
; the place of a reply is a queue that keeps what is put in it, read by the three forms of `receive`
; (FR-COMP-009 point 3).

; pra queue made (): a queue, empty.
define i64 @rg_pra_queue_made() {
  %q = call i64 @rg_queue_new()
  ret i64 %q
}

; pra queue put (v, q): a copy of v (borrowed) at the end of q.
define i64 @rg_pra_queue_put(i64 %v, i64 %q) {
  %vc = call i64 @rg_clone(i64 %v)
  call void @rg_queue_give(i64 %q, i64 %vc)
  ret i64 0
}

; pra queue taken (q): the first value of q, waiting for one while another thread may give it.
define i64 @rg_pra_queue_taken(i64 %q) {
  %r = call i64 @rg_queue_receive(i64 %q)
  ret i64 %r
}

; pra queue tried (q): `Some` of the first value of q, `Nothing` when none is there.
define i64 @rg_pra_queue_tried(i64 %q) {
  %r = call i64 @rg_queue_try(i64 %q)
  ret i64 %r
}

; reply taken (p, at): the reply in its place p, waiting for it; `at` is the place of the `receive` or
; the `ask` in the source, which the program stops with when the reply will never come.
; (Its entry is the function of agents.ll: it takes and gives values as they are.)
; try receive from (p): `Some` of the reply, `Nothing` when it is not in its place.
define i64 @rg_try_receive_from(i64 %p) {
  %r = call i64 @rg_queue_try(i64 %p)
  ret i64 %r
}

; receive from timeout (p, ms): `Ok` of the reply when it is in its place within ms milliseconds,
; `Err Stopped` as soon as the place is closed, `Err Timeout` when the time passes first.
define i64 @rg_receive_from_timeout(i64 %p, i64 %msv) {
  %ms = call i64 @rg_int_of(i64 %msv)
  %r = call i64 @rg_reply_taken_within(i64 %p, i64 %ms)
  ret i64 %r
}

; ── The calls the compiler makes itself ──────────────────────

; context enter (ms): `with timeout ms` begins; gives ().
define i64 @rg_context_enter(i64 %msv) {
  %ms = call i64 @rg_int_of(i64 %msv)
  %r = call i64 @rg_timeout_enter(i64 %ms)
  ret i64 0
}

; context exit (ms, v): `with timeout` ends; gives v.
define i64 @rg_context_exit(i64 %msv, i64 %v) {
  call void @rg_timeout_exit()
  %c = call i64 @rg_clone(i64 %v)
  ret i64 %c
}

; region enter (quota): `with region` begins; gives ().
define i64 @rg_region_enter(i64 %q) {
  %r = call i64 @rg_region_open()
  ret i64 0
}

; region exit (quota): True when the body allocated no more than quota bytes, else False.
define i64 @rg_region_exit(i64 %qv) {
  %q = call i64 @rg_int_of(i64 %qv)
  %r = call i64 @rg_region_close(i64 %q)
  ret i64 %r
}

; idem get (args..., f): True when the result of the call is kept (`idem take` gives it); False
; when the body must run, after which `idem put` keeps its result. f is the function value of the
; body: the results of a function are kept under the address of its code.
define i64 @rg_idem_get(i64 %t) {
  %n = call i64 @rg_parts_n(i64 %t)
  %k = sub i64 %n, 1
  %f = call i64 @rg_part(i64 %t, i64 %k)
  %co = call i64 @rg_repr_closure_code_offset()
  %ca = add i64 %f, %co
  %key = call i64 @rg_ld(i64 %ca)
  %slots = call i64 @rg_parts_at(i64 %t)
  %hit = call i64 @rg_idem_lookup(i64 %slots, i64 %k, i64 %key)
  %h = icmp ne i64 %hit, 0
  %r = call i64 @rg_truth(i1 %h)
  ret i64 %r
}

; idem put (result): the result kept; gives it.
define i64 @rg_idem_put(i64 %v) {
  %k = call i64 @rg_idem_keep(i64 %v)
  %c = call i64 @rg_clone(i64 %v)
  ret i64 %c
}

define i64 @rg_idem_take() {
  %v = call i64 @rg_idem_hit_value()
  ret i64 %v
}

; ── The entries of the loops over elements (06, loops) ───────
; Their operands and results that are numbers are words of the machine, not Ints: the loop reads
; them as they are. A kind of element is its number (0 u8 .. 9 value).

; cpu word (w): word w of the features of the processor (common/target, `FeatureMask`): which
; versions of the loops (FR-COMP-031 point 8) and which variants of `arch` functions (FR-COMP-034
; point 4) may run.
define i64 @rg_cpu_word(i64 %w) {
  %v = call i64 @__rg_pal_cpu_word(i64 %w)
  ret i64 %v
}

; tensor like (ek, t): a new numeric tensor of element kind ek with the axes of t, none of its elements set: the loop that
; asks for it writes each one.
define i64 @rg_tensor_like(i64 %ek, i64 %t) {
  %rank = call i64 @rg_t_rank(i64 %t)
  %dims = call i64 @rg_t_dims(i64 %t)
  %r = call i64 @rg_ek_unset(i64 %ek, i64 %rank, i64 %dims)
  ret i64 %r
}

; element word (ek, v): the word of value v as an element of kind ek.
define i64 @rg_element_word(i64 %ek, i64 %v) {
  %w = call i64 @rg_ek_word(i64 %ek, i64 %v)
  ret i64 %w
}

; element value (ek, w): the value of the element of kind ek held as word w.
define i64 @rg_element_value(i64 %ek, i64 %w) {
  %v = call i64 @rg_ek_value(i64 %ek, i64 %w)
  ret i64 %v
}

; shapes differ (): the tensors of an element-wise expression have other axes; the run stops.
define i64 @rg_shapes_differ() {
  call void @rg_fatal(ptr @rg_msg_shapes, i64 42)
  unreachable
}

; index outside (): an element read or written by index lies outside its tensor; the run stops.
define i64 @rg_index_outside() {
  call void @rg_oob()
  unreachable
}

; ── The tensor entries of each kind of element ───────────────
; Each passes the number of its kind (0 u8 .. 9 value) to the helpers above.

define i64 @rg_tensor_get_u8(i64 %t, i64 %ax) {
  %r = call i64 @rg_tensor_read(i64 0, i64 %t, i64 %ax)
  ret i64 %r
}

define i64 @rg_tensor_set_u8(i64 %t, i64 %ax, i64 %v) {
  %r = call i64 @rg_tensor_write(i64 0, i64 %t, i64 %ax, i64 %v)
  ret i64 %r
}

define i64 @rg_tensor_literal_u8(i64 %sizes, i64 %items) {
  %z = call i64 @rg_int(i64 0)
  %r = call i64 @rg_tn_made(i64 0, i64 %sizes, i64 %items, i64 %z)
  ret i64 %r
}

define i64 @rg_tensor_zeros_u8(i64 %sizes) {
  %z = call i64 @rg_int(i64 0)
  %r = call i64 @rg_tn_made(i64 0, i64 %sizes, i64 0, i64 %z)
  ret i64 %r
}

define i64 @rg_tensor_filled_u8(i64 %v, i64 %sizes) {
  %r = call i64 @rg_tn_made(i64 0, i64 %sizes, i64 0, i64 %v)
  ret i64 %r
}

define preserve_mostcc i64 @rg_at_width_u8(i64 %v) {
  %r = call i64 @rg_at_width(i64 0, i64 %v)
  ret i64 %r
}

define i64 @rg_tensor_get_i8(i64 %t, i64 %ax) {
  %r = call i64 @rg_tensor_read(i64 1, i64 %t, i64 %ax)
  ret i64 %r
}

define i64 @rg_tensor_set_i8(i64 %t, i64 %ax, i64 %v) {
  %r = call i64 @rg_tensor_write(i64 1, i64 %t, i64 %ax, i64 %v)
  ret i64 %r
}

define i64 @rg_tensor_literal_i8(i64 %sizes, i64 %items) {
  %z = call i64 @rg_int(i64 0)
  %r = call i64 @rg_tn_made(i64 1, i64 %sizes, i64 %items, i64 %z)
  ret i64 %r
}

define i64 @rg_tensor_zeros_i8(i64 %sizes) {
  %z = call i64 @rg_int(i64 0)
  %r = call i64 @rg_tn_made(i64 1, i64 %sizes, i64 0, i64 %z)
  ret i64 %r
}

define i64 @rg_tensor_filled_i8(i64 %v, i64 %sizes) {
  %r = call i64 @rg_tn_made(i64 1, i64 %sizes, i64 0, i64 %v)
  ret i64 %r
}

define preserve_mostcc i64 @rg_at_width_i8(i64 %v) {
  %r = call i64 @rg_at_width(i64 1, i64 %v)
  ret i64 %r
}

define i64 @rg_tensor_get_u16(i64 %t, i64 %ax) {
  %r = call i64 @rg_tensor_read(i64 2, i64 %t, i64 %ax)
  ret i64 %r
}

define i64 @rg_tensor_set_u16(i64 %t, i64 %ax, i64 %v) {
  %r = call i64 @rg_tensor_write(i64 2, i64 %t, i64 %ax, i64 %v)
  ret i64 %r
}

define i64 @rg_tensor_literal_u16(i64 %sizes, i64 %items) {
  %z = call i64 @rg_int(i64 0)
  %r = call i64 @rg_tn_made(i64 2, i64 %sizes, i64 %items, i64 %z)
  ret i64 %r
}

define i64 @rg_tensor_zeros_u16(i64 %sizes) {
  %z = call i64 @rg_int(i64 0)
  %r = call i64 @rg_tn_made(i64 2, i64 %sizes, i64 0, i64 %z)
  ret i64 %r
}

define i64 @rg_tensor_filled_u16(i64 %v, i64 %sizes) {
  %r = call i64 @rg_tn_made(i64 2, i64 %sizes, i64 0, i64 %v)
  ret i64 %r
}

define preserve_mostcc i64 @rg_at_width_u16(i64 %v) {
  %r = call i64 @rg_at_width(i64 2, i64 %v)
  ret i64 %r
}

define i64 @rg_tensor_get_i16(i64 %t, i64 %ax) {
  %r = call i64 @rg_tensor_read(i64 3, i64 %t, i64 %ax)
  ret i64 %r
}

define i64 @rg_tensor_set_i16(i64 %t, i64 %ax, i64 %v) {
  %r = call i64 @rg_tensor_write(i64 3, i64 %t, i64 %ax, i64 %v)
  ret i64 %r
}

define i64 @rg_tensor_literal_i16(i64 %sizes, i64 %items) {
  %z = call i64 @rg_int(i64 0)
  %r = call i64 @rg_tn_made(i64 3, i64 %sizes, i64 %items, i64 %z)
  ret i64 %r
}

define i64 @rg_tensor_zeros_i16(i64 %sizes) {
  %z = call i64 @rg_int(i64 0)
  %r = call i64 @rg_tn_made(i64 3, i64 %sizes, i64 0, i64 %z)
  ret i64 %r
}

define i64 @rg_tensor_filled_i16(i64 %v, i64 %sizes) {
  %r = call i64 @rg_tn_made(i64 3, i64 %sizes, i64 0, i64 %v)
  ret i64 %r
}

define preserve_mostcc i64 @rg_at_width_i16(i64 %v) {
  %r = call i64 @rg_at_width(i64 3, i64 %v)
  ret i64 %r
}

define i64 @rg_tensor_get_u32(i64 %t, i64 %ax) {
  %r = call i64 @rg_tensor_read(i64 4, i64 %t, i64 %ax)
  ret i64 %r
}

define i64 @rg_tensor_set_u32(i64 %t, i64 %ax, i64 %v) {
  %r = call i64 @rg_tensor_write(i64 4, i64 %t, i64 %ax, i64 %v)
  ret i64 %r
}

define i64 @rg_tensor_literal_u32(i64 %sizes, i64 %items) {
  %z = call i64 @rg_int(i64 0)
  %r = call i64 @rg_tn_made(i64 4, i64 %sizes, i64 %items, i64 %z)
  ret i64 %r
}

define i64 @rg_tensor_zeros_u32(i64 %sizes) {
  %z = call i64 @rg_int(i64 0)
  %r = call i64 @rg_tn_made(i64 4, i64 %sizes, i64 0, i64 %z)
  ret i64 %r
}

define i64 @rg_tensor_filled_u32(i64 %v, i64 %sizes) {
  %r = call i64 @rg_tn_made(i64 4, i64 %sizes, i64 0, i64 %v)
  ret i64 %r
}

define preserve_mostcc i64 @rg_at_width_u32(i64 %v) {
  %r = call i64 @rg_at_width(i64 4, i64 %v)
  ret i64 %r
}

define i64 @rg_tensor_get_i32(i64 %t, i64 %ax) {
  %r = call i64 @rg_tensor_read(i64 5, i64 %t, i64 %ax)
  ret i64 %r
}

define i64 @rg_tensor_set_i32(i64 %t, i64 %ax, i64 %v) {
  %r = call i64 @rg_tensor_write(i64 5, i64 %t, i64 %ax, i64 %v)
  ret i64 %r
}

define i64 @rg_tensor_literal_i32(i64 %sizes, i64 %items) {
  %z = call i64 @rg_int(i64 0)
  %r = call i64 @rg_tn_made(i64 5, i64 %sizes, i64 %items, i64 %z)
  ret i64 %r
}

define i64 @rg_tensor_zeros_i32(i64 %sizes) {
  %z = call i64 @rg_int(i64 0)
  %r = call i64 @rg_tn_made(i64 5, i64 %sizes, i64 0, i64 %z)
  ret i64 %r
}

define i64 @rg_tensor_filled_i32(i64 %v, i64 %sizes) {
  %r = call i64 @rg_tn_made(i64 5, i64 %sizes, i64 0, i64 %v)
  ret i64 %r
}

define preserve_mostcc i64 @rg_at_width_i32(i64 %v) {
  %r = call i64 @rg_at_width(i64 5, i64 %v)
  ret i64 %r
}

define i64 @rg_tensor_get_u64(i64 %t, i64 %ax) {
  %r = call i64 @rg_tensor_read(i64 6, i64 %t, i64 %ax)
  ret i64 %r
}

define i64 @rg_tensor_set_u64(i64 %t, i64 %ax, i64 %v) {
  %r = call i64 @rg_tensor_write(i64 6, i64 %t, i64 %ax, i64 %v)
  ret i64 %r
}

define i64 @rg_tensor_literal_u64(i64 %sizes, i64 %items) {
  %z = call i64 @rg_int(i64 0)
  %r = call i64 @rg_tn_made(i64 6, i64 %sizes, i64 %items, i64 %z)
  ret i64 %r
}

define i64 @rg_tensor_zeros_u64(i64 %sizes) {
  %z = call i64 @rg_int(i64 0)
  %r = call i64 @rg_tn_made(i64 6, i64 %sizes, i64 0, i64 %z)
  ret i64 %r
}

define i64 @rg_tensor_filled_u64(i64 %v, i64 %sizes) {
  %r = call i64 @rg_tn_made(i64 6, i64 %sizes, i64 0, i64 %v)
  ret i64 %r
}

define preserve_mostcc i64 @rg_at_width_u64(i64 %v) {
  %r = call i64 @rg_at_width(i64 6, i64 %v)
  ret i64 %r
}

define i64 @rg_tensor_get_i64(i64 %t, i64 %ax) {
  %r = call i64 @rg_tensor_read(i64 7, i64 %t, i64 %ax)
  ret i64 %r
}

define i64 @rg_tensor_set_i64(i64 %t, i64 %ax, i64 %v) {
  %r = call i64 @rg_tensor_write(i64 7, i64 %t, i64 %ax, i64 %v)
  ret i64 %r
}

define i64 @rg_tensor_literal_i64(i64 %sizes, i64 %items) {
  %z = call i64 @rg_int(i64 0)
  %r = call i64 @rg_tn_made(i64 7, i64 %sizes, i64 %items, i64 %z)
  ret i64 %r
}

define i64 @rg_tensor_zeros_i64(i64 %sizes) {
  %z = call i64 @rg_int(i64 0)
  %r = call i64 @rg_tn_made(i64 7, i64 %sizes, i64 0, i64 %z)
  ret i64 %r
}

define i64 @rg_tensor_filled_i64(i64 %v, i64 %sizes) {
  %r = call i64 @rg_tn_made(i64 7, i64 %sizes, i64 0, i64 %v)
  ret i64 %r
}

define preserve_mostcc i64 @rg_at_width_i64(i64 %v) {
  %r = call i64 @rg_at_width(i64 7, i64 %v)
  ret i64 %r
}

define i64 @rg_tensor_get_real(i64 %t, i64 %ax) {
  %r = call i64 @rg_tensor_read(i64 8, i64 %t, i64 %ax)
  ret i64 %r
}

define i64 @rg_tensor_set_real(i64 %t, i64 %ax, i64 %v) {
  %r = call i64 @rg_tensor_write(i64 8, i64 %t, i64 %ax, i64 %v)
  ret i64 %r
}

; The items are Reals in their 64 bits, the words of the elements: written as they are.
define i64 @rg_tensor_literal_real(i64 %sizes, i64 %items) {
entry:
  %t = call i64 @rg_tensor_zeros_real(i64 %sizes)
  %lg = call i64 @rg_t_lg(i64 %t)
  %d = call i64 @rg_t_data(i64 %t)
  %n = call i64 @rg_t_len(i64 %t)
  %k = call i64 @rg_parts_n(i64 %items)
  %short = icmp ult i64 %k, %n
  %m = select i1 %short, i64 %k, i64 %n
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %body ]
  %more = icmp ult i64 %i, %m
  br i1 %more, label %body, label %done
body:
  %w = call i64 @rg_part(i64 %items, i64 %i)
  call void @rg_fuse_put(i64 %d, i64 %i, i64 %lg, i64 %w)
  %i1 = add i64 %i, 1
  br label %loop
done:
  ret i64 %t
}

define i64 @rg_tensor_zeros_real(i64 %sizes) {
  %z = call i64 @rg_int(i64 0)
  %r = call i64 @rg_tn_made(i64 8, i64 %sizes, i64 0, i64 %z)
  ret i64 %r
}

; Every element the Real given in its 64 bits.
define i64 @rg_tensor_filled_real(i64 %x, i64 %sizes) {
  %f = bitcast i64 %x to double
  %v = call i64 @rg_real(double %f)
  %r = call i64 @rg_tn_made(i64 8, i64 %sizes, i64 0, i64 %v)
  %g = call i64 @rg_drop(i64 %v)
  ret i64 %r
}

; The Real of an Int, in its 64 bits.
define i64 @rg_at_width_real(i64 %v) {
  %x = call double @rg_num_of(i64 %v)
  %r = bitcast double %x to i64
  ret i64 %r
}

define i64 @rg_tensor_get_value(i64 %t, i64 %ax) {
  %r = call i64 @rg_tensor_read(i64 9, i64 %t, i64 %ax)
  ret i64 %r
}

define i64 @rg_tensor_set_value(i64 %t, i64 %ax, i64 %v) {
  %r = call i64 @rg_tensor_write(i64 9, i64 %t, i64 %ax, i64 %v)
  %d = call i64 @rg_drop(i64 %v)
  ret i64 %r
}

define i64 @rg_tensor_literal_value(i64 %sizes, i64 %items) {
  %z = call i64 @rg_int(i64 0)
  %r = call i64 @rg_tn_made(i64 9, i64 %sizes, i64 %items, i64 %z)
  call void @rg_parts_let_go(i64 %items)
  ret i64 %r
}

define i64 @rg_tensor_zeros_value(i64 %sizes) {
  %z = call i64 @rg_int(i64 0)
  %r = call i64 @rg_tn_made(i64 9, i64 %sizes, i64 0, i64 %z)
  ret i64 %r
}

define i64 @rg_tensor_filled_value(i64 %v, i64 %sizes) {
  %r = call i64 @rg_tn_made(i64 9, i64 %sizes, i64 0, i64 %v)
  %d = call i64 @rg_drop(i64 %v)
  ret i64 %r
}

; Each part of a block of the program let go, the block itself not: the items of a literal of a
; tensor of values, whose holders the build gives the entry, each now held by the tensor.
define internal void @rg_parts_let_go(i64 %b) {
entry:
  %n = call i64 @rg_parts_n(i64 %b)
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %body ]
  %more = icmp ult i64 %i, %n
  br i1 %more, label %body, label %done
body:
  %v = call i64 @rg_part(i64 %b, i64 %i)
  %d = call i64 @rg_drop(i64 %v)
  %i1 = add i64 %i, 1
  br label %loop
done:
  ret void
}

define i64 @rg_at_width_value(i64 %v) {
  %r = call i64 @rg_at_width(i64 9, i64 %v)
  ret i64 %r
}

; ── Weak stand-ins ───────────────────────────────────────────
; The entries a target may lack: processes, users and sockets (posix/posix.ll). Where the target
; has the entry, its definition replaces the one here; else the run stops with its name.

@rg_lack_shell_exec = private constant [10 x i8] c"shell exec"
@rg_lack_sys_chmod = private constant [9 x i8] c"sys chmod"
@rg_lack_sys_exec = private constant [8 x i8] c"sys exec"
@rg_lack_sys_getuid = private constant [10 x i8] c"sys getuid"
@rg_lack_sys_getgid = private constant [10 x i8] c"sys getgid"
@rg_lack_sys_getpid = private constant [10 x i8] c"sys getpid"
@rg_lack_sys_terminate = private constant [13 x i8] c"sys terminate"
@rg_lack_sys_kill = private constant [8 x i8] c"sys kill"
@rg_lack_sys_call = private constant [8 x i8] c"sys call"
@rg_lack_sys_pipe = private constant [8 x i8] c"sys pipe"
@rg_lack_sys_waitpid = private constant [11 x i8] c"sys waitpid"
@rg_lack_sys_username = private constant [12 x i8] c"sys username"
@rg_lack_sys_user_groups = private constant [15 x i8] c"sys user groups"
@rg_lack_sys_lookup_uid_gid = private constant [18 x i8] c"sys lookup uid gid"
@rg_lack_sys_setresgid = private constant [13 x i8] c"sys setresgid"
@rg_lack_sys_setgroups = private constant [13 x i8] c"sys setgroups"
@rg_lack_sys_setresuid = private constant [13 x i8] c"sys setresuid"
@rg_lack_sys_execve = private constant [10 x i8] c"sys execve"
@rg_lack_sys_read_pass = private constant [13 x i8] c"sys read pass"
@rg_lack_net_connect = private constant [11 x i8] c"net connect"
@rg_lack_net_listen = private constant [10 x i8] c"net listen"
@rg_lack_net_accept = private constant [10 x i8] c"net accept"
@rg_lack_net_send = private constant [8 x i8] c"net send"
@rg_lack_net_recv_into = private constant [13 x i8] c"net recv into"
@rg_lack_net_recv = private constant [8 x i8] c"net recv"
@rg_lack_net_shutdown = private constant [12 x i8] c"net shutdown"
@rg_lack_net_option = private constant [10 x i8] c"net option"
@rg_lack_net_local_port = private constant [14 x i8] c"net local port"
@rg_lack_net_peer_ip = private constant [11 x i8] c"net peer ip"
@rg_lack_net_resolve = private constant [11 x i8] c"net resolve"

define weak i64 @rg_shell_exec(i64 %op0) {
  call void @rg_no_builtin(ptr @rg_lack_shell_exec, i64 10)
  unreachable
}

define weak i64 @rg_sys_chmod(i64 %op0, i64 %op1) {
  call void @rg_no_builtin(ptr @rg_lack_sys_chmod, i64 9)
  unreachable
}

define weak i64 @rg_sys_exec(i64 %op0, i64 %op1, i64 %op2) {
  call void @rg_no_builtin(ptr @rg_lack_sys_exec, i64 8)
  unreachable
}

define weak i64 @rg_sys_getuid() {
  call void @rg_no_builtin(ptr @rg_lack_sys_getuid, i64 10)
  unreachable
}

define weak i64 @rg_sys_getgid() {
  call void @rg_no_builtin(ptr @rg_lack_sys_getgid, i64 10)
  unreachable
}

define weak i64 @rg_sys_getpid() {
  call void @rg_no_builtin(ptr @rg_lack_sys_getpid, i64 10)
  unreachable
}

define weak i64 @rg_sys_terminate(i64 %op0, i64 %op1) {
  call void @rg_no_builtin(ptr @rg_lack_sys_terminate, i64 13)
  unreachable
}

define weak i64 @rg_sys_kill(i64 %op0, i64 %op1) {
  call void @rg_no_builtin(ptr @rg_lack_sys_kill, i64 8)
  unreachable
}

define weak i64 @rg_sys_call(i64 %op0, i64 %op1) {
  call void @rg_no_builtin(ptr @rg_lack_sys_call, i64 8)
  unreachable
}

define weak i64 @rg_sys_pipe() {
  call void @rg_no_builtin(ptr @rg_lack_sys_pipe, i64 8)
  unreachable
}

define weak i64 @rg_sys_waitpid(i64 %op0, i64 %op1) {
  call void @rg_no_builtin(ptr @rg_lack_sys_waitpid, i64 11)
  unreachable
}

define weak i64 @rg_sys_username(i64 %op0) {
  call void @rg_no_builtin(ptr @rg_lack_sys_username, i64 12)
  unreachable
}

define weak i64 @rg_sys_user_groups(i64 %op0) {
  call void @rg_no_builtin(ptr @rg_lack_sys_user_groups, i64 15)
  unreachable
}

define weak i64 @rg_sys_lookup_uid_gid(i64 %op0) {
  call void @rg_no_builtin(ptr @rg_lack_sys_lookup_uid_gid, i64 18)
  unreachable
}

define weak i64 @rg_sys_setresgid(i64 %op0) {
  call void @rg_no_builtin(ptr @rg_lack_sys_setresgid, i64 13)
  unreachable
}

define weak i64 @rg_sys_setgroups(i64 %op0) {
  call void @rg_no_builtin(ptr @rg_lack_sys_setgroups, i64 13)
  unreachable
}

define weak i64 @rg_sys_setresuid(i64 %op0) {
  call void @rg_no_builtin(ptr @rg_lack_sys_setresuid, i64 13)
  unreachable
}

define weak i64 @rg_sys_execve(i64 %op0, i64 %op1, i64 %op2) {
  call void @rg_no_builtin(ptr @rg_lack_sys_execve, i64 10)
  unreachable
}

define weak i64 @rg_sys_read_pass(i64 %op0) {
  call void @rg_no_builtin(ptr @rg_lack_sys_read_pass, i64 13)
  unreachable
}

define weak i64 @rg_net_connect(i64 %op0, i64 %op1, i64 %op2) {
  call void @rg_no_builtin(ptr @rg_lack_net_connect, i64 11)
  unreachable
}

define weak i64 @rg_net_listen(i64 %op0, i64 %op1, i64 %op2) {
  call void @rg_no_builtin(ptr @rg_lack_net_listen, i64 10)
  unreachable
}

define weak i64 @rg_net_accept(i64 %op0, i64 %op1) {
  call void @rg_no_builtin(ptr @rg_lack_net_accept, i64 10)
  unreachable
}

define weak i64 @rg_net_send(i64 %op0, i64 %op1, i64 %op2) {
  call void @rg_no_builtin(ptr @rg_lack_net_send, i64 8)
  unreachable
}

define weak i64 @rg_net_recv_into(i64 %op0, i64 %op1, i64 %op2, i64 %op3, i64 %op4) {
  call void @rg_no_builtin(ptr @rg_lack_net_recv_into, i64 13)
  unreachable
}

define weak i64 @rg_net_recv(i64 %op0, i64 %op1, i64 %op2) {
  call void @rg_no_builtin(ptr @rg_lack_net_recv, i64 8)
  unreachable
}

define weak i64 @rg_net_shutdown(i64 %op0, i64 %op1) {
  call void @rg_no_builtin(ptr @rg_lack_net_shutdown, i64 12)
  unreachable
}

define weak i64 @rg_net_option(i64 %op0, i64 %op1, i64 %op2) {
  call void @rg_no_builtin(ptr @rg_lack_net_option, i64 10)
  unreachable
}

define weak i64 @rg_net_local_port(i64 %op0) {
  call void @rg_no_builtin(ptr @rg_lack_net_local_port, i64 14)
  unreachable
}

define weak i64 @rg_net_peer_ip(i64 %op0) {
  call void @rg_no_builtin(ptr @rg_lack_net_peer_ip, i64 11)
  unreachable
}

define weak i64 @rg_net_resolve(i64 %op0) {
  call void @rg_no_builtin(ptr @rg_lack_net_resolve, i64 11)
  unreachable
}

; tensor shaped (ek, v, sizes): the tensor v, whose holder it takes, with elements of kind ek and the axes of the tuple sizes: v
; itself when it has both; a new tensor on the same data when v has one axis whose bytes are whole rows of the
; sizes after the first (FR-COMP-034 points 11 and 13), each of them asked; else the program stops.
@rg_msg_rows = private constant [112 x i8] c"a tensor read by rows: it needs rows of the sizes its type declares, or one dimension that is a multiple of them"
define i64 @rg_tensor_shaped(i64 %ek, i64 %v, i64 %sizes) {
entry:
  %kv = call i64 @rg_t_kind(i64 %v)
  %any = icmp eq i64 %ek, 9
  %ka = call i64 @rg_ek_kind(i64 %ek)
  %k = select i1 %any, i64 %kv, i64 %ka
  %alike = icmp eq i64 %k, %kv
  br i1 %alike, label %axes, label %flat
axes:
  %ok = call i1 @rg_tensor_fits(i64 %v, i64 %sizes)
  br i1 %ok, label %own, label %flat
own:
  ret i64 %v
flat:
  %n = call i64 @rg_parts_n(i64 %sizes)
  %r = call i64 @rg_t_rank(i64 %v)
  %one = icmp eq i64 %r, 1
  %deep = icmp ugt i64 %n, 1
  %other = xor i1 %alike, true
  %anew = or i1 %deep, %other
  %rows = and i1 %one, %anew
  ; the elements of kind k the bytes of v are, which must be whole
  %len = call i64 @rg_t_len(i64 %v)
  %lv = call i64 @rg_kind_lg(i64 %kv)
  %lk = call i64 @rg_kind_lg(i64 %k)
  %bytes = shl i64 %len, %lv
  %all = lshr i64 %bytes, %lk
  %back = shl i64 %all, %lk
  %exact = icmp eq i64 %back, %bytes
  br i1 %rows, label %count, label %differ
count:
  br i1 %exact, label %row, label %uneven
row:
  ; the rows left when the elements are shared by the sizes read so far: each division is exact, and no product is made that could wrap
  %j = phi i64 [ 1, %count ], [ %j1, %shared ]
  %q = phi i64 [ %all, %count ], [ %q1, %shared ]
  %rm = icmp ult i64 %j, %n
  br i1 %rm, label %known, label %whole
known:
  %zv = call i64 @rg_part(i64 %sizes, i64 %j)
  %unit = call i64 @rg_repr_unit()
  %none = icmp eq i64 %zv, %unit
  br i1 %none, label %differ, label %sized
sized:
  %z = call i64 @rg_int_of(i64 %zv)
  %few = icmp sgt i64 %z, 0
  br i1 %few, label %shared, label %uneven
shared:
  %q1 = udiv i64 %q, %z
  %rest = urem i64 %q, %z
  %j1 = add i64 %j, 1
  %even = icmp eq i64 %rest, 0
  br i1 %even, label %row, label %uneven
whole:
  %f0 = call i1 @rg_size_asked(i64 %sizes, i64 0, i64 %q)
  br i1 %f0, label %lay, label %uneven
lay:
  %d = call i64 @rg_t_data(i64 %v)
  %da = sub i64 %d, 8
  call void @rg_rc_inc(i64 %da)
  %t = call i64 @rg_t_on(i64 %n, i64 %d, i64 %k)
  %td = call i64 @rg_t_dims(i64 %t)
  call void @rg_word_set(i64 %td, i64 0, i64 %q)
  br label %axis
axis:
  %i = phi i64 [ 1, %lay ], [ %i1, %put ]
  %im = icmp ult i64 %i, %n
  br i1 %im, label %put, label %laid
put:
  %av = call i64 @rg_part(i64 %sizes, i64 %i)
  %az = call i64 @rg_int_of(i64 %av)
  call void @rg_word_set(i64 %td, i64 %i, i64 %az)
  %i1 = add i64 %i, 1
  br label %axis
laid:
  %gone = call i64 @rg_drop(i64 %v)
  ret i64 %t
uneven:
  call void @rg_fatal(ptr @rg_msg_rows, i64 112)
  unreachable
differ:
  %sd = call i64 @rg_shapes_differ()
  ret i64 0
}

; Whether tensor v has the axes of the tuple sizes: as many, each of its size, unit where none is asked.
define internal i1 @rg_tensor_fits(i64 %v, i64 %sizes) {
entry:
  %n = call i64 @rg_parts_n(i64 %sizes)
  %r = call i64 @rg_t_rank(i64 %v)
  %same = icmp eq i64 %r, %n
  br i1 %same, label %axis, label %no
axis:
  %i = phi i64 [ 0, %entry ], [ %i1, %next ]
  %more = icmp ult i64 %i, %n
  br i1 %more, label %held, label %yes
held:
  %d = call i64 @rg_tn_dim(i64 %v, i64 %i)
  %w = call i1 @rg_size_asked(i64 %sizes, i64 %i, i64 %d)
  br i1 %w, label %next, label %no
next:
  %i1 = add i64 %i, 1
  br label %axis
yes:
  ret i1 true
no:
  ret i1 false
}

; Whether size d is the one asked of axis i of the tuple sizes: any, where none is asked.
define internal i1 @rg_size_asked(i64 %sizes, i64 %i, i64 %d) {
entry:
  %zv = call i64 @rg_part(i64 %sizes, i64 %i)
  %unit = call i64 @rg_repr_unit()
  %none = icmp eq i64 %zv, %unit
  br i1 %none, label %yes, label %asked
asked:
  %z = call i64 @rg_int_of(i64 %zv)
  %eq = icmp eq i64 %z, %d
  ret i1 %eq
yes:
  ret i1 true
}

