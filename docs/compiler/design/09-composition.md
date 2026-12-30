---
id: DESIGN-COMP-09
title: How the compiler is assembled — general parts, their reuse, and the joining of a stage
status: accepted
related: [ADR-0047, DESIGN-COMP-STONE, DESIGN-COMP-01, DESIGN-COMP-02, DESIGN-COMP-03, DESIGN-COMP-10]
read_when: Before designing or writing any function of the compiler; before reviewing a stage; when a function seems to need a copy, a flag, or a call to something that is not below it.
---
# 09 — Assembly: general parts, reuse, joining

This file is laws VI and VII of `STONE.md` made concrete. It limits no size: not the length of a
function, not the number of its arguments, not the depth of its calls.

It is not a figure. The joining of every stage is written in Ridgun over empty leaves, in `form/`,
and builds with the installed compiler: `10` to `15` are those files as documents.

## Why this file exists
The audit found almost no function that is wrong on its own. The dirt is in three places, and none of
them is inside a function:
- **the same problem solved many times** (twins for plain and tail, row and column, x86 and ARM64;
  each pass with its own recursion over the tree; each stage with its own idea of a type);
- **shared functions that know their callers** (a helper with five callers and a flag for each);
- **joining that nobody designed** (who calls whom, what passes, in which order: grown one call at a
  time).

A wrong body is repaired where it is. These three are never repaired where they are: each repair adds
one more copy, one more flag, one more call across the code. So they are decided here, by design,
before a body is written. The body of a function is the part that is cheap to write and cheap to write
again.

## 1. Three levels; a call goes down only
| Level | What stands there | What it must not know |
|---|---|---|
| **1. General parts** | Algorithms and structures of any program: joining, walking a tree, a graph, a fixed point, maps | Ridgun: no stage, no target, no word or type of the language |
| **2. The language** | Each type of the language with its operations: `Type`, `Sig`, the symbols, `Diag`, the trees S N T M L with their `kids`, the tables (operators, built-ins, runtime entries, targets) | Any stage: an operation does not know which pass is asking |
| **3. A stage** | The functions that make one tree from another: its combiners and leaves (§4) | Any other stage, and any function of its own stage that is not below it |

- A part lives on the **lowest** level that can hold it.
- A type of level 2 is declared in the folder of the stage that makes it, or in `common/` when every
  stage reads it. Later stages import it. This is the import rule of 02, unchanged.
- Level 1 lives in `common/`, in files that import no file of level 2.

## 2. The general parts, and who uses them
This table **is** the design of reuse. A row is one problem, solved once. Before a function is
written, it is looked for here; a problem that is not here and occurs in two places gets a row first.

**Level 1**
| Part | The problem it solves | Used by |
|---|---|---|
| `common/compose`: `each`, `flat`, `fold`, `until stable … by`, `until done`, `until settled`; `Out` with `plain`, `no value`, `then`, `judged whole`, `give`, `gather`, `faults`, `passed along`, `folded along`, `followed along`, `retold`, `told along`, `silent`, `any said`, `clean value`, `parted`; and with plain values `handed along`, `led along` | Joining functions; carrying diagnostics beside a value | Every combiner of every stage |
| The walk family, given the `kids` of a tree (03 §9): `map tree`, `fold tree`, `built up`, `sites` (every node a selector takes), `hand down` (a value passed from each node to its parts) | Visiting every node of a tree | Every pass over S, N, T and M; every printer and verifier; what is wanted of each node (11); every `Match`, `Par`, lambda (12, 13) |
| `common/graph`: `components` (Tarjan), their order | Groups and order in a graph that may have cycles | The marks (12); parameter modes and the order of inlining (13); the lines of a `Par` (12); the chunks of LLVM (07); the cycles of imports (`ridgunc lint`) |
| `settle over … with … by` | The least table over the components of a graph, callees first. In a component the step of a node writes the row of that node alone, and after a row changes only the nodes that read it are given again (01 A4): a node is read once and once more for each change of a row it reads | Every fixed point over the functions of a program: the marks, all in one lattice (12); the parameter modes (13); what a parameter is given, in the opposite order (05) |
| `closure from` | Everything reached from some roots, the neighbours given by a function | The graph of files and the closure of `export` (15); what a build reaches (13) |
| `common/map` | Finding by number, finding by text | Everywhere a thing is looked up |
| `common/extremes`: `lesser of`, `greater of` | The lesser and the greater of two numbers | Every stage that compares two sizes, heights or ends; `common/map` and `common/graph` |

**Files of level 1:** `common/compose`; `common/extremes`; `common/graph`; `common/map`.
(The lint reads that sentence for rule F3 of 01, in that form, from 1.2.0.0; until then it holds the same four in a list of
its own, which is a second home of the fact: FINDINGS E1123, found because the two differed by `common/extremes`.)

**Level 2**
| Part | The problem it solves | Used by |
|---|---|---|
| The one `Type`, with its operations and its printer | What a type is | Inference and the checks (05), lowering (06), layout (07), every message |
| `Sig`, read once from a declaration | What a function takes and gives | Declaring and reading names (04), inference (05) |
| The trie of templates and `readings` | Which names fit a row of items | Every tier of a scope, every module alias; expressions and patterns alike (10) |
| The matrix of patterns: `specialise`, `default` (Maranget) | Which values a set of rows covers | The cover check (12) and the decision trees of lowering (13) |
| `value parts` of a node of N and T | Which parts give the value of a node | What is wanted of a branch (11); the last position of a body (13) |
| `live after` and `recursion shape` of M | Which variables are used later; how a function that calls itself runs | Ownership (13) and the slots of a frame (14); the entry and the round of a function that calls itself last (16, R12), the jump of a tail call (14) and which function parameters get a copy (16) |
| `linear` of L | Structured control as labels and jumps | x86-64, ARM64 and LLVM (14); wasm reads L as it is |
| The tables, one row for each key (01 D6) | A fact about an operator, a built-in, a runtime entry, a target | Every stage asks the row; none tests the name |
| `common/repr` | How a value lies in memory | Lowering (06), layout and selection (07) |
| `select` driven by a `TargetCode`; the one assembler with labels and fixups | Instructions for a machine; bytes whose references are known late | Every target: a target is a row and a `TargetCode`, not a copy of the generator |
| `Object` and `link` | A program as sections, symbols and relocations | Every writer of an output file |
| `Diag` and `ice` | Saying what is wrong, and where | Every stage |

What this table forbids is as plain as what it gives: a second recursion over a tree, a second loop
"until nothing changes", a second reading of a signature, a second matrix, a generator for one target.

## 3. How a part is made general
- **Three ways to differ, and no other.** The uses of a shared part differ in a **type** it is
  parametric in, in a **function** it is handed, or in **data** (a row, a record). `walk` is handed
  the `kids` of the tree; `until stable` is handed the step; `select` is handed the `TargetCode`.
- **Never a flag for the caller.** A parameter whose value says who is calling (`is tail`, `for arm`,
  `mode`) is a copy hidden inside one function. The difference is found and handed in as one of the
  three above.
- **The test.** Say what the part does without the words of any of its users. "Gives the components
  of a graph" passes. "Gives the functions to inline first" does not: that is a use of it.
- **The second use.** When a second place has the problem, it calls the part. If the part cannot
  serve it, the part is made more general **in that change**, and the first user moves with it. A copy
  "to be merged later" is refused.
- **General is not optional.** A part gains no option for a use that does not exist. A problem that
  occurs once is a leaf of its stage, and stays one until the second place appears.

## 4. Inside a stage: a function joins, or computes
- A **combiner** joins other functions. Its body is one of the shapes of §5 and nothing else: no
  arithmetic, no test on data, no literal, no text. It decides only which function gets which value.
- A **leaf** computes one thing on data it is given. It calls parts of levels 1 and 2, and private
  helpers of its own file. It calls no combiner and no other leaf of its stage.

A leaf is therefore a function of plain data to plain data: tested alone with values written by hand,
replaced without reading another function. A combiner is checked by eye: there is nothing in it but
names.

## 5. The shapes of joining
Every combiner is one of these. They are functions (or forms) of `common/compose`.
| Shape | What it does | Written |
|---|---|---|
| **line** | each step takes the result of the one before | `x -> f -> g -> h` |
| **each** | one function on every item; the items do not depend on each other | `xs each f` |
| **fold** | a state goes through the items in their order | `xs fold start f` |
| **choose** | a match on one type; one function for each constructor, every constructor named | clauses of the combiner |
| **until stable** | repeat a step on a value of a finite lattice until it does not change | `start until stable step` |
| **until done** | repeat a step on what it gave until the step says it has ended (`type Stepping A = Further A \| Ended A`); gives the last, and runs no step after it. For a step that knows when it has ended; `until stable` is for one that does not. Why it ends is said at each place it is written (01 A4): no rule reads it (2026-12-27; the walk of stage 8, whose order asks for work until it asks for nothing) | `start until done step` |
| **until settled** | `until done` where what a step gives is an outcome: the step is done again on what it gave until it says it has ended, what each step said is kept in order, and a step with no value is the last (`A until settled (A => Out S (Stepping A)) => Out S A`, built on `until done`). For a walk along a list whose step may refuse: the value read again while a name takes it, the operands of a call, the parts of a run (2026-12-27, FINDINGS E1028: three rings of stage 4 that went along a list were written as joins calling one another) | `start until settled step` |
| **walk** | one function on every node of a tree, through that tree's `kids` | `tree walk f` |
| **built up** | a walk from the leaves of a tree to its root: what a step makes of a node and of what it made of the nodes under it, in the order of `kids` (`built up N (N => [N]) (N [A] => A) => A`). It carries an outcome when `A` is one, and does not name `Out`. `fold tree` carries a state through the nodes; this one gives each node what its parts gave (2026-12-27, FINDINGS E1028: a fill of stage 4, whose holes are filled by calls with holes) | `built up n kids step` |

| **beside** | several functions on the same value, none reading another; their results joined | the `\|\|` lines of the language, then one function over their results |

A recursion written by hand, a function that calls itself with an accumulator, a function named
`… step`, `… cont`, `finish …`: each is one of these written badly, or a leaf. A shape that is truly
missing is a general part like any other: it gets a row in §2 and is written once. (`beside` was
found that way, composing stages 5 and 6.)

**How a combiner is written** (facts of the language, found by compiling the joining):
- The value that flows is the **first** parameter of every function; what it is read against (the
  environment, the target, the symbols) comes after. A pipe gives its value there.
- A line that goes on ends in `->`.
- There is no partial application: a combiner hands the other arguments through a lambda that holds
  nothing but calls, `(x => f x env)`.
- A `line` may name the result of each step and end in the constructor of what it makes (a rule of
  the grammar, 15).
- When the code of a step encloses the code of what follows it (lowering, 13), the line is written
  with the rest handed to each step: `step x (r => rest r)`.
So the body of a combiner holds calls, such lambdas, and constructors. It holds no test, no
arithmetic and no literal.

## 6. Bound to one place, or general: nothing between
- A function **bound to a place** has one caller. It may know its place.
- A function with **several callers** is a general part: it knows none of them, takes no flag for
  them, and stands below all of them. Inside a stage such a part is listed as *shared* in the
  composition file (in 10: finding the head of a row serves expressions and patterns alike).
- The function with two or three callers that knows a little about each is the thread spaghetti is
  made of. It is split: what is general goes down, what is of a place goes to that place.

So the calls of a stage are a **tree** of bound functions that rests on shared parts.
- **Knots.** A tree of the language is read by a function that calls itself on the parts: an
  expression holds expressions. Such an entry is a *knot*. A stage declares its knots, at most one for
  each tree it reads or makes. Apart from its knots, the stage has no cycle. Where the walk family
  can carry the recursion, there is no knot at all: stages 5, 6, 8, 9, 10 and 11 have none.

A drawing of the stage is therefore possible, and is part of its design (10 has one).

## 7. What passes between functions
- **Arguments and results only.** No function reads anything it was not given.
- **A function is given what it reads.** A combiner does not hand a whole context to a leaf that needs
  one field. The contract of a leaf lists what it takes.
- **An environment has a reason for each field.** A stage may have one record that most of its
  functions read. It has no field "for later" and no field that one leaf alone reads.
- **No counter is carried by hand.** Fresh identities come from what was written (the place of the
  word that binds a local); one leaf at the end gives the dense numbers.
  A local with no word of its own takes the place of the mark that makes it: every local is made
  by something written, and no mark makes two. The value of a `||` line with no name: the place
  of its `||`. The parameter of options in parentheses: the place of that `(`. A value held while
  a left side is written: the place of the `=` or `->` of that binding. The place k of a mask:
  byte k + 1 of the mask, which lies inside it, where nothing else is written. A place reckoned
  past the end of what makes the local (`place + 1` of a left side of one byte) is no identity: it
  holds only while nothing binds there. The verifier of N checks that no two binders of a function
  have one identity (04). (Decided 2026-12-30 by the design session; up to 1.1.70.1 the first two
  are numbered by a counter. Not chosen: a counter for the locals that have no word, which is two
  ways of making an identity, with the order of the walk deciding the numbers; an identity of two
  numbers, a place and a rank, which no maker needs once each local takes the place of its own
  mark.)
- **One form for a result that may carry errors:** `Out T = value: T, diags: [Diag]`, with `x then f`
  (give the value of `x` to `f`, keep the diagnostics of both), `gather outs` (a list of `Out` to an
  `Out` of the list), `x give f` (a function that cannot fail, on the value), `plain v` and
  `faults ds v`; and `xs passed along start f`, for items read in their order where each is given
  what the one before passed on: the values in order, what was said in order, and what the last
  passed on, with no list copied for each item (2026-12-27: two stages did it by hand and opened an
  `Out` for it). It is one of a family of four, with one loop each pair: `handed along` is the
  same over plain values (stage 9 carries the next free slot with it), and `passed along` is
  written with it; `led along` is for items not known beforehand, where each may give more items
  that go before those left (the closure of a graph), and `followed along` is that with each made
  in an `Out` (the loader of files, where what a file leads to is read from the file). The walk
  ends when no item is left: the function handed in gives each item once, by what it passes on.
  And `xs folded along start f` is `fold` where each step gives its next state in an `Out`: the
  last state, with what each step said in the order of the items, and no list made (the table of
  symbols of stage 3 is made so; until 2026-12-27 that table carried a list of diagnostics inside
  it, put there by hand in seventeen places, and went on to the back end with it).
  `x judged whole wrong f` is `then` for a value that may be wrong as a whole: when `wrong` finds
  its fault, that one fault is said, with the value to go on with, in place of what was said of
  the parts; else it is `x then f`. The cause is said and not its consequences (a parameter of a
  lambda that is no name; `Tensor(Int, 2)`, where what the operands say comes from the same
  fault). It cannot be silent: the type asks for the fault. Not chosen: the fault added to those
  of the parts, which says one fault two or three times.
  **A stage that cannot give its value** says so in the `Out` itself: `no value d ds` is an
  outcome with what was said and nothing else, and the type asks for the first saying, so it
  cannot be silent. `then` and every part of the family hand it on with what was said and do not
  run their function; `gather` of items of which one has none has none, with all that was said in
  order; the driver's opener is the one place that learns there is nothing. The front stages
  always give a value (a tree with its faults at its nodes), so nothing changes for them; the back
  stages have none to give when an object does not read or a name is given twice. Decided
  2026-12-27 (design session). Not chosen: `Out S (Maybe A)` with a second `then` for it (two
  ways to join, and `Nothing` already means "none written" in other places); an empty value
  beside the sayings (the next step would work on an image that is none); the fault as a text in
  a type of its own, of which stage 11 had six.
  **Where a diagnostic may stand outside an `Out`.** In the state of one pass, and nowhere else:
  the lexer's `Lex`, the layout's `Levels`, the parser's `Cursor` (04) and the solver's `Solve`
  (05) hold what the pass has said so far, because every function of the pass takes and gives
  that state already. Such a state is made and ended inside one entry of its stage, and that
  entry gives what was said in an `Out`. And at a node of a tree, said of that node: the node of
  S that did not read holds its fault, and a `Meaning` of N holds what was said of a reading not
  yet chosen; who reads the tree says them.
  **Trees whose nodes may hold what was said of them:** S; N.
  (The lint reads that sentence: a tree is the types declared in its module, `surface` for S and
  `core` for N, by 02.) Any other type that a file of another stage's folder reads holds no
  diagnostic, directly or through a type that is not of those trees; and no function makes an
  `Out` in order to move its sayings into a state.
  One function opens an `Out`: `parted`, which gives the value and the diagnostics,
  never prints and never drops one of them; the driver calls it where it prints, and nothing of a
  stage does (K9; decided 2026-12-27, FINDINGS E990: the driver read the field in 15 places and the
  stages in 19, and with one function that opens, the lint can refuse every other read).
  `Out` is `Out S T`, general in what is said: stage 4 says a `Saying` (a diagnostic, or one that
  waits for the types), the rest a `Diag`.
  What a stage needs of an `Out` without opening it has a function of a type that cannot lose a
  saying: `x retold f` (each saying in the words of `f`, as many and in their order; the value
  untouched), `x told along start f` (the same with a state carried from one saying to the next,
  which stays inside) `silent x` (whether nothing was said) and `any said x asks` (whether any saying answers yes to
  a question of one saying; `build` asks it between stage 6 and stage 7, whether an error was said,
  and so opens its outcome once, at its end). Neither of the two gives out a half.
  **Who may call `parted`:** the driver; `meaning told` of stage 4; `below bound` of stage 4. (The lint reads that sentence at
  each run, in that form: "the driver", which is the folder `driver/`, or a name in backticks "of
  stage N", with `;` between.) The driver calls it where it prints. A `Meaning` (10) is no outcome: of the two readings of a
  line that the types choose between, one is always dropped with what was said of it, so what was
  said of each waits in N beside its node until the solver takes one and says it. That one place
  moves the sayings from an `Out` into N. Not chosen: a function that hands the value and the
  sayings to any function (`parted` for every stage: K9 would refuse nothing); the `Meaning`
  holding the `Out` itself (nine functions of stages 4 and 5 read its node before the choice, and
  each would need a way to read a value and leave the sayings: a wider door than the one closed).
  `below bound` (since 1.1.70.0) reads the left side of a statement for one thing, the locals it
  binds: the `||` lines of a block see the locals of all its statements, so those are gathered
  before any statement is read. A left side that has a fault binds its locals too, and what is
  said of it is said once, when the statement itself is read by the same function (`let items`):
  the first reading keeps the value and nothing said. `clean value` would give no locals for a
  left side with a fault, and each line that reads one would say a name not known, away from the
  cause. Not chosen: the lines read at the end of the statements, in the environment the last
  one leaves (one reading, and a parameter more through every join of a statement).
  One function lets what was said fall: `clean value x` gives the value when nothing was said of
  it and nothing otherwise, and the caller learns that something was said, not what.
  **Who may call `clean value`:** `kept key` of the driver; `freed of needless` of the driver; `said by function` of the driver; `brackets wanted` of stage 4; `member type` of stage 4; `named member` of stage 4; `said of text` of stage 4.
  (Read by the lint as the sentence above; a name "of the driver" is one function of `driver/`.)
  Each is there for a reason: the key of a kept build is no source of the user's, and one that
  does not read means the program is built again; the other three try one reading of a written
  type, and when it does not read the next reader reads the same words and says its own. The
  three of the formatter (since 1.1.70.0; FR-TOOL-001, the pairs of parentheses that change
  nothing) are trials too: `said of text` and `said by function` read a function again with a
  pair left out, and a text that does not read means the pair stays; `freed of needless` gives a
  file that has a fault back as it is, and the build says the fault at its place. A caller
  for which nothing is said afterwards does not get it: a file of the user's that does not read
  is said at its place (law 5), which is why the reader of a project's build file is not in the
  sentence.
  No function takes an `Out` apart by hand, so there is nothing to `finish`, `wrap`
  or `prepend`.

## 8. The composition file
Each stage folder has one file, `compose.ridgun`, which holds:
1. the entry of the stage;
2. **every combiner**, with its body;
3. the calls of every leaf (the signature of a leaf is in its own file, where the compiler holds it
   against every call; its contract is in the design file of the stage: one home each, K6);
4. the general parts the stage uses, which are its imports (the parts it shares inside are listed in
   the design file of the stage, in a table beside that of the contracts: one home, K4);
5. the types that pass between its functions and are not its input or output.

A contract has three lines:
```
-- takes: what it is given, in the words of the language
-- gives: what it returns, and for which input it returns a diagnostic
-- never: what it must not know or do (the rule it could be tempted to copy from elsewhere)
```
The `never` line is the important one: it says which neighbouring rule this function does not own.

A contract is written once, in the table of contracts of the design file of the stage (10 to 15).

**How a tree and a table are written**, so that the check of K6 and K8 reads them and guesses
nothing. A tree is a fenced block. A line of it is whole (none goes on in the next) and holds, in
this order: the branch marks; a label that ends in a colon, when the branch is one case of a
`choose` (`Eq:`, `Ret, TailCall, Stop:`) or one list of an `each` (`each function:`), which is no
name; the names, one or several between ` · ` or `, `, each with ` L` after it when it is a leaf and
` ⟲` when it is a knot; then two spaces or more, and the shape. A branch that has a shape and no name
of its own has two spaces after its label. A name with a dot (`Solve.unify`) stands in another
module and is compared there. Nothing in the column of the shape is a name of the tree. In a table
of contracts the first column holds the names of the leaves in backticks, every one written out; a
name in brackets after it says the module the leaf stands in.

**Who may change it.** A leaf body is anyone's work. A combiner, the contract of a leaf and a row of
the table of §2 are written first in the design document, by the session whose task is the design,
and only then in the code, by the session that writes the code: the gate refuses a `compose.ridgun`
whose names are not those of the design (K6, K8). An agent that needs a call the tree does not have,
or a part the table does not have, stops and says so; it does not add it.

## 9. The rules, as checks
| # | Rule | Checked by |
|---|---|---|
| K1 | A function is a combiner (in `compose.ridgun`) or a leaf (elsewhere), by where it is | the file it is in |
| K2 | A combiner's body is one shape of §5: calls, lambdas that hold only calls, constructors; no test, arithmetic or literal; in a `choose`, no arm for what is not named | `ridgunc lint`, on S |
| K3 | A call goes down: a leaf (a function that a `compose.ridgun` calls) is called by combiners only, and calls no combiner; a function of a file of leaves that no combiner calls is called from its own file only; level 1 imports nothing of level 2; no stage imports to its right | `ridgunc lint`, on the names of N and the import lines |
| K4 | A leaf has one caller. A function called from more than one file of its stage stands in a file of types, or is general (§2), or is listed as shared in the design file of the stage | `ridgunc lint`, the call graph of the folder |
| K5 | The combiners of a stage have no cycle of calls but through its declared knots, which are the names marked `⟲` in its tree | the same graph (`common/graph`) |
| K6 | Each leaf that a `compose.ridgun` calls has one row in the table of contracts of the design file of its stage, and each row names a leaf that is there | the gate, by the names of both |
| K7 | Each leaf and each general part has tests of its own: values in, values out | the test folder mirrors them |
| K8 | Each combiner of a `compose.ridgun` is in the tree of the design file of its stage, and each name of that tree is a combiner that is there | the same check as K6 |
| K9 | No function but those of `common/compose` builds or opens an `Out` | `ridgunc lint`, on the constructor |
| K12 | The composition of every stage builds over empty leaves (`form/`) before the stage is written | the gate: `ridgunc check` on each file of `form/` |
| K10 | A general or shared part takes no flag for its caller, and its job is said without the words of a user (§3) | review: the first question a reader asks |
| K11 | No second solution of a problem that has a row in §2 | review; for the walks, 01 F7 by `ridgunc lint` |
| K13 | A module of the compiler lies in one folder: no two files in different folders say one module name. The language makes one module of the files that say one name, and a call inside a module asks no import; so such a module spans stages and law 2, which is held by the imports, is held by nothing there. Found on 2026-12-27: all seven `compose.ridgun` said `module :: compose`, so a join of stage 3 could call a join of stage 9 with no import and none of the checks saw it (shown on 1.1.68.190 by a call written so), and a join of stage 5 hid a leaf of stage 7 of the same name; `symbols`, `paths` and `layout` are said by two files each. The repair: such a file has no module line and is the module of its own file | `ridgunc lint`, on the module lines |

### What holds each rule today
Read on 2026-12-27 from the sources, the gate, the commit hook and the history; no check was run for
it. "Checked by" above says what must hold a rule; this table says what does. A rule whose check is
not written is open work of 1.2.0 with its row in FINDINGS, and a review may not take it as held.

| # | Held today by | Row |
|---|---|---|
| K1 | Needs no check of its own: it is a definition, and K2 and K3 are what hold it | — |
| K2 | Nothing: the lint has no rule for it | E992 |
| K3 | In part: the imports (lint S1 `folders kept`, F3 `levels kept`). Nothing reads the calls: "a leaf calls no combiner and no other leaf of its stage" | E993 |
| K4 | Nothing: lint L7 asks for one caller at least, nothing asks about a second | E994 |
| K5 | Nothing: lint S1 `no cycle` reads the imports of modules, not the calls; nothing reads the declared knots | E995 |
| K6 | Nothing | E996 |
| K7 | Nothing compares the folders; 30 of 135 modules are imported by no unit test | E997 |
| K8 | Nothing | E998 |
| K9 | Nothing: 37 functions of 14 files outside `common/compose` read the diagnostics of an `Out`, 52 times | E990 |
| K10 | Review, as said | — |
| K11 | Review; for the walks, lint F7 `trees walked` | — |
| K13 | Nothing | E1026 |
| K12 | The gate: `run-design-form.sh` | — |

**Decided on 2026-12-27 for K6, K8 and K12, by the design session and not by the owner; theirs to
overrule.** Until this day K8 asked that the code and the design change in one commit, K12 that
`form/` and the real `compose.ridgun` have the same combiners, and K6 that a signature in
`compose.ridgun` equal the one in the source. None of the three was held by anything, and by
2026-12-27 they had come apart: from 2026-12-15, 95 commits changed the `compose.ridgun` of a stage
and none of them a file of the design; of the 38 combiners of `form/stage5` 8 are in the built
stage; no `compose.ridgun` holds a contract.
- **Why K8 changed.** One session writes the code and another the design, and neither touches the
  other's files, so one commit cannot hold both. What the rule is for is that no combiner is built
  that the design does not have. That is a fact of the two texts, not of a commit: the names are
  compared, in the gate.
- **Why K12 lost its second half.** The wiring of a built stage has one home, its `compose.ridgun`
  (law 3). `form/` is the proof that a composition is the language's own, with stand-in types, made
  before a stage is written; kept equal to the built stage afterwards it is a second copy of it.
- **Why K6 changed.** A signature kept in two files to be compared is a fact with two homes; the
  compiler already holds a leaf's signature against its calls. The contract is prose of the design
  and stays there. What is left to check is that every leaf has one.
- **Not chosen.** The design session writing `compose.ridgun` itself (it does not touch the code).
  Making `form/` again from what is built and comparing it for ever (two homes, and the copy would
  be made from the code, so it would say nothing). Leaving the three rules to review (that is what
  was done, and 95 commits passed).
- **How the design comes to say what is built.** The check is written and run as the texts stand.
  Its list of differences is the list of what was built with no design. Each name of it is judged by
  the design session against the laws and then enters the tree or the table of its stage, or is
  taken out of the code. No name enters the design to make the check pass.

**Decided on 2026-12-27 for K2, by the design session; the questions are the executor's, from the
first count of the six composition files (174 of 311 functions compute, 65 are a shape of §5, 72
could not be told by their text).**
- **A function made only of general parts is a leaf**, whatever its form: a combiner joins functions
  of its stage (§4), and a leaf may be written as a line. It stands in a file of leaves.
- **A literal makes a function a leaf, with no exception for a message, a name or a number.** The
  literal goes to the leaf that knows what it means.
- **A node of N is built by the builder of `core` for its form** (10 names them: `core.let`,
  `core.match`, `core.lambda`), and the number a node has before the last leaf of stage 4 numbers it
  (03) is written in those builders and nowhere else. A function that writes `NExpr at 0 …` itself
  holds a literal; one that calls the builder is a join. Not chosen: a second type for a node not
  yet numbered (every type and function of N twice, for one field that one leaf fills).
- **What K2 refuses and what it leaves.** An arm for what is not named: refused (§5, every
  constructor named). A function that calls itself: not K2's, K5 holds it by the knots of the tree.
  `True` or `False` handed on: a constructor, as `KRet` in 13; a flag is K10's. A lambda that holds
  a call inside a call (`arm inner => arm join arm (lower arm kx env) inner`, 13): allowed when it
  holds nothing but calls, since that is a line written inside out; the words of K2 said "only
  hand arguments on" until this day and the design's own trees did not follow them.

**Decided on 2026-12-27 for K3, K4 and K5, by the design session; the questions are the executor's,
from first counts of the calls, by the text and so sizes only (of some 7 100 functions, some 2 200
with more than one caller, about 500 of them called from more than one file; near 580 that call
themselves and as many again in about 120 rings).** The three
rules said "function" and "leaf" as if a stage held nothing else; §4 already says a leaf has
"private helpers of its own file", and §1 that the types of the language stand in the folder of
the stage that makes them. So a folder of a stage holds three kinds of file, and the rules read
each as what it is:
- **`compose.ridgun`**: the combiners. K5 is asked of them: with the calls to the knots taken away
  no cycle is left.
- **A file of types**: types with their operations, whether the type leaves the stage (a tree, a
  type of 03: level 2 of §1) or passes only between its functions (§8 point 5). Any function of the
  stage calls it, and of the stages to its right when the type leaves. It calls no leaf and no
  combiner, and each function of it that another file calls takes or gives a type of the file (what
  only the file itself calls is its inside, as in a file of leaves): both are read by the lint.
  Which files they are is said in the design file of the stage, in one sentence that the lint
  reads, "**Files of types of `FOLDER`:**" with the names in backticks and `;` between. A file
  is in that sentence only when no function of it is a leaf, that is, has a row in the table of
  contracts of the stage: what a join calls is either an operation of a type (the file is in the
  sentence and the function has no row) or a leaf (it has a row and its file is not in the
  sentence). That a file declares a type and calls only files of types is not enough: by that a
  solver or a pass that keeps its state in a type of its own would be a file of types, and K4
  would ask nothing of it (2026-12-27, counted on the text: `solve`, `lowering`, `layout`,
  `owning`, `counts`). A file that holds types and the leaves that compute them is two files
  written as one; the repair is to part them, the type with what reads it into a file of types,
  not to list every reader of the type as shared.
- **A file of leaves.** A function of it that a combiner calls is a leaf: combiners are its only
  callers (K3), one of them (K4). A function no combiner calls is the inside of its file: called
  from that file only, and no rule of this document reads how. A call from one file of leaves into
  another is refused, unless what is called is listed as shared.
- **What this does not hold.** A recursion written by hand inside a file of leaves: K5 does not read
  it, F7 of 01 reads it where it walks a tree, and nothing reads it where a `fold` or an `each`
  would say the same. That is open and not decided here.
- **Not chosen.** K5 over every function (it would refuse the reading of a list inside a leaf, which
  §5 allows: "or a leaf"). K4 over every function with two callers (two leaves of one file that use
  one helper are the inside of that file). The list of shared parts in `compose.ridgun` (§8 said
  so until this day and no file has one: a list of the design kept in the code is K6's fault again).

## 10. What this stops
| The move | Stopped by |
|---|---|
| Copying a function to change one line (plain/tail, x86/ARM64) | §3 "the second use"; K11 |
| A helper called from five places with a flag for each | §3, §6; K10 |
| Each pass with its own recursion, its own fixed point, its own lookup | §2; K11 |
| A context record that grows a field for each new need | §7 "given what it reads"; K6 |
| Logic hidden in the joining (a test, a special case between two calls) | K2 |
| A pass that reaches into another's helpers | K3, K4 |
| Mutual recursion that nobody planned | K5 |
| A fix that adds a call "just here" | §8: the tree is not the writer's to change |

What it does not stop: a leaf that is wrong, or ugly, inside. That is local, found by its own tests,
and rewritten without touching anything else. That trade is the point.

## 11. How a stage is designed with this
Each of `10` to `15` was made this way, and has the same eight sections.
1. Write the types that go in and out (03).
2. **Name its problems.** For each: is it a row of §2? Then the stage uses that part. Is it new and
   general? Then it gets a row and is designed as a part, on the lowest level that can hold it.
3. Write the entry as a `line` of steps, each a name that says what it gives.
4. For each step: one computation on data is a leaf: write its contract. Otherwise it is a combiner:
   choose its shape and name its parts. Repeat.
5. Find what two branches both need. It is shared: state it without the words of either (§3).
6. Draw the tree. Each function is bound to one place or listed as shared; the knots are few.
7. Read each `never` line against the functions beside it: no two own the same rule.
8. Write the joining over empty leaves and build it (`form/`).
9. Only then is a body given to someone to write.
