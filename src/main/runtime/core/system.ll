; ============================================================
; src/main/runtime/core/system.ll
; System builtins (FR-VM-001, FR-VM-002, FR-COMP-007, FR-COMP-022): program
; arguments, environment, files, folders, clocks, sleep and `with timeout`
; deadlines. Every system operation goes through the PAL (ADR-0008), whose
; errors are -errno with Linux numbers on every target. The helpers of the entries leave their
; operands alone.
; Results observed on the Linux build where no document
; states them: a missing file reads as "", `write file` gives (), a folder
; that cannot be listed gives [], `sys mkdir` gives 0 when the folder is
; already there and makes the missing parent folders, `sys deadline ms` gives 0 outside `with timeout`.
; ============================================================

declare i1 @rg_bytes_of(i64, ptr, ptr)
declare i64 @rg_ld(i64)
declare void @rg_st(i64, i64)
declare i64 @rg_ldb(i64)
declare i64 @rg_alloc(i64)
declare void @rg_free(i64)
declare void @rg_fatal_count(ptr, i64, i64, ptr, i64) noreturn
declare void @rg_stb(i64, i64)
declare void @rg_copy(i64, i64, i64)
declare i64 @rg_str_from(i64, i64)
declare i64 @rg_str_data(i64)
declare i64 @rg_slen(i64)
declare i64 @rg_list_alloc(i64, i64)
declare i64 @rg_list_at(i64, i64)
declare i64 @rg_llen(i64)
declare i64 @rg_box_int(i64)
declare i64 @rg_bool(i1)
declare i1 @rg_bytes_eq(i64, i64, i64)
declare i64 @rg_tuple_from(i64, i64)
declare i64 @rg_drop(i64)
declare i64 @rg_sort_by(i64, i64, i64)
declare void @rg_buf_init(i64, i64)
declare i64 @rg_buf_reserve(i64, i64)
declare i64 @rg_buf_str(i64)

declare i64 @__rg_pal_write(i64, i64, i64)
declare i64 @rg_idle_read(i64, i64, i64)
declare i64 @__rg_pal_clock_ns(i64)
declare i64 @__rg_pal_args(i64, i64)
declare i64 @__rg_pal_env(i64, i64)
declare i64 @__rg_pal_open(i64, i64, i64, i64)
declare i64 @__rg_pal_close(i64)
declare i64 @__rg_pal_mkdir(i64, i64, i64)
declare i64 @__rg_pal_stat(i64, i64, i64)
declare i64 @__rg_pal_readlink(i64, i64, i64, i64)
declare i64 @__rg_pal_list_dir(i64, i64, i64, i64)
declare i64 @__rg_pal_getcwd(i64, i64)

; ── Small helpers ────────────────────────────────────────────

; A tuple of the n values at vals (taken).
define internal i64 @rg_tuple_of(ptr %vals, i64 %n) {
  %a = ptrtoint ptr %vals to i64
  %t = call i64 @rg_tuple_from(i64 %a, i64 %n)
  ret i64 %t
}

; The empty String.
define internal i64 @rg_empty() {
  %s = call i64 @rg_str_from(i64 0, i64 0)
  ret i64 %s
}

; A List of the NUL-terminated strings in [p, p + n).
define internal i64 @rg_cstr_list(i64 %p, i64 %n) {
entry:
  %end = add i64 %p, %n
  br label %count
count:
  %q = phi i64 [ %p, %entry ], [ %q1, %cnext ]
  %k = phi i64 [ 0, %entry ], [ %k2, %cnext ]
  %more = icmp ult i64 %q, %end
  br i1 %more, label %cbody, label %build
cbody:
  %c = call i64 @rg_ldb(i64 %q)
  %z = icmp eq i64 %c, 0
  %k1 = add i64 %k, 1
  %k2 = select i1 %z, i64 %k1, i64 %k
  br label %cnext
cnext:
  %q1 = add i64 %q, 1
  br label %count
build:
  %xs = call i64 @rg_list_alloc(i64 %k, i64 %k)
  br label %loop
loop:
  %s = phi i64 [ %p, %build ], [ %s1, %put ]
  %i = phi i64 [ 0, %build ], [ %i1, %put ]
  %go = icmp slt i64 %i, %k
  br i1 %go, label %len, label %done
len:
  %l = call i64 @rg_cstrlen2(i64 %s)
  %str = call i64 @rg_str_from(i64 %s, i64 %l)
  %slot = call i64 @rg_list_at(i64 %xs, i64 %i)
  call void @rg_st(i64 %slot, i64 %str)
  br label %put
put:
  %s0 = add i64 %s, %l
  %s1 = add i64 %s0, 1
  %i1 = add i64 %i, 1
  br label %loop
done:
  ret i64 %xs
}

define internal i64 @rg_cstrlen2(i64 %p) {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %loop ]
  %a = add i64 %p, %i
  %c = call i64 @rg_ldb(i64 %a)
  %i1 = add i64 %i, 1
  %z = icmp eq i64 %c, 0
  br i1 %z, label %done, label %loop
done:
  ret i64 %i
}

; Ask the system for bytes whose size it alone knows, written into the cap bytes at buf when they fit: the arguments of the
; program (kind 0), its environment (1), the working folder (2), the names in the folder whose path is the n bytes at p
; (3). Gives how many they are, or -errno.
define internal i64 @rg_pal_fill(i64 %kind, i64 %p, i64 %n, i64 %buf, i64 %cap) {
entry:
  switch i64 %kind, label %names [ i64 0, label %args
                                   i64 1, label %env
                                   i64 2, label %cwd ]
args:
  %a = call i64 @__rg_pal_args(i64 %buf, i64 %cap)
  ret i64 %a
env:
  %e = call i64 @__rg_pal_env(i64 %buf, i64 %cap)
  ret i64 %e
cwd:
  %c = call i64 @__rg_pal_getcwd(i64 %buf, i64 %cap)
  ret i64 %c
names:
  %d = call i64 @__rg_pal_list_dir(i64 %p, i64 %n, i64 %buf, i64 %cap)
  ret i64 %d
}

; Those bytes whole, in a fresh block (freed by the caller); how many go to *size, none when the system gives an error.
; Another program or thread may change them between two asks, so what is too long for its block is asked again with twice
; the room it said, until it fits.
define internal i64 @rg_pal_bytes(i64 %kind, i64 %p, i64 %n, ptr %size) {
entry:
  br label %ask
ask:
  %cap = phi i64 [ 4096, %entry ], [ %cap2, %longer ]
  %buf = call i64 @rg_alloc(i64 %cap)
  %got = call i64 @rg_pal_fill(i64 %kind, i64 %p, i64 %n, i64 %buf, i64 %cap)
  %fits = icmp sle i64 %got, %cap
  br i1 %fits, label %done, label %longer
longer:
  call void @rg_free(i64 %buf)
  %cap2 = shl i64 %got, 1
  br label %ask
done:
  %bad = icmp slt i64 %got, 0
  %held = select i1 %bad, i64 0, i64 %got
  store i64 %held, ptr %size, align 8
  ret i64 %buf
}

; Whether the system can be asked for the file whose path is the n bytes at p: 0 when it can; -2 for an empty path, which
; names nothing; -36 for one of 4096 bytes or more, the most a system takes with its end; -22 for one that holds a 0,
; since a system reads a path up to there and would take another file for it. Every layer asks this of every path.
define i64 @rg_path_wrong(i64 %p, i64 %n) {
entry:
  %none = icmp eq i64 %n, 0
  br i1 %none, label %empty, label %some
empty:
  ret i64 -2
some:
  %over = icmp ugt i64 %n, 4095
  br i1 %over, label %long, label %read
long:
  ret i64 -36
read:
  %w = call i64 @rg_text_wrong(i64 %p, i64 %n)
  ret i64 %w
}

; Whether the n bytes at p can be given to a system as a text that ends in 0: 0 when they can; -22 when they hold a 0, since the
; system would read them up to there.
define i64 @rg_text_wrong(i64 %p, i64 %n) {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %next ]
  %more = icmp ult i64 %i, %n
  br i1 %more, label %body, label %fine
body:
  %a = add i64 %p, %i
  %b = call i64 @rg_ldb(i64 %a)
  %zero = icmp eq i64 %b, 0
  br i1 %zero, label %cut, label %next
next:
  %i1 = add i64 %i, 1
  br label %loop
cut:
  ret i64 -22
fine:
  ret i64 0
}

; ── Arguments, environment, working directory ────────────────

define i64 @rg_args_list() {
  %n = alloca i64, align 8
  %b = call i64 @rg_pal_bytes(i64 0, i64 0, i64 0, ptr %n)
  %len = load i64, ptr %n, align 8
  %xs = call i64 @rg_cstr_list(i64 %b, i64 %len)
  call void @rg_free(i64 %b)
  ret i64 %xs
}

define i64 @rg_cwd_text() {
  %n = alloca i64, align 8
  %b = call i64 @rg_pal_bytes(i64 2, i64 0, i64 0, ptr %n)
  %len = load i64, ptr %n, align 8
  %s = call i64 @rg_str_from(i64 %b, i64 %len)
  call void @rg_free(i64 %b)
  ret i64 %s
}

; The variables of the environment, by their name: those the process started with, then those `sys setenv` gave; a name
; given again takes the new text in its place. A table of names is four words: 0 the places of its index, 1 the index (a
; place holds the number of a variable plus 1, 0 when free; at most half are taken), 2 how many variables, 3 their
; entries, in the order they came. An entry is a block of the runtime and no value: 0 the length of the name, 1 that of
; the text, then the text, `NAME=value`, with a NUL after it. The table of the process is made when it is first asked,
; and one thread at a time reads or changes it.
@rg_env = internal global [4 x i64] zeroinitializer
@rg_env_lock = internal global i32 0
declare void @rg_lock(i64)
declare void @rg_unlock(i64)
declare void @rg_fill(i64, i8, i64)
declare i64 @rg_bytes_mixed(i64, i64, i64)

; The entry of the text that is the n bytes at p, then, when m is not -1, `=` and the m bytes at q. Its name ends at the
; first `=`, or with the text when it has none.
define internal i64 @rg_name_entry(i64 %p, i64 %n, i64 %q, i64 %m) {
entry:
  %more = icmp sge i64 %m, 0
  %m1 = add i64 %m, 1
  %extra = select i1 %more, i64 %m1, i64 0
  %total = add i64 %n, %extra
  %room = add i64 %total, 17
  %e = call i64 @rg_alloc(i64 %room)
  %d = add i64 %e, 16
  call void @rg_copy(i64 %d, i64 %p, i64 %n)
  br i1 %more, label %valued, label %named
valued:
  %eq = add i64 %d, %n
  call void @rg_stb(i64 %eq, i64 61)
  %v = add i64 %eq, 1
  call void @rg_copy(i64 %v, i64 %q, i64 %m)
  br label %named
named:
  %end = add i64 %d, %total
  call void @rg_stb(i64 %end, i64 0)
  %k = call i64 @rg_name_length(i64 %d, i64 %total)
  call void @rg_st(i64 %e, i64 %k)
  %la = add i64 %e, 8
  call void @rg_st(i64 %la, i64 %total)
  ret i64 %e
}

; The length of the name in the n bytes at d: up to the first `=`, all of them when there is none.
define internal i64 @rg_name_length(i64 %d, i64 %n) {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %next ]
  %end = icmp sge i64 %i, %n
  br i1 %end, label %done, label %body
body:
  %a = add i64 %d, %i
  %c = call i64 @rg_ldb(i64 %a)
  %eq = icmp eq i64 %c, 61
  br i1 %eq, label %done, label %next
next:
  %i1 = add i64 %i, 1
  br label %loop
done:
  ret i64 %i
}

; The place in the index of table t of the name of n bytes at p: the one that holds its number, or the free one it would
; take. The index has a free place.
define internal i64 @rg_name_place(i64 %t, i64 %p, i64 %n) {
entry:
  %cap = call i64 @rg_ld(i64 %t)
  %ia = add i64 %t, 8
  %index = call i64 @rg_ld(i64 %ia)
  %ea = add i64 %t, 24
  %entries = call i64 @rg_ld(i64 %ea)
  %mask = sub i64 %cap, 1
  %hash = call i64 @rg_bytes_mixed(i64 1469598103934665603, i64 %p, i64 %n)
  %at0 = and i64 %hash, %mask
  br label %probe
probe:
  %at = phi i64 [ %at0, %entry ], [ %at1, %next ]
  %off = shl i64 %at, 3
  %a = add i64 %index, %off
  %k = call i64 @rg_ld(i64 %a)
  %free = icmp eq i64 %k, 0
  br i1 %free, label %found, label %look
look:
  %k0 = sub i64 %k, 1
  %eo = shl i64 %k0, 3
  %ew = add i64 %entries, %eo
  %e = call i64 @rg_ld(i64 %ew)
  %kl = call i64 @rg_ld(i64 %e)
  %long = icmp eq i64 %kl, %n
  br i1 %long, label %same, label %next
same:
  %d = add i64 %e, 16
  %is = call i1 @rg_bytes_eq(i64 %d, i64 %p, i64 %n)
  br i1 %is, label %found, label %next
next:
  %at2 = add i64 %at, 1
  %at1 = and i64 %at2, %mask
  br label %probe
found:
  ret i64 %a
}

; Room in table t for one variable more: twice the places when half are taken, its entries as they were.
define internal void @rg_names_room(i64 %t) {
entry:
  %cap = call i64 @rg_ld(i64 %t)
  %ca = add i64 %t, 16
  %count = call i64 @rg_ld(i64 %ca)
  %twice = shl i64 %count, 1
  %tight = icmp uge i64 %twice, %cap
  br i1 %tight, label %grow, label %done
grow:
  %dbl = shl i64 %cap, 1
  %first = icmp eq i64 %cap, 0
  %ncap = select i1 %first, i64 64, i64 %dbl
  %ibytes = shl i64 %ncap, 3
  %index = call i64 @rg_alloc(i64 %ibytes)
  call void @rg_fill(i64 %index, i8 0, i64 %ibytes)
  %ebytes = shl i64 %ncap, 2
  %entries = call i64 @rg_alloc(i64 %ebytes)
  %ia = add i64 %t, 8
  %oldi = call i64 @rg_ld(i64 %ia)
  %ea = add i64 %t, 24
  %olde = call i64 @rg_ld(i64 %ea)
  %held = shl i64 %count, 3
  call void @rg_copy(i64 %entries, i64 %olde, i64 %held)
  call void @rg_st(i64 %t, i64 %ncap)
  call void @rg_st(i64 %ia, i64 %index)
  call void @rg_st(i64 %ea, i64 %entries)
  br i1 %first, label %done, label %loop
loop:
  %i = phi i64 [ 0, %grow ], [ %i1, %body ]
  %more = icmp ult i64 %i, %count
  br i1 %more, label %body, label %freed
body:
  %off = shl i64 %i, 3
  %w = add i64 %entries, %off
  %e = call i64 @rg_ld(i64 %w)
  %n = call i64 @rg_ld(i64 %e)
  %d = add i64 %e, 16
  %a = call i64 @rg_name_place(i64 %t, i64 %d, i64 %n)
  %i1 = add i64 %i, 1
  call void @rg_st(i64 %a, i64 %i1)
  br label %loop
freed:
  call void @rg_free(i64 %oldi)
  call void @rg_free(i64 %olde)
  br label %done
done:
  ret void
}

; Entry e (taken) in table t: after the others when its name is new; else in the place of the one of its name when `again`,
; and let go when not.
define internal void @rg_name_put(i64 %t, i64 %e, i1 %again) {
entry:
  call void @rg_names_room(i64 %t)
  %n = call i64 @rg_ld(i64 %e)
  %d = add i64 %e, 16
  %a = call i64 @rg_name_place(i64 %t, i64 %d, i64 %n)
  %k = call i64 @rg_ld(i64 %a)
  %ea = add i64 %t, 24
  %entries = call i64 @rg_ld(i64 %ea)
  %new = icmp eq i64 %k, 0
  br i1 %new, label %last, label %held
last:
  %ca = add i64 %t, 16
  %count = call i64 @rg_ld(i64 %ca)
  %lo = shl i64 %count, 3
  %lw = add i64 %entries, %lo
  call void @rg_st(i64 %lw, i64 %e)
  %count1 = add i64 %count, 1
  call void @rg_st(i64 %ca, i64 %count1)
  call void @rg_st(i64 %a, i64 %count1)
  ret void
held:
  %k0 = sub i64 %k, 1
  %ho = shl i64 %k0, 3
  %hw = add i64 %entries, %ho
  %old = call i64 @rg_ld(i64 %hw)
  %kept = select i1 %again, i64 %e, i64 %old
  %gone = select i1 %again, i64 %old, i64 %e
  call void @rg_st(i64 %hw, i64 %kept)
  call void @rg_free(i64 %gone)
  ret void
}

; The table of the process, whose lock is held: made from what the process started with when it is first asked. Of two
; texts of one name the first is the variable.
define internal i64 @rg_env_asked() {
entry:
  %nb = alloca i64, align 8
  %t = ptrtoint ptr @rg_env to i64
  %cap = call i64 @rg_ld(i64 %t)
  %made = icmp ne i64 %cap, 0
  br i1 %made, label %done, label %make
make:
  call void @rg_names_room(i64 %t)
  %b = call i64 @rg_pal_bytes(i64 1, i64 0, i64 0, ptr %nb)
  %len = load i64, ptr %nb, align 8
  %end = add i64 %b, %len
  br label %loop
loop:
  %p = phi i64 [ %b, %make ], [ %p2, %body ]
  %more = icmp ult i64 %p, %end
  br i1 %more, label %body, label %read
body:
  %l = call i64 @rg_cstrlen2(i64 %p)
  %e = call i64 @rg_name_entry(i64 %p, i64 %l, i64 0, i64 -1)
  call void @rg_name_put(i64 %t, i64 %e, i1 false)
  %p1 = add i64 %p, %l
  %p2 = add i64 %p1, 1
  br label %loop
read:
  call void @rg_free(i64 %b)
  br label %done
done:
  ret i64 %t
}

; The value of the variable whose name is the String k, or 0 when it is not set.
define internal i64 @rg_env_lookup(i64 %k) {
entry:
  %lock = ptrtoint ptr @rg_env_lock to i64
  %kd = call i64 @rg_str_data(i64 %k)
  %kl = call i64 @rg_slen(i64 %k)
  call void @rg_lock(i64 %lock)
  %t = call i64 @rg_env_asked()
  %a = call i64 @rg_name_place(i64 %t, i64 %kd, i64 %kl)
  %i = call i64 @rg_ld(i64 %a)
  %none = icmp eq i64 %i, 0
  br i1 %none, label %unset, label %found
found:
  %ea = add i64 %t, 24
  %entries = call i64 @rg_ld(i64 %ea)
  %i0 = sub i64 %i, 1
  %off = shl i64 %i0, 3
  %w = add i64 %entries, %off
  %e = call i64 @rg_ld(i64 %w)
  %la = add i64 %e, 8
  %l = call i64 @rg_ld(i64 %la)
  %valued = icmp ugt i64 %l, %kl
  br i1 %valued, label %value, label %unset
value:
  %skip = add i64 %kl, 17
  %d = add i64 %e, %skip
  %n0 = sub i64 %l, %kl
  %n = sub i64 %n0, 1
  %v = call i64 @rg_str_from(i64 %d, i64 %n)
  call void @rg_unlock(i64 %lock)
  ret i64 %v
unset:
  call void @rg_unlock(i64 %lock)
  ret i64 0
}

; Whether the process has a variable whose name is the n bytes at p.
define i1 @rg_env_named(ptr %p, i64 %n) {
  %lock = ptrtoint ptr @rg_env_lock to i64
  %d = ptrtoint ptr %p to i64
  call void @rg_lock(i64 %lock)
  %t = call i64 @rg_env_asked()
  %a = call i64 @rg_name_place(i64 %t, i64 %d, i64 %n)
  %i = call i64 @rg_ld(i64 %a)
  call void @rg_unlock(i64 %lock)
  %has = icmp ne i64 %i, 0
  ret i1 %has
}

; Whether the n bytes at p name a variable of the environment: a text that is not empty, with no `=`, where its value would begin, and no 0.
define i1 @rg_names_variable(i64 %p, i64 %n) {
entry:
  %w = call i64 @rg_text_wrong(i64 %p, i64 %n)
  %whole = icmp eq i64 %w, 0
  %some = icmp ne i64 %n, 0
  %may = and i1 %whole, %some
  br i1 %may, label %loop, label %no
loop:
  %i = phi i64 [ 0, %entry ], [ %i1, %next ]
  %more = icmp ult i64 %i, %n
  br i1 %more, label %body, label %yes
body:
  %a = add i64 %p, %i
  %c = call i64 @rg_ldb(i64 %a)
  %eq = icmp eq i64 %c, 61
  br i1 %eq, label %no, label %next
next:
  %i1 = add i64 %i, 1
  br label %loop
yes:
  ret i1 true
no:
  ret i1 false
}

; setenv (key, value): both left alone.
define void @rg_env_put(i64 %k, i64 %v) {
  %lock = ptrtoint ptr @rg_env_lock to i64
  %kd = call i64 @rg_str_data(i64 %k)
  %kl = call i64 @rg_slen(i64 %k)
  %vd = call i64 @rg_str_data(i64 %v)
  %vl = call i64 @rg_slen(i64 %v)
  %e = call i64 @rg_name_entry(i64 %kd, i64 %kl, i64 %vd, i64 %vl)
  call void @rg_lock(i64 %lock)
  %t = call i64 @rg_env_asked()
  call void @rg_name_put(i64 %t, i64 %e, i1 true)
  call void @rg_unlock(i64 %lock)
  ret void
}

define i64 @rg_env_text(i64 %k) {
entry:
  %v = call i64 @rg_env_lookup(i64 %k)
  %none = icmp eq i64 %v, 0
  br i1 %none, label %empty, label %done
empty:
  %e = call i64 @rg_empty()
  ret i64 %e
done:
  ret i64 %v
}

; hasenv (key): True when the variable is set, also when its value is empty (`TZ=""`);
; `sys getenv` gives "" for an empty and for an unset variable alike.
define i64 @rg_env_has(i64 %k) {
entry:
  %v = call i64 @rg_env_lookup(i64 %k)
  %none = icmp eq i64 %v, 0
  br i1 %none, label %no, label %yes
yes:
  %d = call i64 @rg_drop(i64 %v)
  ret i64 6
no:
  ret i64 2
}


; ── Files ────────────────────────────────────────────────────

@rg_msg_short = private constant [69 x i8] c"a file could not be read to its end: the system refused it, by error "

; The whole content of the open file fd as a String. A file whose first read is refused, as a folder's is, cannot be read: "", as one that cannot be opened. One
; refused after some of it came would be taken for a shorter file, so the program ends there and says why.
define internal i64 @rg_read_all(i64 %fd) {
entry:
  %buf = alloca [3 x i64], align 8
  %b = ptrtoint ptr %buf to i64
  call void @rg_buf_init(i64 %b, i64 4096)
  br label %loop
loop:
  %la = add i64 %b, 8
  %l0 = call i64 @rg_ld(i64 %la)
  %dst = call i64 @rg_buf_reserve(i64 %b, i64 65536)
  %n = call i64 @rg_idle_read(i64 %fd, i64 %dst, i64 65536)
  %got = icmp sgt i64 %n, 0
  %k = select i1 %got, i64 %n, i64 0
  %l1 = add i64 %l0, %k
  call void @rg_st(i64 %la, i64 %l1)
  br i1 %got, label %loop, label %done
done:
  %failed = icmp slt i64 %n, 0
  %some = icmp sgt i64 %l0, 0
  %short = and i1 %failed, %some
  br i1 %short, label %stop, label %whole
stop:
  %why = sub i64 0, %n
  call void @rg_fatal_count(ptr @rg_msg_short, i64 69, i64 %why, ptr @rg_msg_short, i64 0)
  unreachable
whole:
  %s = call i64 @rg_buf_str(i64 %b)
  ret i64 %s
}

; read file (path): the content, or "" when the file cannot be read (`rg_read_all`).
; @implements FR-VM-001
define i64 @rg_read_file_text(i64 %path) {
entry:
  %pd = call i64 @rg_str_data(i64 %path)
  %pl = call i64 @rg_slen(i64 %path)
  %fd = call i64 @__rg_pal_open(i64 %pd, i64 %pl, i64 0, i64 0)
  %bad = icmp slt i64 %fd, 0
  br i1 %bad, label %empty, label %read
empty:
  %e = call i64 @rg_empty()
  ret i64 %e
read:
  %s = call i64 @rg_read_all(i64 %fd)
  %c = call i64 @__rg_pal_close(i64 %fd)
  ret i64 %s
}

; Write all n bytes at d to fd; the bytes written, or -errno when none was.
define i64 @rg_write_fd_all(i64 %fd, i64 %d, i64 %n) {
  %w = call { i64, i64 } @rg_bytes_put(i64 %fd, i64 %d, i64 %n)
  %done = extractvalue { i64, i64 } %w, 0
  %why = extractvalue { i64, i64 } %w, 1
  %some = icmp sgt i64 %done, 0
  %r = select i1 %some, i64 %done, i64 %why
  ret i64 %r
}

; The n bytes at d written to fd until all are or the system refuses, as a part taken is not an end: how many it took, and 0 or the -errno it stopped with. A system that
; takes none and names no error counts as one that cannot write (5).
define internal { i64, i64 } @rg_bytes_put(i64 %fd, i64 %d, i64 %n) {
entry:
  br label %loop
loop:
  %done = phi i64 [ 0, %entry ], [ %done1, %more ]
  %left = sub i64 %n, %done
  %all = icmp sle i64 %left, 0
  br i1 %all, label %end, label %write
write:
  %p = add i64 %d, %done
  %w = call i64 @__rg_pal_write(i64 %fd, i64 %p, i64 %left)
  %some = icmp sgt i64 %w, 0
  br i1 %some, label %more, label %refused
more:
  %done1 = add i64 %done, %w
  br label %loop
refused:
  %none = icmp eq i64 %w, 0
  %said = select i1 %none, i64 -5, i64 %w
  br label %end
end:
  %why = phi i64 [ 0, %loop ], [ %said, %refused ]
  %r0 = insertvalue { i64, i64 } undef, i64 %done, 0
  %r = insertvalue { i64, i64 } %r0, i64 %why, 1
  ret { i64, i64 } %r
}

; The flags of a `sys open mode` text, by its bytes as a number, the first the lowest: "r", "w", "a", "rw", "w+" and "a+" are the modes (FR-COMP-007 point 1), and -22, "no such argument",
; is the answer to any other text. A flag is 1 to write, 2 to read and write, 64 to make the file, 512 to empty it, 1024 to write at its end.
define i64 @rg_mode_flags(i64 %m) {
entry:
  %l = call i64 @rg_slen(i64 %m)
  switch i64 %l, label %none [ i64 1, label %one
                               i64 2, label %two ]
one:
  %d = call i64 @rg_str_data(i64 %m)
  %c = call i64 @rg_ldb(i64 %d)
  br label %known
two:
  %e = call i64 @rg_str_data(i64 %m)
  %c0 = call i64 @rg_ldb(i64 %e)
  %e1 = add i64 %e, 1
  %c1 = call i64 @rg_ldb(i64 %e1)
  %high = shl i64 %c1, 8
  %both = or i64 %c0, %high
  br label %known
known:
  %word = phi i64 [ %c, %one ], [ %both, %two ]
  switch i64 %word, label %none [ i64 114, label %read
                                  i64 119, label %write
                                  i64 97, label %append
                                  i64 30578, label %change
                                  i64 11127, label %renew
                                  i64 11105, label %extend ]
read:
  ret i64 0
write:
  ret i64 577
append:
  ret i64 1089
change:
  ret i64 2
renew:
  ret i64 578
extend:
  ret i64 1090
none:
  ret i64 -22
}

; read fd (fd, max): a String of at most max bytes; "" at the end or on error (FR-COMP-007 point 1).
define i64 @rg_read_fd_text(i64 %fd, i64 %max) {
entry:
  %pos = icmp sgt i64 %max, 0
  %m = select i1 %pos, i64 %max, i64 0
  %s = call i64 @rg_str_alloc_n(i64 %m)
  %d = call i64 @rg_str_data(i64 %s)
  %n = call i64 @rg_idle_read(i64 %fd, i64 %d, i64 %m)
  %neg = icmp slt i64 %n, 0
  %got = select i1 %neg, i64 0, i64 %n
  call void @rg_str_set_len(i64 %s, i64 %got)
  ret i64 %s
}

declare i64 @rg_str_alloc(i64, i64)
declare void @rg_str_set_len(i64, i64)

define internal i64 @rg_str_alloc_n(i64 %n) {
  %s = call i64 @rg_str_alloc(i64 %n, i64 %n)
  ret i64 %s
}

; ── Folders and status ───────────────────────────────────────

; The names of the folder at path, sorted by bytes; [] when it cannot be read.
define i64 @rg_dir_names(i64 %path) {
  %n = alloca i64, align 8
  %pd = call i64 @rg_str_data(i64 %path)
  %pl = call i64 @rg_slen(i64 %path)
  %b = call i64 @rg_pal_bytes(i64 3, i64 %pd, i64 %pl, ptr %n)
  %len = load i64, ptr %n, align 8
  %xs = call i64 @rg_cstr_list(i64 %b, i64 %len)
  call void @rg_free(i64 %b)
  %ys = call i64 @rg_sort_by(i64 %xs, i64 %xs, i64 1)
  %d = call i64 @rg_drop(i64 %xs)
  ret i64 %ys
}


@rg_k_file = private constant [4 x i8] c"file"
@rg_k_dir = private constant [3 x i8] c"dir"
@rg_k_link = private constant [4 x i8] c"link"
@rg_k_fifo = private constant [4 x i8] c"fifo"
@rg_k_sock = private constant [4 x i8] c"sock"
@rg_k_block = private constant [5 x i8] c"block"
@rg_k_char = private constant [4 x i8] c"char"

define internal i64 @rg_kind_name(i64 %k) {
entry:
  switch i64 %k, label %none [ i64 1, label %file
                               i64 2, label %dir
                               i64 3, label %link
                               i64 4, label %fifo
                               i64 5, label %sock
                               i64 6, label %block
                               i64 7, label %char ]
file:
  %a = call i64 @rg_str_from(i64 ptrtoint (ptr @rg_k_file to i64), i64 4)
  ret i64 %a
dir:
  %b = call i64 @rg_str_from(i64 ptrtoint (ptr @rg_k_dir to i64), i64 3)
  ret i64 %b
link:
  %c = call i64 @rg_str_from(i64 ptrtoint (ptr @rg_k_link to i64), i64 4)
  ret i64 %c
fifo:
  %d = call i64 @rg_str_from(i64 ptrtoint (ptr @rg_k_fifo to i64), i64 4)
  ret i64 %d
sock:
  %e = call i64 @rg_str_from(i64 ptrtoint (ptr @rg_k_sock to i64), i64 4)
  ret i64 %e
block:
  %f = call i64 @rg_str_from(i64 ptrtoint (ptr @rg_k_block to i64), i64 5)
  ret i64 %f
char:
  %g = call i64 @rg_str_from(i64 ptrtoint (ptr @rg_k_char to i64), i64 4)
  ret i64 %g
none:
  %h = call i64 @rg_empty()
  ret i64 %h
}

; file lstat (path): (exists, kind, mode, links, size, owner, group, mtime,
; link target). Owner and group are "" where the system does not give them.
define i64 @rg_path_status(i64 %path) {
entry:
  %st = alloca [5 x i64], align 8
  %vals = alloca [9 x i64], align 8
  %pd = call i64 @rg_str_data(i64 %path)
  %pl = call i64 @rg_slen(i64 %path)
  %sa = ptrtoint ptr %st to i64
  %r = call i64 @__rg_pal_stat(i64 %pd, i64 %pl, i64 %sa)
  %ok = icmp eq i64 %r, 0
  %k = load i64, ptr %st, align 8
  %p1 = getelementptr inbounds [5 x i64], ptr %st, i64 0, i64 1
  %nl = load i64, ptr %p1, align 8
  %p2 = getelementptr inbounds [5 x i64], ptr %st, i64 0, i64 2
  %sz = load i64, ptr %p2, align 8
  %p3 = getelementptr inbounds [5 x i64], ptr %st, i64 0, i64 3
  %mt = load i64, ptr %p3, align 8
  %p4 = getelementptr inbounds [5 x i64], ptr %st, i64 0, i64 4
  %md = load i64, ptr %p4, align 8
  %kk = select i1 %ok, i64 %k, i64 0
  %nl2 = select i1 %ok, i64 %nl, i64 0
  %sz2 = select i1 %ok, i64 %sz, i64 0
  %mt2 = select i1 %ok, i64 %mt, i64 0
  %md2 = select i1 %ok, i64 %md, i64 0
  %islink = icmp eq i64 %kk, 3
  br i1 %islink, label %target, label %notarget
target:
  %tb = call i64 @rg_alloc(i64 4096)
  %tn = call i64 @__rg_pal_readlink(i64 %pd, i64 %pl, i64 %tb, i64 4096)
  %tneg = icmp slt i64 %tn, 0
  %tl = select i1 %tneg, i64 0, i64 %tn
  %ts = call i64 @rg_str_from(i64 %tb, i64 %tl)
  call void @rg_free(i64 %tb)
  br label %build
notarget:
  %te = call i64 @rg_empty()
  br label %build
build:
  %tgt = phi i64 [ %ts, %target ], [ %te, %notarget ]
  %ex = call i64 @rg_bool(i1 %ok)
  store i64 %ex, ptr %vals, align 8
  %kn = call i64 @rg_kind_name(i64 %kk)
  %v1 = getelementptr inbounds [9 x i64], ptr %vals, i64 0, i64 1
  store i64 %kn, ptr %v1, align 8
  %mdi = call i64 @rg_box_int(i64 %md2)
  %v2 = getelementptr inbounds [9 x i64], ptr %vals, i64 0, i64 2
  store i64 %mdi, ptr %v2, align 8
  %nli = call i64 @rg_box_int(i64 %nl2)
  %v3 = getelementptr inbounds [9 x i64], ptr %vals, i64 0, i64 3
  store i64 %nli, ptr %v3, align 8
  %szi = call i64 @rg_box_int(i64 %sz2)
  %v4 = getelementptr inbounds [9 x i64], ptr %vals, i64 0, i64 4
  store i64 %szi, ptr %v4, align 8
  %ow = call i64 @rg_empty()
  %v5 = getelementptr inbounds [9 x i64], ptr %vals, i64 0, i64 5
  store i64 %ow, ptr %v5, align 8
  %gr = call i64 @rg_empty()
  %v6 = getelementptr inbounds [9 x i64], ptr %vals, i64 0, i64 6
  store i64 %gr, ptr %v6, align 8
  %mti = call i64 @rg_box_int(i64 %mt2)
  %v7 = getelementptr inbounds [9 x i64], ptr %vals, i64 0, i64 7
  store i64 %mti, ptr %v7, align 8
  %v8 = getelementptr inbounds [9 x i64], ptr %vals, i64 0, i64 8
  store i64 %tgt, ptr %v8, align 8
  %t = call i64 @rg_tuple_of(ptr %vals, i64 9)
  ret i64 %t
}

; ── Deadlines (`with timeout`, FR-COMP-007) ──────────────────
; The limit in force of a thread lies in its record (416): the block of the innermost `with timeout` the thread is in, 0 outside every one. The block has two
; words: when the limit ends, in monotonic ms, the earlier of its own end and of the one around it; and the block of the one around it. So there is no
; bound on how deep they nest, and a thread sees no limit of another, but of a range: who takes places of one has, while it does
; them, the limit of the thread that offered it (`rg_take_run`, ranges.ll), which leaves its `with timeout` after its range has ended.
declare i64 @rg_slot()
declare ptr @rg_rec_limit(i64)

define i64 @rg_limit_here() {
  %s = call i64 @rg_slot()
  %p = call ptr @rg_rec_limit(i64 %s)
  %l = load i64, ptr %p, align 8
  ret i64 %l
}

define void @rg_limit_set(i64 %l) {
  %s = call i64 @rg_slot()
  %p = call ptr @rg_rec_limit(i64 %s)
  store i64 %l, ptr %p, align 8
  ret void
}

define i64 @rg_now_ms() {
  %ns = call i64 @__rg_pal_clock_ns(i64 0)
  %ms = sdiv i64 %ns, 1000000
  ret i64 %ms
}

; When the limit in force ends, in monotonic ms; 0 where none is (`sys deadline ms`).
define i64 @rg_deadline() {
entry:
  %l = call i64 @rg_limit_here()
  %none = icmp eq i64 %l, 0
  br i1 %none, label %free, label %held
held:
  %end = call i64 @rg_ld(i64 %l)
  ret i64 %end
free:
  ret i64 0
}

define i64 @rg_timeout_enter(i64 %ms) {
entry:
  %now = call i64 @rg_now_ms()
  %own = call i64 @llvm.sadd.sat.i64(i64 %now, i64 %ms)
  %outer = call i64 @rg_limit_here()
  %none = icmp eq i64 %outer, 0
  br i1 %none, label %put, label %nested
nested:
  %oe = call i64 @rg_ld(i64 %outer)
  %first = call i64 @llvm.smin.i64(i64 %oe, i64 %own)
  br label %put
put:
  %end = phi i64 [ %own, %entry ], [ %first, %nested ]
  %l = call i64 @rg_alloc(i64 16)
  call void @rg_st(i64 %l, i64 %end)
  %oa = add i64 %l, 8
  call void @rg_st(i64 %oa, i64 %outer)
  call void @rg_limit_set(i64 %l)
  ret i64 0
}

; The limit in force ends with its `with timeout`, and the one around it is in force: the compiler writes one exit for each entry (middle/lower).
define void @rg_timeout_exit() {
  %l = call i64 @rg_limit_here()
  %oa = add i64 %l, 8
  %outer = call i64 @rg_ld(i64 %oa)
  call void @rg_limit_set(i64 %outer)
  call void @rg_free(i64 %l)
  ret void
}

declare i64 @llvm.sadd.sat.i64(i64, i64)
declare i64 @llvm.ssub.sat.i64(i64, i64)
declare i64 @llvm.smin.i64(i64, i64)
declare i64 @llvm.smax.i64(i64, i64)

; The ms left before the active deadline (at least 0), or -1 without one.
define i64 @rg_remaining_ms() {
entry:
  %in = call i64 @rg_limit_here()
  %free = icmp eq i64 %in, 0
  br i1 %free, label %none, label %left
left:
  %d = call i64 @rg_ld(i64 %in)
  %now = call i64 @rg_now_ms()
  %l = call i64 @llvm.ssub.sat.i64(i64 %d, i64 %now)
  %r = call i64 @llvm.smax.i64(i64 %l, i64 0)
  ret i64 %r
none:
  ret i64 -1
}

; ── Folders made whole ───────────────────────────────────────

; mkdir of the n bytes at p; when a parent folder is missing (-2) the parents
; are made first, from the left, and the folder again (as `mkdir -p`).
define i64 @rg_mkdir_all(i64 %p, i64 %n, i64 %mode) {
entry:
  %r0 = call i64 @__rg_pal_mkdir(i64 %p, i64 %n, i64 %mode)
  %noent = icmp eq i64 %r0, -2
  br i1 %noent, label %loop, label %done
loop:
  %i = phi i64 [ 1, %entry ], [ %i1, %next ]
  %in = icmp slt i64 %i, %n
  br i1 %in, label %look, label %last
look:
  %a = add i64 %p, %i
  %c = call i64 @rg_ldb(i64 %a)
  %slash = icmp eq i64 %c, 47
  br i1 %slash, label %make, label %next
make:
  %x = call i64 @__rg_pal_mkdir(i64 %p, i64 %i, i64 %mode)
  br label %next
next:
  %i1 = add i64 %i, 1
  br label %loop
last:
  %r1 = call i64 @__rg_pal_mkdir(i64 %p, i64 %n, i64 %mode)
  br label %done
done:
  %r = phi i64 [ %r0, %entry ], [ %r1, %last ]
  ret i64 %r
}

; Whether the n bytes at p lead to a folder, through a link too: only a folder has a place `.` in it.
define i1 @rg_leads_to_folder(i64 %p, i64 %n) {
  %st = alloca [5 x i64], align 8
  %sa = ptrtoint ptr %st to i64
  %n2 = add i64 %n, 2
  %b = call i64 @rg_alloc(i64 %n2)
  call void @rg_copy(i64 %b, i64 %p, i64 %n)
  %e = add i64 %b, %n
  call void @rg_stb(i64 %e, i64 47)
  %e1 = add i64 %e, 1
  call void @rg_stb(i64 %e1, i64 46)
  %r = call i64 @__rg_pal_stat(i64 %b, i64 %n2, i64 %sa)
  call void @rg_free(i64 %b)
  %is = icmp eq i64 %r, 0
  ret i1 %is
}

; ── The environment of a child process ───────────────────────
; The variables a child gets: those of this process, then `extra` (a List of `NAME=value` Strings, borrowed), the later
; text of a name in the place of the one before. The result is a block with a table of C strings that ends in 0 and the
; strings after it; the caller frees it with rg_free.
define i64 @rg_env_table(i64 %extra) {
entry:
  %own = alloca [4 x i64], align 8
  store [4 x i64] zeroinitializer, ptr %own, align 8
  %c = ptrtoint ptr %own to i64
  call void @rg_names_room(i64 %c)
  %lock = ptrtoint ptr @rg_env_lock to i64
  call void @rg_lock(i64 %lock)
  %t = call i64 @rg_env_asked()
  %na = add i64 %t, 16
  %n = call i64 @rg_ld(i64 %na)
  %ta = add i64 %t, 24
  %from = call i64 @rg_ld(i64 %ta)
  br label %held
held:
  %i = phi i64 [ 0, %entry ], [ %i1, %copy ]
  %hm = icmp ult i64 %i, %n
  br i1 %hm, label %copy, label %let
copy:
  %ho = shl i64 %i, 3
  %hw = add i64 %from, %ho
  %he = call i64 @rg_ld(i64 %hw)
  %hla = add i64 %he, 8
  %hl = call i64 @rg_ld(i64 %hla)
  %hd = add i64 %he, 16
  %hc = call i64 @rg_name_entry(i64 %hd, i64 %hl, i64 0, i64 -1)
  call void @rg_name_put(i64 %c, i64 %hc, i1 true)
  %i1 = add i64 %i, 1
  br label %held
let:
  call void @rg_unlock(i64 %lock)
  %m = call i64 @rg_llen(i64 %extra)
  br label %given
given:
  %j = phi i64 [ 0, %let ], [ %j1, %add ]
  %gm = icmp slt i64 %j, %m
  br i1 %gm, label %add, label %laid
add:
  %xa = call i64 @rg_list_at(i64 %extra, i64 %j)
  %x = call i64 @rg_ld(i64 %xa)
  %xd = call i64 @rg_str_data(i64 %x)
  %xl = call i64 @rg_slen(i64 %x)
  %xe = call i64 @rg_name_entry(i64 %xd, i64 %xl, i64 0, i64 -1)
  call void @rg_name_put(i64 %c, i64 %xe, i1 true)
  %j1 = add i64 %j, 1
  br label %given
laid:
  %r = call i64 @rg_names_laid(i64 %c)
  ret i64 %r
}

; Table c as the block a child gets; the table is let go.
define internal i64 @rg_names_laid(i64 %c) {
entry:
  %na = add i64 %c, 16
  %n = call i64 @rg_ld(i64 %na)
  %ea = add i64 %c, 24
  %entries = call i64 @rg_ld(i64 %ea)
  br label %size
size:
  %i = phi i64 [ 0, %entry ], [ %i1, %one ]
  %s = phi i64 [ 0, %entry ], [ %s2, %one ]
  %more = icmp ult i64 %i, %n
  br i1 %more, label %one, label %made
one:
  %io = shl i64 %i, 3
  %iw = add i64 %entries, %io
  %ie = call i64 @rg_ld(i64 %iw)
  %ila = add i64 %ie, 8
  %il = call i64 @rg_ld(i64 %ila)
  %s1 = add i64 %s, %il
  %s2 = add i64 %s1, 1
  %i1 = add i64 %i, 1
  br label %size
made:
  %n1 = add i64 %n, 1
  %tb = shl i64 %n1, 3
  %all = add i64 %tb, %s
  %blk = call i64 @rg_alloc(i64 %all)
  %text = add i64 %blk, %tb
  br label %loop
loop:
  %j = phi i64 [ 0, %made ], [ %j1, %put ]
  %at = phi i64 [ %text, %made ], [ %at1, %put ]
  %jm = icmp ult i64 %j, %n
  %jo = shl i64 %j, 3
  %w = add i64 %blk, %jo
  br i1 %jm, label %put, label %done
put:
  %ew = add i64 %entries, %jo
  %e = call i64 @rg_ld(i64 %ew)
  %la = add i64 %e, 8
  %l0 = call i64 @rg_ld(i64 %la)
  %l = add i64 %l0, 1
  %d = add i64 %e, 16
  call void @rg_copy(i64 %at, i64 %d, i64 %l)
  call void @rg_st(i64 %w, i64 %at)
  call void @rg_free(i64 %e)
  %at1 = add i64 %at, %l
  %j1 = add i64 %j, 1
  br label %loop
done:
  call void @rg_st(i64 %w, i64 0)
  %xa = add i64 %c, 8
  %index = call i64 @rg_ld(i64 %xa)
  call void @rg_free(i64 %index)
  call void @rg_free(i64 %entries)
  ret i64 %blk
}

; ── Real to Int (FR-COMP-027) ────────────────────────────────
; The Real v (borrowed) as an Int. mode 0 drops the
; fraction, 1 rounds to the nearest (a half goes away from zero), 2 is floor,
; 3 is ceil. Total: out of range gives the nearest end of the Int range, a
; value that is not a number gives 0. Above 2^53 every Real is whole, so the
; fraction is only looked at below that.
; @implements FR-COMP-027
declare i64 @llvm.fptosi.sat.i64.f64(double)
declare double @llvm.fabs.f64(double)

define i64 @rg_real_int(i64 %bits, i64 %mode) {
entry:
  %x = bitcast i64 %bits to double
  %t = call i64 @llvm.fptosi.sat.i64.f64(double %x)
  %tf = sitofp i64 %t to double
  %ax = call double @llvm.fabs.f64(double %x)
  %small = fcmp olt double %ax, 9007199254740992.0
  %diff = fsub double %x, %tf
  switch i64 %mode, label %done [ i64 1, label %round
                                  i64 2, label %floor
                                  i64 3, label %ceil ]
round:
  %up = fcmp oge double %diff, 0.5
  %dn = fcmp ole double %diff, -0.5
  %r1 = select i1 %up, i64 1, i64 0
  %r2 = select i1 %dn, i64 -1, i64 %r1
  br label %adj
floor:
  %neg = fcmp olt double %diff, 0.0
  %f1 = select i1 %neg, i64 -1, i64 0
  br label %adj
ceil:
  %pos = fcmp ogt double %diff, 0.0
  %c1 = select i1 %pos, i64 1, i64 0
  br label %adj
adj:
  %delta = phi i64 [ %r2, %round ], [ %f1, %floor ], [ %c1, %ceil ]
  %use = select i1 %small, i64 %delta, i64 0
  %t2 = add i64 %t, %use
  br label %done
done:
  %res = phi i64 [ %t, %entry ], [ %t2, %adj ]
  %r = call i64 @rg_box_int(i64 %res)
  ret i64 %r
}

; file put (path, data): the file of that path holds the bytes of the text or the Tensor[U8] and nothing else: 0, or the
; number of the error (`-errno` of the PAL, with no sign) of the first step the system refuses: to open it, to take the bytes, to
; close it (`rg_bytes_put` says how all are written).
define i64 @rg_file_put(i64 %path, i64 %data) {
entry:
  %dp = alloca i64, align 8
  %np = alloca i64, align 8
  %b = call i1 @rg_bytes_of(i64 %data, ptr %dp, ptr %np)
  %d = load i64, ptr %dp, align 8
  %n = load i64, ptr %np, align 8
  %pd = call i64 @rg_str_data(i64 %path)
  %pl = call i64 @rg_slen(i64 %path)
  %fd = call i64 @__rg_pal_open(i64 %pd, i64 %pl, i64 577, i64 438)
  %shut = icmp slt i64 %fd, 0
  br i1 %shut, label %said, label %write
write:
  %w = call { i64, i64 } @rg_bytes_put(i64 %fd, i64 %d, i64 %n)
  %why = extractvalue { i64, i64 } %w, 1
  %c = call i64 @__rg_pal_close(i64 %fd)
  %whole = icmp eq i64 %why, 0
  %bad = icmp slt i64 %c, 0
  %last = select i1 %bad, i64 %c, i64 0
  %end = select i1 %whole, i64 %last, i64 %why
  br label %said
said:
  %e = phi i64 [ %fd, %entry ], [ %end, %write ]
  %r = sub i64 0, %e
  %v = call i64 @rg_box_int(i64 %r)
  ret i64 %v
}
