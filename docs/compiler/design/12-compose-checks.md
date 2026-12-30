---
id: DESIGN-COMP-12
title: The composition of stage 6 — the checks, worked out to the function
status: accepted
related: [ADR-0047, ADR-0040, ADR-0044, ADR-0041, FR-COMP-035, FR-COMP-037, FR-COMP-040, FR-COMP-046, DESIGN-COMP-STONE, DESIGN-COMP-05, DESIGN-COMP-09]
read_when: Before writing or changing a check of cover, of what a function does, of safety between threads, of a declaration, or of strict mode.
---
# 12 — Stage 6 composed: the checks

This is the second half of `front/check/compose.ridgun`. Its joining is compiled:
`form/stage6.ridgun` builds with `ridgunc check` (1.1.68).

## 1. The general rule the whole stage rests on
> **A check asks a question of T and gives diagnostics. It changes nothing and reads no other check.
> What several checks need about the whole program is found once, before them, and handed to them.**

So the stage is two steps: the facts of the whole program (what each function does), then every check
beside the others. Adding a check is adding one line beside; removing one touches nothing else.
| What must be refused | Why the rule already covers it |
|---|---|
| A value no clause takes; a clause no value reaches (ADR-0040, ADR-0044) | one check on each `Match`: clauses, alternatives and guards are all `Match` (03), so there is one place |
| A line whose value nothing uses and that does nothing (FR-COMP-040) | a check on each dropped line, given what each function does |
| Two `\|\|` lines that write one place; code that holds a `mut` value on another thread (FR-COMP-037) | checks on each `Par` and on each call whose row hands a function to a thread, given the same facts |
| A value used after it was sent | a check on each function |
| `idem`, `arch`, `opaque`, `mut`, exports wrongly declared | one rule for each, beside the others, on each symbol |
| "What does this function do?" asked by five readers | answered once: `marks`, one fixed point for all the marks together |

## 2. The types that pass inside the stage
```
type Marks = acts: Bool, waits: Bool, writes: Set of parameters, sends: Set of parameters   -- one lattice; `pure` is its bottom
type Facts = by symbol: Loci Marks
type Rows  = the matrix of a Match: one row for each arm (its patterns, and whether it has a condition),
             one column for each matched value with its type
```
All the marks are one value with one `join`, so there is one loop for them, not one for each.

## 3. The general parts it rests on
| Level | Part | Used here for |
|---|---|---|
| 1 | `each`, `flat`, `beside`, `faults` (diagnostics beside a value) | every combiner |
| 1 | `common/graph`: `components`; **`settle over … with … by`** (the least table over the components, callees first) | the marks; the cycle among the lines of a `Par` |
| 1 | `sites` of the walk family: every node for which a selector gives something | finding every `Match`, every `Par`, every dropped line |
| 2 | The matrix of patterns: `specialise`, `default`; the constructors of a type, from its symbol | cover. Lowering builds its decision trees with the same two functions (06) |
| 2 | The table of built-ins: the columns "acts", "may wait", "hands to a thread" | the seeds of the marks; where a thread is crossed |
| 2 | `Type`: whether it holds a `mut` field at any depth | safety |
| 2 | T with `kids`; the symbols with their `Attrs` | every check |

## 4. The tree
No knot. `L` marks a leaf.
```
check program                          line: functions signed L → beside, joined by flat: declaration rules L · opaque rules L · clauseless rules L · tensor faults L · arch faults L · text faults L · thread faults L · line faults L · each function: function faults → faults (Out Facts)   (with catalog of L, program facts L, naming of L, local written L, source shown L; program facts is given function asks L, and line faults is given line places L, which it asks for each function it judges; stage 7 asks line places L again for each function it lowers, and nothing keeps the places between the two)
└─ function faults                     beside, joined by flat: match faults L · idle lines L · untold lines L

strict program  (its own entry: it reads S, and N for the depth of a call)     each file of own trees L (10): strict faults L; each function of own functions L: deep calls L → flat

strict values  (its own entry: it reads T and the facts)     each function of own functions L: dropped values L → flat
```
The tree as built (2026-12-27, from the joins of `front/check/compose`): each check is one leaf
that asks T and the facts and gives what it says. What the tree drew under them until this date
(`marks`, `cover` with `check match`, `safety` with its three walks, `declarations` with one leaf
for each rule) is the inside of those leaves' files, and no compose file held those names.
`check program` still computes as it joins (it makes the two namings and four functions it hands
on): K2, owed.

The two strict entries are asked by the driver, and only in strict mode: `strict program` while the
trees of S stand, before stage 4 lets them go, and `strict values` after the marks. No function of
the stage takes the mode. (Decided 2026-12-27 with FINDINGS E989: one entry that read both S and T
kept every tree of S alive until the checks.)

As built in 1.1.68.192, each entry takes what it reads and no more: `strict program rows trees`
gives the diagnostics of the writing, and `strict values rows files facts functions` those of the
values that lines drop. The driver's line asks the first at the end of the reading of the files,
before any function is typed, and the second in stage 6 (15, *The declaring of stage 4*). The
executor's measure of the change, over the sources of the compiler: the text of stages 2 to 9 the
same to the byte; the peak of memory up to stage 7, 698 740 KB before and 450 408 after; up to
the module for LLVM, 698 676 and 683 564.

**Inside `strict faults`** there is one function for each rule of writing, and the leaf is their
sum over the items of a file:
- `item signature diags`, the signatures, with two rules: `underscore diags` (a word of the name
  written with `_`, said at the word) and `result diags` (the outputs written as one group in
  parentheses, or as one tuple with commas);
- `lone choices`, a choice of one line, `| otherwise => e`, at its place in the body of a clause;
- `clause alternatives`, a clause whose body is alternatives on the tuple of its parameters that
  clauses can say (FR-COMP-038, Alternatives 12), said once at the body.

## 5. The combiners, as compiled
```ridgun
fn :: check program Program => Out Facts
      check program p       =  marks p -> (facts => faults (program faults p facts) facts)

fn :: marks Program => Facts
      marks p       =  calls of p -> components -> settle over (no facts p) with mark function by settled

fn :: program faults Program Facts => [Diag]
      program faults p       facts =
        || cover p            -> a
        || idle lines p facts -> b
        || safety p facts     -> c
        || declarations p     -> d
        flat [a, b, c, d]

fn :: cover Program => [Diag]
      cover p       =  program sites p (as match) each check match -> flat

fn :: match faults Rows => [Diag]
      match faults rows =
        || missing values rows -> a
        || useless arms rows   -> b
        flat [a, b]
```
The `||` lines are the language saying what the design says: these do not depend on each other.

## 6. The leaves and their contracts
| Leaf | Takes | Gives | Never |
|---|---|---|---|
| `mark function` | a function, the table so far | the table with this function's marks: what its own body does (the rows of the built-ins it calls, a write to a `mut` field, a call of a value it was given) joined with the marks of what it calls, each `writes` and `sends` carried from the callee's parameter to the argument given | loops; reads the name of a built-in |
| `as match`, `as dropped` | a node | the node as that site, or nothing | judges the site |
| `idle line` | a dropped line, the facts | a diagnostic when nothing in the line acts (FR-COMP-040 point 2) | decides what acts: the facts say |
| `idem rule`, `arch rule` | a symbol | the diagnostics of that one rule, from its `Attrs` and `Sig` | reads another rule's attribute |
| `dropped values` | a function of T, the rows, the facts | a diagnostic at each line that is not the last, acts, gives a value and is not a `Discard` (FR-COMP-040 point 3) | decides what acts: the facts say |
| `program facts` (`marks`) | the rows, the functions | the facts: for each function what its body does joined with what it calls does, settled over the components of the call graph | says a fault |
| `naming of`, `local written`, `source shown` (`wording`) | the rows or the texts of the files, a function, a local or a node | how the diagnostics of a function write its symbols, its locals and its holder; a local by the word written where it is bound; a node as it is written in its file | make a diagnostic |
| `declaration rules` (`declarations`) | the rows, the signatures, the catalog | the faults of every declaration, each rule from its `Attrs` and `Sig` | reads a body |
| `opaque rules` (`declarations`) | the same, the functions | a constructor or a field of an opaque type used by a function of another module; an `expand type` of it declared in another module (FR-COMP-025) | — |
| `clauseless rules` (`declarations`) | the rows, the functions | a function declared with its signature and no clause below it | — |
| `match faults` (`cover`) | a function, the catalog, the places of its variants | for each `Match`: one diagnostic with one value that no row takes, written as a pattern (Maranget, algorithm I; a row with a condition takes nothing), and one at each row that no value reaches after the unconditional rows before it (algorithm U); the type of a column is the type on the node | decides what a pattern matches: `specialise` and `default` do; guesses a type from a pattern |
| `idle lines` (`marks`) | the rows, the facts, a function | a diagnostic at each line before the last that gives a value and in which nothing acts (FR-COMP-040 point 2) | decides what acts: the facts say |
| `untold lines` (`marks`) | the rows, the facts, a function | a diagnostic at each line with no `-> ()` whose value is of a type the registry says a line does not leave with no word (`Result`; FR-COMP-014 point 4) | names the type: the registry says |
| `tensor faults` (`tensors`) | the rows, the functions, how things are written | what is said of the elements and the shapes of tensors | changes T |
| `text faults` (`texts`) | the rows, the signatures, the functions | what is said of values a text is asked of and that have none | changes T |
| `arch faults` (`processors`) | the rows, the signatures, the functions | what is said of the functions written for one processor | reads the target of the build |
| `thread faults` (`safety`) | the rows, the signatures, every function with its flows settled, the functions to say of | two lines of a `Par` with no path between them that reach one mutable place, one writing it, and the locals of a cycle; a function handed to a thread that takes or captured a value of a mutable type (FR-COMP-037); each use of a local after it was sent, pointing at the send (after a `Match`, what any arm sent is sent) | orders the lines for running (lowering does); lists the built-ins that cross: their row says |
| `strict faults` (`strictness`) | the marks, a file of S | the strict rules of that file: its signatures, and the bodies of the clauses of each function | parses again; reads tokens or text |
| `own functions` (`strictness`) | the files loaded, the functions | the functions of the files that no library brought | — |
| `deep calls` (`strictness`) | the rows, the function as a diagnostic says it, a function of N | a diagnostic for each line of calls three deep inside a call, at the first call that has them (FR-COMP-051); an operand a pipe gave adds no level (`nfn_piped`) | says one line of calls twice |
| `line places` (`placing`) | the rows, the facts, a function of T | for each node, the `\|\|` lines computed before it, and those the code after it may still need (05, the place of each `\|\|` line) | computes a line on a way that does not use it |
| `line faults` (`meetings`) | the rows, the facts, how a function is said, the places of the lines of a function, the functions | what is wrong in their `\|\|` lines (05, the refusals), and in the calls that give a function to one whose lines ask something of it | places a line |
| `function asks` (`meetings`) | the surroundings of a function: the rows, the facts so far, the function | what it asks of the functions it is given: what its own `\|\|` lines ask of them, and what the functions it hands them on to ask | says a fault |
| `step waits` (`marks`) | the graph of calls, the facts of the rows, a function of T | for each node that makes an agent, whether its step may wait: the marks of the nodes of the step, joined | sets a mark |

**Operations of types that a join asks** (2026-12-27). Each had a row here while its file held leaves too; the file is one of types now (09 §9), so its contract is its header in the code. What each takes and gives, as the row said it:
- `calls of` (front/check/deeds): takes the program; gives the edges of the call graph: a call, a function taken as a value, a closure made.
- `functions signed` (front/check/typed): takes the signatures, the functions of T; gives those whose signature was read whole: one read in error was said where it is written, and what a check would say of it rests on that reading.
- `catalog of` (front/check/matrix): takes the rows, the signatures; gives what the matrix knows of the types: the variants of each, their parts, what a member of a union holds, the type of lists, what tells whole the values of a type held as a word or a block.

## 7. What working this out changed
**In 05.** The marks are one lattice and one fixed point, not five. The fixed point is not written
in this stage: it is `settle over`, the general part that 06 uses for parameter modes and the order
of inlining. Finding "every `Match`", "every `Par`", "every dropped line" is one function, `sites`.
The safety rule of FR-COMP-037 for code that reaches another thread has its own leaf.
**In 09.** `settle over` gets its row; `sites` joins the walk family; `faults` joins `Out`.

**Decided here:**
- The written `-> ()` is a node: `Discard e` in N and in T (03). `Drop` stays the conversion the types
  ask for at a result (11). The strict rule of FR-COMP-040 point 3 reads T: a line that is not the
  last, acts, gives a value, and is not a `Discard`.
- Use after send stays a leaf: it has one user (09 §3). A second check that needs its walk makes the
  walk a general part in that change.
