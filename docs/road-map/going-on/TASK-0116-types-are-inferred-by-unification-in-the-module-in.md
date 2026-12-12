---
id: TASK-0116
title: Types are inferred by unification in the module infer (ADR-0029)
status: going-on
created: 2026-12-08
completed:
requirements: [FR-COMP-038, FR-COMP-030]  # FR-*/NFR-* this task delivers or touches
tests: [TS-COMP-038]        # TS-* to automate
security: []                # VUL-* to address
context_files: [docs/requirements/decisions/ADR-0029-types-are-inferred-by-unification.md, docs/compiler/type-inference-inventory.md, docs/compiler/typecheck.md, src/main/ridgun/lib/front/check/typecheck.ridgun, src/main/ridgun/lib/common/ast.ridgun]
scope: [src/main/ridgun/lib/front/check/infer/, src/main/ridgun/lib/front/check/typecheck.ridgun, src/main/ridgun/lib/common/ast.ridgun, tests/cases/type-inference/]
owner: agent-001
claimed: 2026-12-08T10:14:39Z
claimed_by: claude claude@solarfall
policy:                     # a cycle for this task only (hotfix, release, ...); empty = the project's (aix policy)
---
# TASK-0116 — Types are inferred by unification in the module infer (ADR-0029)

## Goal (one sentence)
The type checker finds every type that is not written by unification in the module `infer`, and every special case of `docs/compiler/type-inference-inventory.md` is gone, with the suite unchanged except for the faults the steps name.

## Why
The checker applies a rule of the place where a type is not known (an `Int` by default, the first type known among branches, results written by name, three markers for lifted alternatives). The rules meet: RG-125 (FINDINGS A58) broke in 1.1.21 because of the rule added for RG-123. ADR-0029 replaces them by one mechanism.

## Plan
- [x] Cases first, in `tests/cases/type-inference/`, at the three levels of ADR-0029 ("How it is checked"), each with its expected output or error; RG-123 and RG-125 among them.
- [x] Step 1: the module `infer` (`TyMeta`, `TyCon`, `unify` with the occurs check, instantiation of signatures, constrained unknowns, the one default) with its own unit cases; not used by the checker yet.
- [x] Step 2: lifted lambdas and alternatives inferred with the function that holds them; section 4 of the inventory goes; A58 fixed.
- [x] Step 3: calls and arithmetic; `specialize hof return` (map, filter, fold, Some), the defaults to `Int`, `first known type` go (1.1.26 source; the clauses of receive_from, try_receive_from, agent_state wait for step 4, where Agent is a TyCon).
- [x] Step 4 (1.1.26 source, five parts): `TyCon` in `RType`; `Maybe`, the declared types with parameters (`TypeDef` keeps them), `Agent`, `SinkAgent` are `TyCon`; `specialize hof return` gone; `Channel` no longer an `Int`; A64 fixed. The declared types without parameters (`adt:` texts and their marks) move to step 5 (ADR-0029 progress: they need the table of declarations where two types meet, which is `unify`).
- [x] Step 5 (1.1.27 source, five parts; gate and install next): `types compatible` goes (`unify` with the table of declarations: embedded primitives and types, constructors two types have); the declared types without parameters become `TyCon`; facts leave the list of errors.
- [ ] After each step: gate, build time and memory against the version before (stop over 10 %), the inventory row marked gone with its version, typecheck.md rows.

## Progress log (append-only, newest last)
- 2026-12-08: created after ADR-0029 and the inventory.
- 2026-12-08: cases written (14, 11 pass on 1.1.23; A58, A59); step 1 done: lib/infer/mod.ridgun, 20 unit checks pass, union by rank (1.7 s -> 22 ms on a chain of 2 001).
- 2026-12-08: step 2 built (1.1.24): lib/infer/walk.ridgun (79 functions), typecheck wired (infer lifted acc, check lifted functions), 24 functions and the :lamret:/:lamval:/:lamargs:/_lamv entries gone; arguments made one with the parameters before the clauses are walked (two errors cases kept their messages); Maybe in its declared form; 16 type-inference cases pass; suite 433/435 per backend with k1, the 2 then fixed; build time within noise, memory +0.5 %.
- 2026-12-08: step 3 (1.1.26 source): specialize hof return loses map/filter/fold/Some (signatures give them); arithmetic on two unknowns gives the unknown; a call error or an _any callee gives an unknown result; 2 cases; 436 of 436 cases of the type folders with k1; compiler and stable check with 0 errors.
- 2026-12-09: step 5 parts 2 and 3 (1.1.27 source): `agree env a b` (unify with the table of declarations) in place of `types compatible`; `TcEnv binds decls` is the environment of a body; declared types without parameters are `TyCon n []`, a constructor two types have `TyOneOf`; FINDINGS A66 found and fixed; suite 956 of 956 with k1; check of the compiler 7.7 s against 7.7 s of 1.1.26 (14 % more before equal types skipped `unify`); 6 cases, 2 unit checks, measure 10 of run-parse-time.sh.
- 2026-12-09: step 5 part 4 (`learned type`); A67 found and fixed (the walk had no table of declarations); first try filled nothing: `wsolved` follows only the top unknown, `solved` the whole type. Check of the compiler 7.7 s, as 1.1.26.
- 2026-12-09: step 5 part 5: `TypeFact` in `RTypeError`; `typecheck program all` gives (errors, facts).
## Files changed (keep current)
- src/main/ridgun/lib/front/check/infer/mod.ridgun, walk.ridgun; src/main/ridgun/lib/front/check/typecheck.ridgun; src/test/ridgun/test infer.ridgun; tests/runtime/run-infer.sh; tests/cases/type-inference/ (16)
- docs: ADR-0029, infer.md, typecheck.md, type-inference-inventory.md, FINDINGS (A58, A59), ADR-0009 row, FR-COMP-042, TS-COMP-042
## Verification performed (command → result, newest last)
- RIDGUNC=k1 bin/ridgunc run tests/run.ridgun type-inference --no-toolchain --llvm → 14 of 14 (1.1.24 candidate)
- RIDGUNC=k1 bin/ridgunc run tests/run.ridgun --no-toolchain → 433 of 435 per backend; the 2 (messages of two error cases) fixed by unifying the arguments first
## Exact next actions
1. Gate 1.1.24, install, commit step 2.
2. Step 3: calls and arithmetic read the walk (the variables of the signature fixed; `+` with its overloads; `check call target` default; `specialize hof return`).
## Decisions / open questions
- TASK-0082 (the lowering reads the checked types) depends on the types this task gives.
- The registry of built-ins is TASK-0118; until then the inference reads `builtin fn types`.
## Definition of done checklist
- [ ] requirements referenced are `implemented`  - [ ] tests automated & green
- [ ] security entries updated  - [ ] docs INDEX updated  - [ ] coverage matrix regenerated

## Design of step 2 (2026-12-08, read from typecheck 1.1.23 and parser)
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

## Design of step 4 (2026-12-08, read from typecheck and compiler of 1.1.26 source)
What the code does now:
- A declared type is `TyVar "adt:<entry>"`, the entry being its name and its marks: `|prim:Int` (and Real, String, Bool) for a variant that embeds a primitive (`type Num = Int | Real`), `|adt:X` for a variant that embeds the type X, `|poly` when it has variables. `adt accepts prim` and `types compatible` read the marks by `str contains`.
- An applied generic type (`Page T`, `Agent Msg Reply`, `SinkAgent Msg State`) is `TyTuple ((TyVar head):args)`; `Maybe T` is the text `"Maybe T"`. compiler.ridgun reads the tuple form (`copy cases by`).
- A constructor name that two declared types have gives the union `TyVar "adt:A|adt:B"` (`join adt ret ty`), which is compatible with either.
Step 4:
1. `RType` gets `TyCon String [RType]`: the name of a declared type and its arguments. `Maybe T` is `TyCon "Maybe" [T]`; `Agent M R`, `SinkAgent M S`, `Channel` are `TyCon` with their arguments; an applied generic type is `TyCon head args`. The texts `"adt:…"`, `"Maybe …"` and the tuple form go.
2. The marks are facts of the declaration, kept in one table by name (`RTypeDecl`: the primitives it embeds, the types it embeds, its variables), not in the type. `TyCon n []` accepts `Int` when the declaration of `n` embeds `Int`; `TyCon a` accepts `TyCon b` when `a` is `b` with compatible arguments, or `a` embeds `b`.
3. A constructor that two types have is a constrained unknown over those types (ADR-0029 point 7): the expected type, or the patterns that read it, choose one. Until the checker reads the walk (step 5), it is `_any` with the list of the types, checked when it meets a `TyCon`.
4. compiler.ridgun reads `TyCon` where it read the tuple form; `rtype to str` writes `TyCon` as the source writes the type, so every message keeps its text.
Measure: the build of the compiler against the version before, stop over 10 %; the messages of the error cases unchanged.

## Design of step 5 (2026-12-08, read from typecheck, infer/mod and infer/walk of 1.1.26 source)
What the code does now:
- `types compatible a b` (typecheck) answers yes or no, symmetric, and learns nothing; 45 calls in 30 functions (10 in `check binop`). Its rules: equal primitives, `Char` with `String`, tensors (element and `tensor dims unify`), variadics, the builtin parameters `_u8_data`, `_u8_or_ints`, `_int_or_u8` (`u8 param accepts`), a type variable or an unknown with any type, two `TyCon` by name and arguments, and the texts `adt:…`: a name and its entry, a union `adt:A|adt:B`, an entry with `|prim:Int` and the primitive, an entry with `|adt:X` and `X`.
- `unify` (infer) binds unknowns and knows only equal constructors; an unknown may carry a list of type names (`restrict`), checked when it is bound.
- The walk (infer/walk) runs only on functions that call a lifted lambda or alternatives.
Step 5, in this order, each part built, tested and committed:
1. **Declarations in the solution.** `ISolve` gets the table of declared types by name: the primitives a declaration embeds (`type Num = Int Int | Real Real`) and the types it embeds (`type Shape = Circle Circle | …`). `unify (ICon a []) (ICon b [])` with `a != b` holds when one embeds the other, and `unify (ICon a []) (ICon "Int" [])` when `a` embeds `Int`: the rule of today's marks, read from the table. A constructor two types have is an unknown restricted to the two (`restrict`, ADR-0029 point 7). Unit cases in src/test/ridgun/test infer.ridgun.
2. **One function decides whether two types agree.** `types compatible` is replaced by `agree env a b`: both types as `IType`, unified in a solution with the table, true when no error. `env` is the checker's environment record (`TcEnv fns decls`), which takes the place of the list `fns` in the checker's signatures, so the table reaches every place two types meet. The builtin parameters `_u8_data`, `_u8_or_ints`, `_int_or_u8` are restricted unknowns (point 7), `Char` and `String` one type for the checker (as `rtype to itype` has them since step 2).
3. **Declared types without parameters become `TyCon n []`.** The texts `adt:…`, `qualify declared adt`'s entries, `join adt ret ty`, `adt accepts prim`, `con meets var` go; `rtype to str` writes the name, so messages keep their text.
4. **The walk types every function.** The checker reads the solved types of locals, parameters of lambdas and results from the walk of the whole function (what one use learns, every use sees, ADR-0029 point 3); the checks of facts (tensor dimensions, sink agents, `mut` fields, processor operations) stay in the checker and read these types.
5. **Facts leave the list of errors** (`:tensor-elem:` becomes a result of its own, ADR-0029 point 8).
Measure after each part: the build of the compiler against 1.1.26 (stop over 10 %), run-parse-time.sh, the messages of the error cases unchanged.

## Design of step 5 part 4 (2026-12-09, read from typecheck and infer/walk of 1.1.27 source)
What the code does now: the checker types a local by its value only (`check block stmts scoped`, `bind let var`): `xs = []` is a `[_empty]` for every use after it, so `xs :: [1]` and `xs :: ["a"]` both build; the walk runs only on functions that call a lifted one.
Part 4:
1. When the checker binds `v = e` or `mut v = e` and the type of `e` is open (it holds `_any` or `_empty`), it walks the statements after it, in their scope, with `v` an unknown that starts at that type: the other locals and the signatures are `look`, the lifted functions are walked as in step 2, the solution knows the declared types. The solved type of `v`, as far as it is known, is its type for the checker (`learned type`). What one use learns, every later use sees (ADR-0029 point 3).
2. The environment of a body carries what the walk needs: `TcEnv binds prog`, `prog` the declared types, the entries of the type names (`tnames`) and the lifted functions (`TcProg decls tnames lifted`), made once per program.
3. The errors of that walk are not said: the checker says them at the use, with its messages.
Not chosen: one walk of the whole function with the type of each binding found by its place: a binding has no place in the tree (`StmtLet String RExpr`), and the scopes of the checker (clauses, guards, blocks) do not count bindings as a walk of the whole function does, so the two would have to agree on an order that nothing keeps.
Measure: the check of the compiler against 1.1.26 (stop over 10 %); bindings with an open type are few, each walks only the statements after it.
