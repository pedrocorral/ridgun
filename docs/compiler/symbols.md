# symbols.ridgun: function reference

Stage 10, the names of the output file (07): the symbol of each name of L (`rg_p_` and the code of a name of M for a function, `rg_v_` for the second entry of a function value, `rg_pool.k` for entry k of the pool), the calling rule of each, and the pool as data: a count word that marks the block as never let go, then the block, its address 8 bytes after the count. Every generator (LLVM, the x86-64 encoder, the WebAssembly writer) reads these and no other spelling.

## `lib/back/gen/symbols.ridgun` (91 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `LinkWord` | 19 | A word known when the program is linked: a whole word, or the address of code or data and a number of bytes after it. |
| type `LinkData` | 22 | Data: its name, its words, then its bytes. |
| type `LinkConv` | 29 | How a function is called (16 R1, R8): a function of the program, reached by its name or as the second entry of a function value, takes the rule of the program's own calls, where a call in the last place is a jump with any number of arguments (A143); the start of the program and every entry of the runtime take the C rule of the system. The runtime calls a function value only through the entries `rg_apply0` to `rg_apply2` of its PAL, which call by the program's rule. |
| `symbol of link` | 35 | The symbol of code or data of L. A name of M is written as a code: a letter for its constructor, its numbers each closed by a dot, then the names it holds, so two names never give one symbol; no symbol of the runtime holds a dot (`entry symbol`). Loop k of a function is its symbol and `w{k}.` (no code of a name starts with `w`). |
| `mname code` | 43 | The text of a name of M in a symbol: its kind and numbers, digits and letters only. Linear in the depth of the name. |
| `link offset` | 56 | The bytes after the start of the data where the value lies: a block of the pool lies after its count of holders. A word layout could not lay reaches no back end (the verifier of L refuses it); its symbol names nothing, so a link given it refuses the program. |
| `link conv` | 64 | — |
| `value conv` | 73 | The rule the code of every function value is called by: the program's own. |
| `pool item data` | 79 | An entry of the pool as data: its count of holders (never let go), then its block. |
| `pool data` | 90 | The data of the pool. |

When you change a function, change its row.
