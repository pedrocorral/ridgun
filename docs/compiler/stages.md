# stages.ridgun: function reference

The line of stages the driver runs (design 02): each stage a function from its type to the next, the first that says an error stops the line, and the results each command reads (the front line, the optimised line, L).

## `lib/driver/stages.ridgun` (125 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `FrontLine` | 45 | Stages 1 to 5 of one entry: the files, the rows, the signatures and T, with the diagnostics of 3a to 5 and the faults the verifier of N finds. Every dump from stage 5 on reads it. |
| `front line` | 47 | Loads the sources with the prelude and runs the front stages over them. |
| type `ReadN` | 52 | What stages 1 to 4 read of a program (04): its files, the prelude first, the table of its symbols, their signatures and the functions of N; `ridgunc struct` reads it, stage 5 goes on from it. |
| `read n of` | 55 | Stages 3b to 4 of the files stage 3a loaded, with what each stage said: the one line of them (`struct` and the build both read it). |
| `front of loaded` | 64 | Stage 5 after stages 3b to 4 (`read n of`): the faults the verifier of N finds, then T. |
| `front sources` | 73 | The path and text of every source file the front line loaded. |
| `checked line` | 78 | Stage 6: the facts of the checks, with the diagnostics of every stage so far and, in strict mode, the rules of strict mode over the files no library brought. |
| `strict rules` | 87 | The faults of the strict checks when strict mode is on, and none otherwise. |
| `optimised line` | 93 | Stages 7 and 8 from the roots of the entry (`rooted line`). |
| `file rooted line` | 97 | Stages 7 and 8 from every function of the file, as `ridgunc steps` reads them (FR-COMP-036 point 8, E409). |
| `rooted line` | 102 | Stages 7 and 8 from the roots given. |
| `laid line` | 106 | Stage 9 of the program stage 8 gave. |
| type `WordsLine` | 112 | What the back end gets of a program the checks let through: its words, the table of the runtime entries, the function the program starts at (none for a library), and the faults the verifiers of M and L find (each an internal error). |
| `words line` | 114 | Runs the optimiser and the layout over the front line and gathers the words, the entries of the runtime, the main link and the faults of both. |
| `main link` | 122 | The link to the main function of the program, if it has one. |

When you change a function, change its row.
