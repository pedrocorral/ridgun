---
id: TS-COMP-082
title: A program for ARM64 is the words its processor says
level: functional
covers: [FR-COMP-043]
status: automated
automated_in:
  - src/test/ridgun/test arm64.ridgun
  - src/test/ridgun/test encoder.ridgun
  - tests/runtime/run-system-numbers.sh
---
# TS-COMP-082 — A program for ARM64 is the words its processor says

No machine of the project runs ARM64 today, so nothing here says that a program for it works. What
is asked is what can be asked without one: that each instruction is the word LLVM's assembler makes
of the same text, that the addresses of the link go to the bits the processor reads them from, and
that the runtime calls the system by its own numbers.

## What is checked
| Aspect | Where | What it asks |
|---|---|---|
| result | `test arm64`, `instructions checked` | every kind of instruction, with the first and the last number each field holds, below 0 where it has a sign, against the word of `llvm-mc` |
| result | `test arm64`, `numbers checked` | each number that is a pattern of ones is one instruction, and one that is none is not taken for one |
| speed | `test arm64`, `numbers checked` | a number takes one instruction where one holds it, and four at most |
| neighbours | `test arm64`, `jumps checked` | a jump on a condition in a function too long for one is the opposite condition over a jump |
| errors | `test arm64`, `jumps checked` | a slot with no home is refused, with its number |
| result | `test arm64`, `lasts checked` | a call in the last place with arguments on the stack: none is moved that lies where it is taken, and two that change places are both read before either is written |
| result | `test arm64`, `functions checked` | a whole function as text: the call that leaves the registers, the one that changes them, a rest |
| result | `test encoder`, the link | a call, a page and a place in a page written into the instructions; the parts of an image each on a page of 64 KiB |
| errors | `test encoder`, the link | an address too far for its field is refused, never cut |
| result, errors, neighbours | run-system-numbers.sh | the numbers the runtime calls Linux by are those of the headers, for both processors, those written in assembly too; both processors have the same names |

## Not covered
- A program for ARM64 run, by either generator: no result, no time and no memory is known.
- The bits of `open` and the words of a file's answer on ARM64, which only its own headers say.
- A system whose page is not 4096 bytes: the program says it and stops (FINDINGS E976).
