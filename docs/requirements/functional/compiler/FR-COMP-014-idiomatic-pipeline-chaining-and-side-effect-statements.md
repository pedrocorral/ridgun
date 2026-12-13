---
id: FR-COMP-014
title: Idiomatic Pipeline Chaining (->), Left-Operand Operator/Function Invocation, and Direct Side-Effect Statements
status: implemented
priority: must
created: 2026-10-27
updated: 2026-12-13
depends_on:
  - FR-COMP-001
  - FR-COMP-003
  - FR-COMP-005
  - FR-COMP-008
  - FR-COMP-009
  - FR-COMP-013
verified_by: [TS-UNIT-001]
---
# FR-COMP-014 — Idiomatic Pipeline Chaining (`->`), Left-Operand Operator/Function Invocation, and Direct Side-Effect Statements

## Statement
The Ridgun language and `ridgunc` compiler SHALL provide left-to-right operator/function pipeline chaining (`->`), left-operand invocation (`xs map f`), sequence mask filtering (`-> (+ _ _ +) ->`), explicit unit discarding (`-> ()`), and direct side-effect statements without requiring `_ =`:

1. **Left-Operand Infix Invocation (`xs map f`, `st op args`)**:
   - Any function, operator or field `f` of arity $N \ge 1$ MAY be invoked with its first argument placed on the left (`x f a_2 ... a_N`; `s low`, `doc title`), equivalent to `x -> f a_2 ... a_N` and `f x a_2 ... a_N`. A field is a name of one operand: its getter takes the record. Amended on 2026-12-11 for 1.1.42 (FINDINGS A136): this point said $N \ge 2$, while docs/lang/spec.md (the universal first-argument rule) and ADR-0031 rule 2 put no bound, the reader takes a function of one operand after it (`s low`, checked with 1.1.41), and a field after `->` was already its operand (ADR-0031, note of 1.1.32). A field written after its record was the one name left out.
   - The value written before a name that takes it as its first operand is that operand whatever follows the name, the value of a call included: names read left to right. `w low up` is `up (low w)`, `low w up` and `w low up low` too, as `xs map f filter g` is `filter (map xs f) g`; with `g` of two operands, `f x g y` is `g (f x) y`. A longer name still comes first (ADR-0031 rule 2). A value is applied to what follows it only when no name written after it takes it (`on the answer`, with `the answer` a name without operands), or when it is a name that takes operands: a constructor (its fields are its operands, FR-COMP-005), a function or an operator, of the program or built in, at the head of its call (`plus double 3 4` is `plus (double 3) 4`; ADR-0033 point 4: `map double [1, 2]` is `map (double [1, 2])`). A name without operands is a value (`greeting low up` is `up (low greeting)`). So: a local function is applied to a call in parentheses, `k (low up)`, the result of a call to a value too, `(low w) up`, and two calls side by side are two values in parentheses, `echo (f x) (g y)`. Added on 2026-12-11 for 1.1.43 (FINDINGS A138): up to 1.1.42 a value followed by a name written whole was its callee (`w (low up)`), and after a call a name took the operands written after it, or was the function as a value, while `k x low` was already `k (low x)`. Corrected on 2026-12-11 for 1.1.44 (FINDINGS A139): 1.1.43 made only the constructor the callee, and read `map double [1, 2]` as `double map`.
   - The collection combinators (`map`, `||map`, `filter`, `||filter`, `fold`) are operators whose first operand is the collection (`op :: [A] map (A => B) => [B]`, `op :: [A] filter (A => Bool) => [A]`, `op :: [A] fold (B A => B) B => B`), so this point applies to them as to any name: `xs map f`, `xs -> map f` and `map xs f` SHALL be one call, and `xs fold f init`, `xs -> fold f init` and `fold xs f init` another. Up to 1.1.31 they took the function first (`map f xs`, `fold f init xs`) and the compiler turned their operands around when the collection came first; that exception is gone (ADR-0033 point 4).

2. **`->` Pipeline Stage Chaining (`E1 -> stage2 -> stage3`)**:
   - In an expression `left_e -> rhs_e` (including multi-line pipelines where indented continuation lines begin with `->`), the result of `left_e` SHALL be passed into `rhs_e` as its leading input:
     - **Collection combinators (`-> map f`, `-> ||map f`, `-> filter g`, `-> ||filter g`, `-> fold f init`)**: `left_e` supplies the collection argument.
     - **Agent message passing (`-> send to ag`, `-> ask to ag`)**: `left_e` supplies the message sent to agent `ag` (`send left_e to ag`, `ask left_e to ag`).
     - **Sequence mask filtering (`-> (+ _ _ +)`)**: selects the elements of the tuple that the mask marks with `+` (`left_e(+ _ _ +)`) in transit along the pipeline, verifying at compile time that the mask length matches the tuple arity and preserving the exact types of the selected elements.
     - **Explicit unit discard (`-> ()`)**: evaluates `left_e`, discards its value, and gives `()`.
     - **Explicit placeholder (`-> fn a _ c`)**: if `rhs_e` contains `_`, `left_e` replaces `_`.
     - **General `op ::` and `fn ::` calls (`-> fn a b` or `-> fn_1_arg`)**: `left_e` is passed as the **first argument** (`fn left_e a b` or `fn_1_arg left_e`), or matched against any declared mixfix `op ::` starting with `[left_e, fn, a, b]`.

3. **Terminal `-> var` Variable Binding in Sequential and Parallel Blocks**:
   - When a pipeline statement in a sequential block ends with `-> var_name` where `var_name` is not a declared function/operator taking arguments (`xs map f -> filter g -> results`), `ridgunc` SHALL bind the result of the pipeline to the immutable local variable `var_name`, a local like any other (FR-COMP-002).
   - "A declared function/operator taking arguments" is a name of the scope of the block whose template begins with a slot followed by `var_name` (the reading `e -> f x` gets), or a field of the scope; a local is never one. Whether `var_name` is written again later in the block does not matter: `x + 2 -> tagval` calls the function `tagval`, and a later `tagval * 3` does not build (1.1.32, names-inventory 3.4; up to 1.1.31 the later mention made it a binding, and three passes guessed it apart).
   - The decision reads the scope only, never whether the call would be whole. A template with more words counts: with `op :: Int scaled by Int` or `fn :: scale Int by Int` in scope, `3 -> scaled` and `3 -> scale` are calls that lack `by` and its operand, and do not build; neither is a binding. A function of no parameters has no slot, so `3 + 2 -> zero` binds a local `zero`. **Deviation of the installed compiler** (checked on 1.1.68, 2026-12-13): it binds the word in the two cases with `by`; the reader of ADR-0047 follows this point (`docs/compiler/design/10-compose-names.md`, `pipe form`).
   - Inside a `||` parallel DAG line (`|| xs map f -> filter g -> results`), intermediate `->` stages SHALL be evaluated within the branch expression while the terminal `-> results` binds the DAG output variable `results`.

4. **Direct Side-Effect Statements Without `_ =`**:
   - Statements in sequential blocks (`echo`, `write file`, `shell exec`, `print error lines`, `sys exit`, `send ... to`, etc.) SHALL NOT require `_ =` before the expression. Non-final expression statements drop their value, and what they made is freed as FR-COMP-002 says; if the final statement of a `=> ()` function returns a non-unit value, `-> ()` (or automatic `=> ()` return discarding) yields `()`.

## Rationale
Chaining transformations from left to right (`xs map f -> filter g -> send to my_agent -> result`) matches the natural temporal order of dataflow without object-oriented method attachment or nested parentheses, while eliminating `st1`/`st2`/`st3` state-threading boilerplate and `_ =` visual noise.

## Acceptance Criteria
- **AC-1**: `xs map f -> filter g -> results` and `xs -> map f -> filter g -> results` and `map f xs -> filter g -> results` are one program: the compiler reads the three as the same calls, and they give the same results.
- **AC-2**: Multi-line pipelines where continuation lines begin with `->`, agent pipelines (`-> send to ag`), sequence mask stages (`-> (+ _ _ +) ->`), and unit discard stages (`-> ()`) compile and pass typechecking and execution tests.
- **AC-3**: Side-effect statements without `_ =` compile and execute cleanly without memory leaks under `RMM1`/`RMM2`.
- **AC-4**: With `fn :: tagval Int => Int` in scope, `x + 2 -> tagval` calls it and a later `tagval * 3` does not build; with a field `title`, `d -> title` reads the field; a local `f` that holds a function is bound again by `3 -> f` (an error unless `mut`); `3 + 2 -> zero` with `fn :: zero => Int` binds `zero`. With `op :: Int scaled by Int`, `3 -> scaled` does not build (not so on 1.1.68).
