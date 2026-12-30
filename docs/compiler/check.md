# front/check: function reference

Stages 5 and 6 (design 05, 11, 12): N to T. Stage 5 types every function by equations solved in the order of the components of the calls (callees first), each unknown fixed where it is fixed or said at its place; stage 6 checks T: the cover of every choice, the safety of the lines of `||`, the rules of tensors and processors, and the rules of `--strict` (on S and on T). `compose` is the wiring; every other file computes.

## `lib/front/check/compose.ridgun` (437 lines)

| Function or type | Line | What it does |
|---|---|---|
| `type program` | 42 | The typed core of every function, with what each said. |
| `checked in` | 51 | What typing a function says: a type error names the function (`held by`, ADR-0035 point 5). |
| `type function` | 56 | Types one function: builds the equations from its signature and its body nodes, solves them, and writes the typed function. |
| `check program` | 72 | What the checks say of the program, and what each function does: the marks first, then each check asks T and the marks, and changes nothing. The texts of the files name a local by the word written where it is bound. A function whose signature was read in error is not checked: its error is said where the signature is, and what a check would say of it rests on that reading. |
| `strict program` | 90 | The strict rules (12), over the files that no library brought, in two entries, as each reads another data: how the files are written (S), asked while the trees stand, and what the lines of the functions drop (T, with the facts of the checks). |
| `strict values` | 97 | What strict mode says of the values dropped in the functions of the project. |
| `function faults` | 103 | The faults of one typed function: its match and variant faults followed by its idle lines. |
| `solved` | 117 | The constraints `cs` are all woken at the start, each at its node, so the first time one is met and every other time go by one order (`woken put`): what a value is, and all that follows from it, is known before a use further on is met. Met in a line of their own first, a use told a name its type while the value still waited, and the fault was said at the value. Then those that compare types the first give (`alike`): they are met when the types the first give are known, so what does not fit is said where the two types meet. The types found are the same in any order; only the constraint that says a fault depends on it. |
| `met last` | 121 | The equations that wait for the others, asked one after another. | 1.1.68.169 |
| `settle` | 126 | Repeats defaulting and releasing of held types until the solver state stops progressing. |
| `defaulted` | 129 | Repeats the flow step and the defaulting step until the solver state stops progressing. |
| `flow` | 132 | Repeats the run step and the release of open choices until the solver state stops progressing. |
| `run` | 135 | Repeats solver rounds until the state stops progressing. |

## `lib/front/check/cover.ridgun` (304 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `MatchKind` | 26 | Which written form a match is. |
| type `Naming` | 29 | How what cover says names things: a symbol, a local of the function, the function. |
| `match faults` | 35 | What cover says of one function. The clauses written for one processor (`on x64`, the variants of `arch`, at the places `variants` gives) are the body of that processor, not alternatives of the portable clauses: each is matched alone. |
| `written for all` | 38 | Removes from clause matches the arms that lie inside the given variant spans, and leaves other matches as they are. |
| `as match` | 46 | A node as a match with its kind, or nothing. The body of a function is the match of its clauses on its parameters (`function of clauses`), of no value when it has none; so that is asked first, and any other match of no value is a block of guards. |
| `local of` | 82 | The local an expression names, if the expression is a local. |
| `check match` | 87 | The faults of one match: the values its arms do not take and the arms that cannot be reached. |
| `written in error` | 129 | A match whose patterns or values hold what could not be read was said where it was read. |
| `missing said` | 135 | A guard block writes `otherwise`, a rule of its form that stage 4 says; the clauses are said at the function, alternatives at the first constructor they write (FR-COMP-046 point 3). |
| `match place` | 141 | The place a match is reported at: the first head of its first alternative row when it is a match of alternatives, otherwise the place of the expression. |
| `row heads` | 148 | The places of the patterns of a row that test a head, outer before inner, left before right. |
| `tested place` | 152 | The place of a pattern that tests a head. |
| `tested parts` | 158 | The parts of a pattern that tests a head; a pattern that tests none has no head inside it. |
| `alternative missing` | 164 | No alternative takes the value a text shows. |
| `missing text` | 169 | The message that says which values or arguments no clause or alternative takes, with the way to fix it. |
| `witnesses text` | 179 | The witnesses written one after another, separated by spaces. |
| `missing` | 186 | Values of the columns that no row takes, one for each column, or nothing (algorithm I). When the first column holds every head of its type, each head is tried with the rows that go on, one for those no row tells apart (`heads alike`); else the rows of a name go on, and the value is a head the column does not hold. |
| `absent or any` | 199 | With no head in the column, any value is missing. |
| `missing of heads` | 204 | The witnesses of values left uncovered when trying each head in turn; the first head that leaves something uncovered gives the answer, none when all are covered. |
| `needless` | 215 | Of the patterns `or` joins, one that takes every value makes the others needless (FR-COMP-038, several patterns for one result, point 6): for each arm with one, its row and the rows of the others. |
| `wide among` | 220 | — |
| `needless said` | 226 | — |
| type `Reached` | 235 | The faults said so far, and the rows before the next arm with no condition, held by head. |
| `useless said` | 237 | The faults of every arm that is never reached: the arms in their order, the rows before each grouped as the walk goes. Why: each arm took the rows before it by a walk of all of them (`rows filter`), and specialised them by a walk again, the square of the arms (FINDINGS E476). |
| `arm seen` | 240 | One arm checked against the rows before it; a row of no condition then joins them (`row put`). |
| `arm reached` | 246 | The fault of one arm when the arms before it already take every value it takes; no fault when it is reached. The arms said with it are the rows of a name before it. |
| `arm place` | 252 | An alternative is said at the first constructor it writes; any other arm where it was written, the place its row carries (`row_at`). Why: the arm was looked up by its number among the arms, with a made-up arm at the start of file 0 for a number that is none (law 5: no default); the row now carries the place of its arm, so no lookup is left. |
| `useless text` | 261 | Where an arm was written: its first pattern, else its condition, else its result. An arm after one that takes every value with no condition is said by that arm: `otherwise`, a name; any other is said with the arms before it. |
| `takes every value` | 266 | Whether every pattern of a row is a name or a wildcard. |
| `after every value` | 271 | After a clause of names, a clause is said as after any clauses that take its values; after an alternative of a name, the name ends the alternatives; after `otherwise`, the block ends. |
| `named in` | 280 | The first local bound by name in a row's patterns, if any. |
| `named pat` | 283 | The local bound by a pattern that is a plain name, if it is one. |
| `first named` | 287 | The place of the first entry of a name, or -1. |
| `after some values` | 291 | The message that says a clause, alternative or guard is never reached because those before it take its values. |
| `pats text` | 307 | The patterns of a row as written: the parameters of a clause one after another, the values of alternatives as the tuple they were. An arm as written: alternatives of several values as a tuple; an alternative of `_` only is `otherwise`, the one way to write it (`/ _ =>` does not compile, FR-COMP-038). |
| `pats written` | 315 | The patterns of a row written as source text and joined by spaces. |
| `is wild` | 318 | Whether a pattern is the wildcard. |
| `useful` | 326 | Whether some value of the columns is taken by the patterns and by none of the rows (algorithm U). A head in the pattern goes on with the rows of that head; several heads try each the column holds, and the rows of a name for one it does not hold; a name tries every head of a closed type the column holds whole, else goes on with the rows of a name. |
| `useful under` | 342 | The same, for the values with head h of a column whose pattern q reads no part of it. |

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
| `members with params` | 87 | A member is a type with no parameter: the union could not say which type it holds. |
| `member with params` | 90 | A fault when a union member is a type that takes parameters. |
| `holds itself` | 98 | A union that holds itself through its members has no value: said once for each way round, at the union of it declared first. |
| `RoundsMet` | 108 | The walk of the unions through their members: the unions on the way to the one it is at, the last first; where it stands with each union met; and the ways round found, by the union each is said at. A union is entered once and each member followed once, however many ways lead to it. |
| `UnionMet` | 110 | Where the walk stands with a union: on the way to the one it is at, or walked whole. |
| `union rounds` | 112 | The ways round of the unions that hold themselves, each under the union it is said at: one walk of all the unions. |
| `union entered` | 116 | A union met again on the way to itself closes a way round. |
| `member entered` | 125 | The walk goes on to the type of a member when that is a union. |
| `way since` | 131 | The unions of the way from t on, in their order. |
| `round put` | 138 | A way round under the least of its unions, the one declared first, from it back to it. |
| `split at least` | 145 | A way cut before its least union: what stands before it, and it with the rest. |
| `constructors shared` | 153 | Two constructors a value of the union may be in, of one name and one number of fields: a value keeps only these, so the two could not be told apart (FR-COMP-045 point 6). |
| `ctors standing` | 161 | The constructors a head of the union stands for, each with the type that declares it: itself, or, for a type held whole, those of that type. |
| `own ctors` | 167 | The constructors of a type that are no member, each with that type. |
| `ctor under name` | 171 | The constructors met by what a value of them shows: the name, and the number of fields. |
| `shown as` | 176 | The name of a constructor with its number of fields, the key of `ctor under name`. |
| `type by member` | 180 | The type a member holds, when `k` is a member. |
| `shared with` | 188 | A constructor and one after it of the same name and number of fields, declared by another type. |
| `shared of` | 193 | The diagnostic of a constructor and another of its name and number of fields; none when no other is met |
| `fields of` | 202 | The number of fields of a constructor, from its signature. |
| `members untold` | 210 | A member of a type with no constructor of the program that no test tells (a tensor's `U8`, a type of the runtime): a value of it could not be told from those of another member. A union with one head only tells nothing, so it may hold one. |
| `clauseless rules` | 222 | A function the program declares with its signature and no clause below it: its match has no arm. |
| `clauseless` | 226 | A fault when a function has its signature but no clause. |
| `opaque rules` | 268 | A constructor or a field of an opaque type, used by a function of another module; an `expand type` of it declared in another module. |
| `expanded outside` | 273 | The faults of every expansion of an opaque type outside its module. |
| `expanded here` | 276 | A visibility fault when one constructor expands an opaque type that is private to another module. |
| `private owner` | 285 | The opaque type that owns a constructor or a field, with its module, when the function is in another module. |
| `opaque use` | 294 | The faults of one expression that uses a member of an opaque type from outside its module. |
| `member use` | 333 | A visibility fault when a symbol is a member of an opaque type that is private to another module. |
| `member kind` | 341 | The word for a member: field or constructor. |
| `pat sites` | 346 | A constructor of an opaque type written in a pattern of another module. |
| `pat use` | 349 | The visibility fault of one pattern that uses a member of an opaque type; `pat sites` walks the parts with `p sites`. |

## `lib/front/check/equations.ridgun` (1050 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `Want` | 33 | What the place of a node asks (11 §2): the result of a function, a declared place, an operand of `==` or `!=` (a type, and no size of a tensor), nothing. |
| `read algebras` | 37 | Where each read stands for the algebra of indices (FR-COMP-010 point 2), by its node: under the value of a left side with letters, with the letters of the result; under an operand of `@`, with none; or out of it. One walk of N; stage 5 asks it before the solution and writes it into each read of T after it. |
| `algebra put` | 40 | — |
| `written algebra` | 58 | Where the value of a write at letters stands: under those letters, as that of a tensor made with them; the value of any other write, where the write stands (FINDINGS E544). |
| `operand algebra` | 65 | An operand of `@` stands under the algebra: under that of its product when it has one, else with no letters of a result. |
| `names nothing` | 73 | A read out of the algebra with a letter alone that names nothing: of the type of an error, nothing said of it at stage 5. |
| `lone letter` | 78 | — |
| `all pats` | 87 | The patterns of a node, numbered from 1 in the order of the walk, each before its parts: every pattern (`all pats`), and the patterns the node binds with their numbers (`top pats`). |
| `numbered pats` | 90 | Each pattern of a list with its number, from k in order. |
| `numbered type` | 94 | The type variable of a numbered pattern within a node. |
| `numbered place` | 97 | The place in the equations of a numbered pattern within a node. |
| `signature equations` | 102 | Each parameter's local is its parameter type; a last parameter that takes the rest is a list of it. |
| `body sig` | 110 | The signature as the body sees it: each variable a type written alone made is an unknown of the body (`OfAlone`), for that type stands for any value of it (FR-COMP-013 point 1, ASSUMPTIONS A128); every variable the signature writes is a `TVar`, fixed (05). |
| `body alone` | 116 | The variables of types written alone in the function's signature. |
| `alone key` | 121 | The key of a pair of a key and a flag. |
| `alone vars` | 124 | The variables of a signature that have no name in its written form, as a map. |
| `alone opened` | 130 | A signature whose unnamed variables are replaced by their own metavariables. |
| `alone rest` | 135 | Replaces the unnamed variables in an optional type. |
| `alone put` | 140 | Replaces the unnamed variables in a type, at every level. |
| `alone dim` | 152 | Replaces an unnamed dimension variable by its own metavariable. |
| `fn sig` | 160 | The signature of a function when it has exactly one, none otherwise. |
| `param equations` | 165 | The equations that tie each parameter local to its type from the signature; a last local takes the list of the rest type. |
| `sig result` | 173 | What the body of a function is wanted as: its result. |
| `kid wants` | 185 | In the order of `n kids`: the value parts get the node's own want; an operand of a call with one candidate gets that parameter; the body of a lambda wanted as a function gets `Returned` its result; a condition `Bool`; an index, a size and the setting of a scope `Int`; the value of a field of a record built the field's type; every other part is `Free`. |
| `call wants` | 215 | — |
| `operand asks` | 221 | What an operand of declaration s asks, whose parameter is of type t. |
| `one call wants` | 227 | An operand of a call with one candidate gets that parameter; else nothing is wanted of it. |
| `lambda want` | 235 | What the body of a lambda is wanted to return, from the wanted function type. |
| `arm wants` | 240 | What the parts of an arm are wanted to be: a Bool for its condition when it has one, then the wanted result. |
| `axis wants` | 244 | The wants of the parts of every axis. |
| `axis want` | 247 | The wants of the parts of one axis: free for each index or bound that is written. |
| `tensor wants` | 253 | What each part of a tensor form is wanted to be: free for a literal, Int for sizes, and the stored type for the filling value. |
| `stored as` | 261 | The number a value stored in a tensor of an element type is given as: `Int` for a whole number of any width (FR-COMP-031 point 4), else the element type itself. |
| `stored one` | 264 | The stored type paired with an element type when it matches, otherwise the accumulator. |
| `value equations` | 272 | A node with value parts: equal to what is wanted, or, when nothing is, to each value part. A node with none and wanted: a value of its type where the type wanted is asked. |
| `mutable equations` | 286 | A local that is set holds several values, the first and each one set: its type is where they meet. One never set again is its one value. |
| `mutable given` | 291 | — |
| `may mean` | 298 | The nodes a node may stand for: the two readings of one the types decide, else the node itself. |
| `mutable equation` | 303 | — |
| `kind equations` | 308 | The equations of one node by its kind: literals, names, calls, lambdas, lets, matches, tuples, lists, records, tensors, scopes and the rest. |
| `scope equations` | 347 | A quota whose value is made of two constructors: the one that holds the body's value, and the one with nothing (ASSUMPTIONS A127). |
| `wraps kind` | 354 | The scope kind of a triple of a kind and two callees. |
| `scope body want` | 357 | What the body of a scope is wanted to be: the same want for plain scopes, free for scopes that wrap. |
| `literal equations` | 362 | The equations of a literal: a whole or a real number, a character or a string. |
| `map asked` | 374 | A call of a map that has its collection, its function and what it folds from among its operands: it waits on whether the collection is a tensor. Nothing for any other call, which is a choice of its declarations. |
| `map makes` | 388 | What a map makes, by its row; nothing for a fold whose call has no first value. |
| `call equations` | 396 | — |
| `what gave` | 411 | What gives the function of an application. |
| `call asks` | 416 | How a call asks its callee: as an operation on elements when one of its operands is read at letters. | 1.1.68.175 |
| `operation reads` | 421 | The reads at letters an operation on elements takes (`letter reads`); none of any other call. |
| `reads taken` | 426 | — |
| `is scalar` | 431 | Whether a call may be of an operation on elements: a row of the table of scalar operations. |
| `operation sized` | 434 | The constraint that tells that shape from the operands (`OnLetters`). |
| `map of` | 440 | The map of the registry a callee is, with its `Mapping`, if it is one. |
| `marks of` | 448 | Which axes kept of the collection of a map are gone along: of a subscript, each but those written after `arg` (FR-COMP-010 point 3); none is said of a collection with no subscript, nor of a diagonal, which is a tensor of its own. |
| `axis gone` | 479 | One axis of the collection of a map: none for an index; gone along for `*`, a range or a running letter; not for a place left empty. |
| `value letters` | 491 | The letters of the axes of the value of a left side with letters, in their order (FR-COMP-010 point 2): of a read, those of the axes it keeps; of an operation, those of its read with the most letters, whose axes an element-wise expression has (FR-COMP-031 point 2); none for another value, or a read that keeps an axis with no letter. |
| `lettered reads` | 498 | The letters of every read at its letters that makes a value: under an operation and a width; a read is a leaf. |
| `lettered here` | 502 | The letters of a read at its letters. |
| `lettered kids` | 510 | The nodes under a node that make its value, where reads at letters are looked for: the operands of an operation, a width, and the tensor meaning of a name a left side with letters binds (the one kept when its value is a tensor, the only case its letters are read in); a read is a leaf. |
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
| `as type` | 828 | The type of the local of an `As` at place k: the value matched; for a shape pattern (place k + 1), a tensor of its kind and elements whose rank is the number of sizes the pattern writes, each an unknown size of its own (`rank sizes`). |
| `rank sizes` | 834 | One unknown size (`DimMeta`, `Within n k j`) for each size a shape pattern at place k writes. |
| `pat equations` | 839 | The equations of one numbered pattern: wildcards, names, literals, constructors, tuples, lists, as-patterns, tensors and errors. |
| `local equation` | 865 | What the first pattern that binds a local says of its type. |
| `cons equations` | 869 | The equations of a head and tail pattern: the head is an element of the list type and the tail has the list type. |
| `node sites` | 877 | Each place of a node and of its patterns, with the span written there, for the diagnostics, and its type, which must be known at the end (`free at`). A place a node asks for has the span of the node (`said at`). |
| `pat site` | 880 | The place written and the type of one pattern, put in the table. |
| `contraction called` | 884 | Whether a call is one of `@`, the product of the algebra of indices. |
| `signed letters` | 888 | The letters written for the variables of the function's signature, by number, for what is said. |
| `letter put` | 893 | — |
| `node equations` | 898 | A name of two meanings waits on the type of its local, and holds the constraints of each meaning until it is known (FR-COMP-031 point 16; ASSUMPTIONS A158). |
| `meaning held` | 910 | One meaning of a name, held: its constraints, the places of its nodes, what reading it said. |
| `spanned nodes` | 917 | The nodes whose places are known at once: every node but those of a meaning of a name, whose places are known when that meaning is kept. |
| `spanned kids` | 921 | The nodes under a node whose places are known at once: none under a meaning of a name. |
| `meaning equations` | 927 | The constraints of one meaning of a name: the node is it, and what each of its nodes must hold. |
| `fn sites` | 934 | The places of every node and pattern, of every local, and of every variable of a type written alone in the signature, with their spans and their types. |
| `own site` | 941 | A place with an unknown of its own and none written for it: it stands where the body does. |

## `lib/front/check/marks.ridgun` (336 lines)

| Function or type | Line | What it does |
|---|---|---|
| `program facts` | 33 | The marks of every function of the program, found component by component over the call graph. |
| `asked deeds` | 48 | A line asks what the functions called in its function do. And where the lines of a function ask something of the functions it is given, those who call it are asked what they give, and so on from one that gives on a function of its own. From all these, everything they reach. |
| `nodes led` | 58 | Everything some nodes lead to, themselves among it. |
| `givers of` | 62 | Who calls a function that is given functions: what its lines ask is asked of what they give. |
| `holds lines` | 67 | — |
| `is line group` | 70 | — |
| `begun deeds` | 76 | The facts with nothing found yet of what each function asked does, so that a call of one is told from a call of a row. |
| `deed marked` | 82 | The deed of the function at place k: what its body does, joined with what it had. |
| `step waits` | 92 | For each node of f that makes an agent, whether its step may wait: the marks of the nodes of the step joined, by the rule of `node marks` (a function it names or calls, a row it calls). |
| `agent kinds` | 97 | — |
| `maker sym` | 100 | — |
| `steps waiting` | 105 | — |
| `node waits put` | 110 | — |
| `value marks` | 114 | What a value does where it runs: the marks of its nodes joined. |
| `component size` | 119 | How much is found of the functions of one component, by their places in the call graph, and by the size of what is found of one: the measure that ends the settling. |
| `set size` | 122 | The number of things a mark set records: one for each of acts and waits. |
| `mark function` | 128 | The facts for the function at place k: what its own body does, joined with what it had. The places of the parameters (`param locals`) are read once, before the walk of the body. Why: read inside the function given to the walk, they were read again at each node, a fold over every arm each time, a square in the arms of a body (FINDINGS E476). |
| `joined` | 138 | Two marks together: acts or waits when either does. |
| `both deeds` | 141 | — |
| `deed read` | 147 | What a function touches, what its value holds and what it asks of the functions given, as its caller sees them. |
| `node marks` | 156 | What one node of a body does by itself. A function value the build does not know (a call of a value, a local that holds a function) may act and may wait: the build proves a function does not wait, it never takes it as given. |
| `call marks` | 191 | A call: of a function of the program, its marks; of a row of the registry, its columns. |
| `taken marks` | 199 | A function taken as a value: it may be called where it goes, so its own marks count. |
| `idle lines` | 207 | A line of a block before its last one, with `-> ()` or without, that gives a value (not `()`): when nothing in it acts, it does nothing at all. |
| `as dropped` | 211 | The expression whose value a line throws away, if the expression is a sequence that starts with such a line. |
| `idle line` | 246 | A fault for a line that gives a value that nothing uses and does nothing else, unless it is an error, a unit value, or acts somewhere. |
| `untold lines` | 259 | A line, the last or not, with no `-> ()` after it, whose value is of a type the registry says a line does not leave with no word (`Result`). One that does nothing at all is said as that, for `-> ()` would not mend it: a line before the last by `idle lines`, the last one here, where the value goes because the function gives nothing. |
| `idle answer` | 267 | A last line whose value tells what failed and which does nothing. |
| `value let go` | 274 | The value a place that takes nothing lets go: the last line of a function that gives `()`, or of one of its arms. A group of `\|\|` lines that ends there leaves what its lines give, so the line is the group, whose lines may act. |
| `under let go` | 281 | The nodes under one, where other values are let go: what a group leaves is said once, of the group. |
| `untold line` | 287 | The one message of a line whose value tells what failed, when the line does something. |
| `untold text` | 294 | What it says: the call, the type, and the two ways to write the line. |
| `told ctors` | 302 | The constructors of a type whose value a line does not leave with no word, each once; none for any other type. The value of a group of `\|\|` lines is a tuple, one part for each line, and to leave it is to leave each part. |
| `type spelled` | 316 | The word by which the registry knows a type; none for one a source declares. |

## `lib/front/check/matrix.ridgun` (389 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `Row` | 32 | A row: the patterns still to test, whether its arm has a condition (a condition takes nothing for cover: only an arm with none covers), the number of its arm, and where the arm was written, where a fault of the arm is said. |
| type `Head` | 39 | What a pattern tests first: a constructor with the number of its parts, a tuple of n, the two shapes of a list, a literal, a tensor of a rank (a tensor pattern that writes no size takes every tensor; a tensor type that writes its sizes has that one rank, FR-COMP-046 point 2). `HeadAmong`: a value of any of the constructors given, each with the number of its parts, of which the pattern reads no part (`TPAmong`): the rows of it stand under each of them. `HeadAmong`: a value of any of the constructors given, each with the number of its parts, of which the pattern reads no part (`TPAmong`): the rows of it stand under each of them. |
| type `Universe` | 43 | The values of a type: a closed set of heads, or an open one (literals, ranks of tensors, a variable of the signature) that only a row of names covers. |
| `CtorIs` | 47 | What a constructor is: a member of a union, with the type it holds, or a constructor with its number of parts. |
| type `Catalog` | 53 | What the matrix knows of the types of the program: the constructors each type declares (last first), each with what it is; the same by the number of the constructor; the type of lists; the types whose values one test tells whole, each with what tells it; and the heads of each type, worked out once from the rest (`catalog made`), for every pattern of the type reads them. |
| `TypeHeads` | 62 | The heads of a type, each with the number of its parts; the one that stands for a type held whole, by the number of that type; and whether the type has members. |
| type `Grouped` | 69 | The rows by the head of their first column: for each head the rows that have it with their places, the rows of a name with theirs, the heads in the order of the rows. Why: cover and the lowering take the rows of every head of a column in turn, and a walk of every row for each head cost n times n (FINDINGS E476); held by head, a column of n heads and n rows costs n log n. Why not a table rebuilt by each reader: `specialise` and `default` are the one place that reads a column (design 09, 12, 13), so the groups are made where they are read. |
| type `Witness` | 72 | A value no row takes, written as a pattern. |
| `plain pat` | 166 | ── Patterns by head ── A pattern written with members, or with a constructor a member reaches, as a pattern of the heads of the type matched, its parts so too. |
| `seated` | 180 | — |
| `seated among` | 191 | A plain pattern as a pattern of a union, hs the heads that stand for the types it holds. A member read by its constructors is the pattern of the value it holds; when that writes no head, it takes every head of the member's type (`TPAmong`). Any other member is the head that stands for its type. A constructor of a type one test tells whole (`True`) is read in the member that holds that type. |
| `seat of ctor` | 206 | The head that stands for a constructor: itself, or, for a member, the one of the type it holds. |
| `member with` | 215 | The head that stands for the type of constructor c, a type one test tells whole, with that type; none when c is of no such type. |
| `member seat` | 221 | The head that stands for a type one test tells whole, the first found. |
| `kind of heads` | 228 | What tells a value of any of these heads from the other values of its union. |
| `kind of type` | 238 | — |
| `head of` | 246 | The head a pattern shows: a literal, constructor, tuple, cons, empty list or rank, and none for names, wildcards and errors. |
| `arity of` | 261 | The number of parts a head has. |
| `by head` | 271 | The rows of a column grouped once, in their order (`row put`). |
| `row put` | 275 | A row of several heads stands under each of them. |
| `row under` | 281 | — |
| `ctors of head` | 287 | The constructors a head stands for, each with its number of parts. |
| `heads among` | 297 | — |
| `HeadsAlike` | 304 | The heads of a column told as one: a head some row writes is alone; heads that rows only take among others are one as long as the same rows take them, so what goes on with one goes on with all. The first stands for them; the places of the rows that take them, none for a head a row writes. |
| `heads alike` | 306 | — |
| `led alike` | 314 | The heads the same rows take, told once: at the first of them. |
| `rows order` | 320 | The order of the table of the heads by the rows that take them. |
| `head written` | 324 | Whether the pattern of some row of the column is the head itself. |
| `rows taking` | 327 | — |
| `rows of head` | 330 | — |
| `head held` | 334 | Whether a row of the column has the head, in log n. |
| `head order` | 339 | The order of the heads, for the table of the groups: by kind, then by what each kind holds. Which of two heads is first (common/map, `number order`); 0 where they are one head. |
| `named order` | 350 | Two constructors with the number of their parts. |
| `head rank` | 353 | The kind of a head, as a number. |
| `literal order` | 362 | — |
| `literal rank` | 370 | The kind of a literal, as a number. |
| `rows by place` | 378 | Two lists of rows with their places, each in the order of its places, as one in that order: the rows of a head and the rows of a name, as they were written. |
| `row of place` | 385 | The row of a row with its place. |
| `specialise` | 393 | ── Specialise and default ── The rows that go on when the first column holds the head: a row with that head gives its parts as new columns; a row of a name, or of several heads with this one, gives a name for each part; a row with another head stops. Only the rows of the head and the rows of a name are read, in the order of their places. |
| `row special` | 396 | The row for the specialised matrix of a head: parts open into columns when the head matches, a name turns into wildcards, other heads drop the row. |
| `parts unread` | 405 | A name for each part of a head, for a pattern that reads none of them. |
| `default rows` | 410 | The rows that go on when the first column holds a value no head of the column names: the rows of a name, without that column, read from the groups. |
| `row default` | 413 | The row for the default matrix: kept without its first column when it starts with a name or wildcard, dropped otherwise. |
| `part types` | 421 | The types of the parts of a head, read from the first row whose pattern is it; a head no row writes has its parts read by none. |
| `first head` | 426 | The head of the first pattern of a row, if any. |
| `universe` | 431 | The heads that make up a type: closed with all its constructors for lists, unions, tuples and fixed-rank tensors, open for every other type. |
| `leaves` | 79 | The constructors of a type, in the order they were declared; a member is one, of one part. |
| `catalog made` | 86 | The catalog of the constructors each type declares, the type of lists and the types one test tells whole. |
| `heads entered` | 95 | The heads of a type, after those of the unions its members hold: each is made once and read by every union over it. A type on the way has none yet, so a union that holds itself, which stage 6 refuses, ends. |
| `heads under` | 104 | The heads made of the union a constructor holds, when it holds one. |
| `variant heads` | 110 | The heads a constructor of a type gives it: those of the union it holds, else itself. |
| `head stands` | 119 | What a head stands for, by its number: the type a member holds, else the constructor itself. Two members of one type are one head. |
| `seat put` | 125 | A head that is a member stands for the type it holds. |
| `held in member` | 131 | The type a constructor holds, when it is a member of a union. |
| `holds value` | 137 | Whether a constructor is a member of a union, which holds a value of a type. |
| `ctor width` | 142 | The parts of a block of a constructor; the one value a member holds is its one part. |
| `opens in union` | 147 | Whether a union reads a type by its constructors: it has some, and no one test tells it whole. |
| `holds members` | 150 | — |
| `absent` | 448 | A head of a closed set that the column does not hold (`head held`); for an open set, a literal or a rank that no head of the column is. |
| `is literal head` | 458 | Whether a head is a literal. |
| `is rank head` | 467 | Whether a head is a tensor rank. |
| `absent literal` | 478 | A literal of the kind of those written that none of them is: the least whole number from 0, a text of letters `a` as long as none written. |
| `literal of` | 487 | The literal of a literal head, and 0 for any other head. |
| `int of` | 496 | The whole number of a head that is an Int literal, as a list of at most one. |
| `text of` | 501 | The text of a head that is a text or raw literal, as a list of at most one. |
| `numbers held` | 507 | The whole numbers written, put in a table. Why: `free number` looked each number up in a list, the square of the literals of a column. |
| `texts held` | 510 | The texts written, put in a table. |
| `free number` | 513 | The first whole number from the given one up that is not in the table. |
| `free text` | 518 | The text, with letters a added until it is not in the table. |
| `witness of head` | 524 | The value of a head with the values of its parts. |
| `witness text` | 539 | A value no row takes, as a pattern: a constructor with parts in parentheses, a tuple, the parts of a list joined by `:`, a tensor of a rank with `_` for its element and each dimension. A value in a member is written as the value it holds, the first constructor of the member's type when any of its values is (ADR-0039). |
| `tail text` | 551 | The text of a list witness written with colons between its parts. |
| `held witness` | 556 | What a member holds, when any value of it is missing: the first constructor of its type. |
| `arm rows` | 567 | The rows of the arms of a match of n values: one for each way to take each arm, in the order they are tried, numbered so. |
| `arm row` | 570 | The row of the coverage matrix for one arm: its patterns as plain patterns, whether it has a condition, and its number. |
| `catalog of` | 576 | What the matrix knows of the types: the variants each type declares, the parts of each, what each member of a union holds, the type of lists, and what tells whole the values of a type the registry holds as a word or a block of its own. |
| `kinds of types` | 580 | — |
| `type told` | 585 | — |
| `variants by type` | 592 | The constructors of each type, in the order of their rows, each with what its signature says it is: an `expand type` names its type, and the owner stage 3d found is the one that holds. A constructor with no signature was said in stage 3d, and the program is refused. |
| `variant of type` | 595 | — |
| `ctor told` | 602 | A constructor by its parts: a member of a union has one, the value it holds. |

## `lib/front/check/processors.ridgun` (285 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `Groups` | 30 | The words of the elements of a group, as the symbols of their types, each with its bits. |
| `arch faults` | 33 | The faults of the processor operations of the program. |
| `group typed` | 38 | A word of the elements of a group as the symbol of its type, with its bits, when the program has the type. |
| `int type of` | 44 | The type of whole numbers, by the word the registry has for it. |
| `arch rule` | 49 | The faults of one function when it is a processor operation: its signature, its portable form, its variants and its instructions. |
| `operation said` | 58 | The words that name a processor operation in a message. |
| `signature faults` | 62 | A fault when a processor operation has a parameter that is not a group or an Int, or a result that is not a group. |
| `is operand` | 72 | A parameter: an `Int`, a group, or a table: a tensor of more than 64 elements, or of rows of 1 to 64 elements. |
| `is group shape` | 77 | Whether dimensions are a group: one dimension of at least one, or a table of groups of at most the most elements. |
| `is result` | 83 | A result: a group, or several side by side. |
| `group lanes` | 89 | The lanes of a group, a tensor of one axis of a word of groups: how many, and the bits of each. |
| `lane bits` | 96 | The bits of a lane of a tensor of a group element. |
| `is group element` | 102 | Whether a type is one of the element types of a group. |
| `variant faults` | 108 | The faults of a variant of a processor operation: an unknown processor, or a width that is not allowed; each held by `variant N of the function 'f'` (`variant held`, E407). |
| `variant held` | 119 | The holder of a fault of a variant: `variant N of the function 'f'`. |
| `placed variant` | 122 | The variant of a numbered variant. |
| `words said` | 126 | Words as a sentence says them: `a`, `a or b`, `a, b or c`. |
| `portable faults` | 135 | The clauses written without `on` are the operation on every processor: an operation whose clauses are all variants has none, and is said at its declaration (FR-COMP-034). |
| `instruction faults` | 176 | Each call of an instruction: outside every variant it is said; inside one, an instruction the processor of the variant has not is said, and so is each operand that is not an immediate and not a group of as many bytes as the instruction reads (FR-COMP-034 point 9). |
| `instruction fault` | 180 | A fault when a call is a processor instruction written outside every variant; inside one, the faults of `instruction held`. |
| `instruction held` | 224 | An instruction written in variant k: one the processor of the variant has, with its operands as it reads them, and, in a variant `by g`, a form for g groups at once, which the turn of g rows runs (FR-COMP-034 point 6; law 4: no silent limit, so a variant that could never run as written does not build). A variant for a word that names no processor is said by `variant faults`. |
| `operand said` | 238 | What operand j of an instruction is, as its faults begin. |
| `operand fault` | 246 | A fault when operand j of an instruction is not an immediate and not a group of the bytes of its lanes, said at the operand, held by the variant. |
| `builtin of` | 258 | The built-in a symbol is the row of, if it is one. |
| `called instruction` | 263 | The processor instruction a symbol's row of the registry spells, if it is one. |
| `lack faults` | 271 | Each call or value of a built-in the target lacks, said at its place and held by the function it is written in: one inside a lambda is held by the function the lambda is written in. |
| `call lacked` | 275 | A use of a built-in the target does not have. |
| `row lacked` | 309 | — |
| `part needed` | 316 | What a built-in needs of the system, when that is a part a target may lack. |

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
| `may carry` | 80 | Whether a value of a type may hold a function: one of a type that is a parameter may. |
| `changes held` | 83 | — |
| `component flow` | 86 | — |
| `flow at place` | 89 | — |
| `settled flow` | 96 | The flow of a function as far as it is known: a function not settled yet, or one the program does not write, has let nothing be seen. |
| `flow size` | 101 | — |
| `flow put` | 105 | The flow of the function at place k: what its body does, joined with what it had. |
| `function flow` | 112 | — |
| `flow joined` | 117 | — |
| `sources joined` | 120 | — |
| `sources over` | 123 | — |
| `flow env` | 129 | What each local may hold: each parameter itself, then what every place that binds a local gives it, until none is new. |
| `locals size` | 138 | — |
| `argued put` | 141 | — |
| `arguments of` | 144 | — |
| `local flowing` | 150 | — |
| `held here` | 156 | What a local may hold: one that was given nothing of a function holds none. |
| `pattern flowing` | 161 | — |
| `node flowing` | 167 | What a node gives to the locals it binds. A function written as an argument is given what the other arguments hold and what it gave before (`given to`); one written anywhere else, any parameter and what was kept aside. |
| `arguments flowing` | 181 | — |
| `argument flowing` | 184 | — |
| `given to` | 191 | What a function given as argument j may be given in its turn: what the other arguments hold, what a call of them gives, and what was kept aside. |
| `anything given` | 196 | — |
| `sources of` | 203 | — |
| `kind sources` | 211 | A name what it was given; a function what it captured; a call what its function gives; a choice what its arms give; an element and a `mut` field, what was kept aside too; any other node, what its parts hold. |
| `held as param` | 230 | A value of a type that is a parameter, read where names are not followed, came from a parameter of the function: nothing else has a value of that type. |
| `holds parameter` | 235 | — |
| `flow of` | 244 | — |
| `makes sources` | 248 | A function that gives a function which captured something. |
| `captured sources` | 254 | What a function written here captured: a local of a mutable type, or what a local holds. |
| `local captured` | 257 | — |
| `source caught` | 262 | — |
| `call sources` | 269 | What a call of the function a node gives may give: nothing when a value of what it gives, or a node that is no function, holds none. |
| `called sources` | 274 | — |
| `is from param` | 280 | — |
| `source applied` | 285 | What is given by a function of this source: one that captured a parameter may give the parameter. |
| `call given` | 294 | What a call gives: what its function gives, with the arguments in the place of the parameters; a row of the registry, what its arguments hold and what a call of them gives. |
| `is registry row` | 299 | — |
| `source given` | 305 | A source of a function called, seen by its caller. |
| `param held` | 312 | Whether a counted place read from no other is owned: a parameter of the function as its position says, one of a join as its place says; any other is made here, with a holder of its own. A parameter of a join that nobody decided is an internal error of the stage (`undecided joins`), so what is read here then builds nothing. |
| `node flow` | 324 | — |
| `called flow` | 335 | — |
| `params given` | 344 | What a function of the program sends or keeps of its parameters: what it sends or keeps of its own is of that function, and is said there. |
| `handed arguments` | 347 | — |
| `row keeps` | 354 | A row that takes a function calls it with what its other arguments hold, and with what it gave before: kept aside when the function is not written there, where its parameters are given them. |
| `is unseen function` | 359 | — |
| `references flow` | 367 | A function of the program given as an argument sends and keeps what it is given there. |
| `argument flow` | 370 | — |
| `reference flow` | 375 | — |
| `given when` | 380 | — |
| `may change` | 387 | Whether a value of these sources may hold a function that captured a value of a mutable type. |

## `lib/front/check/safety.ridgun` (205 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `Safety` | 31 | What the rules read: the rows, the signatures, the flows (`captures`), the name of a symbol and the text of a type and of a local. |
| `thread faults` | 34 | The faults of the rules of mutable values and `idem ::` functions over the functions given, with the flows of every function of the program. |
| `function safety` | 41 | The faults of one function: its `idem ::` fault, then those of every node of its body. |
| `env asked` | 47 | — |
| `node safety` | 53 | The faults one node can have: a `mut` field written wrongly, a call handing a mutable value to another thread, or a parallel block with a branch that takes one or lines that wait in a cycle. |
| `field written` | 89 | The fault when a field set targets a field that is not `mut`, or one declared in another module. |
| `owner said` | 100 | The name of the type that declares a field, or `?` when unknown. |
| `crossing` | 109 | What a call hands to another thread: every argument of a row that crosses, its message of a row that sends one; of a function of the program, what it sends of its parameters. |
| `sent fault` | 114 | — |
| `named faults` | 121 | — |
| `named crossing` | 124 | — |
| `reference fault` | 129 | — |
| `param type` | 136 | The type of the parameter a source names, at the use of a function; the error type, of which nothing is said twice, where the type of the function has no such parameter. |
| `handed fault` | 144 | A value of a mutable type; else one that may hold a function that captured a value of such a type. |
| `captured said` | 156 | What the message names: the local given; the first local a function written there captured that is of a mutable type or may hold one; else what the call that gives the function is of. |
| `call said` | 166 | A call as it is written: the words of its declaration, or the word of a form of the language. |
| `local name` | 171 | The name of a local of a function, as the program writes it. |
| `branch taken` | 175 | The fault when the value of a line of a parallel block reads a local of a mutable type from outside, or one that may hold a function that captured such a value. |
| `par cycles` | 187 | A line waits for the lines whose names its value uses; lines that wait for each other in a cycle never start (12 §6): said once for each cycle, with the names its lines bind. The lines each line waits for and the names each binds are groups by the number of the line: a number that is no line has none. |
| `waited lines` | 195 | The lines whose names the value of a line reads, each once. |
| `cycle said` | 198 | The diagnostic of one cycle of lines of a parallel block, naming the names those lines bind. |
| `signed mut` | 205 | Whether a signature takes or gives a value with a mut field. |
| `idem rule` | 209 | The fault when an `idem ::` function takes or gives a value of a mutable type, or gives a function that captured one. |

**Why a step notes what it woke, and lists it later (`Wake`; FR-COMP-047; FINDINGS E757).** The solver chooses a declaration by trying each candidate on a copy of its solution, and leaves the copy. A try binds the unknown it asks about, which wakes every constraint that waits on it. With the constraints put under their nodes at once, each try cost as many steps as constraints waited, and n operators on one variable cost the square of n. A step now notes in constant time that all of an unknown woke; they are put under their nodes when one is taken, from the solution that was kept. The order they run in is the same: by node, then in the order they woke.

## `lib/front/check/solve.ridgun` (1560 lines)

| Function or type | Line | What it does |
|---|---|---|
| `constraint met` | 31 | One constraint, by its kind (shared by the first fold and each round). |
| `constraint solved` | 35 | One constraint asked again with what is known now, by its kind. |
| `shape read` | 59 | The shapes a constraint takes from the types it reads. Where it gives a part of a type as it is, it is noted (`sv_shaped`): when the type comes down the part comes down with it. Where it makes another type of a shape, what the shape is now is kept: were it to say less at the end, what was made of it would say too much (`reads kept`). |
| `split type` | 70 | The type a constraint gives a part of as it is: what a function gives, a field of a record, an element of a list. |
| `listed element` | 81 | The type of the elements, when the type is a list. |
| `read shapes of` | 87 | The types a question reads values out of, each with the type of what is read. |
| `tensor taken` | 108 | The tensor an operation on elements takes itself; those under another operation are that one's. |
| `forked` | 116 | One rule, once the type is known: a tensor, or no tensor, each with what the fork holds; a type that stays unknown is said at the node when the function ends (`still waits`), never read as one of the two. |
| `fork asked` | 123 | The types of a fork asked in order, `open` those not known yet. |
| `fork nothing` | 140 | Of the type of no value: a local whose statement named none holds nothing, which is what a name may ask of it. |
| `asks nothing` | 145 | — |
| `fork unknown` | 149 | — |
| `fork result` | 157 | — |
| `fork tensor` | 165 | Of a tensor: a map along its axes; the value of a left side with letters with its axes in the order of the letters of the result; a name, its meaning as a tensor. |
| `fork other` | 173 | Of no tensor: the map of a list, whose operands no place told their types (`call wants`), so the choice relates them; the value as it is; a name, its meaning as no tensor. |
| `meaning taken` | 180 | The meaning kept: its constraints to solve, the places of its nodes, and what reading it said. |
| `meant` | 185 | — |
| `letters tensor` | 191 | A left side with letters whose value is a tensor: its dimensions in the order of the letters of the result; a value that reads no letters (`b_ji = f x`) is named as it is, a letter for each of its dimensions. |
| `dims ordered` | 204 | The dimensions of the result of a left side with letters: for each letter of the result, the size a read at that letter writes (FR-COMP-031 point 2), else that of the axis of the value at that letter; a letter the value does not give its axis by (a product, whose dimensions its type does not hold) and no read writes is a dimension the run knows. |
| `axis dim` | 212 | The size of the axis at a place: one the run knows when the value gives its letter no axis, or the type of the value does not hold that axis. |
| `read dim` | 217 | The size a read writes at a letter, else the one the value gives. |
| `map tensor` | 232 | A map of the registry (FR-COMP-010 point 3). The step is the tensor of the axes kept that are not gone along, or its element when every axis is; the function takes the step; a new tensor has the axes gone along, then those of what the function gives; a map in place gives the whole tensor it wrote, and its function gives the step or unit. A collection with no subscript is gone along at every axis; a subscript that leaves no axis to go along does not build: the step is then the whole tensor, which a function takes with no map (`f m_(3,)`). A fold is the same going along: its function takes the value so far, of the type of the first, and the step, and gives the next. A step that is an element is given as a read of it gives it (`read as`): one of `Tensor[U8]` is an `Int` (FR-COMP-031 point 4), so the function says nothing of the width, and a map waits for elements still unknown. A step that is an element is given as a read of it gives it (`read as`): one of `Tensor[U8]` is an `Int` (FR-COMP-031 point 4), so the function says nothing of the width, and a map waits for elements still unknown. A step that is an element is given as a read of it gives it (`read as`): one of `Tensor[U8]` is an `Int` (FR-COMP-031 point 4), so the function says nothing of the width, and a map waits for elements still unknown. |
| `axes mapped` | 250 | The axes of a collection gone along: its own; of a rank not known, one for each axis its subscript keeps. |
| `outer shape` | 254 | The shape of a map's result over those axes. |
| `shape inside` | 260 | The shape of a tensor of tensors: the axes of the outer, then those of the inner; of a rank not known when one of the two is. |
| `map function` | 265 | The type the function of a map takes and gives: the step, or the value so far and the step. |
| `gone along` | 272 | Which axes of n are gone along: every one with no subscript; else those marked, and none after. |
| `gone flag` | 276 | Whether an axis of a pair (gone along, size) is gone along. |
| `gone dim` | 279 | The size of an axis of a pair (gone along, size). |
| `map gives` | 284 | What the map gives, once what its function gives is known; a fold, the value of the type of its first, at once. |
| `chosen for` | 298 | What is asked at a place takes that declaration: one place more is picked. |
| `converted for` | 302 | The value at a place is converted so: one place more is picked. |
| `map chosen` | 306 | The map recorded as the choice of its node: its symbol, the types of its operands and its result. |
| `narrow` | 317 | ── Choosing a declaration ── The candidates that fit the operands and the result, each tried and taken back. One: it is chosen. None: the constraint waits on the unknowns of the operands, so that what is said names their types; with none to wait on, said. Several: the constraint waits on the unknowns of the operands and the result; with none to wait on, said. An operand or a result that is an error was said where it was made: the choice says nothing more, and gives an error. A call of one declaration that takes as many operands chooses nothing: it is of that declaration, and what does not fit is said once, where it stands, by the operand or by the result (`sole declaration`). |
| `sole declaration` | 335 | The declaration of a name that has one, a constructor in a pattern too, when it takes as many operands as are given: those are told their types where they stand (`FitWanted`, `one call wants`) or related by the choice (`relate operands`), so what does not fit is said there. Of a name of several no operand can say it, so the choice does (`none fits`). |
| `other causes` | 346 | The candidates that say something else than `one`. In a pattern, two constructors that hold the same member of two unions say one thing of a value of a type known: it is of that member, whichever of the unions brings it (FR-COMP-045 point 5), so they are one candidate. Of a type not known yet they are not: one may be of a union the type has no part in. |
| `one member` | 351 | Whether two candidates are constructors that hold the same member, of one union or of two. |
| `first fitting` | 361 | The first of the candidates that fits, and those after it. Whether none, one or more than one fit is all a choice asks, so it stops at the second: a call tried before its operands are known, which every row fits, costs two tries and not one for each row. The whole list is made for the words of a diagnostic alone. |
| `waits on operands` | 367 | When no candidate fits, makes the constraint wait on the unknowns of the operands, or says that none fits when there are none. |
| `none fits` | 374 | No declaration fits: said once, with the candidates, the types found and the note of the two forms of a lambda when it applies; what the place gives is the type of an error, so nothing more is said of it. |
| `unfit text` | 381 | What is said when no declaration takes the arguments: that tensors have no order, of an order asked of one; the type an operator needs, where one type says all; else the types asked and the declarations there are. |
| `no quota type` | 390 | What is said of a quota when no type of the program has the constructors it is made of: a name with no declaration is refused before this stage, so nothing else is without one here. |
| `operand wanted` | 397 | An operator whose rows on single values take one type and no other, given a single value of another type: that type says all; the rows on tensors come of it. |
| `single other` | 406 | Whether t is known, is no tensor, and is another type than `one`. |
| `operator told` | 412 | The type the operator w needs, said; nothing for a declaration that is not an operator. |
| `operator word` | 417 | The word of an operator between its two operands; none of a declaration of another form. |
| `forms note` | 427 | The note of the two forms of a lambda when an operand of a function type meets a parameter of some candidate whose function takes one value where it takes several, or the other way. |
| `candidate notes` | 432 | The notes of one candidate, operand by operand. |
| `asked text` | 438 | What a place asks of a declaration: the types it takes, when it takes some, and what it gives. |
| `listed elements` | 445 | The built-in that lists the elements of a tensor gives a list of the elements as each is read. |
| `elements of` | 452 | Gives the list of the elements of a tensor as each is read; waits while the tensor or its element type is unknown, and says a fault for a value that is no tensor. |
| `fits` | 466 | Whether a candidate fits the operands and the result of a place, tried on a copy of the solution so nothing is kept. |
| `heads apart` | 482 | Whether no binding makes operand a one the parameter t takes: both have a head, the heads differ, and t is no union, whose members have heads of their own. It is asked of every operand before the first is joined: a head once known never changes, so a candidate it refuses would be refused by `operands fit`, after the tables of the solution were written for it (an operator on numbers has some forty rows, and the operands of a place fit one or two). |
| `result fit` | 489 | The result of a candidate is the node's; a pattern's may be of a member of the type matched. |
| `operands fit` | 500 | Each operand is of its parameter's type, or a value of a member where its union is the parameter. The operands of a type some union holds are related last, so what the others fix of a variable decides whether such an operand is that type or a member of it: no operand's place in the call decides it. |
| `maybe then` | 505 | Applies a function to a present value, or gives nothing. |
| `operand fit` | 509 | Relates one operand to its parameter: the same type, a value of a member of it, or a flat tensor given for a table of rows; operands of held types are taken in the second pass. |
| `sets fit` | 519 | Whether every set a candidate states can still hold the type it is stated of. |
| `in set fits` | 527 | Whether a type may be one of a set: an unknown whose set shares a type with it, or a type with the head of one of it. |
| `chosen as` | 535 | The candidate chosen for place p: its result is the node's; its sets are stated; the operands are related to the parameters as the fit says; one tuple given for several parameters is spread. |
| `result as` | 544 | The candidate's result is the node's; a pattern's is a value of a member where the type matched is. |
| `set constraint` | 549 | The constraint that a type is one of a set, at a place. |
| `listed or none` | 552 | The types held, or none when there are none. |
| `spread at` | 559 | One operand given for several parameters is their tuple: spread, and equated with the tuple of their types where the choice is made (FINDINGS E328). |
| `relate operands` | 568 | Relates each operand of a chosen candidate to its parameter as its fit says: nothing, a member constraint, or an equation. |
| `narrow ref` | 575 | A name given as a value: the candidates whose function type is the value's. |
| `waits on` | 585 | A constraint that cannot act waits on each unknown it reads; with none, what it says is said. The text is worked out only then, by the function given (E584): a constraint waits many times for each time it has something to say. |
| `cands text` | 590 | The candidates as a diagnostic says them, joined by semicolons. |
| `cand text` | 594 | A declaration among the candidates, as the place that asks is said: what it takes and gives. |
| `read of` | 608 | The indices take the first axes of the tensor: each number its axis; a tensor of numbers gathers, its dimensions standing for the axis; a kept axis stays. The axes after the indices stay too (a row). Nothing left: the element, read as the number it is read as. Else a tensor of the same elements with the dimensions left. A tensor whose dimensions are not written has one for each index. A tensor or an index still unknown waits, on one at a time; a tensor never known is one of as many dimensions as indices (`open one`). |
| `no elements` | 625 | A value with no elements read or written at an index: said there, and what the place gives is the type of an error. |
| `list read` | 631 | A list read at one number gives its element; written, it takes one (spec, RMM: `xs[3] = a`). |
| `read in` | 636 | Reads or writes a tensor of known dimensions along its indices: checks their number and types and gives an element or a tensor of the dimensions left. |
| `access left` | 659 | A read or a write that still waits at the end on the elements of its tensor: their type is written nowhere (a parameter typed `Tensor`), and what the program does with an element depends on it, for the tensor does not carry it when the program runs (FR-COMP-020 point 7). |
| `elements left` | 670 | The fault for a read or write whose tensor element type is still unknown at the end, otherwise leaves the place undecided. |
| `access word` | 675 | The word for a tensor access in a diagnostic: reading or writing. |
| `tensor element` | 680 | The element type of a tensor type, the error type for any other. |
| `tensor dims` | 690 | The dimensions of a tensor type, none for any other type. |
| `shape unknown` | 701 | An index that is a tensor of no written shape (the value of an operator on tensors): the shape of what it reads is not known either. |
| `size again` | 716 | The sizes of the axes kept by a letter that stood before, each under the place of the axis that letter kept first. |
| `axis sizes` | 722 | The sizes of the axes that go along with the one at place j, its own among them; none for one that no letter keeps first. |
| `axis joined` | 728 | An index with the one size of the axes that go along with it (`letter size`). |
| `axes left` | 736 | The dimensions the indices leave: an axis kept whole is the axis it reads, one kept by a range the size of its range, a tensor of numbers its own (FINDINGS E538). |
| `index unknowns` | 744 | The unknowns an index still waits on: those of its type when that is unknown. |
| `index type` | 751 | The type of an index taken at a value, none for a kept axis. |
| `index dims` | 757 | The dimensions an index of a type leaves: none for a number, those of a tensor of numbers. |
| `several of` | 773 | Several elements: their tensor; written, their tensor or one number for all, read as an element is; written by a value at letters, the kind and the element of their tensor on the value's own sizes, which are joined by letter (no tensor of no sizes made to stand for them). A value written still unknown waits. |
| `element read` | 790 | An element read: a whole number is read as `Int`; any other element as itself. An element still unknown waits. |
| `element met` | 796 | What an index reads is an element; what it writes is a value where one is wanted. |
| `read as` | 802 | The type an element of a given type is read as: the whole-number types as `Int`, any other as itself. |
| `read as one` | 805 | One step of `read as`: gives the type read as when the element is the one this row names, else what was found so far. |
| `widened` | 813 | A whole number at another width is of that type; a tensor of whole numbers, element by element, a tensor of that type with the same shape. A value still unknown waits. |
| `regrouped` | 830 | A conversion of widths keeps the bytes of the group it takes: a group of one axis gives its size to `group regrouped`; a value of a tensor of no rank written waits on the unknown that holds it (`then shape` binds it when a shape is said); an unknown value waits. |
| `group regrouped` | 844 | The group of one axis of size d at another width: of n lanes of a bits, n * a / b lanes of b bits; a size still unknown waits on its unknown, which the size said wakes (`dim bound`). |
| `on letters` | 857 | An operation on elements at letters (`OnLetters`, FR-COMP-031 point 2): once its result is known, of a row of the table of scalar operations when that is asked, and its operands are known, each letter has the size the operands of a size at it write (a choice not yet made is waited on at the node's place, which the choice wakes); two that differ are said at the node, and a result that writes no sizes has the sizes of its letters when each letter has one. The letters of every operand are letters of the one with the most, else the operands are whole tensors and nothing is said of the sizes. |
| `operated` | 867 | The operands of an operation at letters once each is known: their letters sized and the result shaped. |
| `letters gathered` | 873 | What several reads tell of their letters, with the first unknown a type of them still waits on. |
| `reads joined` | 876 | What the reads so far and one more operand tell together. |
| `first open` | 883 | — |
| `reads sized` | 889 | What the reads of one operand tell. Those under an operation are gathered once, when each has its type, and every operation above reads the answer. |
| `sizes settled` | 895 | Keeps what the reads under an operation tell by its node, when each of them has its type. |
| `axes read` | 901 | The size of each axis of a tensor read at letters, at its letter, each once; a size known at run tells nothing. |
| `axis resolved` | 906 | — |
| `sized axes` | 909 | — |
| `scalar chosen` | 913 | The row chosen at the node is one of the table of scalar operations, when that is asked. |
| `operand open` | 921 | What the type of an operand still waits on: its own unknown, or that of its shape. |
| `letters sized` | 929 | Gives an operation on elements its shape: an axis for each letter of the longest read, with its size; two numbers at one letter are said; no shape when a read has a letter that one has not. |
| `sizes resolved` | 942 | The sizes met at letters, an unknown the solver decided since read as its size. |
| `sizes at` | 945 | What a table by label says of the join at l; no block where it says nothing. |
| `shape operated` | 950 | The shape found, given to the result; a result written with a size or a rank the operands do not tell is refused, for nothing would check it. |
| `letter size` | 961 | The size of a letter, of those met at it: a number an operand writes, else what an operand has there, else a size known at run. |
| `rank open` | 968 | The unknown shape of a type that is a tensor, when it has one. |
| `letter clash` | 974 | Two sizes written as numbers at one letter that are not one: the first, and the first of the others that is not it. |
| `size number` | 981 | — |
| `numbered size` | 988 | The size number among sizes; a size known at run when none is. |
| `values met` | 998 | One type made of several values. While each is a tensor or not yet known, sizes are at stake: a value whose type is not known yet is held until it is, so that none is given the size of another it may not have (A187). Once each is known, or when one is of another type (no sizes to give), the type of each is joined to it at its own node, each meeting it by its sizes first, so the meet does not hang on their order. When nothing else acts, a meet still held is joined (`release held`). |
| `values joined` | 1003 | — |
| `is unknown` | 1008 | A type not known yet, and not one of a set of types (a literal's set holds no tensor). |
| `sizes at stake` | 1015 | A type that may have sizes: a tensor, or a type not known yet. |
| `shape gained` | 1023 | Whether the value keeps its own shape against the wanted type and is checked at that place when the program runs (`Sized`): a rank or a size the wanted type writes and its own does not. |
| `shape held` | 1031 | The shape the value is joined with: its own where the wanted one is gained, else the wanted sizes. |
| `dim held` | 1036 | — |
| `size gained` | 1044 | A size the wanted type writes as a number and the value's type does not know: known at run, or a variable of the function. Two numbers are joined (equal, or no build), and so is an unknown of the solver, which the join decides. |
| `lane of` | 1051 | The bits of a lane of a group of elements of type t (`kn_lanes`). |
| `is whole` | 1057 | A whole number type: one a tensor's element of it is read as `Int` (`kn_reads`). |
| `read of type` | 1060 | The element type of a row of the table of reads. |
| `no width` | 1063 | The fault for a width given to a value that is no whole number nor a tensor of them. |
| `applied` | 1070 | Each argument is a value where its parameter is; as many as the parameters give the result; fewer, a function of the rest; more, the result applied to the rest. A function still unknown waits, and at the end of the function takes the arguments as its parameters (`release open`). |
| `held too` | 1086 | A constraint held is kept by its place, once, until the end of the function releases it or a binding of an unknown it waits on wakes it. |
| `waiting asked` | 1090 | A constraint posed where it cannot be met yet: held from the first, waiting on the types given. |
| `held on` | 1096 | Held, and waiting on every unknown of the types given: the binding of any of them wakes it. |
| `held off` | 1100 | A constraint woken is no longer held: the step it is given holds it again if it must still wait. |
| `given to no function` | 1107 | A value that is no function given arguments: the verdict waits while an argument is still unknown, for an argument of the error type says the fault is elsewhere (`apply left` at the end). |
| `apply left` | 1114 | An application still open at the end: on arguments of the error type nothing is said; a value that is no function is said; else the function given them is not known. |
| `no function` | 1121 | What the application gives is then of the error type: nothing more is said of it. |
| `no function text` | 1125 | The arguments a call was given over those its function takes are told by the name of the function. |
| `given so far` | 1133 | What gave the function of an application, once the function took m arguments more. |
| `applied to` | 1138 | A function of no parameter is called by `()`: the one argument it takes is the unit value. |
| `arguments at` | 1148 | Relates each argument of an application to its parameter as a member constraint. |
| `make agent` | 1157 | The step is a function. Of a step alone, the agent takes its parameters as one message and answers its result. With a first state, the first parameter is the state, which the first state is a value of, and the others are the message; what it answers is decided by the step's result. A sink answers nothing and keeps the state its step gives. |
| `step missing` | 1169 | The fault for an agent made of a value that is no function. |
| `agent of` | 1173 | What `agent` makes of a step: one with no state, or one with the first state given before its options. |
| `message packed` | 1183 | The runtime gives a step one message after its first `lead` parameters (the state): a step whose message is several parameters is given as one that opens the message into them (`Packs`). |
| `state twice` | 1190 | The runtime takes from a step with a state its new state and its reply, the two parts of what it gives: a step whose state is what it answers is given as one that gives its result twice. |
| `stateless agent` | 1199 | The type of an agent made of a step alone, or of a sink alone. |
| `stateful agent` | 1206 | With a state: the first state is a value where the state is; the message is the rest of the parameters. An agent of a step answers what `answers of` decides; a sink's step gives the state. |
| `answered` | 1219 | One more constraint to solve, put beside those the state already wakes: the equation that made the agent's type may have woken some (a fork on whether a name holds a tensor), which stay. |
| `no state given` | 1223 | A step whose result is neither the state nor the state with a reply. |
| `answers of` | 1232 | What an agent with a state answers, from its step's own type first: a step that gives the state answers it; one that gives the state and a reply answers the reply, whatever the state is. Then, with nothing left unknown, from the state it keeps. A step that gives neither does not build. |
| `second answer` | 1242 | Decides what an agent answers when its step gives a state and a reply, or says that the step gives neither. |
| `packed` | 1255 | The message of several parameters is their tuple; of one, that one; of none, `()`. |
| `field of` | 1263 | The record's type known: the field of that type among those the name may be, its type with the variables the type's arguments; an unknown record waits. |
| `sym index` | 1277 | The number of a symbol. |
| `field chosen` | 1281 | The field chosen for a place: in solving it records the field with its type from the record's arguments, and in T it reads that choice back, or the name written when none was made. |
| `own unknown` | 1294 | The unknown of place p for variable j of a type that gives it no argument: the field `jobs: [Job]` of `type Job A` is read as a `Job` of an unknown of the place it is read at, which its uses solve as any other. A field is read at a node, never at a local or a variable written alone. |
| `hold` | 1305 | The one place of unions and of dropping: relates a value to the type wanted, making a member a value of its union, dropping a value where `()` is wanted, or waiting while a type is unknown, else equating them. |
| `value compared` | 1314 | An operand of `==` or `!=`, its type with no size in it: two tensors of one element type are compared whatever their sizes, which are part of the answer (FR-COMP-020 point 10). An operand whose type is not known yet waits for it, so that it takes no shape from the other. |
| `single known` | 1322 | Whether t is known, and is neither a tensor nor what a fault gives. |
| `shapes forgotten` | 1328 | The type with every tensor in it of any shape. |
| `value held` | 1340 | A value given where a type is wanted: joined, turned into the type, or held until more is known of the two. |
| `flat as rows` | 1361 | A tensor of one dimension where a table of rows of a written size is wanted: the rows of its elements in their order (FR-COMP-034 point 13; the program stops when it is not whole rows). The elements are one type. |
| `checked shape` | 1382 | The mark of that check at the place. |
| `part untold` | 1389 | Whether part of the type had is still unknown where the wanted one writes the shape of a tensor: the place waits, for made one now the unknown would take the shape wanted for its own. |
| `inputs met` | 1401 | What a function takes, made one with what the wanted type gives it, while what it gives waits. |
| `kept shapes` | 1412 | The shapes a type writes, asked when every type is known: the tensor itself is checked at run; one inside a list, a tuple, a function or a member of a union, whose shape its type does not tell, does not build. |
| `shapes lowered` | 1424 | What every place noted says once more, of types that may say less now. Each waits on the unknowns it reads, and a type that comes down wakes what reads it (`lowered to`), so a place is asked again only when something it reads has changed: the work is the places and the changes, never one by the other. |
| `lower awaited` | 1430 | A place noted waits on each unknown its types go through, as they are now. |
| `meta told` | 1434 | The unknown that holds a type: the one whose type comes down. |
| `told types` | 1438 | The types a constraint noted reads to say what is given at its places (`made one`, `values put`). |
| `PutAt` | 1450 | A type given where another is wanted, at a place. |
| `made one` | 1453 | The types a constraint noted makes one, as they are now: what is put at a place, and the place. |
| `flows to` | 1465 | — |
| `values put` | 1469 | The values a constraint noted puts at places, with the types wanted there now. |
| `params filled` | 1481 | The parameters n arguments fill, and what the function gives after them. |
| `after params` | 1488 | The same, for a function whose parameters are given. |
| `part at field` | 1497 | The type a field of a record has now, by the arguments of the type of the record. |
| `equal kept` | 1506 | A place that says a shape what is put there does not say: a function asked it of the place, and nothing checks it. |
| `given lower` | 1514 | What a place noted says once more, of types that may say less now. |
| `asks raised` | 1519 | — |
| `named before given` | 1523 | What a message on a tensor given with no shape known asks for. |
| `reads kept` | 1527 | What a constraint made of a shape that turned out not to be known. |
| `shape kept` | 1534 | That question at one place. |
| `value kept` | 1537 | — |
| `whole types` | 1549 | A value whose type leaves out its last parameters (what an agent keeps, FR-COMP-009 point 5), given where the type wanted knows them: nothing says that what the value has is what is wanted, so it does not build. A parameter the use leaves unknown asks nothing of it. |
| `whole type` | 1552 | — |
| `short type` | 1560 | Whether a type, or a part of it, leaves out an argument that the type wanted has and that is known. |
| `is open` | 1570 | — |
| `shape untold` | 1576 | Whether a tensor inside a value has a shape its type does not tell where the type wanted writes it; what a function takes goes the other way. |
| `tensor untold` | 1588 | The same of a part, which may be the tensor. |
| `maybe or` | 1593 | The value held, or a default when there is none. |
| `followed` | 1598 | What stands at the parameters of a type that follow a member (ADR-0039 rule 4). |
| `list follow pick` | 1603 | The elements of a list at the places a list of flags marks. |
| `follow flags` | 1608 | The flags telling which arguments of a type follow a member, none when it has none. |
| `PartPair` | 1613 | A part of a value beside the part wanted where it stands; `pp_follows`: a value of a member may stand there (ADR-0039 rule 4). |
| `parts beside` | 1617 | The parts of a value whose types are asked each by itself: through the arguments of a type that follow and through tuples, down to where no union is wanted. |
| `args beside` | 1624 | The same for the arguments of one type, each with whether it follows a member. |
| `parts flow` | 1632 | Whether the parts of the type given flow to the wanted one, so each may be of a member. In a pattern they flow the other way: a part of it is given the part of the value matched, so it is of that part's type, and the pattern that stands there says which member it takes. |
| `follows union` | 1636 | Whether a type is a union or has one where a value of a member may stand. |
| `part open` | 1644 | A part not known yet where a union is wanted: what is known of it later says whether it is the union or a member. Made the union now, `[f x]` would hold or not by which was read first. |
| `parts open` | 1647 | The parts of a value that are still open. |
| `part type` | 1651 | The type a part must be: the one the member holds, when it is of a member of the union wanted. |
| `part asked` | 1656 | A part asked: one of a union and its members when it is open, else the type it must be. |
| `parts held` | 1664 | Each part by itself; those still open wait, beside one another as a tuple, and the others are asked once. |
| `parts fit` | 1674 | The same tried: the solution with the parts made one, or nothing when one cannot be. |
| `part tried` | 1677 | The same for one part. |
| `is union` | 1682 | Whether a type, as bound so far, is a union. |
| `hold union` | 1695 | The wanted a union: the type had one of its members, through nested unions, is made a value of it; an unknown had is one of the union and its members, and waits; any other is equal. |
| `has members` | 1703 | Whether a type is a union with members. |
| `is held` | 1706 | Whether a type is a declared type that holds others. |
| `member types` | 1718 | The types the members of a union hold, the variables of the union its arguments, and through a member that is a union, the types its members hold; a union met again is not entered. |
| `reach types` | 1722 | The unions entered and the types met, the last first. |
| `reach type` | 1727 | A type a member holds put among those met, with what its members hold when it is a union. |
| `held of` | 1732 | The types a member holds, with the variables of the union taken as its arguments. |
| `member path` | 1742 | The members a value of type h is made a value of the union through, the inner first, with the type the innermost member holds; nothing when h is no member. A union that holds the type itself says it (`um_held`); else the unions it holds are asked, each entered once however many members lead to it. Which way is taken changes nothing: a value of a member is a value of the union as it is (ADR-0039 rule 5). |
| `WaySought` | 1748 | The search of the member that leads to a type: the unions entered, and the way once it is found. |
| `way sought` | 1751 | The search of the member that leads to a type in one union not entered before: the member that holds it, else the unions it holds. |
| `way ended` | 1760 | A way of one step: the member and the type it holds. |
| `way inside` | 1766 | The way on through member k, a union, when none was found before it. |
| `way longer` | 1773 | A way found with one more step, the outer union. |
| `release open` | 1780 | Every held `Member` whose wanted type is unknown becomes an equation: where no declared type is expected, the two must be one (ADR-0039 point 3). |
| `open one` | 1783 | At the end of a function, makes an open `Member` an equation, an open application a function of its arguments, and an open read an equation, keeping the rest held. |
| `release held` | 1798 | When nothing else acts, every held `Member` one of whose two types is still unknown makes them one: no union is made of the values that meet there; and every held `Meet` is joined. Which are made one is decided on the types as they stand before any is, so that the order of the members decides nothing; the others are held again. |
| `released` | 1802 | Whether a held request still waits for a type or a rank, asked when nothing else acts: `had one` then joins it or gives the rank its default. |
| `had one` | 1822 | At the end of a function, makes a held `Member` whose type had is unknown take the type wanted, keeping the rest held. |
| `ranks untold` | 1834 | Shapes nothing told when nothing else acts are of a rank not known. |
| `rank untold` | 1837 | One of them. |
| `ranks waited` | 1843 | The shapes a read waits on: that of its tensor, those of its indices. |
| `default` | 1849 | The one default (ADR-0029 point 7): an unknown still in a set becomes the first type of its set (the registry and the literals write it first: `Int` for a number, `String` for a text of one character). |
| `defaulted one` | 1852 | Binds an unknown that still has a set to the first type of its set. |
| `leftover` | 1865 | What still waits is said at its place. A place whose whole type is still an unknown holds a value nothing types: it is said there once and becomes the type of an error. Any other unknown still free, inside the type of a place or in what a declaration's variable stands for, is the type of no value of the function, since a value is made at a place of its type (`[]`, `Nothing`, what an agent written `Agent In Out` keeps): it becomes `()` (ASSUMPTIONS A125). An unknown size becomes a size known when the program runs. |
| `unheld chosen` | 1876 | What a chosen declaration's variable stands for, when nothing fixes it: a type of no value, or a size known when the program runs. |
| `inst unheld` | 1879 | Settles what a variable of a chosen declaration stands for when nothing fixes it: a size becomes known when the program runs, a type is settled by its unknowns. |
| `unheld in` | 1884 | The unknowns and sizes left inside a type: of no value, and known when the program runs. |
| `unheld at` | 1889 | Settles the unknowns left inside the type of a place. |
| `left out` | 1892 | — |
| `still waits` | 1897 | A choice that still waits is said once at its place, as no declaration fitting or as several; what it gives is the type of an error. |
| `fork left` | 1920 | A node that waits still on whether a type is a tensor: a map, as a choice left open (no candidate that fits is said as such); the value of a left side with letters and a name it bound, said at the node. |
| `open choice` | 1929 | A choice still waiting at the end of a function: says no declaration fits, or that the types do not decide. |
| `undecided` | 1938 | A place still open at the end: what it gives rests on a fault said before when what it takes does, and nothing more is said; else the types here do not decide it. |
| `alone left` | 1947 | A variable of a type written alone that the body did not fix is that variable (ASSUMPTIONS A128). |
| `free at` | 1963 | Says that the type of a place whose whole type is still unknown is not determined, and makes it the error type. |
| `free sizes` | 1969 | The unknown sizes the tensors of a type still hold. |
| `sizes in` | 1972 | The unknown sizes of the tensors a type holds, at any depth. |
| `free ranks` | 1976 | The unknown shapes a type still holds. |
| `rank here` | 1979 | That of one tensor type. |
| `dims here` | 1984 | The unknown sizes of the dimensions of a tensor type itself. |
| `size meta` | 1995 | The unknown a dimension is, when it is one. |
| `run size` | 2001 | Binds an unknown size to a size known when the program runs. |
| `held left` | 2006 | A constraint held to the end: a member still open is the type wanted; an application whose verdict waited on its arguments is decided now; the others were decided where they were held. |
| `round` | 2031 | A round (11-compose-types): the constraints woken at the least node are taken and each is run, until none is left. A held constraint waits on its unknowns, so only a binding that can change its verdict runs it again: the work of a function is its constraints and its bindings, never rounds times constraints held. A constraint woken is a fact not yet read, so a round never ends with one. |
| `algebra meant` | 2037 | Whether the name read at node k is a product of the algebra of indices, once the solving has said it. |

## `lib/front/check/strictness.ridgun` (296 lines)

| Function or type | Line | What it does |
|---|---|---|
| `strict faults` | 43 | The strict rules of a file of S: its signatures, and the bodies of the clauses of each function. `marks`: the spellings of the marks of the program; `src`: the text of the file. |
| `writing faults` | 46 | The strict faults of the signatures and of the bodies of the clauses of a list of items. |
| `written body faults` | 49 | The strict faults of the clauses of one signature item, none for any other item. |
| `clause faults` | 60 | The strict faults of one clause: its lone choices and the alternatives that could be clauses. |
| `lone choices` | 75 | Each such choice of the body, at its place: alternatives when a pipe gives it its value, else a guard block. |
| `lone kind` | 80 | The places where choices a pipe takes start, from the pair the walk gives. |
| `lone faults` | 83 | A diagnostic for each choice of one line `otherwise`, in source order. |
| `lone fault` | 88 | The diagnostic of a lone `otherwise` choice, worded for alternatives after a pipe or for a guard block. |
| `lone seen` | 93 | The places of the choices of one line `otherwise`, and where the choices a pipe takes start. |
| `piped arms` | 104 | In a row, the first place of each choice written after a pipe. |
| `pipe mark` | 110 | Whether an expression is the mark of the pipe `->`. |
| `pipe target` | 115 | The start of the choices an expression gives, when it is written as choices. |
| `clause alternatives` | 123 | A clause whose body is alternatives on the tuple of its parameters, that the rule of front/meaning/alternatives can write as clauses: said once, at the body. |
| `lone names` | 136 | The names of parts each of which is a name written alone; nothing when one is not. |
| `as clauses fault` | 139 | The fault asking for a clause for each pattern, when the alternatives can be written as clauses. |
| `lhs parts` | 146 | The parts of the head of a clause, or the head alone when it is not a row. |
| `clause params` | 152 | The parts of the head of a clause in the places of the types of its template. |
| `param of` | 160 | A name written alone; `_` and any other part are none. |
| `tuple piped` | 167 | `(a, b) -> / …`: the elements of the tuple and the alternatives. |
| `tuple and arms` | 173 | Joins a tuple and its alternatives into one pair when both are present. |
| `spread on` | 179 | An alternative takes the tuple apart, element by element, or takes it whole (`otherwise`, `_`). |
| `pattern spread` | 184 | Whether a pattern takes the tuple apart in the given number of elements, or takes it whole. |
| `arm shapes` | 193 | The shape of each alternative (front/meaning/alternatives): a slot for each element, whether a condition guards it, and the words its condition and its result use (more words than names is safe: it only keeps alternatives as they are). A pattern of another form is numbered by its text: two alternatives that write it alike write equal values. |
| `in arm order` | 196 | The shapes of the alternatives in source order, dropping the texts seen. |
| `shape of arm` | 200 | One more shape, with the texts of the patterns of other forms met so far. |
| `arm shape` | 203 | The shape of one alternative: a slot for each element of its pattern, whether a condition guards it, and the words its condition and body use. |
| `pattern slots of` | 208 | The slots of a pattern: one for each element of a tuple pattern, or all wild when it is not a tuple. |
| `slots in order` | 213 | The slots built in source order, with the texts seen. |
| `slot written` | 216 | Adds the slot of one element of a pattern: wild, a name, or another form numbered by its text. |
| `words used` | 225 | The words written in some parts of S. |
| `item signature diags` | 229 | The diagnostics of the signatures among the items of a file. |
| `signature diags` | 240 | The strict faults of one signature: `_` in words of the name and the form of the results. |
| `fault at` | 245 | A type-error diagnostic at a span for the function of a given name. |
| `underscore diags` | 249 | Each word of the name written with `_`, at the word. |
| `result diags` | 265 | The results as written are types side by side; whether `Maybe (K, V)` is one type with its argument is known in stage 3. What the signature writes says two faults: one group of parentheses with something inside, alone; a tuple with commas, alone (the outputs written as one tuple). `=> ()` is the empty group, the type `()`; a tuple beside another type is a value of its own or an argument, in the first place as in any other. |
| `Nested` | 276 | How many calls stand one inside another at a node, and what is said of the nodes under it and of it. |
| `deep calls` | 280 | What strict mode says of the calls of one function: a call with three calls one inside another in its operands is said, once for each line of calls, at the first that has them. `holder`: the function as a diagnostic says it. |
| `nested at` | 283 | — |
| `calls inside` | 294 | The calls a part brings to the node over it: none from a value a pipe gives, from the body of a lambda, from a value in the braces of a text, or from what a node does before it gives its value. |
| `parts inside` | 301 | The parts of a node written inside it: those that give its value, else all of them. |
| `shows value` | 309 | Whether a node is the text of a value written in the braces of a text. |
| `written call` | 315 | A name with its operands after it, or a value applied to operands. No call: a name alone, a constructor, an operator, a form of the grammar. Declarations that share a name are written alike. |
| `called by name` | 320 | — |
| `deep call` | 325 | — |
| `dropped values` | 337 | A line of a block before its last one that acts and gives a value (not `()`), with no `-> ()` after it: strict mode asks the program to say that it drops the value. A line that does not act is the error of point 2 (`idle lines`), which `-> ()` would not mend. A value every build asks a word for was said there (`untold lines`). `holder`: the function as a diagnostic says it. |
| `left freely` | 344 | A call of a row with a form of its own for a value nothing takes (`lc_left`): a `send` whose reply nobody waits for says all it does as it is written (FR-COMP-009 point 2). |
| `row carried by` | 351 | — |
| `dropped value` | 357 | The fault when a line that acts gives a value that is not `()` and the program does not say it drops it. |
| `own functions` | 369 | The functions of the files that no library brought. |

## `lib/front/check/tensors.ridgun` (679 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `Kinds` | 39 | The symbols of the types the rules name, found once by their words, and the text of a type. |
| `tensor faults` | 49 | The tensor faults of every node of every function, with those of names written as subscripts. |
| `named types` | 56 | The symbols of the types a list of registry words names. |
| `faults of function` | 60 | What is said of the elements and the shapes of the tensors of a function, by the rule that finds it. |
| `function tensor faults` | 68 | The faults of the nodes of one function, each read with the nodes under which a node goes over elements, found once for the function (`over ids of`). |
| `tensor fault` | 72 | The tensor faults of one node: a made tensor, an element read, a call, or writes by lines of a parallel block. |
| `par write faults` | 113 | The elements the lines of a `//` write, after them and before the rest (stage 4, `writes before`): of a tensor of numbers only, until a rule makes two tasks that change one value safe (FR-COMP-020 point 11). |
| `par element fault` | 152 | The fault when a parallel block line writes elements into a tensor of non-numeric elements. |
| `is number` | 198 | Whether a type is a numeric type. |
| `is whole` | 202 | Whether a type is a whole-number type. |
| `may hold others` | 209 | Whether elements of this type may be others than those an operation takes: a variable of the function stands for any type, so what works over numbers does not take it (FR-COMP-020 point 7). A type stage 5 could not find is said there. |
| `has default` | 215 | A type whose values have a default: a number, a character, a text, a truth value, a list. |
| `is known` | 221 | A type known: not a variable of the function nor left unknown. |
| `form faults` | 227 | The faults of a tensor made: its dimensions, its default and its literal. |
| `made faults` | 239 | The fault of a `Tensor_GPU` whose elements are no numbers. |
| `said if` | 244 | A one-diagnostic list when the condition holds, none otherwise. |
| `default fault` | 248 | The fault when a tensor made without `with` has elements of a type without a default. |
| `literal fault` | 257 | The fault when a tensor literal holds elements that are not numbers. |
| `said at` | 264 | A type-error diagnostic at the place of an expression. |
| `read faults` | 268 | The faults of the axes of an element read. |
| `tensor place faults` | 273 | A tensor given as one place among several of a read or a write: refused, for the elements of a tensor give the places of a tensor of one axis only (FR-COMP-031 point 14). Why here: no stage after gives it a meaning, and its word is an address (FINDINGS E582). |
| `tensor place fault` | 278 | That fault of one place. |
| `index fault` | 289 | An axis taken at a tensor of indices takes them whole numbers. |
| `arg faults` | 307 | Every `arg` of a read is said at it, but those of the read that is the collection of a map; the kids of that read are read as any other (FR-COMP-010 point 3). |
| `arg told here` | 311 | The `arg` of the places of a read, each said at it. |
| `arg kids` | 318 | The nodes under a node where an `arg` is looked for: those of the collection of a map in place of the collection itself, every other one as it is. |
| `map collection` | 326 | The collection of a call of a map, when the call is one. |
| `arg said` | 364 | — |
| `index faults` | 380 | Each read of T says where it stands (`Algebra`, written once by stage 5): under the algebra a letter alone is an index, and a name of that word in scope does not build; every index the result lacks is summed with another operand of `@`; a letter given a value is no letter of the result. Out of it, `j=e` and `i=a..b` do not build, and a letter alone that names nothing is a name the scope does not have: the one fault said of it. |
| `index here` | 385 | The faults of the algebra a node has itself: the letters of a result, the places of a read or a write. |
| `letter ranges` | 397 | Each range a letter of a read goes over, with its letter and where the read stands. |
| `axis ranged` | 403 | The range of one axis kept by a letter. |
| `one range text` | 410 | What a letter is, and the two ways out for whoever gave one two ranges. |
| `range clashes` | 417 | A letter is one index, so the ranges it goes over in one expression are one: each the same as those before it, `seen`, by ends that are a number or a name. |
| `same range` | 426 | Whether two ranges are written with the same ends. |
| `same end` | 430 | Whether two ends are one number or one name. |
| `diagonal mapped` | 437 | What is said of a letter that stands twice in a map in place. |
| `diagonal in place` | 443 | A map that writes its results where it read them goes along a region of its tensor, whose axes are axes of the tensor: a diagonal is none. |
| `written again` | 451 | The letters of a list that stand before in it, each with where it is written again. |
| `diagonal faults` | 458 | A diagonal, read or written, is a loop, which goes over numbers (FR-COMP-031 point 17): a tensor of values has none. |
| `order fault` | 467 | A tensor of values is a value in another order of its axes only when it is one: a loop goes over numbers (FR-COMP-031), and the rows of a tensor of values are its own. |
| `lettered statement text` | 484 | Where a letter with a value or a range is read. |
| `place fault` | 488 | What is wrong with a letter by where it stands: in a statement written at letters, or outside one. |
| `letter word` | 518 | — |
| `unsummed faults` | 523 | Each index of a read of the value that the result lacks and that no two operands of a `@` share, said at its letter. |
| `unsummed fault` | 528 | — |
| `diagonal text` | 536 | What a letter written twice means, for whoever named a new tensor with one. |
| `every index text` | 540 | Why each letter of a result is one of its value. |
| `result faults` | 545 | Each letter of the result is an index of the value, once; a letter given a value is said as such, and a value that reads no letters is named as it is. |
| `indices read` | 556 | Each letter of an axis kept by a read that makes the value, with where it is written. |
| `value reads` | 562 | The reads that make a value, each with its place and its axes, in the order of the walk. |
| `read with axes` | 565 | — |
| `value makers` | 572 | The nodes that make the value of a node: the operands of an operation, a width, the body of a loop over letters; a read makes its value itself. |
| `axis index` | 582 | — |
| `named read` | 592 | The letters of the places of the reads that make the value written with a value or alone in scope. |
| `axis named` | 595 | — |
| `product operands` | 602 | The letters of each operand of each `@` that makes the value, an operand at a time. |
| `operands contracted` | 606 | The letters of each operand of an `@`, an operand at a time. |
| `product kids` | 613 | The nodes that make the value of a node, but an `@`, whose operands are read by `operands contracted`. |
| `operand letters` | 619 | An operand of `@`: the letters of its read, or the operands of the `@` it is. |
| `shared letters` | 625 | The letters two of the lists have. |
| `call faults` | 631 | The faults of a call to the matrix product or to a group written with its numbers. |
| `lanes faults` | 643 | A row on lanes (ASSUMPTIONS A186) takes and gives groups whose sizes the build knows, 1 to 64 elements on one axis (FR-COMP-034 points 1 and 10): a group is held as its lanes, one for each element. A pick writes its positions in the source, each in the groups it picks from (point 11); an instruction writes its immediates in the source (point 2). |
| `lanes operand fault` | 649 | — |
| `width fault` | 660 | A group read at another width keeps its bytes (FR-COMP-034 point 11), so its bits are whole lanes of that width. |
| `group bits` | 665 | — |
| `lane bits` | 671 | The bits of a lane of a group, by the type of its elements (`group elements`). |
| `bits of word` | 676 | — |
| `group sized` | 682 | A group of one axis whose size the build knows, 1 to `group most` elements. |
| `group size` | 687 | — |
| `positions fault` | 694 | The positions of a pick: numbers written in the source, each below the lanes of the groups it picks from, those of the second after those of the first. |
| `lanes known` | 701 | The lanes of the groups a pick picks from, when the size of each is known (else `group sized` says it). |
| `position fault` | 704 | — |
| `whole fault` | 716 | An arithmetic or bit operation between two whole tensors, neither read by subscripts, does not build (FR-COMP-030 point 5); `==` and `!=` compare them whole. An operation between a whole tensor and a number does not build, comparisons too (TS-COMP-030). |
| `gives elements` | 736 | Whether an operand gives elements: it goes over them itself, or it is a part of an element-wise expression, which stands opened in the whole (`each opened`): an operation of the table over elements (`ov` says it of the nodes below), a width of one, a read at the place one gives. It ends: each step is a node below. |
| `read place` | 743 | The place a read by one index is at. |
| `letters fault` | 750 | An element-wise expression over the letters of its longest read, where another read has a letter that one has not: nothing says which elements meet (FR-COMP-031 point 2). Two reads that share a letter the result is not to have are a product. |
| `letters listed` | 757 | — |
| `are or is` | 760 | — |
| `number with whole` | 768 | One operand a whole tensor and the other a value of a named type that is no tensor. |
| `named value` | 771 | Whether a type is a named type (a type still unknown or in error says nothing). |
| `whole operand` | 784 | An operand that is a tensor as a whole: of a tensor type, with no node that goes over the elements of a tensor at any depth (`a_i * a_i` in `a_i * a_i + b_i` is element-wise before it is wrapped as one). |
| `over ids of` | 790 | The nodes of a tree under which, or at which, a node goes over the elements of a tensor (`goes over`), by their ids: one walk from the leaves up, so a chain `a_i + b_i + c_i + ...` costs its length, and every operator reads its operand in constant time (FR-COMP-047 point 11). |
| `over ids below` | 794 | Whether e goes over elements at it or below it, and the ids found so far with those of e's tree. |
| `over ids with kid` | 799 | — |
| `over ids noted` | 804 | — |
| `product fault` | 809 | `@` between two tensors that are not read by subscripts is the matrix product: rank 2 each. |
| `is subscripted` | 817 | Whether an expression is a read of elements by subscripts. |
| `written rank` | 822 | The rank a tensor type writes, when it writes one. |
| `rank said` | 826 | The rank of one side of a matrix product as its message writes it. |
| `group fault` | 830 | The faults of a group written with its numbers: 1 to 64 of them, all written in the source. |
| `is literal` | 838 | Whether an expression is a literal. |
| `subscript names` | 845 | The walk keeps the locals in scope by their spelling: a pattern binds its locals for what follows it, a lambda and an arm for their bodies, the lines of a `//` for one another and the result. |
| `binding subscripts` | 850 | The names a `=` binds that the lexer reads as subscripts, said where they are bound. |
| `after letters` | 857 | The value as it is written: one given the letters of a name stands where those letters do, and under it is the value. |
| `scoped kids` | 865 | The nodes under a node, each with the locals in scope there by their spelling: a pattern binds its locals for what follows it, a lambda and an arm for their bodies, the lines of a `\|\|` for one another and the result. |
| `scope of block` | 878 | A scope with what the statements of a block bind, one after another. |
| `scoped arm` | 886 | The condition and the result of an arm, each with the scope its patterns bind. |
| `scope of` | 891 | The scope with the spellings of some locals added, each with its type. |
| `scope named` | 897 | The locals bound to a value. A name with letters whose value reads elements makes the tensor of the word before its `_`: `b_ji = a_ij` makes `b` (FR-COMP-031 point 16), so that word names it too. One whose value reads none is a whole name: `round_keys = Tensor[...]` makes no tensor `round`. |
| `made with letters` | 903 | — |
| `stem named` | 909 | The tensor a name with letters makes, under the word before its `_`. |
| `pats locals` | 916 | The locals the patterns of a list bind, in the order of the walk. |
| `bound subscripts` | 920 | A local bound by a name the lexer reads as a subscript (`h_x`), where `h` is a tensor in scope. |
| `bound subscript` | 923 | The fault when a name bound reads as the subscript of a tensor in scope. |
| `is tensor name` | 935 | Whether a word names a tensor in the scope. |
| `local place` | 941 | Where a local is bound; the whole body for one of no place. |

## `lib/front/check/texts.ridgun` (144 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `Shown` | 27 | What the rule reads: the rows, the declared types whose parts have no text, and the text of a type for what is said. |
| `text faults` | 30 | The faults of values shown that have no text, and of `idem ::` parameters not compared by value, over every function. |
| `idem compared` | 37 | An `idem ::` function keeps a result for each different arguments: a parameter that is not compared by value stops the build, at the declaration. |
| `shown fault` | 48 | A value given to the row that makes the text of a value, of a type with no text; or one that holds a tensor written `Tensor`, whose elements are of a type not written: its text depends on that type, which the tensor does not carry when the program runs (FR-COMP-020 point 7). `ks`: the variables of the signature a letter names. |
| `holds unwritten` | 89 | Whether a type holds a tensor whose element type is a variable that the signature does not name by a letter. |
| `lettered vars` | 102 | The variables of the signature of a function that a letter names. |
| `var of letter` | 107 | The number of the variable a letter of a signature names. |
| `makes text` | 110 | Whether a symbol is a row of the registry that makes the text of a value. |
| `has no text` | 116 | Whether a type is a function, a type of another thread with no text (an agent, a sink, the place of a reply), or holds one in its arguments or parts. |
| `type spelling` | 120 | The name a built-in type is spelled by in the registry; a type of a source has none. |
| `textless types` | 128 | The types with no text: those of threads, and the declared types a part of which has none, at any depth. |

## `lib/front/check/typed.ridgun` (1005 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `TFn` | 30 | A function of T: its symbol, its parameters, its body, how many locals it has, the type of each local and the place each local is bound at. |
| type `TExpr` | 32 | An expression of T: its place, its number, its type and its form. |
| type `TKind` | 46 | The kinds of N, typed; `TECall` and `TERef` name the chosen symbol and the types of its variables; `TEInject`, `TESpread`, `TEPack`, `TEDrop`: the conversions (03 §6); `TEPack k f`, a function of several parameters given where a function of its first k and one tuple of the rest is wanted (the step of an agent, FR-COMP-009 point 1). `TEEach`: an element-wise expression (06, loops; FR-COMP-031), the letters of the axes it goes over and its body, the operations on one element, with reads with letters and numbers at its leaves. `TEError`: a node stage 5 could not type, with the operands it was written with, typed (law 5: a fault under it is said at its own place). |
| type `TArm` | 78 | An arm of a choice: its patterns, its condition if any, its result. |
| type `TBind` | 80 | A line of a `||` block or a binding: its pattern and its value. |
| type `TField` | 82 | A field of a record given a value. |
| type `TAxis` | 84 | — |
| type `TRange` | 86 | A range: where it starts and where it ends. |
| type `TPat` | 88 | A pattern of T: its place, its type and its form. |
| type `TPKind` | 93 | `TPAmong`: a member of a union written with a pattern that takes every value of the member's type, as the constructors those values may have, each with the number of its parts, and that pattern. Stage 6 and the lowering write it when they read a match by heads (`plain pat`); T never holds it. |
| `RowsAsked` | 108 | What the typed core asks of the table of rows: the scalar operation a symbol is carried out by, and the rows of each operator, each with the type of its operands and its result. |  |
| `t written` | 113 | The function of T with what solving said and what the verifier finds: each node of N with its type, the symbol chosen with its instantiation, and around it the conversions the answer has for it. |
| `uses broken` | 124 | A function that uses a declaration whose signature holds the type of an error rests on what was said where that signature is written. |
| `chosen broken` | 127 | Whether the symbol chosen for a place has a result or a parameter whose type holds an error. |
| `signature said` | 131 | A function whose signature holds the type of an error rests on what was said where it is written. |
| `written node` | 135 | The typed node of a node of N: its type resolved, its kind written from the answer, and the conversions the answer has for its place around it. |
| `each wrapped` | 154 | A node is an element-wise expression when it is an operation of the table of scalar operations (`sc` names the row of a symbol) whose value is a tensor, the width of one (`as U8`), a read of a tensor at the place one gives (`t_(x_i)`), or a write of a tensor at its letters (`a_i = e`, point 16) or at the place one gives (`q_(p_i) = v`, point 14), and an operand of it goes over elements: a read with a letter for each axis it reads (`a_ij`), or an element-wise expression; every other operand is one number for all the elements. It is written `TEEach` from the leaves up: those under it are opened into its body, and its letters are those of its read with the most letters, of which every other read has some, in any order (point 2; FR-COMP-010 point 2, one rule of indices). Any other combination is not one: the operation takes its operands as whole tensors. |
| `goes each` | 160 | Whether some argument goes over the elements of a tensor, and every one is one value or goes over them. |
| `each body` | 164 | An operation between whole tensors read as one on their elements, the operands opened; none where it is not one. |
| `one space` | 210 | Whether the letters a write is made at and those of its value are all letters of the longest of them: one loop does both. |
| `one or each` | 214 | An operand of an element-wise expression goes over the elements, or is one number for all of them. |
| `each opened` | 218 | An element-wise expression as its letters and its body. |
| `eached` | 255 | The node `e` as an element-wise expression of the body, over the letters of its read with the most. They are asked of `e` and not of the body: an operand that is an expression itself has those of its own longest read. |
| `letters longest` | 258 | — |
| `letters beside` | 262 | The letters of the reads of a body that are none of the space it goes over, each once. |
| `letters fit` | 270 | The letters of a read are letters of the space, in any order: one rule of indices for the element-wise expression, the product and the transpose (FR-COMP-010 point 2), a read at axes of the space in the order its letters give. |
| `kept read letters` | 275 | The letters of the axes a read keeps, each with one and each once, in their order; an axis at a value gives none, and a read that keeps an axis with no letter, or none, has no letters. |
| `value axes letters` | 287 | The letters of the axes of a value, in their order: of an element-wise expression, its letters; of a read, those of the axes it keeps. |
| `goes over` | 323 | Whether a node goes over elements: an element-wise expression, or a read whose kept axes each have a letter (`kept read letters`: `a_ij`, `a_(i, 3)`, `a_(i=0..2, j)`; FR-COMP-010 point 2). |
| `goes diagonal` | 359 | Whether a letter stands at two axes of a read or a write: what is read or written is then a diagonal of the tensor and never the tensor as it lies, so it is a loop also where it stands alone (FR-COMP-031 point 17). |
| `axis run` | 365 | The letter an axis runs with. |
| `letters written` | 373 | The letters a tensor is written at element by element: every axis has one, or some stand at two axes, whatever the others are taken at. Any other write is of a part of the tensor as it lies. |
| `lettered axes` | 379 | The letters of the axes of a read, each once, when every axis runs with a letter. |
| `opened each` | 389 | An element-wise expression as the body it holds; any other node as it is. |
| `leaf letters` | 397 | The letters of every read with letters in a body: those under an operation, a width, the place of a read or a write by index, the value written; a read with letters is a leaf, and a write at its letters has them. |
| `leaf here` | 402 | The letters a node has itself: a read at the letters of the axes it keeps, a loop over its letters, a write at its letters. |
| `letters of access` | 408 | The letters a read keeps or a write is made at, when each of its axes has one. |
| `leaf below` | 416 | The nodes under a node where letters are looked for: the operands of an operation, a width, the places of a read or a write by index, the value written; a read at its letters is a leaf. |
| `axis indices` | 429 | The values that place a read or a write by index, an axis at a time. |
| `index placed` | 433 | The index of a place by index, at a letter or a name; a letter kept has none. |
| `row chosen` | 440 | The symbol chosen, or its row for the types it was chosen with, the operands and the result, when it is an operator with one for them (03, M; `typed rows`). |  |
| `whole function` | 448 | A function type with every operand it takes: one that gives a function of the rest takes those too. |  |
| `written kind` | 455 | The typed kind of a node of N, naming the symbol and instantiation chosen for calls and references and writing its parts recursively; a node with no choice is an error that keeps its parts. |
| `let written` | 512 | A value bound to a pattern. Of a statement the types decide (`NByType`), one that turned out to write the elements of a tensor names nothing: it is done before the rest, as any write. | 1.1.68.164 |
| `done in` | 516 | — | 1.1.68.176 |
| `kept node` | 522 | The node the types kept: the meaning chosen, or the node itself when it has one. | 1.1.68.164 |
| `resolved inst` | 530 | An instantiation with its type or size resolved by the answer. |
| `converted` | 535 | A node with the conversions the answer has for its place around it. |
| `packed fn` | 546 | The type of a function of several parameters taken as one of its first k and a tuple of the rest. |
| `twice word` | 556 | — |
| `injected` | 560 | A node made a value of a union through one step of the path of injection. |
| `field chosen` | 565 | The field chosen for a place: in solving it records the field with its type from the record's arguments, and in T it reads that choice back, or the name written when none was made. |
| `written axis` | 571 | The typed form of one axis of a tensor read or write. |
| `written arms` | 578 | The arms of a match, their patterns side by side in the numbering of the node. |
| `written ways` | 586 | The ways to take one arm, and the patterns of the node after them. | 1.1.68.169 |
| `maybe written` | 592 | The typed form of an optional node, when there is one. |
| `written binds` | 596 | The typed lines of a parallel block, each pattern paired with its value. |
| `written pat` | 603 | A pattern numbered k of node n, its parts numbered after it. A pattern of a value of a member where the union is matched (ADR-0039 rule 5) is, as a value of it is, inside the constructors of the members the answer went through, the outer last. |
| `pat injected` | 616 | — |
| `literal typed` | 621 | A literal as its type says: a text in single quotes is a character where it is of a type that is no `String` (`one character`), and a text everywhere else. | 1.1.68.168 |
| `literal place` | 629 | Where the equations of a pattern put the type of its literal: apart from that of the value matched, which may be a union the literal is a member of. | 1.1.68.168 |
| `written pat kind` | 634 | The typed kind of a pattern, with the constructor chosen by the answer and its parts already written. |
| `t kids` | 654 | The direct sub-expressions of a typed node, in order; those of an error too, so every walk of T reaches them. |
| `local type of` | 691 | The type of the local numbered `l`: an error where the check of its value ended in one, which is said there. `t written` gives every local of the function a type; one with none is said by the verifier (`untyped local`), so it reads as an error too. `t written` gives every local of the function a type; one with none is said by the verifier (`untyped local`), so it reads as an error too. | 1.1.68.176 |
| `type held` | 699 | The type a value holds: of a local, the type of the local, which every read of it has; else the type on the node. A read given to a row may carry less of its type than the local: a tensor of a rank, given where a tensor of any rank is asked, keeps its rank in the local. |
| `t sites` | 706 | What `pick` gives for every node of a tree, the node before its parts, the parts in order. |
| `any site` | 710 | Whether a node of a tree of T is one asked for. |
| `line number` | 714 | The number of a `\|\|` line: that of the node of its value. |
| `lines served` | 718 | The lines of a group, each with the locals bound in the code it serves. |
| `flat arms` | 725 | The conditions and results of a list of arms as a flat list of expressions, in order. |
| `flat axes` | 730 | The expressions of a list of axes as a flat list: the index, or the bounds of a range. |
| `t pats` | 738 | The patterns a node binds, in order. |
| `p sites` | 774 | What `pick` gives for every pattern of a list and the patterns inside each, the pattern before its parts, the parts in order. |
| `p kids` | 778 | The direct sub-patterns of a typed pattern. |
| `printed t` | 797 | One function on one line: its symbol, its parameters with their types, and its body, each node as N prints it with `: type` after it. One pass, as the printer of N: the pieces are gathered, the last first, and joined once, so the cost is the size of the tree at any depth (a chain of lets nests as deep as it is long; a text built inside the text of each node cost the square of the depth). |
| `local text` | 802 | The printed form of a local: its number and its type. |
| `tn` | 806 | A node gathered: `(`, its form and parts, `)^`, its number and its type. |
| `tns` | 810 | Nodes gathered side by side, a space between two. |
| `tk` | 816 | The form of a typed node and its parts, gathered. |
| `tafter` | 851 | The nodes of a read after a space, when it has some. |
| `tword` | 855 | A word after a space, when it is one (the algebra of a read). |
| `tarms` | 860 | The arms of a match gathered, a space between two. |
| `tarm` | 865 | An arm gathered: its patterns, its condition if any, and its result. |
| `way texts` | 870 | The ways to take an arm, `or` between two. | 1.1.68.169 |
| `tbinds` | 873 | The lines of a `||` gathered, a space between two. |
| `tbound` | 878 | One line of a `||` gathered: its pattern and its value in parentheses. |
| `tfields` | 881 | The fields of a record or an update gathered, a space between two. |
| `tfield` | 886 | One field gathered: its name and its value in parentheses. |
| `letters text` | 889 | — |
| `algebra text` | 894 | Where a read stands, in the text of T: nothing out of the algebra, `under` and the letters of the result under it. |
| `inst text` | 899 | The printed instantiation of a symbol in square brackets, empty when there is none. |
| `one inst text` | 903 | The printed form of one instantiation: a type, or a size. |
| `pats text` | 907 | The printed forms of a list of patterns, joined by spaces. |
| `pat text` | 910 | The printed form of a typed pattern with its type. |
| `pat kind text` | 913 | The printed form of the kind of a pattern. |
| `pat binds` | 928 | The locals a pattern binds, by their numbers. |
| `pat bound` | 932 | The local a pattern binds itself. |
| `arm span` | 939 | The place of an arm: its first pattern, else its condition, else its result. |
| `ArmWay` | 946 | A way to take an arm of a match, by the order they are tried in: the number of the arm, the arm, and the patterns it has there, one for each value matched. | 1.1.68.169 |
| `arm ways` | 948 | — | 1.1.68.169 |
| `way span` | 952 | The place of a way: its first pattern, else the place of the arm. | 1.1.68.169 |
| `arm locals` | 957 | The locals an arm binds: those of its first way, which are those of each other, in one order. | 1.1.68.169 |
| `read in error` | 967 | No unknown in any type of a node or a pattern; the type of what could not be read only in a function that said a diagnostic, from where it spread by its uses (05, step 5): said here, or by stage 4 where it left a node or a pattern of an error. |
| `error places` | 970 | The places in a node where an error stands: the node itself when it is an error, one that writes a type in error (`3 as Foo`, `Tensor[Foo * 3]`, said by stage 4 at the type; FINDINGS E583), or its patterns that hold one. |
| `form in error` | 979 | A tensor made with a type written in error. |
| `axis alone` | 985 | An axis kept at a letter alone, with no range: an index only under the algebra of indices. A read out of the algebra with one is of the type of an error, and stage 6 says its one fault at the letter (FR-COMP-010 point 2), so `error places` holds it: without it the verifier of T found the type of an error in a function where nothing was said yet (FINDINGS E478). |
| `has error pat` | 991 | Whether a pattern is an error or has a part that is. |
| `verify t` | 996 | The faults the verifier finds in a typed function, given the places where a diagnostic was said. |
| `untyped local` | 1002 | A local read or set that the function gives no type. | 1.1.68.173 |
| `read faults` | 1009 | A function called, or given as a value, that stage 4 did not read has no body to build. | 1.1.68.168 |
| `node faults` | 1016 | The faults of the type of a node and of what the variables of its symbol took. |
| `inst types` | 1020 | The types the variables of the symbol a node names took; a size is read by `size faults`. |
| `inst type` | 1023 | The type an instantiation holds, none for a size. |
| `size faults` | 1028 | No unknown size in what the variables took. |
| `size fault` | 1031 | The internal fault when an instantiation holds an unknown size. |
| `insts of` | 1038 | The instantiations of the symbol a node names, none for any other node. |
| `inst of` | 1073 | The types the variables of the symbol a node names took. |
| `pat faults` | 1108 | The faults of the type of a pattern and of what the variables of its constructor took. |
| `pat inst` | 1112 | The types the variables of the constructor a pattern names took, none for any other pattern. |
| `type faults` | 1126 | The internal fault when a type holds an unknown, or holds an error in a function that said nothing. |
| `has meta` | 1132 | Whether a type holds an unknown at any depth. |
| `shape meta` | 1143 | The shape written in T: an unknown nothing told is of a rank not known. |
| `any dim meta` | 1149 | Whether any dimension of a list is unknown. |
| `functions signed` | 1157 | The functions whose signature was read whole. |
| `type given` | 1161 | The type of an argument, or of what a call of it gives. |
| `as kept` | 1167 | The line before another, whose value nothing takes; none where the program drops it (`-> ()`). |
| `any of` | 1203 | A pattern that takes every value of a part. |
| `pat parts` | 1207 | The parts a pattern with this head gives, in order. |
| `pattern written` | 1224 | A pattern as it was written: a local by the name `local` gives it, a constructor with parts in parentheses when it stands inside another pattern, a tensor with `_` for its element and its name after it. |
| `tensor written` | 1242 | A tensor pattern written as source text with its element pattern and type. |
| `free locals` | 1246 | The locals a tree reads and does not bind, each once. |
| `local read` | 1251 | — |
| `bound in` | 1255 | — |
| `node binds` | 1258 | — |
| `line said` | 1267 | The line as a diagnostic names it: by the name it calls as the program writes it in module k, with its module in front when it is of another (`tools.ping`). The line said by what it calls: the call it is, or the call of each element it is. |
| `callee written` | 1275 | The name of a callee as written, with its module in front when it is from another module. |
| `module dotted` | 1284 | A name after the name of its module; the module of the registry and of the prelude has none. |
| `names the values` | 1289 | One pattern over several values is the pattern of the tuple of those values (as cover reads it). |
| `whole pattern` | 1295 | Whether a pattern binds the whole value. |
| `binder lines` | 1310 | The line that binds each local, with the names of one more line. |
| `Algebra` | 1322 | Under the value of a left side with letters, with the letters of the result; under an operand of `@`, with none; or out of it. What each letter of a read is follows from it: a letter alone is an index under the algebra and names nothing out of it, a letter that names a local is a name read out of it. One walk of N decides it, and stage 5 writes it once into each read of T (`TERead`): its equations ask it before the solution, where a left side with letters holds the algebra when its value may be a tensor, and T asks it after, when its value is one (`meant`); stage 6 reads the read and decides nothing of it. The value of a write at letters stands under those letters (`written algebra`). The algebra goes down through what makes the value (calls, widths, the value written at places); the tensor read, the values inside a place, and every other node are out of it. |
| `algebra at` | 1324 | — |
| `of columns` | 1331 | The patterns of an arm, one for each value matched: one pattern over several values (a sequence of parameters bound at once) is the pattern of the tuple of those values. |

## `lib/front/check/unify.ridgun` (833 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `MetaMap` | 27 | A table by the place of an unknown: by node, then by the number of the unknown in its node; and by local. |
| `no metas` | 29 | An empty table by the place of an unknown. |
| `meta find` | 32 | The value a table holds for the place of an unknown, if any. |
| `meta put` | 44 | A table with the value of the place of an unknown set. |
| `meta pairs` | 51 | Every place of a table with its value, by node, then by local, then by variable written alone. |
| `node pairs` | 58 | Every place of one node with its value, as pairs. |
| `at pair` | 61 | The place of unknown k of node n paired with its value. |
| `within pairs` | 64 | Every place of the nested places of one node with its value. |
| `within k pairs` | 67 | Every nested place of one unknown of a node with its value. |
| `within pair` | 70 | The nested place of node n, unknown k and part j paired with its value. |
| `alone pair` | 73 | The place of a variable written alone paired with its value. |
| `local pair` | 76 | The place of a local paired with its value. |
| `is meta` | 80 | Whether a type, as bound so far, is still an unknown. |
| type `Why` | 92 | Why two types must be one: which rule of 05 stated it, for the words of a diagnostic. |
| type `Candidate` | 115 | A declaration a call may be, its signature made unknowns of the place that asks: the symbol, the types of its parameters, the type of a last parameter that takes all that follows, its result, what its variables became, and the set of the unknowns the registry gives one (`Sig`). The type of each operand the rest takes is in `cand_rests` when its variable is used nowhere else (each operand of `echo` has a type of its own), else the rest's type for each. |
| `ref type` | 125 | The type of a candidate as a value: a function of its parameters, or its result when it has none. |  |
| type `Inst` | 132 | What a variable of a signature stands for at a place: a type, or a size (a variable written only among the dimensions of a tensor). |
| type `Fit` | 139 | How the operands of a call are related to the parameters of the candidate chosen, and its result to the node's: already wanted as them (one candidate: what each operand is handed down states it); a value of each where the parameter is wanted (several candidates); a pattern, whose parts are of the types of the fields and whose constructor is one of the type matched or of a member of it (ADR-0039 rule 5: a constructor of a member is a constructor of the union). |
| type `Place` | 143 | Which place wants a value: the result of a function, or an operand. `Result` is a type of the language, so its constructor here is `AtResult`. |
| `Offer` | 149 | What a callee offers at a place, not read yet: the callee as N names it, the numbers its unknowns are made of (node, and place in the node), and what asks. The signatures are the callee's, one for the program: an operator has a row for each pair of types it takes, some thirty, and a function of n operations that held them written for each place from the start would hold them n times, to keep one of each. | 1.1.68.175 |
| `Asking` | 153 | What asks a callee: a call; an operation on elements read at letters, whose shape is told apart; a pattern; a name given as a value. | 1.1.68.175 |
| `Applied` | 184 | What must hold between types (11 §2). `Eq`: two types are one, at node n. `In`: a type is one of a set. `Choose`: node n is a call of one of the candidates, with the nodes of its arguments, their types and its result; `ChooseRef` the same for a name given as a value, its type a function. `ChooseOf`: a choice nobody has read yet, by the callee and its place (`Offer`), before the arguments and the result (`offer opened` writes its candidates when it is first met). `HasField`: node n reads one of the fields of a record, of the record's type, giving the field's type; or writes it, with the value at the node given: a value where the type of the field is wanted. `Member`: a value of the type had, at node n, stands where the type wanted is asked (ADR-0039). `Widen`: node n gives a value of the type given at the width given, the result (FR-COMP-031 point 13). `Apply`: node n applies a function value, what gave it and its type given, to the arguments at the places given, of the types given, giving the result (FR-COMP-014: fewer arguments give a function of the rest, more apply the result to the rest). `MakeAgent`: node n makes an agent from the operands, the step first, with the unknown of what it answers, giving the agent (FR-COMP-009 point 1). `Answers`: the agent of node n, whose step (the node after it) gives the type given and keeps the state given, answers the unknown given. `Read`: node n reads a tensor of the type symbol and element given along its axes, giving the value (FR-COMP-010, FR-COMP-031 point 4). `OnTensor`: node n is one of two by whether one of some types, which it waits on, is a tensor (`Fork`). `Regroup`: node n sees the group given at the lane type given, keeping its bytes (FR-COMP-034 point 11), giving the group of that lane. `OnLetters`: node n is an operation on elements whose operands are read at letters (FR-COMP-031 point 2): each with its letters, in the order of its axes, and its type; with True, when the row chosen at n is one of the table of scalar operations. The size of each letter is the one every operand of a size at it writes, and the result has those sizes in the order of its letters. `Meet`: node n has one type made of several values (the arms of a choice, the elements of a list or a tensor), each at its own node: the meet of their types, once each is known (A187). What gave the function an application applies: a call of these names with so many arguments, or any other value. The text of a fault reads it, and no type. |
| type `Constraint` | 186 | What must hold between types (11 §2). `Eq`: two types are one, at node n. `In`: a type is one of a set. `Choose`: node n is a call of one of the candidates, with the nodes of its arguments, their types and its result; `ChooseRef` the same for a name given as a value, its type a function. `HasField`: node n reads one of the fields of a record, of the record's type, giving the field's type. `Member`: a value of the type had, at node n, stands where the type wanted is asked (ADR-0039). `Widen`: node n gives a value of the type given at the width given, the result (FR-COMP-031 point 13). `Apply`: node n applies a function value, of the type given, to the arguments at the places given, of the types given, giving the result (FR-COMP-014: fewer arguments give a function of the rest, more apply the result to the rest). `MakeAgent`: node n makes an agent from the operands, the step first, with the unknown of what it answers, giving the agent (FR-COMP-009 point 1). `Answers`: the agent of node n, whose step gives the type given and keeps the state given, answers the unknown given. `Read`: node n reads a tensor of the type symbol and element given along its axes, giving the value (FR-COMP-010, FR-COMP-031 point 4). `Maps`: node n is a call of a map of the registry (`MapForm`), which waits on its collection. `Meet`: node n has one type made of several values (the arms of a choice, the elements of a list or a tensor), each at its own node: the meet of their types, once each is known (A187). |
| `Posed` | 207 | A constraint as it was posed: its number, which no other has, and what it asks. It is known by its number: woken by n unknowns, or waiting on them, it is met by that number each time and never read whole. Two that ask the same were posed twice, and the second finds nothing left to do. |
| type `Fork` | 215 | What a node that waits on whether a type is a tensor is in each case, one rule with this as its data (FR-COMP-010 points 2 and 3, FR-COMP-031 point 16; ASSUMPTIONS A158): a call of a map of the registry, on its collection (of a tensor, along its axes; else the map of a list); the value of a left side with letters, on that value (of a tensor, its axes in the order of the letters of the result; else the value as it is); a name such a left side bound, on the type of its local (the type of the node, its meaning as a tensor, and as no tensor). |
| `Site` | 219 | A place written in the source: where it stands, and the type there, which is its own unknown or, for a variable read, the one of its local (`node type`). |
| type `Meant` | 223 | One meaning of a name, held until the type of its local is known: what each of its nodes must hold, the places of its nodes, and what reading it said (ASSUMPTIONS A158). |
| type `Letters` | 227 | The value of a left side with letters: the letters of the result, those of the axes of the value in their order (none when it is read at no letters), the type of the value and that of the node. |
| `LetterReads` | 232 | The reads at letters a value is made of. `LettersAt`: one read, with its letters and the type of its tensor. `LettersOf`: those an operation on elements takes, by its node: a tree, since a node that held every read under it would hold n of them in an operation nested n deep. | 1.1.68.176 |
| `LetterSizes` | 236 | What the reads of a value tell of its letters: the letters of the one with the most, in their order; each letter that any of them has; each size met at a letter, once, in the order the reads are written. | 1.1.68.176 |
| `MapMakes` | 240 | What a map makes, as its call says it (`MapResult`): the last value so far, from a first of this type; a new tensor; the tensor it goes along, written where it lies. | 1.1.68.176 |
| type `MapForm` | 249 | A call of a map (FR-COMP-010 point 3): its symbol; the candidates of its row, the places, the types of its operands and its result, for a collection that is a list (the map of a list); what it makes of the results of its function (`MapMakes`); the place of its collection; its function, by its number among the operands and the type it is given with; which axes kept of the collection are gone along (`Some`, when it is a subscript: a letter, `*` or a range; no axis, when it has none), the whole tensor the collection is read from, and the unknown of what the function gives. |
| type `Maker` | 264 | An agent form: the kind of agent, the symbol of the form and the type symbol of what it makes. |
| type `Access` | 269 | A tensor read, or written: a write of several elements takes their tensor, or one number for all of them (FR-COMP-031 point 14). |
| type `Index` | 275 | An axis of a tensor read or written: taken at an index, of a type still to be known (a number, or a tensor of numbers that gathers), or kept with its size. Which kept axes a map goes along is the map's (`Maps`); a read gives the tensor of every axis kept. |
| type `Conversion` | 285 | What a node became beside its type: the value of a member made a value of its union, a value dropped where `()` is wanted, a tuple given where its parts are the parameters, a function of several parameters given where one of its first k and a tuple of the rest is wanted (`Packs k`, the step of an agent whose message is several parameters, FR-COMP-009 point 1). A member of a member is made a value of the outer union through each, the inner first, each member with the union it makes. |
| type `Solve` | 299 | The solution: the unknowns bound; the dimensions bound; the shapes bound; the set of types each unbound unknown may still be; the constraints waiting on each unknown, a set by their places; those woken by a binding, to be run again; those set aside for the end of the function (`release`); the values given where a type writes the shape of a tensor; the unknowns two types are one through, whose shape no later value changes alone (`is marked`); what was read of the shape of a type (`shape read`); what the reads under an operation on elements tell of its letters, by its node, once each has its type (`reads sized`); the types of agents; what is said where two built-in types meet; the candidate chosen for each place; the conversion of each place; the meaning written of each place that waited on whether a type is a tensor (True: of a tensor); each place written, with its span and its type (`Site`); what was said, by where it stands in its file; how many unknowns are bound and how many choices, meanings and conversions were written and things said: the measure of every loop of 11; how many constraints were posed, which numbers the next (`posed`). The unknowns bound to unknowns are a union-find (05, step 4): each root keeps the size of its set, and a smaller set joins a larger, so a chain from any unknown to its root has at most log n links. |
| `MetNote` | 325 | What the registry says where a type of the symbol given meets one of the symbol asked (`type notes`). | 1.1.68.172 |
| `Woken` | 331 | The constraints woken and not yet run, under the node each stands at, the newest first. The least node is taken first, and the nodes are numbered as the program is written, a value before what reads it: so a name has the type of its value before a use asks another of it, and a conflict is said at the use, whichever of the two woke first. The types found are the same in any order. | 1.1.68.176 |
| `Wake` | 336 | What a step woke: a constraint, or all that waited on an unknown. What waits is as much as the function has, and most steps are tries of a candidate, whose solution is left: a step only notes what it woke, and each constraint is put under its node when one is taken (`woken by node`), from the solution kept. | 1.1.68.176 |
| `none woken` | 338 | Nothing woken. | 1.1.68.176 |
| `posed` | 342 | Constraints posed, each with the next number. |
| `asked now` | 346 | Constraints posed and woken: each is run when its node is the least that has any. |
| `woken put` | 351 | The constraints woken and not yet run, under the node each stands at, the newest first. The least node is taken first, and the nodes are numbered as the program is written, a value before what reads it: so a name has the type of its value before a use asks another of it, and a conflict is said at the use, whichever of the two woke first. The types found are the same in any order. |
| `woken by node` | 354 | What was woken, each constraint under its node. | 1.1.68.176 |
| `wake constraints` | 359 | The constraints of one thing woken. | 1.1.68.176 |
| `place node` | 365 | The node a place stands at; the type of a local and a variable written alone stand before every one. | 1.1.68.172 |
| type `ShapeRead` | 372 | A type whose shape a constraint read, what it was then, and the type that was made of it. |
| `fresh solve` | 375 | The state of a group before its first equation. |
| `progress` | 394 | How much is settled: the unknowns bound, the choices made and the constraints set aside or said. It grows with each step that does work, so a loop on it ends. |
| `find` | 398 | The type an unknown is bound to, followed to its end; a type that is not an unknown, as it is. |
| `shape found` | 411 | The shape an unknown shape is bound to, followed to its end. |
| `resolved` | 420 | A type with every bound unknown in it replaced by its type, all the way down. |
| `resolved dim` | 428 | A dimension with its bound unknowns replaced by what they are bound to, all the way down. |
| `occurs` | 438 | Whether an unknown stands inside a type (the occurs check): binding it there would make a type that contains itself. |
| `joined` | 451 | Two types made one, or nothing when they cannot be: the six cases of 05, after `find` on both. Nothing is said here; `unify` says it. |
| `then shapes` | 332 | An operator: two shapes made one in a solution, when there is one. |
| `joined shapes` | 474 | Two shapes made one: a shape not found yet is the other; two of known rank have as many axes, each of one size; with a rank not known nothing more is known of either, and the place that writes one asks it (`hold`). |
| `shape bound` | 485 | A shape not found yet bound; what waited on it is woken. |
| `end meta` | 490 | The last unknown a type is bound through: the one whose binding is the type `find` ends at. |
| `joined all` | 497 | Joins two lists of types pairwise, or nothing when they differ in length or a pair cannot be joined. |
| `joined written` | 507 | Two applications of one type join on the arguments both write: a built-in type written with its last parameters left out (`Agent In Out`, `types left out`) says nothing of them (FR-COMP-009 point 5), as a tensor type that writes no sizes says nothing of its shape. |
| `joined dims` | 515 | Dimensions unify like types: two sizes are one when equal, two variables when the same, an unknown size is bound to the other. A tensor type that writes no sizes says nothing of its shape (`Tensor[U8]`, the tensors of the registry): its dimensions join any. |
| `joined dim` | 521 | — |
| `dim pair joined` | 526 | Two dimensions resolved: an unknown is bound to the other (one unknown to itself is no binding); a dimension of a tensor that writes no sizes joins any; a size or a variable joins only its equal. |
| `fixed dim joined` | 543 | A size or a variable d joined with e. |
| `dim bound` | 552 | A solution with an unknown dimension bound to a dimension. |
| `bind` | 559 | An unknown bound to a type: not inside it; one of its set when it has one (an unknown bound to another unknown gives it the common part of the two sets); the constraints that waited on it woken. |
| `roots joined` | 572 | Two roots joined: the root of the smaller set points to the larger, which keeps the common part of their sets of types and the sum of their sizes; what waited on the one bound is woken. |
| `root kept` | 579 | Binds the root of the smaller set to the larger, which keeps the common part of their sets and the sum of their sizes. |
| `size of` | 587 | The size of the set an unknown roots, 1 when it has none recorded. |
| `common sets or none` | 593 | The common part of two sets, when either unknown has one. |
| `bound to` | 598 | — |
| `mark carried` | 604 | An unknown bound to another: the one that stays is marked when either is. |
| `same head` | 611 | Whether a type of a set and a type had have the same head: the same type symbol, the same constructor of a type; a set holds the types a literal or an operand may be. |
| type `TypeHead` | 619 | What the head of a type is, as one value: two types have the same head when these are equal; an unknown and the type of an error have none. |
| `type head` | 621 | — |
| `in set` | 634 | The set of types an unknown may still be: joined with the sets it has by their common part; a type that is no unknown is one of the set or is said. |
| `one of set` | 647 | Whether a type that is no unknown is a type of a set: of its head, and one with it (a tensor of the set's element, of any shape). |
| `equate` | 655 | Two types made one at node n, or a diagnostic there that prints both and why. The unknowns the two types still hold are then of the error type: what rests on them was said here. Two types of which one holds the error type rest on a fault said before, and nothing more is said. |
| `value joined` | 664 | A value of the type had put where the type wanted is: one in all but the shapes each says, which are asked at the end. The type wanted takes a copy of what is known of the value, so what one says later is never believed of the other; what is still unknown of the value is one with what is wanted of it from now on, and is marked. |
| `marked` | 670 | — |
| `is asked` | 675 | Whether a function has asked a shape of the unknown a type is bound through: no value given to it lowers it any more, and each is asked where it is given. |
| `last meta` | 681 | The last unknown a type goes through, bound or not. |
| `is marked` | 688 | Whether the unknown a type is bound through is marked. |
| `equated` | 693 | — |
| type `Meeting` | 714 | What one type says of a shape and another does not: a rank not known, a size known at run, the last parameters of a type left out (FR-COMP-009 point 5). Types only ever come down to what is known of every value they stand for, in whichever order the values come; what a function or an agent takes goes the other way, since it is given to it. The type of a side is changed at the unknown that holds it; a part written with no unknown changes in the type around it, and a type that is written stays as written. `MeetBoth`: two types that are one, each what both say (what they take, what either asks: the unknown is then asked that shape). `MeetTaker`: a value of the first given where the second is wanted. The unknowns that take come down: those of the type wanted, and the parameters not written of a function given. `MeetAsked`: the same place, when all have come down: a function given that is written to take a shape asks it of the unknown of the type wanted that gives to it. Each value given to that unknown is then asked where it is given (`kept shapes`). |
| `values meet` | 716 | What two values made one are both known to be (05, Shapes; A187), before they are made one: what one type says and the other does not is said of neither, in whichever order they meet. A rank not known, a size known at run, the last parameters of a type left out (FR-COMP-009 point 5): the parts of a type meet the same way, and what a function takes the other way round, since it is given to both. The type of a side is changed at the unknown that holds it; a part written with no unknown changes in the type around it. What is left to differ, the join refuses. |
| `values given` | 721 | The parameters of a function reached as a value are given values nobody here knows. |
| `ask given` | 726 | — |
| `type meet` | 733 | `gives`: the two type meet at what both say; without it, at what either says. |
| `all meet` | 755 | — |
| `rest met` | 765 | The last parameters of a type one side leaves out: one of the two lists is empty. |
| `sides put` | 778 | Each side at the unknown that holds it. An unknown asked a shape comes down no more, so each unknown comes down until it is asked and only goes up from then on, and the types stop changing. One that is the type of a value too is asked nothing at the end. |
| `side met` | 784 | — |
| `asked mark` | 792 | — |
| `side put` | 796 | — |
| `lowered to` | 804 | An unknown whose type comes down; what reads it is woken. | 1.1.68.176 |
| `meet shapes` | 807 | — |
| `both shapes meet` | 817 | Two shapes as each reads once they have met: size by size when both have a rank; a rank against any rank goes the way asked. |
| `both sizes meet` | 828 | — |
| `is agent` | 836 | — |
| `bears shape` | 840 | Whether a type holds a tensor or an agent: what a type may leave something out of. |
| `shape noted` | 852 | Notes a constraint that gives a type, or a part of one, to a place: when every type is known it says once more what it gives. |
| `shapes noted` | 856 | Constraints that are met where they are posed, noted. |
| `meeting note` | 863 | What is said beside a type given and a type asked that do not meet: the two forms of a lambda, or how what is asked is written. | 1.1.68.172 |
| `type note` | 867 | What the registry says of a value of one built-in type given where one of another is asked. | 1.1.68.176 |
| `form note` | 875 | Two function types of which one takes one value and the other several: the note that tells `(a b => ...)` from `((a b) => ...)` (FR-COMP-013 point 2), naming both forms since the types do not say which side the lambda is. |
| `forms differ` | 882 | One arity 1 and the other more. |
| `rests on fault` | 886 | Whether a type of these holds the error type: what is made of them rests on a fault said before. |
| `free metas` | 890 | The unknowns a type still holds, after what is bound. |
| `metas in` | 893 | The unknowns that appear in a type at any depth. |
| `errors through` | 898 | The unknowns of a type joined with the error type are of the error type too: the fault was said where the error is, and nothing that rests on it is said again. |
| `faulted` | 903 | An expression refused: what is said of it, and its type, t, an error. A rule that refuses one uses this and never `said at` alone, which would leave the unknowns of t to be refused again by what rests on them. |
| `error bound` | 907 | An unknown of the error type: a fault about it was said, nothing more is. |
| `constraint place` | 911 | The place a constraint stands for. |
| `constraint kept` | 935 | What waits on an unknown, what is held and what is asked its shape again are each a set, by the place of a constraint and by its number there: a constraint woken by one unknown waits again on the others it reads, so in a list it would stand there twice, and one that reads n unknowns would run 2^n times. | 1.1.68.176 |
| `kept at` | 941 | The constraints a set keeps at a place, by their numbers. |
| `constraints in` | 946 | The constraints of a set, by the places they stand at. |
| `wait on` | 950 | A constraint waits on an unknown until it is bound; twice is once. |
| `waiters woken` | 956 | What waits on an unknown, woken: none waits on it any more. | 1.1.68.176 |
| `take woken` | 963 | The constraints woken at the least node that has any, each once, in the order they woke, and the solution without them; none when none is woken. One that n unknowns woke reads them all in one run. |
| `said at` | 969 | A diagnostic at a place, said once: a constraint woken again says nothing new. |
| `saying kept` | 973 | The solution with a diagnostic more, when it is not there yet: it is looked for among those of its place. |
| `all said` | 980 | What solving said, in the order of the places. Those of one place are in no order that is promised: the report orders them by their words. |
| `place span` | 984 | The span of a place: written for a node and a pattern; a place a node asks for has its node's. |
| `why words` | 993 | The words of a diagnostic for the reason two types must be one. |
| `elementwise text` | 1013 | What an element-wise expression holds, for whoever wrote a call in one. |
| `type text` | 1019 | A type as a diagnostic writes it; an unknown that a set holds is written as the types it may be. |
| `texts of types` | 1026 | The texts of a list of types as a diagnostic writes them, joined by commas. |
| `operand types` | 1031 | The type each operand is wanted as by a candidate: its parameters, then the rest; one tuple of the parameters when one operand stands for several (`Spread`). Nothing when the count does not fit. |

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
| `made row type` | 157 | — |
| `read pair` | 161 | — |
| `prim named` | 165 | A type of the registry with no parameters by the type it writes: a primitive, or a type named. |
| `prim or error` | 171 | — |
| `members told` | 176 | The members of each union, in the order they are declared (`grouped` puts each before those it has). |
| `member of union` | 181 | — |
| `union told` | 186 | — |
| `type of member` | 192 | The type a member holds, by its number: none for one with no signature. |
| `held types` | 199 | — |
| `StandsBy` | 206 | What a place in a part rests on: it follows a member when each parameter it is given to does, by the type and the place of each; or it never does. |
| `ParamsStood` | 209 | The parameters that never follow; and by the type of a parameter, those that rest on it, each with its place. |
| `follows by type` | 216 | For each type whose values are made of parts, whether each of its parameters follows a member (ADR-0039 rule 4: `Result T ReplyErr` holds where `Result T AppErr` is expected): the types some constructor makes, and the list, whose parts are its items. A parameter that stands in a function type, in a tensor or in a type made of no parts (`Agent`) does not follow, for the member would be given a value of another; nor does one that stands where a parameter that does not follow is given. So each parameter is a node, and what the first ones reach is lost. |
| `params counted` | 225 | — |
| `makes type` | 231 | Whether a row with that result is a constructor of type t: a field of it gives what it holds. |
| `parts stood` | 235 | — |
| `places under` | 243 | — |
| `param stands` | 249 | — |
| `param stood` | 254 | — |
| `params resting` | 259 | — |
| `params of made` | 262 | — |
| `scope ctors` | 274 | For each kind of quota whose value is made of two constructors, those of each type that has the two (ASSUMPTIONS A127): the program declares the type, so the names are all a quota has of it, and one of them in a type without the other is no part of a quota. |
| `scope ctor pair` | 277 | — |
| `ctors paired` | 285 | Those of some constructors whose type has one of the others too. |
| `rows written` | 291 | The rows of the registry written for a built-in of that name. |
| `row if written` | 294 | — |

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
| `Demand` | 30 | What the function given as parameter j must not do, since lines with no order call it: act outside the program, or change a tensor. |
| `Deed` | 33 | What a function touches, and what the value it gives holds, as its caller sees them; and what it asks of the functions it is given. |
| `Marks` | 36 | The facts for one function: whether it acts, and whether it may wait. |
| `Facts` | 40 | The facts for every function of the program, by its symbol. |
| `CallGraph` | 44 | What the marks read of the program: the functions by their place in the graph, the place of each by its symbol, and the rows. |
| `no marks` | 46 | The marks of a function that does nothing: no act and no wait. |
| `bare marks` | 50 | The marks of one node: whether it acts and whether it may wait. What it touches is read of a whole function, whose locals say what a node is given. |
| `no touch` | 54 | — |
| `holds none` | 57 | — |
| `no deed` | 60 | — |
| `things joined` | 63 | — |
| `touch joined` | 66 | — |
| `holding joined` | 69 | — |
| `touch over` | 72 | — |
| `holding over` | 75 | — |
| `touch size` | 78 | — |
| `holding size` | 81 | — |
| `deed size` | 84 | — |
| `is tensor thing` | 87 | — |
| `is done by` | 97 | — |
| `program graph` | 101 | — |
| `places of symbols` | 105 | The place of each function by its symbol. |
| `place put` | 108 | Gives a function the next free place number and advances the counter. |
| `calls of` | 113 | The edges of the call graph from the function at place k: the functions of the program it calls, takes as a value, or calls in a closure it makes. |
| `calls under` | 119 | The places in the graph of the functions an expression calls. |
| `callee place` | 123 | The place in the graph of calls of the function an expression names. |
| `facts for` | 159 | What is found so far of a function: the settling starts from nothing found, and a table has no entry for a function of which nothing is. |
| `deed for` | 164 | — |
| `acts here` | 171 | Whether one node acts by itself: a call of what acts, a function that acts given as a value, a function held by a local, a call of a value, a write. |
| `callee acts` | 205 | Whether calling a symbol does something besides computing a value: for a row of the registry when its row says it acts, or it is idempotent; otherwise its marks. |
| `facts begun` | 212 | Every function with nothing found of it yet, and the types that hold a tensor or a function. |
| `touch leaf` | 218 | — |
| `may touch` | 225 | — |
| `holds function` | 229 | Whether a value of a type has a function in it: only such a value does anything. |
| `held of type` | 235 | What is kept of a value by its type. Only a value with a function in it does anything. One of a type variable is called by no code that does not know its type: it can only be given on, and what the function it is given to does with it is said of that function where it is named or written, whose parameters are taken for unknown there (`unknown holding`, `done anywhere`). |
| `seen outside` | 243 | The part of what a function touches that is not its own: its `mut` locals and the tensors it makes are. |
| `held outside` | 246 | — |
| `is own thing` | 249 | — |
| `has order` | 261 | Whether the changes of a thing have an order the program sees. Two messages of lines that do not need each other have none: an agent takes them as they come (ASSUMPTIONS A235). |
| `acts alone` | 265 | Whether something whose changes have an order is changed by the code itself, whatever a function given does. |
| `asks of` | 269 | — |
| `demand place` | 272 | — |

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
| `callee sized` | 134 | The result of a signature with each size variable no parameter writes a size known at run. |
| `dim decided` | 142 | — |
| `dim var in` | 149 | Whether size variable j is written among the dimensions of a type. |
| `packed rest` | 159 | A variable a rest is written as stands for the operands it takes, packed as a message is: of one, its type; of several, their tuple; of none, `()` (FR-COMP-009 point 2: `ask r 7`, `echo a b`). |
| `inst replaced` | 163 | Replaces a metavariable in an instance by a type, when the instance is a type. |
| `meta replaced` | 168 | A type with an unknown of it replaced by a type. |
| `inst at` | 181 | Variable j as the unknown it became: a size when the signature writes it only among dimensions. |
| `set at` | 186 | The variable of a set and the types of its members, put in place. |
| `maybe put` | 189 | Puts the variables in place in an optional type. |
| `rest types` | 195 | The type of each operand the rest takes: an unknown of its own when the rest's type is a variable; else the rest's type, one for each. |
| `var as type` | 203 | Whether variable j is written as a type, not only as a size. |
| `put vars` | 215 | A type of a signature with its variables made the unknowns of the candidate. |
| `put dim` | 226 | Puts the variables in place in a dimension: a variable becomes a metavariable, other dimensions stay. |
| `owner sym` | 232 | The union that owns a symbol, if any. |
| `offer opened` | 241 | An offer read, when it is first met: the choice of its candidates, written for its place. The offers of a function are met one after the other, each narrowed to the one that fits as soon as its operands tell, so few are written at once. An operation on elements read at letters gives a tensor of the shape of its operands, which its row does not hold: the shape is an unknown of the node (`RankMeta`, one for all its rows), told by `OnLetters`. |
| `shape told` | 251 | The result of a row with the unknown of the node for its shape, when the row writes none. |
| `one or many` | 256 | Whether a choice has one candidate (the wanted type fits) or several (a member of them). |
| `maker of` | 261 | The agent form a callee is, if it is one. |
| `maker is` | 265 | Keeps a maker when its symbol is the given one, otherwise the accumulator. |
| `callee cands` | 273 | The candidates of a call of one signature, the only one that hands its parameters down: a call of several has its candidates made once, where its constraint is first met. An agent form has none: its rule reads its operands. |

## `lib/front/check/meetings.ridgun` (257 lines)

Whether each `||` line is the same program whatever moment is picked for it (05, the place of each `||` line, the refusals; FR-COMP-003 point 3). The code a line serves is walked in the order it runs: what is done before the first use of the line may not change what the line reads, nor read or change what the line changes; and two lines used together, neither of which needs the other, may not meet either. What each of them touches is read from the marks (front/check/reaching). Two things that cannot be told apart are one. ── Things that may be one ── Whether two things may be the same: two parameters may be given one tensor when a tensor of one type may be in both; what a function given does may be done to anything whose changes have an order.

| Function or type | Line | What it does |
|---|---|---|
| `may be one` | 29 | Whether two things may be the same: two parameters may be given one tensor when a tensor of one type may be in both; what a function given does may be done to anything whose changes have an order. |
| `param typed` | 41 | — |
| `one tensor type` | 46 | — |
| `things met` | 52 | Where what was done and what a line does have an order that is seen: what one changes that the other reads or changes, by pairs. |
| `LineMet` | 60 | A line that has no order with what is done before its first use, or with another line; and the things both touch. |
| `LineWalker` | 63 | What the walk reads: the function, its lines, and what each line touches. |
| `DoneSince` | 66 | What was done since the code a line serves began: by the code itself, and the other lines computed. |
| `LineWay` | 69 | Where the walk stands: for each line not used yet, what was done since; and the lines met. |
| `line meetings` | 71 | — |
| `walked` | 84 | The code of e in the order it runs, from where the walk stands: a choice goes on from each of its ways. |
| `arm walked` | 98 | An arm from where the arms before it left the walk: its condition, whose end the next arm goes on from, and its result. |
| `nothing met` | 104 | A way of a choice begins with no line met: those met before it are kept once, by the walk that comes to the choice. |
| `ways joined` | 109 | After a choice, from the lines met on the way to its arms and what each way ended with: a line is not used yet when some way does not use it, and what was done is what any such way did. |
| `since put` | 116 | — |
| `done here` | 122 | What a node does, noted for each line not used yet. |
| `line used` | 129 | The first use of the local of a line: the line and those it needs are done here, those not done before; each is asked with what was done since the code began, and with the others. |
| `line waiting` | 139 | — |
| `needs line` | 144 | — |
| `touch of line` | 147 | — |
| `line met` | 153 | Line k against what was done before it: by the code, and by each other line computed by now or with it (`beside`) that neither needs the other. |
| `lines met` | 163 | — |
| `lines met with` | 166 | — |
| `demands of` | 172 | What lines ask of the functions the program gives as parameters: a pair of things of which one is what such a function does. |
| `pair demands` | 175 | — |
| `demand on` | 182 | — |
| `function asks` | 188 | What a function asks of those it is given: what its own lines ask, and what the functions it hands them to do. |
| `line faults` | 196 | The faults of the `\|\|` lines of the functions fs, whose places `placed` gives, and of the calls that give a function to one whose lines ask something of it. |
| `lines judged` | 202 | Whether something may be said of the lines of a function, or of a function it gives. |
| `judged here` | 205 | — |
| `faults of lines` | 211 | — |
| `line refused` | 228 | A fault of a line, said at its value. |
| `met said` | 233 | — |
| `function said` | 240 | A function given that does what the lines of the function called may not have done. |
| `changes local` | 251 | — |
| `is local set` | 254 | — |
| `line placed` | 259 | — |

## `lib/front/check/needing.ridgun` (148 lines)

The `||` lines of a function (05, the place of each `||` line): which lines each needs, which names of the code it serves it reads, and how a node runs what is under it, which says what is read on every path. The place of each line (front/check/placing) and what is refused of them (front/check/meetings) read it here. A line: what it binds, the lines its value reads, itself among them, and the names bound in the code it serves that it reads, by itself or through those. The lines of a function, each by the number of the node of its value; the line that gives each local; those that change something outside their value, or need the value of one that does; and the rows. How a node runs what is under it: nothing but the one part, for a group of lines, which does nothing itself; all its parts, in order; one part and then the rest, which reads the locals bound; a choice;

| Function or type | Line | What it does |
|---|---|---|
| `LineOf` | 24 | A line: what it binds, the lines its value reads, itself among them, and the names bound in the code it serves that it reads, by itself or through those. |
| `LinesRead` | 28 | The lines of a function, each by the number of the node of its value; the line that gives each local; those that change something outside their value, or need the value of one that does; and the rows. |
| `LineStep` | 33 | How a node runs what is under it: nothing but the one part, for a group of lines, which does nothing itself; all its parts, in order; one part and then the rest, which reads the locals bound; a choice; two operands of which the left may decide alone; one part and then a body under a quota, whose limits hold for what is done in it; or as one thing, which reads these locals: a local, a function made, a loop. |
| `lines read` | 42 | — |
| `lines acting` | 54 | The lines that change something, or need the value of one that does. |
| `line giving` | 60 | — |
| `line direct` | 64 | A line with what its own value reads. |
| `givers among` | 71 | — |
| `line reaching` | 75 | The same with what the lines it reads read in their turn. |
| `needs of line` | 81 | — |
| `late of line` | 86 | — |
| `lines for locals` | 92 | The lines the locals ls need: those that give them, with the lines these read. |
| `line closure` | 95 | — |
| `bind of line` | 100 | — |
| `all lines` | 105 | — |
| `step at` | 109 | — |
| `left may decide` | 126 | Whether a call is `and` or `or` of two truths, whose left operand may be the answer. |
| `steps under` | 134 | — |
| `whole expression` | 145 | Whether a node runs whatever is under it, and nothing decides in it. |

## `lib/front/check/placing.ridgun` (323 lines)

Where each `||` line is computed (05, the place of each `||` line; FR-COMP-003 point 3). A line is a value with no fixed moment: it is computed once at most, between the start of the code it serves and its first use, and not on a path that does not use it. The tree says, for each node, the lines the code there may read and those it reads on every path, and the place of a line is before each node every path of which reads it. A path may meet several places of one line: the first computes it, and where paths meet, the code after them is written for each set of lines the ways to it have computed (06, `JoinAt`), so nothing is asked when the program runs. The module is `placing` and not `places`: a function may not begin with the name of a module imported (ADR-0028). The lines the code of a node may read, and those it reads on every path. An arm with what the arms after it need, those they read on every path when there is one.

| Function or type | Line | What it does |
|---|---|---|
| `LineNeed` | 28 | The lines the code of a node may read, and those it reads on every path. |
| `ArmAhead` | 31 | An arm with what the arms after it need, those they read on every path when there is one. |
| `LineWalk` | 35 | What a node is told from above: the locals bound so far; the lines computed on every way to it; those every path from here on reads; and those the code after it may read. |
| `LinePlaces` | 40 | The lines computed before each node, in the order written; those the code may read from the result of an arm on, and those it may read after a choice or a condition, by the node; and each line read before a local it needs is bound, with that local; and each line that has nothing to choose. |
| `no line places` | 47 | — |
| `LineRoot` | 52 | The trees each walked from its own start: the body, the value of each line, and what is under a node that runs as one thing. Each has the lines of the groups in it, for a line of a group around it is a name it is given. |
| `line roots` | 54 | — |
| `own lines` | 57 | — |
| `roots under` | 60 | — |
| `no need` | 68 | — |
| `needs joined` | 71 | — |
| `need at` | 74 | — |
| `needs of all` | 79 | — |
| `need put` | 84 | The needs of a node and of those under it, the last first; a node that needs no line has no entry. What the body under a quota reads is no need of the node on every path: it would be a reason to compute the line sooner, out of the quota. |
| `need by parts` | 92 | — |
| `known must` | 106 | — |
| `arms ahead` | 112 | Each arm with what those after it need, in the order written. |
| `arm put ahead` | 115 | — |
| `needs from` | 121 | What a list of arms needs, asked from its first: what each may read; and what every way through them reads, none said when there is no arm. |
| `on both ways` | 136 | What is read on both of two ways, the second perhaps not there. |
| `takes all` | 142 | Whether an arm is asked for every value: some way of it takes all. |
| `takes any value` | 145 | — |
| `line places` | 160 | — |
| `needs settled` | 172 | What each node of a function needs. |
| `lines put` | 176 | The lines computed before node e and before those under it; a node that reads none has none. |
| `lines first` | 188 | The lines whose place is the node itself, among those it reads on every path. A line that changes something stays where its value is read, so it does it in its turn; any other is computed before the whole of an expression, where it can run beside others. |
| `after noted` | 199 | What the code after a node with several ways through it may read, noted for the join they meet at. |
| `lines here` | 212 | The lines computed before a node: its own, those computed on every way to it left out; and with them, where there is one, those read on every path from there on whose names are all bound and that change nothing. Any moment from the start of the code to the first use is the same program, so lines that can run at the same time do. |
| `lines noted` | 221 | The lines noted before node e, and each of them that needs a name not bound there. |
| `bound too late` | 228 | The names a line needs that are not bound where it is first read, each with the line. |
| `lines grown` | 234 | The lines at a node, each once, in the order of their numbers: a node and what converts its value have one number. No lines, no entry. |
| `node read first` | 241 | The node whose code runs first: a `mut` local set is lowered as the value it is set to. |
| `lines put under` | 248 | The places under a node, each part told what comes after it. What an arm, or a right operand, computes is not known on every way after it, so what is read after a choice is no reason to compute a line inside it; nor is what is read after a quota, whose limits would hold for it. |
| `after part` | 275 | What the code after a part knows: the lines every path of the part reads are computed. |
| `parts put` | 279 | The parts of a node that runs them in order, each told what those before it computed and what those after it may read. |
| `arm lines put` | 288 | An arm: its condition, after which come its result or the arms after it, the condition itself again where the arm has several ways; then its result. |
| `first nodes run` | 303 | The nodes that run before anything else in the code of a group: the first statement, what a choice is made on, its first condition, the left of `and` and `or`. |
| `line alone` | 317 | The one line of a group whose value the first expression of the code it serves needs, on every path: written plain it is the same program. |

## `lib/front/check/reaching.ridgun` (253 lines)

What the code of one function touches (05, the marks `writes p`; FR-COMP-003 point 3): what each local holds, and what each node reads and changes, in the words of its function, given the marks of the functions it calls. What code touches is a few things: a tensor, a `mut` variable, and all that is outside the program, which is one thing. Stage 6 asks it to settle the marks (front/check/marks) and to judge the `||` lines (front/check/meetings); it keeps nothing. The function whose code is asked, with the rows and the marks of the functions known, what each of its locals holds, and those that are `mut`. ── What the locals of a function hold ──

| Function or type | Line | What it does |
|---|---|---|
| `TouchEnv` | 22 | The function whose code is asked, with the rows and the marks of the functions known, what each of its locals holds, and those that are `mut`. |
| `touch env` | 25 | — |
| `held size` | 33 | — |
| `mutable noted` | 36 | — |
| `param holding` | 42 | What parameter j holds: the tensors its caller gave, and, of a function, whatever it does. |
| `local holding` | 51 | — |
| `held by local` | 58 | — |
| `pattern holding` | 63 | — |
| `node holding` | 67 | What a node gives to the locals it binds; the parameters of a function written there are given what no name follows. |
| `unknown holding` | 79 | — |
| `unknown touch` | 82 | — |
| `holding of` | 88 | — |
| `kind holding` | 93 | — |
| `call holding` | 112 | What a call gives: of a function of the program, what it gives with the arguments in the place of its parameters; of an operation on numbers, a tensor made there; of any other row or constructor, what its arguments hold and what it makes. |
| `done anywhere` | 121 | What a call of a function of the program does, seen from a place that does not say what it is given. |
| `from away` | 128 | — |
| `deed called` | 140 | The deed of a function of the program, which has one from the start of the settling; none of a row or a constructor. A function whose deed was not worked out may do anything: no line asks it of one (`asked deeds`). |
| `node touch` | 150 | What a node does by itself, without the nodes under it. A function value applied does what is said of it where it was written or named: its parameters are unknown there, so what it does with the tensors and the functions it is given is in its own words already, and it is `FromAnywhere`, which may be any tensor. |
| `tensor things` | 162 | The things of a value that is a tensor itself: what a row reads of its operand, and what one that acts may fill. |
| `call touch` | 167 | — |
| `row touch` | 176 | What a row of the registry does with the tensors it is given and outside the program, as its row says (`Reach`): it reads what it is given, and one that changes what is outside may fill it (bytes read from a file), but not one that only shows it. |
| `reach touch` | 182 | — |
| `touch there` | 194 | What a function called touches, in the words of its caller: each parameter is the argument given. |
| `given does` | 200 | What the function given as an argument does, where the function called calls it. |
| `things there` | 205 | — |
| `thing there` | 208 | — |
| `line touch` | 219 | What a line touches: what its value does, and what the value it gives holds, which it reads. |
| `made inside` | 229 | Whether a thing is of the line itself: a local bound in it, a tensor made in it. |
| `demands passed` | 237 | What a call asks of its caller's own parameters, given on to a function that asks it of its own. |
| `demand passed` | 242 | — |
| `demand to` | 245 | — |
| `asked at call` | 251 | Each argument of a call of which the function called asks something, with what it asks. |
