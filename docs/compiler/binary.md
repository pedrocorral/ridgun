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
