---
id: DESIGN-COMP-02
title: The compiler is a line of stages, each with its own data
status: accepted
related: [ADR-0047, ADR-0045, ADR-0036, ADR-0015]
read_when: Before adding a file, an import, a pass or a field to the compiler; to know where a job belongs.
---
# 02 — Architecture: a line of stages

## The one idea
The compiler is a line of stages. A stage is a function from one data type to the next. Each data type
says everything the next stage needs, and holds nothing of a stage after it. All the quality of the
code follows from these types: when they are right, the passes are short and have no special cases;
when a fact has no place in them, somebody writes it into a name or a text and every later pass pays.

```
text ─1─▶ tokens ─2─▶ S ─3─▶ files+symbols ─4─▶ N ─5─▶ T ─6─▶ (T, facts) ─7─▶ M ─8─▶ M' ─9─▶ L ─10─▶ code ─11─▶ file
      lex      parse   declare            read      infer   check          lower   opt    layout   select    write
```

| # | Stage | Reads | Gives | Folder | Method (see) |
|---|---|---|---|---|---|
| 1 | lex, layout | the bytes of one file | tokens with spans, blocks marked | `front/read` | longest match; a stack of columns (04) |
| 2 | parse | tokens | **S**, the surface tree: declarations, and bodies as spines | `front/read` | recursive descent on brackets and blocks; no names known (04) |
| 3 | declare | the S of every file | the graph of files, the **symbols**, the scopes, signatures as types | `front/meaning` | worklist over imports; one table of symbols; closure of `export` (04) |
| 4 | read names | S + scopes | **N**, the core tree: every word is a symbol or a local, no sugar | `front/meaning` | ordered choice with a memo over a trie of templates (04) |
| 5 | infer | N + symbols | **T**, the typed core: a type on every node, overloads chosen, conversions written | `front/check` | unification, expected type going down, constraints that wait (05) |
| 6 | check | T | diagnostics and **facts** (marks by symbol) | `front/check` | usefulness of patterns; fixed points over the call graph (05) |
| 7 | lower | T + facts | **M**, functions in normal form with join points | `middle/lower` | decision trees for matches; closures by type (06) |
| 8 | optimise | M | M: counts and moves written, loops fused, calls inlined, dead code gone | `middle/opt` | ownership by liveness; one pass each (06) |
| 9 | layout | M | **L**, machine words, offsets, runtime calls by symbol, structured control | `back/lir` | one description of every value (`repr`) (07) |
| 10 | select | L | an object: sections, symbols, relocations (or LLVM IR) | `back/gen` | one table of selection for each target; one assembler (07) |
| 11 | write | object | ELF, Mach-O, PE, wasm | `back/out` | one model of an object, three writers (07) |

`S`, `N`, `T`, `M`, `L` are five types, declared in the folder that produces them. There is no file
that holds "the tree of the compiler" for every stage.

## What each type may hold
| Type | Holds | Never holds |
|---|---|---|
| tokens | kind, span, the text of a name or literal | a place written as line and column; a token made by a later stage |
| **S** | what is written, in its order: words, operators, groups, blocks, comments | a resolved name, a type, anything the compiler made |
| symbols | one row for each declaration and each built-in: kind, words, module, signature (types), attributes, span | a text that encodes a role (`f_idembody`), a second row for the same thing |
| **N** | calls of symbols, locals by number, lambdas, matches, lets, forms of the language | a spine, a word, a group, a pipe, a text that names something |
| **T** | N with a solved type on every node, the overload chosen, conversions as nodes | an unknown type, a set of candidates, an error node that was not reported |
| facts | marks by symbol or by node: acts, mutable, crosses, cost | anything keyed by the text of a name |
| **M** | variables defined once, atoms as operands, `switch`, join points, loops as nodes; after stage 8 the count operations | a pattern, a lambda, a nested expression, a name of the language |
| **L** | words, loads and stores at offsets, calls by symbol, blocks and loops | a type of the language, a constructor, a built-in by its name |

A node of a later stage inside an earlier type is forbidden, and so is the reverse. This one rule
removes `bare e`, `expr without places`, "the pass must see through `EAt`", "leave `__x__` alone",
and every fault of the kind "pass P did not know node Q".

## Who may import whom
A folder imports only `common/` and folders to its left in this line. The check is automatic:
`ridgunc lint` reads the import lines and refuses a cycle or an import to the right (01 §9).

```
common ◀ front/read ◀ front/meaning ◀ front/check ◀ middle/lower ◀ middle/opt ◀ back/lir ◀ back/runtime ◀ back/gen ◀ back/out ◀ driver
                 ▲                                                                                              
               tools  (formatter, structure, values: import common and front/read only, plus front/meaning for `values`)
```

| Folder | Files (one job each) | The one thing it offers |
|---|---|---|
| `common/` | `id` (file, symbol, local, node numbers), `span`, `diag`, `map` (by text, by number), `graph` (components), `target`, `builtins` (the registry, data only), `repr` (how a value lies in memory) | small types and tables; no pass |
| `front/read/` | `token`, `lexer`, `layout`, `surface` (S), `parser`, `print` (S to text) | `read file : Text => S, [Diag]` |
| `front/meaning/` | `files` (graph), `symbols`, `scope`, `declare`, `template` (trie), `reader`, `core` (N and its builders) | `read program : Path => Program N, [Diag]` |
| `front/check/` | `type`, `unify`, `infer`, `typed` (T), `cover`, `marks`, `safety`, `strictness` | `check program : Program N => Program T, Facts, [Diag]` |
| `middle/lower/` | `mir` (M), `match`, `closure`, `lower`, `verify`, `print` | `lower program : Program T, Facts => M` |
| `middle/opt/` | `inline`, `simplify`, `specialise`, `loops` (fusion), `reach`, `own` (counts): 16 | `optimise : M => M` |
| `back/lir/` | `lir` (L), `layout`, `verify`, `print` | `to words : M, Target => L` |
| `back/gen/` | `asm` (labels, fixups), `x86_64/`, `arm64/`, `wasm/`, `llvm/` (each: `select`, `encode`) | `generate : L, Target => Object` |
| `back/out/` | `object`, `elf`, `macho`, `pe`, `wasm module` | `write : Object, Target => Bytes` |
| `back/runtime/` | generated files only; `entries` (the table of runtime symbols). It imports `common` alone and is read by `back/gen` and `back/out`, so it stands before `back/gen` in the line (FINDINGS E61) | data |
| `driver/` | `pipeline`, `cache`, `jobs`, `cli`, `report` | the commands of `ridgunc` |
| `tools/` | `format`, `structure`, `values` | each a command |

Rules of the folders:
- A folder offers one entry function and the types of its result. What else it holds is private.
  A caller never reaches a helper of another stage.
- The type a stage gives is declared in its folder. A later stage imports it. No stage imports a
  later one to "ask" something: what it needs comes in its input.
- A file has one job. Generated data is never in a file with code.

## The driver owns everything that is not translation
A stage does no input or output: no `echo`, no `sys exit`, no `shell exec`, no file read or write, no
clock. It gives its result and a list of diagnostics. The driver:

1. runs the stages in order, each with a time (`--timings`) and, on request, its dump (`ridgunc dump
   --stage N`), which is the printer of that stage's type;
2. gathers the diagnostics, sorts them by file, by place, then by the words of the diagnostic
   itself (what holds it, its text, its code, the texts of its notes), prints them once, and
   decides the exit code. The third key is a fact of the saying: two at one place are printed in
   the same order whatever order the stages made them in, so rewriting a join never changes what
   a build prints (law 4; FINDINGS E1008, 2026-12-27). Not chosen: to keep the order of the
   calls and write it down, which would make the order of calls in a stage part of the output;
3. after a stage that gave errors runs the remaining *checking* stages (to say more errors in one
   build) and none of the stages after 6;
4. owns the cache and the parallel build (ADR-0015): after stage 8 it cuts M by the components of the
   call graph into chunks, keys each chunk by the hash of its printed M and of the signatures it calls,
   and runs stages 9 and 10 for the chunks that are not in the cache, on several workers;
5. owns the command lines of the outside tools (`llc`, `ld`): one record for each tool, built in one place.

A library (`--lib`) stops after stage 6 and writes the bundle; `--so` and a program differ only in the
roots given to `reach`. There is one pipeline (FINDINGS E7).

## The build tool (`stable`) is held to the same laws
`stable` is delivered with the compiler, and who reads one reads the other. Decided on 2026-12-25
by the design session, by the owner's rule of 2026-12-22 (a fault a master of the craft finds is
work of 1.2.0); the outside audit found it as one file of 2 000 lines that did every job
(AUD-MID-08).
- It asks the compiler and never reads a source as text: what a project declares by `ridgunc
  values` (ADR-0038), which operations have a test by `ridgunc operations` (FINDINGS E810), which
  files a project has by the modules the compiler finds, to any depth.
- One module for each job it has (the command line, the project's values, the dependencies, a new
  project, the tasks, the tests, the interactive loop), each a function from values to values;
  `main` joins them and does nothing else (law 6). The text of a new project is data of its module.
- No module of `stable` imports a stage of the compiler: it runs `ridgunc`.

## Diagnostics
`Diag = { severity, code, span, holder, text, notes: [(span, text)] }`. One type for every stage.
The severity of an error holds its kind (`Error kind`: syntax, visibility, type and the others of
ADR-0035), and `holder` is what holds the error as the program writes it (`function 'f'`,
`type 'T'`; empty for none). ADR-0035 prints `type error at FILE:LINE:COLUMN in function 'f':
text`; the kind and the holder are facts of the diagnostic, not words of its text (FINDINGS E58).
- An error of the program is a `Diag`. A state the compiler should never reach is an internal error:
  `ice stage span text`, which stops the build and names the stage and the place. Nothing else.
- Two faults are neither, and neither asks for a report (2026-12-27). The program asks more than
  its target has (an address that does not fit the bits of its field; more table or memory than
  wasm32 allows): an error of the program, of the kind `size`, with no place and no holder (the
  link knows a symbol by the code of its name; the names are two stages back, and a table of them
  is not handed to the link for one message). And a tool outside the compiler gave what cannot be taken, was
  not found or failed (an object `llc` wrote that does not read): the severity `Tool name`, as
  `Internal` names the stage; the tool is a fact of the diagnostic, not a word of its text. A
  file that cannot be written is not a tool's fault: a work file of the build is told as the
  output the user named is told, by one function. The
  runtime of every target is embedded in the compiler, so a runtime that does not read is an
  internal error.
- No fallback value. Not `0` for an unknown slot, not `""` for an unknown type, not unit for an unknown
  callee, not x86-64 for an unknown target (FINDINGS A1, A4, E8, E20 were all this).
- A node that could not be read or typed is an `Error` node of its tree. It has every type and reports
  nothing more: one error at its cause, never a second one that follows from it (FINDINGS E1).
- The place of a diagnostic is the span of the node it is about. Every node of S, N and T has a span;
  a place is never found again by searching tokens or text. Line and column are computed from the
  span when the diagnostic is printed, by the table of line starts of the file.
- A diagnostic costs what the node it is about costs, not what the program holds. What it needs
  of the whole program (the words names are made of, the modules a section does not see) is a
  table made once with the program, never a walk made for the error. And a list a diagnostic
  writes for a person (the names that could be meant, the words a name goes on with) is the first
  of them in their order, up to one number that all diagnostics share and that stands in one
  place, then "and N more" with the count, which the table holds. So n errors of a program of m
  names cost n, and the text is the same for the same input. A program with no such error makes
  none of those tables: they are made at the first error that asks them. An error whose text
  waits for them is not a `Diag` yet, and `Diag` has no field for it: it is a value of a type of
  its own (its place and what the stage knew there). What the reader says is one list, in the
  order found, each item a `Diag` or an error that waits; one function makes a `Diag` of each
  that waits, where it stands, when the tables can be made. What stage 4 gives says `Diag`s
  only, so none is left by its type and not by a check. A value with what was said of it is one
  type for whatever is said, joined by one family of functions (09), not a second type with a
  second family beside `Out`. Decided by the design session on
  2026-12-25 (FINDINGS E850): an error of a name not found walked every name and every
  declaration of the program, and wrote every word that could follow, so a function called by an
  old name in many places cost its errors times the names. Not chosen: the walk kept for each
  name not found (n different names still cost n times m); the whole list written (the text
  itself is n times m, and nobody reads the thousandth name).

## Identity
Everything that is named is known by a number after stage 3 (03-data): files, symbols, locals, types
of the program. Text is used at three edges only: the input of the lexer, the text of a diagnostic,
and the names written into the output file. Between the edges no pass compares, cuts, joins or
searches a text to learn what something is.

## What stays as decided
The language and its rules do not change with this design: ADR-0020, 0021, 0024, 0025, 0028, 0031,
0036 (the graph of files), 0039, 0040, 0041, 0044 and every FR say *what* is read, typed and built.
This design says *with which data and which algorithm*. The decisions about representation (ADR-0009,
0018, 0029, 0032, 0033, 0034, 0035, 0042, 0043, 0046) keep their rule; each becomes a consequence of the
five types, and the steps they left open ("the forms with colons follow in later steps", "126 places
match `FnDef`") close with the types. ADR-0045 (folders by phase) is the layout above, with `driver/`
and `back/lir/` added and the import rule made strict.
