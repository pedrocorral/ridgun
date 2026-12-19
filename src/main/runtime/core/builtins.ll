; ============================================================
; src/main/runtime/core/builtins.ll
; Helpers of the entries of texts and lists (core/entries.ll): characters, the Int of a text,
; search and slices of texts, the walks of lists that call a function value, and the stop of a
; builtin a target does not have.
; ============================================================

declare i64 @rg_ld(i64)
declare void @rg_buf_write(i64, i64)
declare void @rg_buf_lit(i64, ptr, i64)
declare void @rg_st(i64, i64)
declare i64 @rg_ldb(i64)
declare i64 @rg_w1(i64)
declare void @rg_vset_len(i64, i64)
declare i64 @rg_str_data(i64)
declare i64 @rg_slen(i64)
declare i64 @rg_str_from(i64, i64)
declare i64 @rg_list_at(i64, i64)
declare i64 @rg_llen(i64)
declare i64 @rg_list_alloc(i64, i64)
declare i1 @rg_bytes_eq(i64, i64, i64)
declare i64 @rg_apply1(i64, i64)
declare i64 @rg_apply2(i64, i64, i64)
declare i64 @rg_clone(i64)
declare i64 @rg_drop(i64)
declare void @__rg_pal_exit(i64)
declare void @rg_buf_init(i64, i64)
declare void @rg_buf_byte(i64, i64)
declare void @rg_buf_u64(i64, i64)
declare i64 @rg_buf_str(i64)

@rg_cond_spared = global i64 0
@rg_cond_freed = global i64 0

; ── Strings ──────────────────────────────────────────────────

; The String of one Unicode code point, in UTF-8.
define i64 @rg_char(i64 %c) {
entry:
  %buf = alloca [3 x i64], align 8
  %b = ptrtoint ptr %buf to i64
  call void @rg_buf_init(i64 %b, i64 8)
  %one = icmp ult i64 %c, 128
  br i1 %one, label %b1, label %t2
b1:
  call void @rg_buf_byte(i64 %b, i64 %c)
  br label %done
t2:
  %two = icmp ult i64 %c, 2048
  br i1 %two, label %b2, label %t3
b2:
  %h2 = lshr i64 %c, 6
  %h2b = or i64 %h2, 192
  call void @rg_buf_byte(i64 %b, i64 %h2b)
  br label %last1
t3:
  %three = icmp ult i64 %c, 65536
  br i1 %three, label %b3, label %b4
b3:
  %h3 = lshr i64 %c, 12
  %h3b = or i64 %h3, 224
  call void @rg_buf_byte(i64 %b, i64 %h3b)
  br label %last2
b4:
  %h4 = lshr i64 %c, 18
  %h4m = and i64 %h4, 7
  %h4b = or i64 %h4m, 240
  call void @rg_buf_byte(i64 %b, i64 %h4b)
  %m4 = lshr i64 %c, 12
  %m4a = and i64 %m4, 63
  %m4b = or i64 %m4a, 128
  call void @rg_buf_byte(i64 %b, i64 %m4b)
  br label %last2
last2:
  %m3 = lshr i64 %c, 6
  %m3a = and i64 %m3, 63
  %m3b = or i64 %m3a, 128
  call void @rg_buf_byte(i64 %b, i64 %m3b)
  br label %last1
last1:
  %l = and i64 %c, 63
  %lb = or i64 %l, 128
  call void @rg_buf_byte(i64 %b, i64 %lb)
  br label %done
done:
  %s = call i64 @rg_buf_str(i64 %b)
  ret i64 %s
}

; The Int of text (the contract of str_to_int, compiler.ridgun RG-113):
; trim ASCII whitespace (9..13, 32) at both ends, ignore '_', an optional
; "0x"/"0X" hex prefix before an optional sign, then digits to the end.
; Invalid or out-of-range text gives 0. Accumulates negatively so that
; -2^63 is reachable.
define i1 @rg_is_space(i64 %c) alwaysinline {
  %sp = icmp eq i64 %c, 32
  %c9 = sub i64 %c, 9
  %ct = icmp ult i64 %c9, 5
  %r = or i1 %sp, %ct
  ret i1 %r
}

; The first index >= i in [i, hi) whose byte is not '_'.
define i64 @rg_skip_us(i64 %d, i64 %i, i64 %hi) {
entry:
  br label %loop
loop:
  %j = phi i64 [ %i, %entry ], [ %j1, %next ]
  %more = icmp slt i64 %j, %hi
  br i1 %more, label %test, label %done
test:
  %a = add i64 %d, %j
  %c = call i64 @rg_ldb(i64 %a)
  %us = icmp eq i64 %c, 95
  br i1 %us, label %next, label %done
next:
  %j1 = add i64 %j, 1
  br label %loop
done:
  ret i64 %j
}

define i64 @rg_byte_or(i64 %d, i64 %i, i64 %hi) {
  %in = icmp slt i64 %i, %hi
  %a = add i64 %d, %i
  br i1 %in, label %ld, label %none
ld:
  %c = call i64 @rg_ldb(i64 %a)
  ret i64 %c
none:
  ret i64 -1
}

define i64 @rg_parse_int(i64 %s) {
entry:
  %d = call i64 @rg_str_data(i64 %s)
  %n = call i64 @rg_slen(i64 %s)
  br label %lo
lo:
  %i = phi i64 [ 0, %entry ], [ %i1, %lon ]
  %lm = icmp slt i64 %i, %n
  br i1 %lm, label %loc, label %hi
loc:
  %la = add i64 %d, %i
  %lc = call i64 @rg_ldb(i64 %la)
  %lsp = call i1 @rg_is_space(i64 %lc)
  br i1 %lsp, label %lon, label %hi
lon:
  %i1 = add i64 %i, 1
  br label %lo
hi:
  %h = phi i64 [ %n, %lo ], [ %h1, %hin ], [ %n, %loc ]
  %hm = icmp sgt i64 %h, %i
  br i1 %hm, label %hic, label %body
hic:
  %hl = sub i64 %h, 1
  %ha = add i64 %d, %hl
  %hc = call i64 @rg_ldb(i64 %ha)
  %hsp = call i1 @rg_is_space(i64 %hc)
  br i1 %hsp, label %hin, label %body
hin:
  %h1 = sub i64 %h, 1
  br label %hi
body:
  %p = call i64 @rg_skip_us(i64 %d, i64 %i, i64 %h)
  %c0 = call i64 @rg_byte_or(i64 %d, i64 %p, i64 %h)
  %z = icmp eq i64 %c0, 48
  %p1 = add i64 %p, 1
  %q = call i64 @rg_skip_us(i64 %d, i64 %p1, i64 %h)
  %cx = call i64 @rg_byte_or(i64 %d, i64 %q, i64 %h)
  %x1 = icmp eq i64 %cx, 120
  %x2 = icmp eq i64 %cx, 88
  %x = or i1 %x1, %x2
  %hex = and i1 %z, %x
  %q1 = add i64 %q, 1
  %qs = call i64 @rg_skip_us(i64 %d, i64 %q1, i64 %h)
  %st = select i1 %hex, i64 %qs, i64 %p
  %base = select i1 %hex, i64 16, i64 10
  %cs = call i64 @rg_byte_or(i64 %d, i64 %st, i64 %h)
  %neg = icmp eq i64 %cs, 45
  %pos = icmp eq i64 %cs, 43
  %hs = or i1 %neg, %pos
  %st1 = add i64 %st, 1
  %sts = call i64 @rg_skip_us(i64 %d, i64 %st1, i64 %h)
  %ds = select i1 %hs, i64 %sts, i64 %st
  br label %dig
dig:
  %j = phi i64 [ %ds, %body ], [ %j1, %dnext ], [ %j1, %dus ]
  %v = phi i64 [ 0, %body ], [ %v1, %dnext ], [ %v, %dus ]
  %dm = icmp slt i64 %j, %h
  br i1 %dm, label %dc, label %done
dc:
  %da = add i64 %d, %j
  %ch = call i64 @rg_ldb(i64 %da)
  %j1 = add i64 %j, 1
  %isus = icmp eq i64 %ch, 95
  br i1 %isus, label %dus, label %dval
dus:
  br label %dig
dval:
  %dv = sub i64 %ch, 48
  %isd = icmp ult i64 %dv, 10
  %ishex = icmp eq i64 %base, 16
  %u = sub i64 %ch, 65
  %uok = icmp ult i64 %u, 6
  %l = sub i64 %ch, 97
  %lok = icmp ult i64 %l, 6
  %hu = add i64 %u, 10
  %hlv = add i64 %l, 10
  %hv0 = select i1 %lok, i64 %hlv, i64 -1
  %hv = select i1 %uok, i64 %hu, i64 %hv0
  %hv1 = select i1 %ishex, i64 %hv, i64 -1
  %dig1 = select i1 %isd, i64 %dv, i64 %hv1
  %bad = icmp slt i64 %dig1, 0
  br i1 %bad, label %zero, label %dchk
dchk:
  ; acc*base - d must stay >= -2^63: acc >= (-2^63 + d) / base
  %mind = add i64 -9223372036854775808, %dig1
  %lim = sdiv i64 %mind, %base
  %ovf = icmp slt i64 %v, %lim
  br i1 %ovf, label %zero, label %dnext
dnext:
  %vb = mul i64 %v, %base
  %v1 = sub i64 %vb, %dig1
  br label %dig
done:
  %empty = icmp eq i64 %j, %ds
  br i1 %empty, label %zero, label %sign
sign:
  br i1 %neg, label %rneg, label %rpos
rneg:
  ret i64 %v
rpos:
  %ismin = icmp eq i64 %v, -9223372036854775808
  %pv = sub i64 0, %v
  %r = select i1 %ismin, i64 0, i64 %pv
  ret i64 %r
zero:
  ret i64 0
}

; 1 when the bytes of p (length pn) occur in s at position i.
define i1 @rg_at(i64 %sd, i64 %sn, i64 %i, i64 %pd, i64 %pn) {
entry:
  %end = add i64 %i, %pn
  %fits = icmp sle i64 %end, %sn
  br i1 %fits, label %cmp, label %no
cmp:
  %a = add i64 %sd, %i
  %r = call i1 @rg_bytes_eq(i64 %a, i64 %pd, i64 %pn)
  ret i1 %r
no:
  ret i1 false
}

define i1 @rg_contains(i64 %s, i64 %p) {
entry:
  %sd = call i64 @rg_str_data(i64 %s)
  %sn = call i64 @rg_slen(i64 %s)
  %pd = call i64 @rg_str_data(i64 %p)
  %pn = call i64 @rg_slen(i64 %p)
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %next ]
  %last = sub i64 %sn, %pn
  %more = icmp sle i64 %i, %last
  br i1 %more, label %test, label %no
test:
  %hit = call i1 @rg_at(i64 %sd, i64 %sn, i64 %i, i64 %pd, i64 %pn)
  br i1 %hit, label %yes, label %next
next:
  %i1 = add i64 %i, 1
  br label %loop
yes:
  ret i1 true
no:
  ret i1 false
}

; The bytes [a, b) of s, with a and b clamped to 0..length.
define i64 @rg_slice(i64 %s, i64 %a, i64 %b) {
  %n = call i64 @rg_slen(i64 %s)
  %aneg = icmp slt i64 %a, 0
  %a1 = select i1 %aneg, i64 0, i64 %a
  %abig = icmp sgt i64 %a1, %n
  %a2 = select i1 %abig, i64 %n, i64 %a1
  %bbig = icmp sgt i64 %b, %n
  %b1 = select i1 %bbig, i64 %n, i64 %b
  %bsmall = icmp slt i64 %b1, %a2
  %b2 = select i1 %bsmall, i64 %a2, i64 %b1
  %len = sub i64 %b2, %a2
  %d = call i64 @rg_str_data(i64 %s)
  %src = add i64 %d, %a2
  %r = call i64 @rg_str_from(i64 %src, i64 %len)
  ret i64 %r
}

; ── Lists ────────────────────────────────────────────────────
; The list walks of the entries (`map`, `filter`, `fold`): the list and the function are
; borrowed; each element given to the function gets a holder of its own first (the holder of an
; argument goes to the function called). The first value of a fold is taken: its holder goes to the
; function at the first step, so a value of one holder stays of one holder along the fold.

; Item i of List xs with a holder of its own.
define i64 @rg_item(i64 %xs, i64 %i) {
  %a = call i64 @rg_list_at(i64 %xs, i64 %i)
  %v = call i64 @rg_ld(i64 %a)
  %c = call i64 @rg_clone(i64 %v)
  ret i64 %c
}

; map list (xs, f): [f x | x <- xs].
define i64 @rg_map_list(i64 %xs, i64 %f) {
entry:
  %n = call i64 @rg_llen(i64 %xs)
  %out = call i64 @rg_list_alloc(i64 %n, i64 %n)
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %body ]
  %more = icmp slt i64 %i, %n
  br i1 %more, label %body, label %done
body:
  %x = call i64 @rg_item(i64 %xs, i64 %i)
  %y = call i64 @rg_apply1(i64 %f, i64 %x)
  %oa = call i64 @rg_list_at(i64 %out, i64 %i)
  call void @rg_st(i64 %oa, i64 %y)
  %i1 = add i64 %i, 1
  br label %loop
done:
  ret i64 %out
}

; filter list (xs, f): the x of xs for which f x is True.
define i64 @rg_filter_list(i64 %xs, i64 %f) {
entry:
  %n = call i64 @rg_llen(i64 %xs)
  %out = call i64 @rg_list_alloc(i64 0, i64 %n)
  %h = call i64 @rg_w1(i64 %out)
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %next ]
  %k = phi i64 [ 0, %entry ], [ %k1, %next ]
  %more = icmp slt i64 %i, %n
  br i1 %more, label %body, label %done
body:
  %x = call i64 @rg_item(i64 %xs, i64 %i)
  %t = call i64 @rg_apply1(i64 %f, i64 %x)
  %keep = icmp eq i64 %t, 6
  %dt = call i64 @rg_drop(i64 %t)
  br i1 %keep, label %put, label %next
put:
  %xa = call i64 @rg_list_at(i64 %xs, i64 %i)
  %xv = call i64 @rg_ld(i64 %xa)
  %xc = call i64 @rg_clone(i64 %xv)
  %oa = call i64 @rg_list_at(i64 %out, i64 %k)
  call void @rg_st(i64 %oa, i64 %xc)
  %kp = add i64 %k, 1
  call void @rg_vset_len(i64 %h, i64 %kp)
  br label %next
next:
  %k1 = phi i64 [ %kp, %put ], [ %k, %body ]
  %i1 = add i64 %i, 1
  br label %loop
done:
  ret i64 %out
}

; fold list (xs, f, init taken): acc = f acc x for each x, from init.
define i64 @rg_fold_list(i64 %xs, i64 %f, i64 %init) {
entry:
  %n = call i64 @rg_llen(i64 %xs)
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %body ]
  %acc = phi i64 [ %init, %entry ], [ %acc1, %body ]
  %more = icmp slt i64 %i, %n
  br i1 %more, label %body, label %done
body:
  %x = call i64 @rg_item(i64 %xs, i64 %i)
  %acc1 = call i64 @rg_apply2(i64 %f, i64 %acc, i64 %x)
  %i1 = add i64 %i, 1
  br label %loop
done:
  ret i64 %acc
}

; ── A builtin a target does not have ─────────────────────────

@rg_msg_nb1 = private constant [23 x i8] c"runtime error: builtin "
@rg_msg_nb2 = private constant [30 x i8] c" not available on this target\0A"

; A builtin this runtime does not have: name its number in the entries table on stderr, exit 1.
define void @rg_no_builtin(i64 %id) noreturn {
  %buf = alloca [3 x i64], align 8
  %b = ptrtoint ptr %buf to i64
  call void @rg_buf_init(i64 %b, i64 64)
  call void @rg_buf_lit(i64 %b, ptr @rg_msg_nb1, i64 23)
  call void @rg_buf_u64(i64 %b, i64 %id)
  call void @rg_buf_lit(i64 %b, ptr @rg_msg_nb2, i64 30)
  call void @rg_buf_write(i64 %b, i64 2)
  call void @__rg_pal_exit(i64 1)
  unreachable
}
