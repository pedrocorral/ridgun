---
id: FR-COMP-038
title: "Each operator has one meaning: `=` binds, `->` flows, `=>` gives; a value flows into pattern alternatives"
status: implemented
priority: must
created: 2026-12-05
updated: 2026-12-29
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
2. The result may be a block on the next lines, or more guards (a nested decision). The column of
   the lines ends a nested block (FR-COMP-041).
3. A binding takes guards the same way: `x =` and the guards below.
4. `| condition = result` does not compile. The message says to write `=>`.
5. A guard block covers every case: it ends with `| otherwise => result`. A block that can fall
   through to the next clause does not compile. The message says to end it with `otherwise`, or to
   put the condition on an alternative with `and`.
6. A condition is never written in a clause head (`f p and c = e`). ADR-0025 gives the three
   reasons: it collides with mixfix operators, which use `and` in their names; it keeps the
   fragmentation; the logic stays hidden in the order of the clauses.
7. A guard block whose only line is `| otherwise => e`, and alternatives whose only alternative is
   `| otherwise => e`, always give `e`: the choice says nothing. `--strict` (and `stable check`)
   refuses both and asks for `e` alone. A plain build takes them.

## Pattern alternatives
```ridgun
fn :: describe (Maybe Int) => Int
      describe m =  m ->
        | Nothing   => -1
        | Some 10   => 0
        | Some n    => n
```
1. A line that ends with `e ->` is followed by alternatives: `| pattern => result`.
2. A pattern is any pattern of a clause. One per line needs no parentheses: a constructor with
   arguments, `Some n`, a list with a head, `x:rest`. Both take them too: `(Some n)`, `(x:rest)`.
3. `otherwise` matches every value. `| _ =>` does not compile: the alternative for every remaining
   value is written `| otherwise =>`. `_` inside a pattern (`(_:ts)`, `Some _`) stays.
4. The names in the pattern are bound in its result.
5. The alternatives are tried in order. The first that matches gives the value.
6. Alternatives that leave a value do not build (FR-COMP-046 points 3 and 4, ADR-0040).
7. A result may be a block on the next lines, or guards.
8. The alternatives are an expression: the body of a clause, the value of a binding, or a statement
   inside a block (for example inside `main`).
9. Alternatives on several values take a tuple written in place: `(a, b) ->` then
   `| (p, q) => result`. When every alternative is a tuple pattern of that width, or `otherwise`, no
   tuple is made: the alternatives are a function of the elements, one clause per alternative. This
   is the form for a choice that once needed clauses that fall to the next one. When the elements
   are the parameters of the clause, the alternatives are clauses of the function itself (point 12).
10. **Indentation.** The alternatives stand two columns deeper than the line that ends with `e ->`:
    under the head of `f x =  e ->`, and two columns in from a body line such as `lookup k ->`.
    `stable format` writes them so, and never takes a line with `->` for a clause of the function,
    even one that starts with the first word of its name (`get value k ->` in `get int`).
11. **`otherwise` ends the alternatives.** `| otherwise => result` takes every value left, so no
    alternative can follow it: the alternatives end at that line, and the next `|` line belongs to
    the block around them. Guards end the same way (Guards 5). Nested levels need no closing mark:
    ```ridgun
    kind m k =  m ->
      | Some n =>
        k ->
          | 0 => "zero {n}"
          | otherwise => "some {n}"
      | Nothing => "none"
    ```
    `kind Nothing 0` gives `none`. The column of the next line ends every block; there is no `|.`
    (FR-COMP-041). A `|` line after `otherwise` at the same level belongs to no block and does not
    compile; the message says that a guard or an alternative after `otherwise` is never reached.
12. **Alternatives on the parameters are the clauses of the function.** A clause whose whole body is
    alternatives on a tuple of its own parameters is the function written with clauses: each
    alternative puts its pattern where the parameter was.
    ```ridgun
    walk n acc k =  (n, acc, k) ->          walk 0 a _ =  a
      | (0, a, _) => a                      walk m a j =
      | (m, a, j) and j > 3 => …              | j > 3 => …
      | (m, a, j) => …                        | otherwise => …
    ```
    The alternatives are those clauses only when nothing can change:
    1. every element of the tuple is a parameter of the clause, each once (any order); every
       parameter of the clause is a name or `_`, and the clause has no guards;
    2. the last alternative takes every value (names and `_` only, no condition), so the clauses are
       those a person writes (alternatives that leave a value do not build, ADR-0040);
    3. an alternative that uses a parameter by its name keeps it where the parameter was: the
       pattern there is that name, or `_` (the clause then writes the parameter's name);
    4. no name is bound twice in one clause.

    Three tools follow this one rule, each from what it reads of the alternatives:
    - **The compiler** builds such alternatives as clauses of the function, so the function is one
      loop and not two functions that call each other (AC 14). Alternatives that can be written by
      hand (below) become exactly the clauses a person writes, with guards. Others that pass 1–4 are
      one clause each, where a false condition goes to the next clause, as alternatives do.
    - **`--strict`** (and `stable check`) refuses alternatives that can be written as clauses by
      hand. The message says to write them as clauses and that `stable format` does it. Written by
      hand, a condition must be followed by an alternative of the same pattern, the last of them
      without condition. Those alternatives become one clause whose guards end with
      `| otherwise =>`, since guards cannot fall to the next clause (Guards 5). Alternatives such as
      `| (0, j) and j > 0 => "yes"` then `| otherwise => "no"` stay alternatives: as clauses they
      would need the result of `otherwise` twice.
    - **`stable format`** writes them as those clauses (FR-TOOL-001): a constructor in parentheses,
      a result below its alternative moved with its lines, comments kept. It reads the names an
      alternative uses as every word of its condition and result, texts included. More names than
      are used only leaves the alternatives as they are.
13. **An alternative that takes every value ends the alternatives too.** A pattern that is a name,
    `| hit => hit`, or a tuple of names and `_`, `| (a, _) => a`, with no condition, matches every
    value, as `otherwise` does. No alternative after it can be reached, so the alternatives end
    there and the next `|` line belongs to the block around them. Such an alternative is the only
    way to end the alternatives and keep the value: `otherwise` binds no name.
    ```ridgun
    find k xs =  (look k xs) ->
      | Some v =>
        v ->
          | 0 => 100
          | hit => hit
      | Nothing => -1
    ```
    `find 9 [1]` gives `-1`. A name with a condition (`| k and k > 0 =>`), a constructor
    (`| Nothing =>`), a literal or a list pattern does not end them. The column ends every level
    (FR-COMP-041): this point only says that nothing after such an alternative is reached. A `|`
    line after it at that level belongs to no block and does not compile (the message of point 11).

## A condition on an alternative
```ridgun
fn :: size of (Maybe [Int]) => String
      size of m =  m ->
        | Some [] => "empty"
        | Some (x:xs) and x > 5 => "starts high"
        | Some _ => "other"
        | Nothing => "none"
```
1. `| pattern and condition => result`: the alternative is taken when the pattern matches and the
   condition is true. The names of the pattern can be used in the condition.
2. When the condition is false, the next alternative is tried.
3. A pattern that matches is itself a truth: it matches or it does not. The alternative is the two
   truths joined by `and`, with the meaning `and` already has: both must hold, the left one first.
   The match comes first and binds the names, then the condition uses them. A pattern has no `and`,
   so the first `and` after the pattern starts the condition.
4. A constructor whose argument is a list pattern takes parentheses: `Some (x:xs)`.
5. Guards under an alternative cover every case too: they end with `| otherwise => result`. To
   choose an alternative by a condition, write it on the alternative with `and`.

## Several patterns for one result
The owner, 2026-12-22.
```ridgun
        op_s ->
          | "<" or "LT"            => (db val cmp a b) < 0
          | "<=" or "LTE" or "LE"  => (db val cmp a b) <= 0
          | otherwise              => False
```
1. `| pattern or pattern => result`: the alternative is taken when one of its patterns matches.
   They are tried from left to right. It is the rule of the section before, with the other word:
   a pattern is a truth, and truths are joined by `or` with the meaning `or` already has.
2. Any number of patterns. A pattern has no `or` of its own, so each `or` before the condition
   starts the next pattern.
3. With a condition, `| "<" or "LT" and strict => result`: the patterns come first, all of them,
   and the first `and` starts the condition, as before. The condition holds for whichever pattern
   matched: the alternative is (one of the patterns) and (the condition). After that `and`, an
   `or` is part of the condition. To give a condition to one pattern alone, write it as an
   alternative of its own.
4. Patterns that give names: every pattern of the alternative gives the same names, each with
   the same type (`| Left n or Right n => n`). Where one pattern gives a name that another does
   not, or gives it another type, the alternative does not build; the message names the name and
   the pattern that lacks it.
5. `or` joins the patterns of an alternative. It is not written inside a pattern:
   `| Some 1 or Some 2 =>`, never `| Some (1 or 2) =>`, which does not build with a message that
   shows the first form. The head of a clause has no `or`.
6. `otherwise`, or a pattern that takes every value, joined to another by `or` does not build:
   one of the two is never needed. The message says which.
7. The check that alternatives cover every value (FR-COMP-046) reads each pattern as if it were
   an alternative of its own with that result. So does the rule that nothing after an
   alternative that takes every value is reached.
8. The same in alternatives written as a function: `(| "<" or "LT" => 1 | otherwise => 0)`.
9. Not chosen: `| "<" | "LT" => result`. `|` would then mean two things in one list, "the next
   option" and "or this pattern", and in a list of one line (`| a => 1 | b => 2`, FR-COMP-041
   point 5) a reader would have to look for the `=>` to tell them apart. Not chosen: leaving it
   out. A program then writes the result once for each pattern, or turns the patterns into
   conditions (`| op_s == "<" or op_s == "LT" =>`) and loses the check that every value is
   covered.

## Alternatives as a function
```ridgun
        m -> (| Nothing => 0
              | Some n  => n) -> multiply 10 times
        xs map (| Nothing => 0 | Some n => n)
```
1. Alternatives in parentheses, `(| pattern => result …)`, are a function of one argument.
2. They can be a pipeline step, or be given as a function (`map`, `filter`, a parameter).
3. They can be on one line or on several.
4. They capture the names they use, like a lambda. A captured name keeps its type inside them: a
   parameter `[Int]` is a list of Int, two captured Reals add to a Real. A lambda does the same.
5. Their value has the type of their results, and every alternative gives the same type.
   `a = x -> | True => "p" | False => "q"` makes `a` a String where it is used (`a + c` joins two
   texts, and `a * 3` does not build). Alternatives that give a text and a number do not build.

## When to write alternatives
1. Write alternatives nested inside a function or an operator where they make it say more: one
   function that chooses in place, instead of many small functions that each choose once.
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
- If `=` both binds a name and gives the result of a guard, it has two meanings, while `->` and `=>`
  have one each. With `=>` in a guard, each of the three has one.
- Choosing between values needed a function with clauses. A value flows into alternatives where it
  is used, also inside `main`, and alternatives can be given as a function.
- `Maybe`, `Nothing` and `Some` are plain English words. `Some` and `Nothing` are opposites.
- Alternatives 12. Models and people write `f a b = (a, b) ->` where clauses say the same with less;
  built as written, the loop goes through a second function at every call. One rule decides for the
  three tools, so they never disagree about what can change. What `--strict` refuses,
  `stable format` fixes, which leaves less room for a wrong form. The rule is said of the
  alternatives as written, because `stable format` reads text. Not chosen: building in place every
  function that the compiler makes and calls once (wider, and it would tell `--strict` and
  `stable format` nothing); turning every tail call between two functions into one loop (a change
  for every target, and the alternatives would still be twice as long as clauses); loosening the
  bound of AC 14 to fit the cost.
- Alternatives 13. Such an alternative matches what `otherwise` matches, so the same reason holds,
  and it is the only form that ends the level and keeps the value. Not chosen: leaving it to
  `stable format` (the compiler would still read the outer alternative as an inner one, which shows
  only at run time); refusing a name as the last alternative (it is the only way to keep the value);
  deciding by indentation (no other part of the language read columns when this point was written;
  FR-COMP-041 chose it later, for every level). `stable format` reads one line and cannot tell
  `| hit => hit` from a guard whose condition is a name (`| done => x`). It drops a `|.` after
  either, which is right because a guard block always ends with `otherwise`, and it keeps the column
  of the next line when its author wrote it further left.
- Alternatives 11. Every guard block ends with `otherwise` (Guards 5), so the line that ends a block
  is always written, and a closing mark after it says nothing. Alternatives that read on past it
  would join an outer alternative to the inner ones, a fault that shows only at run time. Removing
  `|.` was not chosen then: alternatives that cover every case have no `otherwise`, and nothing else
  marked their end. FR-COMP-041 gave that work to the column and removed `|.` and `||.`.
- When to write alternatives. Nested in a function, they make it more expressive and avoid splitting
  a program into hundreds of small functions; used everywhere, they make functions too long. Not
  chosen: a check in `--strict` or `stable format`: the right size of a function depends on what it
  says, and a count of lines or alternatives would refuse good code and accept bad code.

## Acceptance criteria
1. Guards with `=>` give the results the same guards gave with `=`, nested and in bindings.
2. A guard written with `=` does not compile, and the message names `=>`.
3. `m ->` with alternatives chooses by pattern, binds names, and accepts `Some n` and `(Some n)`.
4. `otherwise` matches anything; the first alternative that matches wins.
5. Alternatives that leave a value do not build, and the message names a value left.
6. Alternatives as a statement inside `main` run different blocks.
7. Alternatives in parentheses work as a pipeline step, and as the function of `map`.
8. Alternatives in parentheses capture a local name.
9. `Maybe`, `Nothing` and `Some` work in signatures, patterns, tensors and `echo`.
10. `Option` and `None` do not compile, and the message names `Maybe` and `Nothing`.
11. The compiler builds itself with these forms (a fixed point), and every back end gives the
    same output for the cases of this requirement.
12. `| Some x and x < 10 =>` is taken only when x < 10; otherwise the next alternative is tried; the
    names of the pattern are seen in the condition.
13. A guard block without `| otherwise =>`, after `=` or under an alternative, does not compile; nor
    does `| _ =>`. The messages name `otherwise` and `and`.
14. Alternatives on a tuple of the parameters, every alternative a tuple pattern or `otherwise`,
    make no tuple and cost what clauses cost: 50 000 000 calls of a loop written that way take no
    more than the time of the same loop written with clauses and a tenth.
15. Inner alternatives or guards that end with `| otherwise =>` are followed by an alternative or a
    guard of the outer level: the outer alternative is taken (`kind Nothing 0` gives `none`). An
    alternative or a guard after `otherwise` at the same level does not compile and the message
    names `otherwise`. `stable format` removes every `|.` (FR-COMP-041).
16. Alternatives on the parameters give the same values whether the compiler builds them as clauses
    or keeps them as alternatives, for every shape of point 12 (a literal, a constructor, names, a
    `_` whose parameter the result uses, conditions closed by an alternative of the same pattern, a
    condition followed by `otherwise`, a parameter left out of the tuple, the parameters in another
    order, an earlier clause), and alternatives that fail 1–4 keep their values. `--strict` refuses
    alternatives that can be written as clauses, with a message that names the function and
    `stable format`, and takes the others. `stable format` writes the first as clauses and leaves
    the others; a second run changes nothing, and the program prints the same before and after.
17. Code rewritten by the rule of style keeps its behaviour. The compiler's own code was rewritten
    so: helpers that only passed a result on were joined with alternatives and `a, b = e`. Its type
    check gives the messages it gave before for a type variable bound to two types, a tensor
    dimension bound to two sizes, a name bound twice without `mut`, a guard condition that is not a
    Bool, a clause with too many patterns and an unknown constructor, also inside the block of an
    alternative. It types what it typed before (a function given as a parameter, generic calls,
    constructors, fields, agent steps that are lambdas). Its phase "typecheck and analysis" keeps
    the bound of time and memory of twice the program. Names resolve as before: a name of the module
    itself wins over an imported one, a directly imported one over one offered by `export`, names
    reach through two exports, a constructor or a field of a module not imported does not build,
    names written with their module or its alias resolve. `stable format` writes what it wrote
    before. The phase "parse" of names offered by `export` keeps the bound of twice the program.
18. Inner alternatives that end with an alternative that takes every value (`| hit => hit`,
    `| (a, b) => a + b`) are followed by an alternative of the outer level with no `|.`: the outer
    alternative is taken (`find 9 [1]` gives `-1`). A name with a condition and a constructor do not
    end the alternatives. A `|` line after an alternative that takes every value, at the same level,
    does not compile and the message names it. `stable format` removes the `|.` after a one-line
    alternative that takes every value, keeps the column of the next line, and a second run changes
    nothing. The compiler reaches its fixed point, with no `|.` in its own code.
19. The value of alternatives of several alternatives has the type of their results (Alternatives as
    a function 5): two names given by text alternatives join with `+` as texts; with `and`
    conditions, Reals add to a Real and lists join with `::`; the value of text alternatives
    multiplied by a number, and alternatives that give a text and a number, do not build. The
    compiler and `stable` pass their check with the rule.
20. Several patterns for one result: the example of that section gives `True` for `"<"` and for
    `"LT"` with 1 and 2, `False` for `"GT"`; with three patterns each of the three is taken; with
    a condition after them the condition is asked for each; `| Left n or Right n => n` gives the
    part of either; `| Some 1 or Some 2 =>` builds and `| Some (1 or 2) =>` does not; patterns
    that give different names, or one name with two types, do not build; `| 1 or otherwise =>`
    does not build; alternatives `| True or False => 1` cover every `Bool` with no `otherwise`;
    `| x < 0 or x > 100 =>`, a guard of two conditions, means what it meant. Each message names
    what this section says it names. On both back ends.

## Not included
- A check at build time that the alternatives cover every case: FR-COMP-046 requires it (ADR-0040).
  Clauses and alternatives cover every value; `otherwise` is not forced where the constructors do.

## History
- 2026-12-29: set to `implemented` with 1.1.69.0 in `bin/` (commit 0b25f96c). Read by the requirements session in the record of the install, `tests/installed/1.1.69.0.txt`, on the installed bytes: the groups `checks` (0 lines fail, 68 hold) and `cases-as-dependency` (363 hold; its one failing line is of another requirement) of the gate. The cases were not run again by that session.
- 1.1.0 (2026-12-05): the requirement; Guards 7 is the owner's ruling of that day. 1.1.1: Guards 5.
- 1.1.3: Alternatives 11 (the owner, 2026-12-05). Before, inner alternatives took the next outer `|`
  line as theirs, never reached, and `kind Nothing 0` stopped at run time.
- 1.1.5: Alternatives 12 (the owner, 2026-12-06). 50 000 000 calls: 1.95 s as clauses and 1.95 s as
  alternatives on x86-64 (3.35 s with 1.1.4); 184 ms and 169 ms with LLVM (300 ms with 1.1.4). The
  bound of AC 14 was twice before; the loop took 1.5 to 1.65 times and failed on a busy machine.
- 1.1.7, 1.1.8: the rewriting of AC 17: the type checker (1.1.7, held to 1.1.6), then the lookups of
  names, the reading of `stable format` and the scan of the references of the LLVM text (1.1.8).
- 1.1.9: Alternatives 13 (the owner, 2026-12-06). Before, `find 9 [1]` stopped at run time, and the
  compiler's own code needed a `|.` after `| hit => hit` (kept in 1.1.9, gone in 1.1.10).
- 2026-12-06: When to write alternatives (the owner).
- 1.1.11: the column ends every block; `|.`, which closed what nothing else ended, left.
- 1.1.21: alternatives have the type of their results (RG-123). Before, `a + c` on two of them was
  taken as Int, and `a * 3` on a text built.
- 1.1.56 (2026-12-12): alternatives that leave a value do not build (ADR-0040, FR-COMP-046). Before,
  rule 2 of Alternatives 12 also kept the no-match error from becoming another error.
- 2026-12-13: restated as behaviour (ADR-0048). Run on 1.1.68 and corrected: four examples that
  did not build; Alternatives 6 and AC 5 (FR-COMP-046); `fold` in Alternatives as a function 2.
- 2026-12-22 (the owner): several patterns for one result, joined by `or` (the section of that
  name, AC 20). Before, `| "<" or "LT" => r` did not build ("'or' is a keyword and names
  nothing"), nor did `| "<" | "LT" => r`.
