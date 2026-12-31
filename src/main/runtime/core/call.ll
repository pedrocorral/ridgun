; ============================================================
; src/main/runtime/core/call.ll
; The start and the end of the runtime (07). A function value is the block
; [6 | captured << 8 | parameters waited << 32][code][captured 0] ...; its code takes the function
; value itself and then the arguments, all of them given (16 R2), and gives the value, by the program's
; own rule (A143): the runtime calls it only through `rg_apply0`, which each PAL writes, as that rule is the target's. The
; program is started by the PAL, which calls `rg_program_main` after `rg_runtime_init` and
; `rg_program_ended` after it.
; ============================================================

declare void @rg_heap_init(i64, i64)
declare i64 @__rg_pal_memory_end()

declare void @rg_repr_init()
declare void @rg_threads_init()
declare void @rg_work_init()

; runtime init (heap start): the record of the first thread in the list of records (threads.ll),
; the words of who runs and who looks (agents.ll), the heap from heap start to the end of the memory the program has now, and the names of the
; constructors with no part written into their blocks (core/repr.ll).
define void @rg_runtime_init(i64 %heap) {
  call void @rg_threads_init()
  call void @rg_work_init()
  %end = call i64 @__rg_pal_memory_end()
  call void @rg_heap_init(i64 %heap, i64 %end)
  call void @rg_repr_init()
  ret void
}

declare void @rg_work_settle()
declare void @rg_idem_let_go()
declare i1 @rg_env_named(ptr, i64)
declare i64 @rg_live_total()
declare void @rg_fatal_count(ptr, i64, i64, ptr, i64)

; The program has come to its end: the work it left runs to its own. Then, when the environment has a
; variable `RIDGUN_LIVE`, the blocks still alive are counted. Every value has gone with its last holder,
; so once the roots are let go the count is 0; a program that leaves a block, or let one go twice, says
; how many and ends with status 1. A program that ends by a trap or by `sys exit` does not come here.
define void @rg_program_ended() {
entry:
  call void @rg_work_settle()
  %asked = call i1 @rg_env_named(ptr @rg_live_word, i64 11)
  br i1 %asked, label %count, label %done
count:
  call void @rg_roots_let_go()
  %n = call i64 @rg_live_total()
  %none = icmp eq i64 %n, 0
  br i1 %none, label %done, label %wrong
wrong:
  %left = icmp sgt i64 %n, 0
  br i1 %left, label %held, label %twice
held:
  call void @rg_fatal_count(ptr @rg_msg_left, i64 49, i64 %n, ptr @rg_msg_left, i64 0)
  unreachable
twice:
  %m = sub i64 0, %n
  call void @rg_fatal_count(ptr @rg_msg_twice, i64 41, i64 %m, ptr @rg_msg_twice, i64 0)
  unreachable
done:
  ret void
}
@rg_live_word = private constant [11 x i8] c"RIDGUN_LIVE"
@rg_msg_left = private constant [49 x i8] c"blocks still alive at the end, held by no value: "
@rg_msg_twice = private constant [41 x i8] c"blocks let go more times than were made: "

; The roots: the one list of what the runtime itself holds until the end, each with its reason. What a root holds goes
; with it. A value the runtime comes to keep is a line here.
;   the answers of `idem ::` functions and the arguments they are kept under: they are kept for as long as the
;   program runs (FR-COMP-035), an agent among them with its mailbox and its state
define internal void @rg_roots_let_go() {
  call void @rg_idem_let_go()
  ret void
}
