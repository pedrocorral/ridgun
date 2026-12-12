# src/main/ridgun/lib/front/check/infer/mod.ridgun: function reference

Written with the source on 2026-12-08 (ADR-0029 step 1, TASK-0116). One row for each function, in source order. Every row has the line number of its `fn ::` line in 1.1.51.

Source: `src/main/ridgun/lib/front/check/infer/mod.ridgun` (327 lines in 1.1.51), `module :: infer`. It imports `names` and `infer.walk` (`walk.ridgun`, 458 lines in 1.1.51, the second file of the module, below). The checker imports it since 1.1.24 (step 2 of TASK-0116); its unit cases are `src/test/ridgun/test infer.ridgun` (20 checks).

## (top of file)
Types found by unification. A type not written is an unknown, `IMeta n`; each use says that two types are one (`unify`) or that an unknown is one of a list of types (`restrict`). The solution keeps what each unknown stands for, so what one use learns, every other use sees, and the order of the uses does not change the result.

Types declared here:
- `IType = IMeta Int | IVar String | ICon String [IType] | IFun [IType] IType`: an unknown; a variable of a signature (fixed inside a body, renewed at each call); any other type with its arguments (`ICon "List" [e]` is `[e]`); a function.
- `ISolve = Solve Int (RNameMap IType) (RNameMap [String]) [Int] [String] (RNameMap Int) (RNameMap (RNameMap Bool))`: the number of the next unknown; what each solved unknown stands for, by its number; the types an unknown may still be; the unknowns given such a list; the errors in the order found; the rank of each unknown; the declared types, each with the set of the names of the types it embeds (`solution with decls`). The set is asked by name; up to 1.1.50 it was a list that each question walked (ADR-0018 note of 1.1.51).

Not chosen (header comment): an unknown bound to the first type that meets it, with no way back, as `first known type` of the checker of 1.1.23 does: the order of the branches decided the type (RG-125, FINDINGS A58).

| Function | Line | What it does | Cost and notes |
|---|---|---|---|
| `empty solution` | 35 | A solution with no unknowns, no binds and no errors. | |
| `solution with decls` | 42 | A solution that knows the declared types: for each name, the set of the names of the types its variants embed (`type Num = Int Int \| Real Real` embeds `Int` and `Real`). | ADR-0029 step 5, part 1: the marks `\|prim:` and `\|adt:` of the checker as a table. |
| `embeds` | 46 | True when a declared type embeds another, by name. | Two searches: the declared type, then its set. Up to 1.1.50 a search and a walk of a list (ADR-0018 note of 1.1.51). |
| `solution errors` | 49 | The errors found so far, the first first. | |
| `kinds of` | 56 | The types an unknown may still be; [] when it may be any type. | One search of the map. |
| `walk unknown` | 60 | What a type stands for, one level: an unknown is followed while it is solved; any other type is given back. | Steps: the length of the way, at most the logarithm of the number of unknowns (union by rank). |
| `add solution error` | 66 | Adds an error at the end. | Joins the list of errors. |
| `kinds text` | 71 | "any type" for [], the name for one type, "one of A, B" for more. | |
| `set kinds` | 76 | Gives an unknown its list of types and records the unknown for `settle unknowns`. | An unknown may be recorded twice; `settle open` skips one already solved. |
| `no kind in both` | 79 | The error "no type is both … and …". | |
| `meet kinds` | 88 | The types two lists both allow: (True, the list) when [] stands for any type on one side or when some type is in both; (False, []) when none is. | `filter` with `list contains`: the product of the two lengths (three at most today). The lists stay lists: the compiler writes them (`restrict`: `+` takes an Int, a Real or a String), not the program, and their order is the default (`settle one`) (ADR-0018 note of 1.1.51). |
| `restrict unknown` | 95 | An unknown is one of the types given: the list becomes the types both allow, or an error. | |
| `type text args` | 101 | The texts of the arguments of a type: an argument with arguments of its own in parentheses, a list in brackets. | |
| `type text solved` | 108 | The text of a type already solved: "an unknown type", the variable, `[e]`, the name with its arguments, `(A B => C)`. | |
| `solved list` | 116 | `solved` on each type of a list. | |
| `solved` | 121 | What a type stands for, all the way down. | Walks the whole type. |
| `type text` | 127 | The text of a type after `solved`. | |
| `restrict` | 131 | States that a type is one of a list of types: an unknown takes the list (`restrict unknown`); a type without arguments must be in it or be embedded by a type of it; any other type is an error that names both. | |
| `instantiate end` | 138 | Drops the map of variables from the result of `renew`. | |
| `renew fresh` | 141 | Puts a new unknown for a variable into the map of variables. | |
| `fresh unknown` | 144 | A new unknown and the solution that counts it. | |
| `renew con` | 147 | Puts the renewed arguments back into their type. | |
| `renew list cons` | 150 | Puts a renewed type in front of the renewed rest. | |
| `renew list more` | 153 | Renews the rest of a list after its first type. | |
| `renew list` | 156 | `renew` on each type of a list, with one map of variables for all. | |
| `renew fun end` | 160 | Puts the renewed parameters and result back into a function type. | |
| `renew fun` | 163 | Renews the result of a function type after its parameters. | |
| `renew` | 166 | A type with each variable replaced by an unknown: the same unknown for each place of one name. | One map search for each variable. |
| `instantiate` | 178 | A signature with fresh unknowns for its variables, for one call. | |
| `put unknown` | 181 | Records what an unknown stands for. | One addition to the map. |
| `settle one` | 184 | An unknown with a list of types takes the first; with "any type", nothing. | |
| `settle open` | 188 | `settle one` on each recorded unknown still not solved. | |
| `settle unknowns` | 199 | The one default of ADR-0029 point 7: an unknown still not solved at the end of its function, with a list of types, takes the first (a number no use fixed is an Int). The only place where a type is chosen without a use. | |
| `rank of` | 207 | The rank of an unknown, 0 when it has none. Comment: union by rank; not chosen, the first unknown standing for the second always, which made a chain of n unknowns take n steps each (1.7 s for 2 000 in the unit test, 22 ms by rank). | |
| `raise rank` | 210 | Adds one to the rank of an unknown. | |
| `occurs in list` | 213 | Whether the unknown is in any type of a list. | |
| `occurs in` | 219 | Whether the unknown is in the type (the occurs check). | Walks the whole type. |
| `mismatch` | 226 | The error "two types that must be one: A and B". | |
| `bind kinds` | 233 | Binds an unknown with its list of types: with "any type", to anything; to another unknown, which takes the types both allow; to a type without arguments in the list or embedded by one of it; any other type is an error that names both. | |
| `bind unknown` | 244 | Binds an unknown after the occurs check ("a type that contains itself"). | |
| `unify list` | 249 | `unify` on two lists, pair by pair. | Stops at the shorter; the callers check the lengths first. |
| `unify walked` | 256 | Two types without arguments of different names: one when one embeds the other (`embeds`; a member of a union is not an embedding: it holds one way, `hold`). Two unknowns: the one of lower rank stands for the other (equal ranks: the first for the second, whose rank goes up). An unknown and a type: binds it. Two variables: one when the same name. Two types with arguments: the same name and as many arguments, then the arguments. Two functions: as many parameters, then the parameters and the results. A type with parameters written without them (`Agent`, `Box`) and the same type with arguments: one (1.1.27, the checker writes the bare name for "any arguments"). Anything else is a mismatch. | |
| `unify` | 278 | States that two types are one. | |

`IUnions` (line 285): for each union the set of the types it reaches (asked by name; up to 1.1.50 a list, ADR-0018 note of 1.1.51), for each declared type with parameters whether each follows (ADR-0039, 1.1.46).

| `no unions` | 287 | A table without unions. |  |
| `is member of` | 290 | Whether a type is one the union reaches. | Two searches: the union, then its set. |
| `follows of` | 295 | Whether each argument of a type follows its member: all for a list and a tuple, the table for a declared type, none for any other (a tensor, `Agent`, `Channel`). |  |
| `bools of` | 300 | A list of n truths. |  |
| `hold` | 312 | What a value of `a` holds where `b` is expected (ADR-0039 rule 4): `unify`, or `a` is a member of the union `b`; the arguments of a type follow where its parameter follows. | The checker asks it only where a declared type is expected (`holds`); `unify` is unchanged, so two values of two types where none is expected are one type or an error (rule 3). |
| `hold walked` | 315 | `hold` on two walked types: a member and its union; a type with its arguments (`hold args`); anything else `unify walked`. |  |
| `hold args` | 324 | The arguments pair by pair: `hold` where the parameter follows, `unify` where not. |  |

Functions documented: 48 (mod.ridgun)

## How the checker uses it (step 2 of TASK-0116, designed and built 2026-12-08, 1.1.24)
What the code does now:
- The parser lifts each lambda and each set of pattern alternatives to `FnDef "__rg_lambda_<k>" [A, B, …] R cases`: its parameters are the captured names, then the value; their types are single-letter variables (`make lambda param ty vars`, which wraps after 26 letters: a lifted function with more than 26 parameters repeats a variable, to look at). The call is `ECall name captured` (or `EVar name` with no capture); the value comes from `__pipe__`, from `map`, or from the call.
- `typecheck with typedef env` registers the signatures (`fmap1`), adds `:lamret:` / `:lamval:` (`lambda ret binds`), checks the ordinary functions, then the lifted ones with the `:lamargs:` facts (`check lambdas typed`).
Step 2:
1. A walker in `lib/infer/walk.ridgun` (module `infer`) gives the equations of a body: literals, names (locals, parameters, top-level functions instantiated from their signature), calls, `__pipe__` (the value is the last argument), operators (`+` restricts to Int, Real, String; comparisons give Bool), lists, tuples, blocks with `=`, guards, alternatives, patterns (constructors from their types). Any other form: its children are walked (`expr kids`), so no lifted call is missed, and the node is a fresh unknown: less is known, nothing wrong is said.
2. For each ordinary function that calls a lifted one: its parameters take the types of its signature (variables of the signature as `IVar`), its body is walked with the result of the signature expected; a call of `__rg_lambda_<k>` walks the clauses of `k` there, with fresh unknowns for its parameters unified with the arguments, and the results of its clauses unified with one unknown. A lifted function inside a lifted one is walked the same way. At the end, `settle unknowns`.
3. Each lifted function gets the solved types as its signature in `fmap`; a type still unknown keeps the letter of the parser. Then it is an ordinary function: `with lambda ret`, `:lamval:`, `:lamret:`, `:lamargs:`, `probe param types`, `lambda val bind`, `lambda checked ret`, `_lamv` and its rule in `check arith binop` go; `check lambdas typed` checks the lifted functions with their signatures.
4. The errors of the walk inside the clauses of lifted functions are reported (A59: branches of a text and an Int); the rest of the checking stays with the checker.
5. Conversions between `RType` and `IType`: Int, Real, String (a Char is a String, as `types compatible` takes it), Bool, `()`, lists, tuples (`ICon "Tuple"`), tensors (`ICon "Tensor" [elem]`, the dimensions checked by the checker), functions; a signature variable is `IVar`; `"adt:Name|…"` is `ICon Name []`; `"Maybe T"` is `ICon "Maybe" [T]`; `_any`, `_empty`, `_seq`, `_u8_*` and any form not known are fresh unknowns. Back: the same, and an unknown left is the letter of the parser.
Measure: only functions that call a lifted one are walked; the build of the compiler against 1.1.23, stop over 10 %.
As built (1.1.24): points 1 to 5 above, with these choices made while writing it:
- The module boundary: `walk.ridgun` imports `ast` only (for `RExpr`, `RPattern`, `expr kids`); the checker gives it `look`, a function from a name and a number of arguments to a signature as an `IType`, and does the conversions (`rtype to itype`, `itype to rtype` in `typecheck.ridgun`). Not chosen: the walk reading the maps of binds of the checker, which would make `infer` depend on `typecheck` (they could import each other, ADR-0026 point 4, but `infer` would then not stand alone).
- The variables of the signature of the function walked are unknowns, not fixed: in this step the checker still checks the body of a generic function with its own rules (a type variable agrees with every type), and the walk must not be stricter than it. Step 3, when the checker reads the types of the walk, fixes them (ADR-0029 point 1).
- Operators: a comparison makes its two sides one type and gives a Bool; `+ - * / %`, `::`, `and`, `or`, `xor` make their two sides and the result one type; the other operators give an unknown. No list of types for `+` yet (`restrict`): a user type may define `+` (`check overloaded arith`), and its name is not in such a list; step 3 decides it with the overloads.
- A name the checker does not know, or that has several signatures of the same arity, is an unknown at each use.
- A lifted function is walked once, at its first use, and its type is recorded before its clauses are walked.
Measured: see ADR-0029, Progress.

# src/main/ridgun/lib/front/check/infer/walk.ridgun: function reference

Written with the source on 2026-12-08 (ADR-0029 step 2, TASK-0116, 1.1.24). One row for each function, in source order. `module :: infer`; it imports `ast` and `names`. The header comment says what it does and what was not chosen (walking every function of the program).

Types declared here:
- `IWalk = WalkState ISolve (RNameMap IType) [String] Int [String]`: the solution; the type of each lifted function walked, by its name; their names, the last first; how deep the walk is inside clauses of lifted functions; the errors found there, the first first.

The parameters `look` (`String Int => IType`, given by the checker), `lifted` (the clauses of each lifted function, by name) and `env` (the type of each local name) are passed down unchanged except `env`, which patterns, `=`, `e -> v` and `where` extend.

| Function | Line | What it does | Cost and notes |
|---|---|---|---|
| `walk lifted names` | 32 | The lifted functions walked, the last first. | |
| `walk inner errors` | 36 | The errors found inside the clauses of lifted functions, the first first. | |
| `tcon` | 39 | A type without arguments. | |
| `walk lifted type` | 43 | The type of a lifted function in the solution, all the way down (`solved`). | |
| `with solution` | 46 | The state with another solution. | |
| `walk solution` | 49 | The solution of the state. | |
| `wfresh end` | 52 | Puts the solution of a `(type, solution)` pair into the state. | |
| `winstantiate` | 55 | `instantiate` on the solution of the state. | |
| `settle walk` | 60 | `settle unknowns` on the solution of the state. | |
| `wsolved` | 63 | `walk unknown` on the solution of the state. | |
| `wunify` | 66 | `unify` on the solution of the state. | |
| `wfresh list cons` | 69 | Puts a type in front of a list of types with its state. | |
| `wfresh` | 72 | A fresh unknown. | |
| `wfresh list more` | 75 | The rest of `wfresh list` after one unknown. | |
| `wfresh list` | 79 | n fresh unknowns. | |
| `walk to end` | 84 | States that a walked type is a given type. | |
| `walked of` | 87 | Drops the types of a walk of a list. | |
| `walk exprs more` | 92 | The rest of `walk exprs` after one expression. | |
| `walk exprs` | 95 | `walk expr` on each expression of a list, in order, with one state. | |
| `wunify list` | 99 | `unify list` on the solution of the state. | |
| `items after` | 102 | A list without its first n items. | Generic. |
| `items upto` | 109 | The first n items of a list. | Generic. |
| `apply fun` | 118 | A function type applied to argument types: as many as its parameters, the result; fewer, a function of the rest; more, the result applied to the rest. | |
| `apply unknown end` | 124 | States that an unknown is a function of the argument types to a fresh result. | |
| `apply unknown` | 128 | A call of something not known yet: it is a function of these arguments. With no arguments, itself. | |
| `apply plain` | 134 | A type that is not a function: itself with no arguments, else an unknown. | |
| `apply type` | 138 | Applies a type to argument types by what it stands for: a function, an unknown, or another type. | |
| `walk shallower` | 146 | Out of the clauses of a lifted function; out of the outermost one, the errors found since a count are errors inside lifted clauses. | |
| `remember lifted` | 151 | Records the type of a lifted function and goes one level deeper. | |
| `walk lifted body` | 158 | Walks the clauses of a lifted function with its parameters and result, its type recorded first, after the arguments of its first use were made one with its parameters (`walk lifted sig end`): what the call gives goes down into the clauses (ADR-0029 point 5), so a conflict is found inside the clause that makes it (`n % s` with `s` a text, `same n "odd"`). | |
| `walk lifted sig end` | 163 | Makes the parameters one with the arguments of the use (`apply fun`), then walks the clauses. | |
| `walk lifted sig` | 166 | The result of a lifted function: a fresh unknown. | |
| `clause width` | 169 | The number of patterns of the first clause: the number of parameters. | |
| `walk lifted` | 174 | A use of a lifted function with the types of its arguments: its recorded type applied to them, or, at its first use, a fresh unknown for each parameter and its clauses walked. | A lifted function is walked once. |
| `walk global` | 183 | A name that is not local: a lifted function (its type, `walk lifted` with no arguments), else the signature `look` gives for no arguments, renewed, applied to none. | |
| `walk var` | 188 | A name: its local type, else `walk global`. | |
| `is compare op` | 195 | `== != > < >= <=`. | |
| `is same type op` | 206 | `+ - * / %`, `::`, `and`, `or`, `xor`: two sides and the result of one type. | |
| `walk binop on` | 218 | An operator on two types: a comparison gives a Bool and makes them one; the operators of one type make them one and give it; any other gives an unknown. | |
| `walk binop` | 225 | `walk binop on` on the walked sides. | |
| `walk call named` | 228 | A call of a name of the program: the signature `look` gives for that number of arguments, renewed, applied. A form is no call: `walk form` (ADR-0043). | |
| `walk form` | 233 | A form of the language (`EForm`, ADR-0043): an application of a value (`FChain`) applies the type of its value to its operands; any other form is a fresh unknown. Up to 1.1.60 the forms were calls named `__chain__` and `__pipe__` (FINDINGS E36). | |
| `walk call global` | 233 | A call of a lifted function: `walk lifted` with the argument types; else `walk call named`. | |
| `walk call with` | 238 | A call of a local name: its type applied; else `walk call global`. | |
| `walk call` | 243 | Walks the arguments, then the call. | |
| `unify all with` | 248 | Makes each type of a list one with a given type. | |
| `walk list end` | 252 | A list whose elements are one type. | |
| `walk list of` | 255 | A list literal: its elements one type. | |
| `walk tuple of` | 258 | A tuple: `ICon "Tuple"` of its parts. | |
| `walk stmts bound` | 261 | Binds a name to a walked type for the statements after it. | |
| `walked one` | 264 | Drops the type of a walk. | |
| `walk stmts` | 269 | A block: `=` and `mut` bind their name for the statements after; `e -> v` with statements after it binds `v`; the type is that of the last expression, `()` for none. | |
| `walk guards` | 278 | Each guard: its condition a Bool, its result the given type. | |
| `walk guards of` | 283 | Guards with a fresh unknown as their result. | |
| `walk where bound` | 286 | Binds a name of `where` for the rest. | |
| `walk where` | 289 | An expression with `where` binds: the binds in order, then the expression. | |
| `walk expr` | 294 | The type of an expression with the equations of its parts: literals; names; `not`; operators; calls; forms (`walk form`); lists; tuples; blocks; guards; `where`; any other form walks its children (`expr kids`) and is a fresh unknown. | |
| `walk to` | 316 | Walks an expression and states that its type is a given type. | |
| `walk clause end` | 321 | The body of a clause is its result, or each guarded result is. | |
| `walk patterns more` | 327 | The rest of `walk patterns`. | |
| `walk pattern list` | 330 | `[]`: the type is a list. | |
| `walk pattern then` | 333 | Walks one more pattern with the names bound so far. | |
| `walk pattern cons` | 336 | `h : t`: the type is a list; `h` its element, `t` the list. | |
| `walk pattern tuple` | 340 | A tuple pattern: the type is a tuple of fresh unknowns, one for each part. | |
| `walk patterns loose end` | 343 | The rest of `walk patterns loose`. | |
| `walk patterns loose` | 347 | Patterns whose types are not known: each matches a fresh unknown. | |
| `ctor pattern on` | 350 | A constructor pattern by the signature of its constructor: as many parameters, the type is its result and each part matches a parameter; a constructor with no arguments, the type is it; else loose. | |
| `walk pattern ctor` | 357 | `ctor pattern on` with the signature renewed. | |
| `walk pattern seq` | 360 | A sequence bind: its name is a fresh unknown. | |
| `walk pattern` | 363 | The names a pattern binds, with the type it matches: literals fix it; a name binds it; `[]`, `:`, tuples, constructors and sequence binds as above; `_` nothing. | |
| `walk patterns` | 378 | Patterns against types, pair by pair. | |
| `walk clause` | 383 | A clause: its patterns match the parameters (names bound from none), its body or guards are the result. | |
| `walk clauses` | 386 | Each clause of a function. | |
| `infer function sig` | 390 | Walks the clauses with the renewed signature, then `settle walk`. | |
| `walk start` | 395 | A state with a solution and nothing walked. | |
| `infer function` | 401 | The entry: walks the clauses of a function with its signature `ps => r` (its variables as unknowns), the lifted functions it calls with them, in a solution with the table of declared types (`decls`, since 1.1.27: without it an Int where a `Num` is expected inside a lambda was an error, FINDINGS A67). | One walk of the body; each lifted function once. |
| `any mentions lifted` | 406 | Whether an expression of a list names a lifted function. | Stops at the first. |
| `mentions lifted` | 412 | Whether an expression calls or names a lifted function. | Walks the expression until it finds one. |
| `guards mention lifted` | 419 | Whether a guard names a lifted function. | |
| `cases mention lifted` | 426 | Whether a clause of a function names a lifted function. | |

Functions documented: 79 (walk.ridgun)
