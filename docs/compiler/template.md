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
| `Templates` | 49 | The templates of a program: the nodes by number, node 0 the root, and the number the next node gets. |  |
| `TrieSight` | 53 | What a walk sees of the templates: the symbols of the modules in `tsg_seen` and no other, and how many modules that is; of those, the symbols a nearer tier hides are not seen (`tsg_hidden`). | 1.1.68.165 |
| `Trie` | 58 | The templates with what is seen of them, for the name being read and for the names its operands start with. | 1.1.68.178: the second. |
| `seen alike` | 61 | The trie of a name and its operands seen alike. | 1.1.68.165 |
| `operand trie` | 65 | The trie an operand is read in, from that of the name it is given to. | 1.1.68.165 |
| `NameRow` | 69 | A symbol with the template it is entered by, or what is left of that template below a node. | 1.1.68.169 |
| `TrieEnd` | 73 | Where a reading ends: the node, and whether the symbols it reads there were entered by their subject form (then the first fill is the first operand of the template). |  |
| `Item` | 78 | An item of a row, as a walk reads it: a word that may be a word of a name (and whether a local has its spelling), or anything else. | 1.1.68.84: and the words of a name in parentheses (`Closed`) |
| `Fill` | 85 | What fills a hole: item i; the name written in the items i to j, with the number of its operands left open; the items from i to the end, for a hole that takes the rest. | 1.1.68.76: operands open (A87); 1.1.68.79: `FillRest`; 1.1.68.84: and a call with its fills (`FillCall`) |
| `Reading` | 91 | A path from the first item to a node where the scope sees a symbol: where it ends, the number of words of the name it used, the fills of its holes in the order of the path, the item after it, and the holes at its end no item fills (`unwritten`: a call whose last operands are not written; with no fill, the name given as a value). | 1.1.68.112: `unwritten` |
| `templates made` | 99 | The templates of the rows given, in their order: the names in every form they are read by, the operators by their own; and the names by their kind and words. Each tree is made at once from all of its templates, the nodes after a node before it, so each is written once, whole: a trie that takes them one after another writes every node a template goes through again for each. | 1.1.68.169 |
| `row sorted` | 105 | — | 1.1.68.169 |
| `no templates` | 110 | The templates with their two roots alone. | 1.1.68.71: the root of the operators. |
| `name entered` | 115 | A symbol with its template, as it is entered. A module is named by a word in front of a name (ADR-0028), and a template of no words names nothing: neither is entered. | 1.1.68.169 |
| `named in` | 123 | A name by its kind and its words, whatever holes its template has (ADR-0031 rules 4 and 5); the signs of operators are marks, no words of a name. | 1.1.68.148 |
| `name kind` | 126 | The kind of a name as a word of its key: a type, a field, any other name. | 1.1.68.148 |
| `shared names` | 132 | The names more than one module declares, each the group of its symbols. | 1.1.68.148 |
| type `SharedName` | 136 | A name several modules declare, in one of them: the number of its group, its symbol. | next |
| `shared by module` | 138 | The shared names of each module (FINDINGS E593). | next |
| `several modules` | 141 | A group whose symbols are declared by more than one module. | 1.1.68.148 |
| `row forms` | 149 | A template, then its subject form or its form with the words first when it has one, put in front of those before it. The form with the words first fills its holes in the order of the template, so it is entered as the plain one. | 1.1.68.169 |
| `name first form` | 159 | The first hole moved after the words that follow it: `_ map _` as `map _ _` (FR-COMP-014 point 1: `map xs f` is `xs map f`); none when the template does not begin with a hole followed by a word. | 1.1.68.84 |
| `words then hole` | 164 | The words at the front of the rest, then the hole, then the rest. | 1.1.68.84 |
| `subject form` | 170 | The first hole moved to the front; none when the template starts with a hole or has none. A hole that takes the rest gives its first operand and keeps what follows. | 1.1.68.79: `Rest` |
| `without first hole` | 178 | The template without its first hole, the words before it in order; a hole that takes the rest stays. | 1.1.68.79: `Rest` |
| `Branch` | 188 | What goes on from a node: the symbols that end there, the first entered first; the templates along each edge without the slot of the edge, the first entered first; and the words that end a hole of several operands (`Pack`), for the node the hole leads to. | 1.1.68.169 |
| `branch grown` | 190 | — | 1.1.68.169 |
| `pack ended` | 197 | — | 1.1.68.169 |
| `node made` | 202 | The node of the templates that go through it, the last entered first, with every node after it. | 1.1.68.169 |
| `word made` | 210 | — | 1.1.68.169 |
| `edge made` | 214 | The node a hole leads to, when a template goes on by it. | 1.1.68.169 |
| `ends made` | 218 | — | 1.1.68.169 |
| `below made` | 221 | — | 1.1.68.169 |
| `edge of` | 224 | The edge of a slot from a node, if made: by word, the hole, the rest. | 1.1.68.79: `Rest` |
| `ends put` | 230 | One more symbol in the ends of its module; the count grows with a module that had none. | 1.1.68.69 |
| `below with` | 235 | The modules below a node with one more. | 1.1.68.74 |
| `seen ends` | 243 | The symbols the scope sees at a node, of one form: by their modules in the order of their numbers. | 1.1.68.69: was a filter over every symbol of the node (E101). |
| `sees end` | 316 | Whether the scope sees a symbol at a node, of one form: the smaller map walked from its root, stopping at the first key the other has. | 1.1.68.69; 1.1.68.148 |
| `meets module` | 326 | Whether the scope sees a module with a symbol at a node: the smaller map walked, stopping at the first key the other has. | 1.1.68.148 |
| `unhidden met` | 322 | With names hidden, whether a symbol of the modules met is not hidden. | 1.1.68.148 |
| `ends of words` | 250 | The ends the scope sees whose templates have all their words among the words of the items, the word of the fault one of them, and a word not at its place; from both roots (design 10 §6, A89). | 1.1.68.77 |
| `Order` | 256 | A walk of `ends of words`: the words left, the words of the items from its depth, whether it used the word of the fault, whether a word is not at its place. | 1.1.68.77 |
| `ends by words` | 258 | The walk from a node: its end, its hole edge, and an edge for each distinct word left. | 1.1.68.77 |
| `word edge ends` | 266 | The walk along the edge of one word, when the node has it. | 1.1.68.77 |
| `word end` | 272 | The plain end at a node when the walk used the word of the fault and moved a word, and the scope sees a symbol there. | 1.1.68.77 |
| `words going on` | 279 | The words that go on, in a name the scope sees, from a first word `w`: what may follow `w` where the words after it read no name (`cpu` and the instructions of the processors). |  |
| `reaches seen` | 285 | Whether a node or a node after it ends a name the scope sees. |  |
| `edge reaches` | 290 | — |  |
| `edge word` | 293 | — |  |
| `hole reaches` | 296 | — |  |
| `less one` | 300 | A list of words without the first occurrence of one. | 1.1.68.77; 1.1.68.79: named so, not as `one less` of sigs |
| `item words` | 307 | The words of the items, in their order. | 1.1.68.77; 1.1.68.84: the words of a name in parentheses |
| `sees below` | 332 | Whether the scope sees a symbol whose template goes through a node or ends there. | 1.1.68.74 |
| `starts a name` | 339 | Whether the scope sees a name that begins with the word, or that takes a value before it: the test of the scope for a word of a subscript (`a_ij` is a name when one reads it). | 1.1.68.98, ASSUMPTIONS A100 |
| `begin a name` | 345 | Whether the scope sees a name that begins with these words. | 1.1.68.142 |
| `is a name whole` | 352 | Whether the scope sees a name whose words are these, written whole: the path of its words, then holes only, to an end it sees (the step of an agent). | 1.1.68.142 |
| `is a name alone` | 358 | Whether the scope sees a name that is these words alone, with no hole. | 1.1.68.152 |
| `ends after holes` | 363 | The walk of `is a name whole` past the holes. | 1.1.68.142 |
| `word unknown` | 375 | Whether the scope sees a name whose template begins with a hole and then the word, by its plain or its subject form: a function, an operator or a field that takes the value written before the word as its first operand (FR-COMP-014 point 3, `pipe form`). No name of the scope starts with the word, and none takes an operand before it. |  |
| `takes subject` | 378 | Whether the scope sees a name whose template begins with a hole and then the word, by its plain or its subject form: a function, an operator or a field that takes the value written before the word as its first operand (FR-COMP-014 point 3, `pipe form`). | 1.1.68.74 |
| `form ends` | 383 | The ends of one form at a node. | 1.1.68.69 |
| `met ends` | 389 | The ends of the modules the scope sees: the smaller of the two maps walked in the order of its keys, the other searched (min(a, b) · log). | 1.1.68.69; 1.1.68.148 |
| `modules met` | 392 | The ends of the modules the scope sees: the smaller of the two maps walked in the order of its keys, the other searched. | 1.1.68.148 |
| `unhidden` | 397 | The ends but those a nearer tier hides. | 1.1.68.148 |
| `put before` | 402 | The symbols put in front of the list, the last first, so that one reverse at the end keeps their order. | 1.1.68.69 |
| `seen of` | 406 | The ends of a module put before the list when the scope sees the module. | 1.1.68.69 |
| `ends of` | 412 | The ends of a module the scope sees put before the list when the node has some. | 1.1.68.69 |
| `any key in` | 418 | Whether a key of the first map is in the second, the first walked from its root. | 1.1.68.69 |
| `operator ends` | 428 | The symbols the scope sees for an operator, at the end of its template below the root of the operators, of every tier (stage 5 chooses among them by the types, FR-COMP-030); none when no module declares it. | 1.1.68.71 |
| `path end` | 433 | The node at the end of a template from a node, by its edges; none when an edge is missing. | 1.1.68.71 |
| `goes along` | 440 | Whether a template goes from a node along these edges. | 1.1.68.165 |
| `word below` | 446 | Whether a node after this one, or this one, has an edge for the word. | 1.1.68.165 |
| `word past` | 450 | Whether a node past the holes of this one has an edge for the word. | 1.1.68.165 |
| `readings from` | 457 | Every reading from a first item given apart from the items after it, each with a word that is not a local (`own word`). Nothing ends at the root. | 1.1.68.75; 1.1.68.78: a word not a local (ADR-0031 rules 1, 3; FINDINGS E107); 1.1.68.84: a name in parentheses first by its words |
| `own word` | 462 | Whether a reading has a word that is not a local: the locals are the first tier, and a name takes a local as a word only when it is longer than its locals (ADR-0031 rules 1 and 3). | 1.1.68.78 |
| `own word from` | 465 | The items from place p to the end of the reading: one a word, not filled, not a local. | 1.1.68.78 |
| `covered` | 471 | Whether a fill takes the item at a place. | 1.1.68.78 |
| `fill covers` | 474 | The places one fill takes: its item, or the items of a name written whole. | 1.1.68.78; 1.1.68.79: the rest; 1.1.68.84: a call |
| `named at` | 482 | Whether the item at place p is a name, of the first and those after it. | 1.1.68.174 |
| `named item` | 486 | A bare word that is not a local. | 1.1.68.78; 1.1.68.84: a name in parentheses |
| `walk` | 494 | From node n at item i, having used `words` words and made `fills` (the last first): the readings that end here, then those along the word edge of the item and along the hole edge. | 1.1.68.79: along the edge of the rest; 1.1.68.84: a call with its last operands not written (`open tail`) |
| `walk holes` | 503 | The walk with no word edge for the item at i: the words of a name in parentheses are whole, and the words of a name in a hole were walked already. | 1.1.68.84 |
| `open tail` | 515 | The items have ended where no symbol ends: the ends along hole edges only, with the number of holes left open. After a fill, a call whose last operands are not written (`map double [1, 2]`, FR-COMP-014 point 1); with no fill, the name given as a value, as it is in a hole (`open ends`, design 10 §1): `k = double`, `(double)`. Up to 1.1.68.111 it gave nothing with no fill, so a name standing alone with its operands open was read by no name. | 1.1.68.84; 1.1.68.112: with no fill too |
| `open tails` | 520 | The walk of `open tail` along hole edges to the first node where a symbol ends, counting the holes it passes. | 1.1.68.84; 1.1.68.112: counts the holes |
| `any end` | 527 | Whether the scope sees a symbol of either form at a node: a call there is whole. | 1.1.68.84 |
| `along rest` | 532 | A hole that takes the rest: the items from i to the end, none or more, the last of its template; how many the signature asks is checked by stage 5 (A93). | 1.1.68.79 |
| `ended` | 538 | The readings that end at node n, one for each form the scope sees there, with the holes left open. | 1.1.68.112: the holes left open |
| `end of form` | 541 | A reading when the scope sees a symbol of that form at the node (`sees end`), with the holes left open. |  |
| `along word` | 549 | A bare word goes along the edge of its word; the words of a name in parentheses along theirs, all of them, and only before any word of the template: a word in parentheses is never a word of a longer name (ADR-0031 rule 3; `not (empty) xs` is `not` of `(empty) xs`). | 1.1.68.84: the words of a name in parentheses, all of them; 1.1.68.121 |
| `along hole` | 565 | An operand goes along the hole edge: a value or a local is one item; a bare word after the first item starts the names written whole from it, each one fill. A name written whole at the first item is the head of its segment (FR-COMP-014 point 1, ASSUMPTIONS A82). |  |
| `packed operands` | 575 | A hole that takes several operands: from item i, k of them so far, each a value or a local, up to a word that ends the hole at node h (`node_packs`); one is read as the operand of any hole. `items`: those after the k. The item in hand is never put back in front of them: a list with a new first element is a copy, and a row of n names would make n of them. |  |
| `plain operand` | 581 | — |  |
| `along operand` | 586 | An operand along the hole edge: a value, a local, or each name written whole from a bare word after the first item; a name written whole at the first item is the head of its segment, and a name after it takes its value by the reading of the rest (FR-COMP-014 point 1). | 1.1.68.75: no whole name at the first item (ASSUMPTIONS A82).; 1.1.68.84: a name in parentheses one item; a name after the first item with its operands or as a value (`spelled fills`); each fill extended by `fill made` |
| `fill made` | 602 | A hole filled: where the call is not whole at the node after the hole, a name written next that takes a value before it takes the fill (`map xs inc` is `map (inc xs)`); where it is whole, the name takes the call, read after it (`f x g y`, `xs map f filter g`). A word of the template there comes first (ADR-0031 rule 2). | 1.1.68.84 |
| `extended fill` | 607 | The calls that take a fill as their first operand, when the call of the hole is not whole and the next word takes a value before it. | 1.1.68.84 |
| `takes value` | 614 | Whether a word takes the value before it at a node: a name of the scope takes it as its first operand, and the template there has no edge for the word. | 1.1.68.84 |
| `subject fills` | 619 | The calls of the names written next that take the fill as their first operand, each extended again. | 1.1.68.84 |
| `subject fill` | 624 | One of them, as a fill with the items after it. | 1.1.68.84 |
| `fill start` | 629 | The place of the first item of a fill. | 1.1.68.84 |
| `Spelled` | 637 | A name written whole: from item i, word edges only, ending on a symbol the scope sees by its template; each end with the items after it. | 1.1.68.84: a fill made from a name written whole |
| `along spelled` | 639 | The walk after a name written whole. | 1.1.68.84: by `fill made` |
| `spelled fills` | 649 | The fills of a name written whole after the first item: with its operands when the item after its words can be one (`plus double 3 4` is `plus (double 3) 4`, FR-COMP-014 point 1), else as a value (A87). | 1.1.68.84 |
| `WordPath` | 655 | A run of words of a name: the node after them, the items after them, the item they end before. | 1.1.68.84 |
| `spelled paths` | 657 | Each run of words of a name from an item that has a word not a local (ADR-0031 rules 1 and 3). | 1.1.68.84 |
| `spelled path fills` | 672 | The fills of one run: the calls of its name with the operands after it (`operand calls`), else the name as a value (`open ends`). | 1.1.68.84 |
| `operand calls` | 679 | The calls of a name from a node with one operand or more after it, read by the walk, which keeps only the ends the scope sees: a template of a module not seen decides nothing (ADR-0031 rule 1). | 1.1.68.84 |
| `call fill` | 684 | A reading of a name with its operands as a fill, with the items after it. | 1.1.68.84 |
| `operand next` | 691 | Whether the item after the words of a name can be its operand (design 04, reading one row, point 2): a value, a local, a name in parentheses, or a word that begins a name the scope sees and that no name takes as the value before it; a word that begins no name is a word of a template around them (`x again inc by inc`, `map double in m_ij`), so the name before it is a value. | 1.1.68.84; 1.1.68.144 |
| `open ends` | 699 | The ends from a node along hole edges only, counting the holes left open. | 1.1.68.76 |
| `open end` | 706 | A name written whole that the scope sees at a node of its plain form, with its operands open. | 1.1.68.76 |
