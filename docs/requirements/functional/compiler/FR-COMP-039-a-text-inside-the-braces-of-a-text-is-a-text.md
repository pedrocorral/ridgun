---
id: FR-COMP-039
title: The code in the braces of a text may hold texts of its own
status: approved
priority: must
created: 2026-12-05
updated: 2026-12-13
depends_on: []
related:
  - FR-COMP-027
verified_by: [TS-COMP-039, TS-COMP-055]
---
# FR-COMP-039 — The code in the braces of a text may hold texts of its own

## Statement
1. **Code in a text.** In a text in double quotes, `{expr}` is replaced by the value of `expr`.
   - `expr` is any expression.
   - It may hold texts of its own: `"got {list nth or xs 1 "x"}"`, `"{list nth or xs 5 ""}"`,
     `"{f "a {name} b"}"`.
   - A quote inside the braces opens a text of the code. It does not close the outer text.
2. **A brace of the text is written twice or escaped.** `{{` and `\{` are a `{` of the text; `}}`
   and `\}` are a `}`. Every other `{` in a text opens code, up to its `}`.
3. **What is not closed is said.** A text, or the code of a text, that is not closed when the file
   ends does not build. The message is at the byte that opened it, and names what to write: `"`
   at the end of the text, `}` after the code (a brace of the text is `{{`).
4. **One reading.** One rule says where each text ends and which braces are code. The compiler
   reads the code in the braces by that same rule, so the two never disagree. The escapes of a
   text of the code are read once, by the text they belong to.

## Rationale
- Code in braces is an expression, and an expression may hold a text. Without point 1 the first
  quote inside the braces closes the outer text. Then `"{list nth or xs 1 "x"}"` gives
  `undefined variable 'x'`, and `"{f ""}"` prints the braces as they are, with the `""` turned
  into a space.
- Point 2 is one rule with no exception (owner's decision of 2026-12-13, following the reader of
  `docs/compiler/design`, 04 stage 1a). A reader of a text needs one rule to know where its code
  is. The rule of 1.1.2 kept a `{` as a character in five cases guessed from what followed it (a
  quote first, a `\`, a `;` or the end of the line before the `}`, an empty code). A reader had to
  know all five. The lexer had to read ahead to the `}` to choose.
- The cost: a text that writes braces as characters doubles them. On 2026-12-13 three sources of
  the compiler and of the suites did: `driver/jobs.ridgun` and `tests/run.ridgun` (a shell group
  `{ ...; }`, now `{{ ...; }}`), and the case of TS-COMP-039. They print the same with both rules.
- Not chosen: keeping the cases of 1.1.2 (rejected by the owner on 2026-12-13: one rule wins over
  the texts written before it).
- Not chosen: code that starts with a quote (`{"[" + s + "]"}`) read as a text with braces. Under
  point 2 it is code: write `"{{" + s + "}"` for a text with braces.

## Acceptance Criteria
1. **AC-1**: `"got {list nth or xs 1 "x"}!"` with `xs = ["a", "b"]` prints `got b!`; with index 5
   and `""`, `got !`; with `"no {name}"` as the default, `got no ana!`;
   `{list nth or xs 9 "q\"uote"}` prints `q"uote`.
2. **AC-2**: `"{{" + name + "}"`, `"{{ " + name + " }"`, `"{{\"key\": {v}}"`, `"{{literal}}"`,
   `"\{x\}"`, `"a {{ b"` and `"{{}"` print `{ana}`, `{ ana }`, `{"key": 7}`, `{literal}`, `{x}`,
   `a { b` and `{}`.
3. **AC-3**: `"a { b`, `"{x` and `"{x}` at the end of a file do not build. Each gives the message of
   point 3 at the byte that opened what is not closed, the outer one first.
4. **AC-4**: no source of the compiler, of `stable` or of the suites holds a `{` in a text that
   the rule of 1.1.2 read as a character (checked over the sources on 2026-12-13: 964 files).

## Implementation
- The lexer of stage 1a (`front/read/lexer`, 1.1.68.33, 08 step 1a) reads points 1 to 3
  (TS-COMP-055).
- The reader in use until step 2 of 08 (`front/read/rtree`, TASK-0172) still keeps the five
  cases of 1.1.2 as characters. Every source of the compiler and of the suites reads the same by
  both rules (AC-4). The status goes back to `implemented` when step 2 makes the parser read the
  tokens of stage 1a. AC-3 then becomes a case of TS-COMP-039.

## History
- 2026-12-05, 1.1.2: the rule. Up to 1.1.1 the first quote inside the braces closed the outer
  text. The black-box evaluation of 1.1.0 found it. The compiler and `stable` built to the same
  bytes with the reading of 1.1.2 as with that of 1.1.1.
- 2026-12-13: restated as behaviour (ADR-0048). Point 4 named the source file and the function
  that hold the rule; it now says only what a writer sees.
- 2026-12-13, 1.1.68.33: owner's decision: the rule of the design. `{{` and `\{` are the only
  braces of a text. The points "a text of the code ends on its line" and "a `{` is a character
  when…" are gone; a text or code not closed is said (point 3).
