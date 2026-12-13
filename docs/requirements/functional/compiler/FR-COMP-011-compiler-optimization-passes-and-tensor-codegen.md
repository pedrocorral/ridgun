---
id: FR-COMP-011
title: What compiled programs keep in time and memory (the optimization catalog)
status: implemented
priority: must
created: 2026-10-24
updated: 2026-12-13
depends_on:
  - FR-COMP-002
  - FR-COMP-004
  - FR-COMP-010
related:
  - ADR-0048
  - FR-COMP-047
verified_by: [TS-COMP-011]
---
# FR-COMP-011 — What compiled programs keep in time and memory

## Statement
Every program built by `ridgunc` SHALL have the guarantees below. Each is stated by what the
program does and what it costs, not by how the compiler obtains it (ADR-0048). The catalog
`docs/etc/compiler_optimizations.md` says how the present code obtains each (`OPT-NNN`);
`docs/compiler/design/16-optimizations.md` says which general rule of the design obtains it.
A change of the compiler SHALL keep every one of them (point 13). FR-COMP-047 states the same
guarantees without the limits that some of them have today.

1. **Small functions and tuples (`OPT-001`).** A call of a function of one clause whose body is one
   arithmetic or bitwise expression, given names or whole numbers, costs no call. A function of one
   clause that gives a tuple of such expressions, which the caller takes apart at once
   (`a, b, c, d = f …`, `v_(0), v_(1) = f …`), allocates no tuple.
2. **Tail calls (`OPT-002`, `OPT-015`, `OPT-017`, `OPT-019`).** A call in tail position, to the same
   function or to another, SHALL run in constant stack and constant memory for any number of rounds.
   The caller's values are freed and its frame released before control passes; no work follows the
   call. A parameter passed on in a tail call is moved, not copied, also when a later argument reads
   it. The limits of each back end are in FR-COMP-004 §3.
3. **Tail calls stay last.** No optimization SHALL put work after a call in tail position. One that
   needs work after a call does not apply to a call in tail position. (A tail call lost keeps frames
   alive, counts stay above one, and updates in place start to copy: memory grows with the square of
   the input.)
4. **The last use (`OPT-003`, `OPT-023`).** A heap value is freed at its last use, with no count
   touched on a read (FR-COMP-002). A name that is bound once and mentioned once in its
   clause, as a plain argument of a call bound to a name, is given to the callee with no second
   holder, so the callee may update it in place.
5. **Tensors (`OPT-004`, `OPT-005`, `OPT-011`, `OPT-012`).**
   - A tensor of one or two dimensions is allocated and filled in one pass over its elements.
   - An element read or write, a row or column write, and a map in place allocate nothing and touch
     no count of the tensor. A write changes the tensor's own buffer (not so today for a
     write of every element with two indexes: FR-COMP-010 AC-4). A row or column read makes one
     new tensor by one copy of its elements, with no element boxed.
   - A tensor changed inside a function it was given to is changed for the caller, and statements run
     in the order written.
   - Element-wise `+`, `-`, `*`, `and`, `or`, `xor` over two tensors of one shape run as one loop over
     the two buffers with no choice of operation inside the loop and no element boxed. A product of
     two matrices runs with the innermost index stepping by one.
6. **A hash of pieces (`OPT-006`).** No guarantee of the compiler since 1.0.56: SHA-256 left it
   and is a function of the crypto library (FR-COMP-022, FR-COMP-034 AC-5), and the compiler knows
   no hash (`sha256 raw` with no import does not build; checked on 1.1.68). The point keeps its
   number. (It said that `sha256 raw (a + b)` never builds the concatenation.)
7. **Words in registers (`OPT-008`, `OPT-009`, `OPT-013`).** On LLVM, arithmetic, comparison and
   bitwise operations on `Int` and `Bool`, and the locals of a function, run in registers with no call
   of the runtime. A direct call passes its arguments in registers. The frame of a function is given
   to no call. Today this holds for functions of at most 8 parameters and 24 slots. A `U64` keeps
   all 64 bits. A byte of a text held by a local is read with no copy and no count.
8. **What cannot change is read once (`OPT-010`).** In a function or loop that reads a tensor many
   times, its kind, rank, sizes and the address of its data are read once.
9. **A function given a known function (`OPT-014`, `OPT-009`).** `map`, `filter`, `fold` and the
   tensor maps, given a declared function or a lambda that captures nothing, call it directly, as a
   loop that reuses its frame.
10. **Field reads, matches and borrowed parameters (`OPT-016`, `OPT-018`).** A field read costs no
    call, and the record is neither copied nor freed. A parameter that every clause of the callee
    only matches with a pattern is borrowed: the caller passes it with no count and the callee does
    not free it. Today this holds for functions that are only called directly and do not call
    themselves. Borrowing never costs a tail call (point 3).
11. **Lists, records and texts that grow (`OPT-007`, `OPT-020`, `OPT-021`, `OPT-022`).**
    - `a:b:c:xs` allocates once.
    - A list rebuilt from the heads and the tail that a pattern of the same clause took apart is the
      matched list, with no copy. A clause that binds one of those names again keeps the copy.
    - A list or text field read once, in a branch that uses an owned record only through field
      reads, is taken out of the record, so a prepend or append on it is in place. A record that
      anything else holds keeps all its fields.
    - A text grown by `+` in a tail call, when it has one holder, grows in place in a buffer that
      doubles: the total cost is linear in the final length.
12. **Nothing else changes.** These guarantees SHALL NOT change any output, exit status or count of
    live blocks of any program.
13. **They are kept, in time and in memory.** A change of the compiler SHALL NOT make an acceptance
    measure below, or a case under `tests/cases/perf/`, fail its bound of time or of memory. A change that replaces how a guarantee is
    obtained SHALL report, for each of those cases and for the compiler building itself, the time
    and the peak memory before and after.

## Rationale
- Library code in pure Ridgun (hashing, key derivation, numerical work) must be fast through the
  compiler, not through algorithms built into it.
- Until 2026-12-13 this text named the instructions and symbols of the present code. A guarantee
  written that way cannot be kept by another implementation, and nothing says what is lost when the
  code changes. Stated as behaviour and measure, each one outlives the code (ADR-0048).

## Acceptance Criteria
1. **AC-1 (catalog)**: `docs/etc/compiler_optimizations.md` documents every `OPT-NNN` named here with
   its pattern, its conditions and its effect, and is indexed in `docs/etc/INDEX.md`.
2. **AC-2 (tensors)**: allocating `Tensor[U64 * 160000 * 16]` (about 20 MiB) and changing a tensor
   inside a function that gives `()` or `Int` take under 50 ms, and the caller sees the change.
3. **AC-3 (loops of a hash on tensors)**: the block compression of Argon2id over tensors (2 000
   rounds of its permutation) runs in under 500 ms in pure Ridgun. (The 600 000 rounds of
   `sha256 raw` this criterion had are measured by the crypto library since 1.0.56.)
4. **AC-4 (field reads and small calls, TS-COMP-011)**: 10 000 000 field reads, 10 000 000 calls of a
   function that matches its record parameter, and 10 000 000 rounds of an empty self tail call run
   in under 400 ms on LLVM (`tests/cases/perf/field_reads_and_small_calls.ridgun`); borrowed
   parameters give the same results as owned ones and leak no block
   (`tests/cases/functions/borrowed_pattern_parameters.ridgun`).
5. **AC-5 (rebuilt patterns, TS-COMP-011)**: walks of 100 000 elements that rebuild `(b:rest)` on
   each round run in under 1 s and 256 MB on every back end, with the same results as the copy
   (`tests/cases/perf/rebuilt_cons_pattern_is_the_matched_list.ridgun`).
6. **AC-6 (field taken, TS-COMP-011)**: a list in a field of a record rebuilt at each step costs the
   same per step at 1 000 and at 200 000 elements (200 000 steps under 1.5 s and 256 MB on every
   back end), and a record still used elsewhere keeps every field
   (`tests/cases/perf/list_in_a_rebuilt_record_is_not_copied.ridgun`,
   `tests/cases/lists/record_fields_stay_intact_when_a_field_is_taken.ridgun`).
7. **AC-7 (tail calls)**: `tests/cases/functions/mutual_tail_calls_3m.ridgun`,
   `tail_call_100m.ridgun`, `mutual_tail_calls_with_ten_parameters.ridgun` and
   `tail_call_to_pattern_parameter_function.ridgun` pass with their bounds of time and memory.
8. **AC-8 (growth in place)**: `tests/cases/perf/a_text_grown_by_plus_in_a_tail_call_takes_linear_time.ridgun`,
   `append_through_borrowing_callee.ridgun` and `state_chain_in_lets_is_linear.ridgun` pass with
   their bounds.
9. **AC-9 (kept)**: every case under `tests/cases/perf/` passes with its bounds of time and of memory
   on every back end it names, and `tests/runtime/run-memory-of-texts.sh` passes, in the gate.
