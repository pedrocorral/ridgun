# elf.ridgun: function reference

Stage 11, the executable of the encoder: the ELF64 header of an executable of x86-64, one header for each part of the image (code, constants, data: `load parts` of common/target) and the one that says its stack is not run, then the image (FR-COMP-049).

## `lib/back/out/elf.ridgun` (41 lines)

| Function or type | Line | What it does |
|---|---|---|
| `file head bytes` | 20 | The bytes the headers take: the header of the file, one header for each part an executable may have, and the one that says the rights of its stack. |
| `executable bytes` | 26 | The file of an image: its headers and its bytes, each part loaded at its address with its rights. The bytes of a part stand in the file as far from its start as in memory from the first address, so a page of the file is a page of memory. |
| `part header` | 36 | The header of a part that is loaded (1). |
| `stack header` | 41 | The header that says the rights of the stack (PT_GNU_STACK); without it the system may make a stack that is run. |

When you change a function, change its row.
