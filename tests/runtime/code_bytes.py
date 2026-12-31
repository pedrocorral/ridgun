# The bytes of code of a program: the section .text of an ELF file, or the code section of a WebAssembly module.
#   python3 -I tests/runtime/code_bytes.py FILE
import struct
import sys


def elf_text(b):
    at, = struct.unpack_from('<Q', b, 40)
    size, count, names = struct.unpack_from('<HHH', b, 58)
    rows = [struct.unpack_from('<IIQQQQ', b, at + i * size) for i in range(count)]
    texts = rows[names][4]
    return sum(r[5] for r in rows if b[texts + r[0]:].startswith(b'.text\0'))


def number(b, i):
    value = shift = 0
    while True:
        byte = b[i]
        i += 1
        value |= (byte & 127) << shift
        shift += 7
        if byte < 128:
            return value, i


def wasm_code(b):
    i, total = 8, 0
    while i < len(b):
        kind = b[i]
        size, i = number(b, i + 1)
        total += size if kind == 10 else 0
        i += size
    return total


with open(sys.argv[1], 'rb') as f:
    held = f.read()
print(wasm_code(held) if held[:4] == b'\0asm' else elf_text(held))
