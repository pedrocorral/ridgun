---
id: FR-TOOL-005
title: ridgunc struct prints a file with its functions in an order of definition, and writes nothing
type: functional
status: implemented
priority: should
domain: TOOL
depends_on: [FR-COMP-024]
related: [FR-TOOL-001]
tests: [TS-TOOL-005]
---
# FR-TOOL-005 — `ridgunc struct`: an order of definition

## Statement
`ridgunc struct <file.ridgun>` SHALL read the file and the program it belongs to (the file, its
imports and the prelude), and SHALL print on standard output the text of the file with its
functions in an **order of definition**. It SHALL NOT write or change any file.

The order of definition: a function stands **before every function that calls it**, and the
functions it calls stand before it. The functions that call each other (recursion, and mutual
recursion) are the only exception.

This is a first version. It will be improved step by step; each change goes into this document
with its reason.

## Rationale
Large files of the compiler are hard to follow: `parser.ridgun` has about 10 000 lines and
1 470 functions, and nothing in the text shows who calls whom. Reading from the top down, a
reader who meets a function already knows every function it uses.

## What is known and what is chosen here
Known, and not invented here:
- An order where every function stands after the functions it calls is a topological order of
  the call graph (edges from the caller to the function called).
- Recursion makes cycles. The functions of a cycle are a strongly connected component (Tarjan,
  1972). Haskell does this analysis on its bindings before it infers their types (Haskell 2010
  report, §4.5.1 "Dependency Analysis"); GHC does it too. OCaml, SML, F# and Pascal ask the
  programmer to define a name before its use.
- The opposite convention exists: the *stepdown rule* of *Clean Code* (R. C. Martin), with the
  caller above and the function called below. Tools that rewrite a file by the call graph
  (sdsort for Python, IntelliJ "Keep dependent methods together") follow orders of this kind.
  The owner chose the order of definition.

Chosen here (the topological order is not unique; this is the tie-break):
- A walk in depth from the roots, in the order of the file; the calls of a function are visited
  in the order they appear in its body. Each branch then stands complete and in one piece.
- A function used by two branches or more is a **shared** function. It stands just before the
  first of the branches that use it (option 2 of the discussion of 2026-11-30). It does not stay
  inside the first branch (option 1: the second branch would not be complete), and it does not go
  to a common block at the top of the file (option 3: it would stand far from its users).
  A helper used by almost every branch of a file rises to the point where those branches
  separate, which is often the top of the file: there options 2 and 3 give the same text.

## The rules
### 1. Blocks of the file
- The file is cut into **blocks**. A block starts at a line that begins at column 0, is not a
  comment and is not inside a text (`"…"` or `'…'`, which may span lines), and starts a
  declaration: `fn ::`, `op ::`, `arch ::`, `idem ::`, `type` before a name with a capital,
  `opaque type`, `expand type`, `import`, `module`, `agent ::`, `global ::`, `hardware ::`,
  `context ::`, `shared ::`, `@`, or a line with `=>` and no `=` of its own (a signature
  without `fn ::`). Any other line belongs to the block above it: a clause may stand at column
  0 too (`type err count [] = 0` in `typecheck.ridgun` is a clause, not a `type`).
- The comment lines at column 0 and the blank lines just above a declaration belong to that
  declaration: a comment written above a function moves with it.
- The **head** of the file: when the file starts with a paragraph of comments followed by a
  blank line, that paragraph stays first.
- The **tail**: comment lines after the last declaration stay last.
- A block keeps its text exactly: no line inside it changes. Blank lines at the edges of a block
  are removed, and blocks are separated by one blank line.

### 2. What moves
- A block of a function (`fn ::`, `op ::`, `arch ::`, `idem ::`, or a signature without
  `fn ::`) moves. Its name is the name the parser gives to its first line.
- Two blocks with the same name (a function declared again to add clauses) move together, in
  their order in the file.
- Every other block (`import`, `type`, `opaque`, `expand`, `global`, `hardware`, `agent ::`,
  `context`, `shared`, `@`) stays before the functions, in its order in the file.
- A file whose only `module ::` line stands before its first function is ordered: that line
  stays among the blocks that do not move, above every function, so every function stays in
  the same module (since 1.1.16, ADR-0026: a module cut into several files has the line
  `module :: <name>` at the top of each file). A file with a `module ::` after a function, or
  with two of them, is refused (status 1, nothing printed but the message): moving a function
  across that line would change which module it belongs to.

### 3. The calls
- The program is read like `ridgunc check` reads it: the file, its imports and the prelude, cut
  into tokens and parsed. A function **uses** a function of the file when its body names it in a
  call or as a value (`xs map f`). The body of a `(x => …)` inside it counts as its body.
- The order of the calls of a body is the order the parser holds them. In a pipeline
  `xs -> f -> g` the parser holds `g (f xs)`, so `g` comes before `f`.
- Only the functions of the file are ordered. A call of a function of another file is not an edge.
- A function that calls itself is not its own dependency.

### 4. The order
- The **roots** are the functions of the file that no other function of the file uses, in the
  order of the file (`main`, and in a library its entry points).
- Ordering a function `f` (and the roots, as if one function called them all in turn):
  1. Its **branches** are the functions it uses, in the order of the body, without those already
     placed and without those being ordered above it (a cycle).
  2. A function that two branches or more reach is shared. Before branch `i`, the shared
     functions whose first branch is `i` are ordered, in the order a walk in depth of branch `i`
     meets them.
  3. Then each branch is ordered, in turn.
  4. Then `f` is placed.
- Functions that no root reaches (they are only in cycles) are ordered last, in the order of the
  file.
- In a cycle, the function met first in the walk is placed last; the others stand before it in
  the order of the walk.
- The same file gives the same text every time.

### 5. The output
- Standard output: the head, the blocks that do not move, the functions in the order of
  definition, the tail. Nothing else is printed on success.
- Status 0. A missing or empty file: a message and status 1. No file given: a message that says
  what the command takes, and status 1.

### 6. The measures of a part (`--part`, since 1.1.16)
`ridgunc struct <file.ridgun> --part <prefix>` SHALL print the measures of a **part** of the
program of the file, and nothing else. It writes no file. ADR-0026 decides with these measures
whether a part becomes a submodule; before 1.1.16 they came from a one-off script that matched
names in the text, and a word common in comments or texts added false calls.
- **The program** is the program of the file, read as in rule 3 (the file, its imports, the
  prelude). To measure a part of the whole compiler, give `src/main/ridgun/ridgunc/main.ridgun`.
- **The calls** are the calls of rule 3, over every function of the program (not only those of
  the file): what the parser holds, so a name inside a comment or a text is not a call.
- **The part**: the functions whose name is the prefix, or starts with the prefix and a space
  (`fuse` takes `fuse`, `fuse loop`, not `fused`). Then, again and again until nothing changes,
  a function joins the part when every function that calls it is in the part (a helper only the
  part uses moves with it). A function nothing calls does not join.
- **Lines** of a function: the lines of its blocks (rule 1, with the comments above it), cut
  from the text of the whole program.
- **Printed**, one item a line, functions in the order of the program:
  1. `part <prefix>: <n> functions, <l> lines, <j> joined as helpers`;
  2. `interface: <i> functions called from outside, <c> calls in`, then one line for each:
     `  <name> <- <caller>, <caller>…`; a call is one pair (caller, function called);
  3. `uses from outside: <o> functions, <c> calls out`, then one line for each function used;
  4. `joined: ` and the names of the helpers that joined, separated by `; `.
- Status 0. A prefix that names no function: a message and status 1. `--part` without a prefix:
  a message that says what the command takes, and status 1.
- Not given: the module of each function. The modules of the compiler are put into one
  namespace without markers (ADR-0026, context point 5), so the program does not say which
  file a function came from. The names of the functions used say it well enough.

## Acceptance Criteria
- AC1: Given `src/main/ridgun/ridgunc/main.ridgun`, `ridgunc struct` prints `is ridgunc script`
  before `strip script prefix`, and `strip script prefix` before `strip runner args`.
- AC2: Given any file, the file is byte for byte the same after `ridgunc struct`.
- AC3: In the output, every function stands after the functions of the file it uses, except
  functions that call each other.
- AC4: A shared function stands before the first branch that uses it, not inside it.
- AC5: The output has the same lines as the file (as a multiset), apart from blank lines between
  blocks; texts that span lines and contain `fn ::` stay whole.
- AC6: The output of a program builds and gives the same output as the program.
- AC7: A file with a `module ::` after a function or with two of them, a missing file and no
  file each end with status 1 and a message.
- AC8: A file with one `module ::` before its functions is ordered: the line stays above every
  function, and the output builds and gives the same output as the program (as AC6).
- AC9: `--part p` on a program where `p a` calls `h`, only `p a` calls `h`, `main` calls `p a`
  and `p a` calls `x`, which `main` also calls, prints `2 functions`, the interface `p a <- main`,
  `x` among the uses from outside, and `h` as joined.
- AC10: A name of the part that appears in a comment or a text of another function is not a call.
- AC11: `--part` with a prefix that names nothing, and `--part` without a prefix, end with status
  1 and a message.

## Constraints & Edge Cases
- Pure Ridgun, inside `ridgunc` (it needs the parser; `stable` does not see the compiler,
  ADR-0001).
- `parser.ridgun` (about 10 000 lines) is ordered in a time and memory bounded by TS-TOOL-005.
- The code is the module `structure` (`src/main/ridgun/lib/tools/structure.ridgun`). It imports
  `ast`, `lexer`, `parser` and `names`, the modules whose names it uses. Up to 1.1.22 it was in
  the fixed list of modules of the compiler (`is core compiler mod`), which shared one namespace;
  ADR-0027 ended the list in 1.1.23. A compiler older than 1.0.100 did not have `structure` in
  that list and could not build this source (bootstrap then: build once without `import
  structure` and the `struct` command).

## Out of scope (for now)
- Rewriting the file. The owner judged rewriting in place too risky; the command shows the
  proposal only.
- Ordering across files (each file of a module in several files is ordered on its own), and
  files with a `module ::` after a function.
- Marking shared functions or the sections of the order with comments.

## Applied to the compiler (1.1.13)
- Every source file of the compiler and of `stable` was replaced by the text `ridgunc struct` printed for it, after the joins of 1.1.12 (done then, and not before, because those joins change who calls whom). The command still writes nothing; the files were written from its output.
- Checked for each file: the same lines as before (as a multiset, apart from blank lines between blocks, AC5); the compiler built from them builds itself and reaches the fixed point (AC6), and the gate holds.
- `macho64.ridgun` and `pe64.ridgun` have `module ::` and keep their order (out of scope above).
- The line numbers in the tables of `docs/compiler/` were taken again from the new files.

## Applied to the compiler (1.1.16)
- `macho64.ridgun` and `pe64.ridgun` have one `module :: root` above their functions and are
  now ordered like the other files; `structure.ridgun` and `ridgunc/main.ridgun` were ordered
  again after the code of `--part` was added.
- `--part` on the whole compiler (`ridgunc/main.ridgun`), 2026-12-07: `fuse` 291 functions,
  1 775 lines, interface 25; `cpu` 255 functions, interface 23; `prr` 32 functions, interface 4.
  The lines are higher than in the table of ADR-0026 because the comments above a function
  count with it. `cpu` has 6 more functions in its interface than the one-off script found:
  functions such as `emit cpu variants` and `with cpu units` work on processor operations but
  their names do not start with `cpu`, so they are outside the part. Step 4 of ADR-0026 takes
  them in by name.

## Applied to the compiler (1.1.23)
- `macho64.ridgun` and `pe64.ridgun` lost their `module :: root` line (ADR-0027): with the fixed
  list gone they are ordinary modules, `macho64` and `pe64`, and `compiler.ridgun` imports both.
  Both files were already in the order `ridgunc struct` prints.

## Applied to the compiler (1.1.68.59)
- The blocks are read from S (08 step 1h, 04 "What the tools read"): each item of S and each
  comment has a span, and their lines are the blocks. Rule 1 reads the same with S in place of
  the line scanner: a comment at the first column above an item is the item's, an indented line
  is the item's above it (layout), a clause at the first column joins its signature, a line no
  span takes is blank. The scanner of lines, its kinds of lines and the name read from the first
  line by the old parser are gone.
- The name of a block (rule 2) is the key the reader of the build gives the signature: its words,
  numbers and marks as written, made a key by `key of written` (ASSUMPTIONS A40). The calls
  (rule 3) are given by the driver (`program calls`, front/meaning): a tool imports common and
  front/read only (02).
- Decided differences, over the 941 sources of src/main/ridgun and tests/cases compared with the
  struct of 1.1.68.58: (1) blank lines before the tail are gone (rule 1, "blank lines at the edges
  of a block are removed"; the old struct kept two before a tail in nine files); (2) a file that
  does not read is not ordered: its diagnostics and status 1 (33 cases of syntax errors; the old
  struct ordered their lines); (3) a `module ::` after a function is said at its place as a
  diagnostic (38 files). Every other file gives the same bytes.
- `--part` (rule 6) counts the lines of a function from the blocks of S of its own file, and prints
  a name as written (`written name of`): the old one printed a `_` written in a name as `  U  `
  and missed lines of functions whose name has one (FINDINGS E85).
- `--part` on the whole compiler gives what 1.1.68.58 gave: `fuse` 302 functions, 1 837
  lines; `cpu` 264 functions, 1 570 lines; `prr` 32 functions, 143 lines; the same interfaces.
