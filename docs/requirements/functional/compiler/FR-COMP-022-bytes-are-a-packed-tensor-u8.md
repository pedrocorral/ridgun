---
id: FR-COMP-022
title: Bytes Are a Packed One-Dimensional Tensor[U8]
type: functional
domain: compiler
status: implemented
priority: must
created: 2026-11-09
updated: 2026-12-25
depends_on: [FR-COMP-018, FR-COMP-020]
related: [FR-COMP-023]
verified_by: [TS-COMP-022]
---
# FR-COMP-022 — Bytes Are a Packed One-Dimensional Tensor[U8]

Restated on 2026-12-13 as behaviour (ADR-0048). "Point N" is point N of "Requirements" (other
documents write it "§N").

## Statement
Binary data in Ridgun is a one-dimensional `Tensor[U8]` (`Byte` is the same type). It is stored
one byte for each element, as arrays of bytes are in other languages (`[]byte`, `Vec<u8>`,
`bytearray`, `Uint8Array`). Every built-in that reads, writes, hashes or checksums binary data, or
passes it to the system, takes or gives a `Tensor[U8]`. Lists of `Int` are not a byte format.

## Requirements
1. **Packed storage.** A `Tensor[U8 * n]` or `Tensor[Byte * n]` stores its `n` elements as `n`
   bytes side by side. For these two element types this replaces the rule "one 64-bit number per
   element" of FR-COMP-018 §1. `U8` tensors of two and more dimensions are packed too.
2. **Element values.** Reading an element gives an `Int` in 0..255. Writing an `Int` outside
   0..255 stops the program with `runtime error: U8 element out of 0..255` on stderr and exit
   status 1. A write is in place (OPT-005) and allocates nothing.
3. **Conversions with String.**
   ```ridgun
   fn :: tensor from str String => Tensor[U8]   -- the bytes of the String
   fn :: tensor to str Tensor[U8] => String     -- the bytes as a String
   fn :: tensor u8 from list [Int] => Tensor[U8] -- fixed bytes: headers, test vectors, keys
   ```
   Each conversion makes one allocation and copies the bytes once. Any byte 0..255 is allowed,
   also the bytes that UTF-8 never uses. `tensor u8 from list` stops the program, as an element
   write does, when a value is outside 0..255.
4. **Files.**
   - `read bytes path => Tensor[U8]` gives the bytes of a file.
   - `write bytes path Tensor[U8] => Result () FileErr` writes them, and gives the failure to
     who called it (FR-COMP-013 point 6; the installed compiler gives `()`). It also accepts a
     `[Int]` of values 0..255,
     for as long as the compiler writes its own output with a `[Int]` (stage 1 of the bootstrap is
     built by the previous compiler).
   - `read bytes` gives every byte of the file, also when the file has no size: a pipe
     (`/dev/stdin` fed by `|`), a terminal or a procfs file. It reads such a file once, to its
     end, because a pipe cannot be read twice.
5. **File descriptors.** These two come beside the forms that take a String.
   - `sys read into fd t from count => Int` reads up to `count` bytes into `t`, starting at index
     `from`. It allocates nothing. It gives the number of bytes read (or a negative errno).
   - `sys write from fd t from count => Int` writes `count` bytes of `t`, starting at `from`.
6. **System calls with buffers.** An argument of `sys call` may be a `Tensor[U8]`: the kernel
   receives the address of its first byte. The tensor stays alive and is not moved during the
   call. A library can so read what the kernel writes into memory (`clock_gettime`, `stat`,
   `getrandom`, socket addresses).
7. **Hashes.** The compiler has no hash built in. `sha256 raw` and `sha256 digest` are functions
   of the crypto library (FR-COMP-034 AC-5).
8. **CRC-32.** `crc32 range data from to crc => Int` accepts a `Tensor[U8]` or a `String` as
   `data`.
   - It gives the CRC-32 (IEEE 802.3, reflected polynomial `0xEDB88320`, as zlib and gzip) of the
     bytes `from` to `to - 1`, in 0..4294967295. It does not copy the bytes.
   - `crc` is `0` to start, or the result of the call before:
     `crc32 range s m n (crc32 range s 0 m 0)` equals `crc32 range s 0 n 0`.
   - `crc32 range "123456789" 0 9 0` is `3421780262`.
   - Unless `0 <= from <= to <=` the length, the program stops with
     `runtime error: crc32 range: range out of bounds` and exit status 1.
9. **Speed.** A loop over bytes costs what it costs in C, give or take the check of the bounds:
   `crc32 range` of 100 MB takes under 0.5 s; `tensor to str` of 4 bytes, 1,000,000 times, takes
   under 1 s.
10. **Backends.** Where possible the runtime has one routine for each operation, and programs
    built the LLVM way and by the pure x86-64 encoder both use it. ARM64 follows when its runtime
    has tensors.

## Rationale
- Binary formats (TLS, PostgreSQL, the Eterval log) build frames byte by byte, write them, read
  them back and check them. The natural tool is an array of bytes of a fixed size, written in
  place.
- A list of `Int` uses 8 bytes for each element. It behaves as a list (it grows, it is walked),
  not as a buffer. It must still be converted before any input or output.
- libs asked for `str from bytes [Int]` (report `reloj-bytes-crc32`, 2026-11-08); the array of
  bytes makes that function unnecessary.

## Out of scope
- Packing of other element types of a fixed width (`U16`, `U32`, `I8` ... ): same principle,
  separate requirement.
- Zero-copy views between `String` and `Tensor[U8]`.

## Typing
- `U8` and `Byte` in element position are their own type.
- A `Tensor[U8]` is compatible only with another `Tensor[U8]`: not with `Tensor[Int]`, a bare
  `Tensor` or `Tensor[T]`.
- `@`, a column read or write and a map over the rows of a `Tensor[U8]` are build errors.
  Element-wise and bitwise operators (`t_i + u_i`, `t_i xor u_i`, `t_i shl 1`) and a row read or
  write (`m_(0,)`) build and run; an element wraps at 8 bits (`docs/lang/spec.md`). This text
  said that they too were build errors; corrected on 2026-12-13 (checked on 1.1.68).
- A `Tensor[U8]` that is indexed, shown, hashed or turned into a list is a variable, a function
  call, a typed allocation or a copy `t_ij`. Any other expression must first be bound to a
  variable; the build refuses it otherwise.

## Implementation status
- The LLVM way and the pure x86-64 encoder do all the points. Design: `docs/etc/runtime_ext.md`.
  Tests: `tests/cases/tensors/bytes_*.ridgun`,
  `tests/cases/perf/bytes_crc32_and_conversions.ridgun`.
- A shape pattern binds the right dimensions also when the tensor is `_` or has no name. A
  `Tensor[U8]` bound inside a pattern of a constructor, of a list (`x:xs`), of a tuple or of
  `Some` is read by bytes. Tests: `bytes_from_list*.ridgun`,
  `bytes_shape_pattern_without_name.ridgun`, `bytes_in_constructor_pattern.ridgun`.
- `echo` of a list, a tuple, a record or a constructor value that holds a `Tensor[U8]` shows the
  elements of the tensor, as `echo t` does (checked on 1.1.68; this text gave it as a known
  limit).

## History
- 0.9.48 (TASK-0063): implemented, as one routine of the shared runtime for both x86-64 ways
  (its built-ins 103 to 118), with faster reads and writes of one dimension on the LLVM way.
  `read bytes` gives a `Tensor[U8]`; before, it gave a `[Int]`.
- 0.9.50 (TASK-0065, libs report `tensor-u8`): `tensor u8 from list`; the shape pattern on a
  tensor that is `_` or has no name; the `Tensor[U8]` bound inside a pattern.
- 1.0.56: `sha256 raw` and `sha256 digest` left the compiler for the crypto library (point 7).
- 2026-12-25 (the owner's decision, FR-COMP-013 point 6): `write bytes` gives a `Result () FileErr`.
