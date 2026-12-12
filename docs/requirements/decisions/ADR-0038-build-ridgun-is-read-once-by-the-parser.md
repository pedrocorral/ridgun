---
id: ADR-0038
title: A build file is read once, by the parser of ridgunc; stable asks ridgunc for its values
status: accepted
date: 2026-12-11
supersedes: [the line readers of `stable` (`parse clause key and rhs`, `is declaration header line`, `extract function body from`, `extract list function body from`, `extract bool body from`, `extract tasks from lines`) and of `ridgunc` (`declared entries in`)]
affects:
  - src/main/ridgun/stable/main.ridgun (every value of `build.ridgun`, of a plugin file and of `omni.lock`; `stable add`)
  - src/main/ridgun/ridgunc/main.ridgun (the command `values`)
  - src/main/ridgun/lib/front/read/parser.ridgun (`file values`, `declared entries in`, `declaration tokens`, `expand idem marked`)
  - src/main/ridgun/lib/front/read/lexer.ridgun, src/main/ridgun/lib/common/ast.ridgun (a place holds its bytes; the last line of a file has its places)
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
2. **`ridgunc values <file> [-o <out>]`** (FR-TOOL-007) gives each value the file declares, one
   per line, with the bytes of the file the value takes: `<start>-<end> <name> = <literal>`. The
   lines go to `<out>` when it is given, else to standard output. `stable` runs it with `-o`, once
   for each file and text it needs (`idem ::`), and keeps the values for the rest of the command.
3. **A value is a literal.** The body of a declaration without operands that a tool needs is a
   text, a whole number, `True` or `False`, or a list of these. `ridgunc values` gives any other
   body as `<start>-<end> <name> is code at <file>:<line>:<column>`, and the tool that needs it as
   a value stops with an error that names the declaration and that place. Up to 1.1.44, `stable`
   took the default without a word.
4. **`stable add` replaces the value by its bytes.** It changes the bytes between the start and the
   end of `dependencies` that `ridgunc values` gives, and no other byte of the file: the header,
   the line of the name, a comment after the list stay as written.
5. **`ridgunc` reads its own `dependencies` the same way.** A build in a project gets the list from
   the same reading as `ridgunc values` (FR-COMP-029 point 2).
6. **The same tokens as a program.** A build file is read from the tokens the declarations of a
   program are read from (`declaration tokens`): an `idem ::` header is read as in a program.

## Why
- One language, one reader. Every layout the parser reads, the tools read too: a value on the next
  line, any header (`fn ::`, `op ::`, `idem ::`), comments between the lines.
- Literal values keep a build file data. `stable` needs its values before any build (`stable deps`
  must know the packages before a build can see them). Today every value `stable` reads is a
  literal, so no build file changes meaning.

## Not chosen
- Building and running the build file to compute its values. Every `stable` command would build a
  program first, and the values would no longer be data.
- A format of its own for the output (JSON or another). Each line is `<start>-<end> <name> =
  <literal>`, and `stable` reads the literal with the lexer it already uses for texts (E25).
- The place as `<line>:<column>`, as the draft of this ADR said. `stable add` cuts the file at the
  value: with bytes it takes `str slice` at two numbers, with lines and columns it would count the
  lines of the file again. A place for a person (`is code at <file>:<line>:<column>`) keeps lines
  and columns.
- Standard output only. `stable` starts a program with `sys exec`, which gives the status of the
  program and not what it prints; `-o <out>` is the one file `ridgunc values` writes.
- `ridgunc values` stopping at a body that is code. A plugin file holds functions as well as tasks,
  and `stable` needs only the tasks: the error belongs to the tool that needs the value.
- `ridgunc values` looking for syntax errors inside a body that is code (with `expr kids`). It
  reads values; a body that is code is not one, whatever it holds, and `ridgunc build` and
  `ridgunc check` say its errors. A file whose declarations do not parse stops it (point 2).
- Reading the file again for each value. The first version of 1.1.45 started `ridgunc values` at
  each value `stable` took (five to eight times a command); `idem ::` on the text keeps one run.

## Consequences
- The line readers of `stable` (listed under `supersedes`) and `declared entries in` of `ridgunc` go
  away. The rows of their functions leave docs/compiler/stable.md and parser.md.
- A build file that does not parse stops `stable` with the parser's error and its place. Before, the
  lines that looked like values were still read.
- `stable` needs `ridgunc` for every command that reads a build file. It already runs `ridgunc` for
  every build (FR-COMP-029 point 1). One run of `ridgunc values` on the build file of the compiler
  took 4 to 6 ms on 2026-12-11.
- Ridgun has no list written over several lines: a group goes on to the next line only where its
  expression does, and a comma does not take the next line (FR-COMP-041 points 7 and 10). A list on
  the line after its name is read. A list cut over two lines is not Ridgun; up to 1.1.46 the parser
  said so only badly, and since 1.1.47 it names the `[` and its place (FINDINGS A140).

## Progress
- 1.1.45 (2026-12-11): implemented. `ridgunc values` in ridgunc/main.ridgun, `file values` in
  parser.ridgun; `stable` lost its line readers (the functions under `supersedes` and
  `task display name of`) and takes every value from `ridgunc values`; `declared entries in` reads
  the same values. The place of a token holds its bytes (`Place line column start end`), the last
  line of a file without a newline has its places, and an `idem ::` declaration keeps the newline of
  its last line (FINDINGS A141). Cases: tests/runtime/run-stable.sh (AC-1 to AC-5, AC-7),
  tests/runtime/run-modules.sh (AC-6).
