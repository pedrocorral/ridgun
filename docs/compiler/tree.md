# tree.ridgun: function reference

Source: `src/main/ridgun/lib/front/meaning/tree.ridgun` (written 2026-12-13, after 1.1.68.19). One row for each function, in source order, with the line number of its `fn ::` line. It imports `ast`, `names`, `builtins`, `lexer` and `parser`; `desugar`, `resolve`, `typecheck` and `compiler` import it.

## (top of file)
What the tree of the parser says of its names, read before anything rewrites it: the number of operands of each function, constructor and field, and the generic parameters of each type (for the reading of calls); the names a pattern binds and the names an expression uses that it does not bind (for the lifting of lambdas and for the checks). It reads no text and changes no tree.

Why a file of its own: up to 1.1.68.19 these functions were in `parser.ridgun`. The parser called `resolve` and `modules` (the arities of `normalize fns`, the names, the exports), and both import the parser: one cycle of three files, against the line of stages (ADR-0047; ADR-0045 step 2). They are facts read from the tree, not the reading of tokens, so they stand after the reader. Why not in `desugar.ridgun` with the rewrites: `resolve`, `typecheck` and `compiler` need the facts and not the rewrites, and the alternatives part of the rewrites needs the free names too; in one file every user of a fact would import the rewrites.

The rows come from `parser.md`, where they were written; the line numbers are those of the new file.

## Functions

| Function | Line | What it does | Cost and notes |
|---|---|---|---|
| `collect expr list free locals` | 24 | Applies `collect expr free locals` to each expression of a list. | Tail call. |
| `collect stmt list free locals` | 29 | Collects over the statements of a block. A name bound by `let` or a mutable binding is shadowed for the statements that follow. | `name set add` on the set of shadowed names. Tail call. |
| `collect where bound vars` | 44 | Adds the names bound by `where` bindings (those with a name) to the accumulator. | `[v] :: acc` in front of the accumulator. |
| `collect where list free locals` | 50 | Collects over the expression of each `where` binding. | Tail call. |
| `collect expr free locals` | 55 | Collects the outer local names an expression uses and that are not shadowed (the names a lambda captures, the parameters alternatives use). A name counts with the tensor whose elements it reads (`read names of`). Handles a variable, a nested lambda, a call (its name counts as a variable), an index assignment, a block and `where`; every other form through `expr kids`. | The outer locals and the shadowed names are sets, and the names collected are a set with the list in the order found (`collect free names`): three searches for each name (ADR-0018 note of 1.1.51). Up to 1.1.50 three `list contains`. |
| `collect free names` | 75 | Adds each name of a list that is an outer local, not shadowed and not yet collected. The names collected are a pair: their set, and the list in the order found. | Tail call. Three set searches for each name. |
| `read names of` | 86 | The locals a name may read: itself and the tensor whose elements it reads, `a_ij` (`elements read of`) or `a__S__k` (`one letter sub`). Up to 1.1.37 `(a, n) -> \| (_, 0) => tensor sum a_i` lost the parameter `a` (FINDINGS E24). | |  |
| `elem name` | 92 | One of the functions of the row `alternatives on tuple` of `parser.md` (Guards with `=>` and pattern alternatives). |  |
| `collect pat list bound vars` | 97 | Does the same for a list of patterns. | |  |
| `collect pat bound vars` | 100 | Adds the variables a pattern binds (`PatVar`, `PatSeqBind`, inside cons, tuple and constructor patterns) to the accumulator. | `[v] :: acc` in front of the accumulator. |
| `collect poly var base` | 103 | Adds the word to the accumulator when it is one upper letter that is not there yet. | Appends to an accumulator; one `list contains` walk. |
| `collect poly vars in type` | 111 | Collects the type variables of a type: each name of one capital letter, wherever it is (a list, a tuple, a tensor element, a function type, the arguments of another type). |  |
| `collect poly vars in fields` | 121 | Collects over the type of each field. | Tail call. |
| `collect poly vars in types` | 126 | Collects over each type of a list. | Tail call. |
| `collect poly vars in variants` | 131 | Collects over the arguments of each variant. | Tail call. |
| `prepend poly arity` | 137 | Count 0: gives the list as it is. Else puts the entry (name, count) in front; a name with `.` also gets the entry of its base name. | Put-back: `[entries] :: rest` (a list just built). |
| `generic arity entry` | 143 | The entry of the arity table of one generic type: its name and its number of parameters, with no template. |  |
| `collect poly type arities` | 146 | For each type: the number of different type variables in its variants and its fields. The list ends with the built-in types that take types, from `generic runtime types` (builtins.ridgun): `Maybe` 1, `Agent` 2, `SinkAgent` 2 (1.1.36, FINDINGS E23). | Waits: `prepend poly arity` runs after the recursive call. Depth = number of types of the program. |
| `lookup arity` | 190 | Gives the value of the first entry with the name that is `-2` or `>= 0`. Gives -1 when there is none. | A walk of the list it is given. `lookup arity in` gives it the entries of one name only (ADR-0018 note of 1.1.51). |
| `has variadic param` | 161 | True when a parameter type is `TyVariadic` (written `T...`). | Only the top level of a parameter: a `...` inside a type is not a variadic parameter. |
| `fn def arity` | 166 | `variadic arity` for a variadic function, else the number of parameters. |  |
| `variadic arity` | 173 | The arity of a function whose last parameter is variadic (999): the reading of a row gives its last slot one for each operand that follows (`rd spread` of resolve, FINDINGS E219). | One home of the number. 1.1.68.140. |
| `collect fn arities` | 176 | One entry (name, `fn def arity`) for each function, then the built-in entries. | Waits: `[entry] :: (rec)`. Depth = number of functions of the program. |
| `collect variant arities` | 181 | For each variant with arguments: an entry for each spelling of the constructor (`ctor spellings`: `Ctor` and `Type.Ctor`), with the number of arguments. Variants without arguments give nothing. | Waits: `[a, b] :: (rec)`. Depth = number of variants. |
| `field list count` | 191 | Number of fields. | Waits: `1 + (rec)`. |
| `collect field arities` | 195 | For each field: the entry (name, 1); when the name has a `.`, also the entry of its base name. | Waits: `[entry] :: (rec)`. Depth = number of fields. |
| `collect type arities` | 201 | For each type without fields: its variant entries. For each type with fields: the entry (type name, number of fields), its variant entries and its field entries. | Waits: several `::` joins after the recursive call. Depth = number of types of the program. |
| `lookup arity in` | 208 | `lookup arity` on the entries of one name (`key map get`). | One search, then a walk of the entries of that name only (ADR-0018 note of 1.1.51). |

33 functions.
