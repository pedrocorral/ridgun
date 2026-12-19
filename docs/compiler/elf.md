# elf.ridgun: function reference

Stage 11, the executable of the encoder: the ELF64 header of an executable of x86-64 and one segment, readable, writable and runnable, that loads the head and the image at the address of the image.

## `lib/back/out/elf.ridgun` (28 lines)

| Function or type | Line | What it does |
|---|---|---|
| `file head bytes` | 16 | The bytes the headers take: the header of the file and the header of its one segment. |
| `executable bytes` | 21 | The file of an image: loaded whole at its address, as one segment that may be read, written and run (flags 7), its pages of 4096 bytes. |

When you change a function, change its row.
