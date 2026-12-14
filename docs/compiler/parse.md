# src/main/ridgun/lib/front/read/surface.ridgun, cursor.ridgun, parser.ridgun and compose.ridgun: function reference

Source: `front/read/surface.ridgun` (S), `front/read/cursor.ridgun` (the cursor), `front/read/parser.ridgun` (the rules), `front/read/compose.ridgun` (the wiring: `surface of`, bytes to S), 1.1.68.38, 08 step 1 (TASK-0180, TASK-0181). Stage 2 of 04: the tokens of one file, laid out by stage 1b, to S. The reader in use is the one of `parser.md` (in `front/read/rtree/`); step 2 (TASK-0172) makes the driver read with these and deletes that folder.

## Why
04 stage 2: recursive descent on the made tokens. The layout has written every nested part as `TOpen` … `TClose` and every next element as `TNext`, so the parser reads no column and needs no lookahead past a part. The role of a mark (`=`, `=>`, `,`, `|`, `||`, `::`, `:`, `...`, `*`, `+`, and every operator) is a row of `grammar marks`, read once per file; a new operator is a row of the table of marks, not a rule.

No name is known at this stage. A row keeps its atoms side by side (`SRow`), and a list of `|` options is one node (`SArms`): whether they are guards or alternatives is decided by stage 4, since the `->` that makes them alternatives can stand a block away (ASSUMPTIONS A16). Types side by side are kept as written (A17).

One fault, one diagnostic (FR-COMP-041 point 11): a rule that refuses notes one diagnostic and skips to the end of its part (`skip level`), and a closer or a `take if` that finds a fault already said there says nothing more (`said count`). The words name the token and what it cannot start, or what is missing and whether the line or the file ends.

## Measured
`tests/runtime/run-parser.sh` (TS-COMP-057), 1.1.68.38: a file of n lines of items, rows, texts and options, read by the lexer, the layout and the parser, grows as n in time and memory (10 000 lines in 655 ms and 159 712 KB, 20 000 in 1 315 ms and 309 212 KB); a call nested n deep with a chain of n `::` too (10 000 in 253 ms, 20 000 in 510 ms), with no limit of depth; every source of the compiler and of the suites that must build parses with no diagnostic.

## surface.ridgun (79 lines)
S, the surface tree (03, 04 stage 2): declarations, and bodies as rows of atoms. No name is known here, so a row keeps its atoms side by side for stage 4 to read; every node has its span.

| Function | File | Line | What it does | Cost and notes |
|---|---|---|---|---|
| `SFile` | surface.ridgun | 19 | A file: its items in order, and the spans of its comments (the formatter puts them back by span). |  |
| `SItem` | surface.ridgun | 21 | An item of the file: its span and what it is. |  |
| `SItemKind` | surface.ridgun | 30 | `SSignature`: the kind word before `::` (`fn`, `op`, `arch`, `idem`; "" for a signature written without one), the slots before `=>`, the types after it, and the items nested in it by layout (its clauses; the variants of `arch`). `SClause`: the row left of `=`, as written, and the body. A clause at the level of the file belongs to the signature before it (stage 3). `STypeDecl`: the words before `type` (`opaque`, `expand`), the name, its parameters, and the parts after `=`. `SImport`: the path as written and the name after `as` ("" without one). `SExport`: what follows `export`, as written. `SModule`: the words after `module ::`. |  |
| `SSlot` | surface.ridgun | 34 | A slot of a signature: a word of the name, a mark of the name (`op :: Int + Int`), or a type, which is a hole of the template (04 stage 4). |  |
| `SPart` | surface.ridgun | 39 | A part of a type declaration: a variant (its name and the types of its values) or a field (the words before its name, `mut`; its name; True when `:` is written after it; its type). One declaration writes one kind; stage 3 says it when both are mixed. |  |
| `SType` | surface.ridgun | 48 | A type as written. Types side by side are kept side by side: whether `Out A` is one type with its argument or two types depends on the parameters of `Out`, which stage 3 knows (ADR-0031, FR-COMP-013; docs/compiler/ASSUMPTIONS.md A16). `SNamed`: a name, with its module when written (`d.Config`). `SListOf`, `SGroupOf`: the types inside `[ ]` and `( )`. `STupleOf`: the parts of `( , )` or `[ , ]`. `SFunOf`: `(A B => C)`. `STensorOf`: a name with a shape, `Tensor[U32 * 4]`: the name as written, the element and the dimensions. `SRest`: `Int...`. `STypeError`: a token that cannot start a type, said in its `Diag`. |  |
| `STypeKind` | surface.ridgun | 50 | A type as written: a name, a list, a group, a tuple, a function, a shape with its element name and dimensions, a rest (`...`), or an error. |  |
| `SDim` | surface.ridgun | 52 | A dimension of a shape: a number or a word. |  |
| `SExpr` | surface.ridgun | 54 | An expression: its span and what it is. |  |
| `SKind` | surface.ridgun | 65 | `SLit`: a number or a text in single quotes. `SText`: a text in double quotes, its pieces and its code. `SWord`: a word that starts with a small letter (`map`, `m.name`, `a_ij`); `SName`: one that starts with a capital. `SMark k`: row k of the table of marks. `SRow`: items side by side, the spine of every expression. `SParen`, `STuple`, `SList`: `( )`, `( , )`, `[ ]`. `SLambda`: the parameters and the body of `(x y => e)`. `SMask`: `(+ _ +)`, True for `+`. `SIndex`: `e[i, j]`. `SBlock`: the statements of a block. `SArms`: a list of `\|` options, guards or alternatives: stage 4 tells them by what stands before the list (04 stage 4 point 6; ASSUMPTIONS A15). `SPar`: the lines of a `\|\|` list. `SBind`: `p = e`. `SWith`: `r with f = v, g = w`. `SQuota`: the words of `with timeout 100 do` and its block. `SError`: what could not be read, said in its `Diag`. |  |
| `SLiteral` | surface.ridgun | 69 | `LInt`: a whole number and its value; `LMinInt`: 9223372036854775808, a number only after a minus; `LReal`, `LRaw`: as written. |  |
| `STextPart` | surface.ridgun | 72 | A piece of a text with its escapes read, or the code of `{ }` as a row. |  |
| `SArm` | surface.ridgun | 75 | An option: `\| head => body`. |  |
| `SFieldSet` | surface.ridgun | 78 | `f = v` of `r with f = v`. |  |

## cursor.ridgun (325 lines)
The state of the parser (04 stage 2): the tokens left, the end of the last token taken, the depth of groups open, the diagnostics, the source, the roles of the marks, the file. The questions read the token in hand; the operations take it, note a fault, or skip to the end of the part in hand.

| Function | File | Line | What it does | Cost and notes |
|---|---|---|---|---|
| `MarkRole` | cursor.ridgun | 24 | The role of a mark in the grammar: the marks it reads by their place. Every other mark is an operator, which stage 4 applies. |  |
| `Cursor` | cursor.ridgun | 31 | `cur_toks`: the tokens from the one in hand on (no line breaks, no comments); `cur_at`: how many were taken; `cur_last`: where the last one taken ends; `cur_groups`: how many groups (`(`, `[`, the code of a text) the tokens taken left open; `cur_diags`: the diagnostics, the last first; `cur_src`: the source (the spelling of a word is its bytes); `cur_roles`: the role of each row of the table of marks; `cur_file`: the file. |  |
| `Parsed` | cursor.ridgun | 34 | A node, and the place after it. |  |
| `grammar marks` | cursor.ridgun | 38 | The roles of the marks, by their spelling: the one table the grammar reads (15 §1, a new operator is a row of the table of marks and nothing here). |  |
| `cursor at` | cursor.ridgun | 42 | A cursor at the first of the tokens `ts` of the source `src`, lexed with the marks `marks`. |  |
| `roles of` | cursor.ridgun | 45 | The role of each row of the table of marks given, from `grammar marks`. |  |
| `role of spelling` | cursor.ridgun | 49 | The role of a spelling in the grammar table, `MOperator` for one the table does not name. |  |
| `in hand` | cursor.ridgun | 58 | The token in hand; `Nothing` after the last. |  |
| `hand is` | cursor.ridgun | 64 | The kind of the token in hand: True when there is one and `pick` says yes of its kind. |  |
| `hand role` | cursor.ridgun | 70 | The role of the token in hand when it is a mark. |  |
| `token role` | cursor.ridgun | 75 | The role of a mark token; `Nothing` for any other token. |  |
| `at mark` | cursor.ridgun | 80 | True when the token in hand is a mark of the role given. |  |
| `at word` | cursor.ridgun | 87 | True when the token in hand is the word `w` (a keyword is a word the grammar asks for where it may stand, 15 §1). |  |
| `next at mark` | cursor.ridgun | 93 | The same question of the token after the one in hand. |  |
| `next at word` | cursor.ridgun | 98 | True when the token after the one in hand is the word given. |  |
| `next is` | cursor.ridgun | 103 | True when the kind of the token after the one in hand passes the test given. |  |
| `ahead is` | cursor.ridgun | 109 | The same question of the token `n` places after the one in hand. |  |
| `kind ahead` | cursor.ridgun | 112 | The scan of `ahead is`. |  |
| `next touches` | cursor.ridgun | 120 | True when the token after the one in hand starts where the one in hand ends: `e[i]` is an index, `e [i]` a list beside `e`. |  |
| `spelling` | cursor.ridgun | 126 | The bytes of a token (the lexer reads them, 01 §9). |  |
| `token is word` | cursor.ridgun | 130 | True when the token is the word `w`: the grammar asks for a keyword where it may stand. |  |
| `token names a type` | cursor.ridgun | 134 | True when the token is a name, or a word that is a name written with its module (`d.Config`). |  |
| `hand text` | cursor.ridgun | 141 | The bytes of the token in hand; "" after the last. |  |
| `hand span` | cursor.ridgun | 147 | Where the token in hand starts, as a span of no bytes; after the last, where the last one ends. |  |
| `span since` | cursor.ridgun | 153 | The span from `from` to the end of the last token taken. |  |
| `at end` | cursor.ridgun | 158 | True at the end of a part the layout made, of a group that is open, or of the tokens: no rule goes on here. A closer of no open group ends nothing: it is a token that starts nothing. |  |
| `ends here` | cursor.ridgun | 163 | True when a token of this kind ends the part in hand: a closer of a group only inside a group. |  |
| `is end kind` | cursor.ridgun | 168 | `TNext`, `TClose` and the closers of groups. |  |
| `is group closer` | cursor.ridgun | 174 | `)`, `]` and the end of the code of a text. |  |
| `is group opener` | cursor.ridgun | 181 | `(`, `[` and the start of the code of a text. |  |
| `take` | cursor.ridgun | 192 | The cursor after the token in hand. Each change takes the cursor apart once and makes it once (OPT-023, as the state of the lexer and of the layout). |  |
| `groups after` | cursor.ridgun | 198 | The groups open after a token: one more after an opener, one less after the closer of one. |  |
| `noted` | cursor.ridgun | 204 | The cursor with one more diagnostic. |  |
| `said count` | cursor.ridgun | 209 | How many diagnostics were said: a rule that finds its end missing after one was said inside it says nothing more (one fault, one diagnostic). |  |
| `starts nothing` | cursor.ridgun | 214 | The diagnostic of a token that cannot start `what` where it stands, or of the end of the line or of the file there (FR-COMP-041 point 11). |  |
| `after the end` | cursor.ridgun | 218 | The diagnostic of a token after the end of `what`: `what` ended before it. |  |
| `closer missing` | cursor.ridgun | 222 | The diagnostic of a closer that is missing before the token in hand. |  |
| `said at` | cursor.ridgun | 225 | A syntax diagnostic at the token in hand, with the rule it applies (FR-COMP-041 point 11). |  |
| `lines end text` | cursor.ridgun | 229 | `what is missing` at the end of the line or of the file; else the token in hand and `tail`. |  |
| `only closes` | cursor.ridgun | 237 | True when the tokens left are only `TClose`: the file ends. |  |
| `recover` | cursor.ridgun | 244 | One diagnostic at the token in hand, then on to the next place the layout made at the level in hand (`TNext` or `TClose`) or to the closer of the group in hand (04 stage 2): the diagnostic and the cursor there. The tokens of the parts and groups opened on the way are skipped whole. |  |
| `closer fault` | cursor.ridgun | 250 | The fault of a missing closer. The lexer keeps the end of a text and of its code, and at the end of the file it says each one still open (`not closed`): there the parser notes no second diagnostic for the same fault, and the node holds the diagnostic. Any other is noted (`recover`). |  |
| `lexer keeps` | cursor.ridgun | 256 | The closers the lexer keeps by its modes (FR-COMP-039): the end of a text and of its code. |  |
| `recover with` | cursor.ridgun | 262 | A diagnostic noted, and the cursor moved past the rest of the part in hand (`skip level`). |  |
| `skip level` | cursor.ridgun | 266 | Skip to the end of the level in hand: `depth` counts the parts and groups opened since. |  |
| `skip step` | cursor.ridgun | 271 | One token of `skip level`: an opener goes one deeper, a closer one up, a stray closer is taken, an end at depth 0 stops. |  |
| `is open kind` | cursor.ridgun | 280 | `TOpen` and the openers of groups. |  |
| `expect` | cursor.ridgun | 292 | The token in hand is taken when `pick` says yes of it; else the diagnostic that `what` is missing, and on to the end of the level. True when it was taken. `before`: the diagnostics said when the rule that asks began; when one was said since, the token missing is its consequence and is not said again (one fault, one diagnostic). |  |
| `many` | cursor.ridgun | 301 | Repetition (15 §3): `rule` while the token in hand can start it, the results in order. |  |
| `many from` | cursor.ridgun | 304 | The loop of `many`. |  |
| `separated` | cursor.ridgun | 312 | `rule` once, then again after each `sep` the token in hand is: `a, b, c`. |  |
| `separated from` | cursor.ridgun | 315 | The loop of `separated`. |  |
| `cursor diags` | cursor.ridgun | 323 | The diagnostics, in the order they were found. |  |

## parser.ridgun (826 lines)
The rules of 04 stage 2: one function for each form of the grammar, chosen by the token in hand; the layout has made every nested part a `TOpen` … `TClose`, so no rule reads a column.

| Function | File | Line | What it does | Cost and notes |
|---|---|---|---|---|
| `ItemStart` | parser.ridgun | 29 | What the token in hand starts at the level of the items. |  |
| `AtomStart` | parser.ridgun | 32 | What the token in hand starts inside a row. |  |
| `TypeLead` | parser.ridgun | 35 | What the token in hand starts inside a type. |  |
| `parse file` | parser.ridgun | 41 | The tokens `ts` of the source `src` of file `f`, laid out, lexed with the marks `marks`: the file as written. The line breaks are no part of S; the comments are kept by their spans. |  |
| `code and comments` | parser.ridgun | 48 | The tokens of code, and the spans of the comments, in order. |  |
| `file items` | parser.ridgun | 57 | The items of the file: the layout writes them in one part, `TOpen`, the items with a `TNext` between two, `TClose`. A file of no code has no part. |  |
| `closed part` | parser.ridgun | 65 | The `TClose` of the part in hand; what stands before it was said by the rule that stopped there. |  |
| `left over` | parser.ridgun | 71 | Tokens after the last part are none; one would be said. |  |
| `item` | parser.ridgun | 78 | One item, read by the rule its start names (`item start`). |  |
| `item start` | parser.ridgun | 94 | A word and `::` start a signature (`fn ::`, `op ::`, `arch ::`, `idem ::`), but `module ::`; `type` and the name of a type, after `opaque` or `expand` too, a type. Any other item is a clause when `=` comes before `=>` in its first row, and a signature written without its kind word when `=>` comes first; so `import line m = …` is a clause. An item with neither is an import after `import` and a path, an export after `export`, else a clause whose `=` is missing when it starts as a pattern can. |  |
| `can start head` | parser.ridgun | 109 | A pattern starts with a word, a name, a literal, a text or a group; never with a mark. |  |
| `starts a path` | parser.ridgun | 119 | A word, a name, a text or a raw text can name what an import reads. |  |
| `first ender` | parser.ridgun | 129 | The first `=` or `=>` of the item in hand outside its groups and parts; none when the item ends first. It reads only the first row of the item. |  |
| `error item` | parser.ridgun | 141 | An item that starts nothing: one diagnostic, and the item as an error. |  |
| `signature item` | parser.ridgun | 149 | `fn :: f Int => Int` and its clauses, nested by the layout: the kind word, the slots before `=>`, the types after it, then the items of its part. |  |
| `kind word` | parser.ridgun | 164 | The kind word of a signature, "" when it is written without one. |  |
| `after kind word` | parser.ridgun | 169 | The cursor after `fn ::` and its like; unchanged for a signature written without its kind word. |  |
| `nested items` | parser.ridgun | 175 | The items of the part after an item (its clauses, the variants of `arch`); none without one. |  |
| `closed nested` | parser.ridgun | 182 | The `TClose` that ends the clauses of a signature; anything else is said to stand after its end. |  |
| `can start slot` | parser.ridgun | 189 | A slot: a word of the name (a number too: `fnv1a 32`), a mark of the name, or a type (a hole of the template). |  |
| `slot mark` | parser.ridgun | 198 | A mark is a slot of a signature unless it is `=>`, `=` or `,`. |  |
| `slot` | parser.ridgun | 205 | One slot of a signature (`slot of`), or a type when no token is in hand. |  |
| `slot of` | parser.ridgun | 212 | A word that is no type is a word of the name, a mark a mark of the name, anything else a type. |  |
| `module item` | parser.ridgun | 222 | `module :: name`: its words. |  |
| `word text` | parser.ridgun | 229 | The bytes of the token in hand, and the cursor after it. |  |
| `item end` | parser.ridgun | 233 | An item ends where the layout ends it; anything before is said, once. |  |
| `import item` | parser.ridgun | 239 | `import a.b`, `import a.b as m`, `import "a.b"`. |  |
| `path text` | parser.ridgun | 247 | What an import names: a raw text without its quotes, a text, or a word as written. |  |
| `text path` | parser.ridgun | 254 | The pieces of a text of no code, as one path. |  |
| `alias of` | parser.ridgun | 266 | The name after `as`, or none. |  |
| `export item` | parser.ridgun | 272 | `export` and what it names, as written (stage 3 reads it). |  |
| `to item end` | parser.ridgun | 280 | The cursor at the end of the item in hand. |  |
| `type item` | parser.ridgun | 286 | `type Name Params = parts`, after `opaque` or `expand` when written. |  |
| `name text` | parser.ridgun | 301 | The name of a type in hand, or none. |  |
| `type parts` | parser.ridgun | 309 | The parts of a type declaration: variants after `\|`, fields after `,`, and the parts of the lines after it, which the layout opened (`depth` counts them). The declaration ends where the layout ends it. |  |
| `type parts at` | parser.ridgun | 314 | One token of `type parts`: a block on the lines after `=` goes one deeper, `\|` and `,` separate parts, the end of the item ends them. |  |
| `type part` | parser.ridgun | 326 | A field (`mut name: Type`, the `:` and `mut` when written) or a variant (`Name Types`, `m.Name`). |  |
| `field begins` | parser.ridgun | 337 | A field begins with a word that is no type, after `mut` when written. |  |
| `field part` | parser.ridgun | 344 | A field: the words before its name (`mut`), its name, whether `:` is written, its types. |  |
| `after colon` | parser.ridgun | 354 | The cursor after `:` when it is written. |  |
| `clause item` | parser.ridgun | 360 | A clause: its row as written, `=`, its body. |  |
| `type start` | parser.ridgun | 374 | What the token in hand starts as a type: a name (a word whose last part is a capital too), a list, a group, a rest, or nothing. |  |
| `can start type` | parser.ridgun | 384 | True when the token in hand starts a type. |  |
| `type atom` | parser.ridgun | 388 | One type: a name (with a shape when `[` touches it), `[ ]`, `( )`; then `...` for the rest. |  |
| `type core` | parser.ridgun | 395 | A type by the rule its start names; the end of the line or a token that starts no type is said. |  |
| `named type` | parser.ridgun | 417 | A name; with a shape when `[` touches it: `Tensor[U32 * 4]`, the element then each dimension after `*`. |  |
| `dim` | parser.ridgun | 428 | One dimension of a shape after its separator: a number or a word. |  |
| `type group parts` | parser.ridgun | 443 | The types of a group, each part a sequence of at least one type; the parts are told by `,`. |  |
| `type seq` | parser.ridgun | 446 | Types side by side, at least one; none is a diagnostic and an error node. |  |
| `list type of` | parser.ridgun | 454 | A list of one part holds its types; of more, a tuple of them. |  |
| `parts span` | parser.ridgun | 459 | The span from the first type of the parts to the last. |  |
| `paren type` | parser.ridgun | 465 | `()`, `(A B)`, `(A, B)`, `(A B => C)`. |  |
| `paren kind` | parser.ridgun | 477 | `()` is the unit, one part a group, more a tuple. |  |
| `closer of` | parser.ridgun | 484 | The closer of a part: taken when it is in hand, else said once (`closer fault`). |  |
| `row` | parser.ridgun | 494 | A row: atoms and marks side by side until a token that ends it (15 §4). `r with f = v` gives its row so far to the update. |  |
| `pattern row` | parser.ridgun | 498 | The row left of `=` in a clause is a pattern: its first `=` ends it, so `with` there is a word. |  |
| `row of` | parser.ridgun | 501 | A row from the token in hand, with or without updates. |  |
| `row items` | parser.ridgun | 507 | The atoms of a row up to its end: a quota at its start, an update when allowed. |  |
| `update start` | parser.ridgun | 519 | `with` and `f =`: the fields of an update, whose record is the row before it. |  |
| `field after with` | parser.ridgun | 522 | True when the token after `with` is followed by `=`: `with` starts an update. |  |
| `update of` | parser.ridgun | 525 | `e with f = v, g = w`: the atoms read so far are the record, then the fields set. |  |
| `base span` | parser.ridgun | 534 | The span of the atoms that are the record of an update. |  |
| `field start` | parser.ridgun | 538 | A word followed by `=` sets a field. |  |
| `field set` | parser.ridgun | 541 | One field set: its name and its value, a row. |  |
| `expression` | parser.ridgun | 549 | A row, or the rows of `a, b`: a tuple. |  |
| `one or tuple` | parser.ridgun | 555 | One expression as it is, more as a tuple. |  |
| `ends a row` | parser.ridgun | 561 | The marks that end a row: `=`, `=>`, `,`, `\|`, `\|\|`. Every other mark is an operator of the row. |  |
| `atom start` | parser.ridgun | 570 | What the token in hand starts as an atom (`atom start of`), or nothing at the end. |  |
| `atom start of` | parser.ridgun | 575 | The start a token kind gives: a literal, a text, a word, a name, a mark that is no ender of a row, a group, a list, a bad token. |  |
| `role or operator` | parser.ridgun | 592 | The role of a mark, `MOperator` for one the table does not name. |  |
| `can start atom` | parser.ridgun | 597 | True when the token in hand starts an atom. |  |
| `atom` | parser.ridgun | 601 | One atom, then the indexes that touch it: `m[i, j]`. |  |
| `indexed` | parser.ridgun | 606 | An atom followed by `[` that touches it is an index (`a[i]`); `a [i]` is a list beside it. |  |
| `atom core` | parser.ridgun | 615 | An atom by the rule its start names. |  |
| `literal atom` | parser.ridgun | 632 | A number, a real or a raw text. |  |
| `literal of` | parser.ridgun | 637 | The literal of a token: its value for a whole number, its bytes for a real, its inside for a raw text. |  |
| `raw inside` | parser.ridgun | 645 | The bytes of a text in single quotes, between them. |  |
| `mark atom` | parser.ridgun | 648 | A mark in a row, by its row of the table. |  |
| `bad atom` | parser.ridgun | 656 | A token the lexer could not read: it said why at the same place. |  |
| `text atom` | parser.ridgun | 660 | The pieces of a text and its code, to its end. |  |
| `paren atom` | parser.ridgun | 678 | `( )`: nothing, a mask, a lambda, one row, or a tuple. |  |
| `paren rest` | parser.ridgun | 687 | `before`: the diagnostics said when the group opened. |  |
| `lambda params` | parser.ridgun | 699 | The parameters of a lambda: the items of its row (`(acc x => e)`), or its parts (`(a, b) => e` is read as one tuple parameter by stage 4). |  |
| `paren of` | parser.ridgun | 704 | One part in `( )` is a group, more a tuple. |  |
| `mask ahead` | parser.ridgun | 710 | A mask is `+` and `_`, at least one, up to `)`: `(+ _ _ +)`. |  |
| `mask atom` | parser.ridgun | 717 | `(+ _ _ +)`: one Bool for each place, True where a `+` stands. |  |
| `list atom` | parser.ridgun | 723 | `[ ]`: the rows of a list. |  |
| `group items` | parser.ridgun | 730 | The rows of `[ ]` separated by `,`; none for `[]`. |  |
| `body` | parser.ridgun | 739 | The body after `=` or `=>`: the part the layout opened on the lines after it, or the rest of the line. |  |
| `braced` | parser.ridgun | 748 | A part the layout made: a list of `\|` options, the lines of `\|\|`, or a block of statements. |  |
| `can start arm` | parser.ridgun | 767 | An option starts with `\|`, on its line (after `TNext`) or inside one. |  |
| `arm` | parser.ridgun | 770 | One option: its head, `=>`, its body. |  |
| `after next` | parser.ridgun | 782 | The cursor past a `TNext` in hand. |  |
| `can start par line` | parser.ridgun | 787 | True at a `\|\|` line, at its first or after a `TNext`. |  |
| `par line` | parser.ridgun | 790 | One `\|\|` line: its expression. |  |
| `statement` | parser.ridgun | 794 | A statement of a block: `p = e`, or an expression. |  |
| `quota start` | parser.ridgun | 804 | A row that starts with `with` and has the word `do` before it ends is a quota (FR-COMP-007). |  |
| `do ahead` | parser.ridgun | 807 | The scan of `quota start`: `do` at depth 0 before the row ends. |  |
| `quota` | parser.ridgun | 819 | `with timeout 100 do`: the words up to `do`, then its body: the block on the lines after it, or the rest of the row. |  |

## compose.ridgun (20 lines)
The wiring of 15 §5 for stages 1 and 2: the bytes of a file through the lexer, the layout and the parser, the diagnostics in the order of the stages. No rule here (law 6).

| Function | File | Line | What it does | Cost and notes |
|---|---|---|---|---|
| `surface of` | compose.ridgun | 18 | The S of a file: its bytes, its file and the spellings of the table of marks. 02 names the export of `front/read` `read file`, the name of the built-in that reads a file: this is `surface of`. |  |
