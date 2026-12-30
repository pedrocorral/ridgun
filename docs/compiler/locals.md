# src/main/ridgun/lib/front/meaning/locals.ridgun: function reference

The locals of stage 4 (10 §3; 1.1.68.73, 08 step 2f, TASK-0191): the words a row sees bound while it is read, each known by the place of the word that binds it; `number locals` gives the dense numbers at the end of a function, so no counter is carried. Why a map from the word to the place and not a list of scopes: a word bound again stands for the newer local from there on, which one put says; the reader hands the locals on from one statement or pattern to the next (10 §5), so an outer binding comes back by the value the outer reader still holds. What a word reads is a `Choice` (FINDINGS E632; the why is in reader-compose.md): a local, none, or one of two by whether some locals hold a tensor.

| Function or type | Line | What it does | Notes |
|---|---|---|---|
| `Choice` | 22 | What the types decide: one answer, or one of two by whether one of some locals holds a tensor. Stage 4, which knows no type, writes the question; stage 5 keeps one of the two (FR-COMP-031 point 16; ASSUMPTIONS A158). | 1.1.68.164 |
| `Locals` | 30 | The locals a row sees, by their word, as what the word reads (`Choice`); the places of those bound with `mut`; the places bound since the block began; the number of values of a sequence. | 1.1.68.73; 1.1.68.83: and the places of the locals bound with `mut`, and those bound since the block began |
| `no locals` | 33 | No local. | 1.1.68.73; 1.1.68.83: none bound with `mut` |
| `either` | 41 | One of two by whether one of the locals ls holds a tensor, written with no question that decides nothing: the same answer twice is that answer, and two questions in a row whose first answer is the same are one question on the locals of both. So the k names that share a word ask one question, not k. | 1.1.68.164 |
| `choice then` | 51 | The answer of a choice asked further. | 1.1.68.164 |
| `choice under` | 54 | — | 1.1.68.164 |
| `held told` | 64 | Whether a local holds what is asked, when what is known of it says so: a local holds one thing, so one known to hold another does not hold this. | — |
| `told among` | 67 | — | — |
| `told put` | 74 | — | — |
| `one known` | 78 | What is known once one of some locals holds what was asked: which, when it is one alone. | — |
| `each answer` | 83 | The answers a choice may give, in the order they are written. | 1.1.68.164 |
| `answers before` | 86 | — | 1.1.68.164 |
| `bind local` | 93 | The locals with a word bound at a place (the start of the word that binds it). | 1.1.68.73; 1.1.68.83: keeps the locals bound with `mut`; the place is bound in the block being read; 1.1.68.150: the numbers of the sequences kept |
| `bind mutable` | 97 | The locals with a word bound with `mut` at a place: a statement may give it a new value. | 1.1.68.83 |
| `block start` | 101 | The locals as a block begins: all still seen, none bound in its scope yet (ASSUMPTIONS A99). | 1.1.68.83; 1.1.68.150: the numbers of the sequences kept |
| `sequence held` | 105 | The locals with a local holding a sequence of n values. | 1.1.68.150 |
| `sequence count` | 129 | The number of values of the sequence a word reads, when it reads a local that binds one. | 1.1.68.150 |
| `local put` | 135 | The locals with word w reading what c says. | 1.1.68.164 |
| `Giving` | 141 | What a value given to a word does: it binds a new local, said when the word reads one bound in this block without `mut`; it is the new value of a local bound with `mut`; or it writes the elements of the tensor of the word before the `_` (FR-COMP-031 point 16). | 1.1.68.164 |
| `giving` | 145 | What a value given to word w does, by what the word reads; `none`: what it does when the word reads no local. | 1.1.68.164 |
| `giving to` | 148 | — | 1.1.68.164 |
| `sets local` | 154 | — | — |
| `gives name` | 159 | — | 1.1.68.164 |
| `after given` | 172 | The names after a value was given to word w, its new local at a place: the word reads that local where the value bound it. | 1.1.68.164 |
| `after lettered` | 178 | The same for a word with letters, `full`, of the word h before its `_`: where the value bound the local and is a tensor, h reads it and the whole spelling reads its elements, as a word that names no local; where it is no tensor, the whole spelling reads it and h what it read before. | 1.1.68.164 |
| `given reads` | 186 | What the word reads after the statement: its new local, or, where that holds nothing, what the word read before; not asked of a statement that names its value in every answer. | 1.1.68.164 |
| `given names below` | 195 | The locals the lines after `w = …` see. A value that is sure to set a local or to write the elements of a tensor binds no name. | |
| `here put` | 191 | — | 1.1.68.164 |
| `node by types` | 195 | The node of a choice, with the meaning each answer has. | — |
| `meaning by types` | 199 | — | — |
| `said by types` | 205 | What the answers say of the word, before the statements after it; nothing is written when none says anything, or there is one answer, whose statement said it. | — |
| `some meaning` | 210 | — | — |
| `local word` | 215 | A word, or a variable letter a pattern bound (A102), that may name a local. | — |
| `local spelled` | 220 | — | — |
| `bound here` | 108 | Whether a local was bound since the block being read began. | 1.1.68.83 |
| `is mutable` | 111 | Whether a local was bound with `mut`. | 1.1.68.83 |
| `word reads` | 115 | What a word reads: a local, none, or one of the two by the types. | 1.1.68.164 |
| `reads among` | 121 | The locals a word may read. | 1.1.68.164 |
| `has local` | 125 | Whether a word may read a local: it is then an operand where it stands, whatever the types say. | 1.1.68.73 |
