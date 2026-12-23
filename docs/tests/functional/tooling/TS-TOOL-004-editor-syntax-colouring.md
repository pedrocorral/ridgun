---
id: TS-TOOL-004
title: Editors colour functions, operators and variables with different classes
level: functional
covers: [FR-TOOL-004]
status: automated
automated_in:
  - tests/editors/run-editors.sh
---
# TS-TOOL-004 — Syntax colouring in editors

## Preconditions / fixtures
- `emacs` (batch), `gjs`, GtkSourceView 4 or 5 with its typelib. A test that lacks one prints SKIP with the name of the missing tool and fails the run when `RIDGUN_EDITORS_STRICT=1`.
- `tests/editors/fixtures/*.ridgun` (small files made for the cases) and real files of `src/main/ridgun/lib`.

## Steps / inputs
`sh tests/editors/run-editors.sh`

| Part | What it checks |
|---|---|
| scanner | the classes of `fixtures/mixfix.ridgun` and `fixtures/uses.ridgun` against `expected/*.txt` (AC1, AC2, AC3) |
| Emacs = scanner | Emacs and the scanner of VS Code give the same tokens on the fixtures, on `src/main/ridgun/lib` and on five folders of `tests/cases` (AC4) |
| Emacs faces | the faces that `ridgun-mode` puts in a buffer, piece by piece, are the classes of one scan of the whole text |
| builtins | the names in both scanners are those of every row of the registry, `common/builtins.ridgun`, both ways: neither side has one the other lacks, but the words of the forms no row holds alone (FINDINGS E740) (the gate runs these checks from 1.1.68.33, FINDINGS B37) |
| gedit | GtkSourceView loads `ridgun.lang`, with and without the names of a project, and paints functions, operators, types and variables apart in the light and the dark scheme of gedit (AC5) |
| GNOME Text Editor | GtkSourceView 5 paints function names blue in `Adwaita` and `Adwaita-dark` |
| TextMate | a reader of the rules of the grammar gives the scopes of the signature, string, `{expr}`, number, type, constructor, operator and sign (AC5) |

## Not covered here
- VS Code: it is not installed where the test was written. `extension.js` is not run, and the grammar is read with the regular expressions of JavaScript, not with Oniguruma.
- GNOME Text Editor beyond the colour of function names in its two Adwaita schemes.
- The time the editors take while a file is typed.
