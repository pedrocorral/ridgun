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
| `TokKind` | token.ridgun | 29 | The kinds of token: words, names, numbers with their value, reals, raw texts, the parts of a text (open, piece with its escapes read, code open and close, close), marks by their row in the table, brackets, new lines, comments, bad bytes. `TCut` (1.1.68.129): made by the layout where a line cuts a group, an end of what is read there. | No keyword is a kind: the parser knows where the grammar asks for one. |
| `Token` | token.ridgun | 31 | A kind and the span it was written in. | A token holds no copy of the source and no line number: its text is the bytes of its span. |
| `Nest` | token.ridgun | 36 | Where a token stands in the nesting: it opens or closes a group the source writes (`(`, `[`, the code of a text), opens a part the layout makes, starts its next element, ends it, or none of these. |  |
| `LinePart` | token.ridgun | 39 | What a token is to the lines: a break, a comment, or code. |  |
| `InText` | token.ridgun | 43 | What a token is inside a text: a piece with its escapes read, the start of its code, its end; or no part of a text. |  |
| `closes kind` | token.ridgun | 50 | The closer of each group: `(` `)`, `[` `]`, the code of a text and its end; read by the layout and the cursor, so that a closer ends the group of its kind (1.1.68.129). | 1.1.68.129 |
| `nest of` | token.ridgun | 56 | The nest of a kind. | With `line part of`, `mark row of` and `text part of`, a question asked by class: each names every kind (03 §9), so the layout, the cursor and the parser keep no list of kinds of their own and a new kind is placed once in each. Each answers by its match alone: a record of the four facts made at each question cost the parser a quarter of its time (20 000 lines, 1 300 to 1 750 ms). |
| `line part of` | token.ridgun | 82 | The part of a line of a kind. |  |
| `mark row of` | token.ridgun | 108 | The row of a mark in the table of marks; none for any other kind. |  |
| `text part of` | token.ridgun | 134 | The part of a text of a kind. |  |
| `Mode` | lexer.ridgun | 29 | A text or the code of a text being read, with the byte that opened it. |  |
| `Class` | lexer.ridgun | 33 | The class of the byte in hand in the mode in hand; it chooses one leaf. |  |
| `Lex` | lexer.ridgun | 38 | The state: the byte in hand, the source, its length and file, the marks and their first bytes, the tokens made, the open modes, the diagnostics. |  |
| `lex` | lexer.ridgun | 43 | The tokens of the source of a file, with the marks it is given (`mark spellings`): `start lex`, `until stable take token by lex_at`, `tokens of`. | The combiner of 15 §5. One pass: each step moves `lex_at` past one token or stops. |
| `take token` | lexer.ridgun | 47 | The token that starts at the byte in hand, chosen by its class. | One `->` over `Class`, one leaf for each. |
| `start lex` | lexer.ridgun | 65 | The state at byte 0. |  |
| `marks by byte` | lexer.ridgun | 71 | The marks by their first byte, each with its row, those of one byte from the longest to the shortest: the first that is written at a place is the longest one there, and no mark after it is looked at. |
| `mark placed` | lexer.ridgun | 75 | The table of marks with one more among those of its first byte. | |
| `by length` | lexer.ridgun | 79 | The marks `ms`, longest first, with one more at its place. |
| `tokens of` | lexer.ridgun | 87 | The tokens in their order; the diagnostics in their order, then one for each text or code still open. |  |
| `class at` | lexer.ridgun | 92 | The class of the byte in hand. | Never reads the next byte. |
| `class of` | lexer.ridgun | 97 | The class of a byte in a mode: in a text, the end of the source ends the loop, a `"` ends the text, a `{` is `BraceOpen`, any other byte is part of it; in the code of a text, a `}` ends the code; anywhere else, `code class`. |  |
| `code class` | lexer.ridgun | 107 | The class of a byte outside a text: the end, a small letter or `_`, a capital, a digit, a quote, a single quote, a space (space, tab, carriage return), a new line, a bracket, the first byte of a mark, else a stray byte. |  |
| `word token` | lexer.ridgun | 126 | A word: letters, digits and `_`, and a `.` before a letter (`m.name`). |  |
| `word end` | lexer.ridgun | 129 | The end of a word: letters, digits, `_`, and a `.` followed by a letter. |  |
| `word parts` | lexer.ridgun | 137 | The words of a word with dots (`front.read.lexer`), in order, without the dots: how S holds the path of an import (1.1.68.44). | `pieces between` at `.`. |
| `WordClass` | lexer.ridgun | 144 | The class of a word by its spelling, its one home (ASSUMPTIONS A102, A103): a small word begins with a small letter or `_`; a capital word of one letter is a variable, of types where a type stands and of values in a body (FR-COMP-008 point 1); a capital word of two letters or more is a type word, the name of a type or of a constructor, never a local. | |
| `word class` | lexer.ridgun | 146 | The class of a word by its spelling, its one home (`WordClass`): a small word begins with a small letter or `_`; a capital word of one letter is a variable, of types where a type stands and of values in a body (FR-COMP-008 point 1); a capital word of two letters or more is a type word, never a local. 3b, 3d and stage 4 read it; none counts letters again. | 1.1.68.100, ASSUMPTIONS A102, A103 |
| `subscript parts` | lexer.ridgun | 158 | A word written as a subscript (FR-COMP-010 point 2): the word before its last `_` and each letter after it, when that word is not empty and does not begin with `_` and every byte after the `_` is a letter of `axis letters` (`a_ij`, `M_ij`; `t_`, `m_` have none). The reading of the bytes of a word stays here, at stage 1a (01 §9: the text surgery of the lexer). | 1.1.68.98, ASSUMPTIONS A100; 1.1.68.150: every letter after the last `_` |
| `subscript at` | lexer.ridgun | 161 | The word and its letters, given the place of its last `_`. |  |
| `head with` | lexer.ridgun | 167 | A word and its letters, when it has letters. |  |
| `last byte place` | lexer.ridgun | 172 | The place of the last byte b of a text at or before a place. |  |
| `letters from` | lexer.ridgun | 179 | Each byte of a text from a place on, when every one is a letter of `axis letters`. |; 1.1.68.150: every letter after the last `_` |
| `pieces between` | lexer.ridgun | 186 | The pieces of a text between the bytes b, in order: n bytes b give n + 1 pieces, empty ones kept. The one place that cuts a text at a byte; the driver cuts a path at `/` with it. | One pass. |
| `pieces from` | lexer.ridgun | 189 | The scan of `pieces between`: each piece put in front, the list reversed once (A3). |  |
| `number token` | lexer.ridgun | 197 | A number: hex after `0x`, a real with a point or an exponent, else a whole number and a unit. |  |
| `decimal token` | lexer.ridgun | 203 | After the digits: a point and a digit or an exponent make a real; else a whole number with its unit. |  |
| `whole token` | lexer.ridgun | 211 | A whole number from its digits and its unit: out of range, or its value. |  |
| `whole value` | lexer.ridgun | 216 | The value of the digits, read as minus their value so that 2^63 can be held, times the unit; out of range gives a `TBad` and a diagnostic. | `TNumMin` for 9223372036854775808, a number only after a minus. |
| `negated digits` | lexer.ridgun | 223 | The value of the digits as minus their value, `_` skipped; `Nothing` past the smallest Int. | Minus, so that 9223372036854775808 can be held for `TNumMin`. |
| `negated digit` | lexer.ridgun | 229 | One more digit, or `Nothing` when it would go past the smallest Int. |  |
| `hex token` | lexer.ridgun | 234 | The value of hex digits; out of range or no digit gives a `TBad` and a diagnostic. |  |
| `significant hex` | lexer.ridgun | 241 | The number of hex digits after the leading zeros, `_` skipped. | More than 16 is out of range. |
| `hex value` | lexer.ridgun | 248 | The value of hex digits, `_` skipped. |  |
| `hex digit` | lexer.ridgun | 254 | The value of one hex digit. |  |
| `is hex` | lexer.ridgun | 260 | A hex digit, small or capital. |  |
| `hex end` | lexer.ridgun | 263 | The end of hex digits, a `_` between two of them included. |  |
| `digits end` | lexer.ridgun | 269 | The end of digits, a `_` between two of them included. |  |
| `exponent end` | lexer.ridgun | 276 | The end of an exponent: `e` or `E`, a sign or none, and digits; the same place when none starts there. |  |
| `number units` | lexer.ridgun | 284 | The units a whole number may end with and what each multiplies it by. | Data, read by `unit at`. |
| `unit at` | lexer.ridgun | 289 | The unit written at a place and its length, `(1, 0)` for none; a unit is not followed by a byte of a word (`_sx` is no unit). | Reads `number units`. |
| `int max` | lexer.ridgun | 295 | The largest Int. |  |
| `int min` | lexer.ridgun | 298 | The smallest Int. |  |
| `out of range` | lexer.ridgun | 301 | The `TBad` and the diagnostic of a number out of range: the words of the language (`integer literal ... is out of range for Int`). |  |
| `brace in text` | lexer.ridgun | 305 | In a text: `{{` is a piece `{`, any other `{` opens its code. | FR-COMP-039 as decided on 2026-12-13. |
| `text piece` | lexer.ridgun | 313 | A piece of a text up to its `"`, a `{` that opens code, or the end; escapes and `}}` read once. | The bytes are copied a run at a time. |
| `escaped` | lexer.ridgun | 329 | The byte an escape stands for: `\n`, `\t`, `\r`; any other byte is itself. |  |
| `raw close` | lexer.ridgun | 336 | A text in single quotes, as written, up to the next `'`. |  |
| `mark token` | lexer.ridgun | 344 | A comment, or the longest spelling of the table of marks at the byte in hand. | A spelling that ends with a letter is not followed by one: `||mapper` is `||` and a word. |
| `mark read` | lexer.ridgun | 351 | The first of the marks `ms` that is written at the byte in hand, the longest there (`marks by byte`); a byte that starts none is no token. |
| `mark fits` | lexer.ridgun | 358 | A spelling is written at the byte in hand, and one that ends with a byte of a word is not followed by one. |  |
| `line end` | lexer.ridgun | 363 | The end of the line: a new line or the end of the source. | For a comment. |
| `past spaces` | lexer.ridgun | 369 | The first byte from `i` on that is no space, in a source of `len` bytes. |
| `unknown byte` | lexer.ridgun | 377 | A byte that starts no token: a `TBad` up to the end of its character, and the diagnostic `unknown character '$' (code 36): ...`. | The words of `tokencheck` of the reader in use, so both readers say one thing (step 2 deletes `tokencheck`). |
| `unknown char text` | lexer.ridgun | 380 | `unknown character 'c' (code n): it is not part of the language outside a text in quotes or a comment`. |  |
| `shown byte` | lexer.ridgun | 383 | The character between quotes when it prints (33 to 126), else nothing. |  |
| `stray end` | lexer.ridgun | 389 | The end of a stray byte and of the bytes that go on its character (10xxxxxx). |  |
| `emit` | lexer.ridgun | 403 | A token from the byte in hand to `to`, and the byte in hand moved past it and the spaces after it. | Each step takes the state apart once and makes it once: a state given to a step and then read held the list of tokens twice, and the list was copied at each text. The spaces go with the token before them, as they start none: a round of their own made the whole state again for each word (E622). The spaces of a text are its own: no token this function makes there ends before one. |
| `open mode` | lexer.ridgun | 407 | A token of one byte that opens a text or its code, and that mode opened. |  |
| `close mode` | lexer.ridgun | 411 | A token of one byte that closes a text or its code, and the modes left after it. |  |
| `bad` | lexer.ridgun | 415 | A `TBad` from the byte in hand to `to`, and its diagnostic. |  |
| `not closed` | lexer.ridgun | 419 | A diagnostic for each text and code still open at the end, at the byte that opened it. |  |
| `bytes of` | lexer.ridgun | 429 | The bytes of a token of the source. | The layout and the parser read a word through it: this stage is the home of the bytes (01 §9, text surgery). |
| `is written` | lexer.ridgun | 434 | Whether the token `t` of the source is written `w`: read in the source, where most words differ in their length, with no text made of it. |
| `inside quotes` | lexer.ridgun | 440 | The bytes between the first and the last byte of a token: a text in single quotes without them. |  |
| `source between` | lexer.ridgun | 444 | The bytes between two places of the source (what an `export` names, as written). |  |
| `breaks between` | lexer.ridgun | 448 | The number of line breaks between two places of the source (the printer keeps the blank lines). |  |
| `breaks from` | lexer.ridgun | 451 | The loop of `breaks between`. |  |
| `starts its line` | lexer.ridgun | 458 | True when the byte at a place is the first of its line (the printer puts a comment that starts its line at column 0). |  |
| `spells a type` | lexer.ridgun | 465 | True when the last part of a word, after its last `.`, starts with a capital: `d.Config` is a name written with its module. | Read from its end; a word has a letter after each point, so there is no other case. |
| `last part capital` | lexer.ridgun | 468 | The scan of `spells a type`, from the last byte back to the first point. |  |
| `column of indent` | lexer.ridgun | 476 | The column of a byte of a line whose bytes before it are spaces and tabs: a tab moves to the next multiple of 8. | FR-COMP-041; the layout asks it for the column of a line (ASSUMPTIONS A10). |
| `has byte` | lexer.ridgun | 483 | Whether the source has a byte at a place and it is the one given: past the end there is none to compare. | Never a number that stands for no byte. |
| `byte fits` | lexer.ridgun | 487 | Whether the source has a byte at a place and it is of the kind a function tells. | As `has byte`. |
| `is space byte` | lexer.ridgun | 490 | A space, a tab or a carriage return. |  |
| `goes on a character` | lexer.ridgun | 494 | A byte that goes on a character of several bytes. |  |
| `text byte` | lexer.ridgun | 319 | The byte of a piece of a text at a place: its end, a brace, an escape or a byte of the text. |  |
| `spelled at` | lexer.ridgun | 498 | A text is written at a place of the source. |  |
| `written from` | lexer.ridgun | 502 | Whether the `n` bytes of `w` from `k` on stand in the source, its first at `i`; the source has them. |
| `is small` | lexer.ridgun | 508 | A small letter or `_`. |  |
| `is capital` | lexer.ridgun | 511 | A capital letter. |  |
| `is digit` | lexer.ridgun | 514 | A digit. |  |
| `is letter` | lexer.ridgun | 517 | A small or capital letter or `_`. |  |
| `is word byte` | lexer.ridgun | 520 | A byte that may go on a word: a letter, `_` or a digit. |  |
| `word in text` | lexer.ridgun | 524 | The word a text writes from a place on: its bytes up to the first that is none of a word. |
