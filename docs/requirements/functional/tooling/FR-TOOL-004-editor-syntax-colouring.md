---
id: FR-TOOL-004
title: Syntax colouring in gedit, Emacs and VS Code tells a function, an operator and a variable apart
type: functional
status: draft
priority: must
domain: TOOL
depends_on:
  - FR-COMP-003
  - FR-COMP-005
related:
  - FR-TOOL-001
  - ADR-0023
tests:
  - TS-TOOL-004
---
# FR-TOOL-004 — Syntax colouring of Ridgun in gedit, Emacs and VS Code

## Statement
The files of `tools/editors/` SHALL colour a `.ridgun` source so that a reader sees, in one colour each: comments (and the markers `@implements`, `@tests`, `@mitigates`), strings with their escapes and `{expr}` pieces, numbers, keywords and declaration words, types, constructors, type variables, `True`/`False`, symbolic operators, word operators (`and`, `or`, `xor`, `not`, `shl`, `shr`, `rotl`, `rotr`), the signs `=>`, `->`, `::`, `=`, `|`, `||`, and **functions, operators and variables**. A function and an operator are coloured where it is defined (signature and clause) and where it is used. The way a word is decided to be a function, an operator or a variable is the one of ADR-0023, and the cases it cannot decide are written below.

**Variables are bold (1.1.70.0; owner, 2026-12-29).** Every word that is a variable is shown in bold weight, in each of the three editors, whatever the colours of the user's theme; no function, operator, keyword or type is bold. Owner: "las variables se deberían ver siempre en negrita para que se diferencien a simple vista de las funciones/operaciones". Why: a call has no brackets and a name has several words, so in `passed m n row ops` only the weight tells at a glance where the name ends and the values begin. Colour alone depends on the theme of each user. Not chosen: a mark in the source for a variable (a sigil such as `$m`): it would change the language for something the tools already know.

## Rationale
A name has several words (`strip module ext`, `clamp x between lo and hi`) and a call has no brackets, so `strip module ext` and three variables look the same to a pattern of text. Only the signatures tell them apart.

## The rule (ADR-0023)
1. **Name table.** Every signature (`fn ::`, `op ::`, `arch ::`, `idem ::`, or a prefixless line with `=>` at column 0) gives a name: its lowercase words and its symbols in order, with one slot for each type. `add Int to Int` is `add _ to _`; `name map has (RNameMap V) String` is `name map has _ _`. A name is an **operator** when it is declared with `op ::`, or prefixless with words or symbols after a type or a symbol first; every other name is a **function**. The names come from the file, from the files it imports, and from the prelude (`ridgunc prelude`).
2. **A clause line** (a line at column 6 or 0 whose left of `=` is a clause): its left side is read as atoms (words, `_`, constructors, brackets, strings, numbers). The name of the table with as many items as atoms, whose words and symbols are equal, is the name of the clause: its words are the function (or operator) being defined, the words in the other atoms are **variables**.
3. **A local binding** (`x = ...`, `mut x = ...`, `(a, b) = ...` below a clause): its lowercase words are variables.
4. **A use** (any other place of code): a run of lowercase words that spells a known name is that function or operator, the longest known name first from the left. A single word of a run that is also a variable of the clause (a parameter or a local binding) is a variable. Every other lowercase word is a variable.
5. An uppercase word is a **type** when it is a declared type (`type`, `opaque type`), a primitive type or one letter; otherwise it is a **constructor**.

## What cannot be decided (and what each editor does)
- **A name of a module that cannot be found** (an import outside `src/main/ridgun`, `lib`, `.stable/deps`, the folder of the file): its words are shown as variables. Reason: the signature is not readable.
- **A variable with the spelling of a one-word function** (`sum`, `map`) that is not a parameter or a local binding of the clause (a name of an enclosing closure `(x => ...)`): shown as the function.
- **A word of a mixfix name used alone as a variable** (`to`, `with`) when no clause binds it: shown as the operator.
- **gedit** reads no other file and keeps no state. It colours the name in a signature line, the first word of a clause (column 0 or 6) and the names of the compiler of two words or more. With `install.sh --names <folder>` it also colours the uses and the clauses of every name of two words or more of those folders. It colours no use of a name of one word, no word of a clause after the first one when the names are not listed, and it cannot apply the rule of the variables of a clause: a run of variables that spells a listed name is coloured as the name. A type of the project used inside `type ... =` is shown as a constructor.
- **VS Code without the semantic colours** (a theme or a setting that turns them off) shows only what the TextMate grammar tells: the signatures, and no function in a clause or in a use.
- **A string over several lines** whose lines start at column 0 can make Emacs lose the colours of the lines after it until the string ends.
- **Code in a string** `{expr}`: one colour for the piece, no classes inside.

## Acceptance Criteria
- AC1: Given a signature `fn :: name map has (RNameMap V) String => Bool` and its clauses, then in Emacs and in the scanner of VS Code `name map has` is a function in the signature and in each clause, `k`, `l`, `s` and the other words of the patterns are variables, and `RNameMap`, `String`, `Bool` are types.
- AC2: Given `op :: add Int to Int => Int`, then `add` and `to` are operators where defined and where used (`add 3 to 5`).
- AC3: Given a call `strip module ext path` where `strip module ext` is a name of an imported module found in the project, then it is a function and `path` is a variable; when the module is not found, all four are variables.
- AC4: Given the files of `src/main/ridgun/lib`, `tests/cases` and the prelude, Emacs and the scanner of VS Code give the same class to every token (compared by the tests).
- AC5: Given the grammar of gedit and the TextMate grammar of VS Code, each opens in its editor on a real file of the repository without an error and gives to the comment, string, `{expr}`, number, keyword, type, constructor, symbolic operator, `=>`, `|` and the names of a signature different classes.
- AC6: The cases of the section "What cannot be decided" are written in the README of each editor.
- AC7 (1.1.70.0): Given any `.ridgun` file of the repository, then in Emacs and in VS Code every token of the class variable is bold and no token of another class is; in gedit every word shown as a variable is bold. In VS Code this holds with the default themes, light and dark, with no setting made by the user.
