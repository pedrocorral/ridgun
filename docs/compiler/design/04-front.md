---
id: DESIGN-COMP-04
title: The front end — text to tokens, to the surface tree, to symbols, to the core tree
status: accepted
related: [ADR-0047, ADR-0031, ADR-0036, ADR-0028, FR-COMP-041, FR-COMP-014, FR-COMP-032, FR-COMP-039]
read_when: Before writing or changing the lexer, the layout pass, the parser, the loading of files, the table of symbols or the reading of names.
---
# 04 — Stages 1 to 4: reading

Each section gives: input and output, the state, the algorithm in steps, the cost, the errors, and
what it replaces. Types are those of 03.

## Stage 1a — the lexer (`front/read/lexer`)
**In:** the bytes of one file and its `File`. **Out:** `[Token]`, `[Diag]`.
`Token = kind: TokKind, span: Span`. The text of a word or literal is `source[span]`; a token holds no
copy and no line number.

1. One loop over the bytes. The first byte chooses a class (letter, digit, quote, bracket, operator
   byte, space, newline, `-` `-` comment). Each class has one function that takes the longest token.
2. Operators come from the table of marks (`common/builtins`: spelling, level, side). The lexer tries
   the spellings longest first. A new operator is a row, not a clause.
3. A lower-case word is `Word`; an upper-case one is `Name`. **No keyword is decided here.** `fn`,
   `type`, `do`, `with`, `not`, `otherwise` are `Word`s; the parser knows where the grammar asks for
   one. The lexer never looks at the rest of the line.
4. Numbers are read in 64 bits with the overflow test that exists today. A number out of range is a
   `Diag` and a token `Bad`; the parser turns `Bad` into an error node. It is never the value 0.
5. A text with code inside (FR-COMP-039) is lexed with a stack of modes: `"` opens `TextOpen`; text
   bytes give `TextPart` (escapes decoded once, here); `{` gives `CodeOpen` and pushes "code"; the
   matching `}` gives `CodeClose` and pops; `"` in text mode gives `TextClose`. Code inside is lexed by
   the same loop, so it has real spans and may hold a text again.
6. Comments are tokens (`Comment`) with their span, kept in a side list for the formatter.

**Cost:** one pass, each byte seen once. **Replaces:** places by counting tokens; `TokBadInt` as three
things; `classify placed word`, `ends a quota header`, `code brace end`; four scans of each text.

## Stage 1b — layout (`front/read/layout`)
**In:** tokens. **Out:** tokens with three made tokens: `Open`, `Next`, `Close`. After this pass no
stage looks at a column.

The rule is the off-side rule, used for *every* nested thing: items, clauses, blocks and the lists of
options of FR-COMP-041. State: a stack of `Level = kind: (Item | Block | Options | Group), column: Int`.

For each line (its first token `t` at column `c`), outside a group:
1. While `c` is left of the top level's column: write `Close`, pop. (One line can close several.)
2. If `c` equals the top level's column: write `Next`. For an `Options` level this needs `t` to be
   `|` (or `||`); any other first token closes the list first (FR-COMP-041 point 4).
3. If `c` is right of it and step 4 opened no level: the line goes on with the current element. It
   must be a line that goes on (FR-COMP-048 point 4): the line before ends with an operator that
   waits for its right operand (the table of marks), or `t` is `->`. Else a `Diag` that gives the
   column of the level, and the line is read as `Next`.
4. A token that *asks for a body* (`=`, `=>`, `->` at the end of a line) makes the next line open a
   `Block` at its own column, which must be right of the line that asked (point 7: else a `Diag`).
   A `|` that is the first of its list opens `Options` at the column of **its line** (point 1); more
   `|` on the same line belong to that list (point 5).
5. `(` and `[` push `Group`; their closer pops every level opened inside (point 6) and the group.
   Inside a group the columns do not open blocks.
6. The line breaks before a line are held until its first token is known, so the `Close`s are
   written before them (the repair of FINDINGS B27 stays).

Items use the same rule with the column of the file: a line at column 1 is `Next` of the level `Item`.
So a declaration, its clauses and their bodies are delimited by the same three tokens.

**Cost:** one pass. **Errors:** `|.` written (point 9); a body line not further right (point 7).
**Replaces:** `line has equals`, `line has fat arrow`, `is top decl start`, `split top decl chunk`,
eleven line scanners and seven recovery skippers of the parser.
**Decided:** the column rule is one. Points 1 to 4 of FR-COMP-041 hold for a block, a clause and an
item as for an option: it is what every program does and what the formatter keeps (`fmt keep
levels`). FR-COMP-048 states it. The installed compiler does not check it (it takes a line of a block at any
column); this pass does, and the comparison run of step 1 lists every source that breaks it.

## Stage 2 — the parser (`front/read/parser`)
**In:** tokens with layout. **Out:** `SFile`, `[Diag]`. It knows no declared name.

State: `Cursor = toks: Loci Token, at: Int, diags: [Diag]` — one record. Every rule of the grammar is
one function `Cursor => Parsed node` (the node and the cursor after it; 15). There is no other way to thread the state, so there are no `finish…`
functions.

Grammar, as functions (recursive descent; one token of look-ahead is enough because layout marked the
ends):
- `file` = items separated by `Next` at the item level.
- `item` chooses by the first `Word` followed by `::` (`fn`, `op`, `idem`, `arch`, `module`, `agent`)
  or by the first `Word` alone (`type`, `import`, `export`, `opaque`, `expand`). Anything else is a
  clause of the signature before it, or an `SItemError`.
- `signature` reads the row after `::` up to `=>`: lower-case words are `Word` slots of the template,
  every other element is a type and a `Hole`. The result is `words: [Slot]`, `params: [SType]`,
  `result: SType`. `idem` and `arch` are kinds of the same node; the variants of `arch` are items
  nested in it by layout. Nothing is expanded into other declarations.
- `type` gives `SType = Named [Word or Name] [SType] | ListOf | TupleOf | FunOf | TensorOf SType [SDim]
  | Rest SType | STypeError`, each with its span. A type is never a text.
- `clause` = `row` `=` `body`. The row left of `=` is kept as written; stage 4 matches it against the
  template to find the patterns.
- `body` = an `Open … Close` block of statements, or one `row`, or an options list.
- `row` = atoms and marks side by side until a token that ends it (`Next`, `Close`, a closer, `=`,
  `=>`, `,`). It gives `Row [SExpr]`. **No operator is applied and no name is joined here.**
- `atom` = literal, text (`Text [TextPart]`, each code part parsed by `row`), `Word`, `Name`, `Mark`,
  `( … )`, `[ … ]`, a lambda `(params => body)`, an index `e[…]`, a mask `(+ _ +)`.
- `options` = `Open` of an `Options` level, then arms `| row => body` separated by `Next`.

**Errors and recovery.** Where a token cannot start what is read (FR-COMP-041 point 11), the parser
writes one `Diag` at that token and makes an `SError` node; then it skips to the next `Next` or `Close`
of the level it is in, or to the closer of the group it is in. Layout tokens are the only places it
re-starts. It never invents a value.

**Cost:** linear. **Also offered:** `print : SFile => Text` (`front/read/print`), the base of the
formatter; the round trip `print (parse x)` is a golden test.

## Stage 3 — declare (`front/meaning/files`, `symbols`, `scope`, `declare`)
**In:** the path of the entry file. **Out:** `Program = files, symbols: Loci SymInfo, scopes, bodies:
[(Sym, [SClause])]`, `[Diag]`. The driver gives a function `read : Path => Maybe Bytes`; this stage
does no I/O itself.

**The fields of a constructor stay in its row** (decided 2026-12-29 by the design session with the owner's yes; not built yet; FINDINGS E1081): the names of
the fields of a constructor of the registry are in the row that 3b makes and are read from it in
3d. Until then 3b lets them go and 3d finds them again.

**3a. The graph of files (ADR-0036).** A worklist from the entry file. For each file not yet seen (by
its normal path): lex, layout, parse; for each `Import` item find the file by **one** ordered search
(the project root first, then the packages the build file declares: FR-COMP-028, FR-COMP-029); add the
edge. A file not found is a `Diag` at the import, with the places searched. A bundle is opened into
its files and treated the same. The prelude is a file of the compiler's library, embedded as data by
the build, and is the first node.

**Who opens a bundle** (decided 2026-12-30 by the design session, for 1.2.0.0). The driver. The
format of a bundle, read and written, is one file, `driver/bundles`: `bundle opened` reads it and
`bundle v2 text` writes it, and what is written, read again, gives the same files (a test). The
driver writes a bundle (02, a library stops after stage 6), so the one home of its format is there
(law 3). The world the driver gives this stage has the opener beside the reader of a file and the
lister of a folder. It takes the path of the bundle and its text, which the search has read
already, so a file is read once. It gives `Bundle = BundleOne | BundleHeld Held [Held] |
BundleWrong String`: a text that is no bundle is one file; a bundle holds one file at least; what
does not read is said, and is a `Diag` at the import (law 5). A form has its readers in a list of
pairs, a form and its reader, and a form that is not in the list is said. From the first file on
every line has its place in the form, and every byte too, or the bundle does not read: a word
added later is another form with another number. The lines before the first file are for a
person and are not read. So stage 3 cuts no text (01 §9) and does no I/O: a bundle is a thing of
the outside that holds files, as a folder is. Until 1.2.0.0 `front/meaning/files` read and wrote
the two formats itself, and a line it did not know was passed over. Not chosen: a reader and a
printer of its own in `front/read`, named in 01 §9: one more place that may cut text, in the front,
for a format that is no source of the language; an opener that takes the path alone, which reads
the file a second time.

**3b. Symbols.** One walk over the items of every file, in the order of the graph:
1. Each `module ::` section makes a `KModule` symbol. Each declaration makes one `Sym` with its
   `words` (the template), kind, module and span; each constructor and field of a type makes one with
   its `owner`. The built-ins were put in the table first, from the registry.
2. Two declarations of one type name in one module are a `Diag` at the second, naming the first
   (ADR-0031 rule 6): the template of a type is its name, whole here. The kinds the language lets
   share a name (constructors shared by types, FR-COMP-005; a field of two records) stay as several
   symbols of one spelling. **Nothing is said here of two functions or two operators**: whether two
   such declarations are one function, two functions of one name, or a fault is known only where
   their types are read, 3d (decided 2026-12-30: FR-COMP-005 point 3, the owner; not built in 1.1.70.2). Until then 3b joined or refused them by their words with a hole
   for each word of type (`declared key`), which is not their template: `fn :: tree of Box Int`
   (one parameter) and `fn :: tree of Int Int` (two) were joined and refused.
3. Clauses are attached to the signature item they follow (layout already nested them).

**3c. Scopes.** The names of a program are held once (the owner, 2026-12-30: FR-COMP-047 point
11, commit f8f9ef24; "Ok, acepto tu solución"; not built in 1.1.70.2). One index holds the
templates of every module of the program: one trie (below), built once, each symbol at the node
where its template ends, with the module that declares it. A file holds no template. Its scope
is `Scope = seen: module → Tier`: which modules it sees and at which tier, in the order of
ADR-0031 rule 1: its own module; the modules imported directly; the closure of `export` (a search
over the graph of modules with a seen set); the built-ins. An alias (`import … as m`) is a map
`m → module` (ADR-0028).
A name is found by one walk of the index, which meets at a node the symbols of the modules the
file sees. What a nearer tier hides is by name and is worked out before any walk: a symbol is
hidden when a nearer tier has a symbol of the same name, whatever its template. Every reading
of the symbols left is of one rank, and the walk chooses among them by its own rule (the
longest), from whatever tier: with `f _` of the file's module and `f _ to _` imported,
`f a to b` is the imported one. A name written with its module keeps the readings of that
module alone.
The code has it so (the executor's reading of the tree of 1.1.70.3, 2026-12-30: `Templates` is
one value for the program, `Scope` holds no template). The first text of this paragraph, the
same day, said that the nearest tier with a reading hides the farther ones; that would have
changed which reading a program gets, and was wrong.
At 3c the index holds the templates of the types alone: the template of a type is its name,
whole at 3b.
*Cost*: building it, in proportion to the declarations of the program; a scope, the modules the
file sees; a search, the items of the name and the readings it ends on in the whole program,
never the number of modules the file sees. What is hidden is worked out once for a section,
over the names that more than one of the modules it sees declares: that is the one part not
in proportion to the program alone, and its case measures it. *What it replaced*: this paragraph said both "each
tier is one trie holding the templates of its modules" and "the templates are one value beside
the scopes"; read the first way, a module seen by 200 files is copied 200 times and stage 3
grows as files times names. *Not chosen*: one index for each module and a list of them for each
file (nothing is copied, but each search walks every module the file sees, long along chains of
`export`); a mark at each node of the modules below it, to leave early a branch the file does
not see (a second copy of who declares what, to be kept true; the readings of a name in modules
not seen are few).

**3d. Signatures.** Each `SType` is resolved in the scope of its file into a `Type`: a name is looked
up among the type symbols by the tiers; a type variable is what the language says one is; the result
is the `Sig` of the symbol. A name not found is a `Diag` and `TError`. This is the only place where a
written type is read.
Every row that is not a type enters the templates here, with the template of its signature, each
once. It cannot enter at 3c: a template has a hole for each parameter, and how many parameters
`fn :: tree of Out SFile` has depends on the parameters of `Out`, known only when 3d finds `Out`
in the scope. A template made before would read `tree of x` as two holes (FINDINGS E97).
**Which declarations are one function** is decided here and nowhere before (decided 2026-12-30: FR-COMP-005 point 3, the owner; not built in 1.1.70.2). Of the
declarations of functions and operators of one module, by the template and the `Sig` each has now:
- the same template and the same `Sig` (the same types in every place, the names of their variables
  of type apart): one function. The later declaration gives its clauses to the first, and whether
  they may be joined is told where their patterns are read (FR-COMP-005 point 3, merging; stage 4);
- the same template and another type in one place at least: several functions of one name. Each is a
  symbol, and the name gives them all (`Among`), as an operator of several types does and as a
  constructor of several types does: one rule for every kind that may share;
- another template: another name, as before. The same words with another number of parameters are
  not decided by the owner (the same point of the requirement), and nothing here decides it: they
  are two templates, and what the reading of a row says of two such templates stays what it is.
One function says whether two `Sig` are the same, and the row of a symbol holds its `Sig`, so no
key of text stands for a declaration. Not chosen: the comparison at 3b with the types as written
(a type is read in one place, 3d; two spellings of one type would be two functions); a key of
words and count of parameters with the types compared later (two homes for "is it the same
function").

**Cost:** linear in the size of the sources plus the edges of the import graph.
**Replaces:** `ModCtx` and its 14 fields; the five collision tables; `"module.name"` keys; the alias
lists; `shadow builtins`; guessed import paths; `expand cpu ops` and the marker functions.

## Stage 4 — reading names (`front/meaning/template`, `reader`, `core`)
**In:** one clause (its row and body as S), the `Scope` of its file, the symbol it belongs to.
**Out:** the `NFn` of the symbol. This stage implements ADR-0031 and FR-COMP-014; their examples are
its golden tests.

### The trie of templates
A node has edges `Word w → node` and `Hole → node`, and a list of the symbols whose template ends
there, each with its module. For `add _ to _`: `Word add, Hole, Word to, Hole`. It is built once for the program at stage 3 (3c).
For a template with a first operand, FR-COMP-014 gives that operand one more place, before the call.
So the same symbol is also entered under its **subject form**: the first `Hole` moved to the front
(`_ add to _`, `_ map _`), marked `subject`. A constructor is a template too (`Some _`).

### Reading one row
1. **Operators first.** Every operator is a row of one table (`operators`, `common/builtins`): its
   spelling, written with a mark or as a word, its level, how it joins. The lexer and this stage
   read the same table. A `Mark` is never a word of a name. A word operator is a `Word` of S
   (03 §4) and is an operator only where no reading of the names from its place takes it as a
   word: `mask xor 6 3` reads the name, `a xor b` has no such name. The operators of the row,
   marks and words, are then joined by their levels (`->` is the lowest); a word operator stands
   below the marks of comparison, so `x == 1 and y == 2` is two comparisons joined (FINDINGS
   E102). What lies between two marks is a
   *segment*. Each mark becomes a call of the operator's symbol (or `Among` its declared symbols).
2. **A segment is a call.** `segment(i)` walks the tries from item `i`. At a trie node, the next item
   may go two ways:
   - along `Word w`, when the item is the bare word `w` — a local of that spelling included
     (ADR-0031 rule 3) — and it is **not in parentheses**;
   - along `Hole`, when the item is an *operand*: a literal, a group, a list, a lambda, a text, a
     local, or a **name written whole** (a walk of the tries from that item that uses only `Word`
     edges and ends on a symbol: a function given as a value, or a name of no operands).
   Both ways are tried (the walk is a small search). Each end on a symbol is a *reading*: the symbol,
   its operands, the number of words used, the next item.
3. **Choose.** Among the readings from item `i`: the one with the most words wins (rule 2). Two
   readings with the same number of words and different templates are an ambiguity: a `Diag` that
   names both templates, and `NError`. No other order exists: not the order of declarations, not the
   order of imports.
4. **Resolve.** The words chosen are one name. It goes to its declaration by the tiers: the first
   tier that has the template gives the symbol; several symbols there give `Among` when their kind may
   share, else a `Diag` (rule 4) Functions and operators of several types are such a
   kind (3d); stage 5 chooses among them by the types (05, `Choose`).
5. **One rule for the rest.** A segment is a head followed by the operands given to its value; the
   head is the reading from the first item with the most words. A value in first place with no name
   after it is the reading with zero words, so `f x y` with a local `f`, a lone value, and items left
   after a call are the same case: `Apply`. Whether the value can be applied is a question of types
   (stage 5). A bare word that starts no reading is a `Diag`; when some template has all its words
   here but in other places, the message names that template (rule 2: `add to 3 5`).
6. **The pipe.** `e -> seg` is the segment whose first part is `e`: the subject form does the rest.
   The forms after `->` that are not names (`-> v` binds, `-> ()` drops, `-> | p => r` matches) are
   told by one function before any trie is asked.
7. **A module word** (ADR-0028) in front of a segment keeps, of what the walk ends on, the readings of that module alone.
8. **A hole has a kind** in the data of its template: it takes one item, or all that follows (a
   built-in word such as the negation). No rule names a word.

The search does not read operands: it runs on the items classed as "bare word" or "value", and the
operands are read once, after the head is chosen. So there is no memo and nothing is read twice.
How these functions are joined is in `10-compose-names.md`.

**Cost:** for a row of `n` items and templates of at most `k` slots, at most `n × k` trie steps times
the two ways; in practice linear. Nothing depends on the number of declarations of the program,
nor on the number of modules a file sees (3c).

### Locals and patterns
One scope of locals for the clause: a stack of maps `text → Local`. The row left of `=` is matched
against the template of the clause's own symbol: the words must stand in their places; each `Hole`
takes one item, read as a pattern (`NPat`): a new word binds a `Local`; a `Name` is a constructor,
resolved by the tiers; a literal, a tuple, a list pattern, `_`. A name bound twice in one pattern is a
`Diag`. Each binding form of a body (`v = e`, `e -> v`, a lambda, an arm) pushes its locals for the
part of the body it covers. A use of a local is `Var Local`: two locals of one spelling never meet.

### The builders of `core`: every sugar ends here
One function for each surface form; each gives nodes of N and nothing else.
| Written | Built |
|---|---|
| the clauses of a function | one `NFn` whose body is `Match params arms` |
| `\| c => r` guards, `otherwise` | `Match [] arms` with conditions |
| `e -> \| p => r` | `Match [e] arms` |
| `a -> f b`, `xs map f` | `Call f [a, b]` |
| `e -> v`, `v = e`, `a, b = e` | `Let pattern e rest` |
| `e -> ()`, a line whose value is not used | `Then e rest` |
| `"…{e}…"` | calls of the text built-ins on the parts |
| `r with f = e` | `Update r [f = e]` |
| `a_ij`, `a_ij = e`, `m[i, j]` | `Tensor` forms with the tensor and its index list as parts |
| `\|\|` lines | `Par binds result`, the binds in written order; their graph is found from the locals they use |
| `with timeout …`, `with region …` | `Scope kind argument body` |
| `(x => e)` | `Lambda pats e` (not lifted) |

After this stage the verifier of N checks: no `Word`, no `Row`; every `Local` is bound before its
use on every path; every `Callee` is a symbol of the table. It reads what is kept beside the tree
by number too (from 1.2.0.0; FINDINGS E1146): the places kept are those of the locals 0 to n - 1
and of no other, and each node a pipe gives is a node of the function. What a later stage reads by
a number is checked where the number is made, or a number of no local and of no node is believed.
It checks too that no two binders of a function have one identity (09 §7; decided 2026-12-30, not
built in 1.1.70.1): an identity is a place, and two locals at one place would be one local to
every stage after.

**Replaces:** the encoding pass (`__U__`, `__S__`); `rd tab` rebuilt at eight sites; the seven guards
of `rd read callee`; `unimported join`; `norm expr`; the lambda lifter (`desugar.ridgun`; in the parser up to 1.1.68.19); eight walks of
each body in `resolve`; "as written" for a name not found.

### What was written and N does not keep (`Written`)
(decided 2026-12-29 by the design session with the owner's yes; not built yet; for 1.1.70.0)

N holds no word, no group and no pipe (02), so two ways of writing one call give the same N. Two
rules of 1.1.70.0 need a fact of the writing that only this stage knows, because only here is it
known which words are calls. That fact has one home and one type: `Written`, facts of the writing
by place, keyed as the facts by node of stage 6 are keyed (the number of the node). N does not
change, and no other stage learns how a thing was written.

- **An operand given by a pipe** (FR-COMP-051). The value of a pipe enters a row in one place,
  `read into` of `front/meaning/compose`: there its node is marked "given by a pipe". Every other
  operand is written inside its call, with no mark: the operand of an operator is a segment and
  never was a part of S of its own, so a mark on what is written inside would have several makers
  and would miss it. (First written here, the same day, as a mark "written inside" on an operand
  that came as `InS`; that did not fit the sources.) Stage 4 gives these marks with N, for the
  reading kept only: a reading given up leaves nothing. Stage 4 holds no rule of style and reads no flag: the
  rule of depth is a leaf of `strictness` (05).
- **Where the value of a pipe goes** (FR-COMP-014; decided 2026-12-30 by the design session,
  FINDINGS E1171; not built in 1.1.70.1). The value of a pipe is the first operand of the name the
  row after it begins with. Which name a row begins with has one home, the reading of a row: the
  words that form a known name with its operands are that name, also when the first of them is a
  local (docs/lang/spec.md, "Natural-language spaces"). So with a local `next` and a function
  `next start`, the lines `6 -> next start`, `next start 6`, `6 next start` and
  `6 -> next start _` give one N. A local at the head of the row is a value that takes the value of
  the pipe (a function held in a local, a lambda, options in parentheses) only where the reading
  finds no name that begins there. No function says where the value goes from the locals alone: up
  to 1.1.70.1 `piped to` does, and the first of the four lines is refused. Not chosen: the local
  first whenever a local of that word is in scope (a call written in place would go on building
  and the same call written as a pipe would not: one rule read two ways).
- **A pair of parentheses that changes nothing** (FR-TOOL-001). This is an entry of its own in
  `front/meaning`, asked by the formatter and by nothing else; a build does not pay for it. It
  takes the pairs of a function from the inside out, each asked once. A pair goes when the
  function read again without it, and without the pairs already gone, says the same: its N,
  places aside, and as much of strict mode. "The same N but for places" is one function. The
  entry calls the reader of this stage; it has no table of operators and no list of names of its
  own. What is read again is the function and not the row: a row is read in the locals the
  statements before it bound, and only the reading of its function makes them. So a pair costs
  one reading of its function, and a file the sum over its functions of pairs times size; a
  function is small by the rules of writing, so the cost grows with the file and not with its
  square, and a build pays none of it. (Decided 2026-12-30, FINDINGS E1115. First written here
  as "the row without it is read as the same N"; that asked for an entry that reads a row in
  locals handed in, a second door into the reader kept for the formatter alone. Not chosen.
  The executor's measure of the first form, each pair asked more than once: 0.39 s for the
  largest file of the compiler, 0.044 s before the rule.)

**`||` lines wherever they stand** (FR-COMP-003, 1.1.70.0). The `||` lines of a block serve that
block whether they stand before its code, after it, or under an alternative or an expression
(then they serve that one). The builder gathers them into the one `Par binds body` of what they
serve. Where they stood is writing and ends here: N says which values serve which code, and no
moment. **A line that ends in several names** (`e -> k, p`; FR-COMP-014 point 3) is a `Let` with
the pattern of a tuple, as `k, p = e` is.

## What the tools read
`stable format` is `print` of S with the comments put back by span; it changes spaces and line breaks
and nothing else (a change of code is a migration tool, run once and deleted), but two things from
1.1.70.0 (FR-TOOL-001; owner, 2026-12-29). It leaves out a pair of parentheses that changes
nothing, so the program stays the same: which pairs those are it asks of stage 4 (`Written`,
above), so it loads the imports of the file as `stable check` does, and a file whose names do not
resolve, or that has a fault, keeps every pair. And it writes one empty line between a group of
`|` lines and a group of `||` lines at the same column, which is spaces and line breaks.
`ridgunc struct` reads the items of S and the call graph of N. `--strict` is a set of checks over
S, and one over the tree with `Written` (the depth of a call, 05). None of them reads a line of
text.
