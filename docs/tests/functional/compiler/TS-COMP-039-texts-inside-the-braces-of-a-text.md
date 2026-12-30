---
id: TS-COMP-039
title: The code in the braces of a text may hold texts of its own
level: functional
covers: [FR-COMP-039]
status: automated
automated_in:
  - tests/cases/strings/an_escape_before_a_character_of_several_bytes_is_that_character.ridgun
  - tests/cases/strings/a_text_inside_the_braces_of_a_text_is_read_as_a_text.ridgun
---
# TS-COMP-039 — The code in the braces of a text may hold texts of its own

| Case | AC | What it holds |
|---|---|---|
| `strings/a_text_inside_the_braces_of_a_text_is_read_as_a_text` | AC 1, AC 2 | a text, an empty text, a text with braces and one with an escaped quote inside the braces; the braces of the text written `{{` or `\{` (as decided on 2026-12-13): `"{{" + s + "}"`, `"{{ " + s + " }"`, `{{\"key\": ...}`, `{{literal}}`, `\{x\}`, `a {{ b`, `{{}` |
| `src/test/ridgun/test lexer.ridgun` (TS-COMP-055) | AC 3 | a text and its code not closed: a diagnostic at each, the outer first; a text in single quotes not closed |
| the lexing of every source (by hand, 2026-12-13, TASK-0178) | AC 4 | 964 sources: no `{` the rule of 1.1.2 kept as a character (`docs/compiler/lex.md`) |

## Not covered
- AC 3 through the build: the reader in use reads the rule of 1.1.2 until step 2 of 08 (TASK-0172), so `"a { b"` still builds there; step 2 adds a build-error case here.
- The formatter and the editors read texts with their own scanners: a quote inside the braces is read by them as the end of the text. The colours of the editors can be wrong on such a line; the formatter keeps the line as it is (it splits lines and finds comments only).
