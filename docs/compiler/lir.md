# back/lir/lir.ridgun and back/lir/compose.ridgun: function reference

Source: `src/main/ridgun/lib/back/lir/lir.ridgun` (module `lir`) and `src/main/ridgun/lib/back/lir/compose.ridgun` (module `compose`), stage 9 of 08 step 4, written on os2/warp (ASSUMPTIONS A123). L is the language of machine words of 03 §8: a function has its parameters (its first slots), its slots, the slots that always hold the address of a block, and its statements; control is structured (`Block`, `Repeat`, `If`, `Leave`, `Again`), so no back end rebuilds structure from jumps. One statement is one operation; the runtime is called by the number of its entry in `back/runtime/entries`. `compose` gathers once what layout reads beside M (each constructor's name, place, parts and word; the table of entries), and gives the printer and the verifier to the dump of stage 9.

## Why
07 and 14 §5: layout is the one place that knows how values lie in memory (`common/repr`); after it, no stage knows a type, a constructor or a built-in name. The verifier of L checks the three rules of 07: every `Leave` and `Again` names a label around it; every slot is set before it is read on every path (the slots set on both arms of an `If`; a path that ended adds nothing; the ways out of a block are its `Leave`s and its end); every entry is given the operands of its row. The kinds of slots (`lfn_ptrs`) are not in 03 §8 but 07 and 16 R14 read them (ASSUMPTIONS A140). Not chosen: a flat list with labels (each back end would rebuild the structure), a type per slot (L knows no type; only `read once` needs to know which slots hold addresses).

## Measured
`tests/runtime/run-lir.sh` (TS-COMP-071): every case of `tests/cases` that builds goes through the verifier of L with no fault; a program of 1 000 to 4 000 functions grows as n.

| Function | File | Line | What it does |
|---|---|---|---|
| `LinkName` | lir.ridgun | 25 | The name of code or data in the output file, made into text at stage 10 (`link name`): a function of M, the second entry of a function reached through a function value (16 R8: it reads what the value took from around it from the value and calls the first), or entry k of the pool. |
| `LOperand` | lir.ridgun | 28 | An operand of one operation: a slot of the frame, a whole word, or the address of code or data. |
| `LAddr` | lir.ridgun | 31 | A word in memory: an operand that holds an address, and a number of bytes after it. |
| `Hold` | lir.ridgun | 35 | Whether a word read cannot change while the value it lies in lives (16 R9: a header, a length, a part that is not `mut`), or may. |
| `WordOp` | lir.ridgun | 39 | The operations on words: 64 bits, two's complement, wrapping; a shift takes the low six bits of its count. |
| `CondOp` | lir.ridgun | 42 | The comparisons of two words: signed, and `IsBelow` unsigned. |
| `LExpr` | lir.ridgun | 45 | What a `Set` gives its slot: an operand, an operation, a word read, a comparison (1 or 0). |
| `LCond` | lir.ridgun | 48 | What an `If` tests: a comparison of two words. |
| `LLabel` | lir.ridgun | 51 | A label: a number, unique in its function. |
| `LStmt` | lir.ridgun | 53 | — |
| `LFn` | lir.ridgun | 60 | A function: its name, how many parameters it takes (in its first slots), how many slots its frame has, and its statements. A function of L: its name, its parameters (the first slots), its slots, the slots that always hold the address of a block (07 calls them of kind `Ptr`: `read once` moves only loads from them; ASSUMPTIONS A140), its statements. |
| `PoolItem` | lir.ridgun | 65 | An entry of the pool of constants: the bytes of a text, a real, an `Int` outside the 63 bits of a word (a number block), or a value of a constructor with no part, which is a block never let go (its header and the entry of the text of its name). |
| `Words` | lir.ridgun | 68 | What stage 9 gives (14 §2): the functions and the pool. |
| `l kids` | lir.ridgun | 72 | ── The walk of L ── The lists of statements directly inside a statement. |
| `l sites` | lir.ridgun | 80 | What `pick` gives for every statement of a list and of the lists inside it. |
| `printed l` | lir.ridgun | 84 | ── The printer ── |
| `ptrs text` | lir.ridgun | 87 | — |
| `ptr slot` | lir.ridgun | 92 | — |
| `link text` | lir.ridgun | 95 | — |
| `stmts text` | lir.ridgun | 101 | — |
| `stmt text` | lir.ridgun | 104 | — |
| `result text` | lir.ridgun | 120 | — |
| `label word` | lir.ridgun | 124 | — |
| `operands text` | lir.ridgun | 127 | — |
| `operand text` | lir.ridgun | 130 | — |
| `addr text` | lir.ridgun | 136 | — |
| `expr text` | lir.ridgun | 139 | — |
| `cond text` | lir.ridgun | 147 | — |
| `word op text` | lir.ridgun | 150 | — |
| `cond op text` | lir.ridgun | 162 | — |
| `pool text` | lir.ridgun | 172 | — |
| `LSeen` | lir.ridgun | 185 | ── The verifier of L (07) ── Every `Leave` names a `Block`, and every `Again` a `Repeat`, around it; every slot is below the size of the frame and is set before it is read on every path; every call of the runtime has the operands its row takes. What a path holds is the set of slots set on it; an `If` goes on with the slots both arms set, a `Block` with those of every way out of it, a `Repeat` with those its body sets when it ends. A path that ends (`Return`, `TailTo`, `Trap`, `Leave`, `Again`) holds every slot. |
| `LScope` | lir.ridgun | 187 | — |
| `verify l` | lir.ridgun | 189 | — |
| `stmts seen` | lir.ridgun | 195 | — |
| `stmt seen` | lir.ridgun | 198 | — |
| `block seen` | lir.ridgun | 217 | — |
| `falls out` | lir.ridgun | 224 | A path that reaches the end of a block goes on after it. |
| `leave noted` | lir.ridgun | 229 | — |
| `named in` | lir.ridgun | 234 | — |
| `path ended` | lir.ridgun | 239 | — |
| `arms met` | lir.ridgun | 244 | The slots set on both arms; an arm that ended adds nothing. The second arm started from what the first found, so it holds the faults and the ways out of both. |
| `sets met` | lir.ridgun | 250 | — |
| `both set` | lir.ridgun | 254 | — |
| `set key` | lir.ridgun | 257 | — |
| `operands read` | lir.ridgun | 260 | — |
| `operand read` | lir.ridgun | 263 | — |
| `slot given` | lir.ridgun | 271 | — |
| `result given` | lir.ridgun | 276 | — |
| `rt count` | lir.ridgun | 280 | — |
| `expr reads` | lir.ridgun | 285 | — |
| `cond reads` | lir.ridgun | 292 | — |
| `addr base` | lir.ridgun | 295 | — |
| `slots renamed` | lir.ridgun | 300 | ── Slots renamed ── The statements with every slot sent through `to`: those they set and those they read. |
| `stmt renamed` | lir.ridgun | 303 | — |
| `expr renamed` | lir.ridgun | 319 | — |
| `cond renamed` | lir.ridgun | 326 | — |
| `addr renamed` | lir.ridgun | 329 | — |
| `operand renamed` | lir.ridgun | 332 | — |
| `result renamed` | lir.ridgun | 338 | — |
| `laid out` | compose.ridgun | 29 | The words of the program: L for each function and the pool. |
| `ctor facts` | compose.ridgun | 34 | What layout reads of each constructor: the text of its name, its place among the variants of its type in the order they are declared, its parts, and the word of a constructor of a primitive type. |
| `ctor places` | compose.ridgun | 39 | — |
| `ctor fact` | compose.ridgun | 44 | — |
| `truth word` | compose.ridgun | 49 | — |
| `laid faults` | compose.ridgun | 57 | What the verifier of L finds in every function. |
| `laid text` | compose.ridgun | 63 | The text of L: every function, then the pool, an entry a line. |
