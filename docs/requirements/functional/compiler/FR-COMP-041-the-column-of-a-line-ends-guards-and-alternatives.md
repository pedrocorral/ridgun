---
id: FR-COMP-041
title: The column of a line ends guards and alternatives
status: implemented
priority: must
created: 2026-12-06
updated: 2026-12-13
depends_on: [FR-COMP-038]
related:
  - FR-COMP-003
  - FR-COMP-038
  - FR-TOOL-001
  - FR-COMP-048
verified_by: [TS-COMP-041]
---
# FR-COMP-041 — The column of a line ends guards and alternatives

Restated on 2026-12-13 as behaviour (ADR-0048); no rule changed. The same rule for declarations,
clauses and the lines of a block is FR-COMP-048.

Terms used here:
- an *option* is one `|` line of guards (`| x > 0 => ...`) or of alternatives
  (`| Some v => ...`), or one branch of `||`;
- the *column* of a line is the position of its first character that is not a space (a tab moves
  to the next multiple of 8);
- the *list* of options is all the options at one level, the first one and those after it.

## Statement
1. **A list of options belongs to the line where its first `|` is.** In
   ```
   fn :: sign Int => Int
         sign n   =
           | n < 0 => -1
           | n == 0 => 0
           | otherwise => 1
   ```
   the list starts on the line `| n < 0 => -1`, at column 8.
2. **A line further right than that line is part of the current option.** It is the result of the
   option, or a line of its block, or a nested list of options.
3. **A `|` line at the column of the list is the next option of that list.**
4. **Any other line at that column, or a line further left, ends the list.** A line further left
   can end several lists at once: one for each level it leaves.
5. **Several `|` on one line belong to the list that starts on that line** (the only case where
   the column does not decide): `| n < 0 => -1 | n == 0 => 0 | otherwise => 1`. A list that starts
   after `=`, `=>`, `->`, `(` or `[` in the middle of a line ends where the line after it is not
   further right than that line.
6. **`)` and `]` end the lists opened inside them.**
   `(c => | c == 0 => "zero" | otherwise => "other")` is a whole lambda.
7. **The line after one that ends with `=`, `=>` or `->` starts further right than that line.**
   It is its result. A line at the same column or further left does not build, and the message
   says so.
8. **A `|` line after lines of a block starts a list inside that block** when it is further right
   than the line of the block that owns it: guards may follow statements.
9. **`|.` and `||.` are not part of the language.** A written `|.` or `||.` does not build; the
   message says to delete it, and `stable format` does.
10. **A group closes with its own closer.** A `(` closes with `)`; a `[` (a list, a tensor, an
    index) closes with `]`.
    - The words in a group are read as anywhere else. So a group goes on to the next line only
      where its expression does: after a line that ends with `=`, `=>` or `->` (point 7) or with
      an operator that waits for its right operand, and before a line that starts with `->` or
      `|`. A comma does not take the next line.
    - Where the group can end, its closer must come. Anything else there stops the build with a
      syntax error at the place of the opener: the end of the line, the end of the file, the
      closer of another group, or another token. The error names what came:
      `the '(' is not closed: the line ends before its ')'`,
      `the '(' is not closed: ']' comes before its ')'`.
    - The rule is the same in expressions, in patterns (`f (Some n = ...`) and in types
      (`fn :: f (Maybe Int => Int`).
    - After the error, the reading goes on after the group's own closer when the line has it, so
      the groups around it close as written and say nothing more. An error found inside the group
      first (a group inside it left open, a parameter a lambda does not take) is the one said: it
      names the first fault.
11. **A token starts what is read where it stands.** Where an expression, a type or a variant of a
    type starts, a token that cannot start one stops the build with a syntax error at its place
    that names it (`']' cannot start an expression`, `',' cannot start a type`,
    `'3' cannot start a variant of a type`). The end of the line or of the file there says what is
    missing (`a type is missing: the line ends`). The rest of the line is not read again. Such a
    token is never taken for a value: not `()` for an expression, not `Int` for a type, and the
    rest of a type declaration is not dropped.

What the writer no longer needs to know: when `otherwise` or a name ends a list, that `|.` closes
one, and that guards cannot follow statements. Nothing after `| otherwise =>` is reached
(FR-COMP-038, point 11): a `|` line at its column after it does not build.

## Rationale
- The owner, 2026-12-06: the language should have fewer rules, and `|.` is uglier than the
  indentation that every program already has. "If it is not needed, it is not used": with the
  column deciding, `|.` is never needed.
- Haskell ends blocks by column (the layout rule, also called the offside rule); Python does the
  same for its blocks. Programs written in Ridgun were already indented this way: each `|.` only
  repeated what the indentation said.
- The question that needed `|.`: an option of several lines followed by another `|` line. Is the
  second `|` the next option or a nested list? With the column it is the next option when it is at
  the column of the list, and a nested list when it is further right.
- The columns are read once, before the grammar: the grammar did not change, and the messages of
  points 7 and 9 come from that one reading.
- Not chosen: the column of every token in the grammar. Every rule of the grammar would then know
  about columns.
- Not chosen: the column of the `|` for a list that starts in the middle of a line
  (`f x = (| a => ...`). The result of such an option is often on the next line, to the left of
  that `|`; the column of the line that holds the `|` is the one the writer sees.
- Not chosen: keeping `|.` as an option for those who want it. Two ways to write one thing is one
  rule more, and the owner chose that a written `|.` is an error at once (2026-12-06), with
  `stable format` deleting it.
- Not chosen for point 10: a line further right goes on with an open group, as Python joins the
  lines inside brackets. A comma at the end of a line would then take the next line, a rule of its
  own for one form. Where an expression goes on is already known, so a group goes on where its
  expression does; a list over several lines is not Ridgun (ADR-0038).
- Not chosen for point 10: checking the groups where the columns are read. That reading knows the
  groups but not the grammar: a list cut after a comma has its `]` on the next line, so it is
  balanced and is still not read. It also does not have the place of the opener.
- Point 11 is one rule for every place: what starts nothing is said where it is written. The rule
  was already written for a name that binds (a token that is no name there is a syntax error that
  names it, never `_`) and for a closer (point 10).
- Not chosen for point 11: a search for such tokens before the grammar is read. It would be a
  second reader of the grammar, and only the reader knows what starts where it stands.

## Acceptance Criteria
1. **AC-1**: options of one line and of several lines, with a block in an option followed by the
   next option, give the value of the option chosen on every back end.
2. **AC-2**: a nested list that ends with `otherwise`, with a name, or with a constructor,
   followed by an option of the outer list, gives each value on every back end.
3. **AC-3**: a line further left than a list ends it (one level and two levels at once), and a
   statement after the list runs.
4. **AC-4**: guards after statements in a block, several `|` on one line, a list in parentheses
   over several lines, and `||` branches without `||.` build and give their values.
5. **AC-5**: a written `|.`, a written `||.`, a result at the column of its `=>`, and a `|` line
   after `| otherwise =>` at its column do not build, each with its message.
6. **AC-6**: comments and blank lines between options, tabs, and `type` declarations with `|` do
   not change the lists.
7. **AC-7**: `stable format` deletes every `|.` and `||.` and keeps the levels of the lines; the
   compiler, `stable` and every program the gate builds build with the rule.
8. **AC-8**: the reading of the columns takes a time that grows with the size of the text: the
   phase "tokenize" of 4000 functions with options of several lines takes at most 3 times that of
   2000 plus 300 ms, and at most 2 s.
9. **AC-9**: a `(` or `[` left open at the end of its line, at the end of the file, before the
   closer of another group, or before another token stops the build with a syntax error at its
   place that names what came. The places are a call, a list, a tuple, an index of a tensor, a
   pattern and a type in a signature. The groups that go on to the next line after `=>`, after an
   operator and before a `|` or `->` line still build and give their values.
10. **AC-10**: a token that cannot start an expression (in a statement, an argument, an item of a
    list), a type (a parameter, the result, an argument of a constructor) or a variant of a type,
    and the end of the line where a type starts, stop the build with a syntax error at the place
    of the token that names it; the forms that start each of them still build.

## History
- 1.1.11, 2026-12-06: the rule of the column; `|.` and `||.` leave the language.
- 1.1.20 (FINDINGS B27), AC-8: the line breaks before a line are held back until its first token
  is known, and the ends of the levels it closes are written before them. Up to 1.1.19 each end
  copied the tokens written so far, and the reading of the columns took 16 s of the 31 s build of
  the compiler.
- 1.1.47, 2026-12-12 (FINDINGS A140), point 10 and AC-9: up to 1.1.46 a group took whatever came
  where its closer should be. `("x"` built and gave `x`; `["one"` gave `["one"]`; `(1 + 2]` was
  `(1 + 2)`; a list cut after a comma gave "'<expr>' is not a function"; a call cut after an
  argument gave "unknown or invalid top-level declaration near ')'"; an open `(` in a pattern gave
  "'=' cannot be a pattern"; an open `(` in a signature was read as another type. It was an
  implementation error, not a rule: each reader had a last clause that returned without its
  closer.
- 1.1.49, 2026-12-12 (FINDINGS A147), point 11 and AC-10: up to 1.1.48 three readers made a value
  for a token they did not take. `x = ]` built and printed `()`, and `[1, , 2]` said
  "'<expr>' is not a function"; `fn :: f , => Int`, `fn :: f Int => 3` and `fn :: f Int =>` (no
  result) built; `type Color = Red | 3 | Blue` said "undefined variable 'Blue'" at a use. It was
  an implementation error: the rule existed (FINDINGS E22 rule 3, 1.1.37) and was not applied to
  every reader.
- 1.1.55 (FINDINGS A154), point 10: after the error of an open group, the reading goes on after
  the group's own closer.
- 2026-12-13: AC-7 and the rationale named two other repositories that had to build with the
  rule. A requirement of the compiler is checked by the gate of this repository; the names are
  removed.
- 2026-12-13: the example of point 1 had its clause at column 0, where FR-COMP-048 point 2 lets
  no clause stand; it is written as in a file now. "Both back ends" is "every back end".
