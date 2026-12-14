# src/main/ridgun/lib/front/meaning/locals.ridgun: function reference

The locals of stage 4 (10 §3; 1.1.68.73, 08 step 2f, TASK-0191): the words a row sees bound while it is read, each known by the place of the word that binds it; `number locals` gives the dense numbers at the end of a function, so no counter is carried. Why a map from the word to the place and not a list of scopes: a word bound again stands for the newer local from there on, which one put says; the reader hands the locals on from one statement or pattern to the next (10 §5), so an outer binding comes back by the value the outer reader still holds.

| Function or type | Line | What it does | Notes |
|---|---|---|---|
| `Locals` | 16 | The locals a row sees, by their word: the local of the place that bound the word last. | 1.1.68.73 |
| `no locals` | 18 | No local. | 1.1.68.73 |
| `bind local` | 22 | The locals with a word bound at a place (the start of the word that binds it). | 1.1.68.73 |
| `find local` | 25 | The local a word stands for, if it is one. | 1.1.68.73 |
| `has local` | 28 | Whether a word is a local. | 1.1.68.73 |
