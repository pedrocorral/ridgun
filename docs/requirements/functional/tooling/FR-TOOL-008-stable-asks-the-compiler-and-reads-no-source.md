---
id: FR-TOOL-008
title: stable asks the compiler what a project holds and reads no source itself
type: functional
status: draft
priority: must
domain: TOOL
created: 2026-12-25
depends_on: [FR-TOOL-007, FR-TOOL-001]
related: [ADR-0038, FR-TOOL-002, FR-TOOL-003]
tests: []
---
# FR-TOOL-008 — `stable` asks the compiler and reads no source

## Statement
1. `stable` SHALL NOT read a Ridgun source as text, and SHALL hold no reader of the language. What
   it needs to know of a source it asks `ridgunc`, which answers from the program it has read.
2. `ridgunc modules <folder> [-o <out>]` SHALL give one line for each source file of the project
   in that folder, to any depth, with its path from the folder, in the order of the paths. It is
   the list `ridgunc build` reads for that folder.
3. `ridgunc operations <file>... [-o <out>]` SHALL give, for each file, one line for each operation
   written for a processor that the file declares and one for each that it calls, with the name as
   declared and its place. `stable test` SHALL take from it which operations have a test.
4. `ridgunc format <file>...` SHALL do for each file what `stable format` does for it today
   (FR-TOOL-001), and `stable format` SHALL run it once for all the files of a command.
5. Each of the three SHALL write nothing but what it is asked for, SHALL stop with the errors of
   the parser and status 1 on a file that does not parse, and SHALL send its lines to `<out>` when
   `-o <out>` is given (FR-TOOL-007 point 1).

## Rationale
`stable test` found the operations of a processor by looking at lines, and a signature on two
lines or a call by its module was not seen. `stable` went down two folders by hand to find the
files of a project, and a file deeper was not found. The compiler knows both (ADR-0038: a file is
read once, by the parser). The outside audit of 2026-12-21 found it (AUD-MID-08).

## Acceptance criteria
- **AC-1:** a project with a source three folders deep: `ridgunc modules` lists it, and `stable
  build`, `stable test` and `stable format` reach it.
- **AC-2:** an operation whose signature is written on two lines, and one called by its module:
  `ridgunc operations` gives both, and `stable test` counts their tests.
- **AC-3:** `ridgunc format` on a file gives the bytes `stable format` gave for it before; on a
  formatted file it changes nothing.
- **AC-4:** no file of `stable` imports a module of a stage of the compiler (held by the lint).
- **AC-5:** each command on a file that does not parse: the errors of the parser, status 1, no
  file written.

## Out of scope
The form of `stable` itself (one module for each job): `docs/compiler/design/02-architecture.md`.

## History
- 2026-12-25: written by the requirements and design session, not by the owner, for 1.2.0, from
  the outside audit (AUD-MID-08) and FINDINGS E810.
