# stages.ridgun: function reference

The line of stages the driver runs (design 02): each stage a function from its type to the next, the first that says an error stops the line, and the results each command reads (the front line, the optimised line, L).

## `lib/driver/stages.ridgun` (125 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `FrontLine` | 51 | What stages 1 to 5 give of one entry: the files, the rows, the signatures and T; and whether the mode is strict, which stage 6 asks too. No tree and no line of a file is here: stage 4 is the last that reads them. Every dump from stage 5 on reads it. |
| `CheckedLine` | 54 | A program whose checks have run: what the front gave, and the facts of stage 6. |
| `front line` | 58 | Loads the sources with the prelude and runs the front stages over them. |
| `program files` | 62 | The files of a program with their trees (stage 3a), from the world the driver gives, whose own faults come first. |
| `program checked` | 66 | Stages 1 to 6 of one entry. |
| `loaded sources` | 70 | The path and text of each file. |
| type `ReadN` | 75 | What stages 1 to 4 read of a program (04): its files, the prelude first, the table of its symbols, their signatures and the functions of N; `ridgunc struct` reads it, stage 5 goes on from it. |
| `read n of` | 78 | Stages 3b to 4 of the files stage 3a loaded, with what each stage said: the one line of them (`struct` and the build both read it). |
| `scopes signed` | 82 | Stages 3c and 3d of the files whose rows are read: the scope of each section, and the signatures. |
| `functions read` | 86 | Stage 4 of the functions a build asks for. |
| `front of loaded` | 92 | Stage 5 after stages 3b to 4 (`read n of`): the faults the verifier of N finds, then T. |
| `front typed` | 97 | What strict mode says of the writing and the faults the verifier of N finds, then T. What the trees are read for comes first, so none stands while the functions are typed. |
| `asked writing` | 106 | What strict mode says of the writing of the files; nothing is asked in the other mode. |
| `front sources` | 110 | The path and text of every source file the front line loaded. |
| `checked line` | 114 | Stage 6: the facts of the checks and, in strict mode, what its rules say of the files no library brought. |
| `lacks of` | 119 | What the target of a build lacks and the program calls (ASSUMPTIONS A148), as errors of stage 6. |
| `lacking` | 123 | What the target of a build lacks and the program calls (ASSUMPTIONS A148), as errors of stage 6. |
| `asked dropping` | 127 | What strict mode says of the values the lines drop; nothing is asked in the other mode. |
| `LineKept` | 135 | What the stages after stage 7 read of a program besides its code: the declarations, their signatures, and the path and text of each file, which a diagnostic names. The typed functions are read up to the lowering and by nothing after it, so a build keeps this from there on and lets them go before stage 8 works, and no stage pays for the memory of the ones before it. |
| `line kept` | 137 | What the front line leaves for the stages after the lowering. |
| `lowered line` | 141 | Stage 7: M of every function the roots given reach. |
| `entry lowered` | 145 | Stage 7 from the roots of the entry, those of a build. |
| `optimised line` | 150 | Stages 7 and 8 from the roots of the entry, for the target. |
| `file rooted line` | 156 | Stages 7 and 8 from every function of the file, as `ridgunc steps` reads them (FR-COMP-036 point 8, E409). |
| `laid line` | 162 | Stage 9 of the program stage 8 gave. |
| type `WordsLine` | 167 | What the back end gets of a program the checks let through: its words, the table of the runtime entries, and the function the program starts at (none for a library). |
| `words line` | 172 | Stages 8 and 9 of the program stage 7 gave: it optimises M, verifies it, lays it out, and gathers the words, the entries of the runtime, the link to `main` and the faults of both. Nothing reads M after the layout. |
| `main link` | 182 | The link to the main function of the program, if it has one. |

When you change a function, change its row.
