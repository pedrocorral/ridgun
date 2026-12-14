# src/main/ridgun/lib/front/meaning/template.ridgun: function reference

The trie of templates of stage 3c (04, the trie of templates; 10 §3; 1.1.68.67, 08 step 2d, TASK-0189): one trie for the program, a walk that sees the symbols of the modules of its scope (A55), and `readings`, the pure search of 10 §3. The decisions are ASSUMPTIONS A55, A58 and A59.

| Function or type | Line | What it does | Notes |
|---|---|---|---|
| `Placed` | 27 | A symbol whose template ends at a node: the symbol, its kind, its module, and whether it was entered by its subject form. |  |
| `TrieNode` | 31 | A node: its edges by word, its edge for a hole, and the symbols that end there by their plain form and by their subject form. | 1.1.68.69: the ends by module (E101). |
| `Ends` | 36 | The symbols that end at a node in one form, by the number of their module, the last entered first, and how many modules have one. A scope meets them by its modules (`met ends`): the work is the smaller of the two, whatever the number of modules that declare one name (FR-COMP-047). | 1.1.68.69 |
| `Templates` | 39 | The templates of a program: the nodes by number, node 0 the root, and the number the next node gets. |  |
| `Trie` | 43 | The templates as a walk sees them: the symbols of the modules in `trie_seen` and no other, and how many modules that is. | 1.1.68.69: the count. |
| `TrieEnd` | 47 | Where a reading ends: the node, and whether the symbols it reads there were entered by their subject form (then the first fill is the first operand of the template). |  |
| `Item` | 51 | An item of a row, as a walk reads it: a word that may be a word of a name (and whether a local has its spelling), or anything else. |  |
| `Fill` | 54 | What fills a hole: item i; the name written in the items i to j, before item j, that ends at a node. |  |
| `Reading` | 58 | A path from the first item to a node where the scope sees a symbol: where it ends, the number of words of the name it used, the fills of its holes in the order of the path, the item after it. |  |
| `no templates` | 62 | The templates with their two roots alone. | 1.1.68.71: the root of the operators. |
| `names root` | 68 | The root of the templates of names: every reading starts here. | 1.1.68.71 |
| `operators root` | 71 | The root of the templates of operators (declare, `is operator template`): no reading of a name starts here, so a word operator is never a name by its own template (ASSUMPTIONS A77, A78). | 1.1.68.71 |
| `empty node` | 74 | A node with no edge and no end. | 1.1.68.69 |
| `type templates` | 81 | The templates of the types, in the order of the rows: the template of a type is its name, whole at 3b, and stage 3d reads the names of types by them. Every other row but the modules enters at 3d, when its holes are known (`signed templates`, front/meaning/sigs; A62). | 1.1.68.68: was `templates of`, every row. |
| `templates from` | 84 | The rows from k on, each entered. |  |
| `templates row` | 89 | A row, when it has one. |  |
| `enter kind` | 95 | A row of any kind but a module; an operator's template below the root of the operators, with no subject form. | 1.1.68.71 |
| `enter forms` | 102 | A template, and its subject form when it has one. |  |
| `subject form` | 110 | The first hole moved to the front; none when the template starts with a hole or has none. |  |
| `without first hole` | 116 | The template without its first hole, the words before it in their order. |  |
| `add template` | 122 | One template from the root: each slot an edge, made when the node has none; the symbol at the end. |  |
| `add from` | 125 | One slot after another from node n; the symbol at the last node. |  |
| `node of` | 131 | A node by its number; a number with no node is the empty node. |  |
| `edge of` | 136 | The edge of a slot from a node, if made. |  |
| `new edge` | 141 | A new node, number `tpl_next`, at the end of an edge of node n. |  |
| `joined edge` | 147 | A node with one more edge. |  |
| `node with end` | 151 | A node with one more symbol that ends there. |  |
| `node ended` | 157 | A node with one more symbol, in the ends of its form. | 1.1.68.69 |
| `ends put` | 162 | One more symbol in the ends of its module; the count grows with a module that had none. | 1.1.68.69 |
| `sym number of` | 167 | The number of a symbol. | 1.1.68.69 |
| `seen ends` | 173 | The symbols the scope sees at a node, of one form: by their modules in the order of their numbers. | 1.1.68.69: was a filter over every symbol of the node (E101). |
| `sees end` | 177 | Whether the scope sees a symbol at a node, of one form: the smaller map walked from its root, stopping at the first key the other has. | 1.1.68.69 |
| `form ends` | 183 | The ends of one form at a node. | 1.1.68.69 |
| `met ends` | 188 | The ends of the modules the scope sees: the smaller of the two maps walked in the order of its keys, the other searched (min(a, b) · log). | 1.1.68.69 |
| `put before` | 194 | The symbols put in front of the list, the last first, so that one reverse at the end keeps their order. | 1.1.68.69 |
| `seen of` | 198 | The ends of a module put before the list when the scope sees the module. | 1.1.68.69 |
| `ends of` | 204 | The ends of a module the scope sees put before the list when the node has some. | 1.1.68.69 |
| `any key in` | 210 | Whether a key of the first map is in the second, the first walked from its root. | 1.1.68.69 |
| `readings` | 233 | Every reading from the first item, in the order the walk finds them: along a word before along a hole. |  |
| `operator ends` | 220 | The symbols the scope sees for an operator, at the end of its template below the root of the operators, of every tier (stage 5 chooses among them by the types, FR-COMP-030); none when no module declares it. | 1.1.68.71 |
| `path end` | 225 | The node at the end of a template from a node, by its edges; none when an edge is missing. | 1.1.68.71 |
| `walk` | 238 | From node n at item i, having used `words` words and made `fills` (the last first): the readings that end here, then those along the word edge of the item and along the hole edge. |  |
| `ended` | 246 | The readings that end at node n, one for each form the scope sees there. |  |
| `end of form` | 249 | A reading when the scope sees a symbol of that form at the node (`sees end`). |  |
| `along word` | 255 | A bare word goes along the edge of its word. |  |
| `along hole` | 263 | An operand goes along the hole edge: a value or a local is one item; a bare word starts the names written whole from it, each one fill. |  |
| `along operand` | 268 | An operand along the hole edge: a value, a local, or each name written whole from a bare word. |  |
| `Spelled` | 278 | A name written whole: from item i, word edges only, ending on a symbol the scope sees by its template; each end with the items after it. |  |
| `along spelled` | 280 | The walk after a name written whole. |  |
| `spelled names` | 283 | The names written whole from an item, word edges only. |  |
| `spelled on` | 290 | The walk of a name written whole, one edge on. |  |
| `spelled here` | 295 | The end at node n, when the name has a word and the scope sees a symbol of its plain form there. |  |
