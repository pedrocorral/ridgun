---
id: FR-TOOL-007
title: ridgunc values prints the values a build file declares, read by the parser; stable takes every value from it
type: functional
status: implemented
priority: must
domain: TOOL
created: 2026-12-11
depends_on: [FR-TOOL-002, FR-TOOL-003]
related: [ADR-0038, ADR-0003, FR-COMP-029]
tests: [TS-TOOL-007]
---
# FR-TOOL-007 — `ridgunc values`: the values of a build file, read once

## Statement
1. `ridgunc values <file> [-o <out>]` SHALL parse the file with the parser of `ridgunc`, from the
   tokens a program is read from, and SHALL give one line for each declaration without operands, in
   the order of the file:
   - `<start>-<end> <name> = <literal>` when its body is a literal;
   - `<start>-<end> <name> is code at <file>:<line>:<column>` when it is not.
   - `<start>` and `<end>` are the bytes of the file where the body starts and where it ends (the
     byte after it), counted from 0.
   - The name is written with its words separated by one space, as declared (`locked packages`).
   - The literal is written as the lexer reads it back: a text with the escapes of the language and
     its braces doubled, a whole number, `True`, `False`, or a list of these as `[a, b]`.
   - The lines go to `<out>` when `-o <out>` is given, else to standard output. It SHALL NOT write
     or change any other file.
   - A body that is code is not read further: its errors are those of `ridgunc build` and
     `ridgunc check`.
2. A file that does not parse (a declaration the parser cannot read) SHALL stop the command with
   each error of the parser and its place, and status 1. A file that does not exist SHALL stop it
   with status 1.
3. `stable` SHALL take every value of `build.ridgun`, of a plugin file and of `omni.lock` from
   `ridgunc values`: the project values (FR-TOOL-002), `dependencies`, `plugins`, `strict mode`,
   `project kind`, the tasks (FR-TOOL-003), the `project name` of a linked folder and
   `locked packages`. It SHALL NOT read these files in any other way. It SHALL run `ridgunc values`
   once for each file and text in a command.
4. A value `stable` needs whose body is code, or a literal of another kind, SHALL stop `stable` with
   an error that names the declaration and, for code, its place. A file that does not parse SHALL
   stop it after the errors of `ridgunc values`.
5. `stable add <name>` SHALL replace the bytes between the start and the end of `dependencies`, and
   only those; a file without `dependencies` gets the declaration at its end.
6. A build of `ridgunc` in a project SHALL take `dependencies` from the same reading (FR-COMP-029
   point 2).

## Rationale
Up to 1.1.44 `stable` and `ridgunc` found the values by looking at lines, and a valid layout they
did not know (a value on the line after its name, a header `idem ::`) was read as missing (ADR-0038,
FINDINGS E33). The bytes let `stable add` cut the file at the value; `-o` is there because `stable`
gets the status of a program it starts, not what it prints (ADR-0038, "Not chosen").

## Acceptance criteria
- **AC-1:** a `build.ridgun` with `project name =` and `target dir =` and their texts on the next
  lines: `stable info` shows both.
- **AC-2:** `ridgunc values build.ridgun` prints one line per value; the bytes it gives for
  `project name` are the text in the file; the folder holds the same files afterwards; with
  `-o <out>` the same lines go to `<out>` and nothing is printed.
- **AC-3:** with `dependencies =` and the list on the next line, a comment after it, `stable add x`
  gives a file whose list holds the old names and `x`, and no byte outside the old list changed.
  `stable` leaves no file of values in `.stable`.
- **AC-4:** a task whose text holds `{b}` (code), and a `project name` whose body is `"a" + "b"`:
  `stable tasks` and `stable info` stop with an error that names the declaration and its
  `<line>:<column>`.
- **AC-5:** a task declared under `op ::` with its command on the next line, with doubled braces,
  quotes and a backslash, is listed by `stable tasks` and runs the command Ridgun reads in the text.
- **AC-6:** with `dependencies` under `idem ::` and its list on the next line, a build in the
  project sees the listed packages, and not a package left out of the list (FR-COMP-029 AC-1).
- **AC-7:** a `build.ridgun` with a line that is no declaration: `stable info` stops with the
  parser's error and its place.
