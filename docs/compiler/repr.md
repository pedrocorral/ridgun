# repr.ridgun: function reference

Source: `src/main/ridgun/lib/common/repr.ridgun` (from 1.1.68.26; before in `back/out/elf64.ridgun`). How a value is laid out in a word and on the heap, and the codes the runtime routines read: facts the lowering and every back end share, so they live in `common/` (02, 0.3 of 08). One row for each function, in source order.

- `RPrimType` (line 16): the primitive types a value can have: Int, Bool, String, Real, Tensor.

## The words of the values (ADR-0032, FINDINGS E13)
Every value is a 64-bit word: an Int n is 2n + 1, a Bool 2 or 6, Unit 0, any other word the address of a heap object whose first word holds its heap tag. The lowering and every back end write these words, and the immediates that test them, by these functions; the runtime of IR reads them (src/main/runtime/core/value.ll). Why: up to 1.1.36 each back end wrote the numbers, and the ARM64 back end read the wrong bit of a Bool (`as bool`, `not`) and compared the wrong register in its test of a type on the heap. Not chosen: a table of numbers in each back end (the fault), or the runtime as the only place (the encoders write immediates before any runtime runs).

| Function | Line | What it does | Notes |
|---|---|---|---|
| `MemberKind` | repr.ridgun | 24 | What tells a value among those of a union (ADR-0039: a value of a member is a value of the union as it is, with no block around it): an `Int`, a truth value, a character, a text, a `Real`, a value of one of the constructors named, or of any of several kinds. `KindUntold`: a type no test tells, which stage 6 refuses in a union (`members untold`) and layout refuses again. |
| `NumberKind` | repr.ridgun | 29 | A kind of number: the word of its type, the bytes of an element of a tensor of it, whether it has a sign, whether it is a real or a whole number, whether a group of the processor has lanes of it, and whether an element written so in a signature keeps that type instead of `Int` (FR-COMP-022). | — |
| `number kinds` | repr.ridgun | 32 | The kinds of number, `Int` first: the one place that says what each is. | — |
| `kind width` | repr.ridgun | 48 | The bits of a number of a kind. | — |
| `word bit` | 52 | 2^k, k from 0 to 63. |  |
| `int tag bit` | 55 | 0: the bit an Int sets in its word. |  |
| `int tag mask` | 58 | 1. |  |
| `int word` | 61 | The word of the Int n: 2n + 1. |  |
| `int not mask` | 70 | -2: every bit but the tag; the complement of an Int (`not`) is its word xor this mask, and keeps the tag. |  |
| `false word` | 73 | 2: the word of False. |  |
| `bool bit` | 76 | 2: the bit that tells True from False. |  |
| `bool mask` | 79 | 4 (2^`bool bit`). |  |
| `true word` | 82 | 6: `false word` + `bool mask`. |  |
| `bool word` | 85 | The word of a Bool. |  |
| `bits read` | repr.ridgun | 90 | The 64 bits of the real a text writes, and the real of 64 bits as the shortest text that reads back as it. | — |
| `bits written` | repr.ridgun | 93 | — | — |
| `unit word` | 96 | 0: Unit, and a slot that holds nothing. |  |
| `char mark` | repr.ridgun | 100 | The low bits of the word of a character, under `heap pointer mask`: no other word has them. |
| `char shift` | repr.ridgun | 104 | The places the number of a character is moved up by in its word. |
| `char word` | repr.ridgun | 107 | — |
| `heap pointer mask` | 111 | The low bits of a word that are clear when, and only when, it is a block or unit. |
| `number heap tag` | 116 | 0: a Real, or an Int too large for a tagged word. |  |
| `text heap tag` | 119 | 1. |  |
| `list heap tag` | 122 | 2: a List (a GenTensor). |  |
| `tensor heap tag` | 125 | 5: a numeric tensor. |  |
| `tuple heap tag` | 166 | — |
| `parts shift` | 175 | — |
| `kind mask` | 179 | The bits of a header below its parts: the kind of the block. |
| `ctor words` | 209 | The words of a block of each kind with n parts, and the offset of part k. |
| `ctor form offset` | repr.ridgun | 216 | A block of a constructor points at the form of its constructor, data of the program: the address of the text of its name, how many words of marks follow, and those words (`kinds packed`), a mark for each part, in their order: whether the part is a real, held in its 64 bits. A constructor with no such part has no words, so its blocks are walked with no mark to read. |
| `form name offset` | repr.ridgun | 219 | — |
| `form count offset` | repr.ridgun | 222 | — |
| `form marks offset` | repr.ridgun | 225 | — |
| `kinds a word` | repr.ridgun | 230 | Marks packed in words, `kinds a word` in each, the first in the low bit of the first; mark b is in word `kinds word of b`, where `kinds bit of b` alone is set. |
| `kinds word of` | repr.ridgun | 233 | — |
| `kinds bit of` | repr.ridgun | 236 | — |
| `kinds packed` | repr.ridgun | 239 | — |
| `kinds sum` | repr.ridgun | 243 | — |
| `code kinds offset` | repr.ridgun | 253 | The code of a function value says of its result (mark 0) and of each parameter it waits for (mark j + 1 for parameter j) whether it is a real. Its words lie just before the code: word w at this offset from it. A target whose functions have no address keeps them as rows of constant memory, in the order of its table: word w of the function in place k of rows of n words is word `kinds row word k n w` from the first. |
| `kinds row word` | repr.ridgun | 256 | — |
| `tuple words` | 262 | — |
| `closure words` | 268 | — |
| `text length offset` | 277 | — |
| `text start offset` | repr.ridgun | 281 | The first byte of a text, after its length. | — |

## Every test of "an address, or not", with the mark of a character (2026-12-23)
A character is `8c + 4` (`char word`): its low three bits are 4, so they are never all clear. There are two questions, each with one home where code is made and one in the runtime.

**Is this word a block?** The low three bits are clear and the word is not unit (0). A character answers no.

| Home | Who asks | What a character gets |
|---|---|---|
| `on block` (layout) | the tests of a member of a union (`told words`: an `Int` kept in a block, a real; `tag told`: a text, a list, a tensor, a constructor, a function) | no: its block is never read |
| `KindChar` in `told words` (layout) | the test of the member `Char` | yes, by the mark itself |
| `rg_is_heap` (value.ll) | `rg_has_tag`, `rg_clone`, `rg_drop`, `rg_value_dec`, `rg_copy_walk`, `rg_equal`, `rg_is_int`, `rg_is_realv`, `rg_buf_value`, `rg_value_kind`, `rg_idem_val`, `rg_cmm_same_ptr` | no: no holder counted, nothing copied, equal only to the same word |
| `rg_is_char` (value.ll) | `rg_buf_value`, which writes a value whose type it is not told | yes: it is written as the character |

**Is this `Int` in its word, or in a block?** Bit 0 is set, or clear. The question is asked only of a word whose type is `Int`, so a character never comes to it; asked of one it would answer "in a block", which is why no value of an untold type may be asked it first.

| Home | Who asks | Why no character comes |
|---|---|---|
| `kind count words` (layout) | a holder taken or let go of an `Int` | the type is `WordInt`; `WordChar` has its own row, which counts nothing |
| `index word`, `lane word`, `int untagged`, the place of a write, the operations on `Int` (layout) | an operand read as a number | the type is `WordInt` |
| `rg_int_of`, `rg_raw_word`, `rg_index_of` (runtime) | an operand of an entry | the signature of the entry says `Int`; the last two test the block with `rg_has_tag`, so another word is itself, or no index |
| `rg_is_int`, `rg_buf_value` (runtime) | a value of an untold type | bit 0 set says `Int`; bit 0 clear goes on to `rg_is_heap`, never to a read |

## The codes the runtime routines read (ADR-0032 rule 3)
Since 1.1.31 a native instruction means one operation. Up to 1.1.30 several operations were one instruction chosen by a negative or large argument (`NMatchAdt _ _ _ -3`, `NAdtField _ -10`, `NIndex _ _ -1`, `NHadamard 1000+k`, `NCallBuiltin 10000+id`, `NLoadAdt0 -2 0`), and every back end decoded the numbers again. Now each is its own instruction: `NIsPrim slot kind`, `NWord1Len`, `NWord2Len`, `NTensorDim slot k`, `NIndexBorrowed base idx k`, `NTryCpuOp unit slot count`, `NFused kinds slot off len`, `NCallRuntime id slot count`, `NSysOs`, `NSysArch`; `NGtConv` takes a kind (`RGtConv`) and `NEinsumReal` is `NTryEinsumReal` (a try: 0 when the native contraction does not apply). Where a routine of a runtime takes several operations under one entry, the code it reads for each is written here, once. Types declared here: `RPrimType = PrimInt | PrimBool | PrimText | PrimReal | PrimTensor`, `RGtConv = GtListCopy | GtListTensor | GtTensorInts | GtTensorReals | GtShapeTensor | GtRepeat`. Not chosen: decoding the old codes in one function that every back end calls; the instruction would still mean several operations, and a new back end would decode them again.

| Function | Line | What it does | Notes |
|---|---|---|---|

## Blocks (ASSUMPTIONS A139, 2026-12-18)
How the blocks of the new line lie (07, `repr`): stage 9 (`back/lir/layout`) writes them and the runtime of step 5 reads them, from these functions alone. A block has its count of holders in the word before it (`count offset`) and its header first: the low byte its kind (`tuple heap tag` 3, `ctor heap tag` 4, `closure heap tag` 6, and the kinds above), bits 8 to 31 its parts (`parts shift`), bits 32 to 63 the number of its constructor in the program (the types every program has first, then those of the program, each in the order of its constructors: ASSUMPTIONS A139), or the parameters a function value still waits for (`alternative shift`); `header word` writes it. A value of a constructor holds the address of the text of its name, then its parts; a tuple its parts; a function value the address of the second entry of its function (16 R8), then what it took. A block of the pool has `immortal bit` in its count. Why: one word and one shift tell a choice the constructor, and a test of a member of a union of types reads the same word, since no two constructors of the program share a number; the name is there for the text of a value; the arity is there for the runtime. Not chosen: a table of constructors read at run time (one more load at every choice), the arity in the code of a function value (the runtime could not read it).

| Function | Line | What it does | Notes |
|---|---|---|---|
| `word bytes` | 141 | The bytes of a word. |  |
| `whole words` | repr.ridgun | 146 | The bytes of a text as data: zeros after them to the end of the last word. A text is read by whole words (core/binop.ll, `rg_text_equal`), so its data, as the block of one that is made, holds the whole of the last. |
| `count offset` | 151 | Where the count of a block is: the word before it. |  |
| `record self offset` | 157 | Where, from the base of fs on x86-64 Linux, the record of the calling thread keeps its own address: the word the code of a program reads (`RecordHere`). |  |
| `record features offset` | 163 | Where the record of every thread keeps the three words of the features of the processor the start found (pal/linux-x86_64.ll `cpu kept`), read by the choice of a version with one load (16 R18, `FeaturesHeld`). | Each thread keeps its own copy, written before any code of the program runs on it, so the address is the record's, which the code already reaches in one instruction; a global of the runtime would need an address of data in every generator. |
| `tuple heap tag`, `ctor heap tag`, `closure heap tag` | 84 | The kinds of the blocks of a tuple, a value of a constructor, a function value. |  |
| `ctor heap tag` | 169 | The tag of a block of a constructor, 4. | — |
| `closure heap tag` | 172 | The tag of a block of a function value, 6. | — |
| `parts shift`, `alternative shift` | 93 | Where the parts and the place (or the parameters waited for) start in a header. |  |
| `alternative shift` | 182 | Where the number of the constructor starts in the header of its block: bit 32. | — |
| `mutable shift` | 188 | The bit of the header of a value of a constructor set when its type is mutable (FR-COMP-037): the copy of a value in its mutable parts makes such a value again (`value_copied`). The number of parts is the bits from `parts shift` up to it. |
| `copy tensors bit` | 194 | What the copy of a value copies (`value_copied`, src/main/runtime/core): each tensor; and, in the copy of a value that fills a tensor, each value of a constructor of a mutable type. A block that holds a part copied is made again; any other part is shared (ADR-0041, FR-COMP-037). |
| `header word` | 197 | The header of a block of a kind, its parts and its place. |  |
| `ctor header word` | 201 | The header of a value of a constructor of n parts at place alt, mutable or not. |
| `immortal bit` | 205 | The bit of the count of a block that is never let go. |  |
| `ctor words`, `ctor name offset`, `ctor part offset` | 106 | The words of a value of a constructor with n parts, the offset of its name, of part k. |  |
| `ctor part offset` | 259 | The offset of part k of a constructor in its block. | — |
| `tuple words`, `tuple part offset` | 115 | The words of a tuple, the offset of part k. |  |
| `tuple part offset` | 265 | The offset of part k of a tuple in its block. | — |
| `closure words`, `closure code offset`, `closure part offset` | 121 | The words of a function value, the offset of its code, of what it took. |  |
| `closure code offset` | 271 | The offset of the second entry of a function value in its block. | — |
| `closure part offset` | 274 | The offset of value k a function value holds in its block. | — |
| `text length offset`, `list vector offset`, `list start offset`, `vector items offset`, `vector length offset` | 130 | The words of a text, a list and its vector that layout reads. |  |
| `real mark` | 286 | A number block: its first word says which number it holds, the second holds it (the bits of a `Real`, or an `Int` outside the 63 bits of a word), the third is 0. | — |
| `boxed int mark` | 292 | The header of the block of an `Int` past 63 bits. | — |
| `list vector offset` | 295 | The offset of the vector of a list in its block. | — |
| `list start offset` | 298 | The offset of the first place of a list in its vector. | — |
| `vector items offset` | 320 | The offset of the items of a vector in its block. | — |
| `vector length offset` | 323 | The offset of the length of a vector in its block. | — |
| `part first offset` | repr.ridgun | 327 | The part a thread holds of a range on offer (core/ranges.ll): its first place, a number as the machine has it, that only that thread writes. |
| `part end offset` | repr.ridgun | 331 | The end of that part, such a number too. |
| `room head` | repr.ridgun | 336 | The room of a group of `\|\|` lines (core/ranges.ll), in the frame of the function that holds it: so many bytes that are the same for every group, among them one that is 0, the count of the lines a line that reads none reads, and one that names who waits for a line, 0 while nobody does. | — |
| `room none offset` | repr.ridgun | 339 | — | — |
| `room lines offset` | repr.ridgun | 343 | And how many lines it has, after which the values lie. | — |
| `room waits offset` | repr.ridgun | 346 | — | — |
| `room word offset` | repr.ridgun | 350 | A room is named by its address and this much more, a word whatever walks a block takes for a number. | — |
| `in a word` | repr.ridgun | 354 | Whether an `Int` lies in its word, beside its tag: from -2^62 to 2^62 - 1. Any other is a block. | — |

## The bits of a number block

**Why.** Layout reads the bits of a Real in place to write a row of Reals in words (`real words`); the offset has one home here, with `real mark`.

| Function or type | File | Line | What it does |
|---|---|---|---|
| `int tag shift` | repr.ridgun | 66 | The places the value of an Int is moved up by in its word: the word shifted down by them, with its sign, is the value. |
| `number bits offset` | repr.ridgun | 289 | — |
| `tensor data offset` | repr.ridgun | 305 | The offset of the address of the vector of the data of a numeric tensor. |
| `tensor sizes offset` | 308 | — |  |
| `parts mask` | 312 | The number of parts a header holds, once it is moved down by `parts shift`. |  |
| `items word offset` | repr.ridgun | 317 | The items of a list that gave them up (16 R21) are the address of the first of them and this much more: a word whatever walks a block takes for a number, so that a function value that holds it lets nothing of it go. |

## The place of the value of an Int in its word

**Why.** An Int n is the word 2n + 1: its value is the word shifted down by `int tag shift`, with its sign. `int word` writes the word by it and the definition of an instruction reads the value of an immediate by it (back/gen/llvm, `key line`), so the two agree from one home. Not chosen: the shift written as a number where it is read (a fact of the words in a second home).

## The layout of a numeric tensor (FINDINGS E389)

**Why.** Layout reads the axes and the first element of a tensor in place (back/lir/layout, `axes count`, `axis size`, `data address`); the offsets of the vectors of a tensor, the kinds that pack their elements and the mask of the number of axes in the first word of packed data have one home here, beside those of the blocks, and the runtime (core/tensor.ll) lays tensors by the same numbers.
