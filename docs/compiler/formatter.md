# src/main/ridgun/lib/tools/formatter.ridgun: function reference

Brought up to the source of ridgunc 1.1.68.58 on 2026-12-14.

The file is `stable format` (FR-TOOL-001) as 04 says it ("What the tools read"): the print of S, with the comments put back by span. It joins two functions of `front/read`: `surface of` (the lexer, the layout and the parser, `front/read/compose`) and `print file` (`front/read/print`). The print changes spaces and line breaks and nothing else; every word, mark and text keeps the bytes of its span. A source that does not read gives its diagnostics, and the caller (`format done` in `src/main/ridgun/stable/main.ridgun`, stable.md) writes nothing.

Up to 1.1.68.57 the file was a formatter of its own (97 functions): a scanner of lines and tokens, the column alignment of FR-TOOL-001 §2 and §3 (signatures, clauses and `->` lined up), and rewrites of the code (alternatives on the parameters written as clauses, `|.` removed, results moved right of their line). 08 step 1g deletes it: the reading is S, one reader of the language, and a change of code is a migration tool, run once and deleted (04). The alignment of FR-TOOL-001 §2 and §3 is now the print's: the widths of the cells of a signature and of the clause heads that match it, read from S (`group columns` in print.md, FINDINGS E126); `->` lines up nowhere, since `where` is gone from the language.

| Function | Line | What it does | Notes |
|---|---|---|---|
| `format ridgun source` | 19 | The formatted text of a source, read as the file of number 0 (`File 0`), with the diagnostics of its reading (`Out String`, `give`). | Linear: the reader and the print are each one pass (tests/runtime/run-print.sh measures them by the rule of growth). |
