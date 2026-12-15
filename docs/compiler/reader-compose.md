# src/main/ridgun/lib/front/meaning/compose.ridgun: function reference

The combiners of stage 4, the reader of names (10 §4, §5; 1.1.68.75, 08 step 2f, TASK-0191): they join the leaves of front/meaning/reader and decide nothing. The tests are TS-COMP-066 (src/test/ridgun/test reader compose.ridgun); the decisions are ASSUMPTIONS A77 to A86.

Why the run is read as a list of operands and word operators, and the operators joined after (and not a tree of marks read by `read marks`, 10 §5): a word operator is an operator only where no reading of its run takes it (A77, A79). Why a value is applied only at the head of a run, and each operand after it is a segment that applies nothing: FR-COMP-014 point 1, `f x y` with `f` a local gives `f` the two operands, and `k x low` gives `k` the value of `low x`; an operand that applied would read `x y` as a call. Why the first part and its item are handed apart from those after them (`head segment`, `readings from`): the value of a head is the first part of the rest, read again; put in front of the rest it would copy the rest at every name of a chain, and a row of n names would cost n² (measured: 300 MB at 4 000 names, 59 MB at 8 000 after). Why a module word is read by the same search in the trie of its module (`module segment`), not by a case: design 10 §1 names it an argument of the search, and ADR-0028 rules 4 and 5 are the readings from the part after it, by the most words (A83). Why the forms of 04 (a text, a lambda, a block, options, `||`, `with`, a mask, an index) are an internal error here: 08 gives their builders to step 2g (TASK-0192), and `read expr` names every kind of S, so none is read by chance.

| Function or type | Line | What it does | Notes |
|---|---|---|---|
| `Env` | 36 | What every function of the stage reads: the rows, the trie and the scope of the section, the locals, the table of marks. | 1.1.68.75 |
| `Segment` | 39 | A segment read: its value, and the parts and their items after it. | 1.1.68.75 |
| `read program` | 45 | Stage 4 (04; 10 §4): the function of every row whose declaration writes the clauses of a function, in the order of the rows. |   |
| `function rows` | 51 | The rows of functions, with their declarations and items. |   |
| `row of function` | 56 | A row of a function, when its declaration writes one. |   |
| `written fn items` | 62 | The items a declaration of a function writes; none for the other kinds, each named. |   |
| `read function` | 72 | One function: its clauses read in the scope of its section against its template, its parameters at the places of their types in its signature, then numbered (`number locals`); an internal error for a row whose section has no scope. | A parameter is known by the place of its type in the signature, where nothing binds. |
| `clauses written` | 85 | The clauses of the items of a function, in their order: those its signature holds, and those after it at the level of the file. |   |
| `item kind clauses` | 94 | What an item gives of clauses: the items it holds, one clause, or none; each kind named. |   |
| `param places` | 105 | The parameters of a function: a local at the place of each type of its signature before `=>`. |   |
| `slot places` | 110 | The places of the types among the slots of a signature. |   |
| `read expr` | 121 | One expression of S, by its kind. The forms the builders of 04 make into nodes (a text, a lambda, a block, options, parallel lines, `with`, a mask, an index) are read by those builders (08 step 2g). | 1.1.68.75; 1.1.68.83: a block, options, `||` lines, a binding, a lambda by their builders; options in parentheses a function; a row that ends with `||` lines; a block begins a scope (`block start`) |
| `read block` | 151 | A block: its statements in order, each binding its locals for those after it (10 §4: a fold, the locals grow); its value is the value of the last. | 1.1.68.83 |
| `read last` | 157 | The last statement gives the value of the block: a write gives `()`; one that binds a new name is said. | 1.1.68.83 |
| `unread binding` | 165 | The diagnostic of a last statement that binds a name no statement reads. | 1.1.68.83 |
| `read statement` | 170 | One statement before others: `p = e` and `e -> v` give a value its place (`read assign`), `||` lines bind for the rest (`Par`), any other is done before the rest (`Then`). | 1.1.68.83 |
| `read assign` | 182 | A value given its place (`assign form`): `Let`, `LetMut`, `Set`, `FieldSet`; a local bound without `mut` given a new value is said and read as a new local. | 1.1.68.83 |
| `rebound` | 190 | The diagnostic of a local bound without `mut` given a new value (spec: immutable by default). | 1.1.68.83 |
| `after write` | 194 | The statements after a write; none gives `()`. | 1.1.68.83 |
| `field named` | 200 | The field of a name, by the readings of the scope from its word with one operand, its record; among several, stage 5 chooses by the type. | 1.1.68.83 |
| `field of lead` | 205 | The fields a reading ends on. | 1.1.68.83 |
| `field of callee` | 209 | A callee as a reference to a field. | 1.1.68.83 |
| `read let` | 214 | A value bound to a pattern: its words are locals of the statements after it. | 1.1.68.83 |
| `ParLine` | 220 | A line of `||`: the value it computes and the name it binds, if one. | 1.1.68.83 |
| `read par` | 225 | `||` lines and the statements after them (04: `Par binds result`, the binds in written order; their graph is found from the locals they use). | 1.1.68.83 |
| `par of lines` | 230 | Lines with no name and nothing after them give the tuple of their values (spec, direct parallel pipe block); else each line names its value. | 1.1.68.83 |
| `is named` | 235 | Whether a line of `||` binds a name. | 1.1.68.83 |
| `line name` | 239 | The name a line binds; one with none is said. | 1.1.68.83 |
| `par tuple` | 244 | The tuple of the lines, each value bound to a local at the place of its line. | 1.1.68.83 |
| `line pat` | 247 | The pattern of the local of a line with no name. | 1.1.68.83 |
| `line var` | 250 | The local of a line with no name, as a value. | 1.1.68.83 |
| `par from binds` | 253 | The values of the lines, read with the locals of every line, and the statements after. | 1.1.68.83 |
| `par result` | 256 | The statements after the lines; none is said. | 1.1.68.83 |
| `par binds` | 260 | The binds of `Par`: each pattern with its value. | 1.1.68.83 |
| `par line parts` | 264 | A line of `||`: `e -> name`, by `pipe form`; else a value with no name. | 1.1.68.83 |
| `par named` | 269 | The name of a line when its last pipe binds. | 1.1.68.83 |
| `no par name` | 273 | The diagnostic of a line of `||` with no name where one is needed. | 1.1.68.83 |
| `read guards` | 280 | Guards: each option a condition, or none when written `otherwise`, and its result (04: `Match []` with conditions). | 1.1.68.83 |
| `guard arm` | 283 | One guard. | 1.1.68.83 |
| `read alternatives` | 290 | Alternatives on a value: each option a pattern that binds its words for its condition and its result (04: `Match [e] arms`; FR-COMP-038 point 3). | 1.1.68.83 |
| `alternative arm` | 293 | One alternative: its pattern, then its condition and result with its locals. | 1.1.68.83 |
| `arm guarded` | 297 | The condition, if one, and the result of an alternative. | 1.1.68.83 |
| `read lambda` | 305 | A lambda: its parameters, the items of its rows, patterns that bind their words for its body (04: `Lambda pats e`, not lifted). | 1.1.68.83 |
| `lambda part` | 310 | A parameter of a lambda: a group of several items with no constructor first is one tuple (FR-COMP-013). | 1.1.68.83 |
| `read options value` | 317 | Options in parentheses as a value: a function of one parameter matched by the alternatives (FR-COMP-038), its local at the place of the parentheses. | 1.1.68.83 |
| `built later` | 322 | A form the builders of 04 make into nodes, said as an internal error until they are written (08 step 2g). | 1.1.68.75; 1.1.68.81: its text from `made by builders` |
| `read with` | 329 | `r with f = v, g = w` (04, the builders of core): the record with those fields changed, `NUpdate`. |   |
| `field given` | 332 | One field of `with` and its value, the field by the readings of the scope (`field named`). |   |
| `read quota` | 337 | A quota (FR-COMP-007): a scope for each setting, the first written the outermost, around the block, `NScope`. | The order of the old reader, which wrapped the first setting around the rest. |
| `setting of quota` | 344 | The kind a setting names by its first word (`scope kind word` of each of `scope kinds`), and its value: the words after it. | Data, not a clause for each word (law 4). |
| `no quota kind` | 350 | A setting no kind names: the settings a quota takes, from the list of kinds. |   |
| `read row` | 355 | A row: cut at its marks, told apart at its pipes, read. | 1.1.68.75 |
| `read piped` | 359 | What is before the first pipe, then each pipe on the value so far. | 1.1.68.75 |
| `read after pipe` | 362 | One pipe on the value so far, by `pipe form`: what follows takes the value (`read into`), a word bound where the value is no operand is said, a drop discards it, alternatives are left to the builders of 04. | 1.1.68.75; 1.1.68.83: alternatives by `read alternatives`; a word bound where nothing follows by `bind in expression` |
| `bind in expression` | 372 | A word after the last pipe where no statement follows: a local is the value applied (ASSUMPTIONS A98); any other word said. | 1.1.68.83 |
| `read into` | 379 | What follows a pipe, given its value: in the place of the placeholder written there, or with none as the first part; two placeholders are said (FR-COMP-014 point 2, A92). | 1.1.68.78; 1.1.68.83: after a function value, the value as its first operand (`function first`) |
| `function first` | 389 | Whether what follows a pipe starts with a function value: the value is its first operand (FR-COMP-001 §1, ADR-0043). | 1.1.68.83 |
| `placeholder after first` | 393 | The pieces with a `_` after their first item, where the value goes. | 1.1.68.83 |
| `placeholders` | 397 | The placeholders written at the top of the pieces of a row. | 1.1.68.78 |
| `is placeholder` | 402 | Whether an element is the placeholder word of the registry. | 1.1.68.78 |
| `read flat` | 409 | The pieces of a row between two pipes: the runs read, the operators joined; the value of the pipe before as the first part, or in the place of the placeholder. | 1.1.68.75; 1.1.68.78: the placeholder |
| `read pieces` | 412 | The runs read and the operators between them, in order; the placeholder given the value of the pipe. | 1.1.68.75; 1.1.68.78: the placeholder |
| `held part` | 417 | An element of a run as a part: the value of the pipe for the placeholder. | 1.1.68.78 |
| `lead operand` | 424 | The value of the pipe before, standing before an operator. | 1.1.68.75 |
| `joint value` | 430 | The tree of operators as nodes of N: an operator with its operands is a call of the symbols declared for it; with none, the operator as a value. | 1.1.68.75 |
| `read parts` | 439 | The parts of a run, each classified once. | 1.1.68.75 |
| `masks taken` | 444 | A mask after a part takes the value of that part, in a run and after a pipe (docs/lang/spec.md, sequence masks, the mask selector); a mask first in its run is said, an error left in its place. | One rule for `s(+ _)` and `-> (+ _ +) ->`: the value of a pipe is the part before the mask. |
| `masked parts` | 450 | The parts after one: a mask there takes its value. |   |
| `mask of` | 456 | The places of a mask and its span, when the part is one. |   |
| `part value` | 461 | The value of a part: read when it is still of S. |   |
| `masked` | 468 | A value matched against a tuple of the places of a mask: a local for each place kept, `_` for each dropped; the value kept, or the tuple of those kept. | The local of place k is numbered by the place k + 1 after the start of the mask, inside it, where nothing else binds: S writes a mask as its places (`Mask [Bool]`, 03 §4), without a place for each. |
| `MaskPlace` | 475 | A place of a mask: kept or not, and its local. |   |
| `mask places` | 477 | The places of a mask with their locals. |   |
| `mask pat` | 481 | The pattern of a place: its local when kept, `_` when dropped. |   |
| `kept value` | 485 | The one value kept, or the tuple of those kept. |   |
| `mask alone` | 489 | A mask with no value before it. |   |
| `read run` | 494 | A run: a word operator no reading takes, or a segment with the operands given to its value. The items are those of the parts, one for one. | 1.1.68.75; 1.1.68.84: says a tie of such an operator (`closed tie`) |
| `given operands` | 501 | The value of a head applied to the operands after it, then the rest of the run. | 1.1.68.75 |
| `applied run` | 504 | The value of a head applied to its operands, an operand of the operators, then the rest of the run. | 1.1.68.75 |
| `Operands` | 511 | The operands after a head: each a segment of its own, up to the end of the run or a word operator no reading takes. | 1.1.68.75 |
| `operands from` | 513 | The operands after a head, each a segment. | 1.1.68.75 |
| `word operator first` | 521 | A word operator at the front of a run when no reading from it takes its word (ASSUMPTIONS A77). | 1.1.68.75; 1.1.68.84: an operator written before its operand, alone in parentheses |
| `closed tie` | 534 | An operator written before its operand, in parentheses at the front of a run, where a template declared with a hole first takes it as its first operand too: two readings of one length, said (ADR-0031 rule 4). | 1.1.68.84 |
| `word operator unread` | 539 | Whether a word operator stands as an operator: no reading takes it, and it is written as a word. | 1.1.68.75 |
| `read clause` | 555 | One clause: the items its template reads (`template items`), in the holes of that template (`head items`), read as patterns that bind their words, then its body with those locals (10 §4). | 1.1.68.81 |
| `read arm` | 558 | The arm of a clause: its patterns, no condition, its body read with their locals. | 1.1.68.81 |
| `env with locals` | 561 | The environment with other locals. | 1.1.68.81 |
| `read patterns` | 565 | The patterns of a group, in order: each binds its words for those after it and for the body. | 1.1.68.81 |
| `pattern list` | 568 | The patterns of a list of items, from a group read so far. | 1.1.68.81 |
| `read pattern` | 572 | One pattern of S, by its kind, one clause for each kind; a form that cannot start a pattern is said with what it is. | 1.1.68.81; 1.1.68.82: a word with dots by `word or path` |
| `name pattern` | 594 | A name where a pattern stands: one capital letter (`type letter`, never a type nor a constructor, which 3b refuses) is a local, as a lower word; else a constructor. | 1.1.68.81; 1.1.68.82: a name with dots is a constructor with its path |
| `word or path` | 601 | A word where a pattern stands: a local it binds, or a constructor written with dots. | 1.1.68.82 |
| `pattern of row` | 608 | A row where a pattern stands: cut at its marks, its runs read left to right, the marks joined by their levels. | 1.1.68.81 |
| `pattern piped` | 611 | The pieces of a pattern row joined; a pipe joins no pattern. | 1.1.68.81 |
| `Joins` | 616 | The pieces of a pattern row read so far, the last first, and the words bound by them. | 1.1.68.81 |
| `pattern pieces` | 618 | The pieces of a pattern row, read left to right. | 1.1.68.81 |
| `pattern piece` | 621 | One piece: a run read as a pattern, or a mark kept for the joining. | 1.1.68.81 |
| `place of run` | 625 | The place of a run, from its first item to its last. | 1.1.68.81 |
| `pattern run` | 632 | A run of a pattern: a constructor and the patterns in its holes, found by the readings of the scope as the head of an expression is (10 §3); else one part alone. | 1.1.68.81; 1.1.68.82: a constructor with dots (`dotted pattern`), else `scope pattern` |
| `scope pattern` | 638 | A run of a pattern read by the readings of the scope; a part no reading starts from, alone. | 1.1.68.82 |
| `dotted pattern` | 645 | A constructor written with dots and its parts: its last piece read where its path says; no reading said with its type or its module, a path of no module and no type said. | 1.1.68.82 |
| `pattern reading` | 653 | The best of the readings from the first part of a run, read as a constructor and its parts where the lookup says. | 1.1.68.82 |
| `pattern alone` | 658 | A part no reading starts from: a pattern by its kind, a name of one letter a local; a name no constructor reads from, or a part with others after it, said. | 1.1.68.81; 1.1.68.84: any item that is no word |
| `pattern lead` | 667 | A constructor and its parts: the declarations the reading ends on that are constructors, each hole a pattern. | 1.1.68.81; 1.1.68.82: its declarations by `lookup callee` |
| `ctor pattern` | 674 | The pattern of a constructor, and an item after its parts said. | 1.1.68.81 |
| `pattern fills` | 678 | The holes of a constructor, read left to right. | 1.1.68.81 |
| `fill pattern` | 682 | A hole of a constructor: the pattern of its item; a constructor of no part written whole. | 1.1.68.81; 1.1.68.84: a constructor with its parts as a part, said |
| `run item at` | 689 | The item at a place of a run; one a reading gives is always there. | 1.1.68.81 |
| `head segment` | 694 | The head of a segment and its value, then the names written after it that take that value, left to right. `p`, `i`: the first part and its item; `ps`, `is`: those after it. | 1.1.68.75; 1.1.68.82: a word with dots first (`dotted segment`), else `named segment` |
| `named segment` | 699 | The head of a segment of a word without dots: the module its words name, else the readings of the scope. | 1.1.68.82 |
| `part pieces` | 704 | The pieces of a part written with dots; none for a value of N. | 1.1.68.82 |
| `dotted segment` | 710 | A name written with dots, the head of a segment: its last piece read where its path says, from the parts after it; a path of no module and no type said. | 1.1.68.82 |
| `dotted lead` | 715 | The readings from the last piece of a path, in the trie of its module or of the scope; none said by `dotted unread`. | 1.1.68.82 |
| `dotted unread` | 725 | A name written with dots from whose last piece no reading starts: no such constructor of its type, or no such name of its module. | 1.1.68.82 |
| `path of` | 733 | Where a name written with dots is read: the longest run of its first pieces that names a module (ADR-0028 rules 7 and 9; A73), the trie of that module, else of the scope; then its last piece alone, or a type and a constructor of it (FR-COMP-045 point 7; A97). | 1.1.68.82 |
| `path left` | 739 | The pieces after the module: one, a name; two, a type and its constructor; any other number, none. | 1.1.68.82 |
| `no dotted path` | 744 | The diagnostic of a name written with dots whose pieces before its last two name no module. | 1.1.68.82 |
| `lookup callee` | 751 | The declarations a reading ends on, of the kinds asked: by the tiers of the scope; after a type written with a dot, the constructors of that type. | 1.1.68.82 |
| `scope segment` | 755 | The head of a segment read in the trie of the scope; with no reading, the words of a module of the program the section does not see (`unseen segment`). | 1.1.68.75; 1.1.68.78: a module not seen (A90) |
| `scope lead` | 760 | The best reading of the scope as the head, read with its operands. | 1.1.68.78; 1.1.68.82: the lookup of the scope |
| `unseen segment` | 766 | Where no name of the scope reads, words that name a module of the program the section does not see: its names written with its word (FR-COMP-012 point 3); only there (ADR-0031 rule 1, A90). | 1.1.68.78 |
| `Reach` | 773 | Which modules a word in front of a name may name: those the section sees, or every module of the program. | 1.1.68.78 |
| `Owned` | 777 | The type written before a constructor with a dot, or none. | 1.1.68.82 |
| `Lookup` | 778 | Where the head of a segment is read: a trie, and the type written before a constructor with a dot, when one is. | 1.1.68.82 |
| `Path` | 782 | A name written with dots: where it is read, its last piece, and the words of the module its first pieces name. | 1.1.68.82 |
| `module named by` | 787 | The module the words at the front of a segment name, in a reach: the longest run of bare words, none a local, that names one, a module word after a module word its submodule (ADR-0028 rules 1, 3, 7), with those words. | 1.1.68.75: A83; 1.1.68.78: the reach (A90) |
| `longest module` | 791 | The words that name a module, while one more word still names one. | 1.1.68.75 |
| `longer module` | 796 | One more bare word, not a local, after the words of a module. | 1.1.68.75 |
| `module by words` | 802 | A module by its words: one the section sees (its own, an import, an alias: ADR-0028 rule 2), a submodule of the module the words before named (rule 7), or in the reach of the program any module of it. | 1.1.68.78 |
| `module segment` | 813 | After the words of a module, the reading from the part that follows them in the trie of that module: a name of the module (rule 4) or its operator after the first operand (rule 5), by the most words; nothing there is said (rule 6). | 1.1.68.75: A83 |
| `module lead` | 820 | The head read in the trie of the module; with no reading there, the diagnostic of rule 6 at the part, with the names of the module whose words are all there in another order. | 1.1.68.75; 1.1.68.77: the names in another order (ASSUMPTIONS A89); 1.1.68.82: the lookup of the module |
| `module unread` | 824 | The diagnostic of ADR-0028 rule 6: the module, that no name of it reads from what follows, and the hint given. | 1.1.68.75 |
| `read lead` | 830 | The value of the head, and the parts and items after it. | 1.1.68.75; 1.1.68.79: a reading whose last hole takes the rest; 1.1.68.82: takes a `Lookup`, not a trie |
| `rest fill` | 854 | The place where the hole that takes the rest starts, if the reading has one. | 1.1.68.79 |
| `read rest call` | 862 | A named head whose last hole takes the rest: the fills before it, then the operands from its place, each a segment, up to the end of the run or a word operator no reading takes (A93). | 1.1.68.79; 1.1.68.82: its declarations by `lookup callee` |
| `rest operands` | 867 | The call with its fixed operands and those of the rest, and the parts and items after them. | 1.1.68.79 |
| `is rest` | 870 | Whether a fill is the hole that takes the rest. | 1.1.68.79 |
| `chained` | 838 | The value of a segment as the first part of the rest, read again while a name takes it. | 1.1.68.75 |
| `taken by name` | 843 | The value taken by the name after it, and read again; a diagnostic said, the value stands. | 1.1.68.75; 1.1.68.82: the lookup of the scope |
| `read call` | 848 | A named head: a call of the declarations its reading ends on, by the tiers, with its fills read. | 1.1.68.75; 1.1.68.82: its declarations by `lookup callee` |
| `read fill` | 876 | A hole filled by one part, a value or a local; or by a name written whole. | 1.1.68.75; 1.1.68.79: the rest is read by `read rest call`, an internal error here; 1.1.68.84: a call |
| `named value` | 884 | A name written whole: with no operand, the value of its call; with operands open, the function as a value (a function, a constructor, a field). | 1.1.68.76: operands open (ASSUMPTIONS A87) |
| `whole name` | 887 | The value of a name written whole: its call with no operand, the function itself with operands open. | 1.1.68.76 |
| `first value` | 892 | The value of a part that no name reads from: a local, a value of S read by its kind, a value of N. | 1.1.68.75 |
| `local word` | 898 | The local a bare word stands for. | 1.1.68.75 |
| `part span` | 904 | The place of a part. | 1.1.68.75 |
| `part at` | 910 | The part at a place of a segment; one the reading gives is always there, so its absence is an internal error at the segment. | 1.1.68.75 |
| `parts span` | 916 | The place of the first n parts: from the start of the first to the end of the last. | 1.1.68.75 |
| `first parts` | 919 | The first n parts. | 1.1.68.75 |
| `spans of` | 925 | The place of values, from the first to the last. | 1.1.68.75 |
| `end named` | 930 | A template as the diagnostics write it. | 1.1.68.75 |
| `sym template` | 933 | The template of a row as the diagnostics write it. | 1.1.68.75 |
| `literal` | 940 | A literal of S as a literal of N. | 1.1.68.75; 1.1.68.81: its diagnostic from `unsigned least` |
