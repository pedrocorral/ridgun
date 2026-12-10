---
id: ADR-0034
title: A pattern is a pattern in every pass, and a syntax error has the place of its token
status: accepted
date: 2026-12-10
supersedes: []
affects: [FR-COMP-038, FR-COMP-041, src/main/ridgun/lib/ast.ridgun, src/main/ridgun/lib/parser.ridgun, src/main/ridgun/lib/lexer.ridgun, src/main/ridgun/lib/typecheck.ridgun, src/main/ridgun/ridgunc/main.ridgun]
---
# ADR-0034 — A pattern is a pattern in every pass, and a syntax error has the place of its token

## Context
RG-130 and RG-131 (FINDINGS A82, A83) came from two shortcuts, not from one wrong line.
1. The alternatives `e -> | p => r` were kept as calls, `__alternatives__ [__alternative__ [p, c, r]]`, with the pattern `p` written as an expression (`pattern as expr`, `__pctor__`, `__pcons__`, `__pseq__`) and read back with `expr as pattern`. Every pass that walks expressions saw the pattern as an expression unless it had a clause for `__alternative__`. When ADR-0031 made the operands of a constructor names, the module pass, which had no such clause, read `| Box t =>` with `t` as a function of the program.
2. A syntax error had no place of its own. Tokens carry no position, so the place was searched in the text: from the declaration of the last function, the first line that starts with the text of the token. It lands on another line whenever an earlier line starts the same way (RG-131: lines 47, 192, 231 for a fault at 435). Errors found inside a body had no place at all.
## Options considered
1. Fix each pass that meets the encoded pattern (done for RG-130 in `rewrite expr`). Cheap, and the next pass that walks expressions breaks the same way: the type of the tree does not say that a pattern is there.
2. A node of the tree for the alternatives whose patterns are `RPattern`: `EAlts [RAlt]`, `RAlt = Alt RPattern RExpr RExpr`. The walks over the kids of an expression (`expr kids`, `expr map kids`) give the condition and the result, never the pattern; a pass that binds names says so where it meets `EAlts`. The checker of Ridgun makes every `case` over the tree see the new node.
3. A position in every token (`RToken` with a place). Exact, and it changes every pattern over tokens of the parser (thousands).
4. The place of each token kept beside the tokens (an offset in the text for each token, and an error that records which token it stopped at by the tokens left after it). The tokens go through several passes that drop, add and copy them (the layout pass, `drop layout marks`, `expand cpu ops`, the chunks of the top level, the texts in braces): each one would have to keep the table in step, and a pass that forgot would give wrong places without a word.
5. The place of its line in each `TokNewline`: the file, and the line and column of each token of the line, the newline last. A token keeps its place in every pass that moves tokens, because the newline after it moves with it; an error counts the tokens before the next newline of its own list. Only the patterns over `TokNewline` change (about 80). The loader marks where the text of a file starts or resumes; the markers of the modules were there already (`@__rg_file__`, `@__rg_mod_enter__`, `@__rg_mod_exit__`), and `@__rg_at__ n` is written after each `import` it replaced.
## Decision
Option 2 for the alternatives, and option 5 for the places. `pattern as expr`, `expr as pattern`, `__pctor__`, `__pcons__`, `__pseq__`, `__alternative__` and `__alternatives__` leave the compiler, and so does the search of the text (`locate syntax err in file`, `find tok line in src`, `find fn start in src`). Every syntax error, at the top level or inside a body, says the file, the line and the column of its token.
Not taken: option 1 (the same fault again in the next pass); option 3 (the same exact places, for a change of every rule of the parser); option 4 (places kept in step by hand through every pass of the tokens).
Not covered: the errors of the reading of names (`rd read`: two names that fit, an operand missing, the words of a template out of place), made on the tree after the tokens are gone. They say the function, as before; a place for them needs a place in the nodes of the tree.
The column counts characters, not bytes; a tab is one column, as editors count. A newline the compiler makes (the variants of `arch ::`) has no place, and an error before it says none.
## Consequences
- Requirements to update: none. FR-COMP-038 does not change (the alternatives are a node of their own; nothing a program sees changes). The spec has no section on the messages of the compiler; the form of a syntax error, `syntax error at file:line:column: ...`, is recorded here.
- Tests to update: the cases of syntax errors that promise a message; new cases for the place of an error at the top level, inside a body and in an imported file.
- Code to update: ast.ridgun (`EAlts`, `RAlt`, `TokNewline RLinePlace`), lexer.ridgun (places of the lines, the layout pass keeps the newlines it holds), parser.ridgun (every `__alternative__`, every `__syntax_error__`), typecheck.ridgun (strict checks of alternatives), ridgunc main (the places of errors).
