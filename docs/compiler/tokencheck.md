# tokencheck.ridgun: function reference

Source: `src/main/ridgun/lib/front/read/tokencheck.ridgun` (from 1.1.68.26; before at the end of `front/meaning/modules.ridgun`). The errors the tokens of one file show before it is parsed: an integer out of range, a character the lexer does not know, a line against the column rule, a tensor whose element type is not a number, a type parameter of one capital letter, the use of `Option`. Each reads the tokens alone, so it belongs to the reader (04 stage 1); the module pass calls them for every file. One row for each function, in source order.

| Function | Line | What it does | Cost and notes |
|---|---|---|---|
| `sig fn name` | 14 | Joins the lower-case words at the start of the tokens with spaces: the name of the function a `fn ::` declares. | |
| `in fn text` | 21 | Gives ` in function '<name>'`, or "" when the name is not known. | |
| `shown char` | 25 | For a code from 33 to 126: the character in quotes and a space. Else "". | |
| `unknown char error fault` | 32 | Gives the error for a character the lexer does not know (`TokBadInt "char <code>"`): "unknown character '<c>' (code <n>) in function '<name>': it is not part of the language outside a text in quotes or a comment". | The character is shown only when it can be printed (`shown char`). |
| `layout message` | 36 | The text of an error of the column rule: a result line not further right than its `=`, or a closer the language does not have (FR-COMP-041). | |
| `layout error fault` | 40 | The syntax error of the column rule at a place, from the layout token the lexer left. | |
| `int lit error fault` | 44 | Gives the error (`RError`, a syntax error) with that message, followed by ` in function '<name>'` when the function name is known (`in fn text`; 1.1.12 joins `int lit fn range msg`). Up to 1.1.57 it was a function `__syntax_error__` (`int lit error fndef`). | |
| `tensor open tok` | 48 | True for `[`, the index `[` and `(`. | |
| `tensor elem sep tok` | 54 | True for `*`, `,` and `]`. | |
| `is bad tensor elem` | 60 | True for `Tensor_GPU`, an opening token, an upper-case element name that is not a numeric type, and a separator. | Tests `Tensor_GPU` only. `tensor word` (`Tensor` or `Tensor_GPU`), which nothing called, was deleted in 1.1.12. |
| `tensor elem msg` | 64 | Gives the message `Tensor_GPU element type '<el>' is not supported: a Tensor_GPU holds numbers only (...)`. | |
| `tensor elem error fault` | 67 | Gives the error with that message, and the function name when it is known. | |
| `int lit errors` | 73 | Walks the tokens with the token before and the name of the current function. Adds an error for each `TokBadInt` (a character the lexer does not know when its text starts with `char `: `unknown char error fndef`; a mark of the layout pass when it starts with `layout `: `layout error fndef`; else an integer out of range), for each `TokIntMin` that does not follow a minus, and for each bad `Tensor_GPU` element type. | Runs over the whole token list; tail call. `acc :: [error]` at each error. |
| `is one capital` | 90 | True for a name of one character that is an upper-case identifier. | |
| `skip to type body` | 94 | Drops the tokens up to the `=` of a type declaration, or up to the end of the line; gives the rest with that token in front. | Builds `[TokEquals] :: rest` again. |
| `one letter message` | 100 | For a type: "the type '<n>' is named inside a type declaration, where a name of one capital letter is read as a type variable: give the type a longer name". For a constructor: "the constructor '<n>' has a name of one capital letter, which a pattern reads as a variable: give it a longer name". | |
| `one letter name error fault` | 104 | Gives the error with `one letter message`. | |
| `one letter errors loop` | 108 | Walks the tokens. Inside a `type` declaration, after its `=`: a constructor (after `=` or a bar) with a name of one capital letter is an error; a name of one capital letter that is the name of a type of the program is an error. A `::` ends the declaration. The declared name and its parameters are skipped (`skip to type body`). | `acc :: [error]` at each error. Tail call. |
| `one letter type names` | 121 | Collects, without repeats, the names of one capital letter that follow `type` at the start of a line. | `acc :: [n]`; `list contains` on the names found. |
| `one letter type errors` | 136 | Gives the errors about names of one capital letter (such a name is a type variable): finds the types of the program with such a name (`one letter type names`) and runs `one letter errors loop`. | Two walks of the whole token list. Called by `parse tokens`. |
| `old option name` | 143 | `Option`, written in two parts so that a rewrite of the sources leaves it (FR-COMP-038). | |
| `old option use` | 147 | Where the tokens first name `Option`: "" when they do not, "-" when that token has no place. | |
| `declares old option` | 154 | True when the tokens declare a type named `Option` (then the name is the program's own). | |
| `old option place` | 161 | The place of the error: "" for "-". | |
| `old option message` | 165 | The text of the error: `Option` is written `Maybe`, and its empty value `Nothing`. | |
| `old option errors at` | 169 | The error of the old form of options at its place, when nothing declares it. |  |
