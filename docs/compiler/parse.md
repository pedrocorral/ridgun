# src/main/ridgun/lib/front/read/surface.ridgun, cursor.ridgun, parser.ridgun and compose.ridgun: function reference

Source: `front/read/surface.ridgun` (S), `front/read/cursor.ridgun` (the cursor), `front/read/parser.ridgun` (the rules), `front/read/compose.ridgun` (the wiring: `read surface`, bytes to S), 1.1.68.38, 08 step 1 (TASK-0180, TASK-0181). Stage 2 of 04: the tokens of one file, laid out by stage 1b, to S. The reader in use is the one of `parser.md` (in `front/read/rtree/`); step 2 (TASK-0172) makes the driver read with these and deletes that folder.

## Why
04 stage 2: recursive descent on the made tokens. The layout has written every nested part as `TOpen` … `TClose` and every next element as `TNext`, so the parser reads no column and needs no lookahead past a part. The role of a mark (`=`, `=>`, `,`, `|`, `||`, `::`, `:`, `...`, `*`, `+`, and every operator) is a row of `grammar marks`, read once per file; a new operator is a row of the table of marks, not a rule.

No name is known at this stage. A row keeps its atoms side by side (`SRow`), and a list of `|` options is one node (`SArms`): whether they are guards or alternatives is decided by stage 4, since the `->` that makes them alternatives can stand a block away (ASSUMPTIONS A16). Types side by side are kept as written (A17).

The walk of S (03 §9) is beside its type: `kids` gives the children of a node in the order they are evaluated, `map kids` rebuilds a node from what a function gives of each child, `fold tree` gives a function the value so far and every node, a node before its children. A pass over S writes the cases it treats and ends with the walk, and only these three end a match on `SKind` with a catch-all; they name every kind. The built-in `fold` of lists keeps its name, so the walk is `fold tree`, the name 13 gives the walk of T. `fold tree` threads a value, the shape a check that gathers from every node needs (`ridgunc lint`); the walk of M in 14 (`fold body`) gives each node the values of its children, the shape a back end needs (ASSUMPTIONS A26).

One fault, one diagnostic (FR-COMP-041 point 11): a rule that refuses notes one diagnostic and skips to the end of its part (`skip level`), and a closer or a `take if` that finds a fault already said there says nothing more (`said count`). The words name the token and what it cannot start, or what is missing and whether the line or the file ends.

## Measured
`tests/runtime/run-parser.sh` (TS-COMP-057), 1.1.68.38 (the walk 1.1.68.42): a file of n lines of items, rows, texts and options, read by the lexer, the layout and the parser, grows as n in time and memory (10 000 lines in 655 ms and 159 712 KB, 20 000 in 1 315 ms and 309 212 KB); a call nested n deep with a chain of n `::` too (10 000 in 253 ms, 20 000 in 510 ms), with no limit of depth; the walk of S over both (`walk` mode, every node counted with `fold tree`: 136 004 nodes at 10 000 in 1 030 ms, 272 004 at 20 000 in 2 133 ms, the reading included) grows as n, and a nesting 30 000 deep is walked; every source of the compiler and of the suites that must build parses with no diagnostic.

## surface.ridgun (320 lines)
S, the surface tree (03, 04 stage 2): declarations, and bodies as rows of atoms. No name is known here, so a row keeps its atoms side by side for stage 4 to read; every node has its span.

| Function | File | Line | What it does | Cost and notes |
|---|---|---|---|---|
| `SFile` | surface.ridgun | 23 | A file: its items in order, and the spans of its comments (the formatter puts them back by span). |  |
| `SItem` | surface.ridgun | 25 | An item of the file: its span and what it is. |  |
| `SItemKind` | surface.ridgun | 34 | `SSignature`: its kind (the word before `::`), the slots before `=>`, the types after it, and the items nested in it by layout (its clauses; the variants of `arch`). `SClause`: the row left of `=`, as written, and the body. A clause at the level of the file belongs to the signature before it (stage 3). `STypeDecl`: the words before `type` (`opaque`, `expand`), the name, its parameters, and the parts after `=`. `SImport`: the words of the path and the name after `as`, when one is written. `SExport`: the words of the path after `export`, read as the path of an import (1.1.68.67). `SModule`: the words after `module ::`. |  |
| `SigKind` | surface.ridgun | 43 | The kind of a signature: `fn ::`, `op ::`, `arch ::`, `idem ::`, or none written (`f Int => Int`). A type, not a text: a word before `::` that writes no kind is said where it is read, and stage 3 reads `idem` and `arch` from the kind (03 §2 `Attrs`). |  |
| `sig kinds` | surface.ridgun | 46 | The word of each kind that has one: the one table the parser reads a kind from and the printers write it from. |  |
| `sig kind of` | surface.ridgun | 50 | The kind a word before `::` writes, nothing for a word that writes none. |  |
| `kind spelled` | surface.ridgun | 53 | The search of `sig kind of` in the table. |  |
| `sig kind word` | surface.ridgun | 60 | The word of a kind, nothing for `KindNone`. |  |
| `SSlot` | surface.ridgun | 65 | A slot of a signature: a word of the name, a whole number of the name (`fnv1a 32`), a mark of the name (`op :: Int + Int`), or a type, which is a hole of the template (04 stage 4). |  |
| `SPart` | surface.ridgun | 70 | A part of a type declaration: a variant (its name and the types of its values) or a field (the words before its name, `mut`; its name; True when `:` is written after it; its type). One declaration writes one kind; stage 3 says it when both are mixed. |  |
| `part head` | surface.ridgun | 73 | What a part of a type is written with before its types: the name of a variant; the words, the name and the colon of a field. | — |
| `SType` | surface.ridgun | 85 | A type as written. Types side by side are kept side by side: whether `Out A` is one type with its argument or two types depends on the parameters of `Out`, which stage 3 knows (ADR-0031, FR-COMP-013; docs/compiler/ASSUMPTIONS.md A16). `SNamed`: a name, with its module when written (`d.Config`). `SListOf`, `SGroupOf`: the types inside `[ ]` and `( )`. `STupleOf`: the parts of `( , )` or `[ , ]`. `SFunOf`: `(A B => C)`. `STensorOf`: a name with a shape, `Tensor[U32 * 4]`: the name as written, the element and the dimensions. `SRest`: `Int...`. `STypeError`: a token that cannot start a type, said in its `Diag`. |  |
| `STypeKind` | surface.ridgun | 87 | A type as written: a name as its words (`d.Config` is `d` and `Config`, cut at its dots by `word parts`, 1.1.68.68, A72), a list, a group, a tuple, a function, a shape with its element name and dimensions, a rest (`...`), or an error. |  |
| `SShape` | surface.ridgun | 102 | A shape form, its one home: the name as written, the types of its element, its sizes (`SSizes`). In a signature a size is of the type, in a pattern a pattern, in a body a value: its readers give it its meaning. | 1.1.68.101, ASSUMPTIONS A103, A104 |
| `SSizes` | surface.ridgun | 104 | The sizes of a shape form: each one atom of an expression at its place, a number, a word or a group in parentheses (`Tensor[U8 * (k + 1)]`); or a rank after `^`, which writes no size (`Tensor[Byte^4]`). | 1.1.68.101, ASSUMPTIONS A104 |
| `SizeWritten` | surface.ridgun | 108 | A size as the readers that take a number or a name tell it (a type, a pattern): a number, a word, or any other atom. | 1.1.68.101, ASSUMPTIONS A104 |
| `size written` | surface.ridgun | 110 | A size as a number, a word or another atom. | 1.1.68.101, ASSUMPTIONS A104 |
| `rank written` | surface.ridgun | 116 | The rank written after `^`: a number above 0; `Tensor[U8]` with no size is a tensor of any rank. | 1.1.68.101, ASSUMPTIONS A104 |
| `size exprs` | surface.ridgun | 124 | The sizes of a shape form as expressions, for the walks of S (`kids`). | 1.1.68.101 |
| `map sizes` | surface.ridgun | 128 | `map kids` on the sizes of a shape form. | 1.1.68.101 |
| `SExpr` | surface.ridgun | 132 | An expression: its span and what it is. |  |
| `SKind` | surface.ridgun | 158 | — |
| `SSinkOption` | surface.ridgun | 190 | An option of a sink: `mailbox N drop` or `block`, `drain D`, or what could not be read as one, said. | 1.1.68.142 |
| `sink option written` | surface.ridgun | 193 | An option in its canonical words, for the printer and the dump. | 1.1.68.142 |
| `SubWritten` | surface.ridgun | 156 | What is written after the last `_` of a subscript: its letters (`a_ij`, none for `t_`), or the group of its places, a place left empty an empty row (`m_(r,)`). | 1.1.68.98, ASSUMPTIONS A100 |
| `SLiteral` | surface.ridgun | 186 | `LInt`: a whole number and its value; `LMinInt`: 9223372036854775808, a number only after a minus; `LReal`, `LRaw`: as written. |  |
| `STextPart` | surface.ridgun | 199 | A piece of a text with its escapes read, or the code of `{ }` as a row. |  |
| `SArm` | surface.ridgun | 202 | An option: `\| head => body`. |  |
| `SFieldSet` | surface.ridgun | 205 | `f = v` of `r with f = v`. |  |
| `SSetting` | surface.ridgun | 207 | A setting of `with … do`: its kind and its value, or why it cannot be read. | |
| `NameWord` | surface.ridgun | 212 | A part of the name of a signature: a word, or a whole number; its marks and its holes are no part of it. | Moved from tools/lint in 1.1.68.59: lint, `--strict` (front/check/strict) and `ridgunc struct` read the name of a signature, one home. |
| `name of` | surface.ridgun | 215 | The words and numbers of the name of a signature, in order. | |
| `name text`, `word text` | surface.ridgun | 189 | The name as the program writes it: its words and numbers, one space between two. | |
| `kids` | surface.ridgun | 239 | The direct children of a node, in the order they are evaluated: the code of a text, the parts of a group, the parameters of a lambda then its body, the head of each option then its body, the base of an update then each value (03 §9). The sizes of a shape form are its children (1.1.68.101), and after them the value of a filled one (1.1.68.127). |  |
| `sub places` | surface.ridgun | 282 | The places of a subscript; letters have none. | 1.1.68.98, ASSUMPTIONS A100 |
| `unwrapped` | surface.ridgun | 288 | An item that wraps one item, a block of one line or a row of one item, is that item: the options of `x ->` written on the lines below are a block of one row. |
| `block one` | surface.ridgun | 294 | — |
| `row one` | surface.ridgun | 298 | — |
| `sub map` | surface.ridgun | 302 | The places of a subscript, each given to a function; letters as they are. | 1.1.68.98, ASSUMPTIONS A100 |
| `text codes` | surface.ridgun | 267 | The code of each piece of a text, in order. |  |
| `arm kids` | surface.ridgun | 273 | The head of each option, then its body. |  |
| `field values` | surface.ridgun | 277 | The value of each field set of an update, in order. |  |
| `map kids` | surface.ridgun | 305 | The node with each child replaced by what the function gives of it; its span and kind kept. |  |
| `map kind` | surface.ridgun | 309 | `map kids` on the kind of a node: names every kind (03 §9). |  |
| `map text` | surface.ridgun | 337 | The function given the code of each piece of a text. |  |
| `map arms` | surface.ridgun | 342 | The function given the head and the body of each option. |  |
| `map fields` | surface.ridgun | 356 | The function given the value of each field set. |  |
| `lettered subscript` | surface.ridgun | 361 | A word written as a subscript, as that subscript. | — |
| `letter alone` | surface.ridgun | 367 | A place that is one letter alone: its code. | — |
| `dotted pieces` | surface.ridgun | 374 | The pieces of a word written with dots, in order (`g.area`, `Result.Ok`, `g.Shape.Square`); none for a word without (ADR-0028 rule 9; FR-COMP-045 point 7; ASSUMPTIONS A97). | — |
| `word spelled` | surface.ridgun | 380 | The spelling of a word of S. | — |
| `name spelled` | surface.ridgun | 384 | The spelling of a name of S. | — |
| `index written` | surface.ridgun | 391 | A left side that writes a tensor along its axes, by an index in brackets or in parentheses (`t_(i) = v`, `m[i, j] = v`, `m_(r,) = v`); a subscript of letters is a word, whose reading says whether it writes (`giving`). | — |
| `items row` | surface.ridgun | 397 | Items side by side as one row of S, from the first to the last; the place given for none. | — |
| `left spelled` | surface.ridgun | 402 | A left side with each subscript of letters as the word it spells (`named whole`), `mut b_ji` too. | — |
| `sub head` | surface.ridgun | 409 | The word of the tensor of a subscript. | — |
| `is mutable word` | surface.ridgun | 414 | Whether a node is the word `mut`. | — |
| `row items` | surface.ridgun | 420 | The items of a row, where e is one. | — |
| `named whole` | surface.ridgun | 427 | A subscript of letters where a name stands, the name a `->` binds or a word of the row of a clause, is the word of its whole spelling (`-> sum_sq`, `page_default_size =`): a place that names reads no element (FR-COMP-031 point 16: a left side without an index gives a name). | — |
| `sub full` | surface.ridgun | 434 | The whole spelling of a subscript of letters (`a_ij`); none for a group of places. | — |
| `lone spelled` | surface.ridgun | 441 | A word alone, with no dot, as written or as the one item of a row. | — |
| `lone word` | surface.ridgun | 447 | Whether an item is one word, alone or as the one item of a row. | — |
| `paren items` | surface.ridgun | 453 | The items of a row in parentheses. | — |
| `split par` | surface.ridgun | 459 | The statements before the `\|\|` lines a row ends with, and those lines; the row and none when it ends with none (docs/lang/spec.md, `\|\| expr -> var` after the value that reads them). | — |
| `par lines of` | surface.ridgun | 464 | The lines of an item of `| — |
| `par last` | surface.ridgun | 468 | The same, from the last item of the row. | — |
| `literal faults` | surface.ridgun | 474 | 9223372036854775808 with no minus before it. | — |
| `unsigned least` | surface.ridgun | 481 | The diagnostic of 9223372036854775808 with no minus before it; one home for expressions and patterns. | — |
| `words before` | surface.ridgun | 486 | The bare words that stand right before an item, in their order; the items before it come nearest first. | — |
| `rank wanted` | surface.ridgun | 491 | A rank that is no number above 0, said at it. | — |
| `literal written` | surface.ridgun | 495 | A literal as written. | — |
| `place written` | surface.ridgun | 502 | Whether the left of `=` is an element of a tensor. | — |
| `is placeholder` | surface.ridgun | 508 | Whether e is the word that stands for the value before a pipe. | — |
| `tuple written` | surface.ridgun | 513 | The items of a tuple, where e is one. | — |
| `digits written` | surface.ridgun | 517 | The value of a whole number written. | — |
| `is signature item` | surface.ridgun | 521 | Whether an item of a function is a signature (`fn ::`, `op ::`, `idem ::`, `arch ::`). | — |
| `row parts` | surface.ridgun | 532 | The items of a clause's row, side by side. | — |
| `is otherwise` | surface.ridgun | 537 | The head of an option written `otherwise`: the option no condition guards. | — |
| `sub written` | surface.ridgun | 543 | A word with letters as the subscript it is written as; any other expression as it is. | — |
| `arms written` | surface.ridgun | 549 | The arms of a match or of guards, where e is one. | — |
| `line whole` | surface.ridgun | 557 | The items of a line whose pipe is its last mark and that goes on in the line below (`xs map f ->`, then `filter g -> flat`): the one line of the block the pipe opens is the rest of the line, as if it were written after the pipe. Lines of more than one, or alternatives, stay the block they are. | — |
| `line below` | surface.ridgun | 563 | The items of the one line of the block that ends a row. | — |
| `row in line` | surface.ridgun | 567 | — | — |
| `mark number` | surface.ridgun | 571 | The number of a mark in the table of marks; none for any other item. | — |
| `negated` | surface.ridgun | 576 | The literal with its sign changed; none for a text. | — |
| `negative first` | surface.ridgun | 584 | The run with its first item the number negative, from the place of the mark, when the mark signs and touches it. | — |
| `pattern and condition` | surface.ridgun | 592 | The head of an alternative: its pattern, and the condition after the first `and` at its level, with items on both sides (FR-COMP-038 point 3). | — |
| `split at condition` | surface.ridgun | 597 | The items before the first `and`, kept the last first, and those after it. | — |
| `patterns and condition` | surface.ridgun | 605 | The head of an alternative as it is read: its patterns, one or more, in the order they are tried, and its condition, which holds for whichever matched (FR-COMP-038, several patterns for one result). | — |
| `patterns joined` | surface.ridgun | 610 | The patterns `or` joins at the level of a row. An `or` with nothing on a side joins none, and stays in the row to be said where the pattern is read. | — |
| `joined onto` | surface.ridgun | 617 | One more item: after an `or`, a new run starts; any other goes on the last. | — |
| `is condition word` | surface.ridgun | 624 | The word `and`, an operator written as a word (the table of operators); no constructor has it. | — |
| `written words` | surface.ridgun | 631 | The marks of a template and all its words, marks counted: a mark stands in a template only as its one word. | — |
| `processor of` | surface.ridgun | 637 | The processor a variant of `arch` names, read by `variant split`. | — |
| `without variant` | surface.ridgun | 641 | The items of a row without the head of a variant at its end. | — |
| `variant split` | surface.ridgun | 647 | The items of a row without the head of a variant at its end (`on x64`, `on x64 by 2`), and the processor it names; the row as it is when it ends in none. | — |
| `variant at end` | surface.ridgun | 650 | The head of a variant read from the end of the row: the number of groups, then the processor. | — |
| `processor named` | surface.ridgun | 658 | The processor and the word before it, at the end of a row read from its end, with the number of elements a step takes (`by n`; 1 when not written). | — |
| `setting values` | surface.ridgun | 346 | The value of each setting of a quota that was read, in order. | 1.1.68.103 |
| `map settings` | surface.ridgun | 351 | The function given the value of each setting; a setting that could not be read as it is. | 1.1.68.103 |

## cursor.ridgun (416 lines)
The state of the parser (04 stage 2): the tokens left, the end of the last token taken, the depth of groups open, the diagnostics, the source, the roles of the marks, the file. The questions read the token in hand; the operations take it, note a fault, or skip to the end of the part in hand.

| Function | File | Line | What it does | Cost and notes |
|---|---|---|---|---|
| `MarkRole` | cursor.ridgun | 23 | The role of a mark in the grammar: the marks it reads by their place. Every other mark is an operator, which stage 4 applies. `MRank`: `^`, the rank of a shape form (1.1.68.101). |  |
| `Cursor` | cursor.ridgun | 30 | `cur_toks`: the tokens from the one in hand on (no line breaks, no comments); `cur_at`: how many were taken; `cur_last`: where the last one taken ends; `cur_groups`: the groups the tokens taken left open (`OpenGroups`: up to 1.1.68.128 a count, which could not say the opener of point 10); `cur_diags`: the diagnostics said (`Said`); `cur_src`: the source (the spelling of a word is its bytes); `cur_roles`: the role of each mark row of the table of marks; `cur_file`: the file. |  |
| `SaidChain` | cursor.ridgun | 39 | The diagnostics said, the last first, as a chain, shared by the cursors that hold it as the openers are. | 1.1.68.133 |
| `Said` | cursor.ridgun | 42 | The diagnostics said and how many: a rule asks how many were said inside it (`said count`, 14 rules of the parser). Up to 1.1.68.132 a list, counted at each question and copied at each diagnostic, as the openers (`Openers`). | 1.1.68.133 |
| `Openers` | cursor.ridgun | 35 | The openers of the groups open, the innermost first, as a chain. The parser reads a cursor it kept a second time, so what a cursor holds is shared, and a list shared is copied when it grows (`rg_list_concat` grows a list in its place only when nothing else holds it): 1.1.68.129 kept the openers as a list, and a call nested n deep cost n² steps. A chain shares its tail and grows in one step. | 1.1.68.133 |
| `OpenGroups` | cursor.ridgun | 47 | The groups open (`(`, `[`, the code of a text): their openers (`Openers`) and how many they are. Every token asks how many (`ends here`), so the count is kept with the openers by `groups with token` and never counted again. | 1.1.68.133 |
| `Parsed` | cursor.ridgun | 50 | A node, and the place after it. |  |
| `grammar marks` | cursor.ridgun | 54 | The roles of the marks, by their spelling: the one table the grammar reads (15 §1, a new operator is a mark row of the table of marks and nothing here). `^` writes the rank of a shape form (1.1.68.101). |  |
| `first cursor` | cursor.ridgun | 58 | A cursor at the first of the tokens `ts` of the source `src`, lexed with the marks `marks`. |  |
| `roles of` | cursor.ridgun | 61 | The role of each row of the table of marks given, from `grammar marks`. |  |
| `role of spelling` | cursor.ridgun | 65 | The role of a spelling in the grammar table, `MOperator` for one the table does not name. |  |
| `in hand` | cursor.ridgun | 74 | The token in hand; `Nothing` after the last. |  |
| `hand is` | cursor.ridgun | 80 | The kind of the token in hand: True when there is one and `pick` says yes of its kind. |  |
| `hand role` | cursor.ridgun | 86 | The role of the token in hand when it is a mark. |  |
| `role of mark` | cursor.ridgun | 92 | The role of row k of the table of marks, for a mark already read (`SMark k`). | 1.1.68.104 |
| `role of token` | cursor.ridgun | 95 | The role of a mark token; `Nothing` for any other token. |  |
| `at mark` | cursor.ridgun | 100 | True when the token in hand is a mark of the role given. |  |
| `at word` | cursor.ridgun | 107 | True when the token in hand is the word `w` (a keyword is a word the grammar asks for where it may stand, 15 §1). |  |
| `next at mark` | cursor.ridgun | 113 | The same question of the token after the one in hand. |  |
| `next at word` | cursor.ridgun | 118 | True when the token after the one in hand is the word given. |  |
| `next is` | cursor.ridgun | 123 | True when the kind of the token after the one in hand passes the test given. |  |
| `ahead is` | cursor.ridgun | 129 | The same question of the token `n` places after the one in hand. |  |
| `kind ahead` | cursor.ridgun | 132 | The scan of `ahead is`. |  |
| `next touches` | cursor.ridgun | 140 | True when the token after the one in hand starts where the one in hand ends: `e[i]` is an index, `e [i]` a list beside `e`. |  |
| `spelling` | cursor.ridgun | 146 | The bytes of a token (the lexer reads them, 01 §9). |  |
| `is the word` | cursor.ridgun | 150 | True when the token is the word `w`: the grammar asks for a keyword where it may stand. |  |
| `stands for a type` | cursor.ridgun | 154 | True when the token is a name, or a word that is a name written with its module (`d.Config`). |  |
| `hand text` | cursor.ridgun | 158 | The bytes of the token in hand; "" after the last. |  |
| `hand span` | cursor.ridgun | 164 | Where the token in hand starts, as a span of no bytes; after the last, where the last one ends. |  |
| `taken since` | cursor.ridgun | 170 | The span from `from` to the end of the last token taken. |  |
| `passed between` | cursor.ridgun | 176 | What lies between two places of the reading, as it is written: from the token in hand of `p` to the last taken before `q`; the place of that token when none was. | |
| `at end` | cursor.ridgun | 175 | True at the end of a part the layout made, of a group that is open, or of the tokens: no rule goes on here. A closer of no open group ends nothing: it is a token that starts nothing. |  |
| `ends here` | cursor.ridgun | 180 | True when a token of this kind ends the part in hand: a closer of a group only inside a group. |  |
| `is end kind` | cursor.ridgun | 186 | The questions of nesting, each read from the nest of the kind (front/read/token, `nest of`). |  |
| `is group closer` | cursor.ridgun | 195 | `)`, `]` and the end of the code of a text. |  |
| `take` | cursor.ridgun | 205 | The cursor after the token in hand. Each change takes the cursor apart once and makes it once (OPT-023, as the state of the lexer and of the layout). |  |
| `groups with token` | cursor.ridgun | 213 | The groups open after a token: its own after an opener; after a closer, those around the nearest group of its kind (`past opener`), so the groups left open inside it close with it; a closer of no open group of its kind closes none. | 1.1.68.133 |
| `has opener` | cursor.ridgun | 219 | A group of the kind of the closer `k` is open. | 1.1.68.129 |
| `past opener` | cursor.ridgun | 225 | The groups around the nearest group the closer `k` ends, with how many stay open. | 1.1.68.133 |
| `noted` | cursor.ridgun | 231 | The cursor with one more diagnostic. | 1.1.68.133 |
| `said count` | cursor.ridgun | 236 | How many diagnostics were said: a rule that finds its end missing after one was said inside it says nothing more (one fault, one diagnostic). | 1.1.68.133 |
| `starts nothing` | cursor.ridgun | 241 | The diagnostic of a token that cannot start `what` where it stands, or of the end of the line or of the file there (FR-COMP-041 point 11). |  |
| `after the end` | cursor.ridgun | 245 | The diagnostic of a token after the end of `what`: `what` ended before it. |  |
| `closer missing` | cursor.ridgun | 251 | The diagnostic of the closer `k` missing before the token in hand: of a group, where the group could end, at its opener and naming what came (`what came`), as FR-COMP-041 point 10 writes it, `the '(' is not closed: '=' comes before its ')'`; of a part the layout made, or with no group open, the token in hand stands where `what` closes it. | 1.1.68.129 |
| `hand hints` | cursor.ridgun | 257 | What a token that stands where a group closes is written in, when a form of the language holds it: the words of a lambda without its parentheses are those of FR-COMP-013 point 2. | |
| `hint of` | cursor.ridgun | 260 | The hint for a token that stands where a group closes, when the table has one. | |
| `what came` | cursor.ridgun | 271 | What comes where a group could end: the end of the line (a token the layout made, or the end of a file whose source ends with a line break, `source ends a line`), the end of the file, or a token; and, for the end of a line, why it ends the group there: a group goes on to the next line only where its expression does (the text of the old reader). | 1.1.68.129 |
| `source ends a line` | cursor.ridgun | 278 | The source ends with a line break: its last line ends before the file does. | 1.1.68.129 |
| `line ended` | cursor.ridgun | 282 | A token the layout made: the next line, the cut of a group, a part it opens or closes. | 1.1.68.129 |
| `closer spelling` | cursor.ridgun | 286 | The closer of a group, by the kind of its opener. | 1.1.68.129 |
| `said at` | cursor.ridgun | 291 | A syntax diagnostic at the token in hand, with the rule it applies (FR-COMP-041 point 11). |  |
| `said span` | cursor.ridgun | 293 | Where what the token in hand shows is said: at that token; where the line or the file ends (a token the layout made), at the end of the last token taken, where the missing part stands. | |
| `lines end text` | cursor.ridgun | 304 | `what is missing` at the end of the line or of the file; else the token in hand and `tail`. A token the layout made, the next line or a part it opens or closes, is the end of the line (1.1.68.129: a part opened after `=>` was named `''`). |  |
| `only closes` | cursor.ridgun | 311 | True when the tokens left are only `TClose`: the file ends. |  |
| `recover` | cursor.ridgun | 318 | One diagnostic at the token in hand, then on to the next place the layout made at the level in hand (`TNext` or `TClose`) or to the closer of the group in hand (04 stage 2): the diagnostic and the cursor there. The tokens of the parts and groups opened on the way are skipped whole. |  |
| `closer fault` | cursor.ridgun | 324 | The fault of a missing closer. The lexer keeps the end of a text and of its code, and at the end of the file it says each one still open (`not closed`): there the parser notes no second diagnostic for the same fault, and the node holds the diagnostic. Any other is noted (`recover`). The closer of a group said, the reading goes on past the group's own closer (`skip group`, FR-COMP-041 point 10, 1.1.68.129). |  |
| `skip group` | cursor.ridgun | 334 | Past the closer of the group in hand, so that the groups around it close as written and say nothing more; counting the parts the layout opened since, and, when the closer does not come, up to the close of a part opened around the group (only the end of the file closes one). | 1.1.68.129 |
| `kept by modes` | cursor.ridgun | 344 | The closers the lexer keeps by its modes (FR-COMP-039): the end of a text and of its code. |  |
| `recover with` | cursor.ridgun | 347 | A diagnostic noted, and the cursor moved past the rest of the part in hand (`skip level`). |  |
| `skip level` | cursor.ridgun | 351 | Skip to the end of the level in hand: `depth` counts the parts and groups opened since. |  |
| `skip inside` | cursor.ridgun | 364 | `n`: the groups open where the level was left; `depth`: the parts opened since. | |
| `level ends` | cursor.ridgun | 374 | Whether the level ends at the token in hand. A closer of a group ends it when it closes one open where the level was left, and is passed when it closes one opened since, or none. A cut, or a next element, inside a group opened since is not the level's. | |
| `depth change` | cursor.ridgun | 384 | What a token adds to the number of parts open. | |
| `is open kind` | cursor.ridgun | 365 | `TOpen` and the openers of groups. |  |
| `expect` | cursor.ridgun | 378 | The token in hand is taken when `pick` says yes of it; else the diagnostic that `what` is missing, and on to the end of the level. True when it was taken. `before`: the diagnostics said when the rule that asks began; when one was said since, the token missing is its consequence and is not said again (one fault, one diagnostic). |  |
| `many` | cursor.ridgun | 387 | Repetition (15 §3): `rule` while the token in hand can start it, the results in order. |  |
| `many from` | cursor.ridgun | 390 | The loop of `many`. |  |
| `separated` | cursor.ridgun | 398 | `rule` once, then again after each `sep` the token in hand is: `a, b, c`. |  |
| `separated from` | cursor.ridgun | 401 | The loop of `separated`. A separator before a `TCut` ends the list there: a comma does not take the next line, and the closer of the group says it (1.1.68.129). |  |
| `diagnostics of` | cursor.ridgun | 410 | The diagnostics, in the order they were found (`said list`). | 1.1.68.133 |
| `said list` | cursor.ridgun | 414 | The chain, the last first, as a list, the first first. | 1.1.68.133 |

## parser.ridgun (1244 lines)
The rules of 04 stage 2: one function for each form of the grammar, chosen by the token in hand; the layout has made every nested part a `TOpen` … `TClose`, so no rule reads a column.

| Function | File | Line | What it does | Cost and notes |
|---|---|---|---|---|
| `ItemStart` | parser.ridgun | 29 | What the token in hand starts at the level of the items: `SigStart` carries the kind `item start` read, `RefusedKindStart` what the reader says of words before `::` that write no kind. | 1.1.68.155 (was `NoKindStart`) |
| `AtomStart` | parser.ridgun | 34 | What the token in hand starts inside a row: a literal and its value, a text, a word, a name, a mark of the row and its row in the table, a group, a list, a nested part, bytes that are no token; or nothing (a mark that ends a row, a closer, the end). |  |
| `TypeLead` | parser.ridgun | 37 | What the token in hand starts inside a type. |  |
| `parse file` | parser.ridgun | 43 | The tokens `ts` of the source `src` of file `f`, laid out, lexed with the marks `marks`: the file as written. The line breaks are no part of S; the comments are kept by their spans. |  |
| `code and comments` | parser.ridgun | 50 | The tokens of code, and the spans of the comments, in order. |  |
| `file items` | parser.ridgun | 59 | The items of the file: the layout writes them in one part, `TOpen`, the items with a `TNext` between two, `TClose`. A file of no code has no part. |  |
| `closed part` | parser.ridgun | 67 | The `TClose` of the part in hand; what stands before it was said by the rule that stopped there. |  |
| `left over` | parser.ridgun | 73 | Tokens after the last part are none; one would be said. |  |
| `item` | parser.ridgun | 80 | One item, read by the rule its start names (`item start`). |  |
| `item start` | parser.ridgun | 99 | `module ::` starts a module; words before `::` start what `kind start` reads of them; any other row, what `row start` reads. | 1.1.68.155 |
| `row start` | parser.ridgun | 106 | `type` and the name of a type, after `opaque` or `expand` too, a type. Any other item is a clause when `=` comes before `=>` in its first row, and a signature written without its kind word (`KindNone`) when `=>` comes first; so `import line m = …` is a clause. An item with neither is an import after `import` and a path, an export after `export`, else a clause whose `=` is missing when it starts as a pattern can. | 1.1.68.155 |
| `words before colons` | parser.ridgun | 116 | The words a row starts with when `::` follows them (`fn ::`, `cpu op ::`); nothing when a token of another kind comes first. | 1.1.68.155 |
| `colons after words` | parser.ridgun | 123 | The words, when the mark after them is `::`. | 1.1.68.155 |
| `kind start` | parser.ridgun | 129 | The signature of the kind one word writes (`written kind`); else a kind a version removed, said with what is written now (`removed said`, surface); else "'…' is no kind of signature", naming the kinds. One rule: the words are data, the tables `sig kinds` and `removed kinds` decide (FINDINGS E91). | 1.1.68.155 |
| `written kind` | parser.ridgun | 136 | The kind one word writes; none for several words. | 1.1.68.155 |
| `unended start` | parser.ridgun | 141 | An item whose first row has neither `=` nor `=>`. |  |
| `can start head` | parser.ridgun | 149 | A pattern starts with a word, a name, a literal, a text or a group; never with a mark. |  |
| `starts a path` | parser.ridgun | 162 | A word, a name, a text or a raw text can name what an import reads. |  |
| `first ender` | parser.ridgun | 168 | The first `=` (a clause) or `=>` (a signature) of the item in hand outside its groups and parts; none when the item ends first. It reads only the first row of the item. The next element of a part opened inside the row leaves the depth as it is. |  |
| `error item` | parser.ridgun | 184 | An item that starts nothing: one diagnostic, and the item as an error. |  |
| `signature item` | parser.ridgun | 192 | `fn :: f Int => Int` and its clauses, nested by the layout: the kind (read by `item start`), the slots before `=>`, the types after it, then the items of its part. The types of the result by `result types` (1.1.68.129). |  |
| `result types` | parser.ridgun | 209 | The types of the result after `=>`: one at least; none is said where the first would start ("a type is missing: the line ends", FR-COMP-041 point 11), and the signature goes on with its part. | 1.1.68.129 |
| `result skipped` | parser.ridgun | 219 | Past a token after `=>` that starts no type, up to the end of the row: the part under the signature is its own. | |
| `refused kind item` | parser.ridgun | 227 | Words before `::` that write no kind of signature (`fnn ::`, the removed `agent ::` and `cpu op ::`): one diagnostic where the first word starts, with what `kind start` says, and the item with the lines of its part is skipped (one fault, one diagnostic). | 1.1.68.155 (was `unknown kind item`) |
| `kind words` | parser.ridgun | 234 | The words of the kinds, as the diagnostic names them, read from `sig kinds`. |  |
| `one of words` | parser.ridgun | 239 | Words as a choice: "a, b or c". |  |
| `after kind word` | parser.ridgun | 245 | The cursor after `fn ::` and its like; unchanged for a signature written without its kind word. |  |
| `nested items` | parser.ridgun | 251 | The items of the part after an item (its clauses, the variants of `arch`); none without one. |  |
| `closed nested` | parser.ridgun | 258 | The `TClose` that ends the clauses of a signature; anything else is said to stand after its end. |  |
| `can start slot` | parser.ridgun | 265 | A slot: a word of the name (a number too: `fnv1a 32`), a mark of the name, or a type (a hole of the template). |  |
| `slot mark` | parser.ridgun | 272 | A mark is a slot of a signature unless it is `=>`, `=` or `,`. |  |
| `slot` | parser.ridgun | 277 | One slot of a signature (`slot of`), or a type when no token is in hand. |  |
| `slot of` | parser.ridgun | 284 | A word that is no type is a word of the name, a mark a mark of the name, anything else a type. |  |
| `plain slot` | parser.ridgun | 291 | A slot that is no mark: a whole number of the name (`fnv1a 32`), a word of the name (a word that names no type), or a type. |  |
| `whole value` | parser.ridgun | 300 | The value of a whole number; none for any other start. |  |
| `module item` | parser.ridgun | 317 | `module :: name`: its words. |  |
| `word text` | parser.ridgun | 324 | The bytes of the token in hand, and the cursor after it. |  |
| `item end` | parser.ridgun | 328 | An item ends where the layout ends it; anything before is said, once. |  |
| `import item` | parser.ridgun | 334 | `import a.b`, `import a.b as m`, `import "a.b"`. |  |
| `path text` | parser.ridgun | 342 | What an import names: a raw text without its quotes, a text, or a word as written, with the words after it that a `/` joins (`slashed path`). |  |
| `slashed path` | parser.ridgun | 351 | A path written with `/` between its words (`import lib/db/paquete`): one text, as a dot and a slash mean the same in a path (FR-COMP-028 point 1; FINDINGS E86). |  |
| `text path` | parser.ridgun | 357 | The pieces of a text of no code, as one path. |  |
| `no path` | parser.ridgun | 368 | A token that cannot stand in a path: said, and the rest of the part passed over. |  |
| `alias of` | parser.ridgun | 373 | The name after `as`, or none. |  |
| `export item` | parser.ridgun | 380 | `export` and the path it names, read by `path text` as the path of an import (`export m`, `export web/router`, `export "m"`; FR-COMP-032 point 2: written as in the import); a path that ends with no name is said at its end. | 1.1.68.67: up to then the item kept the text after `export` as written, which 3c could not compare with an import written as a text. |
| `type item` | parser.ridgun | 388 | `type Name Params = parts`, after `opaque` or `expand` when written. |  |
| `name text` | parser.ridgun | 403 | The name of a type in hand, or none. |  |
| `type parts` | parser.ridgun | 411 | The parts of a type declaration: variants after `\|`, fields after `,`, and the parts of the lines after it, which the layout opened (`depth` counts them). The declaration ends where the layout ends it. |  |
| `type parts at` | parser.ridgun | 416 | One token of `type parts`: a block on the lines after `=` goes one deeper, `\|` and `,` separate parts, the end of the item ends them. A mark that separates no part of its kind is said where it stands (`separator fits`, 1.1.68.129). |  |
| `separator fits` | parser.ridgun | 430 | The mark after a part separates parts of its kind: `|` variants, `,` fields; the other stands where the types of the part go on and starts none (a comma after the variant `Green` of a union: "',' cannot start a type"). | 1.1.68.129 |
| `type part` | parser.ridgun | 436 | A field (`mut name: Type`, the `:` and `mut` when written) or a variant (`Name Types`, `m.Name`). |  |
| `no type part` | parser.ridgun | 446 | No field and no variant where a part of a type stands: recovered to the next part. |  |
| `field begins` | parser.ridgun | 452 | A field begins with a word that is no type, after `mut` when written. |  |
| `field part` | parser.ridgun | 459 | A field: the words before its name (`mut`), its name, whether `:` is written, its types. |  |
| `after colon` | parser.ridgun | 469 | The cursor after `:` when it is written. |  |
| `clause item` | parser.ridgun | 475 | A clause: its row as written, `=`, its body. |  |
| `type start` | parser.ridgun | 491 | What the token in hand starts inside a type: a name, or a word written with its module (`d.Config`); `[ ]`; `( )`; or nothing. |  |
| `hand names a type` | parser.ridgun | 505 | True when the token in hand names a type (`stands for a type`); False after the last. |  |
| `can start type` | parser.ridgun | 510 | True when the token in hand starts a type. |  |
| `type atom` | parser.ridgun | 514 | One type: a name (with a shape when `[` touches it), `[ ]`, `( )`; then `...` for the rest. |  |
| `type core` | parser.ridgun | 521 | A type by the rule its start names; the end of the line or a token that starts no type is said. |  |
| `named type` | parser.ridgun | 544 | A name; with a shape when `[` touches it (`shape form`). |  |
| `shape form` | parser.ridgun | 557 | A shape form, its name in hand and `[` touching it: the element, then its sizes (`shape sizes`). The touch decides for every type word: a first part that is no type is said at it (`no element`), and a list given to a name is written after a space (`Tensor [1, 2]`, FR-COMP-020 point 3). Read in a type and, after a type word, in a body (`name atom`). | 1.1.68.101, ASSUMPTIONS A104 |
| `no element` | parser.ridgun | 571 | The diagnostic of a shape form whose first part is no type: `Name[` starts a type and its sizes, a list given to the name goes after a space; one for every type word, no clause for a name. | 1.1.68.101, ASSUMPTIONS A104 |
| `shape sizes` | parser.ridgun | 578 | The sizes of a shape form: `^` and its rank, or each size after `*`; a size is one atom of an expression (`atom core`), so `*` stays the mark of the shape form and `Tensor[U8 * k + 1]` is no shape. | 1.1.68.101, ASSUMPTIONS A104 |
| `size atom` | parser.ridgun | 587 | One size after its `*`. | 1.1.68.101 |
| `type group parts` | parser.ridgun | 591 | The types of a group, each part read by the rule given; the parts are told by `,`. |  |
| `kept seq` | parser.ridgun | 596 | A part of a group in parentheses: one that starts no type is kept with its place and not said (`SNoType`), and the reading goes on at the end of the part, as after an error. Whether it is a fault depends on the type before the group, which the parser does not know: `Tensor(Int, 2)` is told its brackets, once. |  |
| `type seq` | parser.ridgun | 594 | Types side by side, at least one; none is a diagnostic and an error node. |  |
| `list type of` | parser.ridgun | 602 | A list of one part holds its types; of more, a tuple of them. |  |
| `parts span` | parser.ridgun | 607 | The span from the first type of the parts to the last. |  |
| `paren type` | parser.ridgun | 613 | `()`, `(A B)`, `(A, B)`, `(A B => C)`. An empty group before the arrow is said (`no parameters said`) and the type has no parameters (`empty parameters`, 1.1.68.129). |  |
| `empty parameters` | parser.ridgun | 628 | The parameters of a function type: none when they are the empty group `(() => T)`; a function of no parameters is written `(=> T)` (docs/lang/spec.md, zero-parameter lambdas). | 1.1.68.129 |
| `no parameters said` | parser.ridgun | 632 | The empty group before the arrow of a function type, said at it: "zero-parameter function type in signature uses '(=> Type)', not '(() => Type)'". | 1.1.68.129 |
| `paren kind` | parser.ridgun | 636 | `()` is the unit, one part a group, more a tuple. |  |
| `closer of` | parser.ridgun | 643 | The closer of a part: taken when it is in hand, else said once (`closer fault`). |  |
| `row` | parser.ridgun | 653 | A row: atoms and marks side by side until a token that ends it (15 §4). `r with f = v` gives its row so far to the update. |  |
| `pattern row` | parser.ridgun | 659 | The row left of `=` in a clause is a pattern: its first `=` ends it, so `with` there is a word. |  |
| `row of` | parser.ridgun | 662 | A row from the token in hand, with or without updates. |  |
| `row items` | parser.ridgun | 668 | The atoms of a row up to its end: a quota at its start, an update when allowed. |  |
| `agent start` | parser.ridgun | 689 | The word `agent` with an operand after it starts the agent form (ADR-0033 rule 4); in a pattern row, or with no operand, `agent` is a word. Whether the words name a function instead is read at stage 4, where the names are known. | 1.1.68.142 |
| `operand start` | parser.ridgun | 693 | An item that is no mark starts here. | 1.1.68.142 |
| `agent form` | parser.ridgun | 706 | The kind, the operands up to the first mark, the options of a sink (`SAgent`). | 1.1.68.142 |
| `agent kind at` | parser.ridgun | 715 | `sink` after `agent`, with an operand after it, makes a sink. | 1.1.68.142 |
| `after kind words` | parser.ridgun | 721 | The cursor after the words of the kind. | 1.1.68.142 |
| `agent options` | parser.ridgun | 726 | The options of a sink, each after a `,` that the word of an option follows; a `,` after an agent of a step is left to what holds it (a tuple). | 1.1.68.142 |
| `agent option ahead` | parser.ridgun | 730 | The word of an option is here. | 1.1.68.142 |
| `agent option` | parser.ridgun | 735 | One option, its items up to the next `,`, read and noted when wrong. | 1.1.68.142 |
| `agent option noted` | parser.ridgun | 742 | A wrong option is noted with the diagnostics of the file. | 1.1.68.142 |
| `agent option of` | parser.ridgun | 746 | `mailbox N drop`, `mailbox N block`, `drain D`; any other is said at its first word. | 1.1.68.142 |
| `wrong sink option` | parser.ridgun | 757 | How the option of that word is written (FR-COMP-009 point 7). | 1.1.68.142 |
| `mailbox shapes` | parser.ridgun | 763 | The mailbox as the language writes it, from the words of the registry. | 1.1.68.142 |
| `update start` | parser.ridgun | 767 | `with` and `f =`: the fields of an update, whose record is the row before it. |  |
| `field after with` | parser.ridgun | 770 | True when the token after `with` is followed by `=`: `with` starts an update. |  |
| `update of` | parser.ridgun | 773 | `e with f = v, g = w`: the atoms read so far are the record, then the fields set. |  |
| `base span` | parser.ridgun | 782 | The span of the atoms that are the record of an update. |  |
| `field start` | parser.ridgun | 786 | A word followed by `=` sets a field. |  |
| `field set` | parser.ridgun | 789 | One field set: its name and its value, a row. |  |
| `expression` | parser.ridgun | 797 | A row, or the rows of `a, b`: a tuple. |  |
| `one or tuple` | parser.ridgun | 803 | One expression as it is, more as a tuple. |  |
| `ends a row` | parser.ridgun | 809 | The marks that end a row: `=`, `=>`, `,`, `\|`, `\|\|`. Every other mark is an operator of the row. |  |
| `atom start` | parser.ridgun | 825 | What the token in hand starts as an atom (`atom start of`), or nothing at the end. |  |
| `atom start of` | parser.ridgun | 830 | The start a token kind gives: a literal, a text, a word, a name, a mark that is no ender of a row, a group, a list, a bad token. |  |
| `role or operator` | parser.ridgun | 857 | The role of a mark, `MOperator` for one the table does not name. |  |
| `can start atom` | parser.ridgun | 862 | True when the token in hand starts an atom. |  |
| `atom` | parser.ridgun | 867 | One atom, then the indexes that touch it: `m[i, j]`; after a word that ends in `_` and letters or a `(`, a subscript (`index of atom`). | 1.1.68.81: through `index of atom` |
| `atom started` | parser.ridgun | 871 | An atom where what starts it is known: a row asked already, to know whether it goes on. | Asked twice, each atom was classed twice (E622) |
| `index of atom` | parser.ridgun | 876 | The indexes after an atom: a word or a name spelled as a subscript is one (`subscript written`); an index touches any other atom but a mark, which indexes nothing (`:[]` is the mark `:` and an empty list; FINDINGS E113). | 1.1.68.81 |
| `subscript written` | parser.ridgun | 883 | A word, or a name with a capital (`M_ij`), spelled as a subscript (`subscript parts` of the lexer): the word of its tensor at its bytes, and its letters. Whether `a_i` is a subscript or a name of its own is read by the scope at stage 4. | 1.1.68.98, ASSUMPTIONS A100 |
| `subscript base` | parser.ridgun | 888 | The word of the tensor at the bytes before its `_`, of the kind of the atom. |  |
| `mark or indexed` | parser.ridgun | 893 | An index touches any atom but a mark. |  |
| `name atom` | parser.ridgun | 973 | A name; a type word (`word class`) that `[` touches starts a shape form (`SWrittenType`): `Tensor[U8 * 300]`, `Tensor[U8 * n] t`. A variable letter with `[` is a value and its index (`M[i, j]`); with a space a call with a list. | 1.1.68.101, ASSUMPTIONS A103 |
| `shape or filled` | parser.ridgun | 982 | A shape form, or with `with` after it the shape form with the value of every element, the rest of the row (`SFilled`, FR-COMP-020 point 6; ASSUMPTIONS A110). | 1.1.68.127 |
| `subscript of` | parser.ridgun | 901 | A subscript: its letters, or, with no letters and a `(` against the `_`, the group of its places (FR-COMP-010 point 2), each an optional `arg` and then a row: a value, a range, or the whole dimension, `..` or a place left empty (`t_(i, j)`, `m_(r,)`, `m_(, arg)`, `m_(a..b,)`); or a row bound to a row by `=`. Stage 4 tells them apart. |
| `subscript place` | parser.ridgun | 915 | A place of a subscript: a row, the same after the word `arg` (the dimension the function of a map takes, FR-COMP-010 point 3), or a row bound to a row by `=` (`i=a..b`, a letter and a range of its axis). The node after `arg` holds the span of the word, first byte to last: the place at hand alone is empty, and the printer of S wrote nothing for the word (`z_(, arg)` printed `z_(, )`, which reads another tree; FINDINGS E494). |
| `place row` | parser.ridgun | 932 | A row of a place of a subscript, or one side of its `=`: a range when the row has `..` (the role of the mark, `MRange`), its two ends the items before and after it, each a row; `..` alone is the whole dimension, as a place left empty; one end not written is said at the place (FR-COMP-010 point 2). |
| `ranged row` | parser.ridgun | 937 | The row as it is, or the range it writes, cut at its first `..` (FR-COMP-010 point 2). | 1.1.68.104 |
| `range split` | parser.ridgun | 944 | The items before and after the first `..` of a row, and the place of the mark. | 1.1.68.104 |
| `range mark at` | parser.ridgun | 951 | The place of an item that is the mark `..`, by the role the grammar gives the mark (`MRange`); no spelling compared. | 1.1.68.104 |
| `range written` | parser.ridgun | 957 | `SRange` of the two ends, each a row, and the place of `..`; an end not written said at the place and noted. | 1.1.68.104 |
| `row run` | parser.ridgun | 964 | Items side by side as one row, from the start of the first to the end of the last. | 1.1.68.104 |
| `range end` | parser.ridgun | 967 | The diagnostic of a range with an end not written: `a..b`. | 1.1.68.104 |
| `indexed` | parser.ridgun | 989 | An atom followed by `[` that touches it is an index (`a[i]`); `a [i]` is a list beside it. |  |
| `atom core` | parser.ridgun | 998 | An atom by the rule its start names. |  |
| `core started` | parser.ridgun | 1001 | The rule of an atom, by what starts it. | |
| `taken leaf` | parser.ridgun | 1019 | The token in hand taken as the end of a node: the node, and the place after it. | The place is made once and read for both; written in each rule, `take p` made it twice (E622) |
| `raw inside` | parser.ridgun | 1025 | The bytes of a text in single quotes, between them. |  |
| `bad atom` | parser.ridgun | 1029 | A token the lexer could not read: it said why at the same place. |  |
| `text atom` | parser.ridgun | 1033 | The pieces of a text and its code, to its end. |  |
| `paren atom` | parser.ridgun | 1051 | `( )`: nothing, a mask, a lambda, one row, or a tuple. |  |
| `paren rest` | parser.ridgun | 1060 | `before`: the diagnostics said when the group opened. |  |
| `paren of` | parser.ridgun | 1070 | One part in `( )` is a group, more a tuple. |  |
| `mask ahead` | parser.ridgun | 1076 | A mask is `+` and `_`, at least one, up to `)`: `(+ _ _ +)`. |  |
| `mask atom` | parser.ridgun | 1083 | `(+ _ _ +)`: one Bool for each place, True where a `+` stands. |  |
| `list atom` | parser.ridgun | 1089 | `[ ]`: the rows of a list. |  |
| `group items` | parser.ridgun | 1096 | The rows of `[ ]` separated by `,`; none for `[]`. |  |
| `body` | parser.ridgun | 1105 | The body after `=` or `=>`: the part the layout opened on the lines after it, or the rest of the line. |  |
| `braced` | parser.ridgun | 1114 | A part the layout made: a list of `\|` options, the lines of `\|\|`, or a block of statements. |  |
| `can start arm` | parser.ridgun | 1133 | An option starts with `\|`, on its line (after `TNext`) or inside one. |  |
| `arm` | parser.ridgun | 1136 | One option: its head, `=>`, its body. |  |
| `arm body` | parser.ridgun | 1165 | What an option gives. A binding or a store is a statement, which a block holds and the line of `=>` does not: it is said at its `=`, and the option ends there, so the options after it are read. | |
| `after head` | parser.ridgun | 1150 | What an option lacks where its head ends: `=>` and its value. A `\|` there reads as a second pattern for one result, which `or` joins (FR-COMP-038, several patterns for one result, point 9). | |
| `after next` | parser.ridgun | 1155 | The cursor past a `TNext` in hand. |  |
| `can start par line` | parser.ridgun | 1160 | True at a `\|\|` line, at its first or after a `TNext`. |  |
| `par line` | parser.ridgun | 1163 | One `\|\|` line: its expression. |  |
| `statement whole` | parser.ridgun | 1170 | A statement and the rest of its row: a token left after it, which no form of a statement takes, is said there with what it may stand for, and the statement is a node in error that holds it; the rest of the row is read no further, and the block goes on with its next row. What the statement said itself is said once. | |
| `row left` | parser.ridgun | 1176 | The statement, when its row ends after it; else a token is left that no statement takes, said once, and the rest of the row is read no further. | |
| `at row end` | parser.ridgun | 1183 | The row in hand ends: the next row of its level, the end of the level, or the end of the file. | |
| `statement` | parser.ridgun | 1190 | A statement of a block: `p = e`, or an expression. |  |
| `removed row` | parser.ridgun | 1196 | The words of the removed form the row starts with, as the reader says them. | |
| `row starts` | parser.ridgun | 1202 | Whether the tokens in hand are the words given. | |
| `statement read` | parser.ridgun | 1207 | `p = e`, or an expression. | |
| `quota start` | parser.ridgun | 1218 | A row that starts with `with` and has the word `do` before it ends is a quota (FR-COMP-007); the settings of a quota are told apart by `,`, so a `,` does not end it. | 1.1.68.93: a `,` ended the scan, so `with region 64_KB, timeout 500_ms do` was read as a tuple (FINDINGS E129). |
| `do ahead` | parser.ridgun | 1221 | The scan of `quota start`: `do` at depth 0 before the row ends; a `,` at depth 0 goes on, the next line of a block ends it. |  |
| `quota` | parser.ridgun | 1239 | `with timeout 100 do`, `with region 64_KB, timeout 500_ms do`: its settings up to `do`, each a row, told apart by `,`; then its body: the block on the lines after it, or the rest of the row. | 1.1.68.93: settings as rows (E129). |
| `quota setting` | parser.ridgun | 1249 | One setting of a quota, up to `,` or `do`: its kind and its value (`setting read`), noted when it could not be read (`setting noted`). |  |
| `setting noted` | parser.ridgun | 1257 | A setting that could not be read noted with the diagnostics of the file. | 1.1.68.103 |
| `setting read` | parser.ridgun | 1261 | The kind of a setting, from the table of the kinds of a scope by its first word (`scope kind of`, common/builtins), and its value, the words after it as a row; another first word said at that word, no words or no value said at the setting (FR-COMP-007). No stage after this one reads the text of a setting. | 1.1.68.103 |
| `no quota kind` | parser.ridgun | 1268 | The diagnostic of a setting that names no kind: the kinds of the table, each with its value. | 1.1.68.103 |
| `removed rows` | parser.ridgun | 1289 | The forms of a row of a block a version took out of the language: the words it starts with, and what the reader says after them. The row and the block under it are read no further. | |

## compose.ridgun (19 lines)
The wiring of 15 §5 for stages 1 and 2: the bytes of a file through the lexer, the layout and the parser, the diagnostics in the order of the stages. No rule here (law 6).

| Function | File | Line | What it does | Cost and notes |
|---|---|---|---|---|
| `read surface` | compose.ridgun | 18 | The S of a file: its bytes, its file and the spellings of the table of marks. 02 names the export of `front/read` `read file`, the name of the built-in that reads a file: this is `read surface`. |  |
