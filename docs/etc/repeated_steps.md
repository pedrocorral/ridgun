# Steps that repeat: what the rule takes, where it stops, and how it can grow

State: ridgunc 1.0.94. Requirement: FR-COMP-036. Decision and proof: ADR-0021. This document is the map: every limit of the rule, the one thing that is missing behind each, and the ways to go past it, with what each needs and what it risks. It decides nothing; a way that is taken up gets its criteria in FR-COMP-036 and its options in an ADR first.

## The rule in four sentences
1. Ridgun has no loop statement. A program does a thing several times with a function that calls itself.
2. When each time is one loop over the elements of tensors, the compiler runs that loop the number of times inside one loop: no call, no tuple of results, no opening of the tensors in between, and each piece of 256 elements stays in the first cache for all its times.
3. The compiler needs one fact only: a number `n >= 1` of times the step is certainly done from here. It runs the loop `n` times and calls the function as written with the values after `n` times (f(p) = f(S(p)), so f(p) = f(S^n(p))).
4. Whatever the compiler asks once instead of each time (a stop, a number the loop reads) must be made only of whole-number parameters, literals and operators.

What it is worth (2026-11-25, a double round of ChaCha20 on sixteen tensors of one element): about 950 ns a round outside the rule, 110 ns inside it with new names, 36 ns inside it in place.

## The limits, by what is missing
Each limit below is a function that runs as written today: right, and without the gain. Nothing tells the programmer (see "Telling", the first way to grow).

### A. The compiler does not know what a call does
| Not taken today | Example |
|---|---|
| a number of the loop that is a call or a read of a tensor | `b = a_i + key_(0)`, `a_i + (le32 at key 0)` |
| a stop that calls | `\| i >= list len xs = ...`, `\| at >= tensor len a = ...` |
| a stop that names a tensor | `\| b == c = ...` |
| a statement of the step before the loop | `m = mask of key` then the loop |
| a step whose loop gives new names beside its writes | `t = a_i + b_i` then `a_i = t_i + 1` (a write in place with tables is taken since 1.0.95) |
Two things are missing, and they are different:
- **Effects.** Whether a call does something (prints, sends, reads a clock or a message) or only gives a value from its arguments. Asked once instead of n times, a call with an effect changes the program.
- **Holders.** Whether a tensor under one name is the tensor the step writes under another name. A name says nothing: `grow t t 100`.

### B. The number of times is not one plain comparison
| Not taken today | Example |
|---|---|
| a number that moves by a parameter | `rounds a (at + stride) (k - 1)` |
| a stop that reads the state | `\| (tensor max d) < eps = a` (until it settles) |
Done in 1.0.94: two or more stops that count, the step under its own condition, `==` with any step. The first of the two left is known before the first time and needs a new token in the runners. The second is not known before: the number of times depends on the elements.

### C. The step is not one loop on tensors
| Not taken today | Example |
|---|---|
| several loops in a step | more than 150 statements; two element types; a write and a read apart |
| a number carried from one time to the next | `sum a1 (acc + (tensor sum a1)) (k - 1)` |
| the state read at another place or as a number | `a_(p_i)`, `a_(0)` |
| the call is not last | `1 + (f a1 (k - 1))`, `g (f a1 (k - 1))` |
| two calls of itself, or two functions that call each other | a tree; `even`/`odd` |

### D. Closed in 1.0.94
A bound at the end of the whole numbers overflows the difference `m - b`: a number of times below 1 means the function runs as written (ADR-0021).

## Ways to grow, in the order of what they give for what they risk

### 1. Telling (no risk to meaning) — the first half done in 1.0.94: `ridgunc steps <file>`
The fault that came back three times in November 2026 was silence: a function not taken runs right and slow, and only a measure shows it (the `by 4` variant, the form in place, the libs' rounds). The compiler already knows, for each clause that ends in one loop and a call of itself, the first reason it is not taken. Give it out:
- Done: `ridgunc steps <file>`: each function that is a step, taken or not, and the first reason why not, from the code that decides.
- Done: the step may be any branch; a clause with a loop and a call of itself that is no step is told how to write it.
- Left: the reason names the branch or the expression ("the stop `i >= list len xs` calls a function"); today it says the kind of thing without the text.
- a marker in the source that makes "not taken" a build error for that function, for code whose speed is a promise (the libs' rounds).
Needs: the checks of `fuse rep fits` and `fuse rep stops` to give a reason instead of `False`. It also makes every later step of this list visible to the people it is for.

### 2. Effects: which calls only give a value
A table of the built-in operations that do something or read what is no argument, and one pass over the functions of a program from the leaves up: a function is *quiet* when its body calls only quiet things and writes no tensor it was given. With it:
- a number of the loop that is a quiet call on things that do not change is read once (`key_(0)`, `le32 at key 0`);
- a stop that is a quiet call on things that do not change is a stop that stays (`i >= list len xs`);
- a quiet statement before the loop that reads only things that do not change runs once.
Risk: a wrong "quiet" is a wrong program, with no message. The table must be closed (what is not listed is not quiet), and calls through a function value, an agent or a library without its source are not quiet. The same knowledge serves `idem ::` (FR-COMP-035) and the reordering of FR-COMP-031; it should be one analysis, in one place.

### 3. Holders: is this the tensor that is written? — done in 1.0.95 for one statement
Two ways, not exclusive:
- **Ask when the step is entered.** The branch of the step already may have a condition in front (`fuse rep branches`, used for `==`). Add "the tensors the loop reads apart are not the tensors it writes": one comparison of two addresses for each pair, once for n times. False: the function as written.
- **Know when the program is built.** The memory rules (RMM) already know a value with one holder; a tensor made in the caller and given once is not another name of anything.
Done: every loop that writes in place asks when it runs (ADR-0020), and a step whose loop is such a loop is taken with that question. Left: a step whose loop gives new names beside its writes; a stop that reads a fixed tensor (with 2). Risk: low for the first way (the function as written is always there to fall back on); it is the same shape as the `==` guard.

### 4. More stops known before the first time (more code, same proof)
- Done in 1.0.94: two or more stops that count; the step with its own condition; `==` with any step.
- A number that moves by a fixed whole-number parameter: a token that reads the amount from a leaf, in both runners; the table of times divides by the parameter (not zero, and its sign known when the step is entered: one more condition in front).
All of them keep the sentence of the proof: `n` is never more than the times that are left.

### 5. A stop that reads the state: until it settles
`| (tensor max (a_i - b_i)) < eps = a`. The number of times is not known before, so the proof of today does not carry: it needs a runner that does a time, makes one number from the elements, and decides. Two designs to weigh:
- the runner takes the stop as a total it computes every time, and leaves the loop when it holds (the pieces of 256 can no longer do all their times one piece at a time: the stop is over all the elements, so each time is a whole pass);
- the compiler asks the stop every `m` times only when the function as written allows it, which it never does without the programmer saying so.
This opens the functions that iterate to a fixed point (Jacobi, power iteration, relaxations). It is a new requirement, not a step of this one.

### 6. A number carried between times
`(acc + (tensor sum a1))` given to the next time: the state gets a number. The runners already make a total (`r`); what is new is a total made each time and kept. Like 5, each time becomes a whole pass. Worth doing together with 5: they need the same runner.

### 7. Several loops in a step
The thing that repeats would be a list of programs. Either the runner goes from one program to the next for each time, or the cost that the rule saves (opening each tensor, the tuple, the call with many arguments) is made small for every loop, taken or not (docs/etc/fused_elementwise.md, "Not done"). The second helps every program and needs no rule; it should be measured first.

### 8. One reading for every rule that reads a function that calls itself
Three parts of the compiler ask "what is each parameter across the call of itself": this rule (parser.ridgun, `fuse rep roles`), the loops over rows of `arch ::` operations (compiler.ridgun, `cpu loop can widen`), and the call in last place made a jump. Each decides by its own code, and each had its own narrow pattern. One function that gives, for a clause, the role of each parameter (state, fixed, moving by a constant, unknown), the stops and the number of times, would make a widening of one a widening of all, and one place to prove. Needs: the three to work on the same form of the program (two work on the tree before names are final, one after).

### 9. Beyond tensors
The same sentence, f(p) = f(S^n(p)), does not need tensors. Where a step is cheap, a function that calls itself in last place is already a jump, and there is little to save. Where it is not:
- a function over a list that calls itself on the rest (`map`, `fold` written by hand): n is the length; the gain is in not building the middle lists (FR-COMP on lists, docs/etc/lists_and_concatenation.md);
- a function whose times do not read each other's results (each time writes its own row): the times can go to several threads (docs/etc/parallelism.md); the reading of 8 says which functions those are.

## What must hold for any of them
- The function as written is always the meaning. A way that cannot prove "the same values, the same writes, the same stops" for a function leaves it as written.
- What is asked once must be shown not to change: by its type (a whole number), by a closed table (quiet calls), or by a question when the step is entered (holders). Never by its name.
- A test fails when a function that must be taken is not, and when one that must not is (`tests/runtime/run-repeated-steps.sh`), with the values of the function as written beside it.
- A new way is read against its proof by someone who did not write it, before it is installed. 1.0.88 was not, and took four functions it must not (ADR-0021, "As built (1.0.89)" and "(1.0.90)").
