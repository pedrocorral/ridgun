# asm.ridgun: function reference

Source: `src/main/ridgun/lib/back/gen/asm.ridgun` (from 1.1.68.26; before in `back/out/elf64.ridgun`). What every encoder of machine code shares: the labels a scan finds, the bytes of a number in little-endian order, the bytes of a text, the faults of a back end. One row for each function, in source order.

- `RLabelEntry` (line 11): `LabelEntry id address`, or `AnyLabelAt address`: every label and function at that address, with which a back end measures an instruction by encoding it (since 1.1.31, ADR-0032 rule 6).
- `RScanResult` (line 13): `ScanResult end_address labels`.

| Function | Line | What it does | Notes |
|---|---|---|---|
| `scan offset` | 15 | Gives the end address of a scan result. | |
| `scan labels` | 18 | Gives the list of label entries of a scan result. | |
| `normalize u32` | 21 | Adds 2^32 to a negative v; gives other values unchanged. | Used by `u32 be` in `macho64.ridgun`. |
| `le bytes` | 29 | Gives the n low bytes of a negative v: v = -(m + 1) with m >= 0, and each byte of v is 255 minus the same byte of m. | |
| `u32 le` | 36 | Gives the 4 low bytes of v, low byte first. | |
| `i32 le` | 41 | The same as `u32 le`. | |
| `align up` | 44 | Rounds `val` up to a multiple of `align`: gives `val` when the remainder is 0, else `val + (align - rem)`. | |
| `lookup label offset` | 52 | Takes a list of label entries and an id; gives the address of the first entry with that id, or the address of an `AnyLabelAt` entry. An id that is not in the list gives -1, the answer of every table for a name it does not hold: the verifier of the native program proves that the labels and the functions a back end searches are there (`native program faults`). Up to 1.1.68.27 a miss printed an internal error and ended the process (status 70): a back end did I/O (01 S2). | A linear walk of the list for each lookup. |
| `u16 le` | 62 | Gives the 2 low bytes of v, low byte first. | A negative v goes through `le bytes`. |
| `u64 le` | 67 | Gives the 8 bytes of v, low byte first: two `u32 le` halves for v >= 0. | |
| `str to bytes chunk` | 72 | Appends the bytes of a string from `pos` to `end` to an accumulator, four at a time when four are left, else one. | Line 89 (the recursive call of the four-byte case) is indented at the level of a clause, not of the body above it. |
| `str to bytes range` | 84 | Gives the bytes of a string from `start` to `end`: ranges of 32 bytes or fewer go to `str to bytes chunk`, longer ranges are cut in two halves. | |
| `str to bytes` | 92 | Gives the bytes of a whole string. | |
| `zero bytes loop` | 112 | Appends `count` zero bytes to an accumulator, 16 at a time when 16 or more are left. | |
| `zero bytes` | 118 | Gives a list of `count` zero bytes (empty for 0 or less). | |
