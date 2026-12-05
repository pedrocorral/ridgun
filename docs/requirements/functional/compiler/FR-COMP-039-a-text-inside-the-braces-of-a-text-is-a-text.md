---
id: FR-COMP-039
title: The code in the braces of a text may hold texts of its own
status: implemented
priority: must
created: 2026-12-05
updated: 2026-12-05
depends_on: []
related:
  - FR-COMP-027
verified_by: [TS-COMP-039]
---
# FR-COMP-039 — The code in the braces of a text may hold texts of its own

## Statement
1. **Code in a text.** In a text in double quotes, `{expr}` is replaced by the value of `expr`. `expr` is any expression, and it may hold texts of its own: `"got {list nth or xs 1 "x"}"`, `"{list nth or xs 5 ""}"`, `"{f "a {name} b"}"`. A quote inside the braces opens a text of the code; it does not close the outer text.
2. **A text of the code ends on its line.** One that would go past the end of the line was the end of the outer text, and the `{` before it is a character.
3. **A `{` is a character of the text, not code, when:**
   - it is written `{{` (and `}}` is `}`), or `\{` (and `\}`);
   - the line, or a `;`, comes before its `}`;
   - its code starts with a quote: `"{" + name + "}"`, `"{ " + name + " }"`;
   - its code holds a `\` outside a text of its own: `"{\"key\": {v}}"` is `{"key": 7}`;
   - its code is empty: `"{}"` is `{}`.
4. **One reading.** The lexer decides where each text ends and which braces are code; the parser reads the code with the same rule (`code brace end`, `lexer.ridgun`). The code is kept as it was written, so the escapes of its own texts are read once, by the text they belong to.

## Rationale
- The first quote inside the braces closed the outer text up to 1.1.1. `"{list nth or xs 1 "x"}"` gave `undefined variable 'x'`, and `"{f ""}"` printed the braces as they were, with the `""` turned into a space (black-box evaluation of 1.1.0, 2026-12-05). Code in braces is an expression; an expression may hold a text.
- The cases of point 3 keep every text that was written before as it was: the compiler and `stable` build to the same bytes with the lexer of 1.1.2 as with the one of 1.1.1.
- Not chosen: refusing a quote inside the braces with a message. It would name the problem but keep a limit that the rule of an expression does not have.
- Not chosen: code that starts with a quote (`{"[" + s + "]"}`). It cannot be told apart from `"{" + s + "}"`, which builds a text with braces, and is common. Such code is written with a name first, or bound to a name before the text.

## Acceptance Criteria
1. **AC-1**: `"got {list nth or xs 1 "x"}!"` with `xs = ["a", "b"]` prints `got b!`; with index 5 and `""`, `got !`; with `"no {name}"` as the default, `got no ana!`; `{list nth or xs 9 "q\"uote"}` prints `q"uote`.
2. **AC-2**: `"{" + name + "}"`, `"{ " + name + " }"`, `"{\"key\": {v}}"`, `"{{literal}}"`, `"\{x\}"`, `"a { b"` and `"{}"` print `{ana}`, `{ ana }`, `{"key": 7}`, `{literal}`, `{x}`, `a { b` and `{}`.
3. **AC-3**: the compiler and `stable`, built by a compiler with this rule and by one without, are the same bytes.
