---
id: FR-COMP-003
title: Unified `=` Block Grammar (`(none)`, `|`, `||` without `where`) and Explicit `mut` Variable Bindings
status: implemented
priority: must
created: 2026-10-20
updated: 2026-12-30
depends_on:
  - FR-COMP-002
verified_by: []
---
# FR-COMP-003 — Unified `=` Block Grammar (`(none)`, `|`, `||` without `where`) and Explicit `mut`

## Statement
Blocks, conditions, parallel lines and variable bindings follow one syntax, under four rules:
1. **Universal `=` Right-Hand Side (`(none)` / `|` / `||`)**: Every function clause (`fn ::`),
   operator clause (`op ::`) and local variable binding (`x =` / `mut x =`) has `=`. Every guard
   branch (`| cond =>` / `| otherwise =>`) gives its result with `=>` (FR-COMP-038). Each of them
   accepts any of these forms on its right-hand side:
   - Inline expression (optionally followed on the next lines by `|| expr -> var` parallel
     bindings),
   - Sequential block (indented lines with no prefix),
   - Conditional guard block (`| cond => ...` and `| otherwise => ...`),
   - Parallel DAG block (`|| expr -> var` or `|| expr`).
2. **Guard Blocks (`|`) Behind `=`; the Column Ends Nested Blocks**:
   - A function or operator clause with guards has `=` after its pattern list (`name pats =`
     followed by `| cond => ...`). A guard with no `=` before it does not build.
   - A local variable binding takes a conditional guard block (`x =` followed by
     `| cond => ...`).
   - A guard branch (`| cond =>` and `| otherwise =>`) takes a nested `|` guard block. Guards so
     form decision trees of any shape (3–4+ levels deep).
   - A guard block ends at its `| otherwise => expr` line (FR-COMP-038 Guards 5 and
     Alternatives 11): `otherwise` takes every case left, so nothing can follow it, and the next
     `|` line belongs to the outer level. No closing mark is written after it.
   - The column of a line ends a block (FR-COMP-041): a line at the column of a list of `|` or
     `||` lines that is not one of them, or a line further left, ends the list. **`|.`** and
     **`||.`** are not part of the language, and a written one does not build.
3. **Elimination of `where` in Favor of `||`**:
   - `where` is not a keyword of the grammar of the language.
   - Named parallel sub-computations that feed an expression are written directly as
     `|| expr -> var` (or `|| expr -> target[i, j]`) beneath the expression.
   - **`||` is conditional parallelism** (owner, 2026-12-29). It allows a line to run at the same
     time as others; it does not promise it. A line runs at the same time as others only when it
     needs no value another line of the group gives, and the compiler judges another thread worth
     it. A line that needs the value of another runs after it, whatever the order of the lines as
     written. A group where each line needs the one before is a sequence, and is valid.
   - **From 1.1.70.0, `||` is conditional reactive parallelism** (owner, 2026-12-29): a `||` line
     is a value with no fixed moment. It may run at the same time as others, it runs after the
     lines whose values it needs, and it runs only if its value is needed. So:
     - a `||` line may stand after the code that uses its value, or before it: its place in the
       block says nothing about when it runs, and the two ways of writing are the same program.
       `||` lines written before the alternatives that use them are computed only where they are
       used;
     - its indentation says what it serves: under an alternative or an expression, that one only;
       at the column of the body of a function, the whole function;
     - one `||` line alone is valid;
     - a `||` line gives the same program whatever moment the compiler picks for it. Its value
       is computed once at most, between the start of the code it serves and its first use, and
       not on a path that does not use it: `||` does not say whether a line runs, the main logic
       decides it;
     - a `||` line touches nothing that can change while the code it serves runs (the whole
       function, for a line at the column of its body; the alternative or the expression, for a
       line under one). The compiler takes the line when nothing in that code, before or after
       the first use of the line, changes what the line reads (an element of a tensor, a `mut`
       variable, the state a function reads), and nothing in it reads or changes what the line
       changes; another `||` line counts. What a call in that code may change is what the
       function called may change, and every function it calls, at any depth. A line for which
       this does not hold is refused as a `||` line: the programmer writes it as a plain line, in
       its order. So whether a program builds depends neither on the order of its lines nor on
       the moment the compiler picks for a line;
     - this rule is not needed for a program to have one meaning: the line could take what it
       reads as it is at its first use. It is kept only to spare the programmer traps of their own
       logic: without it, to know which value a line sees, the programmer would follow the flow
       and look whether its first use comes before or after each write. The book and the spec
       say so to the programmer;
     - so a `||` line may act (a call of the system, a write) when nothing else in the code it
       serves touches the outside: it acts once, when the logic first needs its value. A line
       that reads the outside (the clock, a file, the network) reads it then too, at its first
       use: it sees the world as it is when the logic needs it, since the outside may change by
       itself and no rule of the compiler can know when;
     - **the `||` lines that the logic needs at one point are simultaneous**, those that read the
       outside or wait too. The operands of an operator, the arguments of a call and the parts of
       a tuple are all needed: their order says which is which, and is no order in time. So in
       `a + b`, with `a` and `b` given by two `||` lines, the two begin together. Only a line
       that needs the value of another waits for it. No program may count on one of them being
       first. The compiler may compute them one after another where that is faster in the code it
       is building; that is a choice of speed and no meaning of the language;
     - everything outside the program counts as one thing, so two lines that act are refused as
       `||` lines, and so is a line that acts in code that acts elsewhere. Two reads of the
       outside change nothing, so they are no conflict.
       **Asked of the owner on 2026-12-30, not answered:** whether code that prints changes what a
       line that reads a file, the clock or the network reads. That everything outside is one
       thing was written by the design and requirements sessions, not said by the owner. Until
       their word such a line builds, as it did up to 1.1.70.1: nothing in the program reads back
       what is printed. Two lines that print, a line that writes a file beside code that prints,
       and a line that reads a file beside code that writes one are refused in either case;
     - a line, plain or `||`, may end in several names (`e -> k, p`), one for each part of the
       tuple (FR-COMP-014 point 3);
     - the code a line serves is the alternative or the expression it stands under (the whole
       function for a line at the column of its body). So a line under an alternative may read a
       tensor that the function changed before that alternative;
     - a `||` line that stands alone in its group, with a value that every path of the code it
       serves needs before anything else is done, leaves the compiler nothing to choose. The
       compiler identifies it: the build stops and the message says to write it as a plain line.
4. **Immutable-by-Default (`x = ...`), Explicit Mutable Variables (`mut x = ...`), and Lowercase
   Logical Operators (`and`, `or`, `xor`, `not`)**:
   - A binding `x = expr` without `mut` declares an immutable local variable. Reassigning an
     immutable variable in the same scope is rejected at compile time, unless `x` was declared
     before with `mut x = expr` in that scope.
   - Reassigning a `mut` variable (`x = new_expr`) follows `RMM2` (`FR-COMP-002`). The new
     structure gets one more holder (`+1`) before the previous structure held by `x` loses one
     (`-1`). A previous structure that reaches `0` is destroyed, and its children lose one holder
     each in turn.
   - The logical operators written as words are lowercase (`and`, `or`, `xor`, `not`). They stay
     usable as words inside the declaration of a natural-language operator (`op ::`).

## Rationale
- Placing `|` behind `=` removes the only exception of the syntax, where function clauses
  omitted `=`. It aligns `=` vertically under `=>` across 100% of declarations. It enables inline
  conditional variable assignments (`x =` followed by `|`). It allows recursive decision trees
  (`| otherwise =>` followed by nested `|`).
- Replacing `where` with `|| expr -> var` removes a redundant keyword. The block prefixes of
  Ridgun become a clean triad: **nothing** (sequential), **`|`** (conditional OR choice), and
  **`||`** (parallel AND execution).
- Immutable-by-default (`x = ...`) keeps mathematical expressions clean. `mut x = ...` at the
  declaration, followed by `x = ...` on update, makes mutability explicit to human readers and to
  the `RMM2` memory manager.

## Functional Specification

### 1. Case 1 — Guarded Function & Operator Clauses (`=` Before `|`)
```ridgun
op :: clamp Int between Int and Int => Int
      clamp x   between lo  and hi  =
        | x < lo    => lo
        | x > hi    => hi
        | otherwise => x
```

### 2. Case 2 — Conditional Local Variable Assignment (`x =` Followed by `|`)
```ridgun
fn :: compute_invoice Int Bool => Int
      compute_invoice base is_vip =
        discount =
          | is_vip    => 20
          | base > 50 => 10
          | otherwise => 0
        base - discount
```

### 3. Case 3 — Deeply Nested Decision Trees and the Column That Ends Them
A decision tree is deeply nested when `|` lines stand inside `| cond =>` / `| otherwise =>`.
When a nested `|` sub-tree finishes and the outer level continues below it, the inner
`| otherwise => val` line ends the inner block and returns to the parent level. The column of the
next line ends every level (FR-COMP-041):

```ridgun
fn :: evaluate_payment Account Customer Payment => String
      evaluate_payment account customer payment =
        | is_locked account   => "REJECTED_ACCOUNT_LOCKED"
        | amount payment <= 0 => "ERROR_INVALID_AMOUNT"
        | otherwise =>
            | tier customer == "ENTERPRISE" =>
                | amount payment > 50000 =>
                    | has_dual_signature payment => "APPROVED_ENTERPRISE_DUAL_SIG"
                    | tenure customer > 10       => "RISK_COMMITTEE_REVIEW"
                    | otherwise                  => "REJECTED_ENTERPRISE_LIMIT"
                | country payment != "US" =>
                    | is_whitelisted (country payment) => "APPROVED_ENTERPRISE_INTL"
                    | otherwise                        => "HELD_COMPLIANCE_INTL"
                | otherwise => "APPROVED_ENTERPRISE_STANDARD"
            | tier customer == "VIP" =>
                | amount payment > 10000 =>
                    | has_2fa payment => "APPROVED_VIP_2FA"
                    | otherwise       => "REQUEST_VIP_SMS"
                | otherwise => "APPROVED_VIP_DIRECT"
            | otherwise =>
                | amount payment > 1000 =>
                    | has_2fa payment and risk payment < 30 => "APPROVED_RETAIL_2FA"
                    | otherwise                             => "REJECTED_RETAIL_RISK"
                | otherwise => "APPROVED_RETAIL_LOW_AMOUNT"
```

Similarly, a parallel `||` block or a conditional `|` assignment may sit in the middle of a
sequential block, with more statements after it. The next statement, at the column of the `||` or
`|` lines, returns to the sequential level:

```ridgun
fn :: charge_order Payment => Int
      charge_order payment =
        || fetch_base_fee payment   -> base_fee
        || compute_risk_score payment -> risk_score
        surcharge =
          | risk_score > 80 => 50
          | otherwise       => 0
        base_fee + surcharge
```

### 4. Case 4 — Parallel `||` DAG Blocks (Replacing `where`)
- **Named parallel DAG feeding a header expression (`|| expr -> var`)**:
  ```ridgun
  fn :: parallel_dag_calc => Int
        parallel_dag_calc =  a + b
          || fib 10       -> a
          || fact 6       -> b
  ```
- **Anonymous parallel tuple branches (`|| expr`)**:
  ```ridgun
  fn :: both_metrics Int => (Int, Int)
        both_metrics x   =
          || fib x
          || fact x
  ```
- **Indexed parallel slot assignment (`|| expr -> target[i, j]`)**:
  ```ridgun
  fn :: fill_row Tensor[Real * 1 * 2] => Tensor[Real * 1 * 2]
        fill_row m =  m
          || 10.0 -> m[0, 0]
          || 20.0 -> m[0, 1]
  ```

### 5. Case 5 — Immutable (`x = ...`) vs Mutable (`mut x = ...`) Variables & `RMM2` Lifecycle
- **Immutable binding (`x = expr`)**:
  - `x` is bound once (`+1` on structure assignment). Any later `x = ...` in the same scope
    without a `mut x = ...` before it is a compile-time error. Its message is
    `cannot reassign immutable variable 'x'; declare it with 'mut x = ...' first`.
- **Mutable declaration & reassignment (`mut x = expr`, then `x = new_expr`)**:
  - First declaration `mut x = e1`: marks `x` as mutable in the current scope and assigns `e1`
    (`+1`).
  - Subsequent update `x = e2`:
    1. Evaluates `e2` and gives its value one more holder (`+1`).
    2. Takes one holder (`-1`) from the old value stored in `x`. If its count reaches `0` it is
       destroyed, and `-1` goes on to its children.
    3. Stores `e2` into `x`.
    *(The `+1` of `e2` comes before the `-1` of the old `x`. This keeps updates that name `x`
    itself safe, such as `x = choose_list cond x other` or `x = x[0]`.)*

## Acceptance Criteria
- AC1: `=` precedes `|` in function/operator clauses, local variable bindings, and nested `|`
  decision trees.
- AC2: `|| expr -> var` replaces `where` for parallel DAG bindings, and `where` is no longer a
  reserved keyword.
- AC2b: Given `||` lines where each needs the value of the one before, written in any order, when
  the program runs, then the result is that of the same steps written as a sequence.
- AC2c (1.1.70.0): Given a function whose alternatives use a name, and one `||` line at the column
  of the body, after the alternatives, that gives that name, when the program runs, then the
  alternatives read the value; and when the first alternative that holds does not use the name,
  the line is not computed (seen with a line that would stop the program: a division by zero, an
  index out of range).
- AC2d (2026-12-30): Given a `||` line that writes to a file and whose value one alternative
  uses and another does not, in a function where nothing else touches the outside, when the
  program runs, then it builds, the write is made once when the first alternative is taken and
  is not made when the other is. Given the same function with a plain line that prints, or two
  `||` lines that each write to a file, used or not by each other, when it is compiled, then the
  build stops and the message says to write the `||` line as a plain line.
- AC2e (2026-12-30): Given a `||` line that reads an element of a tensor, and code it serves that
  writes an element of that tensor, before the first use of the value or after it, itself or
  through a function it calls at any depth, when it is compiled, then the build stops and the
  message says to write it as a plain line. Given the same line where nothing in the code it
  serves writes that tensor, then it builds.
- AC2h (2026-12-30): Given two `||` lines that each wait 200 ms and then give a value, and an
  expression that needs both (`a + b`, a call given both, a tuple of both), when the program runs
  with a processor free, then it takes at most 1.5 times one of the waits. Given a third line that
  needs the value of the first, then it begins after the first and does not hold back the second.
- AC2i (2026-12-30, by the design session, from the same point; for the version after 1.1.70.3):
  Given three `||` lines needed at one point, `a` that waits 200 ms, `b` that waits 600 ms and `c`
  that needs `a` and then waits 200 ms, when the program runs with processors free, then it takes
  less than 700 ms: `c` waits for `a` and not for `b`.
- AC2c2 (1.1.70.0): Given the function of AC2c written twice, with its `||` lines before the
  alternatives and after them, when both are built, then the two programs give the same results
  and neither computes a `||` line that the alternative taken does not use (seen as in AC2c).
- AC2f (1.1.70.0): Given a function with one `||` line at the column of its body whose value the
  first condition of its alternatives reads, when it is compiled, then the build stops and the
  message names the line and says to write it as a plain line. Given the same line where the
  first condition does not read the value, then it builds.
- AC2g (1.1.70.0): Given a function that fills a tensor with a call and then, under one
  alternative, has two `||` lines that each read an element of that tensor, when the program
  runs, then it builds and the two values are those after the fill.
- AC3: `mut x = ...` enables later `x = ...` reassignments in the same scope under `RMM2`, while
  reassigning a non-`mut` variable fails typechecking.

## History
- 2026-12-30 (owner), lines needed at one point. Asked whether two `||` lines that read the
  outside and are needed at the same point begin together, the owner: "sí"; "+ es un operador de
  dos argumentos, se necesitan los dos, el orden no es secuencial es para localizarlos"; "la
  logica debe ser siempre simultaneamente", "a no ser que el compilador por eficiencia lo
  encuentre lo mas conveniente en algun caso concreto". Why it was asked: the rule of the same
  day (a line that reads the outside reads it at its first use) did not say what happens when
  two first uses are one point, and the design had been read as one after the other. Not chosen,
  and refused by the owner with no exception: that sequential reading (two requests of 200 ms
  took 400).
- 2026-12-30 (owner), the moment of a line that reads the outside, and why the rule of the lines
  that read what their code changes stays. The owner: "Hay que permitir las || impuras para
  entender el mundo en el momento que eso ocurra"; "esa regla deberíamos aplicarla a nuestra
  propia regla anterior. Pero no lo haremos para evitar que el programador se confunda con su
  propia lógica"; "De hecho, estoy por eliminar la regla anterior, pero no lo haremos. Es
  importante explicar al programador que esta regla se utiliza solo para protegerlo de
  auto-trampas, pero que en realidad no debería existir. Eso debería ir en el libro también."
  Why: the clock, a file or the network change without the program, so a line that reads them
  has no value apart from a moment; its first use is that moment, as it already was for a line
  that acts. Not chosen: a read of something that changes by itself never a `||` line (proposed
  by the requirements session and withdrawn: all the outside may change by itself, and the
  compiler cannot tell which part does); the rule of the lines that read what their code
  changes taken away (the owner keeps it for the programmer).
- 2026-12-30 (owner): **a `||` line touches nothing that can change while its code runs.** The
  owner: "El compilador rechaza || sobre valores que se pueden modificar durante el recorrido de
  la funcion"; and of a line that acts where the code acts elsewhere: "Si no, se niega a aplicar
  || y el programador debe ejecutarlo imperativamente. Esto es muy importante, porque hay que
  evitar los problemas de Haskell de entender los flujos de ejecucion." Why: under the rule of
  2026-12-29 a line was taken or refused according to whether a write stood before or after its
  first use. So whether a program built depended on the order of its lines. That rule had been
  widened the same day to fit one function (below, dryfire `passed`). Now a `||` line is a value
  that cannot change while its code runs: no order of the lines and no moment the compiler picks
  decides a refusal or a value, and two `||` lines cannot race. What a call may change is what
  the compiler already knows of each function, for the whole program at once. "The function" of
  the owner is read by the requirements session as the code the line serves (the whole function
  for a line at the column of its body), the one the language already gives each line; so the
  owner's case of 2026-12-29 still builds (AC2g: the alternative that reads the tensor changes
  nothing). Not chosen: the stretch up to the first use (AC2d and AC2e of 2026-12-29). Lines that
  read what their function writes after their use, as in `passed`, are written as plain lines.
- 2026-12-29 (owner), for 1.1.70.0: `||` is **conditional and lazy parallelism**. "Es una forma de
  poner un valor lazy"; "ahora significa algo diferente: paralelismo condicionado lazy. Es decir,
  la misma instrucción hace 3 cosas diferentes. Puede ser paralelo, depende del orden, y depende
  de si realmente se necesita"; "Creo que es lo más coherente". With it the owner accepts `||`
  lines after the code that uses them, and one `||` line alone, which looked wrong while `||`
  meant only "at the same time". Why: one mark for every value whose moment the compiler chooses;
  the conditions and what is done are read first, and a value an early alternative does not need
  is not computed (it took nested alternatives before). The condition that a `||` line changes
  nothing was put by the requirements session and taken by the owner ("Eso estaba pensando").
  Later the same day the requirements session made its own condition tighter: a `||` line also
  reads nothing that the code it serves may change. Found by writing dryfire in this form: a line
  such as `st_(rax) -> old`, followed by a write to `st_(rax)`, gives two different values
  according to when it runs, so it cannot be a line with no fixed moment (AC2e). Told to the owner.
  Later the same day the owner read dryfire written in this form and gave three cases, "todo
  esto hay que documentarlo para la versión 1.1.70.0" (spec, "Which line is a `||` line"):
  one `||` line alone whose value the first condition reads ("No tiene sentido y el compilador
  debe identificarlo", AC2f); two values read from a tensor under an alternative that changes
  nothing, which the tool of the requirements session had left as plain lines ("Este se puede y
  se DEBE optimizar", AC2g); six values at the head of a function of which each alternative uses
  some ("permitiría cierta optimización al pasar los términos iniciales a `||`"). That the
  compiler stops the build for the first case, and does not only say it, is the reading of the
  requirements session, as for AC2d. Groups of two or more `||` lines stay as decided.
  The same day the owner asked whether the `||` lines written before the alternatives should be
  taken as equivalent to those written after, and said yes to writing it ("Sí, añádela", AC2c2).
  Why: it follows from "the place says nothing"; it is the form every program has today, which
  goes on building and stops computing what a path does not use; and in a long function the
  values read better before the code. Not chosen: `||` lines only after the code, which makes
  every program of today be written again.
  The same day the owner, on a function of dryfire with six rows of values before a call
  (`passed`): "Las tuplas se pueden aplicar también con la forma `->` así:
  `list nth or row 0 (as number, 0) -> k1, p1`. No digo que sea necesario, sino que se puede,
  incluso utilizar `||` en toda esa zona." Two things follow. A line may end in several names
  (FR-COMP-014 point 3). And the condition of the requirements session was too wide: those rows
  read the memory of the machine, which the function writes after the call that uses them, so
  "reads nothing the code it serves may change" refused lines that have one value only. The
  condition is now "nothing changes what it reads before its first use" (AC2e); it is still the
  requirements session's, made to fit the owner's word.
  The same day the owner wrote `passed` with its logic first and all it needs below, the call of
  the system too (`|| called … -> r`). The requirements session said that line acts and should
  stay a plain line above. The owner: "Eso son opiniones, acepto que lo veas diferente, pero es
  equivalente en lógica porque la primera alternativa evalúa `| r == not formed =>`, por lo tanto
  called se vuelve necesaria. Esa es la magia de `||`, no garantiza que algo se vaya o no se vaya
  a ejecutar. La lógica principal lo decide." So "a `||` line changes nothing" was too wide a
  second time: a line that acts has one meaning when its first use fixes its moment. The rule is
  now one for reading and for acting: the same program whatever moment the compiler picks
  (AC2d, AC2e). What is still refused, two acting lines with no order between them, is the
  requirements session's, by "right, or refuse". Where the acting line reads better, above or
  below, is taste: both build.
  Not chosen: a line with no mark indented under the expression it serves (a third kind of line
  for the same thing); a name in the middle of a pipe (`e -> name -> step`), talked over the same
  day and left undecided.
- 2026-12-13: the example `fill_row` named a tensor `m` that nothing bound, and did not build;
  `m` is now its parameter (run on 1.1.68). The Rationale wrote a guard with `=`.
- This requirement removed the `where` keyword from the grammar in favour of `||` lines.
- 1.1.0 (2026-12-05), FR-COMP-038: a guard gives its result with `=>` (`| cond => e`,
  `| otherwise => e`). The `=` of a clause or a binding stays. `| cond = e` does not build.
- 1.1.3: a guard block ends at its `| otherwise => expr` line. Up to 1.1.2 a `|.` was written
  after the `| otherwise` line of an inner block.
- 1.1.11, FR-COMP-041: the column of a line ends a block. Up to 1.1.10 `|.` closed a block that
  nothing else ended, and `||.` closed a parallel block before sequential lines (`||.` / `|.`
  marked the return to the sequential level).
- 2026-12-29 (owner): `||` is named **conditional parallelism**: "`||` is not parallel, it is: try
  to make it parallel, since it requires that there is no dependency, and it also depends on the
  compiler, that it considers another thread worth it." Why: the texts said `||` lines "run in
  parallel", which promised more than the rule gives and hid that lines with dependencies are
  valid and run in order (the form that took the place of `where`). Name not chosen: "optimised
  parallelism", which the owner called more correct and liked less. Nothing of what a program does
  changes: the compiler already orders the lines by what each needs (design 06) and offers the
  independent ones (design 16, R15). Consequence written by the requirements session: two lines
  with an effect that pass no value between them have no order fixed by `||`.
- 2026-12-13: restated as behaviour (ADR-0048). The internal name of the error for a reassigned
  immutable variable left the text; its message took its place.
- 2026-12-29 (owner): the `||` of 1.1.70.0 is named **conditional reactive parallelism**
  ("llamémoslo paralelismo condicionado reactivo"). It was written above as "conditional and lazy
  parallelism"; the rule does not change.
