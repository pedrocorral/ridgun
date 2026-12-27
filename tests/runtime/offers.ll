; Stands before `rg_range_offered` in a program linked with `--wrap=rg_range_offered`: each range offered writes one letter on the error output, so a test
; counts them by the length of that text (run-processors.sh).
declare i64 @__real_rg_range_offered(i64, i64, i64, i64)
declare i64 @__rg_pal_write(i64, i64, i64)
@letter = private constant [1 x i8] c"o"

define i64 @__wrap_rg_range_offered(i64 %lo, i64 %hi, i64 %waits, i64 %f) {
  %w = call i64 @__rg_pal_write(i64 2, i64 ptrtoint (ptr @letter to i64), i64 1)
  %h = call i64 @__real_rg_range_offered(i64 %lo, i64 %hi, i64 %waits, i64 %f)
  ret i64 %h
}
