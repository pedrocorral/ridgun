# src/main/ridgun/lib/tools/lint.ridgun: function reference

Source: `src/main/ridgun/lib/tools/lint.ridgun` (module `rule faults`, 1.1.68.44 (F5 1.1.68.45, F6 1.1.68.46, F7, A3 and D8 1.1.68.47, F3 1.1.68.55), 08 step 1f, TASK-0183). It imports `common.id`, `common.span`, `common.diag`, `common.map`, `common.graph`, `common.builtins` and `front.read.surface`. `ridgunc/main.ridgun` calls `rule faults` for `ridgunc lint --root DIR FILES`, after `driver/lints` has read each file to S with its place (ASSUMPTIONS A28).

## Why
01 §9: `aix code` does not read Ridgun, so the rules the compiler keeps for its own code are checked by the compiler; the ones that can be read in what is written are read by `ridgunc lint`, over S and the import lines, in `tools/`. Before it, S1 was `tests/runtime/run-imports.sh` (the import lines read with `awk`, folders only) and S2 the I/O ratchet of `run-ratchets.sh` (lines read with a regular expression). Both read text; the lint reads the tree the compiler reads, so a comment, a text or a name that holds a word is never taken for an import or a call. Decided against: a rule as a mode of one walk (a new rule would touch the walk; F2); the rule name inside each rule (two homes for one fact: the row has it).

A rule is a row of `rule table`: its name (01) and a function from the files to its findings. A finding is `Broken`: a place that breaks the rule. The rows today: S1 (the line of the folders: each import names a folder its own may import; a file of the library in no folder), S1 (the cycles of modules: the strongly connected components of the graph of imports, by `common/graph`), S2 (what acts on the world outside driver/: a call of a built-in of the system or network rows, or `echo`), F5 (1.1.68.45: a name of a signature whose first word is `finish`, whose last word is `step`, `cont`, `more` or `after`, or whose last word is one digit; ASSUMPTIONS A29), F6 (1.1.68.46: a hole of a signature that no clause reads; ASSUMPTIONS A30), F7 (1.1.68.47: a function that matches three kinds of a tree or more, not all, and calls none of its walk; A31), A3 (1.1.68.47: a call of the function itself with a list made longer at its end; A32), D8 (1.1.68.47: a text longer than 200 characters outside a table; A33), F3 (1.1.68.55: a file of level 1 that imports a file of another level; A34, FINDINGS E76). What a rule reads of a node is its shape (`shape of`, the one match over the kinds of S), and the functions of a file are read once as each signature with its clauses (`functions of`). The folders are data (`folder line`, `folders`): a folder imports common/ and the folders to its left; tools/ reads common/, front/read and front/meaning; only driver/ acts.

L7 (1.1.68.175): a function of the library that no program among the files reaches. Law 7 of STONE says that what nothing reaches is deleted; until then nothing asked, and forty functions had stayed after the trees they served went (FINDINGS E729). It is a walk of the calls from the programs (`closure from` of common/graph), so two functions that call only one another are found; a count of the calls of each name, the shorter way, does not see them. A call is found by the longest name its words begin with, as the resolver would take it. The rule errs to one side: where what is written does not show a call (a name that starts with a hole, a mark), the function is held as reached. Not read: a type no function names, and what only a unit test calls is found, for a test is not a program (its helper belongs in the test). Not chosen: to ask the program lowered, which knows each call exactly: it holds only what `main` reaches, and the functions left out would have to be told by a second list.

K2, K3, K5 and K9 are the rules of 09 §9 on how functions are composed; before them only a reader asked. They read the calls of a function by the names its file sees: its own and those of the files it imports. K3 and K5 read one graph and are two rules, as each says another thing of it. The knots of K5, and who may call each function that opens an outcome (K9), are facts of the design, so the lint is given them (`--design`) and holds no list; decided against: a mark in the source beside each knot (a second home for what the tree of the stage says), and a file of knots in the repository (it is false from the first tree that changes). K9 takes the names of the parts of an outcome from its declaration; the constructor alone would not see `sayings` read by its name, which is how all but common/compose open one today (FINDINGS E990). All three take a local with the name of a function or of a part for it: they may say too much, never too little, and another name for the local is the repair.

## Measured
`tests/runtime/run-lint.sh` (TS-COMP-060), 1.1.68.44: n lines of items, each with a call that acts, through `ridgunc lint` (lexer, layout, parser, lint): 10 000 lines in 929 ms and 79 128 KB, 20 000 in 2 017 ms and 144 668 KB. The compiler (69 files of the library and `ridgunc/main.ridgun`, 43 229 lines) in 10.7 s; reading the same files to S one by one (`ridgunc dump --stage 2`, 70 runs) takes 11.8 s, so the rules cost little beside the reading.

| Function | Line | What it does | Cost and notes |
|---|---|---|---|
| `Finding` | 25 | What a rule finds: a place that breaks it. | |
| `Folder` | 29 | A folder of the line (02): its words, the folders it may import (itself among them), and whether its code may act on the world (01 S2). | |
| `Paths` | 33 | A tree of paths by their words: the number at the end of a path, and the paths below each word (01 D7: a key of several parts is a nested map). | |
| `Modules` | 37 | The files that are modules of the library: each path by its number, the words of each number, how many. | |
| `Shape` | 42 | What a node of S is, as far as the rules read it: a row, a word, a mark, a group, a list, a match, a text, a raw text, a number, a tuple, a name (a constructor or a type), or anything else. One function names every kind of S (`shape of`, 03 §9); each rule reads the shape. | |
| `Function` | 46 | A function of a file: the place of its signature, its slots, and its clauses (head, body) in order. | |
| `Taken` | 49 | The clauses at the level of the file after a signature, and the items after them. | |
| `Kinds` | 52 | The kinds of the trees among the files read: the tree of each kind, and how many each tree has. | |
| `Declared` | 60 | What the design declares and the rules read, so that no list of it is kept in the code: the words of a folder of the library, and those of the name of a function.   IsKnot   the function is a knot (09 §3): one of the joins of a stage that the functions below it may call again   MayOpen  the function may call one of those that open an outcome (09 §7), named first; with no name of its own, every            function of the folder   NotRead  a line that declares neither | 1.1.68.165 |
| `rule faults` | 63 | What breaks the rules in the files: rule after rule, each finding with the name of its rule. | |
| `rule table` | 67 | The rules, by the names 01 gives them; `L7` is law 7 of STONE, and those of `K` are of 09 §9. | |
| `run rules` | 70 | The walk over the rows of the rules: each finding with the name of its rule, the rules in order. | |
| `as diags` | 74 | The findings of one rule as diagnostics, in front. | |
| `as diag` | 78 | A finding as a diagnostic: `breaks at` the rule, or `ice` of the lint for a fault of the lint itself. | |
| `folders` | 89 | The folders, left to right: each imports common/ and the folders to its left, and only driver/ acts on the world. back/runtime holds the data of the runtime: the table of its entries, which layout reads for every call of an entry (07, 14 §5), and what back/gen links; so it stands before back/lir (2026-12-18). tools/ reads common/, front/read and front/meaning, and acts on nothing. The folders a folder may import are kept right first, as the line puts them in front. | |
| `folder line` | 92 | The folders of the line, left to right, and whether each may act on the world. | |
| `line of` | 95 | The rows of the folders of the line: each may import itself and every folder to its left. | |
| `folder of` | 102 | The folder that holds a path: the longest folder its words begin with. | |
| `longer than` | 108 | True when a folder has more words than the best found so far. | |
| `words begin` | 112 | True when the words of a path begin with the words given. | |
| `same words` | 117 | True when two paths have the same words. | |
| `words among` | 120 | True when a path is one of those given. | |
| `imports of` | 125 | The imports of the items of a file: the place of each and the words of its path. | |
| `whole file` | 137 | The place of a whole file, for what is said of the file and not of a line. | |
| `folders kept` | 144 | An import whose first words name no folder is not of the library: S1 says nothing of it. A file of the library that stands in no folder of the line breaks it. | |
| `files kept` | 147 | `file kept` over each file. | |
| `file kept` | 151 | One file: nothing outside the library; S1 at the file when no folder holds it; else `imports kept` over its imports. | |
| `imports kept` | 157 | `import kept` over each import of a file. | |
| `import kept` | 161 | One import: nothing when its first words name no folder or name one the file's folder may import; else S1 at the import, naming the folders the file may import. | |
| `folder names` | 167 | The folders given, as text, in the order of the line. | |
| `no cycle` | 176 | The modules are the files of the library; an import names one by the words of its path. The strongly connected components of the graph of imports (common/graph): a component of two or more modules is a cycle, said once, at an import of its first module that stays in it. | |
| `paths put` | 184 | The tree of paths with the number put at the end of a path. | |
| `paths below` | 189 | The paths below a word; none yet when no path put went through it. | |
| `paths find` | 194 | The number at the end of a path; none for a path not put. | |
| `modules of` | 200 | The modules of the library numbered in order, files outside the library apart. | |
| `edges of` | 208 | The imports of each module that name a module, by its number (the numbers of `modules of`). | |
| `named imports` | 213 | The imports of a file that name a module, by its number, in order. | |
| `imports at` | 220 | The imports of a module by its number; a number that names no module imports nothing. | |
| `targets` | 225 | The numbers an import list names, in order. | |
| `cycles of` | 229 | `cycle of` over each component. | |
| `cycle of` | 235 | The modules of a component by their numbers, the first first; one module that imports itself is a cycle too: its import stays in it. | |
| `sorted cycle` | 238 | One component, its modules by number: S1 at an import of its first module that stays in it, or nothing when none stays (one module that does not import itself). | |
| `member set` | 246 | The numbers given as a set. | |
| `staying` | 250 | The place of the first import that names a member of the set; none. | |
| `module names` | 256 | The modules given by number, as dotted paths. | |
| `world kept` | 269 | No file of a folder that may not act calls a built-in of the system or network rows of the registry (common/builtins) or writes a statement that acts (`world statements`). A call starts a row or follows a mark in it (`x -> read file`); its first words, joined as a name is joined (`read file` is `read_file`), name the built-in. A word inside a longer name (`x86 blob echo`) starts no call. | |
| `world names` | 272 | The names that act on the world: the built-in functions of the system and network rows, and the statements of `world statements`. | |
| `fn names` | 277 | The names of the rows called by the words of their names, as a set; a row written by its pieces is an operator, which this rule does not read. | |
| `names set` | 285 | The texts given as a set. | |
| `files acting` | 289 | `file acting` over each file of the library. | |
| `file acting` | 295 | A file in no folder is said by S1; a folder that acts is let act. | |
| `bodies acting` | 301 | `row acting` over every node of each body, by `fold tree`. | |
| `item bodies` | 306 | The bodies of the clauses of the items of a file, those inside a signature among them. | |
| `row acting` | 317 | S2 at each call of a node that acts. | |
| `calls acting` | 320 | S2 at each call whose words name a built-in that acts. | |
| `called name` | 327 | The first of the names given that a call's words begin with, as written (words apart). | |
| `joined name` | 335 | A word joined to a name as the names of built-ins are written (`read_file`). | |
| `shape of` | 340 | The shape of a node: names every kind of S (03 §9). | |
| `literal shape` | 368 | A raw text is its own shape; any other literal is none the rules read. | |
| `row of` | 375 | The items of a row; none for a node that is not a row. | |
| `row items` | 378 | Each item of a row as a word, a mark or anything else. | |
| `row calls` | 395 | The calls of a row: each run of words that starts the row or follows a mark or an operator written as a word (1.1.68.175: a call after `and`, `or`, `not` was no call for S2 and F7), with the place of its first word. `open`: a call may start at the item in hand; `hand`: the call in hand, its words last first. | |
| `word joined` | 414 | A word where a call may start starts one, and the call in hand ends; any other word joins the call in hand. | |
| `word ends` | 418 | The call in hand ends where a word starts a new one. | |
| `word kept` | 424 | A word joins the call in hand; with no call in hand it starts none (it is inside a longer name or an argument). | |
| `call ended` | 428 | The call in hand, its words in order, put in front of the calls found. | |
| `general parts` | 435 | The files of level 1 (09 §1 and §2): the parts that know nothing of Ridgun. | |
| `levels kept` | 440 | A file of level 1 imports no file of another level (01 F3: the imports between the levels). A file outside the library, or of another level, is not read. | |
| `files leveled` | 443 | `file leveled` over each file. | |
| `file leveled` | 447 | The imports of a file of level 1 read; any other file is not. | |
| `imports leveled` | 453 | F3 at each import of a file that is not of level 1. | |
| `first words refused` | 464 | No name of a signature whose first word is `finish`, whose last word is `step`, `cont`, `more` or `after`, or whose last word is one digit (`x 2`, a twin numbered; `fnv1a 32` names a width): such a word says where the function stands in a sequence, not what it gives (01 F5). | |
| `last words refused` | 467 | The last words F5 refuses: `step`, `cont`, `more`, `after`. | |
| `names said` | 470 | F5 over the signatures of every file given, in the library or not. | |
| `files named` | 473 | `items named` over the items of each file. | |
| `items named` | 477 | `name said` at each signature of a file. | |
| `name said` | 488 | F5 at a signature whose name begins with a refused first word or ends with a refused last word or one digit. | |
| `refused first` | 496 | True when a word of a name is a refused first word. | |
| `refused last` | 500 | The last word of a name when F5 refuses it: a refused last word, or a number from 0 to 9. | |
| `last word` | 508 | The last of the words of a name. | |
| `name refused` | 512 | The words of an F5 finding: the name, and the word that says no thing. | |
| `functions of` | 520 | Each signature of a file with its clauses, head and body, in order: those the layout nests in it, then those at the level of the file up to the next item that is not a clause (a clause at the level of the file belongs to the signature before it, 03 §4). | |
| `nested clauses` | 533 | The clauses the layout nests in a signature, head and body, in order. | |
| `clauses taken` | 545 | The clauses at the level of the file from the item in hand, and the items after them. | |
| `head items` | 557 | The items of the head of a clause: the items of its row, or the one atom it is. | |
| `words named` | 563 | The words a body names, anywhere in it (`fold tree`). | |
| `word named` | 566 | The set of words with the word a node is put in. | |
| `values read` | 577 | A hole of a signature that no clause reads (01 F6): in every clause the pattern in its place is a word the body never names (`_` among them). A pattern that is not one word (a constructor, a number, a list) reads the value by matching it. A clause whose head does not line up with the slots of the signature reads every place: the lint cannot say which. | |
| `files reading` | 580 | `functions reading` over the functions of each file. | |
| `functions reading` | 584 | `holes reading` over the slots of each function, its clauses read once. | |
| `heads of` | 590 | Each clause as the places of its head (none when the head does not line up with the slots) and the words its body names. | |
| `lined` | 594 | The places of a head when there are as many as slots; none when the head does not line up. | |
| `holes reading` | 600 | The slots of a signature with the place k of each and the number h of each hole. | |
| `hole read` | 607 | F6 at a hole every clause leaves; nothing for a function with no clause. | |
| `every clause leaves` | 613 | True when every clause leaves the place k unread. | |
| `clause leaves` | 618 | True when the pattern in place k is one word the body never names. | |
| `word left` | 624 | True for a word the body never names. | |
| `word of` | 629 | The word a node is; none for any other shape. | |
| `place at` | 643 | The place k of a head; none past its end. | |
| `tree walks` | 652 | The trees of the compiler and the names of their walk, joined as names are joined (03 §9). | |
| `trees walked` | 659 | A function that matches three or more kinds of a tree and not all of them treats the cases it writes and leaves the rest to the walk, so it calls the walk (01 F7); one that matches every kind is a walk of its own kind (`kids`, `shape of`). The kinds of a tree are read from its declaration among the files given; a match is a constructor in the head of a clause or of an option. | |
| `WalkFact` | 668 | What the walks of a tree are read from, for one function: the key of its name, how many kinds of the tree its heads match, its calls. | |
| `walkers of` | 674 | The walks of tree t: the names of its table; every function that matches all its kinds, a walk of its own kind; and every function that matches none of them and calls a walk, the walk handed on (stage 4 reads an expression by `read expr`, which hands it to `read form`, the walk of S), each round adding those until a round adds none. | |
| `handed on` | 680 | The walks of a tree with those that call one of them and match none of its kinds, until none is new. | |
| `walk added` | 686 | The set of the walks with one more, when it is one. | |
| `function key` | 691 | The words of the name of a function before its first hole, joined as a call's words are. | |
| `matches in` | 697 | How many kinds of each tree the heads of the clauses and options of a function name. | |
| `tree names` | 700 | The names of the trees that have a walk, as a set. | |
| `tree kinds` | 704 | The kinds of every tree of the set declared in the files given, counted. | |
| `declared kinds` | 708 | The constructors of each type declared with a name of the set, each with its tree. | |
| `variants of` | 719 | Each variant of a declaration put with its tree, and counted. | |
| `count at` | 726 | A count by name; none counted yet is 0. | |
| `functions walking` | 731 | F7 at each function: the kinds it matches, by tree, and the calls of its bodies. | |
| `pattern names` | 736 | The constructors named in the heads of the clauses and of the options of their bodies. | |
| `name in` | 740 | The constructor a head names, put in front of the names found. | |
| `option names` | 745 | The constructors the heads of the options of a body name. | |
| `arm heads` | 748 | `name in` over the head of each option. | |
| `tree counts` | 753 | How many kinds of each tree the names give, each name once. | |
| `counted` | 759 | One more for the tree of a name; nothing for a name of no tree. | |
| `calls of` | 764 | The calls of the bodies, each as its words. | |
| `row words` | 768 | The calls of a row, each as its words. | |
| `call words` | 771 | The words of each call found, put in front. | |
| `trees of` | 775 | F7 at each tree with a walk: three kinds or more matched, fewer than all, and no call of its walk. | |
| `any call named` | 783 | True when a call begins with one of the names given. | |
| `constructor of` | 788 | The name a node is; none for any other shape. | |
| `arms of` | 803 | The options of a match; none for any other shape. | |
| `lists forwards` | 824 | No function calls itself with a list made longer at its end, `x :: [y]` (01 A3): a list is built by putting in front and reversing once, whether or not the list the call is given is its own to make longer in place (ASSUMPTIONS A32). A call of the function itself is a call whose words begin with the words its name begins with (a name that starts with a hole is not read); the list made longer is an argument of that row, a group whose row ends with `::` and a list. | |
| `files appending` | 827 | `functions appending` over the functions of each file. | |
| `functions appending` | 831 | A3 over the clauses of each function, with its own name. | |
| `lead words` | 836 | The words a name begins with, up to its first hole or mark. | |
| `own name` | 845 | The name of a function joined as names are joined, as a set; none for a name that starts with a hole. | |
| `joined words` | 849 | The words of a name joined as names are joined. | |
| `clauses appending` | 853 | A3 at every node of each body, by `fold tree`. | |
| `appending at` | 857 | A3 at a row that calls the function itself with an argument made longer at its end. | |
| `calls itself` | 863 | True when a call of the row begins with the name of the function. | |
| `any appended` | 867 | True when a group of the row is made longer at its end. | |
| `appended` | 871 | True for a group whose row ends with `::` and a list. | |
| `ends appending` | 876 | True when a row, read from its end, is a list after `::`. | |
| `is colons` | 880 | True for the mark whose role is `::` (the roles of `front/read/cursor`). | |
| `paren of` | 885 | The group a node is; none for any other shape. | |
| `mark of` | 900 | The mark a node is; none for any other shape. | |
| `all reached` | 922 | The functions of the library a program reaches are those its own functions call, those these call, and so on (`closure from`). A program is a file outside the root; with none among the files given the library is read alone, and what its users call is not known: nothing is said. Two kinds are held as reached, with what they call, since what is written does not show their calls: a function whose name starts with a hole or a mark, and the walks of the trees (`tree walks`), which each tree has, called or not (03 §9). So functions that call only one another are found too. | 1.1.68.175 |
| `files functions` | 930 | The functions of some files, in order. | 1.1.68.175 |
| `unreached` | 933 | The functions of the library whose name is not among those reached, each a finding at its signature.  | 1.1.68.175 |
| `reached names` | 937 | The names of the functions of the library that are reached, joined as names are joined. | 1.1.68.175 |
| `functions named` | 945 | The table of the names of some functions. | 1.1.68.165 |
| `name told` | 950 | The table of the names: each with its functions, and each beginning of one that is no name with none, so a search word by word ends at the first word no name goes on with. | 1.1.68.176 |
| `beginnings told` | 953 | The beginnings of a name put into the table, each with no function when it is no name itself. | 1.1.68.176 |
| `names called` | 961 | The functions of the table that the bodies of some functions name. | 1.1.68.175 |
| `parts untold` | 966 | The nodes under a node that are read alone: of a row those that are no word, since its words are read as they stand beside one another (`runs of`). | 1.1.68.176 |
| `items written` | 974 | The items of a row as they stand in the source. An agent form in it is read as the word `agent` and the words after it, which may be a name that starts with that word, as only the names of the file tell (front/meaning/agents): its words stand in the row again. | 1.1.68.176 |
| `form written` | 980 | An agent form as the words it was written with; any other node as it is. | 1.1.68.176 |
| `names at` | 985 | The functions of the table that one node calls, put in front of those found.  | 1.1.68.175 |
| `runs of` | 991 | The words that stand beside one another in a node: a word alone, a function given as a value, or each run of words of a row. An operator written as a word is one of them, since a name may hold it (`line and column`). | 1.1.68.175 |
| `word runs` | 996 | The runs of words of a row, each up to the first node that may be in no name. | 1.1.68.176 |
| `name word` | 1004 | What a node may be in a name: a word, or a whole number (`fnv1a 32`). The module a name is said by is no part of it (`dump.file placed`). | 1.1.68.176 |
| `word past module` | 1010 | A word without the module it is said by: `file` of `dump.file`. | 1.1.68.176 |
| `names along` | 1018 | The names written along a run. An argument may be a call with no parentheses (`printer of stage stage dumps`), so a name may start at any word that is in no name before it. A local with the name of a function is taken for it: this rule says a function is reached too often, never too seldom. | 1.1.68.176 |
| `longest name` | 1026 | The longest name of the table that some words begin with, and the words after it: `key map at most m k` calls `key map at most`, not `key map at`. | 1.1.68.175 |
| `text bound` | 1039 | The longest text a clause may hold outside a table (01 D8): a longer one is a program written in a string. A table is a clause whose body is one list. | |
| `no source` | 1042 | D8 over the functions of every file given. | |
| `files texting` | 1045 | `functions texting` over the functions of each file. | |
| `functions texting` | 1049 | D8 over the clauses of each function. | |
| `clauses texting` | 1053 | D8 at every node of each body that is not a table. | |
| `one list` | 1059 | True for a row that is one list: the body of a table. | |
| `long text` | 1063 | D8 at a text longer than the bound. | |
| `text length` | 1070 | The characters of a text, its code apart; 0 for a node that is no text. | |
| `pieces length` | 1084 | The characters of the pieces of a text, the code apart. | |
| `Work` | 1095 | What a function of a `compose.ridgun` holds that no join does (09 §5): an operator that computes, a condition, a number or a text, an option for what is not named; or it calls no function of its stage, and so joins nothing. `True` and `False` handed on are K10's, a function that calls itself is K5's, and a lambda is read as the rest of the body is: it holds calls or it holds one of these. | 1.1.68.165 |
| `WorkTables` | 1099 | What the rule reads a body by: the names of the functions of the files, and the operator of each mark that is one. | 1.1.68.165 |
| `joins kept` | 1106 | The functions of the file of the joins of each stage that do more than join, each with all that was found in it. What the rule does not hold: a local with the name of a function of the stage is taken for a call of it, so it says too seldom that a function joins nothing; and where several values are matched at once, an option that names a constructor of one and takes any value of another passes, as what is written does not tell which are left. | 1.1.68.165 |
| `stage joined` | 1113 | The folder whose joins a file holds, its words last first: that of a `compose.ridgun`, but common/, which is no stage and holds the shapes themselves. | 1.1.68.165 |
| `joins named` | 1121 | The name of the file that holds the joins of a stage. | 1.1.68.165 |
| `folder above` | 1125 | The folder a file stands in. | 1.1.68.165 |
| `stage names` | 1129 | The names of the functions of a folder, its words last first. | 1.1.68.165 |
| `stands in` | 1133 | Whether a file of these words lies in the folder. | 1.1.68.165 |
| `joins judged` | 1138 | Each function of a file of joins that computes (09 K2). | 1.1.68.165 |
| `join judged` | 1142 | One finding for a function, with all it computes; none when it only joins. | 1.1.68.165 |
| `work text` | 1147 | What a function computes, as the finding says it. | 1.1.68.165 |
| `works of` | 1155 | All that a function holds and no join does, each once, in the order it is met. | 1.1.68.165 |
| `work met` | 1162 | What was met with one more when it holds, each once. | 1.1.68.165 |
| `patterns matched` | 1168 | What stands in the places of the holes of a signature; for a head that does not line up with it (a condition written in the head), every item but the words of names. | 1.1.68.165 |
| `is hole` | 1174 | Whether a slot of a template takes a value. | 1.1.68.165 |
| `rest among` | 1183 | True when one of several heads takes whatever the others do not name: each of its patterns is a word (`_` and `otherwise` among them). The head of the only clause, or option, names the parts of a value and leaves nothing out. | 1.1.68.165 |
| `any value` | 1187 | Whether a pattern takes every value: names and tuples of names. | 1.1.68.165 |
| `works at` | 1204 | What a node itself holds that no join does. A list of options is met here only when no value stands before it (`parts worked`): its heads are conditions. | 1.1.68.165 |
| `operator met` | 1220 | Every operator computes but the pipe, which joins, and those on lists, which put lists together. | 1.1.68.165 |
| `mark operators` | 1228 | The operators written with a mark, each under the number of its mark. | 1.1.68.165 |
| `parts worked` | 1233 | The nodes under a node that are read: of a list of options the heads and the results, of a row its items but the words of names, with the options on a value opened. | 1.1.68.165 |
| `opened options` | 1240 | What stands before a choice and the parts of its options. | 1.1.68.165 |
| `option parts` | 1245 | The head of an option and its result. The `or` between two patterns is no operator: each pattern is named. | 1.1.68.165 |
| `options apart` | 1251 | The items of a row and the lists of options that stand after a pipe in it, which match its value. | 1.1.68.165 |
| `piped mark` | 1258 | Whether an item is the mark of a pipe. | 1.1.68.165 |
| `options first` | 1262 | The options an item list begins with; none when it begins with another thing. | 1.1.68.165 |
| `items unnamed` | 1268 | The items of a row but the words of the names called in it: in a name, a word is no operator (`line and column`) and a number no value (`fnv1a 32`). `acc`: the items read, last first. | 1.1.68.165 |
| `words leading` | 1277 | The words some items begin with, as a name would have them. | 1.1.68.165 |
| `names seen` | 1288 | The names a file can call: those of the functions of the files it imports and of its own. The two rules read the calls of a function by it (`names called`). A local with the name of a function is taken for a call of it, so they may say a call that is none, never miss one; another name for the local says what is meant. | 1.1.68.165 |
| `imported paths` | 1294 | The paths a file imports. | 1.1.68.165 |
| `function told` | 1298 | The name of a function as a finding says it. | 1.1.68.165 |
| `calls kept` | 1302 | K3: a call goes down. A function of a file of leaves that calls a function of the joins of its stage. | 1.1.68.165 |
| `joins beside` | 1307 | The path of the file of the joins of the stage a file of leaves stands in; none for the joins themselves, for common/, which is no stage, and for a file outside the library. | 1.1.68.165 |
| `calls upward` | 1315 | Each call a leaf makes to a join of its stage (09 K3). | 1.1.68.165 |
| `functions called` | 1324 | The functions of a table that a function calls, each once: `named` holds the names its file sees. | 1.1.68.165 |
| `rings kept` | 1329 | K5: the calls of the joins of a stage are a tree but for the knots: with the calls to the knots taken away, no function of the file comes back to itself. A ring is said once, with all its functions, at the first. | 1.1.68.165 |
| `knot keys` | 1333 | The names of the knots of a stage, each joined as a function's is. | 1.1.68.165 |
| `knot key` | 1337 | The name of a knot when it is of this folder. | 1.1.68.165 |
| `words said` | 1345 | The words of a name joined as those of a function are (`function key`). | 1.1.68.165 |
| `read design` | 1350 | What the design declares, as the lines of a text say it, one a line: `knot`, the folder of the stage, the words of the name; `opens`, the function that opens (its words joined by `_`), the folder, and the words of a name or none. An empty line says nothing. | 1.1.68.165 |
| `declared line` | 1354 | A line of what the design declares, read; one of another form is kept as not read. | 1.1.68.165 |
| `line forms` | 1360 | The forms of a line of the design: its first word, and what the words after it declare; nothing when they are not of that form. | 1.1.68.165 |
| `read knot` | 1364 | A knot: the folder of its stage and the words of its name. | 1.1.68.165 |
| `read opener` | 1369 | What may open an outcome, and where: a function, its folder and, when it is one place of it alone, the name of that. | 1.1.68.165 |
| `lines unread` | 1374 | The lines that declare nothing: a rule given one of them would ask too much or too little with no word. | 1.1.68.165 |
| `line unread` | 1378 | The text of a line that was not read. | 1.1.68.165 |
| `rings judged` | 1384 | Each ring among the joins that goes through no knot of the design (09 K5). | 1.1.68.165 |
| `function place` | 1392 | Where a function begins in its file, which tells the functions of one file apart. | 1.1.68.165 |
| `comes back` | 1396 | True for a component that is a ring: of several functions, or of one that calls itself. | 1.1.68.165 |
| `ring told` | 1400 | One finding for a ring, at its first function in the file. | 1.1.68.165 |
| `outcome type` | 1409 | The type that carries what was said beside a value, and the path of the file that declares it. That file holds every function that builds one or takes one apart (09 §7). | 1.1.68.165 |
| `outcome home` | 1413 | The one file that builds outcomes and takes them apart. | 1.1.68.165 |
| `outcome openers` | 1418 | The functions that open one: one gives the value and what was said, apart, the other the value alone when nothing was said. Who may call each is said by the design. | 1.1.68.165 |
| `outcomes kept` | 1425 | A function of any other file that names the constructor of the type, in a pattern or to build one, or that reads a part of it by its name: read alone, the value goes on and what was said is lost with no word. The names of the parts are those of the declaration. A longer name that begins with one is that name (`value equations`); a local with the name of a part is taken for a reading of it. | 1.1.68.165 |
| `outcome parts` | 1433 | The parts of the type by their names, each as a function that reads it. | 1.1.68.165 |
| `part read` | 1445 | The function that reads a field; a variant has none. | 1.1.68.165 |
| `outcomes opened` | 1450 | Each function of a file that takes an outcome apart or builds one (09 K9). | 1.1.68.165 |
| `opener called` | 1458 | The calls of a function that opens an outcome, by one the design does not say may call it. | 1.1.68.165 |
| `may open` | 1462 | Whether the design lets the function f of this file call the opener g. | 1.1.68.165 |
| `may open one` | 1466 | Whether one line of the design lets it. | 1.1.68.165 |
| `outcome opened` | 1472 | One finding for a function, with all the ways it opens an outcome. | 1.1.68.165 |
| `outcome named` | 1477 | The constructor of the type, when a head or a body of the function names it. | 1.1.68.165 |
| `outcome under` | 1483 | Whether the constructor of an outcome is written in an expression. | 1.1.68.165 |
