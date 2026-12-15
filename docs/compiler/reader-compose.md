# src/main/ridgun/lib/front/meaning/compose.ridgun: function reference

The combiners of stage 4, the reader of names (10 §4, §5; 1.1.68.75, 08 step 2f, TASK-0191): they join the leaves of front/meaning/reader and decide nothing. The tests are TS-COMP-066 (src/test/ridgun/test reader compose.ridgun); the decisions are ASSUMPTIONS A77 to A86.

Why the run is read as a list of operands and word operators, and the operators joined after (and not a tree of marks read by `read marks`, 10 §5): a word operator is an operator only where no reading of its run takes it (A77, A79). Why a value is applied only at the head of a run, and each operand after it is a segment that applies nothing: FR-COMP-014 point 1, `f x y` with `f` a local gives `f` the two operands, and `k x low` gives `k` the value of `low x`; an operand that applied would read `x y` as a call. Why the first part and its item are handed apart from those after them (`head segment`, `readings from`): the value of a head is the first part of the rest, read again; put in front of the rest it would copy the rest at every name of a chain, and a row of n names would cost n² (measured: 300 MB at 4 000 names, 59 MB at 8 000 after). Why a module word is read by the same search in the trie of its module (`module segment`), not by a case: design 10 §1 names it an argument of the search, and ADR-0028 rules 4 and 5 are the readings from the part after it, by the most words (A83). Why the forms of 04 (a text, a lambda, a block, options, `||`, `with`, a mask, an index) are an internal error here: 08 gives their builders to step 2g (TASK-0192), and `read expr` names every kind of S, so none is read by chance.

| Function or type | Line | What it does | Notes |
|---|---|---|---|
| `Env` | 35 | What every function of the stage reads: the rows, the trie and the scope of the section, the locals, the table of marks. | 1.1.68.75 |
| `Segment` | 38 | A segment read: its value, and the parts and their items after it. | 1.1.68.75 |
| `read expr` | 44 | One expression of S, by its kind. The forms the builders of 04 make into nodes (a text, a lambda, a block, options, parallel lines, `with`, a mask, an index) are read by those builders (08 step 2g). | 1.1.68.75 |
| `built later` | 65 | A form the builders of 04 make into nodes, said as an internal error until they are written (08 step 2g). | 1.1.68.75; 1.1.68.81: its text from `made by builders` |
| `read row` | 70 | A row: cut at its marks, told apart at its pipes, read. | 1.1.68.75 |
| `read piped` | 74 | What is before the first pipe, then each pipe on the value so far. | 1.1.68.75 |
| `read after pipe` | 77 | One pipe on the value so far, by `pipe form`: what follows takes the value (`read into`), a word bound where the value is no operand is said, a drop discards it, alternatives are left to the builders of 04. | 1.1.68.75 |
| `read into` | 86 | What follows a pipe, given its value: in the place of the placeholder written there, or with none as the first part; two placeholders are said (FR-COMP-014 point 2, A92). | 1.1.68.78 |
| `placeholders` | 92 | The placeholders written at the top of the pieces of a row. | 1.1.68.78 |
| `is placeholder` | 97 | Whether an element is the placeholder word of the registry. | 1.1.68.78 |
| `read flat` | 104 | The pieces of a row between two pipes: the runs read, the operators joined; the value of the pipe before as the first part, or in the place of the placeholder. | 1.1.68.75; 1.1.68.78: the placeholder |
| `read pieces` | 107 | The runs read and the operators between them, in order; the placeholder given the value of the pipe. | 1.1.68.75; 1.1.68.78: the placeholder |
| `held part` | 112 | An element of a run as a part: the value of the pipe for the placeholder. | 1.1.68.78 |
| `lead operand` | 119 | The value of the pipe before, standing before an operator. | 1.1.68.75 |
| `joint value` | 125 | The tree of operators as nodes of N: an operator with its operands is a call of the symbols declared for it; with none, the operator as a value. | 1.1.68.75 |
| `read parts` | 134 | The parts of a run, each classified once. | 1.1.68.75 |
| `read run` | 139 | A run: a word operator no reading takes, or a segment with the operands given to its value. The items are those of the parts, one for one. | 1.1.68.75 |
| `given operands` | 146 | The value of a head applied to the operands after it, then the rest of the run. | 1.1.68.75 |
| `applied run` | 149 | The value of a head applied to its operands, an operand of the operators, then the rest of the run. | 1.1.68.75 |
| `Operands` | 156 | The operands after a head: each a segment of its own, up to the end of the run or a word operator no reading takes. | 1.1.68.75 |
| `operands from` | 158 | The operands after a head, each a segment. | 1.1.68.75 |
| `word operator first` | 165 | A word operator at the front of a run when no reading from it takes its word (ASSUMPTIONS A77). | 1.1.68.75 |
| `word operator unread` | 171 | Whether a word operator stands as an operator: no reading takes it, and it is written as a word. | 1.1.68.75 |
| `read clause` | 187 | One clause: the items its template reads (`template items`), in the holes of that template (`head items`), read as patterns that bind their words, then its body with those locals (10 §4). | 1.1.68.81 |
| `read arm` | 190 | The arm of a clause: its patterns, no condition, its body read with their locals. | 1.1.68.81 |
| `env with locals` | 193 | The environment with other locals. | 1.1.68.81 |
| `read patterns` | 197 | The patterns of a group, in order: each binds its words for those after it and for the body. | 1.1.68.81 |
| `pattern list` | 200 | The patterns of a list of items, from a group read so far. | 1.1.68.81 |
| `read pattern` | 204 | One pattern of S, by its kind, one clause for each kind; a form that cannot start a pattern is said with what it is. | 1.1.68.81; 1.1.68.82: a word with dots by `word or path` |
| `name pattern` | 226 | A name where a pattern stands: a local when it binds as a word, else a constructor. | 1.1.68.81; 1.1.68.82: a name with dots is a constructor with its path |
| `word or path` | 233 | A word where a pattern stands: a local it binds, or a constructor written with dots. | 1.1.68.82 |
| `pattern of row` | 240 | A row where a pattern stands: cut at its marks, its runs read left to right, the marks joined by their levels. | 1.1.68.81 |
| `pattern piped` | 243 | The pieces of a pattern row joined; a pipe joins no pattern. | 1.1.68.81 |
| `Joins` | 248 | The pieces of a pattern row read so far, the last first, and the words bound by them. | 1.1.68.81 |
| `pattern pieces` | 250 | The pieces of a pattern row, read left to right. | 1.1.68.81 |
| `pattern piece` | 253 | One piece: a run read as a pattern, or a mark kept for the joining. | 1.1.68.81 |
| `place of run` | 257 | The place of a run, from its first item to its last. | 1.1.68.81 |
| `pattern run` | 264 | A run of a pattern: a constructor and the patterns in its holes, found by the readings of the scope as the head of an expression is (10 §3); else one part alone. | 1.1.68.81; 1.1.68.82: a constructor with dots (`dotted pattern`), else `scope pattern` |
| `scope pattern` | 270 | A run of a pattern read by the readings of the scope; a part no reading starts from, alone. | 1.1.68.82 |
| `dotted pattern` | 277 | A constructor written with dots and its parts: its last piece read where its path says; no reading said with its type or its module, a path of no module and no type said. | 1.1.68.82 |
| `pattern reading` | 285 | The best of the readings from the first part of a run, read as a constructor and its parts where the lookup says. | 1.1.68.82 |
| `pattern alone` | 290 | A part no reading starts from: a pattern by its kind, a name of one letter a local; a name no constructor reads from, or a part with others after it, said. | 1.1.68.81 |
| `pattern lead` | 299 | A constructor and its parts: the declarations the reading ends on that are constructors, each hole a pattern. | 1.1.68.81; 1.1.68.82: its declarations by `lookup callee` |
| `ctor pattern` | 306 | The pattern of a constructor, and an item after its parts said. | 1.1.68.81 |
| `pattern fills` | 310 | The holes of a constructor, read left to right. | 1.1.68.81 |
| `fill pattern` | 314 | A hole of a constructor: the pattern of its item; a constructor of no part written whole. | 1.1.68.81 |
| `run item at` | 320 | The item at a place of a run; one a reading gives is always there. | 1.1.68.81 |
| `head segment` | 325 | The head of a segment and its value, then the names written after it that take that value, left to right. `p`, `i`: the first part and its item; `ps`, `is`: those after it. | 1.1.68.75; 1.1.68.82: a word with dots first (`dotted segment`), else `named segment` |
| `named segment` | 330 | The head of a segment of a word without dots: the module its words name, else the readings of the scope. | 1.1.68.82 |
| `part pieces` | 335 | The pieces of a part written with dots; none for a value of N. | 1.1.68.82 |
| `dotted segment` | 341 | A name written with dots, the head of a segment: its last piece read where its path says, from the parts after it; a path of no module and no type said. | 1.1.68.82 |
| `dotted lead` | 346 | The readings from the last piece of a path, in the trie of its module or of the scope; none said by `dotted unread`. | 1.1.68.82 |
| `dotted unread` | 356 | A name written with dots from whose last piece no reading starts: no such constructor of its type, or no such name of its module. | 1.1.68.82 |
| `path of` | 364 | Where a name written with dots is read: the longest run of its first pieces that names a module (ADR-0028 rules 7 and 9; A73), the trie of that module, else of the scope; then its last piece alone, or a type and a constructor of it (FR-COMP-045 point 7; A97). | 1.1.68.82 |
| `path left` | 370 | The pieces after the module: one, a name; two, a type and its constructor; any other number, none. | 1.1.68.82 |
| `no dotted path` | 375 | The diagnostic of a name written with dots whose pieces before its last two name no module. | 1.1.68.82 |
| `lookup callee` | 382 | The declarations a reading ends on, of the kinds asked: by the tiers of the scope; after a type written with a dot, the constructors of that type. | 1.1.68.82 |
| `scope segment` | 386 | The head of a segment read in the trie of the scope; with no reading, the words of a module of the program the section does not see (`unseen segment`). | 1.1.68.75; 1.1.68.78: a module not seen (A90) |
| `scope lead` | 391 | The best reading of the scope as the head, read with its operands. | 1.1.68.78; 1.1.68.82: the lookup of the scope |
| `unseen segment` | 397 | Where no name of the scope reads, words that name a module of the program the section does not see: its names written with its word (FR-COMP-012 point 3); only there (ADR-0031 rule 1, A90). | 1.1.68.78 |
| `Reach` | 404 | Which modules a word in front of a name may name: those the section sees, or every module of the program. | 1.1.68.78 |
| `Owned` | 408 | The type written before a constructor with a dot, or none. | 1.1.68.82 |
| `Lookup` | 409 | Where the head of a segment is read: a trie, and the type written before a constructor with a dot, when one is. | 1.1.68.82 |
| `Path` | 413 | A name written with dots: where it is read, its last piece, and the words of the module its first pieces name. | 1.1.68.82 |
| `module named by` | 418 | The module the words at the front of a segment name, in a reach: the longest run of bare words, none a local, that names one, a module word after a module word its submodule (ADR-0028 rules 1, 3, 7), with those words. | 1.1.68.75: A83; 1.1.68.78: the reach (A90) |
| `longest module` | 422 | The words that name a module, while one more word still names one. | 1.1.68.75 |
| `longer module` | 427 | One more bare word, not a local, after the words of a module. | 1.1.68.75 |
| `module by words` | 433 | A module by its words: one the section sees (its own, an import, an alias: ADR-0028 rule 2), a submodule of the module the words before named (rule 7), or in the reach of the program any module of it. | 1.1.68.78 |
| `module segment` | 444 | After the words of a module, the reading from the part that follows them in the trie of that module: a name of the module (rule 4) or its operator after the first operand (rule 5), by the most words; nothing there is said (rule 6). | 1.1.68.75: A83 |
| `module lead` | 451 | The head read in the trie of the module; with no reading there, the diagnostic of rule 6 at the part, with the names of the module whose words are all there in another order. | 1.1.68.75; 1.1.68.77: the names in another order (ASSUMPTIONS A89); 1.1.68.82: the lookup of the module |
| `module unread` | 455 | The diagnostic of ADR-0028 rule 6: the module, that no name of it reads from what follows, and the hint given. | 1.1.68.75 |
| `read lead` | 461 | The value of the head, and the parts and items after it. | 1.1.68.75; 1.1.68.79: a reading whose last hole takes the rest; 1.1.68.82: takes a `Lookup`, not a trie |
| `rest fill` | 485 | The place where the hole that takes the rest starts, if the reading has one. | 1.1.68.79 |
| `read rest call` | 493 | A named head whose last hole takes the rest: the fills before it, then the operands from its place, each a segment, up to the end of the run or a word operator no reading takes (A93). | 1.1.68.79; 1.1.68.82: its declarations by `lookup callee` |
| `rest operands` | 498 | The call with its fixed operands and those of the rest, and the parts and items after them. | 1.1.68.79 |
| `is rest` | 501 | Whether a fill is the hole that takes the rest. | 1.1.68.79 |
| `chained` | 469 | The value of a segment as the first part of the rest, read again while a name takes it. | 1.1.68.75 |
| `taken by name` | 474 | The value taken by the name after it, and read again; a diagnostic said, the value stands. | 1.1.68.75; 1.1.68.82: the lookup of the scope |
| `read call` | 479 | A named head: a call of the declarations its reading ends on, by the tiers, with its fills read. | 1.1.68.75; 1.1.68.82: its declarations by `lookup callee` |
| `read fill` | 506 | A hole filled by one part, a value or a local; or by a name written whole. | 1.1.68.75; 1.1.68.79: the rest is read by `read rest call`, an internal error here |
| `named value` | 513 | A name written whole: with no operand, the value of its call; with operands open, the function as a value (a function, a constructor, a field). | 1.1.68.76: operands open (ASSUMPTIONS A87) |
| `whole name` | 516 | The value of a name written whole: its call with no operand, the function itself with operands open. | 1.1.68.76 |
| `first value` | 521 | The value of a part that no name reads from: a local, a value of S read by its kind, a value of N. | 1.1.68.75 |
| `local word` | 527 | The local a bare word stands for. | 1.1.68.75 |
| `part span` | 533 | The place of a part. | 1.1.68.75 |
| `part at` | 539 | The part at a place of a segment; one the reading gives is always there, so its absence is an internal error at the segment. | 1.1.68.75 |
| `parts span` | 545 | The place of the first n parts: from the start of the first to the end of the last. | 1.1.68.75 |
| `first parts` | 548 | The first n parts. | 1.1.68.75 |
| `place from` | 554 | From the start of one place to the end of another. | 1.1.68.75: named so, not after the module `span` (ADR-0028 rule 2) |
| `spans of` | 557 | The place of values, from the first to the last. | 1.1.68.75 |
| `end named` | 562 | A template as the diagnostics write it. | 1.1.68.75 |
| `sym template` | 565 | The template of a row as the diagnostics write it. | 1.1.68.75 |
| `literal` | 572 | A literal of S as a literal of N. | 1.1.68.75; 1.1.68.81: its diagnostic from `unsigned least` |
