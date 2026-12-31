# front/check: function reference

Stages 5 and 6 (design 05, 11, 12): N to T. Stage 5 types every function by equations solved in the order of the components of the calls (callees first), each unknown fixed where it is fixed or said at its place; stage 6 checks T: the cover of every choice, the safety of the lines of `||`, the rules of tensors and processors, and the rules of `--strict` (on S and on T). `compose` is the wiring; every other file computes.

## `lib/front/check/compose.ridgun` (437 lines)

| Function or type | Line | What it does |
|---|---|---|
| `Typing` | 47 | What typing a function reads beside it: what is known of the program, how its names are written, what T asks of the rows, and which calls are contractions. |
| `type program` | 50 | The typed core of every function, with what each said. |
| `functions typed` | 57 | — |
| `first typing` | 61 | A function typed for any type of its variables. What a call that waits for the copies leaves untold is not said here: each copy tells it. |
| `function solved` | 68 | The solution of a function, up to its last steps. |
| `function typed` | 81 | T of a function under a symbol, its own or that of a copy, from its solution. `untold`: something of it is not known, and is not said here. What typing a function says is said in that function: a type error names it (ADR-0035 point 5). |
| `copies typed` | 92 | The functions that ask copies and the copies, each reached once from the functions that ask and are none, then what is said, once. A program with no call that waits has none, and nothing is done for it. The solution up to the last steps is found once more for each function concerned, and serves all its copies: kept from the first typing, those of every function of the program would stand at one time. |
| `copy typed` | 106 | One of them: its solution begun for its types, the copies its calls ask given their rows, then T, whose calls name those copies. A copy was read when the function it is of was. |
| `copy written` | 118 | — |
| `check program` | 133 | What the checks say of the program, and what each function does: the marks first, then each check asks T and the marks, and changes nothing. The texts of the files name a local by the word written where it is bound. A function whose signature was read in error is not checked: its error is said where the signature is, and what a check would say of it rests on that reading. |
| `strict program` | 152 | The strict rules (12), over the files that no library brought, in two entries, as each reads another data: how the files are written (S), asked while the trees stand, and what the lines of the functions drop (T, with the facts of the checks). |
| `strict values` | 159 | What strict mode says of the values dropped in the functions of the project. |
| `function faults` | 167 | The faults of one typed function: its match and variant faults followed by its idle lines. |
| `solved` | 181 | The constraints `cs` are all woken at the start, each at its node, so the first time one is met and every other time go by one order (`woken put`): what a value is, and all that follows from it, is known before a use further on is met. Met in a line of their own first, a use told a name its type while the value still waited, and the fault was said at the value. Then those that compare types the first give (`alike`): they are met when the types the first give are known, so what does not fit is said where the two types meet. The types found are the same in any order; only the constraint that says a fault depends on it. |
| `met last` | 185 | The equations that wait for the others, asked one after another. | 1.1.68.169 |
| `settle` | 190 | Repeats defaulting and releasing of held types until the solver state stops progressing. |
| `defaulted` | 193 | Repeats the flow step and the defaulting step until the solver state stops progressing. |
| `flow` | 196 | Repeats the run step and the release of open choices until the solver state stops progressing. |
| `run` | 199 | Repeats solver rounds until the state stops progressing. |

## `lib/front/check/cover.ridgun` (304 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `MatchKind` | 26 | Which written form a match is. |
| type `Naming` | 29 | How what cover says names things: a symbol, a local of the function, the function. |
| `match faults` | 35 | What cover says of one function. The clauses written for one processor (`on x64`, the variants of `arch`, at the places `variants` gives) are the body of that processor, not alternatives of the portable clauses: each is matched alone. |
| `written for all` | 38 | Removes from clause matches the arms that lie inside the given variant spans, and leaves other matches as they are. |
| `as match` | 46 | A node as a match with its kind, or nothing. The body of a function is the match of its clauses on its parameters (`function of clauses`), of no value when it has none; so that is asked first, and any other match of no value is a block of guards. |
| `local of` | 56 | The local an expression names, if the expression is a local. |
| `check match` | 61 | The faults of one match: the values its arms do not take and the arms that cannot be reached. |
| `written in error` | 76 | A match whose patterns or values hold what could not be read was said where it was read. |
| `missing said` | 82 | A guard block writes `otherwise`, a rule of its form that stage 4 says; the clauses are said at the function, alternatives at the first constructor they write (FR-COMP-046 point 3). |
| `match place` | 88 | The place a match is reported at: the first head of its first alternative row when it is a match of alternatives, otherwise the place of the expression. |
| `row heads` | 95 | The places of the patterns of a row that test a head, outer before inner, left before right. |
| `tested place` | 99 | The place of a pattern that tests a head. |
| `tested parts` | 105 | The parts of a pattern that tests a head; a pattern that tests none has no head inside it. |
| `alternative missing` | 111 | No alternative takes the value a text shows. |
| `missing text` | 116 | The message that says which values or arguments no clause or alternative takes, with the way to fix it. |
| `witnesses text` | 126 | The witnesses written one after another, separated by spaces. |
| `missing` | 133 | Values of the columns that no row takes, one for each column, or nothing (algorithm I). When the first column holds every head of its type, each head is tried with the rows that go on, one for those no row tells apart (`heads alike`); else the rows of a name go on, and the value is a head the column does not hold. |
| `absent or any` | 146 | With no head in the column, any value is missing. |
| `missing of heads` | 151 | The witnesses of values left uncovered when trying each head in turn; the first head that leaves something uncovered gives the answer, none when all are covered. |
| `needless` | 162 | Of the patterns `or` joins, one that takes every value makes the others needless (FR-COMP-038, several patterns for one result, point 6): for each arm with one, its row and the rows of the others. |
| `wide among` | 167 | — |
| `needless said` | 173 | — |
| type `Reached` | 182 | The faults said so far, and the rows before the next arm with no condition, held by head. |
| `useless said` | 184 | The faults of every arm that is never reached: the arms in their order, the rows before each grouped as the walk goes. Why: each arm took the rows before it by a walk of all of them (`rows filter`), and specialised them by a walk again, the square of the arms (FINDINGS E476). |
| `arm seen` | 187 | One arm checked against the rows before it; a row of no condition then joins them (`row put`). |
| `arm reached` | 193 | The fault of one arm when the arms before it already take every value it takes; no fault when it is reached. The arms said with it are the rows of a name before it. |
| `arm place` | 199 | An alternative is said at the first constructor it writes; any other arm where it was written, the place its row carries (`row_at`). Why: the arm was looked up by its number among the arms, with a made-up arm at the start of file 0 for a number that is none (law 5: no default); the row now carries the place of its arm, so no lookup is left. |
| `useless text` | 207 | Where an arm was written: its first pattern, else its condition, else its result. An arm after one that takes every value with no condition is said by that arm: `otherwise`, a name; any other is said with the arms before it. |
| `takes every value` | 212 | Whether every pattern of a row is a name or a wildcard. |
| `after every value` | 217 | After a clause of names, a clause is said as after any clauses that take its values; after an alternative of a name, the name ends the alternatives; after `otherwise`, the block ends. |
| `named in` | 225 | The first local bound by name in a row's patterns, if any. |
| `named pat` | 228 | The local bound by a pattern that is a plain name, if it is one. |
| `first named` | 232 | The place of the first entry of a name, or -1. |
| `after some values` | 236 | The message that says a clause, alternative or guard is never reached because those before it take its values. |
| `pats text` | 252 | The patterns of a row as written: the parameters of a clause one after another, the values of alternatives as the tuple they were. An arm as written: alternatives of several values as a tuple; an alternative of `_` only is `otherwise`, the one way to write it (`/ _ =>` does not compile, FR-COMP-038). |
| `pats written` | 260 | The patterns of a row written as source text and joined by spaces. |
| `is wild` | 263 | Whether a pattern is the wildcard. |
| `useful` | 271 | Whether some value of the columns is taken by the patterns and by none of the rows (algorithm U). A head in the pattern goes on with the rows of that head; several heads try each the column holds, and the rows of a name for one it does not hold; a name tries every head of a closed type the column holds whole, else goes on with the rows of a name. |
| `useful under` | 286 | The same, for the values with head h of a column whose pattern q reads no part of it. |

## `lib/front/check/declarations.ridgun` (294 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `Unions` | 33 | What the rules read: the rows, the signatures, the members of each union by its symbol with the type each holds, the constructors of each type, the catalog, the name of a symbol, and the ways round of the unions that hold themselves. |
| `declaration rules` | 43 | The faults of every declaration of the program. |
| `ctors by type` | 51 | The constructors of each type, in the order of their numbers: read once, so that a rule of one type reads its own constructors and not those of the program. |
| `ctor grouped` | 54 | A constructor put in the group of its type; a symbol that is no constructor is left out. |
| `members by union` | 60 | The members of each union: a constructor of the union that holds a type is one. |
| `member put` | 63 | Adds a member and its first parameter type to the list of its owning union. |
| `union faults` | 71 | The faults of one union: parameters, members with parameters, a member that holds the union itself, and shared constructors. |
| `said at` | 74 | A type-error diagnostic at the place of an expression. |
| `union params` | 78 | A union has no type parameter: a value of it is a value of one of its members. |
| `members with params` | 86 | A member is a type with no parameter: the union could not say which type it holds. |
| `member with params` | 89 | A fault when a union member is a type that takes parameters. |
| `holds itself` | 97 | A union that holds itself through its members has no value: said once for each way round, at the union of it declared first. |
| `RoundsMet` | 107 | The walk of the unions through their members: the unions on the way to the one it is at, the last first; where it stands with each union met; and the ways round found, by the union each is said at. A union is entered once and each member followed once, however many ways lead to it. |
| `UnionMet` | 109 | Where the walk stands with a union: on the way to the one it is at, or walked whole. |
| `union rounds` | 111 | The ways round of the unions that hold themselves, each under the union it is said at: one walk of all the unions. |
| `union entered` | 115 | A union met again on the way to itself closes a way round. |
| `member entered` | 124 | The walk goes on to the type of a member when that is a union. |
| `way since` | 130 | The unions of the way from t on, in their order. |
| `round put` | 137 | A way round under the least of its unions, the one declared first, from it back to it. |
| `split at least` | 144 | A way cut before its least union: what stands before it, and it with the rest. |
| `constructors shared` | 152 | Two constructors a value of the union may be in, of one name and one number of fields: a value keeps only these, so the two could not be told apart (FR-COMP-045 point 6). |
| `ctors standing` | 160 | The constructors a head of the union stands for, each with the type that declares it: itself, or, for a type held whole, those of that type. |
| `own ctors` | 166 | The constructors of a type that are no member, each with that type. |
| `ctor under name` | 170 | The constructors met by what a value of them shows: the name, and the number of fields. |
| `shown as` | 175 | The name of a constructor with its number of fields, the key of `ctor under name`. |
| `type by member` | 179 | The type a member holds, when `k` is a member. |
| `shared with` | 187 | A constructor and one after it of the same name and number of fields, declared by another type. |
| `shared of` | 192 | The diagnostic of a constructor and another of its name and number of fields; none when no other is met |
| `fields of` | 201 | The number of fields of a constructor, from its signature. |
| `members untold` | 209 | A member of a type with no constructor of the program that no test tells (a tensor's `U8`, a type of the runtime): a value of it could not be told from those of another member. A union with one head only tells nothing, so it may hold one. |
| `clauseless rules` | 221 | A function the program declares with its signature and no clause below it: its match has no arm. |
| `clauseless` | 225 | A fault when a function has its signature but no clause. |
| `opaque rules` | 240 | A constructor or a field of an opaque type, used by a function of another module; an `expand type` of it declared in another module. |
| `expanded outside` | 245 | The faults of every expansion of an opaque type outside its module. |
| `expanded here` | 248 | A visibility fault when one constructor expands an opaque type that is private to another module. |
| `private owner` | 257 | The opaque type that owns a constructor or a field, with its module, when the function is in another module. |
| `opaque use` | 265 | The faults of one expression that uses a member of an opaque type from outside its module. |
| `member use` | 280 | A visibility fault when a symbol is a member of an opaque type that is private to another module. |
| `member kind` | 288 | The word for a member: field or constructor. |
| `pat sites` | 293 | A constructor of an opaque type written in a pattern of another module. |
| `pat use` | 296 | The visibility fault of one pattern that uses a member of an opaque type; `pat sites` walks the parts with `p sites`. |

## `lib/front/check/equations.ridgun` (1050 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `Want` | 33 | What the place of a node asks (11 §2): the result of a function, a declared place, an operand of `==` or `!=` (a type, and no size of a tensor), nothing. |
| `read algebras` | 37 | Where each read stands for the algebra of indices (FR-COMP-010 point 2), by its node: under the value of a left side with letters, with the letters of the result; under an operand of `@`, with none; or out of it. One walk of N; stage 5 asks it before the solution and writes it into each read of T after it. |
| `algebra put` | 40 | — |
| `gather put` | 61 | The one place a tensor is read at stands where the read does: what goes over letters there makes the elements read (`t_(x_(i=0..2))`). A read in it that names keep at one element, with no letter left (`x_(k)`), is a number, and its names are names. |
| `read by names` | 68 | — |
| `name alone` | 73 | — |
| `written algebra` | 80 | Where the value of a write at letters stands: under those letters, as that of a tensor made with them; the value of any other write, where the write stands (FINDINGS E544). |
| `operand algebra` | 87 | An operand of `@` stands under the algebra: under that of its product when it has one, else with no letters of a result. |
| `names nothing` | 95 | A read out of the algebra with a letter alone that names nothing: of the type of an error, nothing said of it at stage 5. |
| `lone letter` | 100 | — |
| `all pats` | 109 | The patterns of a node, numbered from 1 in the order of the walk, each before its parts: every pattern (`all pats`), and the patterns the node binds with their numbers (`top pats`). |
| `numbered pats` | 112 | Each pattern of a list with its number, from k in order. |
| `numbered type` | 116 | The type variable of a numbered pattern within a node. |
| `numbered place` | 119 | The place in the equations of a numbered pattern within a node. |
| `signature equations` | 124 | Each parameter's local is its parameter type; a last parameter that takes the rest is a list of it. |
| `body sig` | 132 | The signature as the body sees it: each variable a type written alone made is an unknown of the body (`OfAlone`), for that type stands for any value of it (FR-COMP-013 point 1, ASSUMPTIONS A128); every variable the signature writes is a `TVar`, fixed (05). |
| `body alone` | 138 | The variables of types written alone in the function's signature. |
| `alone key` | 143 | The key of a pair of a key and a flag. |
| `alone vars` | 146 | The variables of a signature that have no name in its written form, as a map. |
| `alone opened` | 152 | A signature whose unnamed variables are replaced by their own metavariables. |
| `alone rest` | 157 | Replaces the unnamed variables in an optional type. |
| `alone put` | 162 | Replaces the unnamed variables in a type, at every level. |
| `alone dim` | 172 | Replaces an unnamed dimension variable by its own metavariable. |
| `fn sig` | 180 | The signature of a function when it has exactly one, none otherwise. |
| `param equations` | 185 | The equations that tie each parameter local to its type from the signature; a last local takes the list of the rest type. |
| `sig result` | 193 | What the body of a function is wanted as: its result. |
| `kid wants` | 205 | In the order of `n kids`: the value parts get the node's own want; an operand of a call with one candidate gets that parameter; the body of a lambda wanted as a function gets `Returned` its result; a condition `Bool`; an index, a size and the setting of a scope `Int`; the value of a field of a record built the field's type; every other part is `Free`. |
| `call wants` | 230 | — |
| `operand asks` | 236 | What an operand of declaration s asks, whose parameter is of type t. |
| `one call wants` | 242 | An operand of a call with one candidate gets that parameter; else nothing is wanted of it. |
| `lambda want` | 249 | What the body of a lambda is wanted to return, from the wanted function type. |
| `arm wants` | 254 | What the parts of an arm are wanted to be: a Bool for its condition when it has one, then the wanted result. |
| `axis wants` | 258 | The wants of the parts of every axis. |
| `axis want` | 261 | The wants of the parts of one axis: free for each index or bound that is written. |
| `tensor wants` | 267 | What each part of a tensor form is wanted to be: free for a literal, Int for sizes, and the stored type for the filling value. |
| `stored as` | 275 | The number a value stored in a tensor of an element type is given as: `Int` for a whole number of any width (FR-COMP-031 point 4), else the element type itself. |
| `stored one` | 278 | The stored type paired with an element type when it matches, otherwise the accumulator. |
| `value equations` | 286 | A node with value parts: equal to what is wanted, or, when nothing is, to each value part. A node with none and wanted: a value of its type where the type wanted is asked. |
| `mutable equations` | 300 | A local that is set holds several values, the first and each one set: its type is where they meet. One never set again is its one value. |
| `mutable given` | 305 | — |
| `may mean` | 312 | The nodes a node may stand for: the two readings of one the types decide, else the node itself. |
| `mutable equation` | 317 | — |
| `kind equations` | 322 | The equations of one node by its kind: literals, names, calls, lambdas, lets, matches, tuples, lists, records, tensors, scopes and the rest. |
| `scope equations` | 361 | A quota whose value is made of two constructors: the one that holds the body's value, and the one with nothing (ASSUMPTIONS A127). |
| `wraps kind` | 368 | The scope kind of a triple of a kind and two callees. |
| `scope body want` | 371 | What the body of a scope is wanted to be: the same want for plain scopes, free for scopes that wrap. |
| `literal equations` | 376 | The equations of a literal: a whole or a real number, a character or a string. |
| `map asked` | 388 | A call of a map that has its collection, its function and what it folds from among its operands: it waits on whether the collection is a tensor. Nothing for any other call, which is a choice of its declarations. |
| `map makes` | 402 | What a map makes, by its row; nothing for a fold whose call has no first value. |
| `call equations` | 410 | — |
| `what gave` | 425 | What gives the function of an application. |
| `call asks` | 430 | How a call asks its callee: as an operation on elements when one of its operands is read at letters. | 1.1.68.175 |
| `operation reads` | 435 | The reads at letters an operation on elements takes (`letter reads`); none of any other call. |
| `reads taken` | 440 | — |
| `is scalar` | 445 | Whether a call may be of an operation on elements: a row of the table of scalar operations. |
| `operation sized` | 448 | The constraint that tells that shape from the operands (`OnLetters`). |
| `map of` | 454 | The map of the registry a callee is, with its `Mapping`, if it is one. |
| `marks of` | 462 | Which axes kept of the collection of a map are gone along: of a subscript, each but those written after `arg` (FR-COMP-010 point 3); none is said of a collection with no subscript, nor of a diagonal, which is a tensor of its own. |
| `axis gone` | 470 | One axis of the collection of a map: none for an index; gone along for `*`, a range or a running letter; not for a place left empty. |
| `value letters` | 483 | The letters of the axes of the value of a left side with letters, in their order (FR-COMP-010 point 2): of a read, those of the axes it keeps; of an operation, those of its read with the most letters, whose axes an element-wise expression has (FR-COMP-031 point 2); none for another value, or a read that keeps an axis with no letter. |
| `lettered reads` | 486 | The letters of every read at its letters that makes a value: under an operation and a width; a read is a leaf. |
| `lettered here` | 490 | The letters of a read at its letters. |
| `lettered kids` | 499 | The nodes under a node that make its value, where reads at letters are looked for: the operands of an operation, a width, and the tensor meaning of a name a left side with letters binds (the one kept when its value is a tensor, the only case its letters are read in); a read is a leaf. |
| `over letters` | 508 | Whether a value goes over the elements of a tensor: a read that keeps axes by their letters, an operation on elements of one, or a read at the places one gives. A product goes over none: what it gives is a number or a tensor of its own. |
| `kept letters` | 518 | The letters of the axes a read keeps, when each has one, each once. |
| `letter reads` | 533 | The reads at letters a value makes, each with its letters and its type, through the operations on elements it is made of: the axes read at one letter have one size (FR-COMP-031 point 2), and a read has the type of its tensor before any operation on it is solved, so the sizes of its letters do not wait for the order the constraints are solved in. Those of every node of a function are found once, from the leaves up, and an operation holds those of its operands as they are (`LettersOf`), so a call nested n deep costs n, not n times n. |
| `reads under` | 538 | The reads at letters of every node of e, put into the table after those of the nodes under it; a node that makes none has no row. |
| `reads made` | 546 | The reads at letters node v makes, from those of the nodes under it. |
| `operand reads` | 557 | The reads at letters of node v, found by `letter reads`. |
| `write access` | 564 | How a write takes its value. A value at letters written at letters is a tensor whose axes are its own letters, in their order, which need not be those of the write (`a_ij = b_ji`): the write joins its element only, and its sizes are joined by letter (`write sized`). Any other value is joined whole. |
| `write sized` | 572 | A write at letters of a value at letters: the tensor written and the value have the sizes of their letters as the operands of one operation; the write gives unit, so no type is given sizes. |
| `letters of axes` | 578 | The letter of each axis of a read, when every axis is kept by one. |
| `whole of` | 589 | The whole tensor the collection of a map is read from: the tensor of a subscript that names each letter once, else itself. |
| `picked size` | 598 | A group picked by positions written in a list has as many elements as the list: its size is the one fact of the type that the node holds and the row does not. The element is the unknown of slot 1 of the call, a slot no candidate of a call takes. |
| `picked by` | 602 | The size equation for a call to a symbol that picks its argument list, when the argument is a literal list. |
| `picked from` | 607 | The equation that gives a node the tensor type of the literal list in its argument, sized by its length. |
| `regrouped size` | 615 | A group seen at another width (`regroups of`) keeps the bytes of the group it takes: the size of the group it gives is said once that of its argument is known (`Regroup`). |
| `field syms` | 621 | The symbols a field reference may be. |
| `way equations` | 628 | The patterns of each way to take an arm, side by side, each of the type of its scrutinee, the scrutinees taken again for each way; one pattern over several scrutinees is of the tuple of them (the binding of a sequence, `(s)`); a condition is wanted as `Bool` above. |
| `arm scrutinees` | 634 | The types of the matched expressions of a match, joined as one tuple when the first pattern stands for several. |
| `pair arm` | 639 | The equations that tie each numbered pattern to the type of its matched expression. |
| `pair binds` | 644 | The pattern of each `//` line is of the type of its value. |
| `update equations` | 650 | Each field changed is one of the fields its name may be, of the record's type; the choice is at place j of the node, unknown 0, for field j counted from 1. |
| `list equations` | 658 | The elements of a list are of one type, unknown 0 of the node. |
| `read equations` | 668 | A tensor read along its axes: the tensor has a dimension for each axis written (`axis dims`: one unknown size for each of a list, unknown j of the node for the j-th, from 1) and elements of unknown type, unknown 0; what the read gives is decided by the types of its indices (`Read`). `t_` keeps every axis: the value is the tensor. A write is a read whose value is the one written. |
| `write equations` | 671 | — |
| `access equations` | 674 | The equations of a read or a write of a tensor at indices: the shape of the whole, the indices and the ranges. |
| `axis dims` | 681 | A fresh dimension metavariable for every axis. |
| `size made` | 687 | The size of an axis of a tensor made: the number written, else a size known when the program runs, which no type joined to it makes known. |
| `indices of` | 693 | The index of every axis: the type of the expression for a position; for an axis kept whole, nothing of its own (the axis it reads gives its size, `axes left`); for a range, its own size (`range size`). |
| `index joined` | 699 | The indices so far, the last first, and the place of the axis each letter kept first, with one axis more. |
| `index of axis` | 711 | What one axis is taken at. |
| `index again` | 719 | An index kept by a letter that keeps the axis at place k already. |
| `kept letter` | 725 | The letter an axis is kept by. |
| `kept again` | 732 | Whether a letter keeps two axes of a read or a write. |
| `range size` | 740 | The size of the axis a range keeps: b - a when both ends are numbers written, else a size known when the program runs; never the size of the axis it reads (FR-COMP-010 point 2; FINDINGS E538). |
| `range equations` | 746 | The ends of a range are numbers. |
| `range equation` | 749 | The equations that make the bounds of a range of an axis Int. |
| `tensor equations` | 758 | A tensor made: a literal of the sizes written, its parts its elements of one type; zeros or a value filling a tensor of the element type written, one unknown size for each size given. |
| `node pat equations` | 779 | For each pattern of a node, the rule of its kind; a constructor pattern chooses its constructor as a call does, its parts equal to the parameters. A constructor or a literal may be of a member of the type matched (ADR-0039 rule 5); a literal's own type is unknown 0 of its place. A shape pattern takes a tensor of its elements of any number of dimensions, for it chooses by them when the program runs (FR-COMP-020: clauses by rank); its sizes are numbers. |
| `names bound` | 786 | The patterns of a node, each with whether it is the first that binds its local; and those that bind it again, with the local: a name that several patterns joined by `or` give is one local. |
| `name counted` | 791 | — |
| `same name equations` | 799 | A name that several patterns joined by `or` give has one type (FR-COMP-038, several patterns for one result, point 4). They come after the equations of every node, so what is said is the name, when the pattern itself has the type of its value. |
| `names again` | 802 | — |
| `n pat local` | 809 | The local a pattern binds itself. |
| `as type` | 821 | The type of the local of an `As` at place k: the value matched; for a shape pattern (place k + 1), a tensor of its kind and elements whose rank is the number of sizes the pattern writes, each an unknown size of its own (`rank sizes`). |
| `rank sizes` | 827 | One unknown size (`DimMeta`, `Within n k j`) for each size a shape pattern at place k writes. |
| `pat equations` | 832 | The equations of one numbered pattern: wildcards, names, literals, constructors, tuples, lists, as-patterns, tensors and errors. |
| `local equation` | 857 | What the first pattern that binds a local says of its type. |
| `cons equations` | 861 | The equations of a head and tail pattern: the head is an element of the list type and the tail has the list type. |
| `node sites` | 869 | Each place of a node and of its patterns, with the span written there, for the diagnostics, and its type, which must be known at the end (`free at`). A place a node asks for has the span of the node (`said at`). |
| `pat site` | 872 | The place written and the type of one pattern, put in the table. |
| `contraction called` | 876 | Whether a call is one of `@`, the product of the algebra of indices. |
| `signed letters` | 880 | The letters written for the variables of the function's signature, by number, for what is said. |
| `variables signed` | 886 | How many variables the signature of a function has. |
| `letter put` | 891 | — |
| `node equations` | 896 | A name of two meanings waits on the type of its local, and holds the constraints of each meaning until it is known (FR-COMP-031 point 16; ASSUMPTIONS A158). |
| `meaning held` | 908 | One meaning of a name, held: its constraints, the places of its nodes, what reading it said. |
| `spanned nodes` | 915 | The nodes whose places are known at once: every node but those of a meaning of a name, whose places are known when that meaning is kept. |
| `spanned kids` | 919 | The nodes under a node whose places are known at once: none under a meaning of a name. |
| `meaning equations` | 925 | The constraints of one meaning of a name: the node is it, and what each of its nodes must hold. |
| `fn sites` | 932 | The places of every node and pattern, of every local, and of every variable of a type written alone in the signature, with their spans and their types. |
| `own site` | 939 | A place with an unknown of its own and none written for it: it stands where the body does. |

## `lib/front/check/marks.ridgun` (336 lines)

| Function or type | Line | What it does |
|---|---|---|
| `program facts` | 33 | The marks of every function of the program, found component by component over the call graph. |
| `lines askers` | 51 | A line asks what the functions called in its function do. And where the lines of a function ask something of the functions it is given, those who call it are asked what they give, and so on from one that gives on a function of its own: these are the askers. The deeds asked are those of everything they reach. |
| `nodes led` | 59 | Everything some nodes lead to, themselves among it. |
| `givers of` | 63 | Who calls a function that is given functions: what its lines ask is asked of what they give. |
| `takes function` | 68 | — |
| `Gifts` | 76 | The deeds go from a function up to its callers. This goes the other way: of each asker, which parameters are given, at some call of the program, a function that touches the outside. A caller that gives on its own parameter gives what that one is given, so the table is settled from the callers to the called: the parts of the graph in the order opposite to that of the deeds. Every caller of an asker that takes a function is an asker, so no call is missed. The row of a function is what its own calls give; what it is given is read in the rows of its callers. |
| `params given` | 78 | — |
| `gifts size` | 85 | — |
| `offered given` | 89 | The table before any call is read. Files with no `main` are no program: who calls their functions is not among them, so each may be given anything. |
| `gifts marked` | 97 | Function k is given what the calls of its callers give it, and with that its row says what its own calls give to the askers they call. |
| `caller gives` | 108 | The parameters of function k at which caller c gives it what touches the outside. |
| `gift put` | 114 | A call gives a function what touches the outside at these parameters. |
| `outsides given` | 119 | The asker a node names, with its parameters given there what touches the outside. One taken as a value is called where nobody sees what it is given: all of its parameters that take a function. |
| `args given` | 125 | — |
| `outside given` | 130 | — |
| `functions taken` | 136 | The parameters of a function that take one, by their places. |
| `params noted` | 139 | — |
| `begun deeds` | 147 | The facts with nothing found yet of what each function asked does, so that a call of one is told from a call of a row. |
| `deed marked` | 153 | The deed of the function at place k: what its body does, joined with what it had. |
| `step waits` | 163 | For each node of f that makes an agent, whether its step may wait: the marks of the nodes of the step joined, by the rule of `node marks` (a function it names or calls, a row it calls). |
| `agent kinds` | 168 | — |
| `maker sym` | 171 | — |
| `steps waiting` | 176 | — |
| `node waits put` | 181 | — |
| `value marks` | 185 | What a value does where it runs: the marks of its nodes joined. |
| `component size` | 190 | How much is found of the functions of one component, by their places in the call graph, and by the size of what is found of one: the measure that ends the settling. |
| `set size` | 193 | The number of things a mark set records: one for each of acts and waits. |
| `mark function` | 199 | The facts for the function at place k: what its own body does, joined with what it had. The places of the parameters (`param locals`) are read once, before the walk of the body. Why: read inside the function given to the walk, they were read again at each node, a fold over every arm each time, a square in the arms of a body (FINDINGS E476). |
| `joined` | 209 | Two marks together: acts or waits when either does. |
| `both deeds` | 212 | — |
| `deed read` | 218 | What a function touches, what its value holds and what it asks of the functions given, as its caller sees them. |
| `node marks` | 227 | What one node of a body does by itself. A function value the build does not know (a call of a value, a local that holds a function) may act and may wait: the build proves a function does not wait, it never takes it as given. |
| `call marks` | 239 | A call: of a function of the program, its marks; of a row of the registry, its columns. |
| `taken marks` | 246 | A function taken as a value: it may be called where it goes, so its own marks count. |
| `idle lines` | 254 | A line of a block before its last one, with `-> ()` or without, that gives a value (not `()`): when nothing in it acts, it does nothing at all. |
| `as dropped` | 258 | The expression whose value a line throws away, if the expression is a sequence that starts with such a line. |
| `idle line` | 267 | A fault for a line that gives a value that nothing uses and does nothing else, unless it is an error, a unit value, or acts somewhere. |
| `untold lines` | 280 | A line, the last or not, with no `-> ()` after it, whose value is of a type the registry says a line does not leave with no word (`Result`). One that does nothing at all is said as that, for `-> ()` would not mend it: a line before the last by `idle lines`, the last one here, where the value goes because the function gives nothing. |
| `idle answer` | 288 | A last line whose value tells what failed and which does nothing. |
| `value let go` | 295 | The value a place that takes nothing lets go: the last line of a function that gives `()`, or of one of its arms. A group of `\|\|` lines that ends there leaves what its lines give, so the line is the group, whose lines may act. |
| `under let go` | 302 | The nodes under one, where other values are let go: what a group leaves is said once, of the group. |
| `untold line` | 308 | The one message of a line whose value tells what failed, when the line does something. |
| `untold text` | 315 | What it says: the call, the type, and the two ways to write the line. |
| `told ctors` | 323 | The constructors of a type whose value a line does not leave with no word, each once; none for any other type. The value of a group of `\|\|` lines is a tuple, one part for each line, and to leave it is to leave each part. |
| `type spelled` | 332 | The word by which the registry knows a type; none for one a source declares. |

## `lib/front/check/matrix.ridgun` (389 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `Row` | 33 | A row: the patterns still to test, whether its arm has a condition (a condition takes nothing for cover: only an arm with none covers), the number of its arm, and where the arm was written, where a fault of the arm is said. |
| type `Head` | 40 | What a pattern tests first: a constructor with the number of its parts, a tuple of n, the two shapes of a list, a literal, a tensor of a rank (a tensor pattern that writes no size takes every tensor; a tensor type that writes its sizes has that one rank, FR-COMP-046 point 2). `HeadAmong`: a value of any of the constructors given, each with the number of its parts, of which the pattern reads no part (`TPAmong`): the rows of it stand under each of them. `HeadAmong`: a value of any of the constructors given, each with the number of its parts, of which the pattern reads no part (`TPAmong`): the rows of it stand under each of them. |
| type `Universe` | 44 | The values of a type: a closed set of heads, or an open one (literals, ranks of tensors, a variable of the signature) that only a row of names covers. |
| `CtorIs` | 48 | What a constructor is: a member of a union, with the type it holds, or a constructor with its number of parts. |
| type `Catalog` | 54 | What the matrix knows of the types of the program: the constructors each type declares (last first), each with what it is; the same by the number of the constructor; the type of lists; the types whose values one test tells whole, each with what tells it; and the heads of each type, worked out once from the rest (`catalog made`), for every pattern of the type reads them. |
| `TypeHeads` | 63 | The heads of a type, each with the number of its parts; the one that stands for a type held whole, by the number of that type; and whether the type has members. |
| type `Grouped` | 70 | The rows by the head of their first column: for each head the rows that have it with their places, the rows of a name with theirs, the heads in the order of the rows. Why: cover and the lowering take the rows of every head of a column in turn, and a walk of every row for each head cost n times n (FINDINGS E476); held by head, a column of n heads and n rows costs n log n. Why not a table rebuilt by each reader: `specialise` and `default` are the one place that reads a column (design 09, 12, 13), so the groups are made where they are read. |
| type `Witness` | 73 | A value no row takes, written as a pattern. |
| `plain pat` | 160 | ── Patterns by head ── A pattern written with members, or with a constructor a member reaches, as a pattern of the heads of the type matched, its parts so too. |
| `seated` | 169 | — |
| `seated among` | 180 | A plain pattern as a pattern of a union, hs the heads that stand for the types it holds. A member read by its constructors is the pattern of the value it holds; when that writes no head, it takes every head of the member's type (`TPAmong`). Any other member is the head that stands for its type. A constructor of a type one test tells whole (`True`) is read in the member that holds that type. |
| `seat of ctor` | 195 | The head that stands for a constructor: itself, or, for a member, the one of the type it holds. |
| `member with` | 204 | The head that stands for the type of constructor c, a type one test tells whole, with that type; none when c is of no such type. |
| `member seat` | 210 | The head that stands for a type one test tells whole, the first found. |
| `kind of heads` | 217 | What tells a value of any of these heads from the other values of its union. |
| `kind of type` | 227 | — |
| `head of` | 235 | The head a pattern shows: a literal, constructor, tuple, cons, empty list or rank, and none for names, wildcards and errors. |
| `arity of` | 249 | The number of parts a head has. |
| `by head` | 259 | The rows of a column grouped once, in their order (`row put`). |
| `row put` | 263 | A row of several heads stands under each of them. |
| `row under` | 269 | — |
| `ctors of head` | 275 | The constructors a head stands for, each with its number of parts. |
| `heads among` | 281 | — |
| `HeadsAlike` | 288 | The heads of a column told as one: a head some row writes is alone; heads that rows only take among others are one as long as the same rows take them, so what goes on with one goes on with all. The first stands for them; the places of the rows that take them, none for a head a row writes. |
| `heads alike` | 290 | — |
| `led alike` | 298 | The heads the same rows take, told once: at the first of them. |
| `rows order` | 304 | The order of the table of the heads by the rows that take them. |
| `head written` | 308 | Whether the pattern of some row of the column is the head itself. |
| `rows taking` | 311 | — |
| `rows of head` | 314 | — |
| `head held` | 318 | Whether a row of the column has the head, in log n. |
| `head order` | 323 | The order of the heads, for the table of the groups: by kind, then by what each kind holds. Which of two heads is first (common/map, `number order`); 0 where they are one head. |
| `named order` | 334 | Two constructors with the number of their parts. |
| `head rank` | 337 | The kind of a head, as a number. |
| `literal order` | 346 | — |
| `literal rank` | 354 | The kind of a literal, as a number. |
| `rows by place` | 362 | Two lists of rows with their places, each in the order of its places, as one in that order: the rows of a head and the rows of a name, as they were written. |
| `row of place` | 369 | The row of a row with its place. |
| `specialise` | 377 | ── Specialise and default ── The rows that go on when the first column holds the head: a row with that head gives its parts as new columns; a row of a name, or of several heads with this one, gives a name for each part; a row with another head stops. Only the rows of the head and the rows of a name are read, in the order of their places. |
| `row special` | 380 | The row for the specialised matrix of a head: parts open into columns when the head matches, a name turns into wildcards, other heads drop the row. |
| `parts unread` | 389 | A name for each part of a head, for a pattern that reads none of them. |
| `default rows` | 394 | The rows that go on when the first column holds a value no head of the column names: the rows of a name, without that column, read from the groups. |
| `row default` | 397 | The row for the default matrix: kept without its first column when it starts with a name or wildcard, dropped otherwise. |
| `part types` | 405 | The types of the parts of a head, read from the first row whose pattern is it; a head no row writes has its parts read by none. |
| `first head` | 410 | The head of the first pattern of a row, if any. |
| `universe` | 415 | The heads that make up a type: closed with all its constructors for lists, unions, tuples and fixed-rank tensors, open for every other type. |
| `leaves` | 80 | The constructors of a type, in the order they were declared; a member is one, of one part. |
| `catalog made` | 87 | The catalog of the constructors each type declares, the type of lists and the types one test tells whole. |
| `heads entered` | 96 | The heads of a type, after those of the unions its members hold: each is made once and read by every union over it. A type on the way has none yet, so a union that holds itself, which stage 6 refuses, ends. |
| `heads under` | 105 | The heads made of the union a constructor holds, when it holds one. |
| `variant heads` | 111 | The heads a constructor of a type gives it: those of the union it holds, else itself. |
| `head stands` | 120 | What a head stands for, by its number: the type a member holds, else the constructor itself. Two members of one type are one head. |
| `seat put` | 126 | A head that is a member stands for the type it holds. |
| `held in member` | 132 | The type a constructor holds, when it is a member of a union. |
| `holds value` | 137 | Whether a constructor is a member of a union, which holds a value of a type. |
| `ctor width` | 142 | The parts of a block of a constructor; the one value a member holds is its one part. |
| `opens in union` | 147 | Whether a union reads a type by its constructors: it has some, and no one test tells it whole. |
| `holds members` | 150 | — |
| `absent` | 427 | A head of a closed set that the column does not hold (`head held`); for an open set, a literal or a rank that no head of the column is. |
| `literals of head` | 436 | — |
| `ranks of head` | 441 | — |
| `absent literal` | 448 | A literal of the kind of those written that none of them is: the least whole number from 0, a text of letters `a` as long as none written. |
| `int of` | 455 | The whole number of a head that is an Int literal, as a list of at most one. |
| `text of` | 461 | The text of a head that is a text or raw literal, as a list of at most one. |
| `numbers held` | 468 | The whole numbers written, put in a table. Why: `free number` looked each number up in a list, the square of the literals of a column. |
| `texts held` | 471 | The texts written, put in a table. |
| `free number` | 474 | The first whole number from the given one up that is not in the table. |
| `free text` | 479 | The text, with letters a added until it is not in the table. |
| `witness of head` | 485 | The value of a head with the values of its parts. |
| `witness text` | 500 | A value no row takes, as a pattern: a constructor with parts in parentheses, a tuple, the parts of a list joined by `:`, a tensor of a rank with `_` for its element and each dimension. A value in a member is written as the value it holds, the first constructor of the member's type when any of its values is (ADR-0039). |
| `tail text` | 512 | The text of a list witness written with colons between its parts. |
| `held witness` | 517 | What a member holds, when any value of it is missing: the first constructor of its type. |
| `arm rows` | 527 | The rows of the arms of a match of n values: one for each way to take each arm, in the order they are tried, numbered so. |
| `arm row` | 530 | The row of the coverage matrix for one arm: its patterns as plain patterns, whether it has a condition, and its number. |
| `catalog of` | 536 | What the matrix knows of the types: the variants each type declares, the parts of each, what each member of a union holds, the type of lists, and what tells whole the values of a type the registry holds as a word or a block of its own. |
| `kinds of types` | 540 | — |
| `kind of row type` | 546 | What tells the values of a type of the registry when the program runs; nothing for one that is no type of plain values (`plain types`). |
| `type told` | 555 | — |
| `variants by type` | 562 | The constructors of each type, in the order of their rows, each with what its signature says it is: an `expand type` names its type, and the owner stage 3d found is the one that holds. A constructor with no signature was said in stage 3d, and the program is refused. |
| `variant of type` | 565 | — |
| `ctor told` | 572 | A constructor by its parts: a member of a union has one, the value it holds. |

## `lib/front/check/processors.ridgun` (285 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `Groups` | 29 | The words of the elements of a group, as the symbols of their types, each with its bits. |
| `arch faults` | 32 | The faults of the processor operations of the program. |
| `group typed` | 37 | A word of the elements of a group as the symbol of its type, with its bits, when the program has the type. |
| `int type of` | 43 | The type of whole numbers, by the word the registry has for it. |
| `arch rule` | 48 | The faults of one function when it is a processor operation: its signature, its portable form, its variants and its instructions. |
| `operation said` | 56 | The words that name a processor operation in a message. |
| `signature faults` | 60 | A fault when a processor operation has a parameter that is not a group or an Int, or a result that is not a group. |
| `is operand` | 68 | A parameter: an `Int`, a group, or a table: a tensor of more than 64 elements, or of rows of 1 to 64 elements. |
| `is group shape` | 73 | Whether dimensions are a group: one dimension of at least one, or a table of groups of at most the most elements. |
| `is result` | 79 | A result: a group, or several side by side. |
| `group lanes` | 85 | The lanes of a group, a tensor of one axis of a word of groups: how many, and the bits of each. |
| `lane bits` | 92 | The bits of a lane of a tensor of a group element. |
| `is group element` | 98 | Whether a type is one of the element types of a group. |
| `variant faults` | 104 | The faults of a variant of a processor operation: an unknown processor, or a width that is not allowed; each held by `variant N of the function 'f'` (`variant held`, E407). |
| `variant held` | 114 | The holder of a fault of a variant: `variant N of the function 'f'`. |
| `placed variant` | 117 | The variant of a numbered variant. |
| `words said` | 121 | Words as a sentence says them: `a`, `a or b`, `a, b or c`. |
| `portable faults` | 130 | The clauses written without `on` are the operation on every processor: an operation whose clauses are all variants has none, and is said at its declaration (FR-COMP-034). |
| `instruction faults` | 144 | Each call of an instruction: outside every variant it is said; inside one, an instruction the processor of the variant has not is said, and so is each operand that is not an immediate and not a group of as many bytes as the instruction reads (FR-COMP-034 point 9). |
| `instruction fault` | 148 | A fault when a call is a processor instruction written outside every variant; inside one, the faults of `instruction held`. |
| `instruction held` | 166 | An instruction written in variant k: one the processor of the variant has, with its operands as it reads them, and, in a variant `by g`, a form for g groups at once, which the turn of g rows runs (FR-COMP-034 point 6; law 4: no silent limit, so a variant that could never run as written does not build). A variant for a word that names no processor is said by `variant faults`. |
| `operand said` | 180 | What operand j of an instruction is, as its faults begin. |
| `operand fault` | 188 | A fault when operand j of an instruction is not an immediate and not a group of the bytes of its lanes, said at the operand, held by the variant. |
| `builtin of` | 200 | The built-in a symbol is the row of, if it is one. |
| `called instruction` | 205 | The processor instruction a symbol's row of the registry spells, if it is one. |

**Why the operands of an instruction are checked (FR-COMP-034 point 9).** The definition of an instruction reads each operand as its lanes from the first element (back/gen/llvm, `instruction defined`): an operand of fewer bytes would be read past its end. So each operand that is not an immediate is a group of as many bytes as the lanes of the instruction, said at the operand and held by the variant (`operand fault`); the bytes of a group come from the rows of the widths of its elements (`group elements`). An immediate is typed `Int` by the row of the instruction (`operand word`, common/builtins). Not chosen: the size checked when the program runs (a fault that a build can say), the operands of every instruction declared as one type (the row would say what the lanes already say). The bytes of an operand are those its type says (`group bytes`): stage 5 gives each value of group code the size it has (see the size of a group, below, by `unify`). An operand whose type says no size (a group picked by positions held in a name, a tensor of any shape) is refused with its own text (law 5: the instruction would read past a group it cannot measure).

## `lib/front/check/captures.ridgun` (422 lines)

**Why where a function comes from is followed.** The type of a function does not say what it captured, so the safety rule of FR-COMP-037 (points 2 to 5) cannot be asked of types. The check used to read the shape of the argument: a lambda written there, or a name bound to one. A second name, a function that gives the lambda, a list that holds it or a parameter under another name passed it (E601). The sources of a value are one rule for each node of T, settled over the call graph, so no form of writing it is a case of its own.

**Why not the type.** A type that said what a function captured would be right too, and would change the language: every function type written today would have to say it.

**What is kept aside.** An element of a tensor, a `mut` field and what is given to a function not written there are not followed by name: when the program keeps aside, anywhere, a function that captured a value of a mutable type, every function read from there is taken as one. This refuses a program that keeps both kinds and hands one of the others to a thread; it never lets one pass.

| Function or type | Line | What it does |
|---|---|---|
| type `HeldFrom` | 33 | Where a function held by a value may come from. `CapturedHere`: it captured a value of a mutable type. `MakesOne`: it captured none, and a call of it gives one that did. `KeptAside`: read where names are not followed. `FromParam j applied caught`: what parameter j holds, or what a call of it gives when `applied`; `caught` when a function captured it, so that one of a mutable type counts. |
| type `Flow` | 36 | What a function gives, hands to another thread, and keeps aside. |
| type `Flows` | 40 | The flow of each function of the program by its symbol, and whether any of them keeps aside a function that captured a value of a mutable type: then one read from there may be it. |
| type `FlowKinds` | 43 | The rows, the types that hold a `mut` field, and the types that hold a function. |
| type `FlowEnv` | 47 | What the rules read of one function: the kinds of types, the flows of the program, the function, the sources of each of its locals, and the functions written as an argument, by their node. |
| `no flow` | 49 | — |
| `program flows` | 53 | — |
| `changes any` | 58 | — |
| `flows settled` | 61 | — |
| `flow kinds` | 67 | — |
| `carrying leaf` | 72 | What a leaf of a type rests on for holding a function: a function is one, a parameter may be, and a tensor holds what its elements do. |
| `may carry` | 79 | Whether a value of a type may hold a function: one of a type that is a parameter may. |
| `changes held` | 82 | — |
| `component flow` | 85 | — |
| `flow at place` | 88 | — |
| `settled flow` | 95 | The flow of a function as far as it is known: a function not settled yet, or one the program does not write, has let nothing be seen. |
| `flow size` | 100 | — |
| `flow put` | 104 | The flow of the function at place k: what its body does, joined with what it had. |
| `function flow` | 111 | — |
| `flow joined` | 116 | — |
| `sources joined` | 119 | — |
| `sources over` | 122 | — |
| `flow env` | 128 | What each local may hold: each parameter itself, then what every place that binds a local gives it, until none is new. |
| `argued put` | 137 | — |
| `arguments of` | 140 | — |
| `local flowing` | 146 | — |
| `held here` | 152 | What a local may hold: one that was given nothing of a function holds none. |
| `pattern flowing` | 157 | — |
| `node flowing` | 163 | What a node gives to the locals it binds. A function written as an argument is given what the other arguments hold and what it gave before (`given to`); one written anywhere else, any parameter and what was kept aside. |
| `arguments flowing` | 177 | — |
| `argument flowing` | 180 | — |
| `given to` | 187 | What a function given as argument j may be given in its turn: what the other arguments hold, what a call of them gives, and what was kept aside. |
| `anything given` | 192 | — |
| `sources of` | 199 | — |
| `kind sources` | 207 | A name what it was given; a function what it captured; a call what its function gives; a choice what its arms give; an element and a `mut` field, what was kept aside too; any other node, what its parts hold. |
| `held as param` | 226 | A value of a type that is a parameter, read where names are not followed, came from a parameter of the function: nothing else has a value of that type. |
| `holds parameter` | 231 | — |
| `flow of` | 240 | — |
| `makes sources` | 244 | A function that gives a function which captured something. |
| `captured sources` | 250 | What a function written here captured: a local of a mutable type, or what a local holds. |
| `local captured` | 253 | — |
| `source caught` | 258 | — |
| `call sources` | 265 | What a call of the function a node gives may give: nothing when a value of what it gives, or a node that is no function, holds none. |
| `called sources` | 270 | — |
| `is from param` | 276 | — |
| `source applied` | 281 | What is given by a function of this source: one that captured a parameter may give the parameter. |
| `call given` | 290 | What a call gives: what its function gives, with the arguments in the place of the parameters; a row of the registry, what its arguments hold and what a call of them gives. |
| `is registry row` | 295 | — |
| `source given` | 301 | A source of a function called, seen by its caller. |
| `param held` | 308 | Whether a counted place read from no other is owned: a parameter of the function as its position says, one of a join as its place says; any other is made here, with a holder of its own. A parameter of a join that nobody decided is an internal error of the stage (`undecided joins`), so what is read here then builds nothing. |
| `node flow` | 320 | — |
| `called flow` | 331 | — |
| `params given` | 340 | What a function of the program sends or keeps of its parameters: what it sends or keeps of its own is of that function, and is said there. |
| `handed arguments` | 343 | — |
| `row keeps` | 350 | A row that takes a function calls it with what its other arguments hold, and with what it gave before: kept aside when the function is not written there, where its parameters are given them. |
| `is unseen function` | 355 | — |
| `references flow` | 362 | A function of the program given as an argument sends and keeps what it is given there. |
| `argument flow` | 365 | — |
| `reference flow` | 370 | — |
| `given when` | 375 | — |
| `may change` | 382 | Whether a value of these sources may hold a function that captured a value of a mutable type. |

## `lib/front/check/safety.ridgun` (205 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `Safety` | 31 | What the rules read: the rows, the signatures, the flows (`captures`), the name of a symbol and the text of a type and of a local. |
| `thread faults` | 34 | The faults of the rules of mutable values and `idem ::` functions over the functions given, with the flows of every function of the program. |
| `function safety` | 41 | The faults of one function: its `idem ::` fault, then those of every node of its body. |
| `env asked` | 47 | — |
| `node safety` | 53 | The faults one node can have: a `mut` field written wrongly, a call handing a mutable value to another thread, or a parallel block with a branch that takes one or lines that wait in a cycle. |
| `field written` | 67 | The fault when a field set targets a field that is not `mut`, or one declared in another module. |
| `owner said` | 77 | The name of the type that declares a field, or `?` when unknown. |
| `crossing` | 86 | What a call hands to another thread: every argument of a row that crosses, its message of a row that sends one; of a function of the program, what it sends of its parameters. |
| `sent fault` | 91 | — |
| `named faults` | 98 | — |
| `named crossing` | 101 | — |
| `reference fault` | 106 | — |
| `param type` | 113 | The type of the parameter a source names, at the use of a function; the error type, of which nothing is said twice, where the type of the function has no such parameter. |
| `handed fault` | 121 | A value of a mutable type; else one that may hold a function that captured a value of such a type. |
| `captured said` | 133 | What the message names: the local given; the first local a function written there captured that is of a mutable type or may hold one; else what the call that gives the function is of. |
| `call said` | 143 | A call as it is written: the words of its declaration, or the word of a form of the language. |
| `local name` | 148 | The name of a local of a function, as the program writes it. |
| `branch taken` | 152 | The fault when the value of a line of a parallel block reads a local of a mutable type from outside, or one that may hold a function that captured such a value. |
| `par cycles` | 164 | A line waits for the lines whose names its value uses; lines that wait for each other in a cycle never start (12 §6): said once for each cycle, with the names its lines bind. The lines each line waits for and the names each binds are groups by the number of the line: a number that is no line has none. |
| `waited lines` | 172 | The lines whose names the value of a line reads, each once. |
| `cycle said` | 175 | The diagnostic of one cycle of lines of a parallel block, naming the names those lines bind. |
| `signed mut` | 182 | Whether a signature takes or gives a value with a mut field. |
| `idem rule` | 186 | The fault when an `idem ::` function takes or gives a value of a mutable type, or gives a function that captured one. |

**Why a step notes what it woke, and lists it later (`Wake`; FR-COMP-047; FINDINGS E757).** The solver chooses a declaration by trying each candidate on a copy of its solution, and leaves the copy. A try binds the unknown it asks about, which wakes every constraint that waits on it. With the constraints put under their nodes at once, each try cost as many steps as constraints waited, and n operators on one variable cost the square of n. A step now notes in constant time that all of an unknown woke; they are put under their nodes when one is taken, from the solution that was kept. The order they run in is the same: by node, then in the order they woke.

## `lib/front/check/solve.ridgun` (1560 lines)

| Function or type | Line | What it does |
|---|---|---|
| `constraint met` | 33 | One constraint, by its kind (shared by the first fold and each round). |
| `constraint solved` | 37 | One constraint asked again with what is known now, by its kind. |
| `shape read` | 61 | The shapes a constraint takes from the types it reads. Where it gives a part of a type as it is, it is noted (`sv_shaped`): when the type comes down the part comes down with it. Where it makes another type of a shape, what the shape is now is kept: were it to say less at the end, what was made of it would say too much (`reads kept`). |
| `split type` | 72 | The type a constraint gives a part of as it is: what a function gives, a field of a record, an element of a list. |
| `listed element` | 83 | The type of the elements, when the type is a list. |
| `read shapes of` | 89 | The types a question reads values out of, each with the type of what is read. |
| `tensor taken` | 102 | The tensor an operation on elements takes itself; those under another operation are that one's. |
| `forked` | 110 | One rule, once the type is known: a tensor, or no tensor, each with what the fork holds; a type that stays unknown is said at the node when the function ends (`still waits`), never read as one of the two. |
| `fork asked` | 117 | The types of a fork asked in order, `open` those not known yet. |
| `fork nothing` | 131 | Of the type of no value: a local whose statement named none holds nothing, which is what a name may ask of it. |
| `asks nothing` | 136 | — |
| `fork unknown` | 140 | — |
| `fork result` | 148 | — |
| `fork tensor` | 156 | Of a tensor: a map along its axes; the value of a left side with letters with its axes in the order of the letters of the result; a name, its meaning as a tensor. |
| `fork other` | 164 | Of no tensor: the map of a list, whose operands no place told their types (`call wants`), so the choice relates them; the value as it is; a name, its meaning as no tensor. |
| `meaning taken` | 171 | The meaning kept: its constraints to solve, the places of its nodes, and what reading it said. |
| `meant` | 176 | — |
| `letters tensor` | 182 | A left side with letters whose value is a tensor: its dimensions in the order of the letters of the result; a value that reads no letters (`b_ji = f x`) is named as it is, a letter for each of its dimensions. |
| `dims ordered` | 195 | The dimensions of the result of a left side with letters: for each letter of the result, the size a read at that letter writes (FR-COMP-031 point 2), else that of the axis of the value at that letter; a letter the value does not give its axis by (a product, whose dimensions its type does not hold) and no read writes is a dimension the run knows. |
| `axis dim` | 203 | The size of the axis at a place: one the run knows when the value gives its letter no axis, or the type of the value does not hold that axis. |
| `read dim` | 208 | The size a read writes at a letter, else the one the value gives. |
| `map tensor` | 223 | A map of the registry (FR-COMP-010 point 3). The step is the tensor of the axes kept that are not gone along, or its element when every axis is; the function takes the step; a new tensor has the axes gone along, then those of what the function gives; a map in place gives the whole tensor it wrote, and its function gives the step or unit. A collection with no subscript is gone along at every axis; a subscript that leaves no axis to go along does not build: the step is then the whole tensor, which a function takes with no map (`f m_(3,)`). A fold is the same going along: its function takes the value so far, of the type of the first, and the step, and gives the next. A step that is an element is given as a read of it gives it (`read as`): one of `Tensor[U8]` is an `Int` (FR-COMP-031 point 4), so the function says nothing of the width, and a map waits for elements still unknown. A step that is an element is given as a read of it gives it (`read as`): one of `Tensor[U8]` is an `Int` (FR-COMP-031 point 4), so the function says nothing of the width, and a map waits for elements still unknown. A step that is an element is given as a read of it gives it (`read as`): one of `Tensor[U8]` is an `Int` (FR-COMP-031 point 4), so the function says nothing of the width, and a map waits for elements still unknown. |
| `axes mapped` | 241 | The axes of a collection gone along: its own; of a rank not known, one for each axis its subscript keeps. |
| `outer shape` | 245 | The shape of a map's result over those axes. |
| `shape inside` | 251 | The shape of a tensor of tensors: the axes of the outer, then those of the inner; of a rank not known when one of the two is. |
| `map function` | 256 | The type the function of a map takes and gives: the step, or the value so far and the step. |
| `gone along` | 262 | Which axes of n are gone along: every one with no subscript; else those marked, and none after. |
| `gone flag` | 266 | Whether an axis of a pair (gone along, size) is gone along. |
| `gone dim` | 269 | The size of an axis of a pair (gone along, size). |
| `map gives` | 274 | What the map gives, once what its function gives is known; a fold, the value of the type of its first, at once. |
| `chosen for` | 288 | What is asked at a place takes that declaration: one place more is picked. |
| `converted for` | 292 | The value at a place is converted so: one place more is picked. |
| `map chosen` | 296 | The map recorded as the choice of its node: its symbol, the types of its operands and its result. |
| `narrow` | 307 | ── Choosing a declaration ── The candidates that fit the operands and the result, each tried and taken back. One: it is chosen. None: the constraint waits on the unknowns of the operands, so that what is said names their types; with none to wait on, said. Several: the constraint waits on the unknowns of the operands and the result; with none to wait on, said. An operand or a result that is an error was said where it was made: the choice says nothing more, and gives an error. A call of one declaration that takes as many operands chooses nothing: it is of that declaration, and what does not fit is said once, where it stands, by the operand or by the result (`sole declaration`). |
| `several text` | 320 | — |
| `sole declaration` | 329 | The declaration of a name that has one, a constructor in a pattern too, when it takes as many operands as are given: those are told their types where they stand (`FitWanted`, `one call wants`) or related by the choice (`relate operands`), so what does not fit is said there. Of a name of several no operand can say it, so the choice does (`none fits`). |
| `other causes` | 339 | The candidates that say something else than `one`. In a pattern, two constructors that hold the same member of two unions say one thing of a value of a type known: it is of that member, whichever of the unions brings it (FR-COMP-045 point 5), so they are one candidate. Of a type not known yet they are not: one may be of a union the type has no part in. |
| `one member` | 344 | Whether two candidates are constructors that hold the same member, of one union or of two. |
| `first fitting` | 354 | The first of the candidates that fits, and those after it. Whether none, one or more than one fit is all a choice asks, so it stops at the second: a call tried before its operands are known, which every row fits, costs two tries and not one for each row. The whole list is made for the words of a diagnostic alone. |
| `waits on operands` | 360 | When no candidate fits, makes the constraint wait on the unknowns of the operands, or says that none fits when there are none. |
| `none fits` | 369 | No declaration fits: said once, with the candidates, the types found and the note of the two forms of a lambda when it applies; what the place gives is the type of an error, so nothing more is said of it. |
| `would fit` | 380 | What some declaration gives where the variables of the function may be any type: the solution of each that fits then. The variables are read through the solution, so nothing is written again to ask it; in a copy they are types, and none is left open. |
| `variable opened` | 383 | — |
| `left to copies` | 391 | A constraint left to the copies: each unknown of what it gives is told now when one type over the variables of the function is what every declaration left gives it; else what reads it tells it, and the choice is asked again then, or it waits for the copies with every constraint that holds it (`set aside`). |
| `told by all` | 397 | — |
| `VariableRead` | 403 | What one declaration makes of an unknown: its solution, and the type there, with what is bound in it. |
| `agreed types` | 408 | The types over the variables of a function that are what each of several solutions gives: a variable that stands for it in each; a type of the head all have, over parts that are so. One is what a call that waits gives; of two, or of none, the call says nothing. A part with two makes two of the whole, whatever they are, so no more than two are written. |
| `stands for` | 413 | — |
| `type built` | 416 | — |
| `parts read` | 424 | The part at a place of the type each solution gives. |
| `combined` | 430 | One of each list, in every way there is, the first two. |
| `set aside` | 439 | What is left to the copies since the last time, set aside with every constraint that holds an unknown of it, and so on (`Aside`): the last steps of the function then read none of it, tell nothing of it for want of anything else that tells it, and say nothing of it. The constraints that wait and those held are read once for each time a choice was left. |
| `taken out` | 451 | The constraints given are held no more and due no more, and the sets of their unknowns are out of those the default reads. |
| `choices left` | 460 | The choices left to the copies: those set aside, and those since that no context has told. |
| `choices waiting` | 463 | — |
| `copies awaited` | 467 | Whether a call of the function waits for the copies. |
| `metas grouped` | 470 | — |
| `unknowns asked` | 474 | The unknowns a constraint reads or tells, of a type, of a shape or of a size. |
| `unknowns of` | 479 | The unknowns types still hold: a type, a shape or a size, each bound once and woken then. |
| `asked types` | 483 | The types a constraint reads or tells. |
| `letter types` | 503 | — |
| `aside forgiven` | 508 | What the copies decide taken for said, so that the end of a function says nothing of it and says all the rest. |
| `copy begun` | 513 | The solution of a function for a copy: its variables are these types, a type written alone in its signature is one of them, and what was left to the copies is asked. With no types, and nothing left, it is the solution it was. |
| `unfit text` | 523 | What is said when no declaration takes the arguments: that tensors have no order, of an order asked of one; the type an operator needs, where one type says all; else the types asked and the declarations there are. |
| `no quota type` | 532 | What is said of a quota when no type of the program has the constructors it is made of: a name with no declaration is refused before this stage, so nothing else is without one here. |
| `operand wanted` | 539 | An operator whose rows on single values take one type and no other, given a single value of another type: that type says all; the rows on tensors come of it. |
| `single other` | 548 | Whether t is known, is no tensor, and is another type than `one`. |
| `operator told` | 554 | The type the operator w needs, said; nothing for a declaration that is not an operator. |
| `operator word` | 559 | The word of an operator between its two operands; none of a declaration of another form. |
| `forms note` | 570 | The note of the two forms of a lambda when an operand of a function type meets a parameter of some candidate whose function takes one value where it takes several, or the other way. |
| `candidate notes` | 575 | The notes of one candidate, operand by operand. |
| `asked text` | 581 | What a place asks of a declaration: the types it takes, when it takes some, and what it gives. |
| `listed elements` | 588 | The built-in that lists the elements of a tensor gives a list of the elements as each is read. |
| `elements of` | 595 | Gives the list of the elements of a tensor as each is read; waits while the tensor or its element type is unknown, and says a fault for a value that is no tensor. |
| `fits` | 605 | Whether a candidate fits the operands and the result of a place, tried on a copy of the solution so nothing is kept. |
| `fitted` | 611 | The solution with a candidate taken for the one called, where it can be. |
| `with sets` | 618 | — |
| `heads apart` | 628 | Whether no binding makes operand a one the parameter t takes: both have a head, the heads differ, and t is no union, whose members have heads of their own. It is asked of every operand before the first is joined: a head once known never changes, so a candidate it refuses would be refused by `operands fit`, after the tables of the solution were written for it (an operator on numbers has some forty rows, and the operands of a place fit one or two). |
| `result fit` | 635 | The result of a candidate is the node's; a pattern's may be of a member of the type matched. |
| `operands fit` | 646 | Each operand is of its parameter's type, or a value of a member where its union is the parameter. The operands of a type some union holds are related last, so what the others fix of a variable decides whether such an operand is that type or a member of it: no operand's place in the call decides it. |
| `operand fit` | 651 | Relates one operand to its parameter: the same type, a value of a member of it, or a flat tensor given for a table of rows; operands of held types are taken in the second pass. |
| `sets fit` | 661 | Whether every set a candidate states can still hold the type it is stated of. |
| `in set fits` | 669 | Whether a type may be one of a set: an unknown whose set shares a type with it, or a type with the head of one of it. |
| `chosen as` | 677 | The candidate chosen for place p: its result is the node's; its sets are stated; the operands are related to the parameters as the fit says; one tuple given for several parameters is spread. |
| `result as` | 686 | The candidate's result is the node's; a pattern's is a value of a member where the type matched is. |
| `set constraint` | 691 | The constraint that a type is one of a set, at a place. |
| `listed or none` | 694 | The types held, or none when there are none. |
| `spread at` | 701 | One operand given for several parameters is their tuple: spread, and equated with the tuple of their types where the choice is made (FINDINGS E328). |
| `relate operands` | 710 | Relates each operand of a chosen candidate to its parameter as its fit says: nothing, a member constraint, or an equation. |
| `narrow ref` | 717 | A name given as a value: the candidates whose function type is the value's. |
| `several values text` | 727 | — |
| `is of type` | 730 | — |
| `taken as` | 736 | The solution with a declaration taken for the value of type t a name is, where it can be. |
| `waits on` | 743 | A constraint that cannot act waits on each unknown it reads; with none, what it says is said. The text is worked out only then, by the function given (E584): a constraint waits many times for each time it has something to say. |
| `cands text` | 748 | The candidates as a diagnostic says them, joined by semicolons. |
| `cand text` | 752 | A declaration among the candidates, as the place that asks is said: what it takes and gives. |
| `read of` | 766 | The indices take the first axes of the tensor: each number its axis; a tensor of numbers gathers, its dimensions standing for the axis; a kept axis stays. The axes after the indices stay too (a row). Nothing left: the element, read as the number it is read as. Else a tensor of the same elements with the dimensions left. A tensor whose dimensions are not written has one for each index. A tensor or an index still unknown waits, on one at a time; a tensor never known is one of as many dimensions as indices (`open one`). |
| `no elements` | 779 | A value with no elements read or written at an index: said there, and what the place gives is the type of an error. |
| `list read` | 785 | A list read at one number gives its element; written, it takes one (spec, RMM: `xs[3] = a`). |
| `read in` | 790 | Reads or writes a tensor of known dimensions along its indices: checks their number and types and gives an element or a tensor of the dimensions left. |
| `access left` | 813 | A read or a write that still waits at the end on the elements of its tensor: their type is written nowhere (a parameter typed `Tensor`), and what the program does with an element depends on it, for the tensor does not carry it when the program runs (FR-COMP-020 point 7). |
| `elements left` | 818 | The fault for a read or write whose tensor element type is still unknown at the end, otherwise leaves the place undecided. |
| `access word` | 823 | The word for a tensor access in a diagnostic: reading or writing. |
| `tensor element` | 828 | The element type of a tensor type, the error type for any other. |
| `tensor dims` | 838 | The dimensions of a tensor type, none for any other type. |
| `shape unknown` | 849 | An index that is a tensor of no written shape (the value of an operator on tensors): the shape of what it reads is not known either. |
| `size again` | 858 | The sizes of the axes kept by a letter that stood before, each under the place of the axis that letter kept first. |
| `axis sizes` | 864 | The sizes of the axes that go along with the one at place j, its own among them; none for one that no letter keeps first. |
| `axis joined` | 870 | An index with the one size of the axes that go along with it (`letter size`). |
| `axes left` | 878 | The dimensions the indices leave: an axis kept whole is the axis it reads, one kept by a range the size of its range, a tensor of numbers its own (FINDINGS E538). |
| `index unknowns` | 886 | The unknowns an index still waits on: those of its type when that is unknown. |
| `index type` | 893 | The type of an index taken at a value, none for a kept axis. |
| `index dims` | 899 | The dimensions an index of a type leaves: none for a number, those of a tensor of numbers. |
| `several of` | 910 | Several elements: their tensor; written, their tensor or one number for all, read as an element is; written by a value at letters, the kind and the element of their tensor on the value's own sizes, which are joined by letter (no tensor of no sizes made to stand for them). A value written still unknown waits. |
| `element read` | 924 | An element read: a whole number is read as `Int`; any other element as itself. An element still unknown waits. |
| `element met` | 930 | What an index reads is an element; what it writes is a value where one is wanted. |
| `read as` | 936 | The type an element of a given type is read as: the whole-number types as `Int`, any other as itself. |
| `read as one` | 939 | One step of `read as`: gives the type read as when the element is the one this row names, else what was found so far. |
| `widened` | 947 | A whole number at another width is of that type; a tensor of whole numbers, element by element, a tensor of that type with the same shape. A value still unknown waits. |
| `regrouped` | 959 | A conversion of widths keeps the bytes of the group it takes: a group of one axis gives its size to `group regrouped`; a value of a tensor of no rank written waits on the unknown that holds it (`then shape` binds it when a shape is said); an unknown value waits. |
| `group regrouped` | 967 | The group of one axis of size d at another width: of n lanes of a bits, n * a / b lanes of b bits; a size still unknown waits on its unknown, which the size said wakes (`dim bound`). |
| `on letters` | 979 | An operation on elements at letters (`OnLetters`, FR-COMP-031 point 2): once its result is known, of a row of the table of scalar operations when that is asked, and its operands are known, each letter has the size the operands of a size at it write (a choice not yet made is waited on at the node's place, which the choice wakes); two that differ are said at the node, and a result that writes no sizes has the sizes of its letters when each letter has one. The letters of every operand are letters of the one with the most, else the operands are whole tensors and nothing is said of the sizes. |
| `operated` | 989 | The operands of an operation at letters once each is known: their letters sized and the result shaped. |
| `letters gathered` | 995 | What several reads tell of their letters, with the first unknown a type of them still waits on. |
| `reads joined` | 998 | What the reads so far and one more operand tell together. |
| `first open` | 1005 | — |
| `reads sized` | 1011 | What the reads of one operand tell. Those under an operation are gathered once, when each has its type, and every operation above reads the answer. |
| `sizes settled` | 1017 | Keeps what the reads under an operation tell by its node, when each of them has its type. |
| `axes read` | 1023 | The size of each axis of a tensor read at letters, at its letter, each once; a size known at run tells nothing. |
| `axis resolved` | 1028 | — |
| `sized axes` | 1031 | — |
| `scalar chosen` | 1035 | The row chosen at the node is one of the table of scalar operations, when that is asked. |
| `operand open` | 1043 | What the type of an operand still waits on: its own unknown, or that of its shape. |
| `letters sized` | 1051 | Gives an operation on elements its shape: an axis for each letter of the longest read, with its size; two numbers at one letter are said; no shape when a read has a letter that one has not. |
| `sizes resolved` | 1064 | The sizes met at letters, an unknown the solver decided since read as its size. |
| `sizes at` | 1067 | What a table by label says of the join at l; no block where it says nothing. |
| `shape operated` | 1072 | The shape found, given to the result; a result written with a size or a rank the operands do not tell is refused, for nothing would check it. |
| `letter size` | 1083 | The size of a letter, of those met at it: a number an operand writes, else what an operand has there, else a size known at run. |
| `rank open` | 1090 | The unknown shape of a type that is a tensor, when it has one. |
| `letter clash` | 1096 | Two sizes written as numbers at one letter that are not one: the first, and the first of the others that is not it. |
| `numbered size` | 1104 | The size number among sizes; a size known at run when none is. |
| `values met` | 1114 | One type made of several values. While each is a tensor or not yet known, sizes are at stake: a value whose type is not known yet is held until it is, so that none is given the size of another it may not have (A187). Once each is known, or when one is of another type (no sizes to give), the type of each is joined to it at its own node, each meeting it by its sizes first, so the meet does not hang on their order. When nothing else acts, a meet still held is joined (`release held`). |
| `values joined` | 1119 | — |
| `is unknown` | 1124 | A type not known yet, and not one of a set of types (a literal's set holds no tensor). |
| `sizes at stake` | 1131 | A type that may have sizes: a tensor, or a type not known yet. |
| `shape gained` | 1139 | Whether the value keeps its own shape against the wanted type and is checked at that place when the program runs (`Sized`): a rank or a size the wanted type writes and its own does not. |
| `shape held` | 1147 | The shape the value is joined with: its own where the wanted one is gained, else the wanted sizes. |
| `dim held` | 1152 | — |
| `size gained` | 1160 | A size the wanted type writes as a number and the value's type does not know: known at run, or a variable of the function. Two numbers are joined (equal, or no build), and so is an unknown of the solver, which the join decides. |
| `lane of` | 1166 | The bits of a lane of a group of elements of type t (`kn_lanes`). |
| `is whole` | 1172 | A whole number type: one a tensor's element of it is read as `Int` (`kn_reads`). |
| `read of type` | 1175 | The element type of a row of the table of reads. |
| `no width` | 1178 | The fault for a width given to a value that is no whole number nor a tensor of them. |
| `applied` | 1185 | Each argument is a value where its parameter is; as many as the parameters give the result; fewer, a function of the rest; more, the result applied to the rest. A function still unknown waits, and at the end of the function takes the arguments as its parameters (`release open`). |
| `held too` | 1197 | A constraint held is kept by its place, once, until the end of the function releases it or a binding of an unknown it waits on wakes it. |
| `waiting asked` | 1203 | A constraint posed where it cannot be met yet: held from the first, waiting on the types given. |
| `held on` | 1209 | Held, and waiting on every unknown of the types given: the binding of any of them wakes it. |
| `held off` | 1213 | A constraint woken is no longer held: the step it is given holds it again if it must still wait. |
| `given to no function` | 1220 | A value that is no function given arguments: the verdict waits while an argument is still unknown, for an argument of the error type says the fault is elsewhere (`apply left` at the end). |
| `apply left` | 1227 | An application still open at the end: on arguments of the error type nothing is said; a value that is no function is said; else the function given them is not known. |
| `no function` | 1234 | What the application gives is then of the error type: nothing more is said of it. |
| `no function text` | 1238 | The arguments a call was given over those its function takes are told by the name of the function. |
| `given so far` | 1246 | What gave the function of an application, once the function took m arguments more. |
| `applied to` | 1251 | A function of no parameter is called by `()`: the one argument it takes is the unit value. |
| `arguments at` | 1261 | Relates each argument of an application to its parameter as a member constraint. |
| `make agent` | 1270 | The step is a function. Of a step alone, the agent takes its parameters as one message and answers its result. With a first state, the first parameter is the state, which the first state is a value of, and the others are the message; what it answers is decided by the step's result. A sink answers nothing and keeps the state its step gives. |
| `step missing` | 1278 | The fault for an agent made of a value that is no function. |
| `agent of` | 1282 | What `agent` makes of a step: one with no state, or one with the first state given before its options. |
| `message packed` | 1292 | The runtime gives a step one message after its first `lead` parameters (the state): a step whose message is several parameters is given as one that opens the message into them (`Packs`). |
| `state twice` | 1299 | The runtime takes from a step with a state its new state and its reply, the two parts of what it gives: a step whose state is what it answers is given as one that gives its result twice. |
| `stateless agent` | 1305 | The type of an agent made of a step alone, or of a sink alone. |
| `stateful agent` | 1312 | With a state: the first state is a value where the state is; the message is the rest of the parameters. An agent of a step answers what `answers of` decides; a sink's step gives the state. |
| `answered` | 1325 | One more constraint to solve, put beside those the state already wakes: the equation that made the agent's type may have woken some (a fork on whether a name holds a tensor), which stay. |
| `no state given` | 1329 | A step whose result is neither the state nor the state with a reply. |
| `answers of` | 1338 | What an agent with a state answers, from its step's own type first: a step that gives the state answers it; one that gives the state and a reply answers the reply, whatever the state is. Then, with nothing left unknown, from the state it keeps. A step that gives neither does not build. |
| `second answer` | 1348 | Decides what an agent answers when its step gives a state and a reply, or says that the step gives neither. |
| `packed` | 1354 | The message of several parameters is their tuple; of one, that one; of none, `()`. |
| `field of` | 1362 | The record's type known: the field of that type among those the name may be, its type with the variables the type's arguments; an unknown record waits. |
| `sym index` | 1376 | The number of a symbol. |
| `field chosen` | 1380 | The field chosen for a place: in solving it records the field with its type from the record's arguments, and in T it reads that choice back, or the name written when none was made. |
| `own unknown` | 1393 | The unknown of place p for variable j of a type that gives it no argument: the field `jobs: [Job]` of `type Job A` is read as a `Job` of an unknown of the place it is read at, which its uses solve as any other. A field is read at a node, never at a local or a variable written alone. |
| `hold` | 1405 | The one place of unions and of dropping: relates a value to the type wanted, making a member a value of its union, dropping a value where `()` is wanted, or waiting while a type is unknown, else equating them. |
| `value compared` | 1414 | An operand of `==` or `!=`, its type with no size in it: two tensors of one element type are compared whatever their sizes, which are part of the answer (FR-COMP-020 point 10). An operand whose type is not known yet waits for it, so that it takes no shape from the other. |
| `single known` | 1422 | Whether t is known, and is neither a tensor nor what a fault gives. |
| `shapes forgotten` | 1428 | The type with every tensor in it of any shape. |
| `value held` | 1440 | A value given where a type is wanted: joined, turned into the type, or held until more is known of the two. |
| `flat as rows` | 1461 | A tensor of one dimension where a table of rows of a written size is wanted: the rows of its elements in their order (FR-COMP-034 point 13; the program stops when it is not whole rows). The elements are one type. |
| `checked shape` | 1468 | The mark of that check at the place. |
| `part untold` | 1475 | Whether part of the type had is still unknown where the wanted one writes the shape of a tensor: the place waits, for made one now the unknown would take the shape wanted for its own. |
| `inputs met` | 1487 | What a function takes, made one with what the wanted type gives it, while what it gives waits. |
| `kept shapes` | 1498 | The shapes a type writes, asked when every type is known: the tensor itself is checked at run; one inside a list, a tuple, a function or a member of a union, whose shape its type does not tell, does not build. |
| `shapes lowered` | 1510 | What every place noted says once more, of types that may say less now. Each waits on the unknowns it reads, and a type that comes down wakes what reads it (`lowered to`), so a place is asked again only when something it reads has changed: the work is the places and the changes, never one by the other. |
| `lower awaited` | 1516 | A place noted waits on each unknown its types go through, as they are now. |
| `meta told` | 1520 | The unknown that holds a type: the one whose type comes down. |
| `told types` | 1524 | The types a constraint noted reads to say what is given at its places (`made one`, `values put`). |
| `PutAt` | 1536 | A type given where another is wanted, at a place. |
| `made one` | 1539 | The types a constraint noted makes one, as they are now: what is put at a place, and the place. |
| `flows to` | 1551 | — |
| `values put` | 1555 | The values a constraint noted puts at places, with the types wanted there now. |
| `params filled` | 1566 | The parameters n arguments fill, and what the function gives after them. |
| `after params` | 1573 | The same, for a function whose parameters are given. |
| `part at field` | 1582 | The type a field of a record has now, by the arguments of the type of the record. |
| `equal kept` | 1591 | A place that says a shape what is put there does not say: a function asked it of the place, and nothing checks it. |
| `given lower` | 1599 | What a place noted says once more, of types that may say less now. |
| `asks raised` | 1604 | — |
| `named before given` | 1608 | What a message on a tensor given with no shape known asks for. |
| `reads kept` | 1612 | What a constraint made of a shape that turned out not to be known. |
| `shape kept` | 1619 | That question at one place. |
| `value kept` | 1622 | — |
| `whole types` | 1634 | A value whose type leaves out its last parameters (what an agent keeps, FR-COMP-009 point 5), given where the type wanted knows them: nothing says that what the value has is what is wanted, so it does not build. A parameter the use leaves unknown asks nothing of it. |
| `whole type` | 1637 | — |
| `short type` | 1645 | Whether a type, or a part of it, leaves out an argument that the type wanted has and that is known. |
| `is open` | 1655 | — |
| `shape untold` | 1661 | Whether a tensor inside a value has a shape its type does not tell where the type wanted writes it; what a function takes goes the other way. |
| `tensor untold` | 1673 | The same of a part, which may be the tensor. |
| `followed` | 1679 | What stands at the parameters of a type that follow a member (ADR-0039 rule 4). |
| `list follow pick` | 1684 | The elements of a list at the places a list of flags marks. |
| `follow flags` | 1689 | The flags telling which arguments of a type follow a member, none when it has none. |
| `PartPair` | 1694 | A part of a value beside the part wanted where it stands; `pp_follows`: a value of a member may stand there (ADR-0039 rule 4). |
| `parts beside` | 1698 | The parts of a value whose types are asked each by itself: through the arguments of a type that follow and through tuples, down to where no union is wanted. |
| `args beside` | 1705 | The same for the arguments of one type, each with whether it follows a member. |
| `parts flow` | 1713 | Whether the parts of the type given flow to the wanted one, so each may be of a member. In a pattern they flow the other way: a part of it is given the part of the value matched, so it is of that part's type, and the pattern that stands there says which member it takes. |
| `follows union` | 1717 | Whether a type is a union or has one where a value of a member may stand. |
| `part open` | 1725 | A part not known yet where a union is wanted: what is known of it later says whether it is the union or a member. Made the union now, `[f x]` would hold or not by which was read first. |
| `parts open` | 1728 | The parts of a value that are still open. |
| `part type` | 1732 | The type a part must be: the one the member holds, when it is of a member of the union wanted. |
| `part asked` | 1737 | A part asked: one of a union and its members when it is open, else the type it must be. |
| `parts held` | 1745 | Each part by itself; those still open wait, beside one another as a tuple, and the others are asked once. |
| `parts fit` | 1755 | The same tried: the solution with the parts made one, or nothing when one cannot be. |
| `part tried` | 1758 | The same for one part. |
| `is union` | 1763 | Whether a type, as bound so far, is a union. |
| `hold union` | 1770 | The wanted a union: the type had one of its members, through nested unions, is made a value of it; an unknown had is one of the union and its members, and waits; any other is equal. |
| `has members` | 1778 | Whether a type is a union with members. |
| `is held` | 1781 | Whether a type is a declared type that holds others. |
| `member types` | 1793 | The types the members of a union hold, the variables of the union its arguments, and through a member that is a union, the types its members hold; a union met again is not entered. |
| `reach types` | 1797 | The unions entered and the types met, the last first. |
| `reach type` | 1802 | A type a member holds put among those met, with what its members hold when it is a union. |
| `held of` | 1807 | The types a member holds, with the variables of the union taken as its arguments. |
| `member path` | 1817 | The members a value of type h is made a value of the union through, the inner first, with the type the innermost member holds; nothing when h is no member. A union that holds the type itself says it (`um_held`); else the unions it holds are asked, each entered once however many members lead to it. Which way is taken changes nothing: a value of a member is a value of the union as it is (ADR-0039 rule 5). |
| `WaySought` | 1823 | The search of the member that leads to a type: the unions entered, and the way once it is found. |
| `way sought` | 1826 | The search of the member that leads to a type in one union not entered before: the member that holds it, else the unions it holds. |
| `way ended` | 1835 | A way of one step: the member and the type it holds. |
| `way inside` | 1841 | The way on through member k, a union, when none was found before it. |
| `way longer` | 1848 | A way found with one more step, the outer union. |
| `release open` | 1855 | Every held `Member` whose wanted type is unknown becomes an equation: where no declared type is expected, the two must be one (ADR-0039 point 3). |
| `open one` | 1862 | At the end of a function, makes an open `Member` an equation, an open application a function of its arguments, and an open read an equation, keeping the rest held. |
| `release held` | 1874 | When nothing else acts, every held `Member` one of whose two types is still unknown makes them one: no union is made of the values that meet there; and every held `Meet` is joined. Which are made one is decided on the types as they stand before any is, so that the order of the members decides nothing; the others are held again. |
| `released` | 1881 | Whether a held request still waits for a type or a rank, asked when nothing else acts: `had one` then joins it or gives the rank its default. |
| `had one` | 1891 | At the end of a function, makes a held `Member` whose type had is unknown take the type wanted, keeping the rest held. |
| `ranks untold` | 1904 | Shapes nothing told when nothing else acts are of a rank not known. |
| `rank untold` | 1907 | One of them. |
| `ranks waited` | 1913 | The shapes a read waits on: that of its tensor, those of its indices. |
| `default` | 1919 | The one default (ADR-0029 point 7): an unknown still in a set becomes the first type of its set (the registry and the literals write it first: `Int` for a number, `String` for a text of one character). |
| `defaulted one` | 1922 | Binds an unknown that still has a set to the first type of its set. |
| `leftover` | 1935 | What still waits is said at its place. A place whose whole type is still an unknown holds a value nothing types: it is said there once and becomes the type of an error. Any other unknown still free, inside the type of a place or in what a declaration's variable stands for, is the type of no value of the function, since a value is made at a place of its type (`[]`, `Nothing`, what an agent written `Agent In Out` keeps): it becomes `()` (ASSUMPTIONS A125). An unknown size becomes a size known when the program runs. |
| `unheld chosen` | 1946 | What a chosen declaration's variable stands for, when nothing fixes it: a type of no value, or a size known when the program runs. |
| `inst unheld` | 1949 | Settles what a variable of a chosen declaration stands for when nothing fixes it: a size becomes known when the program runs, a type is settled by its unknowns. |
| `unheld in` | 1954 | The unknowns and sizes left inside a type: of no value, and known when the program runs. |
| `unheld at` | 1959 | Settles the unknowns left inside the type of a place. |
| `left out` | 1962 | — |
| `still waits` | 1967 | A choice that still waits is said once at its place, as no declaration fitting or as several; what it gives is the type of an error. |
| `fork left` | 1986 | A node that waits still on whether a type is a tensor: a map, as a choice left open (no candidate that fits is said as such); the value of a left side with letters and a name it bound, said at the node. |
| `open choice` | 1996 | A choice still waiting at the end of a function: says no declaration fits, or that the types do not decide. |
| `ref left` | 2005 | The same of a name given as a value. |
| `undecided` | 2014 | A place still open at the end: what it gives rests on a fault said before when what it takes does, and nothing more is said; else the types here do not decide it. |
| `alone left` | 2023 | A variable of a type written alone that the body did not fix is that variable (ASSUMPTIONS A128). |
| `free at` | 2034 | Says that the type of a place whose whole type is still unknown is not determined, and makes it the error type. |
| `free sizes` | 2040 | The unknown sizes the tensors of a type still hold. |
| `sizes in` | 2043 | The unknown sizes of the tensors a type holds, at any depth. |
| `free ranks` | 2047 | The unknown shapes a type still holds. |
| `rank here` | 2050 | That of one tensor type. |
| `dims here` | 2055 | The unknown sizes of the dimensions of a tensor type itself. |
| `size meta` | 2060 | The unknown a dimension is, when it is one. |
| `run size` | 2066 | Binds an unknown size to a size known when the program runs. |
| `held left` | 2071 | A constraint held to the end: a member still open is the type wanted; an application whose verdict waited on its arguments is decided now; the others were decided where they were held. |
| `round` | 2085 | A round (11-compose-types): the constraints woken at the least node are taken and each is run, until none is left. A held constraint waits on its unknowns, so only a binding that can change its verdict runs it again: the work of a function is its constraints and its bindings, never rounds times constraints held. A constraint woken is a fact not yet read, so a round never ends with one. |
| `algebra meant` | 2091 | Whether the name read at node k is a product of the algebra of indices, once the solving has said it. |

## `lib/front/check/strictness.ridgun` (296 lines)

| Function or type | Line | What it does |
|---|---|---|
| `strict faults` | 43 | The strict rules of a file of S: its signatures, and the bodies of the clauses of each function. `marks`: the spellings of the marks of the program; `src`: the text of the file. |
| `writing faults` | 46 | The strict faults of the signatures and of the bodies of the clauses of a list of items. |
| `written body faults` | 49 | The strict faults of the clauses of one signature item, none for any other item. |
| `clause faults` | 55 | The strict faults of one clause: its lone choices and the alternatives that could be clauses. |
| `lone choices` | 65 | Each such choice of the body, at its place: alternatives when a pipe gives it its value, else a guard block. |
| `lone kind` | 70 | The places where choices a pipe takes start, from the pair the walk gives. |
| `lone faults` | 73 | A diagnostic for each choice of one line `otherwise`, in source order. |
| `lone fault` | 78 | The diagnostic of a lone `otherwise` choice, worded for alternatives after a pipe or for a guard block. |
| `lone seen` | 83 | The places of the choices of one line `otherwise`, and where the choices a pipe takes start. |
| `piped arms` | 93 | In a row, the first place of each choice written after a pipe. |
| `pipe target` | 99 | The start of the choices an expression gives, when it is written as choices. |
| `clause alternatives` | 107 | A clause whose body is alternatives on the tuple of its parameters, that the rule of front/meaning/alternatives can write as clauses: said once, at the body. |
| `lone names` | 119 | The names of parts each of which is a name written alone; nothing when one is not. |
| `as clauses fault` | 122 | The fault asking for a clause for each pattern, when the alternatives can be written as clauses. |
| `lhs parts` | 129 | The parts of the head of a clause, or the head alone when it is not a row. |
| `clause params` | 135 | The parts of the head of a clause in the places of the types of its template. |
| `param of` | 143 | A name written alone; `_` and any other part are none. |
| `tuple piped` | 149 | `(a, b) -> / …`: the elements of the tuple and the alternatives. |
| `tuple and arms` | 154 | Joins a tuple and its alternatives into one pair when both are present. |
| `spread on` | 160 | An alternative takes the tuple apart, element by element, or takes it whole (`otherwise`, `_`). |
| `pattern spread` | 165 | Whether a pattern takes the tuple apart in the given number of elements, or takes it whole. |
| `arm shapes` | 174 | The shape of each alternative (front/meaning/alternatives): a slot for each element, whether a condition guards it, and the words its condition and its result use (more words than names is safe: it only keeps alternatives as they are). A pattern of another form is numbered by its text: two alternatives that write it alike write equal values. |
| `in arm order` | 177 | The shapes of the alternatives in source order, dropping the texts seen. |
| `shape of arm` | 181 | One more shape, with the texts of the patterns of other forms met so far. |
| `arm shape` | 184 | The shape of one alternative: a slot for each element of its pattern, whether a condition guards it, and the words its condition and body use. |
| `pattern slots of` | 189 | The slots of a pattern: one for each element of a tuple pattern, or all wild when it is not a tuple. |
| `slots in order` | 194 | The slots built in source order, with the texts seen. |
| `slot written` | 197 | Adds the slot of one element of a pattern: wild, a name, or another form numbered by its text. |
| `item signature diags` | 206 | The diagnostics of the signatures among the items of a file. |
| `signature diags` | 212 | The strict faults of one signature: `_` in words of the name and the form of the results. |
| `fault at` | 217 | A type-error diagnostic at a span for the function of a given name. |
| `underscore diags` | 221 | Each word of the name written with `_`, at the word. |
| `result diags` | 237 | The results as written are types side by side; whether `Maybe (K, V)` is one type with its argument is known in stage 3. What the signature writes says two faults: one group of parentheses with something inside, alone; a tuple with commas, alone (the outputs written as one tuple). `=> ()` is the empty group, the type `()`; a tuple beside another type is a value of its own or an argument, in the first place as in any other. |
| `Nested` | 248 | How many calls stand one inside another at a node, and what is said of the nodes under it and of it. |
| `deep calls` | 252 | What strict mode says of the calls of one function: a call with three calls one inside another in its operands is said, once for each line of calls, at the first that has them. `holder`: the function as a diagnostic says it. |
| `nested at` | 255 | — |
| `calls inside` | 267 | The calls a part brings to the node over it: none from a value a pipe gives, from the body of a lambda, from a value in the braces of a text, or from what a node does before it gives its value. |
| `parts inside` | 274 | The parts of a node written inside it: those that give its value, else all of them. |
| `shows value` | 282 | Whether a node is the text of a value written in the braces of a text. |
| `written call` | 288 | A name with its operands after it, or a value applied to operands. No call: a name alone, a constructor, an operator, a form of the grammar. Declarations that share a name are written alike. |
| `called by name` | 293 | — |
| `deep call` | 298 | — |
| `dropped values` | 310 | A line of a block before its last one that acts and gives a value (not `()`), with no `-> ()` after it: strict mode asks the program to say that it drops the value. A line that does not act is the error of point 2 (`idle lines`), which `-> ()` would not mend. A value every build asks a word for was said there (`untold lines`). `holder`: the function as a diagnostic says it. |
| `left freely` | 317 | A call of a row with a form of its own for a value nothing takes (`lc_left`): a `send` whose reply nobody waits for says all it does as it is written (FR-COMP-009 point 2). |
| `row carried by` | 324 | — |
| `dropped value` | 329 | The fault when a line that acts gives a value that is not `()` and the program does not say it drops it. |
| `own functions` | 341 | The functions of the files that no library brought. |

## `lib/front/check/tensors.ridgun` (679 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `Kinds` | 39 | The symbols of the types the rules name, found once by their words, and the text of a type. |
| `tensor faults` | 49 | The tensor faults of every node of every function, with those of names written as subscripts. |
| `named types` | 56 | The symbols of the types a list of registry words names. |
| `faults of function` | 60 | What is said of the elements and the shapes of the tensors of a function, by the rule that finds it. |
| `function tensor faults` | 68 | The faults of the nodes of one function, each read with the nodes under which a node goes over elements, found once for the function (`over ids of`). |
| `tensor fault` | 72 | The tensor faults of one node: a made tensor, an element read, a call, or writes by lines of a parallel block. |
| `is number` | 88 | Whether a type is a numeric type. |
| `is whole` | 92 | Whether a type is a whole-number type. |
| `may hold others` | 99 | Whether elements of this type may be others than those an operation takes: a variable of the function stands for any type, so what works over numbers does not take it (FR-COMP-020 point 7). A type stage 5 could not find is said there. |
| `has default` | 105 | A type whose values have a default: a number, a character, a text, a truth value, a list. |
| `is known` | 111 | A type known: not a variable of the function nor left unknown. |
| `form faults` | 117 | The faults of a tensor made: its dimensions, its default and its literal. |
| `made faults` | 122 | The fault of a `Tensor_GPU` whose elements are no numbers. |
| `said if` | 127 | A one-diagnostic list when the condition holds, none otherwise. |
| `default fault` | 131 | The fault when a tensor made without `with` has elements of a type without a default. |
| `said at` | 140 | A type-error diagnostic at the place of an expression. |
| `read faults` | 144 | The faults of the axes of an element read. |
| `tensor place faults` | 149 | A tensor given as one place among several of a read or a write: refused, for the elements of a tensor give the places of a tensor of one axis only (FR-COMP-031 point 14). Why here: no stage after gives it a meaning, and its word is an address (FINDINGS E582). |
| `tensor place fault` | 154 | That fault of one place. |
| `index fault` | 163 | An axis taken at a tensor of indices takes them whole numbers. |
| `arg faults` | 174 | Every `arg` of a read is said at it, but those of the read that is the collection of a map; the kids of that read are read as any other (FR-COMP-010 point 3). |
| `arg told here` | 178 | The `arg` of the places of a read, each said at it. |
| `arg kids` | 185 | The nodes under a node where an `arg` is looked for: those of the collection of a map in place of the collection itself, every other one as it is. |
| `map collection` | 193 | The collection of a call of a map, when the call is one. |
| `arg said` | 205 | — |
| `index faults` | 221 | Each read of T says where it stands (`Algebra`, written once by stage 5): under the algebra a letter alone is an index, and a name of that word in scope does not build; every index the result lacks is summed with another operand of `@`; a letter given a value is no letter of the result. Out of it, `j=e` and `i=a..b` do not build, and a letter alone that names nothing is a name the scope does not have: the one fault said of it. |
| `index here` | 226 | The faults of the algebra a node has itself: the letters of a result, the places of a read or a write. |
| `loop parts` | 239 | The nodes one loop over elements works out for a node of its body: what makes its value, the value a write at letters puts, and the tensor of places a gather reads (`t_(x_i)`). |
| `gather places` | 244 | — |
| `first of ranged` | 249 | — |
| `letter ranges` | 253 | Each range a letter of a read goes over, with its letter and where the read stands. |
| `axis ranged` | 260 | The range of one axis kept by a letter. |
| `one range text` | 267 | What a letter is, and the two ways out for whoever gave one two ranges. |
| `range clashes` | 274 | A letter is one index, so the ranges it goes over in one expression are one: each the same as those before it, `seen`, by ends that are a number or a name. |
| `same range` | 283 | Whether two ranges are written with the same ends. |
| `same end` | 287 | Whether two ends are one number or one name. |
| `diagonal mapped` | 294 | What is said of a letter that stands twice in a map in place. |
| `diagonal in place` | 300 | A map that writes its results where it read them goes along a region of its tensor, whose axes are axes of the tensor: a diagonal is none. |
| `written again` | 308 | The letters of a list that stand before in it, each with where it is written again. |
| `lettered statement text` | 315 | Where a letter with a value or a range is read. |
| `place fault` | 319 | What is wrong with a letter by where it stands: in a statement written at letters, or outside one. |
| `letter word` | 345 | — |
| `unsummed faults` | 350 | Each index of a read of the value that the result lacks and that no two operands of a `@` share, said at its letter. |
| `unsummed fault` | 355 | — |
| `diagonal text` | 363 | What a letter written twice means, for whoever named a new tensor with one. |
| `every index text` | 367 | Why each letter of a result is one of its value. |
| `result faults` | 372 | Each letter of the result is an index of the value, once; a letter given a value is said as such, and a value that reads no letters is named as it is. |
| `indices read` | 383 | Each letter of an axis kept by a read that makes the value, with where it is written. |
| `value reads` | 389 | The reads that make a value, each with its place and its axes, in the order of the walk. |
| `read with axes` | 392 | — |
| `value makers` | 399 | The nodes that make the value of a node: the operands of an operation, a width, the body of a loop over letters; a read makes its value itself. |
| `axis index` | 405 | — |
| `named read` | 412 | The letters of the places of the reads that make the value written with a value or alone in scope. |
| `axis named` | 415 | — |
| `product operands` | 421 | The letters of each operand of each `@` that makes the value, an operand at a time. |
| `operands contracted` | 425 | The letters of each operand of an `@`, an operand at a time. |
| `product kids` | 432 | The nodes that make the value of a node, but an `@`, whose operands are read by `operands contracted`. |
| `operand letters` | 438 | An operand of `@`: the letters of its read, or the operands of the `@` it is. |
| `shared letters` | 444 | The letters two of the lists have. |
| `call faults` | 450 | The faults of a call to the matrix product or to a group written with its numbers. |
| `lanes faults` | 462 | A row on lanes (ASSUMPTIONS A186) takes and gives groups whose sizes the build knows, 1 to 64 elements on one axis (FR-COMP-034 points 1 and 10): a group is held as its lanes, one for each element. A pick writes its positions in the source, each in the groups it picks from (point 11); an instruction writes its immediates in the source (point 2). |
| `lanes operand fault` | 468 | — |
| `width fault` | 479 | A group read at another width keeps its bytes (FR-COMP-034 point 11), so its bits are whole lanes of that width. |
| `group bits` | 484 | — |
| `lane bits` | 490 | The bits of a lane of a group, by the type of its elements (`group elements`). |
| `bits of word` | 495 | — |
| `group sized` | 501 | A group of one axis whose size the build knows, 1 to `group most` elements. |
| `group size` | 506 | — |
| `positions fault` | 513 | The positions of a pick: numbers written in the source, each below the lanes of the groups it picks from, those of the second after those of the first. |
| `lanes known` | 520 | The lanes of the groups a pick picks from, when the size of each is known (else `group sized` says it). |
| `position fault` | 523 | — |
| `whole fault` | 534 | An arithmetic or bit operation between two whole tensors, neither read by subscripts, does not build (FR-COMP-030 point 5); `==` and `!=` compare them whole. An operation between a whole tensor and a number does not build, comparisons too (TS-COMP-030). |
| `gives elements` | 554 | Whether an operand gives elements: it goes over them itself, or it is a part of an element-wise expression, which stands opened in the whole (`each opened`): an operation of the table over elements (`ov` says it of the nodes below), a width of one, a read at the place one gives. It ends: each step is a node below. |
| `read place` | 561 | The place a read by one index is at. |
| `letters fault` | 568 | An element-wise expression over the letters of its longest read, where another read has a letter that one has not: nothing says which elements meet (FR-COMP-031 point 2). Two reads that share a letter the result is not to have are a product. |
| `letters listed` | 575 | — |
| `are or is` | 578 | — |
| `number with whole` | 585 | One operand a whole tensor and the other a value of a named type that is no tensor. |
| `named value` | 588 | Whether a type is a named type (a type still unknown or in error says nothing). |
| `whole operand` | 595 | An operand that is a tensor as a whole: of a tensor type, with no node that goes over the elements of a tensor at any depth (`a_i * a_i` in `a_i * a_i + b_i` is element-wise before it is wrapped as one). |
| `over ids of` | 601 | The nodes of a tree under which, or at which, a node goes over the elements of a tensor (`goes over`), by their ids: one walk from the leaves up, so a chain `a_i + b_i + c_i + ...` costs its length, and every operator reads its operand in constant time (FR-COMP-047 point 11). |
| `over ids below` | 605 | Whether e goes over elements at it or below it, and the ids found so far with those of e's tree. |
| `over ids with kid` | 610 | — |
| `over ids noted` | 615 | — |
| `product fault` | 620 | `@` between two tensors that are not read by subscripts is the matrix product: rank 2 each. |
| `is subscripted` | 628 | Whether an expression is a read of elements by subscripts. |
| `written rank` | 633 | The rank a tensor type writes, when it writes one. |
| `rank said` | 637 | The rank of one side of a matrix product as its message writes it. |
| `group fault` | 641 | The faults of a group written with its numbers: 1 to 64 of them, all written in the source. |
| `is literal` | 646 | Whether an expression is a literal. |
| `stems refused` | 653 | A local bound by `=` under a word with letters (`h_x`) is refused where the word before them, `h`, reads a tensor (FR-COMP-031 point 16). Stage 4 keeps what that word reads where the local is bound (`tfn_stems`), and the types say here whether it is one. |
| `locals let` | 662 | The locals a node binds by `=`, each with its value. |
| `stem refused` | 669 | What is said names the tensor by the word before the letters, as the program does: `b_h = a_h` makes `b`. |
| `tensor named` | 687 | The tensor the word before the letters of a local names, when it names one. A local bound under a word with letters is named by the word before them only when its value reads elements (`made`): `b_ji = a_ij` makes `b`, and `round_keys = Tensor[...]` makes no tensor `round`. |
| `named by stem` | 693 | Whether a word of n characters that reads local r is the word before the letters of r, and not the whole word of r, which is longer. |
| `answer by types` | 699 | The answer of a question once the types are known, as stage 5 answers it: the first where one of the locals holds what is asked. |
| `holds asked` | 705 | — |
| `after letters` | 710 | The value as it is written: one given the letters of a name stands where those letters do, and under it is the value. |
| `made with letters` | 715 | — |
| `local place` | 721 | Where a local is bound; the whole body for one of no place. |

## `lib/front/check/texts.ridgun` (144 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `Shown` | 27 | What the rule reads: the rows, the declared types whose parts have no text, and the text of a type for what is said. |
| `text faults` | 30 | The faults of values shown that have no text, and of `idem ::` parameters not compared by value, over every function. |
| `idem compared` | 38 | An `idem ::` function keeps a result for each different arguments: a parameter that is not compared by value stops the build, at the declaration. |
| `shown fault` | 49 | A value given to the row that makes the text of a value, of a type with no text; or one that holds a tensor written `Tensor`, whose elements are of a type not written: its text depends on that type, which the tensor does not carry when the program runs (FR-COMP-020 point 7). `ks`: the variables of the signature a letter names. |
| `holds unwritten` | 63 | Whether a type holds a tensor whose element type is a variable that the signature does not name by a letter. |
| `lettered vars` | 72 | The variables of the signature of a function that a letter names. |
| `var of letter` | 77 | The number of the variable a letter of a signature names. |
| `makes text` | 80 | Whether a symbol is a row of the registry that makes the text of a value. |
| `has no text` | 85 | Whether a type is a function, a type of another thread with no text (an agent, a sink, the place of a reply), or holds one in its arguments or parts. |
| `type spelling` | 89 | The name a built-in type is spelled by in the registry; a type of a source has none. |
| `textless types` | 96 | The types with no text: those of threads, and the declared types a part of which has none, at any depth. |

## `lib/front/check/typed.ridgun` (1005 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `TFn` | 31 | A function of T: its symbol, its parameters, its body, how many locals it has, the type of each local and the place each local is bound at. |
| type `TExpr` | 33 | An expression of T: its place, its number, its type and its form. |
| type `TKind` | 47 | The kinds of N, typed; `TECall` and `TERef` name the chosen symbol and the types of its variables; `TEInject`, `TESpread`, `TEPack`, `TEDrop`: the conversions (03 §6); `TEPack k f`, a function of several parameters given where a function of its first k and one tuple of the rest is wanted (the step of an agent, FR-COMP-009 point 1). `TEEach`: an element-wise expression (06, loops; FR-COMP-031), the letters of the axes it goes over and its body, the operations on one element, with reads with letters and numbers at its leaves. `TEError`: a node stage 5 could not type, with the operands it was written with, typed (law 5: a fault under it is said at its own place). |
| type `TArm` | 79 | An arm of a choice: its patterns, its condition if any, its result. |
| type `TBind` | 81 | A line of a `||` block or a binding: its pattern and its value. |
| type `TField` | 83 | A field of a record given a value. |
| type `TAxis` | 85 | — |
| type `TRange` | 87 | A range: where it starts and where it ends. |
| type `TPat` | 89 | A pattern of T: its place, its type and its form. |
| type `TPKind` | 94 | `TPAmong`: a member of a union written with a pattern that takes every value of the member's type, as the constructors those values may have, each with the number of its parts, and that pattern. Stage 6 and the lowering write it when they read a match by heads (`plain pat`); T never holds it. |
| `RowsAsked` | 110 | What the typed core asks of the table of rows: the scalar operation a symbol is carried out by, and the rows of each operator, each with the type of its operands and its result. |  |
| `t written` | 115 | The function of T with what solving said and what the verifier finds: each node of N with its type, the symbol chosen with its instantiation, and around it the conversions the answer has for it. |
| `told in copies` | 125 | What is said in a function by a check of stage 6: in a copy, with the calls that asked for it (05, copies by type). |
| `uses broken` | 130 | A function that uses a declaration whose signature holds the type of an error rests on what was said where that signature is written. |
| `chosen broken` | 133 | Whether the symbol chosen for a place has a result or a parameter whose type holds an error. |
| `signature said` | 137 | A function whose signature holds the type of an error rests on what was said where it is written. |
| `written node` | 141 | The typed node of a node of N: its type resolved, its kind written from the answer, and the conversions the answer has for its place around it. |
| `each wrapped` | 160 | A node is an element-wise expression when it is an operation of the table of scalar operations (`sc` names the row of a symbol) whose value is a tensor, the width of one (`as U8`), a read of a tensor at the place one gives (`t_(x_i)`), or a write of a tensor at its letters (`a_i = e`, point 16) or at the place one gives (`q_(p_i) = v`, point 14), and an operand of it goes over elements: a read with a letter for each axis it reads (`a_ij`), or an element-wise expression; every other operand is one number for all the elements. It is written `TEEach` from the leaves up: those under it are opened into its body, and its letters are those of its read with the most letters, of which every other read has some, in any order (point 2; FR-COMP-010 point 2, one rule of indices). Any other combination is not one: the operation takes its operands as whole tensors. |
| `goes each` | 166 | Whether some argument goes over the elements of a tensor, and every one is one value or goes over them. |
| `each body` | 170 | An operation between whole tensors read as one on their elements, the operands opened; none where it is not one. |
| `one space` | 189 | Whether the letters a write is made at and those of its value are all letters of the longest of them: one loop does both. |
| `one or each` | 193 | An operand of an element-wise expression goes over the elements, or is one number for all of them. |
| `each opened` | 197 | An element-wise expression as its letters and its body. |
| `eached` | 208 | The node `e` as an element-wise expression of the body, over the letters of its read with the most. They are asked of `e` and not of the body: an operand that is an expression itself has those of its own longest read. |
| `letters longest` | 211 | — |
| `letters beside` | 215 | The letters of the reads of a body that are none of the space it goes over, each once. |
| `letters fit` | 223 | The letters of a read are letters of the space, in any order: one rule of indices for the element-wise expression, the product and the transpose (FR-COMP-010 point 2), a read at axes of the space in the order its letters give. |
| `kept read letters` | 228 | The letters of the axes a read keeps, each with one and each once, in their order; an axis at a value gives none, and a read that keeps an axis with no letter, or none, has no letters. |
| `value axes letters` | 240 | The letters of the axes of a value, in their order: of an element-wise expression, its letters; of a read, those of the axes it keeps. |
| `goes over` | 251 | Whether a node goes over elements: an element-wise expression, or a read whose kept axes each have a letter (`kept read letters`: `a_ij`, `a_(i, 3)`, `a_(i=0..2, j)`; FR-COMP-010 point 2). |
| `goes diagonal` | 262 | Whether a letter stands at two axes of a read or a write: what is read or written is then a diagonal of the tensor and never the tensor as it lies, so it is a loop also where it stands alone (FR-COMP-031 point 17). |
| `axis run` | 268 | The letter an axis runs with. |
| `letters written` | 276 | The letters a tensor is written at element by element: every axis has one, or some stand at two axes, whatever the others are taken at. Any other write is of a part of the tensor as it lies. |
| `lettered axes` | 282 | The letters of the axes of a read, each once, when every axis runs with a letter. |
| `opened each` | 292 | An element-wise expression as the body it holds; any other node as it is. |
| `leaf letters` | 300 | The letters of every read with letters in a body: those under an operation, a width, the place of a read or a write by index, the value written; a read with letters is a leaf, and a write at its letters has them. |
| `leaf here` | 305 | The letters a node has itself: a read at the letters of the axes it keeps, a loop over its letters, a write at its letters. |
| `letters of access` | 311 | The letters a read keeps or a write is made at, when each of its axes has one. |
| `leaf below` | 319 | The nodes under a node where letters are looked for: the operands of an operation, a width, the places of a read or a write by index, the value written; a read at its letters is a leaf. |
| `axis indices` | 331 | The values that place a read or a write by index, an axis at a time. |
| `index placed` | 335 | The index of a place by index, at a letter or a name; a letter kept has none. |
| `row chosen` | 342 | The symbol chosen, or its row for the types it was chosen with, the operands and the result, when it is an operator with one for them (03, M; `typed rows`). |  |
| `copy chosen` | 349 | — |
| `CopyNamed` | 358 | A copy by what it is of: the function, and the type each of its variables that is one stands for, by its number. |
| `CopyKey` | 361 | What tells one copy from another: the function, then each of its variables that is a type, with the type. |
| `copy key` | 363 | — |
| `key order` | 366 | — |
| `copy asked of` | 371 | The copy a declaration chosen asks: the types its variables stand for, by their numbers. A size no build knows is one the run knows there: a copy is made for types, and the sizes of the one that asks are not those of the copy. |
| `inst closed` | 374 | — |
| `closed type` | 378 | — |
| `closed size` | 383 | — |
| `whole function` | 389 | A function type with every operand it takes: one that gives a function of the rest takes those too. |  |
| `written kind` | 396 | The typed kind of a node of N, naming the symbol and instantiation chosen for calls and references and writing its parts recursively; a node with no choice is an error that keeps its parts. |
| `let written` | 453 | A value bound to a pattern. Of a statement the types decide (`NByType`), one that turned out to write the elements of a tensor names nothing: it is done before the rest, as any write. | 1.1.68.164 |
| `done in` | 457 | — | 1.1.68.176 |
| `kept node` | 463 | The node the types kept: the meaning chosen, or the node itself when it has one. | 1.1.68.164 |
| `resolved inst` | 471 | An instantiation with its type or size resolved by the answer. |
| `converted` | 476 | A node with the conversions the answer has for its place around it. |
| `packed fn` | 487 | The type of a function of several parameters taken as one of its first k and a tuple of the rest. |
| `twice word` | 497 | — |
| `injected` | 501 | A node made a value of a union through one step of the path of injection. |
| `field chosen` | 506 | The field chosen for a place: in solving it records the field with its type from the record's arguments, and in T it reads that choice back, or the name written when none was made. |
| `written axis` | 512 | The typed form of one axis of a tensor read or write. |
| `written arms` | 519 | The arms of a match, their patterns side by side in the numbering of the node. |
| `written ways` | 527 | The ways to take one arm, and the patterns of the node after them. | 1.1.68.169 |
| `maybe written` | 533 | The typed form of an optional node, when there is one. |
| `written binds` | 537 | The typed lines of a parallel block, each pattern paired with its value. |
| `written pat` | 544 | A pattern numbered k of node n, its parts numbered after it. A pattern of a value of a member where the union is matched (ADR-0039 rule 5) is, as a value of it is, inside the constructors of the members the answer went through, the outer last. |
| `pat injected` | 553 | — |
| `literal typed` | 558 | A literal as its type says: a text in single quotes is a character where it is of a type that is no `String` (`one character`), and a text everywhere else. | 1.1.68.168 |
| `literal place` | 566 | Where the equations of a pattern put the type of its literal: apart from that of the value matched, which may be a union the literal is a member of. | 1.1.68.168 |
| `written pat kind` | 571 | The typed kind of a pattern, with the constructor chosen by the answer and its parts already written. |
| `t kids` | 591 | The direct sub-expressions of a typed node, in order; those of an error too, so every walk of T reaches them. |
| `local type of` | 626 | The type of the local numbered `l`: an error where the check of its value ended in one, which is said there. `t written` gives every local of the function a type; one with none is said by the verifier (`untyped local`), so it reads as an error too. `t written` gives every local of the function a type; one with none is said by the verifier (`untyped local`), so it reads as an error too. | 1.1.68.176 |
| `type held` | 634 | The type a value holds: of a local, the type of the local, which every read of it has; else the type on the node. A read given to a row may carry less of its type than the local: a tensor of a rank, given where a tensor of any rank is asked, keeps its rank in the local. |
| `t sites` | 641 | What `pick` gives for every node of a tree, the node before its parts, the parts in order. |
| `any site` | 645 | Whether a node of a tree of T is one asked for. |
| `holds lines` | 648 | — |
| `is line group` | 651 | — |
| `line number` | 657 | The number of a `\|\|` line: that of the node of its value. |
| `lines served` | 661 | The lines of a group, each with the locals bound in the code it serves. |
| `flat arms` | 668 | The conditions and results of a list of arms as a flat list of expressions, in order. |
| `flat axes` | 673 | The expressions of a list of axes as a flat list: the index, or the bounds of a range. |
| `t pats` | 681 | The patterns a node binds, in order. |
| `LocalsGiven` | 693 | A node that gives something to locals, with those it binds or sets; and the node in whose given value it stands, the nearest, when it stands in one. |
| `locals settled` | 698 | What the nodes of a body give to its locals, until none is new: `mark` adds what a node gives, `size` says how much a local holds. Each node is asked once, in the order they are written, and again only when a local it reads holds more (FR-COMP-047 point 11). A local is noted at the nearest node whose value reads it, and the nodes around that one are found from it: noted at each, a value of n steps one inside another would be read n times. |
| `read noted` | 711 | — |
| `giver here` | 714 | — |
| `parts given` | 720 | The parts of a node, each with the node in whose given value it stands: this one, for the values it gives to locals. |
| `locals given` | 728 | The locals a node gives to: those its patterns bind, the variable it sets, and the parameters of a function written as an argument of a call. |
| `parameters bound` | 736 | — |
| `node givens` | 742 | The nodes whose values it gives them; a function written anywhere else gives its parameters nothing it reads. |
| `node besides` | 756 | The parts of a node that are none of the values it may give. |
| `p sites` | 770 | What `pick` gives for every pattern of a list and the patterns inside each, the pattern before its parts, the parts in order. |
| `p kids` | 774 | The direct sub-patterns of a typed pattern. |
| `printed t` | 789 | One function on one line: its symbol, its parameters with their types, and its body, each node as N prints it with `: type` after it. One pass, as the printer of N: the pieces are gathered, the last first, and joined once, so the cost is the size of the tree at any depth (a chain of lets nests as deep as it is long; a text built inside the text of each node cost the square of the depth). |
| `local text` | 794 | The printed form of a local: its number and its type. |
| `tn` | 798 | A node gathered: `(`, its form and parts, `)^`, its number and its type. |
| `tns` | 802 | Nodes gathered side by side, a space between two. |
| `tk` | 808 | The form of a typed node and its parts, gathered. |
| `tafter` | 843 | The nodes of a read after a space, when it has some. |
| `tword` | 847 | A word after a space, when it is one (the algebra of a read). |
| `tarms` | 852 | The arms of a match gathered, a space between two. |
| `tarm` | 857 | An arm gathered: its patterns, its condition if any, and its result. |
| `way texts` | 862 | The ways to take an arm, `or` between two. | 1.1.68.169 |
| `tbinds` | 865 | The lines of a `||` gathered, a space between two. |
| `tbound` | 870 | One line of a `||` gathered: its pattern and its value in parentheses. |
| `tfields` | 873 | The fields of a record or an update gathered, a space between two. |
| `tfield` | 878 | One field gathered: its name and its value in parentheses. |
| `letters text` | 881 | — |
| `algebra text` | 886 | Where a read stands, in the text of T: nothing out of the algebra, `under` and the letters of the result under it. |
| `inst text` | 891 | The printed instantiation of a symbol in square brackets, empty when there is none. |
| `one inst text` | 895 | The printed form of one instantiation: a type, or a size. |
| `pats text` | 899 | The printed forms of a list of patterns, joined by spaces. |
| `pat text` | 902 | The printed form of a typed pattern with its type. |
| `pat kind text` | 905 | The printed form of the kind of a pattern. |
| `pat binds` | 920 | The locals a pattern binds, by their numbers. |
| `pat bound` | 924 | The local a pattern binds itself. |
| `arm span` | 931 | The place of an arm: its first pattern, else its condition, else its result. |
| `ArmWay` | 938 | A way to take an arm of a match, by the order they are tried in: the number of the arm, the arm, and the patterns it has there, one for each value matched. | 1.1.68.169 |
| `arm ways` | 940 | — | 1.1.68.169 |
| `way span` | 944 | The place of a way: its first pattern, else the place of the arm. | 1.1.68.169 |
| `arm locals` | 949 | The locals an arm binds: those of its first way, which are those of each other, in one order. | 1.1.68.169 |
| `read in error` | 959 | No unknown in any type of a node or a pattern; the type of what could not be read only in a function that said a diagnostic, from where it spread by its uses (05, step 5): said here, or by stage 4 where it left a node or a pattern of an error. |
| `error places` | 962 | The places in a node where an error stands: the node itself when it is an error, one that writes a type in error (`3 as Foo`, `Tensor[Foo * 3]`, said by stage 4 at the type; FINDINGS E583), or its patterns that hold one. |
| `form in error` | 971 | A tensor made with a type written in error. |
| `axis alone` | 977 | An axis kept at a letter alone, with no range: an index only under the algebra of indices. A read out of the algebra with one is of the type of an error, and stage 6 says its one fault at the letter (FR-COMP-010 point 2), so `error places` holds it: without it the verifier of T found the type of an error in a function where nothing was said yet (FINDINGS E478). |
| `has error pat` | 983 | Whether a pattern is an error or has a part that is. |
| `verify t` | 988 | The faults the verifier finds in a typed function, given the places where a diagnostic was said. |
| `untyped local` | 994 | A local read or set that the function gives no type. | 1.1.68.173 |
| `read faults` | 1001 | A function called, or given as a value, that stage 4 did not read has no body to build. | 1.1.68.168 |
| `node faults` | 1008 | The faults of the type of a node and of what the variables of its symbol took. |
| `inst types` | 1012 | The types the variables of the symbol a node names took; a size is read by `size faults`. |
| `inst type` | 1015 | The type an instantiation holds, none for a size. |
| `size faults` | 1020 | No unknown size in what the variables took. |
| `size fault` | 1023 | The internal fault when an instantiation holds an unknown size. |
| `insts of` | 1030 | The instantiations of the symbol a node names, none for any other node. |
| `inst of` | 1039 | The types the variables of the symbol a node names took. |
| `pat faults` | 1048 | The faults of the type of a pattern and of what the variables of its constructor took. |
| `pat inst` | 1052 | The types the variables of the constructor a pattern names took, none for any other pattern. |
| `type faults` | 1057 | The internal fault when a type holds an unknown, or holds an error in a function that said nothing. |
| `has meta` | 1063 | Whether a type holds an unknown at any depth. |
| `shape meta` | 1072 | The shape written in T: an unknown nothing told is of a rank not known. |
| `any dim meta` | 1078 | Whether any dimension of a list is unknown. |
| `functions signed` | 1086 | The functions whose signature was read whole. |
| `type given` | 1090 | The type of an argument, or of what a call of it gives. |
| `as kept` | 1096 | The line before another, whose value nothing takes; none where the program drops it (`-> ()`). |
| `any of` | 1106 | A pattern that takes every value of a part. |
| `pat parts` | 1110 | The parts a pattern with this head gives, in order. |
| `pattern written` | 1122 | A pattern as it was written: a local by the name `local` gives it, a constructor with parts in parentheses when it stands inside another pattern, a tensor with `_` for its element and its name after it. |
| `tensor written` | 1140 | A tensor pattern written as source text with its element pattern and type. |
| `free locals` | 1144 | The locals a tree reads and does not bind, each once. |
| `local read` | 1149 | — |
| `bound in` | 1153 | — |
| `node binds` | 1156 | — |
| `line said` | 1163 | The line as a diagnostic names it: by the name it calls as the program writes it in module k, with its module in front when it is of another (`tools.ping`). The line said by what it calls: the call it is, or the call of each element it is. |
| `callee written` | 1172 | The name of a callee as written, with its module in front when it is from another module. |
| `module dotted` | 1181 | A name after the name of its module; the module of the registry and of the prelude has none. |
| `names the values` | 1186 | One pattern over several values is the pattern of the tuple of those values (as cover reads it). |
| `whole pattern` | 1192 | Whether a pattern binds the whole value. |
| `binder lines` | 1198 | The line that binds each local, with the names of one more line. |
| `Algebra` | 1211 | Under the value of a left side with letters, with the letters of the result; under an operand of `@`, with none; or out of it. What each letter of a read is follows from it: a letter alone is an index under the algebra and names nothing out of it, a letter that names a local is a name read out of it. One walk of N decides it, and stage 5 writes it once into each read of T (`TERead`): its equations ask it before the solution, where a left side with letters holds the algebra when its value may be a tensor, and T asks it after, when its value is one (`meant`); stage 6 reads the read and decides nothing of it. The value of a write at letters stands under those letters (`written algebra`). The algebra goes down through what makes the value (calls, widths, the value written at places); the tensor read, the values inside a place, and every other node are out of it. |
| `algebra at` | 1213 | — |
| `of columns` | 1220 | The patterns of an arm, one for each value matched: one pattern over several values (a sequence of parameters bound at once) is the pattern of the tuple of those values. |

## `lib/front/check/unify.ridgun` (833 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `MetaMap` | 27 | A table by the place of an unknown: by node, then by the number of the unknown in its node; and by local. |
| `no metas` | 29 | An empty table by the place of an unknown. |
| `meta find` | 32 | The value a table holds for the place of an unknown, if any. |
| `meta put` | 45 | A table with the value of the place of an unknown set. |
| `meta without` | 53 | A table without a place; a node or a number with none left is out of it too, so that going over a table costs what it holds. |
| `kept under` | 67 | A table with another in the place of the one under a number, or with none there when it is empty. |
| `meta union` | 73 | One table with the places of another, whose values stay where both have one. |
| `meta pairs` | 77 | Every place of a table with its value, by node, then by local, then by variable written alone. |
| `node pairs` | 85 | Every place of one node with its value, as pairs. |
| `at pair` | 88 | The place of unknown k of node n paired with its value. |
| `within pairs` | 91 | Every place of the nested places of one node with its value. |
| `within k pairs` | 94 | Every nested place of one unknown of a node with its value. |
| `within pair` | 97 | The nested place of node n, unknown k and part j paired with its value. |
| `alone pair` | 100 | The place of a variable written alone paired with its value. |
| `variable pair` | 103 | — |
| `local pair` | 106 | The place of a local paired with its value. |
| `is meta` | 110 | Whether a type, as bound so far, is still an unknown. |
| type `Why` | 116 | Why two types must be one: which rule of 05 stated it, for the words of a diagnostic. |
| type `Candidate` | 139 | A declaration a call may be, its signature made unknowns of the place that asks: the symbol, the types of its parameters, the type of a last parameter that takes all that follows, its result, what its variables became, and the set of the unknowns the registry gives one (`Sig`). The type of each operand the rest takes is in `cand_rests` when its variable is used nowhere else (each operand of `echo` has a type of its own), else the rest's type for each. |
| `ref type` | 149 | The type of a candidate as a value: a function of its parameters, or its result when it has none. |  |
| type `Inst` | 156 | What a variable of a signature stands for at a place: a type, or a size (a variable written only among the dimensions of a tensor). |
| type `Fit` | 163 | How the operands of a call are related to the parameters of the candidate chosen, and its result to the node's: already wanted as them (one candidate: what each operand is handed down states it); a value of each where the parameter is wanted (several candidates); a pattern, whose parts are of the types of the fields and whose constructor is one of the type matched or of a member of it (ADR-0039 rule 5: a constructor of a member is a constructor of the union). |
| type `Place` | 167 | Which place wants a value: the result of a function, or an operand. `Result` is a type of the language, so its constructor here is `AtResult`. |
| `Offer` | 173 | What a callee offers at a place, not read yet: the callee as N names it, the numbers its unknowns are made of (node, and place in the node), and what asks. The signatures are the callee's, one for the program: an operator has a row for each pair of types it takes, some thirty, and a function of n operations that held them written for each place from the start would hold them n times, to keep one of each. | 1.1.68.175 |
| `Asking` | 177 | What asks a callee: a call; an operation on elements read at letters, whose shape is told apart; a pattern; a name given as a value. | 1.1.68.175 |
| `Applied` | 209 | What must hold between types (11 §2). `Eq`: two types are one, at node n. `In`: a type is one of a set. `Choose`: node n is a call of one of the candidates, with the nodes of its arguments, their types and its result; `ChooseRef` the same for a name given as a value, its type a function. `ChooseOf`: a choice nobody has read yet, by the callee and its place (`Offer`), before the arguments and the result (`offer opened` writes its candidates when it is first met). `HasField`: node n reads one of the fields of a record, of the record's type, giving the field's type; or writes it, with the value at the node given: a value where the type of the field is wanted. `Member`: a value of the type had, at node n, stands where the type wanted is asked (ADR-0039). `Widen`: node n gives a value of the type given at the width given, the result (FR-COMP-031 point 13). `Apply`: node n applies a function value, what gave it and its type given, to the arguments at the places given, of the types given, giving the result (FR-COMP-014: fewer arguments give a function of the rest, more apply the result to the rest). `MakeAgent`: node n makes an agent from the operands, the step first, with the unknown of what it answers, giving the agent (FR-COMP-009 point 1). `Answers`: the agent of node n, whose step (the node after it) gives the type given and keeps the state given, answers the unknown given. `Read`: node n reads a tensor of the type symbol and element given along its axes, giving the value (FR-COMP-010, FR-COMP-031 point 4). `OnTensor`: node n is one of two by whether one of some types, which it waits on, is a tensor (`Fork`). `Regroup`: node n sees the group given at the lane type given, keeping its bytes (FR-COMP-034 point 11), giving the group of that lane. `OnLetters`: node n is an operation on elements whose operands are read at letters (FR-COMP-031 point 2): each with its letters, in the order of its axes, and its type; with True, when the row chosen at n is one of the table of scalar operations. The size of each letter is the one every operand of a size at it writes, and the result has those sizes in the order of its letters. `Meet`: node n has one type made of several values (the arms of a choice, the elements of a list or a tensor), each at its own node: the meet of their types, once each is known (A187). What gave the function an application applies: a call of these names with so many arguments, or any other value. The text of a fault reads it, and no type. |
| type `Constraint` | 211 | What must hold between types (11 §2). `Eq`: two types are one, at node n. `In`: a type is one of a set. `Choose`: node n is a call of one of the candidates, with the nodes of its arguments, their types and its result; `ChooseRef` the same for a name given as a value, its type a function. `HasField`: node n reads one of the fields of a record, of the record's type, giving the field's type. `Member`: a value of the type had, at node n, stands where the type wanted is asked (ADR-0039). `Widen`: node n gives a value of the type given at the width given, the result (FR-COMP-031 point 13). `Apply`: node n applies a function value, of the type given, to the arguments at the places given, of the types given, giving the result (FR-COMP-014: fewer arguments give a function of the rest, more apply the result to the rest). `MakeAgent`: node n makes an agent from the operands, the step first, with the unknown of what it answers, giving the agent (FR-COMP-009 point 1). `Answers`: the agent of node n, whose step gives the type given and keeps the state given, answers the unknown given. `Read`: node n reads a tensor of the type symbol and element given along its axes, giving the value (FR-COMP-010, FR-COMP-031 point 4). `Maps`: node n is a call of a map of the registry (`MapForm`), which waits on its collection. `Meet`: node n has one type made of several values (the arms of a choice, the elements of a list or a tensor), each at its own node: the meet of their types, once each is known (A187). |
| `Posed` | 232 | A constraint as it was posed: its number, which no other has, and what it asks. It is known by its number: woken by n unknowns, or waiting on them, it is met by that number each time and never read whole. Two that ask the same were posed twice, and the second finds nothing left to do. |
| type `Fork` | 240 | What a node that waits on whether a type is a tensor is in each case, one rule with this as its data (FR-COMP-010 points 2 and 3, FR-COMP-031 point 16; ASSUMPTIONS A158): a call of a map of the registry, on its collection (of a tensor, along its axes; else the map of a list); the value of a left side with letters, on that value (of a tensor, its axes in the order of the letters of the result; else the value as it is); a name such a left side bound, on the type of its local (the type of the node, its meaning as a tensor, and as no tensor). |
| `Site` | 244 | A place written in the source: where it stands, and the type there, which is its own unknown or, for a variable read, the one of its local (`node type`). |
| type `Meant` | 248 | One meaning of a name, held until the type of its local is known: what each of its nodes must hold, the places of its nodes, and what reading it said (ASSUMPTIONS A158). |
| type `Letters` | 252 | The value of a left side with letters: the letters of the result, those of the axes of the value in their order (none when it is read at no letters), the type of the value and that of the node. |
| `LetterReads` | 257 | The reads at letters a value is made of. `LettersAt`: one read, with its letters and the type of its tensor. `LettersOf`: those an operation on elements takes, by its node: a tree, since a node that held every read under it would hold n of them in an operation nested n deep. | 1.1.68.176 |
| `LetterSizes` | 261 | What the reads of a value tell of its letters: the letters of the one with the most, in their order; each letter that any of them has; each size met at a letter, once, in the order the reads are written. | 1.1.68.176 |
| `MapMakes` | 265 | What a map makes, as its call says it (`MapResult`): the last value so far, from a first of this type; a new tensor; the tensor it goes along, written where it lies. | 1.1.68.176 |
| type `MapForm` | 274 | A call of a map (FR-COMP-010 point 3): its symbol; the candidates of its row, the places, the types of its operands and its result, for a collection that is a list (the map of a list); what it makes of the results of its function (`MapMakes`); the place of its collection; its function, by its number among the operands and the type it is given with; which axes kept of the collection are gone along (`Some`, when it is a subscript: a letter, `*` or a range; no axis, when it has none), the whole tensor the collection is read from, and the unknown of what the function gives. |
| type `Maker` | 289 | An agent form: the kind of agent, the symbol of the form and the type symbol of what it makes. |
| type `Access` | 294 | A tensor read, or written: a write of several elements takes their tensor, or one number for all of them (FR-COMP-031 point 14). |
| type `Index` | 300 | An axis of a tensor read or written: taken at an index, of a type still to be known (a number, or a tensor of numbers that gathers), or kept with its size. Which kept axes a map goes along is the map's (`Maps`); a read gives the tensor of every axis kept. |
| type `Conversion` | 310 | What a node became beside its type: the value of a member made a value of its union, a value dropped where `()` is wanted, a tuple given where its parts are the parameters, a function of several parameters given where one of its first k and a tuple of the rest is wanted (`Packs k`, the step of an agent whose message is several parameters, FR-COMP-009 point 1). A member of a member is made a value of the outer union through each, the inner first, each member with the union it makes. |
| type `Solve` | 327 | The solution: the unknowns bound; the dimensions bound; the shapes bound; the set of types each unbound unknown may still be; the constraints waiting on each unknown, a set by their places; those woken by a binding, to be run again; those set aside for the end of the function (`release`); the values given where a type writes the shape of a tensor; the unknowns two types are one through, whose shape no later value changes alone (`is marked`); what was read of the shape of a type (`shape read`); what the reads under an operation on elements tell of its letters, by its node, once each has its type (`reads sized`); the types of agents; what is said where two built-in types meet; the candidate chosen for each place; the conversion of each place; the meaning written of each place that waited on whether a type is a tensor (True: of a tensor); each place written, with its span and its type (`Site`); what was said, by where it stands in its file; how many unknowns are bound and how many choices, meanings and conversions were written and things said: the measure of every loop of 11; how many constraints were posed, which numbers the next (`posed`). The unknowns bound to unknowns are a union-find (05, step 4): each root keeps the size of its set, and a smaller set joins a larger, so a chain from any unknown to its root has at most log n links. |
| `Due` | 361 | The constraints held that a last step has not asked since they were held, a set by their places: those `release open` is to ask, and those `release held` is. What each asks of a constraint changes only with an unknown it waits on, and the telling of that unknown wakes it, so it is held again and is due again: one that a step left as it was is asked no more, and the last steps cost what is held and what is told, never one by the other. |
| `none due` | 363 | — |
| `Aside` | 371 | What the copies of a function decide, taken out of what its last steps read: the choices left to them, the constraints that hold an unknown of one of those, and so on, by their numbers; their unknowns; and the sets of types of these. No step of the function tells any of them more, for whatever would is among them. |
| `none aside` | 373 | — |
| `MetNote` | 379 | What the registry says where a type of the symbol given meets one of the symbol asked (`type notes`). | 1.1.68.172 |
| `Woken` | 385 | The constraints woken and not yet run, under the node each stands at, the newest first. The least node is taken first, and the nodes are numbered as the program is written, a value before what reads it: so a name has the type of its value before a use asks another of it, and a conflict is said at the use, whichever of the two woke first. The types found are the same in any order. | 1.1.68.176 |
| `Wake` | 390 | What a step woke: a constraint, or all that waited on an unknown. What waits is as much as the function has, and most steps are tries of a candidate, whose solution is left: a step only notes what it woke, and each constraint is put under its node when one is taken (`woken by node`), from the solution kept. | 1.1.68.176 |
| `none woken` | 392 | Nothing woken. | 1.1.68.176 |
| `posed` | 396 | Constraints posed, each with the next number. |
| `asked now` | 400 | Constraints posed and woken: each is run when its node is the least that has any. |
| `woken put` | 405 | The constraints woken and not yet run, under the node each stands at, the newest first. The least node is taken first, and the nodes are numbered as the program is written, a value before what reads it: so a name has the type of its value before a use asks another of it, and a conflict is said at the use, whichever of the two woke first. The types found are the same in any order. |
| `woken by node` | 408 | What was woken, each constraint under its node. | 1.1.68.176 |
| `wake constraints` | 413 | The constraints of one thing woken. | 1.1.68.176 |
| `place node` | 419 | The node a place stands at; the type of a local and a variable written alone stand before every one. | 1.1.68.172 |
| type `ShapeRead` | 427 | A type whose shape a constraint read, what it was then, and the type that was made of it. |
| `fresh solve` | 430 | The state of a group before its first equation. |
| `progress` | 449 | How much is settled: the unknowns bound, the choices made and the constraints set aside or said. It grows with each step that does work, so a loop on it ends. |
| `find` | 454 | The type an unknown is bound to, followed to its end; a type that is not an unknown, as it is. |
| `shape found` | 469 | The shape an unknown shape is bound to, followed to its end. |
| `resolved` | 477 | A type with every bound unknown in it replaced by its type, all the way down. |
| `resolved dim` | 485 | A dimension with its bound unknowns replaced by what they are bound to, all the way down. |
| `occurs` | 495 | Whether an unknown stands inside a type (the occurs check): binding it there would make a type that contains itself. |
| `joined` | 506 | Two types made one, or nothing when they cannot be: the six cases of 05, after `find` on both. Nothing is said here; `unify` says it. |
| `then shapes` | 332 | An operator: two shapes made one in a solution, when there is one. |
| `joined shapes` | 528 | Two shapes made one: a shape not found yet is the other; two of known rank have as many axes, each of one size; with a rank not known nothing more is known of either, and the place that writes one asks it (`hold`). |
| `shape bound` | 538 | A shape not found yet bound; what waited on it is woken. |
| `end meta` | 543 | The last unknown a type is bound through: the one whose binding is the type `find` ends at. |
| `joined all` | 550 | Joins two lists of types pairwise, or nothing when they differ in length or a pair cannot be joined. |
| `joined written` | 560 | Two applications of one type join on the arguments both write: a built-in type written with its last parameters left out (`Agent In Out`, `types left out`) says nothing of them (FR-COMP-009 point 5), as a tensor type that writes no sizes says nothing of its shape. |
| `joined dims` | 568 | Dimensions unify like types: two sizes are one when equal, two variables when the same, an unknown size is bound to the other. A tensor type that writes no sizes says nothing of its shape (`Tensor[U8]`, the tensors of the registry): its dimensions join any. |
| `joined dim` | 574 | — |
| `dim pair joined` | 579 | Two dimensions resolved: an unknown is bound to the other (one unknown to itself is no binding); a dimension of a tensor that writes no sizes joins any; a size or a variable joins only its equal. |
| `fixed dim joined` | 590 | A size or a variable d joined with e. |
| `dim bound` | 598 | A solution with an unknown dimension bound to a dimension. |
| `bind` | 605 | An unknown bound to a type: not inside it; one of its set when it has one (an unknown bound to another unknown gives it the common part of the two sets); the constraints that waited on it woken. |
| `roots joined` | 618 | Two roots joined: the root of the smaller set points to the larger, which keeps the common part of their sets of types and the sum of their sizes; what waited on the one bound is woken. |
| `root kept` | 625 | Binds the root of the smaller set to the larger, which keeps the common part of their sets and the sum of their sizes. |
| `size of` | 633 | The size of the set an unknown roots, 1 when it has none recorded. |
| `common sets or none` | 639 | The common part of two sets, when either unknown has one. |
| `bound to` | 644 | — |
| `mark carried` | 650 | An unknown bound to another: the one that stays is marked when either is. |
| `same head` | 657 | Whether a type of a set and a type had have the same head: the same type symbol, the same constructor of a type; a set holds the types a literal or an operand may be. |
| `in set` | 665 | The set of types an unknown may still be: joined with the sets it has by their common part; a type that is no unknown is one of the set or is said. |
| `one of set` | 678 | Whether a type that is no unknown is a type of a set: of its head, and one with it (a tensor of the set's element, of any shape). |
| `equate` | 686 | Two types made one at node n, or a diagnostic there that prints both and why. The unknowns the two types still hold are then of the error type: what rests on them was said here. Two types of which one holds the error type rest on a fault said before, and nothing more is said. |
| `value joined` | 695 | A value of the type had put where the type wanted is: one in all but the shapes each says, which are asked at the end. The type wanted takes a copy of what is known of the value, so what one says later is never believed of the other; what is still unknown of the value is one with what is wanted of it from now on, and is marked. |
| `marked` | 701 | — |
| `is asked` | 706 | Whether a function has asked a shape of the unknown a type is bound through: no value given to it lowers it any more, and each is asked where it is given. |
| `last meta` | 712 | The last unknown a type goes through, bound or not. |
| `is marked` | 719 | Whether the unknown a type is bound through is marked. |
| `equated` | 724 | — |
| type `Meeting` | 745 | What one type says of a shape and another does not: a rank not known, a size known at run, the last parameters of a type left out (FR-COMP-009 point 5). Types only ever come down to what is known of every value they stand for, in whichever order the values come; what a function or an agent takes goes the other way, since it is given to it. The type of a side is changed at the unknown that holds it; a part written with no unknown changes in the type around it, and a type that is written stays as written. `MeetBoth`: two types that are one, each what both say (what they take, what either asks: the unknown is then asked that shape). `MeetTaker`: a value of the first given where the second is wanted. The unknowns that take come down: those of the type wanted, and the parameters not written of a function given. `MeetAsked`: the same place, when all have come down: a function given that is written to take a shape asks it of the unknown of the type wanted that gives to it. Each value given to that unknown is then asked where it is given (`kept shapes`). |
| `values meet` | 747 | What two values made one are both known to be (05, Shapes; A187), before they are made one: what one type says and the other does not is said of neither, in whichever order they meet. A rank not known, a size known at run, the last parameters of a type left out (FR-COMP-009 point 5): the parts of a type meet the same way, and what a function takes the other way round, since it is given to both. The type of a side is changed at the unknown that holds it; a part written with no unknown changes in the type around it. What is left to differ, the join refuses. |
| `values given` | 752 | The parameters of a function reached as a value are given values nobody here knows. |
| `ask given` | 757 | — |
| `type meet` | 764 | `gives`: the two type meet at what both say; without it, at what either says. |
| `all meet` | 786 | — |
| `rest met` | 796 | The last parameters of a type one side leaves out: one of the two lists is empty. |
| `sides put` | 809 | Each side at the unknown that holds it. An unknown asked a shape comes down no more, so each unknown comes down until it is asked and only goes up from then on, and the types stop changing. One that is the type of a value too is asked nothing at the end. |
| `side met` | 815 | — |
| `asked mark` | 823 | — |
| `side put` | 827 | — |
| `lowered to` | 835 | An unknown whose type comes down; what reads it is woken. | 1.1.68.176 |
| `meet shapes` | 838 | — |
| `both shapes meet` | 848 | Two shapes as each reads once they have met: size by size when both have a rank; a rank against any rank goes the way asked. |
| `both sizes meet` | 859 | — |
| `is agent` | 867 | — |
| `bears shape` | 871 | Whether a type holds a tensor or an agent: what a type may leave something out of. |
| `shape noted` | 880 | Notes a constraint that gives a type, or a part of one, to a place: when every type is known it says once more what it gives. |
| `shapes noted` | 884 | Constraints that are met where they are posed, noted. |
| `meeting note` | 891 | What is said beside a type given and a type asked that do not meet: the two forms of a lambda, or how what is asked is written. | 1.1.68.172 |
| `type note` | 895 | What the registry says of a value of one built-in type given where one of another is asked. | 1.1.68.176 |
| `form note` | 903 | Two function types of which one takes one value and the other several: the note that tells `(a b => ...)` from `((a b) => ...)` (FR-COMP-013 point 2), naming both forms since the types do not say which side the lambda is. |
| `forms differ` | 910 | One arity 1 and the other more. |
| `rests on fault` | 914 | Whether a type of these holds the error type: what is made of them rests on a fault said before. |
| `free metas` | 918 | The unknowns a type still holds, after what is bound. |
| `metas in` | 921 | The unknowns that appear in a type at any depth. |
| `errors through` | 926 | The unknowns of a type joined with the error type are of the error type too: the fault was said where the error is, and nothing that rests on it is said again. |
| `faulted` | 931 | An expression refused: what is said of it, and its type, t, an error. A rule that refuses one uses this and never `said at` alone, which would leave the unknowns of t to be refused again by what rests on them. |
| `error bound` | 935 | An unknown of the error type: a fault about it was said, nothing more is. |
| `constraint place` | 939 | The place a constraint stands for. |
| `constraint kept` | 963 | What waits on an unknown, what is held and what is asked its shape again are each a set, by the place of a constraint and by its number there: a constraint woken by one unknown waits again on the others it reads, so in a list it would stand there twice, and one that reads n unknowns would run 2^n times. | 1.1.68.176 |
| `kept at` | 969 | The constraints a set keeps at a place, by their numbers. |
| `kept without` | 975 | The set without a constraint; as it is when it does not keep it. |
| `constraints in` | 985 | The constraints of a set, by the places they stand at. |
| `wait on` | 989 | A constraint waits on an unknown until it is bound; twice is once. |
| `waiters woken` | 995 | What waits on an unknown, woken: none waits on it any more. | 1.1.68.176 |
| `take woken` | 1002 | The constraints woken at the least node that has any, each once, in the order they woke, and the solution without them; none when none is woken. One that n unknowns woke reads them all in one run. |
| `said at` | 1008 | A diagnostic at a place, said once: a constraint woken again says nothing new. |
| `saying kept` | 1012 | The solution with a diagnostic more, when it is not there yet: it is looked for among those of its place. |
| `all said` | 1019 | What solving said, in the order of the places. Those of one place are in no order that is promised: the report orders them by their words. |
| `place span` | 1023 | The span of a place: written for a node and a pattern; a place a node asks for has its node's. |
| `why words` | 1030 | The words of a diagnostic for the reason two types must be one. |
| `elementwise text` | 1050 | What an element-wise expression holds, for whoever wrote a call in one. |
| `type text` | 1056 | A type as a diagnostic writes it; an unknown that a set holds is written as the types it may be. |
| `texts of types` | 1063 | The texts of a list of types as a diagnostic writes them, joined by commas. |
| `operand types` | 1068 | The type each operand is wanted as by a candidate: its parameters, then the rest; one tuple of the parameters when one operand stands for several (`Spread`). Nothing when the count does not fit. |

When you change a function, change its row.

**The shape of a tensor is a type of its own** (`Shape`, FINDINGS E514, E592, E505). It is a rank with a
size for each axis (`Ranked`), a rank the build does not know (`AnyRank`, what `Tensor[U8]` says), or an
unknown of the solver (`RankMeta`). A list of sizes said all three with the empty list, so a type that
wrote no sizes was taken for one nothing had told yet, and took the sizes of the first value beside it.
- **A shape a type writes holds, or the program stops, or it does not build.** A tensor given where a rank
  or a size is written, and whose own type tells neither, is checked at that place when the program runs.
  Inside a list, a tuple, a function or a member of a union nothing goes over the value there, so it is
  refused, and the message says to give the tensor a name whose type writes its shape first.
- **Why not go over the list and check each**: a cost no line of the program shows, and of a function
  nothing can be gone over.
- **Why not join the unknown shape with the written one**: a tensor of three elements was then read as a
  table of four by four, and stopped at an index the program never wrote, or gave zeros.
- **Why a place waits while part of the type is unknown** (`part untold`): the type of a value reached
  through a local or a call is an unknown when the wanted type arrives. Made one at once, it took the
  shape wanted, and there was no difference left to refuse.
- **Why an operation gets its shape from its letters and not from its row**: the row says a tensor of the
  kind and the element; the axes are those of the letters, which only the node has.

## The element-wise expressions of T (06, loops; FR-COMP-031)

**Why.** `TEEach` is written where T is written from the answer, from the leaves up, like the conversions (`TEInject`, `TESpread`, `TEDrop`), not by a second walk: a node that is a row of the table of scalar operations (the column `ByWords` of its registry row, read through `scalar of`) and gives a tensor, a width of one, a read at the place one gives, or a write at letters or at such a place, becomes one when an operand goes over elements (a read with a letter for each axis, or an element-wise expression) and every other operand is one number. Those under it are opened into its body, so a whole expression is one node. Its letters are those of its read with the most letters; every other read has the first or the last of them (point 2), else the node keeps its operands whole. The check of the lines of `||` reads a write inside one. Not chosen: a pass of its own after T (a second walk of every function to find what the writer of T sees), a node per operation (the lowering would join them again).

| Function or type | File | Line | What it does |
|---|---|---|---|
| `each wrapped` | typed.ridgun | 101 | A node is an element-wise expression when it is an operation of the table of scalar operations (`sc` names the row of a symbol) whose value is a tensor, the width of one (`as U8`), a read of a tensor at the place one gives (`t_(x_i)`), or a write of a tensor at its letters (`a_i = e`, point 16) or at the place one gives (`q_(p_i) = v`, point 14), and an operand of it goes over elements: a read with a letter for each axis it reads (`a_ij`), or an element-wise expression; every other operand is one number for all the elements. It is written `TEEach` from the leaves up: those under it are opened into its body, and its letters are those of its read with the most letters, of which every other read has the first or the last (point 2). Any other combination is not one: the operation takes its operands as whole tensors. |
| `each body` | typed.ridgun | 106 | An operation between whole tensors read as one on their elements, the operands opened; none where it is not one. |
| `one or each` | typed.ridgun | 147 | An operand of an element-wise expression goes over the elements, or is one number for all of them. |
| `each opened` | typed.ridgun | 151 | An element-wise expression as its letters and its body. |
| `eached` | typed.ridgun | 192 | The node `e` as an element-wise expression of the body, over the letters of its read with the most. They are asked of `e` and not of the body: an operand that is an expression itself has those of its own longest read. |
| `letters fit` | typed.ridgun | 207 | The letters of a read are letters of the space, in any order: one rule of indices for the element-wise expression, the product and the transpose (FR-COMP-010 point 2), a read at axes of the space in the order its letters give. |
| `goes over` | typed.ridgun | 261 | Whether a node goes over elements: an element-wise expression, or a read whose kept axes each have a letter (`kept read letters`: `a_(i, 3)`, `a_(i=0..2, j)` too; FR-COMP-010 point 2). |
| `lettered axes` | typed.ridgun | 297 | The letters of the axes of a read, when every axis is kept whole with a letter. |
| `kept read letters` | typed.ridgun | 212 | The letters of the axes a read keeps, each with one and each once, in their order; an axis at a value gives none, and a read that keeps an axis with no letter, or none, has no letters. |
| `value axes letters` | typed.ridgun | 224 | The letters of the axes of a value, in their order: of an element-wise expression, its letters; of a read, those of the axes it keeps. |
| `opened each` | typed.ridgun | 307 | An element-wise expression as the body it holds; any other node as it is. |
| `leaf letters` | typed.ridgun | 315 | The letters of every read with letters in a body: those under an operation, a width, the place of a read or a write by index, the value written; a read with letters is a leaf, and a write at its letters has them. |
| `leaf here` | typed.ridgun | 320 | The letters a node has itself: a read at the letters of the axes it keeps, a loop over its letters, a write at its letters. |
| `leaf below` | typed.ridgun | 334 | The nodes under a node where letters are looked for: the operands of an operation, a width, the places of a read or a write by index, the value written; a read at its letters is a leaf. |
| `axis indices` | typed.ridgun | 347 | The values that place a read or a write by index, an axis at a time. |
| `index placed` | typed.ridgun | 351 | The index of a place by index, at a letter or a name; a letter kept has none. |
| `letters text` | typed.ridgun | 743 | — |

**Why an error of T keeps its operands (law 5, design 01: a fault said at its cause; FR-COMP-010 point 2; FINDINGS E515).** A call no row could be chosen for was written as an error with nothing under it. Stage 5 says nothing of such a call when an operand holds the type of an error, since that operand's fault is said where it stands; but the checks of T that say it (a letter alone read out of the algebra of indices, `index here`) walk T, and they could not reach what the error dropped. So `n = m_(i, j) + 1` said nothing, and the lowering stopped at the error with an internal error, where `n = m_(i, j)` alone was said at the letter. The data could not hold what the checks need (law 1): `TEError` now holds the operands it was written with, typed, and `t kids` gives them, so every walk of T reaches them with no clause of its own. Not chosen: a second home for the fault of a letter alone in stage 5 (the fact would live in two places, law 3); a constraint of stage 5 that only says a fault (a new kind of constraint for one message); a walk of N for faults T dropped (a second walk of the same tree).

**Why a clash of two function types of different arity names both forms of a lambda (FR-COMP-013 point 2, FINDINGS E445).** The requirement asks for a note that tells `(a b => ...)` from `((a b) => ...)` when one is given where the other is expected. Stage 6 sees two types, one function of one value and one of several; which of them is the lambda written in the program the types do not say (an argument applied, a parameter, a candidate's parameter: each can be either side), so the note names both forms and what each is for. It is one rule (`form note`) read by the clash of `equate` and by `none fits`, through every candidate's parameters (`forms note`). A map whose candidates still do not fit when nothing more can be learnt is said as no declaration fitting (`fork left` reaches `open choice`), since an unknown only joins more types, never fewer: no candidate that fails now can fit later. Not chosen: a node table in the solver to know which side is the lambda, which would carry stage 5 into every equation for one note; a note only for maps, which would leave the clash of an argument applied without it.

**Why an operator between two whole tensors, or a whole tensor and a number, is refused (FR-COMP-030 point 5, FINDINGS E436, E443).** The subscripts say which elements meet; with none, `a + b` could mean each element with each, or a product, and the requirement says it does not build. `whole fault` is one rule of `call faults`: an operation of the table of scalar operations that is not a comparison, with two operands that are tensors as wholes (neither a read by subscripts nor an element-wise expression); `==` and `!=` compare two tensors whole. An operation between a whole tensor and a number is outside FR-COMP-030 (its section Not in scope); the compiler before the new line refused it and TS-COMP-030 (the operator matrix, 44 rows) asks for the refusal, comparisons included, so it is refused with the same rule; with subscripts, `a_i + n` gives the number to every element (`TEEach`). Not chosen: taking the tensor signatures out of the registry, which would say "no signature fits" and not what to write; a rule in stage 5, which knows types and not whether an operand was written with subscripts; loosening the 44 rows of the matrix to what the new line happened to build.

**Why one constraint waits on a type for maps and for names with letters (ASSUMPTIONS A158, FINDINGS E375).** A map of the registry is a map of a tensor or of a list by the type of its collection; a left side with letters is a tensor or a name by the type of its value. Both wait on whether a type is a tensor and then write the meaning of their node, so they are one constraint, `OnTensor`, with the kind of choice as data (`ForkMap`, `ForkLetters`, `ForkName`). The word before the `_` of k names is a tensor when one of the k is, so the constraint asks of a list of types, one question where k questions one inside the other would each hold both meanings (FINDINGS E632). A type still unknown at the end is said at the node, with no default. A fold over a collection is the same map (`MapResult`, `FoldedFrom`): its function takes the value so far and the step (`map function`). The faults of the algebra of indices are stage 6 (`index faults`): a letter alone that names a value, an index the result lacks and no other operand of `@` sums, a letter with a value that the result has, a result letter that no read gives; and, out of the algebra, `j=e` and `i=a..b`. Not chosen: a constraint for each (two twins of one wait, law 7); the faults in stage 5 (they need the whole statement, not one equation).

**Why stage 5 writes where each read stands (FINDINGS E467).** What a letter of a read is depends on where the read stands: under the algebra of indices (the value of a left side with letters that is a tensor, or an operand of `@`) a letter alone is an index; out of it, a letter that names a local is a name read, and one that names nothing is a name the scope lacks (FR-COMP-010 point 2). Stage 5 typed every letter alone as an index, so a read out of the algebra whose place asks for another type said a type error first (a tensor where an `Int` is asked), and stage 6 then said the fault at the letter, its cause; FR-COMP-010 asks for the second alone. Now one walk of N (`read algebras`) decides where each read stands, stage 5 asks it before the solution (a left side with letters holds the algebra when its value may be a tensor) and gives a read out of the algebra with a letter that names nothing the type of an error, so nothing is said of it there (`names nothing`); after the solution it writes the same walk, asked with the types now known, into each read of T (`TERead`, the field `Algebra`). Stage 6 reads that field and decides nothing of it: the one fault is said at the letter. Not chosen: stage 6 alone with stage 5 unchanged (the type error comes first, the fault seen being the wrong one); stage 4 saying it where the syntax decides (a second home for the rule of where the algebra holds, law 3, and a left side with letters is decided by its type, which stage 4 does not know); a field on each letter (the letters of a read share where it stands, so one field on the read says it once). Where the type decides (a left side with letters whose value is no tensor), the equations take the letter as an index and the solution decides: the read then stands out of the algebra in T.

**Why stage 5 gives every value of group code its size (FR-COMP-034 points 9 and 11; FR-COMP-047; FINDINGS E486).** A tensor type that writes no sizes says nothing of its shape (`joined dims`): the rows of the registry give such types (`group pick` gives `Tensor[A]`). The size of a group was lost when the node of a value was bound first to the type of its row and the size came after: `s0 = group pick two abcd efgh [5, 4, 1, 0]` was typed `Tensor[U32]` though `picked size` says four elements. So the unknown bound to a tensor that writes no sizes takes the tensor that says them when the two are joined (`then shape`, `end meta`), and the type of a value is the most known of it whatever the order its constraints are met in (law 4: no order that decides). Two unknowns bound to such tensors are made one when they are joined (`sizeless joined`), and an unknown bound through others to such a tensor is bound to the unknown that holds it, not to a copy of the type (`bound through`): a copy kept the shape of the moment, and the operand `v` of `cpu aesenc v k`, after `v = group as u64 s`, stayed `Tensor[Int]` when its conversion was given two lanes. A conversion of widths keeps the bytes of the group it takes (`group as u64` of 16 lanes of 8 bits is 2 lanes of 64): its node waits on the size of its argument and is given n * a / b lanes once it is known (`Regroup`, `regrouped`, `regrouped size`; the lanes and their bits in `kn_lanes`, the rows of the conversions in `kn_regroups`). The result of an instruction is its operands' type (its row), sized as they are. An unknown is joined to the other side as written and not as found (`joined`), so is a value given where a type is wanted and that type (`hold`), and an operation at letters whose operands do not give each letter a size waits on the unknowns that hold its operands of no sizes and runs again when one is given them (`sizeless held`): joined as found, two types with no unknown met in `then shape` and the unknown that held a tensor of no sizes was not given them (FINDINGS E505: the result of `cpu aesenc` given to `group as u32`, bound first to the tensor of no sizes `group as` takes, stayed with no size though its operands had two lanes). A group whose size the type does not write is refused at its operand or at the call that makes it (`lanes faults`, `group sized`, ASSUMPTIONS A188): a group is held as lanes, whose number the build must know. A group written with its numbers has as many lanes as numbers (`listed groups`, `picked size`), the one fact of its size, which its row cannot write: the node holds it as for the positions of a pick. The tensor a shape pattern names (`Tensor[Int * n] v`) has a shape of its own in its clause (`as type`): the clause is chosen by the rank when the program runs (FR-COMP-020), so the reads of the clause of two axes give two axes to `m` and nothing to the parameter, whose type stays the one written; bound to the unknown of the parameter, they gave it two axes and the clause of one axis read a row (FINDINGS E505, places 4 and 5). Not chosen: binding the local to a copy of the type found (the first place of E505, an order that decides); a rank in the type of the pattern joined with the parameter (two clauses of two ranks are one program FR-COMP-020 allows). Not chosen: the operand check following the value back by the form that makes it (a clause for each form and each name of a built-in, a search of the locals for each operand, and a refusal of a value made by a form not listed: a parameter, the result of a function, a choice); the rows of the instructions with sized types (an instruction takes a group of its bytes at any width of lane, as the SHA and AES cases call it).

**Why every size a type writes holds when the program reads it (FR-COMP-010 point 1, FR-COMP-031 points 2 and 15; ASSUMPTIONS A187; FINDINGS E502, E503).** The lowering takes the space of a loop from the sizes the types write (E502), so stage 5 says a number only where the value has it. A size is known (the type writes a number) or not known at the build (a size known at run, `DimRun`, or a type that writes none). A tensor made with a size written as a number has it (`size made`); one made with the value of a name has a size known at run, never an unknown a later join fixes. An operation on elements at letters (`OnLetters`, `on letters`, `letters sized`) waits for its row and its operands; the sizes written at one letter must be one number, else it does not build (`the operands of this operation on elements give the axis of one letter two sizes`), and its result, when it writes no sizes, has the size of each letter; a write at letters is the same rule with the tensor written as an operand (`write sized`). Two values made one by an equation of arms or elements meet by their sizes first (`met by`, `sizes met`): a number and a size not known give not known on that axis, through the unknown that holds each type or the unknown of the size, in whichever order they meet; a type with no unknown is a fact of its own value and stays. A value given where a type is wanted (`Member`: an operand of a call, the result of a function) whose type lacks a number the wanted type writes is checked there once (`hold`, `sizes gained`, the conversion `Sized`, the node `TESized`, lowered as one `Shape (SizesAre …)`); the value keeps its own sizes, so no use of it before that place is given the wanted size, and a value whose type is not yet known waits for it before it meets the wanted size. An equation that says a fact of one node (`picked size`, `AsSize`) is no join of values and keeps `then shape`. A size variable of a result that no parameter writes (`fn :: g Int => Tensor[U32 * _]`) is decided by the function when it runs: at a call it is a size known at run (`callee sized`, `dim decided`), so the use of the result cannot fix it; before, `g 3` given to a parameter of `Tensor[U32 * 4]` bound it to 4 and the loop of that function read a fourth element. Not chosen: refusing a known and an unknown size joined (FR-COMP-010: a free size is any size, and `| c => Tensor[U32 * 4] with 0 | otherwise => made n` is a program the language allows); keeping the number of whichever side met first (an order that decides, law 4); a check in every loop of sizes the types write (the run would compare what the build can, FR-COMP-047). The sizes of the letters come from the reads at them (`lettered operands`): an operation on elements, a width and the left side of a definition with letters (`dims ordered`, `read dim`) take the size of each letter from the types of the tensors read at it, which are known before any operation on them is solved; taking it from the type of the operation under them made the result of `c_i = a_i + b_i` a size known at run when the left side was solved before the operation (FR-COMP-031 point 2: the axes read at one letter have one size). Not chosen: the left side waiting for the operation under it (a value whose type writes no sizes would make it wait for ever). Only a size the value does not know is checked at run (`size gained`: a size known at run, or a variable of the function); two numbers are joined, so a group of 2 given where a type writes 4 does not build, and the value keeps its own size only at the axes checked (`dims held`). The values made one type (the arms of a choice, the elements of a list or a tensor literal) are one constraint, `Meet`, not one equation per value: the meet holds while a value's type is unknown and every value is a tensor or unknown (`values met`, `sizes at stake`; a literal's set of types is not unknown, since it holds no tensor), and when nothing else acts a held meet is joined (`release held`), then joins each value at its own node, meeting by sizes first (`values joined`), so no value is given the size of another and the result does not hang on which arm is solved first. Why not an equation per value held one by one: each equation sees two types, so the first one solved fixes the common type and gives its size to the next before that value is known. Why only while sizes are at stake: sizes are the only thing the meet decides by more than equality; holding a meet with a value of another type would let a literal take its default before the other arm gives it its type. `is tensor type` moved to front/meaning/types, the home of `Type`, so the solver and the typed tree read one function. The reads at letters of a value are looked for through a name a left side with letters bound before (`lettered kids`, `lettered operands`: its tensor meaning), so `d_i = c_i + 2` after `c_i = b_i + 1` takes the letters of `c`; before, it read no letters and did not build. A write at letters of a value at letters is its own kind of access (`AccessLettered`, `write access`): the read of the write joins the element of the value only (`several of`), since the value's axes are its own letters in their order, which need not be the write's (`a_ij = b_ji + c_ji`), and its sizes are joined by letter (`write sized`); joined by place, a transposed write of known sizes did not build. Why not a value type that writes no sizes given to the write: it joined the element of the write into the value before the value was decided, so a wrong element was said at the value as a call on elements, not at the write as two types.

**Why a read at a value or over a range goes over elements (16 R16, the place ruling; FINDINGS E524).** `m_(i, 1) + 10` and `m_(i=0..2, j) * 2` read a tensor at a place whose kept axes each have a letter; the axis at a value, or the range with its letter, is part of the place. `goes over` asked that every axis have a letter, so the operator saw a tensor and a number and refused (`operator + between a tensor and a number needs subscripts`). It now asks what the leaf asks: the letters of the axes the read keeps (`kept read letters`), the one rule for both.

**Why the reads at letters of a function are found once (FINDINGS E491).** An operation on elements states that the axes read at one letter have one size, over every read at letters under it through the operations it is made of (`OnLetters`). Each call found those reads by walking the nodes under it, through every call, so a call nested n deep walked n times n nodes: on the compiler of commit 38 stage 5 alone counted 5.5e9 instructions for `same (same (... k))` 2 000 deep and 17.5e9 for 4 000, against 2.9e9 and 4.7e9 for the same 2 000 and 4 000 calls each bound to a name (run-lowering-size.sh, "a call nested deep"). Now one walk of the function, from the leaves up, puts into a table by node the reads each node makes, from the rows of its operands (`letter reads`), and every equation that asks them reads its row; the reads and their order are those the walk gave before, so no constraint changes. A node under one operand keeps the list of that operand, not a copy. Since 1.1.68.174 the reads of an operation are a tree and no list (next paragraph). Not chosen: an operation on elements taken as one operand at its own letters by the operation around it (it would change what is said when the operands of the inner one are not of one space, or its row is not one of the scalar operations); the reads kept on each node of N (a field of every node for a fact of stage 5 alone).

**Why a tensor of a known rank has unknown sizes, never a type of no sizes (design 05 Shapes; FINDINGS E505).** `Dim = Fixed Int | DimVar Int | DimMeta Meta`, and dimensions unify like types: by union, in any order. A tensor type with an empty list of dimensions stood for "the sizes are not known yet", a value standing for a fact (law 5), and the binding again of the unknown that held it (`then shape`, `shape given`, `sizeless joined`, `end meta`, `bound through`, the waits of `sizeless held` and `regrouped`) depended on the order the constraints came in: each new form of constraint that took such a tensor before its size was a place of its own to repair, and when one was missed A188 refused a right program. Where the rank is known, the sizes are now unknown sizes: the rows on groups write one axis of a free size (FR-COMP-034 point 1: a group is one axis), so each use of `group as`, `group pick`, `group pick two` and a group written has an unknown size of its own (`result decided`: the result size of these rows, which no parameter writes, is the one stage 5 states from the call, not a size known at run as A187 gives the result of a function written in the program); the local of a shape pattern has one unknown size for each size the pattern writes, the clause being chosen by that rank when the program runs; a write at letters keeps the sizes of its value. What stays: a tensor type that writes no rank (`Tensor[U8]` written alone; the rows of the registry over tensors of any rank: maps, folds, element-wise rows, `tensor_from_list`; a shape pattern that writes no size). The design writes no form for a rank not known (`Shape = [Dim]`), so the empty list still stands for it, and the functions above serve only those types; how a rank not known is written and how it meets a known one is asked of the design session (2026-12-20). Not chosen: a rank variable written here (a change of the type of T, which is the design's); every tensor of no rank written taken as rank 1 (wrong for the rows over tensors of any rank).

**Why the heads of a union are constructors, and not its members (ADR-0039 rule 5, FR-COMP-045 points 2 and 5, FINDINGS E678).** A value of a member is a value of the union as it is, so nothing in it says which member it came through, and a match cannot ask. With the members as heads, a constructor two of them reach belonged to neither, and stage 9 refused the program. The heads are what a test can tell: each constructor once (`leaves`), and one member for each type the registry holds as a word or a block of its own (`cat_told`). A member written whole, `(ReplyErr e)`, is a pattern of several heads; heads no row tells apart are tried as one (`heads alike`), so a match over members costs a test for each member written and not for each constructor. Not chosen: to give a shared constructor to the first member that reaches it, which makes `(ReplyErr e)` take less than a `ReplyErr`; and a row for each constructor of a member, which multiplies with the values matched.

**Why the unions are walked once, and the heads of a type are a table (FR-COMP-045 points 1, 5 and 6; FR-COMP-047 point 6; FINDINGS E719).** The search of a union that holds itself, and that of its constructors, followed every way from member to member: a union two members reach was entered twice, one they both reach through two more was entered four times, so n unions one over the other cost 2 to the n. `union rounds` enters each union once, for all the unions of the program, and a union met again on the way to itself closes a way round; it is said once, at the union of the way declared first. The constructors a value of a union may be in are read from the heads of the union, and those of one name and number of fields are found by what they show (`ctor under name`), not by comparing each with all the others.

Stage 5 asked the same graph whenever a value of one type met another type wanted: `member path` followed every way down for the member that leads to the type. It now asks each union for the member that holds the type, by the number of the type (`UnionMembers`), and enters each union it holds once (`way sought`). A table of every type each union reaches was not made: it would hold, for n unions one over the other, the square of n.

The heads of a type were worked out again at every pattern of it, and the head that stands for a member was looked for among all of them, so a match of n members with n arms cost n times n. They are now worked out once for each type, when the catalog is made (`catalog made`), with the table of those that stand for a type held (`th_seats`). They are made from the members up (`heads entered`): a union joins the heads of the unions it holds, already made, so n unions one over the other do not walk everything below them n times.

**Why the reads under an operation are a tree, and what they tell is gathered once (FINDINGS E710).** The table of E491 gave every node a list of its reads, so an operation nested n deep held n of them and each of the n operations went over its own: a sum of n reads cost n times n in the constraints, in the types noted for the end and in the memory. The program is a tree, so the reads are one too: an operation holds the reads of its operands as they stand (`LettersOf`, by its node), and what they tell of the letters is the letters of the longest read, the set of all, and each size met at a letter once (`LetterSizes`): three facts that join by pairs, in the order the reads are written, so the answer of an operation is that of its operands joined. It is gathered once, when every read under the node has its type, and kept by the node (`sv_lettered`); every operation above reads it. What is decided is what the lists decided: a letter the longest read lacks still leaves the whole without a shape, and two numbers at one letter are met however many operations lie between them. The same holds in T: whether an operation is an element-wise expression is asked of the letters of its operands before they are opened (`eached`), where one that is an expression already has the letters of all its reads. Not chosen: the result of the inner operation as the one operand of the outer (E491 says why not); fewer constraints, one for the outermost operation alone (each operation gives its own node a type).

**Why a constraint has a number (law 3; FR-COMP-047 point 11; FINDINGS E940).** A constraint is woken by each unknown it reads, and waits on each, so it is met many times and must be known as one. It was known by what it says: to ask whether it
stands in a set was to compare it whole, and one that holds the types of n items, woken by n unknowns, cost n times n unless the two were one block and the comparison stopped there. How long the check took hung on what the program shared. Each constraint has a number from the
moment it is posed (`posed`), the sets are tables by it, and nothing compares what two of them say. Two that say the same, posed at two moments, are two: the second finds nothing left to do, and what it would say is said once by its place and its text (`said at`). Not chosen: the place of a
constraint as its name (a call poses one for each argument at one place); the comparison that ends at a shared block alone (it mends the time of this program and leaves the sharing to decide it).

**Why what waits on an unknown is a set (FINDINGS E710).** A constraint that is woken and still cannot act waits again on the unknowns it reads. In a list it then stands twice where it stood once, and each copy woken does the same: a read of n indices ran 2^n times, and a tensor of 17 dimensions took 53 s. The constraints that wait on an unknown, those held to the end and those asked their shape again are now one type, a set by the place of each constraint (`constraint kept`, `constraints in`), and one function wakes what waits (`waiters woken`); the three functions that bind an unknown had each a copy of it. A constraint that needs every type it reads waits on one of them at a time (`read of`, `operated`). Not chosen: each constraint woken met once in a round, as before E600 (it hides the copies where all are woken together, and leaves the order of the rounds to decide what is said).

**Why a part of a type comes down with the type (FR-COMP-031 point 15; ASSUMPTIONS A187; FINDINGS E600, E711).** What is known of a shape only comes down: a name given a tensor of 4 by 4 in one arm and one of no written sizes in the other has no shape known. A constraint that makes a type of the shape it reads (a row of a tensor, an operation at letters) keeps the shape it read, and is refused if it was lost (`reads kept`). A constraint that gives a part of a type as it is makes nothing: what a function gives, what it takes, a field of a record, an element of a list. The part was copied when the constraint was met, so a loss that came later did not reach it, and a program was refused that the requirement runs with a check. These constraints are noted with those that make two types one (`split type`, `shape noted`), and what each makes one and what each puts at a place are read from the types as they are now (`made one`, `values put`), in one table for all of them; the steps at the end (`given lower`, `equal kept`, `asks raised`, `shape kept`) know no constraint by its kind. Which places are asked again is decided by what changed and by nothing else (`shapes lowered`): each place noted waits on the unknowns its types go through, the one function that brings a type down wakes them (`lowered to`), and the place runs once however many of its unknowns woke it (`woken once`). It is the table and the order of the solver itself (`wait on`, `take woken`), so the stage has one way to ask a constraint again. The work is the places and the changes; a type comes down as many times as it has sizes and a rank to lose, so the changes end. Not chosen: every place gone over until nothing changes, in the order of the program or in both orders: a chain that goes from a name to its use and, in a call inside a call, the other way costs its length times its length (FR-COMP-047 point 11); holding the choice until every arm is known, which does for tensors alone and would leave a function's parameters untold; an unknown for each part of a type, which every type would pay for.

**Why a choice is stated by its callee and written out when it is met (FINDINGS E667).** An operator has a row for each pair of types it takes, some thirty for `+`, tensors of each element among them. The constraints of a function are all stated before the first is met, so a `Choose` with its candidates held thirty signatures, their variables renamed for the place, for every operation of the function at once, and one of them was kept: 38 KB for each `+`, of the 50 KB a line of calls and sums cost at the peak of the whole compiler. `ChooseOf` holds the callee and the numbers of its place; `offer opened` writes the candidates when the constraint is first met, and the choice that waits holds them from there on. Not taken: candidates shared by all the places of an operator, which holds for a row with no variable and not for the rows of tensors, whose sizes are unknowns of the place; and a smaller candidate, which leaves the product of rows and places.

## `lib/front/check/constructors.ridgun` (62 lines)

What the matrix of patterns (front/check/matrix) knows of the types of a program: the constructors of each, in the order of their rows, each with what its signature says it is; the type of lists; what tells whole the values of a type the registry holds. And the constructors of one name. The checks, the lowering and the layout ask the same table, so they cannot differ on what a type holds. What the matrix knows of the types: the variants each type declares, the parts of each, what each member of a union holds, the type of lists, and what tells whole the values of a type the registry holds as a word or a block of its own.

| Function or type | Line | What it does |
|---|---|---|
| `catalog of` | 27 | What the matrix knows of the types: the variants each type declares, the parts of each, what each member of a union holds, the type of lists, and what tells whole the values of a type the registry holds as a word or a block of its own. |
| `kinds of types` | 31 | — |
| `type told` | 34 | — |
| `variants by type` | 41 | The constructors of each type, in the order of their rows, each with what its signature says it is: an `expand type` names its type, and the owner stage 3d found is the one that holds. A constructor with no signature was said in stage 3d, and the program is refused. |
| `variant of type` | 44 | — |
| `ctor told` | 50 | A constructor by its parts: a member of a union has one, the value it holds. |
| `ctors named` | 55 | — |
| `ctor if named` | 58 | — |

## `lib/front/check/givens.ridgun` (244 lines)

What stage 5 reads of the symbols and of the registry, once for a program and before its first function (11): the types its equations name, the rows of each operator, the makers of agents, the members of each union, which parameters of a type follow a member (ADR-0039 rule 4), the constructors of each kind of quota. What stage 5 reads of the table: the types the language names, and the rows that act on them.

| Function or type | Line | What it does |
|---|---|---|
| `known of` | 29 | What stage 5 reads of the table: the types the language names, and the rows that act on them. |
| `orders of rows` | 53 | The order each row of the operators that compare two values asks, by the number of the row, that of the symbol they are read by among them. |
| `orders noted` | 56 | — |
| `order of row` | 60 | — |
| `operator syms` | 65 | — |
| `operators typed` | 72 | The rows of each operator, by the symbol the operator is read by: each with its type, as its row signs it (`typed rows`). |
| `rows noted` | 75 | — |
| `row signed` | 79 | — |
| `lists of` | 83 | The rows of `listed groups`, each with the place of the list that gives the size of its group. |
| `lanes of` | 87 | The type of each lane of a group, with its bits (`group elements`). |
| `lane row` | 90 | — |
| `regroups of` | 97 | The rows that see a group at another width (`group widths`), each with the type of the lanes of the group it gives; i is the type of whole numbers, the lane of `u64`. |
| `regroup rows` | 100 | — |
| `width lane` | 105 | — |
| `pick rows` | 113 | — |
| `met notes` | 117 | The notes of the registry whose two types are rows of the program (`type notes`). |
| `met note` | 120 | — |
| `makers of` | 126 | The agent forms of the registry, each with its row and the type of what it makes. |
| `maker row` | 129 | — |
| `made type` | 139 | The type symbol of what an agent form makes, by the type the registry writes for it. |
| `made row type` | 145 | — |
| `read pair` | 149 | — |
| `prim named` | 153 | A type of the registry with no parameters by the type it writes: a primitive, or a type named. |
| `prim or error` | 159 | — |
| `members told` | 164 | The members of each union, in the order they are declared (`grouped` puts each before those it has). |
| `member of union` | 169 | — |
| `union told` | 174 | — |
| `type of member` | 180 | The type a member holds, by its number: none for one with no signature. |
| `held types` | 187 | — |
| `StandsBy` | 194 | What a place in a part rests on: it follows a member when each parameter it is given to does, by the type and the place of each; or it never does. |
| `ParamsStood` | 197 | The parameters that never follow; and by the type of a parameter, those that rest on it, each with its place. |
| `follows by type` | 204 | For each type whose values are made of parts, whether each of its parameters follows a member (ADR-0039 rule 4: `Result T ReplyErr` holds where `Result T AppErr` is expected): the types some constructor makes, and the list, whose parts are its items. A parameter that stands in a function type, in a tensor or in a type made of no parts (`Agent`) does not follow, for the member would be given a value of another; nor does one that stands where a parameter that does not follow is given. So each parameter is a node, and what the first ones reach is lost. |
| `params counted` | 213 | — |
| `makes type` | 219 | Whether a row with that result is a constructor of type t: a field of it gives what it holds. |
| `parts stood` | 223 | — |
| `places under` | 231 | — |
| `param stands` | 237 | — |
| `param stood` | 242 | — |
| `params resting` | 247 | — |
| `params of made` | 250 | — |
| `scope ctors` | 262 | For each kind of quota whose value is made of two constructors, those of each type that has the two (ASSUMPTIONS A127): the program declares the type, so the names are all a quota has of it, and one of them in a type without the other is no part of a quota. |
| `scope ctor pair` | 265 | — |
| `ctors paired` | 273 | Those of some constructors whose type has one of the others too. |
| `rows written` | 279 | The rows of the registry written for a built-in of that name. |
| `row if written` | 282 | — |

## `lib/front/check/wording.ridgun` (43 lines)

How a diagnostic of the checks names what it is said of: a function by its written name, a local by the word written where it is bound, a node as it is written in its file. A function as a diagnostic says what it stands in. A node as it is written in its file.

| Function or type | Line | What it does |
|---|---|---|
| `naming of` | 21 | How the diagnostics of a function write its symbols, its locals and its holder. |
| `source shown` | 25 | A node as it is written in its file. |
| `local written` | 31 | A local by the word written where it is bound. |
| `word at place` | 36 | — |

## `lib/front/check/deeds.ridgun` (131 lines)

What the functions of a program do (11 §8): who calls whom, and which calls act; the leaves that judge a program read it. The facts for one function: whether it acts, and whether it may wait. The facts for every function of the program, by its symbol. What the marks read of the program: the functions by their place in the graph, the place of each by its symbol, and the rows.

| Function or type | Line | What it does |
|---|---|---|
| `Thing` | 21 | What code may touch: what is outside the program; its agents, with the messages they have; the tensors parameter j of the function holds; one made at a node; a `mut` local; a tensor read where names are not followed; and whatever a function given as parameter j does. |
| `Touch` | 24 | What code reads and what it changes, each thing once. |
| `Holding` | 27 | What a value holds: the tensors it is or has inside, and what a call of a function it is or has inside may do. |
| `Demand` | 31 | What the function given as parameter j must not do, since lines with no order call it: act outside the program, or change a tensor. |
| `Deed` | 34 | What a function touches, and what the value it gives holds, as its caller sees them; and what it asks of the functions it is given. |
| `Marks` | 37 | The facts for one function: whether it acts, and whether it may wait. |
| `Facts` | 43 | The facts for every function of the program, by its symbol. |
| `CallGraph` | 47 | What the marks read of the program: the functions by their place in the graph, the place of each by its symbol, and the rows. |
| `no marks` | 49 | The marks of a function that does nothing: no act and no wait. |
| `bare marks` | 53 | The marks of one node: whether it acts and whether it may wait. What it touches is read of a whole function, whose locals say what a node is given. |
| `no touch` | 57 | — |
| `holds none` | 60 | — |
| `no deed` | 63 | — |
| `things joined` | 66 | — |
| `touch joined` | 69 | — |
| `holding joined` | 72 | — |
| `touch over` | 75 | — |
| `holding over` | 78 | — |
| `touch size` | 81 | — |
| `holding size` | 84 | — |
| `deed size` | 87 | — |
| `is tensor thing` | 90 | — |
| `is done by` | 96 | — |
| `program graph` | 100 | — |
| `places of symbols` | 104 | The place of each function by its symbol. |
| `place put` | 107 | Gives a function the next free place number and advances the counter. |
| `calls of` | 112 | The edges of the call graph from the function at place k: the functions of the program it calls, takes as a value, or calls in a closure it makes. |
| `calls under` | 118 | The places in the graph of the functions an expression calls. |
| `callee place` | 122 | The place in the graph of calls of the function an expression names. |
| `facts for` | 132 | What is found so far of a function: the settling starts from nothing found, and a table has no entry for a function of which nothing is. |
| `deed for` | 137 | — |
| `acts here` | 144 | Whether one node acts by itself: a call of what acts, a function that acts given as a value, a function held by a local, a call of a value, a write. |
| `callee acts` | 155 | Whether calling a symbol does something besides computing a value: for a row of the registry when its row says it acts, or it is idempotent; otherwise its marks. |
| `facts begun` | 162 | Every function with nothing found of it yet, and the types that hold a tensor or a function. |
| `touch leaf` | 168 | — |
| `may touch` | 173 | — |
| `holds function` | 177 | Whether a value of a type has a function in it: only such a value does anything. |
| `held of type` | 183 | What is kept of a value by its type. Only a value with a function in it does anything. One of a type variable is called by no code that does not know its type: it can only be given on, and what the function it is given to does with it is said of that function where it is named or written, whose parameters are taken for unknown there (`unknown holding`, `done anywhere`). |
| `seen outside` | 191 | The part of what a function touches that is not its own: its `mut` locals and the tensors it makes are. |
| `held outside` | 194 | — |
| `is own thing` | 197 | — |
| `has order` | 204 | Whether the changes of a thing have an order the program sees. Two messages of lines that do not need each other have none: an agent takes them as they come (ASSUMPTIONS A235). |
| `touches outside` | 209 | Whether code of function s reads or changes what is outside the program, which may change by itself, so that it matters when it does. A function given to it does when one that some call gives there does. |
| `is outside` | 212 | — |
| `asks of` | 219 | — |
| `demand place` | 222 | — |

## `lib/front/check/offering.ridgun` (276 lines)

What stage 5 knows of the symbols, and the candidates a callee offers at a place (11 §4): each signature with its variables made unknowns of the place. The leaves that state what must hold and those that solve it read them. What stage 5 reads of the symbols: the signatures; the type symbols of lists and tensors; the types `Bool`, `String`, `Int` and `()`; the types a literal with digits may be, and with a point; each element type of a tensor that is read as another, with it (a whole number is read as `Int`); the agent forms; for each type with constructors, which of its parameters follow a member (ADR-0039 rule 4); for each kind of quota whose value is made of two constructors, the constructors of those names (`scope wraps`); the rows of the built-in that lists the elements of a tensor (`elements listed`); the members of each union, by the union; the types some member holds; how each map of the registry maps (`kn_maps`); what it says where two built-in types meet; by the number of each row that compares two values, the order it asks (`ranking row`, `sameness row`).

| Function or type | Line | What it does |
|---|---|---|
| `Known` | 30 | What stage 5 reads of the symbols: the signatures; the type symbols of lists and tensors; the types `Bool`, `String`, `Int` and `()`; the types a literal with digits may be, and with a point; each element type of a tensor that is read as another, with it (a whole number is read as `Int`); the agent forms; for each type with constructors, which of its parameters follow a member (ADR-0039 rule 4); for each kind of quota whose value is made of two constructors, the constructors of those names (`scope wraps`); the rows of the built-in that lists the elements of a tensor (`elements listed`); the members of each union, by the union; the types some member holds; how each map of the registry maps (`kn_maps`); what it says where two built-in types meet; by the number of each row that compares two values, the order it asks (`ranking row`, `sameness row`). |
| `ranking row` | 57 | Whether a declaration is the row of a comparison that ranks its operands, as `<` does; tensors have none (FR-COMP-020 point 10). |
| `sameness row` | 63 | Whether it is the row of `==` or `!=`, which ask no size of two tensors. |
| `UnionMembers` | 70 | The members of a union: the one that holds each type, by the number of the type; those that hold a union; and all of them, in the order they are declared. |
| `candidates` | 75 | The candidates of a callee at place (n, k) with `argc` operands: each signature of each symbol, its variables made unknowns of the place, numbered one after another so no two candidates share one. |
| `callee sigs` | 79 | Each signature a callee may be of, with its symbol. |
| `sym sigs` | 82 | The signatures of a symbol, each paired with the symbol, its result as `result decided` gives it. |
| `result decided` | 89 | A size variable of a result that no parameter writes is decided by the function when it runs: at a call it is a size known at run (FR-COMP-010 point 1, ASSUMPTIONS A187). A row whose result size stage 5 states from the call (the groups a list makes and those seen at another width: `picked size`, `Regroup`; A188, the build knows the size of every group) keeps it an unknown the call fixes. |
| `result stated` | 94 | Whether stage 5 states the result size of a row from the call: a group a list makes (`kn_sized_by`, `picked size`) or a group seen at another width (`kn_regroups`, `Regroup`); A188. |
| `made candidates` | 97 | Builds a candidate for every signature, giving each its own range of variable numbers. |
| `forms at` | 105 | The ways a declaration takes argc operands: all its parameters; fewer, a function of the rest (FR-COMP-014); one operand for several parameters, their tuple or the first of them. |
| `partial of` | 113 | The candidate that takes only the first given number of arguments and returns a function of the rest. |
| `candidate at` | 117 | What a function may be at a call: its signature with new unknowns for its variables, its rest as long as the operands left. |
| `callee sized` | 133 | The result of a signature with each size variable no parameter writes a size known at run. |
| `dim decided` | 141 | — |
| `dim var in` | 148 | Whether size variable j is written among the dimensions of a type. |
| `packed rest` | 158 | A variable a rest is written as stands for the operands it takes, packed as a message is: of one, its type; of several, their tuple; of none, `()` (FR-COMP-009 point 2: `ask r 7`, `echo a b`). |
| `inst replaced` | 162 | Replaces a metavariable in an instance by a type, when the instance is a type. |
| `meta replaced` | 167 | A type with an unknown of it replaced by a type. |
| `inst at` | 178 | Variable j as the unknown it became: a size when the signature writes it only among dimensions. |
| `set at` | 183 | The variable of a set and the types of its members, put in place. |
| `maybe put` | 186 | Puts the variables in place in an optional type. |
| `rest types` | 192 | The type of each operand the rest takes: an unknown of its own when the rest's type is a variable; else the rest's type, one for each. |
| `var as type` | 199 | Whether variable j is written as a type, not only as a size. |
| `put vars` | 210 | A type of a signature with its variables made the unknowns of the candidate. |
| `put dim` | 221 | Puts the variables in place in a dimension: a variable becomes a metavariable, other dimensions stay. |
| `owner sym` | 227 | The union that owns a symbol, if any. |
| `offer opened` | 236 | An offer read, when it is first met: the choice of its candidates, written for its place. The offers of a function are met one after the other, each narrowed to the one that fits as soon as its operands tell, so few are written at once. An operation on elements read at letters gives a tensor of the shape of its operands, which its row does not hold: the shape is an unknown of the node (`RankMeta`, one for all its rows), told by `OnLetters`. |
| `shape told` | 246 | The result of a row with the unknown of the node for its shape, when the row writes none. |
| `one or many` | 251 | Whether a choice has one candidate (the wanted type fits) or several (a member of them). |
| `maker of` | 256 | The agent form a callee is, if it is one. |
| `maker is` | 260 | Keeps a maker when its symbol is the given one, otherwise the accumulator. |
| `callee cands` | 268 | The candidates of a call of one signature, the only one that hands its parameters down: a call of several has its candidates made once, where its constraint is first met. An agent form has none: its rule reads its operands. |

## `lib/front/check/meetings.ridgun` (257 lines)

Whether each `||` line is the same program whatever moment is picked for it (05, the place of each `||` line, the refusals; FR-COMP-003 point 3). The code a line serves is walked in the order it runs: what is done before the first use of the line may not change what the line reads, nor read or change what the line changes; and two lines used together, neither of which needs the other, may not meet either. What each of them touches is read from the marks (front/check/reaching). Two things that cannot be told apart are one. ── Things that may be one ── Whether two things may be the same: two parameters may be given one tensor when a tensor of one type may be in both; what a function given does may be done to anything whose changes have an order.

| Function or type | Line | What it does |
|---|---|---|
| `may be one` | 29 | Whether two things may be the same: two parameters may be given one tensor when a tensor of one type may be in both; what a function given does may be done to anything whose changes have an order. |
| `param typed` | 42 | — |
| `one tensor type` | 47 | — |
| `share type` | 54 | Whether some type is of both: a variable of the signature stands for any, so `Tensor[A]` and `Tensor[Int]` may be given one tensor. The sizes are not asked: a size not written is any. |
| `stands for any` | 63 | — |
| `LineMet` | 70 | A line that has no order with what is done before its first use, or with another line; and the things both touch. |
| `line meetings` | 72 | — |
| `line met` | 79 | Line k against what was done before it: by the code, and by each other line computed by now or with it (`beside`) that neither needs the other. |
| `touched near` | 89 | What the code around a line does to the things that may be one with x: `far` are those the function is given and those outside it. What a function given may touch is asked of the things made here by their kind, for no two of a kind differ in it. |
| `demands of` | 100 | What lines ask of the functions the program gives as parameters: a pair of things of which one is what such a function does. |
| `demand on` | 107 | — |
| `function asks` | 114 | What a function asks of those it is given: what its own lines ask, and what the functions it hands them to do. |
| `line faults` | 122 | The faults of the `\|\|` lines of the functions fs, whose places `placed` gives, and of the calls that give a function to one whose lines ask something of it. |
| `lines judged` | 128 | Whether something may be said of the lines of a function, or of a function it gives. |
| `judged here` | 131 | — |
| `faults of lines` | 137 | — |
| `line refused` | 159 | A fault of a line, said at its value. |
| `function said` | 165 | A function given that does what the lines of the function called may not have done. |
| `is local set` | 177 | — |

## `lib/front/check/needing.ridgun` (148 lines)

The `||` lines of a function (05, the place of each `||` line): which lines each needs, which names of the code it serves it reads, and how a node runs what is under it, which says what is read on every path. The place of each line (front/check/placing) and what is refused of them (front/check/meetings) read it here. A line: what it binds, the lines its value reads, itself among them, and the names bound in the code it serves that it reads, by itself or through those. The lines of a function, each by the number of the node of its value; the line that gives each local; those that change something outside their value, or need the value of one that does; and the rows. How a node runs what is under it: nothing but the one part, for a group of lines, which does nothing itself; all its parts, in order; one part and then the rest, which reads the locals bound; a choice;

| Function or type | Line | What it does |
|---|---|---|
| `LineWritten` | 24 | A line as it is written: what it binds, the lines its value reads, and the names bound in the code it serves that it reads. |
| `LineReach` | 27 | What a line needs: the lines its value reads and what these read in their turn, itself among them; and how many lines they are. |
| `LineOf` | 30 | A line: what it binds, the lines its value reads, itself among them, and the names bound in the code it serves that it reads, by itself or through those. |
| `LinesRead` | 34 | The lines of a function, each by the number of the node of its value; the line that gives each local; those that change something outside their value, or need the value of one that does; and the rows. |
| `LineStep` | 39 | How a node runs what is under it: nothing but the one part, for a group of lines, which does nothing itself; all its parts, in order; one part and then the rest, which reads the locals bound; a choice; two operands of which the left may decide alone; one part and then a body under a quota, whose limits hold for what is done in it; or as one thing, which reads these locals: a local, a function made, a loop. |
| `lines read` | 48 | — |
| `reader noted` | 59 | — |
| `lines outside` | 63 | The lines that touch what is outside the program, or need the value of one that does: those that do, and what is reached from them along the lines that read each. |
| `line bind` | 68 | — |
| `line giving` | 71 | — |
| `line direct` | 75 | A line with what its own value reads. |
| `givers among` | 80 | — |
| `lines closed` | 84 | Each line with all it needs, those it reads before it: what a line needs is what one of those needs and the little it adds. |
| `part closed` | 91 | The lines of one part, which read each other when they are several, so that all need the same: from the most that a line they read needs, what that lacks is added. |
| `larger reach` | 99 | — |
| `reach grown` | 105 | A reach with some lines and what they read: where one is in it already, all it needs is. |
| `reads of line` | 111 | — |
| `lines for locals` | 117 | The lines the locals ls need: those that give them, with the lines these read. |
| `lines wanted` | 122 | Those of some lines not computed yet, with what they read, each after those it reads. `left`: whether a line is one of them; what a line computed reads is computed, so the walk goes no farther there, and all the uses of the lines of a function cost what those lines read. |
| `due reached` | 125 | — |
| `line as written` | 133 | A line as it is written, by its number; none for a number that is no line. |
| `line closure` | 138 | — |
| `bind of line` | 143 | — |
| `step at` | 149 | — |
| `left may decide` | 164 | Whether a call is `and` or `or` of two truths, whose left operand may be the answer. |
| `steps under` | 172 | — |
| `whole expression` | 183 | Whether a node runs whatever is under it, and nothing decides in it. |

## `lib/front/check/placing.ridgun` (323 lines)

Where each `||` line is computed (05, the place of each `||` line; FR-COMP-003 point 3). A line is a value with no fixed moment: it is computed once at most, between the start of the code it serves and its first use, and not on a path that does not use it. The tree says, for each node, the lines the code there may read and those it reads on every path, and the place of a line is before each node every path of which reads it. A path may meet several places of one line: the first computes it, and where paths meet, the code after them is written for each set of lines the ways to it have computed (06, `JoinAt`), so nothing is asked when the program runs. The module is `placing` and not `places`: a function may not begin with the name of a module imported (ADR-0028). The lines the code of a node may read, and those it reads on every path. An arm with what the arms after it need, those they read on every path when there is one.

| Function or type | Line | What it does |
|---|---|---|
| `LineNeed` | 31 | The lines the code of a node may read, and those it reads on every path. |
| `EveryPath` | 34 | The lines read on every path of a code; and those of them read before any statement in it is done, which are needed at the point where it begins. |
| `ArmAhead` | 37 | An arm with what the arms after it need, those they read on every path when there is one. |
| `LineWalk` | 41 | What a node is told from above: the locals bound so far; the lines computed on every way to it; those every path from here on reads; and those the code after it may read. |
| `PlacesMade` | 46 | What the walk has made where it stands: the places so far; the lines computed on every way there; and those every path from there on reads that are not computed yet and may be at any moment, by the turn from which all their names are bound, then by their number. A line leaves the last when it is computed, so those that can be computed at a node are met once, and no node goes through the others. |
| `PlacesAsked` | 50 | What the walk asks of a function: its lines; what each node needs; and the turn from which all the names of a line, and of those it reads, are bound, none said of a line that reads a name bound nowhere in the code it serves; the turn of each name; and the lines of the groups in the code it walks. |
| `LinePlaces` | 59 | The lines computed before each node, in the order written; those the code may read from the result of an arm on, and those it may read after a choice or a condition, by the node; and each line read before a local it needs is bound, with that local; and each line that has nothing to choose. |
| `no line places` | 66 | — |
| `LineRoot` | 71 | The trees each walked from its own start: the body, the value of each line, and what is under a node that runs as one thing. Each has the lines of the groups in it, for a line of a group around it is a name it is given. |
| `line roots` | 73 | — |
| `own lines` | 76 | — |
| `roots under` | 79 | — |
| `no need` | 87 | — |
| `no path` | 90 | — |
| `always read` | 93 | — |
| `read at point` | 96 | — |
| `paths joined` | 99 | — |
| `needs joined` | 102 | — |
| `need at` | 107 | — |
| `needs of all` | 112 | — |
| `need put` | 117 | The needs of a node and of those under it, the last first; a node that needs no line has no entry. What the body under a quota reads is no need of the node on every path: it would be a reason to compute the line sooner, out of the quota. |
| `nothing to place` | 128 | Whether no line is placed at a node of this need, nor under it. |
| `serves lines` | 131 | — |
| `need by parts` | 136 | — |
| `left outside` | 156 | What a set of the lines read in the code of a group is outside it: its own lines are named nowhere else, and what they read there is read with them. |
| `reads outside` | 163 | — |
| `known paths` | 168 | — |
| `arms ahead` | 174 | Each arm with what those after it need, in the order written. |
| `arm put ahead` | 177 | — |
| `needs from` | 183 | What a list of arms needs, asked from its first: what each may read; and what every way through them reads, none said when there is no arm. |
| `on both ways` | 198 | What is read on both of two ways, the second perhaps not there. |
| `takes all` | 204 | Whether an arm is asked for every value: some way of it takes all. |
| `takes any value` | 207 | — |
| `line places` | 215 | — |
| `reads beside` | 232 | Of the lines of one code, those each reads. |
| `reads within` | 235 | — |
| `needs settled` | 241 | What each node of a function needs. |
| `NameTurns` | 245 | The turn of each name the code binds, in the order it runs: what a value binds inside it comes before the names it is given. |
| `root turned` | 248 | A root's names after those of the roots before it, which are the ones around it, with the last turn before its own. |
| `names turned` | 251 | — |
| `name turned` | 256 | — |
| `lines ripe` | 262 | The turn from which each line can be computed: that of the last of its names, and no sooner than each line it reads. |
| `line ripe` | 267 | — |
| `root put` | 277 | The places of the lines of one code, walked from its start: those of the groups in it. A line around it is computed before it, and is a name it is given. |
| `still to compute` | 285 | Whether line k is one of the code walked that is not computed where the walk stands. |
| `way put` | 290 | A code that a run may begin and may not: the start of a function, an arm, a right operand. Here, and where the code of a group begins, and nowhere else, it is asked which of the lines read on every path are not computed. The places are those met in it; what is known after it is what was before. |
| `served put` | 297 | The code that a group of lines serves: from here on, and not before, a line of it may be computed. |
| `lines noted due` | 303 | — |
| `due noted` | 308 | A line that touches what is outside the program is no line to compute at any moment: the outside may change by itself, so the line is computed where its value is first needed, before that expression and no sooner, which is the moment the program asks for it (FR-COMP-003 point 3). |
| `lines put` | 316 | The lines computed before node e and before those under it; a node that reads none has none. |
| `lines at node` | 327 | The lines whose place is the node itself: those it reads on every path, where the node is a name, or a whole expression, which needs all its parts at one point whatever order they are written in. The values one choice is made on are such parts: they are needed before its first arm. A line that touches what is outside the program is not brought over a statement inside the expression: it is computed where what comes after that statement needs it. |
| `needed at point` | 338 | The lines an expression of this need has computed before it: those it reads before any statement in it, and of the rest those that may be computed at any moment. |
| `lines here` | 347 | The lines computed before a node: its own, those computed on every way to it left out; and with them, where there is one, those read on every path from there on whose names are all bound and that change nothing. Any moment from the start of the code to the first use is the same program, so lines that can run at the same time do. |
| `due by now` | 361 | Those of the lines due whose names are all bound at a turn: the first of them, as they are in the order of their turns. |
| `lines now known` | 367 | These lines are computed: known from here on, and due no more. |
| `line known by` | 370 | — |
| `lines gone through` | 378 | Lines that every way through a node has computed, with all they read. |
| `bound too late` | 385 | The names a line needs that are not bound where it is first read, each with the line. |
| `late names` | 390 | — |
| `lines grown` | 400 | The lines at a node, each once, in the order of their numbers: a node and what converts its value have one number. No lines, no entry. |
| `node read first` | 408 | The node whose code runs first: a `mut` local set is lowered as the value it is set to. |
| `lines put under` | 416 | The places under a node, each part told what comes after it. What an arm, or a right operand, computes is not known on every way after it, so what is read after a choice is no reason to compute a line inside it; nor is what is read after a quota, whose limits would hold for it. |
| `first then perhaps` | 438 | Two parts of which the second may not run. |
| `names come to` | 444 | — |
| `parts put` | 450 | The parts of a node that runs them in order, each told what those before it computed and what those after it may read. |
| `arm lines put` | 454 | An arm: its condition, after which come its result or the arms after it, the condition itself again where the arm has several ways; then its result. |
| `first nodes run` | 470 | The nodes that run before anything else in the code of a group: the first statement, what a choice is made on, its first condition, the left of `and` and `or`. |
| `line alone` | 484 | The one line of a group whose value the first expression of the code it serves needs, on every path: written plain it is the same program. |
| `line needed` | 492 | Whether every path of a node of this need reads line k before anything is done in it, by its names or by a line it names. |

## `lib/front/check/reaching.ridgun` (253 lines)

What the code of one function touches (05, the marks `writes p`; FR-COMP-003 point 3): what each local holds, and what each node reads and changes, in the words of its function, given the marks of the functions it calls. What code touches is a few things: a tensor, a `mut` variable, and all that is outside the program, which is one thing. Stage 6 asks it to settle the marks (front/check/marks) and to judge the `||` lines (front/check/meetings); it keeps nothing. The function whose code is asked, with the rows and the marks of the functions known, what each of its locals holds, and those that are `mut`. ── What the locals of a function hold ──

| Function or type | Line | What it does |
|---|---|---|
| `TouchEnv` | 22 | The function whose code is asked, with the rows and the marks of the functions known, what each of its locals holds, and those that are `mut`. |
| `touch env` | 25 | — |
| `mutable noted` | 33 | — |
| `param holding` | 39 | What parameter j holds: the tensors its caller gave, and, of a function, whatever it does. |
| `local holding` | 48 | — |
| `held by local` | 55 | — |
| `pattern holding` | 60 | — |
| `node holding` | 64 | What a node gives to the locals it binds; the parameters of a function written there are given what no name follows. |
| `unknown holding` | 76 | — |
| `unknown touch` | 79 | — |
| `holding of` | 85 | — |
| `kind holding` | 90 | — |
| `call holding` | 107 | What a call gives: of a function of the program, what it gives with the arguments in the place of its parameters; of an operation on numbers, a tensor made there; of any other row or constructor, what its arguments hold and what it makes. |
| `done anywhere` | 116 | What a call of a function of the program does, seen from a place that does not say what it is given. |
| `from away` | 123 | — |
| `deed called` | 135 | The deed of a function of the program, which has one from the start of the settling; none of a row or a constructor. A function whose deed was not worked out may do anything: no line asks it of one (`asked deeds`). |
| `node touch` | 145 | What a node does by itself, without the nodes under it. A function value applied does what is said of it where it was written or named: its parameters are unknown there, so what it does with the tensors and the functions it is given is in its own words already, and it is `FromAnywhere`, which may be any tensor. |
| `chosen things` | 160 | The things a choice reads of its value i: those the value holds, when a pattern of a way takes elements out of a tensor. A name, and the clause of a function that binds its parameters, read none. |
| `looks inside` | 165 | — |
| `elements pattern` | 169 | How many elements of a tensor a pattern takes out by itself. |
| `tensor things` | 175 | The things of a value that is a tensor itself: what a row reads of its operand, and what one that acts may fill. |
| `call touch` | 180 | — |
| `row touch` | 189 | What a row of the registry does with the tensors it is given and outside the program, as its row says (`Reach`): it reads what it is given, and one that changes what is outside may fill it (bytes read from a file), but not one that only shows it. |
| `reach touch` | 194 | — |
| `touch there` | 205 | What a function called touches, in the words of its caller: each parameter is the argument given. |
| `given does` | 211 | What the function given as an argument does, where the function called calls it. |
| `things there` | 216 | — |
| `thing there` | 219 | — |
| `Touched` | 231 | A thing, with how many nodes of some code read it and how many change it. |
| `CodeTouch` | 234 | What some code touches: each thing; the things the function makes, tensors and `mut` variables, each kind as one; and those made in this code. |
| `LineTouched` | 238 | A `\|\|` line: what its value touches that is not made in it, where a tensor it only hands on is not read; and what is touched by the value, and by the code the line serves with the values of all the lines beside it, its own among them. |
| `nothing touched` | 240 | — |
| `lines touched` | 244 | The lines of a function, by one walk from the leaves of its code: what a node touches is what its parts do and what it does itself. |
| `code touched` | 249 | — |
| `part touched` | 256 | — |
| `group touched` | 262 | The lines of a group and the code they serve: each line is told what all of it touches. |
| `value touched` | 270 | — |
| `line touched` | 275 | — |
| `node noted` | 284 | A node after its parts: what it touches, and what it makes. |
| `things made` | 293 | What a node may make: the variable it opens, and a value that may hold a tensor made there. |
| `thing noted` | 301 | — |
| `kind made` | 309 | The kind of a thing the function makes; none for one it is given or that is outside it. |
| `counts joined` | 314 | — |
| `touches joined` | 317 | — |
| `thing key` | 324 | A thing as a key: its kind and its number. |
| `touched beside` | 336 | How the code around a line touches a thing, less what the value of the line does. |
| `kinds beside` | 342 | The same of the things made in the function, each kind as one. |
| `counts less` | 348 | — |
| `demands passed` | 355 | What a call asks of its caller's own parameters, given on to a function that asks it of its own. |
| `demand passed` | 360 | — |
| `demand to` | 363 | — |
| `asked at call` | 370 | Each argument of a call of which the function called asks something, with what it asks. |

## `lib/front/check/copying.ridgun` (257 lines)

The copies by type, the last step of stage 5 (05, copies by type; FR-COMP-005 point 3). A function that calls one which its own types do not choose is written once for each list of types it is called with, and so is each function that calls such a one with types that hold its own variables: in a copy the variables are types, and every call has its declaration. What stands here says which functions are copied and which ask a copy, gives a copy its row and its signature, says when the copies of a function would have no end, and what the step gives. A copy is solved and written as any function is (front/check/compose).

| Function or type | Line | What it does |
|---|---|---|
| `TypedLine` | 33 | What stage 5 gives: the rows and the signatures, those of the copies after those of the program; every function of T; and the functions that are written by copies alone and that no call asked one of, which have no code. |
| `TypedOnce` | 36 | A function typed for any type of its variables, and whether a call in it waits for the copies. |
| `number typed` | 38 | — |
| `Copied` | 43 | By their numbers: the functions written by copies alone, and those that ask a copy and are none themselves. |
| `FnCalls` | 46 | What a function calls or names, each with what its variables stand for there. |
| `functions copied` | 50 | The functions with a call that waits, each that calls one of those with types that hold a variable of its own, and so on up the calls. Each call is read twice and each function met once. |
| `open noted` | 60 | The caller of a function called with types that hold a variable of the caller, by the number of the one called. |
| `inst open` | 65 | — |
| `holds variable` | 69 | — |
| `calls typed` | 73 | — |
| `call typed` | 76 | — |
| `Copying` | 86 | What the step knows while it goes: the rows and the signatures with those of the copies asked so far, and the symbol of each copy by the function and the types it is of (`copy key`), so a copy is made once. `cpg_above`: of each copy, by its number, it and the copies that asked for it one after another, by the function they are of. It is that of the copy that asked with one more, shared with it. `cpg_most`: the greatest size the program writes. |
| `CopyAsked` | 89 | A copy asked, and the place of the call. |
| `CopiesBegun` | 93 | What the walk over the copies starts from: which functions are copied; those that ask a copy and are none, and with them those that are copied, each to be solved once; and what the walk knows. None when no call of the program waits. |
| `copies begun` | 95 | — |
| `line uncopied` | 105 | The functions as they were typed, when none is copied. |
| `copy unread` | 108 | — |
| `copies asked` | 112 | The copies a function solved asks: one for each call whose declaration is written by copies. |
| `copy noted` | 120 | A copy asked by a function: it has its row already, or gets one; none is given where the copies would have no end. Of those above it only the copies of the same function can say so, and only they are read. |
| `copy given` | 123 | — |
| `copy new` | 129 | — |
| `copies over` | 138 | The copies of a function that stand above what a function asks: the function itself when it is one of them, and those that asked for it one after another. |
| `above of` | 141 | — |
| `grown from` | 149 | Whether a copy asked holds inside its types those of one above it of the same function: the copies between the two could be asked again for ever. Of the lists of types without end one always holds an earlier one so (Kruskal, with the sizes in the order of `size inside`), so the step ends, and no number of copies bounds it. |
| `type inside` | 157 | Whether a type is another, or stands inside it: in a part of it, or part by part under one head. |
| `sizes inside` | 165 | Whether two are tensors of one class and as many axes, each size of the first inside that of the second. |
| `size inside` | 174 | Whether a size stands inside another: it is that one, or both are over the greatest the program writes and it is not larger. A group read at another width has its size worked out (`group regrouped`), so a size can grow without end and no two be equal; over that number no declaration tells one from the other, and of whole numbers without end one is not larger than a later one. |
| `greatest size` | 179 | The greatest size a program writes, in a signature or in an expression: of the types of its functions before any copy. |
| `sig types` | 184 | — |
| `size over` | 187 | — |
| `sizes held` | 191 | The sizes written in a type. |
| `endless copies` | 198 | — |
| `copy added` | 206 | The row and the signature of a copy: those of its function, with the types in the place of the variables. |
| `copy signed` | 212 | — |
| `signature given` | 220 | A signature with types in the place of some variables, which keep their numbers. |
| `variable given` | 227 | — |
| `copy origin` | 233 | What a symbol is a copy of, and for what types; a function that is none, itself and none. |
| `CopyMade` | 240 | A function written by the step, and the copies it asks. |
| `copies found` | 243 | The symbols of the copies asked, by what they are of. |
| `line copied` | 249 | The functions of the program: those no copy concerns as they were typed, then those that ask copies and the copies, as the walk met them. |
