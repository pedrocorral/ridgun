---
id: DESIGN-COMP-15
title: The composition of stages 1, 2 and 3 — tokens, layout, the surface tree and the declarations, worked out to the function
status: accepted
related: [ADR-0047, ADR-0031, ADR-0036, ADR-0028, FR-COMP-039, FR-COMP-041, DESIGN-COMP-STONE, DESIGN-COMP-04, DESIGN-COMP-09]
read_when: Before writing any function of the lexer, of the layout, of the parser, or of the stage that makes the symbols, the scopes and the signatures.
---
# 15 — Stages 1, 2 and 3 composed: read and declare

This is `front/read/compose.ridgun` and the first half of `front/meaning/compose.ridgun` as a
document. Their joining is compiled: `form/stage1to3.ridgun` builds with `ridgunc check` (1.1.68).

## 1. The general rules the stages rest on
> **Lexing.** A token is the longest thing that can start at a byte. The class of that byte, in the
> mode in hand, chooses one function. Nothing reads past its token; nothing reads back.

> **Layout.** One off-side rule for every nested thing: items, clauses, blocks, options. A line is
> placed by its column against a stack of levels, and three made tokens say the result.

> **Parsing.** A rule of the grammar is a function from the place in the tokens to a node and the
> place after it. A rule is made of other rules in three ways only: one after another, one chosen by
> the token in hand, one repeated while the token in hand can start it.

> **Declaring.** Everything that has a declaration is one row of one table, made once from what was
> written. A name is found through the tiers of its file, by one function.

| What is written | Why the rule already covers it |
|---|---|
| A keyword | a `Word`: the grammar asks for it where it may stand; the lexer decides none |
| A new operator | a row of the table of marks |
| Code inside a text, a text inside that code | a mode on a stack: the same loop lexes it |
| The end of a block, of a list of options, of an item | `Close`, from the column of a line |
| A broken line of source | the rule that cannot go on gives an error node and restarts at the next made token |
| The prelude, a package, a bundle | files of the graph of files, found by one ordered search |
| A constructor, a field, a module, a built-in | rows of the one table of symbols |
| `import … as m`; `export` | a map to a trie; a tier that is the closure of a graph |

## 2. The types that pass inside the stages
```
type Class    = Letter | Digit | Quote | MarkByte | Bracket | Space | NewLine | CommentStart | TextByte | End
type Lex      = at, src, made: [Token], modes: [Mode], bad: [Diag]
type Line     = column: Int, tokens: [Token]
type Levels   = stack: [Level], out: [Token], bad: [Diag]
type Cursor   = toks, at, diags                    -- `P` of 04: a type cannot have a name of one capital letter
type Parsed A = got: A, rest: Cursor
type Rows     = the table of symbols being made (what is said while it is made goes in the `Out`, not in it)
```

## 3. The general parts they rest on
| Level | Part | Used here for |
|---|---|---|
| 1 | `until stable … by` | the lexer's loop (the measure is the place in the bytes) |
| 1 | `fold`, `each`, `flat`, `gather`, `beside`, `then`, `give`, `faults` | layout over the lines; the symbols over the items; the scopes |
| 1 | `common/graph`: **`closure from`** (everything reached from some roots, the neighbours given by a function) | the graph of files; the closure of `export`. `reach` of stage 8 is the same part |
| 1 | none: a recursion of its own (`one type`, `pieces`, `run type`), see below the tree | a written type into a `Type` |
| 2 | The table of marks | the lexer's operators, longest first |
| 2 | The trie of templates, with `add` | every tier of every scope |
| 2 | S with its printer; the symbols; `Type` and `Sig` | the outputs |

**The type with its operations, of the parser:** `Cursor` (file `cursor`): `position`, `expect`,
`recover` (one diagnostic, an error node, and on to the next `Next`, `Close` or closer), the
questions "what can start here" (`item start`, `atom start`, `type start`, `body start`), and
**`many`** (a rule, while the token in hand can start it).

**Files of types of `front/read`:** `buildfile`; `cursor`; `roles`; `surface`; `token`.
(Read by the lint, 09 §9. As the text of 2026-12-27 stands; `surface` comes in when its three functions that take and give no type of it are moved.)

## 4. The trees
`L` marks a leaf.
```
read surface                       line: lex L → lay out L → parse file L
file values                        line: read surface → declared values L
```
Stage 3 as built is two joins and four leaves. Each of `lex`, `lay out` and `parse file` is a
pass over a state of its own (`Lex`, `Levels`, `Cursor`), and what stands under it is the inside
of its file (09 §9): no compose file holds those names, K8 does not read the block below, and
the two knots of the parser, `row` (expressions) and `type`, one for each tree it makes, are
recursions of that file. Until 2026-12-27 this section drew them as joins of the stage, which no
compose file ever held.

**Inside the three leaves** (not a tree of joins; K8 reads the block above only):
```
lex                                until stable: take token, by the place → tokens of L
└─ take token                      choose on class at L (the byte and the mode in hand)
   └─ word token L · name token L · number token L · mark token L · bracket token L · space L · new line L · comment token L · open text L · text part L · code open L · code close L · close text L

layout                             line: lines of L → fold line laid → close all L
└─ line laid                       line: close left L → meet L → fold the tokens of the line: token laid L

parse file                         many: item
├─ item                            choose on Cursor.item start
│  ├─ signature item               in a row: the kind word, the slots (many: slot), `=>`, type ⟲; the variants of `arch` nested
│  ├─ type item · import item · export item · module item · agent item      in a row, one each
│  ├─ clause item                  in a row: row ⟲, `=`, body
│  └─ an error item                Cursor.recover
├─ body                            choose on Cursor.body start: a block (many: statement) · options (many: arm) · row ⟲
├─ row ⟲                           many: atom
│  └─ atom                         choose on Cursor.atom start: literal L · word L · name L · mark L · text (many: part; a code part is row ⟲) · group (row ⟲) · list · lambda · mask; then an index
└─ type ⟲                          choose on Cursor.type start: named with its arguments · list · tuple · function · tensor · rest
```
**The declaring of stage 4, as built (2026-12-27).** It has no join in a compose file of
`front/meaning`: the line of the driver (`driver/stages`) asks four leaves of that folder in
their order, and then `read program` (10): `load sources` (the files, from the entry by their
imports, each read through `read surface`), `rows of files` (the table of symbols, every item
folded along from the rows of the built-ins), `scopes of` (for each file its tiers: its own, its
direct imports, what they export, the built-ins), `signatures of` (each written signature
resolved in the scope of its file). Until this date this section drew them as seven joins
(`declare`, `files`, `load file`, `symbols`, `declared`, `scope of`, `signatures`) that no file
held. What stands inside each is said with its row in §6.
In strict mode the same line asks `strict program` (12) right after `read program`, over the
trees of the files that no library brought, and before any function is typed: it is the last
reader of the trees of S, so none stands while stage 5 works (FINDINGS E989). `strict values`
(12) is asked by the line of stage 6, after the facts. The mode is a choice of the driver's line
(`asked writing`, `asked dropping`); no function of a stage takes it.
The leaves of the layout were `line step` and `token step` until 2026-12-22: 01 F5 refuses a name
whose last word is `step` (FINDINGS E71). `token laid` has two leaves under it, `flat token laid`
and `mark laid`.

A written type is not read by the walk family. The walk family visits one node at a time and
gives a tree of the same kind; a written type is a row of names side by side (`Map K V`), and
which names are the arguments of which is a fact of the row: the number of parameters of each
declared type cuts it (FR-COMP-013 point 1), and the variables of the signature are counted as
they are met. So 3d reads it by a recursion over the written type: `one type` for a type that
stands alone, `pieces` for a row cut by the parameters of its names, `run type` for a row that
makes one type, with the variables passed along. Here the walk and the work are in the same
functions: law 6 is set aside at this one place, for law 1 (the cut is a fact of the row, not of
a node), and the reason stands here as 01 asks (FINDINGS E100).

## 5. The combiners, as compiled
```ridgun
fn :: lex [Int] => Out [Token]
      lex bytes =  start lex bytes until stable take token by at -> tokens of

fn :: layout [Token] => Out [Token]
      layout ts      =  lines of ts -> fold (st line => line laid st line) no levels -> close all

fn :: clause item Cursor => Parsed SItem
      clause item p =
        row p                        -> head
        row (expect (rest head) 2)   -> body
        Parsed (SOne (SClause (got head) (got body))) (rest body)

fn :: row Cursor => Parsed [SExpr]
      row p =  many p (can start atom) (atom)

fn :: files Int => Out [SFile]
      files entry =  closure from [entry] (imports of) -> each load file -> gather

fn :: scope of SFile Rows => Scope
      scope of f     rows =
        || own tier f rows      -> a
        || direct tier f rows   -> b
        || exported tier f rows -> c
        || builtin tier rows    -> d
        Scope a b c d
```
A rule of the grammar that is "one after another" is a `line` whose steps are named, ending in the
constructor of its node. It holds no test: what may start, and where to restart, are asked of `Cursor`.

## 6. The leaves and their contracts
| Leaf | Takes | Gives | Never |
|---|---|---|---|
| `lex` (`lexer`) | the bytes of a file, its file, the spellings of the table of marks | in an `Out`, its tokens | lays out; reads a file |
| `lay out` (`layout`) | the bytes, the marks, the tokens | in an `Out`, the tokens with those the columns make (`Open`, `Next`, `Close`) | reads a word |
| `parse file` (`parser`) | the bytes, the marks, the file, the tokens laid out | in an `Out`, the file as written (S), with an error node where a rule did not read | joins two words into a name; applies an operator |
| `signatures of` (`sigs`) | the rows with their lines, the scopes | in an `Out`, each written signature resolved: its types by the tiers of its file, a diagnostic and `TError` where a name is none; the one place a written type is read | reads a body |

**Operations of types that a join asks** (2026-12-27). Each had a row here while its file held leaves too; the file is one of types now (09 §9), so its contract is its header in the code. What each takes and gives, as the row said it:
- `declared values` (front/read/buildfile): takes the S of a build file; gives the values it declares.
- `load sources` (front/meaning/files): takes what the driver read of the world, the embedded library, the path and the text of the entry; gives in an `Out`, the files of the program as trees, from the entry by their imports, each found by the one ordered search (FR-COMP-028, FR-COMP-029); a diagnostic with the places searched.
- `rows of files` (front/meaning/declare): takes the files as trees; gives in an `Out`, the table of symbols with its lines: each declaration, constructor and field with its owner, from the rows of the built-ins; a diagnostic at a second declaration of one template in one module (ADR-0031).
- `scopes of` (front/meaning/scope): takes the files loaded, the rows; gives in an `Out`, for each file its scope: the tries of the templates of its own tier, its direct imports, what they export, the built-ins (ADR-0031 rule 1).

**Inside the leaves** (their own functions, called from their file only; no rule of 09 reads these):
- `class at`. Takes: the lexer's state. Gives: the class of the byte in hand, in the mode in hand; `End` after the last. Never: reads the next byte.
- `word token`, `name token`, `number token`, `mark token`, `bracket token`, `space`, `new line`, `comment token`, `open text`, `text part`, `code open`, `code close`, `close text`. Takes: the state at a byte of their class. Gives: the state after the longest token of that class; a number out of range is a diagnostic and a `Bad` token. Never: decides a keyword; looks at the rest of the line; gives 0 for what is wrong.
- `mark token`. Takes: the state at an operator byte. Gives: the longest spelling of the table of marks. Never: holds a list of operators of its own.
- `lines of`. Takes: the tokens. Gives: the lines, each with the column of its first token. Never: —.
- `close left`. Takes: the levels, a line. Gives: a `Close` for each level the line is left of. Never: —.
- `meet`. Takes: the levels, a line. Gives: `Next` when the line stands at the column of the level in hand; for options, only when it starts with `\|`, else the list is closed first (FR-COMP-041 point 4). Never: opens a level.
- `token laid`. Takes: the levels, a token. Gives: a level opened after a token that asks for a body, or for the first `\|` of a list, at the column of its line; a group pushed; its closer popping what was opened inside. Never: reads a column inside a group.
- `close all`. Takes: the levels. Gives: every level closed; the tokens and the diagnostics. Never: —.
- the `Cursor` questions. Takes: the place. Gives: which rule can start here. Never: consume a token.
- `literal`, `word`, `name`, `mark`. Takes: the place. Gives: the node of one token. Never: join two words into a name; apply an operator (stage 4 does).
- `imports of`. Takes: a file. Gives: the files its imports name, each found by the one ordered search (FR-COMP-028, FR-COMP-029); a diagnostic with the places searched. Never: guesses a path.
- `declare item`. Takes: the rows, an item. Gives: in an `Out`, the rows with its symbols: the declaration, each constructor and field with its owner; a diagnostic at a second declaration of one template in one module (ADR-0031 rule 6), but not for the kinds that may share a name. Never: reads a body; expands one declaration into others.
- `own tier`, `direct tier`, `exported tier`, `builtin tier`. Takes: a file, the rows. Gives: the trie of the templates of that tier (ADR-0031 rule 1). Never: looks a name up.
- `resolve type name`. Takes: a written name, the scope of its file. Gives: the type symbol, by the tiers; a diagnostic and `TError` when none. Never: is repeated anywhere: this is the one place a written type is read.

## 7. What working this out changed
**In 04.** The parser is combiners all the way down: its leaves are single tokens, and its tests are
questions asked of `Cursor`. The graph of files and the closure of `export` are one general part,
`closure from`, which is also `reach` of stage 8. The state `P` is named `Cursor`.
**In 09.** `closure from` gets its row. A `line` may name the results of its steps and end in a
constructor (a rule of grammar "in a row").

**Decided** (04): the column rule is one for options, blocks, clauses and items. FR-COMP-048 states it.
