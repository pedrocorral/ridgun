# llvm.ridgun: function reference

Stage 10 by LLVM (07): L to the IR as data (`LlModule`), one printer. Each function of L is one function of the IR whose slots are `alloca`s that LLVM puts in registers; a function of the program has the calling rule `tailcc` and a call in the last place is `tail call`, so it runs in constant stack; the second entry of a function value, the start of the program and the entries of the runtime use the C rule. The symbols are those of `symbols`; the entries of the runtime are declared once, by the table of `entries`.

## `lib/back/gen/llvm.ridgun` (838 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `LlVal` | 41 | A word an instruction reads: the word of a slot, or a word known at the link. |
| type `LlCallee` | 44 | What a call reaches: a function by its symbol, or the code at the address a word holds. |
| type `LlIns` | 47 | One instruction: the slot it sets first where it sets one. |
| type `LlEnd` | 51 | How a block ends: a jump, a choice by a comparison, a value given back, a call in the last place (of a symbol, or through a code word: `LlCallee`), a stop of the program, or no way on (a block no path reaches). |
| type `LlBlock` | 53 | A block of a function of the IR: its label, its instructions, how it ends. |
| type `LlFn` | 58 | A function of the IR: its symbol, its calling rule, how many parameters and slots, its blocks. |
| type `LlDeclare` | 62 | A symbol the module uses and does not define: a function with its convention and its number of parameters, or data. |
| type `LlModule` | 64 | A module of the IR: its triple and data layout, the entries of the runtime it declares, its data, its functions. |
| type `LlMade` | 69 | The blocks made so far, and the open one: its label and its instructions. |
| `ll function` | 71 | Lowers one function of the program to its LLVM form, with its blocks. |
| `ll stmts` | 321 | Lowers a list of statements in order, threading the state. |
| `ll stmt` | 324 | Lowers one statement to instructions and block ends of LLVM, opening and closing blocks as the statement needs. |
| `ll chosen` | 344 | The two arms of an `If`, each its block, both going on at the block after them. |
| `ll put` | 351 | Appends an instruction to the body of the block being made. |
| `ll ended` | 355 | The open block ends with `e`, and the block `next` opens. |
| `ll dead` | 359 | The open block ends with `e`; what follows in the same list is in a block no path reaches. |
| `ll set` | 362 | The LLVM instruction for an assignment expression (plain, arithmetic, load or comparison). |
| `ll val` | 372 | The LLVM value of an operand: a slot, a number or the address of a symbol. |
| `program start` | 379 | The start the runtime calls (C, no operand): it calls the program's `main`. |
| `ll module` | 387 | The module of some functions of the words, with the data and the functions given beside them: what it uses and does not define is declared, the runtime's entries by their table and the program's functions by their number of parameters. |
| `known symbols` | 397 | Every symbol the program may use, with how it is declared. |
| `entry declared` | 403 | Adds the external declaration of an entry of the runtime to a table by its symbol. |
| `declared once` | 410 | The symbols used and not held, each declared once, in the order first used. A symbol nothing declares is left to the link, which names it. |
| `declares made` | 413 | The declarations collected so far, without the seen set. |
| `declare step` | 416 | Adds the declaration of a symbol once, skipping symbols already seen. |
| `fn symbols` | 422 | The symbols a function names: what it calls and the addresses it takes. |
| `ins symbols` | 425 | The symbols that an instruction refers to. |
| `end symbols` | 439 | The symbols that a block end refers to. |
| `val symbols` | 449 | The symbols that a list of values refers to. |
| `val symbol` | 452 | The symbol that a value refers to, as a list of zero or one. |
| `module text` | 460 | The text of a whole LLVM module: layout, triple, declarations, data and functions. |
| `conv word` | 476 | The calling convention word of LLVM for a link convention. |
| `declare text` | 481 | The LLVM text of a declaration of an external function or datum. |
| `data text` | 486 | The LLVM text of a constant of words and bytes. |
| `word kinds` | 494 | The kind of n words. |
| `array kind` | 498 | The type of a byte array of a given length, none when empty. |
| `array value` | 502 | The constant of a byte array as an escaped string, none when empty. |
| `escaped bytes` | 508 | The bytes of a text as LLVM writes them in `c"..."`: a byte that is a printable character other than the quote and the backslash as itself, any other as a backslash and two hex digits. |
| `escaped byte` | 511 | A byte as itself when it is printable and safe, otherwise as a backslash and two hex digits. |
| `const text` | 516 | The LLVM constant text of a word: a number or the address of a symbol with an offset. |
| `fn text` | 523 | A function: its slots and its parameters in a first block of its own, then its blocks. |
| `framed text` | 537 | The frame block of a function in its first block, so that LLVM lays it in the frame once, its address in the last slot (E424). |
| `block text` | 551 | A block: the jump into it from the first block (for the first only), its label, its instructions, its end. Instruction j of block b names its temporaries `b.j`, its end `b.e`. |
| `entered from` | 557 | A branch to a label for the start block (index 0), otherwise nothing. |
| `loads of` | 562 | The loads of the operands that are slots: operand j of instruction p is `%v` p `.` j. |
| `slot load` | 565 | The load of a slot value into a temporary, nothing for a constant. |
| `val text` | 570 | The LLVM text of a value: a loaded temporary for a slot, a constant otherwise. |
| `args text` | 575 | The text of the arguments of a call, each as a 64-bit value. |
| `slot stored` | 578 | The store of a value into a slot. |
| `ins text` | 581 | The LLVM text of one instruction, with its loads of slots and its stores of results. |
| `address text` | 768 | A word in memory: the address as a pointer, then the bytes after it. |
| `arith text` | 774 | An operation: a shift takes the low six bits of its count, so no count gives poison. |
| `cond word` | 790 | The LLVM comparison word of a condition. |
| `call text` | 802 | A call: the loads of its arguments and of the code it reaches (operand after the arguments), the call, the slot that gets its result. |
| `callee vals` | 809 | The values a callee needs loaded: the pointer of a call by value, none by name. |
| `code text` | 815 | The code a call by value reaches: the word, operand j, as a pointer. |
| `reached text` | 820 | The text naming the callee: the symbol or the temporary holding the pointer. |
| `result stored` | 825 | Stores the result of a call into its slot, nothing when it has none. |
| `end text` | 829 | The LLVM text of the end of a block: branch, conditional branch, return, tail call, trap or unreachable. |

When you change a function, change its row.

## Elements, scalar rows and the versions by processor (FR-COMP-031 points 3, 8, 9)

**Why.** LLVM has every row of the table: an element is `load`/`store` of `i8` … `i64` or `double` widened or cut (`sext`, `zext`, `trunc`); a row works at the width of its kind and widens back (`fshl`/`fshr` for the rotations, the product of the zero-widened halves for `mulhi`, `llvm.x86.pclmulqdq` for `clmul` when the version has `+pclmul`, else `rg_clmul_soft`; `/` and `%` select 0 for a divisor of 0 and the negation for -1 before `sdiv`/`srem`). A function that reads or writes elements is written once for each version of the target (`.v2`, `.v3`, `.v4`, each with its `target-features`), and its own name chooses among them at each call by the level the runtime found once (`rg_cpu_level`, the lower of what the processor has and `RIDGUN_CPU`), with a call in the last place. Not chosen: a choice at the start of the program that patches calls (code written at run time), one version for the oldest processor (the vectors of the loops left unused).

| Function or type | File | Line | What it does |
|---|---|---|---|
| `LlIns` | llvm.ridgun | 47 | One instruction: the slot it sets first where it sets one. |
| `LlFn` | llvm.ridgun | 57 | A function: its symbol, its rule, its parameters, its slots, the features of the processors its version is for (empty: every x86-64), its blocks. |
| `ll versions` | llvm.ridgun | 82 | The functions of a function of L: one, or, when it has a loop over the elements of tensors and the target has versions, the loop itself in each version (FR-COMP-031 point 8): each loop that can run as a function of its own is taken out into one (`loops apart`), with a version of it for each level under its symbol and the number, and the function that chooses. A loop that cannot (it returns, or leaves a block around it) keeps its function, which then has the versions. The rest of a function is one: its code is not copied for each level. |
| `versions made` | llvm.ridgun | 89 | The function in each version, with a frame block of n words (the words of its loops taken out). |
| `holds loop` | llvm.ridgun | 96 | Whether statements hold a loop over the elements of tensors. |
| `loop site` | llvm.ridgun | 99 | — |
| type `Apart` | llvm.ridgun | 129 | A function of L with each statement that holds a loop over elements and can run alone taken out (the smallest such statement around each loop), and the functions of those statements. A statement taken out becomes a call of loop k of the function: the slots it reads or sets go to a block of words, the function of the loop reads them into its own slots (each one higher: its slot 0 holds the block), runs the statement, and writes them back, which the caller reads again. The statement runs on the same values in the same order as in place. |
| type `Taking` | llvm.ridgun | 133 | The statements made so far and the functions of the loops taken out so far. |
| `loops apart` | llvm.ridgun | 135 | — |
| `settled` | llvm.ridgun | 204 | A statement whose insides are done: taken out when it still holds a loop and can run alone, with the most words one call hands over. |
| `wider` | llvm.ridgun | 212 | The larger of two numbers. |
| `loop call` | llvm.ridgun | 288 | In the caller: the slots touched written into the block of words (its address in the slot after the others), the call of the loop, the slots read back. |
| `stmts apart` | llvm.ridgun | 170 | — |
| `stmt apart` | llvm.ridgun | 173 | — |
| `kept stmt` | llvm.ridgun | 199 | — |
| `settled` | llvm.ridgun | 204 | A statement whose insides are done: taken out when it still holds a loop and can run alone, with the most words one call hands over. |
| `stands alone` | llvm.ridgun | 219 | Whether a statement can run as a function of its own: it returns from nothing, and every label it leaves or goes back to is one of its own. |
| `label made` | llvm.ridgun | 225 | — |
| `label gone` | llvm.ridgun | 244 | — |
| `return site` | llvm.ridgun | 263 | — |
| `touched slots` | llvm.ridgun | 283 | The slots a statement and the statements inside it read or set, each once. |
| `loop call` | llvm.ridgun | 288 | In the caller: the slots touched written into the block of words (its address in the slot after the others), the call of the loop, the slots read back. |
| `loop fn` | llvm.ridgun | 294 | The function of loop k: the block in its slot 0, each slot of the caller one higher. |
| `holds elements` | llvm.ridgun | 300 | — |
| `elem site` | llvm.ridgun | 303 | — |
| `version of` | llvm.ridgun | 323 | — |
| `version name` | llvm.ridgun | 326 | — |
| `chooser of` | llvm.ridgun | 331 | The function under the symbol: the level of the processor, then the highest version it reaches, given every parameter, in the last place. |
| `level entry name` | llvm.ridgun | 339 | The entry that gives the level of the processor, by its row. |
| `chosen blocks` | llvm.ridgun | 344 | Block j tests version j (the highest first): its level reached, its call; else the next block. The last version (plain) is always reached. |
| `row declares` | llvm.ridgun | 496 | What the rows of the table of scalar operations call: the rotations of each width, the bit by bit product with no carries of the runtime, and on x86-64 the instruction of that product. |
| `features text` | llvm.ridgun | 561 | — |
| `elem type` | llvm.ridgun | 613 | The type of the machine of an element kind, its alignment. |
| `elem align` | llvm.ridgun | 619 | — |
| `elem narrow` | llvm.ridgun | 625 | — |
| `widened text` | llvm.ridgun | 632 | x, of the type of the kind, as the word of an element: extended with its sign or with zeros. |
| `narrowed text` | llvm.ridgun | 643 | The word x of an element as the type of its kind. |
| `kind width` | llvm.ridgun | 682 | — |
| `order word` | llvm.ridgun | 689 | The comparison of words of an order: signed, as every element is extended to a signed word. |
| `divided text` | llvm.ridgun | 700 | A division of the words a and b into `%q`: by 1 where b is 0 or -1, then 0 where b is 0, and where it is -1 the negation (a quotient) or 0 (a remainder). |
| `minus text` | llvm.ridgun | 706 | — |
| `fit text` | llvm.ridgun | 711 | The word `%w` cut to the width of the kind into `%r`. |
| `carryless text` | llvm.ridgun | 720 | The product with no carries of `%a` and `%b` into `%w`, of the type of the kind: by the instruction when the version has it, else bit by bit in the runtime. Below 64 bits the whole product fits in the low word: the low half is its low bits, the high half the bits past the width. |
| `zext text` | llvm.ridgun | 734 | — |
| `product made` | llvm.ridgun | 739 | The product as two words: by the instruction (one vector), or by nothing before the calls. |
| `product half` | llvm.ridgun | 745 | — |
| `real row text` | llvm.ridgun | 753 | A row of Reals: the words as doubles, the operation, the bits of the result; a comparison is ordered (False when either is not a number), but `!=`, which is True then. |

**Why the loop, and not its function, has the versions.** FR-COMP-031 point 8 asks for the loop itself in three versions. A function with a loop over elements was copied whole for each level, with every statement around the loop: a function of 1 600 values read after one loop of 16 elements was three functions of 1 600 values, and the AVX-512 copy went through `X86 Domain Reassignment`, 65 % of `llc` and growing ×3.4 when the function doubled (37 s at 1 600 values). Now the smallest statement around each loop that can run alone is taken out into a function of its own (`loops apart`), which has the versions; the rest of the function is one. The slots the loop touches go through a block of words: the caller writes them, the loop reads them into its own slots and writes them back, so the loop runs on the same values in the same order as in place, and LLVM keeps the slots of the loop in registers inside its function. The block lies in the frame of the function, as large as its largest call (`llf_frame`, written by `framed text`): a call of a loop reserves nothing, also in a round (16 R12) that calls a loop each time; a block of the heap for each call cost a reservation and a release each time round (E424). A loop that returns or leaves a block around it cannot run alone and keeps its function, which then has the versions. Not chosen: the versions chosen by the size of a function (one path, FR-COMP-047), the slots passed by their addresses (the caller would keep every slot the loop touches in memory), the values as parameters and a tuple given back (a value made for each loop that writes more than one slot, where the block is one).
