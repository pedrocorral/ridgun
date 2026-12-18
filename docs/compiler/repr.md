# repr.ridgun: function reference

Source: `src/main/ridgun/lib/common/repr.ridgun` (from 1.1.68.26; before in `back/out/elf64.ridgun`). How a value is laid out in a word and on the heap, and the codes the runtime routines read: facts the lowering and every back end share, so they live in `common/` (02, 0.3 of 08). One row for each function, in source order.

- `RPrimType` (line 16): the primitive types a value can have: Int, Bool, String, Real, Tensor.

## The words of the values (ADR-0032, FINDINGS E13)
Every value is a 64-bit word: an Int n is 2n + 1, a Bool 2 or 6, Unit 0, any other word the address of a heap object whose first word holds its heap tag. The lowering and every back end write these words, and the immediates that test them, by these functions; the runtime of IR reads them (src/main/runtime/core/value.ll). Why: up to 1.1.36 each back end wrote the numbers, and the ARM64 back end read the wrong bit of a Bool (`as bool`, `not`) and compared the wrong register in its test of a type on the heap. Not chosen: a table of numbers in each back end (the fault), or the runtime as the only place (the encoders write immediates before any runtime runs).

| Function | Line | What it does | Notes |
|---|---|---|---|
| `word bit` | 19 | 2^k. | |
| `int tag bit` | 23 | 0: the bit an Int sets in its word. | |
| `int tag mask` | 26 | 1. | |
| `int word` | 29 | The word of the Int n: 2n + 1. | |
| `int not mask` | 33 | -2: every bit but the tag; the complement of an Int (`not`) is its word xor this mask, and keeps the tag. | |
| `false word` | 36 | 2: the word of False. | |
| `bool bit` | 39 | 2: the bit that tells True from False. | |
| `bool mask` | 42 | 4 (2^`bool bit`). | |
| `true word` | 45 | 6: `false word` + `bool mask`. | |
| `bool word` | 48 | The word of a Bool. | |
| `unit word` | 52 | 0: Unit, and a slot that holds nothing. | |
| `heap pointer bits` | 55 | 3: the low bits that are clear in the address of a heap object. | |
| `heap pointer mask` | 58 | 7. | |
| `number heap tag` | 63 | 0: a Real, or an Int too large for a tagged word. | |
| `text heap tag` | 66 | 1. | |
| `list heap tag` | 69 | 2: a List (a GenTensor). | |
| `tensor heap tag` | 72 | 5: a numeric tensor. | |
| `heap tag of prim` | 75 | The heap tag of a primitive type on the heap (Text, Real, Tensor); -1 for another. | |

## The codes the runtime routines read (ADR-0032 rule 3)
Since 1.1.31 a native instruction means one operation. Up to 1.1.30 several operations were one instruction chosen by a negative or large argument (`NMatchAdt _ _ _ -3`, `NAdtField _ -10`, `NIndex _ _ -1`, `NHadamard 1000+k`, `NCallBuiltin 10000+id`, `NLoadAdt0 -2 0`), and every back end decoded the numbers again. Now each is its own instruction: `NIsPrim slot kind`, `NWord1Len`, `NWord2Len`, `NTensorDim slot k`, `NIndexBorrowed base idx k`, `NTryCpuOp unit slot count`, `NFused kinds slot off len`, `NCallRuntime id slot count`, `NSysOs`, `NSysArch`; `NGtConv` takes a kind (`RGtConv`) and `NEinsumReal` is `NTryEinsumReal` (a try: 0 when the native contraction does not apply). Where a routine of a runtime takes several operations under one entry, the code it reads for each is written here, once. Types declared here: `RPrimType = PrimInt | PrimBool | PrimText | PrimReal | PrimTensor`, `RGtConv = GtListCopy | GtListTensor | GtTensorInts | GtTensorReals | GtShapeTensor | GtRepeat`. Not chosen: decoding the old codes in one function that every back end calls; the instruction would still mean several operations, and a new back end would decode them again.

| Function | Line | What it does | Notes |
|---|---|---|---|
| `prim match code` | 81 | The code of a primitive type for the match entry of the runtimes: -1 Int, -2 Bool, -3 String, -4 Real, -5 Tensor. | |
| `prim type of tag` | 90 | The primitive type of a number of `prim type tag id` (compiler.ridgun). | |
| `word1 len code` | 99 | -1: the length of the block word 1 points to (a text's length, a tensor's rank). | |
| `word2 len code` | 102 | -2: the length of the block word 2 points to (a list's length). | |
| `tensor dim code` | 105 | `-10 - k`: dimension k. | |
| `borrowed index code` | 109 | `-k`: a read of a tensor with k indices that leaves the tensor in its slot. | |
| `fused op code` | 114 | `1000 + kinds`: a fused program with the element kinds of its tensors (src/main/runtime/core/fuse.ll). | |
| `cpu op code` | 117 | `-1 - unit`: a processor operation (FR-COMP-034). | |

## Blocks (ASSUMPTIONS A139, 2026-12-18)
How the blocks of the new line lie (07, `repr`): stage 9 (`back/lir/layout`) writes them and the runtime of step 5 reads them, from these functions alone. A block has its count of holders in the word before it (`count offset`) and its header first: the low byte its kind (`tuple heap tag` 3, `ctor heap tag` 4, `closure heap tag` 6, and the kinds above), bits 8 to 31 its parts (`parts shift`), bits 32 to 63 the place of its constructor among those of its type, or the parameters a function value still waits for (`alternative shift`); `header word` writes it. A value of a constructor holds the address of the text of its name, then its parts; a tuple its parts; a function value the address of the second entry of its function (16 R8), then what it took. A block of the pool has `immortal bit` in its count. Why: one word and one shift tell a choice the constructor; the name is there for the text of a value; the arity is there for the runtime. Not chosen: a table of constructors read at run time (one more load at every choice), the arity in the code of a function value (the runtime could not read it).

| Function | Line | What it does | Notes |
|---|---|---|---|
| `word bytes` | 132 | The bytes of a word. | |
| `count offset` | 135 | Where the count of a block is: the word before it. | |
| `tuple heap tag`, `ctor heap tag`, `closure heap tag` | 138 | The kinds of the blocks of a tuple, a value of a constructor, a function value. | |
| `parts shift`, `alternative shift` | 147 | Where the parts and the place (or the parameters waited for) start in a header. | |
| `header word` | 153 | The header of a block of a kind, its parts and its place. | |
| `immortal bit` | 156 | The bit of the count of a block that is never let go. | |
| `ctor words`, `ctor name offset`, `ctor part offset` | 160 | The words of a value of a constructor with n parts, the offset of its name, of part k. | |
| `tuple words`, `tuple part offset` | 169 | The words of a tuple, the offset of part k. | |
| `closure words`, `closure code offset`, `closure part offset` | 175 | The words of a function value, the offset of its code, of what it took. | |
| `text length offset`, `list vector offset`, `list start offset`, `vector items offset`, `vector length offset` | 184 | The words of a text, a list and its vector that layout reads. | |
