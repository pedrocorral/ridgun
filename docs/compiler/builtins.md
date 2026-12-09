# src/main/ridgun/lib/builtins.ridgun: function reference

Written with the source on 2026-12-09 (ridgunc 1.1.29). One row for each function, in source order.

Source: `src/main/ridgun/lib/builtins.ridgun` (165 lines). It imports `names`. `parser`, `typecheck` and `compiler` import it.

## (top of file) (lines 1-15)
The one registry of the built-ins (ADR-0033): what the language gives without a declaration. Every phase reads it here. A built-in is a name of the last tier of every scope (ADR-0031 rule 1): a name of the program, own or imported, comes before it. A function is spelled with the words of its name joined by `_`, the spelling the reading gives a name of several words. The facts of the other phases (type, lowering) are added to the row of each function when that phase moves here (TASK-0118).

Type declared here: `RBuiltinFn = BuiltinFn String Int` (line 15): the spelling and the arity.

## The functions (lines 17-65)

| Function | Line | What it does | Cost and notes |
|---|---|---|---|
| `builtin fn rows` | 18 | Every row: the rows of the seven families below, joined. | Made once by the callers that read it (`builtin fn map`, the parser's `builtin arity entries`). |
| `text fn rows` | 22 | Texts and numbers (18). | One line: a list literal does not go across lines. |
| `tensor fn rows` | 26 | Tensors, bytes, sorting and hashes (39). | |
| `system fn rows` | 30 | Files, processes, the clock and the command line (53). | |
| `net fn rows` | 34 | The network (11). | |
| `agent fn rows` | 38 | Agents and channels (17). | |
| `list fn rows` | 42 | `map`, `filter`, `fold` and their parallel forms (9). | |
| `check fn rows` | 46 | Asserts and the counters of the memory manager (6). | |
| `builtin fn map of` | 50 | Puts each row in a map, spelling to arity. | Tail call over the 153 rows. |
| `builtin fn map` | 54 | The map of every row, made once (`idem`). | |
| `builtin fn arity` | 58 | The arity of a built-in function, -1 for a name that is none. | One search of the map. |
| `is builtin fn` | 61 | Whether a name is a built-in function. | One search. |

## Internal forms, types, constructors and the grammar (lines 63-165)

| Function | Line | What it does | Cost and notes |
|---|---|---|---|
| `is internal form` | 67 | Whether a name is a form the compiler makes: between `:` and `:`, or between `__` and `__` (ADR-0033 rule 3). Such a name is no built-in and no name of a scope; a call of one keeps its arguments. | Two slices. |
| `is prim type` | 75 | The types of numbers, texts, characters and truth (15). | Clauses on the text. |
| `is builtin type` | 94 | A primitive type or a type the runtime gives. | |
| `is runtime type` | 99 | `Unit`, `Actor`, `Agent`, `Tensor`, `Tensor_GPU`, `Maybe`, `Byte`, `Ptr`, `Channel`, `Fd`, `Socket`, `Pid`, `Any`, `SysOs`, `SysArch`. | |
| `is builtin ctor` | 119 | A primitive type used as a conversion, or a constructor the runtime gives. | |
| `is runtime ctor` | 124 | `True`, `False`, `Some`, `Nothing`, `Linux`, `MacOS`, `Windows`, `X86_64`, `Arm64`. | |
| `is grammar word` | 143 | The words the grammar reads (ADR-0033 rule 4): `to`, `in`, `as`, `with`, `not`, `and`, `or`, `xor`, `out`, `otherwise`, `agent`, `send`, `ask`. Such a word heads its own form: it is never the operand moved before a name, and a word left alone is never taken as a name of a module not seen. | Clauses on the text. |
| `begins statement` | 161 | `echo`, `send`, `ask`: a line that begins with one is a statement, never the head of a guard. | |
