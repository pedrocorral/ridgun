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
; The entries of processes, users and sockets are in posix/posix.ll and those of the processor's
; instructions of x86-64 in abi/llvm.ll; the functions here of the same names are weak: on a target
; without them they stop the run with the number of their line.
;
; The numbers of the description of values (`rg_repr_*`, the constructors of the prelude) come
; from core/repr.ll, which the compiler writes.
; ============================================================

@rg_msg_optype = private constant [32 x i8] c"operator on values of wrong type"
@rg_msg_shapes = private constant [42 x i8] c"element-wise expression: the shapes differ"
@rg_msg_nl1 = private constant [1 x i8] c"\0A"

declare void @rg_vset_len(i64, i64)
declare i64 @rg_vlen(i64)
declare i64 @rg_vdata(i64)
declare i1 @rg_can_grow(i64, i64)
declare i1 @rg_can_prepend(i64, i64)
declare i64 @rg_vrc(i64)
declare i64 @rg_rc(i64)
declare double @llvm.trunc.f64(double)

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
declare i64 @__rg_pal_unlink(i64, i64)
declare i64 @rg_alloc(i64)
declare i64 @rg_args_list()
declare i1 @rg_at(i64, i64, i64, i64, i64)
declare i64 @rg_bits_of_real(i64)
declare i64 @rg_block(i64)
declare void @rg_block_release(i64)
declare i64 @rg_box_int(i64)
declare void @rg_buf_init(i64, i64)
declare void @rg_buf_parts(i64, i64, i64, i64)
declare i64 @rg_buf_str(i64)
declare void @rg_buf_write(i64, i64)
declare i1 @rg_bytes_of(i64, ptr, ptr)
declare i64 @rg_chan_make()
declare i64 @rg_chan_find(i64)
declare void @rg_chan_give(i64, i64)
declare i64 @rg_chan_receive(i64)
declare i64 @rg_chan_receive_ms(i64, i64)
declare i64 @rg_chan_try(i64)
declare i64 @rg_char(i64)
declare i64 @rg_clone(i64)
declare i64 @rg_compare(i64, i64)
declare void @rg_record_count(i64)
declare i64 @rg_records_total(i64)
declare i1 @rg_contains(i64, i64)
declare void @rg_copy(i64, i64, i64)
declare i64 @rg_crc_b(i64, i64)
declare i1 @rg_ctor_mutable(i64)
declare i64 @rg_cwd_text()
declare i64 @rg_deadline()
declare i64 @rg_dir_names(i64)
declare i64 @rg_drop(i64)
declare i64 @rg_contract(i64, i64)
declare i64 @rg_elementwise(i64, i64)
declare i64 @rg_env_has(i64)
declare i64 @rg_env_put(i64, i64)
declare i64 @rg_env_text(i64)
declare i1 @rg_equal(i64, i64)
declare void @rg_fatal(ptr, i64)
declare i64 @rg_fd_range_b(i64, i64, i64)
declare void @rg_free(i64)
declare i64 @rg_fuse_data(i64, i64)
declare i64 @rg_fuse_get(i64, i64, i64)
declare i64 @rg_fuse_len(i64, i64)
declare void @rg_fuse_put(i64, i64, i64, i64)
declare i64 @rg_g_bytes(i64, i64)
declare i64 @rg_g_new(i64, i64)
declare i64 @rg_get_words_b(i64)
declare i64 @rg_grp_as(i64, i64, i64)
declare i64 @rg_grp_pick(i64, i64, i64, i64, i64)
declare i1 @rg_has_tag(i64, i64)
declare i64 @rg_idem_hit_value()
declare i64 @rg_idem_keep(i64)
declare i64 @rg_idem_lookup(i64, i64, i64)
declare i64 @rg_index_of(i64)
declare i64 @rg_int(i64)
declare i64 @rg_int_of(i64)
declare i64 @rg_interleave(i64, i64)
declare i1 @rg_is_heap(i64)
declare i1 @rg_is_int(i64)
declare i1 @rg_is_tuple(i64)
declare i64 @rg_item(i64, i64)
declare i64 @rg_repr_closure_code_offset()
declare i64 @rg_ld(i64)
declare i64 @rg_ldb(i64)
declare i64 @rg_list_alloc(i64, i64)
declare i64 @rg_list_at(i64, i64)
declare i64 @rg_list_concat(i64, i64)
declare void @rg_list_give(i64, i64)
declare i64 @rg_list_tensor(i64)
declare i64 @rg_live_total()
declare i64 @rg_llen(i64)
declare i64 @rg_mkdir_all(i64, i64, i64)
declare i64 @rg_mode_flags(i64)
declare void @rg_no_builtin(i64)
declare i64 @rg_now_ms()
declare i64 @rg_num_kind2(i64, i64)
declare double @rg_num_of(i64)
declare i64 @rg_obj(i64, i64, i64)
declare void @rg_oob()
declare i64 @rg_parse_int(i64)
declare i64 @rg_part(i64, i64)
declare i64 @rg_parts_at(i64)
declare i64 @rg_parts_n(i64)
declare i64 @rg_path_status(i64)
declare i64 @rg_pk_bytes(i64)
declare i64 @rg_pk_new(i64, i64, i64, i64)
declare i64 @rg_pk_words(i64, i64)
declare i64 @rg_put_words_b(i64)
declare i64 @rg_read_bytes_b(i64, i64)
declare i64 @rg_read_fd_text(i64, i64)
declare i64 @rg_read_file_text(i64)
declare i64 @rg_real(double)
declare i64 @rg_real_int(i64, i64)
declare i64 @rg_real_of_bits(i64)
declare i64 @rg_region_close(i64)
declare i64 @rg_region_open()
declare i64 @rg_remaining_ms()
declare i64 @rg_repr_closure_tag()
declare i64 @rg_repr_ctor_tag()
declare i64 @rg_repr_false()
declare i64 @rg_repr_immortal_bit()
declare i64 @rg_repr_list_tag()
declare i64 @rg_repr_tensor_tag()
declare i64 @rg_repr_text_tag()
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
declare i64 @rg_t_filled(i64, i64, i64)
declare i64 @rg_t_kind(i64)
declare i64 @rg_t_rank(i64)
declare void @rg_t_set_kind(i64, i64)
declare i64 @rg_tag(i64)
declare i64 @rg_text_concat(i64, i64)
declare i64 @rg_timeout_enter(i64)
declare void @rg_timeout_exit()
declare i64 @rg_tuple_new(i64)
declare i64 @rg_u8_from(i64, i64)
declare i64 @rg_u8_from_list(i64)
declare i64 @rg_u8_rank(i64)
declare i64 @rg_value_str(i64)
declare void @rg_vretain(i64)
declare i64 @rg_w1(i64)
declare i64 @rg_w2(i64)
declare i64 @rg_word_at(i64, i64)
declare i64 @rg_word_op(i64, i64, i64)
declare void @rg_word_set(i64, i64, i64)
declare i64 @rg_write_all(i64, i64, i64)
declare i64 @rg_write_bytes_b(i64, i64)
declare i64 @rg_write_fd_all(i64, i64, i64)
declare i64 @rg_write_text_file(i64, i64)

; ── Small helpers ────────────────────────────────────────────

; The truth value of c.
define internal i64 @rg_truth(i1 %c) {
  %t = call i64 @rg_repr_true()
  %f = call i64 @rg_repr_false()
  %r = select i1 %c, i64 %t, i64 %f
  ret i64 %r
}

; 1 when v is a truth value.
define internal i1 @rg_is_truth(i64 %v) {
  %t = call i64 @rg_repr_true()
  %f = call i64 @rg_repr_false()
  %it = icmp eq i64 %v, %t
  %if = icmp eq i64 %v, %f
  %r = or i1 %it, %if
  ret i1 %r
}

define internal i1 @rg_is_list(i64 %v) {
  %k = call i64 @rg_repr_list_tag()
  %r = call i1 @rg_has_tag(i64 %v, i64 %k)
  ret i1 %r
}

define internal i1 @rg_is_text(i64 %v) {
  %k = call i64 @rg_repr_text_tag()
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
  call void @rg_record_count(i64 376)
  br label %drop
spared:
  call void @rg_record_count(i64 384)
  br label %drop
drop:
  %d = call i64 @rg_drop(i64 %v)
  br label %done
done:
  ret i64 0
}

; block free (b): the block b is freed; its parts, given elsewhere, are left alone.
define i64 @rg_block_free(i64 %b) {
  call void @rg_block_release(i64 %b)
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

; values equal (a, b): True when the two values of one type are equal by structure.
define i64 @rg_values_equal(i64 %a, i64 %b) {
  %e = call i1 @rg_equal(i64 %a, i64 %b)
  %r = call i64 @rg_truth(i1 %e)
  ret i64 %r
}

; tensor rank (t, levels): the number of axes of a tensor; a tensor of values (Lists in Lists) has
; as many as the Lists it holds one in another, along their first items, less the levels of Lists
; of its element type (an Int), which are its elements.
define i64 @rg_tensor_rank(i64 %t, i64 %levels) {
entry:
  %isl = call i1 @rg_is_list(i64 %t)
  br i1 %isl, label %walk, label %num
num:
  %r = call i64 @rg_tn_rank(i64 %t)
  %ri = call i64 @rg_int(i64 %r)
  ret i64 %ri
walk:
  %x = phi i64 [ %t, %entry ], [ %e, %down ]
  %d = phi i64 [ 0, %entry ], [ %d1, %down ]
  %l = call i1 @rg_is_list(i64 %x)
  br i1 %l, label %deeper, label %found
deeper:
  %d1 = add i64 %d, 1
  %n = call i64 @rg_llen(i64 %x)
  %has = icmp sgt i64 %n, 0
  br i1 %has, label %down, label %bottom
down:
  %ea = call i64 @rg_list_at(i64 %x, i64 0)
  %e = call i64 @rg_ld(i64 %ea)
  br label %walk
found:
  %lv = call i64 @rg_int_of(i64 %levels)
  %fr = sub i64 %d, %lv
  %fi = call i64 @rg_int(i64 %fr)
  ret i64 %fi
bottom:
  %lb = call i64 @rg_int_of(i64 %levels)
  %br = sub i64 %d1, %lb
  %bi = call i64 @rg_int(i64 %br)
  ret i64 %bi
}

; tensor part (t, k): the size of axis k of a tensor (k an Int); stops when t has no axis k.
define i64 @rg_tensor_part(i64 %t, i64 %kv) {
entry:
  %k = call i64 @rg_int_of(i64 %kv)
  %isl = call i1 @rg_is_list(i64 %t)
  br i1 %isl, label %walk, label %num
num:
  %r = call i64 @rg_tn_rank(i64 %t)
  %in = icmp ult i64 %k, %r
  br i1 %in, label %dim, label %bad
dim:
  %z = call i64 @rg_tn_dim(i64 %t, i64 %k)
  %zi = call i64 @rg_int(i64 %z)
  ret i64 %zi
walk:
  %x = phi i64 [ %t, %entry ], [ %e, %down ]
  %j = phi i64 [ %k, %entry ], [ %j1, %down ]
  %l = call i1 @rg_is_list(i64 %x)
  br i1 %l, label %here, label %bad
here:
  %n = call i64 @rg_llen(i64 %x)
  %at = icmp eq i64 %j, 0
  br i1 %at, label %size, label %deeper
size:
  %ni = call i64 @rg_int(i64 %n)
  ret i64 %ni
deeper:
  %has = icmp sgt i64 %n, 0
  br i1 %has, label %down, label %bad
down:
  %ea = call i64 @rg_list_at(i64 %x, i64 0)
  %e = call i64 @rg_ld(i64 %ea)
  %j1 = sub i64 %j, 1
  br label %walk
bad:
  call void @rg_oob()
  unreachable
}

; tensor sized (ek, sizes): a new numeric tensor of element kind ek, every element 0, one axis for
; each part of the tuple sizes, of the size that Int gives (the sizes of the space of a loop, in the
; order of the place of the new tensor). The loop checked each size before (a count of a range is
; not under 0, a size of an axis read is that of a tensor).
define i64 @rg_tensor_sized(i64 %ek, i64 %sizes) {
entry:
  %rank = call i64 @rg_parts_n(i64 %sizes)
  %bytes = shl i64 %rank, 3
  %room = add i64 %bytes, 8
  %dims = call i64 @rg_alloc(i64 %room)
  br label %walk
walk:
  %i = phi i64 [ 0, %entry ], [ %i1, %put ]
  %end = icmp sge i64 %i, %rank
  br i1 %end, label %made, label %put
put:
  %dv = call i64 @rg_part(i64 %sizes, i64 %i)
  %d = call i64 @rg_int_of(i64 %dv)
  call void @rg_word_set(i64 %dims, i64 %i, i64 %d)
  %i1 = add i64 %i, 1
  br label %walk
made:
  %r = call i64 @rg_ek_make(i64 %ek, i64 %rank, i64 %dims)
  call void @rg_free(i64 %dims)
  ret i64 %r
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
; A numeric tensor is the block of tensor.ll: its elements are 64-bit words (kind 1 Ints, kind 2
; the bits of Reals) or packed (kinds 3, 4 and 5: U8, U16 and U32, bytes.ll). A tensor of values
; is a List of its rows, Lists in Lists as deep as it has axes (the GenTensor of
; docs/etc/gentensor.md, to any rank).
;
; The kind of an element (M's `MElem`) is a number here: 0 u8, 1 i8, 2 u16, 3 i16, 4 u32, 5 i32,
; 6 u64, 7 i64, 8 real, 9 value; one entry for each kind gives its number to the helpers below.
; U8, U16 and U32 tensors are packed; i8, i16, i32, u64 and i64 tensors hold words, each element
; cut to its width; Real tensors the bits of the Reals.
;
; The axes of a read or a write are one tuple (layout's `axes words`): an Int for an axis read at
; one place; for an axis kept, the tuple (letter, from, to), letter -1 when it has none and from
; and to unit when the whole axis is kept. `to` is not in the range. The axes after the last given
; are kept whole. A read of one element gives the element; a read that keeps an axis gives a new
; tensor of the axes kept. A write sets the element, or each element of the region: from the
; elements of a tensor given, in their order, or to one value given.

; The size in bytes, as a power of two, of the elements of numeric tensor t (3: words).
define internal i64 @rg_tn_lg(i64 %t) {
  %k = call i64 @rg_t_kind(i64 %t)
  %pk = icmp uge i64 %k, 3
  %lg0 = sub i64 %k, 3
  %lg = select i1 %pk, i64 %lg0, i64 3
  ret i64 %lg
}

define internal i64 @rg_tn_rank(i64 %t) {
entry:
  %lg = call i64 @rg_tn_lg(i64 %t)
  %pk = icmp ult i64 %lg, 3
  br i1 %pk, label %packed, label %words
packed:
  %r1 = call i64 @rg_u8_rank(i64 %t)
  ret i64 %r1
words:
  %r2 = call i64 @rg_t_rank(i64 %t)
  ret i64 %r2
}

; The size of axis i of numeric tensor t.
define internal i64 @rg_tn_dim(i64 %t, i64 %i) {
entry:
  %lg = call i64 @rg_tn_lg(i64 %t)
  %pk = icmp ult i64 %lg, 3
  br i1 %pk, label %packed, label %words
packed:
  %d = call i64 @rg_t_data(i64 %t)
  %i1 = add i64 %i, 1
  %z1 = call i64 @rg_word_at(i64 %d, i64 %i1)
  ret i64 %z1
words:
  %dd = call i64 @rg_t_dims(i64 %t)
  %z2 = call i64 @rg_word_at(i64 %dd, i64 %i)
  ret i64 %z2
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

; The word of value v as an element of kind ek: an Int cut to its width, the bits of a Real.
define internal i64 @rg_ek_word(i64 %ek, i64 %v) {
entry:
  %isr = icmp eq i64 %ek, 8
  br i1 %isr, label %real, label %int
real:
  %x = call double @rg_num_of(i64 %v)
  %w = bitcast double %x to i64
  ret i64 %w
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
  %isr = icmp eq i64 %ek, 8
  br i1 %isr, label %good, label %int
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

; The value of an element of kind ek held as word w.
define internal i64 @rg_ek_value(i64 %ek, i64 %w) {
entry:
  %isr = icmp eq i64 %ek, 8
  br i1 %isr, label %real, label %int
real:
  %x = bitcast i64 %w to double
  %r = call i64 @rg_real(double %x)
  ret i64 %r
int:
  %f = call i64 @rg_ek_fit(i64 %ek, i64 %w)
  %i = call i64 @rg_box_int(i64 %f)
  ret i64 %i
}

; The value of an element of numeric tensor t held as word w: a Real in a tensor of Reals, else
; an Int.
define internal i64 @rg_tn_value(i64 %t, i64 %w) {
entry:
  %k = call i64 @rg_t_kind(i64 %t)
  %isr = icmp eq i64 %k, 2
  br i1 %isr, label %real, label %int
real:
  %x = bitcast i64 %w to double
  %r = call i64 @rg_real(double %x)
  ret i64 %r
int:
  %i = call i64 @rg_box_int(i64 %w)
  ret i64 %i
}

; The word of value v as an element of numeric tensor t.
define internal i64 @rg_tn_word(i64 %t, i64 %v) {
entry:
  %k = call i64 @rg_t_kind(i64 %t)
  %isr = icmp eq i64 %k, 2
  br i1 %isr, label %real, label %int
real:
  %x = call double @rg_num_of(i64 %v)
  %w = bitcast double %x to i64
  ret i64 %w
int:
  %i = call i64 @rg_int_of(i64 %v)
  ret i64 %i
}

; A new numeric tensor of element kind ek, of rank axes of the sizes at dims, every element 0.
define internal i64 @rg_ek_make(i64 %ek, i64 %rank, i64 %dims) {
entry:
  %small = icmp ult i64 %ek, 6
  %odd = and i64 %ek, 1
  %even = icmp eq i64 %odd, 0
  %packed = and i1 %small, %even
  br i1 %packed, label %pk, label %words
pk:
  %lg = lshr i64 %ek, 1
  %p = call i64 @rg_pk_new(i64 %rank, i64 %dims, i64 0, i64 %lg)
  ret i64 %p
words:
  %t = call i64 @rg_t_filled(i64 %dims, i64 %rank, i64 0)
  %isr = icmp eq i64 %ek, 8
  %kind = select i1 %isr, i64 2, i64 1
  call void @rg_t_set_kind(i64 %t, i64 %kind)
  ret i64 %t
}

; A new numeric tensor that holds its elements as t does, of rank axes of the sizes at dims.
define internal i64 @rg_tn_like(i64 %t, i64 %rank, i64 %dims) {
entry:
  %lg = call i64 @rg_tn_lg(i64 %t)
  %pk = icmp ult i64 %lg, 3
  br i1 %pk, label %packed, label %words
packed:
  %p = call i64 @rg_pk_new(i64 %rank, i64 %dims, i64 0, i64 %lg)
  ret i64 %p
words:
  %w = call i64 @rg_t_filled(i64 %dims, i64 %rank, i64 0)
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

; The region of numeric tensor t laid over r axes (`rg_tn_laid`) that the axes ax name, written at
; reg: r first places, then r counts, then r flags (1: the axis is kept), then r words for the sizes
; of the axes kept (`rg_tn_kept_dims`), then the r sizes it is laid over. Gives the number of axes
; kept.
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
  %dim = call i64 @rg_tn_laid_dim(i64 %t, i64 %ax, i64 %r, i64 %i)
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

; The place among the elements of t (rank r) of element q of the region at reg, in the order of
; the region's elements.
define internal i64 @rg_tn_offset(i64 %t, i64 %reg, i64 %r, i64 %q) {
entry:
  %r8 = shl i64 %r, 3
  %cnt0 = add i64 %reg, %r8
  br label %loop
loop:
  %i = phi i64 [ %r, %entry ], [ %im, %body ]
  %rem = phi i64 [ %q, %entry ], [ %rem1, %body ]
  %off = phi i64 [ 0, %entry ], [ %off1, %body ]
  %stride = phi i64 [ 1, %entry ], [ %stride1, %body ]
  %more = icmp ugt i64 %i, 0
  br i1 %more, label %body, label %done
body:
  %im = sub i64 %i, 1
  %lo = call i64 @rg_word_at(i64 %reg, i64 %im)
  %n = call i64 @rg_word_at(i64 %cnt0, i64 %im)
  %j = urem i64 %rem, %n
  %rem1 = udiv i64 %rem, %n
  %p = add i64 %lo, %j
  %ps = mul i64 %p, %stride
  %off1 = add i64 %off, %ps
  %r32 = shl i64 %r, 5
  %shape0 = add i64 %reg, %r32
  %dim = call i64 @rg_word_at(i64 %shape0, i64 %im)
  %stride1 = mul i64 %stride, %dim
  br label %loop
done:
  ret i64 %off
}

; The rank a region of numeric tensor t at the axes ax is laid over: the rank of t; or, when t has
; one axis and ax gives more, as many as ax gives (FR-COMP-034 point 13): the axes after the first
; are each kept with the size its type declares (the fourth part of an axis kept), and the first is
; what is left, the size of t divided by their product. A tensor that is not whole rows of those
; sizes stops the program; an axis after the first with no size declared leaves the rank of t.
@rg_msg_rows = private constant [112 x i8] c"a tensor read by rows: it needs rows of the sizes its type declares, or one dimension that is a multiple of them"
define internal i64 @rg_tn_laid(i64 %t, i64 %ax) {
entry:
  %r = call i64 @rg_tn_rank(i64 %t)
  %na = call i64 @rg_parts_n(i64 %ax)
  %one = icmp eq i64 %r, 1
  %more = icmp ugt i64 %na, 1
  %flat = and i1 %one, %more
  br i1 %flat, label %rows, label %own
own:
  ret i64 %r
rows:
  %p = call i64 @rg_tn_row_size(i64 %ax, i64 %na)
  %none = icmp eq i64 %p, 0
  br i1 %none, label %own, label %check
check:
  %n = call i64 @rg_tn_dim(i64 %t, i64 0)
  %left = urem i64 %n, %p
  %whole = icmp eq i64 %left, 0
  br i1 %whole, label %laid, label %bad
laid:
  ret i64 %na
bad:
  call void @rg_fatal(ptr @rg_msg_rows, i64 112)
  unreachable
}

; The product of the sizes declared for the axes after the first of the n axes ax; 0 when one of
; them is no axis kept with a size.
define internal i64 @rg_tn_row_size(i64 %ax, i64 %n) {
entry:
  br label %loop
loop:
  %i = phi i64 [ 1, %entry ], [ %i1, %ok ]
  %p = phi i64 [ 1, %entry ], [ %p1, %ok ]
  %more = icmp ult i64 %i, %n
  br i1 %more, label %body, label %done
body:
  %a = call i64 @rg_part(i64 %ax, i64 %i)
  %isk = call i1 @rg_is_tuple(i64 %a)
  br i1 %isk, label %kept, label %none
kept:
  %np = call i64 @rg_parts_n(i64 %a)
  %four = icmp eq i64 %np, 4
  br i1 %four, label %sized, label %none
sized:
  %zv = call i64 @rg_part(i64 %a, i64 3)
  %z = call i64 @rg_int_of(i64 %zv)
  %pos = icmp sgt i64 %z, 0
  br i1 %pos, label %ok, label %none
ok:
  %p1 = mul i64 %p, %z
  %i1 = add i64 %i, 1
  br label %loop
done:
  ret i64 %p
none:
  ret i64 0
}

; The size of axis i of numeric tensor t laid over r axes at the axes ax: its own; for a tensor of
; one axis laid over more, the size declared for an axis after the first, and for the first the
; size of t divided by the product of those.
define internal i64 @rg_tn_laid_dim(i64 %t, i64 %ax, i64 %r, i64 %i) {
entry:
  %own = call i64 @rg_tn_rank(i64 %t)
  %same = icmp eq i64 %own, %r
  br i1 %same, label %mine, label %rows
mine:
  %d = call i64 @rg_tn_dim(i64 %t, i64 %i)
  ret i64 %d
rows:
  %first = icmp eq i64 %i, 0
  br i1 %first, label %lead, label %row
lead:
  %n = call i64 @rg_tn_dim(i64 %t, i64 0)
  %p = call i64 @rg_tn_row_size(i64 %ax, i64 %r)
  %q = udiv i64 %n, %p
  ret i64 %q
row:
  %a = call i64 @rg_part(i64 %ax, i64 %i)
  %zv = call i64 @rg_part(i64 %a, i64 3)
  %z = call i64 @rg_int_of(i64 %zv)
  ret i64 %z
}

; A read of numeric tensor t at the axes ax, for element kind ek.
define internal i64 @rg_tn_get(i64 %ek, i64 %t, i64 %ax) {
entry:
  %r = call i64 @rg_tn_laid(i64 %t, i64 %ax)
  %lg = call i64 @rg_tn_lg(i64 %t)
  %src = call i64 @rg_fuse_data(i64 %t, i64 %lg)
  %r1 = add i64 %r, 1
  %bytes = mul i64 %r1, 40
  %reg = call i64 @rg_alloc(i64 %bytes)
  %nk = call i64 @rg_tn_region(i64 %t, i64 %ax, i64 %reg, i64 %r)
  %one = icmp eq i64 %nk, 0
  br i1 %one, label %elem, label %sub
elem:
  %off = call i64 @rg_tn_offset(i64 %t, i64 %reg, i64 %r, i64 0)
  %ew = call i64 @rg_fuse_get(i64 %src, i64 %off, i64 %lg)
  call void @rg_free(i64 %reg)
  %ev = call i64 @rg_ek_value(i64 %ek, i64 %ew)
  ret i64 %ev
sub:
  %r24 = mul i64 %r, 24
  %dims = add i64 %reg, %r24
  call void @rg_tn_kept_dims(i64 %reg, i64 %r, i64 %dims)
  %res = call i64 @rg_tn_like(i64 %t, i64 %nk, i64 %dims)
  %dst = call i64 @rg_fuse_data(i64 %res, i64 %lg)
  %total = call i64 @rg_tn_total(i64 %reg, i64 %r)
  br label %loop
loop:
  %q = phi i64 [ 0, %sub ], [ %q1, %body ]
  %more = icmp ult i64 %q, %total
  br i1 %more, label %body, label %done
body:
  %o = call i64 @rg_tn_offset(i64 %t, i64 %reg, i64 %r, i64 %q)
  %w = call i64 @rg_fuse_get(i64 %src, i64 %o, i64 %lg)
  call void @rg_fuse_put(i64 %dst, i64 %q, i64 %lg, i64 %w)
  %q1 = add i64 %q, 1
  br label %loop
done:
  call void @rg_free(i64 %reg)
  ret i64 %res
}

; A write into numeric tensor t (in place) at the axes ax of v, for element kind ek.
define internal void @rg_tn_set(i64 %ek, i64 %t, i64 %ax, i64 %v) {
entry:
  %r = call i64 @rg_tn_laid(i64 %t, i64 %ax)
  %lg = call i64 @rg_tn_lg(i64 %t)
  %dst = call i64 @rg_fuse_data(i64 %t, i64 %lg)
  %r1 = add i64 %r, 1
  %bytes = mul i64 %r1, 40
  %reg = call i64 @rg_alloc(i64 %bytes)
  %nk = call i64 @rg_tn_region(i64 %t, i64 %ax, i64 %reg, i64 %r)
  %total = call i64 @rg_tn_total(i64 %reg, i64 %r)
  %vt = call i1 @rg_is_tensor(i64 %v)
  br i1 %vt, label %from, label %one
one:
  %w1 = call i64 @rg_ek_put(i64 %ek, i64 %v)
  br label %oloop
oloop:
  %q = phi i64 [ 0, %one ], [ %q1, %obody ]
  %omore = icmp ult i64 %q, %total
  br i1 %omore, label %obody, label %done
obody:
  %o = call i64 @rg_tn_offset(i64 %t, i64 %reg, i64 %r, i64 %q)
  call void @rg_fuse_put(i64 %dst, i64 %o, i64 %lg, i64 %w1)
  %q1 = add i64 %q, 1
  br label %oloop
from:
  %vlg = call i64 @rg_tn_lg(i64 %v)
  %vd = call i64 @rg_fuse_data(i64 %v, i64 %vlg)
  %vn = call i64 @rg_fuse_len(i64 %v, i64 %vlg)
  %isr = icmp eq i64 %ek, 8
  br label %floop
floop:
  %p = phi i64 [ 0, %from ], [ %p1, %fput ]
  %fmore = icmp ult i64 %p, %total
  br i1 %fmore, label %fbody, label %done
fbody:
  %in = icmp ult i64 %p, %vn
  br i1 %in, label %fget, label %bad
fget:
  %w0 = call i64 @rg_fuse_get(i64 %vd, i64 %p, i64 %vlg)
  %wf = call i64 @rg_ek_fit(i64 %ek, i64 %w0)
  %w = select i1 %isr, i64 %w0, i64 %wf
  br label %fput
fput:
  %fo = call i64 @rg_tn_offset(i64 %t, i64 %reg, i64 %r, i64 %p)
  call void @rg_fuse_put(i64 %dst, i64 %fo, i64 %lg, i64 %w)
  %p1 = add i64 %p, 1
  br label %floop
done:
  call void @rg_free(i64 %reg)
  ret void
bad:
  call void @rg_oob()
  unreachable
}

; The next leaf of a tensor of values made: item *pos of tuple items when items is not 0 and has
; it, else fill; with a holder of its own.
define internal i64 @rg_vt_leaf(i64 %items, ptr %pos, i64 %fill, i64 %way) {
entry:
  %has = icmp ne i64 %items, 0
  br i1 %has, label %item, label %f
item:
  %k = load i64, ptr %pos, align 8
  %k1 = add i64 %k, 1
  store i64 %k1, ptr %pos, align 8
  %n = call i64 @rg_parts_n(i64 %items)
  %in = icmp ult i64 %k, %n
  br i1 %in, label %got, label %f
got:
  %v = call i64 @rg_part(i64 %items, i64 %k)
  %c = call i64 @rg_clone(i64 %v)
  ret i64 %c
f:
  %fc = call i64 @rg_value_copied(i64 %fill, i64 %way)
  ret i64 %fc
}

; A tensor of values from axis d on: Lists of the sizes at dims (rank r), the leaves from items.
define internal i64 @rg_vt_make(i64 %dims, i64 %r, i64 %d, i64 %items, ptr %pos, i64 %fill, i64 %way) {
entry:
  %n0 = call i64 @rg_word_at(i64 %dims, i64 %d)
  %neg = icmp slt i64 %n0, 0
  %n = select i1 %neg, i64 0, i64 %n0
  %l = call i64 @rg_list_alloc(i64 %n, i64 %n)
  %d1 = add i64 %d, 1
  %leaf = icmp uge i64 %d1, %r
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %put ]
  %more = icmp ult i64 %i, %n
  br i1 %more, label %body, label %done
body:
  br i1 %leaf, label %mkleaf, label %mksub
mkleaf:
  %e = call i64 @rg_vt_leaf(i64 %items, ptr %pos, i64 %fill, i64 %way)
  br label %put
mksub:
  %s = call i64 @rg_vt_make(i64 %dims, i64 %r, i64 %d1, i64 %items, ptr %pos, i64 %fill, i64 %way)
  br label %put
put:
  %x = phi i64 [ %e, %mkleaf ], [ %s, %mksub ]
  %a = call i64 @rg_list_at(i64 %l, i64 %i)
  call void @rg_st(i64 %a, i64 %x)
  %i1 = add i64 %i, 1
  br label %loop
done:
  ret i64 %l
}

; A read of tensor of values x (a List at axis i) at the axes ax from axis i on.
define internal i64 @rg_vt_get(i64 %x, i64 %ax, i64 %i) {
entry:
  %lop = alloca i64, align 8
  %hip = alloca i64, align 8
  %na = call i64 @rg_parts_n(i64 %ax)
  %end = icmp uge i64 %i, %na
  br i1 %end, label %whole, label %axis
whole:
  %c = call i64 @rg_clone(i64 %x)
  ret i64 %c
axis:
  %isl = call i1 @rg_is_list(i64 %x)
  br i1 %isl, label %list, label %bad
list:
  %a = call i64 @rg_part(i64 %ax, i64 %i)
  %len = call i64 @rg_llen(i64 %x)
  %i1 = add i64 %i, 1
  %kept = call i1 @rg_is_tuple(i64 %a)
  br i1 %kept, label %range, label %index
index:
  %k = call i64 @rg_index_of(i64 %a)
  %ok = icmp ult i64 %k, %len
  br i1 %ok, label %at, label %bad
at:
  %ea = call i64 @rg_list_at(i64 %x, i64 %k)
  %e = call i64 @rg_ld(i64 %ea)
  %r = call i64 @rg_vt_get(i64 %e, i64 %ax, i64 %i1)
  ret i64 %r
range:
  call void @rg_axis_range(i64 %a, i64 %len, ptr %lop, ptr %hip)
  %lo = load i64, ptr %lop, align 8
  %hi = load i64, ptr %hip, align 8
  %n = sub i64 %hi, %lo
  %out = call i64 @rg_list_alloc(i64 %n, i64 %n)
  br label %loop
loop:
  %j = phi i64 [ 0, %range ], [ %j1, %body ]
  %more = icmp ult i64 %j, %n
  br i1 %more, label %body, label %done
body:
  %src = add i64 %lo, %j
  %sa = call i64 @rg_list_at(i64 %x, i64 %src)
  %sv = call i64 @rg_ld(i64 %sa)
  %sub = call i64 @rg_vt_get(i64 %sv, i64 %ax, i64 %i1)
  %da = call i64 @rg_list_at(i64 %out, i64 %j)
  call void @rg_st(i64 %da, i64 %sub)
  %j1 = add i64 %j, 1
  br label %loop
done:
  ret i64 %out
bad:
  call void @rg_oob()
  unreachable
}

; Item k of List x: set to v (a new holder) at the last axis, the old item let go; deeper, the
; axes from i1 on set in it.
define internal void @rg_vt_put(i64 %x, i64 %k, i64 %ax, i64 %i1, i1 %last, i64 %v) {
entry:
  %ea = call i64 @rg_list_at(i64 %x, i64 %k)
  br i1 %last, label %here, label %deeper
here:
  %old = call i64 @rg_ld(i64 %ea)
  %c = call i64 @rg_clone(i64 %v)
  call void @rg_st(i64 %ea, i64 %c)
  %d = call i64 @rg_drop(i64 %old)
  ret void
deeper:
  %e = call i64 @rg_ld(i64 %ea)
  call void @rg_vt_set(i64 %e, i64 %ax, i64 %i1, i64 %v)
  ret void
}

; A write into tensor of values x (a List at axis i, in place) at the axes ax from axis i on;
; with an axis kept, a List v gives its items one to each place, any other v goes to every place.
define internal void @rg_vt_set(i64 %x, i64 %ax, i64 %i, i64 %v) {
entry:
  %lop = alloca i64, align 8
  %hip = alloca i64, align 8
  %isl = call i1 @rg_is_list(i64 %x)
  br i1 %isl, label %list, label %bad
list:
  %na = call i64 @rg_parts_n(i64 %ax)
  %len = call i64 @rg_llen(i64 %x)
  %i1 = add i64 %i, 1
  %last = icmp uge i64 %i1, %na
  %a = call i64 @rg_part(i64 %ax, i64 %i)
  %kept = call i1 @rg_is_tuple(i64 %a)
  br i1 %kept, label %range, label %index
index:
  %k = call i64 @rg_index_of(i64 %a)
  %ok = icmp ult i64 %k, %len
  br i1 %ok, label %one, label %bad
one:
  call void @rg_vt_put(i64 %x, i64 %k, i64 %ax, i64 %i1, i1 %last, i64 %v)
  ret void
range:
  call void @rg_axis_range(i64 %a, i64 %len, ptr %lop, ptr %hip)
  %lo = load i64, ptr %lop, align 8
  %hi = load i64, ptr %hip, align 8
  %n = sub i64 %hi, %lo
  %vl = call i1 @rg_is_list(i64 %v)
  br label %loop
loop:
  %j = phi i64 [ 0, %range ], [ %j1, %put ]
  %more = icmp ult i64 %j, %n
  br i1 %more, label %body, label %done
body:
  br i1 %vl, label %item, label %put
item:
  %vn = call i64 @rg_llen(i64 %v)
  %vin = icmp ult i64 %j, %vn
  br i1 %vin, label %iget, label %bad
iget:
  %ia = call i64 @rg_list_at(i64 %v, i64 %j)
  %iv = call i64 @rg_ld(i64 %ia)
  br label %put
put:
  %sv = phi i64 [ %v, %body ], [ %iv, %iget ]
  %at = add i64 %lo, %j
  call void @rg_vt_put(i64 %x, i64 %at, i64 %ax, i64 %i1, i1 %last, i64 %sv)
  %j1 = add i64 %j, 1
  br label %loop
done:
  ret void
bad:
  call void @rg_oob()
  unreachable
}

; A tensor of element kind ek of the sizes in tuple sizes (Ints): the leaves from tuple items
; (0: none) in their order, the rest fill.
define internal i64 @rg_tn_made(i64 %ek, i64 %sizes, i64 %items, i64 %fill) {
  %r = call i64 @rg_tn_built(i64 %ek, i64 %sizes, i64 %items, i64 %fill, i64 0)
  ret i64 %r
}

; The same, an element of values given the fill copied as way says (`value_copied`), each its own.
define internal i64 @rg_tn_built(i64 %ek, i64 %sizes, i64 %items, i64 %fill, i64 %way) {
entry:
  %pos = alloca i64, align 8
  store i64 0, ptr %pos, align 8
  %r = call i64 @rg_parts_n(i64 %sizes)
  %r1 = add i64 %r, 1
  %bytes = shl i64 %r1, 3
  %dims = call i64 @rg_alloc(i64 %bytes)
  br label %dl
dl:
  %i = phi i64 [ 0, %entry ], [ %i1, %db ]
  %dmore = icmp ult i64 %i, %r
  br i1 %dmore, label %db, label %made
db:
  %zv = call i64 @rg_part(i64 %sizes, i64 %i)
  %z = call i64 @rg_int_of(i64 %zv)
  %zneg = icmp slt i64 %z, 0
  %z1 = select i1 %zneg, i64 0, i64 %z
  call void @rg_word_set(i64 %dims, i64 %i, i64 %z1)
  %i1 = add i64 %i, 1
  br label %dl
made:
  %isv = icmp eq i64 %ek, 9
  br i1 %isv, label %vals, label %num
vals:
  %scalar = icmp eq i64 %r, 0
  br i1 %scalar, label %vleaf, label %vlist
vleaf:
  %lf = call i64 @rg_vt_leaf(i64 %items, ptr %pos, i64 %fill, i64 %way)
  br label %out
vlist:
  %vl = call i64 @rg_vt_make(i64 %dims, i64 %r, i64 0, i64 %items, ptr %pos, i64 %fill, i64 %way)
  br label %out
num:
  %t = call i64 @rg_ek_make(i64 %ek, i64 %r, i64 %dims)
  %lg = call i64 @rg_tn_lg(i64 %t)
  %d = call i64 @rg_fuse_data(i64 %t, i64 %lg)
  %n = call i64 @rg_fuse_len(i64 %t, i64 %lg)
  %fw = call i64 @rg_ek_put(i64 %ek, i64 %fill)
  %hasi = icmp ne i64 %items, 0
  br i1 %hasi, label %cnt, label %el
cnt:
  %np = call i64 @rg_parts_n(i64 %items)
  br label %el
el:
  %ni = phi i64 [ 0, %num ], [ %np, %cnt ]
  br label %eloop
eloop:
  %q = phi i64 [ 0, %el ], [ %q1, %eput ]
  %emore = icmp ult i64 %q, %n
  br i1 %emore, label %ebody, label %edone
ebody:
  %fromi = icmp ult i64 %q, %ni
  br i1 %fromi, label %eitem, label %eput
eitem:
  %iv = call i64 @rg_part(i64 %items, i64 %q)
  %iw = call i64 @rg_ek_put(i64 %ek, i64 %iv)
  br label %eput
eput:
  %w = phi i64 [ %fw, %ebody ], [ %iw, %eitem ]
  call void @rg_fuse_put(i64 %d, i64 %q, i64 %lg, i64 %w)
  %q1 = add i64 %q, 1
  br label %eloop
edone:
  br label %out
out:
  %res = phi i64 [ %lf, %vleaf ], [ %vl, %vlist ], [ %t, %edone ]
  call void @rg_free(i64 %dims)
  ret i64 %res
}

; ── Regions of tensors (16 R16) ──
; A region is a tuple the layout reads in place (`region made words`, `region address`): 0 the
; tensor, with a holder of its own; 1 the number n of its axes, the rank of the tensor; 2 the count
; of its places, a product of the counts of the axes gone along; 3 the place of its first element,
; in elements; 4 the kind of its elements; then for each axis a, at 5 + 4a, its way (0 gone along,
; 1 given whole, 2 fixed), its first place, its count and the elements between two of its places;
; each an Int. A tensor of values has no places of elements: its distances and its first place are
; 0, and it is read by the axes of a place. A place is the number of a place gone along, the last
; axis fastest.

; region new (ek, t, codes): the region of tensor t of element kind ek that codes give, a tuple of
; the way of each axis written and its parts: its first place and its count (gone along, given
; whole) or its index (fixed). With no axis written every axis is gone along; else the axes after
; those written are given whole. A range outside its axis, an index outside it or more axes than t
; has stop the run, once, here.
define i64 @rg_region_new(i64 %ek, i64 %t, i64 %codes) {
entry:
  %zero = call i64 @rg_int(i64 0)
  %rv = call i64 @rg_tensor_rank(i64 %t, i64 %zero)
  %n = call i64 @rg_int_of(i64 %rv)
  %na = call i64 @rg_parts_n(i64 %codes)
  %none = icmp eq i64 %na, 0
  %rest = select i1 %none, i64 0, i64 1
  %isl = call i1 @rg_is_list(i64 %t)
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
  %av = call i64 @rg_int(i64 %a)
  %zv = call i64 @rg_tensor_part(i64 %t, i64 %av)
  %z = call i64 @rg_int_of(i64 %zv)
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
  %d = select i1 %isl, i64 0, i64 %step
  %dv = call i64 @rg_int(i64 %d)
  call void @rg_word_set(i64 %b, i64 %b3, i64 %dv)
  %step1 = mul i64 %step, %zk
  %gone = icmp eq i64 %wk, 0
  %pk = mul i64 %places, %ck
  %places1 = select i1 %gone, i64 %pk, i64 %places
  %fd = mul i64 %fk, %d
  %base1 = add i64 %base, %fd
  br label %back
made:
  %tv = call i64 @rg_clone(i64 %t)
  call void @rg_word_set(i64 %b, i64 0, i64 %tv)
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
define i64 @rg_region_write(i64 %r, i64 %c, i64 %v) {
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

; region like (ek, r): a new tensor of zeros of element kind ek, its axes the counts of the axes
; region r goes along (the tensor a map writes its results into, `MadeAlong`).
define i64 @rg_region_like(i64 %ek, i64 %r) {
  %g = alloca i64, align 8
  %sizes = call i64 @rg_region_sizes(i64 %r, i64 0, ptr %g)
  %zero = call i64 @rg_int(i64 0)
  %t = call i64 @rg_tn_made(i64 %ek, i64 %sizes, i64 0, i64 %zero)
  %d = call i64 @rg_drop(i64 %sizes)
  ret i64 %t
}

; region stacked (ek, r, ys): a new tensor of element kind ek of the results of a map at the places
; of region r, List ys of one result for each place in order, each a tensor of the sizes of the
; first: its axes those r goes along, then those of a result; its elements the leaves of the results
; in order (`rg_result_leaves`). Results of other sizes stop the run. ys is left as it was.
define i64 @rg_region_stacked(i64 %ek, i64 %r, i64 %ys) {
entry:
  %g = alloca i64, align 8
  %pos = alloca i64, align 8
  %np = call i64 @rg_llen(i64 %ys)
  %pv = call i64 @rg_part(i64 %r, i64 2)
  %places = call i64 @rg_int_of(i64 %pv)
  %same = icmp eq i64 %np, %places
  br i1 %same, label %some, label %bad
some:
  %any = icmp ugt i64 %np, 0
  br i1 %any, label %first, label %ranked
first:
  %fa = call i64 @rg_list_at(i64 %ys, i64 0)
  %y0 = call i64 @rg_ld(i64 %fa)
  %zero = call i64 @rg_int(i64 0)
  %frv = call i64 @rg_tensor_rank(i64 %y0, i64 %zero)
  %fr0 = call i64 @rg_int_of(i64 %frv)
  br label %ranked
ranked:
  %fr = phi i64 [ 0, %some ], [ %fr0, %first ]
  %sizes = call i64 @rg_region_sizes(i64 %r, i64 %fr, ptr %g)
  %gone = load i64, ptr %g, align 8
  %sb = call i64 @rg_parts_at(i64 %sizes)
  br label %floop
floop:
  %e = phi i64 [ 0, %ranked ], [ %e1, %fbody ]
  %each = phi i64 [ 1, %ranked ], [ %each1, %fbody ]
  %fmore = icmp ult i64 %e, %fr
  br i1 %fmore, label %fbody, label %sized
fbody:
  %ya = call i64 @rg_list_at(i64 %ys, i64 0)
  %y = call i64 @rg_ld(i64 %ya)
  %z = call i64 @rg_result_size(i64 %y, i64 %e)
  %zv = call i64 @rg_int(i64 %z)
  %zat = add i64 %gone, %e
  call void @rg_word_set(i64 %sb, i64 %zat, i64 %zv)
  %each1 = mul i64 %each, %z
  %e1 = add i64 %e, 1
  br label %floop
sized:
  %leaves = mul i64 %np, %each
  %items = call i64 @rg_tuple_new(i64 %leaves)
  %ib = call i64 @rg_parts_at(i64 %items)
  store i64 0, ptr %pos, align 8
  br label %iloop
iloop:
  %q = phi i64 [ 0, %sized ], [ %q1, %inext ]
  %imore = icmp ult i64 %q, %np
  br i1 %imore, label %ibody, label %filled
ibody:
  %qa = call i64 @rg_list_at(i64 %ys, i64 %q)
  %yq = call i64 @rg_ld(i64 %qa)
  %before = load i64, ptr %pos, align 8
  call void @rg_result_leaves(i64 %yq, i64 %fr, i64 %ib, ptr %pos, i64 %leaves)
  %after = load i64, ptr %pos, align 8
  %got = sub i64 %after, %before
  %whole = icmp eq i64 %got, %each
  br i1 %whole, label %inext, label %bad
inext:
  %q1 = add i64 %q, 1
  br label %iloop
filled:
  %fill = call i64 @rg_int(i64 0)
  %t = call i64 @rg_tn_made(i64 %ek, i64 %sizes, i64 %items, i64 %fill)
  %d1 = call i64 @rg_drop(i64 %items)
  %d2 = call i64 @rg_drop(i64 %sizes)
  ret i64 %t
bad:
  call void @rg_oob()
  unreachable
}

; The size of axis i of result y of a map.
define internal i64 @rg_result_size(i64 %y, i64 %i) {
entry:
  %iv = call i64 @rg_int(i64 %i)
  %zv = call i64 @rg_tensor_part(i64 %y, i64 %iv)
  %z = call i64 @rg_int_of(i64 %zv)
  ret i64 %z
}

; The leaves of result y of a map of fr axes, written into the parts at b from place pos on, each
; with a holder of its own: y itself when fr is 0; else the leaves of each item of a tensor of values
; in order, or each element of a numeric tensor in order, its rank fr.
define internal void @rg_result_leaves(i64 %y, i64 %fr, i64 %b, ptr %pos, i64 %cap) {
entry:
  %leaf = icmp eq i64 %fr, 0
  br i1 %leaf, label %one, label %many
one:
  %at = load i64, ptr %pos, align 8
  %room = icmp ult i64 %at, %cap
  br i1 %room, label %put, label %bad
put:
  %c = call i64 @rg_clone(i64 %y)
  call void @rg_word_set(i64 %b, i64 %at, i64 %c)
  %at1 = add i64 %at, 1
  store i64 %at1, ptr %pos, align 8
  ret void
many:
  %isl = call i1 @rg_is_list(i64 %y)
  br i1 %isl, label %vals, label %num
vals:
  %len = call i64 @rg_llen(i64 %y)
  %fr1 = sub i64 %fr, 1
  br label %vloop
vloop:
  %k = phi i64 [ 0, %vals ], [ %k1, %vbody ]
  %vmore = icmp ult i64 %k, %len
  br i1 %vmore, label %vbody, label %vdone
vbody:
  %ia = call i64 @rg_list_at(i64 %y, i64 %k)
  %it = call i64 @rg_ld(i64 %ia)
  call void @rg_result_leaves(i64 %it, i64 %fr1, i64 %b, ptr %pos, i64 %cap)
  %k1 = add i64 %k, 1
  br label %vloop
vdone:
  ret void
num:
  %r = call i64 @rg_tn_rank(i64 %y)
  %same = icmp eq i64 %r, %fr
  br i1 %same, label %elems, label %bad
elems:
  %lg = call i64 @rg_tn_lg(i64 %y)
  %src = call i64 @rg_fuse_data(i64 %y, i64 %lg)
  %ne = call i64 @rg_fuse_len(i64 %y, i64 %lg)
  br label %nloop
nloop:
  %e = phi i64 [ 0, %elems ], [ %e1, %nput ]
  %nmore = icmp ult i64 %e, %ne
  br i1 %nmore, label %nbody, label %ndone
nbody:
  %nat = load i64, ptr %pos, align 8
  %nroom = icmp ult i64 %nat, %cap
  br i1 %nroom, label %nput, label %bad
nput:
  %w = call i64 @rg_fuse_get(i64 %src, i64 %e, i64 %lg)
  %v = call i64 @rg_tn_value(i64 %y, i64 %w)
  call void @rg_word_set(i64 %b, i64 %nat, i64 %v)
  %nat1 = add i64 %nat, 1
  store i64 %nat1, ptr %pos, align 8
  %e1 = add i64 %e, 1
  br label %nloop
ndone:
  ret void
bad:
  call void @rg_oob()
  unreachable
}

; The read of tensor t at the axes ax, where the region lies: of a tensor of values or of a
; numeric one.
define internal i64 @rg_tensor_read(i64 %ek, i64 %t, i64 %ax) {
entry:
  %isl = call i1 @rg_is_list(i64 %t)
  br i1 %isl, label %vals, label %num
vals:
  %v = call i64 @rg_vt_get(i64 %t, i64 %ax, i64 0)
  ret i64 %v
num:
  %n = call i64 @rg_tn_get(i64 %ek, i64 %t, i64 %ax)
  ret i64 %n
}

; The write into tensor t at the axes ax of v, in place (t and v borrowed); gives unit, the value
; of the statement that writes (`t_(i) = v`).
define internal i64 @rg_tensor_write(i64 %ek, i64 %t, i64 %ax, i64 %v) {
entry:
  %isl = call i1 @rg_is_list(i64 %t)
  br i1 %isl, label %vals, label %num
vals:
  %na = call i64 @rg_parts_n(i64 %ax)
  %some = icmp ugt i64 %na, 0
  br i1 %some, label %vset, label %done
vset:
  call void @rg_vt_set(i64 %t, i64 %ax, i64 0, i64 %v)
  br label %done
num:
  call void @rg_tn_set(i64 %ek, i64 %t, i64 %ax, i64 %v)
  br label %done
done:
  ret i64 0
}

; A value at the width of element kind ek: an Int cut, an Int or a Real as a Real, any value of a
; tensor of values as it is.
define internal i64 @rg_at_width(i64 %ek, i64 %v) {
entry:
  %isv = icmp eq i64 %ek, 9
  br i1 %isv, label %same, label %num
same:
  %c = call i64 @rg_clone(i64 %v)
  ret i64 %c
num:
  %isr = icmp eq i64 %ek, 8
  br i1 %isr, label %real, label %int
real:
  %x = call double @rg_num_of(i64 %v)
  %r = call i64 @rg_real(double %x)
  ret i64 %r
int:
  %raw = call i64 @rg_int_of(i64 %v)
  %f = call i64 @rg_ek_fit(i64 %ek, i64 %raw)
  %i = call i64 @rg_box_int(i64 %f)
  ret i64 %i
}

; ── Operators ────────────────────────────────────────────────
; As the operators of the old runtime: on two Ints the 64-bit operation (`/` and `%` by 0 give 0; `%` by -1
; gives 0; a shift or rotation counts modulo 64, `shr` is logical); on numbers with a Real the
; operation of Reals (`%` the remainder of the division cut to an integer); on truth values
; `and`, `or` and `xor` of truths; on a numeric tensor the operation on each element (tensor.ll's
; `rg_elementwise`, with a tensor or a number); `+` joins two texts or two lists. Any other pair
; stops the run. The operation is a number (tensor.ll's `rg_word_op`): 0 +, 1 -, 2 *, 3 /, 4 %,
; 11 and, 12 or, 13 xor, 17 shl, 18 shr, 19 rotr, 20 rotl, 21 mulhi, 22 clmul, 23 clmulhi.

define internal void @rg_op_wrong() noreturn {
  call void @rg_fatal(ptr @rg_msg_optype, i64 32)
  unreachable
}

; The operation op on a and b (both borrowed), numbers or a numeric tensor first.
define internal i64 @rg_op2(i64 %op, i64 %a, i64 %b) {
entry:
  %k = call i64 @rg_num_kind2(i64 %a, i64 %b)
  switch i64 %k, label %other [ i64 1, label %ints
                                i64 2, label %reals ]
ints:
  %x = call i64 @rg_int_of(i64 %a)
  %y = call i64 @rg_int_of(i64 %b)
  %w = call i64 @rg_word_op(i64 %op, i64 %x, i64 %y)
  %r = call i64 @rg_box_int(i64 %w)
  ret i64 %r
reals:
  %fx = call double @rg_num_of(i64 %a)
  %fy = call double @rg_num_of(i64 %b)
  switch i64 %op, label %wrong [ i64 0, label %fadd
                                 i64 1, label %fsub
                                 i64 2, label %fmul
                                 i64 3, label %fdiv
                                 i64 4, label %frem ]
fadd:
  %f0 = fadd double %fx, %fy
  br label %freal
fsub:
  %f1 = fsub double %fx, %fy
  br label %freal
fmul:
  %f2 = fmul double %fx, %fy
  br label %freal
fdiv:
  %f3 = fdiv double %fx, %fy
  br label %freal
frem:
  %fq = fdiv double %fx, %fy
  %fqt = call double @llvm.trunc.f64(double %fq)
  %fqy = fmul double %fqt, %fy
  %f4 = fsub double %fx, %fqy
  br label %freal
freal:
  %f = phi double [ %f0, %fadd ], [ %f1, %fsub ], [ %f2, %fmul ], [ %f3, %fdiv ], [ %f4, %frem ]
  %rf = call i64 @rg_real(double %f)
  ret i64 %rf
other:
  %ta = call i1 @rg_is_tensor(i64 %a)
  br i1 %ta, label %tensor, label %wrong
tensor:
  %kind = call i64 @rg_t_kind(i64 %a)
  %isr = icmp eq i64 %kind, 2
  %low = icmp ult i64 %op, 4
  %rop = and i1 %isr, %low
  %op100 = add i64 %op, 100
  %eop = select i1 %rop, i64 %op100, i64 %op
  %slots = alloca [3 x i64], align 8
  %s0 = getelementptr inbounds [3 x i64], ptr %slots, i64 0, i64 0
  store i64 %a, ptr %s0, align 8
  %s1 = getelementptr inbounds [3 x i64], ptr %slots, i64 0, i64 1
  store i64 %b, ptr %s1, align 8
  %opw = call i64 @rg_int(i64 %eop)
  %s2 = getelementptr inbounds [3 x i64], ptr %slots, i64 0, i64 2
  store i64 %opw, ptr %s2, align 8
  %sa = ptrtoint ptr %slots to i64
  %t = call i64 @rg_elementwise(i64 %sa, i64 3)
  ret i64 %t
wrong:
  call void @rg_op_wrong()
  unreachable
}

; and, or, xor: of truths, else as rg_op2.
define internal i64 @rg_logic(i64 %op, i64 %a, i64 %b) {
entry:
  %ta = call i1 @rg_is_truth(i64 %a)
  %tb = call i1 @rg_is_truth(i64 %b)
  %both = and i1 %ta, %tb
  br i1 %both, label %truth, label %words
truth:
  %t = call i64 @rg_repr_true()
  %x = icmp eq i64 %a, %t
  %y = icmp eq i64 %b, %t
  %and = and i1 %x, %y
  %or = or i1 %x, %y
  %xor = xor i1 %x, %y
  %isand = icmp eq i64 %op, 11
  %isor = icmp eq i64 %op, 12
  %c0 = select i1 %isor, i1 %or, i1 %xor
  %c = select i1 %isand, i1 %and, i1 %c0
  %r = call i64 @rg_truth(i1 %c)
  ret i64 %r
words:
  %w = call i64 @rg_op2(i64 %op, i64 %a, i64 %b)
  ret i64 %w
}

; The order of a and b for the comparison pred (0 >, 1 <, 2 >=, 3 <=): Reals as Reals (a NaN is
; in no order), anything else by `rg_compare`.
define internal i64 @rg_order(i64 %pred, i64 %a, i64 %b) {
entry:
  %k = call i64 @rg_num_kind2(i64 %a, i64 %b)
  %isr = icmp eq i64 %k, 2
  br i1 %isr, label %reals, label %any
reals:
  %x = call double @rg_num_of(i64 %a)
  %y = call double @rg_num_of(i64 %b)
  %gt = fcmp ogt double %x, %y
  %lt = fcmp olt double %x, %y
  %ge = fcmp oge double %x, %y
  %le = fcmp ole double %x, %y
  br label %pick
any:
  %c = call i64 @rg_compare(i64 %a, i64 %b)
  %cgt = icmp sgt i64 %c, 0
  %clt = icmp slt i64 %c, 0
  %cge = icmp sge i64 %c, 0
  %cle = icmp sle i64 %c, 0
  br label %pick
pick:
  %pgt = phi i1 [ %gt, %reals ], [ %cgt, %any ]
  %plt = phi i1 [ %lt, %reals ], [ %clt, %any ]
  %pge = phi i1 [ %ge, %reals ], [ %cge, %any ]
  %ple = phi i1 [ %le, %reals ], [ %cle, %any ]
  %is0 = icmp eq i64 %pred, 0
  %is1 = icmp eq i64 %pred, 1
  %is2 = icmp eq i64 %pred, 2
  %s2 = select i1 %is2, i1 %pge, i1 %ple
  %s1 = select i1 %is1, i1 %plt, i1 %s2
  %s0 = select i1 %is0, i1 %pgt, i1 %s1
  %r = call i64 @rg_truth(i1 %s0)
  ret i64 %r
}

; Equality: Reals as Reals (0.0 = -0.0, a NaN equals nothing), anything else by structure.
define internal i1 @rg_same_value(i64 %a, i64 %b) {
entry:
  %k = call i64 @rg_num_kind2(i64 %a, i64 %b)
  %isr = icmp eq i64 %k, 2
  br i1 %isr, label %reals, label %any
reals:
  %x = call double @rg_num_of(i64 %a)
  %y = call double @rg_num_of(i64 %b)
  %e = fcmp oeq double %x, %y
  ret i1 %e
any:
  %s = call i1 @rg_equal(i64 %a, i64 %b)
  ret i1 %s
}

define i64 @rg_and(i64 %a, i64 %b) {
  %r = call i64 @rg_logic(i64 11, i64 %a, i64 %b)
  ret i64 %r
}

define i64 @rg_or(i64 %a, i64 %b) {
  %r = call i64 @rg_logic(i64 12, i64 %a, i64 %b)
  ret i64 %r
}

define i64 @rg_xor(i64 %a, i64 %b) {
  %r = call i64 @rg_logic(i64 13, i64 %a, i64 %b)
  ret i64 %r
}

; not: the other truth, or the Int of the bits inverted.
define i64 @rg_not(i64 %a) {
entry:
  %ta = call i1 @rg_is_truth(i64 %a)
  br i1 %ta, label %truth, label %int
truth:
  %t = call i64 @rg_repr_true()
  %x = icmp eq i64 %a, %t
  %nx = xor i1 %x, true
  %r = call i64 @rg_truth(i1 %nx)
  ret i64 %r
int:
  %isi = call i1 @rg_is_int(i64 %a)
  br i1 %isi, label %bits, label %wrong
bits:
  %n = call i64 @rg_int_of(i64 %a)
  %m = xor i64 %n, -1
  %b = call i64 @rg_box_int(i64 %m)
  ret i64 %b
wrong:
  call void @rg_op_wrong()
  unreachable
}

; ==
define i64 @rg_x3dx3d(i64 %a, i64 %b) {
  %e = call i1 @rg_same_value(i64 %a, i64 %b)
  %r = call i64 @rg_truth(i1 %e)
  ret i64 %r
}

; !=
define i64 @rg_x21x3d(i64 %a, i64 %b) {
  %e = call i1 @rg_same_value(i64 %a, i64 %b)
  %ne = xor i1 %e, true
  %r = call i64 @rg_truth(i1 %ne)
  ret i64 %r
}

; >
define i64 @rg_x3e(i64 %a, i64 %b) {
  %r = call i64 @rg_order(i64 0, i64 %a, i64 %b)
  ret i64 %r
}

; <
define i64 @rg_x3c(i64 %a, i64 %b) {
  %r = call i64 @rg_order(i64 1, i64 %a, i64 %b)
  ret i64 %r
}

; >=
define i64 @rg_x3ex3d(i64 %a, i64 %b) {
  %r = call i64 @rg_order(i64 2, i64 %a, i64 %b)
  ret i64 %r
}

; <=
define i64 @rg_x3cx3d(i64 %a, i64 %b) {
  %r = call i64 @rg_order(i64 3, i64 %a, i64 %b)
  ret i64 %r
}

; + (a taken): numbers and tensors as rg_op2; two texts or two lists joined, in a's block when a
; is held alone and has room.
define i64 @rg_x2b(i64 %a, i64 %b) {
entry:
  %st = call i1 @rg_is_text(i64 %a)
  br i1 %st, label %text, label %notext
text:
  %bt = call i64 @rg_clone(i64 %b)
  %rt = call i64 @rg_text_concat(i64 %a, i64 %bt)
  ret i64 %rt
notext:
  %sl = call i1 @rg_is_list(i64 %a)
  br i1 %sl, label %list, label %num
list:
  %bl = call i64 @rg_clone(i64 %b)
  %rl = call i64 @rg_list_concat(i64 %a, i64 %bl)
  ret i64 %rl
num:
  %r = call i64 @rg_op2(i64 0, i64 %a, i64 %b)
  %d = call i64 @rg_drop(i64 %a)
  ret i64 %r
}

; -
define i64 @rg_x2d(i64 %a, i64 %b) {
  %r = call i64 @rg_op2(i64 1, i64 %a, i64 %b)
  ret i64 %r
}

; *
define i64 @rg_x2a(i64 %a, i64 %b) {
  %r = call i64 @rg_op2(i64 2, i64 %a, i64 %b)
  ret i64 %r
}

; /
define i64 @rg_x2f(i64 %a, i64 %b) {
  %r = call i64 @rg_op2(i64 3, i64 %a, i64 %b)
  ret i64 %r
}

; %
define i64 @rg_x25(i64 %a, i64 %b) {
  %r = call i64 @rg_op2(i64 4, i64 %a, i64 %b)
  ret i64 %r
}

define i64 @rg_shl(i64 %a, i64 %b) {
  %r = call i64 @rg_op2(i64 17, i64 %a, i64 %b)
  ret i64 %r
}

define i64 @rg_shr(i64 %a, i64 %b) {
  %r = call i64 @rg_op2(i64 18, i64 %a, i64 %b)
  ret i64 %r
}

define i64 @rg_rotr(i64 %a, i64 %b) {
  %r = call i64 @rg_op2(i64 19, i64 %a, i64 %b)
  ret i64 %r
}

define i64 @rg_rotl(i64 %a, i64 %b) {
  %r = call i64 @rg_op2(i64 20, i64 %a, i64 %b)
  ret i64 %r
}

define i64 @rg_mulhi(i64 %a, i64 %b) {
  %r = call i64 @rg_op2(i64 21, i64 %a, i64 %b)
  ret i64 %r
}

define i64 @rg_clmul(i64 %a, i64 %b) {
  %r = call i64 @rg_op2(i64 22, i64 %a, i64 %b)
  ret i64 %r
}

define i64 @rg_clmulhi(i64 %a, i64 %b) {
  %r = call i64 @rg_op2(i64 23, i64 %a, i64 %b)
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
  %ra = call i64 @rg_tn_rank(i64 %a)
  %rb = call i64 @rg_tn_rank(i64 %b)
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
; holder: a numeric tensor (way bit 1), a list (bit 2: a tensor of other elements is one at run
; time), a value of a constructor of a mutable type (bit 4). A tuple, a value of a constructor or a
; function value that holds a part copied is made again; every other part is shared, and v itself
; when nothing in it is copied.
define i64 @rg_value_copied(i64 %v, i64 %way) {
entry:
  %c = call i64 @rg_copy_walk(i64 %v, i64 %way)
  %same = icmp eq i64 %c, 0
  br i1 %same, label %share, label %new
share:
  %s = call i64 @rg_clone(i64 %v)
  ret i64 %s
new:
  ret i64 %c
}

; The copy of v (borrowed) for value copied, or 0 when v is shared.
define internal i64 @rg_copy_walk(i64 %v, i64 %way) {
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
  %isc = icmp eq i64 %t, %ct
  %isf = icmp eq i64 %t, %ft
  %tf = or i1 %ist, %isf
  %parted = or i1 %tf, %isc
  br i1 %parted, label %parts, label %share
share:
  ret i64 0
tensor:
  %tb = and i64 %way, 1
  %tz = icmp eq i64 %tb, 0
  br i1 %tz, label %share, label %tcopy
tcopy:
  %r = call i64 @rg_tensor_copy(i64 %v)
  ret i64 %r
list:
  %lb = and i64 %way, 2
  %all = icmp ne i64 %lb, 0
  %ln = call i64 @rg_llen(i64 %v)
  %la = call i64 @rg_list_at(i64 %v, i64 0)
  %lo = call i64 @rg_copy_items(i64 %v, i64 -1, i64 %la, i64 %ln, i64 %way, i1 %all)
  ret i64 %lo
parts:
  %mb = and i64 %way, 4
  %mut = icmp ne i64 %mb, 0
  %mc = call i1 @rg_ctor_mutable(i64 %v)
  %m1 = and i1 %mut, %isc
  %own = and i1 %m1, %mc
  %pn = call i64 @rg_parts_n(i64 %v)
  %pa = call i64 @rg_parts_at(i64 %v)
  %head = sub i64 %pa, %v
  %o = call i64 @rg_copy_items(i64 %v, i64 %head, i64 %pa, i64 %pn, i64 %way, i1 %own)
  ret i64 %o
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

; The copy of the block v for value copied, its n values from address d (borrowed): 0 when each one
; is shared and `all` is false; else a new block of the form of v, each value written in it once: the
; copy of the value of v there, or one more holder of it.
define internal i64 @rg_copy_items(i64 %v, i64 %head, i64 %d, i64 %n, i64 %way, i1 %all) {
entry:
  br i1 %all, label %first, label %loop
first:
  %h0 = call i64 @rg_copy_form(i64 %v, i64 %head, i64 %n)
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ 0, %first ], [ %i1, %next ]
  %out = phi i64 [ 0, %entry ], [ %h0, %first ], [ %out2, %next ]
  %more = icmp slt i64 %i, %n
  br i1 %more, label %body, label %done
body:
  %off = shl i64 %i, 3
  %ea = add i64 %d, %off
  %e = call i64 @rg_ld(i64 %ea)
  %c = call i64 @rg_copy_walk(i64 %e, i64 %way)
  %cz = icmp eq i64 %c, 0
  %oz = icmp eq i64 %out, 0
  %skip = and i1 %oz, %cz
  br i1 %skip, label %next, label %put
put:
  br i1 %oz, label %start, label %store
start:
  %h1 = call i64 @rg_copy_form(i64 %v, i64 %head, i64 %n)
  %s1 = call i64 @rg_copy_values(i64 %h1, i64 %head)
  call void @rg_held_again(i64 %s1, i64 %d, i64 %i)
  br label %store
store:
  %o = phi i64 [ %out, %put ], [ %h1, %start ]
  %os = call i64 @rg_copy_values(i64 %o, i64 %head)
  br i1 %cz, label %again, label %st
again:
  %ce = call i64 @rg_clone(i64 %e)
  br label %st
st:
  %val = phi i64 [ %c, %store ], [ %ce, %again ]
  %oa = add i64 %os, %off
  call void @rg_st(i64 %oa, i64 %val)
  br label %next
next:
  %out2 = phi i64 [ %out, %body ], [ %o, %st ]
  %i1 = add i64 %i, 1
  br label %loop
done:
  ret i64 %out
}

; One more holder of each of the k values from address d, stored from address h.
define internal void @rg_held_again(i64 %h, i64 %d, i64 %k) {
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
  %ce = call i64 @rg_clone(i64 %e)
  %oa = add i64 %h, %off
  call void @rg_st(i64 %oa, i64 %ce)
  %i1 = add i64 %i, 1
  br label %loop
done:
  ret void
}

; A new numeric tensor of the axes and the elements of numeric tensor t (borrowed).
define internal i64 @rg_tensor_copy(i64 %t) {
entry:
  %rank = call i64 @rg_tn_rank(i64 %t)
  %bytes = shl i64 %rank, 3
  %room = add i64 %bytes, 8
  %dims = call i64 @rg_alloc(i64 %room)
  br label %walk
walk:
  %i = phi i64 [ 0, %entry ], [ %i1, %put ]
  %end = icmp sge i64 %i, %rank
  br i1 %end, label %made, label %put
put:
  %d = call i64 @rg_tn_dim(i64 %t, i64 %i)
  call void @rg_word_set(i64 %dims, i64 %i, i64 %d)
  %i1 = add i64 %i, 1
  br label %walk
made:
  %r = call i64 @rg_tn_like(i64 %t, i64 %rank, i64 %dims)
  call void @rg_free(i64 %dims)
  %lg = call i64 @rg_tn_lg(i64 %t)
  %n = call i64 @rg_fuse_len(i64 %t, i64 %lg)
  %src = call i64 @rg_fuse_data(i64 %t, i64 %lg)
  %dst = call i64 @rg_fuse_data(i64 %r, i64 %lg)
  %nb = shl i64 %n, %lg
  call void @rg_copy(i64 %dst, i64 %src, i64 %nb)
  ret i64 %r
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
  %r = call i64 @rg_tn_built(i64 9, i64 %sizes, i64 0, i64 %v, i64 4)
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
define i64 @rg_str_to_int(i64 %s) {
  %n = call i64 @rg_parse_int(i64 %s)
  %r = call i64 @rg_box_int(i64 %n)
  ret i64 %r
}

; int to real (n): the Real nearest to the Int.
define i64 @rg_int_to_real(i64 %v) {
  %n = call i64 @rg_int_of(i64 %v)
  %f = sitofp i64 %n to double
  %r = call i64 @rg_real(double %f)
  ret i64 %r
}

define i64 @rg_real_to_bits(i64 %v) {
  %r = call i64 @rg_bits_of_real(i64 %v)
  ret i64 %r
}

define i64 @rg_real_from_bits(i64 %v) {
  %r = call i64 @rg_real_of_bits(i64 %v)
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

; char from code (c): the text of one Unicode code point, in UTF-8.
define i64 @rg_char_from_code(i64 %cv) {
  %c = call i64 @rg_int_of(i64 %cv)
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
  %w = call i64 @rg_write_all(i64 1, i64 %d, i64 %n)
  %nl = ptrtoint ptr @rg_msg_nl1 to i64
  %w1 = call i64 @rg_write_all(i64 1, i64 %nl, i64 1)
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

; tensor of list (xs, kind): the tensor of one axis of the items of list xs (borrowed), of element
; kind k (an Int, numbered as `rg_tn_made` numbers the kinds), which the build knows from the type the
; tensor has: no item is read to choose it.
define i64 @rg_tensor_of_list(i64 %xs, i64 %kw) {
entry:
  %ek = ashr i64 %kw, 1
  %n = call i64 @rg_llen(i64 %xs)
  %isv = icmp eq i64 %ek, 9
  br i1 %isv, label %values, label %nums
values:
  %out = call i64 @rg_list_alloc(i64 %n, i64 %n)
  %at = call i64 @rg_list_at(i64 %out, i64 0)
  call void @rg_list_give(i64 %xs, i64 %at)
  ret i64 %out
nums:
  %dims = call i64 @rg_alloc(i64 8)
  call void @rg_word_set(i64 %dims, i64 0, i64 %n)
  %t = call i64 @rg_ek_make(i64 %ek, i64 1, i64 %dims)
  call void @rg_free(i64 %dims)
  %lg = call i64 @rg_tn_lg(i64 %t)
  %d = call i64 @rg_fuse_data(i64 %t, i64 %lg)
  br label %loop
loop:
  %i = phi i64 [ 0, %nums ], [ %i1, %body ]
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

; tensor to list (t): the elements in their order (Ints, or Reals of a tensor of Reals); a tensor
; of values is already a List.
define i64 @rg_tensor_to_list(i64 %t) {
entry:
  %isl = call i1 @rg_is_list(i64 %t)
  br i1 %isl, label %same, label %num
same:
  %c = call i64 @rg_clone(i64 %t)
  ret i64 %c
num:
  %lg = call i64 @rg_tn_lg(i64 %t)
  %d = call i64 @rg_fuse_data(i64 %t, i64 %lg)
  %n = call i64 @rg_fuse_len(i64 %t, i64 %lg)
  %out = call i64 @rg_list_alloc(i64 %n, i64 %n)
  br label %loop
loop:
  %i = phi i64 [ 0, %num ], [ %i1, %body ]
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

; The sum (how 0), the least (1) or the greatest (2) element of a numeric tensor (a List of
; numbers is read as the tensor of them): an Int, or a Real for a tensor of Reals; 0 when it has
; no element. Ints wrap at 64 bits.
define internal i64 @rg_tn_reduce(i64 %t0, i64 %how) {
entry:
  %isl = call i1 @rg_is_list(i64 %t0)
  br i1 %isl, label %conv, label %go
conv:
  %tl = call i64 @rg_list_tensor(i64 %t0)
  br label %go
go:
  %t = phi i64 [ %t0, %entry ], [ %tl, %conv ]
  %lg = call i64 @rg_tn_lg(i64 %t)
  %d = call i64 @rg_fuse_data(i64 %t, i64 %lg)
  %n = call i64 @rg_fuse_len(i64 %t, i64 %lg)
  %k = call i64 @rg_t_kind(i64 %t)
  %isr = icmp eq i64 %k, 2
  %issum = icmp eq i64 %how, 0
  %ismin = icmp eq i64 %how, 1
  %empty = icmp eq i64 %n, 0
  br i1 %empty, label %none, label %first
none:
  br label %finish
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
  %res = phi i64 [ 0, %none ], [ %acc, %loop ]
  %v = call i64 @rg_tn_value(i64 %t, i64 %res)
  br i1 %isl, label %free, label %done
free:
  %dt = call i64 @rg_drop(i64 %t)
  br label %done
done:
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
  %lg0 = call i64 @rg_tn_lg(i64 %t)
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

define i64 @rg_write_bytes(i64 %p, i64 %data) {
  %s = alloca [2 x i64], align 8
  %p0 = getelementptr inbounds [2 x i64], ptr %s, i64 0, i64 0
  store i64 %p, ptr %p0, align 8
  %p1 = getelementptr inbounds [2 x i64], ptr %s, i64 0, i64 1
  store i64 %data, ptr %p1, align 8
  %a = ptrtoint ptr %s to i64
  %r = call i64 @rg_write_bytes_b(i64 %a, i64 2)
  ret i64 0
}

define i64 @rg_write_file(i64 %p, i64 %text) {
  %r = call i64 @rg_write_text_file(i64 %p, i64 %text)
  ret i64 0
}

define i64 @rg_list_dir(i64 %p) {
  %r = call i64 @rg_dir_names(i64 %p)
  ret i64 %r
}

define i64 @rg_file_lstat(i64 %p) {
  %r = call i64 @rg_path_status(i64 %p)
  ret i64 %r
}

; sys mkdir (path, mode): makes the missing folders; 0 also when it is there.
define i64 @rg_sys_mkdir(i64 %p, i64 %mv) {
  %m = call i64 @rg_int_of(i64 %mv)
  %d = call i64 @rg_str_data(i64 %p)
  %n = call i64 @rg_slen(i64 %p)
  %c = call i64 @rg_mkdir_all(i64 %d, i64 %n, i64 %m)
  %ex = icmp eq i64 %c, -17
  %v = select i1 %ex, i64 0, i64 %c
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

; sys setenv (key, value): the variable for this process and its children; gives 0.
define i64 @rg_sys_setenv(i64 %k, i64 %v) {
  %kc = call i64 @rg_clone(i64 %k)
  %vc = call i64 @rg_clone(i64 %v)
  %c = call i64 @rg_env_put(i64 %kc, i64 %vc)
  %r = call i64 @rg_int(i64 0)
  ret i64 %r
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
  %ns = mul i64 %m, 1000000
  call void @rg_idle_sleep(i64 %ns)
  ret i64 0
}

; sys open mode (path, mode): the file opened by a mode text ("r", "w", "a", ...), 0644 when made.
define i64 @rg_sys_open_mode(i64 %p, i64 %mode) {
  %f = call i64 @rg_mode_flags(i64 %mode)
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
  %f = call i64 @rg_int_of(i64 %fv)
  %c = call i64 @__rg_pal_close(i64 %f)
  %r = call i64 @rg_int(i64 %c)
  ret i64 %r
}

define i64 @rg_sys_read_fd(i64 %fv, i64 %mv) {
  %f = call i64 @rg_int_of(i64 %fv)
  %m = call i64 @rg_int_of(i64 %mv)
  %r = call i64 @rg_read_fd_text(i64 %f, i64 %m)
  ret i64 %r
}

define i64 @rg_sys_write_fd(i64 %fv, i64 %s) {
  %f = call i64 @rg_int_of(i64 %fv)
  %d = call i64 @rg_str_data(i64 %s)
  %n = call i64 @rg_slen(i64 %s)
  %w = call i64 @rg_write_fd_all(i64 %f, i64 %d, i64 %n)
  %r = call i64 @rg_int(i64 %w)
  ret i64 %r
}

; sys poll (fd, events, ms): a negative ms waits up to what is left of `with timeout`, if any.
define i64 @rg_sys_poll(i64 %fv, i64 %ev, i64 %tv) {
  %f = call i64 @rg_int_of(i64 %fv)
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
  %n = call i64 @rg_records_total(i64 384)
  %r = call i64 @rg_int(i64 %n)
  ret i64 %r
}

define i64 @rg_cmm_cond_freed() {
  %n = call i64 @rg_records_total(i64 376)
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

; ── Channels (agents.ll) ──────────────────────────────────────
; The protocol of agents is Ridgun of the runtime library (the prelude, 06); these entries are the
; channels it is written over.

; send through (v, c): a copy of v (borrowed) at the end of channel c.
define i64 @rg_send_through(i64 %v, i64 %c) {
  call void @rg_chan_value(i64 %v, i64 %c)
  ret i64 0
}

define i64 @rg_chan_send(i64 %v, i64 %c) {
  call void @rg_chan_value(i64 %v, i64 %c)
  ret i64 0
}

define internal void @rg_chan_value(i64 %v, i64 %x) {
  %c = call i64 @rg_chan_find(i64 %x)
  %vc = call i64 @rg_clone(i64 %v)
  call void @rg_chan_give(i64 %c, i64 %vc)
  ret void
}

; receive (x): the first value of the channel of x, waiting for one while another thread may give it.
define i64 @rg_receive_from(i64 %x) {
  %c = call i64 @rg_chan_find(i64 %x)
  %r = call i64 @rg_chan_receive(i64 %c)
  ret i64 %r
}

define i64 @rg_chan_recv(i64 %x) {
  %r = call i64 @rg_receive_from(i64 %x)
  ret i64 %r
}

; try receive (x): as `receive`, `Nothing` when no value is there.
define i64 @rg_try_receive_from(i64 %x) {
  %c = call i64 @rg_chan_find(i64 %x)
  %r = call i64 @rg_chan_try(i64 %c)
  ret i64 %r
}

define i64 @rg_chan_try_recv(i64 %x) {
  %r = call i64 @rg_try_receive_from(i64 %x)
  ret i64 %r
}

; receive with a limit (x, ms): as `receive`, `Err Timeout` after ms milliseconds.
define i64 @rg_receive_from_timeout(i64 %x, i64 %msv) {
  %ms = call i64 @rg_int_of(i64 %msv)
  %c = call i64 @rg_chan_find(i64 %x)
  %r = call i64 @rg_chan_receive_ms(i64 %c, i64 %ms)
  ret i64 %r
}

define i64 @rg_new_mailbox() {
  %c = call i64 @rg_chan_make()
  ret i64 %c
}

define i64 @rg_new_channel() {
  %c = call i64 @rg_chan_make()
  ret i64 %c
}

; new bounded channel (n): a channel; a send never waits on one thread, so the bound is not kept.
define i64 @rg_new_bounded_channel(i64 %n) {
  %c = call i64 @rg_chan_make()
  ret i64 %c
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

; list parts (xs): the tuple of the items of the list xs (borrowed), in their order: the results of
; the `||` lines of one group, which `prp lines` gives as a list, as the tuple their patterns take.
define i64 @rg_list_parts(i64 %xs) {
entry:
  %n = call i64 @rg_llen(i64 %xs)
  %t = call i64 @rg_tuple_new(i64 %n)
  %tp = call i64 @rg_parts_at(i64 %t)
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %body ]
  %more = icmp slt i64 %i, %n
  br i1 %more, label %body, label %done
body:
  %x = call i64 @rg_item(i64 %xs, i64 %i)
  %off = shl i64 %i, 3
  %slot = add i64 %tp, %off
  call void @rg_st(i64 %slot, i64 %x)
  %i1 = add i64 %i, 1
  br label %loop
done:
  ret i64 %t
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

; tensor like (ek, t): a new numeric tensor of element kind ek, every element 0, with the axes of t.
define i64 @rg_tensor_like(i64 %ek, i64 %t) {
entry:
  %rank = call i64 @rg_tn_rank(i64 %t)
  %bytes = shl i64 %rank, 3
  %room = add i64 %bytes, 8
  %dims = call i64 @rg_alloc(i64 %room)
  br label %walk
walk:
  %i = phi i64 [ 0, %entry ], [ %i1, %put ]
  %end = icmp sge i64 %i, %rank
  br i1 %end, label %made, label %put
put:
  %d = call i64 @rg_tn_dim(i64 %t, i64 %i)
  call void @rg_word_set(i64 %dims, i64 %i, i64 %d)
  %i1 = add i64 %i, 1
  br label %walk
made:
  %r = call i64 @rg_ek_make(i64 %ek, i64 %rank, i64 %dims)
  call void @rg_free(i64 %dims)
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

; rows not whole (): a tensor of one axis read as rows of the sizes its type writes is not whole
; rows of them (FR-COMP-034 point 13); the run stops.
define i64 @rg_rows_not_whole() {
  call void @rg_fatal(ptr @rg_msg_rows, i64 112)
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

define i64 @rg_at_width_u8(i64 %v) {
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

define i64 @rg_at_width_i8(i64 %v) {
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

define i64 @rg_at_width_u16(i64 %v) {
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

define i64 @rg_at_width_i16(i64 %v) {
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

define i64 @rg_at_width_u32(i64 %v) {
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

define i64 @rg_at_width_i32(i64 %v) {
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

define i64 @rg_at_width_u64(i64 %v) {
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

define i64 @rg_at_width_i64(i64 %v) {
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

define i64 @rg_tensor_literal_real(i64 %sizes, i64 %items) {
  %z = call i64 @rg_int(i64 0)
  %r = call i64 @rg_tn_made(i64 8, i64 %sizes, i64 %items, i64 %z)
  ret i64 %r
}

define i64 @rg_tensor_zeros_real(i64 %sizes) {
  %z = call i64 @rg_int(i64 0)
  %r = call i64 @rg_tn_made(i64 8, i64 %sizes, i64 0, i64 %z)
  ret i64 %r
}

define i64 @rg_tensor_filled_real(i64 %v, i64 %sizes) {
  %r = call i64 @rg_tn_made(i64 8, i64 %sizes, i64 0, i64 %v)
  ret i64 %r
}

define i64 @rg_at_width_real(i64 %v) {
  %r = call i64 @rg_at_width(i64 8, i64 %v)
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
; The entries a target may lack: processes, users and sockets (posix/posix.ll) and the
; instructions of a processor (abi/llvm.ll for x86-64; none yet for Arm64). Where the target
; has the entry, its definition replaces the one here; else the run stops with the number of
; its line in the table.

define weak i64 @rg_shell_exec(i64 %op0) {
  call void @rg_no_builtin(i64 316)
  unreachable
}

define weak i64 @rg_sys_chmod(i64 %op0, i64 %op1) {
  call void @rg_no_builtin(i64 320)
  unreachable
}

define weak i64 @rg_sys_exec(i64 %op0, i64 %op1, i64 %op2) {
  call void @rg_no_builtin(i64 321)
  unreachable
}

define weak i64 @rg_sys_getuid() {
  call void @rg_no_builtin(i64 328)
  unreachable
}

define weak i64 @rg_sys_getgid() {
  call void @rg_no_builtin(i64 329)
  unreachable
}

define weak i64 @rg_sys_getpid() {
  call void @rg_no_builtin(i64 330)
  unreachable
}

define weak i64 @rg_sys_terminate(i64 %op0, i64 %op1) {
  call void @rg_no_builtin(i64 345)
  unreachable
}

define weak i64 @rg_sys_kill(i64 %op0, i64 %op1) {
  call void @rg_no_builtin(i64 346)
  unreachable
}

define weak i64 @rg_sys_call(i64 %op0, i64 %op1) {
  call void @rg_no_builtin(i64 347)
  unreachable
}

define weak i64 @rg_sys_pipe() {
  call void @rg_no_builtin(i64 348)
  unreachable
}

define weak i64 @rg_sys_waitpid(i64 %op0, i64 %op1) {
  call void @rg_no_builtin(i64 349)
  unreachable
}

define weak i64 @rg_sys_username(i64 %op0) {
  call void @rg_no_builtin(i64 350)
  unreachable
}

define weak i64 @rg_sys_user_groups(i64 %op0) {
  call void @rg_no_builtin(i64 351)
  unreachable
}

define weak i64 @rg_sys_lookup_uid_gid(i64 %op0) {
  call void @rg_no_builtin(i64 352)
  unreachable
}

define weak i64 @rg_sys_setresgid(i64 %op0) {
  call void @rg_no_builtin(i64 353)
  unreachable
}

define weak i64 @rg_sys_setgroups(i64 %op0) {
  call void @rg_no_builtin(i64 354)
  unreachable
}

define weak i64 @rg_sys_setresuid(i64 %op0) {
  call void @rg_no_builtin(i64 355)
  unreachable
}

define weak i64 @rg_sys_execve(i64 %op0, i64 %op1, i64 %op2) {
  call void @rg_no_builtin(i64 356)
  unreachable
}

define weak i64 @rg_sys_read_pass(i64 %op0) {
  call void @rg_no_builtin(i64 360)
  unreachable
}

define weak i64 @rg_net_connect(i64 %op0, i64 %op1, i64 %op2) {
  call void @rg_no_builtin(i64 364)
  unreachable
}

define weak i64 @rg_net_listen(i64 %op0, i64 %op1, i64 %op2) {
  call void @rg_no_builtin(i64 365)
  unreachable
}

define weak i64 @rg_net_accept(i64 %op0, i64 %op1) {
  call void @rg_no_builtin(i64 366)
  unreachable
}

define weak i64 @rg_net_send(i64 %op0, i64 %op1, i64 %op2) {
  call void @rg_no_builtin(i64 367)
  unreachable
}

define weak i64 @rg_net_recv_into(i64 %op0, i64 %op1, i64 %op2, i64 %op3, i64 %op4) {
  call void @rg_no_builtin(i64 368)
  unreachable
}

define weak i64 @rg_net_recv(i64 %op0, i64 %op1, i64 %op2) {
  call void @rg_no_builtin(i64 369)
  unreachable
}

define weak i64 @rg_net_shutdown(i64 %op0, i64 %op1) {
  call void @rg_no_builtin(i64 370)
  unreachable
}

define weak i64 @rg_net_option(i64 %op0, i64 %op1, i64 %op2) {
  call void @rg_no_builtin(i64 371)
  unreachable
}

define weak i64 @rg_net_local_port(i64 %op0) {
  call void @rg_no_builtin(i64 372)
  unreachable
}

define weak i64 @rg_net_peer_ip(i64 %op0) {
  call void @rg_no_builtin(i64 373)
  unreachable
}

define weak i64 @rg_net_resolve(i64 %op0) {
  call void @rg_no_builtin(i64 374)
  unreachable
}

define weak i64 @rg_cpu_aesenc(i64 %op0, i64 %op1) {
  call void @rg_no_builtin(i64 441)
  unreachable
}

define weak i64 @rg_cpu_aesenclast(i64 %op0, i64 %op1) {
  call void @rg_no_builtin(i64 442)
  unreachable
}

define weak i64 @rg_cpu_aesdec(i64 %op0, i64 %op1) {
  call void @rg_no_builtin(i64 443)
  unreachable
}

define weak i64 @rg_cpu_aesdeclast(i64 %op0, i64 %op1) {
  call void @rg_no_builtin(i64 444)
  unreachable
}

define weak i64 @rg_cpu_aesimc(i64 %op0) {
  call void @rg_no_builtin(i64 445)
  unreachable
}

define weak i64 @rg_cpu_sha256rnds2(i64 %op0, i64 %op1, i64 %op2) {
  call void @rg_no_builtin(i64 446)
  unreachable
}

define weak i64 @rg_cpu_sha256msg1(i64 %op0, i64 %op1) {
  call void @rg_no_builtin(i64 447)
  unreachable
}

define weak i64 @rg_cpu_sha256msg2(i64 %op0, i64 %op1) {
  call void @rg_no_builtin(i64 448)
  unreachable
}

define weak i64 @rg_cpu_pclmulqdq(i64 %op0, i64 %op1, i64 %op2) {
  call void @rg_no_builtin(i64 449)
  unreachable
}

define weak i64 @rg_cpu_aese(i64 %op0, i64 %op1) {
  call void @rg_no_builtin(i64 450)
  unreachable
}

define weak i64 @rg_cpu_aesd(i64 %op0, i64 %op1) {
  call void @rg_no_builtin(i64 451)
  unreachable
}

define weak i64 @rg_cpu_aesmc(i64 %op0) {
  call void @rg_no_builtin(i64 452)
  unreachable
}

define weak i64 @rg_cpu_sha256h(i64 %op0, i64 %op1, i64 %op2) {
  call void @rg_no_builtin(i64 453)
  unreachable
}

define weak i64 @rg_cpu_sha256h2(i64 %op0, i64 %op1, i64 %op2) {
  call void @rg_no_builtin(i64 454)
  unreachable
}

define weak i64 @rg_cpu_sha256su0(i64 %op0, i64 %op1) {
  call void @rg_no_builtin(i64 455)
  unreachable
}

define weak i64 @rg_cpu_sha256su1(i64 %op0, i64 %op1, i64 %op2) {
  call void @rg_no_builtin(i64 456)
  unreachable
}

define weak i64 @rg_cpu_pmull(i64 %op0, i64 %op1) {
  call void @rg_no_builtin(i64 457)
  unreachable
}

; values sized (v, sizes): stops the program when v, a tensor whose elements are values or of a kind
; its reader does not know, has not the axes of the tuple sizes: as many, each of its size, unit where
; none is asked. A tensor of values is a List of its rows, Lists in Lists as deep as it has axes; a
; numeric tensor holds its axes, and one axis that is whole rows of the sizes after the first is
; those rows (FR-COMP-034 point 13).
define i64 @rg_values_sized(i64 %v, i64 %sizes) {
entry:
  %n = call i64 @rg_parts_n(i64 %sizes)
  %num = call i1 @rg_has_tag(i64 %v, i64 5)
  br i1 %num, label %tensor, label %list
list:
  %ok = call i1 @rg_list_sized(i64 %v, i64 %sizes, i64 0, i64 %n)
  br i1 %ok, label %good, label %differ
tensor:
  %r = call i64 @rg_tn_rank(i64 %v)
  %same = icmp eq i64 %r, %n
  br i1 %same, label %axis, label %flat
axis:
  %i = phi i64 [ 0, %tensor ], [ %i1, %next ]
  %more = icmp ult i64 %i, %n
  br i1 %more, label %held, label %good
held:
  %d = call i64 @rg_tn_dim(i64 %v, i64 %i)
  %w = call i1 @rg_size_asked(i64 %sizes, i64 %i, i64 %d)
  br i1 %w, label %next, label %differ
next:
  %i1 = add i64 %i, 1
  br label %axis
flat:
  %one = icmp eq i64 %r, 1
  %deep = icmp ugt i64 %n, 1
  %rows = and i1 %one, %deep
  br i1 %rows, label %row, label %differ
row:
  %j = phi i64 [ 1, %flat ], [ %j1, %sized ]
  %p = phi i64 [ 1, %flat ], [ %p1, %sized ]
  %rm = icmp ult i64 %j, %n
  br i1 %rm, label %known, label %whole
known:
  %zv = call i64 @rg_part(i64 %sizes, i64 %j)
  %unit = call i64 @rg_repr_unit()
  %none = icmp eq i64 %zv, %unit
  br i1 %none, label %differ, label %sized
sized:
  %z = call i64 @rg_int_of(i64 %zv)
  %p1 = mul i64 %p, %z
  %j1 = add i64 %j, 1
  br label %row
whole:
  %len = call i64 @rg_tn_dim(i64 %v, i64 0)
  %pos = icmp sgt i64 %p, 0
  br i1 %pos, label %left, label %differ
left:
  %rest = urem i64 %len, %p
  %q = udiv i64 %len, %p
  %w0 = icmp eq i64 %rest, 0
  %f0 = call i1 @rg_size_asked(i64 %sizes, i64 0, i64 %q)
  %fit = and i1 %w0, %f0
  br i1 %fit, label %good, label %uneven
uneven:
  %nw = call i64 @rg_rows_not_whole()
  ret i64 0
good:
  ret i64 0
differ:
  %sd = call i64 @rg_shapes_differ()
  ret i64 0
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

; Whether v is a List of the size asked of axis i, each item one of the axes after it, to the last of
; the n axes.
define internal i1 @rg_list_sized(i64 %v, i64 %sizes, i64 %i, i64 %n) {
entry:
  %isl = call i1 @rg_has_tag(i64 %v, i64 2)
  br i1 %isl, label %list, label %no
list:
  %len = call i64 @rg_llen(i64 %v)
  %fit = call i1 @rg_size_asked(i64 %sizes, i64 %i, i64 %len)
  br i1 %fit, label %deeper, label %no
deeper:
  %i1 = add i64 %i, 1
  %last = icmp eq i64 %i1, %n
  br i1 %last, label %yes, label %loop
loop:
  %k = phi i64 [ 0, %deeper ], [ %k1, %held ]
  %more = icmp ult i64 %k, %len
  br i1 %more, label %item, label %yes
item:
  %x = call i64 @rg_item(i64 %v, i64 %k)
  %ok = call i1 @rg_list_sized(i64 %x, i64 %sizes, i64 %i1, i64 %n)
  br i1 %ok, label %held, label %no
held:
  %k1 = add i64 %k, 1
  br label %loop
yes:
  ret i1 true
no:
  ret i1 false
}
