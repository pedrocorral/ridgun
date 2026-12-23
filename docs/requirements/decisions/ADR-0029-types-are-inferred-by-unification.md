---
id: ADR-0029
title: Types are inferred by unification, in one module, instead of rules for each case
status: accepted
date: 2026-12-08
supersedes: []
affects:
  - src/main/ridgun/lib/front/check/typecheck.ridgun
  - src/main/ridgun/lib/common/ast.ridgun (RType)
  - docs/compiler/type-inference-inventory.md
  - docs/compiler/typecheck.md
  - FR-COMP-038 (the types of alternatives)
  - FINDINGS (RG-125)
---
# ADR-0029 — Types are inferred by unification, in one module

## Context
The type checker has no general way to find a type that is not written. Where a type is not
known it applies a rule of the place: arithmetic on two unknowns is an `Int`, a call of something
not known to be a function is an `Int`, several branches take the first type that is known, a
generic function such as `map` has its result written by name, a lifted alternative gets three
extra entries (`:lamret:`, `:lamval:`, `:lamargs:`). Each rule was added for a case found;
`docs/compiler/type-inference-inventory.md` lists them (2026-12-08).

The rules meet. RG-123 (1.1.21) added `_lamv` and `:lamval:`; RG-125 is the result: in
`after f r n = r -> | Done _ => f n | otherwise => True`, with `f : Int => Bool`, the call `f n`
is typed with `f` unknown, gives `Int`, and the body is an `Int`; the same two branches the other
way round build. 1.1.20 printed `True`.

## Options considered
1. **Keep the rules and fix each case.** Each fix is small; each adds a rule that meets the
   others, and the result depends on the order the checker looks at things.
2. **Type the lifted alternatives with the types of their call only.** Fixes RG-123 and RG-125
   and removes the extra entries of section 4 of the inventory. Leaves the defaults to `Int`,
   `first known type` and the rules by name.
3. **Inference by unification for every expression** (chosen). One mechanism, the one of the ML
   family (Hindley-Milner): an unknown type is a variable; each use states an equation between
   types; `unify` solves them; a conflict is an error that names both sides. The order of the
   branches, or of the code, does not change the result.

## Decision
Option 3. The inference is a module of its own, `infer` (`src/main/ridgun/lib/front/check/infer/`), an
ordinary module since ADR-0027. The type checker asks it for the types; the checks of facts of
the language (tensor dimensions, sink agents, `mut` fields, processor operations) stay in the
checker and read those types.

1. **Two kinds of variables.** A variable of a signature (`a` in `fn :: same a => a`) is fixed
   inside the body and renewed at each call. An unknown (`TyMeta n`) is solved by unification.
   Today both are `TyVar` with a text, and `_any`, `_empty`, `_seq`, `_lamv` are more kinds of
   unknown.
2. **Types with their arguments.** A named type is `TyCon name [arguments]`: `Res`,
   `Maybe Int`, `Agent Msg Reply`, `Channel`. Today they are texts (`"adt:Res|prim:Int"`,
   `"Maybe Int"`) parsed again where they are compared. Signatures are parsed into types once.
3. **`unify a b`** binds unknowns, with the occurs check (an unknown cannot contain itself).
   It replaces `types compatible`. A list of equations is solved in one pass; the solution is a
   map from unknowns to types.
4. **Signatures give the types of top-level functions.** Every top-level function has one, so
   the inference does not decide which functions are generic; it infers only inside bodies:
   locals, lambdas, alternatives, operators, calls. A generic signature is instantiated with
   fresh unknowns at each call: `map : (a => b) [a] => [b]` gives the result of `map`, and the
   11 clauses of `specialize hof return` go.
5. **The expected type goes down.** The signature `=> Bool` of `after` is the expected type of
   its body, so the branches are unified with `Bool` and a wrong branch is named as such.
6. **A lifted lambda or alternative is inferred with the function that holds it.** Its
   parameters are unknowns unified with the types of its call; its body is inferred once, in
   the same solution. `:lamret:`, `:lamval:`, `:lamargs:`, `_lamv` and `check lambdas typed` go.
7. **Operators and built-ins with several types use constrained unknowns.** `+` takes "a number
   or a text", `-` "a number", the shifts and rotations an `Int`; `_u8_data` is "a String or a Tensor[U8]". The
   constraint is checked when the unknown is solved. An unknown still constrained at the end of
   its function takes the first type of its constraint (`Int` for a number); this is the one
   default, written in one function, and the error or the warning about it is said there. Today
   the default is spread over `check arith binop` and depends on the order of its guards.
8. **Facts are not errors.** The facts for later passes (`:tensor-elem:`, `:lamargs:`) are a
   result of their own, not entries in the list of errors.
9. **Not decided here:** a registry of built-ins read by every phase (the same facts are in about
   12 tables of `parser`, `compiler` and `typecheck`); the inference reads the types of the
   built-ins from `builtin fn types` until that has its own decision.

## How it is checked
Cases in `tests/cases/type-inference/`, written before the code, at three levels:
- **low:** literals, arithmetic, a call of a top-level function, a call of a generic one
  (`same 3`, `map`);
- **middle:** a lambda given to a function; alternatives whose branches give one type (RG-123:
  texts joined with `+`); a parameter that is a function called inside an alternative (RG-125);
  the same branches in both orders give the same result; an operator on two unknowns fixed
  later by a use;
- **high:** alternatives inside a lambda inside alternatives; a function returned and called;
  records and `Maybe` through a generic function; a tensor through a lambda; an agent's step;
  errors: two branches of different types, a number used as a text, an unknown that contains
  itself, each with a message that names both sides.
Each case says its expected output or its expected error. Every case of the suite that builds
today builds after each step, with the same output, unless the step names it as a fault fixed.

## Order of the work
Each step builds with the compiler installed by the step before, and has its gate.
1. **The module `infer` and its cases**, beside the checker and not used by it: types with
   `TyMeta` and `TyCon`, `unify`, instantiation of signatures, constrained unknowns, the default
   of point 7. Its own unit cases, at the three levels above, on types written by hand.
2. **The lifted lambdas and alternatives use it** (point 6). RG-123 and RG-125 are its cases;
   section 4 of the inventory goes.
3. **Calls and arithmetic use it** (points 3, 4, 7): `specialize hof return`, the default to
   `Int` of `check arith binop` and `check call target`, and `first known type` go.
4. **Named types become `TyCon`** (point 2): the texts `"adt:…"` and `"Maybe …"` and the
   comparisons by name of `Agent`, `SinkAgent`, `Channel` go. This changes `RType` in `ast`.
5. **`types compatible` goes**; facts leave the list of errors (point 8).
After each step the time and memory of the build of the compiler are measured against the
version before; a growth over 10 % stops the step and is looked at first. The inventory marks
each row as gone, with its version.

## Consequences
- One function decides whether two types agree, and it learns from each use.
- The result does not depend on the order of branches or of the code.
- A program that built by luck of order may stop building, with a message naming both sides;
  each such case found in the suite is written in FINDINGS with the step that found it.
- New rules of typing are equations given to `unify`, not new markers.
- Not decided here: the registry of built-ins (point 9).

## Progress
- Cases first (2026-12-08): FR-COMP-042, TS-COMP-042 and 14 cases in `tests/cases/type-inference/`;
  on 1.1.23 11 pass, 3 fail (FINDINGS A58, and A59: alternatives given as a function whose
  branches give a text and an Int build and print `[one, 2]`).
- Step 1 (2026-12-08): the module `infer` (`src/main/ridgun/lib/front/check/infer/mod.ridgun`, 41 functions,
  docs/compiler/infer.md) with 20 unit checks (`src/test/ridgun/test infer.ridgun`). Its own type,
  `IType`, stands beside `RType` until step 4. Two unknowns made one are joined by rank, so the
  way from an unknown to its type stays short: 2 001 unknowns made one in a chain took 1.7 s when
  the first always stood for the second, 22 ms by rank. No file of the compiler imports it yet, so
  the compiler is unchanged and has no new version.
- Step 2 (2026-12-08, 1.1.24): the lifted lambdas and alternatives take their types from the walk
  of `infer` (`src/main/ridgun/lib/front/check/infer/walk.ridgun`, docs/compiler/infer.md): each function that
  calls or names a lifted one is walked with its signature, the clauses of the lifted function at
  its first use, after its parameters were made one with the arguments of that use (point 5: so
  `n % s` with `s` a text is named inside the clause, as before). The solved types are the
  signatures of the lifted functions, checked then as ordinary functions. Gone: `:lamret:`,
  `:lamval:`, `:lamargs:`, `_lamv`, `first known type` and 24 functions of the checker (inventory,
  section 4). FINDINGS A58 (RG-125) and A59 fixed; 16 cases in `tests/cases/type-inference/`, all
  pass. Choices of this step, each written in infer.md "As built": the variables of the signature
  of the function walked are unknowns (the checker still checks generic bodies with its own rule,
  and the walk must not be stricter); `+` has no list of types yet (a user type may define it;
  step 3); a generic declared type other than `Maybe` is an unknown until step 4. Measured on the
  build of the compiler, 1.1.23 against the candidate, same sources: the sum of the phases 18.4 s
  and 18.4 s against 21.2 s and 18.3 s, the check 2.49 and 2.52 s against 2.63 and 2.49 s (the
  difference is within the noise of two runs); peak memory 998 008 KB against 1 003 380 KB (+0.5 %). On
  a program of n functions, each with alternatives inside a lambda, the check takes 128 ms for
  800 and 245 ms for 1 600 (1.1.23: 393 and 1 435 ms, its ordering of the lifted functions was
  quadratic); `tests/runtime/run-infer.sh` checks it, with both targets and the peak memory.
- 1.1.26 (2026-12-08): step 3, first part. The clauses of `specialize hof return` for `map`, `||map`, `filter`, `||filter`, `fold` and `Some` go: the generic signatures of these names (`map (A => B) [A] => [B]`, `fold (B A => B) B [A] => B`) give the type of the result when `check call target` binds `A` and `B`, so the clauses gave by name what the signature gives. Checked: the cases of type-inference, lists, functions, adts, alternatives, parallel, agents, names; the compiler and stable type check with 0 errors. Still here: the clauses of `receive_from`, `try_receive_from`, `agent_state` (their types are `Agent` by name, step 4), and the default to `Int` of `check arith binop` and `check call target` (the rest of step 3).
- 1.1.26 (2026-12-08): step 3, second part. The defaults to `Int` go. Arithmetic on two operands of types not known gives that unknown (`poly operand type`): `y = x + x` with `x : A` is an `A`, so `str len y` builds when `A` is a text (it said "arg #0 has type Int, expected String"); an integer-only operator (shifts, `mulhi`, `clmul`) gives `Int`, its one type, which is not a default. A callee of type `_any` is a function to an unknown result; after an error of a call the result is an unknown, so `str len (missing 3)` says only that `missing` is not defined. Why not a constrained unknown in the checker: the checker gives types bottom-up and has no solution to hold one; the walk of `infer` has it, and the checker reads the walk in step 5, when `types compatible` goes. Cases: type-inference/arithmetic_on_unknown_operands_gives_the_unknown, type-inference/arithmetic_on_unknowns_in_a_guard_a_pipe_and_a_local, type-inference/an_error_in_a_call_is_said_once.
- 1.1.26 (2026-12-08): step 4, first part. `RType` has `TyCon String [RType]`; `Maybe T` is `TyCon "Maybe" [T]` instead of the text `"Maybe T"` (`make option type`), and the constructors of `Maybe` return `TyCon "Maybe" [A]` (`declared type of`). The walkers of types (`subst poly type`, `collect poly binds`, `qualify declared adt`, `types compatible`, `rtype to itype`, the patterns of `Some`, `copy cases by` in compiler.ridgun) read it by its structure; `parse option inner ty` is gone. This also restores a check the first part of step 3 lost: with the clause of `Some` gone from `specialize hof return`, `Some 3` where a `Maybe String` is expected built, since the type of `Some` was the entry `adt:Maybe…`, which has no `A` to bind; now it stops with "body has type Maybe Int, expected Maybe String", as in 1.1.25. The other declared types are still their entry `adt:…`: they become `TyCon` when `TypeDef` keeps the order of its parameters (next part). Found while writing the cases: FINDINGS A64 (a tuple of `Maybe`s in a signature is read as `Maybe`), on 1.1.25 too. Cases: type-inference/some_is_a_maybe_of_its_value, type-inference/a_maybe_keeps_its_argument_through_calls_lists_and_patterns.
- 1.1.26 (2026-12-08): step 4, second part. `TypeDef` keeps the parameters of a declaration in their order (`TypeDef String [String] [RVariant] [RField]`, ast.ridgun; `tparam names` in the parser gives the same letters `subst tparams` writes into the variants). A declared type with parameters is `TyCon name [its parameters]` (`declared type of`), so its arguments are compared in order (`types compatible` on two `TyCon`; a `TyCon` with a `TyVar` through `con meets var`) and reach the names of its patterns (`con ctor params`: `Full s` on a `Box String` gives `s` a `String`). `Box` written without arguments is `TyCon "Box" []` and takes any `Box`. Up to 1.1.25 the type was its entry `adt:Box…` and lost its arguments: `open (put in "x")` with `open Box Int => Int` built and printed `()`; now it stops with "arg #0 has type Box String, expected Box Int". A consequence: a program that declares its own `type MaybeInt = Some Int | Nothing` no longer meets the built-in `Maybe` by the prefix of its entry (`adt:MaybeInt` contained `adt:Maybe`): `try receive from` gives a `Maybe`, so four agents cases and the unit test of parallel and tensors that declared such a type now use `Maybe Int`, `Maybe Point`, `Maybe String`. Not done here: `Agent`, `SinkAgent`, `Channel` (next part); the clause of `Some` in `pat tensor info`. Cases: type-inference/a_declared_type_keeps_its_arguments, the_arguments_of_a_declared_type_keep_their_order, a_declared_type_with_arguments_in_lists_patterns_and_nesting.
- 1.1.26 (2026-12-08): step 4, third part. `Agent M R` and `SinkAgent M S` are built-in declared types with two parameters (`builtin typedefs`); a declared type with parameters is generic (`poly tag for tdef` reads the parameters `TypeDef` keeps, since these two have no variants), so a signature `(Agent Int String)` is `TyCon "Agent" [Int, String]` by the rule of every such type, and `agent`, `agent sink` give the same form (`agent ty`, `sink agent ty`). The six clauses of `types compatible` that took the tuple an agent was (`(TyVar "Agent", M, R)`) are gone, and so is `specialize hof return`: `receive_from`, `try_receive_from`, `agent_state` have the signatures `(Agent A B) => B` (`Maybe B` for `try`), and a built-in that takes either kind (`stop`, `agent_alive`, `agent_dropped`, `agent_flush`, `agent_state`) has one signature for each, chosen by `collect matching sigs`. Why not a rule "a sink agent is an agent" in `types compatible`: it would be a clause by name again; the built-ins that take both say so in their signatures, and a function of the program that takes both can say `A`. Consequence: a sink agent given where `Agent` is written stops the build (a sink agent gives no reply). Not done: `Channel`, still a name compatible with `Int`. Checked: agents, parallel, functions (134 of 134). Cases: agents/the_reply_type_of_an_agent_reaches_receive, a_sink_agent_is_not_an_agent_that_answers, the_types_of_both_kinds_of_agent_reach_their_uses.
- 1.1.26 (2026-12-08): step 4, fourth part. The clause of `Some` in `pat tensor info` goes: a constructor taken apart on any type with arguments gets the types of its arguments from `con ctor params`, the rule `bind pattern` uses. This fixes a defect the second part made visible and 1.1.25 had too: a `Tensor[U8]` in `Full t` on a `Box Tensor[U8]` was read by words (`t_(1)` gave 4, then "tensor index out of range"). Case: tensors/bytes_in_a_declared_type_with_arguments.
- 1.1.26 (2026-12-08): step 4, fifth part. The clause of `types compatible` that took a `Channel` for an `Int` goes: a channel is a `Channel`. Up to 1.1.25 `twice ch` with `twice Int => Int` built and printed `()`; now it stops with "arg #0 has type Channel, expected Int". No case, nor the compiler or stable, gave a channel where a number is expected (agents, tensors, parallel 322 of 322; both check with 0 errors). `Channel` is still a name, as each declared type without parameters is still its text `adt:…` until the next part. Case: agents/a_channel_is_not_an_int.
- 1.1.26 (2026-12-08): the rest of step 4 goes with step 5. Left: a declared type without parameters (and a record) is still its text `adt:…`, whose marks (`|prim:Int` for a variant that embeds a primitive, `|adt:X` for one that embeds a type, the union `adt:A|adt:B` of a constructor two types have) are read by `types compatible`. As `TyCon n []` those marks are facts of the declaration, kept in a table by name (design of step 4, point 2), and they are needed where two types meet. That place is `unify` of step 5, which has its environment; in this step it is `types compatible`, called from 71 places in the checker that have no table: carrying the table through all of them is work that step 5 deletes. So the order is: `unify` with the table of declarations first, then the declared types without parameters become `TyCon` in the same change.
- 1.1.27 source (2026-12-08): step 5, first part. The solution of `infer` knows the declared types (`solution with decls`): for each name, the types its variants embed. `unify` makes two types without arguments one when one embeds the other (`type Num = Int Int | Real Real`: a `Num` meets an `Int`), and an unknown restricted to several declared types (a constructor two types have) meets a type one of them embeds. These are the marks `|prim:` and `|adt:` of the checker's texts, as a table read where two types meet; the checker does not read them yet (part 2). Unit checks: src/test/ridgun/test infer.ridgun, 26 (6 new), on both targets.
- 1.1.27 source (2026-12-09): step 5, parts 2 and 3. One function decides where two types meet: `agree env a b` (typecheck), `unify` of both in a solution with the table of declared types, each letter of a signature an unknown on its own side, a type with choices (a variadic, the builtin parameters `_u8_data`, `_u8_or_ints`, `_int_or_u8`, a constructor two types have) read one way at a time, the facts of tensors (packing, dimensions) checked beside. `types compatible`, `adt accepts prim`, `con meets var`, `u8 param accepts` go. The table reaches the 57 calls through the environment of the body, `TcEnv binds decls` (`RTcEnv`), which took the place of the list of signatures in 54 functions of the checker and was added to 35 that compared types without it. A declared type without parameters is `TyCon name []`; the texts `adt:…` and their marks go; a constructor two types have is `TyOneOf` (point 7). `unify`: a type with parameters written without them takes any arguments. Not chosen: a parameter `decls` beside the list in every function (two arguments where one environment says it), and the facts kept as marks of the type (the reason of step 5). Found on the way: FINDINGS A66 (`A => A` taken for `Int => String`) and A67 (the walk of `infer` started without the table, so an Int where a `Num` is expected inside a lambda was an error; `infer function` takes `decls`). Equal types do not go through `unify` (a type is one with itself): without that the check of the compiler took 14 % more time. Suite 956 of 956 with the candidate.
- 1.1.27 source (2026-12-09): step 5, part 4, as designed in TASK-0116: what later uses learn of a binding. `v = e` (or `mut v = e`) whose type the value leaves open (`_any`, `_empty`) walks the statements after it with `v` an unknown, in a solution with the declared types; the open parts are filled with what the walk solved (`learned type`), so `acc = []` followed by `acc :: [1]` is a `[Int]` for every use after it. The environment of a body carries what the walk needs (`TcProg decls tnames lifted`, made once per program). The errors of that walk are not said; the checker says them at the uses. Not chosen: the walk of the whole function with each binding found by its place, which the tree does not give (`StmtLet String RExpr` has no place) and the scopes of the checker do not count as the walk would.
- 1.1.27 source (2026-12-09): step 5, part 5. Facts are not errors (point 8): a fact for lowering is `TypeFact "fn|name|K"`, a constructor of its own, no longer an error of the function `:tensor-elem:`; `typecheck program all` gives the errors and the texts of the facts apart, and lowering takes both. Not chosen: a third result beside the type and the errors in each of the 180 functions of the checker that give errors; the facts travel with the errors, typed, and are parted once at the end of the check. With it, step 5 is done in source.
- 1.1.32 source (2026-12-10): what an agent with a state answers. `agent f s0` is an agent with a state, and its step gives `(new_state, reply)` (spec, Native Agent Model), so the agent answers the second of the pair, always (`infer stateful agent out`). Up to 1.1.31 the pair was the reply unless its first part agreed with the state and the pair did not, a guess that a state of a type variable always met: `Slot (agent (prun) s0)` with `prun S (PMsg S J R) => S R` was an `Agent … (S, R)` and did not build. Not chosen: keeping the guess for a step that gives only the state, which the signature of `agent` does not allow. Case: agents/a_generic_agent_with_a_state_answers_the_second_of_the_pair.
- 1.1.32 source (2026-12-10): inventory rows 15 and 30. A type not known is `TyUnknown`, a constructor of `RType` of its own, no longer `TyVar` with the texts `_any`, `_empty` and `_seq` told apart from a variable of a signature by the text. `[]` is a list of an unknown; a failed call, a name not found and a sequence select of a value not known give an unknown. Two defaults went with the texts: a select of one position from a value not known gave `Int`, and so did the element read from a tensor whose elements are not known; both are unknowns now (point 7: the only default is the one of `settle unknowns`). Not chosen: numbering the unknowns of the checker (`TyMeta n`) with a solution carried through its 180 functions; the checker compares types with `agree`, where each unknown is one on its side, and what later uses learn of a binding is the walk of `infer` (step 5 part 4), where an unknown is `IMeta n`. Fixed on the way: two programs written in the order before 1.1.32 (`xs fold 0 f`; the checks of the tests of the core language), found by the type-inference cases.
- 1.1.32 source (2026-12-10): inventory row 14. Each text of a type is parsed once in a check. A function and its parsed signature are `SigFn` (`sig fn of`), made once per program: the registration of the signatures, the walk of `infer` (`infer one function`), the check of each body (`check one function`) and the check of `idem` read it; each of the four parsed the text again. A declaration and the parsed types of its variants and fields are `TypeParts` (`type parts of`), made once per program: the registration of its constructors and getters reads it (the type of each field was parsed twice, for the constructor and for the getter), and so does the search of the types that hold a `mut` field, which went round until nothing grew and parsed every part again at each round. Not chosen: types instead of texts in the tree (`FnDef name [RType] RType`), which changes the parser, the lowering and the formatter, all of which read the text; the text is the source of the messages and of `ridgunc fmt`, and the checker is the one reader that needs it parsed. The types written in an expression (`Tensor[Real * n]`) are parsed where the expression is checked, once each.
- 1.1.32 source (2026-12-10): inventory rows 13 and 50. `Channel` is a built-in declared type without constructors (`builtin typedefs`), written `TyCon "Channel" []` in the registry, as `SysOs` and `SysArch` are; it was `TyVar "Channel"`, a variable by its constructor and a type by its text. The parameters of built-ins that take one of several types are `TyOneOf` in the registry, read by `readings` as a constructor two declared types is; the texts `_u8_data`, `_u8_or_ints`, `_int_or_u8` and their three clauses are gone. `_chan_or_agent`, which `is poly type var` took for a variable (any value was accepted), was the parameter of the channel form of `receive from` and `try receive from`, whose agent form has its own signature: it is `Channel`. The bare text `Maybe` (also a variable) was the result of `try receive from`, `chan try recv` (now `Maybe A`) and `receive from timeout`, whose values `Ok v` and `Err Timeout` have no declared type: its result is `TyUnknown` until one is chosen (FINDINGS A80, a decision of the language). With these, `is poly type var` is the rule of the grammar alone: a one-letter name is a variable. Row 51 is kept by its own verdict.
- 1.1.46 (2026-12-11): `hold` beside `unify` (ADR-0039 rule 4). Where a declared type is expected, a
  value of a member of a union holds, and the arguments of a type follow theirs where its parameter
  stands only in the fields of its constructors (`follows table`). `unify` is unchanged: two values
  of two types that meet where no declared type is expected are one type or an error (ADR-0039 rule
  3), and a member is not an embedding (`embeds`), which `unify` reads both ways. The checker asks
  `holds` at the 15 places where a declared type is expected and `agree` at the others.
- Done in 1.1.68.175 (2026-12-23), by `grep` of the inventory over src/main/ridgun/lib: `RType`, `TyVar` and the
  texts that stood for an unknown, `types compatible`, `specialize hof return`, `first known type`, `check arith
  binop` and the texts `adt:` and `prim:` are not there. One solution decides where two types meet
  (`front/check/unify`, `front/check/solve`); the facts for the lowering are the types on the nodes of T. Point 9,
  the registry, was decided by ADR-0033.
