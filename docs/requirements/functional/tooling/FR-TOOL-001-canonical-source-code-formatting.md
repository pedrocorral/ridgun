---
id: FR-TOOL-001
title: Canonical aesthetic source code formatting (stable format)
type: functional
status: implemented
priority: must
domain: TOOL
depends_on: []
related: [FR-COMP-041]
tests: []
---
# FR-TOOL-001 — Canonical aesthetic source code formatting (`stable format`)

> **Note (2026-12-14, 1.1.68.58):** from 08 step 1g `stable format` is the print of S (docs/compiler/design/04-front.md, What the tools read): spaces and line breaks change, nothing else; one space between two atoms that do not touch. The column alignment of §2 and §3 and the rewrites of code below (alternatives as clauses, closers removed, results moved) describe the formatter of 1.1.68.56 and earlier, which that step deleted (docs/compiler/ASSUMPTIONS.md A38). A file that does not read is left as it is, its diagnostics said, and the run ends with status 1.

## Statement
The `stable` build tool SHALL provide a `format` command (`stable format [path...]` and interactive `stable> format [path...]`) that formats Ridgun (`.ridgun`) source files according to the canonical signature-aligned layout rules defined in `ridgun-mode.el`, purely as an aesthetic tooling transformation without making column alignment a compiler requirement.

## Rationale
Ridgun's column-aligned signatures (`fn ::` / `op ::`), pattern clauses, and `where` bindings make mathematical and natural-language definitions immediately scannable. Providing a deterministic, self-hosted `stable format` command ensures uniform code aesthetics across editors and CI without coupling the `ridgunc` parser/compiler to whitespace alignment rules.

## Canonical Formatting Specification

> **Non-normative for Compilation**: The `ridgunc` lexer and parser are whitespace-agnostic within a line. Unformatted and formatted `.ridgun` files are semantically identical and both compile without error or warning.

### 1. Alignment Group Boundaries
- Each `fn :: ...` or `op :: ...` declaration starts an **alignment group** extending through its definition clauses and `where` bindings until the next top-level declaration (`fn`, `op`, `type`, `import`, `global`, `context`, `shared`, `hardware`, or `@`).
- Atomic LHS tokens are scanned left-to-right, treating quoted strings (`"..."`, `'...'`), bracketed lists/types (`[...]`), and parenthesized patterns/types (`(...)`, `Tensor(...)`) as indivisible tokens.

### 2. LHS Column Geometry (Base Column = 6)
- Both `fn :: ` and `op :: ` occupy 6 characters, placing token $0$ of the signature LHS at column $C_0 = 6$.
- Let $N$ be the number of LHS tokens before `=>` / `->` in the signature.
- For each column index $i \in [0, N-1]$, the column width $W_i$ is initialized to $\text{len}(\text{sig\_tok}_i)$ and expanded across matching definition clauses **only for clause pattern tokens with $\text{len}(\text{clause\_tok}_i) \le 18$**:
  $$W_i = \max\left(\text{len}(\text{sig\_tok}_i),\; \max_{\substack{\text{clause} \\ \text{len}(\text{clause\_tok}_i) \le 18}} \text{len}(\text{clause\_tok}_i)\right)$$
- Input patterns wider than `18` characters (such as deep nested ADT deconstructions) are treated as **outliers**: they do not stretch $W_i$ for the signature or the remaining clauses, and simply overflow on their own line with a single space (`" "`) before the next token.
- The starting column $C_i$ for token $i$ is:
  $$C_0 = 6, \qquad C_i = C_{i-1} + W_{i-1} + 1 \quad (i \ge 1)$$
- Matching definition clauses start at column $C_0 = 6$ (aligned directly beneath the first token after `fn :: ` / `op :: `), with each argument pattern $i$ placed at column $C_i$.

### 3. Vertical Alignment of `=>`, `=`, and `->`
- For any `where` binding `<lhs> -> <rhs>` inside the group, its base indentation is $I_{\text{where}} = 6 + 2 \times 2 = 10$ spaces.
- The operator column $C_{\text{arrow}}$ for the group is:
  $$C_{\text{arrow}} = \max\left(C_{N-1} + W_{N-1} + 1,\; \max_{\text{where}}\big(10 + \text{len}(\text{where\_lhs}) + 1\big)\right)$$
- The return/RHS column is:
  $$C_{\text{ret}} = C_{\text{arrow}} + \text{len}(\text{sig\_arrow}) + 1$$
- **Signature line**: `=>` (or `->`) starts at $C_{\text{arrow}}$ and the return type starts at $C_{\text{ret}}$.
- **Single-line clause (`<lhs> = <rhs>`)**: `=` is placed at $C_{\text{arrow}}$ and `<rhs>` starts at $C_{\text{ret}}$ (aligned under the return type).
- **Multi-line block clause (`<lhs> =`)**: When `=` is at the end of the line (followed by an indented block on the next line), `=` is also placed at $C_{\text{arrow}}$ (aligned directly beneath `=>`).
- **`where` binding (`<lhs> -> <rhs>`)**: `<lhs>` starts at column 10, `->` starts at $C_{\text{arrow}}$, and `<rhs>` starts at $C_{\text{ret}}$.
- **Compact Fallback for Wide or High-Arity Signatures (`num_params > 4` or `total_sig_len > 80`)**: When a signature has more than `4` parameter slots or its aligned signature line (`ret_col + len(ret_type)`) would exceed `80` columns, horizontal column padding is disabled for that group: the signature, its clauses (still starting at column `6`), and its `where` bindings (still starting at column `10`) separate tokens with a single space (`" "`).

### 4. Structural Indentation (Offset = 2 Spaces)
- **Column 0**: Top-level declarations (`fn ::`, `op ::`, `type`, `import`, `global`, `context`, `shared`, `hardware`, `@`).
- **Column 6**: Definition clauses belonging to an enclosing `fn ::` or `op ::` signature.
- **Column 8 (`6 + 2`)**: Guard lines (`| cond => expr`), parallel pipe branches (`|| expr`), and the `where` keyword line inside a function/operator group.
- **Block body lines**: When the previous non-blank, non-comment line ends with `=`, `where`, or `do`, the following block body is indented by `+2` spaces relative to the opening line (`8` spaces for a body directly under a column-6 clause; `2` spaces for a body under a column-0 clause). Subsequent statements in the same block preserve that block indentation.
- **Guards and alternatives (FR-COMP-038)**: a guard or an alternative line that ends with `=>` opens a block like `=`: its guards, alternatives or statements are `+2` from it. Up to 1.1.2 only `=` opened one (the guard form before 1.1.0), and nested guards were written at the column of the outer ones. Alternatives after a line that ends with `->` are `+2` from it (FR-COMP-038 Alternatives 10).
- **The end of a block** (FR-COMP-041, from 1.1.11): the column of a line says which block it is in, so the formatter changes how many spaces a line has but never its block. Lines the author wrote at one column inside one block get one column; a line further right than the lines around it stays further right; a line that the author wrote left of the computed column keeps its column, never left of the body. The rules above give the columns of a canonical text; this pass only corrects a column that would move a line into another block (`fmt keep levels`). The column alignment of a signature reads only the clause heads: a body line that starts with the name of the function (a call of itself) is not a head (up to 1.1.10 it widened the columns).
- **Closers**: `|.` and `||.` are not part of the language from 1.1.11 (FR-COMP-041), so every one is removed, at the end of a line (two on one line too) or alone on a line; a comment on the line stays. Up to 1.1.10 only the `|.` after a one-line `| otherwise => e` (from 1.1.3) or after a one-line alternative that takes every value (from 1.1.9) was removed.
- **Results left of their line** (from 1.1.11, FR-COMP-041 point 7): a result written at the column of the line that ends with `=`, `=>` or `->`, or left of it, was read up to 1.1.10 and does not build from 1.1.11. The formatter moves it two columns past that line with the lines that belong to it: after `=` or `=>`, the lines up to a `|` line at the column of the opening line or left of it; after `->`, the `|` lines and the lines deeper than them; a line left of the first moved line ends the move. So a library written for 1.1.10 needs only `stable format` to build with 1.1.11. Not chosen: leaving these lines for the author to move, because libs and Solstice would then stop building on the day of the release.
- **A block line left of its block** (from 1.1.11, FR-COMP-041): a line of the block of an option written left of that block, with the next option of the list right after it (`sha512 blocks loop` in the crypto library of libs), was the last line of the block up to 1.1.10, when a block went on to the next `|` line. From 1.1.11 it would end the list and leave the next option outside every list, so it can only be a line of the block: the formatter moves it to the column of the line before it. A line that ends with `=`, `=>` or `->`, or that binds a name (` = `), is left where it is: guards after it may be its own (FR-COMP-041 point 8).
- **Texts** (from 1.1.11): the source is cut into lines with the lexer's own end of a text (`scan string end`), so a text whose braces hold a text with an escaped quote (`{list nth or xs 9 "q\"uote"}`, FR-COMP-039) ends where the compiler reads it. Up to 1.1.10 the formatter closed the text at the first quote inside the braces, took the rest of the file as one line, and added a blank line at the end on every run.
- **Alternatives on the parameters become clauses** (from 1.1.5, FR-COMP-038 Alternatives 12): a clause whose whole body is alternatives on a tuple of its parameters, `walk n acc k =  (n, acc, k) ->`, is written as the clauses it is, when the rule of `alternatives.ridgun` says nothing can change (the rule the compiler and `--strict` use). Alternatives of one pattern become one clause with guards, the last `| otherwise =>`; a pattern with a space or `:` gets parentheses (`size (Some v) _`); a `_` whose parameter the result uses is written as the parameter; a result below its alternative moves with its lines, two columns under the clause or its guard. Comments stay: the comment of the clause goes on a line before the clauses, the comment of an alternative at the end of its first line, lines of comments between alternatives before the next alternative. Alternatives that cannot be clauses stay as they are. The names an alternative uses are read as every word of its condition and result, texts included: more names than it uses only leaves the alternatives as they are, so the text is never changed into a program with another meaning.
- **Parentheses that change nothing are not written** (1.1.70.0; owner, 2026-12-29): a pair of parentheses is left out when the program without it is read as the same program: around a name with no argument (`mem load m a (width word)` is written `mem load m a width word`), around a single name or number, and around a part of a formula that the order of the operators already groups so. A pair that the reader of the compiler needs, or that changes the grouping, stays. This is the one change `stable format` makes beside spaces and line breaks: design 04 (*What the tools read*) says it changes spaces and line breaks, and this point, decided later by the owner, adds this one change. Why: parentheses written out of caution hide the ones that matter. Not chosen: an error of `--strict` for such a pair (the writer would remove by hand what a tool removes without a fault).
- **One empty line between alternatives and `||` lines at the same column** (1.1.70.0; owner, 2026-12-29): where a group of `|` lines and a group of `||` lines stand one after the other at the same column, in either order, `stable format` writes one empty line between the two groups, and no other. It writes none between the head of the function and its first line, and none before `||` lines indented under an alternative or an expression: the indentation separates those. Why: `|` and `||` at one column look alike, and the eye does not see where the conditions end and the values begin. It is a matter of how the code looks, not of what it says, so it is a rule of the formatter and the language does not change; the compiler reads the file with and without the line as the same program. Not chosen (owner and requirements session, the same day): an empty line also after the head of the function when the `||` lines come first, which takes the body away from its head and makes two styles of the two orders; a word such as `where` before the values, which the owner did not want to open.
- **Blank lines and comments**: Blank lines are emitted as empty lines (`""` with trailing whitespace stripped); standalone comment lines (`-- ...`) at the top level stay at column 0, and inside a function body follow the surrounding indentation.

## Acceptance Criteria
- AC1: Given an unaligned Ridgun `.ridgun` file containing `fn ::` and `op ::` declarations with multiple clauses, guards, and `where` bindings, when `stable format <file>` is executed, then the file is rewritten in-place with aligned LHS columns ($C_0 = 6$), aligned `=>`/`=`/`->` columns ($C_{\text{arrow}}$), and 2-space structural indentation.
- AC2: Given a project with `build.ridgun`, when `stable format` is executed with no path arguments, then all `.ridgun` files in `source_dir`, `test_dir`, and `build.ridgun` are formatted in-place.
- AC3: Given any `.ridgun` file, the output of `stable format` SHALL pass `stable check` whenever the original does, and the program SHALL give the same output. Alternatives on the parameters that can be clauses fail `stable check` as written (FR-COMP-038 Alternatives 12) and pass it once formatted.
- AC4: The compiler built from its sources after `stable format` is byte for byte the compiler built from the sources as written (checked for 1.1.3 on every source of `src/main/ridgun`).
- AC5: Alternatives on the parameters that can be written as clauses are written as clauses, with guards, parentheses, moved results and kept comments; alternatives that cannot stay; a second run changes nothing; the program gives the same output and builds with `--strict` (`tests/runtime/run-stable.sh`, 1.1.5).
- AC6 (1.1.70.0): Given a file with parentheses that change nothing, when `stable format` runs, then they are gone, the file passes `stable check` whenever the original does, the program built from it is byte for byte the program built from the original, and a second run changes nothing.
- AC7 (1.1.70.0): Given a function with alternatives and, after them at the same column, `||` lines with no empty line between, and the same function with the `||` lines first, when `stable format` runs, then each has one empty line between the two groups and none after its head; `||` lines under an alternative get none; a second run changes nothing; and the program built is the same bytes as before.

## Actors & Permissions
- Any developer or CI pipeline invoking `stable format`.

## Constraints & Edge Cases
- Must be implemented 100% in pure Ridgun inside `stable`.
- Must be idempotent: running `stable format` a second time on an already formatted file produces zero changes.
- Must preserve string literal contents (both `"..."` and `'...'`) and inline/standalone `--` comments.

## Out of scope
- Enforcing formatting rules inside `ridgunc` as compiler errors or warnings. (Alternatives on the parameters that can be clauses are refused by `--strict` as a rule of the language, FR-COMP-038 Alternatives 12, not as a rule of layout.)
