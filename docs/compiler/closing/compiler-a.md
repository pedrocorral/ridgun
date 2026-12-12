# Closing report: compiler-a (`src/main/ridgun/lib/middle/lower/compiler.ridgun`)

Nothing was built and no suite was run. The compiler type-checks after the changes
(`bin/ridgunc check src/main/ridgun/ridgunc/main.ridgun`: 0 errors, run 3 times).
Every expected output below is written by reasoning, or copied from a control program that the
installed compiler runs right. The probe programs are in `~/.cache/ridgun-tests/close-compiler-a/`.

| id | verdict | what changed (function names) | test file |
|---|---|---|---|
| A1 (text offset, field position, local slot) | fixed | New `known place`: a value below 0 stops the build with `[ridgunc] internal error: the compiler asks for the text / field / local '<name>', which it did not record` and exit 70, as `known fn id` does. `lookup str off` (so `env str off` and the dispatch builders), `env field idx` and `env var slot` use it. `env var slot idx` is removed (its only caller was `env var slot`). `lookup fn id map` is left as it is: the library path reads 0 as "no main". | none: a correct compiler never gives this message, so no source can show it |
| A2 | fixed (fault shown: a chain of 13 callers written in zig-zag order, the agent ran the function inside `send`) | `compute heavy fn set`: the round limit is `1 + the number of pairs` instead of 8. Each round that changes something marks one function at least, so this is enough and it ends. | `tests/cases/agents/heavy_function_through_a_long_chain_of_callers.ridgun` |
| A8 | fixed, message only (the build already stopped, with "the result is not the group, or the groups, it declares") | New `cpu all groups`. `cpu operation checked` asks `not (cpu all groups rtys)` instead of `cpu any bad rtys`, so a result declared as an Int or a table gets the message that says a result is a group. The wrapper without `rg_cpu_drop` is never written to a file: the error stops the build before. | `tests/cases/tensors/arch_result_that_is_not_a_group_fails.ridgun` |
| A9 | fixed (fault shown: `twice (group pick b [0, 1])` built, and the IR had `call <4 x i32> @..._o0(<2 x i32> %c12)`) | `cpu call` checks the arguments with new `cpu args fit` against the parameters at the width of the context, and gives an error with the name of the operation called. | `tests/cases/tensors/arch_call_with_a_group_of_another_size_fails.ridgun` |
| A10 | fixed (fault shown: `build --so` made a library from an `idem ::` with an Agent parameter and from an `arch ::` with an Int result) | `build native so after check` computes `cpu units errors` and `idem errors` as the executable path does; new `build native so checked` prints them and gives 1, or builds. | `tests/toolchain/so_refuses_arch_and_idem_errors.sh` (a `tests/cases` file cannot ask for `--so`) |
| A11 | fixed (fault shown: with a user function `stop`, a parameter `stop` and a local `stop` were read as `()`) | `shadow name`, `shadow expr`, `shadow exprs` take the names the clause binds (`collect cases all locals` of that clause) and leave them as they are. New `shadow case`; `shadow cases` and `shadow fndefs` pass the list. | `tests/cases/names/local_named_like_a_shadowed_builtin.ridgun` |
| A12, spawn dispatch above 3 parameters | fixed (fault shown: an agent of a function of 4 parameters answered `()`) | `build spawn dispatch instrs`: an arm for `arity >= 4` (the argument is a tuple of `arity` items, checked with `NMatchTuple`). New `build spawn unpack tuple` and `spawn dispatch slots`; the two `NativeFn 2 "__rg_dispatch_spawn"` lines take the frame size from it (it was 6). | `tests/cases/agents/agent_of_a_function_of_four_parameters.ridgun` |
| A12, call2 for 0 or 1 parameter | not done. It is a fault: `k = adder` (one parameter, gives a function) then `k 5 10` prints `()`, expected 15. The right arm calls the function with the first argument and then calls its *result* with the rest (a second dispatch, with the rest as a value, a tuple or the `__rg_rest__` list, and the ownership of each slot). I cannot write that sequence safely without building and running it. | nothing | none |
| C1 | fixed (deleted) | The bytecode lowering: `bind pat vars`, `emit pat checks`, `compile binop`, `compile rexpr` and all the `compile ...`, `finish ...`, `merge ...`, `append instr`, `wrap region bc`, `emit guard branch` functions down to `compile rprogram`, and `ensure local`, `ensure local branch` (only they used them). Kept, because other code uses them: `list str len`, `find local idx`, `lookup local`. No name of the deleted ones is in `src/`, `tests/` or `src/test/` in either spelling, except in a comment of `ast.ridgun` line 84. | none (no behaviour) |
| C2 | fixed for 6 of 7 | Deleted, nothing uses them: `lower make repeated list`, `share cons exprs`, `cpu head feats`, `cpu index list`, `build native so library`. `cpu loop result types` deleted and its two callers (`cpu loop shape`, and the loop writer that calls `cpu loop end`) call `cpu result types` (same body). **Not deleted: `build native fast executable`**: `src/main/ridgun/ridgunc/main.ridgun` line 202 calls it, and that file is not mine. | none (no behaviour) |
| D1 (`compiler.ridgun` only) | fixed | The header gives `src/main/ridgun/lib/middle/lower/compiler.ridgun`, no longer says "AST-to-Bytecode" or "v0.9.0 Spec". `emit rglib payload` writes `-- SELF_HOSTED_COMPILER: ridgunc` (no version: nothing reads the line, and the compiler library does not know the version, which is a text in `ridgunc/main.ridgun`). | one assert added in `src/test/ridgun/test lib and plugins.ridgun` |
| D2 | fixed | Comments only. FR-COMP-024 section: the heads are variables or values the pattern fixes. Moved to their function: the field-read comment (to `lower named field read`), "A getter whose field can be taken" (to `take field ok`), "The size of an element of a kind" (to `fuse kind lg`; `is packed raw kind` has its own now); the comment of `cpu variant by` says what it gives. Eleven section titles added where one title covered other subjects (fields, tensor helpers, Hadamard, agents, function values, calls and expressions, statements, parallel evaluation, nested patterns, clauses, unit functions). | none |

## What the compiler now refuses that it accepted

- A8: nothing new. The same programs fail, with another message.
- A9: a call of a processor operation from group code whose arguments are not the parameters:
  another number of them, a group of another element or size, a table of another kind, a group
  where a number is declared. Also a row counter of a `by n` loop passed where an Int is declared:
  before, the operation got 0 (`cpu arg text` writes `i64 0` for it), so that program was wrong.
- A10: `ridgunc build --so` of a source that `ridgunc build` refuses for its `arch ::` or
  `idem ::` declarations.
- A1: no valid program, if the compiler records every name it later asks for. See the first
  point below.

## Not sure

1. **A1 is the change with risk.** There are 25 calls of `env str off`, 50 of `env var slot`
   and 4 of `env field idx`. I read them: the pool takes every `EVar`, `ECall` name, text,
   real, constructor, subscript and mask of the functions it is given, and the extra texts
   (`no match msgs`, `field alt strs`, the field names); most slot reads are behind
   `lookup local bound_locals`. I could not run anything. If one path asks for a name it did
   not record and the wrong value was never used at run time, a program that built will now
   stop with the internal error. The message names the kind and the name, so the first build
   of the compiler and the suites will show it at once.
2. A2 expected output (`none yet`, `15`): the same program with a chain of 10 prints
   `none yet`, `11` on the installed compiler, so I am confident. It depends on a 300 ms sleep
   being longer than the time from `send` to `try receive`.
3. A12 spawn arm: not run. It is the two-parameter arm with more slots, behind `NMatchTuple`.
   A tuple of another size falls to the end as before (gives `()`). Expected `6`, `10`.
4. A11: a name is left alone in the whole clause when the clause binds it anywhere. A clause
   that calls the user's function `stop` and also binds a local `stop` reads the builtin for
   the call. Before the fix that clause was wrong the other way round.
5. A9 test: the error text is the one `cpu bad` records; I expect the build to print it inside
   `[...]` as the other processor-operation errors. If the type check learns the size of
   `group pick` one day, its own message will come first.
6. `tests/toolchain/so_refuses_arch_and_idem_errors.sh` is not called by any runner that I
   found. On the installed compiler it prints only `PLAIN_OK` (the fault); it must print
   `IDEM_OK`, `ARCH_OK`, `PLAIN_OK`.
7. The header still has `@implements FR-VM-001` and `FR-VM-002`. If those requirements are the
   bytecode machine, the two lines should go; I did not check the requirements.
8. Seen and not touched (not in my items): `adder 5 10` (a direct call with one argument too
   many of a function that gives a function) prints the closure `(__rg_lambda_0, [5])`;
   `t[0] = 5` with an unknown `t` passes the type check.
9. `docs/compiler/compiler.md` still describes the deleted functions and the old signatures of
   `shadow name`, `shadow expr`, `env var slot idx`, `cpu call`.
10. Another agent changed `cpu units errors` to take `fns ops gen` while I worked; my call in
    `build native so after check` uses that form.
