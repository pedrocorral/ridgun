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
| `Loop` | a `Repeat` nest with scalar statements (targets that compile loops), or a call of the runtime's loop interpreter with the loop in its wire form, written by one function `loop wire` (targets that do not). The choice is a column of the target's row |
| a text or a table | an entry of the constant pool, named by a number; its address is a symbol |
The last step of layout is `read once`: a `Fixed` load inside a `Repeat`, from a slot of kind `Ptr`
that the `Repeat` does not set, stands before the `Repeat` (16, R14). It is the same for every
target.
The places of a loop are laid by the same rule (16, R14): the address of a place is computed at
the level of the deepest index it uses and stepped from there, the index of the last axis is added
with no multiply, and a read stands at that level where no output of the loop can be its block.
The LLVM generator makes the address of the data once where its slot is set, and writes each
element as a step from it.
The verifier of L: every `Leave`/`Again` names an enclosing label; every slot is set before it is
read on every path; every `CallRt` has the operands of its row.

## Stage 10 — select and encode (`back/gen/…`)
### One table of selection
L has few statements, and most are "operands, then a runtime entry". So instruction selection is
written **once**, generic, over a small description that each target gives:
```
type TargetCode = put: Operand, ArgPlace => [Ins]     -- an operand into argument i, or into a scratch register
                , take: ArgPlace, Slot => [Ins]        -- a result into a slot
                , call sym, call ptr, jump label, jump if, enter frame, leave frame, tail to
                , word op: WordOp => [Ins]             -- add, compare, load, store, shifts on scratch registers
                , encode: Ins => Bytes, [Fixup]        -- one instruction to bytes and its references
```
`select : LFn, TargetCode => [Ins]` walks the statements: `CallRt e ops r` is `put` for each operand
by the kinds of `e`'s row, `call sym e`, `take r`. `Block`/`Repeat`/`If`/`Leave`/`Again` become labels
and jumps for x86-64 and ARM64 and stay structured for wasm. A new statement of L is one case here
and nothing in a target, unless it needs a new `WordOp`.
A target is then about fifteen small functions and its encoder. `wasm instr` of today is already
close to this shape.
**No register allocation in the first version**: values live in slots, as today; the scratch
registers hold a value only inside one statement. A linear-scan allocator can later be one pass
`L => L` that turns slots into registers; nothing else changes. (Said plainly so that nobody adds
"a small cache of the accumulator" inside an encoder.)
The calling rule (no call receives the address of a slot; arguments by value; every target jumps on
a tail call) and what is said to LLVM about words that cannot change are in `16-optimizations.md`
(R1, R8, R9). They are what keeps today's speed.

### One assembler (`back/gen/asm`)
`Asm = bytes: ByteBuilder, labels: Loci (Maybe Int), fixups: [Fixup], relocs: [Reloc]`.
`Fixup = at: Int, kind: (Rel8 | Rel32 | Abs64 | Arm26 | Arm19 | …), to: Label, addend: Int`.
1. Each `Ins` is encoded once; its bytes are appended; a reference to a label not yet placed is a
   `Fixup`; a reference to a symbol of another function or of the runtime is a `Reloc`.
2. Placing a label records the current length.
3. At the end of the function, each `Fixup` is written into the bytes. A jump that does not fit its
   short form: the first version always uses the long form; a later version may shorten jumps in a
   loop until none changes. Either way **a size is the length of bytes**, and no offset is typed.
An unknown label or symbol is `ice`: never an address.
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
type Object  = sections: [Section], symbols: [Symbol], relocs: [Reloc], entry: SymRef
type Section = name, kind: (Code | ReadOnly | Data | Zero Int), align: Int, bytes: Bytes
type Symbol  = name: LinkName, section: Int, offset: Int, global: Bool
type Reloc   = section: Int, offset: Int, kind: RelocKind, to: SymRef, addend: Int
```
- Stage 10 gives one `Object` for the program. The runtime is an `Object` as well: the build of the
  compiler turns the relocatable file that `llc` wrote into this form once (sections, symbols,
  relocations as data), instead of a flat image with a table of addresses beside it.
- `link : [Object], Target => Image` lays the sections out by kind, gives every symbol its address
  and applies every relocation. An undefined symbol is a `Diag` that names it. This is the only place
  where an address is computed.
- A writer is a function `Image => Bytes` that knows one file format and nothing else: `elf`, `pe`,
  `macho`, `wasm module`. A writer imports no encoder; an encoder imports no writer. The table of the
  program's entry points that the runtime reads is a symbol with data, not an offset `0x80` known to
  four builders.
- `--so` is the same `Object` with other roots and another writer mode.
- Bytes are built in a byte builder (a `Tensor[U8]` that grows), not a list with one Int for each
  byte.
**Replaces:** six image drivers; `page0 :: rt :: code :: rodata` from ten parameters; `elf64.ridgun`
as the home of the instruction type; the Mach-O file no build reaches.

## Targets
A target is one row of `common/target`: system, processor, file format, which generators it has
(pure, LLVM), whether it compiles loops, its `TargetCode`, its writer — as constructors, not texts.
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

## What leaves the sources
The old runtime blob and the hand routines beside it (about 100 KB of machine code as lists of
numbers); the environment switch between two runtimes; the String "old layout"; the ARM64 stubs; the
standalone wasm writer nobody calls; `emit llvm ir` kept for a test; the three layers of `emit * kind`
wrappers. Each goes in the migration step that makes its replacement the only path (08).

## Cost
Stage 9: linear. Stage 10: linear in the instructions; labels and symbols are tables by number (today
a label is searched in a list at each of 50 call sites). `link`: linear in sections and relocations.
