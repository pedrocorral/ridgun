# src/main/ridgun/lib/common/map.ridgun: function reference

Source: `src/main/ridgun/lib/common/map.ridgun` (module `keymap`, 1.1.68.24). It imports nothing. Every file of the compiler that keeps a table by a key imports it, with `import common.map`.

## (top of file)
The one map from a key to a value (02: `common/map`). Every table of the compiler kept by a key is this map.

Type declared here: `KeyMap K V = MapEmpty | MapNode Int K V (KeyMap K V) (KeyMap K V)`. The fields of a node are: height, key, value, left side, right side. The left side holds the keys below the key of the node (`<` on the keys); the right side the keys above it. The tree is kept level (an AVL tree): the heights of the two sides of a node differ by one at most.

The key is a text (`KeyMap String V`: a name; the sets and places of names of `names.md` stand on it) or a number (`KeyMap Int V`: a table by file, symbol or node number, 03 §1). A table by number is not a table by `int to str` of the number (01 D7).

- A search or an addition takes a number of steps that grows with the logarithm of the size, for any keys in any order of arrival.
- An addition gives a new map and the map before it stays as it was. It copies the path to its key: a walk that adds n keys holds n log n nodes at its peak (`tests/runtime/run-common.sh` measures 311 760 KB of peak for a map of 40 000 keys and the walk of `common/graph` over 40 000 nodes, and 2.1 times that for 80 000, 2026-12-13).
- A walk gives the keys in their order, whatever the order they were put in.

## Why one map with the key as a parameter (1.1.68.24)
Up to 1.1.68.23 this was `RNameMap V` in `common/names`, with the key always a text. The design (02, 09 §2) asks for a map by text and a map by number. Two trees would be two copies of the search and of the balancing (law 7: no twins). The type of the key became a parameter; the order is the `<` of the key, which the language has for Int and String. Measured on 2026-12-13 with 200 000 text keys: the generic tree took 1 080 to 1 180 ms, the tree by text 1 085 to 1 110 ms: no cost found. Every use was renamed in the same change (`RNameMap V` to `KeyMap String V`, `name map …` to `key map …`): no second name stays.

## A missing key is `Nothing` (1.1.68.25)
In 1.1.68.24 the search took a value to give for a missing key (`key map get m k none`, and `key map find m k none` giving `(Bool, value)`): the form of the old `name map get`, made the search of every new part. 01 rule 5 says there is no default value: a key that a fault of the compiler left out gave the made-up value and the build went on, where it must stop with an internal error of the stage and its place. `common/graph` read the number of a node with 0 for a missing one, and 0 is a node. An implementation error of 1.1.68.24, seen by a review the same day.

Now the search gives `Maybe V` and asks for nothing. Each place that searches says what a missing key means there: a case of its own (a node not visited yet, a callee with no summary because it is a built-in), an error of the program, or an internal error. `key map has` and `key map get` walk the tree themselves and build no `Maybe`. Written over `key map find`, the compiler built itself in 33.0 s against 31.7 and 32.0 s for the installed one (2026-12-13, two runs each): 3.5% slower, against FR-COMP-047 point 11. The cause is that the compiler still builds a value that is only taken apart (`Some v`, at once matched), which point 5 of the same requirement forbids. When point 5 holds, `has` and `get` become `find` and the descent is written once. The 19 calls of the pair form were moved to `Maybe` in the same change. `key map get` stays only for the 120 calls of the stages that 08 writes again; it is counted down by the ratchet and none may be added (`tests/runtime/run-ratchets.sh`).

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
| `key map has` | 70 | True when the map has the key. | One search: at each node `==`, then `<`, then one side; tail call. Its own descent, not `find`: see "A missing key is `Nothing`". |
| `key map get` | 41 | Gives the value of the key, or the third argument (`none`) when the map does not have it. | Its own descent (see "A missing key is `Nothing`"). The caller cannot tell a missing key from a key whose value is `none`: a value for a missing key, which 01 rule 5 forbids. Only the stages written before 08 use it; the ratchet "a value for a missing key" counts their calls (120 in 1.1.68.25) and each goes when its stage is written again (steps 1 to 4). |
| `key map find` | 28 | Gives `Some` the value of the key, or `Nothing` when the map does not have it. The one search of the map. | At each node `==`, then `<`, then one side; tail call. It asks for no value for a missing key. |
| `key map at most` | 50 | Gives `Some` the entry with the greatest key not above the one given, or `Nothing` when every key is above it (and in an empty map). In a map of the starts of ranges, the range that holds a value: the line of a byte (`common/span`, 1.1.68.48). | One descent, as `find`: a key above the node goes right and keeps the node as the answer if the right side has none (`key map below or`). Tail call on the left; on the right it waits for the side. |
| `key map below or` | 58 | The entry found on the right side, or the node itself when none was found. | |
| `key map size` | 62 | Gives the number of names of the map added to the number `n` (give 0 for the size). | Walks every node. Waits on the left side; the call on the right side is a tail call. |

## Writing

| Function | Line | What it does | Cost and notes |
|---|---|---|---|
| `key map put` | 120 | Gives the map with the name set to the value. A name already there gets the new value, in a node with the same height and sides. A new name becomes a node of height 1 at the place of an empty side, and each node on the way up is made again with `key map level`. | Not a tail call: the node is built after the recursive call. Depth = height of the tree. Builds the path from the root again; the map given stays as it was. |
| `key map put first` | 130 | Gives the map as it is when it has the name (the value the name has stays). Else `key map put`. | A name already there costs one search (`key map has`) and builds no node. A new name costs that search and then the walk of `key map put`. The comment: the set of the words of a function gets the same word many times. |
| `key map grouped` | 137 | Puts a value first in the group (a list) of its key; a key with no group starts one with the value. | One search (`key map find`) and one `key map put`. Used by `named in` (template) and by `offer put` and `brought put` (scope), where three copies of the rule stood; with `key map get` it gave an empty list for a missing key, which 01 §9 counts down. 1.1.68.154 |
| `key map of places` | 143 | The items of a list by their place from 0: a run read by its places reads each in log n. | 1.1.68.102 |
| `places put` | 146 | Each item put at its place, counting from a given place. | 1.1.68.102 |

## Keeping the tree level

| Function | Line | What it does | Cost and notes |
|---|---|---|---|
| `key map height` | 79 | Gives the height kept in a node; 0 for the empty map. | Reads one field. |
| `key map node` | 89 | Builds a node over two sides: its height is 1 + the height of the higher side. | Does not turn anything: the caller gives two sides that are level with each other. |
| `key map taller` | 83 | Gives the larger of two numbers. | |
| `key map level` | 114 | Builds a node over two sides of which one grew by one: takes the height of the left side minus the height of the right side and goes on with `key map level by`. | |
| `key map level by` | 106 | With a difference above 1: `key map turn right`. Below -1: `key map turn left`. Else `key map node`. | |
| `key map turn right` | 94 | The left side is two higher. When the right side of the left node is higher than its left side, that inner node becomes the top (a double turn). Otherwise the left node becomes the top (a single turn). A left side that is empty gives a plain `key map node`. | Builds two or three nodes. |
| `key map turn left` | 100 | The mirror of `key map turn right`: the right side is two higher. When the left side of the right node is higher than its right side, that inner node becomes the top. Otherwise the right node becomes the top. A right side that is empty gives a plain `key map node`. | Builds two or three nodes. |
| `key map pairs` | 144 | The pairs of a map, by their keys in order: each node once. | 1.1.68.67: the dump of stage 3c prints the scopes and their tiers by it. |
| `key map pairs onto` | 154 | The pairs of a map put before a list: the left side, the node, the right side. | |
