# src/main/ridgun/lib/common/map.ridgun: function reference

Source: `src/main/ridgun/lib/common/map.ridgun` (module `keymap`, 1.1.68.24). It imports nothing. Every file of the compiler that keeps a table by a key imports it, with `import common.map`.

## (top of file)
The one map from a key to a value (02: `common/map`). Every table of the compiler kept by a key is this map.

Type declared here: `KeyMap K V = MapEmpty | MapNode Int K V (KeyMap K V) (KeyMap K V)`. The fields of a node are: height, key, value, left side, right side. The left side holds the keys below the key of the node (`<` on the keys); the right side the keys above it. The tree is kept level (an AVL tree): the heights of the two sides of a node differ by one at most.

The key is a text (`KeyMap String V`: a name; the sets and places of names of `names.md` stand on it) or a number (`KeyMap Int V`: a table by file, symbol or node number, 03 §1). A table by number is not a table by `int to str` of the number (01 D7).

- A search or an addition takes a number of steps that grows with the logarithm of the size, for any keys in any order of arrival.
- An addition gives a new map and the map before it stays as it was. It copies the path to its key: a walk that adds n keys holds n log n nodes at its peak (`tests/runtime/run-common.sh` measures 684 868 KB of peak for a map of 40 000 keys and the walk of `common/graph` over 40 000 nodes, and 2.1 times that for 80 000, 2026-12-13).
- A walk gives the keys in their order, whatever the order they were put in.

## Why one map with the key as a parameter (1.1.68.24)
Up to 1.1.68.23 this was `RNameMap V` in `common/names`, with the key always a text. The design (02, 09 §2) asks for a map by text and a map by number. Two trees would be two copies of the search and of the balancing (law 7: no twins). The type of the key became a parameter; the order is the `<` of the key, which the language has for Int and String. Measured on 2026-12-13 with 200 000 text keys: the generic tree took 1 080 to 1 180 ms, the tree by text 1 085 to 1 110 ms: no cost found. Every use was renamed in the same change (`RNameMap V` to `KeyMap String V`, `name map …` to `key map …`): no second name stays.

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
| `key map has` | 56 | True when the map has the name. | One search: at each node `==`, then `<`, then one side. Depth = height of the tree. Tail call. |
| `key map get` | 33 | Gives the value of the name, or the third argument (`none`) when the map does not have the name. | One search. Tail call. The caller cannot tell a name that is not there from a name whose value is `none`. |
| `key map find` | 41 | Gives the pair (True, the value of the name), or (False, `none`) when the map does not have the name. | One search for both answers. Tail call. |
| `key map size` | 48 | Gives the number of names of the map added to the number `n` (give 0 for the size). | Walks every node. Waits on the left side; the call on the right side is a tail call. |

## Writing

| Function | Line | What it does | Cost and notes |
|---|---|---|---|
| `key map put` | 106 | Gives the map with the name set to the value. A name already there gets the new value, in a node with the same height and sides. A new name becomes a node of height 1 at the place of an empty side, and each node on the way up is made again with `key map level`. | Not a tail call: the node is built after the recursive call. Depth = height of the tree. Builds the path from the root again; the map given stays as it was. |
| `key map put first` | 116 | Gives the map as it is when it has the name (the value the name has stays). Else `key map put`. | A name already there costs one search (`key map has`) and builds no node. A new name costs that search and then the walk of `key map put`. The comment: the set of the words of a function gets the same word many times. |

## Keeping the tree level

| Function | Line | What it does | Cost and notes |
|---|---|---|---|
| `key map height` | 65 | Gives the height kept in a node; 0 for the empty map. | Reads one field. |
| `key map node` | 75 | Builds a node over two sides: its height is 1 + the height of the higher side. | Does not turn anything: the caller gives two sides that are level with each other. |
| `key map taller` | 69 | Gives the larger of two numbers. | |
| `key map level` | 100 | Builds a node over two sides of which one grew by one: takes the height of the left side minus the height of the right side and goes on with `key map level by`. | |
| `key map level by` | 92 | With a difference above 1: `key map turn right`. Below -1: `key map turn left`. Else `key map node`. | |
| `key map turn right` | 80 | The left side is two higher. When the right side of the left node is higher than its left side, that inner node becomes the top (a double turn). Otherwise the left node becomes the top (a single turn). A left side that is empty gives a plain `key map node`. | Builds two or three nodes. |
| `key map turn left` | 86 | The mirror of `key map turn right`: the right side is two higher. When the left side of the right node is higher than its right side, that inner node becomes the top. Otherwise the right node becomes the top. A right side that is empty gives a plain `key map node`. | Builds two or three nodes. |

