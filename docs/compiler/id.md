# src/main/ridgun/lib/common/id.ridgun: function reference

Source: `src/main/ridgun/lib/common/id.ridgun` (module `id`, 1.1.68.24, 08 step 0.4). It imports nothing. In 1.1.68.24 only `common/span`, `common/diag` and `src/test/ridgun/test common.ridgun` use it; the stages use it from step 0.2b and step 1 on (08).

## Why
03 §1: everything named is known by a number after stage 3. Each kind of number is its own type, so a file number cannot be given where a symbol number is asked: the checker refuses it. Two things with the same text are two numbers.

| Type | Constructors | What it names |
|---|---|---|
| `File` | `File Int` | A file read, in the order it was first reached. |
| `Sym` | `Sym Int` | A row of the table of symbols. |
| `Local` | `Local Int` | A name bound in a function, numbered from 0 in that function. |
| `Meta` | `At Int Int`, `OfLocal Local` | An unknown type, known by its place: unknown k of node n, or the type of a local (03 §1). |

| Function | What it does | Cost and notes |
|---|---|---|
| `file number` | The number of a `File`. | Reads one field. |
| `sym number` | The number of a `Sym`. | Reads one field. |
| `local number` | The number of a `Local`. | Reads one field. |
