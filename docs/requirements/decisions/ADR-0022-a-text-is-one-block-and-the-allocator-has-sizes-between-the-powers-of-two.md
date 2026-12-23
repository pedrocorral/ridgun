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

## Step B as designed (2026-11-28, before the code)

What was found out (the four questions above), by reading every file of `src/main/runtime`, the emitters of the three back ends and `llvm.ridgun`:
1. **Who reads `w1` of a text as a vector header.** The runtime reaches a text through `rg_str_data`, `rg_str_len` and `rg_str_alloc` almost everywhere (equality, order, hash, files, `tensor to str`, `str slice`, interpolation: more than 150 calls, none changes). The places that read the header on their own are few: `rg_can_grow`/`rg_str_concat` and `rg_append_in_place` (the rule of growth), `rg_drop_last` (frees the header), `rg_buf_str` (builds a text round a byte buffer), `rg_read_fd` (sets the length), `__rg_builtin_str_len`, `__rg_builtin_str_char_at`, `__rg_str_char_at_fast`, `__rg_extract_str_span`, `__rg_sort_str_less`, `__rg_peek_text_len` (abi, in the IR), and `llvm str len peek` in `llvm.ridgun`. The emitters of the x86-64, WebAssembly and ARM64 back ends call the runtime for every operation on texts (`NLoadStrLit`, `NMatchStr`, `NStrInterp`); their `NAdtField -1/-2` read tensors and lists, not texts. Nothing else reads the form.
2. **Growth in place.** `+` on a text held once grows it when its vector has room (`cap`). The room of the new form is what the block has beyond the text: `rg_alloc_size(block) - 24`. A text made by `+` is asked for twice its length, so the loop `s = s + x` keeps its amortised constant time; because the sizes of step A are finer, the room is the size of the block, not the size that was asked.
3. **Sharing with `Tensor[U8]`.** None: `tensor to str` and `tensor from str` copy. A text never shared its header with another value (only the tails of lists and the names of constructors share a header), so dropping the header is safe for texts.
4. **Read-only names.** Only constructor names (`w1` of tag 4), which keep their header form. A literal text is copied from the rodata on each evaluation (`__rg_rt_alloc_str`), so it costs a block of the new form and nothing else.

**The form.** A text is one block `[reference count][tag = 1][length][bytes ...]`: the reference count at `o - 8`, the tag at `o`, the length at `o + 8` (where `w1` was), the bytes from `o + 16` (where `w2` was, unused for a text). The block is `24 + n` bytes asked of the allocator. One form for every length: no short and long forms, no flag, no pointer to the bytes. The capacity is not stored: it is `rg_alloc_size(o - 8) - 24`. `rg_str_data` is `o + 16`, `rg_str_len` is the word at `o + 8`; a new `rg_str_set_len` is the only write of the length (growth in place, `read fd`). `rg_drop_last` frees a text with no child to drop.

**The buffer.** A byte buffer (`rg_buf_*`, in `format.ll`) keeps its three words `{data, len, cap}` and its interface, but its data block is asked with 24 more bytes at its start: the words 0 to 2 of the block are left free, the bytes begin at +24, and `cap` is the room after them. `rg_buf_str` writes the reference count, the tag and the length in those 24 bytes and gives the same block as a text: no copy, as now. `rg_buf_write` and growth free and copy with the same offset. Nothing outside `format.ll` reads the data word of a buffer (`rg_read_all` and `builtins` use `rg_buf_reserve`, `rg_buf_bytes` and the length word).

**Options that lost.**
- *A short form (bytes inside the object) and a long form (a pointer).* Smaller for texts of up to 16 bytes, but every reader has two paths and a test of the form; the saving over the single form is 8 bytes at most for the lengths where it applies; the single form is what the owner asked for (FR-VM-004).
- *Copying the bytes in `rg_buf_str`.* One path less in the buffer, but a copy of every text made by interpolation, `int to str`, `read file` (up to the size of a file) and a second block alive while the copy is made. Lost on time and on peak memory.
- *Keeping the capacity in the block (a fourth word).* Costs 8 bytes in every text to avoid one read of the size of the block, which is in the class word that the allocator already reads.
- *Growing in place only when the length of a text is a multiple of something.* Needless: the size of the block says how much room there is.

**How it is checked.** TS-VM-004 (24 cases written before the code): the texts of every length from 0 to 5 000 keep their bytes; growth by one byte; sizes where a block changes; one text kept in many places; texts in lists, tuples and records; every operation at those sizes; numbers to text and back; compare and sort; match against literals; no change through another holder; files; agents; errors; hashes. The differential reading of an independent reader (1.0.97 against the candidate on three back ends). The bounds of `tests/runtime/run-memory-of-texts.sh` are lowered to the column "After steps A and B" of TS-VM-004: 77, 77, 125 and 285 MB for texts of 4, 16, 64 and 200 bytes and 90 MB for the five rounds. Time: at most 1.1 times that of 1.0.97 (AC-8).

**Found by the reader of step B (2026-11-28), before the install: the blob.** Three emitters do not use the runtime in IR: the Windows PE and macOS Mach-O x86-64 images, and the ELF image with `RIDGUN_RUNTIME=old`. They carry the old hand-built runtime (`build x8664 rt base`, `x86 rt ext`), which makes and reads Strings in the old form, and share with the IR image two hand-assembled routines of the encoder that read a String: `str char at` (builtin 91) and the sort by text keys. With those two changed for the new form, an old-form image gave `str char at` wrong bytes (`0 0 11` where 1.0.97 gives `111 -1 11`). Decision: both routines exist in the two forms. The new form is `x86 builtin bytes 91` and `x86 sort by`; the old form is `x86 builtin bytes 191` and `x86 sort by old` (the bytes of 1.0.97, same size). A pass (`x86 old layout fns`) turns `NCallBuiltin 91` into 191 and `NSortBy s m` into `NSortBy s (m + 2)` in the programs that keep the blob (`x86 pick fns False`, the PE and the Mach-O x86-64 emitters; not ARM64). Options that lost: *deleting the blob* (the owner did not ask; the Windows and macOS images depend on it until TASK-0096 ends), *a flag through the 100 clauses of `x8664 encode instr`* (a change in every clause for two routines). The Windows and macOS images could not be run here: what is checked is that `RIDGUN_RUNTIME=old` gives the same output as 1.0.97 for texts, `str char at` and sort by texts.

## Step B as built (ridgunc 1.0.98)

Built as designed, plus the blob (above). Files: `value.ll` (`rg_str_alloc`, `rg_str_data`, `rg_str_len`, `rg_str_set_len`, `rg_str_cap`; `rg_drop_last` frees a text with no child, and reads `w2` only for the tags that have one, because the block of a text of 0 bytes has no word there), `binop.ll` (`rg_str_can_grow` for the growth in place of a text; `rg_can_grow` stays for lists), `builtins.ll` (`rg_append_in_place` asks only the count of the text), `format.ll` (buffers with the 24 bytes before the bytes; `rg_buf_str` writes the header in place), `system.ll` (`rg_read_fd` sets the length with `rg_str_set_len`), `abi/helpers.ll` and `abi/inline.ll` (length, byte at, span of a text, sort by text keys, peek of the length), `llvm.ridgun` (`llvm str len peek`), `x86_64.ridgun` (routines 91 and `x86 sort by`, same size, with the old ones kept for the blob), `pe64.ridgun` and `macho64.ridgun` (the pass for the blob), and the four generated modules. Version 1.0.98.

Measured (LLVM back end and pure x86-64 encoder; the same value on both):

| Case | 1.0.96 | 1.0.97 (A) | 1.0.98 (A and B) | Bound |
|---|---|---|---|---|
| texts of 4 bytes | 163 | 133 | 72 | 77 |
| texts of 16 bytes | 177 | 137 | 72 | 77 |
| texts of 64 bytes | 267 | 207 | 117 | 125 |
| texts of 200 bytes | 393 | 362 | 267 | 285 |
| tuples, records, lists | 181, 241, 181 | 141, 191, 141 | 141, 191, 141 | 150, 198, 150 |
| five rounds of 16-byte texts | 183 | 143 | 73 | 90 |

A text of 4 or 16 bytes costs 72 bytes with its place in the tensor of the case (8): one block of 48 where it was three blocks and 135 bytes. Time (AC-8): the loop of a million texts made and dropped, 41 ms with 1.0.97 and 34 ms with 1.0.98 (0.83); a loop of 3 000 000 steps that joins, slices and reads a byte: 490 ms and 385 ms (0.78). Fewer blocks, fewer calls to the allocator, no second read to reach the bytes.

Checks: the 24 cases of TS-VM-004 and every group of `tests/cases` on the three back ends (see TASK-0115); fixed point; gate (the installed 1.0.98 is the k2 of the gate: same file).

**Read by a reader who did not write it (2026-11-28).** First verdict "do not install": the blob (above; the one defect). He read every site of the runtime that touches a text, decoded by hand with `llvm-mc` the two patched routines (124 and 1 099 bytes before and after, 16 bytes changed in the sort, the jump lands on the same instruction), and compared 21 programs of 1.0.97 and the candidate on LLVM and x86-64 byte by byte (every length from 0 to 300 and around the sizes of the blocks up to 70 000, growth one byte at a time, `tensor to str`, `echo` of nested values, files up to 64 MB, hashes, sort, agents, quotas, `cmm live blocks`): no difference, and the same live blocks. One difference that is not a defect: a `with region` quota counts a text as fewer bytes, so a program that fills a region to its limit goes further (`ok` up to 418 texts where 1.0.97 said `over` from 316). After the fix of the blob the repro of the reader gives `111 -1 11` and the sort of texts is right with `RIDGUN_RUNTIME=old`. Not checked by anyone: Windows and macOS images (they cannot run here), ARM64, the peaks on WebAssembly.

## What had to be found out before step B (answered above)
- Every place of the runtime, of the compiler and of the generated code that reads `w1` of a text as a vector header (`rg_str_data`, `rg_str_len`, `rg_str_alloc`, the code the back ends write in line for `str len` and for `==`).
- Whether a text is ever grown in place through its header (`+` with one holder), and what takes the place of the spare capacity.
- Whether a text and a `Tensor[U8]` share their bytes anywhere (`tensor to str`, `tensor from str`); with one block they cannot, and a copy must be the rule.
- What the names of the read-only data are (a header with capacity 0 and bytes that are not owned): a text of the program's own text must keep costing nothing.

## Consequences
- FR-VM-004 (new), TS-VM-004 (new).
- ADR-0013 changes in two places when the steps are done: the sizes of the allocator, and the form of a text.
- The answer to the team of Eterval gives these figures and says that a block of bytes with the places of the entries stays the right form for their store.

**Note of 1.1.55 (FINDINGS A159): a run gets its header when it is first taken.** `rg_small_grow` keeps the runs of a new chunk as a fresh range (`rg_run_fresh`, `rg_run_fresh_end`), and `rg_small_next_run` takes the next one from there after the empty runs and before it scans the runs it holds; up to 1.1.54 every run of the chunk got its header at once. With transparent huge pages each header made 2 MiB resident: a program that allocated a few blocks peaked at 6.3 MB, now 0.2 MB. What does not change: the order in which runs are given (empty, fresh, then the scan and the allowance), the allowance of a slot (it counts the chunk when it is mapped), the sweep.

## The room of a value that grows (2026-12-22, 1.1.68.172)
A text made by `+` asked for twice its length (step B, point 2), and the allocator then gave the block of the next size, which above 4 096 bytes is a power of two: a text of 2^20 bytes held a block of 2^22, four times what it is. The room was decided in two places, by who asks and by the size of the block, and the two were multiplied. The same held for the vector of a list, the bytes of a buffer and the queue of an agent, each with its own "twice" (FINDINGS E659).

**Decision.** One function of the allocator decides it, `rg_grown_size (content, head)`: the smallest block with room for half as much content again, whole. A text, a list, a buffer and a queue that grow ask there, and have all the room of their block. The block of a value that grows is under three times its content, and never larger than the one the same request got before. A value that grows item by item is still copied a constant number of times for each item: above 4 096 bytes its block doubles each time, as before.

**Options that lost.** *Twice the content, and the class rounded down*: a value just over a power of two gets a block with no room, and the next item copies it. *Exactly the content, with no room*: a value that grows item by item is copied at each item. *A quarter more*: under 2.5 times the content, but the small blocks, whose sizes are a third or a half apart, are copied more often, and small texts are the ones made by many `+`.
