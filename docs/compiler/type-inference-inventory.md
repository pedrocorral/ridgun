# Inventory: the special cases of the type checker (for ADR-0029)

Updated on 2026-12-08 for 1.1.24 (step 2): the rows marked gone. Taken on 2026-12-08 from `src/main/ridgun/lib/typecheck.ridgun` of 1.1.23 (3 347 lines, 446
functions). Each row is a mechanism that stands where a general rule should be, with the
functions that use it, and what ADR-0029 puts in its place. The counts are occurrences in the text.

## 1. How a type is written

| Mechanism | Where | Instead (ADR-0029) |
|---|---|---|
| A named type (an ADT, a record) is `TyVar` with a text: `"adt:Res\|prim:Int"`, 25 places. Its constructors and the primitive types it accepts are read from that text (`adt accepts prim` looks for `"\|prim:Int"`). | `qualify declared adt`, `join adt ret ty`, `types compatible`, `rtype to str`, `builtin fn types`, `builtin local types`, `is single poly var`, `parse option inner ty` | A type constructor with its arguments, `TyCon name [args]`. **In part in 1.1.26** (step 4, second part): a declared type with parameters (`type Box T`, `type Pair A B`) is `TyCon name [its parameters]`, built from the parameters `TypeDef` now keeps in order, so its arguments are compared (`Box String` where `Box Int` is expected stops the build) and reach the names of its patterns. Since 1.1.27 (step 5) a declared type without parameters and a record are `TyCon name []` too; what a declaration embeds is the table `decls of tdefs`, read where two types meet (`agree`); a constructor two types have is `TyOneOf`. Gone. |
| `Maybe T` is the text `"Maybe T"` and is parsed again where it is compared, 10 places. | `make option type`, `bind pattern`, `types compatible`, `qualify declared adt`, `rtype to str`, `pat tensor info` | `TyCon "Maybe" [T]`. **Gone in 1.1.26** (step 4, first part): `make option type` gives `TyCon "Maybe" [t]`; the constructors of `Maybe` return `TyCon "Maybe" [A]` (`declared type of`), so `Some n` is a `Maybe` of the type of `n`. |
| `Agent`, `SinkAgent` and `Channel` are compared by name, 34 places; a `Channel` is compatible with an `Int`; an `Agent` with a tuple that starts with `Agent`. | `types compatible`, `check agent create`, `check agent send`, `check agent ask`, `check agent sink create`, `specialize hof return`, `builtin fn types`, `parse type str` | `TyCon "Agent" [msg, reply]` and the others, each with its arguments. **In part in 1.1.26** (step 4): `Agent M R` and `SinkAgent M S` are built-in declared types with two parameters (`builtin typedefs`), `TyCon` by the rule of every declared type with parameters; the six clauses of `types compatible` and the clauses of `specialize hof return` are gone; a built-in that takes either kind (`stop`, `agent_state`, …) has one signature for each. A sink agent is no longer accepted where an `Agent` without arguments is written. `Channel` is no longer compatible with `Int` (1.1.26, step 4, fifth part); it is still a name, as every declared type without parameters is still a text `adt:…`. |
| Signatures are texts (`FnDef name [String] String …`) parsed again in the checker, 37 calls of `parse type list strs`, `parse type str`, `parse option inner ty`. | throughout | Parsed once into types. |
| A type variable and a type not known are the same constructor, `TyVar String`, told apart by the text: a lower-case name is a variable of a signature; `_any`, `_empty`, `_seq`, `_lamv`, `_chan_or_agent`, `Maybe` are "not known" in different ways (`is poly type var`). | `is poly type var`, `is poly tyvar` | Two constructors: a variable of a signature (fixed inside the body, renewed at each call) and an unknown (`TyMeta n`, solved by unification). |

## 2. Compatibility instead of unification

| Mechanism | Where | Instead |
|---|---|---|
| `types compatible a b` answers yes or no and learns nothing: a type not known is compatible with every type and is never bound by it. The variables of a generic signature are bound by a second mechanism, for one call only (`collect poly binds`, `finish poly call`); what is learned there does not reach the unknowns of the body. 31 functions call `types compatible`. | `types compatible`, `check call sig`, `args match params`, `check binop`, `check case body ty`, `check guard body ty`, `check list elems uniform` … | `unify a b`, which binds the unknowns, so that what one use learns, every other use sees. Since 1.1.27 (step 5) `types compatible` is gone: the 57 calls are `agree env a b`, `unify` with the table of declarations; what one use learns reaching the other uses of the body is step 5 part 4. |
| The result of a generic function is fixed by name: `map`, `\|\|map`, `filter`, `\|\|filter`, `fold`, `Some`, `receive_from`, `try_receive_from`, `agent_state` (11 clauses of `specialize hof return`). | `specialize hof return` | Their signatures with variables (`map : (a => b) [a] => [b]`), instantiated at each call. No clause by name. **Gone in 1.1.26** (step 3, then step 4): `map`, `filter`, `fold`, `Some` first; then `receive_from`, `try_receive_from`, `agent_state`, whose signatures take `(Agent A B)` and give `B`; `specialize hof return` is gone. |

## 3. Unknowns that become a type by default

| Mechanism | Where | Instead |
|---|---|---|
| Arithmetic on two operands whose type is not known gives `Int`; with one known `Real` gives `Real`; `+` on texts gives `String`. The order of the guards decides. | `check arith binop` | A constrained unknown, "a number" or "a number or a text", solved when a use fixes it; still open at the end of the function: one rule, in one place, said in the ADR. **Gone in 1.1.26** (step 3): two operands of types not known give that unknown (`poly operand type`), not `Int`; an integer-only operator gives `Int`, its one type. |
| Calling something that is not known to be a function gives `Int` with an error; inside the probe of `:lamval:` the error is dropped and the `Int` stays (RG-125). | `check call target` | The callee is unified with `args => result`: an unknown becomes that function type. Inside lifted clauses this holds since 1.1.24: the probe of `:lamval:` is gone, and the walk of `infer` unifies the callee with `args => result`. **Gone in 1.1.26** (step 3): a callee of type `_any` gives an unknown result with no error; after every error of a call the result is an unknown, not `Int`, so the error is said once. |
| `"_any"` is given where a type was not found, 17 places; a list without elements is `"_empty"` (9), a sequence select `"_seq"` (6). | `bind pattern`, `check expr`, `finish call check`, `first known type`, `tensor elem any`, `finish list type`, `check seq select` … | A fresh unknown. `[]` is a list of an unknown. |
| `first known type`: the type of several branches is the first one that is known. The order of the branches decides (RG-125: `\| Done _ => f n \| otherwise => True` fails, the same branches the other way round build). | `first known type`, `lambda checked ret`, `lambda val bind` | Every branch is unified with one unknown. **Gone in 1.1.24** (step 2): `first known type` was read only for lifted functions; their branches are unified by the walk of `infer`. |

## 4. Lifted lambdas and alternatives

| Mechanism | Where | Instead |
|---|---|---|
| A lifted function gets three extra entries: `:lamret:` (its body with variables, for the form of an agent step), `:lamval:` (its value with the parameters as `_lamv`, for its callers, 1.1.21), `:lamargs:` (the types its call gave, carried as fake `TypeError` entries and taken out again by `drop lamarg facts`). It is checked a second time after the other functions (`check lambdas typed`). | `lambda ret bind`, `lambda val bind`, `probe param types`, `with lambda ret`, `lambda arg fact list`, `drop lamarg facts`, `check lambdas typed`, `collect fns for refs` | A lifted function is inferred with the function that holds it: its parameters are unknowns unified with the types of its call, its body is inferred once, in the same unification. **Gone in 1.1.24** (step 2): `walk.ridgun` and `infer lifted acc`, docs/compiler/infer.md. |
| `_lamv` and its rule in `check arith binop` (1.1.21). | `check arith binop`, `is poly type var` | Gone with the above. **Gone in 1.1.24**. |

## 5. Facts carried in the list of errors

| Mechanism | Where | Instead |
|---|---|---|
| `TypeError ":tensor-elem:" …` (6) and `TypeError ":lamargs:" …` (3) carry facts for later passes inside the list of errors, and are filtered out before the errors are shown. | `str add fact`, `tensor elem info`, `drop tensor infos`, `lamarg facts`, `drop lamarg facts` | The facts are a result of their own; the list of errors holds errors. The `:lamargs:` facts are **gone in 1.1.24** (step 2); the `:tensor-elem:` facts stay until step 5. Since 1.1.27 (step 5 part 5) a fact is `TypeFact`, a constructor of its own, and `typecheck program all` gives errors and facts apart (the `:lamargs:` entries went in step 2). Gone. |

## 6. Types of built-in functions

| Mechanism | Where | Instead |
|---|---|---|
| 137 built-ins have a type in `builtin fn types`, with pseudo-types for "one of these": `_u8_data` (a String or a `Tensor[U8]`), `_u8_or_ints`, `_int_or_u8`, `_chan_or_agent`, checked by `u8 param accepts`. | `builtin fn types`, `builtin local types`, `u8 param accepts`, `is u8 param` | A constrained unknown, as for arithmetic. |
| Four tables by name give results or checks: `finish call check` (about 15 tensor markers), `numeric tensor helper name` (11), `word builtin bits` (12), `group literal elem`. | those functions | First stays as it is: these are facts of the built-ins, not rules of inference. A registry of built-ins, read by every phase, is a separate decision (the same facts are in about 12 tables in `parser`, `compiler` and `typecheck`). |

## What is not a special case
The checks of tensors (dimensions, subscripts, `check matmul dims`), of agents (a sink has no
output), of `mut` fields and of processor operations check facts of the language, not guesses about
types. They stay; they read the types the inference gives.
