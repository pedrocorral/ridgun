---
id: FR-COMP-021
title: Native Sort by Keys
type: functional
domain: compiler
status: implemented
priority: must
created: 2026-11-08
updated: 2026-12-13
depends_on: []
related: [FR-COMP-020]
verified_by: [TS-COMP-021]
---
# FR-COMP-021 — Native Sort by Keys

Restated on 2026-12-13 as behaviour (ADR-0048). "Point N" is point N of "Requirements" (other
documents write it "§N").

## Statement
Ridgun provides two sorts of a list by a second list that holds the keys. Both are native, and
both are stable:

```ridgun
fn :: sort by ints [A] [Int] => [A]
fn :: sort by texts [A] [String] => [A]
```

`sort by ints xs keys` gives the elements of `xs` ordered by `keys`: element `i` of `xs` has key
`i` of `keys`. Sorting a list by itself is `sort by ints xs xs`.

## Requirements
1. **Order.** `sort by ints` orders by the `Int` value of the keys. `sort by texts` orders as `<`
   does on Strings: byte by byte, and a prefix comes first (`"a" < "ab"`, `"Z" < "a"`,
   `"z" < "é"`).
2. **Stable.** Elements with equal keys keep the order they have in `xs`.
3. **Result.** The result is a new list. `xs` and `keys` do not change. Each element of the result
   holds one more reference (RMM).
4. **Lengths.** When `xs` and `keys` have different lengths, the program stops with
   `runtime error: sort by: the lists have different lengths` on stderr and exit status 1.
5. **Any list.** The sorts work on any list, also on a list built at run time (`[x] :: acc`) and
   on the tail of another list.
6. **Speed.** `sort by ints` of 100,000 elements takes under 100 ms, built the LLVM way.
7. **Backends.** The LLVM way and the pure x86-64 encoder. The ARM64 build of a program that
   sorts stops with a message that names what the ARM64 runtime lacks, until that runtime has
   lists of this kind (checked on 1.1.68; this text said "holds a placeholder").

## Rationale
- libs builds grouping, counting and ordering on lists and tensors. A sort written in Ridgun took
  3.3 s (Ints) and 3.9 s (Strings) for 100,000 elements.
- Two functions, not four. The compiler team accepted two in its answer to libs (2026-11-07,
  `agrupar-contar-ordenar-primitivas.md`): `sort ints xs` is `sort by ints xs xs`.

## Out of scope
- Sorting tensors in place.
- A comparison function given by the caller.

## Implementation status
- Both sorts are in programs built the LLVM way and by the pure x86-64 encoder. For ARM64 see
  point 7.
- Design and measures: `docs/etc/gentensor.md`, "Native sort by keys (0.9.44)".
- Tests: `tests/cases/lists/sort_by_ints_and_texts.ridgun`,
  `tests/cases/lists/sort_by_lists_of_different_lengths_fails.ridgun`,
  `tests/cases/perf/sort_by_100k_elements.ridgun`.

## History
- 0.9.44: implemented, as one routine of the runtime for each of the two x86-64 ways; the ARM64
  encoder writes a placeholder.
