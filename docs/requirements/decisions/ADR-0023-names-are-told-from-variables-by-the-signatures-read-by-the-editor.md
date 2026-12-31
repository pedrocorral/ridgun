---
id: ADR-0023
title: The editors tell a function from a variable by the signatures, read by the editor
status: accepted
date: 2026-11-29
supersedes: []
affects:
  - FR-TOOL-004
  - tools/editors/emacs/ridgun-mode.el
  - tools/editors/vscode
  - tools/editors/gedit
---
# ADR-0023 — The editors tell a function from a variable by the signatures

## Context
A name of Ridgun has several words and a call has no brackets (`clamp x between lo and hi`). A grammar of patterns of text sees words in both a name and a list of variables. What tells them apart is the signature of the name, in the file or in a module that the file imports.

## Options considered
| Option | Result | Why it wins or loses |
|---|---|---|
| 1. Patterns of text only (TextMate, GtkSourceView, Emacs regexps) | one colour for functions and variables, the state before this ADR | Loses: it is the defect. |
| 2. `ridgunc` gives the tokens (a new command, or a language server) | exact | Loses for now: `ridgunc` keeps no positions or comments in its tokens, and no feature of the compiler may be added to colour text; a server needs a process in each editor and the compiler installed. It is the exact way if the compiler gives positions one day. |
| 3. A program written in Ridgun that every editor calls | one implementation | Loses: the editors then need that binary, and VS Code and gedit cannot call a process for each key. |
| 4. **Each editor reads the signatures itself** (name table of rule 1 of FR-TOOL-004) and a static grammar for the part that needs no names | works with no tool installed; same rule everywhere | Wins. Two implementations (Emacs Lisp, JavaScript for VS Code) kept equal by a test that compares them on the repository's files. |
| 5. Static lists of the names of the library in each grammar | no code | Loses: a name of the user's own files is not in them, and a variable named `list` would be coloured as the function. |

gedit (GtkSourceView) cannot run code, so it takes option 4 in its static half only: the names are written into the language file by `install.sh --names <folder>` (the same table), and the clause-variable rule is not applied. That limit is written in FR-TOOL-004.

## Consequences
- The rule of FR-TOOL-004 is the one source; both implementations cite it.
- `tests/editors/run-editors.sh` runs Emacs in batch, the scanner of VS Code in `gjs`, and GtkSourceView in `gjs`.
- VS Code cannot be opened in the machine where this was made; the extension code that calls the VS Code API is not run by any test (the scanner it calls is).
