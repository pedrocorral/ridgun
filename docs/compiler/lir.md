# back/lir/lir.ridgun and back/lir/compose.ridgun: function reference

Source: `src/main/ridgun/lib/back/lir/lir.ridgun` (module `lir`) and `src/main/ridgun/lib/back/lir/compose.ridgun` (module `compose`), stage 9 of 08 step 4, written on os2/warp (ASSUMPTIONS A123). L is the language of machine words of 03 §8: a function has its parameters (its first slots), its slots, the slots that always hold the address of a block, and its statements; control is structured (`Block`, `Repeat`, `If`, `Leave`, `Again`), so no back end rebuilds structure from jumps. One statement is one operation; the runtime is called by the number of its entry in `back/runtime/entries`. `compose` gathers once what layout reads beside M (each constructor's name, place, parts and word; the table of entries), and gives the printer and the verifier to the dump of stage 9.

## Why
07 and 14 §5: layout is the one place that knows how values lie in memory (`common/repr`); after it, no stage knows a type, a constructor or a built-in name. The verifier of L checks the three rules of 07: every `Leave` and `Again` names a label around it; every slot is set before it is read on every path (the slots set on both arms of an `If`; a path that ended adds nothing; the ways out of a block are its `Leave`s and its end); every entry is given the operands of its row. The kinds of slots (`lfn_ptrs`) are not in 03 §8 but 07 and 16 R14 read them (ASSUMPTIONS A140). Not chosen: a flat list with labels (each back end would rebuild the structure), a type per slot (L knows no type; only `read once` needs to know which slots hold addresses).

## Measured
`tests/runtime/run-lir.sh` (TS-COMP-071): every case of `tests/cases` that builds goes through the verifier of L with no fault; a program of 1 000 to 4 000 functions grows as n.

| Function | File | Line | What it does |
|---|---|---|---|
| `LinkName` | lir.ridgun | 29 | The name of code or data in the output file, made into text at stage 10 (`link name`): a function of M, the second entry of a function reached through a function value (16 R8: it reads what the value took from around it from the value and calls the first), loop k of a function taken out into a function of its own (stage 10, for the versions of a loop), entry k of the pool, or a word layout could not lay (a constant the pool lacks, a place with no slot), with what it is: an internal error the verifier of L says at its place. |
| `LOperand` | lir.ridgun | 32 | An operand of one operation: a slot of the frame, a whole word, or the address of code or data. |
| `LAddr` | lir.ridgun | 35 | A word in memory: an operand that holds an address, and a number of bytes after it. |
| `Hold` | lir.ridgun | 40 | Whether a word read cannot change while the value it lies in lives (16 R9: a header, a length, a part that is not `mut`), and where it lies (`Lying`: in every value the address can hold, or only where a test chose its constructor), or may change. `read once` reads where it lies (A140). |
| `WordOp` | lir.ridgun | 46 | The operations on words: 64 bits, two's complement, wrapping; a shift takes the low six bits of its count. `Quot` and `Rem`: the quotient and the remainder of a division cut toward zero, of a divisor that is neither 0 nor -1 (the expansion of `/` and `%`, back/lir/expansion, tests both first, so no generator meets them). |
| `CondOp` | lir.ridgun | 49 | The comparisons of two words: signed, and `IsBelow` unsigned. |
| `LExpr` | lir.ridgun | 57 | What a `Set` gives its slot: an operand, an operation, a word read, a comparison (1 or 0), an element of a tensor read, an operation of the table of scalar operations at an element kind. An element is a word: a whole number of the kind extended to 64 bits (with zeros, or with its sign when the kind has one), the bits of a `Real`. `Scalar` reads its operands as elements of the kind and gives one (a comparison 1 or 0); a unary operation reads its first. A generator writes the rows its table has (common/target, `scalar rows`); back/lir/expansion writes the others as words first. |
| `LCond` | lir.ridgun | 60 | What an `If` tests: a comparison of two words. |
| `LLabel` | lir.ridgun | 63 | A label: a number, unique in its function. |
| `LStmt` | lir.ridgun | 68 | A statement. `StoreElem`: the element given written at the address, in the bytes of its kind. `Fault`: M that stage 9 cannot lay out, said there; the verifier of L gives it as an internal error of the stage, so no generator is given one. |
| `LFn` | lir.ridgun | 75 | A function: its name, how many parameters it takes (in its first slots), how many slots its frame has, and its statements. A function of L: its name, its parameters (the first slots), its slots, the slots that always hold the address of a block (07 calls them of kind `Ptr`: `read once` moves only loads from them; ASSUMPTIONS A140), its statements. |
| `PoolItem` | lir.ridgun | 80 | An entry of the pool of constants: the bytes of a text, a real, an `Int` outside the 63 bits of a word (a number block), or a value of a constructor with no part, which is a block never let go (its header and the entry of the text of its name). |
| `Words` | lir.ridgun | 83 | What stage 9 gives (14 §2): the functions and the pool. |
| `l kids` | lir.ridgun | 87 | ── The walk of L ── The lists of statements directly inside a statement. |
| `l sites` | lir.ridgun | 107 | What `pick` gives for every statement of a list and of the lists inside it. |
| `stmt slots` | lir.ridgun | 111 | The slots a statement reads or sets itself (not those of the statements inside it). |
| `expr slots` | lir.ridgun | 130 | — |
| `addr slots` | lir.ridgun | 139 | — |
| `operand slots` | lir.ridgun | 142 | — |
| `result slots` | lir.ridgun | 148 | — |
| `stmt moved` | lir.ridgun | 155 | A statement with every slot it reads or sets, and those of the statements inside it, moved by `by`. |
| `expr moved` | lir.ridgun | 174 | — |
| `addr moved` | lir.ridgun | 183 | — |
| `operand moved` | lir.ridgun | 186 | — |
| `result moved` | lir.ridgun | 192 | — |
| `printed l` | lir.ridgun | 198 | ── The printer ── |
| `ptrs text` | lir.ridgun | 201 | — |
| `ptr slot` | lir.ridgun | 206 | — |
| `l named` | lir.ridgun | 211 | A function with every link name it holds given by a map: its own, those it calls and jumps to, and the addresses its operands take. |
| `stmt named` | lir.ridgun | 214 | A statement with its link names given by the map. |
| `expr named` | lir.ridgun | 233 | An expression with its link names given by the map. |
| `cond named` | lir.ridgun | 242 | A condition with its link names given by the map. |
| `addr named` | lir.ridgun | 245 | An address with its link names given by the map. |
| `operand named` | lir.ridgun | 248 | An operand with its link name given by the map. |
| `link text` | lir.ridgun | 254 | — |
| `stmts text` | lir.ridgun | 262 | — |
| `stmt text` | lir.ridgun | 265 | — |
| `result text` | lir.ridgun | 284 | — |
| `label word` | lir.ridgun | 288 | — |
| `operands text` | lir.ridgun | 291 | — |
| `operand text` | lir.ridgun | 294 | — |
| `addr text` | lir.ridgun | 300 | — |
| `expr text` | lir.ridgun | 303 | — |
| `cond text` | lir.ridgun | 314 | — |
| `word op text` | lir.ridgun | 317 | — |
| `cond op text` | lir.ridgun | 356 | — |
| `pool text` | lir.ridgun | 366 | — |
| `LSeen` | lir.ridgun | 381 | ── The verifier of L (07) ── Every `Leave` names a `Block`, and every `Again` a `Repeat`, around it; every slot is below the size of the frame and is set before it is read on every path; every call of the runtime has the operands its row takes. What a path holds is the set of slots set on it; an `If` goes on with the slots both arms set, a `Block` with those of every way out of it, a `Repeat` with those its body sets when it ends. A path that ends (`Return`, `TailTo`, `Trap`, `Leave`, `Again`) holds every slot. |
| `LScope` | lir.ridgun | 383 | — |
| `verify l` | lir.ridgun | 385 | — |
| `stmts seen` | lir.ridgun | 401 | — |
| `stmt seen` | lir.ridgun | 404 | — |
| `block seen` | lir.ridgun | 426 | — |
| `falls out` | lir.ridgun | 434 | A path that reaches the end of a block goes on after it. |
| `leave noted` | lir.ridgun | 439 | — |
| `named in` | lir.ridgun | 444 | — |
| `path ended` | lir.ridgun | 449 | — |
| `arms met` | lir.ridgun | 454 | The slots set on both arms; an arm that ended adds nothing. The second arm started from what the first found, so it holds the faults and the ways out of both. |
| `sets met` | lir.ridgun | 470 | — |
| `both set` | lir.ridgun | 474 | — |
| `set key` | lir.ridgun | 477 | — |
| `operands read` | lir.ridgun | 480 | — |
| `operand read` | lir.ridgun | 483 | — |
| `slot given` | lir.ridgun | 493 | — |
| `result given` | lir.ridgun | 499 | — |
| `rt count` | lir.ridgun | 503 | — |
| `entry miscalled` | lir.ridgun | 509 | The fault of a call of an entry with operands its row does not take, or of an entry the table lacks (`lc_operands` gives `Nothing`). |
| `expr reads` | lir.ridgun | 514 | — |
| `cond reads` | lir.ridgun | 523 | — |
| `addr base` | lir.ridgun | 526 | — |
| `slots renamed` | lir.ridgun | 531 | ── Slots renamed ── The statements with every slot sent through `to`: those they set and those they read. |
| `stmt renamed` | lir.ridgun | 534 | — |
| `expr renamed` | lir.ridgun | 553 | — |
| `cond renamed` | lir.ridgun | 562 | — |
| `addr renamed` | lir.ridgun | 565 | — |
| `operand renamed` | lir.ridgun | 568 | — |
| `result renamed` | lir.ridgun | 574 | — |
| `laid out` | compose.ridgun | 29 | The words of the program: L for each function and the pool. |
| `ctor facts` | compose.ridgun | 39 | What layout reads of each constructor: the text of its name, its number in the program, its parts, the word of a constructor of a primitive type, and whether its type is mutable. The constructors are numbered in the order of their types, by the number of each type, and in each type in the order they are declared: a value of a constructor is told from the values of every other type (a value of a member of a union is the value itself, ADR-0039), the constructors of one type keep their order, and the types every program has, numbered first, number theirs alike in every program, as the runtime reads them (`values ir`). |
| `ctors numbered` | compose.ridgun | 45 | — |
| `ctor numbered` | compose.ridgun | 48 | — |
| `numbers of` | compose.ridgun | 51 | — |
| `ctor fact` | compose.ridgun | 54 | — |
| `truth word` | compose.ridgun | 59 | — |
| `laid faults` | compose.ridgun | 73 | What the verifier of L finds in every function. |
| `laid text` | compose.ridgun | 79 | The text of L: every function, then the pool, an entry a line. |
| `names linked` | compose.ridgun | 92 | Every name of L given the number of what it names, between stage 9 and stage 10 (ADR-0015 rule 2): a symbol the hash of its module and words, an entry of the pool the hash of its content, so a part changes only when its own code does. |
| `link renamed` | compose.ridgun | 98 | A link name with its symbols and its entry of the pool given their link numbers. |
| `mname renamed` | compose.ridgun | 106 | A name of M with each symbol it holds given its link number. |
| `pool renamed` | compose.ridgun | 117 | An entry of the pool with the entry of its name given its link number. |
| `link sym` | compose.ridgun | 126 | The number of a symbol in its link name: the hash of the words of its module and its own. |
| `sym link text` | compose.ridgun | 129 | The words of the module of a symbol and its own, the text its link number is the hash of. |
| `decl words text` | compose.ridgun | 147 | The words of a declaration as text. |
| `written key` | compose.ridgun | 136 | What tells apart two declarations of one module and words: the name of a row of the registry. |
| `pool content` | compose.ridgun | 154 | What an entry of the pool holds, whole: its kind and every byte or word; a constructor its header and the number of the entry of its name. |
| `pool numbers` | compose.ridgun | 162 | Each entry of the pool, by its place, with its link number. |
| `pool number` | compose.ridgun | 166 | The number of an entry of the pool in its link name: the hash of its content. |
| `hash kept` | compose.ridgun | 170 | A hash kept to the words a tagged Int holds and to no sign. |
| `link faults` | compose.ridgun | 175 | Two functions, or two entries of the pool, whose link numbers meet: an internal error, never one symbol for two things. |
| `met` | compose.ridgun | 187 | What a link number names, kept the first time; a second thing of the same number is a fault. |
| `values ir` | compose.ridgun | 198 | LLVM IR, one function for each number the runtime reads, and for each constructor of the program its header and the text of its name, a block of the pool. The runtime's `core/repr.ll` is this text for a program with no declaration of its own: the constructors of the types every program has. A member of a union is no constructor of a block: its value is the value it holds (ADR-0039). |
| `variant syms` | compose.ridgun | 206 | The constructors of a type in order. |
| `numbers of values` | compose.ridgun | 209 | The numbers of the laying out of values that the runtime reads, each with its name. |
| `number line` | compose.ridgun | 212 | One number as a constant of the IR. |
| `ctor lines` | compose.ridgun | 216 | A constructor of a primitive type is a word, and has no block. |
| `alone lines` | compose.ridgun | 244 | A constructor with no part is one block of the pool, the same for every value of it. |
| `l faults` | lir.ridgun | 393 | The faults of a function of L, each an internal error of stage 9 at the place of the declaration its function comes from; a function named as data of the pool is itself the fault. |

## Elements and scalar operations in L (06, loops)

**Why.** A loop reads and writes elements of their width (`LoadElem`, `StoreElem`: a word holding the integer of the kind widened by its sign, or the bits of a Real) and computes with a row of the table of scalar operations at a kind (`Scalar`), so a generator that has the instruction writes it and one that has not takes the shared expansion. `Quot` and `Rem` are the division cut toward zero of the machine; the expansion guards a divisor of 0 and of -1, so the meaning of the table holds on every target. Not chosen: an operation per kind (L would grow with the kinds), a call of the runtime per element (a call where one instruction does).

| Function or type | File | Line | What it does |
|---|---|---|---|
| `scalar op text` | lir.ridgun | 331 | — |
