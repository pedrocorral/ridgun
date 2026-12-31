; ============================================================
; tests/runtime/told.ll
; How a check of the runtime written in LLVM says what it found: the text of what was asked, with the value it got and the one it must be.
; A check that fails without them leaves nobody anything to look for. It is read before the file of the check (run-threads.sh, run-range-rows.sh),
; which declares `__rg_pal_write`.
; ============================================================

@why_begin = private constant [7 x i8] c"      \00"
@why_is = private constant [3 x i8] c": \00"
@why_and = private constant [3 x i8] c", \00"
@why_end = private constant [2 x i8] c"\0A\00"
@why_minus = private constant [2 x i8] c"-\00"
declare i64 @llvm.abs.i64(i64, i1)

; Writes a number in decimal, with its sign when it is below 0.
define internal void @number_said(i64 %n) {
entry:
  %buf = alloca [24 x i8], align 8
  %below = icmp slt i64 %n, 0
  br i1 %below, label %sign, label %whole
sign:
  call void @text_said(ptr @why_minus)
  br label %whole
whole:
  %size = call i64 @llvm.abs.i64(i64 %n, i1 false)
  br label %digit
digit:
  %v = phi i64 [ %size, %whole ], [ %q, %digit ]
  %i = phi i64 [ 23, %whole ], [ %i1, %digit ]
  %q = udiv i64 %v, 10
  %r = urem i64 %v, 10
  %ch = add i64 %r, 48
  %c8 = trunc i64 %ch to i8
  %dp = getelementptr i8, ptr %buf, i64 %i
  store i8 %c8, ptr %dp, align 1
  %i1 = sub i64 %i, 1
  %more = icmp ne i64 %q, 0
  br i1 %more, label %digit, label %out
out:
  %from = getelementptr i8, ptr %buf, i64 %i
  %fa = ptrtoint ptr %from to i64
  %len = sub i64 24, %i
  %w1 = call i64 @__rg_pal_write(i64 1, i64 %fa, i64 %len)
  ret void
}

; What a part of the test found that is not as it must be, on a line of its own under no name of a part: a part that fails has said why.
define internal void @wrong(ptr %text, i64 %a, i64 %b) {
  call void @text_said(ptr @why_begin)
  call void @text_said(ptr %text)
  call void @text_said(ptr @why_is)
  call void @number_said(i64 %a)
  call void @text_said(ptr @why_and)
  call void @number_said(i64 %b)
  call void @text_said(ptr @why_end)
  ret void
}

; Whether something holds; said with two values when it does not.
define internal i1 @holds(i1 %ok, ptr %text, i64 %a, i64 %b) {
  br i1 %ok, label %done, label %not
not:
  call void @wrong(ptr %text, i64 %a, i64 %b)
  br label %done
done:
  ret i1 %ok
}

; Whether a number is the one it must be.
define internal i1 @must(ptr %text, i64 %got, i64 %want) {
  %same = icmp eq i64 %got, %want
  %ok = call i1 @holds(i1 %same, ptr %text, i64 %got, i64 %want)
  ret i1 %ok
}

; Writes a text that ends with a zero.
define internal void @text_said(ptr %text) {
entry:
  br label %one
one:
  %i = phi i64 [ 0, %entry ], [ %i1, %one ]
  %p = getelementptr i8, ptr %text, i64 %i
  %c = load i8, ptr %p, align 1
  %i1 = add i64 %i, 1
  %end = icmp eq i8 %c, 0
  br i1 %end, label %out, label %one
out:
  %a = ptrtoint ptr %text to i64
  %w = call i64 @__rg_pal_write(i64 1, i64 %a, i64 %i)
  ret void
}
