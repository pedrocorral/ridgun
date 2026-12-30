---
id: DESIGN-COMP-03
title: The data of the compiler — identities, symbols, types and the five trees
status: accepted
related: [ADR-0047, ADR-0009, ADR-0029, ADR-0033, ADR-0042, ADR-0043, ADR-0046]
read_when: Before adding a constructor, a field, a table or a map to the compiler; before writing a pass.
---
# 03 — The data

The sketches use the syntax of Ridgun for types. Names of fields may change when written; the shape
may not. Every type with more than three parts is a record with named fields: no constructor with
positional parts that readers must count (today `ModCtx` has 14 and `TcProg` 10).

## 1. Identities (`common/id`, `common/span`)
```
type File  = File Int          -- a file read, in the order it was first reached
type Sym   = Sym Int           -- a row of the table of symbols
type Local = Local Int         -- a name bound in a function, numbered from 0 in that function
type Meta  = At Int Int | OfLocal Local   -- an unknown type, known by its place: unknown k of node n; the type of a local (11)
type Span  = file: File, from: Int, to: Int      -- bytes; `to` is the byte after
```
- A number is given once, by the stage that creates the thing, and never changes.
- Two things with the same text are two numbers (two locals `x`, a local and a function of one name, a
  constructor of two types). So there is no shadow renaming, no collision table, no `mod.name` text,
  no "first definition wins".
- Tables by number are `Loci T` (FR-COMP-044) or a level tree keyed by number; tables by text
  (`common/map`, today's `RNameMap`, ADR-0018) are used only where a text comes in: the lexer's
  keywords, the scopes of stage 3-4, the names of output symbols.
- Every node of S, N and T has a `Span`. A node the compiler makes has the span of what was written
  that caused it (a call made from a pipe has the span of the pipe).

## 2. Symbols (`front/meaning/symbols`)
One table for everything that has a declaration, the built-ins included (ADR-0033: the registry is
the rows of this table that are loaded first).
```
type SymKind = KFn | KCtor | KType | KField | KModule
type Slot    = Word String | Hole                         -- `add _ to _` is [Word add, Hole, Word to, Hole]
type Body    = FromSource | Runtime Int | Inline Int      -- a row of the registry for the last two
type SymInfo = kind: SymKind, words: [Slot], module: Sym, owner: Maybe Sym,
               sig: Sig, body: Body, attrs: Attrs, span: Span
type Sig     = params: [Type], rest: Maybe Type, result: Type, vars: Int
type Attrs   = exported: Bool, opaque: Bool, idem: Bool, arch: Bool, mut: Bool, variants: [Variant]
```
- `owner`: the type of a constructor or a field; nothing for the rest.
- A fact about a declaration is a field of `Attrs`. `idem`, `arch`, the variants of a processor
  operation and the portable definition are parts of *one* symbol. The compiler writes no marker
  function and no function with a spelled suffix; ADR-0046's `fn role` has nothing left to read.
- The name of a symbol in the output file is made by one function, `link name`, at stage 10.
- A built-in is a symbol whose `body` is a row of the registry. No stage asks "is this name a
  built-in": it reads `body`. The registry is data: a list of rows
  `words | signature | runtime symbol or inline operation | flags (waits, hands to a thread, acts) |
  how each parameter is taken (owned, borrowed), reuses k` (the last two: 16, R3),
  written once (ADR-0032 rule 1, ADR-0033), checked by the build against the exports of the runtime.
  **Every fact of a built-in is a field of its row; no list of names stands beside the table**
  (decided 2026-12-29 by the design session with the owner's yes; not built yet; FINDINGS E1075). In 1.1.69.0 what a row does (`acts`, `waits`,
  `crosses`, what it sends) is a field, and three facts are still lists of names: the rows that
  show their operands, those that read the place of a reply, and the network names a target
  lacks. Each becomes a field of the row and the lists go.
- Who may name a symbol is decided by where the naming file was read from, never by a name. The
  load says of each file where it was read (`Holder`), and the library the compiler carries
  inside it is `InCompiler`. The rows and the types that only that library may name (a block
  being filled, a region, the queue of an agent, what is on offer to the threads), and the
  functions of the library that work on them, are in a module of their own, and the scope lets a
  file see that module only when its holder is `InCompiler`. So it is the rule of names of every
  module (a name is seen through a module the file sees), with one datum more; a program that
  writes such a name gets "unknown name" at it, and may give the name a meaning of its own. The
  key of that module is its holder: no text stands for it, and no line of a program can write it.
  Since 2026-12-25 (FINDINGS E822): until then any program could name a row that writes a place
  of a block with no question asked, or reads the state of an agent outside its turn. What a
  requirement gives to every program stays open (FR-COMP-024, FR-COMP-009 `Reply`).

## 3. Types (`front/check/type`)
```
type Type = TCon Sym [Type]            -- Int, String, [A] (the list symbol), Maybe Int, a record, a union
          | TFun [Type] Type
          | TTuple [Type]
          | TTensor Sym Type Shape     -- which tensor it is (its own row: `Tensor`, `Tensor_GPU`), its element, its shape (05)
          | TVar Int                   -- variable k of the signature in hand: fixed in the body
          | TMeta Meta                 -- an unknown, solved by unify
          | TError                     -- the type of an Error node: equal to every type, silently
```
- A signature is parsed into `Sig` once, at stage 3. No stage holds a type as text. A type name that
  is not found is a `Diag` there and `TError` in the `Sig`.
- The built-in types are symbols too, so `unify` has six cases and no list of names.
- A union (`type AppErr = ReplyErr | FileErr`, ADR-0039) is a type symbol with members; a value of a
  member becomes a value of the union through a node `Inject`, written by stage 5.
- What is *not* a type: "one of these types" (today `TyOneOf`) is a waiting constraint of stage 5;
  "variadic" is the `rest` of a `Sig`; "unknown" is a `TMeta` or `TError`.

## 4. S — the surface tree (`front/read/surface`)
What is written, nothing more. The formatter and `ridgunc struct` and `values` read S; they have no
grammar of their own.
```
type SFile = file: File, items: [SItem], comments: [Comment]
type SItem = Import .. | Module .. | Signature words_and_types | Clause [SExpr] SExpr | TypeDecl ..
           | Agent .. | SItemError Diag                      -- each with its span
type SExpr = at: Span, is: SKind
type SKind = Lit Literal | Text [TextPart]            -- a text with its `{code}` parts, each an SExpr
           | Word String | Mark Operator              -- a lower-case word; `+`, `==`, `->`, `as`
           | Row [SExpr]                              -- items side by side: the spine
           | Paren SExpr | Tuple [SExpr] | List [SExpr] | Lambda [SExpr] SExpr | Mask [Bool]
           | Index SExpr [SExpr] | Sub SExpr String   -- `m[i, j]`, `a_ij`
           | Block [SExpr] | Guards [SArm] | Alts [SArm] | Par [SExpr]
           | Bind SExpr SExpr | With SExpr [SField] | Quota SQuota SExpr | SError Diag
           | Agent AgentKind [SExpr] [SinkOption]      -- `agent f s`, `agent sink f s` with its options (FR-COMP-009)
```
- A word operator (`and`, `or`, `xor`, `not`, `shl`, `shr`, `rotl`, `rotr`) is a `Word` in S, not
  a `Mark`: a name may hold it (`env get or`, docs/lang/spec.md), and stage 4 says where it is an
  operator (04, "Reading one row"; FINDINGS E102).
- The agent form is a node of its own: the parser reads its kind, its operands up to the first
  mark and its options, and says a wrong option itself (an option that is a diagnostic). In N it
  is the call of a row of forms that no written name reaches, with its options as literals among
  the operands (FINDINGS E221).
- **A word is cut once** (decided 2026-12-30 by the design session; not built in 1.1.70.1).
  `g.area` is pieces, and `a_ij` is a word and its letters, by their bytes alone. So the cut is
  made where the bytes are read, in stages 1 and 2, and S holds it with the word: its pieces by
  the dots, and, where the last piece has the shape of a subscript (FR-COMP-010 point 2), the word
  before its last `_` and the letters after it. Whether such a word is a name or the elements of a
  tensor stays the question of stage 4 (FR-COMP-031 point 16, ADR-0020): S holds what both
  readings need and decides nothing. No function after the parser looks at the bytes of a word
  for a `.` or a `_`. Up to 1.1.70.1 the text is cut again in stages 2, 3 and 4 and in a check of
  stage 6. How S holds the cut is the executor's to write.
- S has no call, no variable, no constructor: a `Word` is not yet a name. Patterns are `SExpr` too
  (a pattern is told from an expression by where it stands), so the parser needs no table.
- Comments keep their span in `SFile.comments`; the formatter puts them back by span.

## 5. N — the core tree (`front/meaning/core`)
```
type NFn I   = sym: Sym, params: [Local], body: NExpr I, locals: Int
type NExpr I = at: Span, id: I, is: NKind I               -- id: what stands where the number of the node is
type Given   = InPlace | ByPipe
             -- The tree of N has what stands at the number of a node as a parameter (`I`; in the
             -- lines of `NKind` below, `NExpr` is `NExpr I`). The reader of stage 4 makes an
             -- `NExpr Given`: a node has no number yet, and what was written and N does not keep
             -- (04, `Written`) rides there: `ByPipe` for the value a pipe gave to what takes it,
             -- made in one place (`read into`). The last leaf of stage 4, `number locals`
             -- (`NFn Given => NFn Int`), reads it into the table of the function and gives every
             -- node a number dense in its function. Every stage after takes an `NExpr Int`, so a
             -- node with no number is no case there: a function that read one would not build
             -- (law 5, held by the language), and a node costs the one word its number takes.
             -- Decided 2026-12-30 by the design session (FINDINGS E1114) as a type of two cases,
             -- `NotYet Given | NodeNumber Int`, with how it is held left to the executor; built in
             -- 1.1.70.0 as the parameter, which says the same and takes away the case the other
             -- form refused only when the compiler ran. Before 1.1.70.0 the field was an `Int`: 0
             -- for no number and -1 for a value given by a pipe, one field for two facts, and a
             -- node with no number read as node 0 said nothing. Not chosen: the type of two cases
             -- (every reader after stage 4 names a case it never meets); a kind of node that wraps
             -- the value until it is numbered (every reader of N would learn a kind that N never
             -- has); the mark by the place of the node (two nodes share a place).
type NKind = Lit Literal | Var Local | Ref Callee            -- a function or constructor as a value
           | Call Callee [NExpr] | Apply NExpr [NExpr]       -- a known name; a value applied
           | Lambda [NPat] NExpr
           | Let NPat NExpr NExpr | LetMut Local NExpr NExpr | Set Local NExpr | Then NExpr NExpr
           | Match [NExpr] [NArm]                            -- arms: patterns, a condition, a result
           | Par [NBind] NExpr                               -- the `||` lines, a graph by their data
           | Tuple [NExpr] | List [NExpr] | Record Sym [NField] | Update NExpr [NField]
           | Field NExpr FieldRef | FieldSet NExpr FieldRef NExpr
           | Tensor NTensorForm [NExpr]                      -- literal, zeros, slice, element `a_ij`, write
           | Discard NExpr                                   -- the written `-> ()` (12)
           | Scope ScopeKind NExpr NExpr                     -- `with timeout`, `with region`
           | NError
type Callee   = One Sym | Among [Sym]       -- a name several declarations share; stage 5 chooses
type FieldRef = OneField Sym | AmongFields [Sym]
type NArm     = pats: [NPat], cond: Maybe NExpr, result: NExpr
type NPat     = at: Span, is: Wild | Bind Local | PLit Literal | Ctor Callee [NPat] | PTuple [NPat]
              | Cons NPat NPat | Empty | As Local NPat | PTensor .. | PError
```
- **One construct for every choice.** The clauses of a function, the alternatives `e -> | p => r`, the
  guards `| c => r` and `otherwise` are all `Match`: clauses match the parameters, guards match nothing
  and have conditions. One checker of cover, one compiler of matches, one typing rule.
- **No sugar.** Pipes, groups, masks, `-> var`, `-> ()`, the subject before a name, interpolation and
  `where`-style `||` lines are gone: the builders of `core` make calls, lets and matches from them.
- **No name is a text.** A use of a local is its number; a call is its symbol or the set the scope
  allows. The form of a call says what is decided (`One`) and what waits for types (`Among`).
- A lambda stays a `Lambda` with its captured locals implicit. It is not lifted here.
- **What a check asks about a name is data of the tree** (decided 2026-12-30 by the design
  session; not built in 1.1.70.1). A binder whose word has the shape of a subscript, and whose
  word before the `_` is a local in scope, has that local kept beside the tree by its own number,
  as its place is, with how many characters of its own word stand before the `_`: stage 4 knows
  the scope and writes both. The count is the cut of S as a number: by it the check says the word
  of the tensor (`b`, of a local written `b_h`) and tells a word that is whole from one that is
  the part before the letters of another. The check of FR-COMP-031 point 16
  (stage 6) asks the type of that local and says its fault; it keeps no scope by text and cuts no
  word. The words of its message are read from the places, at the edge. Up to 1.1.70.1 that check
  cuts the name of each local and keeps a scope of its own by text.

## 6. T — the typed core (`front/check/typed`)
The shape of N with `ty: Type` on every node and pattern, and these differences:
- `Callee` is `Sym` with its instantiation: `Call Sym [Type] [TExpr]`. `Among` does not exist in T.
  From the decision of 2026-12-30 (FR-COMP-005 point 3, the owner; not built in 1.1.70.2) a call
  in a function written for any type may wait for the copies of that function. That is a state of
  the solving of stage 5 and never a form of T: the copies are made at the end of stage 5 (05,
  *Copies by type*), and T holds one symbol for each call and no unknown, as before.
- Conversions the types asked for are nodes: `Inject Sym e` (a member into its union), `Spread e`
  (a tuple given to a function of several parameters), `Drop e` (a value where `()` is wanted),
  `Each loop` (an element-wise expression: its index space and its scalar body, 06).
- No `TMeta` is left in any `ty`; `TError` only under a reported `Diag`. The verifier of T checks both.

## 7. M — functions in normal form (`middle/lower/mir`)
```
type MFn   = sym: Sym, params: [MVar], result: MType, body: MBody, vars: Table MVarInfo, known: [Known],
             operation: Bool, set: Maybe [FeatureMask]
             -- `operation`: the portable definition or a variant of an `arch` function
             -- (FR-COMP-034 point 11), whose code is group code; a lambda inside one is not.
             -- `set`: the set of features of the processor its code is written for (16, R18):
             -- that of a copy made for a set, given where the copy is made and kept by every
             -- function made of it; none for the rest. The passes, the driver and the back end
             -- read the field, and the name of a copy is made from it where names are made.
             -- Until 1.1.70.0 the set stood in the name alone and was read there: the pass that
             -- makes one function of those of one code (`alike`) sets names aside, so it made one
             -- of the copies of a round for two sets, and a program ran instructions the
             -- processor had not said it has (FINDINGS E1107). `alike` compares the function
             -- whole but for its name; it lists no fields, so one added later is compared too.
type Known = StaysWord MVar | PlaceInside MVar Int SizeAsked | SumStaysWord MVar MVar
           | TwoBlocks MPlace MPlace
             -- what a test before the function asked of its parameters that move by one (16, R19):
             -- the parameter is a word in every round; moved by that number, 0 or another, it is a
             -- place inside that size; its sum or difference with that `same` word is a word.
             -- `TwoBlocks`: the entry of the round asked whether the data of those two tensors are
             -- two blocks, and they are; a turn that writes one and reads the other rests on it
             -- (since 1.1.68.184, FINDINGS E910: before, the turn decided it by itself, a wrong value).
             -- Empty but in a bounded round, or in a function that goes over the items of a list (below).
           | OwnsItems MPlace MAtom SizeAsked MAtom RangeEnds
             -- of the items of a list (16, R21; since 1.1.68.186): the function owns them from the
             -- number at one place up to a number that stays; each is there and nobody else takes
             -- it; where the truth value (the fourth) says so the list has no holder but the one
             -- that opened the range; and how the range ends. No entry asks it: every caller gives
             -- a range it owns, and the verifier of M holds each call to that.
           | SharesItems MPlace MPlace MAtom RangeEnds
             -- of a range on offer to the threads (16, R15 and R21; decided 2026-12-26 for the
             -- build after 1.1.68.187): the handle of the range, the items it is of, the truth
             -- value that goes with them and how the range ends. Said by a function that holds
             -- no part of the range: when it returns, no place of it is left to begin.
           | HoldsPart MPlace MPlace
             -- the handle and the items: the range this function owns of those items (its
             -- `OwnsItems`) is the part it holds of that handle; when it returns, the part is
             -- done or given back. The verifier refuses it with no `OwnsItems` of the same items.
             -- Not chosen: one fact with the end of the part as a `Maybe` (two meanings in one
             -- fact, and three atoms of `OwnsItems` said a second time).
type RangeEnds = Emptied | Filled MAtom
             -- each item was taken; or each was taken and a value put at its number in that block,
             -- which may be the one the items lie in.
type ListAsk   = HeldOnce | HeldWhole
             -- what is asked of a list once, before its items are given up (`Prim (ListAsked a)`,
             -- a truth value): the list and its vector have one holder each and the places are the
             -- vector's own; and, for a range that ends filled, the list is also its vector from
             -- the first item on. Two facts, two names: the first build said both with one word.
type SizeAsked = SizeOf MVar AxisAsked | SizeIs MAtom
             -- a size that is the same in every round: that of an axis of a tensor or of the items
             -- of a list that stays, or a count that stays, a number written or a parameter. The
             -- count is there since 2026-12-25 (FINDINGS E836): the number of a row of a region is
             -- asked inside the count of the rows the region goes along, which is the size of an
             -- axis only when the region is a whole table of two axes.
type AxisAsked = OfItems | OfAxis Int      -- the count of the items of a list; the size of axis k of a tensor
type AxesOf    = OfList | OfTensor (Maybe Int)   -- what a read by index reads; a tensor with the number
             -- of its axes when its type says it. A read by index says it (`MAxes`), since 2026-12-25
             -- (FINDINGS E821): until then M did not say whether a list or a tensor was read, the
             -- entry of a bounded round asked a list for the size of an axis, and read another word
             -- of its block. The verifier of M refuses a list read with two indices, or written.
type Change    = CannotChange | MayChange        -- what a read of a part, and a read by index, says of
             -- what it reads. `CannotChange`: it stays while the value it is read from lives, the read
             -- gives it no holder, and it is held through that value. `MayChange`: it may be written,
             -- and the read gives it a holder of its own. A read by index says it since 2026-12-28
             -- (16, R26): stage 7 writes `MayChange`; stage 8 writes `CannotChange` on the item of a
             -- list the function is lent. The verifier of M refuses `CannotChange` on an element of a
             -- tensor, on a number the read makes a value, and on an item the runtime gives.
type MBody = Let MVar MRhs MBody
           | Join Label [MVar] MBody MBody          -- `join l(params) = first in second`
           | Jump Label [MAtom]
           | Switch MAtom [MCase] (Maybe MBody)     -- on a tag, an Int, a Bool, an emptiness
           | Ret MAtom | TailCall MCallee [MAtom] | Stop MAtom       -- Stop: an internal error
type MRhs  = Use MAtom | Call MCallee [MAtom] | Prim PrimOp [MAtom]
             -- Decided 2026-12-29, not built yet (FINDINGS E1079): **a call is one type**,
             -- `MCall = the callee, the arguments, CallAsked`, with
             -- `CallAsked = AskedBefore | NothingAsked`, and `Call` and `TailCall` each hold an
             -- `MCall`. `AskedBefore` is on the call the entry of a copy makes after it asked
             -- what the copy knows. The mark is of that call and goes with it wherever the entry
             -- is opened; a pass that turns a `TailCall` into a `Call` moves the `MCall` whole,
             -- so it cannot lose the mark. The verifier refuses any other call of the copy that
             -- says less, and counts nothing. Not chosen: a second constructor of `MCallee`
             -- (who is called and what was asked before are two facts, and a reader that forgets
             -- the second constructor misses the call of the entry); a third field written on
             -- `Call` and on `TailCall` (the pass between them copies it by hand).
           | Make MadeAs [MAtom] | Part Int MAtom   -- build a block of fixed parts, read part k
           | Closure Sym [MAtom] | Apply MAtom [MAtom]
           | Loop MLoop                             -- a fused loop: indices, reads, scalar body, writes
           | Inc MAtom | Dec Owner MAtom | Reuse Owner MAtom MadeAs [MAtom]   -- written by stage 8 only; the `Dec` of a block word left over is `Asked` (16, R13)
           | Unpack Owner MAtom [MVar]                              -- the parts of a value at its last use (16, R4)
           | ItemTaken MAtom MAtom MAtom          -- items, a number, whole: that item with a holder of its own (16, R21)
           | BlockFor MAtom MAtom Int MAtom       -- list, whole, a row, n: the list's block when whole, else the row's new one
           | ItemsEnd MAtom MAtom RangeEnds       -- list, whole, how it ended: the list is let go
type MadeAs = AsCtor Sym | AsTuple                  -- what a block of fixed parts is made as: a constructor value (a record is one) or a tuple
type Owner = Sole | Asked                           -- one owner known by the build, or asked at run time (16, R13)
type MAtom = Var MVar | Num Int | Real Real | Text TextId | Unit | Global Sym   -- a constructor cannot have a name of one capital letter
```
- Every variable is defined once; every operand is an atom; control is `Switch`, `Join`, `Jump`.
- `MadeAs` is the one home of what a block of fixed parts is made as; `Make` and `Reuse` both
  read it, so whatever can be made can be made in a block used again (FR-COMP-047 points 3 and
  4, for every record, constructor and tuple). `Reuse` takes a block by its size in words, not
  by the number of its parts: a tuple of three and a constructor value of two are one size.
  Decided by the design session on 2026-12-26, for the build after 1.1.68.188, on the
  executor's finding (FINDINGS E965: the block of a tuple was never used again, since `Reuse`
  could name only a constructor; AC-3 of FR-COMP-047 made two blocks a round). Until then the
  code had a `Make` for a constructor and a second right side for a tuple. Not chosen: `MadeAs`
  in `Reuse` alone, with the two right sides for making left as they are (one fact said in two
  ways, and the next pass that reads "what is this made as" must know both); a symbol for
  every width of tuple, so that `Make Sym` serves (a name made up for what has none). A list
  written item by item is not one of them: it lies as a count and its items (R21).
  Liveness, last use, inlining and reachability are each one short pass over this.
- M has no pattern, no lambda, no nested call. It keeps the types (`MType`: how a value lies)
  because counts and layout need them. A value lies in one of four ways: a word that is never
  counted; a counted value, which is always the address of a block (and of these, since
  2026-12-28, one whose block is always its own, `OwnBlock`, apart from one that may be the one
  block of the pool that every value of no parts is, or a text, `Counted`:
  below); a real (below); and a value
  of a type the function does not know, or of a union with a member held as a word, at any
  depth (`AnyValue`): a word that is a number, a truth value, a character, unit or the address
  of a block. A union of records is counted; `Int | String` is not, for its number is a word
  (FINDINGS E895, 2026-12-25: until then every union was said to be always a block, which was
  false, though no program showed it). The code reads the tag of an `AnyValue` before it
  calls for a holder, as it does for an `Int`, and calls only for a block. A variable of type is
  `Standing k` until a copy of the function fixes it: a real in the copy made for reals,
  `AnyValue` in every other. Since 2026-12-25 (FINDINGS E877): until then a variable of type was
  erased to "a counted value", so in code written for every type each holder of a number was a
  call that found a number and came back, and `||map` of one addition held to one processor
  took 1.14 to 1.20 times `map` (FR-COMP-047 point 15 allows 1.1).
  One variable is not erased: the one that stands for the element kind of a tensor. The kind
  decides the code of every read and write, so the type of a tensor in M holds its kind, or that
  variable of the function, until a copy made for the kind puts the kind in its place (16, R17).
- `OwnBlock` and `Counted` (2026-12-28, FINDINGS E1044, 16 R13). A value of no parts on the heap
  (a constructor with none whose type is not a word, a function value that holds nothing) is
  one block of the pool, shared by every such value. Whether a type has such a value is a fact
  of the type and is said once, by the one function that says how each type is held, read from
  the signatures: `Counted` for a function, a type with a constructor of no parts, a union
  with such a member, and a type of which nothing is known; `OwnBlock` for a tuple with parts,
  a list and a type all of whose constructors have parts (a text is `Counted`: below). Every question of M that is
  true or false of `Counted` is the same of `OwnBlock`. One question tells them apart, and
  stage 9 alone asks it, for a let-go by the only owner (`Dec Sole`): of a `Counted` value the
  mark of the pool is asked before the block is let go; of an `OwnBlock` value, and of a
  tensor, no word of holders is read. Where nothing is known the answer is `Counted`: it asks
  more and is never wrong. A unit refuses `OwnBlock` said of a type with a constructor of no
  parts. Before, one word stood for both and the lowering could not know which let-go may meet
  the pool.
- A text is `Counted`, never `OwnBlock` (2026-12-28, FINDINGS E1039 and E1042). `OwnBlock` is
  a value that always has parts; a text has none the build takes apart, and one written in the
  source is a block of the pool, so a let-go by the only owner asks the pool of it. A union
  with a text among its members is `Counted` by the same rule, and so is a value of a type
  variable in the copy of a generic function for blocks, which may be a text. What it is for:
  whether a row of the runtime may give an operand back as a text is asked of the type M holds
  the operand as (16 R13), and a value that always has parts is never a text. For some hours
  that day a text was put by hand among the types with parts, and the verifier then refused
  the right mark on a list written into a text (`echo "two: {ys}"` did not build). Not
  chosen, and written here for an hour: a kind of its own for a text (`TextBlock`); a
  `Counted` value may be a text either way, so it would say nothing more.
- **A set of places and a table by place are in the order of the places themselves**
  (2026-12-27, FINDINGS E1032). `Places` is `KeyMap MPlace ()` and a table by place is
  `KeyMap MPlace V`, both over `place before`, which lies in `mir` beside `MPlace`: first the
  kind of the place, in the order the type writes its constructors; then its parts from left to
  right, the first that differs, a number by its value, a text by its bytes, a place inside
  another by the outer first, a list by its items and the shorter first where it is the start
  of the other. The heads, the labels and the reasons of a made place are ordered the same
  way. So two places are equal in the order exactly when they are equal, and the order of two
  places does not change when a function is added in another file: the numbers of nodes,
  locals and symbols all move alike. Until this date a set of places was rows by a hash of the
  place (`mplace key`), two places of one number told apart by a search; the hash held the
  number of a symbol, so an addition elsewhere changed the order in which a set was walked and
  with it the order of the `Dec`s of some 360 functions nobody had changed (the executor's
  count on 1.1.68.190). No key is made of a hash of a place: the facts of stage 8 that were
  hashed with it are keyed by the same order. Law 5: an order that a hash decides is an order
  that nothing decided.
- A place made from another place is one form. Stage 8 makes values that no node of the program
  has: the size of an axis asked before a loop, the lanes a call hands on, a part read again. Each
  takes the place it is made from and why it was made: `MadeOf Whole MPlace` and, where the
  reason makes several from one place, `MadeAt Numbered MPlace Int`. `Whole` and `Numbered` are
  types of names with no arguments (`Unpacked`, `Reread`, `LanesIn`, …; `ShapeOf`, `LanesOf`,
  `Handed`, …). The key of a place, its text and what it becomes in a copy of its function are
  written once for each form, and a new reason is one name more. Until 2026-12-24 each reason was
  a constructor of `MPlace` of its own, eighteen of these two shapes, each with its clause in
  every function over places (outside audit, AUD-MID-05; law 4: the cases differ in data).
  Decided by the design session. Not chosen: a fresh number for each value made (a counter
  through every pass, and a dump that cannot say where a value comes from); the remedy the audit
  names, groups of lanes as tuples of M (each group handed on is still a value and has a place:
  the constructors are identities, and a new type of value takes none away).
- The items of a list that gave them up are a value of a type of their own, `ItemsOf` (16, R21;
  stage 8 only, since 1.1.68.186). A part of a list with the shape "every item" (`EveryItem`,
  beside the part of a constructor, of a tuple and one item) gives it: where the items lie, with
  no holder. It is never counted: what is still there of the items is said by the range a body
  owns (`OwnsItems`), so a `Dec` of it would walk items already taken. It lies as the address
  of the first item plus one, so that whatever walks a block that holds such a value takes it
  for a number; that is one fact with one home (`items word`, common/repr), read by the three
  generators. Three forms work on it. `ItemTaken` gives one item with a holder of its own: the
  one the list had of it when the truth value says whole, one more when not. `BlockFor` is the
  block the values made of the items go into: the list's own when whole, the new one a row of
  the registry gives for as many places when not; the one function that says what a right side
  makes (`makes new`) says of it that it makes no new block, so nothing takes the two for
  apart. `ItemsEnd` lets the list go: when whole its items are not walked, and of a range that
  ends filled its block is the one with the values. The functions written by the rule have
  names of their own, the last layers a name gets: `TakenOf m j` (m over the items of the list
  it was given at place j), `FilledOf m j b` (the same, putting what it makes of each item at
  its place of the block given at b) and `OpenOf m j` (m where its range is the whole list:
  it asks the list, has its items gone over by `TakenOf m j` and lets it go). The places it
  makes are five reasons more of `MadeOf` (the items, their count, the answer of the list,
  what the call gave back, the end). Decided on 2026-12-25 by the design session on the forms
  the executor proposed, written here as built. Not chosen: the items as a counted value with a
  mark "do not walk" (a second way to say what the range says; a count that must never run);
  the truth value as a part of the range's type (two types, and two codes: 16 R21, *No copy
  for the answer*); one form for `ItemTaken` and the read of an item with a flag (a read keeps
  the item where it is, a take does not: two meanings for the verifier of holders).
- How a tensor is made is data of the statement that makes it (`MMake`), and what a copy of an
  element is, the kind of the elements says. A tensor of n times a value (`Tensor[V * n] with
  v`) is `MadeFilled` where the value is put as it is, and `MadeCopies` where each element is a
  copy of it; stage 7 writes which, and the kind of the elements stands beside it, since a copy
  of a function made for a type may be the first to know that kind. Stage 9 writes a number as
  it is and calls the entry of the runtime for a value with holders (`made words`); the
  lowering writes no call of that entry. (1.1.70.3, FINDINGS E222: one form sent every such
  tensor to the entry that copies blocks, also where V is a number, and two cases failed on
  the three targets, one with a bad read of memory. A concept that was missing, not a clause.)
- A `Prim` names one row of the table of operations, and a row is one operation on operands of
  one type: `+` on two Ints, on two Reals and on two texts are three rows. Stage 5 chooses the
  row as it chooses any overloaded function (05, `Choose`) and writes it on the node; stage 7
  copies it. So no stage after T, and no code of the program, asks a value which operation it
  is given. One row of each operator takes operands of any type, for a place whose type is a
  variable of the function; that row alone asks at run time. `MType` says how a value lies and
  whether it counts, never which operation a row is (FINDINGS E619: one row for every counted
  value made each `+`, `==` and `<` on texts and on Reals ask what its operands were).
- A comparison says whose reals it hangs on. Two values are *the same* when they are one block
  or the same bits, and *equal* by `==`, where a real that is no number is not equal to itself
  (FR-COMP-030). For a type that holds no real the two questions have one answer, so `==` asks
  the first and ends at a block both sides share; for a type that may hold a real every part
  is read (FINDINGS E873). Inside a function written for any type the answer hangs on what a
  variable stands for, and stage 7 does not know it. So stage 7 writes
  `Prim (RowCompared k vs) [a, b]`: row k between values that hold a real only as the variables
  `vs` of the function do. The row asked instead where none does is the registry's (`row of
  same`), and is in no node. Where the types have no variable stage 7 writes the row itself,
  as before; `RowCompared` is only the case not yet decided (the name says the row: L has
  a `Compared` of its own, the test of two operands). The first pass of stage 8 settles
  it in each copy by what the call said of the variables (16, R17, *Whether a type is free of
  reals*), and the verifier of M refuses one left after it. A variable of which nothing was
  said may hold a real: every part is read. That is right for every program, and it is the
  slow answer; it is what a root called from outside gets. Since 2026-12-26 (the design
  session, on the forms the executor proposed; FINDINGS E940): from 1.1.68.181 stage 7
  answered for a variable "may hold a real", so `==` in every function of any type read a
  shared block whole. Not chosen: a callee of two rows (the second row is the registry's to
  say: a second home); the runtime asking the block whether it holds a real (a list and a
  tuple do not know, so it walks); a variable always taken for free of reals (E873 again: a
  wrong answer).
- A `Real` is the 64 bits of its number wherever the build knows that the type is `Real` (decided
  by the owner on 2026-12-22, for 1.2.0: the owner found it and forced it; the design session
  had proposed to leave it for a later version, and only wrote the detail below). Before, every
  real outside a loop of tensors was a block of the heap, and each operation on reals asked the
  heap for one. `MType` gets a third kind beside "a word" and "a counted value": "a real", 64
  bits that are a number and nothing else, never counted and never asked what they are.
  - As its 64 bits: a variable; a parameter and the result of a function, called by its name or
    as a value; a part of a constructor value or of a record whose type is written `Real`; an
    element of a tensor of reals, as before.
  - In a number block, as before, only inside data whose form does not depend on what it holds:
    an element of a list; a part of a tuple; a part of a constructor value whose type is a
    variable of the type (`A` in `type Box A`); a variable that a function value captures. These
    are limits, said here so that they are not silent. (A captured real costs one block when
    the function value is made, not one for each operation.)
  - A call never has a crossing. A function written for any type (`A`) that is called, or given
    as a value, with `Real` for a variable that stands on a parameter or on its result gets a
    copy in which that variable is a real: the copy of 16 R17, made by the same pass from the
    kinds each call and each function value already holds. For this a variable has three kinds:
    "a real", "a value", and "left out" where the caller itself does not know it (the next
    point). A copy for "left out" is made only of a function that calls a function value with
    that variable; for any other function "left out" is "a value". So the copies are finite and
    made only when asked. Both sides of every call then know the same type. So a call in the last place stays
    a call in the last place, whatever it calls: a long recursion through a function value or
    through a function of any type uses no stack, as today. (One case broke that up to 1.1.70.0,
    for another reason, the holder of the function value itself: 16, R2, FINDINGS E1138.)
  - Stage 7 writes each crossing, and nothing else does: the row `real held` (the 64 bits into
    a new number block) where a real goes into a place of the second kind, the row `real read`
    where it comes out. A function value is never changed when it goes into data or comes out.
  - One kind of call does not know the type of what it calls, and no copy can tell it: a call
    of a function value taken out of a type written with a parameter left out (`run Job`, with
    `type Job A = Job (A => Int) A`: the build of `run` cannot know `A`). There the data says
    it, as a tensor says what it holds: a function value says, for each of its parameters and
    for its result, whether it is a real (07). Such a call asks it for each place whose type it
    does not know, and so does a function of any type that such a caller hands the function
    value to (`run (Job f x) = apply f x`: the copy of `apply` for "left out" asks): an argument it holds as a value is read into its 64 bits where the function
    takes a real, and a result is held in a block where the function gives a real. A place whose
    type is written (`A => Real`) is not asked. Every other call of the program asks nothing.
    A result of a type left out cannot be what the caller gives back, since that type cannot
    be written; so no call in the last place is lost here either.
  - Not chosen for that call: a second entry of each function that takes and gives values
    (with `A => Real` the result written as a real would be read after the call, and the call
    in the last place lost; and each function would carry a second body); refusing such
    programs (they run today).
  - Stage 8 removes a `real read` of a `real held`, and the block with it.
  - The verifier of M refuses a real given where a value is asked, and a value given where a
    real is asked. A crossing left out is an internal error with its place, never a number read
    as an address (law 5).
  - Not chosen (2026-12-22, the first text here): a function value that always takes and gives
    values, and a function of any type that does. A function that gives `Real` would then read
    the result of such a call after it, the call would no longer be in the last place, and a
    recursion that runs in constant stack today would grow it.
  - Why a block at all, and the other ways: 17 section 8.
- Memory operations exist only here and are written by one pass (`middle/opt/own`).

## 8. L — machine words (`back/lir/lir`)
```
type LFn   = name: LinkName, params: Int, slots: Int, homes: [Home], body: [LStmt], set: Maybe [FeatureMask]
             -- `set`: that of the `MFn` it was laid from (§7), kept by every function made of it.
type Home  = InReg RegKind Int | InFrame Int | SavedIn Int -- one for each slot (07, the home of a slot)
             -- `SavedIn`: a word of the frame that is the home of no value of the program: a call
             -- keeps in it what a register holds across it. The home says it, so the verifier can
             -- follow a value into the word and back (since 1.1.68.185). Not chosen: a statement of
             -- its own for the save (every reader of L would learn it); a count in `LFn` of how many
             -- of the last slots are such words (it says by position what the home says by name).
type RegKind = ForWord | ForReal
type LinkName = FnLink MName | ClosureLink MName Int | LoopIn LinkName Int | PoolLink Int | Unlaid String
             -- `ClosureLink f k`: the second entry of `f`, reached through a function value that
             -- took k values (16 R8: it reads them from the value and calls the first). **A function
             -- value is entered by the function and the number of parts it took**, so a function
             -- has one such entry for each k. Until 2026-12-27 the case held the function alone:
             -- a program with `f` given as a value and also `f a` had one entry for both, with the
             -- count of the one made first, and the other read parts that were not there (FINDINGS
             -- E1019: a wrong answer by both generators since 1.1.68.158). The type now cannot
             -- say that fault, so the verifier of L has no rule for it.
             -- Decided 2026-12-29, built in 1.1.70.0 (`l placed`, `list placed`; FINDINGS
             -- E1080): **the place of a statement
             -- has one home, the walk of L.** One function of `back/lir/lir` walks a body once
             -- and gives `Placed = pl_at: Int, pl_stmt: LStmt, pl_inside: [[Placed]]`, where
             -- `pl_at` is the place of the statement in that walk, in the order of `kids` (§9).
             -- `LStmt` does not change. Where two walks read one table by statement (tracing
             -- and hoisting; the weights and the spans; the slots that cross an end and the
             -- values), the pass makes the `Placed` once and gives the same value to both, so
             -- the two cannot differ: no pass holds a counter, and `walk faults` and its fault
             -- go. A `Placed` is of the body it was made from: it is let go with the pass and
             -- never kept across a change of the body. The place is a place: the spans are
             -- ranges of places and may ask whether one lies between two others. The places go
             -- from 1 with none left out (0 is the entry, where the parameters are set), so what
             -- a pass says of every statement is a list read by the place (`counts told`).
             -- First written here the same day as "a statement carries a number that says who
             -- it is, never where it stands, given by the pass that makes it". The sources of
             -- 1.1.69.1 say otherwise (the executor's count): 19 constructors made in some
             -- 1 300 lines would each thread a free number; two of the three pairs of walks
             -- need the place and not a name; and no reader wants a number that lasts from one
             -- pass to the next.
             -- Decided 2026-12-29, not built yet (FINDINGS E1081): **the program of L names its
             -- start**: no generator takes it to be the first part or the last function.
type LStmt = Set Slot LExpr | Store LAddr LOperand | CallRt RuntimeSym [LOperand] (Maybe Slot)
           | CallFn LinkName [LOperand] (Maybe Slot) | CallPtr LOperand [LOperand] (Maybe Slot)
           | Block Label [LStmt] | Repeat Label [LStmt] | If LCond [LStmt] [LStmt]
           | Leave Label | Again Label | Return LOperand | TailTo LinkName [LOperand] | Trap Int
           | SetOr Slot FitOp LOperand LOperand [LStmt] | Aside [LStmt]
type FitOp = SumOf | DiffOf | ProductOf
type RuntimeSym = the row of an entry of the runtime in the table of entries, a number with a type of its own
-- What the code of a program names (stage 10, `back/gen/symbols`). L keeps `LinkName`: a statement
-- of L cannot name what only stage 10 makes. One function gives a `CodeName` its text; no text
-- of a name passes between the generators and the printers (2026-12-27, FINDINGS E1021).
type CodeName   = OfLink LinkName            -- what L names
                | OfOption CodeOption        -- one way of a function that is written in more than one
                | ChoiceOf LinkName Choosing -- the function that chooses among the ways
                | ChosenOf LinkName Choosing -- the word that holds the way chosen
                | OfEntry RuntimeSym         -- an entry of the runtime; the table gives its text
                | ProgramStart               -- the function the runtime starts the program by
                | MarkRows                   -- the words of marks of the functions, on wasm32
type CodeOption = AtLevel LinkName Int       -- the function for a level of the processor
                | PortableOf LinkName        -- the definition every processor runs
type Choosing   = AmongVariants | AmongLevels -- one function can have both choices: among its variants, and its portable definition among its levels
```
- `SetOr s op a b rest` sets `s` to the sum, the difference or the product of the two words as
  signed numbers of 64 bits when the result fits 64 bits; when it does not, it runs `rest`, which
  sets `s`. It is one operation: every processor tells that a result did not fit as it computes it
  (since 2026-12-24, FINDINGS E777; 07, a sum of `Int`).
- `Aside ss` runs `ss` where it is written, and says one thing more: these statements are off the
  straight path of the function. Layout writes it around the call of an entry that stands beside
  an inline form, for what the inline form cannot do. The `rest` of a `SetOr`, a `Trap` and a
  `Fault` are off the straight path by their form. The row of an entry says which registers its
  entry keeps. What `homes` and each generator do with the two facts is in 07 (a side path costs
  the straight path nothing; since 2026-12-24).
- Control is structured (`Block`, `Repeat`, `If`, `Leave`, `Again`): WebAssembly takes it as it is;
  x86-64, ARM64 and LLVM make labels from it. No back end rebuilds structure from jumps.
- One statement is one operation (ADR-0032 rule 3). The runtime is called by symbol (rule 2).
- Two facts of a loop are said in L and nowhere after it (since 2026-12-21, FINDINGS E546 and 16
  R9, R14). A read or a write of an element says which blocks it may be,
  `Reach = Reach (Maybe Int) [Int]`: the block it lies in, by the output of a loop that writes
  it, where nobody else holds that block; and the outputs whose blocks it is not in. The number
  is that of the output (its slot, raised with the others when code is opened). A write of
  output j is in j and in none of the outputs it is apart from; a read of tensor s is in no
  output that misses s; an element of which nothing is known is `Reach Nothing []`. A read of
  tensor s is made at the address and the place of output j, and lies in its block, when the
  block j writes is known to be that of s and the read and the write are one element (since
  2026-12-28). The block is known in two ways, said by one function (`block known`, beside `one
  place` in the lowering to M, read from there by layout): the output takes the block of s with its one holder known (`Renew
  Sole s`), or the output is s written where it lies and never made apart (`Into s` with no
  guards). That the two are one element is said by the function of M that decides the guards of
  `Into` (`one place`): the whole place, and a place it cannot tell is not one. Why: read
  through two words of the frame, the tool could not know that the read and the write are one
  element, nor tell that block from a third tensor's, and kept its tests at run time. `Renew
  Asked`, and an `Into` with guards, are read as before: the block written may be a new one; so
  is a read of another place of s. The first form of this sentence named `Renew Sole` alone,
  which is one way to know the block and not the fact: a step written in place kept its tests,
  644 instructions a round where the same step with a new name cost 76, and 91 with the rule
  (the executor's measure on a trial compiler; FINDINGS E1088).
  Not chosen: a second kind of `Reach` for such a read, which would say in two places what the
  output already says. It is the
  one fact from which a generator tells its tool that two blocks are apart. Until 2026-12-28 it
  was `AnyBlock | MadeBy Int | BesideMade Int`, with the number of the loop: a loop of two
  outputs said both in one block, and an output that takes a block at its last use (`Renew`)
  said nothing, so the tool asked at run time whether they overlap (FINDINGS E1040). And the block of words
  through which a function of loops hands its slots to the functions of its levels lies in the
  frame of the caller and is set once in L (`FrameBlock`), never by a writer outside L; the
  verifier of L refuses a call that hands a slot its caller has not set.
  The same block of the frame holds the words handed to one entry of the runtime that reads them
  and keeps nothing (the places of an element read by index, the sizes of a tensor made, the
  rest of the operands of an entry given as one tuple): the row of the entry says it keeps
  nothing, and then no block of the heap is made and freed for the call (FINDINGS E428). An
  entry whose row does not say so gets a block of the heap as before.
- L knows no type, constructor or built-in name: `back/lir/layout` turned `Make`, `Part`, `Switch` on
  a tag and `Prim` into loads, stores and calls with the one description of values, `common/repr`
  (the tag bits of an Int, the two Bools, the header of a block, the offsets: ADR-0032, FINDINGS E13).

## 9. One walk for each tree
Each of S, N, T and M has, beside its type, `kids` (the direct children in evaluation order),
`map kids` and `fold`. L has `kids` as well (decided 2026-12-29, not built yet): the
order of the places of its statements is that order, said once (§8, `Placed`). A pass writes the cases it treats and ends with the walk. Only these
functions may end with a catch-all clause; every other match on a type of the compiler names every
constructor, so the cover check of the language (ADR-0040) lists each place a new constructor touches.

## 10. What this data makes impossible
| Today | With this data |
|---|---|
| A form or a mark as a reserved name read by its text (`__x__`, `:x:`, `#x`: FINDINGS E35, E36) | no node holds a text that names something |
| "This pass must see through `EAt` / leave the spine alone" (E30) | the node does not exist in that pass's type |
| A type as text, read again where compared (E38, ADR-0029 point 2) | `Sig` is parsed once |
| Facts keyed by the name of a variable, merged to "unknown" when two bindings differ (ADR-0009 rows 1, 12) | the type is on the node |
| A fact about a function in the spelling of its name (ADR-0046) | a field of `Attrs` |
| Several relations in one map told by a prefix of the key (E37) | a record with one field for each relation |
| A list of built-ins kept beside the registry (E2, E10, E11) | `body` of the symbol |
| A size table beside an encoder (A18) | sizes are lengths of encoded bytes |
