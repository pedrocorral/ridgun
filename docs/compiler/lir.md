# back/lir/lir.ridgun and back/lir/compose.ridgun: function reference

Source: `src/main/ridgun/lib/back/lir/lir.ridgun` (module `lir`) and `src/main/ridgun/lib/back/lir/compose.ridgun` (module `compose`), stage 9 of 08 step 4, written on os2/warp (ASSUMPTIONS A123). L is the language of machine words of 03 §8: a function has its parameters (its first slots), its slots, the slots that always hold the address of a block, and its statements; control is structured (`Block`, `Repeat`, `If`, `Leave`, `Again`), so no back end rebuilds structure from jumps. One statement is one operation; the runtime is called by the number of its entry in `back/runtime/entries`. `compose` gathers once what layout reads beside M (each constructor's name, place, parts and word; the table of entries), and gives the printer and the verifier to the dump of stage 9.

## Why
07 and 14 §5: layout is the one place that knows how values lie in memory (`common/repr`); after it, no stage knows a type, a constructor or a built-in name. The verifier of L checks the three rules of 07: every `Leave` and `Again` names a label around it; every slot is set before it is read on every path (the slots set on both arms of an `If`; a path that ended adds nothing; the ways out of a block are its `Leave`s and its end); every entry is given the operands of its row. The kinds of slots (`lfn_ptrs`) are not in 03 §8 but 07 and 16 R14 read them (ASSUMPTIONS A140). Not chosen: a flat list with labels (each back end would rebuild the structure), a type per slot (L knows no type; only `read once` needs to know which slots hold addresses).

## Measured
`tests/runtime/run-lir.sh` (TS-COMP-071): every case of `tests/cases` that builds goes through the verifier of L with no fault; a program of 1 000 to 4 000 functions grows as n.

| Function | File | Line | What it does |
|---|---|---|---|
| `LinkName` | lir.ridgun | 35 | The name of code or data in the output file, made into text at stage 10 (`link name`): a function of M, the second entry of a function reached through a function value that took k values (16 R8: it reads them from the value and calls the first, so a function has one for each k), loop k of a function taken out into a function of its own (stage 10, for the versions of a loop), entry k of the pool, or a word layout could not lay (a constant the pool lacks, a place with no slot), with what it is: an internal error the verifier of L says at its place. |
| `LOperand` | lir.ridgun | 38 | An operand of one operation: a slot of the frame, a whole word, or the address of code or data. |
| `LAddr` | lir.ridgun | 41 | A word in memory: an operand that holds an address, and a number of bytes after it. |
| `Hold` | lir.ridgun | 47 | Whether a word read cannot change while the value it lies in lives (16 R9: a header, a length, a part that is not `mut`), may change by what this thread does, or by what another does at any moment (`Shared`: 16 R15, never moved and never read fewer times than the program asks), and where it lies (`Lying`: in every value the address can hold, or only where a test chose its constructor). `read once` reads where it lies (A140). |
| `WordOp` | lir.ridgun | 53 | The operations on words: 64 bits, two's complement, wrapping; a shift takes the low six bits of its count. `Quot` and `Rem`: the quotient and the remainder of a division cut toward zero, of a divisor that is neither 0 nor -1 (the expansion of `/` and `%`, back/lir/expansion, tests both first, so no generator meets them). |
| `CondOp` | lir.ridgun | 56 | The comparisons of two words: signed, and `IsBelow` unsigned. |
| `Reach` | lir.ridgun | 82 | Which blocks an element read or written may be (16 R9): any block; the block loop k of the function makes, which nobody else holds (`fresh`); or any block but that one. The LLVM generator says it as scopes (`fn scopes`); the other generators read nothing of it. Not chosen: `noalias` on a parameter of the function of a loop (the function takes a block of words, not the tensors); a guess from the names of the tensors (law 5: from a fact of `repr` or of the entries and from nothing else). |
| `RealRow` | lir.ridgun | 85 | What two Reals can be asked (FR-COMP-031 point 3): `+ - * /` and the orders. |
| `real row` | lir.ridgun | 88 | The operation on Reals a row of the table of scalar operations is, when it is one. |
| `LExpr` | lir.ridgun | 108 | What a `Set` gives its slot: an operand, an operation, a word read, a comparison (1 or 0), an element of a tensor read (`LoadElem`: its kind, the address of the data, the index of the element past it in elements, and which blocks it may be, `Reach`), an operation of the table of scalar operations, the record, an operation on lanes (a row read, `LanesRead`: the address of the data and the number of its first element, so a row is a step of elements from one pointer as an element is, 16 R14). `FrameBlock` n: the address of a block of n words of the frame of the function, set once at its start. |
| `worded` | lir.ridgun | 115 | An operation on two words, as every stage that writes L makes it (layout, expansion): its value when both words are known, else the operation. Why here and not in each generator: the rule is one, and a generator then never meets two known words (the native one wrote `sub 3 1`, two instructions for a constant). Why not a pass over L: the operation would be made and then found again; made once, it is right when made. |
| `word value` | lir.ridgun | 121 | The value of an operation on two known words, as the machine computes it: an `Int` of Ridgun is the same word (64 bits that wrap, `/` and `%` cut toward zero, `shl` and `shr` count modulo 64). A quotient or a remainder by 0 or -1 has none (no generator meets one): `Nothing`. |
| `signed shift` | lir.ridgun | 137 | A shift to the right that copies the sign: of a negative word, the complement of the shift of its complement, `0 - (((0 - a) - 1) shr k + 1)`. |
| `divided` | lir.ridgun | 143 | The quotient or the remainder of a divisor that is neither 0 nor -1; the division is made only after that test. |
| `power place` | lir.ridgun | 150 | The place of the one bit of a number that is a power of two above 1; 0 for any other number. |
| `bits below` | lir.ridgun | 155 | The place of the highest bit of a number, counted from k. |
| `LCond` | lir.ridgun | 160 | What an `If` tests: a comparison of two words. |
| `LLabel` | lir.ridgun | 163 | A label: a number, unique in its function. |
| `LStmt` | lir.ridgun | 177 | A statement. `StoreElem`: the element given written at the index of elements past the address, in the bytes of its kind, with the blocks it may be (`Reach`). `Fault`: M that stage 9 cannot lay out, said there; the verifier refuses it. |
| `stand aside` | lir.ridgun | 180 | Whether statements run on few runs only: those of one `Aside`, or a stop. |
| `is aside` | lir.ridgun | 185 | Whether a statement runs on few runs only, by its form. |
| `FitOp` | lir.ridgun | 208 | What a `SetOr` makes of its two words. |
| `fit op` | lir.ridgun | 211 | The operation of 64 bits whose result is that of a `SetOr` when it fits. |
| `Home` | lir.ridgun | 220 | Where a slot lies while the function runs (07, the home of a slot): a register of the target, by its kind and its number there, or a word of the frame. `SavedIn`: a word of the frame that is the home of no value of the program: a call keeps in it what a register holds across it (back/lir/homes, `calls saved`). |
| `in frame` | lir.ridgun | 223 | Whether a home is a word of the frame. |
| `LFn` | lir.ridgun | 239 | A function: its name, how many parameters it takes (in its first slots), how many slots its frame has, and its statements. A function of L: its name, its parameters (the first slots), its slots, the slots of values on the heap (07 calls them of kind `Ptr`: an address of a block, or a word a tag tells apart; a slot of that kind shares only with another, back/lir/homes), the slots that hold the lanes of a group, each with the kind and the number of its lanes (ASSUMPTIONS A186), its statements, and the lanes it gives back when it gives back a group (an operation, ASSUMPTIONS A189: its parameters of lanes are among `lfn_lanes`), and the words of marks beside its code when it is the code of a function value (`KindsOf`; none for any other), and the home of each slot, which the last pass gives for the registers of a generator (back/lir/homes): none before it. |
| `PoolItem` | lir.ridgun | 246 | An entry of the pool of constants: the bytes of a text, a real, an `Int` outside the 63 bits of a word (a number block), the form of a constructor (the entry of the text of its name and its words of marks, common/repr), or a value that holds no part, which is a block never let go: of a constructor (its header and the entry of the form of its constructor), or of a function that takes nothing from around it (its header and the function, whose second entry is its code). |
| `pool words` | lir.ridgun | 250 | What an entry of the pool holds, whole, as a text: its kind and every byte or word, an entry it points at by its number. Two entries of one text are one entry. |
| `mname code` | lir.ridgun | 261 | A name of M as a code, one for each name: a letter for its constructor, its numbers each closed by a dot, then the codes of the names it holds. |
| `Words` | lir.ridgun | 287 | What stage 9 gives (14 §2): the functions and the pool. |
| `l kids` | lir.ridgun | 291 | ── The walk of L ── The lists of statements directly inside a statement. |
| `l map lists` | lir.ridgun | 315 | The statement with each list of statements directly inside it given to `f`: what a pass that rewrites some forms ends with. |
| `frame shared` | 340 | One block of the frame for every call of the function that hands words to an entry of the runtime, as large as the largest asks, set once at its start (03 §8): the words of a call are read before the next is laid, so no two calls hold it at once. |  |
| `frame words` | 348 | The words of the widest block of the frame a function sets; 0 for none. |  |
| `frame asked` | 351 | — |  |
| `frame named` | 357 | A statement, and those inside it, with the block of the frame read from slot b. |  |
| `l sites` | lir.ridgun | 363 | What `pick` gives for every statement of a list and of the lists inside it. |
| `faults told` | lir.ridgun | 367 | What is wrong with a function, as its statements say it: a generator writes none that holds such a statement. |
| `fault told` | lir.ridgun | 371 | What one statement says is wrong, when that is what it is. |
| `stmt slots` | lir.ridgun | 377 | The slots a statement reads or sets itself (not those of the statements inside it). |
| `expr slots` | lir.ridgun | 399 | — |
| `addr slots` | lir.ridgun | 413 | — |
| `operand slots` | lir.ridgun | 416 | — |
| `result slots` | lir.ridgun | 422 | — |
| `printed l` | lir.ridgun | 428 | ── The printer ── |
| `ptrs text` | lir.ridgun | 431 | — |
| `ptr slot` | lir.ridgun | 436 | — |
| `lanes slots text` | lir.ridgun | 439 | — |
| `lane slot text` | lir.ridgun | 444 | — |
| `gives text` | 448 | The lanes a function gives back, when it gives back a group (A189). |  |
| `l named` | lir.ridgun | 455 | A function with every link name it holds given by a map: its own, those it calls and jumps to, and the addresses its operands take. |
| `stmt named` | lir.ridgun | 458 | A statement with its link names given by the map. |
| `expr named` | lir.ridgun | 480 | An expression with its link names given by the map. |
| `cond named` | lir.ridgun | 494 | A condition with its link names given by the map. |
| `addr named` | lir.ridgun | 497 | An address with its link names given by the map. |
| `operand named` | lir.ridgun | 500 | An operand with its link name given by the map. |
| `link text` | lir.ridgun | 506 | — |
| `stmts written` | lir.ridgun | 515 | What a list of statements is written as, with the lists inside it in their places (`text of tree`). |
| `stmt written` | lir.ridgun | 518 | What a statement is written as, the lists inside it in their places. |
| `result text` | lir.ridgun | 540 | — |
| `label word` | lir.ridgun | 544 | — |
| `operands text` | lir.ridgun | 547 | — |
| `operand text` | lir.ridgun | 550 | — |
| `addr text` | lir.ridgun | 556 | — |
| `elem addr text` | lir.ridgun | 569 | The place of an element: its address, then the index of the element past it when one is given. |
| `reach text` | lir.ridgun | 562 | The blocks an element read or written may be, after it: the block loop k makes (`made k`), any but that one (`beside k`), nothing for any block. |
| `expr text` | lir.ridgun | 574 | — |
| `cond text` | lir.ridgun | 593 | — |
| `word op text` | lir.ridgun | 596 | — |
| `real scalar` | lir.ridgun | 611 | The row of the table an operation on Reals is, for the print of L. |
| `cond op text` | lir.ridgun | 644 | — |
| `pool text` | lir.ridgun | 654 | — |
| `LSeen` | lir.ridgun | 680 | ── The verifier of L (07) ── Every label bound by one statement (`ls_labels`); every `Leave` names a `Block`, every `Again` a `Repeat`, around it; every slot below the frame and set before it is read on every path; every call of the runtime has the operands its row takes. `ls_unset`: the slots read on a path that has not set them; `ls_before`: the slots set before each statement met, by its number in the order of the walk (`ls_count` the next), the order `loops apart` meets them in. |
| `SetPath` | lir.ridgun | 683 | A path of a function: the slots set on it, the same in the order it set them, the last first, and how many. |
| `SetTrail` | lir.ridgun | 688 | The slots a path set, the last first, as a chain of links, each with a number no other link of the function has: the paths that part at a statement go on from one trail, so what a path holds is shared, and a list shared is copied when it grows; a chain shares what is before and grows in one step. Two trails are one from the first link of one number on. |
| `EntryUse` | lir.ridgun | 691 | How an entry of the runtime is called: how many operands it takes, and whether a call of it may stand aside. |
| `LScope` | lir.ridgun | 695 | — |
| `verify l` | lir.ridgun | 697 | — |
| `params set` | lir.ridgun | 703 | The slots a function holds at its start: its parameters. |
| `seen from` | lir.ridgun | 707 | A walk that starts with the slots of `start` set. |
| `stmts seen` | lir.ridgun | 720 | — |
| `stmt seen` | lir.ridgun | 724 | A statement met, given its number, then walked. |
| `slots noted` | lir.ridgun | 728 | The slots set before each statement that holds others, with those before s when it is one. |
| `stmt walked` | lir.ridgun | 733 | — |
| `held before` | lir.ridgun | 767 | The slot of a `SetOr` that held a value: a way out of its `rest` would leave that value to be read, which the operation may have written over. |
| `rest seen` | lir.ridgun | 773 | The walk at the end of the `rest` of a `SetOr`, which has set its slot when a path comes here. |
| `block seen` | lir.ridgun | 778 | — |
| `falls out` | lir.ridgun | 786 | A path that reaches the end of a block goes on after it. |
| `leave noted` | lir.ridgun | 791 | — |
| `named in` | lir.ridgun | 796 | — |
| `path ended` | lir.ridgun | 801 | — |
| `label bound` | lir.ridgun | 805 | Label l bound by a statement: a fault when another statement of the function bound it before. |
| `arms met` | lir.ridgun | 812 | The slots set on both arms; an arm that ended adds nothing. The second arm started from what the first found, so it holds the faults and the ways out of both. |
| `WayOn` | lir.ridgun | 821 | The path a walk is on, and whether it ended: all that is asked of the walk before a statement that holds others once they are walked. It is taken out before, and the walk goes on whole with nobody else on it: its lists and maps grow in place, where a walk kept for after would have each copied inside. |
| `way of` | lir.ridgun | 823 | The path a walk is on and whether it ended, taken out before the statements inside are walked. |
| `paths met` | lir.ridgun | 829 | The walk that goes on where paths meet, the one that came last in front: with the slots every one of them set. With no path nothing goes on, and what follows is walked from `base`. The walk goes from the inside out and back, so a path that came before parted from what is met so far where that path went on alone: each link is left behind once, however many paths meet. |
| `path joined` | lir.ridgun | 836 | The path of the walk met by another: of the slots it set since the two parted, those the other set too. What stands before that point is of both. |
| `trail parted` | lir.ridgun | 847 | The slots of trail a, of n links, that stand after the last link it shares with trail b, of m, the first of them set first; and the trail the two share. |
| `trail grown` | lir.ridgun | 855 | One link more on the trail of the walk, for slot k, which its set holds from here on. |
| `added onto` | 861 | The slots of one set put into another. |  |
| `both set` | lir.ridgun | 865 | — |
| `set key` | lir.ridgun | 868 | — |
| `operands read` | lir.ridgun | 871 | — |
| `operand read` | lir.ridgun | 874 | — |
| `slot given` | lir.ridgun | 884 | — |
| `result given` | lir.ridgun | 891 | — |
| `straight call` | lir.ridgun | 896 | A call of a function of the program where the statement stands aside: such a call keeps no register of its caller's. |
| `rt count` | lir.ridgun | 903 | — |
| `expr reads` | lir.ridgun | 910 | — |
| `stmt operands` | lir.ridgun | 926 | The operands a statement reads itself (not those of the statements inside it); an address is its operand. |
| `lanes set` | lir.ridgun | 952 | The form of lanes (ASSUMPTIONS A186): an operation on lanes sets a slot that holds lanes; any other value sets a slot that holds none, but a slot of lanes copied into one of the same lanes; the operands an operation reads as groups are slots that hold lanes, the lanes stored are a slot that holds them. |
| `return checked` | 970 | What a function gives back (A189): the lanes it says, from a slot of those lanes; a word when it says none. |  |
| `lanes form read` | lir.ridgun | 977 | — |
| `lane operand read` | lir.ridgun | 980 | — |
| `cond reads` | lir.ridgun | 985 | — |
| `addr base` | lir.ridgun | 988 | — |
| `SlotsTo` | lir.ridgun | 993 | Where the slots of a code go: each to its row of a table, one with no row being its own; or each some places on. |
| `slot sent` | lir.ridgun | 996 | Where slot k goes. |
| `slots renamed` | lir.ridgun | 1003 | ── Slots renamed ── The statements with every slot sent where `to` says: those they set and those they read. |
| `stmt renamed` | lir.ridgun | 1006 | — |
| `expr renamed` | lir.ridgun | 1028 | — |
| `cond renamed` | lir.ridgun | 1042 | — |
| `addr renamed` | lir.ridgun | 1045 | — |
| `operand renamed` | lir.ridgun | 1048 | — |
| `result renamed` | lir.ridgun | 1054 | — |
| `laid out` | compose.ridgun | 34 | The words of the program: L for each function and the pool. Functions of one code are one from here on (middle/opt/alike): what is left to do with a function is read from its code alone. Functions of one code are one from here on (middle/opt/alike): what is left to do with a function is read from its code alone. Functions of one code are one from here on (middle/opt/alike): what is left to do with a function is read from its code alone. Functions of one code are one from here on (middle/opt/alike): what is left to do with a function is read from its code alone. Functions of one code are one from here on (middle/opt/alike): what is left to do with a function is read from its code alone. |
| `ctor facts` | compose.ridgun | 44 | What layout reads of each constructor: the text of its name, its number in the program, its parts, the word of a constructor of a primitive type, whether its type is mutable, and which of its parts are reals; nothing for a symbol that is no constructor of a type of the program. The constructors are numbered in the order of their types, by the number of each type, and in each type in the order they are declared: a value of a constructor is told from the values of every other type (a value of a member of a union is the value itself, ADR-0039), the constructors of one type keep their order, and the types every program has, numbered first, number theirs alike in every program, as the runtime reads them (`values ir`). |
| `marks found` | compose.ridgun | 51 | Whether each part of a constructor is a real, from those with one; none for any other. |
| `ctors numbered` | compose.ridgun | 62 | — |
| `ctor numbered` | compose.ridgun | 65 | — |
| `numbers of` | compose.ridgun | 68 | — |
| `owned in` | compose.ridgun | 57 | Whether the type a constructor is of is in the table; False for a symbol of no type. |
| `ctor fact` | compose.ridgun | 71 | — |
| `truth word` | compose.ridgun | 76 | — |
| `laid faults` | compose.ridgun | 91 | What the verifier of L finds in every function and in the functions a back end makes of it (`laid parts`). |
| `entry use` | compose.ridgun | 97 | How entry e is called, by its row. |
| `laid parts` | compose.ridgun | 105 | A function of L and, when it holds a loop over elements, the functions `loops apart` makes of it: the verifier reads each. |
| `laid text` | compose.ridgun | 114 | The text of L: every function, its slots in a frame as a generator that offers no register has them (back/lir/homes), then the pool, an entry a line. |
| `names linked` | compose.ridgun | 127 | Every name of L given the number of what it names, between stage 9 and stage 10 (ADR-0015 rule 2): a symbol the hash of its module and words, an entry of the pool the hash of its content, so a part changes only when its own code does. |
| `link renamed` | compose.ridgun | 135 | A link name with its symbols and its entry of the pool given their link numbers. |
| `mname renamed` | compose.ridgun | 143 | A name of M with each symbol it holds given its link number. |
| `pool renamed` | compose.ridgun | 170 | A form points at the entry of the text of its name, a block of a constructor at that of its form, a block of a function at the function. |
| `renumbered entry` | compose.ridgun | 182 | The link number of an entry of the pool. Stage 9 pools every entry read before what reads it; one not pooled keeps its place for a number, which names no symbol of the object, so the link refuses the program (law 5). Why not a default of 0 or `-1`: a number that names some entry, or a sentinel (01 §9). |
| `link sym` | compose.ridgun | 189 | The number of a symbol in its link name: the hash of the key of its module, its own words, and the name of its row of the registry. |
| `sym link text` | compose.ridgun | 196 | The text a link number is the hash of: the key of the module of the symbol (stage 3b, `module key`), its words, the name of its row. A module is one by its key, not by its words: two files of one stem in two folders are two modules of the same words (A45), and with the words two of their functions had one link name (FINDINGS E477). Why the key and not the path of the file: the key is the one home of what makes a module one, and it is what every other stage reads. |
| `key text of` | compose.ridgun | 204 | The key of a module in a link text; a module with no key is said by its number behind `?`, as a symbol with no declaration is, a text no key spells, so two such symbols of one word meet in `link faults` and are refused. Why not `""`: two modules with no key would read as one module. |
| `module keys` | compose.ridgun | 210 | The key of each module of the rows, by its number, made once for the program from `rows_keys`. |
| `module key put` | compose.ridgun | 213 | One row of the keys: kept when it is the key of a module. |
| `written key` | compose.ridgun | 220 | What tells apart two declarations of one module and words: the name of a row of the registry. |
| `pool content` | compose.ridgun | 234 | What an entry of the pool holds, whole: its kind and every byte or word; a constructor its header and the number of the entry of its name. |
| `pool numbers` | compose.ridgun | 238 | Each entry of the pool, by its place, with its link number. |
| `pool number` | compose.ridgun | 242 | The number of an entry of the pool in its link name: the hash of its content. |
| `hash kept` | compose.ridgun | 246 | A hash kept to the words a tagged Int holds and to no sign. |
| `link faults` | compose.ridgun | 251 | Two functions, or two entries of the pool, whose link numbers meet: an internal error, never one symbol for two things. |
| `met` | compose.ridgun | 264 | What a link number names, kept the first time; a second thing of the same number is a fault. |
| `values ir` | compose.ridgun | 275 | LLVM IR, one function for each number the runtime reads, and for each constructor of the program its header and the text of its name, a block of the pool. The runtime's `core/repr.ll` is this text for a program with no declaration of its own: the constructors of the types every program has. A member of a union is no constructor of a block: its value is the value it holds (ADR-0039). |
| `numbers of values` | compose.ridgun | 283 | The numbers of the laying out of values that the runtime reads, each with its name. |
| `number line` | compose.ridgun | 286 | One number as a constant of the IR. |
| `ctor lines` | compose.ridgun | 291 | A constructor of a primitive type is a word, and has no block. |
| `in blocks` | compose.ridgun | 307 | Whether the values of a constructor are blocks. |
| `init lines` | compose.ridgun | 314 | The address of its name in the form of each constructor, and of its form in the block of each with no part, written when the runtime starts (`rg_repr_init`, called by `rg_runtime_init`): an address in a word of data is no constant every target can write (an address of wasm32 has 32 bits), and a store of it is. |
| `address stores` | compose.ridgun | 317 | — |
| `alone lines` | compose.ridgun | 325 | A constructor with no part is one block of the pool, the same for every value of it. |
| `l faults` | lir.ridgun | 712 | The faults of a function of L, each an internal error of stage 9 at the place of the declaration its function comes from; a function named as data of the pool is itself the fault. |
| `holds loop` | lir.ridgun | 1059 | Whether statements hold a loop over the elements of tensors. |
| `loop site` | lir.ridgun | 1062 | — |
| type `LoopsTaken` | lir.ridgun | 1095 | A function of L with each statement that holds a loop over elements and can run alone taken out (the smallest such statement around each loop), and the functions of those statements: the caller sets a block of words at its start (`FrameBlock`), hands in the slots a statement reads before it sets them and those set before it that it sets, and reads back those it sets on every way out. |
| type `LoopFacts` | lir.ridgun | 1103 | What the walk that takes loops out knows of the statements of a list once it has met them: as made, whether they write or read an element and hold a loop that does; as written, the least depth of a statement that binds a label one of them leaves or goes back to, whether one returns, whether one touches a slot of lanes. A statement asks nothing again of the statements inside it, so each is met once (FR-COMP-047 point 11). |
| type `Taking` | lir.ridgun | 1110 | The walk that takes loops out: the functions of the loops, the words of the widest call, the number of the next statement met (as the verifier numbers them), the slots set before each (`ls_before`), the depth of the list it is in, the depth of the statement that binds each label around it, and what it knows of the statements met so far in that list (`LoopFacts`). The statements made go beside it, not in it. |
| `loops apart` | lir.ridgun | 1112 | A function of L with each statement that holds a loop over elements and can run alone taken out (the smallest such statement around each loop), and the functions of those statements. One walk of the verifier gives the slots set before each statement (`ls_before`), and one walk of the statements takes the loops out. |
| `frame set` | lir.ridgun | 1120 | The block of words the calls of the loops taken out hand their slots through, in the slot after those of the function, set at its start (`FrameBlock`): one block for every call, as wide as the widest. |
| `statement settled` | lir.ridgun | 1163 | A statement whose insides are done: when the statement made with its insides still holds a loop (`lf_loop`) and the statement as written can run alone (`loop stands alone`), the statement as written is taken out whole, the loops inside it with it, and is a call that writes no element. Both tests read what the walk knows of the statement, gathered as its insides were met. Why not a walk of its insides at each statement (as before): a statement inside k others was walked k + 1 times, n squared for a function of n statements that nest. A statement with no number of the verifier is a fault of stage 9. |
| `loop stands alone` | lir.ridgun | 1177 | Whether a statement of depth d can run as a function of its own, by what the walk knows of it: it returns from nothing, every label it leaves or goes back to is bound by it or by a statement inside it (the least depth of such a binder is d or more), and it touches no slot of lanes. |
| `loop reach within` | lir.ridgun | 1180 | Whether the least depth of a binder of the labels a statement leaves is d or more; true for a statement that leaves none. |
| `loop facts none` | lir.ridgun | 1184 | What the walk knows of no statement. |
| `loop facts of` | lir.ridgun | 1191 | What one statement is by itself: whether it writes an element, the depth of the statement that binds the label it leaves or goes back to, whether it leaves the function (a return, or a label nothing around it binds), and whether a slot it reads or sets holds lanes. |
| `loop label reach` | lir.ridgun | 1196 | The depth of the statement that binds the label a `Leave` or an `Again` names. |
| `loop label unbound` | lir.ridgun | 1202 | Whether a statement leaves or goes back to a label no statement around it binds: it leaves every statement, as a return does. |
| `loop facts joined` | lir.ridgun | 1209 | What the walk knows of two lists met one after the other, or of the two arms of an `If`. |
| `loop reach least` | lir.ridgun | 1212 | The lesser of two depths of binders, either of them none. |
| `loop facts repeated` | lir.ridgun | 1220 | A loop: what its body is, and a loop over elements when its body writes or reads one. |
| `loop call` | lir.ridgun | 1292 | In the caller: the slots handed in written into the block of words (its address in the slot after the others, `FrameBlock`), the call of the loop, the slots handed out read back. |
| `stmts apart` | lir.ridgun | 1127 | The statements of a list with the loops taken out of them, in their order, and the walk after them, which knows of this list alone (`tk_facts`). |
| `stmt apart` | lir.ridgun | 1132 | A statement met: one that holds no statements is put after those made, with what it is (`loop facts of`); one that holds them has its insides walked one level deeper, then is settled. The statements made go beside the walk, never in its record, so each is put after those before it in place: a list held in the record and given to the walk of the insides is held twice, and every statement after it copied the whole list. |
| `return site` | lir.ridgun | 1223 | — |
| type `LoopWays` | lir.ridgun | 1252 | What the call of a loop hands over, each a set: in, the slots it reads on a path that has not set them, and those set before it that it sets; out, of the slots it sets, those set on every way out. |
| `slots handed` | lir.ridgun | 1254 | Given the slots set before the statement. In: the slots it reads on a path that has not set them (walked from nothing set, `ls_unset`), and those set before it that it sets, which keep their value on a way that does not set them. Out: of the slots it sets, those set on every way out when it starts with the slots in. A slot set on some ways only and nothing set before it, nothing after reads. |
| `stmt sets` | lir.ridgun | 1264 | The slots a statement sets itself (not those of the statements inside it). |
| `block places` | lir.ridgun | 1287 | The places of the block of words of a call of a loop: every slot handed in or out, in order. |
| `loop fn` | lir.ridgun | 1300 | The function of loop k: the block in its slot 0, each slot of the caller one higher; it reads the slots handed in and writes back those handed out. |
| `holds elements` | lir.ridgun | 1307 | — |
| `number site` | lir.ridgun | 1310 | — |
| `elem site` | lir.ridgun | 1318 | — |

## Elements and scalar operations in L (06, loops)

**Why.** A loop reads and writes elements of their width (`LoadElem`, `StoreElem`: a word holding the integer of the kind widened by its sign, or the bits of a Real) and computes with a row of the table of scalar operations at a kind (`Scalar`), so a generator that has the instruction writes it and one that has not takes the shared expansion. `Quot` and `Rem` are the division cut toward zero of the machine; the expansion guards a divisor of 0 and of -1, so the meaning of the table holds on every target. Not chosen: an operation per kind (L would grow with the kinds), a call of the runtime per element (a call where one instruction does).

| Function or type | File | Line | What it does |
|---|---|---|---|
| `scalar op text` | lir.ridgun | 619 | — |

## Lanes in L (ASSUMPTIONS A186; FINDINGS E501)

**Why.** A group is a value of M of type `Lanes`; L keeps it as a slot of lanes (`lfn_lanes`: for each such slot its element and its number of lanes), an operation on lanes as an expression of its own (`OnLanes`), and lanes stored at an address as a statement (`StoreLanes`). The verifier of L checks the form (`lanes set`, `lanes form read`, `lane operand read`): an operation on lanes sets a slot of lanes; the operands of a pick, a conversion, a cut and the group of a look-up are slots of lanes; a copy between slots of lanes is between the same lanes; no word is put in a slot of lanes and no lanes in a slot of a word. It does not check the target: every target takes the form (back/lir/expansion writes it as words where the target holds lanes so). Not chosen: lanes as words already in L (the vectors of LLVM would be lost, and a group of 16 bytes would be 16 slots in every generator); lanes as blocks in memory (FINDINGS E501).

**Why a path keeps the slots it set in their order (`SetPath`; FR-COMP-047 point 11; FINDINGS E715).** What goes on after a `Block` is what every way out
of it set, and it was worked out from every slot of each of those paths, the whole of what the function had set before the block among
them: n blocks one after the other cost n times n. An `If` had a set of its own for what its arms added, which each statement kept beside
the other. The order says both: the slots a path set since any point of it are the newest of its chain, as many as the two counts differ.
Where paths meet, those of the shortest since they parted are looked for in the others, whatever statement the paths leave.

**Why a path is a chain and what is needed after is taken out before (`SetTrail`, `WayOn`; FINDINGS E761).** Two arms of a choice start from one path. As a list, the first slot either arm sets copies all that was set before it; as a chain, each arm adds its own and shares the rest. And a value the walk still needs after the statements inside may not be held whole while they are walked, or each thing noted inside copies what was noted before: the path and whether it ended are taken out first, and nothing else is kept.

**Why the verifier refuses a label bound twice (FINDINGS E510).** A back end names a block by its label: LLVM refuses a module with two blocks of one name, and the encoder jumps to one of them, so code with a label bound twice builds wrong or not at all, far from its cause. The verifier walks every statement of a function once, both arms of every `If` included, so the set of labels bound so far (`ls_labels`) says it at stage 9, at the function that holds it, as law 5 asks. Not chosen: numbering labels again in each back end (a back end would hide the fault of the layout, and two of them would each need it).

## Loops taken out (07, LLVM; FR-COMP-031 point 8)

**Why the loops apart are taken out of the statement as written.** A read that stands before the loop of its innermost index (16 R14) leaves an element in the loop around that one, so that loop also holds a loop over elements once the inner one is taken out. Taken out as it was made, it held the call of the inner function: that call hands over the block of words in the slot after the slots of the caller, a slot the function of the outer loop does not have (one past its last; `opt` refused the program), and the inner function was called at each turn of the outer one. The statement as written is taken out instead, its loops inside it: the function of a loop is made at each level, so the loops inside it are too, and no statement taken out holds a call of a loop. Not chosen: one slot more in each function of a loop (the call at each turn stays, and a slot is added for a case the rule can make impossible); taking out the outermost loop of the function (a loop that does not stand alone, one that leaves a label outside, would take the statements around it).

**Why the verifier reads the functions of the loops taken out (FINDINGS E545).** A back end with versions writes each loop that can run alone as a function of its own, made from L (`loops apart`). Those functions are L too, but they were made in stage 10, after the verifier, and a function of a loop that read a slot one past its frame went through stage 9: LLVM refused it, and the x86-64 encoder, which takes no loops apart, built the same program and ran it. The making of the functions of loops is a function from L to L, so it lives with L (`lir.ridgun`), and stage 9 hands the verifier every function it gives (`laid parts`): the rule a slot is below the size of the frame now refuses such a function at stage 9, on every target. Not chosen: a verifier called from the LLVM writer (stage 10 has no way to say a fault, and the rule would live in two stages); the functions of loops made for every target (the encoder would write calls it does not need).

**Why the call of a loop hands over what is set before it, and its block is a statement of L (FINDINGS E546).** Once the verifier read the functions of loops, it found the caller reading slots it had not set, for two reasons. The call wrote into the block every slot the statement touched, also those the statement only sets, which nothing had set before it. And the block of words was laid by the LLVM writer in the entry of the function, its address put into the slot after the others outside L, so the verifier saw that slot read and never set. Now the caller sets the slot at its start by a statement of L (`FrameBlock` n, the address of a block of n words of the frame, `frame set`), which LLVM writes as one `alloca` laid with the slots of the entry; and the call hands in the slots the statement reads before it sets them and those set before it that it sets (they keep their value on a way that does not set them), and hands back those it sets on every way out (`slots handed`). What is set before the statement is the walk of the verifier itself: it notes the slots set before each statement under the number it meets it by (`ls_before`), and `loops apart` meets the statements in the same order (`tk_count`), so the rule of what is set lives in one place. A slot the statement sets on some ways only and nothing set before it is handed neither way: the verifier holds the function to read it after only where it is set on every path, and that is no path after this statement. Not chosen: setting every slot of the frame to 0 at the start (a value no program wrote); a walk of its own for what is set (a second copy of the rule of the verifier); the frame laid by each back end outside L (a fact of the function the verifier cannot read).

**Why `Aside` is a statement of L** (design 03 section 8; FINDINGS E815). Layout is the one place that knows it wrote an entry beside a form of its own. What follows from it is for three readers: the homes, the selection and LLVM. So L says the fact, and each reads it. It changes nothing of what the statements do: a printer writes `aside ( … )` around them, a generator with no order of its own to choose, as WebAssembly, writes them where they stand. The `rest` of a `SetOr`, a `Trap` and a `Fault` are aside by their form and carry no second mark. Not chosen: a mark on the call. The load before the call and the store after it are aside too. Not chosen: each reader finds it out from the shape, a call after a test. A call after a test is most often the program's own.
