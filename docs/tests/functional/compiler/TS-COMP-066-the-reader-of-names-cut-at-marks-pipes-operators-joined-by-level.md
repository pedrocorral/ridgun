---
id: TS-COMP-066
title: Stage 4, the reader of names — a row cut at its marks and pipes, its operators joined by their levels
level: functional
covers: [FR-COMP-014, FR-COMP-047]
status: automated
automated_in:
  - src/test/ridgun/test reader.ridgun
  - src/test/ridgun/test reader compose.ridgun
  - tests/runtime/run-reader.sh
---
# TS-COMP-066 — The reader of names: a row cut at its marks and pipes, its operators joined by their levels

Step 2f of `docs/compiler/design/08-migration.md` (TASK-0191), 10 §6: the leaves of stage 4 in
`front/meaning/reader`, each on written values. The build does not read them yet (08 step 2i).

## Preconditions / fixtures
- `bin/ridgunc`; run `sh tests/runtime/run-reader.sh` from the repository root (the gate runs it as
  the group `reader`).

## Acceptance criteria
- AC-1 (result): a higher level joins first, marks and word operators of one table (`a + b * c`,
  `a == 1 and b == 2`, `a + b shl c`) (e1); left-joining operators join from the left, the
  right-joining `:` from the right, also beside `+` of its level (e2).
- AC-2 (result, neighbours): an operator written before its operand takes the levels above its own
  (`not a == b`), one before another, and with no operand after it is the operator as a value (e3).
- AC-3 (errors): two operators of one level that join neither way (`a == b == c`, `a < b > c`); an
  operand missing at the end and before an operator; an operator written before its operand standing
  after one; each said at its place, with the rest of the row joined (e4).
- AC-4 (result, neighbours): a row cut at the marks of its operators; a mark that is no operator
  (`||map`) stays an item of its run; a row with no operator is one run; a group is one item (e5).
- AC-5 (result, errors): the pieces between the pipes of a row (e6); a pipe with nothing before it
  or after it is said at the pipe (e7).
- AC-8 (result, neighbours, errors): a part is a word of a name, with whether it is a local, a
  constructor's word, a mark that is no operator, or a value; a group is a value and is not opened;
  a mark not in the table is an internal error (e8).
- AC-9 (result, neighbours, errors): the head is the reading with the most words; two with as many
  words that read otherwise are said with both templates and none is the head; one reading found
  twice is one; with no reading a value or a local is the head and a bare word is said (e9); from
  the trie of a program, `add _ to _` over `add _` (e10; ASSUMPTIONS A80).
- AC-10 (result, neighbours): an operator calls the built-in one and every overload the scope sees;
  the built-in alone; an operator before its operand; the pipe is no call (e11).
- AC-11 (result, neighbours): after a pipe, a word is called when a name of the scope takes a value
  before it (a function; an operator whose call lacks words, `x -> scaled`; a field) and bound when
  it is a local, a name of no operand, no name, or a name of a module the section does not see;
  `()` drops; more than one item, or a constructor, is a call (e12); options and words written on
  the lines below a pipe are read as on its line (e13; FR-COMP-014 point 3, A81).
- AC-12 (result, neighbours): a statement binds (`y = 1 + 2`), ends in a pipe to one item (the last
  pipe of its line only), or gives its value; a line that starts with `->` gives (e14).
- AC-13 (result): a named head is a call with the operands of its holes, and the operands after a
  head are applied to its value; a value alone is itself (e15).
- AC-14 (result): names read left to right (FR-COMP-014 point 1): `w low up`, `low w up`,
  `w low up low`, `f x g y`, `(low w) up` (test reader compose e1); a value is applied to what follows it when
  no name after it takes it, and a name of no operand is a value (`k x low`, `on the answer`,
  `greeting low up`, `f x y`) (e2); the longer name, the subject form, a field after its record, a
  name of no operand first (e3, ASSUMPTIONS A82).
- AC-15 (result, neighbours): operators of marks and of words joined by their levels inside a row
  read by names; a word operator a name holds (`mask xor 6 3`) (e4); a pipe into a call, into an
  operator whose mark follows, a drop, two pipes (e5).
- AC-16 (errors): a word no name reads from; a call after a pipe that lacks words of its template
  (`3 -> scaled`) (e6).
- AC-17 (speed, memory): a value and n names read left to right give n calls; the instructions at
  n = 2 000, 4 000, 6 000 and the peak at n = 10 000, 20 000, 30 000 grow as n or n log n.
- AC-18 (result, errors): a module word: the name of the module after it, its operator after the
  first operand, a submodule (ADR-0028 rules 4, 5, 7; test reader compose e7); no name of the module
  after its word, a name of another module without its word, a module word after an operand (rule 6,
  e8; ASSUMPTIONS A83).
- AC-19 (result, neighbours, errors): a minus written against a number is its sign at the front of
  a row, after an operator and after an operand it does not touch; it is the operator otherwise
  (test reader e16, test reader compose e9; A86); the smallest Int, and 9223372036854775808 alone
  said out of range; a minus before what is no number said.
- AC-20 (result): a record built by the word of its type reads as one name, its constructor, not the
  type (e3; A84, A85).
- AC-21 (context): the compiler read as the one program it is (its entry), then each program of
  src/test/ridgun and tests/cases: every clause of every file of the project of each, read once, in
  the scope of its section with the words at the holes of its template as its locals, gives no
  internal error but the forms left to the builders of 04, and every entry is read (run-reader.sh,
  `sources`). The diagnostics of the compiler are at names of the old compiler (FINDINGS E105); those
  of the suites at forms owed elsewhere (E108, A58) or at locals bound in a block (2g).
- AC-22 (result, errors): the golden examples of ADR-0031 (rules 2 to 4: a local as a later word, a
  word that fits only as an operand, a word in parentheses, the longer name, `not`, a name given as a
  value; test reader compose e10) and of FR-COMP-014 (points 1 to 3; e11), at the values those
  texts give: `map xs k` is `xs map k`, `plus double 3 4` is `plus (double 3) 4`, `map double xs`
  is `map (double xs)`, `(digits end) 5 3` is the name `digits end`, `(not) empty xs` is the
  negation, `map xs inc` is `map (inc xs)`; with a template declared `_ holds _`, `(not) holds xs`
  is said as two readings (FINDINGS E118).
- AC-23 (errors): with no reading from a bare word, the names whose words are all in the segment, one
  not at its place, are said after the fault: a function (`add to 3 5`, `to 3 add 5`), an operator
  (`map w low`), after a module word (`x geo clamp 5 to`); none when the word of the fault is in no
  template (`zap 3 add to 5`), nor a template whose words are in place (`add _` in `add to 3 5`)
  (test reader e10, test reader compose e8, e11, e12; ASSUMPTIONS A89).
- AC-24 (result, neighbours): the word of a module the section does not see is a module word only
  where no name of the scope reads from it: a name of the scope that starts with it is that name; the
  word of a module the section imports is a module word before any name (test reader compose e13;
  ASSUMPTIONS A90).
- AC-25 (result, neighbours): a local named like a function of one word is the local, applied at the
  head, an operand, the subject of a name; a longer name takes it as its first word, at the head and
  in a hole (test reader compose e14; FINDINGS E107).
- AC-26 (result): of two readings with as many words, the one whose holes hold the longer names
  written whole (test reader e9, test reader compose e14; A91).
- AC-27 (result, errors): the value of a pipe in the place of its placeholder, last, first, alone,
  before an operator; with none, the first operand; two placeholders said (test reader compose e15;
  A92).
- AC-28 (result): a parameter that takes the rest, of the registry (`echo`) and of the program
  (`T...`): one operand or several, a segment, after a pipe, before its name, in parentheses, before
  an operator, none (counted by stage 5) (test reader compose e16; ASSUMPTIONS A58, A93).
- AC-29 (result): a built-in written with an operand between its words, a message to an agent:
  `send x to y`, `ask x to y`, after a pipe, a call as the message; the agent first, `ask y x`, with
  one message or several (test reader compose e17; ASSUMPTIONS A94).
- AC-30 (result, errors): the patterns of a clause against the template of its symbol as 3d signs
  it (an applied generic type is one parameter): a word binds, `_` binds nothing, a literal, a
  negative number, a text, a list, a tuple, `head : rest` with and without spaces, a constructor
  with its parts, one capital letter alone (`(A)`), the head of a variant of `arch` cut (`on x64`);
  a word bound twice, a constructor unknown, a part after a part that is no constructor, a word
  not in its place, a missing parameter, each said; seq binding `(s)` an internal error left to the
  builders (test reader compose e18; ASSUMPTIONS A95, A96; FINDINGS E113, E114).
- AC-32 (result, errors): a name written with dots: a name of a module after its words, a
  submodule, in a hole, before an operator; a constructor after its type, built-in or of the
  program, in an expression and in a pattern; a constructor its type does not have, a name its
  module does not have, more pieces than a type and a constructor after the module, each said
  (test reader compose e19; ASSUMPTIONS A97; FINDINGS E115).
- AC-33 (result, errors): the builders of core: a block of `=`, `->` and statements done before the
  rest; guards with `otherwise`; alternatives on a value with a condition after the first `and`;
  `||` lines that name their values, before or after the value that reads them, and without names
  as a tuple; a lambda of several parameters, of none, of one tuple (`((a b) => e)`); options in
  parentheses as a function; a value piped into a local, a lambda or options; `mut x = e`, its new
  value, `x.f = e`; a name bound twice in one block, said; one of the patterns of a clause bound
  again in its body, a new local (test reader compose e20; ASSUMPTIONS A98, A99).
- AC-31 (speed, memory): a clause of n parameters, each a word, gives n patterns and no
  diagnostic; the instructions at n = 2 000, 4 000, 6 000 and the peak at n = 4 000, 8 000, 12 000
  grow as n or n log n (growth.sh).
- AC-6 (targets): the unit checks and the checks of the combiners on LLVM and on the x86-64 encoder.
- AC-7 (speed, memory): n operands joined by `+` and `*` in turn give a tree of n operands; the
  instructions at n = 20 000, 40 000, 60 000 and the peak at n = 100 000, 200 000, 300 000 grow as n
  or n log n (growth.sh).

Not covered here: the reader of a block (a line that starts with `->` joined to the line before), the
locals a block or a lambda binds (the context knows those of the patterns of a clause only), and the forms the
builders of 04 make (08 step 2g); a placeholder inside parentheses.
