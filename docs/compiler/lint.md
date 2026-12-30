# src/main/ridgun/lib/tools/lint.ridgun: function reference

Source: `src/main/ridgun/lib/tools/lint.ridgun` (module `rule faults`, 1.1.68.44 (F5 1.1.68.45, F6 1.1.68.46, F7, A3 and D8 1.1.68.47, F3 1.1.68.55), 08 step 1f, TASK-0183). It imports `common.id`, `common.span`, `common.diag`, `common.map`, `common.graph`, `common.builtins` and `front.read.surface`. `ridgunc/main.ridgun` calls `rule faults` for `ridgunc lint --root DIR FILES`, after `driver/lints` has read each file to S with its place (ASSUMPTIONS A28).

## Why
01 §9: `aix code` does not read Ridgun, so the rules the compiler keeps for its own code are checked by the compiler; the ones that can be read in what is written are read by `ridgunc lint`, over S and the import lines, in `tools/`. Before it, S1 was `tests/runtime/run-imports.sh` (the import lines read with `awk`, folders only) and S2 the I/O ratchet of `run-ratchets.sh` (lines read with a regular expression). Both read text; the lint reads the tree the compiler reads, so a comment, a text or a name that holds a word is never taken for an import or a call. Decided against: a rule as a mode of one walk (a new rule would touch the walk; F2); the rule name inside each rule (two homes for one fact: the row has it).

A rule is a row of `rule table`: its name (01) and a function from the files to its findings. A finding is `Broken`: a place that breaks the rule. The rows today: S1 (the line of the folders: each import names a folder its own may import; a file of the library in no folder), S1 (the cycles of modules: the strongly connected components of the graph of imports, by `common/graph`), S2 (what acts on the world outside driver/: a call of a built-in of the system or network rows, or `echo`), F5 (1.1.68.45: a name of a signature whose first word is `finish`, whose last word is `step`, `cont`, `more` or `after`, or whose last word is one digit; ASSUMPTIONS A29), F6 (1.1.68.46: a hole of a signature that no clause reads; ASSUMPTIONS A30), F7 (1.1.68.47: a function that matches three kinds of a tree or more, not all, and calls none of its walk; A31), A3 (1.1.68.47: a call of the function itself with a list made longer at its end; A32), D8 (1.1.68.47: a text longer than 200 characters outside a table; A33), F3 (1.1.68.55: a file of level 1 that imports a file of another level; A34, FINDINGS E76). What a rule reads of a node is its shape (`shape of`, the one match over the kinds of S), and the functions of a file are read once as each signature with its clauses (`functions of`). The folders are data (`folder line`, `folders`): a folder imports common/ and the folders to its left; tools/ reads common/, front/read and front/meaning; only driver/ acts.

L7 (1.1.68.175): a function of the library that no program among the files reaches. Law 7 of STONE says that what nothing reaches is deleted; until then nothing asked, and forty functions had stayed after the trees they served went (FINDINGS E729). It is a walk of the calls from the programs (`closure from` of common/graph), so two functions that call only one another are found; a count of the calls of each name, the shorter way, does not see them. A call is found by the longest name its words begin with, as the resolver would take it. The rule errs to one side: where what is written does not show a call (a name that starts with a hole, a mark), the function is held as reached. Not read: a type no function names, and what only a unit test calls is found, for a test is not a program (its helper belongs in the test). Not chosen: to ask the program lowered, which knows each call exactly: it holds only what `main` reaches, and the functions left out would have to be told by a second list.

K2, K3, K5 and K9 are the rules of 09 §9 on how functions are composed; before them only a reader asked. They read the calls of a function by the names its file sees: its own and those of the files it imports. K3 and K5 read one graph and are two rules, as each says another thing of it. The knots of K5, and who may call each function that opens an outcome (K9), are facts of the design, so the lint is given them (`--design`) and holds no list; decided against: a mark in the source beside each knot (a second home for what the tree of the stage says), and a file of knots in the repository (it is false from the first tree that changes). K9 takes the names of the parts of an outcome from its declaration; the constructor alone would not see `sayings` read by its name, which is how all but common/compose open one today (FINDINGS E990). All three take a local with the name of a function or of a part for it: they may say too much, never too little, and another name for the local is the repair.

K9 has a second half: a type read from another folder holds no diagnostic, itself or through another type, but for the types of the trees whose nodes may hold what was said of them (`holds FILE` of `--design`, read from the sentence of 09 §7). A file reads a type when it names it in a type it writes, or calls a function that takes or gives it: a value comes to a file in no other way that its own text shows. Decided against: the names of the types let through as a list in the lint (they pass by where they are declared), and the rule on the name of a field (another name would pass).

**Who may call a function of a stage (K3, second half, and K4; 09 §9, FINDINGS E993, E994).** A stage is a folder with a `compose.ridgun`. Each of its files is one of three kinds: the joins, a file of types, a file of leaves; which are files of types is said by the design (`types FILE` of `--design`), and every other is of leaves. A leaf is called by one join and by nothing else, unless the design lists it as shared (`shared FOLDER NAME`). A file of types calls no leaf, and a function of it that another file calls takes or gives a type of the file: else it is a leaf in the wrong file. The files are read to one table, each function with the names it calls, and every question is asked of that table. Not chosen: K4 over every function with two callers (two leaves of a file that use one helper are the inside of that file); a list of the shared parts in the code (it is a fact of the design, and would have two homes).

**A file the compiler carries (D8, FINDINGS E1034).** The text of a file made by a script from its source is as long as the source. `carried FILE` of `--design` names each file whose head says GENERATED by a script that is there; its text passes when it is the file's one function. Not chosen: the name of the prelude in the lint, or a longer bound for every text.

## Measured
`tests/runtime/run-lint.sh` (TS-COMP-060), 1.1.68.44: n lines of items, each with a call that acts, through `ridgunc lint` (lexer, layout, parser, lint): 10 000 lines in 929 ms and 79 128 KB, 20 000 in 2 017 ms and 144 668 KB. The compiler (69 files of the library and `ridgunc/main.ridgun`, 43 229 lines) in 10.7 s; reading the same files to S one by one (`ridgunc dump --stage 2`, 70 runs) takes 11.8 s, so the rules cost little beside the reading.

| Function | Line | What it does | Cost and notes |
|---|---|---|---|
| `Finding` | 25 | What a rule finds: a place that breaks it. | |
| `FolderRole` | 33 | What a folder of the line is:   SharedFolder  what every other uses, the shapes of the joins among it   StageFolder   a stage: its joins stand in its `compose.ridgun` (09 §8)   DataFolder    the data of the runtime, with no join   WorldFolder   the one whose code may act on the world (01 S2)   ToolFolder    a program beside the line | — |
| `Folder` | 36 | A folder of the line (02): its words, the folders it may import (itself among them), and what it is. | |
| `Paths` | 40 | A tree of paths by their words: the number at the end of a path, and the paths below each word (01 D7: a key of several parts is a nested map). | |
| `Modules` | 44 | The files that are modules of the library: each path by its number, the words of each number, how many. | |
| `Shape` | 49 | What a node of S is, as far as the rules read it: a row, a word, a mark, a group, a list, a match, a text, a raw text, a number, a tuple, a name (a constructor or a type), or anything else. One function names every kind of S (`shape of`, 03 §9); each rule reads the shape. | |
| `Function` | 64 | A function of a file: the place of its signature, its slots, the types it gives, and its clauses (head, body) in order. | |
| `Taken` | 67 | The clauses at the level of the file after a signature, and the items after them. | |
| `Kinds` | 70 | The kinds of the trees among the files read: the tree of each kind, and how many each tree has. | |
| `Declared` | 82 | What the design declares and the rules read, so that no list of it is kept in the code: the words of a folder of the library, and those of the name of a function.   IsKnot   the function is a knot (09 §3): one of the joins of a stage that the functions below it may call again   MayOpen  the function may call one of those that open an outcome (09 §7), named first; with no name of its own, every            function of the folder   HoldsFaults  the types of a file are a tree, whose nodes may hold what was said of them (09 §7)   HoldsTypes  a file of a stage holds types with their operations, and no leaf (09 §9)   IsShared  a leaf of a stage that more than one place may call, by its folder and its name (09 §8)   IsCarried  a file made of its source by a script, as its head says, so that the compiler carries it (01 D8)   NotRead  a line that declares none of these | — |
| `rule faults` | 92 | What breaks the rules in the files: rule after rule, each finding with the name of its rule. No rule is asked of the prelude, and its functions are names every file sees. | |
| `rule table` | 96 | The rules, by the names 01 gives them; `L7` is law 7 of STONE, and those of `K` are of 09 §9. | |
| `run rules` | 109 | The walk over the rows of the rules: each finding with the name of its rule, the rules in order. | |
| `as diags` | 113 | The findings of one rule as diagnostics, in front. | |
| `as diag` | 117 | A finding as a diagnostic: `breaks at` the rule, or `ice` of the lint for a fault of the lint itself. | |
| `folders` | 128 | The folders, left to right: each imports common/ and the folders to its left, and only driver/ acts on the world. back/runtime holds the data of the runtime: the table of its entries, which layout reads for every call of an entry (07, 14 §5), and what back/gen links; so it stands before back/lir (2026-12-18). tools/ reads common/, front/read and front/meaning, and acts on nothing. The folders a folder may import are kept right first, as the line puts them in front. | |
| `folder line` | 131 | The folders of the line, left to right, and whether each may act on the world. | |
| `line of` | 138 | The rows of the folders of the line: each may import itself and every folder to its left. | |
| `folder of` | 145 | The folder that holds a path: the longest folder its words begin with. | |
| `longer than` | 151 | True when a folder has more words than the best found so far. | |
| `words begin` | 155 | True when the words of a path begin with the words given. | |
| `same words` | 160 | True when two paths have the same words. | |
| `words among` | 163 | True when a path is one of those given. | |
| `imports of` | 168 | The imports of the items of a file: the place of each and the words of its path. | |
| `whole file` | 180 | The place of a whole file, for what is said of the file and not of a line. | |
| `folders kept` | 187 | An import whose first words name no folder is not of the library: S1 says nothing of it. A file of the library that stands in no folder of the line breaks it. | |
| `files kept` | 190 | `file kept` over each file. | |
| `file kept` | 194 | One file: nothing outside the library; S1 at the file when no folder holds it; else `imports kept` over its imports. | |
| `imports kept` | 200 | `import kept` over each import of a file. | |
| `import kept` | 204 | One import: nothing when its first words name no folder or name one the file's folder may import; else S1 at the import, naming the folders the file may import. | |
| `folder names` | 212 | The folders given, as text, in the order of the line. | |
| `no cycle` | 221 | The modules are the files of the library; an import names one by the words of its path. The strongly connected components of the graph of imports (common/graph): a component of two or more modules is a cycle, said once, at an import of its first module that stays in it. | |
| `paths put` | 229 | The tree of paths with the number put at the end of a path. | |
| `paths below` | 234 | The paths below a word; none yet when no path put went through it. | |
| `paths find` | 239 | The number at the end of a path; none for a path not put. | |
| `modules of` | 245 | The modules of the library numbered in order, files outside the library apart. | |
| `edges of` | 253 | The imports of each module that name a module, by its number (the numbers of `modules of`). | |
| `named imports` | 258 | The imports of a file that name a module, by its number, in order. | |
| `targets` | 264 | The numbers an import list names, in order. | |
| `cycles of` | 268 | `cycle of` over each component. | |
| `cycle of` | 274 | The modules of a component by their numbers, the first first; one module that imports itself is a cycle too: its import stays in it. | |
| `sorted cycle` | 277 | One component, its modules by number: S1 at an import of its first module that stays in it, or nothing when none stays (one module that does not import itself). | |
| `staying` | 285 | The place of the first import that names a member of the set; none. | |
| `module names` | 291 | The modules given by number, as dotted paths. | |
| `world kept` | 304 | No file of a folder that may not act calls a built-in of the system or network rows of the registry (common/builtins) or writes a statement that acts (`world statements`). A call starts a row or follows a mark in it (`x -> read file`); its first words, joined as a name is joined (`read file` is `read_file`), name the built-in. A word inside a longer name (`x86 blob echo`) starts no call. | |
| `world names` | 307 | The names that act on the world: the built-in functions of the system and network rows, and the statements of `world statements`. | |
| `fn names` | 312 | The names of the rows called by the words of their names, as a set; a row written by its pieces is an operator, which this rule does not read. | |
| `files acting` | 320 | `file acting` over each file of the library. | |
| `file acting` | 326 | A file in no folder is said by S1; a folder that acts is let act. | |
| `bodies acting` | 332 | `row acting` over every node of each body, by `fold tree`. | |
| `item bodies` | 337 | The bodies of the clauses of the items of a file, those inside a signature among them. | |
| `row acting` | 348 | S2 at each call of a node that acts. | |
| `calls acting` | 351 | S2 at each call whose words name a built-in that acts. | |
| `called name` | 358 | The first of the names given that a call's words begin with, as written (words apart). | |
| `joined name` | 366 | A word joined to a name as the names of built-ins are written (`read_file`). | |
| `shape of` | 371 | The shape of a node: names every kind of S (03 §9). | |
| `literal shape` | 399 | A raw text is its own shape; any other literal is none the rules read. | |
| `row of` | 406 | The items of a row; none for a node that is not a row. | |
| `row items` | 410 | Each item of a row as a word, a mark or anything else. | |
| `row calls` | 427 | The calls of a row: each run of words that starts the row or follows a mark or an operator written as a word (1.1.68.175: a call after `and`, `or`, `not` was no call for S2 and F7), with the place of its first word. `open`: a call may start at the item in hand; `hand`: the call in hand, its words last first. | |
| `word joined` | 446 | A word where a call may start starts one, and the call in hand ends; any other word joins the call in hand. | |
| `word ends` | 450 | The call in hand ends where a word starts a new one. | |
| `word kept` | 456 | A word joins the call in hand; with no call in hand it starts none (it is inside a longer name or an argument). | |
| `call ended` | 460 | The call in hand, its words in order, put in front of the calls found. | |
| `general parts` | 467 | The files of level 1 (09 §1 and §2): the parts that know nothing of Ridgun. | |
| `levels kept` | 472 | A file of level 1 imports no file of another level (01 F3: the imports between the levels). A file outside the library, or of another level, is not read. | |
| `files leveled` | 475 | `file leveled` over each file. | |
| `file leveled` | 479 | The imports of a file of level 1 read; any other file is not. | |
| `imports leveled` | 485 | F3 at each import of a file that is not of level 1. | |
| `first words refused` | 498 | No name of a signature whose first word is `finish`, whose last word is `step`, `cont`, `more` or `after`, or whose last word is one digit (`x 2`, a twin numbered; `fnv1a 32` names a width): such a word says where the function stands in a sequence, not what it gives (01 F5). | |
| `last words refused` | 501 | The last words F5 refuses: `step`, `cont`, `more`, `after`. | |
| `name faults` | 504 | — | — |
| `files named` | 507 | `items named` over the items of each file. | |
| `items named` | 511 | `name said` at each signature of a file. | |
| `name said` | 522 | F5 at a signature whose name begins with a refused first word or ends with a refused last word or one digit. | |
| `refused first` | 530 | True when a word of a name is a refused first word. | |
| `refused last` | 534 | The last word of a name when F5 refuses it: a refused last word, or a number from 0 to 9. | |
| `last word` | 542 | The last of the words of a name. | |
| `name refused` | 546 | The words of an F5 finding: the name, and the word that says no thing. | |
| `functions of` | 554 | Each signature of a file with its clauses, head and body, in order: those the layout nests in it, then those at the level of the file up to the next item that is not a clause (a clause at the level of the file belongs to the signature before it, 03 §4). | |
| `nested clauses` | 567 | The clauses the layout nests in a signature, head and body, in order. | |
| `clauses taken` | 579 | The clauses at the level of the file from the item in hand, and the items after them. | |
| `head items` | 591 | The items of the head of a clause: the items of its row, or the one atom it is. | |
| `words named` | 597 | The words a body names, anywhere in it (`fold tree`). | |
| `word named` | 600 | The set of words with the word a node is put in. | |
| `values read` | 611 | A hole of a signature that no clause reads (01 F6): in every clause the pattern in its place is a word the body never names (`_` among them). A pattern that is not one word (a constructor, a number, a list) reads the value by matching it. A clause whose head does not line up with the slots of the signature reads every place: the lint cannot say which. | |
| `files reading` | 614 | `functions reading` over the functions of each file. | |
| `functions reading` | 618 | `holes reading` over the slots of each function, its clauses read once. | |
| `heads of` | 624 | Each clause as the places of its head (none when the head does not line up with the slots) and the words its body names. | |
| `lined` | 628 | The places of a head when there are as many as slots; none when the head does not line up. | |
| `holes reading` | 634 | The slots of a signature with the place k of each and the number h of each hole. | |
| `hole read` | 641 | F6 at a hole every clause leaves; nothing for a function with no clause. | |
| `every clause leaves` | 648 | True when every clause leaves the place k unread. | |
| `clause leaves` | 653 | True when the pattern in place k is one word the body never names. | |
| `word left` | 659 | True for a word the body never names. | |
| `word of` | 664 | The word a node is; none for any other shape. | |
| `place at` | 678 | The place k of a head; none past its end. | |
| `tree walks` | 687 | The trees of the compiler and the names of their walk, joined as names are joined (03 §9). | |
| `trees walked` | 697 | A function that matches three or more kinds of a tree and not all of them treats the cases it writes and leaves the rest to the walk, so it calls the walk (01 F7); one that matches every kind is a walk of its own kind (`kids`, `shape of`). The kinds of a tree are read from its declaration among the files given; a match is a constructor in the head of a clause or of an option. | |
| `WalkFact` | 706 | What the walks of a tree are read from, for one function: the key of its name, how many kinds of the tree its heads match, its calls. | |
| `walkers of` | 712 | The walks of tree t: the names of its table; every function that matches all its kinds, a walk of its own kind; and every function that matches none of them and calls a walk, the walk handed on (stage 4 reads an expression by `read expr`, the walk of S), each round adding those until a round adds none. | |
| `handed on` | 718 | The walks of a tree with those that call one of them and match none of its kinds, until none is new. | |
| `walk added` | 724 | The set of the walks with one more, when it is one. | |
| `function key` | 729 | The words of the name of a function before its first hole, joined as a call's words are. | |
| `matches in` | 735 | How many kinds of each tree the heads of the clauses and options of a function name. | |
| `tree names` | 738 | The names of the trees that have a walk, as a set. | |
| `tree kinds` | 742 | The kinds of every tree of the set declared in the files given, counted. | |
| `declared kinds` | 746 | The constructors of each type declared with a name of the set, each with its tree. | |
| `variants of` | 757 | Each variant of a declaration put with its tree, and counted. | |
| `count at` | 766 | A count by name; none counted yet is 0. | |
| `functions walking` | 771 | F7 at each function: the kinds it matches, by tree, and the calls of its bodies. | |
| `pattern names` | 778 | The constructors named in the heads of the clauses and of the options of their bodies. | |
| `name in` | 784 | The constructor a head names, put in front of the names found. | |
| `option names` | 789 | The constructors the heads of the options of a body name. | |
| `arm heads` | 792 | `name in` over the head of each option. | |
| `tree counts` | 797 | How many kinds of each tree the names give, each name once. | |
| `counted` | 803 | One more for the tree of a name; nothing for a name of no tree. | |
| `calls of` | 808 | The calls of the bodies, each as its words. | |
| `row words` | 812 | The calls of a row, each as its words. | |
| `call words` | 815 | The words of each call found, put in front. | |
| `trees of` | 819 | F7 at each tree with a walk: three kinds or more matched, fewer than all, and no call of its walk. | |
| `any call named` | 829 | True when a call begins with one of the names given. | |
| `constructor of` | 834 | The name a node is; none for any other shape. | |
| `arms of` | 849 | The options of a match; none for any other shape. | |
| `lists forwards` | 870 | No function calls itself with a list made longer at its end, `x :: [y]` (01 A3): a list is built by putting in front and reversing once, whether or not the list the call is given is its own to make longer in place (ASSUMPTIONS A32). A call of the function itself is a call whose words begin with the words its name begins with (a name that starts with a hole is not read); the list made longer is an argument of that row, a group whose row ends with `::` and a list. | |
| `files appending` | 873 | `functions appending` over the functions of each file. | |
| `functions appending` | 877 | A3 over the clauses of each function, with its own name. | |
| `lead words` | 884 | The words a name begins with, up to its first hole or mark. | |
| `own name` | 893 | The name of a function joined as names are joined, as a set; none for a name that starts with a hole. | |
| `joined words` | 897 | The words of a name joined as names are joined. | |
| `clauses appending` | 901 | A3 at every node of each body, by `fold tree`. | |
| `appending at` | 907 | A3 at a row that calls the function itself with an argument made longer at its end. | |
| `calls itself` | 915 | True when a call of the row begins with the name of the function. | |
| `any appended` | 919 | True when a group of the row is made longer at its end. | |
| `appended` | 923 | True for a group whose row ends with `::` and a list. | |
| `ends appending` | 928 | True when a row, read from its end, is a list after `::`. | |
| `is colons` | 932 | True for the mark whose role is `::` (the roles of `front/read/cursor`). | |
| `paren of` | 937 | The group a node is; none for any other shape. | |
| `mark of` | 952 | The mark a node is; none for any other shape. | |
| `all reached` | 974 | The functions of the library a program reaches are those its own functions call, those these call, and so on (`closure from`). A program is a file outside the root; with none among the files given the library is read alone, and what its users call is not known: nothing is said. Two kinds are held as reached, with what they call, since what is written does not show their calls: a function whose name starts with a hole or a mark, and the walks of the trees (`tree walks`), which each tree has, called or not (03 §9). So functions that call only one another are found too. | 1.1.68.175 |
| `files functions` | 982 | The functions of some files, in order. | 1.1.68.175 |
| `unreached` | 985 | The functions of the library whose name is not among those reached, each a finding at its signature.  | 1.1.68.175 |
| `reached names` | 991 | The names of the functions of the library that are reached, joined as names are joined. | 1.1.68.175 |
| `functions named` | 1001 | The table of the names of some functions. | — |
| `name told` | 1006 | The table of the names: each with its functions, and each beginning of one that is no name with none, so a search word by word ends at the first word no name goes on with. | 1.1.68.176 |
| `beginnings told` | 1009 | The beginnings of a name put into the table, each with no function when it is no name itself. | 1.1.68.176 |
| `called names` | 1017 | The functions of the table that the bodies of some functions name. | — |
| `parts untold` | 1024 | The nodes under a node that are read alone: of a row those that are no word, since its words are read as they stand beside one another (`runs of`). | 1.1.68.176 |
| `items written` | 1032 | The items of a row as they stand in the source. An agent form in it is read as the word `agent` and the words after it, which may be a name that starts with that word, as only the names of the file tell (front/meaning/agents): its words stand in the row again. | 1.1.68.176 |
| `form written` | 1038 | An agent form as the words it was written with; any other node as it is. | 1.1.68.176 |
| `called where` | 1043 | — | — |
| `runs of` | 1049 | The words that stand beside one another in a node: a word alone, a function given as a value, or each run of words of a row. An operator written as a word is one of them, since a name may hold it (`line and column`). | 1.1.68.175 |
| `word runs` | 1054 | The runs of words of a row, each up to the first node that may be in no name. | 1.1.68.176 |
| `name word` | 1062 | What a node may be in a name: a word, or a whole number (`fnv1a 32`). The module a name is said by is no part of it (`dump.file placed`). | 1.1.68.176 |
| `word past module` | 1068 | A word without the module it is said by: `file` of `dump.file`. | 1.1.68.176 |
| `called along` | 1076 | The types named in along a run. An argument may be a call with no parentheses (`printer of stage stage dumps`), so a name may start at any word that is in no name before it. A local with the name of a function is taken for it: this rule says a function is reached too often, never too seldom. | — |
| `longest name` | 1084 | The longest name of the table that some words begin with, and the words after it: `key map at most m k` calls `key map at most`, not `key map at`. | 1.1.68.175 |
| `text bound` | 1098 | The longest text a clause may hold outside a table (01 D8): a longer one is a program written in a string. A table is a clause whose body is one list. The one text of a file the compiler carries is as long as its source: such a file is a module of one function that a script made (`IsCarried`). | |
| `no source` | 1101 | D8 over the functions of every file given. | |
| `carried file` | 1105 | Whether a file is one text a script made of its source, with nothing beside it. | — |
| `is carried` | 1111 | Whether a line of the design says that a file is carried. | — |
| `files texting` | 1120 | `functions texting` over the functions of each file. | |
| `functions texting` | 1124 | D8 over the clauses of each function. | |
| `clauses texting` | 1128 | D8 at every node of each body that is not a table. | |
| `one list` | 1134 | True for a row that is one list: the body of a table. | |
| `long text` | 1138 | D8 at a text longer than the bound. | |
| `text length` | 1145 | The characters of a text, its code apart; 0 for a node that is no text. | |
| `pieces length` | 1159 | The characters of the pieces of a text, the code apart. | |
| `Work` | 1170 | What a function of a `compose.ridgun` holds that no join does (09 §5): an operator that computes, a condition, a number or a text, an option for what is not named; or it calls no function of its stage, and so joins nothing. `True` and `False` handed on are K10's, a function that calls itself is K5's, and a lambda is read as the rest of the body is: it holds calls or it holds one of these. | — |
| `WorkTables` | 1174 | What the rule reads a body by: the names of the functions of the files, and the operator of each mark that is one. | — |
| `joins kept` | 1181 | The functions of the file of the joins of each stage that do more than join, each with all that was found in it. What the rule does not hold: a local with the name of a function of the stage is taken for a call of it, so it says too seldom that a function joins nothing; and where several values are matched at once, an option that names a constructor of one and takes any value of another passes, as what is written does not tell which are left. | — |
| `stage folder` | 1187 | Whether a folder is that of a stage, as the line says. | — |
| `stage joined` | 1191 | The folder whose joins a file holds, its words last first: that of the `compose.ridgun` of a stage. | — |
| `joins named` | 1199 | The name of the file that holds the joins of a stage. | — |
| `folder above` | 1203 | The folder a file stands in. | — |
| `stage names` | 1207 | The names of the functions of a folder, its words last first. | — |
| `stands in` | 1211 | Whether a file of these words lies in the folder. | — |
| `joins judged` | 1216 | Each function of a file of joins that computes (09 K2). | — |
| `join judged` | 1220 | One finding for a function, with all it computes; none when it only joins. | — |
| `work text` | 1227 | What a function computes, as the finding says it. | — |
| `works of` | 1235 | All that a function holds and no join does, each once, in the order it is met. | — |
| `work met` | 1243 | What was met with one more when it holds, each once. | — |
| `patterns matched` | 1249 | What stands in the places of the holes of a signature; for a head that does not line up with it (a condition written in the head), every item but the words of names. | — |
| `is hole` | 1255 | Whether a slot of a template takes a value. | — |
| `rest among` | 1264 | True when one of several heads takes whatever the others do not name: each of its patterns is a word (`_` and `otherwise` among them). The head of the only clause, or option, names the parts of a value and leaves nothing out. | — |
| `any value` | 1268 | Whether a pattern takes every value: names and tuples of names. | — |
| `works at` | 1285 | What a node itself holds that no join does. A list of options is met here only when no value stands before it (`parts worked`): its heads are conditions. | — |
| `operator met` | 1303 | Every operator computes but the pipe, which joins, and those on lists, which put lists together. | — |
| `mark operators` | 1311 | The operators written with a mark, each under the number of its mark. | — |
| `parts worked` | 1316 | The nodes under a node that are read: of a list of options the heads and the results, of a row its items but the words of names, with the options on a value opened. | — |
| `opened options` | 1323 | What stands before a choice and the parts of its options. | — |
| `option parts` | 1328 | The head of an option and its result. The `or` between two patterns is no operator: each pattern is named. | — |
| `options apart` | 1334 | The items of a row and the lists of options that stand after a pipe in it, which match its value. | — |
| `piped mark` | 1341 | Whether an item is the mark of a pipe. | — |
| `options first` | 1345 | The options an item list begins with; none when it begins with another thing. | — |
| `items unnamed` | 1351 | The items of a row but the words of the called names in it: in a name, a word is no operator (`line and column`) and a number no value (`fnv1a 32`). `acc`: the items read, last first. | — |
| `words leading` | 1360 | The words some items begin with, as a name would have them. | — |
| `functions seen` | 1371 | The names a file can call: those every file sees, those of the functions of the files it imports and its own. The rules read the calls of a function by it (`called names`): with all of them in it, `list take` is no call of a function `take`. A local with the name of a function is taken for a call of it, so they may say a call that is none, never miss one; another name for the local says what is meant. | — |
| `seen everywhere` | 1379 | The names every file sees, in the table of names: those of the registry that are words before their operands, each as a function no file writes, and those of the prelude. | — |
| `builtin told` | 1384 | — | — |
| `imported paths` | 1392 | The paths a file imports. | — |
| `function told` | 1396 | The name of a function as a finding says it. | — |
| `calls kept` | 1400 | K3: a call goes down. A function of a file of leaves that calls a function of the joins of its stage. | — |
| `joins beside` | 1405 | The path of the file of the joins of the stage a file of leaves stands in; none for the joins themselves, for a file of a folder that is no stage, and for one outside the library. | — |
| `calls upward` | 1413 | Each call a leaf makes to a join of its stage (09 K3). | — |
| `functions called` | 1424 | The functions of a table that a function calls, each once: `named` holds the names its file sees. | — |
| `called once` | 1428 | The names of a table that a function calls, each once however many times it calls it. | — |
| `rings kept` | 1433 | K5: the calls of the joins of a stage are a tree but for the knots: with the calls to the knots taken away, no function of the file comes back to itself. A ring is said once, with all its functions, at the first. | — |
| `knot keys` | 1439 | The names of the knots of a stage, each joined as a function's is. | — |
| `knot key` | 1443 | The name of a knot when it is of this folder. | — |
| `words said` | 1455 | The words of a name joined as those of a function are (`function key`). | — |
| `read design` | 1462 | What the design declares, as the lines of a text say it, one a line: `knot`, the folder of the stage, the words of the name; `opens`, the function that opens (its words joined by `_`), the folder, and the words of a name or none; `holds`, the file of the types of a tree; `types`, a file of types of a stage; `shared`, the folder of a stage and the words of a leaf that several places call; `carried`, a file a script made of its source. An empty line says nothing. | — |
| `declared line` | 1466 | A line of what the design declares, read; one of another form is kept as not read. | — |
| `line forms` | 1472 | The forms of a line of the design: its first word, and what the words after it declare; nothing when they are not of that form. | — |
| `read knot` | 1478 | A knot: the folder of its stage and the words of its name. | — |
| `read holder` | 1483 | A file of the types of a tree whose nodes may hold what was said of them. | — |
| `read typed` | 1488 | A file of types: its path. | — |
| `read shared` | 1493 | A name of a folder that the design lists as shared. | — |
| `read carried` | 1498 | A file the compiler carries: its path. | — |
| `read opener` | 1503 | What may open an outcome, and where: a function, its folder and, when it is one place of it alone, the name of that. | — |
| `lines unread` | 1508 | The lines that declare nothing: a rule given one of them would ask too much or too little with no word. | — |
| `line unread` | 1512 | The text of a line that was not read. | — |
| `rings judged` | 1522 | Each ring among the joins that goes through no knot of the design (09 K5). | — |
| `function place` | 1530 | Where a function begins in its file, which tells the functions of one file apart. | — |
| `comes back` | 1534 | True for a component that is a ring: of several functions, or of one that calls itself. | — |
| `ring told` | 1540 | One finding for a ring, at its first function in the file. | — |
| `outcome type` | 1550 | The type that carries what was said beside a value. The file that declares it holds every function that builds one or takes one apart (09 §7). | — |
| `outcome home` | 1554 | The one file that builds outcomes and takes them apart. | — |
| `outcome openers` | 1559 | The functions that open one: one gives the value and what was said, apart, the other the value alone when nothing was said. Who may call each is said by the design. | — |
| `outcomes kept` | 1564 | A function of any other file that names a constructor of the type, in a pattern or to build one, or that calls one of the openers. The constructors are those of the declaration. | — |
| `outcome forms` | 1572 | The constructors of the type, by their names. | — |
| `form named` | 1584 | The constructor of a variant; a field is part of the one its type is named for. | — |
| `outcomes opened` | 1589 | Each function of a file that takes an outcome apart or builds one (09 K9). | — |
| `opener called` | 1597 | The calls of a function that opens an outcome, by one the design does not say may call it. | — |
| `may open` | 1601 | Whether the design lets the function f of this file call the opener g. | — |
| `may open one` | 1605 | Whether one line of the design lets it. | — |
| `outcome opened` | 1617 | One finding for a function, with all the ways it opens an outcome. | — |
| `outcome named` | 1624 | The constructors of the type a head or a body of the function names. | — |
| `outcome under` | 1628 | Whether a constructor is written in an expression. | — |
| `TypeHeld` | 1635 | A type as declared: the words of its file, its name, its place, the files it may name a type of, and the names its parts are written with. | — |
| `diagnostics held` | 1640 | A type that holds a diagnostic, itself or through another type, and is read from another folder: what the stage found is then carried in what it made, and the reader may let it go with no word. The types of a tree are taken out first: a fault stands at a node of it, and who reads the tree says it. | — |
| `diagnostic name` | 1649 | The type of a diagnostic, and the file that declares it. | — |
| `diagnostic home` | 1653 | The file that declares a diagnostic. | — |
| `type place` | 1657 | A type by its file and its name: two files may declare one name. | — |
| `declared types` | 1661 | The types a file of the library declares, but for those of a tree. | — |
| `holds faults` | 1668 | Whether the design lets the types of a file hold what was said of them. | — |
| `declared type` | 1678 | The type an item declares, with the types its parts name. | — |
| `part types` | 1689 | The types written in a part of a declaration. | — |
| `types named in` | 1694 | The names some written types hold, in themselves and in the types inside them. | — |
| `types under` | 1698 | The types a type is made of. | — |
| `types named at` | 1711 | The type a type names itself, without its module. | — |
| `made of type` | 1724 | The types a part of which is this one. | — |
| `carried type` | 1728 | One finding for a type, at it, naming the first file of another folder that reads it. | — |
| `place named` | 1738 | A file as a finding says it. | — |
| `stands apart` | 1743 | Whether a file stands in another folder than one of the library. | — |
| `functions giving` | 1748 | The functions of a file that take or give the type, with the words of the file; none for a file that cannot name it. | — |
| `function types` | 1756 | The types a signature takes and gives. | — |
| `slot types` | 1760 | The type a slot of a template takes; a word has none. | — |
| `reads type` | 1768 | Whether a file reads the type: it names it in a type it writes, or it calls a function that takes or gives one. A value of the type comes to a file in no other way. | — |
| `calls one` | 1778 | Whether one of these functions calls one of those given. | — |
| `written types` | 1782 | The types written in the signatures and in the declarations of a file. | — |
| `declared parts` | 1786 | The types in the parts of what an item declares. | — |
| `ModuleSaid` | 1800 | The files that say one name are one module (ADR-0030), and a call inside a module asks no import. So where they lie in two folders, a stage reaches another and the line of the folders does not hold it. | — |
| `modules kept` | 1803 | Each module line whose module a file of another folder says too (09 K13). | — |
| `modules said` | 1810 | What the module lines of a file of the library name; nothing for one with none, which is the module of its own file. | — |
| `module words` | 1814 | The words of a module: those written on its line, else its name (the stem of its file, A45); the root is `main`. | — |
| `folder told` | 1818 | — | — |
| `said apart` | 1821 | — | — |
| `StageFile` | 1832 | What a file is to the calls of a stage: its joins, a file of its types, a file of its leaves; or it is of no stage. A stage is a folder with a file of joins. | — |
| `FileRead` | 1836 | A file as those rules read it: its kind, its place, the paths it imports, its tree, and its functions, each with the names it calls among those the file sees. | — |
| `stage files` | 1839 | Every file with its kind and its calls, read once for all the questions below. | — |
| `stage folders` | 1845 | The folders that hold a file of joins. | — |
| `stage file` | 1849 | What a file is, by its folder, its name and what the design says of it. | — |
| `holds types` | 1859 | Whether a line of the design says that a file is one of types. | — |
| `file met` | 1869 | A file with the calls of its functions. | — |
| `leaves kept` | 1876 | K3, its second half: a leaf is called by the joins alone. A file of leaves calls none of another file of leaves, but for one the design lists as shared; a file of types calls no leaf at all, for it stands below them. | — |
| `leaves crossed` | 1880 | The calls of one file that go into a file of leaves and may not. | — |
| `calls crossing` | 1888 | Each call of the functions of r to one of these functions of u. | — |
| `functions at` | 1895 | The functions of a table that stand under these names. | — |
| `leaves seen` | 1899 | The files of leaves that a file imports, itself left out. | — |
| `is leaves` | 1903 | Whether a file holds leaves: neither the joins of a stage, nor its types alone. | — |
| `is joins` | 1910 | Whether a file is the one that holds the joins of its stage. | — |
| `imports file` | 1917 | Whether r imports u, which is another file. | — |
| `own functions of` | 1921 | The functions a file writes. | — |
| `unshared` | 1925 | The functions of a file that the design does not list as shared. | — |
| `shares` | 1929 | Whether a line of the design lists this name of the folder of a file as shared. | — |
| `callers kept` | 1940 | K4: a leaf has one caller. A leaf two joins call is shared, and the design says so or one of them goes. A function of a file of types is called from anywhere, for it is what its type can do: it takes or gives a type of its file. | — |
| `callers judged` | 1945 | What rule K4 finds in one file: of leaves, those more than one join calls; of types, those called from outside that neither take nor give a type of the file; of joins, nothing. | — |
| `callers by leaf` | 1954 | Each function of u among those given that another file calls, with its callers, in the order of the file: for a leaf the joins, for a function of a file of types every file. | — |
| `one caller` | 1964 | One finding for a leaf with more than one caller, with all of them. | — |
| `type unnamed` | 1973 | One finding for a function of a file of types that another file calls and that has no type of its file. | — |
| `apart from types` | 1980 | The functions of a file whose signature names no type the file declares. | — |
