# src/main/ridgun/lib/front/meaning/spelling.ridgun: function reference

Source: `src/main/ridgun/lib/front/meaning/spelling.ridgun` (module `spelling`, 1.1.68.181). The names as text: a symbol by the row that declares it, a type and a signature by the names in them.

## Why
How a symbol is named was a function, `Sym => String`, given to every printer, every verifier and every check that says a fault. The compiler makes a copy of a function for each function value it is given (16 R7), and a printer is large: on 1.1.68.180 the copies past the first took 130 900 bytes (FINDINGS E887). What such a function did was read a table, the declarations, in one of three ways. So the table and the way are the value (`SymNames`), and one function reads it (`sym spelled`).

Not chosen: a table of the texts made once for a program, which a build with no error would pay for and never read; no copy for a function that is only called in errors, which is a rule by how often a call runs, and the design refuses one (16 R7).

A type is written by a `Namer`: the names of the symbols, the letters of the variables of a signature, and how an unknown is written. Its last two parts were functions as well, and are a table and a choice of two.

It stands after `declare` in the order of the folder, since it reads the rows, and before every file that prints.

| Function or type | Line | What it does |
|---|---|---|
| `SymNames` | 25 | The names of the symbols of a program: their declarations, and the way a name is written. |
| `NameWay` | 29 | The ways to write one: its words, for a diagnostic; its template, a place that takes an operand as `_`; its template and its number, for a dump, where two symbols of one template are told apart. |
| `sym spelled` | 32 | A symbol as text. One with no row has no words: its number is written, by which the verifier says it too. |
| `words spelled` | 43 | The words of a declaration; a row of the registry that has none of its own, an operator on given types, by the name of the row (`Int_Int_+`). |
| `row spelling` | 49 | The spelling of a row: its template; a row no name reaches has none, and prints the spelling the registry writes for it (`text_join`). |
| `sym place` | 54 | Where a symbol is declared; nowhere for one no row declares. |
| `Namer` | 64 | How the names in a type are written: a symbol by its row; a variable of a signature by the letter written for it, by its number when there is none (`letter of`); an unknown as `_` in a diagnostic, by its place in a dump. |
| `MetaWay` | 66 | The ways an unknown is written: by its place, or as `_`. |
| `numbered` | 69 | The names of a dump: a variable and an unknown by their numbers. |
| `letter of` | 73 | A variable by its letter; one no letter names (a type written alone) by its number. |
| `meta spelled` | 79 | An unknown: by its place in a dump, `_` in a diagnostic. |
| `numbered var` | 84 | A variable by its number. |
| `type as text` | 92 | A type as text, as it is written, each symbol and variable as `name` writes it: `Maybe (Pair Int Bool)`, `[Int]`, `(Int, Bool)`, `(Int Int => Bool)`, `Tensor[U32 * 4 * v0]`, `v0` for variable 0, `?3.1` for unknown 1 of node 3, `?l2` for the type of local 2, `!` for the error. An argument with arguments of its own is in parentheses; the list type, whose word is a pair of brackets, is written around its element. |
| `applied text` | 104 | A type of arguments, by the word of its symbol. |
| `arg text` | 111 | A type standing as an argument: in parentheses when it has arguments of its own and is not written between brackets. |
| `arg texts` | 125 | Types standing as arguments, each as text, in their order. |
| `as texts` | 130 | Types standing alone, each as text, in their order. |
| `dim texts` | 135 | The sizes of a tensor after its element: ` * 4 * v0`. |
| `meta text` | 143 | An unknown by its place: the node and the number it was made at. |
| `sig text` | 151 | A signature as text: its parameters side by side, the last that takes the rest followed by `...`, then `=>` and the result. |
| `set text` | 155 | The set of a variable: `(v0: Int U8)`. |
| `rest texts` | 159 | The last parameter that takes the rest, when there is one. |
