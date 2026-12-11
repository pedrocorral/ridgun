---
id: ADR-0038
title: A build file is read once, by the parser of ridgunc; stable asks ridgunc for its values
status: accepted
date: 2026-12-11
supersedes: [the line readers of `stable` (`parse clause key and rhs`, `is declaration header line`, `extract function body from`, `extract list function body from`, `extract bool body from`, `extract tasks from lines`) and of `ridgunc` (`declared entries in`)]
affects:
  - src/main/ridgun/stable/main.ridgun (every value of `build.ridgun`, of a plugin file and of `omni.lock`; `stable add`)
  - src/main/ridgun/ridgunc/main.ridgun (the command `values`)
  - src/main/ridgun/lib/parser.ridgun (`declared entries in`, `project build file`)
  - FR-TOOL-007 (new), FR-TOOL-002 (points 1 and 2), FR-TOOL-003 (points 1 and 2), FR-COMP-029 (point 2)
  - docs/compiler/stable.md, docs/compiler/parser.md
  - FINDINGS E33
---
# ADR-0038 — A build file is read once, by the parser of ridgunc

## Context
`build.ridgun` is a Ridgun file (FR-TOOL-002). Two other readers read it as lines, not as Ridgun:
- `stable` finds a value by looking for a line that starts with its name and has `=` on it
  (`parse clause key and rhs`). It reads the project values, the tasks (FR-TOOL-003), `plugins`,
  `strict_mode`, `project_kind`, `dependencies`, the `project_name` of a linked folder, and
  `locked_packages` of `omni.lock` (ADR-0003). `stable add` rewrites the line it found.
- `ridgunc` finds `dependencies` by looking for the text `fn :: dependencies` and the first `[`
  and `]` after it (`declared entries in`, FR-COMP-029).

A value written on the line after its name is valid Ridgun, and neither reader sees it: `stable`
silently takes the default, and `ridgunc` sees no packages. Since 1.1.38 the texts are read by the
lexer (FINDINGS E25), but the declarations are still found as lines (FINDINGS E33).

## Options
1. **The parser of `ridgunc` reads the file; `stable` asks `ridgunc` for its values.** One reader,
   the one that reads every other Ridgun file.
2. Link the parser into `stable`. Also one reader. The owner chose option 1 on 2026-12-11.
3. Keep the line readers and teach them more layouts. Two readers of one language, which
   disagree with the parser on every layout they do not know: the fault of E33.

## Decision
Option 1.
1. **One reading.** A build file (`build.ridgun`, a plugin file, `omni.lock`) is read by the parser
   of `ridgunc`, as any Ridgun file. No other program and no other function reads it.
2. **`ridgunc values <file>`** (FR-TOOL-007) prints each value the file declares, one per line,
   with the place of the value in the file. `stable` runs it once per command, for each file it
   needs, and keeps the values for the rest of the command.
3. **A value is a literal.** The body of a declaration without operands is a text, a whole number,
   `True` or `False`, or a list of these. Any other body is an error that names the declaration
   and its place, and `stable` stops with it. Up to now, `stable` took the default without a word.
4. **`stable add` replaces the value by its place.** It changes the characters between the start
   and the end of the value that `ridgunc values` gives, so a list written over several lines is
   replaced whole.
5. **`ridgunc` reads its own `dependencies` the same way.** A build in a project gets the list from
   the same reading as `ridgunc values` (FR-COMP-029 point 2).

## Why
- One language, one reader. Every layout the parser reads, the tools read too: a value on the next
  line, any header (`fn ::`, `op ::`, `idem ::`), comments between the lines.
- Literal values keep a build file data. `stable` needs its values before any build (`stable deps`
  must know the packages before a build can see them). Today every value `stable` reads is a
  literal, so no build file changes meaning.

## Not chosen
- Building and running the build file to compute its values. Every `stable` command would build a
  program first, and the values would no longer be data.
- A format of its own for the output (JSON or another). Each line is `<place> <name> = <literal>`,
  and `stable` reads the literal with the lexer it already uses for texts (E25).

## Consequences
- The line readers of `stable` (listed under `supersedes`) and `declared entries in` of `ridgunc` go
  away. The rows of their functions leave docs/compiler/stable.md and parser.md.
- A build file that does not parse stops `stable` with the parser's error and its place. Before, the
  lines that looked like values were still read.
- `stable` needs `ridgunc` for every command that reads a build file. It already runs `ridgunc` for
  every build (FR-COMP-029 point 1).
