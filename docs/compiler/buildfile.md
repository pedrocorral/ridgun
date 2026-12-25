# buildfile.ridgun: function reference

The build file (`build.ridgun`) read by the parser of the language (ADR-0038): the entries it declares, its dependencies and its literals, as `ridgunc values` writes them.

## `lib/front/read/buildfile.ridgun` (203 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `RFileValue` | 29 | A value of the build file: a literal with its place, the code of a value with its place, or the error said. |
| `file values` | 32 | The values of a build file read from its text: the values of its items, or its read faults as error values. |
| `values made` | 38 | The values collected by the fold over the items, without its pending name. |
| `item values` | 44 | The values so far, and the name of the declaration a clause gives its value to: none after an item that declares no value. A clause at the level of the file belongs to the signature before it, as one nested in it does (stage 3). |
| `value name` | 57 | A declaration of a value: a signature with no type among its slots under any header that declares a function (`fn ::`, `op ::`, `idem ::`; ADR-0038, E413); an `arch ::` declaration is no value. |
| `is type slot` | 63 | Whether a slot of a declaration is a type. |
| `clause value` | 70 | The value of a clause body for a named item: a literal when the body is one, otherwise code with its place. |
| `value expr` | 79 | A body is its expression: a block of one expression, a row of one item. |
| `file literal of` | 109 | The literal a build file expression stands for: text, a whole number, a Bool or a list of literals; none for anything else. |
| `text literal` | 142 | A text with no code in it. |
| `list literal` | 147 | A list literal from a list of expressions, none if any of them is not a literal. |
| `file value named` | 154 | The value of the declaration named `name` (its words apart). |

When you change a function, change its row.

## `lib/common/filevalues.ridgun` (63 lines)

The values of a build file as they go from `ridgunc values` to who asked (FR-TOOL-007): a value, and the line that says it. `stable` reads the line back (stable/answers) by the same types and the same table of escapes. A value written in a file: a text, a whole number, a truth, or a list of these. What a declaration of a file holds: a literal, or code, with the place it is written at. A declaration as a line says it: its name with its words apart, the bytes of the file its value takes, from the first to the one after the last, and what it holds. ── Written ──

| Function or type | Line | What it does |
|---|---|---|
| `FileLiteral` | 14 | A value written in a file: a text, a whole number, a truth, or a list of these. |
| `ValueHeld` | 17 | What a declaration of a file holds: a literal, or code, with the place it is written at. |
| `ValueLine` | 21 | A declaration as a line says it: its name with its words apart, the bytes of the file its value takes, from the first to the one after the last, and what it holds. |
| `value line text` | 25 | The line of a value. |
| `held value text` | 28 | What the line says after the name. |
| `file literal text` | 34 | A literal as the lexer reads it: the bytes of a text that a literal does not hold as they are, by their escapes. |
| `escaped text` | 41 | A text with each byte of `written escapes` written by its escape. |
| `written escapes` | 45 | The bytes a literal writes by an escape, each with it; the backslash first, since the others write one. |
| `literal texts` | 51 | The texts of a value: the text itself, or the texts of a list. |
| `values listed` | 55 | The values of a list; a value of one piece has none. |
| `texts here` | 60 | The text a value is itself. |

**Why the form of the lines has a module of its own** (`common/filevalues`). `ridgunc values` writes a line for each value and `stable` reads it back. The types of a value and the table of escapes are one fact for both, so they stand in a part of level 1 that both import. The reading stands in `stable` (`stable/answers`), the one program that reads the lines: in the compiler it would be code no program of it reaches. Not chosen: to read the literal back with the parser of the language. `stable` would then hold a stage of the compiler, and FR-TOOL-008 says that it asks.
