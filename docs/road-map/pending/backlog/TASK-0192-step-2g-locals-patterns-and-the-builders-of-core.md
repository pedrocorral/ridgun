---
id: TASK-0192
title: Step 2g: locals, patterns and the builders of core
status: pending             # pending | going-on | blocked | completed
created: 2026-12-14
completed:
requirements: [FR-COMP-014, FR-COMP-047]
tests: []                   # TS-* to automate
security: []                # VUL-* to address
context_files: [docs/compiler/design/STONE.md, docs/compiler/design/03-data.md, docs/compiler/design/04-front.md, docs/compiler/design/10-compose-names.md, docs/compiler/design/form/stage4.ridgun]
scope: [src/main/ridgun/lib/front/meaning/locals.ridgun, src/main/ridgun/lib/front/meaning/core.ridgun, src/main/ridgun/lib/front/meaning/reader.ridgun]
parent: TASK-0172
owner:                      # the seat that holds it (agent-001 ...), signed by aix task start
claimed:
claimed_by:                 # tool user@host behind the seat at that moment (stays after the seat is released)
policy:                     # a cycle for this task only (hotfix, release, ...); empty = the project's (aix policy)
---
# TASK-0192 — Step 2g: locals, patterns and the builders of core

## Goal (one sentence)
Stage 4, locals and patterns, and the builders of core (04): one scope of locals for the clause, the patterns of the row left of `=` against the template of the symbol, and every sugar of the table of 04 made into nodes of N; the lambda is not lifted.
## Plan
- [x] Locals of a clause (`Binding`, `env with locals`); `head items`; `word pattern`, `literal pattern`, the patterns of S by kind (`read pattern`): text, list, tuple, cons, constructor by the readings of the scope (1.1.68.81); `number locals` (10 §6) is owed
- [x] A name bound twice in one pattern is a `Diag` (1.1.68.81); each binding form of the builders pushes its locals for the part it covers (owed with the builders)
- [x] A name written with dots (FINDINGS E115, ASSUMPTIONS A97; 1.1.68.82)
- [x] Seq binding `(s)` and its mask (E114), with the builders (1.1.68.94)
- [ ] The builders for each row of the table of 04: clauses, guards, alternatives, pipes, lets, `-> ()`, `||` lines and lambdas (1.1.68.83); `with`, `with timeout` and `with region` (1.1.68.93); masks (1.1.68.94); texts (FINDINGS E130, asked of the owner) and tensors owed
- [ ] The width `e as T` (FINDINGS E110), once the design gives its node of N; the tensor index `t_(i)`, `a_ij` (E108)
- [ ] The verifier of N passes on every function read
- [ ] `ridgunc dump --stage 4`: the dump of N (front/meaning/dump) of a file, in the dump family of step 1f (moved from TASK-0186)
- [ ] Tests of each leaf and builder with hand-made inputs, on both targets
## Progress log (append-only, newest last)
- 2026-12-14: created by splitting TASK-0172 (08 step 2) into tasks of a day.
- 2026-12-15 (1.1.68.81): `read clause` (compose.ridgun): the items of a clause's row that the template of its symbol reads (`template items`, without the head of a variant of `arch`, A96), in the holes of that template as stage 3d signs it (`head items`), read as patterns that bind their words (`read patterns`), then the body with those locals. A name of one capital letter alone binds (A95). The parser no longer takes an index after a mark (E113). The context check over the suites and the compiler: 999 files, 0 internal errors, 2 931 said (3 587 when the clauses were read with the template of 3b): 1 357 tensor indexes (E108), the locals of lets and lambdas and the forms of the builders, 619 module words (E105), 13 dotted names (E115), 8 seq bindings (E114).
- 2026-12-15 (1.1.68.82): a word with dots is a path (`path of`): module words, then a name, or a type and its constructor (`constructors of type`, of every tier); expressions and patterns read it by one rule. The context check: 2 879 said, 0 internal; one dotted name left, the case written to fail.
- 2026-12-15 (1.1.68.83): the builders of core in compose.ridgun: blocks (`Let`, `LetMut`, `Set`, `FieldSet`, `Then`), guards and alternatives (`Match`), `||` lines (`Par`, a tuple when no line names its value), lambdas and options as a function (`Lambda`); a value piped into a function value is its first operand (A98); a name bound twice in one block said (A99, `Locals` keeps the places of the block and those bound with `mut`). Lint F7 on `word of item` fixed (E116). Context: 999 sources read, no internal error; what is said is owed to tensor forms (E108), `with`, `as` and module words (E105).
- 2026-12-15 (1.1.68.84): the owner's review of ASSUMPTIONS: A88 undone (FINDINGS E118). The golden examples of FR-COMP-014 point 1 and ADR-0031 rules 3 and 4 read as their text says, by data of the trie: the form of a template with its words first, a name in a hole with its operands, the chain of names left to right where the call of a hole is not whole, a call whose last operands are not written, a name in parentheses.
- 2026-12-15 (1.1.68.93): the builders of `r with f = v` (`NUpdate`, fields by the readings of the scope) and of a quota (`NScope` for each setting, the first written the outermost; the kinds by one list of words in core). The surface read `with region 64_KB, timeout 500_ms do` as a tuple: its settings are now rows told apart by `,` (FINDINGS E129).
- 2026-12-15 (1.1.68.94): a mask takes the value of the part before it, in a run and after a pipe: a match of a tuple with a local for each place kept; `(s)` where only holes are left of the template binds every parameter as one sequence (FINDINGS E114 closed). The builder of a text waits for the owner: the registry has no text built-ins and their names are a rule of the language (FINDINGS E130).
- 2026-12-15 (1.1.68.95): the verifier and the dump of N read the rows of 3b (FINDINGS E131); `Symbols` deleted.
- 2026-12-15 (1.1.68.96): `read program`: the `NFn` of every row of a function, its parameters at the places of the types of its signature, its clauses the arms of one match (`function of clauses`), its locals and nodes numbered (`number locals`); the verifier finds no fault in the functions of test reader compose e23.
- 2026-12-15 (1.1.68.97): `ridgunc dump --stage 4` (driver/dumps, `functions dump`): N of every function, with the faults of the verifier. The context of run-reader reads the compiler and every program of the suites to stage 4 (`read program`) and gives each function to the verifier: 6 352 functions of the compiler, no fault, no internal error but the forms left to the builders (text, index, `as`).
- 2026-12-16 (1.1.68.98): the tensor subscripts (FINDINGS E108 closed, ASSUMPTIONS A100, the design session's answer): `SSub` in S, `NRead`/`NWrite` with `NAxis` in N (slice, element and write replaced); a subscript of letters is a name or a subscript by the scope; places written by a tuple. E132 (ranges, a letter alone in a place) and E133 (shape patterns, capital locals) asked.
- 2026-12-16 (1.1.68.99): ranges and letters in the places of a subscript (FINDINGS E132 closed, ASSUMPTIONS A101): the mark `..`, `i=a..b`, a lone letter read after the locals.
- 2026-12-16 (1.1.68.100): the class of a word in one home (`word class` of the lexer); a local of one capital letter read by its uses (FINDINGS E133 (2), ASSUMPTIONS A102); E134 answered (A103).
- 2026-12-16 (1.1.68.101): shape forms (FINDINGS E133 (1), E134, E135 closed, ASSUMPTIONS A103): `SShape` in S with each size at its place, `SWrittenType` in a body, the head read by 3d (`tensor head`), `PTensor` and `TensorZeros Sym Type` in N; a signature row keeps the names of its variables. Then (ASSUMPTIONS A104; FINDINGS E136, E137, E138 closed): a size is one atom of an expression (`SSizes`, `SDim` gone), `Tensor[T^k]` read, `0` in a made tensor the size zero, one diagnostic for `Name[` with no type; the trie of types made once per program in stage 4 (its cost grew with the program per function); `types as texts` renamed `as texts` (ADR-0028 rule 2).
- 2026-12-16 (1.1.68.102): the tensor literal through the trie (FINDINGS E139 closed, ASSUMPTIONS A106): the constructor `Tensor _` in the registry, `made call` for every call of stage 4, `TensorLiteral Sym [Int]`; the growth rule at n, 2n and 4n under 2.4 (FINDINGS E140 closed, ASSUMPTIONS A105, tests/runtime/growth.sh). Under that rule the reader's probes showed two copies of a run per item, O(n²) (FINDINGS E141 closed): a run grown is its own accumulator; the rest of a run is walked, never copied. The form of a type is a field of its row (`TypeForm`), never its spelling (FINDINGS E142 closed).
- 2026-12-16 (1.1.68.103): the kind of a setting of a quota is data of S, read by the parser from the table of the kinds of a scope (FINDINGS E144 closed).
- 2026-12-16 (1.1.68.104): a range of an axis is a node of S read by the parser (`SRange`, the role `MRange`); stage 4 only translates it (FINDINGS E145 closed).
- 2026-12-16 (1.1.68.105): a text with code is built by stage 4 from two rows of the registry that no name reaches (FINDINGS E130 closed, ASSUMPTIONS A108).
## Files changed (keep current)
- src/main/ridgun/lib/front/meaning/reader.ridgun, compose.ridgun, declare.ridgun, scope.ridgun; common/builtins.ridgun; front/read/parser.ridgun; src/test/ridgun/test reader compose.ridgun (e18)
## Verification performed (command → result, newest last)
-
## Exact next actions
1. Read the context files; then the first item of the plan.
## Decisions / open questions
- The design (docs/compiler/design) is the owner's: it is read and followed, never edited. Where it seems wrong, the case goes to FINDINGS.
- The measure of growth is the rule of tests/runtime/growth.sh (ASSUMPTIONS A35).
## Definition of done checklist
- [ ] Closed when: every function of the suites and of the compiler is an `NFn` the verifier accepts.
- [ ] Every new or moved function has its test at its stage (values in, values out)
- [ ] The compiler built by itself builds itself to the same bytes (fixed point)
- [ ] No ratchet of 01 §9 went up; the lines of the ratchets lowered where a count fell
- [ ] Installed (bin/ridgunc), committed (+0.0.0.1), docs/compiler/*.md say what is true
- [ ] Nothing of docs/compiler/design edited
