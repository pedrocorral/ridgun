# src/main/ridgun/lib/tools/lint.ridgun: function reference

Source: `src/main/ridgun/lib/tools/lint.ridgun` (module `lint`, 1.1.68.44 (F5 1.1.68.45, F6 1.1.68.46, F7, A3 and D8 1.1.68.47, F3 1.1.68.55), 08 step 1f, TASK-0183). It imports `common.id`, `common.span`, `common.diag`, `common.map`, `common.graph`, `common.builtins` and `front.read.surface`. `ridgunc/main.ridgun` calls `lint` for `ridgunc lint --root DIR FILES`, after `driver/lints` has read each file to S with its place (ASSUMPTIONS A28).

## Why
01 §9: `aix code` does not read Ridgun, so the rules the compiler keeps for its own code are checked by the compiler; the ones that can be read in what is written are read by `ridgunc lint`, over S and the import lines, in `tools/`. Before it, S1 was `tests/runtime/run-imports.sh` (the import lines read with `awk`, folders only) and S2 the I/O ratchet of `run-ratchets.sh` (lines read with a regular expression). Both read text; the lint reads the tree the compiler reads, so a comment, a text or a name that holds a word is never taken for an import or a call. Decided against: a rule as a mode of one walk (a new rule would touch the walk; F2); the rule name inside each rule (two homes for one fact: the row has it).

A rule is a row of `lint rules`: its name (01) and a function from the files to its findings. A finding is `Broken` (a place that breaks the rule) or `Lost` (a fault of the lint itself, said as an internal error, never as a finding). The rows today: S1 (the line of the folders: each import names a folder its own may import; a file of the library in no folder), S1 (the cycles of modules: the strongly connected components of the graph of imports, by `common/graph`), S2 (what acts on the world outside driver/: a call of a built-in of the system or network rows, or `echo`), F5 (1.1.68.45: a name of a signature whose first word is `finish`, whose last word is `step`, `cont`, `more` or `after`, or whose last word is one digit; ASSUMPTIONS A29), F6 (1.1.68.46: a hole of a signature that no clause reads; ASSUMPTIONS A30), F7 (1.1.68.47: a function that matches three kinds of a tree or more, not all, and calls none of its walk; A31), A3 (1.1.68.47: a call of the function itself with a list made longer at its end; A32), D8 (1.1.68.47: a text longer than 200 characters outside a table; A33), F3 (1.1.68.55: a file of level 1 that imports a file of another level; A34, FINDINGS E76). What a rule reads of a node is its shape (`shape of`, the one match over the kinds of S), and the functions of a file are read once as each signature with its clauses (`functions of`). The folders are data (`folder line`, `folders`): a folder imports common/ and the folders to its left; tools/ reads common/, front/read and front/meaning; only driver/ acts.

## Measured
`tests/runtime/run-lint.sh` (TS-COMP-060), 1.1.68.44: n lines of items, each with a call that acts, through `ridgunc lint` (lexer, layout, parser, lint): 10 000 lines in 929 ms and 79 128 KB, 20 000 in 2 017 ms and 144 668 KB. The compiler (69 files of the library and `ridgunc/main.ridgun`, 43 229 lines) in 10.7 s; reading the same files to S one by one (`ridgunc dump --stage 2`, 70 runs) takes 11.8 s, so the rules cost little beside the reading.

| Function | Line | What it does | Cost and notes |
|---|---|---|---|
| `Finding` | 23 | What a rule finds: a place that breaks it, or a fault of the lint itself (an internal error). | |
| `Folder` | 27 | A folder of the line (02): its words, the folders it may import (itself among them), and whether its code may act on the world (01 S2). | |
| `Paths` | 31 | A tree of paths by their words: the number at the end of a path, and the paths below each word (01 D7: a key of several parts is a nested map). | |
| `Modules` | 35 | The files that are modules of the library: each path by its number, the words of each number, how many. | |
| `Shape` | 40 | What a node of S is, as far as the rules read it: a row, a word, a mark, a group, a list, a match, a text, a raw text, a name (a constructor or a type), or anything else. One function names every kind of S (`shape of`, 03 §9); each rule reads the shape. | |
| `Function` | 44 | A function of a file: the place of its signature, its slots, and its clauses (head, body) in order. | |
| `Taken` | 47 | The clauses at the level of the file after a signature, and the items after them. | |
| `Kinds` | 50 | The kinds of the trees among the files read: the tree of each kind, and how many each tree has. | |
| `NameWord` | 53 | A part of the name of a signature: a word, or a whole number. | |
| `lint` | 56 | What breaks the rules in the files: rule after rule, each finding with the name of its rule. | |
| `lint rules` | 60 | The rules, by the names 01 gives them. | |
| `run rules` | 63 | The walk over the rows of the rules: each finding with the name of its rule, the rules in order. | |
| `as diags` | 67 | The findings of one rule as diagnostics, in front. | |
| `as diag` | 71 | A finding as a diagnostic: `breaks at` the rule, or `ice` of the lint for a fault of the lint itself. | |
| `folders` | 82 | The folders, left to right: each imports common/ and the folders to its left, and only driver/ acts on the world. back/runtime holds the generated data that back/gen links, so it stands before it. tools/ reads common/, front/read and front/meaning, and acts on nothing. The folders a folder may import are kept right first, as the line puts them in front. | |
| `folder line` | 85 | The folders of the line, left to right, and whether each may act on the world. | |
| `line of` | 88 | The rows of the folders of the line: each may import itself and every folder to its left. | |
| `folder of` | 95 | The folder that holds a path: the longest folder its words begin with. | |
| `longer than` | 101 | True when a folder has more words than the best found so far. | |
| `words begin` | 105 | True when the words of a path begin with the words given. | |
| `same words` | 110 | True when two paths have the same words. | |
| `words among` | 113 | True when a path is one of those given. | |
| `imports of` | 118 | The imports of the items of a file: the place of each and the words of its path. | |
| `whole file` | 130 | The place of a whole file, for what is said of the file and not of a line. | |
| `folders kept` | 137 | An import whose first words name no folder is not of the library: S1 says nothing of it. A file of the library that stands in no folder of the line breaks it. | |
| `files kept` | 140 | `file kept` over each file. | |
| `file kept` | 144 | One file: nothing outside the library; S1 at the file when no folder holds it; else `imports kept` over its imports. | |
| `imports kept` | 150 | `import kept` over each import of a file. | |
| `import kept` | 154 | One import: nothing when its first words name no folder or name one the file's folder may import; else S1 at the import, naming the folders the file may import. | |
| `folder names` | 160 | The folders given, as text, in the order of the line. | |
| `no cycle` | 169 | The modules are the files of the library; an import names one by the words of its path. The strongly connected components of the graph of imports (common/graph): a component of two or more modules is a cycle, said once, at an import of its first module that stays in it. | |
| `paths put` | 179 | The tree of paths with the number put at the end of a path. | |
| `paths below` | 184 | The paths below a word; none yet when no path put went through it. | |
| `paths find` | 189 | The number at the end of a path; none for a path not put. | |
| `modules of` | 195 | The modules of the library numbered in order, files outside the library apart. | |
| `edges of` | 203 | The imports of each module that name a module, by its number (the numbers of `modules of`). | |
| `named imports` | 208 | The imports of a file that name a module, by its number, in order. | |
| `imports at` | 215 | The imports of a module by its number; a number that names no module imports nothing. | |
| `targets` | 220 | The numbers an import list names, in order. | |
| `cycles of` | 224 | `cycle of` over each component. | |
| `cycle of` | 230 | The modules of a component by their numbers, the first first; one module that imports itself is a cycle too: its import stays in it. | |
| `sorted cycle` | 233 | One component, its modules by number: S1 at an import of its first module that stays in it, or nothing when none stays (one module that does not import itself). | |
| `member set` | 241 | The numbers given as a set. | |
| `staying` | 245 | The place of the first import that names a member of the set; none. | |
| `module names` | 251 | The modules given by number, as dotted paths. | |
| `world kept` | 264 | No file of a folder that may not act calls a built-in of the system or network rows of the registry (common/builtins) or writes a statement that acts (`world statements`). A call starts a row or follows a mark in it (`x -> read file`); its first words, joined as a name is joined (`read file` is `read_file`), name the built-in. A word inside a longer name (`x86 blob echo`) starts no call. | |
| `world names` | 267 | The names that act on the world: the built-in functions of the system and network rows, and the statements of `world statements`. | |
| `fn names` | 270 | The names of the built-in functions of rows, as a set; an operator of a template names none. | |
| `names set` | 275 | The texts given as a set. | |
| `files acting` | 279 | `file acting` over each file of the library. | |
| `file acting` | 285 | A file in no folder is said by S1; a folder that acts is let act. | |
| `bodies acting` | 291 | `row acting` over every node of each body, by `fold tree`. | |
| `item bodies` | 296 | The bodies of the clauses of the items of a file, those inside a signature among them. | |
| `row acting` | 307 | S2 at each call of a node that acts. | |
| `calls acting` | 310 | S2 at each call whose words name a built-in that acts. | |
| `called name` | 317 | The first of the names given that a call's words begin with, as written (words apart). | |
| `joined name` | 325 | A word joined to a name as the names of built-ins are written (`read_file`). | |
| `shape of` | 330 | The shape of a node: names every kind of S (03 §9). | |
| `literal shape` | 352 | A raw text is its own shape; any other literal is none the rules read. | |
| `row of` | 359 | The items of a row; none for a node that is not a row. | |
| `row items` | 362 | Each item of a row as a word, a mark or anything else. | |
| `row calls` | 377 | The calls of a row: each run of words that starts the row or follows a mark, with the place of its first word. `open`: a call may start at the item in hand; `hand`: the call in hand, its words last first. | |
| `word joined` | 393 | A word where a call may start starts one, and the call in hand ends; any other word joins the call in hand. | |
| `word ends` | 397 | The call in hand ends where a word starts a new one. | |
| `word kept` | 403 | A word joins the call in hand; with no call in hand it starts none (it is inside a longer name or an argument). | |
| `call ended` | 407 | The call in hand, its words in order, put in front of the calls found. | |
| `general parts` | 414 | The files of level 1 (09 §1 and §2): the parts that know nothing of Ridgun. | |
| `levels kept` | 419 | A file of level 1 imports no file of another level (01 F3: the imports between the levels). A file outside the library, or of another level, is not read. | |
| `files leveled` | 422 | `file leveled` over each file. | |
| `file leveled` | 426 | The imports of a file of level 1 read; any other file is not. | |
| `imports leveled` | 432 | F3 at each import of a file that is not of level 1. | |
| `first words refused` | 443 | No name of a signature whose first word is `finish`, whose last word is `step`, `cont`, `more` or `after`, or whose last word is one digit (`x 2`, a twin numbered; `fnv1a 32` names a width): such a word says where the function stands in a sequence, not what it gives (01 F5). | |
| `last words refused` | 446 | The last words F5 refuses: `step`, `cont`, `more`, `after`. | |
| `names said` | 449 | F5 over the signatures of every file given, in the library or not. | |
| `files named` | 452 | `items named` over the items of each file. | |
| `items named` | 456 | `name said` at each signature of a file. | |
| `name of` | 468 | The words and numbers of the name of a signature, in order; its marks and holes apart. | |
| `name said` | 475 | F5 at a signature whose name begins with a refused first word or ends with a refused last word or one digit. | |
| `refused first` | 483 | True when a word of a name is a refused first word. | |
| `refused last` | 487 | The last word of a name when F5 refuses it: a refused last word, or a number from 0 to 9. | |
| `last word` | 495 | The last of the words of a name. | |
| `name refused` | 499 | The words of an F5 finding: the name, and the word that says no thing. | |
| `name text` | 502 | A name as written, its words apart. | |
| `word text` | 506 | A word of a name as written. | |
| `functions of` | 515 | Each signature of a file with its clauses, head and body, in order: those the layout nests in it, then those at the level of the file up to the next item that is not a clause (a clause at the level of the file belongs to the signature before it, 03 §4). | |
| `nested clauses` | 528 | The clauses the layout nests in a signature, head and body, in order. | |
| `clauses taken` | 540 | The clauses at the level of the file from the item in hand, and the items after them. | |
| `head items` | 552 | The items of the head of a clause: the items of its row, or the one atom it is. | |
| `words named` | 558 | The words a body names, anywhere in it (`fold tree`). | |
| `word named` | 561 | The set of words with the word a node is put in. | |
| `values read` | 572 | A hole of a signature that no clause reads (01 F6): in every clause the pattern in its place is a word the body never names (`_` among them). A pattern that is not one word (a constructor, a number, a list) reads the value by matching it. A clause whose head does not line up with the slots of the signature reads every place: the lint cannot say which. | |
| `files reading` | 575 | `functions reading` over the functions of each file. | |
| `functions reading` | 579 | `holes reading` over the slots of each function, its clauses read once. | |
| `heads of` | 585 | Each clause as the places of its head (none when the head does not line up with the slots) and the words its body names. | |
| `lined` | 589 | The places of a head when there are as many as slots; none when the head does not line up. | |
| `holes reading` | 595 | The slots of a signature with the place k of each and the number h of each hole. | |
| `hole read` | 602 | F6 at a hole every clause leaves; nothing for a function with no clause. | |
| `every clause leaves` | 608 | True when every clause leaves the place k unread. | |
| `clause leaves` | 613 | True when the pattern in place k is one word the body never names. | |
| `word left` | 619 | True for a word the body never names. | |
| `word of` | 624 | The word a node is; none for any other shape. | |
| `place at` | 636 | The place k of a head; none past its end. | |
| `tree walks` | 645 | The trees of the compiler and the names of their walk, joined as names are joined (03 §9). | |
| `trees walked` | 652 | A function that matches three or more kinds of a tree and not all of them treats the cases it writes and leaves the rest to the walk, so it calls the walk (01 F7); one that matches every kind is a walk of its own kind (`kids`, `shape of`). The kinds of a tree are read from its declaration among the files given; a match is a constructor in the head of a clause or of an option. | |
| `tree names` | 657 | The names of the trees that have a walk, as a set. | |
| `tree kinds` | 661 | The kinds of every tree of the set declared in the files given, counted. | |
| `declared kinds` | 665 | The constructors of each type declared with a name of the set, each with its tree. | |
| `variants of` | 676 | Each variant of a declaration put with its tree, and counted. | |
| `count at` | 683 | A count by name; none counted yet is 0. | |
| `files walking` | 688 | `functions walking` over the functions of each file. | |
| `functions walking` | 692 | F7 at each function: the kinds it matches, by tree, and the calls of its bodies. | |
| `pattern names` | 699 | The constructors named in the heads of the clauses and of the options of their bodies. | |
| `name in` | 703 | The constructor a head names, put in front of the names found. | |
| `option names` | 708 | The constructors the heads of the options of a body name. | |
| `arm heads` | 711 | `name in` over the head of each option. | |
| `tree counts` | 716 | How many kinds of each tree the names give, each name once. | |
| `counted` | 722 | One more for the tree of a name; nothing for a name of no tree. | |
| `calls of` | 727 | The calls of the bodies, each as its words. | |
| `row words` | 731 | The calls of a row, each as its words. | |
| `call words` | 734 | The words of each call found, put in front. | |
| `trees of` | 738 | F7 at each tree with a walk: three kinds or more matched, fewer than all, and no call of its walk. | |
| `any call named` | 746 | True when a call begins with one of the names given. | |
| `constructor of` | 751 | The name a node is; none for any other shape. | |
| `arms of` | 764 | The options of a match; none for any other shape. | |
| `lists forwards` | 783 | No function calls itself with a list made longer at its end, `x :: [y]` (01 A3): a list is built by putting in front and reversing once, whether or not the list the call is given is its own to make longer in place (ASSUMPTIONS A32). A call of the function itself is a call whose words begin with the words its name begins with (a name that starts with a hole is not read); the list made longer is an argument of that row, a group whose row ends with `::` and a list. | |
| `files appending` | 786 | `functions appending` over the functions of each file. | |
| `functions appending` | 790 | A3 over the clauses of each function, with its own name. | |
| `lead words` | 795 | The words a name begins with, up to its first hole or mark. | |
| `own name` | 804 | The name of a function joined as names are joined, as a set; none for a name that starts with a hole. | |
| `joined words` | 808 | The words of a name joined as names are joined. | |
| `clauses appending` | 812 | A3 at every node of each body, by `fold tree`. | |
| `appending at` | 816 | A3 at a row that calls the function itself with an argument made longer at its end. | |
| `calls itself` | 822 | True when a call of the row begins with the name of the function. | |
| `any appended` | 826 | True when a group of the row is made longer at its end. | |
| `appended` | 830 | True for a group whose row ends with `::` and a list. | |
| `ends appending` | 835 | True when a row, read from its end, is a list after `::`. | |
| `is colons` | 839 | True for the mark whose role is `::` (the roles of `front/read/cursor`). | |
| `paren of` | 844 | The group a node is; none for any other shape. | |
| `mark of` | 857 | The mark a node is; none for any other shape. | |
| `text bound` | 873 | The longest text a clause may hold outside a table (01 D8): a longer one is a program written in a string. A table is a clause whose body is one list. | |
| `no source` | 876 | D8 over the functions of every file given. | |
| `files texting` | 879 | `functions texting` over the functions of each file. | |
| `functions texting` | 883 | D8 over the clauses of each function. | |
| `clauses texting` | 887 | D8 at every node of each body that is not a table. | |
| `one list` | 893 | True for a row that is one list: the body of a table. | |
| `long text` | 897 | D8 at a text longer than the bound. | |
| `text length` | 904 | The characters of a text, its code apart; 0 for a node that is no text. | |
| `pieces length` | 916 | The characters of the pieces of a text, the code apart. | |
