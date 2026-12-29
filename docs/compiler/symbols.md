# symbols.ridgun: function reference

Stage 10, the names of the output file (07): the symbol of each name of L (`rg_p_` and the code of a name of M for a function, `rg_v_` for the second entry of a function value, `rg_pool.k` for entry k of the pool), the calling rule of each, and the pool as data: a count word that marks the block as never let go, then the block, its address 8 bytes after the count. Every generator (LLVM, the x86-64 encoder, the WebAssembly writer) reads these and no other spelling.

## `lib/back/gen/symbols.ridgun` (101 lines)

| Function or type | Line | What it does |
|---|---|---|
| `CodeName` | 21 | What the code of a program names: what L names; one way of a function that is written in more than one; the function that chooses among the ways, and the word that holds the way chosen; an entry of the runtime; the function the runtime starts the program by; and the words of marks of the functions, on wasm32. L keeps `LinkName`, as no statement of L can name what only stage 10 makes. A name is a text only where a text is printed or an object is written (`symbol text`). |
| `CodeOption` | 24 | One way of a function: for a level of the processor, or the definition every processor runs. |
| `Choosing` | 27 | What a choice is among. One function can have both: among its variants, and its portable definition among its levels. |
| type `LinkWord` | 31 | A word known when the program is linked: a whole word, or the address of code or data and a number of bytes after it. |
| type `LinkData` | 34 | Data: its name, its words, then its bytes. |
| type `LinkConv` | 45 | How a function is called (16 R1, R8): a function of the program, reached by its name or as the second entry of a function value, takes the rule of the program's own calls, where a call in the last place is a jump with any number of arguments (A143); the start of the program and every entry of the runtime take the C rule of the system. The runtime calls a function value only through the entries `rg_apply0` of its PAL, which calls by the program's rule. |
| `symbol text` | 50 | The text of a name in what a generator writes: the one place a name becomes a text. What stage 10 makes of a function has the symbol of the function and, after a dot, what it is; no code of a name holds a dot. The start is the function the runtime calls by that name. |
| `choosing text` | 61 | — |
| `link conv` | 66 | — |
| `value conv` | 75 | The rule the code of every function value is called by: the program's own. |
| `row conv` | 79 | The rule an entry of the runtime is called by, by its row. |
| `entry conv` | 83 | The rule entry e is called by, as its row says. |
| `conv left by` | 87 | The rule of a call by what it leaves: one the run ends in keeps nothing for anybody. |
| `pool item data` | 96 | An entry of the pool as data: its count of holders (never let go), then its block. |
| `pool data` | 109 | The data of the pool. |
| `data size` | 112 | The bytes of an entry of the pool. |

When you change a function, change its row.
