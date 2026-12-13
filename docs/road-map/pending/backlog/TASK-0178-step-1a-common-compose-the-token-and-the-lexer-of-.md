---
id: TASK-0178
title: Step 1a: common/compose, the token and the lexer of 04 stage 1a
status: pending             # pending | going-on | blocked | completed
created: 2026-12-13
completed:
requirements: [FR-COMP-041, FR-COMP-039, FR-COMP-008]
tests: []                   # TS-* to automate
security: []                # VUL-* to address
context_files: [docs/compiler/design/STONE.md, docs/compiler/design/03-data.md, docs/compiler/design/04-front.md, docs/compiler/design/09-composition.md, docs/compiler/design/15-compose-front.md, docs/compiler/design/form/compose.ridgun, docs/compiler/design/form/stage1to3.ridgun, src/main/ridgun/lib/common/builtins.ridgun, src/main/ridgun/lib/common/span.ridgun, src/main/ridgun/lib/common/diag.ridgun]
scope: [src/main/ridgun/lib/common/compose.ridgun, src/main/ridgun/lib/front/read/]
parent: TASK-0171
owner:                      # the seat that holds it (agent-001 ...), signed by aix task start
claimed:
claimed_by:                 # tool user@host behind the seat at that moment (stays after the seat is released)
policy:                     # a cycle for this task only (hotfix, release, ...); empty = the project's (aix policy)
---
# TASK-0178 — Step 1a: common/compose, the token and the lexer of 04 stage 1a

## Goal (one sentence)
`common/compose` (`Out`, `plain`, `then`, `give`, `gather`, `faults`, `each`, `flat`, `until stable … by`) as `form/compose.ridgun` gives it, and the lexer of 04 stage 1a: `Token = kind, span`, one loop over the bytes, a class chooses one function, operators from the table of marks, no keyword decided, a number out of range a `Diag` and a `Bad` token, texts with code by a stack of modes, comments as tokens.
## Plan
- [ ] The old reader (today `front/read/lexer` and `front/read/parser`, with what only they import) moves, as it is, to a folder named for the tree it makes, so the new files take the names of the design; step 2 deletes that folder whole
- [ ] `common/compose`, with its test (values in, values out)
- [ ] `front/read/token`: `TokKind`, `Token`; `front/read/lexer`: `class at`, one leaf per class, `lex` as the combiner of 15 §5
- [ ] Tests of the lexer: every class, the longest operator, a number out of range, a text with code inside a text, comments kept; spans of every token; one pass (a source of 10 000 and 20 000 lines, time and memory)
- [ ] The comparison: the tokens of every source of the suites and of the compiler lex with no `Diag` but the ones the old lexer also gives
## Progress log (append-only, newest last)
- 2026-12-13: created by splitting TASK-0171 (08 step 1) into tasks of a day.
## Files changed (keep current)
-
## Verification performed (command → result, newest last)
-
## Exact next actions
1. Read the context files; then the first item of the plan.
## Decisions / open questions
- The design (docs/compiler/design) is the owner's: it is read and followed, never edited. Where it seems wrong, the case goes to FINDINGS.
## Definition of done checklist
- [ ] Closed when: the lexer gives the tokens of every source of the suites and of the compiler, each with its span, in one pass; `common/compose` holds the parts of `form/compose.ridgun`.
- [ ] Every new or moved function has its test at its stage (values in, values out)
- [ ] The compiler built by itself builds itself to the same bytes (fixed point)
- [ ] The gate is green, apart from the faults open before the task (FINDINGS), each named
- [ ] No ratchet of 01 §9 went up; the lines of the ratchets lowered where a count fell
- [ ] Installed (bin/ridgunc), committed (+0.0.0.1), docs/compiler/*.md say what is true
- [ ] Nothing of docs/compiler/design edited
