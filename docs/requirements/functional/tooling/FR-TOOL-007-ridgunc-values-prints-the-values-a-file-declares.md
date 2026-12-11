---
id: FR-TOOL-007
title: ridgunc values prints the values a build file declares, read by the parser; stable takes every value from it
type: functional
status: draft
priority: must
domain: TOOL
created: 2026-12-11
depends_on: [FR-TOOL-002, FR-TOOL-003]
related: [ADR-0038, ADR-0003, FR-COMP-029]
tests: []
---
# FR-TOOL-007 — `ridgunc values`: the values of a build file, read once

## Statement
1. `ridgunc values <file>` SHALL parse the file with the parser of `ridgunc` and SHALL print on
   standard output one line for each declaration without operands, in the order of the file:
   `<line>:<column>-<line>:<column> <name> = <literal>`.
   - The place is where the value starts and where it ends in the file.
   - The name is written with its words separated by one space, as declared (`locked packages`).
   - The literal is written in its canonical form: a text with the escapes of the language, a
     whole number, `True`, `False`, or a list of these as `[a, b]`.
   - It SHALL NOT write or change any file.
2. The body of such a declaration SHALL be a literal. Any other body SHALL stop the command with an
   error that names the declaration and its place. A file that does not parse SHALL stop it with
   the parser's error.
3. `stable` SHALL take every value of `build.ridgun`, of a plugin file and of `omni.lock` from
   `ridgunc values`: the project values (FR-TOOL-002), `dependencies`, `plugins`, `strict_mode`,
   `project_kind`, the tasks (FR-TOOL-003), the `project_name` of a linked folder and
   `locked packages`. It SHALL NOT read these files in any other way.
4. `stable add <name>` SHALL replace the characters between the two places of `dependencies`, and
   only those.
5. A build of `ridgunc` in a project SHALL take `dependencies` from the same reading (FR-COMP-029
   point 2).

## Rationale
Up to 1.1.43 `stable` and `ridgunc` found the values by looking at lines, and a valid layout they
did not know (a value on the line after its name) was read as missing (ADR-0038, FINDINGS E33).

## Acceptance criteria
- **AC-1:** a `build.ridgun` with `project_name =` and the text on the next line: `stable` builds the
  program under that name.
- **AC-2:** `ridgunc values build.ridgun` prints one line per value with its place, and the files of
  the folder are unchanged afterwards.
- **AC-3:** with `dependencies` written over two lines, `stable add x` gives a file whose
  `dependencies` lists the old names and `x`, and no line outside the old list changed.
- **AC-4:** `fn :: project name => String` with the body `"a" + "b"`: `stable build` stops with an
  error that names `project name` and its line.
- **AC-5:** a task declared under `op ::` with its command on the next line is listed by
  `stable tasks` and runs.
- **AC-6:** with `dependencies` written over two lines, a build in the project sees the listed
  packages (FR-COMP-029 AC-1).
- **AC-7:** a `build.ridgun` that does not parse: `stable build` stops with the parser's error and
  its place.
