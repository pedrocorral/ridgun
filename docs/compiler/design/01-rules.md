---
id: DESIGN-COMP-01
title: Rules for whoever writes the compiler — what is allowed, what is refused, how it is checked
status: accepted
related: [ADR-0047, DESIGN-COMP-00, DESIGN-COMP-02, DESIGN-COMP-03]
read_when: Before every change to the compiler. Before a review. When a fix seems to need "just one more clause".
---
# 01 — Rules

This file stands under `STONE.md`. The stone has the aim and the seven laws; read it first. Here the
laws are spelled out as rules that a reviewer, or a program, can answer with yes or no, with the
protocols and the checks.

Every rule here states a law, and none is set aside. If a rule is wrong, it is changed here first,
with an ADR.

**No rule limits the length of a function, the number of its parameters, the width of a line or the
length of a file.** Such numbers do not tell a good design from a bad one. What does is how the parts
are joined, made general and reused (§4, and `09-composition.md`). A long function or a long list of
arguments is a sign to read: usually a missing record (D4), two jobs in one, or a general part that
was not taken out. The cause is repaired; nothing is counted.

The order of thought is fixed: **data, then algorithm, then code**. If a change is hard, the data is
wrong. Change the data.

## 1. The ten rules that matter most
| # | Rule | Why (root cause in 00) |
|---|---|---|
| 1 | A fact has one home: a field of a type, or a row of a table. Never a spelling, a prefix, a position in a list, a range of a number, or a comment | C2, C9 |
| 2 | A stage reads its input type and gives its output type. It imports nothing to its right, and does no input or output | C1, C7 |
| 3 | Text is data at three edges only: source in, messages out, names in the output file. Between them nothing compares, cuts, joins or searches a text to learn what a thing is | C2, C3 |
| 4 | A match on a type of the compiler names every constructor. Only the walk of a tree ends with a catch-all | C1 |
| 5 | What cannot happen is `ice`; what the user did wrong is a `Diag`. There is no third result: no default value, no fallback path | C12 |
| 6 | One rule of the language is written in one function. If a second place needs it, it calls that function | C12 |
| 7 | A pass never matches the output shape of another pass. What it needs, the other pass gives as data | C1 |
| 8 | A fault is repaired at the first stage whose output is wrong, by a rule that is general. Never by a clause for the reported shape | C12 |
| 9 | No two paths for one job. A new path replaces the old one in the same change, or goes through a named adapter that has a removal step | C11, C12 |
| 10 | A comment says what is true now and why. History lives in git; a finding lives in its document | C12 |

**The reach of rule 4** (said 2026-12-30 by the design session, for 1.2.0.0; FINDINGS E1147). The
rule is of every type of the compiler, a tree or not. A last case that takes the rest stands only
where what it answers is right of a constructor added later, by what the function is: the walk of
a tree; a function that hands the rest to one that reads every form; a question of one form (is
it this one? its parts, or nothing), asked of one value or of several at once. Every other choice
names every constructor, those of one answer joined by `or`, so a constructor added does not build
until each choice says what it is there. The size of the type decides nothing. The lint asks the
rule of the trees (F7); of the other types it is held by review until the lint reads them.

## 2. Data
- **D1. One type for each stage** (S, N, T, M, L: 03). A constructor is added to the type of the
  stage that makes it. A node "for a later pass" inside an earlier type is refused.
- **D2. Identity is a number.** After stage 3 a function, type, constructor, field, module or local is
  a `Sym` or a `Local`. A `String` in a node of N, T, M or L is a literal of the program, nothing else.
- **D3. A type is a `Type`.** No function takes or gives a type as text, except the printer for
  messages. There is one `Type`; a stage does not define its own.
- **D4. Records, not positions.** A type with more than three parts has named fields. No accessor is
  written as a pattern with `_ _ _ x _`. A function result with more than two parts is a record.
- **D5. A choice is a constructor.** No `Int` code, no `""`, no `-1`, no `0 - 2`, no empty list that
  means "absent" or "of kind k". `Maybe` for absent; a sum type for kinds.
- **D6. One table for each fact.** Operators, built-ins, runtime entries, element kinds, targets,
  instruction encodings: each is one list of rows with every column. A second list of the same keys
  anywhere is refused. A stage asks the row, never the name.
- **D7. A map by number for numbers, by text for text.** No `int to str` to make a key. No key built
  by joining two texts with a separator; a key of two parts is a pair or a nested map.
- **D8. The compiler writes no source.** No Ridgun program in a string literal. A helper written in
  Ridgun is a file of the runtime library, read as any other file. No LLVM or shell program built by
  joining literals inside a stage: IR is a value that one printer prints; a command is a record that
  the driver runs.

## 3. Stages and imports
  One file is carried, and it is data: the compiler is one file with nothing beside it, so the
  prelude it reads at each build lies in it. A file the compiler carries is made of its source by
  a script, stands alone in a module of one function whose head says GENERATED and by which
  script, and holds nothing else, as the objects of the runtime are carried. Its source stays the
  one home: a check of the gate makes the file again and compares, so the copy cannot drift.
  (2026-12-27, FINDINGS E1034. Not chosen: the bytes of the file in a section of the binary, which
  needs a word of the language that has no requirement.)
- **S1.** A folder imports `common/` and folders to its left (02). A cycle is refused; so is an
  import of a helper that another folder did not offer as its entry.
- **S2.** No stage calls `echo`, `sys exit`, `shell exec`, reads or writes a file, reads the clock or
  the environment. Only `driver/` does. (A stage that wants to stop returns `ice`.)
- **S3.** A stage is a pure function: the same input gives the same output, whatever was compiled
  before and whatever the order of declarations or imports is (ADR-0031 rule 6).
- **S4.** A stage does not undo, re-read or "see through" what an earlier stage made. If it must, the
  earlier stage's output type is wrong: change it.
- **S5.** A question about the whole program (call graph, components, reachability, the set of types)
  is computed once, by one function, and passed. No stage builds its own.
- **S6.** Generated data (runtime images, tables made by a script) lives in files that hold nothing
  else and name their generator in the first line.

## 4. General parts, reuse and files
- **F1. A problem is solved once.** When two places have the same problem, there is one function for
  it, and both call it. It is not copied, and no stage keeps its own version.
- **F2. General by what it is given.** The uses of a shared function differ in a type, in a function
  it is handed, or in data. Never in a flag or a mode that says which caller it serves. Its job can be
  said without the words of any of its users.
- **F3. Three levels; a call goes down only** (09 §1): parts that know nothing of Ridgun; the types of
  the language with their operations; the functions of a stage. A part lives on the lowest level that
  can hold it. A part of the first level names no stage, no target and no word of the language.
- **F4.** A file has one job, stated in its first comment. Generated data is never in a file with code.
- **F5.** A name says the thing. Not `finish x`, `x step`, `x cont`, `x more`, `x after`, `x 2`: a
  function that exists only to take a tuple apart shows a missing record upstream (D4).
- **F6.** A parameter that the body does not read is removed with its callers' arguments.
- **F7.** A tree is walked by its `kids`, `map kids` and `fold` (03 §9). A pass writes the cases it
  treats and ends with the walk. A second hand-written recursion over the same tree is refused.
- **F8.** A number that is not 0, 1 or 2 has a name, defined once beside the thing it measures.

## 5. Algorithms
- **A1. Name the algorithm.** Each pass says in its header which known method it is (04–07 give them)
  and what it costs in the size of its input. "A cascade of guards in the order that made the tests
  pass" is not a method.
- **A2. No scan inside a scan.** A lookup is by `Sym`, by number or by a map built once. A list is not
  searched inside a loop over the same kind of list.
- **A3. Build lists forwards.** Collect by putting in front and reverse once, or use a builder. An
  append at the end inside a loop (`acc :: [x]`) is refused.
- **A4. A fixed point has a lattice and a bound, and reads again only what a change reaches.** It
  is run over the components of the call graph (`common/graph`). In a component, after the fact
  of a function changes, the functions that read that fact are given again and no other; never
  the whole component at each round. One function does it for every fixed point over the
  functions of a program, `settle over` (09), and its header says why it ends and what it costs:
  a function is read once, and once more for each change of a fact it reads, so the whole is
  the edges of the graph times the height of the lattice. (The owner, 2026-12-30: FR-COMP-047
  point 11, commit 1f64d448. Until then this rule said "each component until nothing changes",
  and `settle over` gave every node of a component again at each round: on a ring of n
  functions where a fact moves one function a round, n times n.)
  **Every place that repeats, read in the code** (the executor, tree of 1.1.70.3, 2026-12-30;
  not run). Within the rule: `closure from` (each node once); `settle over` for what is taken,
  the flows and the marks (a row it reads grew); `settle all` for the locals of a body (a local
  it reads holds more; until that day every node of the body at each round); `open all` (its
  body changed, or one it names gained a slot or may be opened); the solving of stage 5 (an
  unknown it waits for was told). Against it, two, each a fault with its row and its shape of
  growth, and each with the form it is repaired by (the design session's):
  - *What stage 5 does when nothing else acts* (FINDINGS E1244; the flow of types, the defaults, the last
    settling) tries every constraint still held, each time: h held and freed one by one cost h
    times h. The form: a default and a flow are the telling of an unknown, as any other, and
    wake the constraints that wait for that unknown and no other. The list of who waits for
    what is the one the solving already keeps (05, *The solution*); no second one.
  - *The identities of stage 8* (FINDINGS E1245) read the whole body again at each round that made it shorter:
    a chain of k gains, each seen only after the one before, costs the body times k. The form:
    a list of the statements due, all of them at first; a statement rewritten puts due the
    statements that read what it gives and the one it reads from, and no other. So a
    statement is read once and once more for each change of what it reads.
    Who reads each place is not kept today (a round has what makes each place and the jumps
    to each label): it is made once for the function and kept true as statements are
    rewritten, by what rewrites them.
    M is a tree, and a statement due cannot be reached in it but from the root. So the step
    works on a table of the statements, each by its place or its label, with what follows it
    and its arms by the same numbers: made once from the tree, worked on until nothing is due,
    and the tree written once from it (the executor's form, 2026-12-30). The table is of the
    step alone, as the state of the solving is of stage 5: no other step sees it, and M has one
    form. Every identity works on the table and none is left on the tree. What a rule asks of
    the whole function (the jumps to a label, the reads of a list, whether a place is changed)
    is a count kept with the statement it is about, and a change of it puts that statement due.
    What is due is taken in the order of the places, so the same function gives the same code.
    Whatever changes a function while it is being settled is a rule on the same table, and puts
    due what it touched: an identity; the parting of a join (it puts due what reads the parts);
    the opening of a call (the statements of the body opened are due, and what reads its
    result). Today the parting asks the identities of the whole function again for each value
    made one inside another, and the opening for each function value applied one inside another
    (`body settled`, `function settled`; the executor's reading): the same fault one level up.
    One table serves a function from its first statement due until nothing is.
    In a function that goes on after a call of itself an opening also asks the room of a level
    (16 R23): that is taken once with the table, not again.
    What a choice tells of a value (its constructor, its truth) holds on a path and not in the
    whole function. Each arm has the facts of the path to it: those of the arm around it and
    its own, one map that shares the first. A fact learnt later (a choice whose value became
    another) goes down the arms under it, and puts due the statements there that read the
    value and no other; a join that one jump is left to reach takes the facts of that jump.
    The cost of a fact learnt later is the arms under it: said in the header, and a shape.
    Not chosen: the walk of the tree again, down the branches that hold something due (a
    sequence in M is as deep as it is long, so each visit costs what stands above it).
  Both repairs are of 1.1.70.3, with every other change that was pending (the owner's order of
  2026-12-31, as the executor relays it: all at one go). Until they are built both rows stay open:
  what they cost is time of the build and no wrong answer.
- **A5. A limit is derived, and reaching it is said.** A limit (20 parameters, 64 elements, 150
  statements, the memory of the machine) is computed from the thing it protects. Reaching it
  leaves the optimisation out: the general code is written, and `ridgunc steps` names the limit
  and what was left out. It never stops a build and it is never a silent change. **The build stops
  only for a fault of the program against the language** (the owner, 2026-12-30: FR-COMP-047
  point 9). A fault of the compiler itself is an internal error with its stage and place (02), a
  thing to repair and never a rule. (Until that day this rule let a limit be "a `Diag` that names
  it".) So a rule that has no general code to fall back on may have no limit.
  **No requirement refuses a right program for want of code: the compiler writes that code**
  (the owner, 2026-12-30: FR-COMP-047 point 9, commit f2b60e9b; "Pues que lo escriba y BIEN
  escrito"). The places where a build stopped that day for want of code, by the executor's
  reading of the tree of 1.1.70.3; each is code to write, with its row of FINDINGS, and none is
  written yet:
  - a reference of a native program further than its field reaches (`back/out/link`): the way
    through a register (E1232);
  - a `||` line that writes a tensor of values: it builds and gives what the lines in their
    order give; where the lines do not run at one time, `ridgunc steps` says so (FR-COMP-020
    point 11);
  - of a tensor of values: its diagonal, another order of its axes, its literal, and the
    product `@` over it; a group literal with an element that is no number written in the
    source; a graphics tensor of values;
  - `arch ::` past 64 lanes, or of a width or a processor not listed;
  - `arch ::` where the LLVM tools are absent: the portable definition of each operation is the
    code (FR-COMP-043 AC-3);
  - a built-in the target lacks (`net …` on wasm32): the program builds, and stops where it
    calls it, as every other built-in a target lacks does (FR-COMP-026 point 7).
  Each has its design before its code: the loops over tensors of values (06, *Elements of any
  kind*), the groups and the variants (06, *No size of a group and no element of it is
  refused*), the row chosen before stage 8 (07, *Targets*); the others only lose a check that
  stood before code that was there. Two of the list are no want of code and stay refused: a
  graphics tensor of values, which FR-COMP-018 point 2 refuses until the tensors of a graphics
  processor are built, and the product `@` over a tensor of values, since no value that is not
  a number has `*` or `+`. And a built-in a target lacks has one home, the runtime of that
  target, whose entry stops the run with the text FR-COMP-026 point 7 fixes; the table of
  targets says nothing of it.
  **One stop stays, and is a fault of the program**: a program that does not fit its target
  (data known at the build past what wasm32 addresses, 65 536 pages of 64 KiB). No code builds
  it. The build stops with a `Diag` that says what does not fit, its size and the target, and
  never writes a module the target does not load (the owner the same day, FR-COMP-026 point 2;
  E1233: today such a module is written and nobody says it). That bound is a datum of the row
  of the target. The wasm module declares no most of its own for its table nor its memory.
  A build option the tool does not do (`--so`, ADR-0016) stops no program and is none of these.
- **A6. A size is measured.** The size of code is the length of its encoded bytes. An offset is a
  label resolved by the assembler. Nobody types `+ 23`.
- **A7. Cost never changes meaning.** A guess about cost may choose between two forms of the same
  behaviour. It may never choose behaviour (today "heavy" chooses the thread of an agent).
- **A8. A bound rests on no last use.** What a walk gathers over the ways of the code (what the ways
  share, what they give, what they hold) is a set made once for each join, or a tree with the shape of
  the code that is read once at the end. It is not a list joined at each choice. A join of two lists
  costs the first of them, and costs nothing only where the first is at its last use: that is a fact
  of how the function happens to be written, and a name given to the list takes it away without a
  word. So the cost a header states (A1) holds whatever is still held. (Decided 2026-12-30 by the
  design session. FINDINGS E1208: `sole walk` of middle/opt/holders joined such lists at each of 4n
  nested choices; 1.1.69.0 joined at the last use of the first, 1.1.70.0 named it and joined while it
  was held, and stage 8 did 8 times the work for twice the numbers. Not chosen: a rule that such a
  list must stay unnamed, which keeps the bound in the hands of whoever edits the function next.)

## 6. Errors
- **E1.** One type, `Diag` (02), with a span that comes from the node. One list for each stage.
- **E2.** After an error, the node is an `Error` node and nothing that follows from it is reported.
- **E3.** A match that "cannot fail" ends with `ice stage span text`, never with a value.
- **E4.** A message is built from data when it is printed. No stage reads a message, tests its text,
  or cuts something out of it.
- **E5.** A message names what the user wrote and what was expected, in the words of the language. It
  does not cite an ADR, an FR or a finding.

## 7. Every stage ships with three tools
- **T1. A printer** of its output type, stable and complete: `ridgunc dump --stage N file`.
- **T2. A verifier** of the invariants of that type (03: "T holds no `TMeta`", "M defines each variable
  once", "L jumps only to an enclosing label"). The driver runs it after the stage in the test build.
- **T3. Golden tests**: source in, printed output of the stage out, kept as files. A fault found
  later becomes one more golden test at the stage that was wrong.
A change that adds a constructor adds its line to the printer, the verifier and the walk, or it does
not build: rule 4 makes the cover check of the language list them.

## 8. Protocols
### A fault is reported
1. Reproduce it with the smallest source.
2. Dump each stage (T1). Find the **first** stage whose output is wrong for its input.
3. Say which it is, first: an **implementation error** (the stage's rule is right and
   its code does not follow it) or a **missing concept** (the type cannot say what is needed).
4. Implementation error: repair the function so that it follows its rule; add the golden test.
   Missing concept: change the type (D1), then every match the cover check lists; add the golden test.
5. Never: a clause for the reported shape; a test of a name; a rewrite in a later stage that hides
   the fault; a comment that tells the story. Write the reason in the document of the rule.

### A feature is added
1. The requirement first (FR or ADR). 2. Where does the new fact live: which type, which table
(rule 1)? 3. Which stage makes it, which stages read it? 4. Printer, verifier, golden tests.
5. Then the code. A feature that needs a change in more than two stages has found a hole in the data:
stop and write it down before coding.

### Forbidden moves (each one is how the present code was made)
| Move | Do instead |
|---|---|
| "It is matched in 126 places, so put the fact in the name" (ADR-0046) | Change the type; the cover check lists the places |
| A clause `f (ECall "name" …)` | A column in the row of that built-in |
| `str starts with x "__…"` to know who made something | A constructor or a field set by who made it |
| A sentinel in a field (`-1`, `""`, `999`, `off >= 2^40`) | A sum type |
| `_ = default` at the end of a match | Name the constructors; `ice` for what cannot come |
| A peephole on what the earlier stage writes | Have the earlier stage write the better form |
| A second walk "because this pass needs a small variation" | A parameter of the one walk |
| Copying a function to change one line (plain/tail, row/column, x86/arm64) | One function with the difference as an argument |
| Keeping the old path "until the new one is proven" | An adapter with a removal step (08), one pipeline |
| A flag in the environment that changes what is built | An option of the driver, or nothing |
| `-- Up to 1.1.x this did …` | Delete; the commit message has it |

## 9. How the rules are checked
`aix code` does not read Ridgun, so the checks are the compiler's own.
- **By the language.** Rule 4 and D1: the cover check (ADR-0040, ADR-0044) refuses a match that
  misses a constructor, once catch-all clauses are gone.
- **By `ridgunc lint`** (a tool to write in `tools/`, over S and the import lines; run by the gate):
  S1 (imports against the line of folders, cycles by `common/graph`), S2 (calls of I/O built-ins
  outside `driver/`), F3 (imports between the levels), F5 (name patterns), F6
  (unread parameters), F7 (a function with clauses on three or more constructors of a tree that does
  not call its walk), A3 (`:: [x]` on an accumulator in a recursive call), D8 (string literals over
  200 characters outside tables).
- **By ratchets.** Until the old code is gone, these counts may only go down. The gate fails when one
  goes up. Baseline of 2026-12-13 (1.1.68.18), over the hand-written files of `src/main/ridgun/lib`
  and `ridgunc/`, lines under 1 500 characters:

| Count | Pattern (extended regular expression) | Baseline | Goal |
|---|---|---|---|
| Reserved names in texts | `"__[a-zA-Z]` | 145 | 0 |
| Text surgery | `str starts with\|str contains\|str slice\|str ends with\|str char at` | 830 | lexer, printers and `driver/` only |
| Literal tests of a text | `[=!]= "[A-Za-z_\|:]` | 279 | lexer and `driver/cli` only |
| Types as text | `parse type str\|rtype to str` | 175 | the printer of types only |
| Built-in by name at a call site | `call number "` | 134 | 0 |
| I/O inside stages (not comments, not `ridgunc/main`) | `\b(echo\|sys exit\|shell exec\|read file\|write file) ` | 96 | 0 |
| Number sentinels | `\(0 - [12]\)` | 93 | 0 |
| History comments | `Up to 1\.[0-9]` | 241 | 0 |
| Findings and tasks cited in code | `FINDINGS\|RG-[0-9]+\|TASK-[0-9]+` | 345 | 0 |

- **By growth.** A8, with A1 and A2: the cases of FR-COMP-047 point 12 run each stage at two sizes; a
  walk that copies what it gathers shows there as a square.
- **By review.** Rules 1, 6, 7, 8, F1, F2, A1, A7 need a reader. The reviewer asks four questions: Where does
  this fact live? Which stage is first wrong? Which rule of 04–07 does this function implement? What
  would a second caller of this rule call?

## 10. Done means
A change is done when: the requirement and the design say it; the type holds it; printer, verifier
and golden tests cover it; no ratchet went up; the compiler built by itself gives itself again (the
fixed point); the gate is green. Not before, and not "except".
