---
id: FR-COMP-002
title: Memory is managed without a collector — freed at the last use, counted only when shared (RMM1, RMM2)
status: implemented
priority: must
created: 2026-10-19
updated: 2026-12-22
depends_on: []
related:
  - ADR-0048
  - FR-COMP-011
  - FR-COMP-047
verified_by: [TS-COMP-002]
---
# FR-COMP-002 — Ridgun Memory Management (RMM): RMM1 and RMM2

Until 2026-12-13 this text named a table of aliases (`RCmmAlias`), a guard (`rg_cmm_drop_unless`)
and a box (`CmmBox<T>`). None is in the sources or the runtime. The behaviour they described is
what follows, and the traces of AC2 are unchanged (ADR-0048 point 7).

## Statement
`ridgunc` SHALL manage the memory of every program with no tracing collector. When each value is
freed is fixed by the program, and is the same in every run.
1. **What is counted.** `Int`, `Real`, `Bool`, `Char` and `()` are words: they have no count and
   are never freed. A `Real` is the 64 bits of its number, held in a register like an `Int`: an operation on
   reals asks the heap for nothing. Only where the code does not know the type of what it holds
   (an element of a list, a part of a tuple, a place of a type variable) is a `Real` kept in a
   block there, as an `Int` too large for a word is. A list, a tuple, a record or constructor value, a tensor and a text are heap values; each
   has one count of its holders.
2. **`RMM1`: when the flow is known, no count is touched.** A heap value held by one name is freed
   right after the last use of that name, on every path. A value that is returned is moved to the
   caller and not freed. A value that is only read (passed to a function that does not keep it,
   matched, a field or element read) keeps its count as it is.
3. **A value that two names may hold.** When the compiler cannot tell whether two live names hold
   the same value (`c = choose list cond a b`), the value is freed after the last use of the last
   name that holds it, and not before. No name is left holding freed memory.
4. **`RMM2`: when a value is shared, it is counted.** Giving a heap value one more holder (a second
   name, an element of a list, a field, a captured value, another thread) adds one. A holder that
   ends takes one away. At zero the value is freed, and each heap value it holds loses one holder
   in turn, one by one.
5. **At a call.** For each parameter the callee either keeps the value or only reads it. A value
   given to a parameter that keeps it is moved when this is its last use, and gets one more holder
   when it is not. A value given to a parameter that only reads it changes no count, and the caller
   still holds it. A function reached as a value, and an exported one, keep every parameter.
6. **To save a copy, only a value with one holder is changed in place.** A list, a text or a record
   that is updated when it has one holder may be written in place (FR-COMP-011, FR-COMP-047); with
   more holders a new value is made and the others see no change. A write the program asks for is
   another thing: a tensor (point 7) and a `mut` field (FR-COMP-037) are written for every holder.
7. **A tensor is written through.** A write of an element, a row or a column changes the tensor
   for every holder (FR-COMP-011 point 5): a function that is given a tensor and writes it changes
   the caller's tensor. (The installed compiler does not do so for a write of every element with
   two indexes: FR-COMP-010 AC-4.)
8. **Nothing is lost and nothing is freed twice.** When a program ends normally, every heap value it
   made has been freed once.

## Rationale
When the compiler sees who holds a value, it frees the value at a fixed point with no counting
(`RMM1`). When functions as values, nested values or threads hide that, one count for each value
gives the same safety (`RMM2`). Reads touch no count in either case, so the cost of memory is paid
where a value is shared and nowhere else. `RMM3` stays reserved for a later pass.

## The trace that fixes point 3
```ridgun
a = make_a ()
b = make_b ()
c = choose_list cond a b
print_list a
consume_list c
```
- After line 3, `b` is not used again. It is freed there unless `c` is `b`.
- After line 4, `a` is not used again. It is freed there unless `c` is `a`.
- After line 5, the value `c` holds is freed.
Each of the two values is freed once, at the earliest point where no live name holds it.

## Acceptance Criteria
- AC1: no program built by `ridgunc` links or runs a tracing collector; words are never counted
  (points 1 and 2).
- AC2: `cmm_trace_elegir True` gives `(2, 1, 1, 0, 1, 1)`, `cmm_trace_elegir False` gives
  `(2, 2, 1, 0, 1, 1)`, and `cmm_trace_cascada` passes in `src/test/ridgun/test_core_language.ridgun`.
- AC3: the self-hosted stage 1 and stage 2 of `ridgunc` and `stable` build, and every Ridgun test
  suite passes with 0 errors.
- AC4: every case that reports live blocks at its end reports none it did not keep on purpose
  (point 8), and the cases of FR-COMP-011 keep their bounds of memory.
- AC5 (reals ask the heap for nothing; the owner, 2026-12-22, for 1.2.0): given a function that
  computes with reals held in variables, in parameters and in the parts of a record, a million
  times, with no list, no tuple and no type variable, when the blocks asked of the heap are
  counted, then there are none. Not met by the compiler of 2026-12-22, nor by the one before the
  rewrite: every such operation made a block.
- AC6 (a character is a word; the requirements session, 2026-12-22, by the owner's rule of that
  day that a known defect is work of 1.2.0): given four million reads of a `Tensor[Char * 4]`,
  each compared with a literal character, when the instructions are counted, then a turn takes
  at most 20 (it took about 187), and no entry of the runtime is called in the loop.
