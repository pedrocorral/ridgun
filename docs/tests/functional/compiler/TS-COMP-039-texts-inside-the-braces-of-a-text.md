---
id: TS-COMP-039
title: The code in the braces of a text may hold texts of its own
level: functional
covers: [FR-COMP-039]
status: automated
automated_in:
  - tests/cases/strings/a_text_inside_the_braces_of_a_text_is_read_as_a_text.ridgun
---
# TS-COMP-039 — The code in the braces of a text may hold texts of its own

| Case | AC | What it holds |
|---|---|---|
| `strings/a_text_inside_the_braces_of_a_text_is_read_as_a_text` | AC 1, AC 2 | a text, an empty text, a text with braces and one with an escaped quote inside the braces; the forms where `{` is a character: `"{" + s + "}"`, `"{ " + s + " }"`, `{\"key\": ...}`, `{{ }}`, `\{ \}`, no `}` on the line, `{}` |
| the build of the compiler and `stable` (by hand, 1.1.2) | AC 3 | the compiler built by itself and by 1.1.1 is the same file; `stable` built by both is the same file |

## Not covered
- The formatter and the editors read texts with their own scanners: a quote inside the braces is read by them as the end of the text. The colours of the editors can be wrong on such a line; the formatter keeps the line as it is (it splits lines and finds comments only).
