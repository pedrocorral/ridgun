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

> **Write.** A file is put together one of two ways, by what its generator gave. By addresses: a program is one object (sections, symbols, relocations), an address is computed in
> one place, `link`, and a writer knows one file format and nothing else. By numbers (wasm): what
> the program adds is put into the sections of the runtime's module, and a number is given in one
> place, `places given`.

| What is wanted | Why the rule already covers it |
|---|---|
| A new machine | a row of `common/target`, its `TargetCode` and encoder, and one case of the choice of `machine code`; no other function of these stages changes |
| A new file format put together by addresses | one writer; it reads an `Image` and imports no encoder |
| A machine with structured control (wasm) and one with jumps | a column of the row says whether `linear` of L is applied first |
| The frame of a function | found from which variables are live together; nobody counts slots |
| The size of a jump, the address of a symbol | the length of bytes; a label resolved by the assembler; a relocation applied by `link` |
| The runtime | an `Object` like the program's, handed to `link` beside it |

## 2. The types that pass inside the stages
```
type Words      = fns: [LFn], pool: Pool                -- what stage 9 gives
type Laid       = laid_words: [LStmt], laid_next: Int   -- the words of a piece, and the first slot none of them took
type TargetCode = put, take, call sym, call ptr, jump label, jump if, enter frame, leave frame,
                  tail to, word op, encode, test left    -- 07: the description a target gives, as functions
type Asm        = bytes, labels, fixups, relocs          -- 07
type Code       = one function assembled: its bytes, its symbol, its relocations
type Image      = the sections laid out, every symbol with its address
-- what passes between stage 10, the driver and stage 11 (2026-12-27, E1000), each in the folder of the one that makes it:
type CodedFn     = a function in bytes: its symbol, the words of its marks before its code            -- back/gen/encoding
type PartWritten = a module of IR as text, and the choices the start is to make                      -- back/gen/llvm
type WebOffer    = what the runtime's module offers the code of a program: how many types and functions it has, its named functions, where its table, heap, record and stack are   -- back/gen/wasm32
type WebPlaces   = the number of each function, the operands of each, the data and where it begins   -- back/gen/wasm32
type WebCode     = the functions of the program, the start last, with their places                    -- back/gen/wasm32
type RuntimeRead = the sections of the runtime's module, what it offers, where its heap, start and run are   -- back/out/wasm
type ObjectGiven = ObjectMade Object | ObjectHeld Processor Bytes Whose    -- back/out/link
type Whose       = OfCompiler | OfTool String String                        -- the runtime, or a tool with its name and the file it wrote: how a fault of the object is told. A fact, not a function in a field
type LoadedAs    = the page, the head, the address and the name by which the system loads an executable   -- back/out/elf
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

**Files of types of `back/lir`:** `extents`; `laying`; `lir`; `renaming`; `tracing`.

**Files of types of `back/gen`:** `arm64`; `asm`; `frames`; `object`; `symbols`; `webcode`; `x86`.

**Shared inside `back/lir`:** `ctor facts`.

## 4. The trees
One knot: `node words`, over the pieces of M (a `Join` and a `Switch` hold bodies, so they come back
into it); L is walked as a list by `each`. `L` marks a leaf. Every arm gives `Laid`, the words of a
piece and the first slot none of them took: the slot goes from a piece to the next in the value
(`words then`, and `handed along` of 09 over the cases), and no join counts it. Until 2026-12-27
the tree drew `Join` and `Switch` as leaves and each function carried the slot by hand (E1006).
```
to words                                 line: lay env L, asked alone, value entries L → spent each function: laid function → functions joined L → spent each function: frame shared L → read once L → program words L
└─ laid function                         line: slots of L → first free L → node words → function laid L
   └─ node words ⟲                       choose on the kind of piece of M
      ├─ Let: bound words                then node words ⟲ the rest, from the slot it left (`words then`)
      │  └─ bound words                  line: slot aimed L → rhs words → row given L
      │     └─ rhs words                 choose on the kind of right-hand side
      │        ├─ Use: set to L
      │        ├─ Call: call words L
      │        ├─ Prim: operation words L
      │        ├─ Loop: loop words
      │        │  └─ loop words          line: nest planned L → nest written L → loop ended L
      │        ├─ Make, MakeList: value words L · list words L
      │        ├─ PartOf, SetPart: part read words L · written words L
      │        ├─ Closure: function words L
      │        ├─ TensorRead, TensorWrite: element read words L · element written words L
      │        ├─ RegionMade, TensorMade: region made words L · made words L
      │        ├─ AtWidth, OnLanes: width words L · lanes words L
      │        ├─ Inc, Dec: holder words L · let go words L
      │        ├─ Reuse, Unpack: reuse words L · unpack words L
      │        ├─ ItemTaken, BlockFor, ItemsEnd: item taken L · block found L · items ended L
      │        └─ Shape: shape words L
      ├─ Join: join words L              after node words ⟲ what stands before it, then node words ⟲ its code
      ├─ Jump: jump words L
      ├─ Switch: choice words
      │  └─ choice words                 line: choice begun L → each case, the slot handed along: way words → rest laid → choice closed L
      │     ├─ way words                 line: case tested L → node words ⟲ → way ended L
      │     └─ rest laid                 choose on whether M has a case for the rest: node words ⟲, or no way words L
      ├─ Ret: operand of L
      └─ TailCall, Stop: tail words L · stop words L

laid out                                 line: one for each code L (13) → to words, given ctor facts L · runtime entries L · main of L (13)
values ir                                line: ctor facts L → values text L
laid faults                              each function: (each of laid parts L: verify l L → l faults L) · (elements astray L → l faults L), joined by flat
laid text                                line: each function: homed, with no register offered → words text L
names linked                             line: pool keyed → each function: l named L by link renamed L → pool linked L
link faults                              line: pool keyed → functions met L · pool met L
pool keyed                               line: module keys L → pool numbers L
housed  (asked by stage 10, first for each function)   line: written for L → choose on the generator, whether a tool reads its code again: as it is · words settled L → homed
└─ homed                                 line: moves joined L → slots housed L → turns broken L → faults first L → calls saved L

machine code  (the pure generators)      choose on the processor: coded program, with its encoder
└─ coded program                         line: each function: function code → code held L → program object L
   └─ function code                      line: housed → faults of homes · native items → items assembled L
      ├─ faults of homes                 line: encoder files L → housing faults L
      └─ native items                    line: frame held L → selected fn L
native text  (the dump of stage 10)      each function: housed → native items → items shown L

ll modules  (the LLVM generator)         each part of program parts L: part written, handed on before the next is made; then the start, the part of no function with start held L
└─ part written                          line: each function: function housed → ll module L → module written L
   └─ function housed                    line: loops taken → each piece: housed
      └─ loops taken                     choose on loops stay L: the function alone · loops apart L

web bodies  (wasm)                       line: places given L → spent each function: housed → web function L → start function L

linked file  (a file put together by addresses)   line: objects read → objects reached L, from the name executable loading L says → image linked, as it says → file as elf
├─ objects read                          each object given: given read → gather
│  └─ given read                         choose on how it is given: made, as it is · held in bytes: parsed elf object L, told as whose it is
├─ image linked                          line: words added L → sections placed L → names placed L → image of L
└─ file as elf                           line: file around L → image bytes L → around put L

web module  (a file put together by numbers)      line: additions held L → module bytes L
```
A loop is written one way for every target: until 2026-12-27 the tree named a second way,
`loop wire`, a call of a loop interpreter no runtime has.
The three generators do not give one type, and the tree says so (2026-12-27, FINDINGS E1000; until
then it drew one `ll modules` module and wasm as a fourth format of `file bytes`). An encoder gives
an `Object`. LLVM gives texts, one for each part of the program, each written out before the next
is made, so one text is held at a time; the driver runs the tools between stage 10 and stage 11.
wasm gives bodies whose numbers are places in the module of the runtime: `runtime read`, a leaf of
`back/out`, is asked by the driver before stage 10, what it gives for stage 10 is a type of
`back/gen`, and `places given` is the first step of `web bodies`; it reads the statements of L
for the operands and never a body of wasm. No stage is called from inside another.
`machine code` is the one place of these stages that chooses on the processor, and the compiler
holds it to every case: an encoder has the type of its own instructions (`X86Ins`, `A64Ins`), so
two of them are not two rows of one table, and a table asked with a key may lack a row. Nothing
below it names a processor. (Until 2026-12-27 this text said the encoder is a field of the
target's row; a row of `common/target` holds what has one type for every target.) Every generator
asks `housed` first for each function, with the registers it offers: an encoder those of its
processor; LLVM and wasm none, and then every slot is a word of the frame. `housed` is a join of
`back/lir`: until 2026-12-27 it stood in a file of leaves and called the passes of two other
files from there. Whether the words of a function are settled first is asked of the generator
by a fact of its own, whether a tool reads its code again (`opt` does for LLVM), and not through
the registers it offers, which stood in for it; which of the two wasm32 is, a count decides. The program's object
by an encoder is an `Object` already and is handed on; what is read from bytes is the runtime's
and the parts `llc` wrote; each comes with whose it is, so a fault of the runtime's is ours and
one of an object `llc` wrote is the tool's. Stage 11 has two entries and no function over them:
the generator that ran has already decided what there is to write (an `Object` or the files of
`llc`, by addresses; bodies of wasm, by numbers), so a column of the row for it would say one
fact twice, and one entry for both would take a union only to tell it apart again. (`write file`
is also a built-in of the language.) There is one format with a writer, so `linked file` ends in
`file as elf` and chooses nothing. `file as elf` is a join of three leaves (2026-12-28): what
lies around the image is worked out first, the image is written once into the block of the
file, and the header and the tables are written into that same block. Why: as one leaf it made
the image and then copied it whole into the file, so the bytes of a program were held twice.
Not chosen: one leaf that is handed the block to write into, which wires and computes at once
(law 6). When Windows or macOS has its writer (07), the line ends in a
choice on the format of the row among them (`file as pe`, `file as macho`). A function is not
named `link`, `object of` or `elf file`: those begin with the name of a module (ADR-0028).

**What a verifier gives** (2026-12-27, FINDINGS E1018). L holds no `Span`, as M holds none (13):
`verify l` and `turns broken` give texts that name the function and the place by its number, and
`l faults` makes of each an internal error at the declaration of the function.

## 5. The combiners, as compiled
The joins of the three stages were drawn again on 2026-12-27 (the trees above; E1006, E1000).
Their code has one home, the `compose.ridgun` of each stage (09: the wiring of a built stage is
not kept a second time in `form/`, whose file is the proof of 2026-12-13 and is older than these
trees). The trees and the code are held together by the names, compared in the gate.

## 6. The leaves and their contracts
| Leaf | Takes | Gives | Never |
|---|---|---|---|
| `set to` | a slot or none, a value of L | the `Set`; nothing where nobody reads it | — |
| `call words` | what is called, its operands | a call of a function, of an entry of the runtime, or of the code of a value | reads the form of a name |
| `operation words` | an operation of M that is no call | its words, by its row | writes a loop |
| `value words` | a constructor or a tuple, its parts | the block, a store for each part; an entry of the pool where it has none | writes an offset as a number |
| `list words` | the items | the list with its length, each item at its place | — |
| `part read words` | a value, the shape and the number of a part | the load of it; for the values of a loop, the slot it lies in | asks at run time where a part is |
| `written words` | a value, a field, the new part | the store, and the old part let go | checks an index |
| `function words` | a function, what it takes from around it | the block of the pool when it takes nothing, else a block of its code and what it takes | — |
| `element read words` | a tensor or a list, the places | the check of each place and the load, or the entry where the build does not know the kind | reads past a size |
| `element written words` | a tensor, the places, a value | the same with the store; a value the kind cannot hold stops the run | cuts a value |
| `region made words` | a tensor, how each axis is given | the region, by its entry of the runtime | copies an element |
| `made words` | a kind, how it is filled, the sizes | the tensor | — |
| `width words` | an `Int`, a kind | it at the width of that kind | — |
| `lanes words` | an operation on lanes, its operands | the row read, written or worked at once, in the slot of its lanes | leaves a place unchecked that the type does not hold |
| `holder words` | a value, one holder more or one less | the change of its count, or of each value of a loop | frees |
| `let go words` | a value, or the block one gave up, which may be none | the holder let go, or the block freed | — |
| `reuse words` | the block given up, what is made | the value written in that block, or in a new one when there is none | lets go a part |
| `unpack words` | a value, which of its parts are taken | the parts, and its block when it had one holder, none when it had more | loops at run time |
| `item taken` | a list, a place, whether the list had one holder | the item with a holder of its own | — |
| `block found` | a list, whether it had one holder, a size | the block the values made go into: the list's own, or a new one | — |
| `items ended` | a list, whether it was taken, how the range ends | the list or its holder let go | — |
| `shape words` | a tensor, what is asked of its sizes | the size, the count, or the check that stops the run | reads an element |
| `value entries` | the program of M | the second entry of each function reached as a value | — |
| `frame shared` | a function of L | one block of its frame for every call that hands words to the runtime | — |
| `words then` | words laid, what lays the next | the two, the second from the slot the first left | — |
| `ctor facts` | the rows of the program | what each constructor is as a block | — |
| `runtime entries` (`back/runtime/entries`) | the rows, the signatures | how each entry of the runtime is called | — |
| `entry use` | those entries, a number | how that one is called; none for a number that is no entry | — |
| `tail words` | what is called last, its operands | `TailTo`; to itself, `Set` of the parameters it changes and `Again` | sets a parameter before what reads it |
| `stop words` | a text | the stop with it, aside from the way that mostly runs | — |
| `laid parts` | a function of L | it, and the functions a generator makes of it by taking its loops apart | — |
| `verify l` | a function of L, how entries are called | what it breaks, a text each | repairs |
| `elements astray` (`back/lir/verifying`) | a function of L as layout gives it | a text for each element of a tensor read or written at an address that comes from the data of no tensor | is asked of a part of `laid parts`: a loop taken out is handed its addresses as words, and there the question has no answer |
| `l faults` | those texts, the function | each an internal error at the place of its declaration | — |
| `words text` | a program of L, the names | its text, an entry a line | — |
| `module keys` | the rows | the key of each module | — |
| `pool numbers`, `pool linked` | the pool | the link number of each entry; the pool under those numbers | — |
| `link renamed`, `l named` | a name of L; a function | the name by its link number; the function with each name given so | — |
| `functions met`, `pool met` | the declarations; the pool | an internal error for each two whose link numbers meet | takes one of the two |
| `values text` | those facts | the file of values the runtime reads | — |
| `jump words` | a jump, the slots | `Set` of what it carries and `Leave` | makes a label from a counter: a label is its place |
| `lay env` | the program, what each constructor is, the table of the runtime's entries | what every function is laid with | lays a word |
| `slots of` | a function of M | a slot for each parameter and variable, a label for each join, in the order of the body | gives a slot to a word that has no variable |
| `first free` | those slots, the function | the first slot none of them is | — |
| `function laid` | the slots, the function, the words of its body | the function of L, with which slots are counted and which hold lanes | lays a piece of the body |
| `slot aimed` | the slots, the place of a `Let` | its slot; none where nobody reads the value | — |
| `row given` | the slots, the place of a `Let`, its words | the words, and after them the address of its data where the tensor is read by rows | changes the words |
| `nest planned` | the slots, the first free slot, a loop of M | the nest as a value: the slots of its axes, steps and outputs, the order of its axes | writes a statement |
| `nest written` | that nest, the loop | its statements | chooses an order |
| `loop ended` | the nest, the loop, the slot of its value, those statements | them with the value after them, and the next free slot | — |
| `join words` | the slots, the label, what stands before the join and its code, laid | the two, the first in the `Block` its jumps leave | makes a label |
| `choice begun` | the slots, the value chosen on, the cases | how the cases tell the value, with the read of a header they share | tests a case |
| `case tested` | that, one case | the words of its test | lays its body |
| `way ended` | a case tested, its body laid | the case whole, and the next free slot | — |
| `choice closed` | the choice, its ways, the words of the rest | each way an `If` inside the one before | lays a body |
| `no way words` | the next free slot | a trap: M says the cases cover every value | — |
| `program words` | the functions, the entries of those reached as values, the function the program starts at when it has one, as its symbol | the program of L with its pool, the start by its name in L | changes a function |
| `functions joined` (`back/lir/together`) | those names, the functions as laid | the functions in their order, each named one standing at the call that comes to it and not on its own | reads the form of a name; changes a function that calls none of them |
| `read once` | a function of L | each `Fixed` load in a `Repeat`, from a `Ptr` slot the `Repeat` does not set, before the `Repeat` (16, R14) | moves a load whose slot is set inside; asks the target |
| `parsed elf object` (`back/out/relocatable`) | the bytes of a relocatable file | its `Object`; no value, with why, when it does not read | computes an address |
| `frame held` | a function, the encoder | its frame, with the registers of the encoder | reads a statement twice |
| `selected fn` | a function with its frame, the target | its instructions, by the `TargetCode`: for a `CallRt`, `put` each operand by the kinds of the entry's row, `call sym`, `take` | knows a target by name |
| `items assembled` | the encoder, a function whose slots have homes, what its homes break as a list of texts, its instructions | its bytes with the names left to `link`, and what its homes break beside what the assembler could not write | chooses an instruction |
| `items shown` | the same | the instructions as the dump prints them | — |
| `code held` | the functions as assembled, in order | the section of code with each function at its line | computes an address |
| `program object` | that section, the pool | the `Object` of the program: two sections, their names, their references | computes an address |
| `whole told` (`back/gen/llvm`) | the entries, the target, the program of L | what every module of the program is written against: how lanes cross each function, the variants of each, what each symbol is declared as | writes a function |
| `web function` (`back/gen/wasm32`) | the names of the module, the entries, a function whose slots have homes | its body with its type; no value, with why, when it has none | chooses a place |
| `whose fault` (`back/out/link`) | whose an object is, a fault of it | the fault told: an internal one of the runtime, or one of the tool | reads the bytes |
| `program parts` | the functions of L | them in parts, callees first, a group that calls itself whole; numbers the parts from 1, the start is 0 | knows how many processors there are |
| `written for` (`back/lir/expansion`) | a generator, a function | the function as that generator reads it: its lanes as it holds them, the operations on whole numbers of a width as words where it has none | gives a slot a home |
| `words settled` (`back/lir/settled`) | a function | it with each word worked out where the build knows it, and what no reader is left for gone | asks who reads the code |
| `moves joined` | the entries, the registers offered, a function | the slot a move sets and the one it reads made one, where that may be, and the move gone | gives a slot a home |
| `slots housed` | the entries, the registers offered, a function | three things: the function as it was, the number each slot got, and it by those numbers | saves a register across a call; checks its own numbers |
| `turns broken` (`back/lir/sharing`) | a function, a number for each slot | each place where two slots of one number are alive at once, as a text | repairs one |
| `faults first` (`back/lir/sharing`) | texts, a function | the function with those said before all it does, so the build stops there; as it was when there are none | finds a fault |
| `calls saved` | the entries, the registers offered, a function in its homes | what lies in a register a call does not keep saved before that call and put back after it, when it is alive across it | moves a slot; reads `Fault` |
| `loops stay` (`back/gen/llvm`) | the module as a whole, a function of L | whether it is written as one function: it is for a variant, a version, a target with no versions, and a function with no loop over the elements of tensors; else each loop that can run as a function of its own is taken out (FR-COMP-031 point 8) | takes a loop out. (It stands before `housed`: the homes number the slots again, so with the loops taken after them the text of stage 10 would change.) |
| `loops apart` (`back/lir/hoisting`) | a function of L | it, and the functions made of its loops that can run as functions of their own; a loop that returns, or leaves a block around it, keeps its function | gives a slot a home |
| `housing faults` (`back/lir/occupied`) | the entries, the files of registers offered, a function whose slots have homes | what its homes break, a text each: a slot with no home, a register the target does not offer, a slot read from a register that does not hold it | repairs; reads a span |
| `encoder files` (`back/gen/encoding`) | an encoder | the files of registers it gives slots | — |
| `ll module` | the functions of one part in linear form | IR as a value: a slot is an `alloca`, a statement its instructions | writes text |
| `module written` | a module of IR | its text, the choices the start is to make, and what of it has no form | reads its own text back |
| `start held` | the module of the start, those choices | the module with them | — |
| `places given` | what the runtime offers, the program of L | the number of each function, of each slot of the table and of each datum | reads a body of wasm; writes a byte of code |
| `start function` | the places | the body that starts the program | — |
| `runtime read` (`back/out/wasm`) | the bytes of the embedded runtime, when the driver asks it before stage 10 | its sections and what it offers; no value, with why, when it does not read or lacks an export | reads the program |
| `objects reached` (`back/out/reaching`) | the name the program starts at, the objects | the objects with the sections reached from that name by the addresses in them, in their order; each name and each address of a section that stays said by its new place (07, stage 11) | asks whose an object is; writes an address; keeps a section for its kind |
| `words added` | the objects | the section of the words that hold addresses, beside them | writes a byte of code |
| `sections placed` | the objects with that section, the target | each section at its address, in order by kind, aligned | — |
| `names placed` | the sections as placed | each name at its address; the names given twice or by nobody | guesses an address |
| `image of` | the sections and the names | the `Image` with each reference written by its `RelKind`; a size error for a value its field cannot hold | cuts a value |
| `executable loading` (`back/out/elf`) | the processor | the page, the head, the address and the name an executable is loaded by | reads an image |
| `file around` (`back/out/elf`) | the processor (the number of the machine, the page), an image | the header, the tables and where each part of the file lies | writes a byte; imports an encoder; knows another format |
| `image bytes` (`back/out/link`) | an image, the size of the file | the image in one block of that size, each section at its place | writes anything around the sections |
| `around put` (`back/out/elf`) | what `file around` gave, the one block of the image | that block with the header and the tables written in: the bytes of the file | moves a section; copies the block |
| `additions held` | the bodies, the places, the runtime | what the program adds to each section; a size error when the table or the memory has no room | changes a section of the runtime |
| `module bytes` | the runtime with the additions | the bytes of the module | — |

**Operations of types that a join asks** (2026-12-27). Each had a row here while its file held leaves too; the file is one of types now (09 §9), so its contract is its header in the code. What each takes and gives, as the row said it:
- `operand of` (back/lir/laying): takes an atom of M; gives a slot, a word written in the code, or the address of an entry of the pool.
- `pool data` (back/gen/symbols): takes the program of L; gives the data of its pool, each entry its words and its bytes.
- `x64 encoder` (back/gen/x86): takes nothing; gives the `NativeCode` of that processor.
- `a64 encoder` (back/gen/arm64): takes nothing; gives the `NativeCode` of that processor.

## 7. What working this out changed
**In 07.** The pure generators and LLVM share `linear` of L: structure becomes labels once.
`live after` is one operation of M read by ownership and by the slots. The LLVM path is two pure
functions with the driver between them: IR as a value out, an `Object` read back in.
**Proved here:** a record that holds functions works as the description of a target, so "a target is
a row" is the code, not a figure of speech.

**Decided** (07): every target is completed the one way, ARM64 first; none is lost on the way and
none builds that may run wrong. The parts of an LLVM build are the components of the call graph, as
ADR-0015 says. The calling rule and what is said to LLVM are in `16-optimizations.md` (R1, R8, R9).
