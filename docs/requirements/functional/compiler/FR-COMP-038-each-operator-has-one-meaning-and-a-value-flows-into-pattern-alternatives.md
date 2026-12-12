---
id: FR-COMP-038
title: "Each operator has one meaning: `=` binds, `->` flows, `=>` gives; a value flows into pattern alternatives"
status: approved
priority: must
created: 2026-12-05
updated: 2026-12-12
depends_on: [FR-COMP-003, FR-COMP-014, FR-COMP-017]
related: [ADR-0025, FR-COMP-024, FR-COMP-041]
verified_by: [TS-COMP-038]
---
# FR-COMP-038 — Each operator has one meaning; a value flows into pattern alternatives

## The three operators
| Operator | Meaning | Where |
|---|---|---|
| `=` | binds | `x = 5`, `mut x = 5`, the body of a clause |
| `->` | the value on the left flows into what is on the right | a pipeline step, `-> name`, `-> ()`, pattern alternatives |
| `=>` | gives | a signature, a lambda, a guard, a pattern alternative |

## Guards
```ridgun
fn :: classify Int => Bool
      classify x =
        | x < 10    => True
        | x > 100   => False
        | otherwise => True
```
1. A guard is `| condition => result`. The last one is `| otherwise => result`.
2. The result may be a block on the next lines, or more guards (a nested decision). The column of the lines ends a nested block (FR-COMP-041, from 1.1.11; up to 1.1.10 `|.` closed it).
3. A binding takes guards the same way: `x =` and the guards below.
4. `| condition = result` does not compile. The message says to write `=>`.
5. A guard block covers every case: it ends with `| otherwise => result`. A block that can fall through to the next clause does not compile; the message says to end it with `otherwise`, or to put the condition on an alternative with `and`.
6. A condition is never written in a clause head (`f p and c = e`). ADR-0025 gives the three reasons: it collides with mixfix operators, which use `and` in their names; it keeps the fragmentation; the logic stays hidden in the order of the clauses.
7. A guard block whose only line is `| otherwise => e`, and alternatives whose only alternative is `| otherwise => e`, always give `e`: the choice says nothing. `--strict` (and `stable check`) refuses both and asks for `e` alone; a plain build takes them (the owner, 2026-12-05).

## Pattern alternatives
```ridgun
fn :: describe (Maybe Int) => Int
      describe m =  m ->
        | Nothing   => -1
        | Some 10   => 0
        | Some n    => n
        | otherwise => 1
```
1. A line that ends with `e ->` is followed by alternatives: `| pattern => result`.
2. A pattern is any pattern of a clause. One pattern per line needs no parentheses: a constructor with arguments, `Some n`, and a list with a head, `x:rest`. Parentheses are also accepted: `(Some n)`, `(x:rest)`.
3. `otherwise` matches every value. `| _ =>` does not compile: the alternative for every remaining value is written `| otherwise =>`. `_` inside a pattern (`(_:ts)`, `Some _`) stays.
4. The names in the pattern are bound in its result.
5. The alternatives are tried in order. The first that matches gives the value.
6. If no alternative matches, the program stops with the error of a call that no clause matches (FR-COMP-017).
7. A result may be a block on the next lines, or guards.
8. The alternatives are an expression: the body of a clause, the value of a binding, or a statement inside a block (for example inside `main`).
9. Alternatives on several values take a tuple written in place: `(a, b) ->` then `| (p, q) => result`. When every alternative is a tuple pattern of that width, or `otherwise`, no tuple is made: the alternatives are a function of the elements, one clause per alternative. This is the form of a choice that used to need clauses that fall to the next one. When the elements are the parameters of the clause, the alternatives are clauses of the function itself (point 12).
10. **Indentation.** The alternatives are written two columns deeper than the line that ends with `e ->`: under the head when the clause is `f x =  e ->`, and two columns in from a line of the body such as `lookup k ->`. `stable format` writes them so, and never takes a line that holds `->` for a clause of the function, even when it starts with the first word of its name (`get value k ->` in `get int`; libs, 2026-12-05).
11. **`otherwise` ends the alternatives (from 1.1.3).** `| otherwise => result` takes every value left, so no alternative can follow it: the alternatives end at that line, as if `|.` were written after it, and the next `|` line belongs to the block around them. A guard block ends the same way at its `otherwise` (Guards 5). So nested levels need no closing mark:
    ```ridgun
    kind m k =  m ->
      | Some n =>
        k ->
        | 0 => "zero {n}"
        | otherwise => "some {n}"
      | Nothing => "none"
    ```
    Up to 1.1.2 the inner alternatives took `| Nothing => "none"` as one more alternative, never reached, and `kind Nothing 0` stopped with the no-match error. Up to 1.1.10 `|.` closed the blocks that nothing else ended (alternatives that cover every case without `otherwise`, and an `otherwise` whose result is a block of several lines); from 1.1.11 the column of the next line ends every block (FR-COMP-041) and `|.` is not part of the language. A `|` line written after an `otherwise` at the same level belongs to no block and does not compile; the message says that a guard or an alternative after `otherwise` is never reached.
12. **Alternatives on the parameters are the clauses of the function (from 1.1.5).** A clause whose whole body is alternatives on a tuple of its own parameters is the function written with clauses: each alternative puts its pattern where the parameter was.
    ```ridgun
    walk n acc k =  (n, acc, k) ->          walk 0 a _ =  a
      | (0, a, _) => a                      walk m a j =
      | (m, a, j) and j > 3 => …              | j > 3 => …
      | (m, a, j) => …                        | otherwise => …
    ```
    The alternatives are those clauses only when nothing can change:
    1. every element of the tuple is a parameter of the clause, each once (any order); every parameter of the clause is a name or `_`, and the clause has no guards;
    2. the last alternative takes every value (names and `_` only, no condition), so the clauses are those a person writes. Up to 1.1.55 this also kept the error of alternatives that match nothing from becoming another error; since 1.1.56 alternatives that leave a value do not build (ADR-0040);
    3. an alternative that uses a parameter by its name keeps it where the parameter was: the pattern there is that name, or `_` (the clause then writes the parameter's name);
    4. no name is bound twice in one clause.

    Three tools use one rule (`src/main/ridgun/lib/front/meaning/alternatives.ridgun`), read from a description of the alternatives that each tool builds from what it reads:
    - **The compiler** lowers such alternatives as clauses of the function, so the function is one loop and not two functions that call each other. Alternatives that can be written by hand (below) are lowered as exactly the clauses a person writes, with guards; other alternatives that pass 1–4 are one clause each, where a false condition goes to the next clause, as alternatives do. 50 000 000 calls: 1.95 s as clauses against 1.95 s as alternatives on x86-64 (3.35 s with 1.1.4), 184 ms against 169 ms with LLVM (300 ms with 1.1.4).
    - **`--strict`** (and `stable check`) refuses alternatives that can be written as clauses by hand: the message says to write them as clauses and that `stable format` does it. Written by hand, a condition must be followed by an alternative of the same pattern, the last of them without condition: those alternatives become one clause whose guards end with `| otherwise =>`, since guards cannot fall to the next clause (Guards 5). Alternatives such as `| (0, j) and j > 0 => "yes"` then `| otherwise => "no"` stay alternatives: as clauses they would need the result of `otherwise` twice.
    - **`stable format`** writes them as those clauses (FR-TOOL-001): a constructor in parentheses, a result below its alternative moved with its lines, comments kept. It reads the names an alternative uses as every word of its condition and result, texts included: more names than are used only leaves the alternatives as they are.
13. **An alternative that takes every value ends the alternatives too (from 1.1.9).** A pattern that is a name, `| hit => hit`, or a tuple of names and `_`, `| (a, _) => a`, with no condition, matches every value, as `otherwise` does: no alternative after it can be reached, so the alternatives end there and the next `|` line belongs to the block around them. Such an alternative is the only way to end the alternatives and keep the value: `otherwise` binds no name.
    ```ridgun
    find k xs =  (look k xs) ->
      | Some v =>
        v ->
        | 0 => 100
        | hit => hit
      | Nothing => -1
    ```
    Up to 1.1.8 the inner alternatives took `| Nothing => -1` as one more alternative, never reached, and `find 9 [1]` stopped with the no-match error; the compiler's own parser needed a `|.` after such a line (1.1.8). A name with a condition (`| k and k > 0 =>`), a constructor (`| Nothing =>`), a literal or a list pattern does not end the alternatives. From 1.1.11 the column of the next line ends every level (FR-COMP-041), so this point only says that nothing after such an alternative is reached. A `|` line after it at the same level belongs to no block and does not compile, with the message of point 11.

## A condition on an alternative
```ridgun
fn :: size of (Maybe Int) => String
      size of m =  m ->
        | Some x and x < 10 => "small"
        | Some (x:xs) and x > 5 => "starts high"
        | Some _ => "big"
        | Nothing => "none"
```
1. `| pattern and condition => result`: the alternative is taken when the pattern matches and the condition is true. The names of the pattern can be used in the condition.
2. When the condition is false, the next alternative is tried.
3. A pattern that matches is itself a truth: it matches or it does not. The alternative is the two truths joined by `and`, with the meaning `and` already has: both must hold, the left one first. The match comes first and binds the names, then the condition uses them. A pattern has no `and`, so the first `and` after the pattern starts the condition.
4. A constructor whose argument is a list pattern takes parentheses: `Some (x:xs)`.
5. Guards under an alternative cover every case too: they end with `| otherwise => result`. To choose an alternative by a condition, write it on the alternative with `and`.

## Alternatives as a function
```ridgun
        m -> (| Nothing => 0
              | Some n  => n) -> multiply 10 times
        xs map (| Nothing => 0 | Some n => n)
```
1. Alternatives in parentheses, `(| pattern => result …)`, are a function of one argument.
2. They can be a step of a pipeline, or be given where a function is expected (`map`, `filter`, `fold`, a parameter).
3. They can be on one line or on several.
4. They capture the names they use, like a lambda. A captured name keeps its type inside them: a parameter `[Int]` is a list of Int, two captured Reals add to a Real. The same holds for a lambda.
5. Their value has the type of their results, and every alternative gives the same type. `a = x -> | True => "p" | False => "q"` makes `a` a String where it is used (`a + c` joins two texts); alternatives that give a text and a number do not build. Up to 1.1.20 alternatives of more than one alternative gave a value with no type: `a + c` on two of them was taken as Int, and `a * 3` on a text built (RG-123).

## When to write alternatives
1. Write alternatives nested inside a function or an operator where they make it say more: one function that chooses in place, instead of many small functions that each choose once.
2. Do not write them by habit. Decide case by case.
3. Join several functions into one when they belong together and the result reads as one idea.
4. Do not force it: a function made very long by joining is worse than two clear ones.
5. When the alternatives take the parameters as they are, write clauses (Alternatives 12).
6. This is a rule of style. No tool checks it, because only reading the case decides it.

## Maybe
1. The built-in optional type is `Maybe T`, with `Nothing` and `Some x`.
2. `Option` and `None` do not compile. The message says to write `Maybe` and `Nothing`.
3. `echo` prints `Nothing` and `(Some x)`.

## Why
- Before, `=` both bound a name and gave the result of a guard. `->` and `=>` already had one meaning each. Now each of the three has one.
- Choosing between values needed a function with clauses. A value can now flow into alternatives where it is used, also inside `main`, and alternatives can be given as a function.
- `Maybe`, `Nothing` and `Some` are plain English words. `Some` and `Nothing` are opposites.
- Alternatives on the parameters are clauses (Alternatives 12, the owner, 2026-12-06): models and people wrote `f a b = (a, b) ->` where clauses say the same with less, and the compiler made them a second function that the loop went through at every call. One rule decides for the compiler, `--strict` and `stable format`, so the three never disagree about what can change; `stable format` fixes what `--strict` refuses, which leaves less room for a wrong form. The rule reads a description of the alternatives and not the tree of the parser, because `stable format` reads text and has no parser. Not chosen: inlining any lifted function called once (wider, and it would not tell `--strict` and `stable format` anything); turning every tail call between two functions into one loop (a change of every back end, and the alternatives would still be written twice as long as clauses); loosening the bound of AC 14 to fit the cost.
- An alternative that takes every value ends its level (Alternatives 13, the owner, 2026-12-06): it matches what `otherwise` matches, so the same reason holds, and it is the only form that ends the level and keeps the value. The parser of 1.1.8 needed a `|.` after `| hit => hit` before the outer alternatives, found when the compiler stopped on its own sources. The parser decides from the pattern it has read, not from columns (the tokens carry none). Not chosen: leaving it to `stable format` (the compiler would still read the outer alternative as an inner one, which shows only at run time); deciding by indentation (the tokens carry no columns, and the rest of the language does not read them); refusing a name as the last alternative (it is the only way to keep the value). `stable format` reads one line and cannot tell `| hit => hit` from a guard whose condition is a name (`| done => x`); it drops a `|.` after either, which is right because a guard block always ends with `otherwise`, and it keeps the column of the next line when its author wrote it further left.
- `otherwise` ends its level (Alternatives 11, the owner, 2026-12-05): since 1.1.1 every guard block ends with `otherwise`, so the line that ends a block is always written, and a closing mark after it says nothing. Guards already stopped at `otherwise`; alternatives went on reading `|` lines, which joined an outer alternative to the inner alternatives (a bug that could only show at run time). Not chosen: removing `|.`, because alternatives that cover every case have no `otherwise`, and nothing else marks their end. `||.` is not part of this change (to be discussed).
- When to write alternatives (the owner, 2026-12-06): alternatives nested in a function make it more expressive and avoid splitting a program into hundreds of small functions; used everywhere, they make functions too long. Not chosen: a check in `--strict` or `stable format`, because the right size of a function depends on what it says, and a count of lines or alternatives would refuse good code and accept bad code.

## Acceptance criteria
1. Guards with `=>` give the same results as the old guards, nested and in bindings.
2. A guard written with `=` does not compile, and the message names `=>`.
3. `m ->` with alternatives chooses by pattern, binds names, and accepts `Some n` and `(Some n)`.
4. `otherwise` matches anything; the first alternative that matches wins.
5. No alternative matches: the program stops with the no-match error.
6. Alternatives as a statement inside `main` run different blocks.
7. Alternatives in parentheses work as a pipeline step, and as the function of `map`.
8. Alternatives in parentheses capture a local name.
9. `Maybe`, `Nothing` and `Some` work in signatures, patterns, tensors and `echo`.
10. `Option` and `None` do not compile, and the message names `Maybe` and `Nothing`.
11. The compiler builds itself with the new forms (a fixed point), and the three back ends give the same output for the new cases.
12. `| Some x and x < 10 =>` is taken only when x < 10; otherwise the next alternative is tried; the names of the pattern are seen in the condition.
13. A guard block without `| otherwise =>`, after `=` or under an alternative, does not compile; nor does `| _ =>`. The messages name `otherwise` and `and`.
14. Alternatives on a tuple of the parameters, every alternative a tuple pattern or `otherwise`, make no tuple and are lowered as clauses: 50 000 000 calls of a loop written that way take no more than the time of the same loop written with clauses and a tenth (up to 1.1.4: no more than twice; it took 1.5 to 1.65 times and failed on a busy machine).
15. Inner alternatives or guards that end with `| otherwise =>` are followed by an alternative or a guard of the outer level: the outer alternative is taken (`kind Nothing 0` gives `none`). An alternative or a guard after `otherwise` at the same level does not compile and the message names `otherwise`. From 1.1.11 `stable format` removes every `|.` (FR-COMP-041).
16. Alternatives on the parameters give the same values whether the compiler lowers them as clauses or keeps them as alternatives, for every shape of point 12 (a literal, a constructor, names, a `_` whose parameter the result uses, conditions closed by an alternative of the same pattern, a condition followed by `otherwise`, a parameter left out of the tuple, the parameters in another order, an earlier clause), and alternatives that fail 1–4 keep their values. `--strict` refuses alternatives that can be written as clauses, with a message that names the function and `stable format`, and takes the others. `stable format` writes the first as clauses and leaves the others; a second run changes nothing, and the program gives the same output before and after.
17. Code rewritten by the rule of style keeps its behaviour: the type checker of 1.1.7, whose helpers that only passed a result on were joined with alternatives and `a, b = e`, gives the messages of 1.1.6 for a type variable bound to two types, a tensor dimension bound to two sizes, a name bound twice without `mut`, a guard condition that is not a Bool, a clause with too many patterns and an unknown constructor, also inside the block of an alternative; it types what 1.1.6 typed (a function given as a parameter, generic calls, constructors, fields, agent steps that are lambdas); and its phase "typecheck and analysis" keeps the bound of time and memory of twice the program. The same holds for the lookups of the parser that find the module of a name, the reading of clause heads and alternatives by `stable format`, and the scan of the references of the LLVM text, joined in 1.1.8: a name of the module itself wins over an imported one, a directly imported one over one offered by `export`, names reach through two exports, a constructor or a field of a module not imported does not build, names written with their module or its alias resolve, `stable format` writes what 1.1.7 wrote, and the phase "parse" of names offered by `export` keeps the bound of twice the program.
18. Inner alternatives that end with an alternative that takes every value (`| hit => hit`, `| (a, b) => a + b`) are followed by an alternative of the outer level with no `|.`: the outer alternative is taken (`find 9 [1]` gives `-1`, which 1.1.8 refused at run time). A name with a condition and a constructor do not end the alternatives. A `|` line after an alternative that takes every value, at the same level, does not compile and the message names it. `stable format` removes the `|.` after a one-line alternative that takes every value, keeps the column of the next line, and a second run changes nothing. The compiler reaches its fixed point; its own `|.` after `| hit => hit` stayed in 1.1.9, because 1.1.8 built it and needed the mark, and is gone from 1.1.10, built by 1.1.9.
19. The value of alternatives of several alternatives has the type of their results (Alternatives as a function 5, RG-123): two names given by text alternatives join with `+` as texts; with `and` conditions, Reals add to a Real and lists join with `::`; the value of text alternatives multiplied by a number, and alternatives that give a text and a number, do not build. The compiler and `stable` pass their check with the rule.

## Not included
- A check at build time that the alternatives cover every case: decided on 2026-12-12 by ADR-0040 and required by FR-COMP-046 (the clauses of a function and the alternatives on a value cover every value; `otherwise` is not forced where the constructors already cover every value). Built in 1.1.56.
