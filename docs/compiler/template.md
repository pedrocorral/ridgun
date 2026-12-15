# src/main/ridgun/lib/front/meaning/template.ridgun: function reference

The trie of templates of stage 3c (04, the trie of templates; 10 §3; 1.1.68.67, 08 step 2d, TASK-0189): one trie for the program, a walk that sees the symbols of the modules of its scope (A55), and `readings`, the pure search of 10 §3. The decisions are ASSUMPTIONS A55, A58 and A59.

| Function or type | Line | What it does | Notes |
|---|---|---|---|
| `Placed` | 27 | A symbol whose template ends at a node: the symbol, its kind, its module, and whether it was entered by its subject form. |  |
| `TrieNode` | 31 | A node: its edges by word, its edge for a hole, its edge for a hole that takes the rest, the symbols that end there by their plain form and by their subject form, and the modules with a template through it. | 1.1.68.79: `node_rest` |
| `Below` | 35 | The modules with a template that goes through a node or ends there, and how many they are: whether the scope sees a name that begins with a path is the smaller of the two maps walked (`sees below`). | 1.1.68.74 |
| `Ends` | 40 | The symbols that end at a node in one form, by the number of their module, the last entered first, and how many modules have one. A scope meets them by its modules (`met ends`): the work is the smaller of the two, whatever the number of modules that declare one name (FR-COMP-047). | 1.1.68.69 |
| `Templates` | 43 | The templates of a program: the nodes by number, node 0 the root, and the number the next node gets. |  |
| `Trie` | 47 | The templates as a walk sees them: the symbols of the modules in `trie_seen` and no other, and how many modules that is. | 1.1.68.69: the count. |
| `TrieEnd` | 51 | Where a reading ends: the node, and whether the symbols it reads there were entered by their subject form (then the first fill is the first operand of the template). |  |
| `Item` | 55 | An item of a row, as a walk reads it: a word that may be a word of a name (and whether a local has its spelling), or anything else. |  |
| `Fill` | 58 | What fills a hole: item i; the name written in the items i to j, with the number of its operands left open; the items from i to the end, for a hole that takes the rest. | 1.1.68.76: operands open (A87); 1.1.68.79: `FillRest` |
| `Reading` | 62 | A path from the first item to a node where the scope sees a symbol: where it ends, the number of words of the name it used, the fills of its holes in the order of the path, the item after it. |  |
| `no templates` | 66 | The templates with their two roots alone. | 1.1.68.71: the root of the operators. |
| `names root` | 72 | The root of the templates of names: every reading starts here. | 1.1.68.71 |
| `operators root` | 75 | The root of the templates of operators (declare, `is operator template`): no reading of a name starts here, so a word operator is never a name by its own template (ASSUMPTIONS A77, A78). | 1.1.68.71 |
| `empty node` | 78 | A node with no edge and no end. | 1.1.68.69 |
| `type templates` | 85 | The templates of the types, in the order of the rows: the template of a type is its name, whole at 3b, and stage 3d reads the names of types by them. Every other row but the modules enters at 3d, when its holes are known (`signed templates`, front/meaning/sigs; A62). | 1.1.68.68: was `templates of`, every row. |
| `templates from` | 88 | The rows from k on, each entered. |  |
| `templates row` | 93 | A row, when it has one. |  |
| `enter kind` | 99 | A row of any kind but a module; an operator's template below the root of the operators, with no subject form. | 1.1.68.71 |
| `enter forms` | 106 | A template, and its subject form when it has one. |  |
| `subject form` | 115 | The first hole moved to the front; none when the template starts with a hole or has none. A hole that takes the rest gives its first operand and keeps what follows. | 1.1.68.79: `Rest` |
| `without first hole` | 122 | The template without its first hole, the words before it in order; a hole that takes the rest stays. | 1.1.68.79: `Rest` |
| `add template` | 129 | One template from the root: each slot an edge, made when the node has none; the symbol at the end. |  |
| `add from` | 132 | One slot after another from node n, each node with the module of the template; the symbol at the last node. | 1.1.68.74: the modules below. |
| `add along` | 135 | One slot of a template after the other, each node with the module of the template. | 1.1.68.74 |
| `node of` | 141 | A node by its number; a number with no node is the empty node. |  |
| `edge of` | 146 | The edge of a slot from a node, if made: by word, the hole, the rest. | 1.1.68.79: `Rest` |
| `new edge` | 152 | A new node, number `tpl_next`, at the end of an edge of node n. |  |
| `joined edge` | 158 | A node with one more edge. | 1.1.68.79: `Rest` |
| `node with end` | 163 | A node with one more symbol that ends there. |  |
| `node ended` | 169 | A node with one more symbol, in the ends of its form. | 1.1.68.69 |
| `ends put` | 174 | One more symbol in the ends of its module; the count grows with a module that had none. | 1.1.68.69 |
| `below put` | 180 | A node with the module of a template that goes through it. | 1.1.68.74 |
| `below with` | 185 | The modules below a node with one more. | 1.1.68.74 |
| `sym number of` | 190 | The number of a symbol. | 1.1.68.69 |
| `seen ends` | 196 | The symbols the scope sees at a node, of one form: by their modules in the order of their numbers. | 1.1.68.69: was a filter over every symbol of the node (E101). |
| `sees end` | 259 | Whether the scope sees a symbol at a node, of one form: the smaller map walked from its root, stopping at the first key the other has. | 1.1.68.69 |
| `ends of words` | 203 | The ends the scope sees whose templates have all their words among the words of the items, the word of the fault one of them, and a word not at its place; from both roots (design 10 §6, A89). | 1.1.68.77 |
| `Order` | 210 | A walk of `ends of words`: the words left, the words of the items from its depth, whether it used the word of the fault, whether a word is not at its place. | 1.1.68.77 |
| `ends by words` | 212 | The walk from a node: its end, its hole edge, and an edge for each distinct word left. | 1.1.68.77 |
| `word edge ends` | 221 | The walk along the edge of one word, when the node has it. | 1.1.68.77 |
| `word end` | 227 | The plain end at a node when the walk used the word of the fault and moved a word, and the scope sees a symbol there. | 1.1.68.77 |
| `first place` | 232 | The word of the item at the depth of the walk; nothing past the items. | 1.1.68.77 |
| `distinct words` | 236 | Each word of a list once. | 1.1.68.77 |
| `less one` | 242 | A list of words without the first occurrence of one. | 1.1.68.77; 1.1.68.79: named so, not as `one less` of sigs |
| `item words` | 249 | The words of the items, in their order. | 1.1.68.77 |
| `item place` | 254 | The word of an item; nothing for a value. | 1.1.68.77 |
| `sees below` | 266 | Whether the scope sees a symbol whose template goes through a node or ends there. | 1.1.68.74 |
| `takes subject` | 275 | Whether the scope sees a name whose template begins with a hole and then the word, by its plain or its subject form: a function, an operator or a field that takes the value written before the word as its first operand (FR-COMP-014 point 3, `pipe form`). | 1.1.68.74 |
| `form ends` | 280 | The ends of one form at a node. | 1.1.68.69 |
| `met ends` | 285 | The ends of the modules the scope sees: the smaller of the two maps walked in the order of its keys, the other searched (min(a, b) · log). | 1.1.68.69 |
| `put before` | 291 | The symbols put in front of the list, the last first, so that one reverse at the end keeps their order. | 1.1.68.69 |
| `seen of` | 295 | The ends of a module put before the list when the scope sees the module. | 1.1.68.69 |
| `ends of` | 301 | The ends of a module the scope sees put before the list when the node has some. | 1.1.68.69 |
| `any key in` | 307 | Whether a key of the first map is in the second, the first walked from its root. | 1.1.68.69 |
| `operator ends` | 317 | The symbols the scope sees for an operator, at the end of its template below the root of the operators, of every tier (stage 5 chooses among them by the types, FR-COMP-030); none when no module declares it. | 1.1.68.71 |
| `path end` | 322 | The node at the end of a template from a node, by its edges; none when an edge is missing. | 1.1.68.71 |
| `readings` | 330 | Every reading from the first item, in the order the walk finds them: along a word before along a hole. |  |
| `readings from` | 336 | Every reading from a first item given apart from the items after it, each with a word that is not a local (`own word`). Nothing ends at the root. | 1.1.68.75; 1.1.68.78: a word not a local (ADR-0031 rules 1, 3; FINDINGS E107) |
| `own word` | 341 | Whether a reading has a word that is not a local: the locals are the first tier, and a name takes a local as a word only when it is longer than its locals (ADR-0031 rules 1 and 3). | 1.1.68.78 |
| `own word from` | 344 | The items from place p to the end of the reading: one a word, not filled, not a local. | 1.1.68.78 |
| `covered` | 350 | Whether a fill takes the item at a place. | 1.1.68.78 |
| `fill covers` | 353 | The places one fill takes: its item, or the items of a name written whole. | 1.1.68.78; 1.1.68.79: the rest |
| `item at` | 358 | The item at a place, the first given apart. | 1.1.68.78 |
| `named item` | 362 | A bare word that is not a local. | 1.1.68.78 |
| `walk` | 368 | From node n at item i, having used `words` words and made `fills` (the last first): the readings that end here, then those along the word edge of the item and along the hole edge. | 1.1.68.79: along the edge of the rest |
| `along rest` | 377 | A hole that takes the rest: the items from i to the end, none or more, the last of its template; how many the signature asks is checked by stage 5 (A93). | 1.1.68.79 |
| `ended` | 383 | The readings that end at node n, one for each form the scope sees there. |  |
| `end of form` | 386 | A reading when the scope sees a symbol of that form at the node (`sees end`). |  |
| `along word` | 392 | A bare word goes along the edge of its word. |  |
| `along hole` | 403 | An operand goes along the hole edge: a value or a local is one item; a bare word after the first item starts the names written whole from it, each one fill. A name written whole at the first item is the head of its segment (FR-COMP-014 point 1, ASSUMPTIONS A82). |  |
| `along operand` | 408 | An operand along the hole edge: a value, a local, or each name written whole from a bare word after the first item; a name written whole at the first item is the head of its segment, and a name after it takes its value by the reading of the rest (FR-COMP-014 point 1). | 1.1.68.75: no whole name at the first item (ASSUMPTIONS A82). |
| `Spelled` | 419 | A name written whole: from item i, word edges only, ending on a symbol the scope sees by its template; each end with the items after it. |  |
| `along spelled` | 421 | The walk after a name written whole. |  |
| `spelled names` | 425 | The names written whole from an item, word edges only; `own`: whether a word so far is not a local. | 1.1.68.78: `own` (E107) |
| `spelled on` | 432 | The walk of a name written whole, one edge on. |  |
| `spelled here` | 439 | The ends of a name written whole at node n, when it has a word not a local: a symbol of its plain form there (no operand), or after hole edges only (operands open). | 1.1.68.76: A87; 1.1.68.78: a word not a local (E107) |
| `open ends` | 445 | The ends from a node along hole edges only, counting the holes left open. | 1.1.68.76 |
| `open end` | 452 | A name written whole that the scope sees at a node of its plain form, with its operands open. | 1.1.68.76 |
