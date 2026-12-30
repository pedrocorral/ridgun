---
id: TS-VM-001
title: read file gives the bytes of a file as they are, and read bytes and write bytes carry every byte value
level: functional
covers: [FR-VM-001]
status: automated
automated_in:
  - tests/cases/runtime/a_name_that_names_no_variable_is_refused.ridgun
  - src/test/ridgun/test strings.ridgun
  - tests/cases/files/write_then_read_bytes.ridgun
---
# TS-VM-001 — Verbatim file I/O and raw byte streams

FR-VM-001 writes its criteria as AC1 to AC3.

## Preconditions / fixtures
- The compiler `bin/ridgunc` (or the one named by `RIDGUNC`).
- `test strings.ridgun` is a program of `src/test/ridgun/`; `bin/stable test` builds and runs it from the repository root. It writes two files under `target/` and removes them.
- Run the case with `sh tests/run-groups.sh files`. It has the line `uses-libs` (it imports `crypto` of the libs repository for `bytes from list`) and writes `bytes.bin` and `text.txt` in the folder of the run.

## Steps / inputs
| Test file | What it checks |
|---|---|
| `src/test/ridgun/test strings.ridgun` | Section "Verbatim File I/O": a file written with the text `import fake_module\r\nno_trailing_newline` is read back by `read file` as the same text. `write bytes` of `[0, 65, 255, 10]`, then `read bytes` of the file, gives the same four values (`tensor to list`). |
| `tests/cases/files/write_then_read_bytes.ridgun` | A text of the 256 byte values 0 to 255 is written with `write file` and read with `read file`: the length is 256 and the text is equal to the one written. A text with characters of two and three bytes (`aé€`) comes back the same. |

## Expected results (map to acceptance criteria)
- FR-VM-001 AC1 → `test strings.ridgun` (a first line `import fake_module` comes back as it was written, not as a comment and not replaced by a module).
- FR-VM-001 AC2 → partly: `test strings.ridgun` proves, by one comparison of texts, that `\r` before `\n` is kept and that no `\n` is added at the end. `write_then_read_bytes.ridgun` proves that a file of 256 bytes that does not end with `\n` comes back with length 256. The 9-byte file `sin_salto` with `str len` 9, and `char code 13` on the read text, are not written as such in a test.
- FR-VM-001 AC3 → partly: `test strings.ridgun` proves a round trip of `write bytes` / `read bytes` with the bytes 0 (NUL), 65, 255 and 10. The range `0x80..0xFF` is one value there (255). `write_then_read_bytes.ridgun` proves every value 0 to 255, through `write file` / `read file` of a text, not through the byte builtins.
- beyond the criteria → `write_then_read_bytes.ridgun` proves point 1 of the Functional Specification for bytes that are not UTF-8 (defect RG-089: 1 024 bytes came back as 1 536).

## Not covered here (to avoid duplication)
- The requirement gives `read_bytes : String => [Int]`. Since FR-COMP-022 `read bytes` gives a `Tensor[U8]`; the suite reads it with `tensor to list`. see TS-COMP-022 for `read bytes` / `write bytes` on a `Tensor[U8]`, a pipe and a procfs file.
- `/dev/stdin` and `/dev/stdout` as paths: no test of this TS.
- `load_rg_source` (the loader of modules) is tested by every program with an import; see TS-COMP-032.
- see TS-VM-002 for removing, renaming and making folders.
