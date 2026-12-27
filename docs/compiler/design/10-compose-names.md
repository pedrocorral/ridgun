---
id: DESIGN-COMP-10
title: The composition of stage 4 — reading names, worked out to the function
status: accepted
related: [ADR-0047, ADR-0031, ADR-0028, FR-COMP-014, DESIGN-COMP-04, DESIGN-COMP-09]
read_when: Before writing any function of the reader of names; as the model for the composition file of another stage.
---
# 10 — Stage 4 composed: reading names

This is `front/meaning/compose.ridgun` as a document: the general parts it rests on, the tree, the
combiners, the contracts of the leaves. It is the first stage worked out under 09, chosen because it is the hardest to put in that
form: it searches, it has three trees inside each other, and it is where the present code has the
most guesses (seven guards in a row in `rd read callee`). §7 says what the exercise changed in 04
and in 09.

## 1. The general rule the whole stage rests on
One sentence, with no exception in it:

> **A segment is a head followed by the operands given to its value. The head is the reading from
> the first item that uses the most words of a name.**

A *reading* is a path in the trie of templates along the items: a `Word` edge takes a bare word of
that spelling; a hole takes a value. Everything the present reader treats as a case is this rule with
other **data**:

| What is written | Why the rule already covers it |
|---|---|
| `add 3 to 5` | the path `Word add, Hole, Word to, Hole` |
| `3 add to 5`, `xs map f` | the same symbol is in the trie under its subject form (`_ add to _`): an entry, not a case |
| `e -> add to 5` | the segment whose first part is `e` (`Cut`): the pipe gives the subject, the trie does the rest |
| `Some x`, `Circle r` | a constructor is a template |
| `pi`, a name of no operands | a template of words only |
| `xs map to upper`: a name given as a value | a hole filled by a path of `Word` edges only |
| `f x y` with `f` a local; a lone value | the reading with **zero** words: the first item is the head. It loses to every named reading, by the same "most words" |
| `(g x) y`, a call followed by more items | the operands after the head are given to its value |
| `m.name …` (ADR-0028) | the same search in the trie of module `m`: an argument, not a case |
| a word of the language that takes all that follows (the negation) | a hole of kind `Rest` in the template of that built-in, in the registry's data |
| `not empty xs` with `not empty` declared | more words wins |
| two names fit with the same number of words | no winner: an ambiguity, reported with both templates |

So the search has no clause for a name, no order of tries, and no knowledge of what a built-in is.
The examples of ADR-0031 and FR-COMP-014 are its golden tests. **If one of them cannot be derived
from the sentence above and the data of the templates, that is brought to the owner as a question
about the rule. It is not answered with a clause.**

## 2. The types that pass inside the stage
```
type Env      = scope: Scope, locals: Locals, self: Sym   -- every field is read by most functions
type Part     = Written SExpr | Cut MarkTree              -- an item as written, or one already cut at its marks
type MarkTree = Seg [Part]                                -- no mark inside: one segment
              | Op Operator MarkTree MarkTree             -- `a + b`
              | Pipe MarkTree [SExpr]                     -- `a -> …`: the left side, the items after
type Item     = Bare String Bool | Value                  -- a word that may be a word of a name (and: is it a local); anything else
type Fill     = At Int | Whole Int Int TrieEnd | Rest Int -- a hole filled by item i; by the name written in items i..j; by all from i
type Reading  = end: TrieEnd, words: Int, fills: [Fill], next: Int
type Head     = Named Reading | First | NoHead
type PipeForm = Into | Bind SExpr | Drop | Alternatives [SArm]   -- what follows `->`: a name, or a form of the language
type Statement = Binds SExpr SExpr | Gives SExpr          -- `v = e` and `e -> v` are both `Binds`
```
A local is known, while reading, by the place of the word that binds it; `number locals` gives the
dense numbers at the end. No counter is carried.

## 3. The types with their operations (callable from anywhere in the stage)
| File | Type | Operations |
|---|---|---|
| `template` | `Trie` | `readings : Trie, [Item] => [Reading]` — every path from the first item; pure search on data |
| `scope` | `Scope` | `trie for : Scope, Maybe ModuleWord => Trie`; `declarations of : Scope, TrieEnd => Out Callee` — the tiers of ADR-0031 rule 1, written once |
| `locals` | `Locals` | `bind`, `find`, `has` |
| `core` | N | one builder for each node of N: `call`, `apply`, `ref`, `match`, `let`, `then do`, `lambda`, `text`, `function of clauses` … Each takes parts already read and gives a node. A builder decides nothing |
**Shared inside the stage:** `classify` and `pick head`. Finding the head of a row is one rule,
whether the row is an expression or a pattern. Both call it, and it knows neither (09 §6).

**Files of types of `front/meaning`:** `alternatives`; `locals`; `results`; `symbols`; `types`.
(Read by the lint, 09 §9. As the text of 2026-12-27 stands; a file that holds a type and leaves is parted first and its file of types comes in then.)

## 4. The tree
`⟲` marks a knot (09 §3). Leaves are marked `L`; operations of a type by their file.
```
read program                                   each function, gather
└─ read function                               line
   ├─ read clause          (each clause)       line
   │  ├─ head items                     L
   │  ├─ read patterns                         fold: the locals grow
   │  │  └─ read pattern ⟲                     choose on the kind of S
   │  │     ├─ word pattern             L
   │  │     ├─ literal pattern          L
   │  │     ├─ name pattern                    line: classify → pick head → parts each ⟲ → core
   │  │     └─ tuple, list, as patterns        each part ⟲ → core
   │  └─ read expr ⟲                           choose on the kind of S
   │     ├─ read row                           line
   │     │  ├─ cut at marks             L
   │     │  └─ read marks ⟲                    choose on the three kinds of MarkTree
   │     │     ├─ read segment                 line
   │     │     │  ├─ classify           L      (each part)
   │     │     │  ├─ pick head                 line: scope.trie for → template.readings → best reading L → scope.declarations of
   │     │     │  └─ read call                 line: fills of L → each read fill (choose: part ⟲ · core.ref · rest ⟲) → gather → apply L
   │     │     ├─ read operator                line: both sides ⟲ → operator callee L → core.call
   │     │     └─ read pipe                    line: pipe form L → choose: Into → read marks ⟲ (the left side as first part) · the three forms → core
   │     ├─ read block                         fold: the locals grow
   │     │  └─ read statement                  line: statement form L → choose → core.let · core.then do
   │     ├─ read options                       each arm: patterns, condition ⟲, result ⟲ → core.match
   │     ├─ read lambda                        line: read patterns → body ⟲ → core.lambda
   │     └─ read text, read tuple, read list, read index, read sub, read with, read quota, read par  each part ⟲ → the builder of that form
   ├─ core.function of clauses
   └─ number locals                     L
```
Three knots: expressions, patterns, mark trees: one for each tree read. In `form/stage4.ridgun` the
leaf `apply` is the builder `call of`.

## 5. The combiners, as compiled
`form/stage4.ridgun` holds every combiner of the tree over empty leaves and builds with
`ridgunc check` (1.1.68). The flowing value is the first parameter; the environment follows.
```ridgun
fn :: read program [Body] Env => Out [NFn]
      read program bodies env =  bodies each (b => read function b env) -> gather

fn :: read clause SClause Env => Out NArm
      read clause c       env =  head items c env -> then (items => read patterns items env) -> then (b => read result c b)

fn :: read expr SExpr         Env => Out NExpr
      read expr (SRow es)     env =  cut at marks es -> then (tree => read marks tree env)

fn :: read marks MarkTree      Env => Out NExpr
      read marks (Seg parts)   env =  read segment parts env
      read marks (Oper op a b) env =  read operator op a b env
      read marks (Pipe a after) env =  read pipe a after env

fn :: read segment [Part] Env => Out NExpr
      read segment parts  env =  parts each (p => classify p env) -> pick head env -> then (h => read call h parts env)

fn :: pick head [Item] Env => Out Head
      pick head items  env =  readings (trie for env items) items -> best reading items -> then (h => declarations of h env)

fn :: read call Head [Part] Env => Out NExpr
      read call h    parts  env =  fills of h each (f => read fill f parts env) -> gather -> give (ops => call of h ops)
```
`read expr` and `read pattern` have one clause for each kind of S, none a catch-all. `read block` and
`read patterns` hand the locals on from one statement or pattern to the next.

## 6. The leaves and their contracts
| Leaf | Takes | Gives | Never |
|---|---|---|---|
| `head items` | the row left of `=`; the template of the clause's own symbol | the items that stand in its holes; a diagnostic where a word of the template is not in its place | looks up any other name |
| `word pattern` | the locals; a word and its place | the locals with it bound, and the pattern; a diagnostic if this pattern already bound it | decides whether a word is a constructor (the kind of S did) |
| `literal pattern` | a literal of S | the pattern | converts between number types (stage 5 does) |
| `cut at marks` | the items of a row; the table of marks | the mark tree, by the levels and sides of the table; a diagnostic for a mark without its operand | reads a word; knows any declared name |
| `word operator first` (in the reading of a run) | an item, the items after it, the scope | the operator, where the item spells a word operator of the table and no reading from it takes its word (04, "Reading one row", point 1) | takes a word that a reading of a name takes |
| `join operators` | the operands and the operators of a row, marks and words | one tree, by the levels and the joins of the table; a diagnostic for two operators of one level that join neither way | names an operator: the table is its only source |
| `classify` | the locals; one part | `Bare w is-local` for a bare word not in parentheses, `Value` for all else | asks the scope; opens a group |
| `best reading` | the readings from the first item; the items | the one with the most words; `First` when there is none and the first item is a value; a diagnostic that names both templates when two with the most words differ; a diagnostic that names the template when all its words are here in other places | prefers by tier, by order of declaration, or by kind of name |
| `operator callee` | an operator; the scope | the symbols declared for it, as a `Callee` | chooses among them (stage 5 does, by types) |
| `pipe form` | the items after `->`; the locals | which of `Into`, `Bind`, `Drop`, `Alternatives` it is | reads the left side; this is the one home of that rule of FR-COMP-014 |
| `statement form` | one statement of S | `Binds pattern value` for `v = e` and for `e -> v`; `Gives e` | reads the value |
| `apply` | the head read; the operands after it | `core.call`, or `core.apply` of it when operands follow | judges whether the value can be applied (stage 5 does) |
| `number locals` | an `NFn` with locals known by place | the same with dense numbers, and the count | renames anything else |

Every leaf is a function of written values to values: each has its own tests with hand-made inputs,
and none needs a file, a program or another leaf to be run.

## 7. What working this out changed
**In 04 (the algorithm).**
1. The search no longer reads operands. `classify` says, without opening anything, whether an item
   can be a word or is a value; the search runs on that; the operands are read **after** the head is
   chosen, each once. So there is no memo and no backtracking over nested expressions.
2. Steps 5, 6 and 7 of "Reading one row" (no reading; what is left; the pipe) were three rules. They
   are consequences of the one sentence of §1.
3. A hole has a kind in the data of its template (`One`, `Rest`). This replaces a rule for one name.

**In 09 (the rules of composition).**
4. Two kinds of function were not enough. A stage also rests on **types with their operations** (the
   trie, the scope, the locals, the builders of N): level 2 of 09 §1.
5. "One caller" was too strong. `classify` and `pick head` serve expressions and patterns, and that
   is the design working, not a fault. 09 §6 now says: a function is bound to one place, or it is
   general and knows none of its callers; nothing between.

**Decided here:**
- No word of a built-in takes all that follows by a rule of the reader. A built-in is a declaration
  (03 §2); a last parameter written `T...` takes the rest, for a built-in as for any function. `echo`
  with several values is declared so.
- A constructor with parts takes parentheses where several patterns stand in a row (the head of a
  clause), and none where one pattern stands alone (an alternative): the language as it is.
- `pipe form` is the one home of "bound or called after `->`". The rule is FR-COMP-014 point 3: the
  word is called when a name of the scope has a template that begins with a slot followed by that
  word, or when it is a field of the scope; a local is never one; else it is bound. Whether the word
  is written again later does not matter, nor whether the call would be whole: a template with more
  words counts, and the call that lacks them is an error (the installed compiler binds there). (ADR-0031 leaves it out; an earlier text of this file said
  the rule was not written.)

## 8. How this stage is judged
By the seven questions of the stone, on §1 (is the rule general?), §4 (is it a tree; are the knots
only the three?) and the `never` column of §6 (does each rule of the language have one home?).
