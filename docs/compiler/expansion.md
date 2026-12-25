# back/lir/expansion.ridgun: function reference

Source: `src/main/ridgun/lib/back/lir/expansion.ridgun` (module `expansion`). The one expansion of the table of scalar operations (`common/builtins` `ScalarOp`) into the operations on words every generator has (06, loops; FR-COMP-031 points 3 and 9). For a generator with no instructions of its own for them (`common/target` `writes widths`) `scalars expanded` writes every `Scalar` of a function of L as words, in slots after those of the function and with labels after its own, before the generator reads the function.

## Why
The meanings of the rows are written once: an element is a whole number of 2^k bytes widened to 64 bits by its sign, or the bits of a Real; `+ - * and or xor not shl` work on 64 bits and the result is cut back to the width; a count of a shift or a rotation is taken modulo the width; `shr`, `rotl`, `rotr` read the bits of the width as they lie (`shr` logical); `mulhi` is the high half of the unsigned product at the width; `clmul` and `clmulhi` the halves of the product with no carries; `/` and `%` are signed at 64 bits, by 0 they give 0, by -1 the negation and 0; a comparison is signed. A back end that lacks an instruction takes this one expansion, so the result of a row is the same on every target. The rows of Reals have no expansion: a generator that lacks one is an internal error at the place. Not chosen: each back end its own fallback (three copies of one meaning that can drift), a call of the runtime per element (a call where a few word operations do).

| Function or type | Line | What it does |
|---|---|---|
| `Taken` | 33 | What an expansion has taken: the slots after the base it uses at most, and the next label. |
| `scalars expanded` | 261 | A function of L with every `Scalar` written as words. |
| `walked body` | 268 | — |
| `walked taken` | 271 | — |
| `label top` | 275 | The highest label of the statements (0 when there is none). |
| `label of` | 278 | — |
| `stmts expanded` | 300 | — |
| `stmt joined` | 303 | — |
| `stmt expanded` | 306 | — |
| `kind bits` | 341 | The bits of an element kind of whole numbers. |
| `width mask` | 347 | — |
| `row written` | 351 | `Scalar o n s a b` into slot d, in words: the work in the slots from base, then d. |
| `used` | 376 | The statements of an expansion that used n slots. |
| `cut words` | 394 | A word cut to the width of a kind into d: the low bits, extended with zeros or with the sign. |
| `unsigned bits` | 403 | The bits of the width of x as they lie, into slot u. |
| `rotated` | 410 | A rotation at width w into slot t: the bits shifted one way, or those shifted out the other way. The slots: t the result, t+1 the bits, t+2 the count, t+3 the count the other way. |
| `high product` | 419 | The high half of the unsigned product at width w into slot t: below 64 bits the product of the two fits in a word; at 64, from the halves of 32 bits (four products and their carries). |
| `halves product` | 424 | — |
| `carryless` | 440 | The product with no carries at the width, one bit of b at a time: each set bit i adds a shifted by i to the low half and the bits that pass the width to the high half. The slots: t the low half, t+1 the high, t+2 and t+3 the bits of a and b, t+4 the bit, t+5 a bit and a shift. |
| `carry half` | 456 | — |
| `written for` | 37 | A function of L as generator g reads it: its lanes as g holds them (common/target `lanes held`), then the operations on whole numbers of a width as words, when g does not write them itself. |
| `lanes as held` | 44 | The function with its lanes as the generator holds them: in vectors, or a word slot for each lane. |
| `element worked` | 50 | Row o of the table of scalar operations on two elements of a kind, into slot d: the one place where a row and a kind, which M says apart, become an operation on whole numbers (`Scalar`), one on Reals (`OnReals`), or an internal error. |
| `LaneSlots` | 74 | For a generator that holds lanes as words: each slot of lanes becomes one word slot for each lane, after the slots of the function, and each operation on lanes one statement for each lane: a lane is a word of its kind extended to 64 bits, as an element is (above). A read of a tensor reads the elements of the row one after the other; a look-up checks each place below the count, unless the count is past every place the kind of the places holds; a pick copies the lane at each position; a conversion of widths reads the bits of each lane where they lie among the bytes of the group (the lowest byte first); a row of the table is the `Scalar` of each lane, which `scalars expanded` then writes; a cut cuts each lane; lanes given are the words given, cut. Two slots after the lanes are its own. An instruction of a processor is never met here: the variants are dropped for a generator that writes none (driver/pipeline). |
| `LaneRun` | 78 | The lanes a slot holds: the kind of their elements, how many, and the word slot of the first, the others after it. |
| `lanes expanded` | 80 | — |
| `lane temps` | 91 | The slots of its own the writing of lanes takes, when the function has lanes: two, then one for each operand of the call of most operands that hands lanes (one, when it gives back lanes and calls none such); a function with none is written as it is. |
| `operands handed` | 98 | The slots a statement hands lanes in: one for each operand of a call one of whose operands is lanes; one for lanes given back. |
| `lanes handed` | 120 | How many operands a call has when one of them is a slot of lanes; none otherwise. |
| `lanes operand` | 125 | Whether an operand is a slot of lanes. |
| `lanes from block` | 131 | The lanes of slot k read from the block its slot holds, which is then freed. |
| `lanes into block` | 137 | The lanes of slot k written into a new block, its address in slot d. |
| `handed blocks` | 143 | The operands of a call, each of lanes given in a block in the slot of its place. |
| `handed block` | 146 | The operand in place j written into a new block, when it is lanes. |
| `handed operands` | 151 | The operands of a call, each one of lanes as the slot that holds its block. |
| `handed operand` | 154 | One operand of a call: the slot that holds its block when it is lanes, else itself. |
| `result taken` | 160 | What a call gives back into slot r, when r holds lanes: read from the block, which is freed. |
| `lanes placed` | 165 | — |
| `lanes stmts` | 168 | — |
| `lanes stmt` | 171 | — |
| `lane slot` | 192 | The word slot of lane i of a run of lanes (a slot of lanes keeps its number, which nothing reads after). |
| `lane at` | 196 | Lane i of an operand: of a slot of lanes its word slot; a word is the same in every lane. |
| `lane kind` | 203 | — |
| `lane op words` | 210 | — |
| `run ended` | 233 | The run ended by an entry that tells what went wrong and never comes back: the path ends there, so what is read after it needs no second reading. It stands aside: at most one run in a program comes to it. It stands aside: at most one run in a program comes to it. It stands aside: at most one run in a program comes to it. |
| `place checked` | 238 | The check of place x of a look-up below count c: none when the count is past every place the kind of the places holds (a kind without sign of w bits holds places below 2^w). |
| `picked lane` | 245 | The lane at position p of the groups of a pick: of the first while p is below its lanes, else of the second, its lanes after those of the first. |
| `width read` | 253 | Lane i of w bits of the bytes of group g, whose lanes are of `from` bits, into slot t (t + 1 its own): within one lane of g, its bits shifted down; over several, each taken at its width and put at its place. |
| `order cond` | 380 | The comparison of words of an order of the table. |
| `fitted` | 390 | The work, then its result in slot t cut to the width of the kind into d. |

## Lanes written as words (ASSUMPTIONS A186; FINDINGS E501)

**Why.** L carries a group in one form, a slot of lanes and the operations on lanes, on every target; the verifier of L checks that form and not the target (the design session's condition 2 of A186). How a target holds lanes is data of the target (`lanes held`, common/target): LLVM as vectors, the encoder and wasm32 as words. For a generator that holds them as words, `lanes expanded` writes every slot of lanes as one slot of a word for each lane, after the slots of the function (`LaneSlots`, `lane slot`), and every operation on lanes as the statements on those words (`lanes stmt`, `lane op words`): a row read is a narrow load of each element at the element number it is given past the address of the data, lanes stored a narrow store of each, a row of the table on lanes the same `Scalar` on each lane (expanded by `scalars expanded` after it, so each lane has the one meaning of the row), a pick a copy of the lane at each position (`picked lane`), a conversion of widths the bits of each lane where they lie, the lowest first (`width read`), a cut the low bits of each, a look-up a load of the element at each lane, checked below the count only when the count is below the largest index the kind of a lane holds (`place checked`). Then the generator writes words, as it always did, and calls nothing of the runtime for a group. `written for` says which writing each generator takes. Not chosen: lanes refused by the verifier of L on a target that holds none (the first wording of A186, widened by the design session: the portable definition runs on every target and holds its groups as lanes); the vector instructions of wasm32 (`v128`), which would need a writer of their own for the same meaning: an option for later, with the same form of L.

**Why lanes cross a call in a block of words (ASSUMPTIONS A189).** The encoder and wasm32 give back one word and hand one word for each parameter, so the lanes of a group that crosses a call of an operation cross it in a block of one word for each lane: the giver makes the block (`block_new`, n words) and writes each lane in it (`lanes into block`), the taker reads them and frees it (`lanes from block`, `block_free`). A parameter of lanes is read at the start of the function; an operand of lanes of a call or a tail call is given in a slot of its own after the two of the expansion, one for each operand of the call of most operands that hands lanes (`lane temps`, `operands handed`), so no operand is overwritten before the call reads it; lanes given back are given in the first of those slots; what a call gives back into a slot of lanes is read from the block the call returned in that slot. A function with no lanes is written as it is. Not chosen: a frame shared by giver and taker (a calling rule of its own for two generators); the lanes as several words given back (neither generator gives back more than one word).

**Why an operation on Reals is a type of its own (FINDINGS E738, 1.1.68.175).** L had one form, `Scalar o el a b`: any row of the table at any kind of element. So it could say the `xor` of two Reals, and each generator had an answer for the twelve rows Reals have not: LLVM gave 0 and went on, wasm32 and the encoder stopped the program. Nothing reached them, and nothing said so. Now `Scalar` holds the bytes and the sign of whole numbers, and `OnReals` one of the five operations of `RealRow`; the generators match those five, and what M says apart is joined in one place (`element worked`), which refuses. Not taken: an internal error in each of the twelve arms, which keeps three copies of what Reals have; the kind of the step in M made two types too, since a step of M is written before its kind is known (`kind put`, middle/opt/instancing).
