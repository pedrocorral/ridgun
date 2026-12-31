# llvm.ridgun: function reference

Stage 10 by LLVM (07): L to the IR as data (`LlModule`), one printer. Each function of L is one function of the IR whose slots are `alloca`s that LLVM puts in registers; a function of the program has the calling rule `tailcc` and a call in the last place is `tail call`, so it runs in constant stack; the second entry of a function value, the start of the program and the entries of the runtime use the C rule. The symbols are those of `symbols`; the entries of the runtime are declared once, by the table of `entries`.

## `lib/back/gen/llvm.ridgun` (1790 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `LlVal` | 54 | A word an instruction reads: the word of a slot, or a word known at the link. |
| type `LlCallee` | 57 | What a call reaches: a function by its name, or the code at the address a word holds. |
| type `LlLane` | 61 | An operand of an operation on lanes: lanes of a slot from its lane f, of the kind and number given, or a word, the same in every lane. |
| type `PartOp` | 67 | What a part of an operation on lanes does: the operation, or an instruction of a processor in its form for the bytes of the part. |
| `LanePick` | 77 | A lane picked: its position among the lanes of all the operands, the operand that holds it, the lanes of that one, and its place in them. |
| type `LlPart` | 81 | A part of an operation on lanes: the lanes it gives, from lane f of the slot, of the kind and number given, what it does, and the lanes and words it reads. |
| type `LlIns` | 90 | One instruction: the slot it sets first where it sets one. An operation on lanes is one instruction with its parts (`LlLanes`), so every part is made before any is stored. |
| type `LlEnd` | 112 | How a block ends: a jump, a choice by a comparison, a value given back, a last call (of a symbol, or through a code word: `LlCallee`), a stop the program asks for, no way on (a block no path reaches), or a statement of L with no form here (`LlUnwritten`, with what it lacks), a fault and never code. |
| `LlRare` | 122 | Which of the two ways of a choice few runs take: the first written, the second, or nothing said. |
| `LlMachine` | 126 | The machine a function is written for: the processor of the target, and whether the function may use its instruction of a product with no carries. |
| type `LlBlock` | 128 | A block of a function of the IR: its label, its instructions, how it ends. |
| type `LlFn` | 135 | A function of the IR: its symbol, its calling rule, how many parameters and slots, its blocks, its slots of lanes (each an `alloca` of its vector type). |
| type `LlDeclare` | 148 | A symbol the module uses and does not define: a function with its convention and its number of parameters, or data. |
| type `LlModule` | 154 | A module of the IR: its triple and data layout, the entries of the runtime it declares, its data, its functions, the instructions it defines, the choices it holds (each a word and the function the start calls to fill it, named by the option the choice falls back to), and the widths lanes cross each call in (`CallWidths`). |
| type `CallWidths` | 169 | The widths lanes cross a call in (A189): by symbol, those of the functions that cross in the registers of the set of features they are written for (`cw_wide`); every other in parts of the width every level has (`cw_part`). |
| type `LlWritten` | 173 | What some functions of L are written as: functions, and the choices among them that the start makes: whose each is, and among what, as one function can have two. |
| type `LlMade` | 178 | The blocks made so far, and the open one: its label, its instructions, and whether a path reaches it. |
| `LlFrom` | 184 | What the statements of a function are read with: the table of entries, the slots of lanes, the processor whose instructions it may name (a variant, a version of a round and what is made of one; none for any other function), the lanes the function gives back, the bits of the widest register it holds lanes in (`register held`), the labels whose end is what stands aside (`labels aside`), and the outputs that begin before each `Repeat`, by its label (`scopes opened`). |
| `ll function` | 197 | Lowers one function of the program to its LLVM form, with its blocks, given the processor whose instructions it may name: that of a variant, the target's for a version of a round (its set holds features of that processor, and a variant is opened in it, 16 R18), none for any other. `fn written` gives it, since it knows what it writes. Not chosen: the processor read from the name of the function, as before. A version does not name one, so the variant opened in it was written as a trap that stops the program (FINDINGS E516). Its lanes are held in registers of the bits `register held` gives. |
| `labels aside` | 205 | The labels of the `Block`s that end where what stands aside starts: a way out to one is a way few runs take. |
| `followed aside` | 209 | Those of one list of statements, put with the ones met so far. |
| `starts aside` | 216 | Whether the first of these statements stands aside. |
| `register held` | 227 | The widest register a function written for the features fs holds its lanes in (16 R18: a group of g rows in a set whose widest register holds r rows is g/r registers; A186): that of the widest level the set reaches, or of the widest instruction the function names whose needs the set holds, never narrower than the register every level has (`tg_part_bits`, 07). A group wider is held as its registers, each one part of every operation on it. |
| `register of instruction` | 233 | The bits of the register an instruction reads, when the set holds its needs; else none. |
| `level bits` | 238 | — |
| `params of lanes` | 243 | The parameters of a function that are lanes: its slots of lanes among its first. |
| `param of lanes` | 246 | — |
| `loops stay` | 256 | Whether a function of L is written as one function (`loops taken`): it is, but when it has a loop over the elements of tensors and the target has versions, the loop itself apart (FR-COMP-031 point 8): each loop that can run as a function of its own is taken out into one (`loops apart`). A loop that cannot (it returns, or leaves a block around it) keeps its function, which then has the versions. The rest of a function is one: its code is not copied for each level. It comes before the homes of the slots, as a function taken out has homes of its own. |
| `written once` | 260 | Whether a function has no version of its own: a variant for a processor, and what is written for one set of features (16 R18). |
| `level name` | 296 | — |
| `param lane` | 317 | Parameter k as an operand: its lanes, or its word. |
| `ChoiceOptions` | 342 | A choice: whose it is, among what, its options but the last, in the order they are asked, each with what it needs, and the one it falls back to, which needs nothing. |
| `ll stmts` | 472 | Lowers a list of statements in order, threading the state. |
| `ll stmt` | 476 | Lowers one statement to instructions and block ends of LLVM, opening and closing blocks as the statement needs. |
| `ll scoped` | 505 | What the elements of the `Repeat` at label l say of the outputs that begin there holds from before its first turn. |
| `left label` | 509 | The label of LLVM of the end of a `Block`, where a jump to it goes. |
| `head label` | 513 | The label of LLVM of the head of a `Repeat`, where a turn begins. |
| `jumped label` | 517 | Where the statements go when they are one jump: no block is made for them. |
| `ll chosen` | 526 | An `If`. An arm that is one jump is no block: the test goes there, and what follows the `If` goes on from the other arm. Else each arm is a block, both going on at the block after them; an arm with nothing is that block. The arm that stands aside is said to be rare, so that LLVM moves its code, and what is saved for its call, out of the straight way. |
| `arm aside` | 541 | Whether an arm is a way few runs take: it stands aside, or is a jump to where what stands aside starts. |
| `rare way` | 547 | The way few runs take of two, each told whether it is one: of two such ways neither is the rare one. |
| `ll either` | 553 | The end of a block that goes one way or the other by a condition of L. |
| `ll fitted` | 558 | Statements that run on one of two ways, both going on after them: `asked` ends the open block, given where the way goes that does not run them and where they are; when they are one jump, that is where it goes. |
| `ll opened` | 566 | The block `next` opened, one more counted. |
| `ll put` | 569 | Appends an instruction to the body of the block being made. |
| `ll ended` | 573 | The open block ends with `e`, and the block `next` opens. One no path reaches, with nothing in it, is not written. One no path reaches, with nothing in it, is not written. One no path reaches, with nothing in it, is not written. One no path reaches, with nothing in it, is not written. One no path reaches, with nothing in it, is not written. |
| `ll dead` | 579 | The open block ends with `e`; what follows in the same list is in a block no path reaches. |
| `ll set` | 583 | The LLVM instruction for an assignment expression (plain, arithmetic, load or comparison). |
| `ll lanes` | 603 | An operation on lanes into slot k, which holds lanes (the verifier of L says so of every one), as its parts, one for each register of the function the lanes take (`lane parts`, 16 R18): each part reads the lanes of its operands it gives (`lanes part`). A part with nothing to read it from, with operands its operation is not written from (`part formed`), or an instruction with no form for its bytes or no processor known, makes the block end as `LlUnwritten`. |
| `lanes formed` | 614 | Whether an operation on lanes has the operands its text is written from (`lanes text`): how many, and which are lanes; every position of a pick inside its operands. |
| `lanes form` | 621 | The form of an operation on what it is given: how many, and which are lanes. An instruction has its form by its row, and lanes are written by a statement of their own. |
| `row on lanes` | 636 | — |
| `picks form` | 642 | A pick when every position is found. |
| `lanes part` | 666 | Part (f, c) of an operation giving lanes l from the operands ys: an instruction of a processor by its row of the registry, in its form for the bytes of the part (`instruction at`), each group the same bytes of the operand (stage 5 checked the groups are the same bytes); a reading of the same bytes as lanes of another kind, the same; a pick, from the parts of its operands that hold the lanes it picks (`picked part`); words given, those of its lanes; any other operation, the same lanes of each operand. |
| `items within` | 680 | Items f to f + c - 1 of a list. |
| `lanes read` | 684 | The same lanes (f, c) of an operand; a word as it is. |
| `bytes as lanes` | 691 | The same bytes as lanes (f, c) of kind el, as lanes of the operand's kind; none when they are not whole lanes of it. |
| `lanes found` | 703 | Every operand found, or none. |
| `picked part` | 713 | Part (f, l) of a pick at the positions ps of the lanes of the operands, one after the other: each lane is read in the part of its operand that holds it (`lane parts`); those parts are the operands of the part, in the order first read, and each lane is picked by its place among their lanes. None when a position is past the operands. A join of two groups and a row taken out of a group read whole registers and pick nothing across them. |
| `pick source` | 723 | The part of an operand that holds position q of the lanes of the operands, and the place of the lane in it. |
| `window picked` | 734 | A lane picked from part w at place i: the parts read so far, with w added when it is new, and the place of the lane among their lanes. |
| `window place` | 740 | The first lane of part w among the lanes of the parts read, when it is one of them. |
| `window lanes` | 747 | The number of lanes of parts. |
| `lane count` | 750 | — |
| `result lanes` | 756 | The lanes a call gives back into slot r: those of the slot, when it holds lanes. |
| `ll lane` | 761 | — |
| `ll val` | 768 | The LLVM value of an operand: a slot, a number or the address of a symbol. |
| `program start` | 776 | The start the runtime calls (C, no operand): it makes every choice of the program, cs, each once, then calls the program's `main`. |
| `start held` | 784 | A module with the start beside what it holds: `main` and the choices of the program that the module does not hold are declared. |
| `module holds` | 792 | The symbols a module defines or declares. |
| `name held` | 798 | A name among those held. |
| `declare symbol` | 801 | The symbol a declaration names. |
| `LlWhole` | 810 | What every module of a program reads of the whole of it: the entries, the target, the widths lanes cross each call in, the variants of each function and how each symbol is declared. It is made once for the program (`whole told`): made again for each module, a program of n parts read itself n times. |
| `whole told` | 813 | That, made once from the words of the program. |
| `ll module` | 819 | The module of some functions of the program, their loops taken out and their slots in homes, with the data given beside them: what its functions and its data name and it does not define is declared, the runtime's entries by their table and the program's functions by their number of parameters. What it reads of the whole program is given (`LlWhole`), made once for all the modules: made again in each, a program of n parts read itself n times (FINDINGS E722). |
| `known symbols` | 833 | Every symbol the program may use, with how it is declared. |
| `declared among` | 841 | A declaration put among those a program may use, by the text of its name. |
| `entry declared` | 844 | Adds the external declaration of an entry of the runtime to a table by its symbol. |
| `declared once` | 849 | The symbols used and not held, each declared once, in the order first used. A symbol nothing declares is left to the link, which names it. |
| `declares made` | 852 | The declarations collected so far, without the seen set. |
| `declared if new` | 855 | Adds the declaration of a symbol once, skipping symbols already seen. |
| `fn symbols` | 861 | The symbols a function names: what it calls and the addresses it takes. |
| `ins symbols` | 865 | The symbols that an instruction refers to. |
| `lane symbols` | 888 | — |
| `part symbols` | 884 | — |
| `lane symbol` | 891 | — |
| `index outside symbol` | 897 | The entry that stops the run at a place outside a tensor. |
| `intrinsics declared` | 901 | The intrinsics on vectors the functions call, each declared once, in the order first called. |
| `text once` | 908 | — |
| `ins intrinsics` | 915 | The intrinsic an instruction calls on vectors, declared: a rotation of lanes, the test of the places of a look-up, an instruction of a processor, where scopes begin. |
| `part intrinsics` | 921 | The intrinsic a part calls on vectors: a rotation of the lanes of the part, the test of the places of a look-up, the form of an instruction for the bytes of the part. |
| `funnel declared` | 931 | — |
| `end symbols` | 934 | The symbols that a block end refers to. |
| `val symbols` | 944 | The symbols that a list of values refers to. |
| `val symbol` | 947 | The symbol that a value refers to, as a list of zero or one. |
| `module text` | 954 | The text of a whole LLVM module: layout, triple, declarations, data and functions, the metadata of each numbered after the functions before it (`fns text`). |
| `rare weights` | 971 | What a choice says of the way few runs take, each a metadata of the module: the weights LLVM itself gives a way that is not expected. It moves that way's code after the rest and gives no register of the straight way for it; it changes no result, so a way said rare that every run takes is only slower. |
| `rare text` | 978 | The words after a choice whose first or second way few runs take. |
| `rare turned` | 985 | The same way of a choice written the other way round. |
| `lanes type` | 993 | The lanes an instruction reads and writes, and the intrinsic of LLVM that names it. |
| `intrinsic name` | 996 | — |
| `intrinsic prefix` | 999 | — |
| `operand type` | 1003 | — |
| `processor declares` | 1018 | The instruction of a product with no carries of a processor, and what gives the record of a thread where that is no memory. |
| `carryless there` | 1025 | Whether a function told these features of its processor may use the instruction of a product with no carries. |
| `conv word` | 1031 | The calling convention word of LLVM for a link convention. |
| `declare text` | 1038 | The LLVM text of a declaration of an external function, its lanes in the width its calls cross in (`width of call`), or of a datum. |
| `data text` | 1046 | The LLVM text of a constant of words and bytes. |
| `slot text` | 1054 | The slot of a choice: a word of this module, written once by the start. |
| `word kinds` | 1058 | The kind of n words. |
| `array kind` | 1062 | The type of a byte array of a given length, none when empty. |
| `array value` | 1066 | The constant of a byte array as an escaped string, none when empty. |
| `escaped bytes` | 1072 | The bytes of a text as LLVM writes them in `c"..."`: a byte that is a printable character other than the quote and the backslash as itself, any other as a backslash and two hex digits. |
| `escaped byte` | 1075 | A byte as itself when it is printable and safe, otherwise as a backslash and two hex digits. |
| `const text` | 1080 | The LLVM constant text of a word: a number or the address of a symbol with an offset. |
| `fn scoped` | 1087 | The text of a function whose scopes are worked out |
| `marks text` | 1108 | The words of marks before the code of a function value, the first last, after a word more when their number is odd: the code after them starts at a multiple of 16, as every function. |
| `fns text` | 1116 | The functions of a module, each with the metadata of its blocks numbered from the first number the functions before it leave; the first ones are the module's own (`rare weights`). |
| `element bases` | 1127 | The slots an element is read or written from (16 R14): each holds the address of the data of a tensor and has beside its word the address as a pointer, made each time the slot is set and nowhere else, so every element is a step from one pointer LLVM can follow. Not chosen: the word turned into an address at each read (`inttoptr`), which LLVM cannot follow through a loop and writes one lane at a time (FINDINGS E529); every slot typed as a pointer (the slots of L hold words, `lfn_ptrs` says which hold blocks, not interior addresses). |
| `ins base` | 1130 | The slot an element is read or written from, and the slot a row of lanes is read from (`part base`). |
| `part base` | 1140 | The slot a row of lanes is read from: its address is a pointer as an element's is. |
| `ins dest` | 1146 | The slot an instruction sets, if it sets a word. |
| `address kept` | 1162 | After an instruction: the pointer of the slot it set, when an element is read from that slot. |
| `slot address` | 1168 | The word of slot k as a pointer into its pointer slot. |
| `base text` | 1177 | The address an element is a step from: the pointer of its slot, or a symbol, then the bytes after it. |
| `ScopesAt` | 1191 | What the scopes of a function are written with: the first number of metadata it has, and its scopes in the order they begin. |
| `scopes opened` | 1194 | The outputs whose elements lie all in one `Repeat`, by the label of the innermost that holds them. Of any other nothing is said, which is right of every element. |
| `ScopesSeen` | 1200 | What a walk of statements met: how many elements name each output that has not begun, and those that begin at each label. |
| `scopes walked` | 1203 | One statement after those met: what it names itself, then the statements inside it, which are fewer. |
| `scopes begun` | 1211 | What a `Repeat` holds whole begins at it, and is named no more to what is around it. |
| `scopes named` | 1222 | The outputs the element of a statement names. |
| `fn scopes` | 1229 | The loops of a function that make a block nobody else holds, each once, in the order their elements are first read or written (16 R9). Each is a scope of LLVM in a domain of the function: an element of the block a loop makes is in its scope, an element read beside it is not, so LLVM knows the two are not one place and writes the loop for several lanes without a test at run time. |
| `ins scopes` | 1232 | — |
| `scopes count` | 1238 | The numbers of metadata the scopes of a function take: its domain, then one for each. |
| `reach meta` | 1244 | What an element read or written says of the block it is in: `!alias.scope` in the block the loop makes, `!noalias` beside it, nothing for any block or for one that is no scope of the function. |
| `scope meta` | 1247 | The word that puts an element in a scope or beside it; nothing for a block that is no scope of the function |
| `scope list` | 1253 | Some scopes of a function as a list of metadata. |
| `scopes text` | 1259 | The metadata of the scopes of a function, after its text. |
| `param given` | 1271 | Parameter k kept in its slot: lanes in their slot of lanes, each part at its place; a word in its slot. |
| `PartWritten` | 1278 | A module as text, and the choices it holds, which the start makes. |
| `module written` | 1281 | A module written, with what of it has no form: a build of it ends there, and a dump shows it where it stands. |
| `module faults` | 1285 | What stage 10 has no form for in the functions of a module, each with the symbol of its function; the stage then gives an internal error for each, and no program. |
| `record unmade` | 1291 | Only a processor whose instructions are known has a way to its record (`record text`). |
| `end unwritten` | 1298 | The fault of the end of a block: what an `LlUnwritten` says it lacks. |
| `unwritten text` | 1305 | The text of what has no form: a comment that sets nothing and ends no block, which LLVM refuses. It is said beside the text (`module written`), so no build runs a tool on it. |
| `call widths` | 1317 | The widths lanes cross the calls of the program in (16 R18, A189): a function written for a set of features (`link set`) crosses in the register that set holds (`set width`), unless it is kept in parts of `tg_part_bits`: it has no set, or it is reached, over the last calls that give lanes in parts (`last called`, `tails joined`) followed both ways (`closure from`), from a function met from another set (`links met`). Made once for the program, as a caller and its callee may lie in two modules; the cost is the calls and the last calls times the logarithm of the functions. |
| `set noted` | 1328 | The functions written for one set of features, each with its set, by the key of its name; and the set of the function at a link. |
| `link set` | 1333 | The set of features a function of a link name is written for (`set written for`); none for any other link. |
| `links met` | 1343 | The functions a statement shows to code that may have other features: one called that is written for another set, one whose address is taken (`address named`), and the function itself when it gives back in parts the lanes a function reached through a value gives. |
| `link called` | 1352 | The function a statement calls by its name. |
| `address named` | 1358 | The function whose address an operand takes. |
| `gives in parts` | 1364 | Whether what a function gives back is lanes of more than one part: only then must a last call and the function have one width. |
| `last called` | 1370 | The function a statement ends its own with, when that gives back the lanes in parts the function called gives. |
| `tails joined` | 1376 | Two functions a last call joins, each put among those joined to the other. |
| `set width` | 1380 | The width a function crosses in, kept when it is written for a set and not kept in parts: the register of the set alone, the same on both sides of every call. |
| `width of call` | 1387 | The width the lanes of a call cross in: the callee's, by its symbol; a call through an address in parts. |
| `lane parts` | 1400 | A vector crosses a call the same way in every version of a target only while it is no wider than the register every level of its processor has (`tg_part_bits`, 07): on x86-64 a vector of 256 bits is passed in two registers of 128 by a version without AVX and in one of 256 by a version with it, so a call between versions of two levels would read half of it. A wider vector crosses as its parts of that width, in order: each a parameter of its own, and what a function gives back a structure of them. One part is the vector itself. |
| `part width` | 1406 | The lanes of one part: those of `bits` bits, at least one. |
| `lanes of part` | 1413 | Part q of parts of w lanes of n: its first lane and its number of lanes, the last the rest. |
| `crossing type` | 1419 | The type a value given back crosses a call as: a word, a vector, or the structure of its parts. |
| `lanes crossing type` | 1424 | The type a group crosses a call as: a vector when it is one part, else the structure of its parts. |
| `param crossing type` | 1431 | The types a parameter crosses a call as: a word, or the vector of each part. |
| `param text` | 1438 | Parameter k as the header names it: a word, or each part of its lanes, `%a` k, then `.` q when it has several. |
| `part name` | 1447 | The name of part q of the value `v` of `count` parts: the value itself when it is one. |
| `parts kept` | 1453 | The parts named `v` written into the slot of lanes k, each at the place of its first lane. |
| `part kept` | 1459 | One part of a group written into the slot, at the place of its first lane. |
| `lanes back text` | 1466 | The lanes given back, operand 0 of instruction p: the vector, or the structure of its parts. |
| `part put` | 1477 | One part of a group put into the structure given back. |
| `structure before` | 1481 | The structure part q is put into: none yet for the first part, else the one with the parts before. |
| `kind of operand` | 1487 | The type of an operand. |
| `vector type` | 1492 | — |
| `vector suffix` | 1495 | — |
| `framed text` | 1500 | The blocks of the frame of a function (`LlFrame`, set into slot k), each laid in its first block with the other slots so that LLVM lays it in the frame once; its address is taken where it is set. |
| `frame laid` | 1503 | — |
| `block text` | 1518 | A block: the jump into it from the first block (for the first only), its label, its instructions, its end. Instruction j of block b names its temporaries `b.j`, its end `b.e`. A call crosses in the callee's width, lanes given back in the function's own. |
| `entered from` | 1525 | A branch to a label for the start block (index 0), otherwise nothing. |
| `loads of` | 1530 | The loads of the operands that are slots: operand j of instruction p is `%v` p `.` j. |
| `slot load` | 1533 | The load of a slot value into a temporary, nothing for a constant. |
| `val text` | 1538 | The LLVM text of a value: a loaded temporary for a slot, a constant otherwise. |
| `args text` | 1543 | The text of the arguments of a call, each as a 64-bit value. |
| `operand passed text` | 1547 | Operand j of a call: a word, or its lanes, each part when they are several. |
| `slot stored` | 1554 | The store of a value into a slot. |
| `ins text` | 1558 | The LLVM text of one instruction, with its loads of slots and its stores of results; a call in the width of its callee (`width of call`). |
| `record text` | 1598 | The address of the record of the calling thread. The register of a thread holds it: x86-64 reads memory by that register and not the register itself, so the record holds its own address; ARM64 reads the register. A target that names no processor has no form of it (`record unmade`). |
| `lane part text` | 1612 | Each part of an operation (`%r` p for part p): each operand that is lanes loaded from its place in its slot (`%v` p `.` j), a word as it is; then each part stored at its place in the slot of the operation, after every part is made, as the slot may be one the operation reads. |
| `part op text` | 1615 | — |
| `part stored` | 1629 | — |
| `lane loads` | 1635 | — |
| `lane load` | 1638 | — |
| `lanes loaded` | 1644 | Lanes (el, c) from lane f of the slot of lanes k, loaded as one vector named v. |
| `crossing loads` | 1652 | The operands of a call, each loaded: a word; lanes as the parts they cross a call in (`lane parts`, A189), each from its place in the slot (`%v` p `.` j `.` q), or as one vector (`%v` p `.` j). No vector is joined or taken apart. |
| `crossing load` | 1655 | — |
| `lane text` | 1662 | — |
| `looked text` | 1670 | A look-up: the places, lanes of kind g, as words; unless the count is past every place their kind holds, the run stops when one is not below it; then each element read at its place from the first element a. |
| `look check` | 1686 | The places in `%x` p checked below the count: none when the count is past every place; else the run stops at the first block when one is not below it. |
| `count past` | 1702 | Whether count c is a number past every place a lane of kind g holds: g has no sign and fewer than 64 bits. |
| `lane widening` | 1708 | A lane of kind g as a word: extended by its sign or with zeros; a word as it is. |
| `picked text` | 1716 | A pick: one vector, or two of the same lanes, shuffled by the positions; else lane by lane, each from the operand whose lanes hold its position. |
| `pick lane` | 1728 | Lane i of a pick, position q: the lane of the operand whose lanes hold it (`pick name` names it). |
| `lane holder` | 649 | The operand j whose lanes hold position q, its lanes and the place of q in them. |
| `lane sought` | 653 | The same among the operands from the j-th on, r lanes after the first of that one. |
| `each operand` | 1733 | An operand of a row at each lane: a vector of the lanes as it is; a word cut to the kind and put in every lane. |
| `each text` | 1748 | A row of the table of scalar operations at each lane: on the vectors where LLVM has the operation on them (a shift and a rotation count modulo the width, as `row text` does); else lane by lane, each lane a word and the row written as `row text` writes it. |
| `lanes by row` | 1776 | A row LLVM has no operation on vectors for, lane by lane, the lanes then built (`lanes built`). |
| `operand pair` | 1782 | The two operands of a row (one: itself twice). |
| `lane row text` | 1789 | Lane i of a row written on words: each operand's lane as a word, the row as `row text` writes it (its names after p and the lane), its word cut back to the kind. |
| `lane width` | 1802 | The bytes of a lane and whether it has a sign: a lane is a whole number, one of a kind that is none the 64 bits of its word. |
| `lanes constant` | 1808 | The same number in every lane, as a constant of the vector type. |
| `cut text` | 1813 | A cut of each lane to the kind: of lanes of another width, truncated or extended by their sign; of the same width, the same bits; a word, cut and put in every lane. |
| `width cast` | 1824 | — |
| `given text` | 1833 | Words given, one for each lane: each word once (`given words`; one slot read in several lanes is one word, `lane key`), cut to the kind, the lanes built of them (`lanes built`). |
| `lane key` | 1842 | What a lane given holds, as a text equal for equal words: a slot by its number, a number by its text, lanes by their place among the operands. |
| `lanes built` | 1853 | The vector `%r` p of the values named, one a lane: each value once, put lane by lane into pieces of 16 bytes, the pieces joined by halves, then one shuffle that sets each lane from its value. |
| `GivenWords` | 1869 | The values of the lanes, each once in the order first met; for each lane, in order, the place of its value among them; and that place by the key of the value. |
| `given words` | 1872 | The values given, one for each lane, each with its key: two lanes of one key hold one value. |
| `word noted` | 1875 | — |
| `piece lanes` | 1883 | The lanes of kind el in 16 bytes. |
| `pieces for` | 1887 | The fewest pieces of m lanes, a power of two from k, that hold d values. |
| `piece put` | 1894 | Piece q: the values q * m on, one a lane, into `%pc` p `.` q `.` m; a lane past them is poison. |
| `piece count` | 1898 | The values piece q holds, of d, m a piece. |
| `lane put` | 1904 | — |
| `lane before` | 1909 | — |
| `halves joined` | 1916 | Vectors of w lanes joined two by two until one is left: the text, and the name of the one; a vector of no part holds nothing given. |
| `by twos` | 1927 | Names two by two; the last of an odd number is beside a vector that holds nothing. |
| `half joined` | 1933 | — |
| `cpu text` | 1943 | An instruction of a processor: each group as the lanes the instruction reads (the same bytes, which stage 5 checked), each immediate the number written in the source, the intrinsic called, its value as the lanes of the slot. |
| `cpu operand` | 1952 | — |
| `kind as word` | 2072 | A value of w bits as a word. |
| `product in runtime` | 2097 | The entry of the runtime that gives a half of the product where the processor has no instruction for it. |
| `address text` | 2130 | A word in memory: the address as a pointer, then the bytes after it. |
| `element text` | 2123 | The address of the element at index i past the address: a step of elements of its kind from it (`getelementptr`), so LLVM follows the address of the data from one element to the next; the address itself at index 0. |
| `arith text` | 2136 | An operation: a shift takes the low six bits of its count, so no count gives poison. |
| `cond word` | 2152 | The LLVM comparison word of a condition. |
| `call text` | 2164 | A call: the loads of its arguments (`crossing loads`) and of the code it reaches (operand after the arguments), the call, the slot that gets its result. |
| `callee lanes` | 2172 | The values a callee is read from, each as an operand of the call. |
| `callee vals` | 2175 | The values a callee needs loaded: the pointer of a call by value, none by name. |
| `code text` | 2181 | The code a call by value reaches: the word, operand j, as a pointer. |
| `reached text` | 2186 | The text naming the callee: the symbol or the temporary holding the pointer. |
| `result stored` | 2191 | Stores the result of a call into its slot, nothing when it has none. |
| `parts out` | 2199 | The parts of the structure `%r` p a call gave back, each taken out as `%r` p `.` q. |
| `end text` | 2207 | The LLVM text of the end of a block: branch, conditional branch, return (lanes in the function's own width), a last call (`last call text`), trap or unreachable. |
| `fits text` | 2226 | The operation of LLVM that gives a result with whether it did not fit: `%r` p the one, `%c` p the other. |
| `fit intrinsic` | 2233 | The operation of LLVM that gives a result and whether it wrapped, which is the overflow flag of the processor. |
| `fit pair` | 2240 | What such an operation gives: the word and the truth. |
| `last call text` | 2243 | A call that ends a function: a tail call, its operands in the callee's width, what it gives given back as it comes. `call widths` gives the two one width when that is lanes in parts; were it not so, LLVM would refuse the `ret`, whose type is the function's own. |

When you change a function, change its row.

## Elements, scalar rows and the versions by processor (FR-COMP-031 points 3, 8, 9)

**Why the address of the data is a pointer once, and the block a loop makes a scope (16 R9, R14, the design session's order of 2026-12-21).** An element is `getelementptr` of its kind from a pointer (`element text`, `base text`); the pointer of a slot an element is read from is made where the slot is set (`address kept`), so LLVM follows one address through the loop, moves it out, and writes the loop for several lanes. A row of lanes is read the same way (FINDINGS E502): L gives the read the address of the data and the number of the first element of the row (`OnLanes LanesRead [a, i]`, back/lir/layout `row stride`), and the read is `getelementptr` of its kind from the pointer of the slot of the address (`part base`). A row read as the word of its address plus the bytes of the row, turned into an address at the read, was 19 `inttoptr` and 17 adds in the block of SHA-256 where main's compiler had one pointer and its steps: as many loads, but LLVM could not see that the rows lie in one block, and the block ran 4 % slower. The block a loop makes is held by nobody else (the entry gives it `fresh`): its elements are in a scope of LLVM and the reads of the loop are not (`fn scopes`, `reach meta`), so no test at run time asks whether the two are one place. Not chosen: `inttoptr` at each read (LLVM cannot follow it: the product ran one element at a time, the sum by masked gathers, FINDINGS E529); `noalias` on the parameters of the function of a loop (it takes a block of words); scopes for a block that is not new (law 5: said from `fresh` and from nothing else).

**Why.** LLVM has every row of the table: an element is `load`/`store` of `i8` … `i64` or `double` widened or cut (`sext`, `zext`, `trunc`); a row works at the width of its kind and widens back (`fshl`/`fshr` for the rotations, the product of the zero-widened halves for `mulhi`, `llvm.x86.pclmulqdq` for `clmul` when the version has `+pclmul`, else `rg_clmul_soft`; `/` and `%` select 0 for a divisor of 0 and the negation for -1 before `sdiv`/`srem`). A function that reads or writes elements is written once for each version of the target (`.v2`, `.v3`, `.v4`, each with its `target-features`), and its own name chooses among them at each call by the word of features the runtime found once (`cpu word`, word 0: a bit for each level up to the lower of what the processor has and `RIDGUN_CPU`), with a call in the last place. Not chosen: a choice at the start of the program that patches calls (code written at run time), one version for the oldest processor (the vectors of the loops left unused).

| Function or type | File | Line | What it does |
|---|---|---|---|
| `LlIns` | llvm.ridgun | 72 | One instruction: the slot it sets first where it sets one. |
| `LlFn` | llvm.ridgun | 86 | A function: its symbol, its rule, its parameters, its slots, the features of the processors its version is for (empty: every x86-64), its blocks. |
| `ll versions` | llvm.ridgun | 162 | A function with the loops taken out of it, each in its versions: a version for each level under its symbol and the number, and the function that chooses. |
| `versions made` | llvm.ridgun | 171 | The function in each version: written for each level, its lanes held in the registers of that level. |
| `level written` | llvm.ridgun | 177 | The function written for level v, its lanes held in the registers of v (`register held`), named and told the features of v (`version of`). |
| `versions chosen` | llvm.ridgun | 181 | The versions and their choice: the highest the processor has first, the plain one last. |
| `both written` | llvm.ridgun | 185 | — |
| `version option` | llvm.ridgun | 188 | — |
| `version of` | llvm.ridgun | 191 | — |
| `choice written` | llvm.ridgun | 200 | Functions with a choice among options (06: chosen once at start, a table of the runtime filled from the attributes): the functions fs, the function under the symbol of f, and the choice the start makes. |
| `chooser of` | llvm.ridgun | 206 | The function under the symbol: the address of the option the start chose, read from the slot of the choice, given every parameter, in the last place. A call reads one word and calls nothing of the runtime. |
| `choice made` | llvm.ridgun | 221 | The choice the start makes once, before `main`: the first option whose needs the processor has, else the one it falls back to, its address kept in the slot of the choice. A need is a mask of one word of the features the runtime found when the program started (`rg_cpu_word`); an option with no need is taken. |
| `chosen blocks` | llvm.ridgun | 225 | Option j: its needs tested from block `c{j}`, its address kept in block `v{j}`; past the options, the one the choice falls back to. |
| `chosen store` | llvm.ridgun | 231 | Block b: the address of option g kept in the slot of a choice. |
| `chosen slot` | llvm.ridgun | 235 | The word that holds the address the choice made. |
| `need blocks` | llvm.ridgun | 243 | Need i of option j: its word read into slot 0, its bits kept in slot 1; all of them set goes to the next need, else to the next option; past the last need, the option. |
| `need label` | llvm.ridgun | 248 | — |
| `variants by sym` | llvm.ridgun | 264 | — |
| `variants found` | llvm.ridgun | 256 | The variants, by the symbol of their function and their place in the order written: stage 8 left only those the target runs (`variants run`, 16 R18), so the writer chooses none out. |
| `variant found` | llvm.ridgun | 259 | — |
| `fn written` | llvm.ridgun | 274 | A function as the target writes it: a variant, told the features of what it names (stage 8 left only those the target runs, 16 R18); a function with variants, its portable definition under its own symbol and the choice under the symbol; a version of a round, or what is made of one, once, told the features of the widest level its set holds and of the instructions opened in it (no choice in a round, no versions of a version); any other, in its versions. |
| `portable written` | llvm.ridgun | 283 | — |
| `portable named` | llvm.ridgun | 295 | What the portable definition is written as: the function under its symbol takes the name of that definition, and its versions keep theirs. |
| `variant option` | llvm.ridgun | 300 | — |
| `variant features` | llvm.ridgun | 304 | The features LLVM is told a variant has: every need of each instruction it names, as it runs (a form for several groups needs AES-NI and VAES), each once. |
| `features listed` | llvm.ridgun | 308 | Features for LLVM, each once, in the order of their names. |
| `version features` | llvm.ridgun | 315 | The features LLVM is told a version of a round has (16 R18): those of the widest level its set holds, and every feature of the instructions of its processor whose masks the set holds (`set features`): a version runs only where its set does, and the versions of one set, which call one another, are told the same, so LLVM may open one in another (FINDINGS E534). |
| `level features` | llvm.ridgun | 318 | The features of a level, when the set holds one. |
| `set features` | llvm.ridgun | 323 | The features of the instructions of processor c, and of their forms, whose masks the set fs holds. |
| `need held` | llvm.ridgun | 327 | — |
| `processor needs` | llvm.ridgun | 333 | The needs of the instructions of processor c and of their forms for several groups. |
| `opened instructions` | llvm.ridgun | 337 | The instructions of the processor a function names, none when it has no processor. |
| `variant instructions` | llvm.ridgun | 343 | The instructions of processor c a function calls, each as it runs on the lanes of its slot (`instruction at`): its form for several groups where a turn of several rows wrote it so. |
| `instruction site` | llvm.ridgun | 346 | — |
| `row declares` | llvm.ridgun | 728 | What the rows of the table of scalar operations call: the rotations of each width, the bit by bit product with no carries of the runtime, and what the processor of the target has beside. |
| `features text` | llvm.ridgun | 1133 | — |
| `elem type` | llvm.ridgun | 1520 | The type of the machine of an element kind, its alignment. |
| `elem narrow` | llvm.ridgun | 1532 | — |
| `widened text` | llvm.ridgun | 1539 | x, of the type of the kind, as the word of an element: extended with its sign or with zeros. |
| `narrowed text` | llvm.ridgun | 1550 | The word x of an element as the type of its kind. |
| `order word` | llvm.ridgun | 1596 | The comparison of words of an order: signed, as every element is extended to a signed word. |
| `divided text` | llvm.ridgun | 1607 | A division of the words a and b into `%q`: by 1 where b is 0 or -1, then 0 where b is 0, and where it is -1 the negation (a quotient) or 0 (a remainder). |
| `minus text` | llvm.ridgun | 1613 | — |
| `fit text` | llvm.ridgun | 1618 | The word `%w` cut to the width of the kind into `%r`. |
| `carryless text` | llvm.ridgun | 1627 | The product with no carries of `%a` and `%b` into `%w`, of the type of the kind: by the instruction when the version has it, else bit by bit in the runtime. Below 64 bits the whole product fits in the low word: the low half is its low bits, the high half the bits past the width. |
| `product made` | llvm.ridgun | 1646 | The product as two words: by the instruction (one vector), or by nothing before the calls. |
| `product half` | llvm.ridgun | 1652 | — |
| `real row text` | llvm.ridgun | 1660 | An operation on Reals: the words as doubles, the operation, the bits of the result; a comparison is ordered (False when either is not a number), but `!=`, which is True then. |

**Why the loop, and not its function, has the versions.** FR-COMP-031 point 8 asks for the loop itself in three versions. A function with a loop over elements was copied whole for each level, with every statement around the loop: a function of 1 600 values read after one loop of 16 elements was three functions of 1 600 values, and the AVX-512 copy went through `X86 Domain Reassignment`, 65 % of `llc` and growing ×3.4 when the function doubled (37 s at 1 600 values). Now the smallest statement around each loop that can run alone is taken out into a function of its own (`loops apart`), which has the versions; the rest of the function is one. The slots the loop touches go through a block of words: the caller writes them, the loop reads them into its own slots and writes them back, so the loop runs on the same values in the same order as in place, and LLVM keeps the slots of the loop in registers inside its function. The block lies in the frame of the function, as large as its largest call (L's `FrameBlock`, set at the start of the function, its `alloca` laid in the entry by `framed text`): a call of a loop reserves nothing, also in a round (16 R12) that calls a loop each time; a block of the heap for each call cost a reservation and a release each time round (E424). A loop that returns or leaves a block around it cannot run alone and keeps its function, which then has the versions. Not chosen: the versions chosen by the size of a function (one path, FR-COMP-047), the slots passed by their addresses (the caller would keep every slot the loop touches in memory), the values as parameters and a tuple given back (a value made for each loop that writes more than one slot, where the block is one).


## The variants of `arch` functions (FR-COMP-034 points 2, 4, 6 and 8)

**Why.** M is the same for every target, so each variant of an `arch` function reaches the back end as a function of its own whose name carries its place in the order written, its processor and the number of groups it takes at once (`VariantOf s k c n`); the facts come from the `Attrs` once, in the lowering, and travel with the function through L and the link of modules. Stage 8 leaves only the variants of the processor of the target that take one group at a time (`variants run`, 16 R18), so the writer of LLVM writes each it is given (`variants found`): the portable definition is written under a symbol of its own (`.portable`), and the symbol of the function reads the choice (`chooser of`, the same shape as the choice of the versions of a loop): the first variant, in the order written, whose needs the processor has, else the portable definition (point 4). What a variant needs is read from what it calls: bit 0 of word 0 (variants may run, cleared by `RIDGUN_CPU=2`) and, for each instruction it names, the bit of its feature (`variant needs`); LLVM is told those features on the variant (`variant features`), where its intrinsics are called. A variant of another processor is not written (point 8). A variant that takes several groups at once is not written either: it is for the loop that takes several rows a turn (point 6), which the new line does not make yet (FINDINGS E500). The encoder and the WebAssembly writer drop every variant (`portable words`), so they run the portable definitions.

**Why a choice is made once at start and a call reads one word (06, FR-COMP-047 point 6; FINDINGS E504).** 06 says the variant that runs is chosen once at start, a table of the runtime filled from the `Attrs`. The function under the symbol asked the runtime for each word of features at every call (`rg_cpu_word`, which tested whether the words were found yet) and then jumped to the option: a call of the runtime in each call of a known function, about 3 600 in a page of AES in counter mode. Now each choice is a word of its module (`slot text`, named by the option it falls back to: `chosen slot`) and a function that fills it (`choice made`, `chosen blocks`, `chosen store`, `need blocks`); the start the runtime calls (`program start`) calls the function of every choice of the program, which the part that holds `main` declares when another part holds it (`start held`; the parts give their choices, `llm_chosen`), and then `main`; the runtime finds the words of features once, before that start (`rg_cpu_find`), with no test at each read. The function under the symbol reads the word and calls its address in the last place: one load and a jump, nothing of the runtime. The versions of a loop take the same shape. Why not the others: a test in each call of whether the choice is made keeps a branch and a lazy state 06 does not have; a choice in the runtime by name (a table the runtime fills by symbol) would need the runtime to know the symbols of the program; ifuncs of the system need the relocations that a program with no C library does not apply.

**Why a group is a vector of LLVM and an instruction its intrinsic (ASSUMPTIONS A186, FR-COMP-047 points 1, 3 and 6; FINDINGS E501).** L carries a group as a slot of lanes (`lfn_lanes`: the kind of element and the number of lanes) and the operations on lanes (`OnLanes`), the same on every target; this writer is the one that holds lanes as vectors (`lanes held`, common/target: `InVectors`), so each slot of lanes is an `alloca` of its vector type, `<n x iW>`, read and written by the registers of the function's level (`vector type`, `register held`), which LLVM puts in registers. Each operation is one instruction or a few on the vectors (`ll lanes`, `lanes text`): a row read whole is one load of the vector at its offset (`lane loads`), lanes stored are one store (`LlStoreLanes`); a row of the table is the same instruction on vectors where LLVM has one (`lanes by row`: add, xor, the shifts, a rotation by the funnel shift `llvm.fshl`/`llvm.fshr` declared once, `funnel declared`), and lane by lane where it has none (`each operand`: the high half of a product, the products without carry, the division by a value that may be 0); a word given to every lane is put in lane 0 and spread by a shuffle; a pick is one `shufflevector` of the positions the source writes; a conversion of widths is a `bitcast` of the same bits to another vector type (`width cast`), a cut a `trunc` of each lane; a look-up reads each lane as an index and loads the element at it, checked below the count of the table only when the count is below the largest index a lane of its kind may hold (`look check`: a byte indexing a table of 256 needs none, `index outside symbol` otherwise). An instruction of a processor (`LlCpu`) is the intrinsic of LLVM that names it, called on its groups bitcast to the lanes it reads, its immediate the number written in the source as an `i8`, and its result bitcast back (`cpu text`); the intrinsic is declared once in the module (`intrinsics declared`, `text once`). Nothing of the runtime is called for a group or an instruction. Why not the others: the instruction defined as a function of the module from its row, reading its groups at addresses and storing at the first (A184, the line before this change), kept every group in memory and made a tensor for each conversion and each row (E501: 89 ns and 265 ns of a round of 10); a switch over the values of an immediate is not needed when the immediate is a number of the source (stage 5 refuses any other, A186); vectors written only in the variants would leave the portable definition on blocks (the design session widened A186: one form in every variant and in the portable definition). What a variant needs still includes the level that holds the feature of each instruction it names (`feat_level`, `level masks`, ASSUMPTIONS A185), read from the rows of its instructions (`instruction site`, `row instruction`).

**Why a vector of words is built in pieces of 16 bytes (FINDINGS E547).** A lane goes into the first 16 bytes of a register by one instruction; past them x64 takes the 16 bytes out and puts them back, so a vector built lane by lane (`insertelement` on the whole vector, one lane after the other) is a chain of three instructions a lane, each waiting for the one before. The turn of eight rows on 512 bits builds the number of each row in its four lanes, sixteen lanes a register: built so, the turn ran 637 ns a page of 4 096 bytes; with the vector of numbers given whole, 342 ns, where the turn on 256 bits ran 409 and 348. `lanes built` puts each value once into pieces of 16 bytes (the chains short and side by side), joins the pieces by halves (a tree of shuffles), and sets each lane by one shuffle, so a word in several lanes is put once and broadcast. Every vector made of values goes through it: words given, a look-up, a pick across operands, a row on each lane. Not chosen: the chain on vectors of 16 bytes only (two rules where one serves every width); a vector of a start and a step for the number of each row (ADR-0017: a number of the row may go through `xor` or a product).

**Why an operation takes and gives vectors (ASSUMPTIONS A189).** An operation takes and gives its groups as lanes: a parameter of lanes is a vector parameter of LLVM, kept in its slot of lanes at the start (`param given`); a function that gives back lanes (`lfn_gives`) has the vector type as its result. A call names the type of each operand (`kind of operand`: a vector for a slot of lanes, `i64` for a word) and the type it gives back from the slot of its value (`result lanes`), so the call and its callee agree because M lets every call of such an operation into lanes; a call in the last place gives back the type of the function that makes it (`lx_gives`), which the lowering makes a tail call only when the crossings are the same. The function that chooses the variant has the same vector parameters and result and hands them on (`param lane`); a declaration of a function of another module carries its parameters of lanes and its result (`DeclaredFn`).

**Why a group wider than the registers is held as its registers (16 R18, A186; FINDINGS E533).** R18 counts a group of g rows in registers as the set holds them: in a set whose widest register holds r rows, g/r registers. The writer held every slot of lanes as one vector of LLVM, however wide: the copy of the round of AES for 8 rows, in the version for AES alone (registers of 16 bytes), held its 8 rows as one `<128 x i8>`, made from the 16 bytes of each row and picked apart again for each `aesenc`: 8 instructions and 57 shuffles of 128 lanes. LLVM's inliner prices those shuffles high, so it called the copy 26 times a block instead of opening it, and 8 rows a turn ran slower than one (3 100 ns against 1 800 for 4 096 bytes). Now the writer holds a slot in parts of the widest register of the level the function is written for (`register held`; each level of a function with versions is written with its own, `level written`), and every operation on lanes is one instruction with a part for each register (`ll lanes`): each part reads, from its place in the slot, the lanes of its operands it needs (`lanes part`). A row taken out of a group of rows, and two groups joined, read whole registers, so no shuffle is written; a pick across registers reads the registers that hold its lanes (`picked part`). A call loads each part it passes from its place (`crossing loads`), so nothing is joined to cross a call either. Not chosen: leaving the wide vector to LLVM's legalizer, which made the shuffles above; splitting the groups in M or in L, which are the same for every target and do not know the registers of the level a function is written for (A186: each target says how it holds a group); a writer instruction for each part, as layout gives the slot of a value read for the last time to the value made there, so a later part would read lanes an earlier part had stored. The program is still cut into modules by the components of the graph of calls (ADR-0015): the same page built as one module ran at the same speed (8 rows 3 030 ns cut and 3 030 one module, 4 rows 1 410 and 1 430), so the cut was not the cause.

**Why a wide vector crosses a call as its parts (A189).** How LLVM passes a vector depends on the features of the function: on x86-64 a vector of 256 bits is two registers of 128 in a function without AVX and one register of 256 in a function with it. A loop has versions for several levels (FR-COMP-031 point 8), and a version with AVX calling an operation without it read only half of two joined groups (the case of SHA-256 over two blocks gave zeros, found before the change was committed). So a vector crosses a call only up to the width every level passes the same way, a fact of the target (`tg_part_bits`, common/target: 128 bits, the SSE registers of x86-64 v1); a wider one crosses as its parts of that width, in order (`lane parts`): each a parameter of its own, kept at its place in the slot of lanes at the start (`parts kept`); an operand loaded part by part from its place in its slot (`crossing loads`); what a function gives back a structure of the parts (`lanes back text`), taken apart by the caller (`parts out`). A vector of one part is passed as it is. Not chosen: the same features for every function (a variant needs its own), memory for every crossing (a block again), a structure for every vector (the same where one register holds it).

**Why a call inside one set crosses in the registers of the set (A189, 16 R18).** The parts are needed only where the two sides of a call may have different features. A function written for a set of features (a copy of a round, of an operation, a turn of several rows: `set written for`) is told the features of its set, and so is every function of the same set, so LLVM passes a vector between two of them the same way on both sides. Cut into parts of `tg_part_bits`, the turn of eight rows of AES at level 4 took and gave its eight blocks as eight registers of 16 bytes and joined them into two of 64 at its start and cut them again at its end, with shuffles on every call of the loop over the blocks. So a function of a set crosses in the register its set holds (`register held` of the set alone, the same on both sides), and every function of no set in parts as before. A function met from another set (a copy of a round, which the choice of the round calls from a function of no set), or whose address is taken, stays in parts too. So does every function a last call that gives lanes in parts joins to one kept in parts, whichever of the two calls the other: what the callee gives is given back as it comes, so the two have one width or the call has work after it, and a chain of such calls would grow the stack at each turn (FR-COMP-047 point 1). The width is thus of each group of functions joined by such last calls, and one walk from the functions met from another set finds the groups kept in parts (`call widths`). The widths are made once for the program, since a caller and its callee may lie in two modules. Not chosen: the width of the caller at each call (the callee's parameters have one type for all its callers); the callee's features for the choice of a round (the choice runs on every processor); a register for every vector whatever the set (the half read again where the features differ, the fault the parts were made for). Nor a width of each function alone, with a call whose lanes are put into the caller's parts by shuffles where the two differ (the rule until 2026-12-21, E580): that call is no longer a last call. Nor every last call as an edge: one that gives no lanes, or lanes of one part, gives back the same type in either width, and joining over it would keep in parts functions nothing obliges to.

**Which way few runs take** (`LlRare`; FINDINGS E807, E815). A choice whose one arm stands aside, or jumps to where what stands aside starts (`labels aside`), says so with the weights LLVM writes for a way that is not expected, 1 to 2 000. LLVM then puts that code after the rest. The call in it is `preserve_mostcc`, in its declaration and in each call, so the values alive across it stay in registers. The two weights are the first two metadata of a module, and the scopes of the loops are numbered after them. Not chosen: `llvm.expect`, a call for each choice that a pass turns into the same weights. Not chosen: `cold` on the declaration alone. It says nothing of a stop written by `llvm.trap`, nor which register is kept.

## `lib/back/gen/cutting.ridgun` (95 lines)

Stage 10 by LLVM: the functions of a program cut into parts, each a module of its own (ADR-0015 rule 1), so a change in one function makes one part again, or two, and the build holds the text of one at a time. The functions cut into parts (ADR-0015 rule 1): the components of the graph of calls, callees first, a recursive group never cut, packed in that order so callers stay with their callees. A component ends its part when the hash of its first symbol modulo `part weight` is below its weight, its statements: a part holds `part weight` statements on average, whatever the size of its functions, and the cut at a component depends on that component alone, so a change in one function makes its part again, and at most the next, not every part after it. It numbers the parts from 1; the start is 0 (`start part`). The number of the part that holds the start the runtime calls and the data of the pool.

| Function or type | Line | What it does |
|---|---|---|
| `PartName` | 16 | A part of a program made by LLVM: the one that holds the start the runtime calls and the data of the pool, or the k-th of its functions, from 1. |
| `program parts` | 24 | The functions cut into parts (ADR-0015 rule 1): the components of the graph of calls, callees first, a recursive group never cut, packed in that order so callers stay with their callees. A component ends its part when the hash of its first symbol modulo `part weight` is below its weight, its statements: a part holds `part weight` statements on average, whatever the size of its functions, and the cut at a component depends on that component alone, so a change in one function makes its part again, and at most the next, not every part after it. It numbers the parts from 1; the start is 0 (`start part`). |
| `fn edges` | 32 | The indexes of the functions that a function refers to, from the links in its body; linear in the size of the body. |
| `stmt links` | 36 | The code and data a statement names. |
| `operand links` | 52 | The link names that a list of operands refer to. |
| `operand link` | 55 | The link name an operand takes the address of, if any. |
| `parts filled` | 60 | — |
| `component packed` | 63 | Adds the functions of one component to the pending part and cuts the part when the rule says so. |
| `part cut` | 68 | Closes the pending part when its newest functions end a part, otherwise keeps it open. |
| `ends part` | 73 | Whether a component ends its part: the hash of its first symbol modulo `part weight` below its weight, its statements, so the cut depends on that component alone. |
| `part weight` | 84 | A part holds 8192 statements of L on average: `opt` and `llc` take some 10 microseconds for each line of IR, two to three for a statement, so a part costs about a quarter of a second against the few milliseconds their processes take to start, and a change rebuilds that much. |
| `parts closed` | 87 | The finished parts plus the pending one when it is not empty. |
