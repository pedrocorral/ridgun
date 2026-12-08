# src/main/ridgun/lib/infer/mod.ridgun: function reference

Written with the source on 2026-12-08 (ADR-0029 step 1, TASK-0116). One row for each function, in source order.

Source: `src/main/ridgun/lib/infer/mod.ridgun` (251 lines), `module :: infer`. It imports `names`. Up to step 2 of TASK-0116 no file of the compiler imports it; its unit cases are `src/test/ridgun/test infer.ridgun` (20 checks).

## (top of file)
Types found by unification. A type not written is an unknown, `IMeta n`; each use says that two types are one (`unify`) or that an unknown is one of a list of types (`restrict`). The solution keeps what each unknown stands for, so what one use learns, every other use sees, and the order of the uses does not change the result.

Types declared here:
- `IType = IMeta Int | IVar String | ICon String [IType] | IFun [IType] IType`: an unknown; a variable of a signature (fixed inside a body, renewed at each call); any other type with its arguments (`ICon "List" [e]` is `[e]`); a function.
- `ISolve = Solve Int (RNameMap IType) (RNameMap [String]) [Int] [String] (RNameMap Int)`: the number of the next unknown; what each solved unknown stands for, by its number; the types an unknown may still be; the unknowns given such a list; the errors in the order found; the rank of each unknown.

Not chosen (header comment): an unknown bound to the first type that meets it, with no way back, as `first known type` of the checker of 1.1.23 does: the order of the branches decided the type (RG-125, FINDINGS A58).

| Function | Line | What it does | Cost and notes |
|---|---|---|---|
| `empty solution` | 31 | A solution with no unknowns, no binds and no errors. | |
| `solution errors` | 34 | The errors found so far, the first first. | |
| `kinds of` | 38 | The types an unknown may still be; [] when it may be any type. | One search of the map. |
| `walk unknown` | 42 | What a type stands for, one level: an unknown is followed while it is solved; any other type is given back. | Steps: the length of the way, at most the logarithm of the number of unknowns (union by rank). |
| `add solution error` | 48 | Adds an error at the end. | Joins the list of errors. |
| `kinds text` | 53 | "any type" for [], the name for one type, "one of A, B" for more. | |
| `set kinds` | 58 | Gives an unknown its list of types and records the unknown for `settle unknowns`. | An unknown may be recorded twice; `settle open` skips one already solved. |
| `no kind in both` | 61 | The error "no type is both … and …". | |
| `meet kinds` | 68 | The types two lists both allow: (True, the list) when [] stands for any type on one side or when some type is in both; (False, []) when none is. | `filter` with `list contains`: the product of the two lengths (three at most today). |
| `restrict unknown` | 75 | An unknown is one of the types given: the list becomes the types both allow, or an error. | |
| `type text args` | 81 | The texts of the arguments of a type: an argument with arguments of its own in parentheses, a list in brackets. | |
| `type text solved` | 88 | The text of a type already solved: "an unknown type", the variable, `[e]`, the name with its arguments, `(A B => C)`. | |
| `solved list` | 96 | `solved` on each type of a list. | |
| `solved` | 101 | What a type stands for, all the way down. | Walks the whole type. |
| `type text` | 107 | The text of a type after `solved`. | |
| `restrict` | 111 | States that a type is one of a list of types: an unknown takes the list (`restrict unknown`); a type without arguments must be in it; any other type is an error that names both. | |
| `instantiate end` | 117 | Drops the map of variables from the result of `renew`. | |
| `renew fresh` | 120 | Puts a new unknown for a variable into the map of variables. | |
| `fresh unknown` | 123 | A new unknown and the solution that counts it. | |
| `renew con` | 126 | Puts the renewed arguments back into their type. | |
| `renew list cons` | 129 | Puts a renewed type in front of the renewed rest. | |
| `renew list more` | 132 | Renews the rest of a list after its first type. | |
| `renew list` | 135 | `renew` on each type of a list, with one map of variables for all. | |
| `renew fun end` | 139 | Puts the renewed parameters and result back into a function type. | |
| `renew fun` | 142 | Renews the result of a function type after its parameters. | |
| `renew` | 145 | A type with each variable replaced by an unknown: the same unknown for each place of one name. | One map search for each variable. |
| `instantiate` | 157 | A signature with fresh unknowns for its variables, for one call. | |
| `put unknown` | 160 | Records what an unknown stands for. | One addition to the map. |
| `settle one` | 163 | An unknown with a list of types takes the first; with "any type", nothing. | |
| `settle open` | 167 | `settle one` on each recorded unknown still not solved. | |
| `settle unknowns` | 178 | The one default of ADR-0029 point 7: an unknown still not solved at the end of its function, with a list of types, takes the first (a number no use fixed is an Int). The only place where a type is chosen without a use. | |
| `rank of` | 186 | The rank of an unknown, 0 when it has none. Comment: union by rank; not chosen, the first unknown standing for the second always, which made a chain of n unknowns take n steps each (1.7 s for 2 000 in the unit test, 22 ms by rank). | |
| `raise rank` | 189 | Adds one to the rank of an unknown. | |
| `occurs in list` | 192 | Whether the unknown is in any type of a list. | |
| `occurs in` | 198 | Whether the unknown is in the type (the occurs check). | Walks the whole type. |
| `mismatch` | 205 | The error "two types that must be one: A and B". | |
| `bind kinds` | 211 | Binds an unknown with its list of types: with "any type", to anything; to another unknown, which takes the types both allow; to a type without arguments in the list; any other type is an error that names both. | |
| `bind unknown` | 221 | Binds an unknown after the occurs check ("a type that contains itself"). | |
| `unify list` | 226 | `unify` on two lists, pair by pair. | Stops at the shorter; the callers check the lengths first. |
| `unify walked` | 230 | Two unknowns: the one of lower rank stands for the other (equal ranks: the first for the second, whose rank goes up). An unknown and a type: binds it. Two variables: one when the same name. Two types with arguments: the same name and as many arguments, then the arguments. Two functions: as many parameters, then the parameters and the results. Anything else is a mismatch. | |
| `unify` | 250 | States that two types are one. | |

Functions documented: 41

## How the checker will use it (step 2 of TASK-0116, designed 2026-12-08)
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
