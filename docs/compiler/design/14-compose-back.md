---
id: DESIGN-COMP-14
title: The composition of stages 9, 10 and 11 — words, instructions and the file, worked out to the function
status: accepted
related: [ADR-0047, ADR-0032, ADR-0013, ADR-0015, FR-COMP-043, DESIGN-COMP-STONE, DESIGN-COMP-07, DESIGN-COMP-09]
read_when: Before writing any function of the layout, of a generator of code, of the assembler, of the linker or of a writer; before adding a target.
---
# 14 — Stages 9, 10 and 11 composed: layout, select and encode, write

This is `back/lir/compose.ridgun`, `back/gen/compose.ridgun` and `back/out/compose.ridgun` as a
document. Their joining is compiled: `form/stage9to11.ridgun` builds with `ridgunc check` (1.1.68).

## 1. The general rules the three stages rest on
> **Layout.** A piece of M becomes words by its kind alone: loads, stores and calls of entries. How a
> value lies in memory is asked of one description (`repr`); what an entry takes is asked of one table.

> **Select and encode.** There is one selector for every machine. A statement of L becomes
> instructions by asking the description of the target. A target is data and an encoder, never a copy
> of the generator.

> **Write.** A file is put together one of two ways, and a column of the target's row says which.
> By addresses: a program is one object (sections, symbols, relocations), an address is computed in
> one place, `link`, and a writer knows one file format and nothing else. By numbers (wasm): what
> the program adds is put into the sections of the runtime's module, and a number is given in one
> place, `places given`.

| What is wanted | Why the rule already covers it |
|---|---|
| A new machine | a row of `common/target` with its `TargetCode`; no function of these stages changes |
| A new file format put together by addresses | one writer; it reads an `Image` and imports no encoder |
| A machine with structured control (wasm) and one with jumps | a column of the row says whether `linear` of L is applied first |
| The frame of a function | found from which variables are live together; nobody counts slots |
| The size of a jump, the address of a symbol | the length of bytes; a label resolved by the assembler; a relocation applied by `link` |
| The runtime | an `Object` like the program's, handed to `link` beside it |

## 2. The types that pass inside the stages
```
type Words      = fns: [LFn], pool: Pool                -- what stage 9 gives
type TargetCode = put, take, call sym, call ptr, jump label, jump if, enter frame, leave frame,
                  tail to, word op, encode               -- 07: the description a target gives, as functions
type Asm        = bytes, labels, fixups, relocs          -- 07
type Code       = one function assembled: its bytes, its symbol, its relocations
type Image      = the sections laid out, every symbol with its address
```

## 3. The general parts they rest on
| Level | Part | Used here for |
|---|---|---|
| 1 | `each`, `flat`, `beside`, `fold`, `give` | every combiner |
| 2 | M with `fold body` and **`live after`** | words bottom-up; the slots. `own` of stage 8 reads the same `live after`: it is an operation of M, not a leaf of either stage |
| 2 | `common/repr` | every word of a value: tag, header, offset of a part |
| 2 | The table of runtime entries | every `CallRt`: its operands and their kinds |
| 2 | L with **`linear`** (structured control as labels and jumps) and its verifier | x86-64, ARM64 and LLVM read the linear form; wasm reads L as it is |
| 2 | `common/target`: the row of the target | every choice between machines and formats |
| 2 | `Asm` with `place`, `resolve` (file `asm`) | every pure generator |
| 2 | `Object` | what stage 10 gives, what the runtime is, what `link` takes |

## 4. The trees
No knot: the recursion over M is `fold body`; L is walked as a list by `each`.
```
to words                                 beside: (line: each: laid function → functions joined L (asked alone M) → each: frame shared L → read once L) · each function reached as a value: value entry L · pool of L
└─ laid function                         line: slots of → node words → again wrapped L
   └─ node words                         choose on the kind of piece of M
      ├─ Let:  rhs words, then the rest
      │  └─ rhs words                    choose on the kind of right-hand side
      │     ├─ make words L · part words L · prim words L · call words L · closure words L · count words L
      │     └─ loop words L              the nest planned as a value, then written; one way for every target
      ├─ Join: join block L
      ├─ Jump: jump words L
      ├─ Switch: switch words L
      └─ Ret, TailCall, Stop: return words L · tail words L · stop words L

machine code  (the pure generators)      line: each function: function code → code held L → object of L
└─ function code                         line: housed L → native items → items assembled L
   └─ native items                       line: frame held L → selected fn L
native text  (the dump of stage 10)      each function: housed L → native items → items shown L

ll modules  (the LLVM generator)         each part of program parts L: part written, handed on before the next is made; then start written
├─ part written                          line: ll module L → module written L
└─ start written                         line: ll module L → start held L → module written L

web bodies  (wasm)                       line: places given L → each function: wasm32.function code L → start function L

write file                               choose on the row, how the file is put together: by addresses: linked file · by numbers: web module
├─ linked file                           line: objects read → link → file bytes
│  ├─ link                               line: words added L → sections placed L → names placed L → image of L
│  └─ file bytes                         choose on the format of the row: elf file L · pe file L · macho file L
└─ web module                            line: additions held L → module bytes L
```
The three generators do not give one type, and the tree says so (2026-12-27, FINDINGS E1000; until
then it drew one `ll modules` module and wasm as a fourth format of `file bytes`). An encoder gives
an `Object`. LLVM gives texts, one for each part of the program, each written out before the next
is made, so one text is held at a time; the driver runs the tools between stage 10 and stage 11.
wasm gives bodies whose numbers are places in the module of the runtime: `runtime read`, a leaf of
`back/out`, is asked by the driver before stage 10, what it gives for stage 10 is a type of
`back/gen`, and `places given` is the first step of `web bodies`; it reads the statements of L
for the operands and never a body of wasm. No stage is called from inside another. The encoder
of `machine code` is a field of the target's row: nothing is chosen by the name of a processor.

## 5. The combiners, as compiled
```ridgun
fn :: to words MProgram Target => Words       -- an MFn is let go when its LFn is made (`spent each`)
      to words p        t      =  fns p -> spent each (f => laid function f t) -> functions joined (asked alone p)
                                         -> each (f => f -> frame shared -> read once)

fn :: laid function MFn Target => LFn
      laid function f   t      =  f -> slots of -> node words t -> again wrapped
-- `functions joined` is the one step of stage 9 over the program: it stands after every function is
-- laid and before any has a block of the frame or a load moved (07, an entry and the function that
-- knows what it asked). The second entry of a function reached as a value is made beside and is
-- not joined.

fn :: rhs words MRhs Int Target => [LStmt]
      rhs words (Make s)   v _ =  make words v s
      rhs words (Part k)   v _ =  part words v k
      rhs words (Prim op)  v _ =  prim words v op
      rhs words (CallOf s) v _ =  call words v s
      rhs words (Count e)  v _ =  count words v e
      rhs words (Loop l)   v t =  loop words l v (loops t)

```
The joins of stages 10 and 11 were drawn again on 2026-12-27 (the trees above). Their lines are
compiled in `form/stage9to11.ridgun` before the code of those stages is written (09, K12) and
stand here from then. The encoder is a field of the target's row, called like any function: the
target is a value.

## 6. The leaves and their contracts
| Leaf | Takes | Gives | Never |
|---|---|---|---|
| `make words`, `part words` | the variable, the symbol or the part | the allocation and one store for each part, or one load, at the offsets `repr` gives | writes an offset as a number |
| `prim words`, `call words`, `closure words`, `count words` | the variable, the operation or the entry | the word operation, or the `CallRt` its row names with the operands of that row | names a runtime symbol as a literal; passes a code that selects another operation (ADR-0032 rule 3) |
| `loop words` | a loop of M, the slots | a `Repeat` nest of scalar statements, planned as a value and then written | reads a column of the target: every target runs the nest. (Until 2026-12-27 this row and the tree named a second way, `loop wire`, a call of a loop interpreter of the runtime for a target that does not compile loops. No target is such, the runtime has no interpreter, and no function of that name is in the sources.) |
| `join block`, `jump words`, `switch words` | a piece of control with the words of its parts | `Block`, `Set` and `Leave`, nested `If` | makes a label from a counter: a label is its place |
| `return words`, `tail words`, `stop words` | the end of a body | `Return`; `TailTo`, or to itself `Set` of the parameters and `Again`; `Trap` | — |
| `with slots` | the words of a function, which variables are live together | the function with a slot for each variable, sharing where two are never live together; the size of the frame | counts by hand |
| `asked alone` (`middle/opt/callgraph`) | the program of M | the names of the functions that know something, that one call alone comes to, that call standing in an entry which does nothing else in the program | gives a root |
| `functions joined` (`back/lir/together`) | those names, the functions as laid | the functions in their order, each named one standing at the call that comes to it and not on its own | reads the form of a name; changes a function that calls none of them |
| `read once` | a function of L | each `Fixed` load in a `Repeat`, from a `Ptr` slot the `Repeat` does not set, before the `Repeat` (16, R14) | moves a load whose slot is set inside; asks the target |
| `pool of` | the functions | the texts and tables, each named by its number | — |
| `frame held` | a function, the encoder | its frame, with the registers of the encoder | reads a statement twice |
| `selected fn` | a function with its frame, the target | its instructions, by the `TargetCode`: for a `CallRt`, `put` each operand by the kinds of the entry's row, `call sym`, `take` | knows a target by name |
| `items assembled` | a function whose slots have homes, its instructions, the encoder | its bytes with the names left to `link`, and what its homes break beside what the assembler could not write | chooses an instruction |
| `items shown` | the same | the instructions as the dump prints them | — |
| `code held` | the functions as assembled, in order | the section of code with each function at its line | computes an address |
| `object of` | that section, the pool | the `Object` of the program: two sections, their names, their references | computes an address |
| `program parts` | the functions of L | them in parts, callees first, a group that calls itself whole | knows how many processors there are |
| `ll module` | the functions of one part in linear form | IR as a value: a slot is an `alloca`, a statement its instructions | writes text |
| `module written` | a module of IR | its text, the choices the start is to make, and what of it has no form | reads its own text back |
| `start held` | the module of the start, those choices | the module with them | — |
| `places given` | what the runtime offers, the program of L | the number of each function, of each slot of the table and of each datum | reads a body of wasm; writes a byte of code |
| `start function` | the places | the body that starts the program | — |
| `runtime read` (`back/out`; asked by the driver) | the bytes of the embedded runtime | its sections and what it offers; no value, with why, when it does not read or lacks an export | reads the program |
| `words added` | the objects | the section of the words that hold addresses, beside them | writes a byte of code |
| `sections placed` | the objects with that section, the target | each section at its address, in order by kind, aligned | — |
| `names placed` | the sections as placed | each name at its address; the names given twice or by nobody | guesses an address |
| `image of` | the sections and the names | the `Image` with each reference written by its `RelKind`; a size error for a value its field cannot hold | cuts a value |
| `elf file`, `pe file`, `macho file` | an image | the bytes of that one format | imports an encoder; knows another format |
| `additions held` | the bodies, the places, the runtime | what the program adds to each section; a size error when the table or the memory has no room | changes a section of the runtime |
| `module bytes` | the runtime with the additions | the bytes of the module | — |

## 7. What working this out changed
**In 07.** The pure generators and LLVM share `linear` of L: structure becomes labels once.
`live after` is one operation of M read by ownership and by the slots. The LLVM path is two pure
functions with the driver between them: IR as a value out, an `Object` read back in.
**Proved here:** a record that holds functions works as the description of a target, so "a target is
a row" is the code, not a figure of speech.

**Decided** (07): every target is completed the one way, ARM64 first; none is lost on the way and
none builds that may run wrong. The parts of an LLVM build are the components of the call graph, as
ADR-0015 says. The calling rule and what is said to LLVM are in `16-optimizations.md` (R1, R8, R9).
