# src/main/ridgun/lib/common/builtins.ridgun: function reference

Written with the source on 2026-12-09 (ridgunc 1.1.29). One row for each function, in source order.

Source: `src/main/ridgun/lib/common/builtins.ridgun` (423 lines). It imports `ast` and `names`. `parser`, `typecheck` and `compiler` import it.

## (top of file) (lines 1-15)
The one registry of the built-ins (ADR-0033): what the language gives without a declaration. Every phase reads it here. A built-in is a name of the last tier of every scope (ADR-0031 rule 1): a name of the program, own or imported, comes before it. A function is spelled with the words of its name joined by `_`, the spelling the reading gives a name of several words. The facts of the other phases (type, lowering) are added to the row of each function when that phase moves here (TASK-0118).

Types declared here: `Builtin`, the one row of each built-in, and the types of its parts (`Template`, `Piece`, `Carried`, `RowDoes`).

## The functions (lines 17-65)

| Function | Line | What it does | Cost and notes |
|---|---|---|---|
| type `Builtin` | 225 | A row of the registry, one for each built-in (03 §2, 16 R3): its name (its entry of the runtime is named by it), its template, the types written for it (one for each kind of operands; none when stage 5 says it, A129), how it is carried out, and what it does. | Every stage reads the row: declare makes the symbol and its body from it, stage 5 its types, the checks its marks, stage 7 its takes, stage 8 whether it acts or stops, layout its operation of words. There is no list beside it. |
| `row has` | builtins.ridgun | 229 | Whether a call of a row has n operands: as many as its types write, any number when the last takes the rest, and any number too of a row whose types stage 5 says (A129), since nothing here tells them. |
| `endless` | builtins.ridgun | 233 | Whether a parameter takes all the operands from its place on. |
| type `Template` | 70 | The words of the row's name then an operand for each take (as `fn ::`); a piece for each word and operand (as `op ::`); or no words, for a form no name calls. | — |
| type `Carried` | 92 | How a row is carried out: by its entry of the runtime; by an operation of the table of scalar operations (`ScalarOp`), on words and on the elements of tensors, else by its entry; as a map, of a tensor when its collection is one (`Mapping`), else by its entry; as one number from all the elements of a tensor (FR-COMP-031 point 11); by a function of the runtime library, the one of its calls that fits the operands, else by its entry (06: the protocol of agents is Ridgun of the runtime library over the channel entries); as a truth read where its operand says a word lies, true when that word is above zero (`ToldAt`, one load and no call: 16 R15); as a truth about its operand, a function: whether it may wait, answered by stage 8 and in no program after it (`WaitsAsked`); as its one operand copied in its mutable parts by the type the call gives, by the call of the runtime the compiler makes itself (`ByCopy`, `value_copied`, ADR-0041 point 3); as an instruction of the processor that writes its lanes into its first operand, a tensor M makes for it from the first operand given: the block itself when it has one holder, else a copy (`IntoFirst`, ASSUMPTIONS A184; 16 R13). Its definition reads the lanes of the groups at the addresses of their elements and calls nothing of the runtime. | — As the count of its one operand, a text or a list, read where the operand lies (`CountRead`, a load or two and no call, FR-COMP-047). As words copied between the bytes of a `Tensor[U8]` and a tensor of words of that width, in a byte order (`InBytes`, FR-COMP-031 point 12): the layout copies them, and the entry is called only where those words do not decide; as lists joined or an item put on one, which M writes with no list made to be taken apart (`OnLists`). By its entry, with what that entry does to a range of pieces, which no reading of a program can see (`OnRanges`, by a `RangeFact`). |
| `RangeFact` | builtins.ridgun | 116 | What a row says that its entry does, where no reading of a program can see it (16 R21): the places from its first number to its second are those of the handle it gives, and the function it is given runs on parts of them, each place once, there or on another thread (`OffersRange`); when true, a part of the places of the handle is the caller's until it is done or given back, and when false none is left to begin (`GivesPart`); the two ends of that part (`PartBegins`, `PartEnds`); the places from its number to the end of the part are the handle's again (`GivesBack`); nothing runs on a place of the handle after it returns (`HasEnded`); it reads no place of the block it is given and leaves each as it was (`SparesPlaces`); the block it gives has as many places as its number, and none holds an item yet (`HoldsNothing`); the list it gives is the block it is given (`IsThatBlock`). |
| `ListRow` | 120 | What a row does with lists, so that the build may write it without a list made only to be taken apart (16 R6): two lists joined, or an item put before a list. | |
| type `LibraryCall` | 158 | A call of the runtime library that carries a row: how many operands it takes, which operands it suits, and the function of the prelude, by the words of its name. With `lc_rest`, the operands from the last it takes on are one value: the one operand, or the tuple of several. `lc_left` is the function that does the same and gives nothing, when the value costs something to make: a call whose value nothing takes calls it (a `send` whose reply nobody waits for makes no place, FR-COMP-009 point 2), and leaving that value is a form of its own, which strict mode asks no mark for. `lc_told`: the function takes one parameter more, the last, the place of the call in the source (`FILE:LINE:COLUMN`), which it stops the program with when what the call waits for will never come (FR-COMP-009 point 3). | — |
| `library params` | builtins.ridgun | 161 | How many parameters the function of a library call has. |
| `Suits` | builtins.ridgun | 168 | Which operands a call of the library suits: any; those whose k-th is a value of the built-in type of that name; those whose k-th is a function. |
| type `Mapping` | 173 | A map of a tensor (FR-COMP-010 point 3, FR-COMP-001), one rule for every form: whether it runs on several threads; whether its results go into a new tensor (`m_ij map f`) or where the elements lie (`m_ij map f in place`); the place of its function and of its collection among its operands. | — |
| `MapResult` | 179 | What an operator that goes along a collection makes of the results of its function: a new tensor of them (`m_ij map f`); each written where its step was read (`m_ij map f in place`); one value, the function given the value so far and each step in order, from the operand at the place given (`m_(, arg) fold f init`). | |
| type `RowDoes` | 194 | What a row does besides giving its value (03 §2; 16 R6 and R12): it acts on the world or on a value it is given; it may stop the run; it may wait for another thread, a process, the clock or the network (the lowering neither moves it nor runs it twice, and a function that makes it runs on a thread of its own); it hands its operands, functions and what they capture, to another thread; the operands that go to another agent by value (the message of a send; the step, what it holds, and the first state of an agent). What crosses is copied in its mutable parts, by its type at the call of the program (ADR-0041). A value that leaves an agent (a reply, the state given to the caller) is copied where the runtime library says it leaves, before the next step of the agent (`pra crossed`, ADR-0041 decision 5). There is no fact "its value comes from another agent" (`does_answers`, removed with FINDINGS E481): the copy it made at the call that takes the reply came after the next step of the agent may have begun, and was a second copy of what the library copied. | — |
| `RowReach` | builtins.ridgun | 208 | What a row reaches besides the value it gives, by which the order of two calls is seen or not: nothing; what is outside the program, which it reads (a file, the clock) or changes; the elements of a tensor it is given; or the agents of the program, to which it gives a message or from which it takes a reply. A question about an agent (whether it lives) reaches nothing. | — |
| `SystemPart` | builtins.ridgun | 211 | A part of a system that a target may lack. | — |
| type `Sent` | 214 | The operands of a call that go to another agent by value: none, the one at a place, every one. | — |
| `sent at` | 216 | — | — |
| `computes`, `total`, `acts`, `waits` | 110 | The usual values of `RowDoes`: a row that only computes and may stop; one that never stops (its entry reads its operands and makes its value, checked in the runtime); one that acts; one that acts and may wait. | A row is total only when its entry was read: the others say they may stop. |
| `handed by` | 240 | The operands of a call of n operands that a row hands to another thread: every one when it crosses, else its message. | — |
| `shared operands` | builtins.ridgun | 245 | The operands of a call of n operands that have one holder more after it though the row leaves them to who calls: those it hands to another thread, and those that may lie in what it gives. | — |
| `outliving types` | builtins.ridgun | 249 | The types as which operand j may lie in something that outlives the call: what the row gives, or another operand it wrote it into. |
| `returned types` | builtins.ridgun | 255 | The types as which operand j may lie in what the row gives: that value itself (the one `list nth or` is given for a list too short), or a part of it (the item `:` puts before a list). The types of the row say it, so a row added needs no word of its own; of one whose types stage 5 says (A129) every operand may, as anything. | — |
| `put types` | builtins.ridgun | 263 | The types as which operand j may lie in another operand after the call: the value a row writes at a place of a region, the message it puts in a queue. The types say it here too: what it is written into is made of values of its type, and can be written (`is written through`). A list an item is looked for in holds nothing more. |
| `types put` | builtins.ridgun | 267 | The same of one type of the row: operand j against what each other operand is made of. Nothing is written into a function. |
| `is written through` | builtins.ridgun | 276 | Whether a value of the type is written where it lies, so that a row may put another in it and give nothing back: a tensor, and what a value stands for between threads (`TypeLives`: a queue, the place of a reply, a block of results, a region of a tensor). Any other value is as it was made. |
| `lent back` | builtins.ridgun | 296 | The operands of a call of n operands whose parameter is owned as they may lie in what the row gives: of a type of `whole types` none is asked for, or each number and each text given to `+` would be owned for nothing. | — |
| `whole types` | builtins.ridgun | 300 | The types of whose values the build takes no block apart and writes none again: unit, a number, a character, a truth value, a text. | — |
| `shared types` | builtins.ridgun | 304 | The types as which operand j of a row of type f may lie in the value it gives. | — |
| `type of operand` | builtins.ridgun | 309 | The type of operand j: the last one is that of every operand from its place on, when it takes the rest. | — |
| `types shared` | builtins.ridgun | 316 | The types as which a value of type t may be a value of type r, or lie in one. It ends, for a type is made of smaller ones. | — |
| `types within` | builtins.ridgun | 323 | The types a type is made of. | — |
| `looks` | builtins.ridgun | 354 | It asks what is outside the program and changes nothing there. | — |
| `acts within` | builtins.ridgun | 358 | It acts on what the program gives it, or by the function it is given, whose acts are its own; by itself it reaches nothing outside. | — |
| `fills` | builtins.ridgun | 362 | It writes in a tensor it is given. | — |
| `hands over` | builtins.ridgun | 369 | One that acts and hands every operand to another thread; one that waits, and gives another agent its first operand by value. | — |
| `gives message` | builtins.ridgun | 372 | — | — |
| `registry rows` | 396 | Every row, in order: row k is the k-th. The rows every program may name, then those of the runtime library alone (`registry parts`). | Declare numbers the rows in this order. |
| `leaving rows` | 405 | The row of the runtime library that says where a value leaves an agent, `pra crossed`: its one operand copied by its type (`ByCopy`). The protocol moves the state, the mail and the reply through the queues of the agent with no copy (`lowers library`, lowering); the reply is copied before the new state goes back, the state given to `agent state` before it goes back (ADR-0041 decision 5). It acts, so no stage moves it past the send after it. Last of the registry, so no row before it changes its number. Why a row and not a copy at the put of the queue: the state goes through a queue at every step (ADR-0041 option 2 refuses that copy), and the row of the put cannot tell the state from the reply. | — |
| `typed rows` | 415 | An operator that is an operation of the table has one row for each pair of types it takes whose values are not tensors: stage 5 chooses the types of its operands and its result, and writes the row of those types on the node, so nothing after it asks which operation is meant. An operator written for every type (`==`) has the row of each type of the language and, for a place whose type is a variable or a declared type, the row the operator is read by, the only one that asks the values at run time what they are. An operation on tensors is a loop over their elements (06). |  |
| `rows over` | 418 | — |  |
| `typed row` | 428 | The row of an operator of a name, for every type whose values that name is of: two characters are compared by a row, two texts by another. |  |
| `typed name` | 433 | The name of the row of an operator for operands of the types given: their words, then the operator (`Int_Int_+`). It names the entry of the runtime and the row in a dump. |  |
| `plain types` | 438 | The types whose values are no tensor that an operator takes, each with the word of what its values are when the program runs. |  |
| `word of operand` | 441 | — |  |
| `operands written` | 444 | — |  |
| `types without variable` | 450 | A type of an operator on types that are no variable and no tensor: itself; one with a variable, the same type with each of the types of the language for the variable. |  |
| `is row variable` | 458 | — |  |
| `given at` | 463 | Type t with u for the variable it is; t itself when it is none. |  |
| `RowOver` | 469 | What the operands of a row of an operation are: two whole numbers, two truth values, two characters, two Reals, two texts, or values the row asks at run time. |  |
| `row over` | 471 | — |  |
| `operands over` | 476 | — |  |
| `first operand over` | 481 | What the first operand of a type of a row is, when the program runs. |  |
| `kind over` | builtins.ridgun | 487 | What a row works on when its operand is of type t. | — |
| `row told` | 499 | The row of the operation row k is, over operands of what `over` says, when it is one whose operands are asked at run time: where the build knows what they are, it is that operation. One that asks whether two values are the same has none over reals: a real that is no number is the same as itself and not equal to it, and 0.0 and -0.0 are equal and not the same. |  |
| `asks same` | builtins.ridgun | 506 | Whether row k asks if two values are the same, or if they are not. |
| `row spelled` | 518 | How a program writes a row: an operator is written alike for operands of any type; any other row by its name. |  |
| `rows numbered`, `registry row` | 143 | Row k of the registry, from a map made once. | log n. |
| `template takes`, `piece take` | 152 | How a row takes each of its operands, in order: a packed hole is one value, read; the rest is a tuple, read. | — |
| `builtin fn rows` | 542 | The rows of the families below, joined. | — |
| type `RowType` | 24 | A type as the registry writes it, in words stage 5 reads into its types (`registry type` of front/meaning/sigs): the primitive types, a list, a tuple, a tensor with its sizes, the last parameter that takes any number of operands (`WRest`), a function, a letter or word (`WVar`), a named type with arguments (`WNamed`), one of several types (`WOneOf`), any type (`WAny`). It replaces the old tree's `RType` of common/ast, which carried forms the registry never writes (a fault, a type of the old reader). |  |
| `TypeLeft` | builtins.ridgun | 46 | Whether a line may leave a value of the type with no word: it may, or the line says so by `-> ()`, for the value tells what failed (FR-COMP-014 point 4). |
| `TypeLives` | builtins.ridgun | 50 | Where what a value stands for lives: in the value, or between threads (an agent, a sink, its queue, the place of a reply, the parts of a work on offer). A value of the second kind has no text and is not compared by value, so an `idem` function does not take it. |
| `FieldRow` | builtins.ridgun | 53 | A field of a built-in record: its word and its type. |
| types `TypeRow`, `CtorRow` | 29 | A built-in type: its name, parameters and constructors; a constructor with the types of its parts, or a member type it holds (`MemberRow`, `ReplyErr` holds `Timeout`). |  |
| type `Take` | 60 | How a row takes each of its operands (16 R3): it reads it (`Borrowed`), takes it and gives it back written in place when it holds it alone, else a new value (`Reused`), or takes it and holds it as it is (`Stored`, a place of a block of results; E824). | — |
| type `Piece` | 65 | A piece of a template: a word, an operand with how the row takes it, the hole of the rest, or one hole that takes several operands as one value, read (`send _ to _`, `ask _ to _`). | — |
| `borrows` | 376 | The takes of a row that reads its n operands. | — |
| `RowSeen` | builtins.ridgun | 383 | Who may name a row or a type of the registry: every program, or the runtime library alone. The second kind works on what a thread shares with others and asks nothing (a place of a block is written wherever it is), so its rows are right only as the library writes them, and a program that could name them could write outside its memory. |
| `registry parts` | builtins.ridgun | 388 | The rows by who may name them. Of every program: the built-in functions, the operators that are calls, the functions that take the rest, the operators that act on the world, the instructions of the processors, the forms of the grammar, the operators on operands of one type. Of the library: threads, regions, what leaves an agent. |
| `text fn rows` | 546 | Texts and numbers (16; `list_str_len` and `trim_str`, rows with no type, are removed in 1.1.54, FINDINGS A158). | One line: a list literal does not go across lines. |
| `tensor fn rows` | 565 | Tensors, bytes, sorting and hashes (39). |  |
| `write ty` | builtins.ridgun | 608 | What a write of a file gives: `Ok ()`, or `Err` with the file, the number of the error and its text (FR-COMP-013 point 6). |
| `system fn rows` | 612 | Files, processes, the clock and the command line (51): what acts on the world, which only driver/ calls (01 S2, read by `ridgunc lint`). |  |
| `target fn rows` | 672 | What the program is built for: `sys os` and `sys arch` (2). They read nothing of the world when the program runs, so S2 does not count them; up to 1.1.68.43 they were rows of `system fn rows` and the I/O ratchet named them to leave them out. |  |
| `region fn rows` | 683 | The functions of the registry whose last parameter takes the rest (`T...`, one or more operands): their words, then a hole for each operand before it (docs/lang/spec.md: `fn :: echo String... => ()`; `ask <ag> <msg...>`, the agent first, FR-COMP-009 point 2). The rows of a region (16 R16): only the lowering makes one, from a subscript; the functions of the library that walk it read it by these rows. `rg_region_stacked` makes the tensor of the results of a map whose function gives a tensor: the axes gone along of the region, then those of the results, each of the sizes of the first (its entry stops at another), once for the map. | |
| `region ty` | 695 | The type of a region of a tensor of elements `A`. | |
| `world statements` | 713 | The statements of the grammar that act on the world: `echo`. | Read by `ridgunc lint` (S2). |
| `rest fn rows` | 698 | The functions of the registry whose last parameter takes the rest (`T...`): their words and the holes before it (`fn :: echo String... => ()`; `ask <ag> <msg...>`, the agent first, FR-COMP-009 point 2). | 1.1.68.79; 1.1.68.80: `ask` |
| `world op rows` | 709 | The operators of the grammar that act on the world, read by stage 3 alone: `out` writes its text and gives it (docs/lang/spec.md: `op :: String out => String`), the template `_ out`. | 1.1.68.147 |
| `net fn rows` | 717 | The network (11). |  |
| `agent fn rows` | 734 | Agents, their replies, the queue of an agent, and the work offered to other threads (17). `pra queue made`, `pra queue put`, `pra queue taken`, `pra queue tried`, `pra close` (a queue of an agent closed with a text: a wait on it, once empty, stops the program with the text), `reply taken` (the reply waited for, with the place of the `receive` in the source, said when it will never come), `reply closed` (the place of a message no step will handle) and `pra fault` (the program stopped with a text) are the entries the protocol of agents in the prelude needs, with names no source writes (A161). The three forms of `receive` take the place of a reply and nothing else (FR-COMP-009 point 3). | 1.1.68.80: `send_to` and `ask_to` with their places, `send _ to _` and `ask _ to _`, as they are written; 1.1.68.171: the seven rows of channels are gone; 1.1.68.172: `receive_from`, `ask` and `ask_to` are told their place (`lc_told`) |
| `thread fn rows` | builtins.ridgun | 762 | What the protocol of agents and the parallel pieces are written over: the turn started on another thread, the pieces offered to others, the block of the results of pieces, the queue of an agent (`pra_queue_...`), the place of a reply. |
| `Processor` | 798 | The processors a variant of an `arch` function is for (FR-COMP-034 points 1 and 9), by the word a variant writes after `on`. | |
| `processors` | 800 | The processors a variant may be for (type `Processor`: x64, arm64). | |
| `processor spelling` | 803 | The word a variant writes after `on` for a processor. | |
| `processor by word` | 807 | The processor a word after `on` names, if one. | |
| `CpuNeed` | 821 | What an instruction needs of its processor (FR-COMP-034 point 2): a feature, which the runtime of that processor finds as one bit of one of the words it gives (`rg_cpu_word`: on x64, word 1 is `cpuid` leaf 1 ecx and word 2 leaf 7 ebx with leaf 7 ecx in its upper half; on arm64, word 1 is the capabilities the system gives, AT_HWCAP), the level of the versions of the loops that holds it (`Some k`: a processor run as one of a lower level, RIDGUN_CPU, does not use it; `Nothing`: no level holds it, and it is used at every level above 2; FR-COMP-031 point 8, FR-COMP-034 point 4), and the name LLVM has for it. `NeedVaesYmm` and `NeedVaesZmm` are VAES on the registers of 256 and of 512 bits: the bit of VAES, and the level that keeps those registers (3 for AVX, 4 for AVX-512). | |
| `CpuFeature` | 823 | A feature of a processor: the word and the bit the runtime finds it in, the level of x86-64 every processor of which has it, and its name for LLVM. | |
| `need feature` | 825 | What an instruction needs of its processor (type `CpuNeed`): the word of the runtime (`cpu word`) and its bit, the level of the versions of the loops that holds it (`feat_level`, ASSUMPTIONS A185), and the name LLVM has for the feature (type `CpuFeature`). VAES is bit 41 of word 2, which holds leaf 7 EBX in its low half and leaf 7 ECX in its high half (`rg_cpu_find`); its form of 256 bits belongs to level 3 (`NeedVaesYmm`), of 512 bits to level 4 (`NeedVaesZmm`). | |
| `CpuInstruction` | 845 | The instructions of the processors a variant may name (`cpu aesenc`, FR-COMP-034 points 2 and 11): the name its maker gives it, its processor, how many operands it takes, the name the code generator has for it, the features it needs, the lanes it reads a group as (how many, of how many bits: every operand that is a group, and its result, are as many bytes), and the operands that are numbers written in the instruction itself (immediates), each by its place and the bits of it the instruction reads, and its forms for several groups at once (FR-COMP-034 point 6): a variant `by g` names the instruction, and a turn of g rows runs it on g groups side by side. It holds no algorithm: only that the instruction exists. An instruction that is not here is added here. The variants for arm64 are declared so that a library may write them; no back end writes them yet. | |
| type `InstrForm` | 860 | A form of an instruction for g groups at once (FR-COMP-034 point 6): g, the name the code generator has for it, and its needs: every need of the instruction itself and its own, so a version that runs the form runs the instruction on one group too, for the rows a turn of g leaves. | |
| `cpu instructions` | 863 | The instructions of the processors a variant may name (`cpu aesenc`, FR-COMP-034 points 2 and 11): name, processor, operands, the name of the code generator, the features it needs, the lanes it reads a group as, its immediates with the bits it reads of each, and its forms for several groups at once (type `CpuInstruction`; the four of AES-NI have the forms of VAES for two and four groups). No algorithm. | 1.1.68.151 |
| `variant processors` | 888 | The words a variant may write after `on`, from `processors`. | — |
| `variant widths` | 891 | The widths of the elements of a variant, in bytes: 1, 2, 4. | — |
| `group elements` | 895 | The words of the elements of a group, each with its bits (type `GroupWord`). | |
| `group most` | 898 | The most elements a group may have, 64. | — |
| `processor instructions` | 902 | The instructions the compiler has for a processor. | — |
| `instruction on` | 906 | The instruction of a processor by its name. | |
| `cpu instruction rows` | 913 | The rows of the registry the instructions are called by: `cpu`, the name, a hole for each operand; a name two architectures share is one row. Stage 3 adds them after the operations of the world. | 1.1.68.151 |
| `instruction row` | 916 | One instruction's row (its words, a hole for each operand, operands and value of one type), unless one of its spelling is already there. | — |
| `operand word` | 925 | The type an instruction takes at operand k: a number at an immediate place, else the group. | |
| `immediate at` | 930 | Whether operand k of an instruction is a number written in the instruction (an immediate). | |
| `imm placed` | 933 | — | |
| `form for` | 939 | The form of an instruction for g groups at once: the instruction itself for one; else its form for g, if it has one. | |
| `form held` | 947 | Whether an instruction has a form for g groups at once. | |
| `instruction bytes` | 953 | The bytes of a group an instruction reads and writes. | |
| `cpu spelling` | 957 | The spelling of the row of an instruction: `cpu_` and its name. | 1.1.68.151 |
| `instruction at` | 964 | The instruction row k of the registry calls on processor c for a group of so many bytes: the instruction, or its form for as many of its groups as the bytes hold, with that name, those needs and as many lanes; none when it has no such form (a variant `by g` names one only where it has it: the check of variants says so at its clause). Found by the row and the bytes, never by an order. | |
| `row instruction` | 973 | The instruction of processor c that row k of the registry calls, when it calls one. | |
| `instruction spelled` | 981 | The instruction a spelling of the registry calls, when it calls one; A2 writes its call as the form of the instruction. | 1.1.68.151 |
| `list fn rows` | 992 | `map`, `filter`, `fold` and their parallel forms (9), and since 1.1.54 `list len`, `list nth or`, `list last or` and `list drop`, which read what the run time keeps of a list (built-ins 171 to 174, FR-COMP-024 point 4). |  |
| `OpWritten` | 1033 | Whether an operator is written with a mark or as a word. | 1.1.68.70 |
| `OpJoin` | 1035 | How an operator joins what stands beside it: to the left, to the right, neither way (two of one level do not stand side by side), before its operand, as the pipe, or after its operand with a type after it (`as`, 1.1.68.128). | 1.1.68.70 |
| `Operator` | 1484 | An operator of the language: its spelling, how it is written, its level (a higher level binds tighter), how it joins. A word operator is an operator only where no name takes it as one of its words (docs/lang/spec.md). | 1.1.68.70 |
| `operators` | 1524 | The table of operators, one row each: `->` the pipe (0); `and`, `or`, `xor` (1); `not` before its operand (2); the comparisons, which join neither way (3); `+ - ::` and `:` to the right (4); `* / % @` and the words of the shifts and products (5); `as`, after its operand with a type after it, joined from the left (5: `a * b as U8` is `(a * b) as U8`; FR-COMP-031 point 13, 1.1.68.128), a form with no symbol, the keyword only before a type (docs/lang/spec.md, keywords and names), and of level 0 for the old reader, which reads `as` and its type as one mark. The lexer, the reader of names and the reader in use (`mark level`, `mark prefix`) read it. | 1.1.68.70 |
| `tensors compared` | builtins.ridgun | 1571 | What is said where a comparison asks more of tensors than there is (FR-COMP-020 point 10). | — |
| `operator row`, `infix pieces`, `fast carried` | 442 | The row of an operator that is a call: its word after its first operand, or before its operand when it is written first; its types from its own row of the table (`op_types`); carried out by an operation of words when it has one. | The operator's row of the table is the one home of its spelling, level, join, takes, operation and types. |
| `same over`, `ordered over`, `one over`, `any two`, `tensor over`, `tensor op types`, `numbers read` | 471 | The types of the operators, written in their rows: two operands of one type giving it; giving `Bool`; one operand giving its type; two of any one type giving `Bool`; on tensors element by element, a tensor and its number either way; the numbers a tensor holds with what each is read as. | — |
| `contraction types` | 1595 | `@` on two tensors of one element type, a number that is not a byte (`Tensor[U8]` has no product, FR-COMP-022; a tensor of other elements none, docs/lang/spec.md "Numbers only"), gives a tensor of it. Its shape is the form's: the subscripts of an einsum, rank 2 for a matrix product. | — |
| `is byte element` | 1598 | Whether an element type is `U8`. | — |
| `contraction row` | 1601 | The type of a contraction of two tensors of one element. | |
| `contraction word` | 1605 | The word of the contraction of tensors. | — |
| `element types` | 1610 | The whole number types a tensor may hold, each with the number an element of it is read as: `Int` (FR-COMP-031 point 4). | — |
| `whole number words` | 1616 | The words of the number types, whole and real (docs/lang/spec.md, "Element types"), and of the types whose values have a default ("Initial values": a number, a character, a text, a truth value; a list has one too). | — |
| `number type words` | 1619 | The words of the number types, whole and real. | — |
| `words of defaulted types` | 1622 | The words of the types a literal may be read as. | 1.1.68.175 |
| `gpu tensor word` | 1626 | The word of the tensor of a graphics processor: it holds numbers only (FR-COMP-018). | — |
| `gpu element text` | builtins.ridgun | 1630 | What is said of an element type that tensor does not hold, by its text. |
| `group literal rows` | 1634 | The rows of the groups written with their numbers (FR-COMP-034). | — |
| `group literal row` | 1637 | The row of the group written with its numbers of one width. | — |
| `pair word` | 1640 | The word of a width of a group. | — |
| `elements listed` | 1653 | The built-in whose value is the list of the elements of a tensor of any element type, each read as it is read (FR-COMP-031 point 4: a whole number as `Int`): its row says a list, and stage 5 says of what (ASSUMPTIONS A129). | — |
| `listed groups` | 1660 | The built-ins whose group has as many elements as a list written in the source, each with the place of that list: a pick, by its positions (FR-COMP-034 point 11), and a group written with its numbers (point 1, ASSUMPTIONS A188: its size is the count of its numbers, which the type does not write). | |
| `group widths` | 1664 | The widths of a group: the word of its rows and the type of its elements. | — |
| `group as name` | 1676 | The name of the row that sees a group as one of elements of width w. | |
| `group as row`, `group made row` | 774 | The row that reads a tensor as a group of one width, and the row of a group written with its numbers, one of each for each width. Each takes and gives a tensor of one axis of a free size (`_`, FR-COMP-034 point 1), as `group pick` and `group pick two` do: every use has an unknown size of its own (design 05 Shapes). | — |
| `number reads`, `read type` | 566 | The types of `tensor sum` and `tensor max`: a tensor of numbers to the number its elements are read as. | — |
| `int seq` | 1682 | The numbers from a up to b, b not included. | — |
| `WordFast`, `OrderKind`, `op_fast` | 147 | What layout writes for an operator whose operands are words: a sum, a difference, a product with the test of 63 bits, a comparison, `and`, `or`, `xor`, `not`; `NoFast` calls the entry of the row. | A field of each row (2026-12-18, ASSUMPTIONS A142), not a test of the spelling. |
| `called operators`, `is call` | 428 | The operators that are calls, each with a row of the registry (`operator row`); the pipe and `as` are forms of the language and have none. | — |
| `is call` | 1491 | Whether a join of an operator is a call. | — |
| `operator does` | builtins.ridgun | 1513 | An operator may stop the run on some operand (a division, a text cut), but one on lists, which makes a list whatever it is given. |
| `operators by spelling` | 1688 | The operators by their spelling, made once. | 1.1.68.70 |
| `operator spelled` | 1691 | The operator of a spelling; none for a word or mark of no operator. | 1.1.68.70 |
| `mark spellings` | 1699 | The spellings of the lexer written with marks: those of the grammar, those of the operators, and the built-in operators spelled with a mark (the parallel `map` and `filter`). `idem` (FR-COMP-035): one list for every file read, for making it reads the registry (FINDINGS E566). |  |
| `symbol marks` | 1702 | The marks of the grammar, then those of the operators written with a mark. |  |
| `sign marks` | 1709 | The marks that, written against a number where it may be signed, make it negative (`-1`): the language has negative numbers, and no operator of one operand spelled with them. | 1.1.68.75: ASSUMPTIONS A86 |
| `placeholder word` | 1714 | The word that, written after a pipe, stands where the value of the pipe goes (FR-COMP-014 point 2). | 1.1.68.78 |
| `wildcard word` | 1719 | The word that, where a pattern stands, matches any value and binds nothing. | 1.1.68.81 |
| `otherwise word` | 1724 | The word that takes every value: in guards the option no condition guards, in alternatives a pattern that matches any value. | 1.1.68.83 |
| `mutable word` | 1729 | The word before a local whose value a later statement may change: `mut x = e`. | 1.1.68.83 |
| `argument word` | 1734 | The word before a place of the collection of a map that the function takes whole (FR-COMP-010 point 3): `m_(, arg) map f`. | — |
| `lambda parameter text` | 1739 | What both readers say of a parameter of a lambda that is no name, `_` or tuple of them (ADR-0040 point 1): the text in one place (1.1.68.129; it was the old reader's `lambda param message`). | 1.1.68.129 |
| `signature type text` | 1745 | Where a function type may stand, for whoever wrote one as a value. | |
| `unbindable` | 1752 | The words the grammar reads wherever they stand: the operators written with a word, `otherwise` and `mut`. Such a word names nothing: no pattern, parameter, local or field is spelled with it. `as` names things outside its form (docs/lang/spec.md, keywords and names; 1.1.68.128). | 1.1.68.116 |
| `spelled by word` | 1755 | True for an operator written with a word (`and`, `not`), false for one of marks or for none. `as` is not: it is the keyword only where its form starts (1.1.68.128). | 1.1.68.116 |
| `nothing named` | 1760 | What is said where a word that names nothing is bound, with what it was written for: the one wording of the 3a and stage 4 diagnostics. | 1.1.68.116 |
| `condition word` | 1765 | The operator whose first use at the level of an alternative starts its condition (FR-COMP-038 point 3). | 1.1.68.83 |
| `pattern word` | builtins.ridgun | 1770 | The operator that joins the patterns of an alternative with one result: `\| p or q => r` (FR-COMP-038, several patterns for one result: a pattern has no `or`). |
| `processor word` | 1776 | The word before the processor in the head of a variant of `arch` (`on x64`). | 1.1.68.81 |
| `groups word` | 1779 | The word before the number of groups in the head of a variant (`by 2`). | 1.1.68.81 |
| `grammar marks` | 1782 | The marks the grammar reads, with which no operator is written (`..` of a range, 1.1.68.99); the two spellings of the removed options are rows so that the layout can say they are not part of the language (FR-COMP-041). | 1.1.68.70 |
| `spelled with marks`, `template words`, `piece word` | 695 | The words of the rows' templates that start with a mark (`||map`): marks of the lexer. | — |
| `comment start` | 1807 | What starts a comment, up to the end of its line. It starts with a mark byte, so the lexer asks for it before it reads a mark. | — |
| `check fn rows` | 1811 | The counters of the memory manager (4). Up to 1.1.53 `assert_equals` and `assert_true` were rows too, with no type: the asserts are functions of the module `test` that stable writes (FINDINGS A158). |  |

## Internal forms, types, constructors and the grammar (lines 63-165)

| Function | Line | What it does | Cost and notes |
|---|---|---|---|
| `prim type names` | 1818 | The types of numbers, texts, characters and truth (15), by name: the one list stage 3b makes their rows from. |  |
| `builtin typedefs` | 1824 | The built-in types with a declaration (1.1.68.64, moved from the checker): `PraQueue A` (the queue of an agent, no constructor), `Reply A`, `SysOs`, `SysArch`, `Maybe A`, `Result T E`, `Timeout`, `Stopped`, `ReplyErr` (the members `Timeout` and `Stopped`), `Agent A B`, `SinkAgent A B`. The one home of their parameters, constructors and members: the checker binds them as types of the program; `runtime type set`, `generic runtime types`, `builtin ctor table` read them. | `idem`: made once. |
| `library typedefs` | builtins.ridgun | 1843 | The types only the runtime library names (`RowSeen`), each without constructors, made by its rows and by nothing else. The queue of an agent holds values of its own type (`pra queue made`). `Offered` is a range of places on offer, which `range offered` gives and `range ended` ends. `Block` is the block of the results of parallel pieces, places written by `place written` (16 R15). `Region` is a region of a tensor, made by the lowering from a subscript and walked by the functions of the library that carry the maps of a tensor (16 R16). A program sees `Reply`, the place of the reply to one message (`reply ty`). |
| `list type word` | 1850 | The word of the row of the type of lists, `[]`: `[A]` is that type applied to `A` (03 §3). No source writes it as a name. | 1.1.68.68, A67. |
| `tensor type word` | 1854 | The word of the row of the tensor a type of the registry writes (`TyTensor`). | 1.1.68.68, A71. |
| `undeclared ctors` | 1860 | The constructors of the undeclared built-in types as the variants of their types, read by stage 4 alone: `Tensor _`, the literal of a tensor with the list of its values (FR-COMP-020 point 3). Another tensor type gets one when a text of the language gives it a literal. | 1.1.68.102, ASSUMPTIONS A106 |
| `undeclared runtime types` | 1864 | The built-in types the runtime gives with no declaration, known by name only: `Unit`, `Actor`, `Tensor`, `Tensor_GPU`, `Byte`, `Ptr`, `Fd`, `Socket`, `Pid`, `Any`. |  |
| `types left out` | 1870 | The last parameters of a built-in type that a written type may leave out, after those of its declaration: what an agent keeps (`Agent In Out`, FR-COMP-009 point 5). | 1.1.68.68: moved from a clause on the name in front/check/infer (E98, A75). |
| `left out of` | 1873 | How many parameters a built-in type may leave out, by its word; none for any other. | Read by infer (`unify walked`), typecheck and stage 3d (`type most`). |
| `left out kept` | 1876 | The count of one row of `types left out` when it is that of the word. |  |
| `thread types` | builtins.ridgun | 1882 | The words of the types whose values stand for what lives between threads. |
| `type living` | builtins.ridgun | 1885 | The set of the words, with the word of a type whose values live between threads (`TypeLives`). |
| `is thread type` | 1889 | The types of values that live on another thread: an agent, a sink, its queue, the place of a reply, work offered, and the block the pieces of a range write to (16 R15). A value of one is not compared by value (an `idem` function does not take it). | — |
| `answered types` | builtins.ridgun | 1893 | The types whose value a line does not leave with no word, each with the words of its constructors. |
| `type answered` | builtins.ridgun | 1897 | The table with the constructors of one more type, when its value tells what failed. |
| `ctor word` | builtins.ridgun | 1902 | The word a part of a built-in type is written by. |

## The facts of the phases (lines 174-423)
Moved from typecheck.ridgun and compiler.ridgun in 1.1.30 (TASK-0118): one table for each fact, keyed by the spelling of the built-in.

| Function | Line | What it does | Cost and notes |
|---|---|---|---|
| `u8 elem ty` | 1928 | Gives `TyVar "U8"`. |  |
| `u8 tensor ty` | 1931 | Gives the type `Tensor[U8]` without dimensions. |  |
| `make option type` | 1934 | Gives `WNamed "Maybe" [t]`. |  |
| `option type word` | 1938 | The word of the option type of the prelude, `Maybe`: `make option type` and adapter A2 ask it. | 1.1.68.109 |
| `agent ty` | 2190 | `Agent M R`: the type of an agent taking messages M and giving R. |  |
| `sink agent ty` | 2193 | `SinkAgent M S`: the type of a sink agent taking messages M and keeping a state S. |  |
| `AgentPart` | builtins.ridgun | 2199 | What an agent of the library takes, gives and keeps (`PraAgent M R S`, the prelude), said of each built-in type whose values it holds: a parameter of that type by its number, or unit, as a sink gives nothing. |
| `agent types` | builtins.ridgun | 2201 | — |
| `reply type word` | builtins.ridgun | 2206 | The place of the reply to one message, of the type of the reply (FR-COMP-009 point 2): what `send` gives. Its name is written here alone. |
| `reply ty` | builtins.ridgun | 2209 | — |
| `agent queue word` | builtins.ridgun | 2214 | The name of the type of the queue of an agent, `PraQueue`, written here alone. |
| `agent queue ty` | builtins.ridgun | 2217 | The queue of an agent, of the type of what lies in it: a value taken out has the type of the one put in, which a queue of no type could not say. |
| `type notes` | builtins.ridgun | 2222 | What a call is told when the built-in type of the first name is given where one of the second is asked: how what it asks is written. |
| `any agent ty` | 2228 | `Agent A B`, with the variables of a built-in signature. |  |
| `any sink agent ty` | 2231 | `SinkAgent A B`, with the variables of a built-in signature. |  |

## The instructions of the processors (FR-COMP-034 points 2, 4 and 9)

**Why.** Point 2: the compiler knows which instructions there are and the feature each one needs, and nothing of what they are for. So an instruction is a row of data and the rest is read from it: its processor (`Processor`, a constructor, so a variant for a processor the target runs is found by equality, not by text), the feature it needs (`CpuNeed`, whose row `need feature` gives the word and the bit the runtime finds it at, and the name LLVM has for it), the lanes it reads a group as (`<2 x i64>` for AES-NI, `<4 x i32>` for SHA), and each immediate with the bits it reads of it (`pclmulqdq`: bits 0 and 4). The check reads the lanes to say an operand of another size (point 9), the back end reads the feature to choose the variant (point 4) and to tell LLVM, and the definition of the instruction is written from the lanes and the immediates. The widths of the elements of a group are rows (`GroupWord`) for the same reason: the check reads the bytes of a group from them. A row of an instruction is carried as `IntoFirst` (ASSUMPTIONS A184): it writes its lanes into its first operand, a tensor M makes for it, and `row into first` and `row operand grouped` tell the lowering and layout so; a feature says which level of the versions of the loops holds it (`feat_level`, A185: `pclmulqdq` level 3, AES-NI and SHA none), so a run held to a lower level does not use it. Not chosen: the feature as a text compared with what LLVM is told (a fact in two homes), the feature of an instruction found from its name (a condition on a name), a table of the runtime of which instruction runs where (the runtime knows no instruction, point 2).

## The calls of the runtime that the compiler makes itself (ADR-0032 rule 1)
No name of a program calls them, so they are no rows of the registry: each has its number, once, under the spelling of its operation.

| Function | Line | What it does | Cost and notes |
|---|---|---|---|
| `OwnCall` | 2243 | The calls of the runtime that the compiler makes itself: the cache of `idem` functions (get, put, take), the update of a field, the tuple of the results of the `||` lines of one group (`list_parts`), the entering and leaving of a region and of a context, the copy of a value in its mutable parts (`value_copied`), and a tensor of copies (`tensor_filled_copies`). A constructor each, so a call the compiler writes is checked by its type and none can be misspelt or missing. | Up to 1.1.36 each place wrote the number; then a table of 50 spellings, most of which no part of the compiler wrote any more, looked up by text with -1 for a spelling that is none. Only the ones the compiler writes are kept. `cpu_holds` (the choice of a version, 16 R18) was one until the words of features were read in the record of the thread (`FeaturesHeld`, optimiser.md): a word that never changes asks no call. |
| `OwnRow` | 2245 | The row of a call the compiler makes itself: the spelling of its operation (the label of the runtime's switch, src/main/runtime/core/*.ll), its number there, and how many operands it takes when that number is fixed (else it takes them as one tuple). | One home for the spelling, the number and the operands (law 3): the table of entries reads its operands here. |
| `own calls` | 2247 | Every call the compiler makes itself, once. | — |
| `own call row` | 2250 | The row of one call, by a match that names every constructor. | — |
| `own number` | 2264 | The number of a call the compiler makes itself. | — |
| `brackets text` | builtins.ridgun | 2268 | The one text of it, for a type and for an expression (`brackets asked` of stage 4). | — |
| `is sign` | builtins.ridgun | 2271 | Whether an operator is spelled with a mark of `sign marks`. | — |
| `removed names` | builtins.ridgun | 2277 | The names a version took out of the language: their words, in order, and what is said where no name of the scope reads them, with what is written now. A program may declare such a name: then it is read, and nothing is said. | — |
| `removed name said` | builtins.ridgun | 2286 | What is said of a removed name among the words written, from the first: its words are all there, in their order. No text for the words of none. | — |
| `name said among` | builtins.ridgun | 2291 | The longest removed name whose words are all there, `rs` the longest found so far and `said` what is said of it: `new bounded channel` holds the words of `new channel` too. | — |
| `form begins` | builtins.ridgun | 2299 | Whether the words written begin with the first word asked and have the others after it, in order. | — |
| `form goes on` | builtins.ridgun | 2303 | The rest of `form begins`: the other words of the form, in order. | — |
| `part take` | builtins.ridgun | 2313 | How a value made of others takes them: it holds them as they are. A constructor, a tuple, a list and an item put in one, the region of a tensor (16 R16), a tensor given other axes. Stage 8 gives the holder by it (`rhs positions`) and the row of the entry that makes the value says it (`entry row`), so the two are one rule. | — |
| `scalar op text` | builtins.ridgun | 2317 | A scalar row by the mark or the word a program writes it with. | — |
| `ranks values` | builtins.ridgun | 2343 | Whether an order puts one value before another, or says only whether they are the same. | — |
| `order held` | builtins.ridgun | 2352 | The comparison that holds while the arm that calls round is taken. | — |
| `order denied` | builtins.ridgun | 2357 | — | — |
| `order swapped` | builtins.ridgun | 2367 | The comparison with its operands the other way round. | — |
| `machine number` | builtins.ridgun | 2377 | The number of a processor in the header of an ELF file. | — |
| `prim word` | builtins.ridgun | 2384 | The word of the row of a primitive type of the registry: the first of the primitive types whose meaning it is (`prim type names`, `decl type word`). | — |
| `prim word in` | builtins.ridgun | 2387 | The first word of a list whose meaning is a type. | — |

## Built-in types of errors (ADR-0039 rule 7, 1.1.46)
`Result T E = Ok T | Err E`, `Timeout = Timeout`, `Stopped = Stopped` and `ReplyErr = Timeout | Stopped` are built-in types, as `Maybe`: rows of `builtin typedefs`, from which stage 3b makes their declarations. Each row says where what a value stands for lives (`TypeLives`, 1.1.68.175): the types of agents, replies and pieces of work are known by that and not by a list of their names. `receive_from_timeout` is `Reply A Int => Result A ReplyErr`.

| Function | Line | What it does | Cost and notes |
|---|---|---|---|
| `prim ctor rows` | 1911 | The constructors of a primitive type and the truth each stands for. | — |
| `PrimCtor`, `prim ctor rows` | 845 | The constructors of a primitive type: `True` and `False` of `Bool`, which has no declaration, each with the truth it stands for. | The truth is data (2026-12-18): layout holds such a constructor as the word of `repr` for its truth, never by its spelling or its order (ASSUMPTIONS A139). |
| `prim ctor truth`, `prim ctor named` | 851 | The truth a constructor of a primitive type stands for, by the spelling of its row. | Read by `back/lir/compose`. |
| `prim ctor named` | 1920 | Whether a constructor of a primitive type has the spelling given. | — |

## The meaning of the built-in words of a type (FINDINGS E38, 1.1.68.19)
The parser gives every word of a type as a name; the module pass reads each name in the scope of its module, and a word no module in that scope declares gets its built-in meaning here. Up to 1.1.68 the checker read the meaning from the text (`parse type str`) after the module pass had rewritten the names, so a type of the program named like a built-in one (`type Real`) was the built-in one.

| Function | Line | What it does | Cost and notes |
|---|---|---|---|
| `options taken` | 1954 | The operands an agent form takes after its step and its first state: a sink's mailbox and how long it drains (`agent sink f s, mailbox n, drain t`); none for an agent of a step. | — |
| `FormRow` | 1950 | The rows of the registry a form of the grammar is built of, which no name reaches: the text of a value and the join (a text with code, FR-COMP-025), and an agent of each kind (FR-COMP-009 points 1 and 7). | 1.1.68.105; agents 1.1.68.142 (was `TextRow`) |
| `form rows` | 1958 | The rows, in the order of their numbers. | 1.1.68.142 (was `text rows`) |
| `form row name` | 2065 | The spelling of a row: its key in the rows and its name in the dumps and in the tree of the checker; no source reads it. | 1.1.68.142 (was `text row name`) |
| `form row` | 1964 | The row of a form (16 R3): the text of a value reads its operand; the join of texts and an agent take the rest of their operands, each read; an agent hands its step and its first state to a thread of its own, that state by value. | — |
| `agent makers` | 1975 | The functions of the library that make an agent of a kind, one for each number of operands: of a step, or of a step and a state. | — |
| `agent maker` | builtins.ridgun | 1980 | The call of n operands of a function that makes an agent, whose first operand is the step. | — |
| `parallel list map` | 1986 | `prp map` of the runtime library, of a list and a function: `||map`, `par map` and the map of a tensor on threads (16 R15). | — |
| `parallel list filter` | 1989 | `prp filter` of the runtime library: `||filter` and `par filter`. | — |
| `parallel lines` | 1992 | `prp lines` of the runtime library: the `||` lines of one group. | — |
| `WalkDrive` | builtins.ridgun | 1999 | The walks of the library that carry a map of a tensor (16 R15): how the places are gone over, and what is done with the result at each. Such a map is lowered to a call of one walk, given its drive; the walk is that `of parts` when the function of the map takes the tensor of the axes given whole. |
| `WalkUse` | builtins.ridgun | 2001 | — |
| `walk drive` | builtins.ridgun | 2003 | — |
| `walk use` | builtins.ridgun | 2007 | — |
| `walk named` | builtins.ridgun | 2015 | — |
| `every walk` | builtins.ridgun | 2019 | — |
| `library of row` | builtins.ridgun | 2026 | Every function of the library a call of row k may come to: those its row lists and, for a map of a tensor, every walk, as which one the types of the call say (stage 5). |
| `maps tensor row` | builtins.ridgun | 2031 | — |
| `carries map` | builtins.ridgun | 2036 | — |
| `serial list map` | 2043 | `prl map` of the runtime library: `map` and `seq map` of a list (16 R7). | — |
| `serial list filter` | 2046 | `prl filter` of the runtime library: `filter` and `seq filter` of a list. | — |
| `serial list fold` | 2049 | `prl fold` of the runtime library: `fold` of a list. | — |
| `mapping calls` | 2052 | The library calls that carry the list form of a row that maps a tensor, read of its `Mapping`: on threads `prp map`, else `prl map`; a fold `prl fold`; a map in place none. Why read of the mapping: the row of `map` serves a list and a tensor, and its list form follows from how its results go, with no second field. | — |
| `library row` | 2060 | A row carried by functions of the runtime library. | — |
| `AgentKind` | 2077 | The kind of an agent form: of a step (`agent f s`) or a sink (`agent sink f s`); S and N hold it. | 1.1.68.142 |
| `SinkFull` | 2080 | What a sink does with a message that finds its mailbox full: drops it, or waits. | 1.1.68.142 |
| `agent word` | 2083 | `agent`, the first word of the form (ADR-0033 rule 4). | 1.1.68.142 |
| `agent kind words` | 2086 | The words of each kind: `agent`; `agent sink`. | 1.1.68.142 |
| `sink word` | 2090 | `sink`. | 1.1.68.142 |
| `mailbox word` | 2093 | `mailbox`, the word of the option of the mailbox. | 1.1.68.142 |
| `drain word` | 2096 | `drain`, the word of the option of the drain. | 1.1.68.142 |
| `sink fulls` | 2099 | Both ways a full mailbox is met. | 1.1.68.142 |
| `full word` | 2102 | `drop`, `block`. | 1.1.68.142 |
| `full of word` | 2106 | The way a word names, by `full word`. | 1.1.68.142 |
| `sink mailbox default` | 2113 | No bound: the mailbox of a sink no option sets. | 1.1.68.142 |
| `sink drain default` | 2116 | 5 000 ms: the drain of a sink no option sets. | 1.1.68.142 |
| `mailbox code` | 2120 | The code of a mailbox the runtime takes: its size for `drop`, its size below 0 for `block`. | 1.1.68.142 |
| `ScopeKind` | 2128 | Every kind of scope a quota sets (FR-COMP-007): the kind of a setting in S (`SSetting`) and of a scope in N (`NScope`), one type for both, so stage 4 carries it. | 1.1.68.103 |
| `quota kinds` | 2130 | Every kind of scope, the order of the diagnostic that names them. | 1.1.68.103 |
| `quota word` | 2133 | The word that names a kind in a quota: its one spelling, read by the parser and written by the printers and the dumps (law 3). | 1.1.68.103 |
| `scope wraps` | 2140 | What a quota gives (ASSUMPTIONS A127): the value of its body, or a value the run time makes of two constructors by their names (`exit_region`): the one that holds the body's value when the quota held, and the one given when it was exceeded. | — |
| `scope calls` | 2147 | The calls of the runtime around the body of a quota (two `OwnCall`): the one that enters it with the setting, and the one that leaves it with the setting and the body's value and gives the quota's value (06, `Scope`: enter, the body bound, leave). | — |
| `quota kind of` | 2152 | The kind a word names, nothing for a word that names none: the parser's reading of the first word of a setting. | 1.1.68.103 |
| `decl type word` | 2165 | The meaning of a built-in word of a type: integer words `TyInt`, `Real`/`Float` `TyReal`, `Char`, `String`, `Bool`, `Unit`; `Actor` the agent (`TyVar "Agent"`); `Tensor` alone a tensor of no element type; any other word stays a name. The module pass calls it for a word no module in scope declares (`type name ctx`), so a type a module declares is chosen before the built-in one of the same name (ADR-0033 rule 2). |  |
| `type words` | builtins.ridgun | 2171 | Each word with a meaning, once. |
| `packed elem` | builtins.ridgun | 2179 | The word of an element type that has a meaning of its own in that place, and that meaning. |

## The table of scalar operations and the folds (06, loops; FR-COMP-031)

**Why.** A row of the registry that a word operation carries out names its row of one table, `ScalarOp`, in `bi_carried` (`ByWords o`) and in the field `op_fast` of an operator. `a_i + b_i` inside a loop and plain `a + b` on two `Int`s are one row and one path: layout writes `Scalar o kind` in both, and the meanings are written once, here (wrap at the width, a shift count taken mod the width, `shr` logical, `/` and `%` by zero give 0, an `Int` at 64 bits signed). The table that said which plain operations had a fast form (`WordFast`) is gone: it was a second table of the same operators. The folds of a tensor (`tensor sum`, `tensor min`, `tensor max`) are carried as `Folds ReduceOp`, so the lowering makes them the output of a loop (point 11). Not chosen: a column of "loop operators" beside the fast table (two tables of one fact), a row per kind of element (the kind is data of the statement, not of the row).

**Why fold takes its first value.** The first value of a list `fold` goes to the function at the first step: the row is the library function `prl fold` (`serial list fold`), which passes the value it was given on as its own argument, so by 16 R2 it is owned at each step when the caller gave it at its last use. A value of one holder, such as a record whose list grows at each step, then stays of one holder along the whole fold, and the list grows in place. When the row borrowed it, a second holder was made before the first step, so the first step copied the whole value, at every fold started on a value made before it: a fold inside a fold copied everything made so far, once per block, which grows with the square of the code. A fold over a region of a tensor is a loop or the library fold of the region (16 R16) and reads its first value the same way. Not chosen: a copy-on-write check inside the function (the holder count is right only if the row says what it does with the value; law 3).

| Function or type | File | Line | What it does |
|---|---|---|---|
| `ScalarOp` | builtins.ridgun | 1045 | The table of scalar operations (06, loops): one row for each operation an operator does on two numbers, the same on two `Int`s and on element i of tensors (FR-COMP-031 point 9). What it means at an element kind is written by `scalars expanded` of back/lir/expansion, once: it wraps at the width, a shift or rotation count is taken modulo the width, `shr` is logical, `/` and `%` by zero give 0, and are signed at 64 bits (FR-COMP-031 point 3). On two `Int`s layout writes a sum, a difference or a product with no fault of 63 bits in place, else the entry of the row; a comparison; `and`, `or`, `xor`, `not`; the others take the entry of the row, which is the meaning of the operation on numbers of any size. |
| `ReduceOp` | builtins.ridgun | 1480 | One number from all the elements: their sum, the smallest, the largest (0 when there is none). |
| `row carrying` | builtins.ridgun | 1073 | The row of the registry of two operands carried out by a scalar operation, the first as the registry is numbered: a stage that writes an operation of its own on words (the test of a turn, 16 R18) names it so, never by its spelling. |
| `row working` | builtins.ridgun | 1077 | The row of scalar operation o on operands of what `over` says, by which a stage names an operation it writes of its own: whole numbers, or two texts. |
| `rows of scalars` | builtins.ridgun | 1082 | Each scalar operation that carries out a row of two operands, with the number of the row: `idem`, for the optimiser asks it at every loop and the registry was made again for each question (FINDINGS E566). | |
| `scalars numbered` | builtins.ridgun | 1085 | Those rows, with the registry numbered from k. | |
| `row of same` | builtins.ridgun | 1092 | The row that compares values of a type with no real inside, where row k is `==` or `!=` between values of any type. |
| `rows by name` | builtins.ridgun | 1101 | The number of each row by its name, worked out once. |
| `row scalar` | builtins.ridgun | 1105 | The row of the table of scalar operations registry row k is carried out by, when it is one. |
| `row list` | builtins.ridgun | 1320 | What a row does with lists, when it is carried so (`OnLists`): two lists joined, or an item put before a list (16 R6). |
| `left decides` | builtins.ridgun | 1051 | The value of a truth on the left that decides an operation on two truths alone (its absorbing value): false for `and`, true for `or`, none for the others; the right is then not evaluated (FR-COMP-013 point 2). On whole numbers and tensors both sides are evaluated. |
| `carried scalar` | builtins.ridgun | 1111 | The operation on words a row of the registry is made by, when it is made so. |
| `row reduce` | builtins.ridgun | 1131 | The fold registry row k is, when it is one. |
| `carried reduce` | builtins.ridgun | 1137 | The fold of a tensor a row of the registry is made by, when it is made so. |
| `row told at` | builtins.ridgun | 1157 | Whether registry row k reads the word its operand is the place of (`ToldAt`). |
| `row asks waits` | builtins.ridgun | 1165 | Whether registry row k asks if a function may wait (`WaitsAsked`). |
| `row runs` | builtins.ridgun | 1173 | Whether registry row k runs a function it is given. |
| `function given` | builtins.ridgun | 1179 | Whether a row of this type takes a function. |
| `is function type` | builtins.ridgun | 1185 | Whether a type of a row is that of a function. |
| `row waits` | builtins.ridgun | 1191 | Whether registry row k may wait for another thread, a process, the clock or the network. |
| `row makes tensor` | builtins.ridgun | 1365 | Whether registry row k makes a tensor of the items of the list it takes, of the element kind of the type it gives (`MakesTensor`): the build knows the kind, the runtime reads no item for it. |
| `row lanes` | builtins.ridgun | 1387 | What registry row k is on lanes, when it is carried so (`ByLanes`). |
| `carried lanes` | builtins.ridgun | 1393 | The row of operations on lanes a row of the registry is made by, when it is made so. |
| `row operand grouped` | builtins.ridgun | 1414 | Whether operand j of registry row k is a group, read by its elements, and not an immediate (a number at its place, `operand word`). |
| `row operand run` | builtins.ridgun | 1422 | Whether operand j of registry row k is a function, which the row runs. | — |
| `function taken` | builtins.ridgun | 1425 | — | — |
| `grouped word` | builtins.ridgun | 1430 | Whether a type a row takes is a group: any but `Int`, the type of an immediate. |
| `row copies` | builtins.ridgun | 1436 | Whether registry row k is its one operand copied by its type (`ByCopy`). |
| type `BytesRow` | builtins.ridgun | 124 | Words of a width in bytes, read from the bytes or written to them, in a byte order (`InBytes`). |
| `RegionRow` | builtins.ridgun | 135 | What a row does with a region (16 R16; ASSUMPTIONS A191): the count of its places, a product of the counts of the axes gone along; the value at a place, the element or, when axes are given whole, the tensor of those axes there (`region_read_at`, `region_part_at`); the element written at a place, or the elements of the axes given whole from those of a tensor, which is only read; the tensor it is a region of; a new tensor of the results of a map at each place, each a tensor, stacked after the axes gone along, of the kind of the value the row gives. A place is the number of a place gone along in their order, the last axis fastest. The layout writes each as words: an element of a number is read and stored where it lies; a value, a tensor of the axes given whole, or an element the word of the kind does not hold takes the entry of the read or the write. |
| type `BytesWay` | builtins.ridgun | 137 | Read from the bytes or written to them. |
| type `ByteOrder` | builtins.ridgun | 139 | The first byte the high one (`BigFirst`) or the low one. |
| `row bytes` | builtins.ridgun | 1197 | The words registry row k copies between bytes and a tensor, when it is carried so (`InBytes`). |
| `row region` | builtins.ridgun | 1219 | What registry row k does with a region, when it is carried so (`OnRegion`). |
| `stretch steps` | builtins.ridgun | 1243 | The scalar steps of a stretch, about (16 R18). A range longer than one is offered while a processor is free, so a stretch is the work of ten offers that nobody comes for, at least: the power of two next above ten such offers over the shortest step, that of an operation on a group. It stays short beside the 50 microseconds a worker takes to wake (core/agents.ll, `rg_look_ns`), for a thread hears that others would take work at most one stretch late. | — |
| `row steps` | builtins.ridgun | 1247 | The scalar steps row k takes, by how it is carried; none said where the operands decide them, or the entry does the work. |
| `carried steps` | builtins.ridgun | 1254 | The steps of one way to carry a row (16 R18): one for what the code does in place on one value, a group or a word; none for what only names a place or reads a word of the record of the thread. |
| `range steps` | builtins.ridgun | 1274 | The steps of a row on a range of places: one for an end of a part, read where the range lies; none is said of what an entry does. |
| `region steps` | builtins.ridgun | 1287 | The steps of a row on a region whose form is in view: a row of it read is a group read, and written it is named where the group is made. |
| `row puts` | builtins.ridgun | 1298 | Whether registry row k puts a value at a place of a block of results (`PutAtPlace`). |
| `row number at` | builtins.ridgun | 1305 | Where the number that registry row k gives lies in its operand, as the machine has it, when the row reads it there: an end of the part a thread holds of a range on offer (16 R15). |
| `row range` | builtins.ridgun | 1312 | What registry row k says of a range of places, when it is carried so (`OnRanges`). |
| type `CountKind` | builtins.ridgun | 142 | What a count read in place counts: the bytes of a text, the items of a list. |
| `LaneRow` | builtins.ridgun | 148 | What a row on lanes is (FR-COMP-034 point 11): lanes picked from one group or two at the positions its list writes (`group pick`); the bytes of a group read as lanes of another width (`group as`); a group written with its numbers (`group u32 [..]`, point 12); an instruction of the processor (`cpu aesenc`, points 2 and 11). |
| `row count` | builtins.ridgun | 1342 | What registry row k counts in place, when it is carried so (`CountRead`). |
| `row library calls` | builtins.ridgun | 1458 | The calls of the runtime library that carry registry row k: its own for a row `ByLibrary`, those of its list form for a row that maps a tensor (`mapping calls`); none for a row its entry carries. |

**Why `str len` and `list len` are counts read in place (FINDINGS E389).** The length of a text is the word after its header, and the length of a list is the length of its vector less the place it starts (common/repr): the build knows where they lie, so the row says so (`CountRead`) and layout reads them (`count read`), as it reads the word a thread asks for `ToldAt`. Not chosen: their entries (`str_len`, `list_len`: a call for one or two loads); a scalar operation of the table (`ScalarOp` is an operation on words, not a read of a block); a test in layout of the names of the rows (a condition on a name, against law 4).

**Why the twelve rows of words in bytes are copied by the layout (FINDINGS E389).** `tensor get le32` and the others read or write words at places the program gives, in the bytes of a `Tensor[U8]`: loads and stores of bytes, shifts and a bound, all of which L has. The row says what it copies (`InBytes (BytesRow way width order)`), and layout writes the loop (`bytes words`); the byte order is the order of the places of the bytes (`byte places`), so one loop does both orders. The entry stays the path of what the words do not decide: an operand that is a boxed `Int`, no word, and a range outside the bytes. So the message of that stop has one home, the runtime. The range is checked with no product that can wrap (`range kept`, and `rg_words_fit` the same): the bytes left after the place and one word, divided by the step, bound the steps. Before, the runtime multiplied the steps and the step, and a product past 2^64 let a word far outside the bytes be read (a fault of signal 11). Not chosen: a byte swap in L (no generator has one, and the loads of bytes and their shifts are the same words, which LLVM joins into one load); a check of each word inside the loop (one check before it bounds them all).

**Why putting a result in its place is a kind of its own** (`PutAtPlace`). It has no entry to fall back to, as a row on words has. It gives back unit and takes its last operand. And no pass makes a list of it, as the rows on lists.

## `lib/common/specs.ridgun` (79 lines)

What an import says of a file, by its text alone: the folder path of a module, the name of the module a path ends in, and the word of the prelude. Of level 1 (09 §1): it reads no file and knows no table. `import prelude` names the prelude, which every program has already (FR-COMP-024): it reads no file and does nothing. The module of the prelude, file 0 of the graph: an import names it so, and it is no file. The module an import names, as a module line writes it: its words joined by `/`, with no extension. What stands before the extension of a name, the first of the list it ends with; none when it ends with none of them, or is no more than one.

| Function or type | Line | What it does |
|---|---|---|
| `is prelude spec` | 14 | `import prelude` names the prelude, which every program has already (FR-COMP-024): it reads no file and does nothing. |
| `prelude module` | 18 | The module of the prelude, file 0 of the graph: an import names it so, and it is no file. |
| `spec module` | 22 | The module an import names, as a module line writes it: its words joined by `/`, with no extension. |
| `mod name of spec` | 25 | The module name of a spec: without its extension, dots read as slashes, the part after the last `/`. |
| `stem of` | 30 | What stands before the extension of a name, the first of the list it ends with; none when it ends with none of them, or is no more than one. |
| `library exts` | 36 | Gives `[".ridgunlib", ".rglib"]`. |
| `source exts` | 42 | Source and library file extensions, newest first. `.rg` and `.rglib` are the names before 1.0.10 (ADR-0010): they are still read, after the new names, so projects that have not renamed their files keep building. |
| `source ext` | 46 | The extension a source file is written with. |
| `strip module ext` | 50 | The path without its source or library extension. |
| `module exts` | 53 | The library extensions, then the source extensions. |
| `stem or whole` | 57 | A name without its extension, when it has one of the list; else the name. |
| `norm spec path` | 62 | A spec with a module extension stays. Else each `.` becomes `/` (`pk.db.mod` gives `pk/db/mod`). |
| `has module ext` | 67 | True when the spec ends with a source or library extension. |
| `after last slash` | 71 | The text after the last `/` of a path, all of it when it has none. |
| `is library spec` | 77 | A path names a bundle by its extension: a folder held in one file (ADR-0036 point 2). |
