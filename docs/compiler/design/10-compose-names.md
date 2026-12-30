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
type Part     = InS SExpr | InPipe NExpr | InN NExpr      -- a part of a run: an item as written, in S; or a value already read, in N: the one a pipe gives, or any other
type MarkTree = Seg [Part]                                -- no mark inside: one segment
              | Op Operator MarkTree MarkTree             -- `a + b`
              | Pipe MarkTree [SExpr]                     -- `a -> …`: the left side, the items after
type Item     = Bare String Bool | Closed [String] | AfterPipe | Value
                                                          -- a word that may be a word of a name (and: is it a local); words in parentheses that are a whole name;
                                                          -- the value a pipe gives, which a constructor written after it takes too; anything else
type Segment  = seg_value: NExpr, seg_parts: [Part], seg_items: [Item], seg_item: Item
                                                          -- a segment read, and the item its value is to a name written after it
type Along A  = al_made: [A], al_parts: [Part], al_items: [Item]
                                                          -- what a walk along a run has made, and the parts and items still to read
type Templates = tpl_root: TrieNode, tpl_signs: TrieNode, tpl_piped: TrieNode, tpl_names: KeyMap String [Placed]
                                                          -- the tree of names, that of operators, and that of the constructors by what stands after their first part
type Fill     = At Int | Whole Int Int TrieEnd | Rest Int -- a hole filled by item i; by the name written in items i..j; by all from i
type Reading  = end: TrieEnd, words: Int, fills: [Fill], next: Int
type Head     = Named Reading | First | NoHead
type PipeForm = Into | Bind SExpr | Drop | Alternatives [SArm]   -- what follows `->`: a name, or a form of the language
type Statement = Binds SExpr SExpr | Gives SExpr          -- `v = e` and `e -> v` are both `Binds`
```
A local is known, while reading, by the place of the word that binds it; `number locals` gives the
dense numbers at the end. No counter is carried.

**A constructor takes nothing written before it** (FR-COMP-014 point 1; FINDINGS E1037,
2026-12-27). The fact is in the data and no reader asks it: the form of a constructor with its
first part in front is entered in a tree of its own, `tpl_piped`, and a reading goes into that
tree only for an item `AfterPipe`, the value a `->` gives for as long as no name has taken it
(`InPipe` among the parts, `seg_item` of a segment). So `x -> Has` is read, `1 Has` and `k Has`
find no reading and are said by `misplaced constructor`, and a pattern and an expression read
alike with no condition in either. `Part`, `Item`, `Segment` and `Templates` above are as written
in the text of that change; the other types of this block are as designed.

## 3. The types with their operations (callable from anywhere in the stage)
| File | Type | Operations |
|---|---|---|
| `template` | `Trie` | `readings : Trie, [Item] => [Reading]` — every path from the first item; pure search on data |
| `scope` | `Scope` | `trie for : Scope, Maybe ModuleWord => Trie`; `declarations of : Scope, TrieEnd => Out Callee` — the tiers of ADR-0031 rule 1, written once |
| `locals` | `Locals` | `bind`, `find`, `has` |
| `core` | N | one builder for each node of N: `call`, `apply`, `ref`, `match`, `let`, `then do`, `lambda`, `text`, `function of clauses` … Each takes parts already read and gives a node. A builder decides nothing |
Finding the head of a row is one rule, whether the row is an expression or a pattern. Both ask
it, and it knows neither (09 §6). (Until 2026-12-27 this paragraph named two shared functions,
`classify` and `pick head`, that no file holds; the shared leaves as written are in the
sentence below, which the lint reads.)
A constructor is a head only where it stands before all it takes, in a pattern and in an
expression alike (FR-COMP-014 point 1; the owner, 2026-12-27; FINDINGS E1037; §2 says how).

**Files of types of `front/meaning`:** `alternatives`; `core`; `declare`; `files`; `locals`; `piecing`; `reading`; `refusing`; `results`; `scope`; `signing`; `spelling`; `symbols`; `template`; `types`.
(Read by the lint, 09 §9. As the text of 2026-12-27 stands; a file that holds a type and leaves is parted first and its file of types comes in then.)

**Shared inside `front/meaning`:** `best reading`; `field named`; `join operators`; `mask alone`; `misplaced constructor`; `no reading`; `pattern callee`; `run starts`; `unread binding`.

## 4. The tree
`⟲` marks a knot (09 §3). Leaves are marked `L`; operations of a type by their file.
```
read program                                                                                      line: function reader · texts asked L · read reached L
   function reader                                                                                choose, line, fold: list type of L · form syms L · shared by module L · section trie put L · program trie L · read function · broken program L
      read function                                                                               choose, line, each: clause vars L · no locals L · slots of row L · param places L · clauses of decl L · read clause · duplicates said L · decl spelled L · bundle notes L · number locals L · function of clauses L · arms merged L · held in L · says L · broken promise L · unread function L
         read clause                                                                              choose, line: clause refused L · head items L · items of decl L · read patterns · read arm · sequence bound L · holes in L
            read patterns                                                                         line: pattern list · binding of L
               pattern list                                                                     line: bounds read L · read pattern ⟲
                  read pattern ⟲                                                                  line: pattern form L · pattern read
                     pattern read                                                               choose, line: word pattern L · pattern run · pattern of row · read pattern ⟲ · literal pattern L · text pattern L · pattern list · list pattern L · says L · list whole L · tensor pattern
                        pattern run                                                             choose, line: pieces L · dotted pattern · pattern in scope · pattern refused L · broken promise L
                           dotted pattern                                                       choose, line, each: path of L · readings from L · pattern item L · run in error · dotted unread L · pattern reading · misled said L
                              run in error                                                      line: pattern list · says L
                              pattern reading                                                   line, each: best reading L · pattern item L · templates of L · pattern lead
                                 pattern lead                                                   choose, line: pattern fills · lookup callee L · pattern callee L · ctor pattern L · pattern alone
                                    pattern fills                                               line: bounds read L · fill pattern
                                       fill pattern                                             choose, line: run item at L · read pattern ⟲ · declarations of L · stage said L · pattern callee L · item span L · pattern refused L · broken promise L · constructor bare L
                                    pattern alone                                               choose, line: shape written L · tensor pattern · part alone
                                       tensor pattern                                           line: size patterns L · shape head · tensor itself · shaped of L
                                          shape head                                              line: stage said L · tensor head L
                                          tensor itself                                         choose, line: read pattern ⟲ · named tensor L · says L · shape pattern ended L
                                       part alone                                               choose, line: lone part L · word pattern L · read pattern ⟲ · run in error · constructor unknown L · part followed
                                          part followed                                         choose, line: misplaced constructor L · run in error · part following L
                           pattern in scope                                                     choose, line, each: readings from L · pattern item L · pattern alone · pattern reading
                        pattern of row                                                          line: pieces piped · pattern piped
                           pieces piped                                                           line: cut at marks L · pipe pieces L · signed numbers L
                           pattern piped                                                        choose, line: join operators L · joint pattern L · pattern pieces · pattern refused L · pipe in pattern L
                              pattern pieces                                                    line, fold: pattern piece
                                 pattern piece                                                  choose: pattern run · place of run L
            read arm                                                                              line: read expr ⟲ · below pattern L
               read expr ⟲                                                                        choose, line, each: literal L · read word · read row · par lines in L · read par · read block · read options value · fresh node L · refused L · text built · read lambda · mask alone L · read along · env with locals L · block start L · read guards · read with · read quota · broken promise L · made tensor · filled tensor · agent named L · agent read
                  read word                                                                     choose, line: elements named L · read letters · fresh node L · read row
                     read letters                                                               line: read expr ⟲
                     read row                                                                   line: unformed L · pieces piped · read piped
                        read piped                                                              line, fold: read after pipe · read flat
                           read after pipe                                                      choose, line: pipe form L · read into · bind in expression · fresh node L · read alternatives
                              read into                                                         choose, line: piped to L · read flat · given by pipe L · refused L · piped often L
                                 read flat                                                      line: read pieces · join operators L · joint value L
                                    read pieces                                                 each, fold: read piece · lead operand L
                                       read piece                                               choose, each: read parts · held part L · lead operand L
                                          read parts                                            line, each: classify L · masks taken · pipe placed L · read run
                                             masks taken                                        each: part masked
                                                part masked                                     choose, line: mask of L · refused L · mask alone L · selector of L · part value · masked L · selected L
                                                   part value                                   choose: read expr ⟲
                                             read run                                           line: settled L · part of run · suffixes ended L
                                                part of run                                     choose, line: run starts L · typed suffix · part span L · says L · closed tie L · operands applied L · operands from · head segment ⟲
                                                   typed suffix                                   choose, line: width written L · width of · width suffix L · says L · broken promise L
                                                      width of                                    line: stage said L · element type L
                                                   operands from                                choose: settled L · operand taken
                                                      operand taken                             choose, line: run starts L · head segment ⟲
                                                         head segment ⟲                           choose, line: part pieces L · dotted segment · chained · named segment
                                                            dotted segment                      choose, line: path of L · dotted lead · segment refused L · part span L · misled said L
                                                               dotted lead                      choose, line: readings from L · segment refused L · part span L · dotted unread L · best reading L · templates of L · read lead
                                                                  read lead                     choose, line: rest fill L · read rest call · read call · first value · value item L · segment refused L · part span L
                                                                     read rest call             line, each: parts span L · parts placed L · lookup callee L · given fills L · read fill · operand trie L · operands from · rest operands L
                                                                        read fill               line: fills under L · fill value
                                                                           fill value           choose, line, each: part at L · first value · part span between L · named value L · fill items L · fresh node L · spans of L · refused L · broken promise L · declarations of L · called whole L · touching L · stage said L
                                                                              first value       choose, line: local word L · word node · word reads L · read expr ⟲
                                                                                 word node      choose: word meant · reads held L · node by types L · meaning told L · env with locals L
                                                                                    word meant  choose, fold: fresh node L · local put L · read expr ⟲ · env with locals L
                                                                     read call                  each: parts span L · parts placed L · lookup callee L · read fill · operand trie L · called with L · first touching L
                                                            chained                             choose: settled L · name taking
                                                               name taking                      choose, line: path taken L · readings from L · subject in module · segment refused L · misled said L · subject in scope
                                                                  subject in module             choose, line: subject in scope · best reading L · templates of L · taken by name
                                                                     subject in scope           choose, line: readings from L · subject unread L · best reading L · templates of L · taken by name
                                                                        taken by name           choose: read lead
                                                            named segment                       choose, line: module named by L · module segment · chained · segment refused L · part span L · misled said L · segment in scope
                                                               module segment                   choose, line: module trie L · past module L · module lead · readings from L · segment refused L · part span L · misled said L
                                                                  module lead                   choose, line: other order L · templates of L · segment refused L · part span L · misled said L · best reading L · read lead
                                                               segment in scope                 choose, line: readings from L · unseen segment · best reading L · part span L · templates of L · lead from scope
                                                                  unseen segment                choose, line: module named by L · module segment · segment refused L · part span L · misled said L · not imported · unnamed lead
                                                                     not imported               choose, line: fullest L · readings from L · unnamed lead · segment refused L · part span L · arrives not L
                                                                        unnamed lead            line: no reading L · part span L · templates of L · lead from scope
                                                                           lead from scope      line: read lead
                              bind in expression                                                choose, line: word item L · read into · refused L · word unpiped L
                              read alternatives                                                 line, each: alternative arm · spread match L
                                 alternative arm                                                line, each: option pattern · named alike L · arm guarded · option scope L
                                    option pattern                                                choose, line: says L · wild option L · wild bound L · option read
                                       option read                                                choose, line: wild bound L · read pattern ⟲ · binding of L
                                    arm guarded                                                 choose, line: read expr ⟲
                  read par                                                                      choose, line: valued lines L · par tuple · read served · par line parts L
                     par tuple                                                                  line, each: fresh node L · line var L · read expr ⟲ · par binds L · line pat L
                     read served                                                                line, each: named lines L · line name L · pattern list · binding of L · served by lines · woven L · below pattern L
                        served by lines                                                         line, each, fold: below statement · read expr ⟲ · read statements ⟲ · fresh node L · par binds L
                           below statement                                                        choose, line: statement form L · below bound · pipe form L
                              below bound                                                         choose, line: assign form L · below word L · word given L · writes elements L · let items · below pattern L · below mutable L
                                 let items                                                        line: says L · parenthesized left L · let parts
                                    let parts                                                     choose, line: bounds read L · binding of L · let item · left pattern
                                       let item                                                   choose, line: left pattern
                                          left pattern                                            line: literal left L · left taken
                                             left taken                                           choose: read pattern ⟲
                           read statements ⟲                                                      choose: read last · statement form L · read statement · refused L · no value line L
                              read last                                                         choose, line: reads nothing L · refused L · unread binding L · read bound · read expr ⟲
                                 read bound                                                     choose, line: assign form L · word bound · word given L · writes elements L · read expr ⟲ · read let · mutable bound · word node · word reads L · after write · field named L · then done L · element refused · element write
                                    word bound                                                  choose, line: use of word L · element write · read expr ⟲ · after write · then done L · refused L · unread binding L · says L · rebound L · new name · value by types · local bound
                                       element write                                            line: after write · written axes · read expr ⟲ · then done L
                                          after write                                           choose: fresh node L · read statements ⟲
                                          written axes                                          choose: read along · read letters · says L · broken promise L · fresh node L
                                             read along                                         line, each: read expr ⟲ · place axis
                                                place axis                                      line, fold: args apart L · place read · given axis L
                                                   place read                                   choose, line: place selected L · bound letter L · letter given · read range · read expr ⟲
                                                      letter given                              choose: read range · read expr ⟲ · fresh node L
                                                         read range                             line: read expr ⟲
                                       new name                                                 choose, line: local bound · fresh node L · read let
                                          local bound                                           line: head told L · said by types L · word said L · after write · below word L · let given L · stems bound L
                                          read let                                              line: stems bound L · writes before L · after write · below pattern L · let items · written places
                                             written places                                     choose, line, each: place write
                                                place write                                     choose, line: written axes · says L · broken promise L · fresh node L
                                       value by types                                           choose, line: lettered by types · writes by types L · fresh node L
                                          lettered by types                                     choose: written axes · node by types L · value there L
                                    mutable bound                                               choose, line: mutable gives L · element refused · says L · function hidden L · mutable checked L · read expr ⟲ · read statements ⟲ · below mutable L · said by types L · mutable settled L · stems bound L
                                       element refused                                          line: read expr ⟲ · after write · fresh node L · says L · mutable written L
                              read statement                                                    choose, line: read bound · done before · pipe form L
                                 done before                                                    choose, line: serving lines L · line writes · read expr ⟲ · read statements ⟲ · fresh node L
                                    line writes                                                 line, each: place write · line target L · read statements ⟲ · par places said L · writes before L
                  read block                                                                    line: read apart · block apart L
                     read apart                                                                 choose: read statements ⟲ · read served
                  read options value                                                            line: read alternatives · fresh node L
                  text built                                                                    choose, line, each: pieces only L · fresh node L · text of part
                     text of part                                                               choose: fresh node L · read expr ⟲
                  read lambda                                                                   line, each: parameter list · lambda part L · read expr ⟲ · below pattern L · lambda node L
                     parameter list                                                               line: bounds read L · binding of L · read parameter
                        read parameter                                                            line: parameter checked L · read pattern ⟲
                  read guards                                                                   line, each: guard arm · ended guards L · fresh node L
                     guard arm                                                                  choose, line: read expr ⟲
                  read with                                                                     line, each: read expr ⟲ · field given · fresh node L
                     field given                                                                line: field named L · read expr ⟲
                  read quota                                                                    line, each: settings before fault L · read expr ⟲ · quota block · scopes around L
                     quota block                                                                choose: read expr ⟲ · refused L
                  made tensor                                                                   line: shape head · made sizes · made of L
                     made sizes                                                                 choose, line, each: read expr ⟲ · says L · rank made L
                  filled tensor                                                                 line: read expr ⟲ · shape head · made sizes · made of L
                  agent read                                                                    line: agent parts L · agent row sym L · agent options read L · fresh node L · read expr ⟲ · agent state of
                     agent state of                                                             choose: read row
function reread                                                                                   line: function reader · said now L
```
The tree as built, drawn by a script of the design session from the joins of
`front/meaning/compose`; first on 2026-12-27 (127 joins), and again on 2026-12-30 from the sources of 1.1.70.0
(133 joins: a block parts its `||` lines from its statements once, `read block`, and the lines serve the whole
of it, `read served`; `function reread` is a second entry, which the driver asks for the formatter), and from those of
1.1.70.3 (133 joins: a word is read where it stands, `read word`, as the elements of a tensor or as a name, and the
letters after a `_` give their axes in one place, `read letters`; `read sub` and `sub axes` are gone, since the
word is cut once where its bytes are read, 03). Under each join, the
joins and leaves its body names, in the order met; a join drawn once stands where it is first
called. The shapes are read from the forms of the body (clauses or alternatives: choose; `then`
or `->`: line; `each` and its family: each; `fold`: fold) and say what the join uses: a join
with several of them computes as it joins (K2), owed with that rule.

**The knots.** Four, one for each tree the stage reads: `read expr` and `read pattern`, which S
nests; `read statements`, the statements of a block (until 1.1.70.0 the knot was `read block`, which
now parts the lines of the block once and calls it); and `head segment`, the run, which the parser
gives flat and in which this stage finds the nesting (a head whose last hole takes the rest
holds segments). With the calls of the four taken away no join lies on a ring and none calls
itself: counted on the text by the executor's graph and by a script of the design session, the
same answer. Decided on 2026-12-27 with FINDINGS E1028. Until that date two were declared and
38 joins lay on a ring beside them, with seven that called themselves. What went along a list
took the shape of a list: the value read again while a name takes it, the operands of a call
and the parts of a run are `until settled` (09 §5), each over a step of its own (`name taking`,
`operand taken`, `part of run`), with `Along` for what the last two carry. What went up a tree,
a fill, is `built up` (09 §5). An axis of a place, a word and a quota needed neither: the `arg`s
are taken off as a list (`args apart`), a word is a `Choice` that `node by types` goes over, and
a quota is an `each` between `settings before fault` and `scopes around`. Until 2026-12-27 the
tree drew a knot `read marks` too: the operators of a row are joined by their levels in a leaf
(`join operators`). The tree before
this date (a `read function` of 30 joins, drawn on 2026-12-13) was the design the stage was
first written to; it named 14 joins no compose file holds.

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
`read expr` and `read pattern` have one clause for each kind of S, none a catch-all. `read statements` and
`read patterns` hand the locals on from one statement or pattern to the next.

## 6. The leaves and their contracts
| Leaf | Takes | Gives | Never |
|---|---|---|---|
| `head items` | the row left of `=`; the template of the clause's own symbol | the items that stand in its holes; a diagnostic where a word of the template is not in its place | looks up any other name |
| `literal pattern` | a literal of S | the pattern | converts between number types (stage 5 does) |
| `word operator first` (in the reading of a run) | an item, the items after it, the scope | the operator, where the item spells a word operator of the table and no reading from it takes its word (04, "Reading one row", point 1) | takes a word that a reading of a name takes |
| `join operators` | the operands and the operators of a row, marks and words | one tree, by the levels and the joins of the table; a diagnostic for two operators of one level that join neither way | names an operator: the table is its only source |
| `classify` | one part; the environment | `Bare w is-local` for a bare word not in parentheses, `Value` for all else, a word the scope reads as the elements of a tensor among them (`elements named`; 03, a word is cut once) | opens a group; asks the scope anything else |
| `best reading` | the readings from the first item; the items | the one with the most words; `First` when there is none and the first item is a value; a diagnostic that names both templates when two with the most words differ; a diagnostic that names the template when all its words are here in other places | prefers by tier, by order of declaration, or by kind of name |
| `operator callee` | an operator; the scope | the symbols declared for it, as a `Callee` | chooses among them (stage 5 does, by types) |

**The leaves as built (2026-12-27).** One row for each leaf a join of the stage calls that had none, by its file: what it takes is its signature, what it gives is the first sentence of its own header, with the type; where the header has none yet, the type alone. No leaf of the stage reads a file, gives a type to a node (stage 5 does) or reads T; what one of them never does beyond that is written in its row when it is next worked on.

| Leaf | Takes | Gives | Never |
|---|---|---|---|
| `agent named` (`agents`) | `AgentKind [SExpr] [String] Env` | The parser reads `agent` and the words of its kind as a form (ADR-0033 rule 4) (`Bool`) | — |
| `unformed` (`agents`) | `[SExpr] Env [SExpr]` | The items of a row with each agent form that a name takes made its words again (`[SExpr]`) | — |
| `agent options read` (`agents`) | `AgentKind [SSinkOption] Span` | The mailbox and the drain of a sink, its options read in order; an agent of a step has none (`Out Saying [NExpr Given]`) | — |
| `agent row sym` (`agents`) | `AgentKind FormSyms` | The function of the row an agent of this kind calls (`Sym`) | — |
| `agent parts` (`agents`) | `[SExpr] Span Env` | The step of an agent, one expression, and the items of its first state (`agent read`): the step is the longest run of words at the head that is a name written whole, else the first item (`SExpr [SExpr]`) | — |
| `section trie put` (`declaring`) | `(KeyMap Int Trie) Templates (KeyMap Int [SharedName]) (Int, Scope)` | The trie of the names of each section, made once (`section trie`) (`KeyMap Int Trie`) | — |
| `clause vars` (`declaring`) | `(Maybe Signature)` | The variables of the signature of a function, closed: a type written in a clause names those of its signature (ASSUMPTIONS A103); a function with no signature has none (`Vars`) | — |
| `duplicates said` (`declaring`) | `String (Span => [Note]) [DeclaredArm]` | FR-COMP-005 point 3: a declaration written again joins the earlier ones when each of its clauses takes a constructor none of them names (the first constructor of its patterns); any other stops the build, said at its signature (ADR-0035 rule 4) (`Out Saying [DeclaredArm]`) | — |
| `arms merged` (`declaring`) | `[DeclaredArm]` | The arms of a function written by several declarations, each arm with the number of its own (FR-COMP-005 point 3): the arms of a later declaration come before the arms of the earlier ones that take every value, so that its constructors are matched before the default (`[NArm Given]`) | — |
| `held in` (`declaring`) | `(Out Saying (NFn Int)) Decl` | What the reading of a function says is said in that function: a type error with no holder gets the function (ADR-0035 point 5) (`Out Saying (NFn Int)`) | — |
| `param places` (`declaring`) | `(Maybe [Int])` | The parameters of a function: a local at the place 3d gives each parameter of its signature (the first type of its piece, FR-COMP-013 point 1), where nothing binds (`[Local]`) | — |
| `clauses of decl` (`declaring`) | `Decl [SItem]` | The clauses a declaration writes, in order (`[WrittenClause]`) | — |
| `decl spelled` (`declaring`) | `Decl` | The words of a declaration, as its signature writes them (`String`) | — |
| `unread function` (`declaring`) | `Sym Span` | A function that could not be read: a body in error, no parameter (`NFn Int`) | — |
| `place selected` (`forms`) | `SExpr Env` | One place of a subscript as written: a letter alone is `NamedPlace` when the scope has its name (`SubPlace`) | — |
| `pattern form` (`forms`) | `SExpr` | How one part is read; the fault of a part that starts no pattern is said here (`Out Saying PatternForm`) | — |
| `lone part` (`forms`) | `SExpr [SExpr]` | Which of the four the first part is, by itself and by whether another follows it (`LonePart`) | — |
| `constructor unknown` (`forms`) | `String Span` | The fault of a name no constructor of the scope has with these parts (`Diag`) | — |
| `part following` (`forms`) | `Span` | The fault of a part written after one that is no constructor (`Diag`) | — |
| `list whole` (`forms`) | `Span` | What is said where a pattern stands: a list written whole, a pipe, and a constructor with its parts beside others (`Diag`) | — |
| `pipe in pattern` (`forms`) | `Span` | The fault of a pipe where a pattern stands (`Diag`) | — |
| `constructor bare` (`forms`) | `Span` | The fault of a constructor written with its parts beside other parts, with no parentheses (`Diag`) | — |
| `literal left` (`forms`) | `SExpr` | Which of the two stands there; the fault of a literal is said here (`Out Saying LeftSide`) | — |
| `run starts` (`forms`) | `Item [Item] [Part] Env` | How a run starts: with an operator written after its operand, with one that is a word, or with a segment (`RunStart`) | — |
| `width written` (`forms`) | `[Part] [Item]` | The type after an operator written after its operand, with the parts and the items after it (`Maybe (String, Span, [Part], [Item])`) | — |
| `piped to` (`forms`) | `[RowPiece]` | Where the value of a pipe stands in the row after it, by the places marked for it in what follows: at the one place written there, before the row as its first part, or nowhere, as it has one place and more are written. Whether what follows begins with a function value is not asked here: the reading of the run says it (`pipe placed`) (`PipedTo`) | — |
| `piped often` (`forms`) | `Span` | The fault of a value given to more than one place (`Diag`) | — |
| `path taken` (`forms`) | `Segment Env` | The path written after a value, and the items after it (`chained`) (`Maybe (Path, [Item])`): after the value of a pipe any path, since that value is the first operand of whatever name follows (FR-COMP-014); after a value written there only a path that begins with the words of a module, since a constructor stands before its parts. Which it is, is asked of the item before the path (`taker path`, an operation of `reading`) | a path of a type after a value written there (2026-12-28, FINDINGS E1053: `n -> Lamp.On` was refused) |
| `clause refused` (`forms`) | `[Slot] SExpr` | The arm of a clause whose head was refused by the parser: every hole a pattern in error; none for any other (`Maybe (NArm Given)`) | — |
| `holes in` (`forms`) | `[Slot]` | How many holes a template has (`Int`) | — |
| `ended guards` (`guarding`) | `[NArm Given] (NExpr Given)` | The value of guards whose last written is e; it says nothing when an arm takes every other value, else what is missing (`Out Saying (NExpr Given)`) | — |
| `spread match` (`guarding`) | `(NExpr Given) [NArm Given] Span` | Alternatives on a tuple written in place, whose every pattern is a tuple pattern of that width or `_`, make no tuple: they are a match of the elements (FR-COMP-038 point 9) (`NExpr Given`) | — |
| `wild option` (`guarding`) | `Span` | `\| _ =>` where `\| otherwise =>` is meant (`Diag`) | — |
| `parameter checked` (`guarding`) | `Span SExpr (Out Saying Bound)` | A parameter read: one kept stays with what its reading says; any other is the one fault said, its names bound as written so that the body says nothing more about them (`Out Saying Bound`) | — |
| `lambda part` (`guarding`) | `SExpr` | A parameter of a lambda: a group of several items with no constructor first is one tuple, `((a b) => e)` as `((a, b) => e)` (FR-COMP-013, several parameters or one tuple) (`SExpr`) | — |
| `pieces only` (`guarding`) | `[STextPart] [String]` | The text the pieces write, when no part is code (`Maybe String`) | — |
| `option scope` (`guarding`) | `[Bound] Env` | What the condition and the result of an option see: the locals its first pattern binds, which are those of each other (`Env`) | — |
| `named alike` (`guarding`) | `[Bound]` | The patterns `or` joins give the same names (FR-COMP-038, several patterns for one result, point 4), each name one local: the one the first pattern binds (`Out Saying [Bound]`) | — |
| `lambda node` (`guarding`) | `Span Bool Bounds (NExpr Given)` | A lambda whose parameters were refused is a node in error: nothing that follows from it is said (01-rules E2) (`NExpr Given`) | — |
| `named tensor` (`letters`) | `NPat Bound` | The pattern p of the names a row binds, with the whole of the tensor under its own name where it has one (`Out Saying Bound`) | — |
| `held named` (`letters`) | `Held Locals SExpr [Local]` | The locals where one of ls holds what was asked. Of a tensor: the word before the `_` of word e reads that local when it may read it, for one word names one tensor (FR-COMP-031 point 16) (`Locals`) | — |
| `given axis` (`letters`) | `Span (NAxis Given)` | An axis written after `arg`: kept, it is given to the function; a value fixes it, and is said (`Out Saying (NAxis Given)`) | — |
| `bound letter` (`letters`) | `SExpr` | The left side of `i=a..b`: one letter of an axis alone; any other is said at it (`Out Saying (Maybe Int)`) | — |
| `is placed` (`lines`) | `ParLine` | Whether a line of `\|\|` writes a place of a tensor (`Bool`) | — |
| `line name` (`lines`) | `ParLine` | The name a line of `\|\|` binds, as written; that a line names nothing is said (`Out Saying SExpr`) | — |
| `woven` (`lines`) | `[ParLine] [NPat]` | The patterns of the lines in their order: those read for the named lines, and a local at its place for a line that writes an element (`[NPat]`) | — |
| `line pat` (`lines`) | `ParLine` | The local that holds the value of a line of `\|\|`, bound: its number is the place of the value (`NPat`) | — |
| `line var` (`lines`) | `ParLine` | `NExpr Given` | — |
| `line target` (`lines`) | `ParLine` | `SExpr` | — |
| `par places said` (`lines`) | `[ParLine]` | The places the lines write: each written with numbers, and no two lines one element of one tensor (`Out Saying ()`) | — |
| `par line parts` (`lines`) | `SParLine Bool Env` | The parts of one line of `\|\|`; `served`: whether the lines serve code that reads what each names; else they give the tuple of their values (`ParLine`) | — |
| `par lines in` (`lines`) | `[SExpr] Span` | The lines of `\|\|` a row ends with, and the statements after them: what is written before the lines, which reads their names; none in a row that ends with no such line (`Maybe ([SParLine], [SExpr])`) | — |
| `gives tuple` (`lines`) | `[ParLine]` | Whether the lines, with nothing after them, give the tuple of their values: none names its value or writes an element (`Bool`) | — |
| `named lines` (`lines`) | `[ParLine]` | The lines that name their value; the others write an element (`[ParLine]`) | — |
| `no value line` (`lines`) | `Span` | The fault of lines of `\|\|` with no line below them that gives their value (`Diag`) | — |
| `texts asked` (`notfound`) | `Templates (Out Saying A)` | What the reader gives, with a diagnostic made of each error whose text waits, where it stands: what stage 4 gives has none left (`Out Diag A`) | — |
| `arrives not` (`paths`) | `Reading Trie Part [Part] Env` | The reading ends in names the file does not see: the first of them, and the module that has it (`[Diag]`) | — |
| `past module` (`paths`) | `[String] [Part] [Item]` | What follows the words of a module: the part and the item its name is read from, with those after each; none where nothing does (`Maybe (Part, [Part], Item, [Item])`) | — |
| `read reached` (`reached`) | `RowsLined [FnRow] (FnRow => Out Saying (NFn Int))` | The rows asked and those they reach, each read once by `read`, in the order of the rows (`Out Saying [NFn Int]`) | — |
| `no reading` (`reader`) | `Item [Item] Int Trie Span SymNames` | The head where no reading starts: a first part that is a value or a local; a bare word is said, as a name not found (`Out Saying Lead`) | — |
| `other order` (`reader`) | `Item [Item] Trie SymNames` | The names whose words are all in the segment from a word, in another order (design 10 §6) (`String`) | — |
| `mutable checked` (`reader`) | `String Span` | The word `mut` binds: said when it names nothing; true when it names a local (`Out Saying Bool`) | — |
| `text pattern` (`reader`) | `Span [STextPart]` | A text where a pattern stands: the pattern of that text; a text with code in it matches no one value (`Out Saying NPat`) | — |
| `list pattern` (`reader`) | `Span [NPat]` | The patterns of a list written whole (`[a, b]`), which is no pattern and is said where it is read: each a head, the empty list last, so that its names are bound as written and nothing after it is said (`NPat`) | — |
| `joint pattern` (`reader`) | `(Joint NPat)` | A pattern joined by operators: the operator that joins the head of a list to its rest gives the pattern of a list that is not empty; any other operator joins no pattern (`Out Saying NPat`) | — |
| `fullest` (`reader`) | `[Reading]` | The readings that use the most words (`[Reading]`) | — |
| `held part` (`runs`) | `SExpr (Maybe (NExpr Given))` | A part of a row, with the value before the pipe in the place of its word (`Part`) | — |
| `joint value` (`runs`) | `(Joint (NExpr Given)) Env` | The tree of operators as nodes of N: an operator with its operands is a call of the symbols declared for it; with none, the operator as a value (`Out Saying (NExpr Given)`) | — |
| `selector of` (`runs`) | `Part Part Env` | A selector (docs/lang/spec.md, the index selector `s(0 3)`): a local that holds a sequence of n values, followed by a group of two numbers or more, the places taken in the order written (`Maybe (Int, [Int], Span)`) | — |
| `selected` (`runs`) | `(NExpr Given) Int [Int] Span` | The places of a selector as a mask: the value matched against a tuple of its n places, a local for each place taken, numbered by the place of its first number inside the group; the value is the one taken, or the tuple of those taken in the order written (`Out Saying (NExpr Given)`) | — |
| `mask of` (`runs`) | `Part` | The mask a part is, with where it is written (`Maybe ([Bool], Span)`) | — |
| `masked` (`runs`) | `(NExpr Given) [Bool] Span` | A value matched against a tuple of the places of the mask: a local for each place kept, `_` for each dropped; the value is the one kept, or the tuple of those kept (`NExpr Given`) | — |
| `mask alone` (`runs`) | `Span` | A mask with no value before it (`Diag`) | — |
| `closed tie` (`runs`) | `Operator Item [Item] Span Env` | An operator written before its operand, in parentheses at the front of a run, where a template declared with a hole first takes it as its first operand too: two readings of one length, said (ADR-0031 rule 4: `(not) empty xs` with `op :: T empty [A]`; a subject form, `empty _` read as `_ empty`, is … (`[Diag]`) | — |
| `subject unread` (`runs`) | `Segment Env` | A value no reading takes as the first operand of the name after it (`Out Saying Segment`) | — |
| `word unpiped` (`runs`) | `SExpr Trie` | A word after the last pipe that no statement reads and that names no local (`Diag`) | — |
| `width suffix` (`runs`) | `Operator Span Span Type` | An operator with the type written after it: the value before it at that width (FR-COMP-031 point 13). `to`: where the type ends (`Joined (NExpr Given)`) | — |
| `program trie` (`notfound`) | `Templates Rows` | Every module a file could import seen, none hidden: where no name of the scope reads, the names of the modules a section does not see (FR-COMP-032 point 5) (`Trie`) | — |
| `pattern callee` (`shapes`) | `Callee Span Env` | A constructor in a pattern: one of a type with a shape form is said, a tensor is matched by its shape (`Out Saying Callee`) | — |
| `shaped of` (`shapes`) | `(Maybe (Sym, Type)) [NPat]` | The pattern of a tensor whose element and shape are read; one that says nothing more where they are not (`PKind`) | — |
| `place of run` (`shapes`) | `[SExpr]` | Where a run of patterns begins (`Span`) | — |
| `shape written` (`shapes`) | `SExpr` | The shape form e is, where it is one (`Maybe SShape`) | — |
| `ctor pattern` (`shapes`) | `Callee Bounds [SExpr] [SExpr]` | A constructor with its patterns; what stands after them is read as more of them, or said (`Out Saying Bound`) | — |
| `run item at` (`shapes`) | `(KeyMap Int SExpr) Int Span` | The item at a place of a run; one a reading gives is always there (`Out Saying SExpr`) | — |
| `named value` (`shapes`) | `TrieEnd Int Trie Span Env` | A name written whole: with no operand, the value of its call; with operands open, the function as a value (ASSUMPTIONS A87) (`Out Saying (NExpr Given)`) | — |
| `size patterns` (`shapes`) | `SSizes Binding` | The patterns of the sizes, in order; a rank `k` is k patterns of any size at it (`Out Saying Bounds`) | — |
| `rest fill` (`shapes`) | `[Fill]` | The place where the hole that takes the rest starts, if the reading has one (`Maybe Int`) | — |
| `rest operands` (`shapes`) | `Span Callee [NExpr Given] (Along (NExpr Given)) Env` | `Out Saying Segment` | — |
| `called with` (`shapes`) | `Span Bool (Out Saying Callee) (Out Saying [NExpr Given]) Int Env` | A name and its operands, read, with `k` holes left open: what the name says, what they say, and the call, whether it heads an expression or fills a hole. Of the type of a tensor written in parentheses only that is said: what its operands say comes from the same fault. `touched`: whether the part after the name touches it (`Out Saying (NExpr Given)`) | — |
| `rank made` (`shapes`) | `SExpr` | The fault of a tensor made whose type writes a rank and no sizes (`Diag`) | — |
| `shape pattern ended` (`shapes`) | `Span` | The fault of what follows the name of a shape pattern (`Diag`) | — |
| `item span` (`shapes`) | `(KeyMap Int SExpr) Int Int Span` | The place of a name written in several parts of a run of a pattern: from the part at i to the one before the part at j (`Out Saying Span`) | — |
| `given fills` (`shapes`) | `Reading` | The fills of a reading but the one that takes the rest (`[Fill]`) | — |
| `called whole` (`shapes`) | `Span Bool (Out Saying Callee) (Out Saying [NExpr Given]) Env` | A name that fills a hole, with its operands: no hole of its own is left open (`Out Saying (NExpr Given)`) | — |
| `slots of row` (`sigs`) | `Decl (Maybe Signature)` | The words and the holes of a row, from its signature or, where none could be read, from what is declared (`[Slot]`) | — |
| `pieces` (`sigs`) | `Sight Vars [SType] Bool` | A row of types cut by the parameters of their names (FR-COMP-008, FR-COMP-013); `entire` when the row is all of one type, the inside of its parentheses or brackets or a result (`Out Diag ([Piece], Vars)`) | — |
| `type applied` (`sigs`) | `Sight Vars Sym [Type]` | A type symbol with its arguments, as a source writes it (`Out Diag (Type, Vars)`) | — |
| `parenthesized left` (`targets`) | `SExpr` | The names of a result of several values are bound without parentheses (ADR-0025): `a, b = e` (`[Diag]`) | — |
| `unread binding` (`targets`) | `Span` | A block whose last line binds a name (`Diag`) | — |
| `mutable written` (`targets`) | `SExpr` | `Diag` | — |
| `rebound` (`targets`) | `String Span` | A name bound twice (`Diag`) | — |
| `field named` (`targets`) | `[String] Span Env` | The field of that name, by the readings of the scope from its word with one operand, its record; among several, stage 5 chooses by the type of the record. A field written with the word of its module (`h with http.port = 9090`) is read where its path says, as any name written with dots (`path of`, ADR-0031 rule 6) (`Out Saying FieldRef`) | — |
| `value there` (`targets`) | `Span Bool Axed (NExpr Given) (NExpr Given)` | `NExpr Given` | — |
| `let given` (`targets`) | `SExpr Int Giver (Choice Giving) Given (NExpr Given) (NExpr Given)` | The value x given the local of p at a place, then the rest; `stems`: what is kept of the word of p (`stems bound`). Where an answer sets a local, x is held first by a local of its own, at the place of the mark that gives it (09 §7) (`NExpr Given`) | — |
| `word said` (`targets`) | `SExpr String Span [SExpr] Giving` | What is said of a word given a value: a name bound already, and one that no line after it reads (`Maybe (Meaning Given)`) | — |
| `mutable gives` (`targets`) | `SExpr String SExpr Env` | What a new local that may change is given; none where the word would write the elements of a tensor, which is refused (`Maybe (Choice Giving)`) | — |
| `mutable settled` (`targets`) | `SExpr Giving` | `Maybe (Meaning Given)` | — |
| `reads nothing` (`targets`) | `SExpr Locals` | Whether the last statement of a block gives its value to a name, which no line after it reads: a word bound for the first time, one written with `mut`, or a pattern that is not of places alone (`Bool`) | — |
| `use of word` (`targets`) | `(Choice Giving) [SExpr]` | Which of the six it does: known at once, or decided by the types (`WordUse`) | — |
| `writes by types` (`targets`) | `(Choice Giving)` | Whether the word writes the elements of a tensor, where the types decide it; none where it is known (`Maybe (Choice Bool)`) | — |
| `meaning told` (`targets`) | `Span (Out Saying (NExpr Given))` | One meaning of a word, read: the node and what reading it said, which waits there and is said when the types keep this meaning (`Meaning Given`) | — |
| `misplaced constructor` (`paths`) | `SExpr Env` | The fault of a constructor that takes parts, written after a value (FR-COMP-014 point 1); none for anything else (`Maybe Diag`) | — |
| `args apart` (`forms`) | `SExpr [Span]` | A place with each `arg` before it taken off: where they stand, the last first, and the place after them. Each step takes one off (`[Span] SExpr`) | — |
| `reads held` (`letters`) | `(Choice (Maybe Local)) SExpr Locals` | What word e reads in each answer of the types, with the locals of that answer: where a local is held as a tensor, the word before the `_` names it (`held named`). It ends with the choice, each side of which is smaller (`Choice (Maybe Local, Locals)`) | — |
| `operands applied` (`runs`) | `(NExpr Given) (Along (NExpr Given)) [Joined (NExpr Given)]` | A value given its operands, as one more operand of its run, whose parts go on where they end (`Along (Joined (NExpr Given))`) | — |
| `suffixes ended` (`runs`) | `[Joined (NExpr Given)]` | What follows a suffix and its type is an operator, or the end of the run: a value there is said, and is no part of the run. Each step takes what it reads from the list (`Out Saying [Joined (NExpr Given)]`) | — |
| `scopes around` (`shapes`) | `[(Span, ScopeKind, (NExpr Given))] (NExpr Given)` | A block in the scope of each setting, the first the outermost (`NExpr Given`) | — |
| `settings before fault` (`shapes`) | `[SSetting] [(Span, ScopeKind, SExpr)]` | The settings of a quota before the first that could not be read, each with its place, its kind and its value, and what was said of that one; `ks`: those before, the last first. Each step takes one (`[(Span, ScopeKind, SExpr)] (Maybe Diag)`) | — |
| `element type` (`sigs`) | the sight of the file, the variables, a place, a written type of one element | the type, with the variables it names; a packed element is the row of its width | gives `Int` for a packed one |
| `tensor head` (`sigs`) | the sight of the file, the variables, a place, a shape form of S | the tensor its name says and the type of its element, or nothing for a name in error | reads the sizes |
| `record layouts` (`sigs`) | the rows, the signatures | each record type, by its number, with its constructor and its fields in order | — |
| `unread sym` (`reached`) | the rows, the functions read, a symbol | whether it is a function written in a file, or a row carried by one, that is not among those read | reads it |
| `block apart` (`lines`) | `[SExpr] Env` | The statements of a block with the `\|\|` lines taken out, and those lines, which serve the whole block wherever they stand (FR-COMP-003). Where a line writes an element, the write stays in its place, after the statements before it: the value alone is a line. A last group that gives the tuple of its values is the value of the block, and stays (`BlockRead`) | reads a value |
| `serving lines` (`lines`) | `SExpr Env` | The lines a statement is, which serve what is read after them (`Maybe [ParLine]`) | — |
| `valued lines` (`lines`) | `[SParLine] Env` | Lines with nothing after them, which give the tuple of their values; none where one names a value, which no code reads (`Maybe [ParLine]`) | reads a value |
| `pipe placed` (`reader`) | `[Part] Env` | The parts of a run in the order they are read. The value of a pipe is the first operand of the name the run begins with after it, also of one whose first word is a local (`6 -> next start` is `next start 6`). Where no name begins there, a function value, a local, a lambda or options in parentheses, takes it: the value stands after it, as at a `_` written there (FR-COMP-001 §1, ADR-0043) (`[Part]`) | gives the value to a local where a name of the scope begins there (04, where the value of a pipe goes; FINDINGS E1171) |

**Operations of types that a join asks** (2026-12-27). Each had a row here while its file held leaves too; the file is one of types now (09 §9), so its contract is its header in the code. What each takes and gives, as the row said it:
- `word pattern` (front/meaning/piecing): takes the locals; a word and its place; gives the locals with it bound, and the pattern; a diagnostic if this pattern already bound it.
- `literal` (front/meaning/results): takes a place, a literal of S; gives the node of N; or a node in error with one fault, for 9223372036854775808 written with no minus before it.
- `cut at marks` (front/meaning/piecing): takes the items of a row; the table of marks; gives the mark tree, by the levels and sides of the table; a diagnostic for a mark without its operand.
- `pipe form` (front/meaning/piecing): takes the items after `->`; the locals; gives which of `Into`, `Bind`, `Drop`, `Alternatives` it is.
- `statement form` (front/meaning/piecing): takes one statement of S; gives `Binds pattern value` for `v = e` and for `e -> v`; `Gives e`.
- `apply` (front/meaning/piecing): takes the head read; the operands after it; gives `core.call`, or `core.apply` of it when operands follow.
- `number locals` (front/meaning/core): takes an `NFn` with locals known by place; gives the same with dense numbers, and the count.
- `fresh node` (front/meaning/core): takes `Span (NKind Given)`; gives A node of N as the reader makes it: with no number, which `number locals` gives once the function is whole (`NExpr Given`).
- `function of clauses` (front/meaning/core): takes `Sym [Local] [NArm Given] Span`; gives A function (04 stage 4; 10 §4, `core.function of clauses`): its parameters, and the arms of its clauses matched against them; its locals still known by their places, which `number locals` numbers (`NFn Given`).
- `bundle notes` (front/meaning/declare): takes `Rows Span`; gives What is known of the file of a declaration written again: that a bundle holds it and records no project for it, so it is known by its place alone, and a second bundle that holds it holds another file (ADR-0030 point 7) (`[Note]`).
- `item` (front/meaning/declare): takes `Rows SItem`; gives An item into the rows: its symbols, or the clause it is, joined to the signature before it (`Out Diag Rows`).
- `row parts` (front/read/surface): takes `SExpr`; gives The items of a clause's row, side by side (`[SExpr]`).
- `items of decl` (front/meaning/declare): takes `Decl SExpr`; gives The items of a clause's row that the template of its symbol reads: all of them, but the head of the variant at the end of a clause of `arch` (`[SExpr]`).
- `wild bound` (front/meaning/reading): takes `SExpr Env`; gives The option every value takes: it binds nothing (`Bound`).
- `elements named` (front/meaning/reading): takes `SExpr Env`; gives The tensor and the letters of a word that the scope reads as the elements of a tensor (FR-COMP-031 point 16): a word with letters that is no name of the scope by its whole spelling, after the word of a tensor in scope. None for any other word: it is a name. The one home of that question in stage 4 (03, a word is cut once; 1.1.70.3) (`Maybe (SExpr, [Int])`).
- `stems bound` (front/meaning/reading): takes `SExpr Env`; gives The words with letters a left side binds, each with the word before them and what that one reads there; `t_` has no letters. What stage 6 asks about such a name is this data of the tree, and no scope kept by text (03; 1.1.70.3) (`Given`).
- `writes elements` (front/meaning/piecing): takes `Giver`; gives Whether the statement may write the elements of a tensor: only `=` may; after `->` a word names a new value (FR-COMP-031 point 16; stage 6 refuses there the one of a tensor in scope) (`Bool`).
- `in scope` (front/meaning/reading): takes `String Env`; gives Whether a word has a meaning here: a local, or the first word of a name (`Bool`).
- `par binds` (front/meaning/core): takes `[NPat] [NExpr Given] [NBind Given]`; gives Each pattern with its value, one after another (`[NBind Given]`).
- `part pieces` (front/meaning/piecing): takes `Part`; gives The words of a dotted path, where a part of a row is one (`Maybe [String]`).
- `path of` (front/meaning/reading): takes `[String] Env`; gives Where a name written with dots is read: the longest run of its first pieces that names a module (ADR-0028 rules 7 and 9; any module of the program, as ASSUMPTIONS A73), in the trie of that module, else of the scope; then its last piece alone, or a type and a constructor of that type (FR-COMP-045 … (`Led Path`).
- `module trie` (front/meaning/reading; `names under` until the build): takes `Sym Env`; gives The trie a name is read in after the words of module m: the names of m, given operands the scope writes (`Trie`).
- `no dotted path`: a case of `misled said` (front/meaning/scope).
- `lookup callee` (front/meaning/reading): takes `Lookup Env TrieEnd [SymKind] Span`; gives The declarations a reading ends on, of the kinds asked: by the tiers of the scope; or, after a type written with a dot, the constructors of that type (`constructors of type`) (`Out Saying Callee`).
- `module named by` (front/meaning/reading): takes `Reach Item [Item] Env`; gives The module the words at the front of a segment name: the longest run of bare words, none a local, that names one, a module word after a module word being its submodule (ADR-0028 rules 1, 3, 7); with those words (`Led (Sym, [String])`).
- `module unread`: a case of `misled said`.
- `dotted unread` (front/meaning/reading): takes `Path Span Rows`; gives A name written with dots from whose last piece no reading starts: no such constructor of its type, or no such name of its module (`Diag`).
- `module alone`: a case of `misled said`.
- `signed numbers` (front/meaning/piecing): takes `[RowPiece]`; gives A mark of `sign marks` written against the number after it is the sign of that number (`-1`), as the language writes a negative number: at the front of a row or after an operator (`x + -2`), and after an operand it does not touch (`low -3`, `f x -1`), where the number joins the run before it (`[RowPiece]`).
- `pipe pieces` (front/meaning/piecing): takes `[RowPiece]`; gives The pieces of a row told apart at the marks of the operator that joins as the pipe, the lowest: what is before the first pipe, and what each pipe gives its form to (FR-COMP-014 point 3, `pipe form`) (`Out Saying Piped`).
- `word item` (front/meaning/template): takes `SExpr Locals`; gives Each question asks one kind of node of S (`Maybe Item`).
- `arms written` (front/read/surface): takes `SExpr`; gives The arms of a match or of guards, where e is one (`Maybe [SArm]`).
- `is otherwise` (front/read/surface): takes `SExpr`; gives The head of an option written `otherwise`: the option no condition guards (`Bool`).
- `assign form` (front/meaning/piecing): takes `SExpr Locals`; gives What the left of `=` asks for: a name bound, a name made anew, a field, an element (`Assign`).
- `line whole` (front/read/surface): takes `[SExpr]`; gives The items of a line whose pipe is its last mark and that goes on in the line below (`xs map f ->`, then `filter g -> flat`): the one line of the block the pipe opens is the rest of the line, as if it were written after the pipe (`[SExpr]`).
- `binding at` (front/meaning/piecing): takes `Locals BindPlace (String Span => [Diag])`; gives The words bound nowhere yet, for a group at a place (`Binding`).
- `bounds read` (front/meaning/piecing): takes `[A] Binding (A Binding => Out Saying Bound)`; gives Items read one after another into patterns, each with the binding those before it left (`Out Saying Bounds`).
- `pattern item` (front/meaning/template): takes `SExpr`; gives The item of a part of a pattern: a name of S may be the word of a constructor; a word of a pattern binds, so it is no word of a name (10 §6, `classify`: the kind of S decides) (`Item`).
- `form syms` (front/meaning/reading): takes `Rows`; gives The rows a form is built of, found once by their keys; nothing when one is missing (`Maybe FormSyms`).
- `sequence bound` (front/meaning/piecing): takes `Bounds Int`; gives The patterns of a clause: one local where the template has two holes or more binds them all as one sequence, and holds their number (`sequence held`) (`Bounds`).
- `env with locals` (front/meaning/reading): takes `Env Locals`; gives The same surroundings with other locals (`Env`).
- `local word` (front/meaning/locals): takes `SExpr Locals`; gives A word, or a variable letter a pattern bound (A102), that may name a local (`Maybe String`).
- `part span` (front/meaning/piecing): takes `Part`; gives Where a part of a row is written (`Span`).
- `part at` (front/meaning/piecing): takes `(KeyMap Int Part) Int Span`; gives The part at a place of a segment; one the reading gives is always there, so its absence is an internal error at the segment (`Out Saying Part`).
- `touching` (front/meaning/piecing): takes `(KeyMap Int Part) Int`; gives Whether the part at a place and the one after it touch, as `Tensor(Int)` and never `Tensor (Int)` (`Bool`).
- `parts span` (front/meaning/piecing): takes `Part [Part] Int`; gives The place of the first n parts: from the start of the first to the end of the last (`Span`).
- `parts placed` (front/meaning/piecing): takes `Part [Part] Int`; gives The first n parts of a run whose first part is read apart, by their places from 0: the rest of the run is walked, never copied with the first in front of it (`KeyMap Int Part`).
- `spans of` (front/meaning/core): takes `[NExpr Given] Span`; gives From the first of the values to the last; `at` where there is none (`Span`).
- `templates of` (front/meaning/reading): takes `Env`; gives The names of the scope as the diagnostics write them, by their templates (`SymNames`).
- `items past` (common/compose, for it asks of a list alone): takes `[A] Int`; gives What stands from the place n of a run on, `xs` those after its head, which is at the place 0 (`[A]`).
- `first touching` (front/meaning/piecing): takes `(KeyMap Int Part)`; gives Whether the head of a run and the part after it touch (`Bool`).
- `part span between` (front/meaning/piecing): takes `(KeyMap Int Part) Int Int Span`; gives The place of a name written in several parts: from the part at i to the one before the part at j (`Out Saying Span`).
- `places packed` (`fill items` of front/meaning/template, a question of the fill): takes `Int Int`; gives The places of the k parts from i on that one hole takes together (`[Int]`).
- `broken promise` (front/meaning/refusing): takes `Span Unmet`; gives The internal error of a promise that did not hold, at the place read (`Diag`).
- `broken program` (front/meaning/refusing): takes `Unmet`; gives The same of the whole program, which has no place (`Diag`).
- `refused` (front/meaning/results): takes `Span Diag`; gives A part of an expression that does not read: the one fault said, and a node in error at its place (`Out Saying (NExpr Given)`).
- `pattern refused` (front/meaning/piecing): takes `Span Diag Binding`; gives The same of a pattern: it binds nothing more (`Out Saying Bound`).
- `segment refused` (front/meaning/reading): takes `Span [Diag]`; gives The same of the head of a segment: what follows it, whose words it would have read, is read no further (`Out Saying Segment`).
- `lead operand` (front/meaning/piecing): takes `(NExpr Given)`; gives The value of the pipe before, standing before an operator (`Joined (NExpr Given)`).
- `declarations of` (front/meaning/scope): takes `Rows Lookup TrieEnd [SymKind] Span`; gives The declarations of a name where a walk of a trie ended: of the kinds the reader takes, of the modules the trie sees, in the first tier that has one; the tiers are those of the scope the trie is of, which the lookup holds (`Out Diag Callee`).
- `made of` (front/meaning/core): takes `(Sym Type => TensorForm) (Maybe (Sym, Type)) [NExpr Given] Span`; gives A tensor made of the values es, by the form given; what was said of its shape stands where it could not be read (`NExpr Given`).
- `writes before` (front/meaning/reading): takes `[PlaceWrite] (NExpr Given)`; gives The places written one after another, then r (`NExpr Given`).
- `then done` (front/meaning/core): takes `SExpr (NKind Given) (NExpr Given)`; gives `NExpr`.
- `node by types` (front/meaning/core): takes `Span (Choice A) (A => (Meaning Given))`; gives The node of a choice, with the meaning each answer has (`NExpr Given`).
- `said by types` (front/meaning/locals): takes `Span (Choice Giving) (Giving => Maybe (Meaning Given)) (NExpr Given)`; gives What the answers say of the word, before the statements after it; nothing is written when none says anything, or there is one answer, whose statement said it (`NExpr Given`).
- `operand trie` (front/meaning/template): takes `Trie`; gives The trie an operand is read in, from that of the name it is given to (`Trie`).
- `shared by module` (front/meaning/template): takes `Templates`; gives The names more than one module declares, by the module (`KeyMap Int [SharedName]`).
- `lookup of type` (front/meaning/scope): takes `(Led [Sym]) String String Trie`; gives the `Lookup` of a name written after its type, in which the walk of the trie sees the constructors of that type and no other symbol (FR-COMP-012 AC-3); the operands are read in the scope as before. (2026-12-28, FINDINGS E1053. What a walk sees is a fact of the lookup, `Shown = AllBut hidden | Only these`: the walk decides at each node by what it sees, so with `Door.On` it took `On` of Door, of no parts, as whole one node before `On` of Lamp, and the other way round the reading of the type written was never made. Not chosen, and written here for an hour as `readings by`: a filter on the readings after the walk, which answered the case it came from and not `Lamp.On` given as a function.)
- `readings from` (front/meaning/template): takes `Trie Item [Item]`; gives Every reading from a first item, given apart from the items after it, in the order the walk finds them, along a word before along a hole: a value read before a name is put in front of the rest with no copy of the rest (`[Reading]`).
- `value item` (front/meaning/piecing): takes `Part`; gives The item a part is to a name written after it, once its value is read (`Item`).
- `word of several`: a case of `misled said`.
- `fills under` (front/meaning/template): takes `Fill`; gives The fills under a fill: those of a call (`[Fill]`).
- `patterns and condition` (front/read/surface): takes `SExpr`; gives The head of an alternative as it is read: its patterns, one or more, in the order they are tried, and its condition, which holds for whichever matched (FR-COMP-038, several patterns for one result) (`[SExpr] (Maybe SExpr)`).
- `list type of` (front/meaning/declare): takes `Rows`; gives The type of lists: a row of the built-ins (`Maybe Sym`).
- `signature in error` (front/meaning/signing): takes the signatures, a symbol; gives whether its signature holds the type of an error: it was said where it was written.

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
