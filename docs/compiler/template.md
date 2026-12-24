# src/main/ridgun/lib/front/meaning/template.ridgun: function reference

The trie of templates of stage 3c (04, the trie of templates; 10 §3; 1.1.68.67, 08 step 2d, TASK-0189): one trie for the program, a walk that sees the symbols of the modules of its scope (A55), and `readings`, the pure search of 10 §3. The decisions are ASSUMPTIONS A55, A58 and A59.

**What a walk sees, twice** (ADR-0028 rule 4; FINDINGS E783). The word of a module goes with the name that follows it: that name
is looked for in the module alone. What it is given is no part of that name, so it is read as anywhere else, by the
scope. A trie therefore holds two sights (`trie_sight`, `trie_inner`): the walk goes on in the second as soon as it
enters an operand (`operand trie`). They are one for a name with no module before it. With one sight for both, a
constructor or a name of no operand given after the word of a module was looked for in that module and refused; to
look again in the scope when the module has no such name would have let the module hide a name of the scope that
the writer meant.

| Function or type | Line | What it does | Notes |
|---|---|---|---|
| `Placed` | 29 | A symbol whose template ends at a node: the symbol, its kind, its module, and whether it was entered by its subject form. |  |
| `TrieNode` | 34 | A node: its edges by word, its edge for a hole, its edge for a hole that takes the rest, the symbols that end there by their plain form and by their subject form, and the modules with a template through it. | 1.1.68.79: `node_rest` |
| `Below` | 38 | The modules with a template that goes through a node or ends there, and how many they are: whether the scope sees a name that begins with a path is the smaller of the two maps walked (`sees below`). | 1.1.68.74 |
| `Ends` | 43 | The symbols that end at a node in one form, by the number of their module, the last entered first, and how many modules have one. A scope meets them by its modules (`met ends`): the work is the smaller of the two, whatever the number of modules that declare one name (FR-COMP-047). | 1.1.68.69 |
| `Templates` | 47 | The templates of a program: the nodes by number, node 0 the root, and the number the next node gets. |  |
| `TrieSight` | 51 | What a walk sees of the templates: the symbols of the modules in `tsg_seen` and no other, and how many modules that is; of those, the symbols a nearer tier hides are not seen (`tsg_hidden`). | 1.1.68.165 |
| `Trie` | 56 | The templates with what is seen of them, for the name being read and for the names its operands start with. | 1.1.68.178: the second. |
| `seen alike` | 59 | The trie of a name and its operands seen alike. | 1.1.68.165 |
| `operand trie` | 63 | The trie an operand is read in, from that of the name it is given to. | 1.1.68.165 |
| `NameRow` | 67 | A symbol with the template it is entered by, or what is left of that template below a node. | 1.1.68.169 |
| `TrieEnd` | 71 | Where a reading ends: the node, and whether the symbols it reads there were entered by their subject form (then the first fill is the first operand of the template). |  |
| `Item` | 76 | An item of a row, as a walk reads it: a word that may be a word of a name (and whether a local has its spelling), or anything else. | 1.1.68.84: and the words of a name in parentheses (`Closed`) |
| `Fill` | 83 | What fills a hole: item i; the name written in the items i to j, with the number of its operands left open; the items from i to the end, for a hole that takes the rest. | 1.1.68.76: operands open (A87); 1.1.68.79: `FillRest`; 1.1.68.84: and a call with its fills (`FillCall`) |
| `Reading` | 89 | A path from the first item to a node where the scope sees a symbol: where it ends, the number of words of the name it used, the fills of its holes in the order of the path, the item after it, and the holes at its end no item fills (`unwritten`: a call whose last operands are not written; with no fill, the name given as a value). | 1.1.68.112: `unwritten` |
| `templates made` | 97 | The templates of the rows given, in their order: the names below the first root in every form they are read by, the operators below the second by their own; and the names by their kind and words. The trie is made at once from all of them, so each node is written once, whole: a trie that takes them one after another writes every node a template goes through again for each. | 1.1.68.169 |
| `row sorted` | 104 | — | 1.1.68.169 |
| `no templates` | 109 | The templates with their two roots alone. | 1.1.68.71: the root of the operators. |
| `root of names` | 115 | The root of the templates of names: every reading starts here. | 1.1.68.71 |
| `operators root` | 118 | The root of the templates of operators (declare, `is operator template`): no reading of a name starts here, so a word operator is never a name by its own template (ASSUMPTIONS A77, A78). | 1.1.68.71 |
| `empty node` | 121 | A node with no edge and no end. | 1.1.68.69 |
| `name entered` | 126 | A symbol with its template, as it is entered. A module is named by a word in front of a name (ADR-0028), and a template of no words names nothing: neither is entered. | 1.1.68.169 |
| `named in` | 134 | A name by its kind and its words, whatever holes its template has (ADR-0031 rules 4 and 5); the signs of operators are marks, no words of a name. | 1.1.68.148 |
| `name kind` | 137 | The kind of a name as a word of its key: a type, a field, any other name. | 1.1.68.148 |
| `shared names` | 143 | The names more than one module declares, each the group of its symbols. | 1.1.68.148 |
| type `SharedName` | 147 | A name several modules declare, in one of them: the number of its group, its symbol. | next |
| `shared by module` | 149 | The shared names of each module (FINDINGS E593). | next |
| `several modules` | 152 | A group whose symbols are declared by more than one module. | 1.1.68.148 |
| `row forms` | 160 | A template, then its subject form or its form with the words first when it has one, put in front of those before it. The form with the words first fills its holes in the order of the template, so it is entered as the plain one. | 1.1.68.169 |
| `name first form` | 170 | The first hole moved after the words that follow it: `_ map _` as `map _ _` (FR-COMP-014 point 1: `map xs f` is `xs map f`); none when the template does not begin with a hole followed by a word. | 1.1.68.84 |
| `words then hole` | 175 | The words at the front of the rest, then the hole, then the rest. | 1.1.68.84 |
| `subject form` | 181 | The first hole moved to the front; none when the template starts with a hole or has none. A hole that takes the rest gives its first operand and keeps what follows. | 1.1.68.79: `Rest` |
| `without first hole` | 189 | The template without its first hole, the words before it in order; a hole that takes the rest stays. | 1.1.68.79: `Rest` |
| `Branch` | 199 | What goes on from a node: the symbols that end there, the first entered first; the templates along each edge without the slot of the edge, the first entered first; and the words that end a hole of several operands (`Pack`), for the node the hole leads to. | 1.1.68.169 |
| `branch grown` | 201 | — | 1.1.68.169 |
| `pack ended` | 208 | — | 1.1.68.169 |
| `node made` | 213 | Node n and every node after it, from the templates that go through it, the last entered first. | 1.1.68.169 |
| `word made` | 223 | — | 1.1.68.169 |
| `edge made` | 227 | The node a hole leads to, when a template goes on by it. | 1.1.68.169 |
| `child made` | 231 | — | 1.1.68.169 |
| `ends made` | 234 | — | 1.1.68.169 |
| `below made` | 237 | — | 1.1.68.169 |
| `node of` | 240 | A node by its number; a number with no node is the empty node. |  |
| `edge of` | 245 | The edge of a slot from a node, if made: by word, the hole, the rest. | 1.1.68.79: `Rest` |
| `ends put` | 251 | One more symbol in the ends of its module; the count grows with a module that had none. | 1.1.68.69 |
| `below with` | 256 | The modules below a node with one more. | 1.1.68.74 |
| `seen ends` | 264 | The symbols the scope sees at a node, of one form: by their modules in the order of their numbers. | 1.1.68.69: was a filter over every symbol of the node (E101). |
| `sees end` | 339 | Whether the scope sees a symbol at a node, of one form: the smaller map walked from its root, stopping at the first key the other has. | 1.1.68.69; 1.1.68.148 |
| `meets module` | 349 | Whether the scope sees a module with a symbol at a node: the smaller map walked, stopping at the first key the other has. | 1.1.68.148 |
| `unhidden met` | 345 | With names hidden, whether a symbol of the modules met is not hidden. | 1.1.68.148 |
| `ends of words` | 271 | The ends the scope sees whose templates have all their words among the words of the items, the word of the fault one of them, and a word not at its place; from both roots (design 10 §6, A89). | 1.1.68.77 |
| `Order` | 277 | A walk of `ends of words`: the words left, the words of the items from its depth, whether it used the word of the fault, whether a word is not at its place. | 1.1.68.77 |
| `ends by words` | 279 | The walk from a node: its end, its hole edge, and an edge for each distinct word left. | 1.1.68.77 |
| `word edge ends` | 288 | The walk along the edge of one word, when the node has it. | 1.1.68.77 |
| `word end` | 294 | The plain end at a node when the walk used the word of the fault and moved a word, and the scope sees a symbol there. | 1.1.68.77 |
| `words going on` | 301 | The words that go on, in a name the scope sees, from a first word `w`: what may follow `w` where the words after it read no name (`cpu` and the instructions of the processors). |  |
| `reaches seen` | 307 | Whether a node or a node after it ends a name the scope sees. |  |
| `edge reaches` | 313 | — |  |
| `edge word` | 316 | — |  |
| `hole reaches` | 319 | — |  |
| `less one` | 323 | A list of words without the first occurrence of one. | 1.1.68.77; 1.1.68.79: named so, not as `one less` of sigs |
| `item words` | 330 | The words of the items, in their order. | 1.1.68.77; 1.1.68.84: the words of a name in parentheses |
| `sees below` | 355 | Whether the scope sees a symbol whose template goes through a node or ends there. | 1.1.68.74 |
| `starts a name` | 362 | Whether the scope sees a name that begins with the word, or that takes a value before it: the test of the scope for a word of a subscript (`a_ij` is a name when one reads it). | 1.1.68.98, ASSUMPTIONS A100 |
| `begin a name` | 368 | Whether the scope sees a name that begins with these words. | 1.1.68.142 |
| `is a name whole` | 375 | Whether the scope sees a name whose words are these, written whole: the path of its words, then holes only, to an end it sees (the step of an agent). | 1.1.68.142 |
| `is a name alone` | 381 | Whether the scope sees a name that is these words alone, with no hole. | 1.1.68.152 |
| `ends after holes` | 386 | The walk of `is a name whole` past the holes. | 1.1.68.142 |
| `word unknown` | 399 | Whether the scope sees a name whose template begins with a hole and then the word, by its plain or its subject form: a function, an operator or a field that takes the value written before the word as its first operand (FR-COMP-014 point 3, `pipe form`). No name of the scope starts with the word, and none takes an operand before it. |  |
| `takes subject` | 402 | Whether the scope sees a name whose template begins with a hole and then the word, by its plain or its subject form: a function, an operator or a field that takes the value written before the word as its first operand (FR-COMP-014 point 3, `pipe form`). | 1.1.68.74 |
| `form ends` | 407 | The ends of one form at a node. | 1.1.68.69 |
| `met ends` | 413 | The ends of the modules the scope sees: the smaller of the two maps walked in the order of its keys, the other searched (min(a, b) · log). | 1.1.68.69; 1.1.68.148 |
| `modules met` | 416 | The ends of the modules the scope sees: the smaller of the two maps walked in the order of its keys, the other searched. | 1.1.68.148 |
| `unhidden` | 421 | The ends but those a nearer tier hides. | 1.1.68.148 |
| `put before` | 426 | The symbols put in front of the list, the last first, so that one reverse at the end keeps their order. | 1.1.68.69 |
| `seen of` | 430 | The ends of a module put before the list when the scope sees the module. | 1.1.68.69 |
| `ends of` | 436 | The ends of a module the scope sees put before the list when the node has some. | 1.1.68.69 |
| `any key in` | 442 | Whether a key of the first map is in the second, the first walked from its root. | 1.1.68.69 |
| `operator ends` | 452 | The symbols the scope sees for an operator, at the end of its template below the root of the operators, of every tier (stage 5 chooses among them by the types, FR-COMP-030); none when no module declares it. | 1.1.68.71 |
| `path end` | 457 | The node at the end of a template from a node, by its edges; none when an edge is missing. | 1.1.68.71 |
| `readings from` | 467 | Every reading from a first item given apart from the items after it, each with a word that is not a local (`own word`). Nothing ends at the root. | 1.1.68.75; 1.1.68.78: a word not a local (ADR-0031 rules 1, 3; FINDINGS E107); 1.1.68.84: a name in parentheses first by its words |
| `own word` | 472 | Whether a reading has a word that is not a local: the locals are the first tier, and a name takes a local as a word only when it is longer than its locals (ADR-0031 rules 1 and 3). | 1.1.68.78 |
| `own word from` | 475 | The items from place p to the end of the reading: one a word, not filled, not a local. | 1.1.68.78 |
| `covered` | 481 | Whether a fill takes the item at a place. | 1.1.68.78 |
| `fill covers` | 484 | The places one fill takes: its item, or the items of a name written whole. | 1.1.68.78; 1.1.68.79: the rest; 1.1.68.84: a call |
| `named at` | 492 | Whether the item at place p is a name, of the first and those after it. | 1.1.68.174 |
| `named item` | 496 | A bare word that is not a local. | 1.1.68.78; 1.1.68.84: a name in parentheses |
| `walk` | 504 | From node n at item i, having used `words` words and made `fills` (the last first): the readings that end here, then those along the word edge of the item and along the hole edge. | 1.1.68.79: along the edge of the rest; 1.1.68.84: a call with its last operands not written (`open tail`) |
| `walk holes` | 513 | The walk with no word edge for the item at i: the words of a name in parentheses are whole, and the words of a name in a hole were walked already. | 1.1.68.84 |
| `open tail` | 525 | The items have ended where no symbol ends: the ends along hole edges only, with the number of holes left open. After a fill, a call whose last operands are not written (`map double [1, 2]`, FR-COMP-014 point 1); with no fill, the name given as a value, as it is in a hole (`open ends`, design 10 §1): `k = double`, `(double)`. Up to 1.1.68.111 it gave nothing with no fill, so a name standing alone with its operands open was read by no name. | 1.1.68.84; 1.1.68.112: with no fill too |
| `open tails` | 530 | The walk of `open tail` along hole edges to the first node where a symbol ends, counting the holes it passes. | 1.1.68.84; 1.1.68.112: counts the holes |
| `any end` | 537 | Whether the scope sees a symbol of either form at a node: a call there is whole. | 1.1.68.84 |
| `along rest` | 542 | A hole that takes the rest: the items from i to the end, none or more, the last of its template; how many the signature asks is checked by stage 5 (A93). | 1.1.68.79 |
| `ended` | 548 | The readings that end at node n, one for each form the scope sees there, with the holes left open. | 1.1.68.112: the holes left open |
| `end of form` | 551 | A reading when the scope sees a symbol of that form at the node (`sees end`), with the holes left open. |  |
| `along word` | 559 | A bare word goes along the edge of its word; the words of a name in parentheses along theirs, all of them, and only before any word of the template: a word in parentheses is never a word of a longer name (ADR-0031 rule 3; `not (empty) xs` is `not` of `(empty) xs`). | 1.1.68.84: the words of a name in parentheses, all of them; 1.1.68.121 |
| `along hole` | 575 | An operand goes along the hole edge: a value or a local is one item; a bare word after the first item starts the names written whole from it, each one fill. A name written whole at the first item is the head of its segment (FR-COMP-014 point 1, ASSUMPTIONS A82). |  |
| `packed operands` | 585 | A hole that takes several operands: from item i, k of them so far, each a value or a local, up to a word that ends the hole at node h (`node_packs`); one is read as the operand of any hole. `items`: those after the k. The item in hand is never put back in front of them: a list with a new first element is a copy, and a row of n names would make n of them. |  |
| `plain operand` | 591 | — |  |
| `along operand` | 596 | An operand along the hole edge: a value, a local, or each name written whole from a bare word after the first item; a name written whole at the first item is the head of its segment, and a name after it takes its value by the reading of the rest (FR-COMP-014 point 1). | 1.1.68.75: no whole name at the first item (ASSUMPTIONS A82).; 1.1.68.84: a name in parentheses one item; a name after the first item with its operands or as a value (`spelled fills`); each fill extended by `fill made` |
| `fill made` | 612 | A hole filled: where the call is not whole at the node after the hole, a name written next that takes a value before it takes the fill (`map xs inc` is `map (inc xs)`); where it is whole, the name takes the call, read after it (`f x g y`, `xs map f filter g`). A word of the template there comes first (ADR-0031 rule 2). | 1.1.68.84 |
| `extended fill` | 617 | The calls that take a fill as their first operand, when the call of the hole is not whole and the next word takes a value before it. | 1.1.68.84 |
| `takes value` | 624 | Whether a word takes the value before it at a node: a name of the scope takes it as its first operand, and the template there has no edge for the word. | 1.1.68.84 |
| `subject fills` | 629 | The calls of the names written next that take the fill as their first operand, each extended again. | 1.1.68.84 |
| `subject fill` | 634 | One of them, as a fill with the items after it. | 1.1.68.84 |
| `fill start` | 639 | The place of the first item of a fill. | 1.1.68.84 |
| `Spelled` | 647 | A name written whole: from item i, word edges only, ending on a symbol the scope sees by its template; each end with the items after it. | 1.1.68.84: a fill made from a name written whole |
| `along spelled` | 649 | The walk after a name written whole. | 1.1.68.84: by `fill made` |
| `spelled fills` | 659 | The fills of a name written whole after the first item: with its operands when the item after its words can be one (`plus double 3 4` is `plus (double 3) 4`, FR-COMP-014 point 1), else as a value (A87). | 1.1.68.84 |
| `WordPath` | 665 | A run of words of a name: the node after them, the items after them, the item they end before. | 1.1.68.84 |
| `spelled paths` | 667 | Each run of words of a name from an item that has a word not a local (ADR-0031 rules 1 and 3). | 1.1.68.84 |
| `spelled path fills` | 682 | The fills of one run: the calls of its name with the operands after it (`operand calls`), else the name as a value (`open ends`). | 1.1.68.84 |
| `operand calls` | 689 | The calls of a name from a node with one operand or more after it, read by the walk, which keeps only the ends the scope sees: a template of a module not seen decides nothing (ADR-0031 rule 1). | 1.1.68.84 |
| `call fill` | 694 | A reading of a name with its operands as a fill, with the items after it. | 1.1.68.84 |
| `operand next` | 701 | Whether the item after the words of a name can be its operand (design 04, reading one row, point 2): a value, a local, a name in parentheses, or a word that begins a name the scope sees and that no name takes as the value before it; a word that begins no name is a word of a template around them (`x again inc by inc`, `map double in m_ij`), so the name before it is a value. | 1.1.68.84; 1.1.68.144 |
| `open ends` | 709 | The ends from a node along hole edges only, counting the holes left open. | 1.1.68.76 |
| `open end` | 716 | A name written whole that the scope sees at a node of its plain form, with its operands open. | 1.1.68.76 |
