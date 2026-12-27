# encoding.ridgun: function reference

## `lib/back/gen/encoding.ridgun` (121 lines)

Stage 10 with no tool (FR-COMP-043): the object of a program, and its text, from what a processor gives (`NativeCode`): how the statements of L are written in its instructions (`TargetCode`, back/gen/select), and its instructions in bytes. A new processor is one more value of that type; nothing here asks which one it is. What a processor gives, its instructions of type T: which it is; the registers its rules of a call pass arguments in, in order; how the statements of L are written; an instruction of a function of so many instructions in bytes; an instruction as text; the start the runtime calls, given the symbol of the program's `main`; and the byte that stands between two functions, many of which make a stop.

| Function or type | Line | What it does |
|---|---|---|
| `NativeCode` | 30 | What a processor gives, its instructions of type T: which it is; the registers its rules of a call pass arguments in, in order; how the statements of L are written; an instruction of a function of so many instructions in bytes; an instruction as text; the start the runtime calls, given the symbol of the program's `main`; and the byte that stands between two functions, many of which make a stop. |
| `native program object` | 34 | The code of the functions, each at a multiple of 16, and the pool as data: one object, with the name of each function and of each entry of the pool. What the assembler could not write is said. |
| `instructions assembled` | 46 | Instructions in bytes, each written for a function of as many as there are: how far a jump may have to reach is known by it. |
| `function assembled` | 53 | A function whose slots have homes, as instructions, then as bytes; what its homes break is said with what the assembler could not write. |
| `native function` | 59 | The instructions of a function whose slots have homes. |
| `kept words` | 63 | The registers of words a call keeps, as a file of registers says. |
| `CodeMade` | 70 | A section made so far: its bytes (chunks), its length, the names at their places, the references at their places, what could not be written. |
| `code appended` | 74 | A function after those before it, at the start of a line of code: the bytes between are `filler`, but the words of marks of the code of a function value, which end where its code starts, the first last. |
| `data appended` | 85 | An entry of the pool: its words (an address is eight zero bytes and a reference of 64 bits), then its bytes, at a multiple of 8. |
| `word bytes of` | 95 | — |
| `word ref of` | 100 | — |
| `symbol at place` | 106 | A name of a section at its place. |
| `native text` | 112 | Each function: its symbol, then its instructions, a label on a line of its own. |
| `code item text` | 117 | — |
