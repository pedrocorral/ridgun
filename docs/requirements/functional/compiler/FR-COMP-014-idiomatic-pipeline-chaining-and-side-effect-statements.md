---
id: FR-COMP-014
title: Pipelines (`->`), the first operand written on the left, and lines that act without `_ =`
status: implemented
priority: must
created: 2026-10-27
updated: 2026-12-29
depends_on:
  - FR-COMP-001
  - FR-COMP-003
  - FR-COMP-005
  - FR-COMP-008
  - FR-COMP-009
  - FR-COMP-013
related:
  - ADR-0031
  - ADR-0033
  - FR-COMP-040
verified_by: [TS-UNIT-001]
---
# FR-COMP-014 — Pipelines, the first operand on the left, lines that act

Restated on 2026-12-13 as behaviour (ADR-0048). Each example was run on the installed compiler
(1.1.68); the one place where it differs is marked.

## Statement
A value flows from left to right. Its first operand may stand before the name that takes it, a
pipeline (`->`) hands the value on, and a line that acts needs no `_ =`.

1. **The first operand on the left (`xs map f`, `s low`, `doc title`).**
   - Any function, operator or field `f` of one or more operands may be written with its first
     operand on the left: `x f a_2 ... a_N` is `x -> f a_2 ... a_N` and `f x a_2 ... a_N`. A
     function of one operand too (`s low`), and a field: a field is a name of one operand that
     takes the record (`doc title`).
   - **A constructor stands before its parts** (the owner, 2026-12-27: "(1 Has) no debería
     estar"). A constructor is none of those three. Where a value is built and where a value is
     matched, its name is written first and its parts after it: `Has 1`. `1 Has` does not
     build, as a value (`x = 1 Has`) or as a pattern (`| (1 Has) => 0`), and the diagnostic, at
     the constructor, says that a constructor stands before its parts. One rule for both, since
     a pattern is written as the value it takes. What a `->` gives to the name after it is the
     rule of the pipeline and is not changed by this.
   - **Names read left to right.** The value written before a name that takes it as its first
     operand is that operand, whatever follows the name; the value of a call is such a value.
     - `w low up` is `up (low w)`; `low w up` and `w low up low` read the same way.
     - `xs map f filter g` is `filter (map xs f) g`.
     - With `g` of two operands, `f x g y` is `g (f x) y`.
     - A longer name still comes first (ADR-0031 rule 2).
   - **A value is applied to what follows it only in two cases.**
     - No name written after it takes it: `on the answer`, with `the answer` a name without
       operands.
     - It is a name that takes operands and stands at the head of its call: a constructor (its
       fields are its operands, FR-COMP-005), a function or an operator, of the program or built
       in. With `op :: Int plus Int`, `plus double 3 4` is `plus (double 3) 4`. `map double [1, 2]`
       is `map (double [1, 2])` (ADR-0033 point 4).
     - A name without operands is a value: `greeting low up` is `up (low greeting)`.
   - **So, in parentheses:** a local function is applied to a call in parentheses, `k (low up)`;
     the result of a call is given to a name in parentheses, `(low w) up`; two calls side by side
     are two values in parentheses, `echo (f x) (g y)`.
   - **The collection operators are names like any other.** `map`, `||map`, `filter`, `||filter`
     and `fold` take the collection first: `op :: [A] map (A => B) => [B]`,
     `op :: [A] filter (A => Bool) => [A]`, `op :: [A] fold (B A => B) B => B`. So `xs map f`,
     `xs -> map f` and `map xs f` are one call, and `xs fold f init`, `xs -> fold f init` and
     `fold xs f init` another. In the form with the name first, `f` is a lambda or a local: a
     declared function written after `xs` takes `xs` by the rule above (`map xs inc` is
     `map (inc xs)`, which does not build).
2. **A pipeline hands the value on (`e1 -> step2 -> step3`).** In `left -> right`, the value of
   `left` enters `right`. A line that starts with `->`, further right, goes on with the pipeline of
   the line before.
   - **A collection operator** (`-> map f`, `-> ||map f`, `-> filter g`, `-> ||filter g`,
     `-> fold f init`): the value is the collection.
   - **A message to an agent** (`-> send to ag`, `-> ask to ag`): the value is the message
     (`send left to ag`, `ask left to ag`).
   - **A mask** (`-> (+ _ _ +)`): the value is a tuple, and the result holds the elements the mask
     marks with `+`, each with its own type (`left(+ _ _ +)`). A mask of another length than the
     tuple does not build.
   - **A drop** (`-> ()`): the value is computed and dropped; the result is `()`.
   - **A placeholder** (`-> fn a _ c`): when `right` holds `_`, the value takes the place of `_`.
   - **Any other call** (`-> fn a b`, `-> fn_1_arg`): the value is the first operand
     (`fn left a b`, `fn_1_arg left`), or the first operand of the operator whose words follow.
3. **`-> name` at the end gives the value a name.**
   - When a line of a block ends with `-> var_name` and `var_name` is not a name that takes
     operands (`xs map f -> filter g -> results`), the value of the pipeline is the local
     `var_name`. It cannot be bound again (it is not `mut`), and it is a local like any other
     (FR-COMP-002).
   - A name that takes operands is: a name of the scope of the block whose template begins with a
     slot followed by `var_name` (the reading `e -> f x` gets), or a field of the scope. A local
     is never one. Whether `var_name` is written again later in the block does not matter:
     `x + 2 -> tagval` calls the function `tagval`, and a later `tagval * 3` does not build.
   - The decision reads the scope only, never whether the call would be whole. A template with
     more words counts: with `op :: Int scaled by Int` or `fn :: scale Int by Int` in scope,
     `3 -> scaled` and `3 -> scale` are calls that lack `by` and its operand, and do not build;
     neither is a binding. A function of no parameters has no slot, so `3 + 2 -> zero` binds a
     local `zero`.
     **Deviation of the installed compiler** (checked on 1.1.68, 2026-12-13): it binds the word
     in the two cases with `by`. The reader of ADR-0047 follows this point
     (`docs/compiler/design/10-compose-names.md`, `pipe form`).
   - On a parallel line (`|| xs map f -> filter g -> results`) the steps before the last are part
     of the branch, and the last `-> results` names the value of the branch.
   - **Several names at the end** (1.1.70.0; owner, 2026-12-29): a line of a block, plain or
     `||`, may end in names separated by commas, `e -> k, p`. The value of the line is a tuple
     and each name is the local of one part, in order, as `k, p = e` gives. Each name follows the
     rule of this point (none is a name that takes operands). The number of names is the number
     of parts of the tuple; another number does not build.
4. **A line that acts needs no `_ =`.**
   - A line of a block that prints, writes, sends or stops (`echo`, `write file`, `shell exec`,
     `print error lines`, `sys exit`, `send ... to`, …) is written alone.
   - A line that is not the last drops its value, and what it made is freed as FR-COMP-002 says.
   - When the last line of a function that gives `()` has another value, the value is dropped and
     the function gives `()`; `-> ()` says so in writing.
   - A `Result` is never dropped with no word. A line, the last or not, whose value is a
     `Result T E` that nothing uses builds only when it ends in `-> ()`; without it the build
     stops and the message gives the two ways: alternatives on `Ok` and `Err`, or `-> ()`. The
     rule is of the type, for every function that gives a `Result`, the program's own too
     (FR-COMP-013 point 6 is where it began).
     **Deviation of the installed compiler**: such a line builds and the value is dropped.
   - A line that is not the last one, gives a value nothing uses and does nothing else does not
     build (FR-COMP-040). **Deviation of the installed compiler** (checked on 1.1.68): a last
     line `f x -> ()`, where `f` only computes, does not build either; `f x` alone there does.

## Rationale
Steps written left to right (`xs map f -> filter g -> send to my_agent -> result`) follow the
order in which the data moves. They need no method on an object and no nested parentheses, and
they remove the names that only carry a state from one line to the next (`st1`, `st2`, `st3`) and
the `_ =` that says nothing.

## Acceptance Criteria
- **AC-1**: `xs map f -> filter g -> results`, `xs -> map f -> filter g -> results` and
  `map xs (x => …) -> filter g -> results` are the same calls and give the same results.
- **AC-2**: A pipeline over several lines that start with `->`, a pipeline to an agent
  (`-> send to ag`), a mask step (`-> (+ _ _ +) ->`) and a drop (`-> ()`) build, pass the type
  check and run.
- **AC-3**: Lines that act without `_ =` build and run, and leave no block of memory behind
  (FR-COMP-002).
- **AC-4**: With `fn :: tagval Int => Int` in scope, `x + 2 -> tagval` calls it and a later
  `tagval * 3` does not build; with a field `title`, `d -> title` reads the field; a local `f`
  that holds a function is bound again by `3 -> f` (an error unless `mut`); `3 + 2 -> zero` with
  `fn :: zero => Int` binds `zero`. With `op :: Int scaled by Int`, `3 -> scaled` does not build
  (not so on 1.1.68).
- **AC-5**: With `type Probe = Has Int | Lacks`, `x = Has 1` and `| (Has 1) => 0` build as they
  did; `x = 1 Has` and `| (1 Has) => 0` do not build, each with one diagnostic at `Has` that says
  a constructor stands before its parts. `s low`, `doc title` and `xs map f` build as they did.
- **AC-6** (1.1.70.0): Given `fn :: pair Int => Int Int`, the lines `pair 3 -> a, b` and
  `|| pair 3 -> a, b` build and `a` and `b` are the two parts, as with `a, b = pair 3`;
  `pair 3 -> a, b, c` does not build, and the message says the tuple has two parts.

## History
- 2026-12-29 (owner), for 1.1.70.0: point 3, *several names at the end*; AC-6. "Las tuplas se
  pueden aplicar también con la forma `->` así: `list nth or row 0 (as number, 0) -> k1, p1`."
  Why: with the pipe as the standard way of writing, a tuple was the one value that had to be
  bound with `=`, and it could not be a `||` line. Checked on 1.1.68.193: `pair 3 -> (a, b)`,
  `pair 3 -> a, b` and `|| pair 3 -> (a, b)` do not build. `k, p = e` stays valid.
- 2026-12-27: point 1, *a constructor stands before its parts*; AC-5. Up to this day one rule
  found the head of a row, so a pattern `(1 Has)` was read as `(Has 1)` and the program built
  and gave the right value (FINDINGS E1037; found by the review session). The executor had left
  it by the design, and the design session had agreed, with `xs map f` as its example. The
  owner: "(1 Has) no debería estar", and to the design session: "Tu explicación es errónea. Ya
  lo superamos. Ahora xs map f es un operador no una funcion", and of the same writing as a
  value: "Tienes un buen motivo para proponer x = 1 Has ?". There is none: nobody writes a part
  before its constructor, and a writing that says nothing is refused, not read. Not chosen:
  refused in a pattern and read in a value (the executor's first reading: two rules for one
  writing). The executor's search over the 406 files of the compiler, its tests and the
  examples, by the name of the constructor alone: 25 numbers or texts, 14 closing brackets and
  10 words stand before the name of a constructor that has parts. Those it read (up to 14 of
  each kind; 11 not read) are signatures of `arch ::` and a constructor given as one more
  operand of a call (`op at 1 Add s1 one`); in none is a part written before its constructor.
  So the rule is not "refuse what was read as a part before a constructor": a constructor
  takes nothing written before it, and in such a call it stays an operand. Not built on this
  date: after the gate of the row and before 1.1.69.0.
- 1.1.32 (ADR-0033 point 4): the collection operators take the collection first. Up to 1.1.31
  they took the function first (`map f xs`, `fold f init xs`) and the compiler turned their
  operands around when the collection came first. AC-1 still named `map f xs`; corrected on
  2026-12-13.
- 1.1.32 (names-inventory 3.4): `-> name` is decided by the scope alone. Up to 1.1.31 a later
  mention of the name made it a binding, and three passes guessed it apart.
- 1.1.42, 2026-12-11 (FINDINGS A136): point 1 said "two or more operands". `docs/lang/spec.md`
  and ADR-0031 rule 2 put no bound, the reader took a function of one operand after its value
  (`s low`), and a field after `->` was already its operand. A field written after its record was
  the one name left out.
- 1.1.43, 2026-12-11 (FINDINGS A138): names read left to right. Up to 1.1.42 a value followed by
  a name written whole was its callee (`w (low up)`), and after a call a name took the operands
  written after it, or was the function as a value, while `k x low` was already `k (low x)`.
- 1.1.44, 2026-12-11 (FINDINGS A139): 1.1.43 made only the constructor the callee at the head of
  a call, and read `map double [1, 2]` as `double map`.
- 2026-12-25 (the owner's decision, FR-COMP-013 point 6 and its History): point 4, a `Result` is
  not dropped with no word. Written as a rule of the type and not of `write file`, by the
  owner's standing rule that a rule is general and the cases differ in data.
