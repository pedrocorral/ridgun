# src/main/ridgun/lib/common/builtins.ridgun: function reference

Written with the source on 2026-12-09 (ridgunc 1.1.29). One row for each function, in source order.

Source: `src/main/ridgun/lib/common/builtins.ridgun` (423 lines). It imports `ast` and `names`. `parser`, `typecheck` and `compiler` import it.

## (top of file) (lines 1-15)
The one registry of the built-ins (ADR-0033): what the language gives without a declaration. Every phase reads it here. A built-in is a name of the last tier of every scope (ADR-0031 rule 1): a name of the program, own or imported, comes before it. A function is spelled with the words of its name joined by `_`, the spelling the reading gives a name of several words. The facts of the other phases (type, lowering) are added to the row of each function when that phase moves here (TASK-0118).

Type declared here: `RBuiltinFn = BuiltinFn String Int` (line 15): the spelling and the arity.

## The functions (lines 17-65)

| Function | Line | What it does | Cost and notes |
|---|---|---|---|
| `builtin fn rows` | 24 | Every row: the rows of the seven families below, joined. | Made once by the callers that read it (`builtin fn map`, the parser's `builtin arity entries`). |
| `text fn rows` | 28 | Texts and numbers (16; `list_str_len` and `trim_str`, rows with no type, are removed in 1.1.54, FINDINGS A158). | One line: a list literal does not go across lines. |
| `tensor fn rows` | 32 | Tensors, bytes, sorting and hashes (39). | |
| `system fn rows` | 36 | Files, processes, the clock and the command line (51): what acts on the world, which only driver/ calls (01 S2, read by `ridgunc lint`). | |
| `target fn rows` | 41 | What the program is built for: `sys os` and `sys arch` (2). They read nothing of the world when the program runs, so S2 does not count them; up to 1.1.68.43 they were rows of `system fn rows` and the I/O ratchet named them to leave them out. | |
| `world statements` | 57 | The statements of the grammar that act on the world: `echo`. | Read by `ridgunc lint` (S2). |
| `rest fn rows` | 47 | The functions of the registry whose last parameter takes the rest (`T...`): their words and the holes before it (`fn :: echo String... => ()`; `ask <ag> <msg...>`, the agent first, FR-COMP-009 point 2). | 1.1.68.79; 1.1.68.80: `ask` |
| `world op rows` | 53 | The operators of the grammar that act on the world, read by stage 3 alone: `out` writes its text and gives it (docs/lang/spec.md: `op :: String out => String`), the template `_ out`. | 1.1.68.147 |
| `net fn rows` | 61 | The network (11). | |
| `agent fn rows` | 65 | Agents and channels (17). | 1.1.68.80: `send_to` and `ask_to` with their places, `send _ to _` and `ask _ to _`, as they are written (as `send_through`) |
| `cpu instructions` | 75 | The instructions of the processors a variant may name (`cpu aesenc`, FR-COMP-034 points 2 and 11): name, architecture, operands, the name of the code generator (type `CpuInstruction`); nine for x64, nine for arm64. Was `cpu x64 base` and `cpu arm64 base` of cpuops. | 1.1.68.151 |
| `cpu instruction code` | 79 | The name the code generator has for an instruction of an architecture; "" for a name it has not. cpuops reads it. | 1.1.68.151 |
| `cpu instruction rows` | 86 | The rows of the registry the instructions are called by: `cpu`, the name, a hole for each operand; a name two architectures share is one row. Stage 3 adds them after the operations of the world. | 1.1.68.151 |
| `instruction row` | 89 | One instruction's row, unless one of its spelling is already there. | 1.1.68.151 |
| `builtin spelling` | 95 | The spelling of a row of the registry. | 1.1.68.151 |
| `cpu spelling` | 100 | The spelling of the row of an instruction: `cpu_` and its name. | 1.1.68.151 |
| `instruction spelled` | 104 | The instruction a spelling of the registry calls, when it calls one; A2 writes its call as the form of the instruction. | 1.1.68.151 |
| `list fn rows` | 114 | `map`, `filter`, `fold` and their parallel forms (9), and since 1.1.54 `list len`, `list nth or`, `list last or` and `list drop`, which read what the run time keeps of a list (built-ins 171 to 174, FR-COMP-024 point 4). | |
| `OpWritten` | 80 | Whether an operator is written with a mark or as a word. | 1.1.68.70 |
| `OpJoin` | 82 | How an operator joins what stands beside it: to the left, to the right, neither way (two of one level do not stand side by side), before its operand, as the pipe, or after its operand with a type after it (`as`, 1.1.68.128). | 1.1.68.70 |
| `Operator` | 84 | An operator of the language: its spelling, how it is written, its level (a higher level binds tighter), how it joins. A word operator is an operator only where no name takes it as one of its words (docs/lang/spec.md). | 1.1.68.70 |
| `operators` | 86 | The table of operators, one row each: `->` the pipe (0); `and`, `or`, `xor` (1); `not` before its operand (2); the comparisons, which join neither way (3); `+ - ::` and `:` to the right (4); `* / % @` and the words of the shifts and products (5); `as`, after its operand with a type after it, joined from the left (5: `a * b as U8` is `(a * b) as U8`; FR-COMP-031 point 13, 1.1.68.128), a form with no symbol, the keyword only before a type (docs/lang/spec.md, keywords and names), and of level 0 for the old reader, which reads `as` and its type as one mark. The lexer, the reader of names and the reader in use (`mark level`, `mark prefix`) read it. | 1.1.68.70 |
| `WordFast`, `OrderKind`, `op_fast` | 153 | What layout writes for an operator whose operands are words: a sum, a difference, a product with the test of 63 bits, a comparison, `and`, `or`, `xor`, `not`; `NoFast` calls the entry of the row. | A field of each row (2026-12-18, ASSUMPTIONS A142), not a test of the spelling. |
| `operators base`, `called operators`, `is call`, `operator of row` | 161 | The operators that are calls, each with a row of the registry from `operators base` in this order; the pipe and `as` are forms, with none; the operator of a row. | One list for the numbers and the lookups (FINDINGS E314: the lookup read all operators, two places off). |
| `operators by spelling` | 137 | The operators by their spelling, made once. | 1.1.68.70 |
| `operator spelled` | 140 | The operator of a spelling; none for a word or mark of no operator. | 1.1.68.70 |
| `mark spellings` | 148 | The spellings of the lexer written with marks: those of the grammar, those of the operators, and the built-in operators spelled with a mark (the parallel `map` and `filter`). |  |
| `symbol marks` | 151 | The marks of the grammar, then those of the operators written with a mark. |  |
| `sign marks` | 158 | The marks that, written against a number where it may be signed, make it negative (`-1`): the language has negative numbers, and no operator of one operand spelled with them. | 1.1.68.75: ASSUMPTIONS A86 |
| `placeholder word` | 163 | The word that, written after a pipe, stands where the value of the pipe goes (FR-COMP-014 point 2). | 1.1.68.78 |
| `wildcard word` | 168 | The word that, where a pattern stands, matches any value and binds nothing. | 1.1.68.81 |
| `otherwise word` | 173 | The word that takes every value: in guards the option no condition guards, in alternatives a pattern that matches any value. | 1.1.68.83 |
| `range mark` | 178 | The mark between the two ends of a range of an axis in a place of a subscript (`m_(a..b, c)`, FR-COMP-010 point 2): a row of the table of marks and no operator, so anywhere else it is a mark no operator reads. | 1.1.68.99, ASSUMPTIONS A101 |
| `mutable word` | 183 | The word before a local whose value a later statement may change: `mut x = e`. | 1.1.68.83 |
| `lambda parameter text` | 188 | What both readers say of a parameter of a lambda that is no name, `_` or tuple of them (ADR-0040 point 1): the text in one place (1.1.68.129; it was the old reader's `lambda param message`). | 1.1.68.129 |
| `unbindable` | 195 | The words the grammar reads wherever they stand: the operators written with a word, `otherwise` and `mut`. Such a word names nothing: no pattern, parameter, local or field is spelled with it. `as` names things outside its form (docs/lang/spec.md, keywords and names; 1.1.68.128). | 1.1.68.116 |
| `spelled by word` | 198 | True for an operator written with a word (`and`, `not`), false for one of marks or for none. `as` is not: it is the keyword only where its form starts (1.1.68.128). | 1.1.68.116 |
| `nothing named` | 203 | What is said where a word that names nothing is bound, with what it was written for: the one wording of the 3a and stage 4 diagnostics. | 1.1.68.116 |
| `condition word` | 208 | The operator whose first use at the level of an alternative starts its condition (FR-COMP-038 point 3). | 1.1.68.83 |
| `processor word` | 214 | The word before the processor in the head of a variant of `arch` (`on x64`). | 1.1.68.81 |
| `groups word` | 217 | The word before the number of groups in the head of a variant (`by 2`). | 1.1.68.81 |
| `cons mark` | 222 | The mark of the operator that joins the head of a list to its rest: in a pattern, `Cons` (03 §5). | 1.1.68.81 |
| `grammar marks` | 225 | The marks the grammar reads, with which no operator is written (`..` of a range, 1.1.68.99); the two spellings of the removed options are rows so that the layout can say they are not part of the language (FR-COMP-041). | 1.1.68.70 |
| `check fn rows` | 244 | The counters of the memory manager (4). Up to 1.1.53 `assert_equals` and `assert_true` were rows too, with no type: the asserts are functions of the module `test` that stable writes (FINDINGS A158). | |
| `builtin fn map of` | 247 | Puts each row in a map, spelling to arity. | Tail call over the 153 rows. |
| `variadic builtin set`, `variadic names of`, `types have variadic`, `builtin takes any count` | 74 | The built-ins whose last parameter takes any number of operands (`TyVariadic` in their type, `builtin fn types`): given fewer operands than their arity they are called, never partial (`sys call 39` pads the rest with zeros, `pad syscall args`). Read from the types, not named (1.1.38, FINDINGS A79). | Made once (`idem`). |
| `builtin fn map` | 210 | The map of every row, made once (`idem`). | |
| `builtin fn arity` | 282 | The arity of a built-in function, -1 for a name that is none. | One search of the map. |
| `is builtin fn` | 285 | Whether a name is a built-in function. | One search. |

## Internal forms, types, constructors and the grammar (lines 63-165)

| Function | Line | What it does | Cost and notes |
|---|---|---|---|
| `is prim type` | 289 | A primitive type: one of `prim type set`. | One search of a map made once. |
| `prim type names` | 293 | The types of numbers, texts, characters and truth (15), by name: the one list stage 3b makes their rows from. | |
| `prim type set` | 296 | The set of `prim type names`. | `idem`. |
| `is builtin type` | 300 | A primitive type or a type the runtime gives. | |
| `is runtime type` | 305 | A built-in type that is not primitive: one of `runtime type set`. | One search of a map made once. |
| `builtin typedefs` | 313 | The built-in types with a declaration (1.1.68.64, moved from the checker): `Channel` (no constructor), `SysOs`, `SysArch`, `Maybe A`, `Result T E`, `Timeout`, `ChanErr` (the member `Timeout`), `Agent A B`, `SinkAgent A B`. The one home of their parameters, constructors and members: the checker binds them as types of the program; `runtime type set`, `generic runtime types`, `builtin ctor table` read them. | `idem`: made once. |
| `list type word` | 319 | The word of the row of the type of lists, `[]`: `[A]` is that type applied to `A` (03 §3). No source writes it as a name. | 1.1.68.68, A67. |
| `tensor type word` | 323 | The word of the row of the tensor a type of the registry writes (`TyTensor`). | 1.1.68.68, A71. |
| `undeclared ctors` | 330 | The constructors of the undeclared built-in types as the variants of their types, read by stage 4 alone: `Tensor _`, the literal of a tensor with the list of its values (FR-COMP-020 point 3). Another tensor type gets one when a text of the language gives it a literal. | 1.1.68.102, ASSUMPTIONS A106 |
| `registry typedefs` | 334 | The types with constructors of the registry: the declared ones and the constructors of the undeclared ones; 3d reads the fields of a constructor of the registry from them. | 1.1.68.102, ASSUMPTIONS A106 |
| `undeclared runtime types` | 337 | The built-in types the runtime gives with no declaration, known by name only: `Unit`, `Actor`, `Tensor`, `Tensor_GPU`, `Byte`, `Ptr`, `Fd`, `Socket`, `Pid`, `Any`. |  |
| `runtime type set` | 341 | The names of the declared and the undeclared built-in types. Read from the declarations, `SinkAgent` is in it (E95). | `idem`. |
| `declared type name` | 344 | The name of a declaration. |  |
| `generic runtime types` | 352 | The built-in types with parameters and how many, in the order of their declarations: `Maybe` 1, `Result` 2, `Agent` 2, `SinkAgent` 2. |  |
| `types left out` | 363 | The last parameters of a built-in type that a written type may leave out, after those of its declaration: what an agent keeps (`Agent In Out`, FR-COMP-009 point 5). | 1.1.68.68: moved from a clause on the name in front/check/infer (E98, A75). |
| `left out of` | 366 | How many parameters a built-in type may leave out, by its word; none for any other. | Read by infer (`unify walked`), typecheck and stage 3d (`type most`). |
| `left out kept` | 369 | The count of one row of `types left out` when it is that of the word. |  |
| `generic of typedefs` | 355 | The walk of `generic runtime types`. |  |
| `is builtin ctor` | 385 | A primitive type used as a conversion, or a constructor the runtime gives. | |
| `is runtime ctor` | 416 | A constructor of a built-in type: one `runtime ctor fields` knows. |  |
| `is grammar word` | 443 | The words the grammar reads (ADR-0033 rule 4): `to`, `in`, `as`, `with`, `not`, `and`, `or`, `xor`, `out`, `otherwise`, `agent`, `send`, `ask`. Such a word heads its own form: it is never the operand moved before a name, and a word left alone is never taken as a name of a module not seen. | Clauses on the text. |
| `form operation` | 469 | The operation a form of one word is when written with `to`: `send` gives `send_to`, `ask` gives `ask_to`, any other word itself. The reader gives it (`rd read form`, 1.1.39, RG-133). |  |
| `form prefix operation` | 476 | The operation of a form written with the agent first and no `to`: `ask` gives `ask_to` (FR-COMP-009 point 2), any other word "". |  |
| `begins statement` | 482 | `echo`, `send`, `ask`: a line that begins with one is a statement, never the head of a guard. | |

## The facts of the phases (lines 174-423)
Moved from typecheck.ridgun and compiler.ridgun in 1.1.30 (TASK-0118): one table for each fact, keyed by the spelling of the built-in.

| Function | Line | What it does | Cost and notes |
|---|---|---|---|
| `u8 elem ty` | 493 | Gives `TyVar "U8"`. | |
| `u8 tensor ty` | 496 | Gives the type `Tensor[U8]` without dimensions. | |
| `make option type` | 499 | Gives `TyCon "Maybe" [t]` (since 1.1.26; it was the text `"Maybe T"`). | |
| `option type word` | 503 | The word of the option type of the prelude, `Maybe`: `make option type` and adapter A2 ask it. | 1.1.68.109 |
| `agent ty` | 651 | `Agent M R`: the type of an agent taking messages M and giving R. | |
| `sink agent ty` | 654 | `SinkAgent M S`: the type of a sink agent taking messages M and keeping a state S. | |
| `any agent ty` | 657 | `Agent A B`, with the variables of a built-in signature. | |
| `any sink agent ty` | 660 | `SinkAgent A B`, with the variables of a built-in signature. | |
| `builtin fn types` | 663 | Gives the signatures of the builtin functions: the entries on one source line (agents and channels: a built-in that takes either kind of agent has one signature for each, `(Agent A B)` and `(SinkAgent A B)`, and `receive_from`, `try_receive_from`, `agent_state` give `B`; strings, tensors of bytes and words, files, `map`/`filter`/`fold` and their parallel forms, `sys_*`, `net_*`, `cmm_*`, `real_to_bits`, `real_from_bits`). | Builds the list at each call; called once, by `program all`. |
| `word builtin bits` | 669 | 16, 32 or 64 for `tensor_put_le16/32/64`, `tensor_put_be16/32/64`, `tensor_get_le16/32/64`, `tensor_get_be16/32/64`; 0 for another name. The comment (FR-COMP-031): `tensor put le32 dst off stride src` and `tensor get be64 src off stride n`. | Up to 12 string comparisons for another name. `check expr` calls it for every call with four arguments, twice when it is a word builtin. |
| `pure builtin names` | 687 | The built-ins that only give a value: a line of a block that calls one and is not the last does nothing, and the type checker refuses it. The internal forms of that kind are the type checker's (`pure form names`). | |
| `builtin call id` | 690 | Maps the built-in functions to their lowering numbers (moved from compiler.ridgun in 1.1.30; `mailbox`, `channel` and the internal form `__rg_field_put` are no longer in it: `call id of`) between 0 and 157. Gives -1 for any other name. Line 1451: ids 136 to 140 are the Int and Real conversions (FR-COMP-027). | Several names share an id: the six `tensor_put_*` names give 146, the six `tensor_get_*` names give 147; `map`/`seq_map` 53, `par_map` 54, `filter`/`seq_filter` 55, `par_filter` 56; `receive_from`/`chan_recv` 32. Comment at `group_as_u64`: 157 is what makes `group as u64` a builtin for the passes that ask `builtin call id`; `lower expr` lowers its calls to builtin 161, and the runtime keeps 157 for a packed group (docs/compiler/FINDINGS.md, C8). Clauses are tried in order, so a name near the end costs about 128 string comparisons. |
| `builtin zero arg id` | 829 | Maps the built-ins of no operand (moved from compiler.ridgun in 1.1.30, without `mailbox` and `channel`) that take no argument to builtin ids: 0 to 7, 70, 72, 73, 86, 100 to 102. Gives -1 for any other name. | `mailbox`, `new_mailbox`, `channel`, `new_channel` all give 1. |
| `is agent builtin` | 919 | The 9 built-ins of the agent model. | |
| `is agent call name` | 932 | A call of the agent model: the forms `agent` and `agent sink`, or a built-in of agents (`is agent builtin`, the registry). | |
| `is shadowable builtin name` | 938 | True when the name is a call of the runtime (`builtin call id`), a function of the registry (`is builtin fn`) or a call of the agent model: a definition of the program with that name shadows it (ADR-0008 point 5, `shadow builtins`). Moved from compiler.ridgun in 1.1.39, where it asked `call id of`. |  |
| `builtin value types` | 942 | Comment: the type of a built-in of no operand used as a value: the result of its type. Up to 1.1.29 a second list (`builtin local types`, typecheck.ridgun), with the aliases `mailbox` and `channel`. | |
| `value types of` | 945 | The rows of the form `TyFun [] r`, as `r`. | |

## How the back ends call each lowering number
ADR-0032 rule 1 (1.1.31). Types declared here: `RHelperShape = OnFrame | OnFrameCount | OnNothing | OnTextIndex` (the arguments of a helper) and `RBuiltinOwner = BuiltinHelper RHelperShape String | BuiltinRuntime Bool`. The symbols are exports of src/main/runtime/abi/helpers.ll and inline.ll; tests/runtime/run-cli.sh checks each one is defined there. Why a table keyed by the number and not by the spelling: the back ends see numbers, and most of the numbers here are internal operations of the lowering (the agent model, tensor rows and columns), which have no spelling of the language.

| Function | Line | What it does | Cost and notes |
|---|---|---|---|
| `builtin owner` | 890 | How each number is called, from its row (`builtin owner rows`): 11 helpers by symbol, 11 numbers the runtime runs itself (channels, jobs, replies: `BuiltinRuntime True`), every other number through `__rg_rt_builtin`. | A map by number, made once (`idem :: builtin owner map`). Up to 1.1.36 its clauses were keyed by the numbers, a copy of the numbers of the other tables (FINDINGS E11). |
| `builtin owner rows`, `owner helper rows`, `owner tensor helper rows`, `owner runtime rows` | 607 | One row for each number that is not called through `__rg_rt_builtin` alone, under the spelling of its call. | |
| `owner map of`, `builtin owner map` | 619 | The owners by number (`call number` of each spelling). | |
| `runtime call rows` and its four families | 638 | The calls of the runtime that the compiler makes itself, which no name of a program calls: one row each, the spelling of the operation (most are the labels of the switches of src/main/runtime/core/*.ll) and its number. | Up to 1.1.36 each place wrote the number: 110 sites of the lowering, and the x86-64 encoder, the PE writer, the WebAssembly and LLVM back ends chose by it (FINDINGS E11). |
| `runtime call map of`, `runtime call map`, `runtime call id` | 658 | The number of a call the compiler makes itself, -1 for a spelling that is none; the map is made once. | |
| `call number` | 1038 | The lowering number of a spelling: a built-in function's (`builtin call id`) or a call the compiler makes itself (`runtime call id`). The compiler writes its calls, and the back ends tell them apart, by it. | The spellings of the two tables differ. |
| `is runtime owned builtin` | 1052 | True for a number the runtime runs itself; the x86-64 encoder calls the runtime for it too. | |
| `owner is runtime` | 1055 | True for `BuiltinRuntime True`. | |

## Built-in types of errors (ADR-0039 rule 7, 1.1.46)
`Result T E = Ok T | Err E`, `Timeout = Timeout` and `ChanErr = Timeout` are built-in types, as `Maybe`: rows of `builtin typedefs`, from which `is runtime type`, `generic runtime types` (`Result`, 2) and `runtime ctor fields` (`Ok` 1, `Err` 1, `Timeout` 0) are read. `receive_from_timeout` is `Channel Int => Result A ChanErr`.

| Function | Line | What it does | Cost and notes |
|---|---|---|---|
| `builtin ctor type` | 392 | The built-in type of a constructor of a declared built-in type (`Some` → `Maybe`, `Ok` → `Result`, `Timeout` → `Timeout`, `Linux` → `SysOs`); nothing for `True`, `False`, a primitive type used as a conversion and a name that is none (1.1.68.64: `Maybe String`, was ""). |  |
| `BuiltinCtor` | 356 | A constructor of a declared built-in type: its type and the number of its fields. |  |
| `builtin ctor table` | 400 | Each constructor of `builtin typedefs` with its type and its fields; a member of a union is no constructor of it. | `idem`. |
| `ctors of typedefs` | 403 | The walk of `builtin ctor table` over the declarations. |  |
| `variant ctors` | 407 | The constructors of one declaration. |  |
| `PrimCtor`, `prim ctor rows` | 621 | The constructors of a primitive type: `True` and `False` of `Bool`, which has no declaration, each with the truth it stands for. | The truth is data (2026-12-18): layout holds such a constructor as the word of `repr` for its truth, never by its spelling or its order (ASSUMPTIONS A139). |
| `prim ctor truth`, `prim ctor named` | 627 | The truth a constructor of a primitive type stands for, by the spelling of its row. | Read by `back/lir/compose`. |
| `runtime ctor fields` | 425 | The number of fields of a built-in constructor: from `builtin ctor table`, else from `prim ctor rows`; nothing for a name that is none (1.1.68.64: `Maybe Int`, was -1). |  |
| `prim ctor fields` | 430 | The search of `runtime ctor fields` in `prim ctor rows`. |  |

## The key of what crosses to another agent (ADR-0041, 1.1.53)
The type checker writes a fact for each value that crosses to another agent, and the lowering reads it; both name the value by the same key. `thread call senders` and `senders of rows`, the names of the calls that sent a value, are removed: no pass reads them from 1.1.53.

| Function | Line | What it does | Cost and notes |
|---|---|---|---|
| `msg site key` | 895 | The key of an expression: its names and calls, its forms by `form word` (ADR-0043), its tuples and lists, without places (`EAt`) and moves (`FMove`); any other form is `?`. A name is itself: up to 1.1.68 a name with a bar was `?` (`msg site name`), because a fact was the text `function|key|way` (FINDINGS E37). | Two expressions of one key share their facts; facts that differ give the way that copies the most. |
| `msg site keys` | 905 | The keys of a list of expressions, joined by commas. | |

## The meaning of the built-in words of a type (FINDINGS E38, 1.1.68.19)
The parser gives every word of a type as a name; the module pass reads each name in the scope of its module, and a word no module in that scope declares gets its built-in meaning here. Up to 1.1.68 the checker read the meaning from the text (`parse type str`) after the module pass had rewritten the names, so a type of the program named like a built-in one (`type Real`) was the built-in one.

| Function | Line | What it does | Cost and notes |
|---|---|---|---|
| `is int type name` | 507 | True for `Int`, `Byte`, `U8`, `U16`, `U32`, `U64`, `I8`, `I16`, `I32`, `I64`, `Usize`. Moved from typecheck.ridgun in 1.1.68.19. | Up to 11 string comparisons. |
| `FormRow` | 474 | The rows of the registry a form of the grammar is built of, which no name reaches: the text of a value and the join (a text with code, FR-COMP-025), and an agent of each kind (FR-COMP-009 points 1 and 7). | 1.1.68.105; agents 1.1.68.142 (was `TextRow`) |
| `form rows` | 519 | The rows, in the order of their numbers. | 1.1.68.142 (was `text rows`) |
| `form row name` | 524 | The spelling of a row: its key in the rows, its name in the dumps and in the tree of the checker (`agent`, `agent_sink`); no source reads it. | 1.1.68.142 (was `text row name`) |
| `form row types` | 532 | Their types: the text of a value of any type; the join of any number of texts; an agent of a function and what follows it, whose types the checker reads from the function. | 1.1.68.142 (was `text row types`) |
| `AgentKind` | 492 | The kind of an agent form: of a step (`agent f s`) or a sink (`agent sink f s`); S and N hold it. | 1.1.68.142 |
| `SinkFull` | 495 | What a sink does with a message that finds its mailbox full: drops it, or waits. | 1.1.68.142 |
| `agent word` | 545 | `agent`, the first word of the form (ADR-0033 rule 4). | 1.1.68.142 |
| `agent kind words` | 548 | The words of each kind: `agent`; `agent sink`. | 1.1.68.142 |
| `sink word` | 552 | `sink`. | 1.1.68.142 |
| `mailbox word` | 555 | `mailbox`, the word of the option of the mailbox. | 1.1.68.142 |
| `drain word` | 558 | `drain`, the word of the option of the drain. | 1.1.68.142 |
| `sink fulls` | 561 | Both ways a full mailbox is met. | 1.1.68.142 |
| `full word` | 564 | `drop`, `block`. | 1.1.68.142 |
| `full of word` | 568 | The way a word names, by `full word`. | 1.1.68.142 |
| `sink mailbox default` | 575 | No bound: the mailbox of a sink no option sets. | 1.1.68.142 |
| `sink drain default` | 578 | 5 000 ms: the drain of a sink no option sets. | 1.1.68.142 |
| `mailbox code` | 582 | The code of a mailbox the runtime takes: its size for `drop`, its size below 0 for `block`. | 1.1.68.142 |
| `ScopeKind` | 492 | Every kind of scope a quota sets (FR-COMP-007): the kind of a setting in S (`SSetting`) and of a scope in N (`NScope`), one type for both, so stage 4 carries it. | 1.1.68.103 |
| `scope kinds` | 592 | Every kind of scope, the order of the diagnostic that names them. | 1.1.68.103 |
| `scope kind word` | 595 | The word that names a kind in a quota: its one spelling, read by the parser and written by the printers and the dumps (law 3). | 1.1.68.103 |
| `scope kind of` | 600 | The kind a word names, nothing for a word that names none: the parser's reading of the first word of a setting. | 1.1.68.103 |
| `decl type word` | 613 | The meaning of a built-in word of a type: integer words `TyInt`, `Real`/`Float` `TyReal`, `Char`, `String`, `Bool`, `Unit`; `Actor` the agent (`TyVar "Agent"`); `Tensor` alone a tensor of no element type; any other word stays a name. The module pass calls it for a word no module in scope declares (`type name ctx`), so a type a module declares is chosen before the built-in one of the same name (ADR-0033 rule 2). |  |
| `is packed elem word` | 626 | True for `U8`, `Byte`, `U16`, `U32`: the words that have a meaning of their own as the element type of a tensor. |  |
| `decl elem word` | 633 | The meaning of such a word as an element type: `U8` and `Byte` the packed byte (`u8 elem ty`), `U16` and `U32` their own widths (FR-COMP-022). |  |
| `elem value type` | 640 | The type of one element of a tensor as a value: a byte or a narrow integer is an `Int`. |  |
