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
| `LExpr` | lir.ridgun | 65 | What a `Set` gives its slot: an operand, an operation, a word read, a comparison (1 or 0), an element of a tensor read, an operation of the table of scalar operations at an element kind. An element is a word: a whole number of the kind extended to 64 bits (with zeros, or with its sign when the kind has one), the bits of a `Real`. `Scalar` reads its operands as elements of the kind and gives one (a comparison 1 or 0); a unary operation reads its first. A generator writes the rows its table has (common/target, `scalar rows`); back/lir/expansion writes the others as words first. |
| `worded` | lir.ridgun | 72 | An operation on two words, as every stage that writes L makes it (layout, expansion): its value when both words are known, else the operation. Why here and not in each generator: the rule is one, and a generator then never meets two known words (the native one wrote `sub 3 1`, two instructions for a constant). Why not a pass over L: the operation would be made and then found again; made once, it is right when made. |
| `word value` | lir.ridgun | 78 | The value of an operation on two known words, as the machine computes it: an `Int` of Ridgun is the same word (64 bits that wrap, `/` and `%` cut toward zero, `shl` and `shr` count modulo 64). A quotient or a remainder by 0 or -1 has none (no generator meets one): `Nothing`. |
| `signed shift` | lir.ridgun | 94 | A shift to the right that copies the sign: of a negative word, the complement of the shift of its complement, `0 - (((0 - a) - 1) shr k + 1)`. |
| `divided` | lir.ridgun | 100 | The quotient or the remainder of a divisor that is neither 0 nor -1; the division is made only after that test. |
| `LCond` | lir.ridgun | 107 | What an `If` tests: a comparison of two words. |
| `LLabel` | lir.ridgun | 110 | A label: a number, unique in its function. |
| `LStmt` | lir.ridgun | 116 | A statement. `StoreElem`: the element given written at the address, in the bytes of its kind. `Fault`: M that stage 9 cannot lay out, said there; the verifier of L gives it as an internal error of the stage, so no generator is given one. |
| `LFn` | lir.ridgun | 124 | A function: its name, how many parameters it takes (in its first slots), how many slots its frame has, and its statements. A function of L: its name, its parameters (the first slots), its slots, the slots that always hold the address of a block (07 calls them of kind `Ptr`: `read once` moves only loads from them; ASSUMPTIONS A140), its statements. |
| `PoolItem` | lir.ridgun | 129 | An entry of the pool of constants: the bytes of a text, a real, an `Int` outside the 63 bits of a word (a number block), or a value of a constructor with no part, which is a block never let go (its header and the entry of the text of its name). |
| `Words` | lir.ridgun | 132 | What stage 9 gives (14 §2): the functions and the pool. |
| `l kids` | lir.ridgun | 136 | ── The walk of L ── The lists of statements directly inside a statement. |
| `l sites` | lir.ridgun | 157 | What `pick` gives for every statement of a list and of the lists inside it. |
| `stmt slots` | lir.ridgun | 161 | The slots a statement reads or sets itself (not those of the statements inside it). |
| `expr slots` | lir.ridgun | 181 | — |
| `addr slots` | lir.ridgun | 192 | — |
| `operand slots` | lir.ridgun | 195 | — |
| `result slots` | lir.ridgun | 201 | — |
| `stmt moved` | lir.ridgun | 208 | A statement with every slot it reads or sets, and those of the statements inside it, moved by `by`. |
| `expr moved` | lir.ridgun | 228 | — |
| `addr moved` | lir.ridgun | 239 | — |
| `operand moved` | lir.ridgun | 242 | — |
| `result moved` | lir.ridgun | 248 | — |
| `printed l` | lir.ridgun | 254 | ── The printer ── |
| `ptrs text` | lir.ridgun | 257 | — |
| `ptr slot` | lir.ridgun | 262 | — |
| `lanes slots text` | lir.ridgun | 265 | — |
| `lane slot text` | lir.ridgun | 270 | — |
| `l named` | lir.ridgun | 275 | A function with every link name it holds given by a map: its own, those it calls and jumps to, and the addresses its operands take. |
| `stmt named` | lir.ridgun | 278 | A statement with its link names given by the map. |
| `expr named` | lir.ridgun | 298 | An expression with its link names given by the map. |
| `cond named` | lir.ridgun | 309 | A condition with its link names given by the map. |
| `addr named` | lir.ridgun | 312 | An address with its link names given by the map. |
| `operand named` | lir.ridgun | 315 | An operand with its link name given by the map. |
| `link text` | lir.ridgun | 321 | — |
| `stmts text` | lir.ridgun | 329 | — |
| `stmt text` | lir.ridgun | 332 | — |
| `result text` | lir.ridgun | 352 | — |
| `label word` | lir.ridgun | 356 | — |
| `operands text` | lir.ridgun | 359 | — |
| `operand text` | lir.ridgun | 362 | — |
| `addr text` | lir.ridgun | 368 | — |
| `expr text` | lir.ridgun | 371 | — |
| `cond text` | lir.ridgun | 384 | — |
| `word op text` | lir.ridgun | 387 | — |
| `cond op text` | lir.ridgun | 426 | — |
| `pool text` | lir.ridgun | 436 | — |
| `LSeen` | lir.ridgun | 451 | ── The verifier of L (07) ── Every label is bound by one statement of its function (`ls_labels`); every `Leave` names a `Block`, and every `Again` a `Repeat`, around it; every slot is below the size of the frame and is set before it is read on every path; every call of the runtime has the operands its row takes. What a path holds is the set of slots set on it; an `If` goes on with the slots both arms set, a `Block` with those of every way out of it, a `Repeat` with those its body sets when it ends. A path that ends (`Return`, `TailTo`, `Trap`, `Leave`, `Again`) holds every slot. |
| `LScope` | lir.ridgun | 453 | — |
| `verify l` | lir.ridgun | 455 | — |
| `stmts seen` | lir.ridgun | 471 | — |
| `stmt seen` | lir.ridgun | 474 | — |
| `block seen` | lir.ridgun | 497 | — |
| `falls out` | lir.ridgun | 505 | A path that reaches the end of a block goes on after it. |
| `leave noted` | lir.ridgun | 510 | — |
| `named in` | lir.ridgun | 515 | — |
| `path ended` | lir.ridgun | 520 | — |
| `label bound` | lir.ridgun | 534 | Label l bound by a statement: a fault when another statement of the function bound it before. |
| `arms met` | lir.ridgun | 525 | The slots set on both arms; an arm that ended adds nothing. The second arm started from what the first found, so it holds the faults and the ways out of both. |
| `sets met` | lir.ridgun | 541 | — |
| `both set` | lir.ridgun | 545 | — |
| `set key` | lir.ridgun | 548 | — |
| `operands read` | lir.ridgun | 551 | — |
| `operand read` | lir.ridgun | 554 | — |
| `slot given` | lir.ridgun | 564 | — |
| `result given` | lir.ridgun | 570 | — |
| `rt count` | lir.ridgun | 574 | — |
| `entry miscalled` | lir.ridgun | 580 | The fault of a call of an entry with operands its row does not take, or of an entry the table lacks (`lc_operands` gives `Nothing`). |
| `expr reads` | lir.ridgun | 585 | — |
| `lanes set` | lir.ridgun | 600 | The form of lanes (ASSUMPTIONS A186): an operation on lanes sets a slot that holds lanes; any other value sets a slot that holds none, but a slot of lanes copied into one of the same lanes; the operands an operation reads as groups are slots that hold lanes, the lanes stored are a slot that holds them. |
| `lanes form read` | lir.ridgun | 616 | — |
| `lane operand read` | lir.ridgun | 619 | — |
| `cond reads` | lir.ridgun | 624 | — |
| `addr base` | lir.ridgun | 627 | — |
| `slots renamed` | lir.ridgun | 632 | ── Slots renamed ── The statements with every slot sent through `to`: those they set and those they read. |
| `stmt renamed` | lir.ridgun | 635 | — |
| `expr renamed` | lir.ridgun | 655 | — |
| `cond renamed` | lir.ridgun | 666 | — |
| `addr renamed` | lir.ridgun | 669 | — |
| `operand renamed` | lir.ridgun | 672 | — |
| `result renamed` | lir.ridgun | 678 | — |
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
| `link renamed` | compose.ridgun | 99 | A link name with its symbols and its entry of the pool given their link numbers. |
| `mname renamed` | compose.ridgun | 107 | A name of M with each symbol it holds given its link number. |
| `pool renamed` | compose.ridgun | 118 | An entry of the pool with the entry of its name given its link number. |
| `renumbered entry` | compose.ridgun | 128 | The link number of an entry of the pool. Stage 9 pools every entry read before what reads it; one not pooled keeps its place for a number, which names no symbol of the object, so the link refuses the program (law 5). Why not a default of 0 or `-1`: a number that names some entry, or a sentinel (01 §9). |
| `link sym` | compose.ridgun | 135 | The number of a symbol in its link name: the hash of the key of its module, its own words, and the name of its row of the registry. |
| `sym link text` | compose.ridgun | 142 | The text a link number is the hash of: the key of the module of the symbol (stage 3b, `module key`), its words, the name of its row. A module is one by its key, not by its words: two files of one stem in two folders are two modules of the same words (A45), and with the words two of their functions had one link name (FINDINGS E477). Why the key and not the path of the file: the key is the one home of what makes a module one, and it is what every other stage reads. |
| `key text of` | compose.ridgun | 150 | The key of a module in a link text; a module with no key is said by its number behind `?`, as a symbol with no declaration is, a text no key spells, so two such symbols of one word meet in `link faults` and are refused. Why not `""`: two modules with no key would read as one module. |
| `module keys` | compose.ridgun | 156 | The key of each module of the rows, by its number, made once for the program from `rows_keys`. |
| `module key put` | compose.ridgun | 159 | One row of the keys: kept when it is the key of a module. |
| `written key` | compose.ridgun | 166 | What tells apart two declarations of one module and words: the name of a row of the registry. |
| `pool content` | compose.ridgun | 179 | What an entry of the pool holds, whole: its kind and every byte or word; a constructor its header and the number of the entry of its name. |
| `pool numbers` | compose.ridgun | 187 | Each entry of the pool, by its place, with its link number. |
| `pool number` | compose.ridgun | 191 | The number of an entry of the pool in its link name: the hash of its content. |
| `hash kept` | compose.ridgun | 195 | A hash kept to the words a tagged Int holds and to no sign. |
| `link faults` | compose.ridgun | 200 | Two functions, or two entries of the pool, whose link numbers meet: an internal error, never one symbol for two things. |
| `met` | compose.ridgun | 213 | What a link number names, kept the first time; a second thing of the same number is a fault. |
| `values ir` | compose.ridgun | 224 | LLVM IR, one function for each number the runtime reads, and for each constructor of the program its header and the text of its name, a block of the pool. The runtime's `core/repr.ll` is this text for a program with no declaration of its own: the constructors of the types every program has. A member of a union is no constructor of a block: its value is the value it holds (ADR-0039). |
| `variant syms` | compose.ridgun | 232 | The constructors of a type in order. |
| `numbers of values` | compose.ridgun | 235 | The numbers of the laying out of values that the runtime reads, each with its name. |
| `number line` | compose.ridgun | 238 | One number as a constant of the IR. |
| `ctor lines` | compose.ridgun | 242 | A constructor of a primitive type is a word, and has no block. |
| `alone lines` | compose.ridgun | 270 | A constructor with no part is one block of the pool, the same for every value of it. |
| `l faults` | lir.ridgun | 463 | The faults of a function of L, each an internal error of stage 9 at the place of the declaration its function comes from; a function named as data of the pool is itself the fault. |

## Elements and scalar operations in L (06, loops)

**Why.** A loop reads and writes elements of their width (`LoadElem`, `StoreElem`: a word holding the integer of the kind widened by its sign, or the bits of a Real) and computes with a row of the table of scalar operations at a kind (`Scalar`), so a generator that has the instruction writes it and one that has not takes the shared expansion. `Quot` and `Rem` are the division cut toward zero of the machine; the expansion guards a divisor of 0 and of -1, so the meaning of the table holds on every target. Not chosen: an operation per kind (L would grow with the kinds), a call of the runtime per element (a call where one instruction does).

| Function or type | File | Line | What it does |
|---|---|---|---|
| `scalar op text` | lir.ridgun | 401 | — |

## Lanes in L (ASSUMPTIONS A186; FINDINGS E501)

**Why.** A group is a value of M of type `Lanes`; L keeps it as a slot of lanes (`lfn_lanes`: for each such slot its element and its number of lanes), an operation on lanes as an expression of its own (`OnLanes`), and lanes stored at an address as a statement (`StoreLanes`). The verifier of L checks the form (`lanes set`, `lanes form read`, `lane operand read`): an operation on lanes sets a slot of lanes; the operands of a pick, a conversion, a cut and the group of a look-up are slots of lanes; a copy between slots of lanes is between the same lanes; no word is put in a slot of lanes and no lanes in a slot of a word. It does not check the target: every target takes the form (back/lir/expansion writes it as words where the target holds lanes so). Not chosen: lanes as words already in L (the vectors of LLVM would be lost, and a group of 16 bytes would be 16 slots in every generator); lanes as blocks in memory (FINDINGS E501).

**Why the verifier refuses a label bound twice (FINDINGS E510).** A back end names a block by its label: LLVM refuses a module with two blocks of one name, and the encoder jumps to one of them, so code with a label bound twice builds wrong or not at all, far from its cause. The verifier walks every statement of a function once, both arms of every `If` included, so the set of labels bound so far (`ls_labels`) says it at stage 9, at the function that holds it, as law 5 asks. Not chosen: numbering labels again in each back end (a back end would hide the fault of the layout, and two of them would each need it).
