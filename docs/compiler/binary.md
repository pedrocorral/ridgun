# src/main/ridgun/lib/common/binary.ridgun: function reference

## `lib/common/binary.ridgun` (86 lines)

Whole numbers as a machine holds them: a run of low bits, the bytes of a number in their order, the next multiple of a power of two. What writes code or a file of the machine asks them, and so do both back ends. A word whose low n bits are 1, n from 1 to 64. The bytes of a number, least significant first. A number up to the next multiple of a power of two. A shift to the right that copies the sign: of a negative word, the complement of the shift of its complement.

| Function or type | Line | What it does |
|---|---|---|
| `low ones` | 13 | A word whose low n bits are 1, n from 1 to 64. |
| `little bytes` | 19 | The bytes of a number, least significant first. |
| `aligned up` | 23 | A number up to the next multiple of a power of two. |
| `signed shift` | 28 | A shift to the right that copies the sign: of a negative word, the complement of the shift of its complement. |
| `bit of` | 34 | A truth as a bit: 1 or 0. |
| `power place` | 39 | The place of the one bit of a number that is a power of two above 1; any other number has none. |
| `bits below` | 44 | The place of the highest bit of a number, counted from k. |
| `int max` | 48 | The largest Int. |
| `int min` | 51 | The smallest Int. |
| `word margin` | 56 | How far a number beside another may be from it: a parameter known a word is this far from both ends of the words, so each number at most this far from it is a word with no question of its own. |
| `width rank` | 60 | w for 2^w bytes. |
| `divided` | 66 | The quotient (True) or the remainder (False) of a divisor that is neither 0 nor -1. |
| `uleb` | 73 | An unsigned number in LEB128. |
| `sleb` | 80 | A signed number in LEB128: seven bits at a time, until what is left is all sign. The low seven bits are taken away before the division, so it is exact for a negative number too. |

## `lib/common/keyset.ridgun` (315 lines)

A set of numbered things in which what two sets share is met once and passed over: what a walk that keeps one set for each point it comes to needs, when most sets hold nearly the same. Each key has a mark, of which the least stays where two meet, and a weight, summed over the set.   - The tree is parted by the bits of the keys, the highest bit in which they differ first. So its shape hangs on the keys alone, and not     on the order they came in: the parts two sets share stand at the same place in both.   - Each part has a number of its own, given when it is made, from a count the caller carries: a set is changed by making parts, and two     parts of one number are one part. To join two sets, or to take one from another, stops there.   - What changes nothing gives back the set it was given: two sets joined make a part only where neither of them holds what comes out; and where both do,     the older one stays. So two sets made one from another, or both from a third, are joined, or taken one from another, in what was put in them and taken out since, times the bits of a key at most, whatever they hold. The numbers are for that cost and for nothing else: with every number different the same keys, marks and weights come out. A key is 0 or more. No key; one, with the number of the part, the key, its mark and its weight; or those that differ first in one bit, with the number of the part, what all have over that bit, the bit, the weight of all, and those that have it 0 and 1. ── What a set says ──

| Function or type | Line | What it does |
|---|---|---|
| `KeySet` | 27 | No key; one, with the number of the part, the key, its mark and its weight; or those that differ first in one bit, with the number of the part, what all have over that bit, the bit, the weight of all, and those that have it 0 and 1. |
| `key set holds` | 32 | Whether a key is in the set, with a mark of which `asked` holds. |
| `key set has` | 39 | — |
| `key set weight` | 42 | — |
| `keys listed` | 48 | The keys of a set, the least first, before those of `more`. |
| `one part` | 54 | Whether two sets are one part: then they hold the same. Two that are not may hold the same too. |
| `key set put` | 64 | With a key: one that is there with the same mark or a lesser one changes nothing. |
| `key set without` | 79 | Without a key. |
| `key set cut` | 91 | Without the keys from a to b. |
| `HeldBy` | 102 | Who holds what two sets joined come to: both of them, the first, the second, or neither. |
| `Joined` | 105 | What two sets joined come to, which is one of them where that one holds it. |
| `key set joined` | 108 | The keys of both, each with the lesser of its marks. |
| `sets joined` | 113 | — |
| `parts joined` | 118 | — |
| `key joined` | 151 | A set with one key more, by the set it was. |
| `joined turned` | 157 | The same, with the second of the two said first. |
| `sides joined` | 164 | The part over what the two sides of a and b come to: a or b where it holds both sides, and one made where neither does. |
| `older set` | 172 | Of two sets that hold the same, the one made first. |
| `sets parted` | 181 | What a has and b has not, from the greatest keys to the least: `gone` is given each part of a of which b has no key, whole, and `stays` is told that b has some between two of them. A part both have is met once. |
| `parts parted` | 186 | — |
| `key set less` | 204 | The keys of a that b has not, the least first. |
| `key set left` | 208 | The parts of a of which b has no key, each whole, the least first. |
| `key runs less` | 212 | The runs of the keys of a that b has not, the least first: each from its least to its greatest, with no key of b between. |
| `run grown` | 216 | The runs with one part more, under all of them: `open` where nothing stays between it and the last. |
| `key ends` | 223 | The least and the greatest key of a set; none of one that has none. |
| `key set sides` | 232 | The keys of a set by one bit over which none has another: those without it, and those with it. |
| `keys counted` | 242 | In how many of some parts each key is, each part counted as many times as it is there. A part is made after its sides, so what was counted of it is handed to them when no other over it is left: the cost is that of the parts made, and not of the keys they hold. |
| `part reached` | 250 | The parts under one, by their numbers, with itself. |
| `part timed` | 257 | — |
| `part counted` | 263 | What was counted of a part handed to its sides; that of a key is its own. |
| `bits over` | 274 | A number without the bit given and those under it. |
| `top bit` | 278 | The highest bit of a number above 0. |
| `keys apart` | 289 | Two sets of which no key of one is among those the other could hold, by what each has over its bit, or by its key. |
| `part made` | 295 | — |
| `is over` | 299 | Whether a set is the part over these two. |
| `part over` | 305 | The part over two sets: the one that was there, if they are its own. |
| `part left` | 311 | The same where a key was taken out, so one of the two may hold nothing: then the other is all there is. |
