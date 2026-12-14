# src/main/ridgun/lib/tools/lint.ridgun: function reference

Source: `src/main/ridgun/lib/tools/lint.ridgun` (module `lint`, 1.1.68.44 (F5 1.1.68.45), 08 step 1f, TASK-0183). It imports `common.id`, `common.span`, `common.diag`, `common.map`, `common.graph`, `common.builtins` and `front.read.surface`. `ridgunc/main.ridgun` calls `lint` for `ridgunc lint --root DIR FILES`, after `driver/lints` has read each file to S with its place (ASSUMPTIONS A28).

## Why
01 §9: `aix code` does not read Ridgun, so the rules the compiler keeps for its own code are checked by the compiler; the ones that can be read in what is written are read by `ridgunc lint`, over S and the import lines, in `tools/`. Before it, S1 was `tests/runtime/run-imports.sh` (the import lines read with `awk`, folders only) and S2 the I/O ratchet of `run-ratchets.sh` (lines read with a regular expression). Both read text; the lint reads the tree the compiler reads, so a comment, a text or a name that holds a word is never taken for an import or a call. Decided against: a rule as a mode of one walk (a new rule would touch the walk; F2); the rule name inside each rule (two homes for one fact: the row has it).

A rule is a row of `lint rules`: its name (01) and a function from the files to its findings. A finding is `Broken` (a place that breaks the rule) or `Lost` (a fault of the lint itself, said as an internal error, never as a finding). The rows today: S1 (the line of the folders: each import names a folder its own may import; a file of the library in no folder), S1 (the cycles of modules: the strongly connected components of the graph of imports, by `common/graph`), S2 (what acts on the world outside driver/: a call of a built-in of the system or network rows, or `echo`), F5 (1.1.68.45: a name of a signature whose first word is `finish`, whose last word is `step`, `cont`, `more` or `after`, or whose last word is one digit; ASSUMPTIONS A29). The folders are data (`folder line`, `folders`): a folder imports common/ and the folders to its left; tools/ reads common/, front/read and front/meaning; only driver/ acts.

## Measured
`tests/runtime/run-lint.sh` (TS-COMP-060), 1.1.68.44: n lines of items, each with a call that acts, through `ridgunc lint` (lexer, layout, parser, lint): 10 000 lines in 929 ms and 79 128 KB, 20 000 in 2 017 ms and 144 668 KB. The compiler (69 files of the library and `ridgunc/main.ridgun`, 43 229 lines) in 10.7 s; reading the same files to S one by one (`ridgunc dump --stage 2`, 70 runs) takes 11.8 s, so the rules cost little beside the reading.

| Function | Line | What it does | Cost and notes |
|---|---|---|---|
| `Finding` | 22 | What a rule finds: a place that breaks it, or a fault of the lint itself (an internal error). | |
| `Folder` | 26 | A folder of the line (02): its words, the folders it may import (itself among them), and whether its code may act on the world (01 S2). | |
| `Paths` | 30 | A tree of paths by their words: the number at the end of a path, and the paths below each word (01 D7: a key of several parts is a nested map). | |
| `Modules` | 34 | The files that are modules of the library: each path by its number, the words of each number, how many. | |
| `RowItem` | 38 | How an item of a row stands for the calls in it: a word, a mark (after which a call may start), or anything else. | |
| `NameWord` | 41 | A part of the name of a signature: a word, or a whole number. | |
| `lint` | 44 | What breaks the rules in the files: rule after rule, each finding with the name of its rule. | |
| `lint rules` | 48 | The rules, by the names 01 gives them. | |
| `run rules` | 51 | The walk over the rows of the rules: each finding with the name of its rule, the rules in order. | |
| `as diags` | 55 | The findings of one rule as diagnostics, in front. | |
| `as diag` | 59 | A finding as a diagnostic: `breaks at` the rule, or `ice` of the lint for a fault of the lint itself. | |
| `folders` | 70 | The folders, left to right: each imports common/ and the folders to its left, and only driver/ acts on the world. back/runtime holds the generated data that back/gen links, so it stands before it. tools/ reads common/, front/read and front/meaning, and acts on nothing. The folders a folder may import are kept right first, as the line puts them in front. | |
| `folder line` | 73 | The folders of the line, left to right, and whether each may act on the world. | |
| `line of` | 76 | The rows of the folders of the line: each may import itself and every folder to its left. | |
| `folder of` | 83 | The folder that holds a path: the longest folder its words begin with. | |
| `longer than` | 89 | True when a folder has more words than the best found so far. | |
| `words begin` | 93 | True when the words of a path begin with the words given. | |
| `same words` | 98 | True when two paths have the same words. | |
| `words among` | 101 | True when a path is one of those given. | |
| `imports of` | 106 | The imports of the items of a file: the place of each and the words of its path. | |
| `whole file` | 118 | The place of a whole file, for what is said of the file and not of a line. | |
| `folders kept` | 125 | An import whose first words name no folder is not of the library: S1 says nothing of it. A file of the library that stands in no folder of the line breaks it. | |
| `files kept` | 128 | `file kept` over each file. | |
| `file kept` | 132 | One file: nothing outside the library; S1 at the file when no folder holds it; else `imports kept` over its imports. | |
| `imports kept` | 138 | `import kept` over each import of a file. | |
| `import kept` | 142 | One import: nothing when its first words name no folder or name one the file's folder may import; else S1 at the import, naming the folders the file may import. | |
| `folder names` | 148 | The folders given, as text, in the order of the line. | |
| `no cycle` | 157 | The modules are the files of the library; an import names one by the words of its path. The strongly connected components of the graph of imports (common/graph): a component of two or more modules is a cycle, said once, at an import of its first module that stays in it. | |
| `paths put` | 167 | The tree of paths with the number put at the end of a path. | |
| `paths below` | 172 | The paths below a word; none yet when no path put went through it. | |
| `paths find` | 177 | The number at the end of a path; none for a path not put. | |
| `modules of` | 183 | The modules of the library numbered in order, files outside the library apart. | |
| `edges of` | 191 | The imports of each module that name a module, by its number (the numbers of `modules of`). | |
| `named imports` | 196 | The imports of a file that name a module, by its number, in order. | |
| `imports at` | 203 | The imports of a module by its number; a number that names no module imports nothing. | |
| `targets` | 208 | The numbers an import list names, in order. | |
| `cycles of` | 212 | `cycle of` over each component. | |
| `cycle of` | 218 | The modules of a component by their numbers, the first first; one module that imports itself is a cycle too: its import stays in it. | |
| `sorted cycle` | 221 | One component, its modules by number: S1 at an import of its first module that stays in it, or nothing when none stays (one module that does not import itself). | |
| `member set` | 229 | The numbers given as a set. | |
| `staying` | 233 | The place of the first import that names a member of the set; none. | |
| `module names` | 239 | The modules given by number, as dotted paths. | |
| `world kept` | 252 | No file of a folder that may not act calls a built-in of the system or network rows of the registry (common/builtins) or writes a statement that acts (`world statements`). A call starts a row or follows a mark in it (`x -> read file`); its first words, joined as a name is joined (`read file` is `read_file`), name the built-in. A word inside a longer name (`x86 blob echo`) starts no call. | |
| `world names` | 255 | The names that act on the world: the built-in functions of the system and network rows, and the statements of `world statements`. | |
| `fn names` | 258 | The names of the built-in functions of rows, as a set; an operator of a template names none. | |
| `names set` | 263 | The texts given as a set. | |
| `files acting` | 267 | `file acting` over each file of the library. | |
| `file acting` | 273 | A file in no folder is said by S1; a folder that acts is let act. | |
| `bodies acting` | 279 | `row acting` over every node of each body, by `fold tree`. | |
| `item bodies` | 284 | The bodies of the clauses of the items of a file, those inside a signature among them. | |
| `row acting` | 295 | S2 at each call of a node that acts. | |
| `calls acting` | 298 | S2 at each call whose words name a built-in that acts. | |
| `world call` | 305 | The first of the names a call's words begin with that acts, as written (words apart). | |
| `joined name` | 313 | A word joined to a name as the names of built-ins are written (`read_file`). | |
| `row of` | 318 | The items of a row; no items for a node that is not a row. | |
| `row items` | 340 | Each item of a row as a word, a mark or anything else. | |
| `row item` | 344 | One item of a row: names every kind (03 §9). | |
| `row calls` | 369 | The calls of a row: each run of words that starts the row or follows a mark, with the place of its first word. `open`: a call may start at the item in hand; `hand`: the call in hand, its words last first. | |
| `word kept` | 379 | A word joins the call in hand; with no call in hand it starts none (it is inside a longer name or an argument). | |
| `call ended` | 383 | The call in hand, its words in order, put in front of the calls found. | |
| `first words refused` | 392 | No name of a signature whose first word is `finish`, whose last word is `step`, `cont`, `more` or `after`, or whose last word is one digit (`x 2`, a twin numbered; `fnv1a 32` names a width): such a word says where the function stands in a sequence, not what it gives (01 F5). | |
| `last words refused` | 395 | The last words F5 refuses: `step`, `cont`, `more`, `after`. | |
| `names said` | 398 | F5 over the signatures of every file given, in the library or not. | |
| `files named` | 401 | `items named` over the items of each file. | |
| `items named` | 405 | `name said` at each signature of a file. | |
| `name of` | 417 | The words and numbers of the name of a signature, in order; its marks and holes apart. | |
| `name said` | 424 | F5 at a signature whose name begins with a refused first word or ends with a refused last word or one digit. | |
| `refused first` | 432 | True when a word of a name is a refused first word. | |
| `refused last` | 436 | The last word of a name when F5 refuses it: a refused last word, or a number from 0 to 9. | |
| `last word` | 444 | The last of the words of a name. | |
| `name refused` | 448 | The words of an F5 finding: the name, and the word that says no thing. | |
| `name text` | 451 | A name as written, its words apart. | |
| `word text` | 455 | A word of a name as written. | |
