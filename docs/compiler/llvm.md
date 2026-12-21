# llvm.ridgun: function reference

Stage 10 by LLVM (07): L to the IR as data (`LlModule`), one printer. Each function of L is one function of the IR whose slots are `alloca`s that LLVM puts in registers; a function of the program has the calling rule `tailcc` and a call in the last place is `tail call`, so it runs in constant stack; the second entry of a function value, the start of the program and the entries of the runtime use the C rule. The symbols are those of `symbols`; the entries of the runtime are declared once, by the table of `entries`.

## `lib/back/gen/llvm.ridgun` (1635 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `LlVal` | 48 | A word an instruction reads: the word of a slot, or a word known at the link. |
| type `LlCallee` | 51 | What a call reaches: a function by its symbol, or the code at the address a word holds. |
| type `LlLane` | 55 | An operand of an operation on lanes: lanes of a slot from its lane f, of the kind and number given, or a word, the same in every lane. |
| type `PartOp` | 59 | What a part of an operation on lanes does: the operation, or an instruction of a processor in its form for the bytes of the part. |
| type `LlPart` | 63 | A part of an operation on lanes: the lanes it gives, from lane f of the slot, of the kind and number given, what it does, and the lanes and words it reads. |
| type `LlIns` | 70 | One instruction: the slot it sets first where it sets one. An operation on lanes is one instruction with its parts (`LlLanes`), so every part is made before any is stored. |
| type `LlEnd` | 75 | How a block ends: a jump, a choice by a comparison, a value given back, a call in the last place (of a symbol, or through a code word: `LlCallee`), a stop of the program, or no way on (a block no path reaches). |
| type `LlBlock` | 77 | A block of a function of the IR: its label, its instructions, how it ends. |
| type `LlFn` | 83 | A function of the IR: its symbol, its calling rule, how many parameters and slots, its blocks, its slots of lanes (each an `alloca` of its vector type). |
| type `LlDeclare` | 87 | A symbol the module uses and does not define: a function with its convention and its number of parameters, or data. |
| type `LlModule` | 92 | A module of the IR: its triple and data layout, the entries of the runtime it declares, its data, its functions, the instructions it defines, and the choices it holds (each a word and the function the start calls to fill it, named by the option the choice falls back to). |
| type `LlWritten` | 96 | What some functions of L are written as: functions, and the choices among them that the start makes, each named by the option it falls back to, so that no two choices share a name. |
| type `LlMade` | 101 | The blocks made so far, and the open one: its label and its instructions. |
| `ll function` | 113 | Lowers one function of the program to its LLVM form, with its blocks, given the processor whose instructions it may name: that of a variant, the target's for a version of a round (its set holds features of that processor, and a variant is opened in it, 16 R18), none for any other. `fn written` gives it, since it knows what it writes. Not chosen: the processor read from the name of the function, as before. A version does not name one, so the variant opened in it was written as a trap that stops the program (FINDINGS E516). Its lanes are held in registers of the bits `register held` gives. |
| `register held` | 125 | The widest register a function written for the features fs holds its lanes in (16 R18: a group of g rows in a set whose widest register holds r rows is g/r registers; A186): that of the widest level the set reaches, or of the widest instruction the function names whose needs the set holds, never narrower than the register every level has (`tg_part_bits`, 07). A group wider is held as its registers, each one part of every operation on it. |
| `register of instruction` | 129 | The bits of the register an instruction reads, when the set holds its needs; else none. |
| `level bits` | 134 | — |
| `params of lanes` | 139 | The parameters of a function that are lanes: its slots of lanes among its first. |
| `param of lanes` | 142 | — |
| `ll stmts` | 548 | Lowers a list of statements in order, threading the state. |
| `ll stmt` | 551 | Lowers one statement to instructions and block ends of LLVM, opening and closing blocks as the statement needs. |
| `ll chosen` | 576 | The two arms of an `If`, each its block, both going on at the block after them. |
| `ll put` | 583 | Appends an instruction to the body of the block being made. |
| `ll ended` | 587 | The open block ends with `e`, and the block `next` opens. |
| `ll dead` | 591 | The open block ends with `e`; what follows in the same list is in a block no path reaches. |
| `ll set` | 594 | The LLVM instruction for an assignment expression (plain, arithmetic, load or comparison). |
| `ll lanes` | 609 | An operation on lanes into slot k, which holds lanes (the verifier of L says so of every one), as its parts, one for each register of the function the lanes take (`lane parts`, 16 R18): each part reads the lanes of its operands it gives (`lanes part`). A part with nothing to read it from, or an instruction with no form for the bytes of a part, stops the run there. |
| `lanes part` | 625 | Part (f, c) of an operation giving lanes l from the operands ys: an instruction of a processor by its row of the registry, in its form for the bytes of the part (`instruction at`), each group the same bytes of the operand (stage 5 checked the groups are the same bytes); a reading of the same bytes as lanes of another kind, the same; a pick, from the parts of its operands that hold the lanes it picks (`picked part`); words given, those of its lanes; any other operation, the same lanes of each operand. |
| `items within` | 639 | Items f to f + c - 1 of a list. |
| `lanes read` | 643 | The same lanes (f, c) of an operand; a word as it is. |
| `bytes as lanes` | 650 | The same bytes as lanes (f, c) of kind el, as lanes of the operand's kind; none when they are not whole lanes of it. |
| `lanes found` | 657 | Every operand found, or none. |
| `picked part` | 667 | Part (f, l) of a pick at the positions ps of the lanes of the operands, one after the other: each lane is read in the part of its operand that holds it (`lane parts`); those parts are the operands of the part, in the order first read, and each lane is picked by its place among their lanes. None when a position is past the operands. A join of two groups and a row taken out of a group read whole registers and pick nothing across them. |
| `pick source` | 677 | The part of an operand that holds position q of the lanes of the operands, and the place of the lane in it. |
| `window picked` | 688 | A lane picked from part w at place i: the parts read so far, with w added when it is new, and the place of the lane among their lanes. |
| `window place` | 694 | The first lane of part w among the lanes of the parts read, when it is one of them. |
| `window lanes` | 701 | The number of lanes of parts. |
| `lane count` | 704 | — |
| `ll lane` | 715 | — |
| `ll val` | 722 | The LLVM value of an operand: a slot, a number or the address of a symbol. |
| `program start` | 730 | The start the runtime calls (C, no operand): it makes every choice of the program, cs, each once, then calls the program's `main`. |
| `start held` | 735 | The module that holds `main`, with the start: the choices of the program cs, those another module holds declared. |
| `ll module` | 746 | The module of some functions of the words, with the data and the functions given beside them: what it uses and does not define is declared, the runtime's entries by their table and the program's functions by their number of parameters. |
| `known symbols` | 759 | Every symbol the program may use, with how it is declared. |
| `entry declared` | 765 | Adds the external declaration of an entry of the runtime to a table by its symbol. |
| `declared once` | 772 | The symbols used and not held, each declared once, in the order first used. A symbol nothing declares is left to the link, which names it. |
| `declares made` | 775 | The declarations collected so far, without the seen set. |
| `declare step` | 778 | Adds the declaration of a symbol once, skipping symbols already seen. |
| `fn symbols` | 784 | The symbols a function names: what it calls and the addresses it takes. |
| `ins symbols` | 787 | The symbols that an instruction refers to. |
| `lane symbols` | 807 | — |
| `part symbols` | 803 | — |
| `lane symbol` | 810 | — |
| `index outside symbol` | 816 | The entry that stops the run at a place outside a tensor. |
| `intrinsics declared` | 820 | The intrinsics on vectors the functions call, each declared once, in the order first called. |
| `text once` | 825 | — |
| `ins intrinsics` | 832 | The intrinsic an instruction calls on vectors, declared: a rotation of lanes, the test of the places of a look-up, an instruction of a processor. |
| `part intrinsics` | 837 | The intrinsic a part calls on vectors: a rotation of the lanes of the part, the test of the places of a look-up, the form of an instruction for the bytes of the part. |
| `funnel declared` | 845 | — |
| `end symbols` | 848 | The symbols that a block end refers to. |
| `val symbols` | 858 | The symbols that a list of values refers to. |
| `val symbol` | 861 | The symbol that a value refers to, as a list of zero or one. |
| `module text` | 869 | The text of a whole LLVM module: layout, triple, declarations, data and functions. |
| `lanes type` | 878 | — |
| `intrinsic name` | 881 | — |
| `intrinsic prefix` | 884 | — |
| `operand type` | 888 | — |
| `conv word` | 902 | The calling convention word of LLVM for a link convention. |
| `declare text` | 907 | The LLVM text of a declaration of an external function or datum. |
| `data text` | 912 | The LLVM text of a constant of words and bytes. |
| `slot text` | 920 | The slot of the choice z: a word of this module, written once by the start. |
| `word kinds` | 924 | The kind of n words. |
| `array kind` | 928 | The type of a byte array of a given length, none when empty. |
| `array value` | 932 | The constant of a byte array as an escaped string, none when empty. |
| `escaped bytes` | 938 | The bytes of a text as LLVM writes them in `c"..."`: a byte that is a printable character other than the quote and the backslash as itself, any other as a backslash and two hex digits. |
| `escaped byte` | 941 | A byte as itself when it is printable and safe, otherwise as a backslash and two hex digits. |
| `const text` | 946 | The LLVM constant text of a word: a number or the address of a symbol with an offset. |
| `fn text` | 953 | A function: its slots and its parameters in a first block of its own, then its blocks. |
| `vector type` | 1067 | — |
| `vector suffix` | 1070 | — |
| `framed text` | 1075 | The frame block of a function in its first block, so that LLVM lays it in the frame once, its address in the last slot (E424). |
| `block text` | 1089 | A block: the jump into it from the first block (for the first only), its label, its instructions, its end. Instruction j of block b names its temporaries `b.j`, its end `b.e`. |
| `entered from` | 1095 | A branch to a label for the start block (index 0), otherwise nothing. |
| `loads of` | 1100 | The loads of the operands that are slots: operand j of instruction p is `%v` p `.` j. |
| `slot load` | 1103 | The load of a slot value into a temporary, nothing for a constant. |
| `val text` | 1108 | The LLVM text of a value: a loaded temporary for a slot, a constant otherwise. |
| `args text` | 1113 | The text of the arguments of a call, each as a 64-bit value. |
| `slot stored` | 1122 | The store of a value into a slot. |
| `ins text` | 1125 | The LLVM text of one instruction, with its loads of slots and its stores of results. |
| `part written` | 1147 | Each part of an operation (`%r` p for part p): each operand that is lanes loaded from its place in its slot (`%v` p `.` j), a word as it is; then each part stored at its place in the slot of the operation (`part stored`), after every part is made, as the slot may be one the operation reads (layout gives a slot whose value is read for the last time to the value made there). |
| `part op text` | 1150 | — |
| `part stored` | 1155 | — |
| `lane loads` | 1160 | — |
| `lane load` | 1163 | — |
| `lanes loaded` | 1169 | Lanes (el, c) from lane f of the slot of lanes k, loaded as one vector named v. |
| `crossing loads` | 1176 | The operands of a call, each loaded: a word; lanes as the parts they cross a call in (`lane parts`, A189), each from its place in the slot (`%v` p `.` j `.` q), or as one vector (`%v` p `.` j). No vector is joined or taken apart. |
| `crossing load` | 1179 | — |
| `lane text` | 1184 | — |
| `lanes text` | 1193 | The operation of a part from lane f into `%r` p: a row read whole from its element f; a look-up (`looked text`); a pick as a shuffle of the vectors; a conversion of widths as the same bits of another type; a row of the table at each lane (`each text`); a cut of each lane to the kind; words given put lane by lane. An instruction is `PartCpu`, never met here. |
| `chain put` | 1208 | Lane i of the value: put into the vector of the lanes before it; the last is `%r` p. |
| `chain name` | 1211 | — |
| `chain before` | 1216 | — |
| `looked text` | 1223 | A look-up: the places, lanes of kind g, as words; unless the count is past every place their kind holds, the run stops when one is not below it; then each element read at its place from the first element a. |
| `look check` | 1235 | The places in `%x` p checked below the count: none when the count is past every place; else the run stops at the first block when one is not below it. |
| `count past` | 1244 | Whether count c is a number past every place a lane of kind g holds: g has no sign and fewer than 64 bits. |
| `lane widening` | 1250 | A lane of kind g as a word: extended by its sign or with zeros; a word as it is. |
| `picked text` | 1258 | A pick: one vector, or two of the same lanes, shuffled by the positions; else lane by lane, each from the operand whose lanes hold its position. |
| `pick lane` | 1268 | Lane i of a pick, position q: the lane of the operand whose lanes hold it, put in place. |
| `lane holder` | 1274 | The operand j whose lanes hold position q, its lanes and the place of q in them. |
| `each operand` | 1282 | An operand of a row at each lane: a vector of the lanes as it is; a word cut to the kind and put in every lane. |
| `each text` | 1294 | A row of the table of scalar operations at each lane: on the vectors where LLVM has the operation on them (a shift and a rotation count modulo the width, as `row text` does); else lane by lane, each lane a word and the row written as `row text` writes it. |
| `lanes by row` | 1322 | A row LLVM has no operation on vectors for, lane by lane. |
| `operand pair` | 1326 | The two operands of a row (one: itself twice). |
| `lane row text` | 1333 | Lane i of a row written on words: each operand's lane as a word, the row as `row text` writes it (its names after p and the lane), its word cut back to the kind. |
| `lanes constant` | 1342 | The same number in every lane, as a constant of the vector type. |
| `cut text` | 1347 | A cut of each lane to the kind: of lanes of another width, truncated or extended by their sign; of the same width, the same bits; a word, cut and put in every lane. |
| `width cast` | 1355 | — |
| `elem signed` | 1060 | — |
| `given text` | 1363 | Words given, one for each lane, each cut to the kind. |
| `cpu text` | 1369 | An instruction of a processor: each group as the lanes the instruction reads (the same bytes, which stage 5 checked), each immediate the number written in the source, the intrinsic called, its value as the lanes of the slot. |
| `cpu operand` | 1376 | — |
| `address text` | 1555 | A word in memory: the address as a pointer, then the bytes after it. |
| `arith text` | 1561 | An operation: a shift takes the low six bits of its count, so no count gives poison. |
| `cond word` | 1577 | The LLVM comparison word of a condition. |
| `call text` | 1589 | A call: the loads of its arguments (`crossing loads`) and of the code it reaches (operand after the arguments), the call, the slot that gets its result. |
| `callee vals` | 1599 | The values a callee needs loaded: the pointer of a call by value, none by name. |
| `code text` | 1605 | The code a call by value reaches: the word, operand j, as a pointer. |
| `reached text` | 1610 | The text naming the callee: the symbol or the temporary holding the pointer. |
| `result stored` | 1615 | Stores the result of a call into its slot, nothing when it has none. |
| `end text` | 1626 | The LLVM text of the end of a block: branch, conditional branch, return, tail call, trap or unreachable. |

When you change a function, change its row.

## Elements, scalar rows and the versions by processor (FR-COMP-031 points 3, 8, 9)

**Why.** LLVM has every row of the table: an element is `load`/`store` of `i8` … `i64` or `double` widened or cut (`sext`, `zext`, `trunc`); a row works at the width of its kind and widens back (`fshl`/`fshr` for the rotations, the product of the zero-widened halves for `mulhi`, `llvm.x86.pclmulqdq` for `clmul` when the version has `+pclmul`, else `rg_clmul_soft`; `/` and `%` select 0 for a divisor of 0 and the negation for -1 before `sdiv`/`srem`). A function that reads or writes elements is written once for each version of the target (`.v2`, `.v3`, `.v4`, each with its `target-features`), and its own name chooses among them at each call by the word of features the runtime found once (`cpu word`, word 0: a bit for each level up to the lower of what the processor has and `RIDGUN_CPU`), with a call in the last place. Not chosen: a choice at the start of the program that patches calls (code written at run time), one version for the oldest processor (the vectors of the loops left unused).

| Function or type | File | Line | What it does |
|---|---|---|---|
| `LlIns` | llvm.ridgun | 70 | One instruction: the slot it sets first where it sets one. |
| `LlFn` | llvm.ridgun | 83 | A function: its symbol, its rule, its parameters, its slots, the features of the processors its version is for (empty: every x86-64), its blocks. |
| `ll versions` | llvm.ridgun | 153 | The functions of a function of L: one, or, when it has a loop over the elements of tensors and the target has versions, the loop itself in each version (FR-COMP-031 point 8): each loop that can run as a function of its own is taken out into one (`loops apart`), with a version of it for each level under its symbol and the number, and the function that chooses. A loop that cannot (it returns, or leaves a block around it) keeps its function, which then has the versions. The rest of a function is one: its code is not copied for each level. |
| `versions made` | llvm.ridgun | 162 | The function in each version, with a frame block of n words: written for each level (`level written`), its lanes held in the registers of that level. |
| `level written` | llvm.ridgun | 168 | The function written for level v, its lanes held in the registers of v (`register held`), named and told the features of v (`version of`). |
| `versions chosen` | llvm.ridgun | 172 | The versions and their choice: the highest the processor has first, the plain one last. |
| `both written` | llvm.ridgun | 176 | — |
| `version option` | llvm.ridgun | 179 | — |
| `holds loop` | llvm.ridgun | 183 | Whether statements hold a loop over the elements of tensors. |
| `loop site` | llvm.ridgun | 186 | — |
| type `Apart` | llvm.ridgun | 216 | A function of L with each statement that holds a loop over elements and can run alone taken out (the smallest such statement around each loop), and the functions of those statements. A statement taken out becomes a call of loop k of the function: the slots it reads or sets go to a block of words, the function of the loop reads them into its own slots (each one higher: its slot 0 holds the block), runs the statement, and writes them back, which the caller reads again. The statement runs on the same values in the same order as in place. |
| type `Taking` | llvm.ridgun | 220 | The statements made so far and the functions of the loops taken out so far. |
| `loops apart` | llvm.ridgun | 222 | — |
| `settled` | llvm.ridgun | 262 | A statement whose insides are done: taken out when it still holds a loop and can run alone, with the most words one call hands over. |
| `wider` | llvm.ridgun | 270 | The larger of two numbers. |
| `loop call` | llvm.ridgun | 350 | In the caller: the slots touched written into the block of words (its address in the slot after the others), the call of the loop, the slots read back. |
| `stmts apart` | llvm.ridgun | 227 | — |
| `stmt apart` | llvm.ridgun | 230 | — |
| `kept stmt` | llvm.ridgun | 257 | — |
| `settled` | llvm.ridgun | 262 | A statement whose insides are done: taken out when it still holds a loop and can run alone, with the most words one call hands over. |
| `stands alone` | llvm.ridgun | 278 | Whether a statement can run as a function of its own: it returns from nothing, and every label it leaves or goes back to is one of its own. |
| `label made` | llvm.ridgun | 284 | — |
| `label gone` | llvm.ridgun | 304 | — |
| `return site` | llvm.ridgun | 324 | — |
| `touched slots` | llvm.ridgun | 345 | The slots a statement and the statements inside it read or set, each once. |
| `loop call` | llvm.ridgun | 350 | In the caller: the slots touched written into the block of words (its address in the slot after the others), the call of the loop, the slots read back. |
| `loop fn` | llvm.ridgun | 356 | The function of loop k: the block in its slot 0, each slot of the caller one higher. |
| `holds elements` | llvm.ridgun | 362 | — |
| `elem site` | llvm.ridgun | 365 | — |
| `version of` | llvm.ridgun | 386 | — |
| `version name` | llvm.ridgun | 389 | — |
| `choice written` | llvm.ridgun | 395 | Functions with a choice among options (06: chosen once at start, a table of the runtime filled from the attributes): the functions fs, the function under the symbol of f, and the choice the start makes, named by the option z it falls back to. |
| `chooser of` | llvm.ridgun | 401 | The function under the symbol: the address of the option the start chose, read from the slot of the choice, given every parameter, in the last place. A call reads one word and calls nothing of the runtime. |
| `choice made` | llvm.ridgun | 416 | The choice the start makes once, before `main`: the first option whose needs the processor has, else z, its address kept in the slot of the choice. A need is a mask of one word of the features the runtime found when the program started (`cpu word`); an option with no need is taken. |
| `chosen blocks` | llvm.ridgun | 420 | Option j: its needs tested from block `c{j}`, its address kept in block `v{j}`; past the options, z. |
| `chosen store` | llvm.ridgun | 426 | Block b: the address of option g kept in the slot of the choice z. |
| `chosen slot` | llvm.ridgun | 430 | The word that holds the address the choice z made, and the function that makes it. |
| `choice symbol` | llvm.ridgun | 433 | — |
| `need blocks` | llvm.ridgun | 438 | Need i of option j: its word read into slot 0, its bits kept in slot 1; all of them set goes to the next need, else to the next option; past the last need, the option. |
| `need label` | llvm.ridgun | 443 | — |
| `variants by sym` | llvm.ridgun | 459 | — |
| `variants found` | llvm.ridgun | 451 | The variants, by the symbol of their function and their place in the order written: stage 8 left only those the target runs (`variants run`, 16 R18), so the writer chooses none out. |
| `variant found` | llvm.ridgun | 454 | — |
| `fn written` | llvm.ridgun | 469 | A function as the target writes it: a variant, told the features of what it names (stage 8 left only those the target runs, 16 R18); a function with variants, its portable definition under its own symbol and the choice under the symbol; a version of a round, or what is made of one, once, told the features of the widest level its set holds and of the instructions opened in it (no choice in a round, no versions of a version); any other, in its versions. |
| `portable written` | llvm.ridgun | 478 | — |
| `portable symbol` | llvm.ridgun | 487 | — |
| `portable named` | llvm.ridgun | 490 | — |
| `variant option` | llvm.ridgun | 495 | — |
| `variant features` | llvm.ridgun | 499 | The features LLVM is told a variant has: every need of each instruction it names, as it runs (a form for several groups needs AES-NI and VAES), each once. |
| `features listed` | llvm.ridgun | 503 | Features for LLVM, each once, in the order of their names. |
| `version features` | llvm.ridgun | 510 | The features LLVM is told a version of a round has (16 R18): those of the widest level its set holds, and every feature of the instructions of its processor whose masks the set holds (`set features`): a version runs only where its set does, and the versions of one set, which call one another, are told the same, so LLVM may open one in another (FINDINGS E534). |
| `level features` | llvm.ridgun | 513 | The features of a level, when the set holds one. |
| `set features` | llvm.ridgun | 518 | The features of the instructions of processor c, and of their forms, whose masks the set fs holds. |
| `need held` | llvm.ridgun | 522 | — |
| `processor needs` | llvm.ridgun | 528 | The needs of the instructions of processor c and of their forms for several groups. |
| `opened instructions` | llvm.ridgun | 532 | The instructions of the processor a function names, none when it has no processor. |
| `variant instructions` | llvm.ridgun | 538 | The instructions of processor c a function calls, each as it runs on the lanes of its slot (`instruction at`): its form for several groups where a turn of several rows wrote it so. |
| `instruction site` | llvm.ridgun | 541 | — |
| `row declares` | llvm.ridgun | 895 | What the rows of the table of scalar operations call: the rotations of each width, the bit by bit product with no carries of the runtime, and on x86-64 the instruction of that product. |
| `features text` | llvm.ridgun | 1082 | — |
| `elem type` | llvm.ridgun | 1384 | The type of the machine of an element kind, its alignment. |
| `elem align` | llvm.ridgun | 1390 | — |
| `elem narrow` | llvm.ridgun | 1396 | — |
| `widened text` | llvm.ridgun | 1403 | x, of the type of the kind, as the word of an element: extended with its sign or with zeros. |
| `narrowed text` | llvm.ridgun | 1414 | The word x of an element as the type of its kind. |
| `kind width` | llvm.ridgun | 1453 | — |
| `order word` | llvm.ridgun | 1460 | The comparison of words of an order: signed, as every element is extended to a signed word. |
| `divided text` | llvm.ridgun | 1471 | A division of the words a and b into `%q`: by 1 where b is 0 or -1, then 0 where b is 0, and where it is -1 the negation (a quotient) or 0 (a remainder). |
| `minus text` | llvm.ridgun | 1477 | — |
| `fit text` | llvm.ridgun | 1482 | The word `%w` cut to the width of the kind into `%r`. |
| `carryless text` | llvm.ridgun | 1491 | The product with no carries of `%a` and `%b` into `%w`, of the type of the kind: by the instruction when the version has it, else bit by bit in the runtime. Below 64 bits the whole product fits in the low word: the low half is its low bits, the high half the bits past the width. |
| `zext text` | llvm.ridgun | 1505 | — |
| `product made` | llvm.ridgun | 1510 | The product as two words: by the instruction (one vector), or by nothing before the calls. |
| `product half` | llvm.ridgun | 1516 | — |
| `real row text` | llvm.ridgun | 1524 | A row of Reals: the words as doubles, the operation, the bits of the result; a comparison is ordered (False when either is not a number), but `!=`, which is True then. |

**Why the loop, and not its function, has the versions.** FR-COMP-031 point 8 asks for the loop itself in three versions. A function with a loop over elements was copied whole for each level, with every statement around the loop: a function of 1 600 values read after one loop of 16 elements was three functions of 1 600 values, and the AVX-512 copy went through `X86 Domain Reassignment`, 65 % of `llc` and growing ×3.4 when the function doubled (37 s at 1 600 values). Now the smallest statement around each loop that can run alone is taken out into a function of its own (`loops apart`), which has the versions; the rest of the function is one. The slots the loop touches go through a block of words: the caller writes them, the loop reads them into its own slots and writes them back, so the loop runs on the same values in the same order as in place, and LLVM keeps the slots of the loop in registers inside its function. The block lies in the frame of the function, as large as its largest call (`llf_frame`, written by `framed text`): a call of a loop reserves nothing, also in a round (16 R12) that calls a loop each time; a block of the heap for each call cost a reservation and a release each time round (E424). A loop that returns or leaves a block around it cannot run alone and keeps its function, which then has the versions. Not chosen: the versions chosen by the size of a function (one path, FR-COMP-047), the slots passed by their addresses (the caller would keep every slot the loop touches in memory), the values as parameters and a tuple given back (a value made for each loop that writes more than one slot, where the block is one).

## The variants of `arch` functions (FR-COMP-034 points 2, 4, 6 and 8)

**Why.** M is the same for every target, so each variant of an `arch` function reaches the back end as a function of its own whose name carries its place in the order written, its processor and the number of groups it takes at once (`VariantOf s k c n`); the facts come from the `Attrs` once, in the lowering, and travel with the function through L and the link of modules. Stage 8 leaves only the variants of the processor of the target that take one group at a time (`variants run`, 16 R18), so the writer of LLVM writes each it is given (`variants found`): the portable definition is written under a symbol of its own (`.portable`), and the symbol of the function reads the choice (`chooser of`, the same shape as the choice of the versions of a loop): the first variant, in the order written, whose needs the processor has, else the portable definition (point 4). What a variant needs is read from what it calls: bit 0 of word 0 (variants may run, cleared by `RIDGUN_CPU=2`) and, for each instruction it names, the bit of its feature (`variant needs`); LLVM is told those features on the variant (`variant features`), where its intrinsics are called. A variant of another processor is not written (point 8). A variant that takes several groups at once is not written either: it is for the loop that takes several rows a turn (point 6), which the new line does not make yet (FINDINGS E500). The encoder and the WebAssembly writer drop every variant (`portable words`), so they run the portable definitions.

**Why a choice is made once at start and a call reads one word (06, FR-COMP-047 point 6; FINDINGS E504).** 06 says the variant that runs is chosen once at start, a table of the runtime filled from the `Attrs`. The function under the symbol asked the runtime for each word of features at every call (`rg_cpu_word`, which tested whether the words were found yet) and then jumped to the option: a call of the runtime in each call of a known function, about 3 600 in a page of AES in counter mode. Now each choice is a word of its module (`slot text`, named by the option it falls back to: `chosen slot`) and a function that fills it (`choice made`, `chosen blocks`, `chosen store`, `need blocks`); the start the runtime calls (`program start`) calls the function of every choice of the program, which the part that holds `main` declares when another part holds it (`start held`; the parts give their choices, `llm_chosen`), and then `main`; the runtime finds the words of features once, before that start (`rg_cpu_find`), with no test at each read. The function under the symbol reads the word and calls its address in the last place: one load and a jump, nothing of the runtime. The versions of a loop take the same shape. Why not the others: a test in each call of whether the choice is made keeps a branch and a lazy state 06 does not have; a choice in the runtime by name (a table the runtime fills by symbol) would need the runtime to know the symbols of the program; ifuncs of the system need the relocations that a program with no C library does not apply.

**Why a group is a vector of LLVM and an instruction its intrinsic (ASSUMPTIONS A186, FR-COMP-047 points 1, 3 and 6; FINDINGS E501).** L carries a group as a slot of lanes (`lfn_lanes`: the kind of element and the number of lanes) and the operations on lanes (`OnLanes`), the same on every target; this writer is the one that holds lanes as vectors (`lanes held`, common/target: `InVectors`), so each slot of lanes is an `alloca` of its vector type, `<n x iW>`, read and written by the registers of the function's level (`vector type`, `register held`), which LLVM puts in registers. Each operation is one instruction or a few on the vectors (`ll lanes`, `lanes text`): a row read whole is one load of the vector at its offset (`lane loads`), lanes stored are one store (`LlStoreLanes`); a row of the table is the same instruction on vectors where LLVM has one (`lanes by row`: add, xor, the shifts, a rotation by the funnel shift `llvm.fshl`/`llvm.fshr` declared once, `funnel declared`), and lane by lane where it has none (`each operand`: the high half of a product, the products without carry, the division by a value that may be 0); a word given to every lane is put in lane 0 and spread by a shuffle; a pick is one `shufflevector` of the positions the source writes; a conversion of widths is a `bitcast` of the same bits to another vector type (`width cast`), a cut a `trunc` of each lane; a look-up reads each lane as an index and loads the element at it, checked below the count of the table only when the count is below the largest index a lane of its kind may hold (`look check`: a byte indexing a table of 256 needs none, `index outside symbol` otherwise). An instruction of a processor (`LlCpu`) is the intrinsic of LLVM that names it, called on its groups bitcast to the lanes it reads, its immediate the number written in the source as an `i8`, and its result bitcast back (`cpu text`); the intrinsic is declared once in the module (`intrinsics declared`, `text once`). Nothing of the runtime is called for a group or an instruction. Why not the others: the instruction defined as a function of the module from its row, reading its groups at addresses and storing at the first (A184, the line before this change), kept every group in memory and made a tensor for each conversion and each row (E501: 89 ns and 265 ns of a round of 10); a switch over the values of an immediate is not needed when the immediate is a number of the source (stage 5 refuses any other, A186); vectors written only in the variants would leave the portable definition on blocks (the design session widened A186: one form in every variant and in the portable definition). What a variant needs still includes the level that holds the feature of each instruction it names (`feat_level`, `level masks`, ASSUMPTIONS A185), read from the rows of its instructions (`instruction site`, `row instruction`).

**Why an operation takes and gives vectors (ASSUMPTIONS A189).** An operation takes and gives its groups as lanes: a parameter of lanes is a vector parameter of LLVM, kept in its slot of lanes at the start (`param given`); a function that gives back lanes (`lfn_gives`) has the vector type as its result. A call names the type of each operand (`kind of operand`: a vector for a slot of lanes, `i64` for a word) and the type it gives back from the slot of its value (`result lanes`), so the call and its callee agree because M lets every call of such an operation into lanes; a call in the last place gives back the type of the function that makes it (`lx_gives`), which the lowering makes a tail call only when the crossings are the same. The function that chooses the variant has the same vector parameters and result and hands them on (`param lane`); a declaration of a function of another module carries its parameters of lanes and its result (`DeclaredFn`).

**Why a group wider than the registers is held as its registers (16 R18, A186; FINDINGS E533).** R18 counts a group of g rows in registers as the set holds them: in a set whose widest register holds r rows, g/r registers. The writer held every slot of lanes as one vector of LLVM, however wide: the copy of the round of AES for 8 rows, in the version for AES alone (registers of 16 bytes), held its 8 rows as one `<128 x i8>`, made from the 16 bytes of each row and picked apart again for each `aesenc`: 8 instructions and 57 shuffles of 128 lanes. LLVM's inliner prices those shuffles high, so it called the copy 26 times a block instead of opening it, and 8 rows a turn ran slower than one (3 100 ns against 1 800 for 4 096 bytes). Now the writer holds a slot in parts of the widest register of the level the function is written for (`register held`; each level of a function with versions is written with its own, `level written`), and every operation on lanes is one instruction with a part for each register (`ll lanes`): each part reads, from its place in the slot, the lanes of its operands it needs (`lanes part`). A row taken out of a group of rows, and two groups joined, read whole registers, so no shuffle is written; a pick across registers reads the registers that hold its lanes (`picked part`). A call loads each part it passes from its place (`crossing loads`), so nothing is joined to cross a call either. Not chosen: leaving the wide vector to LLVM's legalizer, which made the shuffles above; splitting the groups in M or in L, which are the same for every target and do not know the registers of the level a function is written for (A186: each target says how it holds a group); a writer instruction for each part, as layout gives the slot of a value read for the last time to the value made there, so a later part would read lanes an earlier part had stored. The program is still cut into modules by the components of the graph of calls (ADR-0015): the same page built as one module ran at the same speed (8 rows 3 030 ns cut and 3 030 one module, 4 rows 1 410 and 1 430), so the cut was not the cause.

**Why a wide vector crosses a call as its parts (A189).** How LLVM passes a vector depends on the features of the function: on x86-64 a vector of 256 bits is two registers of 128 in a function without AVX and one register of 256 in a function with it. A loop has versions for several levels (FR-COMP-031 point 8), and a version with AVX calling an operation without it read only half of two joined groups (the case of SHA-256 over two blocks gave zeros, found before the change was committed). So a vector crosses a call only up to the width every level passes the same way, a fact of the target (`tg_part_bits`, common/target: 128 bits, the SSE registers of x86-64 v1); a wider one crosses as its parts of that width, in order (`lane parts`): each a parameter of its own, kept at its place in the slot of lanes at the start (`parts kept`); an operand loaded part by part from its place in its slot (`crossing loads`); what a function gives back a structure of the parts (`lanes back text`), taken apart by the caller (`parts out`). A vector of one part is passed as it is. Not chosen: the same features for every function (a variant needs its own), memory for every crossing (a block again), a structure for every vector (the same where one register holds it).

