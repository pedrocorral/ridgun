# llvm.ridgun: function reference

Stage 10 by LLVM (07): L to the IR as data (`LlModule`), one printer. Each function of L is one function of the IR whose slots are `alloca`s that LLVM puts in registers; a function of the program has the calling rule `tailcc` and a call in the last place is `tail call`, so it runs in constant stack; the second entry of a function value, the start of the program and the entries of the runtime use the C rule. The symbols are those of `symbols`; the entries of the runtime are declared once, by the table of `entries`.

## `lib/back/gen/llvm.ridgun` (1034 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `LlVal` | 47 | A word an instruction reads: the word of a slot, or a word known at the link. |
| type `LlCallee` | 50 | What a call reaches: a function by its symbol, or the code at the address a word holds. |
| type `LlIns` | 53 | One instruction: the slot it sets first where it sets one. |
| type `LlEnd` | 57 | How a block ends: a jump, a choice by a comparison, a value given back, a call in the last place (of a symbol, or through a code word: `LlCallee`), a stop of the program, or no way on (a block no path reaches). |
| type `LlBlock` | 59 | A block of a function of the IR: its label, its instructions, how it ends. |
| type `LlFn` | 64 | A function of the IR: its symbol, its calling rule, how many parameters and slots, its blocks. |
| type `LlDeclare` | 68 | A symbol the module uses and does not define: a function with its convention and its number of parameters, or data. |
| type `LlModule` | 70 | A module of the IR: its triple and data layout, the entries of the runtime it declares, its data, its functions. |
| type `LlMade` | 75 | The blocks made so far, and the open one: its label and its instructions. |
| `ll function` | 77 | Lowers one function of the program to its LLVM form, with its blocks. |
| `ll stmts` | 434 | Lowers a list of statements in order, threading the state. |
| `ll stmt` | 437 | Lowers one statement to instructions and block ends of LLVM, opening and closing blocks as the statement needs. |
| `ll chosen` | 457 | The two arms of an `If`, each its block, both going on at the block after them. |
| `ll put` | 464 | Appends an instruction to the body of the block being made. |
| `ll ended` | 468 | The open block ends with `e`, and the block `next` opens. |
| `ll dead` | 472 | The open block ends with `e`; what follows in the same list is in a block no path reaches. |
| `ll set` | 475 | The LLVM instruction for an assignment expression (plain, arithmetic, load or comparison). |
| `ll val` | 485 | The LLVM value of an operand: a slot, a number or the address of a symbol. |
| `program start` | 492 | The start the runtime calls (C, no operand): it calls the program's `main`. |
| `ll module` | 500 | The module of some functions of the words, with the data and the functions given beside them: what it uses and does not define is declared, the runtime's entries by their table and the program's functions by their number of parameters. |
| `known symbols` | 512 | Every symbol the program may use, with how it is declared. |
| `entry declared` | 518 | Adds the external declaration of an entry of the runtime to a table by its symbol. |
| `declared once` | 525 | The symbols used and not held, each declared once, in the order first used. A symbol nothing declares is left to the link, which names it. |
| `declares made` | 528 | The declarations collected so far, without the seen set. |
| `declare step` | 531 | Adds the declaration of a symbol once, skipping symbols already seen. |
| `fn symbols` | 537 | The symbols a function names: what it calls and the addresses it takes. |
| `ins symbols` | 540 | The symbols that an instruction refers to. |
| `end symbols` | 554 | The symbols that a block end refers to. |
| `val symbols` | 564 | The symbols that a list of values refers to. |
| `val symbol` | 567 | The symbol that a value refers to, as a list of zero or one. |
| `module text` | 575 | The text of a whole LLVM module: layout, triple, declarations, data and functions. |
| `instruction defined` | 591 | The definition of an instruction, from its row: the result is a copy of the first operand; each operand that is a group is read as the lanes of the instruction from its first element; the intrinsic of LLVM that names the instruction is called and its lanes written into the copy. An immediate is read by the bits the instruction reads of it, with one call for each value those bits may hold, so that one known where the instruction is written is a constant once the definition is laid in its caller (it is `alwaysinline`, and the variant has its feature). |
| `lanes type` | 606 | — |
| `intrinsic name` | 609 | — |
| `intrinsic prefix` | 612 | — |
| `operand type` | 616 | — |
| `immediate cases` | 623 | The values the immediates may hold, each a list of a value for each, in their order: every value of the bits each reads. |
| `mask values` | 630 | Every value made of some of the bits of a mask, from bit b. |
| `key line` | 638 | Immediate k at place p, its bits kept and moved to byte k of the key the call is chosen by. |
| `key before` | 641 | — |
| `key value` | 645 | — |
| `case key` | 648 | — |
| `case written` | 653 | Case j: the call of the intrinsic with the values of the immediates of the case, its lanes written into the result. |
| `case operand` | 658 | — |
| `conv word` | 672 | The calling convention word of LLVM for a link convention. |
| `declare text` | 677 | The LLVM text of a declaration of an external function or datum. |
| `data text` | 682 | The LLVM text of a constant of words and bytes. |
| `word kinds` | 690 | The kind of n words. |
| `array kind` | 694 | The type of a byte array of a given length, none when empty. |
| `array value` | 698 | The constant of a byte array as an escaped string, none when empty. |
| `escaped bytes` | 704 | The bytes of a text as LLVM writes them in `c"..."`: a byte that is a printable character other than the quote and the backslash as itself, any other as a backslash and two hex digits. |
| `escaped byte` | 707 | A byte as itself when it is printable and safe, otherwise as a backslash and two hex digits. |
| `const text` | 712 | The LLVM constant text of a word: a number or the address of a symbol with an offset. |
| `fn text` | 719 | A function: its slots and its parameters in a first block of its own, then its blocks. |
| `framed text` | 733 | The frame block of a function in its first block, so that LLVM lays it in the frame once, its address in the last slot (E424). |
| `block text` | 747 | A block: the jump into it from the first block (for the first only), its label, its instructions, its end. Instruction j of block b names its temporaries `b.j`, its end `b.e`. |
| `entered from` | 753 | A branch to a label for the start block (index 0), otherwise nothing. |
| `loads of` | 758 | The loads of the operands that are slots: operand j of instruction p is `%v` p `.` j. |
| `slot load` | 761 | The load of a slot value into a temporary, nothing for a constant. |
| `val text` | 766 | The LLVM text of a value: a loaded temporary for a slot, a constant otherwise. |
| `args text` | 771 | The text of the arguments of a call, each as a 64-bit value. |
| `slot stored` | 774 | The store of a value into a slot. |
| `ins text` | 777 | The LLVM text of one instruction, with its loads of slots and its stores of results. |
| `address text` | 964 | A word in memory: the address as a pointer, then the bytes after it. |
| `arith text` | 970 | An operation: a shift takes the low six bits of its count, so no count gives poison. |
| `cond word` | 986 | The LLVM comparison word of a condition. |
| `call text` | 998 | A call: the loads of its arguments and of the code it reaches (operand after the arguments), the call, the slot that gets its result. |
| `callee vals` | 1005 | The values a callee needs loaded: the pointer of a call by value, none by name. |
| `code text` | 1011 | The code a call by value reaches: the word, operand j, as a pointer. |
| `reached text` | 1016 | The text naming the callee: the symbol or the temporary holding the pointer. |
| `result stored` | 1021 | Stores the result of a call into its slot, nothing when it has none. |
| `end text` | 1025 | The LLVM text of the end of a block: branch, conditional branch, return, tail call, trap or unreachable. |

When you change a function, change its row.

## Elements, scalar rows and the versions by processor (FR-COMP-031 points 3, 8, 9)

**Why.** LLVM has every row of the table: an element is `load`/`store` of `i8` … `i64` or `double` widened or cut (`sext`, `zext`, `trunc`); a row works at the width of its kind and widens back (`fshl`/`fshr` for the rotations, the product of the zero-widened halves for `mulhi`, `llvm.x86.pclmulqdq` for `clmul` when the version has `+pclmul`, else `rg_clmul_soft`; `/` and `%` select 0 for a divisor of 0 and the negation for -1 before `sdiv`/`srem`). A function that reads or writes elements is written once for each version of the target (`.v2`, `.v3`, `.v4`, each with its `target-features`), and its own name chooses among them at each call by the word of features the runtime found once (`cpu word`, word 0: a bit for each level up to the lower of what the processor has and `RIDGUN_CPU`), with a call in the last place. Not chosen: a choice at the start of the program that patches calls (code written at run time), one version for the oldest processor (the vectors of the loops left unused).

| Function or type | File | Line | What it does |
|---|---|---|---|
| `LlIns` | llvm.ridgun | 53 | One instruction: the slot it sets first where it sets one. |
| `LlFn` | llvm.ridgun | 64 | A function: its symbol, its rule, its parameters, its slots, the features of the processors its version is for (empty: every x86-64), its blocks. |
| `ll versions` | llvm.ridgun | 89 | The functions of a function of L: one, or, when it has a loop over the elements of tensors and the target has versions, the loop itself in each version (FR-COMP-031 point 8): each loop that can run as a function of its own is taken out into one (`loops apart`), with a version of it for each level under its symbol and the number, and the function that chooses. A loop that cannot (it returns, or leaves a block around it) keeps its function, which then has the versions. The rest of a function is one: its code is not copied for each level. |
| `versions made` | llvm.ridgun | 97 | The function in each version, with a frame block of n words (the words of its loops taken out). |
| `versions chooser` | llvm.ridgun | 104 | The choice of the versions: the highest the processor has first, the plain one last. |
| `version option` | llvm.ridgun | 108 | — |
| `holds loop` | llvm.ridgun | 112 | Whether statements hold a loop over the elements of tensors. |
| `loop site` | llvm.ridgun | 115 | — |
| type `Apart` | llvm.ridgun | 144 | A function of L with each statement that holds a loop over elements and can run alone taken out (the smallest such statement around each loop), and the functions of those statements. A statement taken out becomes a call of loop k of the function: the slots it reads or sets go to a block of words, the function of the loop reads them into its own slots (each one higher: its slot 0 holds the block), runs the statement, and writes them back, which the caller reads again. The statement runs on the same values in the same order as in place. |
| type `Taking` | llvm.ridgun | 148 | The statements made so far and the functions of the loops taken out so far. |
| `loops apart` | llvm.ridgun | 150 | — |
| `settled` | llvm.ridgun | 189 | A statement whose insides are done: taken out when it still holds a loop and can run alone, with the most words one call hands over. |
| `wider` | llvm.ridgun | 197 | The larger of two numbers. |
| `loop call` | llvm.ridgun | 273 | In the caller: the slots touched written into the block of words (its address in the slot after the others), the call of the loop, the slots read back. |
| `stmts apart` | llvm.ridgun | 155 | — |
| `stmt apart` | llvm.ridgun | 158 | — |
| `kept stmt` | llvm.ridgun | 184 | — |
| `settled` | llvm.ridgun | 189 | A statement whose insides are done: taken out when it still holds a loop and can run alone, with the most words one call hands over. |
| `stands alone` | llvm.ridgun | 204 | Whether a statement can run as a function of its own: it returns from nothing, and every label it leaves or goes back to is one of its own. |
| `label made` | llvm.ridgun | 210 | — |
| `label gone` | llvm.ridgun | 229 | — |
| `return site` | llvm.ridgun | 248 | — |
| `touched slots` | llvm.ridgun | 268 | The slots a statement and the statements inside it read or set, each once. |
| `loop call` | llvm.ridgun | 273 | In the caller: the slots touched written into the block of words (its address in the slot after the others), the call of the loop, the slots read back. |
| `loop fn` | llvm.ridgun | 279 | The function of loop k: the block in its slot 0, each slot of the caller one higher. |
| `holds elements` | llvm.ridgun | 285 | — |
| `elem site` | llvm.ridgun | 288 | — |
| `version of` | llvm.ridgun | 308 | — |
| `version name` | llvm.ridgun | 311 | — |
| `chooser of` | llvm.ridgun | 317 | The function under the symbol: the first option whose needs the processor has, else the last choice, given every parameter, in the last place. A need is a mask of one word of the features the runtime finds (`cpu word`); an option with no need is taken. |
| `chosen blocks` | llvm.ridgun | 325 | Option j: its needs tested from block `c{j}`, its call in block `v{j}`; past the options, the last choice. |
| `need blocks` | llvm.ridgun | 332 | Need i of option j: its word read into slot w, its bits kept in slot w + 1; all of them set goes to the next need, else to the next option; past the last need, the call of the option. |
| `need label` | llvm.ridgun | 337 | — |
| `variants run` | llvm.ridgun | 345 | The variants the target runs, by the symbol of their function and their place in the order written: those for its processor that take one group at a time. |
| `variant run` | llvm.ridgun | 348 | — |
| `variants by sym` | llvm.ridgun | 353 | — |
| `fn written` | llvm.ridgun | 363 | A function as the target writes it: a variant the target runs, told the features of what it names; a variant it does not run, not written (another processor runs it; one that takes several groups at once is for the loop that takes several rows a turn); a function with variants it runs, its portable definition under its own symbol and the choice under the symbol; any other, in its versions. |
| `portable written` | llvm.ridgun | 370 | — |
| `portable symbol` | llvm.ridgun | 378 | — |
| `portable named` | llvm.ridgun | 381 | — |
| `variant option` | llvm.ridgun | 386 | — |
| `variant needs` | llvm.ridgun | 391 | What a variant needs: that variants may run, and the feature of each instruction it names, the bits of one word joined. |
| `feature masks` | llvm.ridgun | 394 | The masks a feature needs: its bit, and the bit of word 0 of the level that holds it (ASSUMPTIONS A185). |
| `level masks` | llvm.ridgun | 397 | The bit of word 0 of the level that holds a feature; none when no level holds it. |
| `masks joined` | llvm.ridgun | 401 | — |
| `bits joined` | llvm.ridgun | 404 | — |
| `variant features` | llvm.ridgun | 409 | The features LLVM is told a variant has: those of the instructions it names, each once. |
| `variant instructions` | llvm.ridgun | 413 | The instructions of processor c a function calls. |
| `instruction site` | llvm.ridgun | 416 | — |
| `instructions called` | llvm.ridgun | 424 | The instructions of the processor of the target whose entries some functions call. |
| `instruction symbol` | llvm.ridgun | 431 | — |
| `row declares` | llvm.ridgun | 665 | What the rows of the table of scalar operations call: the rotations of each width, the bit by bit product with no carries of the runtime, and on x86-64 the instruction of that product. |
| `features text` | llvm.ridgun | 740 | — |
| `elem type` | llvm.ridgun | 793 | The type of the machine of an element kind, its alignment. |
| `elem align` | llvm.ridgun | 799 | — |
| `elem narrow` | llvm.ridgun | 805 | — |
| `widened text` | llvm.ridgun | 812 | x, of the type of the kind, as the word of an element: extended with its sign or with zeros. |
| `narrowed text` | llvm.ridgun | 823 | The word x of an element as the type of its kind. |
| `kind width` | llvm.ridgun | 862 | — |
| `order word` | llvm.ridgun | 869 | The comparison of words of an order: signed, as every element is extended to a signed word. |
| `divided text` | llvm.ridgun | 880 | A division of the words a and b into `%q`: by 1 where b is 0 or -1, then 0 where b is 0, and where it is -1 the negation (a quotient) or 0 (a remainder). |
| `minus text` | llvm.ridgun | 886 | — |
| `fit text` | llvm.ridgun | 891 | The word `%w` cut to the width of the kind into `%r`. |
| `carryless text` | llvm.ridgun | 900 | The product with no carries of `%a` and `%b` into `%w`, of the type of the kind: by the instruction when the version has it, else bit by bit in the runtime. Below 64 bits the whole product fits in the low word: the low half is its low bits, the high half the bits past the width. |
| `zext text` | llvm.ridgun | 914 | — |
| `product made` | llvm.ridgun | 919 | The product as two words: by the instruction (one vector), or by nothing before the calls. |
| `product half` | llvm.ridgun | 925 | — |
| `real row text` | llvm.ridgun | 933 | A row of Reals: the words as doubles, the operation, the bits of the result; a comparison is ordered (False when either is not a number), but `!=`, which is True then. |

**Why the loop, and not its function, has the versions.** FR-COMP-031 point 8 asks for the loop itself in three versions. A function with a loop over elements was copied whole for each level, with every statement around the loop: a function of 1 600 values read after one loop of 16 elements was three functions of 1 600 values, and the AVX-512 copy went through `X86 Domain Reassignment`, 65 % of `llc` and growing ×3.4 when the function doubled (37 s at 1 600 values). Now the smallest statement around each loop that can run alone is taken out into a function of its own (`loops apart`), which has the versions; the rest of the function is one. The slots the loop touches go through a block of words: the caller writes them, the loop reads them into its own slots and writes them back, so the loop runs on the same values in the same order as in place, and LLVM keeps the slots of the loop in registers inside its function. The block lies in the frame of the function, as large as its largest call (`llf_frame`, written by `framed text`): a call of a loop reserves nothing, also in a round (16 R12) that calls a loop each time; a block of the heap for each call cost a reservation and a release each time round (E424). A loop that returns or leaves a block around it cannot run alone and keeps its function, which then has the versions. Not chosen: the versions chosen by the size of a function (one path, FR-COMP-047), the slots passed by their addresses (the caller would keep every slot the loop touches in memory), the values as parameters and a tuple given back (a value made for each loop that writes more than one slot, where the block is one).

## The variants of `arch` functions (FR-COMP-034 points 2, 4, 6 and 8)

**Why.** M is the same for every target, so each variant of an `arch` function reaches the back end as a function of its own whose name carries its place in the order written, its processor and the number of groups it takes at once (`VariantOf s k c n`); the facts come from the `Attrs` once, in the lowering, and travel with the function through L and the link of modules. The writer of LLVM runs the variants of the processor of its target (`tg_processor`) that take one group at a time (`variants run`): the portable definition is written under a symbol of its own (`.portable`), and the symbol of the function is the choice (`chooser of`, the same shape as the choice of the versions of a loop): the first variant, in the order written, whose needs the processor has, else the portable definition (point 4). What a variant needs is read from what it calls: bit 0 of word 0 (variants may run, cleared by `RIDGUN_CPU=2`) and, for each instruction it names, the bit of its feature (`variant needs`); LLVM is told those features on the variant (`variant features`) and on the definition of each instruction (`instruction defined`), which is laid in the variant. A variant of another processor is not written (point 8). A variant that takes several groups at once is not written either: it is for the loop that takes several rows a turn (point 6), which the new line does not make yet (FINDINGS E500). The encoder and the WebAssembly writer drop every variant (`portable words`), so they run the portable definitions.

**Why an instruction is written as a function of the module, from its row.** A call of `cpu aesenc` is a row of the registry carried as `IntoFirst` (ASSUMPTIONS A184): the lowering makes the tensor the instruction writes, renewing the first operand, and layout gives the call the address of the first element of each group. The runtime knows no instruction (point 2). The writer defines each instruction the module calls from its row (`instruction defined`): each group is read as the lanes of the instruction at its address, the intrinsic of LLVM that names the instruction is called, and its lanes are stored at the first address; the value is unit. The definition calls nothing of the runtime, is `internal` and `alwaysinline`, with the feature of the instruction, so it is laid in the variant, which has that feature. An immediate (`pclmulqdq`) is an Int word: its value (`int tag shift`, common/repr) is read by the bits the instruction reads of it, and the definition has one call for each value those bits may hold, chosen by a `switch`: every value is right, and a value known where the instruction is written is a constant once the definition is laid in. What a variant needs includes the level that holds the feature of each instruction it names (`feat_level`, `level masks`, ASSUMPTIONS A185), so `RIDGUN_CPU=3` keeps a variant of a feature of level 4 off. Not chosen: a vector type in M (a change of M of its own: AC-2 and AC-4 of FR-COMP-034 decide whether it is needed); a copy made inside the definition (a block stage 8 never sees, refused by the design session); the instruction written at each call (the writer of a statement would need the processor, which only the module has); an immediate refused unless it is a literal (a rule of the front that the definition does not need).
