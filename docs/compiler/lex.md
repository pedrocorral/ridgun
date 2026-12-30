# src/main/ridgun/lib/front/read/token.ridgun and lexer.ridgun: function reference

Source: `src/main/ridgun/lib/front/read/token.ridgun` (module `token`) and `src/main/ridgun/lib/front/read/lexer.ridgun` (module `lexer`), 1.1.68.33, 08 step 1a (TASK-0178). Stage 1a of 04: the bytes of one file to its tokens, each with its span, in one pass. The reader in use is the one of `lexer.md` and `parser.md` (in `front/read/rtree/` from 1.1.68.33); step 2 (TASK-0172) makes the parser read these tokens and deletes that folder.

## Why
15 §1: a token is the longest thing that can start at a byte. The class of that byte, in the mode in hand, chooses one function, and nothing reads past its token or back. Operators come from the table of marks of the registry (`mark spellings`), so a new operator is a row, not a clause. No keyword is decided: `fn`, `with`, `True` are words and names.

A number out of range, a byte that is no part of the language and a text not closed are each a diagnostic at their bytes (`Out`, `compose.md`); for the first two a `TBad` token holds their place. No value is made up.

Texts (FR-COMP-039 as decided on 2026-12-13): in a text `{{` and `\{` write a brace, and every other `{` opens code, read by the same loop in code mode up to its `}`. The forms the reader in use still keeps as characters (a `{` whose code starts with a quote, an empty `{}`, a `{` with no `}` on its line) are in no source of the suites or of the compiler (checked on 2026-12-13 over the 964 sources).

## Measured
`tests/runtime/run-lexer.sh` (TS-COMP-055): 10 000 and 20 000 lines of 17 tokens, time and peak memory each under the n log n bound. On 2026-12-13 every source of the suites and of the compiler (964 files, 1 060 033 tokens) lexed with no diagnostic but the four cases written to fail, each with the words its case expects. Per token the new lexer takes 1.56 µs and 528 bytes against 1.09 µs and 445 bytes for the reader in use (FINDINGS B35).

| Function | File | Line | What it does | Cost and notes |
|---|---|---|---|---|
| `TokKind` | token.ridgun | 30 | The kinds of token: words, names, numbers with their value, reals, raw texts, the parts of a text (open, piece with its escapes read, code open and close, close), marks by their row in the table, brackets, new lines, comments, bad bytes. `TCut` (1.1.68.129): made by the layout where a line cuts a group, an end of what is read there. | No keyword is a kind: the parser knows where the grammar asks for one. |
| `Token` | token.ridgun | 54 | A kind and the span it was written in. | A token holds no copy of the source and no line number: its text is the bytes of its span. |
| `Nest` | token.ridgun | 59 | Where a token stands in the nesting: it opens or closes a group the source writes (`(`, `[`, the code of a text), opens a part the layout makes, starts its next element, ends it, or none of these. |  |
| `LinePart` | token.ridgun | 62 | What a token is to the lines: a break, a comment, or code. |  |
| `InText` | token.ridgun | 66 | What a token is inside a text: a piece with its escapes read, the start of its code, its end; or no part of a text. |  |
| `closes kind` | token.ridgun | 73 | The closer of each group: `(` `)`, `[` `]`, the code of a text and its end; read by the layout and the cursor, so that a closer ends the group of its kind (1.1.68.129). | 1.1.68.129 |
| `nest of` | token.ridgun | 80 | The nest of a kind. | With `line part of`, `mark row of` and `text part of`, a question asked by class: each names every kind (03 §9), so the layout, the cursor and the parser keep no list of kinds of their own and a new kind is placed once in each. Each answers by its match alone: a record of the four facts made at each question cost the parser a quarter of its time (20 000 lines, 1 300 to 1 750 ms). |
| `line part of` | token.ridgun | 107 | The part of a line of a kind. |  |
| `mark row of` | token.ridgun | 134 | The row of a mark in the table of marks; none for any other kind. |  |
| `text part of` | token.ridgun | 161 | The part of a text of a kind. |  |
| `bytes of` | token.ridgun | 188 | The bytes of the token `t` of the source `src`. | — |
| `is written` | token.ridgun | 193 | Whether the token `t` of the source is written `w`: read in the source, where most words differ in their length, with no text made of it. | — |
| `inside quotes` | token.ridgun | 199 | The bytes between the first and the last byte of a token: a text in single quotes, without them. | — |
| `spells a type` | token.ridgun | 204 | True when the last part of a word, after its last `.`, starts with a capital: `d.Config` is a name written with its module. A word has a letter after each of its points (`word end`). | — |
| `is end kind` | token.ridgun | 208 | The questions of nesting, each read from the nest of the kind (front/read/token, `nest of`). | — |
| `is open kind` | token.ridgun | 217 | `TOpen` and the openers of groups. | — |
| `Mode` | lexer.ridgun | 31 | A text or the code of a text being read, with the byte that opened it. |  |
| `Class` | lexer.ridgun | 35 | The class of the byte in hand in the mode in hand; it chooses one leaf. |  |
| `Lex` | lexer.ridgun | 54 | The state: the byte in hand, the source, its length and file, the marks and their first bytes, the tokens made, the open modes, the diagnostics. |  |
| `lex` | lexer.ridgun | 67 | The tokens of the source of a file, with the marks it is given (`mark spellings`): `start lex`, `until stable take token by lex_at`, `tokens of`. | The combiner of 15 §5. One pass: each step moves `lex_at` past one token or stops. |
| `take token` | lexer.ridgun | 71 | The token that starts at the byte in hand, chosen by its class. | One `->` over `Class`, one leaf for each. |
| `start lex` | lexer.ridgun | 89 | The state at byte 0. |  |
| `marks by byte` | lexer.ridgun | 95 | The marks by their first byte, each with its row, those of one byte from the longest to the shortest: the first that is written at a place is the longest one there, and no mark after it is looked at. |
| `mark placed` | lexer.ridgun | 99 | The table of marks with one more among those of its first byte. | |
| `by length` | lexer.ridgun | 103 | The marks `ms`, longest first, with one more at its place. |
| `tokens of` | lexer.ridgun | 111 | The tokens in their order; the diagnostics in their order, then one for each text or code still open. |  |
| `class at` | lexer.ridgun | 116 | The class of the byte in hand. | Never reads the next byte. |
| `class of` | lexer.ridgun | 121 | The class of a byte in a mode: in a text, the end of the source ends the loop, a `"` ends the text, a `{` is `BraceOpen`, any other byte is part of it; in the code of a text, a `}` ends the code; anywhere else, `code class`. |  |
| `code class` | lexer.ridgun | 132 | The class of a byte outside a text: the end, a small letter or `_`, a capital, a digit, a quote, a single quote, a space (space, tab, carriage return), a new line, a bracket, the first byte of a mark, else a stray byte. |  |
| `word token` | lexer.ridgun | 151 | A word: letters, digits and `_`, and a `.` before a letter (`m.name`). |  |
| `word end` | lexer.ridgun | 154 | The end of a word: letters, digits, `_`, and a `.` followed by a letter. |  |
| `number token` | lexer.ridgun | 162 | A number: hex after `0x`, a real with a point or an exponent, else a whole number and a unit. |  |
| `decimal token` | lexer.ridgun | 168 | After the digits: a point and a digit or an exponent make a real; else a whole number with its unit. |  |
| `whole token` | lexer.ridgun | 176 | A whole number from its digits and its unit: out of range, or its value. |  |
| `whole value` | lexer.ridgun | 181 | The value of the digits, read as minus their value so that 2^63 can be held, times the unit; out of range gives a `TBad` and a diagnostic. | `TNumMin` for 9223372036854775808, a number only after a minus. |
| `negated digits` | lexer.ridgun | 188 | The value of the digits as minus their value, `_` skipped; `Nothing` past the smallest Int. | Minus, so that 9223372036854775808 can be held for `TNumMin`. |
| `negated digit` | lexer.ridgun | 194 | One more digit, or `Nothing` when it would go past the smallest Int. |  |
| `hex token` | lexer.ridgun | 199 | The value of hex digits; out of range or no digit gives a `TBad` and a diagnostic. |  |
| `significant hex` | lexer.ridgun | 206 | The number of hex digits after the leading zeros, `_` skipped. | More than 16 is out of range. |
| `hex value` | lexer.ridgun | 213 | The value of hex digits, `_` skipped. |  |
| `hex digit` | lexer.ridgun | 219 | The value of one hex digit. |  |
| `is hex` | lexer.ridgun | 225 | A hex digit, small or capital. |  |
| `digits end` | lexer.ridgun | 228 | The end of digits, a `_` between two of them included. |  |
| `exponent end` | lexer.ridgun | 235 | The end of an exponent: `e` or `E`, a sign or none, and digits; the same place when none starts there. |  |
| `number units` | lexer.ridgun | 243 | The units a whole number may end with and what each multiplies it by. | Data, read by `unit at`. |
| `unit at` | lexer.ridgun | 248 | The unit written at a place and its length, `(1, 0)` for none; a unit is not followed by a byte of a word (`_sx` is no unit). | Reads `number units`. |
| `out of range` | lexer.ridgun | 254 | The `TBad` and the diagnostic of a number out of range: the words of the language (`integer literal ... is out of range for Int`). |  |
| `brace in text` | lexer.ridgun | 258 | In a text: `{{` is a piece `{`, any other `{` opens its code. | FR-COMP-039 as decided on 2026-12-13. |
| `text piece` | lexer.ridgun | 266 | A piece of a text up to its `"`, a `{` that opens code, or the end; escapes and `}}` read once. | The bytes are copied a run at a time. |
| `escaped` | lexer.ridgun | 282 | The byte an escape stands for: `\n`, `\t`, `\r`; any other byte is itself. |  |
| `raw close` | lexer.ridgun | 289 | A text in single quotes, as written, up to the next `'`. |  |
| `mark token` | lexer.ridgun | 297 | A comment, or the longest spelling of the table of marks at the byte in hand. | A spelling that ends with a letter is not followed by one: `||mapper` is `||` and a word. |
| `mark read` | lexer.ridgun | 304 | The first of the marks `ms` that is written at the byte in hand, the longest there (`marks by byte`); a byte that starts none is no token. |
| `mark fits` | lexer.ridgun | 311 | A spelling is written at the byte in hand, and one that ends with a byte of a word is not followed by one. |  |
| `line end` | lexer.ridgun | 316 | The end of the line: a new line or the end of the source. | For a comment. |
| `past spaces` | lexer.ridgun | 322 | The first byte from `i` on that is no space, in a source of `len` bytes. |
| `unknown byte` | lexer.ridgun | 330 | A byte that starts no token: a `TBad` up to the end of its character, and the diagnostic `unknown character '$' (code 36): ...`. | The words of `tokencheck` of the reader in use, so both readers say one thing (step 2 deletes `tokencheck`). |
| `unknown char text` | lexer.ridgun | 333 | `unknown character 'c' (code n): it is not part of the language outside a text in quotes or a comment`. |  |
| `shown byte` | lexer.ridgun | 336 | The character between quotes when it prints (33 to 126), else nothing. |  |
| `stray end` | lexer.ridgun | 342 | The end of a stray byte and of the bytes that go on its character (10xxxxxx). |  |
| `emit` | lexer.ridgun | 356 | A token from the byte in hand to `to`, and the byte in hand moved past it and the spaces after it. | Each step takes the state apart once and makes it once: a state given to a step and then read held the list of tokens twice, and the list was copied at each text. The spaces go with the token before them, as they start none: a round of their own made the whole state again for each word (E622). The spaces of a text are its own: no token this function makes there ends before one. |
| `open mode` | lexer.ridgun | 360 | A token of one byte that opens a text or its code, and that mode opened. |  |
| `close mode` | lexer.ridgun | 364 | A token of one byte that closes a text or its code, and the modes left after it. |  |
| `bad token` | lexer.ridgun | 368 | A `TBad` token from the byte in hand to `to`, and the diagnostic that says why. | — |
| `not closed` | lexer.ridgun | 372 | A diagnostic for each text and code still open at the end, at the byte that opened it. |  |
| `has byte` | lexer.ridgun | 382 | Whether the source has a byte at a place and it is the one given: past the end there is none to compare. | Never a number that stands for no byte. |
| `byte fits` | lexer.ridgun | 386 | Whether the source has a byte at a place and it is of the kind a function tells. | As `has byte`. |
| `is space byte` | lexer.ridgun | 389 | A space, a tab or a carriage return. |  |
| `goes on a character` | lexer.ridgun | 393 | A byte that goes on a character of several bytes. |  |
| `text byte` | lexer.ridgun | 272 | The byte of a piece of a text at a place: its end, a brace, an escape or a byte of the text. |  |
| `spelled at` | lexer.ridgun | 397 | A text is written at a place of the source. |  |

## `lib/front/read/roles.ridgun` (36 lines)

The role of a mark at the end of a line and at the start of the next (04 stage 1b): what the layout reads to place a line, and the printer to write a list of options on the line it had. A file of types (09 §9). What a mark of the table of marks, or a word of `body words`, does to the lines: it asks for a body on the next line (`=`, `=>`, `do`); it asks for a body at the end of a line and goes on with the line before at its start (`->`); it starts an option of the list of `|` (1) or of `||` (2); it is no part of the language (`|.`, `||.`, FR-COMP-041 point 9); it stands alone (`,`, `...`, `@`: a line does not go on after it); or it is an operator, which waits for its right operand. True for a role that asks for a body (`=`, `=>`, `do`, `->`): after it a `|` or `||` starts a list of options inside the line (the printer reads the same rule to write such a list on its line).

| Function or type | Line | What it does |
|---|---|---|
| `Role` | 15 | What a mark of the table of marks, or a word of `body words`, does to the lines: it asks for a body on the next line (`=`, `=>`, `do`); it asks for a body at the end of a line and goes on with the line before at its start (`->`); it starts an option of the list of `\|` (1) or of `\|\|` (2); it is no part of the language (`\|.`, `\|\|.`, FR-COMP-041 point 9); it stands alone (`,`, `...`, `@`: a line does not go on after it); or it is an operator, which waits for its right operand. |
| `structural marks` | 17 | The marks that do something to the lines, with their roles. |
| `line role of` | 22 | — |
| `opens body` | 30 | True for a role that asks for a body (`=`, `=>`, `do`, `->`): after it a `\|` or `\|\|` starts a list of options inside the line (the printer reads the same rule to write such a list on its line). |
