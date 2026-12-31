# src/main/ridgun/lib/front/meaning/types.ridgun: function reference

Written with the source of ridgunc 1.1.68.60 on 2026-12-14 (08 step 2a, TASK-0186).

The types of the language as the compiler holds them (03 §3): `Type`, `Dim`, `Sig`, and their text. Since 1.1.68.68 `TTensor` holds the row of its tensor (`Tensor` or `Tensor_GPU`), its element and its dimensions (A71). A written type is read into a `Type` once, at stage 3 (08 step 2e); no stage holds a type as text. The file stands in front/meaning, not in front/check where 03 names it: stage 3 makes the types, and front/check is to its right in the line of the folders (02; ASSUMPTIONS A41).

| Function | Line | What it does | Notes |
|---|---|---|---|
| `Type` | 26 | `TCon`: a type symbol and its arguments (`Int`, `[A]` by the symbol of lists, `Maybe Int`, a record, a union). `TFun`: the parameters and the result. `TTensor`: the tensor type (`Tensor`, `Tensor_GPU`), the element and the shape. `TVar k`: variable k of the signature in hand, fixed in its body. `TMeta`: an unknown, solved at stage 5. `TError`: the type of what could not be read, said once where it was made. |  |
| `with args` | 30 | A type of a declaration of a type with its variables the arguments given: variable j is argument j; one past them, written in the declaration with no argument, is what `past` gives. | — |
| `inner types` | 45 | The types directly inside a type, in the order they are written: the `kids` of the walk of a type (03 §9). The dimensions of a tensor are no types; `sizes in` reads them. | |
| `with inner` | 54 | A type with other types in the place of those directly inside it, as many as it has and in their order. | |
| `type numbers` | 68 | A type as numbers, from the outside in: two types are one when their numbers are, and what is kept by types is kept in the order of them (`lists order`). Each part says how many follow it, so no two types write one list. | |
| `numbers of types` | 79 | — | |
| `shape numbers` | 82 | — | |
| `dim numbers` | 88 | — | |
| `meta numbers` | 95 | — | |
| `sig numbers` | 105 | The types of a signature as numbers: two signatures are of one function when these are (04, 3d). The variables are numbered as they are met, so their names are apart. | |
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
| `common sets` | 121 | The common part of two sets of types; with no set on the other unknown, the first set. | — |
| `holds error` | 125 | Whether a type holds the error type at any depth. | — |
| `crossing part` | 138 | A part that a value that crosses does not share: a tensor; and one whose type does not say what it holds, a parameter or a function (what it captured). | — |
| `unsaid part` | 187 | A part whose type does not say what it is: a parameter, or one left out. | |
| `is function` | 151 | A function the body cannot see: one held by a local, given to it or made by it, may be called where it goes. | — |
| `meta here` | 156 | The unknown a type is. | — |
| `written sizes` | 167 | The sizes a tensor type writes, when it writes them all. | — |
| `dim written` | 172 | — | — |
| `local type` | 176 | The type variable that stands for the type of a local. | — |
| `message params` | 179 | — | — |
| `result twice` | 184 | — | — |
| `type of parts` | 189 | Whether every value of a type has parts, `every` the declared types that say so. | — |
| `type head` | 243 | — | |
| `alike outside` | 253 | Whether two types are one but for their parts: of one head, with as many parts, and of one shape. | |
| `type shape` | 258 | — | |
| `size number` | 264 | The number of a size the program writes; none of any other. | |

Tests: src/test/ridgun/test core.ridgun (types checks), tests/runtime/run-core.sh.
