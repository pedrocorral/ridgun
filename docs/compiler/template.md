# src/main/ridgun/lib/front/meaning/template.ridgun: function reference

The trie of templates of stage 3c (04, the trie of templates; 10 §3; 1.1.68.67, 08 step 2d, TASK-0189): one trie for the program, a walk that sees the symbols of the modules of its scope (A55), and `readings`, the pure search of 10 §3. The decisions are ASSUMPTIONS A55, A58 and A59.

| Function or type | Line | What it does | Notes |
|---|---|---|---|
| `Placed` | 27 | A symbol whose template ends at a node: the symbol, its kind, its module, and whether it was entered by its subject form. |  |
| `TrieNode` | 30 | A node: its edges by word, its edge for a hole, the symbols that end there, the last entered first. |  |
| `Templates` | 33 | The templates of a program: the nodes by number, node 0 the root, and the number the next node gets. |  |
| `Trie` | 36 | The templates as a walk sees them: the symbols of the modules in `trie_seen` and no other. |  |
| `TrieEnd` | 40 | Where a reading ends: the node, and whether the symbols it reads there were entered by their subject form (then the first fill is the first operand of the template). |  |
| `Item` | 44 | An item of a row, as a walk reads it: a word that may be a word of a name (and whether a local has its spelling), or anything else. |  |
| `Fill` | 47 | What fills a hole: item i; the name written in the items i to j, before item j, that ends at a node. |  |
| `Reading` | 51 | A path from the first item to a node where the scope sees a symbol: where it ends, the number of words of the name it used, the fills of its holes in the order of the path, the item after it. |  |
| `no templates` | 55 | The templates with the root alone. |  |
| `type templates` | 62 | The templates of the types, in the order of the rows: the template of a type is its name, whole at 3b, and stage 3d reads the names of types by them. Every other row but the modules enters at 3d, when its holes are known (`signed templates`, front/meaning/sigs; A62). | 1.1.68.68: was `templates of`, every row. |
| `templates from` | 65 | The rows from k on, each entered. |  |
| `templates row` | 70 | A row, when it has one. |  |
| `enter kind` | 76 | A row of any kind but a module. |  |
| `enter forms` | 81 | A template, and its subject form when it has one. |  |
| `subject form` | 89 | The first hole moved to the front; none when the template starts with a hole or has none. |  |
| `without first hole` | 95 | The template without its first hole, the words before it in their order. |  |
| `add template` | 101 | One template from the root: each slot an edge, made when the node has none; the symbol at the end. |  |
| `add from` | 104 | One slot after another from node n; the symbol at the last node. |  |
| `node of` | 110 | A node by its number; a number with no node is the empty node. |  |
| `edge of` | 115 | The edge of a slot from a node, if made. |  |
| `new edge` | 120 | A new node, number `tpl_next`, at the end of an edge of node n. |  |
| `joined edge` | 126 | A node with one more edge. |  |
| `node with end` | 130 | A node with one more symbol that ends there. |  |
| `seen ends` | 138 | The symbols the scope sees at a node, of one form. |  |
| `seen module` | 141 | Whether the walk sees a module. |  |
| `readings` | 146 | Every reading from the first item, in the order the walk finds them: along a word before along a hole. |  |
| `walk` | 151 | From node n at item i, having used `words` words and made `fills` (the last first): the readings that end here, then those along the word edge of the item and along the hole edge. |  |
| `ended` | 159 | The readings that end at node n, one for each form the scope sees there. |  |
| `end of form` | 162 | A reading when the scope sees a symbol of that form at the node. |  |
| `along word` | 168 | A bare word goes along the edge of its word. |  |
| `along hole` | 176 | An operand goes along the hole edge: a value or a local is one item; a bare word starts the names written whole from it, each one fill. |  |
| `along operand` | 181 | An operand along the hole edge: a value, a local, or each name written whole from a bare word. |  |
| `Spelled` | 191 | A name written whole: from item i, word edges only, ending on a symbol the scope sees by its template; each end with the items after it. |  |
| `along spelled` | 193 | The walk after a name written whole. |  |
| `spelled names` | 196 | The names written whole from an item, word edges only. |  |
| `spelled on` | 203 | The walk of a name written whole, one edge on. |  |
| `spelled here` | 208 | The end at node n, when the name has a word and the scope sees a symbol of its plain form there. |  |
