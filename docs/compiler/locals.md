# src/main/ridgun/lib/front/meaning/locals.ridgun: function reference

The locals of stage 4 (10 §3; 1.1.68.73, 08 step 2f, TASK-0191): the words a row sees bound while it is read, each known by the place of the word that binds it; `number locals` gives the dense numbers at the end of a function, so no counter is carried. Why a map from the word to the place and not a list of scopes: a word bound again stands for the newer local from there on, which one put says; the reader hands the locals on from one statement or pattern to the next (10 §5), so an outer binding comes back by the value the outer reader still holds.

| Function or type | Line | What it does | Notes |
|---|---|---|---|
| `Locals` | 23 | The locals a row sees, by their word: the local of the place that bound the word last. | 1.1.68.73; 1.1.68.83: and the places of the locals bound with `mut`, and those bound since the block began |
| `no locals` | 29 | No local. | 1.1.68.73; 1.1.68.83: none bound with `mut` |
| `bind local` | 33 | The locals with a word bound at a place (the start of the word that binds it). | 1.1.68.73; 1.1.68.83: keeps the locals bound with `mut`; the place is bound in the block being read; 1.1.68.150: the numbers of the sequences kept |
| `bind mutable` | 37 | The locals with a word bound with `mut` at a place: a statement may give it a new value. | 1.1.68.83 |
| `block start` | 41 | The locals as a block begins: all still seen, none bound in its scope yet (ASSUMPTIONS A99). | 1.1.68.83; 1.1.68.150: the numbers of the sequences kept |
| `sequence held` | 45 | The locals with a local holding a sequence of n values. | 1.1.68.150 |
| `sequence count` | 49 | The number of values of a sequence a local holds. | 1.1.68.150 |
| `bound here` | 52 | Whether a local was bound since the block being read began. | 1.1.68.83 |
| `is mutable` | 55 | Whether a local was bound with `mut`. | 1.1.68.83 |
| `find local` | 61 | The local a word stands for, if it is one. | 1.1.68.73 |
| `has local` | 76 | Whether a word is a local. | 1.1.68.73 |
| `local read` | 67 | The local word w reads when the locals give it l: l, but for a spelling its meaning hides. | 2026-12-18, a name with letters read by its type (ASSUMPTIONS A158) |
| `bind lettered` | 81 | The locals with a local bound at a place by a left side with letters, under the word before the `_` and the whole spelling. | 2026-12-18, a name with letters read by its type (ASSUMPTIONS A158) |
| `unsettled` | 89 | The local a word of a node reads, when a left side with letters bound it and it has its two meanings still: the local and how it is spelled. | 2026-12-18, a name with letters read by its type (ASSUMPTIONS A158) |
| `head apart` | 107 | The locals of the one reading of a line (`read expr`): local l read as the name by its whole spelling, and the word before its `_` reading a place of its own (`head place`), so that each read of that word is found in the node read and given its two meanings. |
| `head place` | 111 | The place the word before the `_` of l reads in that reading: below every place of a function. |
| `head unsettled` | 99 | The local a left side with letters bound whose word before the `_` is w, when it has its two meanings still: a new value given to w rebinds that local only where it holds a tensor. | 2026-12-18, a name with letters read by its type (ASSUMPTIONS A158) |
| `settled` | 115 | The locals read with one meaning of a local a left side with letters bound: True, a tensor. | 2026-12-18, a name with letters read by its type (ASSUMPTIONS A158) |
| `any unsettled` | 119 | Whether some local a left side with letters bound still has its two meanings. | 2026-12-18, a name with letters read by its type (ASSUMPTIONS A158) |
| `Lettering` | 27 | A local a left side with letters bound: the word before the last `_` (`b`), the whole spelling (`b_ji`), and the local the word before it read (none when it read no local). | 2026-12-18 (ASSUMPTIONS A158) |
