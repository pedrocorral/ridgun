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
check program                          line: marks → program faults → faults (Out Facts)
├─ marks                               line: calls of L → components → settle over, with mark function L, by settled
└─ program faults                      beside, joined by flat
   ├─ cover                            each Match (sites, as match L) → flat
   │  └─ check match                   line: matrix of L → match faults
   │     └─ match faults               beside: missing values L · useless arms L
   ├─ idle lines                       each dropped line (sites, as dropped L): idle line L → flat
   ├─ safety                           beside, joined by flat
   │  ├─ each Par (sites, as par L): par conflicts L
   │  ├─ each crossing (sites, as crossing L): mutable across L
   │  └─ each function: use after send L
   └─ declarations                     each symbol → flat
      └─ declaration faults            beside: idem rule L · arch rule L · opaque rule L · mut rule L · export rule L

strict program  (its own entry: it reads S)     each file → flat
└─ strict faults                       beside: one leaf for each rule of how the source is written

strict values  (its own entry: it reads T and the facts)     each function of a file no library brought: dropped values L → flat
```
The two strict entries are asked by the driver, and only in strict mode: `strict program` while the
trees of S stand, before stage 4 lets them go, and `strict values` after the marks. No function of
the stage takes the mode. (Decided 2026-12-27 with FINDINGS E989: one entry that read both S and T
kept every tree of S alive until the checks.)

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
| `calls of` | the program | the edges of the call graph: a call, a function taken as a value, a closure made | follows an edge |
| `mark function` | a function, the table so far | the table with this function's marks: what its own body does (the rows of the built-ins it calls, a write to a `mut` field, a call of a value it was given) joined with the marks of what it calls, each `writes` and `sends` carried from the callee's parameter to the argument given | loops; reads the name of a built-in |
| `settled` | the table | how many marks are set (the measure that ends the loop) | — |
| `as match`, `as par`, `as dropped`, `as crossing` | a node | the node as that site, or nothing. A crossing is a call whose row hands a function to a thread | judges the site |
| `matrix of` | a `Match` | its rows and columns; the type of a column is the type on the node | guesses a type from a pattern |
| `missing values` | the rows | nothing, or one diagnostic with one value that no row takes, written as a pattern (Maranget, algorithm I). A row with a condition takes nothing | decides what a pattern matches: `specialise` and `default` do |
| `useless arms` | the rows | a diagnostic at each row that no value reaches after the unconditional rows before it (algorithm U) | the same |
| `idle line` | a dropped line, the facts | a diagnostic when nothing in the line acts (FR-COMP-040 point 2) | decides what acts: the facts say |
| `par conflicts` | a `Par`, the facts | a diagnostic for two lines with no path between them that reach one mutable place, one writing it; a diagnostic that names the locals of a cycle | orders the lines for running (lowering does) |
| `mutable across` | a crossing, the facts | a diagnostic when the function handed over takes or captured a value of a mutable type (FR-COMP-037, the safety rule) | lists the built-ins that cross: their row says |
| `use after send` | a function, the facts | a diagnostic at each use of a local after it was sent, pointing at the send; after a `Match`, what any arm sent is sent | — |
| `idem rule`, `arch rule`, `opaque rule`, `mut rule`, `export rule` | a symbol | the diagnostics of that one rule, from its `Attrs` and `Sig` | reads another rule's attribute |
| `dropped values` | a function of T, the rows, the facts | a diagnostic at each line that is not the last, acts, gives a value and is not a `Discard` (FR-COMP-040 point 3) | decides what acts: the facts say |
| the strict rules | a file of S | the diagnostics of that one rule of writing | parses again; reads tokens or text |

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
