# buildfile.ridgun: function reference

The build file (`build.ridgun`) read by the parser of the language (ADR-0038): the entries it declares, its dependencies and its literals, as `ridgunc values` writes them.

## `lib/front/read/buildfile.ridgun` (203 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `FileLiteral` | 27 | A build file (`build.ridgun`, a plugin file, `omni.lock`) is read once, by stage 2, as any Ridgun file: each declaration without operands is a value, its body a literal (a text, a whole number, `True`, `False`, or a list of these), with the bytes of the file it takes. `ridgunc values` gives them, `stable` takes every value from there, and a build reads its `dependencies` by it. `FileValue name literal start end`: the name with its words apart (`project name`), and the bytes where the value starts and where it ends (the byte after it). `FileCode name start end`: a declaration without operands whose body is code, not a literal (a plugin file holds functions); the tool that needs it as a value says so, with its place. `FileValueError`: what stage 2 said of the file, which does not read. |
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
| `file literal text` | 155 | A literal as the lexer reads it back: a backslash, a double quote, a newline, a tab and a carriage return by their escapes, a brace doubled. |
| `escaped text from` | 162 | The text of a range of a string with its special characters escaped, joined onto an accumulator. |
| `escaped char` | 167 | The escape of one character: backslash, quote, newline, tab, return and braces are escaped, others stay. |
| `file value named` | 178 | The value of the declaration named `name` (its words apart). |
| `literal texts` | 186 | The texts of a value: the text itself, or the texts of a list. |
| `values listed` | 190 | The values of a list; a value of one piece has none. |
| `texts here` | 195 | The text a value is itself. |
| `written texts` | 202 | The texts of a literal as `ridgunc values` writes it (`file literal text`): the literal read as the body of a declaration, by the one reader of the values of a file; none for a literal that is no text and no list of texts. `stable` reads the lines of `ridgunc values` with it. |

When you change a function, change its row.
