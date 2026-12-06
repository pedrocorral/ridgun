---
id: FR-COMP-038
title: "Each operator has one meaning: `=` binds, `->` flows, `=>` gives; a value flows into pattern arms"
status: approved
priority: must
created: 2026-12-05
updated: 2026-12-06
depends_on: [FR-COMP-003, FR-COMP-014, FR-COMP-017]
related: [ADR-0025, FR-COMP-024]
verified_by: [TS-COMP-038]
---
# FR-COMP-038 — Each operator has one meaning; a value flows into pattern arms

## The three operators
| Operator | Meaning | Where |
|---|---|---|
| `=` | binds | `x = 5`, `mut x = 5`, the body of a clause |
| `->` | the value on the left flows into what is on the right | a pipeline step, `-> name`, `-> ()`, pattern arms |
| `=>` | gives | a signature, a lambda, a guard, a pattern arm |

## Guards
```ridgun
fn :: classify Int => Bool
      classify x =
        | x < 10    => True
        | x > 100   => False
        | otherwise => True
```
1. A guard is `| condition => result`. The last one is `| otherwise => result`.
2. The result may be a block on the next lines, or more guards (a nested decision). `|.` closes a nested block, as before (FR-COMP-003).
3. A binding takes guards the same way: `x =` and the guards below.
4. `| condition = result` does not compile. The message says to write `=>`.
5. A guard block covers every case: it ends with `| otherwise => result`. A block that can fall through to the next clause does not compile; the message says to end it with `otherwise`, or to put the condition on an arm with `and`.
6. A condition is never written in a clause head (`f p and c = e`). ADR-0025 gives the three reasons: it collides with mixfix operators, which use `and` in their names; it keeps the fragmentation; the logic stays hidden in the order of the clauses.
7. A guard block whose only line is `| otherwise => e`, and arms whose only arm is `| otherwise => e`, always give `e`: the choice says nothing. `--strict` (and `stable check`) refuses both and asks for `e` alone; a plain build takes them (the owner, 2026-12-05).

## Pattern arms
```ridgun
fn :: describe (Maybe Int) => Int
      describe m =  m ->
        | Nothing   => -1
        | Some 10   => 0
        | Some n    => n
        | otherwise => 1
```
1. A line that ends with `e ->` is followed by arms: `| pattern => result`.
2. A pattern is any pattern of a clause. One pattern per line needs no parentheses: a constructor with arguments, `Some n`, and a list with a head, `x:rest`. Parentheses are also accepted: `(Some n)`, `(x:rest)`.
3. `otherwise` matches every value. `| _ =>` does not compile: the arm for every remaining value is written `| otherwise =>`. `_` inside a pattern (`(_:ts)`, `Some _`) stays.
4. The names in the pattern are bound in its result.
5. The arms are tried in order. The first that matches gives the value.
6. If no arm matches, the program stops with the error of a call that no clause matches (FR-COMP-017).
7. A result may be a block on the next lines, or guards.
8. The arms are an expression: the body of a clause, the value of a binding, or a statement inside a block (for example inside `main`).
9. Arms on several values take a tuple written in place: `(a, b) ->` then `| (p, q) => result`. When every arm is a tuple pattern of that width, or `otherwise`, no tuple is made: the arms are a function of the elements, one clause per arm. This is the form of a choice that used to need clauses that fall to the next one. When the elements are the parameters of the clause, the arms are clauses of the function itself (point 12).
10. **Indentation.** The arms are written two columns deeper than the line that ends with `e ->`: under the head when the clause is `f x =  e ->`, and two columns in from a line of the body such as `lookup k ->`. `stable format` writes them so, and never takes a line that holds `->` for a clause of the function, even when it starts with the first word of its name (`get value k ->` in `get int`; libs, 2026-12-05).
11. **`otherwise` ends the arms (from 1.1.3).** `| otherwise => result` takes every value left, so no arm can follow it: the arms end at that line, as if `|.` were written after it, and the next `|` line belongs to the block around them. A guard block ends the same way at its `otherwise` (Guards 5). So nested levels need no closing mark:
    ```ridgun
    kind m k =  m ->
      | Some n =>
        k ->
        | 0 => "zero {n}"
        | otherwise => "some {n}"
      | Nothing => "none"
    ```
    Up to 1.1.2 the inner arms took `| Nothing => "none"` as one more arm, never reached, and `kind Nothing 0` stopped with the no-match error. A `|.` written after a one-line `otherwise` is accepted and changes nothing; `stable format` removes it. `|.` stays for the blocks that nothing else ends: arms that cover every case without `otherwise` (`| Nothing => …` and `| Some n => …`), and an `otherwise` whose result is a block of several lines, when more lines of the block around follow. A `|` line written after an `otherwise` at the same level belongs to no block and does not compile; the message says that a guard or an arm after `otherwise` is never reached.
12. **Arms on the parameters are the clauses of the function (from 1.1.5).** A clause whose whole body is arms on a tuple of its own parameters is the function written with clauses: each arm puts its pattern where the parameter was.
    ```ridgun
    walk n acc k =  (n, acc, k) ->          walk 0 a _ =  a
      | (0, a, _) => a                      walk m a j =
      | (m, a, j) and j > 3 => …              | j > 3 => …
      | (m, a, j) => …                        | otherwise => …
    ```
    The arms are those clauses only when nothing can change:
    1. every element of the tuple is a parameter of the clause, each once (any order); every parameter of the clause is a name or `_`, and the clause has no guards;
    2. the last arm takes every value (names and `_` only, no condition), so the error of arms that match nothing never becomes another error;
    3. an arm that uses a parameter by its name keeps it where the parameter was: the pattern there is that name, or `_` (the clause then writes the parameter's name);
    4. no name is bound twice in one clause.

    Three tools use one rule (`src/main/ridgun/lib/armclauses.ridgun`), read from a description of the arms that each tool builds from what it reads:
    - **The compiler** lowers such arms as clauses of the function, so the function is one loop and not two functions that call each other. Arms that can be written by hand (below) are lowered as exactly the clauses a person writes, with guards; other arms that pass 1–4 are one clause each, where a false condition goes to the next clause, as arms do. 50 000 000 calls: 1.95 s as clauses against 1.95 s as arms on x86-64 (3.35 s with 1.1.4), 184 ms against 169 ms with LLVM (300 ms with 1.1.4).
    - **`--strict`** (and `stable check`) refuses arms that can be written as clauses by hand: the message says to write them as clauses and that `stable format` does it. Written by hand, a condition must be followed by an arm of the same pattern, the last of them without condition: those arms become one clause whose guards end with `| otherwise =>`, since guards cannot fall to the next clause (Guards 5). Arms such as `| (0, j) and j > 0 => "yes"` then `| otherwise => "no"` stay arms: as clauses they would need the result of `otherwise` twice.
    - **`stable format`** writes them as those clauses (FR-TOOL-001): a constructor in parentheses, a result below its arm moved with its lines, comments kept. It reads the names an arm uses as every word of its condition and result, texts included: more names than are used only leaves the arms as they are.

## A condition on an arm
```ridgun
fn :: size of (Maybe Int) => String
      size of m =  m ->
        | Some x and x < 10 => "small"
        | Some (x:xs) and x > 5 => "starts high"
        | Some _ => "big"
        | Nothing => "none"
```
1. `| pattern and condition => result`: the arm is taken when the pattern matches and the condition is true. The names of the pattern can be used in the condition.
2. When the condition is false, the next arm is tried.
3. A pattern that matches is itself a truth: it matches or it does not. The arm is the two truths joined by `and`, with the meaning `and` already has: both must hold, the left one first. The match comes first and binds the names, then the condition uses them. A pattern has no `and`, so the first `and` after the pattern starts the condition.
4. A constructor whose argument is a list pattern takes parentheses: `Some (x:xs)`.
5. Guards under an arm cover every case too: they end with `| otherwise => result`. To choose an arm by a condition, write it on the arm with `and`.

## Arms as a function
```ridgun
        m -> (| Nothing => 0
              | Some n  => n) -> multiply 10 times
        xs map (| Nothing => 0 | Some n => n)
```
1. Arms in parentheses, `(| pattern => result …)`, are a function of one argument.
2. They can be a step of a pipeline, or be given where a function is expected (`map`, `filter`, `fold`, a parameter).
3. They can be on one line or on several.
4. They capture the names they use, like a lambda. A captured name keeps its type inside them: a parameter `[Int]` is a list of Int, two captured Reals add to a Real. The same holds for a lambda.

## Maybe
1. The built-in optional type is `Maybe T`, with `Nothing` and `Some x`.
2. `Option` and `None` do not compile. The message says to write `Maybe` and `Nothing`.
3. `echo` prints `Nothing` and `(Some x)`.

## Why
- Before, `=` both bound a name and gave the result of a guard. `->` and `=>` already had one meaning each. Now each of the three has one.
- Choosing between values needed a function with clauses. A value can now flow into arms where it is used, also inside `main`, and arms can be given as a function.
- `Maybe`, `Nothing` and `Some` are plain English words. `Some` and `Nothing` are opposites.
- Arms on the parameters are clauses (Arms 12, the owner, 2026-12-06): models and people wrote `f a b = (a, b) ->` where clauses say the same with less, and the compiler made them a second function that the loop went through at every call. One rule decides for the compiler, `--strict` and `stable format`, so the three never disagree about what can change; `stable format` fixes what `--strict` refuses, which leaves less room for a wrong form. The rule reads a description of the arms and not the tree of the parser, because `stable format` reads text and has no parser. Not chosen: inlining any lifted function called once (wider, and it would not tell `--strict` and `stable format` anything); turning every tail call between two functions into one loop (a change of every back end, and the arms would still be written twice as long as clauses); loosening the bound of AC 14 to fit the cost.
- `otherwise` ends its level (Arms 11, the owner, 2026-12-05): since 1.1.1 every guard block ends with `otherwise`, so the line that ends a block is always written, and a closing mark after it says nothing. Guards already stopped at `otherwise`; arms went on reading `|` lines, which joined an outer arm to the inner arms (a bug that could only show at run time). Not chosen: removing `|.`, because arms that cover every case have no `otherwise`, and nothing else marks their end. `||.` is not part of this change (to be discussed).

## Acceptance criteria
1. Guards with `=>` give the same results as the old guards, nested and in bindings.
2. A guard written with `=` does not compile, and the message names `=>`.
3. `m ->` with arms chooses by pattern, binds names, and accepts `Some n` and `(Some n)`.
4. `otherwise` matches anything; the first arm that matches wins.
5. No arm matches: the program stops with the no-match error.
6. Arms as a statement inside `main` run different blocks.
7. Arms in parentheses work as a pipeline step, and as the function of `map`.
8. Arms in parentheses capture a local name.
9. `Maybe`, `Nothing` and `Some` work in signatures, patterns, tensors and `echo`.
10. `Option` and `None` do not compile, and the message names `Maybe` and `Nothing`.
11. The compiler builds itself with the new forms (a fixed point), and the three back ends give the same output for the new cases.
12. `| Some x and x < 10 =>` is taken only when x < 10; otherwise the next arm is tried; the names of the pattern are seen in the condition.
13. A guard block without `| otherwise =>`, after `=` or under an arm, does not compile; nor does `| _ =>`. The messages name `otherwise` and `and`.
14. Arms on a tuple of the parameters, every arm a tuple pattern or `otherwise`, make no tuple and are lowered as clauses: 50 000 000 calls of a loop written that way take no more than the time of the same loop written with clauses and a tenth (up to 1.1.4: no more than twice; it took 1.5 to 1.65 times and failed on a busy machine).
15. Inner arms or guards that end with `| otherwise =>` are followed by an arm or a guard of the outer level, with no `|.`: the outer arm is taken (`kind Nothing 0` gives `none`). A `|.` after the inner `otherwise` gives the same result; an arm or a guard after `otherwise` at the same level does not compile and the message names `otherwise`. `stable format` removes the `|.` after a one-line `otherwise` and keeps the others.
16. Arms on the parameters give the same values whether the compiler lowers them as clauses or keeps them as arms, for every shape of point 12 (a literal, a constructor, names, a `_` whose parameter the result uses, conditions closed by an arm of the same pattern, a condition followed by `otherwise`, a parameter left out of the tuple, the parameters in another order, an earlier clause), and arms that fail 1–4 keep their values. `--strict` refuses arms that can be written as clauses, with a message that names the function and `stable format`, and takes the others. `stable format` writes the first as clauses and leaves the others; a second run changes nothing, and the program gives the same output before and after.

## Not included
- A check at build time that the arms cover every case.
