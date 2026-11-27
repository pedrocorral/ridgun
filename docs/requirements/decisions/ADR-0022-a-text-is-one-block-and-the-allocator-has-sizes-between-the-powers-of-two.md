---
id: ADR-0022
title: The allocator has sizes between the powers of two, and a text is one block
status: accepted
date: 2026-11-27
supersedes: []
affects:
  - FR-VM-004
  - ADR-0013
  - src/main/runtime/core/heap.ll
  - src/main/runtime/core/value.ll
---
# ADR-0022 — The allocator has sizes between the powers of two, and a text is one block

## Context
A text costs about 135 bytes more than its bytes (FR-VM-004, measured by the team of Eterval and here). It is three blocks: the object (32 bytes asked, 64 given), the vector header (32 asked, 64 given) and the bytes (rounded up to a power of two). The object and the header are the same pieces a list and a tuple are made of (ADR-0013): one design for every value with elements. The allocator gives powers of two only, with one word of 8 bytes in front of each block.

So the cost has two causes that do not depend on each other: the rounding of the allocator (48 of the 128 bytes of object and header, and up to half of the bytes), and the number of blocks (three for one text).

## Options considered
For a text of 16 bytes, without the address that points at it; today 158 bytes.

| Option | Bytes | What it changes | One form for every text |
|---|---|---|---|
| 1. A text is one block: reference count, tag, length, bytes | 64 (48 with option 2) | every operation of the runtime on texts | yes |
| 2. Sizes between the powers of two in the allocator | 120 | the allocator only | yes |
| 3. The object and the vector header in one block | about 96 | the form of the object; what shares a header | yes |
| 4. The bytes of a short text inside the object, a long text as today | about 64 for short texts | every operation on texts, each with two cases | no |

- **Option 4 lost.** Two forms of one type: each operation asks which one it has. It is the kind of special case this project takes out (ADR-0021: one rule in the place of several). It also keeps the cost of today for every text over the limit.
- **Option 3 lost.** It is half of option 1 (two blocks in the place of three) for most of its work (the form of the object changes, and whatever shares a header between objects must be found and kept right). The header has a reference count of its own, so it can be shared; that has not been read. Option 1 has no header to share.
- **Option 2 kept.** The smallest change, in one file, and it lowers the cost of every small object. It needs no change of any form.
- **Option 1 kept.** The simplest form a text can have, simpler than today's, and the lowest cost with one form. Its price is the work: every function of the runtime that makes or reads a text, on three back ends.

## Decision (owner, 2026-11-27: "los dos")
Option 2 first, alone (step A of FR-VM-004). Then option 1 (step B), on the allocator of step A. Each step is delivered and measured by itself.

Step A is done (1.0.97, below). Before any change, the tests of TS-VM-004 are written with the bounds of today and pass on 1.0.96. They are what says, after each step, that no text changed and how much memory was won.

The owner's condition: the tests must say that nothing breaks, not only how fast and how small. So a step is accepted by four things, in this order (FR-VM-004 AC-10 to AC-13): the cases on every operation on texts and on the holders of a text; the whole project (fixed point, gate, every group on the three back ends, the unit tests, the dependents); programs made at random compared between the compiler of before and the candidate, by a reader who did not write the step; and only then the bounds of memory and time. The compiler is itself a program that lives on texts (names, source, messages): its fixed point is the widest test of step B there is.

## Step A as designed (2026-11-27, before the code)
What the allocator does today (`src/main/runtime/core/heap.ll`): the class of a block is the base-2 logarithm of its size (4 to 40); the header word of a block holds it in its low six bits and a mark in bit 8; the class is the index of the free list of the slot (48 for each slot), of the ring of the hot blocks (nine classes, 576 bytes each, in a table of 8 192 bytes made at the first use), and the step by which a run is walked when it is swept; small blocks (classes 4 to 12, 16 to 4 096 bytes) are cut from runs of 1 MiB; larger ones from the chunk.

What changes: **the number of a class stops being a logarithm.** It is an index that grows with the size.

| Class | Size | | Class | Size |
|---|---|---|---|---|
| 0 | not a block | | 10 | 384 |
| 1 | 16 | | 11 | 512 |
| 2 | 24 | | 12 | 768 |
| 3 | 32 | | 13 | 1 024 |
| 4 | 48 | | 14 | 1 536 |
| 5 | 64 | | 15 | 2 048 |
| 6 | 96 | | 16 | 3 072 |
| 7 | 128 | | 17 | 4 096 |
| 8 | 192 | | 18 to 45 | 2^13 to 2^40: the size is 1 shifted left by (class - 5) |
| 9 | 256 | | | |

- **The size of a small class** `k` (1 to 17), with `j = k - 1`: `(16 + 8 * (j and 1))` shifted left by `j / 2`. Class 1 is 16, class 2 is 24, class 3 is 32.
- **The class of a request of `n` bytes**, with `need = n + 8` (the header word): 1 when `need <= 16`; for `need <= 4 096`, `2b - 7 - half`, where `b` is the smallest number with `2^b >= need` and `half` is 1 when `4 * need <= 3 * 2^b`; above 4 096, `b + 5`. So a request gets the smallest block that holds it.
- **Class 0 stays "not a block":** the sweep of a run stops at a header word of 0, as it stopped at a class below 4.
- **The ring of the hot blocks** is made for the 17 small classes: 17 * 576 = 9 792 bytes, in a table of 12 288 (it was 8 192). The index of the ring of class `k` is `k - 1`.
- **The mark** (bit 8) and the six bits of the class do not change: 45 is under 64.
- **The usable size of a block** (`rg_alloc_size`, used by the byte buffers of `format.ll` to know their capacity) is the size of its class less 8.
- **Alignment:** every size is a multiple of 8, and the address a program gets is the block plus 8, as before. Nothing in the runtime may rely on more than 8, since an address of today is already 8 modulo 16.
- **What does not change:** how runs are cut and renewed, the rings, the lists, the large blocks (powers of two, from the chunk), the quota of `with region` (it counts the bytes asked).

Options for the numbering that lost: *keep the logarithm and add a second index for the half sizes* (two numbers for a class, in every place that reads it); *a table of sizes in the image* (its bytes in every program of the pure x86-64 back end, where a table of 46 KiB was already refused for the rings); *sizes at a third of a step* (more classes, more rings, more blocks in lists that wait: not asked for by any measure).

Expected effect, worked out from the sizes (FR-VM-004): a text of 4 bytes 137 → 112, of 16 bytes 158 → 120, of 64 bytes 256 → 192, of 200 bytes 388 → 352, without the 8 bytes of its address; every object that is asked for 32 bytes (the object and the vector header of every text, list, tuple and record) takes 48 and not 64.

## Step A as built (ridgunc 1.0.97)
`src/main/runtime/core/heap.ll` only (and the three files generated from the runtime, `x86rt.ridgun`, `x86flat.ridgun`, `wasmrt.ridgun`): `rg_class` and the new `rg_block_size` as designed above; `rg_alloc`, `rg_free`, `rg_small_take`, `rg_small_sweep` and `rg_alloc_size` read the class through them; the table of rings is 12 288 bytes for 17 rings of 576. Nothing else reads a class: searched in `src/main/runtime` and in the compiler (`src/main/ridgun`) for the class word of a block, for `rg_alloc_size`, for `rg_class` and for a size of block; only `format.ll` calls `rg_alloc_size`. The libraries were not searched (they use the runtime only through the language). The arithmetic of the two functions was checked by a throwaway script for every request from 0 to 5 999 bytes and for 2^k + {-9, -8, -7, -1, 0, 1} up to 2^39: the block is the smallest that holds `n + 8`, classes are 1 to 45; the old powers of two (16 to 4 096) are classes 1, 3, 5, 7, 9, 11, 13, 15 and 17, the same sizes as before.

Measured (peak resident memory through the runner, a million objects kept; the LLVM back end and the pure x86-64 encoder differ by a few kB):

| Program | 1.0.96 (MB) | 1.0.97 (MB) | FR-VM-004 asks (MB) |
|---|---|---|---|
| texts of 4 bytes | 163 | 133 | 141 |
| texts of 16 bytes | 177 | 137 | 148 |
| texts of 64 bytes | 267 | 207 | 221 |
| texts of 200 bytes | 393 | 362 | 381 |
| tuples of two numbers | 181 | 141 | 150 |
| records of two fields | 241 | 191 | 198 |
| lists of two numbers | 181 | 141 | 150 |
| five rounds of 16-byte texts, made and dropped | 183 | 143 | 160 |

That is 18 to 23 % less peak for small texts and 22 % for the small objects; 8 % for texts of 200 bytes, where the bytes are most of the cost. Each case is a few MB under what the sizes alone give (about 10 bytes for a text): the cause was not looked for.

Time (FR-VM-004 AC-8, the loop of a million texts of 16 bytes made and dropped, six runs each): 36 to 38 ms with 1.0.96, 38 to 39 ms with 1.0.97 (+5 %); a loop that makes and walks 20 000 records a hundred times: 256 to 290 ms and 274 to 279 ms. The cost of the longer computation of the class is under the bound of 1.1.

**What the measure on WebAssembly says.** The peak of a WebAssembly program does not follow the allocator: a million texts of 4 bytes read 166 MB with 1.0.96 and with 1.0.97, and the small objects read 194 to 196 MB with both (tuples 196 and 194). `tests/wasm/host-build.sh` says why in its own words: the linear memory is plain heap memory that grows (`realloc`, with the copy of what it holds), so what the host process reaches depends on the way it grows, not only on what the program uses. FR-VM-004 AC-9 asks the bounds of AC-2 and AC-4 of the LLVM back end and the pure x86-64 encoder only. So the bounds of each step are kept in `tests/runtime/run-memory-of-texts.sh` (builds each case with those two back ends, compares the peak with the bound of the script and the output with the case), a step of `tests/gate.sh` and of the policy `compiler`; the line `-- max-rss-mb:` of each case keeps a bound that holds on the three back ends (it says that nothing got worse than 1.0.96). Option that lost: *lowering the line of each case to the bound of the step*: nine cases would fail on WebAssembly for a reason that is not a fault of the allocator. Option that lost: *making the runner skip the memory bound on WebAssembly*: FR-COMP-004 AC-5 and FR-COMP-020 make memory a promise of every back end, for other cases.

**Read by a reader who did not write it (2026-11-27), on the built candidate, before it was installed.** Verdict "install". What he did: read the diff against this design; checked by arithmetic, for every request from 0 to 70 000 bytes and 2^k + {-9..1} up to 2^40 (70 423 values, none wrong), that the class is the smallest that holds `n + 8`, the largest class is 45, and 17 rings of 576 bytes fit the 12 288 of the table; rebuilt the three runtime files from the .ll and found them identical to the committed ones; built ten families of programs with 1.0.96 and with the candidate on the LLVM back end and the pure x86-64 encoder (WebAssembly for the first ten) and compared the output byte by byte: texts of every length 0 to 9 000 and of 380 lengths around the powers of two to 2^20 (made by slice, `+`, interpolation, `read file`, `tensor to str`), records, tuples and constructors of 1 to 40 fields, tensors of every element type, a tensor of 200 000 texts and one of 300 000 values of 21 constructors under seeded churn of millions of replacements (the paths of the free lists and of the sweep of runs), `with region` quotas, buffers that grow, and agents (eight at once; a maker and an eater, where blocks are freed by a thread other than their owner). No output differed, and the number of live blocks was equal in every run. Peaks were lower in every common workload (the table above; his tests of a million objects agree with ours to the kB); CPU time of the programs of allocation was within 1.04 of 1.0.96 (worst median 1.036), and lower in several.

**A known cost, found by the reader:** a program that refills a tensor of 60 000 texts at lengths on both sides of every block boundary (8, 9, 16, 17 ... 4 088, 4 089, twice) peaks at 958 MB with step A against 758 MB with 1.0.96 (+26 %), with the same output and 3 787 ms against 3 522 ms. The memory of a class is not given back to another class, so a program that visits every small class in turn reserves for each one; there are now 17 small classes and there were 9. It is the price of finer sizes in its worst case; the common programs gain. Not tried: a different number of classes (a third of a step).

## What must be found out before step B is started
- Every place of the runtime, of the compiler and of the generated code that reads `w1` of a text as a vector header (`rg_str_data`, `rg_str_len`, `rg_str_alloc`, the code the back ends write in line for `str len` and for `==`).
- Whether a text is ever grown in place through its header (`+` with one holder), and what takes the place of the spare capacity.
- Whether a text and a `Tensor[U8]` share their bytes anywhere (`tensor to str`, `tensor from str`); with one block they cannot, and a copy must be the rule.
- What the names of the read-only data are (a header with capacity 0 and bytes that are not owned): a text of the program's own text must keep costing nothing.

## Consequences
- FR-VM-004 (new), TS-VM-004 (new).
- ADR-0013 changes in two places when the steps are done: the sizes of the allocator, and the form of a text.
- The answer to the team of Eterval gives these figures and says that a block of bytes with the places of the entries stays the right form for their store.
