---
id: TASK-0178
title: Step 1a: common/compose, the token and the lexer of 04 stage 1a
status: going-on
created: 2026-12-13
completed:
requirements: [FR-COMP-041, FR-COMP-039, FR-COMP-008]
tests: [TS-COMP-055, TS-COMP-049, TS-COMP-039]
security: []                # VUL-* to address
context_files: [docs/compiler/design/STONE.md, docs/compiler/design/03-data.md, docs/compiler/design/04-front.md, docs/compiler/design/09-composition.md, docs/compiler/design/15-compose-front.md, docs/compiler/design/form/compose.ridgun, docs/compiler/design/form/stage1to3.ridgun, src/main/ridgun/lib/common/builtins.ridgun, src/main/ridgun/lib/common/span.ridgun, src/main/ridgun/lib/common/diag.ridgun]
scope: [src/main/ridgun/lib/common/compose.ridgun, src/main/ridgun/lib/front/read/]
parent: TASK-0171
owner: agent-001
claimed: 2026-12-13T21:11:46Z
claimed_by: claude claude@solarfall
policy:                     # a cycle for this task only (hotfix, release, ...); empty = the project's (aix policy)
---
# TASK-0178 — Step 1a: common/compose, the token and the lexer of 04 stage 1a

## Goal (one sentence)
`common/compose` (`Out`, `plain`, `then`, `give`, `gather`, `faults`, `each`, `flat`, `until stable … by`) as `form/compose.ridgun` gives it, and the lexer of 04 stage 1a: `Token = kind, span`, one loop over the bytes, a class chooses one function, operators from the table of marks, no keyword decided, a number out of range a `Diag` and a `Bad` token, texts with code by a stack of modes, comments as tokens.
## Plan
- [x] The old reader (today `front/read/lexer` and `front/read/parser`, with what only they import) moves, as it is, to a folder named for the tree it makes, so the new files take the names of the design; step 2 deletes that folder whole
- [x] `common/compose`, with its test (values in, values out)
- [x] `front/read/token`: `TokKind`, `Token`; `front/read/lexer`: `class at`, one leaf per class, `lex` as the combiner of 15 §5
- [x] Tests of the lexer: every class, the longest operator, a number out of range, a text with code inside a text, comments kept; spans of every token; one pass (a source of 10 000 and 20 000 lines, time and memory)
- [x] The comparison: the tokens of every source of the suites and of the compiler lex with no `Diag` but the ones the old lexer also gives
## Progress log (append-only, newest last)
- 2026-12-13: created by splitting TASK-0171 (08 step 1) into tasks of a day.
- 2026-12-13: the old reader moved as it was to `front/read/rtree/` (lexer, parser); `common/compose`, `front/read/token`, `front/read/lexer` written to `form/compose.ridgun` and 04 stage 1a.
- 2026-12-13: measuring the lexer found it quadratic: the moves of OPT-023 cloned a state read and then given to its step (FINDINGS B33, fixed in 1.1.68.32 apart, with its own cases); the steps of the lexer take the state apart once and make it once; `until stable` takes its measure before the step.
- 2026-12-13: owner's decision on the braces of a text: the rule of the design (`{{` and `\{` only). FR-COMP-039 rewritten; three sources that wrote a brace as a character double it.
- 2026-12-13: the comparison: 964 sources, 1 060 033 tokens; the only diagnostics are those of the four cases written to fail, in their words (an unknown byte is said as `tokencheck` says it). The cost per token against the old reader is FINDINGS B35, a precondition of step 2 (TASK-0172).
- 2026-12-14: committed as 1.1.68.33; its gate, and those of 1.1.68.34 to 1.1.68.36, fail only where the faults open before it stand: E50 (cases as a dependency), E47 (one case that must not build), ASSUMPTIONS A6 (bin/stable is not rebuilt: the hashmap library of .stable/deps fails ADR-0040, so the groups of stable, its build tool and its history prompt run the stable of before). The ratchet the gate of 1.1.68.35 found over was of that version, fixed in 1.1.68.36.
## Files changed (keep current)
- `src/main/ridgun/lib/common/compose.ridgun`, `front/read/token.ridgun`, `front/read/lexer.ridgun` (new)
- `front/read/rtree/lexer.ridgun`, `rtree/parser.ridgun` (moved), and the imports of every file that named them
- `driver/jobs.ridgun`, `tests/run.ridgun`, `tests/cases/strings/a_text_inside_the_braces_of_a_text_is_read_as_a_text.ridgun` (braces doubled)
- `src/test/ridgun/test lexer.ridgun` (new), `test common.ridgun` (compose), `tests/runtime/run-lexer.sh` (new, in the gate)
- docs: `docs/compiler/lex.md`, `compose.md` (new), `INDEX.md`, `lexer.md`, `FINDINGS.md` (B35); FR-COMP-039; TS-COMP-055 (new), TS-COMP-049, TS-COMP-039, the test INDEX; TASK-0172 (the step 2 note)
## Verification performed (command → result, newest last)
- `test lexer` built by 1.1.68.32 → `[PASS] test lexer`; `test common` → `[PASS] test common`, and with `then` giving the diagnostics the other way round → one FAIL (the order is checked)
- every source of the suites and of the compiler lexed (a probe, deleted) → 964 files, 1 060 033 tokens, diagnostics only in `rg113_hex_literal_over_64_bits_fails`, `rg113_unit_suffix_overflow_fails`, `unknown_character_fails`, `an_unknown_character_after_a_tab_has_its_column`, each the text its case expects
- the case of TS-COMP-039 rewritten, built by the reader in use → its 13 lines as before
- a search of the 964 sources for the forms of 1.1.2 (`{` then a quote, `{}`, `;` before `}`) → none
- the gate of 1.1.68.36 → every group holds but `stable build`, `build tool`, `prompt of stable` (A6), `cases as a dependency` (E50, 455 of 456), `cases that must not build` (E47, 319 of 320); the ratchets and `lexer` hold.
## Exact next actions
1. `aix task done TASK-0178` once the required checks of the cycle (`.aix/custom/policies/compiler.yaml`) pass: they include `as-dependency` (E50) and `build-tool` (A6), open before this task. Nothing of this task is left. Step 1b is TASK-0179.
## Decisions / open questions
- The design (docs/compiler/design) is the owner's: it is read and followed, never edited. Where it seems wrong, the case goes to FINDINGS.
- 2026-12-13, owner: the braces of a text follow the design (`{{` and `\{` only). The reader in use keeps the rule of 1.1.2 until step 2 replaces it (08 orders the work: step 1a writes the new lexer beside the old reader, step 2 deletes the old one); no source reads differently by the two rules.
- The ratchets of 01 §9 count what must go; the goal of "text surgery" names the lexer and `driver/` as its homes, and that of "literal tests of a text" the lexer and `driver/cli`. `run-ratchets.sh` leaves those files out of the two counts (`count_but`), so the new lexer, which must read bytes, adds nothing to a count of old code; the lines stay (547) or go down (161), never up. The printers have no file of their own yet, so they are counted.
- An unknown byte is said in the words of `tokencheck` (one fault, one message): the four failing cases need no change when step 2 swaps the readers.
## Definition of done checklist
- [x] Closed when: the lexer gives the tokens of every source of the suites and of the compiler, each with its span, in one pass; `common/compose` holds the parts of `form/compose.ridgun`.
- [x] Every new or moved function has its test at its stage (values in, values out)
- [x] The compiler built by itself builds itself to the same bytes (fixed point)
- [x] The gate is green, apart from the faults open before the task (FINDINGS), each named
- [x] No ratchet of 01 §9 went up; the lines of the ratchets lowered where a count fell
- [x] Installed (bin/ridgunc), committed (+0.0.0.1), docs/compiler/*.md say what is true
- [x] Nothing of docs/compiler/design edited
