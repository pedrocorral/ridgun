---
id: DESIGN-COMP-07
title: The back end — machine words, one selection table, one assembler, one object, three writers
status: accepted
related: [ADR-0047, ADR-0032, ADR-0013, ADR-0015, ADR-0033, FR-COMP-004, FR-COMP-015, FR-COMP-026, FR-COMP-043]
read_when: Before writing or changing how values lie in memory, how an instruction is chosen or encoded, how the runtime is called, how LLVM IR is made, or how an executable file is written.
---
# 07 — Stages 9 to 11: layout, select, write

## The description of values (`common/repr`)
One file says how every value of the language lies in memory: which values are a word and how (the
bits of an Int, the two Bools, unit), the header of a block (count, tag, size), the offset of part
`k`, how a union member is told, the layouts of a text, a list, a tensor of each element kind, a
closure. It is data and small functions (`tag word of`, `offset of part`, `is word`).
Stage 9 is its only reader in the compiler. The runtime's IR reads the same numbers from a file
generated from it, so the two cannot differ. No back end and no other stage writes one of these
numbers (today they are in `elf64.ridgun`, again as literals in `llvm.ridgun`, and again in the
ARM64 stubs with another layout).

**One table of the kinds of number** (decided 2026-12-29 by the design session with the owner's yes; not built yet; FINDINGS E1077). `repr` holds one
table with a row for each kind of number: its word, its bytes, whether it has a sign, whether it
is whole or real, whether a group of the processor has lanes of it, whether an element of a
tensor keeps it. `common/builtins`, `front/check/givens` and `repr` itself read that table. In
1.1.69.0 these facts stand in eight lists; the lists go, and none is kept worked out from the
table.

**A numeric tensor has one form, whatever its elements** (the design session, 2026-12-22, FINDINGS
E624). A tensor is a block that holds the address of its data and then the size of each of its
axes, a word each; the number of its axes is the size of that block. The data is a counted block
of its own: the elements side by side, each as wide as its kind, and nothing else. Several
tensors may hold one data block. A tensor given where a type writes other axes over the same
elements (FR-COMP-034 point 13: one axis given as rows) is a new tensor with those axes on the
same data, made once where the value is given, with no element copied; after the check a value
has the shape its type writes, and every read and write of it follows from that.
- A size is one load from the tensor, the same for every kind. No read tests which form a tensor
  has, because there is one.
- A write that the program writes (`a_i = e`, `t_(i) = v`) goes to the data, and every holder
  of that data sees it: the caller that gave the tensor, and a tensor of other axes on the same
  data (FR-COMP-031 point 16). No copy is made for it and nothing is asked.
- A write in place that the build chooses (a block used again for a new value, 16 R13) must not
  be seen by anyone. It asks two things: the tensor has one holder, and its data has one holder.
  The second is one load more; it is made once, before the loop (16, R14). Where either has
  two, new data is made. (Corrected on 2026-12-22: this text said that every write to data
  with two holders copies it first, against FR-COMP-031 point 16.)
- The blocks that two reads or writes are said to be apart of (`Reach`, 03 §8) are data blocks.
- Why not the form before: the kinds of 1, 2 and 4 bytes held their axes in front of their
  elements, and the other kinds held them in a vector of their own. That is two forms for one
  thing (law 4), a test at the reads, and data that could not be seen with two shapes without a
  copy that the requirement forbids. Why the sizes lie in the tensor and not in a vector of their
  own: one block less for each tensor and one load less for each size.

**The constructor says which of its parts are reals** (2026-12-22, with 03 section 7; written
again the same day). Which parts of a constructor value or of a record are reals is a fact of
the constructor, the same for every value of it, so it has one home: the constant data of the
constructor, which every block of it already points to (where the text of its name is). That
data holds the name and, for each part in the order the program declares them, whether it is a
real. The parts of a block lie in that declared order; the header of a block does not change,
and no block grows.
Every function of the runtime that walks the parts of a block whose type it does not know
(letting a value go, the copy, the comparison, the order of two values, the text of a value,
the hand-over to another thread) reads that data: a part that is a real is taken as a number,
compared and written as a real and never followed. A constructor with no real says so in one
word, and its blocks are walked as today.
Not chosen: the reals after the other parts with their count in the header (the first text
here). It writes on every block a fact of the constructor, takes bits of the header and so
puts two new limits on programs, and loses the declared order, which the text and the order of
a value need: a second table would then undo the first.
A function says, in the same way, for each of its parameters and for its result whether it is
a real: constant data of the function, which a function value reaches with one load; no block
of a function value grows for it. It is read only by a call that does not know the type of the
function it calls (03 section 7), and by nothing else.
**A `Char` is a word** (the design session, 2026-12-22, by the owner's rule of that day on
defects, 17 section 1; FINDINGS E631). A character is its number in a word with a mark of its
own, which no `Int`, `Bool`, unit or address has. So it says by itself what it is: it is never
counted, it lies as it is in a list, a tuple, a place of any type and a tensor, and it needs no
crossing and no copy of a function. Two characters are compared as two words. A text of one is
made of it only where a text is asked: where it is written out, and where it is joined to a
text. `common/repr` holds the mark.
Before, a character was a text of one: a counted block, with a holder taken and let go at each
read and the entry of the texts called at each comparison, about 187 instructions to read one
from a tensor and compare it (measured on 2026-12-22), where a few do. No block was made for
it, so it cost time and not memory.
In L a real is a word. The rows of the selection table for the arithmetic of reals are the ones
a `Loop` over reals already uses: there is one set of them, inside a loop and outside. Which
register holds a real is the choice of the generator.

## The runtime interface (`back/runtime/entries`)
One table, one row for each entry of the runtime:
`name | operands: [Kind] | result: Maybe Kind | may wait | may allocate | fresh`, with `Kind = Word | Ptr |
F64 | SlotAddr`. It is generated from the runtime's sources by the script that builds the runtime,
and the build fails when an entry the compiler names is not exported.
- **One entry does one operation** (ADR-0032 rule 3). No argument is a code that selects another
  operation: no `-1…-5` into `match_adt`, no `-10-k` into `adt_field`, no `1000+k` into `hadamard`.
- Every back end and the LLVM generator read this table. Nobody writes a runtime symbol as a literal.
- **A row says what its entry does with the holder of each operand**: `OperandHolder = NoHolder |
  HolderLeft | HolderShared | HolderTaken | HolderStored`. A number of the machine is no value and
  has none; the entry leaves the holder to who calls; it leaves it and makes one more for what it
  keeps or gives (after the call the value may have two); it takes it, and lets the value go or
  gives it back; it takes it and keeps the value where no value shows it (a function value handed
  to a thread, a text in a queue). The last two are apart since 2026-12-29 (FINDINGS E1091): as
  one word, the script that reads the bodies of the runtime could not refuse an entry that hides an
  operand it only says it takes. That script compares every row with what the entry does (16, R13);
  on 1.1.68.194 ten rows differed, all writes of a value into a tensor or a region that said
  `HolderLeft` where the entry makes a holder, and a program printed a wrong result by it.

## Stage 9 — layout (`back/lir/layout`)
**In:** `[MFn]`, the target. **Out:** `[LFn]` (03 §8), a pool of constants. One fold over M.
| M | L |
|---|---|
| a variable | a `Slot`. Slots are given after the fold from the live ranges (two variables whose ranges do not meet may share one), so the frame size is computed, never counted |
| `Make s atoms` | `CallRt alloc`, then one `Store` for each part at `offset of part` |
| `Part k v` | a load at `offset of part k` |
| `Switch v cases` on a tag / Int / Bool | a load of the tag word, then nested `If`, or a `Block` for each case |
| `Join l ps first rest` | `Block l { rest }` followed by `first`; a `Jump l atoms` inside `rest` is `Set` of the parameter slots and `Leave l` |
| `Prim op` | the word operation, or the entry its row names |
| `Call`, `Closure`, `Apply` | `CallFn`, `CallRt closure new`, `CallRt apply` |
| `TailCall` | `TailTo`; to itself: `Set` the parameters and `Again` of the function's `Repeat` |
| `Inc`, `Dec`, `Reuse` | `CallRt` of their entries, or the two-word inline form when `repr` says the count is at a fixed offset |
| `Loop` | a `Repeat` nest with scalar statements, for every target (the runtime has no loop interpreter, and no target asks for one) |
| a text or a table | an entry of the constant pool, named by a number; its address is a symbol |
**An entry and the function that knows what it asked are one function of L** (`functions
joined`, 14) when the entry's call is the only place of the program that names that function,
and the entry does nothing else: it knows nothing, names one function once, and applies no
value. (A last call of the function to itself is its round and is no place that names it.) Stage 8 splits
a function in two to hold a fact: what an entry asks is a `Known` of the function it then calls
(16, R19 and R21), and a `Known` is a field of a function of M. In M they must stay two: the
function called holds a round, and a `Join` of M is not recursive (06). In L a round is a
`Repeat`, so the two can be laid as one, and two functions, two frames, two names and a call
stand where one of each does.
- At the call: the slots of the parameters are set, then the statements of the function called
  stand in a `Block`; its slots and labels go after those of the entry; a `Return v` sets the
  slot of the result and leaves the block. A last call of another function becomes a call and
  leaves the block; where the entry's call is itself its last act, the statements stand as they
  are, and a last call stays one (16, R1).
- What it reads: the `Known` of the two (none for the entry, some for the function called) and
  how many times the program names the function called. No name is read, so every entry stage
  8 makes goes by the one rule.
- No chain: an entry knows nothing itself, so a function takes in only what its own call asks,
  and none grows by a row of others. The entry's frame lives while the function called runs,
  so one frame takes the place of two, and the stack is never deeper than it was. That rests on
  the entry doing nothing else: were it to call another function or a value beside, its frame
  would hold the slots of the joined function under that call too, and a recursion through that
  call would go deeper. So an entry of 16 R19 that can also call the code with no bound names
  two functions and is not joined: right, and said here.
- It is no second way of opening calls. `inline` of stage 8 opens a call where a body can stand
  in a body, and decides it by what the call fixes; this step joins only what stage 8 itself
  split, and decides nothing.
- The verifier of L reads the joined function as any other.
Decided on 2026-12-26 by the design session, on the executor's proposal. R21 gave the compiler
2 112 entries, 333 136 bytes of code and a name each; in 2 099 pairs the entry called nothing
else of the program and nobody else called its function, and the compiler was 11.6 % larger
than the one before where the gate allows a tenth (the executor's measure). Not chosen: opening
the entry at each of its calls (5 940 calls for 2 112 entries); leaving it to LLVM (the pure
generator and wasm32 would keep both functions); a `Join` of M that is recursive (it changes
what every pass of M reads, for a fact of layout).
The step after it, and the last of layout, is `read once`: a `Fixed` load inside a `Repeat`, from a slot of kind `Ptr`
that the `Repeat` does not set, stands before the `Repeat` (16, R14). It is the same for every
target.
The places of a loop are laid by the same rule (16, R14): the address of a place is computed at
the level of the deepest index it uses and stepped from there, the index of the last axis is added
with no multiply, and a read stands at that level where no output of the loop can be its block.
Stepped means: the place of a level is set before its loop and moved by its step at the end of
each turn. Until 2026-12-28 the code multiplied the index by the step on every turn, and a row of
`||map` did two additions more than a row of `map` around the same inner loop (FINDINGS E1085).
The LLVM generator makes the address of the data once where its slot is set, and writes each
element as a step from it.
The verifier of L: every `Leave`/`Again` names an enclosing label; every slot is set before it is
read on every path; every `CallRt` has the operands of its row; the `rest` of a `SetOr` sets its
slot on every path.
And, asked of each function as layout gives it, before its loops are taken out (`elements astray`,
since 2026-12-29, FINDINGS E1098): every element of a tensor read or written, and every write of
lanes, is at an address that comes, by copies and sums, from a word read as the data of a tensor.
A load says so of the word it reads (`DataOfTensor`, one more form of what a load holds, beside
`Fixed`); its one source is the address of the data in the layout. The verifier reads the same
answer that decides which loops are taken out, so the two cannot differ. Why: L could not tell
the data of a tensor from the words of a text, which has its length at the same place; the
comparison of a text with a written one, laid in place, read its words as elements, and its
rounds were taken out as loops over a tensor, each in three versions (the peak of a small program
went 8 KB over its bound). That comparison now asks in place only the length and the last word,
read with a plain load at an address in bytes; what is left of a text of more than one word is
asked of the one function that compares two texts (`texts differ` in the layout). A round that
every program needs once is not written at each comparison: one program had 22 of them.
Its limits, said so that they are not silent: it follows a slot over the whole function and not
path by path; a read of lanes is not asked; and a word read by a shifted index that a later step
turns into an element read is made after the loops are taken out, so it is not seen.

### The cache of instructions and the size of a statement
Two facts of the row of a target that stage 8 reads (16 R27, rule 2) and no other stage does, as
they stand in the tree of 1.1.70.3 (2026-12-31):

| Target | Cache of instructions, bytes | A statement of M, bytes |
|---|---|---|
| `x86_64-linux` | 32 768 | 13 |
| `x86_64-elf` | 32 768 | 20 |
| `arm64-linux` | 16 384, prudent | 20, taken from the encoder of x86-64 |
| `wasm32` | 16 384, prudent | 16 |

A cache nobody can know (wasm32 runs on any processor) or that nobody has read has the prudent
number: half of the smallest known. The size of a statement is a mean over the compiler itself, so
it is measured again when a back end changes what it writes. Neither changes what a program gives:
they decide only which joins are written for each way.

### A reference further than its field: the program is written again with far references
(Decided 2026-12-31 by the design session on FINDINGS E1232, by reasoning; built nowhere.) A
reference of a native program (a call, a jump to another function, an address of data) is a
distance of 32 bits from the instruction. Past 2 GB it does not reach, and the build stopped.
- The target row in hand of stages 10 and 11 has one more fact, the **reach**: `Near` or `Far`.
  Every build begins with `Near`. When the link finds one distance that does not fit, it says so
  as a value and not as a fault, and stages 10 and 11 run once more over the same L with `Far`.
- With `Far` every reference between functions, or to data, is its whole address, of 64 bits, in
  a register, and the use goes through that register. The register is asked of the allocator as
  that of any operand, so none is kept apart for it. An address is known to the link alone, and a
  field of 64 bits holds any, so the second run always ends. Jumps inside a function stay near.
- The LLVM way has the same fact: its large code model where the row says `Far`.
- The runtime is made before any program, with near references, and there is one of it. In a program
  past the reach it stands in one piece: its code and its constants, then its data, its zeros
  among it, and the words addresses are read from, with nothing of the program between. A distance is wrong only when
  something of unknown size stands between its two ends, so those of the runtime reach in a program
  of any size. Its one reference to the program, the function it starts, is a whole address always.
  A program within the reach is laid by kind, as before. (The executor's, 2026-12-31, taken by the
  design session. Not chosen: a second runtime with far references, which every compiler would
  carry for the few programs past the reach.)
A program within the reach pays nothing. One past it pays two runs of the last two stages, and
`ridgunc steps` says so (01 A5). Its test needs no program of 2 GB: a row for tests whose field is
said to hold fewer bits takes the way through the register with a small program, which must run
and give the same.
Not chosen: only the references that do not reach made long, again and again until none is left (a
register would have to be found after the registers are given); steps between, laid among the
functions (a jump reaches them and a read of data does not); a register kept for it always (every
program would pay).

### A sum of `Int`: one operation that says when the word is too small (`SetOr`)
An `Int` is a word while it fits 63 bits and a block beyond (`repr`). So a sum, a difference and a
product of two `Int` are: both are words, the operation, the result still fits, else the entry of
the row. Until 2026-12-24 layout wrote "the result still fits" from the signs of the operands and
of the result, as statements of L, and a product only when both operands fit 31 bits. A sum was
then about 45 lines for LLVM, each value stored and loaded again, and a function of many sums
cost the compiler and LLVM that many lines (FINDINGS E777: 48 000 sums in one function, an IR of
91 MB, a peak of 2.5 GB in the compiler, 74 s in `opt`).
- The fact "the result did not fit" is made by the processor with the result. L says it as one
  statement, `SetOr` (03 §8), and layout writes for `+`, `-` and `*` of two `Int`: a test that
  both are words; the mark of a word taken off one operand; `SetOr`; the mark put back where the
  operation lost it. The mark is taken off so that "the result does not fit 64 bits" is exactly
  "the `Int` leaves 63 bits": no second test. `rest`, and the branch where an operand is a block,
  are the one call of the entry of the row, which gives the right value for any operands.
- Each generator writes its own form, from its row: LLVM the operation that gives the result
  with its overflow; x86-64 and ARM64 the operation and a jump on the flag it sets; wasm32 has no
  flag and writes the test from the signs for a sum and a difference. Selection gains one case
  and `TargetCode` one function, `word op or: FitOp, Label => [Ins]`.
- A product is exact too: every product that fits is made in place, not only one of two operands
  of 31 bits. A limit, said here (law 4): wasm32 has no flag and no high half of a product, so its
  writer tests that both operands fit 31 bits and sends the other products to the entry. The
  value is the same; a product of large operands that fits costs a call there.
- `homes` reads `SetOr` as a set of its slot and a read of its two operands, with `rest` a path
  like the branch of an `If`.

Why this and not another. Decided on 2026-12-24 by the design session, for 1.2.0 (the owner's rule
of 2026-12-22: a fault a master of the craft would find is work of 1.2.0).
- Leave it: the lines of a sum are ours, and the time `opt` takes grows faster than they do. A
  program of many sums is an ordinary program.
- A form in the LLVM generator alone that finds the statements of the sign test and writes the
  overflow operation for them: a generator that rebuilds what layout knew (03 §8: no back end
  rebuilds structure), and the pure generator would keep the long form.
- A `WordOp` that gives two results: L has one result for a statement; a second slot for the flag
  is a value that only an `If` just after reads, and each generator would have to find that `If`.

### A side path costs the straight path nothing (`Aside`, an entry that keeps the registers)
An inline form has an entry of the runtime beside it for what it cannot do: a sum whose operand is
a block or whose result does not fit, a count that reaches zero. Layout knows which way is the
straight one. Until 2026-12-24 L did not say it, and the straight path paid three times:
- `homes` gave every slot alive across that call a register a call keeps, or the frame (rule 3).
  A function of one sum saved registers on entry for a call it may never make, and a loop of sums
  with more values than the kept registers loaded and stored them each turn.
- The code of the side path lay in the straight path, which jumped over it.
- LLVM was told nothing and took each way as likely as the other (FINDINGS E807: its sharing of
  registers and its order of blocks worked around each call).

The rule: the straight path is written as if the side path were not there. Two facts say it, each
in one place.
- **Which statements are aside** is said in L: `Aside` (03 §8), written by the one function of
  layout that puts an entry beside an inline form; `rest` of a `SetOr`, `Trap` and `Fault` are so
  by their form.
- **What the entry keeps** is said by its row in the table of entries: an entry that layout calls
  only from an `Aside` keeps every register, and saves itself those it uses. Which registers that
  is on a target is data of the target's row (for each kind, what a side entry keeps), as what an
  ordinary call keeps is. The registers a call gives its operands in and takes its result from
  are not kept by that call.
- **What the entry does not keep, the `Aside` saves.** The list of a target may lack a kind: on
  x86-64 the entry keeps no register of reals, since it is built once for every processor and a
  version of a function chooses how wide those registers are (16 R18). This is rule 3 of the
  home of a slot (below), where the moves of an `Aside` count nothing: the home of a slot of
  such a kind alive across a call in an `Aside` is chosen as if the call were not there. Then,
  the homes known, `homes` writes in that `Aside`, for each register of that kind that holds a
  slot alive across the call, its store in a word of the frame before the call and its load
  after it. A slot whose home is the frame needs none. So an `Aside` has at most as many saves
  as the target has registers of that kind, however many slots are alive. And no kind and no
  target is left out (law 4): a real that a loop of sums of `Int` works on stays in its register.
  Corrected on 2026-12-25 (FINDINGS E847; the fault was in this text): it had the saves written
  before the homes were chosen, one for each slot alive, so a slot that then lay in the frame
  was saved too, and a function of `r` reals alive over `n` such calls had `r` times `n` moves.

What reads them:
- `homes`, rule 3, is: a slot alive across a call takes a home that call keeps, and what a call
  keeps is read from the row of its entry, or from the target for a function of the program. So a
  slot alive across a side call takes any register but those of its operands and result. Rule 2:
  a read inside an `Aside` is not counted when the frame takes the slot read least. The stores
  and loads it writes beside a call that does not keep a register in use, in an `Aside` or not
  (rule 3), are the one place where `homes` adds statements.
- x86-64 and ARM64 place the code of each `Aside`, `rest`, `Trap` and `Fault` after the straight
  code of the function: one jump to it on its condition, one jump back when it does not leave.
  A jump to the instruction that follows it is not written.
- LLVM: the declaration and every call of the entry carry the convention its row says, and the
  way into an `Aside` is said to be the rare one. One function of the generator writes both, from
  the statement and the row; which words of LLVM say them is read in its manual for the version
  the build uses. A call whose convention is not that of the definition is undefined there, so
  the runtime's own calls of such an entry are written from the same row.
- wasm32 writes an `Aside` where it stands: its locals are kept by every call and its engine
  places the code.

Why this is no guess about the program (law 5). No result changes. And the loss has a bound that
holds for every program: an `Aside` that runs makes a call of an entry, which costs more than the
jump to it and the registers the entry saves; so a program whose side path runs at every turn
(`(b * k) % p` with a product outside the word; a factorial of 1 000) loses a part of what that
path costs by itself, and every program gains at each operation of its straight path.

How it is known to hold: a function of one sum of two `Int` saves no register on entry; a loop
of a sum of `Int` and a sum of reals makes no load and no store of the frame in a turn; a loop
with a sum of `Int` and more values alive than the registers an ordinary call keeps makes no load
and no store of the frame in a turn, on x86-64 (a case of `run-instruction-counts.sh`, under the
bound of twice the LLVM generator); the two loops above give the same results and their time is
said with the change; the shapes of E807 are measured again.

Decided on 2026-12-24 by the design session, for 1.2.0 (the owner's rule of 2026-12-22). Not
chosen:
- A weight on the branch of `SetOr` in the LLVM generator alone: one generator, and one of the
  two ways to the entry; the pure generator keeps the three costs.
- The entry declared as rarely called: it says of the entry what is true of the call, and where
  the entry is compiled with the program it is then built for size.
- The registers saved around the call, in each `Aside`, for every kind: the same saving written
  at each of n sums, where the entry writes it once. It is kept for the kinds the entry cannot
  keep, and for those alone.
- The entry keeping the registers of reals too, by the convention LLVM has for it: what such an
  entry saves is fixed when the runtime is built, and what its caller takes as kept when the
  caller is built, for a processor that may have wider registers. Two builds would have to agree
  on a fact neither says to the other.
- Rule 3 as it was: every sum of `Int` in a function costs the values around it their registers.

## Stage 10 — select and encode (`back/gen/…`)
**One function for each number the generators share** (decided 2026-12-29 by the design session with the owner's yes; not built yet; FINDINGS E1081): the
forms of the lanes are one function and the number of the pool is one function, read by every
generator. The start of the program is named by the program of L (03 §8).

### One table of selection
L has few statements, and most are "operands, then a runtime entry". So instruction selection is
written **once**, generic, over a small description that each target gives:
```
type TargetCode = put: Operand, ArgPlace => [Ins]     -- an operand into argument i, or into a scratch register
                , take: ArgPlace, Slot => [Ins]        -- a result into a slot
                , call sym, call ptr, jump label, jump if, enter frame, leave frame, tail to
                , word op: WordOp => [Ins]             -- add, compare, load, store, shifts on scratch registers
                , encode: Ins => Bytes, [Fixup]        -- one instruction to bytes and its references
                , test left: Ins, [Ins] => [Ins]       -- what is left of a test once the instruction written before it has told its part
```
**A test does not ask again what the instruction before it told** (since 2026-12-29, FINDINGS
E1099; the design session's rule). Where a test of a register against zero, for equal or not
equal, comes right after the instruction that made that register, and nothing else leads to the
test (no label there), the target may give the test without its comparison: on x86-64 an `and`,
`add`, `sub`, `xor` or a shift by a written number already says whether its result is zero.
Whether an instruction says so, and over which width, is data of that instruction, answered for
every form by its name; `test left` reads it and holds no list of its own. The comparison goes
only when that instruction wrote the same register, over the width the test compares (every
operation the encoder writes is of 64 bits, as the test is; a load of a part of a word keeps
its test), and a shift is by a number that is not zero.
A multiply, a shift by a register, a load, a move: never. ARM64 gives the test back whole: it
tests a register against zero and jumps in one instruction. Why: one small program had 1 073
comparisons of a register with zero and 1 030 of them came after such an instruction, four bytes
and one instruction each for nothing (the executor's count). Not chosen: a pass over the
instructions after selection (a second walk for one adjacency the selection already stands at).
`select : LFn, TargetCode => [Ins]` walks the statements: `CallRt e ops r` is `put` for each operand
by the kinds of `e`'s row, `call sym e`, `take r`. `Block`/`Repeat`/`If`/`Leave`/`Again` become labels
and jumps for x86-64 and ARM64 and stay structured for wasm. A new statement of L is one case here
and nothing in a target, unless it needs a new `WordOp`.
A target is then about fifteen small functions and its encoder. `wasm instr` of today is already
close to this shape.
### The home of a slot (`back/lir/homes`): slots live in registers
Until 2026-12-22 this text said "no register allocation in the first version: values live in
slots". Measured on 1.1.68.171, the pure generator then takes 38 instructions for a turn of a sum
of reals where the LLVM one takes 4, and 127 for a character read and compared where FR-COMP-002
AC6 allows 20 and names no target: each statement loads its operands from the frame and stores its
result there. The pure path is the one that needs no tool (FR-COMP-043), so it is the compiler a
user has when nothing else is installed. Decided on 2026-12-22 by the design session, by the
owner's rule of that day that a defect a master of the craft finds is work of 1.2.0 (17 §1): the
pass is part of 1.2.0, and the requirement keeps one bound for every target.
- **The data.** Every slot of an `LFn` has a home, and `LFn` holds them (03 §8):
  `Home = InReg RegKind Int | InFrame Int`, with `RegKind = ForWord | ForReal`. Selection reads
  the home of an operand and of a result: a value whose home is a register is used where it
  lies, with no load and no store. Nothing else in L changes, and no statement is added but the
  stores and loads beside a call of rule 3.
- **The pass** `homes : LFn, TargetRegs => LFn` stands in `back/lir` and is asked by stage 10,
  first for each function, by every generator with the registers it offers: which generator
  builds is not known to stage 9, and LLVM and wasm offer none (2026-12-27; this text said "the
  last step of stage 9, after `read once`").
  It is one walk for what is alive and one for the choice:
  1. `alive` gives, for each slot, the statements between which it holds a value that is read
     later. L is structured, so it is one walk from the end; a `Repeat` is walked until stable
     (01 A4). What it gives is stretches with gaps between them: from the last point its value
     is needed, on any way, to the point it is set again, a slot holds nothing, and a slot
     whose whole span lies in that gap may take the register. Registers only: a word of the
     frame keeps the slot's whole span, from its first statement to its last.
     Since 1.1.68.184 (the design session, on the executor's rule). Until then a slot took
     everything from its first to its last statement, and one alive at the start or the end of a
     `Repeat` was alive in all of it: a round that ends in `s0 = s8` kept a register for `s0`
     all through, and the two numbers a round starts with held a kept register each (a round of
     seven sums touched its frame 13 times in the build of 1.1.68.181 where 1.1.68.180 did 3;
     with the gaps 3 or fewer, the executor's count). Not chosen: the whole span (what was).
  2. Slots take registers in the order in which they begin to be alive. When none of its kind
     is free, the register whose slots are read least in all gives way, if they are read less
     than the slot that asks, and the frame takes them; each read counted by the number of
     `Repeat`s it comes round in; equal ones by the lowest number of a slot. (A register holds
     several slots, one in each gap of another, since rule 1 has gaps: so it is the reads of all
     of them that are weighed.)
     So what a loop works on stays in registers, and the same input gives the same bytes.
     A statement *comes round* in a `Repeat` when a path from it reaches an `Again` of that
     `Repeat`. In L the way out of a loop stands inside its `Repeat` (the arm of an `If` that
     ends in a `Return`, a tail call, a stop or a `Leave` past the `Repeat`): no path from it
     reaches the `Again`, so it runs once for each time the loop is entered, and counts as what
     stands outside. One walk from the inside out, before the spans, says it of each arm.
     Corrected on 2026-12-25 (FINDINGS E875): the count was by the `Repeat` a statement stands
     in, so a call on the way out of a loop weighed as the reads of every round.
  3. A slot alive across a call has one of three homes: a register that every call it crosses
     keeps; a register a call does not keep, stored in a word of the frame before that call and
     loaded after it; or the frame. What a call keeps is a fact of that call: of its entry's row,
     or of the target (below, a side path costs the straight path nothing). The choice is by the
     moves each home costs, counted as the reads of rule 2 are, by the `Repeat`s each comes round
     in, and a move inside an `Aside` counts nothing. A slot that crosses no call that changes
     some register takes one of those first, so the kept ones stay for the slots that cross a
     call. A kept register costs the function two moves, one as it starts and one as it ends,
     for the first slot that takes it, and none for the next: so one that no slot uses yet is
     taken only by a slot whose moves in the frame count more than two. A register that is saved
     costs two moves at each call the slot crosses that does not keep it, and the word it is
     saved in has the home `SavedIn` (03 §8). The frame costs one move at each read and each
     write of the slot. The least wins, and of two equal the frame; of two registers that cost
     the same, the one no call in the span changes, then a kept one the function saves already,
     then a kept one it does not, then one saved around the calls. It is one order by cost, with
     no kind set above the count: a kept register put first where the calls stand aside cost one
     instruction more a call on a small function called ten million times with a call on a rare
     way (1 380 116 128 against 1 370 116 125, the executor's count on x86-64, one shape; out
     of the code in 1.1.68.186). A register is open to a slot
     also when the slot in it has a gap that holds the whole span (rule 1). (Corrected for
     1.1.68.185, FINDINGS E914: the text said "a kept register costs none", and the code of
     1.1.68.181 weighed it with its two moves for every slot and gave it the whole span, so a
     register saved around calls went before it.) The stores and loads are
     written once the homes are known, for each register in use across the call, so a call has
     at most as many as the target has registers. So a value a loop works on keeps its register
     when the calls it crosses are outside the loop, or aside.
     Decided on 2026-12-25 by the design session (FINDINGS E875). Until then a slot took the
     frame whenever a call it crossed kept no register of its kind, however often each ran. No
     call keeps a register of reals on x86-64, so a sum of reals in a loop whose result is made
     into a text once, after the loop, read and wrote the frame in every round: 12 cycles a round
     where the LLVM generator takes 3. Not chosen: a slot with one home in the loop and another
     after it (every read would ask where the slot lies at that statement: a second table and a
     third walk for what two moves at the call give); the frame as it was.
- **What a target gives** is data of its row (`common/target`), and no name of a target is read:
  for each kind, the registers it offers, which of them a call keeps, and the two that selection
  keeps for itself as scratch. A function saves on entry the kept registers it uses (`enter
  frame`). A target that offers none (wasm32, whose locals are its registers, and the LLVM
  generator, whose passes do this work) gets every slot in the frame by the same pass: there is
  no second path, the list is empty.
- **Moves in order.** The arguments of a call, of a `TailTo` and the parameters set before an
  `Again` are moved by one function, which orders the moves so that none writes a register
  another still reads, and breaks a ring with a scratch register.
- **The rule it rests on** is already one (16, R8): no call receives the address of a slot. A
  slot whose address is taken could have no register.
- **The verifier of L** (`back/lir/occupied`) walks the function forward once, with its homes
  given, and holds for each register and each `SavedIn` word the slot whose value lies in it. A
  move carries what its source holds; a read of a slot from a place that does not hold it is
  refused; a call empties the registers its entry does not leave, and no word; where ways meet,
  a place holds a slot only when all of them bring it; what the places hold at the start of a
  `Repeat` is a meeting that holds only if every way back brings the same, found once at the
  end, so no body is walked twice. It shares no function with `alive` and reads no span and no
  gap: a wrong gap is a register written over while its value is still to be read, a wrong value
  with no word, and a verifier that took the gaps from the pass could never see it. Two saves put
  back from each other's word leave each register with the other slot, and the next read is
  refused. Since 1.1.68.185, the design session's order; the verifier before it read the spans
  of the pass, and is gone. A home names a register of the row.
- **The verifier of the numbers slots share** (`back/lir/sharing`; FINDINGS E924, since
  1.1.68.186). `scan painted` gives one word of the frame to several slots whose values are
  never alive at once, and `occupied` does not ask it: holding each word at every meeting
  costs words times meetings. This one walks the function as it was written, each slot under
  a name of its own, beside the number each got, and asks one thing: taken in the order of the
  text, the slots of one number stand in turns. Once another slot of the number is named, one
  named before never is again; and no turn starts inside a `Repeat` that the slot before it
  was carried into (named before the `Repeat` and in it). Then no slot is written over while
  its value is still to be read: a path goes on in the order of the statements but where it
  comes round in a `Repeat`, and a slot read in a `Repeat` with no set before it there was set
  before the `Repeat` (`occupied`: each slot is set before it is read on every path), so the
  whole `Repeat` is of its turn. It reads the statements and the numbers, and nothing the pass
  worked out (spans, regions, gaps); a few searches for each slot a statement names. It
  refuses more than is wrong: a slot set anew after the turn of another of its number is
  refused though no value is lost; such a numbering ends the build and gives no wrong value.
  Not proved by it: two slots made one by a move (one home for both); what stands for that is
  asked of the executor and open. Not chosen:
  the sets of values alive at each point (the pass's own fact, read back); each word held at
  every meeting (above).
- **How it is known to hold.** FR-COMP-002 AC6 (20 instructions) on every target that has
  registers; and each case of `run-instruction-counts.sh` takes, with the pure generator, at
  most twice the instructions of the LLVM generator for that case. The factor of two is the
  design session's: what is left to LLVM is the work of its own passes on the code, not where
  values lie.
Not chosen: AC6 naming its target (a guarantee that holds with one generator only, and the pure
path seven times slower on characters); a value kept in a register inside one encoder ("a small
cache of the accumulator": a second home for one fact, in each target); colouring a graph of
slots alive together (a little better code for much more work at each build, where one walk over
structured code is enough); after 1.2.0 (the owner's rule).
The calling rule (no call receives the address of a slot; arguments by value; every target jumps on
a tail call) and what is said to LLVM about words that cannot change are in `16-optimizations.md`
(R1, R8, R9). They are what keeps today's speed.

### One assembler (`back/gen/asm`)
`Asm = bytes: ByteBuilder, labels: Loci (Maybe Int), fixups: [Fixup], relocs: [Reloc]`.
`Fixup = at: Int, kind: RelKind, to: Label, addend: Int`: the distance to the label (`AimAway`,
`AimStraight`), written into a `Field` by the one function that writes a relocation (stage 11).
1. Each `Ins` is encoded once; its bytes are appended; a reference to a label not yet placed is a
   `Fixup`; a reference to a symbol of another function or of the runtime is a `Reloc`.
2. Placing a label records the current length.
3. At the end of the function, each `Fixup` is written into the bytes. A jump that does not fit its
   short form: the first version always uses the long form; a later version may shorten jumps in a
   loop until none changes. Either way **a size is the length of bytes**, and no offset is typed.
An unknown label or symbol is `ice`: never an address.
**The head of every `Repeat` starts at a line of code** (64 bytes), by the encoders of machine
code (since 2026-12-28, FINDINGS E1085; the design session's rule; WebAssembly has no places). One item of the
code says it (`StartLine`), and the bytes up to the line are idle instructions of the target;
nothing is measured and nothing is decided by a size. Why: the same loop then costs the same
wherever it stands in its function, which is what FR-COMP-047 point 12 asks of the same code. It
was seen while `||map` was set against `map`: the same row loop differed by up to 19 % in time
by the place of its outer head alone (the executor's timing, the least of 40 runs at each of
eight places). What it costs (the executor's measure): the idle instructions
before a loop, 10.04 to 10.29 instructions an element in `map`; of 18 programs, 3 are 4 096
bytes larger and 15 the same. LLVM places its own loops and is not told. Not chosen: a line only
for the loops a line would cut, with the least filling (the design session's first form, the same
day): among those eight places, the ones that cut the loop into as few lines as its length
needs differed all the same; so it did not give what the rule is for.
**Replaces:** two passes with `AnyLabelAt`; 118 typed offsets; four encodings of each instruction; the
jump table at a fixed address; `x86 reloc code` that finds calls by byte pattern.

### LLVM (`back/gen/llvm`) — FR-COMP-043 keeps the pure path as the one that needs no tool
IR is a value: `LlModule = declares, globals, functions: [LlFn]`, `LlFn = name, linkage, params,
blocks: [LlBlock]`, `LlBlock = label, [LlIns], LlEnd`. One printer writes the text.
1. Each slot of an `LFn` is an `alloca`; each statement becomes instructions that load and store
   them; `Block`/`Repeat`/`If` become blocks and branches. LLVM's own passes turn the slots into
   values. The generator keeps no text templates and reads none of its output back.
2. Declarations come from the table of runtime entries and from the `Sig`s of the functions called.
3. A `Loop` becomes a loop in IR built from the `ScalarOp` table; the vector widths are LLVM's work.
4. The inline helpers of the runtime are one module, linked by the driver; they are not pasted as
   text at the head of every module.
**Parts and the cache belong to the driver** (ADR-0015): after stage 8 the driver cuts the functions
by the components of the call graph into chunks; a chunk's key is the hash of its printed IR, the
target, the level and the versions of the tools used; chunks not in the cache go through `opt` and
`llc` on several workers. **Decided:** the rule of ADR-0015 is implemented: the parts are the
components of the call graph (`components`, 09 §2). The parts chosen by a hash of the function's name
go with the old generator.
The driver holds each tool as a record (path found once, arguments as a list) and runs it without a
shell line built from texts; work files are made in a directory the driver creates for the build
with a name that cannot be guessed, never taken from `/tmp` because they are present.

## Stage 11 — the object and the writers (`back/out/…`)
```
type Object  = sections: [Section], symbols: [Symbol], asked: KeyMap Int LinkName, relocs: [Reloc], entry: SymRef
type Section = name, kind: (Code | ReadOnly | Data | Zero Int), align: Int, bytes: Bytes
type Symbol  = name: LinkName, section: Int, offset: Int, global: Bool
type Reloc   = section: Int, offset: Int, kind: RelKind, to: SymRef, addend: Int
type SymRef  = ToName Int | ToSection Int      -- a number, never a text (`RelTarget` in the code)
type RelKind = rk_way: AimWay, rk_by: AimBy, rk_field: Field
type AimWay  = AimWhole | AimAway | AimPages | AimInPage
type AimBy   = AimStraight | AimByWord
type Field   = fld_bytes: Int, fld_runs: [BitRun], fld_drops: Int, fld_holds: Holds
type BitRun  = BitRun Int Int
type Holds   = HoldsSigned | HoldsUnsigned | HoldsAny
```
- A relocation names what it aims at by number: a name the object asks for, or a section. The
  object holds the text of each name it asks for once (`asked`), and the link looks each name up
  once an object, not once a relocation. (2026-12-28: as first built, each relocation of the own
  link carried a text of its own for the name. Identity is a number and a text is held once,
  law 3: that is why the form is this. It was first taken for the cause of a peak of memory
  about 6 % over 1.1.68.193 when the compiler builds itself for x86_64-elf, and it was not:
  measured with this form the peak stood where it was.)
- Stage 10 gives one `Object` for the program. The runtime is an `Object` as well: the build of the
  compiler turns the relocatable file that `llc` wrote into this form once (sections, symbols,
  relocations as data), instead of a flat image with a table of addresses beside it.
- `link : [Object], Target => Image` lays the sections out by kind, gives every symbol its address
  and applies every relocation. An undefined symbol is a `Diag` that names it. This is the only place
  where an address is computed.
- **A program holds the sections it reaches, and no other** (2026-12-30, FINDINGS E1143; proposed
  and built by the executor for 1.1.70.0, accepted by the design session). Before the link, from
  the name the program starts at, a section leads to the sections the addresses in it refer to:
  by a name, to each section of any object that defines the name for all; by a place, to that
  section of its own object. A section nothing leads to is never run nor read: it is left out of
  its object, and the sections that stay keep their order (`objects reached`, by the one
  `closure from` of 09, which also says what a build reaches in stage 8). So a function of the
  runtime costs its bytes in the programs that use it, and in no other. It was seen as this:
  every program held the 3.4 KB of the checks added to the runtime, used or not.
  - The step asks of no object whose it is. The program's object, the parts `llc` wrote and the
    runtime go through it alike, and differ in data: the runtime is built with a section for
    each function and each value, so it is held function by function; an object of one section
    of code is held whole.
  - The roots are data of the file that is written: for an executable the one name it is loaded
    by (`executable loading`). A file with other names the system reads gives them as roots.
  - It stands before `words added`: the section of the words that hold addresses is made of what
    stays, or it would lead to everything.
  - What follows from it, and is meant: a name given twice, or asked and defined by nobody, in a
    section nothing reaches is no fault, for it is not in the program. A program whose start no
    object defines reaches nothing, and `image of` says so as before.
  - Not chosen: *a runtime in several files, the driver choosing which a program needs*, a second
    home for what the addresses already say; *the checks behind a choice of the build*, a flag
    that changes what is built (law 7).
  - **A module of wasm holds the runtime whole until this rule is built for it** (decided
    2026-12-30 by the design session on the executor's proposal; after 1.2.0.0, and no condition
    of it). The rule and the walk are the same; what differs is where the edges are read and
    what leaving out is. The edges are the relocations the tool leaves in the module of the
    runtime when it is asked to (`wasm-ld --emit-relocs`), read by `runtime read` as data. A
    module is put together by numbers (below, and 14 §4), so nothing is left out: a function
    nothing reaches keeps its number, and its body is the one instruction that stops
    (`unreachable`). Nothing is numbered again, and an edge the walk missed is a stop at that
    function, never a call of another. The roots are what the host calls and the start; a
    function in the table is reached by an address in code or data that is reached, never by the
    table itself. Data stays whole: its addresses are places in memory. Not chosen: *numbering
    the module again*, a linker of wasm inside the compiler for the bytes of bodies; *reading
    the calls out of the bodies*, a decoder of every instruction that still says nothing of a
    call through the table.
- **An address written into code or data is three facts, not one name for each shape** (`RelKind`).
  With S the address of the symbol and the number added, and P the place written at: *what* is
  written (`AimWhole` S; `AimAway` S − P; `AimPages` the page of S less the page of P; `AimInPage`
  where in its page S lies; these pages are the 4096 bytes the instructions count in, whatever the
  pages of the system are); *whether* S is the symbol itself or a word the link makes that holds its
  address (`AimByWord`); and *into which field*: so many bytes, the runs of bits of them that are
  written (first bit and how many, the low bits first), how many low bits of the value are dropped,
  which must be 0, and what the field can hold. **A value a field cannot hold is a diagnostic, never
  cut.** One function writes a field, for `link` and for the labels of the assembler, which write the
  same fields. A processor is then rows of this type and no code: the five kinds x86-64 had are five
  rows, and what ARM64 writes into bits of an instruction is more rows. (Decided 2026-12-27, with
  ARM64. Not chosen: one constructor for each shape, `Rel8 | Rel32 | Abs64 | Arm26 | Arm19 | …`, as
  this text had it: each new shape is a clause in the link and another in the assembler, and what
  two shapes share is written twice.)
- A program for ARM64 is linked by `link` by both generators: `llc` writes the objects, they are
  read as the runtime's is, and no tool of the system that knows one processor is asked. The parts
  of an executable stand apart by the page of the link, which is data of the processor (64 KiB for
  ARM64, so that a system of any page loads the file and the program can say what it lacks).
- A writer is a function `Image => Bytes` that knows one file format and nothing else: `elf`, `pe`,
  `macho`. A module of wasm is no image: it has no sections, symbols or addresses that `link`
  knows, and it is put together by numbers in a line of its own (14 §4). A writer imports no encoder; an encoder imports no writer. The table of the
  program's entry points that the runtime reads is a symbol with data, not an offset `0x80` known to
  four builders.
- `--so` is the same `Object` with other roots and another writer mode.
- Bytes are built in a byte builder (a `Tensor[U8]` that grows), not a list with one Int for each
  byte.
**Replaces:** six image drivers; `page0 :: rt :: code :: rodata` from ten parameters; `elf64.ridgun`
as the home of the instruction type; the Mach-O file no build reaches.

## Targets
A target is one row of `common/target`: system, processor, file format, which generators it has
(pure, LLVM), its `TargetCode`, its writer — as constructors, not texts.
**A target is in the table only when the runtime is built for it** (ADR-0013). Today that is true
for Linux x86-64 and wasm32.
The sources also offer: ARM64 (the runtime is 56 hand stubs, many of
which do not do the operation), Windows (the old runtime blob with `syscall` patched and emulated as
ADR-0007 decided, plus two C layers as bytes), macOS (unreachable). FR-COMP-004 and FR-COMP-015 list them. **Decided:** each
is completed the one way (the IR runtime with a layer for that system, built by `llc` for that
processor; then the target costs its `TargetCode` and its row), in the order of what each needs:
ARM64 (the processor only), Windows (a layer), macOS (a layer and a writer). The old path of a
target is deleted in the change in which the target passes its tests on the new one, so no target is
lost on the way. After step 5 a target not completed says "not supported yet". No target stays in
the third state they are in now: one that builds and may run wrong.

**The row is chosen before stage 8, once** (decided 2026-12-30 by the design session, on the
form the executor proposed; FR-COMP-043 AC-3 as the owner changed it that day, FR-COMP-047
point 9; not built in 1.1.70.2). Which tools the machine has is found by the driver, the one
place that looks outside (law 2), and the row of the build is made from the row of the target
and that answer by one function: with the tools, the row as the table has it; with one missing,
the row of the pure generator alone, which has no levels and no processor for variants and
takes one row a turn. Stages 8 and 9 read that row and no stage after them chooses a generator.
So a program with `arch ::` builds where the tools are absent: the pass that drops the variants
no target of the build runs leaves the portable definition, which every operation has.
`ridgunc steps` names the tools not found and each operation left without its instruction.
Until this day the generator was chosen after stages 8 and 9 had run for the row with LLVM, so
a build without the tools was optimised and laid out for a row it did not use, and an operation
of a processor was refused there. *Not chosen*: the refusal; a second run of stages 8 and 9
when the tools prove absent (two paths); a stage that looks for a tool.

## What leaves the sources
The old runtime blob and the hand routines beside it (about 100 KB of machine code as lists of
numbers); the environment switch between two runtimes; the String "old layout"; the ARM64 stubs; the
standalone wasm writer nobody calls; `emit llvm ir` kept for a test; the three layers of `emit * kind`
wrappers. Each goes in the migration step that makes its replacement the only path (08).

## Cost
Stage 9: linear. Stage 10: linear in the instructions; labels and symbols are tables by number (today
a label is searched in a list at each of 50 call sites). `link`: linear in sections and relocations.
