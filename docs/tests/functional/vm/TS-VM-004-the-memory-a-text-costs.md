---
id: TS-VM-004
title: A text keeps its bytes whatever its length and however it is made, and a million texts kept cost no more than a bound that each step of FR-VM-004 lowers
level: functional
covers: [FR-VM-004]
status: automated
automated_in:
  - tests/cases/parallel/four_agents_make_and_drop_texts_of_mixed_lengths.ridgun
  - tests/runtime/run-memory-of-texts.sh
  - tests/cases/perf/a_million_lists_of_two_numbers_kept.ridgun
  - tests/cases/perf/a_million_records_of_two_fields_kept.ridgun
  - tests/cases/perf/a_million_texts_made_and_dropped_five_rounds_leave_nothing.ridgun
  - tests/cases/perf/a_million_texts_made_and_dropped_take_little_time.ridgun
  - tests/cases/perf/a_million_texts_of_16_bytes_kept.ridgun
  - tests/cases/perf/a_million_texts_of_200_bytes_kept.ridgun
  - tests/cases/perf/a_million_texts_of_4_bytes_kept.ridgun
  - tests/cases/perf/a_million_texts_of_64_bytes_kept.ridgun
  - tests/cases/perf/a_million_tuples_of_two_numbers_kept.ridgun
  - tests/cases/strings/a_text_is_not_changed_through_another_holder.ridgun
  - tests/cases/strings/a_text_sent_to_an_agent_and_sent_back.ridgun
  - tests/cases/strings/every_operation_on_texts_at_the_sizes_where_a_block_changes.ridgun
  - tests/cases/strings/numbers_to_texts_and_back_at_every_number_of_digits.ridgun
  - tests/cases/strings/one_text_kept_in_many_places_is_one_text.ridgun
  - tests/cases/strings/text_that_grows_one_byte_at_a_time_holds_the_right_bytes.ridgun
  - tests/cases/strings/texts_at_the_sizes_where_a_block_changes_keep_their_bytes.ridgun
  - tests/cases/strings/texts_compared_and_sorted_give_one_order.ridgun
  - tests/cases/strings/texts_in_lists_tuples_and_records_keep_their_bytes.ridgun
  - tests/cases/strings/texts_matched_against_literals_and_put_in_texts.ridgun
  - tests/cases/strings/texts_of_every_length_from_0_to_5000_keep_their_bytes.ridgun
  - tests/cases/strings/texts_written_to_a_file_and_read_back.ridgun
  - tests/cases/strings/the_errors_of_texts_stay_what_they_are.ridgun
  - tests/cases/strings/the_same_bytes_give_the_same_hash_however_the_text_was_made.ridgun
---
# TS-VM-004 — The memory a text costs

This document is also the brief for whoever writes the tests. It says, file by file, what to write. Nothing here needs a decision from the writer: where a number must be measured, it says how and what to do with it.

## What these tests are for
The runtime is going to change how a text is kept in memory (FR-VM-004, two steps, both to be done). The tests are written **before** that change, on ridgunc 1.0.96, and must **all pass on 1.0.96**.

**The first thing these tests must say is that nothing breaks** (owner, 2026-11-27: "los tests deben verificar no solo la velocidad/memoria sino que nada se rompe. Eso es muy importante"). The change touches every text of every program, and the compiler itself is a program made of texts. So group 1 is the largest group and comes first; a step that fails one line of group 1 is not installed, whatever memory it wins.

How a case of group 1 says that nothing breaks, without trusting the thing it tests:
- **Two ways to the same answer.** Where an operation can be checked by a slower way that does not use it, the program does both and counts the differences: `a == b` against a walk of the two texts byte by byte with `str char at`; `str contains` against a search written with `str slice`; `str len` against a count of the places where `str char at` is not -1. The program prints `wrong: 0`.
- **The sizes that matter.** Every operation is tried at the lengths where a block of the allocator changes, today and after the steps (the list is in 1.3), and at 0.
- **Three back ends, one output.** A case passes only when the LLVM back end, the pure x86-64 encoder and WebAssembly print the same lines.
- **What 1.0.96 prints is the rule** for the lines that are values and not counts: the writer runs the case on 1.0.96 and writes those lines as expected, after reading each one against what the program should give.

- Group 1 says that no text changes: it must print the same before and after every step.
- Groups 2 and 3 hold the memory and the time under a bound. The bound written now is the cost of today with a small margin. When a step of FR-VM-004 is delivered, its author lowers the bound in each file to the value of the table "Bounds" below. So each file has its bound in **one header line**, and nothing else in the file depends on it.

## Rules for the writer
1. Work in `/home/boogie/ridgun/ridgun`. Do not commit, do not `git add`, do not push. Do not edit any file under `src/`. Do not edit `tests/run.ridgun` or any script.
2. Every shell command starts with `ulimit -v 8000000;` and every program run is wrapped in `timeout 300`.
3. A case is one file `tests/cases/<group>/<name>.ridgun`. The name says the behaviour, in words joined by `_`.
4. A case starts with these header lines, in this order, then one empty line, then the program:
   ```
   -- @tests TS-VM-004
   -- aspect: <one or more of: result, errors, context, targets, speed, memory, neighbours>
   -- case: <one sentence: what is promised>
   -- source: FR-VM-004 <the criterion, for example AC-6>
   -- expect-output:
   --   <first line the program prints>
   --   <second line>
   -- max-rss-mb: <a whole number>        (only where this document says so)
   -- max-ms: <a whole number>            (only where this document says so)
   ```
   Each line of the expected output is `--`, three spaces, then the line exactly as printed.
5. To run one group with the compiler of the repository: `ulimit -v 8000000; sh tests/run-groups.sh strings` (or `perf`). It prints `PASS` or `FAIL` with the reason. It runs each case with the LLVM back end and with the pure x86-64 encoder. For WebAssembly: `ulimit -v 8000000; FLAGS=--wasm sh tests/run-groups.sh strings`.
6. To build and run one file by hand: `ulimit -v 8000000; timeout 300 bin/ridgunc build <file> -o /home/claude/.cache/ridgun-tests/ts-vm-004/x && timeout 300 /home/claude/.cache/ridgun-tests/ts-vm-004/x` (make that folder first; put nothing in the repository but the case files).
7. The forms of every operation named in this document were run on 1.0.96 on the LLVM back end and on the pure x86-64 encoder (`str concat a b`, `str starts with text start`, `str contains text part`, `char from code n`, the six comparisons of two texts, `not (...)`, a clause on a literal text, `"<{a}|{n}>"`, `sort by texts xs keys`): they exist as written.
8. Ridgun, the few things these programs need (copy the forms of the two programs given whole below; they are checked on 1.0.96):
   - a function: `fn :: name words Type Type => Type`, then its clauses indented 6 spaces; branches `| condition = value`, the last `| otherwise = value`; a block is lines indented under `=`.
   - there is no loop statement: a function calls itself.
   - `Tensor[String * 1000000]` makes a tensor of a million places for texts; `t_(i) = value` writes place `i`; `t_(i)` reads it.
   - texts: `a + b`, `str len s`, `str slice s from to`, `str char at s i` (the number of the byte), `int to str n`, `==`, `!=`.
   - `echo a b c` prints its values with a space between them.
   - `cmm live blocks` gives the number of blocks that are in use.
   - lists: `[a, b]`, `acc :: [x]` adds at the end, `list len xs`.
   - a type with fields: `type Pair = Pair Int Int`, made with `Pair 1 2`.
9. When a case does not pass, read the reason the runner prints and correct the **case**. Never change a bound to make a case pass without writing in this document, under "Measured", the number that was measured.
10. When every case passes on the three back ends: fill the tables "Measured" below, set `status: automated` and list the files under `automated_in` in the header of this document, add the row of FR-VM-004 to `docs/tests/coverage-matrix.md` (same form as the row of FR-VM-003), and run `ulimit -v 6000000; aix docs validate` (it must say 0 errors). Then stop and report: the files written, the output of the three runs, and anything this brief said that did not hold.

## Group 1 — a text keeps its bytes (`tests/cases/strings`, no bound)
All of group 1: `-- aspect: result, neighbours, targets`. No `max-rss-mb`, no `max-ms`.

### 1.1 `texts_of_every_length_from_0_to_5000_keep_their_bytes.ridgun` (AC-6)
This program, whole. Its expected output is the two lines it prints on 1.0.96: `lengths 0 to 5000, wrong: 0` and `0 5000 345 123456789abcdef01`.
```ridgun
fn :: grow Int String => String
      grow k acc =
        | k == 0 => acc
        | otherwise => grow (k - 1) (acc + acc)

fn :: sum of String Int Int => Int
      sum of s i acc =
        | i >= (str len s) => acc
        | otherwise => sum of s (i + 1) (acc + (str char at s i))

fn :: fill Tensor[String * n] String Int Int => Int
      fill t big i n =
        | i >= n => 0
        | otherwise =>
          t_(i) = str slice big (i % 16) ((i % 16) + i)
          fill t big (i + 1) n

fn :: check Tensor[String * n] String Int Int Int => Int
      check t big i n bad =
        | i >= n => bad
        | (str len t_(i)) != i => check t big (i + 1) n (bad + 1)
        | (sum of t_(i) 0 0) != (sum of (str slice big (i % 16) ((i % 16) + i)) 0 0) => check t big (i + 1) n (bad + 1)
        | t_(i) != (str slice big (i % 16) ((i % 16) + i)) => check t big (i + 1) n (bad + 1)
        | otherwise => check t big (i + 1) n bad

fn :: main => ()
      main =
        big = grow 9 "0123456789abcdef"
        t = Tensor[String * 5001]
        fill t big 0 5001
        echo "lengths 0 to 5000, wrong:" (check t big 0 5001 0)
        echo (str len t_(0)) (str len t_(5000)) t_(3) t_(17)
```

### 1.2 `text_that_grows_one_byte_at_a_time_holds_the_right_bytes.ridgun` (AC-6)
A function `grow by one s i n` that calls itself with `s + (str slice "0123456789abcdef" (i % 16) ((i % 16) + 1))` and `i + 1` until `i >= n`, and on the way counts how many times `str len s != i` (give the count as a second parameter, as `bad` above). Start with `""`, `n` = 5000. Then check the result against a text of 5000 bytes made by `str slice big 0 5000` with `big = grow 9 "0123456789abcdef"` (the function `grow` of 1.1). Print two lines: `grown to 5000, wrong lengths: <count>` and `equal to the text made in one go: <True or False>`. Expected: count 0 and `True`. (The bytes are the same because place `i` of both is character `i % 16` of the sixteen.)

### 1.3 `texts_at_the_sizes_where_a_block_changes_keep_their_bytes.ridgun` (AC-6)
The lengths where a block of the allocator changes, today and after the steps: 0, 1, 7, 8, 9, 15, 16, 17, 23, 24, 25, 31, 32, 33, 39, 40, 41, 47, 48, 49, 55, 56, 57, 63, 64, 65, 87, 88, 89, 119, 120, 121, 183, 184, 185, 247, 248, 249, 4087, 4088, 4089, 4095, 4096, 4097. For each length `n`, in a function called once for each (write the lengths as a list and walk it with a function on `(n:rest)`): make `a = str slice big 3 (3 + n)`, `b = a + "x"`, `c = str slice b 0 n`; count as wrong when `str len a != n`, or `str len b != n + 1`, or `c != a`, or `(str char at b n) != 120`. `big` as in 1.1. Print one line: `44 sizes, wrong: <count>`. Expected count 0.

### 1.4 `one_text_kept_in_many_places_is_one_text.ridgun` (AC-5, first half)
`-- aspect: result, memory` and `-- max-rss-mb: 60`. One text `s = str slice big 0 64` kept in every place of a `Tensor[String * 1000000]` (a function that writes `t_(i) = s` for every `i`). Print `str len t_(0)`, `str len t_(999999)` and `t_(0) == t_(999999)`. Expected `64 64 True`. The million places cost 8 MB in all; with the runtime and `big` the peak of today is under 40 MB. The bound 60 stays the same after both steps.

### 1.5 `texts_in_lists_tuples_and_records_keep_their_bytes.ridgun` (AC-1)
A type `type Entry = Entry String String`. Build, for `i` from 0 to 999, a list of `Entry (str slice big i (i + 16)) (str slice big (i + 5) (i + 69))` (add at the end with `acc :: [Entry k v]`), a list of tuples `(k, v)` with the same texts, and a list of lists `[k, v]`. Then one function for each of the three walks its list and adds `str len k + str len v` over all entries (pattern `((Entry k v):rest)`, `((k, v):rest)`, `((k:v:[]):rest)`). Print the three sums on one line. Expected `80000 80000 80000`.

### 1.6 `every_operation_on_texts_at_the_sizes_where_a_block_changes.ridgun` (AC-10)
`-- aspect: result, neighbours, targets, context`. One function `check n` for a length `n`, called for every length of the list of 1.3 (walk the list as there). With `big` as in 1.1, `a = str slice big 5 (5 + n)` and `b = str slice big 5 (5 + n)` (a second text with the same bytes) and `c = a + "!"`. It counts one wrong for each of these that does not hold:
- `str len a == n`, and the number of `i` from 0 to `n + 2` with `(str char at a i) != 0 - 1` is `n` (a function `count places`);
- `a == b`; `not (a != b)`; `a != c`; `a < c` (a text is before the same text with one more byte); `not (c < a)`; `a <= b`; `a >= b`; `c > a`;
- `same bytes a b` is true, where `same bytes` walks both with `str char at` (write it: equal lengths, then equal bytes at every place);
- `str concat a c` has length `2 * n + 1`, its first `n` bytes are `a` (`str slice` of it `0 n` equals `a`) and the rest equals `c`;
- `str starts with c a` is true; `str starts with a c` is false;
- `str contains c a` is true; `str contains a "!"` is false; `str contains c "!"` is true;
- for `n >= 1`: `char from code (str char at a 0)` equals `str slice a 0 1`;
- `str slice a 0 0 == ""`, `str slice a n n == ""`, `str slice a 0 n == a`.
Print `44 sizes, wrong: <count>`. Expected 0.

### 1.7 `numbers_to_texts_and_back_at_every_number_of_digits.ridgun` (AC-10)
`-- aspect: result, neighbours`. For `k` from 0 to 18: `v` = 10 to the power `k` (a function that multiplies by 10, `k` times), and the numbers `v`, `v - 1`, `v + 7`, `0 - v`. For each: `str to int (int to str x) == x`, and `str len (int to str x)` is the number of digits (plus one for the sign when `x < 0`; write a function `digits x` that divides by 10 until 0). Count the wrong ones. Print `76 numbers, wrong: <count>`. Expected 0.

### 1.8 `texts_compared_and_sorted_give_one_order.ridgun` (AC-10)
`-- aspect: result, neighbours, context`. A list of 200 texts: for `i` from 0 to 199, `str slice big ((i * 37) % 16) (((i * 37) % 16) + ((i * 53) % 90))` (lengths 0 to 89, many equal starts). Read `docs/lang/spec.md`, section "Lists", for `sort by texts`, and `tests/cases/lists/sort_by_lists_of_different_lengths_fails.ridgun` for how it is called; sort the list by itself. Then walk the sorted list in pairs and count the pairs `(x, y)` that follow each other with `y < x`, and count the pairs where `x < y` and `before x y` (written with `str char at`: the first place where they differ decides, a shorter text that is the start of the longer is before it) do not agree. Print `sorted: <list len>, out of order: <count>, comparisons that differ: <count>`. Expected `sorted: 200, out of order: 0, comparisons that differ: 0`.

### 1.9 `texts_matched_against_literals_and_put_in_texts.ridgun` (AC-10, AC-11)
`-- aspect: result, context`. (a) A function with clauses on literals, `kind "alpha" = 1`, `kind "" = 2`, `kind "0123456789abcdef0123456789abcdef" = 3`, `kind _ = 0`; call it with each literal written again, with the same texts made by `str slice` and by `+` (not literals), and with a text one byte longer than each: nine or more calls; print the results on one line. (b) With `a = str slice big 0 20` and `n = 42`: print `"<{a}|{n}|{a}>"` (a text inside a text, see `tests/cases/strings/interpolation_and_raw.ridgun`), and its `str len` (it must be 46: two times 20, the two digits of 42, and four signs). (c) A function that gives the literal `"constant"`, called a million times adding `str len` of what it gives, with `cmm live blocks` before and after: print the total and the difference. Expected for (c): `8000000 0`. For (a) and (b) the lines 1.0.96 prints, read against the program.

### 1.10 `a_text_is_not_changed_through_another_holder.ridgun` (AC-11)
`-- aspect: result, context, neighbours`. For three lengths (5, 64, 3000), with `a = str slice big 2 (2 + n)`:
- `b = a`, then `c = b + "tail"`; check `a == b`, `str len a == n`, `str len c == n + 4`, and `a` still equals a fresh `str slice big 2 (2 + n)`;
- a function `twice s = s + s`; `d = twice a`; check `a` unchanged and `str len d == 2 * n`;
- put `a` in two lists (`[a, "x"]` and `["y", a]`), take it out of both (pattern `(p:q:[])`), check both equal `a`;
- a function `keep s = s` called 100 000 times in a function that calls itself and passes the result on; the result equals `a`;
- `t = tensor from str a` (see `docs/lang/spec.md` for `tensor from str` and `tensor to str`), write one byte of `t` (`t_(0) = 33`), then check `a` is unchanged and `tensor to str t` differs from `a` exactly at place 0 (only for `n >= 1`).
Count the wrong ones over the three lengths. Print `holders, wrong: <count>`. Expected 0.

### 1.11 `texts_written_to_a_file_and_read_back.ridgun` (AC-10)
`-- aspect: result, context`. Model: `tests/cases/files/write_then_read_bytes.ridgun` (it writes in the folder the case runs in; do the same, without `import crypto` and without `-- uses-libs`). For the lengths 0, 1, 15, 16, 17, 4095, 4096, 4097 and 100 000 (`big = grow 14 "0123456789abcdef"` is 262 144 bytes): `write file "t.txt" a`, `back = read file "t.txt"`, count as wrong when `back != a` or `str len back != n`. Print `9 files, wrong: <count>`. Expected 0.

### 1.12 `a_text_sent_to_an_agent_and_sent_back.ridgun` (AC-10)
`-- aspect: result, context, memory`. Model: `tests/cases/agents/no_leak_50k_messages.ridgun`, with an agent of a function `echo back String => String` that gives its text back with `"!"` added. Ask it 20 000 times with texts of length `i % 300` (`str slice big 0 (i % 300)`); count as wrong when the answer is not the text with `"!"` at its end or its length is not `(i % 300) + 1`; take `cmm live blocks` before the first and after the last ask. Print `20000 messages, wrong: <count>` and the difference of live blocks. Expected first line with 0. Second line: what 1.0.96 prints; if it is not 0, write the number and say so in the report.

### 1.13 `the_errors_of_texts_stay_what_they_are.ridgun` (AC-10)
`-- aspect: errors, result`. Model: `tests/cases/strings/char_at_bounds.ridgun`. For a text of 0, 5 and 64 bytes, print: `str char at` at -1, at the length and at the length + 100; `str slice` with `from` after `to`, with `to` past the end, with both past the end, and with a negative `from` (print `str len` of each result between `[` and `]` so that an empty text shows); `str to int` of `""`, of `"12x"`, of `"x12"`, of `"-"`, of `" 7"`. These are the answers of 1.0.96 and must stay: run the case, read that nothing stops the program, and write the lines as expected. Checked on 1.0.96 with the text `abcd`: none of them stops the program; a slice outside the text gives the part that is inside (`[ 0 2 0 2 ]` for the four slices above), and `str to int` gives 0 for `""`, `"12x"`, `"x12"`, `"-"` and 7 for `" 7"`. If one of them **stops the program** on 1.0.96, take that call out of this case, put it alone in a case named for it with `-- expect-exit:` and the message the runtime prints (see how `tests/cases/tensors/write_every_element_of_another_shape_fails.ridgun` promises a stop), and say it in the report.

### 1.14 `the_same_bytes_give_the_same_hash_however_the_text_was_made.ridgun` (AC-10)
`-- aspect: result, neighbours`. Model for the call: `tests/cases/strings/siphash13_range_matches_the_reference.ridgun`. For the lengths of 1.3 up to 249: `a = str slice big 5 (5 + n)`; `b` the same bytes made by joining two halves (`(str slice big 5 (5 + n / 2)) + (str slice big (5 + n / 2) (5 + n))`); the hash of `a` over `0 n` equals the hash of `b` over `0 n`, and the hash of `a + "tail"` over `0 n` equals both. Use the key of the model case. Count the wrong ones. Print `sizes, wrong: <count>`. Expected 0.

## Group 2 — the memory of texts and of small objects (`tests/cases/perf`)
All of group 2: `-- aspect: memory, result`. Each file has `-- max-rss-mb:`. No `max-ms`.

### 2.1 to 2.4 — a million texts kept
Four files, the same program with one number changed:
- `a_million_texts_of_4_bytes_kept.ridgun`
- `a_million_texts_of_16_bytes_kept.ridgun`
- `a_million_texts_of_64_bytes_kept.ridgun`
- `a_million_texts_of_200_bytes_kept.ridgun`

The program, whole, for 16 bytes (for the others replace the `16` in the call of `fill` by 4, 64 or 200). Expected output for 16: `16 7`; for 4: `4 7`; for 64: `64 7`; for 200: `200 7`.
```ridgun
fn :: fill Tensor[String * n] String Int Int Int => Int
      fill t big w i n =
        | i >= n => 0
        | otherwise =>
          t_(i) = str slice big i (i + w)
          fill t big w (i + 1) n

fn :: grow Int String => String
      grow k acc =
        | k == 0 => acc
        | otherwise => grow (k - 1) (acc + acc)

fn :: main => ()
      main =
        big = grow 17 "0123456789abcdef"
        t = Tensor[String * 1000000]
        fill t big 16 0 1000000
        echo (str len t_(999999)) (str slice t_(7) 0 1)
```
`max-rss-mb` of today: 165 for 4 bytes, 190 for 16, 287 for 64, 422 for 200. In the `-- case:` line say the three numbers of the table "Bounds" for that length, so that the next author knows what to write.

### 2.5 `a_million_small_objects_kept.ridgun` (AC-3)
Three programs in one file are not possible (one peak for a program), so write **three files**:
- `a_million_tuples_of_two_numbers_kept.ridgun`
- `a_million_records_of_two_fields_kept.ridgun`
- `a_million_lists_of_two_numbers_kept.ridgun`

Each builds its list of a million with a function that calls itself and adds at the end, and prints `list len` of it. Expected output `1000000`. The three builders:
```ridgun
type Pair = Pair Int Int

fn :: tuples Int Int [(Int, Int)] => [(Int, Int)]
      tuples i n acc =
        | i >= n => acc
        | otherwise => tuples (i + 1) n (acc :: [(i, i + 1)])

fn :: records Int Int [Pair] => [Pair]
      records i n acc =
        | i >= n => acc
        | otherwise => records (i + 1) n (acc :: [Pair i (i + 1)])

fn :: lists Int Int [[Int]] => [[Int]]
      lists i n acc =
        | i >= n => acc
        | otherwise => lists (i + 1) n (acc :: [[i, i + 1]])
```
and `main` is `a = tuples 0 1000000 []` then `echo (list len a)` (the same with `records` and `lists`).
The bound is **measured**: run each case once through the runner with `-- max-rss-mb: 1000`, read the peak the runner reports for it (see "How to read the peak"), and set `max-rss-mb` to that peak plus 5 %, rounded up. Write the three peaks in the table "Measured". (The tuples measured 184 MB by hand on 1.0.96; the others are not measured yet.)

### 2.6 `a_million_texts_made_and_dropped_five_rounds_leave_nothing.ridgun` (AC-5, second half)
`-- max-rss-mb: 200`. A function `round w` that makes a `Tensor[String * 1000000]`, fills it with `fill` (program of 2.1) for texts of 16 bytes, and gives `str len t_(999999)`; the tensor is dropped when the function ends. `main`: `n0 = cmm live blocks`, call `round` five times adding the results, `n1 = cmm live blocks`, print the sum and `n1 - n0`. Make `big` **before** `n0`. Expected output `80 0`. The bound 200 is one round of today (180) with a margin: five rounds that each kept their memory would need 800.

## Group 3 — the time and the threads (`tests/cases/perf`, `tests/cases/parallel`)

### 3.1 `perf/a_million_texts_made_and_dropped_take_little_time.ridgun` (AC-8)
`-- aspect: speed, result`. A function that, a million times, makes `s = str slice big (i % 1000) ((i % 1000) + 16)` and adds `str len s` to a total (nothing is kept). Take the time around it with `t0 = sys time ns` and `t1 = sys time ns`. Print the total only: expected `16000000`. Do not print the time (it changes from run to run). The bound: run it by hand five times with a second `echo` of `(t1 - t0) / 1000000` (milliseconds), take the largest, remove that `echo`, and set `-- max-ms:` to three times that value, at least 200. Write the five values in "Measured".

### 3.2 `parallel/four_agents_make_and_drop_texts_of_mixed_lengths.ridgun` (AC-7)
`-- aspect: result, context, memory`. Copy the form of `tests/cases/parallel/four_agents_with_the_same_work_take_the_same_time.ridgun` (how four agents are made from one function and asked): read that file first and keep its way of starting the agents and collecting the answers. The work of an agent, `work k`: for `i` from 0 to 199 999, make a text of length `(i * k) % 257` with `str slice big 0 ((i * k) % 257)` and add its `str len` to a total; give the total. `big = grow 9 "0123456789abcdef"` is made inside `work` (each agent its own). Start four agents with `k` = 1, 2, 3 and 5. Print the four totals on one line, and on a second line `cmm live blocks` after minus before, both taken in `main` around the whole (before the agents are made, after the answers are in). The expected totals are worked out with this rule: the sum over `i` from 0 to 199 999 of `(i * k) % 257`; compute them with a throwaway script outside the repository and write them in the expected output and in "Measured". The second line: run it and write what 1.0.96 prints; if it is not `0`, say so in the report (it is a fact about agents, not a fault of the case).
If this file has `-- needs-threads` in the model, keep that line.

## How to read the peak
The runner prints, for a case that goes over its `max-rss-mb`, the peak it measured: `peak resident memory 181 MB (184512 kB), limit 1 MB`. To read the peak of a case that passes, set its `max-rss-mb` to 1 for one run and read that line (one for each back end). Then set the bound as this document says. The memory bound is checked on every back end; the time bound (`max-ms`) on the LLVM back end only.

## Bounds
Where each bound lives (changed on 2026-11-27, with step A, see ADR-0022): the **line `-- max-rss-mb:` of each case** keeps a bound that holds on the three back ends and says that nothing got worse than 1.0.96. The bound of **each step** lives in **`tests/runtime/run-memory-of-texts.sh`** (LLVM back end and pure x86-64 encoder), one `check <case> <MB>` line for each case: the author of step B lowers those numbers to the column "After steps A and B". `max-rss-mb` for the four files 2.1 to 2.4 and the other cases:

| File | Today (1.0.96) | After step A | After steps A and B |
|---|---|---|---|
| `a_million_texts_of_4_bytes_kept` | 175 (line of the case; 141 in the script) | 141 | 77 |
| `a_million_texts_of_16_bytes_kept` | 190 | 148 | 77 |
| `a_million_texts_of_64_bytes_kept` | 287 | 221 | 125 |
| `a_million_texts_of_200_bytes_kept` | 422 | 381 | 285 |

For the three files of 2.5: after step A, the measured peak of today less a fifth of what is over 27 MB (the program with nothing kept): 150, 198 and 150 MB in the script. For 2.6: after step A 160; after steps A and B 90.

Measured with steps A and B (1.0.98), LLVM and pure x86-64: 72, 72, 117, 267 (texts of 4, 16, 64, 200 bytes), 141, 191, 141 (tuples, records, lists), 73 (five rounds). Measured with step A (1.0.97), LLVM back end and pure x86-64 encoder: 133, 137, 207, 362 (texts of 4, 16, 64, 200 bytes), 141, 191, 141 (tuples, records, lists), 143 (five rounds), 17 (one text in many places). WebAssembly: 166, 181, 276, 397, 194, 261, 194, 187, 19: the same as with 1.0.96 within noise, which is why those bounds are not asked of it.

## Measured (ridgunc 1.0.96, 2026-11-27)
Peak resident memory, read with `-- max-rss-mb: 1` through the runner (`peak resident memory N MB (K kB)`). The LLVM back end and the pure x86-64 encoder differ by a few kB, so one value stands for both.

| Case | Peak (MB) | Bound set (MB) | How the bound was set |
|---|---|---|---|
| `a_million_texts_of_4_bytes_kept` | 163 (166 084 kB); **WebAssembly 166 (169 040 kB)** | 175 | the brief gave 165; the case failed on WebAssembly by 1 MB, so with step A the line holds the three back ends with 5 % of margin (the step's own bound, 141, is in the script) |
| `a_million_texts_of_16_bytes_kept` | 177 (180 424 kB) | 190 | the brief |
| `a_million_texts_of_64_bytes_kept` | 267 (272 760 kB) | 287 | the brief |
| `a_million_texts_of_200_bytes_kept` | 393 (401 608 kB) | 422 | the brief |
| `a_million_tuples_of_two_numbers_kept` | 181 (184 516 kB); WebAssembly 196 (200 224 kB) | 206 | the highest peak of the three back ends plus 5 %, rounded up |
| `a_million_records_of_two_fields_kept` | 241 (245 952 kB); WebAssembly 260 (266 204 kB) | 273 | the highest peak of the three back ends plus 5 %, rounded up |
| `a_million_lists_of_two_numbers_kept` | 181 (184 516 kB); WebAssembly 196 (199 748 kB) | 205 | the highest peak of the three back ends plus 5 %, rounded up |
| `a_million_texts_made_and_dropped_five_rounds_leave_nothing` | 183 (186 568 kB) | 200 | the brief |
| `one_text_kept_in_many_places_is_one_text` | 17 (16 584 kB) | 60 | the brief |
| `a_text_sent_to_an_agent_and_sent_back` | 9 (8 412 kB) | none | the brief gives no bound for this case |

The peaks the runner reads are a few MB under what a hand measure of the same programs gave (150, 180, 273 and 402 MB for 4, 16, 64 and 200 bytes): the brief's bounds were made from the hand measures and still hold, with a smaller margin than the brief meant for the text of 4 bytes.

Time of `a_million_texts_made_and_dropped_take_little_time` (milliseconds of the loop, five runs, LLVM back end): 38, 39, 36, 39, 37. Three times the largest is 117; the bound is the minimum the brief allows, 200. The whole program takes 40 ms.

Totals of `four_agents_make_and_drop_texts_of_mixed_lengths`, worked out with a throwaway script (the sum over `i` from 0 to 199 999 of `(i * k) % 257`): k = 1: 25 594 519; k = 2: 25 595 950; k = 3: 25 597 381; k = 5: 25 599 729. The program prints the same four numbers on both back ends.

The fixed hashes of `the_same_bytes_give_the_same_hash_however_the_text_was_made` (texts of 0, 16 and 64 bytes cut from the sixteen at place 5, key 00 01 .. 0f) were checked with an independent SipHash-1-3 written in Python (`abac0158050fc4dc`, `4d216baa6abc4ccc`, `913b6b82c0ba33a6`); the same script gives the reference value `45cd5928705b0979` for the 25 bytes 0..24 that `tests/cases/strings/siphash13_range_matches_the_reference.ridgun` holds.

### What fails on WebAssembly
`a_million_texts_of_4_bytes_kept` fails on WebAssembly: `peak resident memory 166 MB (169040 kB), limit 165 MB`. The brief says that when WebAssembly cannot hold the texts under the bound, the writer reports it and does not change the bound (its line for AC-9 also says AC-2 and AC-4 are for the first two back ends, but the runner checks `max-rss-mb` on every back end it runs a case on, so the case fails there). Resolved with step A: the line of the case is 175 (it holds on the three back ends) and the bound of the step is in `tests/runtime/run-memory-of-texts.sh`. The other 31 cases of `perf` pass on WebAssembly with the bounds written; so do the 22 of `strings` and the 5 of `parallel`.

### Where a case differs from what this brief said, and why
- **The blocks in use at the end are not 0 on 1.0.96.** The brief expected 0 for `a_million_texts_made_and_dropped_five_rounds_leave_nothing` (printed `80 0`) and asked to write what 1.0.96 prints for the agents. 1.0.96 prints: five rounds, `80 -1` (one block of before is freed); the agent case (20 000 messages), `-4`; the four agents, `+3`. The numbers are the same in every run and on both back ends. They depend on how many blocks an object takes, which is what FR-VM-004 changes, so a case that expected them would fail after a step for a reason that is not a fault. The three cases ask instead whether the blocks **grew by more than 100** (a leak of one block for each of 20 000 messages or of 800 000 texts would show), and print `False`. The numbers are recorded here.
- **`a_text_sent_to_an_agent_and_sent_back` has no `max-rss-mb`** (the brief gives none for it).
- **`the_same_bytes_give_the_same_hash...` has three fixed hashes beside the count of differences.** Two ways of making the same text and hashing them agree even if the hash is wrong for both; the fixed values catch that.
- **`a_million_texts_made_and_dropped_take_little_time` has `max-ms: 200`:** three times the largest run is under the minimum the brief allows.
- **`texts_matched_against_literals_and_put_in_texts`:** the second line is `<0123456789abcdef0123|42|0123456789abcdef0123> 46` (the first 20 bytes of the sixteen repeated), not the digits `0123456789` twice that a first reading of the brief suggests.
- **Eleven cases of group 1 were broken on purpose in a copy (one claim changed) and counted the difference**: `every_operation...` (88 wrong), `texts_at_the_sizes...` (44), `a_text_is_not_changed...` (3 and 3), `the_same_bytes_give...` (37), `texts_compared_and_sorted...` (234 comparisons that differ), `texts_of_every_length...` (5001), `text_that_grows...` (5000), `numbers_to_texts...` (76), `texts_in_lists...` (80001 for 80000), `texts_written_to_a_file...` (9), `a_text_sent_to_an_agent...` (19933 of 20000). A case that prints `wrong: 0` is therefore able to print another number. The three that print values and not counts (`texts_matched...`, `the_errors_of_texts...`, `one_text_kept_in_many_places...`) have their expected lines read against the program; they were not broken on purpose.

## Trace
- FR-VM-004 AC-1 → group 1 and the cases that exist in `tests/cases/strings`.
- AC-10 → 1.6 (every operation at 44 sizes), 1.7 (numbers and texts), 1.8 (order), 1.9 (literals, a text inside a text), 1.11 (files), 1.12 (agents), 1.13 (errors), 1.14 (hash).
- AC-11 → 1.9 (a literal costs no block), 1.10 (holders; a tensor made from a text).
- AC-12 → not a case: the author of each step runs the fixed point, `tests/gate.sh`, every group on the three back ends, the unit tests and the dependents, and keeps their whole output.
- AC-13 → not a case: the reader of each step, with programs made at random on the operations of 1.6 to 1.14.
- AC-2, AC-4 → 2.1 to 2.4 (the bound of each step).
- AC-3 → 2.5.
- AC-5 → 1.4 and 2.6.
- AC-6 → 1.1, 1.2, 1.3.
- AC-7 → 3.2.
- AC-8 → 3.1, and the two cases of `tests/cases/perf` that FR-VM-004 names (they exist; nothing to write).
- AC-9 → the runner runs every case on the LLVM back end and the pure x86-64 encoder; WebAssembly with `FLAGS=--wasm`. A case with `max-rss-mb` is checked for its memory on every back end the runner checks it on; when WebAssembly cannot hold a million texts under the bound, the writer reports it and does not change the bound.

## Added with step B (1.0.98, 2026-11-28)
- `tests/runtime/run-texts-in-the-old-runtime.sh` (a step of the gate): the images that keep the old runtime (the blob) read a text in the old form; the program of the script uses `str char at` (in and out of bounds, texts of 0 to 5 000 bytes) and `sort by texts`, and its output with `RIDGUN_RUNTIME=old` and the pure x86-64 encoder must be the output of the LLVM back end. It fails with the compiler built before the two routines had a second form. Aspects: errors, context, neighbours, result.
- `tests/cases/perf/a_loop_that_joins_slices_and_reads_texts_takes_little_time.ridgun`: a million steps that join, slice and read a text, bound 500 ms (1.0.98: 125 ms; 1.0.97 about 165). Aspects: speed, context.
