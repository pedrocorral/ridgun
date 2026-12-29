# src/main/ridgun/lib/front/meaning/symbols.ridgun: function reference

Written with the source of ridgunc 1.1.68.60 on 2026-12-14 (08 step 2a, TASK-0186).

The kinds, templates, bodies and facts of a declaration (03 §2), which the rows of stage 3b hold (`Decl`, front/meaning/declare; ASSUMPTIONS A48). The table itself is `Rows`: 1.1.68.95 deleted `Symbols` and `SymInfo`, which only the verifier and the dump of N still read, so stage 4 and its tools read one table (STONE law 3).

| Function | Line | What it does | Notes |
|---|---|---|---|
| `SymKind` | 19 | What a declaration declares. | |
| `Slot` | 25 | A place of a template: a word of the name, or a hole for an operand. `add _ to _` is [Word "add", Hole, Word "to", Hole]; an operator is a template too (`_ + _`). `Pack` is a hole that takes one operand or more up to the word after it, several as one tuple (FR-COMP-009 point 2: `send 2 3 to t` sends `(2, 3)`); `Rest` takes the operands to the end. | |
| `Body` | 37 | Where the code of a symbol comes from: the clauses of the source; row k of the registry, which stage 7 lowers to the operation of its row (`Prim`); or row k as a map, of a tensor when its collection is one, by its `Mapping` (`BodyMap`: stage 7 makes it a map of M), else by its row. | |
| `Variant` | 40 | A variant of an `arch` function: the processor it is for (`on x64`) and the span of its clause. | |
| `Attrs` | 44 | The facts of a declaration: exported, opaque (a type whose parts its module alone sees), `idem`, `arch` with its variants, `mut` (a field that may be set). | |
| `no attrs` | 47 | The facts of a declaration that says none. |  |
| `slots as text` | 51 | A template as written in a signature, a hole as `_`: `add _ to _`. |  |
| `slot texts` | 54 | The slots as texts, in order: a word, `_` for a hole, `_...` for a hole that takes the rest. | 1.1.68.79: `Rest` |
| `is operator template` | 64 | Whether a template is an operator's: one word, the spelling of an operator, placed as the template of that operator places it. The built-in `_ + _` is, and so is an overload `op :: Vec + Vec`; `mask xor _ _` is a name. | — |
| `operator slots` | 71 | The template of an operator that is a call: its word between two holes, or before its one hole when it stands before its operand (`not _`); none for a form of the language (`is call`). | — |
| `slot words` | 77 | The words of a template, in order. | — |
| `operator placed` | 84 | Whether a template is the one of an operator found by its word. | — |
| `value slot` | 89 | A slot of a template that takes a value: a hole, or the rest. | — |
| `slots template` | 98 | The template of a signature: its words, a number of the name as a word, a mark by its spelling, a hole for each type, of kind `Rest` for a type written `T...`; nothing when a mark is not in the table the parser read it from. | — |
| `arch variants` | 110 | The clauses written for one processor: `twice a on x64 = …` is the variant `x64`, by 1; `twice a on x64 by 4 = …`, by 4. | — |

Tests: src/test/ridgun/test core.ridgun (the checks of the rows), tests/runtime/run-core.sh.
