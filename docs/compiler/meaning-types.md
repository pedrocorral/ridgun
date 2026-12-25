# src/main/ridgun/lib/front/meaning/types.ridgun: function reference

Written with the source of ridgunc 1.1.68.60 on 2026-12-14 (08 step 2a, TASK-0186).

The types of the language as the compiler holds them (03 §3): `Type`, `Dim`, `Sig`, and their text. Since 1.1.68.68 `TTensor` holds the row of its tensor (`Tensor` or `Tensor_GPU`), its element and its dimensions (A71). A written type is read into a `Type` once, at stage 3 (08 step 2e); no stage holds a type as text. The file stands in front/meaning, not in front/check where 03 names it: stage 3 makes the types, and front/check is to its right in the line of the folders (02; ASSUMPTIONS A41).

| Function | Line | What it does | Notes |
|---|---|---|---|
| `Type` | 26 | `TCon`: a type symbol and its arguments (`Int`, `[A]` by the symbol of lists, `Maybe Int`, a record, a union). `TFun`: the parameters and the result. `TTensor`: the tensor type (`Tensor`, `Tensor_GPU`), the element and the shape. `TVar k`: variable k of the signature in hand, fixed in its body. `TMeta`: an unknown, solved at stage 5. `TError`: the type of what could not be read, said once where it was made. |  |
| `with args` | 30 | A type of a declaration of a type with its variables the arguments given: variable j is argument j; one past them, written in the declaration with no argument, is what `past` gives. | 1.1.68.165 |
| `inner types` | 45 | The types directly inside a type, in the order they are written: the `kids` of the walk of a type (03 §9). The dimensions of a tensor are no types; `sizes in` reads them. | |
| `is tensor type` | 57 | Whether a type is a tensor. | Here, the home of `Type`, since the solver (`values met`) and the typed tree both read it; it was in front/check/typed.ridgun. |
| `Dim` | 71 | A dimension of a tensor: a size, variable k of the signature (`Tensor[U32 * n]`), an unknown size, solved at stage 5 as a type is (05, Shapes), or a size the program knows only when it runs (what stage 5 leaves of an unknown size nothing fixes). |  |
| `Shape` | 76 | The shape of a tensor (05, Shapes): one size for each of its axes; `AnyRank`, that of a type that writes no sizes (`Tensor[U8]`): how many axes there are is not known; or a shape stage 5 has not found yet, which it solves as an unknown type. No list of no sizes stands for either of the last two. |  |
| `shape of sizes` | 79 | The shape a list of written sizes says: with none written, any rank. |  |
| `rows sized` | 85 | Whether sizes write rows: more than one, each after the first known. A tensor of one axis given where they are written is the rows of its elements (FR-COMP-034 point 13). |  |
| `known size` | 88 | — |  |
| `shape dims` | 96 | The sizes a shape gives, one for each axis; none when its rank is not known. |  |
| `dim at` | 103 | The size of the axis at a place; one the run knows where the type writes no axis there. | 1.1.68.174 |
| `shape mapped` | 108 | — |  |
| `Sig` | 118 | A signature: the types of the parameters, the type of a last parameter that takes all that follows (`T...`), the result (several results are one tuple), the number of its variables, and the types a variable may be when the registry writes that its place is one of several types (a variable with no set may be any type). |  |
| `Namer` | 123 | How the names in a type are written: a symbol by its row; a variable of a signature by the letter written for it in a diagnostic, by its number in a dump (`numbered var`); an unknown as `_` in a diagnostic, by its place in a dump (`meta text`). |  |
| `numbered` | 125 | — |  |
| `numbered var` | 128 | — |  |
| `type as text` | 136 | A type as text, each symbol by the name the given function gives it; an argument with arguments in parentheses; `v0` a variable, `?3.1` and `?l2` the unknowns, `!` the error. | The text of the dumps and of the diagnostics of stage 5. |
| `applied text` | 148 | A type of arguments, by the word of its symbol. |  |
| `arg text` | 155 | A type standing as an argument: in parentheses when it has arguments of its own. | Names every constructor (03 §9). |
| `arg texts` | 168 | The arguments as texts, in order. |  |
| `as texts` | 172 | The types as texts, in order. |  |
| `dim texts` | 176 | The dimensions of a tensor, each after ` * `. |  |
| `meta text` | 183 | An unknown: `?n.k`, or `?lk` for the type of a local. |  |
| `sig text` | 191 | A signature: the parameters side by side, a last one that takes the rest with `...`, then `=>` and the result. |  |
| `set text` | 195 | The set of a variable: `(v0: Int U8)`. |  |
| `rest texts` | 198 | The parameter that takes the rest, as one text, or none. |  |

Tests: src/test/ridgun/test core.ridgun (types checks), tests/runtime/run-core.sh.
