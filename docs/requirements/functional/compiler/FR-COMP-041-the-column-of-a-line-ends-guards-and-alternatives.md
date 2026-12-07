---
id: FR-COMP-041
title: The column of a line ends guards and alternatives
status: implemented
priority: must
created: 2026-12-06
updated: 2026-12-06
depends_on: [FR-COMP-038]
related:
  - FR-COMP-003
  - FR-COMP-038
  - FR-TOOL-001
verified_by: [TS-COMP-041]
---
# FR-COMP-041 — The column of a line ends guards and alternatives

Terms used here:
- an *option* is one `|` line of guards (`| x > 0 => ...`) or of alternatives (`| Some v => ...`), or one branch of `||`;
- the *column* of a line is the position of its first character that is not a space (a tab moves to the next multiple of 8);
- the *list* of options is all the options at one level, the first one and those after it.

## Statement
1. **A list of options belongs to the line where its first `|` is.** In
   ```
   sign n =
     | n < 0 => -1
     | n == 0 => 0
     | otherwise => 1
   ```
   the list starts on the line `| n < 0 => -1`, at column 2.
2. **A line further right than that line is part of the current option.** It is the result of the option, or a line of its block, or a nested list of options.
3. **A `|` line at the column of the list is the next option of that list.**
4. **Any other line at that column, or a line further left, ends the list.** A line further left can end several lists at once: one for each level it leaves.
5. **Several `|` on one line belong to the list that starts on that line** (the only case where the column does not decide): `| n < 0 => -1 | n == 0 => 0 | otherwise => 1`. A list that starts after `=`, `=>`, `->`, `(` or `[` in the middle of a line ends where the line after it is not further right than that line.
6. **`)` and `]` end the lists opened inside them.** `(c => | c == 0 => "zero" | otherwise => "other")` is a whole lambda.
7. **The line after one that ends with `=`, `=>` or `->` starts further right than that line.** It is its result. A line at the same column or further left does not build, and the message says so.
8. **A `|` line after lines of a block starts a list inside that block** when it is further right than the line of the block that owns it: guards may follow statements.
9. **`|.` and `||.` are not part of the language.** A written `|.` or `||.` does not build; the message says to delete it, and `stable format` does.

What the writer no longer needs to know: when `otherwise` or a name ends a list, that `|.` closes one, and that guards cannot follow statements. The parser still knows that nothing after `| otherwise =>` is reached (FR-COMP-038, point 11): a `|` line at its column after it does not build.

## Rationale
- The owner, 2026-12-06: the language should have fewer rules, and `|.` is uglier than the indentation that every program already has. "If it is not needed, it is not used": with the column deciding, `|.` is never needed.
- Haskell ends blocks by column (the layout rule, also called the offside rule); Python does the same for its blocks. Programs written in Ridgun were already indented this way: the `|.` found in libs (74 in its released libraries) only repeated what the indentation said.
- The question that needed `|.`: an option of several lines followed by another `|` line. Is the second `|` the next option or a nested list? With the column it is the next option when it is at the column of the list, and a nested list when it is further right.
- The rule is kept in the lexer (a pass named `layout`): it turns columns into the ends of lists that the parser already read. The parser did not change its grammar; the error messages of point 7 and 9 come from the same pass.
- Not chosen: the column of every token in the parser. It would change every function of the parser; the pass changes none.
- Not chosen: the column of the `|` for a list that starts in the middle of a line (`f x = (| a => ...`). The result of such an option is often on the next line, to the left of that `|`; the column of the line that holds the `|` is the one the writer sees.
- Not chosen: keeping `|.` as an option for those who want it. Two ways to write one thing is one rule more, and the owner chose that a written `|.` is an error at once (2026-12-06), with `stable format` deleting it in libs and Solstice.
- The line breaks before a line are held back until its first token is known, and the ends of the levels it closes are written before them (1.1.20). Up to 1.1.19 the breaks were written first and each end was put under them; that copied the tokens written so far for each end, and the pass took 16 s of the 31 s build of the compiler (FINDINGS B27).

## Acceptance Criteria
1. **AC-1**: options of one line and of several lines, with a block in an option followed by the next option, give the value of the option chosen on both back ends.
2. **AC-2**: a nested list that ends with `otherwise`, with a name, or with a constructor, followed by an option of the outer list, gives each value on both back ends.
3. **AC-3**: a line further left than a list ends it (one level and two levels at once), and a statement after the list runs.
4. **AC-4**: guards after statements in a block, several `|` on one line, a list in parentheses over several lines, and `||` branches without `||.` build and give their values.
5. **AC-5**: a written `|.`, a written `||.`, a result at the column of its `=>`, and a `|` line after `| otherwise =>` at its column do not build, each with its message.
6. **AC-6**: comments and blank lines between options, tabs, and `type` declarations with `|` do not change the lists.
7. **AC-7**: `stable format` deletes every `|.` and `||.` and keeps the levels of the lines; the compiler, `stable`, libs and Solstice build with the rule.
8. **AC-8**: the pass `layout` takes a time that grows with the size of the text: the phase "tokenize" of 4000 functions with options of several lines takes at most 3 times that of 2000 plus 300 ms, and at most 2 s (since 1.1.20, FINDINGS B27).
