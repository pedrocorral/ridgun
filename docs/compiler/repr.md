# repr.ridgun: function reference

Source: `src/main/ridgun/lib/common/repr.ridgun` (from 1.1.68.26; before in `back/out/elf64.ridgun`). How a value is laid out in a word and on the heap, and the codes the runtime routines read: facts the lowering and every back end share, so they live in `common/` (02, 0.3 of 08). One row for each function, in source order.

- `RPrimType` (line 16): the primitive types a value can have: Int, Bool, String, Real, Tensor.

## The words of the values (ADR-0032, FINDINGS E13)
Every value is a 64-bit word: an Int n is 2n + 1, a Bool 2 or 6, Unit 0, any other word the address of a heap object whose first word holds its heap tag. The lowering and every back end write these words, and the immediates that test them, by these functions; the runtime of IR reads them (src/main/runtime/core/value.ll). Why: up to 1.1.36 each back end wrote the numbers, and the ARM64 back end read the wrong bit of a Bool (`as bool`, `not`) and compared the wrong register in its test of a type on the heap. Not chosen: a table of numbers in each back end (the fault), or the runtime as the only place (the encoders write immediates before any runtime runs).

| Function | Line | What it does | Notes |
|---|---|---|---|
| `word bit` | 16 | 2^k. |  |
| `int tag bit` | 20 | 0: the bit an Int sets in its word. |  |
| `int tag mask` | 23 | 1. |  |
| `int word` | 26 | The word of the Int n: 2n + 1. |  |
| `int not mask` | 30 | -2: every bit but the tag; the complement of an Int (`not`) is its word xor this mask, and keeps the tag. |  |
| `false word` | 33 | 2: the word of False. |  |
| `bool bit` | 36 | 2: the bit that tells True from False. |  |
| `bool mask` | 39 | 4 (2^`bool bit`). |  |
| `true word` | 42 | 6: `false word` + `bool mask`. |  |
| `bool word` | 45 | The word of a Bool. |  |
| `unit word` | 49 | 0: Unit, and a slot that holds nothing. |  |
| `heap pointer mask` | 53 | The low bits of a word that are clear when, and only when, it is a block or unit. |
| `number heap tag` | 58 | 0: a Real, or an Int too large for a tagged word. |  |
| `text heap tag` | 61 | 1. |  |
| `list heap tag` | 64 | 2: a List (a GenTensor). |  |
| `tensor heap tag` | 67 | 5: a numeric tensor. |  |
| `tuple heap tag` | 99 | — |
| `parts shift` | 108 | — |
| `kind mask` | 112 | The bits of a header below its parts: the kind of the block. |
| `ctor words` | 149 | The words of a block of each kind with n parts, and the offset of part k. |
| `tuple words` | 158 | — |
| `closure words` | 164 | — |
| `text length offset` | 173 | — |

## The codes the runtime routines read (ADR-0032 rule 3)
Since 1.1.31 a native instruction means one operation. Up to 1.1.30 several operations were one instruction chosen by a negative or large argument (`NMatchAdt _ _ _ -3`, `NAdtField _ -10`, `NIndex _ _ -1`, `NHadamard 1000+k`, `NCallBuiltin 10000+id`, `NLoadAdt0 -2 0`), and every back end decoded the numbers again. Now each is its own instruction: `NIsPrim slot kind`, `NWord1Len`, `NWord2Len`, `NTensorDim slot k`, `NIndexBorrowed base idx k`, `NTryCpuOp unit slot count`, `NFused kinds slot off len`, `NCallRuntime id slot count`, `NSysOs`, `NSysArch`; `NGtConv` takes a kind (`RGtConv`) and `NEinsumReal` is `NTryEinsumReal` (a try: 0 when the native contraction does not apply). Where a routine of a runtime takes several operations under one entry, the code it reads for each is written here, once. Types declared here: `RPrimType = PrimInt | PrimBool | PrimText | PrimReal | PrimTensor`, `RGtConv = GtListCopy | GtListTensor | GtTensorInts | GtTensorReals | GtShapeTensor | GtRepeat`. Not chosen: decoding the old codes in one function that every back end calls; the instruction would still mean several operations, and a new back end would decode them again.

| Function | Line | What it does | Notes |
|---|---|---|---|

## Blocks (ASSUMPTIONS A139, 2026-12-18)
How the blocks of the new line lie (07, `repr`): stage 9 (`back/lir/layout`) writes them and the runtime of step 5 reads them, from these functions alone. A block has its count of holders in the word before it (`count offset`) and its header first: the low byte its kind (`tuple heap tag` 3, `ctor heap tag` 4, `closure heap tag` 6, and the kinds above), bits 8 to 31 its parts (`parts shift`), bits 32 to 63 the number of its constructor in the program (the types every program has first, then those of the program, each in the order of its constructors: ASSUMPTIONS A139), or the parameters a function value still waits for (`alternative shift`); `header word` writes it. A value of a constructor holds the address of the text of its name, then its parts; a tuple its parts; a function value the address of the second entry of its function (16 R8), then what it took. A block of the pool has `immortal bit` in its count. Why: one word and one shift tell a choice the constructor, and a test of a member of a union of types reads the same word, since no two constructors of the program share a number; the name is there for the text of a value; the arity is there for the runtime. Not chosen: a table of constructors read at run time (one more load at every choice), the arity in the code of a function value (the runtime could not read it).

| Function | Line | What it does | Notes |
|---|---|---|---|
| `word bytes` | 83 | The bytes of a word. |  |
| `count offset` | 86 | Where the count of a block is: the word before it. |  |
| `record offers count offset` | 93 | The word of the record of a thread that counts the functions it has on offer (core/agents.ll), which `nothing on offer` reads. |  |
| `record self offset` | 96 | Where, from the base of fs on x86-64 Linux, the record of the calling thread keeps its own address: the word the code of a program reads (`RecordHere`). |  |
| `record features offset` | 101 | Where the record of every thread keeps the three words of the features of the processor the start found (pal/linux-x86_64.ll `cpu kept`), read by the choice of a version with one load (16 R18, `FeaturesHeld`). | Each thread keeps its own copy, written before any code of the program runs on it, so the address is the record's, which the code already reaches in one instruction; a global of the runtime would need an address of data in every generator. |
| `tuple heap tag`, `ctor heap tag`, `closure heap tag` | 84 | The kinds of the blocks of a tuple, a value of a constructor, a function value. |  |
| `ctor heap tag` | 102 | The tag of a block of a constructor, 4. | — |
| `closure heap tag` | 105 | The tag of a block of a function value, 6. | — |
| `parts shift`, `alternative shift` | 93 | Where the parts and the place (or the parameters waited for) start in a header. |  |
| `alternative shift` | 115 | Where the number of the constructor starts in the header of its block: bit 32. | — |
| `mutable shift` | 121 | The bit of the header of a value of a constructor set when its type is mutable (FR-COMP-037): the copy of a value in its mutable parts makes such a value again (`value_copied`). The number of parts is the bits from `parts shift` up to it. |
| `copy tensors bit` | 128 | What the copy of a value copies (`value_copied`, src/main/runtime/core): each numeric tensor; every list (a tensor of other elements is one at run time); each value of a constructor of a mutable type. A block that holds a part copied is made again; any other part is shared (ADR-0041, FR-COMP-037). |
| `copy lists bit` | 131 | — |
| `copy mutable bit` | 134 | — |
| `header word` | 137 | The header of a block of a kind, its parts and its place. |  |
| `ctor header word` | 141 | The header of a value of a constructor of n parts at place alt, mutable or not. |
| `immortal bit` | 145 | The bit of the count of a block that is never let go. |  |
| `ctor words`, `ctor name offset`, `ctor part offset` | 106 | The words of a value of a constructor with n parts, the offset of its name, of part k. |  |
| `ctor name offset` | 152 | The offset of the text of the name of a constructor in its block. | — |
| `ctor part offset` | 155 | The offset of part k of a constructor in its block. | — |
| `tuple words`, `tuple part offset` | 115 | The words of a tuple, the offset of part k. |  |
| `tuple part offset` | 161 | The offset of part k of a tuple in its block. | — |
| `closure words`, `closure code offset`, `closure part offset` | 121 | The words of a function value, the offset of its code, of what it took. |  |
| `closure code offset` | 167 | The offset of the second entry of a function value in its block. | — |
| `closure part offset` | 170 | The offset of value k a function value holds in its block. | — |
| `text length offset`, `list vector offset`, `list start offset`, `vector items offset`, `vector length offset` | 130 | The words of a text, a list and its vector that layout reads. |  |
| `real mark` | 178 | A number block: its first word says which number it holds, the second holds it (the bits of a `Real`, or an `Int` outside the 63 bits of a word), the third is 0. | — |
| `boxed int mark` | 184 | The header of the block of an `Int` past 63 bits. | — |
| `list vector offset` | 187 | The offset of the vector of a list in its block. | — |
| `list start offset` | 190 | The offset of the first place of a list in its vector. | — |
| `vector items offset` | 193 | The offset of the items of a vector in its block. | — |
| `vector length offset` | 196 | The offset of the length of a vector in its block. | — |

## The bits of a number block

**Why.** Layout reads the bits of a Real in place to write a row of Reals in words (`real words`); the offset has one home here, with `real mark`.

| Function or type | File | Line | What it does |
|---|---|---|---|
| `int tag shift` | repr.ridgun | 31 | The places the value of an Int is moved up by in its word: the word shifted down by them, with its sign, is the value. |
| `number bits offset` | repr.ridgun | 192 | — |
| `tensor axes offset` | repr.ridgun | 210 | A numeric tensor (core/tensor.ll): the address of the vector of its axes at `tensor axes offset`, of the vector of its data at `tensor data offset`; the kind of its elements in the bits of its header from `alternative shift`. The `packed kinds` kinds from `packed kind first` pack their elements (1, 2 or 4 bytes): the first word of the data holds the number of axes in its low bits (`packed rank mask`), the size of each axis follows a word each, then the elements. Any other kind holds a word for each element, and the sizes of its axes in their own vector. |
| `tensor data offset` | repr.ridgun | 213 | The offset of the address of the vector of the data of a numeric tensor. |
| `packed kind first` | repr.ridgun | 216 | The first kind of tensor that packs its elements (1 byte). |
| `packed kinds` | repr.ridgun | 219 | How many kinds pack their elements: 1, 2 and 4 bytes. |
| `packed rank mask` | repr.ridgun | 222 | The bits of the first word of packed data that hold the number of axes. |

## The place of the value of an Int in its word

**Why.** An Int n is the word 2n + 1: its value is the word shifted down by `int tag shift`, with its sign. `int word` writes the word by it and the definition of an instruction reads the value of an immediate by it (back/gen/llvm, `key line`), so the two agree from one home. Not chosen: the shift written as a number where it is read (a fact of the words in a second home).

## The layout of a numeric tensor (FINDINGS E389)

**Why.** Layout reads the axes and the first element of a tensor in place (back/lir/layout, `axes count`, `axis size`, `data address`); the offsets of the vectors of a tensor, the kinds that pack their elements and the mask of the number of axes in the first word of packed data have one home here, beside those of the blocks, and the runtime (core/tensor.ll) lays tensors by the same numbers.
