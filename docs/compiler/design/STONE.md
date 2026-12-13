---
id: DESIGN-COMP-STONE
title: The stone — the aim and the seven laws of the Ridgun compiler
status: accepted
related: [ADR-0047, DESIGN-COMP-01, DESIGN-COMP-02, DESIGN-COMP-03, DESIGN-COMP-09]
read_when: Always first. Before any work on the compiler — a design, a function, a fix, a review — and whenever a change seems to need "just one more clause".
---
# The stone

Written at the owner's order on 2026-12-13. It changes only by the owner's word, in an ADR.
Everything else in this folder stands under it: where another file disagrees with the stone, the
stone is right and the other file is corrected.

## The aim
The best designed and best implemented compiler: one that a master of the craft reads with pleasure
and cannot make simpler.

"Best" has five parts. Their order decides when two of them pull apart.
1. **Right.** It never gives wrong code. What it cannot do right, it refuses, and says why.
2. **Clear.** One person can hold a stage in their head. To understand a function, you read that
   function.
3. **General.** The program nobody thought of is handled by the same rule as the ones somebody did.
4. **Small.** Every line earns its place. The best change removes code.
5. **Fast.** By the choice of data and algorithm, never by a special case.

## Where the design lives
A compiler is not made good by small functions. **No law here limits the length of a function, the
number of its arguments or the size of a file**: such numbers do not tell a good design from a bad
one. The intelligence of a design is in three things:
- **what is general** — which few problems the compiler really has, each solved once and whole;
- **what is reused** — how every place that has one of those problems uses that one solution;
- **how the parts are joined** — who calls whom and what passes between them, so that one person can
  read the whole.

Laws VI and VII are these, and they are the heart of the stone. Laws I to V are what makes them
possible. A function that is long, or takes many arguments, is a sign to read, not a fault to count:
it usually shows a missing type, two jobs in one, or a general part that was not taken out. The cause
is repaired; no number is enforced.

## The seven laws
A law is not a preference. A change that breaks one is not done, whatever else it achieves.

### I. Data first, then the algorithm, then the code
Design the types before the functions. A type must make the wrong state **impossible to write**, not
merely unusual. Then name the algorithm and say what it costs. Only then write code.
When code is hard to write, or needs a special case, or needs a comment to say why it is safe, the
data is wrong. Change the data, not the code.

You have broken it when:
- you add a clause because changing the type "touches too many places" (so the compiler got ADR-0046:
  a fact in the spelling of a name, because a declaration "is matched in 126 places");
- a comment states an invariant that a type could hold; a field means two things; a value is
  "always there after pass X" and its type still says it may be absent;
- a pass has no method you can name, or a cost you cannot say; a list is searched inside a loop over
  the same list.

### II. The compiler is a line of stages
Each stage is a function from its own input type to its own output type. It does no input and no
output. It imports nothing that comes after it. A node of one stage never appears in the type of
another. Each stage has a printer, a verifier and its own tests, so it can be seen and checked alone.

You have broken it when:
- a stage undoes, reads again, or "sees through" what an earlier stage made;
- a pass matches the shape that another pass happens to write;
- a stage prints, exits, runs a tool, reads a file, the clock or the environment;
- you cannot dump the output of a stage and read it.

### III. Every fact has one home
A fact about the program is one field of one type, or one row of one table. A rule of the language is
one function. Whoever needs it asks there. A declared thing is known by a number. Text is data at
three edges only: the source that comes in, the messages that go out, the names written into the
output file.

You have broken it when:
- a fact is in a spelling, a prefix, a place in a list, a range of a number, or a comment;
- there is a second list of the same keys, or the same rule in two functions that "must agree";
- code compares, cuts, joins or searches a text to learn what a thing is; a type is held as text.

### IV. General, or not at all
There is no code for a case. The algorithm is one rule. What differs between cases is **data** that
the rule reads: a row, a field, a constructor. A fault is repaired by making the rule right at the
first stage whose output is wrong, never by a clause for the shape that was reported.
If the general rule does not give the answer that is wanted, then the rule is the question, and it
goes to the owner. It is not answered with an exception.

You have broken it when:
- a condition names one function, type, built-in, file or target;
- the order of clauses, declarations or imports decides a result;
- a clause exists because of one report; a peephole repairs what an earlier stage writes;
- a limit (20, 64, 150) changes behaviour without a word;
- you wrote or thought "for now", "except when", "special case", "workaround", "legacy".

### V. Right, or refuse
The compiler never guesses. For every input it gives one of three things: the correct result; a
diagnostic at the cause, in the words of the language (the user's error); an internal error that names
the stage and the place (ours). There is no fourth: no default value, no best effort, no silence.
The same input gives the same bytes. A feature or a target that is not whole is not offered.

You have broken it when:
- a match on a type of the compiler ends in `_ => something`;
- `0`, `""`, unit, "the first one" or "unknown" stands for what was not found;
- an error is swallowed, or reported a second time by what followed from it;
- the program tests at run time what the compiler knew;
- something builds and may run wrong; the output depends on the machine, an order, or the time.

### VI. Each problem is solved once, in general, and used everywhere
The compiler has few real problems: visit a tree, reach a fixed point, order a graph, match rows of
patterns, find a name, make two types equal, choose an instruction, lay bytes out. Each is solved
**once**, by a part that knows nothing of who uses it. What differs between its uses is handed to it:
a type, a function, or data. Nothing else.
When a second place has the problem, it uses the part. If the part is not general enough, the part is
made more general in that change. It is not copied, and it is not given a flag that says who is
calling.
General means the problem is stated without the words of its user. It does not mean more options.
The parts stand on three levels, and a call goes down only: algorithms and structures that know
nothing of Ridgun; the types of the language with their operations, which know nothing of a stage; the
functions of a stage. A part lives on the lowest level that can hold it.
So one job has one path. A new way replaces the old one in the same change. No option, flag or
variable of the environment changes what is built. What nothing reaches is deleted. A comment says
what is true now; history is in git.

You have broken it when:
- there is a twin (plain and tail, row and column, x86 and ARM64), a copy with one line changed, a
  second recursion over the same tree, a second loop "until nothing changes" written by hand;
- a shared function takes a flag or a mode that tells it which caller it serves;
- a general part names a stage, a target, or a word of the language;
- a stage holds its own version of what another stage already has;
- the old and the new are both alive "until the new one is proven"; a function only a test calls;
- the code is larger than what it replaced and you cannot say why in one sentence.

### VII. The joining is the design
A function either joins other functions or computes on data. Never both. Joining takes one of a few
shapes (line, each, fold, choose, until stable, walk), and the shapes are themselves general parts.
A function that belongs to one place is called from that place. A function that many places call is a
general part of law VI, and stands below them. So the calls of a stage are a tree that rests on the
general parts, cut only at the declared knots where a tree of the language is read.
Data passes by arguments and results only, and a function is given what it reads.
The joining of a stage stands in one file. It is **designed**, with the types, before any body is
written, and it is what is judged. It is not grown by whoever needs one more call.

You have broken it when:
- a test, a literal or a calculation sits between two calls;
- a function exists only to pass a tuple along (`finish …`, `… step`, `… cont`);
- a record grows a field "for later" and travels everywhere; a function reads what it was not given;
- a function reaches sideways into the helper of another place;
- you add a call that the tree of the stage does not have.

## The way
Before writing anything:
1. **What does the requirement say?** (FR, ADR.) If nothing says it, write that first.
2. **Which stage owns it, and which type holds the fact?** (II, III.) If no type can hold it, the type
   changes first (I).
3. **Which general part already solves this problem?** (VI.) Use it. If it is not general enough,
   make it so. Write a new part only for a problem the compiler does not have yet.
4. **Which function of the tree is it?** (VII.) If none, the design of the stage changes first, in a
   session whose task is the design, and that change is judged by the questions below.
5. **Write its test:** values in, values out.
6. **Write the function.**

When a fault is reported: reproduce it small; dump the stages; find the **first** whose output is
wrong; say whether its code breaks its rule, or its type cannot say what is needed; repair that; keep
the case as a test of that stage.

## The judge
Seven questions for every change. One "no", and it is not done.
1. Is it right for the input nobody thought of — or does it refuse? (V)
2. Where does each fact in it live, and is that the only place? (III)
3. Does any line know a name, a case or an order? (IV)
4. Could a difference here be data in place of code? (I, IV)
5. Is each problem in it solved by the one general part for that problem — and is any new part
   stated without the words of its user? Is there now one path? (VI)
6. Can the joining be read, and judged, without reading a body? (VII)
7. Would the compiler be better, and no larger than it must be, if every part were written like this?

## When the stone does not answer
Stop. Write down the case and the laws that pull apart. Ask the owner. Do not decide by adding code.
A question costs a minute. A clause costs for years.

## Under the stone
| File | What it adds | Its force |
|---|---|---|
| `01-rules.md` | The laws spelled out as rules that can be answered with yes or no, the protocols, the checks. No limit of size | Each rule states a law; none is set aside |
| `02-architecture.md`, `03-data.md` | The stages and their types (laws I and II made concrete) | The design; changed with an ADR |
| `04` – `07` | The algorithm of each stage | The design |
| `09-composition.md`, `10` – `16`, `form/` | Laws VI and VII made concrete: the general parts and who uses them, the levels, the shapes; every stage worked out to the function, its joining compiled | The design |
| `08-migration.md` | The order of work | The plan |
| `00-audit.md` | What happens without the stone | The evidence |
