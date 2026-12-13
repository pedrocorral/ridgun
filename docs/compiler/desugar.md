# desugar.ridgun: function reference

Source: `src/main/ridgun/lib/front/meaning/desugar.ridgun` (written 2026-12-13, after 1.1.68.19). One row for each function, in source order, with the line number of its `fn ::` line. It imports `ast`, `names`, `parser`, `alternatives` and `tree`; `resolve` (`normalize fns`) and `typecheck` (`param alternatives groups`, for `--strict`) import it.

## (top of file)
The forms of the program written in fewer forms, before the module pass: a lambda becomes a function of its own with the locals it uses as its first parameters (`lift fndef list lambdas`); alternatives on the parameters of a function become its clauses when the rule of `alternatives.ridgun` says they can (FR-COMP-038 Alternatives 12, `clauses from param alternatives`); a parameter of a generic type takes the number of parameters of that type (`collapse fndef poly params`). It reads no text: a tree in, a tree out. What it reads of the tree is in `tree.ridgun` (`tree.md`).

Why a file of its own: up to 1.1.68.19 these rewrites were in `parser.ridgun`, which reached `resolve` and `modules` while both import it: one cycle of three files (ADR-0047; ADR-0045 step 2). `normalize fns`, the pass that calls them in order, stays in `resolve`: it also uses the reading of calls (`build prep trie`, `norm fndef list`), which is the module pass.

Kept as they were by this move, and to be replaced (the stone, laws V, VI and VII): `pats width` and `exprs width` count as `list len` of the prelude does; `wilds` and `cover wilds` (`cover.ridgun`) are one function twice (`spread names`, a third, went with 1.1.68.21); `finish lift alternative`, `finish lift with timeout` and the `wrap lift …` functions only pass a tuple along; `group case` gives a clause with the body `EUnit` for an empty group, which the rule never gives, where an internal error belongs.

The rows come from `parser.md`, where they were written; a function of the alternatives that has its description in a row of several functions there points to that row. The line numbers are those of the new file.

## Functions

| Function | Line | What it does | Cost and notes |
|---|---|---|---|
| `pats width` | 28 | The number of patterns of a list, added to `k`. | Tail call. The same count as `list len` of the prelude (a twin, kept by this move; FINDINGS E39). |
| `alternative spreads` | 32 | One of the functions of the row `alternatives spread` of `parser.md` (Guards with `=>` and pattern alternatives). |  |
| `alternatives spread` | 40 | One of the functions of the row `alternatives spread` of `parser.md` (Guards with `=>` and pattern alternatives). |  |
| `exprs width` | 44 | The number of expressions of a list, added to `k`. | Tail call. The same count as `list len` of the prelude (a twin, kept by this move; FINDINGS E39). |
| `pattern slot` | 48 | A name, `_`, or another pattern: its number in the order the patterns of the alternatives are met (`slot number`, `==` on the pattern without places), the names it binds, and the patterns met with it. Up to 1.1.68.20 a text written from the pattern (`pattern key`), compared as text (FINDINGS E43); up to the review of 1.1.68.21 a place in a list of the different patterns, with -1 for a pattern not in it, which cannot happen (law V). | |
| `pattern slot list`, `alternative shape list` | 56 | The slots of the patterns of a tuple, and the shapes of the alternatives, each with the patterns met before it. | Tail calls. |
| `wild slots` | 74 | One of the functions of the row `alternatives on tuple` of `parser.md` (Guards with `=>` and pattern alternatives). |  |
| `pattern slots` | 78 | One of the functions of the row `alternatives on tuple` of `parser.md` (Guards with `=>` and pattern alternatives). |  |
| `alternative has cond` | 82 | One of the functions of the row `alternatives on tuple` of `parser.md` (Guards with `=>` and pattern alternatives). |  |
| `alternative shape` | 86 | One of the functions of the row `alternatives on tuple` of `parser.md` (Guards with `=>` and pattern alternatives). |  |
| `alternative shapes` | 91 | One of the functions of the row `alternatives on tuple` of `parser.md` (Guards with `=>` and pattern alternatives). |  |
| `param name` | 96 | One of the functions of the row `alternatives on tuple` of `parser.md` (Guards with `=>` and pattern alternatives). |  |
| `alternatives on tuple` | 101 | One of the functions of the row `alternatives on tuple` of `parser.md` (Guards with `=>` and pattern alternatives). |  |
| `param alternatives groups of` | 106 | One of the functions of the row `param alternatives groups` of `parser.md` (Guards with `=>` and pattern alternatives). |  |
| `param alternatives groups` | 112 | One of the functions of the row `param alternatives groups` of `parser.md` (Guards with `=>` and pattern alternatives). |  |
| `collapse poly param step` | 115 | The type has `k > 0` type variables and `k` types follow: makes the tuple of them (`list take`, `list drop`). Else keeps the type. Then goes on with the rest. | Waits: `[text] :: (collapse poly param list ...)`. Depth = number of parameters. |
| `poly arity of` | 123 | The number of parameters of the type a name gives, -1 for any other type. |  |
| `collapse poly param list` | 127 | When a function has more parameter types than its first clause has patterns: joins a polymorphic type name with its arguments into one tuple type `(T a b)`, until the count fits (`poly arity of`). | Put-back: `[p] :: ps`, same items (the matched list). `str list count ps` at each step. |
| `collapse fndef poly params` | 135 | Applies `collapse poly param list` to the parameters of every function, with the number of patterns of its first clause (0 without clauses; 1.1.12 joins `first case pat arity`). | Tail call. Prepends to an accumulator (`[FnDef] :: rev_acc`), then `list reverse`. |
| `lift fndef step` | 144 | Rebuilds the function with its lifted clauses and goes on with the other functions. | Prepends to an accumulator: `[FnDef] :: rev_acc`. |
| `alternative cond and` | 148 | One of the functions of the row `alternative case` of `parser.md` (Guards with `=>` and pattern alternatives). |  |
| `alternative case` | 156 | One of the functions of the row `alternative case` of `parser.md` (Guards with `=>` and pattern alternatives). |  |
| `vars to expr list` | 172 | `EVar` of each name. | Waits: `[EVar v] :: (rec)`. |
| `capture pats` | 154 | The captured locals as the first parameters of a lifted function: a `PatVar` each. | |
| `lifted call` | 172 | The call of a lifted function on the values of a pipe or of a tuple taken apart by alternatives. No captures: `ECall lname values`. With captures: a block that binds each value to a name of its own (`:val:<lname>:<i>`, in their order), then calls `lname` with the captures and those names. The value is made first, as the pipe is written, and a capture the value also reads is at its last mention (OPT-023 in compiler.md): up to 1.1.68.31 the captures came first, the capture was cloned, and a state that keeps a list was copied at each step of a pipe that is no tail call. | The names are unique in a clause: one lifted function for each place. |
| `lifted value stmts` | 178 | The `let` of each value and the name that reads it, in their order. | `acc :: [x]`. |
| `build lambda call expr` | 176 | No captured names: `EVar lname`. Else `ECall lname` with the captured names as arguments. | |  |
| `make poly type vars` | 180 | Gives the type variables (`TyVar` of a letter) for the indexes `idx` to `count - 1` (code 65 + index modulo 26). | Waits: `[letter] :: (rec)`. The letters repeat after 26. |
| `prepend ty var idx` | 185 | Puts a type in front of the list of a pair (types, index). | Put-back: `[t] :: xs` (short list). |
| `make lambda param ty vars` | 188 | Gives one type variable for each parameter pattern of a lifted lambda (a tuple pattern gets the tuple of its variables), and the next free index. | Waits through `prepend ty var idx`. Depth = number of parameters. |
| `finish lift lambda fn` | 198 | Builds the `FnDef` of the lambda (type variables for the parameters, the next letter for the result). Gives (the expression that replaces the lambda, the counter, the lifted functions with this one added). | Appends to an accumulator (`lifted1 :: [lfn]`). |
| `finish lift lambda` | 204 | Finds the captured names of the lifted body. The parameters of the new function are the captured names, then the parameters of the lambda (`["_"]` when it has none; 1.1.12 joins `ensure non empty lambda params`). Its name is `__rg_lambda_` + the number. | `expand lambda param names` runs a second time on the same parameters. |
| `lift lambda node` | 215 | Lifts the lambdas inside the body first (the parameters become locals; the counter goes up by 1, this lambda keeps the number `cnt`), then calls `finish lift lambda`. | Puts the parameters into the set of locals (`name set of`). |
| `alternatives captures` | 221 | The names the results and the guards of the clauses use that their patterns do not bind and that are locals of the function around: what the lifted alternatives take first. | One walk of each clause (`collect expr free locals`). |
| `with capture pats` | 228 | Puts the captured names in front of the patterns of a clause, as patterns that bind them. |  |
| `finish lift alternatives fn` | 231 | The lifted function of the alternatives (`__rg_lambda_N`, its clauses, a new type variable for its result) and the call of it with the captures. |  |
| `finish lift alternatives` | 236 | One of the functions of the row `lift alternative list` of `parser.md` (Guards with `=>` and pattern alternatives). |  |
| `finish lift alternative` | 242 | Puts the clause of one alternative in front of the clauses lifted after it. | A forwarder (law VI of the stone); kept by this move. |
| `lift alternative step` | 245 | The clause of one alternative (`alternative case`), in front of the clauses of the alternatives after it. | Not a tail call: the clauses come back in their order. |
| `lift alternative list` | 251 | One of the functions of the row `lift alternative list` of `parser.md` (Guards with `=>` and pattern alternatives). |  |
| `lift expr list built next` | 259 | Adds the lifted expression to the done list and goes back to the loop. | Appends to an accumulator (`done :: [e1]`). |
| `lift expr list built` | 262 | The loop of `lift expr list lambdas`: lifts the next expression, or gives (done, counter, lifted) at the end. | Tail call, mutual with `lift expr list built next`. |
| `lift expr list lambdas` | 269 | Lifts each expression of a list in turn; the counter and the lifted functions go from one to the next. Built in order with an accumulator: n expressions cost n steps. | |  |
| `wilds` | 272 | `n` patterns `_`, in front of `acc`. | Tail call. A twin of `cover wilds` (cover.ridgun); kept by this move. |
| `spread case` | 276 | One of the functions of the row `alternatives spread` of `parser.md` (Guards with `=>` and pattern alternatives). |  |
| `finish spread alternatives` | 288 | One of the functions of the row `alternatives spread` of `parser.md` (Guards with `=>` and pattern alternatives); its call is `lifted call`. |  |
| `lift spread alternatives` | 290 | One of the functions of the row `alternatives spread` of `parser.md` (Guards with `=>` and pattern alternatives). |  |
| `wrap lift form` | 299 | Puts the lifted arguments back into their form (`EForm k`). |  |
| `wrap lift call` | 302 | Builds `ECall fn_name` from the lifted arguments. | |  |
| `wrap lift not` | 305 | Wraps the lifted expression of a triple in `ENot`. | |  |
| `wrap lift out` | 308 | Wraps the lifted expression in `EOut`. | |  |
| `finish lift bin` | 311 | Builds `EBin` from the two lifted sides. | |  |
| `lift bin lambdas` | 314 | Takes the lifted left side, lifts the right side with the counter and the list it gave. | |  |
| `wrap lift echo` | 318 | Builds `EEcho` from the lifted arguments. | |  |
| `wrap lift interp` | 321 | Builds `EStrInterp` from the lifted parts. | |  |
| `wrap lift list` | 324 | Builds `EList` from the lifted items. | |  |
| `wrap lift tuple` | 327 | Builds `ETuple` from the lifted items. | |  |
| `wrap lift tensor` | 330 | Builds `ETensor` from the lifted items. | |  |
| `finish lift index` | 333 | Builds `EIndex` from the lifted base and indexes. | |  |
| `lift index lambdas` | 336 | Takes the lifted base of an index expression and lifts its indexes. | |  |
| `finish lift idx assign` | 340 | Builds `EIndexAssign` from the target, the lifted indexes and the lifted value. | |  |
| `lift idx assign lambdas` | 343 | Takes the lifted indexes of an index assignment and lifts its value. | |  |
| `wrap lift seq` | 347 | Builds `ESeqSelect` from the lifted base and the mask text. | |  |
| `wrap lift block` | 350 | Builds `EBlock` from the lifted statements. | |  |
| `finish lift stmt` | 353 | Puts a statement in front of the lifted statements of a triple. | Put-back: `[s1] :: ss1` (a list just built). |
| `lift stmt let step` | 356 | Rebuilds `StmtLet` with the lifted value and lifts the other statements. | Waits: as above. |
| `lift stmt mut step` | 360 | Rebuilds `StmtMut` with the lifted value and lifts the other statements. | Waits: as above. |
| `lift stmt pipe var step` | 364 | Rebuilds the pipe-into-variable statement with the lifted left side and lifts the other statements. | Waits: `finish lift stmt` runs after the recursive call. |
| `lift stmt expr step` | 368 | Rebuilds `StmtExpr` with the lifted expression and lifts the other statements. | Waits: as above. |
| `lift stmt idx step` | 372 | Rebuilds `StmtIndexAssign` from a lifted `EIndexAssign` (any other result becomes a `StmtExpr`) and lifts the other statements. | Waits: as above. |
| `lift stmt list lambdas` | 378 | Lifts the statements of a block. The name of a `let`, of a mutable binding, or of a pipe into a variable is a local for the statements that follow. | Waits (through the step functions and `finish lift stmt`): depth = number of statements. `name set add` on the set of locals. |
| `wrap lift guard` | 391 | Builds `EGuard` from the lifted guards. | |  |
| `finish lift guard` | 394 | Puts a guard in front of the lifted guards of a triple. | Put-back: `[g1] :: gs1` (a list just built). |
| `lift guard step2` | 397 | Builds the guard and lifts the other guards. | Waits: `finish lift guard` runs after the recursive call. |
| `lift guard step` | 401 | Takes the lifted condition and lifts the body. | |  |
| `lift guard list lambdas` | 405 | Lifts the condition, then the body, of each guard. | Waits (through `lift guard step2` and `finish lift guard`): depth = number of guards. |
| `finish lift where` | 410 | Builds `EWhere` from the lifted body and bindings. | |  |
| `finish lift where bind` | 413 | Puts a binding in front of the lifted bindings of a triple. | Put-back: `[wb1] :: wbs1` (a list just built). |
| `lift where step` | 416 | Builds the binding and lifts the other bindings. | Waits: `finish lift where bind` runs after the recursive call. |
| `lift where list lambdas` | 420 | Lifts the expression of each `where` binding. | Waits (through `lift where step`): depth = number of bindings. |
| `lift where lambdas` | 425 | Takes the lifted body of a `where` expression and lifts its bindings. | |  |
| `wrap lift parpipe` | 429 | Builds `EParPipe` from the lifted branches. | |  |
| `finish lift with timeout` | 432 | Puts the lifted value and body back into `EWithTimeout`. |  |
| `lift with timeout lambdas` | 435 | Lifts the body of a `with timeout` after its value. |  |
| `wrap lift at` | 439 | Puts the lifted expression back under its place (`EAt`). |  |
| `wrap lift region` | 442 | Builds `EWithRegion` from the number and the lifted body. | |  |
| `lift expr lambdas` | 445 | Walks an expression. Each lambda (`ELambda`) becomes a top-level function and a reference to it. The counter and the list of lifted functions go through every sub-expression. Forms it enters: `ENot`, `EOut`, `EBin`, `ECall`, `EEcho`, `EStrInterp`, `EList`, `ETuple`, `ETensor`, `EIndex`, `EIndexAssign`, `ESeqSelect`, `EBlock`, `EGuard`, `EWhere`, `EParPipe`, `EWithCtx`, `EWithRegion`, and the parts of every form (`EForm`, `wrap lift form`, ADR-0043). Every other expression stays. | Recursion depth = depth of the expression. The locals are a set: `name set add` for the name of a `with` context, `name set of` for the names of a `where` (ADR-0018 note of 1.1.51). |
| `finish lift case` | 496 | Puts a clause in front of the lifted clauses of a triple. | Put-back: `[fc1] :: cs1` (a list just built). |
| `lift case step2` | 499 | Builds the clause and lifts the other clauses. | Waits: `finish lift case` runs after the recursive call. |
| `lift case step` | 503 | Takes the lifted guards and lifts the body. | |  |
| `lift case list lambdas` | 507 | For each clause: the locals are the variables its patterns bind, as a set (`collect pat list bound vars`, `name set of`); lifts its guards, then its body. | Waits (through `lift case step2` and `finish lift case`): depth = number of clauses. |
| `tuple pat at` | 513 | One of the functions of the row `cases of alternative picks` of `parser.md` (Guards with `=>` and pattern alternatives). |  |
| `picks as pats` | 518 | One of the functions of the row `cases of alternative picks` of `parser.md` (Guards with `=>` and pattern alternatives). |  |
| `alternatives as guards` | 525 | The alternatives of one clause group as its guards: each condition with its result. |  |
| `group case` | 529 | The clause of one group of alternatives: the patterns the rule picks (`picks as pats`); one alternative keeps its own guards (`alternative case`), several become the guards of the clause. | The clause of an empty group has no guards and the body `EUnit`: the rule never gives an empty group, and this is a default where an internal error belongs (law V of the stone); kept by this move. |
| `cases of groups` | 534 | One clause for each group the rule gives (`alternative clause picks`): the alternatives from its first, as many as it counts. |  |
| `cases of alternative picks` | 541 | One of the functions of the row `cases of alternative picks` of `parser.md` (Guards with `=>` and pattern alternatives). |  |
| `lowered param alternatives` | 549 | One of the functions of the row `clauses from param alternatives` of `parser.md` (Guards with `=>` and pattern alternatives). |  |
| `case from tuple alternatives` | 554 | One of the functions of the row `clauses from param alternatives` of `parser.md` (Guards with `=>` and pattern alternatives). |  |
| `case from param alternatives` | 561 | One of the functions of the row `clauses from param alternatives` of `parser.md` (Guards with `=>` and pattern alternatives). |  |
| `clauses from param alternatives` | 568 | One of the functions of the row `clauses from param alternatives` of `parser.md` (Guards with `=>` and pattern alternatives). |  |
| `lift fndef list lambdas` | 572 | Lifts the lambdas of every function; first turns alternatives on the parameters into clauses (`clauses from param alternatives`, 1.1.5). Gives the functions in their order, then the lifted functions, and the read scopes with each lifted lambda in the module of the function that holds it (`lambda scopes`). | Tail call (mutual with `lift fndef step`), reversed accumulator. At the end `(list reverse rev_acc) :: lifted`: one join of two lists of functions. |

103 functions.
