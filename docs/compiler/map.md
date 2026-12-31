# src/main/ridgun/lib/common/map.ridgun: function reference

Source: `src/main/ridgun/lib/common/map.ridgun` (module `keymap`, 1.1.68.24). It imports nothing. Every file of the compiler that keeps a table by a key imports it, with `import common.map`.

## (top of file)
The one map from a key to a value (02: `common/map`). Every table of the compiler kept by a key is this map.

Type declared here: `KeyMap K V = MapEmpty | MapNode Int K V (KeyMap K V) (KeyMap K V)`. The fields of a node are: height, key, value, left side, right side. The left side holds the keys below the key of the node (`<` on the keys); the right side the keys above it. The tree is kept level (an AVL tree): the heights of the two sides of a node differ by one at most.

The key is a text (`KeyMap String V`: a name; the sets and places of names of `names.md` stand on it) or a number (`KeyMap Int V`: a table by file, symbol or node number, 03 §1). A table by number is not a table by `int to str` of the number (01 D7).

- A search or an addition takes a number of steps that grows with the logarithm of the size, for any keys in any order of arrival.
- An addition gives a new map and the map before it stays as it was. It copies the path to its key: a walk that adds n keys holds n log n nodes at its peak (`tests/runtime/run-common.sh` measures 311 760 KB of peak for a map of 40 000 keys and the walk of `common/graph` over 40 000 nodes, and 2.1 times that for 80 000, 2026-12-13).
- A walk gives the keys in their order, whatever the order they were put in.

## The order of the keys (step 5 of 08)
The descents take the order of the keys (`ordered find`, `ordered with`, …): the order of a type
variable is not in its own body (ADR-0029), so a map by `Int` is read with `number before` (`key map
…`) and a map by `String` with `text before` (`text map …`). One descent for each operation, the
order a parameter: no copy of a descent for each type of key (FINDINGS E323).

## Why one map with the key as a parameter (1.1.68.24)
Up to 1.1.68.23 this was `RNameMap V` in `common/names`, with the key always a text. The design (02, 09 §2) asks for a map by text and a map by number. Two trees would be two copies of the search and of the balancing (law 7: no twins). The type of the key became a parameter; the order is the `<` of the key, which the language has for Int and String. Measured on 2026-12-13 with 200 000 text keys: the generic tree took 1 080 to 1 180 ms, the tree by text 1 085 to 1 110 ms: no cost found. Every use was renamed in the same change (`RNameMap V` to `KeyMap String V`, `name map …` to `key map …`): no second name stays.

## A missing key is `Nothing` (1.1.68.25)
In 1.1.68.24 the search took a value to give for a missing key (`key map get m k none`, and `key map find m k none` giving `(Bool, value)`): the form of the old `name map get`, made the search of every new part. 01 rule 5 says there is no default value: a key that a fault of the compiler left out gave the made-up value and the build went on, where it must stop with an internal error of the stage and its place. `common/graph` read the number of a node with 0 for a missing one, and 0 is a node. An implementation error of 1.1.68.24, seen by a review the same day.

Now the search gives `Maybe V` and asks for nothing. Each place that searches says what a missing key means there: a case of its own (a node not visited yet, a callee with no summary because it is a built-in), an error of the program, or an internal error. `key map has` walks the tree itself and builds no `Maybe`. Written over `key map find`, with the search that took a value, the compiler built itself in 33.0 s against 31.7 and 32.0 s (2026-12-13, two runs each): 3.5% slower, against FR-COMP-047 point 11, because a call of a function to itself is not opened where it stands and so its `Maybe` is made in a block.

Since 1.1.68.173 no search takes a value for a missing key: `key map get`, `text map get`, `ordered get` and `str map get` are gone (FINDINGS E707). They had stayed for the stages 08 would write again, counted by a ratchet, and the last 19 calls went at once, each by its data:
  - a fact that every key has is held with the key, so there is nothing to look up: the number of parts of a constructor is in its entry of the catalogue (`CtorIs`), in the head of a pattern and in the test of a match (`OnCtor`); the place of a value among those of a vector is in the list of the lanes (`gw_lanes`); where the marks of a wasm module start is worked out from the data before them (`data end`).
  - a table whose value is only yes or no is the set of the keys that are (`se_fresh`, the members of a union).
  - a table of tables, of counts or of groups has the empty value for a key with no entry by what it is, and says so in one function: `key map table`, `key map put under`, `text map counted`, `key map group`.
  - where a missing key has a meaning of its own, the match says it: a byte nothing was written over, a local no atom stands for.
Not chosen: a search that stops the compiler on a missing key. It would be right for a table that must hold the key, but such a table is one fact in two homes, and the cure is one home.

## The trees this map replaced
needed an order of names that spreads them, and each such order failed for some names:
  - up to 1.0.66: a number made of four characters and the length. Names that look alike
    had the same number and a tree became a list (3 000 functions `step<n>`: 2.1 s).
  - 1.0.67: SipHash computed again at every node of every search: a third of a type check.
  - 1.0.68: the texts compared from their last character by a function of the compiler;
    every comparison held and gave back both texts: a fifth of the instructions of a check.
  - 1.0.79: a number of the name kept in the node: a number made of a part of the name,
    or one that grows with the name, made a list again.
They were nine trees with nine copies of the search, one for each type of value.
A level tree asks nothing of the order but that it is an order, so it takes the plain one.
Checked on 2026-11-25: with a number of the name in front of the text in the order, the
compiler was not faster than with the text alone, for any number, also one number for all.

## Reading

| Function | Line | What it does | Cost and notes |
|---|---|---|---|
| `KeyMap` | 26 | A map as a tree in the order of its keys, each node with its level. | |
| `number order` | 37 | The searches and the additions read the order of the keys, and a variable of a signature is fixed in its own body (ADR-0029 point 1): `<` has a row for `Int` and one for `String`, none for `K`. So each is written once, over the order it is given (`ordered …`), and named once for each kind of key: `key map …` for a table by number, `text map …` for a table by text (03 §1). The order is a known function, so the optimiser copies the descent for it (06, `specialise`) and the call of the order becomes the comparison itself. An order says which of two is first: less than 0 where the first is, 0 where they are one, more where the second is. So a descent asks it once at a node and goes by the sign; and the order of a key made of several is that of its first parts that are not one, and asks the parts after them of none. | — |
| `text order` | 43 | — | — |
| `numbers order` | 50 | Two pairs of numbers, (a, i) and (b, j). | — |
| `pair order` | 55 | — | — |
| `parts order` | 60 | What is told apart by several parts, from the order of each: that of the first two parts that are not one. It ends, for each call has a part less. | — |
| `lists order` | 67 | Two lists by the order of their items: by the first two that are not one, and a list before those it begins. It ends, for each call has an item less of both. | — |
| `maybe order` | 76 | What may be missing, by the order of what is there: none is before every one there is. | — |
| `ordered find` | 85 | Gives `Some` the value of the key, or `Nothing`, in a map kept by the order given. The one search of the map. | At each node `==`, then the order, then one side; tail call. |
| `ordered at most` | 94 | `Some` the entry with the greatest key not above the one given, or `Nothing`. | |
| `key map below or` | 102 | The entry found on the right side, or the node itself when none was found. | |
| `ordered has` | 109 | True when the map has the key. | One search. |
| `key map find` | 228 | `ordered find` of a map by `Int`. | |
| `key map at most` | 231 | `ordered at most` of a map by `Int`. | |
| `key map has` | 234 | `ordered has` of a map by `Int`. | |
| `text map find` | 284 | `ordered find` of a map by `String`. | |
| `text map has` | 287 | `ordered has` of a map by `String`. | |
| `key map size` | 309 | Gives the number of names of the map added to the number `n` (give 0 for the size). | Walks every node. Waits on the left side; the call on the right side is a tail call. |

## Writing

| Function | Line | What it does | Cost and notes |
|---|---|---|---|
| `ordered with` | 117 | Gives the map with the key set to the value, in the order given. A key already there gets the new value, in a node with the same height. | Copies the path to the key. |
| `ordered first` | 136 | Gives the map as it is when it has the key; else `ordered with`. | |
| `ordered grown` | 144 | `grown` changes the value of a key where it stands: a key the map has not gets `first`. The value is taken out of its node on the way down, as `with` takes the one it changes, and not found first and put after: a list the map still held would be copied whole for each item put in it, a square in its size. | 1.1.68.176 |
| `ordered without` | 126 | Gives the map without the key, in the order given; as it was when it has not the key. A map that keys enter and leave is as large as what it holds. | Copies the path to the key. |
| `ordered grouped` | 152 | Puts a value first in the group (a list) of its key; a key with no group starts one. | |
| `ordered group` | 158 | The group of a key: the values put in it, none when none was. A table of groups holds the empty group for every key it has no entry of, so a key with no entry is no made-up value (01 §9) and the reader names no value for it. | |
| `ordered split` | 164 | `split` parts a map at a key: what is under it, the value it has, what is over it. | 1.1.68.172 |
| `ordered union` | 180 | `union` puts two maps together, the value of a key both have made of the two by `both`, that of the first given first. The second is parted at the top of the first, and each side joined with its own; a side with nothing gives the other as it is. So a map of m keys and one of n cost m log (n / m), whichever is given first: to put the keys of one in the other costs the keys of the one walked, and the reader would have to know which is the small one. | 1.1.68.172 |
| `ordered less` | 194 | `less` is the first map without the keys of the second: of a key both have stays what `left` leaves of the first value, if anything. The first is parted at the top of the second, and each side is taken with its own; a side with nothing to take from, or nothing to take, is given as it is. So it costs what `union` does, whichever is the small one. | 1.1.68.176 |
| `ordered both` | 209 | `both` is the first map with the keys the second has too. The second is parted at the top of the first, and a side with nothing on either hand gives nothing, so it costs what `union` does, whichever is the small one. | — |
| `key map union` | 222 | — | 1.1.68.172 |
| `key map less` | 225 | The first table without the keys of the second (`ordered less`). | 1.1.68.176 |
| `key map put` | 237 | `ordered with` of a map by `Int`. | |
| `key map put first` | 243 | `ordered first` of a map by `Int`. | |
| `key map without` | 240 | `ordered without` of a map by `Int`. | |
| `key map grouped` | 246 | `ordered grouped` of a map by `Int`. | |
| `key map grown` | 249 | `ordered grown` of a map by `Int`. | 1.1.68.176 |
| `key map group` | 252 | The values under a key of whole numbers, the last put first; none for a key not there. | |
| `key map table` | 257 | The table a key leads to in a table of tables: the empty one when nothing was put under the key, which is what a key with no entry means there, as in a table of groups. | 1.1.68.173 |
| `key map put under` | 263 | A table of tables with a value put at key j of the table key k leads to. | 1.1.68.173 |
| `key map count` | 269 | The count of a key in a table of counts: the times it was counted, none when it never was. A table of counts holds 0 for every key it has no entry of, so a key with no entry is no made-up value (01 §9). | |
| `key map counted` | 275 | The table of counts with key k counted once more. | |
| `key map counted by` | 279 | The same with its count raised by `more`. | 1.1.68.173 |
| `text map put` | 290 | `ordered with` of a map by `String`. | |
| `text map counted` | 294 | The table of counts with key k counted once more (`key map counted`). | 1.1.68.173 |
| `text map put first` | 299 | `ordered first` of a map by `String`. | |
| `text map grouped` | 302 | `ordered grouped` of a map by `String`. | |
| `text map group` | 305 | The same by text. | |
| `key map of places` | 388 | The items of a list by their place from 0: a run read by its places reads each in log n. | 1.1.68.102 |
| `places put` | 391 | Each item put at its place, counting from a given place. | 1.1.68.102 |

## Keeping the tree level

| Function | Line | What it does | Cost and notes |
|---|---|---|---|
| `key map height` | 315 | Gives the height kept in a node; 0 for the empty map. | Reads one field. |
| `key map node` | 320 | Builds a node over two sides: its height is 1 + the height of the higher side. | Does not turn anything: the caller gives two sides that are level with each other. |
| `key map level` | 345 | Builds a node over two sides of which one grew by one: takes the height of the left side minus the height of the right side and goes on with `key map level by`. | |
| `key map between` | 351 | A node over two sides of any heights, every key of the one under k and of the other over it: where the higher side comes down to the height of the other, the node goes in, and the sides above it are kept level. It costs the difference of the heights. | 1.1.68.172 |
| `key map level by` | 337 | With a difference above 1: `key map turn right`. Below -1: `key map turn left`. Else `key map node`. | |
| `key map turn right` | 325 | The left side is two higher. When the right side of the left node is higher than its left side, that inner node becomes the top (a double turn). Otherwise the left node becomes the top (a single turn). A left side that is empty gives a plain `key map node`. | Builds two or three nodes. |
| `key map turn left` | 331 | The mirror of `key map turn right`: the right side is two higher. When the left side of the right node is higher than its right side, that inner node becomes the top. Otherwise the right node becomes the top. A right side that is empty gives a plain `key map node`. | Builds two or three nodes. |
| `key map sides` | 359 | Two sides of any heights, every key of the first under those of the second, as one tree: the first pair of the right side is the node between the left side and the rest of the right one. | Copies the path to that pair. |
| `key map least` | 366 | The first pair of a node, and the node without it, level again. | |
| `key map shifted` | 373 | What the least key of a map holds, and the map without that key; nothing of a map with no key. | 1.1.68.172 |
| `key map each` | 381 | The map with what `f` makes of each value under its key: each value is given up as the new one takes its place, so the two are never whole at one time. | — |
| `key map pairs` | 396 | The pairs of a map, by their keys in order: each node once. | 1.1.68.67: the dump of stage 3c prints the scopes and their tiers by it. |
| `key map pairs onto` | 399 | The pairs of a map put before a list: the left side, the node, the right side. | |
| `MetItems` | 407 | Each item once, the last met first, and by the key it is found by, its place in the order they were met: items of one key are told apart by being compared. An item is met again, and its place found, in the steps of a search of the map. As the map itself, each is written once over the order of its keys, and named once more for keys that are numbers. | 1.1.68.173 |
| `none placed` | 409 | — | 1.1.68.173 |
| `placed count` | 412 | — | 1.1.68.173 |
| `placed items` | 415 | — | 1.1.68.173 |
| `ordered placed put` | 419 | Item x, found by key k: put last, unless it was met before. | — |
| `ordered placed at` | 425 | The place of item x, found by key k, when it was met. | — |
| `ordered once` | 433 | The items of a list each once, the first of those of which one thing is told, in their order: what is told of an item is found by its key, so n items take n searches of a map and never a walk of those kept before. | — |
| `placed put` | 443 | Item x, found by number k: put last, unless it was met before. | 1.1.68.173 |
| `place of number` | 450 | The place of the item found by number k, where a number names one item, when it was met. | 1.1.68.173 |
| `placed under` | 456 | The items found by number k, the last met first. | — |
| `placed at` | 446 | The place of item x, found by number k, when it was met. | 1.1.68.175 |
| `once by` | 459 | The items of a list each once, the first of those of which one thing is told, in their order: what is told of an item is found by its number, so n items take n searches of a map and never a walk of those kept before. | 1.1.68.175 |
| `texts once` | 463 | Each text of a list once, where it first is. | 1.1.68.175 |
| `text met` | 468 | A text put among those kept, when it was not met. | 1.1.68.175 |
| `numbers once` | 475 | The letters of a read or a write, in the order they first stand: one that stands at two axes is one letter, which goes along the two together (FR-COMP-031 point 17). | — |
| `numbers set` | 479 | — | — |
| `set numbers` | 483 | The numbers of a set, the least first. | — |
| `added onto` | 487 | The slots of one set put into another. | — |
| `both set` | 491 | The slots of a set that another holds too. | — |
| `set inside` | 495 | Whether every number of one is in the other. | — |
| `set empty` | 498 | — | — |
| `once met` | 438 | One more item kept, when what is told of it was not told of one before | 1.1.68.175 |

The same holds of a list asked for a place it may not have (compose.md, 1.1.68.174).

**Why what is told of an item is kept by its number (`once by`; FINDINGS E715).** A list with each item once was made in seven places by
asking the list kept so far for each item: n items cost n times n. `once by` takes what tells an item from another and the number that finds
it, and asks a table. Two things may be found by one number, so the table holds what is told and compares it. `placed at` and
`place of number` give `Nothing` for an item not met: the count of the items, given before, is the place the next one will have.

**Why a value is changed where it stands (FR-COMP-047 point 11; FINDINGS E712).** A map gives back a new map, and what two maps share is copied when one of them changes it. A list found in a map and put again with one item more is held by the map while it grows, so it was copied whole for each item: a group of n values cost n times n, and a function of 32 000 clauses took 34 s in the types stage. `ordered grown` takes the value out of its node on the way down, so the one who changes it is the only one who holds it, and a map that is really shared is copied along the path alone. `grouped` is said with it, and so is every table whose value grows. Not chosen: a list that grows in place while others hold it (a map kept for one scope would change under it); a group kept as a map of its own, which costs a search for each item and gives nothing back.
