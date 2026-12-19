# back/lir/expansion.ridgun: function reference

Source: `src/main/ridgun/lib/back/lir/expansion.ridgun` (module `expansion`). The one expansion of the table of scalar operations (`common/builtins` `ScalarOp`) into the operations on words every generator has (06, loops; FR-COMP-031 points 3 and 9). A generator names the rows it writes with instructions of its own (`common/target` `scalar rows`); `scalars expanded` writes every other `Scalar` of a function of L as words, in slots after those of the function and with labels after its own, before the generator reads the function.

## Why
The meanings of the rows are written once: an element is a whole number of 2^k bytes widened to 64 bits by its sign, or the bits of a Real; `+ - * and or xor not shl` work on 64 bits and the result is cut back to the width; a count of a shift or a rotation is taken modulo the width; `shr`, `rotl`, `rotr` read the bits of the width as they lie (`shr` logical); `mulhi` is the high half of the unsigned product at the width; `clmul` and `clmulhi` the halves of the product with no carries; `/` and `%` are signed at 64 bits, by 0 they give 0, by -1 the negation and 0; a comparison is signed. A back end that lacks an instruction takes this one expansion, so the result of a row is the same on every target. The rows of Reals have no expansion: a generator that lacks one is an internal error at the place. Not chosen: each back end its own fallback (three copies of one meaning that can drift), a call of the runtime per element (a call where a few word operations do).

| Function or type | Line | What it does |
|---|---|---|
| `Taken` | 28 | What an expansion has taken: the slots after the base it uses at most, and the next label. |
| `scalars expanded` | 31 | A function of L with every `Scalar` the rows do not have written as words. |
| `walked body` | 43 | — |
| `walked taken` | 46 | — |
| `label top` | 50 | The highest label of the statements (0 when there is none). |
| `label of` | 53 | — |
| `stmts expanded` | 72 | — |
| `stmt joined` | 75 | — |
| `stmt expanded` | 78 | — |
| `row had` | 106 | Whether the generator writes the row of operation o at kind el itself. |
| `kind bits` | 113 | The bits of an element kind of whole numbers. |
| `width mask` | 119 | — |
| `row written` | 123 | `Scalar o el a b` into slot d, in words: the work in the slots from base, then d. |
| `used` | 150 | The statements of an expansion that used n slots. |
| `cut words` | 168 | A word cut to the width of a kind into d: the low bits, extended with zeros or with the sign. |
| `unsigned bits` | 177 | The bits of the width of x as they lie, into slot u. |
| `rotated` | 184 | A rotation at width w into slot t: the bits shifted one way, or those shifted out the other way. The slots: t the result, t+1 the bits, t+2 the count, t+3 the count the other way. |
| `high product` | 193 | The high half of the unsigned product at width w into slot t: below 64 bits the product of the two fits in a word; at 64, from the halves of 32 bits (four products and their carries). |
| `halves product` | 198 | — |
| `carryless` | 214 | The product with no carries at the width, one bit of b at a time: each set bit i adds a shifted by i to the low half and the bits that pass the width to the high half. The slots: t the low half, t+1 the high, t+2 and t+3 the bits of a and b, t+4 the bit, t+5 a bit and a shift. |
| `carry half` | 230 | — |
| `larger of` | 38 | — |
