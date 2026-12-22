# src/main/ridgun/lib/front/meaning/locals.ridgun: function reference

The locals of stage 4 (10 §3; 1.1.68.73, 08 step 2f, TASK-0191): the words a row sees bound while it is read, each known by the place of the word that binds it; `number locals` gives the dense numbers at the end of a function, so no counter is carried. Why a map from the word to the place and not a list of scopes: a word bound again stands for the newer local from there on, which one put says; the reader hands the locals on from one statement or pattern to the next (10 §5), so an outer binding comes back by the value the outer reader still holds. What a word reads is a `Choice` (FINDINGS E632; the why is in reader-compose.md): a local, none, or one of two by whether some locals hold a tensor.

| Function or type | Line | What it does | Notes |
|---|---|---|---|
| `Choice` | 19 | What the types decide: one answer, or one of two by whether one of some locals holds a tensor. Stage 4, which knows no type, writes the question; stage 5 keeps one of the two (FR-COMP-031 point 16; ASSUMPTIONS A158). | 1.1.68.164 |
| `Locals` | 27 | The locals a row sees, by their word, as what the word reads (`Choice`); the places of those bound with `mut`; the places bound since the block began; the number of values of a sequence. | 1.1.68.73; 1.1.68.83: and the places of the locals bound with `mut`, and those bound since the block began |
| `no locals` | 29 | No local. | 1.1.68.73; 1.1.68.83: none bound with `mut` |
| `either` | 37 | One of two by whether one of the locals ls holds a tensor, written with no question that decides nothing: the same answer twice is that answer, and two questions in a row whose first answer is the same are one question on the locals of both. So the k names that share a word ask one question, not k. | 1.1.68.164 |
| `choice then` | 47 | The answer of a choice asked further. | 1.1.68.164 |
| `choice under` | 50 | — | 1.1.68.164 |
| `tensor told` | 58 | — | 1.1.68.164 |
| `tensors known` | 62 | What is known once one of some locals holds a tensor: which, when it is one alone. | 1.1.68.164 |
| `assumed` | 51 | A choice where the answer for the locals ls is known: with a tensor among them, one that asks of the same local is answered when it is one alone; with none, those locals are asked no more. | 1.1.68.164 |
| `each answer` | 67 | The answers a choice may give, in the order they are written. | 1.1.68.164 |
| `answers before` | 70 | — | 1.1.68.164 |
| `bind local` | 77 | The locals with a word bound at a place (the start of the word that binds it). | 1.1.68.73; 1.1.68.83: keeps the locals bound with `mut`; the place is bound in the block being read; 1.1.68.150: the numbers of the sequences kept |
| `bind mutable` | 81 | The locals with a word bound with `mut` at a place: a statement may give it a new value. | 1.1.68.83 |
| `block start` | 85 | The locals as a block begins: all still seen, none bound in its scope yet (ASSUMPTIONS A99). | 1.1.68.83; 1.1.68.150: the numbers of the sequences kept |
| `sequence held` | 89 | The locals with a local holding a sequence of n values. | 1.1.68.150 |
| `sequence count` | 113 | The number of values of the sequence a word reads, when it reads a local that binds one. | 1.1.68.150 |
| `local put` | 119 | The locals with word w reading what c says. | 1.1.68.164 |
| `Giving` | 125 | What a value given to a word does: it binds a new local, said when the word reads one bound in this block without `mut`; it is the new value of a local bound with `mut`; or it writes the elements of the tensor of the word before the `_` (FR-COMP-031 point 16). | 1.1.68.164 |
| `giving` | 129 | What a value given to word w does, by what the word reads; `none`: what it does when the word reads no local. | 1.1.68.164 |
| `giving to` | 132 | — | 1.1.68.164 |
| `gives name` | 138 | — | 1.1.68.164 |
| `after given` | 145 | The names after a value was given to word w, its new local at a place: the word reads that local where the value bound it. | 1.1.68.164 |
| `after lettered` | 151 | The same for a word with letters, `full`, of the word h before its `_`: where the value bound the local and is a tensor, h reads it and the whole spelling reads its elements, as a word that names no local; where it is no tensor, the whole spelling reads it and h what it read before. | 1.1.68.164 |
| `head reads` | 158 | — | 1.1.68.164 |
| `given reads` | 163 | — | 1.1.68.164 |
| `here put` | 168 | — | 1.1.68.164 |
| `bound here` | 92 | Whether a local was bound since the block being read began. | 1.1.68.83 |
| `is mutable` | 95 | Whether a local was bound with `mut`. | 1.1.68.83 |
| `word reads` | 99 | What a word reads: a local, none, or one of the two by the types. | 1.1.68.164 |
| `reads among` | 105 | The locals a word may read. | 1.1.68.164 |
| `has local` | 109 | Whether a word may read a local: it is then an operand where it stands, whatever the types say. | 1.1.68.73 |
