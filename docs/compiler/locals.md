# src/main/ridgun/lib/front/meaning/locals.ridgun: function reference

The locals of stage 4 (10 §3; 1.1.68.73, 08 step 2f, TASK-0191): the words a row sees bound while it is read, each known by the place of the word that binds it; `number locals` gives the dense numbers at the end of a function, so no counter is carried. Why a map from the word to the place and not a list of scopes: a word bound again stands for the newer local from there on, which one put says; the reader hands the locals on from one statement or pattern to the next (10 §5), so an outer binding comes back by the value the outer reader still holds.

| Function or type | Line | What it does | Notes |
|---|---|---|---|
| `Locals` | 19 | The locals a row sees, by their word: the local of the place that bound the word last. | 1.1.68.73; 1.1.68.83: and the places of the locals bound with `mut`, and those bound since the block began |
| `no locals` | 22 | No local. | 1.1.68.73; 1.1.68.83: none bound with `mut` |
| `bind local` | 26 | The locals with a word bound at a place (the start of the word that binds it). | 1.1.68.73; 1.1.68.83: keeps the locals bound with `mut`; the place is bound in the block being read; 1.1.68.150: the numbers of the sequences kept |
| `bind mutable` | 30 | The locals with a word bound with `mut` at a place: a statement may give it a new value. | 1.1.68.83 |
| `block start` | 34 | The locals as a block begins: all still seen, none bound in its scope yet (ASSUMPTIONS A99). | 1.1.68.83; 1.1.68.150: the numbers of the sequences kept |
| `sequence held` | 38 | The locals with a local holding a sequence of n values. | 1.1.68.150 |
| `sequence count` | 42 | The number of values of a sequence a local holds. | 1.1.68.150 |
| `bound here` | 45 | Whether a local was bound since the block being read began. | 1.1.68.83 |
| `is mutable` | 48 | Whether a local was bound with `mut`. | 1.1.68.83 |
| `find local` | 51 | The local a word stands for, if it is one. | 1.1.68.73 |
| `has local` | 54 | Whether a word is a local. | 1.1.68.73 |
