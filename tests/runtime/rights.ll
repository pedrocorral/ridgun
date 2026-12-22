; ============================================================
; tests/runtime/rights.ll
; A program that writes one byte at `rights_place`, a name the link gives (FR-COMP-049 AC-3, AC-4): the
; byte of a constant, the code of the program, or a word a run may write. It says `written` when the
; write went through.
; ============================================================
target triple = "x86_64-unknown-linux-gnu"

@rights_constant = constant [16 x i8] c"a constant text."
@rights_data = global i64 7
@said = private constant [8 x i8] c"written\0A"
@rights_place = external global i8

declare i64 @__rg_pal_write(i64, i64, i64)

define i64 @rg_program_main() {
  store volatile i8 90, ptr @rights_place, align 1
  %p = ptrtoint ptr @said to i64
  %w = call i64 @__rg_pal_write(i64 1, i64 %p, i64 8)
  ret i64 0
}
