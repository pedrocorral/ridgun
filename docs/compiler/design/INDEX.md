# docs/compiler/design/ — the design of the compiler

What is wrong in the sources today, the design that replaces it, the rules for whoever writes it, and
the order of work. Decided by ADR-0047 (accepted by the owner on 2026-12-13). The requirements (FR, ADR) say *what* the
compiler does; these files say *with which data and which algorithm*.

**Read `STONE.md` first, always.** It has the aim and the seven laws; every other file here is under
it. Then `02` and `03` before writing a stage, and the one file of 04–07 for that stage. Agents load
all of this with the skill `core-compiler-stone`.

| File | What it holds | Read when |
|---|---|---|
| `STONE.md` | The aim (right, clear, general, small, fast, in that order); where the design lives (what is general, what is reused, how the parts are joined); the seven laws with the signs that one is broken; the way of work; the judge's seven questions | Always first, before any work on the compiler |
| `00-audit.md` | The verdict on the sources at 1.1.68.18: the numbers, the twelve root causes with their evidence, the distance from accepted decisions, what is good and stays, defects seen in passing | To know why the code is as it is; to judge whether a fix is local or of the root |
| `00-audit-phases.md` | The findings by phase, each with its file and line and its root cause | Before working on one file of the present sources |
| `00-audit-outside-2026-12-21.md` | The review of the outside audit in `docs/auditory/gemini/`: ten claims checked against the code (eight hold, one in part, one is what the requirement asks), where each went (the developer session, FR-VM-005, FR-COMP-049, `05`, `17`), what was not checked | Before acting on a finding of that audit |
| `01-rules.md` | The laws spelled out as rules, with no limit of size: data, stages, functions, algorithms, errors; the three tools of every stage; the protocol for a fault and for a feature; the forbidden moves; how each rule is checked; the ratchets with their baseline | Before every change and every review |
| `02-architecture.md` | The line of eleven stages, what each type may hold, who may import whom, the folders and files, the driver, diagnostics, identity | Before adding a file, an import, a pass or a field |
| `03-data.md` | The types: identities, symbols, `Type`, and the five trees S, N, T, M, L; one walk for each tree | Before adding a constructor, a field, a table or a map |
| `04-front.md` | Algorithms of stages 1–4: lexer, layout by column, parser to S, graph of files, symbols and scopes, the reading of names against a trie of templates, the builders that remove sugar | Working on reading, modules or names |
| `05-check.md` | Algorithms of stages 5–6: inference by unification in two directions with constraints that wait, the typed tree; cover of patterns, marks by fixed point over the call graph, safety of parallel lines and sends | Working on types or checks |
| `06-middle.md` | Algorithms of stages 7–8: normal form, decision trees, function values, agents; the one ownership pass; inlining; loops as values; reachability | Working on lowering, memory, fusion |
| `07-back.md` | Algorithms of stages 9–11: the description of values, the runtime table, layout to L, one selection table, one assembler, LLVM IR as data, the object and its writers, targets | Working on a back end or a file format |
| `08-migration.md` | The order of work: principles, the comparison run, steps 0–6 with what is written, deleted and adapted in each, and the open points with their decisions | Planning or starting a step |
| `09-composition.md` | How the compiler is assembled: the three levels, the table of general parts and who uses each, how a part is made general, combiners and leaves, the shapes of joining, bound or general with nothing between, the composition file, the checks K1–K11 (accepted) | Before designing, writing or reviewing any function of the compiler |
| `10-compose-names.md` | Stage 4 composed to the function: the one rule, the tree, the combiners, the contract of each leaf; the model for the other stages (accepted) | Writing the reader of names; composing another stage |
| `11-compose-types.md` | Stage 5 composed: stating what must hold apart from solving it; unknowns known by their place; the five constraints; the order of the end of a function (accepted) | Writing the inference |
| `12-compose-checks.md` | Stage 6 composed: the facts of the whole program once, then every check beside the others (accepted) | Writing or adding a check |
| `13-compose-middle.md` | Stages 7 and 8 composed: where a value goes is handed to its node; the decision tree as a value; the passes of M in a line (accepted) | Writing the lowering or a pass on M |
| `14-compose-back.md` | Stages 9, 10 and 11 composed: words by kind, one selector for every machine, one object, one link (accepted) | Writing the back end; adding a target |
| `15-compose-front.md` | Stages 1, 2 and 3 composed: the lexer's loop, the off-side fold, the grammar as rules over a cursor, the table of symbols and the tiers (accepted) | Writing the lexer, the layout, the parser or the declarations |
| `form/` | The joining of every stage in Ridgun over empty leaves, one file for each of the documents 10 to 15, and `compose.ridgun`, the general parts of joining. Each builds with `ridgunc check` | Before writing the real `compose.ridgun` of a stage: start from its file here |
| `16-optimizations.md` | The catalog of optimizations and FR-COMP-011 as general rules: tail calls, modes, parts taken, tensors written through, `simplify`, `specialise`, the calling rule; where each `OPT` lives. FR-COMP-047 points 14 to 16: the entry and the round of a function that calls itself, one owner known at build time, parallel pieces offered, what a round pays (accepted). Since 2026-12-20, by the design session: a round on tensors as a loop and its copy for each form of region (R16), a copy for each element kind (R17), versions for each set of instructions and several rows a turn (R18), a counted round that asks its checks once (R19) | Writing a pass of stage 8, the ownership pass, the LLVM generator or the parallel part of the runtime |
| `17-after-1-2-0.md` | The versions (1.2.0 this design, 1.3.0 the GPU on tensors, 1.4.0 later); the ten limits of this design and where each is said; five techniques known in the field that it does not have, with who has them, what each gives and its cost; the order recommended; the options for a real number held with no block of the heap (section 8; decided: in a register, in 1.2.0). Nothing in it is built or approved for building | Planning after 1.2.0; before saying the design has no limit |

No point is open: the decisions are in `08-migration.md` and at the end of each of `10` to `15`.

`09` to `16` were accepted on 2026-12-13 on the designer's word, by the owner's order. What is shown is
that the joining of every stage builds (`form/`). The body of each leaf is shown by its tests when it
is written; a fault found then is repaired here, as a general rule.
