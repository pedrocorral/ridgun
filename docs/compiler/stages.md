# stages.ridgun: function reference

The line of stages the driver runs (design 02): each stage a function from its type to the next, the first that says an error stops the line, and the results each command reads (the front line, the optimised line, L).

## `lib/driver/stages.ridgun` (125 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `FrontLine` | 58 | What stages 1 to 5 give of one entry: the files, the rows, the signatures and T; and whether the mode is strict, which stage 6 asks too. No tree and no line of a file is here: stage 4 is the last that reads them. Every dump from stage 5 on reads it. |
| `CheckedLine` | 61 | A program whose checks have run: what the front gave, and the facts of stage 6. |
| `front line` | 65 | Loads the sources with the prelude and runs the front stages over them. |
| `program files` | 69 | The files of a program with their trees (stage 3a), from the world the driver gives, whose own faults come first. |
| `program checked` | 73 | Stages 1 to 6 of one entry. |
| `loaded sources` | 77 | The path and text of each file. |
| type `ReadN` | 82 | What stages 1 to 4 read of a program (04): its files, the prelude first, the table of its symbols, their signatures and the functions of N; `ridgunc struct` reads it, stage 5 goes on from it. |
| `read n of` | 85 | Stages 3b to 4 of the files stage 3a loaded, with what each stage said: the one line of them (`struct` and the build both read it). |
| `scopes signed` | 89 | Stages 3c and 3d of the files whose rows are read: the scope of each section, and the signatures. |
| `functions read` | 93 | Stage 4 of the functions a build asks for. |
| `functions asked for` | 96 | — |
| `freed of needless` | 104 | The text of a file without the pairs of parentheses that change nothing (FR-TOOL-001): what a function says is its N but for places and how much strict mode says of its writing, so a file that builds with `--strict` still does. A file that has a fault, or names that do not resolve, is given back as it is. |
| `file freed` | 112 | The pairs of the file a text is of that change nothing. |
| `signed freed` | 115 | — |
| `excerpts written` | 125 | The lines taken from a function without some pairs of the file asked for; it may have clauses in another, which are written whole. |
| `lines taken` | 130 | — |
| `said by function` | 140 | What a function says, its lines taken from a text: its N but for places, and how much strict mode says of its writing; nothing where its reading says a fault. |
| `front of loaded` | 147 | Stage 5 after stages 3b to 4 (`read n of`): the faults the verifier of N finds, then T. |
| `front typed` | 152 | What strict mode says of the writing and the faults the verifier of N finds, then T. What the trees are read for comes first, so none stands while the functions are typed. |
| `asked writing` | 161 | What strict mode says of the writing of the files; nothing is asked in the other mode. |
| `front sources` | 165 | The path and text of every source file the front line loaded. |
| `checked line` | 169 | Stage 6: the facts of the checks and, in strict mode, what its rules say of the files no library brought. |
| `asked dropping` | 175 | What strict mode says of the values the lines drop; nothing is asked in the other mode. |
| `LineKept` | 183 | What the stages after stage 7 read of a program besides its code: the declarations, their signatures, and the path and text of each file, which a diagnostic names. The typed functions are read up to the lowering and by nothing after it, so a build keeps this from there on and lets them go before stage 8 works, and no stage pays for the memory of the ones before it. |
| `line kept` | 185 | What the front line leaves for the stages after the lowering. |
| `lowered line` | 189 | Stage 7: M of every function the roots given reach. |
| `entry lowered` | 193 | Stage 7 from the roots of the entry, those of a build. |
| `optimised line` | 198 | Stages 7 and 8 from the roots of the entry, for the target. |
| `file rooted line` | 204 | Stages 7 and 8 from every function of the file, as `ridgunc steps` reads them (FR-COMP-036 point 8, E409). |
| `laid line` | 210 | Stage 9 of the program stage 8 gave. |
| type `WordsLine` | 214 | What the back end gets of a program the checks let through: its words, the table of the runtime entries, and the function the program starts at (none for a library). |
| `words line` | 219 | Stages 8 and 9 of the program stage 7 gave: it optimises M, verifies it, lays it out, and gathers the words, the entries of the runtime, the link to `main` and the faults of both. Nothing reads M after the layout. |
| `portable said` | 230 | Each operation of the program with variants of which the row tg runs none, whose portable definition the build runs: one line for each. |
| `operation left` | 234 | — |
| `variant run` | 240 | — |
| `variant words` | 243 | — |

When you change a function, change its row.
