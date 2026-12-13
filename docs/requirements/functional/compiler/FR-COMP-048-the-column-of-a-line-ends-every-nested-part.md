---
id: FR-COMP-048
title: The column of a line says where a declaration, a clause and a line of a block end
type: functional
status: approved
priority: must
created: 2026-12-13
updated: 2026-12-13
depends_on: [FR-COMP-041]
related:
  - ADR-0047
  - FR-COMP-038
  - FR-TOOL-001
tests: [TS-COMP-048]
---
# FR-COMP-048 — The column of a line ends every nested part

FR-COMP-041 states the rule of the column for lists of options (`|` and `||` lines). Every program
in the repository and the formatter keep the same rule for declarations, clauses and the lines of a
block, but no requirement said it, and the installed compiler (1.1.68) does not check it: it takes a
line of a block at any column. This requirement says it. The reader of ADR-0047 checks it
(`docs/compiler/design/04-front.md`, stage 1b); FR-COMP-041 stays as it is.

Terms: the *column* of a line is that of FR-COMP-041. A *part* is a declaration, a clause of a
function, or a line of a block. A *block* is the lines that follow a line ending with `=`, `=>` or
`->` (FR-COMP-041 point 7).

## Statement
1. **A declaration starts at column 0.** `fn ::`, `op ::`, `type`, `import` and every other
   declaration. A line at column 0 is never a clause and never a line of a block.
2. **The clauses of a function stand at one column, right of column 0.** The first clause after the
   signature gives the column; each later line at that column is the next clause.
3. **The lines of a block stand at one column, right of the line that opens it.** The first line
   gives the column; each later line at that column is the next line of the block.
4. **A line further right goes on with the part before it, and only where an expression goes on.**
   An expression goes on to the next line as FR-COMP-041 point 10 says: after a line that ends with
   `=`, `=>`, `->` or an operator that waits for its right operand, and before a line that starts
   with `->` or `|`. The line that goes on stands further right than the first line of its part. A
   line further right that goes on with nothing does not build; the message gives the column of
   the block. No program changes its meaning by this rule: one that builds means what it means
   today.
5. **A line further left ends the part, and every part it leaves.** It must stand at the column of a
   part that is still open (a block around it, the clauses, column 0). A line at a column that no
   open part has does not build; the message gives the columns it could stand at.
6. **Groups and lists of options are as FR-COMP-041 says.** Inside `(` and `[` the column decides
   nothing (points 6 and 10 there); a `|` line follows points 1 to 5 and 8 there.
7. **One rule, one place.** After the reading of the columns, no later part of the compiler looks
   at a column. `stable format` keeps the levels of the lines it is given.

## Rationale
- One rule for every nested part: what a writer learns for options holds for blocks and clauses.
- Today a line written too far right is taken as a line of its own, and a line that goes on may
  stand anywhere, even left of the block. `total = add 1` and `2` on the next line give a function
  and a line that does nothing, and the error that follows does not name the cause. With point 4
  the error is at the line, with the column it should stand at.
- Not chosen: a line further right always goes on (`add 1` and `2` are `add 1 2`). It would give a
  second rule for where an expression goes on, beside FR-COMP-041 point 10, and would change what
  some programs mean without a word from the compiler.
- A compiler that takes any column cannot say where a part ends when a line is wrong; it guesses.
  The eleven line scanners and seven recovery skippers of the present parser exist for that.

## Acceptance Criteria
1. **AC-1**: given a declaration that starts at column 2, when it is built, then the build stops and
   names the line. (The installed compiler already does.)
2. **AC-2**: given a function whose second clause stands further right, or further left, than its
   first, when it is built, then the build stops at that line and gives the column of the clauses.
3. **AC-3**: given a block whose second line stands further right than its first and goes on with
   nothing (`a = 1` then `b = 2`; `total = add 1` then `2`), when it is built, then the build stops
   with a syntax error at the second line that gives the column of the block.
4. **AC-4**: given `a = 1 +` and a line `2`, when the second stands further right, then `a` is 3;
   when it stands at the column of the block or further left, then the build stops at that line.
   The same holds for a line that starts with `->` after `a = xs map f`.
5. **AC-5**: given a block whose last line stands left of its first line and right of the line that
   opened it, when it is built, then the build stops and gives the columns it could stand at.
6. **AC-6**: given every source of the repository and every case under `tests/cases/` that builds
   today, when it is read by the new reader, then it builds as before, or it is listed with the line
   that breaks this rule and is corrected.
7. **AC-7**: given `stable format` on a file that builds, when it is run twice, then the second run
   changes nothing and every line keeps its level.

## Out of scope
The lists of options (FR-COMP-041) and what a group may hold.
