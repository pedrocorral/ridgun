; ============================================================
; src/main/runtime/core/call.ll
; The start of the runtime (07). A function value is the block
; [6 | captured << 8 | parameters waited << 32][code][captured 0] ...; its code takes the function
; value itself and then the arguments, and gives the value, by the program's own rule (A143): the
; runtime calls it only through `rg_apply0`, `rg_apply1` and `rg_apply2`, which each PAL writes, as
; that rule is the target's. The program is started by the PAL, which calls `rg_program_main` after
; `rg_runtime_init`.
; ============================================================

declare void @rg_heap_init(i64, i64)
declare i64 @__rg_pal_memory_end()

; runtime init (heap start): the record of the first thread in the list of records (threads.ll),
; the heap from heap start to the end of the memory the program has now, and the names of the
; constructors with no part written into their blocks (core/repr.ll).
declare void @rg_repr_init()
declare void @rg_threads_init()
declare void @rg_work_init()

define void @rg_runtime_init(i64 %heap) {
  call void @rg_threads_init()
  call void @rg_work_init()
  %end = call i64 @__rg_pal_memory_end()
  call void @rg_heap_init(i64 %heap, i64 %end)
  call void @rg_repr_init()
  ret void
}
