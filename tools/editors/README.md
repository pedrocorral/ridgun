# Ridgun in editors

Functions, operators and variables get different colours. A call has no brackets and a name has
several words, so the editors read the **signatures** to know which words are a name
(`docs/requirements/functional/tooling/FR-TOOL-004`, ADR-0023).

| Editor | Install | Names it knows |
|---|---|---|
| Emacs | `(add-to-list 'load-path "<repo>/tools/editors/emacs")` then `(require 'ridgun-mode)` | the file, its imports, the prelude (`ridgunc prelude`) |
| VS Code | link or copy `tools/editors/vscode` to `~/.vscode/extensions/ridgun-lang-0.2.0` and restart | the same |
| gedit | `tools/editors/gedit/install.sh --names <repo>/src/main/ridgun` | the signature lines, the first word of a clause, and the listed names of two words or more |

An import is looked for next to the file, in `src/main/ridgun/lib`, `src/main/ridgun`, `lib`, `src`
and `.stable/deps/<name>.ridgunlib` of the project.

## What cannot be told

In every editor:
- A name of a module that is not found in those places: its words look like variables.
- A variable spelled like a function of one word that the clause does not bind (for example a
  parameter of an enclosing `(x => ...)`): it looks like the function.
- A word of an operator (`to`, `with`) used alone as a variable that the clause does not bind: it
  looks like the operator.
- The code inside `{expr}` of a string has one colour.

Only in gedit (it matches patterns, it reads no signature):
- No use of a name of one word is coloured. Without `--names`, only the first word of a clause is.
- A run of variables that spells a listed name looks like the name.
- A type of the project inside `type ... =` looks like a constructor.
- With many names GtkSourceView warns that highlighting is slower.
- Run `install.sh --names` again after adding names.

Only in VS Code: with semantic highlighting off, only signatures show names.

Only in Emacs: a string over several lines can lose the colours that follow until it ends.

## Test

`sh tests/editors/run-editors.sh`
