# arm64.ridgun: function reference

## `lib/back/gen/arm64.ridgun` (1069 lines)

Stage 10 for ARM64 with no tool (FR-COMP-043): the `TargetCode` of ARM64, its instructions and their encoder; what makes an object of them is back/gen/encoding. Every instruction is one word of four bytes, but a jump on a condition in a function too long for it, which is two. An operation reads its operands in registers and sets one more, so an operand lost to its result does not arise here as on x86-64. A slot is used where it lies (back/lir/homes): in a register of the row of common/target, or in a word of the frame, above `x29`. `x16`, `x17` and `x8`, `d0` and `d1` hold a value inside one statement only: x16 the first operand, a base or a result on its way, x17 the second, an index or a number of bytes too large for an instruction, x8 a value stored. The calling rules (16 R1, R8): the C rule of the system (arguments in x0 to x7, the rest on the stack, which the caller takes back); for a function of the program that of LLVM's `tailcc`: the same places, and the function takes the area of its stack arguments back as it returns, a multiple of 16 (`stack area`), so that a call in the last place is a jump with any number of arguments. A call that stands aside leaves x9 to x15 and what the C rule keeps; those of x0 to x7 a slot lies in are saved beside it. The address a function returns to is in x30, which every call writes: a function with no frame saves it beside such a call. The stack is a multiple of 16 at every instruction, which the processor asks for.

| Function or type | Line | What it does |
|---|---|---|
| `A64At` | 42 | The registers are numbers, x0 to x30; 31 is the stack in an address and in a sum with a number, and a word 0 everywhere else. A place in memory: at a register and a number of bytes, or at a register and another shifted left. |
| `A64Op` | 45 | An operation of two words into a third. `OpAdds` and `OpSubs` set the flags too; `OpMulHigh` gives the high word of a signed product. |
| `ShiftWay` | 48 | How a word is shifted: left, right with zeros, right with its sign. |
| `HalfWay` | 51 | How sixteen bits are put in a register: the others 0, all of them turned with the others 1, the others as they were. |
| `A64Ins` | 63 | `Three o d a b`: d := a o b. `ThreeShifted o d a b w n`: b shifted first. `WithNumber o d a v`: the second is a number (`is added number`), of a sum or a difference. `WithMask o d a v f`: a number of ones in a pattern, by the bits f that say it (`mask field`), of `and`, `or`, `xor`. `ShiftNumber w d a n`. `LessProduct d c a b`: d := c - a * b. `HalfPut w d v s`: sixteen bits at 16 * s. `MoveWord d a`. `PageName d s a`: the page of the address of s plus a; `InPageName d r s a`: d := r and where it lies there. `LoadBytes d p n g`: the n bytes at p, with their sign when g; `SaveBytes p r n`. `RealLoad x p`, `RealSave p x`. `SavePair a b r o`, `LoadPair a b r o`: two words at r and o bytes. `PushPair a b n`: the stack down n bytes, and two words there; `PopPair a b n` the other way. `SetWhen c d`: d := 1 when condition c holds, else 0. `JumpTo l`, `JumpWhen c l`; `JumpZero is r l`: when r is 0, or is not. `CallSym s`, `CallReg r`, `JumpName s`, `JumpReg r`, `Return`. Of Reals: `RealThree r x a b`, `RealCompare a b`, `RealMove x y`, `RealOfWord x r` and `WordOfReal r x`, the bits moved. `RecordTo d`: the record of the calling thread, which the thread pointer holds. `Stop`: the instruction that is none. `NoHome k`: where an instruction needs slot k, which lies nowhere (`home at`): it has no bytes, and the assembler refuses the function. |
| `x8` | 99 | The register of a value on its way to memory. |
| `x16` | 103 | The register of the first operand, of a base, and of the code of a function value. |
| `x17` | 107 | The register of the second operand, of an index, and the spare one of an exchange. |
| `x29` | 111 | The bottom of the frame of a function. |
| `x30` | 115 | Where a call puts the address to return to. |
| `zero word` | 119 | The register that reads as 0, and forgets what is put there. |
| `stack top` | 123 | The stack, by the same number, as a base or in a sum with a number. |
| `passing regs` | 127 | The registers of the arguments of a call, in order. |
| `op word` | 133 | An operation of three registers with none named, as the manual writes it. |
| `regs put` | 150 | The registers of an operation in their bits: the one it sets, the first and the second it reads. |
| `shift number` | 154 | The two bits an instruction says its shift by. |
| `number word` | 161 | The word of a sum or a difference with a number: that of its registers with the bits that say a number follows. |
| `is added number` | 165 | Whether a sum or a difference holds a number in itself: twelve bits, or twelve bits of units of 4096. |
| `added field` | 168 | One row into those: a field whose owner is named, under the type 3d found. |
| `mask field` | 175 | The thirteen bits that say a number `and`, `or` and `xor` hold in themselves: a run of ones, turned round in an element of 2, 4, 8, 16, 32 or 64 bits that is repeated over the word. Any other number has none. |
| `element size` | 188 | The least element a word repeats, of `size` bits or fewer. |
| `ones of` | 195 | How many ones v has, over n. |
| `turned right` | 201 | The lowest `size` bits of v turned right by r. |
| `element mark` | 205 | The bits that say the size of the element: one of its own for 64, else ones above the number of ones. |
| `mask word` | 211 | A number of ones in a pattern in an operation: the bits of the operation with none named, then the pattern. |
| `load word` | 215 | Memory of n bytes read or written, a place of a number of bytes counted in units of n. |
| `save word` | 225 | The word that stores 1, 2, 4 or 8 bytes, without its registers and its place. |
| `is counted off` | 233 | Whether a number of bytes counts in units of n in the twelve bits an instruction has for it. |
| `access word` | 238 | An access of n bytes by register r at a place, as `load word` and `save word` give it: a number of bytes in units of n, or one of nine bits with its sign, or a register. |
| `pair word` | 246 | Two words at a register and a number of bytes, in units of 8 in seven bits with their sign. |
| `real word` | 250 | The word of an operation on two reals, without its registers. |
| `cond number` | 259 | The conditions of ARM64 for the comparisons of L; a condition and its opposite differ in the low bit. |
| `turned number` | 270 | The condition of two operands in the other order. |
| `real cond` | 276 | The condition of two Reals compared; none holds, but "not equal", when either is not a number. |
| `one word` | 286 | An instruction of one word, with no address for the link to write. |
| `reaching word` | 290 | An instruction with a field of its own for what it reaches. |
| `branch word` | 296 | A jump on a condition, given its word and that of the opposite. In a function of n items, whose instructions of one word reach no farther than 4 * n bytes, it reaches its label itself when that is under a megabyte; else the opposite goes over a jump, which reaches 128. |
| `name reached` | 302 | The address of a name, and some bytes, in register d: its page and its place there, or its four parts of sixteen bits. |
| `name taken` | 313 | A call of a name, or a jump to it: by the word that reaches it, or through x16, a register no argument is passed in and no slot lies in. |
| `most words` | 319 | The most words one instruction comes to. |
| `encoded word` | 325 | An instruction of a function of n items in bytes. |
| `number put` | 371 | A number into a register: one instruction for a small one, for a pattern of ones and for sixteen bits among ones, and at most four. The halves that are what the others already are, 0 or all ones, whichever are more, need none. |
| `halves put` | 382 | The halves that are said, the first among what the others are, the rest beside what is there. |
| `number summed` | 389 | d := a + v, for a register a, by way of `spare` when an instruction cannot hold v. |
| `stack moved` | 397 | The stack moved up v bytes, or down when v is below 0, in steps an instruction holds. |
| `stack stepped` | 404 | The stack moved by v bytes: one instruction for each part a number of 12 bits holds, shifted or not. |
| `frame size` | 416 | The bytes of the frame, a multiple of 16. |
| `framed at` | 420 | A word of the frame in memory. |
| `block offset` | 426 | The bytes from x29 to the block of the frame: its words go up from it. |
| `in reach` | 430 | The place itself when an access of n bytes holds its number of bytes; else by that number in `spare`. |
| `is frameless` | 438 | A function that keeps nothing in the frame, goes on after no call that may change the registers and has no argument on the stack needs no frame. |
| `name into` | 444 | The address of a name, and some bytes, into register r. |
| `word into` | 451 | An operand into register r. |
| `word held` | 465 | An operand in a register that is one, its own or `spare` once it is put there: for a base, and for a sum with a number, where the register that reads as 0 is the stack. |
| `word read` | 471 | An operand in a register, a 0 in the one that reads as it. |
| `address placed` | 477 | The place some bytes past the address an operand holds, for an access of n bytes. |
| `element placed` | 487 | The place of the element at index i past an address. An instruction takes a register and an index, or a register and a number, so a number of bytes beside an index is added first. |
| `address held` | 498 | The address some bytes past the one an operand holds, in a register. |
| `real into` | 507 | A Real into register x of Reals. |
| `real read` | 518 | — |
| `made in` | 526 | The register a value for slot k is made in: that of its home, else x16. |
| `home given` | 532 | The slot given the word made in register r. |
| `real given home` | 543 | The slot given the Real in register x of Reals. |
| `memory given` | 554 | Memory of n bytes given an operand; x8 holds it when it lies in no register. |
| `set code` | 562 | The instructions that put the value of an expression in the home of slot k. |
| `loaded` | 588 | The slot given the n bytes at a place: a Real straight into its register. |
| `plain set` | 593 | — |
| `WordWay` | 603 | What a word operation is to the machine: one instruction, or a quotient, or what a quotient leaves. |
| `word way` | 606 | How an operation on words is made on this processor: by one instruction, or as a quotient or a rest. |
| `operation set` | 621 | An operation of two words, made in register d. A number goes second where the operands may change places. |
| `operands turned` | 634 | The operands with a number second, where their order says nothing: only the second may be a number. |
| `number done` | 640 | An operation with a number: held by the instruction when it can, else in x17. |
| `with mask` | 660 | An operation of bits with a number that is a pattern of ones. |
| `shifted by` | 666 | A shift by a number, taken modulo the width. |
| `quotient made` | 673 | A quotient cut toward zero, or what it leaves when `rest`. By 2 to the n, a word below 0 takes 2 to the n less 1 more (its sign, moved down to n bits) before its low n bits are dropped; the word less that quotient moved back up is the rest. Else the division of the machine. |
| `raised to` | 687 | The word p with 2 to the n less 1 added when it is below 0, in x17. |
| `power written` | 691 | The place of the one bit of a number that is a power of two. |
| `fit code` | 698 | A sum, a difference or a product into slot k, then the jump on the flag of overflow (condition 6 when it did not fit, 7 when it did), which the operation sets and no move changes. A product fits when its high word is the sign of its low one. |
| `flagged with` | 716 | An operation with a number that the instruction holds. |
| `flagged of` | 722 | An operation of two operands, each read to a register. |
| `words compared` | 730 | The flags of two words compared, and the condition that says the comparison holds. A number goes second, which turns the condition round; one below 0 is added with its sign turned, which sets the same flags. |
| `words flagged` | 741 | Two words compared: the flags set, and the number of the condition that reads them. |
| `test code` | 748 | A jump taken when the comparison is what `truth` says. A word compared with 0, for being it or not, needs no flag. |
| `zero jump` | 757 | A jump taken when a word is zero, or when it is not. |
| `real set` | 763 | An operation on Reals, or a comparison of two as a truth. |
| `real made in` | 774 | The register of Reals a Real for slot k is made in: that of its home, else d0. |
| `entered` | 784 | The start of a function: its frame, the kept registers it uses saved, then each parameter into the home of its slot: first those that go to the frame or to a register of Reals, which write no register another comes in, then the others at once (`moves ordered`), then those that come on the stack and live in a register; one that lives in the frame is there (`slot lies`). |
| `came loaded` | 795 | A stack argument into the register its slot lives in. |
| `frame made` | 800 | — |
| `kept moved` | 810 | The kept registers saved in the words of the frame from word j, or given back: two at a time where an instruction reaches them. |
| `kept pair` | 819 | Two kept registers saved at a byte of the frame, or given back. |
| `kept one` | 824 | One kept register saved at a place, or given back. |
| `kept given back` | 829 | The kept registers given back. |
| `frame closed` | 833 | The end of a function: the kept registers given back, then the frame. |
| `moves code` | 841 | The moves of operands into registers, none writing one another still reads; x17 opens a ring. |
| `move code` | 844 | — |
| `stack area` | 851 | The area of m stack arguments: 8 bytes for each, a multiple of 16. LLVM lays `tailcc` out so, and the runtime, built by LLVM, calls the code of a function value by it. |
| `taken back` | 855 | The bytes of arguments a function takes back as it returns: its stack arguments by the program's own rule, none by the C rule. |
| `registers lent` | 862 | The registers saved beside a call that leaves the others: each register an argument may go in, x0 to x7, where a slot lies in one, and the address to return to where no frame holds it. Any other call is crossed by no slot in a register it may change. |
| `paired` | 872 | Registers two by two, the last of an odd number with the one that reads as 0. |
| `call code` | 881 | A call: the registers lent to it saved, the stack arguments in their area, the others into their registers at once, the code of a function value into x16, the call; then the area back, when the callee does not take it, the registers lent as they were, the result into its slot. The result comes in x0, which may be one lent. |
| `saved given back` | 896 | Registers saved two by two at the top of the stack, given back. |
| `stack given` | 900 | Operands into the words from the top of the stack, each at its place. |
| `stack put` | 904 | A word put at a place from the top of the stack. |
| `code called` | 909 | — |
| `return code` | 914 | — |
| `tail code` | 919 | A call in the last place. Between two functions of the program's own rule (a function by its name or the code of a function value) it is a jump, with any number of arguments (`args laid`). A call from or to the C rule in the last place is a call and a return. |
| `args laid` | 929 | The arguments of a call in the last place put where the callee reads them, and the jump. The area of its stack arguments ends where the area this function was given ends, so it starts `gone` bytes past where that one starts, or before it when it is the larger. An argument that lies in its word is not moved. Of the others, one whose word is a word this function was given that no operand is read from is written first; one whose word another operand still lies in, or that lies in the frame itself, is kept below the frame until the frame is given back, and goes to its word last. `room` is what is kept there, with so much more that no word written last is one still to be read. |
| `is free word` | 953 | Whether word j is one of the stack arguments a function was given, and no operand is read from it. |
| `came given` | 957 | A word this function was given on the stack set to an operand. |
| `word carried` | 963 | A word some bytes from the top of the stack copied to another. |
| `aim of` | 970 | The jump that ends a tail call; the code of a function value is in x16, a register no argument is passed in. |
| `word stored` | 975 | — |
| `element stored` | 980 | — |
| `a64 target code` | 986 | What the generator asks of this processor, a function for each form of L. |
| `start code` | 999 | The start the runtime calls (C, no operand): it calls the program's `main`, by its name, and returns. |
| `a64 encoder` | 1003 | The encoder of ARM64. The bytes between two functions are 0: four of them are the instruction that is none. |
| `idle words` | 1010 | As many bytes as asked of the instruction that does nothing, four each. |
| `op text` | 1016 | The name of an operation in the text of stage 10e. |
| `shift text` | 1033 | The name of a shift there. |
| `reg text` | 1040 | The name of a register there; number 31 is the one that is always zero. |
| `base text` | 1046 | A register where 31 is the stack. |
| `place text` | 1051 | The place of a node in the dump of stage 2: `@from-to`, the bytes of its span. |
| `cond text` | 1057 | — |
| `real text` | 1063 | The name of an operation on reals there. |
| `instruction text` | 1072 | An instruction as the assembler of ARM64 writes it, for `dump --stage 10e`. |
| `load text` | 1116 | A load of n bytes, and the letter of its register: `x` for a word whole, `w` for its low half, which clears the high one. |
| `save text` | 1126 | The name of a store there, with the letter of its register. |
| `number text` | 1134 | The number of a register after its letter. |
| `summed text` | 1140 | The register a sum with a number sets: 31 is the stack, but where the flags are set, which forget the sum there. |
