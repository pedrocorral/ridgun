# encoding.ridgun: function reference

## `lib/back/gen/encoding.ridgun` (121 lines)

Stage 10 with no tool (FR-COMP-043): the object of a program, and its text, from what a processor gives (`NativeCode`): how the statements of L are written in its instructions (`TargetCode`, back/gen/select), and its instructions in bytes. A new processor is one more value of that type; nothing here asks which one it is. What a processor gives, its instructions of type T: which it is; the registers its rules of a call pass arguments in, in order; how the statements of L are written; an instruction of a function of so many instructions in bytes; an instruction as text; the start the runtime calls, given the symbol of the program's `main`; and the byte that stands between two functions, many of which make a stop.

| Function or type | Line | What it does |
|---|---|---|
| `NativeCode` | 32 | What a processor gives, its instructions of type T: which it is; the registers its rules of a call pass arguments in, in order; how the statements of L are written; an instruction of a function of so many instructions in bytes; an instruction as text; the start the runtime calls, given the name of the program's `main`; and the byte that stands between two functions, many of which make a stop; and as many bytes as asked of instructions that do nothing. |
| `CodedFn` | 43 | A function in bytes: its name, the words of marks that stand before its code when it is the code of a function value, and its code. |
| `instructions assembled` | 46 | Instructions in bytes, each written for a function of as many as there may be: how far a jump may have to reach is known by it. |
| `most instructions` | 52 | How many instructions an item comes to at the most: up to a line, those that fill one, of four bytes each where all are of one length. |
| `items assembled` | 60 | The instructions of a function whose slots have homes, in bytes; what its homes break (`broken`) is said with what the assembler could not write. |
| `frame held` | 66 | The frame of a function whose slots have homes, with the registers of the encoder. |
| `encoder files` | 70 | The files of registers an encoder gives slots. |
| `kept words` | 74 | The registers of words a call keeps, as a file of registers says. |
| `CodeMade` | 81 | A section made so far: its bytes (chunks), its length, the names at their places, the references at their places, what could not be written, each with the function it was of. |
| `NamePut` | 84 | A name in a section: where what it names starts, and how many bytes that is. |
| `code held` | 87 | The code of a program: its functions in their order, then the start the runtime calls, which calls `m`. |
| `program object` | 94 | The object of a program: its code and its pool as data, with the name of each function and of each entry of the pool. What could not be written is said, and then there is none. Here the names become texts, as an object holds them. |
| `code appended` | 107 | A function after those before it, at the start of a line of code: the bytes between are `filler`, but the words of marks of the code of a function value, which end where its code starts, the first last. |
| `data appended` | 118 | An entry of the pool: its words (an address is eight zero bytes and a reference of 64 bits), then its bytes, at a multiple of 8. |
| `word bytes of` | 128 | — |
| `word ref of` | 133 | — |
| `symbol at place` | 139 | A name of a section at its place. |
| `RelocsMade` | 144 | The addresses of an object made so far: the number of each name they refer to, by its text; the text of each, by its number; how many names there are; the addresses. |
| `reloc added` | 147 | A reference of a section to a name, after those before it. A name asked before keeps its number, and its text is not held again. |
| `reloc to` | 156 | — |
| `items shown` | 162 | A function: its symbol, then its instructions, a label on a line of its own. |
| `code item text` | 167 | — |
